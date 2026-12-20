-- Nút nổi CHECK & TẮT (hỗ trợ gethui / CoreGui / PlayerGui cho Delta)
local guiParent = (gethui and gethui()) or CoreGui
local okGui, errGui = pcall(function()
    local oldGui = guiParent:FindFirstChild("BF_CheckStatsGui")
    if oldGui then oldGui:Destroy() end
    local oldInPg = player:FindFirstChild("PlayerGui") and player.PlayerGui:FindFirstChild("BF_CheckStatsGui")
    if oldInPg then oldInPg:Destroy() end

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
    frame.Position = UDim2.new(0.5, -89, 0.15, 0) -- Đặt giữa phía trên cho dễ thấy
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
if not okGui then warn("LOI TAO NUT:", errGui) end
