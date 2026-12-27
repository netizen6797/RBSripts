-- Ninja Civilization Cheat Menu v5
-- ESP (с кланом) + Auto Farm + Aimbot + Clan/Eyes/Rinnegan Info

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local CLAN_LIST = {
    "Aburame", "Akimichi", "Hyuga", "Inuzuka", "Nara",
    "Uchiha", "Uzumaki", "Senju", "Otsutsuki"
}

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
local AutoGrant = false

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

local function isTruthy(v)
    if v == true or v == 1 then return true end
    if type(v) == "string" then
        local l = v:lower()
        if l == "true" or l == "yes" or l == "1" or l == "✓" or l == "✔"
            or l:find("unlock") or l:find("awaken") then
            return true
        end
    end
    return false
end

local function NormalizeClan(s)
    if not s then return nil end
    local l = tostring(s):lower()
    if l == "" or l == "none" or l == "?" or l == "???" or l == "unknown" then return nil end
    for _, k in ipairs(CLAN_LIST) do
        if l == k:lower() or l:find(k:lower()) then
            return k
        end
    end
    if l:find("otsutsuki") or l:find("ōtsutsuki") then return "Otsutsuki" end
    return nil
end

local function NormalizeEyes(s)
    if not s then return "none" end
    local l = tostring(s):lower()
    if l:find("rinnegan") then return "rinnegan" end
    if l:find("byakugan") then return "byakugan" end
    if l:find("tenseigan") then return "tenseigan" end
    if l:find("jougan") then return "jougan" end
    if l:find("eternal") and l:find("mangekyo") then return "eternal mangekyo" end
    if l:find("mangekyo") then return "mangekyo" end
    if l:find("sharingan") then return "sharingan" end
    if l:find("none") or l == "" or l == "?" or l == "???" then return "none" end
    return l
end

-- ==================== ESP ====================
local otherClanCache = {}

local function GetClanForPlayer(player)
    if player == LocalPlayer then
        return InfoState and InfoState.clan or "Unknown"
    end
    local now = tick()
    local cached = otherClanCache[player]
    if cached and now - cached.time < 2 then
        return cached.clan
    end
    local found = nil
    local function check(name, val)
        if found then return end
        local c = NormalizeClan(val)
        if c then found = c end
    end
    for k, v in pairs(player:GetAttributes()) do
        local n = tostring(k):lower()
        if n:find("clan") or n:find("blood") or n:find("family") or n:find("клан") or n:find("род") then
            check(k, v)
        end
    end
    local char = player.Character
    if char then
        for k, v in pairs(char:GetAttributes()) do
            local n = tostring(k):lower()
            if n:find("clan") or n:find("blood") or n:find("family") or n:find("клан") or n:find("род") then
                check(k, v)
            end
        end
        for _, obj in ipairs(char:GetDescendants()) do
            if obj:IsA("ValueBase") then
                local n = obj.Name:lower()
                if n:find("clan") or n:find("blood") or n:find("family") or n:find("клан") or n:find("род") then
                    pcall(function() check(obj.Name, obj.Value) end)
                end
            end
        end
    end
    local ls = player:FindFirstChild("leaderstats")
    if ls then
        for _, obj in ipairs(ls:GetChildren()) do
            if obj:IsA("ValueBase") then
                local n = obj.Name:lower()
                if n:find("clan") or n:find("blood") or n:find("family") or n:find("клан") or n:find("род") then
                    pcall(function() check(obj.Name, obj.Value) end)
                end
            end
        end
    end
    local result = found or "?"
    otherClanCache[player] = { clan = result, time = now }
    return result
end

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
            billboard.Size = UDim2.new(0, 190, 0, 34)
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
                    local clan = GetClanForPlayer(player)
                    label.Text = string.format(
                        "%s | %sл | %.0fм | %s",
                        player.DisplayName,
                        GetAge(player),
                        distance,
                        clan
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
            if name:find("plant") or name:find("fiber") or name:find("herb")
                or parentName:find("plant") or parentName:find("fiber") or parentName:find("herb") then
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

-- ==================== CLAN / EYES / RINNEGAN ====================
local InfoState = { eyes = "none", clan = "Unknown", rinnegan = "none" }
local infoLabelRef = nil

local function updateInfoLabel()
    if infoLabelRef then
        infoLabelRef.Text = string.format(
            "eyes:%s\nclan:%s\nRinnegan:%s",
            InfoState.eyes,
            InfoState.clan,
            InfoState.rinnegan
        )
    end
end

local function ScanForClanEyesRinnegan()
    local foundClan = nil
    local foundEyes = nil
    local foundRinnegan = false

    local function checkPair(name, value)
        if value == nil then return end
        local n = tostring(name):lower()
        local v = tostring(value)
        local vl = v:lower()

        if n:find("rinnegan") then
            if isTruthy(value) then foundRinnegan = true end
        end
        if not foundClan and (n:find("clan") or n:find("blood") or n:find("family") or n:find("клан") or n:find("род")) then
            local c = NormalizeClan(v)
            if c then foundClan = c end
        end
        if not foundEyes and (n:find("eye") or n:find("dojutsu") or n:find("doujutsu") or n:find("sharingan") or n:find("byakugan") or n:find("rinnegan") or n:find("глаз")) then
            if vl ~= "???" and vl ~= "?" and vl ~= "none" and vl ~= "false" then
                foundEyes = v
            end
        end
        if not foundEyes and (vl:find("byakugan") or vl:find("sharingan") or vl:find("rinnegan") or vl:find("mangekyo") or vl:find("tenseigan") or vl:find("jougan")) then
            if not n:find("gui") and not n:find("button") and not n:find("label") then
                foundEyes = v
            end
        end
        if not foundClan then
            local c = NormalizeClan(v)
            if c and not n:find("gui") and not n:find("button") and not n:find("label") then
                foundClan = c
            end
        end
    end

    for k, v in pairs(LocalPlayer:GetAttributes()) do checkPair(k, v) end
    local char = LocalPlayer.Character
    if char then
        for k, v in pairs(char:GetAttributes()) do checkPair(k, v) end
    end

    local function scanRoot(root)
        if not root then return end
        for _, obj in ipairs(root:GetDescendants()) do
            if obj:IsA("ValueBase") then
                local ok, val = pcall(function() return obj.Value end)
                if ok then checkPair(obj.Name, val) end
            end
        end
    end
    scanRoot(LocalPlayer)
    if char then scanRoot(char) end

    local ls = LocalPlayer:FindFirstChild("leaderstats")
    if ls then
        for _, obj in ipairs(ls:GetChildren()) do
            if obj:IsA("ValueBase") then
                local ok, val = pcall(function() return obj.Value end)
                if ok then checkPair(obj.Name, val) end
            end
        end
    end

    -- GUI-скан: тексты + плитки Clan / Rinnegan / Me
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if pg then
        local labels = {}
        for _, obj in ipairs(pg:GetDescendants()) do
            if obj:IsA("TextLabel") or obj:IsA("TextButton") then
                table.insert(labels, obj)
            end
        end
        for _, lbl in ipairs(labels) do
            local txt = lbl.Text or ""
            local tl = txt:lower()
            if #txt < 60 then
                if not foundClan and (tl:find("clan:") or tl:find("клан:")) then
                    local after = txt:match("[Cc]lan:%s*(%S+)") or txt:match("[Кк]лан:%s*(%S+)")
                    if after then
                        local c = NormalizeClan(after)
                        if c then foundClan = c end
                    end
                end
                if not foundEyes and (tl:find("eyes:") or tl:find("глаза:")) then
                    local after = txt:match("[Ee]yes:%s*(%S+)") or txt:match("[Гг]лаза:%s*(%S+)")
                    if after then foundEyes = after end
                end
            end

            -- Плитка Clan: ищем значение в родителе
            if tl == "clan" and not foundClan then
                local parent = lbl.Parent
                if parent then
                    for _, sib in ipairs(parent:GetChildren()) do
                        if sib ~= lbl and (sib:IsA("TextLabel") or sib:IsA("TextButton")) then
                            local c = NormalizeClan(sib.Text)
                            if c then foundClan = c end
                        end
                    end
                end
            end

            -- Плитка Rinnegan: ищем значение в родителе
            if tl == "rinnegan" or tl:find("rinnegan") then
                local parent = lbl.Parent
                if parent then
                    for _, sib in ipairs(parent:GetChildren()) do
                        if sib ~= lbl and (sib:IsA("TextLabel") or sib:IsA("TextButton")) then
                            local v = sib.Text or ""
                            local vl = v:lower()
                            if vl ~= "???" and vl ~= "?" and vl ~= "none" and vl ~= "false" and vl ~= "locked" then
                                if isTruthy(v) or vl:find("yes") or vl:find("true") or vl:find("unlock") or vl:find("awaken") or v == "✓" or v == "✔" then
                                    foundRinnegan = true
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    local clanNorm = foundClan or "Unknown"
    local eyesNorm = NormalizeEyes(foundEyes)

    if foundRinnegan or eyesNorm == "rinnegan" then
        InfoState.rinnegan = "yes"
        InfoState.eyes = "rinnegan"
    else
        InfoState.rinnegan = "none"
        InfoState.eyes = eyesNorm
    end
    InfoState.clan = clanNorm
end

local function TryGrant(eye, clan, rinnegan)
    pcall(function()
        LocalPlayer:SetAttribute("Eyes", eye)
        LocalPlayer:SetAttribute("Eye", eye)
        LocalPlayer:SetAttribute("Clan", clan)
        LocalPlayer:SetAttribute("Bloodline", clan)
        LocalPlayer:SetAttribute("Family", clan)
        LocalPlayer:SetAttribute("Rinnegan", rinnegan and true or false)
    end)
    local char = LocalPlayer.Character
    if char then
        pcall(function()
            char:SetAttribute("Eyes", eye)
            char:SetAttribute("Clan", clan)
            char:SetAttribute("Rinnegan", rinnegan and true or false)
        end)
    end

    local function setValues(root)
        if not root then return end
        for _, obj in ipairs(root:GetDescendants()) do
            if obj:IsA("StringValue") or obj:IsA("BoolValue") then
                local n = obj.Name:lower()
                if n:find("rinnegan") then
                    pcall(function() obj.Value = rinnegan and true or false end)
                elseif n:find("eye") or n:find("dojutsu") or n:find("sharingan") or n:find("byakugan") then
                    pcall(function() obj.Value = eye end)
                elseif n:find("clan") or n:find("blood") or n:find("family") then
                    pcall(function() obj.Value = clan end)
                end
            end
        end
    end
    setValues(LocalPlayer)
    setValues(char)

    local remotes = {}
    for _, container in ipairs({game:GetService("ReplicatedStorage"), game:GetService("ReplicatedFirst")}) do
        for _, obj in ipairs(container:GetDescendants()) do
            if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
                local n = obj.Name:lower()
                if n:find("eye") or n:find("dojutsu") or n:find("blood") or n:find("clan")
                    or n:find("awaken") or n:find("give") or n:find("set") or n:find("rinnegan") then
                    table.insert(remotes, obj)
                end
            end
        end
    end
    for _, rem in ipairs(remotes) do
        task.spawn(function()
            if rem:IsA("RemoteEvent") then
                pcall(function() rem:FireServer(eye, clan, rinnegan) end)
                pcall(function() rem:FireServer(eye, clan) end)
                pcall(function() rem:FireServer(eye) end)
            elseif rem:IsA("RemoteFunction") then
                pcall(function() rem:InvokeServer(eye, clan, rinnegan) end)
                pcall(function() rem:InvokeServer(eye) end)
            end
        end)
    end
    task.wait(0.3)
    ScanForClanEyesRinnegan()
    updateInfoLabel()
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
    mainFrame.Size = UDim2.new(0, 240, 0, 320)
    mainFrame.Position = UDim2.new(0.5, -120, 0.5, -160)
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

    MakeDraggable(mainFrame, header, nil, {closeBtn})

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
        btn.Size = UDim2.new(0, 70, 1, 0)
        btn.Position = UDim2.new(0, (i - 1) * 73, 0, 0)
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
    espHint.Text = "Ник, возраст, дистанция и клан игрока."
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
    aimToggle.Size = UDim2.new(1, 0, 0, 30)
    aimToggle.Position = UDim2.new(0, 0, 0, 4)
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
    aimPartBtn.Position = UDim2.new(0, 0, 0, 38)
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

    -- Info block
    local infoFrame = Instance.new("Frame")
    infoFrame.Size = UDim2.new(1, -16, 0, 92)
    infoFrame.Position = UDim2.new(0, 8, 0, 218)
    infoFrame.BackgroundColor3 = Color3.fromRGB(10, 30, 55)
    infoFrame.BorderSizePixel = 0
    infoFrame.Parent = mainFrame
    Corner(infoFrame, 6)
    Stroke(infoFrame, Color3.fromRGB(0, 120, 200), 1)

    local infoLabel = Instance.new("TextLabel")
    infoLabel.Size = UDim2.new(1, -8, 0, 48)
    infoLabel.Position = UDim2.new(0, 4, 0, 2)
    infoLabel.BackgroundTransparency = 1
    infoLabel.Text = "eyes:none\nclan:Unknown\nRinnegan:none"
    infoLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    infoLabel.Font = Enum.Font.Code
    infoLabel.TextSize = 12
    infoLabel.TextXAlignment = Enum.TextXAlignment.Left
    infoLabel.TextYAlignment = Enum.TextYAlignment.Top
    infoLabel.Parent = infoFrame
    infoLabelRef = infoLabel

    local function makeSmallBtn(text, x, callback)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0, 42, 0, 24)
        b.Position = UDim2.new(0, x, 0, 54)
        b.BackgroundColor3 = Color3.fromRGB(20, 70, 120)
        b.Text = text
        b.TextColor3 = Color3.fromRGB(255, 255, 255)
        b.Font = Enum.Font.GothamBold
        b.TextSize = 9
        b.Parent = infoFrame
        Corner(b, 5)
        b.MouseButton1Click:Connect(callback)
        return b
    end

    makeSmallBtn("Скан", 2, function()
        ScanForClanEyesRinnegan()
        updateInfoLabel()
    end)
    makeSmallBtn("Бьяк", 46, function()
        TryGrant("Byakugan", "Hyuga", false)
    end)
    makeSmallBtn("Шар", 90, function()
        TryGrant("Sharingan", "Uchiha", false)
    end)
    makeSmallBtn("Рин", 134, function()
        TryGrant("Rinnegan", InfoState.clan ~= "Unknown" and InfoState.clan or "Uchiha", true)
    end)
    local autoBtn = makeSmallBtn("Авто", 178, function()
        AutoGrant = not AutoGrant
        autoBtn.BackgroundColor3 = AutoGrant and Color3.fromRGB(0, 150, 80) or Color3.fromRGB(20, 70, 120)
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

local function OnCharacterSpawned()
    InfoState.eyes = "none"
    InfoState.clan = "Unknown"
    InfoState.rinnegan = "none"
    updateInfoLabel()
    task.spawn(function()
        for i = 1, 8 do
            task.wait(1)
            ScanForClanEyesRinnegan()
            updateInfoLabel()
            if InfoState.eyes ~= "none" and InfoState.clan ~= "Unknown" then break end
        end
        if AutoGrant and InfoState.eyes == "none" and InfoState.rinnegan == "none" then
            TryGrant("Byakugan", "Hyuga", false)
        end
    end)
end

LocalPlayer.CharacterAdded:Connect(OnCharacterSpawned)
if LocalPlayer.Character then
    OnCharacterSpawned()
end

task.spawn(function()
    while true do
        if State.ESP then
            UpdateESP()
        end
        task.wait(0.1)
    end
end)

task.spawn(function()
    while true do
        task.wait(2)
        if LocalPlayer.Character then
            ScanForClanEyesRinnegan()
            updateInfoLabel()
        end
    end
end)

print("Ninja Civilization Cheat Menu v5 loaded.")
