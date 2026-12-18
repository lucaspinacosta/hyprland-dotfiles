#!/usr/bin/env bash
set -euo pipefail

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
backup_root="$HOME/.local/share/hyprland-dotfiles-backups/$(date +%Y%m%d-%H%M%S)"
hostname=$(< /etc/hostname)
hostname_escaped=$(printf '%s' "$hostname" | sed 's/[&|\\]/\\&/g')
packages=(
  hyprland waybar quickshell
  hyprpaper hypridle hyprlock
  dunst rofi kitty tmux fish dolphin neovim btop
  networkmanager network-manager-applet blueman bluez-utils
  polkit-kde-agent brightnessctl upower
  pipewire pipewire-pulse wireplumber libpulse
  playerctl lm_sensors jq tlp python
  hyprshot wl-clipboard xclip
  breeze-gtk gsettings-desktop-schemas dconf
  ttf-terminus-nerd git base-devel
)

if [[ ${EUID:-$(id -u)} -eq 0 ]]; then
  echo 'Run this installer as your normal user, not root.' >&2
  exit 1
fi
if ! command -v pacman >/dev/null; then
  echo 'This installer targets Arch Linux because this configuration uses Arch packages.' >&2
  exit 1
fi

sudo pacman -S --needed --noconfirm "${packages[@]}"

if command -v yay >/dev/null; then
  aur_helper=yay
elif command -v paru >/dev/null; then
  aur_helper=paru
else
  build_dir=$(mktemp -d)
  git clone https://aur.archlinux.org/yay-bin.git "$build_dir/yay-bin"
  (cd "$build_dir/yay-bin" && makepkg -si --needed --noconfirm)
  rm -rf "$build_dir"
  aur_helper=yay
fi
"$aur_helper" -S --needed --noconfirm hyprmod

backup_and_copy() {
  local source=$1 target=$2
  if [[ -e $target || -L $target ]]; then
    local relative=${target#"$HOME"/}
    mkdir -p "$(dirname "$backup_root/$relative")"
    mv "$target" "$backup_root/$relative"
  fi
  mkdir -p "$(dirname "$target")"
  cp -a "$source" "$target"
}

backup_and_copy "$root/config/hypr" "$HOME/.config/hypr"
backup_and_copy "$root/config/waybar" "$HOME/.config/waybar"
backup_and_copy "$root/config/quickshell" "$HOME/.config/quickshell"
backup_and_copy "$root/config/dunst" "$HOME/.config/dunst"
backup_and_copy "$root/config/rofi" "$HOME/.config/rofi"
backup_and_copy "$root/config/kitty" "$HOME/.config/kitty"
backup_and_copy "$root/config/nvim" "$HOME/.config/nvim"
backup_and_copy "$root/config/btop" "$HOME/.config/btop"
backup_and_copy "$root/config/graphite.css" "$HOME/.config/graphite.css"
backup_and_copy "$root/config/gtk-3.0" "$HOME/.config/gtk-3.0"
backup_and_copy "$root/config/gtk-4.0" "$HOME/.config/gtk-4.0"
gsettings set org.gnome.desktop.interface gtk-theme Breeze
gsettings set org.gnome.desktop.interface color-scheme prefer-dark
xsettings="$HOME/.config/xsettingsd/xsettingsd.conf"
if [[ -f $xsettings ]]; then
  mkdir -p "$backup_root/.config/xsettingsd"
  cp "$xsettings" "$backup_root/.config/xsettingsd/"
  sed -i 's/^Net\/ThemeName .*/Net\/ThemeName "Breeze"/' "$xsettings"
fi
backup_and_copy "$root/icons/Fluent-green" "$HOME/.icons/Fluent-green"
backup_and_copy "$root/icons/Fluent-green-dark" "$HOME/.icons/Fluent-green-dark"
backup_and_copy "$root/icons/Nordzy-cursors" "$HOME/.icons/Nordzy-cursors"
backup_and_copy "$root/assets/wallpaper.jpg" "$HOME/.local/share/ikaros/wallpaper.jpg"
backup_and_copy "$root/assets/owl.png" "$HOME/.local/share/ikaros/owl.png"
backup_and_copy "$root/tmux.conf" "$HOME/.config/tmux/tmux.conf"
backup_and_copy "$root/config/tmux-powerline" "$HOME/.config/tmux-powerline"

# Hyprpaper and Hyprlock need literal paths; resolve portable template tokens now.
sed -i "s|__HOME__|$HOME|g" \
  "$HOME/.config/hypr/hyprpaper.conf" \
  "$HOME/.config/hypr/hyprlock.conf"
sed -i "s|__HOSTNAME__|$hostname_escaped|g" \
  "$HOME/.config/hypr/hyprlock.conf" \
  "$HOME/.config/rofi/config.rasi" \
  "$HOME/.config/quickshell/ikaros/shell.qml"
# HyprMod's Lua command strings also receive a literal path.
sed -i "s|__HOME__|$HOME|g" "$HOME/.config/hypr/autostart.lua"
ln -sfn "$HOME/.config/tmux/tmux.conf" "$HOME/.tmux.conf"

tpm_dir="$HOME/.config/tmux/plugins/tpm"
if [[ ! -e $tpm_dir ]]; then
  git clone https://github.com/tmux-plugins/tpm "$tpm_dir"
elif [[ ! -d $tpm_dir/.git ]]; then
  echo "TMUX Plugin Manager already exists at $tpm_dir; leaving it unchanged." >&2
fi

if [[ -x $tpm_dir/bin/install_plugins ]]; then
  "$tpm_dir/bin/install_plugins" || \
    echo 'TMUX plugins were not installed automatically; start tmux and press prefix + I.' >&2
else
  echo "TMUX plugins were not installed because $tpm_dir/bin/install_plugins is unavailable." >&2
fi

echo "Installed. Existing files, if any, were saved under: $backup_root"
echo 'Review config/hypr/monitors.lua, hyprland-gui.lua, keybinds.lua, and power-display-profile.sh for this laptop hardware.'
