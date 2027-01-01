-- LX_SPLITSCREEN_GAMEPAD_Stay-With-Me: lee el ORIGINAL de Stay With Me instalado
-- (media/lua/client/world/BridgeScan.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_staywithme_split.py: no editar a mano.
require "LXSW_Core"

return LXSW.LoadPatched("media/lua/client/world/BridgeScan.lua", {
    {
        id = "zombis_contra_cualquier_jugador",
        count = 1,
        find = [=[
z:getTarget() == red]=],
        repl = [=[
LXSW.threatens(z:getTarget(), red)]=],
    },
})
