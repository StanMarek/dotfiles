#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
PACKAGES=(nvim tmux cmux aerospace sketchybar iterm zed ghostty)

info()  { printf "\033[1;34m[info]\033[0m  %s\n" "$1"; }
ok()    { printf "\033[1;32m[ok]\033[0m    %s\n" "$1"; }
warn()  { printf "\033[1;33m[warn]\033[0m  %s\n" "$1"; }
error() { printf "\033[1;31m[error]\033[0m %s\n" "$1"; }

# ── Backup existing configs ──────────────────────────────
backup_if_exists() {
    local src="$1" pkg="$2"
    if [[ -e "$src" && ! -L "$src" ]]; then
        mkdir -p "$BACKUP_DIR/$pkg"
        cp -R "$src" "$BACKUP_DIR/$pkg/"
        info "Backed up $src"
    fi
}

BACKUP_TARGETS=(
    "nvim:.config/nvim"
    "tmux:.config/tmux"
    "cmux:.config/cmux"
    "aerospace:.aerospace.toml"
    "sketchybar:.config/sketchybar"
    "iterm:.config/iterm2"
    "zed:.config/zed"
    "ghostty:.config/ghostty"
)

HAS_EXISTING=false
for entry in "${BACKUP_TARGETS[@]}"; do
    pkg="${entry%%:*}"
    path="${entry#*:}"
    if [[ -e "$HOME/$path" && ! -L "$HOME/$path" ]]; then
        HAS_EXISTING=true
        break
    fi
done

if [[ "$HAS_EXISTING" == true ]]; then
    info "Backing up existing configs to $BACKUP_DIR"
    for entry in "${BACKUP_TARGETS[@]}"; do
        pkg="${entry%%:*}"
        path="${entry#*:}"
        backup_if_exists "$HOME/$path" "$pkg"
    done
    ok "Backup complete at $BACKUP_DIR"
fi

# ── Homebrew ──────────────────────────────────────────────
if ! command -v brew &>/dev/null; then
    info "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    eval "$(/opt/homebrew/bin/brew shellenv)"
    ok "Homebrew installed"
else
    ok "Homebrew already installed"
fi

# ── GNU Stow ─────────────────────────────────────────────
if ! command -v stow &>/dev/null; then
    info "Installing GNU Stow..."
    brew install stow
    ok "Stow installed"
else
    ok "Stow already installed"
fi

# ── Stow packages ────────────────────────────────────────
info "Stowing dotfile packages..."
for pkg in "${PACKAGES[@]}"; do
    if [[ -d "$DOTFILES_DIR/$pkg" ]]; then
        info "Stowing $pkg..."
        stow -d "$DOTFILES_DIR" -t "$HOME" --adopt "$pkg" 2>/dev/null || true
        ok "$pkg stowed"
    else
        warn "$pkg directory not found, skipping"
    fi
done

# ── Show diffs (adopt pulls existing files into repo) ────
if git -C "$DOTFILES_DIR" diff --quiet 2>/dev/null; then
    ok "No differences between repo and existing configs"
else
    warn "Existing configs differ from repo versions!"
    echo ""
    git -C "$DOTFILES_DIR" diff --stat
    echo ""
    info "Your existing configs were adopted into the repo."
    info "Review the diffs above, then choose:"
    echo "  Keep YOUR configs:  cd ~/dotfiles && git add -A && git commit -m 'adopt local configs'"
    echo "  Keep REPO configs:  cd ~/dotfiles && git checkout -- ."
    echo "  Cherry-pick:        cd ~/dotfiles && git diff <file>  # then edit as needed"
    echo ""
    info "Backups are at: $BACKUP_DIR"
fi

# ── tmux plugins ─────────────────────────────────────────
if [[ -d "$HOME/.config/tmux" ]]; then
    info "Installing tmux plugins via TPM..."
    TPM_DIR="$HOME/.config/tmux/plugins/tpm"
    if [[ ! -d "$TPM_DIR" ]]; then
        git clone https://github.com/tmux-plugins/tpm "$TPM_DIR"
    fi
    TMUX_PLUGIN_MANAGER_PATH="$HOME/.config/tmux/plugins" \
        "$TPM_DIR/bin/install_plugins" 2>/dev/null || warn "TPM install failed — run prefix+I in tmux"

    # Copy custom Material Darker theme into catppuccin plugin
    CATPPUCCIN_THEMES="$HOME/.config/tmux/plugins/catppuccin-tmux/themes"
    CUSTOM_THEME="$HOME/.config/tmux/themes/catppuccin_material-darker_tmux.conf"
    if [[ -d "$CATPPUCCIN_THEMES" && -f "$CUSTOM_THEME" ]]; then
        cp "$CUSTOM_THEME" "$CATPPUCCIN_THEMES/"
        ok "Custom catppuccin Material Darker theme installed"
    fi

    ok "tmux plugins installed"
fi

# ── SketchyBar helper ────────────────────────────────────
HELPER_DIR="$HOME/.config/sketchybar/helper"
if [[ -f "$HELPER_DIR/helper.c" ]]; then
    info "Compiling SketchyBar helper..."
    (cd "$HELPER_DIR" && make)
    ok "SketchyBar helper compiled"
fi

# ── Neovim plugins ───────────────────────────────────────
if command -v nvim &>/dev/null; then
    info "Installing Neovim plugins (lazy.nvim will bootstrap)..."
    nvim --headless "+Lazy! sync" +qa 2>/dev/null || warn "Neovim plugin sync — open nvim to complete"
    ok "Neovim plugins installed"
fi

# ── Raycast ───────────────────────────────────────────────
warn "Raycast must be configured manually — see raycast/README.md"

# ── Done ──────────────────────────────────────────────────
echo ""
ok "Dotfiles installed! You may need to restart your shell."
echo ""
info "Post-install reminders:"
echo "  1. Import Raycast config manually (see raycast/README.md)"
echo "  2. Set iTerm2 color scheme: Preferences > Profiles > Colors > Import"
echo "  3. Log in to GitHub CLI: gh auth login"
echo "  4. Restart SketchyBar: brew services restart sketchybar"
