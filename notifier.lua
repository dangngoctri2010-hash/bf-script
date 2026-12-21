-- Tự động tắt và dọn sạch bản cũ nếu đang chạy (chống chồng chéo)
if getgenv().BF_Notifier_Cleanup then
    pcall(getgenv().BF_Notifier_Cleanup)
    getgenv().BF_Notifier_Cleanup = nil
end

-- Tự động chạy lại mỗi khi Rejoin / Hop Server (queue_on_teleport)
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

local WEBHOOK_URL = "https://discord.com/api/webhooks/1584344686540234905/B13HtJNUj-2TpLHudY0DZ_M2GCDrJoQ_euViUB9I3Qrt6ed4y4va3rzsDfjMan3TwiNt"
local USER_ID = "1319559771761672304" -- Tag cá nhân @tridn0806
local BELI_STEP = 2000000             -- Mốc 2,000,000 Beli (2M)
local FRAG_STEP = 4000                -- Mốc 4,000 Fragments (4k)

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
local notifiedHeldFruits = {} -- Mỗi trái dư trong người chỉ báo 1 lần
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

-- Báo ngay khi vừa execute script (KHÔNG tag)
sendWebhook(
    "🟢 Script đã chạy!",
    "Đã kích hoạt thông báo thành công.\n" .. getStatsText(),
    5763719,
    false
)

-- 0. Báo văng game / mất kết nối / bị Kick (CÓ TAG)
local function notifyDisconnect(reason)
    if not active or sentDisconnect then return end
    sentDisconnect = true
    local detail = (reason and reason ~= "") and reason or "Mất kết nối máy chủ hoặc bị Kick"
    sendWebhook(
        "🔴 Văng game / Mất kết nối!",
        "⚠️ Lý do: **" .. tostring(detail) .. "**\n" .. getStatsText(),
        15158332,
        true
    )
end

trackConn(GuiService.ErrorMessageChanged:Connect(function(msg)
    if msg and msg ~= "" then
        notifyDisconnect(msg)
    end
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

-- Lệnh chat check nhanh / tắt nhanh: !check, /check, !off, /off
trackConn(player.Chatted:Connect(function(msg)
    if not active then return end
    local lowerMsg = string.lower(msg):gsub("^%s+", ""):gsub("%s+$", "")
    if lowerMsg == "!check" or lowerMsg == "/check" then
        sendWebhook("📊 Check thông số (Lệnh chat)", getStatsText(), 65535, false)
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
        sendWebhook("📊 Check thông số (Nút bấm)", getStatsText(), 65535, false)
        checkBtn.Text = string.format("$%s | f%s | SB:%d TS:%d", formatNum(getDataValue("Beli")), formatNum(getDataValue("Fragments")), sbCount, tsCount)
        checkBtn.Size = UDim2.new(0, 250, 0, 34)
        stopBtn.Position = UDim2.new(0, 256, 0, 0)
        frame.Size = UDim2.new(0, 318, 0, 34)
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

-- 1. Đảo sự kiện spawn (CÓ TAG + chống báo đúp 120 giây)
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

-- 2. Trái random / nhận được trái mới / dư trong người (CÓ TAG - mỗi trái dư chỉ báo 1 lần)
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
    if not active or not item or not item:IsA("Tool") or not isFruitName(item.Name) then return end
    local name = item.Name

    if notifiedHeldFruits[name] then return end
    notifiedHeldFruits[name] = true

    local title = isInitialScan and "🍎 Đang có Trái Ác Quỷ trong người (dư / chưa cất)!" or "🍎 Random / Nhận được Trái Ác Quỷ!"
    local note = isInitialScan and "📦 Trạng thái: **Đang nằm trong người / Backpack**\n" or "📦 Trạng thái: **Vừa vào người / Random dư**\n"
    sendWebhook(
        title,
        string.format("🎉 Trái: **%s**\n%s%s", name, note, getStatsText()),
        15844367,
        true
    )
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
    trackConn(container.ChildAdded:Connect(function(item)
        notifyFruitInInventory(item, false)
    end))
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

-- 3. Trái spawn trên map trong Workspace (CÓ TAG)
local function checkSpawnedFruit(obj, isInitialScan)
    if not active or not obj then return end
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
        true
    )
end

for _, child in ipairs(Workspace:GetChildren()) do
    checkSpawnedFruit(child, true)
end
trackConn(Workspace.ChildAdded:Connect(function(child)
    task.wait(0.2)
    checkSpawnedFruit(child, false)
end))

-- 4. Theo dõi sự xuất hiện của SB / TS để gắn nhãn khi nhận thưởng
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
    for _, sb in ipairs(folder:GetChildren()) do
        registerEntity(sb, "SB")
    end
    trackConn(folder.ChildAdded:Connect(function(sb)
        registerEntity(sb, "SB")
    end))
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
    for _, e in ipairs(folder:GetChildren()) do
        checkEnemy(e)
    end
    trackConn(folder.ChildAdded:Connect(checkEnemy))
end

local sbFolder = Workspace:FindFirstChild("SeaBeasts")
if sbFolder then watchSeaBeastsFolder(sbFolder) end

local enemiesFolder = Workspace:FindFirstChild("Enemies")
if enemiesFolder then watchEnemiesFolder(enemiesFolder) end

trackConn(Workspace.ChildAdded:Connect(function(child)
    if child.Name == "SeaBeasts" then
        watchSeaBeastsFolder(child)
    elseif child.Name == "Enemies" then
        watchEnemiesFolder(child)
    end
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

    if latestRemoved > 0 then
        return latestKind
    end
    if hasTS then return "TS" end
    return "SB"
end

-- 5. Kill xong -> đợi cộng đủ thưởng -> tính tiền chính xác rồi mới gửi Discord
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
            if (now - lastKillReport) >= 3 then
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

            lastBeli = curBeli
            lastFrag = curFrag
        else
            lastBeli = curBeli
            lastFrag = curFrag
        end

        -- Mốc 2M Beli & 4k Fragments (KHÔNG tag)
        local curBeliMilestone = math.floor(curBeli / BELI_STEP)
        if curBeliMilestone > lastBeliMilestone then
            lastBeliMilestone = curBeliMilestone
            local mocM = curBeliMilestone * (BELI_STEP / 1000000)
            sendWebhook(
                string.format("💰 Đạt mốc %dM Beli!", mocM),
                getStatsText(),
                16766720,
                false
            )
        end

        local curFragMilestone = math.floor(curFrag / FRAG_STEP)
        if curFragMilestone > lastFragMilestone then
            lastFragMilestone = curFragMilestone
            local mocK = curFragMilestone * (FRAG_STEP / 1000)
            sendWebhook(
                string.format("🟣 Đạt mốc %dk Fragments!", mocK),
                getStatsText(),
                10181046,
                false
            )
        end
    end
end)
