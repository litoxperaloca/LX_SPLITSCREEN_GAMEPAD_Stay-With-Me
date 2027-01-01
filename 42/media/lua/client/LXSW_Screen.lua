--[[
    LX_SPLITSCREEN_GAMEPAD_Stay-With-Me - lo que ella dibuja, en la pantalla de cada uno.

    El globo, los subtitulos y la marca de "esta por alla" se dibujaban una sola vez, medidos para el jugador 1.
]]
require "LXSW_Core"
require "LXSW_Hooks"
require "LXSW_Windows"

local floor = math.floor

local told = {}
local function everywhere(name, lines)
    LXSW.wrap(Bridge, name, function(original)
        return function(...)
            -- Sin nada que decir no hace falta pasar por cada pantalla.
            if not LXSW.split() or not Bridge[lines] or #Bridge[lines] == 0 then return original(...) end
            local ok, err = LXSW.eachScreen(original, ...)
            if not ok and not told[name] then
                told[name] = true
                LXSW.log(name .. ": " .. tostring(err))
            end
        end
    end)
end
everywhere("speechOverlayDraw", "speechLines")
everywhere("subtitleDraw", "subtitleLines")

-- =====================================================================
-- La marca de donde esperarla, una por jugador
-- =====================================================================

if not (BridgeMeetMarker and BridgeMeetMarkerUI) then return end

local WIDTH, HEIGHT, TOP, EVERY = 120, 100, 16, 30
local extra, ticks = {}, 0

LXSW.wrap(BridgeMeetMarkerUI, "update", function(original)
    return function(self, ...)
        local num = self.lxNum or 0
        if LXSW.online() then return original(self, ...) end
        local player = LXSW.human(num)
        if not player or player:isDead() then return self:setVisible(false) end
        local split = LXSW.split()
        if self.lxSplit ~= split then
            -- Se sumo o se fue alguien: cambio el pedazo de pantalla.
            self.lxSplit = split
            if Bridge.store and not Bridge.store.meetMarkerX or num ~= 0 then
                local left, top, w = LXSW.area(num)
                self:setX(floor(left + (w - WIDTH) / 2))
                self:setY(top + TOP)
            end
            LXSW.inside(self, num)
        end
        return LXSW.as(num, original, self, ...)
    end
end)

local function drop(num)
    if extra[num] then extra[num]:removeFromUIManager() end
    extra[num] = nil
end

local function add(num)
    local left, top, w = LXSW.area(num)
    local ui = BridgeMeetMarkerUI:new(floor(left + (w - WIDTH) / 2), top + TOP, WIDTH, HEIGHT)
    ui.lxNum, ui.bConsumeMouseEvents = num, false
    ui:initialise()
    ui.moveWithMouse = false -- el mouse es del jugador 1
    extra[num] = ui
end

Events.OnTick.Add(function()
    ticks = ticks + 1
    if ticks % EVERY == 0 and not LXSW.online() then
        local wanted = LXSW.split() and BridgeMeet and BridgeMeet.unjoined() == true
        for num = 1, 3 do
            local player = wanted and LXSW.human(num)
            if player and not player:isDead() then
                if not extra[num] then add(num) end
            elseif extra[num] then
                drop(num)
            end
        end
    end
    for _, ui in pairs(extra) do ui:update() end
end)
