#!/bin/sh
# Run by the nginx image's entrypoint before nginx starts.
set -eu
esc() { printf '%s' "$1" | sed 's/[\\"]/\\&/g'; }
printf 'window.__TEKNABOX__ = { apiBase: "%s", wsBase: "%s" };\n' \
    "$(esc "${VITE_API_BASE:-}")" "$(esc "${VITE_WS_BASE:-}")" \
    > /usr/share/nginx/html/config.js
