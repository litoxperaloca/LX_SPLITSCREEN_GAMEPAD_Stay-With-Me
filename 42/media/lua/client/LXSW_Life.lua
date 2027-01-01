--[[
    LX_SPLITSCREEN_GAMEPAD_Stay-With-Me - vivir con varios: la muerte de uno, el panico, la compañia y las distancias.
]]
require "LXSW_Core"
require "LXSW_Hooks"
require "LXSW_Pad"
require "LXSW_Windows"

local wrap = LXSW.wrap

-- =====================================================================
-- Muere uno y queda otro
-- =====================================================================
-- El original arranca el duelo o la esconde cuando muere el jugador 1. Con alguien vivo ella sigue con esa persona;
-- el duelo es para cuando no queda nadie.

wrap(Bridge, "onPlayerDeath", function(original)
    return function(player)
        if LXSW.online() or player == nil or not LXSW.isOne(player) then return original(player) end
        local num = player:getPlayerNum()
        LXSW.closeWindows(num)
        if LXSW.otherAlive(player) then
            LXSW.died(player)
            local now = LXSW.leader()
            return LXSW.note(now, LXSW.text("stays", LXSW.name(now)))
        end
        return LXSW.as(num, original, player)
    end
end)

-- =====================================================================
-- Lo que su cuerpo le hace al personaje
-- =====================================================================
-- Por dentro ella es un zombi: el original le baja el panico y los sustos al jugador 1, y le da la compañia que le
-- quita aburrimiento y tristeza. Aca corre lo mismo para cada uno, con sus propias cuentas aparte.

local BRIDGE = { "panicSaved", "seenIds", "othersNear", "othersScanAt", "othersSeenAt", "bodySeen" }
local MOOD = { "acc", "state", "checkedAt", "flushedAt", "info" }
local accounts, failed = {}, false

local function swap(owner, fields, mine)
    for _, name in ipairs(fields) do owner[name], mine[name] = mine[name], owner[name] end
end

local function account()
    return { bridge = { seenIds = {}, othersNear = 0, bodySeen = false },
        mood = { acc = { bored = 0, unhappy = 0, stress = 0, anger = 0 }, checkedAt = -999999, flushedAt = Bridge.time } }
end

local function company(player)
    if Bridge.store == nil or LXSW.online() or not LXSW.split() then return end
    if not LXSW.isOne(player) or player:isDead() or player == LXSW.player() then return end
    local num = player:getPlayerNum()
    local mine = accounts[num] or account()
    accounts[num] = mine
    swap(Bridge, BRIDGE, mine.bridge)
    if BridgeMood then swap(BridgeMood, MOOD, mine.mood) end
    local ok, err = pcall(LXSW.as, num, Bridge.onPlayerUpdate, player)
    swap(Bridge, BRIDGE, mine.bridge)
    if BridgeMood then swap(BridgeMood, MOOD, mine.mood) end
    if not ok and not failed then
        failed = true
        LXSW.log("compania del jugador " .. (num + 1) .. ": " .. tostring(err))
    end
end
Events.OnPlayerUpdate.Add(company)

-- Cambia a quien sigue, o alguien se va: a cada uno se le devuelve su panico normal y se empieza de nuevo.
function LXSW.calm()
    for num, mine in pairs(accounts) do
        local player, was = LXSW.human(num), mine.bridge.panicSaved
        if player and was ~= nil then player:getBodyDamage():setPanicIncreaseValue(was) end
    end
    accounts = {}
end

-- =====================================================================
-- Cerca de alguien, no cerca del jugador 1
-- =====================================================================

-- x, y: donde esta (o espera) ella. Corre la funcion del original como si el jugador fuera el que esta mas cerca.
local function byNearest(where)
    return function(original)
        return function(...)
            if LXSW.online() or LXSW.actor() ~= nil or not LXSW.split() then return original(...) end
            local x, y = where()
            local near = x and LXSW.nearest(x, y)
            return LXSW.as(near and near:getPlayerNum(), original, ...)
        end
    end
end

-- La que quedo en casa o esperando se guarda cuando TODOS estan lejos, y vuelve cuando llega cualquiera.
wrap(Bridge, "parkAtHome", byNearest(function()
    local body = Bridge.body
    if body then return body:getX(), body:getY() end
end))
wrap(Bridge, "ensurePresent", byNearest(function()
    local store = Bridge.store
    if Bridge.mode == "follow" or Bridge.body or not store then return nil end
    return store.waitX, store.waitY
end))

-- Antes de conocerla: aparece cuando llega cualquiera de los dos.
if BridgeMeet and BridgeMeet.markerTarget and BridgeMeet.unjoined then
    wrap(BridgeMeet, "tick", byNearest(function()
        if BridgeMeet.unjoined() ~= true then return nil end
        return BridgeMeet.markerTarget()
    end))
end
