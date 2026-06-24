local Settings = {
    Aimbot = {
        Enabled = true,
        FOV = 200,
        Smoothness = 0.8,  -- 0.8 = ОЧЕНЬ БЫСТРО, 1 = МГНОВЕННО
        AimPart = "Head",
        TeamCheck = false,
        Prediction = false,
        VisibleCheck = false,
        Wallbang = false,
    },
    Visuals = {
        ShowFOV = true,
    }
}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

local Aiming = false
local CurrentTarget = nil
local ScriptEnabled = true
local ScreenGui = nil
local MainFrame = nil
local CircleButton = nil
local FOVCircle = nil
local FOVText = nil
local FOVOverlay = nil

-- СОЗДАНИЕ FOV КРУГА
local function CreateFOVCircle()
    if FOVOverlay then return end
    
    FOVOverlay = Instance.new("ScreenGui")
    FOVOverlay.Name = "FOV_Overlay"
    FOVOverlay.ResetOnSpawn = false
    FOVOverlay.Parent = LocalPlayer.PlayerGui
    
    FOVCircle = Instance.new("ImageLabel")
    FOVCircle.Size = UDim2.new(0, Settings.Aimbot.FOV * 2, 0, Settings.Aimbot.FOV * 2)
    FOVCircle.Position = UDim2.new(0.5, 0, 0.5, 0)
    FOVCircle.AnchorPoint = Vector2.new(0.5, 0.5)
    FOVCircle.BackgroundTransparency = 1
    FOVCircle.Image = "rbxassetid://6023423586"
    FOVCircle.ImageColor3 = Color3.fromRGB(0, 200, 255)
    FOVCircle.ImageTransparency = 0.75
    FOVCircle.ZIndex = 0
    FOVCircle.Visible = Settings.Visuals.ShowFOV
    FOVCircle.Parent = FOVOverlay
    
    FOVText = Instance.new("TextLabel")
    FOVText.Size = UDim2.new(0, 60, 0, 20)
    FOVText.Position = UDim2.new(0.5, -30, 0.5, Settings.Aimbot.FOV + 15)
    FOVText.AnchorPoint = Vector2.new(0.5, 0)
    FOVText.BackgroundTransparency = 1
    FOVText.Text = "FOV: " .. Settings.Aimbot.FOV
    FOVText.TextColor3 = Color3.fromRGB(0, 200, 255)
    FOVText.TextSize = 14
    FOVText.Font = Enum.Font.SourceSansBold
    FOVText.Visible = Settings.Visuals.ShowFOV
    FOVText.Parent = FOVOverlay
    
    -- Прицел
    local Crosshair = Instance.new("Frame")
    Crosshair.Size = UDim2.new(0, 2, 0, 20)
    Crosshair.Position = UDim2.new(0.5, -1, 0.5, -10)
    Crosshair.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
    Crosshair.BackgroundTransparency = 0.5
    Crosshair.Parent = FOVOverlay
    
    local Crosshair2 = Instance.new("Frame")
    Crosshair2.Size = UDim2.new(0, 20, 0, 2)
    Crosshair2.Position = UDim2.new(0.5, -10, 0.5, -1)
    Crosshair2.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
    Crosshair2.BackgroundTransparency = 0.5
    Crosshair2.Parent = FOVOverlay
end

-- ОБНОВЛЕНИЕ FOV
local function UpdateFOVCircle()
    if FOVCircle then
        FOVCircle.Size = UDim2.new(0, Settings.Aimbot.FOV * 2, 0, Settings.Aimbot.FOV * 2)
    end
    if FOVText then
        FOVText.Text = "FOV: " .. Settings.Aimbot.FOV
        FOVText.Position = UDim2.new(0.5, 0, 0.5, Settings.Aimbot.FOV + 15)
    end
end

-- СОЗДАНИЕ МЕНЮ
local function CreateMenu()
    ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "AXZ"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.Parent = LocalPlayer.PlayerGui
    
    CircleButton = Instance.new("TextButton")
    CircleButton.Size = UDim2.new(0, 55, 0, 55)
    CircleButton.Position = UDim2.new(0.02, 0, 0.02, 0)
    CircleButton.BackgroundColor3 = Color3.fromRGB(0, 200, 255)
    CircleButton.BackgroundTransparency = 0.2
    CircleButton.BorderSizePixel = 2
    CircleButton.BorderColor3 = Color3.fromRGB(0, 200, 255)
    CircleButton.Text = "AXZ"
    CircleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    CircleButton.TextSize = 16
    CircleButton.Font = Enum.Font.SourceSansBold
    CircleButton.Visible = false
    CircleButton.Parent = ScreenGui
    
    local cCorner = Instance.new("UICorner")
    cCorner.CornerRadius = UDim.new(0.5, 0)
    cCorner.Parent = CircleButton
    
    MainFrame = Instance.new("Frame")
    MainFrame.Size = UDim2.new(0, 350, 0, 420)
    MainFrame.Position = UDim2.new(0.5, -175, 0.5, -210)
    MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 30)
    MainFrame.BackgroundTransparency = 0.1
    MainFrame.BorderSizePixel = 2
    MainFrame.BorderColor3 = Color3.fromRGB(0, 200, 255)
    MainFrame.Active = true
    MainFrame.Draggable = true
    MainFrame.Parent = ScreenGui
    
    local mCorner = Instance.new("UICorner")
    mCorner.CornerRadius = UDim.new(0, 10)
    mCorner.Parent = MainFrame
    
    -- Заголовок
    local Title = Instance.new("Frame")
    Title.Size = UDim2.new(1, 0, 0, 40)
    Title.BackgroundColor3 = Color3.fromRGB(0, 200, 255)
    Title.BackgroundTransparency = 0.2
    Title.Parent = MainFrame
    
    local titleText = Instance.new("TextLabel")
    titleText.Size = UDim2.new(0.6, 0, 1, 0)
    titleText.Position = UDim2.new(0, 10, 0, 0)
    titleText.BackgroundTransparency = 1
    titleText.Text = "⚡ AXZ | V3"
    titleText.TextColor3 = Color3.fromRGB(255, 255, 255)
    titleText.TextSize = 18
    titleText.Font = Enum.Font.SourceSansBold
    titleText.TextXAlignment = Enum.TextXAlignment.Left
    titleText.Parent = Title
    
    -- Кнопка закрыть
    local CloseBtn = Instance.new("TextButton")
    CloseBtn.Size = UDim2.new(0, 30, 0, 30)
    CloseBtn.Position = UDim2.new(1, -40, 0, 5)
    CloseBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
    CloseBtn.BackgroundTransparency = 0.3
    CloseBtn.Text = "✕"
    CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    CloseBtn.TextSize = 16
    CloseBtn.Font = Enum.Font.SourceSansBold
    CloseBtn.Parent = Title
    
    local cBtnCorner = Instance.new("UICorner")
    cBtnCorner.CornerRadius = UDim.new(0.5, 0)
    cBtnCorner.Parent = CloseBtn
    
    CloseBtn.MouseButton1Click:Connect(function()
        MainFrame.Visible = false
        CircleButton.Visible = true
    end)
    
    CircleButton.MouseButton1Click:Connect(function()
        CircleButton.Visible = false
        MainFrame.Visible = true
    end)
    
    -- Контейнер
    local container = Instance.new("ScrollingFrame")
    container.Size = UDim2.new(1, 0, 1, -80)
    container.Position = UDim2.new(0, 0, 0, 45)
    container.BackgroundTransparency = 1
    container.CanvasSize = UDim2.new(0, 0, 0, 500)
    container.ScrollBarThickness = 5
    container.Parent = MainFrame
    
    -- Функция создания переключателя
    local function CreateToggle(parent, label, y, getVal, setVal)
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, -20, 0, 30)
        row.Position = UDim2.new(0, 10, 0, y)
        row.BackgroundTransparency = 1
        row.Parent = parent
        
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(0.6, 0, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = label
        lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
        lbl.TextSize = 14
        lbl.Font = Enum.Font.SourceSans
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = row
        
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 55, 0, 25)
        btn.Position = UDim2.new(0.7, 0, 0.5, -12)
        btn.BackgroundColor3 = getVal() and Color3.fromRGB(0, 255, 100) or Color3.fromRGB(255, 50, 50)
        btn.BackgroundTransparency = 0.2
        btn.Text = getVal() and "ON" or "OFF"
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.TextSize = 12
        btn.Font = Enum.Font.SourceSansBold
        btn.Parent = row
        
        local btnCorner = Instance.new("UICorner")
        btnCorner.CornerRadius = UDim.new(0, 4)
        btnCorner.Parent = btn
        
        btn.MouseButton1Click:Connect(function()
            setVal(not getVal())
            btn.BackgroundColor3 = getVal() and Color3.fromRGB(0, 255, 100) or Color3.fromRGB(255, 50, 50)
            btn.Text = getVal() and "ON" or "OFF"
            
            -- Обновляем видимость FOV
            if label == "Show FOV" then
                if FOVCircle then FOVCircle.Visible = getVal() end
                if FOVText then FOVText.Visible = getVal() end
            end
        end)
    end
    
    -- Функция слайдера FOV
    local function CreateFOVSlider(parent, y)
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, -20, 0, 40)
        row.Position = UDim2.new(0, 10, 0, y)
        row.BackgroundTransparency = 1
        row.Parent = parent
        
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(0.4, 0, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = "FOV: " .. Settings.Aimbot.FOV
        lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
        lbl.TextSize = 14
        lbl.Font = Enum.Font.SourceSans
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = row
        
        local minus = Instance.new("TextButton")
        minus.Size = UDim2.new(0, 35, 0, 30)
        minus.Position = UDim2.new(0.45, 0, 0.5, -15)
        minus.BackgroundColor3 = Color3.fromRGB(0, 200, 255)
        minus.BackgroundTransparency = 0.3
        minus.Text = "−"
        minus.TextColor3 = Color3.fromRGB(255, 255, 255)
        minus.TextSize = 22
        minus.Font = Enum.Font.SourceSansBold
        minus.Parent = row
        
        local val = Instance.new("TextLabel")
        val.Size = UDim2.new(0, 50, 1, 0)
        val.Position = UDim2.new(0.55, 0, 0, 0)
        val.BackgroundTransparency = 1
        val.Text = tostring(Settings.Aimbot.FOV)
        val.TextColor3 = Color3.fromRGB(0, 200, 255)
        val.TextSize = 18
        val.Font = Enum.Font.SourceSansBold
        val.Parent = row
        
        local plus = Instance.new("TextButton")
        plus.Size = UDim2.new(0, 35, 0, 30)
        plus.Position = UDim2.new(0.7, 0, 0.5, -15)
        plus.BackgroundColor3 = Color3.fromRGB(0, 200, 255)
        plus.BackgroundTransparency = 0.3
        plus.Text = "+"
        plus.TextColor3 = Color3.fromRGB(255, 255, 255)
        plus.TextSize = 22
        plus.Font = Enum.Font.SourceSansBold
        plus.Parent = row
        
        minus.MouseButton1Click:Connect(function()
            if Settings.Aimbot.FOV > 30 then
                Settings.Aimbot.FOV = Settings.Aimbot.FOV - 10
                lbl.Text = "FOV: " .. Settings.Aimbot.FOV
                val.Text = tostring(Settings.Aimbot.FOV)
                UpdateFOVCircle()
            end
        end)
        
        plus.MouseButton1Click:Connect(function()
            if Settings.Aimbot.FOV < 500 then
                Settings.Aimbot.FOV = Settings.Aimbot.FOV + 10
                lbl.Text = "FOV: " .. Settings.Aimbot.FOV
                val.Text = tostring(Settings.Aimbot.FOV)
                UpdateFOVCircle()
            end
        end)
    end
    
    -- НАСТРОЙКИ
    local y = 5
    CreateToggle(container, "Aimbot", y, function() return Settings.Aimbot.Enabled end, function(v) Settings.Aimbot.Enabled = v end)
    y = y + 35
    CreateToggle(container, "Team Check", y, function() return Settings.Aimbot.TeamCheck end, function(v) Settings.Aimbot.TeamCheck = v end)
    y = y + 35
    CreateToggle(container, "Prediction", y, function() return Settings.Aimbot.Prediction end, function(v) Settings.Aimbot.Prediction = v end)
    y = y + 35
    CreateToggle(container, "Visible Check", y, function() return Settings.Aimbot.VisibleCheck end, function(v) Settings.Aimbot.VisibleCheck = v end)
    y = y + 35
    CreateToggle(container, "Wallbang", y, function() return Settings.Aimbot.Wallbang end, function(v) Settings.Aimbot.Wallbang = v end)
    y = y + 35
    CreateToggle(container, "Show FOV", y, function() return Settings.Visuals.ShowFOV end, function(v) 
        Settings.Visuals.ShowFOV = v
        if FOVCircle then FOVCircle.Visible = v end
        if FOVText then FOVText.Visible = v end
    end)
    y = y + 35
    
    -- Слайдер FOV
    CreateFOVSlider(container, y)
    y = y + 50
    
    -- Слайдер Smoothness
    local smoothRow = Instance.new("Frame")
    smoothRow.Size = UDim2.new(1, -20, 0, 40)
    smoothRow.Position = UDim2.new(0, 10, 0, y)
    smoothRow.BackgroundTransparency = 1
    smoothRow.Parent = container
    
    local smoothLbl = Instance.new("TextLabel")
    smoothLbl.Size = UDim2.new(0.4, 0, 1, 0)
    smoothLbl.BackgroundTransparency = 1
    smoothLbl.Text = "Speed: " .. math.floor(Settings.Aimbot.Smoothness * 100) .. "%"
    smoothLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    smoothLbl.TextSize = 14
    smoothLbl.Font = Enum.Font.SourceSans
    smoothLbl.TextXAlignment = Enum.TextXAlignment.Left
    smoothLbl.Parent = smoothRow
    
    local smoothMinus = Instance.new("TextButton")
    smoothMinus.Size = UDim2.new(0, 35, 0, 30)
    smoothMinus.Position = UDim2.new(0.45, 0, 0.5, -15)
    smoothMinus.BackgroundColor3 = Color3.fromRGB(0, 200, 255)
    smoothMinus.BackgroundTransparency = 0.3
    smoothMinus.Text = "−"
    smoothMinus.TextColor3 = Color3.fromRGB(255, 255, 255)
    smoothMinus.TextSize = 22
    smoothMinus.Font = Enum.Font.SourceSansBold
    smoothMinus.Parent = smoothRow
    
    local smoothVal = Instance.new("TextLabel")
    smoothVal.Size = UDim2.new(0, 50, 1, 0)
    smoothVal.Position = UDim2.new(0.55, 0, 0, 0)
    smoothVal.BackgroundTransparency = 1
    smoothVal.Text = math.floor(Settings.Aimbot.Smoothness * 100) .. "%"
    smoothVal.TextColor3 = Color3.fromRGB(0, 200, 255)
    smoothVal.TextSize = 18
    smoothVal.Font = Enum.Font.SourceSansBold
    smoothVal.Parent = smoothRow
    
    local smoothPlus = Instance.new("TextButton")
    smoothPlus.Size = UDim2.new(0, 35, 0, 30)
    smoothPlus.Position = UDim2.new(0.7, 0, 0.5, -15)
    smoothPlus.BackgroundColor3 = Color3.fromRGB(0, 200, 255)
    smoothPlus.BackgroundTransparency = 0.3
    smoothPlus.Text = "+"
    smoothPlus.TextColor3 = Color3.fromRGB(255, 255, 255)
    smoothPlus.TextSize = 22
    smoothPlus.Font = Enum.Font.SourceSansBold
    smoothPlus.Parent = smoothRow
    
    smoothMinus.MouseButton1Click:Connect(function()
        if Settings.Aimbot.Smoothness > 0.1 then
            Settings.Aimbot.Smoothness = math.floor((Settings.Aimbot.Smoothness - 0.1) * 10) / 10
            smoothLbl.Text = "Speed: " .. math.floor(Settings.Aimbot.Smoothness * 100) .. "%"
            smoothVal.Text = math.floor(Settings.Aimbot.Smoothness * 100) .. "%"
        end
    end)
    
    smoothPlus.MouseButton1Click:Connect(function()
        if Settings.Aimbot.Smoothness < 1 then
            Settings.Aimbot.Smoothness = math.floor((Settings.Aimbot.Smoothness + 0.1) * 10) / 10
            smoothLbl.Text = "Speed: " .. math.floor(Settings.Aimbot.Smoothness * 100) .. "%"
            smoothVal.Text = math.floor(Settings.Aimbot.Smoothness * 100) .. "%"
        end
    end)
    
    y = y + 50
    
    -- Кнопка сброса
    local resetBtn = Instance.new("TextButton")
    resetBtn.Size = UDim2.new(0.4, -10, 0, 35)
    resetBtn.Position = UDim2.new(0.05, 0, 0, y)
    resetBtn.BackgroundColor3 = Color3.fromRGB(255, 200, 50)
    resetBtn.BackgroundTransparency = 0.3
    resetBtn.Text = "🔄 RESET"
    resetBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    resetBtn.TextSize = 14
    resetBtn.Font = Enum.Font.SourceSansBold
    resetBtn.Parent = container
    
    local resetCorner = Instance.new("UICorner")
    resetCorner.CornerRadius = UDim.new(0, 4)
    resetCorner.Parent = resetBtn
    
    resetBtn.MouseButton1Click:Connect(function()
        Settings.Aimbot.FOV = 200
        Settings.Aimbot.Smoothness = 0.8
        Settings.Aimbot.Enabled = true
        Settings.Aimbot.TeamCheck = false
        Settings.Aimbot.Prediction = false
        Settings.Aimbot.VisibleCheck = false
        Settings.Aimbot.Wallbang = false
        Settings.Visuals.ShowFOV = true
        UpdateFOVCircle()
        if FOVCircle then FOVCircle.Visible = true end
        if FOVText then FOVText.Visible = true end
        print("🔄 Settings Reset")
    end)
    
    -- Нижняя панель
    local bottom = Instance.new("Frame")
    bottom.Size = UDim2.new(1, 0, 0, 35)
    bottom.Position = UDim2.new(0, 0, 1, -35)
    bottom.BackgroundColor3 = Color3.fromRGB(0, 200, 255)
    bottom.BackgroundTransparency = 0.15
    bottom.Parent = MainFrame
    
    local bottomCorner = Instance.new("UICorner")
    bottomCorner.CornerRadius = UDim.new(0, 10)
    bottomCorner.Parent = bottom
    
    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1, 0, 1, 0)
    status.BackgroundTransparency = 1
    status.Text = "🎯 Q - Aim | H - Hide | X - Disable"
    status.TextColor3 = Color3.fromRGB(255, 255, 255)
    status.TextSize = 12
    status.Font = Enum.Font.SourceSans
    status.Parent = bottom
    
    -- Горячие клавиши
    UserInputService.InputBegan:Connect(function(input)
        if input.KeyCode == Enum.KeyCode.H then
            if MainFrame.Visible then
                MainFrame.Visible = false
                CircleButton.Visible = true
            else
                CircleButton.Visible = false
                MainFrame.Visible = true
            end
        end
        if input.KeyCode == Enum.KeyCode.X then
            ScriptEnabled = not ScriptEnabled
            if not ScriptEnabled then
                MainFrame.Visible = false
                CircleButton.Visible = false
                Aiming = false
                CurrentTarget = nil
                if FOVCircle then FOVCircle.Visible = false end
                if FOVText then FOVText.Visible = false end
                print("❌ Script OFF")
            else
                print("✅ Script ON")
                CircleButton.Visible = false
                MainFrame.Visible = true
                if FOVCircle then FOVCircle.Visible = Settings.Visuals.ShowFOV end
                if FOVText then FOVText.Visible = Settings.Visuals.ShowFOV end
            end
        end
        if input.KeyCode == Enum.KeyCode.Q and Settings.Aimbot.Enabled and ScriptEnabled then
            Aiming = true
        end
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        if input.KeyCode == Enum.KeyCode.Q then
            Aiming = false
            CurrentTarget = nil
        end
    end)
end

-- ПОИСК ЦЕЛИ
local function GetClosestPlayer()
    if not Settings.Aimbot.Enabled or not ScriptEnabled then return nil end
    
    local closest = nil
    local shortestDist = Settings.Aimbot.FOV
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    
    for _, player in pairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        if not player.Character then continue end
        
        local humanoid = player.Character:FindFirstChild("Humanoid")
        if not humanoid or humanoid.Health <= 0 then continue end
        
        if Settings.Aimbot.TeamCheck and player.Team == LocalPlayer.Team then continue end
        
        local part = player.Character:FindFirstChild("Head")
        if not part then
            part = player.Character:FindFirstChild("HumanoidRootPart")
        end
        if not part then continue end
        
        local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
        if not onScreen then continue end
        
        if Settings.Aimbot.VisibleCheck and not Settings.Aimbot.Wallbang then
            local ray = Ray.new(Camera.CFrame.Position, (part.Position - Camera.CFrame.Position).Unit * 1000)
            local hit = workspace:FindPartOnRayWithIgnoreList(ray, {LocalPlayer.Character, Camera})
            if hit and not hit:IsDescendantOf(player.Character) then continue end
        end
        
        local distance = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
        if distance < shortestDist then
            shortestDist = distance
            closest = player
        end
    end
    return closest
end

-- ОСНОВНОЙ ЦИКЛ
RunService.RenderStepped:Connect(function()
    if not Settings.Aimbot.Enabled or not ScriptEnabled then 
        if CurrentTarget then CurrentTarget = nil end
        return 
    end
    if not Aiming then 
        if CurrentTarget then CurrentTarget = nil end
        return 
    end
    
    if not CurrentTarget then
        CurrentTarget = GetClosestPlayer()
        return
    end
    
    if not CurrentTarget.Character then
        CurrentTarget = nil
        return
    end
    
    local humanoid = CurrentTarget.Character:FindFirstChild("Humanoid")
    if not humanoid or humanoid.Health <= 0 then
        CurrentTarget = nil
        return
    end
    
    local targetPart = CurrentTarget.Character:FindFirstChild("Head")
    if not targetPart then
        targetPart = CurrentTarget.Character:FindFirstChild("HumanoidRootPart")
    end
    if not targetPart then
        CurrentTarget = nil
        return
    end
    
    local targetPos = targetPart.Position
    local cameraPos = Camera.CFrame.Position
    local lookVector = (targetPos - cameraPos).Unit
    local newCFrame = CFrame.lookAt(cameraPos, cameraPos + lookVector)
    
    -- БЫСТРОЕ НАВЕДЕНИЕ (0.8 = ОЧЕНЬ БЫСТРО)
    local smooth = Settings.Aimbot.Smoothness
    if smooth < 1 then
        Camera.CFrame = Camera.CFrame:Lerp(newCFrame, smooth)
    else
        Camera.CFrame = newCFrame
    end
end)

-- ЗАПУСК
CreateFOVCircle()
CreateMenu()

print("⚡ AXZ | V3 LOADED")
print("🎯 Q - Aim (БЫСТРОЕ наведение в голову)")
print("🔒 H - Hide/Show Menu")
print("❌ X - Disable/Enable Script")
print("📊 FOV круг меняется при изменении FOV")
print("⚡ Speed - регулирует скорость наведения")

return {
    Settings = Settings,
    UpdateFOV = UpdateFOVCircle,
    ToggleScript = function()
        ScriptEnabled = not ScriptEnabled
        print(ScriptEnabled and "✅ ON" or "❌ OFF")
    end,
}
