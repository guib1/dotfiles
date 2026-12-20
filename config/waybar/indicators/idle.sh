#!/bin/bash
# Mostra um ícone quando o bloqueio por inatividade (hypridle) está desligado

if pgrep -x hypridle >/dev/null; then
  echo '{"text": ""}'
else
  echo '{"text": "󱫖", "tooltip": "Idle lock disabled", "class": "active"}'
fi
