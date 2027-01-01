-- LX_SPLITSCREEN_GAMEPAD_Stay-With-Me: lee el ORIGINAL de Stay With Me instalado
-- (media/lua/client/core/BridgeQueue.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_staywithme_split.py: no editar a mano.
require "LXSW_Core"

return LXSW.LoadPatched("media/lua/client/core/BridgeQueue.lua", {
    {
        id = "cola_de_cualquier_jugador",
        count = 3,
        find = [=[
action.character == BridgeData.owner()]=],
        repl = [=[
LXSW.isOne(action.character)]=],
    },
    {
        id = "caminar_de_cualquier_jugador",
        count = 1,
        find = [=[
getSpecificPlayer(playerNum) == BridgeData.owner()]=],
        repl = [=[
LXSW.isOne(getSpecificPlayer(playerNum))]=],
    },
    {
        id = "cursor_de_quien_corresponde",
        count = 1,
        find = [=[
getDrag(0)]=],
        repl = [=[
getDrag(LXSW.num())]=],
    },
})
