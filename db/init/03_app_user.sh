#!/bin/sh
(
    set -eu

    : "${APP_DB_USER:?APP_DB_USER must be set}"
    : "${APP_DB_PASSWORD:?APP_DB_PASSWORD must be set}"

    psql -v ON_ERROR_STOP=1 \
        --username "$POSTGRES_USER" \
        --dbname "$POSTGRES_DB" \
        -v db_name="$POSTGRES_DB" \
        -v app_user="$APP_DB_USER" \
        -v app_password="$APP_DB_PASSWORD" <<'EOSQL'
CREATE ROLE :"app_user" LOGIN PASSWORD :'app_password';
GRANT CONNECT ON DATABASE :"db_name" TO :"app_user";
GRANT USAGE ON SCHEMA public TO :"app_user";
GRANT SELECT, UPDATE ON TABLE plugs TO :"app_user";
GRANT SELECT ON TABLE ir_codes, remote_buttons, remote_button_codes TO :"app_user";
EOSQL
)
