#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# Schedule this script on the Docker host using cron or a systemd timer.
echo "Attempting to renew certificates..."
if ! docker compose run --rm certbot renew; then
    echo "Certbot renewal failed." >&2
    exit 1
fi

if ! docker compose exec nginx nginx -s reload; then
    echo "Failed to reload Nginx." >&2
    exit 1
fi

echo "Certbot finished. If certificates were renewed, Nginx was reloaded."
