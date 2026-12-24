# Terminal Setup

Automated terminal setup script for Linux (GNOME + Zsh).

## What it installs

- [Starship](https://starship.rs) — fast, minimal shell prompt
- [JetBrainsMono Nerd Font](https://www.nerdfonts.com) — font with icons
- GNOME Terminal — dark theme, custom colors, cursor settings
- Starship config — directory, git branch, git status, prompt symbol

## Usage

### On a new device

```bash
# 1. Clone the repo
git clone https://github.com/<your-username>/dotfiles.git ~/dotfiles

# 2. Run the setup script
cd ~/dotfiles
bash terminal-setup.sh

# 3. Activate (or just open a new terminal)
exec zsh
```

The script makes your default GNOME Terminal profile start Zsh. Your system default shell is not changed, so other apps may still open Bash.

> Don't run `source ~/.zshrc` from Bash: the file contains Zsh-only code and will print errors.

## Customization

After running the script, you can edit:

- **Prompt config** → `~/.config/starship.toml`
- **Shell config** → `~/.zshrc`
- **Terminal colors** → GNOME Terminal Preferences

## Requirements

- Linux with Zsh
- GNOME Terminal
- `curl`, `unzip`, `git`
