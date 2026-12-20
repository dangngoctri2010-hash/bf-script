-- Tự động tắt và dọn sạch bản cũ nếu đang chạy (chống chồng chéo)
if getgenv().BF_Notifier_Cleanup then
    pcall(getgenv().BF_Notifier_Cleanup)
    getgenv().BF_Notifier_Cleanup = nil
end

local WEBHOOK_URL = "https://discord.com/api/webhooks/1584344686540234905/B13HtJNUj-2TpLHudY0DZ_M2GCDrJoQ_euViUB9I3Qrt6ed4y4va3rzsDfjMan3TwiNt"
local USER_ID = "1319559771761672304" -- Tag @tridn0806
local BELI_STEP = 2000000             -- Mốc 2,000,000 Beli (2M)

local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local player = Players.LocalPlayer

local data = player:WaitForChild("Data")
local beliVal = data:WaitForChild("Beli")
local fragVal = data:WaitForChild("Fragments")

local req = (syn and syn.request) or http_request or request or (http and http.request)
if not req then
    warn("Executor không hỗ trợ gửi HTTP request!")
    return
end

local ISLAND_WATCHLIST = {
    ["mirage island"] = { label = "Mirage Island (Đảo Bí Ẩn)", icon = "🏝️", color = 3447003 },
    ["kitsune island"] = { label = "Kitsune Island (Đảo Hồ Ly)", icon = "🦊", color = 10181046 },
    ["frozen dimension"] = { label = "Frozen Dimension (Đảo Băng / Leviathan)", icon = "❄️", color = 5793266 },
    ["prehistoric island"] = { label = "Prehistoric Island (Đảo Tiền Sử)", icon = "🌋", color = 15105570 },
}

local active = true
local connections = {}
local guiRef = nil
local fruitCooldown = {}
local islandCooldown = {}

local function trackConn(conn)
    if conn then
        table.insert(connections, conn)
    end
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
    local s = tostring(math.floor(n))
    return s:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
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
        "👤 Nhân vật: **%s**\n💰 Beli hiện tại: **$%s**\n🟣 Fragments hiện tại: **f%s**",
        player.Name,
        formatNum(beliVal.Value),
        formatNum(fragVal.Value)
    )
end

-- Lệnh chat check nhanh / tắt nhanh: !check, /check, !off, /off
trackConn(player.Chatted:Connect(function(msg)
    if not active then return end
    local lowerMsg = string.lower(msg):gsub("^%s+", ""):gsub("%s+$", "")
    if lowerMsg == "!check" or lowerMsg == "/check" then
        sendWebhook("📊 Check thủ công", getStatsText(), 65535, false)
    elseif lowerMsg == "!off" or lowerMsg == "/off" then
        stopScript()
    end
end))

-- Nút nổi CHECK & TẮT (ưu tiên gethui -> CoreGui -> PlayerGui cho Delta)
pcall(function()
    local guiParent = (gethui and gethui()) or CoreGui
    local oldGui = guiParent:FindFirstChild("BF_CheckStatsGui")
    if oldGui then oldGui:Destroy() end
    local pg = player:FindFirstChild("PlayerGui")
    if pg then
        local oldInPg = pg:FindFirstChild("BF_CheckStatsGui")
        if oldInPg then oldInPg:Destroy() end
    end

    local gui = Instance.new("ScreenGui")
    gui.Name = "BF_CheckStatsGui"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 999

    local placed = pcall(function() gui.Parent = guiParent end)
    if not placed or not gui.Parent then
        gui.Parent = player:WaitForChild("PlayerGui")
    end
    guiRef = gui

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 178, 0, 34)
    frame.Position = UDim2.new(0.5, -89, 0.15, 0)
    frame.BackgroundTransparency = 1
    frame.Active = true
    frame.Draggable = true
    frame.Parent = gui

    local checkBtn = Instance.new("TextButton")
    checkBtn.Size = UDim2.new(0, 110, 0, 34)
    checkBtn.Position = UDim2.new(0, 0, 0, 0)
    checkBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
    checkBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    checkBtn.TextSize = 12
    checkBtn.Font = Enum.Font.GothamBold
    checkBtn.Text = "📊 CHECK"
    checkBtn.Parent = frame

    local c1 = Instance.new("UICorner")
    c1.CornerRadius = UDim.new(0, 8)
    c1.Parent = checkBtn

    local stopBtn = Instance.new("TextButton")
    stopBtn.Size = UDim2.new(0, 62, 0, 34)
    stopBtn.Position = UDim2.new(0, 116, 0, 0)
    stopBtn.BackgroundColor3 = Color3.fromRGB(185, 45, 45)
    stopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    stopBtn.TextSize = 12
    stopBtn.Font = Enum.Font.GothamBold
    stopBtn.Text = "✖ TẮT"
    stopBtn.Parent = frame

    local c2 = Instance.new("UICorner")
    c2.CornerRadius = UDim.new(0, 8)
    c2.Parent = stopBtn

    checkBtn.MouseButton1Click:Connect(function()
        if not active then return end
        sendWebhook("📊 Check thủ công", getStatsText(), 65535, false)
        checkBtn.Text = string.format("$%s | f%s", formatNum(beliVal.Value), formatNum(fragVal.Value))
        checkBtn.Size = UDim2.new(0, 210, 0, 34)
        stopBtn.Position = UDim2.new(0, 216, 0, 0)
        frame.Size = UDim2.new(0, 278, 0, 34)
        task.delay(3, function()
            if active and checkBtn and checkBtn.Parent then
                checkBtn.Text = "📊 CHECK"
                checkBtn.Size = UDim2.new(0, 110, 0, 34)
                stopBtn.Position = UDim2.new(0, 116, 0, 0)
                frame.Size = UDim2.new(0, 178, 0, 34)
            end
        end)
    end)

    stopBtn.MouseButton1Click:Connect(stopScript)
end)

-- 1. Báo ra đảo sự kiện biển (CÓ TAG + chống báo đúp 120 giây)
local function checkIslandObject(obj, isInitialScan)
    if not active or not obj then return end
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
        true
    )
end

local function watchLocationsFolder(folder)
    for _, loc in ipairs(folder:GetChildren()) do
        checkIslandObject(loc, true)
    end
    trackConn(folder.ChildAdded:Connect(function(loc)
        checkIslandObject(loc, false)
    end))
end

local worldOrigin = Workspace:FindFirstChild("_WorldOrigin")
if worldOrigin then
    local locationsFolder = worldOrigin:FindFirstChild("Locations")
    if locationsFolder then
        watchLocationsFolder(locationsFolder)
    else
        trackConn(worldOrigin.ChildAdded:Connect(function(child)
            if child.Name == "Locations" then
                watchLocationsFolder(child)
            end
        end))
    end
end

-- 2. Báo ra trái ác quỷ mới (CÓ TAG + bắt nhanh)
local function isFruitTool(obj)
    if not obj:IsA("Tool") then return false end
    local name = string.lower(obj.Name)
    return string.find(name, "fruit") ~= nil or string.find(name, "trái") ~= nil
end

local function watchFruitContainer(container)
    if not container then return end
    trackConn(container.ChildAdded:Connect(function(item)
        if not active or not isFruitTool(item) then return end
        local now = os.clock()
        if (now - (fruitCooldown[item.Name] or 0)) < 5 then return end
        fruitCooldown[item.Name] = now

        sendWebhook(
            "🍎 Nhận được Trái Ác Quỷ mới!",
            "🎉 Trái: **" .. item.Name .. "**\n" .. getStatsText(),
            15844367,
            true
        )
    end))
end

watchFruitContainer(player:WaitForChild("Backpack"))
if player.Character then watchFruitContainer(player.Character) end
trackConn(player.CharacterAdded:Connect(function(char)
    task.wait(1)
    if not active then return end
    watchFruitContainer(char)
end))

-- 3. Báo mốc 2M Beli (CÓ TAG)
local lastBeliMilestone = math.floor(beliVal.Value / BELI_STEP)
task.spawn(function()
    while active do
        task.wait(5)
        if not active then break end

        local curBeliMilestone = math.floor(beliVal.Value / BELI_STEP)
        if curBeliMilestone > lastBeliMilestone then
            lastBeliMilestone = curBeliMilestone
            local mocM = curBeliMilestone * (BELI_STEP / 1000000)
            sendWebhook(
                string.format("💰 Đạt mốc %dM Beli!", mocM),
                getStatsText(),
                16766720,
                true
            )
        end
    end
end)
