--[[
    LMDH Hud - common/store.lua
    Armazenamento ÚNICO compartilhado entre o HUD e a janela de configurações.
    Como require() mantém o mesmo módulo em cache, os dois lados enxergam
    exatamente a mesma tabela e as mudanças aparecem em tempo real.
--]]
local store = {}

store.defaults = {
    scale = 100,
    panelOpacity = 94,
    themeAccent = 1,
    themePanel = 1,
    minimalMode = false,
    animations = true,
    introStyle = 1,
    introDuration = 1.6,
    introUseAccent = false,
    indicatorsON = true,
    speedInMPH = false,
    minRPMRel = 20,
    shiftFlash = true,
    showPosition = true,
    showBestLap = true,
    showFuelPerLap = true,
    showEstimatedLaps = true,
    showERS = true,
    showDRS = true,
    showFlags = true,
    showRpmBar = true,
    showPedals = true,
}

store.data = ac.storage(store.defaults)

return store
