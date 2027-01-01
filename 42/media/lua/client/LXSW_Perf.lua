--[[
    LX_SPLITSCREEN_GAMEPAD_Stay-With-Me - lo que corre por cada zombi en cada cuadro.

    Por dentro ella es un zombi, asi que el original escucha a TODOS los zombis para encontrar el suyo. Con una horda eso
    es lo mas caro del mod. Aca se saltean los cuadros en los que el original, para un zombi comun, no haria nada.
]]
require "LXSW_Core"

if not (Bridge and Bridge.CFG and Events.OnZombieUpdate) then return end

local CFG = Bridge.CFG
local MARK = CFG.BODY and CFG.BODY.VAR
-- Cada cuantos cuadros el original revisa si un zombi comun es una compañera guardada en la partida, y cada cuantos
-- vuelve a mirar si alguno lleva la marca de ella. Son los mismos plazos del original.
local SAVED, MARKED = tonumber(CFG.MARKED_SCAN_EVERY), 3

local function common(zombie)
    local bridge = Bridge
    local body, tick = bridge.body, bridge.tick
    if body == nil or zombie == body or bridge.mp or bridge.probe or tick == nil then return false end
    if tick % SAVED == 0 or bridge.touched[zombie] ~= nil then return false end
    local hidden = bridge.hiddenObjs
    if hidden ~= nil and hidden[zombie] then return false end
    return tick % MARKED ~= 0 or not zombie:getVariableBoolean(MARK)
end

local original = Bridge.zombieUpdateHandler
if type(original) == "function" and MARK and SAVED and type(Bridge.touched) == "table" then
    Events.OnZombieUpdate.Remove(original)
    -- El original se vuelve a anotar al empezar la partida con lo que haya en este campo.
    Bridge.zombieUpdateHandler = function(zombie)
        if common(zombie) then return end
        return original(zombie)
    end
    Events.OnZombieUpdate.Add(Bridge.zombieUpdateHandler)
end

-- Repone la variable global si otro mod la pisa. El original lo hace tambien en cada tick: por zombi y por jugador sobra.
if BridgeData and type(BridgeData.keepBridge) == "function" then
    Events.OnZombieUpdate.Remove(BridgeData.keepBridge)
    Events.OnPlayerUpdate.Remove(BridgeData.keepBridge)
end
