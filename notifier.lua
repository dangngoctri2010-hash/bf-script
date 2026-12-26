-- Usagi Hub - Blox Fruits Notifier (v2.7 - 5 Islands: Skyward/Demonic/Crystal/Burning/Dragonic)
-- Sidebar Hub UI | Tag-only Content + Player Name | Multi-Select Checkboxes | Fixed Island Lock (4000m) | Island Noti <=1500m (CAPSLOCK) / >1500m (Normal) | Fixed Anti-Rubber | ESP
local env = (getgenv and getgenv()) or _G
if env.BF_Notifier_Cleanup then
    pcall(env.BF_Notifier_Cleanup)
    env.BF_Notifier_Cleanup = nil
end

local CFG = {
    HUB_NAME = "Usagi Hub",
    HUB_VERSION = "v2.7",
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

    ISLAND_NOTI_MAX_METERS = 1500,        -- Trong bán kính <= 1500m gửi CAPSLOCK; xa hơn > 1500m gửi chữ thường
    ISLAND_NOTI_COOLDOWN_SEC = 60.0,      -- Chống gửi lặp nếu đảo flicker khi render
    ISLAND_LOCK_RADIUS_M = 2500,          -- Khóa reset mất thuyền / xa thuyền / 90km quanh đảo
    ISLAND_LOCK_RADIUS_ANTI_KICK = 4000,  -- Khóa nâng ngưỡng Anti-Rubber quanh đảo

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
        { name = "Xanh đậm",   bg = Color3.fromRGB(13, 16, 24), sidebar = Color3.fromRGB(9, 12, 19),  card = Color3.fromRGB(20, 25, 37), drawer = Color3.fromRGB(15, 19, 29), stroke = Color3.fromRGB(40, 49, 72), accent = Color3.fromRGB(64, 128, 255) },
        { name = "Tím neon",   bg = Color3.fromRGB(16, 12, 26), sidebar = Color3.fromRGB(11, 8, 19),  card = Color3.fromRGB(26, 20, 42), drawer = Color3.fromRGB(19, 14, 32), stroke = Color3.fromRGB(58, 42, 92), accent = Color3.fromRGB(158, 92, 255) },
        { name = "Ngọc bích",  bg = Color3.fromRGB(10, 19, 22), sidebar = Color3.fromRGB(7, 14, 17),  card = Color3.fromRGB(16, 30, 35), drawer = Color3.fromRGB(12, 23, 27), stroke = Color3.fromRGB(34, 66, 76), accent = Color3.fromRGB(32, 198, 170) },
        { name = "Đỏ rượu",    bg = Color3.fromRGB(21, 11, 15), sidebar = Color3.fromRGB(15, 8, 11),  card = Color3.fromRGB(34, 18, 24), drawer = Color3.fromRGB(25, 13, 18), stroke = Color3.fromRGB(72, 36, 48), accent = Color3.fromRGB(235, 76, 98) },
        { name = "Hổ phách",   bg = Color3.fromRGB(18, 15, 12), sidebar = Color3.fromRGB(13, 11, 9),  card = Color3.fromRGB(29, 24, 19), drawer = Color3.fromRGB(22, 18, 14), stroke = Color3.fromRGB(66, 54, 40), accent = Color3.fromRGB(245, 168, 52) },
        { name = "Cyan Cyber", bg = Color3.fromRGB(9, 14, 20),  sidebar = Color3.fromRGB(6, 10, 15),  card = Color3.fromRGB(15, 24, 34), drawer = Color3.fromRGB(11, 18, 26), stroke = Color3.fromRGB(32, 58, 78), accent = Color3.fromRGB(36, 212, 245) },
    },
    SCALES = { 0.75, 0.85, 1.0, 1.15 },
    GRAB_SPEEDS = { 160, 220, 280 },
    MOON_MAP_8 = {
        ["9709135895"] = 1, ["9709139597"] = 2, ["9709149052"] = 3, ["9709149431"] = 4,
        ["9709149680"] = 5, ["9709150086"] = 6, ["9709150401"] = 7, ["9709143733"] = 8,
    },
    ISLAND_META = {
        skyward  = { icon = "☁️", label = "Skyward",  color = 3447003 },
        demonic  = { icon = "😈", label = "Demonic",  color = 15158332 },
        crystal  = { icon = "💎", label = "Crystal",  color = 5793266 },
        burning  = { icon = "🔥", label = "Burning",  color = 15105570 },
        dragonic = { icon = "🐉", label = "Dragonic", color = 10181046 },
    },
    ISLAND_ALIAS = {
        skyward = "skyward", skywardisland = "skyward",
        demonic = "demonic", demonicisland = "demonic",
        crystal = "crystal", crystalisland = "crystal",
        burning = "burning", burningisland = "burning",
        dragonic = "dragonic", dragonicisland = "dragonic",
    },
    ISLAND_BAD_WORDS = {
        "skull", "relic", "bone", "magnet", "egg", "shop", "dealer", "npc", "quest", "boat", "fruit", "stock", "drop", "entrance",
    },
    MAP_SUBFOLDERS = {
        seaevents = true, events = true, islands = true, eventislands = true,
    },
    ANTI_RUBBER = {
        sampleInterval = 0.2,
        windowSec = 6.0,
        minSamples = 10,
        clusterRadius = 22,
        minStepDist = 14,
        dotThreshold = -0.55,
        jumpDistMin = 32,
        jumpSpeedMin = 260,
        lagDtThreshold = 0.45,
        enemySafeRadius = 400,
        scoreThreshold = 12.0,
        islandScoreThreshold = 25.0,
        scoreGainJump = 0.8,
        scoreGainHold = 0.4,
        decayPerTick = 0.35,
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
    Tween = game:GetService("TweenService"),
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
    espSeaEnemy = false,
    killFilter = { SB = true, TS = true },
    islandAlertFilter = { skyward = true, demonic = true, crystal = true, burning = true, dragonic = true, fullmoon = true, nearmoon = true },
    milestoneFilter = { beli = true, frag = true },
    resetAlertFilter = { anti_kick = true, max_tiki = true, lost_boat = true, far_boat = true, dungeon = true, manual = true },
    dungeonAlertFilter = { floor = true, clear = true },
    espIslandFilter = { skyward = true, demonic = true, crystal = true, burning = true, dragonic = true },
    espEnemyFilter = { SB = true, TS = true },
}

local function mergeBoolTable(target, saved)
    if type(saved) ~= "table" then return end
    for k, v in pairs(saved) do
        if target[k] ~= nil and type(v) == "boolean" then target[k] = v end
    end
end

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
                if type(s.espSeaEnemy) == "boolean" then Settings.espSeaEnemy = s.espSeaEnemy end
                mergeBoolTable(Settings.killFilter, s.killFilter)
                mergeBoolTable(Settings.islandAlertFilter, s.islandAlertFilter)
                mergeBoolTable(Settings.milestoneFilter, s.milestoneFilter)
                mergeBoolTable(Settings.resetAlertFilter, s.resetAlertFilter)
                mergeBoolTable(Settings.dungeonAlertFilter, s.dungeonAlertFilter)
                mergeBoolTable(Settings.espIslandFilter, s.espIslandFilter)
                mergeBoolTable(Settings.espEnemyFilter, s.espEnemyFilter)
            end
        end
    end
end)

local State = {
    active = true,
    connections = {}, textConns = {}, entityConns = {},
    watchedContainers = {}, watchedFolders = {},
    guiRef = nil, statusLblRef = nil, pingLblRef = nil,
    sidePingLblRef = nil, sideSubLblRef = nil, dungeonCardLblRef = nil,
    applyVisualsRef = nil,

    sbCount = 0, tsCount = 0,
    dungeonCount = (game.PlaceId == CFG.DUNGEON_PLACE_ID) and 1 or 0,
    currentFloor = 0, currentMaxFloor = nil,
    inDungeonSession = (game.PlaceId == CFG.DUNGEON_PLACE_ID),
    lastDungeonFloorAt = 0, lastDungeonClearAt = 0,
    lastDungeonEnergyText = "", lastDungeonEnergyNum = nil,
    lastDungeonEnergyPrev = {}, dungeonUiSeen = false,

    isCurrentlyNight = false, lastMoonAlertPhase = nil,
    notifiedHeldFruits = {}, spawnedFruitCooldown = {}, grabCooldown = {},
    activeIslands = {}, islandNotiCooldown = {}, activeEntities = {},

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
    if not obj or not obj.Parent then return nil end
    local ok, pos = pcall(function()
        if obj:IsA("BasePart") then
            return obj.Position
        elseif obj:IsA("Model") then
            if obj.PrimaryPart then return obj.PrimaryPart.Position end
            local pv = obj:GetPivot().Position
            if pv.Magnitude > 5 then return pv end
            local bp = obj:FindFirstChildWhichIsA("BasePart", true)
            return bp and bp.Position or nil
        else
            local bp = obj:FindFirstChildWhichIsA("BasePart", true)
            return bp and bp.Position or nil
        end
    end)
    return (ok and pos) or nil
end

-- Lấy vị trí đảo chuẩn nhất: ưu tiên _WorldOrigin.Locations, bỏ qua pivot lỗi (0,0,0)
function Util.getIslandBestPos(st, refPos)
    if not st or type(st.refs) ~= "table" then return nil, nil end
    local bestLocPos, bestLocObj, bestLocDist = nil, nil, math.huge
    local bestMapPos, bestMapObj, bestMapDist = nil, nil, math.huge

    for refObj, src in pairs(st.refs) do
        if not refObj or not refObj.Parent then
            st.refs[refObj] = nil
        else
            local p = Util.getObjectPos(refObj)
            if p and p.Magnitude > 5 then
                local d = refPos and (p - refPos).Magnitude or 0
                if src == "Locations" then
                    if d < bestLocDist then
                        bestLocDist, bestLocPos, bestLocObj = d, p, refObj
                    end
                else
                    if d < bestMapDist then
                        bestMapDist, bestMapPos, bestMapObj = d, p, refObj
                    end
                end
            end
        end
    end

    if bestLocPos then
        st.obj = bestLocObj
        return bestLocPos, bestLocObj
    elseif bestMapPos then
        st.obj = bestMapObj
        return bestMapPos, bestMapObj
    end
    return nil, nil
end

function Util.hasActiveEventIsland(maxDistMeters)
    local now = os.clock()
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local limit = maxDistMeters or CFG.ISLAND_LOCK_RADIUS_M
    for key, st in pairs(State.activeIslands) do
        if st and (now - st.lastSeen) <= 10 then
            local pos = Util.getIslandBestPos(st, hrp and hrp.Position)
            if not hrp or not pos then
                if next(st.refs) ~= nil then return true, key, nil end
            else
                local distM = Util.studsToMeters((pos - hrp.Position).Magnitude)
                if distM <= limit then return true, key, distM end
            end
        end
    end
    return false, nil, nil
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
                if string.lower(v.Name):find("tiki", 1, true) then
                    local p = Util.getObjectPos(v)
                    if p and p.Magnitude > 5 then foundPos = p; break end
                end
            end
        end
        if not foundPos then
            local mapF = Svc.Workspace:FindFirstChild("Map")
            if mapF then
                for _, v in ipairs(mapF:GetChildren()) do
                    if string.lower(v.Name):find("tiki", 1, true) then
                        local p = Util.getObjectPos(v)
                        if p and p.Magnitude > 5 then foundPos = p; break end
                    end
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
    local p = Util.getPingMs()
    local pingStr = p > 0 and (tostring(p) .. "ms") or "--ms"
    local pingCol = p > 500 and Color3.fromRGB(255, 95, 95) or (p > 220 and Color3.fromRGB(255, 195, 70) or Color3.fromRGB(100, 232, 156))
    if State.pingLblRef and State.pingLblRef.Parent then
        State.pingLblRef.Text, State.pingLblRef.TextColor3 = pingStr, pingCol
    end
    if State.sidePingLblRef and State.sidePingLblRef.Parent then
        State.sidePingLblRef.Text, State.sidePingLblRef.TextColor3 = pingStr, pingCol
    end
    if State.sideSubLblRef and State.sideSubLblRef.Parent then
        State.sideSubLblRef.Text = Util.isInDungeon() and "Dungeon" or Util.getSeaLabel()
    end
    local fTxt = "Màn " .. Util.getFloorDisplay()
    local eTxt = State.lastDungeonEnergyText ~= "" and State.lastDungeonEnergyText or "--"
    if State.dungeonCardLblRef and State.dungeonCardLblRef.Parent then
        State.dungeonCardLblRef.Text = string.format(
            "Lượt: #%d  •  %s  •  NL: %s  •  Frag: f%s",
            State.dungeonCount, fTxt, eTxt, Util.formatNum(Util.getDataValue("Fragments"))
        )
    end
    if not (State.statusLblRef and State.statusLblRef.Parent) then return end
    if Util.isInDungeon() then
        State.statusLblRef.Text = string.format("Dungeon #%d (%s) • NL: %s • f%s", State.dungeonCount, fTxt, eTxt, Util.formatNum(Util.getDataValue("Fragments")))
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

-- ===== WEBHOOK: CHỈ NHẮN DÒNG CHỮ KÈM TÊN USER KHI BẬT TAG =====
function Webhook.buildShortReason(title, desc)
    local u = player.Name
    local cleanTitle = tostring(title or ""):gsub("%*%*", "")
    local cleanDesc = tostring(desc or ""):gsub("%*%*", "")
    local lower = string.lower(cleanTitle)

    local afterColon = cleanTitle:match(":%s*(.+)$")
    if afterColon then
        afterColon = afterColon:gsub("^%s+", ""):gsub("%s+$", "")
        local fruitName = afterColon:gsub("^[Tt][Rr][ÁáAa][Ii]%s+", "")
        if cleanTitle:find("nhặt trái spawn", 1, true) then return u .. " đã nhặt trái " .. fruitName
        elseif cleanTitle:find("kịp nhặt trái", 1, true) then return u .. " không kịp nhặt trái " .. fruitName
        elseif cleanTitle:find("Trái spawn:", 1, true) then return u .. " thấy trái spawn " .. fruitName
        elseif cleanTitle:find("trong người:", 1, true) then return u .. " có trái " .. fruitName end
    end

    if lower:find("skyward", 1, true) then return u .. " phát hiện đảo Skyward"
    elseif lower:find("demonic", 1, true) then return u .. " phát hiện đảo Demonic"
    elseif lower:find("crystal", 1, true) then return u .. " phát hiện đảo Crystal"
    elseif lower:find("burning", 1, true) then return u .. " phát hiện đảo Burning"
    elseif lower:find("dragonic", 1, true) then return u .. " phát hiện đảo Dragonic" end

    if lower:find("3/8", 1, true) and lower:find("full moon", 1, true) then return u .. " sắp Full Moon (3/8)"
    elseif lower:find("4/8", 1, true) or lower:find("full moon", 1, true) then return u .. " đang có Full Moon (4/8)" end

    if cleanTitle:find("Văng game", 1, true) then
        local firstLine = cleanDesc:match("^([^\n]+)") or ""
        if firstLine:sub(1, #"⚠️") == "⚠️" then firstLine = firstLine:sub(#"⚠️" + 1) end
        firstLine = firstLine:gsub("^%s+", ""):gsub("%s+$", "")
        if string.lower(firstLine):find("security kick", 1, true) then return u .. " bị văng: Security kick"
        elseif firstLine ~= "" and #firstLine <= 45 then return u .. " bị văng: " .. firstLine end
        return u .. " bị văng game"
    end

    if cleanTitle:find("Reset", 1, true) then
        if cleanDesc:find("anti kick", 1, true) then return u .. " reset để anti kick"
        elseif cleanDesc:find(">90km", 1, true) then return u .. " reset do đi quá 90km"
        elseif cleanDesc:find("3000m - 5000m", 1, true) then return u .. " reset do xa thuyền"
        elseif cleanDesc:find("chưa reset", 1, true) then return u .. " reset do mất thuyền (>3p)"
        elseif cleanDesc:find("do mất thuyền", 1, true) then return u .. " reset do mất thuyền"
        elseif cleanDesc:find("chủ reset", 1, true) then return u .. " chủ tự reset"
        elseif cleanDesc:find("trong Dungeon", 1, true) then
            local fl = cleanDesc:match("Màn%s*([%d/]+)")
            return fl and (u .. " reset Dungeon Màn " .. fl) or (u .. " reset trong Dungeon")
        end
        return u .. " đã reset nhân vật"
    end

    if cleanTitle:find("năng lượng Dungeon", 1, true) then
        local eTxt = cleanDesc:match("(%d+/%d+)")
        return eTxt and (u .. " thiếu NL Dungeon (" .. eTxt .. ")") or (u .. " thiếu NL Dungeon")
    elseif cleanTitle:find("Hoàn thành Dungeon", 1, true) then
        local n = cleanTitle:match("#(%d+)")
        return n and (u .. " xong Dungeon #" .. n) or (u .. " xong Dungeon")
    elseif cleanTitle:find("Dungeon", 1, true) and cleanTitle:find("Màn", 1, true) then
        local f = cleanTitle:match("Màn%s*([%d/]+)")
        return f and (u .. " qua Dungeon Màn " .. f) or (u .. " qua màn Dungeon")
    end

    if lower:find("terrorshark", 1, true) then
        local n = cleanTitle:match("#(%d+)")
        return n and (u .. " đã hạ Terrorshark #" .. n) or (u .. " đã hạ Terrorshark")
    elseif lower:find("sea beast", 1, true) then
        local n = cleanTitle:match("#(%d+)")
        return n and (u .. " đã hạ Sea Beast #" .. n) or (u .. " đã hạ Sea Beast")
    end

    if cleanTitle:find("Triệu Beli", 1, true) then
        local n = cleanTitle:match("(%d+)%s+Triệu")
        return n and (u .. " đạt mốc " .. n .. "M Beli") or (u .. " đạt mốc Beli")
    elseif cleanTitle:find("Nghìn Fragments", 1, true) then
        local n = cleanTitle:match("(%d+)%s+Nghìn")
        return n and (u .. " đạt mốc " .. n .. "k Frag") or (u .. " đạt mốc Frag")
    end

    local fallback = cleanTitle:gsub("^%[[^%]]+%]%s*", ""):gsub("^%s+", ""):gsub("%s+$", "")
    return fallback ~= "" and (u .. " " .. fallback) or u
end

function Webhook.send(title, desc, color, modeVal, sync, forceScope, customTag)
    if not State.active or not req or modeVal == 0 then return end
    local scope = forceScope or Util.getLocationLabel()
    local finalTitle = tostring(title)
    if not finalTitle:find("%[Dungeon%]") and not finalTitle:find("%[Sea") then
        finalTitle = "[" .. scope .. "] " .. finalTitle
    end
    local shouldTag = (modeVal == 2 and CFG.ROLE_ID ~= "")
    local payload = {
        allowed_mentions = shouldTag and { roles = { CFG.ROLE_ID } } or { parse = {} },
        embeds = {{
            title = finalTitle,
            description = tostring(desc),
            color = color or 3447003,
            footer = { text = CFG.HUB_NAME .. " • " .. player.Name .. " • " .. scope },
            timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
        }}
    }
    if modeVal == 2 then
        local shortNote = customTag or Webhook.buildShortReason(finalTitle, desc)
        if shouldTag then
            payload.content = "<@&" .. CFG.ROLE_ID .. ">" .. (shortNote ~= "" and (" " .. shortNote) or "")
        elseif shortNote ~= "" then
            payload.content = shortNote
        end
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
        if Settings.dungeonAlertFilter.clear then
            Webhook.send(string.format("[Dungeon] ✅ Qua / Hoàn thành Dungeon #%d!", State.dungeonCount), "📌 " .. tostring(reason or "Đã qua màn Dungeon") .. "\n" .. Util.getStatsText(), 5763719, Mode.DungeonFloor, false, "Dungeon")
        end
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
        if Settings.dungeonAlertFilter.floor then
            Webhook.send(string.format("[Dungeon] 🏰 Dungeon #%d • Màn %s", State.dungeonCount, Util.getFloorDisplay()), Util.getStatsText(), 3447003, Mode.DungeonFloor, false, "Dungeon")
        end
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

-- ===== MODERN HUB UI (530 x 356 | SIDEBAR + ACCORDION DROPDOWNS) =====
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

        local UI = {
            themeCallbacks = {},
            pages = {},
            tabItems = {},
            activeTab = "Sea",
            tabMeta = {
                Sea     = { title = "Sea Event",   sub = "<=1500m: CAPSLOCK • >1500m: chữ thường (5 đảo)",       hint = "OFF → NOTI (chỉ Embed gọn) → TAG (@Role + tên user Roblox)" },
                Dungeon = { title = "Dungeon",     sub = "Theo dõi tiến độ màn X/Y, hoàn thành & năng lượng",      hint = "OFF → NOTI (chỉ Embed gọn) → TAG (@Role + tên user Roblox)" },
                Fruit   = { title = "Devil Fruit", sub = "Cảnh báo trái dư, trái spawn & tự động bay nhặt",        hint = "OFF → NOTI (chỉ Embed gọn) → TAG (@Role + tên user Roblox)" },
                ESP     = { title = "ESP Visual",  sub = "Bấm mũi tên ▼ sau dòng để tick từng mục muốn ESP",        hint = "ESP vẫn hiện đảo xa (>1500m) để bạn chạy tới dễ dàng" },
                Setting = { title = "Cài đặt",     sub = "Anti-Kick đã vá giật đa điểm + khóa đảo 4000m",          hint = "Giật đa điểm: 6s & >=4 đảo chiều • >600 st/s (8s) • Y<-200 (9s) • Air 360s • Ping >1300 (24s)" },
            },
        }

        local function getTheme() return CFG.THEMES[Settings.themeIdx] or CFG.THEMES[1] end
        local function tw(obj, props, dur)
            pcall(function() Svc.Tween:Create(obj, TweenInfo.new(dur or 0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play() end)
        end
        local function addCorner(inst, r) local c = Instance.new("UICorner", inst); c.CornerRadius = UDim.new(0, r); return c end
        local function addStroke(inst, thk, col) local s = Instance.new("UIStroke", inst); s.Thickness = thk; s.Color = col; return s end
        local function makeRainbowSeq()
            return ColorSequence.new({
                ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 75, 110)),
                ColorSequenceKeypoint.new(0.25, Color3.fromRGB(255, 185, 65)),
                ColorSequenceKeypoint.new(0.50, Color3.fromRGB(60, 235, 165)),
                ColorSequenceKeypoint.new(0.75, Color3.fromRGB(70, 175, 255)),
                ColorSequenceKeypoint.new(1.00, Color3.fromRGB(165, 95, 255)),
            })
        end

        local function attachDraggable(handle, target, onTap)
            local dragging, moved, dragInput, startPos, startObjPos = false, false, nil, nil, nil
            Util.trackConn(handle.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    dragging, moved, dragInput, startPos, startObjPos = true, false, input, input.Position, target.Position
                end
            end))
            Util.trackConn(Svc.UIS.InputChanged:Connect(function(input)
                if not dragging or not State.active then return end
                if input == dragInput or input.UserInputType == Enum.UserInputType.MouseMovement then
                    local delta = input.Position - startPos
                    if delta.Magnitude > 8 then moved = true end
                    if moved then
                        target.Position = UDim2.new(startObjPos.X.Scale, startObjPos.X.Offset + delta.X, startObjPos.Y.Scale, startObjPos.Y.Offset + delta.Y)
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

        local function loadLogoInto(imgLbl, fallbackLbl)
            task.spawn(function()
                local loaded = false
                local customAsset = getcustomasset or getsynasset
                if customAsset and writefile and req then
                    local ok, res = pcall(function() return req({ Url = CFG.LOGO_URL, Method = "GET" }) end)
                    local body = ok and res and (res.Body or res.body)
                    if body and #body > 0 and pcall(function() writefile(CFG.LOGO_FILE, body) end) then
                        local got, asset = pcall(customAsset, CFG.LOGO_FILE)
                        if got and asset and asset ~= "" and State.active and imgLbl.Parent then
                            imgLbl.Image, imgLbl.ScaleType, loaded = asset, Enum.ScaleType.Crop, true
                        end
                    end
                end
                if not loaded and CFG.LOGO_IMAGE_ID ~= "" and State.active and imgLbl.Parent then
                    imgLbl.Image, imgLbl.ScaleType, loaded = CFG.LOGO_IMAGE_ID, Enum.ScaleType.Crop, true
                end
                if loaded and State.active and fallbackLbl and fallbackLbl.Parent then fallbackLbl.Visible = false end
            end)
        end

        local parent = (gethui and gethui()) or Svc.CoreGui
        local gui = Instance.new("ScreenGui")
        gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset, gui.DisplayOrder, gui.ZIndexBehavior = "UsagiHub_Gui", false, true, 999, Enum.ZIndexBehavior.Sibling
        if not pcall(function() gui.Parent = parent end) or not gui.Parent then gui.Parent = player:WaitForChild("PlayerGui") end
        State.guiRef = gui

        local logoBtn = Instance.new("ImageButton", gui)
        logoBtn.Name, logoBtn.AnchorPoint, logoBtn.Size, logoBtn.Position = "ToggleLogo", Vector2.new(0.5, 0.5), UDim2.new(0, 46, 0, 46), UDim2.new(0.055, 0, 0.22, 0)
        logoBtn.BackgroundColor3, logoBtn.BorderSizePixel, logoBtn.AutoButtonColor, logoBtn.ZIndex = Color3.fromRGB(16, 18, 28), 0, false, 10
        addCorner(logoBtn, 99)
        local logoScale = Instance.new("UIScale", logoBtn)
        local logoStroke = addStroke(logoBtn, 2.4, Color3.new(1, 1, 1))
        local logoGrad = Instance.new("UIGradient", logoStroke)
        logoGrad.Color = makeRainbowSeq()
        local logoFallback = Instance.new("TextLabel", logoBtn)
        logoFallback.Size, logoFallback.BackgroundTransparency, logoFallback.Text, logoFallback.TextColor3, logoFallback.Font, logoFallback.TextSize, logoFallback.ZIndex = UDim2.new(1, 0, 1, 0), 1, "Usagi\nHub", Color3.new(1, 1, 1), Enum.Font.GothamBlack, 9, 11
        loadLogoInto(logoBtn, logoFallback)

        local menu = Instance.new("Frame", gui)
        menu.Name, menu.AnchorPoint, menu.Size, menu.Position = "MainMenu", Vector2.new(0.5, 0.5), UDim2.new(0, 530, 0, 356), UDim2.new(0.5, 0, 0.5, 0)
        menu.BackgroundColor3, menu.BorderSizePixel, menu.Visible, menu.ClipsDescendants, menu.ZIndex = getTheme().bg, 0, false, true, 2
        addCorner(menu, 14)
        local menuScale = Instance.new("UIScale", menu)
        local menuStroke = addStroke(menu, 1.8, Color3.new(1, 1, 1))
        local menuGrad = Instance.new("UIGradient", menuStroke)
        menuGrad.Color = makeRainbowSeq()

        local rot = 0
        Util.trackConn(Svc.Run.RenderStepped:Connect(function(dt)
            if not State.active then return end
            rot = (rot + dt * 95) % 360
            logoGrad.Rotation = rot
            if menu.Visible then menuGrad.Rotation = rot end
        end))

        attachDraggable(logoBtn, logoBtn, function()
            if menu.Visible then
                menu.Visible = false
            else
                local sc = CFG.SCALES[Settings.scaleIdx] or 1
                menuScale.Scale = sc * 0.93
                menu.Visible = true
                tw(menuScale, { Scale = sc }, 0.16)
            end
        end)

        local sidebar = Instance.new("Frame", menu)
        sidebar.Size, sidebar.Position, sidebar.BorderSizePixel = UDim2.new(0, 138, 1, 0), UDim2.new(0, 0, 0, 0), 0
        addCorner(sidebar, 14)
        local sideMask = Instance.new("Frame", sidebar)
        sideMask.Size, sideMask.Position, sideMask.BorderSizePixel = UDim2.new(0, 14, 1, 0), UDim2.new(1, -14, 0, 0), 0
        local sideDiv = Instance.new("Frame", menu)
        sideDiv.Size, sideDiv.Position, sideDiv.BorderSizePixel = UDim2.new(0, 1, 1, 0), UDim2.new(0, 138, 0, 0), 0

        local brandArea = Instance.new("Frame", sidebar)
        brandArea.Size, brandArea.Position, brandArea.BackgroundTransparency = UDim2.new(1, 0, 0, 54), UDim2.new(0, 0, 0, 0), 1
        attachDraggable(brandArea, menu)

        local miniLogo = Instance.new("ImageLabel", brandArea)
        miniLogo.Size, miniLogo.Position, miniLogo.BackgroundColor3, miniLogo.BorderSizePixel = UDim2.new(0, 30, 0, 30), UDim2.new(0, 11, 0.5, -15), Color3.fromRGB(22, 26, 38), 0
        addCorner(miniLogo, 99)
        local miniLogoStroke = addStroke(miniLogo, 1.5, getTheme().accent)
        local miniFallback = Instance.new("TextLabel", miniLogo)
        miniFallback.Size, miniFallback.BackgroundTransparency, miniFallback.Text, miniFallback.TextColor3, miniFallback.Font, miniFallback.TextSize = UDim2.new(1, 0, 1, 0), 1, "UH", Color3.new(1, 1, 1), Enum.Font.GothamBlack, 10
        loadLogoInto(miniLogo, miniFallback)

        local brandTitle = Instance.new("TextLabel", brandArea)
        brandTitle.Size, brandTitle.Position, brandTitle.BackgroundTransparency, brandTitle.Text, brandTitle.TextColor3, brandTitle.Font, brandTitle.TextSize, brandTitle.TextXAlignment = UDim2.new(1, -50, 0, 18), UDim2.new(0, 48, 0, 11), 1, CFG.HUB_NAME, Color3.fromRGB(248, 250, 255), Enum.Font.GothamBlack, 12, Enum.TextXAlignment.Left

        local brandSub = Instance.new("TextLabel", brandArea)
        brandSub.Size, brandSub.Position, brandSub.BackgroundTransparency, brandSub.Text, brandSub.TextColor3, brandSub.Font, brandSub.TextSize, brandSub.TextXAlignment = UDim2.new(1, -50, 0, 14), UDim2.new(0, 48, 0, 28), 1, "Blox Fruits • " .. CFG.HUB_VERSION, Color3.fromRGB(132, 144, 174), Enum.Font.GothamMedium, 8, Enum.TextXAlignment.Left

        local brandLine = Instance.new("Frame", sidebar)
        brandLine.Size, brandLine.Position, brandLine.BorderSizePixel = UDim2.new(1, -20, 0, 1), UDim2.new(0, 10, 0, 54), 0

        local navList = Instance.new("Frame", sidebar)
        navList.Size, navList.Position, navList.BackgroundTransparency = UDim2.new(1, -16, 0, 224), UDim2.new(0, 8, 0, 62), 1
        local navLayout = Instance.new("UIListLayout", navList)
        navLayout.Padding, navLayout.SortOrder = UDim.new(0, 5), Enum.SortOrder.LayoutOrder

        local profCard = Instance.new("Frame", sidebar)
        profCard.Size, profCard.Position, profCard.BorderSizePixel = UDim2.new(1, -16, 0, 46), UDim2.new(0, 8, 1, -54), 0
        addCorner(profCard, 9)
        local profStroke = addStroke(profCard, 1, getTheme().stroke)

        local avatarImg = Instance.new("ImageLabel", profCard)
        avatarImg.Size, avatarImg.Position, avatarImg.BackgroundColor3, avatarImg.BorderSizePixel = UDim2.new(0, 28, 0, 28), UDim2.new(0, 7, 0.5, -14), Color3.fromRGB(30, 36, 52), 0
        addCorner(avatarImg, 99)
        task.spawn(function()
            local ok, url = pcall(function()
                return Svc.Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
            end)
            if ok and url and State.active and avatarImg.Parent then avatarImg.Image = url end
        end)

        local profName = Instance.new("TextLabel", profCard)
        profName.Size, profName.Position, profName.BackgroundTransparency, profName.Text, profName.TextColor3, profName.Font, profName.TextSize, profName.TextXAlignment, profName.TextTruncate = UDim2.new(1, -44, 0, 14), UDim2.new(0, 40, 0, 8), 1, player.Name, Color3.fromRGB(240, 244, 255), Enum.Font.GothamBold, 9, Enum.TextXAlignment.Left, Enum.TextTruncate.AtEnd

        local sideSubLbl = Instance.new("TextLabel", profCard)
        sideSubLbl.Size, sideSubLbl.Position, sideSubLbl.BackgroundTransparency, sideSubLbl.Text, sideSubLbl.TextColor3, sideSubLbl.Font, sideSubLbl.TextSize, sideSubLbl.TextXAlignment = UDim2.new(0, 40, 0, 14), UDim2.new(0, 40, 0, 23), 1, Util.getLocationLabel(), Color3.fromRGB(132, 144, 174), Enum.Font.Gotham, 8, Enum.TextXAlignment.Left
        State.sideSubLblRef = sideSubLbl

        local sidePingLbl = Instance.new("TextLabel", profCard)
        sidePingLbl.AnchorPoint, sidePingLbl.Size, sidePingLbl.Position, sidePingLbl.BackgroundTransparency, sidePingLbl.Text, sidePingLbl.TextColor3, sidePingLbl.Font, sidePingLbl.TextSize, sidePingLbl.TextXAlignment = Vector2.new(1, 0), UDim2.new(0, 38, 0, 14), UDim2.new(1, -6, 0, 23), 1, "--ms", Color3.fromRGB(100, 232, 156), Enum.Font.GothamBlack, 8, Enum.TextXAlignment.Right
        State.sidePingLblRef = sidePingLbl

        local rightArea = Instance.new("Frame", menu)
        rightArea.Size, rightArea.Position, rightArea.BackgroundTransparency = UDim2.new(1, -139, 1, 0), UDim2.new(0, 139, 0, 0), 1

        local topBar = Instance.new("Frame", rightArea)
        topBar.Size, topBar.Position, topBar.BackgroundTransparency = UDim2.new(1, 0, 0, 50), UDim2.new(0, 0, 0, 0), 1
        attachDraggable(topBar, menu)

        local headTitle = Instance.new("TextLabel", topBar)
        headTitle.Size, headTitle.Position, headTitle.BackgroundTransparency, headTitle.Text, headTitle.TextColor3, headTitle.Font, headTitle.TextSize, headTitle.TextXAlignment = UDim2.new(1, -56, 0, 20), UDim2.new(0, 14, 0, 8), 1, "Sea Event", Color3.fromRGB(248, 250, 255), Enum.Font.GothamBlack, 14, Enum.TextXAlignment.Left

        local headSub = Instance.new("TextLabel", topBar)
        headSub.Size, headSub.Position, headSub.BackgroundTransparency, headSub.Text, headSub.TextColor3, headSub.Font, headSub.TextSize, headSub.TextXAlignment, headSub.TextTruncate = UDim2.new(1, -56, 0, 14), UDim2.new(0, 14, 0, 27), 1, "", Color3.fromRGB(132, 146, 178), Enum.Font.Gotham, 9, Enum.TextXAlignment.Left, Enum.TextTruncate.AtEnd

        local minBtn = Instance.new("TextButton", topBar)
        minBtn.AnchorPoint, minBtn.Size, minBtn.Position, minBtn.BackgroundColor3, minBtn.Text, minBtn.TextColor3, minBtn.Font, minBtn.TextSize = Vector2.new(1, 0.5), UDim2.new(0, 28, 0, 26), UDim2.new(1, -12, 0.5, 0), Color3.fromRGB(30, 36, 52), "—", Color3.fromRGB(220, 226, 244), Enum.Font.GothamBold, 14
        addCorner(minBtn, 7)
        minBtn.MouseButton1Click:Connect(function() menu.Visible = false end)

        local headLine = Instance.new("Frame", rightArea)
        headLine.Size, headLine.Position, headLine.BorderSizePixel = UDim2.new(1, -24, 0, 1), UDim2.new(0, 12, 0, 50), 0

        local hintLbl = Instance.new("TextLabel", rightArea)
        hintLbl.Size, hintLbl.Position, hintLbl.BackgroundTransparency, hintLbl.Text, hintLbl.TextColor3, hintLbl.Font, hintLbl.TextSize, hintLbl.TextXAlignment, hintLbl.TextTruncate = UDim2.new(1, -24, 0, 14), UDim2.new(0, 12, 0, 54), 1, "", Color3.fromRGB(122, 138, 174), Enum.Font.GothamMedium, 8, Enum.TextXAlignment.Left, Enum.TextTruncate.AtEnd

        local footLine = Instance.new("Frame", rightArea)
        footLine.Size, footLine.Position, footLine.BorderSizePixel = UDim2.new(1, -24, 0, 1), UDim2.new(0, 12, 1, -44), 0

        local footer = Instance.new("Frame", rightArea)
        footer.Size, footer.Position, footer.BackgroundTransparency = UDim2.new(1, -24, 0, 32), UDim2.new(0, 12, 1, -38), 1

        local statusLbl = Instance.new("TextLabel", footer)
        statusLbl.Size, statusLbl.BackgroundTransparency, statusLbl.TextColor3, statusLbl.Font, statusLbl.TextSize, statusLbl.TextXAlignment, statusLbl.TextTruncate = UDim2.new(1, -124, 1, 0), 1, Color3.fromRGB(196, 210, 236), Enum.Font.GothamBold, 8, Enum.TextXAlignment.Left, Enum.TextTruncate.AtEnd
        State.statusLblRef = statusLbl

        local checkBtn = Instance.new("TextButton", footer)
        checkBtn.AnchorPoint, checkBtn.Size, checkBtn.Position, checkBtn.Text, checkBtn.TextColor3, checkBtn.Font, checkBtn.TextSize = Vector2.new(1, 0.5), UDim2.new(0, 62, 0, 26), UDim2.new(1, -56, 0.5, 0), "CHECK", Color3.new(1, 1, 1), Enum.Font.GothamBlack, 9
        addCorner(checkBtn, 7)

        local stopBtn = Instance.new("TextButton", footer)
        stopBtn.AnchorPoint, stopBtn.Size, stopBtn.Position, stopBtn.BackgroundColor3, stopBtn.Text, stopBtn.TextColor3, stopBtn.Font, stopBtn.TextSize = Vector2.new(1, 0.5), UDim2.new(0, 50, 0, 26), UDim2.new(1, 0, 0.5, 0), Color3.fromRGB(205, 58, 68), "TẮT", Color3.new(1, 1, 1), Enum.Font.GothamBlack, 9
        addCorner(stopBtn, 7)

        local function registerTheme(fn) table.insert(UI.themeCallbacks, fn) end
        local function applyVisuals()
            local th = getTheme()
            local sc = CFG.SCALES[Settings.scaleIdx] or 1
            menu.BackgroundColor3, menuScale.Scale, logoScale.Scale = th.bg, sc, sc
            sidebar.BackgroundColor3, sideMask.BackgroundColor3 = th.sidebar, th.sidebar
            sideDiv.BackgroundColor3, brandLine.BackgroundColor3, headLine.BackgroundColor3, footLine.BackgroundColor3 = th.stroke, th.stroke, th.stroke, th.stroke
            profCard.BackgroundColor3, profStroke.Color, miniLogoStroke.Color = th.card, th.stroke, th.accent
            minBtn.BackgroundColor3, checkBtn.BackgroundColor3 = th.card, th.accent
            for _, p in pairs(UI.pages) do p.ScrollBarImageColor3 = th.accent end
            for key, item in pairs(UI.tabItems) do
                local active = (key == UI.activeTab)
                item.btn.BackgroundColor3 = active and th.card or th.sidebar
                item.btn.BackgroundTransparency = active and 0 or 1
                item.stroke.Color = active and th.accent or th.stroke
                item.stroke.Transparency = active and 0.45 or 1
                item.bar.BackgroundColor3 = th.accent
                item.bar.Visible = active
                item.lbl.TextColor3 = active and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(160, 172, 198)
            end
            for _, fn in ipairs(UI.themeCallbacks) do fn(th) end
        end
        State.applyVisualsRef = applyVisuals

        local function createPage(name)
            local p = Instance.new("ScrollingFrame", rightArea)
            p.Name, p.Size, p.Position, p.BackgroundTransparency, p.BorderSizePixel = name, UDim2.new(1, -20, 1, -120), UDim2.new(0, 12, 0, 72), 1, 0
            p.ScrollBarThickness, p.ScrollBarImageColor3, p.CanvasSize, p.AutomaticCanvasSize, p.Visible = 3, getTheme().accent, UDim2.new(0, 0, 0, 0), Enum.AutomaticSize.Y, false
            local pad = Instance.new("UIPadding", p)
            pad.PaddingRight, pad.PaddingBottom, pad.PaddingTop = UDim.new(0, 8), UDim.new(0, 8), UDim.new(0, 2)
            local layout = Instance.new("UIListLayout", p)
            layout.Padding, layout.SortOrder = UDim.new(0, 6), Enum.SortOrder.LayoutOrder
            UI.pages[name] = p
            return p
        end

        local function addSection(page, titleText, order)
            local f = Instance.new("Frame", page)
            f.LayoutOrder, f.Size, f.BackgroundTransparency = order, UDim2.new(1, 0, 0, 18), 1
            local lbl = Instance.new("TextLabel", f)
            lbl.Size, lbl.Position, lbl.BackgroundTransparency, lbl.Text, lbl.Font, lbl.TextSize, lbl.TextXAlignment = UDim2.new(1, 0, 1, 0), UDim2.new(0, 2, 0, 0), 1, string.upper(titleText), Enum.Font.GothamBlack, 9, Enum.TextXAlignment.Left
            registerTheme(function(th) lbl.TextColor3 = th.accent end)
            lbl.TextColor3 = getTheme().accent
        end

        local function addInfoCard(page, titleText, initBody, order)
            local th = getTheme()
            local card = Instance.new("Frame", page)
            card.LayoutOrder, card.Size, card.BackgroundColor3, card.BorderSizePixel = order, UDim2.new(1, 0, 0, 50), th.card, 0
            addCorner(card, 9)
            local st = addStroke(card, 1, th.stroke)
            local t = Instance.new("TextLabel", card)
            t.Size, t.Position, t.BackgroundTransparency, t.Text, t.TextColor3, t.Font, t.TextSize, t.TextXAlignment = UDim2.new(1, -20, 0, 16), UDim2.new(0, 11, 0, 7), 1, titleText, Color3.fromRGB(240, 245, 255), Enum.Font.GothamBold, 10, Enum.TextXAlignment.Left
            local b = Instance.new("TextLabel", card)
            b.Size, b.Position, b.BackgroundTransparency, b.Text, b.TextColor3, b.Font, b.TextSize, b.TextXAlignment, b.TextTruncate = UDim2.new(1, -20, 0, 16), UDim2.new(0, 11, 0, 25), 1, initBody, Color3.fromRGB(165, 182, 214), Enum.Font.GothamMedium, 9, Enum.TextXAlignment.Left, Enum.TextTruncate.AtEnd
            registerTheme(function(nt) card.BackgroundColor3, st.Color = nt.card, nt.stroke end)
            return b
        end

        local function makeCardWrapper(page, order)
            local wrap = Instance.new("Frame", page)
            wrap.LayoutOrder, wrap.Size, wrap.AutomaticSize, wrap.BackgroundTransparency = order, UDim2.new(1, 0, 0, 0), Enum.AutomaticSize.Y, 1
            local wl = Instance.new("UIListLayout", wrap)
            wl.Padding, wl.SortOrder = UDim.new(0, 4), Enum.SortOrder.LayoutOrder
            local row = Instance.new("Frame", wrap)
            row.LayoutOrder, row.Size, row.BackgroundColor3, row.BorderSizePixel = 1, UDim2.new(1, 0, 0, 40), getTheme().card, 0
            addCorner(row, 9)
            local rowStroke = addStroke(row, 1, getTheme().stroke)
            return wrap, row, rowStroke
        end

        local function makeDropPill(row, rightOffset, width, initText)
            local th = getTheme()
            local btn = Instance.new("TextButton", row)
            btn.AnchorPoint, btn.Size, btn.Position, btn.BackgroundColor3, btn.AutoButtonColor, btn.Text = Vector2.new(1, 0.5), UDim2.new(0, width, 0, 24), UDim2.new(1, -rightOffset, 0.5, 0), th.drawer, false, ""
            addCorner(btn, 6)
            local st = addStroke(btn, 1, th.stroke)
            local txt = Instance.new("TextLabel", btn)
            txt.Size, txt.Position, txt.BackgroundTransparency, txt.Text, txt.TextColor3, txt.Font, txt.TextSize, txt.TextXAlignment, txt.TextTruncate = UDim2.new(1, -20, 1, 0), UDim2.new(0, 6, 0, 0), 1, initText, Color3.fromRGB(224, 232, 248), Enum.Font.GothamBold, 9, Enum.TextXAlignment.Center, Enum.TextTruncate.AtEnd
            local arr = Instance.new("TextLabel", btn)
            arr.AnchorPoint, arr.Size, arr.Position, arr.BackgroundTransparency, arr.Text, arr.TextColor3, arr.Font, arr.TextSize = Vector2.new(1, 0.5), UDim2.new(0, 14, 1, 0), UDim2.new(1, -2, 0.5, 0), 1, "▼", Color3.fromRGB(165, 180, 212), Enum.Font.GothamBold, 7
            return btn, st, txt, arr
        end

        local function makeMultiDrawer(wrap, options, filterTbl, onUpdate)
            local th = getTheme()
            local drawer = Instance.new("Frame", wrap)
            drawer.LayoutOrder, drawer.Size, drawer.AutomaticSize, drawer.BackgroundColor3, drawer.BorderSizePixel, drawer.Visible = 2, UDim2.new(1, 0, 0, 0), Enum.AutomaticSize.Y, th.drawer, 0, false
            addCorner(drawer, 9)
            local dStroke = addStroke(drawer, 1, th.stroke)
            local pad = Instance.new("UIPadding", drawer)
            pad.PaddingTop, pad.PaddingBottom, pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 6), UDim.new(0, 6), UDim.new(0, 8), UDim.new(0, 8)
            local dl = Instance.new("UIListLayout", drawer)
            dl.Padding, dl.SortOrder = UDim.new(0, 4), Enum.SortOrder.LayoutOrder

            local bar = Instance.new("Frame", drawer)
            bar.LayoutOrder, bar.Size, bar.BackgroundTransparency = 0, UDim2.new(1, 0, 0, 20), 1
            local allBtn = Instance.new("TextButton", bar)
            allBtn.Size, allBtn.Position, allBtn.BackgroundColor3, allBtn.Text, allBtn.TextColor3, allBtn.Font, allBtn.TextSize = UDim2.new(0, 72, 1, 0), UDim2.new(0, 0, 0, 0), th.card, "Chọn hết", Color3.fromRGB(190, 224, 255), Enum.Font.GothamBold, 8
            addCorner(allBtn, 5)
            local noneBtn = Instance.new("TextButton", bar)
            noneBtn.Size, noneBtn.Position, noneBtn.BackgroundColor3, noneBtn.Text, noneBtn.TextColor3, noneBtn.Font, noneBtn.TextSize = UDim2.new(0, 62, 1, 0), UDim2.new(0, 78, 0, 0), th.card, "Bỏ hết", Color3.fromRGB(235, 175, 180), Enum.Font.GothamBold, 8
            addCorner(noneBtn, 5)

            local optRefs = {}
            local function countSelected()
                local c = 0
                for _, o in ipairs(options) do if filterTbl[o.key] then c = c + 1 end end
                return c
            end
            local function refresh()
                local nt = getTheme()
                for _, r in ipairs(optRefs) do
                    local on = filterTbl[r.key] == true
                    r.box.BackgroundColor3 = on and nt.accent or nt.card
                    r.boxStroke.Color = on and nt.accent or nt.stroke
                    r.chk.Visible = on
                    r.lbl.TextColor3 = on and Color3.fromRGB(246, 248, 255) or Color3.fromRGB(150, 162, 188)
                end
                if onUpdate then onUpdate(countSelected(), #options) end
            end

            for i, opt in ipairs(options) do
                local ob = Instance.new("TextButton", drawer)
                ob.LayoutOrder, ob.Size, ob.BackgroundColor3, ob.AutoButtonColor, ob.Text = i, UDim2.new(1, 0, 0, 26), th.card, false, ""
                addCorner(ob, 6)
                local box = Instance.new("Frame", ob)
                box.Size, box.Position, box.BackgroundColor3, box.BorderSizePixel = UDim2.new(0, 16, 0, 16), UDim2.new(0, 7, 0.5, -8), th.card, 0
                addCorner(box, 4)
                local boxStroke = addStroke(box, 1.2, th.stroke)
                local chk = Instance.new("TextLabel", box)
                chk.Size, chk.BackgroundTransparency, chk.Text, chk.TextColor3, chk.Font, chk.TextSize = UDim2.new(1, 0, 1, 0), 1, "✓", Color3.new(1, 1, 1), Enum.Font.GothamBlack, 11
                local lbl = Instance.new("TextLabel", ob)
                lbl.Size, lbl.Position, lbl.BackgroundTransparency, lbl.Text, lbl.Font, lbl.TextSize, lbl.TextXAlignment = UDim2.new(1, -34, 1, 0), UDim2.new(0, 30, 0, 0), 1, opt.label, Enum.Font.GothamMedium, 10, Enum.TextXAlignment.Left
                table.insert(optRefs, { key = opt.key, btn = ob, box = box, boxStroke = boxStroke, chk = chk, lbl = lbl })
                ob.MouseButton1Click:Connect(function()
                    filterTbl[opt.key] = not filterTbl[opt.key]
                    refresh()
                    Util.saveConfig()
                end)
            end

            allBtn.MouseButton1Click:Connect(function()
                for _, o in ipairs(options) do filterTbl[o.key] = true end
                refresh(); Util.saveConfig()
            end)
            noneBtn.MouseButton1Click:Connect(function()
                for _, o in ipairs(options) do filterTbl[o.key] = false end
                refresh(); Util.saveConfig()
            end)

            registerTheme(function(nt)
                drawer.BackgroundColor3, dStroke.Color = nt.drawer, nt.stroke
                allBtn.BackgroundColor3, noneBtn.BackgroundColor3 = nt.card, nt.card
                for _, r in ipairs(optRefs) do r.btn.BackgroundColor3 = nt.card end
                refresh()
            end)
            refresh()
            return drawer, countSelected
        end

        local function makeTriRow(page, labelText, modeKey, order, multiOpts, filterTbl)
            local wrap, row, rowStroke = makeCardWrapper(page, order)
            local dot = Instance.new("Frame", row)
            dot.Size, dot.Position, dot.BorderSizePixel = UDim2.new(0, 7, 0, 7), UDim2.new(0, 11, 0.5, -3), 0
            addCorner(dot, 99)

            local hasMulti = (multiOpts ~= nil and filterTbl ~= nil)
            local lbl = Instance.new("TextLabel", row)
            lbl.Size, lbl.Position, lbl.BackgroundTransparency = UDim2.new(1, hasMulti and -140 or -80, 1, 0), UDim2.new(0, 24, 0, 0), 1
            lbl.Text, lbl.TextColor3, lbl.Font, lbl.TextSize, lbl.TextXAlignment, lbl.TextTruncate = labelText, Color3.fromRGB(244, 246, 255), Enum.Font.GothamBold, 10, Enum.TextXAlignment.Left, Enum.TextTruncate.AtEnd

            local modeBtn = Instance.new("TextButton", row)
            modeBtn.AnchorPoint, modeBtn.Size, modeBtn.Position, modeBtn.AutoButtonColor, modeBtn.Font, modeBtn.TextSize, modeBtn.TextColor3 = Vector2.new(1, 0.5), UDim2.new(0, 44, 0, 24), UDim2.new(1, -9, 0.5, 0), false, Enum.Font.GothamBlack, 9, Color3.new(1, 1, 1)
            addCorner(modeBtn, 6)

            local open, dropBtn, dropStroke, dropTxt, dropArr = false, nil, nil, nil, nil
            local function styleRow()
                local th, m = getTheme(), Mode[modeKey]
                row.BackgroundColor3 = th.card
                rowStroke.Color = open and th.accent or (m == 1 and Color3.fromRGB(48, 118, 210) or (m == 2 and Color3.fromRGB(215, 130, 38) or th.stroke))
                if m == 0 then
                    modeBtn.BackgroundColor3, modeBtn.Text, dot.BackgroundColor3 = Color3.fromRGB(58, 64, 82), "OFF", Color3.fromRGB(98, 106, 128)
                elseif m == 1 then
                    modeBtn.BackgroundColor3, modeBtn.Text, dot.BackgroundColor3 = Color3.fromRGB(46, 128, 238), "NOTI", Color3.fromRGB(78, 178, 255)
                else
                    modeBtn.BackgroundColor3, modeBtn.Text, dot.BackgroundColor3 = Color3.fromRGB(240, 145, 38), "TAG", Color3.fromRGB(255, 188, 68)
                end
                if dropBtn then
                    dropBtn.BackgroundColor3 = th.drawer
                    dropStroke.Color = open and th.accent or th.stroke
                    dropArr.Text = open and "▲" or "▼"
                    dropArr.TextColor3 = open and th.accent or Color3.fromRGB(165, 180, 212)
                end
            end

            if hasMulti then
                dropBtn, dropStroke, dropTxt, dropArr = makeDropPill(row, 59, 52, "0/0")
                local drawer = makeMultiDrawer(wrap, multiOpts, filterTbl, function(cnt, total)
                    dropTxt.Text = string.format("%d/%d", cnt, total)
                    dropTxt.TextColor3 = (cnt == 0) and Color3.fromRGB(220, 110, 115) or Color3.fromRGB(224, 234, 252)
                end)
                dropBtn.MouseButton1Click:Connect(function()
                    open = not open
                    drawer.Visible = open
                    styleRow()
                end)
            end

            modeBtn.MouseButton1Click:Connect(function()
                Mode[modeKey] = (Mode[modeKey] + 1) % 3
                styleRow()
                Util.saveConfig()
            end)
            registerTheme(styleRow)
            styleRow()
        end

        local function makeToggleRow(page, labelText, settingKey, order, onToggle, multiOpts, filterTbl)
            local wrap, row, rowStroke = makeCardWrapper(page, order)
            local hasMulti = (multiOpts ~= nil and filterTbl ~= nil)
            local lbl = Instance.new("TextLabel", row)
            lbl.Size, lbl.Position, lbl.BackgroundTransparency = UDim2.new(1, hasMulti and -122 or -64, 1, 0), UDim2.new(0, 12, 0, 0), 1
            lbl.Text, lbl.TextColor3, lbl.Font, lbl.TextSize, lbl.TextXAlignment, lbl.TextTruncate = labelText, Color3.fromRGB(244, 246, 255), Enum.Font.GothamBold, 10, Enum.TextXAlignment.Left, Enum.TextTruncate.AtEnd

            local track = Instance.new("TextButton", row)
            track.AnchorPoint, track.Size, track.Position, track.AutoButtonColor, track.Text = Vector2.new(1, 0.5), UDim2.new(0, 38, 0, 20), UDim2.new(1, -10, 0.5, 0), false, ""
            addCorner(track, 99)
            local thumb = Instance.new("Frame", track)
            thumb.AnchorPoint, thumb.Size, thumb.BackgroundColor3, thumb.BorderSizePixel = Vector2.new(0, 0.5), UDim2.new(0, 14, 0, 14), Color3.new(1, 1, 1), 0
            addCorner(thumb, 99)

            local open, dropBtn, dropStroke, dropTxt, dropArr = false, nil, nil, nil, nil
            local function styleToggle(animate)
                local th, on = getTheme(), Settings[settingKey] == true
                row.BackgroundColor3 = th.card
                rowStroke.Color = open and th.accent or th.stroke
                local bgCol = on and Color3.fromRGB(40, 190, 112) or Color3.fromRGB(62, 68, 86)
                local posGoal = on and UDim2.new(0, 21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
                if animate then
                    tw(track, { BackgroundColor3 = bgCol }, 0.14)
                    tw(thumb, { Position = posGoal }, 0.14)
                else
                    track.BackgroundColor3, thumb.Position = bgCol, posGoal
                end
                if dropBtn then
                    dropBtn.BackgroundColor3 = th.drawer
                    dropStroke.Color = open and th.accent or th.stroke
                    dropArr.Text = open and "▲" or "▼"
                    dropArr.TextColor3 = open and th.accent or Color3.fromRGB(165, 180, 212)
                end
            end

            if hasMulti then
                dropBtn, dropStroke, dropTxt, dropArr = makeDropPill(row, 55, 52, "0/0")
                local drawer = makeMultiDrawer(wrap, multiOpts, filterTbl, function(cnt, total)
                    dropTxt.Text = string.format("%d/%d", cnt, total)
                    dropTxt.TextColor3 = (cnt == 0) and Color3.fromRGB(220, 110, 115) or Color3.fromRGB(224, 234, 252)
                end)
                dropBtn.MouseButton1Click:Connect(function()
                    open = not open
                    drawer.Visible = open
                    styleToggle(false)
                end)
            end

            track.MouseButton1Click:Connect(function()
                Settings[settingKey] = not Settings[settingKey]
                styleToggle(true)
                if onToggle then onToggle(Settings[settingKey]) end
                Util.saveConfig()
            end)
            registerTheme(function() styleToggle(false) end)
            styleToggle(false)
        end

        local function makeSelectRow(page, labelText, items, getIdx, onSelect, order)
            local wrap, row, rowStroke = makeCardWrapper(page, order)
            local lbl = Instance.new("TextLabel", row)
            lbl.Size, lbl.Position, lbl.BackgroundTransparency = UDim2.new(1, -134, 1, 0), UDim2.new(0, 12, 0, 0), 1
            lbl.Text, lbl.TextColor3, lbl.Font, lbl.TextSize, lbl.TextXAlignment, lbl.TextTruncate = labelText, Color3.fromRGB(244, 246, 255), Enum.Font.GothamBold, 10, Enum.TextXAlignment.Left, Enum.TextTruncate.AtEnd

            local curItem = items[getIdx()] or items[1]
            local dropBtn, dropStroke, dropTxt, dropArr = makeDropPill(row, 10, 112, curItem.label)

            local drawer = Instance.new("Frame", wrap)
            drawer.LayoutOrder, drawer.Size, drawer.AutomaticSize, drawer.BackgroundColor3, drawer.BorderSizePixel, drawer.Visible = 2, UDim2.new(1, 0, 0, 0), Enum.AutomaticSize.Y, getTheme().drawer, 0, false
            addCorner(drawer, 9)
            local dStroke = addStroke(drawer, 1, getTheme().stroke)
            local pad = Instance.new("UIPadding", drawer)
            pad.PaddingTop, pad.PaddingBottom, pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 6), UDim.new(0, 6), UDim.new(0, 8), UDim.new(0, 8)
            local dl = Instance.new("UIListLayout", drawer)
            dl.Padding, dl.SortOrder = UDim.new(0, 4), Enum.SortOrder.LayoutOrder

            local open = false
            local optRefs = {}
            local function styleSelect()
                local th, activeIdx = getTheme(), getIdx()
                row.BackgroundColor3, rowStroke.Color = th.card, open and th.accent or th.stroke
                dropBtn.BackgroundColor3, dropStroke.Color = th.drawer, open and th.accent or th.stroke
                dropArr.Text, dropArr.TextColor3 = open and "▲" or "▼", open and th.accent or Color3.fromRGB(165, 180, 212)
                dropTxt.Text = (items[activeIdx] or items[1]).label
                drawer.BackgroundColor3, dStroke.Color = th.drawer, th.stroke
                for _, r in ipairs(optRefs) do
                    local sel = (r.idx == activeIdx)
                    r.btn.BackgroundColor3 = th.card
                    r.btnStroke.Color = sel and th.accent or th.stroke
                    r.btnStroke.Transparency = sel and 0.2 or 0.75
                    r.lbl.TextColor3 = sel and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(162, 174, 200)
                    r.chk.Visible = sel
                end
            end

            for i, it in ipairs(items) do
                local ob = Instance.new("TextButton", drawer)
                ob.LayoutOrder, ob.Size, ob.BackgroundColor3, ob.AutoButtonColor, ob.Text = i, UDim2.new(1, 0, 0, 26), getTheme().card, false, ""
                addCorner(ob, 6)
                local bs = addStroke(ob, 1, getTheme().stroke)
                local hasSwatch = (it.swatch ~= nil)
                if hasSwatch then
                    local sw = Instance.new("Frame", ob)
                    sw.Size, sw.Position, sw.BackgroundColor3, sw.BorderSizePixel = UDim2.new(0, 12, 0, 12), UDim2.new(0, 8, 0.5, -6), it.swatch, 0
                    addCorner(sw, 99)
                end
                local ol = Instance.new("TextLabel", ob)
                ol.Size, ol.Position, ol.BackgroundTransparency, ol.Text, ol.Font, ol.TextSize, ol.TextXAlignment = UDim2.new(1, -48, 1, 0), UDim2.new(0, hasSwatch and 26 or 10, 0, 0), 1, it.label, Enum.Font.GothamMedium, 10, Enum.TextXAlignment.Left
                local chk = Instance.new("TextLabel", ob)
                chk.AnchorPoint, chk.Size, chk.Position, chk.BackgroundTransparency, chk.Text, chk.TextColor3, chk.Font, chk.TextSize = Vector2.new(1, 0.5), UDim2.new(0, 18, 1, 0), UDim2.new(1, -6, 0.5, 0), 1, "✓", Color3.fromRGB(110, 235, 165), Enum.Font.GothamBlack, 11
                table.insert(optRefs, { idx = i, btn = ob, btnStroke = bs, lbl = ol, chk = chk })
                ob.MouseButton1Click:Connect(function()
                    onSelect(i)
                    open = false
                    drawer.Visible = false
                    styleSelect()
                    Util.saveConfig()
                end)
            end

            dropBtn.MouseButton1Click:Connect(function()
                open = not open
                drawer.Visible = open
                styleSelect()
            end)
            registerTheme(styleSelect)
            styleSelect()
        end

        local function makeActionRow(page, labelText, btnText, order, onClick)
            local _, row, rowStroke = makeCardWrapper(page, order)
            local lbl = Instance.new("TextLabel", row)
            lbl.Size, lbl.Position, lbl.BackgroundTransparency = UDim2.new(1, -92, 1, 0), UDim2.new(0, 12, 0, 0), 1
            lbl.Text, lbl.TextColor3, lbl.Font, lbl.TextSize, lbl.TextXAlignment, lbl.TextTruncate = labelText, Color3.fromRGB(244, 246, 255), Enum.Font.GothamBold, 10, Enum.TextXAlignment.Left, Enum.TextTruncate.AtEnd
            local act = Instance.new("TextButton", row)
            act.AnchorPoint, act.Size, act.Position, act.Text, act.TextColor3, act.Font, act.TextSize = Vector2.new(1, 0.5), UDim2.new(0, 68, 0, 24), UDim2.new(1, -10, 0.5, 0), btnText, Color3.new(1, 1, 1), Enum.Font.GothamBlack, 9
            addCorner(act, 6)
            registerTheme(function(th) row.BackgroundColor3, rowStroke.Color, act.BackgroundColor3 = th.card, th.stroke, th.accent end)
            row.BackgroundColor3, rowStroke.Color, act.BackgroundColor3 = getTheme().card, getTheme().stroke, getTheme().accent
            act.MouseButton1Click:Connect(function() onClick(act) end)
        end

        local islandAlertOpts = {
            { key = "skyward",  label = "☁️  Skyward" },
            { key = "demonic",  label = "😈  Demonic" },
            { key = "crystal",  label = "💎  Crystal" },
            { key = "burning",  label = "🔥  Burning" },
            { key = "dragonic", label = "🐉  Dragonic" },
            { key = "fullmoon", label = "🌕  Full Moon (4/8)" },
            { key = "nearmoon", label = "🌖  Cận Full Moon (3/8)" },
        }
        local espIslandOpts = {
            { key = "skyward",  label = "☁️  Skyward" },
            { key = "demonic",  label = "😈  Demonic" },
            { key = "crystal",  label = "💎  Crystal" },
            { key = "burning",  label = "🔥  Burning" },
            { key = "dragonic", label = "🐉  Dragonic" },
        }
        local killOpts = {
            { key = "SB", label = "🌊  Sea Beast" },
            { key = "TS", label = "🦈  Terrorshark" },
        }
        local milestoneOpts = {
            { key = "beli", label = "💰  Mốc 2 Triệu Beli" },
            { key = "frag", label = "🟣  Mốc 4 Nghìn Fragments" },
        }
        local resetOpts = {
            { key = "anti_kick", label = "🛡️  Anti-Kick / Anti-Rubber" },
            { key = "max_tiki",  label = "📍  Quá 90km xa Tiki" },
            { key = "lost_boat", label = "⛵  Mất thuyền (lỗi / >3p)" },
            { key = "far_boat",  label = "📏  Đi xa thuyền (3k–5km)" },
            { key = "dungeon",   label = "🏰  Reset trong Dungeon" },
            { key = "manual",    label = "👤  Chủ tự reset" },
        }
        local dungeonOpts = {
            { key = "floor", label = "🚪  Qua màn (Màn X/Y)" },
            { key = "clear", label = "✅  Hoàn thành Dungeon" },
        }
        local themeItems = {}
        for _, th in ipairs(CFG.THEMES) do table.insert(themeItems, { label = th.name, swatch = th.accent }) end
        local scaleItems = {}
        for _, sc in ipairs(CFG.SCALES) do table.insert(scaleItems, { label = string.format("%.0f%%", sc * 100) }) end
        local speedItems = {}
        for _, sp in ipairs(CFG.GRAB_SPEEDS) do table.insert(speedItems, { label = tostring(sp) .. " st/s" }) end

        local pSea = createPage("Sea")
        addSection(pSea, "Thông báo sự kiện biển", 1)
        makeTriRow(pSea, "Hạ Sea Beast / Terrorshark", "Kill", 2, killOpts, Settings.killFilter)
        makeTriRow(pSea, "Đảo sự kiện (5 đảo) & Moon", "Island", 3, islandAlertOpts, Settings.islandAlertFilter)
        makeTriRow(pSea, "Mốc Beli / Fragments", "Milestone", 4, milestoneOpts, Settings.milestoneFilter)
        makeTriRow(pSea, "Reset nhân vật (lý do)", "Reset", 5, resetOpts, Settings.resetAlertFilter)
        makeTriRow(pSea, "Văng game (Disconnect)", "Disconnect", 6)

        local pDungeon = createPage("Dungeon")
        addSection(pDungeon, "Trạng thái hiện tại", 1)
        State.dungeonCardLblRef = addInfoCard(pDungeon, "Tiến độ Dungeon", "Lượt: #0  •  Màn -  •  NL: --  •  Frag: f0", 2)
        addSection(pDungeon, "Thông báo Dungeon", 3)
        makeTriRow(pDungeon, "Qua màn / Xong Dungeon", "DungeonFloor", 4, dungeonOpts, Settings.dungeonAlertFilter)
        makeTriRow(pDungeon, "Thiếu năng lượng (<10/50)", "DungeonEnergy", 5)

        local pFruit = createPage("Fruit")
        addSection(pFruit, "Thông báo trái ác quỷ", 1)
        makeTriRow(pFruit, "Trái dư / random trong người", "FruitHeld", 2)
        makeTriRow(pFruit, "Trái spawn trên bản đồ", "FruitSpawn", 3)
        addSection(pFruit, "Tự động nhặt trái", 4)
        makeToggleRow(pFruit, "Tự nhặt trái spawn", "autoGrabFruit", 5, function(on) if not on then Util.cleanupGrabState(); State.isGrabbingFruit = false end end)
        makeSelectRow(pFruit, "Tốc độ bay nhặt", speedItems, function() return Settings.grabSpeedIdx end, function(idx) Settings.grabSpeedIdx = idx end, 6)

        local pESP = createPage("ESP")
        addSection(pESP, "Hiển thị ESP trên màn hình", 1)
        makeToggleRow(pESP, "ESP Đảo sự kiện biển", "espIsland", 2, nil, espIslandOpts, Settings.espIslandFilter)
        makeToggleRow(pESP, "ESP Thuyền của tôi", "espBoat", 3)
        makeToggleRow(pESP, "ESP Trái ác quỷ spawn", "espFruit", 4)
        makeToggleRow(pESP, "ESP Sea Beast / Terrorshark", "espSeaEnemy", 5, nil, killOpts, Settings.espEnemyFilter)

        local pSetting = createPage("Setting")
        addSection(pSetting, "Bảo vệ & Anti-Kick", 1)
        makeToggleRow(pSetting, "Chống giật & Anti-Kick (đã vá)", "antiRubberReset", 2, function(on) if not on then Util.resetRubberTimer(); table.clear(State.posHistory) end end)
        makeToggleRow(pSetting, "Mất thuyền 3p tự Reset", "lostBoatAutoReset", 3, function(on) if not on then State.boatLostAt = nil end end)
        makeToggleRow(pSetting, "Xa thuyền 3k–5k Reset (24s)", "farBoatAutoReset", 4, function(on) if not on then State.farBoatSince = nil end end)
        makeToggleRow(pSetting, "Quá 90km Tiki Reset (60s)", "maxTikiAutoReset", 5, function() State.maxTikiSince = nil end)
        makeToggleRow(pSetting, "Chống Idle Kick (AFK)", "antiAfk", 6)
        addSection(pSetting, "Giao diện & Hệ thống", 7)
        makeToggleRow(pSetting, "Auto Execute khi Rejoin", "autoExecute", 8, function(on) if on then Util.setupQueueOnTeleport() end end)
        makeSelectRow(pSetting, "Màu giao diện", themeItems, function() return Settings.themeIdx end, function(idx) Settings.themeIdx = idx; applyVisuals() end, 9)
        makeSelectRow(pSetting, "Độ to / nhỏ UI", scaleItems, function() return Settings.scaleIdx end, function(idx) Settings.scaleIdx = idx; applyVisuals() end, 10)
        makeActionRow(pSetting, "Link Private Server (SVV)", "COPY", 11, function(btn)
            local now = os.clock()
            if (now - State.lastCopyClick) < 2 then return end
            State.lastCopyClick = now
            local ok = Util.copyToClipboard(CFG.PRIVATE_SERVER_LINK)
            btn.Text, btn.BackgroundColor3 = ok and "ĐÃ COPY" or "LỖI CLIP", ok and Color3.fromRGB(40, 175, 102) or Color3.fromRGB(185, 65, 55)
            Webhook.send("🔗 Link Private Server", "Link SVV: " .. CFG.PRIVATE_SERVER_LINK .. "\n" .. Util.getStatsText(), 3447003, 1, false, nil, "Link Private Server")
            task.delay(1.8, function() if State.active and btn.Parent then btn.Text, btn.BackgroundColor3 = "COPY", getTheme().accent end end)
        end)

        local function selectTab(name)
            UI.activeTab = name
            for k, p in pairs(UI.pages) do p.Visible = (k == name) end
            local m = UI.tabMeta[name]
            if m then headTitle.Text, headSub.Text, hintLbl.Text = m.title, m.sub, m.hint end
            applyVisuals()
        end

        local navDef = {
            { "Sea",     "🌊  Sea Event", 1 },
            { "Dungeon", "🏰  Dungeon",   2 },
            { "Fruit",   "🍎  Fruit",     3 },
            { "ESP",     "👁  ESP",       4 },
            { "Setting", "⚙  Setting",    5 },
        }
        for _, t in ipairs(navDef) do
            local btn = Instance.new("TextButton", navList)
            btn.LayoutOrder, btn.Size, btn.AutoButtonColor, btn.Text, btn.BorderSizePixel = t[3], UDim2.new(1, 0, 0, 32), false, "", 0
            addCorner(btn, 8)
            local st = addStroke(btn, 1, getTheme().stroke)
            local bar = Instance.new("Frame", btn)
            bar.AnchorPoint, bar.Size, bar.Position, bar.BorderSizePixel = Vector2.new(0, 0.5), UDim2.new(0, 3, 0, 16), UDim2.new(0, 3, 0.5, 0), 0
            addCorner(bar, 99)
            local lbl = Instance.new("TextLabel", btn)
            lbl.Size, lbl.Position, lbl.BackgroundTransparency, lbl.Text, lbl.Font, lbl.TextSize, lbl.TextXAlignment = UDim2.new(1, -16, 1, 0), UDim2.new(0, 12, 0, 0), 1, t[2], Enum.Font.GothamBold, 10, Enum.TextXAlignment.Left
            UI.tabItems[t[1]] = { btn = btn, stroke = st, bar = bar, lbl = lbl }
            btn.MouseButton1Click:Connect(function() selectTab(t[1]) end)
        end

        selectTab("Sea")
        Util.updateStatus()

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
        or "Đã bật chế độ treo SB/TS (5 đảo: Skyward/Demonic/Crystal/Burning/Dragonic | <=1500m CAPSLOCK, >1500m thường | khóa Anti-Kick đảo 4000m)."
    Webhook.send("🟢 Script đã chạy! (" .. CFG.HUB_NAME .. " " .. CFG.HUB_VERSION .. ")", startMsg .. "\n" .. Util.getStatsText(), 5763719, 1, false)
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
                    if isFull and Settings.islandAlertFilter.fullmoon then
                        State.lastMoonAlertPhase = phase
                        Webhook.send("🌕 FULL MOON (4/8)!", "Trăng tròn đã lên, tranh thủ làm sự kiện.\n" .. Util.getStatsText(), 16766720, Mode.Island)
                    elseif isNearFull and Settings.islandAlertFilter.nearmoon then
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

-- ===== MODULE: 5 ĐẢO SỰ KIỆN (<=1500m CAPSLOCK | >1500m BÌNH THƯỜNG) =====
local function matchIslandKey(name)
    local norm = string.lower(tostring(name or "")):gsub("[%s_%-]", "")
    if norm == "" then return nil end
    if CFG.ISLAND_ALIAS[norm] then return CFG.ISLAND_ALIAS[norm] end
    for _, bad in ipairs(CFG.ISLAND_BAD_WORDS) do
        if norm:find(bad, 1, true) then return nil end
    end
    if norm:find("skyward", 1, true) then return "skyward" end
    if norm:find("demonic", 1, true) then return "demonic" end
    if norm:find("crystal", 1, true) then return "crystal" end
    if norm:find("burning", 1, true) then return "burning" end
    if norm:find("dragonic", 1, true) then return "dragonic" end
    return nil
end

local function checkIslandObj(obj, source)
    if not State.active or not obj or not obj.Parent then return nil end
    local key = matchIslandKey(obj.Name)
    if not key then return nil end
    local now = os.clock()
    local st = State.activeIslands[key]
    if not st then
        st = {
            lastSeen = now,
            refs = { [obj] = source or "Map" },
            obj = obj,
            notifiedFar = false,
            notifiedNear = false,
        }
        State.activeIslands[key] = st
    else
        st.lastSeen = now
        st.refs[obj] = source or st.refs[obj] or "Map"
    end
    return key
end

local function tryNotifyIsland(key, st)
    if not State.active or not st then return end
    if not Settings.islandAlertFilter[key] then return end
    local now = os.clock()

    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local pos = Util.getIslandBestPos(st, hrp.Position)
    if not pos then return end

    local distM = Util.studsToMeters((pos - hrp.Position).Magnitude)
    local info = CFG.ISLAND_META[key]
    if not info then return end

    if distM <= CFG.ISLAND_NOTI_MAX_METERS then
        -- Trong bán kính <= 1500m: gửi CAPSLOCK
        if st.notifiedNear then return end
        st.notifiedNear = true
        State.islandNotiCooldown[key] = now
        local tagText = string.format("%s ĐÃ PHÁT HIỆN THẤY ĐẢO %s", string.upper(player.Name), string.upper(info.label))
        local titleText = string.format("%s ĐÃ PHÁT HIỆN THẤY ĐẢO %s!", info.icon, string.upper(info.label))
        Webhook.send(
            titleText,
            Util.getStatsText() .. string.format(" • Khoảng cách: **%dm**", distM),
            info.color,
            Mode.Island,
            false,
            nil,
            tagText
        )
    else
        -- Xa hơn 1500m: vẫn gửi nhưng viết bình thường
        if st.notifiedFar or st.notifiedNear then return end
        if (now - (State.islandNotiCooldown[key] or -999)) < CFG.ISLAND_NOTI_COOLDOWN_SEC then return end
        st.notifiedFar = true
        State.islandNotiCooldown[key] = now
        local tagText = string.format("%s phát hiện đảo %s", player.Name, info.label)
        local titleText = string.format("%s Phát hiện đảo %s", info.icon, info.label)
        Webhook.send(
            titleText,
            Util.getStatsText() .. string.format(" • Khoảng cách: **%dm**", distM),
            info.color,
            Mode.Island,
            false,
            nil,
            tagText
        )
    end
end

local function watchIslandFolder(folder, source)
    if not folder or State.watchedFolders[folder] then return end
    State.watchedFolders[folder] = true
    local function inspectChild(c)
        if not State.active or not c then return end
        checkIslandObj(c, source)
        if source == "Map" and (c:IsA("Folder") or c:IsA("Model")) then
            local cn = string.lower(c.Name):gsub("[%s_%-]", "")
            if CFG.MAP_SUBFOLDERS[cn] then
                watchIslandFolder(c, "Map")
            end
        end
    end
    for _, v in ipairs(folder:GetChildren()) do inspectChild(v) end
    Util.trackConn(folder.ChildAdded:Connect(inspectChild))
    Util.trackConn(folder.AncestryChanged:Connect(function(_, p) if not p then State.watchedFolders[folder] = nil end end))
end

local function bindWorldFolders()
    local wo = Svc.Workspace:FindFirstChild("_WorldOrigin")
    if wo then
        watchIslandFolder(wo:FindFirstChild("Locations"), "Locations")
        if not State.watchedFolders[wo] then
            State.watchedFolders[wo] = true
            Util.trackConn(wo.ChildAdded:Connect(function(c)
                if c.Name == "Locations" then watchIslandFolder(c, "Locations") end
            end))
        end
    end
    watchIslandFolder(Svc.Workspace:FindFirstChild("Map"), "Map")
end
bindWorldFolders()

task.spawn(function()
    while State.active do
        task.wait(0.35)
        if not State.active then break end
        local now = os.clock()
        local wo = Svc.Workspace:FindFirstChild("_WorldOrigin")
        local locs = wo and wo:FindFirstChild("Locations")
        if locs then
            for _, v in ipairs(locs:GetChildren()) do checkIslandObj(v, "Locations") end
        end
        local mapF = Svc.Workspace:FindFirstChild("Map")
        if mapF then
            for _, v in ipairs(mapF:GetChildren()) do
                checkIslandObj(v, "Map")
                if v:IsA("Folder") or v:IsA("Model") then
                    local vn = string.lower(v.Name):gsub("[%s_%-]", "")
                    if CFG.MAP_SUBFOLDERS[vn] then
                        for _, sub in ipairs(v:GetChildren()) do checkIslandObj(sub, "Map") end
                    end
                end
            end
        end
        for key, st in pairs(State.activeIslands) do
            for refObj in pairs(st.refs) do
                if not refObj or not refObj.Parent then st.refs[refObj] = nil end
            end
            if (now - st.lastSeen) > 10 or next(st.refs) == nil then
                State.activeIslands[key] = nil
            else
                tryNotifyIsland(key, st)
            end
        end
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
    elseif c.Name == "Map" then watchIslandFolder(c, "Map")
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
                            if Settings.killFilter.TS then
                                Webhook.send(string.format("🦈 Hạ Terrorshark (#%d)", State.tsCount), string.format("➕ **+$%s** | **+f%s**\n%s", Util.formatNum(dBeli), Util.formatNum(dFrag), Util.getStatsText()), 15105570, Mode.Kill)
                            end
                        else
                            State.sbCount = State.sbCount + 1; Util.updateStatus()
                            if Settings.killFilter.SB then
                                Webhook.send(string.format("🌊 Hạ Sea Beast (#%d)", State.sbCount), string.format("➕ **+$%s** | **+f%s**\n%s", Util.formatNum(dBeli), Util.formatNum(dFrag), Util.getStatsText()), 3066993, Mode.Kill)
                            end
                        end
                    end
                end
            end
            State.lastBeli, State.lastFrag = curBeli, curFrag
            local bm = math.floor(curBeli / CFG.BELI_STEP)
            if bm > State.lastBM then
                State.lastBM = bm
                if Settings.milestoneFilter.beli then
                    Webhook.send(string.format("💰 Mốc %d Triệu Beli!", bm * 2), Util.getStatsText(), 16766720, Mode.Milestone)
                end
            end
            local fm = math.floor(curFrag / CFG.FRAG_STEP)
            if fm > State.lastFM then
                State.lastFM = fm
                if Settings.milestoneFilter.frag then
                    Webhook.send(string.format("🟣 Mốc %d Nghìn Fragments!", fm * 4), Util.getStatsText(), 10181046, Mode.Milestone)
                end
            end
        end
    end
end)

-- ===== MODULE: RESET AN TOÀN & ANTI-KICK (ĐÃ VÁ GIẬT ĐA ĐIỂM) =====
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
        local reasonText, titleText, colorCode, filterKey
        if isSelfReset and State.lastSelfResetKind == "ANTI_KICK" then
            titleText, colorCode, filterKey = string.format("🔄 Reset nhân vật (#%d)", State.resetCount), 15844367, "anti_kick"
            reasonText = "Reset để anti kick" .. (State.lastSelfResetDetail ~= "" and (" (" .. State.lastSelfResetDetail .. ")") or "")
        elseif isSelfReset and State.lastSelfResetKind == "MAX_TIKI" then
            titleText, colorCode, filterKey = string.format("🔄 Reset nhân vật (#%d)", State.resetCount), 15105570, "max_tiki"
            reasonText = "Reset do đi quá xa Tiki (>90km) và không có đảo gần (2500m)" .. (State.lastSelfResetDetail ~= "" and (" (" .. State.lastSelfResetDetail .. ")") or "")
        elseif isSelfReset and State.lastSelfResetKind == "LOST_BOAT_TIMEOUT" then
            titleText, colorCode, filterKey, reasonText = string.format("🔄 Reset nhân vật (#%d)", State.resetCount), 15105570, "lost_boat", "Reset do mất thuyền (quá 3p chưa reset - script lỗi)"
        elseif isSelfReset and State.lastSelfResetKind == "FAR_BOAT" then
            titleText, colorCode, filterKey = string.format("🔄 Reset nhân vật (#%d)", State.resetCount), 15105570, "far_boat"
            reasonText = "Reset do đi xa thuyền (3000m - 5000m)" .. (State.lastSelfResetDetail ~= "" and (" (" .. State.lastSelfResetDetail .. ")") or "")
        elseif Util.isInDungeon() then
            local flTxt = Util.getFloorDisplay()
            titleText, colorCode, filterKey = "⚠️ Chết / Reset trong Dungeon", 15105570, "dungeon"
            reasonText = (flTxt ~= "-") and ("Reset trong Dungeon (Màn " .. flTxt .. ")") or "Reset trong Dungeon"
        elseif not boatAlive then
            titleText, reasonText, colorCode, filterKey = "⚠️ Reset nhân vật!", "Reset do mất thuyền", 15158332, "lost_boat"
        else
            titleText, reasonText, colorCode, filterKey = "👤 Reset nhân vật!", "Reset do chủ reset", 3447003, "manual"
        end
        State.lastSelfResetAt, State.lastSelfResetKind, State.lastSelfResetDetail, State.maxTikiSince, State.lastHrpRef = 0, "", "", nil, nil
        Util.clearBoatTracking(); Util.resetRubberTimer(); table.clear(State.posHistory)
        if Settings.resetAlertFilter[filterKey] ~= false then
            Webhook.send(titleText, string.format("📌 **Lý do:** %s\n%s", reasonText, Util.getStatsText()), colorCode, Mode.Reset)
        end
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

-- Vòng lặp chống giật + 4 dấu hiệu chống kick (đã vá window 6s, bắt buộc >=4 đảo chiều, khóa đảo 4000m)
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

        local velMag = 0
        pcall(function() velMag = hrp.AssemblyLinearVelocity.Magnitude end)
        if (not hum.SeatPart) and velMag > AR.maxVelSts then
            spike.vel = spike.vel or now
            if (now - spike.vel) >= AR.maxVelHold then
                clearSpikes(); State.lastRubberReset = now
                doSafeReset("ANTI_KICK", string.format("Vận tốc cao %.0f st/s (%.0fs)", velMag, AR.maxVelHold))
                continue
            end
        else spike.vel = nil end

        if hrp.Position.Y < AR.voidY then
            spike.voidY = spike.voidY or now
            if (now - spike.voidY) >= AR.voidHold then
                clearSpikes(); State.lastRubberReset = now
                doSafeReset("ANTI_KICK", string.format("Kẹt độ cao Y=%.0f (%.0fs)", hrp.Position.Y, AR.voidHold))
                continue
            end
        else spike.voidY = nil end

        local hState = hum:GetState()
        if (not hum.SeatPart) and enemyCount == 0 and (hState == Enum.HumanoidStateType.Freefall or hState == Enum.HumanoidStateType.PlatformStanding) then
            spike.air = spike.air or now
            if (now - spike.air) >= AR.airHold then
                clearSpikes(); State.lastRubberReset = now
                doSafeReset("ANTI_KICK", string.format("Kẹt trên không quá %.0fs", AR.airHold))
                continue
            end
        else spike.air = nil end

        local pingMs = Util.getPingMs()
        if pingMs > AR.maxPingMs then
            spike.ping = spike.ping or now
            if (now - spike.ping) >= AR.pingHold then
                clearSpikes(); State.lastRubberReset = now
                doSafeReset("ANTI_KICK", string.format("Ping cao %dms (%.0fs)", pingMs, AR.pingHold))
                continue
            end
        else spike.ping = nil end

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
            local threshold = Util.hasActiveEventIsland(CFG.ISLAND_LOCK_RADIUS_ANTI_KICK) and AR.islandScoreThreshold or AR.scoreThreshold
            local isGlitch, tag = false, "giật đa điểm"
            if enemyCount >= 2 then
                if bigJumpReversals >= 5 and bigJumpCount >= 6 and efficiency <= 0.30 then
                    isGlitch, tag = true, string.format("loạn %d sự kiện biển", enemyCount)
                end
            else
                if (#clusters >= 2 and revisitCount >= 4 and bigJumpReversals >= 4 and bigJumpCount >= 5 and totalPath >= 220 and efficiency <= 0.30)
                    or (bigJumpReversals >= 5 and bigJumpCount >= 6 and totalPath >= 280) then
                    isGlitch = true
                end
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

-- ===== MODULE: ESP (SỬA HIỂN THỊ FOLDER ĐẢO + ÁP DỤNG CHECKBOX) =====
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
        elseif not target:IsA("BasePart") then
            adornee = target:FindFirstChildWhichIsA("BasePart", true)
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
                    if Settings.espIslandFilter[key] then
                        local pos, obj = Util.getIslandBestPos(st, hrp.Position)
                        if pos and obj then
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
            if Settings.espSeaEnemy then
                for _, folderName in ipairs({ "SeaBeasts", "Enemies" }) do
                    local folder = Svc.Workspace:FindFirstChild(folderName)
                    if folder then
                        for _, m in ipairs(folder:GetChildren()) do
                            local kind = classifyEnemy(folderName, m)
                            if kind and Settings.espEnemyFilter[kind] then
                                local hum = m:FindFirstChildOfClass("Humanoid")
                                if not hum or hum.Health > 0 then
                                    local pos = Util.getObjectPos(m)
                                    if pos then
                                        local txt = (kind == "TS") and "🦈 Terrorshark" or "🌊 Sea Beast"
                                        local col = (kind == "TS") and Color3.fromRGB(255, 110, 95) or Color3.fromRGB(70, 215, 255)
                                        updateESPItem(m, string.format("%s [%dm]", txt, Util.studsToMeters((pos - hrp.Position).Magnitude)), col)
                                        keepSet[m] = true
                                    end
                                end
                            end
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
