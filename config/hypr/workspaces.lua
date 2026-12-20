-- ================================================================
--  Workspaces por monitor (estilo Omarchy)
--
--  Cada monitor tem suas próprias workspaces 1-10. Internamente o
--  Hyprland numera tudo junto, então cada monitor ganha um bloco:
--    bloco 0 -> ids 1-10, bloco 1 -> ids 11-20, ...
--  SUPER + 3 vai para a "3" do monitor focado.
--
--  Os monitores são identificados pela descrição (marca/modelo/serial),
--  não pela porta, então trocar o cabo de entrada não bagunça nada.
-- ================================================================

local SLOTS = 10

-- Descrição (veja `hyprctl monitors`) -> bloco
local BLOCKS = {
    ["GIGA-BYTE TECHNOLOGY CO. LTD. GS25F2 25185B024274"] = 0, -- principal: 1-10
    ["AOC 2250W"]                                         = 1, -- secundário: 11-20
}

local M = {}

-- Prende cada workspace ao seu monitor; a "1" de cada um é a padrão
for desc, block in pairs(BLOCKS) do
    for slot = 1, SLOTS do
        hl.workspace_rule({
            workspace = tostring(block * SLOTS + slot),
            monitor   = "desc:" .. desc,
            default   = slot == 1,
        })
    end
end

-- Bloco de um monitor; monitores desconhecidos ganham o próximo bloco livre
local function block_of(monitor)
    local b = BLOCKS[monitor.description or ""]
    if b then return b end
    local max = -1
    for _, v in pairs(BLOCKS) do if v > max then max = v end end
    return max + 1 + monitor.id
end

local function block_of_id(id)
    return (id - 1) // SLOTS
end

local function regular(ws)
    return ws and not ws.special and ws.id > 0
end

-- Se a workspace existe em outro monitor, traz ela de volta para este
local function reclaim(monitor, id)
    local ws = hl.get_workspace(id)
    if ws and ws.monitor and ws.monitor.name ~= monitor.name then
        hl.dispatch(hl.dsp.workspace.move({ workspace = tostring(id), monitor = monitor.name }))
    end
end

function M.id(monitor, slot)
    return block_of(monitor) * SLOTS + slot
end

-- Ir para a workspace N do monitor focado
function M.focus(slot)
    return function()
        local mon = hl.get_active_monitor()
        if not mon then return end
        local id = M.id(mon, slot)
        reclaim(mon, id)
        hl.dispatch(hl.dsp.focus({ workspace = tostring(id) }))
    end
end

-- Mover a janela ativa para a workspace N do monitor focado
function M.move_window(slot, follow)
    return function()
        local mon = hl.get_active_monitor()
        if not mon or not hl.get_active_window() then return end
        local id = M.id(mon, slot)
        reclaim(mon, id)
        hl.dispatch(hl.dsp.window.move({ workspace = tostring(id), follow = follow ~= false }))
    end
end

-- Mover a janela ativa para o monitor numa direção (cai na workspace visível dele)
function M.move_window_to_monitor(dir)
    return function()
        local target = hl.get_monitor(dir)
        if target then
            hl.dispatch(hl.dsp.window.move({ monitor = target.name }))
        end
    end
end

-- Arruma o estado: workspaces com janelas no monitor "errado" são
-- renumeradas para o bloco do monitor onde estão (janelas não pulam
-- de tela), e cada monitor passa a mostrar uma workspace sua.
function M.reconcile()
    for _, ws in ipairs(hl.get_workspaces()) do
        if regular(ws) and ws.monitor and (ws.windows or 0) > 0 then
            local block = block_of(ws.monitor)
            if block_of_id(ws.id) ~= block then
                local wanted = block * SLOTS + (ws.id - 1) % SLOTS + 1
                local candidates = { wanted }
                for s = 1, SLOTS do candidates[#candidates + 1] = block * SLOTS + s end
                for _, id in ipairs(candidates) do
                    if not hl.get_workspace(id) then
                        hl.dispatch(hl.dsp.workspace.change_id({ workspace = tostring(ws.id), id = id }))
                        break
                    end
                end
            end
        end
    end

    local focused = hl.get_active_monitor()
    for _, mon in ipairs(hl.get_monitors()) do
        local active = mon.active_workspace
        if regular(active) and block_of_id(active.id) ~= block_of(mon) then
            hl.dispatch(hl.dsp.focus({ monitor = mon.name }))
            hl.dispatch(hl.dsp.focus({ workspace = tostring(block_of(mon) * SLOTS + 1) }))
        end
    end
    if focused then
        hl.dispatch(hl.dsp.focus({ monitor = focused.name }))
    end
end

hl.on("hyprland.start", M.reconcile)
hl.on("config.reloaded", M.reconcile)
hl.on("monitor.added", function()
    hl.timer(M.reconcile, { type = "oneshot", timeout = 500 })
end)

return M
