#!/usr/bin/env bash

set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG_DIR="$PROJECT_DIR/config"
CONFIG_HOME="$HOME/.config"

DRY_RUN=false

case "${1:-}" in
"")
  ;;
--dry-run)
  DRY_RUN=true
  ;;
*)
  echo "Использование: $0 [--dry-run]" >&2
  exit 1
  ;;
esac

# Источники и целевые пути
SOURCES=(
  "hypr/hyprland.lua"
  "hypr/hyprpaper.conf"
  "rofi/config.rasi"
  "rofi/yuki.rasi"
  "waybar/config.jsonc"
  "waybar/style.css"
  "kitty/kitty.conf"
  "cava/config"
  "cava/shaders"
  "cava/themes"
  "fastfetch/config.jsonc"
  "yuki/scripts/animation-tweaker.sh"
)

BACKUP_DIR="$PROJECT_DIR/backups/deploy-$(date +%Y%m%d-%H%M%S)"

declare -a TARGETS=()
declare -a ACTIONS=()

echo "================================"
echo "       YUKI-RICE DEPLOYER"
echo "================================"
echo

# Проверяем исходный каталог
if [[ ! -d "$CONFIG_DIR" ]]; then
  echo "Ошибка: каталог config не найден." >&2
  exit 1
fi

# Фаза 1: предварительная проверка
echo "Проверка конфигураций..."
echo

HAS_CHANGES=false

for source in "${SOURCES[@]}"; do
  source_path="$CONFIG_DIR/$source"
  target_path="$CONFIG_HOME/$source"

  TARGETS+=("$target_path")

  if [[ ! -e "$source_path" ]]; then
    echo "[ERROR] Источник не найден: $source_path" >&2
    exit 1
  fi

  # Правильный симлинк
  if [[ -L "$target_path" ]]; then
    if [[ "$(readlink -f "$target_path" 2>/dev/null || true)" == "$(readlink -f "$source_path")" ]]; then
      ACTIONS+=("SKIP")
      echo "[SKIP] Уже подключено: $source"
      continue
    fi

    echo "[ERROR] Обнаружен чужой или сломанный симлинк:"
    echo "        $target_path"
    echo "Ничего не изменено."
    exit 1
  fi

  # Проверяем существующий каталог или файл
  if [[ -e "$target_path" ]]; then
    if [[ -d "$source_path" && -d "$target_path" ]]; then
      if ! diff -qr "$source_path" "$target_path" >/dev/null; then
        echo "[ERROR] Каталоги отличаются: $target_path"
        echo "Нужна ручная проверка."
        exit 1
      fi
    elif [[ -f "$source_path" && -f "$target_path" ]]; then
      if ! cmp -s "$source_path" "$target_path"; then
        echo "[ERROR] Файлы отличаются: $target_path"
        echo "Нужна ручная проверка."
        exit 1
      fi
    else
      echo "[ERROR] Несовместимые типы объектов: $target_path"
      exit 1
    fi

    ACTIONS+=("BACKUP")
    HAS_CHANGES=true
    echo "[BACKUP] $source"
  else
    ACTIONS+=("LINK")
    HAS_CHANGES=true
    echo "[LINK] $source"
  fi
done

echo

if [[ "$HAS_CHANGES" == false ]]; then
  echo "Все конфигурации уже подключены."
  exit 0
fi

if [[ "$DRY_RUN" == true ]]; then
  echo "[DRY-RUN] Проверка завершена."
  echo "Никаких изменений не выполнено."
  exit 0
fi

# Фаза 2: подтверждение
echo "Резервная копия:"
echo "$BACKUP_DIR"
echo

read -r -p "Разрешить развёртывание? [y/N]: " answer

if [[ ! "$answer" =~ ^[Yy]$ ]]; then
  echo "Развёртывание отменено."
  exit 0
fi

# Фаза 3: резервное копирование
mkdir -p "$BACKUP_DIR"

for i in "${!SOURCES[@]}"; do
  if [[ "${ACTIONS[$i]}" == "BACKUP" ]]; then
    backup_path="$BACKUP_DIR/${SOURCES[$i]}"
    mkdir -p "$(dirname "$backup_path")"

    mv "${TARGETS[$i]}" "$backup_path"

    echo "[SAVED] ${SOURCES[$i]}"
  fi
done

# Фаза 4: создание симлинков
for i in "${!SOURCES[@]}"; do
  if [[ "${ACTIONS[$i]}" == "SKIP" ]]; then
    continue
  fi

  source_path="$CONFIG_DIR/${SOURCES[$i]}"
  target_path="${TARGETS[$i]}"

  mkdir -p "$(dirname "$target_path")"
  ln -s "$source_path" "$target_path"

  echo "[LINKED] ${SOURCES[$i]}"
done

echo
echo "================================"
echo "YUKI-RICE DEPLOYMENT COMPLETE"
echo "================================"
echo "Резервные копии: $BACKUP_DIR"
