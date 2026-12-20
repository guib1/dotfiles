#!/usr/bin/env bash
# Instala os dotfiles criando symlinks em ~/.config
# Uso: ./install.sh
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"

link() {
    local src="$1" dst="$2"
    if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
        echo "ok      $dst"
        return
    fi
    if [[ -e "$dst" || -L "$dst" ]]; then
        local bak="$dst.backup-$(date +%Y%m%d-%H%M%S)"
        mv "$dst" "$bak"
        echo "backup  $dst -> $bak"
    fi
    mkdir -p "$(dirname "$dst")"
    ln -s "$src" "$dst"
    echo "link    $dst -> $src"
}

# Filtro do git: tira dados privados (IP/cidade/operadora que o Serpantinum
# grava para o clima) do settings.json antes de cada commit. Ver .gitattributes
git -C "$DOTFILES" config filter.serp-private.clean "jq --indent 4 'del(.general.location)'"
git -C "$DOTFILES" config filter.serp-private.smudge cat

# Cada pasta em config/ vira ~/.config/<pasta>
for dir in "$DOTFILES"/config/*/; do
    name="$(basename "$dir")"
    link "$DOTFILES/config/$name" "$CONFIG/$name"
done

# Visual GTK igual ao Omarchy (tema escuro + ícones Adwaita)
if command -v gsettings >/dev/null && [[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
    gsettings set org.gnome.desktop.interface gtk-theme "Adwaita-dark"
    gsettings set org.gnome.desktop.interface color-scheme "prefer-dark"
    gsettings set org.gnome.desktop.interface icon-theme "Adwaita"
    echo "gtk     tema escuro aplicado"
fi

# Serpantinum (shell): instalado via pacote em packaging/serpantinum
if ! command -v serpantinum >/dev/null; then
    echo
    echo "AVISO   Serpantinum não está instalado. Para instalar:"
    echo "          cd $DOTFILES/packaging/serpantinum && makepkg -si"
fi

# Recarrega o Hyprland se estiver rodando
if command -v hyprctl >/dev/null && [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
    hyprctl reload >/dev/null && echo "hypr    recarregado"
fi
