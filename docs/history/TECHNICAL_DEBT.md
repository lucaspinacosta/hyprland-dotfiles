# Technical Debt

## TD-001: Missing tmux-powerline Nebula Theme
- **Date Discovered:** 2026-12-17
- **Description:** Local tmux-powerline Nebula theme is missing from the repository.
- **Affected Components:** tmux configurations / themes
- **Reason Remaining Unresolved:** Not yet copied over or integrated into dotfiles repository.
- **Potential Impact:** Visual inconsistency in tmux status bar across machines lacking the theme.
- **Priority:** Low
- **Suggested Resolution:** Add Nebula theme files or document setup.
- **Status:** Open

## TD-002: Pending Privacy and Portability Review for Fish and Systemd
- **Date Discovered:** 2026-12-17
- **Description:** Fish shell and systemd service configurations contain potential machine-specific or personal data paths/settings.
- **Affected Components:** `config/fish/`, systemd user services
- **Reason Remaining Unresolved:** Requires manual vetting to prevent leaking personal paths or API keys.
- **Potential Impact:** Hardcoded local paths or sensitive data exposure if committed blindly.
- **Priority:** Medium
- **Suggested Resolution:** Review, sanitize, and modularize configurations.
- **Status:** Open
