#!/bin/bash
# Mostra um ícone quando as notificações estão silenciadas (modo do-not-disturb do mako)

if makoctl mode 2>/dev/null | grep -qx do-not-disturb; then
  echo '{"text": "󰂛", "tooltip": "Notifications silenced", "class": "active"}'
else
  echo '{"text": ""}'
fi
