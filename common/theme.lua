--[[
    LMDH Hud - common/theme.lua
    Paleta e presets de tema compartilhados entre o HUD e as configurações
    (inspirado em APEX-HUD src/settings/settings.lua).
--]]
local theme = {}

theme.accents = {
    { "Mint",   96,  214, 160 },
    { "Sky",    92,  170, 255 },
    { "Amber",  255, 165, 45  },
    { "Rose",   255, 110, 170 },
    { "Violet", 160, 130, 255 },
    { "Lime",   190, 230, 70  },
}

theme.panels = {
    { "Midnight", 14, 16, 22, 0.94 },
    { "AMOLED",   0,  0,  0,  0.94 },
    { "Graphite", 32, 32, 36, 0.92 },
    { "Slate",    84, 84, 86, 0.90 },
    { "Wine",     52, 26, 34, 0.92 },
    { "Forest",   24, 42, 34, 0.92 },
    { "Glass",    70, 70, 76, 0.55 },
}

local function clamp(v, mn, mx)
    if v < mn then return mn end
    if v > mx then return mx end
    return v
end

function theme.getAccent(data)
    local idx = data and tonumber(data.themeAccent) or 1
    local a = theme.accents[idx] or theme.accents[1]
    return rgbm.from0255(a[2], a[3], a[4], 1)
end

function theme.getPanelColor(data)
    local idx = data and tonumber(data.themePanel) or 1
    local p = theme.panels[idx] or theme.panels[1]
    local op = data and tonumber(data.panelOpacity)
    local alpha = op and clamp(op / 100.0, 0.25, 1.0) or p[5]
    return rgbm.from0255(p[2], p[3], p[4], alpha)
end

return theme
