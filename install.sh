#!/usr/bin/env bash
# dotfiles installer — run this on a fresh machine
#   git clone https://github.com/atvimpel/dotfiles.git ~/dotfiles
#   cd ~/dotfiles && ./install.sh
#
# or copy this file (plus the whole dotfiles repo) to a usb stick and run it
# straight from the stick on the new pc.

set -euo pipefail

REPO_URL="https://github.com/atvimpel/dotfiles.git"
REPO_DIR="$HOME/dotfiles"

# --- if we were run from a usb stick (or anywhere that isn't the real repo),
# --- clone the real repo first and operate on that ---
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
if [ "$SCRIPT_DIR" != "$REPO_DIR" ] && [ ! -f "$REPO_DIR/install.sh" ]; then
    echo ":: dotfiles not found at $REPO_DIR — cloning from github"
    if [ -d "$REPO_DIR" ]; then
        rm -rf "$REPO_DIR"
    fi
    git clone "$REPO_URL" "$REPO_DIR"
fi

DOTDIR="$REPO_DIR"

echo ":: dotfiles installer"
echo "   target: $DOTDIR"
echo ""

# --- helper: install packages ---
install_pkgs() {
    local file="$1"
    local label="$2"
    if [ ! -f "$DOTDIR/homes/$file" ]; then
        echo "  ! $label list not found, skipping"
        return
    fi
    if ! command -v pacman &>/dev/null; then
        echo "  ! pacman not found, skipping $label install"
        return
    fi
    echo "  installing $label..."
    sudo pacman -S --needed --noconfirm - < "$DOTDIR/homes/$file" 2>/dev/null || true
}

install_aur() {
    local file="$1"
    if [ ! -f "$DOTDIR/homes/$file" ]; then
        echo "  ! AUR list not found, skipping"
        return
    fi
    if ! command -v yay &>/dev/null && ! command -v paru &>/dev/null; then
        echo "  ! no AUR helper found, skipping AUR install"
        return
    fi
    local helper
    helper="$(command -v yay || command -v paru)"
    echo "  installing AUR packages with $helper..."
    $helper -S --needed --noconfirm - < "$DOTDIR/homes/$file" 2>/dev/null || true
}

# --- symlink helpers ---
link_dir() {
    local src="$1"
    local dst="$2"
    if [ -L "$dst" ]; then
        if [ "$(readlink "$dst")" = "$src" ]; then
            return  # already linked correctly
        fi
        rm "$dst"
    elif [ -e "$dst" ]; then
        echo "  backing up $dst -> ${dst}.bak"
        mv "$dst" "${dst}.bak"
    fi
    ln -sf "$src" "$dst"
    echo "  linked $src -> $dst"
}

link_file() {
    local src="$1"
    local dst="$2"
    if [ -L "$dst" ]; then
        if [ "$(readlink "$dst")" = "$src" ]; then
            return
        fi
        rm "$dst"
    elif [ -e "$dst" ]; then
        echo "  backing up $dst -> ${dst}.bak"
        mv "$dst" "${dst}.bak"
    fi
    ln -sf "$src" "$dst"
    echo "  linked $src -> $dst"
}

# --- main ---

# 1. packages
install_pkgs "packages-pacman.txt" "pacman"
install_aur "packages-aur.txt"

# 2. ensure ~/.config exists
mkdir -p "$HOME/.config"

# 3. symlink config dirs (most apps get their whole folder linked)
for pkg in btop cava hypr input-remapper-2 kitty MangoHud matugen nvim qt5ct qt6ct rofi systemd uwsm vkBasalt vkSumi waybar waypaper xsettingsd; do
    if [ -d "$DOTDIR/$pkg" ]; then
        link_dir "$DOTDIR/$pkg" "$HOME/.config/$pkg"
    fi
done

# 4. shared-files dirs (gtk-3.0, gtk-4.0, swaync, swayosd) — symlink individual files
for pkg in gtk-3.0 gtk-4.0 swaync swayosd; do
    if [ -d "$DOTDIR/$pkg" ]; then
        mkdir -p "$HOME/.config/$pkg"
        for f in "$DOTDIR/$pkg/"*; do
            fname="$(basename "$f")"
            link_file "$f" "$HOME/.config/$pkg/$fname"
        done
    fi
done

# 5. root-level files
if [ -f "$DOTDIR/homes/.zshrc" ]; then
    link_file "$DOTDIR/homes/.zshrc" "$HOME/.zshrc"
fi

# 6. wallpapers (gitignored — keep large images out of the repo; stow the dir itself)
if [ -d "$DOTDIR/wallpapers" ] && { [ -L "$HOME/wallpapers" ] || [ ! -e "$HOME/wallpapers" ]; }; then
    link_dir "$DOTDIR/wallpapers" "$HOME/wallpapers"
fi

# 7. systemd user units — enable + start so your services come back up
mkdir -p "$HOME/.config/systemd/user"
if [ -d "$DOTDIR/.config/systemd/user" ]; then
    for f in "$DOTDIR/.config/systemd/user/"*.service; do
        [ -e "$f" ] || continue
        name="$(basename "$f")"
        link_file "$f" "$HOME/.config/systemd/user/$name"
    done
fi

systemctl --user daemon-reload 2>/dev/null || true
for s in bitchord-addon bitchord-webdav ssh-tunnel uptime-kuma vaultwarden vimpel vimpel-panel waybar-cava; do
    if [ -f "$HOME/.config/systemd/user/$s.service" ]; then
        systemctl --user enable --now "$s" 2>/dev/null || echo "  ! $s failed to start"
    fi
done

echo ""
echo "done. run 'matugen image ~/wallpapers/<your-wallpaper>' to regenerate colors."
echo "then: sudo tailscale up   (tailscale state was rsynced over separately)"
