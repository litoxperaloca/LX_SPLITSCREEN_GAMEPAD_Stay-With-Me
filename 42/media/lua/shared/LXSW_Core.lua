--[[
    LX_SPLITSCREEN_GAMEPAD_Stay-With-Me - nucleo (global LXSW)

    Los archivos de este mod que viven en la MISMA ruta que uno de Stay With Me leen el ORIGINAL instalado, le
    aplican reemplazos literales verificados y lo ejecutan en memoria (LXSW_Patch). Nada de los autores se
    redistribuye ni se pisa en disco.

    El original habla siempre de "el dueño" de la companera: BridgeData.owner(), que es el jugador 1. Aca esa
    funcion responde con quien corresponde en cada momento:
      1. actor: el que esta tocando un menu, una rueda o una ventana de ella (LXSW.as).
      2. jefe: el ultimo que le dio una orden, hasta que la termina (LXSW.order).
      3. guia: a quien sigue. Cambia cuando otro le dice "veni conmigo" y queda guardado en la partida.
    En una partida en linea (isClient) todo queda como en el original: ella es del jugador 1.
]]

LXSW = LXSW or {}

require("LXSW_Patch").install(LXSW, require("LXSW_Target"), "LoadPatched")

local floor, max, min = math.floor, math.max, math.min

-- =====================================================================
-- Quien es quien
-- =====================================================================

local function online() return isClient() == true end
LXSW.online = online

local function human(num)
    local p = num and getSpecificPlayer(num)
    if p and not p:isNpc() then return p end
    return nil
end
LXSW.human = human

-- Jugadores de esta PC que estan vivos, en orden. En linea, solo el 1.
function LXSW.people()
    local list = {}
    for num = 0, online() and 0 or 3 do
        local p = human(num)
        if p and not p:isDead() then list[#list + 1] = p end
    end
    return list
end

function LXSW.otherAlive(player)
    for _, p in ipairs(LXSW.people()) do
        if p ~= player then return true end
    end
    return false
end

local actor, boss, leader, busyUntil = nil, nil, nil, 0
local lead = nil -- el jugador para quien no esta tocando nada; se recalcula una vez por tick

local function living(num)
    local p = human(num)
    return p and not p:isDead() and p or nil
end

local function forget() lead = nil end
LXSW.forget = forget

local function findLead()
    if online() then return getSpecificPlayer(0) or getPlayer() end
    if leader == nil and Bridge and Bridge.store then leader = tonumber(Bridge.store.lxLeader) end
    return living(boss) or living(leader) or LXSW.people()[1] or human(leader) or getSpecificPlayer(0) or getPlayer()
end

-- El reemplazo de BridgeData.owner().
function LXSW.player()
    if actor then
        local p = human(actor)
        if p then return p end
    end
    if lead == nil then lead = findLead() end
    return lead
end

function LXSW.num()
    if actor and human(actor) then return actor end
    local p = LXSW.player()
    return p and p:getPlayerNum() or 0
end

function LXSW.actor() return actor end

-- Corre algo del original como si el dueño fuera ese jugador. Sin pcall a proposito: un error sale con su pila
-- completa, y el actor se limpia solo en el proximo tick.
function LXSW.as(num, fn, ...)
    local before = actor
    actor = (online() or num == nil) and before or num
    local a, b, c, d = fn(...)
    actor = before
    return a, b, c, d
end

-- Es un jugador de esta PC que cuenta como "el" para ella. Con una sola persona es la misma pregunta del original.
function LXSW.isOne(character)
    if character == nil then return false end
    if online() then return character == LXSW.player() end
    if not instanceof(character, "IsoPlayer") or character:isNpc() then return false end
    return human(character:getPlayerNum()) == character
end

-- Un zombi que persigue a cualquiera de la casa es una amenaza, no solo el que persigue al guia.
function LXSW.threatens(target, red) return target ~= nil and (target == red or (not online() and LXSW.isOne(target))) end

-- OnCreatePlayer: el original suelta a la companera porque empieza una vida nueva. Si queda alguien vivo sigue con el.
function LXSW.keepsHer(playerIndex)
    if playerIndex == nil then return false end
    if online() then return playerIndex ~= 0 end
    for _, p in ipairs(LXSW.people()) do
        if p:getPlayerNum() ~= playerIndex then return true end
    end
    return false
end

-- Lo que el original descartaba por no ser del jugador 1. En linea lo sigue descartando.
function LXSW.skip(num) return num ~= nil and num ~= 0 and online() end

function LXSW.nearest(x, y)
    local best, least = nil, nil
    for _, p in ipairs(LXSW.people()) do
        local d = (p:getX() - x) ^ 2 + (p:getY() - y) ^ 2
        if not least or d < least then best, least = p, d end
    end
    return best, least and math.sqrt(least) or nil
end

-- "Dormir" para ella es que duerma todo el mundo: con uno despierto el tiempo sigue normal y la necesitan.
function LXSW.allAsleep(asleep, red)
    local people = LXSW.people()
    if #people < 2 then return asleep(red) end
    for _, p in ipairs(people) do
        if not asleep(p) then return false end
    end
    return true
end

local function isAsleep(p) return p:isAsleep() == true end
function LXSW.anyAwake(red) return not LXSW.allAsleep(isAsleep, red) end

-- =====================================================================
-- Jefe y guia
-- =====================================================================

local GRACE_MS = 6000

-- Cambiar de jugador de golpe parece un teletransporte: el original la guardaria y la volveria a crear.
local function restart()
    forget()
    if not Bridge then return end
    Bridge.redAt, Bridge.zPrev, Bridge.xyPrev = nil, nil, nil
    Bridge.floorPull, Bridge.floorMismatchSince = nil, nil
    Bridge.walkSpy, Bridge.squareWatch, Bridge.ladderNearAt = nil, nil, nil
end
LXSW.restart = restart

-- Le devuelve a cada uno lo que el original (o LXSW_Life) le estaba bajando por tenerla al lado.
local function handOver(before)
    if Bridge and Bridge.restorePanic and before then Bridge.restorePanic(before) end
    if LXSW.calm then LXSW.calm() end
    if BridgeHorse and BridgeHorse.active == true and BridgeHorse.release then BridgeHorse.release("LXSW hand over", false) end
    restart()
end

local function change(set)
    local held = actor
    actor = nil
    local before = LXSW.player()
    set()
    forget()
    local after = LXSW.player()
    actor = held
    if after ~= before then handOver(before) end
end

-- Cosas de ella que duran mas de un tick y son "para" alguien.
function LXSW.busy()
    return (BridgeTask and BridgeTask.active == true) or (BridgeHeal and BridgeHeal.active == true)
        or (BridgeWash and BridgeWash.busy and BridgeWash.busy() == true)
        or (BridgeDeposit and BridgeDeposit.job ~= nil) or (BridgeQueue and BridgeQueue.jobs and #BridgeQueue.jobs > 0) or false
end

-- Alguien le pidio algo: es el jefe hasta que termine, y unos segundos mas para lo que tarda en arrancar.
function LXSW.order(num)
    num = num or actor
    if num == nil or online() then return end
    busyUntil = getTimestampMs() + GRACE_MS
    if boss ~= num then change(function() boss = num end) end
end

function LXSW.boss() return boss end

function LXSW.follow(num)
    num = num or actor
    if num == nil or online() then return end
    change(function() leader, boss = num, nil end)
    if Bridge and Bridge.store then Bridge.store.lxLeader = num end
end

function LXSW.leader()
    local p = living(leader) or LXSW.people()[1]
    return p and p:getPlayerNum() or 0
end

-- Si ya anda con quien pregunta. Si anda con otra persona, la rueda le ofrece "veni conmigo" y no "espera aca".
function LXSW.withMe() return actor == nil or online() or LXSW.leader() == actor end

function LXSW.name(num)
    local p = human(num)
    local desc = p and p:getDescriptor()
    local name = desc and desc:getForename() or ""
    return name ~= "" and name or ("P" .. (num + 1))
end

-- Una accion que eligio ese jugador. Si con eso ella quedo ocupada, es su jefe.
function LXSW.command(num, fn, ...)
    if num == nil or online() then return fn(...) end
    local was = LXSW.busy()
    local a, b, c, d = LXSW.as(num, fn, ...)
    if not was and LXSW.busy() then LXSW.order(num) end
    return a, b, c, d
end

function LXSW.died(player)
    forget()
    if boss and human(boss) == player then boss = nil end
    if leader and human(leader) == player and LXSW.otherAlive(player) then
        local near = Bridge and Bridge.body
        local heir = near and LXSW.nearest(near:getX(), near:getY()) or LXSW.people()[1]
        if heir then LXSW.follow(heir:getPlayerNum()) end
    end
    restart()
end

Events.OnTick.Add(function()
    actor = nil
    if boss and getTimestampMs() > busyUntil then
        if LXSW.busy() and living(boss) then
            busyUntil = getTimestampMs() + 1000
        else
            change(function() boss = nil end)
        end
    end
    local p = lead
    if p == nil or p:isDead() or human(p:getPlayerNum()) ~= p then
        local now = findLead()
        if now ~= p then
            lead = now
            if p ~= nil then handOver(p) end
        end
    end
end)
Events.OnCreatePlayer.Add(forget)
Events.OnInitGlobalModData.Add(function() actor, boss, leader = nil, nil, nil; forget() end)

-- =====================================================================
-- Pantalla y mandos
-- =====================================================================

function LXSW.viewport(num)
    return getPlayerScreenLeft(num), getPlayerScreenTop(num), getPlayerScreenWidth(num), getPlayerScreenHeight(num)
end

function LXSW.split() return getNumActivePlayers() > 1 end

-- El pedazo de pantalla del que esta mirando. Con uno solo, la pantalla entera: lo mismo que getCore().
local function area(num)
    if not LXSW.split() then return 0, 0, getCore():getScreenWidth(), getCore():getScreenHeight() end
    return LXSW.viewport(num or LXSW.num())
end
LXSW.area = area
function LXSW.left(num) local x = area(num) return x end
function LXSW.top(num) local _, y = area(num) return y end
function LXSW.screenW(num) local _, _, w = area(num) return w end
function LXSW.screenH(num) local _, _, _, h = area(num) return h end
function LXSW.right(num) local x, _, w = area(num) return x + w end
function LXSW.bottom(num) local _, y, _, h = area(num) return y + h end
function LXSW.toScreen(x, y, z)
    local num = LXSW.num()
    return isoToScreenX(num, x, y, z), isoToScreenY(num, x, y, z)
end

-- Ancho del globo: el original usa 420 fijo, que no entra en media pantalla chica.
function LXSW.bubbleWidth()
    if not LXSW.split() then return nil end
    return min(420, floor(LXSW.screenW() * 0.6))
end

-- El globo va centrado en ella; cerca de la division se corre para no pisar la pantalla de al lado.
function LXSW.bubbleX(x, font)
    local most = LXSW.bubbleWidth()
    if not most then return x end
    local tm, wide = getTextManager(), 0
    for _, line in ipairs(Bridge.speechLines) do wide = max(wide, min(most, tm:MeasureStringX(font, line.text))) end
    local left, _, w = LXSW.area()
    return floor(max(left + wide / 2 + 4, min(left + w - wide / 2 - 4, x)))
end

-- Algo dibujado a mano se repite en la pantalla de cada uno.
function LXSW.eachScreen(draw, ...)
    if online() or not LXSW.split() then return pcall(draw, ...) end
    local ok, err = true, nil
    for num = 0, 3 do
        if living(num) then
            local good, why = pcall(LXSW.as, num, draw, ...)
            if not good then ok, err, actor = false, why, nil end
        end
    end
    return ok, err
end

-- Escuchar a cada zombi solo si esta el otro mod que hace falta: se sabe recien cuando cargaron todos. Se anota igual
-- desde el principio para que quede en el mismo orden que en el original.
function LXSW.zombiesIf(global, fn)
    Events.OnZombieUpdate.Add(fn)
    Events.OnGameStart.Add(function() if rawget(_G, global) == nil then Events.OnZombieUpdate.Remove(fn) end end)
end

-- La barra de progreso de ella es un solo elemento de interfaz: se dibuja una vez por pantalla desde el mismo.
function LXSW.progressBars(bar, value, back, front, scale)
    if online() or not LXSW.split() then return false end
    local body = Bridge and Bridge.body
    if not body then return true end
    local w, h = back:getWidth() * scale, back:getHeight() * scale
    for num = 0, 3 do
        if living(num) and body:getAlpha(num) >= 0.1 then
            local x = isoToScreenX(num, body:getX(), body:getY(), body:getZ())
            local y = isoToScreenY(num, body:getX(), body:getY(), body:getZ())
                - 128 / floor(2 / Core.getTileScale()) / getCore():getZoom(num)
            if LXSW.inView(num, x, y - h / 2, -w / 2) then
                x, y = x - w / 2 - bar:getX(), y - h - bar:getY()
                bar.javaObject:DrawTexturePercentage(back, 1, x + back:getOffsetX(), y + back:getOffsetY(), w, h, 1, 1, 1, 1)
                if value > 0 then
                    bar.javaObject:DrawTexturePercentage(front, value, x + 3 * scale + front:getOffsetX(), y + front:getOffsetY() * scale,
                        (front:getWidth() + 1) * scale, (front:getHeight() + 1) * scale, 1, 1, 1, 1)
                end
            end
        end
    end
    return true
end

-- isoToScreen de un punto que puede no estar a la vista de ese jugador: nil si cae afuera de su parte.
function LXSW.inView(num, x, y, margin)
    if x == nil or y == nil then return false end
    if not LXSW.split() then return true end
    local left, top, w, h = LXSW.viewport(num)
    margin = margin or 0
    return x >= left - margin and x <= left + w + margin and y >= top - margin and y <= top + h + margin
end

-- Recorta una linea a la pantalla de quien mira (Liang-Barsky). nil si no la toca.
function LXSW.clip(x1, y1, x2, y2)
    if not LXSW.split() then return x1, y1, x2, y2 end
    local left, top, w, h = area()
    local dx, dy, t0, t1 = x2 - x1, y2 - y1, 0, 1
    local p = { -dx, dx, -dy, dy }
    local q = { x1 - left, left + w - x1, y1 - top, top + h - y1 }
    for i = 1, 4 do
        if p[i] == 0 then
            if q[i] < 0 then return nil end
        else
            local r = q[i] / p[i]
            if p[i] < 0 then t0 = max(t0, r) else t1 = min(t1, r) end
            if t0 > t1 then return nil end
        end
    end
    return x1 + t0 * dx, y1 + t0 * dy, x1 + t1 * dx, y1 + t1 * dy
end

function LXSW.hasPad(num) return JoypadState ~= nil and num ~= nil and JoypadState.players[num + 1] ~= nil end

-- =====================================================================
-- Lo que tiene enfrente quien juega con mando
-- =====================================================================
-- El original pregunta que hay debajo del mouse. Con mando se contesta con la casilla de enfrente.

local function pad()
    local num = LXSW.num()
    return actor and LXSW.hasPad(num) and human(num) or nil
end

function LXSW.facing(player)
    return player:getX() + player:getForwardDirectionX(), player:getY() + player:getForwardDirectionY(), floor(player:getZ() + 0.01)
end

local function aim(player)
    local num = player:getPlayerNum()
    local x, y, z = LXSW.facing(player)
    return isoToScreenX(num, x, y, z), isoToScreenY(num, x, y, z)
end

function LXSW.mouseX()
    local p = pad()
    if not p then return getMouseX() end
    return (aim(p))
end

function LXSW.mouseY()
    local p = pad()
    if not p then return getMouseY() end
    local _, y = aim(p)
    return y
end

function LXSW.vehicleUnder()
    local p = pad()
    if not p then return IsoObjectPicker.Instance:PickVehicle(getMouseXScaled(), getMouseYScaled()) end
    return p:getUseableVehicle() or p:getNearVehicle()
end

-- =====================================================================
-- Inventarios abiertos
-- =====================================================================

-- El original refresca solo las dos ventanas del jugador 1.
function LXSW.eachPage(fn)
    for num = 0, 3 do
        local inv, loot = getPlayerInventory(num), getPlayerLoot(num)
        if inv then fn(inv) end
        if loot then fn(loot) end
    end
end

local INVENTORIES, LOOTS = {}, {}
function INVENTORIES.refreshBackpacks()
    for num = 0, 3 do
        local page = getPlayerInventory(num)
        if page then page:refreshBackpacks() end
    end
end
function LOOTS.refreshBackpacks()
    for num = 0, 3 do
        local page = getPlayerLoot(num)
        if page then page:refreshBackpacks() end
    end
end
function LXSW.inventories() return INVENTORIES end
function LXSW.loots() return LOOTS end

-- La cola de acciones del jugador: cuando hay varios, la de todos junta (para saber si alguien le esta pasando algo).
function LXSW.queues()
    local people = LXSW.people()
    if #people < 2 then return ISTimedActionQueue.getTimedActionQueue(LXSW.player()) end
    local all = {}
    for _, p in ipairs(people) do
        for _, action in ipairs(ISTimedActionQueue.getTimedActionQueue(p).queue) do all[#all + 1] = action end
    end
    return { queue = all }
end

-- =====================================================================
-- Ventana de equipo
-- =====================================================================

-- El original pregunta siempre por "el jugador 0". La ventana es de quien la abrio.
function LXSW.equipPlayer(num)
    if num ~= nil and num ~= 0 then return human(num) or LXSW.player() end
    local win = BridgeEquip and BridgeEquip.instance
    if actor == nil and win and win.lxNum then return human(win.lxNum) or LXSW.player() end
    return LXSW.player()
end

-- Una lista desplegable angosta le saca lugar a su nombre (que se corta solo), sin moverse del borde derecho.
function LXSW.comboRoom(x, w)
    local room = max(w, 110)
    return x + w - room, room
end

-- Con mando no hay mouse encima de una casilla: vale la que tiene el foco.
function LXSW.slotItem(win, hover)
    local slot = win.lxFocus
    if win.lxPad and slot then
        if slot.region then return slot.items and slot.items[1] end -- el lugar que junta varias prendas
        return slot.hoverItem and slot:hoverItem() or nil
    end
    return hover(win)
end

LXSW.spot = nil -- donde abrir un menu que no sale del mouse (lo pone la navegacion con mando)
function LXSW.contextMenu()
    local spot = LXSW.spot
    if spot then return ISContextMenu.get(LXSW.num(), spot.x, spot.y) end
    return ISContextMenu.get(LXSW.num(), getMouseX(), getMouseY())
end
