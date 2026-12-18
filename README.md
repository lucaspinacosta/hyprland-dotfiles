# Ikaros Hyprland dotfiles

An Arch Linux snapshot of this Hyprland, Waybar, GTK theme, Kitty, Neovim, Btop, tmux, and Quickshell setup.

## Install

```bash
cd ~/hyprland-dotfiles
./install.sh
```

The installer installs the required Arch packages and the `hyprmod` AUR package
(bootstrapping `yay-bin` if necessary), backs up conflicting files to
`~/.local/share/hyprland-dotfiles-backups/<timestamp>/`, installs the dotfiles,
visual assets, GTK theme, icons, cursor theme, and tmux plugins.

## Included

- Hyprland configuration managed by `hyprmod`
- Waybar modules and scripts
- Ikaros Quickshell dashboard, wallpaper, lock-screen owl asset, and a procedural 3D companion
- Dunst notification styling and Rofi application launcher styling
- Kitty with the transparent Nebula palette and Fish as its default shell
- LazyVim/Neovim and Btop with matching Nebula themes
- GTK 3/4 and Libadwaita use the graphite, sand, and teal palette in `config/graphite.css` with Breeze GTK. Personal bookmarks and saved server connections are deliberately excluded.
- `Stylish-Nord-Navy`, `Fluent-green`, `Fluent-green-dark`, and `Nordzy-cursors`
- tmux config and TPM-managed plugins with a matching Nebula status theme

## Laptop-specific settings

Before your first Hyprland session, check these files against the new hardware:

- `config/hypr/monitors.lua` and `config/hypr/hyprland-gui.lua` for outputs, modes, layout, and refresh rate
- `config/hypr/input.lua` for the integrated keyboard device name/layout
- `config/hypr/keybinds.lua` and `config/hypr/power-display-profile.sh` for the brightness device (`amdgpu_bl2`)
- `config/hypr/keybinds.lua` for application shortcuts (Zen, Spotify, VS Code, Terminator, Slack, WhatsApp)

`install.sh` replaces the `__HOME__` and `__HOSTNAME__` template tokens, so paths and visible labels adapt to the installing user and machine.

After installing, log into Hyprland. Tmux plugins download from GitHub; rerun the installer or press `prefix + I` in tmux if that step was offline.
