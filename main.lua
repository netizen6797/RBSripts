-- Ninja Civilization Cheat Menu v2
-- ESP + Auto Farm (Plant Fiber) + Aimbot
-- С плавающей кнопкой MENU и защитой от пропадания

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- ==================== СОСТОЯНИЕ ====================
local State = {
    ESP = false,
    AutoFarm = false,
    Aimbot = false,
    AimPart = "Head",
    FOV = 250,
    ESPColor = Color3.fromRGB(0, 170, 255),
}

local ESP_Objects = {}
local AutoFarmConnection = nil
local AimbotConnection = nil

-- Удаляем старое меню, если скрипт запустили повторно
local oldGui = LocalPlayer:WaitForChild("PlayerGui"):FindFirstChild("NinjaCheatMenu")
if oldGui then oldGui:Destroy() end

-- ==================== ВСПОМОГАТЕЛЬНЫЕ ====================
local function Corner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 8)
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

local function MakeDraggable(frame, dragArea)
    local dragging = false
    local dragInput = nil
    local dragStart = nil
    local startPos = nil

    local function update(input)
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end

    dragArea.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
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
            update(input)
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
            billboard.Size = UDim2.new(0, 170, 0, 50)
            billboard.StudsOffset = Vector3.new(0, 3, 0)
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
            label.TextSize = 12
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
                        "%s | Age: %s | %.0f m",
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
            if name:find("plant") or name:find("fiber") then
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
            task.wait(1)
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
local function GetTarget()
    local closest = nil
    local closestDist = State.FOV
    local viewportCenter = Camera.ViewportSize / 2

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local char = player.Character
            if char then
                local part = char:FindFirstChild(State.AimPart)
                if part then
                    local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
                    if onScreen then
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

-- ==================== МЕНЮ ====================
local function CreateMenu()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "NinjaCheatMenu"
    screenGui.ResetOnSpawn = false
    screenGui.IgnoreGuiInset = true
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

    -- Основное окно
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainFrame"
    mainFrame.Size = UDim2.new(0, 350, 0, 480)
    mainFrame.Position = UDim2.new(0.5, -175, 0.5, -240)
    mainFrame.BackgroundColor3 = Color3.fromRGB(5, 20, 40)
    mainFrame.BorderSizePixel = 0
    mainFrame.Active = true
    mainFrame.Parent = screenGui
    Corner(mainFrame, 12)
    Stroke(mainFrame, Color3.fromRGB(0, 170, 255), 2)

    -- Шапка
    local header = Instance.new("Frame")
    header.Name = "Header"
    header.Size = UDim2.new(1, 0, 0, 45)
    header.BackgroundColor3 = Color3.fromRGB(0, 90, 170)
    header.BorderSizePixel = 0
    header.Active = true
    header.Parent = mainFrame
    Corner(header, 12)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -75, 1, 0)
    title.Position = UDim2.new(0, 15, 0, 0)
    title.BackgroundTransparency = 1
    title.Text = "NINJA CIVILIZATION CHEAT"
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 15
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = header

    -- Кнопка свернуть
    local minimizeBtn = Instance.new("TextButton")
    minimizeBtn.Size = UDim2.new(0, 30, 0, 30)
    minimizeBtn.Position = UDim2.new(1, -70, 0, 7)
    minimizeBtn.BackgroundColor3 = Color3.fromRGB(230, 170, 0)
    minimizeBtn.Text = "—"
    minimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    minimizeBtn.Font = Enum.Font.GothamBold
    minimizeBtn.TextSize = 18
    minimizeBtn.Parent = header
    Corner(minimizeBtn, 6)

    -- Кнопка скрыть (свернуть, не удалять)
    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 30, 0, 30)
    closeBtn.Position = UDim2.new(1, -35, 0, 7)
    closeBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    closeBtn.Text = "X"
    closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.Parent = header
    Corner(closeBtn, 6)

    -- Плавающая кнопка MENU
    local floatingBtn = Instance.new("TextButton")
    floatingBtn.Name = "FloatingMenuButton"
    floatingBtn.Size = UDim2.new(0, 68, 0, 68)
    floatingBtn.Position = UDim2.new(0, 15, 0.38, 0)
    floatingBtn.BackgroundColor3 = Color3.fromRGB(0, 90, 170)
    floatingBtn.Text = "MENU"
    floatingBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    floatingBtn.Font = Enum.Font.GothamBold
    floatingBtn.TextSize = 13
    floatingBtn.Active = true
    floatingBtn.ZIndex = 50
    floatingBtn.Parent = screenGui
    Corner(floatingBtn, 34)
    Stroke(floatingBtn, Color3.fromRGB(0, 200, 255), 2)

    local function toggleMenu()
        mainFrame.Visible = not mainFrame.Visible
        floatingBtn.Text = mainFrame.Visible and "MENU" or "OPEN"
    end

    minimizeBtn.MouseButton1Click:Connect(function()
        mainFrame.Visible = false
        floatingBtn.Text = "OPEN"
    end)

    closeBtn.MouseButton1Click:Connect(function()
        mainFrame.Visible = false
        floatingBtn.Text = "OPEN"
    end)

    floatingBtn.MouseButton1Click:Connect(toggleMenu)

    -- Перетаскивание окна за шапку и плавающей кнопки
    MakeDraggable(mainFrame, header)
    MakeDraggable(floatingBtn, floatingBtn)

    -- Вкладки
    local tabContainer = Instance.new("Frame")
    tabContainer.Size = UDim2.new(1, -20, 0, 40)
    tabContainer.Position = UDim2.new(0, 10, 0, 50)
    tabContainer.BackgroundTransparency = 1
    tabContainer.Parent = mainFrame

    local contentFrame = Instance.new("Frame")
    contentFrame.Size = UDim2.new(1, -20, 1, -100)
    contentFrame.Position = UDim2.new(0, 10, 0, 95)
    contentFrame.BackgroundTransparency = 1
    contentFrame.Parent = mainFrame

    local tabs = {}
    local tabButtons = {}

    local function CreateTab(name)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 100, 1, 0)
        btn.Position = UDim2.new(0, #tabButtons * 102, 0, 0)
        btn.BackgroundColor3 = Color3.fromRGB(15, 55, 95)
        btn.Text = name
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 14
        btn.Parent = tabContainer
        Corner(btn, 8)

        local page = Instance.new("Frame")
        page.Size = UDim2.new(1, 0, 1, 0)
        page.BackgroundTransparency = 1
        page.Parent = contentFrame
        page.Visible = false

        tabButtons[name] = btn
        tabs[name] = page

        btn.MouseButton1Click:Connect(function()
            for _, p in pairs(tabs) do p.Visible = false end
            for _, b in pairs(tabButtons) do
                b.BackgroundColor3 = Color3.fromRGB(15, 55, 95)
            end
            page.Visible = true
            btn.BackgroundColor3 = Color3.fromRGB(0, 120, 220)
        end)
    end

    -- ESP
    CreateTab("ESP")
    local espPage = tabs["ESP"]
    local espToggle = Instance.new("TextButton")
    espToggle.Size = UDim2.new(1, -20, 0, 40)
    espToggle.Position = UDim2.new(0, 10, 0, 10)
    espToggle.BackgroundColor3 = Color3.fromRGB(15, 55, 95)
    espToggle.Text = "ESP: ВЫКЛ"
    espToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
    espToggle.Font = Enum.Font.GothamBold
    espToggle.Parent = espPage
    Corner(espToggle, 8)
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

    -- Auto Farm
    CreateTab("Auto Farm")
    local farmPage = tabs["Auto Farm"]
    local farmToggle = Instance.new("TextButton")
    farmToggle.Size = UDim2.new(1, -20, 0, 40)
    farmToggle.Position = UDim2.new(0, 10, 0, 10)
    farmToggle.BackgroundColor3 = Color3.fromRGB(15, 55, 95)
    farmToggle.Text = "Auto Farm: ВЫКЛ"
    farmToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
    farmToggle.Font = Enum.Font.GothamBold
    farmToggle.Parent = farmPage
    Corner(farmToggle, 8)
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
    farmHint.Size = UDim2.new(1, -20, 0, 40)
    farmHint.Position = UDim2.new(0, 10, 0, 60)
    farmHint.BackgroundTransparency = 1
    farmHint.Text = "Собирает Plant Fiber автоматически."
    farmHint.TextColor3 = Color3.fromRGB(180, 180, 180)
    farmHint.Font = Enum.Font.Gotham
    farmHint.TextSize = 12
    farmHint.TextWrapped = true
    farmHint.Parent = farmPage

    -- Aimbot
    CreateTab("Aimbot")
    local aimPage = tabs["Aimbot"]
    local aimToggle = Instance.new("TextButton")
    aimToggle.Size = UDim2.new(1, -20, 0, 40)
    aimToggle.Position = UDim2.new(0, 10, 0, 10)
    aimToggle.BackgroundColor3 = Color3.fromRGB(15, 55, 95)
    aimToggle.Text = "Aimbot: ВЫКЛ"
    aimToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
    aimToggle.Font = Enum.Font.GothamBold
    aimToggle.Parent = aimPage
    Corner(aimToggle, 8)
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

    local aimHint = Instance.new("TextLabel")
    aimHint.Size = UDim2.new(1, -20, 0, 40)
    aimHint.Position = UDim2.new(0, 10, 0, 60)
    aimHint.BackgroundTransparency = 1
    aimHint.Text = "Наводит камеру на ближайшего игрока (в радиусе FOV)."
    aimHint.TextColor3 = Color3.fromRGB(180, 180, 180)
    aimHint.Font = Enum.Font.Gotham
    aimHint.TextSize = 12
    aimHint.TextWrapped = true
    aimHint.Parent = aimPage

    -- Открываем вкладку ESP по умолчанию
    tabButtons["ESP"].MouseButton1Click:Fire()

    -- Клавиша для ПК (RightShift) — открыть/скрыть меню
    UIS.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        if input.KeyCode == Enum.KeyCode.RightShift then
            toggleMenu()
        end
    end)
end

-- ==================== ЗАПУСК ====================
CreateMenu()

task.spawn(function()
    while true do
        if State.ESP then
            UpdateESP()
        end
        task.wait(0.1)
    end
end)

print("Ninja Civilization Cheat Menu v2 loaded.")
