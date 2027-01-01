-- LX_SPLITSCREEN_GAMEPAD_Stay-With-Me: lee el ORIGINAL de Stay With Me instalado
-- (media/lua/client/combat/BridgeShotFx.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_staywithme_split.py: no editar a mano.
require "LXSW_Core"

return LXSW.LoadPatched("media/lua/client/combat/BridgeShotFx.lua", {
    {
        id = "disparos_en_cada_pantalla_1",
        group = "disparos",
        count = 1,
        find = [=[
    local sx = IsoUtils.XToScreen(x, y, z, 0)]=],
        repl = [=[
    if LXSW.split() then return LXSW.toScreen(x, y, z) end
    local sx = IsoUtils.XToScreen(x, y, z, 0)]=],
    },
    {
        id = "disparos_en_cada_pantalla_2",
        group = "disparos",
        count = 1,
        find = [=[
    local dx, dy = x2 - x1, y2 - y1
    local length]=],
        repl = [=[
    x1, y1, x2, y2 = LXSW.clip(x1, y1, x2, y2)
    if x1 == nil then return end
    local dx, dy = x2 - x1, y2 - y1
    local length]=],
    },
    {
        id = "disparos_en_cada_pantalla_3",
        group = "disparos",
        count = 1,
        find = [=[
pcall(M.render)]=],
        repl = [=[
LXSW.eachScreen(M.render)]=],
    },
    {
        id = "disparos_jugador",
        group = "disparos",
        count = 1,
        find = [=[
player = getPlayer()]=],
        repl = [=[
player = LXSW.player()]=],
    },
})
