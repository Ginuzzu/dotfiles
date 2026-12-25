#!/usr/bin/env bash

set -euo pipefail

if [[ ! -r /etc/os-release ]]; then
    echo "Yuki-Rice: не удалось определить операционную систему." >&2
    exit 1
fi

source /etc/os-release

case "${ID:-}" in
    arch)
        echo "arch"
        ;;
    nixos)
        echo "nixos"
        ;;
    *)
        echo "Неподдерживаемая система: ${PRETTY_NAME:-unknown}" >&2
        exit 1
        ;;
esac
