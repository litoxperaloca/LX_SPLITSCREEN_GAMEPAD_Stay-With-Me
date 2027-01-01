-- LX_SPLITSCREEN_GAMEPAD_Stay-With-Me: lee el ORIGINAL de Stay With Me instalado
-- (media/lua/client/ui/BridgeRadial.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_staywithme_split.py: no editar a mano.
require "LXSW_Core"

return LXSW.LoadPatched("media/lua/client/ui/BridgeRadial.lua", {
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
        id = "rueda_de_mando_propia",
        count = 1,
        find = [=[
local function sandboxControllerEnabled()
]=],
        repl = [=[
local function sandboxControllerEnabled()
    do return false end
]=],
    },
    {
        id = "veni_conmigo_a_cada_uno",
        count = 1,
        find = [=[
if BridgeData.modeOf(st) == "follow" then]=],
        repl = [=[
if BridgeData.modeOf(st) == "follow" and LXSW.withMe() then]=],
    },
})
