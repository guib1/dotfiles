-- ================================================================
--  Regras de janela por app, no estilo Omarchy
--  (baseado em default/hypr/apps/system.lua e default/hypr/windows.lua)
-- ================================================================

-- Nautilus: leve transparência (ativo 0.985 / inativo 0.96), igual ao Omarchy
hl.window_rule({
    name    = "nautilus-transparent",
    match   = { class = "org.gnome.Nautilus" },
    opacity = "0.985 0.96",
})

-- Pré-visualização com Espaço (sushi) flutua
hl.window_rule({
    name   = "nautilus-previewer-float",
    match  = { class = "org.gnome.NautilusPreviewer" },
    float  = true,
    center = true,
    size   = "875 600",
})

-- Diálogos de abrir/salvar arquivos flutuam centralizados
hl.window_rule({
    name   = "file-dialogs-float",
    match  = {
        class = "(org.gnome.Nautilus|xdg-desktop-portal-gtk)",
        title = "^(Open.*Files?|Open [Ff]older.*|Save.*Files?|Save.*As|Save|All Files|.*wants to (open|save).*|[Cc]hoose.*|Abrir.*|Salvar.*|Escolh.*)",
    },
    float  = true,
    center = true,
    size   = "875 600",
})

-- Janelas TUI abertas pelas binds (btop, nmtui, lazydocker...) flutuam
hl.window_rule({
    name   = "tui-float",
    match  = { class = "TUI.float" },
    float  = true,
    center = true,
    size   = "875 600",
})
