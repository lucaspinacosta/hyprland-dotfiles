# Architectural and Technical Decisions

## DEC-001: WhatsApp Flatpak Keybind Integration
- **Date:** 2026-12-17
- **Status:** Accepted
- **Context:** User requested repository synchronization with local computer configuration.
- **Problem:** The previous keybind for WhatsApp referenced an arbitrary command (`whatsapp-linux-desktop`) which might not match the system package manager installation.
- **Considered Alternatives:** Keep generic command name; use Flatpak explicit application ID.
- **Selected Solution:** Use `flatpak run io.github.mimbrero.WhatsAppDesktop`.
- **Decision rationale:** Ensures reliable execution across systems where WhatsApp is installed via Flatpak.
- **Trade-offs:** Depends on Flatpak package installation on the target machine.
- **Expected consequences:** Reliable launching of WhatsApp via Meta/Flatpak ID.
- **Related files and components:** `config/hypr/keybinds.lua`
