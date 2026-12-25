#!/usr/bin/env bash

set -euo pipefail

CONFIG="$HOME/.config/hypr/hyprland.lua"
BACKUP="$CONFIG.yuki-backup-$(date +%Y%m%d-%H%M%S)"
TEMP="$(mktemp)"

cleanup() {
    rm -f "$TEMP"
}
trap cleanup EXIT

if [[ ! -f "$CONFIG" ]]; then
    echo "Yuki: конфигурация Hyprland не найдена."
    exit 1
fi

if [[ "$(grep -c 'leaf = "global"' "$CONFIG")" != 1 ]] ||
   [[ "$(grep -c 'leaf = "zoomFactor"' "$CONFIG")" != 1 ]]; then
    echo "Yuki: не удалось однозначно определить блок анимаций."
    exit 1
fi

echo "♡ YUKI ANIMATION TWEAKER ♡"
echo "Профиль: Dreamy Yuki"
echo
read -r -p "Применить анимации? [y/N] " answer

[[ "$answer" == [yY] ]] || {
    echo "Изменения отменены."
    exit 0
}

awk '
/hl.animation\(\{ leaf = "global"/ {
    print "-- Dreamy Yuki animations"
    print "hl.animation({ leaf = \"global\",        enabled = true, speed = 10, bezier = \"default\" })"
    print "hl.animation({ leaf = \"border\",        enabled = true, speed = 5.0, bezier = \"easeOutQuint\" })"
    print "hl.animation({ leaf = \"windows\",       enabled = true, speed = 4.0, spring = \"easy\" })"
    print "hl.animation({ leaf = \"windowsIn\",     enabled = true, speed = 3.5, spring = \"easy\", style = \"popin 85%\" })"
    print "hl.animation({ leaf = \"windowsOut\",    enabled = true, speed = 2.0, bezier = \"easeOutQuint\", style = \"fade\" })"
    print "hl.animation({ leaf = \"fadeIn\",        enabled = true, speed = 2.0, bezier = \"almostLinear\" })"
    print "hl.animation({ leaf = \"fadeOut\",       enabled = true, speed = 2.0, bezier = \"almostLinear\" })"
    print "hl.animation({ leaf = \"fade\",          enabled = true, speed = 3.0, bezier = \"quick\" })"
    print "hl.animation({ leaf = \"layers\",        enabled = true, speed = 3.5, bezier = \"easeOutQuint\" })"
    print "hl.animation({ leaf = \"layersIn\",      enabled = true, speed = 3.5, bezier = \"easeOutQuint\", style = \"fade\" })"
    print "hl.animation({ leaf = \"layersOut\",     enabled = true, speed = 2.0, bezier = \"linear\", style = \"fade\" })"
    print "hl.animation({ leaf = \"fadeLayersIn\",  enabled = true, speed = 2.0, bezier = \"almostLinear\" })"
    print "hl.animation({ leaf = \"fadeLayersOut\", enabled = true, speed = 2.0, bezier = \"almostLinear\" })"
    print "hl.animation({ leaf = \"workspaces\",    enabled = true, speed = 3.0, bezier = \"easeOutQuint\", style = \"slide\" })"
    print "hl.animation({ leaf = \"workspacesIn\",  enabled = true, speed = 2.5, bezier = \"easeOutQuint\", style = \"slide\" })"
    print "hl.animation({ leaf = \"workspacesOut\", enabled = true, speed = 3.0, bezier = \"easeOutQuint\", style = \"slide\" })"
    print "hl.animation({ leaf = \"zoomFactor\",    enabled = true, speed = 7, bezier = \"quick\" })"
    skipping = 1
    next
}
skipping && /leaf = "zoomFactor"/ { skipping = 0; next }
!skipping { print }
' "$CONFIG" > "$TEMP"

cp -a "$CONFIG" "$BACKUP"
cp "$TEMP" "$CONFIG"

if ! hyprctl reload; then
    echo "Yuki: ошибка перезагрузки. Восстанавливаю резервную копию."
    cp "$BACKUP" "$CONFIG"
    hyprctl reload || true
    exit 1
fi

echo
echo "♡ Dreamy Yuki применён!"
echo "Резервная копия: $BACKUP"
