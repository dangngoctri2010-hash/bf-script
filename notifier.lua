-- Usagi Hub - Blox Fruits Notifier (Upgraded UI & x2 Timer Anti-Kick Edition)
-- Safe Local Scope | Modern Card UI | Short Phone Tag/Noti | Dungeon Floor Fix (X/Y) | Relaxed x2 Timers | Max Tiki 90km/60s | Island Lock 2500m | ESP
local env = (getgenv and getgenv()) or _G
if env.BF_Notifier_Cleanup then
    pcall(env.BF_Notifier_Cleanup)
    env.BF_Notifier_Cleanup = nil
end

local CFG = {
    HUB_NAME = "Usagi Hub",
    LOGO_IMAGE_ID = "rbxassetid://88063678791667",
    LOGO_URL = "https://raw.githubusercontent.com/dangngoctri2010-hash/bf-script/refs/heads/main/dnt86210_logo.jpeg",
    LOGO_FILE = "dnt86210_logo.jpeg",
    CONFIG_FILE = "dnt86210_notifier_4tab_cfg.json",
    SCRIPT_URL = "https://raw.githubusercontent.com/dangngoctri2010-hash/bf-script/main/notifier.lua",
    PRIVATE_SERVER_LINK = "https://www.roblox.com/share?code=bf254fc46a994e499efeb0da339eb154&type=Server",

    WEBHOOK_URL = "https://discord.com/api/webhooks/1584344686540234905/B13HtJNUj-2TpLHudY0DZ_M2GCDrJoQ_euViUB9I3Qrt6ed4y4va3rzsDfjMan3TwiNt",
    ROLE_ID = "1584560049454579762",
    BELI_STEP = 2000000,
    FRAG_STEP = 4000,
    STUDS_PER_METER = 7.3,
    FAR_BOAT_MIN_METERS = 3000,
    FAR_BOAT_MAX_METERS = 5000,
    FAR_BOAT_HOLD_SEC = 24.0,
    LOST_BOAT_SEC = 180.0,
    MAX_TIKI_DIST_METERS = 90000,
    MAX_TIKI_HOLD_SEC = 60.0,
    ISLAND_LOCK_RADIUS_M = 2500,
    DUNGEON_ENERGY_COST = 10,
    DUNGEON_PLACE_ID = 73902483975735,
    TIKI_FALLBACK_POS = Vector3.new(-16218, 9, 445),
    SEA_PLACE_IDS = {
        [2753915549] = "Sea 1",
        [4442272183] = "Sea 2",
        [7449423635] = "Sea 3",
        [73902483975735] = "Dungeon",
    },
    THEMES = {
        { name = "Xanh đậm",  bg = Color3.fromRGB(13, 15, 23), card = Color3.fromRGB(22, 26, 38), stroke = Color3.fromRGB(45, 53, 76), accent = Color3.fromRGB(58, 120, 240) },
        { name = "Tím neon",  bg = Color3.fromRGB(18, 12, 28), card = Color3.fromRGB(30, 21, 46), stroke = Color3.fromRGB(64, 44, 96), accent = Color3.fromRGB(152, 82, 245) },
        { name = "Ngọc bích", bg = Color3.fromRGB(10, 20, 23), card = Color3.fromRGB(17, 34, 39), stroke = Color3.fromRGB(36, 72, 80), accent = Color3.fromRGB(26, 185, 162) },
        { name = "Đỏ rượu",   bg = Color3.fromRGB(24, 12, 16), card = Color3.fromRGB(40, 20, 27), stroke = Color3.fromRGB(82, 42, 54), accent = Color3.fromRGB(225, 72, 92) },
    },
    SCALES = { 0.75, 0.85, 1.0, 1.15 },
    GRAB_SPEEDS = { 160, 220, 280 },
    MOON_MAP_8 = {
        ["9709135895"] = 1, ["9709139597"] = 2, ["9709149052"] = 3, ["9709149431"] = 4,
        ["9709149680"] = 5, ["9709150086"] = 6, ["9709150401"] = 7, ["9709143733"] = 8,
    },
    ISLAND_META = {
        mirage      = { icon = "🏝️", label = "Mirage Island",      color = 3447003 },
        kitsune     = { icon = "🦊", label = "Kitsune Island",     color = 10181046 },
        frozen      = { icon = "❄️", label = "Frozen Dimension",   color = 5793266 },
        prehistoric = { icon = "🌋", label = "Prehistoric Island", color = 15105570 },
    },
    ISLAND_ALIAS = {
        mirageisland = "mirage", mysticisland = "mirage",
        kitsuneisland = "kitsune", frozendimension = "frozen",
        prehistoricisland = "prehistoric",
    },
    ANTI_RUBBER = {
        sampleInterval = 0.2,
        windowSec = 16.0,
        minSamples = 10,
        clusterRadius = 22,
        minStepDist = 14,
        dotThreshold = -0.25,
        jumpDistMin = 32,
        jumpSpeedMin = 150,
        lagDtThreshold = 0.45,
        enemySafeRadius = 400,
        scoreThreshold = 8.5,
        islandScoreThreshold = 20.0,
        scoreGainJump = 1.2,
        scoreGainHold = 0.5,
        decayPerTick = 0.25,
        cooldownSec = 180,
        maxVelSts = 600,
        maxVelHold = 8.0,
        voidY = -200,
        voidHold = 9.0,
        airHold = 360.0,
        maxPingMs = 1300,
        pingHold = 24.0,
    },
}

local Svc = {
    Http = game:GetService("HttpService"),
    CoreGui = game:GetService("CoreGui"),
    Gui = game:GetService("GuiService"),
    Players = game:GetService("Players"),
    Workspace = game:GetService("Workspace"),
    RS = game:GetService("ReplicatedStorage"),
    Lighting = game:GetService("Lighting"),
    Run = game:GetService("RunService"),
    UIS = game:GetService("UserInputService"),
    VU = game:GetService("VirtualUser"),
    Stats = game:GetService("Stats"),
}
local player = Svc.Players.LocalPlayer or Svc.Players.PlayerAdded:Wait()

local req = (syn and syn.request)
    or http_request
    or request
    or (http and http.request)
    or (fluxus and fluxus.request)

if not req then
    warn("[" .. CFG.HUB_NAME .. "] Executor khong ho tro HTTP request")
    return
end

local Mode = {
    Kill = 1,
    Island = 2,
    Milestone = 1,
    Disconnect = 2,
    Reset = 2,
    DungeonFloor = 1,
    DungeonEnergy = 2,
    FruitHeld = 2,
    FruitSpawn = 2,
}

local Settings = {
    autoExecute = true,
    themeIdx = 1,
    scaleIdx = 3,
    autoGrabFruit = false,
    grabSpeedIdx = 2,
    antiRubberReset = true,
    lostBoatAutoReset = true,
    farBoatAutoReset = true,
    maxTikiAutoReset = true,
    antiAfk = true,
    espBoat = true,
    espIsland = true,
    espFruit = true,
}

pcall(function()
    if isfile and readfile and isfile(CFG.CONFIG_FILE) then
        local decoded = Svc.Http:JSONDecode(readfile(CFG.CONFIG_FILE))
        if type(decoded) == "table" then
            if type(decoded.mode) == "table" then
                for k, v in pairs(decoded.mode) do
                    if Mode[k] ~= nil and (v == 0 or v == 1 or v == 2) then Mode[k] = v end
                end
            end
            if type(decoded.settings) == "table" then
                local s = decoded.settings
                if type(s.autoExecute) == "boolean" then Settings.autoExecute = s.autoExecute end
                if type(s.themeIdx) == "number" and CFG.THEMES[s.themeIdx] then Settings.themeIdx = s.themeIdx end
                if type(s.scaleIdx) == "number" and CFG.SCALES[s.scaleIdx] then Settings.scaleIdx = s.scaleIdx end
                if type(s.autoGrabFruit) == "boolean" then Settings.autoGrabFruit = s.autoGrabFruit end
                if type(s.grabSpeedIdx) == "number" and CFG.GRAB_SPEEDS[s.grabSpeedIdx] then Settings.grabSpeedIdx = s.grabSpeedIdx end
                if type(s.antiRubberReset) == "boolean" then Settings.antiRubberReset = s.antiRubberReset end
                if type(s.lostBoatAutoReset) == "boolean" then Settings.lostBoatAutoReset = s.lostBoatAutoReset end
                if type(s.farBoatAutoReset) == "boolean" then Settings.farBoatAutoReset = s.farBoatAutoReset end
                if type(s.maxTikiAutoReset) == "boolean" then
                    Settings.maxTikiAutoReset = s.maxTikiAutoReset
                elseif type(s.stallAutoReset) == "boolean" then
                    Settings.maxTikiAutoReset = s.stallAutoReset
                end
                if type(s.antiAfk) == "boolean" then Settings.antiAfk = s.antiAfk end
                if type(s.espBoat) == "boolean" then Settings.espBoat = s.espBoat end
                if type(s.espIsland) == "boolean" then Settings.espIsland = s.espIsland end
                if type(s.espFruit) == "boolean" then Settings.espFruit = s.espFruit end
            end
        end
    end
end)

local State = {
    active = true,
    connections = {}, textConns = {}, entityConns = {},
    watchedContainers = {}, watchedFolders = {},
    guiRef = nil, statusLblRef = nil, pingLblRef = nil, applyVisualsRef = nil,

    sbCount = 0, tsCount = 0,
    dungeonCount = (game.PlaceId == CFG.DUNGEON_PLACE_ID) and 1 or 0,
    currentFloor = 0, currentMaxFloor = nil,
    inDungeonSession = (game.PlaceId == CFG.DUNGEON_PLACE_ID),
    lastDungeonFloorAt = 0, lastDungeonClearAt = 0,
    lastDungeonEnergyText = "", lastDungeonEnergyNum = nil,
    lastDungeonEnergyPrev = {}, dungeonUiSeen = false,

    isCurrentlyNight = false, lastMoonAlertPhase = nil,
    notifiedHeldFruits = {}, spawnedFruitCooldown = {}, grabCooldown = {},
    activeIslands = {}, activeEntities = {},

    isGrabbingFruit = false, grabSavedCollide = {},
    grabSavedHum = nil, grabSavedPlatformStand = false, lastGrabbedAt = 0,

    posHistory = {}, lastHrpRef = nil,
    lastRubberReset = 0, rubberScore = 0,
    rubberGlitchSince = nil, rubberLastRawEventAt = 0,

    maxTikiSince = nil, lastMaxTikiReset = 0,
    lastAnyAutoResetAt = 0, lastSelfResetAt = 0,
    lastSelfResetKind = "", lastSelfResetDetail = "",
    lastDeathNotifiedAt = 0, resetCount = 0,

    myBoat = nil, hadBoat = false, lastBoatPos = nil,
    boatLostAt = nil, lastBoatAutoReset = 0,
    farBoatSince = nil, lastFarBoatReset = 0,

    espFolder = nil, espObjects = {},
    lastKillReport = 0, lastEnergyAlert = 0,
    lastCheckClick = 0, lastCopyClick = 0,
    sentDisconnect = false, disconnected = false, disconnectedAt = 0,

    dataInitialized = false, lastBeli = 0, lastFrag = 0, lastBM = 0, lastFM = 0,
    tikiCachedPos = nil, tikiLastScanAt = 0,
}

local Util, Dungeon, Fruit, Boat, Webhook = {}, {}, {}, {}, {}

function Util.saveConfig()
    if not writefile then return end
    pcall(function()
        writefile(CFG.CONFIG_FILE, Svc.Http:JSONEncode({ mode = Mode, settings = Settings }))
    end)
end

function Util.setupQueueOnTeleport()
    pcall(function()
        local qot = (syn and syn.queue_on_teleport) or queue_on_teleport or (fluxus and fluxus.queue_on_teleport)
        if qot and not env.BF_Notifier_QOT_Queued then
            env.BF_Notifier_QOT_Queued = true
            local payload = string.format([[
                if not game:IsLoaded() then game.Loaded:Wait() end
                task.wait(4)
                local allow = true
                pcall(function()
                    if isfile and readfile and isfile(%q) then
                        local hs = game:GetService("HttpService")
                        local d = hs:JSONDecode(readfile(%q))
                        if type(d) == "table" and type(d.settings) == "table" and d.settings.autoExecute == false then
                            allow = false
                        end
                    end
                end)
                if allow then
                    pcall(function()
                        loadstring(game:HttpGet(%q .. "?v=" .. tostring(os.time())))()
                    end)
                end
            ]], CFG.CONFIG_FILE, CFG.CONFIG_FILE, CFG.SCRIPT_URL)
            qot(payload)
        end
    end)
end
if Settings.autoExecute then Util.setupQueueOnTeleport() end

function Util.trackConn(conn)
    if conn then table.insert(State.connections, conn) end
    return conn
end

Util.trackConn(player.Idled:Connect(function()
    if not State.active or not Settings.antiAfk then return end
    pcall(function()
        Svc.VU:CaptureController()
        Svc.VU:ClickButton2(Vector2.new())
    end)
end))

function Util.clearTextObj(obj)
    local list = State.textConns[obj]
    if list then
        for _, c in ipairs(list) do pcall(function() c:Disconnect() end) end
        State.textConns[obj] = nil
    end
end

function Util.clearEntity(m)
    local list = State.entityConns[m]
    if list then
        for _, c in ipairs(list) do pcall(function() c:Disconnect() end) end
        State.entityConns[m] = nil
    end
    State.activeEntities[m] = nil
end

function Util.zeroVelocity(hrp)
    if not hrp or not hrp.Parent then return end
    pcall(function()
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
    end)
    pcall(function()
        hrp.Velocity = Vector3.zero
        hrp.RotVelocity = Vector3.zero
    end)
end

function Util.getPingMs()
    local ping = 0
    pcall(function()
        local dp = Svc.Stats.Network.ServerStatsItem["Data Ping"]
        if dp then ping = math.floor(tonumber(dp:GetValue()) or 0) end
    end)
    return ping
end

function Util.isBusyWithFruit()
    return State.isGrabbingFruit or (os.clock() - State.lastGrabbedAt) < 5
end

function Util.isInDungeon()
    return State.inDungeonSession or game.PlaceId == CFG.DUNGEON_PLACE_ID
end

function Util.cleanupGrabState()
    if State.grabSavedHum and State.grabSavedHum.Parent then
        pcall(function() State.grabSavedHum.PlatformStand = State.grabSavedPlatformStand end)
    end
    State.grabSavedHum, State.grabSavedPlatformStand = nil, false
    for part, orig in pairs(State.grabSavedCollide) do
        if part and part.Parent then pcall(function() part.CanCollide = orig end) end
    end
    table.clear(State.grabSavedCollide)
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hrp then Util.zeroVelocity(hrp) end
end

function Util.clearAllESP()
    for target, bb in pairs(State.espObjects) do
        pcall(function() bb:Destroy() end)
        State.espObjects[target] = nil
    end
    if State.espFolder then
        pcall(function() State.espFolder:Destroy() end)
        State.espFolder = nil
    end
end

function Util.resetRubberTimer()
    State.rubberScore, State.rubberGlitchSince, State.rubberLastRawEventAt = 0, nil, 0
end

function Util.resetBoatTimers()
    State.boatLostAt, State.farBoatSince = nil, nil
end

function Util.clearBoatTracking()
    State.myBoat, State.hadBoat, State.lastBoatPos = nil, false, nil
    Util.resetBoatTimers()
end

function Util.stopScript()
    if not State.active then return end
    State.active = false
    Util.cleanupGrabState()
    Util.clearAllESP()
    State.isGrabbingFruit = false
    table.clear(State.posHistory)
    table.clear(State.lastDungeonEnergyPrev)
    for _, c in ipairs(State.connections) do pcall(function() c:Disconnect() end) end
    table.clear(State.connections)
    for obj in pairs(State.textConns) do Util.clearTextObj(obj) end
    for m in pairs(State.entityConns) do Util.clearEntity(m) end
    table.clear(State.watchedContainers)
    table.clear(State.watchedFolders)
    if State.guiRef then pcall(function() State.guiRef:Destroy() end); State.guiRef = nil end
    env.BF_Notifier_Cleanup = nil
end
env.BF_Notifier_Cleanup = Util.stopScript

function Util.getSeaLabel()
    return CFG.SEA_PLACE_IDS[game.PlaceId] or ("Sea khác (" .. tostring(game.PlaceId) .. ")")
end

function Util.getLocationLabel()
    if Util.isInDungeon() then return "Dungeon" end
    return Util.getSeaLabel()
end

function Util.studsToMeters(studs)
    return math.floor((tonumber(studs) or 0) / CFG.STUDS_PER_METER)
end

function Util.getDataValue(name)
    local d = player:FindFirstChild("Data")
    local v = d and d:FindFirstChild(name)
    return (v and tonumber(v.Value)) or 0
end

function Util.hasDataLoaded()
    local d = player:FindFirstChild("Data")
    return d ~= nil and d:FindFirstChild("Beli") ~= nil and d:FindFirstChild("Fragments") ~= nil
end

function Util.formatNum(n)
    local num = tonumber(n) or 0
    local s = tostring(math.floor(math.abs(num)))
    local f = s:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
    return num < 0 and ("-" .. f) or f
end

function Util.getObjectPos(obj)
    if not obj then return nil end
    local ok, pos = pcall(function()
        if obj:IsA("BasePart") then return obj.Position
        elseif obj:IsA("Model") then return obj:GetPivot().Position
        else
            local bp = obj:FindFirstChildWhichIsA("BasePart", true)
            return bp and bp.Position or nil
        end
    end)
    return ok and pos or nil
end

function Util.hasActiveEventIsland(maxDistMeters)
    local now = os.clock()
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local limit = maxDistMeters or CFG.ISLAND_LOCK_RADIUS_M
    for key, st in pairs(State.activeIslands) do
        if st and (now - st.lastSeen) <= 6 then
            if not hrp or not st.obj or not st.obj.Parent then return true, key end
            local pos = Util.getObjectPos(st.obj)
            if not pos or Util.studsToMeters((pos - hrp.Position).Magnitude) <= limit then return true, key end
        end
    end
    return false, nil
end

function Util.getDistanceText(obj)
    local targetPos = Util.getObjectPos(obj)
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if targetPos and hrp then
        return string.format(" • Khoảng cách: **%dm**", Util.studsToMeters((targetPos - hrp.Position).Magnitude))
    end
    return ""
end

function Util.getTikiDistanceMeters()
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end
    local now = os.clock()
    if not State.tikiCachedPos or (now - State.tikiLastScanAt) >= 10 then
        State.tikiLastScanAt = now
        local foundPos = nil
        local wo = Svc.Workspace:FindFirstChild("_WorldOrigin")
        local locs = wo and wo:FindFirstChild("Locations")
        if locs then
            for _, v in ipairs(locs:GetChildren()) do
                if string.lower(v.Name):find("tiki", 1, true) then foundPos = Util.getObjectPos(v); if foundPos then break end end
            end
        end
        if not foundPos then
            local mapF = Svc.Workspace:FindFirstChild("Map")
            if mapF then
                for _, v in ipairs(mapF:GetChildren()) do
                    if string.lower(v.Name):find("tiki", 1, true) then foundPos = Util.getObjectPos(v); if foundPos then break end end
                end
            end
        end
        State.tikiCachedPos = foundPos or CFG.TIKI_FALLBACK_POS
    end
    return Util.studsToMeters((State.tikiCachedPos - hrp.Position).Magnitude)
end

function Util.getTikiDistanceText()
    local d = Util.getTikiDistanceMeters()
    return d and string.format("%dm", d) or "Không rõ"
end

function Util.getMoonState()
    local sky = Svc.Lighting:FindFirstChildOfClass("Sky")
    local id = sky and tostring(sky.MoonTextureId or ""):match("%d+")
    local phase = id and CFG.MOON_MAP_8[id] or nil
    if not phase then return nil, "Không rõ", "?", false, false end
    local shortTxt = tostring(phase) .. "/8"
    local fullTxt = shortTxt
    if phase == 4 then fullTxt = "4/8 (FULL MOON)"
    elseif phase == 3 then fullTxt = "3/8 (Cận Full Moon)" end
    return phase, fullTxt, shortTxt, (phase == 4), (phase == 3)
end

function Util.getFloorDisplay()
    if State.currentFloor > 0 then
        if State.currentMaxFloor and State.currentMaxFloor >= State.currentFloor then
            return string.format("%d/%d", State.currentFloor, State.currentMaxFloor)
        end
        return tostring(State.currentFloor)
    end
    return "-"
end

function Util.getStatsText()
    local floorText = Util.getFloorDisplay()
    local _, moonText = Util.getMoonState()
    local energyLine = State.lastDungeonEnergyText ~= "" and ("\n⚡ NL Dungeon: **" .. State.lastDungeonEnergyText .. "**") or ""
    if Util.isInDungeon() then
        return string.format(
            "👤 Nhân vật: **%s**\n🗺️ Khu vực: **🏰 Dungeon**\n🏰 Dungeon: **#%d** (Màn **%s**)%s\n💰 Beli: **$%s**\n🟣 Fragments: **f%s**",
            player.Name, State.dungeonCount, floorText, energyLine, Util.formatNum(Util.getDataValue("Beli")), Util.formatNum(Util.getDataValue("Fragments"))
        )
    end
    return string.format(
        "👤 Nhân vật: **%s**\n🗺️ Khu vực: **🌊 %s**\n📍 Cách Tiki Outpost: **%s**\n🌙 Đêm: **%s**\n💰 Beli: **$%s**\n🟣 Fragments: **f%s**\n🏰 Dungeon: **%d** (Màn **%s**)%s\n🌊 Sea Beast: **%d** | 🦈 Terrorshark: **%d**",
        player.Name, Util.getSeaLabel(), Util.getTikiDistanceText(), moonText, Util.formatNum(Util.getDataValue("Beli")), Util.formatNum(Util.getDataValue("Fragments")), State.dungeonCount, floorText, energyLine, State.sbCount, State.tsCount
    )
end

function Util.updateStatus()
    if State.pingLblRef and State.pingLblRef.Parent then
        local p = Util.getPingMs()
        State.pingLblRef.Text = p > 0 and (tostring(p) .. "ms") or "--ms"
        State.pingLblRef.TextColor3 = p > 500 and Color3.fromRGB(255, 95, 95) or (p > 220 and Color3.fromRGB(255, 195, 70) or Color3.fromRGB(115, 235, 160))
    end
    if not (State.statusLblRef and State.statusLblRef.Parent) then return end
    local fTxt = "Màn " .. Util.getFloorDisplay()
    local eTxt = State.lastDungeonEnergyText ~= "" and (" • NL: " .. State.lastDungeonEnergyText) or ""
    if Util.isInDungeon() then
        State.statusLblRef.Text = string.format("Dungeon #%d (%s)%s • f%s", State.dungeonCount, fTxt, eTxt, Util.formatNum(Util.getDataValue("Fragments")))
    else
        local _, _, moonShort = Util.getMoonState()
        State.statusLblRef.Text = string.format("%s • %s • Tiki %s • SB %d • TS %d", Util.getSeaLabel(), moonShort, Util.getTikiDistanceText(), State.sbCount, State.tsCount)
    end
end

function Util.copyToClipboard(txt)
    local clip = setclipboard or toclipboard or (syn and syn.write_clipboard)
    if clip then return pcall(clip, txt) end
    return false
end

function Webhook.buildShortReason(title, desc)
    local cleanTitle = tostring(title or ""):gsub("%*%*", "")
    local cleanDesc = tostring(desc or ""):gsub("%*%*", "")
    local lower = string.lower(cleanTitle)

    local afterColon = cleanTitle:match(":%s*(.+)$")
    if afterColon then
        afterColon = afterColon:gsub("^%s+", ""):gsub("%s+$", "")
        if cleanTitle:find("nhặt trái spawn", 1, true) then return "Nhặt " .. afterColon
        elseif cleanTitle:find("kịp nhặt trái", 1, true) then return "Hụt " .. afterColon
        elseif cleanTitle:find("Trái spawn:", 1, true) then return "Spawn " .. afterColon
        elseif cleanTitle:find("trong người:", 1, true) then return "Có " .. afterColon end
    end

    if lower:find("kitsune island", 1, true) then return "Kitsune"
    elseif lower:find("mirage island", 1, true) then return "Mirage"
    elseif lower:find("prehistoric island", 1, true) then return "Prehistoric"
    elseif lower:find("frozen dimension", 1, true) then return "Frozen" end

    if lower:find("3/8", 1, true) and lower:find("full moon", 1, true) then return "Cận Full Moon 3/8"
    elseif lower:find("4/8", 1, true) or lower:find("full moon", 1, true) then return "Full Moon 4/8" end

    if cleanTitle:find("Văng game", 1, true) then
        local firstLine = cleanDesc:match("^([^\n]+)") or ""
        if firstLine:sub(1, #"⚠️") == "⚠️" then firstLine = firstLine:sub(#"⚠️" + 1) end
        firstLine = firstLine:gsub("^%s+", ""):gsub("%s+$", "")
        if string.lower(firstLine):find("security kick", 1, true) then return "Văng: Security kick"
        elseif firstLine ~= "" and #firstLine <= 45 then return "Văng: " .. firstLine end
        return "Văng game"
    end

    if cleanTitle:find("Reset", 1, true) then
        if cleanDesc:find("anti kick", 1, true) then return "Reset anti kick"
        elseif cleanDesc:find(">90km", 1, true) then return "Reset >90km"
        elseif cleanDesc:find("3000m - 5000m", 1, true) then return "Reset xa thuyền"
        elseif cleanDesc:find("chưa reset", 1, true) then return "Reset mất thuyền (>3p)"
        elseif cleanDesc:find("do mất thuyền", 1, true) then return "Reset mất thuyền"
        elseif cleanDesc:find("chủ reset", 1, true) then return "Chủ reset"
        elseif cleanDesc:find("trong Dungeon", 1, true) then
            local fl = cleanDesc:match("Màn%s*([%d/]+)")
            return fl and ("Reset Dungeon Màn " .. fl) or "Reset Dungeon"
        end
        return "Reset nhân vật"
    end

    if cleanTitle:find("năng lượng Dungeon", 1, true) then
        local eTxt = cleanDesc:match("(%d+/%d+)")
        return eTxt and ("NL Dungeon " .. eTxt) or "Thiếu NL Dungeon"
    elseif cleanTitle:find("Hoàn thành Dungeon", 1, true) then
        local n = cleanTitle:match("#(%d+)")
        return n and ("Xong Dungeon #" .. n) or "Xong Dungeon"
    elseif cleanTitle:find("Dungeon", 1, true) and cleanTitle:find("Màn", 1, true) then
        local f = cleanTitle:match("Màn%s*([%d/]+)")
        return f and ("Dungeon Màn " .. f) or "Dungeon"
    end

    if lower:find("terrorshark", 1, true) then
        local n = cleanTitle:match("#(%d+)")
        return n and ("Hạ TS #" .. n) or "Terrorshark"
    elseif lower:find("sea beast", 1, true) then
        local n = cleanTitle:match("#(%d+)")
        return n and ("Hạ SB #" .. n) or "Sea Beast"
    end

    if cleanTitle:find("Triệu Beli", 1, true) then
        local n = cleanTitle:match("(%d+)%s+Triệu")
        return n and ("Mốc " .. n .. "M Beli") or "Mốc Beli"
    elseif cleanTitle:find("Nghìn Fragments", 1, true) then
        local n = cleanTitle:match("(%d+)%s+Nghìn")
        return n and ("Mốc " .. n .. "k Frag") or "Mốc Frag"
    end

    return cleanTitle:gsub("^%[[^%]]+%]%s*", ""):gsub("^%s+", ""):gsub("%s+$", "")
end

function Webhook.send(title, desc, color, modeVal, sync, forceScope, customTag)
    if not State.active or not req or modeVal == 0 then return end
    local scope = forceScope or Util.getLocationLabel()
    local finalTitle = tostring(title)
    if not finalTitle:find("%[Dungeon%]") and not finalTitle:find("%[Sea") then
        finalTitle = "[" .. scope .. "] " .. finalTitle
    end
    local shouldTag = (modeVal == 2 and CFG.ROLE_ID ~= "")
    local shortNote = customTag or Webhook.buildShortReason(finalTitle, desc)
    local payload = {
        allowed_mentions = shouldTag and { roles = { CFG.ROLE_ID } } or { parse = {} },
        embeds = {{
            title = finalTitle,
            description = tostring(desc),
            color = color or 3447003,
            footer = { text = CFG.HUB_NAME .. " • " .. scope },
            timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
        }}
    }
    if shouldTag then
        payload.content = "<@&" .. CFG.ROLE_ID .. ">" .. (shortNote ~= "" and (" " .. shortNote) or "")
    elseif shortNote ~= "" then
        payload.content = shortNote
    end
    local function doPost()
        pcall(function()
            req({
                Url = CFG.WEBHOOK_URL,
                Method = "POST",
                Headers = { ["Content-Type"] = "application/json" },
                Body = Svc.Http:JSONEncode(payload),
            })
        end)
    end
    if sync then doPost() else task.spawn(doPost) end
end

function Boat.isOwnedByMe(boat)
    if not boat or not boat:IsA("Model") then return false end
    local owner = boat:FindFirstChild("Owner")
    if owner then
        if owner:IsA("ObjectValue") and owner.Value == player then return true end
        if owner:IsA("StringValue") and owner.Value == player.Name then return true end
    end
    local ownerAttr = boat:GetAttribute("Owner")
    if ownerAttr == player.Name or ownerAttr == player.UserId then return true end
    if boat.Name:find(player.Name, 1, true) then return true end
    return false
end

function Boat.findMine()
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local boats = Svc.Workspace:FindFirstChild("Boats")
    if hum and hum.SeatPart and boats and hum.SeatPart:IsDescendantOf(boats) then
        local cur = hum.SeatPart
        while cur and cur.Parent ~= boats do cur = cur.Parent end
        if cur then return cur end
    end
    if boats then
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local best, bestDist = nil, math.huge
        for _, b in ipairs(boats:GetChildren()) do
            if Boat.isOwnedByMe(b) then
                if hrp then
                    local p = Util.getObjectPos(b)
                    local d = p and (p - hrp.Position).Magnitude or math.huge
                    if d < bestDist then best, bestDist = b, d end
                else return b end
            end
        end
        if best then return best end
        if State.myBoat and State.myBoat.Parent == boats and Boat.isOwnedByMe(State.myBoat) then return State.myBoat end
    end
    return nil
end

function Boat.hasAlive()
    local b = Boat.findMine()
    if not b or not b.Parent then return false end
    local bh = b:FindFirstChildOfClass("Humanoid")
    return not (bh and bh.Health <= 0)
end

-- ===== MODULE: DUNGEON TRACKER =====
do
    Dungeon.VI_UPPER_MAP = {
        { "Đ", "đ" },
        { "À", "à" }, { "Á", "á" }, { "Ả", "ả" }, { "Ã", "ã" }, { "Ạ", "ạ" },
        { "Ă", "ă" }, { "Ắ", "ắ" }, { "Ằ", "ằ" }, { "Ẳ", "ẳ" }, { "Ẵ", "ẵ" }, { "Ặ", "ặ" },
        { "Â", "â" }, { "Ấ", "ấ" }, { "Ầ", "ầ" }, { "Ẩ", "ẩ" }, { "Ẫ", "ẫ" }, { "Ậ", "ậ" },
        { "È", "è" }, { "É", "é" }, { "Ẻ", "ẻ" }, { "Ẽ", "ẽ" }, { "Ẹ", "ẹ" },
        { "Ê", "ê" }, { "Ế", "ế" }, { "Ề", "ề" }, { "Ể", "ể" }, { "Ễ", "ễ" }, { "Ệ", "ệ" },
        { "Ì", "ì" }, { "Í", "í" }, { "Ỉ", "ỉ" }, { "Ĩ", "ĩ" }, { "Ị", "ị" },
        { "Ò", "ò" }, { "Ó", "ó" }, { "Ỏ", "ỏ" }, { "Õ", "õ" }, { "Ọ", "ọ" },
        { "Ô", "ô" }, { "Ố", "ố" }, { "Ồ", "ồ" }, { "Ổ", "ổ" }, { "Ỗ", "ỗ" }, { "Ộ", "ộ" },
        { "Ơ", "ơ" }, { "Ớ", "ớ" }, { "Ờ", "ờ" }, { "Ở", "ở" }, { "Ỡ", "ỡ" }, { "Ợ", "ợ" },
        { "Ù", "ù" }, { "Ú", "ú" }, { "Ủ", "ủ" }, { "Ũ", "ũ" }, { "Ụ", "ụ" },
        { "Ư", "ư" }, { "Ứ", "ứ" }, { "Ừ", "ừ" }, { "Ử", "ử" }, { "Ữ", "ữ" }, { "Ự", "ự" },
        { "Ỳ", "ỳ" }, { "Ý", "ý" }, { "Ỷ", "ỷ" }, { "Ỹ", "ỹ" }, { "Ỵ", "ỵ" },
    }
    Dungeon.FLOOR_KW = { "floor", "stage", "wave", "room", "layer", "round", "tầng", "màn", "ải", "đợt", "vòng", "phòng" }
    Dungeon.ORDINAL_KW = { "floor", "stage", "wave", "room", "layer", "round" }
    Dungeon.NAME_BAD = { "energy", "ticket", "hp", "health", "stamina", "exp", "time", "timer", "clock", "fps", "ping", "player", "member", "enemy", "mob", "kill", "boss", "reward", "beli", "frag", "money", "cost", "price", "max", "best", "high", "record", "req", "need", "cooldown", "btn", "button" }
    Dungeon.STRICT_CLEAR = { "dungeon cleared", "dungeon complete", "floor cleared", "stage cleared", "wave cleared", "room cleared", "raid cleared", "raid complete", "you cleared", "hoàn thành dungeon", "hoàn thành hầm ngục", "qua màn", "vượt ải", "vượt tầng", "next floor" }
    Dungeon.SOFT_CLEAR = { "victory", "chiến thắng", "hoàn thành" }
    Dungeon.OUT_PHRASES = { "hết năng lượng", "không đủ năng lượng", "cạn năng lượng", "hết vé", "không đủ vé", "hết lượt", "không đủ lượt", "not enough energy", "out of energy", "no energy", "insufficient energy", "need 10 energy", "requires 10 energy", "not enough ticket", "out of ticket", "no ticket", "no more ticket", "no attempts", "no charges", "not enough run", "out of run", "no runs left", "0 energy", "0 tickets", "0 lượt", "0 vé" }
    Dungeon.BLACKLIST = { "beli", "$", "fps", "ping", "tiki", "sea beast", "terrorshark", "đêm:", "bounty", "honor", "lv.", "lvl", "mastery", "giá", "price", "shop", "cooldown" }
    Dungeon.ATTR_KEYS = { floor = true, currentfloor = true, dungeonfloor = true, stage = true, currentstage = true, dungeonstage = true, wave = true, currentwave = true, dungeonwave = true, room = true, currentroom = true, dungeonroom = true, layer = true, currentlayer = true, round = true, currentround = true, dungeonround = true }
    Dungeon.BAD_SUFFIX = { s = true, sec = true, secs = true, second = true, seconds = true, min = true, mins = true, minute = true, minutes = true, h = true, hr = true, hrs = true, hour = true, hours = true, m = true, stud = true, studs = true, hp = true, dmg = true, k = true, b = true, beli = true, frag = true, frags = true, fps = true, ping = true, xp = true, exp = true, ["giây"] = true, ["phút"] = true, ["giờ"] = true }

    function Dungeon.normalizeVi(raw)
        if type(raw) ~= "string" then return "" end
        local s = (raw:gsub("<[^>]->", " ")):gsub("%s+", " ")
        s = (s:gsub("^%s+", "")):gsub("%s+$", "")
        s = string.lower(s)
        for _, pair in ipairs(Dungeon.VI_UPPER_MAP) do s = (s:gsub(pair[1], pair[2])) end
        return s
    end

    function Dungeon.normalizeForFloor(rawClean)
        return rawClean
            :gsub("–", " "):gsub("—", " "):gsub("•", " "):gsub("│", " "):gsub("｜", " "):gsub("：", " ")
            :gsub("màn chơi", "màn"):gsub("màn số", "màn"):gsub("tầng số", "tầng")
            :gsub("ải số", "ải"):gsub("vòng số", "vòng"):gsub("đợt số", "đợt"):gsub("phòng số", "phòng")
            :gsub("floor%s*no%.?", "floor"):gsub("stage%s*no%.?", "stage")
            :gsub("wave%s*no%.?", "wave"):gsub("room%s*no%.?", "room"):gsub("%s+", " ")
    end

    function Dungeon.isVisible(obj)
        local cur = obj
        for _ = 1, 14 do
            if not cur or cur == game then break end
            if cur:IsA("ScreenGui") then return cur.Enabled ~= false
            elseif cur:IsA("GuiObject") and cur.Visible == false then return false end
            cur = cur.Parent
        end
        return true
    end

    function Dungeon.notifyOutOfEnergy(reason, energyVal, maxVal)
        if not State.active then return end
        local now = os.clock()
        if (now - State.lastEnergyAlert) < 45 then return end
        State.lastEnergyAlert = now
        if game.PlaceId ~= CFG.DUNGEON_PLACE_ID then State.inDungeonSession = false end
        Util.updateStatus()
        local extra = ""
        if energyVal ~= nil and maxVal ~= nil then
            extra = string.format(" (còn **%d/%d**, cần tối thiểu **%d**)", energyVal, maxVal, CFG.DUNGEON_ENERGY_COST)
        elseif energyVal ~= nil then
            extra = string.format(" (còn **%d**, cần tối thiểu **%d**)", energyVal, CFG.DUNGEON_ENERGY_COST)
        end
        Webhook.send("[Dungeon] ⚡ Không đủ năng lượng Dungeon!", "⚠️ " .. tostring(reason or "Thiếu năng lượng đi Dungeon") .. extra .. "\n" .. Util.getStatsText(), 15105570, Mode.DungeonEnergy, false, "Dungeon")
    end

    function Dungeon.notifyCleared(reason)
        if not State.active then return end
        local now = os.clock()
        if (now - State.lastDungeonClearAt) < 15 then return end
        State.lastDungeonClearAt = now
        if State.dungeonCount == 0 then State.dungeonCount = 1 end
        Util.updateStatus()
        Webhook.send(string.format("[Dungeon] ✅ Qua / Hoàn thành Dungeon #%d!", State.dungeonCount), "📌 " .. tostring(reason or "Đã qua màn Dungeon") .. "\n" .. Util.getStatsText(), 5763719, Mode.DungeonFloor, false, "Dungeon")
    end

    function Dungeon.updateFloor(floorNum, maxNum)
        floorNum = tonumber(floorNum) or 0
        maxNum = maxNum and tonumber(maxNum) or nil
        if floorNum < 1 or floorNum > 100 then return end
        if maxNum and (maxNum < floorNum or maxNum > 200) then maxNum = nil end
        local now = os.clock()
        if floorNum == State.currentFloor then
            if maxNum ~= nil and maxNum ~= State.currentMaxFloor then State.currentMaxFloor = maxNum; Util.updateStatus() end
            return
        end
        if not State.inDungeonSession then State.dungeonCount = State.dungeonCount + 1; State.inDungeonSession = true
        elseif floorNum == 1 and State.currentFloor > 1 and (now - State.lastDungeonFloorAt) > 15 then State.dungeonCount = State.dungeonCount + 1
        elseif State.dungeonCount == 0 then State.dungeonCount = 1 end
        State.currentFloor, State.currentMaxFloor, State.lastDungeonFloorAt = floorNum, maxNum, now
        Util.resetBoatTimers(); Util.updateStatus()
        Webhook.send(string.format("[Dungeon] 🏰 Dungeon #%d • Màn %s", State.dungeonCount, Util.getFloorDisplay()), Util.getStatsText(), 3447003, Mode.DungeonFloor, false, "Dungeon")
    end

    function Dungeon.isFloorObjName(name)
        local n = Dungeon.normalizeVi(tostring(name or ""))
        if n == "" then return false end
        for _, bad in ipairs(Dungeon.NAME_BAD) do if n:find(bad, 1, true) then return false end end
        for _, kw in ipairs(Dungeon.FLOOR_KW) do if n:find(kw, 1, true) then return true end end
        return false
    end

    function Dungeon.extractFloor(obj, rawClean, allowKeyword, allowBare)
        local s = Dungeon.normalizeForFloor(rawClean)
        if s == "" then return nil, nil end
        if allowKeyword then
            for _, kw in ipairs(Dungeon.FLOOR_KW) do
                local searchFrom = 1
                while true do
                    local sIdx, eIdx = s:find(kw, searchFrom, true)
                    if not sIdx then break end
                    local leftOk = (sIdx <= 1) or (s:sub(sIdx - 1, sIdx - 1):match("^[%s%p]$") ~= nil)
                    if leftOk then
                        local afterKw = s:sub(eIdx + 1)
                        local nStr, numEnd = afterKw:match("^[%s:#%-%.|]*(%d+)()")
                        if nStr then
                            local cur = tonumber(nStr)
                            local tail = afterKw:sub(numEnd)
                            local badSfx = false
                            if tail:match("^%s*[%%$]") then badSfx = true
                            else
                                local after = tail:match("^%s*([^%s%d%p]+)")
                                if after and Dungeon.BAD_SUFFIX[after] then badSfx = true end
                            end
                            if cur and cur >= 1 and cur <= 100 and not badSfx then
                                local maxStr = tail:match("^%s*/%s*(%d+)") or tail:match("^%s*of%s*(%d+)") or tail:match("^%s*trên%s*(%d+)")
                                local maxN = maxStr and tonumber(maxStr) or nil
                                if maxN and (maxN < cur or maxN > 200) then maxN = nil end
                                return cur, maxN
                            end
                        end
                    end
                    searchFrom = eIdx + 1
                end
            end
            for _, kw in ipairs(Dungeon.ORDINAL_KW) do
                local numStr = s:match("(%d+)%s*st%s+" .. kw) or s:match("(%d+)%s*nd%s+" .. kw) or s:match("(%d+)%s*rd%s+" .. kw) or s:match("(%d+)%s*th%s+" .. kw)
                if numStr then
                    local cur = tonumber(numStr)
                    if cur and cur >= 1 and cur <= 100 then return cur, nil end
                end
            end
        end
        if allowBare and obj then
            local a, b = s:match("^%s*(%d+)%s*/%s*(%d+)%s*$")
            local solo = (not a) and s:match("^%s*(%d+)%s*$") or nil
            if a or solo then
                local cur = tonumber(a or solo)
                local maxN = b and tonumber(b) or nil
                if cur and cur >= 1 and cur <= 100 and (not maxN or (maxN >= cur and maxN <= 200)) then
                    if Dungeon.isFloorObjName(obj.Name) then return cur, maxN end
                    if obj.Parent then
                        for _, sib in ipairs(obj.Parent:GetChildren()) do
                            if sib ~= obj and (sib:IsA("TextLabel") or sib:IsA("TextButton")) then
                                local okS, stxt = pcall(function()
                                    local ct = sib.ContentText
                                    return (ct and ct ~= "") and ct or sib.Text
                                end)
                                if okS and type(stxt) == "string" and #stxt <= 24 then
                                    local sc = Dungeon.normalizeForFloor(Dungeon.normalizeVi(stxt)):gsub("[%s:#%-%.|]+", "")
                                    for _, kw in ipairs(Dungeon.FLOOR_KW) do if sc == kw then return cur, maxN end end
                                end
                            end
                        end
                    end
                end
            end
        end
        return nil, nil
    end

    function Dungeon.parseGuiObj(obj)
        if not State.active or not obj or not obj.Parent or not Dungeon.isVisible(obj) then return end
        local okTxt, raw = pcall(function()
            local ct = obj.ContentText
            return (ct and ct ~= "") and ct or obj.Text
        end)
        if not okTxt or type(raw) ~= "string" or raw == "" or #raw > 180 then return end
        local clean = Dungeon.normalizeVi(raw)
        if clean == "" then return end

        local isDungeonCtx, isBannerCtx, isCombatBar = false, false, false
        local cur = obj
        for _ = 1, 10 do
            if not cur or cur == game then break end
            local n = Dungeon.normalizeVi(cur.Name)
            if n:find("dungeon", 1, true) or n:find("raid", 1, true) or n:find("rift", 1, true) or n:find("tower", 1, true) or n:find("trial", 1, true) or n:find("hamnguc", 1, true) or n:find("hầm ngục", 1, true) or n:find("floor", 1, true) or n:find("stage", 1, true) or n:find("wave", 1, true) then isDungeonCtx = true end
            if n:find("notif", 1, true) or n:find("toast", 1, true) or n:find("banner", 1, true) or n:find("alert", 1, true) or n:find("popup", 1, true) or n:find("announce", 1, true) or n:find("message", 1, true) or n:find("warning", 1, true) or n:find("reward", 1, true) then isBannerCtx = true end
            if n:find("stamina", 1, true) or n:find("health", 1, true) or n:find("energybar", 1, true) or n:find("hpbar", 1, true) or n:find("expbar", 1, true) then isCombatBar = true end
            cur = cur.Parent
        end
        if isDungeonCtx then State.dungeonUiSeen = true end

        local hasDungeonWord = clean:find("dungeon", 1, true) ~= nil or clean:find("hầm ngục", 1, true) ~= nil or clean:find("raid", 1, true) ~= nil
        local hasEnergyWord = clean:find("energy", 1, true) ~= nil or clean:find("năng lượng", 1, true) ~= nil or clean:find("ticket", 1, true) ~= nil or clean:find("vé", 1, true) ~= nil
        local looksBlacklisted = false
        for _, bad in ipairs(Dungeon.BLACKLIST) do if clean:find(bad, 1, true) then looksBlacklisted = true break end end

        local matchedFloorNow = false
        local allowKwFloor = (Util.isInDungeon() or isDungeonCtx or isBannerCtx or hasDungeonWord or #clean <= 40) and (not looksBlacklisted or Util.isInDungeon() or isDungeonCtx or hasDungeonWord)
        local allowBareFloor = (Util.isInDungeon() or isDungeonCtx) and not isCombatBar and not hasEnergyWord and not looksBlacklisted
        if allowKwFloor or allowBareFloor then
            local fNum, fMax = Dungeon.extractFloor(obj, clean, allowKwFloor, allowBareFloor)
            if fNum then matchedFloorNow = true; Dungeon.updateFloor(fNum, fMax) end
        end

        if isDungeonCtx or isBannerCtx or hasDungeonWord or Util.isInDungeon() then
            for _, phrase in ipairs(Dungeon.OUT_PHRASES) do
                if clean:find(phrase, 1, true) then Dungeon.notifyOutOfEnergy(raw, State.lastDungeonEnergyNum, 50) return end
            end
            for _, phrase in ipairs(Dungeon.STRICT_CLEAR) do
                if clean:find(phrase, 1, true) then Dungeon.notifyCleared(raw) return end
            end
            if Util.isInDungeon() and (isBannerCtx or isDungeonCtx or hasDungeonWord) then
                for _, phrase in ipairs(Dungeon.SOFT_CLEAR) do
                    if clean:find(phrase, 1, true) then Dungeon.notifyCleared(raw) return end
                end
            end
        end

        if not matchedFloorNow and not isCombatBar and not Dungeon.isFloorObjName(obj.Name) then
            local skipE = clean:find("player", 1, true) ~= nil or clean:find("member", 1, true) ~= nil or clean:find("enemy", 1, true) ~= nil or clean:find("mob", 1, true) ~= nil or clean:find("kill", 1, true) ~= nil or clean:find("boss", 1, true) ~= nil or clean:find("hp", 1, true) ~= nil or clean:find("stamina", 1, true) ~= nil
            if not skipE then
                local a, b = clean:match("(%d+)%s*/%s*(%d+)")
                if a and b then
                    local curN, maxN = tonumber(a), tonumber(b)
                    local isFiftyScale = (maxN == 50)
                    if curN and maxN and maxN >= 1 and maxN <= 500 and (hasEnergyWord or isFiftyScale) then
                        local labelKey = obj:GetFullName()
                        local prev = State.lastDungeonEnergyPrev[labelKey]
                        State.lastDungeonEnergyPrev[labelKey], State.lastDungeonEnergyNum = curN, curN
                        State.lastDungeonEnergyText = string.format("%d/%d", curN, maxN)
                        local minNeed = isFiftyScale and CFG.DUNGEON_ENERGY_COST or 1
                        if curN < minNeed and (prev == nil or prev >= minNeed) then Dungeon.notifyOutOfEnergy(raw, curN, maxN) return end
                    end
                end
            end
        end
    end

    function Dungeon.scanAttributes()
        if not Util.isInDungeon() then return end
        for _, root in ipairs({ player, Svc.Workspace, Svc.RS }) do
            pcall(function()
                for k, v in pairs(root:GetAttributes()) do
                    local key = string.lower(tostring(k)):gsub("[%s_%-]", "")
                    if Dungeon.ATTR_KEYS[key] then
                        if type(v) == "number" then Dungeon.updateFloor(math.floor(v), nil)
                        elseif type(v) == "string" then
                            local fNum, fMax = Dungeon.extractFloor(nil, Dungeon.normalizeVi(v), true, false)
                            if fNum then Dungeon.updateFloor(fNum, fMax) end
                        end
                    end
                end
            end)
            pcall(function()
                for _, child in ipairs(root:GetChildren()) do
                    if child.Name ~= "Data" and (child:IsA("IntValue") or child:IsA("NumberValue") or child:IsA("StringValue")) then
                        local key = string.lower(child.Name):gsub("[%s_%-]", "")
                        if Dungeon.ATTR_KEYS[key] then
                            if child:IsA("StringValue") then
                                local fNum, fMax = Dungeon.extractFloor(nil, Dungeon.normalizeVi(child.Value), true, false)
                                if fNum then Dungeon.updateFloor(fNum, fMax) end
                            else Dungeon.updateFloor(math.floor(tonumber(child.Value) or 0), nil) end
                        end
                    end
                end
            end)
        end
    end

    function Dungeon.scanNow(force)
        if not State.active or (not force and not Util.isInDungeon()) then return end
        Dungeon.scanAttributes()
        for obj in pairs(State.textConns) do if obj and obj.Parent then pcall(Dungeon.parseGuiObj, obj) end end
    end

    function Dungeon.watchText(obj)
        if not State.active or not obj or State.textConns[obj] or not (obj:IsA("TextLabel") or obj:IsA("TextButton")) then return end
        if State.guiRef and obj:IsDescendantOf(State.guiRef) then return end
        local okSkip, shouldSkip = pcall(function()
            return obj:FindFirstAncestor("ExperienceChat") ~= nil or obj:FindFirstAncestor("BubbleChat") ~= nil or obj:FindFirstAncestor("UsagiHub_Gui") ~= nil or obj:FindFirstAncestor("dnt86210_HubGui") ~= nil or obj:FindFirstAncestor("PlayerList") ~= nil
        end)
        if okSkip and shouldSkip then return end
        pcall(Dungeon.parseGuiObj, obj)
        local c1 = obj:GetPropertyChangedSignal("Text"):Connect(function() if State.active then pcall(Dungeon.parseGuiObj, obj) end end)
        local c2 = obj:GetPropertyChangedSignal("Visible"):Connect(function() if State.active and obj.Visible then pcall(Dungeon.parseGuiObj, obj) end end)
        local c3 = obj.AncestryChanged:Connect(function(_, p) if not p then Util.clearTextObj(obj) end end)
        State.textConns[obj] = { c1, c2, c3 }
    end
end

-- ===== MODERN CARD UI (488 x 350) =====
do
    pcall(function()
        for _, container in ipairs({ (gethui and gethui()) or nil, Svc.CoreGui, player:FindFirstChild("PlayerGui") }) do
            if container then
                pcall(function()
                    for _, guiName in ipairs({ "UsagiHub_Gui", "dnt86210_HubGui" }) do
                        local old = container:FindFirstChild(guiName)
                        if old then old:Destroy() end
                    end
                end)
            end
        end

        local function makeRainbowSeq()
            return ColorSequence.new({
                ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 75, 110)),
                ColorSequenceKeypoint.new(0.25, Color3.fromRGB(255, 185, 65)),
                ColorSequenceKeypoint.new(0.50, Color3.fromRGB(60, 235, 165)),
                ColorSequenceKeypoint.new(0.75, Color3.fromRGB(70, 175, 255)),
                ColorSequenceKeypoint.new(1.00, Color3.fromRGB(165, 95, 255)),
            })
        end

        local function attachDraggable(obj, onTap)
            local dragging, moved, dragInput, startPos, startObjPos = false, false, nil, nil, nil
            Util.trackConn(obj.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    dragging, moved, dragInput, startPos, startObjPos = true, false, input, input.Position, obj.Position
                end
            end))
            Util.trackConn(Svc.UIS.InputChanged:Connect(function(input)
                if not dragging or not State.active then return end
                if input == dragInput or input.UserInputType == Enum.UserInputType.MouseMovement then
                    local delta = input.Position - startPos
                    if delta.Magnitude > 8 then moved = true end
                    if moved then
                        obj.Position = UDim2.new(startObjPos.X.Scale, startObjPos.X.Offset + delta.X, startObjPos.Y.Scale, startObjPos.Y.Offset + delta.Y)
                    end
                end
            end))
            Util.trackConn(Svc.UIS.InputEnded:Connect(function(input)
                if input == dragInput then
                    local wasTap = not moved
                    dragging, dragInput = false, nil
                    if wasTap and onTap then onTap() end
                end
            end))
        end

        local parent = (gethui and gethui()) or Svc.CoreGui
        local gui = Instance.new("ScreenGui")
        gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset, gui.DisplayOrder, gui.ZIndexBehavior = "UsagiHub_Gui", false, true, 999, Enum.ZIndexBehavior.Sibling
        if not pcall(function() gui.Parent = parent end) or not gui.Parent then gui.Parent = player:WaitForChild("PlayerGui") end
        State.guiRef = gui

        local logoBtn = Instance.new("ImageButton")
        logoBtn.Name, logoBtn.AnchorPoint, logoBtn.Size, logoBtn.Position = "ToggleLogo", Vector2.new(0.5, 0.5), UDim2.new(0, 46, 0, 46), UDim2.new(0.055, 0, 0.22, 0)
        logoBtn.BackgroundColor3, logoBtn.BorderSizePixel, logoBtn.AutoButtonColor, logoBtn.ZIndex, logoBtn.Parent = Color3.fromRGB(16, 18, 28), 0, false, 10, gui
        Instance.new("UICorner", logoBtn).CornerRadius = UDim.new(1, 0)
        local logoScale = Instance.new("UIScale", logoBtn)
        local logoStroke = Instance.new("UIStroke", logoBtn)
        logoStroke.Thickness, logoStroke.Color = 2.4, Color3.new(1, 1, 1)
        local logoGrad = Instance.new("UIGradient", logoStroke)
        logoGrad.Color = makeRainbowSeq()

        local fallbackLbl = Instance.new("TextLabel", logoBtn)
        fallbackLbl.Size, fallbackLbl.BackgroundTransparency, fallbackLbl.Text, fallbackLbl.TextColor3, fallbackLbl.Font, fallbackLbl.TextSize, fallbackLbl.ZIndex = UDim2.new(1, 0, 1, 0), 1, "Usagi\nHub", Color3.new(1, 1, 1), Enum.Font.GothamBlack, 9, 11

        task.spawn(function()
            local loaded = false
            local customAsset = getcustomasset or getsynasset
            if customAsset and writefile and req then
                local ok, res = pcall(function() return req({ Url = CFG.LOGO_URL, Method = "GET" }) end)
                local body = ok and res and (res.Body or res.body)
                if body and #body > 0 and pcall(function() writefile(CFG.LOGO_FILE, body) end) then
                    local got, asset = pcall(customAsset, CFG.LOGO_FILE)
                    if got and asset and asset ~= "" and State.active and logoBtn.Parent then
                        logoBtn.Image, logoBtn.ScaleType, loaded = asset, Enum.ScaleType.Crop, true
                    end
                end
            end
            if not loaded and CFG.LOGO_IMAGE_ID ~= "" and State.active and logoBtn.Parent then
                logoBtn.Image, logoBtn.ScaleType, loaded = CFG.LOGO_IMAGE_ID, Enum.ScaleType.Crop, true
            end
            if loaded and State.active and fallbackLbl.Parent then fallbackLbl.Visible = false end
        end)

        local menu = Instance.new("Frame")
        menu.Name, menu.AnchorPoint, menu.Size, menu.Position = "MainMenu", Vector2.new(0.5, 0.5), UDim2.new(0, 488, 0, 350), UDim2.new(0.5, 0, 0.5, 0)
        menu.BackgroundColor3, menu.BorderSizePixel, menu.Visible, menu.ClipsDescendants, menu.ZIndex, menu.Parent = CFG.THEMES[1].bg, 0, false, true, 2, gui
        Instance.new("UICorner", menu).CornerRadius = UDim.new(0, 14)
        local menuScale = Instance.new("UIScale", menu)
        local menuStroke = Instance.new("UIStroke", menu)
        menuStroke.Thickness, menuStroke.Color = 2, Color3.new(1, 1, 1)
        local menuGrad = Instance.new("UIGradient", menuStroke)
        menuGrad.Color = makeRainbowSeq()

        local rot = 0
        Util.trackConn(Svc.Run.RenderStepped:Connect(function(dt)
            if not State.active then return end
            rot = (rot + dt * 110) % 360
            logoGrad.Rotation = rot
            if menu.Visible then menuGrad.Rotation = rot end
        end))

        local topBar = Instance.new("Frame", menu)
        topBar.Size, topBar.Position, topBar.BackgroundTransparency = UDim2.new(1, -24, 0, 36), UDim2.new(0, 12, 0, 10), 1
        attachDraggable(topBar)
        attachDraggable(logoBtn, function() menu.Visible = not menu.Visible end)

        local liveDot = Instance.new("Frame", topBar)
        liveDot.Size, liveDot.Position, liveDot.BackgroundColor3, liveDot.BorderSizePixel = UDim2.new(0, 8, 0, 8), UDim2.new(0, 0, 0.5, -4), Color3.fromRGB(65, 235, 145), 0
        Instance.new("UICorner", liveDot).CornerRadius = UDim.new(1, 0)

        local title = Instance.new("TextLabel", topBar)
        title.Size, title.Position, title.BackgroundTransparency, title.Text, title.TextColor3, title.Font, title.TextSize, title.TextXAlignment = UDim2.new(0, 82, 1, 0), UDim2.new(0, 14, 0, 0), 1, CFG.HUB_NAME, Color3.new(1, 1, 1), Enum.Font.GothamBlack, 14, Enum.TextXAlignment.Left

        local tabBar = Instance.new("Frame", topBar)
        tabBar.Size, tabBar.Position, tabBar.BackgroundColor3, tabBar.BorderSizePixel = UDim2.new(0, 326, 0, 28), UDim2.new(0, 96, 0.5, -14), Color3.fromRGB(18, 21, 32), 0
        Instance.new("UICorner", tabBar).CornerRadius = UDim.new(0, 8)
        local tabBarStroke = Instance.new("UIStroke", tabBar)
        tabBarStroke.Thickness, tabBarStroke.Color = 1, CFG.THEMES[1].stroke

        local closeBtn = Instance.new("TextButton", topBar)
        closeBtn.AnchorPoint, closeBtn.Size, closeBtn.Position, closeBtn.BackgroundColor3, closeBtn.Text, closeBtn.TextColor3, closeBtn.Font, closeBtn.TextSize = Vector2.new(1, 0.5), UDim2.new(0, 28, 0, 28), UDim2.new(1, 0, 0.5, 0), Color3.fromRGB(38, 43, 60), "×", Color3.fromRGB(220, 225, 240), Enum.Font.GothamBold, 16
        Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 8)

        local dividerTop = Instance.new("Frame", menu)
        dividerTop.Size, dividerTop.Position, dividerTop.BackgroundColor3, dividerTop.BorderSizePixel = UDim2.new(1, -24, 0, 1), UDim2.new(0, 12, 0, 52), CFG.THEMES[1].stroke, 0

        local hint = Instance.new("TextLabel", menu)
        hint.Size, hint.Position, hint.BackgroundTransparency, hint.Text, hint.TextColor3, hint.Font, hint.TextSize, hint.TextXAlignment = UDim2.new(1, -24, 0, 14), UDim2.new(0, 12, 0, 58), 1, "Chế độ: OFF  →  NOTI (gọn, không tag)  →  TAG Role (@ping)", Color3.fromRGB(145, 158, 192), Enum.Font.Gotham, 9, Enum.TextXAlignment.Left

        local pages, tabBtns, triUpdaters, cardFrames, cardStrokes, accentBadges = {}, {}, {}, {}, {}, {}
        local function createPage(name)
            local p = Instance.new("ScrollingFrame", menu)
            p.Name, p.Size, p.Position, p.BackgroundTransparency, p.BorderSizePixel, p.ScrollBarThickness, p.CanvasSize, p.AutomaticCanvasSize, p.Visible = name, UDim2.new(1, -24, 1, -128), UDim2.new(0, 12, 0, 78), 1, 0, 3, UDim2.new(0, 0, 0, 0), Enum.AutomaticSize.Y, false
            Instance.new("UIPadding", p).PaddingRight = UDim.new(0, 6)
            local grid = Instance.new("UIGridLayout", p)
            grid.CellSize, grid.CellPadding, grid.SortOrder = UDim2.new(0.492, -3, 0, 44), UDim2.new(0, 8, 0, 8), Enum.SortOrder.LayoutOrder
            pages[name] = p
            return p
        end

        local pageSea, pageDungeon, pageFruit, pageSetting = createPage("Sea"), createPage("Dungeon"), createPage("Fruit"), createPage("Setting")

        local function applyModeStyle(btn, st, badge, dot, m)
            local th = CFG.THEMES[Settings.themeIdx] or CFG.THEMES[1]
            if m == 0 then
                btn.BackgroundColor3, st.Color, badge.BackgroundColor3, badge.Text, dot.BackgroundColor3 = th.card, th.stroke, Color3.fromRGB(62, 68, 86), "OFF", Color3.fromRGB(98, 106, 128)
            elseif m == 1 then
                btn.BackgroundColor3, st.Color, badge.BackgroundColor3, badge.Text, dot.BackgroundColor3 = Color3.fromRGB(20, 40, 68), Color3.fromRGB(48, 118, 210), Color3.fromRGB(46, 128, 238), "NOTI", Color3.fromRGB(78, 178, 255)
            else
                btn.BackgroundColor3, st.Color, badge.BackgroundColor3, badge.Text, dot.BackgroundColor3 = Color3.fromRGB(54, 34, 20), Color3.fromRGB(215, 130, 38), Color3.fromRGB(240, 145, 38), "TAG", Color3.fromRGB(255, 185, 65)
            end
        end

        local function makeTriBtn(parentFrame, labelText, key, order)
            local btn = Instance.new("TextButton", parentFrame)
            btn.LayoutOrder, btn.AutoButtonColor, btn.Text = order, false, ""
            Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)
            local st = Instance.new("UIStroke", btn)
            st.Thickness = 1
            local dot = Instance.new("Frame", btn)
            dot.Size, dot.Position, dot.BorderSizePixel = UDim2.new(0, 7, 0, 7), UDim2.new(0, 10, 0.5, -3), 0
            Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
            local lbl = Instance.new("TextLabel", btn)
            lbl.Size, lbl.Position, lbl.BackgroundTransparency = UDim2.new(1, -76, 1, 0), UDim2.new(0, 23, 0, 0), 1
            lbl.Text, lbl.TextColor3, lbl.Font, lbl.TextSize, lbl.TextXAlignment, lbl.TextTruncate = labelText, Color3.fromRGB(242, 245, 255), Enum.Font.GothamBold, 10, Enum.TextXAlignment.Left, Enum.TextTruncate.AtEnd
            local badge = Instance.new("TextLabel", btn)
            badge.Size, badge.Position, badge.TextColor3, badge.Font, badge.TextSize = UDim2.new(0, 44, 0, 22), UDim2.new(1, -52, 0.5, -11), Color3.new(1, 1, 1), Enum.Font.GothamBlack, 10
            Instance.new("UICorner", badge).CornerRadius = UDim.new(0, 6)
            applyModeStyle(btn, st, badge, dot, Mode[key])
            table.insert(triUpdaters, function() applyModeStyle(btn, st, badge, dot, Mode[key]) end)
            btn.MouseButton1Click:Connect(function()
                Mode[key] = (Mode[key] + 1) % 3
                applyModeStyle(btn, st, badge, dot, Mode[key])
                Util.saveConfig()
            end)
        end

        local function makeActionBtn(parentFrame, labelText, initVal, order, onClick)
            local th = CFG.THEMES[Settings.themeIdx] or CFG.THEMES[1]
            local btn = Instance.new("TextButton", parentFrame)
            btn.LayoutOrder, btn.BackgroundColor3, btn.AutoButtonColor, btn.Text = order, th.card, false, ""
            Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)
            local st = Instance.new("UIStroke", btn)
            st.Thickness, st.Color = 1, th.stroke
            table.insert(cardFrames, btn); table.insert(cardStrokes, st)
            local lbl = Instance.new("TextLabel", btn)
            lbl.Size, lbl.Position, lbl.BackgroundTransparency = UDim2.new(1, -90, 1, 0), UDim2.new(0, 11, 0, 0), 1
            lbl.Text, lbl.TextColor3, lbl.Font, lbl.TextSize, lbl.TextXAlignment, lbl.TextTruncate = labelText, Color3.fromRGB(242, 245, 255), Enum.Font.GothamBold, 9, Enum.TextXAlignment.Left, Enum.TextTruncate.AtEnd
            local valLbl = Instance.new("TextLabel", btn)
            valLbl.Size, valLbl.Position, valLbl.BackgroundColor3, valLbl.Text, valLbl.TextColor3, valLbl.Font, valLbl.TextSize = UDim2.new(0, 72, 0, 22), UDim2.new(1, -80, 0.5, -11), th.accent, initVal, Color3.new(1, 1, 1), Enum.Font.GothamBlack, 9
            Instance.new("UICorner", valLbl).CornerRadius = UDim.new(0, 6)
            btn.MouseButton1Click:Connect(function() onClick(btn, valLbl) end)
            return valLbl
        end

        makeTriBtn(pageSea, "Hạ Sea Beast / Terrorshark", "Kill", 1)
        makeTriBtn(pageSea, "Đảo sự kiện & Full Moon", "Island", 2)
        makeTriBtn(pageSea, "Mốc 2 Triệu / 4 Nghìn", "Milestone", 3)
        makeTriBtn(pageSea, "Văng game", "Disconnect", 4)
        makeTriBtn(pageSea, "Reset nhân vật (lý do)", "Reset", 5)

        makeTriBtn(pageDungeon, "Qua màn / Xong Dungeon", "DungeonFloor", 1)
        makeTriBtn(pageDungeon, "Thiếu năng lượng (<10/50)", "DungeonEnergy", 2)

        makeTriBtn(pageFruit, "Trái dư / random", "FruitHeld", 1)
        makeTriBtn(pageFruit, "Trái spawn map", "FruitSpawn", 2)

        local toggleBadges = {}
        local function makeToggle(p, text, settingKey, order, onToggle)
            toggleBadges[settingKey] = makeActionBtn(p, text, Settings[settingKey] and "BẬT" or "TẮT", order, function(_, v)
                Settings[settingKey] = not Settings[settingKey]
                v.Text = Settings[settingKey] and "BẬT" or "TẮT"
                v.BackgroundColor3 = Settings[settingKey] and Color3.fromRGB(40, 175, 102) or Color3.fromRGB(132, 52, 62)
                if onToggle then onToggle(Settings[settingKey]) end
                Util.saveConfig()
            end)
        end

        makeToggle(pageFruit, "Tự nhặt trái spawn", "autoGrabFruit", 3, function(on) if not on then Util.cleanupGrabState(); State.isGrabbingFruit = false end end)
        table.insert(accentBadges, makeActionBtn(pageFruit, "Tốc độ bay nhặt", tostring(CFG.GRAB_SPEEDS[Settings.grabSpeedIdx] or 220) .. " st/s", 4, function(_, v)
            Settings.grabSpeedIdx = (Settings.grabSpeedIdx % #CFG.GRAB_SPEEDS) + 1
            v.Text = tostring(CFG.GRAB_SPEEDS[Settings.grabSpeedIdx]) .. " st/s"
            Util.saveConfig()
        end))

        makeToggle(pageSetting, "Auto Execute Rejoin", "autoExecute", 1, function(on) if on then Util.setupQueueOnTeleport() end end)
        table.insert(accentBadges, makeActionBtn(pageSetting, "Màu giao diện", (CFG.THEMES[Settings.themeIdx] or CFG.THEMES[1]).name, 2, function(_, v)
            Settings.themeIdx = (Settings.themeIdx % #CFG.THEMES) + 1
            v.Text = CFG.THEMES[Settings.themeIdx].name
            if State.applyVisualsRef then State.applyVisualsRef() end
            Util.saveConfig()
        end))
        table.insert(accentBadges, makeActionBtn(pageSetting, "Độ to / nhỏ UI", string.format("%.0f%%", (CFG.SCALES[Settings.scaleIdx] or 1) * 100), 3, function(_, v)
            Settings.scaleIdx = (Settings.scaleIdx % #CFG.SCALES) + 1
            v.Text = string.format("%.0f%%", CFG.SCALES[Settings.scaleIdx] * 100)
            if State.applyVisualsRef then State.applyVisualsRef() end
            Util.saveConfig()
        end))
        table.insert(accentBadges, makeActionBtn(pageSetting, "Link SVV (Copy)", "COPY", 4, function(_, v)
            local now = os.clock()
            if (now - State.lastCopyClick) < 2 then return end
            State.lastCopyClick = now
            local ok = Util.copyToClipboard(CFG.PRIVATE_SERVER_LINK)
            v.Text, v.BackgroundColor3 = ok and "ĐÃ COPY" or "LỖI CLIP", ok and Color3.fromRGB(40, 175, 102) or Color3.fromRGB(185, 65, 55)
            Webhook.send("🔗 Link Private Server", "Link SVV: " .. CFG.PRIVATE_SERVER_LINK .. "\n" .. Util.getStatsText(), 3447003, 1, false, nil, "Link Private Server")
            task.delay(1.8, function() if State.active and v.Parent then v.Text, v.BackgroundColor3 = "COPY", (CFG.THEMES[Settings.themeIdx] or CFG.THEMES[1]).accent end end)
        end))
        makeToggle(pageSetting, "Chống giật & Anti-Kick", "antiRubberReset", 5, function(on) if not on then Util.resetRubberTimer(); table.clear(State.posHistory) end end)
        makeToggle(pageSetting, "Mất thuyền 3p tự Reset", "lostBoatAutoReset", 6, function(on) if not on then State.boatLostAt = nil end end)
        makeToggle(pageSetting, "Xa thuyền 3k-5k Reset", "farBoatAutoReset", 7, function(on) if not on then State.farBoatSince = nil end end)
        makeToggle(pageSetting, "Quá 90km tự Reset", "maxTikiAutoReset", 8, function() State.maxTikiSince = nil end)
        makeToggle(pageSetting, "Chống Idle Kick (AFK)", "antiAfk", 9)
        makeToggle(pageSetting, "ESP Thuyền của tôi", "espBoat", 10)
        makeToggle(pageSetting, "ESP Đảo sự kiện biển", "espIsland", 11)
        makeToggle(pageSetting, "ESP Trái ác quỷ", "espFruit", 12)

        local dividerBot = Instance.new("Frame", menu)
        dividerBot.Size, dividerBot.Position, dividerBot.BackgroundColor3, dividerBot.BorderSizePixel = UDim2.new(1, -24, 0, 1), UDim2.new(0, 12, 1, -46), CFG.THEMES[1].stroke, 0

        local footer = Instance.new("Frame", menu)
        footer.Size, footer.Position, footer.BackgroundTransparency = UDim2.new(1, -24, 0, 32), UDim2.new(0, 12, 1, -40), 1

        local statusLbl = Instance.new("TextLabel", footer)
        statusLbl.Size, statusLbl.BackgroundTransparency, statusLbl.TextColor3, statusLbl.Font, statusLbl.TextSize, statusLbl.TextXAlignment, statusLbl.TextTruncate = UDim2.new(0.56, -4, 1, 0), 1, Color3.fromRGB(205, 218, 240), Enum.Font.GothamBold, 9, Enum.TextXAlignment.Left, Enum.TextTruncate.AtEnd
        State.statusLblRef = statusLbl

        local pingBadge = Instance.new("TextLabel", footer)
        pingBadge.Size, pingBadge.Position, pingBadge.BackgroundColor3, pingBadge.TextColor3, pingBadge.Font, pingBadge.TextSize, pingBadge.Text = UDim2.new(0.12, -4, 0, 24), UDim2.new(0.56, 0, 0.5, -12), Color3.fromRGB(22, 26, 38), Color3.fromRGB(115, 235, 160), Enum.Font.GothamBlack, 9, "--ms"
        Instance.new("UICorner", pingBadge).CornerRadius = UDim.new(0, 6)
        State.pingLblRef = pingBadge

        local checkBtn = Instance.new("TextButton", footer)
        checkBtn.Size, checkBtn.Position, checkBtn.Text, checkBtn.TextColor3, checkBtn.Font, checkBtn.TextSize = UDim2.new(0.17, -4, 0, 26), UDim2.new(0.69, 0, 0.5, -13), "CHECK", Color3.new(1, 1, 1), Enum.Font.GothamBlack, 10
        Instance.new("UICorner", checkBtn).CornerRadius = UDim.new(0, 7)
        table.insert(accentBadges, checkBtn)

        local stopBtn = Instance.new("TextButton", footer)
        stopBtn.Size, stopBtn.Position, stopBtn.BackgroundColor3, stopBtn.Text, stopBtn.TextColor3, stopBtn.Font, stopBtn.TextSize = UDim2.new(0.13, 0, 0, 26), UDim2.new(0.87, 0, 0.5, -13), Color3.fromRGB(205, 55, 65), "TẮT", Color3.new(1, 1, 1), Enum.Font.GothamBlack, 10
        Instance.new("UICorner", stopBtn).CornerRadius = UDim.new(0, 7)

        local activeTabName = "Sea"
        local function applyVisuals()
            local th = CFG.THEMES[Settings.themeIdx] or CFG.THEMES[1]
            local sc = CFG.SCALES[Settings.scaleIdx] or 1
            local onC, offC = Color3.fromRGB(40, 175, 102), Color3.fromRGB(132, 52, 62)
            menu.BackgroundColor3, menuScale.Scale, logoScale.Scale = th.bg, sc, sc
            dividerTop.BackgroundColor3, dividerBot.BackgroundColor3, tabBarStroke.Color, pingBadge.BackgroundColor3 = th.stroke, th.stroke, th.stroke, th.card
            for key, lbl in pairs(toggleBadges) do lbl.BackgroundColor3 = Settings[key] and onC or offC end
            for _, b in ipairs(cardFrames) do b.BackgroundColor3 = th.card end
            for _, s in ipairs(cardStrokes) do s.Color = th.stroke end
            for _, badge in ipairs(accentBadges) do badge.BackgroundColor3 = th.accent end
            for k, b in pairs(tabBtns) do
                b.BackgroundColor3 = (k == activeTabName) and th.accent or Color3.fromRGB(22, 26, 38)
                b.BackgroundTransparency = (k == activeTabName) and 0 or 1
            end
            for _, fn in ipairs(triUpdaters) do fn() end
        end
        State.applyVisualsRef = applyVisuals

        local function selectTab(name)
            activeTabName = name
            for k, p in pairs(pages) do p.Visible = (k == name) end
            applyVisuals()
        end

        for _, t in ipairs({ { "Sea", "Sea Event", 2 }, { "Dungeon", "Dungeon", 83 }, { "Fruit", "Fruit", 164 }, { "Setting", "Setting", 245 } }) do
            local b = Instance.new("TextButton", tabBar)
            b.Size, b.Position, b.Text, b.TextColor3, b.Font, b.TextSize = UDim2.new(0, 79, 1, -4), UDim2.new(0, t[3], 0, 2), t[2], Color3.new(1, 1, 1), Enum.Font.GothamBold, 10
            Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
            tabBtns[t[1]] = b
            b.MouseButton1Click:Connect(function() selectTab(t[1]) end)
        end
        selectTab("Sea")
        Util.updateStatus()

        closeBtn.MouseButton1Click:Connect(function() menu.Visible = false end)
        checkBtn.MouseButton1Click:Connect(function()
            local now = os.clock()
            if (now - State.lastCheckClick) < 1.5 then return end
            State.lastCheckClick = now
            if Util.isInDungeon() then pcall(Dungeon.scanNow, true) end
            Webhook.send("📊 Check thông số (" .. CFG.HUB_NAME .. ")", Util.getStatsText(), 65535, 1, false, nil, "Check thông số")
            checkBtn.Text = "ĐÃ GỬI"
            task.delay(1.2, function() if State.active and checkBtn.Parent then checkBtn.Text = "CHECK" end end)
        end)
        stopBtn.MouseButton1Click:Connect(Util.stopScript)
    end)
end

-- Khởi động & báo chạy
task.spawn(function()
    local waited = 0
    while State.active and not Util.hasDataLoaded() and waited < 20 do task.wait(0.5); waited = waited + 0.5 end
    if not State.active then return end
    State.lastBeli, State.lastFrag = Util.getDataValue("Beli"), Util.getDataValue("Fragments")
    State.lastBM, State.lastFM = math.floor(State.lastBeli / CFG.BELI_STEP), math.floor(State.lastFrag / CFG.FRAG_STEP)
    State.dataInitialized = true
    if Util.isInDungeon() then task.wait(0.8); pcall(Dungeon.scanNow, true) end
    Util.updateStatus()
    local startMsg = Util.isInDungeon()
        and "Đã bật chế độ theo dõi Dungeon (bắt màn X/Y, báo reset & hết NL)."
        or "Đã bật chế độ treo SB/TS (giãn thời gian x2 chống reset nhầm, giới hạn 90km/60s, khóa đảo 2500m)."
    Webhook.send("🟢 Script đã chạy! (" .. CFG.HUB_NAME .. ")", startMsg .. "\n" .. Util.getStatsText(), 5763719, 1, false, nil, Util.isInDungeon() and "Chạy trong Dungeon" or "Script đã chạy")
end)

-- Đêm & Trăng + Cập nhật Ping/Status
task.spawn(function()
    task.wait(1.5)
    while State.active do
        local t = Svc.Lighting.ClockTime
        local nightNow = (t >= 18 or t < 6)
        if nightNow then
            if not State.isCurrentlyNight then State.isCurrentlyNight = true end
            if not Util.isInDungeon() then
                local phase, _, _, isFull, isNearFull = Util.getMoonState()
                if phase and State.lastMoonAlertPhase ~= phase then
                    if isFull then
                        State.lastMoonAlertPhase = phase
                        Webhook.send("🌕 FULL MOON (4/8)!", "Trăng tròn đã lên, tranh thủ làm sự kiện.\n" .. Util.getStatsText(), 16766720, Mode.Island)
                    elseif isNearFull then
                        State.lastMoonAlertPhase = phase
                        Webhook.send("🌖 Cận Full Moon (3/8)!", "Đêm kế tiếp sẽ là Full Moon (4/8).\n" .. Util.getStatsText(), 15844367, Mode.Island)
                    end
                end
            end
        elseif State.isCurrentlyNight then
            State.isCurrentlyNight, State.lastMoonAlertPhase = false, nil
        end
        Util.updateStatus()
        task.wait(2)
    end
end)

-- Kết nối theo dõi UI Dungeon
task.spawn(function()
    local pg = player:WaitForChild("PlayerGui", 15)
    if not pg or not State.active then return end
    for _, v in ipairs(pg:GetDescendants()) do Dungeon.watchText(v) end
    Util.trackConn(pg.DescendantAdded:Connect(Dungeon.watchText))
    if Util.isInDungeon() then pcall(Dungeon.scanNow, true) end
end)

task.spawn(function()
    while State.active do
        task.wait(1.5)
        if not State.active then break end
        if Util.isInDungeon() then pcall(Dungeon.scanNow, false) end
    end
end)

-- Disconnect Guard
local function isStillDisconnected(now)
    if not State.disconnected then return false end
    if (now - State.disconnectedAt) < 5 then return true end
    local hasPrompt = false
    local okPrompt, resPrompt = pcall(function()
        local pg = Svc.CoreGui:FindFirstChild("RobloxPromptGui")
        local overlay = pg and pg:FindFirstChild("promptOverlay")
        return overlay and overlay:FindFirstChild("ErrorPrompt") ~= nil
    end)
    if okPrompt then hasPrompt = (resPrompt == true) end
    local okMsg, errMsg = pcall(function() return Svc.Gui:GetErrorMessage() end)
    if not okPrompt and not okMsg then return true end
    if not hasPrompt and (not okMsg or not errMsg or errMsg == "") then
        State.disconnected, State.sentDisconnect = false, false
        return false
    end
    return true
end

local function triggerDisconnect(msg)
    if not State.active or State.sentDisconnect then return end
    State.sentDisconnect, State.disconnected, State.disconnectedAt = true, true, os.clock()
    Webhook.send("🔴 Văng game!", "⚠️ " .. tostring(msg or "Mất kết nối") .. "\n" .. Util.getStatsText(), 15158332, Mode.Disconnect, true)
end

Util.trackConn(Svc.Gui.ErrorMessageChanged:Connect(function(msg) if msg and msg ~= "" then triggerDisconnect(msg) end end))
pcall(function()
    local promptGui = Svc.CoreGui:FindFirstChild("RobloxPromptGui")
    local overlay = promptGui and promptGui:FindFirstChild("promptOverlay")
    if overlay then
        Util.trackConn(overlay.ChildAdded:Connect(function(child)
            if child.Name == "ErrorPrompt" then
                task.delay(0.2, function()
                    local msg = "Disconnected"
                    pcall(function()
                        local lbl = child:FindFirstChild("ErrorMessage", true)
                        if lbl and lbl:IsA("TextLabel") and lbl.Text ~= "" then msg = lbl.Text end
                    end)
                    triggerDisconnect(msg)
                end)
            end
        end))
    end
end)

-- Đảo sự kiện
local function checkIslandObj(obj)
    if not State.active or not obj then return nil end
    local norm = string.lower(tostring(obj.Name)):gsub("[%s_%-]", "")
    local key = CFG.ISLAND_ALIAS[norm]
    if not key then return nil end
    local info = CFG.ISLAND_META[key]
    if not State.activeIslands[key] then
        State.activeIslands[key] = { lastSeen = os.clock(), obj = obj }
        Webhook.send(info.icon .. " Phát hiện " .. info.label .. "!", Util.getStatsText() .. Util.getDistanceText(obj), info.color, Mode.Island)
    else
        State.activeIslands[key].lastSeen, State.activeIslands[key].obj = os.clock(), obj
    end
    return key
end

local function watchIslandFolder(folder)
    if not folder or State.watchedFolders[folder] then return end
    State.watchedFolders[folder] = true
    for _, v in ipairs(folder:GetChildren()) do checkIslandObj(v) end
    Util.trackConn(folder.ChildAdded:Connect(checkIslandObj))
    Util.trackConn(folder.AncestryChanged:Connect(function(_, p) if not p then State.watchedFolders[folder] = nil end end))
end

local function bindWorldFolders()
    local wo = Svc.Workspace:FindFirstChild("_WorldOrigin")
    if wo then
        watchIslandFolder(wo:FindFirstChild("Locations"))
        if not State.watchedFolders[wo] then
            State.watchedFolders[wo] = true
            Util.trackConn(wo.ChildAdded:Connect(function(c) if c.Name == "Locations" then watchIslandFolder(c) end end))
        end
    end
    watchIslandFolder(Svc.Workspace:FindFirstChild("Map"))
end
bindWorldFolders()

task.spawn(function()
    while State.active do
        task.wait(0.35)
        if not State.active then break end
        local now = os.clock()
        local wo = Svc.Workspace:FindFirstChild("_WorldOrigin")
        local locs = wo and wo:FindFirstChild("Locations")
        if locs then for _, v in ipairs(locs:GetChildren()) do checkIslandObj(v) end end
        local mapF = Svc.Workspace:FindFirstChild("Map")
        if mapF then for _, v in ipairs(mapF:GetChildren()) do checkIslandObj(v) end end
        for key, st in pairs(State.activeIslands) do if (now - st.lastSeen) > 6 then State.activeIslands[key] = nil end end
    end
end)

-- ===== MODULE: FRUIT =====
do
    function Fruit.isFruitName(name)
        local n = string.lower(tostring(name))
        if n:find("dealer", 1, true) or n:find("notifier", 1, true) or n:find("gacha", 1, true) or n:find("storage", 1, true) or n:find("shop", 1, true) then return false end
        return n:find("fruit", 1, true) ~= nil or n:find("trái", 1, true) ~= nil
    end
    function Fruit.isTool(item) return item and item:IsA("Tool") and (Fruit.isFruitName(item.Name) or item:FindFirstChild("EatRemote") ~= nil) end
    function Fruit.getHandle(obj)
        if not obj or obj.Parent ~= Svc.Workspace then return nil end
        local h = obj:FindFirstChild("Handle")
        if h and h:IsA("BasePart") then return h end
        if obj:IsA("BasePart") then return obj end
        return obj:FindFirstChildWhichIsA("BasePart", true)
    end
    function Fruit.isSpawned(obj)
        if not obj or obj.Parent ~= Svc.Workspace or not (obj:IsA("Tool") or obj:IsA("Model")) or obj:FindFirstChildOfClass("Humanoid") then return false end
        if obj:IsA("Tool") then return Fruit.isFruitName(obj.Name) or obj:FindFirstChild("EatRemote") ~= nil end
        if obj:FindFirstChild("EatRemote") ~= nil then return true end
        if Fruit.isFruitName(obj.Name) and obj:FindFirstChild("Handle") ~= nil then
            local h = obj:FindFirstChild("Handle")
            return h:IsA("BasePart") and h.Size.Magnitude <= 30
        end
        return false
    end
    function Fruit.snapshotHeld()
        local set = {}
        for _, src in ipairs({ player:FindFirstChild("Backpack"), player.Character }) do
            if src then for _, item in ipairs(src:GetChildren()) do if Fruit.isTool(item) then set[item] = true end end end
        end
        return set
    end
    function Fruit.findNewName(beforeSet)
        for _, src in ipairs({ player.Character, player:FindFirstChild("Backpack") }) do
            if src then for _, item in ipairs(src:GetChildren()) do if Fruit.isTool(item) and not beforeSet[item] then return item.Name end end end
        end
        return nil
    end
    function Fruit.has(name)
        for _, src in ipairs({ player:FindFirstChild("Backpack"), player.Character }) do
            if src then for _, item in ipairs(src:GetChildren()) do if item:IsA("Tool") and item.Name == name then return true end end end
        end
        return false
    end
    function Fruit.watchContainer(container)
        if not container or State.watchedContainers[container] then return end
        State.watchedContainers[container] = true
        local function onAdd(item)
            if not State.active or not Fruit.isTool(item) then return end
            if Util.isBusyWithFruit() then State.notifiedHeldFruits[item.Name] = true return end
            if State.notifiedHeldFruits[item.Name] then return end
            State.notifiedHeldFruits[item.Name] = true
            Webhook.send("🍎 Trái trong người: **" .. item.Name .. "**", Util.getStatsText(), 15844367, Mode.FruitHeld)
        end
        for _, item in ipairs(container:GetChildren()) do onAdd(item) end
        Util.trackConn(container.ChildAdded:Connect(onAdd))
        Util.trackConn(container.ChildRemoved:Connect(function(item)
            if Fruit.isTool(item) then
                local n = item.Name
                task.delay(1.5, function() if State.active and not Fruit.has(n) then State.notifiedHeldFruits[n] = nil end end)
            end
        end))
        Util.trackConn(container.AncestryChanged:Connect(function(_, p) if not p then State.watchedContainers[container] = nil end end))
    end
    function Fruit.grab(obj)
        if State.isGrabbingFruit or not State.active or not Settings.autoGrabFruit or not Fruit.isSpawned(obj) then return end
        local handle = Fruit.getHandle(obj)
        local char = player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not handle or not hrp or not hum or hum.Health <= 0 then return end
        State.isGrabbingFruit = true
        Util.resetRubberTimer(); Util.resetBoatTimers(); State.maxTikiSince = nil; table.clear(State.posHistory)
        State.grabCooldown[obj] = os.clock()
        local rawName, beforeFruits = obj.Name, Fruit.snapshotHeld()
        local ok = pcall(function()
            if hum.Sit then hum.Sit = false; task.wait(0.15) end
            State.grabSavedHum, State.grabSavedPlatformStand = hum, hum.PlatformStand
            hum.PlatformStand = true; Util.zeroVelocity(hrp)
            table.clear(State.grabSavedCollide)
            for _, p in ipairs(char:GetDescendants()) do if p:IsA("BasePart") and p.CanCollide then State.grabSavedCollide[p] = true; p.CanCollide = false end end
            local speed, startClock, arrived = CFG.GRAB_SPEEDS[Settings.grabSpeedIdx] or 220, os.clock(), false
            while State.active and Settings.autoGrabFruit do
                if obj.Parent ~= Svc.Workspace or not handle.Parent or not char.Parent or not hrp.Parent or hum.Health <= 0 or (os.clock() - startClock) > 45 then break end
                local dt = Svc.Run.Heartbeat:Wait()
                if dt <= 0 or dt > 0.25 then dt = 0.03 end
                local targetPos = handle.Position + Vector3.new(0, 1.5, 0)
                local offset = targetPos - hrp.Position
                local dist = offset.Magnitude
                Util.zeroVelocity(hrp)
                if dist <= 6 then hrp.CFrame = CFrame.new(targetPos); arrived = true; break
                else hrp.CFrame = CFrame.new(hrp.Position + (offset.Unit * math.min(dist, speed * dt))) end
            end
            if arrived and State.active and Settings.autoGrabFruit and obj.Parent == Svc.Workspace and handle.Parent and hrp.Parent then
                for _ = 1, 5 do
                    if obj.Parent ~= Svc.Workspace or not handle.Parent then break end
                    hrp.CFrame = CFrame.new(handle.Position); Util.zeroVelocity(hrp)
                    if firetouchinterest then pcall(function() firetouchinterest(hrp, handle, 0); task.wait(0.05); firetouchinterest(hrp, handle, 1) end) end
                    task.wait(0.1)
                end
                task.wait(0.4)
            end
        end)
        Util.cleanupGrabState(); State.lastGrabbedAt = os.clock()
        local newFruitName = Fruit.findNewName(beforeFruits)
        local modeUse = math.max(Mode.FruitSpawn, Mode.FruitHeld)
        if ok and newFruitName then
            State.notifiedHeldFruits[newFruitName], State.grabCooldown[obj] = true, nil
            Webhook.send("✅ Đã nhặt trái spawn: **" .. newFruitName .. "**", Util.getStatsText(), 5763719, modeUse)
        elseif obj.Parent ~= Svc.Workspace and Settings.autoGrabFruit and State.active then
            task.wait(0.3)
            local lateName = Fruit.findNewName(beforeFruits)
            if lateName then State.notifiedHeldFruits[lateName] = true; Webhook.send("✅ Đã nhặt trái spawn: **" .. lateName .. "**", Util.getStatsText(), 5763719, modeUse)
            else Webhook.send("⚠️ Không kịp nhặt trái: **" .. rawName .. "**", "Trái đã biến mất hoặc người khác nhặt trước.\n" .. Util.getStatsText(), 15105570, Mode.FruitSpawn) end
            State.grabCooldown[obj] = nil
        end
        Util.resetRubberTimer(); Util.resetBoatTimers(); State.maxTikiSince = nil; table.clear(State.posHistory)
        State.isGrabbingFruit = false
    end
end

Fruit.watchContainer(player:FindFirstChild("Backpack"))
Fruit.watchContainer(player.Character)
Util.trackConn(player.ChildAdded:Connect(function(c) if c:IsA("Backpack") then Fruit.watchContainer(c) end end))
Util.trackConn(player.CharacterAdded:Connect(function(c) task.wait(0.8); if State.active then Fruit.watchContainer(c); Fruit.watchContainer(player:FindFirstChild("Backpack")) end end))
Util.trackConn(Svc.Workspace.ChildAdded:Connect(function(obj)
    if not State.active or not obj or not (obj:IsA("Tool") or obj:IsA("Model")) then return end
    task.delay(0.4, function()
        if not State.active or not obj or obj.Parent ~= Svc.Workspace then return end
        if Fruit.isSpawned(obj) then
            local now = os.clock()
            if (now - (State.spawnedFruitCooldown[obj.Name] or 0)) >= 15 then
                State.spawnedFruitCooldown[obj.Name] = now
                Webhook.send("🌳 Trái spawn: **" .. obj.Name .. "**", Util.getStatsText() .. Util.getDistanceText(obj), 5763719, Mode.FruitSpawn)
            end
        end
    end)
end))
task.spawn(function()
    while State.active do
        task.wait(1.0)
        if not State.active then break end
        for obj in pairs(State.grabCooldown) do if not obj or obj.Parent ~= Svc.Workspace then State.grabCooldown[obj] = nil end end
        if Settings.autoGrabFruit and not State.isGrabbingFruit then
            local char = player.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hrp then
                local now, best, bestDist = os.clock(), nil, math.huge
                for _, obj in ipairs(Svc.Workspace:GetChildren()) do
                    if Fruit.isSpawned(obj) and (now - (State.grabCooldown[obj] or 0)) >= 20 then
                        local h = Fruit.getHandle(obj)
                        if h then
                            local d = (h.Position - hrp.Position).Magnitude
                            if d < bestDist then best, bestDist = obj, d end
                        end
                    end
                end
                if best then Fruit.grab(best) end
            end
        end
    end
end)

-- Sea Beast & Terrorshark
local function classifyEnemy(folderName, m)
    if not m or not m:IsA("Model") then return nil end
    local n = string.lower(tostring(m.Name)):gsub("[%s_%-]", "")
    if n:find("terrorshark", 1, true) or n:find("terror", 1, true) then return "TS" end
    if folderName == "SeaBeasts" or n:find("seabeast", 1, true) then return "SB" end
    return nil
end

local function watchEnemyFolder(folder, folderName)
    if not folder or State.watchedFolders[folder] then return end
    State.watchedFolders[folder] = true
    local function regEnt(m)
        local kind = classifyEnemy(folderName, m)
        if not State.active or not m or not kind or State.activeEntities[m] then return end
        State.activeEntities[m] = { kind = kind, seenAt = os.clock(), removedAt = nil, counted = false }
        local list = {}
        local hum = m:FindFirstChildOfClass("Humanoid")
        if hum then table.insert(list, hum.Died:Connect(function() if State.activeEntities[m] then State.activeEntities[m].removedAt = os.clock() end end)) end
        table.insert(list, m.AncestryChanged:Connect(function(_, p) if not p and State.activeEntities[m] then State.activeEntities[m].removedAt = os.clock() end end))
        State.entityConns[m] = list
    end
    for _, m in ipairs(folder:GetChildren()) do regEnt(m) end
    Util.trackConn(folder.ChildAdded:Connect(regEnt))
    Util.trackConn(folder.AncestryChanged:Connect(function(_, p) if not p then State.watchedFolders[folder] = nil end end))
end

watchEnemyFolder(Svc.Workspace:FindFirstChild("SeaBeasts"), "SeaBeasts")
watchEnemyFolder(Svc.Workspace:FindFirstChild("Enemies"), "Enemies")
Util.trackConn(Svc.Workspace.ChildAdded:Connect(function(c)
    if c.Name == "SeaBeasts" or c.Name == "Enemies" then watchEnemyFolder(c, c.Name)
    elseif c.Name == "Map" then watchIslandFolder(c)
    elseif c.Name == "_WorldOrigin" then bindWorldFolders() end
end))

task.spawn(function()
    while State.active do
        task.wait(0.8)
        if not State.active then break end
        local now = os.clock()
        for m, info in pairs(State.activeEntities) do
            if info.removedAt == nil then
                if m.Parent ~= nil then
                    local hum = m:FindFirstChildOfClass("Humanoid")
                    if hum and hum.Health <= 0 then info.removedAt = now else info.seenAt = now end
                else info.removedAt = now end
            elseif (now - info.removedAt) > 45 then Util.clearEntity(m) end
        end
        if State.dataInitialized then
            local curBeli, curFrag = Util.getDataValue("Beli"), Util.getDataValue("Fragments")
            local dBeli, dFrag = curBeli - State.lastBeli, curFrag - State.lastFrag
            if dBeli >= 15000 or dFrag >= 15 then
                local b0, f0 = State.lastBeli, State.lastFrag
                task.wait(1.0)
                if not State.active then break end
                curBeli, curFrag = Util.getDataValue("Beli"), Util.getDataValue("Fragments")
                dBeli, dFrag, now = curBeli - b0, curFrag - f0, os.clock()
                if (now - State.lastKillReport) >= 2.5 then
                    local chosenInfo, bestScore = nil, -1
                    for _, info in pairs(State.activeEntities) do
                        if not info.counted and info.removedAt and (now - info.removedAt) <= 18 then
                            local sc = info.removedAt + (info.kind == "TS" and 1.5 or 0)
                            if sc > bestScore then bestScore, chosenInfo = sc, info end
                        end
                    end
                    if not chosenInfo and dBeli >= 15000 then
                        for _, info in pairs(State.activeEntities) do
                            if not info.counted and (now - info.seenAt) <= 12 then
                                local sc = info.seenAt + (info.kind == "TS" and 2.0 or 0)
                                if sc > bestScore then bestScore, chosenInfo = sc, info end
                            end
                        end
                    end
                    if chosenInfo then
                        chosenInfo.counted, State.lastKillReport = true, now
                        if chosenInfo.kind == "TS" then
                            State.tsCount = State.tsCount + 1; Util.updateStatus()
                            Webhook.send(string.format("🦈 Hạ Terrorshark (#%d)", State.tsCount), string.format("➕ **+$%s** | **+f%s**\n%s", Util.formatNum(dBeli), Util.formatNum(dFrag), Util.getStatsText()), 15105570, Mode.Kill)
                        else
                            State.sbCount = State.sbCount + 1; Util.updateStatus()
                            Webhook.send(string.format("🌊 Hạ Sea Beast (#%d)", State.sbCount), string.format("➕ **+$%s** | **+f%s**\n%s", Util.formatNum(dBeli), Util.formatNum(dFrag), Util.getStatsText()), 3066993, Mode.Kill)
                        end
                    end
                end
            end
            State.lastBeli, State.lastFrag = curBeli, curFrag
            local bm = math.floor(curBeli / CFG.BELI_STEP)
            if bm > State.lastBM then State.lastBM = bm; Webhook.send(string.format("💰 Mốc %d Triệu Beli!", bm * 2), Util.getStatsText(), 16766720, Mode.Milestone) end
            local fm = math.floor(curFrag / CFG.FRAG_STEP)
            if fm > State.lastFM then State.lastFM = fm; Webhook.send(string.format("🟣 Mốc %d Nghìn Fragments!", fm * 4), Util.getStatsText(), 10181046, Mode.Milestone) end
        end
    end
end)

-- ===== MODULE: RESET AN TOÀN & ANTI-KICK (x2 TIMERS) =====
local function doSafeReset(kind, detail)
    local now = os.clock()
    if isStillDisconnected(now) then return end
    if kind ~= "ANTI_KICK" and Util.hasActiveEventIsland(CFG.ISLAND_LOCK_RADIUS_M) then return end
    if (now - State.lastAnyAutoResetAt) < 15 then return end
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return end
    State.lastAnyAutoResetAt, State.resetCount = now, State.resetCount + 1
    State.lastSelfResetAt, State.lastSelfResetKind, State.lastSelfResetDetail = now, kind or "ANTI_KICK", detail or ""
    State.maxTikiSince = nil
    Util.resetRubberTimer(); Util.clearBoatTracking(); table.clear(State.posHistory)
    pcall(function() hum.Health = 0 end)
end

local function bindDeathWatcher(char)
    if not State.active or not char then return end
    local hum = char:WaitForChild("Humanoid", 10)
    if not hum then return end
    Util.trackConn(hum.Died:Connect(function()
        if not State.active then return end
        local now = os.clock()
        if isStillDisconnected(now) or (now - State.lastDeathNotifiedAt) < 3 then return end
        State.lastDeathNotifiedAt = now
        if Util.isInDungeon() then pcall(Dungeon.scanNow, true) end
        local isSelfReset = (now - State.lastSelfResetAt) <= 8
        local boatAlive = Boat.hasAlive()
        local reasonText, titleText, colorCode
        if isSelfReset and State.lastSelfResetKind == "ANTI_KICK" then
            titleText, colorCode = string.format("🔄 Reset nhân vật (#%d)", State.resetCount), 15844367
            reasonText = "Reset để anti kick" .. (State.lastSelfResetDetail ~= "" and (" (" .. State.lastSelfResetDetail .. ")") or "")
        elseif isSelfReset and State.lastSelfResetKind == "MAX_TIKI" then
            titleText, colorCode = string.format("🔄 Reset nhân vật (#%d)", State.resetCount), 15105570
            reasonText = "Reset do đi quá xa Tiki (>90km) và không có đảo gần (2500m)" .. (State.lastSelfResetDetail ~= "" and (" (" .. State.lastSelfResetDetail .. ")") or "")
        elseif isSelfReset and State.lastSelfResetKind == "LOST_BOAT_TIMEOUT" then
            titleText, colorCode, reasonText = string.format("🔄 Reset nhân vật (#%d)", State.resetCount), 15105570, "Reset do mất thuyền (quá 3p chưa reset - script lỗi)"
        elseif isSelfReset and State.lastSelfResetKind == "FAR_BOAT" then
            titleText, colorCode = string.format("🔄 Reset nhân vật (#%d)", State.resetCount), 15105570
            reasonText = "Reset do đi xa thuyền (3000m - 5000m)" .. (State.lastSelfResetDetail ~= "" and (" (" .. State.lastSelfResetDetail .. ")") or "")
        elseif Util.isInDungeon() then
            local flTxt = Util.getFloorDisplay()
            titleText, colorCode = "⚠️ Chết / Reset trong Dungeon", 15105570
            reasonText = (flTxt ~= "-") and ("Reset trong Dungeon (Màn " .. flTxt .. ")") or "Reset trong Dungeon"
        elseif not boatAlive then
            titleText, reasonText, colorCode = "⚠️ Reset nhân vật!", "Reset do mất thuyền", 15158332
        else
            titleText, reasonText, colorCode = "👤 Reset nhân vật!", "Reset do chủ reset", 3447003
        end
        State.lastSelfResetAt, State.lastSelfResetKind, State.lastSelfResetDetail, State.maxTikiSince, State.lastHrpRef = 0, "", "", nil, nil
        Util.clearBoatTracking(); Util.resetRubberTimer(); table.clear(State.posHistory)
        Webhook.send(titleText, string.format("📌 **Lý do:** %s\n%s", reasonText, Util.getStatsText()), colorCode, Mode.Reset)
    end))
end
if player.Character then task.spawn(bindDeathWatcher, player.Character) end
Util.trackConn(player.CharacterAdded:Connect(function(char) task.spawn(bindDeathWatcher, char) end))

-- Vòng lặp Thuyền + Max Tiki 90km/60s
task.spawn(function()
    while State.active do
        task.wait(1.0)
        if not State.active then break end
        local now = os.clock()
        if isStillDisconnected(now) or Util.isBusyWithFruit() or Util.hasActiveEventIsland(CFG.ISLAND_LOCK_RADIUS_M) then
            Util.resetBoatTimers(); State.maxTikiSince = nil; continue
        end
        local found = Boat.findMine()
        if Util.isInDungeon() then
            if found or (game.PlaceId ~= CFG.DUNGEON_PLACE_ID and State.lastDungeonFloorAt > 0 and (now - State.lastDungeonFloorAt) > 180) then
                State.inDungeonSession, State.currentFloor, State.currentMaxFloor = false, 0, nil
            else Util.resetBoatTimers(); State.maxTikiSince = nil; continue end
        end
        if found then
            local bh = found:FindFirstChildOfClass("Humanoid")
            if not bh or bh.Health > 0 then
                State.myBoat, State.hadBoat, State.boatLostAt = found, true, nil
                local p = Util.getObjectPos(found); if p then State.lastBoatPos = p end
            elseif State.hadBoat and not State.boatLostAt then State.boatLostAt = now end
        elseif State.hadBoat and not State.boatLostAt then State.boatLostAt = now end

        local triggered = false
        if Settings.farBoatAutoReset and State.hadBoat then
            local char = player.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local boatPos = (State.myBoat and State.myBoat.Parent and Util.getObjectPos(State.myBoat)) or State.lastBoatPos
            if hrp and hum and hum.Health > 0 and boatPos then
                local distM = Util.studsToMeters((boatPos - hrp.Position).Magnitude)
                if distM >= CFG.FAR_BOAT_MIN_METERS and distM <= CFG.FAR_BOAT_MAX_METERS then
                    if not State.farBoatSince then State.farBoatSince = now
                    elseif (now - State.farBoatSince) >= CFG.FAR_BOAT_HOLD_SEC and (now - State.lastFarBoatReset) >= 90 then
                        State.lastFarBoatReset, triggered = now, true
                        doSafeReset("FAR_BOAT", string.format("Cách thuyền %dm (%.0fs)", distM, CFG.FAR_BOAT_HOLD_SEC))
                    end
                else State.farBoatSince = nil end
            else State.farBoatSince = nil end
        else State.farBoatSince = nil end

        if not triggered and Settings.lostBoatAutoReset and State.boatLostAt and (now - State.boatLostAt) >= CFG.LOST_BOAT_SEC and (now - State.lastBoatAutoReset) >= 90 then
            State.lastBoatAutoReset, triggered = now, true
            doSafeReset("LOST_BOAT_TIMEOUT", string.format("Mất thuyền hơn %.0f giây chưa reset", CFG.LOST_BOAT_SEC))
        end

        if not triggered and Settings.maxTikiAutoReset and not Util.hasActiveEventIsland(CFG.ISLAND_LOCK_RADIUS_M) then
            local tikiM = Util.getTikiDistanceMeters()
            if tikiM and tikiM >= CFG.MAX_TIKI_DIST_METERS then
                if not State.maxTikiSince then State.maxTikiSince = now
                elseif (now - State.maxTikiSince) >= CFG.MAX_TIKI_HOLD_SEC and (now - State.lastMaxTikiReset) >= 120 then
                    State.lastMaxTikiReset, State.maxTikiSince = now, nil
                    doSafeReset("MAX_TIKI", string.format("Cách Tiki %dm (%.0fs)", tikiM, CFG.MAX_TIKI_HOLD_SEC))
                end
            else State.maxTikiSince = nil end
        else State.maxTikiSince = nil end
    end
end)

-- Vòng lặp chống giật + 4 dấu hiệu chống kick (đã nhân đôi giây)
task.spawn(function()
    local AR = CFG.ANTI_RUBBER
    local spike = { vel = nil, voidY = nil, air = nil, ping = nil }
    local function clearSpikes() spike.vel, spike.voidY, spike.air, spike.ping = nil, nil, nil, nil end

    while State.active do
        task.wait(AR.sampleInterval)
        if not State.active or not Settings.antiRubberReset then
            clearSpikes(); Util.resetRubberTimer(); table.clear(State.posHistory); continue
        end
        local now = os.clock()
        if isStillDisconnected(now) or (now - State.lastRubberReset) < AR.cooldownSec or Util.isBusyWithFruit() then
            clearSpikes(); Util.resetRubberTimer(); table.clear(State.posHistory); continue
        end
        local char = player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hrp or not hum or hum.Health <= 0 then
            clearSpikes(); Util.resetRubberTimer(); State.lastHrpRef = nil; table.clear(State.posHistory); continue
        end
        if hrp ~= State.lastHrpRef then
            State.lastHrpRef = hrp; clearSpikes(); Util.resetRubberTimer(); table.clear(State.posHistory)
        end

        -- Đếm số sự kiện biển gần (dùng chung cho check trên không & Anti-Rubber)
        local enemyCount = 0
        for _, folderName in ipairs({ "SeaBeasts", "Enemies" }) do
            local folder = Svc.Workspace:FindFirstChild(folderName)
            if folder then
                for _, m in ipairs(folder:GetChildren()) do
                    if m:IsA("Model") and classifyEnemy(folderName, m) then
                        local pos = Util.getObjectPos(m)
                        if pos and (pos - hrp.Position).Magnitude <= AR.enemySafeRadius then
                            enemyCount = enemyCount + 1
                        end
                    end
                end
            end
        end

        -- 1. Vận tốc ảo quá cao (> 600 st/s trong 8.0s, bỏ qua khi đang ngồi thuyền)
        local velMag = hrp.AssemblyLinearVelocity.Magnitude
        if (not hum.SeatPart) and velMag > AR.maxVelSts then
            spike.vel = spike.vel or now
            if (now - spike.vel) >= AR.maxVelHold then
                clearSpikes(); State.lastRubberReset = now
                doSafeReset("ANTI_KICK", string.format("Vận tốc cao %.0f st/s (%.0fs)", velMag, AR.maxVelHold))
                continue
            end
        else spike.vel = nil end

        -- 2. Rơi xuyên map / kẹt sâu dưới biển (Y < -200 trong 9.0s)
        if hrp.Position.Y < AR.voidY then
            spike.voidY = spike.voidY or now
            if (now - spike.voidY) >= AR.voidHold then
                clearSpikes(); State.lastRubberReset = now
                doSafeReset("ANTI_KICK", string.format("Kẹt độ cao Y=%.0f (%.0fs)", hrp.Position.Y, AR.voidHold))
                continue
            end
        else spike.voidY = nil end

        -- 3. Treo trên không Freefall/PlatformStanding quá 360s (chỉ khi KHÔNG ngồi thuyền & KHÔNG có SB/TS gần)
        local hState = hum:GetState()
        if (not hum.SeatPart) and enemyCount == 0 and (hState == Enum.HumanoidStateType.Freefall or hState == Enum.HumanoidStateType.PlatformStanding) then
            spike.air = spike.air or now
            if (now - spike.air) >= AR.airHold then
                clearSpikes(); State.lastRubberReset = now
                doSafeReset("ANTI_KICK", string.format("Kẹt trên không quá %.0fs", AR.airHold))
                continue
            end
        else spike.air = nil end

        -- 4. Ping quá cao (> 1300ms liên tục 24.0s)
        local pingMs = Util.getPingMs()
        if pingMs > AR.maxPingMs then
            spike.ping = spike.ping or now
            if (now - spike.ping) >= AR.pingHold then
                clearSpikes(); State.lastRubberReset = now
                doSafeReset("ANTI_KICK", string.format("Ping cao %dms (%.0fs)", pingMs, AR.pingHold))
                continue
            end
        else spike.ping = nil end

        -- 5. Anti-Rubberband đa điểm (scoreThreshold = 8.5, windowSec = 16.0s)
        local hist = State.posHistory
        table.insert(hist, { t = now, p = hrp.Position })
        while #hist > 0 and (now - hist[1].t) > AR.windowSec do table.remove(hist, 1) end

        if #hist >= AR.minSamples then
            local totalPath, reversals, bigJumpCount, bigJumpReversals, prevDir, isLatestJump = 0, 0, 0, 0, nil, false
            local clusters, visitedBefore, lastCluster, revisitCount = { hist[1].p }, { [1] = true }, 1, 0
            for i = 2, #hist do
                local delta = hist[i].p - hist[i - 1].p
                local dist, dt = delta.Magnitude, math.max(hist[i].t - hist[i - 1].t, 0.05)
                local speed, reversedNow = dist / dt, false
                if dist >= AR.minStepDist then
                    totalPath = totalPath + dist
                    local dir = delta.Unit
                    if prevDir and prevDir:Dot(dir) < AR.dotThreshold then reversals, reversedNow = reversals + 1, true end
                    prevDir = dir
                end
                if dist >= AR.jumpDistMin and (speed >= AR.jumpSpeedMin or (dt >= AR.lagDtThreshold and reversedNow)) then
                    bigJumpCount = bigJumpCount + 1
                    if reversedNow then bigJumpReversals = bigJumpReversals + 1 end
                    if i == #hist then isLatestJump = true end
                end
                local p, cid = hist[i].p, nil
                for idx, center in ipairs(clusters) do if (p - center).Magnitude <= AR.clusterRadius then cid = idx break end end
                if not cid and #clusters < 25 then table.insert(clusters, p); cid = #clusters end
                if cid and cid ~= lastCluster then
                    if visitedBefore[cid] then revisitCount = revisitCount + 1 end
                    visitedBefore[lastCluster], lastCluster = true, cid
                end
            end
            local netDist = (hist[#hist].p - hist[1].p).Magnitude
            local efficiency = totalPath > 0 and (netDist / totalPath) or 1
            local threshold = Util.hasActiveEventIsland(CFG.ISLAND_LOCK_RADIUS_M) and AR.islandScoreThreshold or AR.scoreThreshold
            local isGlitch, tag = false, "giật đa điểm"
            if enemyCount >= 2 then
                if (bigJumpReversals >= 3 and bigJumpCount >= 4) or (reversals >= 6 and efficiency <= 0.35) then
                    isGlitch, tag = true, string.format("loạn %d sự kiện biển", enemyCount)
                end
            else
                if (#clusters >= 2 and revisitCount >= 3 and bigJumpCount >= 3 and totalPath >= 180 and efficiency <= 0.35)
                    or (bigJumpReversals >= 3 and bigJumpCount >= 4 and totalPath >= 240)
                    or (reversals >= 5 and bigJumpCount >= 3 and efficiency <= 0.35) then isGlitch = true end
            end
            if isGlitch and isLatestJump then
                State.rubberScore = State.rubberScore + AR.scoreGainJump
                if not State.rubberGlitchSince then State.rubberGlitchSince = now end
                State.rubberLastRawEventAt = now
            elseif isGlitch then
                State.rubberScore = State.rubberScore + AR.scoreGainHold
                if not State.rubberGlitchSince then State.rubberGlitchSince = now end
            else
                State.rubberScore = math.max(0, State.rubberScore - AR.decayPerTick)
                if State.rubberScore <= 0 then State.rubberGlitchSince = nil end
            end
            if State.rubberScore >= threshold then
                local sc = State.rubberScore
                clearSpikes(); Util.resetRubberTimer(); State.lastRubberReset = now
                doSafeReset("ANTI_KICK", string.format("%s (điểm %.1f/%.1f): lặp %d lần, %d cú giật (%d đảo chiều), hiệu suất %.0f%%", tag, sc, threshold, revisitCount, bigJumpCount, bigJumpReversals, efficiency * 100))
            end
        end
    end
end)

-- ===== MODULE: ESP =====
task.spawn(function()
    local function getESPFolder()
        if State.espFolder and State.espFolder.Parent then return State.espFolder end
        local f = Instance.new("Folder")
        f.Name = "UsagiHub_ESP"
        pcall(function() f.Parent = (gethui and gethui()) or Svc.CoreGui end)
        if not f.Parent then f.Parent = player:FindFirstChild("PlayerGui") end
        State.espFolder = f
        return f
    end
    local function updateESPItem(target, labelText, color)
        if not target or not target.Parent then return end
        local adornee = target
        if target:IsA("Model") then
            adornee = target.PrimaryPart or target:FindFirstChild("VehicleSeat") or target:FindFirstChild("Handle") or target:FindFirstChildWhichIsA("BasePart", true)
        end
        if not adornee or not adornee:IsA("BasePart") then return end
        local bb = State.espObjects[target]
        if not bb or not bb.Parent then
            bb = Instance.new("BillboardGui")
            bb.AlwaysOnTop, bb.Size, bb.StudsOffset, bb.Adornee, bb.Parent = true, UDim2.new(0, 220, 0, 32), Vector3.new(0, 4, 0), adornee, getESPFolder()
            local txt = Instance.new("TextLabel", bb)
            txt.Name, txt.Size, txt.BackgroundTransparency, txt.Font, txt.TextSize, txt.TextStrokeTransparency, txt.TextColor3, txt.Text = "Lbl", UDim2.new(1, 0, 1, 0), 1, Enum.Font.GothamBold, 11, 0.25, color, labelText
            State.espObjects[target] = bb
        else
            bb.Adornee = adornee
            local lbl = bb:FindFirstChild("Lbl")
            if lbl then lbl.Text, lbl.TextColor3 = labelText, color end
        end
    end
    while State.active do
        task.wait(0.6)
        if not State.active then break end
        local char = player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local keepSet = {}
        if hrp then
            if Settings.espBoat and State.myBoat and State.myBoat.Parent then
                local pos = Util.getObjectPos(State.myBoat)
                if pos then
                    updateESPItem(State.myBoat, string.format("⛵ Thuyền của tôi [%dm]", Util.studsToMeters((pos - hrp.Position).Magnitude)), Color3.fromRGB(90, 200, 255))
                    keepSet[State.myBoat] = true
                end
            end
            if Settings.espIsland then
                for key, st in pairs(State.activeIslands) do
                    local obj = st.obj
                    if obj and obj.Parent then
                        local pos = Util.getObjectPos(obj)
                        if pos then
                            local meta = CFG.ISLAND_META[key]
                            updateESPItem(obj, string.format("%s %s [%dm]", meta.icon, meta.label, Util.studsToMeters((pos - hrp.Position).Magnitude)), Color3.fromRGB(255, 220, 75))
                            keepSet[obj] = true
                        end
                    end
                end
            end
            if Settings.espFruit then
                for _, obj in ipairs(Svc.Workspace:GetChildren()) do
                    if Fruit.isSpawned(obj) then
                        local pos = Util.getObjectPos(obj)
                        if pos then
                            updateESPItem(obj, string.format("🍎 %s [%dm]", obj.Name, Util.studsToMeters((pos - hrp.Position).Magnitude)), Color3.fromRGB(95, 255, 130))
                            keepSet[obj] = true
                        end
                    end
                end
            end
        end
        for target, bb in pairs(State.espObjects) do
            if not keepSet[target] or not target.Parent then pcall(function() bb:Destroy() end); State.espObjects[target] = nil end
        end
    end
end)
