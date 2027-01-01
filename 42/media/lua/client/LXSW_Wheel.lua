--[[
    LX_SPLITSCREEN_GAMEPAD_Stay-With-Me - la rueda de ella con mando, una por jugador.

    El original tiene una sola rueda de mando (la del jugador 1), elige con LB o RB y tapa la del vehiculo. Aca:
      - Se abre con el boton que diga la configuracion de Stay With Me (cruceta arriba de fabrica). Si el juego ya usa
        esa direccion (vehiculo, animales, gestos), aparece la del juego con ella como una opcion mas.
      - Se elige con el stick derecho o la cruceta y se confirma con A (o LB/RB, lo configurado). B vuelve o cierra.
        Tambien vale como en las ruedas del juego: mantener, apuntar y soltar.
    Las opciones son las del original (BridgeRadial.topEntries / ringEntries): si el mod suma una, aparece sola.
]]
require "LXSW_Core"
require "LXSW_Pad"
require "ISUI/ISRadialMenu"
require "ISUI/ISPanelJoypad"

local floor, max, min = math.floor, math.max, math.min
local text = LXSW.text

-- Mismos numeros que las opciones Sandbox de Stay With Me.
local OPENERS = { "DPadLeft", "DPadRight", "DPadUp", "DPadDown", "LStickButton", "RStickButton", "AButton", "BButton",
    "XButton", "YButton", "LBumper", "RBumper", "Start", "Back", "Other" }
local CONFIRM = { { "LBumper", "RBumper" }, { "LBumper" }, { "RBumper" }, { "AButton" }, { "XButton" }, { "YButton" }, { "BButton" },
    { "DPadLeft" }, { "DPadRight" }, { "DPadUp" }, { "DPadDown" }, { "LStickButton" }, { "RStickButton" }, { "Start" }, { "Back" }, { "Other" } }
local DPAD = { onDisplayLeft = "DPadLeft", onDisplayRight = "DPadRight", onDisplayUp = "DPadUp", onDisplayDown = "DPadDown" }
local PARENT = { loot = "work", animals = "work", gardening = "work", seeds = "gardening", doors = "work",
    doorsDoors = "doors", doorsWindows = "doors", doorsCurtains = "doors", lights = "doors" }

local function options() return SandboxVars and SandboxVars.StayWithMe or {} end
local function enabled() return options().CompanionWheelController ~= false end
local function opener() return OPENERS[tonumber(options().CompanionWheelControllerButton) or 3] or "DPadUp" end
local function confirms(name)
    for _, c in ipairs(CONFIRM[tonumber(options().CompanionWheelSelectButton) or 1] or CONFIRM[1]) do
        if c == name then return true end
    end
    return false
end
local function confirmsWith(button)
    for _, c in ipairs(CONFIRM[tonumber(options().CompanionWheelSelectButton) or 1] or CONFIRM[1]) do
        if Joypad[c] == button then return true end
    end
    return false
end

local function unjoined() return BridgeMeet ~= nil and BridgeMeet.unjoined ~= nil and BridgeMeet.unjoined() end

local function herName()
    if unjoined() then return text("survivor") end
    local ok, name = pcall(Bridge.companionName)
    return ok and name or text("survivor")
end

local HER_FACE = "media/ui/Sidebar/NotAlone_On_48.png"
local function texture(path) return path and getTexture(path) or getTexture(HER_FACE) end
local function icon(name) return BridgeRadial.ICONS and BridgeRadial.ICONS[name] end

-- =====================================================================
-- La rueda
-- =====================================================================
-- El juego dibuja las porciones en Java y no llama al render de Lua de ese elemento: va adentro de un panel, que dibuja
-- encima el texto, el consejo y la marca de la porcion elegida.

local Wheel = ISPanelJoypad:derive("LXSW_Wheel")
LXSW.Wheel = Wheel
local wheels = {}      -- numero de jugador -> rueda abierta
local running = nil    -- la rueda cuya opcion se esta ejecutando: los anillos se abren en ella

function Wheel:new(num)
    local _, _, w, h = LXSW.viewport(num)
    local outer = floor(max(100, min(200, w * 0.45, (h - 150) / 2)))
    local o = ISPanelJoypad.new(self, 0, 0, 1, 1)
    o.num, o.outer, o.inner = num, outer, floor(outer * 0.5)
    o.ignoreAim, o.disableJoypadNavigation = true, true
    o.background, o.keepOnScreen = false, false
    o.entries, o.pick = {}, 1
    return o
end

function Wheel:createChildren()
    self.ring = ISRadialMenu:new(0, 0, self.inner, self.outer, self.num)
    self.ring:initialise()
    self.ring:instantiate()
    self.ring:setWantMouseEvents(false)
    self:addChild(self.ring)
end

-- Lo que va en un anillo. nil = el principal.
function Wheel.listFor(num, ring)
    local list = {}
    if ring then
        for _, e in ipairs(BridgeRadial.ringEntries(ring, num)) do list[#list + 1] = e end
        list[#list + 1] = { label = getText("IGUI_Emote_Back"), icon = icon("back"), lxBack = true }
        return list
    end
    for _, e in ipairs(BridgeRadial.topEntries(num)) do list[#list + 1] = e end
    local stranger = unjoined()
    if not stranger then
        list[#list + 1] = { label = text("window", herName()), tip = text("window_tip"), run = function() BridgeWindow.toggle() end }
    end
    list[#list + 1] = { label = text(stranger and "meet" or "menu"), icon = icon(stranger and "talk" or "ask"), tip = text(stranger and "meet_tip" or "menu_tip"),
        run = function() if not LXSW.fullMenu(num) then LXSW.note(num, text("nothing")) end end }
    return list
end

function Wheel:fill(name)
    local ok, list = pcall(LXSW.as, self.num, Wheel.listFor, self.num, name)
    if not ok then
        LXSW.log("la rueda: " .. tostring(list))
        return false
    end
    if #list == 0 then return false end
    self.ringName, self.entries, self.pick, self.lines = name, list, 1, nil
    self.ring:clear()
    for _, e in ipairs(list) do self.ring:addSlice(" ", texture(e.icon)) end -- el texto lo escribe este panel, en renglones
    return true
end

function Wheel:show()
    local num = self.num
    local left, top, w, h = LXSW.viewport(num)
    self.cx, self.cy = floor(left + w / 2), floor(top + max(self.outer + 8, h / 2 - 20))
    self.ring:setX(self.cx - self.outer)
    self.ring:setY(self.cy - self.outer)
    wheels[num] = self
    self:setVisible(true)
    self:addToUIManager()
    self:bringToTop()
    setJoypadFocus(num, self)
    local player = LXSW.human(num)
    if player then player:setJoypadIgnoreAimUntilCentered(true) end
end

function Wheel:close()
    if wheels[self.num] == self then wheels[self.num] = nil end
    self:setVisible(false)
    self:removeFromUIManager()
    if getJoypadFocus(self.num) == self then setJoypadFocus(self.num, nil) end
end

function Wheel:back()
    if not self.ringName then return self:close() end
    self:turn(PARENT[self.ringName])
end

-- Pasar a otro anillo. Un anillo que quedo vacio (ella se fue lejos) cae al principal.
function Wheel:turn(name)
    if self:fill(name) or self:fill(nil) then self:show() else self:close() end
end

function Wheel:choose(index)
    local entry = self.entries[index or self.pick]
    if not entry then return end
    if entry.lxBack then return self:back() end
    if type(entry.run) ~= "function" then return end -- solo informa (su consejo dice por que no se puede)
    self:close() -- primero soltar el mando: la opcion puede abrir un menu o una ventana que lo tome
    local before = running
    running, LXSW.wheelUsed = self, self.num
    local ok, err = pcall(LXSW.command, self.num, entry.run)
    running, LXSW.wheelUsed = before, nil
    if not ok then LXSW.log("la rueda, " .. tostring(entry.label) .. ": " .. tostring(err)) end
end

-- ------------------------------------------------------------------ botones

local function stickAt(self, joypad)
    local index = joypad and self.ring.javaObject:getSliceIndexFromJoypad(joypad.id) or -1
    return index >= 0 and index < #self.entries and index + 1 or nil
end

function Wheel:onGainJoypadFocus(joypad)
    ISPanelJoypad.onGainJoypadFocus(self, joypad)
    self.ring.javaObject:setJoypad(joypad.id)
end

-- En Kahlua -1 % 10 da -1: se suma una vuelta antes.
local function step(self, by) self.pick = (self.pick - 1 + by + #self.entries) % #self.entries + 1 end

-- La cruceta: a los costados gira; arriba y abajo, un paso hacia esa punta.
local function toward(self, top)
    local n = #self.entries
    local at = self.pick - 1                       -- 0 es la porcion de arriba, en sentido horario
    local goal = top and 0 or floor(n / 2)
    local right = (goal - at + n) % n                -- pasos en sentido horario hasta ahi
    if right == 0 then return end
    step(self, right <= n - right and 1 or -1)
end

local function dpad(name, move)
    return function(self)
        if self.held then return end               -- todavia no solto el boton con el que la abrio: la cruceta repite
        if confirms(name) then return self:choose() end
        move(self)
    end
end
Wheel.onJoypadDirLeft = dpad("DPadLeft", function(self) step(self, -1) end)
Wheel.onJoypadDirRight = dpad("DPadRight", function(self) step(self, 1) end)
Wheel.onJoypadDirUp = dpad("DPadUp", function(self) toward(self, true) end)
Wheel.onJoypadDirDown = dpad("DPadDown", function(self) toward(self, false) end)

function Wheel:onJoypadDown(button, joypad)
    if self.held and button == self.held then return end
    self.pick = stickAt(self, joypad) or self.pick
    if button == Joypad.AButton or confirmsWith(button) then return self:choose() end
    if button == Joypad.BButton or button == Joypad.XButton then return self:back() end
end

-- Mantener, apuntar y soltar, como en las ruedas del juego. Un toque corto la deja abierta.
function Wheel:onJoypadButtonReleased(button, joypad)
    if not self.held or button ~= self.held then return end
    self.held = nil
    local aimed = getTimestampMs() - self.openedAt >= 250 and stickAt(self, joypad)
    if aimed then self:choose(aimed) end
end

-- ------------------------------------------------------------------ dibujo

local GOLD = { 0.96, 0.78, 0.42 }

-- Parte un texto en renglones que entren en ese ancho.
local function wrap(font, words, width, most)
    local lines = {}
    for line in string.gmatch(getTextManager():WrapText(font, tostring(words), width, most, "..."), "[^\n]+") do lines[#lines + 1] = line end
    return lines
end

function Wheel:prerender()
    local player = LXSW.human(self.num)
    if not player or player:isDead() or getJoypadFocus(self.num) ~= self then return self:close() end
    self.pick = stickAt(self, self.joyfocus) or self.pick
    -- Si el aviso de que solto el boton se perdio (una pausa en el medio), la cruceta no puede quedar sorda.
    if self.held and self.joyfocus and not self.held:isDown(self.joyfocus.id) then
        self.loose = (self.loose or 0) + 1
        if self.loose > 5 then self.held = nil end
    end
end

local function layout(self, entry)
    local _, _, w = LXSW.viewport(self.num)
    self.lines = { entry = entry, label = wrap(UIFont.Medium, entry.label, floor(self.inner * 1.6), 4),
        tip = entry.tip and entry.tip ~= "" and wrap(UIFont.Small, entry.tip, min(420, w - 40), 3) or {} }
    return self.lines
end

-- Una marca en el borde de la porcion: el juego solo resalta la que apunta el stick, no la de la cruceta.
local function mark(self)
    local n = max(#self.entries, 2)
    local from, dots = (self.pick - 1) / n * 360 - 90 - 180 / n, max(6, floor(96 / n))
    for i = 1, dots - 1 do
        local a = math.rad(from + i / dots * 360 / n)
        self:drawRect(floor(self.cx + math.cos(a) * (self.outer - 3)) - 2, floor(self.cy + math.sin(a) * (self.outer - 3)) - 2, 5, 5, 1, GOLD[1], GOLD[2], GOLD[3])
    end
end

local function hint(self, x, y, size, texture, label)
    if texture then
        self:drawTextureScaledAspect(texture, x, y, size, size, 1, 1, 1, 1)
        x = x + size + 4
    end
    self:drawText(label, x, y + (size - getTextManager():getFontHeight(UIFont.Small)) / 2, 0.9, 0.9, 0.9, 1, UIFont.Small)
    return x + getTextManager():MeasureStringX(UIFont.Small, label) + 14
end

function Wheel:render()
    local entry = self.entries[self.pick]
    if not entry or not self.cx then return end
    local lines = self.lines and self.lines.entry == entry and self.lines or layout(self, entry)
    mark(self)
    local medium, small = getTextManager():getFontHeight(UIFont.Medium), getTextManager():getFontHeight(UIFont.Small)
    local y = self.cy - #lines.label * medium / 2
    for _, line in ipairs(lines.label) do
        self:drawTextCentre(line, self.cx, y, 1, 1, 1, 1, UIFont.Medium)
        y = y + medium
    end
    y = self.cy + self.outer + 8
    if #lines.tip > 0 then
        local wide = 0
        for _, line in ipairs(lines.tip) do wide = max(wide, getTextManager():MeasureStringX(UIFont.Small, line)) end
        self:drawRect(self.cx - wide / 2 - 8, y - 2, wide + 16, #lines.tip * small + 6, 0.8, 0.05, 0.05, 0.05)
        for _, line in ipairs(lines.tip) do
            self:drawTextCentre(line, self.cx, y, 0.95, 0.9, 0.8, 1, UIFont.Small)
            y = y + small
        end
        y = y + 8
    end
    -- Que aprieta cada cosa
    local size, T = max(20, small), Joypad.Texture or {}
    local choose, back = text("choose"), text(self.ringName and "back" or "close")
    local width = 2 * (size + 4) + 14 + getTextManager():MeasureStringX(UIFont.Small, choose) + getTextManager():MeasureStringX(UIFont.Small, back)
    local _, top, _, h = LXSW.viewport(self.num)
    y = min(y, top + h - size - 6)
    self:drawRect(self.cx - width / 2 - 8, y - 2, width + 16, size + 4, 0.8, 0.05, 0.05, 0.05)
    hint(self, hint(self, self.cx - width / 2, y, size, T.AButton, choose), y, size, confirms("BButton") and T.XButton or T.BButton, back)
end

-- =====================================================================
-- Abrirla
-- =====================================================================

local function canOpen(num)
    if not enabled() or Bridge == nil or Bridge.store == nil or isGamePaused() then return false end
    local player = LXSW.human(num)
    if not player or player:isDead() or (LXSW.online() and num ~= 0) then return false end
    return getCell():getDrag(num) == nil
end

function LXSW.openWheel(num, held)
    if not canOpen(num) then return false end
    if wheels[num] then wheels[num]:close() end
    local wheel = Wheel:new(num)
    wheel:initialise()
    wheel:instantiate()
    wheel:setWantMouseEvents(false)
    if not wheel:fill(nil) then return false end
    wheel.held, wheel.openedAt = held, getTimestampMs()
    wheel:show()
    return true
end

-- Una opcion del original que pasa a otro anillo lo hace con estas dos: desde la rueda de mando siguen en ella.
LXSW.wrap(BridgeRadial, "showRing", function(original)
    return function(ring, num)
        if running then return running:turn(ring) end
        return original(ring, num)
    end
end)
LXSW.wrap(BridgeRadial, "openTop", function(original)
    return function(num)
        if running then return running:turn(nil) end
        return original(num)
    end
end)

-- Cruceta. Si el juego muestra su rueda, ella va como una opcion de esa; si no muestra nada, se abre la suya.
if ISDPadWheels then
    for name, button in pairs(DPAD) do
        LXSW.wrap(ISDPadWheels, name, function(original)
            return function(joypad)
                original(joypad)
                local num = joypad.player
                if not num or opener() ~= button or not canOpen(num) then return end
                local menu = getPlayerRadialMenu(num)
                if menu and joypad.focus == menu then
                    if not menu:isEmpty() then menu:addSlice(herName(), texture(), LXSW.openWheel, num) end
                elseif joypad.focus == nil then
                    LXSW.openWheel(num, Joypad[button])
                end
            end
        end)
    end
end

-- Otros botones (L3, R3, LB...): mantenido un cuarto de segundo, sin nada abierto. Solo se mira si alguien lo eligio.
local since = {}
Events.OnTick.Add(function()
    if Bridge == nil or Bridge.store == nil then return end
    local name = opener()
    if string.sub(name, 1, 4) == "DPad" or not enabled() then return end
    for num = 0, 3 do
        local joypad = getJoypadData(num)
        if joypad and Joypad[name] and Joypad[name]:isDown(joypad.id) and joypad.focus == nil then
            since[num] = since[num] or getTimestampMs()
            if since[num] > 0 and getTimestampMs() - since[num] >= 250 then
                since[num] = 0 -- hasta que lo suelte no se vuelve a abrir
                LXSW.openWheel(num, Joypad[name])
            end
        elseif since[num] and not (joypad and Joypad[name] and Joypad[name]:isDown(joypad.id)) then
            since[num] = nil
        end
    end
end)

-- L3 y RB mantenidos ya abren otra rueda del juego: si ese boton es el de ella, gana la de ella.
if ISJoystickButtonRadialMenu then
    LXSW.wrap(ISJoystickButtonRadialMenu, "onRepeatLeftStickButton", function(original)
        return function(joypad)
            if joypad and opener() == "LStickButton" and canOpen(joypad.player) then return end
            return original(joypad)
        end
    end)
end
if ISFirearmRadialMenu then
    LXSW.wrap(ISFirearmRadialMenu, "onRepeatRBumper", function(original)
        return function(prompt)
            local num = prompt and prompt.player
            if num and (wheels[num] or (opener() == "RBumper" and canOpen(num))) then return end
            return original(prompt)
        end
    end)
end

-- =====================================================================
-- Contarle a cada uno con que boton se abre, una vez por partida
-- =====================================================================

local told = {}
Events.OnGameStart.Add(function() told = {} end)
Events.EveryOneMinute.Add(function()
    if Bridge == nil or Bridge.store == nil or not enabled() then return end
    for num = 0, LXSW.online() and 0 or 3 do
        if not told[num] and LXSW.hasPad(num) and LXSW.human(num) and not wheels[num] and LXSW.as(num, BridgeMenu.inTalkRange) then
            told[num] = true
            LXSW.note(num, text("hint", herName(), text("button_" .. opener())))
        end
    end
end)

function LXSW.wheelOf(num) return wheels[num] end
