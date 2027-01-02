from collections.abc import AsyncGenerator
from contextlib import asynccontextmanager
from dataclasses import dataclass

from psycopg import AsyncConnection
from psycopg.conninfo import make_conninfo
from psycopg_pool import AsyncConnectionPool

from src import config

_pool: AsyncConnectionPool | None = None


@dataclass(frozen=True)
class PlugRecord:
    id: int
    ip: str
    active: bool
    name: str | None


@dataclass(frozen=True)
class RemoteButtonRecord:
    id: int
    name: str


def get_conninfo(connect_timeout: int = 5) -> str:
    return make_conninfo(
        host=config.POSTGRES_HOST,
        port=config.POSTGRES_PORT,
        dbname=config.POSTGRES_DB,
        user=config.APP_DB_USER,
        password=config.APP_DB_PASSWORD,
        connect_timeout=connect_timeout,
    )


async def open_pool(min_size: int = 1, max_size: int = 4) -> None:
    global _pool
    _pool = AsyncConnectionPool(
        conninfo=get_conninfo(),
        min_size=min_size,
        max_size=max_size,
        open=False,
    )
    await _pool.open()


async def close_pool() -> None:
    global _pool
    if _pool is not None:
        await _pool.close()
        _pool = None


def _get_pool() -> AsyncConnectionPool:
    if _pool is None:
        raise RuntimeError("Database connection pool is not initialized")
    return _pool


@asynccontextmanager
async def get_connection() -> AsyncGenerator[AsyncConnection, None]:
    async with _get_pool().connection() as conn:
        async with conn.transaction():
            yield conn


async def get_plugs(
    conn: AsyncConnection, *, active_only: bool = True
) -> list[PlugRecord]:
    query = "SELECT id, host(ip), active, name FROM plugs"
    if active_only:
        query += " WHERE active = TRUE"
    query += " ORDER BY id"

    async with conn.cursor() as cur:
        await cur.execute(query)
        rows = await cur.fetchall()
        return [
            PlugRecord(
                id=int(row[0]),
                ip=str(row[1]),
                active=bool(row[2]),
                name=str(row[3]) if row[3] is not None else None,
            )
            for row in rows
        ]


async def get_plug(conn: AsyncConnection, plug_id: int) -> PlugRecord | None:
    async with conn.cursor() as cur:
        await cur.execute(
            "SELECT id, host(ip), active, name FROM plugs WHERE id = %s",
            (plug_id,),
        )
        row = await cur.fetchone()
        if row is None:
            return None
        return PlugRecord(
            id=int(row[0]),
            ip=str(row[1]),
            active=bool(row[2]),
            name=str(row[3]) if row[3] is not None else None,
        )


async def update_plug_name(conn: AsyncConnection, plug_id: int, name: str) -> None:
    async with conn.cursor() as cur:
        await cur.execute(
            "UPDATE plugs SET name = %s WHERE id = %s",
            (name, plug_id),
        )


async def update_plug_active(conn: AsyncConnection, plug_id: int, active: bool) -> None:
    async with conn.cursor() as cur:
        await cur.execute(
            "UPDATE plugs SET active = %s WHERE id = %s",
            (active, plug_id),
        )


async def update_plugs_active(
    conn: AsyncConnection, updates: list[tuple[int, bool]]
) -> None:
    if not updates:
        return
    ids = [plug_id for plug_id, _ in updates]
    actives = [is_active for _, is_active in updates]
    async with conn.cursor() as cur:
        await cur.execute(
            """
            UPDATE plugs AS p
            SET active = u.active
            FROM unnest(%s::int[], %s::bool[]) AS u(id, active)
            WHERE p.id = u.id
            """,
            (ids, actives),
        )


async def get_remote_buttons(conn: AsyncConnection) -> list[RemoteButtonRecord]:
    async with conn.cursor() as cur:
        await cur.execute("SELECT id, name FROM remote_buttons ORDER BY id")
        rows = await cur.fetchall()
        return [RemoteButtonRecord(id=int(row[0]), name=str(row[1])) for row in rows]


async def get_remote_button_codes(
    conn: AsyncConnection, button_id: int
) -> list[str] | None:
    async with conn.cursor() as cur:
        await cur.execute(
            "SELECT id FROM remote_buttons WHERE id = %s",
            (button_id,),
        )
        if await cur.fetchone() is None:
            return None
        await cur.execute(
            """
            SELECT ic.code
            FROM remote_button_codes rbc
            JOIN ir_codes ic ON ic.id = rbc.ir_code_id
            WHERE rbc.button_id = %s
            ORDER BY rbc.id
            """,
            (button_id,),
        )
        rows = await cur.fetchall()
        return [str(row[0]) for row in rows]
