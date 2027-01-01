-- LX_SPLITSCREEN_GAMEPAD_Stay-With-Me: lee el ORIGINAL de Stay With Me instalado
-- (media/lua/shared/BridgeData.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_staywithme_split.py: no editar a mano.
require "LXSW_Core"

return LXSW.LoadPatched("media/lua/shared/BridgeData.lua", {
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
})
