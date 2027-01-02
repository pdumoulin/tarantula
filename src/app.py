import asyncio
import logging
from typing import Annotated, Union

import sentry_sdk
from fastapi import (
    Depends,
    Header,
    HTTPException,
    Query,
    Request,
    Response,
    staticfiles,
    status,
    templating,
)
from pyblinky import AsyncWemo
from starlette.responses import Response as sResponse
from starlette.templating import _TemplateResponse as tResponse
from starlette.types import Scope as sScope

from src import config, constants, db, devices, models


class CacheControlledStaticFiles(staticfiles.StaticFiles):
    async def get_response(self, path: str, scope: sScope) -> sResponse:
        response = await super().get_response(path, scope)
        response.headers["Cache-Control"] = (
            f"public, max-age={config.STATIC_CACHE_TIME}"
        )
        return response


def before_sentry_send(
    event: sentry_sdk._types.Event, hint: sentry_sdk._types.Hint
) -> sentry_sdk._types.Event | None:
    if log_record := hint.get("log_record"):
        if log_record.name == "pychromecast.socket_client":
            return None
    return event


if config.ENVIRONMENT != constants.Environment.DEV or config.SENTRY_DSN:
    sentry_sdk.init(
        dsn=config.SENTRY_DSN,
        environment=config.ENVIRONMENT.value,
        traces_sample_rate=1.0,
        before_send=before_sentry_send,
    )


def _reject_public(request: Request) -> None:
    if not request.client or request.client.host == config.PUBLIC_GATEWAY_IP:
        raise HTTPException(status_code=401)


app = config.TarantulaApp(lifespan=config.lifespan)
app.mount(
    f"/static/{config.STATIC_CACHE_KEY}",
    CacheControlledStaticFiles(directory="static"),
    name="static",
)

templates = templating.Jinja2Templates(directory="templates")


@app.exception_handler(devices.ChromecastRequestNotAllowed)
async def chromecast_conflict(
    request: Request, exc: devices.ChromecastRequestNotAllowed
) -> Response:
    return Response(status_code=status.HTTP_409_CONFLICT)


@app.get("/", include_in_schema=False)
async def root(request: Request) -> tResponse:
    return templates.TemplateResponse(
        request=request, name="root.html.jinja", context={"icon": "spider"}
    )


@app.get("/healthcheck")
async def healthcheck() -> dict:
    return {"status": "ok"}


@app.get("/plugs", response_model=None)
async def get_plugs(
    request: Request,
    content_type: Annotated[str | None, Header()] = None,
    device_timeout: Annotated[int | None, Query()] = None,
    scan: Annotated[bool, Query()] = False,
) -> Union[list[models.PlugResponse], tResponse]:
    if content_type != "application/json":
        return templates.TemplateResponse(
            request=request, name="plugs.html.jinja", context={"icon": "plug"}
        )

    if scan:
        async with db.get_connection() as conn:
            all_records = await db.get_plugs(conn, active_only=False)
        scan_plugs = [AsyncWemo(record.ip, timeout=30) for record in all_records]
        scan_results = await asyncio.gather(
            *[plug.identify() for plug in scan_plugs],
            return_exceptions=True,
        )
        updates: list[tuple[int, bool]] = []
        records: list[db.PlugRecord] = []
        for record, result in zip(all_records, scan_results, strict=True):
            is_active = not isinstance(result, Exception)
            if is_active != record.active:
                updates.append((record.id, is_active))
            if is_active:
                records.append(record)
        if updates:
            async with db.get_connection() as conn:
                await db.update_plugs_active(conn, updates)
    else:
        async with db.get_connection() as conn:
            records = await db.get_plugs(conn, active_only=True)

    timeout = device_timeout if device_timeout is not None else config.PLUG_TIMEOUT
    active_plugs = [AsyncWemo(record.ip, timeout=timeout) for record in records]

    # gather data about current state
    results = await asyncio.gather(
        *[y.status(timeout=device_timeout) for y in active_plugs],
        return_exceptions=True,
    )

    # handle missing data
    statuses = [bool(x) if not isinstance(x, Exception) else None for x in results]

    # zip together data into model
    return [
        models.PlugResponse(id=record.id, name=record.name, status=status)
        for record, status in zip(records, statuses, strict=True)
    ]


@app.patch("/plugs/{plug_id}")
async def patch_plug(
    plug_id: int,
    body: models.PatchPlugBody,
    device_timeout: Annotated[int | None, Query()] = None,
) -> Response:
    async with db.get_connection() as conn:
        record = await db.get_plug(conn, plug_id)
        if record is None:
            raise HTTPException(status_code=404)
        timeout = device_timeout if device_timeout is not None else config.PLUG_TIMEOUT
        plug = AsyncWemo(record.ip, timeout=timeout)
        if body.name is not None:
            await plug.rename(body.name, timeout=device_timeout)
            await db.update_plug_name(conn, plug_id, body.name)
        if body.status is not None:
            if body.status:
                await plug.on(timeout=device_timeout)
            else:
                await plug.off(timeout=device_timeout)
        if body.active is not None:
            await db.update_plug_active(conn, plug_id, body.active)
    return Response(status_code=status.HTTP_204_NO_CONTENT)


@app.get("/chromecast", response_model=None, dependencies=[Depends(_reject_public)])
async def get_chromecast(
    request: Request, content_type: Annotated[str | None, Header()] = None
) -> Union[devices.ChromecastState, tResponse]:
    if content_type != "application/json":
        return templates.TemplateResponse(
            request=request,
            name="chromecast.html.jinja",
            context={"icon": "chromecast"},
        )
    return app.state.chromecast.get_state()


@app.post("/chromecast/start", dependencies=[Depends(_reject_public)])
async def post_start_chromecast(
    body: models.ChromecastStartBody,
) -> devices.ChromecastState:
    cc = app.state.chromecast
    return cc.start(body.url, body.mime_type)


@app.post("/chromecast/pause", dependencies=[Depends(_reject_public)])
async def post_pause_chromecast() -> devices.ChromecastState:
    cc = app.state.chromecast
    return cc.pause()


@app.post("/chromecast/play", dependencies=[Depends(_reject_public)])
async def post_play_chromecast() -> devices.ChromecastState:
    cc = app.state.chromecast
    return cc.play()


@app.post("/chromecast/seek", dependencies=[Depends(_reject_public)])
async def post_seek_chromecast(
    body: models.ChromecastSeekBody,
) -> devices.ChromecastState:
    cc = app.state.chromecast
    return cc.seek(body.time)


@app.post("/chromecast/seek_by", dependencies=[Depends(_reject_public)])
async def post_seek_by_chromecast(
    body: models.ChromecastSeekByBody,
) -> devices.ChromecastState:
    cc = app.state.chromecast
    return cc.seek_by(body.seconds)


@app.post("/chromecast/stop", dependencies=[Depends(_reject_public)])
async def post_stop_chromecast() -> devices.ChromecastState:
    cc = app.state.chromecast
    cc.stop()
    return devices.ChromecastState(
        playback_status=devices.ChromecastPlaybackStatus.UNKNOWN,
        duration=None,
        current_time=None,
        title=None,
        last_updated=None,
    )


@app.get("/remote", dependencies=[Depends(_reject_public)])
async def get_remote(request: Request) -> Response:
    async with db.get_connection() as conn:
        records = await db.get_remote_buttons(conn)
    buttons = [{"id": r.id, "name": r.name} for r in records]
    return templates.TemplateResponse(
        request=request,
        name="remote.html.jinja",
        context={"buttons": buttons, "icon": "tv"},
    )


@app.post("/remote/{button_id}", dependencies=[Depends(_reject_public)])
async def post_remote(button_id: int) -> Response:
    async with db.get_connection() as conn:
        codes = await db.get_remote_button_codes(conn, button_id)
    if codes is None:
        raise HTTPException(status_code=404)
    app.state.remote.send_codes(codes)
    return Response(status_code=status.HTTP_204_NO_CONTENT)


# GET in order to load on phone or watch browser easily
@app.get("/routines/{routine_name}", response_model=None)
async def run_routine(
    request: Request,
    routine_name: models.Routine,
    device_timeout: Annotated[int | None, Query()] = None,
    content_type: Annotated[str | None, Header()] = None,
) -> Union[Response, tResponse]:
    async with db.get_connection() as conn:
        records = await db.get_plugs(conn, active_only=True)
    timeout = device_timeout if device_timeout is not None else config.PLUG_TIMEOUT
    active_plugs = [AsyncWemo(record.ip, timeout=timeout) for record in records]

    # defaults
    on_plug_names = []
    off_plug_names = []
    icon = "spider"
    success = True

    try:
        # load plug names
        await asyncio.gather(
            *[x.identify(timeout=device_timeout) for x in active_plugs]
        )

        # change variables based on routine
        if routine_name == models.Routine.BEDTIME:
            icon = "bedtime"
            on_plug_names = ["bedroom lamp"]
            off_plug_names = [
                "living room",
                "tree lights",
                "goal",
            ]
        elif routine_name == models.Routine.SLEEPTIME:
            icon = "sleeptime"
            off_plug_names = [
                "living room",
                "tree lights",
                "goal",
                "bedroom lamp",
            ]
        elif routine_name == models.Routine.WAKETIME:
            icon = "waketime"
            on_plug_names = ["living room", "tree lights", "bedroom lamp"]
        else:
            raise NotImplementedError()

        # filter plugs based on configured names
        on_plugs = _filter_plugs(active_plugs, on_plug_names)
        off_plugs = _filter_plugs(active_plugs, off_plug_names)

        # perform actions
        await asyncio.gather(
            *(
                [x.on(timeout=device_timeout) for x in on_plugs]
                + [y.off(timeout=device_timeout) for y in off_plugs]
            )
        )
    except Exception:
        logging.exception(f"Exception in routine {routine_name}")
        success = False

    # return data
    if content_type == "application/json":
        if success:
            return Response(status_code=status.HTTP_204_NO_CONTENT)
        else:
            raise HTTPException(status_code=504)
    return templates.TemplateResponse(
        request=request,
        name="routines.html.jinja",
        context={"icon": icon, "name": routine_name.value.title(), "success": success},
    )


def _filter_plugs(plugs: list[AsyncWemo], names: list[str]) -> list[AsyncWemo]:
    return [
        plug for plug in plugs if any([name in plug._name.lower() for name in names])
    ]
