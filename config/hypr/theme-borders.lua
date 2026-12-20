-- ================================================================
--  Bordas das janelas seguindo o tema do Serpantinum
--
--  O Serpantinum não colore as bordas do compositor ("Compositor
--  borders are never themed" — docs de App theming), mas grava a
--  paleta ativa (preset ou cores do wallpaper via matugen) em
--  ~/.local/state/serpantinum/qs_colors.json.
--
--  Este módulo lê esse arquivo e aplica nas bordas. Um timer confere
--  a cada 2s se a paleta mudou (ler ~400 bytes é instantâneo) e só
--  reaplica quando mudou de fato.
--
--  Para escolher quais cores da paleta usar, edite PICK abaixo.
--  Cores disponíveis: base mantle crust surface0-2 overlay0-2
--  subtext0-1 text blue sapphire teal green yellow peach maroon
--  red pink mauve
-- ================================================================

local COLORS_FILE = (os.getenv("XDG_STATE_HOME") or (os.getenv("HOME") .. "/.local/state"))
    .. "/serpantinum/qs_colors.json"

local PICK = {
    active   = { "blue", "mauve" }, -- gradiente da janela com foco
    angle    = 45,
    inactive = "surface1",          -- janelas sem foco
    alpha_active   = "ee",          -- transparência (ff = opaco)
    alpha_inactive = "aa",
}

local last = nil

local function read_palette()
    local f = io.open(COLORS_FILE, "r")
    if not f then return nil, nil end
    local content = f:read("*a")
    f:close()
    local palette = {}
    for name, hex in content:gmatch('"([%w_]+)"%s*:%s*"#(%x%x%x%x%x%x)"') do
        palette[name] = hex:lower()
    end
    return palette, content
end

local function rgba(palette, name, alpha)
    local hex = palette[name]
    return hex and ("rgba(" .. hex .. alpha .. ")") or nil
end

local function apply(force)
    local palette, raw = read_palette()
    if not palette or (raw == last and not force) then return end
    last = raw

    local colors = {}
    for _, name in ipairs(PICK.active) do
        colors[#colors + 1] = rgba(palette, name, PICK.alpha_active)
    end
    local inactive = rgba(palette, PICK.inactive, PICK.alpha_inactive)
    if #colors == 0 or not inactive then return end

    hl.config({
        general = {
            col = {
                active_border   = #colors == 1 and colors[1] or { colors = colors, angle = PICK.angle },
                inactive_border = inactive,
            },
        },
    })
end

-- Aplica ao carregar a config e depois só quando a paleta mudar
apply(true)
hl.timer(function() apply(false) end, { timeout = 2000, type = "repeat" })

-- Permite forçar pelo terminal: hyprctl eval 'theme_borders_apply()'
function theme_borders_apply() apply(true) end
