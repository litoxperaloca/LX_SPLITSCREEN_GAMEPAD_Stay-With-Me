-- LX_SPLITSCREEN_GAMEPAD_Stay-With-Me: lee el ORIGINAL de Stay With Me instalado
-- (media/lua/client/work/BridgeWorkSelect.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_staywithme_split.py: no editar a mano.
require "LXSW_Core"

return LXSW.LoadPatched("media/lua/client/work/BridgeWorkSelect.lua", {
    {
        id = "registro_sin_nombre",
        count = 1,
        find = [=[
tostring(kind) .. " "]=],
        repl = [=[
tostring(self.kind) .. " "]=],
    },
})
