local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local LP=Players.LocalPlayer
local Camera=workspace.CurrentCamera

local ESP={
    Enabled=true,
    Highlight=true,
    Name=true,
    Distance=true,
    Color=Color3.fromRGB(255,0,0),
    NameColor=Color3.fromRGB(255,255,255),
    DistanceColor=Color3.fromRGB(0,255,0)
}

local espObjects={}
local textContainer=nil
local mainGui=nil
local menuFrame=nil
local menuOpen=false
local isDragging=false
local dragStart=nil
local dragStartPos=nil
local button=nil

local function createTextContainer()
    if textContainer then pcall(function() textContainer:Destroy() end) end
    textContainer=Instance.new("ScreenGui")
    textContainer.Name="ESP_Texts"
    textContainer.ResetOnSpawn=false
    textContainer.Parent=LP.PlayerGui
end
createTextContainer()

local function destroyAllESP()
    for player,data in pairs(espObjects) do
        if data and data.folder then
            pcall(function() data.folder:Destroy() end)
        end
    end
    espObjects={}
end

local function createESP(player)
    if player==LP then return end
    if not player.Character then return end
    
    local folder=Instance.new("Folder")
    folder.Name="ESP_Folder"
    folder.Parent=player
    
    local hl=Instance.new("Highlight")
    hl.Name="ESP_Highlight"
    hl.Adornee=player.Character
    hl.FillColor=ESP.Color
    hl.FillTransparency=0.5
    hl.OutlineColor=ESP.Color
    hl.OutlineTransparency=0.2
    hl.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
    hl.Parent=folder
    hl.Enabled=ESP.Enabled and ESP.Highlight
    
    espObjects[player]={folder=folder,hl=hl}
end

local function updateAll()
    for player,data in pairs(espObjects) do
        if data.hl then
            data.hl.Enabled=ESP.Enabled and ESP.Highlight
            data.hl.FillColor=ESP.Color
            data.hl.OutlineColor=ESP.Color
            if player.Character then data.hl.Adornee=player.Character end
        end
    end
    
    if textContainer then
        for _,child in pairs(textContainer:GetChildren()) do
            if child:IsA("TextLabel") then child:Destroy() end
        end
    end
    
    if not ESP.Enabled then return end
    
    for _,player in pairs(Players:GetPlayers()) do
        if player==LP then continue end
        if not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then continue end
        
        local root=player.Character.HumanoidRootPart
        local pos,onScreen=Camera:WorldToViewportPoint(root.Position)
        
        if not onScreen then continue end
        
        if ESP.Name then
            local name=Instance.new("TextLabel")
            name.Size=UDim2.new(0,200,0,30)
            name.Position=UDim2.new(0,pos.X-100,0,pos.Y-60)
            name.BackgroundTransparency=1
            name.Text=player.Name
            name.TextColor3=ESP.NameColor
            name.TextSize=20
            name.Font=Enum.Font.GothamBold
            name.TextStrokeTransparency=0
            name.TextStrokeColor3=Color3.fromRGB(0,0,0)
            name.TextXAlignment=Enum.TextXAlignment.Center
            name.Parent=textContainer
        end
        
        if ESP.Distance then
            local dist=Instance.new("TextLabel")
            dist.Size=UDim2.new(0,100,0,20)
            dist.Position=UDim2.new(0,pos.X-50,0,pos.Y+30)
            dist.BackgroundTransparency=1
            local distance=math.floor((root.Position-Camera.CFrame.Position).Magnitude)
            dist.Text=distance.."m"
            dist.TextColor3=ESP.DistanceColor
            dist.TextSize=14
            dist.Font=Enum.Font.Gotham
            dist.TextStrokeTransparency=0.2
            dist.TextStrokeColor3=Color3.fromRGB(0,0,0)
            dist.TextXAlignment=Enum.TextXAlignment.Center
            dist.Parent=textContainer
        end
    end
end

local function toggleMenu()
    menuOpen = not menuOpen
    if menuFrame then
        menuFrame.Visible = menuOpen
        if menuOpen then
            menuFrame.BackgroundTransparency = 0.1
        else
            menuFrame.BackgroundTransparency = 1
        end
    end
end

local function setupDragging(object)
    object.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            isDragging = true
            dragStart = input.Position
            dragStartPos = object.Position
        end
    end)
    
    object.InputChanged:Connect(function(input)
        if (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) and isDragging then
            local delta = input.Position - dragStart
            local newX = math.clamp(dragStartPos.X.Scale + delta.X / mainGui.AbsoluteSize.X, 0, 1 - object.Size.X.Scale)
            local newY = math.clamp(dragStartPos.Y.Scale + delta.Y / mainGui.AbsoluteSize.Y, 0, 1 - object.Size.Y.Scale)
            object.Position = UDim2.new(newX, 0, newY, 0)
        end
    end)
    
    object.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            isDragging = false
        end
    end)
end

local function createUI()
    if LP.PlayerGui:FindFirstChild("ESP_UI")then 
        pcall(function() LP.PlayerGui.ESP_UI:Destroy() end) 
    end
    
    mainGui=Instance.new("ScreenGui")
    mainGui.Name="ESP_UI"
    mainGui.ResetOnSpawn=false
    mainGui.Parent=LP.PlayerGui
    
    button=Instance.new("TextButton")
    button.Size=UDim2.new(0, 60, 0, 60)
    button.Position=UDim2.new(0, 10, 0, 10)
    button.BackgroundColor3=Color3.fromRGB(30,30,40)
    button.BackgroundTransparency=0.3
    button.BorderSizePixel=0
    button.Text="X"
    button.TextColor3=Color3.fromRGB(255,255,255)
    button.TextSize=30
    button.Font=Enum.Font.GothamBold
    button.Parent=mainGui
    
    local corner=Instance.new("UICorner")
    corner.CornerRadius=UDim.new(1,0)
    corner.Parent=button
    
    setupDragging(button)
    
    button.MouseButton1Click:Connect(function()
        if not isDragging then
            toggleMenu()
        end
    end)
    
    button.TouchTap:Connect(function()
        toggleMenu()
    end)
    
    menuFrame=Instance.new("Frame")
    menuFrame.Name="MenuFrame"
    menuFrame.Size=UDim2.new(0,240,0,290)
    menuFrame.Position=UDim2.new(0.5, -120, 0.3, 0)
    menuFrame.BackgroundColor3=Color3.fromRGB(20,20,30)
    menuFrame.BackgroundTransparency=1
    menuFrame.BorderSizePixel=1
    menuFrame.BorderColor3=Color3.fromRGB(255,255,255)
    menuFrame.Parent=mainGui
    menuFrame.Visible=false
    
    local menuCorner=Instance.new("UICorner")
    menuCorner.CornerRadius=UDim.new(0,8)
    menuCorner.Parent=menuFrame
    
    local menuStroke=Instance.new("UIStroke")
    menuStroke.Thickness=1
    menuStroke.Color=Color3.fromRGB(255,255,255)
    menuStroke.Transparency=0.5
    menuStroke.Parent=menuFrame
    
    local titleText=Instance.new("TextLabel")
    titleText.Size=UDim2.new(1,0,0,30)
    titleText.Position=UDim2.new(0,0,0,-30)
    titleText.BackgroundTransparency=1
    titleText.Text="X_3miTq"
    titleText.TextColor3=Color3.fromRGB(255,255,255)
    titleText.TextSize=20
    titleText.Font=Enum.Font.GothamBold
    titleText.TextStrokeTransparency=0.2
    titleText.TextStrokeColor3=Color3.fromRGB(0,0,0)
    titleText.TextXAlignment=Enum.TextXAlignment.Center
    titleText.Parent=menuFrame
    
    local titleBar=Instance.new("Frame")
    titleBar.Size=UDim2.new(1,0,0,40)
    titleBar.Position=UDim2.new(0,0,0,0)
    titleBar.BackgroundColor3=Color3.fromRGB(40,40,60)
    titleBar.BackgroundTransparency=0.5
    titleBar.Parent=menuFrame
    
    local titleCorner=Instance.new("UICorner")
    titleCorner.CornerRadius=UDim.new(0,8)
    titleCorner.Parent=titleBar
    
    local dragLabel=Instance.new("TextLabel")
    dragLabel.Size=UDim2.new(0.7,0,1,0)
    dragLabel.Position=UDim2.new(0.05,0,0,0)
    dragLabel.BackgroundTransparency=1
    dragLabel.Text="☰ MENU"
    dragLabel.TextColor3=Color3.fromRGB(200,200,200)
    dragLabel.TextSize=16
    dragLabel.Font=Enum.Font.Gotham
    dragLabel.TextXAlignment=Enum.TextXAlignment.Left
    dragLabel.Parent=titleBar
    
    local closeBtn=Instance.new("TextButton")
    closeBtn.Size=UDim2.new(0,30,0,30)
    closeBtn.Position=UDim2.new(0.9,0,0.05,0)
    closeBtn.BackgroundTransparency=1
    closeBtn.Text="✕"
    closeBtn.TextColor3=Color3.fromRGB(255,100,100)
    closeBtn.TextSize=20
    closeBtn.Font=Enum.Font.GothamBold
    closeBtn.Parent=titleBar
    
    closeBtn.MouseButton1Click:Connect(function()
        menuOpen=false
        menuFrame.Visible=false
        menuFrame.BackgroundTransparency=1
    end)
    
    closeBtn.TouchTap:Connect(function()
        menuOpen=false
        menuFrame.Visible=false
        menuFrame.BackgroundTransparency=1
    end)
    
    setupDragging(titleBar)
    
    local function createToggle(label,posY,get,set)
        local lbl=Instance.new("TextLabel")
        lbl.Size=UDim2.new(0.7,0,0,30)
        lbl.Position=UDim2.new(0,10,0,posY)
        lbl.BackgroundTransparency=1
        lbl.Text=label
        lbl.TextColor3=Color3.fromRGB(200,200,200)
        lbl.TextSize=14
        lbl.Font=Enum.Font.Gotham
        lbl.TextXAlignment=Enum.TextXAlignment.Left
        lbl.Parent=menuFrame
        
        local btn=Instance.new("TextButton")
        btn.Size=UDim2.new(0,50,0,25)
        btn.Position=UDim2.new(0.7,0,0,posY+2)
        btn.BackgroundColor3=get()and Color3.fromRGB(0,200,0)or Color3.fromRGB(200,0,0)
        btn.Text=get()and"ON"or"OFF"
        btn.TextColor3=Color3.fromRGB(255,255,255)
        btn.TextSize=12
        btn.Font=Enum.Font.GothamBold
        btn.Parent=menuFrame
        local cr=Instance.new("UICorner")
        cr.CornerRadius=UDim.new(0,4)
        cr.Parent=btn
        
        btn.MouseButton1Click:Connect(function()
            set(not get())
            btn.BackgroundColor3=get()and Color3.fromRGB(0,200,0)or Color3.fromRGB(200,0,0)
            btn.Text=get()and"ON"or"OFF"
            updateAll()
        end)
    end
    
    createToggle("ESP Enabled",50,function()return ESP.Enabled end,function(v)ESP.Enabled=v end)
    createToggle("Highlight",85,function()return ESP.Highlight end,function(v)ESP.Highlight=v end)
    createToggle("Name ESP",120,function()return ESP.Name end,function(v)ESP.Name=v end)
    createToggle("Distance ESP",155,function()return ESP.Distance end,function(v)ESP.Distance=v end)
    
    local colorBtn=Instance.new("TextButton")
    colorBtn.Size=UDim2.new(0.8,0,0,30)
    colorBtn.Position=UDim2.new(0.1,0,0,200)
    colorBtn.BackgroundColor3=ESP.Color
    colorBtn.Text="Color: RED"
    colorBtn.TextColor3=Color3.fromRGB(255,255,255)
    colorBtn.TextSize=13
    colorBtn.Font=Enum.Font.Gotham
    colorBtn.Parent=menuFrame
    local cr=Instance.new("UICorner")
    cr.CornerRadius=UDim.new(0,4)
    cr.Parent=colorBtn
    
    local colors={Color3.fromRGB(255,0,0),Color3.fromRGB(0,255,0),Color3.fromRGB(0,0,255),Color3.fromRGB(255,255,0),Color3.fromRGB(255,0,255),Color3.fromRGB(0,255,255)}
    local colorNames={"RED","GREEN","BLUE","YELLOW","PURPLE","CYAN"}
    local colorIndex=1
    
    colorBtn.MouseButton1Click:Connect(function()
        colorIndex=colorIndex%#colors+1 
        ESP.Color=colors[colorIndex]
        colorBtn.BackgroundColor3=ESP.Color 
        colorBtn.Text="Color: "..colorNames[colorIndex]
        updateAll()
    end)
end

local function refreshESP()
    destroyAllESP()
    for _,player in pairs(Players:GetPlayers()) do
        if player~=LP and player.Character then
            createESP(player)
        end
    end
    updateAll()
end

Players.PlayerAdded:Connect(function(player)
    if player~=LP then
        player.CharacterAdded:Connect(function()
            task.wait(0.5)
            refreshESP()
        end)
    end
end)

Players.PlayerRemoving:Connect(function(player)
    if espObjects[player] then
        pcall(function() espObjects[player].folder:Destroy() end)
        espObjects[player]=nil
    end
end)

for _,player in pairs(Players:GetPlayers()) do
    if player~=LP then
        player.CharacterAdded:Connect(function()
            task.wait(0.5)
            refreshESP()
        end)
    end
end

RunService.Heartbeat:Connect(function()
    updateAll()
end)

task.wait(1)
createUI()
refreshESP()
