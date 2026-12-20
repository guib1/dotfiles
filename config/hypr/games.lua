-- ================================================================
--  Ajustes para jogos (menos input lag)
--  https://wiki.hypr.land/configuring/extra/tearing/
-- ================================================================

-- Tearing: o jogo mostra cada quadro na hora, sem esperar o vsync do
-- compositor. Menos atraso entre mouse e tela. Só vale com o jogo em
-- tela cheia e nada por cima dele naquele monitor
-- (confira: hyprctl monitors -> tearingBlockedBy).
hl.config({ general = { allow_tearing = true } })

local GAMES = "^(cs2|steam_app_.*|gamescope)$"

hl.window_rule({
    name          = "games-tearing",
    match         = { class = GAMES },
    immediate     = true,          -- permite tearing
    idle_inhibit  = "fullscreen",  -- não bloquear/apagar a tela no meio da partida
})
