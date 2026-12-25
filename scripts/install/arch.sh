
#!/usr/bin/env bash

set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
PACKAGE_FILE="$PROJECT_DIR/packages/arch.txt"

DRY_RUN=false

if [[ "${1:-}" == "--dry-run" ]]; then
    DRY_RUN=true
fi

# Проверяем операционную систему
OS="$("$PROJECT_DIR/scripts/install/detect-os.sh")"

if [[ "$OS" != "arch" ]]; then
    echo "Ошибка: этот установщик предназначен только для Arch Linux."
    exit 1
fi

# Проверяем список пакетов
if [[ ! -f "$PACKAGE_FILE" ]]; then
    echo "Ошибка: не найден $PACKAGE_FILE"
    exit 1
fi

# Проверяем наличие pacman
if ! command -v pacman >/dev/null 2>&1; then
    echo "Ошибка: pacman не найден."
    exit 1
fi

# Собираем список пакетов
PACKAGES=()

while IFS= read -r package || [[ -n "$package" ]]; do
    [[ -z "$package" || "$package" == \#* ]] && continue
    PACKAGES+=("$package")
done < "$PACKAGE_FILE"

if [[ ${#PACKAGES[@]} -eq 0 ]]; then
    echo "Список пакетов пуст."
    exit 0
fi

# Определяем отсутствующие пакеты
MISSING=()

for package in "${PACKAGES[@]}"; do
    if ! pacman -Q "$package" >/dev/null 2>&1; then
        MISSING+=("$package")
    fi
done

echo "================================"
echo "       YUKI-RICE INSTALLER"
echo "================================"
echo "Система: Arch Linux"
echo

if [[ ${#MISSING[@]} -eq 0 ]]; then
    echo "Все пакеты уже установлены."
    exit 0
fi

echo "Будут установлены:"
printf '  - %s\n' "${MISSING[@]}"
echo

# Режим предварительного просмотра
if [[ "$DRY_RUN" == true ]]; then
    echo "[DRY-RUN] Установка не выполнялась."
    exit 0
fi

# Запрашиваем подтверждение
read -r -p "Продолжить установку? [y/N]: " answer

if [[ ! "$answer" =~ ^[Yy]$ ]]; then
    echo "Установка отменена."
    exit 0
fi

echo
echo "Запускаю pacman..."

sudo pacman -S --needed "${MISSING[@]}"

echo
echo "Установка завершена."
