--[[
    LMDH Hud - common/kit.lua
    Helpers de desenho compartilhados pelos widgets (inspirado em APEX-HUD common/kit.lua)
--]]
local kit = {}

kit.FONT_BOLD = "fonts/Inter-Bold.ttf"
kit.FONT_SEMI = "fonts/Inter-SemiBold.ttf"

-- Texto alinhado dentro de uma caixa
function kit.text(str, pos, size, color, boxW, boxH, hAlign, vAlign)
    size = math.max(8, math.floor(size + 0.5))
    ui.setCursor(vec2(math.floor(pos.x + 0.5), math.floor(pos.y + 0.5)))
    ui.dwriteTextAligned(str or "", size, hAlign or ui.Alignment.Center, vAlign or ui.Alignment.Center, vec2(math.floor(boxW + 0.5), math.floor(boxH + 0.5)), false, color)
end

-- Retângulo arredondado
function kit.rect(pos, size, color, rounding)
    ui.drawRectFilled(pos, pos + size, color, rounding or 0)
end

-- Pílula com texto (etiquetas estilo overlay moderno)
function kit.pill(pos, size, bg, text, fontSize, fg)
    ui.drawRectFilled(pos, pos + size, bg, size.y / 2)
    if text then
        kit.text(text, pos, fontSize, fg or rgbm(1, 1, 1, 1), size.x, size.y)
    end
end

-- Executa fn com a fonte indicada (push/pop sempre balanceado).
-- Se a fonte não puder ser carregada, ainda desenha com a fonte padrão do CSP
-- em vez de abortar o HUD inteiro.
function kit.withFont(font, fn)
    local pushed = pcall(ui.pushDWriteFont, font or kit.FONT_BOLD)
    local ok, err = pcall(fn)
    if pushed then
        pcall(ui.popDWriteFont)
    end
    if not ok then
        error(err, 0)
    end
end

-- Leitura segura de campo (alguns campos variam entre versões do CSP)
function kit.safe(obj, field, default)
    local ok, v = pcall(function()
        return obj[field]
    end)
    if ok and v ~= nil then
        return v
    end
    return default
end

-- Formata tempo (ms) como m:ss.mmm
function kit.lapTime(ms)
    if not ms or ms <= 0 then
        return "--:--.---"
    end
    local total = ms / 1000
    local m = math.floor(total / 60)
    return string.format("%d:%06.3f", m, total - m * 60)
end

-- Formata tempo como m:ss:fff (estilo original LMP GUI)
function kit.lapTimeFull(ms)
    if not ms or ms <= 0 then
        return "0:00:000"
    end
    local total = math.floor(ms / 1000)
    local rem = ms % 1000
    local m = math.floor(total / 60)
    local s = total % 60
    return string.format("%d:%02d:%03d", m, s, rem)
end

return kit
