-- LX_SPLITSCREEN_GAMEPAD_Stay-With-Me: lee el ORIGINAL de Stay With Me instalado
-- (media/lua/client/ui/BridgeMenu.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_staywithme_split.py: no editar a mano.
require "LXSW_Core"

return LXSW.LoadPatched("media/lua/client/ui/BridgeMenu.lua", {
    {
        id = "jugador_que_corresponde",
        count = "*",
        find = [=[
getSpecificPlayer(0)]=],
        repl = [=[
LXSW.player()]=],
    },
    {
        id = "menu_de_cada_jugador",
        count = "*",
        find = [=[
playerNum ~= nil and playerNum ~= 0]=],
        repl = [=[
LXSW.skip(playerNum)]=],
    },
    {
        id = "casilla_de_enfrente",
        count = 2,
        find = [=[
getMouseX(), getMouseY()]=],
        repl = [=[
LXSW.mouseX(), LXSW.mouseY()]=],
    },
    {
        id = "vehiculo_de_enfrente",
        count = 3,
        find = [=[
IsoObjectPicker.Instance:PickVehicle(getMouseXScaled(), getMouseYScaled())]=],
        repl = [=[
LXSW.vehicleUnder()]=],
    },
    {
        id = "barra_lateral_del_jugador_1",
        count = 2,
        find = [=[
getCore():getScreenHeight()]=],
        repl = [=[
LXSW.screenH(0)]=],
    },
    {
        id = "veni_conmigo_en_el_menu",
        count = 1,
        find = [=[
if env.mode ~= "follow" then
        context:addOption(tr("ComeWithMe")]=],
        repl = [=[
if env.mode ~= "follow" or not LXSW.withMe() then
        context:addOption(tr("ComeWithMe")]=],
    },
})
