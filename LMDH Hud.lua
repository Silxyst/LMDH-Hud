--[[
    LMDH Hud - Modern HUD for Assetto Corsa CSP
    Inspired by APEX-HUD structure by moraez
    Original Python LMP GUI by Damian Choptiany (MIT License)
--]]

THEME_MAX_ROUNDING = 999

do
    local function capRounding(name, roundingIndex)
        local original = ui[name]
        if type(original) ~= "function" then
            return
        end
        pcall(function()
            ui[name] = function(...)
                local n = select("#", ...)
                if n >= roundingIndex then
                    local args = { ... }
                    if type(args[roundingIndex]) == "number" then
                        args[roundingIndex] = math.min(args[roundingIndex], THEME_MAX_ROUNDING)
                    end
                    return original(table.unpack(args, 1, n))
                end
                return original(...)
            end
        end)
    end
    capRounding("drawRectFilled", 4)
    capRounding("drawRect", 4)
end

TIMER = 0
SIM = ac.getSim()
CAR = nil

do
    local ok, car = pcall(ac.getCar, SIM.focusedCar)
    if ok then CAR = car end
end

-- Carrega módulos
local settings = require("src.settings.main")
local hud = require("src.hud.main")

-- Isola erros por janela e evita entupir o log com a mesma mensagem
-- repetida a cada frame (o que acontecia antes). O estado é separado por
-- janela para que um erro do HUD não seja reimpresso quando o Settings
-- desenha com sucesso no mesmo frame.
local errors = {}

local function run(name, fn)
    local ok, err = pcall(fn)
    if ok then
        errors[name] = nil
        return
    end

    err = tostring(err)
    local now = os.time()
    local st = errors[name]

    if st == nil then
        errors[name] = { last = err, time = now, suppressed = 0 }
        ac.error(string.format("LMDH Hud (%s): %s", name, err))
        return
    end

    if err ~= st.last or (now - st.time) >= 10 then
        if st.suppressed > 0 then
            ac.error(string.format("LMDH Hud (%s): (%d erros iguais suprimidos)", name, st.suppressed))
        end
        ac.error(string.format("LMDH Hud (%s): %s", name, err))
        st.last = err
        st.time = now
        st.suppressed = 0
    else
        st.suppressed = st.suppressed + 1
    end
end

-- Funções globais chamadas pelo manifest
function HudMain()
    run("HUD", function()
        hud.windowMain(CAR)
    end)
end

function SettingsWindow()
    run("Settings", settings.windowMain)
end

function SettingsOpen()
    settings.open = true
end

function SettingsClose()
    settings.open = false
end

-- Atualização por frame
function script.update(dt)
    TIMER = TIMER + (dt or 0)
    SIM = ac.getSim()
    local ok, car = pcall(ac.getCar, SIM.focusedCar)
    CAR = ok and car or nil
    if hud and hud.update then
        hud.update(dt or 0, CAR)
    end
end
