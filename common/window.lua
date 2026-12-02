--[[
    LMDH Hud - common/window.lua
    Gerenciamento das janelas (tamanho, fixar, hit-test) - inspirado em APEX-HUD common/window.lua
--]]
local window = {}

window.store = ac.storage({ pinAllApps = false })

local TITLES = {
    "LMDH Hud Settings",
    "LMDH Hud",
}
window.titles = TITLES

-- IDs definidos no manifest.ini (usados como fallback caso a busca por
-- título não encontre a janela em uma versão diferente do CSP).
local IDS = {
    ["LMDH Hud Settings"] = "settings",
    ["LMDH Hud"] = "hud",
}

local SETTINGS_TITLE = "LMDH Hud Settings"

local pinned = {}
for _, t in ipairs(TITLES) do
    pinned[t] = false
end
local pinStorage = ac.storage(pinned)

-- Localiza as janelas registradas pelo CSP e guarda os acessos por título.
function window.init()
    local ok, list = pcall(ac.getAppWindows)
    if not ok or type(list) ~= "table" then
        return
    end

    for i = 1, #list do
        local info = list[i]
        if info and info.name then
            for _, title in ipairs(TITLES) do
                if info.title == title then
                    local handle = ac.accessAppWindow(info.name)
                    if handle then
                        if title ~= SETTINGS_TITLE then
                            pcall(function() handle:setPinned(pinStorage[title]) end)
                        end
                        window[title] = handle
                    end
                end
            end
        end
    end

    -- Fallback: alguns builds do CSP expõem a janela apenas pelo ID.
    for _, title in ipairs(TITLES) do
        if not window[title] then
            local handle = ac.accessAppWindow(IDS[title])
            if handle then
                if title ~= SETTINGS_TITLE then
                    pcall(function() handle:setPinned(pinStorage[title]) end)
                end
                window[title] = handle
            end
        end
    end
end

function window.getWindow(title)
    if not window[title] then
        window.init()
    end
    return window[title]
end

-- Redimensiona a janela respeitando a escala da interface do jogo.
function window.resize(size, title)
    local handle = window.getWindow(title)
    if handle then
        pcall(function()
            handle:resize(size * ac.getUI().uiScale)
        end)
    end
end

-- true se o ponto está dentro do retângulo [x1,x2] x [y1,y2].
function window.isMouseInWindow(p, x1, x2, y1, y2)
    return p.x >= x1 and p.x <= x2 and p.y >= y1 and p.y <= y2
end

-- Alterna o estado de fixar de uma janela e retorna o novo estado.
function window.pinWindow(title)
    local handle = window.getWindow(title)
    if not handle then
        return nil
    end
    local now = not handle:pinned()
    pinStorage[title] = now
    handle:setPinned(now)
    window.store.pinAllApps = false
    return now
end

-- Fixa ou solta todos os widgets (menos as configurações).
function window.pinAllApps(state)
    window.store.pinAllApps = state
    for _, title in ipairs(TITLES) do
        if title ~= SETTINGS_TITLE then
            local handle = window.getWindow(title)
            if handle then
                pcall(function()
                    handle:setPinned(state)
                end)
            end
        end
    end
end

window.init()

return window
