#!/bin/sh
set -eu

if [ -z "$RUSTDESK_ID_SERVER" ]; then
    echo "ERROR: RUSTDESK_ID_SERVER is required."
    exit 1
fi

if [ -z "$RUSTDESK_KEY" ]; then
    echo "ERROR: RUSTDESK_KEY is required."
    exit 1
fi

CONFIG=$(jq -n \
    --arg id "$RUSTDESK_ID_SERVER" \
    --arg key "$RUSTDESK_KEY" \
    --arg api "$RUSTDESK_API_SERVER" \
    '{idServer: $id, key: $key, force: true}
     + (if $api == "" then {} else {apiServer: $api} end)')

printf 'window.RD_CONFIG = %s;\n' "$CONFIG" \
    > /usr/share/nginx/html/web/rd-config.js

echo "RustDesk Web configuration generated."
