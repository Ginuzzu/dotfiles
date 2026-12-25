
#!/usr/bin/env bash

set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
PACKAGE_FILE="$PROJECT_DIR/packages/nixos.nix"

DRY_RUN=false

if [[ "${1:-}" == "--dry-run" ]]; then
    DRY_RUN=true
fi

OS="$("$PROJECT_DIR/scripts/install/detect-os.sh")"

if [[ "$OS" != "nixos" ]]; then
    echo "Ошибка: этот установщик предназначен только для NixOS." >&2
    exit 1
fi

if [[ ! -f "$PACKAGE_FILE" ]]; then
    echo "Ошибка: файл $PACKAGE_FILE не найден." >&2
    exit 1
fi

if ! command -v nix-instantiate >/dev/null 2>&1; then
    echo "Ошибка: nix-instantiate не найден." >&2
    exit 1
fi

echo "================================"
echo "       YUKI-RICE INSTALLER"
echo "================================"
echo "Система: NixOS"
echo
echo "Будет использован файл:"
echo "$PACKAGE_FILE"
echo

if ! nix-instantiate --parse "$PACKAGE_FILE" >/dev/null; then
    echo "Ошибка: конфигурация Nix содержит синтаксические ошибки." >&2
    exit 1
fi

echo "Синтаксис конфигурации проверен."

if [[ "$DRY_RUN" == true ]]; then
    echo "[DRY-RUN] Изменений в системе не выполнялось."
    echo "Конфигурация не подключалась и rebuild не запускался."
    exit 0
fi

echo
echo "Для подключения пакетов потребуется импортировать"
echo "packages/nixos.nix в конфигурацию NixOS."

read -r -p "Показать инструкцию по подключению? [y/N]: " answer

if [[ "$answer" =~ ^[Yy]$ ]]; then
    echo
    echo "Добавь в список imports своей конфигурации:"
    printf '  %s\n' "$PACKAGE_FILE"
    echo
    echo "После проверки конфигурации rebuild запускается вручную."
fi
