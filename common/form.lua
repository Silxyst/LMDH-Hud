--[[
    LMDH Hud - common/form.lua
    Mini framework das janelas de configurações.
    Cada página é uma lista de itens (section, toggle, slider, select, button, custom)
    desenhada em cartões arredondados: rótulo à esquerda, controle à direita.
    Inspirado em APEX-HUD common/form.lua
--]]
local window = require("common.window")
local kit = require("common.kit")

local form = { X = 200, W = 600 }

local ROW, HEAD, PAD = 38, 34, 18
local CARD_BG = rgbm(1, 1, 1, 0.045)
local LINE = rgbm(1, 1, 1, 0.06)
local DARK = rgbm(0.06, 0.08, 0.07, 1)
local DIMMER = rgbm(1, 1, 1, 0.5)

form.ROW = ROW
form.PAD = PAD

local MINT = rgbm.from0255(96, 214, 160, 1)
local COLOR_WHITE = rgbm(1, 1, 1, 1)
local COLOR_DIM = rgbm(1, 1, 1, 0.62)

function form.setAccent(color)
    if color then
        MINT = color
    end
end

local function L(key)
    if key == nil then
        return ""
    end
    return tostring(key)
end
form.L = L

local function hit(x1, y1, x2, y2)
    return window.isMouseInWindow(ui.mouseLocalPos(), x1, x2, y1, y2)
end

local function hand()
    ui.setMouseCursor(ui.MouseCursor.Hand)
end

------------------------------------------------------------------ controles

function form.drawToggle(x, y, on)
    ui.drawRectFilled(vec2(x, y), vec2(x + 40, y + 22), on and MINT or rgbm(1, 1, 1, 0.16), 11)
    ui.drawCircleFilled(vec2(on and x + 29 or x + 11, y + 11), 8, on and DARK or COLOR_WHITE, 20)
end

function form.drawSlider(id, x, y, w, value, min, max, step)
    ui.setCursor(vec2(x, y))
    ui.invisibleButton("##lmdh" .. id, vec2(w, 26), ui.ButtonFlags.PressedOnClick)
    if ui.itemActive() then
        local t = math.clamp((ui.mouseLocalPos().x - x) / w, 0, 1)
        value = min + (max - min) * t
        if step and step > 0 then
            value = math.floor(value / step + 0.5) * step
        end
    end
    local t = math.clamp((value - min) / (max - min), 0, 1)
    local cy = y + 13
    ui.drawRectFilled(vec2(x, cy - 3), vec2(x + w, cy + 3), rgbm(1, 1, 1, 0.14), 3)
    ui.drawRectFilled(vec2(x, cy - 3), vec2(x + math.max(w * t, 6), cy + 3), MINT, 3)
    ui.drawCircleFilled(vec2(x + w * t, cy), 8, COLOR_WHITE, 24)
    if hit(x - 8, y, x + w + 8, y + 26) then
        hand()
    end
    return value
end

--- Controle segmentado alinhado à direita (xr = borda direita). Retorna o índice escolhido.
function form.drawSegmented(xr, y, labels, selected)
    local widths, total = {}, 4
    for i, t in ipairs(labels) do
        widths[i] = math.floor(ui.measureDWriteText(t, 12).x + 24)
        total = total + widths[i]
    end
    local x = xr - total
    ui.drawRectFilled(vec2(x, y), vec2(xr, y + 26), rgbm(1, 1, 1, 0.08), 13)
    local cx = x + 2
    for i, t in ipairs(labels) do
        local w = widths[i]
        local on = i == selected
        local over = hit(cx, y, cx + w, y + 26)
        if on then
            ui.drawRectFilled(vec2(cx, y + 2), vec2(cx + w, y + 24), MINT, 11)
        end
        kit.text(t, vec2(cx, y + 1), 12, on and DARK or (over and COLOR_WHITE or rgbm(1, 1, 1, 0.7)), w, 24)
        if over then
            hand()
            if ui.mouseClicked(ui.MouseButton.Left) then
                selected = i
            end
        end
        cx = cx + w
    end
    return selected
end

--- Botão em pílula. Retorna true quando clicado.
function form.drawButton(x, y, text, primary)
    local w = math.floor(ui.measureDWriteText(text, 12).x + 30)
    local over = hit(x, y, x + w, y + 28)
    local bg = rgbm(1, 1, 1, over and 0.16 or 0.09)
    local fg = COLOR_WHITE
    if primary then
        bg = over and rgbm(0.45, 0.9, 0.68, 1) or MINT
        fg = DARK
    end
    ui.drawRectFilled(vec2(x, y), vec2(x + w, y + 28), bg, 14)
    kit.text(text, vec2(x, y), 12, fg, w, 28)
    if over then
        hand()
        if ui.mouseClicked(ui.MouseButton.Left) then
            return true, w
        end
    end
    return false, w
end

------------------------------------------------------------------ cabeçalho

--- Título da página + botão de reset à direita. Retorna a próxima posição Y.
function form.header(titleKey, onReset)
    local x, w = form.X, form.W
    kit.text(L(titleKey), vec2(x, 20), 22, COLOR_WHITE, w * 0.6, 34, ui.Alignment.Start)
    if onReset then
        local label = "Reset Defaults"
        local bw = math.floor(ui.measureDWriteText(label, 12).x + 30)
        if form.drawButton(x + w - bw, 32, label) then
            onReset()
        end
    end
    return 70
end

------------------------------------------------------------------ páginas

local function drawRow(pageId, it, st, x, y, w)
    local xr = x + w - PAD
    local get = it.get and it.get(st)
    if it.t == "toggle" then
        local on
        if it.get then
            on = get and true or false
        else
            on = st[it.key] and true or false
        end
        form.drawToggle(xr - 40, y + (ROW - 22) / 2, on)
        if hit(x, y, x + w, y + ROW) then
            hand()
            if ui.mouseClicked(ui.MouseButton.Left) then
                if it.set then
                    it.set(st)
                else
                    st[it.key] = not on
                end
            end
        end
    elseif it.t == "slider" then
        local sw = it.w or 190
        local vw = 62
        local v = form.drawSlider(pageId .. it.key, xr - vw - 14 - sw, y + (ROW - 26) / 2, sw, st[it.key], it.min, it.max, it.step)
        st[it.key] = v
        kit.text(string.format(it.fmt or "%.0f", v), vec2(xr - vw, y), 12, COLOR_WHITE, vw, ROW, ui.Alignment.End)
    elseif it.t == "select" then
        local labels = {}
        for i, o in ipairs(it.options) do
            labels[i] = it.raw and o or L(o)
        end
        local old = it.get and it.get(st) or st[it.key]
        local new = form.drawSegmented(xr, y + (ROW - 26) / 2, labels, old)
        if new ~= old then
            if it.set then
                it.set(st, new)
            else
                st[it.key] = new
            end
            if it.onChange then
                it.onChange(st, new)
            end
        end
    elseif it.t == "button" then
        local label = L(it.label)
        local bw = math.floor(ui.measureDWriteText(label, 12).x + 30)
        if form.drawButton(xr - bw, y + (ROW - 28) / 2, label, it.primary) and it.action then
            it.action(st)
        end
        return
    elseif it.t == "custom" then
        it.draw(x, y, w, st)
        return
    end
    if it.label then
        kit.text(L(it.label), vec2(x + PAD, y), 13, COLOR_WHITE, w * 0.5, ROW, ui.Alignment.Start)
    end
end

--- Desenha uma página completa. Retorna a posição Y final.
function form.page(pageId, titleKey, st, defaults, items, onReset)
    local x, w = form.X, form.W
    local y = form.header(titleKey, defaults and function()
        for k, v in pairs(defaults) do
            st[k] = v
        end
        if onReset then
            onReset(st)
        end
    end or nil)

    -- agrupa os itens visíveis em cartões
    local cards, cur = {}, nil
    for _, it in ipairs(items) do
        if it.t == "section" or it.t == "line" then
            cur = { title = it.label, rows = {} }
            table.insert(cards, cur)
        elseif not it.show or it.show(st) then
            if not cur then
                cur = { rows = {} }
                table.insert(cards, cur)
            end
            table.insert(cur.rows, it)
        end
    end

    for _, card in ipairs(cards) do
        if #card.rows > 0 then
            local h = (card.title and HEAD or 6) + 6
            for _, r in ipairs(card.rows) do
                h = h + (r.h or ROW)
            end
            ui.drawRectFilled(vec2(x, y), vec2(x + w, y + h), CARD_BG, 14)
            local ry = y
            if card.title then
                kit.text(string.upper(L(card.title)), vec2(x + PAD, y + 4), 10, DIMMER, w - 2 * PAD, 28, ui.Alignment.Start)
                ry = y + HEAD
            else
                ry = y + 6
            end
            for i, r in ipairs(card.rows) do
                if i > 1 then
                    ui.drawLine(vec2(x + PAD, ry), vec2(x + w - PAD, ry), LINE, 1)
                end
                drawRow(pageId, r, st, x, ry, w)
                ry = ry + (r.h or ROW)
            end
            y = y + h + 12
        end
    end

    -- amplia a área rolável
    ui.setCursor(vec2(0, y + 24))
    ui.dummy(vec2(1, 1))
    return y
end

--- Cria um módulo de configurações: store persistente + função draw.
function form.module(pageId, titleKey, defaults, items)
    local mod = { store = ac.storage(defaults), defaults = defaults }
    function mod.draw()
        form.page(pageId, titleKey, mod.store, defaults, items)
    end
    return mod
end

return form
