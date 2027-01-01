-- LX_SPLITSCREEN_GAMEPAD_Stay-With-Me: lee el ORIGINAL de Stay With Me instalado
-- (media/lua/client/ui/BridgeAppearance.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_staywithme_split.py: no editar a mano.
require "LXSW_Core"

return LXSW.LoadPatched("media/lua/client/ui/BridgeAppearance.lua", {
    {
        id = "jugador_que_corresponde_1",
        count = "*",
        find = [=[
getSpecificPlayer(0)]=],
        repl = [=[
LXSW.player()]=],
    },
    {
        id = "jugador_que_corresponde_2",
        count = "*",
        find = [=[
getPlayer()]=],
        repl = [=[
LXSW.player()]=],
    },
    {
        id = "su_pantalla_1",
        count = "*",
        find = [=[
getCore():getScreenWidth()]=],
        repl = [=[
LXSW.screenW()]=],
    },
    {
        id = "su_pantalla_2",
        count = "*",
        find = [=[
getCore():getScreenHeight()]=],
        repl = [=[
LXSW.screenH()]=],
    },
    {
        id = "su_pantalla_core_1",
        count = 1,
        find = [=[
core:getScreenWidth()]=],
        repl = [=[
LXSW.screenW()]=],
    },
    {
        id = "su_pantalla_core_2",
        count = 1,
        find = [=[
core:getScreenHeight()]=],
        repl = [=[
LXSW.screenH()]=],
    },
})
