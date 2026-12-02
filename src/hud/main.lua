--[[
    LMDH Hud - src/hud/main.lua
    HUD compacto estilo display LMDh / Bosch DDU (408px wide, altura dinâmica).
    Sem caixas pesadas: painel único com divisórias sutis de 1px e auto-hide.
--]]
local kit = require("common.kit")
local window = require("common.window")
local store = require("common.store")
local theme = require("common.theme")
local pinButton = require("src.ui.pinButton")

local hud = {}

local MINT = rgbm.from0255(96, 214, 160, 1)
local AMBER = rgbm.from0255(255, 196, 0, 1)
local RED = rgbm.from0255(246, 112, 112, 1)
local BLUE = rgbm.from0255(92, 170, 255, 1)
local CYAN = rgbm.from0255(64, 218, 242, 1)
local WHITE = rgbm(1, 1, 1, 1)
local DIM = rgbm(1, 1, 1, 0.50)
local TRACK = rgbm(1, 1, 1, 0.11)
local DIVIDER = rgbm(1, 1, 1, 0.08)
local BORDER = rgbm(1, 1, 1, 0.10)

local COLOR_LAPTIME = rgbm.from0255(90, 242, 115, 1)
local COLOR_DELTA_FASTER = rgbm.from0255(78, 242, 115, 1)
local COLOR_DELTA_SLOWER = rgbm.from0255(255, 82, 82, 1)
local COLOR_DELTA_NEUTRAL = rgbm.from0255(210, 220, 235, 1)
local COLOR_SPEED = rgbm.from0255(238, 242, 247, 1)
local COLOR_GEAR = rgbm.from0255(255, 216, 48, 1)
local COLOR_FUEL = rgbm.from0255(255, 216, 48, 1)
local COLOR_ASSISTS = rgbm.from0255(180, 200, 225, 1)
local COLOR_ERS = rgbm.from0255(64, 218, 242, 1)
local COLOR_POS = rgbm.from0255(212, 224, 238, 1)
local COLOR_BEST = rgbm.from0255(168, 184, 204, 1)

local BASE_W = 408.0
local PAD = 12.0

local cfg = {
    scale = 1.0,
    minimalMode = false,
    animations = true,
    introStyle = 1,
    introDuration = 1.6,
    introUseAccent = false,
    indicatorsON = true,
    speedInMPH = false,
    minRPMRel = 0.2,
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

-- Estado
local currentCar = nil
local blinkTimer = 0.0

local lastLap = nil
local fuelAtLapStart = 0.0
local wasInPit = false
local totalFuelBurnt = 0.0
local lapsNotInPitCount = 0
local fuelPerLapEstimate = 0.0

-- Estado de animações (suavização 60fps + micro-feedback de eventos)
local anim = {
    dt = 0.016,
    rpmNorm = 0.0,
    gas = 0.0,
    brake = 0.0,
    delta = 0.0,
    deploy = 0.0,
    curH = nil,
    gearFlash = 0.0,
    lastGear = nil,
    bestFlash = 0.0,
    lastBest = 0,
    introTimer = 1.6,
    introTotal = 1.6,
    wasInMenu = nil,
}

function hud.triggerIntro()
    local d = store.data and tonumber(store.data.introDuration) or 1.6
    if d < 0.8 then d = 0.8 elseif d > 2.5 then d = 2.5 end
    anim.introTotal = d
    anim.introTimer = d
end

------------------------------------------------------------------
-- Helpers
------------------------------------------------------------------
local function clamp(v, mn, mx)
    if v < mn then return mn end
    if v > mx then return mx end
    return v
end

local function smooth(cur, target, speed, dt)
    if not cfg.animations then return target end
    local alpha = 1.0 - math.exp(-speed * math.max(0, dt or 0.016))
    return cur + (target - cur) * alpha
end

local function num(v, default)
    if v == nil then return default end
    local ok, n = pcall(tonumber, v)
    if ok and n ~= nil then return n end
    return default
end

local function int(v, default)
    return math.floor(num(v, default) + 0.5)
end

local function field(obj, name, default)
    if obj == nil then return default end
    local ok, v = pcall(function() return obj[name] end)
    if ok and v ~= nil then return v end
    return default
end

local function readSettings()
    local d = store.data
    cfg.scale = clamp(num(d.scale, 100) / 100.0, 0.5, 2.5)
    cfg.minimalMode = d.minimalMode == true
    cfg.animations = d.animations ~= false
    cfg.introStyle = int(d.introStyle, 1)
    cfg.introDuration = clamp(num(d.introDuration, 1.6), 0.8, 2.5)
    cfg.introUseAccent = d.introUseAccent == true
    cfg.indicatorsON = d.indicatorsON ~= false
    cfg.speedInMPH = d.speedInMPH == true
    cfg.minRPMRel = clamp(num(d.minRPMRel, 20) / 100.0, 0.05, 0.95)
    cfg.shiftFlash = d.shiftFlash ~= false
    cfg.showPosition = d.showPosition ~= false
    cfg.showBestLap = d.showBestLap ~= false
    cfg.showFuelPerLap = d.showFuelPerLap ~= false
    cfg.showEstimatedLaps = d.showEstimatedLaps ~= false
    cfg.showERS = d.showERS ~= false
    cfg.showDRS = d.showDRS ~= false
    cfg.showFlags = d.showFlags ~= false
    cfg.showRpmBar = d.showRpmBar ~= false
    cfg.showPedals = d.showPedals ~= false
end

local function formatTime(ms)
    ms = math.max(0, int(ms, 0))
    local total = math.floor(ms / 1000)
    local rem = ms % 1000
    local m = math.floor(total / 60)
    local s = total % 60
    return string.format("%d:%02d:%03d", m, s, rem)
end

local function formatGear(g)
    g = int(g, 0)
    if g < 0 then return "R" end
    if g == 0 then return "N" end
    return tostring(g)
end

local function formatAssist(v)
    v = int(v, 0)
    if v <= 0 then return "OFF" end
    return tostring(v)
end

local function getFuelPerLap(car)
    local fromGame = num(field(car, "fuelPerLap", 0), 0)
    if fromGame > 0 then return fromGame end
    return fuelPerLapEstimate
end

local function getEstimatedLaps(car, flp)
    if flp <= 0 then return 0 end
    local lap = int(field(car, "lapCount", 0), 0)
    if lap <= 0 then return 0 end
    local fuel = math.max(0, num(field(car, "fuel", 0), 0))
    return fuel / flp
end

local function getFuelMargin(car, sim, flp)
    if flp <= 0 then return nil end
    local fuel = math.max(0, num(field(car, "fuel", 0), 0))
    local isTimed = field(sim, "isTimedRace", false) == true
    local lapsRemaining = nil

    if isTimed then
        local timeLeft = num(field(sim, "sessionTimeLeft", 0), 0)
        local refLap = num(field(car, "bestLapTimeMs", 0), 0)
        if refLap <= 0 then
            refLap = num(field(car, "previousLapTimeMs", 0), 0)
        end
        if timeLeft > 0 and refLap > 0 then
            lapsRemaining = timeLeft / refLap
        end
    else
        local sessIdx = int(field(sim, "currentSessionIndex", 0), 0)
        local sess = nil
        local ok, s = pcall(function() return sim.sessions[sessIdx] end)
        if ok then sess = s end
        local totalLaps = int(field(sess, "laps", 0), 0)
        if totalLaps > 0 then
            local lap = int(field(car, "lapCount", 0), 0)
            local progress = clamp(num(field(car, "splinePosition", 0), 0), 0, 1)
            lapsRemaining = math.max(0, totalLaps - lap - progress)
        end
    end

    if lapsRemaining == nil then return nil end
    return fuel - (lapsRemaining * flp)
end

local function getDeployPercent(car)
    local maxKJ = num(field(car, "kersMaxKJ", 0), 0)
    local currentKJ = num(field(car, "kersCurrentKJ", 0), 0)
    local pct
    if maxKJ > 0 then
        pct = currentKJ / maxKJ * 100.0
    else
        pct = num(field(car, "kersCharge", 0), 0) * 100.0
    end
    return clamp(pct, 0, 100)
end

local function hasERS(car)
    if field(car, "kersPresent", false) == true then return true end
    return num(field(car, "kersCharge", 0), 0) > 0
        or num(field(car, "kersMaxKJ", 0), 0) > 0
end

------------------------------------------------------------------
-- Desenho por faixa
------------------------------------------------------------------
local function isShiftAlert(car)
    if not cfg.shiftFlash then return false end
    local rpm = num(field(car, "rpm", 0), 0)
    local maxRPM = num(field(car, "rpmLimiter", 0), 0)
    if maxRPM <= 0 then
        maxRPM = num(field(car, "maxRpm", 0), 0)
    end
    if maxRPM > 0 and rpm > 0 then
        return (rpm / maxRPM) >= 0.94
    end
    return cfg.animations and anim.rpmNorm >= 0.92
end

local function drawRpmBar(s, car, y, shiftNow, shiftPhase)
    local norm = cfg.animations and anim.rpmNorm or 0.0
    if not cfg.animations then
        local rpm = num(field(car, "rpm", 0), 0)
        local maxRPM = num(field(car, "rpmLimiter", 0), 0)
        if maxRPM <= 0 then
            maxRPM = num(field(car, "maxRpm", 0), 0)
        end
        if maxRPM > 0 and rpm > 0 then
            local denom = math.max(0.01, 1.0 - cfg.minRPMRel)
            norm = clamp((rpm / maxRPM - cfg.minRPMRel) / denom, 0, 1)
        end
    end

    local exactLights = norm * 12.0
    local lights = math.floor(exactLights + 0.5)
    local totalW = BASE_W - PAD * 2
    local gap = 3.0
    local segW = (totalW - gap * 11) / 12
    local barH = shiftNow and 8.0 or 6.0

    for i = 1, 12 do
        local col = TRACK
        if shiftNow then
            col = shiftPhase and CYAN or WHITE
        elseif i <= lights then
            if i <= 6 then col = MINT
            elseif i <= 9 then col = AMBER
            else col = RED end
        elseif cfg.animations and exactLights > (i - 1) and exactLights < i then
            local frac = clamp(exactLights - (i - 1), 0, 1)
            local base = (i <= 6) and MINT or ((i <= 9) and AMBER or RED)
            col = rgbm(base.r, base.g, base.b, 0.25 + 0.75 * frac)
        end
        local x = PAD + (i - 1) * (segW + gap)
        ui.drawRectFilled(vec2(x * s, y * s), vec2((x + segW) * s, (y + barH) * s), col, 2.5 * s)
    end
end

local function drawFlags(s, sim, curH)
    if not cfg.showFlags then return end

    local f = int(field(sim, "raceFlagType", 0), 0)
    if f == 0 then return end

    local FLAG = ac.FlagType or {}
    local blinkOn = (blinkTimer % 1.0) < 0.5

    local left1, left2 = 2.0, 5.0
    local right1, right2 = BASE_W - 5.0, BASE_W - 2.0
    local top, bottom = 10.0, curH - 10.0

    local function stripsAt(l1, l2, r1, r2, color)
        ui.drawRectFilled(vec2(l1 * s, top * s), vec2(l2 * s, bottom * s), color, 1.5 * s)
        ui.drawRectFilled(vec2(r1 * s, top * s), vec2(r2 * s, bottom * s), color, 1.5 * s)
    end

    local function strips(color)
        stripsAt(left1, left2, right1, right2, color)
    end

    if f == FLAG.Caution or f == 2 then
        if blinkOn then strips(AMBER) end
    elseif f == FLAG.FasterCar or f == 12 then
        if blinkOn then strips(BLUE) end
    elseif f == FLAG.OneLapLeft or f == 14 then
        if blinkOn then strips(WHITE) end
    elseif f == FLAG.Stop or f == 5 then
        stripsAt(left1, left1 + 4, right2 - 4, right2, WHITE)
        stripsAt(left1 + 1, left1 + 3, right2 - 3, right2 - 1, rgbm(0, 0, 0, 1))
    elseif f == FLAG.ReturnToPits or f == 8 then
        strips(blinkOn and rgbm(0, 0, 0, 0.95) or WHITE)
    elseif f == FLAG.Finished or f == 13 then
        local y = top
        local i = 0
        while y < bottom do
            local col = (i % 2 == 0) and WHITE or rgbm(0, 0, 0, 0.95)
            ui.drawRectFilled(vec2(left1 * s, y * s), vec2(left2 * s, math.min(y + 12, bottom) * s), col, 0)
            ui.drawRectFilled(vec2(right1 * s, y * s), vec2(right2 * s, math.min(y + 12, bottom) * s), col, 0)
            y = y + 12
            i = i + 1
        end
    elseif f == FLAG.Start or f == 1 then
        if blinkOn then strips(MINT) end
    end
end

local function drawTyresEdge(s, car, y)
    if not cfg.indicatorsON then return end

    local totalW = BASE_W - PAD * 2
    local gap = 6.0
    local w = (totalW - gap * 3) / 4
    local segGap = 2.0
    local segW = (w - segGap * 2) / 3

    for i = 1, 4 do
        local x = PAD + (i - 1) * (w + gap)
        local wheel = nil
        local ok, v = pcall(function() return car.wheels[i - 1] end)
        if ok then wheel = v end

        local slip = math.abs(num(field(wheel, "speedDifference", 0), 0)) * 3.6
        if slip >= 20.0 then
            ui.drawRectFilled(vec2(x * s, y * s), vec2((x + w) * s, (y + 3) * s), RED, 1.5 * s)
        elseif slip >= 1.0 then
            local lights = slip >= 3.0 and 3 or (slip >= 2.0 and 2 or 1)
            local right = (i == 2 or i == 4)
            for n = 1, 3 do
                local slot = right and (4 - n) or n
                local sx = x + (slot - 1) * (segW + segGap)
                local col = n <= lights and BLUE or TRACK
                ui.drawRectFilled(vec2(sx * s, y * s), vec2((sx + segW) * s, (y + 3) * s), col, 1.5 * s)
            end
        else
            ui.drawRectFilled(vec2(x * s, y * s), vec2((x + w) * s, (y + 3) * s), rgbm(1, 1, 1, 0.05), 1.5 * s)
        end
    end
end

local function drawPedalsEdge(s, car, y, accent)
    if not cfg.showPedals then return end

    local gas = cfg.animations and anim.gas or clamp(num(field(car, "gas", 0), 0), 0, 1)
    local brake = cfg.animations and anim.brake or clamp(num(field(car, "brake", 0), 0), 0, 1)
    local totalW = BASE_W - PAD * 2
    local gap = 8.0
    local halfW = (totalW - gap) / 2

    -- Brake (esquerda, cresce para o centro)
    local bx = PAD
    ui.drawRectFilled(vec2(bx * s, y * s), vec2((bx + halfW) * s, (y + 3) * s), TRACK, 1.5 * s)
    if brake > 0.005 then
        local bw = halfW * brake
        ui.drawRectFilled(vec2((bx + halfW - bw) * s, y * s), vec2((bx + halfW) * s, (y + 3) * s), RED, 1.5 * s)
    end

    -- Throttle (direita, cresce do centro para a direita)
    local gx = PAD + halfW + gap
    ui.drawRectFilled(vec2(gx * s, y * s), vec2((gx + halfW) * s, (y + 3) * s), TRACK, 1.5 * s)
    if gas > 0.005 then
        ui.drawRectFilled(vec2(gx * s, y * s), vec2((gx + halfW * gas) * s, (y + 3) * s), accent, 1.5 * s)
    end
end

local NETFLIX_RED = rgbm.from0255(229, 9, 20, 1)
local NETFLIX_DARK = rgbm.from0255(138, 6, 12, 1)

local SPECTRUM_COLS = {
    rgbm.from0255(229, 9, 20, 1),
    rgbm.from0255(255, 110, 40, 1),
    rgbm.from0255(255, 205, 50, 1),
    rgbm.from0255(96, 214, 160, 1),
    rgbm.from0255(64, 218, 242, 1),
    rgbm.from0255(160, 130, 255, 1),
}

local function drawIntroNetflix(s, curH, t, master, accent)
    local cx, cy = BASE_W * 0.5, curH * 0.5
    local fadeOut = t > 0.78 and clamp((1.0 - t) / 0.22, 0, 1) or 1.0
    local primary = cfg.introUseAccent and accent or NETFLIX_RED
    local secondary = cfg.introUseAccent and rgbm(accent.r * 0.55, accent.g * 0.55, accent.b * 0.55, 1) or NETFLIX_DARK

    if t < 0.52 then
        local build = clamp(t / 0.34, 0, 1)
        local ease = 1.0 - (1.0 - build) ^ 3
        local zoom = t > 0.32 and (1.0 + clamp((t - 0.32) / 0.20, 0, 1) * 1.1) or 1.0
        local lAlpha = master * (t > 0.40 and clamp((0.52 - t) / 0.12, 0, 1) or 1.0)

        local rw = 16.0 * zoom
        local rh = 68.0 * zoom * ease
        local bw = 44.0 * zoom * ease
        local lx = cx - 22.0 * zoom
        local ty = cy - (34.0 * zoom)

        ui.drawRectFilled(vec2((lx + 4 * zoom) * s, ty * s), vec2((lx + 4 * zoom + rw) * s, (ty + rh) * s),
            rgbm(secondary.r, secondary.g, secondary.b, lAlpha * 0.9), 2 * s)
        ui.drawRectFilled(vec2(lx * s, (ty + (34 * zoom * (1 - ease))) * s), vec2((lx + rw) * s, (ty + 34 * zoom * (1 - ease) + rh) * s),
            rgbm(primary.r, primary.g, primary.b, lAlpha), 2 * s)
        ui.drawRectFilled(vec2(lx * s, (ty + 68 * zoom - rw * 0.85) * s), vec2((lx + bw) * s, (ty + 68 * zoom) * s),
            rgbm(primary.r, primary.g, primary.b, lAlpha), 2 * s)

        if t > 0.25 then
            local glow = math.sin(clamp((t - 0.25) / 0.27, 0, 1) * math.pi)
            ui.drawRectFilled(vec2((lx + 2 * zoom) * s, ty * s), vec2((lx + rw - 2 * zoom) * s, (ty + 68 * zoom) * s),
                rgbm(1, 1, 1, 0.35 * glow * lAlpha), 2 * s)
        end
    end

    if t >= 0.34 and t <= 0.92 then
        local st = clamp((t - 0.34) / 0.58, 0, 1)
        local spread = st ^ 0.75
        local streakAlpha = math.sin(st * math.pi) * master
        local numStreaks = 18
        for i = 1, numStreaks do
            local side = (i % 2 == 0) and 1 or -1
            local rank = math.ceil(i / 2) / (numStreaks / 2)
            local sx = cx + side * (6.0 + rank * (BASE_W * 0.52)) * spread
            local w = (2.0 + (i % 4) * 1.8) * (1.0 - st * 0.35)
            local c = cfg.introUseAccent and accent or SPECTRUM_COLS[((i - 1) % #SPECTRUM_COLS) + 1]
            if i % 5 == 0 then c = accent end
            local x1 = clamp(sx - w * 0.5, 2, BASE_W - 2)
            local x2 = clamp(sx + w * 0.5, 2, BASE_W - 2)
            ui.drawRectFilled(vec2(x1 * s, 4 * s), vec2(x2 * s, (curH - 4) * s), rgbm(c.r, c.g, c.b, 0.82 * streakAlpha), 0)
        end
    end

    if t >= 0.48 then
        local tt = clamp((t - 0.48) / 0.30, 0, 1)
        local tEase = 1.0 - (1.0 - tt) ^ 3
        local titleAlpha = tt * fadeOut
        kit.text("LMDH  HUD", vec2(PAD * s, (cy - 18) * s), (22.0 + 6.0 * tEase) * s,
            rgbm(1, 1, 1, titleAlpha), (BASE_W - PAD * 2) * s, 30 * s, ui.Alignment.Center)
        local barW = 140.0 * tEase
        ui.drawRectFilled(vec2((cx - barW * 0.5) * s, (cy + 15) * s), vec2((cx + barW * 0.5) * s, (cy + 17.5) * s),
            rgbm(primary.r, primary.g, primary.b, titleAlpha), 1.5 * s)
    end
end

local function drawIntroPlayStation(s, curH, t, master, accent)
    local cx, cy = BASE_W * 0.5, curH * 0.5
    local psBlue = cfg.introUseAccent and accent or rgbm.from0255(68, 138, 255, 1)
    local psCyan = cfg.introUseAccent and accent or rgbm.from0255(95, 220, 255, 1)
    local psGold = rgbm.from0255(255, 198, 60, 1)

    -- Fundo abissal estilo PS2
    ui.drawRectFilled(vec2(0, 0), vec2(BASE_W * s, curH * s),
        rgbm(0.015, 0.02, 0.065, 0.96 * master), 12 * s)

    -- Pilares translúcidos estilo PS2 subindo suavemente
    for i = 1, 10 do
        local px = PAD + (i - 0.5) * ((BASE_W - PAD * 2) / 10)
        local speed = 0.6 + (i % 3) * 0.25
        local ph = 28.0 + (i % 4) * 16.0
        local py = curH - ((t * speed * (curH + 60)) % (curH + 60))
        local alpha = (0.10 + (i % 3) * 0.05) * master
        ui.drawRectFilled(
            vec2((px - 7) * s, clamp(py, 4, curH - 4) * s),
            vec2((px + 7) * s, clamp(py + ph, 4, curH - 4) * s),
            rgbm(psBlue.r, psBlue.g, psBlue.b, alpha),
            2 * s
        )
    end

    -- Prisma/diamante central estilo PS1 abrindo e girando em brilho
    local prismT = clamp(t / 0.45, 0, 1)
    local prismEase = 1.0 - (1.0 - prismT) ^ 3
    local r = 24.0 * prismEase
    local glow = math.sin(clamp(t / 0.7, 0, 1) * math.pi)

    if t < 0.62 then
        local pAlpha = master * (t > 0.48 and clamp((0.62 - t) / 0.14, 0, 1) or 1.0)
        -- Losango/prisma central
        ui.drawCircleFilled(vec2(cx * s, (cy - 6) * s), (r * 1.15) * s,
            rgbm(psCyan.r, psCyan.g, psCyan.b, 0.18 * glow * pAlpha), 24)
        ui.drawLine(vec2(cx * s, (cy - 6 - r) * s), vec2((cx + r) * s, (cy - 6) * s),
            rgbm(psGold.r, psGold.g, psGold.b, pAlpha), 2.2 * s)
        ui.drawLine(vec2((cx + r) * s, (cy - 6) * s), vec2(cx * s, (cy - 6 + r) * s),
            rgbm(psBlue.r, psBlue.g, psBlue.b, pAlpha), 2.2 * s)
        ui.drawLine(vec2(cx * s, (cy - 6 + r) * s), vec2((cx - r) * s, (cy - 6) * s),
            rgbm(psCyan.r, psCyan.g, psCyan.b, pAlpha), 2.2 * s)
        ui.drawLine(vec2((cx - r) * s, (cy - 6) * s), vec2(cx * s, (cy - 6 - r) * s),
            rgbm(psGold.r, psGold.g, psGold.b, pAlpha), 2.2 * s)
    end

    -- Névoa luminosa + título LMDH HUD estilo PlayStation
    if t >= 0.36 then
        local tt = clamp((t - 0.36) / 0.32, 0, 1)
        local tEase = 1.0 - (1.0 - tt) ^ 3
        ui.drawCircleFilled(vec2(cx * s, cy * s), (55 * tEase) * s,
            rgbm(psBlue.r, psBlue.g, psBlue.b, 0.16 * tt * master), 32)
        kit.text("LMDH  HUD", vec2(PAD * s, (cy - 18) * s), (20.0 + 4.0 * tEase) * s,
            rgbm(1, 1, 1, tt * master), (BASE_W - PAD * 2) * s, 26 * s, ui.Alignment.Center)
        kit.text("COMPUTER  TELEMETRY", vec2(PAD * s, (cy + 10) * s), 8.5 * s,
            rgbm(psCyan.r, psCyan.g, psCyan.b, 0.9 * tt * master), (BASE_W - PAD * 2) * s, 14 * s, ui.Alignment.Center)
    end
end

local function drawIntroUniversal(s, curH, t, master, accent)
    local cx, cy = BASE_W * 0.5, curH * 0.5
    local uniGold = cfg.introUseAccent and accent or rgbm.from0255(255, 200, 75, 1)
    local uniBlue = rgbm.from0255(56, 130, 246, 1)

    -- Campo estelar sutil
    for i = 1, 16 do
        local sx = PAD + ((i * 53) % math.floor(BASE_W - PAD * 2))
        local sy = 12 + ((i * 37) % math.floor(curH - 24))
        local tw = 0.35 + 0.65 * (0.5 + 0.5 * math.sin(t * 8.0 + i))
        ui.drawCircleFilled(vec2(sx * s, sy * s), 1.2 * s, rgbm(1, 1, 1, tw * 0.65 * master), 8)
    end

    -- Globo terrestre girando no centro com atmosfera azul/dourada
    local gEase = 1.0 - (1.0 - clamp(t / 0.45, 0, 1)) ^ 3
    local gr = 44.0 * (0.75 + 0.25 * gEase)
    ui.drawCircleFilled(vec2(cx * s, cy * s), (gr + 6) * s, rgbm(uniBlue.r, uniBlue.g, uniBlue.b, 0.14 * master), 36)
    ui.drawCircleFilled(vec2(cx * s, cy * s), gr * s, rgbm(0.04, 0.10, 0.24, 0.92 * master), 36)
    ui.drawCircle(vec2(cx * s, cy * s), gr * s, rgbm(uniBlue.r, uniBlue.g, uniBlue.b, 0.85 * master), 36, 1.8 * s)

    -- Meridianos / paralelos simulando rotação do globo
    local spin = (t * 2.2) % 1.0
    for k = -2, 2 do
        local latY = cy + k * (gr * 0.32)
        local halfW = math.sqrt(math.max(0, gr * gr - (latY - cy) * (latY - cy)))
        ui.drawLine(vec2((cx - halfW) * s, latY * s), vec2((cx + halfW) * s, latY * s),
            rgbm(uniBlue.r, uniBlue.g, uniBlue.b, 0.35 * master), 1 * s)
    end
    for m = 0, 3 do
        local phase = ((spin + m * 0.25) % 1.0) * math.pi - math.pi * 0.5
        local mx = cx + math.sin(phase) * (gr * 0.88)
        local mh = math.cos(phase) * gr
        ui.drawLine(vec2(mx * s, (cy - mh * 0.92) * s), vec2(mx * s, (cy + mh * 0.92) * s),
            rgbm(uniGold.r, uniGold.g, uniGold.b, 0.30 * master), 1 * s)
    end

    -- Faixa orbital luminosa + título "LMDH" entrando em órbita da direita para o centro
    local orbitT = clamp((t - 0.18) / 0.55, 0, 1)
    local oEase = 1.0 - (1.0 - orbitT) ^ 3
    local offsetX = (1.0 - oEase) * 140.0
    local titleAlpha = clamp(orbitT * 1.4, 0, 1) * master

    -- Arco/faixa dourada cruzando a frente do globo
    ui.drawRectFilled(
        vec2((cx - 115 * oEase) * s, (cy - 13) * s),
        vec2((cx + 115 * oEase) * s, (cy + 13) * s),
        rgbm(0.02, 0.03, 0.06, 0.72 * titleAlpha),
        6 * s
    )
    ui.drawLine(
        vec2((cx - 115 * oEase) * s, (cy - 13) * s),
        vec2((cx + 115 * oEase) * s, (cy - 13) * s),
        rgbm(uniGold.r, uniGold.g, uniGold.b, 0.85 * titleAlpha), 1.4 * s
    )
    ui.drawLine(
        vec2((cx - 115 * oEase) * s, (cy + 13) * s),
        vec2((cx + 115 * oEase) * s, (cy + 13) * s),
        rgbm(uniGold.r, uniGold.g, uniGold.b, 0.85 * titleAlpha), 1.4 * s
    )

    kit.text("L M D H   H U D", vec2((PAD + offsetX) * s, (cy - 12) * s), 18 * s,
        rgbm(1, 1, 1, titleAlpha), (BASE_W - PAD * 2) * s, 24 * s, ui.Alignment.Center)
    kit.text("A  MOTORSPORT  DISPLAY", vec2((PAD - offsetX * 0.4) * s, (cy + 18) * s), 8 * s,
        rgbm(uniGold.r, uniGold.g, uniGold.b, 0.9 * titleAlpha), (BASE_W - PAD * 2) * s, 12 * s, ui.Alignment.Center)
end

local function drawIntroOverlay(s, curH, panelColor, accent)
    local total = math.max(0.4, anim.introTotal or 1.6)
    local t = clamp(1.0 - (anim.introTimer / total), 0, 1)
    local fadeIn = clamp(t / 0.12, 0, 1)
    local fadeOut = t > 0.78 and clamp((1.0 - t) / 0.22, 0, 1) or 1.0
    local master = fadeIn * fadeOut

    local stageAlpha = fadeIn * (t > 0.72 and clamp((1.0 - t) / 0.28, 0, 1) or 1.0)
    ui.drawRectFilled(vec2(0, 0), vec2(BASE_W * s, curH * s), rgbm(0.025, 0.025, 0.032, 0.98 * stageAlpha), 12 * s)

    local borderCol
    if cfg.introStyle == 2 then
        drawIntroPlayStation(s, curH, t, master, accent)
        borderCol = cfg.introUseAccent and accent or rgbm.from0255(68, 138, 255, 1)
    elseif cfg.introStyle == 3 then
        drawIntroUniversal(s, curH, t, master, accent)
        borderCol = cfg.introUseAccent and accent or rgbm.from0255(255, 200, 75, 1)
    else
        drawIntroNetflix(s, curH, t, master, accent)
        borderCol = cfg.introUseAccent and accent or NETFLIX_RED
    end

    ui.drawRect(vec2(0.5, 0.5), vec2(BASE_W * s - 0.5, curH * s - 0.5),
        rgbm(borderCol.r, borderCol.g, borderCol.b, 0.55 * master), 12 * s, ui.CornerFlags.All, 1.5 * s)
end

------------------------------------------------------------------
-- Draw principal
------------------------------------------------------------------
function hud.windowMain(car)
    readSettings()

    local s = cfg.scale
    local sim = ac.getSim()
    local panelColor = theme.getPanelColor(store.data)
    local accent = theme.getAccent(store.data)

    if car == nil then
        car = currentCar
    end
    if car == nil then
        local ok, v = pcall(ac.getCar, sim.focusedCar)
        if ok then car = v end
    end

    local drsVisible = cfg.showDRS
        and field(car, "drsPresent", false) == true
        and field(car, "drsAvailable", false) == true
    local showHeader = not cfg.minimalMode and (cfg.showPosition or cfg.showBestLap)
    local ersVisible = not cfg.minimalMode and cfg.showERS and hasERS(car)
    local showFuelRow = not cfg.minimalMode
    local hasBottomBars = cfg.indicatorsON or cfg.showPedals

    -- Cálculo dinâmico da altura exata
    local y = 8.0
    local rpmY = y
    if cfg.showRpmBar then
        y = y + 9.0
    end
    local drsY = y
    if drsVisible then
        y = y + 5.0
    end
    local headerY = y
    if showHeader then
        y = y + 22.0
    end
    local heroY = y
    y = y + 88.0
    local fuelY = y
    if showFuelRow then
        y = y + 36.0
    end
    local ersY = y
    if ersVisible then
        y = y + 22.0
    end
    if hasBottomBars then
        y = y + 4.0
    end
    local tyresY = y
    if cfg.indicatorsON then
        y = y + 5.0
    end
    local pedalsY = y
    if cfg.showPedals then
        y = y + 5.0
    end
    local targetH = y + 6.0
    if anim.curH == nil then
        anim.curH = targetH
    else
        anim.curH = smooth(anim.curH, targetH, 14.0, anim.dt)
    end
    local curH = anim.curH

    local shiftNow = isShiftAlert(car)
    local shiftPhase = ((blinkTimer * 10.0) % 1.0) < 0.5

    kit.withFont(kit.FONT_BOLD, function()
        -- Painel único limpo (+ pulso periférico no shift alert)
        ui.drawRectFilled(vec2(0, 0), vec2(BASE_W * s, curH * s), panelColor, 12 * s)
        if shiftNow then
            local washAlpha = shiftPhase and 0.14 or 0.04
            ui.drawRectFilled(vec2(0, 0), vec2(BASE_W * s, curH * s), rgbm(CYAN.r, CYAN.g, CYAN.b, washAlpha), 12 * s)
            local borderCol = shiftPhase and CYAN or rgbm(RED.r, RED.g, RED.b, 0.9)
            ui.drawRect(vec2(1 * s, 1 * s), vec2(BASE_W * s - 1 * s, curH * s - 1 * s), borderCol, 12 * s, ui.CornerFlags.All, 2.5 * s)
        else
            ui.drawRect(vec2(0.5, 0.5), vec2(BASE_W * s - 0.5, curH * s - 0.5), BORDER, 12 * s, ui.CornerFlags.All, 1)
        end

        -- 1. RPM + DRS
        if cfg.showRpmBar then
            drawRpmBar(s, car, rpmY, shiftNow, shiftPhase)
        end
        if drsVisible then
            local drsOn = field(car, "drsActive", false) == true
            local col
            if drsOn then
                col = MINT
            else
                local pulse = cfg.animations and (0.55 + 0.45 * (0.5 + 0.5 * math.sin(blinkTimer * math.pi * 2.5))) or 1.0
                col = rgbm(AMBER.r, AMBER.g, AMBER.b, pulse)
            end
            ui.drawRectFilled(vec2(PAD * s, drsY * s), vec2((BASE_W - PAD) * s, (drsY + 3) * s), col, 1.5 * s)
        end

        -- 2. Cabeçalho compacto
        if showHeader then
            local leftEnd = PAD
            if cfg.showPosition then
                local pos = int(field(car, "racePosition", 0), 0)
                local lap = int(field(car, "lapCount", 0), 0)
                local total = int(field(sim, "carsCount", 0), 0)
                local text
                if pos > 0 and total > 0 then
                    text = string.format("P%d/%d  ·  L%d", pos, total, lap)
                elseif pos > 0 then
                    text = string.format("P%d  ·  L%d", pos, lap)
                else
                    text = string.format("L%d", lap)
                end
                kit.text(text, vec2(PAD * s, headerY * s), 12 * s, COLOR_POS, 150 * s, 16 * s, ui.Alignment.Start)
                leftEnd = PAD + 115
            end

            local inPit = field(car, "isInPitlane", false) == true
            local limOn = field(car, "speedLimiterInAction", false) == true
            if inPit or limOn then
                local badge = limOn and "LIM" or "PIT"
                local badgeCol = limOn and AMBER or accent
                kit.pill(vec2(leftEnd * s, (headerY + 1) * s), vec2(34 * s, 14 * s),
                    rgbm(badgeCol.r, badgeCol.g, badgeCol.b, 0.22), badge, 8.5 * s, badgeCol)
            end

            if cfg.showBestLap then
                local best = int(field(car, "bestLapTimeMs", 0), 0)
                local text = best > 0 and ("BEST " .. formatTime(best)) or "BEST --:--:---"
                local pbCol = COLOR_BEST
                if cfg.animations and anim.bestFlash > 0.01 then
                    local t = clamp(anim.bestFlash / 1.4, 0, 1)
                    pbCol = rgbm(
                        COLOR_BEST.r + (MINT.r - COLOR_BEST.r) * t,
                        COLOR_BEST.g + (MINT.g - COLOR_BEST.g) * t,
                        COLOR_BEST.b + (MINT.b - COLOR_BEST.b) * t,
                        1
                    )
                end
                kit.text(text, vec2((BASE_W - PAD - 190) * s, headerY * s), 11.5 * s, pbCol,
                    190 * s, 16 * s, ui.Alignment.End)
            end

            local lineCol = DIVIDER
            if cfg.animations and anim.bestFlash > 0.01 then
                local t = clamp(anim.bestFlash / 1.4, 0, 1)
                lineCol = rgbm(MINT.r, MINT.g, MINT.b, 0.08 + 0.55 * t)
            end
            ui.drawLine(vec2(PAD * s, (headerY + 19) * s), vec2((BASE_W - PAD) * s, (headerY + 19) * s), lineCol, 1)
        end

        -- 3. Miolo Hero (3 colunas com divisórias de 1px)
        local c1x, c1w = PAD, 132.0
        local c2x, c2w = 152.0, 104.0
        local c3x, c3w = 264.0, 132.0
        ui.drawLine(vec2(148 * s, (heroY + 4) * s), vec2(148 * s, (heroY + 82) * s), DIVIDER, 1)
        ui.drawLine(vec2(260 * s, (heroY + 4) * s), vec2(260 * s, (heroY + 82) * s), DIVIDER, 1)

        -- Coluna Esquerda: Speed + Assists
        local speed = num(field(car, "speedKmh", 0), 0)
        if cfg.speedInMPH then speed = speed * 0.621371 end
        kit.text(cfg.speedInMPH and "MPH" or "KM/H", vec2(c1x * s, (heroY + 2) * s), 8 * s, DIM, c1w * s, 11 * s, ui.Alignment.Start)
        kit.text(tostring(math.floor(speed + 0.5)), vec2(c1x * s, (heroY + 11) * s), 38 * s, COLOR_SPEED, c1w * s, 42 * s, ui.Alignment.Start)

        local tc = formatAssist(field(car, "tractionControlMode", 0))
        local abs = formatAssist(field(car, "absMode", 0))
        local bb = num(field(car, "brakeBias", 0), 0) * 100.0
        kit.text(string.format("TC %s · ABS %s · BB %.1f", tc, abs, bb),
            vec2(c1x * s, (heroY + 62) * s), 9.5 * s, COLOR_ASSISTS, c1w * s, 16 * s, ui.Alignment.Start)

        -- Coluna Centro: Hero Gear (com pop sutil na troca de marcha)
        kit.text("GEAR", vec2(c2x * s, (heroY + 2) * s), 8 * s, DIM, c2w * s, 11 * s, ui.Alignment.Center)
        local gearPop = (cfg.animations and anim.gearFlash > 0) and (anim.gearFlash / 0.16) or 0
        local gearSize = (62 + 5 * gearPop) * s
        local gearCol = COLOR_GEAR
        if shiftNow then
            gearCol = shiftPhase and CYAN or WHITE
        elseif gearPop > 0.01 then
            gearCol = rgbm(
                COLOR_GEAR.r + (1.0 - COLOR_GEAR.r) * gearPop * 0.6,
                COLOR_GEAR.g + (1.0 - COLOR_GEAR.g) * gearPop * 0.6,
                COLOR_GEAR.b + (1.0 - COLOR_GEAR.b) * gearPop * 0.6,
                1
            )
        end
        kit.text(formatGear(field(car, "gear", 0)), vec2(c2x * s, (heroY + 12 - 2 * gearPop) * s), gearSize, gearCol, c2w * s, 70 * s, ui.Alignment.Center)

        -- Coluna Direita: Lap Time + Delta + Delta Bar
        local lapTime = int(field(car, "lapTimeMs", 0), 0)
        kit.text("LAP TIME", vec2(c3x * s, (heroY + 2) * s), 8 * s, DIM, c3w * s, 11 * s, ui.Alignment.End)
        kit.text(formatTime(lapTime), vec2(c3x * s, (heroY + 13) * s), 21 * s, COLOR_LAPTIME, c3w * s, 26 * s, ui.Alignment.End)

        local delta = num(field(car, "performanceMeter", 0), 0)
        local deltaText, deltaColor
        if math.abs(delta) < 0.0005 then
            deltaText, deltaColor = "0.000", COLOR_DELTA_NEUTRAL
        elseif delta > 0 then
            deltaText, deltaColor = string.format("+%.3f", delta), COLOR_DELTA_SLOWER
        else
            deltaText, deltaColor = string.format("%.3f", delta), COLOR_DELTA_FASTER
        end
        kit.text(deltaText, vec2(c3x * s, (heroY + 42) * s), 19 * s, deltaColor, c3w * s, 24 * s, ui.Alignment.End)

        -- Delta bar visual (suavizada)
        local dbY = heroY + 70
        ui.drawRectFilled(vec2(c3x * s, dbY * s), vec2((c3x + c3w) * s, (dbY + 4) * s), TRACK, 2 * s)
        local midX = c3x + c3w * 0.5
        local barDelta = cfg.animations and anim.delta or delta
        local norm = clamp(barDelta / 2.0, -1.0, 1.0)
        if math.abs(norm) > 0.01 then
            local fill = math.abs(norm) * (c3w * 0.5)
            if norm < 0 then
                ui.drawRectFilled(vec2((midX - fill) * s, dbY * s), vec2(midX * s, (dbY + 4) * s), COLOR_DELTA_FASTER, 2 * s)
            else
                ui.drawRectFilled(vec2(midX * s, dbY * s), vec2((midX + fill) * s, (dbY + 4) * s), COLOR_DELTA_SLOWER, 2 * s)
            end
        end
        ui.drawLine(vec2(midX * s, (dbY - 1) * s), vec2(midX * s, (dbY + 5) * s), rgbm(1, 1, 1, 0.35), 1)

        -- 4. Rodapé de Combustível (4 colunas compactas)
        if showFuelRow then
            ui.drawLine(vec2(PAD * s, fuelY * s), vec2((BASE_W - PAD) * s, fuelY * s), DIVIDER, 1)

            local fuel = math.max(0, num(field(car, "fuel", 0), 0))
            local flp = getFuelPerLap(car)
            local estLaps = getEstimatedLaps(car, flp)
            local lowFuel = estLaps > 0 and estLaps <= 1.5
            local margin = getFuelMargin(car, sim, flp)

            local colW = (BASE_W - PAD * 2) / 4
            local fy = fuelY + 4

            local lowFuelCol = RED
            if lowFuel and cfg.animations then
                local pulse = 0.55 + 0.45 * (0.5 + 0.5 * math.sin(blinkTimer * math.pi * 2.5))
                lowFuelCol = rgbm(RED.r, RED.g, RED.b, pulse)
            end

            -- Fuel
            kit.text("FUEL", vec2(PAD * s, fy * s), 8 * s, DIM, colW * s, 10 * s, ui.Alignment.Start)
            kit.text(string.format("%.1f L", fuel), vec2(PAD * s, (fy + 11) * s), 14 * s, lowFuel and lowFuelCol or COLOR_FUEL, colW * s, 18 * s, ui.Alignment.Start)

            -- Est. Laps
            local x2 = PAD + colW
            local estText = (cfg.showEstimatedLaps and estLaps > 0) and string.format("%.1f", estLaps) or "-"
            kit.text("EST. LAPS", vec2(x2 * s, fy * s), 8 * s, DIM, colW * s, 10 * s, ui.Alignment.Center)
            kit.text(estText, vec2(x2 * s, (fy + 11) * s), 14 * s, lowFuel and lowFuelCol or WHITE, colW * s, 18 * s, ui.Alignment.Center)

            -- Fuel / Lap
            local x3 = PAD + colW * 2
            local flpText = (cfg.showFuelPerLap and flp > 0) and string.format("%.2f L", flp) or "-"
            kit.text("FUEL / LAP", vec2(x3 * s, fy * s), 8 * s, DIM, colW * s, 10 * s, ui.Alignment.Center)
            kit.text(flpText, vec2(x3 * s, (fy + 11) * s), 14 * s, WHITE, colW * s, 18 * s, ui.Alignment.Center)

            -- Margin (+/- pro fim da corrida)
            local x4 = PAD + colW * 3
            local marginText, marginCol = "-", DIM
            if margin ~= nil then
                marginText = string.format("%+.1f L", margin)
                marginCol = margin >= 0 and MINT or RED
            end
            kit.text("MARGIN", vec2(x4 * s, fy * s), 8 * s, DIM, colW * s, 10 * s, ui.Alignment.End)
            kit.text(marginText, vec2(x4 * s, (fy + 11) * s), 14 * s, marginCol, colW * s, 18 * s, ui.Alignment.End)
        end

        -- 5. Faixa ERS / Deploy (auto-hide em carros sem ERS)
        if ersVisible then
            ui.drawLine(vec2(PAD * s, ersY * s), vec2((BASE_W - PAD) * s, ersY * s), DIVIDER, 1)
            local ersPct = clamp(num(field(car, "kersCharge", 0), 0) * 100.0, 0, 100)
            local deployPct = getDeployPercent(car)
            local barDeploy = cfg.animations and anim.deploy or deployPct

            kit.text(string.format("ERS %d%%", math.floor(ersPct + 0.5)), vec2(PAD * s, (ersY + 4) * s), 10 * s, COLOR_ERS, 76 * s, 14 * s, ui.Alignment.Start)

            local bx, bw, by = PAD + 80, BASE_W - PAD * 2 - 156, ersY + 8
            ui.drawRectFilled(vec2(bx * s, by * s), vec2((bx + bw) * s, (by + 5) * s), TRACK, 2.5 * s)
            if barDeploy > 0 then
                ui.drawRectFilled(vec2(bx * s, by * s), vec2((bx + bw * clamp(barDeploy / 100.0, 0, 1)) * s, (by + 5) * s), CYAN, 2.5 * s)
            end

            kit.text(string.format("DEPLOY %d%%", math.floor(deployPct + 0.5)),
                vec2((BASE_W - PAD - 72) * s, (ersY + 4) * s), 9.5 * s, CYAN, 72 * s, 14 * s, ui.Alignment.End)
        end

        -- 6. Bordas inferiores discretas (Slip + Pedais)
        drawTyresEdge(s, car, tyresY)
        drawPedalsEdge(s, car, pedalsY, accent)
        drawFlags(s, sim, curH)

        if cfg.animations and anim.introTimer > 0 then
            drawIntroOverlay(s, curH, panelColor, accent)
        end
    end)

    local hudSize = vec2(BASE_W * s, curH * s)
    window.resize(hudSize, "LMDH Hud")
    pinButton.draw(s, "LMDH Hud", hudSize, accent)
end

------------------------------------------------------------------
-- Update (chamado a cada frame por script.update)
------------------------------------------------------------------
function hud.update(dt, car)
    dt = math.max(0, num(dt, 0.016))
    anim.dt = dt
    blinkTimer = (blinkTimer + dt) % 2.0

    readSettings()

    -- Dispara intro ao sair do menu e clicar em Drive (e no carregamento inicial)
    local sim = ac.getSim()
    local inMenu = field(sim, "isInMainMenu", false) == true
    if anim.wasInMenu == nil then
        anim.wasInMenu = inMenu
        if not inMenu and cfg.animations then
            anim.introTotal = cfg.introDuration
            anim.introTimer = cfg.introDuration
        end
    elseif anim.wasInMenu and not inMenu then
        if cfg.animations then
            anim.introTotal = cfg.introDuration
            anim.introTimer = cfg.introDuration
        end
    end
    anim.wasInMenu = inMenu

    if not inMenu and anim.introTimer > 0 then
        anim.introTimer = math.max(0, anim.introTimer - dt)
    end

    if car ~= nil then
        currentCar = car
    end
    if currentCar == nil then return end
    local rpm = num(field(currentCar, "rpm", 0), 0)
    local maxRPM = num(field(currentCar, "rpmLimiter", 0), 0)
    if maxRPM <= 0 then maxRPM = num(field(currentCar, "maxRpm", 0), 0) end
    local targetRpmNorm = 0.0
    if maxRPM > 0 and rpm > 0 then
        local denom = math.max(0.01, 1.0 - cfg.minRPMRel)
        targetRpmNorm = clamp((rpm / maxRPM - cfg.minRPMRel) / denom, 0, 1)
    end
    anim.rpmNorm = smooth(anim.rpmNorm, targetRpmNorm, 28.0, dt)
    anim.gas = smooth(anim.gas, clamp(num(field(currentCar, "gas", 0), 0), 0, 1), 35.0, dt)
    anim.brake = smooth(anim.brake, clamp(num(field(currentCar, "brake", 0), 0), 0, 1), 35.0, dt)
    anim.delta = smooth(anim.delta, num(field(currentCar, "performanceMeter", 0), 0), 14.0, dt)
    anim.deploy = smooth(anim.deploy, getDeployPercent(currentCar), 14.0, dt)

    local g = int(field(currentCar, "gear", 0), 0)
    if anim.lastGear ~= nil and g ~= anim.lastGear then
        anim.gearFlash = 0.16
    end
    anim.lastGear = g
    anim.gearFlash = math.max(0, anim.gearFlash - dt)

    local best = int(field(currentCar, "bestLapTimeMs", 0), 0)
    if best > 0 and anim.lastBest > 0 and best < anim.lastBest then
        anim.bestFlash = 1.4
    end
    if best > 0 then
        anim.lastBest = best
    end
    anim.bestFlash = math.max(0, anim.bestFlash - dt)

    local fuel = math.max(0, num(field(currentCar, "fuel", 0), 0))
    local lap = int(field(currentCar, "lapCount", 0), 0)
    local inPit = field(currentCar, "isInPitlane", false) == true

    if lastLap == nil then
        lastLap = lap
        fuelAtLapStart = fuel
    end

    if inPit then
        wasInPit = true
        if fuel > fuelAtLapStart then
            fuelAtLapStart = fuel
        end
    end

    if lap ~= lastLap then
        lastLap = lap
        if lap > 0 and not wasInPit then
            local burnt = fuelAtLapStart - fuel
            if burnt > 0 then
                totalFuelBurnt = totalFuelBurnt + burnt
                lapsNotInPitCount = lapsNotInPitCount + 1
            end
        end
        fuelAtLapStart = fuel
        wasInPit = false
    end

    local progress = clamp(num(field(currentCar, "splinePosition", 0), 0), 0, 1)
    local distance = lapsNotInPitCount + progress
    if distance > 0.05 then
        local burnt = totalFuelBurnt + math.max(0, fuelAtLapStart - fuel)
        local fpl = burnt / distance
        if fpl > 0.0001 then
            fuelPerLapEstimate = fpl
        end
    else
        fuelPerLapEstimate = 0
    end
end

return hud
