-- ================================================================
--  Binds no estilo Omarchy (baseado em basecamp/omarchy master)
--  Arquivos originais: config/hypr/bindings.conf
--                      default/hypr/bindings/{tiling-v2,utilities,media,clipboard}.conf
--  Os scripts "omarchy-*" foram substituídos por equivalentes
--  usando os programas instalados neste sistema.
--
--  ATENÇÃO: binds de menus, notificações, lock, screenshot e volume
--  são substituídas pelos painéis do Serpantinum em serpantinum.lua
--  (carregado depois deste arquivo). As versões daqui (fuzzel, mako...)
--  servem de fallback caso o serpantinum.lua seja removido.
-- ================================================================

local terminal = "kitty"
local browser  = "firefox"
local launcher = "fuzzel"
local editor   = terminal .. " -e nvim"
local files    = "ski"   -- gerenciador de arquivos (SUPER + SHIFT + F)

local exec = hl.dsp.exec_cmd
local ws   = require("workspaces")

-- helper: bind com descrição (equivalente ao "bindd" do Omarchy)
local function bind(keys, desc, action, flags)
    flags = flags or {}
    flags.description = desc
    return hl.bind(keys, action, flags)
end

-- WASD como setas: registra a bind com a seta E com a letra correspondente
local wasd = { left = "A", right = "D", up = "W", down = "S" }
local arrowKey = { left = "LEFT", right = "RIGHT", up = "UP", down = "DOWN" }
local function arrows(mods, desc, action, dirs)
    for _, d in ipairs(dirs or { "left", "right", "up", "down" }) do
        local a = action(d)
        bind(mods .. " + " .. arrowKey[d], desc .. " " .. d, a)
        bind(mods .. " + " .. wasd[d],     desc .. " " .. d .. " (wasd)", a)
    end
end

local function webapp(url)
    return exec(browser .. " --new-window '" .. url .. "'")
end

local function tui(cmd)
    return exec(terminal .. " --class TUI.float -e " .. cmd)
end

----------------------------------------------------------------
-- APLICATIVOS (config/hypr/bindings.conf)
----------------------------------------------------------------
bind("SUPER + RETURN",               "Terminal",           exec(terminal))
bind("SUPER + ALT + RETURN",         "Tmux",               exec(terminal .. [[ -e bash -c "tmux attach || tmux new -s Work"]]))
bind("SUPER + SHIFT + RETURN",       "Browser",            exec(browser))
bind("SUPER + SHIFT + F",            "File manager",       exec(files))
bind("SUPER + SHIFT + B",            "Browser",            exec(browser))
bind("SUPER + SHIFT + ALT + B",      "Browser (private)",  exec(browser .. " --private-window"))
bind("SUPER + SHIFT + M",            "Music",              exec("spotify"))
bind("SUPER + SHIFT + N",            "Editor",             exec(editor))
bind("SUPER + SHIFT + R",            "Docker",             tui("lazydocker"))
bind("SUPER + SHIFT + G",            "Signal",             exec("signal-desktop"))
bind("SUPER + SHIFT + O",            "Obsidian",           exec("obsidian"))
bind("SUPER + SHIFT + SLASH",        "Passwords",          exec("1password"))

bind("SUPER + SHIFT + I",            "ChatGPT",            webapp("https://chatgpt.com"))
bind("SUPER + SHIFT + ALT + I",      "Grok",               webapp("https://grok.com"))
bind("SUPER + SHIFT + C",            "Calendar",           webapp("https://calendar.google.com"))
bind("SUPER + SHIFT + E",            "Email",              webapp("https://mail.google.com"))
bind("SUPER + SHIFT + Y",            "YouTube",            webapp("https://youtube.com/"))
bind("SUPER + SHIFT + ALT + G",      "WhatsApp",           webapp("https://web.whatsapp.com/"))
bind("SUPER + SHIFT + CTRL + G",     "Google Messages",    webapp("https://messages.google.com/web/conversations"))
bind("SUPER + SHIFT + P",            "Google Photos",      webapp("https://photos.google.com/"))
bind("SUPER + SHIFT + X",            "X",                  webapp("https://x.com/"))
bind("SUPER + SHIFT + ALT + X",      "X Post",             webapp("https://x.com/compose/post"))

----------------------------------------------------------------
-- TILING (default/hypr/bindings/tiling-v2.conf)
----------------------------------------------------------------
bind("SUPER + Q", "Close window", hl.dsp.window.close())
bind("CTRL + ALT + DELETE", "Close all windows", function()
    for _, w in ipairs(hl.get_windows()) do
        hl.dispatch(hl.dsp.window.close({ window = "address:" .. w.address }))
    end
end)

bind("SUPER + J", "Toggle window split", hl.dsp.layout("togglesplit"))
bind("SUPER + P", "Pseudo window", hl.dsp.window.pseudo())
bind("SUPER + T", "Toggle window floating/tiling", hl.dsp.window.float({ action = "toggle" }))
bind("SUPER + F", "Full screen", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
bind("SUPER + CTRL + F", "Tiled full screen", hl.dsp.window.fullscreen_state({ internal = 0, client = 2 }))
bind("SUPER + ALT + F", "Full width", hl.dsp.window.fullscreen({ mode = "maximized" }))

-- Pop window out: flutua + fixa (pin) + centraliza; de novo volta ao tiling
bind("SUPER + O", "Pop window out (float & pin)", function()
    local w = hl.get_active_window()
    if not w then return end
    if w.floating and w.pinned then
        hl.dispatch(hl.dsp.window.pin({ action = "disable" }))
        hl.dispatch(hl.dsp.window.float({ action = "disable" }))
    else
        if not w.floating then
            hl.dispatch(hl.dsp.window.float({ action = "enable" }))
            hl.dispatch(hl.dsp.window.resize({ x = 1300, y = 900 }))
            hl.dispatch(hl.dsp.window.center())
        end
        hl.dispatch(hl.dsp.window.pin({ action = "enable" }))
    end
end)

-- Alterna layout entre dwindle e scrolling
bind("SUPER + L", "Toggle workspace layout", function()
    local new = hl.get_config("general.layout") == "dwindle" and "scrolling" or "dwindle"
    hl.config({ general = { layout = new } })
    hl.dispatch(exec("notify-send -u low 'Layout: " .. new .. "'"))
end)

-- Foco com setas
arrows("SUPER", "Focus", function(d) return hl.dsp.focus({ direction = d }) end)

-- Workspaces 1-10 POR MONITOR (ver workspaces.lua)
-- keycodes 10..19 = teclas 1..0, independente do layout
for i = 1, 10 do
    local key = "code:" .. (9 + i)
    bind("SUPER + " .. key,               "Switch to workspace " .. i,              ws.focus(i))
    bind("SUPER + SHIFT + " .. key,       "Move window to workspace " .. i,         ws.move_window(i))
    bind("SUPER + SHIFT + ALT + " .. key, "Move window silently to workspace " .. i, ws.move_window(i, false))
end

-- Scratchpad
bind("SUPER + E",       "Toggle scratchpad",          hl.dsp.workspace.toggle_special("scratchpad"))
bind("SUPER + ALT + E", "Move window to scratchpad",  hl.dsp.window.move({ workspace = "special:scratchpad", follow = false }))

-- TAB entre workspaces
bind("SUPER + TAB",         "Next workspace",     hl.dsp.focus({ workspace = "m+1" }))
bind("SUPER + SHIFT + TAB", "Previous workspace", hl.dsp.focus({ workspace = "m-1" }))
bind("SUPER + CTRL + TAB",  "Former workspace",   hl.dsp.focus({ workspace = "previous_per_monitor" }))

-- Mover workspace para outro monitor
local mon = { left = "l", right = "r", up = "u", down = "d" }
arrows("SUPER + SHIFT + ALT", "Move workspace to monitor", function(d) return hl.dsp.workspace.move({ monitor = mon[d] }) end)

-- Mover janela para outro monitor
arrows("SUPER + SHIFT + CTRL", "Move window to monitor", function(d) return ws.move_window_to_monitor(mon[d]) end)

-- Trocar janela de lugar
-- No mosaico troca a janela de lugar; se a janela estiver flutuando, move 50px
local floatStep = { left = { -50, 0 }, right = { 50, 0 }, up = { 0, -50 }, down = { 0, 50 } }
arrows("SUPER + SHIFT", "Swap / move window", function(d)
    return function()
        local w = hl.get_active_window()
        if w and w.floating then
            hl.dispatch(hl.dsp.window.move({ x = floatStep[d][1], y = floatStep[d][2], relative = true }))
        else
            hl.dispatch(hl.dsp.window.swap({ direction = d }))
        end
    end
end)

-- ALT+TAB entre janelas do workspace
bind("ALT + TAB", "Focus on next window", function()
    hl.dispatch(hl.dsp.window.cycle_next())
    hl.dispatch(hl.dsp.window.alter_zorder({ mode = "top" }))
end)
bind("ALT + SHIFT + TAB", "Focus on previous window", function()
    hl.dispatch(hl.dsp.window.cycle_next({ next = false }))
    hl.dispatch(hl.dsp.window.alter_zorder({ mode = "top" }))
end)

-- Monitores
bind("CTRL + ALT + TAB",         "Focus on next monitor",     hl.dsp.focus({ monitor = "+1" }))
bind("CTRL + ALT + SHIFT + TAB", "Focus on previous monitor", hl.dsp.focus({ monitor = "-1" }))

-- Redimensionar (code:20 = tecla "-", code:21 = tecla "=")
bind("SUPER + code:20",         "Expand window left", hl.dsp.window.resize({ x = -100, y = 0,    relative = true }), { repeating = true })
bind("SUPER + code:21",         "Shrink window left", hl.dsp.window.resize({ x = 100,  y = 0,    relative = true }), { repeating = true })
bind("SUPER + SHIFT + code:20", "Shrink window up",   hl.dsp.window.resize({ x = 0,    y = -100, relative = true }), { repeating = true })
bind("SUPER + SHIFT + code:21", "Expand window down", hl.dsp.window.resize({ x = 0,    y = 100,  relative = true }), { repeating = true })

-- Mouse
bind("SUPER + mouse_down", "Scroll active workspace forward",  hl.dsp.focus({ workspace = "m+1" }))
bind("SUPER + mouse_up",   "Scroll active workspace backward", hl.dsp.focus({ workspace = "m-1" }))
bind("SUPER + mouse:272",  "Move window",   hl.dsp.window.drag(),   { mouse = true })
bind("SUPER + mouse:273",  "Resize window", hl.dsp.window.resize(), { mouse = true })

-- Grupos (abas)
bind("SUPER + G",       "Toggle window grouping",          hl.dsp.group.toggle())
bind("SUPER + ALT + G", "Move active window out of group", hl.dsp.window.move({ out_of_group = true }))

arrows("SUPER + ALT", "Move window to group", function(d) return hl.dsp.window.move({ into_group = d }) end)

bind("SUPER + ALT + TAB",         "Next window in group",     hl.dsp.group.next())
bind("SUPER + ALT + SHIFT + TAB", "Previous window in group", hl.dsp.group.prev())
arrows("SUPER + CTRL", "Move grouped window focus", function(d)
    return d == "left" and hl.dsp.group.prev() or hl.dsp.group.next()
end, { "left", "right" })
bind("SUPER + ALT + mouse_down",  "Next window in group",     hl.dsp.group.next())
bind("SUPER + ALT + mouse_up",    "Previous window in group", hl.dsp.group.prev())

for i = 1, 5 do
    bind("SUPER + ALT + code:" .. (9 + i), "Switch to group window " .. i, hl.dsp.group.active({ index = i }))
end

----------------------------------------------------------------
-- CLIPBOARD (default/hypr/bindings/clipboard.conf)
----------------------------------------------------------------
bind("SUPER + C", "Universal copy",  hl.dsp.send_shortcut({ mods = "CTRL",  key = "Insert", window = "activewindow" }))
bind("SUPER + V", "Universal paste", hl.dsp.send_shortcut({ mods = "SHIFT", key = "Insert", window = "activewindow" }))
bind("SUPER + X", "Universal cut",   hl.dsp.send_shortcut({ mods = "CTRL",  key = "X",      window = "activewindow" }))
bind("SUPER + CTRL + V", "Clipboard manager",
    exec("cliphist list | " .. launcher .. " --dmenu -p 'Clipboard: ' | cliphist decode | wl-copy"))

----------------------------------------------------------------
-- UTILITÁRIOS (default/hypr/bindings/utilities.conf)
----------------------------------------------------------------
local systemMenu = [[
choice=$(printf "Bloquear\nSuspender\nSair\nReiniciar\nDesligar\n" | fuzzel --dmenu -p "Sistema: ")
case "$choice" in
  Bloquear)  loginctl lock-session || hyprlock ;;
  Suspender) systemctl suspend ;;
  Sair)      hyprctl dispatch 'hl.dsp.exit()' ;;
  Reiniciar) systemctl reboot ;;
  Desligar)  systemctl poweroff ;;
esac
]]

-- Menus
bind("SUPER + SPACE",  "Launch apps",      exec(launcher))
bind("SUPER + ESCAPE", "System menu",      exec(systemMenu))
bind("XF86PowerOff",   "Power menu",       exec(systemMenu), { locked = true })
bind("SUPER + K",      "Show key bindings",
    exec([[hyprctl binds | awk -F': ' '/^\s*description:/{print $2}' | ]] .. launcher .. [[ --dmenu -p "Binds: " >/dev/null]]))
bind("XF86Calculator", "Calculator", exec("gnome-calculator"))

-- Estética
bind("SUPER + SHIFT + SPACE", "Toggle top bar", exec("pkill -SIGUSR1 waybar || waybar"))
bind("SUPER + BACKSPACE", "Toggle window transparency",
    hl.dsp.window.set_prop({ prop = "opaque", value = "toggle" }))

local gapsOff = false
bind("SUPER + SHIFT + BACKSPACE", "Toggle window gaps", function()
    gapsOff = not gapsOff
    if gapsOff then
        hl.config({ general = { gaps_in = 0, gaps_out = 0, border_size = 0 } })
    else
        hl.config({ general = { gaps_in = 5, gaps_out = 20, border_size = 2 } })
    end
end)

-- Notificações (mako)
bind("SUPER + COMMA",               "Dismiss last notification",      exec("makoctl dismiss"))
bind("SUPER + SHIFT + COMMA",       "Dismiss all notifications",      exec("makoctl dismiss --all"))
bind("SUPER + CTRL + COMMA",        "Toggle silencing notifications", exec("makoctl mode -t do-not-disturb; pkill -RTMIN+10 waybar"))
bind("SUPER + ALT + COMMA",         "Invoke last notification",       exec("makoctl invoke"))
bind("SUPER + SHIFT + ALT + COMMA", "Restore last notification",      exec("makoctl restore"))

-- Toggles
bind("SUPER + CTRL + I", "Toggle locking on idle",
    exec([[if pkill -x hypridle; then notify-send -u low "Bloqueio por inatividade desligado"; else hypridle & notify-send -u low "Bloqueio por inatividade ligado"; fi; pkill -RTMIN+9 waybar]]))
bind("SUPER + CTRL + N", "Toggle nightlight",
    exec([[pkill -x hyprsunset || hyprsunset -t 4000]]))

-- Capturas
local shotDir = [["$(xdg-user-dir PICTURES 2>/dev/null || echo $HOME/Pictures)"]]
bind("PRINT", "Screenshot", exec(
    [[d=]] .. shotDir .. [[; mkdir -p "$d"; f="$d/screenshot-$(date +%F_%H-%M-%S).png"; ]] ..
    [[grim -g "$(slurp)" "$f" && wl-copy < "$f" && notify-send -u low "Screenshot salvo e copiado" "$f"]]))
bind("SHIFT + PRINT", "Screenshot (full screen)", exec(
    [[d=]] .. shotDir .. [[; mkdir -p "$d"; f="$d/screenshot-$(date +%F_%H-%M-%S).png"; ]] ..
    [[grim "$f" && wl-copy < "$f" && notify-send -u low "Screenshot salvo e copiado" "$f"]]))
bind("SUPER + MENU", "Screenshot", exec(
    [[d=]] .. shotDir .. [[; mkdir -p "$d"; f="$d/screenshot-$(date +%F_%H-%M-%S).png"; ]] ..
    [[grim -g "$(slurp)" "$f" && wl-copy < "$f" && notify-send -u low "Screenshot salvo e copiado" "$f"]]))
bind("SUPER + PRINT", "Color picker", exec("pkill hyprpicker || hyprpicker -a"))

-- Informações sem waybar
bind("SUPER + CTRL + ALT + T", "Show time",
    exec([[notify-send -u low "    $(date +"%A %H:%M  ·  %d %B %Y  ·  Semana %V")"]]))

-- Painéis de controle
bind("SUPER + CTRL + M", "Audio controls",     exec("pavucontrol"))
bind("SUPER + CTRL + B", "Bluetooth controls", exec("blueman-manager"))
bind("SUPER + CTRL + W", "Wifi controls",      tui("nmtui"))
bind("SUPER + CTRL + T", "Activity",           tui("btop"))

-- Zoom
local zoom = 1
bind("SUPER + CTRL + Z", "Zoom in", function()
    zoom = zoom + 1
    hl.config({ cursor = { zoom_factor = zoom } })
end)
bind("SUPER + CTRL + ALT + Z", "Reset zoom", function()
    zoom = 1
    hl.config({ cursor = { zoom_factor = 1 } })
end)

-- Bloquear
bind("SUPER + CTRL + L", "Lock system", exec("loginctl lock-session || hyprlock"))

----------------------------------------------------------------
-- MÍDIA (default/hypr/bindings/media.conf)
----------------------------------------------------------------
local rl = { locked = true, repeating = true }
local l  = { locked = true }

bind("XF86AudioRaiseVolume", "Volume up",        exec("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), rl)
bind("XF86AudioLowerVolume", "Volume down",      exec("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      rl)
bind("XF86AudioMute",        "Mute",             exec("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     l)
bind("XF86AudioMicMute",     "Mute microphone",  exec("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   l)
bind("XF86MonBrightnessUp",   "Brightness up",   exec("brightnessctl -e4 -n2 set 5%+"), rl)
bind("XF86MonBrightnessDown", "Brightness down", exec("brightnessctl -e4 -n2 set 5%-"), rl)
bind("SHIFT + XF86MonBrightnessUp",   "Brightness maximum", exec("brightnessctl set 100%"), rl)
bind("SHIFT + XF86MonBrightnessDown", "Brightness minimum", exec("brightnessctl set 1%"),   rl)

-- Ajuste preciso de 1% com ALT
bind("ALT + XF86AudioRaiseVolume",  "Volume up precise",       exec("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 1%+"), rl)
bind("ALT + XF86AudioLowerVolume",  "Volume down precise",     exec("wpctl set-volume @DEFAULT_AUDIO_SINK@ 1%-"),      rl)
bind("ALT + XF86MonBrightnessUp",   "Brightness up precise",   exec("brightnessctl -e4 -n2 set 1%+"), rl)
bind("ALT + XF86MonBrightnessDown", "Brightness down precise", exec("brightnessctl -e4 -n2 set 1%-"), rl)

bind("XF86AudioNext",  "Next track",     exec("playerctl next"),       l)
bind("XF86AudioPause", "Pause",          exec("playerctl play-pause"), l)
bind("XF86AudioPlay",  "Play",           exec("playerctl play-pause"), l)
bind("XF86AudioPrev",  "Previous track", exec("playerctl previous"),   l)
