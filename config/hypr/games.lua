-- ================================================================
--  Ajustes para jogos (menos input lag) + MODO JOGO automático
--  https://wiki.hypr.land/configuring/extra/tearing/
-- ================================================================

-- Tearing: o jogo mostra cada quadro na hora, sem esperar o vsync do
-- compositor. Menos atraso entre mouse e tela. Só vale com o jogo em
-- tela cheia e nada por cima dele naquele monitor
-- (confira: hyprctl monitors -> tearingBlockedBy).
hl.config({ general = { allow_tearing = true } })

-- Jogos reconhecidos (regex para a regra de janela)
local GAMES = "^(cs2|steam_app_.*|gamescope)$"

-- Mesma lista, para o Lua
local function is_game(class)
    class = class or ""
    return class == "cs2" or class == "gamescope" or class:match("^steam_app_") ~= nil
end

hl.window_rule({
    name          = "games-tearing",
    match         = { class = GAMES },
    immediate     = true,          -- permite tearing
    idle_inhibit  = "fullscreen",  -- não bloquear/apagar a tela no meio da partida
})

-- ----------------------------------------------------------------
-- MODO JOGO: enquanto houver um jogo aberto
--   Hyprland   : sem animações, sem blur, sem sombras
--   Serpantinum: não perturbe, sem dock, sem blur, wallpaper pausado
--                (scripts/gamemode-serpantinum.sh)
-- Ao fechar o último jogo, tudo volta ao que era antes.
-- Manual: hyprctl eval 'gamemode_set(true)'  /  gamemode_set(false)
-- ----------------------------------------------------------------
local SCRIPT = os.getenv("HOME") .. "/.config/hypr/scripts/gamemode-serpantinum.sh"
local active = false
local saved = nil

function gamemode_set(on)
    if on == active then return end
    active = on

    if on then
        saved = {
            anim   = hl.get_config("animations.enabled"),
            blur   = hl.get_config("decoration.blur.enabled"),
            shadow = hl.get_config("decoration.shadow.enabled"),
        }
        hl.config({
            animations = { enabled = false },
            decoration = { blur = { enabled = false }, shadow = { enabled = false } },
        })
        hl.exec_cmd(SCRIPT .. " on")
        hl.exec_cmd("notify-send -u low 'Modo jogo ligado' 'Animações e efeitos desligados'")
    else
        local s = saved or { anim = true, blur = true, shadow = true }
        hl.config({
            animations = { enabled = s.anim },
            decoration = { blur = { enabled = s.blur }, shadow = { enabled = s.shadow } },
        })
        hl.exec_cmd(SCRIPT .. " off")
        hl.exec_cmd("notify-send -u low 'Modo jogo desligado' 'Efeitos restaurados'")
    end
end

local function game_open()
    for _, w in ipairs(hl.get_windows()) do
        if is_game(w.class) then return true end
    end
    return false
end

-- Reavalia pouco depois do evento (ao fechar, a janela ainda aparece na lista)
local function recheck()
    hl.timer(function() gamemode_set(game_open()) end, { timeout = 500, type = "oneshot" })
end

hl.on("window.open",  recheck)
hl.on("window.close", recheck)
hl.on("window.class", recheck)   -- jogos que mudam a classe depois de abrir

-- Ao (re)carregar a config: se já tem jogo aberto, liga
recheck()
