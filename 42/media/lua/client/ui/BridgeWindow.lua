-- LX_SPLITSCREEN_GAMEPAD_Stay-With-Me: lee el ORIGINAL de Stay With Me instalado
-- (media/lua/client/ui/BridgeWindow.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_staywithme_split.py: no editar a mano.
require "LXSW_Core"

return LXSW.LoadPatched("media/lua/client/ui/BridgeWindow.lua", {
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
        id = "listas_legibles",
        count = 1,
        find = [=[
if dropComboW < 40 then dropComboW = 40 end]=],
        repl = [=[
dropComboX, dropComboW = LXSW.comboRoom(dropComboX, dropComboW)]=],
    },
})
