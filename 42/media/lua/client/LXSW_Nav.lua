--[[
    LX_SPLITSCREEN_GAMEPAD_Stay-With-Me - moverse con mando por las ventanas de ella.

    El original no tiene soporte de mando en ninguna ventana. En vez de copiar y rehacer cada una, esto mira que
    controles hay a la vista (botones, casillas, listas desplegables, deslizadores, cajas de texto, filas y
    lugares de equipo) y va de uno a otro segun donde estan en pantalla. Solo trabaja mientras hay una ventana
    abierta por alguien con mando; los controles se buscan al apretar algo, no en cada cuadro.
]]
require "LXSW_Core"
require "LXSW_Hooks"
require "LXSW_Pad"
require "ISUI/ISButton"
require "ISUI/ISTickBox"
require "ISUI/ISComboBox"
require "ISUI/ISTabPanel"
require "ISUI/ISToolTip"
require "ISUI/ISTextEntryBox"
require "ISUI/ISRichTextPanel"
require "ISUI/ISScrollingListBox"
require "RadioCom/ISUIRadio/ISSliderPanel"

local floor, max, min, abs = math.floor, math.max, math.min, math.abs

LXSW.Nav = LXSW.Nav or {}
local Nav = LXSW.Nav

local GOLD = { r = 0.96, g = 0.78, b = 0.42 }
local RELEASE_MS = 250

local function isA(element, class)
    local t = element
    for _ = 1, 12 do
        if t == nil or class == nil then return false end
        if t == class then return true end
        t = getmetatable(t)
    end
    return false
end
LXSW.isA = isA

-- =====================================================================
-- Que se puede elegir
-- =====================================================================

-- Clases del original que se eligen enteras (las ventanas pueden no existir si cambia la version).
local function isSlot(element) return isA(element, BridgeEquipSlot) or isA(element, BridgeEquipSuperSlot) end

local function kindOf(element)
    if isA(element, ISButton) then return element.enable ~= false and "button" or "none" end
    if isA(element, ISTickBox) then return element.enable ~= false and "tick" or "none" end
    if isA(element, ISComboBox) then return not element.disabled and "combo" or "none" end
    if isA(element, ISSliderPanel) then return not element.disabled and "slider" or "none" end
    if isA(element, ISTextEntryBox) then return "entry" end
    if isA(element, ISScrollingListBox) then return "list" end
    if isSlot(element) then return "slot" end
    return nil
end

local function corner(win, element)
    return element:getAbsoluteX() - win:getAbsoluteX(), element:getAbsoluteY() - win:getAbsoluteY()
end

-- El lugar de un objetivo, medido desde la esquina de la ventana.
local function place(win, t)
    local el = t.el
    local x, y = corner(win, el)
    if t.kind == "tick" then
        local step = el.itemHgt + 10
        local first = (el.height - (#el.options * step - 10)) / 2
        return x, y + first + (t.index - 1) * step, el.width, el.itemHgt
    elseif t.kind == "row" or t.kind == "run" then
        local item = el.items[t.index]
        if not item then return nil end
        y = y + el:topOfItem(t.index) + el:getYScroll()
        local h = item.height or el.itemheight
        if t.kind == "run" then return x + el:runZone(), y, el.width - el:runZone() - 2, h end
        local w = el.width
        if item.runEnabled and el.runZone then w = el:runZone() - 2 end
        return x + 1, y, w - 2, h
    end
    return x, y, el.width, el.height
end

-- Los hijos segun Java, que es lo que se ve: la ventana principal del original se inicializa despues de crear sus
-- controles y su lista de Lua queda vacia.
local function childrenOf(element)
    local controls, list = element.javaObject:getControls(), {}
    for i = 0, controls:size() - 1 do
        local child = controls:get(i):getTable()
        if child and child.javaObject then list[#list + 1] = child end
    end
    return list
end

local function collect(win)
    local list, text = {}, nil
    local hidden = { [win.closeButton or 0] = true, [win.collapseButton or 0] = true, [win.pinButton or 0] = true,
        [win.infoButton or 0] = true, [win.resizeWidget or 0] = true, [win.resizeWidget2 or 0] = true }

    local function add(el, kind, index, clip, scroll)
        local t = { el = el, kind = kind, index = index, scroll = scroll }
        local x, y, w, h = place(win, t)
        if not x or w <= 0 or h <= 0 then return end
        t.x, t.y, t.w, t.h = x, y, w, h
        t.out = y + h <= clip[1] + 3 or y >= clip[2] - 3
        list[#list + 1] = t
    end

    local function visit(parent, clip, scroll)
        for _, el in ipairs(childrenOf(parent)) do
            if not hidden[el] and el:isVisible() then
                local kind = kindOf(el)
                if kind == "list" then
                    local _, y = corner(win, el)
                    local inside = { max(clip[1], y), min(clip[2], y + el.height) }
                    for i, item in ipairs(el.items) do
                        if (item.height or 1) > 0 and item.kind ~= "header" and item.kind ~= "space" then
                            add(el, "row", i, inside, el)
                            if item.runEnabled and el.runZone then add(el, "run", i, inside, el) end
                        end
                    end
                elseif kind == "tick" then
                    for i, name in ipairs(el.options) do
                        if not el.disabledOptions[name] then add(el, kind, i, clip, scroll) end
                    end
                elseif kind then
                    if kind ~= "none" then add(el, kind, nil, clip, scroll) end
                else
                    if isA(el, ISRichTextPanel) then text = el end
                    local _, y = corner(win, el)
                    local inside, holder = clip, scroll
                    if el:getScrollHeight() > el:getHeight() + 1 then
                        inside, holder = { max(clip[1], y), min(clip[2], y + el:getHeight()) }, el
                    end
                    visit(el, inside, holder)
                end
            end
        end
    end

    local top = win.popup
    if top and top:isVisible() then
        visit(top, { -99999, 99999 }, nil) -- las capas de ropa de un mismo lugar: mientras se ven, se elige entre ellas
    else
        visit(win, { 0, win.height }, nil)
    end
    win.lxText = text
    -- El numero al lado de una barra es la misma opcion: con mando se mueve la barra.
    for i = #list, 1, -1 do
        local t = list[i]
        if t.kind == "entry" then
            for _, s in ipairs(list) do
                if s.kind == "slider" and s.el.parent == t.el.parent and abs(s.y + s.h / 2 - t.y - t.h / 2) < s.h / 2 then
                    table.remove(list, i)
                    break
                end
            end
        end
    end
    return list
end
Nav.collect = collect

local function same(a, b) return a and b and a.el == b.el and a.kind == b.kind and a.index == b.index end

-- =====================================================================
-- Lo elegido
-- =====================================================================

local function commit(win)
    local slider = win.lxSlider
    if not slider or not win.lxDirty then return end
    win.lxDirty = nil
    if type(slider.onRelease) == "function" then LXSW.command(win.lxNum, slider.onRelease, slider) end
end

local function leave(win)
    commit(win)
    if win.lxSlider then win.lxSlider:setJoypadFocused(false) end
    win.lxSlider, win.lxFocus = nil, nil
    local t = win.lxSel
    local page = t and t.kind == "row" and t.el.page
    if page and page.removeTooltip then page:removeTooltip() end
end

-- Que lo elegido quede a la vista adentro de lo que se desplaza.
local function reveal(win, t)
    local s = t.scroll
    if not s then return end
    local _, top = corner(win, s)
    local bottom = top + s:getHeight() - 3
    top = top + 3
    local by = t.y < top and top - t.y or t.y + t.h > bottom and bottom - (t.y + t.h) or 0
    if by == 0 then return end
    local most = min(0, s:getHeight() - s:getScrollHeight())
    s.smoothScrollTargetY = nil
    s:setYScroll(max(most, min(0, s:getYScroll() + by)))
end

local function pick(win, t, keepColumn)
    if same(win.lxSel, t) then
        win.lxSel = t
        return
    end
    leave(win)
    win.lxSel = t
    if not t then return end
    reveal(win, t)
    local x, y, w, h = place(win, t)
    if not keepColumn or win.lxX < x or win.lxX > x + w then win.lxX = x + w / 2 end
    win.lxY = y + h / 2
    if t.kind == "slider" then
        win.lxSlider, win.lxValue, win.lxDirty = t.el, t.el:getCurrentValue(), nil
        t.el:setJoypadFocused(true, getJoypadData(win.lxNum)) -- asi tambien lo mueve la palanca derecha, como en el juego
    elseif t.kind == "slot" then
        win.lxFocus = t.el
    elseif t.kind == "row" then
        t.el.selected = t.index
        local page = t.el.page
        if page and page.onHoverItem then
            -- La fila de habilidades muestra el detalle del nivel que esta subiendo.
            local item = t.el.items[t.index]
            local unit = (t.el.unit or 0) + 2
            t.el.getMouseX = function(list) return (list.barX or 0) + min(9, item.level or 0) * unit + 1 end
            page:onHoverItem(item)
            t.el.getMouseX = nil
        end
    end
    Nav.tip(win, t)
end

local function first(list)
    local best = nil
    for _, t in ipairs(list) do
        if not t.out and (best == nil or t.y < best.y - 4 or (abs(t.y - best.y) <= 4 and t.x < best.x)) then best = t end
    end
    return best
end

-- Al abrir o cambiar de hoja: lo primero de la hoja, no los botones del titulo.
local function start(win, list)
    local body, bar = {}, win.titleBarHeight and win:titleBarHeight() or 0
    for _, t in ipairs(list) do
        if t.y >= bar - 2 then body[#body + 1] = t end
    end
    return first(body) or first(list)
end

local function closest(win, list)
    local best, least = nil, nil
    for _, t in ipairs(list) do
        if not t.out then
            local d = abs(t.x + t.w / 2 - win.lxX) + abs(t.y + t.h / 2 - win.lxY) * 2
            if not least or d < least then best, least = t, d end
        end
    end
    return best
end

-- Lo elegido sigue existiendo? Las hojas se rehacen solas (cambio de escala, de dia, de lista).
local function current(win, list)
    for _, t in ipairs(list) do
        if same(t, win.lxSel) then
            win.lxSel = t
            return t
        end
    end
    local t = win.lxX and closest(win, list) or start(win, list)
    pick(win, t)
    return t
end

local function alive(win, t)
    local el = t.el
    if not el.javaObject or not el:isReallyVisible() then return false end
    if t.kind == "button" and el.enable == false then return false end
    if t.kind == "row" or t.kind == "run" then return el.items[t.index] ~= nil end
    return true
end

-- =====================================================================
-- Moverse
-- =====================================================================

local function gap(v, from, size) return v < from and from - v or v > from + size and v - from - size or 0 end

local function scrollBy(panel, by)
    if not panel then return end
    local most = min(0, panel:getHeight() - panel:getScrollHeight())
    panel:setYScroll(max(most, min(0, panel:getYScroll() - by)))
end

function Nav.move(win, dx, dy)
    local combo = win.lxCombo
    if combo then
        if dy < 0 then combo:onJoypadDirUp() elseif dy > 0 then combo:onJoypadDirDown() end
        return
    end
    local list = collect(win)
    local at = current(win, list)
    if not at then return scrollBy(win.lxText, dy * 40) end
    if dx ~= 0 and at.kind == "slider" then
        local slider = at.el
        if dx > 0 then slider:onJoypadDirRight() else slider:onJoypadDirLeft() end
        return
    end
    local best, least = nil, nil
    local cx, cy = at.x + at.w / 2, at.y + at.h / 2
    for _, t in ipairs(list) do
        if t ~= at and (not t.out or (t.scroll ~= nil and t.scroll == at.scroll)) then
            local ahead, along, off
            if dx ~= 0 then
                ahead = (t.x + t.w / 2 - cx) * dx
                along = dx > 0 and t.x - at.x - at.w or at.x - t.x - t.w
                off = gap(cy, t.y, t.h)
            else
                ahead = (t.y + t.h / 2 - cy) * dy
                along = dy > 0 and t.y - at.y - at.h or at.y - t.y - t.h
                off = gap(win.lxX, t.x, t.w)
                -- Un boton angosto justo abajo de una lista ancha: es lo que sigue, aunque no este en la columna.
                if t.x < at.x + at.w and at.x < t.x + t.w then off = off / 12 end
            end
            local slack = -min(dx ~= 0 and at.w or at.h, dx ~= 0 and t.w or t.h) / 2
            if ahead > 3 and along > slack then
                local score = max(0, along) + off * 3 + ahead * 0.01
                if not least or score < least then best, least = t, score end
            end
        end
    end
    if best then return pick(win, best, dy ~= 0) end
    if dy ~= 0 then scrollBy(at.scroll or win.lxText, dy * 40) end
end

-- LB y RB: cambian de hoja. Donde no hay hojas, pasan el texto.
function Nav.turn(win, by)
    local panel = win.panel
    if win.lxCombo or (win.popup and win.popup:isVisible()) then return end
    if isA(panel, ISTabPanel) and #panel.viewList > 1 then
        local index = (panel:getActiveViewIndex() - 1 + by + #panel.viewList) % #panel.viewList + 1
        leave(win)
        LXSW.as(win.lxNum, panel.activateView, panel, panel.viewList[index].name)
        panel:ensureVisible(index) -- en media pantalla no entran los nombres de todas las hojas
        win.lxSel, win.lxX = nil, nil
        return pick(win, start(win, collect(win)))
    end
    collect(win)
    scrollBy(win.lxText, by * (win.lxText and win.lxText:getHeight() * 0.6 or 0))
end

-- =====================================================================
-- Equipo: lo que con el mouse es arrastrar
-- =====================================================================

-- Lo que lleva esa persona (o ella en su mochila) y entra en ese lugar, sin repetir iguales.
local function gifts(slot, num)
    local player, her = LXSW.human(num), BridgeEquip.her()
    local list, seen = {}, {}
    if not player or not her then return list end
    local function accepts(item)
        if slot.region then
            return BridgeEquip.canHandOver(her, player, item)
                and (BridgeEquip.regionAccepts(slot.region, item) or slot:gearTarget(item) ~= nil)
        end
        return slot:canAccept(item)
    end
    for _, owner in ipairs({ player, her }) do
        local all = owner:getInventory():getAllEvalRecurse(accepts)
        for i = 0, all:size() - 1 do
            local item = all:get(i)
            local key = item:getFullType() .. item:getDisplayName()
            if not seen[key] and #list < 20 then
                seen[key] = true
                list[#list + 1] = item
            end
        end
    end
    return list
end

local function slotMenu(win, slot)
    local num = win.lxNum
    local x, y = slot:getAbsoluteX() + slot.width / 2, slot:getAbsoluteY() + slot.height / 2
    LXSW.spot = { x = x, y = y }
    local context = LXSW.contextMenu()
    if slot:getItemForMenu() then slot:openMenu(1, 1) end
    LXSW.spot = nil
    if slot.togglePopup and slot.items and #slot.items > 1 then
        context:addOption(LXSW.text("layers", tostring(#slot.items)), slot, slot.togglePopup)
    end
    local items = gifts(slot, num)
    if #items > 0 then
        local option = context:addOption(LXSW.text("give"))
        local sub = ISContextMenu:getNew(context)
        context:addSubMenu(option, sub)
        for _, item in ipairs(items) do
            sub:addOption(item:getDisplayName(), slot, slot.acceptItem, item).itemForTexture = item
        end
    end
    if context:isEmpty() then
        context:setVisible(false)
        return LXSW.note(num, LXSW.text("slot_empty"))
    end
    local left, top, w, h = LXSW.area(num)
    context:setX(max(left, min(x, left + w - context:getWidth())))
    context:setY(max(top, min(y, top + h - context:getHeight())))
    context.origin, context.mouseOver = win, 1
    setJoypadFocus(num, context)
end

-- =====================================================================
-- Elegir y volver
-- =====================================================================

-- Mientras la lista esta abierta con mando, el mouse del otro jugador no cuenta: el original deshace la vista previa
-- del peinado cada vez que el mouse se mueve afuera, y con mando eso la volvia a armar en cada cuadro.
local function openCombo(win, combo)
    combo:setJoypadFocused(true)
    combo:forceClick()
    if not combo.expanded then return end
    win.lxCombo, win.lxOutside = combo, rawget(combo, "onMouseMoveOutside")
    combo.onMouseMoveOutside = function() end
end

local function closeCombo(win, accept)
    local combo, outside = win.lxCombo, win.lxOutside
    win.lxCombo, win.lxOutside = nil, nil
    combo.onMouseMoveOutside = outside
    if accept then combo:forceClick() end
    combo:setJoypadFocused(false)
    combo:onMouseMoveOutside(0, 0)
end

local function act(win)
    local num = win.lxNum
    local t = current(win, collect(win))
    if not t then return end
    local el = t.el
    if t.kind == "button" then
        el:forceClick()
    elseif t.kind == "tick" then
        el.joypadIndex = t.index
        el:forceClick()
    elseif t.kind == "combo" then
        openCombo(win, el)
    elseif t.kind == "entry" then
        LXSW.write(num, el, win, function(entry)
            if entry.onTextChangeFunction then entry:onTextChange() end
            if entry.onCommandEntered then entry:onCommandEntered() end
        end)
    elseif t.kind == "run" then
        el:onMouseDown(el:runZone() + 1, el:topOfItem(t.index) + 2)
    elseif t.kind == "row" then
        if isA(el, BridgeOrderList) then
            el.selected = t.index
            el.onToggle(el.items[t.index])
        else
            el:onMouseDown(12, el:topOfItem(t.index) + 2)
        end
    elseif t.kind == "slot" then
        slotMenu(win, el)
    end
end

local function choose(win)
    if win.lxCombo then return closeCombo(win, true) end
    act(win)
end

local function back(win)
    if win.lxCombo then return closeCombo(win) end
    if win.popup and win.popup:isVisible() then
        return win:hidePopup()
    end
    win:close()
end

-- =====================================================================
-- Consejo de lo elegido
-- =====================================================================

local function dropTip(win)
    local tip = win.lxTip
    if not tip then return end
    tip:setVisible(false)
    tip:removeFromUIManager()
    win.lxTip = nil
end

function Nav.tip(win, t)
    dropTip(win)
    local el = t and t.el
    local words = el and t.kind ~= "slot" and (t.kind == "row" and el.items[t.index].tooltip or el.tooltip)
    if type(words) ~= "string" or words == "" then return end
    local left, top, w, h = LXSW.area(win.lxNum)
    local tip = ISToolTip:new()
    tip:initialise()
    tip:setOwner(win)
    tip.description, tip.maxLineWidth = words, min(460, w - 40)
    tip:addToUIManager()
    tip:setVisible(true)
    tip:setAlwaysOnTop(true)
    tip:doLayout()
    -- Afuera de la ventana si hay lugar; si no, en la punta mas lejos de lo elegido.
    local above, below = win:getY() - tip.height - 6, win:getY() + win.height + 6
    local y = below
    if below + tip.height > top + h then y = above >= top and above or t.y > win.height / 2 and top + 4 or top + h - tip.height - 4 end
    tip:setDesiredPosition(max(left + 4, min(win:getX() + (win.width - tip.width) / 2, left + w - tip.width - 4)), y)
    win.lxTip = tip
end

-- =====================================================================
-- Cada cuadro, con la ventana abierta
-- =====================================================================

local function frame(win)
    if win.lxW ~= win.width or win.lxH ~= win.height then
        win.lxW, win.lxH = win.width, win.height
        LXSW.inside(win, win.lxNum)
    end
    local combo = win.lxCombo
    if combo and (not combo.expanded or combo.popup.parentCombo ~= combo) then
        -- La lista desplegable es una sola para todo el juego: otra persona abrio la suya o hizo clic afuera.
        combo.expanded = false
        closeCombo(win)
    end
    local slider = win.lxSlider
    if slider then
        if slider:getCurrentValue() ~= win.lxValue then
            win.lxValue, win.lxDirty, win.lxDirtyAt = slider:getCurrentValue(), true, getTimestampMs()
        elseif win.lxDirty and getTimestampMs() - win.lxDirtyAt > RELEASE_MS then
            commit(win)
        end
    end
    -- Las capas de un lugar se abren y se cierran solas: lo elegido pasa a ser una de ellas, y despues vuelve.
    local layers = win.popup ~= nil and win.popup:isVisible()
    if layers ~= (win.lxLayers or false) then
        win.lxLayers = layers
        if layers then win.lxOwner, win.lxSel = win.popup.owner, nil
        elseif win.lxOwner then
            pick(win, { el = win.lxOwner, kind = "slot" })
            win.lxOwner = nil
        end
    end
    local t = win.lxSel
    if t == nil or not alive(win, t) then current(win, collect(win)) end
end

local function draw(win)
    local pads, t = Joypad.Texture or {}, win.lxSel
    local size = max(16, (win.titleBarHeight and win:titleBarHeight() or 20) - 4)
    if getJoypadFocus(win.lxNum) ~= win and not win.lxCombo then return end
    if t and alive(win, t) then
        local x, y, w, h = place(win, t)
        if x then
            win:drawRectBorder(x - 1, y - 1, w + 2, h + 2, 1, GOLD.r, GOLD.g, GOLD.b)
            win:drawRectBorder(x - 2, y - 2, w + 4, h + 4, 1, GOLD.r, GOLD.g, GOLD.b)
        end
    end
    -- Que aprieta cada cosa: B cierra, LB y RB pasan de hoja.
    local x = win.closeButton and win.closeButton:getX() < win.width / 2 and win.closeButton:getRight() + 4 or 4
    local icons = { pads.BButton }
    if isA(win.panel, ISTabPanel) and #win.panel.viewList > 1 or win.lxText then icons = { pads.BButton, pads.LBumper, pads.RBumper } end
    for _, texture in ipairs(icons) do
        win:drawTextureScaledAspect(texture, x, 2, size, size, 1, 1, 1, 1)
        x = x + size + 3
    end
end

-- =====================================================================
-- Ponerlo y sacarlo
-- =====================================================================

function Nav.attach(win)
    local num = win.lxNum
    win.lxPad, win.ignoreAim, win.disableJoypadNavigation = true, true, true
    win.lxX, win.lxY = nil, 0
    local prerender, render = win.prerender, win.render
    win.prerender = function(self)
        prerender(self)
        if self.lxPad then LXSW.as(num, frame, self) end
    end
    win.render = function(self)
        render(self)
        if self.lxPad and self.isCollapsed ~= true then draw(self) end
    end
    local function go(dx, dy) return function(self) LXSW.as(num, Nav.move, self, dx, dy) end end
    win.onJoypadDirUp, win.onJoypadDirDown = go(0, -1), go(0, 1)
    win.onJoypadDirLeft, win.onJoypadDirRight = go(-1, 0), go(1, 0)
    win.onJoypadDown = function(self, button)
        if button == Joypad.AButton then return LXSW.command(num, choose, self) end
        if button == Joypad.BButton then return LXSW.command(num, back, self) end
        if button == Joypad.LBumper then return Nav.turn(self, -1) end
        if button == Joypad.RBumper then return Nav.turn(self, 1) end
    end
    win.onGainJoypadFocus = function(self, joypad) self.joyfocus = joypad end
    win.onLoseJoypadFocus = function(self) self.joyfocus = nil end
    if win.popup then
        -- El original esconde las capas cuando no tienen el mouse encima.
        win.popup.isMouseOver = function() return true end
        win.popup.onMouseUpOutside = function() end
    end
end

function Nav.detach(win)
    if not win.lxPad then return end
    leave(win)
    dropTip(win)
    if win.lxCombo then
        closeCombo(win)
    end
    win.lxPad, win.lxSel = nil, nil
end

-- El cartel con los datos de la prenda: al lado de su lugar, no del mouse.
if BridgeEquip then
    LXSW.wrap(BridgeEquip, "showTooltip", function(original)
        return function(item, ...)
            original(item, ...)
            local win, tip = BridgeEquip.instance, BridgeEquip.tooltip
            local slot = win and win.lxPad and win.lxFocus
            if not slot or not tip then return end
            local left, top, w, h = LXSW.area(win.lxNum)
            tip.followMouse = false
            local wide = tip.width > 0 and tip.width or 240 -- se mide recien al dibujarlo
            local x = win:getX() + win.width + 6
            if x + wide > left + w then x = win:getX() - wide - 6 end
            tip:setX(max(left, min(x, left + w - wide)))
            tip:setY(max(top, min(slot:getAbsoluteY(), top + h - tip.height)))
        end
    end)
end
if BridgeEquipSlot then BridgeEquipSlot.getItemForMenu = function(slot) return slot:getItem() end end
if BridgeEquipSuperSlot then
    BridgeEquipSuperSlot.getItemForMenu = function(slot)
        slot:refreshItems()
        return slot.items[1]
    end
end
