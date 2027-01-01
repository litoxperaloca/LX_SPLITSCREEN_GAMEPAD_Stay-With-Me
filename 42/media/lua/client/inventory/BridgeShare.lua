-- LX_SPLITSCREEN_GAMEPAD_Stay-With-Me: lee el ORIGINAL de Stay With Me instalado
-- (media/lua/client/inventory/BridgeShare.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_staywithme_split.py: no editar a mano.
require "LXSW_Core"

return LXSW.LoadPatched("media/lua/client/inventory/BridgeShare.lua", {
    {
        id = "golpes_de_cualquier_jugador",
        count = 2,
        find = [=[
local red = owner()
    if red == nil or plr ~= red then return end]=],
        repl = [=[
local red = LXSW.isOne(plr) and plr or nil
    if red == nil then return end]=],
    },
})
