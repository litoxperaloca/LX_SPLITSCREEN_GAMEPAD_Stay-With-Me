-- LX_SPLITSCREEN_GAMEPAD_Stay-With-Me: lee el ORIGINAL de Stay With Me instalado
-- (media/lua/client/work/BridgeExercise.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_staywithme_split.py: no editar a mano.
require "LXSW_Core"

return LXSW.LoadPatched("media/lua/client/work/BridgeExercise.lua", {
    {
        id = "pelea_de_cualquier_jugador",
        count = 1,
        find = [=[
plr == BridgeData.owner()]=],
        repl = [=[
LXSW.isOne(plr)]=],
    },
    {
        id = "su_pantalla",
        count = 1,
        find = [=[
c:getScreenWidth(), c:getScreenHeight()]=],
        repl = [=[
LXSW.screenW(), LXSW.screenH()]=],
    },
})
