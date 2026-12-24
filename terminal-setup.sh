#!/usr/bin/env bash
set -e

echo "==> Starting terminal setup..."

# ── 0. Check for Zsh ─────────────────────────────────────────────────────────
if ! ZSH_PATH="$(command -v zsh)"; then
  echo "Error: zsh is not installed. Install it first (e.g. sudo apt install zsh)." >&2
  exit 1
fi

# ── 1. Install Starship ──────────────────────────────────────────────────────
echo "==> Installing Starship..."
mkdir -p "$HOME/.local/bin"
curl -sS https://starship.rs/install.sh | sh -s -- --yes --bin-dir "$HOME/.local/bin"

# ── 2. Configure ~/.zshrc ────────────────────────────────────────────────────
echo "==> Configuring ~/.zshrc..."

ZSHRC="$HOME/.zshrc"

# Add ~/.local/bin to PATH if not already there
if ! grep -q 'export PATH="$HOME/.local/bin:$PATH"' "$ZSHRC" 2>/dev/null; then
  echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$ZSHRC"
fi

# Add starship init if not already there
if ! grep -q 'starship init zsh' "$ZSHRC" 2>/dev/null; then
  echo 'eval "$(starship init zsh)"' >> "$ZSHRC"
fi

# ── 3. Create Starship config ────────────────────────────────────────────────
echo "==> Writing Starship config..."
mkdir -p "$HOME/.config"
cat > "$HOME/.config/starship.toml" << 'EOF'
[directory]
truncation_length = 0
truncate_to_repo = false
fish_style_pwd_dir_length = 0
style = "bold cyan"
home_symbol = "HOME_PLACEHOLDER"

[git_branch]
style = "bold purple"

[git_status]
style = "bold red"
ahead = "⇡${count}"
behind = "⇣${count}"
modified = "!${count}"
untracked = "?${count}"
staged = "+${count}"
deleted = "✘${count}"
conflicted = "=${count}"

[character]
success_symbol = "[❯](bold yellow)"
error_symbol = "[❯](bold red)"
EOF

# Replace placeholder with actual home directory path
sed -i "s|HOME_PLACEHOLDER|$HOME|" "$HOME/.config/starship.toml"

# ── 4. Install JetBrainsMono Nerd Font ───────────────────────────────────────
echo "==> Installing JetBrainsMono Nerd Font..."
FONT_DIR="$HOME/.local/share/fonts/JetBrainsMono"
mkdir -p "$FONT_DIR"
TMP_ZIP=$(mktemp /tmp/JetBrainsMono-XXXXXX.zip)
curl -fL "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip" -o "$TMP_ZIP"
unzip -o "$TMP_ZIP" -d "$FONT_DIR"
rm "$TMP_ZIP"
fc-cache -fv "$HOME/.local/share/fonts" > /dev/null 2>&1
echo "    Font installed."

# ── 5. Configure GNOME Terminal ──────────────────────────────────────────────
if command -v gsettings &>/dev/null; then
  echo "==> Configuring GNOME Terminal..."
  PROFILE=$(gsettings get org.gnome.Terminal.ProfilesList default | tr -d \')
  BASE="org.gnome.Terminal.Legacy.Profile:/org/gnome/terminal/legacy/profiles:/:$PROFILE/"

  gsettings set $BASE background-color      '#1e1e1e'
  gsettings set $BASE foreground-color      '#d4d4d4'
  gsettings set $BASE cursor-background-color '#d4d4d4'
  gsettings set $BASE cursor-foreground-color '#1e1e1e'
  gsettings set $BASE cursor-colors-set     true
  gsettings set $BASE cursor-blink-mode     'on'
  gsettings set $BASE cursor-shape          'block'
  gsettings set $BASE font                  'JetBrainsMono Nerd Font 12'
  gsettings set $BASE use-system-font       false
  gsettings set $BASE use-theme-colors      false
  # Start Zsh even if it is not the system default shell
  gsettings set $BASE custom-command        "$ZSH_PATH"
  gsettings set $BASE use-custom-command    true
  echo "    GNOME Terminal configured."
else
  echo "    GNOME Terminal not found, skipping."
fi

echo ""
echo "✓ Setup complete! Open a new terminal to see everything applied,"
echo "or run the following to switch this one to Zsh now:"
echo "    exec zsh"
