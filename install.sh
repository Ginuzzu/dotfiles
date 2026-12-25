
#!/usr/bin/env bash

set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

OS="$("$PROJECT_DIR/scripts/install/detect-os.sh")"

echo "================================"
echo "       YUKI-RICE INSTALLER"
echo "================================"
echo "Обнаружена система: $OS"
echo

case "$OS" in
    arch)
        exec "$PROJECT_DIR/scripts/install/arch.sh" "$@"
        ;;
    nixos)
        exec "$PROJECT_DIR/scripts/install/nixos.sh" "$@"
        ;;
    *)
        echo "Неподдерживаемая система: $OS" >&2
        exit 1
        ;;
esac
