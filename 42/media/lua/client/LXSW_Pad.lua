--[[
    LX_SPLITSCREEN_GAMEPAD_Stay-With-Me - ayudas de mando: avisos, menu completo, marcar zonas y teclado en pantalla.
]]
require "LXSW_Core"
require "LXSW_Hooks"
require "ISUI/ISContextMenu"
require "ISUI/ISTextEntryBox"

local floor, max, min = math.floor, math.max, math.min

function LXSW.text(key, ...) return getText("UI_LXSW_" .. key, ...) end
function LXSW.log(text) print("[LX Stay With Me] " .. tostring(text)) end

function LXSW.note(num, text)
    local p = LXSW.human(num)
    if p then p:setHaloNote(text, 220, 220, 220, 250) end
end

function LXSW.focus(num, element)
    if not LXSW.hasPad(num) then return false end
    setJoypadFocus(num, element)
    return true
end

-- A quien se le puede devolver el mando: algo que sigue abierto y no es un menu de paso.
function LXSW.usable(focus)
    if not focus or not focus.javaObject or not focus:isReallyVisible() then return nil end
    if LXSW.isA(focus, ISContextMenu) or LXSW.isA(focus, ISRadialMenu) or focus.Type == "LXSW_Wheel" then return nil end
    return focus
end

-- Deja una ventana adentro de la parte de ese jugador, centrada.
function LXSW.center(element, num)
    local left, top, w, h = LXSW.area(num)
    element:setX(floor(left + max(0, (w - element:getWidth()) / 2)))
    element:setY(floor(top + max(0, (h - element:getHeight()) / 2)))
end

-- =====================================================================
-- El menu completo de ella, en la mitad de quien lo pide
-- =====================================================================

function LXSW.fullMenu(num)
    local left, top, w, h = LXSW.viewport(num)
    local context = ISContextMenu.get(num, left + w / 2, top + h / 2)
    if not context then return false end
    LXSW.as(num, function()
        if BridgeMeet and BridgeMeet.unjoined and BridgeMeet.unjoined() then
            if BridgeMeet.menuHandler then BridgeMeet.menuHandler(num, context, {}, false) end
        else
            BridgeMenu.fill(context, num, true)
        end
    end)
    if context:isEmpty() then
        context:setVisible(false)
        return false
    end
    context:setX(left + max(0, (w - context:getWidth()) / 2))
    context:setY(top + max(0, (h - context:getHeight()) / 2))
    if LXSW.hasPad(num) then
        context.mouseOver = 1
        setJoypadFocus(num, context)
    end
    return true
end

-- =====================================================================
-- Marcar una zona (hogar, trabajos)
-- =====================================================================
-- El original ya sabe marcar con mando, pero toma el mando solo si se uso despues que el mouse: con otra persona en el
-- mouse casi nunca pasa. Y un clic de esa persona movia o cancelaba lo que estaba marcando esta.

local function deaf() return false end

local function takeArea(ui)
    local num = ui and ui.playerNum
    if ui then
        for _, name in ipairs({ "showReason", "confirmReplace" }) do LXSW.asking(ui, name, num) end
        local close = ui.close
        ui.close = function(self, ...)
            close(self, ...)
            local focus = getJoypadFocus(num) -- el juego vuelve al anterior aunque ya no exista
            if focus and not LXSW.usable(focus) then setJoypadFocus(num, nil) end
        end
    end
    local joypad = num and getJoypadData(num)
    if not joypad then return ui end
    if not ui.controller and (num ~= 0 or LXSW.wheelUsed == num) then
        ui.controller = true
        setJoypadFocus(num, ui)
        ui.joypadFocus = joypad
        updateJoypadFocus(joypad)
    end
    if not ui.controller then return ui end
    if LXSW.split() then
        for _, name in ipairs({ "onMouseDownOutside", "onMouseMoveOutside", "onMouseUpOutside", "onRightMouseDownOutside" }) do ui[name] = deaf end
        -- El candado del clic derecho es para todos: el que marca con mando tiene el foco, no lo necesita.
        ISWorldObjectContextMenu.disableWorldMenu = false
    end
    LXSW.note(num, LXSW.text("area"))
    return ui
end

if BridgeHome then LXSW.wrap(BridgeHome, "beginSelect", function(original) return function(...) return takeArea(original(...)) end end) end
if BridgeWorkSelect then LXSW.wrap(BridgeWorkSelect, "begin", function(original) return function(...) return takeArea(original(...)) end end) end

-- =====================================================================
-- Escribir con mando
-- =====================================================================

local OVERRIDES = { "accept", "hide", "setX", "setY" }

-- El teclado del juego mide mas que media pantalla de 1280: se le angostan las teclas mientras se usa.
local function squeeze(osk, width)
    local k, was = width / osk.width, {}
    if k >= 1 then return was end
    local function narrow(element)
        local x, w = element:getX(), element:getWidth()
        was[#was + 1] = { element, x, w }
        element:setX(floor(x * k))
        element:setWidth(floor(w * k))
    end
    for _, key in pairs(osk.keyPanel:getChildren()) do narrow(key) end
    narrow(osk.keyPanel)
    narrow(osk.entry)
    narrow(osk)
    return was
end

-- entry: la caja que se escribe; back: a quien vuelve el mando; done(entry): despues de aceptar.
function LXSW.write(num, entry, back, done)
    local joypad = getJoypadData(num)
    if not joypad then return false end
    if OnScreenKeyboard.IsVisible() then
        LXSW.note(num, LXSW.text("keyboard_busy"))
        return false
    end
    local osk = OnScreenKeyboard.Show(num, entry, joypad)
    local left, top, w, h = LXSW.area(num)
    local keys, accepted = squeeze(osk, w - 8), false
    osk.accept = function(o)
        accepted = true
        ISOnScreenKeyboard.accept(o)
    end
    osk.hide = function(o)
        ISOnScreenKeyboard.hide(o)
        for _, name in ipairs(OVERRIDES) do osk[name] = nil end
        for _, was in ipairs(keys) do
            was[1]:setX(was[2])
            was[1]:setWidth(was[3])
        end
        entry:unfocus()
        setJoypadFocus(num, back)
        if accepted and done then LXSW.command(num, done, entry) end
    end
    local full = getCore():getScreenHeight()
    osk.setX = function(o) ISUIElement.setX(o, max(0, min(getCore():getScreenWidth() - o.width, left + (w - o.width) / 2))) end
    osk.setY = function(o, y) ISUIElement.setY(o, y - full + top + h) end
    osk.prevFocus = back
    joypad.focus = osk
    return true
end
