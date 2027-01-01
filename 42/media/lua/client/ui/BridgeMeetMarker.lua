-- LX_SPLITSCREEN_GAMEPAD_Stay-With-Me: lee el ORIGINAL de Stay With Me instalado
-- (media/lua/client/ui/BridgeMeetMarker.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_staywithme_split.py: no editar a mano.
require "LXSW_Core"

return LXSW.LoadPatched("media/lua/client/ui/BridgeMeetMarker.lua", {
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
        id = "marcador_de_quien_mira_1",
        count = "*",
        find = [=[
getScreenLeft(0)]=],
        repl = [=[
getScreenLeft(LXSW.num())]=],
    },
    {
        id = "marcador_de_quien_mira_2",
        count = "*",
        find = [=[
getScreenTop(0)]=],
        repl = [=[
getScreenTop(LXSW.num())]=],
    },
    {
        id = "marcador_de_quien_mira_3",
        count = "*",
        find = [=[
getZoom(0)]=],
        repl = [=[
getZoom(LXSW.num())]=],
    },
    {
        id = "marcador_de_quien_mira_4",
        count = "*",
        find = [=[
getOffX(0)]=],
        repl = [=[
getOffX(LXSW.num())]=],
    },
    {
        id = "marcador_de_quien_mira_5",
        count = "*",
        find = [=[
getOffY(0)]=],
        repl = [=[
getOffY(LXSW.num())]=],
    },
    {
        id = "marcador_de_quien_mira_6",
        count = "*",
        find = [=[
isoToScreenX(0,]=],
        repl = [=[
isoToScreenX(LXSW.num(),]=],
    },
    {
        id = "marcador_de_quien_mira_7",
        count = "*",
        find = [=[
isoToScreenY(0,]=],
        repl = [=[
isoToScreenY(LXSW.num(),]=],
    },
})
