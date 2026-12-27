-- Build Your Anime Team - Draft Helper v4
-- Читает ТОЛЬКО 6 центральных карточек выбора (игнорирует уже выбранных слева/справа)

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local playerGui = LocalPlayer:WaitForChild("PlayerGui")

for _, name in ipairs({ "AnimeDraftHelper", "AnimeDraftHelperOverlay" }) do
    local old = playerGui:FindFirstChild(name)
    if old then old:Destroy() end
end

-- ==================== ТИРЫ ====================
local GROUPS = {
    Divine    = { ["SSS+"] = 10000, ["SSS"] = 9000, ["SSS-"] = 8000 },
    Mythic    = { ["SS+"] = 7000, ["SS"] = 6000, ["SS-"] = 5000 },
    Legendary = { ["S+"] = 4000, ["S"] = 3500, ["S-"] = 3000 },
    Epic      = { ["A+"] = 2500, ["A"] = 2200, ["A-"] = 2000 },
    Rare      = { ["B+"] = 1600, ["B"] = 1400, ["B-"] = 1200 },
    Uncommon  = { ["C+"] = 900, ["C"] = 700, ["C-"] = 500 },
    Common    = { ["D"] = 200 },
}

local GROUP_SCORE = {
    DIVINE = 9000, MYTHIC = 6500, LEGENDARY = 3800,
    EPIC = 2300, RARE = 1500, UNCOMMON = 800, COMMON = 250,
}

local CHAR_DB = {}

local function addChar(name, tier, order)
    local group, base = "Unknown", 0
    for g, tiers in pairs(GROUPS) do
        if tiers[tier] then
            group = g
            base = tiers[tier]
            break
        end
    end
    CHAR_DB[name] = {
        name = name,
        tier = tier,
        group = group,
        score = base - ((order or 1) * 0.01),
    }
end

-- SSS+
for i, n in ipairs({ "Hajun", "Sai Akuto", "Yogiri Takatou" }) do addChar(n, "SSS+", i) end
-- SSS
for i, n in ipairs({
    "Anos Voldigoad", "Anti-Spiral", "Benimaru", "Diablo", "Gobta",
    "Granbell Rosso", "Lordgenome", "Rimuru", "Simon", "Veldanava", "Zeno"
}) do addChar(n, "SSS", i) end
-- SSS-
for i, n in ipairs({
    "Beerus", "Belmod", "Champa", "Gogeta", "Grand Priest", "Guy Crimson",
    "Jiren", "Marcarita", "Milim", "Pikachu", "Shin Reglia", "Super Shenron",
    "Vados", "Vegito", "Veldora", "Velzard", "Whis"
}) do addChar(n, "SSS-", i) end
-- SS+
for i, n in ipairs({
    "Acnologia", "Android 18", "Carrion", "Clayman", "Cooler", "Frieza",
    "Gilgamesh", "Gohan", "Goku", "Goku Black", "Granolah", "Hakurou",
    "Haumea", "Hit", "Ifrit", "Krillin", "Madoka Kaname", "Majin Buu",
    "Piccolo", "Ruminas Valentine", "Sailor Mars", "Sailor Moon", "Shinra",
    "Shizu", "Vegeta", "Zegion"
}) do addChar(n, "SS+", i) end
-- SS
for i, n in ipairs({
    "Gabiru", "Geld", "Ichigo Kurosaki", "Misha Necron", "Pegasus Seiya",
    "Ranga", "Saitama", "Sosuke Aizen", "Toppo"
}) do addChar(n, "SS", i) end
-- SS-
for i, n in ipairs({
    "Cell", "DIO", "Garou", "God", "Gotenks", "Jotaro Kujo",
    "Natsu Dragneel", "Sailor Jupiter", "Testarossa", "Yhwach"
}) do addChar(n, "SS-", i) end
-- S+
for i, n in ipairs({
    "Gajeel Redfox", "Kaguya", "Laxus Dreyar", "Meliodas", "Naruto"
}) do addChar(n, "S+", i) end
-- S
for i, n in ipairs({
    "Ban", "Boruto", "Diane", "Hagoromo Otsutsuki", "Hashirama",
    "Kakashi", "Kurama", "Madara", "Might Guy", "Minato", "Sung Jinwoo*"
}) do addChar(n, "S", i) end
-- S-
for i, n in ipairs({
    "Asta", "Boros", "Eustass Kid", "Imu", "Kaido", "Lucius Zogratis",
    "Marshall D. Teach", "Sasuke", "Satoru Gojo", "St. Ethanbaron V. Nusjuro",
    "St. Topman Warcury", "Whitebeard", "Yuno", "Yuta Okkotsu"
}) do addChar(n, "S-", i) end
-- A+
for i, n in ipairs({
    "Ace", "Baraggan Louisenbairn", "Garp", "Hajime Kashimo", "Lucifero",
    "Maki Zenin", "Mask De Masculine", "Ryomen Sukuna*", "Sho Kusakabe",
    "Yamamoto Genryusai", "Zoro"
}) do addChar(n, "A+", i) end
-- A
for i, n in ipairs({ "Antares", "Rin Tohsaka", "Saber Alter", "Saber (Artoria)" }) do addChar(n, "A", i) end
-- A-
for i, n in ipairs({
    "Charlotte Roselei", "Coyote Starrk", "Gin Ichimaru", "Kozuki Oden",
    "Lilith", "Nacht Faust", "Rukia Kuchiki", "Shinji Hirako",
    "Ulquiorra Cifer", "William Vangeance", "Zenon Zogratis"
}) do addChar(n, "A-", i) end
-- B+
for i, n in ipairs({
    "Genos", "Grimmjow Jaegerjaquez", "Katakuri*", "Liebe*", "Luck Voltia",
    "Lumiere Silvamillion Clover*", "Platinum S", "Sion (Instant Death)"
}) do addChar(n, "B+", i) end
-- B
for i, n in ipairs({
    "Beelzebub", "Buddha", "Endeavor", "Hades", "Itachi Uchiha",
    "Meruem", "Poseidon", "Qin Shi Huang"
}) do addChar(n, "B", i) end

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
    ["kashimo"] = "Hajime Kashimo",
}

-- ==================== НОРМАЛИЗАЦИЯ ====================
local function normalize(s)
    s = tostring(s or ""):lower()
    s = s:gsub("ё", "е")
    s = s:gsub("ō", "o")
    s = s:gsub("ū", "u")
    s = s:gsub("ā", "a")
    s = s:gsub("%*", "")
    s = s:gsub("[^%wа-яё ]", " ")
    s = s:gsub("%s+", " ")
    return (s:gsub("^%s*(.-)%s*$", "%1"))
end

local NORM_DB = {}
for name, data in pairs(CHAR_DB) do
    NORM_DB[normalize(name)] = data
end
for alias, target in pairs(ALIASES) do
    if CHAR_DB[target] then
        NORM_DB[normalize(alias)] = CHAR_DB[target]
    end
end

local function matchCharacter(text)
    local norm = normalize(text)
    if #norm < 3 then return nil end
    if NORM_DB[norm] then return NORM_DB[norm] end

    local best, bestLen = nil, 0
    for dbNorm, data in pairs(NORM_DB) do
        if #dbNorm >= 4 and norm:find(dbNorm, 1, true) then
            if #dbNorm > bestLen then
                bestLen = #dbNorm
                best = data
            end
        end
    end
    if best then return best end

    if #norm >= 4 then
        for dbNorm, data in pairs(NORM_DB) do
            if dbNorm:find(norm, 1, true) then
                return data
            end
        end
    end
    return nil
end

local function detectTierFromText(text)
    local l = tostring(text or ""):lower()
    for groupName, baseScore in pairs(GROUP_SCORE) do
        if l:find(groupName:lower(), 1, true) then
            return { name = groupName, group = groupName, score = baseScore }
        end
    end
    return nil
end

-- ==================== СОСТОЯНИЕ ====================
local State = {
    Enabled = true,
    WeakestMode = false,
}

local HighlightGui
local BoxPool = {}
local BannerFrame, BannerLabel, StatusLabel

-- ==================== UI УТИЛИТЫ ====================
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
                if input.Target == ex or input.Target:IsDescendantOf(ex) then return end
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
                    if not moved and onClick then onClick() end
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
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
end

-- ==================== ОВЕРЛЕЙ ====================
local function createOverlayGui()
    local gui = Instance.new("ScreenGui")
    gui.Name = "AnimeDraftHelperOverlay"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder = 5
    gui.Parent = playerGui
    HighlightGui = gui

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
    Corner(banner, 10)
    Stroke(banner, Color3.fromRGB(0, 220, 130), 2)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -16, 1, 0)
    lbl.Position = UDim2.new(0, 8, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = Color3.new(1, 1, 1)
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
    Corner(f, 8)
    Stroke(f, Color3.fromRGB(0, 255, 130), 3)
    BoxPool[index] = f
    return f
end

local function hideAllBoxes()
    for _, box in pairs(BoxPool) do
        box.Visible = false
    end
end

-- ==================== СКАНИРОВАНИЕ ТОЛЬКО ЦЕНТРА ====================
local function isVisibleOnScreen(inst, vp)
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
        if pos.X + size.X < 0 or pos.Y + size.Y < 0 or pos.X > vp.X or pos.Y > vp.Y then
            return false
        end
    end
    return true
end

-- Ищем именно прямоугольник карточки в центральной сетке 3x2
local function getCenterCardRect(inst, vp)
    local cur = inst
    local bestRect = nil
    for _ = 1, 5 do
        if not cur or not cur:IsA("GuiObject") then break end
        local sz = cur.AbsoluteSize
        local pos = cur.AbsolutePosition
        local wRatio = sz.X / vp.X
        local hRatio = sz.Y / vp.Y
        local cx = (pos.X + sz.X * 0.5) / vp.X
        local cy = (pos.Y + sz.Y * 0.5) / vp.Y

        -- Размер как у карточки в центре
        local sizeOk = wRatio >= 0.09 and wRatio <= 0.21
            and hRatio >= 0.16 and hRatio <= 0.32
        -- Центр 6 карточек: X 32.5%..67.5%, Y 20%..82%
        local posOk = cx >= 0.325 and cx <= 0.675
            and cy >= 0.20 and cy <= 0.82

        if sizeOk and posOk then
            bestRect = { pos = pos, size = sz, cx = cx, cy = cy }
            break
        end
        cur = cur.Parent
    end
    return bestRect
end

local function scanCenterSixCards()
    local vp = Workspace.CurrentCamera.ViewportSize
    if vp.X <= 0 or vp.Y <= 0 then return {} end

    local slots = {} -- ключ сетки -> данные карточки

    local function processRoot(root)
        if not root then return end
        local ok, desc = pcall(function() return root:GetDescendants() end)
        if not ok then return end

        for _, obj in ipairs(desc) do
            if (obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("ImageLabel") or obj:IsA("ImageButton")) then
                if isVisibleOnScreen(obj, vp) then
                    local rect = getCenterCardRect(obj, vp)
                    if rect then
                        -- Ключ слота из 6 ячеек (3 колонки x 2 ряда)
                        local slotCol = math.clamp(math.floor((rect.cx - 0.325) / (0.35 / 3)), 0, 2)
                        local slotRow = math.clamp(math.floor((rect.cy - 0.20) / (0.62 / 2)), 0, 1)
                        local key = slotRow .. "_" .. slotCol

                        if not slots[key] then
                            slots[key] = {
                                pos = rect.pos,
                                size = rect.size,
                                texts = {},
                                charData = nil,
                                tierData = nil,
                            }
                        end
                        local slot = slots[key]

                        local txt = ""
                        if obj:IsA("TextLabel") or obj:IsA("TextButton") then
                            txt = obj.Text or ""
                        else
                            txt = obj.Name or ""
                        end

                        if #txt > 0 and #txt < 80 then
                            slot.texts[#slot.texts + 1] = txt
                            local matched = matchCharacter(txt)
                            if matched then
                                if not slot.charData then
                                    slot.charData = matched
                                end
                            end
                            local tierMatched = detectTierFromText(txt)
                            if tierMatched then
                                slot.tierData = tierMatched
                            end
                        end
                    end
                end
            end
        end
    end

    processRoot(playerGui)
    processRoot(Workspace)

    local result = {}
    for _, slot in pairs(slots) do
        -- Если персонаж не в базе, но на карточке виден тир (например COMMON), берём его
        local data = slot.charData
        if not data then
            local fallbackTier = slot.tierData and slot.tierData.group or "COMMON"
            local fallbackScore = GROUP_SCORE[fallbackTier] or 250
            data = {
                name = slot.texts[1] or "Unknown",
                tier = fallbackTier,
                group = fallbackTier,
                score = fallbackScore,
            }
        end
        result[#result + 1] = {
            data = data,
            pos = slot.pos,
            size = slot.size,
            rawText = table.concat(slot.texts, " | "),
        }
    end

    return result
end

local function updateScan()
    hideAllBoxes()

    if not State.Enabled then
        BannerFrame.Visible = false
        if StatusLabel then StatusLabel.Text = "Подсказки: ВЫКЛ" end
        return
    end

    local cards = scanCenterSixCards()
    if #cards == 0 then
        BannerFrame.Visible = false
        if StatusLabel then StatusLabel.Text = "Центральные 6 карточек не найдены" end
        return
    end

    table.sort(cards, function(a, b)
        if State.WeakestMode then
            return a.data.score < b.data.score
        end
        return a.data.score > b.data.score
    end)

    local best = cards[1]

    for i, card in ipairs(cards) do
        local box = getBox(i)
        box.Position = UDim2.fromOffset(card.pos.X, card.pos.Y)
        box.Size = UDim2.fromOffset(card.size.X, card.size.Y)
        local st = box:FindFirstChildOfClass("UIStroke")
        if st then
            if i == 1 then
                st.Color = State.WeakestMode and Color3.fromRGB(255, 80, 80) or Color3.fromRGB(0, 255, 130)
                st.Thickness = 4
            else
                st.Color = Color3.fromRGB(80, 150, 255)
                st.Thickness = 1
            end
        end
    end

    local prefix = State.WeakestMode and "СЛАБЕЙШИЙ" or "СИЛЬНЕЙШИЙ"
    BannerLabel.Text = string.format(
        "%s: %s | %s (%s)",
        prefix, best.data.name, best.data.tier, best.data.group
    )
    BannerFrame.Visible = true
    local bst = BannerFrame:FindFirstChildOfClass("UIStroke")
    if bst then
        bst.Color = State.WeakestMode and Color3.fromRGB(255, 80, 80) or Color3.fromRGB(0, 255, 130)
    end

    if StatusLabel then
        StatusLabel.Text = string.format("Центр: %d карт | Выбор: %s (%s)", #cards, best.data.name, best.data.tier)
    end
end

-- ==================== МЕНЮ ====================
local function CreateMenu()
    local gui = Instance.new("ScreenGui")
    gui.Name = "AnimeDraftHelper"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder = 10
    gui.Parent = playerGui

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
    floatBtn.Parent = gui
    Corner(floatBtn, 29)
    Stroke(floatBtn, Color3.fromRGB(0, 200, 255), 2)

    local main = Instance.new("Frame")
    main.Name = "MainFrame"
    main.Size = UDim2.new(0, 290, 0, 162)
    main.Position = UDim2.new(0.5, -145, 0.5, -81)
    main.BackgroundColor3 = Color3.fromRGB(5, 20, 40)
    main.BorderSizePixel = 0
    main.Active = true
    main.ZIndex = 20
    main.Parent = gui
    Corner(main, 10)
    Stroke(main, Color3.fromRGB(0, 170, 255), 2)

    local header = Instance.new("Frame")
    header.Name = "Header"
    header.Size = UDim2.new(1, 0, 0, 30)
    header.BackgroundColor3 = Color3.fromRGB(0, 90, 170)
    header.BorderSizePixel = 0
    header.Active = true
    header.Parent = main
    Corner(header, 10)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -66, 1, 0)
    title.Position = UDim2.new(0, 8, 0, 0)
    title.BackgroundTransparency = 1
    title.Text = "ANIME DRAFT HELPER"
    title.TextColor3 = Color3.new(1, 1, 1)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 11
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = header

    local minBtn = Instance.new("TextButton")
    minBtn.Size = UDim2.new(0, 24, 0, 24)
    minBtn.Position = UDim2.new(1, -54, 0, 3)
    minBtn.BackgroundColor3 = Color3.fromRGB(220, 150, 0)
    minBtn.Text = "—"
    minBtn.TextColor3 = Color3.new(1, 1, 1)
    minBtn.Font = Enum.Font.GothamBold
    minBtn.TextSize = 14
    minBtn.Parent = header
    Corner(minBtn, 5)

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

    local function hideMenu()
        main.Visible = false
        floatBtn.Visible = true
    end
    local function showMenu()
        main.Visible = true
        floatBtn.Visible = false
    end

    minBtn.MouseButton1Click:Connect(hideMenu)
    closeBtn.MouseButton1Click:Connect(hideMenu)
    MakeDraggable(floatBtn, floatBtn, showMenu)
    MakeDraggable(main, header, nil, { minBtn, closeBtn })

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

    local scanBtn = Instance.new("TextButton")
    scanBtn.Size = UDim2.new(1, -16, 0, 26)
    scanBtn.Position = UDim2.new(0, 8, 0, 110)
    scanBtn.BackgroundColor3 = Color3.fromRGB(20, 70, 120)
    scanBtn.Text = "Сканировать центр"
    scanBtn.TextColor3 = Color3.new(1, 1, 1)
    scanBtn.Font = Enum.Font.GothamBold
    scanBtn.TextSize = 11
    scanBtn.Parent = main
    Corner(scanBtn, 6)
    scanBtn.MouseButton1Click:Connect(updateScan)

    StatusLabel = Instance.new("TextLabel")
    StatusLabel.Size = UDim2.new(1, -16, 0, 16)
    StatusLabel.Position = UDim2.new(0, 8, 0, 140)
    StatusLabel.BackgroundTransparency = 1
    StatusLabel.Text = "Ожидание..."
    StatusLabel.TextColor3 = Color3.fromRGB(180, 220, 255)
    StatusLabel.Font = Enum.Font.Gotham
    StatusLabel.TextSize = 10
    StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
    StatusLabel.Parent = main

    UIS.InputBegan:Connect(function(input, gp)
        if gp then return end
        if input.KeyCode == Enum.KeyCode.RightShift then
            if main.Visible then hideMenu() else showMenu() end
        end
    end)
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

print("Build Your Anime Team Draft Helper v4 (center 6 only) loaded.")
