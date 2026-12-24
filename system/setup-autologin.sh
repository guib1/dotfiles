#!/usr/bin/env bash
# Autologin no tty1 + Hyprland automático.
# Instala o drop-in do getty@tty1.service com --autologin guib.
# O ~/.bash_profile detecta o tty1 e roda `start-hyprland`.
#
# Uso: sudo ./setup-autologin.sh
set -euo pipefail

[[ $EUID -eq 0 ]] || { echo "Rode com sudo: sudo $0"; exit 1; }

DIR=$(cd "$(dirname "$0")" && pwd)
SRC="$DIR/getty-autologin.conf"
DST_DIR=/etc/systemd/system/getty@tty1.service.d
DST="$DST_DIR/autologin.conf"

echo "==> Instalando $DST"
install -d "$DST_DIR"
if [[ -f $DST ]] && ! cmp -s "$SRC" "$DST"; then
    cp "$DST" "$DST.bak-$(date +%Y%m%d-%H%M%S)"
fi
install -m 644 "$SRC" "$DST"

systemctl daemon-reload

echo "==> ExecStart atual do getty@tty1:"
systemctl cat getty@tty1 | grep -E '^#.*autologin|^ExecStart='

echo
echo "Pronto. No próximo boot o tty1 faz login sozinho e sobe o Hyprland."
echo "O Hyprland não é reiniciado agora para não derrubar sua sessão."
