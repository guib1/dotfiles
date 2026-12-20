#!/usr/bin/env bash
# Modo jogo do Serpantinum: deixa o shell mais leve enquanto um jogo está aberto.
# Chamado automaticamente pelo hypr/games.lua. Uso manual: gamemode-serpantinum.sh on|off|status
#
#  on : salva o estado atual e então
#       - liga o "não perturbe" (popups por cima do jogo bloqueiam o tearing)
#       - esconde o dock
#       - desliga o blur do shell
#       - pausa wallpaper em vídeo
#  off: restaura exatamente o que estava antes
set -u

STATE="${XDG_RUNTIME_DIR:-/tmp}/serpantinum-gamemode.state"
command -v serpantinum >/dev/null || exit 0

on() {
    [[ -f "$STATE" ]] && exit 0   # já está ligado
    {
        echo "dnd=$(serpantinum info notifications dnd)"
        echo "dock=$(serpantinum info dock enabled)"
        echo "blur=$(serpantinum config get theme.blurBackground true)"
    } > "$STATE"

    serpantinum set notifications dnd on
    serpantinum set dock enabled off
    serpantinum config set theme.blurBackground false
    serpantinum set wallpaper pause >/dev/null 2>&1
}

off() {
    [[ -f "$STATE" ]] || exit 0   # não estava ligado
    # shellcheck disable=SC1090
    source "$STATE"
    rm -f "$STATE"

    [[ "${dnd:-false}" == "true" ]]  && serpantinum set notifications dnd on || serpantinum set notifications dnd off
    [[ "${dock:-true}" == "true" ]]  && serpantinum set dock enabled on      || serpantinum set dock enabled off
    serpantinum config set theme.blurBackground "${blur:-true}"
    serpantinum set wallpaper play >/dev/null 2>&1
}

case "${1:-}" in
    on)     on ;;
    off)    off ;;
    status) [[ -f "$STATE" ]] && { echo "modo jogo: ligado"; cat "$STATE"; } || echo "modo jogo: desligado" ;;
    *)      echo "uso: $0 on|off|status" >&2; exit 1 ;;
esac
