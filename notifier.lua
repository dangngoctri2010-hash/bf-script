-- dnt86210 Hub - Blox Fruits Notifier + Smooth Grab Fruit + Anti-Rubberband (60s) + Dungeon Fix (50/50, -10) + Sea/Dungeon Split + Boat Watch (3k-5k) + ESP
local env = (getgenv and getgenv()) or _G
if env.BF_Notifier_Cleanup then
    pcall(env.BF_Notifier_Cleanup)
    env.BF_Notifier_Cleanup = nil
end

local HUB_NAME = "Usagi Hub"
local LOGO_IMAGE_ID = "rbxassetid://88063678791667"
local LOGO_URL = "https://raw.githubusercontent.com/dangngoctri2010-hash/bf-script/refs/heads/main/dnt86210_logo.jpeg"
local LOGO_FILE = "dnt86210_logo.jpeg"
local CONFIG_FILE = "dnt86210_notifier_4tab_cfg.json"
local SCRIPT_URL = "https://raw.githubusercontent.com/dangngoctri2010-hash/bf-script/main/notifier.lua"
local PRIVATE_SERVER_LINK = "https://www.roblox.com/share?code=bf254fc46a994e499efeb0da339eb154&type=Server"

local WEBHOOK_URL = "https://discord.com/api/webhooks/1584344686540234905/B13HtJNUj-2TpLHudY0DZ_M2GCDrJoQ_euViUB9I3Qrt6ed4y4va3rzsDfjMan3TwiNt"
local ROLE_ID = "1584560049454579762"
local BELI_STEP = 2000000
local FRAG_STEP = 4000
local STUDS_PER_METER = 7.3       -- Quy đổi studs sang mét khớp đồng hồ Blox Fruits
local FAR_BOAT_MIN_METERS = 3000  -- Chỉ reset khi cách thuyền từ 3000m...
local FAR_BOAT_MAX_METERS = 5000  -- ...đến 5000m (quá 5000m coi như reset nhưng còn thuyền cũ, bỏ qua)
local FAR_BOAT_HOLD_SEC = 3.0     -- Giữ trong khoảng 3000m-5000m liên tục 3s mới reset
local DUNGEON_ENERGY_COST = 10    -- Mỗi lần đi Dungeon tốn 10/50 năng lượng (<10 là không đủ)

local SEA_PLACE_IDS = {
    [2753915549] = "Sea 1",
    [4442272183] = "Sea 2",
    [7449423635] = "Sea 3",
}

local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer or Players.PlayerAdded:Wait()

local req = (syn and syn.request)
    or http_request
    or request
    or (http and http.request)
    or (fluxus and fluxus.request)

if not req then
    warn("[" .. HUB_NAME .. "] Executor khong ho tro HTTP request")
    return
end

-- 0 = TAT, 1 = NOTI (khong tag), 2 = TAG (co tag role)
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

local THEMES = {
    { name = "Xanh đậm",  bg = Color3.fromRGB(14, 15, 22), btnOff = Color3.fromRGB(28, 30, 42), accent = Color3.fromRGB(55, 110, 225) },
    { name = "Tím neon",  bg = Color3.fromRGB(20, 13, 30), btnOff = Color3.fromRGB(38, 26, 54), accent = Color3.fromRGB(145, 75, 235) },
    { name = "Ngọc bích", bg = Color3.fromRGB(11, 22, 24), btnOff = Color3.fromRGB(22, 42, 46), accent = Color3.fromRGB(24, 175, 155) },
    { name = "Đỏ rượu",   bg = Color3.fromRGB(26, 13, 17), btnOff = Color3.fromRGB(48, 24, 31), accent = Color3.fromRGB(215, 65, 85) },
}

local SCALES = { 0.75, 0.85, 1.0, 1.15 }
local GRAB_SPEEDS = { 160, 220, 280 }

local Settings = {
    autoExecute = true,
    themeIdx = 1,
    scaleIdx = 3,
    autoGrabFruit = false,
    grabSpeedIdx = 2,
    antiRubberReset = true,
    lostBoatAutoReset = true,
    farBoatAutoReset = true,
    espBoat = true,
    espIsland = true,
    espFruit = true,
}

pcall(function()
    if isfile and readfile and isfile(CONFIG_FILE) then
        local decoded = HttpService:JSONDecode(readfile(CONFIG_FILE))
        if type(decoded) == "table" then
            if type(decoded.mode) == "table" then
                for k, v in pairs(decoded.mode) do
                    if Mode[k] ~= nil and (v == 0 or v == 1 or v == 2) then
                        Mode[k] = v
                    end
                end
            end
            if type(decoded.settings) == "table" then
                local s = decoded.settings
                if type(s.autoExecute) == "boolean" then Settings.autoExecute = s.autoExecute end
                if type(s.themeIdx) == "number" and THEMES[s.themeIdx] then Settings.themeIdx = s.themeIdx end
                if type(s.scaleIdx) == "number" and SCALES[s.scaleIdx] then Settings.scaleIdx = s.scaleIdx end
                if type(s.autoGrabFruit) == "boolean" then Settings.autoGrabFruit = s.autoGrabFruit end
                if type(s.grabSpeedIdx) == "number" and GRAB_SPEEDS[s.grabSpeedIdx] then Settings.grabSpeedIdx = s.grabSpeedIdx end
                if type(s.antiRubberReset) == "boolean" then Settings.antiRubberReset = s.antiRubberReset end
                if type(s.lostBoatAutoReset) == "boolean" then Settings.lostBoatAutoReset = s.lostBoatAutoReset end
                if type(s.farBoatAutoReset) == "boolean" then Settings.farBoatAutoReset = s.farBoatAutoReset end
                if type(s.espBoat) == "boolean" then Settings.espBoat = s.espBoat end
                if type(s.espIsland) == "boolean" then Settings.espIsland = s.espIsland end
                if type(s.espFruit) == "boolean" then Settings.espFruit = s.espFruit end
            end
        end
    end
end)

local function saveConfig()
    if not writefile then return end
    pcall(function()
        writefile(CONFIG_FILE, HttpService:JSONEncode({ mode = Mode, settings = Settings }))
    end)
end

local function setupQueueOnTeleport()
    pcall(function()
        local qot = (syn and syn.queue_on_teleport)
            or queue_on_teleport
            or (fluxus and fluxus.queue_on_teleport)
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
            ]], CONFIG_FILE, CONFIG_FILE, SCRIPT_URL)
            qot(payload)
        end
    end)
end
if Settings.autoExecute then
    setupQueueOnTeleport()
end

-- Gom toàn bộ trạng thái vào 1 bảng
local State = {
    active = true,
    connections = {},
    textConns = {},
    entityConns = {},
    valueConns = {},
    watchedContainers = {},
    watchedFolders = {},
    guiRef = nil,
    statusLblRef = nil,
    applyVisualsRef = nil,

    sbCount = 0,
    tsCount = 0,
    dungeonCount = 0,
    currentFloor = 0,
    inDungeonSession = false,
    lastDungeonFloorAt = 0,
    lastDungeonClearAt = 0,
    lastDungeonEnergyText = "",
    lastDungeonEnergyNum = nil,
    lastDungeonEnergyPrev = {},
    dungeonUiSeen = false,

    isCurrentlyNight = false,
    lastMoonAlertPhase = nil,

    notifiedHeldFruits = {},
    spawnedFruitCooldown = {},
    grabCooldown = {},
    activeIslands = {},
    activeEntities = {},

    isGrabbingFruit = false,
    grabSavedCollide = {},
    grabSavedHum = nil,
    grabSavedPlatformStand = false,
    lastGrabbedAt = 0,

    posHistory = {},
    lastHrpRef = nil,
    lastRubberReset = 0,
    rubberGlitchSince = nil,
    rubberLastHitAt = 0,
    rubberLastRawEventAt = 0,
    rubberHitCount = 0,
    rubberLastCountAt = 0,
    lastSelfResetAt = 0,
    lastSelfResetKind = "",
    lastSelfResetDetail = "",
    lastDeathNotifiedAt = 0,
    resetCount = 0,

    myBoat = nil,
    hadBoat = false,
    boatLostAt = nil,
    lastBoatAutoReset = 0,
    farBoatSince = nil,
    lastFarBoatReset = 0,

    espFolder = nil,
    espObjects = {},

    lastKillReport = 0,
    lastEnergyAlert = 0,
    lastCheckClick = 0,
    lastCopyClick = 0,
    sentDisconnect = false,

    dataInitialized = false,
    lastBeli = 0,
    lastFrag = 0,
    lastBM = 0,
    lastFM = 0,

    tikiCachedPos = nil,
    tikiLastScanAt = 0,
}

local function trackConn(conn)
    if conn then
        table.insert(State.connections, conn)
    end
    return conn
end

local function clearTextObj(obj)
    local list = State.textConns[obj]
    if list then
        for _, c in ipairs(list) do
            pcall(function() c:Disconnect() end)
        end
        State.textConns[obj] = nil
    end
end

local function clearValueObj(obj)
    local list = State.valueConns[obj]
    if list then
        for _, c in ipairs(list) do
            pcall(function() c:Disconnect() end)
        end
        State.valueConns[obj] = nil
    end
end

local function clearEntity(m)
    local list = State.entityConns[m]
    if list then
        for _, c in ipairs(list) do
            pcall(function() c:Disconnect() end)
        end
        State.entityConns[m] = nil
    end
    State.activeEntities[m] = nil
end

local function zeroVelocity(hrp)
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

local function cleanupGrabState()
    if State.grabSavedHum and State.grabSavedHum.Parent then
        pcall(function()
            State.grabSavedHum.PlatformStand = State.grabSavedPlatformStand
        end)
    end
    State.grabSavedHum = nil
    State.grabSavedPlatformStand = false

    for part, orig in pairs(State.grabSavedCollide) do
        if part and part.Parent then
            pcall(function() part.CanCollide = orig end)
        end
    end
    table.clear(State.grabSavedCollide)

    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hrp then zeroVelocity(hrp) end
end

local function clearAllESP()
    for target, bb in pairs(State.espObjects) do
        pcall(function() bb:Destroy() end)
        State.espObjects[target] = nil
    end
    if State.espFolder then
        pcall(function() State.espFolder:Destroy() end)
        State.espFolder = nil
    end
end

local function stopScript()
    if not State.active then return end
    State.active = false
    cleanupGrabState()
    clearAllESP()
    State.isGrabbingFruit = false
    table.clear(State.posHistory)
    for _, c in ipairs(State.connections) do
        pcall(function() c:Disconnect() end)
    end
    table.clear(State.connections)
    for obj in pairs(State.textConns) do clearTextObj(obj) end
    for obj in pairs(State.valueConns) do clearValueObj(obj) end
    for m in pairs(State.entityConns) do clearEntity(m) end
    table.clear(State.watchedContainers)
    table.clear(State.watchedFolders)
    if State.guiRef then
        pcall(function() State.guiRef:Destroy() end)
        State.guiRef = nil
    end
    env.BF_Notifier_Cleanup = nil
end
env.BF_Notifier_Cleanup = stopScript

-- Nhận diện Sea 1 / Sea 2 / Sea 3 & Dungeon
local function getSeaLabel()
    local sea = SEA_PLACE_IDS[game.PlaceId]
    if sea then return sea end
    return "Sea khác (" .. tostring(game.PlaceId) .. ")"
end

local function getLocationLabel()
    if State.inDungeonSession then
        return "Dungeon"
    end
    return getSeaLabel()
end

-- Tiện ích dữ liệu & định dạng
local function studsToMeters(studs)
    return math.floor((tonumber(studs) or 0) / STUDS_PER_METER)
end

local function getDataValue(name)
    local d = player:FindFirstChild("Data")
    local v = d and d:FindFirstChild(name)
    return (v and tonumber(v.Value)) or 0
end

local function hasDataLoaded()
    local d = player:FindFirstChild("Data")
    return d ~= nil and d:FindFirstChild("Beli") ~= nil and d:FindFirstChild("Fragments") ~= nil
end

local function formatNum(n)
    local num = tonumber(n) or 0
    local s = tostring(math.floor(math.abs(num)))
    local f = s:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
    return num < 0 and ("-" .. f) or f
end

local function getObjectPos(obj)
    if not obj then return nil end
    local ok, pos = pcall(function()
        if obj:IsA("BasePart") then
            return obj.Position
        elseif obj:IsA("Model") then
            return obj:GetPivot().Position
        else
            local bp = obj:FindFirstChildWhichIsA("BasePart", true)
            return bp and bp.Position or nil
        end
    end)
    return ok and pos or nil
end

local function getDistanceText(obj)
    local targetPos = getObjectPos(obj)
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if targetPos and hrp then
        return string.format(" • Khoảng cách: **%dm**", studsToMeters((targetPos - hrp.Position).Magnitude))
    end
    return ""
end

local TIKI_FALLBACK_POS = Vector3.new(-16218, 9, 445)

local function getTikiDistanceText()
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return "Không rõ" end

    local now = os.clock()
    if not State.tikiCachedPos or (now - State.tikiLastScanAt) >= 10 then
        State.tikiLastScanAt = now
        local foundPos = nil
        local wo = Workspace:FindFirstChild("_WorldOrigin")
        local locs = wo and wo:FindFirstChild("Locations")
        if locs then
            for _, v in ipairs(locs:GetChildren()) do
                if string.lower(v.Name):find("tiki", 1, true) then
                    foundPos = getObjectPos(v)
                    if foundPos then break end
                end
            end
        end
        if not foundPos then
            local mapF = Workspace:FindFirstChild("Map")
            if mapF then
                for _, v in ipairs(mapF:GetChildren()) do
                    if string.lower(v.Name):find("tiki", 1, true) then
                        foundPos = getObjectPos(v)
                        if foundPos then break end
                    end
                end
            end
        end
        State.tikiCachedPos = foundPos or TIKI_FALLBACK_POS
    end
    return string.format("%dm", studsToMeters((State.tikiCachedPos - hrp.Position).Magnitude))
end

-- Chu kỳ trăng 1/8 -> 8/8 (3/8 = Cận Full Moon, 4/8 = FULL MOON)
local MOON_MAP_8 = {
    ["9709135895"] = 1,
    ["9709139597"] = 2,
    ["9709149052"] = 3,
    ["9709149431"] = 4,
    ["9709149680"] = 5,
    ["9709150086"] = 6,
    ["9709150401"] = 7,
    ["9709143733"] = 8,
}

local function getMoonState()
    local sky = Lighting:FindFirstChildOfClass("Sky")
    local id = sky and tostring(sky.MoonTextureId or ""):match("%d+")
    local phase = id and MOON_MAP_8[id] or nil
    if not phase then
        return nil, "Không rõ", "?", false, false
    end
    local shortTxt = tostring(phase) .. "/8"
    local fullTxt = shortTxt
    if phase == 4 then
        fullTxt = "4/8 (FULL MOON)"
    elseif phase == 3 then
        fullTxt = "3/8 (Cận Full Moon)"
    end
    return phase, fullTxt, shortTxt, (phase == 4), (phase == 3)
end

local function getStatsText()
    local locLabel = getLocationLabel()
    local seaLabel = getSeaLabel()
    local floorText = State.currentFloor > 0 and tostring(State.currentFloor) or "-"
    local _, moonText = getMoonState()
    local energyLine = State.lastDungeonEnergyText ~= "" and ("\n⚡ NL Dungeon: **" .. State.lastDungeonEnergyText .. "**") or ""
    if State.inDungeonSession then
        return string.format(
            "👤 Nhân vật: **%s**\n🗺️ Khu vực: **🏰 Dungeon** (từ **%s**)\n🏰 Dungeon: **#%d** (Màn **%s**)%s\n💰 Beli: **$%s**\n🟣 Fragments: **f%s**",
            player.Name, seaLabel, State.dungeonCount, floorText, energyLine, formatNum(getDataValue("Beli")), formatNum(getDataValue("Fragments"))
        )
    end
    return string.format(
        "👤 Nhân vật: **%s**\n🗺️ Khu vực: **🌊 %s**\n📍 Cách Tiki Outpost: **%s**\n🌙 Đêm: **%s**\n💰 Beli: **$%s**\n🟣 Fragments: **f%s**\n🏰 Dungeon: **%d** (Màn **%s**)%s\n🌊 Sea Beast: **%d** | 🦈 Terrorshark: **%d**",
        player.Name, locLabel, getTikiDistanceText(), moonText, formatNum(getDataValue("Beli")), formatNum(getDataValue("Fragments")), State.dungeonCount, floorText, energyLine, State.sbCount, State.tsCount
    )
end

local function updateStatus()
    if State.statusLblRef and State.statusLblRef.Parent then
        local fTxt = State.currentFloor > 0 and ("Màn " .. State.currentFloor) or "Màn -"
        local eTxt = State.lastDungeonEnergyText ~= "" and (" • NL: " .. State.lastDungeonEnergyText) or ""
        local _, _, moonShort = getMoonState()
        if State.inDungeonSession then
            State.statusLblRef.Text = string.format(
                "[Dungeon] #%d (%s)%s • f%s",
                State.dungeonCount, fTxt, eTxt, formatNum(getDataValue("Fragments"))
            )
        else
            State.statusLblRef.Text = string.format(
                "[%s] Đêm: %s • Tiki: %s • SB: %d • TS: %d • DG: %d",
                getSeaLabel(), moonShort, getTikiDistanceText(), State.sbCount, State.tsCount, State.dungeonCount
            )
        end
    end
end

local function sendWebhook(title, desc, color, modeVal, sync, forceScope)
    if not State.active or not req or modeVal == 0 then return end
    local scope = forceScope or getLocationLabel()
    local finalTitle = tostring(title)
    if not finalTitle:find("%[Dungeon%]") and not finalTitle:find("%[Sea") then
        finalTitle = "[" .. scope .. "] " .. finalTitle
    end

    local shouldTag = (modeVal == 2 and ROLE_ID ~= "")
    local payload = {
        allowed_mentions = shouldTag and { roles = { ROLE_ID } } or { parse = {} },
        embeds = {{
            title = finalTitle,
            description = tostring(desc),
            color = color or 3447003,
            footer = { text = HUB_NAME .. " • " .. scope },
            timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
        }}
    }
    if shouldTag then
        payload.content = "<@&" .. ROLE_ID .. ">"
    end
    local function doPost()
        pcall(function()
            req({
                Url = WEBHOOK_URL,
                Method = "POST",
                Headers = { ["Content-Type"] = "application/json" },
                Body = HttpService:JSONEncode(payload),
            })
        end)
    end
    if sync then
        doPost()
    else
        task.spawn(doPost)
    end
end

local function copyToClipboard(txt)
    local clip = setclipboard or toclipboard or (syn and syn.write_clipboard)
    if clip then
        return pcall(clip, txt)
    end
    return false
end

local function applyLogoAsync(btn, fallbackLbl)
    task.spawn(function()
        local loaded = false
        local customAsset = getcustomasset or getsynasset
        if customAsset and writefile and req then
            local ok, res = pcall(function()
                return req({ Url = LOGO_URL, Method = "GET" })
            end)
            local body = ok and res and (res.Body or res.body)
            if body and #body > 0 and pcall(function() writefile(LOGO_FILE, body) end) then
                local got, asset = pcall(customAsset, LOGO_FILE)
                if got and asset and asset ~= "" and State.active and btn.Parent then
                    btn.Image = asset
                    btn.ScaleType = Enum.ScaleType.Crop
                    loaded = true
                end
            end
        end
        if not loaded and LOGO_IMAGE_ID ~= "" and State.active and btn.Parent then
            btn.Image = LOGO_IMAGE_ID
            btn.ScaleType = Enum.ScaleType.Crop
            loaded = true
        end
        if loaded and State.active and fallbackLbl and fallbackLbl.Parent then
            fallbackLbl.Visible = false
        end
    end)
end

local function makeRainbowSeq()
    return ColorSequence.new({
        ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 65, 65)),
        ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 165, 45)),
        ColorSequenceKeypoint.new(0.33, Color3.fromRGB(255, 235, 60)),
        ColorSequenceKeypoint.new(0.50, Color3.fromRGB(55, 235, 125)),
        ColorSequenceKeypoint.new(0.67, Color3.fromRGB(55, 185, 255)),
        ColorSequenceKeypoint.new(0.83, Color3.fromRGB(145, 85, 255)),
        ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 70, 195)),
    })
end

local function attachDraggable(obj, onTap)
    local dragging, moved, dragInput, startPos, startObjPos = false, false, nil, nil, nil

    trackConn(obj.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            moved = false
            dragInput = input
            startPos = input.Position
            startObjPos = obj.Position
        end
    end))

    trackConn(UserInputService.InputChanged:Connect(function(input)
        if not dragging or not State.active then return end
        if input == dragInput or input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - startPos
            if delta.Magnitude > 8 then moved = true end
            if moved then
                obj.Position = UDim2.new(
                    startObjPos.X.Scale, startObjPos.X.Offset + delta.X,
                    startObjPos.Y.Scale, startObjPos.Y.Offset + delta.Y
                )
            end
        end
    end))

    trackConn(UserInputService.InputEnded:Connect(function(input)
        if input == dragInput then
            local wasTap = not moved
            dragging = false
            dragInput = nil
            if wasTap and onTap then onTap() end
        end
    end))
end

-- Helper kiểm tra thuyền của tôi
local function isBoatOwnedByMe(boat)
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

local function findMyBoat()
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local boats = Workspace:FindFirstChild("Boats")
    if hum and hum.SeatPart and boats and hum.SeatPart:IsDescendantOf(boats) then
        local cur = hum.SeatPart
        while cur and cur.Parent ~= boats do cur = cur.Parent end
        if cur then return cur end
    end
    if boats then
        if State.myBoat and State.myBoat.Parent == boats then return State.myBoat end
        for _, b in ipairs(boats:GetChildren()) do
            if isBoatOwnedByMe(b) then return b end
        end
    end
    return nil
end

local function hasAliveBoat()
    local b = findMyBoat()
    if not b or not b.Parent then return false end
    local bh = b:FindFirstChildOfClass("Humanoid")
    if bh and bh.Health <= 0 then return false end
    return true
end

-- UI 4 tab ngang (Sea Event | Dungeon | Fruit | Setting) + viền RGB
pcall(function()
    for _, container in ipairs({
        (gethui and gethui()) or nil,
        CoreGui,
        player:FindFirstChild("PlayerGui"),
    }) do
        if container then
            pcall(function()
                local old = container:FindFirstChild("dnt86210_HubGui")
                if old then old:Destroy() end
            end)
        end
    end

    local parent = (gethui and gethui()) or CoreGui
    local gui = Instance.new("ScreenGui")
    gui.Name = "dnt86210_HubGui"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 999
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    if not pcall(function() gui.Parent = parent end) or not gui.Parent then
        gui.Parent = player:WaitForChild("PlayerGui")
    end
    State.guiRef = gui

    local logoBtn = Instance.new("ImageButton")
    logoBtn.Name = "ToggleLogo"
    logoBtn.AnchorPoint = Vector2.new(0.5, 0.5)
    logoBtn.Size = UDim2.new(0, 44, 0, 44)
    logoBtn.Position = UDim2.new(0.055, 0, 0.22, 0)
    logoBtn.BackgroundColor3 = Color3.fromRGB(16, 17, 25)
    logoBtn.BorderSizePixel = 0
    logoBtn.AutoButtonColor = false
    logoBtn.ZIndex = 10
    logoBtn.Parent = gui
    Instance.new("UICorner", logoBtn).CornerRadius = UDim.new(1, 0)
    local logoScale = Instance.new("UIScale", logoBtn)

    local logoStroke = Instance.new("UIStroke", logoBtn)
    logoStroke.Thickness = 2.4
    logoStroke.Color = Color3.new(1, 1, 1)
    local logoGrad = Instance.new("UIGradient", logoStroke)
    logoGrad.Color = makeRainbowSeq()

    local fallbackLbl = Instance.new("TextLabel", logoBtn)
    fallbackLbl.Size = UDim2.new(1, 0, 1, 0)
    fallbackLbl.BackgroundTransparency = 1
    fallbackLbl.Text = "dnt\n86210"
    fallbackLbl.TextColor3 = Color3.new(1, 1, 1)
    fallbackLbl.Font = Enum.Font.GothamBold
    fallbackLbl.TextSize = 9
    fallbackLbl.ZIndex = 11
    applyLogoAsync(logoBtn, fallbackLbl)

    local menu = Instance.new("Frame")
    menu.Name = "MainMenu"
    menu.AnchorPoint = Vector2.new(0.5, 0.5)
    menu.Size = UDim2.new(0, 468, 0, 326)
    menu.Position = UDim2.new(0.5, 0, 0.5, 0)
    menu.BackgroundColor3 = Color3.fromRGB(14, 15, 22)
    menu.BorderSizePixel = 0
    menu.Visible = false
    menu.ClipsDescendants = true
    menu.ZIndex = 2
    menu.Parent = gui
    Instance.new("UICorner", menu).CornerRadius = UDim.new(0, 12)
    local menuScale = Instance.new("UIScale", menu)

    local menuStroke = Instance.new("UIStroke", menu)
    menuStroke.Thickness = 2
    menuStroke.Color = Color3.new(1, 1, 1)
    local menuGrad = Instance.new("UIGradient", menuStroke)
    menuGrad.Color = makeRainbowSeq()

    local rot = 0
    trackConn(RunService.RenderStepped:Connect(function(dt)
        if not State.active then return end
        rot = (rot + dt * 130) % 360
        logoGrad.Rotation = rot
        if menu.Visible then menuGrad.Rotation = rot end
    end))

    local topBar = Instance.new("Frame", menu)
    topBar.Size = UDim2.new(1, -16, 0, 32)
    topBar.Position = UDim2.new(0, 8, 0, 8)
    topBar.BackgroundTransparency = 1
    attachDraggable(topBar)
    attachDraggable(logoBtn, function() menu.Visible = not menu.Visible end)

    local title = Instance.new("TextLabel", topBar)
    title.Size = UDim2.new(0, 76, 1, 0)
    title.BackgroundTransparency = 1
    title.Text = HUB_NAME
    title.TextColor3 = Color3.new(1, 1, 1)
    title.Font = Enum.Font.GothamBlack
    title.TextSize = 13
    title.TextXAlignment = Enum.TextXAlignment.Left

    local tabBar = Instance.new("Frame", topBar)
    tabBar.Size = UDim2.new(0, 326, 0, 26)
    tabBar.Position = UDim2.new(0, 84, 0.5, -13)
    tabBar.BackgroundTransparency = 1

    local closeBtn = Instance.new("TextButton", topBar)
    closeBtn.AnchorPoint = Vector2.new(1, 0.5)
    closeBtn.Size = UDim2.new(0, 28, 0, 28)
    closeBtn.Position = UDim2.new(1, 0, 0.5, 0)
    closeBtn.BackgroundColor3 = Color3.fromRGB(42, 46, 62)
    closeBtn.Text = "×"
    closeBtn.TextColor3 = Color3.new(1, 1, 1)
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 16
    Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(1, 0)

    local hint = Instance.new("TextLabel", menu)
    hint.Size = UDim2.new(1, -20, 0, 14)
    hint.Position = UDim2.new(0, 10, 0, 42)
    hint.BackgroundTransparency = 1
    hint.Text = "Nhấn nút để đổi chế độ: OFF  →  NOTI (không tag)  →  TAG Role"
    hint.TextColor3 = Color3.fromRGB(150, 160, 190)
    hint.Font = Enum.Font.Gotham
    hint.TextSize = 9
    hint.TextXAlignment = Enum.TextXAlignment.Left

    local pages, tabBtns = {}, {}
    local function createPage(name)
        local p = Instance.new("ScrollingFrame", menu)
        p.Name = name
        p.Size = UDim2.new(1, -16, 1, -112)
        p.Position = UDim2.new(0, 8, 0, 62)
        p.BackgroundTransparency = 1
        p.BorderSizePixel = 0
        p.ScrollBarThickness = 3
        p.CanvasSize = UDim2.new(0, 0, 0, 0)
        p.AutomaticCanvasSize = Enum.AutomaticSize.Y
        p.Visible = false
        local pad = Instance.new("UIPadding", p)
        pad.PaddingRight = UDim.new(0, 6)
        local grid = Instance.new("UIGridLayout", p)
        grid.CellSize = UDim2.new(0.49, -3, 0, 42)
        grid.CellPadding = UDim2.new(0, 8, 0, 7)
        grid.SortOrder = Enum.SortOrder.LayoutOrder
        pages[name] = p
        return p
    end

    local pageSea = createPage("Sea")
    local pageDungeon = createPage("Dungeon")
    local pageFruit = createPage("Fruit")
    local pageSetting = createPage("Setting")

    local triUpdaters, actionBtns, accentBadges = {}, {}, {}

    local function applyModeStyle(btn, badge, dot, m)
        local th = THEMES[Settings.themeIdx] or THEMES[1]
        if m == 0 then
            btn.BackgroundColor3 = th.btnOff
            badge.BackgroundColor3 = Color3.fromRGB(68, 72, 90)
            badge.Text = "OFF"
            dot.BackgroundColor3 = Color3.fromRGB(100, 106, 125)
        elseif m == 1 then
            btn.BackgroundColor3 = Color3.fromRGB(22, 44, 70)
            badge.BackgroundColor3 = Color3.fromRGB(48, 130, 235)
            badge.Text = "NOTI"
            dot.BackgroundColor3 = Color3.fromRGB(65, 165, 255)
        else
            btn.BackgroundColor3 = Color3.fromRGB(58, 38, 22)
            badge.BackgroundColor3 = Color3.fromRGB(240, 145, 38)
            badge.Text = "TAG"
            dot.BackgroundColor3 = Color3.fromRGB(255, 175, 60)
        end
    end

    local function makeTriBtn(parentFrame, labelText, key, order)
        local btn = Instance.new("TextButton", parentFrame)
        btn.LayoutOrder = order
        btn.AutoButtonColor = false
        btn.Text = ""
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 9)

        local dot = Instance.new("Frame", btn)
        dot.Size = UDim2.new(0, 6, 0, 6)
        dot.Position = UDim2.new(0, 9, 0.5, -3)
        dot.BorderSizePixel = 0
        Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

        local lbl = Instance.new("TextLabel", btn)
        lbl.Size = UDim2.new(1, -72, 1, 0)
        lbl.Position = UDim2.new(0, 20, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = labelText
        lbl.TextColor3 = Color3.fromRGB(240, 243, 255)
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 10
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.TextTruncate = Enum.TextTruncate.AtEnd

        local badge = Instance.new("TextLabel", btn)
        badge.Size = UDim2.new(0, 44, 0, 22)
        badge.Position = UDim2.new(1, -50, 0.5, -11)
        badge.TextColor3 = Color3.new(1, 1, 1)
        badge.Font = Enum.Font.GothamBlack
        badge.TextSize = 10
        Instance.new("UICorner", badge).CornerRadius = UDim.new(0, 6)

        applyModeStyle(btn, badge, dot, Mode[key])
        table.insert(triUpdaters, function() applyModeStyle(btn, badge, dot, Mode[key]) end)

        btn.MouseButton1Click:Connect(function()
            Mode[key] = (Mode[key] + 1) % 3
            applyModeStyle(btn, badge, dot, Mode[key])
            saveConfig()
        end)
    end

    local function makeActionBtn(parentFrame, labelText, initVal, order, onClick)
        local th = THEMES[Settings.themeIdx] or THEMES[1]
        local btn = Instance.new("TextButton", parentFrame)
        btn.LayoutOrder = order
        btn.BackgroundColor3 = th.btnOff
        btn.AutoButtonColor = false
        btn.Text = ""
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 9)
        table.insert(actionBtns, btn)

        local lbl = Instance.new("TextLabel", btn)
        lbl.Size = UDim2.new(1, -88, 1, 0)
        lbl.Position = UDim2.new(0, 10, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = labelText
        lbl.TextColor3 = Color3.fromRGB(240, 243, 255)
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 9
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.TextTruncate = Enum.TextTruncate.AtEnd

        local valLbl = Instance.new("TextLabel", btn)
        valLbl.Size = UDim2.new(0, 72, 0, 22)
        valLbl.Position = UDim2.new(1, -78, 0.5, -11)
        valLbl.BackgroundColor3 = th.accent
        valLbl.Text = initVal
        valLbl.TextColor3 = Color3.new(1, 1, 1)
        valLbl.Font = Enum.Font.GothamBlack
        valLbl.TextSize = 9
        Instance.new("UICorner", valLbl).CornerRadius = UDim.new(0, 6)

        btn.MouseButton1Click:Connect(function() onClick(btn, valLbl) end)
        return btn, valLbl
    end

    -- Tab 1: Sea Event
    makeTriBtn(pageSea, "Hạ Sea Beast / Terrorshark", "Kill", 1)
    makeTriBtn(pageSea, "Đảo sự kiện & Full Moon", "Island", 2)
    makeTriBtn(pageSea, "Mốc 2 Triệu / 4 Nghìn", "Milestone", 3)
    makeTriBtn(pageSea, "Văng game", "Disconnect", 4)
    makeTriBtn(pageSea, "Reset nhân vật (lý do)", "Reset", 5)

    -- Tab 2: Dungeon
    makeTriBtn(pageDungeon, "Qua màn / Xong Dungeon", "DungeonFloor", 1)
    makeTriBtn(pageDungeon, "Thiếu năng lượng (<10/50)", "DungeonEnergy", 2)

    -- Tab 3: Fruit
    makeTriBtn(pageFruit, "Trái dư / random", "FruitHeld", 1)
    makeTriBtn(pageFruit, "Trái spawn map", "FruitSpawn", 2)

    local _, grabValLbl = makeActionBtn(pageFruit, "Tự nhặt trái spawn", Settings.autoGrabFruit and "BẬT" or "TẮT", 3, function(_, valLbl)
        Settings.autoGrabFruit = not Settings.autoGrabFruit
        valLbl.Text = Settings.autoGrabFruit and "BẬT" or "TẮT"
        valLbl.BackgroundColor3 = Settings.autoGrabFruit and Color3.fromRGB(46, 165, 95) or Color3.fromRGB(130, 52, 60)
        if not Settings.autoGrabFruit then
            cleanupGrabState()
            State.isGrabbingFruit = false
        end
        saveConfig()
    end)

    local _, grabSpeedValLbl = makeActionBtn(pageFruit, "Tốc độ bay nhặt", tostring(GRAB_SPEEDS[Settings.grabSpeedIdx] or 220) .. " st/s", 4, function(_, valLbl)
        Settings.grabSpeedIdx = (Settings.grabSpeedIdx % #GRAB_SPEEDS) + 1
        valLbl.Text = tostring(GRAB_SPEEDS[Settings.grabSpeedIdx]) .. " st/s"
        saveConfig()
    end)
    table.insert(accentBadges, grabSpeedValLbl)

    -- Tab 4: Setting
    local _, autoValLbl = makeActionBtn(pageSetting, "Auto Execute Rejoin", Settings.autoExecute and "BẬT" or "TẮT", 1, function(_, valLbl)
        Settings.autoExecute = not Settings.autoExecute
        valLbl.Text = Settings.autoExecute and "BẬT" or "TẮT"
        valLbl.BackgroundColor3 = Settings.autoExecute and Color3.fromRGB(46, 165, 95) or Color3.fromRGB(130, 52, 60)
        if Settings.autoExecute then setupQueueOnTeleport() end
        saveConfig()
    end)

    local _, themeValLbl = makeActionBtn(pageSetting, "Màu giao diện", (THEMES[Settings.themeIdx] or THEMES[1]).name, 2, function(_, valLbl)
        Settings.themeIdx = (Settings.themeIdx % #THEMES) + 1
        valLbl.Text = THEMES[Settings.themeIdx].name
        if State.applyVisualsRef then State.applyVisualsRef() end
        saveConfig()
    end)
    table.insert(accentBadges, themeValLbl)

    local _, scaleValLbl = makeActionBtn(pageSetting, "Độ to / nhỏ UI", string.format("%.0f%%", (SCALES[Settings.scaleIdx] or 1) * 100), 3, function(_, valLbl)
        Settings.scaleIdx = (Settings.scaleIdx % #SCALES) + 1
        valLbl.Text = string.format("%.0f%%", SCALES[Settings.scaleIdx] * 100)
        if State.applyVisualsRef then State.applyVisualsRef() end
        saveConfig()
    end)
    table.insert(accentBadges, scaleValLbl)

    local _, svvValLbl = makeActionBtn(pageSetting, "Link SVV (Copy)", "COPY", 4, function(_, valLbl)
        local now = os.clock()
        if (now - State.lastCopyClick) < 2 then return end
        State.lastCopyClick = now
        local ok = copyToClipboard(PRIVATE_SERVER_LINK)
        valLbl.Text = ok and "ĐÃ COPY" or "LỖI CLIP"
        valLbl.BackgroundColor3 = ok and Color3.fromRGB(46, 165, 95) or Color3.fromRGB(185, 65, 55)
        sendWebhook("🔗 Link Private Server", "Link SVV: " .. PRIVATE_SERVER_LINK .. "\n" .. getStatsText(), 3447003, 1)
        task.delay(1.8, function()
            if State.active and valLbl.Parent then
                local th = THEMES[Settings.themeIdx] or THEMES[1]
                valLbl.Text = "COPY"
                valLbl.BackgroundColor3 = th.accent
            end
        end)
    end)
    table.insert(accentBadges, svvValLbl)

    local _, antiRubberValLbl = makeActionBtn(pageSetting, "Chống giật (Auto Reset)", Settings.antiRubberReset and "BẬT" or "TẮT", 5, function(_, valLbl)
        Settings.antiRubberReset = not Settings.antiRubberReset
        valLbl.Text = Settings.antiRubberReset and "BẬT" or "TẮT"
        valLbl.BackgroundColor3 = Settings.antiRubberReset and Color3.fromRGB(46, 165, 95) or Color3.fromRGB(130, 52, 60)
        if not Settings.antiRubberReset then
            State.rubberGlitchSince = nil
            State.rubberLastHitAt = 0
            State.rubberLastRawEventAt = 0
            State.rubberHitCount = 0
            State.rubberLastCountAt = 0
            table.clear(State.posHistory)
        end
        saveConfig()
    end)

    local _, lostBoatValLbl = makeActionBtn(pageSetting, "Mất thuyền 1p tự Reset", Settings.lostBoatAutoReset and "BẬT" or "TẮT", 6, function(_, valLbl)
        Settings.lostBoatAutoReset = not Settings.lostBoatAutoReset
        valLbl.Text = Settings.lostBoatAutoReset and "BẬT" or "TẮT"
        valLbl.BackgroundColor3 = Settings.lostBoatAutoReset and Color3.fromRGB(46, 165, 95) or Color3.fromRGB(130, 52, 60)
        saveConfig()
    end)

    local _, farBoatValLbl = makeActionBtn(pageSetting, "Xa thuyền 3k-5k Reset", Settings.farBoatAutoReset and "BẬT" or "TẮT", 7, function(_, valLbl)
        Settings.farBoatAutoReset = not Settings.farBoatAutoReset
        valLbl.Text = Settings.farBoatAutoReset and "BẬT" or "TẮT"
        valLbl.BackgroundColor3 = Settings.farBoatAutoReset and Color3.fromRGB(46, 165, 95) or Color3.fromRGB(130, 52, 60)
        if not Settings.farBoatAutoReset then
            State.farBoatSince = nil
        end
        saveConfig()
    end)

    local _, espBoatValLbl = makeActionBtn(pageSetting, "ESP Thuyền của tôi", Settings.espBoat and "BẬT" or "TẮT", 8, function(_, valLbl)
        Settings.espBoat = not Settings.espBoat
        valLbl.Text = Settings.espBoat and "BẬT" or "TẮT"
        valLbl.BackgroundColor3 = Settings.espBoat and Color3.fromRGB(46, 165, 95) or Color3.fromRGB(130, 52, 60)
        saveConfig()
    end)

    local _, espIslandValLbl = makeActionBtn(pageSetting, "ESP Đảo sự kiện biển", Settings.espIsland and "BẬT" or "TẮT", 9, function(_, valLbl)
        Settings.espIsland = not Settings.espIsland
        valLbl.Text = Settings.espIsland and "BẬT" or "TẮT"
        valLbl.BackgroundColor3 = Settings.espIsland and Color3.fromRGB(46, 165, 95) or Color3.fromRGB(130, 52, 60)
        saveConfig()
    end)

    local _, espFruitValLbl = makeActionBtn(pageSetting, "ESP Trái ác quỷ", Settings.espFruit and "BẬT" or "TẮT", 10, function(_, valLbl)
        Settings.espFruit = not Settings.espFruit
        valLbl.Text = Settings.espFruit and "BẬT" or "TẮT"
        valLbl.BackgroundColor3 = Settings.espFruit and Color3.fromRGB(46, 165, 95) or Color3.fromRGB(130, 52, 60)
        saveConfig()
    end)

    local footer = Instance.new("Frame", menu)
    footer.Size = UDim2.new(1, -16, 0, 32)
    footer.Position = UDim2.new(0, 8, 1, -40)
    footer.BackgroundTransparency = 1

    local statusLbl = Instance.new("TextLabel", footer)
    statusLbl.Size = UDim2.new(0.65, -4, 1, 0)
    statusLbl.BackgroundTransparency = 1
    statusLbl.TextColor3 = Color3.fromRGB(115, 235, 160)
    statusLbl.Font = Enum.Font.GothamBold
    statusLbl.TextSize = 9
    statusLbl.TextXAlignment = Enum.TextXAlignment.Left
    statusLbl.TextTruncate = Enum.TextTruncate.AtEnd
    State.statusLblRef = statusLbl
    updateStatus()

    local checkBtn = Instance.new("TextButton", footer)
    checkBtn.Size = UDim2.new(0.19, -4, 1, 0)
    checkBtn.Position = UDim2.new(0.66, 0, 0, 0)
    checkBtn.Text = "CHECK"
    checkBtn.TextColor3 = Color3.new(1, 1, 1)
    checkBtn.Font = Enum.Font.GothamBold
    checkBtn.TextSize = 10
    Instance.new("UICorner", checkBtn).CornerRadius = UDim.new(0, 8)
    table.insert(accentBadges, checkBtn)

    local stopBtn = Instance.new("TextButton", footer)
    stopBtn.Size = UDim2.new(0.14, 0, 1, 0)
    stopBtn.Position = UDim2.new(0.86, 0, 0, 0)
    stopBtn.BackgroundColor3 = Color3.fromRGB(200, 52, 58)
    stopBtn.Text = "TẮT"
    stopBtn.TextColor3 = Color3.new(1, 1, 1)
    stopBtn.Font = Enum.Font.GothamBold
    stopBtn.TextSize = 10
    Instance.new("UICorner", stopBtn).CornerRadius = UDim.new(0, 8)

    local activeTabName = "Sea"
    local function applyVisuals()
        local th = THEMES[Settings.themeIdx] or THEMES[1]
        local sc = SCALES[Settings.scaleIdx] or 1
        local onColor, offColor = Color3.fromRGB(46, 165, 95), Color3.fromRGB(130, 52, 60)
        menu.BackgroundColor3 = th.bg
        menuScale.Scale = sc
        logoScale.Scale = sc
        autoValLbl.BackgroundColor3 = Settings.autoExecute and onColor or offColor
        grabValLbl.BackgroundColor3 = Settings.autoGrabFruit and onColor or offColor
        antiRubberValLbl.BackgroundColor3 = Settings.antiRubberReset and onColor or offColor
        lostBoatValLbl.BackgroundColor3 = Settings.lostBoatAutoReset and onColor or offColor
        farBoatValLbl.BackgroundColor3 = Settings.farBoatAutoReset and onColor or offColor
        espBoatValLbl.BackgroundColor3 = Settings.espBoat and onColor or offColor
        espIslandValLbl.BackgroundColor3 = Settings.espIsland and onColor or offColor
        espFruitValLbl.BackgroundColor3 = Settings.espFruit and onColor or offColor
        for _, b in ipairs(actionBtns) do b.BackgroundColor3 = th.btnOff end
        for _, badge in ipairs(accentBadges) do badge.BackgroundColor3 = th.accent end
        for k, b in pairs(tabBtns) do b.BackgroundColor3 = (k == activeTabName) and th.accent or th.btnOff end
        for _, fn in ipairs(triUpdaters) do fn() end
    end
    State.applyVisualsRef = applyVisuals

    local function selectTab(name)
        activeTabName = name
        for k, p in pairs(pages) do p.Visible = (k == name) end
        applyVisuals()
    end

    for _, t in ipairs({
        { "Sea", "Sea Event", 0 },
        { "Dungeon", "Dungeon", 83 },
        { "Fruit", "Fruit", 166 },
        { "Setting", "Setting", 249 },
    }) do
        local b = Instance.new("TextButton", tabBar)
        b.Size = UDim2.new(0, 77, 1, 0)
        b.Position = UDim2.new(0, t[3], 0, 0)
        b.Text = t[2]
        b.TextColor3 = Color3.new(1, 1, 1)
        b.Font = Enum.Font.GothamBold
        b.TextSize = 10
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
        tabBtns[t[1]] = b
        b.MouseButton1Click:Connect(function() selectTab(t[1]) end)
    end
    selectTab("Sea")

    closeBtn.MouseButton1Click:Connect(function() menu.Visible = false end)
    checkBtn.MouseButton1Click:Connect(function()
        local now = os.clock()
        if (now - State.lastCheckClick) < 1.5 then return end
        State.lastCheckClick = now
        sendWebhook("📊 Check thông số (" .. HUB_NAME .. ")", getStatsText(), 65535, 1)
        checkBtn.Text = "ĐÃ GỬI"
        task.delay(1.2, function()
            if State.active and checkBtn.Parent then checkBtn.Text = "CHECK" end
        end)
    end)
    stopBtn.MouseButton1Click:Connect(stopScript)
end)

-- Chờ Data tải xong
task.spawn(function()
    local waited = 0
    while State.active and not hasDataLoaded() and waited < 20 do
        task.wait(0.5)
        waited = waited + 0.5
    end
    if not State.active then return end
    State.lastBeli = getDataValue("Beli")
    State.lastFrag = getDataValue("Fragments")
    State.lastBM = math.floor(State.lastBeli / BELI_STEP)
    State.lastFM = math.floor(State.lastFrag / FRAG_STEP)
    State.dataInitialized = true
    updateStatus()
    sendWebhook(
        "🟢 Script đã chạy! (" .. HUB_NAME .. ")",
        "Đã tự động bật các thông báo theo cấu hình đã lưu.\n" .. getStatsText(),
        5763719,
        1
    )
end)

-- Theo dõi Đêm & Moon (tôn trọng công tắc Mode.Island)
local function evaluateMoonAlert()
    local phase, _, _, isFull, isNearFull = getMoonState()
    if phase and State.lastMoonAlertPhase ~= phase then
        if isFull then
            State.lastMoonAlertPhase = phase
            sendWebhook("🌕 FULL MOON (4/8)!", "Trăng tròn đã lên, tranh thủ làm sự kiện.\n" .. getStatsText(), 16766720, Mode.Island)
        elseif isNearFull then
            State.lastMoonAlertPhase = phase
            sendWebhook("🌖 Cận Full Moon (3/8)!", "Đêm kế tiếp sẽ là Full Moon (4/8).\n" .. getStatsText(), 15844367, Mode.Island)
        end
    end
end

task.spawn(function()
    task.wait(1.5)
    while State.active do
        local t = Lighting.ClockTime
        local nightNow = (t >= 18 or t < 6)
        if nightNow then
            if not State.isCurrentlyNight then
                State.isCurrentlyNight = true
            end
            evaluateMoonAlert()
        elseif State.isCurrentlyNight then
            State.isCurrentlyNight = false
            State.lastMoonAlertPhase = nil
        end
        updateStatus()
        task.wait(2)
    end
end)

-- ===== MODULE: DUNGEON TRACKER (50/50 NĂNG LƯỢNG, -10 MỖI LẦN + BÁO QUA DUNGEON + TÁCH RIÊNG [Dungeon] / [Sea 1/2/3]) =====
local VI_UPPER_MAP = {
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

local function normalizeVi(raw)
    if type(raw) ~= "string" then return "" end
    local s = (raw:gsub("<[^>]->", " "))
    s = (s:gsub("%s+", " "))
    s = (s:gsub("^%s+", "")):gsub("%s+$", "")
    s = string.lower(s)
    for _, pair in ipairs(VI_UPPER_MAP) do
        s = (s:gsub(pair[1], pair[2]))
    end
    return s
end

local function notifyOutOfEnergy(reason, energyVal, maxVal)
    if not State.active then return end
    local now = os.clock()
    if (now - State.lastEnergyAlert) < 45 then return end
    State.lastEnergyAlert = now
    State.inDungeonSession = false
    updateStatus()
    local extra = ""
    if energyVal ~= nil and maxVal ~= nil then
        extra = string.format(" (còn **%d/%d**, cần tối thiểu **%d**)", energyVal, maxVal, DUNGEON_ENERGY_COST)
    elseif energyVal ~= nil then
        extra = string.format(" (còn **%d**, cần tối thiểu **%d**)", energyVal, DUNGEON_ENERGY_COST)
    end
    sendWebhook(
        "[Dungeon] ⚡ Không đủ năng lượng Dungeon!",
        "⚠️ " .. tostring(reason or "Thiếu năng lượng đi Dungeon") .. extra .. "\n" .. getStatsText(),
        15105570,
        Mode.DungeonEnergy,
        false,
        "Dungeon"
    )
end

local function notifyDungeonCleared(reason)
    if not State.active then return end
    local now = os.clock()
    if (now - State.lastDungeonClearAt) < 15 then return end
    State.lastDungeonClearAt = now
    if State.dungeonCount == 0 then
        State.dungeonCount = 1
    end
    updateStatus()
    sendWebhook(
        string.format("[Dungeon] ✅ Qua / Hoàn thành Dungeon #%d!", State.dungeonCount),
        "📌 " .. tostring(reason or "Đã qua màn Dungeon") .. "\n" .. getStatsText(),
        5763719,
        Mode.DungeonFloor,
        false,
        "Dungeon"
    )
end

local function updateDungeonFloor(floorNum)
    floorNum = tonumber(floorNum) or 0
    if floorNum < 1 or floorNum > 100 then return end
    local now = os.clock()
    if floorNum == State.currentFloor and (now - State.lastDungeonFloorAt) < 10 then return end

    if floorNum == 1 and (not State.inDungeonSession or State.currentFloor > 1) then
        State.dungeonCount = State.dungeonCount + 1
        State.inDungeonSession = true
    elseif not State.inDungeonSession then
        State.dungeonCount = State.dungeonCount + 1
        State.inDungeonSession = true
    end

    if floorNum ~= State.currentFloor then
        State.currentFloor = floorNum
        State.lastDungeonFloorAt = now
        updateStatus()
        sendWebhook(
            string.format("[Dungeon] 🏰 Dungeon #%d • Màn %d", State.dungeonCount, State.currentFloor),
            getStatsText(),
            3447003,
            Mode.DungeonFloor,
            false,
            "Dungeon"
        )
    end
end

local DUNGEON_FLOOR_PATTERNS = {
    "floor%s*[:#%-%s]?%s*(%d+)",
    "stage%s*[:#%-%s]?%s*(%d+)",
    "wave%s*[:#%-%s]?%s*(%d+)",
    "room%s*[:#%-%s]?%s*(%d+)",
    "layer%s*[:#%-%s]?%s*(%d+)",
    "round%s*[:#%-%s]?%s*(%d+)",
    "tầng%s*[:#%-%s]?%s*(%d+)",
    "màn%s*[:#%-%s]?%s*(%d+)",
    "đợt%s*[:#%-%s]?%s*(%d+)",
    "vòng%s*[:#%-%s]?%s*(%d+)",
    "phòng%s*[:#%-%s]?%s*(%d+)",
}

local DUNGEON_CLEAR_PHRASES = {
    "dungeon cleared",
    "dungeon complete",
    "floor cleared",
    "stage cleared",
    "wave cleared",
    "room cleared",
    "raid cleared",
    "raid complete",
    "you cleared",
    "hoàn thành",
    "qua màn",
    "vượt ải",
    "vượt tầng",
    "next floor",
    "victory",
    "chiến thắng",
}

local DUNGEON_OUT_PHRASES = {
    "hết năng lượng",
    "không đủ năng lượng",
    "cạn năng lượng",
    "hết vé",
    "không đủ vé",
    "hết lượt",
    "không đủ lượt",
    "not enough energy",
    "out of energy",
    "no energy",
    "insufficient energy",
    "need 10 energy",
    "requires 10 energy",
    "not enough ticket",
    "out of ticket",
    "no ticket",
    "no more ticket",
    "no attempts",
    "no charges",
    "not enough run",
    "out of run",
    "no runs left",
    "0 energy",
    "0 tickets",
    "0 lượt",
    "0 vé",
}

local DUNGEON_BLACKLIST = {
    "beli", "$", "fps", "ping", "tiki", "sea beast", "terrorshark",
    "đêm:", "bounty", "honor", "level", "lv.", "lvl", "cấp ", "máu",
    "hp:", "exp", "mastery", "giá", "price", "shop", "cooldown",
}

local function getObjContextFlags(obj)
    local isDungeonCtx, isBannerCtx, isCombatBar = false, false, false
    local cur = obj
    for _ = 1, 5 do
        if not cur or cur == game then break end
        local n = normalizeVi(cur.Name)
        if n:find("dungeon", 1, true) or n:find("raid", 1, true) or n:find("rift", 1, true)
            or n:find("tower", 1, true) or n:find("trial", 1, true) or n:find("hamnguc", 1, true)
            or n:find("hầm ngục", 1, true) then
            isDungeonCtx = true
        end
        if n:find("notif", 1, true) or n:find("toast", 1, true) or n:find("banner", 1, true)
            or n:find("alert", 1, true) or n:find("popup", 1, true) or n:find("announce", 1, true)
            or n:find("message", 1, true) or n:find("warning", 1, true) or n:find("reward", 1, true) then
            isBannerCtx = true
        end
        if n:find("stamina", 1, true) or n:find("health", 1, true) or n:find("energybar", 1, true)
            or n:find("hpbar", 1, true) or n:find("expbar", 1, true) then
            isCombatBar = true
        end
        cur = cur.Parent
    end
    if not isDungeonCtx and obj.Parent then
        local siblings = obj.Parent:GetChildren()
        if #siblings <= 16 then
            for _, s in ipairs(siblings) do
                if s ~= obj and (s:IsA("TextLabel") or s:IsA("TextButton")) then
                    local ok, stxt = pcall(function() return s.ContentText ~= "" and s.ContentText or s.Text end)
                    if ok and stxt and #stxt <= 60 then
                        local sn = normalizeVi(stxt)
                        if sn:find("dungeon", 1, true) or sn:find("hầm ngục", 1, true)
                            or sn:find("raid ticket", 1, true) then
                            isDungeonCtx = true
                            break
                        end
                    end
                end
            end
        end
    end
    return isDungeonCtx, isBannerCtx, isCombatBar
end

local function parseDungeonGuiObj(obj)
    if not State.active or not obj or not obj.Parent then return end
    local okVis, vis = pcall(function() return obj.Visible end)
    if okVis and not vis then return end

    local okTxt, raw = pcall(function()
        local ct = obj.ContentText
        return (ct and ct ~= "") and ct or obj.Text
    end)
    if not okTxt or type(raw) ~= "string" or raw == "" or #raw > 180 then return end

    local clean = normalizeVi(raw)
    if clean == "" then return end

    local isDungeonCtx, isBannerCtx, isCombatBar = getObjContextFlags(obj)
    if isDungeonCtx then State.dungeonUiSeen = true end

    local hasDungeonWord = clean:find("dungeon", 1, true) ~= nil
        or clean:find("hầm ngục", 1, true) ~= nil
        or clean:find("raid", 1, true) ~= nil

    local hasEnergyWord = clean:find("energy", 1, true) ~= nil
        or clean:find("năng lượng", 1, true) ~= nil
        or clean:find("ticket", 1, true) ~= nil
        or clean:find("vé", 1, true) ~= nil
        or clean:find("lượt", 1, true) ~= nil
        or clean:find("charge", 1, true) ~= nil
        or clean:find("attempt", 1, true) ~= nil

    -- 1. Báo không đủ / hết năng lượng theo cụm chữ
    if isDungeonCtx or isBannerCtx or hasDungeonWord then
        for _, phrase in ipairs(DUNGEON_OUT_PHRASES) do
            if clean:find(phrase, 1, true) then
                notifyOutOfEnergy(raw, State.lastDungeonEnergyNum, 50)
                return
            end
        end
    end

    -- 2. Báo qua màn / hoàn thành Dungeon
    if isDungeonCtx or isBannerCtx or hasDungeonWord or State.inDungeonSession then
        for _, phrase in ipairs(DUNGEON_CLEAR_PHRASES) do
            if clean:find(phrase, 1, true) then
                if isDungeonCtx or hasDungeonWord or State.inDungeonSession then
                    notifyDungeonCleared(raw)
                    return
                end
            end
        end
    end

    -- 3. Theo dõi năng lượng dạng X/Y (đặc biệt 50/50, mỗi lần xài 10 -> <10 là báo thiếu!)
    if not isCombatBar and (isDungeonCtx or hasDungeonWord or hasEnergyWord or clean:match("^%s*%d+%s*/%s*50%s*$")) then
        local a, b = clean:match("(%d+)%s*/%s*(%d+)")
        if a and b then
            local curN, maxN = tonumber(a), tonumber(b)
            local isFiftyScale = (maxN == 50)
            if curN and maxN and maxN >= 1 and maxN <= 500 and (isDungeonCtx or hasEnergyWord or isFiftyScale) then
                local labelKey = obj:GetFullName()
                local prev = State.lastDungeonEnergyPrev[labelKey]
                State.lastDungeonEnergyPrev[labelKey] = curN
                State.lastDungeonEnergyNum = curN
                State.lastDungeonEnergyText = string.format("%d/%d", curN, maxN)

                local minNeed = isFiftyScale and DUNGEON_ENERGY_COST or 1
                if curN < minNeed and (prev == nil or prev >= minNeed) then
                    if isDungeonCtx or hasDungeonWord or hasEnergyWord or isFiftyScale then
                        notifyOutOfEnergy(raw, curN, maxN)
                        return
                    end
                end
            end
        elseif isDungeonCtx and hasEnergyWord then
            local singleNum = clean:match("[:%-]%s*(%d+)%s*$") or clean:match("^(%d+)$")
            if singleNum then
                local curN = tonumber(singleNum)
                if curN then
                    local labelKey = obj:GetFullName()
                    local prev = State.lastDungeonEnergyPrev[labelKey]
                    State.lastDungeonEnergyPrev[labelKey] = curN
                    State.lastDungeonEnergyNum = curN
                    State.lastDungeonEnergyText = tostring(curN)
                    if curN < DUNGEON_ENERGY_COST and (prev == nil or prev >= DUNGEON_ENERGY_COST) then
                        notifyOutOfEnergy(raw, curN, nil)
                        return
                    end
                end
            end
        end
    end

    for _, bad in ipairs(DUNGEON_BLACKLIST) do
        if clean:find(bad, 1, true) then return end
    end

    -- 4. Bắt số màn / tầng Dungeon
    if isDungeonCtx or isBannerCtx or hasDungeonWord or #clean <= 32 then
        for _, pat in ipairs(DUNGEON_FLOOR_PATTERNS) do
            local n = clean:match(pat)
            if n then
                local num = tonumber(n)
                if num and num >= 1 and num <= 100 then
                    updateDungeonFloor(num)
                    return
                end
            end
        end
    end
end

local function watchTextObject(obj)
    if not State.active or not obj or State.textConns[obj] then return end
    if not (obj:IsA("TextLabel") or obj:IsA("TextButton")) then return end
    if State.guiRef and obj:IsDescendantOf(State.guiRef) then return end
    local okSkip, shouldSkip = pcall(function()
        return obj:FindFirstAncestor("ExperienceChat") ~= nil
            or obj:FindFirstAncestor("BubbleChat") ~= nil
            or obj:FindFirstAncestor("dnt86210_HubGui") ~= nil
            or obj:FindFirstAncestor("PlayerList") ~= nil
    end)
    if okSkip and shouldSkip then return end

    pcall(parseDungeonGuiObj, obj)
    task.delay(0.15, function()
        if State.active and obj.Parent then pcall(parseDungeonGuiObj, obj) end
    end)

    local c1 = obj:GetPropertyChangedSignal("Text"):Connect(function()
        if State.active then pcall(parseDungeonGuiObj, obj) end
    end)
    local c2 = obj:GetPropertyChangedSignal("Visible"):Connect(function()
        if State.active and obj.Visible then pcall(parseDungeonGuiObj, obj) end
    end)
    local c3 = obj.AncestryChanged:Connect(function(_, p)
        if not p then clearTextObj(obj) end
    end)
    State.textConns[obj] = { c1, c2, c3 }
end

task.spawn(function()
    local pg = player:WaitForChild("PlayerGui", 15)
    if not pg or not State.active then return end
    for _, v in ipairs(pg:GetDescendants()) do
        watchTextObject(v)
    end
    trackConn(pg.DescendantAdded:Connect(watchTextObject))
end)

local function checkDungeonKV(keyName, val, prevMap)
    local lk = normalizeVi(tostring(keyName))
    local num = tonumber(val)
    if not num then return end

    local isCtx = lk:find("dungeon", 1, true) or lk:find("raid", 1, true) or lk:find("rift", 1, true)
    if isCtx and (lk:find("floor", 1, true) or lk:find("stage", 1, true) or lk:find("wave", 1, true) or lk:find("room", 1, true)) then
        if num >= 1 and num <= 100 then updateDungeonFloor(num) end
    elseif (isCtx or lk:find("ticket", 1, true))
        and (lk:find("energy", 1, true) or lk:find("ticket", 1, true) or lk:find("charge", 1, true)
            or lk:find("stamina", 1, true) or lk:find("attempt", 1, true) or lk:find("run", 1, true)) then
        local isEnergy = lk:find("energy", 1, true) ~= nil
        local minNeed = isEnergy and DUNGEON_ENERGY_COST or 1
        State.lastDungeonEnergyNum = num
        State.lastDungeonEnergyText = isEnergy and string.format("%d/50", num) or tostring(num)
        if prevMap[lk] ~= nil and prevMap[lk] >= minNeed and num < minNeed then
            notifyOutOfEnergy(tostring(keyName) .. " = " .. tostring(num), num, isEnergy and 50 or nil)
        end
        prevMap[lk] = num
    end
end

local function scanAttrAndValues(container)
    if not container then return end
    local prevMap = {}

    local function checkAttrs()
        if not State.active then return end
        for k, v in pairs(container:GetAttributes()) do
            checkDungeonKV(k, v, prevMap)
        end
    end
    checkAttrs()
    trackConn(container.AttributeChanged:Connect(checkAttrs))

    local function watchVal(obj)
        if not State.active or State.valueConns[obj] then return end
        if not (obj:IsA("IntValue") or obj:IsA("NumberValue") or obj:IsA("StringValue")) then return end
        local lk = normalizeVi(obj.Name)
        if not (lk:find("dungeon", 1, true) or lk:find("raid", 1, true) or lk:find("ticket", 1, true) or lk:find("floor", 1, true) or lk:find("energy", 1, true)) then
            return
        end
        checkDungeonKV(obj.Name, obj.Value, prevMap)
        local c1 = obj.Changed:Connect(function(newVal)
            if State.active then checkDungeonKV(obj.Name, newVal, prevMap) end
        end)
        local c2 = obj.AncestryChanged:Connect(function(_, p)
            if not p then clearValueObj(obj) end
        end)
        State.valueConns[obj] = { c1, c2 }
    end

    pcall(function()
        for _, v in ipairs(container:GetDescendants()) do
            watchVal(v)
        end
        trackConn(container.DescendantAdded:Connect(watchVal))
    end)
end

scanAttrAndValues(player)
pcall(function() scanAttrAndValues(Workspace) end)
pcall(function() scanAttrAndValues(ReplicatedStorage) end)

-- Văng game
local function triggerDisconnect(msg)
    if not State.active or State.sentDisconnect then return end
    State.sentDisconnect = true
    sendWebhook(
        "🔴 Văng game!",
        "⚠️ " .. tostring(msg or "Mất kết nối") .. "\n" .. getStatsText(),
        15158332,
        Mode.Disconnect,
        true
    )
end

trackConn(GuiService.ErrorMessageChanged:Connect(function(msg)
    if msg and msg ~= "" then triggerDisconnect(msg) end
end))

pcall(function()
    local promptGui = CoreGui:FindFirstChild("RobloxPromptGui")
    local overlay = promptGui and promptGui:FindFirstChild("promptOverlay")
    if overlay then
        trackConn(overlay.ChildAdded:Connect(function(child)
            if child.Name == "ErrorPrompt" then
                task.delay(0.2, function()
                    local msg = "Disconnected"
                    pcall(function()
                        local lbl = child:FindFirstChild("ErrorMessage", true)
                        if lbl and lbl:IsA("TextLabel") and lbl.Text ~= "" then
                            msg = lbl.Text
                        end
                    end)
                    triggerDisconnect(msg)
                end)
            end
        end))
    end
end)

-- Đảo sự kiện
local ISLAND_META = {
    mirage      = { icon = "🏝️", label = "Mirage Island",      color = 3447003 },
    kitsune     = { icon = "🦊", label = "Kitsune Island",     color = 10181046 },
    frozen      = { icon = "❄️", label = "Frozen Dimension",   color = 5793266 },
    prehistoric = { icon = "🌋", label = "Prehistoric Island", color = 15105570 },
}

local ISLAND_ALIAS = {
    mirageisland      = "mirage",
    mysticisland      = "mirage",
    kitsuneisland     = "kitsune",
    frozendimension   = "frozen",
    prehistoricisland = "prehistoric",
}

local function checkIslandObj(obj)
    if not State.active or not obj then return nil end
    local norm = string.lower(tostring(obj.Name)):gsub("[%s_%-]", "")
    local key = ISLAND_ALIAS[norm]
    if not key then return nil end
    local info = ISLAND_META[key]
    if not State.activeIslands[key] then
        State.activeIslands[key] = { lastSeen = os.clock(), obj = obj }
        sendWebhook(
            info.icon .. " Phát hiện " .. info.label .. "!",
            getStatsText() .. getDistanceText(obj),
            info.color,
            Mode.Island
        )
    else
        State.activeIslands[key].lastSeen = os.clock()
        State.activeIslands[key].obj = obj
    end
    return key
end

local function watchIslandFolder(folder)
    if not folder or State.watchedFolders[folder] then return end
    State.watchedFolders[folder] = true
    for _, v in ipairs(folder:GetChildren()) do checkIslandObj(v) end
    trackConn(folder.ChildAdded:Connect(checkIslandObj))
    trackConn(folder.AncestryChanged:Connect(function(_, p)
        if not p then State.watchedFolders[folder] = nil end
    end))
end

local function bindWorldFolders()
    local wo = Workspace:FindFirstChild("_WorldOrigin")
    if wo then
        watchIslandFolder(wo:FindFirstChild("Locations"))
        if not State.watchedFolders[wo] then
            State.watchedFolders[wo] = true
            trackConn(wo.ChildAdded:Connect(function(c)
                if c.Name == "Locations" then watchIslandFolder(c) end
            end))
        end
    end
    watchIslandFolder(Workspace:FindFirstChild("Map"))
end
bindWorldFolders()

task.spawn(function()
    while State.active do
        task.wait(0.35)
        if not State.active then break end
        local now = os.clock()
        local wo = Workspace:FindFirstChild("_WorldOrigin")
        local locs = wo and wo:FindFirstChild("Locations")
        if locs then
            for _, v in ipairs(locs:GetChildren()) do checkIslandObj(v) end
        end
        local mapF = Workspace:FindFirstChild("Map")
        if mapF then
            for _, v in ipairs(mapF:GetChildren()) do checkIslandObj(v) end
        end
        for key, st in pairs(State.activeIslands) do
            if (now - st.lastSeen) > 6 then State.activeIslands[key] = nil end
        end
    end
end)

-- Tiện ích nhận diện trái ác quỷ
local function isFruitName(name)
    local n = string.lower(tostring(name))
    if n:find("dealer", 1, true) or n:find("notifier", 1, true)
        or n:find("gacha", 1, true) or n:find("storage", 1, true)
        or n:find("shop", 1, true) then
        return false
    end
    return n:find("fruit", 1, true) ~= nil or n:find("trái", 1, true) ~= nil
end

local function isFruitTool(item)
    if not item or not item:IsA("Tool") then return false end
    return isFruitName(item.Name) or item:FindFirstChild("EatRemote") ~= nil
end

local function getFruitHandle(obj)
    if not obj or obj.Parent ~= Workspace then return nil end
    local h = obj:FindFirstChild("Handle")
    if h and h:IsA("BasePart") then return h end
    if obj:IsA("BasePart") then return obj end
    return obj:FindFirstChildWhichIsA("BasePart", true)
end

local function isSpawnedFruitObj(obj)
    if not obj or obj.Parent ~= Workspace then return false end
    if not (obj:IsA("Tool") or obj:IsA("Model")) then return false end
    if obj:FindFirstChildOfClass("Humanoid") then return false end
    if obj:IsA("Tool") then
        return isFruitName(obj.Name) or obj:FindFirstChild("EatRemote") ~= nil
    end
    if obj:FindFirstChild("EatRemote") ~= nil then return true end
    if isFruitName(obj.Name) and obj:FindFirstChild("Handle") ~= nil then
        local h = obj:FindFirstChild("Handle")
        return h:IsA("BasePart") and h.Size.Magnitude <= 30
    end
    return false
end

local function snapshotHeldFruits()
    local set = {}
    for _, src in ipairs({ player:FindFirstChild("Backpack"), player.Character }) do
        if src then
            for _, item in ipairs(src:GetChildren()) do
                if isFruitTool(item) then set[item] = true end
            end
        end
    end
    return set
end

local function findNewFruitName(beforeSet)
    for _, src in ipairs({ player.Character, player:FindFirstChild("Backpack") }) do
        if src then
            for _, item in ipairs(src:GetChildren()) do
                if isFruitTool(item) and not beforeSet[item] then return item.Name end
            end
        end
    end
    return nil
end

local function hasFruit(name)
    for _, src in ipairs({ player:FindFirstChild("Backpack"), player.Character }) do
        if src then
            for _, item in ipairs(src:GetChildren()) do
                if item:IsA("Tool") and item.Name == name then return true end
            end
        end
    end
    return false
end

-- Trái dư / random trong người
local function watchFruits(container)
    if not container or State.watchedContainers[container] then return end
    State.watchedContainers[container] = true
    local function onAdd(item)
        if not State.active or not isFruitTool(item) then return end
        if State.isGrabbingFruit or (os.clock() - State.lastGrabbedAt) < 3 then
            State.notifiedHeldFruits[item.Name] = true
            return
        end
        if State.notifiedHeldFruits[item.Name] then return end
        State.notifiedHeldFruits[item.Name] = true
        sendWebhook("🍎 Trái trong người: **" .. item.Name .. "**", getStatsText(), 15844367, Mode.FruitHeld)
    end
    for _, item in ipairs(container:GetChildren()) do onAdd(item) end
    trackConn(container.ChildAdded:Connect(onAdd))
    trackConn(container.ChildRemoved:Connect(function(item)
        if isFruitTool(item) then
            local n = item.Name
            task.delay(1.5, function()
                if State.active and not hasFruit(n) then State.notifiedHeldFruits[n] = nil end
            end)
        end
    end))
    trackConn(container.AncestryChanged:Connect(function(_, p)
        if not p then State.watchedContainers[container] = nil end
    end))
end

watchFruits(player:FindFirstChild("Backpack"))
watchFruits(player.Character)
trackConn(player.ChildAdded:Connect(function(c)
    if c:IsA("Backpack") then watchFruits(c) end
end))
trackConn(player.CharacterAdded:Connect(function(c)
    task.wait(0.8)
    if not State.active then return end
    watchFruits(c)
    watchFruits(player:FindFirstChild("Backpack"))
end))

-- Tự nhặt trái spawn (FIX văng qua văng lại: di chuyển theo Heartbeat + PlatformStand + xóa vận tốc)
local function grabSpawnedFruit(obj)
    if State.isGrabbingFruit or not State.active or not Settings.autoGrabFruit then return end
    if not isSpawnedFruitObj(obj) then return end
    local handle = getFruitHandle(obj)
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not handle or not hrp or not hum or hum.Health <= 0 then return end

    State.isGrabbingFruit = true
    State.grabCooldown[obj] = os.clock()
    local rawName = obj.Name
    local beforeFruits = snapshotHeldFruits()

    local ok = pcall(function()
        if hum.Sit then
            hum.Sit = false
            task.wait(0.15)
        end

        State.grabSavedHum = hum
        State.grabSavedPlatformStand = hum.PlatformStand
        hum.PlatformStand = true
        zeroVelocity(hrp)

        table.clear(State.grabSavedCollide)
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") and p.CanCollide then
                State.grabSavedCollide[p] = true
                p.CanCollide = false
            end
        end

        local speed = GRAB_SPEEDS[Settings.grabSpeedIdx] or 220
        local maxTime = 45
        local startClock = os.clock()
        local lastStep = startClock
        local arrived = false

        while State.active and Settings.autoGrabFruit do
            if obj.Parent ~= Workspace or not handle.Parent then break end
            if not char.Parent or not hrp.Parent or hum.Health <= 0 then break end
            if (os.clock() - startClock) > maxTime then break end

            local dt = RunService.Heartbeat:Wait()
            if dt <= 0 or dt > 0.25 then dt = 0.03 end

            local targetPos = handle.Position + Vector3.new(0, 1.5, 0)
            local curPos = hrp.Position
            local offset = targetPos - curPos
            local dist = offset.Magnitude

            zeroVelocity(hrp)

            if dist <= 6 then
                hrp.CFrame = CFrame.new(targetPos)
                arrived = true
                break
            else
                local step = math.min(dist, speed * dt)
                local nextPos = curPos + (offset.Unit * step)
                hrp.CFrame = CFrame.new(nextPos)
            end
        end

        if arrived and State.active and Settings.autoGrabFruit and obj.Parent == Workspace and handle.Parent and hrp.Parent then
            for _ = 1, 5 do
                if obj.Parent ~= Workspace or not handle.Parent then break end
                hrp.CFrame = CFrame.new(handle.Position)
                zeroVelocity(hrp)
                if firetouchinterest then
                    pcall(function()
                        firetouchinterest(hrp, handle, 0)
                        task.wait(0.05)
                        firetouchinterest(hrp, handle, 1)
                    end)
                end
                task.wait(0.1)
            end
            task.wait(0.4)
        end
    end)

    cleanupGrabState()
    State.lastGrabbedAt = os.clock()

    local newFruitName = findNewFruitName(beforeFruits)
    local modeUse = math.max(Mode.FruitSpawn, Mode.FruitHeld)

    if ok and newFruitName then
        State.notifiedHeldFruits[newFruitName] = true
        State.grabCooldown[obj] = nil
        sendWebhook("✅ Đã nhặt trái spawn: **" .. newFruitName .. "**", getStatsText(), 5763719, modeUse)
    elseif obj.Parent ~= Workspace and Settings.autoGrabFruit and State.active then
        task.wait(0.3)
        local lateName = findNewFruitName(beforeFruits)
        if lateName then
            State.notifiedHeldFruits[lateName] = true
            sendWebhook("✅ Đã nhặt trái spawn: **" .. lateName .. "**", getStatsText(), 5763719, modeUse)
        else
            sendWebhook("⚠️ Không kịp nhặt trái: **" .. rawName .. "**", "Trái đã biến mất hoặc người khác nhặt trước.\n" .. getStatsText(), 15105570, Mode.FruitSpawn)
        end
        State.grabCooldown[obj] = nil
    end

    State.isGrabbingFruit = false
end

local function findNearestSpawnedFruit()
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end
    local now = os.clock()
    local nearestObj, nearestDist = nil, math.huge

    for _, obj in ipairs(Workspace:GetChildren()) do
        if isSpawnedFruitObj(obj) then
            local lastTry = State.grabCooldown[obj] or 0
            if (now - lastTry) >= 20 then
                local h = getFruitHandle(obj)
                if h then
                    local d = (h.Position - hrp.Position).Magnitude
                    if d < nearestDist then
                        nearestDist = d
                        nearestObj = obj
                    end
                end
            end
        end
    end
    return nearestObj
end

trackConn(Workspace.ChildAdded:Connect(function(obj)
    if not State.active or not obj then return end
    if not (obj:IsA("Tool") or obj:IsA("Model")) then return end
    task.delay(0.4, function()
        if not State.active or not obj or obj.Parent ~= Workspace then return end
        if isSpawnedFruitObj(obj) then
            local now = os.clock()
            if (now - (State.spawnedFruitCooldown[obj.Name] or 0)) >= 15 then
                State.spawnedFruitCooldown[obj.Name] = now
                sendWebhook(
                    "🌳 Trái spawn: **" .. obj.Name .. "**",
                    getStatsText() .. getDistanceText(obj),
                    5763719,
                    Mode.FruitSpawn
                )
            end
        end
    end)
end))

task.spawn(function()
    while State.active do
        task.wait(1.0)
        if not State.active then break end
        for obj in pairs(State.grabCooldown) do
            if not obj or obj.Parent ~= Workspace then State.grabCooldown[obj] = nil end
        end
        if Settings.autoGrabFruit and not State.isGrabbingFruit then
            local target = findNearestSpawnedFruit()
            if target then grabSpawnedFruit(target) end
        end
    end
end)

-- Sea Beast & Terrorshark
local function classifyEnemy(folderName, m)
    if not m or not m:IsA("Model") then return nil end
    local n = string.lower(tostring(m.Name)):gsub("[%s_%-]", "")
    if n:find("terrorshark", 1, true) or n:find("terror", 1, true) then
        return "TS"
    end
    if folderName == "SeaBeasts" or n:find("seabeast", 1, true) then
        return "SB"
    end
    return nil
end

local function regEnt(m, kind)
    if not State.active or not m or not kind or State.activeEntities[m] then return end
    State.activeEntities[m] = { kind = kind, seenAt = os.clock(), removedAt = nil, counted = false }
    local list = {}
    local hum = m:FindFirstChildOfClass("Humanoid")
    if hum then
        table.insert(list, hum.Died:Connect(function()
            if State.activeEntities[m] then State.activeEntities[m].removedAt = os.clock() end
        end))
    end
    table.insert(list, m.AncestryChanged:Connect(function(_, p)
        if not p and State.activeEntities[m] then State.activeEntities[m].removedAt = os.clock() end
    end))
    State.entityConns[m] = list
end

local function watchEnemyFolder(folder, folderName)
    if not folder or State.watchedFolders[folder] then return end
    State.watchedFolders[folder] = true
    for _, m in ipairs(folder:GetChildren()) do regEnt(m, classifyEnemy(folderName, m)) end
    trackConn(folder.ChildAdded:Connect(function(m) regEnt(m, classifyEnemy(folderName, m)) end))
    trackConn(folder.AncestryChanged:Connect(function(_, p)
        if not p then State.watchedFolders[folder] = nil end
    end))
end

watchEnemyFolder(Workspace:FindFirstChild("SeaBeasts"), "SeaBeasts")
watchEnemyFolder(Workspace:FindFirstChild("Enemies"), "Enemies")
trackConn(Workspace.ChildAdded:Connect(function(c)
    if c.Name == "SeaBeasts" or c.Name == "Enemies" then
        watchEnemyFolder(c, c.Name)
    elseif c.Name == "Map" then
        watchIslandFolder(c)
    elseif c.Name == "_WorldOrigin" then
        bindWorldFolders()
    end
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
                    if hum and hum.Health <= 0 then
                        info.removedAt = now
                    else
                        info.seenAt = now
                    end
                else
                    info.removedAt = now
                end
            elseif (now - info.removedAt) > 45 then
                clearEntity(m)
            end
        end

        if State.dataInitialized then
            local curBeli = getDataValue("Beli")
            local curFrag = getDataValue("Fragments")
            local dBeli = curBeli - State.lastBeli
            local dFrag = curFrag - State.lastFrag

            if dBeli >= 15000 or dFrag >= 15 then
                local b0, f0 = State.lastBeli, State.lastFrag
                task.wait(1.0)
                if not State.active then break end
                curBeli = getDataValue("Beli")
                curFrag = getDataValue("Fragments")
                dBeli = curBeli - b0
                dFrag = curFrag - f0
                now = os.clock()

                if (now - State.lastKillReport) >= 2.5 then
                    local chosenInfo, bestScore = nil, -1

                    for _, info in pairs(State.activeEntities) do
                        if not info.counted and info.removedAt and (now - info.removedAt) <= 18 then
                            local score = info.removedAt + (info.kind == "TS" and 1.5 or 0)
                            if score > bestScore then
                                bestScore = score
                                chosenInfo = info
                            end
                        end
                    end

                    if not chosenInfo and dBeli >= 15000 then
                        for _, info in pairs(State.activeEntities) do
                            if not info.counted and (now - info.seenAt) <= 12 then
                                local score = info.seenAt + (info.kind == "TS" and 2.0 or 0)
                                if score > bestScore then
                                    bestScore = score
                                    chosenInfo = info
                                end
                            end
                        end
                    end

                    if chosenInfo then
                        chosenInfo.counted = true
                        State.lastKillReport = now
                        if chosenInfo.kind == "TS" then
                            State.tsCount = State.tsCount + 1
                            updateStatus()
                            sendWebhook(
                                string.format("🦈 Hạ Terrorshark (#%d)", State.tsCount),
                                string.format("➕ **+$%s** | **+f%s**\n%s", formatNum(dBeli), formatNum(dFrag), getStatsText()),
                                15105570,
                                Mode.Kill
                            )
                        else
                            State.sbCount = State.sbCount + 1
                            updateStatus()
                            sendWebhook(
                                string.format("🌊 Hạ Sea Beast (#%d)", State.sbCount),
                                string.format("➕ **+$%s** | **+f%s**\n%s", formatNum(dBeli), formatNum(dFrag), getStatsText()),
                                3066993,
                                Mode.Kill
                            )
                        end
                    end
                end
            end

            State.lastBeli, State.lastFrag = curBeli, curFrag

            local bm = math.floor(curBeli / BELI_STEP)
            if bm > State.lastBM then
                State.lastBM = bm
                sendWebhook(string.format("💰 Mốc %d Triệu Beli!", bm * 2), getStatsText(), 16766720, Mode.Milestone)
            end

            local fm = math.floor(curFrag / FRAG_STEP)
            if fm > State.lastFM then
                State.lastFM = fm
                sendWebhook(string.format("🟣 Mốc %d Nghìn Fragments!", fm * 4), getStatsText(), 10181046, Mode.Milestone)
            end
        end
    end
end)

-- ===== MODULE: ANTI-RUBBERBAND ĐA ĐIỂM (60s) + MẤT THUYỀN 1P + XA THUYỀN 3000m-5000m =====
local ANTI_RUBBER = {
    sampleInterval = 0.17,
    windowSec = 10.0,
    minSamples = 18,
    clusterRadius = 26,
    minStepDist = 18,
    dotThreshold = -0.30,
    jumpDistMin = 50,
    jumpSpeedMin = 240,
    enemySafeRadius = 260,
    triggerDurationSec = 60,
    minActiveHits = 20,
    freshEventWindow = 2.5,
    cleanGraceSec = 4.0,
    cooldownSec = 90,
}

local function hasNearbySeaEnemy(hrp)
    if not hrp then return false end
    for _, folderName in ipairs({ "SeaBeasts", "Enemies" }) do
        local folder = Workspace:FindFirstChild(folderName)
        if folder then
            for _, m in ipairs(folder:GetChildren()) do
                if m:IsA("Model") and classifyEnemy(folderName, m) then
                    local pos = getObjectPos(m)
                    if pos and (pos - hrp.Position).Magnitude <= ANTI_RUBBER.enemySafeRadius then
                        return true
                    end
                end
            end
        end
    end
    return false
end

local function resetRubberTimer()
    State.rubberGlitchSince = nil
    State.rubberLastHitAt = 0
    State.rubberLastRawEventAt = 0
    State.rubberHitCount = 0
    State.rubberLastCountAt = 0
end

local function doSafeReset(kind, detail)
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return end

    State.resetCount = State.resetCount + 1
    State.lastSelfResetAt = os.clock()
    State.lastSelfResetKind = kind or "ANTI_KICK"
    State.lastSelfResetDetail = detail or ""
    resetRubberTimer()
    table.clear(State.posHistory)

    pcall(function()
        hum.Health = 0
    end)
end

local function bindDeathWatcher(char)
    if not State.active or not char then return end
    local hum = char:WaitForChild("Humanoid", 10)
    if not hum then return end

    trackConn(hum.Died:Connect(function()
        if not State.active then return end
        local now = os.clock()
        if (now - State.lastDeathNotifiedAt) < 3 then return end
        State.lastDeathNotifiedAt = now

        local isSelfReset = (now - State.lastSelfResetAt) <= 8
        local boatAlive = hasAliveBoat()
        local reasonText, titleText, colorCode

        if isSelfReset and State.lastSelfResetKind == "ANTI_KICK" then
            titleText = string.format("🔄 Reset nhân vật (#%d)", State.resetCount)
            reasonText = "Reset để anti kick"
            if State.lastSelfResetDetail ~= "" then
                reasonText = reasonText .. " (" .. State.lastSelfResetDetail .. ")"
            end
            colorCode = 15844367
        elseif isSelfReset and State.lastSelfResetKind == "LOST_BOAT_TIMEOUT" then
            titleText = string.format("🔄 Reset nhân vật (#%d)", State.resetCount)
            reasonText = "Reset do mất thuyền (quá 1p chưa reset - script lỗi)"
            colorCode = 15105570
        elseif isSelfReset and State.lastSelfResetKind == "FAR_BOAT" then
            titleText = string.format("🔄 Reset nhân vật (#%d)", State.resetCount)
            reasonText = "Reset do đi xa thuyền (3000m - 5000m)"
            if State.lastSelfResetDetail ~= "" then
                reasonText = reasonText .. " (" .. State.lastSelfResetDetail .. ")"
            end
            colorCode = 15105570
        elseif State.inDungeonSession then
            titleText = "⚠️ Chết / Reset trong Dungeon"
            reasonText = "Reset trong Dungeon"
            colorCode = 15105570
        elseif not boatAlive then
            titleText = "⚠️ Reset nhân vật!"
            reasonText = "Reset do mất thuyền"
            colorCode = 15158332
        else
            titleText = "👤 Reset nhân vật!"
            reasonText = "Reset do chủ reset"
            colorCode = 3447003
        end

        State.lastSelfResetAt = 0
        State.lastSelfResetKind = ""
        State.lastSelfResetDetail = ""
        State.boatLostAt = nil
        State.farBoatSince = nil
        State.hadBoat = false
        State.myBoat = nil
        resetRubberTimer()
        State.lastHrpRef = nil
        table.clear(State.posHistory)

        sendWebhook(
            titleText,
            string.format("📌 **Lý do:** %s\n%s", reasonText, getStatsText()),
            colorCode,
            Mode.Reset
        )
    end))
end

if player.Character then task.spawn(bindDeathWatcher, player.Character) end
trackConn(player.CharacterAdded:Connect(function(char)
    task.spawn(bindDeathWatcher, char)
end))

-- Vòng lặp theo dõi thuyền (mất thuyền > 60s hoặc đi xa thuyền 3000m - 5000m tự reset)
task.spawn(function()
    while State.active do
        task.wait(1.0)
        if not State.active then break end

        local now = os.clock()
        local found = findMyBoat()

        if State.inDungeonSession then
            if found or (State.lastDungeonFloorAt > 0 and (now - State.lastDungeonFloorAt) > 180) then
                State.inDungeonSession = false
            else
                State.boatLostAt = nil
                State.farBoatSince = nil
                continue
            end
        end

        if found then
            local bh = found:FindFirstChildOfClass("Humanoid")
            if not bh or bh.Health > 0 then
                State.myBoat = found
                State.hadBoat = true
                State.boatLostAt = nil
            elseif State.hadBoat and not State.boatLostAt then
                State.boatLostAt = now
                State.farBoatSince = nil
            end
        elseif State.hadBoat and not State.boatLostAt then
            State.boatLostAt = now
            State.farBoatSince = nil
        end

        -- 1. Mất thuyền quá 60s tự reset
        if Settings.lostBoatAutoReset
            and State.boatLostAt
            and (now - State.boatLostAt) >= 60
            and (now - State.lastBoatAutoReset) >= 45
            and not State.isGrabbingFruit then
            State.lastBoatAutoReset = now
            State.boatLostAt = nil
            State.farBoatSince = nil
            State.hadBoat = false
            State.myBoat = nil
            doSafeReset("LOST_BOAT_TIMEOUT", "Mất thuyền hơn 60 giây chưa reset")
            continue
        end

        -- 2. Đi xa thuyền từ 3000m đến 5000m (liên tục 3s) tự reset
        if Settings.farBoatAutoReset
            and not State.isGrabbingFruit
            and (now - State.lastGrabbedAt) >= 5
            and State.myBoat
            and State.myBoat.Parent
            and not State.boatLostAt then
            local char = player.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local boatPos = getObjectPos(State.myBoat)

            if hrp and hum and hum.Health > 0 and boatPos then
                local distM = studsToMeters((boatPos - hrp.Position).Magnitude)
                if distM >= FAR_BOAT_MIN_METERS and distM <= FAR_BOAT_MAX_METERS then
                    if not State.farBoatSince then
                        State.farBoatSince = now
                    elseif (now - State.farBoatSince) >= FAR_BOAT_HOLD_SEC
                        and (now - State.lastFarBoatReset) >= 45 then
                        State.lastFarBoatReset = now
                        State.farBoatSince = nil
                        State.boatLostAt = nil
                        State.hadBoat = false
                        State.myBoat = nil
                        doSafeReset("FAR_BOAT", string.format("Cách thuyền %dm", distM))
                    end
                else
                    State.farBoatSince = nil
                end
            else
                State.farBoatSince = nil
            end
        else
            State.farBoatSince = nil
        end
    end
end)

-- Vòng lặp chống giật đa điểm (chỉ reset khi giật/văng liên tục đủ 1 phút)
task.spawn(function()
    while State.active do
        task.wait(ANTI_RUBBER.sampleInterval)
        if not State.active or not Settings.antiRubberReset then
            resetRubberTimer()
            table.clear(State.posHistory)
            continue
        end

        local now = os.clock()
        if (now - State.lastRubberReset) < ANTI_RUBBER.cooldownSec
            or State.isGrabbingFruit
            or (now - State.lastGrabbedAt) < 5 then
            resetRubberTimer()
            table.clear(State.posHistory)
            continue
        end

        local char = player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hrp or not hum or hum.Health <= 0 then
            resetRubberTimer()
            State.lastHrpRef = nil
            table.clear(State.posHistory)
            continue
        end

        if hrp ~= State.lastHrpRef then
            State.lastHrpRef = hrp
            resetRubberTimer()
            table.clear(State.posHistory)
        end

        local hist = State.posHistory
        table.insert(hist, { t = now, p = hrp.Position })
        while #hist > 0 and (now - hist[1].t) > ANTI_RUBBER.windowSec do
            table.remove(hist, 1)
        end

        if #hist >= ANTI_RUBBER.minSamples then
            local totalPath = 0
            local reversals = 0
            local bigJumpCount = 0
            local prevDir = nil
            local isLatestJump = false
            local isLatestRevisit = false
            local latestSpeed = 0

            local clusters = { hist[1].p }
            local visitedBefore = { [1] = true }
            local lastCluster = 1
            local revisitCount = 0

            for i = 2, #hist do
                local delta = hist[i].p - hist[i - 1].p
                local dist = delta.Magnitude
                local dt = math.max(hist[i].t - hist[i - 1].t, 0.05)
                local speed = dist / dt
                if i == #hist then latestSpeed = speed end

                if dist >= ANTI_RUBBER.minStepDist then
                    totalPath = totalPath + dist
                    local dir = delta.Unit
                    if prevDir and prevDir:Dot(dir) < ANTI_RUBBER.dotThreshold then
                        reversals = reversals + 1
                    end
                    prevDir = dir
                end

                if dist >= ANTI_RUBBER.jumpDistMin and speed >= ANTI_RUBBER.jumpSpeedMin then
                    bigJumpCount = bigJumpCount + 1
                    if i == #hist then isLatestJump = true end
                end

                local p = hist[i].p
                local cid = nil
                for idx, center in ipairs(clusters) do
                    if (p - center).Magnitude <= ANTI_RUBBER.clusterRadius then
                        cid = idx
                        break
                    end
                end
                if not cid and #clusters < 25 then
                    table.insert(clusters, p)
                    cid = #clusters
                end
                if cid and cid ~= lastCluster then
                    if visitedBefore[cid] then
                        revisitCount = revisitCount + 1
                        if i == #hist and dist >= ANTI_RUBBER.minStepDist then
                            isLatestRevisit = true
                        end
                    end
                    visitedBefore[lastCluster] = true
                    lastCluster = cid
                end
            end

            if isLatestJump or (isLatestRevisit and latestSpeed >= 150) then
                State.rubberLastRawEventAt = now
            end

            local netDist = (hist[#hist].p - hist[1].p).Magnitude
            local efficiency = totalPath > 0 and (netDist / totalPath) or 1
            local strictMode = hasNearbySeaEnemy(hrp) or State.inDungeonSession

            local multiPointGlitch, reversalGlitch = false, false
            if strictMode then
                multiPointGlitch = (#clusters >= 2 and revisitCount >= 7 and bigJumpCount >= 6 and totalPath >= 520 and efficiency <= 0.22)
                reversalGlitch = (reversals >= 11 and bigJumpCount >= 5 and totalPath >= 560 and efficiency <= 0.15)
            else
                multiPointGlitch = (#clusters >= 2 and revisitCount >= 6 and bigJumpCount >= 4 and totalPath >= 420 and efficiency <= 0.25)
                reversalGlitch = (reversals >= 8 and bigJumpCount >= 4 and totalPath >= 460 and efficiency <= 0.20)
            end

            local isActivelyGlitching = (multiPointGlitch or reversalGlitch)
                and (now - (State.rubberLastRawEventAt or 0)) <= ANTI_RUBBER.freshEventWindow

            if isActivelyGlitching then
                if not State.rubberGlitchSince then
                    State.rubberGlitchSince = now
                    State.rubberHitCount = 0
                    State.rubberLastCountAt = 0
                end
                State.rubberLastHitAt = now

                if (now - (State.rubberLastCountAt or 0)) >= 1.0 then
                    State.rubberLastCountAt = now
                    State.rubberHitCount = (State.rubberHitCount or 0) + 1
                end

                local elapsed = now - State.rubberGlitchSince
                if elapsed >= ANTI_RUBBER.triggerDurationSec
                    and (State.rubberHitCount or 0) >= ANTI_RUBBER.minActiveHits then
                    local hits = State.rubberHitCount
                    resetRubberTimer()
                    State.lastRubberReset = now
                    local tag = multiPointGlitch and "giật đa điểm" or "đảo hướng liên tục"
                    local detail = string.format(
                        "%s %.0fs (%d nhịp lỗi): %d cụm, lặp %d lần, %d cú nhảy, %.0f studs (hiệu suất %.0f%%), đảo %d lần",
                        tag, elapsed, hits, #clusters, revisitCount, bigJumpCount, totalPath, efficiency * 100, reversals
                    )
                    doSafeReset("ANTI_KICK", detail)
                end
            elseif State.rubberGlitchSince
                and ((now - (State.rubberLastHitAt or 0)) > ANTI_RUBBER.cleanGraceSec or efficiency > 0.45) then
                resetRubberTimer()
            end
        end
    end
end)

-- ===== MODULE: ESP THUYỀN CỦA TÔI / ĐẢO SỰ KIỆN BIỂN / TRÁI ÁC QUỶ =====
local function getESPFolder()
    if State.espFolder and State.espFolder.Parent then return State.espFolder end
    local f = Instance.new("Folder")
    f.Name = "dnt86210_ESP"
    pcall(function() f.Parent = (gethui and gethui()) or CoreGui end)
    if not f.Parent then f.Parent = player:FindFirstChild("PlayerGui") end
    State.espFolder = f
    return f
end

local function updateESPItem(target, labelText, color)
    if not target or not target.Parent then return end
    local adornee = target
    if target:IsA("Model") then
        adornee = target.PrimaryPart or target:FindFirstChild("VehicleSeat")
            or target:FindFirstChild("Handle") or target:FindFirstChildWhichIsA("BasePart", true)
    end
    if not adornee or not adornee:IsA("BasePart") then return end

    local bb = State.espObjects[target]
    if not bb or not bb.Parent then
        bb = Instance.new("BillboardGui")
        bb.AlwaysOnTop = true
        bb.Size = UDim2.new(0, 220, 0, 32)
        bb.StudsOffset = Vector3.new(0, 4, 0)
        bb.Adornee = adornee
        bb.Parent = getESPFolder()

        local txt = Instance.new("TextLabel", bb)
        txt.Name = "Lbl"
        txt.Size = UDim2.new(1, 0, 1, 0)
        txt.BackgroundTransparency = 1
        txt.Font = Enum.Font.GothamBold
        txt.TextSize = 11
        txt.TextStrokeTransparency = 0.25
        txt.TextColor3 = color
        txt.Text = labelText
        State.espObjects[target] = bb
    else
        bb.Adornee = adornee
        local lbl = bb:FindFirstChild("Lbl")
        if lbl then
            lbl.Text = labelText
            lbl.TextColor3 = color
        end
    end
end

task.spawn(function()
    while State.active do
        task.wait(0.6)
        if not State.active then break end
        local char = player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local keepSet = {}

        if hrp then
            if Settings.espBoat and State.myBoat and State.myBoat.Parent then
                local pos = getObjectPos(State.myBoat)
                if pos then
                    local dist = studsToMeters((pos - hrp.Position).Magnitude)
                    updateESPItem(State.myBoat, string.format("⛵ Thuyền của tôi [%dm]", dist), Color3.fromRGB(90, 200, 255))
                    keepSet[State.myBoat] = true
                end
            end

            if Settings.espIsland then
                for key, st in pairs(State.activeIslands) do
                    local obj = st.obj
                    if obj and obj.Parent then
                        local pos = getObjectPos(obj)
                        if pos then
                            local meta = ISLAND_META[key]
                            local dist = studsToMeters((pos - hrp.Position).Magnitude)
                            updateESPItem(obj, string.format("%s %s [%dm]", meta.icon, meta.label, dist), Color3.fromRGB(255, 220, 75))
                            keepSet[obj] = true
                        end
                    end
                end
            end

            if Settings.espFruit then
                for _, obj in ipairs(Workspace:GetChildren()) do
                    if isSpawnedFruitObj(obj) then
                        local pos = getObjectPos(obj)
                        if pos then
                            local dist = studsToMeters((pos - hrp.Position).Magnitude)
                            updateESPItem(obj, string.format("🍎 %s [%dm]", obj.Name, dist), Color3.fromRGB(95, 255, 130))
                            keepSet[obj] = true
                        end
                    end
                end
            end
        end

        for target, bb in pairs(State.espObjects) do
            if not keepSet[target] or not target.Parent then
                pcall(function() bb:Destroy() end)
                State.espObjects[target] = nil
            end
        end
    end
end)
