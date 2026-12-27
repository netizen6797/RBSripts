-- Build Your Anime Team - Draft Helper
-- Сканирует карточки на экране и подсвечивает сильнейшего / слабейшего персонажа

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local playerGui = LocalPlayer:WaitForChild("PlayerGui")

local oldGui = playerGui:FindFirstChild("AnimeDraftHelper")
if oldGui then oldGui:Destroy() end

-- ==================== БАЗА ПЕРСОНАЖЕЙ ====================
-- score: чем больше, тем сильнее
local GROUPS = {
    Divine = { ["SSS+"] = 10000, ["SSS"] = 9000, ["SSS-"] = 8000 },
    Mythic = { ["SS+"] = 7000, ["SS"] = 6000, ["SS-"] = 5000 },
    Legendary = { ["S+"] = 4000, ["S"] = 3500, ["S-"] = 3000 },
    Epic = { ["A+"] = 2500, ["A"] = 2200, ["A-"] = 2000 },
    Rare = { ["B+"] = 1600, ["B"] = 1400, ["B-"] = 1200 },
    Uncommon = { ["C+"] = 900, ["C"] = 700, ["C-"] = 500 },
    Common = { ["D"] = 200 },
}

local CHAR_DB = {}

local function addChar(name, tier, order)
    local group = "Unknown"
    for g, tiers in pairs(GROUPS) do
        if tiers[tier] then
            group = g
            break
        end
    end
    local base = 0
    for g, tiers in pairs(GROUPS) do
        if tiers[tier] then base = tiers[tier]; break end
    end
    local score = base - ((order or 1) * 0.01)
    CHAR_DB[name] = { name = name, tier = tier, group = group, score = score }
end

-- SSS+
local sssp = {
    "Hajun", "Sai Akuto", "Yogiri Takatou"
}
for i, n in ipairs(sssp) do addChar(n, "SSS+", i) end

-- SSS
local sss = {
    "Anos Voldigoad", "Anti-Spiral", "Benimaru", "Diablo", "Gobta",
    "Granbell Rosso", "Lordgenome", "Rimuru", "Simon", "Veldanava", "Zeno"
}
for i, n in ipairs(sss) do addChar(n, "SSS", i) end

-- SSS-
local sssm = {
    "Beerus", "Belmod", "Champa", "Gogeta", "Grand Priest", "Guy Crimson",
    "Jiren", "Marcarira", "Marcarita", "Milim", "Pikachu", "Shin Reglia",
    "Super Shenron", "Vados", "Vegito", "Veldora", "Velzard", "Whis"
}
for i, n in ipairs(sssm) do addChar(n, "SSS-", i) end

-- SS+
local ssp = {
    "Acnologia", "Android 18", "Carrion", "Clayman", "Cooler", "Frieza",
    "Gilgamesh", "Gohan", "Goku", "Goku Black", "Granolah", "Hakurou",
    "Haumea", "Hit", "Ifrit", "Krillin", "Madoka Kaname", "Majin Buu",
    "Piccolo", "Ruminas Valentine", "Sailor Mars", "Sailor Moon", "Shinra",
    "Shizu", "Vegeta", "Zegion"
}
for i, n in ipairs(ssp) do addChar(n, "SS+", i) end

-- SS
local ss = {
    "Gabiru", "Geld", "Ichigo Kurosaki", "Misha Necron", "Pegasus Seiya",
    "Ranga", "Saitama", "Sosuke Aizen", "Toppo"
}
for i, n in ipairs(ss) do addChar(n, "SS", i) end

-- SS-
local ssm = {
    "Cell", "DIO", "Garou", "God", "Gotenks", "Jotaro Kujo",
    "Natsu Dragneel", "Sailor Jupiter", "Testarossa", "Yhwach"
}
for i, n in ipairs(ssm) do addChar(n, "SS-", i) end

-- S+
local sp = {
    "Gajeel Redfox", "Kaguya", "Laxus Dreyar", "Meliodas", "Naruto"
}
for i, n in ipairs(sp) do addChar(n, "S+", i) end

-- S
local s = {
    "Ban", "Boruto", "Diane", "Hagoromo Otsutsuki", "Hashirama",
    "Kakashi", "Kurama", "Madara", "Might Guy", "Minato", "Sung Jinwoo*"
}
for i, n in ipairs(s) do addChar(n, "S", i) end

-- S-
local sm = {
    "Asta", "Boros", "Eustass Kid", "Imu", "Kaido", "Lucius Zogratis",
    "Marshall D. Teach", "Sasuke", "Satoru Gojo", "St. Ethanbaron V. Nusjuro",
    "St. Topman Warcury", "Whitebeard", "Yuno", "Yuta Okkotsu"
}
for i, n in ipairs(sm) do addChar(n, "S-", i) end

-- A+
local ap = {
    "Ace", "Baraggan Louisenbairn", "Garp", "Hajime Kashimo", "Lucifero",
    "Maki Zenin", "Mask De Masculine", "Ryomen Sukuna*", "Sho Kusakabe",
    "Yamamoto Genryusai", "Zoro"
}
for i, n in ipairs(ap) do addChar(n, "A+", i) end

-- A
local a = {
    "Antares", "Rin Tohsaka", "Saber Alter"
}
for i, n in ipairs(a) do addChar(n, "A", i) end

-- A-
local am = {
    "Charlotte Roselei", "Coyote Starrk", "Gin Ichimaru", "Kozuki Oden",
    "Lilith", "Nacht Faust", "Rukia Kuchiki", "Shinji Hirako",
    "Ulquiorra Cifer", "William Vangeance", "Zenon Zogratis"
}
for i, n in ipairs(am) do addChar(n, "A-", i) end

-- B+
local bp = {
    "Genos", "Grimmjow", "Grimmjow Jaegerjaquez", "Katakuri*", "Liebe*",
    "Luck Voltia", "Lumiere Silvamillion Clover*", "Platinum S", "Sion (Instant Death)"
}
for i, n in ipairs(bp) do addChar(n, "B+", i) end

-- B
local b = {
    "Beelzebub", "Buddha", "Endeavor", "Hades", "Itachi Uchiha",
    "Meruem", "Poseidon", "Qin Shi Huang"
}
for i, n in ipairs(b) do addChar(n, "B", i) end

-- Алиасы (короткие имена)
local ALIASES = {
    ["yogiri"] = "Yogiri Takatou",
    ["anos"] = "Anos Voldigoad",
    ["rimuru"] = "Rimuru",
    ["itachi"] = "Itachi Uchiha",
    ["sukuna"] = "Ryomen Sukuna*",
    ["gojo"] = "Satoru Gojo",
    ["satoru gojo"] = "Satoru Gojo",
    ["aizen"] = "Sosuke Aizen",
    ["ichigo"] = "Ichigo Kurosaki",
    ["jinwoo"] = "Sung Jinwoo*",
    ["sailor moon"] = "Sailor Moon",
    ["sailor mars"] = "Sailor Mars",
    ["sailor jupiter"] = "Sailor Jupiter",
    ["anti spiral"] = "Anti-Spiral",
    ["grand priest"] = "Grand Priest",
    ["super shenron"] = "Super Shenron",
    ["goku black"] = "Goku Black",
}

-- ==================== НОРМАЛИЗАЦИЯ И ПОИСК ====================
local function normalize(s)
    s = tostring(s or ""):lower()
    s = s:gsub("ё", "е")
    s = s:gsub("ō", "o")
    s = s:gsub("ū", "u")
    s = s:gsub("ā", "a")
    s = s:gsub("%*", "")
    s = s:gsub("[^%wа-яё ]", " ")
    s = s:gsub("%s+", " ")
    return s:gsub("^%s*(.-)%s*$", "%1")
end

local NORM_DB = {}
for name, data in pairs(CHAR_DB) do
    NORM_DB[normalize(name)] = data
end
for alias, target in pairs(ALIASES) do
    local data = CHAR_DB[target]
    if data then
        NORM_DB[normalize(alias)] = data
    end
end

local function matchCharacter(text)
    local norm = normalize(text)
    if #norm < 3 then return nil end

    -- 1. точное совпадение
    if NORM_DB[norm] then
        return NORM_DB[norm]
    end

    -- 2. текст содержит имя персонажа (выбираем самое длинное совпадение)
    local best = nil
    local bestLen = 0
    for dbNorm, data in pairs(NORM_DB) do
        if #dbNorm >= 4 and norm:find(dbNorm, 1, true) then
            if #dbNorm > bestLen then
                bestLen = #dbNorm
                best = data
            end
        end
    end
    if best then return best end

    -- 3. имя персонажа содержит текст (если на карточке короткое имя)
    if #norm >= 4 then
        for dbNorm, data in pairs(NORM_DB) do
            if dbNorm:find(norm, 1, true) then
                return data
            end
        end
    end
    return nil
end

-- ==================== СОСТОЯНИЕ ====================
local State = {
    Enabled = true,
    WeakestMode = false,
}

local HighlightGui = nil
local BoxPool = {}
local BannerFrame = nil
local BannerLabel = nil
local StatusLabel = nil
local ScanBtn = nil

-- ==================== ГРАФИКА ПОДСВЕТКИ ====================
local function createOverlayGui()
    local gui = Instance.new("ScreenGui")
    gui.Name = "AnimeDraftHelperOverlay"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder = 999
    gui.Parent = playerGui
    HighlightGui = gui

    -- Баннер сверху
    local banner = Instance.new("Frame")
    banner.Name = "Banner"
    banner.Size = UDim2.new(0, 420, 0, 44)
    banner.Position = UDim2.new(0.5, -210, 0, 56)
    banner.BackgroundColor3 = Color3.fromRGB(5, 20, 40)
    banner.BackgroundTransparency = 0.12
    banner.BorderSizePixel = 0
    banner.Visible = false
    banner.ZIndex = 50
    banner.Parent = gui
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 10); c.Parent = banner
    local st = Instance.new("UIStroke"); st.Color = Color3.fromRGB(0, 220, 130); st.Thickness = 2; st.Parent = banner

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -16, 1, 0)
    lbl.Position = UDim2.new(0, 8, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 15
    lbl.Text = ""
    lbl.Parent = banner

    BannerFrame = banner
    BannerLabel = lbl
end

local function getBox(index)
    if BoxPool[index] then
        BoxPool[index].Visible = true
        return BoxPool[index]
    end
    local f = Instance.new("Frame")
    f.Name = "PickBox_" .. index
    f.BackgroundTransparency = 1
    f.BorderSizePixel = 0
    f.ZIndex = 40
    f.Visible = true
    f.Parent = HighlightGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = f

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(0, 255, 130)
    stroke.Thickness = 3
    stroke.Parent = f

    BoxPool[index] = f
    return f
end

local function hideAllBoxes()
    for _, box in pairs(BoxPool) do
        box.Visible = false
    end
end

-- ==================== ПОИСК КАРТОЧЕК НА ЭКРАНЕ ====================
local function isVisibleOnScreen(inst)
    local cur = inst
    while cur and cur ~= game do
        if cur:IsA("GuiObject") and not cur.Visible then
            return false
        end
        cur = cur.Parent
    end
    if inst:IsA("GuiObject") then
        local pos = inst.AbsolutePosition
        local size = inst.AbsoluteSize
        if size.X < 8 or size.Y < 8 then return false end
        local vp = Workspace.CurrentCamera.ViewportSize
        if pos.X + size.X < 0 or pos.Y + size.Y < 0 or pos.X > vp.X or pos.Y > vp.Y then
            return false
        end
    end
    return true
end

local function getCardRect(inst)
    local cur = inst
    local bestRect = {
        pos = inst.AbsolutePosition,
        size = inst.AbsoluteSize,
    }
    for i = 1, 4 do
        local p = cur.Parent
        if not p or not p:IsA("GuiObject") then break end
        local sz = p.AbsoluteSize
        local pos = p.AbsolutePosition
        -- Считаем карточкой, если размер адекватный (не весь экран и не слишком мелко)
        if sz.X >= 70 and sz.X <= 420 and sz.Y >= 70 and sz.Y <= 500 then
            bestRect = { pos = pos, size = sz }
        end
        cur = p
    end
    return bestRect
end

local function scanCharacterCards()
    local found = {}
    local seenRects = {}

    local function processGuiContainer(root)
        if not root then return end
        local ok, desc = pcall(function() return root:GetDescendants() end)
        if not ok then return end

        for _, obj in ipairs(desc) do
            if (obj:IsA("TextLabel") or obj:IsA("TextButton")) then
                local txt = obj.Text or ""
                if #txt > 0 and #txt < 80 and isVisibleOnScreen(obj) then
                    local data = matchCharacter(txt)
                    if data then
                        local rect = getCardRect(obj)
                        local key = math.floor(rect.pos.X / 60) .. "_" .. math.floor(rect.pos.Y / 60)
                        if not seenRects[key] then
                            seenRects[key] = true
                            table.insert(found, {
                                data = data,
                                pos = rect.pos,
                                size = rect.size,
                                rawText = txt,
                            })
                        end
                    end
                end
            elseif (obj:IsA("ImageLabel") or obj:IsA("ImageButton")) then
                -- Иногда имя лежит в Name или в дочернем TextLabel
                if isVisibleOnScreen(obj) then
                    local data = matchCharacter(obj.Name)
                    if data then
                        local rect = getCardRect(obj)
                        local key = math.floor(rect.pos.X / 60) .. "_" .. math.floor(rect.pos.Y / 60)
                        if not seenRects[key] then
                            seenRects[key] = true
                            table.insert(found, {
                                data = data,
                                pos = rect.pos,
                                size = rect.size,
                                rawText = obj.Name,
                            })
                        end
                    end
                end
            end
        end
    end

    processGuiContainer(playerGui)
    processGuiContainer(Workspace)

    return found
end

local function updateScan()
    hideAllBoxes()

    if not State.Enabled then
        BannerFrame.Visible = false
        StatusLabel.Text = "Подсказки: ВЫКЛ"
        return
    end

    local cards = scanCharacterCards()
    if #cards == 0 then
        BannerFrame.Visible = false
        StatusLabel.Text = "Персонажи не найдены на экране"
        return
    end

    -- Выбираем лучшего или худшего
    table.sort(cards, function(a, b)
        if State.WeakestMode then
            return a.data.score < b.data.score
        else
            return a.data.score > b.data.score
        end
    end)

    local best = cards[1]

    for i, card in ipairs(cards) do
        local box = getBox(i)
        box.Position = UDim2.fromOffset(card.pos.X, card.pos.Y)
        box.Size = UDim2.fromOffset(card.size.X, card.size.Y)
        local stroke = box:FindFirstChildOfClass("UIStroke")
        if stroke then
            if i == 1 then
                stroke.Color = State.WeakestMode
                    and Color3.fromRGB(255, 80, 80)
                    or Color3.fromRGB(0, 255, 130)
                stroke.Thickness = 4
            else
                stroke.Color = Color3.fromRGB(80, 150, 255)
                stroke.Thickness = 1
            end
        end
    end

    local prefix = State.WeakestMode and "СЛАБЕЙШИЙ" or "СИЛЬНЕЙШИЙ"
    BannerLabel.Text = string.format(
        "%s: %s  |  %s (%s)",
        prefix,
        best.data.name,
        best.data.tier,
        best.data.group
    )
    BannerFrame.Visible = true
    local st = BannerFrame:FindFirstChildOfClass("UIStroke")
    if st then
        st.Color = State.WeakestMode
            and Color3.fromRGB(255, 80, 80)
            or Color3.fromRGB(0, 255, 130)
    end

    StatusLabel.Text = string.format("Найдено: %d | Выбор: %s (%s)", #cards, best.data.name, best.data.tier)
end

-- ==================== UI МЕНЮ ====================
local function Corner(obj, r)
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r or 6); c.Parent = obj; return c
end
local function Stroke(obj, col, th)
    local s = Instance.new("UIStroke"); s.Color = col or Color3.new(1,1,1); s.Thickness = th or 1; s.Parent = obj; return s
end

local function MakeDraggable(frame, dragArea, onClick, exclude)
    local dragging, dragInput, dragStart, startPos, moved = false, nil, nil, nil, false
    dragArea.InputBegan:Connect(function(input)
        if exclude and input.Target then
            for _, ex in ipairs(exclude) do
                if input.Target == ex or input.Target:IsDescendantOf(ex) then return end
            end
        end
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true; moved = false; dragStart = input.Position; startPos = frame.Position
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

local function CreateMenu()
    local gui = Instance.new("ScreenGui")
    gui.Name = "AnimeDraftHelper"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = playerGui

    -- Плавающая кнопка HELP
    local floatBtn = Instance.new("TextButton")
    floatBtn.Size = UDim2.new(0, 56, 0, 56)
    floatBtn.Position = UDim2.new(0, 12, 0, 200)
    floatBtn.BackgroundColor3 = Color3.fromRGB(0, 90, 170)
    floatBtn.Text = "HELP"
    floatBtn.TextColor3 = Color3.new(1, 1, 1)
    floatBtn.Font = Enum.Font.GothamBold
    floatBtn.TextSize = 11
    floatBtn.Active = true
    floatBtn.ZIndex = 50
    floatBtn.Visible = false
    floatBtn.Parent = gui
    Corner(floatBtn, 28)
    Stroke(floatBtn, Color3.fromRGB(0, 200, 255), 2)

    -- Основное окно
    local main = Instance.new("Frame")
    main.Size = UDim2.new(0, 290, 0, 150)
    main.Position = UDim2.new(0.5, -145, 0.5, -75)
    main.BackgroundColor3 = Color3.fromRGB(5, 20, 40)
    main.BorderSizePixel = 0
    main.Active = true
    main.ZIndex = 2
    main.Parent = gui
    Corner(main, 10)
    Stroke(main, Color3.fromRGB(0, 170, 255), 2)

    local header = Instance.new("Frame")
    header.Size = UDim2.new(1, 0, 0, 30)
    header.BackgroundColor3 = Color3.fromRGB(0, 90, 170)
    header.BorderSizePixel = 0
    header.Active = true
    header.Parent = main
    Corner(header, 10)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -40, 1, 0)
    title.Position = UDim2.new(0, 8, 0, 0)
    title.BackgroundTransparency = 1
    title.Text = "ANIME DRAFT HELPER"
    title.TextColor3 = Color3.new(1, 1, 1)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 12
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
        main.Visible = false
        floatBtn.Visible = true
    end)

    MakeDraggable(floatBtn, floatBtn, function()
        main.Visible = true
        floatBtn.Visible = false
    end)

    MakeDraggable(main, header, nil, { closeBtn })

    -- Toggle подсказок
    local toggleBtn = Instance.new("TextButton")
    toggleBtn.Size = UDim2.new(1, -16, 0, 30)
    toggleBtn.Position = UDim2.new(0, 8, 0, 38)
    toggleBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 80)
    toggleBtn.Text = "Подсказки: ВКЛ"
    toggleBtn.TextColor3 = Color3.new(1, 1, 1)
    toggleBtn.Font = Enum.Font.GothamBold
    toggleBtn.TextSize = 12
    toggleBtn.Parent = main
    Corner(toggleBtn, 6)

    toggleBtn.MouseButton1Click:Connect(function()
        State.Enabled = not State.Enabled
        toggleBtn.Text = State.Enabled and "Подсказки: ВКЛ" or "Подсказки: ВЫКЛ"
        toggleBtn.BackgroundColor3 = State.Enabled
            and Color3.fromRGB(0, 150, 80)
            or Color3.fromRGB(80, 40, 40)
    end)

    -- Режим Сильнейший / Слабейший
    local modeBtn = Instance.new("TextButton")
    modeBtn.Size = UDim2.new(1, -16, 0, 30)
    modeBtn.Position = UDim2.new(0, 8, 0, 74)
    modeBtn.BackgroundColor3 = Color3.fromRGB(20, 70, 120)
    modeBtn.Text = "Режим: Сильнейший"
    modeBtn.TextColor3 = Color3.new(1, 1, 1)
    modeBtn.Font = Enum.Font.GothamBold
    modeBtn.TextSize = 12
    modeBtn.Parent = main
    Corner(modeBtn, 6)

    modeBtn.MouseButton1Click:Connect(function()
        State.WeakestMode = not State.WeakestMode
        modeBtn.Text = State.WeakestMode and "Режим: Слабейший" or "Режим: Сильнейший"
        modeBtn.BackgroundColor3 = State.WeakestMode
            and Color3.fromRGB(140, 40, 40)
            or Color3.fromRGB(20, 70, 120)
    end)

    -- Ручной скан
    ScanBtn = Instance.new("TextButton")
    ScanBtn.Size = UDim2.new(1, -16, 0, 26)
    ScanBtn.Position = UDim2.new(0, 8, 0, 110)
    ScanBtn.BackgroundColor3 = Color3.fromRGB(20, 70, 120)
    ScanBtn.Text = "Сканировать сейчас"
    ScanBtn.TextColor3 = Color3.new(1, 1, 1)
    ScanBtn.Font = Enum.Font.GothamBold
    ScanBtn.TextSize = 11
    ScanBtn.Parent = main
    Corner(ScanBtn, 6)
    ScanBtn.MouseButton1Click:Connect(function()
        updateScan()
    end)

    StatusLabel = Instance.new("TextLabel")
    StatusLabel.Size = UDim2.new(1, -16, 0, 0)
    StatusLabel.Position = UDim2.new(0, 8, 0, 138)
    StatusLabel.BackgroundTransparency = 1
    StatusLabel.Text = "Ожидание..."
    StatusLabel.TextColor3 = Color3.fromRGB(180, 220, 255)
    StatusLabel.Font = Enum.Font.Gotham
    StatusLabel.TextSize = 10
    StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
    StatusLabel.Parent = main
end

-- ==================== ЗАПУСК ====================
CreateMenu()
createOverlayGui()

task.spawn(function()
    while true do
        pcall(updateScan)
        task.wait(0.25)
    end
end)

print("Build Your Anime Team Draft Helper loaded.")
