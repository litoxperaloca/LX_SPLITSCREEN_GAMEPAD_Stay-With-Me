-- LX_SPLITSCREEN_GAMEPAD_Stay-With-Me: lee el ORIGINAL de Stay With Me instalado
-- (media/lua/client/ui/BridgeProgress.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_staywithme_split.py: no editar a mano.
require "LXSW_Core"

return LXSW.LoadPatched("media/lua/client/ui/BridgeProgress.lua", {
    {
        id = "progreso_de_quien_mira_1",
        count = "*",
        find = [=[
view3D(0)]=],
        repl = [=[
view3D(LXSW.num())]=],
    },
    {
        id = "progreso_de_quien_mira_2",
        count = "*",
        find = [=[
isCanSee(0)]=],
        repl = [=[
isCanSee(LXSW.num())]=],
    },
    {
        id = "progreso_de_quien_mira_3",
        count = "*",
        find = [=[
screenPoint(0,]=],
        repl = [=[
screenPoint(LXSW.num(),]=],
    },
    {
        id = "progreso_de_quien_mira_4",
        count = "*",
        find = [=[
isoToScreenX(0,]=],
        repl = [=[
isoToScreenX(LXSW.num(),]=],
    },
    {
        id = "progreso_de_quien_mira_5",
        count = "*",
        find = [=[
isoToScreenY(0,]=],
        repl = [=[
isoToScreenY(LXSW.num(),]=],
    },
    {
        id = "progreso_de_quien_mira_6",
        count = "*",
        find = [=[
getZoom(0)]=],
        repl = [=[
getZoom(LXSW.num())]=],
    },
    {
        id = "progreso_en_cada_pantalla",
        count = 1,
        find = [=[
        jo:DrawTexturePercentage(bg,]=],
        repl = [=[
        if LXSW.progressBars(self, v, bg, fg, s) then return end
        jo:DrawTexturePercentage(bg,]=],
    },
})
