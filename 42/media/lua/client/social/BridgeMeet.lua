-- LX_SPLITSCREEN_GAMEPAD_Stay-With-Me: lee el ORIGINAL de Stay With Me instalado
-- (media/lua/client/social/BridgeMeet.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_staywithme_split.py: no editar a mano.
require "LXSW_Core"

return LXSW.LoadPatched("media/lua/client/social/BridgeMeet.lua", {
    {
        id = "menu_de_cada_jugador",
        count = "*",
        find = [=[
playerNum ~= nil and playerNum ~= 0]=],
        repl = [=[
LXSW.skip(playerNum)]=],
    },
})
