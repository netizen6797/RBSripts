-- Murder Mystery Cheat v2
-- ESP ролей + Silent Aim с белым FOV кругом + умное наведение + проверка стен
-- Исправлено: origin выстрела больше не подменяется, поэтому пистолет стреляет

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local playerGui = LocalPlayer:WaitForChild("PlayerGui")

local unpackFn = table.unpack or unpack
local function pack(...)
    return { n = select("#", ...), ... }
end
local function unpack(t, i, j)
    return unpackFn(t, i or 1, j or t.n or #t)
end

local State = {
    ESP = true,
    SilentAim = true,
    ShowFOV = true,
    WallCheck = true,
    FOV = 120,
}

_G.MM = _G.MM or {}
_G.MM.State = State

for _, name in ipairs({ "MM_Cheat", "MM_Cheat_Overlay" }) do
    local old = playerGui:FindFirstChild(name)
    if old then old:Destroy() end
end

-- ==================== РОЛИ ====================
local function normalizeRole(s)
    if s == nil then return nil end
    local l = tostring(s):lower()
    if l:find("murder", 1, true) or l:find("killer", 1, true) then return "Murderer" end
    if l:find("sheriff", 1, true) or l:find("cop", 1, true) then return "Sheriff" end
    if l:find("innocent", 1, true) or l:find("civil", 1, true) then return "Innocent" end
    return nil
end

local function toolIsGun(name)
    local l = tostring(name or ""):lower()
    return l:find("gun", 1, true) or l:find("revolver", 1, true)
        or l:find("pistol", 1, true) or l:find("colt", 1, true)
        or l:find("magnum", 1, true) or l:find("sheriff", 1, true)
        or l:find("deagle", 1, true) or l:find("firearm", 1, true)
end

local function toolIsKnife(name)
    local l = tostring(name or ""):lower()
    return l:find("knife", 1, true) or l:find("dagger", 1, true)
        or l:find("blade", 1, true) or l:find("murder", 1, true)
        or l:find("killer", 1, true)
end

local function GetRole(player)
    if not player then return "Unknown" end
    local ok, attrs = pcall(function() return player:GetAttributes() end)
    if ok and type(attrs) == "table" then
        if attrs.IsMurderer == true or attrs.Murderer == true then return "Murderer" end
        if attrs.IsSheriff == true or attrs.Sheriff == true then return "Sheriff" end
        if attrs.IsInnocent == true or attrs.Innocent == true then return "Innocent" end
        for k, v in pairs(attrs) do
            local r = normalizeRole(k) or normalizeRole(v)
            if r then return r end
        end
    end
    local char = player.Character
    if char then
        local ok2, cattrs = pcall(function() return char:GetAttributes() end)
        if ok2 and type(cattrs) == "table" then
            if cattrs.IsMurderer == true or cattrs.Murderer == true then return "Murderer" end
            if cattrs.IsSheriff == true or cattrs.Sheriff == true then return "Sheriff" end
            if cattrs.IsInnocent == true or cattrs.Innocent == true then return "Innocent" end
            for k, v in pairs(cattrs) do
                local r = normalizeRole(k) or normalizeRole(v)
                if r then return r end
            end
        end
        for _, tool in ipairs(char:GetChildren()) do
            if tool:IsA("Tool") then
                if toolIsKnife(tool.Name) then return "Murderer" end
                if toolIsGun(tool.Name) then return "Sheriff" end
            end
        end
    end
    local bp = player:FindFirstChildOfClass("Backpack")
    if bp then
        for _, tool in ipairs(bp:GetChildren()) do
            if tool:IsA("Tool") then
                if toolIsKnife(tool.Name) then return "Murderer" end
                if toolIsGun(tool.Name) then return "Sheriff" end
            end
        end
    end
    if player.Team then
        local r = normalizeRole(player.Team.Name)
        if r then return r end
    end
    for _, obj in ipairs(player:GetDescendants()) do
        if obj:IsA("ValueBase") then
            local r = normalizeRole(obj.Name) or normalizeRole(obj.Value)
            if r then return r end
        end
    end
    return "Unknown"
end

local function RoleColor(role)
    if role == "Murderer" then return Color3.fromRGB(255, 40, 40) end
    if role == "Sheriff" then return Color3.fromRGB(40, 120, 255) end
    if role == "Innocent" then return Color3.fromRGB(40, 255, 80) end
    return Color3.fromRGB(180, 180, 180)
end

-- ==================== ПРОВЕРКА СТЕН ====================
local function IsVisible(origin, targetPos, targetChar)
    local dir = targetPos - origin
    if dir.Magnitude < 0.1 then return true end
    local ok, result = pcall(function()
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = { LocalPlayer.Character, targetChar, Workspace.CurrentCamera }
        return Workspace:Raycast(origin, dir, params)
    end)
    if not ok then return true end
    if result then
        local inst = result.Instance
        if inst and inst.Transparency < 0.95 then
            return false
        end
    end
    return true
end

-- ==================== ВЫБОР ЦЕЛИ ====================
local function GetLocalRole()
    return GetRole(LocalPlayer)
end

local function GetTarget()
    local myRole = GetLocalRole()
    if myRole == "Innocent" or myRole == "Unknown" then return nil end
    local camera = Workspace.CurrentCamera
    if not camera then return nil end
    local origin = camera.CFrame.Position
    local vp = camera.ViewportSize
    local center = Vector2.new(vp.X / 2, vp.Y / 2)
    local best = nil
    local bestDist = math.huge

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local role = GetRole(player)
            local allowed = false
            if myRole == "Sheriff" then
                allowed = (role == "Murderer")
            elseif myRole == "Murderer" then
                allowed = true
            end
            if allowed then
                local char = player.Character
                if char then
                    local hum = char:FindFirstChildOfClass("Humanoid")
                    if hum and hum.Health > 0 then
                        local part = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
                        if part then
                            local pos = part.Position
                            local sp, onScreen = camera:WorldToViewportPoint(pos)
                            if onScreen and sp.Z > 0 then
                                local dist2d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                                if dist2d <= State.FOV then
                                    local dir = pos - origin
                                    if dir.Magnitude > 0.5 then
                                        local dot = dir.Unit:Dot(camera.CFrame.LookVector)
                                        if dot > 0.05 then
                                            local visible = true
                                            if State.WallCheck then
                                                visible = IsVisible(origin, pos, char)
                                            end
                                            if visible and dist2d < bestDist then
                                                bestDist = dist2d
                                                best = { part = part, char = char, player = player, pos = pos, role = role }
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    return best
end

_G.MM.GetTarget = GetTarget

-- ==================== SILENT AIM ARGS ====================
local function getAimOrigin()
    local char = LocalPlayer.Character
    if char then
        local head = char:FindFirstChild("Head")
        if head then return head.Position end
        local root = char:FindFirstChild("HumanoidRootPart")
        if root then return root.Position end
    end
    local cam = Workspace.CurrentCamera
    if cam then return cam.CFrame.Position end
    return Vector3.new(0, 0, 0)
end

local function isOriginLike(v, localOrigin)
    return (v - localOrigin).Magnitude < 30
end

local function redirectVector(v, targetPos, localOrigin, isFirstOriginCandidate)
    -- Если это похоже на origin (позиция ствола/игрока), не трогаем
    if isFirstOriginCandidate and isOriginLike(v, localOrigin) then
        return v, false
    end
    -- Если вектор короткий (unit-направление)
    if v.Magnitude <= 5 then
        return (targetPos - localOrigin).Unit, true
    end
    -- Если это точка попадания / направление на цель
    return targetPos, true
end

function _G.MM.ProcessArgs(self, method, args)
    local name = ""
    pcall(function() name = self.Name or "" end)
    if name == "" then pcall(function() name = self:GetFullName() end) end
    local nl = tostring(name):lower()
    local keywords = {"shoot","fire","gun","pistol","revolver","bullet","projectile","attack","hit","knife","slash","stab","throw","shot","damage","weapon"}
    local ok = false
    for _, kw in ipairs(keywords) do
        if nl:find(kw, 1, true) then ok = true; break end
    end
    if not ok then return nil end

    local target = GetTarget()
    if not target then return nil end
    local camera = Workspace.CurrentCamera
    if not camera then return nil end
    local targetPos = target.pos
    local localOrigin = getAimOrigin()

    local newArgs = {}
    local replacedAny = false

    -- Собираем индексы Vector3 / CFrame на верхнем уровне
    local vecIdx = {}
    for i = 1, (args.n or #args) do
        local v = args[i]
        if typeof(v) == "Vector3" or typeof(v) == "CFrame" then
            vecIdx[#vecIdx + 1] = i
        end
    end

    for i = 1, (args.n or #args) do
        local v = args[i]
        if typeof(v) == "Vector3" then
            if #vecIdx == 1 then
                -- Один вектор: это направление или hitPos
                local originGuess = localOrigin
                if v.Magnitude <= 5 then
                    newArgs[i] = (targetPos - originGuess).Unit
                else
                    newArgs[i] = targetPos
                end
                replacedAny = true
            elseif #vecIdx >= 2 then
                if i == vecIdx[1] then
                    -- Первый вектор: если это origin — оставляем, иначе заменяем
                    if isOriginLike(v, localOrigin) then
                        newArgs[i] = v
                    else
                        local nv, rep = redirectVector(v, targetPos, localOrigin, false)
                        newArgs[i] = nv
                        if rep then replacedAny = true end
                    end
                elseif i == vecIdx[2] then
                    -- Второй вектор: направление или точка попадания
                    local firstV = args[vecIdx[1]]
                    local originForCalc = firstV
                    if isOriginLike(v, localOrigin) and not isOriginLike(firstV, localOrigin) then
                        -- Перепутан порядок: второй — origin, тогда меняем первый
                        originForCalc = v
                        if firstV.Magnitude <= 5 then
                            newArgs[i] = v
                            newArgs[vecIdx[1]] = (targetPos - v).Unit
                        else
                            newArgs[i] = v
                            newArgs[vecIdx[1]] = targetPos
                        end
                        replacedAny = true
                    else
                        if v.Magnitude <= 5 then
                            newArgs[i] = (targetPos - originForCalc).Unit
                        else
                            newArgs[i] = targetPos
                        end
                        replacedAny = true
                    end
                else
                    newArgs[i] = v
                end
            end
        elseif typeof(v) == "CFrame" then
            newArgs[i] = CFrame.lookAt(v.Position, targetPos)
            replacedAny = true
        elseif type(v) == "table" then
            local nt = {}
            local modified = false
            for k, tv in pairs(v) do
                if typeof(tv) == "Vector3" then
                    if tv.Magnitude <= 5 then
                        nt[k] = (targetPos - localOrigin).Unit
                    else
                        nt[k] = targetPos
                    end
                    modified = true
                elseif typeof(tv) == "CFrame" then
                    nt[k] = CFrame.lookAt(tv.Position, targetPos)
                    modified = true
                else
                    nt[k] = tv
                end
            end
            newArgs[i] = nt
            if modified then replacedAny = true end
        else
            newArgs[i] = v
        end
    end

    if not replacedAny then return nil end
    newArgs.n = args.n or #newArgs
    return newArgs
end

-- ==================== ХУК ====================
if type(hookmetamethod) == "function" and type(getnamecallmethod) == "function" and not _G.MM_HOOKED then
    _G.MM_HOOKED = true
    local oldNamecall
    oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
        local method = getnamecallmethod()
        if method == "FireServer" or method == "InvokeServer" then
            local mm = _G.MM
            if mm and mm.State and mm.State.SilentAim and mm.ProcessArgs then
                local okType, isRemote = pcall(function()
                    return self:IsA("RemoteEvent") or self:IsA("RemoteFunction") or self.ClassName == "UnreliableRemoteEvent"
                end)
                if okType and isRemote then
                    local args = pack(...)
                    local okProc, newArgs = pcall(mm.ProcessArgs, self, method, args)
                    if okProc and newArgs then
                        local okCall, r1, r2, r3, r4, r5, r6, r7, r8
                        if method == "InvokeServer" then
                            r1, r2, r3, r4, r5, r6, r7, r8 = oldNamecall(self, unpack(newArgs, 1, newArgs.n))
                            return r1, r2, r3, r4, r5, r6, r7, r8
                        else
                            return oldNamecall(self, unpack(newArgs, 1, newArgs.n))
                        end
                    end
                end
            end
        end
        return oldNamecall(self, ...)
    end)
end

-- ==================== FOV КРУГ ====================
local overlayGui = Instance.new("ScreenGui")
overlayGui.Name = "MM_Cheat_Overlay"
overlayGui.ResetOnSpawn = false
overlayGui.IgnoreGuiInset = true
overlayGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
overlayGui.DisplayOrder = 5
overlayGui.Parent = playerGui

local fovCircle = Instance.new("Frame")
fovCircle.Name = "FOVCircle"
fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
fovCircle.Position = UDim2.new(0.5, 0, 0.5, 0)
fovCircle.Size = UDim2.fromOffset(State.FOV * 2, State.FOV * 2)
fovCircle.BackgroundTransparency = 1
fovCircle.BorderSizePixel = 0
fovCircle.ZIndex = 10
fovCircle.Parent = overlayGui
local fovCorner = Instance.new("UICorner")
fovCorner.CornerRadius = UDim.new(1, 0)
fovCorner.Parent = fovCircle
local fovStroke = Instance.new("UIStroke")
fovStroke.Color = Color3.new(1, 1, 1)
fovStroke.Thickness = 2
fovStroke.Transparency = 0.1
fovStroke.Parent = fovCircle

local function updateFOVCircle()
    fovCircle.Size = UDim2.fromOffset(State.FOV * 2, State.FOV * 2)
    fovCircle.Visible = State.SilentAim and State.ShowFOV
end
updateFOVCircle()

-- ==================== ESP ====================
local function updateESP()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local char = player.Character
            if char then
                local hl = char:FindFirstChild("MM_ESP_HL")
                if not hl then
                    hl = Instance.new("Highlight")
                    hl.Name = "MM_ESP_HL"
                    hl.FillTransparency = 0.7
                    hl.OutlineTransparency = 0
                    hl.Parent = char
                end
                local role = GetRole(player)
                local color = RoleColor(role)
                hl.FillColor = color
                hl.OutlineColor = color
                hl.Enabled = State.ESP

                local head = char:FindFirstChild("Head")
                if head then
                    local bb = head:FindFirstChild("MM_ESP_BB")
                    if not bb then
                        bb = Instance.new("BillboardGui")
                        bb.Name = "MM_ESP_BB"
                        bb.Size = UDim2.new(0, 120, 0, 30)
                        bb.StudsOffset = Vector3.new(0, 2.5, 0)
                        bb.AlwaysOnTop = true
                        bb.Adornee = head
                        bb.Parent = head
                        local lbl = Instance.new("TextLabel")
                        lbl.Name = "RoleLabel"
                        lbl.Size = UDim2.new(1, 0, 1, 0)
                        lbl.BackgroundTransparency = 1
                        lbl.Font = Enum.Font.GothamBold
                        lbl.TextSize = 14
                        lbl.TextStrokeTransparency = 0.5
                        lbl.Parent = bb
                    end
                    local lbl = bb:FindFirstChild("RoleLabel")
                    if lbl then
                        lbl.Text = role
                        lbl.TextColor3 = color
                    end
                    bb.Enabled = State.ESP
                end
            end
        end
    end
end

-- ==================== UI ====================
local function Corner(obj, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 6)
    c.Parent = obj
    return c
end

local function Stroke(obj, col, th)
    local s = Instance.new("UIStroke")
    s.Color = col or Color3.new(1, 1, 1)
    s.Thickness = th or 1
    s.Parent = obj
    return s
end

local function MakeDraggable(frame, dragArea, onClick, exclude)
    local dragging, dragInput, dragStart, startPos, moved = false, nil, nil, nil, false
    dragArea.InputBegan:Connect(function(input)
        if exclude and input.Target then
            for _, ex in ipairs(exclude) do
                if input.Target == ex or (input.Target and input.Target:IsDescendantOf(ex)) then return end
            end
        end
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            moved = false
            dragStart = input.Position
            startPos = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    if not moved and onClick then onClick() end
                end
            end)
        end
    end)
    dragArea.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            if math.abs(delta.X) > 6 or math.abs(delta.Y) > 6 then moved = true end
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

local menuGui = Instance.new("ScreenGui")
menuGui.Name = "MM_Cheat"
menuGui.ResetOnSpawn = false
menuGui.IgnoreGuiInset = true
menuGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
menuGui.DisplayOrder = 10
menuGui.Parent = playerGui

local floatBtn = Instance.new("TextButton")
floatBtn.Name = "FloatingMenuBtn"
floatBtn.Size = UDim2.new(0, 58, 0, 58)
floatBtn.Position = UDim2.new(0, 12, 0, 190)
floatBtn.BackgroundColor3 = Color3.fromRGB(0, 90, 170)
floatBtn.Text = "MENU"
floatBtn.TextColor3 = Color3.new(1, 1, 1)
floatBtn.Font = Enum.Font.GothamBold
floatBtn.TextSize = 11
floatBtn.Active = true
floatBtn.ZIndex = 60
floatBtn.Visible = false
floatBtn.Parent = menuGui
Corner(floatBtn, 29)
Stroke(floatBtn, Color3.fromRGB(0, 200, 255), 2)

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 270, 0, 260)
mainFrame.Position = UDim2.new(0.5, -135, 0.5, -130)
mainFrame.BackgroundColor3 = Color3.fromRGB(5, 20, 40)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.ZIndex = 20
mainFrame.Parent = menuGui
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
title.Size = UDim2.new(1, -66, 1, 0)
title.Position = UDim2.new(0, 8, 0, 0)
title.BackgroundTransparency = 1
title.Text = "MURDER MYSTERY CHEAT"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 11
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 24, 0, 24)
closeBtn.Position = UDim2.new(1, -27, 0, 3)
closeBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 13
closeBtn.Parent = header
Corner(closeBtn, 5)

closeBtn.MouseButton1Click:Connect(function()
    mainFrame.Visible = false
    floatBtn.Visible = true
end)

MakeDraggable(floatBtn, floatBtn, function()
    mainFrame.Visible = true
    floatBtn.Visible = false
end)
MakeDraggable(mainFrame, header, nil, { closeBtn })

local function makeToggle(y, text, getVal, setVal)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -16, 0, 28)
    btn.Position = UDim2.new(0, 8, 0, y)
    btn.BackgroundColor3 = Color3.fromRGB(20, 70, 120)
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    btn.Parent = mainFrame
    Corner(btn, 6)
    local function refresh()
        btn.Text = text .. ": " .. (getVal() and "ВКЛ" or "ВЫКЛ")
        btn.BackgroundColor3 = getVal() and Color3.fromRGB(0, 150, 80) or Color3.fromRGB(80, 40, 40)
    end
    btn.MouseButton1Click:Connect(function()
        setVal(not getVal())
        refresh()
    end)
    refresh()
    return btn
end

makeToggle(38, "ESP ролей", function() return State.ESP end, function(v) State.ESP = v end)
makeToggle(70, "Silent Aim", function() return State.SilentAim end, function(v)
    State.SilentAim = v
    updateFOVCircle()
end)
makeToggle(102, "FOV круг", function() return State.ShowFOV end, function(v)
    State.ShowFOV = v
    updateFOVCircle()
end)
makeToggle(134, "Не через стены", function() return State.WallCheck end, function(v) State.WallCheck = v end)

local fovMinus = Instance.new("TextButton")
fovMinus.Size = UDim2.new(0, 34, 0, 26)
fovMinus.Position = UDim2.new(0, 8, 0, 170)
fovMinus.BackgroundColor3 = Color3.fromRGB(20, 70, 120)
fovMinus.Text = "-"
fovMinus.TextColor3 = Color3.new(1, 1, 1)
fovMinus.Font = Enum.Font.GothamBold
fovMinus.TextSize = 14
fovMinus.Parent = mainFrame
Corner(fovMinus, 6)

local fovLabel = Instance.new("TextLabel")
fovLabel.Size = UDim2.new(1, -80, 0, 26)
fovLabel.Position = UDim2.new(0, 48, 0, 170)
fovLabel.BackgroundTransparency = 1
fovLabel.Text = "FOV: " .. tostring(State.FOV)
fovLabel.TextColor3 = Color3.new(1, 1, 1)
fovLabel.Font = Enum.Font.GothamBold
fovLabel.TextSize = 12
fovLabel.Parent = mainFrame

local fovPlus = Instance.new("TextButton")
fovPlus.Size = UDim2.new(0, 34, 0, 26)
fovPlus.Position = UDim2.new(1, -42, 0, 170)
fovPlus.BackgroundColor3 = Color3.fromRGB(20, 70, 120)
fovPlus.Text = "+"
fovPlus.TextColor3 = Color3.new(1, 1, 1)
fovPlus.Font = Enum.Font.GothamBold
fovPlus.TextSize = 14
fovPlus.Parent = mainFrame
Corner(fovPlus, 6)

fovMinus.MouseButton1Click:Connect(function()
    State.FOV = math.max(40, State.FOV - 20)
    fovLabel.Text = "FOV: " .. tostring(State.FOV)
    updateFOVCircle()
end)
fovPlus.MouseButton1Click:Connect(function()
    State.FOV = math.min(600, State.FOV + 20)
    fovLabel.Text = "FOV: " .. tostring(State.FOV)
    updateFOVCircle()
end)

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, -16, 0, 36)
statusLabel.Position = UDim2.new(0, 8, 0, 204)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "Роль: ? | Цель: ?"
statusLabel.TextColor3 = Color3.fromRGB(180, 220, 255)
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextSize = 10
statusLabel.TextXAlignment = Enum.TextXAlignment.Left
statusLabel.TextWrapped = true
statusLabel.Parent = mainFrame

local function updateStatus()
    local myRole = GetLocalRole()
    local target = GetTarget()
    local tstr = target and (target.role .. " (" .. target.player.Name .. ")") or "нет"
    statusLabel.Text = string.format("Роль: %s | Цель: %s", myRole, tstr)
end

-- ==================== ЦИКЛ ====================
task.spawn(function()
    while true do
        pcall(updateESP)
        pcall(updateStatus)
        task.wait(0.2)
    end
end)

print("Murder Mystery Cheat v2 loaded.")
