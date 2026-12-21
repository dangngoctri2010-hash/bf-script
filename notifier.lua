-- dnt86210 Hub - RGB Border + Compact Logo + Auto-Enable All Notifiers
if getgenv().BF_Notifier_Cleanup then
    pcall(getgenv().BF_Notifier_Cleanup)
    getgenv().BF_Notifier_Cleanup = nil
end

local HUB_NAME = "dnt86210"
local LOGO_IMAGE_ID = "rbxassetid://88063678791667"
local LOGO_URL = "https://raw.githubusercontent.com/dangngoctri2010-hash/bf-script/refs/heads/main/dnt86210_logo.jpeg"
local LOGO_FILE = "dnt86210_logo.jpeg"
local CONFIG_FILE = "dnt86210_notifier_cfg.json"

local WEBHOOK_URL = "https://discord.com/api/webhooks/1584344686540234905/B13HtJNUj-2TpLHudY0DZ_M2GCDrJoQ_euViUB9I3Qrt6ed4y4va3rzsDfjMan3TwiNt"
local USER_ID = "1319559771761672304" -- @tridn0806
local BELI_STEP = 2000000
local FRAG_STEP = 4000

local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer or Players.PlayerAdded:Wait()

local req = (syn and syn.request) or http_request or request or (http and http.request)

-- Mặc định TỰ BẬT toàn bộ
local Config = {
    NotifyStart = true,
    NotifyDisconnect = true,
    NotifyDungeon = true,
    NotifyIsland = true,
    NotifyFruitHeld = true,
    NotifyFruitSpawn = true,
    NotifyKill = true,
    NotifyMilestone = true,
    PingDungeonEnergy = true,
    PingDisconnect = true,
    PingIsland = true,
    PingFruitHeld = true,
    PingFruitSpawn = true,
}

pcall(function()
    if isfile and readfile and isfile(CONFIG_FILE) then
        local decoded = HttpService:JSONDecode(readfile(CONFIG_FILE))
        if type(decoded) == "table" then
            for k, v in pairs(decoded) do
                if type(Config[k]) == "boolean" and type(v) == "boolean" then
                    Config[k] = v
                end
            end
        end
    end
end)
Config.NotifyStart = true

local function saveConfig()
    if not writefile then return end
    pcall(function()
        writefile(CONFIG_FILE, HttpService:JSONEncode(Config))
    end)
end

-- Auto chạy lại khi Rejoin / Hop Server
pcall(function()
    local qot = (syn and syn.queue_on_teleport) or queue_on_teleport or (fluxus and fluxus.queue_on_teleport)
    if qot and not getgenv().BF_Notifier_QOT then
        getgenv().BF_Notifier_QOT = true
        qot([[
            if not game:IsLoaded() then game.Loaded:Wait() end
            task.wait(4)
            pcall(function()
                loadstring(game:HttpGet("https://raw.githubusercontent.com/dangngoctri2010-hash/bf-script/main/notifier.lua?v=" .. tostring(os.time())))()
            end)
        ]])
    end
end)

local active = true
local connections = {}
local guiRef = nil
local statusLblRef = nil
local sbCount, tsCount = 0, 0
local dungeonCount, currentFloor = 0, 0
local inDungeonSession = false
local notifiedHeldFruits, spawnedFruitCooldown, islandCooldown = {}, {}, {}
local activeEntities = {}
local lastKillReport = 0
local lastEnergyAlert = 0
local sentDisconnect = false

local function trackConn(conn)
    if conn then table.insert(connections, conn) end
    return conn
end

local function updateStatusBar()
    if statusLblRef and statusLblRef.Parent then
        local fTxt = currentFloor > 0 and ("Màn " .. currentFloor) or "Chờ"
        statusLblRef.Text = string.format("● Online • DG:%d(%s) • SB:%d • TS:%d", dungeonCount, fTxt, sbCount, tsCount)
    end
end

local function stopScript()
    if not active then return end
    active = false
    for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
    table.clear(connections)
    if guiRef then pcall(function() guiRef:Destroy() end); guiRef = nil end
    getgenv().BF_Notifier_Cleanup = nil
end
getgenv().BF_Notifier_Cleanup = stopScript

local function getDataValue(name)
    local d = player:FindFirstChild("Data")
    local v = d and d:FindFirstChild(name)
    return (v and tonumber(v.Value)) or 0
end

local function formatNum(n)
    local s = tostring(math.floor(math.abs(n)))
    local f = s:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
    return n < 0 and ("-" .. f) or f
end

local function sendWebhook(title, desc, color, ping)
    if not active or not req then return end
    local payload = {
        embeds = {{
            title = title,
            description = desc,
            color = color,
            timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ")
        }}
    }
    if ping and USER_ID ~= "" then
        payload.content = "<@" .. USER_ID .. ">"
    end
    local ok, err = pcall(function()
        req({
            Url = WEBHOOK_URL,
            Method = "POST",
            Headers = {["Content-Type"] = "application/json"},
            Body = HttpService:JSONEncode(payload)
        })
    end)
    if not ok then warn("[dnt86210] Webhook lỗi:", err) end
end

local function getStatsText()
    local floorText = currentFloor > 0 and tostring(currentFloor) or "-"
    return string.format(
        "👤 Nhân vật: **%s**\n💰 Beli: **$%s**\n🟣 Fragments: **f%s**\n🏰 Dungeon: **%d** (Màn **%s**)\n🌊 SB: **%d** | 🦈 TS: **%d**",
        player.Name, formatNum(getDataValue("Beli")), formatNum(getDataValue("Fragments")), dungeonCount, floorText, sbCount, tsCount
    )
end

-- Gửi thông báo chạy script NGAY LẬP TỨC khi bật lên
task.spawn(function()
    sendWebhook(
        "🟢 Script đã chạy! (" .. HUB_NAME .. ")",
        "Đã tự động bật toàn bộ thông báo.\n" .. getStatsText(),
        5763719,
        false
    )
end)

local function applyLogo(btn)
    local customAsset = getcustomasset or getsynasset
    if customAsset and writefile and req then
        local ok, res = pcall(function()
            return req({ Url = LOGO_URL, Method = "GET" })
        end)
        local body = ok and res and (res.Body or res.body)
        if body and #body > 0 then
            local wrote = pcall(function() writefile(LOGO_FILE, body) end)
            if wrote then
                local got, asset = pcall(customAsset, LOGO_FILE)
                if got and asset and asset ~= "" then
                    btn.Image = asset
                    btn.ScaleType = Enum.ScaleType.Crop
                    return true
                end
            end
        end
    end
    if LOGO_IMAGE_ID ~= "" then
        btn.Image = LOGO_IMAGE_ID
        btn.ScaleType = Enum.ScaleType.Crop
        return true
    end
    return false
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

-- UI: Logo nhỏ 46x46 + Viền 7 màu xoay liên tục (không khung stock)
local uiOk, uiErr = pcall(function()
    local parent = (gethui and gethui()) or CoreGui
    local old = parent:FindFirstChild("dnt86210_HubGui")
    if old then old:Destroy() end

    local gui = Instance.new("ScreenGui")
    gui.Name = "dnt86210_HubGui"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 999
    if not pcall(function() gui.Parent = parent end) or not gui.Parent then
        gui.Parent = player:WaitForChild("PlayerGui")
    end
    guiRef = gui

    local logoBtn = Instance.new("ImageButton")
    logoBtn.Size = UDim2.new(0, 46, 0, 46)
    logoBtn.Position = UDim2.new(0.03, 0, 0.25, 0)
    logoBtn.BackgroundColor3 = Color3.fromRGB(18, 19, 28)
    logoBtn.BorderSizePixel = 0
    logoBtn.Active = true
    logoBtn.Draggable = true
    logoBtn.Parent = gui
    Instance.new("UICorner", logoBtn).CornerRadius = UDim.new(1, 0)

    local logoStroke = Instance.new("UIStroke", logoBtn)
    logoStroke.Thickness = 2.4
    logoStroke.Color = Color3.new(1, 1, 1)
    local logoGrad = Instance.new("UIGradient", logoStroke)
    logoGrad.Color = makeRainbowSeq()

    local hasLogo = false
    pcall(function() hasLogo = applyLogo(logoBtn) end)
    if not hasLogo then
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, 0, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = "dnt\n86210"
        lbl.TextColor3 = Color3.fromRGB(245, 245, 255)
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 10
        lbl.Parent = logoBtn
    end

    local menu = Instance.new("Frame")
    menu.Size = UDim2.new(0, 282, 0, 405)
    menu.Position = UDim2.new(0.03, 56, 0.16, 0)
    menu.BackgroundColor3 = Color3.fromRGB(15, 16, 24)
    menu.BackgroundTransparency = 0.04
    menu.BorderSizePixel = 0
    menu.Visible = false
    menu.Active = true
    menu.Draggable = true
    menu.ClipsDescendants = true
    menu.Parent = gui
    Instance.new("UICorner", menu).CornerRadius = UDim.new(0, 14)

    local menuStroke = Instance.new("UIStroke", menu)
    menuStroke.Thickness = 2
    menuStroke.Color = Color3.new(1, 1, 1)
    local menuGrad = Instance.new("UIGradient", menuStroke)
    menuGrad.Color = makeRainbowSeq()

    -- Quay viền 7 màu liên tục
    local rot = 0
    trackConn(RunService.RenderStepped:Connect(function(dt)
        if not active then return end
        rot = (rot + dt * 110) % 360
        logoGrad.Rotation = rot
        menuGrad.Rotation = rot
    end))

    local header = Instance.new("Frame", menu)
    header.Size = UDim2.new(1, 0, 0, 52)
    header.BackgroundColor3 = Color3.fromRGB(22, 24, 35)
    header.BorderSizePixel = 0
    Instance.new("UICorner", header).CornerRadius = UDim.new(0, 14)

    local headerFix = Instance.new("Frame", header)
    headerFix.Size = UDim2.new(1, 0, 0, 14)
    headerFix.Position = UDim2.new(0, 0, 1, -14)
    headerFix.BackgroundColor3 = Color3.fromRGB(22, 24, 35)
    headerFix.BorderSizePixel = 0

    local title = Instance.new("TextLabel", header)
    title.Size = UDim2.new(1, -48, 0, 22)
    title.Position = UDim2.new(0, 12, 0, 6)
    title.BackgroundTransparency = 1
    title.Text = HUB_NAME .. " HUB"
    title.TextColor3 = Color3.new(1, 1, 1)
    title.Font = Enum.Font.GothamBlack
    title.TextSize = 14
    title.TextXAlignment = Enum.TextXAlignment.Left

    local closeTop = Instance.new("TextButton", header)
    closeTop.Size = UDim2.new(0, 24, 0, 24)
    closeTop.Position = UDim2.new(1, -34, 0, 9)
    closeTop.BackgroundColor3 = Color3.fromRGB(36, 39, 54)
    closeTop.Text = "×"
    closeTop.TextColor3 = Color3.new(1, 1, 1)
    closeTop.Font = Enum.Font.GothamBold
    closeTop.TextSize = 15
    Instance.new("UICorner", closeTop).CornerRadius = UDim.new(1, 0)

    local statusLbl = Instance.new("TextLabel", header)
    statusLbl.Size = UDim2.new(1, -20, 0, 16)
    statusLbl.Position = UDim2.new(0, 12, 0, 30)
    statusLbl.BackgroundTransparency = 1
    statusLbl.TextColor3 = Color3.fromRGB(115, 235, 160)
    statusLbl.Font = Enum.Font.GothamMedium
    statusLbl.TextSize = 10
    statusLbl.TextXAlignment = Enum.TextXAlignment.Left
    statusLblRef = statusLbl
    updateStatusBar()

    local scroll = Instance.new("ScrollingFrame", menu)
    scroll.Size = UDim2.new(1, -14, 1, -110)
    scroll.Position = UDim2.new(0, 7, 0, 58)
    scroll.BackgroundTransparency = 1
    scroll.ScrollBarThickness = 3
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    Instance.new("UIListLayout", scroll).Padding = UDim.new(0, 5)

    local function addSection(txt)
        local lbl = Instance.new("TextLabel", scroll)
        lbl.Size = UDim2.new(1, -6, 0, 18)
        lbl.BackgroundTransparency = 1
        lbl.Text = "  " .. txt
        lbl.TextColor3 = Color3.fromRGB(150, 165, 205)
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 10
        lbl.TextXAlignment = Enum.TextXAlignment.Left
    end

    local function addSwitch(labelText, key)
        local row = Instance.new("TextButton", scroll)
        row.Size = UDim2.new(1, -6, 0, 31)
        row.BackgroundColor3 = Color3.fromRGB(25, 27, 39)
        row.AutoButtonColor = false
        row.Text = ""
        Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

        local lbl = Instance.new("TextLabel", row)
        lbl.Size = UDim2.new(1, -56, 1, 0)
        lbl.Position = UDim2.new(0, 10, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = labelText
        lbl.TextColor3 = Color3.fromRGB(235, 238, 250)
        lbl.Font = Enum.Font.GothamMedium
        lbl.TextSize = 11
        lbl.TextXAlignment = Enum.TextXAlignment.Left

        local track = Instance.new("Frame", row)
        track.Size = UDim2.new(0, 38, 0, 19)
        track.Position = UDim2.new(1, -46, 0.5, -9.5)
        track.BackgroundColor3 = Config[key] and Color3.fromRGB(45, 190, 115) or Color3.fromRGB(58, 60, 78)
        track.BorderSizePixel = 0
        Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

        local knob = Instance.new("Frame", track)
        knob.Size = UDim2.new(0, 15, 0, 15)
        knob.Position = Config[key] and UDim2.new(1, -17, 0.5, -7.5) or UDim2.new(0, 2, 0.5, -7.5)
        knob.BackgroundColor3 = Color3.new(1, 1, 1)
        knob.BorderSizePixel = 0
        Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

        row.MouseButton1Click:Connect(function()
            Config[key] = not Config[key]
            local on = Config[key]
            TweenService:Create(track, TweenInfo.new(0.14), {
                BackgroundColor3 = on and Color3.fromRGB(45, 190, 115) or Color3.fromRGB(58, 60, 78)
            }):Play()
            TweenService:Create(knob, TweenInfo.new(0.14), {
                Position = on and UDim2.new(1, -17, 0.5, -7.5) or UDim2.new(0, 2, 0.5, -7.5)
            }):Play()
            saveConfig()
        end)
    end

    addSection("THÔNG BÁO (TỰ BẬT)")
    addSwitch("Báo màn Dungeon (không tag)", "NotifyDungeon")
    addSwitch("Báo đảo sự kiện spawn", "NotifyIsland")
    addSwitch("Báo trái dư / random", "NotifyFruitHeld")
    addSwitch("Báo trái spawn map", "NotifyFruitSpawn")
    addSwitch("Báo hạ SB / TS (tính tiền)", "NotifyKill")
    addSwitch("Báo mốc 2M Beli / 4k Frag", "NotifyMilestone")
    addSwitch("Báo văng game / kick", "NotifyDisconnect")

    addSection("TAG (@tridn0806)")
    addSwitch("Tag khi hết năng lượng Dungeon", "PingDungeonEnergy")
    addSwitch("Tag khi văng game", "PingDisconnect")
    addSwitch("Tag khi ra đảo sự kiện", "PingIsland")
    addSwitch("Tag khi có trái dư / random", "PingFruitHeld")
    addSwitch("Tag khi có trái spawn map", "PingFruitSpawn")

    local checkBtn = Instance.new("TextButton", menu)
    checkBtn.Size = UDim2.new(0.58, -10, 0, 34)
    checkBtn.Position = UDim2.new(0, 7, 1, -41)
    checkBtn.BackgroundColor3 = Color3.fromRGB(50, 115, 235)
    checkBtn.Text = "📊 CHECK NOW"
    checkBtn.TextColor3 = Color3.new(1, 1, 1)
    checkBtn.Font = Enum.Font.GothamBold
    checkBtn.TextSize = 11
    Instance.new("UICorner", checkBtn).CornerRadius = UDim.new(0, 9)

    local stopBtn = Instance.new("TextButton", menu)
    stopBtn.Size = UDim2.new(0.42, -8, 0, 34)
    stopBtn.Position = UDim2.new(0.58, 0, 1, -41)
    stopBtn.BackgroundColor3 = Color3.fromRGB(200, 52, 58)
    stopBtn.Text = "✖ TẮT"
    stopBtn.TextColor3 = Color3.new(1, 1, 1)
    stopBtn.Font = Enum.Font.GothamBold
    stopBtn.TextSize = 11
    Instance.new("UICorner", stopBtn).CornerRadius = UDim.new(0, 9)

    logoBtn.MouseButton1Click:Connect(function() menu.Visible = not menu.Visible end)
    closeTop.MouseButton1Click:Connect(function() menu.Visible = false end)

    checkBtn.MouseButton1Click:Connect(function()
        sendWebhook("📊 Check thông số (" .. HUB_NAME .. ")", getStatsText(), 65535, false)
        checkBtn.Text = "✓ ĐÃ GỬI"
        task.delay(1.5, function()
            if active and checkBtn and checkBtn.Parent then checkBtn.Text = "📊 CHECK NOW" end
        end)
    end)
    stopBtn.MouseButton1Click:Connect(stopScript)
end)
if not uiOk then warn("[dnt86210] UI lỗi:", uiErr) end

-- Dungeon tracker: báo màn liên tục (KHÔNG tag), hết năng lượng báo (CÓ tag)
local function notifyOutOfEnergy(reason)
    if not active then return end
    local now = os.clock()
    if (now - lastEnergyAlert) < 60 then return end
    lastEnergyAlert = now
    inDungeonSession = false
    updateStatusBar()
    sendWebhook(
        "⚡ Hết năng lượng Dungeon!",
        "⚠️ " .. tostring(reason or "Không đủ năng lượng để vào / tiếp tục Dungeon") .. "\n" .. getStatsText(),
        15105570,
        Config.PingDungeonEnergy
    )
end

local function updateDungeonFloor(floorNum)
    floorNum = tonumber(floorNum) or 0
    if floorNum <= 0 then return end
    if floorNum == 1 and (not inDungeonSession or currentFloor > 1) then
        dungeonCount += 1
        inDungeonSession = true
    elseif not inDungeonSession then
        dungeonCount += 1
        inDungeonSession = true
    end
    if floorNum ~= currentFloor then
        currentFloor = floorNum
        updateStatusBar()
        if Config.NotifyDungeon then
            sendWebhook(string.format("🏰 Dungeon #%d • Màn %d", dungeonCount, currentFloor), getStatsText(), 3447003, false)
        end
    end
end

local function parseDungeonText(raw)
    if type(raw) ~= "string" or raw == "" then return end
    local lower = string.lower(raw)
    if lower:find("energy") or lower:find("năng lượng") or lower:find("stamina") or lower:find("no dungeon") or lower:find("out of") then
        if lower:find("0") or lower:find("hết") or lower:find("not enough") or lower:find("empty") or lower:find("no ") or lower:find("limit") then
            notifyOutOfEnergy(raw)
            return
        end
    end
    local f = raw:match("[Ff]loor%s*[:#%-]?%s*(%d+)") or raw:match("[Mm]àn%s*[:#%-]?%s*(%d+)") or raw:match("[Ss]tage%s*[:#%-]?%s*(%d+)") or raw:match("[Ww]ave%s*[:#%-]?%s*(%d+)")
    if f then updateDungeonFloor(tonumber(f)) end
end

local function watchTextObject(obj)
    if not obj or not (obj:IsA("TextLabel") or obj:IsA("TextButton")) then return end
    pcall(function() parseDungeonText(obj.Text) end)
    trackConn(obj:GetPropertyChangedSignal("Text"):Connect(function()
        if active then parseDungeonText(obj.Text) end
    end))
end

task.spawn(function()
    local pg = player:WaitForChild("PlayerGui", 15)
    if not pg or not active then return end
    for _, v in ipairs(pg:GetDescendants()) do watchTextObject(v) end
    trackConn(pg.DescendantAdded:Connect(watchTextObject))
end)

local function scanAttrContainer(container)
    if not container then return end
    local function checkAttrs()
        if not active then return end
        for k, v in pairs(container:GetAttributes()) do
            local lk = string.lower(tostring(k))
            if lk:find("floor") or lk:find("dungeon") or lk:find("stage") or lk:find("wave") then
                if type(v) == "number" and v > 0 then updateDungeonFloor(v) end
            elseif lk:find("energy") or lk:find("stamina") or lk:find("ticket") then
                if type(v) == "number" and v <= 0 then notifyOutOfEnergy(tostring(k) .. " = 0") end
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
trackConn(GuiService.ErrorMessageChanged:Connect(function(msg)
    if not active or sentDisconnect or not Config.NotifyDisconnect or msg == "" then return end
    sentDisconnect = true
    sendWebhook("🔴 Văng game!", "⚠️ " .. tostring(msg) .. "\n" .. getStatsText(), 15158332, Config.PingDisconnect)
end))

-- Đảo sự kiện
local ISLANDS = {
    ["mirage island"] = { "🏝️", "Mirage Island", 3447003 },
    ["kitsune island"] = { "🦊", "Kitsune Island", 10181046 },
    ["frozen dimension"] = { "❄️", "Frozen Dimension", 5793266 },
    ["prehistoric island"] = { "🌋", "Prehistoric Island", 15105570 },
}
local function checkIsland(obj)
    if not active or not Config.NotifyIsland or not obj then return end
    local info = ISLANDS[string.lower(obj.Name)]
    if not info then return end
    local now = os.clock()
    if (now - (islandCooldown[obj.Name] or 0)) < 120 then return end
    islandCooldown[obj.Name] = now
    sendWebhook(info[1] .. " Phát hiện " .. info[2] .. "!", getStatsText(), info[3], Config.PingIsland)
end
local wo = Workspace:FindFirstChild("_WorldOrigin")
local locs = wo and wo:FindFirstChild("Locations")
if locs then
    for _, v in ipairs(locs:GetChildren()) do checkIsland(v) end
    trackConn(locs.ChildAdded:Connect(checkIsland))
end

-- Trái dư / random (mỗi trái chỉ báo 1 lần)
local function isFruit(name)
    local n = string.lower(tostring(name))
    return n:find("fruit") ~= nil or n:find("trái") ~= nil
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
local function watchFruits(container)
    if not container then return end
    local function onAdd(item)
        if not active or not Config.NotifyFruitHeld or not item:IsA("Tool") or not isFruit(item.Name) then return end
        if notifiedHeldFruits[item.Name] then return end
        notifiedHeldFruits[item.Name] = true
        sendWebhook("🍎 Trái trong người: **" .. item.Name .. "**", getStatsText(), 15844367, Config.PingFruitHeld)
    end
    for _, item in ipairs(container:GetChildren()) do onAdd(item) end
    trackConn(container.ChildAdded:Connect(onAdd))
    trackConn(container.ChildRemoved:Connect(function(item)
        if item:IsA("Tool") and isFruit(item.Name) then
            task.delay(1, function()
                if active and not hasFruit(item.Name) then notifiedHeldFruits[item.Name] = nil end
            end)
        end
    end))
end
local bp = player:FindFirstChild("Backpack")
if bp then watchFruits(bp) end
if player.Character then watchFruits(player.Character) end
trackConn(player.CharacterAdded:Connect(function(c) task.wait(1); watchFruits(c) end))

-- Trái spawn map
trackConn(Workspace.ChildAdded:Connect(function(obj)
    if not active or not Config.NotifyFruitSpawn or not obj then return end
    if (obj:IsA("Tool") or obj:IsA("Model")) and isFruit(obj.Name) then
        local now = os.clock()
        if (now - (spawnedFruitCooldown[obj.Name] or 0)) < 15 then return end
        spawnedFruitCooldown[obj.Name] = now
        sendWebhook("🌳 Trái spawn: **" .. obj.Name .. "**", getStatsText(), 5763719, Config.PingFruitSpawn)
    end
end))

-- SB / TS + tiền + mốc
local function regEnt(m, kind)
    activeEntities[m] = { kind = kind }
    trackConn(m.AncestryChanged:Connect(function(_, p)
        if not p and activeEntities[m] then activeEntities[m].removedAt = os.clock() end
    end))
end
for _, folderName in ipairs({ "SeaBeasts", "Enemies" }) do
    local f = Workspace:FindFirstChild(folderName)
    if f then
        for _, m in ipairs(f:GetChildren()) do
            local n = string.lower(m.Name)
            if folderName == "SeaBeasts" or n:find("beast") then regEnt(m, "SB")
            elseif n:find("terror") then regEnt(m, "TS") end
        end
        trackConn(f.ChildAdded:Connect(function(m)
            local n = string.lower(m.Name)
            if folderName == "SeaBeasts" or n:find("beast") then regEnt(m, "SB")
            elseif n:find("terror") then regEnt(m, "TS") end
        end))
    end
end

local lastBeli = getDataValue("Beli")
local lastFrag = getDataValue("Fragments")
local lastBM = math.floor(lastBeli / BELI_STEP)
local lastFM = math.floor(lastFrag / FRAG_STEP)

task.spawn(function()
    while active do
        task.wait(0.8)
        local curBeli, curFrag = getDataValue("Beli"), getDataValue("Fragments")
        local dBeli, dFrag = curBeli - lastBeli, curFrag - lastFrag
        if dBeli >= 80000 or dFrag >= 100 then
            local b0, f0 = lastBeli, lastFrag
            task.wait(1.2)
            curBeli, curFrag = getDataValue("Beli"), getDataValue("Fragments")
            dBeli, dFrag = curBeli - b0, curFrag - f0
            local now = os.clock()
            if (now - lastKillReport) >= 3 and Config.NotifyKill then
                lastKillReport = now
                local kind = "SB"
                for m, info in pairs(activeEntities) do
                    if info.removedAt and (now - info.removedAt) <= 8 then kind = info.kind; break end
                end
                if kind == "TS" then
                    tsCount += 1
                    updateStatusBar()
                    sendWebhook(string.format("🦈 Hạ Terrorshark (#%d)", tsCount), string.format("➕ **+$%s** | **+f%s**\n%s", formatNum(dBeli), formatNum(dFrag), getStatsText()), 15105570, false)
                else
                    sbCount += 1
                    updateStatusBar()
                    sendWebhook(string.format("🌊 Hạ Sea Beast (#%d)", sbCount), string.format("➕ **+$%s** | **+f%s**\n%s", formatNum(dBeli), formatNum(dFrag), getStatsText()), 3066993, false)
                end
            end
        end
        lastBeli, lastFrag = curBeli, curFrag
        if Config.NotifyMilestone then
            local bm = math.floor(curBeli / BELI_STEP)
            if bm > lastBM then lastBM = bm; sendWebhook(string.format("💰 Mốc %dM Beli!", bm * 2), getStatsText(), 16766720, false) end
            local fm = math.floor(curFrag / FRAG_STEP)
            if fm > lastFM then lastFM = fm; sendWebhook(string.format("🟣 Mốc %dk Frag!", fm * 4), getStatsText(), 10181046, false) end
        end
    end
end)
