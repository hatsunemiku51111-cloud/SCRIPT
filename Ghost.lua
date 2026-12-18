-- AVISO: NÃO ADICIONE COMENTÁRIOS NESTE SCRIPT.








local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local Debris     = game:GetService("Debris")
local UIS        = game:GetService("UserInputService")
local Lighting   = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local env = (getgenv and getgenv()) or _G
if env.GhostUnload then pcall(env.GhostUnload) end

local CONFIG = {
    Tecla = Enum.KeyCode.G,
    Velocidade = 28,
    VelocidadeSprint = 80,
    FovSprint = 18,
    TeclaPossuir = Enum.KeyCode.F,
    AlcancePossuir = 40,
    PossuirPlayers = true,
    SeguirNPC = true,
    TempoPossuir = 2.8,
    TempoSair = 1.6,
    TempoVinculo = 14,
    NosVinculo = 3,
    RootOffset = Vector3.new(0, 0, 0),
    RaioSimulacao = 1e9,
    Cor = Color3.fromRGB(120, 220, 255),
    Transparencia = 0.35,
    DistanciaMax = 250,
    AvisoBarreira = 0.8,
    CorBarreira = Color3.fromRGB(255, 80, 110),
}

local BIND = "GhostSoulUpdate"
local state = "off"
local S = nil
local connections = {}
local btnSprint, btnMain, btnPoss, dbg
local sprintOn = false

local function getJoints(model)
    local joints = {}
    for _, j in ipairs(model:GetDescendants()) do
        local c0
        if j:IsA("Motor6D") then
            c0 = j.C0
        elseif j:IsA("AnimationConstraint") and j.Attachment0 then
            c0 = j.Attachment0.CFrame
        end
        if c0 then
            local name = j.Name:gsub(" ", "")
            if name == "RootJoint" then name = "Root" end
            joints[name] = { obj = j, c0 = c0 }
        end
    end
    return joints
end

local function ang(x, y, z)
    return CFrame.Angles(math.rad(x), math.rad(y or 0), math.rad(z or 0))
end

local function poseBody(joint, offset, rot, alpha)
    if not joint then return end
    local r = joint.c0.Rotation
    local target = r:Inverse() * (CFrame.new(offset) * rot) * r
    joint.obj.Transform = joint.obj.Transform:Lerp(target, alpha)
end

local function poseSoul(joint, rot)
    if not joint then return end
    local cf = CFrame.new(joint.c0.Position) * rot * joint.c0.Rotation
    if joint.obj:IsA("Motor6D") then
        joint.obj.C0 = cf
    else
        joint.obj.Attachment0.CFrame = cf
    end
end

local function smooth(current, target, rate, dt)
    return current + (target - current) * (1 - math.exp(-rate * dt))
end

local POSES = {
    Neck          = { {-4, 0, 0},   {25, 0, 0},   {62, 0, 0} },
    Waist         = { {0, 0, 0},    {4, 0, 0},    {8, 0, 0} },
    LeftShoulder  = { {4, 0, -20},  {-25, 0, -22}, {-6, 0, -12} },
    RightShoulder = { {4, 0, 20},   {-25, 0, 22},  {172, 0, 6} },
    LeftElbow     = { {22, 0, 0},   {18, 0, 0},    {4, 0, 0} },
    RightElbow    = { {22, 0, 0},   {18, 0, 0},    {2, 0, 0} },
    LeftHip       = { {10, 0, -4},  {-4, 0, -3},   {-3, 0, -2} },
    RightHip      = { {-4, 0, 4},   {-12, 0, 3},   {-6, 0, 2} },
    LeftKnee      = { {-20, 0, 0},  {-18, 0, 0},   {-4, 0, 0} },
    RightKnee     = { {-42, 0, 0},  {-38, 0, 0},   {-10, 0, 0} },
}

local function makeSoul(char)
    local old = char.Archivable
    char.Archivable = true
    local soul = char:Clone()
    char.Archivable = old
    soul.Name = "GhostSoul"

    for _, d in ipairs(soul:GetDescendants()) do
        if d:IsA("LuaSourceContainer") or d:IsA("Sound") or d:IsA("Tool")
            or d:IsA("BillboardGui") or d:IsA("ForceField") or d:IsA("Animator")
            or d:IsA("Highlight") or d:IsA("ParticleEmitter") then
            d:Destroy()
        end
    end

    local hum = soul:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
        hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
        hum.RequiresNeck = false
        hum.BreakJointsOnDeath = false
        pcall(function() hum.EvaluateStateMachine = false end)
    end

    local root = soul:FindFirstChild("HumanoidRootPart")
    for _, p in ipairs(soul:GetDescendants()) do
        if p:IsA("BasePart") then
            p.Anchored = (p == root)
            p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
            p.Massless = true
            p.CastShadow = false
            if p.Transparency < 1 then p.Transparency = CONFIG.Transparencia end
        end
    end

    local hl = Instance.new("Highlight")
    hl.FillColor = CONFIG.Cor
    hl.FillTransparency = 0.45
    hl.OutlineTransparency = 1
    hl.DepthMode = Enum.HighlightDepthMode.Occluded
    hl.Parent = soul

    local torso = soul:FindFirstChild("UpperTorso") or soul:FindFirstChild("Torso") or root

    local light = Instance.new("PointLight")
    light.Color, light.Range, light.Brightness = CONFIG.Cor, 14, 1.8
    light.Parent = torso

    soul.Parent = workspace
    return soul, root, torso
end

local function makeCord(bodyPart, soulPart, parent)
    local a0 = Instance.new("Attachment")
    a0.Name = "GhostCord"
    a0.Parent = bodyPart
    local a1 = Instance.new("Attachment")
    a1.Parent = soulPart

    local beam = Instance.new("Beam")
    beam.Attachment0, beam.Attachment1 = a0, a1
    beam.Color = ColorSequence.new(Color3.new(1, 1, 1), CONFIG.Cor)
    beam.LightEmission = 1
    beam.FaceCamera = true
    beam.Segments = 30
    beam.Width0, beam.Width1 = 0.35, 0.15
    beam.CurveSize0, beam.CurveSize1 = 2, -2
    beam.Transparency = NumberSequence.new(0.25)
    beam.Parent = parent
    return a0, beam
end

local WHITE = Color3.new(1, 1, 1)

local function randomDir()
    local v = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5)
    return v.Magnitude > 0.01 and v.Unit or Vector3.yAxis
end

local function holder(life)
    local p = Instance.new("Part")
    p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
    p.Transparency, p.Size, p.CFrame = 1, Vector3.one * 0.1, CFrame.identity
    p.Parent = workspace.CurrentCamera
    Debris:AddItem(p, life + 0.1)
    return p
end

local function animate(life, fn)
    local t, c = 0, nil
    c = RunService.RenderStepped:Connect(function(dt)
        t += dt
        local p = math.min(t / life, 1)
        fn(p, 1 - (1 - p) ^ 3)
        if p >= 1 then c:Disconnect() end
    end)
end

local function ribbon(parent, a, b, width)
    local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
    a0.CFrame, a1.CFrame = a, b
    a0.Parent, a1.Parent = parent, parent
    local bm = Instance.new("Beam")
    bm.Attachment0, bm.Attachment1 = a0, a1
    bm.Color = ColorSequence.new(WHITE, CONFIG.Cor)
    bm.LightEmission, bm.LightInfluence, bm.Segments = 1, 0, 24
    bm.FaceCamera, bm.Width0, bm.Width1 = true, width, width
    bm.Parent = parent
    return bm, a0, a1
end

local function fade(bm, p)
    local mid = 0.15 + 0.85 * p
    bm.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, mid), NumberSequenceKeypoint.new(1, 1),
    })
end

local function lightning(a, b, width, life)
    local bm = ribbon(holder(life), CFrame.new(a) * CFrame.Angles(math.random() * 6, math.random() * 6, 0),
        CFrame.new(b) * CFrame.Angles(math.random() * 6, math.random() * 6, 0), width)
    local c0, c1 = math.random(-5, 5), math.random(-5, 5)
    animate(life, function(p)
        bm.CurveSize0, bm.CurveSize1 = c0 * (1 - p * 0.5), c1 * (1 - p * 0.5)
        bm.Width0, bm.Width1 = width * (1 - p), width * 0.3 * (1 - p)
        fade(bm, p)
    end)
end

local function burst(pos, n, power)
    for _ = 1, math.ceil(n / 3) do
        local life = 0.5 + math.random() * 0.4
        local part = holder(life + 0.4)
        part.CFrame = CFrame.new(pos)
        local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
        a0.Position, a1.Position = Vector3.new(0, 0.18, 0), Vector3.new(0, -0.18, 0)
        a0.Parent, a1.Parent = part, part
        local tr = Instance.new("Trail")
        tr.Attachment0, tr.Attachment1 = a0, a1
        tr.Color = ColorSequence.new(WHITE, CONFIG.Cor)
        tr.LightEmission, tr.Lifetime, tr.FaceCamera = 1, 0.35, true
        tr.Transparency = NumberSequence.new(0.2, 1)
        tr.WidthScale = NumberSequence.new(1, 0)
        tr.Parent = part
        local d, side = randomDir(), randomDir()
        animate(life, function(p, e)
            part.CFrame = CFrame.new(pos + d * power * e + d:Cross(side) * math.sin(p * 7) * power * 0.25 * p)
        end)
    end
end

local function shockwave(pos, radius)
    local life = 0.7
    local part, points, beams = holder(life), 16, {}
    local atts = {}
    for i = 1, points do
        local a = Instance.new("Attachment")
        a.Parent = part
        atts[i] = a
    end
    for i = 1, points do
        local bm = Instance.new("Beam")
        bm.Attachment0, bm.Attachment1 = atts[i], atts[i % points + 1]
        bm.Color = ColorSequence.new(WHITE, CONFIG.Cor)
        bm.LightEmission, bm.LightInfluence, bm.FaceCamera = 1, 0, true
        bm.Parent = part
        beams[i] = bm
    end
    local step = math.pi * 2 / points
    animate(life, function(p, e)
        local r = 0.5 + radius * 0.6 * e
        for i = 1, points do
            local ang0 = i * step
            local out = Vector3.new(math.cos(ang0), 0, math.sin(ang0))
            atts[i].CFrame = CFrame.fromMatrix(pos + out * r, Vector3.new(-out.Z, 0, out.X), Vector3.yAxis)
        end
        local k = r * 4 / 3 * math.tan(step / 4)
        for i = 1, points do
            local bm = beams[i]
            bm.CurveSize0, bm.CurveSize1 = k, k
            bm.Width0, bm.Width1 = 0.5 * (1 - p), 0.5 * (1 - p)
            bm.Transparency = NumberSequence.new(p)
        end
    end)
end

local function flash(power)
    local c = Instance.new("ColorCorrectionEffect")
    c.Brightness, c.TintColor = power * 0.35, Color3.fromRGB(215, 240, 255)
    c.Parent = Lighting
    TweenService:Create(c, TweenInfo.new(0.6), { Brightness = 0, TintColor = WHITE }):Play()
    Debris:AddItem(c, 0.65)
end

local function breakCord(s)
    if not (s.beam and s.cordAtt.Parent) then return end
    s.beam.Enabled = false
    local a, b = s.cordAtt.WorldPosition, s.target and s.target.root.Position or s.soulRoot.Position
    local mid = a:Lerp(b, 0.5)
    for _, from in ipairs({ a, b }) do
        local part = holder(0.8)
        local bm, _, tip = ribbon(part, CFrame.new(from), CFrame.new(mid), 0.35)
        local whip = math.random(5, 8)
        animate(0.8, function(p, e)
            tip.CFrame = CFrame.new(mid:Lerp(from, e) + Vector3.new(0, math.sin(p * 9) * (1 - p) * 2, 0))
            bm.CurveSize0 = math.sin(p * 12) * whip * (1 - p)
            bm.CurveSize1 = -bm.CurveSize0
            fade(bm, p)
        end)
    end
    burst(mid, 18, 6)
    shockwave(mid, 6)
    flash(0.6)
end

local function soulTrails(soul)
    for _, p in ipairs(soul:GetChildren()) do
        local n = p.Name
        if p:IsA("BasePart") and (n:find("Hand") or n:find("Foot") or n:find(" Arm") or n:find(" Leg") or n:find("Torso")) then
            local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
            a0.Position, a1.Position = Vector3.new(0, 0.3, 0), Vector3.new(0, -0.3, 0)
            a0.Parent, a1.Parent = p, p
            local tr = Instance.new("Trail")
            tr.Attachment0, tr.Attachment1 = a0, a1
            tr.Color = ColorSequence.new(WHITE, CONFIG.Cor)
            tr.LightEmission, tr.Lifetime, tr.FaceCamera = 1, 0.45, true
            tr.Transparency = NumberSequence.new(0.35, 1)
            tr.WidthScale = NumberSequence.new(1, 0)
            tr.Parent = p
        end
    end
end

local function flail(s, amp)
    local j, i = s.soulJoints, 0
    for _, name in ipairs({ "Neck", "LeftShoulder", "RightShoulder", "LeftHip", "RightHip", "LeftElbow", "RightElbow", "LeftKnee", "RightKnee" }) do
        i += 1
        poseSoul(j[name], ang(math.sin(s.clock * 23 + i * 1.7) * 55 * amp, 0, math.cos(s.clock * 19 + i) * 30 * amp))
    end
end

local function bodyExtra(s, name, clk)
    local fit, reach, gasp = s.fit or 0, s.reach or 0, s.gasp or 0
    local side = name:find("Left") and -1 or 1
    local seed = #name * 1.37 + side * 2.1
    local burstF = math.clamp(0.55 + math.sin(clk * 6.3) * 0.45 + math.sin(clk * 2.9) * 0.35, 0.1, 1.2) * fit
    local n1 = math.noise(clk * 11, seed, 0) * 2
    local n2 = math.noise(clk * 13, 0, seed) * 2
    local tremor = math.sin(clk * 47 + seed) * 0.35
    local x, y, z = 0, 0, 0
    local push = Vector3.zero
    local arch = math.max(math.sin(clk * 7.5), 0) ^ 2 * burstF + gasp
    if name == "Root" then
        x, z = n1 * 8 * burstF, n2 * 16 * burstF
        push = Vector3.new(n2 * 0.25 * burstF, arch * 0.55, 0)
    elseif name == "Waist" then
        x, y, z = arch * 32 + tremor * 8 * fit, n1 * 18 * burstF, n2 * 12 * burstF
    elseif name == "Neck" then
        x = -arch * 35 + n1 * 30 * burstF + reach * 12
        y = n2 * 55 * burstF - reach * 50
        z = tremor * 22 * fit
    elseif name:find("Shoulder") then
        x = (n1 + tremor) * 55 * burstF + reach * (side == 1 and 75 or -20) + gasp * 20
        z = side * (math.abs(n2) * 45 * burstF + gasp * 18)
    elseif name:find("Elbow") then
        x = math.abs(n1 + tremor) * 75 * burstF + reach * 12 * math.sin(clk * 9)
    elseif name:find("Hip") then
        x = (n1 + tremor) * 38 * burstF + gasp * 8
        z = side * math.abs(n2) * 18 * burstF
    elseif name:find("Knee") then
        x = -math.abs(n2 + tremor) * 65 * burstF - reach * 10
    end
    return ang(x, y, z), push
end

local BASE_TINT = Color3.fromRGB(170, 205, 255)

local function overLimit(s, pos)
    return (pos - s.startCF.Position).Magnitude > CONFIG.DistanciaMax
end

local function barrierPatch(pos, normal)
    local life = 0.9
    local part = holder(life)
    part.Shape = Enum.PartType.Cylinder
    part.Material = Enum.Material.Neon
    part.Color = CONFIG.CorBarreira
    part.Size = Vector3.new(0.2, 4, 4)
    part.CFrame = CFrame.lookAt(pos, pos + normal) * CFrame.Angles(0, math.rad(90), 0)
    animate(life, function(p, e)
        if not part.Parent then return end
        local d = 4 + 40 * e
        part.Size = Vector3.new(0.2, d, d)
        part.Transparency = 0.35 + 0.65 * p
    end)
    burst(pos, 12, 5)
end

local function barrierFx(s, k, dt)
    local warn = math.clamp((k - CONFIG.AvisoBarreira) / (1 - CONFIG.AvisoBarreira), 0, 1)
    s.warn = smooth(s.warn or 0, warn, 6, dt)
    if s.dome then s.dome.Transparency = 1 - 0.5 * s.warn end
    if s.color then s.color.TintColor = BASE_TINT:Lerp(CONFIG.CorBarreira, s.warn * 0.6) end
    if s.beam then s.beam.Color = ColorSequence.new(WHITE, CONFIG.Cor:Lerp(CONFIG.CorBarreira, s.warn)) end
end

local function isNPC(model)
    local m = model
    while m and m ~= workspace do
        if Players:GetPlayerFromCharacter(m) then return false end
        m = m.Parent
    end
    return true
end

local function findTarget(s)
    if os.clock() - (s.scanAt or 0) > 1.5 then
        s.scanAt, s.npcs = os.clock(), {}
        for _, d in ipairs(workspace:GetDescendants()) do
            if d:IsA("Humanoid") and d.Parent ~= s.soul and d.Parent ~= player.Character then
                local owner = Players:GetPlayerFromCharacter(d.Parent)
                if (owner == nil and isNPC(d.Parent)) or (owner ~= nil and CONFIG.PossuirPlayers) then
                    table.insert(s.npcs, d)
                end
            end
        end
    end
    local best, dist, blocked = nil, CONFIG.AlcancePossuir, false
    for _, h in ipairs(s.npcs) do
        local r = h.Parent and h.Health > 0 and (h.RootPart or h.Parent.PrimaryPart)
        if r then
            local d = (r.Position - s.pos).Magnitude
            if d < CONFIG.AlcancePossuir and overLimit(s, r.Position) then
                blocked = true
            elseif d < dist then
                best, dist = h, d
            end
        end
    end
    return best, best == nil and blocked
end

local function setMark(s, model)
    if not s.mark then
        local h = Instance.new("Highlight")
        h.FillColor, h.FillTransparency = CONFIG.Cor, 0.6
        h.OutlineTransparency = 1
        h.Parent = workspace
        s.mark = h
    end
    s.mark.Adornee = model
    s.mark.Enabled = model ~= nil
end

local function clearOverlays(s)
    for _, o in ipairs(s.overlays or {}) do o.copy:Destroy() end
    s.overlays = nil
end

local function makeOverlays(model)
    local list = {}
    for _, p in ipairs(model:GetDescendants()) do
        if p:IsA("BasePart") and p.Transparency < 1 then
            local old = p.Archivable
            p.Archivable = true
            local c = p:Clone()
            p.Archivable = old
            for _, d in ipairs(c:GetChildren()) do
                if d:IsA("SpecialMesh") then d.TextureId = "" d.Scale *= 1.08
                else d:Destroy() end
            end
            if c:IsA("MeshPart") then c.TextureID = "" end
            c.Anchored, c.CanCollide, c.CanQuery, c.CanTouch = true, false, false, false
            c.Material, c.Color = Enum.Material.Neon, CONFIG.Cor
            c.Size *= 1.08
            c.Transparency = 1
            c.CastShadow = false
            c.Parent = workspace.CurrentCamera
            table.insert(list, { part = p, copy = c })
        end
    end
    table.sort(list, function(a, b) return a.part.Position.Y < b.part.Position.Y end)
    return list
end

local function startAnims(t)
    local char = player.Character
    local mine = char:FindFirstChildOfClass("Humanoid")
    local r15 = t.hum.RigType == Enum.HumanoidRigType.R15
    local ids = r15 and { idle = 507766388, walk = 507777826, run = 507767714, jump = 507765000 }
        or { idle = 180435571, walk = 180426354, run = 180426354, jump = 125750702 }
    local animate = mine.RigType == t.hum.RigType and char:FindFirstChild("Animate")
    local animator = t.hum:FindFirstChildOfClass("Animator")
    if not animator then
        animator = Instance.new("Animator")
        animator.Parent = t.hum
        t.newAnimator = animator
    end
    t.animator, t.tracks, t.ours = animator, {}, {}
    for name, id in pairs(ids) do
        local folder = animate and animate:FindFirstChild(name)
        local src = folder and folder:FindFirstChildOfClass("Animation")
        local anim = Instance.new("Animation")
        anim.AnimationId = src and src.AnimationId or ("rbxassetid://" .. id)
        local ok, track = pcall(animator.LoadAnimation, animator, anim)
        if ok then
            track.Priority = Enum.AnimationPriority.Action
            track.Looped = name ~= "jump"
            t.tracks[name], t.ours[track] = track, true
        end
    end
end

local function playAnim(t, name)
    for _, tr in ipairs(t.animator:GetPlayingAnimationTracks()) do
        if not t.ours[tr] then tr:Stop(0.1) end
    end
    local track = t.tracks[name]
    if t.current ~= track then
        if t.current then t.current:Stop(0.2) end
        t.current = track
        if track then track:Play(0.2) end
    end
end

local function makeCorpse(char)
    local old = char.Archivable
    char.Archivable = true
    local copy = char:Clone()
    char.Archivable = old
    local from, to = char:GetDescendants(), copy:GetDescendants()
    for i, p in ipairs(to) do
        if p:IsA("BasePart") and from[i] and from[i]:IsA("BasePart") then
            p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
        end
    end
    for _, d in ipairs(to) do
        if d:IsA("JointInstance") or d:IsA("Constraint") or d:IsA("WeldConstraint")
            or d:IsA("LuaSourceContainer") or d:IsA("Sound") or d:IsA("Tool") then
            d:Destroy()
        end
    end
    local h = copy:FindFirstChildOfClass("Humanoid")
    if h then h:Destroy() end
    local still = Instance.new("Humanoid")
    still.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
    still.RequiresNeck, still.BreakJointsOnDeath = false, false
    still.EvaluateStateMachine = false
    still.Parent = copy
    copy.Name = "GhostCorpo"
    copy.Parent = workspace.CurrentCamera
    return copy
end

local function hideBody(char, value)
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") or p:IsA("Decal") then p.LocalTransparencyModifier = value end
    end
end

local function rootLinks(char, root)
    local list = {}
    for _, d in ipairs(char:GetDescendants()) do
        local linked = false
        if d:IsA("JointInstance") or d:IsA("WeldConstraint") then
            linked = d.Part0 == root or d.Part1 == root
        elseif d:IsA("Constraint") then
            linked = (d.Attachment0 ~= nil and d.Attachment0.Parent == root)
                or (d.Attachment1 ~= nil and d.Attachment1.Parent == root)
        end
        if linked then table.insert(list, d) end
    end
    return list
end

local function detachBody(s)
    local char = s.root.Parent
    s.frozenParts = {}
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") and p ~= s.root then
            table.insert(s.frozenParts, { p = p, a = p.Anchored })
            p.Anchored = true
        end
    end
    s.rootLinks = rootLinks(char, s.root)
    for _, l in ipairs(s.rootLinks) do l.Enabled = false end
    s.frozen = true
    s.root.Anchored = false
    s.away = true
end

local function bringBody(s)
    if not s.away then return end
    s.away = false
    s.root.Anchored = true
    s.root.CFrame = s.startCF
    s.root.AssemblyLinearVelocity = Vector3.zero
    for _, l in ipairs(s.rootLinks or {}) do
        if l.Parent then l.Enabled = true end
    end
    for _, e in ipairs(s.frozenParts or {}) do
        if e.p.Parent then e.p.Anchored = e.a end
    end
    s.rootLinks, s.frozenParts, s.frozen = nil, nil, false
    hideBody(s.root.Parent, 0)
    if s.corpse then s.corpse:Destroy() s.corpse = nil end
end

local gui, startLink

local SOUL_FONT = Font.new("rbxasset://fonts/families/GrenzeGotisch.json", Enum.FontWeight.Bold)
local DARK = Color3.fromRGB(8, 10, 26)
local PALE = Color3.fromRGB(225, 248, 255)
local VIOLET = Color3.fromRGB(150, 110, 255)

local function grad(parent, colors, rot, spin)
    local g = Instance.new("UIGradient")
    local keys = {}
    for i, col in ipairs(colors) do keys[i] = ColorSequenceKeypoint.new((i - 1) / (#colors - 1), col) end
    g.Color, g.Rotation = ColorSequence.new(keys), rot or 90
    g.Parent = parent
    if spin then
        TweenService:Create(g, TweenInfo.new(spin, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), { Rotation = g.Rotation + 360 }):Play()
    end
    return g
end

local function shape(parent, x, y, w, h, color, rot, round)
    local f = Instance.new("Frame")
    f.AnchorPoint = Vector2.new(0.5, 0.5)
    f.Position, f.Size = UDim2.fromScale(x / 32, y / 32), UDim2.fromScale(w / 32, h / 32)
    f.BackgroundColor3, f.BorderSizePixel, f.Rotation = color, 0, rot or 0
    f.Parent = parent
    if round then Instance.new("UICorner", f).CornerRadius = UDim.new(round, 0) end
    return f
end

local function ring(parent, x, y, w, h, color, thick)
    local f = shape(parent, x, y, w, h, color, 0, 1)
    f.BackgroundTransparency = 1
    local st = Instance.new("UIStroke", f)
    st.Color, st.Thickness = color, thick
    return f, st
end

local ICONS = {
    ghost = function(f)
        shape(f, 16, 14, 20, 22, PALE, 0, 0.5)
        shape(f, 16, 20, 20, 12, PALE)
        for _, x in ipairs({ 9, 16, 23 }) do shape(f, x, 26, 6, 7, PALE, 0, 1) end
        shape(f, 12, 13, 4, 6, DARK, 0, 1)
        shape(f, 20, 13, 4, 6, DARK, 0, 1)
        shape(f, 16, 20, 4, 4, DARK, 0, 1)
    end,
    eye = function(f)
        ring(f, 16, 16, 28, 17, PALE, 2)
        shape(f, 16, 16, 13, 13, CONFIG.Cor, 0, 1)
        shape(f, 16, 16, 6, 10, DARK, 0, 1)
        shape(f, 18, 13, 4, 4, Color3.new(1, 1, 1), 0, 1)
        for i = -1, 1 do shape(f, 16 + i * 9, 4 + math.abs(i) * 2, 2, 5, PALE, i * 30, 1) end
    end,
    bolt = function(f)
        shape(f, 18, 9, 7, 18, PALE, 32, 0.3)
        shape(f, 16, 16, 16, 5, PALE, -8, 0.3)
        shape(f, 14, 23, 6, 17, CONFIG.Cor, 32, 0.5)
    end,
    back = function(f)
        ring(f, 16, 18, 20, 20, PALE, 3)
        shape(f, 8, 11, 12, 12, DARK)
        shape(f, 13, 8, 11, 3, PALE, -35, 1)
        shape(f, 13, 12, 11, 3, PALE, 35, 1)
    end,
    exit = function(f)
        shape(f, 16, 16, 5, 28, PALE, 45, 1)
        shape(f, 16, 16, 5, 28, CONFIG.Cor, -45, 1)
        shape(f, 16, 16, 8, 8, Color3.new(1, 1, 1), 45)
    end,
    link = function(f)
        ring(f, 11, 21, 14, 14, PALE, 3)
        ring(f, 21, 11, 14, 14, CONFIG.Cor, 3)
        shape(f, 16, 16, 12, 3, Color3.new(1, 1, 1), -45, 1)
    end,
    skull = function(f)
        shape(f, 16, 13, 24, 21, PALE, 0, 0.5)
        shape(f, 16, 24, 14, 10, PALE, 0, 0.25)
        shape(f, 11, 14, 7, 8, DARK, 0, 1)
        shape(f, 21, 14, 7, 8, DARK, 0, 1)
        shape(f, 16, 20, 4, 4, DARK, 45)
        for _, x in ipairs({ 13, 19 }) do shape(f, x, 27, 2, 5, DARK) end
    end,
}

local function iconFor(text)
    for _, m in ipairs({ { "PERDIDO", "skull" }, { "RECONECTAR", "link" }, { "SPRINT", "bolt" },
        { "SAIR", "exit" }, { "POSSUIR", "eye" }, { "ALVO", "eye" }, { "VIS", "eye" }, { "VOLT", "back" } }) do
        if text:find(m[1], 1, true) then return m[2] end
    end
    return "ghost"
end

local function label(parent, pos, size, maxSize)
    local t = Instance.new("TextLabel")
    t.BackgroundTransparency, t.Position, t.Size = 1, pos, size
    t.FontFace, t.TextColor3, t.TextScaled = SOUL_FONT, Color3.new(1, 1, 1), true
    t.Parent = parent
    Instance.new("UITextSizeConstraint", t).MaxTextSize = maxSize
    local st = Instance.new("UIStroke", t)
    st.Color, st.Transparency, st.Thickness = VIOLET, 0.35, 1
    return t
end

local function icon(parent, pos, px)
    local f = Instance.new("Frame")
    f.AnchorPoint, f.Position, f.Size = Vector2.new(0.5, 0.5), pos, UDim2.fromOffset(px, px)
    f.BackgroundTransparency = 1
    f.Parent = parent
    return f
end

local function makeButton(text, size, pos)
    local b = Instance.new("TextButton")
    b.Text, b.Size, b.Position = text, size, pos
    b.TextTransparency, b.AutoButtonColor = 1, false
    b.BackgroundColor3, b.BackgroundTransparency = Color3.new(1, 1, 1), 0.08
    b.Parent = gui
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 18)
    local bg = grad(b, { Color3.fromRGB(38, 50, 102), Color3.fromRGB(20, 18, 56), DARK }, 70)
    bg.Name = "Fundo"
    local st = Instance.new("UIStroke", b)
    st.Color, st.Thickness = Color3.new(1, 1, 1), 2.5
    st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    grad(st, { CONFIG.Cor, VIOLET, DARK, CONFIG.Cor }, 0, 4)

    local halo = shape(b, 0, 0, 0, 0, CONFIG.Cor, 0, 1)
    halo.Position, halo.Size = UDim2.new(0, 27, 0.5, 0), UDim2.fromOffset(36, 36)
    halo.BackgroundTransparency = 0.82
    TweenService:Create(halo, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
        { Size = UDim2.fromOffset(44, 44), BackgroundTransparency = 0.93 }):Play()

    local pic = icon(b, UDim2.new(0, 27, 0.5, 0), 28)
    local name = label(b, UDim2.new(0, 50, 0, 6), UDim2.new(1, -56, 1, -12), 21)
    local current
    local function refresh()
        name.Text = b.Text:gsub("^[^%a]+", "")
        local kind = iconFor(b.Text)
        if kind ~= current then
            current = kind
            pic:ClearAllChildren()
            ICONS[kind](pic)
        end
    end
    b:GetPropertyChangedSignal("Text"):Connect(refresh)
    refresh()

    local scale = Instance.new("UIScale", b)
    local function press(v) TweenService:Create(scale, TweenInfo.new(0.12, Enum.EasingStyle.Back), { Scale = v }):Play() end
    b.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then press(0.92) end
    end)
    b.InputEnded:Connect(function() press(1) end)
    return b
end


local function release(quiet)
    local s = S
    if not s or not s.target then return end
    local relink = not quiet and state == "possuindo"
    local t = s.target
    local r = t.root
    if s.netConn then s.netConn:Disconnect() s.netConn = nil end
    if dbg then dbg.Visible = false end
    bringBody(s)
    if t.current then t.current:Stop() end
    if t.newAnimator then t.newAnimator:Destroy() end
    for _, p in ipairs(t.unanchored or {}) do
        if p.Parent then p.Anchored = true end
    end
    if t.hum.Parent and not t.isPlayer then
        t.hum:Move(Vector3.zero)
        t.hum.WalkSpeed = t.speed
        pcall(function()
            t.hum.UseJumpPower, t.hum.JumpPower = t.ujp, t.jp
            t.hum.JumpHeight, t.hum.AutoRotate = t.jh, t.ar
        end)
    end
    if r.Parent then
        if not t.isPlayer then r.Anchored = t.anchored end
        s.pos = r.Position + Vector3.new(0, 4, 0)
    end
    clearOverlays(s)
    if s.mark then setMark(s, nil) end
    s.target = nil
    s.vel = Vector3.new(0, 12, 0)
    s.soul.Parent = workspace
    if s.beam then s.beam.Enabled = not relink end
    if not relink and not quiet and s.cordAtt and s.cordAtt.Parent then
        for _ = 1, 3 do lightning(s.cordAtt.WorldPosition, s.pos, 0.3, 0.35) end
        flash(0.3)
    end
    workspace.CurrentCamera.CameraSubject = s.camPart
    btnPoss.Text = "👁 POSSUIR"
    state = "ghost"
    burst(s.pos, 30, 8)
    shockwave(s.pos, 8)

    if relink then startLink(s) end
end

local function scanTarget(model, root)
    local total, anch = 0, {}
    local okc, parts = pcall(function() return root:GetConnectedParts(true) end)
    for _, p in ipairs(okc and parts or {root}) do
        total += 1
        if p.Anchored and #anch < 3 then table.insert(anch, p.Name) end
    end
    local sc = {}
    for _, d in ipairs(model:GetDescendants()) do
        if (d:IsA("Script") or d:IsA("LocalScript")) and #sc < 3 then
            table.insert(sc, d.Name .. ((d.Disabled) and "(off)" or ""))
        end
    end
    local aboveAnch = false
    local m = model.Parent
    while m and m ~= workspace do
        if m:IsA("BasePart") then aboveAnch = true end
        m = m.Parent
    end
    return string.format("montagem: %d partes\nancoradas: %s\nscripts: %s\nmodelo dentro de part: %s",
        total, #anch > 0 and table.concat(anch, ",") or "nenhuma",
        #sc > 0 and table.concat(sc, ",") or "nenhum", tostring(aboveAnch))
end

local btnView

local function endView(s)
    local v = s and s.view
    if not v then return end
    s.view = nil
    for _, part in ipairs(v.hidden) do
        if part.Parent then part.LocalTransparencyModifier = 0 end
    end
    v.ui:Destroy()
    s.soul.Parent = workspace
    local cam = workspace.CurrentCamera
    if cam then
        cam.CameraType = Enum.CameraType.Custom
        cam.CameraSubject = s.camPart
        cam.FieldOfView = s.fov
    end
    btnView.Text = "VISÃO"
    flash(0.4)
end

local function blink(v)
    for _, lid in ipairs(v.lids) do
        lid.Size = UDim2.fromScale(1, 0.52)
        TweenService:Create(lid, TweenInfo.new(0.55, Enum.EasingStyle.Sine), { Size = UDim2.fromScale(1, 0) }):Play()
    end
end

local function toggleView()
    local s = S
    if not s or state ~= "ghost" then return end
    if s.view then endView(s) return end
    local hum = findTarget(s)
    local head = hum and hum.Parent:FindFirstChild("Head")
    if not head then return end

    local ui = Instance.new("ScreenGui")
    ui.Name = "GhostViewGUI"
    ui.ResetOnSpawn = false
    ui.IgnoreGuiInset = true
    ui.DisplayOrder = 1
    pcall(function() ui.ScreenInsets = Enum.ScreenInsets.None end)
    pcall(function() ui.SafeAreaCompatibility = Enum.SafeAreaCompatibility.None end)
    ui.Parent = gui.Parent

    local function panel(anchor, pos, size, color)
        local f = Instance.new("Frame")
        f.AnchorPoint, f.Position, f.Size = anchor, pos, size
        f.BackgroundColor3, f.BorderSizePixel = color, 0
        f.Parent = ui
        return f
    end

    for _, e in ipairs({ { 0, 0, 0 }, { 1, 0, 180 }, { 0, 0, 90 }, { 0, 1, -90 } }) do
        local side = e[3] == 0 or e[3] == 180
        local f = panel(Vector2.new(e[1], e[2]), UDim2.fromScale(e[1], e[2]),
            side and UDim2.fromScale(0.22, 1) or UDim2.fromScale(1, 0.22), DARK)
        local g = Instance.new("UIGradient")
        g.Rotation = e[3]
        g.Transparency = NumberSequence.new(0.1, 1)
        g.Parent = f
    end

    local lids = {
        panel(Vector2.new(0, 0), UDim2.fromScale(0, 0), UDim2.fromScale(1, 0), Color3.new()),
        panel(Vector2.new(0, 1), UDim2.fromScale(0, 1), UDim2.fromScale(1, 0), Color3.new()),
    }
    label(ui, UDim2.new(0.5, -150, 0.08, 0), UDim2.fromOffset(300, 34), 30).Text = "Olhos de " .. hum.Parent.Name

    s.view = { hum = hum, head = head, ui = ui, lids = lids, hidden = {}, cf = head.CFrame, t = 0, nextBlink = 4 }
    for _, d in ipairs(hum.Parent:GetDescendants()) do
        if d:IsA("BasePart") and (d == head or d:FindFirstAncestorOfClass("Accessory")) then
            table.insert(s.view.hidden, d)
        end
    end
    if s.mark then setMark(s, nil) end
    s.soul.Parent = nil
    s.vel = Vector3.zero
    btnView.Text = "SAIR DA VISÃO"
    blink(s.view)
    flash(0.6)
end

local function viewFrame(s, dt)
    local v = s.view
    if not (v.head.Parent and v.hum.Parent) or v.hum.Health <= 0 then endView(s) return end
    local cam = workspace.CurrentCamera
    v.t += dt
    for _, part in ipairs(v.hidden) do part.LocalTransparencyModifier = 1 end
    v.cf = v.cf:Lerp(v.head.CFrame, 1 - math.exp(-14 * dt))
    cam.CameraType = Enum.CameraType.Scriptable
    cam.CFrame = v.cf * CFrame.new(0, 0.15, -0.35)
    cam.FieldOfView = smooth(cam.FieldOfView, 82 + math.sin(v.t * 2.4) * 1.5, 6, dt)
    if v.t >= v.nextBlink then
        v.nextBlink = v.t + 3 + math.random() * 4
        blink(v)
    end
end

local function possess()
    if state == "possuindo" or state == "entrando" then release() return end
    if state ~= "ghost" then return end
    local s = S
    endView(s)
    local h = findTarget(s)
    if not h then return end
    barrierFx(s, 0, 1)
    local r = h.RootPart or h.Parent.PrimaryPart
    local plr = Players:GetPlayerFromCharacter(h.Parent)
    s.target = { hum = h, model = h.Parent, root = r, speed = h.WalkSpeed, anchored = r.Anchored,
        jp = h.JumpPower, jh = h.JumpHeight, ujp = h.UseJumpPower, ar = h.AutoRotate,
        diag = scanTarget(h.Parent, r),
        isPlayer = plr ~= nil, name = plr and plr.DisplayName or h.Parent.Name }
    s.enterT, s.enterCF = 0, s.soulRoot.CFrame
    s.enterRing, s.enterHidden, s.enterBolt, s.enterWave = false, false, 0, 0
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    rp.FilterDescendantsInstances = { h.Parent, s.soul, player.Character }
    rp.RespectCanCollide = true
    local hit = workspace:Raycast(r.Position, Vector3.new(0, -30, 0), rp)
    s.enterGround = hit and hit.Position or (r.Position - Vector3.new(0, 3, 0))
    s.overlays = makeOverlays(h.Parent)
    btnPoss.Text = "✖ SAIR"
    state = "entrando"
end

local function startNet(s, t)
    if s.netConn then s.netConn:Disconnect() end
    t.hum.AutoRotate = true
    local jumpOk = (t.hum.UseJumpPower and t.hum.JumpPower or t.hum.JumpHeight) > 0
    if not jumpOk then
        t.hum.UseJumpPower = true
        t.hum.JumpPower = 50
    end
    s.netConn = RunService.Heartbeat:Connect(function()
        if sethiddenproperty then
            pcall(sethiddenproperty, player, "SimulationRadius", CONFIG.RaioSimulacao)
            pcall(sethiddenproperty, player, "MaximumSimulationRadius", CONFIG.RaioSimulacao)
        end
    end)
end

local function updatePossession(s, hum, dt)
    local t = s.target
    if not (t.model.Parent and t.root.Parent and t.hum.Health > 0) then release() return end

    if state == "entrando" then
        s.enterT = math.min(s.enterT + dt / CONFIG.TempoPossuir, 1)
        local e = s.enterT
        local g = Vector3.new(t.root.Position.X, s.enterGround.Y, t.root.Position.Z)
        local function ease(x) x = math.clamp(x, 0, 1) return x * x * (3 - 2 * x) end

        if e < 0.46 then
            local pos, rot
            if e < 0.22 then
                local p = ease(e / 0.22)
                pos = s.enterCF.Position:Lerp(g + Vector3.new(0, 5, 0), p)
                pos += Vector3.new(math.sin(s.clock * 6), math.cos(s.clock * 4.5) * 0.5, math.cos(s.clock * 6)) * 0.6 * (1 - p)
                rot = s.enterCF.Rotation:Lerp(CFrame.Angles(math.pi, 0, 0), p)
            else
                local p = (e - 0.22) / 0.24
                pos = g + Vector3.new(0, 5 - 14 * p * p, 0)
                rot = CFrame.Angles(math.pi, s.clock * 14 * p, 0)
                if p > 0.38 and not s.enterRing then
                    s.enterRing = true
                    shockwave(g + Vector3.new(0, 0.2, 0), 9)
                    burst(g + Vector3.new(0, 0.5, 0), 30, 8)
                    flash(0.5)
                end
                s.enterBolt -= dt
                if s.enterBolt <= 0 then
                    s.enterBolt = 0.07
                    lightning(g + Vector3.new(0, 0.3, 0), pos + randomDir() * 2, 0.18, 0.25)
                end
            end
            s.soulRoot.CFrame = CFrame.new(pos) * rot
            flail(s, 0.4 + e)
        else
            if not s.enterHidden then
                s.enterHidden = true
                s.soul.Parent = nil
                burst(g + Vector3.new(0, 0.5, 0), 22, 6)
            end
            local p = (e - 0.46) / 0.54
            local n = #s.overlays
            local front = math.ceil(math.clamp(p / 0.85, 0, 1) * n)
            local now = os.clock()
            for i, o in ipairs(s.overlays) do
                o.copy.CFrame = o.part.CFrame
                if i <= front then
                    if not o.at then
                        o.at = now
                        lightning(g + Vector3.new(0, 0.3, 0), o.part.Position, 0.22, 0.3)
                        if i % 3 == 0 then burst(o.part.Position, 6, 3) end
                    end
                    local age = now - o.at
                    o.copy.Transparency = 0.05 + 0.4 * math.min(age / 0.45, 1)
                    o.copy.Color = WHITE:Lerp(CONFIG.Cor, math.min(age / 0.6, 1))
                else
                    o.copy.Transparency = 1
                end
            end
            s.enterWave -= dt
            if front > 0 and front < n and s.enterWave <= 0 then
                s.enterWave = 0.22
                local fp = s.overlays[front].part.Position
                shockwave(Vector3.new(t.root.Position.X, fp.Y, t.root.Position.Z), 3.5)
            end
        end

        local focus = t.root.CFrame + Vector3.new(0, 1.5, 0)
        s.camPart.CFrame = s.camPart.CFrame:Lerp(focus, 1 - math.exp(-6 * dt))
        if e > 0.46 then s.camPart.CFrame += randomDir() * 0.15 * (1 - e) end
        if s.enterT >= 1 then
            state = "possuindo"
            clearOverlays(s)
            breakCord(s)
            s.lieGoal = 1
            setMark(s, t.model)
            t.unanchored = {}
            if not t.isPlayer then
                startNet(s, t)
                for _, p in ipairs(t.model:GetDescendants()) do
                    if p:IsA("BasePart") and p.Anchored then
                        p.Anchored = false
                        table.insert(t.unanchored, p)
                    end
                end
                t.hum.PlatformStand, t.hum.Sit = false, false
                t.hum:ChangeState(Enum.HumanoidStateType.GettingUp)
                startAnims(t)
            end
            s.since = 0
            workspace.CurrentCamera.CameraSubject = t.hum
        end
    elseif t.isPlayer then
        s.pos = t.root.Position
        btnPoss.Text = "✖ SAIR"
        if dbg then
            dbg.Visible = true
            dbg.Text = string.format("👁 habitando\n%s\nvida: %.0f / %.0f\n(somente visual,\nsem controle)",
                t.name, t.hum.Health, t.hum.MaxHealth)
        end
    else
        local fast = sprintOn or UIS:IsKeyDown(Enum.KeyCode.LeftShift)
        t.hum.WalkSpeed = math.max(t.speed, 16) * (fast and 2 or 1)
        local md = hum.MoveDirection
        local off = t.root.Position - s.startCF.Position
        local lim = CONFIG.DistanciaMax
        local dist = off.Magnitude
        if dist >= lim then
            local n = off / dist
            local out = md:Dot(n)
            if out > 0 then md = md - n * out end
            md = Vector3.new(md.X, 0, md.Z)
            if os.clock() - (s.patchAt or 0) > 0.4 then
                s.patchAt = os.clock()
                barrierPatch(s.startCF.Position + n * lim, -n)
            end
            if dist > lim + 12 then release() return end
        end
        t.hum:Move(md, false)
        if s.wantJump then
            s.wantJump = false
            t.hum.Jump = true
            local st = t.hum:GetState()
            if st ~= Enum.HumanoidStateType.Jumping and st ~= Enum.HumanoidStateType.Freefall then
                t.hum:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end
        s.pos = t.root.Position

        local state3 = t.hum:GetState()
        local air = state3 == Enum.HumanoidStateType.Jumping or state3 == Enum.HumanoidStateType.Freefall
        local walking = hum.MoveDirection.Magnitude > 0.1
        playAnim(t, air and "jump" or walking and (fast and "run" or "walk") or "idle")

        s.since += dt
        if CONFIG.SeguirNPC and not s.away and s.since > 0.9 then
            detachBody(s)
        end
        if s.away then
            s.root.CFrame = t.root.CFrame * CFrame.new(CONFIG.RootOffset)
            s.root.AssemblyLinearVelocity = Vector3.zero
            s.root.AssemblyAngularVelocity = Vector3.zero
            s.root.CanCollide = false
            for _, e in ipairs(s.frozenParts or {}) do
                if e.p.Parent then e.p.CanCollide = false end
            end
        end

        local own
        if isnetworkowner then
            local okOwn, r = pcall(isnetworkowner, t.root)
            if okOwn then own = r end
        end
        s.ownState = own
        btnPoss.Text = own == true and "✖ SAIR" or (own == nil and "✖ SAIR (?)" or "✖ SAIR (sem posse)")
        if dbg then
            dbg.Visible = true
            dbg.Text = string.format("posse: %s\nancorado(orig): %s\nWalkSpeed: %.0f\nMove: %.1f\nestado: %s\nvel: %.0f\n%s",
                tostring(own), tostring(t.anchored), t.hum.WalkSpeed, t.hum.MoveDirection.Magnitude,
                tostring(t.hum:GetState()):gsub("Enum.HumanoidStateType.", ""), t.root.AssemblyLinearVelocity.Magnitude, t.diag or "")
        end
    end
end

local function endLink(s)
    local g = s.link
    if not g then return end
    s.link = nil
    for _, c in ipairs(g.conns) do c:Disconnect() end
    g.folder:Destroy()
    g.ui:Destroy()
    local cam = workspace.CurrentCamera
    if cam then
        cam.CameraType = Enum.CameraType.Custom
        cam.FieldOfView = s.fov
    end
end

local function cleanup()
    if S and S.target then release(true) end
    RunService:UnbindFromRenderStep(BIND)
    local s = S
    if s then endLink(s) end
    if s then endView(s) end
    btnView.Visible = false
    S, state = nil, "off"
    sprintOn = false
    if btnSprint then btnSprint.Visible = false end
    if btnPoss then btnPoss.Visible = false end
    if s and s.mark then s.mark:Destroy() end
    if btnMain then btnMain.Text = "👻 GHOST" end
    if not s then return end

    if s.animate and s.animate.Parent and not s.dead then s.animate.Disabled = false end
    if s.fov and workspace.CurrentCamera then workspace.CurrentCamera.FieldOfView = s.fov end
    if s.stepped then s.stepped:Disconnect() end
    for _, obj in ipairs({ s.soul, s.camPart, s.cordAtt, s.color, s.barrier }) do
        if obj then obj:Destroy() end
    end
    if s.root and s.root.Parent and not s.dead then s.root.Anchored = s.wasAnchored end
    for _, j in pairs(s.bodyJoints) do
        if j.obj.Parent and not s.dead then j.obj.Transform = CFrame.identity end
    end
    local cam = workspace.CurrentCamera
    local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if cam and hum then cam.CameraSubject = hum end
end

local function shakeCam(s, focus, dt)
    s.shake = smooth(s.shake, 0, 4, dt)
    s.camPart.CFrame = CFrame.new(focus + Vector3.new(0, 1.5, 0) + randomDir() * s.shake)
end

local function returnFrame(s, dt)
    local cam = workspace.CurrentCamera
    local chest = s.root.Position - Vector3.new(0, (s.height - 0.8) * s.lie, 0)
    s.t += dt
    local t = s.t

    if t < 2.35 then
        local cf
        s.bolt = (s.bolt or 0) - dt

        if t < 0.6 then
            s.shake = 0.15 + t * 0.6
            cf = s.fromCF + randomDir() * t * 0.8
            if t > 0.35 then s.beam.Enabled = true end
            if s.bolt <= 0 then
                s.bolt = 0.09
                lightning(chest, cf.Position, 0.18, 0.2)
            end
            flail(s, t / 0.6)
        elseif t < 2.0 then
            local p = (t - 0.6) / 1.4
            local off = s.fromCF.Position - chest
            local radius = math.sqrt(off.X ^ 2 + off.Z ^ 2)
            local k = math.min(p * 2.5, 1)
            radius += (5 * (1 - p * 0.6) - radius) * k
            local angle = math.atan2(off.Z, off.X) + p * p * math.pi * 7 + p * 3
            local pos = chest + Vector3.new(math.cos(angle) * radius, off.Y + (14 - off.Y) * p, math.sin(angle) * radius)
            cf = CFrame.new(pos) * CFrame.Angles(s.clock * 9, s.clock * 13, s.clock * 5)
            s.shake = 0.25 + p * 0.5
            flail(s, 1)
            cam.FieldOfView = smooth(cam.FieldOfView, s.fov + 35 * p, 8, dt)
            if s.bolt <= 0 then
                s.bolt = 0.16
                lightning(chest, pos, 0.12, 0.18)
                shockwave(chest, 3 + p * 4)
            end
        else
            s.dive = s.dive or s.soulRoot.Position
            local p = (t - 2.0) / 0.35
            local pos = s.dive:Lerp(chest, p ^ 3)
            cf = CFrame.new(pos) * CFrame.Angles(math.pi, s.clock * 25, 0)
            flail(s, 0.2)
        end

        s.soulRoot.CFrame = cf
        if not s.trails and t > 0.6 then
            s.trails = true
            soulTrails(s.soul)
        end
        shakeCam(s, chest:Lerp(cf.Position, t < 0.6 and 1 or 0.4), dt)
        return
    end

    if not s.hit then
        s.hit = true
        s.soul.Parent = nil
        s.shake, s.convulse, s.lieGoal = 1.4, 1, 0
        flash(1)
        shockwave(chest, 26)
        burst(chest, 60, 18)
        for _ = 1, 8 do lightning(chest, chest + randomDir() * 12, 0.5, 0.6) end
        cam.FieldOfView = s.fov - 20
        TweenService:Create(s.color, TweenInfo.new(1), {
            TintColor = Color3.new(1, 1, 1), Saturation = 0, Contrast = 0,
        }):Play()
    end
    s.convulse = math.max(s.convulse - dt / 0.8, 0)
    cam.FieldOfView = smooth(cam.FieldOfView, s.fov, 5, dt)
    if t > 3.1 then s.getUp = true end
    shakeCam(s, s.root.Position:Lerp(chest, 0.5), dt)
    if t > 3.8 then cleanup() end
end

local function makeRope(folder, from, to, color)
    local rope = { pts = {}, old = {}, atts = {} }
    local n = 14
    rope.len = (to - from).Magnitude / (n - 1) * 1.08
    local base = Instance.new("Part")
    base.Anchored, base.CanCollide, base.CanQuery, base.CanTouch = true, false, false, false
    base.Transparency, base.Size, base.CFrame = 1, Vector3.one * 0.1, CFrame.new()
    base.Parent = folder
    for i = 1, n do
        local pos = from:Lerp(to, (i - 1) / (n - 1))
        rope.pts[i], rope.old[i] = pos, pos
        local at = Instance.new("Attachment")
        at.Position = pos
        at.Parent = base
        rope.atts[i] = at
        if i > 1 then
            local bm = Instance.new("Beam")
            bm.Attachment0, bm.Attachment1 = rope.atts[i - 1], at
            bm.Color = ColorSequence.new(color)
            bm.LightEmission, bm.FaceCamera = 1, true
            bm.Width0 = 0.45 - 0.25 * (i - 2) / n
            bm.Width1 = 0.45 - 0.25 * (i - 1) / n
            bm.Transparency = NumberSequence.new(0.1)
            bm.Parent = base
        end
    end
    return rope
end

local function simRope(rope, from, tip, wind, dt)
    local pts, old, n = rope.pts, rope.old, #rope.pts
    for i = 2, n - 1 do
        local cur = pts[i]
        local sway = wind * math.sin(os.clock() * 3 + i * 0.55)
        pts[i] = cur + (cur - old[i]) * 0.94 + (Vector3.new(0, -9, 0) + sway) * dt * dt
        old[i] = cur
    end
    for _ = 1, 8 do
        pts[1], pts[n] = from, tip
        for i = 1, n - 1 do
            local d = pts[i + 1] - pts[i]
            local m = d.Magnitude
            if m > rope.len then
                local fix = d * ((m - rope.len) / m * 0.5)
                pts[i] += fix
                pts[i + 1] -= fix
            end
        end
    end
    pts[1], pts[n] = from, tip
    for i = 1, n do rope.atts[i].Position = pts[i] end
end

local function tryKnot(s)
    local g = s.link
    if not g or state ~= "reconectando" or g.t < g.intro or g.cool > 0 or g.done then return end
    g.cool = 0.45
    if math.abs(g.gap) <= g.window then
        g.hits += 1
        g.phase = math.pi / 2
        s.gasp = 1
        s.shake = 0.6
        burst(g.mid, 24, 7)
        shockwave(g.mid, 4 + g.hits * 2)
        flash(0.25 + g.hits * 0.15)
        if g.hits >= CONFIG.NosVinculo then g.done = 0 end
    else
        g.left -= 1.2
        g.recoil = 1
        s.shake = 0.9
        lightning(g.mid + Vector3.new(0, 2, 0), g.mid - Vector3.new(0, 2, 0), 0.3, 0.25)
    end
end

startLink = function(s)
    state = "reconectando"
    s.lieGoal = 1
    btnPoss.Visible, btnSprint.Visible = false, false
    sprintOn = false
    btnMain.Text = "🔗 RECONECTAR"

    local chest = s.cordAtt.WorldPosition
    local look = s.startCF.LookVector
    local side = Vector3.new(look.X, 0, look.Z).Unit
    local goal = chest + side * 9 + Vector3.new(0, 4.5, 0)

    local folder = Instance.new("Folder")
    folder.Parent = workspace

    local ui = Instance.new("Frame")
    ui.Size, ui.BackgroundTransparency = UDim2.fromScale(1, 1), 1
    ui.Parent = gui

    local function box(class, size, pos, color, parent)
        local o = Instance.new(class)
        o.AnchorPoint = Vector2.new(0.5, 0.5)
        o.Size, o.Position, o.BackgroundColor3, o.BorderSizePixel = size, pos, color, 0
        o.Parent = parent or ui
        Instance.new("UICorner", o).CornerRadius = UDim.new(1, 0)
        return o
    end

    local panel = box("Frame", UDim2.fromOffset(300, 74), UDim2.new(0.5, 0, 0.12, 6), Color3.new(1, 1, 1))
    panel.UICorner.CornerRadius = UDim.new(0, 20)
    panel.BackgroundTransparency = 0.12
    grad(panel, { Color3.fromRGB(36, 42, 92), DARK }, 90)
    local edge = Instance.new("UIStroke", panel)
    edge.Color, edge.Thickness = Color3.new(1, 1, 1), 2
    grad(edge, { CONFIG.Cor, VIOLET, DARK, CONFIG.Cor }, 0, 3)
    label(ui, UDim2.new(0.5, -140, 0.12, -74), UDim2.fromOffset(280, 36), 32).Text = "Vínculo da Alma"
    local info = label(ui, UDim2.new(0.5, -138, 0.12, -24), UDim2.fromOffset(276, 30), 22)
    local back = box("Frame", UDim2.fromOffset(260, 10), UDim2.new(0.5, 0, 0.12, 24), Color3.fromRGB(30, 30, 66))
    local bar = box("Frame", UDim2.fromScale(1, 1), UDim2.fromScale(0, 0.5), CONFIG.Cor, back)
    bar.AnchorPoint = Vector2.new(0, 0.5)
    grad(bar, { Color3.fromRGB(150, 130, 210), Color3.new(1, 1, 1) }, 0)
    local markA = box("Frame", UDim2.fromOffset(22, 22), UDim2.new(), Color3.new(1, 1, 1))
    local markB = box("Frame", UDim2.fromOffset(22, 22), UDim2.new(), CONFIG.Cor)
    for _, m in ipairs({ markA, markB }) do
        grad(m, { Color3.new(1, 1, 1), Color3.fromRGB(150, 140, 230) }, 45, 2)
        ring(m, 16, 16, 48, 48, CONFIG.Cor, 2)
        shape(m, 16, 16, 10, 10, Color3.new(1, 1, 1), 45)
    end
    local btn = box("TextButton", UDim2.fromOffset(130, 130), UDim2.fromScale(0.5, 0.78), Color3.fromRGB(40, 70, 110))
    btn.Text, btn.AutoButtonColor = "", false
    grad(btn, { Color3.new(1, 1, 1), Color3.fromRGB(80, 70, 140) }, 90)
    local rim = Instance.new("UIStroke", btn)
    rim.ApplyStrokeMode, rim.Color, rim.Thickness = Enum.ApplyStrokeMode.Border, Color3.new(1, 1, 1), 4
    grad(rim, { CONFIG.Cor, VIOLET, DARK, CONFIG.Cor }, 0, 2)
    local aura = ring(btn, 16, 16, 38, 38, VIOLET, 2)
    TweenService:Create(aura, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
        { Size = UDim2.fromScale(1.3, 1.3) }):Play()
    ICONS.link(icon(btn, UDim2.fromScale(0.5, 0.38), 52))
    label(btn, UDim2.fromScale(0.1, 0.62), UDim2.fromScale(0.8, 0.28), 30).Text = "ATAR"

    s.link = {
        folder = folder, ui = ui, info = info, bar = bar, btn = btn, markA = markA, markB = markB,
        ropeA = makeRope(folder, chest, chest + side * 3, Color3.new(1, 1, 1)),
        ropeB = makeRope(folder, goal, goal - side * 3, CONFIG.Cor),
        chest = chest, side = side, goal = goal, from = s.soulRoot.CFrame,
        mid = chest:Lerp(goal, 0.5) + Vector3.new(0, 1, 0),
        t = 0, intro = 1.6, left = CONFIG.TempoVinculo, hits = 0, cool = 0, recoil = 0,
        phase = math.pi / 2, gap = 5, window = 1, beat = 0,
        conns = {},
    }
    table.insert(s.link.conns, btn.Activated:Connect(function() tryKnot(s) end))
    table.insert(s.link.conns, UIS.InputBegan:Connect(function(input, processed)
        if not processed and (input.KeyCode == Enum.KeyCode.E or input.KeyCode == Enum.KeyCode.Space) then tryKnot(s) end
    end))
end

local function linkFrame(s, dt)
    local g = s.link
    local cam = workspace.CurrentCamera
    g.t += dt
    g.cool = math.max(g.cool - dt, 0)
    g.recoil = math.max(g.recoil - dt * 1.6, 0)
    s.shake = smooth(s.shake, 0, 5, dt)

    local p = math.clamp(g.t / g.intro, 0, 1)
    local e = p * p * (3 - 2 * p)
    local hover = g.goal + Vector3.new(math.sin(s.clock * 1.7) * 0.5, math.sin(s.clock * 2.3) * 0.4, 0)
    local soulPos = g.from.Position:Lerp(hover, e) + Vector3.new(0, math.sin(p * math.pi) * 4, 0)
    s.soulRoot.CFrame = CFrame.lookAt(soulPos, Vector3.new(g.chest.X, soulPos.Y, g.chest.Z))
        * CFrame.Angles(math.rad(math.sin(s.clock * 2) * 6), 0, math.rad(math.sin(s.clock * 1.4) * 9))

    if g.t >= g.intro and not g.done then
        g.phase += dt * (2.1 + g.hits * 0.55)
        g.left -= dt
    end
    local weak = 1 - math.clamp(g.left / CONFIG.TempoVinculo, 0, 1)
    flail(s, 0.25 + g.recoil * 0.7)
    s.gasp = math.max((s.gasp or 0) - dt * 1.8, 0)
    s.reach = smooth(s.reach or 0, g.done and 1 or 0.35 + weak * 0.45, 3, dt)
    s.fit = math.max(weak * weak * 0.4, g.recoil * 0.55)
    local amp = 3.8 + g.recoil * 1.5
    g.gap = math.sin(g.phase) * amp
    if g.done then g.gap = 0 end
    local lift = Vector3.new(0, math.sin(g.phase * 0.5) * 0.8, 0)
    local tipA = g.mid - g.side * (g.gap / 2) + lift
    local tipB = g.mid + g.side * (g.gap / 2) + lift
    local wind = cam.CFrame.LookVector * 7 + Vector3.new(0, 3 + g.recoil * 30, 0)
    simRope(g.ropeA, s.cordAtt.WorldPosition, tipA, wind, dt)
    simRope(g.ropeB, soulPos, tipB, -wind, dt)

    local perp = g.side:Cross(Vector3.yAxis)
    local orbit = perp * (15 - g.hits) + g.side * math.sin(s.clock * 0.5) * 1.5 + Vector3.new(0, 2, 0)
    cam.CameraType = Enum.CameraType.Scriptable
    local want = CFrame.lookAt(g.mid + orbit, g.mid)
    cam.CFrame = cam.CFrame:Lerp(want, 1 - math.exp(-4 * dt)) * CFrame.new(randomDir() * s.shake * 0.4)
    cam.FieldOfView = smooth(cam.FieldOfView, s.fov - g.hits * 4, 4, dt)

    local ready = math.abs(g.gap) <= g.window and g.t >= g.intro
    local function place(mark, pos)
        local v = cam:WorldToViewportPoint(pos)
        mark.Position = UDim2.fromScale(v.X / cam.ViewportSize.X, v.Y / cam.ViewportSize.Y)
        mark.BackgroundTransparency = ready and 0 or 0.35
    end
    place(g.markA, tipA)
    place(g.markB, tipB)
    g.btn.BackgroundColor3 = ready and Color3.fromRGB(50, 200, 120) or Color3.fromRGB(40, 70, 110)

    local frac = math.clamp(g.left / CONFIG.TempoVinculo, 0, 1)
    g.bar.Size = UDim2.fromScale(frac, 1)
    g.bar.BackgroundColor3 = Color3.fromRGB(255, 70, 70):Lerp(CONFIG.Cor, frac)
    g.info.Text = string.format("TOQUE NA UNIÃO  %d/%d", g.hits, CONFIG.NosVinculo)
    s.color.Saturation = -0.45 - (1 - frac) * 0.4

    g.beat -= dt
    if g.beat <= 0 and not g.done then
        g.beat = 0.35 + frac * 0.8
        s.shake += (1 - frac) * 0.35
    end

    if g.done then
        g.done += dt
        if g.done > 0.9 then
            endLink(s)
            s.beam.Enabled = true
            for _ = 1, 4 do lightning(g.chest, soulPos, 0.3, 0.4) end
            shockwave(g.chest, 14)
            flash(0.8)
            s.color.Saturation = -0.45
            s.pos = soulPos
            s.vel = Vector3.zero
            s.camPart.CFrame = CFrame.new(soulPos + Vector3.new(0, 1.5, 0))
            state = "ghost"
            s.fit, s.reach, s.gasp = 0, 0, 0
            btnMain.Text = "↩ VOLTAR"
            btnSprint.Visible, btnPoss.Visible = true, true
        end
    elseif g.left <= 0 then
        for _, tip in ipairs({ tipA, tipB }) do
            burst(tip, 25, 9)
        end
        endLink(s)
        s.camPart.CFrame = CFrame.new(soulPos)
        s.beam.Enabled = false
        state = "morrendo"
        s.t, s.fromCF, s.hit = 0, s.soulRoot.CFrame, false
        btnMain.Text = "💀 VÍNCULO PERDIDO"
    end
end

local function dissolve(s, k)
    if not s.parts then
        s.parts = {}
        for _, p in ipairs(s.soul:GetDescendants()) do
            if p:IsA("BasePart") then table.insert(s.parts, { p = p, t = p.Transparency, d = math.random() * 0.45 }) end
        end
    end
    for _, e in ipairs(s.parts) do
        local f = math.clamp((k - e.d) / 0.55, 0, 1)
        e.p.Transparency = e.t + (1 - e.t) * f
        if f > 0 and f < 1 and math.random() < 0.08 then burst(e.p.Position, 3, 3) end
    end
end

local function deathFrame(s, hum, dt)
    local chest = s.root.Position - Vector3.new(0, (s.height - 0.8) * s.lie, 0)
    s.t += dt
    local t = s.t
    s.bolt = (s.bolt or 0) - dt

    s.reach = smooth(s.reach or 0, 0, 2, dt)
    s.gasp = math.max((s.gasp or 0) - dt * 1.5, 0)
    if t < 3 then
        s.fit = 0.35 + 0.65 * t / 3
        dissolve(s, t / 3)
        local pos = s.fromCF.Position:Lerp(chest + Vector3.new(0, 5, 0), math.min(t / 2.4, 1))
        s.soulRoot.CFrame = CFrame.new(pos + randomDir() * t * 0.25) * CFrame.Angles(math.rad(-25 * math.min(t, 1) + math.sin(s.clock * 3) * 12), s.clock * 1.5, math.rad(math.sin(s.clock * 2.2) * 18))
        flail(s, 1)
        s.beam.Enabled = false
        s.shake = 0.1 + t * 0.2
        s.color.Saturation = -0.45 - 0.55 * math.min(t / 3, 1)
        s.color.TintColor = Color3.fromRGB(170, 205, 255):Lerp(Color3.fromRGB(255, 120, 120), t / 3)
        if s.bolt <= 0 then
            s.bolt = 0.12
            lightning(chest, pos, 0.2, 0.2)
        end
        shakeCam(s, pos, dt)
        return
    end

    if not s.hit then
        s.hit = true
        local pos = s.soulRoot.Position
        s.soul.Parent = nil
        burst(pos, 70, 20)
        shockwave(pos, 20)
        flash(0.9)
        s.shake = 2
        s.gasp = 1
    end
    if t < 4.6 then
        s.fit = 1.25
    elseif t < 5.8 then
        local fade = 1 - (t - 4.6) / 1.2
        s.fit = fade * fade * (math.sin(t * 9) > 0.2 and 1 or 0.15)
    else
        s.fit = 0
    end
    if not s.last and t > 5.9 then
        s.last, s.gasp = true, 0.5
    end
    s.camPart.CFrame = s.camPart.CFrame:Lerp(CFrame.new(chest + Vector3.new(0, 1, 0) + randomDir() * s.fit * 0.25), 1 - math.exp(-5 * dt))
    local cam = workspace.CurrentCamera
    cam.FieldOfView = smooth(cam.FieldOfView, s.fov - 22 * math.clamp((t - 3) / 3, 0, 1), 3, dt)
    if t > 7 then
        s.dead = true
        hum.BreakJointsOnDeath = false
        cleanup()
        hum.Health = 0
        hum:ChangeState(Enum.HumanoidStateType.Dead)
    end
end

local function activate()
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not (hum and root) or hum.Health <= 0 or hum.Sit then return end
    if hum.FloorMaterial == Enum.Material.Air then return end

    local bodyTorso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or root
    local soul, soulRoot, soulTorso = makeSoul(char)
    local r15 = hum.RigType == Enum.HumanoidRigType.R15
    local shin = char:FindFirstChild("LeftLowerLeg")

    S = {
        soul = soul, soulRoot = soulRoot, root = root,
        wasAnchored = root.Anchored,
        bodyJoints = getJoints(char),
        soulJoints = getJoints(soul),
        startCF = root.CFrame,
        pos = root.Position,
        look = root.CFrame.LookVector,
        vel = Vector3.zero,
        t = 0, clock = 0, bodyAlpha = 0,
        lie = 0, lieGoal = 0, lift = 0, convulse = 0, shake = 0,
        height = r15 and (hum.HipHeight + root.Size.Y / 2) or 3,
        yaw = math.atan2(-root.CFrame.LookVector.X, -root.CFrame.LookVector.Z),
        pitch = 0, roll = 0, move = 0, boost = 0,
        fov = workspace.CurrentCamera.FieldOfView,
    }
    state = "saindo"
    local animate = char:FindFirstChild("Animate")
    if animate and animate:IsA("LocalScript") and not animate.Disabled then
        S.animate = animate
        animate.Disabled = true
    end
    for _, j in pairs(S.soulJoints) do j.obj.Transform = CFrame.identity end
    btnMain.Text = "⏳ SAINDO..."
    root.AssemblyLinearVelocity = Vector3.zero
    root.Anchored = true

    S.cordAtt, S.beam = makeCord(bodyTorso, soulTorso, soul)

    local camPart = Instance.new("Part")
    camPart.Anchored, camPart.CanCollide, camPart.CanQuery = true, false, false
    camPart.Transparency, camPart.Size = 1, Vector3.one
    camPart.CFrame = root.CFrame + Vector3.new(0, 1.5, 0)
    camPart.Parent = workspace
    S.camPart = camPart
    workspace.CurrentCamera.CameraSubject = camPart

    local barrier = Instance.new("Part")
    barrier.Anchored, barrier.CanCollide, barrier.CanQuery, barrier.CanTouch = true, false, false, false
    barrier.Transparency, barrier.Size = 1, Vector3.one
    barrier.CFrame = CFrame.new(root.Position)
    barrier.Parent = workspace
    local dome = Instance.new("SphereHandleAdornment")
    dome.Adornee = barrier
    dome.Radius = CONFIG.DistanciaMax
    dome.Color3 = CONFIG.CorBarreira
    dome.Transparency = 1
    dome.ZIndex = 1
    dome.AlwaysOnTop = false
    dome.Parent = barrier
    S.barrier, S.dome = barrier, dome

    local color = Instance.new("ColorCorrectionEffect")
    color.Parent = Lighting
    S.color = color
    TweenService:Create(color, TweenInfo.new(CONFIG.TempoSair), {
        TintColor = Color3.fromRGB(170, 205, 255), Saturation = -0.45, Contrast = 0.12,
    }):Play()

    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    rp.FilterDescendantsInstances = { char, soul }
    rp.RespectCanCollide = true
    local hit = workspace:Raycast(root.Position, Vector3.new(0, -20, 0), rp)
    local groundY = hit and hit.Position.Y or root.Position.Y - S.height

    local function lowestY()
        local low = math.huge
        for _, p in ipairs(char:GetChildren()) do
            if p:IsA("BasePart") and p ~= root then
                local cf, sz = p.CFrame, p.Size
                local half = (math.abs(cf.RightVector.Y) * sz.X + math.abs(cf.UpVector.Y) * sz.Y
                    + math.abs(cf.LookVector.Y) * sz.Z) / 2
                low = math.min(low, p.Position.Y - half)
            end
        end
        return low
    end

    local function easeIO(x) x = math.clamp(x, 0, 1) return x * x * (3 - 2 * x) end
    local function backOut(x)
        x = math.clamp(x, 0, 1)
        return 1 + 2.4 * (x - 1) ^ 3 + 1.4 * (x - 1) ^ 2
    end

    S.stepped = RunService.Stepped:Connect(function(_, dt)
        local s = S
        if not s then return end
        local clk = os.clock()
        local animator = hum:FindFirstChildOfClass("Animator")
        if animator then
            for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do tr:Stop(0) end
        end
        if not s.frozen then
            for _, joint in pairs(s.bodyJoints) do joint.obj.Transform = CFrame.identity end
        end
        s.bodyAlpha = math.clamp(s.bodyAlpha + (s.getUp and -dt / 0.7 or dt / 1.3), 0, 1)

        local falling = false
        if s.lieGoal == 1 then
            s.lieV = s.lieV or 0.25
            falling = s.lieV ~= 0
            s.lieV += 9 * dt
            s.lie += s.lieV * dt
            if s.lie >= 1 then
                s.lie = 1
                if s.lieV > 0.6 then
                    s.impactPow = math.clamp(s.lieV / 4, 0.15, 1)
                    s.impact = clk
                    s.lieV = -s.lieV * 0.22
                    if s.impactPow > 0.5 then
                        local gp = Vector3.new(s.startCF.X, groundY + 0.2, s.startCF.Z)
                        shockwave(gp, 3 + 4 * s.impactPow)
                        burst(gp, 10, 4)
                    end
                else
                    s.lieV = 0
                end
            end
        else
            s.lieV = nil
            s.lie = smooth(s.lie, s.lieGoal, 3, dt)
        end

        local a, L, j = s.bodyAlpha, s.lie, s.bodyJoints
        local f = s.getUp and easeIO or backOut
        local legA, torA = f(a / 0.65), f((a - 0.3) / 0.7)
        if a >= 0.99 and L < 0.05 then s.kneelT = (s.kneelT or 0) + dt end

        local calm = 1 - L
        local breath = math.sin(clk * 1.5) * 1.5 * calm
        local lyBreath = math.sin(clk * 1.1) * 1.6 * L * (1 - s.convulse)
        local sway = math.sin(clk * 0.8) * 4 * calm * torA
        local loll = math.sin(clk * 0.55 + 1.3) * 8 * calm
        local slump = math.clamp((s.kneelT or 0) / 3.5, 0, 1) * 10
        local fv = s.lieGoal == 1 and math.clamp((s.lieV or 0) / 4, 0, 1) or 0
        local ia = s.impact and (clk - s.impact) or 99
        local flop = math.exp(-ia * 4.5) * math.sin(ia * 20) * (s.impactPow or 0)
        local jerk = (math.sin(clk * 38) + 0.6 * math.sin(clk * 23.7)) * 9 * s.convulse
        local zero = Vector3.zero

        local low = lowestY()
        if a > 0.05 and not s.getUp and not s.away and low < math.huge then
            local gain = falling and 3 or 14
            s.lift = math.clamp(s.lift + (groundY + 0.05 - low) * math.min(dt * gain, 0.5), -3, 5)
        end

        local function pose(name, kneel, lying, offA, offB, k)
            if s.frozen then return end
            local off = (offA or zero):Lerp(offB or offA or zero, L)
            if name == "Root" then off += Vector3.new(0, s.lift, 0) end
            local extra, push = bodyExtra(s, name, clk)
            if name == "Root" then off += push end
            poseBody(j[name], off, kneel:Lerp(lying, L) * ang(jerk, 0, jerk * 0.4) * extra, math.min(k, 1.08))
        end

        local flat = Vector3.new(0, -(s.height - 0.6), 0)
        if r15 then
            local drop = shin and shin.Size.Y or 1.2
            pose("Root", ang(0, 0, sway * 0.35), ang(-88), Vector3.new(0, -drop, 0), flat, legA)
            pose("Waist", ang(-22 - slump + breath, 0, sway), ang(lyBreath), nil, nil, torA)
            pose("LeftKnee", ang(-92), ang(-8 + flop * 10), nil, nil, legA)
            pose("RightKnee", ang(-92), ang(-35 - flop * 8), nil, nil, legA)
            pose("LeftHip", ang(3, 0, -2), ang(0, 0, -8 - flop * 6), nil, nil, legA)
            pose("RightHip", ang(3, 0, 2), ang(6, 0, 10 + flop * 6), nil, nil, legA)
            pose("LeftElbow", ang(10 - sway * 0.8), ang(40 + flop * 20), nil, nil, torA)
            pose("RightElbow", ang(10 + sway * 0.8), ang(10 + flop * 20), nil, nil, torA)
        else
            pose("Root", ang(-18 + breath, 0, sway * 0.35), ang(-88), Vector3.new(0, -1.6, 0), flat, legA)
            pose("LeftHip", ang(-66), ang(0, 0, -8 - flop * 6), nil, nil, legA)
            pose("RightHip", ang(-66), ang(0, 0, 10 + flop * 6), nil, nil, legA)
        end
        pose("Neck", ang(-38 - slump * 0.6, loll * 0.35, 12 + loll), ang(12, 55 + flop * 12, 0), nil, nil, torA)
        pose("LeftShoulder", ang(22 - fv * 40 + sway * 1.2, 0, -5 - sway * 0.8 - flop * 25),
            ang(155, 0, -25 - flop * 25), nil, nil, torA)
        pose("RightShoulder", ang(22 - fv * 40 - sway * 1.2, 0, 5 + sway * 0.8 + flop * 25),
            ang(15, 0, 30 + flop * 25), nil, nil, torA)
    end)

    RunService:BindToRenderStep(BIND, Enum.RenderPriority.Camera.Value - 1, function(dt)
        local s = S
        if not s then return end
        if not (s.root.Parent and s.soulRoot.Parent) or hum.Health <= 0 then cleanup() return end
        s.clock += dt
        btnView.Visible = state == "ghost"
        if s.view then viewFrame(s, dt) return end

        if state == "voltando" then returnFrame(s, dt) return end
        if state == "morrendo" then deathFrame(s, hum, dt) return end
        if state == "reconectando" then linkFrame(s, dt) return end

        if state == "entrando" or state == "possuindo" then
            updatePossession(s, hum, dt)
            return
        end

        local arch, speed = 0, 0
        local bob = Vector3.new(0, math.sin(s.clock * 2.2) * 0.25, 0)
        local cf

        if state == "saindo" then
            s.t = math.min(s.t + dt / CONFIG.TempoSair, 1)
            local e = s.t * s.t * (3 - 2 * s.t)
            local goal = s.startCF * CFrame.new(0, 3, 3.5)
            local shake = (1 - s.t) * math.sin(s.clock * 45) * 0.12
            cf = s.startCF:Lerp(goal, e) * CFrame.new(shake, 0, 0)
            s.pos = cf.Position
            arch = math.sin(math.pi * s.t)
            if s.t >= 1 then
                state = "ghost"
                btnMain.Text = "↩ VOLTAR"
                btnSprint.Visible = true
                btnPoss.Visible = true
            end

        elseif state == "ghost" then
            local near, blocked = findTarget(s)
            setMark(s, near and near.Parent)
            btnPoss.Text = near and "👁 POSSUIR" or blocked and "🚫 BARREIRA" or "👁 SEM ALVO"

            local cam = workspace.CurrentCamera
            local camCF = cam.CFrame
            local typing = UIS:GetFocusedTextBox() ~= nil

            local md = hum.MoveDirection
            local right = camCF.RightVector
            local flatRight = Vector3.new(right.X, 0, right.Z).Unit
            local flatFwd = Vector3.yAxis:Cross(flatRight)
            local dir = camCF.LookVector * md:Dot(flatFwd) + right * md:Dot(flatRight)

            if not typing then
                if UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
                if UIS:IsKeyDown(Enum.KeyCode.Q) then dir -= Vector3.yAxis end
            end
            if dir.Magnitude > 1 then dir = dir.Unit end

            local sprinting = sprintOn or (not typing and UIS:IsKeyDown(Enum.KeyCode.LeftShift))
            local moving = dir.Magnitude > 0.1
            local maxSpeed = sprinting and CONFIG.VelocidadeSprint or CONFIG.Velocidade

            s.vel = s.vel:Lerp(dir * maxSpeed, 1 - math.exp(-(moving and 4 or 2.8) * dt))
            s.pos += s.vel * dt

            do
                local off = s.pos - s.startCF.Position
                local dist = off.Magnitude
                local lim = CONFIG.DistanciaMax
                if dist > lim then
                    local n = off / dist
                    s.pos = s.startCF.Position + n * lim
                    local out = s.vel:Dot(n)
                    if out > 0 then s.vel -= n * out end
                    if os.clock() - (s.patchAt or 0) > 0.35 then
                        s.patchAt = os.clock()
                        barrierPatch(s.pos, -n)
                        s.shake = math.max(s.shake, math.clamp(out / 60, 0.1, 0.6))
                    end
                    dist = lim
                end
                barrierFx(s, dist / lim, dt)
                s.shake = smooth(s.shake, 0, 6, dt)
            end

            local mag = s.vel.Magnitude
            speed = math.clamp(mag / CONFIG.Velocidade, 0, 1)
            s.move = smooth(s.move, moving and speed or 0, 6, dt)
            s.boost = smooth(s.boost, (sprinting and moving) and 1 or 0, 4, dt)

            local turn = 0
            local flat = Vector3.new(s.vel.X, 0, s.vel.Z)
            if moving and flat.Magnitude > 3 then
                local goalYaw = math.atan2(-flat.X, -flat.Z)
                turn = (goalYaw - s.yaw + math.pi) % (2 * math.pi) - math.pi
                s.yaw += turn * (1 - math.exp(-7 * dt))
            end

            local elev = mag > 1 and math.deg(math.asin(math.clamp(s.vel.Y / mag, -1, 1))) or 0
            local cruise = -38 + elev * 0.5
            local fast = math.clamp(elev - 85, -165, 8)
            local goalPitch = s.move * (cruise + (fast - cruise) * s.boost)
            s.pitch = smooth(s.pitch, goalPitch, 6, dt)
            s.roll = smooth(s.roll, math.clamp(math.deg(turn) * 0.6, -40, 40) * s.move, 5, dt)

            local hover = bob * (1 - s.move)
            cf = CFrame.new(s.pos + hover)
                * CFrame.Angles(0, s.yaw, 0)
                * CFrame.Angles(0, 0, math.rad(s.roll))
                * CFrame.Angles(math.rad(s.pitch), 0, 0)

            cam.FieldOfView = smooth(cam.FieldOfView, s.fov + CONFIG.FovSprint * s.boost, 6, dt)

        end

        s.soulRoot.CFrame = cf
        s.camPart.CFrame = CFrame.new(cf.Position + Vector3.new(0, 1.5, 0) + randomDir() * s.shake)

        local j = s.soulJoints
        local idle = 1 - s.move
        local wave = math.sin(s.clock * 2.2)
        local flutter = math.sin(s.clock * 14) * 4 * s.boost

        poseSoul(j.Root, ang(arch * 35))
        for name, p in pairs(POSES) do
            local v = {}
            for i = 1, 3 do
                local a = p[1][i] + (p[2][i] - p[1][i]) * s.move
                v[i] = a + (p[3][i] - a) * s.boost
            end
            local side = name:find("Left") and 1 or -1
            if name:find("Shoulder") then
                v[1] += wave * side * 6 * idle
                v[3] -= side * arch * 55
            elseif name:find("Hip") then
                v[1] += wave * side * 6 * idle + flutter * side
            elseif name:find("Knee") then
                v[1] -= wave * side * 6 * idle + flutter * side
            elseif name == "Neck" then
                v[1] += arch * 30 - s.roll * 0.1
                v[3] += s.roll * 0.3
            elseif name == "Waist" then
                v[1] += wave * 2 * idle
            end
            poseSoul(j[name], ang(v[1], v[2], v[3]))
        end
    end)
end

local function comeBack()
    if state ~= "ghost" then return end
    endView(S)
    barrierFx(S, 0, 1)
    state = "voltando"
    S.t = 0
    S.fromCF = S.soulRoot.CFrame
    S.soul.Parent = workspace
    sprintOn = false
    btnSprint.Visible = false
    btnPoss.Visible = false
    if S.mark then setMark(S, nil) end
    btnMain.Text = "⚡ VOLTANDO..."
end

local function toggle()
    if state == "entrando" or state == "possuindo" then release() end
    if state == "off" then activate()
    elseif state == "ghost" then comeBack() end
end

gui = Instance.new("ScreenGui")
gui.Name = "GhostGUI"
gui.ResetOnSpawn = false
gui.DisplayOrder = 5
local ok, hidden = pcall(function() return gethui() end)
gui.Parent = ok and hidden or player:WaitForChild("PlayerGui")

btnMain = makeButton("👻 GHOST", UDim2.fromOffset(156, 56), UDim2.new(0, 16, 0.4, 0))
btnSprint = makeButton("⚡ SPRINT", UDim2.fromOffset(140, 54), UDim2.new(1, -156, 0.38, 0))
btnSprint.Visible = false

local function paintSprint()
    local top = sprintOn and CONFIG.Cor or Color3.fromRGB(38, 50, 102)
    local low = sprintOn and Color3.fromRGB(70, 60, 180) or DARK
    btnSprint.Fundo.Color = ColorSequence.new(top, low)
end
btnSprint.Activated:Connect(function()
    sprintOn = not sprintOn
    paintSprint()
end)
btnSprint:GetPropertyChangedSignal("Visible"):Connect(paintSprint)

btnPoss = makeButton("👁 POSSUIR", UDim2.fromOffset(140, 54), UDim2.new(1, -156, 0.38, 62))
btnPoss.Visible = false
btnPoss.Activated:Connect(possess)

btnView = makeButton("VISÃO", UDim2.fromOffset(140, 54), UDim2.new(1, -156, 0.38, 124))
btnView.Visible = false
btnView.Activated:Connect(toggleView)

dbg = Instance.new("TextLabel")
dbg.Size, dbg.Position = UDim2.fromOffset(190, 200), UDim2.new(1, -206, 0.38, 122)
dbg.TextWrapped = true
dbg.BackgroundColor3, dbg.BackgroundTransparency = Color3.fromRGB(15, 22, 40), 0.25
dbg.TextColor3, dbg.Font, dbg.TextSize = Color3.new(1, 1, 1), Enum.Font.Code, 12
dbg.TextXAlignment, dbg.TextYAlignment = Enum.TextXAlignment.Left, Enum.TextYAlignment.Top
dbg.Visible = false
dbg.Parent = gui
Instance.new("UICorner", dbg).CornerRadius = UDim.new(0, 10)
Instance.new("UIPadding", dbg).PaddingLeft = UDim.new(0, 8)

btnMain.Activated:Connect(toggle)

table.insert(connections, UIS.InputBegan:Connect(function(input, processed)
    if not processed and input.KeyCode == CONFIG.Tecla then toggle() end
    if not processed and input.KeyCode == CONFIG.TeclaPossuir then possess() end
    if not processed and input.KeyCode == Enum.KeyCode.V then toggleView() end
end))
table.insert(connections, UIS.JumpRequest:Connect(function()
    if state == "possuindo" and S and S.target then S.wantJump = true end
end))
table.insert(connections, player.CharacterRemoving:Connect(cleanup))

env.GhostUnload = function()
    cleanup()
    for _, c in ipairs(connections) do c:Disconnect() end
    gui:Destroy()
end
