--[[
    LMDH Hud - src/ui/pinButton.lua
    Botão flutuante de fixar posição do HUD (aparece ao passar o mouse)
    e clique direito em qualquer ponto para alternar fixar/soltar.
    Inspirado em APEX-HUD src/ui/buttons/pinCheckBox.lua
--]]
local window = require("common.window")

local pinButton = {}

function pinButton.draw(scale, title, size, accent)
    local mouse = ui.mouseLocalPos()
    if not window.isMouseInWindow(mouse, 0, size.x, 0, size.y) then
        return
    end

    if ui.mouseClicked(ui.MouseButton.Right) then
        window.pinWindow(title)
    end

    local win = window.getWindow(title)
    local isPinned = false
    if win then
        local ok, p = pcall(function() return win:pinned() end)
        if ok and p then isPinned = true end
    end

    local r = 8 * scale
    local c = vec2(size.x - r - 4 * scale, r + 4 * scale)
    local over = window.isMouseInWindow(mouse, c.x - r, c.x + r, c.y - r, c.y + r)

    ui.drawCircleFilled(c, r, rgbm(0, 0, 0, over and 0.78 or 0.52), 20)
    if isPinned then
        ui.drawCircleFilled(c, r * 0.45, accent or rgbm.from0255(96, 214, 160, 1), 16)
    else
        ui.drawCircle(c, r * 0.5, rgbm(1, 1, 1, 0.8), 16, 1.2 * scale)
    end

    if over then
        ui.setMouseCursor(ui.MouseCursor.Hand)
        local label = isPinned and "Pinned" or "Not pinned"
        local w = ui.measureDWriteText(label, 10 * scale).x + 14 * scale
        local p1 = vec2(c.x - r - w - 4 * scale, c.y - r)
        ui.drawRectFilled(p1, p1 + vec2(w, r * 2), rgbm(0, 0, 0, 0.78), r)
        ui.setCursor(p1)
        ui.dwriteTextAligned(label, 10 * scale, ui.Alignment.Center, ui.Alignment.Center, vec2(w, r * 2), false, rgbm(1, 1, 1, 1))
        if ui.mouseClicked(ui.MouseButton.Left) then
            window.pinWindow(title)
        end
    end
end

return pinButton
