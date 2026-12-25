print("[K1ng] build v15 (ultimato: flutuacao livre pelo mapa)")
local Players      = game:GetService("Players")
local RunService   = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

-- Executa junto o script anti-fall-damage (em task.spawn + pcall: se falhar, nao afeta o resto)
task.spawn(function()
    local ok, err = pcall(function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/hatsunemiku51111-cloud/SCRIPT/refs/heads/main/antifalldamagescripts.lua"))()
    end)
    if not ok then warn("[antifall] falhou ao carregar: " .. tostring(err)) end
end)

local player    = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()

local ICON_STAND = 122512226250996 -- icone do botao Show/Rest (Stand)
local ICON_ULT   = 116854738166457 -- icone do botao Ultimato

local ASSETS = {
    Shirt = 6104071458,
    Pants = 99265946326087,
}

local PARTS = {
    {Id = 124450151956850, Limb = "Head",      Offset = CFrame.new()},
    {Id = 86056783991035, Limb = "Torso",     Offset = CFrame.new()},
    {Id = 73572297171922, Limb = "Left Arm",  Offset = CFrame.new()},
    {Id = 98583506284001, Limb = "Right Arm", Offset = CFrame.new()},
}

local STAND_OFFSET = Vector3.new(-2.2, 0.8, 2) -- atras e a esquerda do usuario
local WINE  = Color3.fromRGB(125, 12, 40)
local BLACK = Color3.fromRGB(18, 14, 18)

local isActive, stand, joints, busy = false, nil, nil, false
local generation = 0
local armsMode = false
local ghostRoot -- raiz da PROJECAO do Ultimato (nil fora dele): o Stand e o Barrage usam ela
local spawnArms, removeArms
local standIntro -- cutscene curta ao ativar o Stand (definida no bloco do Ultimato)
local HOLD_TIME = 0.4
local SUMMON_INTRO = 0.4 -- duracao da cutscene ao ativar o Stand (a do Ultimato dura 1s)

for _, n in ipairs({"K1ngCr1ms0nGui", "StandR6Gui"}) do
    local old = player.PlayerGui:FindFirstChild(n)
    if old then old:Destroy() end
end

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "K1ngCr1ms0nGui", false, 999
gui.Parent = player.PlayerGui

local btn = Instance.new("TextButton")
btn.Size = UDim2.fromOffset(95, 95)
btn.AnchorPoint = Vector2.new(0.5, 0.5)
btn.Position = UDim2.new(0.5, 0, 0.75, 0)
btn.BackgroundColor3 = BLACK
btn.AutoButtonColor = false
btn.Font, btn.TextSize, btn.TextColor3 = Enum.Font.Bangers, 18, Color3.new(1, 1, 1)
btn.Text = "Show"
btn.Parent = gui
Instance.new("UICorner", btn).CornerRadius = UDim.new(1, 0)

-- icone do botao (os clones usam o mesmo e trocam a imagem); o texto de estado fica embaixo, com contorno
-- baixa a imagem pelo executor (assetdelivery) e usa getcustomasset: nao depende de permissao do jogo
local function fetchLocal(id)
    local gca = getcustomasset or getsynasset
    if not (gca and writefile) then return nil, "executor sem getcustomasset/writefile" end
    local function get(url)
        local ok, body = pcall(function() return game:HttpGet(url) end)
        if ok and type(body) == "string" and #body > 0 then return body end
        local req = request or http_request or (syn and syn.request)
        if req then
            local ok2, res = pcall(req, {Url = url, Method = "GET"})
            if ok2 and res and res.Body and #res.Body > 0 and (res.StatusCode == nil or res.StatusCode == 200) then return res.Body end
        end
    end
    local body = get("https://assetdelivery.roblox.com/v1/asset/?id=" .. id)
    if not body then return nil, "download falhou (asset privado ou sem HTTP)" end
    if body:sub(1, 7) == "<roblox" then -- Decal em XML: pega o ID da imagem de dentro
        local inner = body:match("[?&]id=(%d+)") or body:match("rbxassetid://(%d+)")
        body = inner and get("https://assetdelivery.roblox.com/v1/asset/?id=" .. inner)
        if not body then return nil, "decal sem imagem interna" end
    end
    local isPng = body:sub(2, 4) == "PNG"
    local isJpg = body:byte(1) == 255 and body:byte(2) == 216
    if not (isPng or isJpg) then return nil, "arquivo baixado nao e PNG/JPG" end
    local name = "k1ng_icon_" .. id .. (isPng and ".png" or ".jpg")
    writefile(name, body)
    return gca(name)
end

-- carrega o icone: 1) arquivo local via executor, 2) rbxassetid, 3) thumbnail, 4) URL web
local function setIcon(label, id, done)
    task.spawn(function()
        local okF, custom, why = pcall(fetchLocal, id)
        if okF and custom then
            label.Image = custom
            local t0 = os.clock()
            while not label.IsLoaded and os.clock() - t0 < 4 do task.wait(0.1) end
            if done then done(custom) end
            return
        end
        warn("[K1ng] icone " .. id .. " local falhou: " .. tostring(okF and why or custom))

        local CP = game:GetService("ContentProvider")
        local urls = {
            "rbxassetid://" .. id,
            "rbxthumb://type=Asset&id=" .. id .. "&w=420&h=420",
            "https://www.roblox.com/asset/?id=" .. id,
        }
        for _, url in ipairs(urls) do
            label.Image = url
            pcall(function() CP:PreloadAsync({label}) end)
            local okS, status = pcall(function() return CP:GetAssetFetchStatus(url) end)
            if label.IsLoaded and not (okS and status == Enum.AssetFetchStatus.Failure) then
                if done then done(url) end
                return
            end
            warn("[K1ng] icone " .. id .. " nao carregou com: " .. url)
        end
        if done then done(urls[1]) end
    end)
end

-- texto por cima do icone: o texto nativo do botao fica ATRAS dos filhos, entao um TextLabel espelha o btn.Text
local function mirrorText(button)
    local lbl = button:FindFirstChild("Lbl")
    if not lbl then return end
    button.TextTransparency = 1
    lbl.Text = button.Text
    button:GetPropertyChangedSignal("Text"):Connect(function() lbl.Text = button.Text end)
end

local btnIcon = Instance.new("ImageLabel")
btnIcon.Name, btnIcon.BackgroundTransparency, btnIcon.BorderSizePixel = "Icon", 1, 0
btnIcon.Size, btnIcon.ScaleType, btnIcon.ZIndex = UDim2.fromScale(1, 1), Enum.ScaleType.Crop, 2
btnIcon.Parent = btn
Instance.new("UICorner", btnIcon).CornerRadius = UDim.new(1, 0)
setIcon(btnIcon, ICON_STAND)
local btnLbl = Instance.new("TextLabel")
btnLbl.Name, btnLbl.BackgroundTransparency, btnLbl.ZIndex = "Lbl", 1, 3
-- caixa de texto dentro do circulo (corda da parte de baixo), texto se ajusta pra nunca vazar da borda
btnLbl.Size, btnLbl.Position = UDim2.fromScale(0.66, 0.36), UDim2.fromScale(0.17, 0.47)
btnLbl.Font, btnLbl.TextSize, btnLbl.TextColor3 = Enum.Font.Bangers, 16, Color3.new(1, 1, 1)
btnLbl.TextScaled, btnLbl.TextWrapped = true, true
btnLbl.TextYAlignment, btnLbl.TextStrokeTransparency, btnLbl.TextStrokeColor3 = Enum.TextYAlignment.Center, 0, Color3.new(0, 0, 0)
local lblLimit = Instance.new("UITextSizeConstraint", btnLbl)
lblLimit.MaxTextSize, lblLimit.MinTextSize = 16, 6
btnLbl.Parent = btn
mirrorText(btn)

local stroke = Instance.new("UIStroke", btn)
stroke.Color, stroke.Thickness = Color3.fromRGB(220, 30, 70), 3
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

local scale = Instance.new("UIScale", btn)

-- HUD estilo Battlegrounds: hotbar de 4 slots embaixo, usando os icones do script
local hotbar = Instance.new("Frame") -- todos os slots escalam juntos com a tela
hotbar.Name, hotbar.BackgroundTransparency = "Hotbar", 1
hotbar.Size = UDim2.fromOffset(320, 74)
hotbar.AnchorPoint = Vector2.new(0.5, 1)
hotbar.Position = UDim2.new(0.5, 0, 1, -98) -- margem fixa: fica acima da hotbar do Roblox
hotbar.Parent = gui
do
    local fit = Instance.new("UIScale", hotbar)
    local function refit()
        local v = gui.AbsoluteSize
        if v.X > 0 and v.Y > 0 then
            fit.Scale = math.clamp(math.min(v.X / 760, v.Y / 480), 0.65, 1.25)
        end
    end
    gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(refit)
    refit()
end

local function skin(button, slot)
    button.Parent = hotbar
    button.Size = UDim2.fromOffset(74, 74)
    button.AnchorPoint = Vector2.new(0.5, 0.5)
    button.Position = UDim2.new(0.5, (slot - 2.5) * 82, 0.5, 0)
    button.ClipsDescendants = false
    for _, c in ipairs(button:GetDescendants()) do
        if c:IsA("UICorner") then c.CornerRadius = UDim.new(0, 6) end
        if c.Name == "Num" or c.Name == "Veil" then c:Destroy() end
    end
    local lbl = button:FindFirstChild("Lbl")
    if lbl then lbl.Size, lbl.Position = UDim2.fromScale(0.92, 0.3), UDim2.fromScale(0.04, 0.68) end

    local num = Instance.new("TextLabel")
    num.Name, num.BackgroundTransparency, num.ZIndex = "Num", 1, 6
    num.Size, num.Position = UDim2.fromOffset(16, 18), UDim2.fromOffset(4, 1)
    num.Font, num.TextSize, num.Text = Enum.Font.Bangers, 17, tostring(slot)
    num.TextColor3, num.TextStrokeTransparency = Color3.fromRGB(235, 185, 60), 0
    num.Parent = button
end

local function veil(button, t) -- veu de cooldown descendo
    local f = Instance.new("Frame")
    f.Name, f.BorderSizePixel, f.ZIndex = "Veil", 0, 5
    f.BackgroundColor3, f.BackgroundTransparency = Color3.new(1, 1, 1), 0.65
    f.AnchorPoint, f.Position, f.Size = Vector2.new(0, 1), UDim2.fromScale(0, 1), UDim2.fromScale(1, 1)
    f.Parent = button
    TweenService:Create(f, TweenInfo.new(t, Enum.EasingStyle.Linear), {Size = UDim2.fromScale(1, 0)}):Play()
    task.delay(t, function() f:Destroy() end)
end
skin(btn, 1)

local cache = {}
local function loadAsset(id)
    if not cache[id] then
        local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. id) end)
        if not ok or not objs or not objs[1] then
            warn("Não consegui carregar o asset " .. id)
            return nil
        end
        for _, d in ipairs(objs[1]:GetDescendants()) do
            if d:IsA("LuaSourceContainer") then d:Destroy() end
        end
        cache[id] = objs[1]
    end
    return cache[id]:Clone()
end

local function attachPart(model, spec)
    local asset = loadAsset(spec.Id)
    if not asset then return end
    local limb = model:FindFirstChild(spec.Limb)
    local handle = asset:IsA("BasePart") and asset or asset:FindFirstChild("Handle", true)
    if not limb or not handle then
        warn("Asset sem Handle: " .. spec.Id)
        asset:Destroy()
        return
    end

    local itemAtt = handle:FindFirstChildWhichIsA("Attachment")
    local bodyAtt
    if itemAtt then
        for _, d in ipairs(model:GetDescendants()) do
            if d:IsA("Attachment") and d.Name == itemAtt.Name then bodyAtt = d break end
        end
    end

    local oldWeld = handle:FindFirstChild("AccessoryWeld")
    if oldWeld then oldWeld:Destroy() end

    local weld = Instance.new("Weld")
    weld.Part0, weld.Part1 = limb, handle
    if bodyAtt then
        local world = bodyAtt.Parent.CFrame * bodyAtt.CFrame
        weld.C0 = limb.CFrame:ToObjectSpace(world) * spec.Offset
        weld.C1 = itemAtt.CFrame
    else
        weld.C0 = spec.Offset
    end
    handle.Anchored = false
    handle.Parent = model
    weld.Parent = handle
    if asset ~= handle then asset:Destroy() end
end

local function buildStand()
    local desc = Instance.new("HumanoidDescription")
    for _, prop in ipairs({"HeadColor", "TorsoColor", "LeftArmColor", "RightArmColor", "LeftLegColor", "RightLegColor"}) do
        desc[prop] = WINE
    end
    local model = Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R6)
    model.Name = "K1ngCr1ms0n"

    for _, class in ipairs({"Shirt", "Pants"}) do
        local cloth = loadAsset(ASSETS[class])
        if cloth and cloth:IsA(class) then
            for _, old in ipairs(model:GetChildren()) do
                if old:IsA(class) then old:Destroy() end
            end
            cloth.Parent = model
        else
            warn("Roupa não carregou: " .. class)
        end
    end

    local face = model.Head:FindFirstChildOfClass("Decal")
    if face then face:Destroy() end

    for _, spec in ipairs(PARTS) do
        local ok, err = pcall(attachPart, model, spec)
        if not ok then warn(err) end
    end

    for _, d in ipairs(model:GetDescendants()) do
        if d:IsA("LuaSourceContainer") then
            d:Destroy()
        elseif d:IsA("BasePart") or d:IsA("Decal") then
            d:SetAttribute("Shown", d.Transparency)
            d.Transparency = 1
            if d:IsA("BasePart") then
                d.CanCollide, d.Massless, d.CastShadow = false, true, false
            end
        end
    end

    local hl = Instance.new("Highlight")
    hl.FillTransparency = 1
    hl.OutlineColor = BLACK
    hl.OutlineTransparency = 1
    hl.DepthMode = Enum.HighlightDepthMode.Occluded
    hl.Parent = model
    return model
end

local function fade(model, visible, time)
    local info = TweenInfo.new(time)
    for _, d in ipairs(model:GetDescendants()) do
        if (d:IsA("BasePart") and d.Name ~= "HumanoidRootPart") or d:IsA("Decal") then
            TweenService:Create(d, info, {Transparency = visible and (d:GetAttribute("Shown") or 0) or 1}):Play()
        elseif d:IsA("Highlight") then
            TweenService:Create(d, info, {OutlineTransparency = visible and 0 or 1}):Play()
        end
    end
end

local function getJoints(model)
    local torso, root = model.Torso, model.HumanoidRootPart
    local list = {
        Root = root.RootJoint, Neck = torso.Neck,
        RA = torso["Right Shoulder"], LA = torso["Left Shoulder"],
        RL = torso["Right Hip"], LL = torso["Left Hip"],
    }
    local out = {}
    for name, m in pairs(list) do out[name] = {m = m, base = m.C0} end
    return out
end

local animHook -- definido no bloco de animacao, no fim do script

local function animate(speed, dt)
    if animHook then animHook(speed, dt) end
end

local summonSound = Instance.new("Sound")
summonSound.Name, summonSound.SoundId, summonSound.Volume = "StandFX_Summon", "rbxassetid://125561607307237", 1.2
summonSound.Parent = gui

local function summon()
    generation += 1
    summonSound:SetAttribute("Inicio", nil)
    local mine = generation
    local ok, model = pcall(buildStand)
    if not ok then warn("Falha ao criar o Stand: " .. tostring(model)) end
    if mine ~= generation then
        if ok then model:Destroy() end
        return
    end
    local root = character:FindFirstChild("HumanoidRootPart")
    if not ok or not root then
        if ok then model:Destroy() end
        isActive, btn.Text = false, "Show"
        return
    end

    local sRoot = model.HumanoidRootPart
    local sHum = model:FindFirstChildOfClass("Humanoid")
    sHum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
    sHum.PlatformStand, sHum.AutoRotate = true, false
    sRoot.Anchored = true
    sRoot.CFrame = root.CFrame

    -- espera o som carregar para saber a duracao (o Stand surge na metade dele)
    local waited = os.clock()
    while not summonSound.IsLoaded and os.clock() - waited < 2 do task.wait() end
    if mine ~= generation then model:Destroy() return end

    local length = summonSound.TimeLength
    if length <= 0 then length = 2 end
    local half = length / 2

    summonSound.TimePosition = 0
    summonSound:Play()
    summonSound:SetAttribute("Inicio", os.clock())
    summonSound:SetAttribute("Metade", half)

    -- cutscene (a mesma do Ultimato, mais curta e com menos quadros) termina exatamente na metade do som
    if standIntro then
        local dur = SUMMON_INTRO
        task.delay(math.max(half - dur, 0), function()
            if mine == generation then standIntro(math.min(dur, half)) end
        end)
    end

    task.wait(half)
    if mine ~= generation then model:Destroy() return end
    root = character:FindFirstChild("HumanoidRootPart")
    if not root then model:Destroy() return end

    -- metade do som: o Stand aparece
    sRoot.CFrame = root.CFrame
    model.Parent = workspace
    stand, joints = model, getJoints(model)
    fade(model, true, 0.45)
end

local function dismiss()
    generation += 1
    summonSound:SetAttribute("Inicio", nil)
    local model = stand
    stand, joints = nil, nil
    if not model then return end
    local root = character:FindFirstChild("HumanoidRootPart")
    if root then
        TweenService:Create(model.HumanoidRootPart, TweenInfo.new(0.4), {CFrame = root.CFrame}):Play()
    end
    fade(model, false, 0.4)
    task.delay(0.5, function() model:Destroy() end)
end

RunService.RenderStepped:Connect(function(dt)
    if not stand then return end
    local root = ghostRoot or character:FindFirstChild("HumanoidRootPart")
    local sRoot = stand:FindFirstChild("HumanoidRootPart")
    if not root or not sRoot then return end

    if stand:GetAttribute("Windup") then return end
    local bob = Vector3.new(0, math.sin(os.clock() * 2) * 0.15, 0)
    local goal = root.CFrame * CFrame.new(STAND_OFFSET) + bob
    if (sRoot.Position - goal.Position).Magnitude > 60 then
        sRoot.CFrame = goal
    else
        sRoot.CFrame = sRoot.CFrame:Lerp(goal, 1 - math.exp(-9 * dt))
    end

    local v = root.AssemblyLinearVelocity
    local speed = Vector3.new(v.X, 0, v.Z).Magnitude
    animate(speed, dt)
end)

local GOLD_UI, RED_UI = Color3.fromRGB(235, 185, 60), Color3.fromRGB(220, 30, 70)
local heldDone, pressId = false, 0

local function refreshButton()
    local word = isActive and "Rest" or "Show"
    btn.Text = armsMode and (word .. "\nArms") or word
    stroke.Color = armsMode and GOLD_UI or RED_UI
end

local function pop(from)
    scale.Scale = from
    TweenService:Create(scale, TweenInfo.new(0.25, Enum.EasingStyle.Back), {Scale = 1}):Play()
end

local function activate()
    if armsMode then task.spawn(spawnArms) else task.spawn(summon) end
end

local function deactivate()
    dismiss()
    removeArms()
end

btn.InputBegan:Connect(function(input)
    local kind = input.UserInputType
    if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch then return end
    pressId += 1
    local mine, released = pressId, false
    heldDone = false
    local conn
    conn = input.Changed:Connect(function()
        if input.UserInputState == Enum.UserInputState.End or input.UserInputState == Enum.UserInputState.Cancel then
            released = true
            conn:Disconnect()
        end
    end)
    TweenService:Create(scale, TweenInfo.new(HOLD_TIME), {Scale = 0.82}):Play()
    task.delay(HOLD_TIME, function()
        if released or mine ~= pressId then return end
        heldDone = true
        armsMode = not armsMode
        if isActive then
            deactivate()
            activate()
        end
        refreshButton()
        pop(1.25)
    end)
end)

btn.InputEnded:Connect(function(input)
    local kind = input.UserInputType
    if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch then
        pressId += 1
        pop(scale.Scale)
    end
end)

btn.Activated:Connect(function()
    if heldDone then heldDone = false return end
    if busy then return end
    busy = true
    isActive = not isActive
    refreshButton()
    if isActive then activate() else deactivate() end
    task.wait(0.3)
    busy = false
end)

player.CharacterAdded:Connect(function(newChar)
    character = newChar
end)

do
    local CFG = {
        timeScale = 1, arc = 0.7, touch = 0.8,
        boostGather = 0.3, boostHold = 0.12, boostSwing = 0.14, boostSettle = 0.5, boostSpeed = 150, boostCooldown = 2.5, duration = 2, finish = 1.0, appear = 0.1, glide = 0.06, cooldown = 4,
        slow = 0.09, fast = 0.055,
        punchDur = 0.18, punchDurDrop = 0.05, t1 = 0.25, t2 = 0.55, accel = 1.8,
        ghostPerPunch = 2, ghostLife = 0.24, ghostSpread = 0.6,
        range = 35, reachStand = -3.6, reachArms = -4.9, forwardStand = 3.2, forwardArms = 1.0,
        hitX = 0.8, hitYmin = -0.7, hitYmax = 1.2, hitZvar = 0.7, -- hitYmin/hitYmax: so quando nao ha alvo
        hitTorsoLift = 0.2, hitNeckLift = 0.3, hitPad = 0.15, hitLocalMin = -2.5, hitLocalMax = 3.5,
        guardX = 1.05, guardY = 0.1, guardZ = -1.9,
        windX = 1.9, windY = -0.05, windZ = -0.9,
        curveX = 2.1, curveYoff = 0.35,
        backX = 1.4, backYoff = -0.5, backZ = -2.6,
        shoulderX = 1.5, shoulderY = 0.55, shoulderZ = 0.25,
        shoulderPull = 0.25, shoulderRise = 0.1, shoulderPush = 0.9,
        rollBase = -0.35, rollExt = 1.25,
        weave = 0.04, weaveFreq = 1.6, bob = 0.04, bobFreq = 5.2, lean = 0.26, roll = 0.02,
        swayFreq = 2.2, yawSway = 0.02, torsoY = 0, torsoZ = 0, torsoPitch = 0,
        springK = 1, springD = 0.8, yawKick = 0.8, pitchKick = 1.2, pushKick = 3,
        headY = 0, headZ = 0, headBob = 0.02, headBobFreq = 9, headPitch = 0.9, headYaw = 1,
        headRoll = 0.015, headTurn = 0.02, headPitchOff = 0,
        legBase = 0.35, legAmp = 0.3, legSpeed = 0, legPhase = 1.57, legYaw = 0.6,
        stance = 0.5, legSpread = 0.08, legLift = 0.25,
        shiftKick = 0.3, legLunge = 0.2, legShiftSwing = 0.35, legShiftLift = 0.3,
        hipCounter = 0.5, headLag = 14, breath = 0.035,
        windRate = 30, shakeMul = 1, impactMul = 1,
    }
    local BLUR_ALPHA = 0.55
    local WIND_ALPHA = 0.68
    local SHAKE = {
        stand = {hit = 0.65, final = 2.4, rumble = 0.16, decay = 7,  finalDecay = 3.5},
        arms  = {hit = 0.45, final = 1.7, rumble = 0.10, decay = 11, finalDecay = 4.5},
    }
    local GHOSTS = 6
    local V = Vector3.new
    local running, template, building = false, nil, false
    local boosting = false

    local P = {
        ["Head"] = {ax = 0, ay = 0, az = 0, bob = 0, freq = 6, phase = 0, px = 0, py = 0, pz = 0, rPitch = 0, rPush = 0, rShift = 0, rYaw = 0, rx = 2, ry = 0, rz = 0},
        ["Torso"] = {ax = 0, ay = 0, az = 0, bob = 0, freq = 6, phase = 0, px = 0, py = 0, pz = 0, rPitch = 0, rPush = 0, rShift = 0, rYaw = 0, rx = 0, ry = 0, rz = 0},
        ["Left Leg"] = {ax = 0, ay = 0, az = 0, bob = 0, freq = 6, phase = 0, px = -0.28, py = 1.06, pz = -0.68, rPitch = 0, rPush = 0, rShift = 0, rYaw = 0, rx = 0, ry = 0, rz = 0},
        ["Right Leg"] = {ax = 0, ay = 0, az = 0, bob = 0, freq = 6, phase = 0, px = 0, py = -0.28, pz = 0.24, rPitch = 0, rPush = 0, rShift = 0, rYaw = 0, rx = 0, ry = 0, rz = 0},
    }

    local function partCF(p, t, yaw, pitch, push, shift)
        local w1 = math.sin(t * p.freq + p.phase)
        local w2 = math.sin(t * p.freq + p.phase + 1.3)
        local w3 = math.sin(t * p.freq + p.phase + 2.1)
        return CFrame.new(p.px + shift * p.rShift, p.py + w1 * p.bob, p.pz + push * p.rPush)
            * CFrame.Angles(math.rad(p.rx + w1 * p.ax) + pitch * p.rPitch, math.rad(p.ry + w2 * p.ay) + yaw * p.rYaw, math.rad(p.rz + w3 * p.az))
    end

    local b = btn:Clone()
    for _, n in ipairs({"Icon", "Lbl"}) do
        local x = b:FindFirstChild(n)
        if x then x:Destroy() end
    end
    b.TextTransparency = 0
    b.Size = UDim2.fromOffset(80, 80)
    b.Position = UDim2.new(0.62, 0, 0.78, 0)
    b.Text = "Barrage"
    b.Visible = false
    b.Parent = gui
    skin(b, 2)
    RunService.Heartbeat:Connect(function()
        b.Visible = isActive
    end)

    local function getTemplate()
        while building do task.wait() end
        if not template then
            building = true
            local ok, m = pcall(buildStand)
            building = false
            if ok then template = m else warn(m) end
        end
        return template
    end
    task.spawn(getTemplate)

    local function newRig(main)
        local model = template:Clone()
        model.Name = "StandFX"
        model:SetAttribute("StandFX", true)

        local hum = model:FindFirstChildOfClass("Humanoid")
        hum.RequiresNeck, hum.BreakJointsOnDeath = false, false
        hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
        hum.PlatformStand, hum.AutoRotate = true, false

        local rig = {model = model, limbs = {}, solid = {}}
        for _, name in ipairs({"Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg"}) do
            local part = model:FindFirstChild(name)
            if part then
                local limb = {part = part, pieces = {}, fx = {}}
                for _, d in ipairs(model:GetDescendants()) do
                    if d:IsA("Weld") and d.Part0 == part and d.Part1 then
                        limb.pieces[#limb.pieces + 1] = {p = d.Part1, rel = d.C0 * d.C1:Inverse()}
                        d:Destroy()
                    end
                end
                local function track(inst)
                    if inst:IsA("BasePart") or inst:IsA("Decal") then limb.fx[#limb.fx + 1] = inst end
                    for _, c in ipairs(inst:GetChildren()) do track(c) end
                end
                track(part)
                for _, piece in ipairs(limb.pieces) do track(piece.p) end
                rig.limbs[name] = limb
            end
        end

        for _, d in ipairs(model:GetDescendants()) do
            if d:IsA("Motor6D") then
                d:Destroy()
            elseif d:IsA("BasePart") then
                d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch, d.CastShadow = true, false, false, false, false
                rig.solid[#rig.solid + 1] = d
            elseif d:IsA("Highlight") then
                if main then d.OutlineTransparency = 0.15 else d:Destroy() end
            end
        end
        for _, name in ipairs({"Right Arm", "Left Arm"}) do
            local limb = rig.limbs[name]
            if limb then
                limb.trails = {}
                for _, axis in ipairs({V(0.48, 0, 0), V(0, 0, 0.48)}) do
                    local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
                    a0.Position, a1.Position = V(0, -0.75, 0) + axis, V(0, -0.75, 0) - axis
                    a0.Parent, a1.Parent = limb.part, limb.part
                    local trail = Instance.new("Trail")
                    trail.Attachment0, trail.Attachment1 = a0, a1
                    trail.Color = ColorSequence.new(Color3.fromRGB(190, 70, 100), WINE)
                    trail.Transparency = NumberSequence.new(BLUR_ALPHA, 1)
                    trail.WidthScale = NumberSequence.new(1, 0.4)
                    trail.Lifetime, trail.MinLength, trail.LightEmission = 0.09, 0.02, 0.15
                    trail.Enabled = false
                    trail.Parent = limb.part
                    limb.trails[#limb.trails + 1] = trail
                end
            end
        end

        if main then
            model.Parent = workspace
        else
            local pasta = workspace:FindFirstChild("FantasmasKC")
            if not pasta then
                pasta = Instance.new("Model")
                pasta.Name = "FantasmasKC"
                pasta:SetAttribute("StandFX", true)
                local contorno = Instance.new("Highlight")
                contorno.FillTransparency, contorno.OutlineTransparency = 1, 0.15
                contorno.OutlineColor = BLACK
                contorno.DepthMode = Enum.HighlightDepthMode.Occluded
                contorno.Parent = pasta
                pasta.Parent = workspace
            end
            model.Parent = pasta
        end
        if main then
            local ref = summonSound:FindFirstChild("Rig") or Instance.new("ObjectValue")
            ref.Name, ref.Value, ref.Parent = "Rig", model, summonSound
        end
        return rig
    end

    local function move(rig, name, cf)
        local limb = rig.limbs[name]
        if not limb then return end
        limb.part.CFrame = cf
        for _, piece in ipairs(limb.pieces) do piece.p.CFrame = cf * piece.rel end
    end

    local function show(rig, name, alpha)
        local limb = rig.limbs[name]
        if not limb then return end
        for _, d in ipairs(limb.fx) do
            d.Transparency = 1 - (1 - (d:GetAttribute("Shown") or 0)) * alpha
        end
    end

    local function armCF(anchor, fist, roll)
        local d = (fist - anchor).Unit
        local center = fist - d
        return CFrame.lookAt(center, center + d) * CFrame.Angles(math.pi / 2, 0, 0) * CFrame.Angles(0, roll, 0)
    end

    local function smooth(x) return x * x * (3 - 2 * x) end
    local function outCubic(x) return 1 - (1 - x) ^ 3 end
    local function bezier(a, c, z, x) return a:Lerp(c, x):Lerp(c:Lerp(z, x), x) end
    local function rand(a, z) return a + math.random() * (z - a) end

    local function guardAt(side)
        return V(side * CFG.guardX, CFG.guardY, CFG.guardZ)
    end

    local function punchPath(side, hit, p)
        local guard = guardAt(side)
        local wind = V(side * (CFG.windX + CFG.arc * 0.7), CFG.windY, CFG.windZ + CFG.arc * 0.5)
        local t1 = CFG.t1
        local t2 = math.max(CFG.t2, t1 + 0.05)
        if p < t1 then
            return guard:Lerp(wind, smooth(p / t1)), 0
        elseif p < t2 then
            local k = ((p - t1) / (t2 - t1)) ^ CFG.accel
            local curve = V(side * (CFG.curveX + CFG.arc * 2.6), hit.Y + CFG.curveYoff + CFG.arc * 0.4, wind.Z + (hit.Z - wind.Z) * (0.5 + CFG.arc * 0.2))
            return bezier(wind, curve, hit, k), k
        end
        local k = outCubic((p - t2) / (1 - t2))
        local back = V(side * (CFG.backX + CFG.arc * 0.8), hit.Y + CFG.backYoff, CFG.backZ)
        return bezier(hit, back, guard, k), 1 - k
    end

    local function fxPart(shape, size, cf, color, transparency)
        local p = Instance.new("Part")
        p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
        p.Shape, p.Material, p.Color = shape, Enum.Material.Neon, color
        p.Size, p.CFrame, p.Transparency = size, cf, transparency
        p.Parent = workspace
        return p
    end

    local function burst(part, goal, time)
        TweenService:Create(part, TweenInfo.new(time, Enum.EasingStyle.Quad), goal):Play()
        task.delay(time + 0.03, function() part:Destroy() end)
    end

    local SHOCK_ID = 111807562120064
    local SHOCK_ALPHA = 0.55
    local shockTexture = "rbxthumb://type=Asset&id=" .. SHOCK_ID .. "&w=420&h=420"
    task.spawn(function()
        local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. SHOCK_ID) end)
        local obj = ok and objs and objs[1]
        if not obj then return end
        local list = obj:GetDescendants()
        table.insert(list, 1, obj)
        for _, d in ipairs(list) do
            local tex = (d:IsA("Decal") or d:IsA("ParticleEmitter") or d:IsA("Beam")) and d.Texture
                or (d:IsA("ImageLabel") and d.Image)
            if tex and tex ~= "" then shockTexture = tex break end
        end
    end)

    local function shockwave(cf, size, time)
        local plate = fxPart(Enum.PartType.Block, V(size * 0.2, size * 0.2, 0.05),
            cf * CFrame.Angles(0, 0, rand(-math.pi, math.pi)), Color3.new(1, 1, 1), 1)
        local info = TweenInfo.new(time, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        for _, face in ipairs({Enum.NormalId.Front, Enum.NormalId.Back}) do
            local d = Instance.new("Decal")
            d.Face, d.Texture, d.Parent = face, shockTexture, plate
            d.Transparency = SHOCK_ALPHA
            TweenService:Create(d, TweenInfo.new(time, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Transparency = 1}):Play()
        end
        TweenService:Create(plate, info, {Size = V(size, size, 0.05), CFrame = plate.CFrame * CFrame.new(0, 0, -size * 0.12)}):Play()
        task.delay(time + 0.03, function() plate:Destroy() end)
    end

    local function impact(cf, power)
        if power > 3 then
            for i = 0, 2 do
                task.delay(i * 0.07, shockwave, cf * CFrame.new(0, 0, -i * 1.4), power * (1.4 + i * 0.5), 0.4)
            end
        else
            shockwave(cf, power * 2.4, 0.2)
        end
    end

    local function blurTrail(rig, name, on, clear)
        local limb = rig.limbs[name]
        if not limb or not limb.trails then return end
        for _, trail in ipairs(limb.trails) do
            if clear then trail:Clear() end
            trail.Enabled = on
        end
    end

    local function smear(from, to)
        local d = to - from
        if d.Magnitude < 0.5 then return end
        local cf = CFrame.lookAt(from:Lerp(to, 0.5), to) * CFrame.Angles(0, math.pi / 2, 0)
        local p = fxPart(Enum.PartType.Cylinder, V(d.Magnitude, 0.9, 0.9), cf, WINE, BLUR_ALPHA + 0.1)
        p.Material = Enum.Material.SmoothPlastic
        burst(p, {Size = V(d.Magnitude * 1.15, 0.25, 0.25), Transparency = 1}, 0.11)
    end

    local WIND_COLOR = Color3.fromRGB(225, 240, 255)

    local function gust(cf, len, speed)
        local p = fxPart(Enum.PartType.Block, V(0.13, 0.13, len * 0.5), cf, WIND_COLOR, 1)
        Instance.new("SpecialMesh", p).MeshType = Enum.MeshType.Sphere
        TweenService:Create(p, TweenInfo.new(0.07), {Transparency = WIND_ALPHA, Size = V(0.13, 0.13, len)}):Play()
        TweenService:Create(p, TweenInfo.new(0.26, Enum.EasingStyle.Sine), {CFrame = cf * CFrame.new(0, 0, speed)}):Play()
        task.delay(0.1, burst, p, {Transparency = 1, Size = V(0.02, 0.02, len * 0.7)}, 0.16)
    end

    local function wind(origin, depth, speed)
        local side = math.random() < 0.5 and -1 or 1
        local cf = origin * CFrame.new(side * rand(2, 4.5), rand(-1.5, 3.5), -depth - rand(0, 6))
            * CFrame.Angles(rand(-0.06, 0.06), side * rand(0, 0.12), 0)
        gust(cf, rand(2.5, 5.5), speed)
    end

    local function newSound(id, name)
        local snd = Instance.new("Sound")
        snd.Name, snd.SoundId, snd.Volume, snd.Parent = name, "rbxassetid://" .. id, 1.5, gui
        return snd
    end
    local sfx1 = newSound(139711219291318, "StandFX_SFX1")
    local sfx2 = newSound(103308538927082, "StandFX_SFX2")
    local standBarrage = newSound(114370883725431, "StandFX_StandBarrage")
    local standFinal = newSound(82337225796108, "StandFX_StandFinal")
    local ultSound = newSound(3373991228, "StandFX_Ultimato")
    local ultSound2 = newSound(120722155655764, "StandFX_Ultimato2")
    standBarrage.Looped = true
    local VOL = {barrage = 0.45, final = 1.4, fadeIn = 0.25}
    standBarrage.Volume, sfx1.Volume, sfx2.Volume = VOL.barrage, VOL.barrage, VOL.barrage
    task.spawn(function()
        pcall(function() game:GetService("ContentProvider"):PreloadAsync({sfx1, sfx2, standBarrage, standFinal, ultSound, ultSound2}) end)
        for _, snd in ipairs({sfx1, sfx2, standBarrage, standFinal, ultSound, ultSound2}) do
            if not snd.IsLoaded then warn("[Stand] ainda não carregou: " .. snd.Name) end
        end
    end)
    sfx1.Ended:Connect(function() sfx2:Play() end)

    local function playBarrageSound(withStand)
        for _, snd in ipairs({sfx1, sfx2, standBarrage, standFinal}) do
            snd:Stop()
            snd.TimePosition = 0
        end
        -- entra com fade
        standBarrage.Volume, sfx1.Volume, sfx2.Volume = 0, 0, VOL.barrage
        standFinal.Volume = VOL.final
        local snd = withStand and standBarrage or sfx1
        snd:Play()
        TweenService:Create(snd, TweenInfo.new(VOL.fadeIn), {Volume = VOL.barrage}):Play()
    end

    local camShake = CFrame.new()
    local function startShake()
        local applied
        RunService:BindToRenderStep("StandFXUndo", Enum.RenderPriority.Camera.Value - 1, function()
            local cam = workspace.CurrentCamera
            if applied then cam.CFrame = cam.CFrame * applied:Inverse() applied = nil end
        end)
        RunService:BindToRenderStep("StandFXShake", Enum.RenderPriority.Camera.Value + 1, function()
            local cam = workspace.CurrentCamera
            applied = camShake
            cam.CFrame = cam.CFrame * applied
        end)
        return function()
            RunService:UnbindFromRenderStep("StandFXShake")
            RunService:UnbindFromRenderStep("StandFXUndo")
            if applied then
                local cam = workspace.CurrentCamera
                cam.CFrame = cam.CFrame * applied:Inverse()
                applied = nil
            end
            camShake = CFrame.new()
        end
    end

    local function findTarget(root)
        local best, bestDist = nil, CFG.range
        for _, h in ipairs(workspace:GetDescendants()) do
            local m = h.Parent
            if h:IsA("Humanoid") and h.Health > 0 and m ~= character and m ~= stand and not m:GetAttribute("StandFX") then
                local r = m:FindFirstChild("HumanoidRootPart")
                local dist = r and (r.Position - root.Position).Magnitude
                if dist and dist < bestDist then best, bestDist = r, dist end
            end
        end
        return best
    end

    -- faixa vertical (altura no mundo) do centro do torso ate o pescoco do alvo; serve para R6 e R15
    local function aimBand(targetRoot)
        local m = targetRoot and targetRoot.Parent
        if not m then return nil end
        local torso = m:FindFirstChild("UpperTorso") or m:FindFirstChild("Torso")
        local head = m:FindFirstChild("Head")
        if not (torso and torso:IsA("BasePart") and head and head:IsA("BasePart")) then return nil end
        local low = torso.Position.Y + CFG.hitTorsoLift
        local high = head.Position.Y - head.Size.Y / 2 + CFG.hitNeckLift
        if high < low + 0.3 then high = low + 0.3 end
        return low, high
    end

    -- altura local (no espaco de bodyCF) que faz o ponto (x, y, z) cair na altura worldY do mundo
    local function hitLocalY(bodyCF, worldY, x, z)
        local y = (worldY - bodyCF.Position.Y - bodyCF.XVector.Y * x - bodyCF.ZVector.Y * z) / math.max(bodyCF.YVector.Y, 0.5)
        return math.clamp(y, CFG.hitLocalMin, CFG.hitLocalMax)
    end

    local function hideStand(model, hidden)
        if not model or not model.Parent then return end
        for _, d in ipairs(model:GetDescendants()) do
            if d:IsA("BasePart") or d:IsA("Decal") then
                d.LocalTransparencyModifier = hidden and 1 or 0
            elseif d:IsA("Highlight") then
                d.Enabled = not hidden
            end
        end
    end

    local BODY = {"Head", "Torso", "Left Leg", "Right Leg"}
    local ARMS = {[1] = "Right Arm", [-1] = "Left Arm"}

    local follow, followGen = nil, 0

    removeArms = function()
        followGen += 1
        if follow then follow.leaving = true end
        follow = nil
    end

    spawnArms = function()
        removeArms()
        local mine = followGen
        if not getTemplate() or mine ~= followGen then return end

        local f = {rig = newRig(true), cfs = {}, alpha = 0, leaving = false, hidden = false}
        follow = f
        local state, heading = {}, nil
        local noclip = RunService.Stepped:Connect(function()
            for _, p in ipairs(f.rig.solid) do p.CanCollide = false end
        end)

        local conn
        conn = RunService.RenderStepped:Connect(function(dt)
            dt = math.min(dt, 1 / 30)
            f.alpha = math.clamp(f.alpha + (f.leaving and -dt or dt) * 3, 0, 1)
            if f.leaving and f.alpha <= 0 then
                conn:Disconnect()
                noclip:Disconnect()
                f.rig.model:Destroy()
                return
            end
            local root = ghostRoot or character:FindFirstChild("HumanoidRootPart")
            if not root then return end

            local t = os.clock()
            local vel = root.AssemblyLinearVelocity
            local speed = V(vel.X, 0, vel.Z).Magnitude
            local move01 = math.clamp(speed / 16, 0, 1)
            local look = root.CFrame.Rotation
            heading = heading and heading:Lerp(look, 1 - math.exp(-9 * dt)) or look

            for side, name in pairs(ARMS) do
                local offset = V(
                    side * (2.15 + math.sin(t * 1.3 + side) * 0.12),
                    0.55 + math.sin(t * 2.2 + side * 1.4) * 0.22,
                    0.5 + move01 * 0.7 + math.sin(t * 1.7 + side * 2) * 0.1
                )
                local goal = root.Position + heading:VectorToWorldSpace(offset)
                local st = state[side]
                if not st or (st.pos - goal).Magnitude > 40 then
                    st = {pos = goal, vel = vel}
                    state[side] = st
                end
                st.vel += ((goal - st.pos) * 95 - (st.vel - vel) * 11) * dt
                st.pos += st.vel * dt

                local rel = heading:VectorToObjectSpace(st.vel - vel)
                local pitchA = 1.2 - move01 * 1.55 + math.sin(t * 2 + side) * 0.08
                    + math.clamp(rel.Z * 0.07 - rel.Y * 0.04, -0.8, 0.8)
                local flare = side * (0.16 + move01 * 0.12) - math.clamp(rel.X * 0.07, -0.6, 0.6)
                local cf = CFrame.new(st.pos) * heading
                    * CFrame.Angles(pitchA, 0, flare) * CFrame.Angles(0, -side * 0.3, 0)
                local bs = f.boostStart
                if bs then
                    local bt = os.clock() - bs
                    local lowH = V(side * 0.45, -3.35, -0.2)
                    local highH = V(side * 0.5, -1.0, -1.6)
                    local fl, mix
                    local gh = CFG.boostGather + CFG.boostHold
                    if bt < CFG.boostGather then
                        mix, fl = smooth(bt / CFG.boostGather), lowH
                    elseif bt < gh then
                        mix, fl = 1, lowH
                    else
                        if not f.launched then
                            f.launched = true
                            local hum = character:FindFirstChildOfClass("Humanoid")
                            local rv = root.AssemblyLinearVelocity
                            -- zera a velocidade vertical e aplica impulso proporcional à massa do personagem inteiro
                            root.AssemblyLinearVelocity = V(rv.X * 0.5, 0, rv.Z * 0.5)
                            root:ApplyImpulse(V(0, root.AssemblyMass * CFG.boostSpeed, 0))
                            if hum then hum:ChangeState(Enum.HumanoidStateType.Freefall) end
                            impact(CFrame.new(root.Position + heading:VectorToWorldSpace(V(0, -3.3, -0.3))), 3)
                            standFinal:Play()
                        end
                        local u = bt - gh
                        if u < CFG.boostSwing then
                            mix, fl = 1, lowH:Lerp(highH, outCubic(u / CFG.boostSwing))
                        else
                            mix, fl = 1 - smooth(math.clamp((u - CFG.boostSwing) / CFG.boostSettle, 0, 1)), highH
                        end
                        if u > CFG.boostSwing + CFG.boostSettle then f.boostStart = nil end
                    end
                    local anchor = root.Position + heading:VectorToWorldSpace(V(side * 2.2, -0.6, 2))
                    local fist = root.Position + heading:VectorToWorldSpace(fl)
                    cf = cf:Lerp(armCF(anchor, fist, side * 0.6), mix)
                end
                f.cfs[side] = cf
                move(f.rig, name, cf)
                show(f.rig, name, f.hidden and 0 or f.alpha)
            end

            local body = root.CFrame * CFrame.new(0, 0, 1)
            move(f.rig, "Torso", body)
            move(f.rig, "Head", body * CFrame.new(0, 1.5, 0))
            move(f.rig, "Left Leg", body * CFrame.new(-0.5, -2, 0))
            move(f.rig, "Right Leg", body * CFrame.new(0.5, -2, 0))
            local hrp = f.rig.model:FindFirstChild("HumanoidRootPart")
            if hrp then hrp.CFrame = body end
        end)
    end

    -- PREPARO DO BARRAGE: o stand sai de tras, contorna voce e arma a guarda na frente
    local WINDUP = 0.8 -- duracao maxima em segundos (inimigo longe ou sem alvo)
    local WINDUP_MIN = 0.3 -- duracao minima (inimigo colado em voce)
    local WINDUP_NEAR, WINDUP_FAR = 6, 30 -- distancias (studs) onde vale o minimo / o maximo
    local KEYS = { -- {momento 0..1, pose em graus}
        {0.30, {Root = {24, -14, 0}, Neck = {-10, 6, -12}, RA = {-28, 0, -45}, LA = {-35, 0, 45}, RL = {-4, 0, -35}, LL = {-4, 0, 28}}},
        {0.72, {Root = {14, 0, 0}, Neck = {-9, 0, 0}, RA = {-22, 0, 65}, LA = {-22, 0, -65}, RL = {-10, 0, -22}, LL = {-10, 0, -26}}},
        {1.00, {Root = {8, 0, 20}, Neck = {-4, 0, -18}, RA = {-30, 0, 10}, LA = {-15, 0, -100}, RL = {-10, 0, -26}, LL = {-10, 0, -30}}},
    }

    local function windup(root, target, model)
        local sRoot = model:FindFirstChild("HumanoidRootPart")
        if not sRoot or not joints then return end
        model:SetAttribute("Windup", true) -- pausa o idle
        local from = {}
        for name, j in pairs(joints) do from[name] = j.m.C0 end
        local start, origin, rel, startRot
        -- quanto mais perto o inimigo, mais rapida a preparacao
        local windTime = WINDUP
        if target and target.Parent then
            local d = (target.Position - root.Position).Magnitude
            windTime = WINDUP_MIN + (WINDUP - WINDUP_MIN) * math.clamp((d - WINDUP_NEAR) / (WINDUP_FAR - WINDUP_NEAR), 0, 1)
        end
        local t0 = os.clock()
        while root.Parent and stand == model do
            local k = math.clamp((os.clock() - t0) / windTime, 0, 1)

            -- mesma mira e distancia que o barrage usa, para nao dar salto na troca
            local aim = target and target.Parent and target.Position
            local dir = aim and V(aim.X - root.Position.X, 0, aim.Z - root.Position.Z)
                or V(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
            if dir.Magnitude < 0.1 then dir = V(0, 0, -1) end
            origin = CFrame.lookAt(root.Position, root.Position + dir)
            local forward = CFG.forwardStand
            if aim then forward += math.max(dir.Magnitude - 5 - forward, 0) end

            if not rel then
                start = origin:ToObjectSpace(sRoot.CFrame)
                rel, startRot = start.Position, start.Rotation
            end
            local side = rel.X > 0 and 1 or -1 -- contorna pelo lado em que ja esta
            local goal = V(0, 0.25 + CFG.torsoY, -forward + CFG.torsoZ)
            local e = smooth(k)
            local u = 1 - e
            local pos = rel * u^3 + V(side * 6, 1.6, 2.5) * (3 * u^2 * e)
                + V(side * 5, 0.6, goal.Z - 0.5) * (3 * u * e^2) + goal * e^3

            -- vira para onde voa e termina encarando o alvo
            local turn = -side * math.sin(math.pi * k) * 0.9
            local rot = startRot:Lerp(CFrame.Angles(0, turn, side * math.sin(math.pi * k) * 0.25), smooth(math.clamp(k / 0.25, 0, 1)))
            sRoot.CFrame = origin * CFrame.new(pos) * rot

            local prevT, prev = 0, nil
            for _, key in ipairs(KEYS) do
                if k <= key[1] then
                    local a = smooth(math.clamp((k - prevT) / (key[1] - prevT), 0, 1))
                    for name, j in pairs(joints) do
                        local p = key[2][name]
                        local to = j.base * CFrame.Angles(math.rad(p[1]), math.rad(p[2]), math.rad(p[3]))
                        local q = prev and prev[name]
                        local base = q and j.base * CFrame.Angles(math.rad(q[1]), math.rad(q[2]), math.rad(q[3])) or from[name]
                        j.m.C0 = base:Lerp(to, a)
                    end
                    break
                end
                prevT, prev = key[1], key[2]
            end

            if k >= 1 then break end
            RunService.RenderStepped:Wait()
        end
    end

    ---------------------------------------------------------------
    -- STUN DO ALVO: congela a animacao e contorce o corpo onde cada soco acerta (so no seu cliente)
    ---------------------------------------------------------------
    local newStun
    do
        local STUN = {spring = 150, damp = 9.5, maxAng = 1.5, maxShift = 1.2, maxVel = 28, recover = 0.4, hitMul = 1}
        local ROLES = {"torso", "head", "hips", "armR", "armL", "elbowR", "elbowL", "wristR", "wristL", "legR", "legL", "kneeR", "kneeL"}
        local POSE = { -- pose de stun (rad): vai entrando enquanto o alvo toma o barrage
            torso = V(0.22, 0, 0), head = V(0.3, 0, 0.12), hips = V(-0.08, 0, 0),
            armR = V(0.5, 0, 0.55), armL = V(0.5, 0, -0.55),
            elbowR = V(0.9, 0, 0), elbowL = V(0.9, 0, 0),
            wristR = V(0.2, 0, 0.3), wristL = V(0.2, 0, -0.3),
            legR = V(0.04, 0, 0.06), legL = V(0.04, 0, -0.06),
            kneeR = V(-0.12, 0, 0), kneeL = V(-0.12, 0, 0),
        }
        local TREMOR = {torso = 0.035, head = 0.09, hips = 0.02, armR = 0.1, armL = 0.1, elbowR = 0.12, elbowL = 0.12,
            wristR = 0.2, wristL = 0.2, legR = 0.04, legL = 0.04, kneeR = 0.06, kneeL = 0.06}
        local PHASE = {}
        for i, n in ipairs(ROLES) do PHASE[n] = i * 1.3 end
        -- nome da peca (Part1 do Motor6D) -> papeis que ela segue.
        -- root = e a raiz da cadeia (recebe o tranco T); plant = ignora a rotacao do pai (pe fica no chao)
        local R6 = {
            ["Torso"] = {roles = {torso = 0.7}, root = true, pivot = V(0, -1, 0)},
            ["Head"] = {roles = {head = 1}},
            ["Right Arm"] = {roles = {armR = 1}}, ["Left Arm"] = {roles = {armL = 1}},
            ["Right Leg"] = {roles = {legR = 1}, plant = true}, ["Left Leg"] = {roles = {legL = 1}, plant = true},
        }
        local R15 = {
            LowerTorso = {roles = {hips = 0.5}, root = true},
            UpperTorso = {roles = {torso = 1}},
            Head = {roles = {head = 1}},
            RightUpperArm = {roles = {armR = 1}}, LeftUpperArm = {roles = {armL = 1}},
            RightLowerArm = {roles = {elbowR = 1}}, LeftLowerArm = {roles = {elbowL = 1}},
            RightHand = {roles = {wristR = 1}}, LeftHand = {roles = {wristL = 1}},
            RightUpperLeg = {roles = {legR = 1}, plant = true}, LeftUpperLeg = {roles = {legL = 1}, plant = true},
            RightLowerLeg = {roles = {kneeR = 1}}, LeftLowerLeg = {roles = {kneeL = 1}},
        }

        -- clone que ignora Archivable=false (jogos marcam o char de player assim) e restaura depois
        local function safeClone(m)
            local changed = {}
            pcall(function()
                if not m.Archivable then changed[#changed + 1] = m m.Archivable = true end
                for _, d in ipairs(m:GetDescendants()) do
                    if not d.Archivable then changed[#changed + 1] = d d.Archivable = true end
                end
            end)
            local ok, c = pcall(function() return m:Clone() end)
            for _, d in ipairs(changed) do pcall(function() d.Archivable = false end) end
            return ok and c or nil
        end

        -- fallback: monta o boneco pelo HumanoidDescription do player (aparencia do perfil)
        local descCache = {}
        local function descClone(plr, realModel)
            local rig = realModel:FindFirstChild("UpperTorso") and Enum.HumanoidRigType.R15 or Enum.HumanoidRigType.R6
            local desc = descCache[plr.UserId]
            if not desc then
                local ok, d = pcall(function() return Players:GetHumanoidDescriptionFromUserId(plr.UserId) end)
                if not (ok and d) then warn("[K1ng] stun: GetHumanoidDescriptionFromUserId falhou: " .. tostring(d)) return nil end
                desc = d
                descCache[plr.UserId] = d
            end
            local ok, m = pcall(function() return Players:CreateHumanoidModelFromDescription(desc, rig) end)
            if not (ok and m) then warn("[K1ng] stun: CreateHumanoidModelFromDescription falhou: " .. tostring(m)) return nil end
            return m
        end

        newStun = function(realModel)
            local realHrp = realModel and realModel:FindFirstChild("HumanoidRootPart")
            if not realHrp then return nil end
            local model, hrp, cloned = realModel, realHrp, false

            -- PLAYER: o cliente dono do personagem replica CFrame/animacao por cima do que voce escreve
            -- (NPC nao tem isso). Entao a pose vai num clone ANCORADO so no seu cliente e o real fica invisivel.
            local USE_CLONE_FOR_ALL = true -- false = so player usa clone
            if USE_CLONE_FOR_ALL or Players:GetPlayerFromCharacter(realModel) then
                local c = safeClone(realModel)
                local plr = Players:GetPlayerFromCharacter(realModel)
                if not (c and c:FindFirstChild("HumanoidRootPart")) then
                    if c then c:Destroy() end
                    warn("[K1ng] stun: Clone() do alvo falhou" .. (plr and ", tentando HumanoidDescription" or ""))
                    c = plr and descClone(plr, realModel) or nil
                end
                local cH = c and c:FindFirstChild("HumanoidRootPart")
                if not cH then warn("[K1ng] stun: sem clone, caindo no personagem real (nao pega em player)") end
                if cH then
                    for _, d in ipairs(c:GetDescendants()) do
                        if d:IsA("Script") or d:IsA("LocalScript") or d:IsA("Highlight") or d:IsA("ParticleEmitter") then
                            d:Destroy()
                        elseif d:IsA("BasePart") then
                            d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = true, false, false, false
                        end
                    end
                    local cHum = c:FindFirstChildOfClass("Humanoid")
                    if cHum then
                        for _, tr in ipairs(cHum:GetPlayingAnimationTracks()) do pcall(tr.Stop, tr, 0) end
                        pcall(function()
                            cHum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
                            cHum.RequiresNeck, cHum.BreakJointsOnDeath = false, false
                            cHum.PlatformStand = true
                        end)
                    end
                    c:SetAttribute("StandFX", true) -- findTarget ignora
                    c.Name = realModel.Name .. "_KCStun"
                    cH.CFrame = realHrp.CFrame
                    c.Parent = workspace
                    model, hrp, cloned = c, cH, true
                end
            end
            print("[K1ng] stun: alvo=" .. realModel.Name .. " player=" .. tostring(Players:GetPlayerFromCharacter(realModel) ~= nil) .. " clone=" .. tostring(cloned))
            local function abort() if cloned then model:Destroy() end end

            local map = model:FindFirstChild("UpperTorso") and R15 or R6

            -- IMPORTANTE: em jogador de verdade o Animator dele fica reescrevendo o Motor6D.Transform
            -- todo frame (mesmo com a track travada em Speed 0), entao so trocar C0 nao segura a pose.
            -- A solucao e a mesma que o resto do script ja usa pros rigs do Stand: tira o Motor6D do
            -- caminho (so no seu cliente) e desenha a pose direto via Part.CFrame.
            local nodes, order, saved = {}, {}, {}
            local function mine(part)
                if not part then return nil end
                if part:IsDescendantOf(model) then return part end
                return model:FindFirstChild(part.Name, true)
            end
            -- Roblox novo (Avatar Joint Upgrade): Motor6D virou AnimationConstraint (Attachment0/1 no lugar de Part0/Part1+C0/C1)
            local function jointInfo(m)
                if m:IsA("Motor6D") then
                    return m.Part0, m.Part1, m.C0, m.C1
                elseif m:IsA("AnimationConstraint") then
                    local a0, a1 = m.Attachment0, m.Attachment1
                    if a0 and a1 and a0.Parent and a1.Parent and a0.Parent:IsA("BasePart") and a1.Parent:IsA("BasePart") then
                        return a0.Parent, a1.Parent, a0.CFrame, a1.CFrame
                    end
                end
                return nil
            end
            for _, m in ipairs(model:GetDescendants()) do
                if m:IsA("Motor6D") or m:IsA("AnimationConstraint") then
                    local j0, j1, jc0, jc1 = jointInfo(m)
                    local p0, p1 = mine(j0), mine(j1)
                    if p0 and p1 then
                        local isMotor = m:IsA("Motor6D")
                        saved[#saved + 1] = {name = m.Name, parent = m.Parent, part0 = p0, part1 = p1, c0 = jc0, c1 = jc1, inst = (not isMotor) and m or nil}
                        local d = map[p1.Name]
                        nodes[p1] = {part0 = p0, c0 = jc0, c1inv = jc1:Inverse(), d = d}
                        if isMotor or cloned then m:Destroy() else m.Enabled = false end
                    end
                end
            end
            print("[K1ng] stun: motores=" .. #saved)
            if #saved == 0 then warn("[K1ng] stun: nenhum Motor6D/AnimationConstraint achado") abort() return nil end

            -- ordena da raiz pra fora: cada parte so entra depois que o pai dela ja foi resolvido
            local resolved = {[hrp] = true}
            local pending = {}
            for part1 in pairs(nodes) do pending[#pending + 1] = part1 end
            while #pending > 0 do
                local progressed = false
                for i = #pending, 1, -1 do
                    local part1 = pending[i]
                    if resolved[nodes[part1].part0] then
                        order[#order + 1] = part1
                        resolved[part1] = true
                        table.remove(pending, i)
                        progressed = true
                    end
                end
                if not progressed then break end -- parte orfa (nao deveria acontecer num rig normal)
            end

            local function restoreMotors()
                for _, sv in ipairs(saved) do
                    if sv.inst then
                        if sv.inst.Parent then sv.inst.Enabled = true end
                        continue
                    end
                    local m = Instance.new("Motor6D")
                    m.Name, m.Part0, m.Part1, m.C0, m.C1 = sv.name, sv.part0, sv.part1, sv.c0, sv.c1
                    m.Parent = sv.parent
                end
            end
            print("[K1ng] stun: ordem=" .. #order)
            if #order == 0 then warn("[K1ng] stun: ordem vazia (raiz nao bate)") if not cloned then restoreMotors() end abort() return nil end

            local lockCF = hrp.CFrame

            -- acessorios/roupas (Handle) sao BasePart ancoradas e nao seguem mais o corpo (as welds nao movem peca ancorada):
            -- acha cada peca solta ligada por weld a uma parte do rig e guarda o offset pra reposicionar todo frame
            local followers = {}
            if cloned then
                local links = {}
                for _, d in ipairs(model:GetDescendants()) do
                    if (d:IsA("Weld") or d:IsA("ManualWeld") or d:IsA("Snap") or d:IsA("WeldConstraint")) and d.Part0 and d.Part1 then
                        links[#links + 1] = {mine(d.Part0), mine(d.Part1)}
                    end
                end
                local known = {[hrp] = true}
                for part1 in pairs(nodes) do known[part1] = true end
                local progressed = true
                while progressed do
                    progressed = false
                    for _, l in ipairs(links) do
                        local a, b = l[1], l[2]
                        if a and b and (known[a] == true) ~= (known[b] == true) then
                            local base, f = known[a] and a or b, known[a] and b or a
                            followers[#followers + 1] = {part = f, base = base, off = base.CFrame:ToObjectSpace(f.CFrame)}
                            known[f] = true
                            progressed = true
                        end
                    end
                end
            end

            local origT = {}
            local function hideReal(h)
                if not cloned or not realModel.Parent then return end
                for _, d in ipairs(realModel:GetDescendants()) do
                    if d:IsA("BasePart") or d:IsA("Decal") then
                        d.LocalTransparencyModifier = h and 1 or 0
                        if h then
                            if origT[d] == nil then origT[d] = d.Transparency end
                            d.Transparency = 1
                        elseif origT[d] ~= nil then
                            d.Transparency = origT[d]
                            origT[d] = nil
                        end
                    end
                end
            end
            hideReal(true)
            local rehideAt = 0

            local S = {root = hrp}
            local R = {}
            for _, n in ipairs(ROLES) do R[n] = {a = V(0, 0, 0), v = V(0, 0, 0)} end
            local T = {p = V(0, 0, 0), v = V(0, 0, 0)}
            local level, clock, flash = 0, 0, 0
            local frozen, released, releasedAt = false, false, 0
            local FLY_DUR, FLY_DIST = 1.0, 95
            local dbgFrames, dbgHit = 0, false
            local flying, flyT0, flyStart, flyDir, flySpin = false, 0, V(0, 0, 0), V(0, 0, 1), V(0, 1, 0)

            local hl = Instance.new("Highlight")
            hl.Name, hl.FillColor, hl.FillTransparency, hl.OutlineTransparency = "StandFX_Hit", Color3.new(1, 1, 1), 1, 1
            hl.DepthMode = Enum.HighlightDepthMode.Occluded
            hl.Parent = model

            local function kick(r, dv)
                local v = r.v + dv
                if v.Magnitude > STUN.maxVel then v = v.Unit * STUN.maxVel end
                r.v = v
            end

            local conn
            local function finish()
                if conn then conn:Disconnect() conn = nil end
                if cloned then
                    hideReal(false)
                    model:Destroy()
                else
                    restoreMotors()
                end
                hl:Destroy()
            end

            conn = RunService.RenderStepped:Connect(function(dt)
                dt = math.min(dt, 1 / 30)
                if not (realModel.Parent and realHrp.Parent and model.Parent and hrp.Parent) then
                    warn("[K1ng] stun: encerrou (real=" .. tostring(realModel.Parent ~= nil) .. " realHrp=" .. tostring(realHrp.Parent ~= nil)
                        .. " clone=" .. tostring(model.Parent ~= nil) .. " cloneHrp=" .. tostring(hrp.Parent ~= nil) .. ")")
                    finish() return
                end
                dbgFrames += 1
                if dbgFrames == 1 or dbgFrames == 40 or dbgFrames == 120 then
                    print(string.format("[K1ng] stun frame %d: level=%.2f frozen=%s cloneParent=%s dist=%.1f", dbgFrames, level, tostring(frozen),
                        tostring(model.Parent and model.Parent.Name), (hrp.Position - realHrp.Position).Magnitude))
                end
                if cloned then
                    if flying then
                        local k = math.clamp((os.clock() - flyT0) / FLY_DUR, 0, 1)
                        local e = 1 - (1 - k) ^ 3
                        local arc = math.sin(k * math.pi) * 9
                        hrp.CFrame = CFrame.new(flyStart + flyDir * FLY_DIST * e + V(0, arc, 0)) * CFrame.fromAxisAngle(flySpin, k * 14)
                        if k >= 1 then finish() return end
                    else
                        hrp.CFrame = lockCF -- parado durante o barrage, nao segue o alvo real
                    end
                    if clock >= rehideAt then rehideAt = clock + 0.5 hideReal(true) end
                end
                clock += dt
                if released and not flying then
                    level = math.max(level - dt / STUN.recover, 0)
                elseif frozen or flying then
                    level = math.min(level + dt * 6, 1)
                end

                local calm = 0
                for _, r in pairs(R) do
                    r.v += (-STUN.spring * r.a - STUN.damp * r.v) * dt
                    r.a += r.v * dt
                    calm += r.v.Magnitude + r.a.Magnitude
                end
                T.v += (-STUN.spring * T.p - STUN.damp * T.v) * dt
                T.p += T.v * dt
                if T.p.Magnitude > STUN.maxShift then T.p = T.p.Unit * STUN.maxShift end
                calm += T.v.Magnitude + T.p.Magnitude

                flash = math.max(flash - dt * 7, 0)
                hl.FillTransparency = 1 - 0.5 * flash

                if released and not flying and level <= 0 and (calm < 0.04 or clock - releasedAt > 1.2) then
                    finish()
                    return
                end

                local lim = STUN.maxAng
                local rootCF = hrp.CFrame * CFrame.new(T.p)
                for _, part1 in ipairs(order) do
                    local n = nodes[part1]
                    if part1.Parent then
                        local ax, ay, az = 0, 0, 0
                        if n.d then
                            for role, w in pairs(n.d.roles) do
                                local a, pose = R[role].a, POSE[role]
                                local nm, ph = (TREMOR[role] or 0) * level, PHASE[role]
                                ax += w * (a.X + pose.X * level + nm * math.sin(clock * 38 + ph))
                                ay += w * (a.Y + pose.Y * level + nm * 0.6 * math.sin(clock * 31 + ph * 1.7))
                                az += w * (a.Z + pose.Z * level + nm * math.sin(clock * 44 + ph * 2.3))
                            end
                        end
                        if n.d and n.d.plant then ay = 0 end
                        local piv = (n.d and n.d.pivot) or n.c0.Position
                        local joint = CFrame.new(piv) * CFrame.Angles(math.clamp(ax, -lim, lim), math.clamp(ay, -lim, lim), math.clamp(az, -lim, lim))
                            * CFrame.new(-piv) * n.c0 * n.c1inv
                        -- pernas plantadas: ignora a rotacao/tranco do pai, so segue a raiz (hrp) parada
                        local parentCF = (n.d and n.d.plant) and hrp.CFrame or ((n.d and n.d.root) and rootCF or n.part0.CFrame)
                        part1.CFrame = parentCF * joint
                    end
                end
                for _, f in ipairs(followers) do
                    if f.part.Parent and f.base.Parent then f.part.CFrame = f.base.CFrame * f.off end
                end
            end)

            -- soco que acerta worldPos vindo na direcao dirWorld: tudo e calculado no espaco do ALVO,
            -- entao frente, costas e lados reagem certo (empurra pra longe de onde o soco vem)
            function S.hit(worldPos, dirWorld, power)
                if released then return end
                if not dbgHit then dbgHit = true print("[K1ng] stun: 1o hit recebido") end
                power = (power or 1) * STUN.hitMul
                frozen = true
                flash = math.min(flash + 0.6 * math.min(power, 2), 1)
                local cf = hrp.CFrame
                local lp = cf:PointToObjectSpace(worldPos)
                local ld = cf:VectorToObjectSpace(dirWorld)
                local p = V(ld.X, 0, ld.Z)
                p = p.Magnitude > 0.05 and p.Unit or V(0, 0, 1) -- direcao do empurrao (horizontal)
                local h = math.clamp(lp.Y / 1.6, -1, 1)          -- -1 barriga ... +1 pescoco
                local twist = math.clamp(-(lp.X * p.Z - lp.Z * p.X) / 1.2, -1, 1) -- lado atingido em relacao ao golpe
                local lean = 2.5 + (h >= 0 and 8 or 10.5) * h    -- alto: arqueia, baixo: dobra sobre o soco
                local j = rand(0.75, 1.3)
                kick(R.torso, V(p.Z * lean, twist * 6 + rand(-2.5, 2.5), -p.X * lean) * power * j)
                kick(R.hips, V(-p.Z * 2, rand(-2, 2), p.X * 2) * power)
                local hw = 6 + 6 * math.max(h, 0)
                kick(R.head, V(p.Z * hw, rand(-8, 8), -p.X * hw + rand(-3, 3)) * power * rand(0.8, 1.3))
                for _, s in ipairs({1, -1}) do
                    local f = s == 1 and "R" or "L"
                    local mine = (lp.X * s > 0.3) and 1.7 or 1 -- o braco do lado atingido voa mais
                    kick(R["arm" .. f], V(p.Z * rand(3, 9) + rand(-2, 2), rand(-3, 3), s * rand(5, 11) * mine - p.X * rand(2, 5)) * power)
                    kick(R["elbow" .. f], V(rand(4, 12) * mine, 0, 0) * power)
                    kick(R["wrist" .. f], V(rand(-5, 8), rand(-6, 6), s * rand(2, 8)) * power)
                    kick(R["leg" .. f], V(-p.Z * rand(0, 2.5), 0, rand(-1.5, 1.5)) * power)
                    kick(R["knee" .. f], V(-rand(1, 3), 0, 0) * power)
                end
                T.v += V(p.X, 0, p.Z) * (power * 3.2)
            end

            function S.final(worldPos, dirWorld)
                S.hit(worldPos, dirWorld, 3)
                local ld = hrp.CFrame:VectorToObjectSpace(dirWorld)
                T.v += V(ld.X, 0, ld.Z) * 14
                flash = 1
            end

            -- soco final: o clone (com a pose/tremor de stun) voa girando e deixa trail semi transparente.
            -- retorna false se nao ha clone (ai o chamador cai no beatdownClone antigo)
            function S.launch(dirWorld)
                if not cloned then warn("[K1ng] launch: sem clone, usando beatdownClone") return false end
                if flying then return true end
                print("[K1ng] launch: clone voando")
                local d = V(dirWorld.X, 0, dirWorld.Z)
                flyDir = d.Magnitude > 0.05 and d.Unit or V(0, 0, 1)
                local sp = V(rand(-1, 1), 1, rand(-1, 1))
                flySpin = sp.Magnitude > 0.01 and sp.Unit or V(0, 1, 0)
                flyStart, flyT0, flying = hrp.Position, os.clock(), true

                local TRAIL_PARTS = {HumanoidRootPart = true, Head = true, Torso = true, UpperTorso = true,
                    ["Right Arm"] = true, ["Left Arm"] = true, RightUpperArm = true, LeftUpperArm = true,
                    ["Right Leg"] = true, ["Left Leg"] = true, RightUpperLeg = true, LeftUpperLeg = true}
                for _, part in ipairs(model:GetChildren()) do
                    if part:IsA("BasePart") and TRAIL_PARTS[part.Name] then
                        local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
                        a0.Position, a1.Position = V(0, part.Size.Y * 0.5, 0), V(0, -part.Size.Y * 0.5, 0)
                        a0.Parent, a1.Parent = part, part
                        local tr = Instance.new("Trail")
                        tr.Attachment0, tr.Attachment1 = a0, a1
                        tr.Lifetime, tr.MinLength, tr.FaceCamera, tr.LightEmission = 0.55, 0, true, 0.6
                        tr.Color = ColorSequence.new(Color3.fromRGB(220, 30, 70), WINE)
                        tr.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(1, 1)})
                        tr.WidthScale = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0)})
                        tr.Parent = part
                    end
                end
                return true
            end

            function S.release()
                if released then return end
                released, releasedAt = true, clock
            end

            return S
        end
    end


    ---------------------------------------------------------------
    -- FLING DO ALVO (copiado do sistema do T3sTheHand/XJ_Fling): burst de velocidade
    -- por toque. O SEU corpo vai ate o alvo e volta a cada frame (camera desacoplada
    -- nesse meio tempo); a fisica real transfere a velocidade ao alvo. Mais forte que
    -- no TheHand (POWER do TheHand = 20 bi; aqui 1.75x).
    ---------------------------------------------------------------
    local KCFling = {}
    do
        local POWER = 35000000000
        local TIME = 1.1
        local AWAKE_THRESHOLD, WAKE_Y, WAKE_JITTER = 1, 0.1, 0.02
        local conn, anchor, origSubject, origType, myRoot

        local function cleanup()
            if conn then conn:Disconnect() conn = nil end
            if anchor then
                local cam = workspace.CurrentCamera
                if cam then
                    pcall(function()
                        cam.CameraSubject = origSubject
                        if origType then cam.CameraType = origType end
                    end)
                end
                anchor:Destroy()
                anchor = nil
            end
            myRoot = nil
        end
        KCFling.stop = cleanup

        function KCFling.start(casterRoot, targetRoot)
            if not (casterRoot and casterRoot.Parent and targetRoot and targetRoot.Parent) then return end
            cleanup()
            myRoot = casterRoot
            local home = casterRoot.CFrame
            local cam = workspace.CurrentCamera
            if cam then
                origSubject, origType = cam.CameraSubject, cam.CameraType
                anchor = Instance.new("Part")
                anchor.Name, anchor.Size, anchor.Transparency = "KCFlingCamAnchor", V(1, 1, 1), 1
                anchor.CanCollide, anchor.Anchored = false, true
                anchor.CFrame = home
                anchor.Parent = workspace
                cam.CameraType = Enum.CameraType.Custom
                cam.CameraSubject = anchor
            end
            local t0, burst = os.clock(), 0
            conn = RunService.Heartbeat:Connect(function()
                if os.clock() - t0 > TIME or not casterRoot.Parent or myRoot ~= casterRoot then
                    cleanup()
                    return
                end
                local tRoot = targetRoot
                if not (tRoot and tRoot.Parent) then cleanup() return end
                local tHum = tRoot.Parent:FindFirstChildOfClass("Humanoid")
                if tHum and tHum.Health <= 0 then cleanup() return end

                local homeCF = casterRoot.CFrame
                if anchor then anchor.CFrame = homeCF end
                local vel, angVel = casterRoot.AssemblyLinearVelocity, casterRoot.AssemblyAngularVelocity
                burst += 1
                local sign = burst % 2 == 0 and 1 or -1
                casterRoot.CFrame = tRoot.CFrame
                casterRoot.AssemblyLinearVelocity = V(POWER * sign, POWER, POWER * -sign)
                casterRoot.AssemblyAngularVelocity = V(POWER * -sign, POWER * sign, POWER)

                RunService.RenderStepped:Wait()

                if conn and casterRoot.Parent then
                    local still = vel.Magnitude < AWAKE_THRESHOLD
                    casterRoot.AssemblyLinearVelocity = still and V(0, WAKE_Y, 0) or vel
                    casterRoot.AssemblyAngularVelocity = angVel
                    casterRoot.CFrame = homeCF * CFrame.new(still and WAKE_JITTER * sign or 0, 0, 0)
                end
            end)
        end
    end

    -- clone do alvo que leva o socao e voa longe (so visual); o alvo real fica escondido
    -- no seu cliente enquanto isso e some de verdade via KCFling
    local function beatdownClone(targetRoot, dirWorld)
        local targetChar = targetRoot.Parent
        if not targetChar then return end
        local ok, clone = pcall(function() return targetChar:Clone() end)
        if not ok or not clone then return end
        for _, d in ipairs(clone:GetDescendants()) do
            if d:IsA("Script") or d:IsA("LocalScript") then
                d:Destroy()
            elseif d:IsA("BasePart") then
                d.CanCollide, d.Anchored = false, true
            elseif d:IsA("Highlight") or d:IsA("ParticleEmitter") then
                d:Destroy()
            end
        end
        local cRoot = clone:FindFirstChild("HumanoidRootPart")
        if not cRoot then clone:Destroy() return end
        local cHum = clone:FindFirstChildOfClass("Humanoid")
        if cHum then
            for _, tr in ipairs(cHum:GetPlayingAnimationTracks()) do pcall(tr.Stop, tr, 0) end
            pcall(function() cHum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end)
        end
        clone.Name = targetChar.Name .. "_KCBeatdown"
        clone.Parent = workspace
        cRoot.CFrame = targetRoot.CFrame

        local dir = V(dirWorld.X, 0, dirWorld.Z)
        dir = dir.Magnitude > 0.05 and dir.Unit or V(0, 0, 1)
        -- pose de impacto: arqueia pra tras na direcao do soco
        for _, m in ipairs(clone:GetDescendants()) do
            if m:IsA("Motor6D") then
                local n = m.Part1.Name
                if n:find("Arm") or n:find("Hand") then
                    m.C0 *= CFrame.Angles(math.rad(rand(-80, -55)), 0, math.rad(rand(-20, 20)))
                elseif n == "Head" then
                    m.C0 *= CFrame.Angles(math.rad(rand(30, 45)), 0, math.rad(rand(-15, 15)))
                elseif n:find("Torso") then
                    m.C0 *= CFrame.Angles(math.rad(rand(20, 32)), 0, 0)
                elseif n:find("Leg") then
                    m.C0 *= CFrame.Angles(math.rad(rand(-20, -8)), 0, 0)
                end
            end
        end

        task.spawn(function()
            local t0, dur = os.clock(), 1.0
            local spinAxis = V(rand(-1, 1), 1, rand(-1, 1))
            spinAxis = spinAxis.Magnitude > 0.01 and spinAxis.Unit or V(0, 1, 0)
            local startPos, dist = cRoot.Position, 95
            while clone.Parent do
                local k = math.clamp((os.clock() - t0) / dur, 0, 1)
                local e = 1 - (1 - k) ^ 3
                local arc = math.sin(k * math.pi) * 9
                cRoot.CFrame = CFrame.new(startPos + dir * dist * e + V(0, arc, 0)) * CFrame.fromAxisAngle(spinAxis, k * 14)
                if k >= 1 then break end
                RunService.RenderStepped:Wait()
            end
            clone:Destroy()
        end)

        local function hide(h)
            if not targetChar.Parent then return end
            for _, d in ipairs(targetChar:GetDescendants()) do
                if d:IsA("BasePart") or d:IsA("Decal") then d.LocalTransparencyModifier = h and 1 or 0
                elseif d:IsA("Highlight") then d.Enabled = not h end
            end
        end
        hide(true)
        task.delay(1.1, function() hide(false) end)
    end

    local function run(root, rigs)
        local full = stand ~= nil
        local myStand = stand
        local target = findTarget(root)
        print("[K1ng] run: alvo = " .. (target and target.Parent and target.Parent.Name or "NENHUM (fora do range?)"))
        if full then
            windup(root, target, myStand)
            if stand ~= myStand or not root.Parent then return end
        end
        local stun = target and newStun(target.Parent)
        rigs.stun = stun
        local main = newRig(true)
        rigs[#rigs + 1] = main
        local ghosts = {}
        for i = 1, GHOSTS do
            local rig = newRig(false)
            rigs[#rigs + 1] = rig
            ghosts[i] = {rig = rig, start = -1, side = (i % 2 == 0) and 1 or -1, hit = Vector3.zero, shift = Vector3.zero}
        end
        if full then hideStand(myStand, true) end

        rigs.noclip = RunService.Stepped:Connect(function()
            for _, rig in ipairs(rigs) do
                for _, p in ipairs(rig.solid) do p.CanCollide = false end
            end
        end)

        local arms = {
            [1]  = {start = -10, dur = 0.28, hit = Vector3.zero, landed = true},
            [-1] = {start = -10, dur = 0.28, hit = Vector3.zero, landed = true},
        }
        local yaw, yawV, pitch, pitchV, push, pushV = 0, 0, 0, 0, 0, 0
        local shift, shiftV, headYS, headPS = 0, 0, 0, 0
        local shake = 0
        -- apos o preparo o stand ja esta na posicao: comeca socando direto
        local vt, last = full and CFG.appear + CFG.glide or 0, os.clock()
        local nextPunch, turn, gi, finisherHit = CFG.appear + CFG.glide, 1, 0, false
        local windAcc = 0
        local quake = full and SHAKE.stand or SHAKE.arms
        local shakeDecay, shakeSide = quake.decay, 1
        playBarrageSound(full)
        rigs.stopShake = startShake()
        local reach = full and CFG.reachStand or CFG.reachArms
        local finisher = math.random(2) == 1 and 1 or -1
        local home = follow
        local lastBody -- corpo do Stand no frame anterior (referencia para converter a altura do alvo)

        while root.Parent do
            local now = os.clock()
            local dt = math.min(now - last, 1 / 30) * CFG.timeScale
            last = now
            vt += dt
            local t = vt
            reach = full and CFG.reachStand or CFG.reachArms
            if t > CFG.appear + CFG.glide + CFG.duration + CFG.finish then break end

            local fight = t - CFG.appear - CFG.glide
            local finishing = fight > CFG.duration
            local ramp = math.clamp(fight / (CFG.duration * 0.2), 0, 1)

            local aimRoot = (stun and stun.root and stun.root.Parent) and stun.root or target -- mira no clone parado
            local aim = aimRoot and aimRoot.Parent and aimRoot.Position
            local dir = aim and V(aim.X - root.Position.X, 0, aim.Z - root.Position.Z)
                or V(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
            if dir.Magnitude < 0.1 then dir = V(0, 0, -1) end
            local origin = CFrame.lookAt(root.Position, root.Position + dir)
            local forward = full and CFG.forwardStand or CFG.forwardArms
            if aim then
                local glide = smooth(math.clamp((t - CFG.appear * 0.5) / (CFG.glide + CFG.appear * 0.5), 0, 1))
                forward += math.max(dir.Magnitude - 5 - forward, 0) * glide
                reach = math.clamp(-(dir.Magnitude - forward) + CFG.touch, -7.5, -2.5)
            end

            local bandLow, bandHigh = aimBand(target) -- torso -> pescoco do alvo (R6 e R15)
            local refBody = lastBody or (origin * CFrame.new(0, 0.25 + CFG.torsoY, -forward))

            if fight >= 0 and not finishing and t >= nextPunch then
                nextPunch = t + CFG.slow + (CFG.fast - CFG.slow) * ramp
                local a = arms[turn]
                a.start, a.dur, a.landed = t, math.max(0.04, CFG.punchDur - CFG.punchDurDrop * ramp), false
                local hx, hz = rand(-CFG.hitX, CFG.hitX) + turn * 0.25, reach - rand(0, CFG.hitZvar)
                local hy = rand(CFG.hitYmin, CFG.hitYmax)
                if bandLow then hy = hitLocalY(refBody, rand(bandLow, bandHigh), hx, hz) end
                a.hit = V(hx, hy, hz)
                for _ = 1, math.floor(CFG.ghostPerPunch + 0.5) do
                    gi = gi % #ghosts + 1
                    local g = ghosts[gi]
                    if g then
                        g.start, g.fresh, g.landed = t, true, false
                        local gx, gz = rand(-1.6, 1.6), reach - rand(-0.4, 0.8)
                        local gy = rand(-1.3, 1.8)
                        if bandLow then gy = hitLocalY(refBody, rand(bandLow - CFG.hitPad, bandHigh + CFG.hitPad), gx, gz) end
                        g.hit = V(gx, gy, gz)
                        g.shift = V(g.side * rand(0.4, 1.7), bandLow and rand(-0.25, 0.25) or rand(-1.2, 1.5), rand(-0.2, 0.8))
                    end
                end
                turn = -turn
            end

            yawV += (-170 * CFG.springK * yaw - 15 * CFG.springD * yawV) * dt
            yaw += yawV * dt
            pitchV += (-150 * CFG.springK * pitch - 14 * CFG.springD * pitchV) * dt
            pitch += pitchV * dt
            pushV += (-130 * CFG.springK * push - 14 * CFG.springD * pushV) * dt
            push += pushV * dt
            shiftV += (-90 * shift - 9 * shiftV) * dt
            shift += shiftV * dt

            local appear = outCubic(math.clamp(t / CFG.appear, 0, 1))
            local weave = math.sin(t * CFG.weaveFreq)
            local sway = math.sin(t * CFG.swayFreq)
            local e = math.clamp((fight - CFG.duration) / CFG.finish, 0, 1)
            local alpha = appear * (1 - math.clamp((e - 0.8) / 0.2, 0, 1))

            local twist = 0
            if finishing then
                if e < 0.45 then
                    twist = -finisher * 0.65 * smooth(e / 0.45)
                elseif e < 0.57 then
                    twist = finisher * (-0.65 + 1.2 * ((e - 0.45) / 0.12) ^ 2)
                else
                    twist = finisher * 0.55 * (1 - smooth(math.clamp((e - 0.7) / 0.3, 0, 1)))
                end
            end

            local body = origin
                * CFrame.new(weave * CFG.weave + shift, math.sin(t * CFG.bobFreq) * CFG.bob + 0.25 + CFG.torsoY, -forward - push + (1 - appear) * 2 + CFG.torsoZ)
                * CFrame.Angles(-CFG.lean * ramp + pitch + CFG.torsoPitch + math.sin(t * 3.1) * CFG.breath, yaw + twist + sway * CFG.yawSway, -weave * CFG.roll)
            local hips = body
            body = hips * CFrame.new(0, -1, 0) * partCF(P["Torso"], t, yaw, pitch, push, shift) * CFrame.new(0, 1, 0)
            lastBody = body

            -- soco final: altura local que cai no meio da faixa torso -> pescoco do alvo
            local finalY = 0.2
            if finishing and bandLow then
                finalY = hitLocalY(body, (bandLow + bandHigh) / 2, finisher * 0.2, reach - 1.6)
            end

            for side, a in pairs(arms) do
                local fist, ext
                if finishing then
                    local guard = guardAt(side)
                    if side ~= finisher then
                        local k = smooth(math.clamp(e / 0.45, 0, 1)) * (1 - smooth(math.clamp((e - 0.7) / 0.3, 0, 1)))
                        fist, ext = guard:Lerp(V(side * 1.8, -0.5, -0.7), k), -0.4 * k
                    else
                        local back = V(side * 2.1, 0.8, -0.2)
                        local slam = V(side * 0.2, finalY, reach - 1.6)
                        if e < 0.45 then
                            local k = smooth(e / 0.45)
                            fist = guard:Lerp(back, k) + V(rand(-0.07, 0.07), rand(-0.07, 0.07), 0) * k
                            ext = -0.3 * k
                        elseif e < 0.57 then
                            local k = ((e - 0.45) / 0.12) ^ 2
                            fist, ext = bezier(back, V(side * 2.5, 0.5, -2.4), slam, k), -0.3 + 1.6 * k
                        else
                            local k = smooth(math.clamp((e - 0.7) / 0.3, 0, 1))
                            fist, ext = slam:Lerp(guard, k), 1.3 * (1 - k)
                        end
                    end
                else
                    local p = math.clamp((t - a.start) / a.dur, 0, 1)
                    if p > 0 and p < 1 then
                        fist, ext = punchPath(side, a.hit, p)
                        if p >= math.max(CFG.t2, CFG.t1 + 0.05) and not a.landed then
                            a.landed = true
                            yawV += side * (CFG.yawKick + ramp * 0.3)
                            shiftV += side * CFG.shiftKick
                            pitchV -= CFG.pitchKick
                            pushV += CFG.pushKick
                            shake = math.max(shake, quake.hit * (0.7 + 0.3 * ramp))
                            shakeSide = side
                            impact(body * CFrame.new(a.hit + V(0, 0, -0.2)), (1.4 + ramp) * CFG.impactMul)
                            if stun then stun.hit(body * a.hit, origin.LookVector, 1 + ramp * 0.35) end
                            smear(body * V(side * 1.3, 0.55, -0.4), body * a.hit)
                        end
                    else
                        fist = guardAt(side) + V(math.sin(t * 6 + side) * 0.1, math.sin(t * 12 + side) * 0.07, 0)
                        ext = 0
                    end
                end
                local shoulder = V(side * (CFG.shoulderX - CFG.shoulderPull * ext), CFG.shoulderY + CFG.shoulderRise * ext, CFG.shoulderZ - CFG.shoulderPush * ext)
                local cf = armCF(body * shoulder, body * fist, side * (CFG.rollBase + CFG.rollExt * ext))
                local vis = alpha
                if home and home == follow and home.cfs[side] then
                    local back = smooth(math.clamp((e - 0.72) / 0.28, 0, 1))
                    cf = home.cfs[side]:Lerp(cf, appear * (1 - back))
                    vis = 1
                end
                move(main, ARMS[side], cf)
                show(main, ARMS[side], vis)
                blurTrail(main, ARMS[side], ext > 0.15 and vis > 0.5)
            end

            if finishing and e >= 0.45 and e < 0.57 then
                pitch, push = -0.3 * (e - 0.45) / 0.12, 1.1 * (e - 0.45) / 0.12
            end
            if finishing and e >= 0.57 and not finisherHit then
                finisherHit = true
                yawV, pitchV, pushV = 0, 2.5, -4
                shake, shakeDecay = quake.final, quake.finalDecay
                impact(body * CFrame.new(finisher * 0.2, finalY, reach - 2), 9)
                if stun then stun.final(body * V(finisher * 0.2, finalY, reach - 1.6), origin.LookVector) end
                if target and target.Parent then
                    if not (stun and stun.launch(origin.LookVector)) then
                        beatdownClone(target, origin.LookVector)
                    end
                    KCFling.start(root, target)
                end
                smear(body * V(finisher * 1.3, 0.55, -0.4), body * V(finisher * 0.2, finalY, reach - 1.6))
                if full then
                    standFinal.Volume = 0
                    standFinal:Play()
                    TweenService:Create(standFinal, TweenInfo.new(0.12), {Volume = VOL.final}):Play()
                end
                for _ = 1, 26 do wind(origin, forward, -11) end
            end

            move(main, "Torso", body)
            local hk = 1 - math.exp(-CFG.headLag * dt)
            headYS += (-yaw * CFG.headYaw + sway * CFG.headTurn - headYS) * hk
            headPS += (-pitch * CFG.headPitch + CFG.headPitchOff - headPS) * hk
            move(main, "Head", body * CFrame.new(0, 1 + CFG.headY + math.sin(t * CFG.headBobFreq) * CFG.headBob, CFG.headZ)
                * CFrame.Angles(headPS, headYS, math.sin(t * CFG.swayFreq + 1) * CFG.headRoll + weave * CFG.roll * 0.6)
                * partCF(P["Head"], t, yaw, pitch, push, shift) * CFrame.new(0, 0.5, 0))
            for side, name in pairs({[-1] = "Left Leg", [1] = "Right Leg"}) do
                local ph = t * CFG.legSpeed + side * CFG.legPhase
                local load = side * shift
                local swing = CFG.legBase + math.sin(ph) * CFG.legAmp - yaw * side * CFG.legYaw + push * CFG.legLunge + load * CFG.legShiftSwing
                local lift = math.max(0, math.sin(ph)) * CFG.legLift + math.max(0, -load) * CFG.legShiftLift
                local hip = -(yaw + twist + sway * CFG.yawSway) * CFG.hipCounter
                move(main, name, hips * CFrame.new(side * CFG.stance, -1 + lift, 0) * CFrame.Angles(-swing, hip, side * CFG.legSpread) * partCF(P[name], t, yaw, pitch, push, shift) * CFrame.new(0, -1, 0))
            end
            local root2 = main.model:FindFirstChild("HumanoidRootPart")
            if root2 then root2.CFrame = body end
            for _, name in ipairs(BODY) do show(main, name, full and alpha or 0) end

            for _, g in ipairs(ghosts) do
                local name = ARMS[g.side]
                local p = (t - g.start) / CFG.ghostLife
                move(g.rig, "Torso", body)
                if g.start > 0 and p < 1 and not finishing then
                    if stun and not g.landed and p >= 0.3 then
                        g.landed = true
                        stun.hit(body * g.hit, origin.LookVector, 0.5)
                    end
                    local q = math.min(CFG.t1 + 0.7 * p, 1)
                    local fist = punchPath(g.side, g.hit, q) + g.shift * CFG.ghostSpread
                    local shoulder = V(g.side * CFG.shoulderX, CFG.shoulderY, 0.2) + g.shift
                    move(g.rig, name, armCF(body * shoulder, body * fist, g.side * p))
                    show(g.rig, name, 1)
                    blurTrail(g.rig, name, true, g.fresh)
                    g.fresh = false
                else
                    show(g.rig, name, 0)
                    blurTrail(g.rig, name, false, true)
                end
            end

            if finishing and standBarrage.IsPlaying then
                -- crossfade: o barrage some enquanto o soco final entra
                standBarrage.Volume = VOL.barrage * (1 - smooth(math.clamp(e / 0.85, 0, 1)))
                if e >= 0.85 then standBarrage:Stop() end
            end

            if fight >= 0 and not finishing then
                windAcc += dt * CFG.windRate
                while windAcc >= 1 do
                    windAcc -= 1
                    wind(origin, forward, 7)
                end
            end

            shake *= math.exp(-shakeDecay * dt)
            local power = shake * CFG.shakeMul
            if fight >= 0 and not finishing then power = math.max(power, quake.rumble * CFG.shakeMul) end
            if full then
                camShake = CFrame.new(rand(-0.3, 0.3) * power, -math.abs(math.sin(t * 38)) * power, 0)
                    * CFrame.Angles(math.sin(t * 33) * power * 0.055, rand(-0.015, 0.015) * power, rand(-0.035, 0.035) * power)
            else
                camShake = CFrame.new(shakeSide * math.cos(t * 55) * power, rand(-0.3, 0.3) * power, 0)
                    * CFrame.Angles(rand(-0.015, 0.015) * power, math.sin(t * 47) * power * 0.03, shakeSide * math.sin(t * 41) * power * 0.065)
            end

            if follow then follow.hidden = true end
            RunService.RenderStepped:Wait()
        end

        if stun then stun.release() end
        KCFling.stop()
        if full then hideStand(myStand, false) end
    end

    local function boost()
        if running or boosting or not armsMode or not follow then return end
        local f = follow
        boosting = true
        veil(hotbar:FindFirstChild("BoostSlot"), CFG.boostCooldown)
        f.boostStart, f.launched = os.clock(), false
        task.delay(CFG.boostCooldown, function() boosting = false end)
    end

    local boostBtn = b:Clone()
    boostBtn.Size = UDim2.fromOffset(80, 80)
    boostBtn.Position = UDim2.new(0.62, 90, 0.78, 0)
    boostBtn.Text = "Pezinho"
    boostBtn.Visible = false
    boostBtn.Parent = gui
    skin(boostBtn, 3)
    boostBtn.Name = "BoostSlot"
    RunService.Heartbeat:Connect(function()
        boostBtn.Visible = isActive and armsMode
    end)
    boostBtn.Activated:Connect(boost)

    ---------------------------------------------------------------
    -- ULTIMATO: faixas de glitch -> mundo se despedaca -> espaco com estrelas
    ---------------------------------------------------------------
    local Lighting, Debris = game:GetService("Lighting"), game:GetService("Debris")
    local ULT = {glitch = 0.6, intro = 1, duration = 18, rebuild = 2.2, cooldown = 5, speedMul = 1, radius = 1200, maxParts = 3000, sliceOver = 24, cell = 12, maxSlices = 350, maxShards = 5000, skyId = 127974951932991}

    -- (desync por fflag removido: a flag foi patchada; o Ultimato usa clone client-only)
    local ultimating = false
    local ultCanStop = false -- false durante a animacao de ativacao (lock) e durante a remontagem/cooldown
    local ultStopReq = false -- true quando voce pede pra desativar manualmente

    -- ScreenGui so dos efeitos: ignora a barra do topo e a area segura (notch), cobrindo a tela inteira
    local fxGui = Instance.new("ScreenGui")
    fxGui.Name, fxGui.ResetOnSpawn, fxGui.DisplayOrder = "UltimatoFX", false, 1000
    fxGui.IgnoreGuiInset = true
    pcall(function() fxGui.ScreenInsets = Enum.ScreenInsets.None end)
    fxGui.Parent = player.PlayerGui

    -- INTRO: cole aqui os IDs das texturas, na ordem Erase 1 ate Erase 14 (0 = ignorar).
    -- Ao ativar toca de 1 ate 14; ao terminar toca de 14 ate 1.
    ULT.introFrame = 0.06  -- tempo de cada textura na tela, uma atras da outra
    ULT.introIds = {
        77571665123980, -- Erase 1
        130895450580213, -- Erase 2
        76631643520841, -- Erase 3
        128316257727329, -- Erase 4
        119334648373487, -- Erase 5
        91371165233753, -- Erase 6
        109435983244364, -- Erase 7
        85447974481382, -- Erase 8
        84937762344809, -- Erase 9
        90169833744107, -- Erase 10
        124710316984074, -- Erase 11
        86648441704148, -- Erase 12
        80694428270523, -- Erase 13
        91003902466548, -- Erase 14
    }
    local function introList(reverse, stride)
        local list = {}
        for _, id in ipairs(ULT.introIds) do
            if id ~= 0 then table.insert(list, "rbxassetid://" .. id) end
        end
        if stride and stride > 1 then -- menos quadrados: pega so 1 a cada "stride"
            local few = {}
            for i = 1, #list, stride do table.insert(few, list[i]) end
            if few[#few] ~= list[#list] then table.insert(few, list[#list]) end
            list = few
        end
        if reverse then
            for i = 1, math.floor(#list / 2) do list[i], list[#list - i + 1] = list[#list - i + 1], list[i] end
        end
        return list
    end
    local function playSeq(holder, reverse, total, stride)
        -- uma unica imagem: cada textura troca a anterior, uma atras da outra, sem empilhar
        local im = holder:FindFirstChild("Seq")
        if not im then
            im = Instance.new("ImageLabel")
            im.Name = "Seq"
            im.Size, im.BackgroundTransparency, im.BorderSizePixel = UDim2.fromScale(1, 1), 1, 0
            im.ScaleType, im.ZIndex = Enum.ScaleType.Stretch, 65
            im.Parent = holder
        end
        holder.Visible = true
        -- avanca pelo relogio: dura exatamente "total" segundos (pula quadros se precisar)
        local list = introList(reverse, stride)
        total = total or #list * ULT.introFrame
        local start = os.clock()
        while os.clock() - start < total do
            im.Image = list[math.min(math.floor((os.clock() - start) / total * #list) + 1, #list)] or ""
            task.wait()
        end
        holder.Visible = false
        im.Image = ""
    end
    -- cutscene do Stand: mesmas texturas do Ultimato, so que mais rapida e com metade dos quadrados
    ULT.standStride = 2
    ULT.standFrames = {}
    for _, asset in ipairs(introList(false, ULT.standStride)) do
        local im = Instance.new("ImageLabel")
        im.Size, im.BackgroundTransparency, im.BorderSizePixel = UDim2.fromOffset(1, 1), 1, 0
        im.ScaleType, im.ZIndex = Enum.ScaleType.Stretch, 65
        im.Image, im.ImageTransparency = asset, 0.99
        im.Parent = fxGui
        table.insert(ULT.standFrames, im)
    end
    standIntro = function(total)
        if ultimating or #introList(false) == 0 then return end
        local holder = Instance.new("Frame")
        holder.Size, holder.BackgroundTransparency, holder.BorderSizePixel = UDim2.fromScale(1, 1), 1, 0
        holder.ZIndex, holder.Visible = 65, false
        holder.Parent = fxGui
        local flash = Instance.new("Frame")
        flash.Size, flash.BorderSizePixel, flash.ZIndex = UDim2.fromScale(1, 1), 0, 70
        flash.BackgroundColor3, flash.BackgroundTransparency = Color3.new(1, 1, 1), 1
        flash.Parent = fxGui
        ULT.introRun = (ULT.introRun or 0) + 1
        local run, start = ULT.introRun, os.clock()
        for _, im in ipairs(ULT.standFrames) do
            im.Size, im.ImageTransparency = UDim2.fromOffset(1, 1), 0.99
        end
        for i, im in ipairs(ULT.standFrames) do
            if run ~= ULT.introRun then break end
            im.Size, im.ImageTransparency = UDim2.fromScale(1, 1), 0
            repeat RunService.RenderStepped:Wait() until os.clock() >= start + total * i / #ULT.standFrames
            im.Size, im.ImageTransparency = UDim2.fromOffset(1, 1), 0.99
        end
        -- clarao no instante em que o Stand surge
        flash.BackgroundTransparency = 0.1
        TweenService:Create(flash, TweenInfo.new(0.3), {BackgroundTransparency = 1}):Play()
        holder:Destroy()
        task.delay(0.35, function() flash:Destroy() end)
    end

    -- pre-carrega as texturas para nao falhar no primeiro uso
    task.spawn(function()
        local ims = {}
        for _, asset in ipairs(introList(false)) do
            local im = Instance.new("ImageLabel")
            im.Image = asset
            table.insert(ims, im)
        end
        local skyIm = Instance.new("ImageLabel")
        skyIm.Image = "rbxassetid://" .. ULT.skyId
        table.insert(ims, skyIm)
        if #ims > 0 then pcall(function() game:GetService("ContentProvider"):PreloadAsync(ims) end) end
        for _, im in ipairs(ims) do im:Destroy() end
    end)

    local PAL = {Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 170, 200), Color3.fromRGB(255, 105, 180), Color3.fromRGB(255, 60, 110), Color3.fromRGB(235, 20, 45)}
    local function pal() return PAL[math.random(#PAL)] end

    local ultBtn = btn:Clone()
    ultBtn.Size = UDim2.fromOffset(80, 80)
    ultBtn.Position = UDim2.new(0.5, -112, 0.75, 0) -- a esquerda do botao Stand/bracos
    ultBtn.Text = "Ultimato"
    ultBtn.Parent = gui

    -- icone do Ultimato: colorido normal, monocromatico enquanto a habilidade esta ativa
    local ultIcon = ultBtn:FindFirstChild("Icon")
    mirrorText(ultBtn)
    skin(ultBtn, 4)
    local ultUrl = "rbxassetid://" .. ICON_ULT
    local grayImage -- EditableImage em tons de cinza (se o executor permitir); senao cai no escurecimento
    setIcon(ultIcon, ICON_ULT, function(url)
        ultUrl = url
        pcall(function()
            local ei = game:GetService("AssetService"):CreateEditableImageAsync(Content.fromUri(url))
            local size = ei.Size
            local buf = ei:ReadPixelsBuffer(Vector2.zero, size)
            for i = 0, buffer.len(buf) - 4, 4 do
                local y = math.floor(buffer.readu8(buf, i) * 0.299 + buffer.readu8(buf, i + 1) * 0.587 + buffer.readu8(buf, i + 2) * 0.114 + 0.5)
                buffer.writeu8(buf, i, y); buffer.writeu8(buf, i + 1, y); buffer.writeu8(buf, i + 2, y)
                if i % 262144 == 0 then task.wait() end
            end
            ei:WritePixelsBuffer(Vector2.zero, size, buf)
            grayImage = ei
        end)
    end)
    local ultGray = false
    local function setUltGray(on)
        ultGray = on
        if on then
            if grayImage then
                ultIcon.ImageContent = Content.fromObject(grayImage)
            else
                ultIcon.ImageColor3 = Color3.fromRGB(110, 110, 110) -- fallback: sem EditableImage so escurece
            end
        else
            ultIcon.ImageColor3 = Color3.new(1, 1, 1)
            ultIcon.Image = ultUrl
        end
    end

    local function ultTween(o, t, g, style, dir)
        TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), g):Play()
    end

    -- faixas de glitch na tela
    local function makeBands(n)
        local bands = {}
        for i = 1, n do
            local f = Instance.new("Frame")
            f.BorderSizePixel, f.ZIndex, f.Visible = 0, 60, false
            f.BackgroundColor3 = Color3.new(1, 1, 1)
            f.Parent = fxGui
            bands[i] = {f = f, g = Instance.new("UIGradient", f)}
        end
        return bands
    end
    local function shuffleBands(bands, strength)
        for _, b in ipairs(bands) do
            local show = math.random() < strength
            b.f.Visible = show
            if show then
                local h = math.random(4, 70)
                b.f.Size = UDim2.new(math.random(30, 100) / 100, 0, 0, h)
                b.f.Position = UDim2.new(math.random(-20, 60) / 100, 0, math.random(), -h / 2)
                b.f.BackgroundTransparency = math.random(10, 55) / 100
                b.g.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, pal()), ColorSequenceKeypoint.new(0.5, pal()), ColorSequenceKeypoint.new(1, pal())})
                b.g.Rotation = ({0, 0, 180, 90})[math.random(4)]
            end
        end
    end
    local function glitch(bands, dur, strength)
        local t0 = os.clock()
        while os.clock() - t0 < dur do
            shuffleBands(bands, strength * (1 - (os.clock() - t0) / dur * 0.4))
            task.wait(0.04)
        end
        for _, b in ipairs(bands) do b.f.Visible = false end
    end

    -- pecas grandes (chao, paredes): blocos pequenos perto de voce, maiores longe
    local function slicePart(src, rootPos)
        local boxes, queue = {}, {{src.CFrame, src.Size}}
        local i = 1
        while queue[i] do
            local cf, sz = queue[i][1], queue[i][2]
            i += 1
            local axis, len = Vector3.xAxis, sz.X
            if sz.Y > len then axis, len = Vector3.yAxis, sz.Y end
            if sz.Z > len then axis, len = Vector3.zAxis, sz.Z end
            -- distancia ate a parte mais proxima deste bloco
            local l = cf:PointToObjectSpace(rootPos)
            local d = Vector3.new(math.max(math.abs(l.X) - sz.X / 2, 0), math.max(math.abs(l.Y) - sz.Y / 2, 0),
                math.max(math.abs(l.Z) - sz.Z / 2, 0)).Magnitude
            if len > math.max(ULT.cell, d * 0.3) and #boxes + (#queue - i + 1) < ULT.maxSlices then
                local a = len * (0.42 + math.random() * 0.16)
                local b = len - a
                table.insert(queue, {cf * CFrame.new(axis * (a - len) / 2), sz * (Vector3.one - axis) + axis * a})
                table.insert(queue, {cf * CFrame.new(axis * (len - b) / 2), sz * (Vector3.one - axis) + axis * b})
            else
                table.insert(boxes, {cf, sz})
            end
        end
        return boxes
    end

    local function makePiece(src, cf, size, folder)
        local p = Instance.new("Part")
        p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
        p.Size, p.CFrame = size, cf
        p.Color, p.Material, p.Transparency, p.Reflectance = src.Color, src.Material, src.Transparency, src.Reflectance
        p.CastShadow = false
        pcall(function() p.MaterialVariant = src.MaterialVariant end)
        for _, c in ipairs(src:GetChildren()) do
            if c:IsA("Decal") or c:IsA("Texture") then c:Clone().Parent = p end
        end
        p.Parent = folder
        return p
    end

    -- pecas do stand/bracos, NPCs e jogadores nunca podem ser escondidas nem quebradas pelo ultimato
    local function isProtected(inst)
        while inst and inst ~= workspace do
            if inst:GetAttribute("StandFX") then return true end
            if inst:IsA("Model") and (inst:FindFirstChildOfClass("Humanoid")
                or inst:FindFirstChildOfClass("AnimationController")
                or Players:GetPlayerFromCharacter(inst)) then return true end
            inst = inst.Parent
        end
        return false
    end

    -- CAMERA LENTA (so na sua tela): player lento + rastro de clones vermelhos no caminho real
    local SLOW = {speed = 8, pose = 10, spacing = 1.5, max = 80, color = Color3.fromRGB(255, 30, 40)}

    local function startSlowPlayers()
        local folder = Instance.new("Folder")
        folder.Name = "UltSlow"
        folder:SetAttribute("StandFX", true)
        folder.Parent = workspace
        local ghosts = Instance.new("Model") -- um unico Highlight para todos os fantasmas
        ghosts.Parent = folder
        local hl = Instance.new("Highlight")
        hl.FillColor, hl.OutlineColor = SLOW.color, SLOW.color
        hl.FillTransparency, hl.OutlineTransparency = 0.55, 0.2
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Parent = ghosts
        local entries = {}

        local function makeClone(src, parts, isGhost)
            for i, p in ipairs(parts) do p:SetAttribute("UltIdx", i) end
            local archivable = src.Archivable
            src.Archivable = true
            local model = src:Clone()
            src.Archivable = archivable
            for _, p in ipairs(parts) do p:SetAttribute("UltIdx", nil) end
            if not model then return end
            local map = {}
            for _, d in ipairs(model:GetDescendants()) do
                if d:IsA("LuaSourceContainer") or d:IsA("Sound") or d:IsA("JointInstance") or d:IsA("WeldConstraint")
                    or d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") or d:IsA("Highlight") or d:IsA("BillboardGui")
                    or (isGhost and (d:IsA("Decal") or d:IsA("Clothing") or d:IsA("ShirtGraphic") or d:IsA("SurfaceAppearance"))) then
                    d:Destroy()
                elseif d:IsA("BasePart") then
                    local i = d:GetAttribute("UltIdx")
                    if i then map[i] = d end
                    d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch, d.CastShadow = true, false, false, false, false
                    d.LocalTransparencyModifier = 0
                    if isGhost then
                        d.Material, d.Color = Enum.Material.ForceField, SLOW.color
                        if d:IsA("MeshPart") then d.TextureID = "" end
                        if d.Transparency < 1 then d.Transparency = 0.4 end
                    end
                elseif isGhost and d:IsA("SpecialMesh") then
                    d.TextureId = ""
                end
            end
            local h = model:FindFirstChildOfClass("Humanoid")
            if h then
                h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
                h.EvaluateStateMachine = false
            end
            model:SetAttribute("StandFX", true)
            model.Parent = isGhost and ghosts or folder
            return model, map
        end

        local function drop(plr)
            local e = entries[plr]
            if not e then return end
            entries[plr] = nil
            for _, d in ipairs(e.char:GetDescendants()) do
                if d:IsA("BasePart") or d:IsA("Decal") then d.LocalTransparencyModifier = 0 end
            end
            if e.hum and e.hum.Parent then e.hum.DisplayDistanceType = e.display end
            e.slow:Destroy()
            e.head:Destroy()
            for _, n in ipairs(e.drops) do n.model:Destroy() end
        end

        local function add(plr, c, root)
            local parts = {}
            for _, d in ipairs(c:GetDescendants()) do
                if d:IsA("BasePart") then parts[#parts + 1] = d end
            end
            local slow, slowMap = makeClone(c, parts, false)
            if not slow then return end
            local head, headMap = makeClone(c, parts, true) -- clone que acompanha o player real
            if not head then slow:Destroy() return end
            local hum = c:FindFirstChildOfClass("Humanoid")
            local rel = {}
            for i, p in ipairs(parts) do rel[i] = root.CFrame:ToObjectSpace(p.CFrame) end
            entries[plr] = {char = c, parts = parts, slow = slow, slowMap = slowMap, head = head, headMap = headMap, drops = {}, last = root.Position,
                cf = root.CFrame, rel = rel, hum = hum, display = hum and hum.DisplayDistanceType}
            if hum then hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end
        end

        local function update(dt)
            for plr, e in pairs(entries) do
                if plr.Character ~= e.char or not e.char.Parent then drop(plr) end
            end
            for _, plr in ipairs(Players:GetPlayers()) do
                local c = plr ~= player and plr.Character
                local root = c and c:FindFirstChild("HumanoidRootPart")
                if not root then continue end
                if not entries[plr] then add(plr, c, root) end
                local e = entries[plr]
                if not e then continue end

                -- clone guia (posicao real) e pose atual
                local nowRel = {}
                for n, p in ipairs(e.parts) do
                    if p.Parent then
                        nowRel[n] = root.CFrame:ToObjectSpace(p.CFrame)
                        if e.headMap[n] then e.headMap[n].CFrame = p.CFrame end
                    end
                end

                -- teleporte/respawn: descarta o caminho antigo
                if (root.Position - e.last).Magnitude > 40 then
                    for _, node in ipairs(e.drops) do node.model:Destroy() end
                    table.clear(e.drops)
                    e.cf, e.last = root.CFrame, root.Position
                end

                -- grava o caminho: cada ponto vira um clone de previa
                if (root.Position - e.last).Magnitude >= SLOW.spacing then
                    e.last = root.Position
                    local copy = e.head:Clone()
                    copy.Parent = ghosts
                    table.insert(e.drops, {model = copy, cf = root.CFrame, rel = nowRel})
                    if #e.drops > SLOW.max then table.remove(e.drops, 1).model:Destroy() end
                end

                -- o clone do player percorre o caminho; a previa alcancada some
                local pos, left = e.cf.Position, SLOW.speed * dt
                local goalCF, goalRel = root.CFrame, nowRel
                while true do
                    local node = e.drops[1]
                    goalCF, goalRel = node and node.cf or root.CFrame, node and node.rel or nowRel
                    local offset = goalCF.Position - pos
                    local dist = offset.Magnitude
                    if dist > left then
                        pos += offset.Unit * left
                        break
                    end
                    pos, left = goalCF.Position, left - dist
                    if not node then break end
                    table.remove(e.drops, 1).model:Destroy()
                end

                local k = 1 - math.exp(-SLOW.pose * dt)
                e.cf = CFrame.new(pos) * e.cf.Rotation:Lerp(goalCF.Rotation, k)
                for n, part in pairs(e.slowMap) do
                    if goalRel[n] then
                        e.rel[n] = e.rel[n]:Lerp(goalRel[n], k)
                        part.CFrame = e.cf * e.rel[n]
                    end
                end
                for _, d in ipairs(e.char:GetDescendants()) do
                    if d:IsA("BasePart") or d:IsA("Decal") then d.LocalTransparencyModifier = 1 end
                end
            end
        end

        local conn = RunService.RenderStepped:Connect(function(dt)
            local ok, err = pcall(update, dt)
            if not ok then warn(err) end
        end)

        return function()
            conn:Disconnect()
            local list = {}
            for plr in pairs(entries) do list[#list + 1] = plr end
            for _, plr in ipairs(list) do drop(plr) end
            folder:Destroy()
        end
    end

    -- SKYBOX do Ultimato: cubo gigante de 6 paineis em volta da camera (nao mexe no Sky do jogo)
    local skyUrl
    local function resolveSkyUrl()
        if skyUrl then return skyUrl end
        local url = "rbxassetid://" .. ULT.skyId
        -- se o skyId for um Decal, pega a textura de dentro dele
        local ok, objs = pcall(function() return game:GetObjects(url) end)
        if ok and objs and objs[1] then
            local o = objs[1]
            if o:IsA("Decal") then url = o.Texture
            elseif o:IsA("Sky") then url = o.SkyboxFt end
            o:Destroy()
            skyUrl = url
        end
        return url
    end
    task.spawn(resolveSkyUrl)

    local function startUltSky()
        local url = resolveSkyUrl()
        local R = 1020 -- distancia de cada painel (Part vai ate 2048)
        local folder = Instance.new("Folder")
        folder.Name = "UltSky"
        folder:SetAttribute("StandFX", true)
        folder.Parent = workspace.CurrentCamera
        local panels, images = {}, {}
        for _, dir in ipairs({Vector3.xAxis, -Vector3.xAxis, Vector3.yAxis, -Vector3.yAxis, Vector3.zAxis, -Vector3.zAxis}) do
            local part = Instance.new("Part")
            part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
            part.Transparency, part.Size = 1, Vector3.new(R * 2, R * 2, 1)
            local sg = Instance.new("SurfaceGui")
            sg.Face, sg.SizingMode = Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.FixedSize
            sg.CanvasSize, sg.LightInfluence, sg.MaxDistance = Vector2.new(1024, 1024), 0, 100000
            sg.Parent = part
            local im = Instance.new("ImageLabel")
            im.Size, im.BorderSizePixel = UDim2.fromScale(1, 1), 0
            im.BackgroundColor3 = Color3.fromRGB(60, 0, 40) -- nunca fica preto, mesmo sem textura
            im.Image = url
            im.Parent = sg
            local rel = CFrame.lookAt(dir * (R + 0.5), Vector3.zero)
            part.CFrame = rel + workspace.CurrentCamera.CFrame.Position
            part.Parent = folder
            panels[#panels + 1] = {part, rel}
            images[#images + 1] = im
        end

        local bind = "UltSkyFollow"
        RunService:BindToRenderStep(bind, Enum.RenderPriority.Camera.Value + 1, function()
            local pos = workspace.CurrentCamera.CFrame.Position
            for _, e in ipairs(panels) do e[1].CFrame = e[2] + pos end
        end)

        -- Atmosphere e nuvens cobririam o ceu: zera e devolve no final
        local saved = {}
        for _, o in ipairs(Lighting:GetChildren()) do
            if o:IsA("Atmosphere") then
                saved[o] = {Density = o.Density, Haze = o.Haze, Glare = o.Glare}
                o.Density, o.Haze, o.Glare = 0, 0, 0
            end
        end
        local clouds = workspace.Terrain:FindFirstChildOfClass("Clouds")
        local cloudsOn = clouds and clouds.Enabled
        if clouds then clouds.Enabled = false end

        -- se a textura nao carregar, usa a miniatura do proprio asset (funciona com Decal tambem)
        task.delay(2, function()
            if not folder.Parent or images[1].IsLoaded then return end
            warn("[UltSky] textura nao carregou, usando miniatura:", url)
            for _, im in ipairs(images) do
                im.Image = "rbxthumb://type=Asset&id=" .. ULT.skyId .. "&w=420&h=420"
            end
        end)

        return function()
            RunService:UnbindFromRenderStep(bind)
            folder:Destroy()
            for o, old in pairs(saved) do
                for k, v in pairs(old) do pcall(function() o[k] = v end) end
            end
            if clouds and clouds.Parent then clouds.Enabled = cloudsOn end
        end
    end

    -- ================= TREMOR DE CAMERA + BARRAS DE CINEMA =================
    -- ULT.fx() devolve: shatter (ativacao), begin (tempo apagado), collapse (tempo voltando), destroy
    ULT.fx = function()
        local rnd = Random.new()
        local alive, mode, shakePower, applied, beatConn = true, "idle", 0, nil, nil
        local layer = Instance.new("Frame")
        layer.Size, layer.BackgroundTransparency, layer.ZIndex = UDim2.fromScale(1, 1), 1, 50
        layer.Parent = fxGui

        local function bar(anchorY)
            local f = Instance.new("Frame")
            f.BorderSizePixel, f.BackgroundColor3, f.ZIndex = 0, Color3.new(), 58
            f.AnchorPoint, f.Position = Vector2.new(0, anchorY), UDim2.fromScale(0, anchorY)
            f.Size = UDim2.fromScale(1, 0)
            f.Parent = layer
            return f
        end
        local top, bottom = bar(0), bar(1)
        local function bars(h, t)
            local info = TweenInfo.new(t, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
            TweenService:Create(top, info, {Size = UDim2.fromScale(1, h)}):Play()
            TweenService:Create(bottom, info, {Size = UDim2.fromScale(1, h)}):Play()
        end

        -- tremor desfeito a cada frame, para nao acumular na camera
        local shakeName = "UltTimeShake" .. tostring(math.random(1, 1e6))
        local function undo()
            if applied then
                local cam = workspace.CurrentCamera
                cam.CFrame = cam.CFrame * applied:Inverse()
                applied = nil
            end
        end
        RunService:BindToRenderStep(shakeName .. "U", Enum.RenderPriority.Camera.Value - 2, undo)
        RunService:BindToRenderStep(shakeName, Enum.RenderPriority.Camera.Value + 2, function(dt)
            if shakePower < 0.01 then return end
            local s = shakePower
            applied = CFrame.new(rnd:NextNumber(-s, s) * 0.25, rnd:NextNumber(-s, s) * 0.25, 0)
                * CFrame.Angles(0, 0, math.rad(rnd:NextNumber(-s, s) * 1.6))
            workspace.CurrentCamera.CFrame = workspace.CurrentCamera.CFrame * applied
            shakePower *= math.exp(-6 * dt)
        end)

        local api = {}

        function api.shatter()
            shakePower = 2.6
            bars(0.09, 0.3)
        end

        -- pulso leve no ritmo de um batimento
        function api.begin()
            mode = "erased"
            local last = 0
            beatConn = RunService.Heartbeat:Connect(function()
                if os.clock() - last > 1.15 then
                    last = os.clock()
                    shakePower = math.max(shakePower, 0.25)
                end
            end)
        end

        function api.collapse()
            mode = "collapse"
            if beatConn then beatConn:Disconnect(); beatConn = nil end
            bars(0.14, 0.8)
            task.spawn(function()
                for i = 1, 6 do
                    if not alive then return end
                    shakePower = math.max(shakePower, 0.3 + i * 0.2)
                    task.wait(math.max((ULT.rebuild - 0.3) / 6, 0.1))
                end
            end)
        end

        function api.destroy()
            if not alive then return end
            alive = false
            if beatConn then beatConn:Disconnect(); beatConn = nil end
            if mode ~= "idle" then shakePower = 2 end
            bars(0, 0.45)
            task.delay(1.2, function()
                RunService:UnbindFromRenderStep(shakeName)
                RunService:UnbindFromRenderStep(shakeName .. "U")
                undo()
                layer:Destroy()
            end)
        end

        return api
    end

    local function ultimato()
        if ultimating then return end
        local char = player.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not root or not hum or hum.Health <= 0 then return end
        ultimating = true
        setUltGray(true)
        ultCanStop, ultStopReq = false, false -- LOCK: so libera depois da animacao de ativacao
        local cam = workspace.CurrentCamera
        local baseFov, baseSpeed = cam.FieldOfView, hum.WalkSpeed

        local cc = Instance.new("ColorCorrectionEffect"); cc.Parent = Lighting
        local bloom = Instance.new("BloomEffect")
        bloom.Intensity, bloom.Size, bloom.Threshold = 0, 24, 0.7
        bloom.Parent = Lighting
        local flash = Instance.new("Frame")
        flash.Size, flash.BorderSizePixel, flash.ZIndex = UDim2.fromScale(1, 1), 0, 70
        flash.BackgroundColor3, flash.BackgroundTransparency = Color3.new(1, 1, 1), 1
        flash.Parent = fxGui
        local bands = makeBands(22)
        local introImg = Instance.new("Frame")
        introImg.Size, introImg.BackgroundTransparency, introImg.BorderSizePixel = UDim2.fromScale(1, 1), 1, 0
        introImg.ZIndex, introImg.Visible = 65, false
        introImg.Parent = fxGui
        local hasIntro = #introList(false) > 0

        local hidden, decals, shards = {}, {}, {}
        local moved = {}
        local stopSky, stopSlow
        local timeFx
        local fxOff = {}
        local L = {ExposureCompensation = Lighting.ExposureCompensation, Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient, Brightness = Lighting.Brightness,
            ClockTime = Lighting.ClockTime, FogColor = Lighting.FogColor, FogEnd = Lighting.FogEnd, FogStart = Lighting.FogStart,
            EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale, EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale}

        local shardFolder = Instance.new("Folder")
        shardFolder.Name, shardFolder.Parent = "UltShards", workspace
        local platform, lastSafe, groundY, updateFloor
        local solid = {}
        local function groundHit()
            local ignore = {char, cam, shardFolder}
            if platform then table.insert(ignore, platform) end
            if stand then table.insert(ignore, stand) end
            local rp = RaycastParams.new()
            rp.FilterType = Enum.RaycastFilterType.Exclude
            for _ = 1, 4 do
                rp.FilterDescendantsInstances = ignore
                local h = workspace:Raycast((ghostRoot or root).Position, Vector3.new(0, -20, 0), rp)
                if not h or solid[h.Instance] ~= false then return h end
                table.insert(ignore, h.Instance)
            end
        end

        -- ---------- PROJECAO (clone client-only) ----------
        -- o corpo real fica ANCORADO onde voce clicou (e o que o servidor/amigo ve) e voce anda num clone
        -- que so existe no seu cliente. camera, Stand e Barrage seguem o clone via ghostRoot.
        local ghostHum, frozen, ghostModel, ghostConn
        local ghostAnimStop
        local realAnimate, realIdle

        -- corpo real ancorado: o Animate dele entrava em "queda" (Freefall). Pausa o Animate e deixa em idle.
        local function holdRealIdle()
            pcall(function()
                local an = char:FindFirstChild("Animate")
                local animator = hum:FindFirstChildOfClass("Animator")
                local idleId
                if an then
                    local f = an:FindFirstChild("idle")
                    local a1 = f and f:FindFirstChildWhichIsA("Animation")
                    idleId = a1 and a1.AnimationId
                end
                if an and an:IsA("LuaSourceContainer") then
                    realAnimate = an
                    an.Disabled = true
                end
                if animator then
                    for _, t in ipairs(animator:GetPlayingAnimationTracks()) do t:Stop(0.1) end
                    local anim = Instance.new("Animation")
                    anim.AnimationId = idleId or "http://www.roblox.com/asset/?id=180435571"
                    realIdle = animator:LoadAnimation(anim)
                    realIdle.Looped = true
                    realIdle:Play(0.1)
                end
            end)
        end

        local function releaseRealIdle()
            pcall(function()
                if realIdle then realIdle:Stop(0.1); realIdle:Destroy() end
                realIdle = nil
                if realAnimate and realAnimate.Parent then realAnimate.Disabled = false end -- reinicia o Animate
                realAnimate = nil
            end)
        end

        -- Animate do clone: le as animacoes do Animate do SEU boneco real (idle/walk/jump/fall/climb/sit)
        -- e toca no Animator do clone (LocalScript copiado nao roda fora do personagem, por isso o driver).
        local function startGhostAnimator(gModel, gHum, gRoot)
            local animator = gHum:FindFirstChildOfClass("Animator") or Instance.new("Animator", gHum)
            for _, t in ipairs(animator:GetPlayingAnimationTracks()) do t:Stop(0) end
            local src = char:FindFirstChild("Animate")
            local DEF = {
                idle = {{"http://www.roblox.com/asset/?id=180435571", 9}, {"http://www.roblox.com/asset/?id=180435792", 1}},
                walk = {{"http://www.roblox.com/asset/?id=180426354", 10}},
                run = {{"http://www.roblox.com/asset/?id=180426354", 10}},
                jump = {{"http://www.roblox.com/asset/?id=125750702", 10}},
                fall = {{"http://www.roblox.com/asset/?id=180436148", 10}},
                climb = {{"http://www.roblox.com/asset/?id=180436334", 10}},
                sit = {{"http://www.roblox.com/asset/?id=178130996", 10}},
            }
            local lists = {}
            for name, def in pairs(DEF) do
                local list = {}
                local f = src and src:FindFirstChild(name)
                if f then
                    for _, a in ipairs(f:GetChildren()) do
                        if a:IsA("Animation") and a.AnimationId ~= "" then
                            local w = a:FindFirstChild("Weight")
                            table.insert(list, {a.AnimationId, w and w:IsA("NumberValue") and w.Value or 1})
                        end
                    end
                end
                lists[name] = #list > 0 and list or def
            end
            local function pickId(name)
                local list = lists[name]
                local total = 0
                for _, e in ipairs(list) do total += e[2] end
                local r = math.random() * total
                for _, e in ipairs(list) do
                    r -= e[2]
                    if r <= 0 then return e[1] end
                end
                return list[1][1]
            end

            local cur, curName, jumpT = nil, nil, 0
            local loopedSet = {idle = true, walk = true, run = true, fall = true, climb = true, sit = true}
            local function play(name, fade)
                if curName == name and cur and cur.IsPlaying then return end
                if cur then cur:Stop(fade or 0.1); cur = nil end
                local anim = Instance.new("Animation")
                anim.AnimationId = pickId(name)
                local ok, tr = pcall(function() return animator:LoadAnimation(anim) end)
                if not ok or not tr then curName = nil; return end
                tr.Looped = loopedSet[name] or false
                tr:Play(fade or 0.1)
                cur, curName = tr, name
            end

            local conn = RunService.Heartbeat:Connect(function()
                if not gHum.Parent or not gRoot.Parent then return end
                local st = gHum:GetState()
                local v = gRoot.AssemblyLinearVelocity
                local sp = Vector3.new(v.X, 0, v.Z).Magnitude
                if st == Enum.HumanoidStateType.Jumping then
                    jumpT = os.clock()
                    play("jump", 0.1)
                elseif st == Enum.HumanoidStateType.Freefall then
                    if curName == "jump" and os.clock() - jumpT < 0.31 then return end
                    play("fall", 0.2)
                elseif st == Enum.HumanoidStateType.Climbing then
                    play("climb", 0.1)
                    if cur then cur:AdjustSpeed(v.Y / 5) end
                elseif st == Enum.HumanoidStateType.Seated then
                    play("sit", 0.5)
                elseif sp > 0.75 then
                    play("walk", 0.1)
                    if cur then cur:AdjustSpeed(sp / 14.5) end
                else
                    play("idle", 0.1)
                    if cur then cur:AdjustSpeed(1) end
                end
            end)
            return function()
                conn:Disconnect()
                if cur then cur:Stop(0) end
            end
        end

        -- PREVIA do corpo real (so na sua tela): corpo fantasma rosa. Mostra onde seu corpo real ficou parado.
        local preview
        local function stopRealPreview()
            if not preview then return end
            local pv = preview
            preview = nil
            for _, d in ipairs(pv.tinted) do
                if d.Parent then d.LocalTransparencyModifier = 0 end
            end
            pcall(function() pv.folder:Destroy() end)
        end

        local function startRealPreview()
            if preview then return end
            local folder = Instance.new("Folder")
            folder.Name = "UltPreview"
            folder:SetAttribute("StandFX", true) -- protegido: o ultimato nunca quebra/esconde isso
            folder.Parent = shardFolder

            -- corpo real vira uma previa rosa translucida (sem outline, sem ver atraves das coisas)
            local tinted = {}
            for _, d in ipairs(char:GetDescendants()) do
                if (d:IsA("BasePart") and d.Name ~= "HumanoidRootPart") or d:IsA("Decal") then
                    d.LocalTransparencyModifier = 0.45
                    tinted[#tinted + 1] = d
                end
            end
            local hl = Instance.new("Highlight")
            hl.Adornee = char
            hl.FillColor = Color3.fromRGB(255, 105, 180)
            hl.FillTransparency, hl.OutlineTransparency = 0.55, 1
            hl.DepthMode = Enum.HighlightDepthMode.Occluded
            hl.Parent = folder

            preview = {folder = folder, tinted = tinted}
        end

        local function freezeBody()
            if frozen then return end
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            root.Anchored = true
            frozen = true
            holdRealIdle()
        end

        local function startGhost()
            freezeBody()
            char.Archivable = true
            ghostModel = char:Clone()
            if not ghostModel then return end
            ghostModel.Name = "UltGhost"
            for _, d in ipairs(ghostModel:GetDescendants()) do
                if d:IsA("LuaSourceContainer") then d:Destroy() end
            end
            local gRoot = ghostModel:FindFirstChild("HumanoidRootPart")
            ghostHum = ghostModel:FindFirstChildOfClass("Humanoid")
            if not gRoot or not ghostHum then
                ghostModel:Destroy(); ghostModel, ghostHum = nil, nil
                return
            end
            gRoot.Anchored = false
            ghostHum.WalkSpeed = baseSpeed * ULT.speedMul
            ghostHum.BreakJointsOnDeath = false
            ghostHum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
            ghostModel.Parent = shardFolder -- ja fica fora do groundHit e do esconde-mundo
            ghostRoot = gRoot
            cam.CameraSubject = ghostHum
            ghostAnimStop = startGhostAnimator(ghostModel, ghostHum, gRoot)
            startRealPreview()
            ghostConn = RunService.Heartbeat:Connect(function()
                if not ghostHum or not ghostHum.Parent then return end
                ghostHum:Move(hum.MoveDirection, false)
                ghostHum.Jump = hum.Jump
            end)
        end

        local function stopGhost()
            if ghostConn then ghostConn:Disconnect(); ghostConn = nil end
            if ghostAnimStop then pcall(ghostAnimStop); ghostAnimStop = nil end
            local gRoot = ghostRoot
            ghostRoot, ghostHum = nil, nil
            if gRoot and gRoot.Parent and root.Parent then
                root.CFrame = gRoot.CFrame -- leva o corpo real pra onde voce parou
            end
            if ghostModel then ghostModel:Destroy(); ghostModel = nil end
            if hum.Parent then cam.CameraSubject = hum end
            if frozen then
                frozen = false
                root.Anchored = false
                root.AssemblyLinearVelocity = Vector3.zero
            end
            stopRealPreview()
            releaseRealIdle()
        end

        local ok, err = pcall(function()
            freezeBody() -- corpo real ancorado ja no clique: ninguem te ve andando
            timeFx = ULT.fx()
            -- 1) glitch
            ultSound.TimePosition = 0
            ultSound:Play()
            ultSound2.TimePosition = 0
            ultSound2:Play()
            ultTween(cc, 0.5, {Saturation = 0.6, Contrast = 0.5, TintColor = Color3.fromRGB(255, 170, 200)})
            ultTween(cam, 0.5, {FieldOfView = baseFov - 10})
            if hasIntro then playSeq(introImg, false, ULT.intro) else glitch(bands, ULT.intro, 0.75) end

            -- 2) o mundo se despedaca
            flash.BackgroundTransparency = 0.1
            ultTween(flash, 0.35, {BackgroundTransparency = 1})
            timeFx.shatter()
            -- mede o chao antes de mexer no mapa
            local g0 = groundHit()

            -- move as PROPRIAS pecas do jogo (inclusive dentro de modelos), sem criar nenhuma
            local near = {}
            for _, d in ipairs(workspace:GetDescendants()) do
                if d:IsA("BasePart") and not d:IsA("Terrain") and d.Anchored and d.Transparency < 1
                    and not d:IsDescendantOf(char) and not d:IsDescendantOf(cam) and not isProtected(d) then
                    local dist = (d.Position - root.Position).Magnitude
                    if dist - d.Size.Magnitude / 2 <= ULT.radius then
                        table.insert(near, {d, math.max(dist - d.Size.Magnitude / 2, 0)})
                    end
                end
            end
            table.sort(near, function(a, b) return a[2] < b[2] end)

            -- EXPLOSAO COERENTE: todas as pecas se afastam do centro pela MESMA funcao crescente da distancia
            -- (r -> r*K + C), entao a ordem e os vaos entre vizinhas so aumentam e uma peca nunca entra na outra.
            -- (antes: direcao/distancia aleatoria por peca = pecas atravessando umas as outras)
            local BLAST = {k = 1.8, c = 10, driftK = 1.12, tilt = 0.5}
            local center = root.Position
            local function scatter(p, home, collide, query, touch)
                local e = {p = p, home = home, collide = collide, query = query, touch = touch}
                local off = home.Position - center
                local r = off.Magnitude
                local dir = r > 0.1 and off.Unit or Vector3.yAxis
                e.dir = dir
                local newR = r * BLAST.k + BLAST.c
                -- peca grande gira pouco (senao o "corpo" dela varre as vizinhas); peca pequena gira mais
                local tilt = BLAST.tilt / (1 + p.Size.Magnitude / 12)
                local rot = CFrame.Angles((math.random() - 0.5) * tilt * 2, (math.random() - 0.5) * tilt * 2, (math.random() - 0.5) * tilt * 2)
                e.goal = CFrame.new(center + dir * newR) * home.Rotation * rot
                -- flutuacao propria: ruido suave com semente/velocidade/amplitude por peca (amplitude cresce com o
                -- tamanho mas fica dentro do vao que a explosao abriu, entao nao atravessa a vizinha)
                e.seed = Vector3.new(math.random() * 500, math.random() * 500, math.random() * 500)
                e.speed = 0.25 + math.random() * 0.45
                e.amp = math.clamp(p.Size.Magnitude * 0.12, 0.4, 5)
                e.spin = 0.12 / (1 + p.Size.Magnitude / 15)
                table.insert(shards, e)
            end

            for n = 1, math.min(#near, ULT.maxParts) do
                if #shards >= ULT.maxShards then break end
                local p = near[n][1]
                local block = p:IsA("Part") and p.Shape == Enum.PartType.Block
                    and not p:FindFirstChildWhichIsA("DataModelMesh") and not p:FindFirstChildWhichIsA("SurfaceAppearance")
                -- CHAO = peca larga, achatada e na altura do piso: so some (o laco "esconde o mundo" abaixo
                -- cuida disso e restaura no fim). O resto continua se despedacando como antes.
                local gy = g0 and g0.Position.Y or root.Position.Y - 3
                local wide = math.max(p.Size.X, p.Size.Z)
                local isFloor = (g0 and p == g0.Instance)
                    or (wide >= 12 and p.Size.Y <= math.max(4, wide * 0.25) and math.abs(p.Position.Y + p.Size.Y / 2 - gy) < 6)
                    -- qualquer peca "de pisar" (topo plano perto do nivel do chao) fica no lugar: e ela que te segura
                    or (p.CFrame.UpVector.Y > 0.85 and p.Size.Y <= 8 and math.max(p.Size.X, p.Size.Z) >= 4
                        and math.abs(p.Position.Y + p.Size.Y / 2 - gy) < 8)
                if isFloor then
                    -- nada aqui
                else
                    local home, collide, query, touch = p.CFrame, p.CanCollide, p.CanQuery, p.CanTouch
                    -- sem colisao/toque enquanto voa: nao te arremessa nem ativa armadilhas
                    p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
                    moved[p] = true
                    scatter(p, home, collide, query, touch)
                end
                if n % 300 == 0 then task.wait() end
            end
            -- todas as posicoes originais ja foram salvas: agora pode mover
            for n, e in ipairs(shards) do
                e.tw = TweenService:Create(e.p, TweenInfo.new(1.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {CFrame = e.goal})
                e.tw:Play()
                if n % 400 == 0 then task.wait() end
            end

            -- chao invisivel que acompanha voce (nenhum buraco te impede)
            groundY = g0 and g0.Position.Y or root.Position.Y - 3
            lastSafe = g0 and g0.Position or root.Position
            -- sem criar peca: o chao e as PROPRIAS pecas do mapa embaixo de voce (escondidas, so a colisao liga)
            local floorOn = {}
            local floorParams = OverlapParams.new()
            floorParams.FilterType = Enum.RaycastFilterType.Exclude
            floorParams.FilterDescendantsInstances = {char, cam, shardFolder}
            function updateFloor(at)
                local want, any = {}, false
                for _, q in ipairs(workspace:GetPartBoundsInBox(CFrame.new(at.X, groundY - 2, at.Z), Vector3.new(14, 8, 14), floorParams)) do
                    if solid[q] == true and q.Parent then want[q] = true any = true end
                end
                for q in pairs(floorOn) do
                    if not want[q] then
                        floorOn[q] = nil
                        if q.Parent then q.CanCollide = false end
                    end
                end
                for q in pairs(want) do
                    if not floorOn[q] then floorOn[q] = true q.CanCollide = true end
                end
                -- so Terrain / sem peca embaixo: unico caso em que sobra um apoio auxiliar
                -- FILL: se o mapa for Terrain e quiser zero peca criada, troque por Terrain.CollisionGroup ou ignore (vai cair no lastSafe)
                if any then
                    if platform then platform.CanCollide = false end
                else
                    if not platform then
                        platform = Instance.new("Part")
                        platform.Name, platform.Anchored, platform.Transparency = "UltFloor", true, 1
                        platform.CanQuery, platform.CanTouch = false, false
                        platform.Size = Vector3.new(12, 1, 12)
                        platform.Parent = workspace
                    end
                    platform.CanCollide = true
                    platform.CFrame = CFrame.new(at.X, groundY - 0.5, at.Z)
                end
            end

            -- esconde o mundo inteiro e deixa voce atravessar tudo (so no seu cliente)
            local count = 0
            for _, d in ipairs(workspace:GetDescendants()) do
                if d:IsA("BasePart") and not d:IsA("Terrain") and d ~= platform and not d:IsDescendantOf(char)
                    and not d:IsDescendantOf(cam) and not d:IsDescendantOf(shardFolder) and not (stand and d:IsDescendantOf(stand))
                    and not moved[d] and not isProtected(d) then
                    d.LocalTransparencyModifier = 1
                    solid[d] = d.CanCollide
                    d.CanCollide = false
                    table.insert(hidden, d)
                    for _, c in ipairs(d:GetChildren()) do
                        if c:IsA("Decal") or c:IsA("Texture") then table.insert(decals, {c, c.Transparency}); c.Transparency = 1 end
                    end
                end
                count += 1
                if count % 600 == 0 then task.wait() end
            end

            -- espaco preto
            for _, o in ipairs(Lighting:GetChildren()) do
                if o:IsA("PostEffect") and o ~= cc and o ~= bloom and o.Enabled then
                    table.insert(fxOff, o); o.Enabled = false
                end
            end
            stopSky = startUltSky()
            -- ambiente alto deixa os pedacos bem visiveis e com as cores originais
            Lighting.Ambient, Lighting.OutdoorAmbient = Color3.fromRGB(190, 190, 195), Color3.fromRGB(200, 200, 205)
            Lighting.Brightness, Lighting.ClockTime, Lighting.ExposureCompensation = 2, 0, 0
            Lighting.FogColor, Lighting.FogStart, Lighting.FogEnd = Color3.new(0, 0, 0), 100000, 1000000
            Lighting.EnvironmentDiffuseScale, Lighting.EnvironmentSpecularScale = 0, 0
            ultTween(cc, 0.6, {Saturation = 0.1, Contrast = 0.05, Brightness = 0, TintColor = Color3.fromRGB(255, 248, 252)})
            ultTween(bloom, 0.6, {Intensity = 1.1})
            ultTween(cam, 0.6, {FieldOfView = baseFov}, Enum.EasingStyle.Back)

            updateFloor(root.Position)
            -- 3) tempo apagado: voce anda normalmente, os outros em camera lenta
            stopSlow = startSlowPlayers()
            startGhost()
            timeFx.begin()
            -- fim da animacao de ativacao: libera o botao pra desativar manualmente
            ultCanStop = true
            ultBtn.Text = "Parar"
            local function tick()
                local gh = groundHit()
                if gh then groundY, lastSafe = gh.Position.Y, gh.Position end
                local at = (ghostRoot or root).Position
                updateFloor(at)
                RunService.RenderStepped:Wait()
            end

            local t0, drift, lastF = os.clock(), false, 0
            local function randDir()
                local v = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5)
                return v.Magnitude > 0.01 and v.Unit or Vector3.yAxis
            end
            -- destino de velocidade suave e aleatorio por peca; peca grande anda mais devagar
            local function randVel(sh)
                return randDir() * ((1.5 + math.random() * 3.5) / (1 + sh.p.Size.Magnitude / 40))
            end
            local freeTime = math.max(ULT.duration - ULT.rebuild, 1.5)
            while os.clock() - t0 < freeTime and hum.Health > 0 and char.Parent and not ultStopReq do
                local now = os.clock()
                local ft = now - t0 - 1.4
                if ft > 0 then
                    if not drift then
                        drift = true
                        lastF = now
                        for _, sh in ipairs(shards) do
                            if sh.tw then sh.tw:Cancel() end
                            sh.pos, sh.rot = sh.p.Position, sh.p.CFrame.Rotation
                            sh.vel, sh.tv, sh.nt = Vector3.zero, randVel(sh), now + 1 + math.random() * 3
                            sh.axis = randDir()
                            sh.w = (0.05 + math.random() * 0.25) / (1 + sh.p.Size.Magnitude / 20)
                        end
                    end
                    local dt = math.min(now - lastF, 0.1)
                    lastF = now
                    local steer = 1 - math.exp(-dt * 0.7)
                    for _, sh in ipairs(shards) do
                        local p = sh.p
                        if p.Parent then
                            if now >= sh.nt then sh.tv, sh.nt = randVel(sh), now + 2 + math.random() * 4 end
                            sh.vel = sh.vel:Lerp(sh.tv, steer)
                            sh.pos += sh.vel * dt
                            sh.rot = CFrame.fromAxisAngle(sh.axis, sh.w * dt) * sh.rot
                            p.CFrame = CFrame.new(sh.pos) * sh.rot -- sem limite de chao: atravessa o nivel do piso invisivel
                        end
                    end
                end
                tick()
            end

            -- 4) perto do fim (ou ao desativar manualmente), tudo se remonta no lugar original
            ultCanStop = false -- a remontagem nao pode ser interrompida
            ultBtn.Text = "..."
            timeFx.collapse()
            for _, sh in ipairs(shards) do
                if sh.tw then sh.tw:Cancel() end
                local info = TweenInfo.new(math.random(10, 14) / 10, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, 0, false, math.random() * 0.7)
                sh.tw = TweenService:Create(sh.p, info, {CFrame = sh.home})
                sh.tw:Play()
            end
            local t1, glitched = os.clock(), false
            while os.clock() - t1 < ULT.rebuild - 0.2 and hum.Health > 0 and char.Parent do
                if not glitched and os.clock() - t1 > ULT.rebuild * 0.55 then
                    glitched = true
                    ultSound.TimePosition = 0
                    ultSound:Play()
                    if hasIntro then task.spawn(playSeq, introImg, true) else task.spawn(glitch, bands, 0.6, 0.7) end
                end
                tick()
            end
        end)
        if not ok then warn(err) end

        -- restaura tudo
        ultCanStop = false
        if timeFx then timeFx.destroy() end
        if stopSlow then stopSlow() end
        -- devolve cada peca do jogo exatamente ao lugar original
        for _, sh in ipairs(shards) do
            if sh.tw then sh.tw:Cancel() end
            if sh.drift then sh.drift:Cancel() end
        end
        for _ = 1, 2 do -- duas passadas: soldas podem arrastar vizinhas na primeira
            for _, sh in ipairs(shards) do sh.p.CFrame = sh.home end
        end
        for _, sh in ipairs(shards) do
            sh.p.CanCollide, sh.p.CanQuery, sh.p.CanTouch = sh.collide, sh.query, sh.touch
        end
        for _, d in ipairs(hidden) do
            if d.Parent then
                d.LocalTransparencyModifier = 0
                if solid[d] ~= nil then d.CanCollide = solid[d] end
            end
        end
        for _, e in ipairs(decals) do if e[1].Parent then e[1].Transparency = e[2] end end
        stopGhost()
        -- se terminou em cima de um buraco, volta para o ultimo chao real
        if groundY and root.Parent and not groundHit() and lastSafe then
            root.CFrame = CFrame.new(lastSafe + Vector3.new(0, 4, 0))
            root.AssemblyLinearVelocity = Vector3.zero
        end
        if platform then platform:Destroy() end
        shardFolder:Destroy()
        if stopSky then stopSky() end
        for k, v in pairs(L) do Lighting[k] = v end
        for _, o in ipairs(fxOff) do if o.Parent then o.Enabled = true end end
        if hum.Parent then hum.WalkSpeed = baseSpeed end
        flash.BackgroundTransparency = 0.2
        ultTween(flash, 0.4, {BackgroundTransparency = 1})
        ultTween(cc, 0.4, {Saturation = 0, Contrast = 0, Brightness = 0, TintColor = Color3.new(1, 1, 1)})
        ultTween(bloom, 0.4, {Intensity = 0})
        ultTween(cam, 0.35, {FieldOfView = baseFov}, Enum.EasingStyle.Back)
        task.wait(0.5)
        cc:Destroy(); bloom:Destroy(); flash:Destroy()
        for _, b in ipairs(bands) do b.f:Destroy() end
        introImg:Destroy()

        setUltGray(false)
        veil(ultBtn, ULT.cooldown)
        for i = ULT.cooldown, 1, -1 do
            ultBtn.Text = tostring(i)
            task.wait(1)
        end
        ultBtn.Text = "Ultimato"
        ultimating = false
    end
    ultBtn.Activated:Connect(function()
        if ultimating then
            -- desativar manualmente (so depois do lock da animacao de ativacao)
            if ultCanStop and not ultStopReq then
                ultStopReq = true
                ultCanStop = false
                ultBtn.Text = "..."
            end
            return
        end
        ultimato()
    end)

    b.Activated:Connect(function()
        if running or boosting then return end
        running = true
        b.Text = "..."
        local rigs = {}
        local myStand = stand
        local ok, err = pcall(function()
            local root = ghostRoot or character:FindFirstChild("HumanoidRootPart")
            if root and getTemplate() then run(root, rigs) end
        end)
        if not ok then warn(err) end
        if rigs.noclip then rigs.noclip:Disconnect() end
        if rigs.stun then rigs.stun.release() end
        for _, rig in ipairs(rigs) do rig.model:Destroy() end
        if follow then follow.hidden = false end
        if rigs.stopShake then rigs.stopShake() end
        standBarrage:Stop()
        if myStand then myStand:SetAttribute("Windup", nil) end
        hideStand(myStand, false)
        b.Text = "Barrage"
        veil(b, CFG.cooldown)
        task.wait(CFG.cooldown)
        running = false
    end)
end

-- ================= EDITOR DE ANIMACAO DO STAND =================
;(function()
    local UIS = game:GetService("UserInputService")
    local Http = game:GetService("HttpService")
    local FILE = "StandR6_anim.json"
    local PARTS_UI = {
        {"Neck", "Cabeça"}, {"Root", "Torso"}, {"LA", "Braço E"},
        {"RA", "Braço D"}, {"LL", "Perna E"}, {"RL", "Perna D"},
    }

    -- quadro: {t = segundos ate o proximo, j = {junta = {rx, ry, rz (graus), px, py, pz}}}
    local function frame(t, pose)
        local f = {t = t, j = {}}
        for _, p in ipairs(PARTS_UI) do
            local v = pose[p[1]] or {}
            f.j[p[1]] = {v[1] or 0, v[2] or 0, v[3] or 0, v[4] or 0, v[5] or 0, v[6] or 0}
        end
        return f
    end

    local anims = {
        idle = { -- pose feita no editor
            frame(1.5, {
                Root = {-2, 3, -10}, Neck = {7, 3, 14},
                RA = {-8, -29, 51, -0.1, -0.35, 0}, LA = {-4, 36, -60, 0, -0.15, 0},
                RL = {2, -16, -23, 0.2, -0.15, -0.2}, LL = {0, 26, 7, 0, 0.4, -0.1},
            }),
        },
    }

    local function valid(data)
        if type(data) ~= "table" then return false end
        for _, name in ipairs({"idle"}) do
            local list = data[name]
            if type(list) ~= "table" or #list == 0 then return false end
            for _, f in ipairs(list) do
                if type(f) ~= "table" or type(f.t) ~= "number" or type(f.j) ~= "table" then return false end
                for _, p in ipairs(PARTS_UI) do
                    local v = f.j[p[1]]
                    if type(v) ~= "table" then return false end
                    for i = 1, 6 do
                        if type(v[i]) ~= "number" then return false end
                    end
                end
            end
        end
        return true
    end

    local function decode(text)
        local ok, data = pcall(Http.JSONDecode, Http, text)
        if ok and valid(data) then
            anims = {idle = data.idle}
            return true
        end
        return false
    end
    local mode, index, part, kind = "idle", 1, "Neck", 1 -- kind 1 = rotacao, 4 = posicao
    local open, playing = false, false
    local SHOW_EDITOR = false -- mude para true para animar de novo
    local clock = 0
    pcall(function()
        if readfile and isfile and isfile(FILE) then decode(readfile(FILE)) end
    end)


    -- movimento vivo somado por cima do idle: {rx, ry, rz (graus), px, py, pz}
    local function sway()
        local t = os.clock()
        local breath, shift = math.sin(t * 1.8), math.sin(t * 0.9)
        return {
            Root = {1.5 * breath, 2.2 * shift, 2 * math.sin(t * 0.45), 0.06 * shift, 0, 0.04 * math.sin(t * 0.7)},
            Neck = {2 * math.sin(t * 1.8 - 0.8), -1.5 * shift, 8 * math.noise(t * 0.25, 1.7), 0, 0, 0},
            RA = {-3.5 * math.sin(t * 1.8 - 0.4), 0, 3 * math.sin(t * 0.9 - 0.9), 0, 0.03 * breath, 0},
            LA = {-3.5 * math.sin(t * 1.8 - 0.6), 0, -3 * math.sin(t * 0.9 - 1.2), 0, 0.03 * breath, 0},
            RL = {0, -2.2 * shift, 1.5 * math.sin(t * 0.9 - 0.5), 0, 0, 0},
            LL = {0, -2.2 * shift, -1.5 * math.sin(t * 0.9 - 0.8), 0, 0, 0},
        }
    end

    -- molas levemente soltas: o corpo atrasa, passa do ponto e volta (inercia)
    local spring = {f = {0, 0}, s = {0, 0}, u = {0, 0}, turn = {0, 0}}
    local lastLook
    local function push(sp, target, dt)
        sp[2] += ((target - sp[1]) * 55 - sp[2] * 8) * dt
        sp[1] += sp[2] * dt
        return sp[1]
    end

    local function addMotion(extra, dt)
        local root = character:FindFirstChild("HumanoidRootPart")
        if not root then return end
        dt = math.min(dt, 1 / 30)
        local v = root.CFrame:VectorToObjectSpace(root.AssemblyLinearVelocity)
        local look = root.CFrame.LookVector
        local rate = lastLook and math.atan2(lastLook:Cross(look).Y, lastLook:Dot(look)) / dt or 0
        lastLook = look

        local f = push(spring.f, math.clamp(-v.Z / 16, -1.5, 1.5), dt) -- frente/tras
        local s = push(spring.s, math.clamp(v.X / 16, -1.5, 1.5), dt) -- lados
        local u = push(spring.u, math.clamp(v.Y / 50, -1, 1), dt) -- pulo/queda
        local turn = push(spring.turn, math.clamp(rate / 6, -1, 1), dt)
        local m = math.min(Vector3.new(v.X, 0, v.Z).Magnitude / 16, 1.5)
        local t = os.clock()
        local wave, wave2 = math.sin(t * 6.5) * m, math.sin(t * 6.5 - 1.3) * m

        local function add(name, rx, ry, rz, py)
            local e = extra[name]
            e[1] += rx; e[2] += ry; e[3] += rz; e[5] += py or 0
        end
        add("Root", 16 * f - 6 * u + 1.5 * wave2, -11 * s + 7 * turn + 2 * wave, -6 * turn, 0.1 * wave)
        add("Neck", -9 * f + 4 * u - 1.5 * wave2, 6 * s - 4 * turn, 8 * turn)
        add("RA", -9 * m + 10 * s + 30 * u + 4 * wave, 0, -28 * f + 3 * wave2)
        add("LA", -9 * m - 10 * s + 30 * u + 4 * wave2, 0, 28 * f - 3 * wave)
        add("RL", 12 * s, 0, -22 * f + 6 * wave2)
        add("LL", -12 * s, 0, 22 * f + 6 * wave)
    end

    local function apply(a, b, alpha, extra, smooth)
        for name, va in pairs(a.j) do
            local j, vb = joints[name], b.j[name]
            if j and vb then
                local v = {}
                for i = 1, 6 do v[i] = va[i] + (vb[i] - va[i]) * alpha + (extra and extra[name][i] or 0) end
                local goal = CFrame.new(v[4], v[5], v[6]) * j.base
                    * CFrame.Angles(math.rad(v[1]), math.rad(v[2]), math.rad(v[3]))
                j.m.C0 = smooth and j.m.C0:Lerp(goal, smooth) or goal
            end
        end
    end

    local function sample(list, time, extra, smooth)
        local total = 0
        for _, f in ipairs(list) do total += f.t end
        time %= total
        for i, f in ipairs(list) do
            if time <= f.t then
                local a = time / f.t
                apply(f, list[i % #list + 1], a * a * (3 - 2 * a), extra, smooth)
                return
            end
            time -= f.t
        end
    end

    animHook = function(_, dt)
        if not joints then return end
        local extra = sway()
        addMotion(extra, dt)
        if open and not playing then
            index = math.clamp(index, 1, #anims.idle)
            apply(anims.idle[index], anims.idle[index], 0)
            return
        end
        clock += dt
        sample(anims.idle, clock, extra, not open and 1 - math.exp(-14 * dt) or nil)
    end

    -- ---------- interface ----------
    local DARK, MID, RED = Color3.fromRGB(18, 14, 18), Color3.fromRGB(45, 36, 46), Color3.fromRGB(170, 25, 55)

    local function make(class, parent, x, y, w, h, text)
        local o = Instance.new(class)
        o.Position, o.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
        o.BackgroundColor3, o.BorderSizePixel = MID, 0
        if class ~= "Frame" then
            o.Text, o.TextColor3 = text or "", Color3.new(1, 1, 1)
            o.Font, o.TextSize = Enum.Font.GothamBold, 12
        end
        Instance.new("UICorner", o).CornerRadius = UDim.new(0, 6)
        o.Parent = parent
        return o
    end

    local opener = make("TextButton", gui, 0, 0, 70, 34, "Editor")
    opener.Position = UDim2.new(0, 10, 0.5, -17)
    local panel = make("Frame", gui, 0, 0, 300, 330)
    panel.Position, panel.AnchorPoint = UDim2.new(0, 10, 0.5, 0), Vector2.new(0, 0.5)
    panel.BackgroundColor3, panel.BackgroundTransparency = DARK, 0.1
    panel.Active, panel.Visible = true, false
    local fit = Instance.new("UIScale", panel)

    local function button(x, y, w, text, fn)
        local b = make("TextButton", panel, x, y, w, 28, text)
        b.Activated:Connect(fn)
        return b
    end

    local refresh
    local tabIdle = button(6, 6, 66, "Idle", function() mode, index, clock = "idle", 1, 0; refresh() end)
    button(262, 6, 32, "X", function()
        open, playing = false, false
        panel.Visible, opener.Visible = false, SHOW_EDITOR
    end)

    local partBtns = {}
    for i, p in ipairs(PARTS_UI) do
        local col, row = (i - 1) % 3, (i - 1) // 3
        partBtns[p[1]] = button(6 + col * 97, 38 + row * 32, 94, p[2], function() part = p[1]; refresh() end)
    end

    local kindBtn = button(6, 104, 142, "", function() kind = kind == 1 and 4 or 1; refresh() end)
    button(152, 104, 142, "Zerar parte", function()
        playing = false
        local v = anims[mode][index].j[part]
        for i = 1, 6 do v[i] = 0 end
        refresh()
    end)

    local sliders, dragging = {}, nil
    local function range() return kind == 1 and 180 or 3 end
    local function setValue(axis, value)
        playing = false
        local r = range()
        value = math.clamp(value, -r, r)
        value = kind == 1 and math.floor(value + 0.5) or math.floor(value * 20 + 0.5) / 20
        anims[mode][index].j[part][kind + axis - 1] = value
        refresh()
    end
    for axis, name in ipairs({"X", "Y", "Z"}) do
        local y = 136 + (axis - 1) * 30
        local function step(d)
            setValue(axis, anims[mode][index].j[part][kind + axis - 1] + d * (kind == 1 and 1 or 0.05))
        end
        button(6, y, 28, "-", function() step(-1) end)
        local bar = make("TextButton", panel, 38, y, 224, 28)
        bar.AutoButtonColor = false
        local fill = make("Frame", bar, 0, 0, 4, 28)
        fill.BackgroundColor3 = RED
        local label = make("TextLabel", bar, 0, 0, 224, 28)
        label.BackgroundTransparency, label.ZIndex = 1, 2
        button(266, y, 28, "+", function() step(1) end)
        sliders[axis] = {bar = bar, fill = fill, label = label, name = name}
        bar.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = {axis = axis, input = input}
                local a = (input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X
                setValue(axis, (math.clamp(a, 0, 1) * 2 - 1) * range())
            end
        end)
    end
    UIS.InputChanged:Connect(function(input)
        if not dragging then return end
        local mine = input == dragging.input or (dragging.input.UserInputType == Enum.UserInputType.MouseButton1
            and input.UserInputType == Enum.UserInputType.MouseMovement)
        if not mine then return end
        local bar = sliders[dragging.axis].bar
        local a = (input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X
        setValue(dragging.axis, (math.clamp(a, 0, 1) * 2 - 1) * range())
    end)
    UIS.InputEnded:Connect(function(input)
        if dragging and (input == dragging.input or input.UserInputType == Enum.UserInputType.MouseButton1) then
            dragging = nil
        end
    end)

    local function go(d)
        playing = false
        index = (index - 1 + d) % #anims[mode] + 1
        refresh()
    end
    button(6, 228, 32, "<", function() go(-1) end)
    local frameLabel = make("TextLabel", panel, 42, 228, 96, 28)
    button(142, 228, 32, ">", function() go(1) end)
    button(178, 228, 56, "+ Novo", function() -- copia o quadro atual
        playing = false
        local copy = Http:JSONDecode(Http:JSONEncode(anims[mode][index]))
        table.insert(anims[mode], index + 1, copy)
        index += 1
        refresh()
    end)
    button(238, 228, 56, "Apagar", function()
        playing = false
        if #anims[mode] > 1 then
            table.remove(anims[mode], index)
            index = math.min(index, #anims[mode])
            refresh()
        end
    end)

    local function addTime(d)
        local f = anims[mode][index]
        f.t = math.clamp(math.floor((f.t + d) * 20 + 0.5) / 20, 0.05, 5)
        refresh()
    end
    button(6, 260, 32, "-", function() addTime(-0.05) end)
    local timeLabel = make("TextLabel", panel, 42, 260, 216, 28)
    button(262, 260, 32, "+", function() addTime(0.05) end)

    local box = make("TextBox", panel, 6, 38, 288, 214)
    box.ClearTextOnFocus, box.MultiLine, box.TextWrapped = false, true, true
    box.TextEditable, box.ClipsDescendants, box.Visible, box.ZIndex = true, true, false, 10
    box.PlaceholderText = "Cole aqui a animação e toque em Importar de novo"
    box.TextSize, box.BackgroundColor3 = 10, Color3.new(0, 0, 0)

    local function flashText(b, text, back)
        b.Text = text
        task.delay(1.2, function() b.Text = back end)
    end
    local playBtn = button(6, 294, 69, "Play", function() playing = not playing; clock = 0; refresh() end)
    local saveBtn, copyBtn, importBtn
    saveBtn = button(79, 294, 69, "Salvar", function()
        local ok = pcall(function() writefile(FILE, Http:JSONEncode(anims)) end)
        flashText(saveBtn, ok and "Salvo!" or "Use Copiar", "Salvar")
    end)
    copyBtn = button(152, 294, 69, "Copiar", function()
        if box.Visible then box.Visible = false return end
        local text = Http:JSONEncode(anims)
        if pcall(function() setclipboard(text) end) then
            flashText(copyBtn, "Copiado!", "Copiar")
        else
            box.Text, box.Visible = text, true
        end
    end)
    importBtn = button(225, 294, 69, "Importar", function()
        if not box.Visible then
            box.Text, box.Visible = "", true
            return
        end
        local ok = decode(box.Text)
        box.Visible = false
        index, playing = 1, false
        refresh()
        flashText(importBtn, ok and "OK!" or "Inválido", "Importar")
    end)

    refresh = function()
        index = math.clamp(index, 1, #anims[mode])
        local f = anims[mode][index]
        tabIdle.BackgroundColor3 = mode == "idle" and RED or MID
        for name, b in pairs(partBtns) do b.BackgroundColor3 = name == part and RED or MID end
        kindBtn.Text = kind == 1 and "Girar (graus)" or "Mover (studs)"
        for axis, s in ipairs(sliders) do
            local v = f.j[part][kind + axis - 1]
            local a = math.clamp(v / range() * 0.5 + 0.5, 0, 1)
            s.fill.Position = UDim2.new(a, -2, 0, 0)
            s.label.Text = s.name .. ": " .. (kind == 1 and tostring(v) or string.format("%.2f", v))
        end
        frameLabel.Text = "Quadro " .. index .. "/" .. #anims[mode]
        timeLabel.Text = string.format("Duração até o próximo: %.2fs", f.t)
        playBtn.Text = playing and "Parar" or "Play"
    end

    opener.Visible = SHOW_EDITOR
    opener.Activated:Connect(function()
        if not stand then
            flashText(opener, "Show 1º", "Editor")
            return
        end
        open = true
        local view = workspace.CurrentCamera.ViewportSize
        fit.Scale = math.min(1, (view.Y - 70) / 330)
        panel.Visible, opener.Visible = true, false
        refresh()
    end)
end)()

task.spawn(function()
    local AssetService = game:GetService("AssetService")
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local E, G, VEL, P, FPS = 0.08, 1.15, 0.7, 0.55, 14
    local CR, CG, CB = 1, 0.16, 0.42
    local ARRASTO = 0.007
    local PULO = 0.0026
    local MOLA, FREIO = 110, 10
    local UPDATE = 30

    local W, H = 96, 114
    local FRAMES = 24
    local BUDGET = 0.012
    local UNIT = 1 / 0.15
    local PX = 1 / 72
    local CY = 0.07
    local LEFT = -W * PX / 2
    local TOP = CY + H * PX / 2
    local FW, FH = W // 2 + 1, H // 2 + 1
    local STEP = PX * 2

    local floor, sin, sqrt, max, min, abs, exp, clamp = math.floor, math.sin, math.sqrt, math.max, math.min, math.abs, math.exp, math.clamp
    local readu8, writeu8, writeu32 = buffer.readu8, buffer.writeu8, buffer.writeu32
    local LAT = table.create(65536, 0)
    for i = 0, 255 do
    	for j = 0, 255 do
    		local v = sin(i * 127.1 + j * 311.7) * 43758.5453
    		LAT[i * 256 + j + 1] = v - floor(v)
    	end
    end

    local function noise(x, y, per)
    	local ix, iy = floor(x), floor(y)
    	local fx, fy = x - ix, y - iy
    	fx = fx * fx * (3 - 2 * fx)
    	fy = fy * fy * (3 - 2 * fy)
    	local x0, x1 = (ix % 256) * 256, ((ix + 1) % 256) * 256
    	local y0, y1 = iy % per + 1, (iy + 1) % per + 1
    	local a = LAT[x0 + y0] + (LAT[x1 + y0] - LAT[x0 + y0]) * fx
    	local b = LAT[x0 + y1] + (LAT[x1 + y1] - LAT[x0 + y1]) * fx
    	return a + (b - a) * fy
    end

    local function fbm(x, y, per, phase)
    	y -= phase * per
    	return 0.57 * noise(x, y, per) + 0.29 * noise(x * 2 + 3.7, y * 2 + 3.7, per * 2) + 0.14 * noise(x * 4 + 9.1, y * 4 + 9.1, per * 4)
    end

    local function smooth(a, b, x)
    	local t = clamp((x - a) / (b - a), 0, 1)
    	return t * t * (3 - 2 * t)
    end

    local function byte(v)
    	return floor(clamp(v, 0, 1) * 255)
    end
    local function bake(ph, buf)
    	local clockStart = os.clock()
    	local off = 0
    	for row = 0, H - 1 do
    		local py = TOP - (row + 0.5) * PX
    		for col = 0, W - 1 do
    			local px = LEFT + (col + 0.5) * PX
    			local wx = fbm(px * 7, py * 7, 5, ph) - 0.5
    			local wy = fbm(px * 7 + 5.2, py * 7 + 5.2, 5, ph) - 0.5
    			local qx, qy = px + wx * 0.075 * G, py + wy * 0.075 * G
    			local gx = clamp((qx - LEFT) / STEP, 0, FW - 1.01)
    			local gy = clamp((TOP - qy) / STEP, 0, FH - 1.01)
    			local ix, iy = floor(gx), floor(gy)
    			buffer.writeu16(buf, off, iy * FW + ix + 1)
    			writeu8(buf, off + 2, floor((gx - ix) * 255))
    			writeu8(buf, off + 3, floor((gy - iy) * 255))
    			writeu8(buf, off + 4, byte(fbm(qx * 11, qy * 7, 8, ph)))
    			writeu8(buf, off + 5, byte(fbm(px * 19 + wx * 3, py * 14, 18, ph)))
    			writeu8(buf, off + 6, byte(fbm(px * 23 + wx * 4, py * 18, 24, ph)))
    			writeu8(buf, off + 7, byte(fbm(qx * 9, qy * 8, 10, ph)))
    			off += 8
    		end
    		if os.clock() - clockStart > BUDGET then
    			task.wait()
    			clockStart = os.clock()
    		end
    	end
    end
    RunService:UnbindFromRenderStep("AuraGosma")
    local tela = player:WaitForChild("PlayerGui")
    for _, v in ipairs(tela:GetChildren()) do
        if v.Name == "AuraGosma" then v:Destroy() end
    end
    local out = buffer.create(W * H * 4)

    local function criarAura()
        local a = {nivel = 0}
        a.img = AssetService:CreateEditableImage({ Size = Vector2.new(W, H) })
        local bb = Instance.new("BillboardGui")
        bb.Name = "AuraGosma"
        bb.Size = UDim2.fromScale(UNIT * W * PX, UNIT * H * PX)
        bb.StudsOffset = Vector3.new(0, 0, -1.2)
        bb.StudsOffsetWorldSpace = Vector3.new(0, 0.2, 0)
        bb.LightInfluence = 0
        bb.ResetOnSpawn = false
        bb.Enabled = false
        local label = Instance.new("ImageLabel")
        label.Size = UDim2.fromScale(1, 1)
        label.BackgroundTransparency = 1
        label.ImageContent = Content.fromObject(a.img)
        label.Parent = bb
        bb.Parent = tela
        a.gui, a.label = bb, label
        return a
    end

    local auraStand, auraEu = criarAura(), criarAura()

    local PARTES = {
        Head = true, Torso = true, ["Left Arm"] = true, ["Right Arm"] = true, ["Left Leg"] = true, ["Right Leg"] = true,
        UpperTorso = true, LowerTorso = true,
        LeftUpperArm = true, LeftLowerArm = true, RightUpperArm = true, RightLowerArm = true,
        LeftUpperLeg = true, LeftLowerLeg = true, RightUpperLeg = true, RightLowerLeg = true,
    }

    local pulso = 0
    local riseX, riseY, velX, velY = 0, 0.065, 0, 0

    local function attach(char)
        local hum = char:WaitForChild("Humanoid")
        hum.StateChanged:Connect(function(_, novo)
            if novo == Enum.HumanoidStateType.Jumping then
                velY -= 1.4
                pulso = 0.35
            elseif novo == Enum.HumanoidStateType.Landed then
                velY += 1.8
                pulso = 0.7
            end
        end)
    end
    player.CharacterAdded:Connect(attach)
    if player.Character then task.spawn(attach, player.Character) end

    local modo = 1
    local NOMES = {"Aura: Stand", "Aura: Eu", "Aura: Os 2"}
    local mini = Instance.new("TextButton")
    mini.Size = UDim2.fromOffset(86, 26)
    mini.AnchorPoint = Vector2.new(0.5, 0.5)
    mini.Position = UDim2.new(0.5, -123, 0, -23)
    mini.BackgroundColor3 = BLACK
    mini.Font, mini.TextSize, mini.TextColor3 = Enum.Font.Bangers, 15, Color3.new(1, 1, 1)
    mini.Text = NOMES[modo]
    mini.Visible = false
    mini.Parent = hotbar
    Instance.new("UICorner", mini).CornerRadius = UDim.new(1, 0)
    mini.Activated:Connect(function()
        modo = modo % 3 + 1
        mini.Text = NOMES[modo]
    end)

    local corpo = table.create(FW * FH, 1)
    local field = table.create(FW * FH, 1)
    local limpo = table.create(FW * FH, 1)
    local readu16, fill, move = buffer.readu16, buffer.fill, table.move
    local function coletarCaixas(character, root)
    	local caixas = {}
    	local cf = workspace.CurrentCamera.CFrame
    	local centro = cf:PointToObjectSpace(root.Position + Vector3.new(0, 0.2, 0)) + Vector3.new(0, 0, -1.2)
    	if centro.Z > -0.5 then return caixas end
    	local right, up = cf.RightVector, cf.UpVector

    	local partes = character:GetChildren()
    	local pasta = workspace:FindFirstChild("FantasmasKC")
    	if pasta and character:GetAttribute("StandFX") then
    		for _, m in pasta:GetChildren() do
    			if not m:IsA("Model") then continue end
    			for _, nome in { "Left Arm", "Right Arm" } do
    				local braco = m:FindFirstChild(nome)
    				if braco then table.insert(partes, braco) end
    			end
    		end
    	end

    	for _, part in partes do
    		if not (part:IsA("BasePart") and PARTES[part.Name]) then continue end
    		if part.LocalTransparencyModifier >= 0.95 then continue end
    		if part.Transparency >= 0.95 and (part:GetAttribute("Shown") or 0) < 0.95 then continue end
    		local p = cf:PointToObjectSpace(part.Position)
    		if p.Z > -0.5 then continue end
    		local s = centro.Z / p.Z
    		local cx = (p.X * s - centro.X) * 0.15
    		local cy = (p.Y * s - centro.Y) * 0.15 + CY

    		local size = part.Size
    		if part.Name == "Head" then size = Vector3.new(1.2, 1.15, 1.2) end
    		local c = part.CFrame
    		local ex, ey, ez = c.RightVector * size.X / 2, c.UpVector * size.Y / 2, c.LookVector * size.Z / 2

    		local ux, uy = c.UpVector:Dot(right), c.UpVector:Dot(up)
    		local len = sqrt(ux * ux + uy * uy)
    		if len < 0.2 then ux, uy = 0, 1 else ux /= len; uy /= len end

    		local hl, hw = 0, 0
    		for _, e in { ex, ey, ez } do
    			local a, b = e:Dot(right), e:Dot(up)
    			hl += abs(a * ux + b * uy)
    			hw += abs(a * uy - b * ux)
    		end
    		local r = if part.Name == "Head" then 0.055 else 0.02
    		if part.Name:find("LowerArm") or part.Name:find("LowerLeg") then hl += 0.25 end
    		hl, hw = hl * s * 0.15, hw * s * 0.15
    		table.insert(caixas, { cx, cy, ux, uy, hl, hw, min(r, hl, hw) })
    	end
    	return caixas
    end

    local function montarCampo(caixas, rx, ry)
    	move(limpo, 1, FW * FH, 1, corpo)
    	for _, b in caixas do
    		local bx, by, ux, uy, r = b[1], b[2], b[3], b[4], b[7]
    		local hl, hw = b[5] - r, b[6] - r
    		local alcance = b[5] + b[6] + 0.3
    		local k0 = max(0, floor((bx - alcance - LEFT) / STEP))
    		local k1 = min(FW - 1, floor((bx + alcance - LEFT) / STEP) + 1)
    		local j0 = max(0, floor((TOP - by - alcance) / STEP))
    		local j1 = min(FH - 1, floor((TOP - by + alcance) / STEP) + 1)
    		for j = j0, j1 do
    			local dy = TOP - j * STEP - by
    			for k = k0, k1 do
    				local dx = LEFT + k * STEP - bx
    				local a = abs(dx * ux + dy * uy) - hl
    				local c = abs(dx * uy - dy * ux) - hw
    				local v
    				if a > 0 and c > 0 then v = sqrt(a * a + c * c) - r
    				else v = (if a > c then a else c) - r end
    				local i = j * FW + k + 1
    				if v < corpo[i] then corpo[i] = v end
    			end
    		end
    	end
    	move(corpo, 1, FW * FH, 1, field)
    	for copia = 1, 2 do
    		local ox, oy = floor(rx * copia / STEP + 0.5), floor(-ry * copia / STEP + 0.5)
    		local folga = if copia == 1 then 0.012 else 0.038
    		for j = max(0, oy), min(FH - 1, FH - 1 + oy) do
    			local base, origem = j * FW + 1, (j - oy) * FW + 1 - ox
    			for k = max(0, ox), min(FW - 1, FW - 1 + ox) do
    				local v = corpo[origem + k] + folga
    				if v < field[base + k] then field[base + k] = v end
    			end
    		end
    	end
    end

    local function cor(r, g, b)
    	return floor(r * 255) + floor(g * 255) * 256 + floor(b * 255) * 65536
    end
    local ESCURO = cor(CR * 0.34, CG * 0.12, CB * 0.3)
    local MEDIO = cor(CR * 0.72, CG * 0.72, CB * 0.72)
    local BASE = cor(CR, CG, CB)
    local CLARO = cor((CR + 1) / 2, (CG + 1) / 2, (CB + 1) / 2)

    local function desenhar(img, n, grossura)
    	local k0, k1, j0, j1 = FW, -1, FH, -1
    	for j = 0, FH - 1 do
    		for k = 0, FW - 1 do
    			if field[j * FW + k + 1] < 0.26 then
    				if k < k0 then k0 = k end
    				if k > k1 then k1 = k end
    				if j < j0 then j0 = j end
    				if j > j1 then j1 = j end
    			end
    		end
    	end
    	fill(out, 0, 0)
    	local c0, c1 = max(0, k0 * 2 - 3), min(W - 1, k1 * 2 + 3)
    	local l0, l1 = max(0, j0 * 2 - 3), min(H - 1, j1 * 2 + 3)

    	local INV = 1 / 255
    	local corte = E * 0.75
    	for row = l0, l1 do
    		local bordaY = min(row, H - 1 - row)
    		for col = c0, c1 do
    			local p = row * W + col
    			local src = p * 8
    			local i = readu16(n, src)
    			local fx, fy = readu8(n, src + 2) * INV, readu8(n, src + 3) * INV
    			local a0, b0 = field[i], field[i + FW]
    			a0 += (field[i + 1] - a0) * fx
    			b0 += (field[i + FW + 1] - b0) * fx
    			local d = a0 + (b0 - a0) * fy
    			if d < 0.26 then
    				local edge = d - grossura * (1 + (readu8(n, src + 4) * INV - 0.5) * 2.4 * G)
    				local m = 0
    				if edge < 0.006 then
    					m = if edge <= -0.006 then 1 else (0.006 - edge) / 0.012
    					if edge > -corte and readu8(n, src + 5) * INV >= 0.66 - 0.07 * G then
    						m *= min(1, max(0, -edge / corte))
    					end
    				end
    				if edge >= 0 and edge < 0.12 and readu8(n, src + 6) * INV >= 1 - 0.29 * P then
    					m = max(m, min(1, (0.12 - edge) * 10))
    				end
    				local rgb, a = BASE, m
    				if m > 0.5 then
    					local band = readu8(n, src + 7) * INV
    					if edge >= -E * 0.11 and band >= 0.46 then rgb = CLARO
    					elseif edge >= -E * 0.45 then rgb = BASE
    					elseif band >= 0.52 then rgb = MEDIO
    					else rgb = ESCURO end
    				end
    				if m < 1 then
    					a = m + (1 - m) * exp(-max(edge, 0) * 17) * 0.33
    				end
    				local borda = min(col, W - 1 - col, bordaY)
    				if borda < 7 then a *= borda / 7 end
    				writeu32(out, p * 4, rgb + floor(a * 255) * 16777216)
    			end
    		end
    	end
    	img:WritePixelsBuffer(Vector2.zero, img.Size, out)
    end
    local baked = {}
    task.spawn(function()
    	local start = os.clock()
    	for f = 1, FRAMES do
    		local b = buffer.create(W * H * 8)
    		bake((f - 1) / FRAMES, b)
    		baked[f] = b
    	end
    	print(string.format("[aura] bake pronto em %.1f s", os.clock() - start))
    end)

    local fase, acc, custo = 0, 0, 0
    local ultimo

    local function destaque(a, model, proprio)
        local n = a.nivel
        local hl = a.hl
        if a.alvoHl ~= model or (hl and not hl.Parent) then
            if hl and hl.Parent then
                if a.proprio then
                    hl:Destroy()
                else
                    hl.FillTransparency, hl.OutlineColor = 1, BLACK
                end
            end
            hl = nil
            if model then
                if proprio then
                    hl = Instance.new("Highlight")
                    hl.Name = "AuraDiavolo"
                    hl.DepthMode = Enum.HighlightDepthMode.Occluded
                    hl.Parent = model
                else
                    hl = model:FindFirstChildOfClass("Highlight")
                end
            end
            a.hl, a.alvoHl, a.proprio = hl, model, proprio
        end
        if not hl then return end
        hl.FillColor = Color3.new(CR * 0.1, CG * 0.1, CB * 0.15)
        hl.FillTransparency = 1 - 0.45 * n
        hl.OutlineColor = BLACK:Lerp(Color3.new(CR, CG, CB), n)
        if proprio then hl.OutlineTransparency = 1 - n end
    end

    local function atualizar(a, ligado, model, dt)
        local alvo = 0
        if ligado and isActive then
            local inicio = summonSound:GetAttribute("Inicio")
            if stand or armsMode then
                alvo = 1
            elseif inicio then
                alvo = clamp((os.clock() - inicio) / summonSound:GetAttribute("Metade"), 0, 1)
            end
        end
        if alvo > a.nivel then
            a.nivel = min(alvo, a.nivel + dt * (if armsMode then 1.6 else 4))
        else
            a.nivel = max(alvo, a.nivel - dt * 2)
        end
        local root = model and model:FindFirstChild("HumanoidRootPart")
        a.model, a.root = model, root
        a.gui.Adornee = root
        a.gui.Enabled = a.nivel > 0 and root ~= nil and a.cheia == true
        a.label.ImageTransparency = 1 - a.nivel
    end

    RunService:BindToRenderStep("AuraGosma", Enum.RenderPriority.Camera.Value + 1, function(dt)
        local char = player.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not root then return end

        if stand then ultimo = stand end
        local ref = summonSound:FindFirstChild("Rig")
        local rig = ref and ref.Value
        local alvoStand
        if rig and rig.Parent then
            alvoStand = rig
        elseif stand then
            alvoStand = stand
        elseif isActive and not armsMode then
            alvoStand = char
        elseif ultimo and ultimo.Parent then
            alvoStand = ultimo
        end

        mini.Visible = isActive
        local noStand, noEu = modo ~= 2, modo ~= 1
        if alvoStand == char and noEu then noStand = false end
        atualizar(auraStand, noStand, alvoStand, dt)
        atualizar(auraEu, noEu, char, dt)
        destaque(auraStand, if auraStand.nivel > 0 and alvoStand ~= char then alvoStand else nil, false)
        destaque(auraEu, if auraEu.nivel > 0 then char else nil, true)

        local pasta = workspace:FindFirstChild("FantasmasKC")
        local contorno = pasta and pasta:FindFirstChildOfClass("Highlight")
        if contorno then
            local n = auraStand.nivel
            contorno.FillColor = Color3.new(CR * 0.1, CG * 0.1, CB * 0.15)
            contorno.FillTransparency = 1 - 0.45 * n
            contorno.OutlineColor = BLACK:Lerp(Color3.new(CR, CG, CB), n)
        end

        if (auraStand.nivel <= 0 and auraEu.nivel <= 0) or #baked == 0 then return end
        dt = min(dt, 1 / 20)

        local cam = workspace.CurrentCamera.CFrame
        local vel = root.AssemblyLinearVelocity
        local corrida = min(Vector3.new(vel.X, 0, vel.Z).Magnitude / 16, 2.2)
        local alvoX = clamp(-vel:Dot(cam.RightVector) * ARRASTO, -0.13, 0.13)
        local alvoY = clamp(0.065 * (1 + 0.3 * corrida) - vel:Dot(cam.UpVector) * PULO, -0.11, 0.17)
        velX += ((alvoX - riseX) * MOLA - velX * FREIO) * dt
        velY += ((alvoY - riseY) * MOLA - velY * FREIO) * dt
        riseX = clamp(riseX + velX * dt, -0.15, 0.15)
        riseY = clamp(riseY + velY * dt, -0.13, 0.19)
        pulso = max(0, pulso - dt * 2)

        fase += dt * FPS * (1 + 0.7 * corrida + pulso)

        acc += dt
        if acc < max(1 / UPDATE, custo * 1.8) then return end
        acc = 0
        local inicio = os.clock()

        local respiro = sin(os.clock() * 2.2) * 0.04
        local grossura = E * (1 + 0.1 * corrida + 0.45 * pulso + respiro)

        for _, a in { auraStand, auraEu } do
            if a.nivel > 0 and a.root then
                local caixas = coletarCaixas(a.model, a.root)
                a.cheia = #caixas > 0
                if a.cheia then
                    montarCampo(caixas, riseX, riseY)
                    desenhar(a.img, baked[floor(fase) % #baked + 1], grossura)
                end
            end
        end
        custo = os.clock() - inicio
    end)
end)
