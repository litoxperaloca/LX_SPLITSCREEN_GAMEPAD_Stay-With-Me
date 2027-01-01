-- LX_SPLITSCREEN_GAMEPAD_Stay-With-Me: lee el ORIGINAL de Stay With Me instalado
-- (media/lua/client/social/BridgeSpeech.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_staywithme_split.py: no editar a mano.
require "LXSW_Core"

return LXSW.LoadPatched("media/lua/client/social/BridgeSpeech.lua", {
    {
        id = "subtitulos_de_cualquier_jugador",
        count = 1,
        find = [=[
z == BridgeData.owner()]=],
        repl = [=[
LXSW.isOne(z)]=],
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
    {
        id = "globo_en_cada_pantalla_1",
        group = "globo",
        count = 1,
        find = [=[
Bridge.screenPoint(0,]=],
        repl = [=[
Bridge.screenPoint(LXSW.num(),]=],
    },
    {
        id = "globo_en_cada_pantalla_2",
        group = "globo",
        count = 1,
        find = [=[
if sx == nil or anchorY == nil then return end]=],
        repl = [=[
if sx == nil or not LXSW.inView(LXSW.num(), sx, anchorY) then return end]=],
    },
    {
        id = "globo_en_su_mitad",
        group = "globo",
        count = 1,
        find = [=[
        local typed = Bridge.speechFontType() ~= nil
]=],
        repl = [=[
        local typed = Bridge.speechFontType() ~= nil
        sx = LXSW.bubbleX(sx, font)
]=],
    },
    {
        id = "globo_angosto",
        count = 2,
        find = [=[
typed and speechWrapMeasured(font, line.text) or]=],
        repl = [=[
(typed or LXSW.split()) and speechWrapMeasured(font, line.text, LXSW.bubbleWidth()) or]=],
    },
    {
        id = "subtitulos_en_cada_pantalla_1",
        group = "subtitulos",
        count = 1,
        find = [=[
math.floor(sh * 0.82)]=],
        repl = [=[
LXSW.top() + math.floor(sh * 0.82)]=],
    },
    {
        id = "subtitulos_en_cada_pantalla_2",
        group = "subtitulos",
        count = 1,
        find = [=[
local cx = sw / 2]=],
        repl = [=[
local cx = LXSW.left() + sw / 2]=],
    },
})
