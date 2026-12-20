-- ================================================================
--  Integração com o Serpantinum (shell em Quickshell)
--
--  O Serpantinum substitui: waybar (barra), mako (notificações),
--  hypridle/hyprlock (idle e tela de bloqueio), fuzzel (lançador)
--  e cliphist (clipboard). Este arquivo:
--    1. inicia o shell junto com o Hyprland
--    2. troca as binds estilo Omarchy para os painéis do Serpantinum
--  Carregado DEPOIS do bindings.lua (ver hyprland.lua).
--
--  Comandos úteis: `serpantinum --help`, `serpantinum msg --help`
--  Docs: https://serpantinum.dev
-- ================================================================

local S = "serpantinum "

-- Autostart do shell (barra, notificações, idle, lock, wallpaper...)
hl.on("hyprland.start", function()
    hl.exec_cmd("serpantinumd start")
end)

-- Ícones/tema dos apps Qt seguem o shell
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")

-- Troca uma bind existente: remove a antiga e registra a nova
local function rebind(keys, desc, cmd, flags)
    hl.unbind(keys)
    flags = flags or {}
    flags.description = desc
    hl.bind(keys, hl.dsp.exec_cmd(cmd), flags)
end

local l  = { locked = true }
local rl = { locked = true, repeating = true }

-- SUPER+Q inteligente: os painéis do shell não são janelas, e sim "layers"
-- (camadas sobre a tela). Se houver um painel aberto, fecha o painel;
-- senão, fecha a janela ativa.
--
-- Painéis (lançador, configurações, clipboard, calendário...) ficam no nível
-- OVERLAY (3). Wallpaper (0), widgets da área de trabalho (1), barra e dock (2)
-- ficam abaixo, então widgets/barras novos não confundem a detecção.
-- No overlay, só as bordas de hover e os avisos passageiros não contam.
local OVERLAY = 3
local NOT_PANELS = {
    ["qs-floating-edge"] = true, -- bordas invisíveis de hover
    ["qs-popups"]        = true, -- avisos de notificação / OSD (somem sozinhos)
}

function serpantinum_overlay_open()
    for _, layer in ipairs(hl.get_layers()) do
        local ns = layer.namespace or ""
        if layer.layer == OVERLAY and ns:match("^qs%-") and not NOT_PANELS[ns] then
            return true
        end
    end
    return false
end

hl.unbind("SUPER + Q")
hl.bind("SUPER + Q", function()
    if serpantinum_overlay_open() then
        hl.dispatch(hl.dsp.exec_cmd(S .. "msg close"))
    else
        hl.dispatch(hl.dsp.window.close())
    end
end, { description = "Close panel or window" })

-- Menus / painéis (mesmas teclas do Omarchy)
rebind("SUPER + SPACE",                "Launch apps",          S .. "msg toggle launcher")
rebind("SUPER + ALT + SPACE",          "Serpantinum settings", S .. "settings toggle")
rebind("SUPER + ESCAPE",               "System menu",          S .. "msg toggle system")
rebind("SUPER + K",                    "Show key bindings",    S .. "msg toggle settings keybinds")
rebind("SUPER + CTRL + V",             "Clipboard manager",    S .. "msg toggle clipboard")
rebind("SUPER + SHIFT + SPACE",        "Toggle top bar",       S .. "msg bar autohide")
rebind("SUPER + CTRL + SPACE",         "Wallpaper picker",     S .. "msg toggle wallpaper")
rebind("SUPER + SHIFT + CTRL + SPACE", "Theme / appearance",   S .. "settings appearance")
rebind("SUPER + ALT + M",              "Music player",         S .. "msg toggle music")
rebind("SUPER + ALT + C",              "Calendar",             S .. "msg toggle calendar")

-- Notificações
rebind("SUPER + COMMA",         "Notification center",            S .. "msg toggle notifications")
rebind("SUPER + SHIFT + COMMA", "Dismiss all notifications",      S .. "msg notifications clear")
rebind("SUPER + CTRL + COMMA",  "Toggle silencing notifications", S .. "set notifications dnd toggle")
hl.unbind("SUPER + ALT + COMMA")          -- eram do mako
hl.unbind("SUPER + SHIFT + ALT + COMMA")

-- Painéis de controle
rebind("SUPER + CTRL + M", "Audio controls", S .. "msg toggle volume")
rebind("SUPER + CTRL + W", "Wifi controls",  S .. "msg toggle network wifi")
rebind("SUPER + CTRL + T", "Activity",       S .. "msg toggle system")

-- Idle e bloqueio ("caffeine" ligado = não bloqueia por inatividade)
rebind("SUPER + CTRL + I", "Toggle locking on idle", S .. "set idle caffeine toggle")
rebind("SUPER + CTRL + L", "Lock system",            S .. "lock", l)
rebind("XF86PowerOff",     "Power menu",             S .. "msg toggle system", l)

-- Capturas (com editor satty no SHIFT)
rebind("PRINT",                 "Screenshot",               S .. "screenshot", l)
rebind("SHIFT + PRINT",         "Screenshot (full screen)", S .. "screenshot --full", l)
rebind("CTRL + PRINT",          "Screenshot + edit",        S .. "screenshot --edit", l)

-- Volume com OSD do shell
rebind("XF86AudioRaiseVolume", "Volume up",       S .. "volume raise", rl)
rebind("XF86AudioLowerVolume", "Volume down",     S .. "volume lower", rl)
rebind("XF86AudioMute",        "Mute",            S .. "volume mute-toggle", l)
rebind("XF86AudioMicMute",     "Mute microphone", S .. "volume mic-toggle", l)
