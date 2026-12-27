-- Ninja Civilization Cheat Menu v6
-- ESP + Auto Farm + Aimbot + Clan/Eyes/Rinnegan deep scan + remote hooks

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera
local unpackFn = table.unpack or unpack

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
local otherClanCache = {}

local playerGui = LocalPlayer:WaitForChild("PlayerGui")
local oldGui = playerGui:FindFirstChild("NinjaCheatMenu")
if oldGui then oldGui:Destroy() end

-- ==================== HELPERS ====================
local function pack(...)
    return { n = select("#", ...), ... }
end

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

local function serializeValue(v, depth, seen)
    if depth > 4 then return "..." end
    local t = type(v)
    if t == "table" then
        if seen[v] then return "{...}" end
        seen[v] = true
        local parts = {}
        local n = 0
        for k, val in pairs(v) do
            n += 1
            if n > 20 then parts[#parts + 1] = "..."; break end
            local ks = type(k) == "string" and k or tostring(k)
            if type(k) == "string" and (#k > 30 or k:find("%s")) then
                ks = string.format("%q", k)
            end
            parts[#parts + 1] = tostring(ks) .. "=" .. serializeValue(val, depth + 1, seen)
        end
        return "{" .. table.concat(parts, ",") .. "}"
    elseif t == "string" then
        local s = v
        if #s > 120 then s = s:sub(1, 120) .. "..." end
        return string.format("%q", s)
    elseif t == "function" then
        return "<function>"
    elseif typeof(v) == "Instance" then
        local ok, full = pcall(function() return v:GetFullName() end)
        return ok and full or "<Instance>"
    end
    return tostring(v)
end

local function serializePack(p)
    local parts = {}
    for i = 1, (p.n or #p) do
        parts[#parts + 1] = serializeValue(p[i], 0, {})
    end
    return table.concat(parts, ", ")
end

-- key helpers
local function keyHasClan(s)
    s = tostring(s):lower()
    return s:find("clan", 1, true) or s:find("blood", 1, true) or s:find("family", 1, true)
        or s:find("lineage", 1, true) or s:find("клан", 1, true) or s:find("род", 1, true)
end

local function keyHasEyes(s)
    s = tostring(s):lower()
    return s:find("eye", 1, true) or s:find("dojutsu", 1, true) or s:find("doujutsu", 1, true)
        or s:find("kekkei", 1, true) or s:find("genkai", 1, true)
        or s:find("sharingan", 1, true) or s:find("byakugan", 1, true)
        or s:find("rinnegan", 1, true) or s:find("tenseigan", 1, true)
        or s:find("jougan", 1, true) or s:find("mangekyo", 1, true)
        or s:find("глаз", 1, true)
end

local function keyHasRinnegan(s)
    return tostring(s):lower():find("rinnegan", 1, true) ~= nil
end

local function isUnknownMarker(v)
    if type(v) ~= "string" then return false end
    local l = v:lower()
    return l == "?" or l == "???" or l == "??" or l == "unknown" or l == "" or l == "hidden"
end

local function isTruthy(v)
    if v == true or v == 1 then return true end
    if type(v) == "number" then return v > 0 end
    if type(v) == "string" then
        local l = v:lower()
        if l == "true" or l == "yes" or l == "1" or l == "✓" or l == "✔"
            or l:find("unlock", 1, true) or l:find("awaken", 1, true) then
            return true
        end
    end
    return false
end

local function isExplicitFalse(v)
    if v == false or v == 0 then return true end
    if type(v) == "string" then
        local l = v:lower()
        return l == "false" or l == "no" or l == "none" or l == "0" or l == "locked"
    end
    return false
end

local function NormalizeClan(s)
    if s == nil then return nil end
    local t = type(s)
    if t == "table" or t == "function" or t == "userdata" or t == "boolean" then return nil end
    local str = tostring(s)
    local l = str:lower()
    if l == "" or l == "none" or l == "?" or l == "???" or l == "unknown" or l == "false" then return nil end
    for _, k in ipairs(CLAN_LIST) do
        local kl = k:lower()
        if l == kl or l:match("%f[%a]" .. kl .. "%f[%A]") then
            return k
        end
    end
    if l:find("otsutsuki", 1, true) or l:find("ōtsutsuki", 1, true) then
        return "Otsutsuki"
    end
    return nil
end

local function NormalizeEyes(s)
    if s == nil then return nil end
    local t = type(s)
    if t == "table" or t == "function" or t == "userdata" or t == "boolean" then return nil end
    local l = tostring(s):lower()
    if l == "" or l == "?" or l == "???" or l == "??" or l == "unknown" or l == "hidden" then return nil end
    if l == "none" or l == "no" or l == "false" or l == "0" then return "none" end
    if l:find("rinnegan", 1, true) then return "rinnegan" end
    if l:find("byakugan", 1, true) then return "byakugan" end
    if l:find("tenseigan", 1, true) then return "tenseigan" end
    if l:find("jougan", 1, true) then return "jougan" end
    if l:find("eternal", 1, true) and l:find("mangekyo", 1, true) then return "eternal mangekyo" end
    if l:find("mangekyo", 1, true) then return "mangekyo" end
    if l:find("sharingan", 1, true) then return "sharingan" end
    return nil
end

local function isRelevantSource(src)
    local s = tostring(src or ""):lower()
    return s:find("roll", 1, true) or s:find("reroll", 1, true)
        or s:find("spawn", 1, true) or s:find("character", 1, true)
        or s:find("stat", 1, true) or s:find("profile", 1, true)
        or s:find("data", 1, true) or s:find("clan", 1, true)
        or s:find("eye", 1, true) or s:find("dojutsu", 1, true)
        or s:find("blood", 1, true) or s:find("rinnegan", 1, true)
        or s:find("age", 1, true) or s:find("life", 1, true)
        or s:find("birth", 1, true) or s:find("me", 1, true)
end

local function isAuthoritativeSource(src)
    local s = tostring(src or ""):lower()
    return s:find("gui", 1, true) or s:find("profile", 1, true)
        or s:find("stat", 1, true) or s:find("roll", 1, true)
        or s:find("spawn", 1, true) or s:find("attr", 1, true)
        or s:find("leaderstats", 1, true)
end

-- ==================== INFO + DEBUG STATE ====================
local InfoState = {
    eyes = "none",
    clan = "Unknown",
    rinnegan = "none",
    clanConf = 0,
    eyesConf = 0,
    rinConf = 0,
}
local infoLabelRef = nil

local DebugState = {
    lines = {},
    label = nil,
    frame = nil,
    gui = nil,
    gcLogBudget = 12,
}

local function updateInfoLabel()
    if InfoState.rinnegan == "yes" then
        InfoState.eyes = "rinnegan"
    end
    if infoLabelRef then
        infoLabelRef.Text = string.format(
            "eyes:%s\nclan:%s\nRinnegan:%s",
            InfoState.eyes,
            InfoState.clan,
            InfoState.rinnegan
        )
    end
end

local function appendLog(line)
    line = tostring(line)
    if #line > 240 then line = line:sub(1, 240) .. "..." end
    table.insert(DebugState.lines, line)
    if #DebugState.lines > 100 then table.remove(DebugState.lines, 1) end
    if DebugState.label then
        DebugState.label.Text = table.concat(DebugState.lines, "\n")
    end
end

local function setClan(value, source, conf)
    conf = conf or 2
    local src = tostring(source or "")
    local auth = isAuthoritativeSource(src)
    if value == InfoState.clan then
        if conf > InfoState.clanConf then InfoState.clanConf = conf end
        return
    end
    local canOverride = InfoState.clan == "Unknown"
        or conf > InfoState.clanConf
        or (auth and conf >= InfoState.clanConf)
    if canOverride then
        InfoState.clan = value
        InfoState.clanConf = conf
        appendLog(string.format("CLAN=%s (%s, conf=%d)", value, src, conf))
        updateInfoLabel()
    end
end

local function setEyes(value, source, conf)
    conf = conf or 2
    local src = tostring(source or "")
    local auth = isAuthoritativeSource(src)
    if value == InfoState.eyes then
        if conf > InfoState.eyesConf then InfoState.eyesConf = conf end
        return
    end
    local canOverride = InfoState.eyes == "none"
        or (InfoState.eyes ~= "rinnegan" and conf > InfoState.eyesConf)
        or (auth and conf >= InfoState.eyesConf and InfoState.eyes ~= "rinnegan")
    if canOverride then
        InfoState.eyes = value
        InfoState.eyesConf = conf
        appendLog(string.format("EYES=%s (%s, conf=%d)", value, src, conf))
        updateInfoLabel()
    end
end

local function setRinnegan(value, source, conf)
    conf = conf or 3
    local src = tostring(source or "")
    if value == "yes" then
        if InfoState.rinnegan ~= "yes"
            and (InfoState.rinnegan == "none" or conf >= InfoState.rinConf) then
            InfoState.rinnegan = "yes"
            InfoState.rinConf = conf
            appendLog(string.format("RINNEGAN=yes (%s, conf=%d)", src, conf))
        end
        if InfoState.eyes ~= "rinnegan" then
            InfoState.eyes = "rinnegan"
            InfoState.eyesConf = math.max(InfoState.eyesConf, conf)
            appendLog("EYES=rinnegan (from Rinnegan)")
        end
        updateInfoLabel()
    elseif value == "none" then
        if InfoState.rinnegan ~= "none" and conf > InfoState.rinConf then
            InfoState.rinnegan = "none"
            InfoState.rinConf = conf
            appendLog(string.format("RINNEGAN=none (%s, conf=%d)", src, conf))
            updateInfoLabel()
        elseif InfoState.rinnegan == "none" and conf > InfoState.rinConf then
            InfoState.rinConf = conf
        end
    end
end

local function considerClan(value, source, conf)
    local c = NormalizeClan(value)
    if not c then return false end
    setClan(c, source, conf or 2)
    return true
end

local function considerEyes(value, source, conf)
    if isUnknownMarker(value) then return false end
    local e = NormalizeEyes(value)
    if not e then return false end
    if e == "none" then
        if (conf or 2) >= 2 then setEyes("none", source, conf or 2) end
        return true
    end
    setEyes(e, source, conf or 2)
    if e == "rinnegan" then setRinnegan("yes", source, conf or 2) end
    return true
end

local function considerRinnegan(value, source, conf)
    if isUnknownMarker(value) then return false end
    if isTruthy(value) then
        setRinnegan("yes", source, conf or 3)
        return true
    elseif isExplicitFalse(value) then
        setRinnegan("none", source, conf or 2)
        return true
    end
    local e = NormalizeEyes(value)
    if e == "rinnegan" then
        setRinnegan("yes", source, conf or 3)
        return true
    end
    return false
end

local function checkNamedValue(name, value, source, conf)
    local n = tostring(name or "")
    local nl = n:lower()
    if nl == "" then return end
    local src = tostring(source or "") .. ":" .. n
    if keyHasRinnegan(nl) then
        considerRinnegan(value, src, conf or 3)
        return
    end
    if keyHasEyes(nl) then
        local keyEye = NormalizeEyes(n)
        if keyEye and keyEye ~= "none" and isTruthy(value) then
            considerEyes(keyEye, src, conf or 3)
        else
            considerEyes(value, src, conf or 3)
        end
        return
    end
    if keyHasClan(nl) then
        local keyClan = NormalizeClan(n)
        if keyClan and isTruthy(value) then
            considerClan(keyClan, src, conf or 3)
        else
            considerClan(value, src, conf or 3)
        end
    end
end

-- ==================== SCANNING ====================
local function scanLabelText(lbl, label)
    local txt = lbl.Text or ""
    if #txt == 0 or #txt > 120 then return end
    local tl = txt:lower()

    local function checkSiblingTile(callback)
        local parent = lbl.Parent
        if not parent then return end
        local n = 0
        for _, sib in ipairs(parent:GetChildren()) do
            if sib ~= lbl and (sib:IsA("TextLabel") or sib:IsA("TextButton")) then
                n += 1
                if n > 8 then break end
                callback(sib.Text)
            end
        end
    end

    if tl:find("clan", 1, true) or tl:find("клан", 1, true) then
        local after = txt:match("[Cc]lan[:%s=]+([%w_%-]+)") or txt:match("[Кк]лан[:%s=]+([%w_%-]+)")
        if after then considerClan(after, label .. ".text", 3) end
        if tl == "clan" or tl == "клан" then
            checkSiblingTile(function(v) considerClan(v, label .. ".tile", 3) end)
        end
    end
    if tl:find("rinnegan", 1, true) then
        local after = txt:match("[Rr]innegan[:%s=]+([%w_%?]+)")
        if after then considerRinnegan(after, label .. ".text", 3) end
        if tl == "rinnegan" then
            checkSiblingTile(function(v)
                local conf = tl == "rinnegan" and 2 or 3
                considerRinnegan(v, label .. ".tile", conf)
            end)
        end
    end
    if tl:find("eyes", 1, true) or tl:find("dojutsu", 1, true)
        or tl:find("doujutsu", 1, true) or tl:find("глаза", 1, true) then
        local after = txt:match("[Ee]yes[:%s=]+([%w_%-]+)") or txt:match("[Гг]лаза[:%s=]+([%w_%-]+)")
        if after then considerEyes(after, label .. ".text", 3) end
        if tl == "eyes" or tl == "eye" or tl == "dojutsu" or tl == "doujutsu" then
            checkSiblingTile(function(v) considerEyes(v, label .. ".tile", 3) end)
        end
    end
end

local function scanValueObject(obj, label)
    local ok, val = pcall(function() return obj.Value end)
    if not ok then return end
    local nm = obj.Name or ""
    local pnm = obj.Parent and obj.Parent.Name or ""
    if keyHasRinnegan(pnm) and not keyHasRinnegan(nm) then
        considerRinnegan(val, label .. ":" .. pnm .. "/" .. nm, 3)
    elseif keyHasEyes(pnm) and not keyHasEyes(nm) then
        considerEyes(val, label .. ":" .. pnm .. "/" .. nm, 3)
    elseif keyHasClan(pnm) and not keyHasClan(nm) then
        considerClan(val, label .. ":" .. pnm .. "/" .. nm, 3)
    else
        checkNamedValue(nm, val, label, 3)
    end
end

local function ScanLocalShallow()
    local char = LocalPlayer.Character
    local function scanAttrs(inst, label)
        if not inst then return end
        local ok, attrs = pcall(function() return inst:GetAttributes() end)
        if ok and type(attrs) == "table" then
            for k, v in pairs(attrs) do
                checkNamedValue(k, v, label, 3)
            end
        end
    end

    scanAttrs(LocalPlayer, "Player.attr")
    if char then scanAttrs(char, "Char.attr") end

    local function scanValueBase(root, label)
        if not root then return end
        local ok, desc = pcall(function() return root:GetDescendants() end)
        if not ok then return end
        for _, obj in ipairs(desc) do
            if obj:IsA("ValueBase") then
                scanValueObject(obj, label)
            end
        end
    end

    scanValueBase(LocalPlayer, "Player")
    if char then scanValueBase(char, "Char") end
    local ls = LocalPlayer:FindFirstChild("leaderstats")
    if ls then scanValueBase(ls, "leaderstats") end

    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if pg then
        local ok, desc = pcall(function() return pg:GetDescendants() end)
        if ok then
            for _, obj in ipairs(desc) do
                if obj:IsA("TextLabel") or obj:IsA("TextButton") then
                    scanLabelText(obj, "gui")
                end
            end
        end
    end
end

local scanInstanceTree
scanInstanceTree = function(inst, label, depth, seen, ops)
    if not inst or ops.count > 45000 then return end
    if seen[inst] then return end
    seen[inst] = true
    ops.count += 1

    pcall(function()
        local attrs = inst:GetAttributes()
        for k, v in pairs(attrs) do
            checkNamedValue(k, v, label, 3)
        end
        if inst:IsA("ValueBase") then
            scanValueObject(inst, label)
        elseif inst:IsA("TextLabel") or inst:IsA("TextButton") then
            scanLabelText(inst, label)
        end
    end)

    if depth < 3 then
        local ok, children = pcall(function() return inst:GetChildren() end)
        if ok then
            for _, ch in ipairs(children) do
                scanInstanceTree(ch, label, depth + 1, seen, ops)
            end
        end
    end
end

local function ScanHiddenInstances()
    local ops = { count = 0 }
    local seen = {}

    local function scanList(list, label, limit)
        if type(list) ~= "table" then return end
        local n = 0
        for _, inst in ipairs(list) do
            n += 1
            if n > limit or ops.count > 45000 then break end
            if typeof(inst) == "Instance" then
                scanInstanceTree(inst, label, 0, seen, ops)
            end
            if n % 250 == 0 then task.wait() end
        end
    end

    if type(getnilinstances) == "function" then
        local ok, list = pcall(getnilinstances)
        if ok then scanList(list, "nilinst", 3000) end
    end
    if type(getinstances) == "function" then
        local ok, list = pcall(getinstances)
        if ok then scanList(list, "allinst", 2000) end
    end
end

local function ScanWorkspaceOwn()
    local uname = tostring(LocalPlayer.Name):lower()
    local uid = tostring(LocalPlayer.UserId)
    local ops = { count = 0 }
    local seen = {}
    local ok, children = pcall(function() return Workspace:GetChildren() end)
    if not ok then return end
    for _, obj in ipairs(children) do
        local n = tostring(obj.Name):lower()
        if n:find(uname, 1, true) or n:find(uid, 1, true)
            or n == "stats" or n == "profile" or n == "playerdata" then
            scanInstanceTree(obj, "workspace.own", 0, seen, ops)
        end
    end
end

local inspectValue
inspectValue = function(val, source, depth, seen, keyHint, context, conf, ops, trust, allowRaw)
    if depth > 7 then return end
    ops.count += 1
    if ops.count > 150000 then return end

    local t = type(val)
    if t == "string" then
        if isUnknownMarker(val) then return end
        local s = val
        if context == "clan" and trust then
            considerClan(s, source, conf)
        elseif context == "eyes" and trust then
            considerEyes(s, source, conf)
        elseif context == "rinnegan" and trust then
            considerRinnegan(s, source, conf)
        elseif allowRaw and trust and #s < 3000 then
            local first = s:sub(1, 1)
            if first == "{" or first == "[" then
                local ok, decoded = pcall(function()
                    return HttpService:JSONDecode(s)
                end)
                if ok then
                    inspectValue(decoded, source, depth + 1, seen, keyHint, context, conf, ops, trust, allowRaw)
                    return
                end
            end
            local low = s:lower()
            local clanPat = s:match("[Cc]lan[%s\"':=]+([%w_%-]+)") or s:match("[Кк]лан[%s\"':=]+([%w_%-]+)")
            if clanPat then considerClan(clanPat, source .. ".text", conf) end
            local eyesPat = s:match("[Ee]yes[%s\"':=]+([%w_%- ]+)") or s:match("[Гг]лаза[%s\"':=]+([%w_%- ]+)")
            if eyesPat then considerEyes(eyesPat, source .. ".text", conf) end
            local rinPat = s:match("[Rr]innegan[%s\"':=]+([%w_%?]+)")
            if rinPat then considerRinnegan(rinPat, source .. ".text", conf) end

            if #s < 80 then
                considerClan(s, source .. ".raw", conf)
                considerEyes(s, source .. ".raw", conf)
                local e = NormalizeEyes(s)
                if e == "rinnegan" then considerRinnegan("yes", source .. ".raw", conf) end
            end
            if low:find("rinnegan", 1, true) then
                if low:find("yes", 1, true) or low:find("true", 1, true)
                    or low:find("unlock", 1, true) or low:find("awaken", 1, true) then
                    considerRinnegan("yes", source .. ".text", conf)
                elseif low:find("none", 1, true) or low:find("false", 1, true) then
                    considerRinnegan("none", source .. ".text", conf)
                end
            end
        end
        return
    elseif t == "boolean" then
        if context == "rinnegan" and trust then considerRinnegan(val, source, conf) end
        return
    elseif t == "number" then
        if context == "rinnegan" and trust then
            if val == 1 then considerRinnegan(true, source, conf)
            elseif val == 0 then considerRinnegan(false, source, conf) end
        end
        return
    elseif t ~= "table" then
        return
    end

    if seen[val] then return end
    seen[val] = true

    local entries = {}
    local count = 0
    local statCount = 0
    local clanListCount = 0
    local eyeListCount = 0
    local hasClanKey = false
    local hasEyesKey = false
    local hasRinKey = false
    local hasRelevantKey = false

    for k, v in pairs(val) do
        count += 1
        if count > 200 then break end
        entries[#entries + 1] = { k = k, v = v }
        local ks = type(k) == "string" and k or ""
        local kl = ks:lower()
        if kl ~= "" then
            if kl == "trait" or kl == "strength" or kl == "health" or kl == "chakra"
                or kl == "height" or kl == "age" or kl == "speed" or kl == "stamina"
                or kl == "ninjutsu" or kl == "taijutsu" or kl == "genjutsu"
                or kl == "luck" or kl == "rerolls" or kl == "spins" then
                statCount += 1
            end
            if kl == "clan" or kl == "bloodline" or kl == "family" or kl == "lineage" then
                hasClanKey = true
            end
            if kl == "eyes" or kl == "eye" or kl == "dojutsu" or kl == "doujutsu" or kl == "kekkeigenkai" then
                hasEyesKey = true
            end
            if kl:find("rinnegan", 1, true) then
                hasRinKey = true
            end
            if keyHasClan(kl) or keyHasEyes(kl) or keyHasRinnegan(kl) then
                hasRelevantKey = true
            end
        end
        if type(v) == "string" then
            local c = NormalizeClan(v)
            if c then clanListCount += 1 end
            local e = NormalizeEyes(v)
            if e and e ~= "none" then eyeListCount += 1 end
        end
    end

    local profileLike = statCount >= 2
        or ((hasClanKey or hasEyesKey or hasRinKey) and statCount >= 1)
    local tableTrust = trust or profileLike
    local childAllowRaw = allowRaw and clanListCount < 2 and eyeListCount < 2
    local candidateLog = (not tableTrust) and hasRelevantKey

    for _, entry in ipairs(entries) do
        local k, v = entry.k, entry.v
        local ks = type(k) == "string" and k or ""
        local kl = ks:lower()

        if kl == "clans" or kl == "clanlist" or kl == "allclans"
            or kl == "eyelist" or kl == "eyeslist" or kl == "alleyes"
            or kl == "possibleclans" or kl == "possibleeyes" then
            -- skip config lists
        else
            local childContext = context
            if kl ~= "" then
                if keyHasRinnegan(kl) then
                    childContext = "rinnegan"
                elseif keyHasEyes(kl) then
                    childContext = "eyes"
                elseif keyHasClan(kl) then
                    childContext = "clan"
                end
                if tableTrust then
                    local keyEye = NormalizeEyes(ks)
                    if keyEye and keyEye ~= "none" and isTruthy(v) then
                        considerEyes(keyEye, source .. ".key:" .. ks, conf)
                    end
                    local keyClan = NormalizeClan(ks)
                    if keyClan and isTruthy(v) then
                        considerClan(keyClan, source .. ".key:" .. ks, conf)
                    end
                end
            end

            if candidateLog and DebugState.gcLogBudget > 0 and kl ~= ""
                and (keyHasClan(kl) or keyHasEyes(kl) or keyHasRinnegan(kl)) then
                local sv = serializeValue(v, 0, {})
                if #sv < 180 then
                    DebugState.gcLogBudget -= 1
                    appendLog("candidate untrusted: " .. ks .. "=" .. sv .. " [" .. source .. "]")
                end
            end

            inspectValue(v, source, depth + 1, seen, ks, childContext, conf, ops, tableTrust, childAllowRaw)
        end
    end
end

local function payloadRelevant(p)
    local found = false
    local function check(v, depth)
        if found or depth > 3 then return end
        local t = type(v)
        if t == "string" then
            local l = v:lower()
            if l:find("clan", 1, true) or l:find("eye", 1, true)
                or l:find("rinnegan", 1, true) or l:find("sharingan", 1, true)
                or l:find("byakugan", 1, true) or l:find("uchiha", 1, true)
                or l:find("hyuga", 1, true) or l:find("otsutsuki", 1, true)
                or l:find("senju", 1, true) or l:find("uzumaki", 1, true)
                or l:find("aburame", 1, true) or l:find("akimichi", 1, true)
                or l:find("inuzuka", 1, true) or l:find("nara", 1, true) then
                found = true
            end
        elseif t == "table" then
            local n = 0
            for k, val in pairs(v) do
                n += 1
                if n > 40 then break end
                if type(k) == "string" then check(k, depth + 1) end
                check(val, depth + 1)
            end
        end
    end
    for i = 1, (p.n or #p) do check(p[i], 0) end
    return found
end

local function ParsePayload(source, payloadPack, baseConf)
    local relevant = isRelevantSource(source)
    local ops = { count = 0 }
    local seen = {}
    local conf = baseConf or (relevant and 3 or 2)
    for i = 1, (payloadPack.n or #payloadPack) do
        inspectValue(payloadPack[i], source, 0, seen, nil, nil, conf, ops, relevant, relevant)
    end
    updateInfoLabel()
end

local function ScanGlobals()
    local roots = {}
    if type(_G) == "table" then roots[#roots + 1] = { name = "_G", t = _G } end
    if type(shared) == "table" then roots[#roots + 1] = { name = "shared", t = shared } end
    if type(getgenv) == "function" then
        local ok, env = pcall(getgenv)
        if ok and type(env) == "table" then roots[#roots + 1] = { name = "genv", t = env } end
    end
    if type(getreg) == "function" then
        local ok, reg = pcall(getreg)
        if ok and type(reg) == "table" then roots[#roots + 1] = { name = "reg", t = reg } end
    end

    local ops = { count = 0 }
    local seen = {}
    for _, r in ipairs(roots) do
        inspectValue(r.t, r.name, 0, seen, nil, nil, 2, ops, false, false)
        if ops.count > 80000 then break end
        task.wait()
    end
    appendLog("globals scan done, ops=" .. tostring(ops.count))
end

local function ScanGCTables()
    if type(getgc) ~= "function" then
        appendLog("getgc unavailable")
        return
    end
    local ok, gc = pcall(function() return getgc(true) end)
    if (not ok) or type(gc) ~= "table" then
        ok, gc = pcall(function() return getgc() end)
    end
    if (not ok) or type(gc) ~= "table" then
        appendLog("getgc failed")
        return
    end
    appendLog("GC scan: " .. tostring(#gc) .. " objects")
    local ops = { count = 0 }
    local seen = {}
    local start = tick()
    local n = 0

    for i, obj in ipairs(gc) do
        n = i
        if type(obj) == "table" then
            inspectValue(obj, "gc", 0, seen, nil, nil, 2, ops, false, false)
        end
        if ops.count > 150000 or (i % 200 == 0 and tick() - start > 2.5) then break end
        if i % 300 == 0 then task.wait() end
    end
    appendLog(string.format("GC scan done: ops=%d, processed=%d", ops.count, n))
end

local deepScanRunning = false
local function safeCall(name, fn)
    local ok, err = pcall(fn)
    if not ok then
        appendLog(name .. " error: " .. tostring(err))
    end
end

local function DeepScanAll(reason)
    if deepScanRunning then
        appendLog("deep scan already running")
        return
    end
    deepScanRunning = true
    task.spawn(function()
        appendLog("DeepScan start: " .. tostring(reason))
        DebugState.gcLogBudget = 12
        safeCall("shallow1", ScanLocalShallow)
        safeCall("workspace", ScanWorkspaceOwn)
        safeCall("hidden", ScanHiddenInstances)
        task.wait(0.1)
        safeCall("globals", ScanGlobals)
        safeCall("gc", ScanGCTables)
        safeCall("shallow2", ScanLocalShallow)
        updateInfoLabel()
        appendLog(string.format(
            "DeepScan done: clan=%s eyes=%s Rinnegan=%s",
            InfoState.clan, InfoState.eyes, InfoState.rinnegan
        ))
        deepScanRunning = false
    end)
end

-- ==================== REMOTE HOOKS ====================
local hookedRemotes = {}

local function hookRemoteEvent(rem)
    if hookedRemotes[rem] then return end
    hookedRemotes[rem] = true
    local ok = pcall(function()
        rem.OnClientEvent:Connect(function(...)
            local p = pack(...)
            local full = "EV:" .. rem:GetFullName()
            if isRelevantSource(full) or payloadRelevant(p) then
                appendLog(full .. " :: " .. serializePack(p))
            end
            task.spawn(function()
                ParsePayload(full, p, 3)
            end)
        end)
    end)
    if not ok then
        hookedRemotes[rem] = nil
    end
end

local function scanRemotesIn(root)
    if not root then return end
    local ok, desc = pcall(function() return root:GetDescendants() end)
    if not ok then return end
    local n = 0
    for _, obj in ipairs(desc) do
        n += 1
        if n % 1000 == 0 then task.wait() end
        if obj:IsA("RemoteEvent") or obj.ClassName == "UnreliableRemoteEvent" then
            hookRemoteEvent(obj)
        end
    end
end

local function setupRemotes()
    local roots = {
        game:GetService("ReplicatedStorage"),
        game:GetService("ReplicatedFirst"),
        Workspace,
        LocalPlayer,
    }
    for _, root in ipairs(roots) do
        task.spawn(function()
            pcall(function() scanRemotesIn(root) end)
        end)
    end
    game.DescendantAdded:Connect(function(obj)
        if obj:IsA("RemoteEvent") or obj.ClassName == "UnreliableRemoteEvent" then
            task.spawn(function() hookRemoteEvent(obj) end)
        end
    end)
end

local function installNamecallHook()
    if type(hookmetamethod) ~= "function" or type(getnamecallmethod) ~= "function" then
        appendLog("namecall hook unavailable")
        return
    end
    local ok, err = pcall(function()
        local old
        old = hookmetamethod(game, "__namecall", function(self, ...)
            local method = getnamecallmethod()
            if method == "InvokeServer" or method == "FireServer" then
                local args = pack(...)
                local full = method .. ":" .. tostring(self)
                pcall(function() full = method .. ":" .. self:GetFullName() end)
                local relevant = isRelevantSource(full) or payloadRelevant(args)

                if method == "InvokeServer" then
                    local results = pack(old(self, ...))
                    if relevant then
                        task.spawn(function()
                            appendLog(full .. " -> " .. serializePack(results))
                            ParsePayload(full, results, 3)
                        end)
                    else
                        task.spawn(function() ParsePayload(full, results, 2) end)
                    end
                    return unpackFn(results, 1, results.n)
                else
                    if relevant then
                        task.spawn(function()
                            appendLog(full .. " <- " .. serializePack(args))
                            ParsePayload(full, args, 3)
                        end)
                    else
                        task.spawn(function() ParsePayload(full, args, 2) end)
                    end
                    return old(self, ...)
                end
            end
            return old(self, ...)
        end)
    end)
    if not ok then
        appendLog("namecall hook error: " .. tostring(err))
    end
end

-- ==================== ESP ====================
local function GetClanForPlayer(player)
    if player == LocalPlayer then
        return InfoState.clan
    end
    local now = tick()
    local cached = otherClanCache[player]
    if cached and now - cached.time < 2 then
        return cached.clan
    end

    local found = nil
    local function try(name, val)
        if found then return end
        local n = tostring(name):lower()
        if keyHasClan(n) then
            local c = NormalizeClan(val)
            if c then found = c end
        else
            local c = NormalizeClan(val)
            if c and (n == "value" or n == "clan" or n == "") then
                found = c
            end
        end
    end

    for k, v in pairs(player:GetAttributes()) do try(k, v) end
    local char = player.Character
    if char then
        for k, v in pairs(char:GetAttributes()) do try(k, v) end
        local ok, desc = pcall(function() return char:GetDescendants() end)
        if ok then
            for _, obj in ipairs(desc) do
                if obj:IsA("ValueBase") then
                    local ok2, val = pcall(function() return obj.Value end)
                    if ok2 then
                        try(obj.Name, val)
                        local pnm = obj.Parent and obj.Parent.Name or ""
                        if keyHasClan(pnm) then
                            local c = NormalizeClan(val)
                            if c then found = found or c end
                        end
                    end
                end
            end
        end
    end
    local ls = player:FindFirstChild("leaderstats")
    if ls then
        for _, obj in ipairs(ls:GetChildren()) do
            if obj:IsA("ValueBase") then
                local ok2, val = pcall(function() return obj.Value end)
                if ok2 then try(obj.Name, val) end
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
            billboard.Size = UDim2.new(0, 200, 0, 34)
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

-- ==================== GRANT (optional) ====================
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
                if n:find("rinnegan", 1, true) then
                    pcall(function() obj.Value = rinnegan and true or false end)
                elseif n:find("eye", 1, true) or n:find("dojutsu", 1, true)
                    or n:find("sharingan", 1, true) or n:find("byakugan", 1, true) then
                    pcall(function() obj.Value = eye end)
                elseif n:find("clan", 1, true) or n:find("blood", 1, true) or n:find("family", 1, true) then
                    pcall(function() obj.Value = clan end)
                end
            end
        end
    end
    setValues(LocalPlayer)
    setValues(char)

    local remotes = {}
    for _, container in ipairs({ game:GetService("ReplicatedStorage"), game:GetService("ReplicatedFirst") }) do
        for _, obj in ipairs(container:GetDescendants()) do
            if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
                local n = obj.Name:lower()
                if n:find("eye", 1, true) or n:find("dojutsu", 1, true)
                    or n:find("blood", 1, true) or n:find("clan", 1, true)
                    or n:find("awaken", 1, true) or n:find("give", 1, true)
                    or n:find("set", 1, true) or n:find("rinnegan", 1, true) then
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
    ScanLocalShallow()
    updateInfoLabel()
end

-- ==================== DEBUG FRAME ====================
local function ToggleDebug()
    if not DebugState.frame then
        local gui = DebugState.gui
        if not gui then return end

        local frame = Instance.new("Frame")
        frame.Name = "DebugFrame"
        frame.Size = UDim2.new(0, 300, 0, 240)
        frame.Position = UDim2.new(0.5, -150, 0.5, -120)
        frame.BackgroundColor3 = Color3.fromRGB(5, 15, 30)
        frame.BorderSizePixel = 0
        frame.Active = true
        frame.ZIndex = 10
        frame.Parent = gui
        Corner(frame, 8)
        Stroke(frame, Color3.fromRGB(0, 170, 255), 2)

        local h = Instance.new("Frame")
        h.Size = UDim2.new(1, 0, 0, 26)
        h.BackgroundColor3 = Color3.fromRGB(0, 70, 140)
        h.Parent = frame
        Corner(h, 8)

        local ht = Instance.new("TextLabel")
        ht.Size = UDim2.new(1, -60, 1, 0)
        ht.Position = UDim2.new(0, 8, 0, 0)
        ht.BackgroundTransparency = 1
        ht.Text = "DEBUG LOG"
        ht.TextColor3 = Color3.new(1, 1, 1)
        ht.Font = Enum.Font.GothamBold
        ht.TextSize = 11
        ht.TextXAlignment = Enum.TextXAlignment.Left
        ht.Parent = h

        local hc = Instance.new("TextButton")
        hc.Size = UDim2.new(0, 22, 0, 22)
        hc.Position = UDim2.new(1, -25, 0, 2)
        hc.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
        hc.Text = "X"
        hc.TextColor3 = Color3.new(1, 1, 1)
        hc.Font = Enum.Font.GothamBold
        hc.TextSize = 11
        hc.Parent = h
        Corner(hc, 4)
        hc.MouseButton1Click:Connect(function()
            frame.Visible = false
        end)

        local sf = Instance.new("ScrollingFrame")
        sf.Size = UDim2.new(1, -8, 1, -34)
        sf.Position = UDim2.new(0, 4, 0, 30)
        sf.BackgroundTransparency = 1
        sf.BorderSizePixel = 0
        sf.ScrollBarThickness = 6
        sf.CanvasSize = UDim2.new(0, 0, 0, 0)
        sf.AutomaticCanvasSize = Enum.AutomaticSize.Y
        sf.Parent = frame

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, 0, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = table.concat(DebugState.lines, "\n")
        lbl.TextColor3 = Color3.fromRGB(210, 230, 255)
        lbl.Font = Enum.Font.Code
        lbl.TextSize = 10
        lbl.TextWrapped = true
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.TextYAlignment = Enum.TextYAlignment.Top
        lbl.AutomaticSize = Enum.AutomaticSize.Y
        lbl.Parent = sf

        DebugState.label = lbl
        DebugState.frame = frame
        DebugState.scroll = sf
        MakeDraggable(frame, h, nil, { hc })
    else
        DebugState.frame.Visible = not DebugState.frame.Visible
        if DebugState.frame.Visible and DebugState.label then
            DebugState.label.Text = table.concat(DebugState.lines, "\n")
        end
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
    DebugState.gui = screenGui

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
    mainFrame.Size = UDim2.new(0, 250, 0, 308)
    mainFrame.Position = UDim2.new(0.5, -125, 0.5, -154)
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
    title.Size = UDim2.new(1, -92, 1, 0)
    title.Position = UDim2.new(0, 8, 0, 0)
    title.BackgroundTransparency = 1
    title.Text = "NINJA CHEAT"
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 11
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = header

    local logBtn = Instance.new("TextButton")
    logBtn.Size = UDim2.new(0, 28, 0, 22)
    logBtn.Position = UDim2.new(1, -58, 0, 4)
    logBtn.BackgroundColor3 = Color3.fromRGB(20, 70, 120)
    logBtn.Text = "LOG"
    logBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    logBtn.Font = Enum.Font.GothamBold
    logBtn.TextSize = 8
    logBtn.Parent = header
    Corner(logBtn, 4)
    logBtn.MouseButton1Click:Connect(ToggleDebug)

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

    MakeDraggable(mainFrame, header, nil, { closeBtn, logBtn })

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
    infoFrame.Size = UDim2.new(1, -16, 0, 82)
    infoFrame.Position = UDim2.new(0, 8, 0, 218)
    infoFrame.BackgroundColor3 = Color3.fromRGB(10, 30, 55)
    infoFrame.BorderSizePixel = 0
    infoFrame.Parent = mainFrame
    Corner(infoFrame, 6)
    Stroke(infoFrame, Color3.fromRGB(0, 120, 200), 1)

    local infoLabel = Instance.new("TextLabel")
    infoLabel.Size = UDim2.new(1, -8, 0, 46)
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
        b.Size = UDim2.new(0, 42, 0, 22)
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
        ScanLocalShallow()
        updateInfoLabel()
        DeepScanAll("manual")
    end)
    makeSmallBtn("Бьяк", 49, function()
        TryGrant("Byakugan", "Hyuga", false)
    end)
    makeSmallBtn("Шар", 96, function()
        TryGrant("Sharingan", "Uchiha", false)
    end)
    makeSmallBtn("Рин", 143, function()
        TryGrant("Rinnegan", InfoState.clan ~= "Unknown" and InfoState.clan or "Uchiha", true)
    end)
    local autoBtn = makeSmallBtn("Авто", 190, function()
        AutoGrant = not AutoGrant
        autoBtn.BackgroundColor3 = AutoGrant
            and Color3.fromRGB(0, 150, 80)
            or Color3.fromRGB(20, 70, 120)
        appendLog("AutoGrant=" .. tostring(AutoGrant))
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
installNamecallHook()
setupRemotes()
CreateMenu()

local function OnCharacterSpawned()
    InfoState.eyes = "none"
    InfoState.clan = "Unknown"
    InfoState.rinnegan = "none"
    InfoState.clanConf = 0
    InfoState.eyesConf = 0
    InfoState.rinConf = 0
    otherClanCache = {}
    updateInfoLabel()
    appendLog("=== NEW LIFE ===")

    task.spawn(function()
        task.wait(0.3)
        ScanLocalShallow()
        task.wait(0.9)
        DeepScanAll("spawn")
        task.wait(4.0)
        if InfoState.clan == "Unknown" or InfoState.eyes == "none" then
            DeepScanAll("spawn-retry")
        end
        if AutoGrant and InfoState.eyes == "none" and InfoState.rinnegan == "none" then
            TryGrant("Byakugan", "Hyuga", false)
        end
    end)
end

LocalPlayer.CharacterAdded:Connect(OnCharacterSpawned)
if LocalPlayer.Character then
    OnCharacterSpawned()
else
    task.spawn(function()
        LocalPlayer:WaitForChild("Character")
        OnCharacterSpawned()
    end)
end

-- periodic shallow scan
task.spawn(function()
    while true do
        task.wait(2)
        if LocalPlayer.Character then
            pcall(ScanLocalShallow)
            updateInfoLabel()
        end
    end
end)

-- ESP update loop
task.spawn(function()
    while true do
        if State.ESP then
            UpdateESP()
        end
        task.wait(0.1)
    end
end)

print("Ninja Civilization Cheat Menu v6 loaded.")
