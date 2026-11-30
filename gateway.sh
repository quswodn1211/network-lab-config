#!/bin/sh
set -eu
cd "$(dirname "$0")"
. ./.env
export HT_LISTEN_HOST="${GATEWAY_IP:?}" HT_LISTEN_PORT="${GATEWAY_PORT:?}"
export HT_ALLOWED_SENDERS="${DB_SERVER_IP:?},$GATEWAY_IP,127.0.0.1"
export HT_WHITELIST="$HT_ALLOWED_SENDERS,$GATEWAY_EXT_IP"
if [ -f .gateway-secret ]; then
    HT_SHARED_KEY=$(cat .gateway-secret)
    export HT_SHARED_KEY
fi
case ${1:-dry-run} in
    dry-run) exec python3 block_server.py --dry-run --log ./gateway.log ;;
    enforce) exec python3 block_server.py ;;
    *) echo 'usage: sh gateway.sh [dry-run|enforce]' >&2; exit 2 ;;
esac
