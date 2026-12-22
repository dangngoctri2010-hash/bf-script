-- dnt86210 Hub - 4 Tabs (Sea Event | Dungeon | Fruit | Setting) + Auto Execute + SVV Share Link
if getgenv().BF_Notifier_Cleanup then
    pcall(getgenv().BF_Notifier_Cleanup)
    getgenv().BF_Notifier_Cleanup = nil
end

local HUB_NAME = "dnt86210"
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

local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer or Players.PlayerAdded:Wait()

local req = (syn and syn.request) or http_request or request or (http and http.request)
if not req then
    warn("[dnt86210] Executor khong ho tro HTTP request")
    return
end

-- 0 = TAT, 1 = NOTI (khong tag), 2 = TAG (co tag role)
local Mode = {
    Kill = 1,
    Island = 2,
    Milestone = 1,
    Disconnect = 2,
    DungeonFloor = 1,
    DungeonEnergy = 2,
    FruitHeld = 2,
    FruitSpawn = 2,
}

local THEMES = {
    { name = "Xanh đậm", bg = Color3.fromRGB(14, 15, 22), btnOff = Color3.fromRGB(28, 30, 42), accent = Color3.fromRGB(55, 110, 225) },
    { name = "Tím neon", bg = Color3.fromRGB(20, 13, 30), btnOff = Color3.fromRGB(38, 26, 54), accent = Color3.fromRGB(145, 75, 235) },
    { name = "Ngọc bích", bg = Color3.fromRGB(11, 22, 24), btnOff = Color3.fromRGB(22, 42, 46), accent = Color3.fromRGB(24, 175, 155) },
    { name = "Đỏ rượu", bg = Color3.fromRGB(26, 13, 17), btnOff = Color3.fromRGB(48, 24, 31), accent = Color3.fromRGB(215, 65, 85) },
}

local SCALES = { 0.85, 1.0, 1.15 }

local Settings = {
    autoExecute = true,
    themeIdx = 1,
    scaleIdx = 2,
}

pcall(function()
    if isfile and readfile and isfile(CONFIG_FILE) then
        local decoded = HttpService:JSONDecode(readfile(CONFIG_FILE))
        if type(decoded) == "table" then
            if type(decoded.mode) == "table" then
                for k, v in pairs(decoded.mode) do
                    if Mode[k] ~= nil and (v == 0 or v == 1 or v == 2) then Mode[k] = v end
                end
            end
            if type(decoded.settings) == "table" then
                if type(decoded.settings.autoExecute) == "boolean" then Settings.autoExecute = decoded.settings.autoExecute end
                if type(decoded.settings.themeIdx) == "number" and THEMES[decoded.settings.themeIdx] then Settings.themeIdx = decoded.settings.themeIdx end
                if type(decoded.settings.scaleIdx) == "number" and SCALES[decoded.settings.scaleIdx] then Settings.scaleIdx = decoded.settings.scaleIdx end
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
    if not Settings.autoExecute then return end
    pcall(function()
        local qot = (syn and syn.queue_on_teleport) or queue_on_teleport or (fluxus and fluxus.queue_on_teleport)
        if qot and not getgenv().BF_Notifier_QOT then
            getgenv().BF_Notifier_QOT = true
            local payload = string.format([[
                if not game:IsLoaded() then game.Loaded:Wait() end
                task.wait(4)
                pcall(function()
                    loadstring(game:HttpGet("%s?v=" .. tostring(os.time())))()
                end)
            ]], SCRIPT_URL)
            qot(payload)
        end
    end)
end
setupQueueOnTeleport()

local active = true
local connections = {}
local guiRef = nil
local statusLblRef = nil
local applyVisualsRef = nil
local sbCount, tsCount = 0, 0
local dungeonCount, currentFloor = 0, 0
local nightCount = 0
local isCurrentlyNight = false
local lastMoonAlertKey = ""
local inDungeonSession = false
local notifiedHeldFruits, spawnedFruitCooldown, islandCooldown = {}, {}, {}
local activeEntities = {}
local lastSeenKind = "SB"
local lastSeenAt = 0
local lastKillReport = 0
local lastEnergyAlert = 0
local sentDisconnect = false

local function trackConn(conn)
    if conn then table.insert(connections, conn) end
    return conn
end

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

local function getStatsText()
    local floorText = currentFloor > 0 and tostring(currentFloor) or "-"
    return string.format(
        "👤 Nhân vật: **%s**\n🌙 Đêm hiện tại: **Đêm #%d**\n💰 Beli: **$%s**\n🟣 Fragments: **f%s**\n🏰 Dungeon: **%d** (Màn **%s**)\n🌊 Sea Beast: **%d** | 🦈 Terrorshark: **%d**",
        player.Name, nightCount, formatNum(getDataValue("Beli")), formatNum(getDataValue("Fragments")), dungeonCount, floorText, sbCount, tsCount
    )
end

local function updateStatus()
    if statusLblRef and statusLblRef.Parent then
        local fTxt = currentFloor > 0 and ("Màn " .. currentFloor) or "Màn -"
        statusLblRef.Text = string.format("Đêm #%d • Dungeon: %d (%s) • Sea Beast: %d • Terrorshark: %d", nightCount, dungeonCount, fTxt, sbCount, tsCount)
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

local function sendWebhook(title, desc, color, modeVal)
    if not active or not req or modeVal == 0 then return end
    local payload = {
        embeds = {{
            title = title,
            description = desc,
            color = color,
            timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ")
        }}
    }
    if modeVal == 2 and ROLE_ID ~= "" then
        payload.content = "<@&" .. ROLE_ID .. ">"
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

local function copyToClipboard(txt)
    local clip = setclipboard or toclipboard or (syn and syn.write_clipboard)
    if clip then
        return pcall(clip, txt)
    end
    return false
end

pcall(function()
    local t = Lighting.ClockTime
    if t >= 18 or t < 6 then
        isCurrentlyNight = true
        nightCount = 1
    end
end)

task.spawn(function()
    sendWebhook("🟢 Script đã chạy! (" .. HUB_NAME .. ")", "Đã tự động bật các thông báo mặc định.\n" .. getStatsText(), 5763719, 1)
end)

local function applyLogo(btn)
    local customAsset = getcustomasset or getsynasset
    if customAsset and writefile and req then
        local ok, res = pcall(function() return req({ Url = LOGO_URL, Method = "GET" }) end)
        local body = ok and res and (res.Body or res.body)
        if body and #body > 0 then
            if pcall(function() writefile(LOGO_FILE, body) end) then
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

-- UI 4 tab ngang (Sea Event | Dungeon | Fruit | Setting) + viền RGB
pcall(function()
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
    logoBtn.Size = UDim2.new(0, 44, 0, 44)
    logoBtn.Position = UDim2.new(0.03, 0, 0.25, 0)
    logoBtn.BackgroundColor3 = Color3.fromRGB(16, 17, 25)
    logoBtn.BorderSizePixel = 0
    logoBtn.Active = true
    logoBtn.Draggable = true
    logoBtn.Parent = gui
    Instance.new("UICorner", logoBtn).CornerRadius = UDim.new(1, 0)
    local logoScale = Instance.new("UIScale", logoBtn)

    local logoStroke = Instance.new("UIStroke", logoBtn)
    logoStroke.Thickness = 2.4
    logoStroke.Color = Color3.new(1, 1, 1)
    local logoGrad = Instance.new("UIGradient", logoStroke)
    logoGrad.Color = makeRainbowSeq()

    local hasLogo = false
    pcall(function() hasLogo = applyLogo(logoBtn) end)
    if not hasLogo then
        local lbl = Instance.new("TextLabel", logoBtn)
        lbl.Size = UDim2.new(1, 0, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = "dnt\n86210"
        lbl.TextColor3 = Color3.new(1, 1, 1)
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 9
    end

    local menu = Instance.new("Frame")
    menu.Size = UDim2.new(0, 460, 0, 224)
    menu.Position = UDim2.new(0.09, 0, 0.20, 0)
    menu.BackgroundColor3 = Color3.fromRGB(14, 15, 22)
    menu.BorderSizePixel = 0
    menu.Visible = false
    menu.Active = true
    menu.Draggable = true
    menu.ClipsDescendants = true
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
        rot = (rot + dt * 135) % 360
        logoGrad.Rotation = rot
        menuGrad.Rotation = rot
    end))

    local topBar = Instance.new("Frame", menu)
    topBar.Size = UDim2.new(1, -12, 0, 30)
    topBar.Position = UDim2.new(0, 6, 0, 6)
    topBar.BackgroundTransparency = 1

    local title = Instance.new("TextLabel", topBar)
    title.Size = UDim2.new(0, 88, 1, 0)
    title.BackgroundTransparency = 1
    title.Text = HUB_NAME
    title.TextColor3 = Color3.new(1, 1, 1)
    title.Font = Enum.Font.GothamBlack
    title.TextSize = 13
    title.TextXAlignment = Enum.TextXAlignment.Left

    local tabBar = Instance.new("Frame", topBar)
    tabBar.Size = UDim2.new(0, 326, 0, 26)
    tabBar.Position = UDim2.new(0, 94, 0.5, -13)
    tabBar.BackgroundTransparency = 1

    local closeBtn = Instance.new("TextButton", topBar)
    closeBtn.Size = UDim2.new(0, 26, 0, 26)
    closeBtn.Position = UDim2.new(1, -26, 0.5, -13)
    closeBtn.BackgroundColor3 = Color3.fromRGB(36, 39, 54)
    closeBtn.Text = "×"
    closeBtn.TextColor3 = Color3.new(1, 1, 1)
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 15
    Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(1, 0)

    local hint = Instance.new("TextLabel", menu)
    hint.Size = UDim2.new(1, -16, 0, 14)
    hint.Position = UDim2.new(0, 8, 0, 37)
    hint.BackgroundTransparency = 1
    hint.Text = "Bấm 1 lần: NOTI (không tag)  •  Bấm 2 lần: TAG Role  •  Lần 3: TẮT"
    hint.TextColor3 = Color3.fromRGB(145, 155, 185)
    hint.Font = Enum.Font.Gotham
    hint.TextSize = 9
    hint.TextXAlignment = Enum.TextXAlignment.Left

    local pages, tabBtns = {}, {}
    local function createPage(name)
        local p = Instance.new("Frame", menu)
        p.Name = name
        p.Size = UDim2.new(1, -14, 1, -104)
        p.Position = UDim2.new(0, 7, 0, 56)
        p.BackgroundTransparency = 1
        p.Visible = false
        local grid = Instance.new("UIGridLayout", p)
        grid.CellSize = UDim2.new(0.495, -2, 0, 44)
        grid.CellPadding = UDim2.new(0, 6, 0, 8)
        grid.SortOrder = Enum.SortOrder.LayoutOrder
        pages[name] = p
        return p
    end

    local pageSea = createPage("Sea")
    local pageDungeon = createPage("Dungeon")
    local pageFruit = createPage("Fruit")
    local pageSetting = createPage("Setting")

    local triUpdaters = {}
    local function applyModeStyle(btn, badge, m)
        local th = THEMES[Settings.themeIdx] or THEMES[1]
        if m == 0 then
            btn.BackgroundColor3 = th.btnOff
            badge.BackgroundColor3 = Color3.fromRGB(65, 68, 86)
            badge.Text = "OFF"
        elseif m == 1 then
            btn.BackgroundColor3 = Color3.fromRGB(22, 44, 70)
            badge.BackgroundColor3 = Color3.fromRGB(48, 130, 235)
            badge.Text = "NOTI"
        else
            btn.BackgroundColor3 = Color3.fromRGB(58, 38, 22)
            badge.BackgroundColor3 = Color3.fromRGB(240, 145, 38)
            badge.Text = "TAG"
        end
    end

    local function makeTriBtn(parent, labelText, key, order)
        local btn = Instance.new("TextButton", parent)
        btn.LayoutOrder = order
        btn.AutoButtonColor = false
        btn.Text = ""
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 9)

        local lbl = Instance.new("TextLabel", btn)
        lbl.Size = UDim2.new(1, -54, 1, 0)
        lbl.Position = UDim2.new(0, 8, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = labelText
        lbl.TextColor3 = Color3.fromRGB(240, 243, 255)
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 9
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.TextTruncate = Enum.TextTruncate.AtEnd

        local badge = Instance.new("TextLabel", btn)
        badge.Size = UDim2.new(0, 42, 0, 22)
        badge.Position = UDim2.new(1, -48, 0.5, -11)
        badge.TextColor3 = Color3.new(1, 1, 1)
        badge.Font = Enum.Font.GothamBlack
        badge.TextSize = 10
        Instance.new("UICorner", badge).CornerRadius = UDim.new(0, 6)

        applyModeStyle(btn, badge, Mode[key])
        table.insert(triUpdaters, function() applyModeStyle(btn, badge, Mode[key]) end)

        btn.MouseButton1Click:Connect(function()
            Mode[key] = (Mode[key] + 1) % 3
            applyModeStyle(btn, badge, Mode[key])
            saveConfig()
        end)
    end

    makeTriBtn(pageSea, "🌊 Hạ Sea Beast / Terrorshark", "Kill", 1)
    makeTriBtn(pageSea, "🏝️ Đảo sự kiện & Full Moon", "Island", 2)
    makeTriBtn(pageSea, "💰 Mốc 2 Triệu / 4 Nghìn", "Milestone", 3)
    makeTriBtn(pageSea, "🔴 Văng game", "Disconnect", 4)

    makeTriBtn(pageDungeon, "🏰 Màn Dungeon", "DungeonFloor", 1)
    makeTriBtn(pageDungeon, "⚡ Hết năng lượng Dungeon", "DungeonEnergy", 2)

    makeTriBtn(pageFruit, "🍎 Trái dư / random", "FruitHeld", 1)
    makeTriBtn(pageFruit, "🌳 Trái spawn map", "FruitSpawn", 2)

    -- Tab 4: Setting
    local function makeActionBtn(parent, labelText, initVal, order, onClick)
        local btn = Instance.new("TextButton", parent)
        btn.LayoutOrder = order
        btn.AutoButtonColor = false
        btn.Text = ""
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 9)

        local lbl = Instance.new("TextLabel", btn)
        lbl.Size = UDim2.new(1, -86, 1, 0)
        lbl.Position = UDim2.new(0, 8, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = labelText
        lbl.TextColor3 = Color3.fromRGB(240, 243, 255)
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 9
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.TextTruncate = Enum.TextTruncate.AtEnd

        local valLbl = Instance.new("TextLabel", btn)
        valLbl.Size = UDim2.new(0, 74, 0, 22)
        valLbl.Position = UDim2.new(1, -80, 0.5, -11)
        valLbl.BackgroundColor3 = Color3.fromRGB(48, 112, 235)
        valLbl.Text = initVal
        valLbl.TextColor3 = Color3.new(1, 1, 1)
        valLbl.Font = Enum.Font.GothamBlack
        valLbl.TextSize = 9
        Instance.new("UICorner", valLbl).CornerRadius = UDim.new(0, 6)

        btn.MouseButton1Click:Connect(function() onClick(btn, valLbl) end)
        return btn, valLbl
    end

    local _, autoValLbl = makeActionBtn(pageSetting, "🔁 Auto Execute Rejoin", Settings.autoExecute and "BẬT" or "TẮT", 1, function(_, valLbl)
        Settings.autoExecute = not Settings.autoExecute
        valLbl.Text = Settings.autoExecute and "BẬT" or "TẮT"
        valLbl.BackgroundColor3 = Settings.autoExecute and Color3.fromRGB(46, 165, 95) or Color3.fromRGB(115, 50, 58)
        if Settings.autoExecute then
            getgenv().BF_Notifier_QOT = nil
            setupQueueOnTeleport()
        else
            getgenv().BF_Notifier_QOT = nil
        end
        saveConfig()
    end)

    local _, themeValLbl = makeActionBtn(pageSetting, "🎨 Màu giao diện", (THEMES[Settings.themeIdx] or THEMES[1]).name, 2, function(_, valLbl)
        Settings.themeIdx = (Settings.themeIdx % #THEMES) + 1
        local th = THEMES[Settings.themeIdx]
        valLbl.Text = th.name
        if applyVisualsRef then applyVisualsRef() end
        saveConfig()
    end)

    local _, scaleValLbl = makeActionBtn(pageSetting, "🔍 Độ to / nhỏ UI", string.format("%.0f%%", (SCALES[Settings.scaleIdx] or 1) * 100), 3, function(_, valLbl)
        Settings.scaleIdx = (Settings.scaleIdx % #SCALES) + 1
        local sc = SCALES[Settings.scaleIdx]
        valLbl.Text = string.format("%.0f%%", sc * 100)
        if applyVisualsRef then applyVisualsRef() end
        saveConfig()
    end)

    local _, svvValLbl = makeActionBtn(pageSetting, "🔗 Rejoin SVV (Copy Link)", "COPY", 4, function(_, valLbl)
        local ok = copyToClipboard(PRIVATE_SERVER_LINK)
        valLbl.Text = ok and "ĐÃ COPY" or "LỖI CLIP"
        valLbl.BackgroundColor3 = ok and Color3.fromRGB(46, 165, 95) or Color3.fromRGB(185, 65, 55)
        sendWebhook("🔗 Rejoin Private Server", "Link SVV: " .. PRIVATE_SERVER_LINK .. "\n" .. getStatsText(), 3447003, 1)
        task.delay(1.8, function()
            if active and valLbl.Parent then
                valLbl.Text = "COPY"
                valLbl.BackgroundColor3 = Color3.fromRGB(48, 112, 235)
            end
        end)
    end)

    local activeTabName = "Sea"
    local function applyVisuals()
        local th = THEMES[Settings.themeIdx] or THEMES[1]
        local sc = SCALES[Settings.scaleIdx] or 1
        menu.BackgroundColor3 = th.bg
        menuScale.Scale = sc
        logoScale.Scale = sc
        autoValLbl.BackgroundColor3 = Settings.autoExecute and Color3.fromRGB(46, 165, 95) or Color3.fromRGB(115, 50, 58)
        themeValLbl.BackgroundColor3 = th.accent
        for k, b in pairs(tabBtns) do
            b.BackgroundColor3 = (k == activeTabName) and th.accent or th.btnOff
        end
        for _, fn in ipairs(triUpdaters) do fn() end
    end
    applyVisualsRef = applyVisuals

    local footer = Instance.new("Frame", menu)
    footer.Size = UDim2.new(1, -14, 0, 32)
    footer.Position = UDim2.new(0, 7, 1, -38)
    footer.BackgroundTransparency = 1

    local statusLbl = Instance.new("TextLabel", footer)
    statusLbl.Size = UDim2.new(0.62, 0, 1, 0)
    statusLbl.BackgroundTransparency = 1
    statusLbl.TextColor3 = Color3.fromRGB(115, 235, 160)
    statusLbl.Font = Enum.Font.GothamBold
    statusLbl.TextSize = 9
    statusLbl.TextXAlignment = Enum.TextXAlignment.Left
    statusLbl.TextTruncate = Enum.TextTruncate.AtEnd
    statusLblRef = statusLbl
    updateStatus()

    local checkBtn = Instance.new("TextButton", footer)
    checkBtn.Size = UDim2.new(0.21, -4, 1, 0)
    checkBtn.Position = UDim2.new(0.62, 2, 0, 0)
    checkBtn.BackgroundColor3 = Color3.fromRGB(48, 112, 235)
    checkBtn.Text = "CHECK"
    checkBtn.TextColor3 = Color3.new(1, 1, 1)
    checkBtn.Font = Enum.Font.GothamBold
    checkBtn.TextSize = 10
    Instance.new("UICorner", checkBtn).CornerRadius = UDim.new(0, 8)

    local stopBtn = Instance.new("TextButton", footer)
    stopBtn.Size = UDim2.new(0.17, -2, 1, 0)
    stopBtn.Position = UDim2.new(0.83, 2, 0, 0)
    stopBtn.BackgroundColor3 = Color3.fromRGB(200, 52, 58)
    stopBtn.Text = "TẮT"
    stopBtn.TextColor3 = Color3.new(1, 1, 1)
    stopBtn.Font = Enum.Font.GothamBold
    stopBtn.TextSize = 10
    Instance.new("UICorner", stopBtn).CornerRadius = UDim.new(0, 8)

    local function selectTab(name)
        activeTabName = name
        for k, p in pairs(pages) do p.Visible = (k == name) end
        applyVisuals()
    end

    for _, t in ipairs({
        { "Sea", "Sea Event", 0 },
        { "Dungeon", "Dungeon", 82 },
        { "Fruit", "Fruit", 164 },
        { "Setting", "Setting", 246 },
    }) do
        local b = Instance.new("TextButton", tabBar)
        b.Size = UDim2.new(0, 76, 1, 0)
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

    logoBtn.MouseButton1Click:Connect(function() menu.Visible = not menu.Visible end)
    closeBtn.MouseButton1Click:Connect(function() menu.Visible = false end)
    checkBtn.MouseButton1Click:Connect(function()
        sendWebhook("📊 Check thông số (" .. HUB_NAME .. ")", getStatsText(), 65535, 1)
        checkBtn.Text = "GỬI"
        task.delay(1.2, function() if active and checkBtn.Parent then checkBtn.Text = "CHECK" end end)
    end)
    stopBtn.MouseButton1Click:Connect(stopScript)
end)

-- Moon Phase (chỉ báo khi 7/8 cận Full Moon hoặc 8/8 Full Moon)
-- Chu kỳ chuẩn Blox Fruits (1/8 -> 8/8, trong đó 3/8 = cận Full Moon, 4/8 = Full Moon)
local MOON_MAP_8 = {
    ["9709135895"] = 1, -- 1/8 (Trăng non)
    ["9709139597"] = 2, -- 2/8
    ["9709149052"] = 3, -- 3/8 (Cận Full Moon)
    ["9709149431"] = 4, -- 4/8 (FULL MOON)
    ["9709149680"] = 5, -- 5/8
    ["9709150086"] = 6, -- 6/8
    ["9709150401"] = 7, -- 7/8
    ["9709143733"] = 8, -- 8/8
}

local function getMoonState()
    local sky = Lighting:FindFirstChildOfClass("Sky")
    local id = sky and tostring(sky.MoonTextureId or ""):match("%d+")
    local phase = id and MOON_MAP_8[id] or nil
    local text = phase and (tostring(phase) .. "/8") or "Không rõ"
    return phase, text, (phase == 4), (phase == 3)
end


local lastMoonAlertPhase = nil

task.spawn(function()
    while active do
        task.wait(2)
        local t = Lighting.ClockTime
        local nightNow = (t >= 18 or t < 6)
        if nightNow and not isCurrentlyNight then
            isCurrentlyNight = true
            updateStatus()
            local phase, moonText, isFull, isNearFull = getMoonState()
            if phase and lastMoonAlertPhase ~= phase then
                lastMoonAlertPhase = phase
                if isFull then
                    sendWebhook("🌕 FULL MOON (4/8)!", getStatsText(), 16766720, 2)
                elseif isNearFull then
                    sendWebhook("🌖 Cận Full Moon (3/8)!", "Đêm kế tiếp sẽ là Full Moon (4/8).\n" .. getStatsText(), 15844367, Mode.Island)
                end
            end
        elseif not nightNow and isCurrentlyNight then
            isCurrentlyNight = false
            lastMoonAlertPhase = nil
            updateStatus()
        end
    end
end)

-- Dungeon tracker (chỉ lọc năng lượng đi Dungeon)
local function notifyOutOfEnergy(reason)
    if not active then return end
    local now = os.clock()
    if (now - lastEnergyAlert) < 60 then return end
    lastEnergyAlert = now
    inDungeonSession = false
    updateStatus()
    sendWebhook("⚡ Hết năng lượng Dungeon!", "⚠️ " .. tostring(reason or "Hết năng lượng đi Dungeon") .. "\n" .. getStatsText(), 15105570, Mode.DungeonEnergy)
end

local function updateDungeonFloor(floorNum)
    floorNum = tonumber(floorNum) or 0
    if floorNum <= 0 then return end
    if floorNum == 1 and (not inDungeonSession or currentFloor > 1) then
        dungeonCount += 1; inDungeonSession = true
    elseif not inDungeonSession then
        dungeonCount += 1; inDungeonSession = true
    end
    if floorNum ~= currentFloor then
        currentFloor = floorNum
        updateStatus()
        sendWebhook(string.format("🏰 Dungeon #%d • Màn %d", dungeonCount, currentFloor), getStatsText(), 3447003, Mode.DungeonFloor)
    end
end

local function parseDungeonText(raw)
    if type(raw) ~= "string" or raw == "" then return end
    local lower = string.lower(raw)
    local isDungeonCtx = lower:find("dungeon") or lower:find("raid") or lower:find("hầm ngục") or lower:find("vé") or lower:find("ticket") or lower:find("key")
    local isOutOf = lower:find("0/") or lower:find("= 0") or lower:find("hết") or lower:find("not enough") or lower:find("no ") or lower:find("empty") or lower:find("limit") or lower:find("out of")
    if isDungeonCtx and (lower:find("energy") or lower:find("năng lượng") or lower:find("ticket") or lower:find("vé") or lower:find("charge") or lower:find("lượt")) and isOutOf then
        notifyOutOfEnergy(raw); return
    end
    local f = raw:match("[Ff]loor%s*[:#%-]?%s*(%d+)") or raw:match("[Mm]àn%s*[:#%-]?%s*(%d+)") or raw:match("[Ss]tage%s*[:#%-]?%s*(%d+)") or raw:match("[Ww]ave%s*[:#%-]?%s*(%d+)")
    if f then updateDungeonFloor(tonumber(f)) end
end

local function watchTextObject(obj)
    if not obj or not (obj:IsA("TextLabel") or obj:IsA("TextButton")) then return end
    pcall(function() parseDungeonText(obj.Text) end)
    trackConn(obj:GetPropertyChangedSignal("Text"):Connect(function() if active then parseDungeonText(obj.Text) end end))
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
            elseif (lk:find("dungeon") or lk:find("raid")) and (lk:find("energy") or lk:find("ticket") or lk:find("charge") or lk:find("count")) then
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
    if not active or sentDisconnect or msg == "" then return end
    sentDisconnect = true
    sendWebhook("🔴 Văng game!", "⚠️ " .. tostring(msg) .. "\n" .. getStatsText(), 15158332, Mode.Disconnect)
end))

-- Đảo sự kiện
-- Đảo sự kiện (quét siêu nhanh cả Locations lẫn Map + bắn webhook không chờ)
local ISLANDS = {
    ["mirage island"] = { "🏝️", "Mirage Island", 3447003 },
    ["kitsune island"] = { "🦊", "Kitsune Island", 10181046 },
    ["frozen dimension"] = { "❄️", "Frozen Dimension", 5793266 },
    ["prehistoric island"] = { "🌋", "Prehistoric Island", 15105570 },
}

local function checkIsland(obj)
    if not active or not obj then return end
    local info = ISLANDS[string.lower(obj.Name)]
    if not info then return end
    local now = os.clock()
    if (now - (islandCooldown[obj.Name] or 0)) < 120 then return end
    islandCooldown[obj.Name] = now
    task.spawn(function()
        sendWebhook(info[1] .. " Phát hiện " .. info[2] .. "!", getStatsText(), info[3], Mode.Island)
    end)
end

local function watchIslandFolder(folder)
    if not folder then return end
    for _, v in ipairs(folder:GetChildren()) do
        checkIsland(v)
    end
    trackConn(folder.ChildAdded:Connect(checkIsland))
end

local wo = Workspace:FindFirstChild("_WorldOrigin")
watchIslandFolder(wo and wo:FindFirstChild("Locations"))
watchIslandFolder(Workspace:FindFirstChild("Map"))

-- Dự phòng quét nhanh mỗi 0.35s để bắt đảo vừa load tầm xa (không chờ event)
task.spawn(function()
    while active do
        task.wait(0.35)
        local w = Workspace:FindFirstChild("_WorldOrigin")
        local l = w and w:FindFirstChild("Locations")
        if l then
            for _, v in ipairs(l:GetChildren()) do
                checkIsland(v)
            end
        end
        local m = Workspace:FindFirstChild("Map")
        if m then
            for _, v in ipairs(m:GetChildren()) do
                checkIsland(v)
            end
        end
    end
end)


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
        if not active or not item:IsA("Tool") or not isFruit(item.Name) then return end
        if notifiedHeldFruits[item.Name] then return end
        notifiedHeldFruits[item.Name] = true
        sendWebhook("🍎 Trái trong người: **" .. item.Name .. "**", getStatsText(), 15844367, Mode.FruitHeld)
    end
    for _, item in ipairs(container:GetChildren()) do onAdd(item) end
    trackConn(container.ChildAdded:Connect(onAdd))
    trackConn(container.ChildRemoved:Connect(function(item)
        if item:IsA("Tool") and isFruit(item.Name) then
            task.delay(1, function() if active and not hasFruit(item.Name) then notifiedHeldFruits[item.Name] = nil end end)
        end
    end))
end
local bp = player:FindFirstChild("Backpack")
if bp then watchFruits(bp) end
if player.Character then watchFruits(player.Character) end
trackConn(player.CharacterAdded:Connect(function(c) task.wait(1); watchFruits(c) end))

-- Trái spawn map
trackConn(Workspace.ChildAdded:Connect(function(obj)
    if not active or not obj then return end
    if (obj:IsA("Tool") or obj:IsA("Model")) and isFruit(obj.Name) then
        local now = os.clock()
        if (now - (spawnedFruitCooldown[obj.Name] or 0)) < 15 then return end
        spawnedFruitCooldown[obj.Name] = now
        sendWebhook("🌳 Trái spawn: **" .. obj.Name .. "**", getStatsText(), 5763719, Mode.FruitSpawn)
    end
end))

-- Sea Beast & Terrorshark
local function classifyEnemy(folderName, name)
    local n = string.lower(tostring(name))
    if n:find("terror") or n:find("shark") then return "TS" end
    if folderName == "SeaBeasts" or n:find("beast") then return "SB" end
    return nil
end

local function regEnt(m, kind)
    if not m or not kind then return end
    activeEntities[m] = { kind = kind, seenAt = os.clock() }
    lastSeenKind = kind; lastSeenAt = os.clock()
    local hum = m:FindFirstChildOfClass("Humanoid")
    if hum then
        trackConn(hum.Died:Connect(function()
            if activeEntities[m] then activeEntities[m].removedAt = os.clock() end
            lastSeenKind = kind; lastSeenAt = os.clock()
        end))
    end
    trackConn(m.AncestryChanged:Connect(function(_, p)
        if not p then
            if activeEntities[m] then activeEntities[m].removedAt = os.clock() end
            lastSeenKind = kind; lastSeenAt = os.clock()
        end
    end))
end

for _, folderName in ipairs({ "SeaBeasts", "Enemies" }) do
    local f = Workspace:FindFirstChild(folderName)
    if f then
        for _, m in ipairs(f:GetChildren()) do regEnt(m, classifyEnemy(folderName, m.Name)) end
        trackConn(f.ChildAdded:Connect(function(m) regEnt(m, classifyEnemy(folderName, m.Name)) end))
    end
end

local lastBeli, lastFrag = getDataValue("Beli"), getDataValue("Fragments")
local lastBM, lastFM = math.floor(lastBeli / BELI_STEP), math.floor(lastFrag / FRAG_STEP)

task.spawn(function()
    while active do
        task.wait(0.8)
        local curBeli, curFrag = getDataValue("Beli"), getDataValue("Fragments")
        local dBeli, dFrag = curBeli - lastBeli, curFrag - lastFrag
        if dBeli >= 50000 or dFrag >= 50 then
            local b0, f0 = lastBeli, lastFrag
            task.wait(1.2)
            curBeli, curFrag = getDataValue("Beli"), getDataValue("Fragments")
            dBeli, dFrag = curBeli - b0, curFrag - f0
            local now = os.clock()
            if (now - lastKillReport) >= 3 then
                lastKillReport = now
                local kind, bestTime = nil, 0
                for m, info in pairs(activeEntities) do
                    local tRef = info.removedAt or info.seenAt or 0
                    if (now - tRef) <= 15 and tRef >= bestTime then
                        bestTime = tRef; kind = info.kind
                    end
                end
                if not kind and (now - lastSeenAt) <= 20 then kind = lastSeenKind end
                kind = kind or "SB"

                if kind == "TS" then
                    tsCount += 1; updateStatus()
                    sendWebhook(string.format("🦈 Hạ Terrorshark (#%d)", tsCount), string.format("➕ **+$%s** | **+f%s**\n%s", formatNum(dBeli), formatNum(dFrag), getStatsText()), 15105570, Mode.Kill)
                else
                    sbCount += 1; updateStatus()
                    sendWebhook(string.format("🌊 Hạ Sea Beast (#%d)", sbCount), string.format("➕ **+$%s** | **+f%s**\n%s", formatNum(dBeli), formatNum(dFrag), getStatsText()), 3066993, Mode.Kill)
                end
            end
        end
        lastBeli, lastFrag = curBeli, curFrag
        local bm = math.floor(curBeli / BELI_STEP)
        if bm > lastBM then lastBM = bm; sendWebhook(string.format("💰 Mốc %d Triệu Beli!", bm * 2), getStatsText(), 16766720, Mode.Milestone) end
        local fm = math.floor(curFrag / FRAG_STEP)
        if fm > lastFM then lastFM = fm; sendWebhook(string.format("🟣 Mốc %d Nghìn Fragments!", fm * 4), getStatsText(), 10181046, Mode.Milestone) end
    end
end)
