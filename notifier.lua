-- 1. Báo ra đảo sự kiện biển (CÓ TAG + chống spam đúp theo tên đảo)
local islandCooldown = {}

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
