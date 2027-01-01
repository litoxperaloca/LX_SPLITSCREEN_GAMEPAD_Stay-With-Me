-- LX_SPLITSCREEN_GAMEPAD_Stay-With-Me: lee el ORIGINAL de Stay With Me instalado
-- (media/lua/client/inventory/BridgeEquip.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_staywithme_split.py: no editar a mano.
require "LXSW_Core"

return LXSW.LoadPatched("media/lua/client/inventory/BridgeEquip.lua", {
    {
        id = "ventana_de_su_jugador_1",
        count = 1,
        find = [=[
getPlayerInventory(0)]=],
        repl = [=[
getPlayerInventory(LXSW.num())]=],
    },
    {
        id = "ventana_de_su_jugador_2",
        count = 1,
        find = [=[
getPlayerLoot(0)]=],
        repl = [=[
getPlayerLoot(LXSW.num())]=],
    },
    {
        id = "menu_de_la_prenda",
        count = 2,
        find = [=[
ISContextMenu.get(0, getMouseX(), getMouseY())]=],
        repl = [=[
LXSW.contextMenu()]=],
    },
    {
        id = "jugador_de_la_ventana",
        count = 1,
        find = [=[
pcall(function() p = getSpecificPlayer(n or 0) end)]=],
        repl = [=[
p = LXSW.equipPlayer(n)]=],
    },
    {
        id = "casilla_con_foco",
        count = 1,
        find = [=[
local item = findHoverItem(win)]=],
        repl = [=[
local item = LXSW.slotItem(win, findHoverItem)]=],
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
})
