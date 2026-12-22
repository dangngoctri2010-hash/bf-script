-- dnt86210 Hub - Blox Fruits Notifier + Auto Grab Fruit + Anti-Rubberband + Boat Watch + ESP (Full Version)
local env = (getgenv and getgenv()) or _G
if env.BF_Notifier_Cleanup then
    pcall(env.BF_Notifier_Cleanup)
    env.BF_Notifier_Cleanup = nil
end

local HUB_NAME = "Usagi Hub-dnt"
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
local STUDS_PER_METER = 7.3 -- Quy đổi studs sang mét khớp đồng hồ Blox Fruits

local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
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
local GRAB_SPEEDS = { 160, 220, 300 }

local Settings = {
    autoExecute = true,
    themeIdx = 1,
    scaleIdx = 3,
    autoGrabFruit = false,
    grabSpeedIdx = 2,
    antiRubberReset = true,
    lostBoatAutoReset = true,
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

-- Trạng thái toàn cục
local active = true
local connections = {}
local textConns = {}
local entityConns = {}
local watchedContainers = {}
local watchedFolders = {}
local guiRef = nil
local statusLblRef = nil
local applyVisualsRef = nil

local sbCount, tsCount = 0, 0
local dungeonCount, currentFloor = 0, 0
local inDungeonSession = false
local isCurrentlyNight = false
local lastMoonAlertPhase = nil

local notifiedHeldFruits = {}
local spawnedFruitCooldown = {}
local grabCooldown = {}
local activeIslands = {}
local activeEntities = {}

local isGrabbingFruit = false
local activeGrabTween = nil
local grabBodyVel = nil
local grabSavedCollide = {}
local lastGrabbedAt = 0

local posHistory = {}
local lastRubberReset = 0
local rubberStrikes = 0
local lastSelfResetAt = 0
local lastSelfResetKind = "" -- "ANTI_KICK" | "LOST_BOAT_TIMEOUT"
local lastSelfResetDetail = ""
local lastDeathNotifiedAt = 0
local resetCount = 0

-- Theo dõi thuyền của tôi
local myBoat = nil
local hadBoat = false
local boatLostAt = nil
local lastBoatAutoReset = 0

-- ESP cache
local espFolder = nil
local espObjects = {} -- [instance] = BillboardGui

local lastKillReport = 0
local lastEnergyAlert = 0
local lastCheckClick = 0
local lastCopyClick = 0
local sentDisconnect = false

local dataInitialized = false
local lastBeli, lastFrag = 0, 0
local lastBM, lastFM = 0, 0

local function trackConn(conn)
    if conn then
        table.insert(connections, conn)
    end
    return conn
end

local function clearTextObj(obj)
    local list = textConns[obj]
    if list then
        for _, c in ipairs(list) do
            pcall(function() c:Disconnect() end)
        end
        textConns[obj] = nil
    end
end

local function clearEntity(m)
    local list = entityConns[m]
    if list then
        for _, c in ipairs(list) do
            pcall(function() c:Disconnect() end)
        end
        entityConns[m] = nil
    end
    activeEntities[m] = nil
end

local function cleanupGrabState()
    if activeGrabTween then
        pcall(function() activeGrabTween:Cancel() end)
        activeGrabTween = nil
    end
    if grabBodyVel then
        pcall(function() grabBodyVel:Destroy() end)
        grabBodyVel = nil
    end
    for part, orig in pairs(grabSavedCollide) do
        if part and part.Parent then
            pcall(function() part.CanCollide = orig end)
        end
    end
    table.clear(grabSavedCollide)
end

local function clearAllESP()
    for target, bb in pairs(espObjects) do
        pcall(function() bb:Destroy() end)
        espObjects[target] = nil
    end
    if espFolder then
        pcall(function() espFolder:Destroy() end)
        espFolder = nil
    end
end

local function stopScript()
    if not active then return end
    active = false
    cleanupGrabState()
    clearAllESP()
    isGrabbingFruit = false
    table.clear(posHistory)
    for _, c in ipairs(connections) do
        pcall(function() c:Disconnect() end)
    end
    table.clear(connections)
    for obj in pairs(textConns) do
        clearTextObj(obj)
    end
    for m in pairs(entityConns) do
        clearEntity(m)
    end
    table.clear(watchedContainers)
    table.clear(watchedFolders)
    if guiRef then
        pcall(function() guiRef:Destroy() end)
        guiRef = nil
    end
    env.BF_Notifier_Cleanup = nil
end
env.BF_Notifier_Cleanup = stopScript

-- Hỗ trợ dữ liệu & định dạng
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

-- Tọa độ dự phòng Tiki Outpost (Sea 3) nếu chưa tìm thấy object trong map
local TIKI_FALLBACK_POS = Vector3.new(-16218, 9, 445)

local function getTikiDistanceText()
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return "Không rõ" end

    local tikiPos = nil
    local wo = Workspace:FindFirstChild("_WorldOrigin")
    local locs = wo and wo:FindFirstChild("Locations")
    if locs then
        for _, v in ipairs(locs:GetChildren()) do
            local n = string.lower(v.Name)
            if n:find("tiki") then
                tikiPos = getObjectPos(v)
                if tikiPos then break end
            end
        end
    end
    if not tikiPos then
        local mapF = Workspace:FindFirstChild("Map")
        if mapF then
            for _, v in ipairs(mapF:GetChildren()) do
                local n = string.lower(v.Name)
                if n:find("tiki") then
                    tikiPos = getObjectPos(v)
                    if tikiPos then break end
                end
            end
        end
    end
    if not tikiPos then
        tikiPos = TIKI_FALLBACK_POS
    end
    return string.format("%dm", studsToMeters((tikiPos - hrp.Position).Magnitude))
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
    local floorText = currentFloor > 0 and tostring(currentFloor) or "-"
    local _, moonText = getMoonState()
    return string.format(
        "👤 Nhân vật: **%s**\n📍 Cách Tiki Outpost: **%s**\n🌙 Đêm: **%s**\n💰 Beli: **$%s**\n🟣 Fragments: **f%s**\n🏰 Dungeon: **%d** (Màn **%s**)\n🌊 Sea Beast: **%d** | 🦈 Terrorshark: **%d**",
        player.Name, getTikiDistanceText(), moonText, formatNum(getDataValue("Beli")), formatNum(getDataValue("Fragments")), dungeonCount, floorText, sbCount, tsCount
    )
end

local function updateStatus()
    if statusLblRef and statusLblRef.Parent then
        local fTxt = currentFloor > 0 and ("Màn " .. currentFloor) or "Màn -"
        local _, _, moonShort = getMoonState()
        statusLblRef.Text = string.format(
            "Đêm: %s • Tiki: %s • SB: %d • TS: %d • DG: %d (%s)",
            moonShort, getTikiDistanceText(), sbCount, tsCount, dungeonCount, fTxt
        )
    end
end

local function sendWebhook(title, desc, color, modeVal, sync)
    if not active or not req or modeVal == 0 then return end
    local shouldTag = (modeVal == 2 and ROLE_ID ~= "")
    local payload = {
        allowed_mentions = shouldTag and { roles = { ROLE_ID } } or { parse = {} },
        embeds = {{
            title = tostring(title),
            description = tostring(desc),
            color = color or 3447003,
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
                if got and asset and asset ~= "" and active and btn.Parent then
                    btn.Image = asset
                    btn.ScaleType = Enum.ScaleType.Crop
                    loaded = true
                end
            end
        end
        if not loaded and LOGO_IMAGE_ID ~= "" and active and btn.Parent then
            btn.Image = LOGO_IMAGE_ID
            btn.ScaleType = Enum.ScaleType.Crop
            loaded = true
        end
        if loaded and active and fallbackLbl and fallbackLbl.Parent then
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
    local dragging = false
    local moved = false
    local dragInput = nil
    local startPos = nil
    local startObjPos = nil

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
        if not dragging or not active then return end
        if input == dragInput or input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - startPos
            if delta.Magnitude > 8 then
                moved = true
            end
            if moved then
                obj.Position = UDim2.new(
                    startObjPos.X.Scale,
                    startObjPos.X.Offset + delta.X,
                    startObjPos.Y.Scale,
                    startObjPos.Y.Offset + delta.Y
                )
            end
        end
    end))

    trackConn(UserInputService.InputEnded:Connect(function(input)
        if input == dragInput then
            local wasTap = not moved
            dragging = false
            dragInput = nil
            if wasTap and onTap then
                onTap()
            end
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
    if ownerAttr == player.Name or ownerAttr == player.UserId then
        return true
    end
    if boat.Name:find(player.Name) then
        return true
    end
    return false
end

local function findMyBoat()
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum and hum.SeatPart then
        local seat = hum.SeatPart
        local boats = Workspace:FindFirstChild("Boats")
        if boats and seat:IsDescendantOf(boats) then
            local cur = seat
            while cur and cur.Parent ~= boats do
                cur = cur.Parent
            end
            if cur then
                return cur
            end
        end
    end
    local boats = Workspace:FindFirstChild("Boats")
    if boats then
        if myBoat and myBoat.Parent == boats then
            return myBoat
        end
        for _, b in ipairs(boats:GetChildren()) do
            if isBoatOwnedByMe(b) then
                return b
            end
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
    guiRef = gui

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
        if not active then return end
        rot = (rot + dt * 130) % 360
        logoGrad.Rotation = rot
        if menu.Visible then
            menuGrad.Rotation = rot
        end
    end))

    local topBar = Instance.new("Frame", menu)
    topBar.Size = UDim2.new(1, -16, 0, 32)
    topBar.Position = UDim2.new(0, 8, 0, 8)
    topBar.BackgroundTransparency = 1

    attachDraggable(topBar)
    attachDraggable(logoBtn, function()
        menu.Visible = not menu.Visible
    end)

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

    local triUpdaters = {}
    local actionBtns = {}
    local accentBadges = {}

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

    local function makeTriBtn(parent, labelText, key, order)
        local btn = Instance.new("TextButton", parent)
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

    local function makeActionBtn(parent, labelText, initVal, order, onClick)
        local th = THEMES[Settings.themeIdx] or THEMES[1]
        local btn = Instance.new("TextButton", parent)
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
        lbl.TextSize = 9.5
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
    makeTriBtn(pageDungeon, "Màn Dungeon", "DungeonFloor", 1)
    makeTriBtn(pageDungeon, "Hết năng lượng Dungeon", "DungeonEnergy", 2)

    -- Tab 3: Fruit
    makeTriBtn(pageFruit, "Trái dư / random", "FruitHeld", 1)
    makeTriBtn(pageFruit, "Trái spawn map", "FruitSpawn", 2)

    local _, grabValLbl = makeActionBtn(pageFruit, "Tự nhặt trái spawn", Settings.autoGrabFruit and "BẬT" or "TẮT", 3, function(_, valLbl)
        Settings.autoGrabFruit = not Settings.autoGrabFruit
        valLbl.Text = Settings.autoGrabFruit and "BẬT" or "TẮT"
        valLbl.BackgroundColor3 = Settings.autoGrabFruit and Color3.fromRGB(46, 165, 95) or Color3.fromRGB(130, 52, 60)
        if not Settings.autoGrabFruit then
            cleanupGrabState()
            isGrabbingFruit = false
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
        if applyVisualsRef then applyVisualsRef() end
        saveConfig()
    end)
    table.insert(accentBadges, themeValLbl)

    local _, scaleValLbl = makeActionBtn(pageSetting, "Độ to / nhỏ UI", string.format("%.0f%%", (SCALES[Settings.scaleIdx] or 1) * 100), 3, function(_, valLbl)
        Settings.scaleIdx = (Settings.scaleIdx % #SCALES) + 1
        valLbl.Text = string.format("%.0f%%", SCALES[Settings.scaleIdx] * 100)
        if applyVisualsRef then applyVisualsRef() end
        saveConfig()
    end)
    table.insert(accentBadges, scaleValLbl)

    local _, svvValLbl = makeActionBtn(pageSetting, "Link SVV (Copy)", "COPY", 4, function(_, valLbl)
        local now = os.clock()
        if (now - lastCopyClick) < 2 then return end
        lastCopyClick = now
        local ok = copyToClipboard(PRIVATE_SERVER_LINK)
        valLbl.Text = ok and "ĐÃ COPY" or "LỖI CLIP"
        valLbl.BackgroundColor3 = ok and Color3.fromRGB(46, 165, 95) or Color3.fromRGB(185, 65, 55)
        sendWebhook("🔗 Link Private Server", "Link SVV: " .. PRIVATE_SERVER_LINK .. "\n" .. getStatsText(), 3447003, 1)
        task.delay(1.8, function()
            if active and valLbl.Parent then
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
            rubberStrikes = 0
            table.clear(posHistory)
        end
        saveConfig()
    end)

    local _, lostBoatValLbl = makeActionBtn(pageSetting, "Mất thuyền 1p tự Reset", Settings.lostBoatAutoReset and "BẬT" or "TẮT", 6, function(_, valLbl)
        Settings.lostBoatAutoReset = not Settings.lostBoatAutoReset
        valLbl.Text = Settings.lostBoatAutoReset and "BẬT" or "TẮT"
        valLbl.BackgroundColor3 = Settings.lostBoatAutoReset and Color3.fromRGB(46, 165, 95) or Color3.fromRGB(130, 52, 60)
        saveConfig()
    end)

    local _, espBoatValLbl = makeActionBtn(pageSetting, "ESP Thuyền của tôi", Settings.espBoat and "BẬT" or "TẮT", 7, function(_, valLbl)
        Settings.espBoat = not Settings.espBoat
        valLbl.Text = Settings.espBoat and "BẬT" or "TẮT"
        valLbl.BackgroundColor3 = Settings.espBoat and Color3.fromRGB(46, 165, 95) or Color3.fromRGB(130, 52, 60)
        saveConfig()
    end)

    local _, espIslandValLbl = makeActionBtn(pageSetting, "ESP Đảo sự kiện biển", Settings.espIsland and "BẬT" or "TẮT", 8, function(_, valLbl)
        Settings.espIsland = not Settings.espIsland
        valLbl.Text = Settings.espIsland and "BẬT" or "TẮT"
        valLbl.BackgroundColor3 = Settings.espIsland and Color3.fromRGB(46, 165, 95) or Color3.fromRGB(130, 52, 60)
        saveConfig()
    end)

    local _, espFruitValLbl = makeActionBtn(pageSetting, "ESP Trái ác quỷ", Settings.espFruit and "BẬT" or "TẮT", 9, function(_, valLbl)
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
    statusLblRef = statusLbl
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
        menu.BackgroundColor3 = th.bg
        menuScale.Scale = sc
        logoScale.Scale = sc
        autoValLbl.BackgroundColor3 = Settings.autoExecute and Color3.fromRGB(46, 165, 95) or Color3.fromRGB(130, 52, 60)
        grabValLbl.BackgroundColor3 = Settings.autoGrabFruit and Color3.fromRGB(46, 165, 95) or Color3.fromRGB(130, 52, 60)
        antiRubberValLbl.BackgroundColor3 = Settings.antiRubberReset and Color3.fromRGB(46, 165, 95) or Color3.fromRGB(130, 52, 60)
        lostBoatValLbl.BackgroundColor3 = Settings.lostBoatAutoReset and Color3.fromRGB(46, 165, 95) or Color3.fromRGB(130, 52, 60)
        espBoatValLbl.BackgroundColor3 = Settings.espBoat and Color3.fromRGB(46, 165, 95) or Color3.fromRGB(130, 52, 60)
        espIslandValLbl.BackgroundColor3 = Settings.espIsland and Color3.fromRGB(46, 165, 95) or Color3.fromRGB(130, 52, 60)
        espFruitValLbl.BackgroundColor3 = Settings.espFruit and Color3.fromRGB(46, 165, 95) or Color3.fromRGB(130, 52, 60)
        for _, b in ipairs(actionBtns) do
            b.BackgroundColor3 = th.btnOff
        end
        for _, badge in ipairs(accentBadges) do
            badge.BackgroundColor3 = th.accent
        end
        for k, b in pairs(tabBtns) do
            b.BackgroundColor3 = (k == activeTabName) and th.accent or th.btnOff
        end
        for _, fn in ipairs(triUpdaters) do
            fn()
        end
    end
    applyVisualsRef = applyVisuals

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
        if (now - lastCheckClick) < 1.5 then return end
        lastCheckClick = now
        sendWebhook("📊 Check thông số (" .. HUB_NAME .. ")", getStatsText(), 65535, 1)
        checkBtn.Text = "ĐÃ GỬI"
        task.delay(1.2, function()
            if active and checkBtn.Parent then checkBtn.Text = "CHECK" end
        end)
    end)
    stopBtn.MouseButton1Click:Connect(stopScript)
end)

-- Chờ Data tải xong trước khi gửi báo khởi động & đồng bộ Beli/Fragments
task.spawn(function()
    local waited = 0
    while active and not hasDataLoaded() and waited < 20 do
        task.wait(0.5)
        waited = waited + 0.5
    end
    if not active then return end
    lastBeli = getDataValue("Beli")
    lastFrag = getDataValue("Fragments")
    lastBM = math.floor(lastBeli / BELI_STEP)
    lastFM = math.floor(lastFrag / FRAG_STEP)
    dataInitialized = true
    updateStatus()
    sendWebhook(
        "🟢 Script đã chạy! (" .. HUB_NAME .. ")",
        "Đã tự động bật các thông báo theo cấu hình đã lưu.\n" .. getStatsText(),
        5763719,
        1
    )
end)

-- Theo dõi Đêm & Moon
local function evaluateMoonAlert()
    local phase, _, _, isFull, isNearFull = getMoonState()
    if phase and lastMoonAlertPhase ~= phase then
        if isFull then
            lastMoonAlertPhase = phase
            sendWebhook("🌕 FULL MOON (4/8)!", "Trăng tròn đã lên, tranh thủ làm sự kiện.\n" .. getStatsText(), 16766720, 2)
        elseif isNearFull then
            lastMoonAlertPhase = phase
            sendWebhook("🌖 Cận Full Moon (3/8)!", "Đêm kế tiếp sẽ là Full Moon (4/8).\n" .. getStatsText(), 15844367, Mode.Island)
        end
    end
end

task.spawn(function()
    task.wait(1.5)
    if not active then return end
    local t0 = Lighting.ClockTime
    if t0 >= 18 or t0 < 6 then
        isCurrentlyNight = true
        updateStatus()
        evaluateMoonAlert()
    end
    while active do
        task.wait(2)
        if not active then break end
        local t = Lighting.ClockTime
        local nightNow = (t >= 18 or t < 6)
        if nightNow and not isCurrentlyNight then
            isCurrentlyNight = true
            updateStatus()
            evaluateMoonAlert()
        elseif not nightNow and isCurrentlyNight then
            isCurrentlyNight = false
            lastMoonAlertPhase = nil
            updateStatus()
        end
        updateStatus()
    end
end)

-- Dungeon tracker
local function notifyOutOfEnergy(reason)
    if not active then return end
    local now = os.clock()
    if (now - lastEnergyAlert) < 60 then return end
    lastEnergyAlert = now
    inDungeonSession = false
    updateStatus()
    sendWebhook(
        "⚡ Hết năng lượng Dungeon!",
        "⚠️ " .. tostring(reason or "Hết năng lượng đi Dungeon") .. "\n" .. getStatsText(),
        15105570,
        Mode.DungeonEnergy
    )
end

local function updateDungeonFloor(floorNum)
    floorNum = tonumber(floorNum) or 0
    if floorNum < 1 or floorNum > 100 then return end
    if floorNum == 1 and (not inDungeonSession or currentFloor > 1) then
        dungeonCount = dungeonCount + 1
        inDungeonSession = true
    elseif not inDungeonSession then
        dungeonCount = dungeonCount + 1
        inDungeonSession = true
    end
    if floorNum ~= currentFloor then
        currentFloor = floorNum
        updateStatus()
        sendWebhook(string.format("🏰 Dungeon #%d • Màn %d", dungeonCount, currentFloor), getStatsText(), 3447003, Mode.DungeonFloor)
    end
end

local function parseDungeonText(raw)
    if type(raw) ~= "string" or raw == "" or #raw > 140 then return end
    local lower = string.lower(raw)

    local hasDungeonCtx = lower:find("dungeon") or lower:find("hầm ngục") or lower:find("raid ticket") or lower:find("dungeon energy")
    local hasEnergyWord = lower:find("energy") or lower:find("năng lượng") or lower:find("ticket") or lower:find("vé") or lower:find("stamina") or lower:find("lượt")
    local isOutOf = lower:find("0/")
        or lower:find("hết năng lượng")
        or lower:find("hết vé")
        or lower:find("hết lượt")
        or lower:find("not enough")
        or lower:find("out of")
        or lower:find("no more")
        or lower:find("no ticket")

    if hasDungeonCtx and hasEnergyWord and isOutOf then
        notifyOutOfEnergy(raw)
        return
    end

    if #raw <= 45 and not lower:find("đêm:") and not lower:find("sea beast") and not lower:find("terrorshark") then
        local f = raw:match("^[%s%p]*[Ff]loor%s*[:#%-]?%s*(%d+)")
            or raw:match("^[%s%p]*[Ss]tage%s*[:#%-]?%s*(%d+)")
            or raw:match("^[%s%p]*[Ww]ave%s*[:#%-]?%s*(%d+)")
            or raw:match("^[%s%p]*[Mm]àn%s*[:#%-]?%s*(%d+)")
        if f then
            updateDungeonFloor(tonumber(f))
        end
    end
end

local function watchTextObject(obj)
    if not active or not obj or textConns[obj] then return end
    if not (obj:IsA("TextLabel") or obj:IsA("TextButton")) then return end
    if guiRef and obj:IsDescendantOf(guiRef) then return end
    local okSkip, shouldSkip = pcall(function()
        return obj:FindFirstAncestor("ExperienceChat") ~= nil
            or obj:FindFirstAncestor("BubbleChat") ~= nil
            or obj:FindFirstAncestor("dnt86210_HubGui") ~= nil
    end)
    if okSkip and shouldSkip then return end

    pcall(function() parseDungeonText(obj.Text) end)
    local c1 = obj:GetPropertyChangedSignal("Text"):Connect(function()
        if active then pcall(function() parseDungeonText(obj.Text) end) end
    end)
    local c2 = obj.AncestryChanged:Connect(function(_, p)
        if not p then clearTextObj(obj) end
    end)
    textConns[obj] = { c1, c2 }
end

task.spawn(function()
    local pg = player:WaitForChild("PlayerGui", 15)
    if not pg or not active then return end
    for _, v in ipairs(pg:GetDescendants()) do
        watchTextObject(v)
    end
    trackConn(pg.DescendantAdded:Connect(watchTextObject))
end)

local function scanAttrContainer(container)
    if not container then return end
    local prevEnergy = {}
    local function checkAttrs()
        if not active then return end
        for k, v in pairs(container:GetAttributes()) do
            local lk = string.lower(tostring(k))
            if type(v) == "number" then
                if (lk:find("dungeon") or lk:find("stage") or lk:find("wave")) and lk:find("floor") then
                    if v >= 1 and v <= 100 then updateDungeonFloor(v) end
                elseif (lk:find("dungeon") or lk:find("raid"))
                    and (lk:find("energy") or lk:find("ticket") or lk:find("charge") or lk:find("stamina")) then
                    if prevEnergy[k] ~= nil and prevEnergy[k] > 0 and v <= 0 then
                        notifyOutOfEnergy(tostring(k) .. " = 0")
                    end
                    prevEnergy[k] = v
                end
            end
        end
    end
    checkAttrs()
    trackConn(container.AttributeChanged:Connect(checkAttrs))
end
scanAttrContainer(player)
pcall(function() scanAttrContainer(Workspace) end)
pcall(function() scanAttrContainer(ReplicatedStorage) end)

-- Văng game
local function triggerDisconnect(msg)
    if not active or sentDisconnect then return end
    sentDisconnect = true
    sendWebhook(
        "🔴 Văng game!",
        "⚠️ " .. tostring(msg or "Mất kết nối") .. "\n" .. getStatsText(),
        15158332,
        Mode.Disconnect,
        true
    )
end

trackConn(GuiService.ErrorMessageChanged:Connect(function(msg)
    if msg and msg ~= "" then
        triggerDisconnect(msg)
    end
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
    if not active or not obj then return nil end
    local norm = string.lower(tostring(obj.Name)):gsub("[%s_%-]", "")
    local key = ISLAND_ALIAS[norm]
    if not key then return nil end
    local info = ISLAND_META[key]
    if not activeIslands[key] then
        activeIslands[key] = { lastSeen = os.clock(), obj = obj }
        sendWebhook(
            info.icon .. " Phát hiện " .. info.label .. "!",
            getStatsText() .. getDistanceText(obj),
            info.color,
            Mode.Island
        )
    else
        activeIslands[key].lastSeen = os.clock()
        activeIslands[key].obj = obj
    end
    return key
end

local function watchIslandFolder(folder)
    if not folder or watchedFolders[folder] then return end
    watchedFolders[folder] = true
    for _, v in ipairs(folder:GetChildren()) do
        checkIslandObj(v)
    end
    trackConn(folder.ChildAdded:Connect(checkIslandObj))
    trackConn(folder.AncestryChanged:Connect(function(_, p)
        if not p then watchedFolders[folder] = nil end
    end))
end

local function bindWorldFolders()
    local wo = Workspace:FindFirstChild("_WorldOrigin")
    if wo then
        watchIslandFolder(wo:FindFirstChild("Locations"))
        if not watchedFolders[wo] then
            watchedFolders[wo] = true
            trackConn(wo.ChildAdded:Connect(function(c)
                if c.Name == "Locations" then watchIslandFolder(c) end
            end))
        end
    end
    watchIslandFolder(Workspace:FindFirstChild("Map"))
end
bindWorldFolders()

task.spawn(function()
    while active do
        task.wait(0.35)
        if not active then break end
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
        for key, st in pairs(activeIslands) do
            if (now - st.lastSeen) > 6 then
                activeIslands[key] = nil
            end
        end
    end
end)

-- Tiện ích nhận diện trái ác quỷ
local function isFruitName(name)
    local n = string.lower(tostring(name))
    if n:find("dealer") or n:find("notifier") or n:find("gacha") or n:find("storage") then
        return false
    end
    return n:find("fruit") ~= nil or n:find("trái") ~= nil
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
    return obj:FindFirstChild("EatRemote") ~= nil
        or (isFruitName(obj.Name) and obj:FindFirstChild("Handle") ~= nil)
end

local function snapshotHeldFruits()
    local set = {}
    for _, src in ipairs({ player:FindFirstChild("Backpack"), player.Character }) do
        if src then
            for _, item in ipairs(src:GetChildren()) do
                if isFruitTool(item) then
                    set[item] = true
                end
            end
        end
    end
    return set
end

local function findNewFruitName(beforeSet)
    for _, src in ipairs({ player.Character, player:FindFirstChild("Backpack") }) do
        if src then
            for _, item in ipairs(src:GetChildren()) do
                if isFruitTool(item) and not beforeSet[item] then
                    return item.Name
                end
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
    if not container or watchedContainers[container] then return end
    watchedContainers[container] = true
    local function onAdd(item)
        if not active or not isFruitTool(item) then return end
        if isGrabbingFruit or (os.clock() - lastGrabbedAt) < 3 then
            notifiedHeldFruits[item.Name] = true
            return
        end
        if notifiedHeldFruits[item.Name] then return end
        notifiedHeldFruits[item.Name] = true
        sendWebhook("🍎 Trái trong người: **" .. item.Name .. "**", getStatsText(), 15844367, Mode.FruitHeld)
    end
    for _, item in ipairs(container:GetChildren()) do onAdd(item) end
    trackConn(container.ChildAdded:Connect(onAdd))
    trackConn(container.ChildRemoved:Connect(function(item)
        if isFruitTool(item) then
            local n = item.Name
            task.delay(1.5, function()
                if active and not hasFruit(n) then notifiedHeldFruits[n] = nil end
            end)
        end
    end))
    trackConn(container.AncestryChanged:Connect(function(_, p)
        if not p then watchedContainers[container] = nil end
    end))
end

watchFruits(player:FindFirstChild("Backpack"))
watchFruits(player.Character)
trackConn(player.ChildAdded:Connect(function(c)
    if c:IsA("Backpack") then watchFruits(c) end
end))
trackConn(player.CharacterAdded:Connect(function(c)
    task.wait(0.8)
    if not active then return end
    watchFruits(c)
    watchFruits(player:FindFirstChild("Backpack"))
end))

-- Tự nhặt trái spawn
local function grabSpawnedFruit(obj)
    if isGrabbingFruit or not active or not Settings.autoGrabFruit then return end
    if not isSpawnedFruitObj(obj) then return end
    local handle = getFruitHandle(obj)
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not handle or not hrp or not hum or hum.Health <= 0 then return end

    isGrabbingFruit = true
    grabCooldown[obj] = os.clock()
    local rawName = obj.Name
    local beforeFruits = snapshotHeldFruits()

    local ok = pcall(function()
        if hum.Sit then
            hum.Sit = false
            task.wait(0.15)
        end

        local bv = Instance.new("BodyVelocity")
        bv.Name = "dnt86210_FruitBV"
        bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
        bv.Velocity = Vector3.zero
        bv.Parent = hrp
        grabBodyVel = bv

        table.clear(grabSavedCollide)
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") and p.CanCollide then
                grabSavedCollide[p] = true
                p.CanCollide = false
            end
        end

        local speed = GRAB_SPEEDS[Settings.grabSpeedIdx] or 220
        local targetPos = handle.Position + Vector3.new(0, 1.5, 0)
        local dist = (targetPos - hrp.Position).Magnitude
        local duration = math.clamp(dist / speed, 0.25, 45)

        local tween = TweenService:Create(
            hrp,
            TweenInfo.new(duration, Enum.EasingStyle.Linear),
            { CFrame = CFrame.new(targetPos) }
        )
        activeGrabTween = tween
        tween:Play()

        local finished = false
        local doneConn = tween.Completed:Connect(function()
            finished = true
        end)

        while active and Settings.autoGrabFruit and not finished do
            if obj.Parent ~= Workspace or not handle.Parent then break end
            if not char.Parent or not hrp.Parent or hum.Health <= 0 then break end
            task.wait(0.1)
        end

        pcall(function() doneConn:Disconnect() end)

        if finished and active and Settings.autoGrabFruit and obj.Parent == Workspace and handle.Parent and hrp.Parent then
            hrp.CFrame = CFrame.new(handle.Position)
            if firetouchinterest then
                pcall(function()
                    firetouchinterest(hrp, handle, 0)
                    task.wait(0.08)
                    firetouchinterest(hrp, handle, 1)
                end)
            end
            task.wait(0.7)
        end
    end)

    cleanupGrabState()

    local newFruitName = findNewFruitName(beforeFruits)
    local modeUse = math.max(Mode.FruitSpawn, Mode.FruitHeld)

    if ok and newFruitName then
        lastGrabbedAt = os.clock()
        notifiedHeldFruits[newFruitName] = true
        grabCooldown[obj] = nil
        sendWebhook("✅ Đã nhặt trái spawn: **" .. newFruitName .. "**", getStatsText(), 5763719, modeUse)
    elseif obj.Parent ~= Workspace and Settings.autoGrabFruit and active then
        task.wait(0.3)
        local lateName = findNewFruitName(beforeFruits)
        if lateName then
            lastGrabbedAt = os.clock()
            notifiedHeldFruits[lateName] = true
            sendWebhook("✅ Đã nhặt trái spawn: **" .. lateName .. "**", getStatsText(), 5763719, modeUse)
        else
            sendWebhook("⚠️ Không kịp nhặt trái: **" .. rawName .. "**", "Trái đã biến mất hoặc người khác nhặt trước.\n" .. getStatsText(), 15105570, Mode.FruitSpawn)
        end
        grabCooldown[obj] = nil
    end

    isGrabbingFruit = false
end

local function findNearestSpawnedFruit()
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end
    local now = os.clock()
    local nearestObj, nearestDist = nil, math.huge

    for _, obj in ipairs(Workspace:GetChildren()) do
        if isSpawnedFruitObj(obj) then
            local lastTry = grabCooldown[obj] or 0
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
    if not active or not obj then return end
    if not (obj:IsA("Tool") or obj:IsA("Model")) then return end
    task.delay(0.4, function()
        if not active or not obj or obj.Parent ~= Workspace then return end
        if isSpawnedFruitObj(obj) then
            local now = os.clock()
            if (now - (spawnedFruitCooldown[obj.Name] or 0)) >= 15 then
                spawnedFruitCooldown[obj.Name] = now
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
    while active do
        task.wait(1.0)
        if not active then break end
        for obj in pairs(grabCooldown) do
            if not obj or obj.Parent ~= Workspace then
                grabCooldown[obj] = nil
            end
        end
        if Settings.autoGrabFruit and not isGrabbingFruit then
            local target = findNearestSpawnedFruit()
            if target then
                grabSpawnedFruit(target)
            end
        end
    end
end)

-- Sea Beast & Terrorshark (nhận diện chuẩn xác TS kể cả khi đi cùng SB)
local function classifyEnemy(folderName, m)
    if not m or not m:IsA("Model") then return nil end
    local n = string.lower(tostring(m.Name)):gsub("[%s_%-]", "")
    if n:find("terrorshark") or n:find("terror") then
        return "TS"
    end
    if folderName == "SeaBeasts" or n:find("seabeast") then
        return "SB"
    end
    return nil
end

local function regEnt(m, kind)
    if not active or not m or not kind or activeEntities[m] then return end
    activeEntities[m] = { kind = kind, seenAt = os.clock(), removedAt = nil, counted = false }
    local list = {}
    local hum = m:FindFirstChildOfClass("Humanoid")
    if hum then
        table.insert(list, hum.Died:Connect(function()
            if activeEntities[m] then
                activeEntities[m].removedAt = os.clock()
            end
        end))
    end
    table.insert(list, m.AncestryChanged:Connect(function(_, p)
        if not p and activeEntities[m] then
            activeEntities[m].removedAt = os.clock()
        end
    end))
    entityConns[m] = list
end

local function watchEnemyFolder(folder, folderName)
    if not folder or watchedFolders[folder] then return end
    watchedFolders[folder] = true
    for _, m in ipairs(folder:GetChildren()) do
        regEnt(m, classifyEnemy(folderName, m))
    end
    trackConn(folder.ChildAdded:Connect(function(m)
        regEnt(m, classifyEnemy(folderName, m))
    end))
    trackConn(folder.AncestryChanged:Connect(function(_, p)
        if not p then watchedFolders[folder] = nil end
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
    while active do
        task.wait(0.8)
        if not active then break end
        local now = os.clock()

        for m, info in pairs(activeEntities) do
            if info.removedAt == nil then
                if m.Parent ~= nil then
                    info.seenAt = now
                else
                    info.removedAt = now
                end
            elseif (now - info.removedAt) > 45 then
                clearEntity(m)
            end
        end

        if dataInitialized then
            local curBeli = getDataValue("Beli")
            local curFrag = getDataValue("Fragments")
            local dBeli = curBeli - lastBeli
            local dFrag = curFrag - lastFrag

            if dBeli >= 15000 or dFrag >= 15 then
                local b0, f0 = lastBeli, lastFrag
                task.wait(1.0)
                if not active then break end
                curBeli = getDataValue("Beli")
                curFrag = getDataValue("Fragments")
                dBeli = curBeli - b0
                dFrag = curFrag - f0
                now = os.clock()

                if (now - lastKillReport) >= 2.5 then
                    local chosenInfo, bestScore = nil, -1

                    for _, info in pairs(activeEntities) do
                        if not info.counted and info.removedAt and (now - info.removedAt) <= 18 then
                            local score = info.removedAt
                            if info.kind == "TS" then
                                score = score + 2.0
                            end
                            if score > bestScore then
                                bestScore = score
                                chosenInfo = info
                            end
                        end
                    end

                    if not chosenInfo and dBeli >= 15000 then
                        for _, info in pairs(activeEntities) do
                            if not info.counted and (now - info.seenAt) <= 12 then
                                local score = info.seenAt
                                if info.kind == "TS" then
                                    score = score + 3.0
                                end
                                if score > bestScore then
                                    bestScore = score
                                    chosenInfo = info
                                end
                            end
                        end
                    end

                    if chosenInfo then
                        chosenInfo.counted = true
                        lastKillReport = now
                        if chosenInfo.kind == "TS" then
                            tsCount = tsCount + 1
                            updateStatus()
                            sendWebhook(
                                string.format("🦈 Hạ Terrorshark (#%d)", tsCount),
                                string.format("➕ **+$%s** | **+f%s**\n%s", formatNum(dBeli), formatNum(dFrag), getStatsText()),
                                15105570,
                                Mode.Kill
                            )
                        else
                            sbCount = sbCount + 1
                            updateStatus()
                            sendWebhook(
                                string.format("🌊 Hạ Sea Beast (#%d)", sbCount),
                                string.format("➕ **+$%s** | **+f%s**\n%s", formatNum(dBeli), formatNum(dFrag), getStatsText()),
                                3066993,
                                Mode.Kill
                            )
                        end
                    end
                end
            end

            lastBeli, lastFrag = curBeli, curFrag

            local bm = math.floor(curBeli / BELI_STEP)
            if bm > lastBM then
                lastBM = bm
                sendWebhook(string.format("💰 Mốc %d Triệu Beli!", bm * 2), getStatsText(), 16766720, Mode.Milestone)
            end

            local fm = math.floor(curFrag / FRAG_STEP)
            if fm > lastFM then
                lastFM = fm
                sendWebhook(string.format("🟣 Mốc %d Nghìn Fragments!", fm * 4), getStatsText(), 10181046, Mode.Milestone)
            end
        end
    end
end)

-- ===== MODULE: ANTI-RUBBERBAND (CHẶT HƠN - LỘ RÕ MỚI RESET) + MẤT THUYỀN 1P =====
local ANTI_RUBBER = {
    windowSec = 10.0,         -- Cửa sổ theo dõi dài để lọc rung lắc giao tranh
    sampleInterval = 0.35,    -- Chu kỳ lấy mẫu
    minTotalPath = 360,       -- Quãng đường quăng giật tối thiểu (studs)
    maxEfficiency = 0.12,     -- Tiến thực tế rất ít so với tổng quãng đường
    minReversals = 8,         -- Đảo ngược hướng liên tục mới coi là lỗi
    requiredStrikes = 3,      -- Dính đủ 3 nhịp liên tiếp mới reset
    minStepDist = 14,         -- Bỏ qua lắc thuyền / spam skill
    dotThreshold = -0.55,     -- Chỉ tính pha quay đầu gần 180 độ
    enemySafeRadius = 260,    -- Có SB / TS gần người thì tạm hoãn reset
    cooldownSec = 60,         -- Chờ sau mỗi lần reset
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

local function doSafeReset(kind, detail)
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return end

    resetCount = resetCount + 1
    lastSelfResetAt = os.clock()
    lastSelfResetKind = kind or "ANTI_KICK"
    lastSelfResetDetail = detail or ""
    rubberStrikes = 0
    table.clear(posHistory)

    pcall(function()
        hum.Health = 0
    end)
end

local function bindDeathWatcher(char)
    if not active or not char then return end
    local hum = char:WaitForChild("Humanoid", 10)
    if not hum then return end

    trackConn(hum.Died:Connect(function()
        if not active then return end
        local now = os.clock()
        if (now - lastDeathNotifiedAt) < 3 then return end
        lastDeathNotifiedAt = now

        local isSelfReset = (now - lastSelfResetAt) <= 8
        local boatAlive = hasAliveBoat()
        local reasonText, titleText, colorCode

        if isSelfReset and lastSelfResetKind == "ANTI_KICK" then
            titleText = string.format("🔄 Reset nhân vật (#%d)", resetCount)
            reasonText = "Reset để anti kick"
            if lastSelfResetDetail ~= "" then
                reasonText = reasonText .. " (" .. lastSelfResetDetail .. ")"
            end
            colorCode = 15844367
        elseif isSelfReset and lastSelfResetKind == "LOST_BOAT_TIMEOUT" then
            titleText = string.format("🔄 Reset nhân vật (#%d)", resetCount)
            reasonText = "Reset do mất thuyền (quá 1p chưa reset - script lỗi)"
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

        lastSelfResetAt = 0
        lastSelfResetKind = ""
        lastSelfResetDetail = ""
        boatLostAt = nil

        sendWebhook(
            titleText,
            string.format("📌 **Lý do:** %s\n%s", reasonText, getStatsText()),
            colorCode,
            Mode.Reset
        )
    end))
end

if player.Character then
    task.spawn(bindDeathWatcher, player.Character)
end
trackConn(player.CharacterAdded:Connect(function(char)
    task.spawn(bindDeathWatcher, char)
end))

-- Vòng lặp theo dõi thuyền của tôi (mất thuyền quá 60s -> tự reset nếu bật trong Setting)
task.spawn(function()
    while active do
        task.wait(1.0)
        if not active then break end
        local now = os.clock()
        local found = findMyBoat()
        if found then
            local bh = found:FindFirstChildOfClass("Humanoid")
            if not bh or bh.Health > 0 then
                myBoat = found
                hadBoat = true
                boatLostAt = nil
            else
                if hadBoat and not boatLostAt then
                    boatLostAt = now
                end
            end
        else
            if hadBoat and not boatLostAt then
                boatLostAt = now
            end
        end

        if Settings.lostBoatAutoReset
            and boatLostAt
            and (now - boatLostAt) >= 60
            and (now - lastBoatAutoReset) >= 45
            and not isGrabbingFruit then
            lastBoatAutoReset = now
            boatLostAt = nil
            hadBoat = false
            myBoat = nil
            doSafeReset("LOST_BOAT_TIMEOUT", "Mất thuyền hơn 60 giây chưa reset")
        end
    end
end)

-- Vòng lặp chống giật Anti-Rubberband (chặt hơn)
task.spawn(function()
    while active do
        task.wait(ANTI_RUBBER.sampleInterval)
        if not active or not Settings.antiRubberReset then
            rubberStrikes = 0
            table.clear(posHistory)
            continue
        end

        local now = os.clock()
        if (now - lastRubberReset) < ANTI_RUBBER.cooldownSec or isGrabbingFruit then
            rubberStrikes = 0
            table.clear(posHistory)
            continue
        end

        local char = player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hrp or not hum or hum.Health <= 0 then
            rubberStrikes = 0
            table.clear(posHistory)
            continue
        end

        if hasNearbySeaEnemy(hrp) then
            rubberStrikes = 0
            continue
        end

        table.insert(posHistory, { t = now, p = hrp.Position })
        while #posHistory > 0 and (now - posHistory[1].t) > ANTI_RUBBER.windowSec do
            table.remove(posHistory, 1)
        end

        if #posHistory >= 16 then
            local totalPath = 0
            local reversals = 0
            local prevDir = nil

            for i = 2, #posHistory do
                local delta = posHistory[i].p - posHistory[i - 1].p
                local dist = delta.Magnitude
                if dist >= ANTI_RUBBER.minStepDist then
                    totalPath = totalPath + dist
                    local dir = delta.Unit
                    if prevDir and prevDir:Dot(dir) < ANTI_RUBBER.dotThreshold then
                        reversals = reversals + 1
                    end
                    prevDir = dir
                end
            end

            local netDist = (posHistory[#posHistory].p - posHistory[1].p).Magnitude
            local efficiency = totalPath > 0 and (netDist / totalPath) or 1

            local isFlapping = totalPath >= ANTI_RUBBER.minTotalPath
                and efficiency <= ANTI_RUBBER.maxEfficiency
                and reversals >= ANTI_RUBBER.minReversals

            if isFlapping then
                rubberStrikes = rubberStrikes + 1
            else
                rubberStrikes = math.max(0, rubberStrikes - 1)
            end

            if rubberStrikes >= ANTI_RUBBER.requiredStrikes then
                rubberStrikes = 0
                lastRubberReset = now
                local detail = string.format(
                    "lộ lỗi giật %.0f studs, tiến %.0f studs, đảo %d lần/%.0fs",
                    totalPath, netDist, reversals, ANTI_RUBBER.windowSec
                )
                doSafeReset("ANTI_KICK", detail)
            end
        end
    end
end)

-- ===== MODULE: ESP THUYỀN CỦA TÔI / ĐẢO SỰ KIỆN BIỂN / TRÁI ÁC QUỶ =====
local function getESPFolder()
    if espFolder and espFolder.Parent then return espFolder end
    local f = Instance.new("Folder")
    f.Name = "dnt86210_ESP"
    pcall(function()
        f.Parent = (gethui and gethui()) or CoreGui
    end)
    if not f.Parent then
        f.Parent = player:FindFirstChild("PlayerGui")
    end
    espFolder = f
    return f
end

local function updateESPItem(target, labelText, color)
    if not target or not target.Parent then return end
    local adornee = target
    if target:IsA("Model") then
        adornee = target.PrimaryPart or target:FindFirstChild("VehicleSeat") or target:FindFirstChild("Handle") or target:FindFirstChildWhichIsA("BasePart", true)
    end
    if not adornee or not adornee:IsA("BasePart") then return end

    local bb = espObjects[target]
    if not bb or not bb.Parent then
        bb = Instance.new("BillboardGui")
        bb.AlwaysOnTop = true
        bb.Size = UDim2.new(0, 180, 0, 32)
        bb.StudsOffset = Vector3.new(0, 4, 0)
        bb.Adornee = adornee
        bb.Parent = getESPFolder()

        local txt = Instance.new("TextLabel", bb)
        txt.Name = "Lbl"
        txt.Size = UDim2.new(1, 0, 1, 0)
        txt.BackgroundTransparency = 1
        txt.Font = Enum.Font.GothamBold
        txt.TextSize = 12
        txt.TextStrokeTransparency = 0.25
        txt.TextColor3 = color
        txt.Text = labelText
        espObjects[target] = bb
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
    while active do
        task.wait(0.6)
        if not active then break end
        local char = player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local keepSet = {}

        if hrp then
            -- 1. ESP Thuyền của tôi
            if Settings.espBoat and myBoat and myBoat.Parent then
                local pos = getObjectPos(myBoat)
                if pos then
                    local dist = studsToMeters((pos - hrp.Position).Magnitude)
                    updateESPItem(myBoat, string.format("⛵ Thuyền của tôi [%dm]", dist), Color3.fromRGB(90, 200, 255))
                    keepSet[myBoat] = true
                end
            end

            -- 2. ESP Đảo sự kiện biển
            if Settings.espIsland then
                for key, st in pairs(activeIslands) do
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

            -- 3. ESP Trái ác quỷ spawn trên map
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

        for target, bb in pairs(espObjects) do
            if not keepSet[target] or not target.Parent then
                pcall(function() bb:Destroy() end)
                espObjects[target] = nil
            end
        end
    end
end)
