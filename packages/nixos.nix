{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    hyprpaper
    waybar
    rofi
    kitty
    cava
    fastfetch
    hyprlock
    brightnessctl
    playerctl
    imagemagick
    git
    grim
    slurp
    wl-clipboard
    swaynotificationcenter
  ];
}
