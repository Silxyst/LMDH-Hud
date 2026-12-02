--[[
    LMDH Hud - src/settings/main.lua
    Janela de configurações separada do HUD (estilo APEX-HUD).
    Usa o mesmo storage do HUD, então qualquer ajuste vale na hora.
--]]
local form = require("common.form")
local window = require("common.window")
local kit = require("common.kit")
local store = require("common.store")
local theme = require("common.theme")

local settings = {}

local COLOR_WHITE = rgbm(1, 1, 1, 1)
local COLOR_DIM = rgbm(1, 1, 1, 0.62)

settings.store = store.data
settings.defaults = store.defaults
settings.open = false

local generalItems = {
    { t = "section", label = "DISPLAY" },
    {
        t = "slider",
        key = "scale",
        label = "HUD Scale",
        min = 50,
        max = 250,
        step = 5,
        fmt = "%.0f%%",
        w = 190,
    },
    {
        t = "slider",
        key = "panelOpacity",
        label = "Panel Opacity",
        min = 25,
        max = 100,
        step = 1,
        fmt = "%.0f%%",
        w = 190,
    },
    {
        t = "slider",
        key = "minRPMRel",
        label = "RPM Bar Start",
        min = 10,
        max = 90,
        step = 1,
        fmt = "%.0f%%",
        w = 190,
    },
    {
        t = "toggle",
        key = "minimalMode",
        label = "Minimal Mode (Quali)",
    },
    {
        t = "toggle",
        key = "animations",
        label = "Smooth Animations",
    },
    { t = "section", label = "UNITS & WINDOW" },
    {
        t = "select",
        key = "speedInMPH",
        label = "Speed Units",
        raw = true,
        options = { "KM/H", "MPH" },
        get = function(st) return st.speedInMPH and 2 or 1 end,
        set = function(st, idx) st.speedInMPH = (idx == 2) end,
    },
    {
        t = "toggle",
        key = "pinHud",
        label = "Pin HUD Position",
        get = function()
            local w = window.getWindow("LMDH Hud")
            if not w then return false end
            local ok, p = pcall(function() return w:pinned() end)
            return ok and p == true
        end,
        set = function()
            window.pinWindow("LMDH Hud")
        end,
    },
}

local themeItems = {
    { t = "section", label = "APPEARANCE" },
    {
        t = "custom",
        h = 224,
        draw = function(x, y, w, st)
            local pad = form.PAD
            local accent = theme.getAccent(st)
            kit.text("ACCENT COLOR", vec2(x + pad, y + 8), 11, COLOR_DIM, 220, 20, ui.Alignment.Start)
            for i, a in ipairs(theme.accents) do
                local cx, cy = x + pad + 16 + (i - 1) * 40, y + 46
                local c = rgbm.from0255(a[2], a[3], a[4], 1)
                local over = window.isMouseInWindow(ui.mouseLocalPos(), cx - 16, cx + 16, cy - 16, cy + 16)
                ui.drawCircleFilled(vec2(cx, cy), 12, c, 24)
                if st.themeAccent == i then
                    ui.drawCircle(vec2(cx, cy), 16, COLOR_WHITE, 28, 2)
                elseif over then
                    ui.drawCircle(vec2(cx, cy), 16, rgbm(1, 1, 1, 0.4), 28, 1.5)
                end
                kit.text(a[1], vec2(cx - 20, cy + 17), 9, st.themeAccent == i and COLOR_WHITE or COLOR_DIM, 40, 14)
                if over then
                    ui.setMouseCursor(ui.MouseCursor.Hand)
                    if ui.mouseClicked(ui.MouseButton.Left) then
                        st.themeAccent = i
                    end
                end
            end

            kit.text("PANEL STYLE", vec2(x + pad, y + 92), 11, COLOR_DIM, 220, 20, ui.Alignment.Start)
            for i, p in ipairs(theme.panels) do
                local px = x + pad + (i - 1) * 70
                local py = y + 120
                local over = window.isMouseInWindow(ui.mouseLocalPos(), px, px + 62, py, py + 54)
                ui.drawRectFilled(vec2(px, py), vec2(px + 62, py + 30), rgbm.from0255(p[2], p[3], p[4], math.max(p[5], 0.7)), 9)
                ui.drawRect(vec2(px, py), vec2(px + 62, py + 30), rgbm(1, 1, 1, 0.14), 9, ui.CornerFlags.All, 1)
                ui.drawRectFilled(vec2(px + 8, py + 10), vec2(px + 32, py + 14), accent, 2)
                if st.themePanel == i then
                    ui.drawRect(vec2(px, py), vec2(px + 62, py + 30), COLOR_WHITE, 9, ui.CornerFlags.All, 2)
                elseif over then
                    ui.drawRect(vec2(px, py), vec2(px + 62, py + 30), rgbm(1, 1, 1, 0.4), 9, ui.CornerFlags.All, 1.5)
                end
                kit.text(p[1], vec2(px - 4, py + 33), 9.5, st.themePanel == i and COLOR_WHITE or COLOR_DIM, 70, 18)
                if over then
                    ui.setMouseCursor(ui.MouseCursor.Hand)
                    if ui.mouseClicked(ui.MouseButton.Left) then
                        st.themePanel = i
                        st.panelOpacity = math.floor(p[5] * 100 + 0.5)
                    end
                end
            end
        end,
    },
    {
        t = "slider",
        key = "panelOpacity",
        label = "Panel Opacity",
        min = 25,
        max = 100,
        step = 1,
        fmt = "%.0f%%",
        w = 190,
    },
    { t = "section", label = "INTRO ANIMATION" },
    {
        t = "select",
        key = "introStyle",
        label = "Intro Style",
        raw = true,
        options = { "Netflix", "PlayStation", "Universal" },
    },
    {
        t = "slider",
        key = "introDuration",
        label = "Intro Duration",
        min = 0.8,
        max = 2.5,
        step = 0.1,
        fmt = "%.1fs",
        w = 190,
    },
    {
        t = "toggle",
        key = "introUseAccent",
        label = "Use Theme Accent Color",
    },
    {
        t = "button",
        key = "previewIntro",
        label = "Preview Intro",
        primary = true,
        action = function()
            local hud = require("src.hud.main")
            if hud and hud.triggerIntro then
                hud.triggerIntro()
            end
        end,
    },
}

local elementItems = {
    { t = "section", label = "SHIFT & ALERTS" },
    { t = "toggle", key = "showRpmBar",   label = "RPM Bar" },
    { t = "toggle", key = "shiftFlash",   label = "Shift Flash (Redline)" },
    { t = "toggle", key = "showDRS",      label = "DRS Bar" },
    { t = "toggle", key = "showFlags",    label = "Race Flags" },
    { t = "section", label = "TELEMETRY CELLS" },
    { t = "toggle", key = "showPosition",      label = "Position / Lap" },
    { t = "toggle", key = "showBestLap",       label = "Best Lap" },
    { t = "toggle", key = "showERS",           label = "ERS / KERS & Deploy" },
    { t = "toggle", key = "showFuelPerLap",    label = "Fuel / Lap" },
    { t = "toggle", key = "showEstimatedLaps", label = "Estimated Laps" },
    { t = "section", label = "BOTTOM INDICATORS" },
    { t = "toggle", key = "indicatorsON", label = "Wheel Slip / Lock" },
    { t = "toggle", key = "showPedals",   label = "Pedals (Throttle / Brake)" },
}

local selected = "GENERAL"
local SIDEBAR = 184

local NAV = {
    {
        group = "LMDH HUD",
        items = {
            { "GENERAL",  generalItems },
            { "THEME",    themeItems },
            { "ELEMENTS", elementItems },
        },
    },
}

local function drawSidebar(H, scroll, accent)
    ui.drawRectFilled(vec2(8, 8 + scroll), vec2(SIDEBAR - 4, H - 8 + scroll), rgbm(1, 1, 1, 0.035), 14)
    ui.drawRectFilled(vec2(20, 20 + scroll), vec2(50, 50 + scroll), accent, 9)
    kit.text("L", vec2(20, 20 + scroll), 17, rgbm(0.06, 0.08, 0.07, 1), 30, 30)
    kit.text("LMDH Hud", vec2(58, 19 + scroll), 14, COLOR_WHITE, 110, 18, ui.Alignment.Start)
    kit.text("Settings", vec2(58, 34 + scroll), 11, COLOR_DIM, 110, 16, ui.Alignment.Start)

    local y = 66
    for _, g in ipairs(NAV) do
        y = y + 6
        kit.text(string.upper(g.group), vec2(20, y + scroll), 9, rgbm(1, 1, 1, 0.38), 150, 16, ui.Alignment.Start)
        y = y + 17
        for _, it in ipairs(g.items) do
            local key = it[1]
            local on = key == selected
            local over = window.isMouseInWindow(ui.mouseLocalPos(), 14, SIDEBAR - 10, y + scroll, y + 26 + scroll)
            if on then
                ui.drawRectFilled(vec2(14, y + scroll), vec2(SIDEBAR - 10, y + 26 + scroll), rgbm(accent.r, accent.g, accent.b, 0.16), 8)
                ui.drawRectFilled(vec2(14, y + 6 + scroll), vec2(17, y + 20 + scroll), accent, 1.5)
            elseif over then
                ui.drawRectFilled(vec2(14, y + scroll), vec2(SIDEBAR - 10, y + 26 + scroll), rgbm(1, 1, 1, 0.06), 8)
            end
            kit.text(key, vec2(26, y + scroll), 12, on and COLOR_WHITE or rgbm(1, 1, 1, over and 0.95 or 0.65), SIDEBAR - 46, 26, ui.Alignment.Start)
            if over then
                ui.setMouseCursor(ui.MouseCursor.Hand)
                if ui.mouseClicked(ui.MouseButton.Left) then
                    selected = key
                end
            end
            y = y + 26
        end
    end
    kit.text("v1.1.0", vec2(20, H - 34 + scroll), 10, rgbm(1, 1, 1, 0.3), 100, 18, ui.Alignment.Start)
end

local function closeSettingsWindow()
    local win = window.getWindow("LMDH Hud Settings")
    if win then
        local ok = pcall(function() win:setVisible(false) end)
        if ok then return end
    end
    pcall(function() ac.accessAppWindow("settings"):setVisible(false) end)
end

local function currentItems()
    for _, g in ipairs(NAV) do
        for _, it in ipairs(g.items) do
            if it[1] == selected then
                return it[2]
            end
        end
    end
    return generalItems
end

function settings.windowMain()
    local size = ui.windowSize()
    local W, H = size.x, size.y
    local scroll = ui.getScrollY()
    local accent = theme.getAccent(store.data)
    form.setAccent(accent)

    kit.withFont(kit.FONT_SEMI, function()
        ui.drawRectFilled(vec2(0, 0), vec2(W, H) + vec2(0, scroll), rgbm.from0255(20, 20, 23, 0.97), 18)
        ui.drawRect(vec2(0.5, 0.5), vec2(W - 1, H - 1) + vec2(0, scroll), rgbm(1, 1, 1, 0.08), 18, ui.CornerFlags.All, 1)

        form.X = SIDEBAR + 16
        form.W = math.max(320, W - SIDEBAR - 16 - 20)

        form.page(string.lower(selected), selected, store.data, store.defaults, currentItems())

        drawSidebar(H, scroll, accent)

        -- Botão de fechar
        do
            local cx, cy = W - 26, 22 + scroll
            local over = window.isMouseInWindow(ui.mouseLocalPos(), cx - 14, cx + 14, cy - 14, cy + 14)
            ui.drawCircleFilled(vec2(cx, cy), 12, rgbm(1, 1, 1, over and 0.18 or 0.08), 20)
            local d = 4
            ui.drawLine(vec2(cx - d, cy - d), vec2(cx + d, cy + d), COLOR_WHITE, 1.6)
            ui.drawLine(vec2(cx - d, cy + d), vec2(cx + d, cy - d), COLOR_WHITE, 1.6)
            if over then
                ui.setMouseCursor(ui.MouseCursor.Hand)
                if ui.mouseClicked(ui.MouseButton.Left) then
                    closeSettingsWindow()
                end
            end
        end

        -- Alça de redimensionar (clique restaura o tamanho padrão)
        local posResize = vec2(W - 36, H - 36) + vec2(0, scroll)
        if window.isMouseInWindow(ui.mouseLocalPos(), posResize.x - 5, posResize.x + 25, posResize.y - 5, posResize.y + 25) then
            ui.setMouseCursor(ui.MouseCursor.Hand)
            if ui.mouseClicked(ui.MouseButton.Left) then
                window.resize(vec2(760, 720), "LMDH Hud Settings")
            end
        end
        local grip = rgbm(1, 1, 1, 0.4)
        ui.drawLine(posResize + vec2(10), posResize + vec2(20), grip, 2)
        ui.drawLine(posResize + vec2(20), posResize + vec2(20, 10), grip, 2)
        ui.drawLine(posResize + vec2(0, 20), posResize + vec2(10, 20), grip, 2)
        ui.drawLine(posResize + vec2(0, 10), posResize + vec2(0, 20), grip, 2)
    end)
end

return settings
