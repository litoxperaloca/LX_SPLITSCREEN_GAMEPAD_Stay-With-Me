--[[
    LX_SPLITSCREEN_GAMEPAD_Stay-With-Me - las ventanas de ella, de quien las abre.

    Cada ventana recuerda quien la abrio (lxNum): se ubica en su mitad, muestra lo suyo y toma su mando. Las
    medidas del original ya vienen calculadas para esa mitad (LXSW.screenW/H), pero empezando en 0,0.
]]
require "LXSW_Core"
require "LXSW_Hooks"
require "LXSW_Pad"
require "LXSW_Nav"
require "ISUI/ISModalDialog"
require "ISUI/ISTextBox"

local max, min = math.max, math.min
local wrap, usable = LXSW.wrap, LXSW.usable

-- =====================================================================
-- De quien es
-- =====================================================================

local function ownerOf(element)
    while element.parent do element = element.parent end
    return element.lxNum
end
LXSW.ownerOf = ownerOf

-- Deja un elemento adentro de la parte de ese jugador, lo mas cerca posible de donde estaba.
function LXSW.inside(element, num)
    local left, top, w, h = LXSW.area(num)
    element:setX(max(left, min(element:getX(), left + w - element:getWidth())))
    element:setY(max(top, min(element:getY(), top + h - element:getHeight())))
end

-- El primer cuadro: recien ahi el original termino de acomodarla.
local function arrive(win)
    win.lxFresh = nil
    local num = win.lxNum
    if LXSW.split() then
        local left, top = LXSW.area(num)
        win:setX(win:getX() + left)
        win:setY(win:getY() + top)
        LXSW.inside(win, num)
    end
    if win.player ~= nil then win.player = num end -- novedades y avisos: a quien devolverle el mando
    if not LXSW.hasPad(num) then return end
    win.lxPrev = usable(getJoypadFocus(num))
    if win.player ~= nil then win.prevFocus = win.lxPrev end
    LXSW.Nav.attach(win)
    setJoypadFocus(num, win)
end

local function release(win)
    local num = win.lxNum
    if num == nil then return end
    local mine = win.lxPad and (getJoypadFocus(num) == win or win.lxCombo ~= nil)
    LXSW.Nav.detach(win)
    win.lxPrev = usable(win.lxPrev)
    if win.player ~= nil then win.prevFocus = win.lxPrev end
    if mine then setJoypadFocus(num, win.lxPrev) end
end

-- El original acomoda la ventana contra los bordes de la pantalla: por un momento la mitad del jugador es "la pantalla".
local function localized(original)
    return function(self, ...)
        local num = self.lxNum
        if num == nil or self.lxFresh or self.lxLocal or not LXSW.split() then return LXSW.as(num, original, self, ...) end
        local left, top = LXSW.area(num)
        self.lxLocal = true
        self:setX(self:getX() - left)
        self:setY(self:getY() - top)
        local ok, err = pcall(LXSW.as, num, original, self, ...)
        self:setX(self:getX() + left)
        self:setY(self:getY() + top)
        self.lxLocal = nil
        if not ok then error(err, 0) end
    end
end

local function asOwner(original) return function(self, ...) return LXSW.as(ownerOf(self), original, self, ...) end end
local function byOwner(original) return function(self, ...) return LXSW.command(ownerOf(self) or 0, original, self, ...) end end

local WINDOWS = { BridgeWindowMain or false, BridgeReportWindow or false, BridgeAppearance and BridgeAppearance.Window or false,
    BridgeEquipWindow or false, BridgeNewsWindow or false, BridgeWarnWindow or false, BridgeSeatPuppetWindow or false }
local PARTS = { BridgeWindowInfo or false, BridgeWindowSettings or false, BridgeInfoSettingsTab or false, BridgeLootList or false,
    BridgeLootSettings or false, BridgeSkillList or false, BridgeWindowSkills or false, BridgeOrderList or false, BridgeOrder or false,
    BridgeChoresTab or false, BridgeChoresList or false, BridgeHomeTab or false, BridgeHomeChoresTab or false, BridgeReportTab or false,
    BridgeAppearanceBody or false, BridgeAppearanceFace or false, BridgeAppearanceDetails or false, BridgeAppearanceHair or false,
    BridgeAppearanceBeard or false, BridgeAppearanceMakeup or false, BridgeAppearanceForm or false, BridgeEquipSlot or false,
    BridgeEquipSuperSlot or false, BridgeEquipPopup or false }

-- Lo que hace y dibuja cada pedazo es para el dueño de la ventana. Java llama a cada uno por separado: no alcanza
-- con envolver la ventana. Solo lo que la clase define de verdad, no lo heredado del juego.
local function ownMethods(class)
    local events, frames = {}, {}
    for name, fn in pairs(class) do
        if type(fn) == "function" and type(name) == "string" then
            if name:match("^onMouseMove") or name == "onMouseWheel" or name == "prerender" or name == "render" or name == "update" then
                frames[#frames + 1] = name
            elseif name:match("^on%u") then
                events[#events + 1] = name
            end
        end
    end
    for _, name in ipairs(events) do wrap(class, name, byOwner) end
    for _, name in ipairs(frames) do wrap(class, name, asOwner) end
end
for _, class in ipairs(PARTS) do if class then ownMethods(class) end end

for _, class in ipairs(WINDOWS) do
    if class then
        ownMethods(class)
        wrap(class, "addToUIManager", function(original)
            return function(self, ...)
                if self.lxNum == nil then self.lxNum, self.lxFresh = LXSW.num(), true end
                -- El juego en pausa apaga los botones del mando, y las novedades y los avisos pausan.
                if class == BridgeNewsWindow or class == BridgeWarnWindow then self.activeWhilePaused = true end
                return original(self, ...)
            end
        end)
        wrap(class, "prerender", function(original)
            return function(self, ...)
                if self.lxFresh then arrive(self) end
                return original(self, ...)
            end
        end)
        wrap(class, "removeFromUIManager", function(original)
            return function(self, ...)
                original(self, ...)
                release(self)
            end
        end)
        for _, name in ipairs({ "fitHeight", "relayout", "applyScaleRevision", "saveGeometry" }) do
            if type(rawget(class, name)) == "function" then wrap(class, name, localized) end
        end
        if type(rawget(class, "close")) == "function" then wrap(class, "close", asOwner) end
    end
end
if BridgeEquip then
    wrap(BridgeEquip, "savePosition", function(original)
        local save = localized(original)
        return function(win) if win then return save(win) end end
    end)
end

-- Al cambiar el tamaño de la interfaz el original arma las hojas al ancho que pide el texto, aunque no entre.
if BridgeWindow then
    wrap(BridgeWindow, "neededSize", function(original)
        return function(...) return min(original(...), LXSW.screenW() - 20) end
    end)
end

-- =====================================================================
-- Una ventana, varias personas: se la lleva quien la pide
-- =====================================================================

local function shared(owner, name, instance, byNumber)
    wrap(owner, name, function(original)
        return function(a, ...)
            if LXSW.online() then return original(a, ...) end
            local num = byNumber and a or LXSW.num()
            local win = instance()
            if win and win.lxNum ~= nil then
                if win.lxNum ~= num then
                    win:close()
                elseif win.lxPad and not LXSW.isA(getJoypadFocus(num), getmetatable(win)) then
                    setJoypadFocus(num, win) -- quedo abierta y sin el mando: se lo devuelve en vez de cerrarla
                    return win
                end
            end
            return LXSW.as(num, original, a, ...)
        end
    end)
end
if BridgeWindow then shared(BridgeWindow, "toggle", function() return BridgeWindow.instance end) end
if BridgeAppearance then shared(BridgeAppearance, "open", function() return BridgeAppearance.instance end) end
if BridgeNews then shared(BridgeNews, "show", function() return BridgeNews.instance end) end
if BridgeEquip then
    shared(BridgeEquip, "toggle", function() return BridgeEquip.instance end, true)
    shared(BridgeEquip, "open", function() return BridgeEquip.instance end, true)
end

-- Muere, o se va: sus ventanas de ella se cierran.
function LXSW.closeWindows(num)
    for _, win in ipairs({ BridgeWindow and BridgeWindow.instance or false, BridgeAppearance and BridgeAppearance.instance or false,
        BridgeEquip and BridgeEquip.instance or false, BridgeReport and BridgeReport.window or false,
        BridgeSeatPuppetWindow and BridgeSeatPuppetWindow.instance or false }) do
        if win and win.lxNum == num then win:close() end
    end
end

-- =====================================================================
-- Preguntas y nombres
-- =====================================================================
-- El original las abre donde esta el mouse. Se anotan las que aparecen mientras corre una accion de ella y se le dan
-- a quien la pidio. Las de otros mods o del juego no se tocan.

local caught = nil

for _, class in ipairs({ ISModalDialog, ISTextBox }) do
    wrap(class, "addToUIManager", function(original)
        return function(self, ...)
            if caught then caught[#caught + 1] = self end
            return original(self, ...)
        end
    end)
end

-- Un texto largo en un solo renglon hace un cartel mas ancho que media pantalla: se parte y se achica el cartel.
local function fold(modal, num)
    if not LXSW.isA(modal, ISModalDialog) or type(modal.text) ~= "string" then return end
    local _, _, w = LXSW.area(num)
    if modal:getWidth() <= w then return end
    local tm, font = getTextManager(), UIFont.Small
    local most = min(520, w - 60)
    modal.text = tm:WrapText(font, modal.text, most, 20, "...")
    local lines = 1
    for _ in string.gmatch(modal.text, "\n") do lines = lines + 1 end
    modal:setWidth(most + 40)
    modal:setHeight(20 + lines * tm:getFontHeight(font) + 20 + 32)
    local middle = modal:getWidth() / 2
    for button, x in pairs({ [modal.ok or 0] = middle - 50, [modal.yes or 0] = middle - 105, [modal.no or 0] = middle + 5 }) do
        if button ~= 0 then
            button:setAnchorTop(true)
            button:setAnchorBottom(false) -- si no, el juego lo vuelve a correr por el cambio de alto
            button:setX(x)
            button:setY(modal:getHeight() - button:getHeight() - 11)
        end
    end
end

local function adopt(modal, num)
    local pad = LXSW.hasPad(num)
    if not pad and not LXSW.split() then return end
    fold(modal, num)
    if pad or num ~= 0 then LXSW.center(modal, num) else LXSW.inside(modal, num) end
    if not pad then return end
    if num ~= 0 and modal.setCapture then modal:setCapture(false) end -- no le saca el mouse al jugador 1
    local focus = getJoypadFocus(num)
    if focus ~= modal then modal.player, modal.prevFocus = num, usable(focus) end -- si no, el original ya se lo dio
    if LXSW.isA(modal, ISModalDialog) and not modal.yesno then
        modal.onJoypadDown = function(self, button) -- un aviso: B tambien lo cierra
            ISModalDialog.onJoypadDown(self, button == Joypad.BButton and Joypad.AButton or button)
        end
    end
    if focus ~= modal then setJoypadFocus(num, modal) end
    if LXSW.isA(modal, ISTextBox) then
        LXSW.write(num, modal.entry, modal, function() modal.yes:forceClick() end)
    end
end

local function asking(owner, name, number)
    wrap(owner, name, function(original)
        return function(...)
            local before, num = caught, number or LXSW.num()
            caught = {}
            local a, b, c = original(...)
            local list = caught
            caught = before
            for _, modal in ipairs(list) do adopt(modal, num) end
            return a, b, c
        end
    end)
end
LXSW.asking = asking
asking(BridgeHome, "confirmClear")
asking(BridgeHome, "confirmClearMarks")
asking(BridgeExercise, "showNotice")
asking(BridgeMenu, "onRename")
if BridgeAppearance then
    asking(BridgeAppearance.Window, "onSave")
    asking(BridgeAppearance.Window, "onDelete")
    wrap(BridgeAppearance, "openColorPicker", function(original)
        return function(...)
            local picker, win = original(...), BridgeAppearance.instance
            if picker and win and win.lxNum then
                if win.lxPad then
                    LXSW.center(picker, win.lxNum)
                    if win.lxNum ~= 0 then picker.onMouseDownOutside = function() end end -- el mouse es de otra persona
                    setJoypadFocus(win.lxNum, picker)
                elseif LXSW.split() then
                    LXSW.inside(picker, win.lxNum)
                end
            end
            return picker
        end
    end)
end
