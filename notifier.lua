-- dnt86210 Hub - Blox Fruits Notifier (Full clean build)
if getgenv().BF_Notifier_Cleanup then
    pcall(getgenv().BF_Notifier_Cleanup)
    getgenv().BF_Notifier_Cleanup = nil
end

-- Auto chạy lại khi Rejoin / Hop Server
local qot = (syn and syn.queue_on_teleport) or queue_on_teleport or (fluxus and fluxus.queue_on_teleport)
if qot and not getgenv().BF_Notifier_QOT then
    getgenv().BF_Notifier_QOT = true
    pcall(function()
        qot([[
            repeat task.wait(1) until game:IsLoaded()
            local p = game:GetService("Players").LocalPlayer
            if p then
                local d = p:WaitForChild("Data", 30)
                if d then
                    d:WaitForChild("Beli", 15)
                    d:WaitForChild("Fragments", 15)
                end
            end
            task.wait(3)
            loadstring(game:HttpGet("https://raw.githubusercontent.com/dangngoctri2010-hash/bf-script/main/notifier.lua?v=" .. os.time()))()
        ]])
    end)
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
local player = Players.LocalPlayer

local req = (syn and syn.request) or http_request or request or (http and http.request)
if not req then
    warn("Executor không hỗ trợ gửi HTTP request!")
    return
end

local Config = {
    NotifyStart = true,
    NotifyDisconnect = true,
    NotifyIsland = true,
    NotifyFruitHeld = true,
    NotifyFruitSpawn = true,
    NotifyKill = true,
    NotifyMilestone = true,
    PingDisconnect = true,
    PingIsland = true,
    PingFruitHeld = true,
    PingFruitSpawn = true,
}

local function loadConfig()
    if not (isfile and readfile) then return end
    pcall(function()
        if isfile(CONFIG_FILE) then
            local decoded = HttpService:JSONDecode(readfile(CONFIG_FILE))
            if type(decoded) == "table" then
                for k, v in pairs(decoded) do
                    if Config[k] ~= nil and type(v) == "boolean" then
                        Config[k] = v
                    end
                end
            end
        end
    end)
end

local function saveConfig()
    if not writefile then return end
    pcall(function()
        writefile(CONFIG_FILE, HttpService:JSONEncode(Config))
    end)
end

loadConfig()

local ISLAND_WATCHLIST = {
    ["mirage island"] = { label = "Mirage Island (Đảo Bí Ẩn)", icon = "🏝️", color = 3447003 },
    ["kitsune island"] = { label = "Kitsune Island (Đảo Hồ Ly)", icon = "🦊", color = 10181046 },
    ["frozen dimension"] = { label = "Frozen Dimension (Đảo Băng / Leviathan)", icon = "❄️", color = 5793266 },
    ["prehistoric island"] = { label = "Prehistoric Island (Đảo Tiền Sử)", icon = "🌋", color = 15105570 },
}

local active = true
local connections = {}
local guiRef = nil
local sbCount = 0
local tsCount = 0
local notifiedHeldFruits = {}
local spawnedFruitCooldown = {}
local islandCooldown = {}
local lastKillReport = 0
local activeEntities = {}
local sentDisconnect = false

local function getDataValue(name)
    local d = player:FindFirstChild("Data")
    local v = d and d:FindFirstChild(name)
    return (v and tonumber(v.Value)) or 0
end

local function trackConn(conn)
    if conn then table.insert(connections, conn) end
    return conn
end

local function stopScript()
    if not active then return end
    active = false
    for _, conn in ipairs(connections) do
        pcall(function() conn:Disconnect() end)
    end
    table.clear(connections)
    if guiRef and guiRef.Parent then
        pcall(function() guiRef:Destroy() end)
        guiRef = nil
    end
    if getgenv().BF_Notifier_Cleanup == stopScript then
        getgenv().BF_Notifier_Cleanup = nil
    end
end

getgenv().BF_Notifier_Cleanup = stopScript

local function formatNum(n)
    local s = tostring(math.floor(math.abs(n)))
    local formatted = s:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
    return n < 0 and ("-" .. formatted) or formatted
end

local function sendWebhook(title, desc, color, ping)
    if not active then return end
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
    pcall(function()
        req({
            Url = WEBHOOK_URL,
            Method = "POST",
            Headers = {["Content-Type"] = "application/json"},
            Body = HttpService:JSONEncode(payload)
        })
    end)
end

local function getStatsText()
    return string.format(
        "👤 Nhân vật: **%s**\n💰 Beli hiện tại: **$%s**\n🟣 Fragments hiện tại: **f%s**\n🌊 Sea Beast đã hạ: **%d**\n🦈 Terrorshark đã hạ: **%d**",
        player.Name,
        formatNum(getDataValue("Beli")),
        formatNum(getDataValue("Fragments")),
        sbCount,
        tsCount
    )
end

local function applyLogo(imageButton, fallbackAssetId, httpReq)
    local customAsset = getcustomasset or getsynasset
    if customAsset and writefile and httpReq then
        local ok = pcall(function()
            local res = httpReq({ Url = LOGO_URL, Method = "GET" })
            local body = res and (res.Body or res.body)
            if body and #body > 0 then
                writefile(LOGO_FILE, body)
                imageButton.Image = customAsset(LOGO_FILE)
            end
        end)
        if ok and imageButton.Image ~= "" then
            imageButton.ScaleType = Enum.ScaleType.Crop
            return true
        end
    end

    if fallbackAssetId and fallbackAssetId ~= "" then
        imageButton.Image = fallbackAssetId
        imageButton.ScaleType = Enum.ScaleType.Crop
        return true
    end

    return false
end

-- UI: Logo dnt86210 + Menu checkbox
pcall(function()
    local guiParent = (gethui and gethui()) or CoreGui
    local oldGui = guiParent:FindFirstChild("dnt86210_HubGui")
    if oldGui then oldGui:Destroy() end
    local pg = player:FindFirstChild("PlayerGui")
    if pg then
        local oldInPg = pg:FindFirstChild("dnt86210_HubGui")
        if oldInPg then oldInPg:Destroy() end
    end

    local gui = Instance.new("ScreenGui")
    gui.Name = "dnt86210_HubGui"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 999

    local placed = pcall(function() gui.Parent = guiParent end)
    if not placed or not gui.Parent then
        gui.Parent = player:WaitForChild("PlayerGui")
    end
    guiRef = gui

    local logoBtn = Instance.new("ImageButton")
    logoBtn.Name = "LogoButton"
    logoBtn.Size = UDim2.new(0, 56, 0, 56)
    logoBtn.Position = UDim2.new(0.03, 0, 0.25, 0)
    logoBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 38)
    logoBtn.BorderSizePixel = 0
    logoBtn.Active = true
    logoBtn.Draggable = true
    logoBtn.Parent = gui

    local logoCorner = Instance.new("UICorner")
    logoCorner.CornerRadius = UDim.new(1, 0)
    logoCorner.Parent = logoBtn

    local logoStroke = Instance.new("UIStroke")
    logoStroke.Color = Color3.fromRGB(255, 195, 90)
    logoStroke.Thickness = 2
    logoStroke.Parent = logoBtn

    local hasLogo = applyLogo(logoBtn, LOGO_IMAGE_ID, req)
    if not hasLogo then
        local badge = Instance.new("TextLabel")
        badge.Size = UDim2.new(1, 0, 1, 0)
        badge.BackgroundTransparency = 1
        badge.Text = "dnt\n86210"
        badge.TextColor3 = Color3.fromRGB(255, 235, 190)
        badge.Font = Enum.Font.GothamBold
        badge.TextSize = 11
        badge.Parent = logoBtn
    end

    local menu = Instance.new("Frame")
    menu.Name = "MenuPanel"
    menu.Size = UDim2.new(0, 270, 0, 360)
    menu.Position = UDim2.new(0.03, 64, 0.20, 0)
    menu.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
    menu.BorderSizePixel = 0
    menu.Visible = false
    menu.Active = true
    menu.Draggable = true
    menu.Parent = gui

    local menuCorner = Instance.new("UICorner")
    menuCorner.CornerRadius = UDim.new(0, 12)
    menuCorner.Parent = menu

    local menuStroke = Instance.new("UIStroke")
    menuStroke.Color = Color3.fromRGB(70, 70, 95)
    menuStroke.Thickness = 1.5
    menuStroke.Parent = menu

    local header = Instance.new("TextLabel")
    header.Size = UDim2.new(1, -16, 0, 32)
    header.Position = UDim2.new(0, 8, 0, 6)
    header.BackgroundTransparency = 1
    header.Text = HUB_NAME .. "  •  Cài đặt thông báo"
    header.TextColor3 = Color3.fromRGB(255, 215, 120)
    header.Font = Enum.Font.GothamBold
    header.TextSize = 13
    header.TextXAlignment = Enum.TextXAlignment.Left
    header.Parent = menu

    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(1, -12, 1, -86)
    scroll.Position = UDim2.new(0, 6, 0, 40)
    scroll.BackgroundTransparency = 1
    scroll.ScrollBarThickness = 4
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.Parent = menu

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 6)
    layout.Parent = scroll

    local function addSection(title)
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -6, 0, 20)
        lbl.BackgroundTransparency = 1
        lbl.Text = title
        lbl.TextColor3 = Color3.fromRGB(160, 170, 200)
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 11
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = scroll
    end

    local function addCheckbox(labelText, key)
        local row = Instance.new("TextButton")
        row.Size = UDim2.new(1, -6, 0, 28)
        row.BackgroundColor3 = Color3.fromRGB(32, 32, 44)
        row.Text = ""
        row.AutoButtonColor = false
        row.Parent = scroll

        local rc = Instance.new("UICorner")
        rc.CornerRadius = UDim.new(0, 7)
        rc.Parent = row

        local box = Instance.new("TextLabel")
        box.Size = UDim2.new(0, 20, 0, 20)
        box.Position = UDim2.new(0, 6, 0.5, -10)
        box.BackgroundColor3 = Config[key] and Color3.fromRGB(46, 160, 95) or Color3.fromRGB(55, 55, 70)
        box.Text = Config[key] and "✓" or ""
        box.TextColor3 = Color3.fromRGB(255, 255, 255)
        box.Font = Enum.Font.GothamBold
        box.TextSize = 13
        box.Parent = row

        local bc = Instance.new("UICorner")
        bc.CornerRadius = UDim.new(0, 5)
        bc.Parent = box

        local txt = Instance.new("TextLabel")
        txt.Size = UDim2.new(1, -34, 1, 0)
        txt.Position = UDim2.new(0, 32, 0, 0)
        txt.BackgroundTransparency = 1
        txt.Text = labelText
        txt.TextColor3 = Color3.fromRGB(235, 238, 248)
        txt.Font = Enum.Font.Gotham
        txt.TextSize = 12
        txt.TextXAlignment = Enum.TextXAlignment.Left
        txt.Parent = row

        row.MouseButton1Click:Connect(function()
            Config[key] = not Config[key]
            box.Text = Config[key] and "✓" or ""
            box.BackgroundColor3 = Config[key] and Color3.fromRGB(46, 160, 95) or Color3.fromRGB(55, 55, 70)
            saveConfig()
        end)
    end

    addSection("THÔNG BÁO")
    addCheckbox("Báo khi script chạy", "NotifyStart")
    addCheckbox("Báo văng game / mất kết nối", "NotifyDisconnect")
    addCheckbox("Báo đảo sự kiện spawn", "NotifyIsland")
    addCheckbox("Báo trái random / dư trong người", "NotifyFruitHeld")
    addCheckbox("Báo trái spawn trên map", "NotifyFruitSpawn")
    addCheckbox("Báo hạ SB / TS (tính tiền)", "NotifyKill")
    addCheckbox("Báo mốc 2M Beli / 4k Frag", "NotifyMilestone")

    addSection("TAG REO CHUÔNG (@tridn0806)")
    addCheckbox("Tag khi văng game", "PingDisconnect")
    addCheckbox("Tag khi ra đảo sự kiện", "PingIsland")
    addCheckbox("Tag khi có trái random / dư", "PingFruitHeld")
    addCheckbox("Tag khi có trái spawn map", "PingFruitSpawn")

    local checkBtn = Instance.new("TextButton")
    checkBtn.Size = UDim2.new(0.56, -8, 0, 32)
    checkBtn.Position = UDim2.new(0, 6, 1, -38)
    checkBtn.BackgroundColor3 = Color3.fromRGB(45, 110, 210)
    checkBtn.Text = "📊 CHECK NOW"
    checkBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    checkBtn.Font = Enum.Font.GothamBold
    checkBtn.TextSize = 11
    checkBtn.Parent = menu

    local cc = Instance.new("UICorner")
    cc.CornerRadius = UDim.new(0, 7)
    cc.Parent = checkBtn

    local stopBtn = Instance.new("TextButton")
    stopBtn.Size = UDim2.new(0.44, -6, 0, 32)
    stopBtn.Position = UDim2.new(0.56, 0, 1, -38)
    stopBtn.BackgroundColor3 = Color3.fromRGB(185, 45, 45)
    stopBtn.Text = "✖ TẮT"
    stopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    stopBtn.Font = Enum.Font.GothamBold
    stopBtn.TextSize = 11
    stopBtn.Parent = menu

    local sc = Instance.new("UICorner")
    sc.CornerRadius = UDim.new(0, 7)
    sc.Parent = stopBtn

    logoBtn.MouseButton1Click:Connect(function()
        menu.Visible = not menu.Visible
    end)

    checkBtn.MouseButton1Click:Connect(function()
        if not active then return end
        sendWebhook("📊 Check thông số (" .. HUB_NAME .. ")", getStatsText(), 65535, false)
        checkBtn.Text = "✓ ĐÃ GỬI"
        task.delay(1.5, function()
            if active and checkBtn and checkBtn.Parent then
                checkBtn.Text = "📊 CHECK NOW"
            end
        end)
    end)

    stopBtn.MouseButton1Click:Connect(stopScript)
end)

if Config.NotifyStart then
    sendWebhook("🟢 Script đã chạy! (" .. HUB_NAME .. ")", "Đã kích hoạt thông báo thành công.\n" .. getStatsText(), 5763719, false)
end

trackConn(player.Chatted:Connect(function(msg)
    if not active then return end
    local lowerMsg = string.lower(msg):gsub("^%s+", ""):gsub("%s+$", "")
    if lowerMsg == "!check" or lowerMsg == "/check" then
        sendWebhook("📊 Check thông số (Lệnh chat)", getStatsText(), 65535, false)
    elseif lowerMsg == "!off" or lowerMsg == "/off" then
        stopScript()
    end
end))

-- 0. Văng game / mất kết nối
local function notifyDisconnect(reason)
    if not active or sentDisconnect or not Config.NotifyDisconnect then return end
    sentDisconnect = true
    local detail = (reason and reason ~= "") and reason or "Mất kết nối máy chủ hoặc bị Kick"
    sendWebhook(
        "🔴 Văng game / Mất kết nối!",
        "⚠️ Lý do: **" .. tostring(detail) .. "**\n" .. getStatsText(),
        15158332,
        Config.PingDisconnect
    )
end

trackConn(GuiService.ErrorMessageChanged:Connect(function(msg)
    if msg and msg ~= "" then notifyDisconnect(msg) end
end))

pcall(function()
    local promptGui = CoreGui:FindFirstChild("RobloxPromptGui")
    local overlay = promptGui and promptGui:FindFirstChild("promptOverlay")
    if overlay then
        trackConn(overlay.ChildAdded:Connect(function(child)
            if child.Name == "ErrorPrompt" then
                local msg = GuiService:GetErrorMessage()
                notifyDisconnect(msg ~= "" and msg or "Hiện bảng lỗi ngắt kết nối (ErrorPrompt)")
            end
        end))
    end
end)

-- 1. Đảo sự kiện spawn
local function checkIslandObject(obj, isInitialScan)
    if not active or not obj or not Config.NotifyIsland then return end
    local key = string.lower(obj.Name)
    local info = ISLAND_WATCHLIST[key]
    if not info then return end

    local now = os.clock()
    if (now - (islandCooldown[key] or 0)) < 120 then return end
    islandCooldown[key] = now

    local statusText = isInitialScan and "Đang có sẵn trong server!" or "Vừa spawn trong server!"
    sendWebhook(
        string.format("%s Phát hiện %s!", info.icon, info.label),
        string.format("📍 Trạng thái: **%s**\n%s", statusText, getStatsText()),
        info.color,
        Config.PingIsland
    )
end

local function watchLocationsFolder(folder)
    for _, loc in ipairs(folder:GetChildren()) do checkIslandObject(loc, true) end
    trackConn(folder.ChildAdded:Connect(function(loc) checkIslandObject(loc, false) end))
end

local worldOrigin = Workspace:FindFirstChild("_WorldOrigin")
if worldOrigin then
    local locationsFolder = worldOrigin:FindFirstChild("Locations")
    if locationsFolder then
        watchLocationsFolder(locationsFolder)
    else
        trackConn(worldOrigin.ChildAdded:Connect(function(child)
            if child.Name == "Locations" then watchLocationsFolder(child) end
        end))
    end
end

-- 2. Trái random / dư trong người (mỗi trái chỉ báo 1 lần cho tới khi rời khỏi người)
local function isFruitName(name)
    local lower = string.lower(tostring(name))
    return string.find(lower, "fruit") ~= nil or string.find(lower, "trái") ~= nil
end

local function isFruitStillInInventory(fruitName)
    local bp = player:FindFirstChild("Backpack")
    if bp then
        for _, item in ipairs(bp:GetChildren()) do
            if item:IsA("Tool") and item.Name == fruitName then return true end
        end
    end
    local char = player.Character
    if char then
        for _, item in ipairs(char:GetChildren()) do
            if item:IsA("Tool") and item.Name == fruitName then return true end
        end
    end
    return false
end

local function notifyFruitInInventory(item, isInitialScan)
    if not active or not Config.NotifyFruitHeld or not item or not item:IsA("Tool") or not isFruitName(item.Name) then return end
    local name = item.Name
    if notifiedHeldFruits[name] then return end
    notifiedHeldFruits[name] = true

    local title = isInitialScan and "🍎 Đang có Trái Ác Quỷ trong người (dư / chưa cất)!" or "🍎 Random / Nhận được Trái Ác Quỷ!"
    local note = isInitialScan and "📦 Trạng thái: **Đang nằm trong người / Backpack**\n" or "📦 Trạng thái: **Vừa vào người / Random dư**\n"
    sendWebhook(title, string.format("🎉 Trái: **%s**\n%s%s", name, note, getStatsText()), 15844367, Config.PingFruitHeld)
end

local function scanExistingFruits(container)
    if not container then return end
    for _, item in ipairs(container:GetChildren()) do
        if item:IsA("Tool") and isFruitName(item.Name) then
            notifyFruitInInventory(item, true)
        end
    end
end

local function watchFruitContainer(container)
    if not container then return end
    scanExistingFruits(container)
    trackConn(container.ChildAdded:Connect(function(item) notifyFruitInInventory(item, false) end))
    trackConn(container.ChildRemoved:Connect(function(item)
        if item:IsA("Tool") and isFruitName(item.Name) then
            task.delay(1, function()
                if active and not isFruitStillInInventory(item.Name) then
                    notifiedHeldFruits[item.Name] = nil
                end
            end)
        end
    end))
end

local backpack = player:WaitForChild("Backpack")
watchFruitContainer(backpack)
if player.Character then watchFruitContainer(player.Character) end
trackConn(player.CharacterAdded:Connect(function(char)
    task.wait(1)
    if not active then return end
    watchFruitContainer(char)
end))

-- 3. Trái spawn trên map
local function checkSpawnedFruit(obj, isInitialScan)
    if not active or not Config.NotifyFruitSpawn or not obj then return end
    if not (obj:IsA("Tool") or obj:IsA("Model")) then return end
    if not isFruitName(obj.Name) then return end

    local now = os.clock()
    if (now - (spawnedFruitCooldown[obj.Name] or 0)) < 15 then return end
    spawnedFruitCooldown[obj.Name] = now

    local statusText = isInitialScan and "Đang nằm sẵn trên map!" or "Vừa spawn trên map!"
    sendWebhook(
        "🌳 Phát hiện Trái Ác Quỷ Spawn!",
        string.format("🍏 Trái: **%s**\n📍 Trạng thái: **%s**\n%s", obj.Name, statusText, getStatsText()),
        5763719,
        Config.PingFruitSpawn
    )
end

for _, child in ipairs(Workspace:GetChildren()) do checkSpawnedFruit(child, true) end
trackConn(Workspace.ChildAdded:Connect(function(child)
    task.wait(0.2)
    checkSpawnedFruit(child, false)
end))

-- 4. Theo dõi SB / TS
local function registerEntity(model, kind)
    if not model then return end
    activeEntities[model] = { kind = kind, seenAt = os.clock() }
    trackConn(model.AncestryChanged:Connect(function(_, parent)
        if not parent and activeEntities[model] then
            activeEntities[model].removedAt = os.clock()
        end
    end))
end

local function watchSeaBeastsFolder(folder)
    for _, sb in ipairs(folder:GetChildren()) do registerEntity(sb, "SB") end
    trackConn(folder.ChildAdded:Connect(function(sb) registerEntity(sb, "SB") end))
end

local function checkEnemy(e)
    local n = string.lower(e.Name)
    if string.find(n, "terrorshark") or string.find(n, "terror shark") then
        registerEntity(e, "TS")
    elseif string.find(n, "seabeast") or string.find(n, "sea beast") then
        registerEntity(e, "SB")
    end
end

local function watchEnemiesFolder(folder)
    for _, e in ipairs(folder:GetChildren()) do checkEnemy(e) end
    trackConn(folder.ChildAdded:Connect(checkEnemy))
end

local sbFolder = Workspace:FindFirstChild("SeaBeasts")
if sbFolder then watchSeaBeastsFolder(sbFolder) end
local enemiesFolder = Workspace:FindFirstChild("Enemies")
if enemiesFolder then watchEnemiesFolder(enemiesFolder) end

trackConn(Workspace.ChildAdded:Connect(function(child)
    if child.Name == "SeaBeasts" then watchSeaBeastsFolder(child)
    elseif child.Name == "Enemies" then watchEnemiesFolder(child) end
end))

local function guessRecentKillKind()
    local now = os.clock()
    local latestKind = "SB"
    local latestRemoved = 0
    local hasTS = false

    for model, info in pairs(activeEntities) do
        if info.removedAt and (now - info.removedAt) <= 8 then
            if info.removedAt > latestRemoved then
                latestRemoved = info.removedAt
                latestKind = info.kind
            end
        elseif model.Parent then
            if info.kind == "TS" then hasTS = true end
        elseif info.removedAt and (now - info.removedAt) > 20 then
            activeEntities[model] = nil
        end
    end

    if latestRemoved > 0 then return latestKind end
    if hasTS then return "TS" end
    return "SB"
end

-- 5. Kill xong mới tính tiền + mốc 2M Beli / 4k Fragments
local lastBeli = getDataValue("Beli")
local lastFrag = getDataValue("Fragments")
local lastBeliMilestone = math.floor(lastBeli / BELI_STEP)
local lastFragMilestone = math.floor(lastFrag / FRAG_STEP)

task.spawn(function()
    while active do
        task.wait(0.8)
        if not active then break end

        local curBeli = getDataValue("Beli")
        local curFrag = getDataValue("Fragments")
        local dBeli = curBeli - lastBeli
        local dFrag = curFrag - lastFrag

        if dBeli >= 80000 or dFrag >= 100 then
            local baseBeli = lastBeli
            local baseFrag = lastFrag
            task.wait(1.2)
            if not active then break end

            curBeli = getDataValue("Beli")
            curFrag = getDataValue("Fragments")
            dBeli = curBeli - baseBeli
            dFrag = curFrag - baseFrag

            local now = os.clock()
            if (now - lastKillReport) >= 3 and Config.NotifyKill then
                lastKillReport = now
                local kind = guessRecentKillKind()
                if kind == "TS" then
                    tsCount += 1
                    sendWebhook(
                        string.format("🦈 Hạ Terrorshark (#%d)", tsCount),
                        string.format("➕ Vừa nhận: **+$%s** | **+f%s**\n%s", formatNum(dBeli), formatNum(dFrag), getStatsText()),
                        15105570,
                        false
                    )
                else
                    sbCount += 1
                    sendWebhook(
                        string.format("🌊 Hạ Sea Beast (#%d)", sbCount),
                        string.format("➕ Vừa nhận: **+$%s** | **+f%s**\n%s", formatNum(dBeli), formatNum(dFrag), getStatsText()),
                        3066993,
                        false
                    )
                end
            end
        end

        lastBeli = curBeli
        lastFrag = curFrag

        if Config.NotifyMilestone then
            local curBeliMilestone = math.floor(curBeli / BELI_STEP)
            if curBeliMilestone > lastBeliMilestone then
                lastBeliMilestone = curBeliMilestone
                local mocM = curBeliMilestone * (BELI_STEP / 1000000)
                sendWebhook(string.format("💰 Đạt mốc %dM Beli!", mocM), getStatsText(), 16766720, false)
            end

            local curFragMilestone = math.floor(curFrag / FRAG_STEP)
            if curFragMilestone > lastFragMilestone then
                lastFragMilestone = curFragMilestone
                local mocK = curFragMilestone * (FRAG_STEP / 1000)
                sendWebhook(string.format("🟣 Đạt mốc %dk Fragments!", mocK), getStatsText(), 10181046, false)
            end
        end
    end
end)
