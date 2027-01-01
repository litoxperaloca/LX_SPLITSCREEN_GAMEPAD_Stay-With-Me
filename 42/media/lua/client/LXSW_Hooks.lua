--[[
    LX_SPLITSCREEN_GAMEPAD_Stay-With-Me - quien esta tocando que.

    Todo lo que una persona elige (menu, rueda, inventario, barra lateral) corre con esa persona como actor: asi el
    original, que pregunta por BridgeData.owner(), le contesta a quien corresponde y no siempre al jugador 1.
]]

require "LXSW_Core"

-- Envuelve una funcion global o de una tabla. Devuelve false si no existe en esta version del juego o del mod.
local function wrap(owner, name, make)
    local original = type(owner) == "table" and owner[name]
    if type(original) ~= "function" then return false end
    owner[name] = make(original)
    return true
end
LXSW.wrap = wrap

local function numOf(player)
    if type(player) == "number" then return player end
    return player and LXSW.isOne(player) and player:getPlayerNum() or nil
end

-- =====================================================================
-- Menus contextuales y ruedas: elegir una opcion es dar una orden
-- =====================================================================

local function chosen(field)
    return function(original)
        return function(self, ...) return LXSW.command(self[field], original, self, ...) end
    end
end

for _, name in ipairs({ "onMouseUp", "onJoypadDown", "onJoypadDirLeft" }) do wrap(ISContextMenu, name, chosen("player")) end
for _, name in ipairs({ "onMouseDown", "onJoypadButtonReleased" }) do wrap(ISRadialMenu, name, chosen("playerNum")) end

-- =====================================================================
-- El inventario de ella en el botin de cada uno
-- =====================================================================
-- BridgeInventory.shown es "se ve su inventario": el original lo usa para no abrirlo y cerrarlo en el limite de la
-- distancia. Es uno solo y aca hay una ventana por jugador: se guarda y se repone por jugador.

local shown = {}

local function withPage(num, fn, ...)
    if num == nil or BridgeInventory == nil or LXSW.online() then return LXSW.as(num, fn, ...) end
    BridgeInventory.shown = shown[num] == true
    local a, b, c, d = LXSW.as(num, fn, ...)
    shown[num] = BridgeInventory.shown == true
    BridgeInventory.shown = shown[0] or shown[1] or shown[2] or shown[3] or false
    return a, b, c, d
end

local function byPage(original) return function(self, ...) return withPage(self and self.player, original, self, ...) end end
local function byAction(original)
    return function(self, ...) return LXSW.as(self and numOf(self.character), original, self, ...) end
end
local function byFirst(original) return function(player, ...) return LXSW.as(numOf(player), original, player, ...) end end
local function bySecond(original) return function(a, player, ...) return LXSW.as(numOf(player), original, a, player, ...) end end
local function byThird(original) return function(a, b, player, ...) return LXSW.as(numOf(player), original, a, b, player, ...) end end
local function menuOf(original) return function(player, ...) return withPage(numOf(player), original, player, ...) end end

-- OnGameStart: el original envuelve parte de esto recien ahi, y lo nuestro tiene que quedar por afuera.
local function hookInventory()
    if LXSW.inventoryHooked then return end
    LXSW.inventoryHooked = true
    for _, name in ipairs({ "refreshBackpacks", "update", "canPutIn" }) do wrap(ISInventoryPage, name, byPage) end
    for _, name in ipairs({ "refreshContainer", "transferItemsByWeight", "canPutIn", "lootAll", "renderdetails" }) do
        wrap(ISInventoryPane, name, byPage)
    end
    wrap(ISInventoryTransferAction, "new", bySecond)
    for _, name in ipairs({ "isValid", "start", "update", "perform", "stop" }) do wrap(ISInventoryTransferAction, name, byAction) end
    wrap(ISTransferAction, "transferItem", bySecond)
    wrap(ISInventoryPaneContextMenu, "getContainers", byFirst)
    wrap(ISInventoryPaneContextMenu, "onMoveItemsTo", byThird)
    wrap(ISInventoryPaneContextMenu, "onPutItems", bySecond)
    wrap(ISInventoryPaneContextMenu, "createMenu", menuOf)
    wrap(ISInventoryPaneContextMenu, "createMenuNoItems", menuOf)
    wrap(ISWorldObjectContextMenu, "createMenu", menuOf)
    wrap(ISWorldObjectContextMenu, "onSleep", bySecond)
    wrap(ISWorldObjectContextMenu, "onSleepWalkToComplete", byFirst)
    wrap(ISFluidContainerMenu, "emptyFluidContainer", byFirst)
    wrap(ISHotbar, "doMenuFromInventory", byFirst)
    wrap(ISVehicleMenu, "showRadialMenu", byFirst)
    wrap(ISVehicleMenu, "showRadialMenuOutside", byFirst)
end
Events.OnGameStart.Add(hookInventory)

-- =====================================================================
-- Ordenes y a quien sigue
-- =====================================================================

-- Decirle "veni conmigo" por cualquier camino (menu, rueda, ventana, llamarla, sumarla al encontrarla) termina aca.
wrap(Bridge, "setMode", function(original)
    return function(mode, ...)
        if mode == "follow" and LXSW.actor() ~= nil then LXSW.follow() end
        return original(mode, ...)
    end
end)

-- Las opciones que no son un trabajo suyo sino un ajuste: no cambian quien manda.
local SETTINGS = {
    onFollow = true, onCall = true, onWindowKey = true, onButton = true, onRename = true, onRenameDone = true, onReport = true,
    onEquip = true, onKeepSide = true, onKeepDistance = true, onCombat = true, onTorch = true, onGunUse = true,
    onAmmoReserve = true, onGunMelee = true, onGunReloadIdle = true, onGunMagCare = true, onFindRin = true, onToggleMark = true,
    onToggleDoorIgnore = true, onGoodbye = true,
}
if BridgeMenu then
    local names = {}
    for name, fn in pairs(BridgeMenu) do
        if type(fn) == "function" and name:match("^on%u") and not name:match("Menu$") and not SETTINGS[name] then names[#names + 1] = name end
    end
    for _, name in ipairs(names) do
        wrap(BridgeMenu, name, function(original)
            return function(...)
                if LXSW.actor() ~= nil then LXSW.order() end
                return original(...)
            end
        end)
    end
end

-- Teclado y barra lateral son del jugador 1.
local function ofFirst(original) return function(...) return LXSW.command(0, original, ...) end end
for _, name in ipairs({ "onWindowKey", "onButton", "onButtonMenu" }) do wrap(BridgeMenu, name, ofFirst) end
for name, event in pairs({ onKeyPressed = "OnKeyStartPressed", onKeyRepeat = "OnKeyKeepPressed", onKeyReleased = "OnKeyPressed" }) do
    local original = BridgeRadial and BridgeRadial[name]
    -- Ya esta anotada en el evento por referencia: hay que cambiarla tambien ahi.
    if wrap(BridgeRadial, name, ofFirst) then
        Events[event].Remove(original)
        Events[event].Add(BridgeRadial[name])
    end
end
