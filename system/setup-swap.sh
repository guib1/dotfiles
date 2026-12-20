#!/usr/bin/env bash
# Configura 16 GB de swap: 8 GB de zram (RAM comprimida, rápida) + 8 GB de
# arquivo no SSD (reserva quando o zram encher). Baseado no Arch Wiki:
#   https://wiki.archlinux.org/title/Zram
#   https://wiki.archlinux.org/title/Swap#Swap_file
#
# Uso: sudo ./setup-swap.sh
#
# O arquivo de swap passa a valer na hora. O zram maior vale a partir do
# próximo boot (redimensionar o zram agora obrigaria a esvaziar os 4 GB
# atuais de volta para a RAM, o que pode travar o sistema com pouca memória).
set -euo pipefail

[[ $EUID -eq 0 ]] || { echo "Rode com sudo: sudo $0"; exit 1; }

SWAPFILE=/swapfile
SWAPSIZE=8G

echo "==> zram: 4 GB -> 8 GB (vale no próximo boot)"
cat > /etc/systemd/zram-generator.conf <<'EOF'
# zram: swap comprimida na RAM (zstd comprime ~3x)
[zram0]
zram-size = min(ram, 8192)
compression-algorithm = zstd
swap-priority = 100
EOF

echo "==> Arquivo de swap de $SWAPSIZE em $SWAPFILE (prioridade menor que o zram)"
if [[ ! -f $SWAPFILE ]]; then
    mkswap --file "$SWAPFILE" --size "$SWAPSIZE" -L swapfile
fi
chmod 600 "$SWAPFILE"
if ! grep -qE "^$SWAPFILE\s" /etc/fstab; then
    cp /etc/fstab "/etc/fstab.backup-$(date +%Y%m%d-%H%M%S)"
    echo "$SWAPFILE none swap defaults,pri=10 0 0" >> /etc/fstab
fi
swapon --priority 10 "$SWAPFILE" 2>/dev/null || true

echo "==> Ajustes do kernel para zram (Arch Wiki)"
cat > /etc/sysctl.d/99-vm-zram-parameters.conf <<'EOF'
# Usar swap em zram é barato, então o kernel pode usá-la mais cedo
vm.swappiness = 180
vm.watermark_boost_factor = 0
vm.watermark_scale_factor = 125
# zram não se beneficia de ler páginas vizinhas
vm.page-cluster = 0
EOF
sysctl --system >/dev/null

echo
swapon --show
echo
echo "Pronto. Total após reiniciar: 8 GB zram + 8 GB arquivo = 16 GB."
