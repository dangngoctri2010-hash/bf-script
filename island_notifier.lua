-- Usagi Hub - Island Notifier Only (v1.0)
-- Theo dõi 4 đảo sự kiện + tự báo Tên/ID đảo mới xuất hiện (<=1500m)
local env = (getgenv and getgenv()) or _G
if env.UH_IslandOnly_Cleanup then
    pcall(env.UH_IslandOnly_Cleanup)
    env.UH_IslandOnly_Cleanup = nil
end

local CFG = {
    HUB_NAME = "Usagi Hub Đảo",
    WEBHOOK_URL = "https://discord.com/api/webhooks/1584344686540234905/B13HtJNUj-2TpLHudY0DZ_M2GCDrJoQ_euViUB9I3Qrt6ed4y4va3rzsDfjMan3TwiNt",
    ROLE_ID = "1584560049454579762",
    TAG_ROLE = true,                      -- true = @Role + dòng ngắn, false = chỉ gửi Embed
    STUDS_PER_METER = 7.3,
    NOTI_MAX_METERS = 1500,               -- Chỉ báo khi cách <= 1500m
    COOLDOWN_SEC = 60.0,
    REPORT_NEW_ISLAND = true,             -- Tự báo khi có đảo mới chưa có trong danh sách
    SEA_PLACE_IDS = {
        [2753915549] = "Sea 1",
        [4442272183] = "Sea 2",
        [7449423635] = "Sea 3",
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
    ISLAND_BAD_WORDS = {
        "skull", "relic", "bone", "magnet", "egg", "shop", "dealer", "npc", "quest", "boat", "fruit", "stock", "drop",
    },
    MAP_SUBFOLDERS = {
        seaevents = true, events = true, islands = true, eventislands = true,
    },
}

local Http = game:GetService("HttpService")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local player = Players.LocalPlayer or Players.PlayerAdded:Wait()

local req = (syn and syn.request) or http_request or request or (http and http.request) or (fluxus and fluxus.request)
if not req then
    warn("[" .. CFG.HUB_NAME .. "] Executor không hỗ trợ HTTP request")
    return
end

local State = {
    active = true,
    conns = {},
    watched = {},
    baseline = {},
    newNotified = {},
    activeIslands = {},
    cooldown = {},
}

local function track(c)
    if c then table.insert(State.conns, c) end
    return c
end

env.UH_IslandOnly_Cleanup = function()
    State.active = false
    for _, c in ipairs(State.conns) do pcall(function() c:Disconnect() end) end
    table.clear(State.conns)
    table.clear(State.watched)
    env.UH_IslandOnly_Cleanup = nil
end

local function studsToM(s)
    return math.floor((tonumber(s) or 0) / CFG.STUDS_PER_METER)
end

local function getSea()
    return CFG.SEA_PLACE_IDS[game.PlaceId] or ("Sea " .. tostring(game.PlaceId))
end

local function getPos(obj)
    if not obj or not obj.Parent then return nil end
    local ok, p = pcall(function()
        if obj:IsA("BasePart") then return obj.Position end
        if obj:IsA("Model") then
            if obj.PrimaryPart then return obj.PrimaryPart.Position end
            local pv = obj:GetPivot().Position
            if pv.Magnitude > 5 then return pv end
        end
        local bp = obj:FindFirstChildWhichIsA("BasePart", true)
        return bp and bp.Position or nil
    end)
    return (ok and p) or nil
end

local function sendWebhook(title, desc, color, shortNote)
    if not State.active then return end
    local shouldTag = CFG.TAG_ROLE and CFG.ROLE_ID ~= ""
    local payload = {
        allowed_mentions = shouldTag and { roles = { CFG.ROLE_ID } } or { parse = {} },
        content = shouldTag and ("<@&" .. CFG.ROLE_ID .. "> " .. (shortNote or title)) or nil,
        embeds = {{
            title = "[" .. getSea() .. "] " .. title,
            description = desc,
            color = color or 3447003,
            footer = { text = CFG.HUB_NAME .. " • " .. player.Name },
            timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
        }}
    }
    task.spawn(function()
        pcall(function()
            req({
                Url = CFG.WEBHOOK_URL,
                Method = "POST",
                Headers = { ["Content-Type"] = "application/json" },
                Body = Http:JSONEncode(payload),
            })
        end)
    end)
end

local function isBadName(name)
    local n = string.lower(tostring(name or "")):gsub("[%s_%-]", "")
    if n == "" then return true end
    for _, bad in ipairs(CFG.ISLAND_BAD_WORDS) do
        if n:find(bad, 1, true) then return true end
    end
    return false
end

local function matchKnownIsland(name)
    local n = string.lower(tostring(name or "")):gsub("[%s_%-]", "")
    if n == "" then return nil end
    if CFG.ISLAND_ALIAS[n] then return CFG.ISLAND_ALIAS[n] end
    if isBadName(n) then return nil end
    if n:find("prehistoric", 1, true) then return "prehistoric" end
    if n:find("mirageisland", 1, true) or n:find("mysticisland", 1, true) then return "mirage" end
    if n:find("kitsuneisland", 1, true) then return "kitsune" end
    if n:find("frozendimension", 1, true) then return "frozen" end
    return nil
end

local function snapshotBaseline()
    table.clear(State.baseline)
    local wo = Workspace:FindFirstChild("_WorldOrigin")
    local locs = wo and wo:FindFirstChild("Locations")
    if locs then
        for _, v in ipairs(locs:GetChildren()) do State.baseline[string.lower(v.Name)] = true end
    end
    local mapF = Workspace:FindFirstChild("Map")
    if mapF then
        for _, v in ipairs(mapF:GetChildren()) do
            State.baseline[string.lower(v.Name)] = true
            if v:IsA("Folder") or v:IsA("Model") then
                local vn = string.lower(v.Name):gsub("[%s_%-]", "")
                if CFG.MAP_SUBFOLDERS[vn] then
                    for _, sub in ipairs(v:GetChildren()) do State.baseline[string.lower(sub.Name)] = true end
                end
            end
        end
    end
end

local function reportNewIsland(obj, source)
    if not CFG.REPORT_NEW_ISLAND or not State.active or not obj or not obj.Parent then return end
    local raw = tostring(obj.Name or "")
    local key = string.lower(raw)
    if State.baseline[key] or State.newNotified[key] or matchKnownIsland(raw) or isBadName(raw) then return end

    local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    local distTxt = ""
    if hrp then
        local p = getPos(obj)
        if p and p.Magnitude > 5 then
            local dm = studsToM((p - hrp.Position).Magnitude)
            if dm > CFG.NOTI_MAX_METERS then return end
            distTxt = string.format("\n📏 Khoảng cách: **%dm**", dm)
        end
    end

    State.newNotified[key] = true
    local idAttr = obj:GetAttribute("IslandId") or obj:GetAttribute("Id") or obj:GetAttribute("ID")
    local idLine = idAttr and ("\n🆔 ID: **" .. tostring(idAttr) .. "**") or ""
    sendWebhook(
        "🆕 Phát hiện đảo mới: " .. raw,
        string.format("👤 Nhân vật: **%s**\n📍 Nguồn: **%s** (`%s`)%s%s", player.Name, tostring(source), obj.ClassName, idLine, distTxt),
        10181046,
        player.Name .. " phát hiện đảo mới " .. raw
    )
end

local function checkObj(obj, source)
    if not State.active or not obj or not obj.Parent then return end
    local key = matchKnownIsland(obj.Name)
    if not key then
        reportNewIsland(obj, source)
        return
    end
    local st = State.activeIslands[key]
    if not st then
        State.activeIslands[key] = { lastSeen = os.clock(), refs = { [obj] = source }, notified = false }
    else
        st.lastSeen = os.clock()
        st.refs[obj] = source
    end
end

local function watchFolder(folder, source)
    if not folder or State.watched[folder] then return end
    State.watched[folder] = true
    local function inspect(c)
        if not State.active or not c then return end
        checkObj(c, source)
        if source == "Map" and (c:IsA("Folder") or c:IsA("Model")) then
            if CFG.MAP_SUBFOLDERS[string.lower(c.Name):gsub("[%s_%-]", "")] then watchFolder(c, "Map") end
        end
    end
    for _, v in ipairs(folder:GetChildren()) do inspect(v) end
    track(folder.ChildAdded:Connect(inspect))
end

local function bindFolders()
    local wo = Workspace:FindFirstChild("_WorldOrigin")
    if wo then
        watchFolder(wo:FindFirstChild("Locations"), "Locations")
        track(wo.ChildAdded:Connect(function(c) if c.Name == "Locations" then watchFolder(c, "Locations") end end))
    end
    watchFolder(Workspace:FindFirstChild("Map"), "Map")
end

snapshotBaseline()
bindFolders()
sendWebhook("🟢 Usagi Hub Đảo đã chạy!", "👤 Nhân vật: **" .. player.Name .. "**\nSẵn sàng báo 4 đảo sự kiện + ID đảo mới (<=1500m).", 5763719, player.Name .. " đã bật báo đảo")

task.spawn(function()
    while State.active do
        task.wait(0.8)
        local now = os.clock()
        local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        for key, st in pairs(State.activeIslands) do
            for ref in pairs(st.refs) do if not ref or not ref.Parent then st.refs[ref] = nil end end
            if (now - st.lastSeen) > 10 or next(st.refs) == nil then
                State.activeIslands[key] = nil
            elseif not st.notified and hrp and (now - (State.cooldown[key] or -999)) >= CFG.COOLDOWN_SEC then
                local bestPos
                for ref in pairs(st.refs) do
                    local p = getPos(ref)
                    if p and p.Magnitude > 5 then bestPos = p; break end
                end
                if bestPos then
                    local dm = studsToM((bestPos - hrp.Position).Magnitude)
                    if dm <= CFG.NOTI_MAX_METERS then
                        st.notified, State.cooldown[key] = true, now
                        local meta = CFG.ISLAND_META[key]
                        sendWebhook(
                            meta.icon .. " Phát hiện " .. meta.label .. "!",
                            string.format("👤 Nhân vật: **%s**\n📏 Khoảng cách: **%dm**", player.Name, dm),
                            meta.color,
                            player.Name .. " phát hiện " .. meta.label
                        )
                    end
                end
            end
        end
    end
end)
