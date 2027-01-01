-- LX_SPLITSCREEN_GAMEPAD_Stay-With-Me: lee el ORIGINAL de Stay With Me instalado
-- (media/lua/client/combat/BridgeGunfightTarget.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_staywithme_split.py: no editar a mano.
require "LXSW_Core"

return LXSW.LoadPatched("media/lua/client/combat/BridgeGunfightTarget.lua", {
    {
        id = "no_apuntar_a_ningun_jugador",
        count = 1,
        find = [=[
    add(BridgeData.owner())
]=],
        repl = [=[
    for _, p in ipairs(LXSW.people()) do add(p) end
]=],
    },
    {
        id = "motivo_es_un_jugador",
        count = 1,
        find = [=[
hit == BridgeData.owner()]=],
        repl = [=[
LXSW.isOne(hit)]=],
    },
})
