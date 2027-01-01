-- LX_SPLITSCREEN_GAMEPAD_Stay-With-Me: lee el ORIGINAL de Stay With Me instalado
-- (media/lua/client/social/BridgeBar.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_staywithme_split.py: no editar a mano.
require "LXSW_Core"

return LXSW.LoadPatched("media/lua/client/social/BridgeBar.lua", {
    {
        id = "barra_en_cada_pantalla",
        count = 1,
        find = [=[
pcall(drawBar, self)]=],
        repl = [=[
LXSW.eachScreen(drawBar, self)]=],
    },
    {
        id = "crear_la_barra_una_vez",
        count = 1,
        find = [=[
Events.OnPlayerUpdate.Add(]=],
        repl = [=[
Events.OnCreatePlayer.Add(]=],
    },
})
