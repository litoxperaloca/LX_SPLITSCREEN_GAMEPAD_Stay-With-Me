-- LX_SPLITSCREEN_GAMEPAD_Stay-With-Me: lee el ORIGINAL de Stay With Me instalado
-- (media/lua/client/inventory/BridgeInventory.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_staywithme_split.py: no editar a mano.
require "LXSW_Core"

return LXSW.LoadPatched("media/lua/client/inventory/BridgeInventory.lua", {
    {
        id = "menu_de_cada_jugador",
        count = "*",
        find = [=[
playerNum ~= nil and playerNum ~= 0]=],
        repl = [=[
LXSW.skip(playerNum)]=],
    },
    {
        id = "su_inventario_en_cada_botin",
        count = 1,
        find = [=[
page.player ~= nil and page.player ~= 0]=],
        repl = [=[
LXSW.skip(page.player)]=],
    },
    {
        id = "marcas_en_cada_botin",
        count = 1,
        find = [=[
pane.player ~= nil and pane.player ~= 0]=],
        repl = [=[
LXSW.skip(pane.player)]=],
    },
    {
        id = "refrescar_todos_1",
        count = 1,
        find = [=[
getPlayerInventory(0)]=],
        repl = [=[
LXSW.inventories()]=],
    },
    {
        id = "refrescar_todos_2",
        count = 1,
        find = [=[
getPlayerLoot(0)]=],
        repl = [=[
LXSW.loots()]=],
    },
    {
        id = "cola_de_todos",
        count = 2,
        find = [=[
ISTimedActionQueue.getTimedActionQueue(getSpecificPlayer(0))]=],
        repl = [=[
LXSW.queues()]=],
    },
    {
        id = "jugador_que_corresponde",
        count = "*",
        find = [=[
getSpecificPlayer(0)]=],
        repl = [=[
LXSW.player()]=],
    },
})
