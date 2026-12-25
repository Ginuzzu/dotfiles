#!/usr/bin/env bash

set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
OS="$("$PROJECT_DIR/scripts/install/detect-os.sh")"

case "$OS" in
    arch)
        PACKAGE_FILE="$PROJECT_DIR/packages/arch.txt"
        ;;
    nixos)
        PACKAGE_FILE="$PROJECT_DIR/packages/nixos.nix"
        ;;
esac

if [[ ! -f "$PACKAGE_FILE" ]]; then
    echo "Yuki-Rice: файл зависимостей не найден: $PACKAGE_FILE" >&2
    exit 1
fi

echo "Операционная система: $OS"
echo "Файл зависимостей: $PACKAGE_FILE"
echo
echo "Содержимое списка:"
cat "$PACKAGE_FILE"
