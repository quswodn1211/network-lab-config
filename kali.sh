#!/bin/sh
set -eu
cd "$(dirname "$0")"
. ./.env
ip -4 -o addr show | awk '{print $4}' | cut -d/ -f1 | grep -Fx "${KALI_IP:?}"
target=${GATEWAY_EXT_IP:-$GATEWAY_IP}
ip route get "$target"
ping -c 1 -W 2 "$target"
