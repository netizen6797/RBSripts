-- Ninja Civilization Cheat Menu v8
-- ESP + Auto Farm + Aimbot (только противники + лимит дистанции)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local State = {
    ESP = false,
    AutoFarm = false,
    Aimbot = false,
    AimPart = "Head",
    FOV = 250,
    AimDistance = 150,
    ESPColor = Color3.fromRGB(0, 170, 255),
}

local ESP_Objects = {}
local AutoFarmConnection = nil
local AimbotConnection = nil

local playerGui = LocalPlayer:WaitForChild("PlayerGui")
local oldGui = playerGui:FindFirstChild("NinjaCheatMenu")
if oldGui then oldGui:Destroy() end

-- ==================== HELPERS ====================
local function Corner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 6)
    c.Parent = obj
    return c
end

local function Stroke(obj, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color or Color3.fromRGB(255, 255, 255)
    s.Thickness = thickness or 1
    s.Parent = obj
    return s
end

local function MakeDraggable(frame, dragArea, onClick, exclude)
    local dragging = false
    local dragInput = nil
    local dragStart = nil
    local startPos = nil
    local moved = false

    dragArea.InputBegan:Connect(function(input)
        if exclude and input.Target then
            for _, ex in ipairs(exclude) do
                if input.Target == ex or (input.Target and input.Target:IsDescendantOf(ex)) then
                    return
                end
            end
        end
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            moved = false
            dragStart = input.Position
            startPos = frame.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    if not moved and onClick then
                        onClick()
                    end
                end
            end)
        end
    end)

    dragArea.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            if math.abs(delta.X) > 6 or math.abs(delta.Y) > 6 then
                moved = true
            end
            frame.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)
end

local function GetAge(player)
    local age = player:GetAttribute("Age")
    if age then return tostring(age) end
    if player.Character then
        age = player.Character:GetAttribute("Age")
        if age then return tostring(age) end
    end
    return "?"
end

-- Нейтральные цвета команды, чтобы не считать всех тиммейтами
local neutralTeamColors = {
    [BrickColor.new("Medium stone grey")] = true,
    [BrickColor.new("White")] = true,
    [BrickColor.new("Light stone grey")] = true,
    [BrickColor.new("Institutional white")] = true,
}

local function IsTeammate(player)
    if player == LocalPlayer then return true end

    -- Team объект
    if player.Team ~= nil and LocalPlayer.Team ~= nil then
        if player.Team == LocalPlayer.Team then return true end
    end

    -- TeamColor (только если не нейтральный)
    if player.TeamColor ~= nil and LocalPlayer.TeamColor ~= nil then
        if not neutralTeamColors[player.TeamColor] and player.TeamColor == LocalPlayer.TeamColor then
            return true
        end
    end

    -- Атрибуты игрока
    local pA = player:GetAttribute("Team")
    local lA = LocalPlayer:GetAttribute("Team")
    if pA ~= nil and lA ~= nil and pA ~= "" and lA ~= "" and pA == lA then
        return true
    end

    local pId = player:GetAttribute("TeamId")
    local lId = LocalPlayer:GetAttribute("TeamId")
    if pId ~= nil and lId ~= nil and pId == lId then
        return true
    end

    -- Атрибуты персонажа
    local char = player.Character
    local myChar = LocalPlayer.Character
    if char and myChar then
        local cT = char:GetAttribute("Team")
        local mT = myChar:GetAttribute("Team")
        if cT ~= nil and mT ~= nil and cT ~= "" and mT ~= "" and cT == mT then
            return true
        end

        local cId = char:GetAttribute("TeamId")
        local mId = myChar:GetAttribute("TeamId")
        if cId ~= nil and mId ~= nil and cId == mId then
            return true
        end
    end

    return false
end

-- ==================== ESP ====================
local function CreateESP(player)
    if player == LocalPlayer then return end
    if ESP_Objects[player] then return end

    local espData = { highlight = nil, billboard = nil }
    ESP_Objects[player] = espData

    local function SetupCharacter(character)
        local highlight = character:FindFirstChild("CHEAT_Highlight")
        if not highlight then
            highlight = Instance.new("Highlight")
            highlight.Name = "CHEAT_Highlight"
            highlight.FillTransparency = 0.85
            highlight.OutlineTransparency = 0
            highlight.FillColor = State.ESPColor
            highlight.OutlineColor = State.ESPColor
            highlight.Parent = character
        end
        espData.highlight = highlight

        local head = character:FindFirstChild("Head")
        if head then
            local old = head:FindFirstChild("CHEAT_Billboard")
            if old then old:Destroy() end

            local billboard = Instance.new("BillboardGui")
            billboard.Name = "CHEAT_Billboard"
            billboard.Size = UDim2.new(0, 170, 0, 34)
            billboard.StudsOffset = Vector3.new(0, 2.6, 0)
            billboard.AlwaysOnTop = true
            billboard.Adornee = head
            billboard.Parent = head

            local label = Instance.new("TextLabel")
            label.Name = "InfoLabel"
            label.Size = UDim2.new(1, 0, 1, 0)
            label.BackgroundTransparency = 1
            label.TextColor3 = Color3.fromRGB(255, 255, 255)
            label.TextStrokeTransparency = 0.5
            label.Font = Enum.Font.GothamBold
            label.TextSize = 11
            label.Text = ""
            label.Parent = billboard

            espData.billboard = billboard
        end
    end

    if player.Character then
        SetupCharacter(player.Character)
    end

    player.CharacterAdded:Connect(function(character)
        if State.ESP then
            task.wait(0.1)
            SetupCharacter(character)
        end
    end)
end

local function RemoveESP(player)
    local espData = ESP_Objects[player]
    if not espData then return end
    if espData.highlight and espData.highlight.Parent then
        espData.highlight:Destroy()
    end
    if espData.billboard and espData.billboard.Parent then
        espData.billboard:Destroy()
    end
    ESP_Objects[player] = nil
end

local function UpdateESP()
    for player, espData in pairs(ESP_Objects) do
        if not player.Parent then
            RemoveESP(player)
        elseif espData.billboard and espData.billboard.Parent then
            local label = espData.billboard:FindFirstChild("InfoLabel")
            if label then
                local character = player.Character
                if character and character:FindFirstChild("Head") then
                    local head = character.Head
                    local distance = (Camera.CFrame.Position - head.Position).Magnitude
                    label.Text = string.format(
                        "%s | %sл | %.0fм",
                        player.DisplayName,
                        GetAge(player),
                        distance
                    )
                end
            end
        end
    end
end

local function EnableESP()
    State.ESP = true
    for _, player in ipairs(Players:GetPlayers()) do
        CreateESP(player)
    end
end

local function DisableESP()
    State.ESP = false
    for player, _ in pairs(ESP_Objects) do
        RemoveESP(player)
    end
end

-- ==================== AUTO FARM ====================
local function FindPlantFiber()
    local closest = nil
    local closestDist = math.huge
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return nil end
    local root = char.HumanoidRootPart

    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") then
            local name = obj.Name:lower()
            local parentName = obj.Parent and obj.Parent.Name:lower() or ""
            if name:find("plant", 1, true) or name:find("fiber", 1, true) or name:find("herb", 1, true)
                or parentName:find("plant", 1, true) or parentName:find("fiber", 1, true)
                or parentName:find("herb", 1, true) then
                local dist = (root.Position - obj.Position).Magnitude
                if dist < closestDist then
                    closestDist = dist
                    closest = obj
                end
            end
        end
    end
    return closest
end

local function StartAutoFarm()
    State.AutoFarm = true
    if AutoFarmConnection then AutoFarmConnection:Disconnect() end

    AutoFarmConnection = RunService.Heartbeat:Connect(function()
        if not State.AutoFarm then return end
        local char = LocalPlayer.Character
        if not char or not char:FindFirstChild("HumanoidRootPart") then return end

        local target = FindPlantFiber()
        if target then
            char.HumanoidRootPart.CFrame = CFrame.new(target.Position + Vector3.new(0, 3, 0))
            task.wait(0.2)
        else
            task.wait(0.8)
        end
    end)
end

local function StopAutoFarm()
    State.AutoFarm = false
    if AutoFarmConnection then
        AutoFarmConnection:Disconnect()
        AutoFarmConnection = nil
    end
end

-- ==================== AIMBOT ====================
local function GetAimOrigin()
    local char = LocalPlayer.Character
    if char then
        local head = char:FindFirstChild("Head")
        if head then return head.Position end
        local root = char:FindFirstChild("HumanoidRootPart")
        if root then return root.Position end
    end
    return Camera.CFrame.Position
end

local function GetTarget()
    local closest = nil
    local closestDist = State.FOV
    local viewportCenter = Camera.ViewportSize / 2
    local origin = GetAimOrigin()

    for _, player in ipairs(Players:GetPlayers()) do
        if not IsTeammate(player) then
            local char = player.Character
            if char then
                local part = char:FindFirstChild(State.AimPart)
                if part then
                    local worldDist = (origin - part.Position).Magnitude
                    if worldDist <= State.AimDistance then
                        local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
                        if onScreen and screenPos.Z > 0 then
                            local dist = (Vector2.new(screenPos.X, screenPos.Y) - viewportCenter).Magnitude
                            if dist < closestDist then
                                closestDist = dist
                                closest = part
                            end
                        end
                    end
                end
            end
        end
    end
    return closest
end

local function StartAimbot()
    State.Aimbot = true
    if AimbotConnection then AimbotConnection:Disconnect() end

    AimbotConnection = RunService.RenderStepped:Connect(function()
        if not State.Aimbot then return end
        local target = GetTarget()
        if target then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Position)
        end
    end)
end

local function StopAimbot()
    State.Aimbot = false
    if AimbotConnection then
        AimbotConnection:Disconnect()
        AimbotConnection = nil
    end
end

-- ==================== MENU ====================
local function CreateMenu()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "NinjaCheatMenu"
    screenGui.ResetOnSpawn = false
    screenGui.IgnoreGuiInset = true
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    screenGui.Parent = playerGui

    local floatingBtn = Instance.new("TextButton")
    floatingBtn.Name = "FloatingMenuButton"
    floatingBtn.Size = UDim2.new(0, 54, 0, 54)
    floatingBtn.Position = UDim2.new(0, 12, 0, 110)
    floatingBtn.BackgroundColor3 = Color3.fromRGB(0, 90, 170)
    floatingBtn.Text = "MENU"
    floatingBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    floatingBtn.Font = Enum.Font.GothamBold
    floatingBtn.TextSize = 11
    floatingBtn.Active = true
    floatingBtn.ZIndex = 50
    floatingBtn.Visible = false
    floatingBtn.Parent = screenGui
    Corner(floatingBtn, 27)
    Stroke(floatingBtn, Color3.fromRGB(0, 200, 255), 2)

    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainFrame"
    mainFrame.Size = UDim2.new(0, 250, 0, 220)
    mainFrame.Position = UDim2.new(0.5, -125, 0.5, -110)
    mainFrame.BackgroundColor3 = Color3.fromRGB(5, 20, 40)
    mainFrame.BorderSizePixel = 0
    mainFrame.Active = true
    mainFrame.ZIndex = 2
    mainFrame.Parent = screenGui
    Corner(mainFrame, 10)
    Stroke(mainFrame, Color3.fromRGB(0, 170, 255), 2)

    local header = Instance.new("Frame")
    header.Name = "Header"
    header.Size = UDim2.new(1, 0, 0, 30)
    header.BackgroundColor3 = Color3.fromRGB(0, 90, 170)
    header.BorderSizePixel = 0
    header.Active = true
    header.Parent = mainFrame
    Corner(header, 10)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -40, 1, 0)
    title.Position = UDim2.new(0, 8, 0, 0)
    title.BackgroundTransparency = 1
    title.Text = "NINJA CHEAT"
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 12
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = header

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 24, 0, 24)
    closeBtn.Position = UDim2.new(1, -27, 0, 3)
    closeBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    closeBtn.Text = "X"
    closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 13
    closeBtn.Parent = header
    Corner(closeBtn, 5)

    closeBtn.MouseButton1Click:Connect(function()
        mainFrame.Visible = false
        floatingBtn.Visible = true
    end)

    MakeDraggable(floatingBtn, floatingBtn, function()
        mainFrame.Visible = true
        floatingBtn.Visible = false
    end)

    MakeDraggable(mainFrame, header, nil, { closeBtn })

    local tabContainer = Instance.new("Frame")
    tabContainer.Size = UDim2.new(1, -16, 0, 26)
    tabContainer.Position = UDim2.new(0, 8, 0, 36)
    tabContainer.BackgroundTransparency = 1
    tabContainer.Parent = mainFrame

    local contentFrame = Instance.new("Frame")
    contentFrame.Size = UDim2.new(1, -16, 0, 146)
    contentFrame.Position = UDim2.new(0, 8, 0, 66)
    contentFrame.BackgroundTransparency = 1
    contentFrame.Parent = mainFrame

    local tabs = {}
    local tabButtons = {}
    local tabOrder = { "ESP", "Ферма", "Aimbot" }

    local function SelectTab(index)
        for i = 1, #tabOrder do
            local name = tabOrder[i]
            local isSelected = (i == index)
            tabs[name].Visible = isSelected
            tabButtons[i].BackgroundColor3 = isSelected
                and Color3.fromRGB(0, 120, 220)
                or Color3.fromRGB(15, 55, 95)
        end
    end

    for i, name in ipairs(tabOrder) do
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 74, 1, 0)
        btn.Position = UDim2.new(0, (i - 1) * 76, 0, 0)
        btn.BackgroundColor3 = Color3.fromRGB(15, 55, 95)
        btn.Text = name
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 11
        btn.Parent = tabContainer
        Corner(btn, 6)

        local page = Instance.new("Frame")
        page.Size = UDim2.new(1, 0, 1, 0)
        page.BackgroundTransparency = 1
        page.Visible = false
        page.Parent = contentFrame

        tabs[name] = page
        tabButtons[i] = btn

        btn.MouseButton1Click:Connect(function()
            SelectTab(i)
        end)
    end

    -- ESP
    local espPage = tabs["ESP"]
    local espToggle = Instance.new("TextButton")
    espToggle.Size = UDim2.new(1, 0, 0, 30)
    espToggle.Position = UDim2.new(0, 0, 0, 4)
    espToggle.BackgroundColor3 = Color3.fromRGB(15, 55, 95)
    espToggle.Text = "ESP: ВЫКЛ"
    espToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
    espToggle.Font = Enum.Font.GothamBold
    espToggle.TextSize = 12
    espToggle.Parent = espPage
    Corner(espToggle, 6)
    espToggle.MouseButton1Click:Connect(function()
        State.ESP = not State.ESP
        if State.ESP then
            EnableESP()
            espToggle.Text = "ESP: ВКЛ"
        else
            DisableESP()
            espToggle.Text = "ESP: ВЫКЛ"
        end
    end)

    local espHint = Instance.new("TextLabel")
    espHint.Size = UDim2.new(1, 0, 0, 36)
    espHint.Position = UDim2.new(0, 0, 0, 38)
    espHint.BackgroundTransparency = 1
    espHint.Text = "Ник, возраст и дистанция."
    espHint.TextColor3 = Color3.fromRGB(180, 180, 180)
    espHint.Font = Enum.Font.Gotham
    espHint.TextSize = 10
    espHint.TextWrapped = true
    espHint.Parent = espPage

    -- Ферма
    local farmPage = tabs["Ферма"]
    local farmToggle = Instance.new("TextButton")
    farmToggle.Size = UDim2.new(1, 0, 0, 30)
    farmToggle.Position = UDim2.new(0, 0, 0, 4)
    farmToggle.BackgroundColor3 = Color3.fromRGB(15, 55, 95)
    farmToggle.Text = "Auto Farm: ВЫКЛ"
    farmToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
    farmToggle.Font = Enum.Font.GothamBold
    farmToggle.TextSize = 12
    farmToggle.Parent = farmPage
    Corner(farmToggle, 6)
    farmToggle.MouseButton1Click:Connect(function()
        State.AutoFarm = not State.AutoFarm
        if State.AutoFarm then
            StartAutoFarm()
            farmToggle.Text = "Auto Farm: ВКЛ"
        else
            StopAutoFarm()
            farmToggle.Text = "Auto Farm: ВЫКЛ"
        end
    end)

    local farmHint = Instance.new("TextLabel")
    farmHint.Size = UDim2.new(1, 0, 0, 36)
    farmHint.Position = UDim2.new(0, 0, 0, 38)
    farmHint.BackgroundTransparency = 1
    farmHint.Text = "Телепортирует к Plant Fiber и собирает."
    farmHint.TextColor3 = Color3.fromRGB(180, 180, 180)
    farmHint.Font = Enum.Font.Gotham
    farmHint.TextSize = 10
    farmHint.TextWrapped = true
    farmHint.Parent = farmPage

    -- Aimbot
    local aimPage = tabs["Aimbot"]

    local aimToggle = Instance.new("TextButton")
    aimToggle.Size = UDim2.new(1, 0, 0, 28)
    aimToggle.Position = UDim2.new(0, 0, 0, 2)
    aimToggle.BackgroundColor3 = Color3.fromRGB(15, 55, 95)
    aimToggle.Text = "Aimbot: ВЫКЛ"
    aimToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
    aimToggle.Font = Enum.Font.GothamBold
    aimToggle.TextSize = 12
    aimToggle.Parent = aimPage
    Corner(aimToggle, 6)
    aimToggle.MouseButton1Click:Connect(function()
        State.Aimbot = not State.Aimbot
        if State.Aimbot then
            StartAimbot()
            aimToggle.Text = "Aimbot: ВКЛ"
        else
            StopAimbot()
            aimToggle.Text = "Aimbot: ВЫКЛ"
        end
    end)

    local aimPartBtn = Instance.new("TextButton")
    aimPartBtn.Size = UDim2.new(1, 0, 0, 26)
    aimPartBtn.Position = UDim2.new(0, 0, 0, 34)
    aimPartBtn.BackgroundColor3 = Color3.fromRGB(15, 55, 95)
    aimPartBtn.Text = "Часть: Head"
    aimPartBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    aimPartBtn.Font = Enum.Font.GothamBold
    aimPartBtn.TextSize = 11
    aimPartBtn.Parent = aimPage
    Corner(aimPartBtn, 6)
    aimPartBtn.MouseButton1Click:Connect(function()
        if State.AimPart == "Head" then
            State.AimPart = "HumanoidRootPart"
            aimPartBtn.Text = "Часть: Тело"
        else
            State.AimPart = "Head"
            aimPartBtn.Text = "Часть: Head"
        end
    end)

    -- FOV control
    local fovMinus = Instance.new("TextButton")
    fovMinus.Size = UDim2.new(0, 34, 0, 26)
    fovMinus.Position = UDim2.new(0, 0, 0, 64)
    fovMinus.BackgroundColor3 = Color3.fromRGB(20, 70, 120)
    fovMinus.Text = "-"
    fovMinus.TextColor3 = Color3.fromRGB(255, 255, 255)
    fovMinus.Font = Enum.Font.GothamBold
    fovMinus.TextSize = 14
    fovMinus.Parent = aimPage
    Corner(fovMinus, 6)

    local fovLabel = Instance.new("TextLabel")
    fovLabel.Size = UDim2.new(1, -80, 0, 26)
    fovLabel.Position = UDim2.new(0, 40, 0, 64)
    fovLabel.BackgroundTransparency = 1
    fovLabel.Text = "FOV: " .. tostring(State.FOV)
    fovLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    fovLabel.Font = Enum.Font.GothamBold
    fovLabel.TextSize = 11
    fovLabel.Parent = aimPage

    local fovPlus = Instance.new("TextButton")
    fovPlus.Size = UDim2.new(0, 34, 0, 26)
    fovPlus.Position = UDim2.new(1, -34, 0, 64)
    fovPlus.BackgroundColor3 = Color3.fromRGB(20, 70, 120)
    fovPlus.Text = "+"
    fovPlus.TextColor3 = Color3.fromRGB(255, 255, 255)
    fovPlus.Font = Enum.Font.GothamBold
    fovPlus.TextSize = 14
    fovPlus.Parent = aimPage
    Corner(fovPlus, 6)

    fovMinus.MouseButton1Click:Connect(function()
        State.FOV = math.max(50, State.FOV - 25)
        fovLabel.Text = "FOV: " .. tostring(State.FOV)
    end)
    fovPlus.MouseButton1Click:Connect(function()
        State.FOV = math.min(800, State.FOV + 25)
        fovLabel.Text = "FOV: " .. tostring(State.FOV)
    end)

    -- Distance control
    local distMinus = Instance.new("TextButton")
    distMinus.Size = UDim2.new(0, 34, 0, 26)
    distMinus.Position = UDim2.new(0, 0, 0, 94)
    distMinus.BackgroundColor3 = Color3.fromRGB(20, 70, 120)
    distMinus.Text = "-"
    distMinus.TextColor3 = Color3.fromRGB(255, 255, 255)
    distMinus.Font = Enum.Font.GothamBold
    distMinus.TextSize = 14
    distMinus.Parent = aimPage
    Corner(distMinus, 6)

    local distLabel = Instance.new("TextLabel")
    distLabel.Size = UDim2.new(1, -80, 0, 26)
    distLabel.Position = UDim2.new(0, 40, 0, 94)
    distLabel.BackgroundTransparency = 1
    distLabel.Text = "Дост: " .. tostring(State.AimDistance)
    distLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    distLabel.Font = Enum.Font.GothamBold
    distLabel.TextSize = 11
    distLabel.Parent = aimPage

    local distPlus = Instance.new("TextButton")
    distPlus.Size = UDim2.new(0, 34, 0, 26)
    distPlus.Position = UDim2.new(1, -34, 0, 94)
    distPlus.BackgroundColor3 = Color3.fromRGB(20, 70, 120)
    distPlus.Text = "+"
    distPlus.TextColor3 = Color3.fromRGB(255, 255, 255)
    distPlus.Font = Enum.Font.GothamBold
    distPlus.TextSize = 14
    distPlus.Parent = aimPage
    Corner(distPlus, 6)

    distMinus.MouseButton1Click:Connect(function()
        State.AimDistance = math.max(25, State.AimDistance - 25)
        distLabel.Text = "Дост: " .. tostring(State.AimDistance)
    end)
    distPlus.MouseButton1Click:Connect(function()
        State.AimDistance = math.min(1000, State.AimDistance + 25)
        distLabel.Text = "Дост: " .. tostring(State.AimDistance)
    end)

    SelectTab(1)

    UIS.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        if input.KeyCode == Enum.KeyCode.RightShift then
            mainFrame.Visible = not mainFrame.Visible
            floatingBtn.Visible = not mainFrame.Visible
        end
    end)
end

-- ==================== START ====================
CreateMenu()

Players.PlayerAdded:Connect(function(player)
    if State.ESP then
        CreateESP(player)
    end
end)

task.spawn(function()
    while true do
        if State.ESP then
            UpdateESP()
        end
        task.wait(0.1)
    end
end)

print("Ninja Civilization Cheat Menu v8 loaded.")
