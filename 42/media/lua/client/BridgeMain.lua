-- LX_SPLITSCREEN_GAMEPAD_Stay-With-Me: lee el ORIGINAL de Stay With Me instalado
-- (media/lua/client/BridgeMain.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_staywithme_split.py: no editar a mano.
require "LXSW_Core"

return LXSW.LoadPatched("media/lua/client/BridgeMain.lua", {
    {
        id = "despierta_con_el_primero",
        count = 1,
        find = [=[
awake = red ~= nil and not red:isAsleep()]=],
        repl = [=[
awake = red ~= nil and LXSW.anyAwake(red)]=],
    },
    {
        id = "no_soltarla_si_queda_alguien",
        count = 1,
        find = [=[
if playerIndex ~= nil and playerIndex ~= 0 then return end]=],
        repl = [=[
if LXSW.keepsHer(playerIndex) then return end]=],
    },
})
