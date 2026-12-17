# Project Context

## Project Purpose
Hyprland dotfiles and window manager configuration repository.

## Technology Stack
- Hyprland (Wayland compositor)
- Lua (Hyprland configuration scripting)
- Bash / Fish shell configurations
- Btop system monitor

## Current Architecture
Modular configuration layout under `config/`.

## Development Status
Active maintenance and local system synchronization.

## Recent Significant Changes
- Updated `config/btop/btop.conf` to enable `io_mode`.
- Updated `config/hypr/appearance.lua` border colors.
- Updated `config/hypr/keybinds.lua` with WhatsApp Flatpak shortcut (`io.github.mimbrero.WhatsAppDesktop`).

## Known Issues
- Local tmux-powerline Nebula theme missing.
- Pending review on fish and systemd configurations for privacy/portability.
- Machine-specific and personal data differences left pending.

## Next Recommended Steps
- Review proposed yazi theme and fontconfig additions.
- Complete privacy/portability review for fish and systemd configs.
