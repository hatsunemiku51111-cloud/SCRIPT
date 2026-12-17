-- AVISO: NÃO ADICIONAR COMENTÁRIOS NO CÓDIGO DESTE SCRIPT.
if shared.FlashUnload then pcall(shared.FlashUnload) end

local ID_CONFIG = {
    Idle        = "rbxassetid://72492959889389",
    Walk        = "rbxassetid://118959209918644",
    Run         = "rbxassetid://86531876354645", 
    MRun        = "rbxassetid://107333576204562",  
    SRun        = "rbxassetid://101871663749983",   
    SSRun       = "rbxassetid://71473527185575",  
    JumpRunning = "rbxassetid://81218695443207",
    JumpStanding = "rbxassetid://131814798893284",
    CrouchIdle  = "rbxassetid://104930844061263",
    CrouchWalk  = "rbxassetid://99452665172764",
    ChargePose  = "rbxassetid://104930844061263",
    IdleVariant = "rbxassetid://82199315861193",
    Fall        = "rbxassetid://122194794537519",
}

local SETTINGS = {
    DefaultSpeed       = 16,
    MaxSpeed           = 1000,
    SpeedIncrement     = 10,
    FlashStartSpeed    = 40,
    BurstSpeed         = 250,
    TurboResetaVelocidade = false,
    ShockSoundId       = "rbxassetid://74149238738530",
    DashSoundId        = "rbxassetid://126172750038425",
    ShakeDuration      = 0.8,
    ShakePower         = 1,
    DebrisAmount       = 30,
    BoomVolume         = 2,
    HoldInterval       = 0.12,
    ResetTime          = 1.5,
    KeepSpeedOnUnequip = false,
    CrouchMaxSpeed     = 16,
    AntiSlide          = true,
    ControleDe         = 20,
    RespostaAcel       = 30,
    RespostaFreio      = math.huge,
    ControleNoAr       = 0,

    RunAnimSpeed = 1.0,
    AnimBoostDe    = 250,
    AnimBoostFator = 1.0,
    AnimBoostMax   = 4,
    DebugAnim    = false,
    Tiers = {
        { Name = "SSRun", Above = 80, AnimSpeed = 4.0, Loop = true, Boost = true },
        { Name = "SRun",  Above = 45, AnimSpeed = 1.8, Restart = 0.9 },
        { Name = "MRun",  Above = 18, AnimSpeed = 1.3, Restart = 0.7 },
    },

    TrailStart = 80,
    TrailFull  = 90,
    TrailAlpha = 0.5,

    FOVDinamico = true,
    FOVPontos   = { {18, 0}, {80, 15}, {250, 30} },
    RollMax     = 5,

    SFEscala    = 0.2,
    SFMax       = 12,
    SFRetorno   = 4,
    SFRaio      = 200,
    SFMaxPartes = 160,
    SFFov       = 8,
    SFVantagem  = 1.5,
    SFMeusEscala = 0.2,
    SFAnimEscala = 0.5,
    SFVelRef    = 250,

    DimAtiva     = true,
    DimBotao     = 850,
    DimBotaoFica = 2,
    DimAbrir     = 0.7,
    DimDistancia = 90,
    DimDistLock  = 200,
    DimTimeout   = 2,
    DimVidro     = false,
    DimContorno  = false,
    DimSomAbrir  = "rbxassetid://122252210397654",
    DimFechar    = 0.9,
    DimFendaTam  = 0.4,
    DimFendaEstilo = "aleatorio",
    DimFendaTipo = "aleatoria",
    DimFendaLuz  = false,
    DimFendaVida = 1,
    DimQuebraRealidade = true,
    DimRemontagem      = 1.5,
    DimHitStop         = 0.1,
    DimCacosCorMundo   = true,
    DimCacosSolda      = true,
    DimTrincas         = "breve",
    DimAltura    = 7000,
    DimRaio      = 1100,
    DimStreaks   = 60,
    DimNuvens    = 90,
    DimEstrelas  = 5000,
    DimFluxo     = 120,
    DimRecentrar = 12000,
    DimTecla     = Enum.KeyCode.N,
    DimAtalho    = true,
    DimPrevia      = true,
    DimPreviaRaio  = 170,
    DimPreviaPecas = 300,
    DimTempestade  = true,
    DimTempestadeRaios = 3,
    DimTempestadeForca = 1,
    DimCorrida     = true,
    DimCorridaRaiosAzuis = true,
    DimCorridaVel  = 40,
    DimFantasmaVel       = 600,
    DimFantasmaChance    = 0.15,
    DimFantasmaSorteio   = 4,
    DimFantasmaDescanso  = 25,
    DimFantasmaSumir     = 0.6,
    DimPreviaAoVivo = true,
    DimPreviaFPS    = 30,
    DimPreviaFatias = 48,
    DimJanela       = true,
    DimJanelaFatias = 32,
    DimFaixaPreta   = 0.14,

    DimFendasAtiva     = true,
    DimFendasPrimeira  = 3,
    DimFendasIntervalo = { 35, 50 },
    DimFendasTempo     = 12,
    DimFendasDistMin   = 110,
    DimFendasDistMax   = 260,
    DimFendasSeta      = true,
    DimFendasDestinos  = { "jogador", "lugar", "aleatorio" },
    DimFendasRaio      = 2500,
    DimFendasTopo      = 2000,
    DimFendasAreaMin   = 1500,
    DimFendasTecla     = Enum.KeyCode.M,
    DimFendasDebug     = true,

    ShiftLockSuavidade   = 25,
    ShiftLockTravarMouse = true,
    ShiftLockOffsetX     = 1.8,
    ShiftLockOffsetY     = 0.5,
    ShiftLockTransicao   = 4,
    ShiftLockSway        = 1,

    JumpPower         = 50,
    Enabled           = true,
    FlashMode         = false,
    CrouchEnabled     = false,
}

local TRAIL_TEXTURES = { "rbxassetid://6091329339", "rbxassetid://6091341618" }
local TRAIL_COLOR = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(0.15, Color3.fromRGB(255, 255, 0)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 170, 0)),
})

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")
local UIS = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local GuiParent = (gethui and gethui()) or CoreGui

local Character, Humanoid, Animator
local originalIDs = {}
local originalFOV = 70
local fovBonus, fovPunch, fovAplicado, rollAtual = 0, 0, false, 0
local fovSF = 0
local fovDim, shakeDim = 0, 0
local fovZoom, rolDimAlvo, rolDimAtual = 0, 0, 0
local SpeedForce
local baseSpeed = SETTINGS.DefaultSpeed

local speedValue = SETTINGS.DefaultSpeed
local speedEquipped = false
local rampRate = 0
local lastApplied = nil
local horizSpeed = 0
local shownSpeed = 0
local holdDirection = 0
local holdTimer = 0

local trackCache = {}
local Arrancada = { turbo = false, armada = false, parado = false, ocupado = false, pose = nil, tremorAte = 0 }
local activeTier = nil
local lastTierPlay = 0
local idleVariantTrack, idleTimer = nil, nil
local idleToken = 0
local isIdle = false
local activeJumpTrack = nil

local trailAlpha = 0
local trails = {}
local alive = true

local connections = {}
local charConnections = {}
local function keep(connection, list)
    table.insert(list or connections, connection)
    return connection
end
local function disconnectAll(list)
    for _, c in ipairs(list) do c:Disconnect() end
    table.clear(list)
end


local function loadAnim(animationId)
    if not Animator then return nil end
    if not trackCache[animationId] then
        local anim = Instance.new("Animation")
        anim.AnimationId = animationId
        trackCache[animationId] = Animator:LoadAnimation(anim)
    end
    return trackCache[animationId]
end

local function stopTrack(track, fade)
    if track then pcall(function() track:Stop(fade or 0.2) end) end
end

local function stopAllTracks(fadeTime)
    if not Animator then return end
    for _, track in ipairs(Animator:GetPlayingAnimationTracks()) do
        track:Stop(fadeTime or 0.25)
    end
end

local function resetIdleVariant()
    idleToken += 1
    stopTrack(idleVariantTrack)
    idleVariantTrack = nil
    if idleTimer then pcall(task.cancel, idleTimer) idleTimer = nil end
end

local function startIdleTimer()
    resetIdleVariant()
    local token = idleToken
    idleTimer = task.delay(10, function()
        idleTimer = nil
        if token ~= idleToken or not isIdle then return end
        idleVariantTrack = loadAnim(ID_CONFIG.IdleVariant)
        if not idleVariantTrack then return end
        idleVariantTrack.Looped = false
        idleVariantTrack.Priority = Enum.AnimationPriority.Idle
        idleVariantTrack:Play(0.3)
        idleVariantTrack.Stopped:Once(function()
            if token == idleToken and isIdle then startIdleTimer() end
        end)
    end)
end

local function updateIdleStatus()
    local idleNow = SETTINGS.Enabled and horizSpeed < 2 and not (SETTINGS.CrouchEnabled or Arrancada.armada)
    if idleNow and not isIdle then
        isIdle = true
        startIdleTimer()
    elseif not idleNow and isIdle then
        isIdle = false
        resetIdleVariant()
    end
end

local function stopRunTier(fade)
    if activeTier then stopTrack(trackCache[ID_CONFIG[activeTier.Name]], fade) end
    activeTier = nil
end

local function updateRunAnimation()
    local tier = nil
    if SETTINGS.Enabled and SETTINGS.FlashMode and not SETTINGS.CrouchEnabled and not Arrancada.armada then
        for _, t in ipairs(SETTINGS.Tiers) do
            local limit = (t == activeTier) and (t.Above - 4) or t.Above
            if horizSpeed > limit then tier = t break end
        end
    end

    if tier ~= activeTier then
        stopRunTier(0.2)
        activeTier = tier
        lastTierPlay = 0
    end

    if tier then
        local track = loadAnim(ID_CONFIG[tier.Name])
        if not track then return end
        track.Looped = tier.Loop == true
        track.Priority = Enum.AnimationPriority.Movement
        local kAnim = SpeedForce and SpeedForce.escalaAnim() or 1
        local boost = 1
        if tier.Boost and shownSpeed > SETTINGS.AnimBoostDe then
            boost = math.min(1 + (shownSpeed - SETTINGS.AnimBoostDe) / SETTINGS.AnimBoostDe * SETTINGS.AnimBoostFator,
                SETTINGS.AnimBoostMax)
        end
        local alvo = tier.AnimSpeed * boost * kAnim
        if SpeedForce then SpeedForce.reservadas[track] = true end
        if not track.IsPlaying or (not tier.Loop and os.clock() - lastTierPlay >= tier.Restart) then
            if track.IsPlaying then track:Stop(0) end
            track:Play(0.1, 1, alvo)
            lastTierPlay = os.clock()
        end
        if math.abs(track.Speed - alvo) > 0.01 then
            track:AdjustSpeed(alvo)
        end
        if Animator then
            for _, outra in ipairs(Animator:GetPlayingAnimationTracks()) do
                if outra ~= track and outra.Animation then
                    local aid = outra.Animation.AnimationId
                    if (aid == ID_CONFIG.Run or aid == ID_CONFIG.Walk) and outra.WeightTarget > 0 then
                        outra:AdjustWeight(0, 0.1)
                    end
                end
            end
        end
        if SETTINGS.DebugAnim and os.clock() - (SETTINGS._dbg or 0) > 1 then
            SETTINGS._dbg = os.clock()
            print(string.format("[Flash] %s | alvo %.2f | track.Speed %.2f | tocando %s | horizSpeed %.0f",
                tier.Name, alvo, track.Speed, tostring(track.IsPlaying), horizSpeed))
            if Animator then
                for _, t in ipairs(Animator:GetPlayingAnimationTracks()) do
                    print(string.format("   track %s | speed %.2f | peso %.2f | prioridade %s",
                        t.Animation and t.Animation.AnimationId or "?", t.Speed, t.WeightCurrent, tostring(t.Priority)))
                end
            end
        end
    elseif Animator then
        local kAnim = SpeedForce and SpeedForce.escalaAnim() or 1
        for _, track in ipairs(Animator:GetPlayingAnimationTracks()) do
            local aid = track.Animation and track.Animation.AnimationId
            if aid == ID_CONFIG.Run then
                if SpeedForce then SpeedForce.reservadas[track] = true end
                track:AdjustSpeed(SETTINGS.RunAnimSpeed * kAnim)
            end
            if (aid == ID_CONFIG.Run or aid == ID_CONFIG.Walk) and track.WeightTarget < 1 then
                track:AdjustWeight(1, 0.1)
            end
        end
    end
end

local function targetSpeed()
    if Arrancada.armada then return 0 end
    local speed = speedValue
    if SETTINGS.CrouchEnabled then speed = math.min(speed, SETTINGS.CrouchMaxSpeed) end
    if SpeedForce then speed *= SpeedForce.escalaJogador() end
    return speed
end

local function updateMovementStats(force)
    if not Humanoid then return end
    local speed = targetSpeed()
    if force or speed ~= lastApplied or math.abs(Humanoid.WalkSpeed - speed) > 0.01 then
        Humanoid.WalkSpeed = speed
        lastApplied = speed
    end
    Humanoid.JumpPower = SETTINGS.JumpPower * (SpeedForce and SpeedForce.escalaJogador() or 1)
end

local function changeSpeed(direction)
    speedValue = math.clamp(speedValue + direction * SETTINGS.SpeedIncrement,
        SETTINGS.DefaultSpeed, SETTINGS.MaxSpeed)
    updateMovementStats()
end

local function preventSliding(root, dt)
    if not SETTINGS.AntiSlide or not Humanoid or speedValue <= SETTINGS.ControleDe or dt <= 0 then return end
    if Humanoid.Sit or Humanoid.PlatformStand then return end
    local noChao = Humanoid.FloorMaterial ~= Enum.Material.Air
    local dir = Humanoid.MoveDirection
    local movendo = dir.Magnitude > 0.05
    local taxa
    if noChao then
        taxa = movendo and SETTINGS.RespostaAcel or SETTINGS.RespostaFreio
    else
        taxa = SETTINGS.ControleNoAr
    end
    if taxa <= 0 then return end
    local v = root.AssemblyLinearVelocity
    local atual = Vector3.new(v.X, 0, v.Z)
    local alvo = movendo and dir * Humanoid.WalkSpeed or Vector3.zero
    local nova = atual:Lerp(alvo, 1 - math.exp(-taxa * dt))
    if not movendo and nova.Magnitude < 1 then nova = Vector3.zero end
    root.AssemblyLinearVelocity = Vector3.new(nova.X, v.Y, nova.Z)
end

local trailK = 0
local function setupTrails(char)
    trailK = 0
    table.clear(trails)
    trailAlpha = 0
    for _, d in ipairs(char:GetDescendants()) do
        if d.Name:match("^SpeedTrail") or d.Name:match("^FlashTrailAtt") then d:Destroy() end
    end
    for _, part in ipairs(char:GetChildren()) do
        local n = part.Name
        if part:IsA("BasePart") and (n:match("Arm") or n:match("Leg") or n:match("Hand") or n:match("Foot")) then
            local a0 = Instance.new("Attachment")
            a0.Name = "FlashTrailAtt0"
            a0.Position = Vector3.new(0, part.Size.Y / 2, 0)
            a0.Parent = part
            local a1 = Instance.new("Attachment")
            a1.Name = "FlashTrailAtt1"
            a1.Position = Vector3.new(0, -part.Size.Y / 2, 0)
            a1.Parent = part
            for i, texture in ipairs(TRAIL_TEXTURES) do
                local trail = Instance.new("Trail")
                trail.Name = "SpeedTrail" .. i
                trail.Attachment0, trail.Attachment1 = a0, a1
                trail.Texture = texture
                trail.Color = TRAIL_COLOR
                trail.LightEmission = (i == 1) and 1 or 1.2
                trail.Lifetime = (i == 1) and 0.4 or 0.5
                trail.Transparency = NumberSequence.new(1)
                trail.Parent = part
                table.insert(trails, trail)
            end
        end
    end
end

local trailCheck = 0
local function updateTrails(dt)
    trailCheck += dt
    if trailCheck >= 1 then
        trailCheck = 0
        local first = trails[1]
        if Character and (not first or not first:IsDescendantOf(Character)) then
            setupTrails(Character)
        end
    end
    local kEf = math.max(SpeedForce and SpeedForce.escalaMeus() or 1, 0.05)
    if kEf ~= trailK then
        trailK = kEf
        for _, trail in ipairs(trails) do
            trail.Lifetime = (trail.Name == "SpeedTrail1" and 0.4 or 0.5) / kEf
        end
    end
    local target = 0
    if (speedEquipped or SETTINGS.KeepSpeedOnUnequip) and shownSpeed >= SETTINGS.TrailStart then
        local p = math.clamp((shownSpeed - SETTINGS.TrailStart) / (SETTINGS.TrailFull - SETTINGS.TrailStart), 0, 1)
        target = p * SETTINGS.TrailAlpha
    end
    if trailAlpha == target then return end
    local step = dt * 2
    trailAlpha += math.clamp(target - trailAlpha, -step, step)
    local sequence = NumberSequence.new(1 - trailAlpha, 1)
    for _, trail in ipairs(trails) do trail.Transparency = sequence end
end

local function safeSet(animate, path, id)
    local obj = animate
    for i, key in ipairs(path) do
        local child = obj:FindFirstChild(key)
        if not child then
            if i == #path then
                child = Instance.new("Animation")
                child.Name = key
            else
                child = Instance.new("Folder")
                child.Name = key
            end
            child.Parent = obj
        end
        obj = child
    end
    if obj:IsA("Animation") then
        obj.AnimationId = id
    end
end

local function refreshAnims()
    if not Character or not Humanoid then return end
    local char = Character
    stopAllTracks(0)
    stopRunTier(0)
    resetIdleVariant()
    isIdle = false
    activeJumpTrack = nil
    local animate = char:FindFirstChild("Animate")
    if animate then
        animate.Disabled = true
        task.wait(0.08)
        animate.Disabled = false
        task.wait(0.12)
    end
end

local function setAnims()
    if not Character then return end
    local animate = Character:FindFirstChild("Animate")
    if not animate then return end
    local ids
    if not SETTINGS.Enabled then
        ids = originalIDs
    else
        ids = {
            Idle = ID_CONFIG.Idle, Idle2 = ID_CONFIG.Idle,
            Walk = ID_CONFIG.Walk, Run = ID_CONFIG.Run,
            Fall = ID_CONFIG.Fall
        }
        if not SETTINGS.FlashMode then
            ids.Walk, ids.Run = originalIDs.Walk, originalIDs.Run
            ids.Fall = originalIDs.Fall
        end
        if SETTINGS.CrouchEnabled then
            ids.Idle = ID_CONFIG.CrouchIdle
            ids.Idle2 = ID_CONFIG.CrouchIdle
            ids.Walk = ID_CONFIG.CrouchWalk
            ids.Run = ID_CONFIG.CrouchWalk
        end
    end
    safeSet(animate, {"idle", "Animation1"}, ids.Idle)
    safeSet(animate, {"idle", "Animation2"}, ids.Idle2 or ids.Idle)
    safeSet(animate, {"walk", "WalkAnim"}, ids.Walk)
    safeSet(animate, {"run", "RunAnim"}, ids.Run)
    safeSet(animate, {"fall", "FallAnim"}, ids.Fall)
    updateMovementStats()
    refreshAnims()
    updateMovementStats()
end

if shared.RaiosBeamStop then pcall(shared.RaiosBeamStop) shared.RaiosBeamStop = nil end

local Raios = (function()
	local player = Player
	local terrain = Workspace.Terrain

	local CFG = {
		Cor = Color3.fromRGB(255, 190, 40),
		Nucleo = Color3.fromRGB(255, 255, 220),
		VelAparecer = 70,
		VelMistura = 45,
		Raios = 16,
		Pontos = 13,
		VelMin = 12,
		RaiosParado = 3,
		PausaParado = 0.5,
		RaiosPorMembro = 2,
		PausaMembroMin = 0.08,
		PausaMembroMax = 0.3,
		FadeSaida = 0.45,
		VelParar = 8,
		Transicao = 0.7,
		FadeEntrada = 0.15,
		AberturaAlta = 3,
		VelAlta = 30,
		Alcance = 28,
		Esticar = 45,
		NoTrail = true,
		TrailChance = 0.65,
		TrailTremor = 0.6,
		Rastejo = true,
		Faiscas = true,
		LuzNoMapa = false,
		Corda = true,
		CordaRigidez = 600,
		CordaAmort = 50,
		CordaMax = 3,
	}

	local rng = Random.new()
	local conns, bolts = {}, {}
	local ativo = false
	local escondido = false
	local veloz = false
	local proxNasc = 0
	local modoCorrendo, tModo = false, 0
	local taAtual = 0

	local MEMBROS = {
		{ nome = "BracoE", lado = -1, cima = { -1, 0.35 }, prox = 0 },
		{ nome = "BracoD", lado = 1, cima = { -1, 0.35 }, prox = 0 },
		{ nome = "PernaE", lado = -1, cima = { -1, -0.2 }, prox = 0 },
		{ nome = "PernaD", lado = 1, cima = { -1, -0.2 }, prox = 0 },
		{ nome = "Torso", lado = 0, cima = { -0.8, 0.5 }, prox = 0 },
	}

	local function rand(a, b) return rng:NextNumber(a, b) end
	local function randVec() return rng:NextUnitVector() end

	local function novoBeam(a0, a1, cor, brilho)
		local b = Instance.new("Beam")
		b.Attachment0, b.Attachment1 = a0, a1
		b.Color = ColorSequence.new(cor)
		b.LightEmission = brilho
		b.LightInfluence = 0
		b.FaceCamera = true
		b.Segments = 1
		b.Enabled = false
		b.Parent = a0
		return b
	end

	local function criarBolts(n)
	local lista = {}
	for i = 1, n do
		local bolt = { atts = {}, glow = {}, core = {}, idade = 0, vida = 0, seed = rand(0, 100) }
		for p = 1, CFG.Pontos do
			local a = Instance.new("Attachment")
			a.Name = "RaioPt"
			a.Parent = terrain
			bolt.atts[p] = a
		end
		for s = 1, CFG.Pontos - 1 do
			bolt.glow[s] = novoBeam(bolt.atts[s], bolt.atts[s + 1], CFG.Cor, 0.8)
			bolt.core[s] = novoBeam(bolt.atts[s], bolt.atts[s + 1], CFG.Nucleo, 1)
			bolt.core[s].ZOffset = 0.05
		end
		bolt.ratts, bolt.rbeams = {}, {}
		for p = 1, 6 do
			local a = Instance.new("Attachment")
			a.Name = "RaioPt"
			a.Parent = terrain
			bolt.ratts[p] = a
		end
		for s = 1, 5 do
			bolt.rbeams[s] = novoBeam(bolt.ratts[s], bolt.ratts[s + 1], CFG.Nucleo, 1)
		end
		local ponta = bolt.atts[CFG.Pontos]
		local luz = Instance.new("PointLight")
		luz.Color, luz.Range, luz.Shadows, luz.Enabled = CFG.Cor, 12, false, false
		luz.Parent = ponta
		local fx = Instance.new("ParticleEmitter")
		fx.Name = "RaioFaisca"
		fx.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		fx.Color = ColorSequence.new(CFG.Cor)
		fx.LightEmission = 1
		fx.Rate = 0
		fx.Lifetime = NumberRange.new(0.12, 0.3)
		fx.Speed = NumberRange.new(8, 22)
		fx.SpreadAngle = Vector2.new(70, 70)
		fx.Acceleration = Vector3.new(0, -40, 0)
		fx.Size = NumberSequence.new(0.35, 0)
		fx.Parent = ponta
		bolt.luz, bolt.fx = luz, fx
		lista[i] = bolt
	end
	return lista
	end
	bolts = criarBolts(CFG.Raios)

	local function grupoDe(nome)
		if nome:find("Torso") then return "Torso" end
		local lado = nome:find("Left") and "E" or nome:find("Right") and "D"
		if not lado then return nil end
		if nome:find("Arm") or nome:find("Hand") then return "Braco" .. lado end
		if nome:find("Leg") or nome:find("Foot") then return "Perna" .. lado end
		return nil
	end

	local function partesCorpo(char)
		local t, grupos = {}, {}
		for _, p in ipairs(char:GetChildren()) do
			if p:IsA("BasePart") then
				local g = grupoDe(p.Name)
				if g then
					table.insert(t, p)
					grupos[g] = grupos[g] or {}
					table.insert(grupos[g], p)
				end
			end
		end
		return t, grupos
	end

	local function naPele(part)
		local h = part.Size / 2
		local v = Vector3.new(rand(-h.X, h.X), rand(-h.Y, h.Y), rand(-h.Z, h.Z))
		if rng:NextInteger(1, 2) == 1 then
			v = Vector3.new(h.X * (v.X < 0 and -1 or 1), v.Y, v.Z)
		else
			v = Vector3.new(v.X, v.Y, h.Z * (v.Z < 0 and -1 or 1))
		end
		return v
	end

	local radar, proxRadar = {}, 0
	local PESOS = {
		Braco = { chao = 1, teto = 2, parede = 6 },
		Perna = { chao = 6, teto = 0.3, parede = 2 },
		Torso = { chao = 1, teto = 4, parede = 4 },
	}

	local function solido(hit)
		return hit and hit.Instance.Transparency < 0.9
	end

	local function escanear(root, params)
		local cf = root.CFrame
		local alc = CFG.Alcance
		local dirs = {
			chao = Vector3.new(0, -14, 0),
			teto = Vector3.new(0, alc, 0),
			esq = -cf.RightVector * alc,
			dir = cf.RightVector * alc,
		}
		for nome, d in pairs(dirs) do
			local hit = workspace:Raycast(root.Position, d, params)
			radar[nome] = solido(hit) and { dir = d.Unit, alc = d.Magnitude } or nil
		end
	end

	local function contato(origem, root, params, membro, lado)
		local peso = PESOS[membro:sub(1, 5)]
		local opcoes, total = {}, 0
		local function add(s, p)
			if s then
				total += p
				opcoes[#opcoes + 1] = { s, p }
			end
		end
		add(radar.chao, peso.chao)
		add(radar.teto, peso.teto)
		if lado < 0 then add(radar.esq, peso.parede) else add(radar.dir, peso.parede) end
		if total == 0 then return nil end

		local look = root.CFrame.LookVector
		for _ = 1, 4 do
			local sorte, escolha = rand(0, total), opcoes[#opcoes][1]
			for _, o in ipairs(opcoes) do
				sorte -= o[2]
				if sorte <= 0 then escolha = o[1] break end
			end
			local inicio = origem - look * rand(2, 10)
			local dir = escolha.dir + randVec() * 0.3
			local hit = workspace:Raycast(inicio, dir.Unit * escolha.alc * 1.2, params)
			if solido(hit) then return hit.Position + hit.Normal * 0.08, hit.Normal end
		end
		return nil
	end

	local hist = {}
	local function gravar(grupos, agora)
		for nome, lista in pairs(grupos) do
			if nome ~= "Torso" then
				for _, part in ipairs(lista) do
					local h = hist[part]
					if not h then h = {} hist[part] = h end
					table.insert(h, 1, { t = agora, cf = part.CFrame })
					while #h > 2 and agora - h[#h].t > 0.55 do table.remove(h) end
				end
			end
		end
	end

	local function nascerNoTrail(b, partes, membro)
		b.trilha = true
		b.p0 = partes[rng:NextInteger(1, #partes)]
		b.p1, b.o1, b.mundo, b.normal = nil, nil, nil, nil
		b.atras, b.rapido, b.membro = true, true, membro.nome
		b.f = rand(0.15, 0.85)
		b.abertura = 0
		b.corda, b.cordaV = nil, nil
		b.luz.Enabled = false
		for _, beam in ipairs(b.rbeams) do beam.Enabled = false end
		b.prox, b.idade = 0, 0
		b.fade, b.saindo = 0.12, false
		b.vida = rand(0.25, 0.5)
	end

	local function desenharTrilha(b, agora, vel)
		local h = hist[b.p0]
		if not h or #h < 2 then return end
		local n = CFG.Pontos
		if agora >= b.prox then
			b.prox = agora + rand(0.04, 0.08)
			b.zig = {}
			for i = 1, n do
				b.zig[i] = { randVec() * CFG.TrailTremor * (i == 1 and 0.3 or 1), rand(-0.3, 0.3) }
			end
		end
		local cobre = 0.4 * (0.4 + 0.55 * math.clamp((vel - SETTINGS.TrailStart) / 150, 0, 1))
		local j = 1
		for i = 1, n do
			local alvo = h[1].t - cobre * (i - 1) / (n - 1)
			while j < #h - 1 and h[j + 1].t > alvo do j += 1 end
			local a, c = h[j], h[j + 1]
			local u = math.clamp((a.t - alvo) / math.max(a.t - c.t, 1e-4), 0, 1)
			local y = b.p0.Size.Y * (math.clamp(b.f + b.zig[i][2], 0, 1) - 0.5)
			local p = a.cf:PointToWorldSpace(Vector3.new(0, y, 0)):Lerp(c.cf:PointToWorldSpace(Vector3.new(0, y, 0)), u)
			b.atts[i].CFrame = CFrame.new(p + b.zig[i][1])
		end

		local fade = math.clamp((b.vida - b.idade) / b.fade, 0, 1) * math.clamp(b.idade / CFG.FadeEntrada, 0, 1)
			* math.clamp(taAtual / SETTINGS.TrailAlpha, 0, 1)
		local larg = fade * (0.75 + math.abs(math.noise(agora * 20, b.seed)))
		for s = 1, n - 1 do
			local w0 = larg * (1 - 0.8 * (s - 1) / (n - 1))
			local w1 = larg * (1 - 0.8 * s / (n - 1))
			local g, c = b.glow[s], b.core[s]
			g.Width0, g.Width1 = 0.22 * w0, 0.22 * w1
			c.Width0, c.Width1 = 0.07 * w0, 0.07 * w1
			g.Transparency = NumberSequence.new(1 - 0.75 * fade)
			c.Transparency = NumberSequence.new(1 - fade)
			g.Enabled, c.Enabled = true, true
		end
	end

	local function nascer(b, partes, root, correndo, params, rapido, membro)
		b.trilha = false
		b.p0 = partes[rng:NextInteger(1, #partes)]
		b.o0 = naPele(b.p0)
		b.atras = correndo
		b.look = root.CFrame.LookVector
		b.right = root.CFrame.RightVector
		b.rapido = rapido
		local abre = rapido and 1.2 or 1
		b.lado = rng:NextInteger(1, 2) == 1 and -1 or 1
		if membro and membro.lado ~= 0 then b.lado = membro.lado end
		b.membro = membro and membro.nome
		local cimaMin, cimaMax = -1, 0.5
		if membro then cimaMin, cimaMax = membro.cima[1], membro.cima[2] end
		b.abertura = rapido and rand(0.7, 1.3) * CFG.AberturaAlta or 0
		if correndo then
			b.o0 = Vector3.new(b.o0.X, b.o0.Y, b.p0.Size.Z / 2)
		end
		b.prox = 0
		b.corda, b.cordaV = nil, nil
		b.p1, b.o1, b.mundo = nil, nil, nil

		b.normal, b.impacto = nil, false
		b.luz.Enabled = false

		if correndo then
			local origem = b.p0.CFrame:PointToWorldSpace(b.o0)
			b.mundo, b.normal = contato(origem, root, params, b.membro, b.lado)
		end

		if correndo and not b.mundo and root.Position.Y > SETTINGS.DimAltura - 200 then
			local origem = b.p0.CFrame:PointToWorldSpace(b.o0)
			local cf = root.CFrame
			local dir = (cf.RightVector * b.lado * rand(0.2, 0.8) * abre + cf.UpVector * rand(cimaMin, cimaMax)
				+ cf.LookVector * rand(-1.2, -0.3)).Unit
			local alvo = origem + dir * rand(7, 16) * abre
			b.mundo = Vector3.new(alvo.X, math.max(alvo.Y, SETTINGS.DimAltura + 0.1), alvo.Z)
		end

		if correndo and not b.mundo then
			b.vida = 0
			return
		end

		if not b.mundo then
			b.p1 = partes[rng:NextInteger(1, #partes)]
			b.o1 = naPele(b.p1)
			if correndo then
				b.o1 = Vector3.new(b.o1.X, b.o1.Y, b.p1.Size.Z / 2)
			end
		end

		b.c1, b.c2 = randVec(), randVec()
		b.amp = b.mundo and rand(2.5, 5) or rand(0.7, 1.5)
		if rapido then
			b.amp *= 1.1
		end
		b.idade = 0
		b.fade, b.saindo = 0.12, false
		b.vida = b.mundo and rand(0.25, 0.5) or rand(0.18, 0.4)
		if rapido then
			b.vida = rand(0.3, 0.6)
		end
	end

	local function esconder(b)
		for s = 1, CFG.Pontos - 1 do
			b.glow[s].Enabled, b.core[s].Enabled = false, false
		end
		b.vida = 0
		for _, beam in ipairs(b.rbeams) do beam.Enabled = false end
		b.luz.Enabled = false
		b.corda, b.cordaV = nil, nil
	end

	local function desenhar(b, root, agora, chao)
		local A = b.p0.CFrame:PointToWorldSpace(b.o0)
		local B = b.mundo or b.p1.CFrame:PointToWorldSpace(b.o1)
		local dist = (B - A).Magnitude
		if dist > (b.rapido and CFG.Esticar * 4 or CFG.Esticar) then return esconder(b) end

		local centro = root.Position
		local function fora(p, extra)
			local d = (p - centro) * Vector3.new(1, 0, 1)
			return d.Magnitude > 0.05 and d.Unit * extra or Vector3.zero
		end
		local forca = b.mundo and b.amp * 0.15 or b.amp
		local tras = b.atras and -b.look * 1.5 or Vector3.zero
		local C1 = A:Lerp(B, 0.3) + b.c1 * forca + fora(A, 1) + tras
		local C2 = A:Lerp(B, 0.7) + b.c2 * forca + fora(B, 1) + tras

		if b.atras and b.rapido then
			local lado = b.right * b.lado * b.abertura
			C1 += lado
			C2 += lado * 0.8
		end

		local n = CFG.Pontos
		if agora >= b.prox then
			b.prox = agora + rand(0.04, 0.08)
			b.zig = {}
			b.zig[1], b.zig[n] = Vector3.zero, Vector3.zero
			local function quebrar(i, j, amp)
				if j - i < 2 then return end
				local m = (i + j) // 2
				b.zig[m] = b.zig[i]:Lerp(b.zig[j], 0.5) + randVec() * amp
				quebrar(i, m, amp * 0.75)
				quebrar(m, j, amp * 0.75)
			end
			if CFG.Rastejo and b.normal then
				local nrm = b.normal
				local tang = -b.look - nrm * (-b.look):Dot(nrm)
				if tang.Magnitude < 0.1 then tang = b.right - nrm * b.right:Dot(nrm) end
				tang = tang.Unit
				local lat = nrm:Cross(tang)
				local p = B
				for i = 1, 6 do
					b.ratts[i].CFrame = CFrame.new(p)
					p += tang * rand(0.7, 1.6) + lat * rand(-1, 1)
				end
			end
			quebrar(1, n, b.mundo and math.clamp(dist * 0.09, 0.4, 3.5) or 0.4)
		end

		local base = {}
		for i = 1, n do
			local t = (i - 1) / (n - 1)
			local u = 1 - t
			base[i] = A * u^3 + C1 * 3 * u * u * t + C2 * 3 * u * t * t + B * t^3
		end

		local corda = base
		if CFG.Corda then
			if not b.corda then
				b.corda, b.cordaV = {}, {}
				for i = 1, n do
					b.corda[i], b.cordaV[i] = base[i], Vector3.zero
				end
				b.cordaT = agora
			end
			local passo = math.clamp(agora - b.cordaT, 0, 0.1)
			b.cordaT = agora
			local sub = math.max(1, math.ceil(passo / (1 / 60)))
			local h = passo / sub
			local maxDesvio = math.min(CFG.CordaMax, dist * 0.6)
			local x, v = b.corda, b.cordaV
			x[1], x[n] = base[1], base[n]
			v[1], v[n] = Vector3.zero, Vector3.zero
			for _ = 1, sub do
				for i = 2, n - 1 do
					local t = (i - 1) / (n - 1)
					local solta = 1 - 0.55 * math.sin(math.pi * t)
					local k = CFG.CordaRigidez * solta
					v[i] += ((base[i] - x[i]) * k - v[i] * CFG.CordaAmort) * h
					x[i] += v[i] * h
				end
			end
			for i = 2, n - 1 do
				local off = x[i] - base[i]
				if off.Magnitude > maxDesvio then
					x[i] = base[i] + off.Unit * maxDesvio
				end
			end
			corda = x
		end

		local pts = {}
		for i = 1, n do
			local p = corda[i]
			if i > 1 and i < n then
				p += b.zig[i]
				if b.atras then
					local z = (p - centro):Dot(b.look)
					if z > 0 then p = p - b.look * (2 * z) end
				end
				if chao and p.Y < chao + 0.1 then
					p = Vector3.new(p.X, chao + 0.1, p.Z)
				end
			end
			pts[i] = p
		end

		for i = 1, n do
			b.atts[i].CFrame = CFrame.new(pts[i])
		end

		local fade = math.clamp((b.vida - b.idade) / b.fade, 0, 1) * math.clamp(b.idade / CFG.FadeEntrada, 0, 1)
		local larg = fade * (0.75 + math.abs(math.noise(agora * 20, b.seed)))
		for s = 1, n - 1 do
			local w0 = larg * (1 - 0.8 * (s - 1) / (n - 1))
			local w1 = larg * (1 - 0.8 * s / (n - 1))
			local g, c = b.glow[s], b.core[s]
			g.Width0, g.Width1 = 0.22 * w0, 0.22 * w1
			c.Width0, c.Width1 = 0.07 * w0, 0.07 * w1
			g.Transparency = NumberSequence.new(1 - 0.75 * fade)
			c.Transparency = NumberSequence.new(1 - fade)
			g.Enabled, c.Enabled = true, true
		end

		if not b.normal then return end
		if CFG.Rastejo then
			for s, beam in ipairs(b.rbeams) do
				beam.Width0 = 0.14 * larg * (1 - (s - 1) / 6)
				beam.Width1 = 0.14 * larg * (1 - s / 6)
				beam.Transparency = NumberSequence.new(1 - fade)
				beam.Enabled = true
			end
		end
		if CFG.Faiscas then
			if CFG.LuzNoMapa then
				b.luz.Brightness = 2.5 * fade
				b.luz.Enabled = true
			end
			if not b.impacto then
				b.impacto = true
				b.atts[n].CFrame = CFrame.lookAt(B, B + b.normal) * CFrame.Angles(-math.pi / 2, 0, 0)
				b.fx.TimeScale = math.clamp(SpeedForce and SpeedForce.escalaMeus() or 1, 0.05, 1)
				b.fx:Emit(5)
			end
		end
	end

	local SOM = {
		id = "rbxassetid://9116273112",
		idInvertido = nil,
		vol = 0.04,
		tom = 1.4,
		xfade = 0.35,
		fadeEntrada = 0.15,
		fadeSaida = 0.45,
	}
	local somRaios = { faixas = {}, geral = 0, ligado = false, n = 0, t = os.clock() }

	local function iniciarFaixa(root)
		somRaios.n += 1
		local inv = somRaios.n % 2 == 0
		local snd = Instance.new("Sound")
		snd.Name = "FlashRaioSom"
		snd.SoundId = (inv and SOM.idInvertido) or SOM.id
		snd.Volume = 0
		snd.RollOffMaxDistance = 300
		local pitch = Instance.new("PitchShiftSoundEffect")
		pitch.Octave = SOM.tom
		pitch.Parent = snd
		snd.Parent = root
		snd:Play()
		table.insert(somRaios.faixas, { s = snd, inv = inv, real = inv and SOM.idInvertido ~= nil, t0 = os.clock(), proximo = false })
	end

	local function pararSom()
		for _, f in ipairs(somRaios.faixas) do f.s:Destroy() end
		table.clear(somRaios.faixas)
		somRaios.ligado, somRaios.geral = false, 0
	end

	local function atualizarSom(querTocar, root)
		local t = os.clock()
		local dt = t - somRaios.t
		somRaios.t = t

		local alvo = querTocar and 1 or 0
		local passo = dt / (querTocar and SOM.fadeEntrada or SOM.fadeSaida)
		somRaios.geral = somRaios.geral + math.clamp(alvo - somRaios.geral, -passo, passo)

		if querTocar and root and not somRaios.ligado then
			somRaios.ligado, somRaios.n = true, 0
			iniciarFaixa(root)
		elseif not querTocar then
			somRaios.ligado = false
			if somRaios.geral <= 0 then pararSom() return end
		end

		local faixas = somRaios.faixas
		for i = #faixas, 1, -1 do
			local f = faixas[i]
			local snd = f.s
			local len = snd.TimeLength > 0 and snd.TimeLength or 3
			local pos = snd.TimePosition
			local xf = math.min(SOM.xfade, len * 0.4)
			local acabou = (t - f.t0 > 0.5 and not snd.IsPlaying) or (t - f.t0 > len + 3)
			if acabou or not snd.Parent then
				snd:Destroy()
				table.remove(faixas, i)
			else
				local ent = math.clamp(pos / xf, 0, 1)
				local sai = math.clamp((len - pos) / xf, 0, 1)
				local env = math.min(ent, sai)
				if f.inv and not f.real then
					local k = math.clamp(pos / len, 0, 1)
					env = math.min(env * (0.2 + 0.8 * k * k), 1)
					snd.PlaybackSpeed = 0.8 + 0.3 * k
				end
				snd.Volume = SOM.vol * env * somRaios.geral

				if not f.proximo and querTocar and root and pos >= len - xf then
					f.proximo = true
					iniciarFaixa(root)
				end
			end
		end
	end

	local relogio = os.clock()
	local function passo(dt, char, ext)
		if not ext then dt = dt * math.max(SpeedForce and SpeedForce.escalaMeus() or 1, 0.05) end
		relogio += dt
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local partes, grupos = {}, {}
		if char then partes, grupos = partesCorpo(char) end
		local kJog = ext and 1 or math.max(SpeedForce and SpeedForce.escalaJogador() or 1, 0.05)
		local vel = ext and ext.vel or (root and (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude / kJog or 0)
		veloz = vel >= CFG.VelAparecer - (veloz and 5 or 1)

		if (not ext and not ativo) or not root or not hum or hum.Health <= 0 or #partes == 0 then
			modoCorrendo = false
			if not ext then atualizarSom(false) end
			if not escondido then
				for _, b in ipairs(bolts) do esconder(b) end
				escondido = true
			end
			return
		end
		escondido = false

		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { char, player.Character }
		params.IgnoreWater = false

		local frente = ext and ext.frente or (root.AssemblyLinearVelocity:Dot(root.CFrame.LookVector) / kJog)
		local agora = relogio
		local quer = frente > (modoCorrendo and CFG.VelMistura - 5 or CFG.VelMistura)
		if quer ~= modoCorrendo then
			modoCorrendo, tModo = quer, agora
			proxNasc = agora
			for _, m in ipairs(MEMBROS) do m.prox = agora + rand(0, 0.3) end
		end
		local correndo = modoCorrendo
		if not ext then atualizarSom(correndo, root) end
		local rampa = math.clamp((agora - tModo) / CFG.Transicao, 0, 1)
		rampa = rampa * rampa * (3 - 2 * rampa)
		local piso = workspace:Raycast(root.Position, Vector3.new(0, -8, 0), params)

		if correndo and agora >= proxRadar then
			proxRadar = agora + 0.08
			escanear(root, params)
		end

		taAtual = ext and ext.ta or trailAlpha
		local comTrail = CFG.NoTrail and taAtual > 0
		if comTrail then gravar(grupos, agora) else table.clear(hist) end

		local rapido = frente > CFG.VelAlta
		local mistura = math.clamp((vel - CFG.VelMistura) / (CFG.VelAparecer - CFG.VelMistura), 0.15, 1)

		local vivos, porMembro = 0, {}
		for _, b in ipairs(bolts) do
			if b.vida > 0 then
				b.idade += dt
				local deveFicar
				if b.atras then deveFicar = correndo else deveFicar = not veloz end
				if not deveFicar and not b.saindo then
					b.saindo = true
					b.fade = b.atras and CFG.FadeSaida or 0.3
					b.vida = math.min(b.vida, b.idade + rand(0, 0.3) + b.fade)
				end
				if b.idade >= b.vida or (b.trilha and not comTrail) or not b.p0.Parent or (b.p1 and not b.p1.Parent) then
					esconder(b)
				elseif not b.saindo then
					if not b.atras then vivos += 1 end
					if b.membro then porMembro[b.membro] = (porMembro[b.membro] or 0) + 1 end
				end
			end
		end

		local function livre()
			for _, b in ipairs(bolts) do
				if b.vida <= 0 then return b end
			end
			return nil
		end

		if correndo then
			local maximo = math.max(1, math.ceil(CFG.RaiosPorMembro * rampa * mistura))
			for _, m in ipairs(MEMBROS) do
				local lista = grupos[m.nome]
				if lista and agora >= m.prox and (porMembro[m.nome] or 0) < maximo then
					local b = livre()
					if not b then break end
					if comTrail and m.nome ~= "Torso" and rng:NextNumber() < CFG.TrailChance then
						nascerNoTrail(b, lista, m)
					else
						nascer(b, lista, root, true, params, rapido, m)
					end
					if b.vida > 0 then
						b.abertura *= 0.3 + 0.7 * rampa
						m.prox = agora + rand(CFG.PausaMembroMin, CFG.PausaMembroMax) * (1 + (1 - mistura) * 4)
					else
						m.prox = agora + 0.12
					end
				end
			end
		end

		if not veloz and agora >= proxNasc and vivos < CFG.RaiosParado then
			local b = livre()
			if b then
				nascer(b, partes, root, false, params, false)
				proxNasc = agora + rand(0.2, CFG.PausaParado)
			end
		end

		for _, b in ipairs(bolts) do
			if b.vida > 0 then
				if b.trilha then
					desenharTrilha(b, agora, vel)
				else
					desenhar(b, root, agora, piso and piso.Position.Y
						or (root.Position.Y > SETTINGS.DimAltura - 200 and SETTINGS.DimAltura or nil))
				end
			end
		end
	end

	table.insert(conns, RunService.RenderStepped:Connect(function(dt)
		passo(dt, player.Character, nil)
	end))

	local function pintar(lista, cor, nucleo)
		for _, b in ipairs(lista) do
			for s = 1, CFG.Pontos - 1 do
				b.glow[s].Color = ColorSequence.new(cor)
				b.core[s].Color = ColorSequence.new(nucleo)
			end
			for _, beam in ipairs(b.rbeams) do beam.Color = ColorSequence.new(nucleo) end
			b.luz.Color = cor
			b.fx.Color = ColorSequence.new(cor)
		end
	end
	local ghosts = {}
	local function setCor(cor, nucleo)
		CFG.Cor, CFG.Nucleo = cor, nucleo
		pintar(bolts, cor, nucleo)
		for c in pairs(ghosts) do
			if not c.corFixa then pintar(c.bolts, cor, nucleo) end
		end
	end
	local function cores() return CFG.Cor, CFG.Nucleo end

	local function novoContexto(n, cor, nucleo)
		local membros = {}
		for i, m in ipairs(MEMBROS) do membros[i] = { nome = m.nome, lado = m.lado, cima = m.cima, prox = 0 } end
		local c = {
			bolts = criarBolts(n), hist = {}, radar = {}, membros = membros,
			escondido = false, veloz = false, proxNasc = 0, modoCorrendo = false, tModo = 0, proxRadar = 0,
			relogio = os.clock(), corFixa = cor ~= nil,
		}
		if cor then pintar(c.bolts, cor, nucleo or cor) else pintar(c.bolts, CFG.Cor, CFG.Nucleo) end
		ghosts[c] = true
		return c
	end

	local function passoExterno(c, char, dt, ext)
		if not c or not char or not char.Parent then return end
		local sb, sh, sr, sm, se, sv, sp, smc, st, spr, srl, sta =
			bolts, hist, radar, MEMBROS, escondido, veloz, proxNasc, modoCorrendo, tModo, proxRadar, relogio, taAtual
		bolts, hist, radar, MEMBROS = c.bolts, c.hist, c.radar, c.membros
		escondido, veloz, proxNasc, modoCorrendo, tModo, proxRadar, relogio =
			c.escondido, c.veloz, c.proxNasc, c.modoCorrendo, c.tModo, c.proxRadar, c.relogio
		local ok, err = pcall(passo, dt, char, ext)
		c.escondido, c.veloz, c.proxNasc, c.modoCorrendo, c.tModo, c.proxRadar, c.relogio =
			escondido, veloz, proxNasc, modoCorrendo, tModo, proxRadar, relogio
		bolts, hist, radar, MEMBROS = sb, sh, sr, sm
		escondido, veloz, proxNasc, modoCorrendo, tModo, proxRadar, relogio, taAtual = se, sv, sp, smc, st, spr, srl, sta
		if not ok then warn("[Flash] raios do fantasma: " .. tostring(err)) end
	end

	local function destruirContexto(c)
		if not c then return end
		ghosts[c] = nil
		for _, b in ipairs(c.bolts) do
			for _, a in ipairs(b.atts) do a:Destroy() end
			for _, a in ipairs(b.ratts) do a:Destroy() end
		end
		c.bolts = {}
	end


	return {
		setCor = setCor, cores = cores,
		novoContexto = novoContexto, passoExterno = passoExterno, destruirContexto = destruirContexto,
		setActive = function(on) ativo = on end,
		unload = function()
			for _, c in ipairs(conns) do c:Disconnect() end
			pararSom()
			for _, b in ipairs(bolts) do
				for _, a in ipairs(b.atts) do a:Destroy() end
				for _, a in ipairs(b.ratts) do a:Destroy() end
			end
		end,
	}
end)()

local oldGui = GuiParent:FindFirstChild("CustomAnimGui")
if oldGui then oldGui:Destroy() end

local MainGui = Instance.new("ScreenGui")
MainGui.Name = "CustomAnimGui"
MainGui.ResetOnSpawn = false
MainGui.IgnoreGuiInset = true
MainGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
MainGui.Parent = GuiParent

local function make(className, props, parent)
    local obj = Instance.new(className)
    for key, value in pairs(props) do obj[key] = value end
    obj.Parent = parent
    return obj
end
local function round(obj, radius)
    make("UICorner", { CornerRadius = UDim.new(0, radius) }, obj)
end

local ButtonsFrame = make("Frame", {
    Size = UDim2.new(0, 280, 0, 70), Position = UDim2.new(1, -290, 0, 10), BackgroundTransparency = 1,
}, MainGui)
make("UIListLayout", {
    Padding = UDim.new(0, 10), FillDirection = Enum.FillDirection.Horizontal,
    SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Right,
    VerticalAlignment = Enum.VerticalAlignment.Center,
}, ButtonsFrame)

local Skin = (function()
    local FACE_OFF, FACE_ON = Color3.fromRGB(26, 24, 28), Color3.fromRGB(58, 12, 18)
    local BORDA_OFF, BORDA_ON = Color3.fromRGB(120, 18, 28), Color3.fromRGB(235, 45, 60)
    local PROF = 6
    local lista = {}

    local function tween(obj, tempo, props, estilo)
        TweenService:Create(obj, TweenInfo.new(tempo, estilo or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
    end

    local function onda(button)
        local anel = make("Frame", {
            Size = UDim2.new(1, 0, 1, 0), AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0.5, 0), BackgroundTransparency = 1, ZIndex = 1,
        }, button)
        round(anel, 16)
        local traco = make("UIStroke", { Color = BORDA_ON, Thickness = 3 }, anel)
        tween(anel, 0.35, { Size = UDim2.new(1, 22, 1, 22) })
        tween(traco, 0.35, { Transparency = 1, Thickness = 0.5 })
        task.delay(0.4, function() anel:Destroy() end)
    end

    local S = {}

    function S.aplicar(button)
        local texto, imagem = "", ""
        if button:IsA("TextButton") then
            texto, button.Text = button.Text, ""
        else
            imagem, button.Image = button.Image, ""
        end
        button.BackgroundTransparency = 1
        button.AutoButtonColor = false
        local canto = button:FindFirstChildOfClass("UICorner")
        if canto then canto:Destroy() end

        local base = make("Frame", {
            Size = UDim2.new(1, 0, 1, 0), Position = UDim2.new(0, 0, 0, PROF),
            BackgroundColor3 = Color3.fromRGB(62, 8, 15), BorderSizePixel = 0, ZIndex = 2,
        }, button)
        round(base, 14)
        make("UIStroke", { Color = Color3.fromRGB(12, 4, 6), Thickness = 2 }, base)

        local face = make("Frame", {
            Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = FACE_OFF, BorderSizePixel = 0, ZIndex = 3,
        }, button)
        round(face, 14)
        local borda = make("UIStroke", { Color = BORDA_OFF, Thickness = 2.5 }, face)

        if texto ~= "" then
            make("TextLabel", {
                Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = texto,
                TextSize = 26, Font = Enum.Font.GothamBold, TextColor3 = Color3.new(1, 1, 1), ZIndex = 2,
            }, face)
        elseif imagem ~= "" then
            make("ImageLabel", {
                Size = UDim2.new(1, -12, 1, -12), Position = UDim2.new(0, 6, 0, 6),
                BackgroundTransparency = 1, Image = imagem, ZIndex = 2,
            }, face)
        end

        local info = { face = face, borda = borda, ligado = false, segurando = false, mouse = false }
        lista[button] = info

        local function mover(y, tempo, estilo)
            tween(face, tempo, { Position = UDim2.new(0, 0, 0, y) }, estilo)
        end
        local function soltar()
            if not info.segurando then return end
            info.segurando = false
            mover(info.mouse and -2 or 0, 0.25, Enum.EasingStyle.Back)
        end
        function info.pulso()
            if info.segurando then return end
            onda(button)
            mover(PROF, 0.06)
            task.delay(0.09, function()
                if not info.segurando then mover(info.mouse and -2 or 0, 0.25, Enum.EasingStyle.Back) end
            end)
        end

        button.InputBegan:Connect(function(input)
            local tipo = input.UserInputType
            if tipo ~= Enum.UserInputType.MouseButton1 and tipo ~= Enum.UserInputType.Touch then return end
            info.segurando = true
            mover(PROF, 0.06)
            onda(button)
            local conn
            conn = input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    conn:Disconnect()
                    soltar()
                end
            end)
        end)
        button.InputEnded:Connect(function(input)
            local tipo = input.UserInputType
            if tipo == Enum.UserInputType.MouseButton1 or tipo == Enum.UserInputType.Touch then soltar() end
        end)
        button.MouseEnter:Connect(function()
            info.mouse = true
            if not info.segurando then mover(-2, 0.12) end
        end)
        button.MouseLeave:Connect(function()
            info.mouse, info.segurando = false, false
            mover(0, 0.12)
        end)
        return face
    end

    function S.face(button) return lista[button].face end
    function S.animar(button, fn) lista[button].anim = fn end

    function S.ligar(button, on)
        local info = lista[button]
        if not info then return end
        on = on and true or false
        if on ~= info.ligado then
            info.ligado = on
            info.pulso()
            if info.anim then info.anim(on) end
        end
        tween(info.face, 0.2, { BackgroundColor3 = on and FACE_ON or FACE_OFF })
        tween(info.borda, 0.2, { Color = on and BORDA_ON or BORDA_OFF, Thickness = on and 3.5 or 2.5 })
    end

    return S
end)()

local Icones = (function()
    local C = Color3.fromRGB
    local DADOS = {
        traje = {
            {
                {"P",{{13,4},{27,4},{37,11},{33,19},{29,17},{29,36},{11,36},{11,17},{7,19},{3,11}},C(190,30,45),C(100,10,22),1},
                {"L",13,4,27,4,2,C(255,130,140),3},{"L",27,4,37,11,2,C(255,130,140),3},{"L",37,11,33,19,2,C(255,130,140),3},
                {"L",33,19,29,17,2,C(255,130,140),3},{"L",29,17,29,36,2,C(255,130,140),3},{"L",29,36,11,36,2,C(255,130,140),3},
                {"L",11,36,11,17,2,C(255,130,140),3},{"L",11,17,7,19,2,C(255,130,140),3},{"L",7,19,3,11,2,C(255,130,140),3},
                {"L",3,11,13,4,2,C(255,130,140),3},
            },
            {
                {"D",20,20,15,C(255,255,255),1},
            },
            {
                {"P",{{23,13},{15,22},{19,22},{17,28},{25,18},{21,18}},C(255,190,40),C(255,190,40),1},
            },
        },
        flash = {
            {
                {"P",{{23,1},{8,23},{18,23},{14,39},{33,15},{23,15},{29,1}},C(255,255,255),C(255,130,140),1},
                {"L",23,1,8,23,1.8,C(235,45,60),3},
                {"L",8,23,18,23,1.8,C(235,45,60),3},
                {"L",18,23,14,39,1.8,C(235,45,60),3},
                {"L",14,39,33,15,1.8,C(235,45,60),3},
                {"L",33,15,23,15,1.8,C(235,45,60),3},
                {"L",23,15,29,1,1.8,C(235,45,60),3},
                {"L",29,1,23,1,1.8,C(235,45,60),3},
                {"L",4,9,10,9,2,C(150,20,34),3},
                {"L",2,15,8,15,2,C(150,20,34),3},
                {"L",31,28,37,28,2,C(150,20,34),3},
                {"L",28,34,34,34,2,C(150,20,34),3},
            },
        },
        crouch = {
            {
                {"D",25,9,9.5,C(255,255,255),3},
                {"L",22,16,15,26,7.5,C(255,255,255),3},
                {"L",22,17,27,24,4,C(255,130,140),3},
                {"L",27,24,35,21,4,C(255,130,140),3},
                {"L",15,26,26,27,5.5,C(255,255,255),3},
                {"L",26,27,24,35,5,C(255,255,255),3},
                {"L",24,35,29,35,4,C(255,255,255),3},
                {"L",15,26,13,34,5,C(255,130,140),2},
                {"L",13,34,5,34,4.5,C(255,130,140),2},
                {"L",3,39,37,39,2,C(235,45,60),3},
                {"L",5,5,10,10,2.5,C(235,45,60),3},
                {"L",10,10,15,5,2.5,C(235,45,60),3},
                {"L",5,11,10,16,2.5,C(150,20,34),3},
                {"L",10,16,15,11,2.5,C(150,20,34),3},
            },
        },
        burst = {
            {
                {"P",{{20,1},{23.83,10.76},{33.44,6.56},{29.24,16.17},{39,20},{29.24,23.83},{33.44,33.44},{23.83,29.24},{20,39},{16.17,29.24},{6.56,33.44},{10.76,23.83},{1,20},{10.76,16.17},{6.56,6.56},{16.17,10.76}},C(235,45,60),C(150,20,34),1},
                {"L",20,1,23.83,10.76,1.6,C(255,130,140),3},
                {"L",23.83,10.76,33.44,6.56,1.6,C(255,130,140),3},
                {"L",33.44,6.56,29.24,16.17,1.6,C(255,130,140),3},
                {"L",29.24,16.17,39,20,1.6,C(255,130,140),3},
                {"L",39,20,29.24,23.83,1.6,C(255,130,140),3},
                {"L",29.24,23.83,33.44,33.44,1.6,C(255,130,140),3},
                {"L",33.44,33.44,23.83,29.24,1.6,C(255,130,140),3},
                {"L",23.83,29.24,20,39,1.6,C(255,130,140),3},
                {"L",20,39,16.17,29.24,1.6,C(255,130,140),3},
                {"L",16.17,29.24,6.56,33.44,1.6,C(255,130,140),3},
                {"L",6.56,33.44,10.76,23.83,1.6,C(255,130,140),3},
                {"L",10.76,23.83,1,20,1.6,C(255,130,140),3},
                {"L",1,20,10.76,16.17,1.6,C(255,130,140),3},
                {"L",10.76,16.17,6.56,6.56,1.6,C(255,130,140),3},
                {"L",6.56,6.56,16.17,10.76,1.6,C(255,130,140),3},
                {"L",16.17,10.76,20,1,1.6,C(255,130,140),3},
            },
            {
                {"P",{{24.21,9.84},{23.54,16.46},{30.16,15.79},{25,20},{30.16,24.21},{23.54,23.54},{24.21,30.16},{20,25},{15.79,30.16},{16.46,23.54},{9.84,24.21},{15,20},{9.84,15.79},{16.46,16.46},{15.79,9.84},{20,15}},C(255,255,255),C(255,200,205),4},
                {"L",24.21,9.84,23.54,16.46,1,C(255,255,255),5},
                {"L",23.54,16.46,30.16,15.79,1,C(255,255,255),5},
                {"L",30.16,15.79,25,20,1,C(255,255,255),5},
                {"L",25,20,30.16,24.21,1,C(255,255,255),5},
                {"L",30.16,24.21,23.54,23.54,1,C(255,255,255),5},
                {"L",23.54,23.54,24.21,30.16,1,C(255,255,255),5},
                {"L",24.21,30.16,20,25,1,C(255,255,255),5},
                {"L",20,25,15.79,30.16,1,C(255,255,255),5},
                {"L",15.79,30.16,16.46,23.54,1,C(255,255,255),5},
                {"L",16.46,23.54,9.84,24.21,1,C(255,255,255),5},
                {"L",9.84,24.21,15,20,1,C(255,255,255),5},
                {"L",15,20,9.84,15.79,1,C(255,255,255),5},
                {"L",9.84,15.79,16.46,16.46,1,C(255,255,255),5},
                {"L",16.46,16.46,15.79,9.84,1,C(255,255,255),5},
                {"L",15.79,9.84,20,15,1,C(255,255,255),5},
                {"L",20,15,24.21,9.84,1,C(255,255,255),5},
            },
        },
        sf = {
            {
                {"P",{{13,11},{27,11},{20,19}},C(255,255,255),C(255,130,140),1},
                {"P",{{20,28},{28,34},{12,34}},C(255,130,140),C(235,45,60),1},
                {"L",11,6,11,11,2.2,C(235,45,60),3},
                {"L",11,11,18,20,2.2,C(235,45,60),3},
                {"L",18,20,11,29,2.2,C(235,45,60),3},
                {"L",11,29,11,34,2.2,C(235,45,60),3},
                {"L",29,34,29,29,2.2,C(235,45,60),3},
                {"L",29,29,22,20,2.2,C(235,45,60),3},
                {"L",22,20,29,11,2.2,C(235,45,60),3},
                {"L",29,11,29,6,2.2,C(235,45,60),3},
                {"L",20,20,20,29,1.4,C(255,255,255),3},
                {"L",7,4,33,4,4,C(255,255,255),4},
                {"L",7,36,33,36,4,C(255,255,255),4},
            },
        },
        fase = {
            {
                {"L",20,4,20,13,6,C(150,20,34),1},
                {"L",20,27,20,36,6,C(150,20,34),1},
            },
            {
                {"L",4,20,34,20,4,C(255,255,255),3},
                {"L",27,13,35,20,4,C(255,255,255),3},
                {"L",27,27,35,20,4,C(255,255,255),3},
                {"L",5,13,13,13,2,C(235,45,60),3},
                {"L",5,27,13,27,2,C(235,45,60),3},
            },
        },
        lock = {
            {
                {"L",2,2,9,2,2.6,C(235,45,60),3},
                {"L",2,2,2,9,2.6,C(235,45,60),3},
                {"L",2,38,9,38,2.6,C(235,45,60),3},
                {"L",2,38,2,31,2.6,C(235,45,60),3},
                {"L",38,2,31,2,2.6,C(235,45,60),3},
                {"L",38,2,38,9,2.6,C(235,45,60),3},
                {"L",38,38,31,38,2.6,C(235,45,60),3},
                {"L",38,38,38,31,2.6,C(235,45,60),3},
            },
            {
                {"L",15,20,15,13,3.2,C(255,255,255),1},
                {"L",15,13,17.5,10,3.2,C(255,255,255),1},
                {"L",17.5,10,22.5,10,3.2,C(255,255,255),1},
                {"L",22.5,10,25,13,3.2,C(255,255,255),1},
                {"L",25,13,25,20,3.2,C(255,255,255),1},
            },
            {
                {"P",{{12,19},{28,19},{28,33},{12,33}},C(255,255,255),C(255,130,140),3},
                {"L",12,19,28,19,2.6,C(255,255,255),3},
                {"L",28,19,28,33,2.6,C(255,255,255),3},
                {"L",28,33,12,33,2.6,C(255,255,255),3},
                {"L",12,33,12,19,2.6,C(255,255,255),3},
                {"D",20,24,5,C(24,22,26),5},
                {"L",20,25,20,29,2.4,C(24,22,26),5},
            },
        },
    }

    DADOS.subir = { {
        {"L",9,19,20,8,5,C(255,255,255),2}, {"L",20,8,31,19,5,C(255,255,255),2},
        {"L",9,32,20,21,5,C(60,150,255),2}, {"L",20,21,31,32,5,C(60,150,255),2},
    } }
    DADOS.fenda = { {
        {"L",25,2,14,15,7,C(60,150,255),1}, {"L",14,15,25,21,7,C(60,150,255),1}, {"L",25,21,15,38,7,C(60,150,255),1},
        {"L",25,2,14,15,2.6,C(255,255,255),2}, {"L",14,15,25,21,2.6,C(255,255,255),2}, {"L",25,21,15,38,2.6,C(255,255,255),2},
        {"L",4,11,8,13,2,C(130,225,255),2}, {"L",32,9,37,6,2,C(130,225,255),2},
        {"L",3,29,9,27,2,C(130,225,255),2}, {"L",32,29,37,32,2,C(130,225,255),2},
    } }
    DADOS.portal = {
        {
            {"D",20,20,36,C(30,60,170),1}, {"D",20,20,28,C(60,150,255),2},
            {"D",20,20,22,C(8,14,45),3},
        },
        {
            {"D",20,3,6,C(255,255,255),4}, {"D",34.7,28.5,4.5,C(150,95,255),4}, {"D",5.3,28.5,4.5,C(130,225,255),4},
        },
        { {"D",20,20,8,C(200,240,255),5} },
    }

    local function bloco(pai, x, y, w, h, cor, z, rot, redondo)
        local f = make("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(x / 40, 0, y / 40, 0),
            Size = UDim2.new(w / 40, 0, h / 40, 0), Rotation = rot or 0,
            BackgroundColor3 = cor, BorderSizePixel = 0, ZIndex = z,
        }, pai)
        if redondo then make("UICorner", { CornerRadius = UDim.new(1, 0) }, f) end
    end

    local desenhar = {
        L = function(pai, p)
            local dx, dy, w = p[4] - p[2], p[5] - p[3], p[6]
            bloco(pai, (p[2] + p[4]) / 2, (p[3] + p[5]) / 2, math.sqrt(dx * dx + dy * dy) + w, w,
                p[7], p[8], math.deg(math.atan2(dy, dx)), true)
        end,
        D = function(pai, p) bloco(pai, p[2], p[3], p[4], p[4], p[5], p[6], 0, true) end,
        P = function(pai, p)
            local pts, topo, fundo = p[2], 40, 0
            for _, v in ipairs(pts) do topo, fundo = math.min(topo, v[2]), math.max(fundo, v[2]) end
            local passo = 0.8
            for y = topo + passo / 2, fundo, passo do
                local xs = {}
                for i, a in ipairs(pts) do
                    local b = pts[i % #pts + 1]
                    if (a[2] <= y) ~= (b[2] <= y) then
                        table.insert(xs, a[1] + (y - a[2]) / (b[2] - a[2]) * (b[1] - a[1]))
                    end
                end
                table.sort(xs)
                local cor = p[3]:Lerp(p[4], (y - topo) / (fundo - topo))
                for i = 1, #xs - 1, 2 do
                    bloco(pai, (xs[i] + xs[i + 1]) / 2, y, xs[i + 1] - xs[i], passo + 0.3, cor, p[5])
                end
            end
        end,
    }

    local function tween(obj, tempo, props, estilo, repetir, volta)
        local t = TweenService:Create(obj, TweenInfo.new(tempo, estilo or Enum.EasingStyle.Quad,
            Enum.EasingDirection.Out, repetir or 0, volta or false), props)
        t:Play()
        return t
    end

    local I = {}

    function I.desenhar(pai, nome)
        local grupos = {}
        for g, lista in ipairs(DADOS[nome]) do
            grupos[g] = make("Frame", {
                Size = UDim2.fromScale(1, 1), AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, ZIndex = g,
            }, pai)
            for _, p in ipairs(lista) do desenhar[p[1]](grupos[g], p) end
        end
        return grupos
    end

    function I.aplicar(button, nome)
        local tela = make("Frame", {
            Size = UDim2.new(0, 40, 0, 40), AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0.5, 0), BackgroundTransparency = 1, ZIndex = 2,
        }, Skin.face(button))
        local escala = make("UIScale", {}, tela)
        local grupos = {}
        for g, lista in ipairs(DADOS[nome]) do
            grupos[g] = make("Frame", {
                Size = UDim2.new(1, 0, 1, 0), AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0.5, 0, 0.5, 0), BackgroundTransparency = 1, ZIndex = g,
            }, tela)
            for _, p in ipairs(lista) do desenhar[p[1]](grupos[g], p) end
        end
        if nome == "lock" then grupos[2].Position = UDim2.new(0.5, 0, 0.4, 0) end

        local loop = nil
        Skin.animar(button, function(on)
            if loop then loop:Cancel() loop = nil end
            escala.Scale = 0.6
            tween(escala, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
            if nome == "lock" then
                tween(grupos[1], 0.4, { Rotation = on and 90 or 0, Size = UDim2.new(on and 0.9 or 1, 0, on and 0.9 or 1, 0) }, Enum.EasingStyle.Back)
                tween(grupos[2], 0.3, { Position = UDim2.new(0.5, 0, on and 0.5 or 0.4, 0) }, Enum.EasingStyle.Back)
            elseif nome == "flash" then
                if on then loop = tween(escala, 0.35, { Scale = 1.12 }, Enum.EasingStyle.Sine, -1, true) end
            elseif nome == "burst" then
                grupos[1].Rotation = 0
                if on then loop = tween(grupos[1], 2, { Rotation = 45 }, Enum.EasingStyle.Linear, -1) end
            elseif nome == "sf" then
                tela.Rotation = 0
                if on then loop = tween(tela, 1.2, { Rotation = 180 }, Enum.EasingStyle.Back, -1) end
            elseif nome == "crouch" then
                tween(grupos[1], 0.3, { Position = UDim2.new(0.5, 0, on and 0.54 or 0.5, 0) }, Enum.EasingStyle.Back)
            end
        end)
    end

    return I
end)()

local function createActionButton(icone, layoutOrder)
    local button = make("ImageButton", { Size = UDim2.new(0, 55, 0, 55), LayoutOrder = layoutOrder }, ButtonsFrame)
    Skin.aplicar(button)
    Icones.aplicar(button, icone)
    return button
end

local crouchButton = createActionButton("crouch", 2)

local flashButton = make("TextButton", {
    Size = UDim2.new(0, 55, 0, 55), BackgroundColor3 = Color3.fromRGB(35, 35, 45),
    Text = "", TextSize = 28, Font = Enum.Font.GothamBold,
    TextColor3 = Color3.new(1, 1, 1), LayoutOrder = 4,
}, ButtonsFrame)
Skin.aplicar(flashButton)
Icones.aplicar(flashButton, "flash")

local burstButton = make("TextButton", {
    Size = UDim2.new(0, 55, 0, 55), BackgroundColor3 = Color3.fromRGB(35, 35, 45),
    Text = "", TextSize = 28, Font = Enum.Font.GothamBold,
    TextColor3 = Color3.new(1, 1, 1),
    AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, 12),
}, crouchButton)
Skin.aplicar(burstButton)
Icones.aplicar(burstButton, "burst")

local sfButton = make("TextButton", {
    Size = UDim2.new(0, 55, 0, 55), BackgroundColor3 = Color3.fromRGB(35, 35, 45),
    Text = "", TextSize = 28, Font = Enum.Font.GothamBold,
    TextColor3 = Color3.new(1, 1, 1), LayoutOrder = 3,
}, ButtonsFrame)
Skin.aplicar(sfButton)
Icones.aplicar(sfButton, "sf")

local function updateButtonVisuals()
    Skin.ligar(sfButton, SpeedForce and SpeedForce.ligado())
    Skin.ligar(burstButton, Arrancada.armada or Arrancada.turbo)
    Skin.ligar(flashButton, SETTINGS.FlashMode)
    Skin.ligar(crouchButton, SETTINGS.CrouchEnabled)
end

crouchButton.MouseButton1Click:Connect(function()
    if not SETTINGS.Enabled then return end
    if Arrancada.armada then Arrancada.cancelar() end
    SETTINGS.CrouchEnabled = not SETTINGS.CrouchEnabled
    setAnims()
    updateButtonVisuals()
end)

local showSpeedPanel, updateSpeedPanel
do
    local TRACOS = 31
    local APAGADO = Color3.fromRGB(52, 24, 30)
    local HIDDEN_POS = UDim2.new(1, 220, 0.52, 0)
    local SHOWN_POS = UDim2.new(1, -14, 0.52, 0)

    local root = make("Frame", {
        Name = "SpeedContainer", Size = UDim2.new(0, 150, 0, 208), AnchorPoint = Vector2.new(1, 0.5),
        Position = HIDDEN_POS, BackgroundTransparency = 1, Visible = false,
    }, MainGui)
    local escala = make("UIScale", {}, root)

    local function disco(tam, pos, cor, z, pai)
        local f = make("Frame", {
            Size = UDim2.new(0, tam, 0, tam), AnchorPoint = Vector2.new(0.5, 0.5), Position = pos,
            BackgroundColor3 = cor, BorderSizePixel = 0, ZIndex = z,
        }, pai)
        round(f, tam)
        return f
    end

    disco(150, UDim2.new(0, 75, 0, 81), Color3.fromRGB(62, 8, 15), 1, root)
    local face = disco(150, UDim2.new(0, 75, 0, 75), Color3.fromRGB(24, 22, 26), 2, root)
    local borda = make("UIStroke", { Color = Color3.fromRGB(120, 18, 28), Thickness = 3 }, face)
    local miolo = disco(96, UDim2.new(0.5, 0, 0.5, 0), Color3.fromRGB(14, 12, 15), 2, face)
    make("UIStroke", { Color = Color3.fromRGB(70, 12, 20), Thickness = 2 }, miolo)

    local tracos = {}
    for n = 1, TRACOS do
        local ang = -135 + (n - 1) * 270 / (TRACOS - 1)
        local rad = math.rad(ang)
        local grande = (n - 1) % 5 == 0
        local raio = grande and 62 or 64
        tracos[n] = make("Frame", {
            Size = UDim2.new(0, grande and 4 or 3, 0, grande and 14 or 10),
            AnchorPoint = Vector2.new(0.5, 0.5), Rotation = ang,
            Position = UDim2.new(0.5, math.sin(rad) * raio, 0.5, -math.cos(rad) * raio),
            BackgroundColor3 = APAGADO, BorderSizePixel = 0, ZIndex = 3,
        }, face)
        round(tracos[n], 2)
    end

    local ponteiro = make("Frame", {
        Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Rotation = -135, ZIndex = 4,
    }, face)
    local agulha = make("Frame", {
        Size = UDim2.new(0, 4, 0, 18), AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 20), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
    }, ponteiro)
    round(agulha, 4)
    make("UIStroke", { Color = Color3.fromRGB(235, 45, 60), Thickness = 1.5 }, agulha)

    local function texto(y, alt, tam, fonte, cor, t)
        return make("TextLabel", {
            Size = UDim2.new(1, 0, 0, alt), Position = UDim2.new(0, 0, 0, y), BackgroundTransparency = 1,
            Text = t, TextSize = tam, Font = fonte, TextColor3 = cor, ZIndex = 5,
        }, face)
    end
    local numero = texto(56, 34, 34, Enum.Font.Michroma, Color3.new(1, 1, 1), "0")
    numero.TextScaled = true
    numero.Size, numero.Position = UDim2.new(0, 78, 0, 28), UDim2.new(0.5, -39, 0, 58)
    texto(88, 14, 11, Enum.Font.GothamBold, Color3.fromRGB(235, 45, 60), "KM/H")
    local marcha = texto(118, 14, 10, Enum.Font.GothamBlack, Color3.fromRGB(150, 110, 115), "FLASH")

    local function seta(simbolo, x, direction)
        local button = make("TextButton", {
            Size = UDim2.new(0, 66, 0, 40), Position = UDim2.new(0, x, 0, 162), Text = simbolo,
        }, root)
        Skin.aplicar(button)
        local function release()
            if holdDirection == direction then holdDirection = 0 end
        end
        button.MouseButton1Down:Connect(function()
            holdDirection, holdTimer = direction, 0
            changeSpeed(direction)
        end)
        button.MouseButton1Up:Connect(release)
        button.MouseLeave:Connect(release)
        button.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Touch then release() end
        end)
    end
    seta("▼", 4, -1)
    seta("▲", 80, 1)

    local speedTween = nil
    function showSpeedPanel(show)
        if speedTween then speedTween:Cancel() end
        if show then
            local cam = Workspace.CurrentCamera
            escala.Scale = math.clamp((cam and cam.ViewportSize.Y or 600) / 600, 0.68, 1)
            root.Visible = true
        end
        speedTween = TweenService:Create(root,
            TweenInfo.new(show and 0.6 or 0.4, show and Enum.EasingStyle.Back or Enum.EasingStyle.Quint,
                show and Enum.EasingDirection.Out or Enum.EasingDirection.In),
            { Position = show and SHOWN_POS or HIDDEN_POS })
        speedTween.Completed:Once(function(state)
            if not show and state == Enum.PlaybackState.Completed then root.Visible = false end
        end)
        speedTween:Play()
    end

    function updateSpeedPanel()
        if not root.Visible then return end
        local value = math.floor(shownSpeed / 2 + 0.5) * 2
        local frac = math.clamp(value / SETTINGS.MaxSpeed, 0, 1)
        local cor, nome
        if value < 90 then cor, nome = Color3.fromRGB(160, 28, 40), "FLASH"
        elseif value < 300 then cor, nome = Color3.fromRGB(235, 45, 60), "SPRINT"
        elseif value < 600 then cor, nome = Color3.fromRGB(255, 95, 50), "SUPER"
        else cor, nome = Color3.fromRGB(255, 190, 150), "MACH" end

        local acesos = math.floor(frac * TRACOS + 0.5)
        for n, traco in ipairs(tracos) do
            traco.BackgroundColor3 = n <= acesos and cor or APAGADO
        end
        ponteiro.Rotation = -135 + frac * 270
        numero.Text = tostring(value)
        marcha.Text = nome
        marcha.TextColor3 = cor

        local pulso = value >= 600 and (0.5 + 0.5 * math.sin(os.clock() * 14)) or 0
        borda.Color = Color3.fromRGB(120, 18, 28):Lerp(Color3.fromRGB(255, 70, 80), pulso)
        borda.Thickness = 3 + pulso * 1.5
        numero.Rotation = value >= 600 and math.sin(os.clock() * 45) * 1.5 or 0
    end
end

local function toggleFlashMode()
    if not Humanoid then return end
    local on = not SETTINGS.FlashMode
    if not on then
        Arrancada.turbo = false
        if Arrancada.armada then Arrancada.cancelar() end
        if SpeedForce then SpeedForce.desligar() end
    end
    SETTINGS.FlashMode = on
    speedEquipped = on
    holdDirection = 0
    if on then
        rampRate = 0
        speedValue = SETTINGS.FlashStartSpeed
    else
        rampRate = math.max(speedValue - baseSpeed, 0) / SETTINGS.ResetTime
    end
    Raios.setActive(on)
    showSpeedPanel(on)
    updateButtonVisuals()
    setAnims()
end

function Arrancada.cancelar()
    Arrancada.armada, Arrancada.parado = false, false
    stopTrack(Arrancada.pose, 0.15)
    Arrancada.pose = nil
    updateButtonVisuals()
end

local MALHA_ID = "rbxassetid://10691561431"
task.spawn(function()
    local tentativas = {
        { "ReplicatedStorage", function()
            local modulo = game:GetService("ReplicatedStorage"):FindFirstChild("BubbleModule")
            return modulo and modulo:FindFirstChild("Mesh")
        end },
        { "arquivo BubbleModule.rbxm", function()
            if not (getcustomasset and isfile and writefile and readfile) then return nil end
            local NOME = "BubbleModule.rbxm"
            local function valido(dados) return type(dados) == "string" and dados:sub(1, 8) == "<roblox!" end

            local okLer, atual = pcall(readfile, NOME)
            if not (isfile(NOME) and okLer and valido(atual)) then
                local URLS = {
                    "https://github.com/hatsunemiku51111-cloud/SCRIPT/raw/refs/heads/main/BubbleModule.rbxm",
                    "https://raw.githubusercontent.com/hatsunemiku51111-cloud/SCRIPT/main/BubbleModule.rbxm",
                }
                local httpReq = request or http_request or (syn and syn.request) or (http and http.request)
                local baixado
                for _, url in ipairs(URLS) do
                    local ok, dados = pcall(function() return game:HttpGet(url) end)
                    if not (ok and valido(dados)) and httpReq then
                        local ok2, resp = pcall(httpReq, { Url = url, Method = "GET" })
                        dados = ok2 and resp and (resp.Body or resp.body) or nil
                        ok = ok2
                    end
                    if ok and valido(dados) then baixado = dados break end
                end
                if not baixado then return nil end
                pcall(writefile, NOME, baixado)
                if not isfile(NOME) then return nil end
            end

            for _, obj in ipairs(game:GetObjects(getcustomasset(NOME))) do
                local malha = obj:IsA("MeshPart") and obj or obj:FindFirstChildWhichIsA("MeshPart", true)
                if malha then return malha end
            end
        end },
        { "ID da malha", function()
            return game:GetService("AssetService"):CreateMeshPartAsync(Content.fromUri(MALHA_ID))
        end },
    }
    for _, t in ipairs(tentativas) do
        local ok, malha = pcall(t[2])
        if ok and malha then
            Arrancada.molde = malha:Clone()
            print("[Flash] bolha carregada por: " .. t[1])
            return
        end
    end
    warn("[Flash] MeshPart da bolha não carregou; usando SpecialMesh")
end)

function Arrancada.bolha(cf, inicio, fim, transparencia, tempo)
    tempo = tempo / math.max(SpeedForce and SpeedForce.escalaMeus() or 1, 0.05)
    local info = TweenInfo.new(tempo, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
    local parte, malha
    if Arrancada.molde then
        parte = Arrancada.molde:Clone()
        parte.Size = inicio
    else
        parte = make("Part", { Size = inicio }, nil)
        malha = make("SpecialMesh", {
            MeshType = Enum.MeshType.FileMesh, MeshId = MALHA_ID, Scale = inicio / 2,
        }, parte)
    end
    parte.Name = "FlashBubble"
    parte.Material = Enum.Material.Glass
    parte.Anchored, parte.Massless = true, true
    parte.CanCollide, parte.CanQuery, parte.CanTouch, parte.CastShadow = false, false, false, false
    parte.Transparency = transparencia
    parte.CFrame = cf
    make("Highlight", { Enabled = false }, parte)
    parte.Parent = Workspace
    game:GetService("Debris"):AddItem(parte, tempo)

    TweenService:Create(parte, info, { Transparency = 1, Size = fim }):Play()
    if malha then TweenService:Create(malha, info, { Scale = fim / 2 }):Play() end
    return parte
end

function Arrancada.detritos(origem, direcao)
    local kEf = math.max(SpeedForce and SpeedForce.escalaMeus() or 1, 0.05)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { Character }
    params.IgnoreWater = true
    params.RespectCanCollide = true
    local lado = direcao:Cross(Vector3.yAxis)

    for _ = 1, SETTINGS.DebrisAmount do
        local ponto = origem + lado * (math.random() - 0.5) * 9 - direcao * math.random() * 6
        local hit = Workspace:Raycast(ponto, Vector3.new(0, -10, 0), params)
        if hit then
            local chao = hit.Instance
            local tamanho = 0.35 + math.random() * 1.1
            local pedaco = make("Part", {
                Name = "FlashDebris", Material = hit.Material,
                Size = Vector3.new(tamanho, tamanho * (0.4 + math.random() * 0.6), tamanho * (0.6 + math.random() * 0.5)),
                CFrame = CFrame.new(hit.Position + Vector3.yAxis * (tamanho / 2 + 0.2))
                    * CFrame.Angles(math.random() * 6, math.random() * 6, math.random() * 6),
                CanQuery = false, CanTouch = false,
            }, nil)
            if chao:IsA("Terrain") then
                pcall(function() pedaco.Color = chao:GetMaterialColor(hit.Material) end)
            else
                pedaco.Color = chao.Color
                pcall(function() pedaco.MaterialVariant = chao.MaterialVariant end)
            end
            pedaco.Parent = Workspace
            pedaco.AssemblyLinearVelocity = -direcao * math.random(30, 85)
                + Vector3.yAxis * math.random(20, 55) + lado * math.random(-22, 22)
            pedaco.AssemblyAngularVelocity = Vector3.new(math.random(-15, 15), math.random(-15, 15), math.random(-15, 15))
            task.delay(1.6 / kEf, function()
                if pedaco.Parent then
                    TweenService:Create(pedaco, TweenInfo.new(0.6 / kEf), { Transparency = 1 }):Play()
                end
            end)
            game:GetService("Debris"):AddItem(pedaco, 2.3 / kEf)
        end
    end
end

function Arrancada.anel(cf, cor, raioInicial, raioFinal, tempo)
    tempo = tempo / math.max(SpeedForce and SpeedForce.escalaMeus() or 1, 0.05)
    local PARTES = 28
    local info = TweenInfo.new(tempo, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
    local function posicao(i, raio)
        return cf * CFrame.Angles(0, 0, i / PARTES * math.pi * 2) * CFrame.new(0, raio, 0)
    end
    local function comprimento(raio)
        return 2 * math.pi * raio / PARTES * 1.1
    end
    for i = 1, PARTES do
        local pedaco = make("Part", {
            Name = "FlashBoom", Material = Enum.Material.Neon, Color = cor, Transparency = 0.25,
            Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false,
            Size = Vector3.new(comprimento(raioInicial), 0.45, 0.3), CFrame = posicao(i, raioInicial),
        }, Workspace)
        TweenService:Create(pedaco, info, {
            Size = Vector3.new(comprimento(raioFinal), 0.05, 0.05),
            CFrame = posicao(i, raioFinal), Transparency = 1,
        }):Play()
        game:GetService("Debris"):AddItem(pedaco, tempo)
    end
end

function Arrancada.estrondo(root, direcao)
    local Debris = game:GetService("Debris")
    local kEf = math.max(SpeedForce and SpeedForce.escalaMeus() or 1, 0.05)

    for _, id in ipairs({ SETTINGS.ShockSoundId, SETTINGS.DashSoundId }) do
        local som = make("Sound", { SoundId = id, Volume = SETTINGS.BoomVolume, RollOffMaxDistance = 400 }, root)
        som:Play()
        Debris:AddItem(som, 10)
    end

    direcao = Vector3.new(direcao.X, 0, direcao.Z).Unit
    local origem = root.Position - direcao * 3.5
    local cf = CFrame.lookAt(origem, origem + direcao)

    Arrancada.bolha(cf, Vector3.one * 4, Vector3.one * 40, 0, 0.6)

    Arrancada.bolha(cf, Vector3.one * 5, Vector3.one * 22, 0.1, 0.55)

    Arrancada.detritos(origem, direcao)
    Arrancada.anel(cf, select(2, Raios.cores()), 2.5, 14, 0.45)
    Arrancada.anel(cf * CFrame.new(0, 0, 1.5), (Raios.cores()), 2, 19, 0.65)

    local clarao = make("ColorCorrectionEffect", {
        Brightness = 0.45, TintColor = Color3.fromRGB(255, 230, 170),
    }, Lighting)
    TweenService:Create(clarao, TweenInfo.new(0.4 / kEf), { Brightness = 0, TintColor = Color3.new(1, 1, 1) }):Play()
    Debris:AddItem(clarao, 0.5 / kEf)

    fovPunch = 30
    Arrancada.tremorDur = SETTINGS.ShakeDuration / kEf
    Arrancada.tremorAte = os.clock() + Arrancada.tremorDur
end

function Arrancada.encerrar()
    if not Arrancada.turbo then return end
    Arrancada.turbo = false
    rampRate = 0
    if SETTINGS.TurboResetaVelocidade then speedValue = SETTINGS.FlashStartSpeed end
    updateMovementStats(true)
    updateButtonVisuals()
end

function Arrancada.disparar(root, direcao)
    Arrancada.cancelar()
    Arrancada.turbo = true
    updateButtonVisuals()
    speedValue, rampRate = SETTINGS.BurstSpeed, 0
    updateMovementStats(true)
    local v = root.AssemblyLinearVelocity
    local impulso = direcao.Unit * SETTINGS.BurstSpeed * (SpeedForce and SpeedForce.escalaJogador() or 1)
    root.AssemblyLinearVelocity = Vector3.new(impulso.X, v.Y, impulso.Z)
    Arrancada.estrondo(root, direcao)
end

function Arrancada.alternar()
    if Arrancada.ocupado then return end
    if Arrancada.armada or Arrancada.turbo then
        Arrancada.ocupado = true
        Arrancada.cancelar()
        Arrancada.turbo = false
        speedValue, rampRate = baseSpeed, 0
        if SETTINGS.FlashMode then toggleFlashMode() end
        updateMovementStats(true)
        updateButtonVisuals()
        Arrancada.ocupado = false
        return
    end
    if not Humanoid then return end

    Arrancada.ocupado = true
    if SETTINGS.CrouchEnabled then
        SETTINGS.CrouchEnabled = false
        setAnims()
    end
    if not SETTINGS.FlashMode then toggleFlashMode() end
    Arrancada.ocupado = false
    if not Humanoid or not SETTINGS.FlashMode then return end

    local pose = loadAnim(ID_CONFIG.ChargePose)
    if not pose then return end
    resetIdleVariant()
    isIdle = false
    pose.Looped = true
    pose.Priority = Enum.AnimationPriority.Action4
    pose:Play(0.25)
    Arrancada.pose, Arrancada.armada, Arrancada.parado = pose, true, false
    updateMovementStats(true)
    local raiz = Humanoid and Humanoid.RootPart
    if raiz then
        local v = raiz.AssemblyLinearVelocity
        raiz.AssemblyLinearVelocity = Vector3.new(0, v.Y, 0)
    end
    updateButtonVisuals()
end

function Arrancada.atualizar(root)
    if Arrancada.turbo then
        if Humanoid.MoveDirection.Magnitude < 0.1 then Arrancada.encerrar() end
        return
    end
    if not Arrancada.armada then return end
    local direcao = Humanoid.MoveDirection
    if direcao.Magnitude < 0.1 then
        Arrancada.parado = true
    elseif Arrancada.parado then
        Arrancada.disparar(root, direcao)
    end
end

burstButton.MouseButton1Click:Connect(Arrancada.alternar)

flashButton.MouseButton1Click:Connect(toggleFlashMode)
keep(UIS.InputBegan:Connect(function(input, gameProcessed)
    if not gameProcessed and input.KeyCode == Enum.KeyCode.V then toggleFlashMode() end
end))

SpeedForce = (function()
    local ativo, voltando = false, false
    local escala, escalaAplicada = 1, 1
    local lag = 0
    local itens, ordem = {}, {}
    local modelos = {}
    local humOrig = setmetatable({}, { __mode = "k" })
    local emissores = setmetatable({}, { __mode = "k" })
    local sons = setmetatable({}, { __mode = "k" })
    local meus = setmetatable({}, { __mode = "k" })
    local reservadas = setmetatable({}, { __mode = "k" })
    local ultSons = 0
    local ligacoes = {}
    local pasta, correcao, ligacao
    local varrendo = false
    local ultSync = 0
    local gravOrig = nil
    local animBase = setmetatable({}, { __mode = "k" })

    local function escalaJogador()
        if not (ativo or voltando) and escala >= 0.999 then return 1 end
        local frac = math.clamp(speedValue / SETTINGS.SFVelRef, 0, 1)
        return math.clamp(escala * (1 + SETTINGS.SFVantagem * frac), escala, 1)
    end

    local function escalaAnim()
        if not (ativo or voltando) and escala >= 0.999 then return 1 end
        local k = math.clamp((1 - escala) / (1 - SETTINGS.SFEscala), 0, 1)
        return 1 - (1 - SETTINGS.SFAnimEscala) * k
    end

    local function escalaMeus()
        if not (ativo or voltando) and escala >= 0.999 then return 1 end
        local k = math.clamp((1 - escala) / (1 - SETTINGS.SFEscala), 0, 1)
        return 1 - (1 - SETTINGS.SFMeusEscala) * k
    end

    local function meuEfeito(inst)
        if Character and inst:IsDescendantOf(Character) then return true end
        local cam = Workspace.CurrentCamera
        if cam and inst:IsDescendantOf(cam) then return true end
        local bp = Player:FindFirstChildOfClass("Backpack")
        if bp and inst:IsDescendantOf(bp) then return true end
        if GuiParent and inst:IsDescendantOf(GuiParent) then return true end
        local parte = inst:FindFirstAncestorWhichIsA("BasePart")
        return parte ~= nil and parte.Name:sub(1, 5) == "Flash"
    end

    local function nosso(inst)
        if Character and inst:IsDescendantOf(Character) then return true end
        if pasta and inst:IsDescendantOf(pasta) then return true end
        local cam = Workspace.CurrentCamera
        if cam and inst:IsDescendantOf(cam) then return true end
        if inst:IsA("BasePart") and inst.Name:sub(1, 5) == "Flash" then return true end
        return false
    end

    local function ehPersonagem(part)
        local m = part:FindFirstAncestorOfClass("Model")
        return m ~= nil and m:FindFirstChildOfClass("Humanoid") ~= nil
    end

    local function criarFantasma(real)
        local ok, g = pcall(function() return real:Clone() end)
        if not ok or not g then return nil end
        for _, d in ipairs(g:GetDescendants()) do
            if d:IsA("JointInstance") or d:IsA("WeldConstraint") or d:IsA("Constraint")
                or d:IsA("LuaSourceContainer") or d:IsA("Sound") or d:IsA("ParticleEmitter")
                or d:IsA("Beam") or d:IsA("Trail") or d:IsA("BillboardGui") or d:IsA("SurfaceGui") then
                d:Destroy()
            end
        end
        g.Anchored, g.CanCollide, g.CanQuery, g.CanTouch, g.Massless = true, false, false, false, true
        g.LocalTransparencyModifier = 0
        return g
    end

    local function amostra(it, t, cf)
        local n = it.n + 1
        it.n = n
        it.t[n], it.cf[n] = t, cf
    end

    local function adicionar(real, novo)
        if itens[real] or not real:IsA("BasePart") or not real.Parent then return end
        if #ordem >= SETTINGS.SFMaxPartes or nosso(real) then return end
        local g = criarFantasma(real)
        if not g then return end
        local agora = os.clock()
        local it = {
            real = real, ghost = g, t = {}, cf = {}, n = 0, i = 1,
            orig = real.LocalTransparencyModifier, novo = novo, t0 = agora,
            ult = real.CFrame, tUlt = agora, parado = false, visivel = false,
        }
        amostra(it, agora, it.ult)
        itens[real] = it
        ordem[#ordem + 1] = it
        real.LocalTransparencyModifier = 1
        if pasta then g.Parent = pasta; it.visivel = true end
    end

    local function remover(it)
        itens[it.real] = nil
        if it.real.Parent then it.real.LocalTransparencyModifier = it.orig end
        it.ghost:Destroy()
    end

    local function adotarModelo(model, novo)
        if modelos[model] or model == Character then return end
        modelos[model] = true
        local h = model:FindFirstChildOfClass("Humanoid")
        if h then
            humOrig[h] = h.DisplayDistanceType
            h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
        end
        for _, d in ipairs(model:GetDescendants()) do
            if d:IsA("BasePart") then adicionar(d, novo) end
        end
    end

    local function aplicarEmissor(e)
        if emissores[e] ~= nil then return end
        if pasta and e:IsDescendantOf(pasta) then return end
        local ok, v = pcall(function() return e.TimeScale end)
        if not ok then return end
        emissores[e] = v
        meus[e] = meuEfeito(e) or nil
        pcall(function() e.TimeScale = v * (meus[e] and escalaMeus() or escala) end)
    end

    local function aplicarSom(s)
        if sons[s] ~= nil then return end
        if pasta and s:IsDescendantOf(pasta) then return end
        local base = s.PlaybackSpeed
        meus[s] = meuEfeito(s) or nil
        local novo = math.max(base * (meus[s] and escalaMeus() or escala), 0.05)
        sons[s] = { base = base, ap = novo }
        s.PlaybackSpeed = novo
    end

    local function sincronizar(novo)
        local root = Character and Character:FindFirstChild("HumanoidRootPart")
        if not root then return end
        for _, plr in ipairs(Players:GetPlayers()) do
            local c = plr ~= Player and plr.Character
            if c and c.Parent and c:FindFirstChild("HumanoidRootPart")
                and (c.HumanoidRootPart.Position - root.Position).Magnitude <= SETTINGS.SFRaio then
                adotarModelo(c, novo)
            end
        end
        for m in pairs(modelos) do
            if not m.Parent then
                modelos[m] = nil
            else
                for _, d in ipairs(m:GetDescendants()) do
                    if d:IsA("BasePart") and not itens[d] then adicionar(d, true) end
                end
            end
        end
    end

    local function varrer()
        if varrendo then return end
        varrendo = true
        task.spawn(function()
            local root = Character and Character:FindFirstChild("HumanoidRootPart")
            local origem = root and root.Position or Vector3.zero
            local raio = SETTINGS.SFRaio
            local soltas, n = {}, 0
            for _, d in ipairs(Workspace:GetDescendants()) do
                n += 1
                if n % 500 == 0 then
                    task.wait()
                    if not ativo then varrendo = false return end
                end
                if d.Parent then
                    if d:IsA("ParticleEmitter") then
                        aplicarEmissor(d)
                    elseif d:IsA("Sound") then
                        aplicarSom(d)
                    elseif d:IsA("Humanoid") then
                        local m = d.Parent
                        if m:IsA("Model") and m ~= Character then
                            local ok, pv = pcall(function() return m:GetPivot().Position end)
                            if ok and (pv - origem).Magnitude <= raio then adotarModelo(m, false) end
                        end
                    elseif d:IsA("BasePart") and not d.Anchored then
                        local dist = (d.Position - origem).Magnitude
                        if dist <= raio then soltas[#soltas + 1] = { d, dist } end
                    end
                end
            end
            for _, cont in ipairs({ Player:FindFirstChildOfClass("Backpack"), game:GetService("SoundService") }) do
                if cont then
                    for _, d in ipairs(cont:GetDescendants()) do
                        if d:IsA("Sound") then aplicarSom(d) end
                    end
                end
            end
            table.sort(soltas, function(a, b) return a[2] < b[2] end)
            for _, par in ipairs(soltas) do
                local d = par[1]
                if d.Parent and not nosso(d) and not ehPersonagem(d) then adicionar(d, false) end
            end
            varrendo = false
        end)
    end

    local function encerrarTudo()
        for i = #ordem, 1, -1 do remover(ordem[i]) ordem[i] = nil end
        table.clear(itens)
        table.clear(modelos)
        for e, v in pairs(emissores) do pcall(function() e.TimeScale = v end) end
        for s, r in pairs(sons) do if s.Parent then s.PlaybackSpeed = r.base end end
        for h, v in pairs(humOrig) do if h.Parent then h.DisplayDistanceType = v end end
        table.clear(emissores) table.clear(sons) table.clear(humOrig) table.clear(meus)
        for _, c in ipairs(ligacoes) do c:Disconnect() end
        table.clear(ligacoes)
        ultSons = 0
        if pasta then pasta:Destroy() pasta = nil end
        if ligacao then ligacao:Disconnect() ligacao = nil end
        ativo, voltando = false, false
        escala, escalaAplicada, lag = 1, 1, 0
        if gravOrig then Workspace.Gravity = gravOrig gravOrig = nil end
        fovSF = 0
        if correcao then correcao:Destroy() correcao = nil end
        updateButtonVisuals()
    end

    local function desligar()
        if not ativo then return end
        ativo, voltando = false, true
        updateButtonVisuals()
    end

    local function ligar()
        if ativo or not Humanoid then return end
        if not SETTINGS.FlashMode then
            return
        end
        if voltando then
            voltando, ativo = false, true
            updateButtonVisuals()
            return
        end
        ativo = true
        gravOrig = Workspace.Gravity
        pasta = Instance.new("Folder")
        pasta.Name = "FlashSpeedForceGhosts"
        pasta.Parent = Workspace
        ligacao = Workspace.DescendantAdded:Connect(function(d)
            if not (ativo or voltando) then return end
            if d:IsA("ParticleEmitter") then
                aplicarEmissor(d)
            elseif d:IsA("Sound") then
                aplicarSom(d)
            elseif d:IsA("BasePart") then
                task.defer(function()
                    if not (ativo or voltando) or not d.Parent or itens[d] or d.Anchored or nosso(d) then return end
                    local root = Character and Character:FindFirstChild("HumanoidRootPart")
                    if root and (d.Position - root.Position).Magnitude > SETTINGS.SFRaio then return end
                    if ehPersonagem(d) then
                        local m = d:FindFirstAncestorOfClass("Model")
                        if modelos[m] then adicionar(d, true) end
                    else
                        adicionar(d, true)
                    end
                end)
            end
        end)
        for _, cont in ipairs({ Player:FindFirstChildOfClass("Backpack"), game:GetService("SoundService") }) do
            if cont then
                ligacoes[#ligacoes + 1] = cont.DescendantAdded:Connect(function(d)
                    if (ativo or voltando) and d:IsA("Sound") then aplicarSom(d) end
                end)
            end
        end
        sincronizar(false)
        varrer()
        updateButtonVisuals()
    end

    local function visual()
        local k = math.clamp((1 - escala) / (1 - SETTINGS.SFEscala), 0, 1)
        if k > 0.001 and not correcao then
            correcao = Instance.new("ColorCorrectionEffect")
            correcao.Name = "FlashSpeedForce"
            correcao.Parent = Lighting
        end
        if correcao then
            correcao.TintColor = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(255, 236, 185), k)
            correcao.Saturation = -0.18 * k
            correcao.Contrast = 0.12 * k
        end
        fovSF = SETTINGS.SFFov * k
    end

    local function atualizar(dt)
        if not ativo and not voltando then return end
        if ativo and not SETTINGS.FlashMode then desligar() end
        local agora = os.clock()

        escala += ((ativo and SETTINGS.SFEscala or 1) - escala) * math.min(dt * 6, 1)
        if gravOrig then
            local own = escalaJogador()
            Workspace.Gravity = gravOrig * own * own
        end
        if voltando then
            lag -= dt * (SETTINGS.SFRetorno - 1)
        else
            lag += dt * (1 - escala)
        end
        if ativo and lag >= SETTINGS.SFMax * (1 - SETTINGS.SFEscala) then desligar() end
        local td = agora - lag

        if agora - ultSync > 1 then
            ultSync = agora
            if ativo then sincronizar(true) end
        end

        for k = #ordem, 1, -1 do
            local it = ordem[k]
            local real = it.real
            if not it.fim and real.Parent == nil then it.fim = agora end
            if not it.fim then
                local cf = real.CFrame
                if cf ~= it.ult then
                    if it.parado then amostra(it, it.tUlt, it.ult) end
                    amostra(it, agora, cf)
                    it.parado = false
                else
                    it.parado = true
                end
                it.ult, it.tUlt = cf, agora
            end

            if it.fim and td >= it.fim then
                remover(it)
                table.remove(ordem, k)
            else
                local mostrar = not (it.novo and td < it.t0)
                if mostrar ~= it.visivel and pasta then
                    it.ghost.Parent = mostrar and pasta or nil
                    it.visivel = mostrar
                end
                local t, cfs, n, i = it.t, it.cf, it.n, it.i
                while i < n and t[i + 1] <= td do i += 1 end
                local c = cfs[i]
                if i < n then
                    local span = t[i + 1] - t[i]
                    if span > 0 then c = c:Lerp(cfs[i + 1], math.clamp((td - t[i]) / span, 0, 1)) end
                end
                if c ~= it.mostrado then it.ghost.CFrame = c it.mostrado = c end
                if i > 48 then
                    local keep = n - i + 1
                    table.move(t, i, n, 1) table.move(cfs, i, n, 1)
                    for j = keep + 1, n do t[j] = nil cfs[j] = nil end
                    it.n, i = keep, 1
                end
                it.i = i
            end
        end

        if math.abs(escala - escalaAplicada) > 0.005 then
            escalaAplicada = escala
            local ea = escalaMeus()
            for e, v in pairs(emissores) do
                if e.Parent then
                    pcall(function() e.TimeScale = v * (meus[e] and ea or escala) end)
                else
                    emissores[e] = nil
                end
            end
        end
        if agora - ultSons > 0.066 then
            ultSons = agora
            local ea = escalaMeus()
            for s, r in pairs(sons) do
                if s.Parent then
                    local atual = s.PlaybackSpeed
                    if math.abs(atual - r.ap) > 1e-3 then r.base = atual end
                    local novo = math.max(r.base * (meus[s] and ea or escala), 0.05)
                    if math.abs(atual - novo) > 1e-3 then s.PlaybackSpeed = novo end
                    r.ap = novo
                else
                    sons[s] = nil
                end
            end
        end
        visual()

        if voltando and lag <= 0 then encerrarTudo() end
    end

    keep(RunService.Heartbeat:Connect(atualizar))

    local function animarJogador()
        if not Animator then return end
        local own = escalaJogador()
        if own >= 0.999 and next(animBase) == nil then return end
        for _, tr in ipairs(Animator:GetPlayingAnimationTracks()) do
            if reservadas[tr] then
                animBase[tr] = nil
                continue
            end
            local r = animBase[tr]
            if not r then
                r = { base = tr.Speed, ap = tr.Speed }
                animBase[tr] = r
            elseif math.abs(tr.Speed - r.ap) > 1e-3 then
                r.base = tr.Speed
            end
            local novo = r.base * own
            if math.abs(tr.Speed - novo) > 1e-4 then tr:AdjustSpeed(novo) end
            r.ap = novo
        end
        if own >= 0.999 and not ativo and not voltando then
            for tr, r in pairs(animBase) do pcall(function() tr:AdjustSpeed(r.base) end) end
            table.clear(animBase)
        end
    end
    keep(RunService.RenderStepped:Connect(animarJogador))

    return {
        ligado = function() return ativo end,
        escalaJogador = escalaJogador,
        escalaAnim = escalaAnim,
        escalaMeus = escalaMeus,
        reservadas = reservadas,
        alternar = function() if ativo then desligar() else ligar() end end,
        desligar = desligar,
        forcar = function() if ativo or voltando or pasta then encerrarTudo() end end,
    }
end)()

sfButton.MouseButton1Click:Connect(SpeedForce.alternar)
keep(UIS.InputBegan:Connect(function(input, gameProcessed)
    if not gameProcessed and input.KeyCode == Enum.KeyCode.B then SpeedForce.alternar() end
end))

local Dimensao = (function()
    local C3 = Color3.fromRGB
    local Debris = game:GetService("Debris")
    local rng = Random.new()
    local TEX_FAISCA = "rbxassetid://241650885"

    local fase = "livre"
    local dentro = false
    local token = 0
    local riftP, botaoAte = 0, 0
    local dirV = Vector3.new(0, 0, -1)
    local eixo = Vector3.new(0, 0, -1)
    local cor, nucleoCor = C3(255, 190, 40), C3(255, 255, 220)

    local ESP = {
        azul = C3(70, 140, 255), ciano = C3(130, 225, 255), branco = C3(235, 245, 255),
        roxo = C3(150, 95, 255), marinho = C3(4, 8, 26),
    }

    local pasta, fenda, mundo, hud, previa
    local fenda2
    local ABRE_X = math.rad(35)
    local guardado
    local retorno
    local lock
    local variante
    local zoomX, zoomV = 0, 0
    local bangFlash = 0
    local fechaLin = 0
    local ultVariante

    local PERFIS = {
        lente    = function(u) return math.max(1 - u * u, 0) ^ 0.8 end,
        olho     = function(u) return math.max(1 - u * u, 0) ^ 0.5 end,
        diamante = function(u) return math.max(1 - math.abs(u), 0) ^ 0.85 * 1.15 end,
        lasca    = function(u) return math.max(1 - u * u, 0) ^ 0.8 * (1 - 0.4 * u) * 1.1 end,
    }
    local VARIANTES = {
        de_pe         = { roll = 0,   tam = 1,    pe = true, perfil = "lente",    cor = { C3(35, 100, 255), C3(220, 240, 255), C3(255, 215, 70) } },
        deitada       = { roll = 90,  tam = 1.25, dy = 0.5,  perfil = "olho",     cor = { C3(150, 95, 255), C3(235, 215, 255), C3(255, 215, 70) } },
        diagonal_esq  = { roll = 40,  tam = 1.1,  dy = 2.5,  perfil = "lasca",    cor = { C3(255, 170, 30), C3(255, 245, 200), C3(210, 235, 255) } },
        diagonal_dir  = { roll = -40, tam = 1.1,  dy = 2.5,  perfil = "lasca",    cor = { C3(255, 170, 30), C3(255, 245, 200), C3(210, 235, 255) } },
        inclinada_esq = { roll = 68,  tam = 1.15, dy = 1.5,  perfil = "diamante", cor = { C3(40, 215, 255), C3(225, 255, 255), C3(255, 255, 255) } },
        inclinada_dir = { roll = -68, tam = 1.15, dy = 1.5,  perfil = "diamante", cor = { C3(40, 215, 255), C3(225, 255, 255), C3(255, 255, 255) } },
    }
    local LISTA_VAR = { "de_pe", "deitada", "diagonal_esq", "diagonal_dir", "inclinada_esq", "inclinada_dir" }

    for _, nome in ipairs(LISTA_VAR) do
        local v = table.clone(VARIANTES[nome])
        v.x, v.larg, v.perfil = true, 0.7, "lente"
        v.cor = { C3(255, 51, 72), C3(255, 217, 221), C3(255, 215, 70) }
        VARIANTES["x_" .. nome] = v
    end

    local function sortearVariante()
        if previa and SETTINGS.DimPrevia then return "de_pe" end
        local t = SETTINGS.DimFendaTipo
        local estilo = SETTINGS.DimFendaEstilo
        local x = estilo == "x" or (estilo ~= "rasgo" and rng:NextInteger(0, 1) == 1)
        local n = t
        if not VARIANTES[n] then
            repeat n = LISTA_VAR[rng:NextInteger(1, #LISTA_VAR)] until n ~= ultVariante
            ultVariante = n
        end
        return x and ("x_" .. n) or n
    end

    local function centroY(yRoot, H, vd)
        if vd.pe then return yRoot - 3.5 + H * 0.5 end
        return yRoot + vd.dy
    end
    local ultAnel = 0
    local twFlash
    local relogio = 0

    local function mix(a, b, t) return a:Lerp(b, t) end
    local function escurecer(c, k) return C3(c.R * 255 * k, c.G * 255 * k, c.B * 255 * k) end

    local function obterPasta()
        if pasta and pasta.Parent then return pasta end
        local velha = Workspace:FindFirstChild("FlashDimensao")
        if velha then velha:Destroy() end
        pasta = Instance.new("Folder")
        pasta.Name = "FlashDimensao"
        pasta.Parent = Workspace
        return pasta
    end

    local function peca(nome, tam, props, pai)
        local p = Instance.new("Part")
        p.Name = nome
        p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
        p.Size = tam
        p.Material = Enum.Material.Neon
        p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
        for k, v in pairs(props or {}) do p[k] = v end
        p.Parent = pai or obterPasta()
        return p
    end

    local function novoCanal(ancora, pontos)
        local c = { n = pontos, atts = {}, glow = {}, core = {} }
        for i = 1, pontos do
            local a = Instance.new("Attachment")
            a.Name = "FlashDimPt"
            a.Parent = ancora
            c.atts[i] = a
        end
        for s = 1, pontos - 1 do
            for _, par in ipairs({ { c.glow, 0.75 }, { c.core, 1 } }) do
                local bm = Instance.new("Beam")
                bm.Attachment0, bm.Attachment1 = c.atts[s], c.atts[s + 1]
                bm.LightEmission, bm.LightInfluence = par[2], 0
                bm.FaceCamera = true
                bm.Segments = 1
                bm.Enabled = false
                bm.Parent = c.atts[s]
                par[1][s] = bm
            end
            c.core[s].ZOffset = 0.05
        end
        return c
    end


    local efeitosSom, conexoesSom = {}, {}

    local function abafarSom(s)
        if not s:IsA("Sound") or s:FindFirstChild("FlashDimReverb") then return end
        local rv = Instance.new("ReverbSoundEffect")
        rv.Name = "FlashDimReverb"
        rv.DecayTime, rv.Density, rv.Diffusion = 2.6, 1, 0.55
        rv.DryLevel, rv.WetLevel = 0, -5
        rv.Parent = s
        table.insert(efeitosSom, rv)
    end

    local function abafar(ligar)
        for _, c in ipairs(conexoesSom) do c:Disconnect() end
        for _, e in ipairs(efeitosSom) do pcall(function() e:Destroy() end) end
        efeitosSom, conexoesSom = {}, {}
        if not ligar then return end
        for _, raiz in ipairs({ Workspace, game:GetService("SoundService"), Player }) do
            for _, d in ipairs(raiz:GetDescendants()) do abafarSom(d) end
            table.insert(conexoesSom, raiz.DescendantAdded:Connect(function(d)
                if d:IsA("Sound") then task.defer(abafarSom, d) end
            end))
        end
    end

    local function fonte(lbl, peso, italico)
        pcall(function()
            lbl.FontFace = Font.new("rbxasset://fonts/families/Michroma.json", peso, italico)
        end)
    end

    local function barrinha(pai, x1, y1, x2, y2, esp, c, z)
        local dx, dy = x2 - x1, y2 - y1
        local f = make("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale((x1 + x2) / 80, (y1 + y2) / 80),
            Size = UDim2.fromScale((math.sqrt(dx * dx + dy * dy) + esp * 0.7) / 40, esp / 40),
            Rotation = math.deg(math.atan2(dy, dx)), BackgroundColor3 = c, BorderSizePixel = 0, ZIndex = z,
        }, pai)
        make("UICorner", { CornerRadius = UDim.new(1, 0) }, f)
        return f
    end

    local function criarIcone(pai)
        local tela = make("Frame", {
            Size = UDim2.fromOffset(40, 40), Position = UDim2.new(0, 8, 0.5, -20), BackgroundTransparency = 1, ZIndex = 41,
        }, pai)
        local function oval(w, h, c, z)
            local f = make("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(w, h), BackgroundColor3 = c, BorderSizePixel = 0, ZIndex = z,
            }, tela)
            make("UICorner", { CornerRadius = UDim.new(1, 0) }, f)
            return f
        end
        local function anel(f, esp, c1, c2)
            local st = make("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = esp }, f)
            return make("UIGradient", {
                Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, c1), ColorSequenceKeypoint.new(0.5, c2), ColorSequenceKeypoint.new(1, c1) }),
            }, st)
        end
        oval(34, 38, C3(30, 60, 170), 1).BackgroundTransparency = 0.7
        local miolo = oval(24, 34, C3(255, 255, 255), 2)
        make("UIGradient", { Color = ColorSequence.new(C3(45, 20, 110), C3(4, 10, 35)), Rotation = 90 }, miolo)
        local g1 = anel(miolo, 2.5, C3(220, 245, 255), C3(40, 90, 255))
        local g2 = anel(oval(31, 39, C3(0, 0, 0), 2), 1, C3(150, 95, 255), C3(70, 200, 255))
        g2.Parent.Parent.BackgroundTransparency = 1
        local pts = { { 24, 6 }, { 15, 21 }, { 23, 19 }, { 16, 34 } }
        for i = 1, #pts - 1 do
            local a, b = pts[i], pts[i + 1]
            barrinha(tela, a[1], a[2], b[1], b[2], 5.5, C3(60, 150, 255), 3)
            barrinha(tela, a[1], a[2], b[1], b[2], 2.4, C3(255, 255, 255), 4)
        end
        for _, r in ipairs({ { 2, 11, 7, 13 }, { 33, 9, 38, 6 }, { 1, 29, 7, 27 }, { 33, 28, 39, 31 } }) do
            barrinha(tela, r[1], r[2], r[3], r[4], 1.6, C3(130, 225, 255), 3)
        end
        return g1, g2
    end

    local TITULO, SUB = "SPEED FORCE", "D I M E N S I O N"
    local vezTitulo = 0

    local function criarTitulo(g)
        local raiz = make("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.3),
            Size = UDim2.fromOffset(440, 110), BackgroundTransparency = 1, Visible = false, ZIndex = 60,
        }, g)
        local escala = make("UIScale", {}, raiz)
        local t = { raiz = raiz, escala = escala, letras = {}, riscos = {} }
        for i = 1, #TITULO do
            local ch = TITULO:sub(i, i)
            local x = 220 + (i - (#TITULO + 1) / 2) * 38
            local l = make("TextLabel", {
                AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x, 42), Size = UDim2.fromOffset(46, 60),
                BackgroundTransparency = 1, Text = ch, TextSize = 32, Font = Enum.Font.Michroma,
                TextColor3 = C3(255, 255, 255), ZIndex = 62,
            }, raiz)
            fonte(l, Enum.FontWeight.Bold, Enum.FontStyle.Italic)
            make("UIGradient", {
                Rotation = 90,
                Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, C3(255, 255, 255)),
                    ColorSequenceKeypoint.new(0.45, C3(150, 230, 255)), ColorSequenceKeypoint.new(1, C3(45, 100, 255)) }),
            }, l)
            local st = make("UIStroke", { Color = C3(10, 30, 110), Thickness = 3 }, l)
            t.letras[i] = { l = l, st = st, x = x }
        end
        t.sub = make("TextLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(220, 90), Size = UDim2.fromOffset(360, 20),
            BackgroundTransparency = 1, Text = SUB, TextSize = 14, Font = Enum.Font.Michroma,
            TextColor3 = C3(200, 235, 255), TextStrokeColor3 = C3(40, 90, 255), ZIndex = 62,
        }, raiz)
        for i, d in ipairs({ { 6, 420, 3 }, { 15, 250, 1 }, { 74, 400, 3 }, { 104, 200, 1 } }) do
            local r = make("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(220, d[1]), Size = UDim2.fromOffset(0, d[3]),
                BackgroundColor3 = C3(160, 220, 255), BorderSizePixel = 0, ZIndex = 61,
            }, raiz)
            make("UIGradient", {
                Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) }),
            }, r)
            t.riscos[i] = { f = r, len = d[2], esp = d[3] }
        end
        return t
    end

    local function tituloMostrar()
        if not hud then return end
        local t = hud.titulo
        vezTitulo = vezTitulo + 1
        local vez = vezTitulo
        local function anim(obj, tempo, props, estilo, dir, atraso)
            TweenService:Create(obj, TweenInfo.new(tempo, estilo or Enum.EasingStyle.Quint,
                dir or Enum.EasingDirection.Out, 0, false, atraso or 0), props):Play()
        end
        local cam = Workspace.CurrentCamera
        local base = cam and math.min(cam.ViewportSize.X / 470, 1.25) or 1
        t.raiz.Visible = true
        t.escala.Scale = base * 1.25
        anim(t.escala, 0.7, { Scale = base })
        for i, n in ipairs(t.letras) do
            local atraso = (i - 1) * 0.035
            n.l.Position, n.l.Rotation = UDim2.fromOffset(n.x + 160, 42), 12
            n.l.TextTransparency, n.st.Transparency = 1, 1
            anim(n.l, 0.45, { Position = UDim2.fromOffset(n.x, 42), Rotation = 0, TextTransparency = 0 }, Enum.EasingStyle.Back, nil, atraso)
            anim(n.st, 0.45, { Transparency = 0 }, nil, nil, atraso)
        end
        t.sub.TextTransparency, t.sub.TextStrokeTransparency = 1, 1
        anim(t.sub, 0.5, { TextTransparency = 0, TextStrokeTransparency = 0.3 }, nil, nil, 0.45)
        for i, r in ipairs(t.riscos) do
            r.f.Size, r.f.BackgroundTransparency = UDim2.fromOffset(0, r.esp), 0
            anim(r.f, 0.6, { Size = UDim2.fromOffset(r.len, r.esp) }, nil, nil, i * 0.07)
        end
        task.delay(2.3, function()
            if vez ~= vezTitulo or not t.raiz.Parent then return end
            for i, n in ipairs(t.letras) do
                local atraso = (i - 1) * 0.025
                anim(n.l, 0.35, { Position = UDim2.fromOffset(n.x - 140, 42), TextTransparency = 1 }, nil, Enum.EasingDirection.In, atraso)
                anim(n.st, 0.3, { Transparency = 1 }, nil, nil, atraso)
            end
            anim(t.sub, 0.4, { TextTransparency = 1, TextStrokeTransparency = 1 })
            for _, r in ipairs(t.riscos) do anim(r.f, 0.5, { Size = UDim2.fromOffset(0, r.esp), BackgroundTransparency = 1 }) end
            task.delay(0.8, function()
                if vez == vezTitulo then t.raiz.Visible = false end
            end)
        end)
    end

    local BOTAO_Y = 96
    local botaoEstado = "oculto"
    local botaoItens = {}
    local botaoVis, botaoEsc
    local botaoTw = {}
    local botaoVez = 0

    local function botaoTween(obj, tempo, props, estilo, dir)
        local t = TweenService:Create(obj, TweenInfo.new(tempo, estilo or Enum.EasingStyle.Quad,
            dir or Enum.EasingDirection.Out), props)
        table.insert(botaoTw, t)
        t:Play()
        return t
    end

    local function botaoCancelar()
        for _, t in ipairs(botaoTw) do pcall(function() t:Cancel() end) end
        botaoTw = {}
    end

    local function botaoAplicarVis(v)
        local f = 1 - v
        for _, it in ipairs(botaoItens) do
            local o = it.o
            if o.Parent then
                if it.bg then o.BackgroundTransparency = it.bg + (1 - it.bg) * f end
                if it.tx then o.TextTransparency = it.tx + (1 - it.tx) * f end
                if it.ts then o.TextStrokeTransparency = it.ts + (1 - it.ts) * f end
                if it.im then o.ImageTransparency = it.im + (1 - it.im) * f end
                if it.st then o.Transparency = it.st + (1 - it.st) * f end
            end
        end
    end

    local function botaoPreparar()
        local function reg(o)
            if o:IsA("GuiObject") then
                local it = { o = o, bg = o.BackgroundTransparency }
                if o:IsA("TextLabel") or o:IsA("TextButton") then
                    it.tx, it.ts = o.TextTransparency, o.TextStrokeTransparency
                elseif o:IsA("ImageLabel") or o:IsA("ImageButton") then
                    it.im = o.ImageTransparency
                end
                table.insert(botaoItens, it)
            elseif o:IsA("UIStroke") then
                table.insert(botaoItens, { o = o, st = o.Transparency })
            end
        end
        reg(hud.botao)
        for _, d in ipairs(hud.botao:GetDescendants()) do reg(d) end
        botaoEsc = Instance.new("UIScale")
        botaoEsc.Scale = 1
        botaoEsc.Parent = hud.botao
        botaoVis = Instance.new("NumberValue")
        botaoVis.Value = 0
        botaoVis.Changed:Connect(botaoAplicarVis)
        botaoAplicarVis(0)
    end

    local function botaoOnda(cor, tamFinal, tempo, grossura, atraso)
        if not hud then return end
        task.delay(atraso or 0, function()
            if not hud or not hud.gui.Parent then return end
            local anel = make("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5), Position = hud.botao.Position,
                Size = UDim2.fromOffset(290, 52), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 39,
            }, hud.gui)
            make("UICorner", { CornerRadius = UDim.new(0, 14) }, anel)
            local st = make("UIStroke", { Color = cor, Thickness = grossura or 3, Transparency = 0.1 }, anel)
            local info = TweenInfo.new(tempo, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
            TweenService:Create(anel, info, { Size = UDim2.fromOffset(290 + tamFinal, 52 + tamFinal * 0.5) }):Play()
            TweenService:Create(st, info, { Transparency = 1, Thickness = 0.5 }):Play()
            task.delay(tempo + 0.05, function() anel:Destroy() end)
        end)
    end

    local function botaoForcarOculto()
        botaoVez = botaoVez + 1
        botaoCancelar()
        botaoEstado = "oculto"
        if not hud then return end
        if botaoVis then botaoVis.Value = 0 end
        if botaoEsc then botaoEsc.Scale = 1 end
        hud.botao.Position = UDim2.new(0.5, 0, 0, BOTAO_Y)
        hud.botao.Visible = false
    end

    local function botaoEntrar()
        if not hud or not botaoVis then return end
        if botaoEstado == "visivel" or botaoEstado == "entrando" or botaoEstado == "clicado" then return end
        botaoVez = botaoVez + 1
        local vez = botaoVez
        local veioDeSaida = botaoEstado == "saindo"
        botaoCancelar()
        botaoEstado = "entrando"
        hud.botao.Visible = true
        if not veioDeSaida then
            botaoVis.Value = 0
            botaoEsc.Scale = 0.55
            hud.botao.Position = UDim2.new(0.5, 0, 0, BOTAO_Y + 34)
        end
        botaoTween(botaoVis, 0.25, { Value = 1 })
        botaoTween(botaoEsc, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
        botaoTween(hud.botao, 0.5, { Position = UDim2.new(0.5, 0, 0, BOTAO_Y) }, Enum.EasingStyle.Back)
        hud.brilho.Color = C3(235, 250, 255)
        botaoTween(hud.brilho, 0.7, { Color = C3(70, 140, 255) })
        botaoOnda(C3(110, 180, 255), 70, 0.7, 3, 0.08)
        task.delay(0.5, function()
            if vez == botaoVez and botaoEstado == "entrando" then botaoEstado = "visivel" end
        end)
    end

    local function botaoSair()
        if not hud or not botaoVis then return end
        if botaoEstado ~= "visivel" and botaoEstado ~= "entrando" then return end
        botaoVez = botaoVez + 1
        local vez = botaoVez
        botaoCancelar()
        botaoEstado = "saindo"
        botaoTween(botaoVis, 0.22, { Value = 0 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        botaoTween(botaoEsc, 0.24, { Scale = 0.7 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
        botaoTween(hud.botao, 0.24, { Position = UDim2.new(0.5, 0, 0, BOTAO_Y - 26) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        task.delay(0.27, function()
            if vez == botaoVez and botaoEstado == "saindo" then botaoForcarOculto() end
        end)
    end

    local function botaoClique()
        if not hud or not botaoVis then return end
        botaoVez = botaoVez + 1
        local vez = botaoVez
        botaoCancelar()
        botaoEstado = "clicado"
        hud.botao.Visible = true
        botaoVis.Value = 1
        botaoTween(botaoEsc, 0.07, { Scale = 0.86 }, Enum.EasingStyle.Quad)
        hud.brilho.Color = C3(255, 255, 255)
        task.delay(0.07, function()
            if vez ~= botaoVez or not hud then return end
            botaoTween(botaoEsc, 0.3, { Scale = 1.35 }, Enum.EasingStyle.Quint)
            botaoTween(botaoVis, 0.3, { Value = 0 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            botaoOnda(C3(255, 255, 255), 110, 0.45, 4, 0)
            botaoOnda(C3(90, 160, 255), 190, 0.65, 3, 0.05)
            botaoOnda(C3(255, 220, 90), 280, 0.85, 2, 0.12)
        end)
        task.delay(0.4, function()
            if vez == botaoVez then
                botaoForcarOculto()
                hud.brilho.Color = C3(70, 140, 255)
            end
        end)
    end

    local function criarHud()
        if hud then return end
        local g = Instance.new("ScreenGui")
        g.Name = "FlashDimGui"
        g.ResetOnSpawn = false
        g.IgnoreGuiInset = true
        g.DisplayOrder = 1000
        g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        g.Parent = GuiParent
        hud = { gui = g }
        hud.flash = make("Frame", {
            Size = UDim2.fromScale(1, 1), BackgroundColor3 = C3(255, 250, 225),
            BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 50, Active = false,
        }, g)
        hud.titulo = criarTitulo(g)
        hud.botao = make("TextButton", {
            Size = UDim2.new(0, 290, 0, 52), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, BOTAO_Y),
            BackgroundColor3 = C3(8, 14, 40), BackgroundTransparency = 0.1, BorderSizePixel = 0, Visible = false,
            Text = "", TextColor3 = C3(255, 255, 255), TextStrokeColor3 = C3(35, 100, 255), TextStrokeTransparency = 0.2,
            Font = Enum.Font.Michroma, TextSize = 13, ZIndex = 40, AutoButtonColor = true,
        }, g)
        round(hud.botao, 14)
        hud.giro1, hud.giro2 = criarIcone(hud.botao)
        hud.texto = make("TextLabel", {
            Size = UDim2.new(1, -60, 1, 0), Position = UDim2.fromOffset(54, 0), BackgroundTransparency = 1,
            Text = "", TextColor3 = C3(230, 245, 255), TextStrokeColor3 = C3(35, 100, 255), TextStrokeTransparency = 0.3,
            Font = Enum.Font.Michroma, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 41,
        }, hud.botao)
        fonte(hud.texto, Enum.FontWeight.Bold, Enum.FontStyle.Italic)
        hud.brilho = make("UIStroke", {
            Color = C3(70, 140, 255), Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        }, hud.botao)
        botaoPreparar()
        hud.botao.Activated:Connect(function()
            if fase ~= "livre" or not SETTINGS.DimAtiva then return end
            local root = Character and Character:FindFirstChild("HumanoidRootPart")
            if not root then return end
            fase, riftP, botaoAte = "abrindo", 0, 0
            variante = sortearVariante()
            zoomV = zoomV + 90
            botaoClique()
        end)
    end

    local VISUAIS_PREVIA = { SpecialMesh = true, Decal = true, Texture = true, SurfaceAppearance = true }
    local TH_PREVIA = math.tan(math.rad(40))

    local function destruirPrevia()
        if not previa then return end
        previa.vivo = false
        for _, t in ipairs(previa.tiras) do pcall(function() t.gui:Destroy() end) end
        previa = nil
    end

    local function criarPrevia(origem, dirSaida, hora)
        destruirPrevia()
        local noite = hora < 5.5 or hora > 18.5
        local N = math.clamp(math.floor(SETTINGS.DimPreviaFatias), 8, 60)
        local eye = origem + Vector3.new(0, 1.5, 0)
        local pv = { vivo = true, eye = eye, dir = dirSaida, n = N, tiras = {} }
        previa = pv
        for j = 1, N do
            local gui = make("SurfaceGui", {
                Name = "FlashDimPrevia", Face = Enum.NormalId.Back, LightInfluence = 0, MaxDistance = 0, Enabled = false,
                ResetOnSpawn = false, SizingMode = Enum.SurfaceGuiSizingMode.FixedSize, CanvasSize = Vector2.new(64, 8),
            }, GuiParent)
            local cam = make("Camera", { FieldOfView = 30 }, nil)
            local vp = make("ViewportFrame", {
                Size = UDim2.fromScale(1, 1), BorderSizePixel = 0,
                BackgroundColor3 = noite and C3(8, 12, 32) or C3(135, 190, 240),
                Ambient = noite and C3(90, 100, 150) or C3(200, 200, 225),
                LightColor = noite and C3(150, 170, 230) or C3(255, 245, 235),
                LightDirection = Vector3.new(-1, -2, -1),
            }, gui)
            cam.Parent = vp
            vp.CurrentCamera = cam
            pv.tiras[j] = { gui = gui, vp = vp, cam = cam, cw = 0, ch = 0 }
        end

        pv.objs, pv.chars, pv.ultimo, pv.busca = {}, {}, 0, 0

        local function alturaNaImagem(cf, tam)
            local meio = tam * 0.5
            local lo, hi, frente, atras = math.huge, -math.huge, false, false
            for sx = -1, 1, 2 do
                for sy = -1, 1, 2 do
                    for sz = -1, 1, 2 do
                        local d = cf:PointToWorldSpace(Vector3.new(sx * meio.X, sy * meio.Y, sz * meio.Z)) - eye
                        local prof = d:Dot(dirSaida)
                        if prof > 0.05 then
                            frente = true
                            local ny = d.Y / prof
                            if ny < lo then lo = ny end
                            if ny > hi then hi = ny end
                        else
                            atras = true
                        end
                    end
                end
            end
            if not frente then return nil end
            if atras then return -math.huge, math.huge end
            return lo, hi
        end

        local function cobre(j, lo, hi)
            local margem = 0.08 * TH_PREVIA
            return lo ~= nil and hi >= (-1 + 2 * (j - 1) / N) * TH_PREVIA - margem
                and lo <= (-1 + 2 * j / N) * TH_PREVIA + margem
        end

        local function posicionar(e)
            local lo, hi = alturaNaImagem(e.cf, e.tam)
            for j = 1, N do
                local c = e.c[j]
                if cobre(j, lo, hi) then
                    if not c then
                        c = e.molde:Clone()
                        e.c[j] = c
                    end
                    c.Size, c.CFrame, c.Color, c.Transparency = e.tam, e.cf, e.cor, e.transp
                    if c.Parent == nil then c.Parent = pv.tiras[j].vp end
                elseif c then
                    c.Parent = nil
                end
            end
        end

        local function registrar(p, molde)
            local e = { p = p, molde = molde, c = {}, solta = not p.Anchored,
                cf = p.CFrame, tam = p.Size, cor = p.Color, transp = p.Transparency }
            pv.objs[p] = e
            posicionar(e)
        end

        local function fazerMolde(p)
            local antes = p.Archivable
            p.Archivable = true
            local ok, c = pcall(function() return p:Clone() end)
            p.Archivable = antes
            if not ok or not c then return nil end
            for _, d in ipairs(c:GetChildren()) do
                if not VISUAIS_PREVIA[d.ClassName] then d:Destroy() end
            end
            c.Anchored = true
            return c
        end

        local function doFlash(a)
            for _ = 1, 8 do
                if not a or a == Workspace then break end
                if a.Name:sub(1, 5) == "Flash" or a.Name:sub(1, 3) == "Tze" then return true end
                a = a.Parent
            end
            return false
        end

        local function copiarBoneco(e)
            local antes = {}
            local todos = e.m:GetDescendants()
            table.insert(todos, e.m)
            for _, d in ipairs(todos) do antes[d] = d.Archivable d.Archivable = true end
            local ok, copia = pcall(function() return e.m:Clone() end)
            local orig = e.m:GetDescendants()
            local novo = ok and copia and copia:GetDescendants()
            for d, v in pairs(antes) do d.Archivable = v end
            if not novo then return nil end
            local pares, lixo = {}, {}
            for i, d in ipairs(novo) do
                if d:IsA("BasePart") and orig[i] and orig[i].Name == d.Name then
                    d.Anchored = true
                    pares[#pares + 1] = { orig[i], d }
                elseif d:IsA("LuaSourceContainer") or d:IsA("Sound") or d:IsA("ParticleEmitter")
                    or d:IsA("BillboardGui") or d:IsA("Trail") or d:IsA("Beam") then
                    lixo[#lixo + 1] = d
                end
            end
            for _, d in ipairs(lixo) do d:Destroy() end
            return { m = copia, pares = pares }
        end

        local function procurar()
            local filtro = { obterPasta() }
            if Character then table.insert(filtro, Character) end
            local rp = OverlapParams.new()
            rp.FilterType = Enum.RaycastFilterType.Exclude
            rp.FilterDescendantsInstances = filtro
            local novas = 0
            for _, p in ipairs(Workspace:GetPartBoundsInRadius(origem, math.max(SETTINGS.DimPreviaRaio, 20), rp)) do
                local modelo = p:FindFirstAncestorOfClass("Model")
                if modelo and modelo:FindFirstChildOfClass("Humanoid") then
                    if not pv.chars[modelo] and not doFlash(modelo) then
                        pv.chars[modelo] = { m = modelo, c = {} }
                    end
                elseif pv.pronto and novas < 10 and not p.Anchored and not pv.objs[p] and p.Transparency < 0.95
                    and p.Size.Magnitude > 0.8 and not doFlash(p) then
                    local molde = fazerMolde(p)
                    if molde then registrar(p, molde) novas = novas + 1 end
                end
            end
        end

        pv.atualizar = function()
            if not SETTINGS.DimPreviaAoVivo then return end
            local agora = os.clock()
            if agora - pv.ultimo < 1 / math.max(SETTINGS.DimPreviaFPS, 5) then return end
            pv.ultimo = agora
            if agora - pv.busca > 1.5 then
                pv.busca = agora
                procurar()
            end

            for p, e in pairs(pv.objs) do
                if p.Parent then
                    local cf, tam, cor, transp = p.CFrame, p.Size, p.Color, p.Transparency
                    if cf ~= e.cf or tam ~= e.tam or cor ~= e.cor or transp ~= e.transp then
                        e.cf, e.tam, e.cor, e.transp = cf, tam, cor, transp
                        posicionar(e)
                    end
                elseif e.solta then
                    for _, c in pairs(e.c) do c:Destroy() end
                    pv.objs[p] = nil
                end
            end

            local criados = 0
            for m, e in pairs(pv.chars) do
                if not m.Parent then
                    for _, b in pairs(e.c) do b.m:Destroy() end
                    pv.chars[m] = nil
                else
                    local cf, tam = m:GetBoundingBox()
                    local lo, hi = alturaNaImagem(cf, tam)
                    if (cf.Position - origem).Magnitude > SETTINGS.DimPreviaRaio then lo = nil end
                    for j = 1, N do
                        local b = e.c[j]
                        if cobre(j, lo, hi) then
                            if not b and criados < 3 then
                                b = copiarBoneco(e)
                                e.c[j] = b
                                criados = criados + 1
                            end
                            if b then
                                for _, par in ipairs(b.pares) do
                                    par[2].CFrame = par[1].CFrame
                                    par[2].Transparency = par[1].Transparency
                                end
                                if b.m.Parent == nil then b.m.Parent = pv.tiras[j].vp end
                            end
                        elseif b then
                            b.m.Parent = nil
                        end
                    end
                end
            end
        end

        task.spawn(function()
            local filtro = {}
            if Character then table.insert(filtro, Character) end
            table.insert(filtro, obterPasta())
            local rp = OverlapParams.new()
            rp.FilterType = Enum.RaycastFilterType.Exclude
            rp.FilterDescendantsInstances = filtro
            local cam = Workspace.CurrentCamera
            local lista = {}
            for _, p in ipairs(Workspace:GetPartBoundsInRadius(origem, math.max(SETTINGS.DimPreviaRaio, 20), rp)) do
                if not p:IsA("Terrain") and p.Transparency < 0.95 and p.Size.Magnitude > 0.8
                    and not (cam and p:IsDescendantOf(cam)) then
                    local ok, a = true, p
                    for _ = 1, 8 do
                        if not a or a == Workspace then break end
                        if a.Name:sub(1, 5) == "Flash" or a.Name:sub(1, 3) == "Tze" then ok = false break end
                        a = a.Parent
                    end
                    local modelo = p:FindFirstAncestorOfClass("Model")
                    if ok and not (modelo and modelo:FindFirstChildOfClass("Humanoid")) then
                        lista[#lista + 1] = { p = p, s = (p.Position - origem).Magnitude - p.Size.Magnitude * 0.5 }
                    end
                end
            end
            table.sort(lista, function(a, b) return a.s < b.s end)

            local n, maximo = 0, math.max(SETTINGS.DimPreviaPecas, 20)
            local tFrame = os.clock()
            for _, it in ipairs(lista) do
                if not pv.vivo then return end
                local p = it.p
                if p.Parent and not pv.objs[p] then
                    local molde = fazerMolde(p)
                    if molde then
                        registrar(p, molde)
                        n = n + 1
                        if n >= maximo then break end
                        if os.clock() - tFrame > 0.012 then
                            task.wait()
                            tFrame = os.clock()
                        end
                    end
                end
            end
            pv.pronto = true
        end)
    end

    local FATIAS, QUEBRAS, NCACOS = 22, 20, 28
    local COR_VAZIO = C3(10, 8, 40)
    local TEX_FUMO = "rbxasset://textures/particles/smoke_main.dds"
    local AZUL_BORDA, AZUL_BRANCO = C3(35, 100, 255), C3(220, 240, 255)

    ESP.listaCeu = function()
        if ESP.ceuDim then return ESP.ceuDim end
        local lista = {}
        local function add(dir, dist, tam, c, transp, giro, nucleo)
            lista[#lista + 1] = { dir = dir, dist = dist, tam = tam, c = c, transp = transp, giro = giro,
                fase = rng:NextNumber(0, 6.28), nucleo = nucleo }
        end
        local azuis = { C3(15, 35, 190), C3(30, 20, 140), C3(10, 80, 210), C3(55, 20, 150) }
        local quentes = { C3(130, 15, 45), C3(150, 45, 20), C3(95, 10, 75) }
        local n = math.max(SETTINGS.DimNuvens, 12)
        for i = 1, n do
            local y = 1 - 2 * (i - 0.5) / n
            local r = math.sqrt(1 - y * y)
            local a = i * 2.39996
            local dir = Vector3.new(math.cos(a) * r, y, math.sin(a) * r)
            local quente = math.noise(dir.X * 1.7 + 4.2, dir.Y * 1.7, dir.Z * 1.7) > 0.12
            local cores = quente and quentes or azuis
            add(dir, 900 + rng:NextNumber(0, 120), rng:NextNumber(560, 820),
                cores[rng:NextInteger(1, #cores)], rng:NextNumber(0.25, 0.5), rng:NextNumber(-1.5, 1.5))
        end
        for _ = 1, n // 3 do
            local c = ({ C3(60, 120, 255), C3(140, 60, 220), C3(230, 90, 50), C3(40, 170, 255) })[rng:NextInteger(1, 4)]
            add(rng:NextUnitVector(), 900 - rng:NextNumber(60, 180), rng:NextNumber(130, 300),
                c, rng:NextNumber(0.5, 0.72), rng:NextNumber(-3, 3))
        end
        add(nil, 700, 260, C3(255, 100, 25), 0.35, 4, true)
        add(nil, 690, 140, C3(255, 180, 70), 0.15, -6, true)
        add(nil, 680, 65, C3(255, 245, 215), 0, 9, true)
        ESP.ceuDim = lista
        return lista
    end

    ESP.criarJanela = function(pasta)
        local N = math.clamp(math.floor(SETTINGS.DimJanelaFatias), 8, 60)
        local pv = { n = N, eye = Vector3.zero, dir = Vector3.new(0, 0, -1), tiras = {}, telas = {} }
        for j = 1, N do
            local tela = peca("FlashRiftView", Vector3.new(1, 1, 0.05), { Transparency = 1 }, pasta)
            local gui = make("SurfaceGui", {
                Name = "FlashDimJanela", Face = Enum.NormalId.Back, Adornee = tela, LightInfluence = 0, MaxDistance = 0,
                Enabled = false, ResetOnSpawn = false, SizingMode = Enum.SurfaceGuiSizingMode.FixedSize, CanvasSize = Vector2.new(64, 8),
                ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
            }, GuiParent)
            local fundo = make("Frame", {
                Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, BackgroundColor3 = ESP.marinho, ZIndex = 1,
            }, gui)
            local cam = make("Camera", { FieldOfView = 30 }, nil)
            local vp = make("ViewportFrame", {
                Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, BackgroundTransparency = 1, ZIndex = 4,
                Ambient = C3(255, 255, 255), LightColor = C3(0, 0, 0),
            }, gui)
            cam.Parent = vp
            vp.CurrentCamera = cam
            pv.tiras[j] = { gui = gui, fundo = fundo, vp = vp, cam = cam, cw = 0, ch = 0 }
            pv.telas[j] = tela
        end

        local ceu = {}
        for _ = 1, 450 do
            ceu[#ceu + 1] = { estrela = true, dir = rng:NextUnitVector(), ang = rng:NextNumber(0.003, 0.008),
                transp = rng:NextNumber(0, 0.5), imgs = {}, v = Vector3.zero }
        end

        local riscos = {}
        local function sortear(e)
            e.x, e.y = rng:NextNumber(-110, 110), rng:NextNumber(-70, 90)
        end
        for i = 1, 45 do
            local p = Instance.new("Part")
            p.Anchored, p.CastShadow, p.Material = true, false, Enum.Material.Neon
            p.Color = ({ C3(170, 175, 195), C3(170, 175, 195), ESP.azul, ESP.azul, C3(220, 110, 80), ESP.branco })[rng:NextInteger(1, 6)]
            p.Transparency = rng:NextNumber(0.2, 0.55)
            local w, len = rng:NextNumber(0.2, 0.5), rng:NextNumber(25, 90)
            p.Size = Vector3.new(w, w, len)
            local e = { molde = p, len = len, z = rng:NextNumber(-400, -len), c = {} }
            sortear(e)
            riscos[i] = e
        end

        pasta.Destroying:Connect(function()
            for _, t in ipairs(pv.tiras) do t.gui:Destroy() end
        end)

        local antes = os.clock()
        pv.quadro = function(cf, atras, ex, ey, Dv, Hh)
            local agora = os.clock()
            local dt = math.min(agora - antes, 0.1)
            antes = agora

            local u = cf:VectorToObjectSpace(Vector3.yAxis)
            local R = CFrame.Angles(0, 0, math.atan2(atras and u.X or -u.X, u.Y))
            local frente = atras and -cf.LookVector or cf.LookVector
            frente = Vector3.new(frente.X, 0, frente.Z)
            frente = frente.Magnitude > 0.01 and frente.Unit or Vector3.new(0, 0, -1)
            local base = CFrame.lookAt(Vector3.zero, frente)

            for _, e in ipairs(ceu) do
                e.v = R:VectorToWorldSpace(base:VectorToObjectSpace(e.dir))
            end

            for _, e in ipairs(riscos) do
                e.z = e.z + SETTINGS.DimFluxo * dt
                if e.z > -e.len * 0.5 - 1 then
                    e.z = -400
                    sortear(e)
                end
                local a = R:VectorToWorldSpace(Vector3.new(e.x, e.y, e.z - e.len * 0.5))
                local b = R:VectorToWorldSpace(Vector3.new(e.x, e.y, e.z + e.len * 0.5))
                local ya = ey + (a.Y - ey) * Dv / math.max(Dv - a.Z, 0.1)
                local yb = ey + (b.Y - ey) * Dv / math.max(Dv - b.Z, 0.1)
                local lo, hi = math.min(ya, yb) - 0.6, math.max(ya, yb) + 0.6
                local alvoCF = CFrame.lookAt((a + b) * 0.5, b)
                for j = 1, N do
                    local c = e.c[j]
                    if hi >= (-1 + 2 * (j - 1) / N) * Hh and lo <= (-1 + 2 * j / N) * Hh then
                        if not c then
                            c = e.molde:Clone()
                            e.c[j] = c
                        end
                        c.CFrame = alvoCF
                        if c.Parent == nil then c.Parent = pv.tiras[j].vp end
                    elseif c then
                        c.Parent = nil
                    end
                end
            end
        end

        pv.pintar = function(j, rot, tanX, tanY, al)
            local t = pv.tiras[j]
            t.fundo.BackgroundTransparency = 1 - al
            for _, e in ipairs(ceu) do
                local l = rot:VectorToObjectSpace(e.v)
                local img, ver = e.imgs[j], false
                local sx, sy, w, h = 0, 0, 0, 0
                if l.Z < -0.2 then
                    local prof = -l.Z
                    sx, sy = l.X / prof / tanX, l.Y / prof / tanY
                    w, h = e.ang / prof / (2 * tanX), e.ang / prof / (2 * tanY)
                    ver = math.abs(sx) < 1 + w and math.abs(sy) < 1 + h
                end
                if ver then
                    if not img then
                        img = make("Frame", { BorderSizePixel = 0, BackgroundColor3 = ESP.branco,
                            AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 2 }, t.gui)
                        e.imgs[j] = img
                    end
                    img.Position = UDim2.fromScale(0.5 + sx * 0.5, 0.5 - sy * 0.5)
                    img.Size = UDim2.fromScale(w, h)
                    img.Visible = true
                    img.BackgroundTransparency = 1 - (1 - e.transp) * al
                elseif img then
                    img.Visible = false
                end
            end
        end
        return pv
    end

    local function destruirFenda()
        if fenda2 then fenda2.pasta:Destroy() fenda2 = nil end
        if previa then
            for _, t in ipairs(previa.tiras) do
                t.gui.Enabled = false
                t.gui.Adornee = nil
            end
        end
        if fenda then
            fenda.pasta:Destroy()
            fenda = nil
        end
    end

    local function barra(p, a, b, esp)
        local d = (b - a).Magnitude
        if d < 0.02 or esp <= 0.01 then p.Transparency = 1 return false end
        p.Size = Vector3.new(esp, esp, d + esp * 0.8)
        p.CFrame = CFrame.lookAt(a:Lerp(b, 0.5), b)
        return true
    end

    local function brilhoPlano(pai, c, transp)
        local p = peca("FlashRiftGlow", Vector3.new(1, 1, 0.05), { Transparency = 1 }, pai)
        local faces = {}
        for _, face in ipairs({ Enum.NormalId.Back, Enum.NormalId.Front }) do
            local sg = make("SurfaceGui", {
                Adornee = p, Face = face, LightInfluence = 0, MaxDistance = 0,
                SizingMode = Enum.SurfaceGuiSizingMode.FixedSize, CanvasSize = Vector2.new(256, 256),
                ClipsDescendants = false,
            }, p)
            local img = make("ImageLabel", {
                Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = TEX_FUMO,
                ImageColor3 = c, ImageTransparency = transp,
            }, sg)
            table.insert(faces, { sg = sg, img = img })
        end
        return { p = p, faces = faces }
    end

    local function triangulo(a, b, c, w1, w2, grossura)
        local ab, ac, bc = b - a, c - a, c - b
        local abd, acd, bcd = ab:Dot(ab), ac:Dot(ac), bc:Dot(bc)
        if abd > acd and abd > bcd then c, a = a, c elseif acd > bcd and acd > abd then a, b = b, a end
        ab, ac, bc = b - a, c - a, c - b
        local dir = ac:Cross(ab).Unit
        local cima = bc:Cross(dir).Unit
        local tras = bc.Unit
        local alt = math.abs(ab:Dot(cima))
        w1.Size = Vector3.new(grossura or 0.05, alt, math.abs(ab:Dot(tras)))
        w1.CFrame = CFrame.fromMatrix((a + b) / 2, dir, cima, tras)
        w2.Size = Vector3.new(grossura or 0.05, alt, math.abs(ac:Dot(tras)))
        w2.CFrame = CFrame.fromMatrix((a + c) / 2, -dir, cima, -tras)
    end

    local function cunhaVazio(pai, nome)
        local w = Instance.new("WedgePart")
        w.Name = nome
        w.Anchored, w.CanCollide, w.CanQuery, w.CanTouch, w.CastShadow = true, false, false, false, false
        w.Material, w.Color, w.Transparency = Enum.Material.Neon, COR_VAZIO, 1
        w.Parent = pai
        return w
    end

    local function pintarTri(a, b, c, w1, w2, grossura)
        if (b - a):Cross(c - a).Magnitude > 0.02 then
            triangulo(a, b, c, w1, w2, grossura)
            w1.Transparency, w2.Transparency = 0, 0
        else
            w1.Transparency, w2.Transparency = 1, 1
        end
    end

    local function criarFenda(vd)
        local cc = vd and vd.cor or { C3(35, 100, 255), C3(220, 240, 255), C3(255, 215, 70) }
        local cB, cW = AZUL_BORDA, AZUL_BRANCO
        if vd and vd.x then cB, cW = cc[1], cc[2] end
        local pf = Instance.new("Folder")
        pf.Name = "FlashRift"
        pf.Parent = obterPasta()
        local function barraNova(c, transp)
            return peca("FlashRiftBar", Vector3.new(0.1, 0.1, 0.1), { Color = c, Transparency = transp }, pf)
        end
        local f = { pasta = pf, fundo = {}, bordas = {}, rachas = {}, cacos = {}, nevoa = {}, prox = 0, jit = {} }
        for i = 1, FATIAS do
            f.fundo[i] = {}
            for n = 1, 4 do f.fundo[i][n] = cunhaVazio(pf, "FlashRiftVoid") end
        end
        for lado = 1, 2 do
            f.bordas[lado] = {}
            for i = 1, FATIAS do
                f.bordas[lado][i] = { nucleo = barraNova(cW, 0), brilho = barraNova(cB, 0.6), moldura = barraNova(COR_VAZIO, 1) }
            end
        end
        if SETTINGS.DimJanela and not dentro and not previa then f.janela = ESP.criarJanela(pf) end
        local suavizar = previa or f.janela
        f.forma = { {}, {} }
        local semente = rng:NextNumber(1, 100)
        for lado = 1, 2 do
            for i = 0, FATIAS do
                f.forma[lado][i] = suavizar and math.clamp(1 + 0.55 * math.noise(i * 0.32 + 0.17, lado * 7.3, semente), 0.7, 1.35)
                    or rng:NextNumber(0.6, 1.4)
            end
        end
        f.torto = {}
        for i = 0, FATIAS do
            f.torto[i] = suavizar and math.clamp(2 * math.noise(i * 0.28 + 0.11, 3.1, semente), -1, 1) or rng:NextNumber(-1, 1)
        end
        for i = 1, NCACOS do
            local c = Instance.new("WedgePart")
            c.Name = "FlashRiftShard"
            c.Anchored, c.CanCollide, c.CanQuery, c.CanTouch, c.CastShadow = true, false, false, false, false
            c.Material = Enum.Material.Neon
            c.Color = (i % 3 == 0) and cW or cB
            c.Parent = pf
            f.cacos[i] = {
                p = c, t = rng:NextNumber(), vel = rng:NextNumber(0.45, 1.1), ang = rng:NextNumber(0, 6.28),
                raio = rng:NextNumber(0.55, 1.3), tam = rng:NextNumber(0.6, 2.6), giro = rng:NextUnitVector() * 7,
                tb = rng:NextNumber(0, 0.55),
            }
        end
        f.nevoa[1] = brilhoPlano(pf, C3(40, 90, 255), 0.25)
        f.nevoa[2] = brilhoPlano(pf, C3(130, 50, 220), 0.35)
        f.nevoa[3] = brilhoPlano(pf, C3(255, 130, 40), 0.3)
        f.nevoa[4] = brilhoPlano(pf, C3(255, 245, 225), 0.05)
        f.raiz = peca("FlashRiftAnchor", Vector3.new(1, 1, 1), { Transparency = 1 }, pf)
        f.py, f.pe, f.pd = {}, {}, {}
        if previa then
            f.telas = {}
            for j = 1, previa.n do
                f.telas[j] = peca("FlashRiftView", Vector3.new(1, 1, 0.05), { Transparency = 1 }, pf)
            end
        end
        if SETTINGS.DimFendaLuz then
            f.luz = make("PointLight", { Color = cB, Range = 12, Brightness = 2, Shadows = false }, f.raiz)
        end
        f.viva = { cB = cB, cW = cW, fundo = cB:Lerp(C3(150, 50, 255), 0.5) }
        f.emissor = make("ParticleEmitter", {
            Texture = TEX_FAISCA, LightEmission = 1, Rate = 0, Lifetime = NumberRange.new(0.3, 0.55),
            LockedToPart = true,
            Speed = NumberRange.new(30, 60), Shape = Enum.ParticleEmitterShape.Sphere,
            ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward, Orientation = Enum.ParticleOrientation.VelocityParallel,
            Color = ColorSequence.new(cW, cB), Squash = NumberSequence.new(1.5),
            Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 1.2), NumberSequenceKeypoint.new(1, 0) }),
        }, f.raiz)
        f.corre = {}
        for n = 1, 8 do f.corre[n] = barraNova(cW, 1) end
        return f
    end

    local function suave(x)
        x = math.clamp(x, 0, 1)
        return x * x * (3 - 2 * x)
    end

    local function esquinaPrevia(rot, xi, yi)
        local l = rot:PointToObjectSpace(Vector3.new(xi, yi, -1))
        local prof = math.max(-l.Z, 0.05)
        return math.abs(l.X) / prof, math.abs(l.Y) / prof
    end

    local function atualizarPrevia(f, cf, k, H, rasga, abre, esp)
        local pv, telas = f.janela or previa, f.janela and f.janela.telas or f.telas
        if not pv or not telas then return false end
        local Hh = H * 0.5 * rasga
        if not (f.janela or SETTINGS.DimPrevia) or abre <= 0.1 or Hh < 1 then
            for _, t in ipairs(pv.tiras) do t.gui.Enabled = false end
            return false
        end
        if pv.atualizar then pv.atualizar() end
        local N, pe, pd = pv.n, f.pe, f.pd
        local s = TH_PREVIA / Hh
        local pps = 800 / (2 * Hh)
        local zc = 0.16

        local cam = Workspace.CurrentCamera
        local px, atras = 0, false
        if cam then
            local olho = cf:PointToObjectSpace(cam.CFrame.Position)
            atras = olho.Z < 0
            px = math.clamp(olho.X * (atras and -0.12 or 0.12), -20, 20)
        end
        local B = CFrame.lookAt(pv.eye, pv.eye + pv.dir) * CFrame.new(px, 0, 0)

        local J, ex, ey, Dv = f.janela, 0, 0, 1
        if J then
            local olho = cam and cf:PointToObjectSpace(cam.CFrame.Position) or Vector3.new(0, 0, 40)
            local D = math.max(math.abs(olho.Z), 2)
            Dv = math.min(D, Hh * 1.43)
            ex = math.clamp((atras and -olho.X or olho.X) / D, -2.5, 2.5) * Dv
            ey = math.clamp(olho.Y / D, -2.5, 2.5) * Dv
            J.quadro(cf, atras, ex, ey, Dv, Hh)
        end

        local function borda(u)
            local x = (u + 1) * 0.5 * FATIAS
            local i = math.clamp(math.floor(x), 0, FATIAS - 1)
            local a = x - i
            return pe[i] + (pe[i + 1] - pe[i]) * a, pd[i] + (pd[i + 1] - pd[i]) * a
        end

        for j = 1, N do
            local t, tela = pv.tiras[j], telas[j]
            local u0, u1 = -1 + 2 * (j - 1) / N, -1 + 2 * j / N
            local e1, d1 = borda(u0)
            local e2, d2 = borda(u1)
            local eIn, eOut = math.max(e1, e2), math.min(e1, e2)
            local dIn, dOut = math.min(d1, d2), math.max(d1, d2)
            for i = math.ceil((u0 + 1) * 0.5 * FATIAS - 1e-6), math.floor((u1 + 1) * 0.5 * FATIAS + 1e-6) do
                if i >= 0 and i <= FATIAS then
                    if pe[i] > eIn then eIn = pe[i] end
                    if pe[i] < eOut then eOut = pe[i] end
                    if pd[i] < dIn then dIn = pd[i] end
                    if pd[i] > dOut then dOut = pd[i] end
                end
            end
            local eU = (eIn + eOut) * 0.5
            local dU = (dIn + dOut) * 0.5
            local ancho = dU - eU
            if ancho < 0.4 then
                t.gui.Enabled = false
            else
                local dy = (u1 - u0) * Hh
                local ya, yb = u0 * Hh - dy * 0.02, u1 * Hh + dy * 0.02
                tela.Size = Vector3.new(ancho, yb - ya, 0.05)
                local z = zc + (j % 2) * 0.008 + (f.secundaria and 0.012 or 0)
                tela.CFrame = cf * CFrame.new((eU + dU) * 0.5, (ya + yb) * 0.5, atras and (-0.42 - z) or z)
                t.gui.Face = atras and Enum.NormalId.Front or Enum.NormalId.Back
                if atras then eU, dU = -dU, -eU end
                if t.gui.Adornee ~= tela then t.gui.Adornee = tela end

                local ond = (math.sin(relogio * 2.4 + j * 0.5) + 0.6 * math.sin(relogio * 3.7 + j * 0.9)) * 0.02
                local x0, x1, z0, z1 = eU * s, dU * s, ya * s, yb * s
                if J then
                    ond = 0
                    x0, x1, z0, z1 = (eU - ex) / Dv, (dU - ex) / Dv, (ya - ey) / Dv, (yb - ey) / Dv
                end
                local rot = CFrame.lookAt(Vector3.zero, Vector3.new((x0 + x1) * 0.5 + ond, (z0 + z1) * 0.5, -1))
                local ax, ay = esquinaPrevia(rot, x0, z0)
                local bx, by = esquinaPrevia(rot, x1, z0)
                local cx, cy = esquinaPrevia(rot, x0, z1)
                local dx, dy2 = esquinaPrevia(rot, x1, z1)
                local tanX = math.max(ax, bx, cx, dx, 0.001)
                local tanY = math.max(ay, by, cy, dy2, 0.001)
                t.cam.CFrame = J and CFrame.new(ex, ey, Dv) * rot or B * rot
                t.cam.FieldOfView = math.clamp(2 * math.deg(math.atan(tanY)), 1, 120)

                local hpx = math.clamp(math.floor((yb - ya) * pps + 0.5), 6, 160)
                local wpx = math.clamp(math.floor(hpx * tanX / tanY / 4 + 0.5) * 4, 8, 1400)
                local aspNovo, aspAtual = wpx / hpx, t.ch > 0 and t.cw / t.ch or 0
                if aspAtual == 0 or math.abs(aspNovo - aspAtual) > aspAtual * 0.04 or hpx > t.ch * 1.5 or hpx < t.ch * 0.6 then
                    t.cw, t.ch = wpx, hpx
                    t.gui.CanvasSize = Vector2.new(wpx, hpx)
                end
                t.gui.Enabled = true
                local al = math.clamp((abre - 0.1) * 3.4 - math.abs((u0 + u1) * 0.5) * 0.6, 0, 1)
                t.vp.ImageTransparency = 1 - al
                if J then J.pintar(j, rot, tanY * t.cw / t.ch, tanY, al) end
            end
        end
        return true
    end

    local function posicionarFenda(pos, dir, p, k, dt, forte, roll, costura, vd, bang)
        if not fenda then fenda = criarFenda(vd) end
        local f = fenda
        local cf = CFrame.lookAt(pos, pos + dir) * CFrame.Angles(0, 0, roll or 0)
        local H = (6 + 74 * p) * k * (1 + ((bang or 1) - 1) * 0.35)
        local rasga = suave(p / 0.35)
        local abre = suave((p - 0.25) / 0.75)
        local W = (0.25 + 17 * abre) * k * (1 + 0.04 * math.sin(relogio * 18))
        local esp = math.max((0.25 + 0.8 * p) * k, 0.45)
        local mC = 1 - math.clamp(costura or 0, 0, 1)
        W = W * mC * (bang or 1) * (vd and vd.larg or 1)
        esp = esp * (1 + (1 - mC) * 1.3)

        if relogio >= f.prox then
            f.prox = relogio + 0.06
            for i = 0, FATIAS do f.jit[i] = rng:NextNumber(-1, 1) end
        end

        local function W3(x, y, z) return cf:PointToWorldSpace(Vector3.new(x, y, z)) end
        local function W3p(v) return cf:PointToWorldSpace(v) end
        f.cf = cf
        local function perfil(i)
            local u = i / FATIAS * 2 - 1
            local y = u * H * 0.5 * rasga
            local corpo = (PERFIS[vd and vd.perfil] or PERFIS.lente)(u)
            local meio = f.torto[i] * (0.6 + 2.2 * abre) * k * (1 - math.abs(u)) * mC
            local tremor = (f.jit[i] or 0) * ((f.telas or f.janela) and 0 or 0.2) * k * corpo * math.sqrt(mC)
            return y, meio - W * corpo * f.forma[1][i] + tremor, meio + W * corpo * f.forma[2][i] + tremor
        end

        f.lente = f.lente or { py = {}, pe = {}, pd = {} }
        f.lente.cf = cf
        for i = 0, FATIAS do
            f.lente.py[i], f.lente.pe[i], f.lente.pd[i] = perfil(i)
        end
        local poli, topo = f.abertura, 0
        if poli then
            for _, v in ipairs(poli) do topo = math.max(topo, math.abs(v.Y)) end
        end
        local function contorno(i)
            if not poli or topo < 1 then return f.lente.py[i], f.lente.pe[i], f.lente.pd[i] end
            local y = (i / FATIAS * 2 - 1) * topo * 0.985
            local e, d = math.huge, -math.huge
            for n = 1, #poli do
                local A, B = poli[n], poli[n % #poli + 1]
                if (A.Y <= y and B.Y > y) or (B.Y <= y and A.Y > y) then
                    local x = A.X + (B.X - A.X) * (y - A.Y) / (B.Y - A.Y)
                    e, d = math.min(e, x), math.max(d, x)
                end
            end
            if e > d then e, d = 0, 0 end
            return y, e, d
        end
        if poli and topo >= 1 then
            H, rasga = topo * 2, 1
            for _, v in ipairs(poli) do W = math.max(W, math.abs(v.X) * 0.75) end
        end

        local y0, e0, d0 = contorno(0)
        f.py[0], f.pe[0], f.pd[0] = y0, e0, d0
        for i = 1, FATIAS do
            local y1, e1, d1 = contorno(i)
            f.py[i], f.pe[i], f.pd[i] = y1, e1, d1
            local t = f.fundo[i]
            local A, B = W3(e0, y0, -0.2), W3(d0, y0, -0.2)
            local C, D = W3(d1, y1, -0.2), W3(e1, y1, -0.2)
            pintarTri(A, B, C, t[1], t[2], 0.6)
            pintarTri(A, C, D, t[3], t[4], 0.6)
            for lado = 1, 2 do
                local b = f.bordas[lado][i]
                local a = W3(lado == 1 and e0 or d0, y0, 0.5 * k)
                local c = W3(lado == 1 and e1 or d1, y1, 0.5 * k)
                if barra(b.nucleo, a, c, esp * 0.6) then b.nucleo.Transparency = 0 end
                if barra(b.brilho, a, c, esp * 2) then b.brilho.Transparency = 0.62 end
            end
            y0, e0, d0 = y1, e1, d1
        end

        local cam = Workspace.CurrentCamera
        local zM = (cam and cf:PointToObjectSpace(cam.CFrame.Position).Z < 0) and -0.64 or 0.22
        for lado = 1, 2 do
            local borda = lado == 1 and f.pe or f.pd
            for i = 1, FATIAS do
                local m = f.bordas[lado][i].moldura
                local a, b = W3(borda[i - 1], f.py[i - 1], zM), W3(borda[i], f.py[i], zM)
                local larg = SETTINGS.DimFaixaPreta * mC
                local d = (b - a).Magnitude
                if (f.telas or f.janela) and p > 0.05 and larg > 0.02 and d > 0.02 then
                    m.Size = Vector3.new(larg, 0.02, d + math.min(larg, 0.6))
                    m.CFrame = CFrame.lookAt(a:Lerp(b, 0.5), b, cf.LookVector)
                    m.Transparency = 0
                else
                    m.Transparency = 1
                end
            end
        end

        local function perim(t)
            local idx = t * 2 * FATIAS
            local lado, i = 1, idx
            if idx >= FATIAS then lado, i = 2, 2 * FATIAS - idx end
            local i0 = math.clamp(math.floor(i), 0, FATIAS - 1)
            local fr = i - i0
            local tab = lado == 1 and f.pe or f.pd
            return W3(tab[i0] + (tab[i0 + 1] - tab[i0]) * fr, f.py[i0] + (f.py[i0 + 1] - f.py[i0]) * fr, 0.6 * k)
        end
        for n, rn in ipairs(f.corre) do
            if abre > 0.4 and mC > 0.2 then
                local t0 = (relogio * 0.22 + n / #f.corre) % 1
                rn.Transparency = barra(rn, perim(t0), perim((t0 + 0.035) % 1), math.max(esp * 1.1, 0.5)) and 0 or 1
            else
                rn.Transparency = 1
            end
        end

        for _, c in ipairs(f.cacos) do
            c.t = c.t + dt * c.vel * (forte and 1.8 or 1)
            if c.t >= 1 then c.t = c.t % 1 c.ang = rng:NextNumber(0, 6.28) end
            local dist = (1 - c.t * c.t) * c.raio
            local ang = c.ang + c.t * 3.5
            local ponto = W3(math.cos(ang) * dist * H * 0.6, math.sin(ang) * dist * H * 0.6, (1 - c.t) * 9 * k + 0.8)
            local tam = c.tam * math.max(k, 0.6) * math.sin(math.pi * c.t)
            c.p.Size = Vector3.new(0.25, math.max(tam, 0.3), math.max(tam * 1.8, 0.5))
            c.p.CFrame = CFrame.new(ponto) * CFrame.Angles(c.giro.X * c.t, c.giro.Y * c.t, c.giro.Z * c.t)
            c.p.Transparency = p > 0.08 and (c.tb + (1 - c.tb) * math.clamp(1 - math.sin(math.pi * c.t) * 1.4, 0, 1)) or 1
        end

        local usaPrevia = atualizarPrevia(f, cf, k, H, rasga, abre, esp)
        local tam = { { 2.4, 0.8 }, { 1.8, 0.6 }, { 1.2, 0.3 }, { 0.6, 0.16 } }
        for i, n in ipairs(f.nevoa) do
            local larg = W * tam[i][1] * (1 + 0.08 * math.sin(relogio * (3 + i) + i))
            n.p.CFrame = cf * CFrame.new(0, 0, 0.15 + 0.04 * i)
            n.p.Size = Vector3.new(math.max(larg, 0.1), math.max(math.min(larg * 2, H * tam[i][2]), 0.1), 0.05)
            local giro = ((i % 2 == 0 and -1 or 1) * relogio * (20 + 14 * i) * SETTINGS.DimFendaVida) % 360
            local pulso = math.sin(relogio * (2.5 + i * 0.8) + i * 2) * SETTINGS.DimFendaVida
            for _, face in ipairs(n.faces) do
                face.img.Rotation = giro
                face.img.ImageTransparency = math.clamp(({ 0.1, 0.15, 0.15, 0 })[i] + 0.15 * pulso, 0, 0.6)
                face.sg.Brightness = 2 + 0.8 * pulso
                face.sg.Enabled = abre > 0.02 and not f.janela and not usaPrevia and fenda ~= fenda2 and not f.secundaria
            end
        end

        if not SETTINGS.DimContorno then
            for lado = 1, 2 do
                for i = 1, FATIAS do
                    local b = f.bordas[lado][i]
                    b.nucleo.Transparency, b.brilho.Transparency = 1, 1
                end
            end
            for _, rn in ipairs(f.corre) do rn.Transparency = 1 end
        end
        f.raiz.CFrame = cf * CFrame.new(0, 0, 2 * k)
        f.raiz.Size = Vector3.new(W * 2 + 14 * k, H * 0.9, 6 * k)
        if f.luz then
            f.luz.Range = math.min(12 + 48 * p + 40 * bangFlash, 60)
            f.luz.Brightness = 2 + 7 * p + math.abs(math.noise(relogio * 12, 1)) * 3 + 6 * (1 - mC) + 14 * bangFlash
        end

        local vida, viva = SETTINGS.DimFendaVida, f.viva
        for i, c in ipairs(f.cacos) do
            local base = (i % 3 == 0) and viva.cW or viva.cB
            local cintila = math.max(math.sin(relogio * 9 + i * 1.7), 0) ^ 4
            c.p.Color = base:Lerp(Color3.new(1, 1, 1), math.clamp(cintila * vida, 0, 1))
        end
        f.emissor.Rate = (15 + 90 * p) * (forte and 1.8 or 1) + 700 * bangFlash
    end

    local function dentroDe(o, ponto)
        local L = o.cf:PointToObjectSpace(ponto)
        for i = 1, FATIAS do
            local y0, y1 = o.py[i - 1], o.py[i]
            if L.Y >= y0 and L.Y <= y1 and y1 > y0 then
                local a = (L.Y - y0) / (y1 - y0)
                local e = o.pe[i - 1] + (o.pe[i] - o.pe[i - 1]) * a
                local d = o.pd[i - 1] + (o.pd[i] - o.pd[i - 1]) * a
                return L.X > e + 0.1 and L.X < d - 0.1
            end
        end
        return false
    end

    local function recortar(f, o)
        local function testar(seg)
            if seg.Transparency < 1 and dentroDe(o, seg.Position) then seg.Transparency = 1 end
        end
        for lado = 1, 2 do
            for _, b in ipairs(f.bordas[lado]) do testar(b.nucleo) testar(b.brilho) testar(b.moldura) end
        end
        for _, seg in ipairs(f.corre) do testar(seg) end
    end

    local function criarVidro(f)
        local N = 12
        local v = { N = N, raios = {}, cacos = {}, onda = {} }
        local function cunha(nome, material, cor)
            local w = cunhaVazio(f.pasta, nome)
            w.Material, w.Color = material, cor
            return w
        end
        local function barraV(cor)
            return peca("FlashRiftCrack", Vector3.new(0.1, 0.1, 0.1), { Color = cor, Transparency = 1 }, f.pasta)
        end
        for i = 1, N do
            local q = {
                ang = (i + rng:NextNumber(-0.3, 0.3)) / N * math.pi * 2,
                d = { 0, rng:NextNumber(2.6, 4.6), rng:NextNumber(6, 9), rng:NextNumber(10.5, 14) },
                torto = { 0, rng:NextNumber(-0.1, 0.1), rng:NextNumber(-0.13, 0.13), rng:NextNumber(-0.13, 0.13) },
                linhas = {}, aneis = {},
            }
            for j = 1, 3 do q.linhas[j], q.aneis[j] = barraV(C3(235, 248, 255)), barraV(C3(150, 215, 255)) end
            v.raios[i] = q
        end
        for i = 1, N do
            for j = 1, 3 do
                for metade = 1, 2 do
                    local c = {
                        i = i, j = j, metade = metade,
                        solta = j < 3,
                        forca = ({ 11, 7, 3 })[j] * rng:NextNumber(0.5, 1.4),
                        frente = rng:NextNumber(1.5, ({ 12, 9, 4 })[j]),
                        giro = rng:NextNumber(-7, 7), rot = rng:NextNumber(-1.2, 1.2),
                        eixo = rng:NextNumber(0, 6.28), fase = rng:NextNumber(0, 6.28),
                        dl = (j == 2 and 0 or 0.25) + rng:NextNumber(0, 0.12),
                        E = 0, fl = 0, land = 0, landed = false,
                        g1 = cunha("FlashRiftGlass", Enum.Material.Glass, C3(175, 220, 255)),
                        g2 = cunha("FlashRiftGlass", Enum.Material.Glass, C3(175, 220, 255)),
                    }
                    c.g1.Reflectance, c.g2.Reflectance = 0.3, 0.3
                    table.insert(v.cacos, c)
                end
            end
        end
        for n = 1, 24 do v.onda[n] = barraV(C3(225, 245, 255)) end
        local pf = peca("FlashRiftSpark", Vector3.new(0.2, 0.2, 0.2), { Transparency = 1 }, f.pasta)
        v.faisca = { p = pf, e = make("ParticleEmitter", {
            Texture = TEX_FAISCA, LightEmission = 1, Rate = 0, Lifetime = NumberRange.new(0.25, 0.5),
            Speed = NumberRange.new(14, 28), SpreadAngle = Vector2.new(180, 180),
            Color = ColorSequence.new(C3(255, 255, 255), C3(120, 200, 255)),
            Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 0) }),
        }, pf) }
        return v
    end

    local function amostrarMundo(f, ponto)
        local padrao = Color3.fromRGB(135, 170, 235)
        local cam = workspace.CurrentCamera
        if not cam then return padrao, Enum.Material.SmoothPlastic end
        local origem = cam.CFrame.Position
        local d = ponto - origem
        if d.Magnitude < 0.1 then return padrao, Enum.Material.SmoothPlastic end
        local filtro = { f.pasta }
        if Character then table.insert(filtro, Character) end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = filtro
        local r = workspace:Raycast(origem, d.Unit * 700, params)
        if not r or r.Instance.Name:sub(1, 5) == "Flash" then return padrao, Enum.Material.SmoothPlastic end
        local cor
        if r.Instance:IsA("Terrain") then cor = r.Instance:GetMaterialColor(r.Material)
        elseif r.Instance:IsA("BasePart") then cor = r.Instance.Color end
        local mat = r.Material
        if mat == Enum.Material.Air or mat == Enum.Material.Water or mat == Enum.Material.Neon
            or mat == Enum.Material.Glass or mat == Enum.Material.ForceField then
            mat = Enum.Material.SmoothPlastic
        end
        return cor or padrao, mat
    end

    local function atualizarQuebras(f, outro, k, p, costura)
        if not f.vidro then f.vidro = criarVidro(f) end
        local v, cf = f.vidro, f.cf
        local N = v.N
        local c01 = math.clamp(costura or 0, 0, 1)
        local real = SETTINGS.DimQuebraRealidade
        local corMundo = real and SETTINGS.DimCacosCorMundo
        local cr = real and math.clamp(fechaLin, 0, 1) or c01
        local esc = k / 0.4
        local agora = os.clock()
        local function W2(pt, z) return cf:PointToWorldSpace(Vector3.new(pt.X, pt.Y, z)) end

        if p >= 0.35 and not v.t0 then
            v.t0 = agora
            bangFlash = math.max(bangFlash, 1)
        end
        local idade = v.t0 and (agora - v.t0) or 0
        local idE = real and math.max(idade - SETTINGS.DimHitStop, 0) or idade
        local ex = 1 - (1 - math.clamp(idE / 0.75, 0, 1)) ^ 4
        local E = ex * (1 - math.clamp(cr / 0.75, 0, 1) ^ 3)
        local flutBase = math.clamp((idE - 0.6) / 0.4, 0, 1)
        local flut = flutBase * (1 - cr)
        local some = real and (1 - math.clamp((cr - 0.8) / 0.2, 0, 1)) or (1 - math.clamp((c01 - 0.85) / 0.15, 0, 1))
        if real and cr >= 0.8 and not v.t1 then v.t1 = agora end

        local function borda(ang)
            for d = 45 * k, 0, -0.3 do
                local ponto = W2(Vector2.new(math.cos(ang) * d, math.sin(ang) * d), 0)
                if dentroDe(f.lente, ponto) or (outro and dentroDe(outro.lente, ponto)) then return d end
            end
            return 0
        end

        local nos = {}
        for i, q in ipairs(v.raios) do
            local d0 = borda(q.ang)
            nos[i] = {}
            for j = 1, 4 do
                local d, a = d0 + q.d[j] * esc, q.ang + q.torto[j]
                nos[i][j] = Vector2.new(math.cos(a) * d, math.sin(a) * d)
            end
        end

        local Em, eo = E, nil
        if real then
            eo = {}
            for i = 1, N do eo[i] = 0 end
            local soma, n = 0, 0
            for _, c in ipairs(v.cacos) do
                if c.solta then
                    local q = math.clamp((cr - c.dl) / 0.45, 0, 1)
                    c.E = ex * (1 - q ^ 2.2)
                    c.fl = flutBase * (1 - q)
                    c.land = 0
                    if q >= 1 and cr > 0 then
                        c.land = math.clamp(1 - (cr - c.dl - 0.45) / 0.15, 0, 1)
                        if not c.landed then c.landed = true c.faisca = true end
                    end
                    soma, n = soma + c.E, n + 1
                    if c.j == 2 then eo[c.i] = math.max(eo[c.i], c.E) end
                end
            end
            Em = soma / math.max(n, 1)
        end

        if Em > 0.02 then
            local poli = {}
            for i = 1, N do
                local a = real and math.clamp((eo[i] + eo[(i - 2) % N + 1]) * 0.8, 0, 1) or math.clamp(E * 1.6, 0, 1)
                poli[i] = nos[i][1]:Lerp(nos[i][3], a)
            end
            f.abertura = poli
        else
            f.abertura = nil
        end

        local trincaVis, aneisOn = 1, true
        if real then
            if SETTINGS.DimTrincas == "nunca" then
                trincaVis, aneisOn = 0, false
            elseif SETTINGS.DimTrincas == "breve" then
                trincaVis, aneisOn = 1 - math.clamp((idade - 0.15) / 0.45, 0, 1), false
            end
        end
        local fi = real and math.clamp(1 - Em * 4, 0, 1) or (E < 0.1 and 1 or 0)
        for i, q in ipairs(v.raios) do
            local prox = i % N + 1
            for j = 1, 3 do
                local cresce = math.clamp((p - 0.05 - j * 0.09) / 0.12, 0, 1) * some
                local grosso = (j == 1 and 0.16 or 0.09) * math.max(esc, 0.6) * (1 + c01 * 1.5)
                local a, b = nos[i][j], nos[i][j + 1]
                local l, an = q.linhas[j], q.aneis[j]
                local tl = (j == 3) and 0 or (1 - fi)
                local ta = (j >= 2) and 0.15 or (0.15 + 0.85 * (1 - fi))
                l.Transparency = (trincaVis > 0.02 and cresce > 0 and (j == 3 or fi > 0.02) and barra(l, W2(a, 0.45), W2(a:Lerp(b, cresce), 0.45), grosso * (0.4 + 0.6 * trincaVis))) and (1 - (1 - tl) * trincaVis) or 1
                local c, d = nos[i][j + 1], nos[prox][j + 1]
                an.Transparency = (aneisOn and cresce > 0 and (j >= 2 or fi > 0.02) and barra(an, W2(c, 0.45), W2(c:Lerp(d, cresce), 0.45), grosso * 0.8)) and ta or 1
            end
        end

        for _, c in ipairs(v.cacos) do
            local a, b = c.i, c.i % N + 1
            local P1 = nos[a][c.j]
            local P2 = c.metade == 1 and nos[a][c.j + 1] or nos[b][c.j + 1]
            local P3 = c.metade == 1 and nos[b][c.j + 1] or nos[b][c.j]
            local area = math.abs((P2.X - P1.X) * (P3.Y - P1.Y) - (P2.Y - P1.Y) * (P3.X - P1.X))
            local Ec = real and c.E or E
            if c.solta and area > 0.1 and (Ec > 0.02 or (real and c.land > 0)) then
                local m = (P1 + P2 + P3) / 3
                local u = m.Magnitude > 0.01 and m.Unit or Vector2.new(0, 1)
                local flc = real and c.fl or flut
                local balanco = math.sin(agora * 1.7 + c.fase) * 0.5 * flc
                local forca = c.forca * (real and 1.15 or 1)
                local centro = m + u * (forca * esc * Ec) + Vector2.new(balanco, -2 * esc * Ec * Ec)
                local eixo = Vector3.new(math.cos(c.eixo), math.sin(c.eixo), 0)
                local giro = Ec * c.giro * (real and 0.55 or 1) + flc * math.sin(agora * 1.3 + c.fase) * 0.9
                local base = cf * CFrame.new(centro.X, centro.Y, 0.5 + c.frente * esc * Ec + balanco)
                    * CFrame.fromAxisAngle(eixo, giro) * CFrame.Angles(0, 0, c.rot * Ec)
                local function canto(P)
                    local r = (P - m) * 0.93
                    return base:PointToWorldSpace(Vector3.new(r.X, r.Y, 0))
                end
                triangulo(canto(P1), canto(P2), canto(P3), c.g1, c.g2, 0.12)
                if real and c.faisca then
                    c.faisca = false
                    if SETTINGS.DimCacosSolda and v.faisca then
                        v.faisca.p.Position = W2(m, 0.6)
                        v.faisca.e:Emit(5)
                    end
                end
                if corMundo then
                    if not c.cor then c.cor, c.mat = amostrarMundo(f, W2(m, 0)) end
                    local col = c.cor:Lerp(Color3.new(0.03, 0.05, 0.16), 0.3 * (1 - math.abs(math.cos(giro))))
                    local mat = c.mat
                    if c.land > 0 and SETTINGS.DimCacosSolda then
                        col = col:Lerp(Color3.new(1, 1, 1), c.land)
                        mat = Enum.Material.Neon
                    end
                    if c.matAt ~= mat then c.matAt = mat c.g1.Material = mat c.g2.Material = mat end
                    c.g1.Color, c.g2.Color = col, col
                    c.g1.Reflectance, c.g2.Reflectance = 0, 0
                    c.g1.Transparency, c.g2.Transparency = 0.04, 0.04
                else
                    local brilho = math.max(math.sin(giro * 2 + c.fase), 0) ^ 6
                    local transp = 0.5 - 0.45 * brilho
                    c.g1.Transparency, c.g2.Transparency = transp, transp
                end
            else
                c.g1.Transparency, c.g2.Transparency = 1, 1
            end
        end

        local o = idade / 0.4
        local selo = (real and v.t1) and ((agora - v.t1) / 0.3) or nil
        local oo = selo or o
        for n, seg in ipairs(v.onda) do
            local ok = false
            if selo and selo < 1 or (not selo and v.t0 and o < 1 and c01 == 0) then
                local a1, a2 = (n - 1) / 24 * math.pi * 2, n / 24 * math.pi * 2
                local raio = (3 + 32 * (1 - (1 - oo) ^ 2)) * esc
                ok = barra(seg, W2(Vector2.new(math.cos(a1), math.sin(a1)) * raio, 0.8),
                    W2(Vector2.new(math.cos(a2), math.sin(a2)) * raio, 0.8), math.max((1 - oo) * 0.9 * esc, 0.05))
            end
            seg.Transparency = ok and math.clamp(oo, 0, 1) or 1
        end
    end

    local function posicionarEstilo(pos, dir, p, k, dt, forte, roll, costura, vd, bang)
        if not (vd and vd.x) then
            posicionarFenda(pos, dir, p, k, dt, forte, roll, costura, vd, bang)
            atualizarQuebras(fenda, nil, k, p, costura)
            return
        end
        posicionarFenda(pos, dir, p, k, dt, forte, roll + ABRE_X, costura, vd, bang)
        local primeiro = fenda
        fenda = fenda2
        if fenda then fenda.secundaria = true end
        posicionarFenda(pos, dir, math.clamp((p - 0.25) / 0.75, 0, 1), k, dt, forte, roll - ABRE_X, costura, vd, bang)
        fenda2, fenda = fenda, primeiro
        fenda2.emissor.Enabled = false
        if fenda2.luz then fenda2.luz.Enabled = false end
        recortar(fenda, fenda2)
        recortar(fenda2, fenda)
        atualizarQuebras(fenda, fenda2, k, p, costura)
    end

    local PROPS_LIGHT = { "Ambient", "OutdoorAmbient", "Brightness", "ClockTime", "ColorShift_Top", "ColorShift_Bottom",
        "FogColor", "FogEnd", "FogStart", "ExposureCompensation", "EnvironmentDiffuseScale", "EnvironmentSpecularScale", "GlobalShadows" }

    local function aplicarLuz()
        Lighting.Ambient = C3(40, 55, 120)
        Lighting.OutdoorAmbient = C3(70, 95, 180)
        Lighting.Brightness = 1.4
        Lighting.ClockTime = 0
        Lighting.ColorShift_Top = C3(70, 110, 230)
        Lighting.ColorShift_Bottom = C3(20, 30, 90)
        Lighting.FogColor = ESP.marinho
        Lighting.FogStart = 6000
        Lighting.FogEnd = 100000
        Lighting.GlobalShadows = false
        pcall(function() Lighting.ExposureCompensation = 0.2 end)
    end

    local function entrarLuz()
        guardado = { props = {}, filhos = {}, pos = {} }
        for _, n in ipairs(PROPS_LIGHT) do
            local ok, v = pcall(function() return Lighting[n] end)
            if ok then guardado.props[n] = v end
        end
        for _, ch in ipairs(Lighting:GetChildren()) do
            if ch.Name ~= "TzeMotionBlur" and not ch.Name:match("^FlashDim") then
                if ch:IsA("PostEffect") then
                    table.insert(guardado.pos, { ch, ch.Enabled })
                    ch.Enabled = false
                elseif ch:IsA("Sky") or ch:IsA("Atmosphere") then
                    table.insert(guardado.filhos, ch)
                end
            end
        end
        for _, ch in ipairs(guardado.filhos) do ch.Parent = nil end

        aplicarLuz()
        local sky = make("Sky", {
            Name = "FlashDimSky", SkyboxBk = "", SkyboxDn = "", SkyboxFt = "", SkyboxLf = "", SkyboxRt = "", SkyboxUp = "",
            StarCount = math.clamp(SETTINGS.DimEstrelas, 0, 5000), CelestialBodiesShown = false,
        }, Lighting)
        local bloom = make("BloomEffect", { Name = "FlashDimBloom", Intensity = 1.1, Size = 36, Threshold = 0.85 }, Lighting)
        local cc = make("ColorCorrectionEffect", {
            Name = "FlashDimCC", Saturation = 0.2, Contrast = 0.18, TintColor = C3(225, 235, 255), Brightness = 0,
        }, Lighting)
        guardado.meus = { sky = sky, bloom = bloom, cc = cc }
    end

    local function sairLuz()
        if not guardado then return end
        for _, o in pairs(guardado.meus or {}) do pcall(function() o:Destroy() end) end
        for n, v in pairs(guardado.props) do pcall(function() Lighting[n] = v end) end
        for _, par in ipairs(guardado.pos) do pcall(function() par[1].Enabled = par[2] end) end
        for _, ch in ipairs(guardado.filhos) do pcall(function() ch.Parent = Lighting end) end
        guardado = nil
    end

    local BORDA_TEMPESTADE = 900
    local SEGS = 18
    local TONS = { Color3.fromRGB(0, 140, 255), Color3.fromRGB(0, 70, 220), Color3.fromRGB(20, 40, 160), Color3.fromRGB(60, 190, 255) }

    local function criarTempestade(m)
        if not SETTINGS.DimTempestade then return end
        local pasta = m.ancora.Parent
        local t = { raios = {}, prox = relogio }
        for i = 1, math.clamp(math.floor(SETTINGS.DimTempestadeRaios), 1, 10) do
            local b = { partes = {}, pontas = {}, vida = 0, idade = 0 }
            for j = 1, SEGS do
                b.partes[j] = peca("FlashDimRaio", Vector3.new(1, 1, 1), { Material = Enum.Material.Neon, Transparency = 1 }, pasta)
            end
            for j = 1, 2 do
                local p = peca("FlashDimImpacto", Vector3.new(1, 1, 1), { Transparency = 1 }, pasta)
                b.pontas[j] = {
                    p = p,
                    luz = make("PointLight", { Range = 60, Brightness = 0, Shadows = false }, p),
                    fx = make("ParticleEmitter", {
                        Texture = TEX_FAISCA, LightEmission = 1, Rate = 0, Lifetime = NumberRange.new(0.6, 1.4),
                        Speed = NumberRange.new(30, 90), SpreadAngle = Vector2.new(180, 180), Drag = 2,
                        Size = NumberSequence.new(8, 0), Transparency = NumberSequence.new(0, 1),
                    }, p),
                }
            end
            t.raios[i] = b
        end
        m.tempestade = t
    end

    local function nascerRaio(b)
        local ang = rng:NextNumber(0, math.pi * 2)
        local ang2 = ang + rng:NextNumber(0.25, 0.8) * (rng:NextNumber() < 0.5 and -1 or 1)
        local function borda(a, y)
            local r = BORDA_TEMPESTADE * rng:NextNumber(0.85, 1.05)
            return Vector3.new(math.cos(a) * r, y, math.sin(a) * r)
        end
        b.A = borda(ang, rng:NextNumber(150, 600))
        b.B = borda(ang2, rng:NextNumber(-350, 120))
        local meio = (b.A + b.B) / 2
        b.C = meio + Vector3.new(meio.X, 0, meio.Z).Unit * rng:NextNumber(0, 160) + Vector3.new(0, rng:NextNumber(-200, 250), 0)
        b.larg = rng:NextNumber(3, 12)
        b.vida, b.idade = rng:NextNumber(2.5, 5), 0
        b.seed = rng:NextNumber(1, 500)
        local cor = TONS[rng:NextInteger(1, #TONS)]
        for _, p in ipairs(b.partes) do p.Color = cor end
        for _, e in ipairs(b.pontas) do
            e.luz.Color = cor
            e.fx.Color = ColorSequence.new(cor)
            e.emitiu = false
        end
    end

    local function atualizarTempestade(dt, root)
        local t = mundo and mundo.tempestade
        if not t then return end
        local vel = math.clamp(shownSpeed / 850, 0, 1)
        local o = Vector3.new(root.Position.X, SETTINGS.DimAltura, root.Position.Z)
        for _, b in ipairs(t.raios) do
            if b.vida <= 0 and relogio >= t.prox then
                nascerRaio(b)
                t.prox = relogio + rng:NextNumber(0.4, 1.3) * (1 - 0.5 * vel)
            end
            if b.vida > 0 then
                b.idade += dt
                local k = math.clamp(b.idade / b.vida, 0, 1)
                local cresce = math.clamp(k / 0.3, 0, 1)
                cresce = cresce * cresce * (3 - 2 * cresce)
                local some = math.clamp((1 - k) / 0.35, 0, 1)
                local jitter = (b.B - b.A).Magnitude * 0.07
                local fluxo = relogio * (0.8 + vel)
                local function ponto(u)
                    local p = b.A:Lerp(b.C, u):Lerp(b.C:Lerp(b.B, u), u)
                    local env = math.sin(u * math.pi) * jitter
                    return o + p + Vector3.new(
                        math.noise(u * 7, fluxo, b.seed),
                        math.noise(u * 7, fluxo, b.seed + 31),
                        math.noise(u * 7, fluxo, b.seed + 67)) * 2 * env
                end
                local camPos = Workspace.CurrentCamera.CFrame.Position
                local perto = SETTINGS.DimTempestadePerto or 0.35
                local function naTela(v) return camPos:Lerp(v, perto) end
                local ant = naTela(ponto(0))
                for j, p in ipairs(b.partes) do
                    local u = j / SEGS
                    local atual = naTela(ponto(math.min(u, cresce)))
                    local len = (atual - ant).Magnitude
                    local w = b.larg * (0.25 + 0.75 * math.sin((u - 0.5 / SEGS) * math.pi)) * (1 + vel * 0.5) * SETTINGS.DimTempestadeForca * some * perto
                    if len > 0.05 then
                        p.Size = Vector3.new(w, w, len + w * 0.3)
                        p.CFrame = CFrame.lookAt((ant + atual) / 2, atual)
                        p.Transparency = 1 - 0.9 * some
                    else
                        p.Transparency = 1
                    end
                    ant = atual
                end
                for j, e in ipairs(b.pontas) do
                    e.p.Position = naTela(ponto(j == 1 and 0 or 1))
                    local chegou = j == 1 or cresce >= 1
                    e.luz.Brightness = chegou and 6 * some or 0
                    if chegou and not e.emitiu then
                        e.emitiu = true
                        e.fx.Size = NumberSequence.new(8 * perto, 0)
                        e.fx:Emit(20)
                    end
                end
                if k >= 1 then
                    b.vida = 0
                    for _, p in ipairs(b.partes) do p.Transparency = 1 end
                    for _, e in ipairs(b.pontas) do e.luz.Brightness = 0 end
                end
            end
        end
    end

    local corrida = {}
    local partesFantasma = {}

    keep(RunService.Stepped:Connect(function()
        for p in pairs(partesFantasma) do
            if not p:IsDescendantOf(Workspace) then
                partesFantasma[p] = nil
            elseif p.CanCollide then
                p.CanCollide = false
            end
        end
    end))

    local function destruirFantasma(f)
        if not f then return end
        for _, p in ipairs(f.partes) do partesFantasma[p] = nil end
        Raios.destruirContexto(f.raios)
        f.modelo:Destroy()
    end

    local function criarFantasma(char)
        local antes = char.Archivable
        char.Archivable = true
        local ok, modelo = pcall(function() return char:Clone() end)
        char.Archivable = antes
        if not ok or not modelo then return nil end
        modelo.Name = "FlashGhostCorrida"
        modelo:SetAttribute("FlashGhost", true)
        for _, o in ipairs(modelo:GetDescendants()) do
            if o:IsA("LuaSourceContainer") or o:IsA("Tool") or o:IsA("Sound") or o:IsA("BillboardGui")
                or o:IsA("ParticleEmitter") or o:IsA("Beam") or o:IsA("Highlight")
                or o:IsA("ForceField") or o:IsA("Light") or o:IsA("Decal") or o:IsA("Clothing")
                or o:IsA("ShirtGraphic") then
                o:Destroy()
            end
        end
        local hum = modelo:FindFirstChildOfClass("Humanoid")
        if not hum then modelo:Destroy() return nil end
        hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
        hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
        hum.BreakJointsOnDeath = false
        hum.RequiresNeck = false
        hum.AutoRotate = false
        hum.PlatformStand = true
        local animator = hum:FindFirstChildOfClass("Animator")
        if not animator then animator = Instance.new("Animator") animator.Parent = hum end

        local partes, membros, trilhas = {}, {}, {}
        for _, o in ipairs(modelo:GetDescendants()) do
            if o:IsA("BasePart") then
                o.Anchored = (o.Name == "HumanoidRootPart")
                o.CanCollide, o.CanTouch, o.CanQuery, o.CastShadow = false, false, false, false
                o.Massless = true
                o.Color = ESP.ciano
                o.Material = Enum.Material.Neon
                if o.Transparency < 1 then o.Transparency = 0.5 end
                if o:IsA("MeshPart") then o.TextureID = "" end
                if o.Transparency < 1 then partes[#partes + 1] = o end
                partesFantasma[o] = true
                local n = o.Name
                if n:match("Arm") or n:match("Leg") or n:match("Hand") or n:match("Foot") or n:match("Torso") then
                    membros[#membros + 1] = o
                end
            elseif o:IsA("SpecialMesh") then
                o.TextureId = ""
            elseif o:IsA("Trail") then
                o.Transparency = NumberSequence.new(1)
                o.Color = ColorSequence.new(ESP.azul)
                trilhas[#trilhas + 1] = o
            end
        end

        local raiz = modelo:FindFirstChild("HumanoidRootPart")
        if not raiz then modelo:Destroy() return nil end
        local corR, nucR
        if SETTINGS.DimCorridaRaiosAzuis then corR, nucR = ESP.azul, ESP.ciano end
        local raios = Raios.novoContexto(12, corR, nucR)

        modelo.Parent = Workspace.CurrentCamera or Workspace
        return {
            modelo = modelo, partes = partes, membros = membros, trilhas = trilhas, raios = raios,
            animator = animator, tracks = {}, anims = {}, ta = -1, prox = 0,
        }
    end

    local function tocarAnimacoes(f, lista, ritmo)
        local vistos = {}
        for _, e in ipairs(lista) do
            local id = e[1]
            vistos[id] = true
            local tr = f.tracks[id]
            if not tr then
                local anim = f.anims[id]
                if not anim then
                    anim = Instance.new("Animation")
                    anim.AnimationId = id
                    f.anims[id] = anim
                end
                local ok, novo = pcall(function() return f.animator:LoadAnimation(anim) end)
                if ok and novo then
                    tr = novo
                    tr.Looped, tr.Priority = true, e[4]
                    tr:Play(0.15, e[3], e[2] * ritmo)
                    f.tracks[id] = tr
                end
            end
            if tr then tr:AdjustSpeed(e[2] * ritmo) end
        end
        for id, tr in pairs(f.tracks) do
            if not vistos[id] then
                tr:Stop(0.15)
                f.tracks[id] = nil
            end
        end
    end

    local function vfxFantasma(f, q, dt)
        if q.ta ~= f.ta then
            f.ta = q.ta
            local seq = NumberSequence.new(1 - q.ta, 1)
            for _, tr in ipairs(f.trilhas) do tr.Transparency = seq end
        end
        Raios.passoExterno(f.raios, f.modelo, dt, { vel = q.v, frente = q.v, ta = q.ta })
    end

    local function limparCorrida()
        destruirFantasma(corrida.fantasma)
        corrida = {}
    end

    local function lerAnimacoes()
        local lista = {}
        local an = Humanoid and Humanoid:FindFirstChildOfClass("Animator")
        if not an then return lista end
        for _, rt in ipairs(an:GetPlayingAnimationTracks()) do
            local anim = rt.Animation
            if anim and anim.AnimationId ~= "" and rt.WeightCurrent > 0.1 then
                lista[#lista + 1] = { anim.AnimationId, rt.Speed, rt.WeightCurrent, rt.Priority }
            end
        end
        return lista
    end

    local HUMORES = {
        lado = { 3, 6 }, dispara = { 1.5, 3 }, zigzag = { 2.5, 4.5 }, atras = { 1.5, 3 },
        ronda = { 3, 6 }, encara = { 1.5, 3.5 },
    }

    local function novoHumor(c, parado)
        local lista = parado and { "ronda", "encara", "ronda" } or { "lado", "lado", "dispara", "zigzag", "atras" }
        local nome = lista[rng:NextInteger(1, #lista)]
        c.humor, c.paradoAntes = nome, parado
        c.ate = relogio + rng:NextNumber(HUMORES[nome][1], HUMORES[nome][2])
        c.lado = rng:NextNumber() < 0.5 and -1 or 1
    end

    local function saltar(c, pos)
        c.pos, c.vel, c.surgiu = pos, Vector3.zero, relogio
    end

    local function atualizarCorrida(dt, root)
        if not SETTINGS.DimCorrida then
            if corrida.fantasma then limparCorrida() end
            return
        end
        if fase == "transicao" or not Character or dt <= 0 then return end

        local c = corrida
        local v = root.AssemblyLinearVelocity
        local minhaVel = Vector3.new(v.X, 0, v.Z)
        local rapidez = minhaVel.Magnitude
        local olhar = root.CFrame.LookVector * Vector3.new(1, 0, 1)
        local frente = rapidez > 5 and minhaVel.Unit or (olhar.Magnitude > 0.01 and olhar.Unit or Vector3.zAxis)
        local lado = frente:Cross(Vector3.yAxis)

        if rapidez >= SETTINGS.DimCorridaVel then
            c.animCorre, c.refVel = lerAnimacoes(), rapidez
        elseif rapidez < 2 then
            c.animParado = lerAnimacoes()
        end

        local alta = shownSpeed >= SETTINGS.DimFantasmaVel
        if not c.fantasma then
            if relogio < (c.livreEm or 0) then return end
            if not alta then c.acumulado = 0 return end
            c.acumulado = (c.acumulado or 0) + dt
            if c.acumulado < SETTINGS.DimFantasmaSorteio then return end
            c.acumulado = 0
            if rng:NextNumber() > SETTINGS.DimFantasmaChance then return end
            c.fantasma = criarFantasma(Character)
            if not c.fantasma then return end
            saltar(c, root.Position + frente * 30 + lado * 14)
            c.dir, c.sumindo = -frente, nil
            novoHumor(c, false)
        end

        if not c.sumindo and not alta then c.sumindo = relogio end
        if c.sumindo and relogio - c.sumindo >= SETTINGS.DimFantasmaSumir then
            destruirFantasma(c.fantasma)
            c.fantasma, c.sumindo, c.acumulado = nil, nil, 0
            c.livreEm = relogio + SETTINGS.DimFantasmaDescanso
            return
        end

        local parado = rapidez < SETTINGS.DimCorridaVel * 0.5
        if relogio >= c.ate or parado ~= c.paradoAntes then novoHumor(c, parado) end

        local t, alvo = relogio, root.Position
        if c.humor == "lado" then
            alvo = alvo + lado * (c.lado * (9 + 3 * math.sin(t * 1.7))) + frente * (5 * math.sin(t * 0.9))
        elseif c.humor == "dispara" then
            alvo = alvo + frente * 70 + lado * (c.lado * 8)
        elseif c.humor == "zigzag" then
            alvo = alvo + frente * 24 + lado * (22 * math.sin(t * 2.8))
        elseif c.humor == "atras" then
            alvo = alvo - frente * 28 + lado * (c.lado * 6)
        elseif c.humor == "ronda" then
            local a = t * 1.3 * c.lado
            alvo = alvo + Vector3.new(math.cos(a), 0, math.sin(a)) * 22
        else
            alvo = alvo + frente * 16 + lado * (c.lado * 3)
        end
        alvo = Vector3.new(alvo.X, root.Position.Y, alvo.Z)

        if (c.pos - root.Position).Magnitude > 220 then
            saltar(c, alvo - frente * 20)
        end

        local passo = math.min(dt, 1 / 30)
        local falta = alvo - c.pos
        local quer = minhaVel + falta * 3
        local maxima = math.max(rapidez * 1.6, 90)
        if quer.Magnitude > maxima then quer = quer.Unit * maxima end
        local antes = c.vel
        c.vel = c.vel:Lerp(quer, 1 - math.exp(-passo * 5))
        c.pos = c.pos + c.vel * passo

        local plana = Vector3.new(c.vel.X, 0, c.vel.Z)
        local veloz = plana.Magnitude
        local paraMim = (root.Position - c.pos) * Vector3.new(1, 0, 1)
        local rumo = veloz > 14 and plana.Unit or (paraMim.Magnitude > 0.1 and paraMim.Unit or frente)
        local mistura = c.dir:Lerp(rumo, 1 - math.exp(-passo * 9))
        c.dir = mistura.Magnitude > 0.05 and mistura.Unit or rumo

        local puxao = (c.vel - antes):Dot(c.dir:Cross(Vector3.yAxis)) / math.max(passo, 0.001)
        c.rolar = (c.rolar or 0) + (math.clamp(-puxao * 0.0025, -0.35, 0.35) - (c.rolar or 0)) * math.min(passo * 6, 1)

        local f = c.fantasma
        local y = veloz < 8 and math.sin(t * 3) * 0.15 or 0
        local base = c.pos + Vector3.new(0, y, 0)
        f.modelo:PivotTo(CFrame.lookAt(base, base + c.dir) * CFrame.Angles(0, 0, c.rolar))

        local surgindo = math.clamp((t - c.surgiu) / 0.35, 0, 1)
        local alfa = 0.5 + 0.12 * math.sin(t * 7)
        if surgindo < 1 then alfa = (math.floor(t * 30) % 2 == 0) and 0.2 or 0.95 end
        local some = c.sumindo and math.clamp((t - c.sumindo) / SETTINGS.DimFantasmaSumir, 0, 1) or 0
        alfa = alfa + (1 - alfa) * some
        for _, p in ipairs(f.partes) do
            if p.Name ~= "HumanoidRootPart" then p.LocalTransparencyModifier = 0 p.Transparency = alfa end
        end

        local correndo = veloz > 14
        local lista = correndo and c.animCorre or c.animParado
        if correndo and not lista then
            local an = Character:FindFirstChild("Animate")
            local run = an and an:FindFirstChild("run")
            local anim = run and run:FindFirstChildOfClass("Animation")
            if anim then lista = { { anim.AnimationId, 1, 1, Enum.AnimationPriority.Movement } } end
        end
        if lista then
            tocarAnimacoes(f, lista, correndo and math.clamp(veloz / (c.refVel or veloz), 0.6, 1.4) or 1)
        end
        vfxFantasma(f, { v = veloz, ta = math.clamp((veloz - 14) / 100, 0, 1) * (1 - some) }, dt)
    end

    local function desligarCeu()
        pcall(function() RunService:UnbindFromRenderStep("FlashDimCeu") end)
    end

    local function destruirMundo()
        limparCorrida()
        desligarCeu()
        destruirPrevia()
        if mundo then
            if mundo.pasta then mundo.pasta:Destroy() end
            if mundo.brasas then mundo.brasas:Destroy() end
            mundo = nil
        end
    end

    local function corStreak()
        local r = rng:NextNumber()
        if r < 0.45 then return C3(170, 175, 195) elseif r < 0.8 then return ESP.azul elseif r < 0.9 then return C3(220, 110, 80) end
        return ESP.branco
    end

    local function novoStreak(m, px, pz)
        local R = SETTINGS.DimRaio
        local lado = eixo:Cross(Vector3.yAxis)
        local s = { semente = rng:NextNumber(1, 100), len = rng:NextNumber(40, 220), t0 = rng:NextNumber(0.45, 0.75) }
        s.w = rng:NextNumber(0.08, 0.25)
        s.p = peca("FlashDimStreak", Vector3.new(s.w, s.w, s.len), { Color = corStreak() }, m.pasta)
        s.pos = Vector3.new(px, SETTINGS.DimAltura + rng:NextNumber(-220, 280), pz)
            + eixo * rng:NextNumber(-R, R) + lado * rng:NextNumber(-R, R)
        s.p.CFrame = CFrame.lookAt(s.pos, s.pos + eixo)
        return s
    end

    local TEX_NUVEM = "rbxasset://textures/particles/smoke_main.dds"
    local RAIO_CEU = 900

    local function nuvem(m, dir, dist, tam, c, transp, giro)
        local p = peca("FlashDimNebula", Vector3.new(1, 1, 1), { Transparency = 1 }, m.pasta)
        local bb = make("BillboardGui", {
            Adornee = p, Size = UDim2.fromScale(tam, tam), LightInfluence = 0,
            MaxDistance = math.huge, AlwaysOnTop = false,
        }, p)
        local img = make("ImageLabel", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = TEX_NUVEM,
            ImageColor3 = c, ImageTransparency = transp, Rotation = rng:NextNumber(0, 360),
        }, bb)
        m.ceu[#m.ceu + 1] = {
            p = p, off = dir * dist, img = img, giro = giro,
            transp = transp, fase = rng:NextNumber(0, 6.28),
        }
    end

    local function criarNebulosas(m)
        local alvo = (eixo + Vector3.new(0, 0.12, 0)).Unit
        for _, c in ipairs(ESP.listaCeu()) do
            nuvem(m, c.nucleo and alvo or c.dir, c.dist, c.tam, c.c, c.transp, c.giro)
        end
    end

    local function atualizarCeu()
        local m = mundo
        local cam = Workspace.CurrentCamera
        if not m or not cam then return end
        local cp = cam.CFrame.Position
        local t = os.clock()
        for _, c in ipairs(m.ceu) do
            c.p.CFrame = CFrame.new(cp + c.off)
            c.img.Rotation = (c.img.Rotation + c.giro * 0.016) % 360
            c.img.ImageTransparency = math.clamp(c.transp + 0.07 * math.sin(t * 0.7 + c.fase), 0, 1)
        end
    end

    local function construirMundo(px, pz)
        local pm = Instance.new("Folder")
        pm.Name = "FlashDimMundo"
        pm.Parent = obterPasta()
        local m = {
            pasta = pm, streaks = {}, 
            ceu = {}, cc = 0, k = 1,
        }
        m.piso = peca("FlashDimPiso", Vector3.new(2048, 6, 2048), {
            Material = Enum.Material.SmoothPlastic, Color = ESP.marinho, Transparency = 1, CanCollide = true,
            CFrame = CFrame.new(px, SETTINGS.DimAltura - 3, pz),
        }, pm)
        m.ancora = peca("FlashDimAnchor", Vector3.new(1, 1, 1), { Transparency = 1 }, pm)

        criarNebulosas(m)
        criarTempestade(m)
        for i = 1, SETTINGS.DimStreaks do m.streaks[i] = novoStreak(m, px, pz) end
        
        m.luz = peca("FlashDimLuz", Vector3.new(1, 1, 1), { Transparency = 1 }, pm)
        make("PointLight", { Color = ESP.azul, Range = 45, Brightness = 2.2, Shadows = false }, m.luz)

        local cam = Workspace.CurrentCamera
        m.brasas = peca("FlashDimEmber", Vector3.new(180, 100, 1), { Transparency = 1 }, cam)
        make("ParticleEmitter", {
            Texture = TEX_FAISCA, Color = ColorSequence.new(ESP.branco, ESP.ciano), LightEmission = 1, Rate = 45,
            Lifetime = NumberRange.new(0.3, 0.7), Speed = NumberRange.new(150, 320),
            EmissionDirection = Enum.NormalId.Back, LockedToPart = true,
            Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0.03) }),
            Transparency = NumberSequence.new(0.2, 1),
        }, m.brasas)

        RunService:BindToRenderStep("FlashDimCeu", Enum.RenderPriority.Camera.Value + 2, atualizarCeu)
        return m
    end

    local function atualizarMundo(dt, root)
        local m = mundo
        if not m or not root then return end
        local pp = root.Position
        local R = SETTINGS.DimRaio
        local lado = eixo:Cross(Vector3.yAxis)
        local Y0 = SETTINGS.DimAltura

        if math.abs(pp.X) > SETTINGS.DimRecentrar or math.abs(pp.Z) > SETTINGS.DimRecentrar then
            local off = Vector3.new(pp.X, 0, pp.Z)
            Character:PivotTo(Character:GetPivot() - off)
            for _, s in ipairs(m.streaks) do s.pos = s.pos - off end
            if lock then
                lock.pos = lock.pos - off
                lock.centro = lock.centro - off
                if lock.antW then lock.antW = lock.antW - off end
            end
            pp = pp - off
        end

        m.piso.CFrame = CFrame.new(pp.X, Y0 - 3, pp.Z)
        m.luz.CFrame = CFrame.new(pp.X, Y0 + 5, pp.Z)

        local fluxo = SETTINGS.DimFluxo * dt
        local k = 1 + math.clamp(shownSpeed, 0, 1000) / 500
        local reesc = math.abs(k - m.k) > 0.05
        if reesc then m.k = k end
        for _, s in ipairs(m.streaks) do
            local pos = s.pos - eixo * fluxo
            local rel = pos - pp
            local u, w = rel:Dot(eixo), rel:Dot(lado)
            if u < -R then pos = pos + eixo * (2 * R) elseif u > R then pos = pos - eixo * (2 * R) end
            if w < -R then pos = pos + lado * (2 * R) elseif w > R then pos = pos - lado * (2 * R) end
            s.pos = pos
            s.p.CFrame = CFrame.lookAt(pos, pos + eixo)
            if reesc then s.p.Size = Vector3.new(s.w, s.w, s.len * k) end
            local borda = math.clamp((math.max(math.abs(u), math.abs(w)) / R - 0.7) / 0.3, 0, 1)
            s.p.Transparency = math.max(math.clamp(s.t0 + 0.2 * math.abs(math.noise(relogio * 6, s.semente)), 0, 0.95), borda)
        end

        if guardado and guardado.meus and guardado.meus.cc then
            m.cc = math.max(m.cc - dt * 0.6, 0)
            guardado.meus.cc.Brightness = m.cc
        end

        local cam = Workspace.CurrentCamera
        if cam and m.brasas then
            if m.brasas.Parent ~= cam then m.brasas.Parent = cam end
            m.brasas.CFrame = cam.CFrame * CFrame.new(0, 0, -30)
        end

        atualizarTempestade(dt, root)
        atualizarCorrida(dt, root)
    end

    local function som(root, id, vol)
        if not id or id == "" then return end
        local s = Instance.new("Sound")
        s.SoundId, s.Volume = id, vol
        s.Parent = root
        s:Play()
        Debris:AddItem(s, 6)
    end

    local function quebraVidro()
        if not hud then return end
        local cam = Workspace.CurrentCamera
        if not cam then return end
        local vs = cam.ViewportSize
        local cx, cy = vs.X * 0.5, vs.Y * 0.5
        if lock and lock.centro then
            local v = cam:WorldToViewportPoint(lock.centro)
            if v.Z > 0 then
                cx = math.clamp(v.X, vs.X * 0.25, vs.X * 0.75)
                cy = math.clamp(v.Y, vs.Y * 0.25, vs.Y * 0.75)
            end
        end
        local alvo = UDim2.fromOffset(cx, cy)
        local cont = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 60, Active = false }, hud.gui)
        Debris:AddItem(cont, 1.6)
        local azul, branco = C3(35, 100, 255), C3(235, 245, 255)
        local NR = 16
        for i = 1, NR do
            local ang = (i / NR) * 360 + rng:NextNumber(-9, 9)
            local comp = vs.Magnitude * rng:NextNumber(0.2, 0.55)
            local esp = rng:NextNumber(1.5, 3.5)
            local l = make("Frame", {
                AnchorPoint = Vector2.new(0, 0.5), Position = alvo, Size = UDim2.fromOffset(0, esp), Rotation = ang,
                BackgroundColor3 = branco, BorderSizePixel = 0, ZIndex = 62,
            }, cont)
            local st = make("UIStroke", { Color = azul, Thickness = 1.5 }, l)
            TweenService:Create(l, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(comp, esp) }):Play()
            task.delay(0.2, function()
                if not l.Parent then return end
                local ti = TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
                TweenService:Create(l, ti, { BackgroundTransparency = 1 }):Play()
                TweenService:Create(st, ti, { Transparency = 1 }):Play()
            end)
        end
        for _ = 1, 22 do
            local ang = rng:NextNumber(0, math.pi * 2)
            local r = rng:NextNumber(20, math.min(vs.X, vs.Y) * 0.5)
            local sh = make("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(cx + math.cos(ang) * r, cy + math.sin(ang) * r),
                Size = UDim2.fromOffset(rng:NextNumber(30, 110), rng:NextNumber(24, 90)), Rotation = rng:NextNumber(0, 360),
                BackgroundColor3 = azul:Lerp(branco, rng:NextNumber(0, 0.6)), BackgroundTransparency = 0.45,
                BorderSizePixel = 0, ZIndex = 61,
            }, cont)
            local st = make("UIStroke", { Color = branco, Thickness = 1.5 }, sh)
            local dur = rng:NextNumber(0.4, 0.6)
            task.delay(0.1 + rng:NextNumber(0, 0.08), function()
                if not sh.Parent then return end
                local ti = TweenInfo.new(dur, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
                TweenService:Create(sh, ti, {
                    Position = alvo, Size = UDim2.fromOffset(0, 0), Rotation = sh.Rotation + rng:NextNumber(-200, 200), BackgroundTransparency = 1,
                }):Play()
                TweenService:Create(st, ti, { Transparency = 1 }):Play()
            end)
        end
    end

    local destinoAlt
    local previaOrig
    local proxFenda = 0
    local pecasMapa

    local function agendarFenda(primeira)
        local iv = SETTINGS.DimFendasIntervalo
        local espera = primeira and SETTINGS.DimFendasPrimeira or rng:NextNumber(iv[1], iv[2])
        proxFenda = os.clock() + espera
    end

    local function coletarPecas()
        local lista = {}
        pecasMapa = lista
        task.spawn(function()
            local n = 0
            for _, d in ipairs(Workspace:GetDescendants()) do
                n = n + 1
                if n % 1500 == 0 then task.wait() end
                if d:IsA("BasePart") and not d:IsA("Terrain") and d.Anchored and d.CanCollide and d.Transparency < 0.9
                    and d.Position.Y < SETTINGS.DimAltura - 800
                    and d.Size.X * d.Size.Z >= SETTINGS.DimFendasAreaMin then
                    local m = d:FindFirstAncestorOfClass("Model")
                    if not (m and m:FindFirstChildOfClass("Humanoid")) then
                        lista[#lista + 1] = d
                    end
                end
            end
        end)
    end

    local function raioFiltro()
        local ign = {}
        for _, pl in ipairs(Players:GetPlayers()) do
            if pl.Character then ign[#ign + 1] = pl.Character end
        end
        local rp = RaycastParams.new()
        rp.FilterType = Enum.RaycastFilterType.Exclude
        rp.FilterDescendantsInstances = ign
        return rp
    end

    local function chaoEm(x, z, yTopo, rp)
        local r = Workspace:Raycast(Vector3.new(x, yTopo, z), Vector3.new(0, -(yTopo + 400), 0), rp)
        if r and r.Material ~= Enum.Material.Water and r.Normal.Y > 0.6 and r.Instance.CanCollide
            and r.Position.Y < SETTINGS.DimAltura - 800 then
            return r.Position
        end
    end

    local function sortearDestino()
        local rp = raioFiltro()
        local topo = SETTINGS.DimFendasTopo
        local tipos = {}
        for _, t in ipairs(SETTINGS.DimFendasDestinos) do tipos[#tipos + 1] = t end
        for i = #tipos, 2, -1 do
            local j = rng:NextInteger(1, i)
            tipos[i], tipos[j] = tipos[j], tipos[i]
        end
        local centro = retorno and retorno.cf.Position or Vector3.zero

        for _, tipo in ipairs(tipos) do
            local pos, dir, nome
            if tipo == "jogador" then
                local alvos = {}
                for _, pl in ipairs(Players:GetPlayers()) do
                    local ch = pl ~= Players.LocalPlayer and pl.Character
                    local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
                    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
                    if hrp and hum and hum.Health > 0 and hrp.Position.Y < SETTINGS.DimAltura - 800 then
                        alvos[#alvos + 1] = { pl = pl, hrp = hrp }
                    end
                end
                if #alvos > 0 then
                    local a = alvos[rng:NextInteger(1, #alvos)]
                    local lv = a.hrp.CFrame.LookVector
                    local frente = Vector3.new(lv.X, 0, lv.Z)
                    frente = frente.Magnitude > 0.01 and frente.Unit or Vector3.new(0, 0, -1)
                    local ponto = a.hrp.Position + frente * 9
                    local g = chaoEm(ponto.X, ponto.Z, a.hrp.Position.Y + 40, rp)
                    if g then
                        pos = g + Vector3.new(0, 3, 0)
                        dir = Vector3.new(a.hrp.Position.X - pos.X, 0, a.hrp.Position.Z - pos.Z)
                        nome = "Jogador: " .. a.pl.DisplayName
                    end
                end
            elseif tipo == "lugar" then
                if pecasMapa and #pecasMapa > 0 then
                    for _ = 1, 12 do
                        local pc = pecasMapa[rng:NextInteger(1, #pecasMapa)]
                        if pc.Parent then
                            local sz = pc.Size
                            local pt = pc.CFrame:PointToWorldSpace(Vector3.new(rng:NextNumber(-0.4, 0.4) * sz.X, 0, rng:NextNumber(-0.4, 0.4) * sz.Z))
                            local g = chaoEm(pt.X, pt.Z, pc.Position.Y + math.max(sz.X, sz.Y, sz.Z) * 0.5 + 40, rp)
                            if g then
                                pos = g + Vector3.new(0, 3, 0)
                                nome = "Ilha / estrutura do mapa"
                                break
                            end
                        end
                    end
                end
            else
                for i = 1, 40 do
                    local ang = rng:NextNumber(0, math.pi * 2)
                    local rad = math.sqrt(rng:NextNumber()) * SETTINGS.DimFendasRaio * (i / 40)
                    local g = chaoEm(centro.X + math.cos(ang) * rad, centro.Z + math.sin(ang) * rad, topo, rp)
                    if g then
                        pos = g + Vector3.new(0, 3, 0)
                        nome = "Ponto aleatório do mapa"
                        break
                    end
                end
            end

            if pos then
                if not dir or dir.Magnitude < 0.01 then
                    local a2 = rng:NextNumber(0, math.pi * 2)
                    dir = Vector3.new(math.cos(a2), 0, math.sin(a2))
                end
                dir = dir.Unit
                return { cf = CFrame.lookAt(pos, pos + dir), nome = nome }
            end
        end
        if retorno then
            return { cf = retorno.cf, nome = "Ponto onde você entrou" }
        end
        return nil
    end

    local function restaurarSaida()
        destinoAlt = nil
        if SETTINGS.DimPrevia and previaOrig and dentro then
            criarPrevia(previaOrig.origem, previaOrig.dir, previaOrig.hora)
        end
        agendarFenda(false)
    end

    local function transitar(entrando)
        if fase == "transicao" then return end
        fase = "transicao"
        token = token + 1
        local meu = token
        criarHud()
        local root = Character and Character:FindFirstChild("HumanoidRootPart")
        if not root then fase = "livre" return end
        if SETTINGS.DimVidro then pcall(quebraVidro) end
        if SpeedForce then SpeedForce.forcar() end
        som(root, SETTINGS.ShockSoundId, 3)
        som(root, SETTINGS.DashSoundId, 2)
        fovPunch = 55
        shakeDim = 1.6
        botaoForcarOculto()
        if twFlash then twFlash:Cancel() end
        twFlash = TweenService:Create(hud.flash, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { BackgroundTransparency = 0 })
        twFlash:Play()

        task.spawn(function()
            task.wait(0.22)
            if meu ~= token or not alive then return end
            root = Character and Character:FindFirstChild("HumanoidRootPart")
            if not root then fase = "livre" return end
            local dir = lock and lock.dir or dirV
            if entrando then
                retorno = { cf = root.CFrame, dir = dir }
                eixo = Vector3.new(dir.X, 0, dir.Z).Unit
                entrarLuz()
                if SETTINGS.DimPrevia then
                    local dirSaida = Vector3.new(dir.X, 0, dir.Z)
                    dirSaida = dirSaida.Magnitude > 0.01 and dirSaida.Unit or Vector3.new(0, 0, -1)
                    local horaPrevia = guardado and guardado.props.ClockTime or 14
                    criarPrevia(root.Position, dirSaida, horaPrevia)
                    previaOrig = { origem = root.Position, dir = dirSaida, hora = horaPrevia }
                end
                destinoAlt = nil
                coletarPecas()
                agendarFenda(true)
                local px, pz = 0, 0
                mundo = construirMundo(px, pz)
                local spawn = Vector3.new(px, SETTINGS.DimAltura + 5, pz)
                Character:PivotTo(CFrame.lookAt(spawn, spawn + dir))
                dentro = true
            else
                local alvo = destinoAlt and destinoAlt.cf or (retorno and retorno.cf or root.CFrame)
                local nomeDest = destinoAlt and destinoAlt.nome
                destinoAlt, previaOrig, pecasMapa = nil, nil, nil
                destruirMundo()
                sairLuz()
                Character:PivotTo(alvo * CFrame.new(0, 1.5, 0))
                dentro = false
            end
            root.AssemblyAngularVelocity = Vector3.zero
            root.AssemblyLinearVelocity = Vector3.zero
            dirV = dir
            destruirFenda()
            lock, riftP, botaoAte, variante = nil, 0, 0, nil
            abafar(entrando)
            if entrando then tituloMostrar() end
            task.wait(0.35)
            if meu ~= token or not alive then return end
            twFlash = TweenService:Create(hud.flash, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 })
            twFlash:Play()
            fase = "livre"
        end)
    end

    local function travar(root, op)
        if fase ~= "livre" or not root then return end
        fase = "travada"
        local dir = op and op.dir or dirV
        variante = variante or sortearVariante()
        local vd = VARIANTES[variante] or VARIANTES.de_pe
        local v = root.AssemblyLinearVelocity
        local vel = Vector3.new(v.X, 0, v.Z).Magnitude
        local dist = op and op.dist or math.clamp(vel * 0.5, 28, SETTINGS.DimDistLock)
        local kF = SETTINGS.DimFendaTam * vd.tam * ((op and op.tamMult) or 1)
        local pos = root.Position + dir * dist
        local yBase = (op and op.y0) or root.Position.Y
        lock = {
            pos = pos, dir = dir, t0 = os.clock(), vd = vd, dist = dist, kF = kF, y0 = yBase,
            rad = math.rad(vd.roll), tout = op and op.tout, aleat = op and op.aleat,
            sc = 0.45, scv = 10,
            ang = 0, angv = (rng:NextInteger(0, 1) * 2 - 1) * 1.8,
            centro = Vector3.new(pos.X, centroY(yBase, 80 * kF, vd), pos.Z),
        }
        riftP = 1
        bangFlash = 1
        fovPunch = 28
        zoomV = zoomV + 190
        shakeDim = 1.2
        som(root, SETTINGS.DimSomAbrir, 2.5)
    end

    local function molas(l, dt)
        local sd = math.min(dt, 1 / 30)
        l.scv = l.scv + (-420 * (l.sc - 1) - 17 * l.scv) * sd
        l.sc = math.clamp(l.sc + l.scv * sd, 0.2, 1.6)
        l.angv = l.angv + (-90 * l.ang - 5 * l.angv) * sd
        l.ang = l.ang + l.angv * sd
    end

    local function abrirAleatoria(root)
        if fase ~= "livre" or not dentro then return end
        local ok, d = pcall(sortearDestino)
        if not ok or not d then
            if SETTINGS.DimFendasDebug then
                warn("[FLASH] fenda aleatória: sem destino -> " .. tostring(d))
            end
            agendarFenda(true)
            return
        end
        destinoAlt = d
        if SETTINGS.DimPrevia and previaOrig then
            criarPrevia(d.cf.Position, d.cf.LookVector, previaOrig.hora)
        end
        local ang = rng:NextNumber(0, math.pi * 2)
        local dir = Vector3.new(math.cos(ang), 0, math.sin(ang))
        local dMin = math.max(SETTINGS.DimFendasDistMin, 40)
        local dist = rng:NextNumber(dMin, math.max(SETTINGS.DimFendasDistMax, dMin + 1))
        if SETTINGS.DimFendasDebug then print("[FLASH] fenda aleatória aberta ->", d.nome) end
        travar(root, {
            dir = dir, dist = dist, tout = SETTINGS.DimFendasTempo, aleat = true,
            y0 = SETTINGS.DimAltura + 3.5,
            tamMult = math.clamp(dist / 150, 1, 1.7),
        })
    end

    local function criarSeta()
        if hud.seta then return hud.seta end
        local S = 76
        local raiz = make("Frame", {
            Name = "FlashRiftSeta", Size = UDim2.fromOffset(S, S), AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundTransparency = 1, Visible = false, ZIndex = 45, Active = false,
        }, hud.gui)
        local corpo = make("Frame", {
            Size = UDim2.fromOffset(S, S), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            BackgroundTransparency = 1, ZIndex = 45, Active = false,
        }, raiz)
        local escala = make("UIScale", { Scale = 1 }, corpo)

        local function caixa(z, dy)
            return make("Frame", {
                Size = UDim2.fromOffset(S, S), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, dy or 0),
                BackgroundTransparency = 1, ZIndex = z, Active = false,
            }, corpo)
        end
        local function grad(c1, c2, c3)
            return function(t)
                if t < 0.5 then return c1:Lerp(c2, t * 2) end
                return c2:Lerp(c3, (t - 0.5) * 2)
            end
        end
        local function preencher(pai, A, B, Cc, corDe, z, lista)
            local pts = { A, B, Cc }
            local y0, y1 = math.min(A.Y, B.Y, Cc.Y), math.max(A.Y, B.Y, Cc.Y)
            local n = math.max(math.ceil((y1 - y0) / 1.5), 1)
            local h = (y1 - y0) / n
            for i = 0, n - 1 do
                local y = y0 + (i + 0.5) * h
                local xa, xb = math.huge, -math.huge
                for e = 1, 3 do
                    local P, Q = pts[e], pts[e % 3 + 1]
                    if (P.Y <= y and Q.Y > y) or (Q.Y <= y and P.Y > y) then
                        local x = P.X + (Q.X - P.X) * (y - P.Y) / (Q.Y - P.Y)
                        xa, xb = math.min(xa, x), math.max(xb, x)
                    end
                end
                if xb > xa then
                    local cor = corDe((y - y0) / (y1 - y0))
                    local f = make("Frame", {
                        Size = UDim2.fromOffset(xb - xa + 0.8, h + 1), Position = UDim2.fromOffset((xa + xb) / 2, y),
                        AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = cor, BorderSizePixel = 0, ZIndex = z, Active = false,
                    }, pai)
                    if lista then lista[#lista + 1] = { f = f, c = cor } end
                end
            end
        end
        local function linha(pai, a, b2, esp, cor, z, transp)
            local dx, dy = b2.X - a.X, b2.Y - a.Y
            local f = make("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset((a.X + b2.X) / 2, (a.Y + b2.Y) / 2),
                Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy) + esp * 0.6, esp), Rotation = math.deg(math.atan2(dy, dx)),
                BackgroundColor3 = cor, BackgroundTransparency = transp or 0, BorderSizePixel = 0, ZIndex = z, Active = false,
            }, pai)
            make("UICorner", { CornerRadius = UDim.new(1, 0) }, f)
            return f
        end

        local function imagemLisa(pai, pts, corXY, z)
            local ok, rotulo = pcall(function()
                local RES = 2
                local W = S * RES
                local img = game:GetService("AssetService"):CreateEditableImage({ Size = Vector2.new(W, W) })
                local buf = buffer.create(W * W * 4)
                for py = 0, W - 1 do
                    for px = 0, W - 1 do
                        local x, y = (px + 0.5) / RES, (py + 0.5) / RES
                        local menor, dentro = math.huge, false
                        for i = 1, #pts do
                            local P, Q = pts[i], pts[i % #pts + 1]
                            local ex, ey = Q.X - P.X, Q.Y - P.Y
                            local t = math.clamp(((x - P.X) * ex + (y - P.Y) * ey) / (ex * ex + ey * ey), 0, 1)
                            local dx, dy = x - P.X - ex * t, y - P.Y - ey * t
                            menor = math.min(menor, dx * dx + dy * dy)
                            if (P.Y > y) ~= (Q.Y > y) and x < P.X + ex * (y - P.Y) / ey then dentro = not dentro end
                        end
                        local d = math.sqrt(menor) * (dentro and 1 or -1)
                        local cor = corXY(x, y)
                        local o = (py * W + px) * 4
                        buffer.writeu8(buf, o, math.floor(cor.R * 255 + 0.5))
                        buffer.writeu8(buf, o + 1, math.floor(cor.G * 255 + 0.5))
                        buffer.writeu8(buf, o + 2, math.floor(cor.B * 255 + 0.5))
                        buffer.writeu8(buf, o + 3, math.floor(math.clamp(0.5 + d * RES * 0.75, 0, 1) * 255 + 0.5))
                    end
                end
                img:WritePixelsBuffer(Vector2.zero, Vector2.new(W, W), buf)
                local lab = make("ImageLabel", {
                    Size = UDim2.fromOffset(S, S), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = z, Active = false,
                }, pai)
                lab.ImageContent = Content.fromObject(img)
                return lab
            end)
            return ok and rotulo or nil
        end
        local function forma(pai, pT, pL, pN, pR, esq, dir, z, lista)
            local y0, y1 = pT.Y, math.max(pL.Y, pR.Y)
            local function corXY(x, y)
                return (x < pT.X and esq or dir)(math.clamp((y - y0) / (y1 - y0), 0, 1))
            end
            local lab = imagemLisa(pai, { pT, pR, pN, pL }, corXY, z)
            if lab then return lab end
            preencher(pai, pT, pL, pN, esq, z, lista)
            preencher(pai, pT, pN, pR, dir, z, lista)
            for _, a in ipairs({ { pT, pR }, { pR, pN }, { pN, pL }, { pL, pT } }) do
                for i = 0, 7 do
                    local P, Q = a[1]:Lerp(a[2], i / 8), a[1]:Lerp(a[2], (i + 1) / 8)
                    local M = (P + Q) / 2
                    local cor = corXY(M.X, M.Y)
                    local f = linha(pai, P, Q, 2.2, cor, z)
                    if lista then lista[#lista + 1] = { f = f, c = cor } end
                end
            end
        end

        local T, R, N, L = Vector2.new(38, 6), Vector2.new(66, 64), Vector2.new(38, 50), Vector2.new(10, 64)
        local CEN = Vector2.new(38, 40)
        local function ampliar(P, k) return CEN + (P - CEN) * k end

        local brilho = make("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(S + 10, S + 10),
            BackgroundColor3 = C3(40, 90, 255), BackgroundTransparency = 0.82, BorderSizePixel = 0, ZIndex = 44, Active = false,
        }, corpo)
        make("UICorner", { CornerRadius = UDim.new(1, 0) }, brilho)
        local anelF = make("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(S + 2, S + 2),
            BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 44, Active = false,
        }, corpo)
        make("UICorner", { CornerRadius = UDim.new(1, 0) }, anelF)
        local anelSt = make("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2.5 }, anelF)
        local corAnel = ColorSequence.new({
            ColorSequenceKeypoint.new(0, C3(220, 245, 255)), ColorSequenceKeypoint.new(0.35, C3(70, 200, 255)),
            ColorSequenceKeypoint.new(0.7, C3(150, 95, 255)), ColorSequenceKeypoint.new(1, C3(220, 245, 255)),
        })
        local anelG = make("UIGradient", { Color = corAnel }, anelSt)

        local sombra2, sombra1 = caixa(45, 8), caixa(46, 4)
        local gSomb2 = grad(C3(4, 8, 30), C3(8, 14, 52), C3(10, 8, 44))
        local gSomb1 = grad(C3(25, 50, 160), C3(20, 40, 140), C3(30, 25, 120))
        local eT, eL, eN, eR = ampliar(T, 1.14), ampliar(L, 1.14), ampliar(N, 1.14), ampliar(R, 1.14)
        forma(sombra2, eT, eL, eN, eR, gSomb2, gSomb2, 45)
        forma(sombra1, eT, eL, eN, eR, gSomb1, gSomb1, 46)

        local tri = caixa(47, 0)
        local rim = {}
        local gRim = grad(C3(255, 255, 255), C3(185, 238, 255), C3(95, 175, 255))
        local flashImg
        if forma(tri, eT, eL, eN, eR, gRim, gRim, 47, rim) then
            local function branco() return Color3.new(1, 1, 1) end
            flashImg = imagemLisa(tri, { eT, eR, eN, eL }, branco, 47)
            if flashImg then flashImg.Visible = false end
        end
        forma(tri, T, L, N, R, grad(C3(255, 255, 255), C3(150, 230, 255), C3(45, 100, 255)),
            grad(C3(140, 215, 255), C3(45, 110, 255), C3(45, 25, 130)), 48)
        linha(tri, T, N, 1.8, C3(255, 255, 255), 49, 0.15)
        linha(tri, T + Vector2.new(-1, 3), L + Vector2.new(3, -3), 1.6, C3(255, 255, 255), 49, 0.35)
        linha(tri, N + Vector2.new(-6, 0), N + Vector2.new(6, 0), 1.4, C3(150, 95, 255), 49, 0.2)
        local riscos = {}
        for _, r in ipairs({ { 38, 64, 90, 2.6 }, { 25, 62, 82, 1.8 }, { 51, 62, 82, 1.8 } }) do
            local f = make("Frame", {
                AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(r[1], r[2]), Size = UDim2.fromOffset(r[4], r[3] - r[2] + 6),
                BackgroundColor3 = C3(150, 230, 255), BorderSizePixel = 0, ZIndex = 47, Active = false,
            }, tri)
            make("UICorner", { CornerRadius = UDim.new(1, 0) }, f)
            make("UIGradient", {
                Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) }),
            }, f)
            riscos[#riscos + 1] = f
        end

        local dist = make("TextLabel", {
            Size = UDim2.fromOffset(90, 24), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            BackgroundTransparency = 1, Text = "", TextSize = 17, Font = Enum.Font.Michroma, TextColor3 = C3(255, 255, 255), ZIndex = 50,
        }, raiz)
        fonte(dist, Enum.FontWeight.Bold, Enum.FontStyle.Italic)
        make("UIGradient", {
            Rotation = 90,
            Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, C3(255, 255, 255)),
                ColorSequenceKeypoint.new(0.45, C3(150, 230, 255)), ColorSequenceKeypoint.new(1, C3(45, 100, 255)) }),
        }, dist)
        make("UIStroke", { Color = C3(10, 30, 110), Thickness = 2.5 }, dist)

        hud.seta = {
            raiz = raiz, corpo = corpo, escala = escala, giram = { tri, sombra1, sombra2 }, rim = rim, flashImg = flashImg, riscos = riscos,
            anelG = anelG, corAnel = corAnel, dist = dist, dir = Vector2.new(0, 1),
            corAnelBranco = ColorSequence.new(Color3.new(1, 1, 1)),
        }
        return hud.seta
    end

    local function esconderSeta()
        if hud and hud.seta then hud.seta.raiz.Visible = false end
    end

    local function atualizarSeta(root, dt)
        local cam = Workspace.CurrentCamera
        if not (hud and cam and root and lock and lock.aleat and fase == "travada" and SETTINGS.DimFendasSeta) then
            esconderSeta()
            return
        end
        local alvo = lock.centro
        local vp = cam.ViewportSize
        local v3 = cam:WorldToViewportPoint(alvo)
        local mg = 40
        if v3.Z > 0 and v3.X > mg and v3.X < vp.X - mg and v3.Y > mg and v3.Y < vp.Y - mg then
            esconderSeta()
            return
        end
        local sd = criarSeta()
        local rel = cam.CFrame:PointToObjectSpace(alvo)
        local d = Vector2.new(rel.X, -rel.Y)
        if d.Magnitude < 0.5 then d = Vector2.new(0, 1) end
        d = d.Unit
        sd.dir = sd.dir:Lerp(d, math.min(dt * 14, 1))
        if sd.dir.Magnitude < 0.05 then sd.dir = d end
        local u = sd.dir.Unit
        local mx, my = 62, 84
        local hx, hy = vp.X / 2 - mx, vp.Y / 2 - my
        local tx = math.abs(u.X) > 1e-4 and hx / math.abs(u.X) or math.huge
        local ty = math.abs(u.Y) > 1e-4 and hy / math.abs(u.Y) or math.huge
        local pos = vp / 2 + u * math.min(tx, ty)
        sd.raiz.Position = UDim2.fromOffset(pos.X, pos.Y)
        local rot = math.deg(math.atan2(u.X, -u.Y))
        for _, c in ipairs(sd.giram) do c.Rotation = rot end
        local resta = (lock.tout or SETTINGS.DimTimeout) - (os.clock() - lock.t0)
        local urgente = resta < 3
        local pulso = math.sin(relogio * (urgente and 18 or 7))
        sd.escala.Scale = 1 + 0.1 * pulso
        sd.anelG.Rotation = (relogio * 170) % 360
        sd.anelG.Color = (urgente and pulso > 0) and sd.corAnelBranco or sd.corAnel
        local flash = (urgente and pulso > 0)
        for _, r in ipairs(sd.rim) do r.f.BackgroundColor3 = flash and Color3.new(1, 1, 1) or r.c end
        if sd.flashImg then sd.flashImg.Visible = flash end
        for i, r in ipairs(sd.riscos) do
            r.BackgroundTransparency = 0.25 + 0.35 * math.abs(math.sin(relogio * 12 + i * 2))
        end
        local dd = (alvo - root.Position).Magnitude
        sd.dist.Text = tostring(math.floor(dd + 0.5))
        sd.dist.Position = UDim2.new(0.5, -u.X * 52, 0.5, -u.Y * 50)
        sd.raiz.Visible = true
    end

    local function atualizar(dt)
        relogio = relogio + dt
        local sdt = math.min(dt, 1 / 30)
        zoomV = zoomV + (-260 * zoomX - 14 * zoomV) * sdt
        zoomX = zoomX + zoomV * sdt
        if math.abs(zoomX) < 0.01 and math.abs(zoomV) < 0.05 then zoomX, zoomV = 0, 0 end
        fovZoom = zoomX
        rolDimAlvo = 0
        bangFlash = bangFlash * math.exp(-dt * 7)
        if fase ~= "fechando" then fechaLin = 0 end
        local root = Character and Character:FindFirstChild("HumanoidRootPart")
        local hum = Humanoid
        if not root or not hum or hum.Health <= 0 then
            fovDim, shakeDim = 0, 0
            if hud and hud.seta then hud.seta.raiz.Visible = false end
            return
        end

        local v = root.AssemblyLinearVelocity
        local h = Vector3.new(v.X, 0, v.Z)
        local alvoDir
        if h.Magnitude > 20 then alvoDir = h.Unit
        else
            local lv = root.CFrame.LookVector
            alvoDir = Vector3.new(lv.X, 0, lv.Z)
            alvoDir = alvoDir.Magnitude > 0.01 and alvoDir.Unit or dirV
        end
        if fase ~= "travada" and fase ~= "fechando" then
            local nova = dirV:Lerp(alvoDir, math.min(dt * 8, 1))
            if nova.Magnitude > 0.01 then dirV = nova.Unit end
        end

        local flashOn = SETTINGS.Enabled and SETTINGS.FlashMode
        local cfg = SETTINGS

        criarHud()
        local agora = os.clock()
        local pode = fase == "livre" and flashOn and cfg.DimAtiva and not (SpeedForce and SpeedForce.ligado())
        if pode and shownSpeed >= cfg.DimBotao then botaoAte = agora + cfg.DimBotaoFica end
        local mostrar = pode and agora < botaoAte
        if mostrar then
            hud.texto.Text = dentro and "SAIR DA\nSPEED FORCE DIMENSION" or "ABRIR\nSPEED FORCE DIMENSION"
            botaoEntrar()
        else
            botaoSair()
        end
        if hud.botao.Visible then
            hud.giro1.Rotation = (relogio * 160) % 360
            hud.giro2.Rotation = (-relogio * 110) % 360
            hud.brilho.Thickness = 2 + math.abs(math.sin(relogio * 6)) * 1.5
        end

        if fase == "livre" then
            fovDim, shakeDim = 0, 0
            if dentro and mundo and cfg.DimAtiva and cfg.DimFendasAtiva and agora >= proxFenda then
                abrirAleatoria(root)
            end

        elseif fase == "abrindo" then
            riftP = math.min(riftP + dt / math.max(cfg.DimAbrir, 0.05), 1)
            local vd = VARIANTES[variante] or VARIANTES.de_pe
            local k = cfg.DimFendaTam * vd.tam
            local pos = root.Position + dirV * cfg.DimDistancia
            local pe = riftP ^ 1.6
            local H = (6 + 74 * pe) * k
            local centro = Vector3.new(pos.X, centroY(root.Position.Y, H, vd), pos.Z)
            posicionarEstilo(centro, dirV, pe, k, dt, true, math.rad(vd.roll), nil, vd, 1 + math.sin(relogio * 45) * 0.05 * riftP)
            fovDim = riftP * 14
            shakeDim = riftP * 0.7 + 0.3
            if riftP >= 1 then
                fase = "livre"
                travar(root)
            end

        elseif fase == "travada" and lock then
            local t = os.clock() - lock.t0
            local ease = 1 - (1 - math.min(t / 0.3, 1)) ^ 3
            molas(lock, dt)
            if lock.aleat and not lock.fixo then
                local dd = Vector3.new(lock.pos.X - root.Position.X, 0, lock.pos.Z - root.Position.Z)
                if dd.Magnitude < 60 then lock.fixo = true
                elseif dd.Magnitude > 0.01 then lock.dir = dd.Unit end
            end
            local k = lock.kF * lock.sc
            local H = 80 * k
            local centro = Vector3.new(lock.pos.X, centroY(lock.y0, H, lock.vd), lock.pos.Z)
            local respira = 1 + 0.035 * math.sin(relogio * 3.1) + 0.02 * math.sin(relogio * 5.3)
            posicionarEstilo(centro, lock.dir, 1, k, dt, true, lock.rad + lock.ang, nil, lock.vd, respira)
            if lock.aleat then
                local pr = math.clamp(1 - (lock.centro - root.Position).Magnitude / 180, 0, 1)
                fovDim = (14 + 10 * ease) * (0.35 + 0.65 * pr)
                shakeDim = 0.12 + 0.88 * pr * pr
            else
                fovDim = 14 + 10 * ease
                shakeDim = 1
            end

            local cf = CFrame.lookAt(lock.centro, lock.centro + lock.dir) * CFrame.Angles(0, 0, lock.rad + lock.ang)
            local L = cf:PointToObjectSpace(root.Position)
            local ant = lock.antW and cf:PointToObjectSpace(lock.antW) or L
            lock.antW = root.Position
            local prox = math.clamp(1 - L.Z / math.max(lock.dist, 1), 0, 1)
            rolDimAlvo = lock.rad * 0.35 * (0.3 + 0.7 * prox)
            if (ant.Z > 0 and L.Z <= 0) or (lock.aleat and ant.Z < 0 and L.Z >= 0) then
                local a = ant.Z / (ant.Z - L.Z)
                local x = ant.X + (L.X - ant.X) * a
                local y = ant.Y + (L.Y - ant.Y) * a
                local passou = false
                for _, giro in ipairs(lock.vd.x and { ABRE_X, -ABRE_X } or { 0 }) do
                    local cg, sg = math.cos(giro), math.sin(giro)
                    local xr, yr = x * cg + y * sg, y * cg - x * sg
                    local u = yr / (40 * lock.kF)
                    if math.abs(u) < 1 then
                        local meia = 17 * lock.kF * (lock.vd.larg or 1) * (PERFIS[lock.vd.perfil] or PERFIS.lente)(u) * 0.9 + 0.8
                        if math.abs(xr) <= meia then passou = true end
                    end
                end
                if passou then transitar(not dentro) end
            end
            if fase == "travada" and t > (lock.tout or cfg.DimTimeout) then
                fase = "fechando"
                lock.tf = os.clock()
                lock.angv = lock.angv + (rng:NextInteger(0, 1) * 2 - 1) * 2.2
                lock.scv = lock.scv - 5
                zoomV = zoomV - 110
            end

        elseif fase == "fechando" and lock then
            local durF = cfg.DimQuebraRealidade and cfg.DimRemontagem or cfg.DimFechar
            local c = (os.clock() - lock.tf) / math.max(durF, 0.05)
            if c >= 1 then
                local eraAleat = lock.aleat
                destruirFenda()
                lock, riftP, botaoAte, variante = nil, 0, 0, nil
                fovDim, shakeDim = 0, 0
                fase = "livre"
                if eraAleat then restaurarSaida() end
            else
                molas(lock, dt)
                fechaLin = c
                local ce = c ^ 2.4
                local treme = 1 + math.sin(c * 38) * 0.07 * (1 - c)
                if c > 0.85 and not lock.bateu then
                    lock.bateu = true
                    bangFlash = 0.8
                    fovPunch = 18
                end
                posicionarEstilo(lock.centro, lock.dir, 1, lock.kF * lock.sc, dt, true, lock.rad + lock.ang, ce, lock.vd, treme)
                fovDim = 14 * (1 - ce)
                shakeDim = 1 - ce * 0.5 + (lock.bateu and 0.8 or 0)
                rolDimAlvo = lock.rad * 0.35 * (1 - ce)
            end

        elseif fase == "transicao" then
            fovDim = fovDim * math.exp(-dt * 6)
            shakeDim = shakeDim * math.exp(-dt * 4)
        end

        atualizarSeta(root, dt)
        if dentro and mundo then atualizarMundo(dt, root) end
    end
    keep(RunService.RenderStepped:Connect(atualizar))

    keep(UIS.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed or not SETTINGS.DimAtalho or not SETTINGS.DimAtiva then return end
        if input.KeyCode ~= SETTINGS.DimTecla or fase ~= "livre" then return end
        local root = Character and Character:FindFirstChild("HumanoidRootPart")
        if root then criarHud() travar(root) end
    end))

    keep(UIS.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed or not SETTINGS.DimFendasAtiva or not SETTINGS.DimAtiva then return end
        if input.KeyCode ~= SETTINGS.DimFendasTecla or fase ~= "livre" or not dentro then return end
        local root = Character and Character:FindFirstChild("HumanoidRootPart")
        if root then criarHud() abrirAleatoria(root) end
    end))

    local function limpar()
        token = token + 1
        fase = "livre"
        lock, riftP, botaoAte, variante = nil, 0, 0, nil
        destinoAlt, previaOrig, pecasMapa = nil, nil, nil
        fovDim, shakeDim = 0, 0
        if hud and hud.seta then hud.seta.raiz.Visible = false end
        destruirFenda()
        destruirMundo()
        sairLuz()
        abafar(false)
        dentro = false
        vezTitulo = vezTitulo + 1
        if twFlash then twFlash:Cancel() twFlash = nil end
        if hud then
            hud.flash.BackgroundTransparency = 1
            botaoForcarOculto()
            hud.titulo.raiz.Visible = false
        end
    end

    return {
        dentro = function() return dentro end,
        forcar = limpar,
        descarregar = function()
            limpar()
            if hud then hud.gui:Destroy() hud = nil end
            if pasta then pasta:Destroy() pasta = nil end
        end,
        setCor = function(c, n)
            cor, nucleoCor = c, n
        end,
    }
end)()

local oldBlur = Lighting:FindFirstChild("TzeMotionBlur")
if oldBlur then oldBlur:Destroy() end
local blurEffect = make("BlurEffect", { Name = "TzeMotionBlur", Size = 0 }, Lighting)

local windPart = make("Part", {
    Name = "TzeWind", Size = Vector3.new(34, 20, 1), Transparency = 1, Anchored = true,
    CanCollide = false, CanQuery = false, CanTouch = false,
}, Workspace.CurrentCamera)
local windEmitter = make("ParticleEmitter", {
    Texture = "rbxassetid://241650885", Color = ColorSequence.new(Color3.fromRGB(200, 230, 255)),
    LightEmission = 0.7, Rate = 0, Lifetime = NumberRange.new(0.15, 0.3), Speed = NumberRange.new(110, 160),
    EmissionDirection = Enum.NormalId.Back, LockedToPart = true,
    Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(0.4, 0.07), NumberSequenceKeypoint.new(1, 0.01) }),
    Transparency = NumberSequence.new(0.3, 1),
}, windPart)

local function fovPorVelocidade(v)
    local pts = SETTINGS.FOVPontos
    if v <= pts[1][1] then return pts[1][2] end
    for i = 2, #pts do
        local a, b = pts[i - 1], pts[i]
        if v <= b[1] then
            return a[2] + (b[2] - a[2]) * (v - a[1]) / (b[1] - a[1])
        end
    end
    return pts[#pts][2]
end

local lastRotation = nil
RunService:BindToRenderStep("FlashCamera", Enum.RenderPriority.Camera.Value + 1, function(dt)
    local cam = Workspace.CurrentCamera
    if not cam then return end

    local rotation = cam.CFrame.Rotation
    local _, yaw = (lastRotation or rotation):ToObjectSpace(rotation):ToEulerAnglesYXZ()
    lastRotation = rotation
    local turnSpeed = math.abs(yaw) / math.max(dt, 1 / 240)
    if turnSpeed > 3.5 then
        blurEffect.Size = math.clamp(turnSpeed * 1.2, 0, 9)
    else
        blurEffect.Size = math.max(blurEffect.Size - 45 * dt, 0)
    end

    local running = SETTINGS.Enabled and SETTINGS.FlashMode and horizSpeed > 18.5
    if windPart.Parent ~= cam then windPart.Parent = cam end
    windPart.CFrame = cam.CFrame * CFrame.new(0, 0, -25)
    windEmitter.Rate = running and 220 or 0
    local resta = Arrancada.tremorAte - os.clock()
    if resta > 0 then
        local k = (resta / (Arrancada.tremorDur or SETTINGS.ShakeDuration)) ^ 2 * SETTINGS.ShakePower
        local t = os.clock() * 28
        cam.CFrame *= CFrame.new(math.noise(t, 1.5) * 4 * k, math.noise(t, 7.5) * 4 * k, 0)
            * CFrame.Angles(math.noise(t, 13.5) * 0.14 * k, math.noise(t, 21.5) * 0.14 * k, math.noise(t, 33.5) * 0.2 * k)
    end
    if shakeDim > 0.01 then
        local tt = os.clock() * 42
        cam.CFrame *= CFrame.new(math.noise(tt, 3.1) * 0.5 * shakeDim, math.noise(tt, 9.3) * 0.5 * shakeDim, 0)
            * CFrame.Angles(0, 0, math.noise(tt, 17.7) * 0.025 * shakeDim)
    end
    rolDimAtual += (rolDimAlvo - rolDimAtual) * math.min(dt * 6, 1)
    if math.abs(rolDimAtual) > 1e-4 then
        cam.CFrame *= CFrame.Angles(0, 0, rolDimAtual)
    end
    if running then
        local intensity = math.min(0.045 + math.max(horizSpeed - 20, 0) * 0.0022, 0.3)
        local t = os.clock()
        cam.CFrame *= CFrame.new(math.sin(t * 28) * intensity, math.sin(t * 19) * intensity * 0.7, 0)
    end

    local flashOn = SETTINGS.Enabled and SETTINGS.FlashMode

    local alvoFOV = (SETTINGS.FOVDinamico and flashOn) and fovPorVelocidade(shownSpeed) or 0
    fovBonus += (alvoFOV - fovBonus) * math.min(dt * 4, 1)
    if alvoFOV == 0 and fovBonus < 0.01 then fovBonus = 0 end
    fovPunch *= math.exp(-dt * 5)
    if fovPunch < 0.01 then fovPunch = 0 end
    local totalFOV = fovBonus + fovPunch + fovSF + fovDim + fovZoom
    if totalFOV ~= 0 or fovAplicado then
        cam.FieldOfView = originalFOV + totalFOV
        fovAplicado = totalFOV ~= 0
    end

    local alvoRoll = 0
    if flashOn and SETTINGS.RollMax ~= 0 then
        local fator = math.clamp(horizSpeed / 80, 0, 1)
        local taxa = yaw / math.max(dt, 1 / 240)
        alvoRoll = math.clamp(taxa * 0.035, -1, 1) * math.rad(SETTINGS.RollMax) * fator
    end
    rollAtual += (alvoRoll - rollAtual) * math.min(dt * 8, 1)
    if math.abs(rollAtual) > 1e-4 then
        cam.CFrame *= CFrame.Angles(0, 0, rollAtual)
    end
end)

local ShiftLock = (function()
    local ligado = false
    local hum, autoRotateOriginal, mouseTravado = nil, nil, false

    local button = make("TextButton", {
        Name = "ShiftLockButton", Size = UDim2.new(0, 55, 0, 55), BackgroundColor3 = Color3.fromRGB(35, 35, 45),
        Text = "", AutoButtonColor = false, LayoutOrder = 1,
    }, ButtonsFrame)
    Skin.aplicar(button)
    Icones.aplicar(button, "lock")

    local function aplicarVisual()
        Skin.ligar(button, ligado)
    end

    local function restaurar()
        if hum and hum.Parent and autoRotateOriginal ~= nil then hum.AutoRotate = autoRotateOriginal end
        hum, autoRotateOriginal = nil, nil
        if mouseTravado then
            mouseTravado = false
            UIS.MouseBehavior = Enum.MouseBehavior.Default
        end
    end

    local function definir(on)
        if on == ligado then return end
        ligado = on
        if not on then restaurar() end
        aplicarVisual()
    end

    local blend = 0
    local molaPos, molaVel = Vector3.zero, Vector3.zero
    local fase, bobAmp, rollLean = 0, 0, 0
    local noArAntes, vyAntes = false, 0

    local function resetarBalanco()
        molaPos, molaVel = Vector3.zero, Vector3.zero
        bobAmp, rollLean, noArAntes, vyAntes = 0, 0, false, 0
    end

    local function balancoCamera(cam, h, root, dt)
        dt = math.min(dt, 1 / 30)
        local kJ = math.max(SpeedForce and SpeedForce.escalaJogador() or 1, 0.05)
        local v = root.AssemblyLinearVelocity / kJ
        local vH = Vector3.new(v.X, 0, v.Z)
        local vl = cam.CFrame:VectorToObjectSpace(vH)
        local velH = vH.Magnitude
        local fator = math.clamp(velH / 50, 0, 1)
        local noAr = h.FloorMaterial == Enum.Material.Air
        local t = os.clock()

        if noArAntes and not noAr and vyAntes < -20 then
            molaVel += Vector3.new(0, math.max(vyAntes * 0.06, -10), 0)
        end
        noArAntes, vyAntes = noAr, v.Y

        local alvo = Vector3.new(
            math.clamp(-vl.X * 0.010, -1.2, 1.2),
            math.clamp(-v.Y * 0.012, -1.5, 1.5),
            math.clamp(-vl.Z * 0.012, -1, 3))
        molaVel += ((alvo - molaPos) * 55 - molaVel * 10) * dt
        molaPos += molaVel * dt

        local alvoAmp = (not noAr and velH > 2) and fator or 0
        bobAmp += (alvoAmp - bobAmp) * (1 - math.exp(-8 * dt))
        fase += dt * (7 + 7 * fator)
        local parado = 1 - bobAmp
        local bx = math.sin(fase) * 0.07 * bobAmp + math.sin(t * 0.9) * 0.025 * parado
        local by = math.sin(fase * 2) * 0.09 * bobAmp + math.sin(t * 1.7) * 0.02 * parado
        local br = math.sin(fase) * 0.012 * bobAmp + math.sin(t * 0.7) * 0.002 * parado

        rollLean += (math.clamp(-vl.X * 0.0011, -0.07, 0.07) - rollLean) * (1 - math.exp(-6 * dt))

        local e = blend * blend * (3 - 2 * blend)
        local s = e * SETTINGS.ShiftLockSway
        local ombro = Vector3.new(SETTINGS.ShiftLockOffsetX, SETTINGS.ShiftLockOffsetY, 0) * e
        cam.CFrame = cam.CFrame * CFrame.new(ombro + (molaPos + Vector3.new(bx, by, 0)) * s)
            * CFrame.Angles(0, 0, (rollLean + br) * s)
    end

    local function girar(cam, h, root, dt)
        local travar = SETTINGS.ShiftLockTravarMouse and UIS.MouseEnabled
        if travar then
            mouseTravado = true
            UIS.MouseBehavior = Enum.MouseBehavior.LockCenter
        elseif mouseTravado then
            mouseTravado = false
            UIS.MouseBehavior = Enum.MouseBehavior.Default
        end

        if h.Sit or h.PlatformStand then return end
        h.AutoRotate = false

        local olhar = cam.CFrame.LookVector
        local plano = Vector3.new(olhar.X, 0, olhar.Z)
        if plano.Magnitude < 0.05 then return end
        local alvo = CFrame.lookAt(Vector3.zero, plano)
        local k = SETTINGS.ShiftLockSuavidade
        local rot = alvo
        if k and k > 0 then
            rot = root.CFrame.Rotation:Lerp(alvo, 1 - math.exp(-k * dt))
        end
        root.CFrame = CFrame.new(root.Position) * rot
    end

    pcall(function() RunService:UnbindFromRenderStep("FlashShiftLock") end)
    RunService:BindToRenderStep("FlashShiftLock", Enum.RenderPriority.Camera.Value + 2, function(dt)
        blend += ((ligado and 1 or 0) - blend) * (1 - math.exp(-SETTINGS.ShiftLockTransicao * dt))
        if not ligado and blend < 0.002 then
            if blend ~= 0 then blend = 0; resetarBalanco() end
            return
        end
        local cam = Workspace.CurrentCamera
        local char = Player.Character
        local h = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not (cam and h and root) or h.Health <= 0 then return end

        if ligado then
            if h ~= hum then
                hum, autoRotateOriginal = h, h.AutoRotate
            end
            girar(cam, h, root, dt)
        end
        balancoCamera(cam, h, root, dt)
    end)

    local function alternar() definir(not ligado) end
    button.Activated:Connect(alternar)
    keep(UIS.InputBegan:Connect(function(input, gameProcessed)
        if not gameProcessed and input.KeyCode == Enum.KeyCode.L then alternar() end
    end))

    return {
        alternar = alternar,
        ligado = function() return ligado end,
        desligar = function()
            definir(false)
            blend = 0
            resetarBalanco()
            pcall(function() RunService:UnbindFromRenderStep("FlashShiftLock") end)
        end,
    }
end)()

do
    local C = Color3.fromRGB
    local TRAJES = {
        { nome = "Dourado",  cor = C(255, 190, 40),  meio = C(255, 255, 0),   nucleo = C(255, 255, 220) },
        { nome = "Vermelho", cor = C(255, 35, 45),   meio = C(255, 80, 60),   nucleo = C(255, 215, 215) },
        { nome = "Azul",     cor = C(30, 140, 255),  meio = C(60, 200, 255),  nucleo = C(220, 245, 255) },
        { nome = "Branco",   cor = C(215, 225, 245), meio = C(240, 245, 255), nucleo = C(255, 255, 255) },
        { nome = "Verde",    cor = C(40, 230, 110),  meio = C(120, 255, 140), nucleo = C(225, 255, 230) },
        { nome = "Roxo",     cor = C(160, 70, 255),  meio = C(200, 120, 255), nucleo = C(240, 220, 255) },
    }

    local botao = make("TextButton", {
        Name = "SuitButton", Size = UDim2.new(0, 55, 0, 55), Text = "",
        AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, 12),
    }, ButtonsFrame:WaitForChild("ShiftLockButton"))
    Skin.aplicar(botao)
    Icones.aplicar(botao, "traje")

    local painel = make("Frame", {
        Name = "SuitPanel", Size = UDim2.new(0, 190, 0, 172), AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -10, 0, 154), BackgroundColor3 = C(22, 20, 24),
        BorderSizePixel = 0, Visible = false, Active = true, ZIndex = 20,
    }, MainGui)
    round(painel, 14)
    make("UIStroke", { Color = C(120, 18, 28), Thickness = 2.5 }, painel)
    local escala = make("UIScale", {}, painel)
    make("TextLabel", {
        Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, Text = "TRAJES",
        TextColor3 = Color3.new(1, 1, 1), TextSize = 13, Font = Enum.Font.GothamBlack,
    }, painel)

    local ARQUIVO = "flash_traje.txt"
    local function salvar(nome)
        pcall(function() writefile(ARQUIVO, nome) end)
    end
    local function carregar()
        local ok, nome = pcall(function() return readfile(ARQUIVO) end)
        if ok then
            for n, t in ipairs(TRAJES) do
                if t.nome == nome then return n end
            end
        end
        return 1
    end

    local marcas = {}
    local function equipar(n)
        local t = TRAJES[n]
        TRAIL_COLOR = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
            ColorSequenceKeypoint.new(0.15, t.meio),
            ColorSequenceKeypoint.new(1, t.cor),
        })
        for _, trail in ipairs(trails) do trail.Color = TRAIL_COLOR end
        Raios.setCor(t.cor, t.nucleo)
        Dimensao.setCor(t.cor, t.nucleo)
        for i, m in ipairs(marcas) do
            m.Color = i == n and Color3.new(1, 1, 1) or C(70, 20, 28)
            m.Thickness = i == n and 3 or 1.5
        end
        local tela = Skin.face(botao):FindFirstChildOfClass("Frame")
        for _, grupo in ipairs(tela:GetChildren()) do
            if grupo:IsA("Frame") and grupo.ZIndex == 3 then
                for _, peca in ipairs(grupo:GetChildren()) do peca.BackgroundColor3 = t.cor end
            end
        end
    end

    for n, t in ipairs(TRAJES) do
        local col, lin = (n - 1) % 3, (n - 1) // 3
        local item = make("TextButton", {
            Size = UDim2.new(0, 50, 0, 62), Position = UDim2.new(0, 10 + col * 60, 0, 32 + lin * 68),
            BackgroundTransparency = 1, Text = "",
        }, painel)
        local amostra = make("Frame", {
            Size = UDim2.new(0, 46, 0, 46), Position = UDim2.new(0, 2, 0, 0),
            BackgroundColor3 = t.cor, BorderSizePixel = 0,
        }, item)
        round(amostra, 12)
        make("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.new(1, 1, 1), C(110, 110, 110)) }, amostra)
        marcas[n] = make("UIStroke", { Color = C(70, 20, 28), Thickness = 1.5 }, amostra)
        make("TextLabel", {
            Size = UDim2.new(1, 0, 0, 14), Position = UDim2.new(0, 0, 0, 48), BackgroundTransparency = 1,
            Text = t.nome, TextColor3 = C(210, 190, 195), TextSize = 10, Font = Enum.Font.GothamBold,
        }, item)
        item.Activated:Connect(function()
            equipar(n)
            salvar(t.nome)
        end)
    end

    botao.Activated:Connect(function()
        painel.Visible = not painel.Visible
        Skin.ligar(botao, painel.Visible)
        if painel.Visible then
            escala.Scale = 0.7
            TweenService:Create(escala, TweenInfo.new(0.3, Enum.EasingStyle.Back), { Scale = 1 }):Play()
        end
    end)

    equipar(carregar())
end

local function onHeartbeat(dt)
    if not Character or not Humanoid or Humanoid.Health <= 0 then return end
    local root = Character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local v = root.AssemblyLinearVelocity
    local kJogador = math.max(SpeedForce and SpeedForce.escalaJogador() or 1, 0.05)
    horizSpeed = Vector3.new(v.X, 0, v.Z).Magnitude / kJogador
    shownSpeed += (math.min(horizSpeed, SETTINGS.MaxSpeed) - shownSpeed) * math.min(dt * 10, 1)

    if holdDirection ~= 0 then
        holdTimer += dt
        if holdTimer >= SETTINGS.HoldInterval then
            holdTimer = 0
            changeSpeed(holdDirection)
        end
    end
    if rampRate > 0 then
        speedValue = math.max(speedValue - rampRate * dt, baseSpeed)
        if speedValue <= baseSpeed then rampRate = 0 end
    end

    Arrancada.atualizar(root)
    updateMovementStats()
    preventSliding(root, dt)
    updateIdleStatus()
    updateRunAnimation()
    updateTrails(dt)
    updateSpeedPanel()
end

do
    local TECLA = Enum.KeyCode.G
    local VIBRA = 0.18
    local ligado = false
    local originais, brilho = {}, nil

    local botao = make("TextButton", {
        Size = UDim2.new(0, 55, 0, 55), BackgroundColor3 = Color3.fromRGB(35, 35, 45), Text = "",
        AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, 12),
    }, sfButton)
    Skin.aplicar(botao)
    Icones.aplicar(botao, "fase")

    local function apagarBrilho()
        if brilho then brilho:Destroy() brilho = nil end
    end

    local function restaurar()
        for part, valor in pairs(originais) do
            if part.Parent then part.CanCollide = valor end
        end
        table.clear(originais)
    end

    local function dentroDeParede(char, root)
        local params = OverlapParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = { char }
        params.RespectCanCollide = true
        return #Workspace:GetPartBoundsInBox(root.CFrame, Vector3.new(1.8, 3, 1.4), params) > 0
    end

    local N_CLONES = 10
    local VIBRA_HZ = 60
    local RAIO_CLONES = 0.3
    local VEL_ENTRA_SAI = 5
    local CLONE_TRANSP = 0.55
    local GIRO_BORRAO = 0.06
    local ALTURA_BORRAO = 0.12
    local BLUR_TELA = 3
    local blurVibra = Instance.new("BlurEffect")
    blurVibra.Name = "FlashDimVibra"
    blurVibra.Size = 0
    blurVibra.Parent = Lighting
    local clones, clonesChar = {}, nil
    local partesClones = {}

    local function apagarClones()
        for _, c in ipairs(clones) do
            for _, p in ipairs(c.partes) do partesClones[p] = nil end
            c.modelo:Destroy()
        end
        table.clear(clones)
        clonesChar = nil
    end

    local function criarClone(char)
        local antes = char.Archivable
        char.Archivable = true
        local ok, modelo = pcall(function() return char:Clone() end)
        char.Archivable = antes
        if not ok or not modelo then return nil end
        modelo.Name = "FlashClone"
        modelo:SetAttribute("FlashGhost", true)

        for _, o in ipairs(modelo:GetDescendants()) do
            if o:IsA("LuaSourceContainer") or o:IsA("Tool") or o:IsA("Sound") or o:IsA("BillboardGui")
                or o:IsA("ParticleEmitter") or o:IsA("Trail") or o:IsA("Beam") or o:IsA("Highlight")
                or o:IsA("ForceField") or o:IsA("Light") then
                o:Destroy()
            end
        end

        local hum = modelo:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
            hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
            hum.BreakJointsOnDeath = false
            hum.RequiresNeck = false
            hum.AutoRotate = false
            hum.PlatformStand = true
            if not hum:FindFirstChildOfClass("Animator") then
                Instance.new("Animator").Parent = hum
            end
        end

        local partes = {}
        for _, o in ipairs(modelo:GetDescendants()) do
            if o:IsA("BasePart") then
                o.Anchored = (o.Name == "HumanoidRootPart")
                o.CanCollide, o.CanTouch, o.CanQuery, o.CastShadow = false, false, false, false
                o.Massless = true
                if o.Transparency < CLONE_TRANSP then o.Transparency = CLONE_TRANSP end
                partes[#partes + 1] = o
                partesClones[o] = true
            elseif o:IsA("Decal") or o:IsA("Texture") then
                if o.Transparency < CLONE_TRANSP then o.Transparency = CLONE_TRANSP end
            end
        end

        local reais = {}
        for _, m in ipairs(char:GetDescendants()) do
            if m:IsA("Motor6D") and m.Part1 then reais[m.Part1.Name] = m end
        end
        local motores = {}
        for _, m in ipairs(modelo:GetDescendants()) do
            if m:IsA("Motor6D") and m.Part1 and reais[m.Part1.Name] and m.Part1.Name ~= "HumanoidRootPart" and m.Name ~= "Root" and m.Name ~= "RootJoint" then
                motores[#motores + 1] = { m, reais[m.Part1.Name] }
            end
        end

        return {
            modelo = modelo, partes = partes, motores = motores, escondido = false,
            ox = 0, oy = 0, oz = 0, giro = 0,
            tx = 0, ty = 0, tz = 0, tg = 0, prox = 0,
            animator = hum and hum:FindFirstChildOfClass("Animator"), tracks = {},
            fase = math.random() * 6.283,
            vel = VEL_ENTRA_SAI * (0.7 + math.random() * 0.6),
        }
    end

    local function criarClones(char)
        apagarClones()
        clonesChar = char
        for i = 1, N_CLONES do
            local c = criarClone(char)
            if c then clones[#clones + 1] = c end
        end
    end

    local function espelharAnimacoes(c, hum)
        local real = hum:FindFirstChildOfClass("Animator")
        if not real or not c.animator then
            for _, par in ipairs(c.motores) do
                if par[2].Parent then par[1].Transform = par[2].Transform end
            end
            return
        end

        local tocando = {}
        for _, rt in ipairs(real:GetPlayingAnimationTracks()) do
            tocando[rt] = true
            local ct = c.tracks[rt]
            if not ct and rt.Animation then
                local ok, novo = pcall(function() return c.animator:LoadAnimation(rt.Animation) end)
                if ok and novo then
                    ct = novo
                    ct.Priority = rt.Priority
                    ct.Looped = rt.Looped
                    ct:Play(0, math.max(rt.WeightCurrent, 0.001), rt.Speed)
                    ct.TimePosition = rt.TimePosition
                    c.tracks[rt] = ct
                end
            end
            if ct then
                ct.Priority = rt.Priority
                ct:AdjustSpeed(rt.Speed)
                ct:AdjustWeight(math.max(rt.WeightCurrent, 0.001), 0)
                if math.abs(ct.TimePosition - rt.TimePosition) > 0.08 then
                    ct.TimePosition = rt.TimePosition
                end
            end
        end
        for rt, ct in pairs(c.tracks) do
            if not tocando[rt] then
                ct:Stop(0.1)
                c.tracks[rt] = nil
            end
        end
    end

    keep(RunService.Stepped:Connect(function()
        for part in pairs(partesClones) do
            if not part.Parent then
                partesClones[part] = nil
            elseif part.CanCollide then
                part.CanCollide = false
            end
        end
    end))

    local SOM_ID = "rbxassetid://117018931729046"
    local SOM_VOLUME = 0.8
    local SOM_LOOP = true
    local FADE_ENTRADA = 0.35
    local FADE_SAIDA = 0.7
    local ABAFADO_ALTO = -45
    local ABAFADO_MEDIO = -12
    local somToken = 0
    local som = Instance.new("Sound")
    som.Name = "FlashVibraSom"
    som.SoundId = SOM_ID
    som.Looped = SOM_LOOP
    som.Volume = 0
    som.RollOffMaxDistance = 10000
    som.Parent = game:GetService("SoundService")
    local abafo = Instance.new("EqualizerSoundEffect")
    abafo.LowGain, abafo.MidGain, abafo.HighGain = 0, 0, 0
    abafo.Parent = som
    pcall(function() game:GetService("ContentProvider"):PreloadAsync({ som }) end)

    local function tocarSom(on)
        somToken += 1
        local meu = somToken
        if on then
            som.Volume = 0
            abafo.MidGain, abafo.HighGain = ABAFADO_MEDIO, ABAFADO_ALTO
            som.TimePosition = 0
            som:Play()
            TweenService:Create(som, TweenInfo.new(FADE_ENTRADA, Enum.EasingStyle.Quad), { Volume = SOM_VOLUME }):Play()
            TweenService:Create(abafo, TweenInfo.new(FADE_ENTRADA * 1.5, Enum.EasingStyle.Quad), { MidGain = 0, HighGain = 0 }):Play()
        elseif som.IsPlaying then
            TweenService:Create(abafo, TweenInfo.new(FADE_SAIDA, Enum.EasingStyle.Quad), { MidGain = ABAFADO_MEDIO, HighGain = ABAFADO_ALTO }):Play()
            TweenService:Create(som, TweenInfo.new(FADE_SAIDA, Enum.EasingStyle.Quad), { Volume = 0 }):Play()
            task.delay(FADE_SAIDA + 0.05, function()
                if somToken == meu then som:Stop() end
            end)
        end
    end

    local function definir(on)
        local mudou = (ligado ~= on)
        ligado = on
        Skin.ligar(botao, on)
        if mudou then tocarSom(on) end
        if not on then
            apagarBrilho()
            apagarClones()
        end
    end

    local function escalaVibra()
        local ok, v = pcall(function() return SpeedForce and SpeedForce.escalaMeus() or 1 end)
        return math.clamp(ok and v or 1, 0.05, 1)
    end
    local jx, jz, jtx, jtz, jprox = 0, 0, 0, 0, 0

    botao.MouseButton1Click:Connect(function() definir(not ligado) end)
    keep(UIS.InputBegan:Connect(function(input, processado)
        if not processado and input.KeyCode == TECLA then definir(not ligado) end
    end))

    keep(RunService.Stepped:Connect(function(_, dtS)
        local char = Player.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not root then return end

        if not ligado then
            if next(originais) and not dentroDeParede(char, root) then restaurar() end
            return
        end

        for _, d in ipairs(char:GetDescendants()) do
            if d:IsA("BasePart") and d.CanCollide then
                originais[d] = true
                d.CanCollide = false
            end
        end

        apagarBrilho()

        local tronco = char:FindFirstChild("LowerTorso")
        local junta = tronco and tronco:FindFirstChild("Root") or root:FindFirstChild("RootJoint")
        if junta and VIBRA > 0 then
            local esc = escalaVibra()
            local agora = os.clock()
            if agora >= jprox then
                jprox = agora + 1 / (VIBRA_HZ * esc)
                jtx, jtz = (math.random() - 0.5) * 2 * VIBRA, (math.random() - 0.5) * 2 * VIBRA
            end
            local a = math.min(1, (dtS or 1 / 60) * VIBRA_HZ * esc)
            jx, jz = jx + (jtx - jx) * a, jz + (jtz - jz) * a
            junta.Transform *= CFrame.new(jx, 0, jz)
        end
    end))

    keep(RunService.RenderStepped:Connect(function(dt)
        local alvoBlur = (ligado and BLUR_TELA > 0) and (BLUR_TELA * (0.6 + 0.4 * math.random())) or 0
        blurVibra.Size = blurVibra.Size + (alvoBlur - blurVibra.Size) * math.min(dt * 12, 1)

        if not ligado then return end
        local char = Player.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not root or not hum or hum.Health <= 0 then
            if next(clones) then apagarClones() end
            return
        end
        if clonesChar ~= char then criarClones(char) end

        local esc = escalaVibra()
        local agora = os.clock()
        local a = math.min(1, dt * VIBRA_HZ * esc)

        local cam = Workspace.CurrentCamera
        if not cam then return end
        local perto = (cam.CFrame.Position - root.Position).Magnitude < 3

        for _, c in ipairs(clones) do
            local modelo = c.modelo
            if modelo.Parent ~= cam then modelo.Parent = cam end

            espelharAnimacoes(c, hum)

            c.fase += dt * c.vel * esc
            local sai = 0.5 + 0.5 * math.sin(c.fase)
            if agora >= c.prox then
                c.prox = agora + 1 / (VIBRA_HZ * esc)
                c.tx = (math.random() * 2 - 1) * RAIO_CLONES * sai
                c.tz = (math.random() * 2 - 1) * RAIO_CLONES * sai
                c.ty = (math.random() * 2 - 1) * ALTURA_BORRAO * sai
                c.tg = (math.random() * 2 - 1) * GIRO_BORRAO
            end
            c.ox += (c.tx - c.ox) * a
            c.oy += (c.ty - c.oy) * a
            c.oz += (c.tz - c.oz) * a
            c.giro += (c.tg - c.giro) * a
            modelo:PivotTo(root.CFrame * CFrame.new(c.ox, c.oy, c.oz) * CFrame.Angles(0, c.giro, 0))

            if c.escondido ~= perto then
                c.escondido = perto
                for _, p in ipairs(c.partes) do p.LocalTransparencyModifier = perto and 1 or 0 end
            end
        end
    end))

    function Arrancada.desligarFase()
        definir(false)
        restaurar()
    end
end

local function cleanup()
    if Arrancada.desligarFase then Arrancada.desligarFase() end
    if SpeedForce then SpeedForce.forcar() end
    Dimensao.forcar()
    disconnectAll(charConnections)
    resetIdleVariant()
    stopRunTier(0)
    table.clear(trackCache)
    table.clear(trails)
    Humanoid, Animator = nil, nil
    isIdle = false
    activeJumpTrack = nil
    SETTINGS.CrouchEnabled = false
    SETTINGS.FlashMode = false
    Raios.setActive(false)
    Arrancada.armada, Arrancada.parado, Arrancada.ocupado, Arrancada.pose = false, false, false, nil
    Arrancada.turbo = false
    horizSpeed, shownSpeed = 0, 0
    fovBonus, fovPunch, rollAtual = 0, 0, 0
    fovDim, shakeDim = 0, 0
    fovZoom, rolDimAlvo, rolDimAtual = 0, 0, 0
    speedEquipped, rampRate, holdDirection, lastApplied = false, 0, 0, nil
    showSpeedPanel(false)
    updateButtonVisuals()
end

local function onCharacterAdded(char)
    cleanup()
    Character = char
    local hum = char:WaitForChild("Humanoid")
    local animator = hum:WaitForChild("Animator")

    baseSpeed = hum.WalkSpeed
    speedValue = baseSpeed
    hum.UseJumpPower = true
    Humanoid, Animator = hum, animator

    local camera = Workspace.CurrentCamera
    if camera then originalFOV = camera.FieldOfView end

    local animate = char:WaitForChild("Animate")
    for _, name in ipairs({ "idle", "walk", "run", "fall" }) do animate:WaitForChild(name) end

    local function id(folder, anim)
        local obj = animate[folder]:FindFirstChild(anim)
        return obj and obj.AnimationId or ""
    end
    originalIDs = {
        Idle = id("idle", "Animation1"), Idle2 = id("idle", "Animation2"),
        Walk = id("walk", "WalkAnim"), Run = id("run", "RunAnim"),
        Fall = id("fall", "FallAnim"),
    }

    local root = char:WaitForChild("HumanoidRootPart")
    root.CustomPhysicalProperties = PhysicalProperties.new(0.7, 2, 0, 100, 1)
    setupTrails(char)
    setAnims()

    keep(Humanoid.Jumping:Connect(function(active)
        if not active or not SETTINGS.Enabled or not SETTINGS.FlashMode then return end
        stopTrack(activeJumpTrack)
        activeJumpTrack = loadAnim(horizSpeed >= 8 and ID_CONFIG.JumpRunning or ID_CONFIG.JumpStanding)
        if not activeJumpTrack then return end
        activeJumpTrack.Looped = false
        activeJumpTrack.Priority = Enum.AnimationPriority.Movement
        activeJumpTrack:Play(0.3)
    end), charConnections)

    keep(Humanoid.StateChanged:Connect(function(_, newState)
        if activeJumpTrack and activeJumpTrack.IsPlaying
            and newState ~= Enum.HumanoidStateType.Jumping and newState ~= Enum.HumanoidStateType.Freefall then
            activeJumpTrack:Stop(0.15)
        end
    end), charConnections)

end

shared.FlashUnload = function()
    alive = false
    cleanup()
    disconnectAll(connections)
    Raios.unload()
    Dimensao.descarregar()
    ShiftLock.desligar()
    local animate = Player.Character and Player.Character:FindFirstChild("Animate")
    if animate and originalIDs.Idle then
        safeSet(animate, {"idle", "Animation1"}, originalIDs.Idle)
        safeSet(animate, {"idle", "Animation2"}, originalIDs.Idle2)
        safeSet(animate, {"walk", "WalkAnim"}, originalIDs.Walk)
        safeSet(animate, {"run", "RunAnim"}, originalIDs.Run)
        safeSet(animate, {"fall", "FallAnim"}, originalIDs.Fall)
        animate.Disabled = true
        animate.Disabled = false
    end
    RunService:UnbindFromRenderStep("FlashCamera")
    local camFim = Workspace.CurrentCamera
    if camFim and fovAplicado then camFim.FieldOfView = originalFOV end
    if Character then
        for _, obj in ipairs(Character:GetDescendants()) do
            if obj.Name:match("^FlashTrail") or obj.Name:match("^SpeedTrail") then obj:Destroy() end
        end
        local hum = Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = baseSpeed end
    end
    MainGui:Destroy()
    blurEffect:Destroy()
    local bv = Lighting:FindFirstChild("FlashDimVibra")
    if bv then bv:Destroy() end
    local sv = game:GetService("SoundService"):FindFirstChild("FlashVibraSom")
    if sv then sv:Destroy() end
    windPart:Destroy()
end

keep(RunService.Heartbeat:Connect(onHeartbeat))
keep(Player.CharacterRemoving:Connect(cleanup))
keep(Player.CharacterAdded:Connect(onCharacterAdded))
if Player.Character then task.spawn(onCharacterAdded, Player.Character) end


task.spawn(function()
    local ARQ = "flash_menu_visto_v2.txt"
    local ok, visto = pcall(function() return isfile(ARQ) end)
    if ok and visto then return end

    local C = Color3.fromRGB
    local BRANCO, CIANO, AZUL, ESCURO = C(255, 255, 255), C(150, 230, 255), C(45, 100, 255), C(10, 30, 110)
    local LARG, ALT = 360, 312

    -- { icone, nome PT, texto PT, nome EN, texto EN }
    local ITENS = {
        { "flash", "RAIO  [V]", "Liga o modo Flash.", "BOLT  [V]", "Turns Flash mode on." },
        { "subir", "VELOCIDADE", "Setas: aumentam ou diminuem.", "SPEED", "Arrows: raise or lower it." },
        { "burst", "ARRANCADA", "Botão da seta: impulso veloz.", "BURST", "Arrow button: quick dash." },
        { "crouch", "AGACHAR", "Botão do boneco.", "CROUCH", "Figure button." },
        { "sf", "SPEED FORCE  [B]", "Ampulheta: mundo em câmera lenta.", "SPEED FORCE  [B]", "Hourglass: slow motion world." },
        { "portal", "DIMENSÃO", "Aparece com 850 de velocidade.", "DIMENSION", "Shows up at 850 speed." },
        { "fenda", "FENDAS", "Na dimensão, levam a outros lugares.", "RIFTS", "In the dimension, take you elsewhere." },
        { "fase", "FASE  [G]", "Vibra o corpo para atravessar.", "PHASE  [G]", "Vibrate to pass through." },
        { "traje", "TRAJE", "Camisa: troca o traje.", "SUIT", "Shirt: change suit." },
        { "lock", "CÂMERA  [L]", "Cadeado: shift lock.", "CAMERA  [L]", "Lock: shift lock." },
    }

    local function criar(classe, props, pai)
        local o = Instance.new(classe)
        for k, v in pairs(props) do o[k] = v end
        o.Parent = pai
        return o
    end
    local function anim(obj, tempo, props, estilo, repetir, volta, atraso, direcao)
        local t = TweenService:Create(obj, TweenInfo.new(tempo, estilo or Enum.EasingStyle.Quint,
            direcao or Enum.EasingDirection.Out, repetir or 0, volta or false, atraso or 0), props)
        t:Play()
        return t
    end
    local function canto(o, r)
        criar("UICorner", { CornerRadius = UDim.new(0, r) }, o)
    end
    local function degrade(o, cores, rot)
        local pontos = {}
        for i, c in ipairs(cores) do pontos[i] = ColorSequenceKeypoint.new((i - 1) / (#cores - 1), c) end
        return criar("UIGradient", { Color = ColorSequence.new(pontos), Rotation = rot or 90 }, o)
    end
    -- mesma fonte do titulo da Speed Force: Michroma negrito italico
    local function texto(classe, props, pai)
        props.Font = Enum.Font.Michroma
        props.BackgroundTransparency = props.BackgroundTransparency or 1
        props.TextColor3 = props.TextColor3 or BRANCO
        local o = criar(classe, props, pai)
        pcall(function()
            o.FontFace = Font.new("rbxasset://fonts/families/Michroma.json", Enum.FontWeight.Bold, Enum.FontStyle.Italic)
        end)
        return o
    end

    local gui = criar("ScreenGui", { Name = "FlashBoasVindas", ResetOnSpawn = false, DisplayOrder = 999,
        IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling },
        game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui"))

    local quadro = criar("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(LARG, ALT), BackgroundColor3 = BRANCO, BorderSizePixel = 0, Active = true }, gui)
    canto(quadro, 14)
    degrade(quadro, { C(16, 22, 58), C(5, 7, 20) })
    local borda = criar("UIStroke", { Color = BRANCO, Thickness = 2 }, quadro)
    local giro = degrade(borda, { CIANO, AZUL, C(150, 95, 255), AZUL, CIANO }, 0)
    anim(giro, 2.5, { Rotation = 360 }, Enum.EasingStyle.Linear, -1)

    local escala = criar("UIScale", { Scale = 0 }, quadro)
    local function escalaTela()
        local t = gui.AbsoluteSize
        if t.X <= 0 then return 1 end
        return math.min(1, (t.X - 16) / LARG, (t.Y - 16) / ALT)
    end

    -- cabecalho
    local emblema = criar("Frame", { Position = UDim2.fromOffset(12, 11), Size = UDim2.fromOffset(30, 30),
        BackgroundTransparency = 1 }, quadro)
    Icones.desenhar(emblema, "fenda")
    local pulso = criar("UIScale", {}, emblema)
    anim(pulso, 0.6, { Scale = 1.15 }, Enum.EasingStyle.Sine, -1, true)

    local titulo = criar("Frame", { Position = UDim2.fromOffset(46, 10), Size = UDim2.fromOffset(220, 32),
        BackgroundTransparency = 1 }, quadro)

    local risco = criar("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(LARG / 2, 49),
        Size = UDim2.fromOffset(0, 2), BackgroundColor3 = CIANO, BorderSizePixel = 0 }, quadro)
    criar("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) }) }, risco)

    local function botao(x, y, w, h, tam)
        local b = texto("TextButton", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x, y),
            Size = UDim2.fromOffset(w, h), BackgroundTransparency = 0, BackgroundColor3 = BRANCO,
            TextSize = tam, TextTransparency = 1,
            AutoButtonColor = false, Text = "" }, quadro)
        canto(b, 8)
        degrade(b, { C(70, 150, 255), C(25, 50, 160) })
        criar("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = CIANO, Thickness = 1.2 }, b)
        local e = criar("UIScale", {}, b)
        b.MouseEnter:Connect(function() anim(e, 0.15, { Scale = 1.06 }) end)
        b.MouseLeave:Connect(function() anim(e, 0.15, { Scale = 1 }) end)
        b.Activated:Connect(function()
            e.Scale = 0.9
            anim(e, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
        end)
        -- texto separado para o degrade do botao nao apagar as letras
        local rotulo = texto("TextLabel", { Size = UDim2.fromScale(1, 1), TextSize = tam,
            TextStrokeColor3 = ESCURO, TextStrokeTransparency = 0 }, b)
        return b, rotulo
    end
    local idioma, idiomaTxt = botao(LARG - 48, 26, 74, 24, 9)
    local fechar, fecharTxt = botao(LARG / 2, ALT - 22, 150, 28, 12)

    local recorte = criar("CanvasGroup", { Position = UDim2.fromOffset(10, 56), Size = UDim2.fromOffset(LARG - 16, 196),
        BackgroundTransparency = 1, BorderSizePixel = 0 }, quadro)
    local rolagem = criar("ScrollingFrame", { Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = CIANO,
        ScrollingDirection = Enum.ScrollingDirection.Y, CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y }, recorte)
    criar("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, rolagem)
    criar("UIPadding", { PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2), PaddingLeft = UDim.new(0, 2) }, rolagem)

    local linhas = {}
    for i, item in ipairs(ITENS) do
        local vaga = criar("Frame", { Size = UDim2.new(1, -9, 0, 44), BackgroundTransparency = 1, LayoutOrder = i }, rolagem)
        local card = criar("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = C(30, 50, 120),
            BackgroundTransparency = 0.65, BorderSizePixel = 0 }, vaga)
        canto(card, 9)
        criar("UIStroke", { Color = AZUL, Thickness = 1, Transparency = 0.45 }, card)

        local caixa = criar("Frame", { Position = UDim2.fromOffset(5, 5), Size = UDim2.fromOffset(34, 34),
            BackgroundColor3 = C(6, 10, 30), BorderSizePixel = 0 }, card)
        canto(caixa, 8)
        local aro = criar("UIStroke", { Color = CIANO, Thickness = 1.3 }, caixa)
        anim(aro, 0.9, { Transparency = 0.75 }, Enum.EasingStyle.Sine, -1, true, i * 0.12)

        local tela = criar("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(26, 26), BackgroundTransparency = 1 }, caixa)
        local grupos = Icones.desenhar(tela, item[1])
        local zoom = criar("UIScale", {}, tela)

        -- cada icone tem o seu proprio movimento
        local nome = item[1]
        if nome == "flash" then
            anim(zoom, 0.35, { Scale = 1.18 }, Enum.EasingStyle.Sine, -1, true)
        elseif nome == "subir" then
            tela.Position = UDim2.new(0.5, 0, 0.5, 2)
            anim(tela, 0.5, { Position = UDim2.new(0.5, 0, 0.5, -2) }, Enum.EasingStyle.Sine, -1, true)
        elseif nome == "burst" then
            anim(grupos[1], 3, { Rotation = 360 }, Enum.EasingStyle.Linear, -1)
        elseif nome == "crouch" then
            anim(tela, 0.6, { Position = UDim2.new(0.5, 0, 0.5, 3) }, Enum.EasingStyle.Back, -1, true)
        elseif nome == "sf" then
            anim(tela, 1, { Rotation = 180 }, Enum.EasingStyle.Back, -1, false, 0.6)
        elseif nome == "portal" then
            anim(grupos[2], 1.6, { Rotation = 360 }, Enum.EasingStyle.Linear, -1)
            anim(grupos[3], 0.7, { Size = UDim2.fromScale(1.6, 1.6) }, Enum.EasingStyle.Sine, -1, true)
        elseif nome == "fenda" then
            anim(zoom, 0.12, { Scale = 0.85 }, Enum.EasingStyle.Linear, -1, true, 0.5)
        elseif nome == "fase" then
            tela.Position = UDim2.new(0.5, -2, 0.5, 0)
            anim(tela, 0.06, { Position = UDim2.new(0.5, 2, 0.5, 0) }, Enum.EasingStyle.Linear, -1, true)
        elseif nome == "traje" then
            tela.Rotation = -8
            anim(tela, 0.8, { Rotation = 8 }, Enum.EasingStyle.Sine, -1, true)
        elseif nome == "lock" then
            anim(grupos[1], 0.6, { Rotation = 90 }, Enum.EasingStyle.Back, -1, true, 0.8)
        end

        local cabeca = texto("TextLabel", { Position = UDim2.fromOffset(47, 4), Size = UDim2.new(1, -51, 0, 14),
            TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left }, card)
        degrade(cabeca, { BRANCO, CIANO, AZUL })
        local desc = texto("TextLabel", { Position = UDim2.fromOffset(47, 19), Size = UDim2.new(1, -51, 0, 22),
            TextSize = 8, TextColor3 = C(200, 225, 255), TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center }, card)
        linhas[i] = { card = card, cabeca = cabeca, desc = desc }
    end

    texto("TextLabel", { Position = UDim2.fromOffset(0, ALT - 57), Size = UDim2.fromOffset(LARG, 16),
        Text = "JJxz⛎  |  TikTok: Unknowntisc0", TextColor3 = C(255, 205, 60), TextSize = 8 }, quadro)

    local lingua, fechando = "PT", false

    local function montarTitulo(frase)
        titulo:ClearAllChildren()
        local x = 0
        for i, ch in ipairs(string.split(frase, "")) do
            if ch ~= " " then
                local l = texto("TextLabel", { Position = UDim2.fromOffset(x, -10), Size = UDim2.fromOffset(16, 32),
                    Text = ch, TextSize = 15, TextTransparency = 1 }, titulo)
                degrade(l, { BRANCO, CIANO, AZUL })
                local st = criar("UIStroke", { Color = ESCURO, Thickness = 2, Transparency = 1 }, l)
                anim(l, 0.35, { Position = UDim2.fromOffset(x, 0), TextTransparency = 0 }, Enum.EasingStyle.Back, 0, false, i * 0.035)
                anim(st, 0.35, { Transparency = 0 }, nil, 0, false, i * 0.035)
            end
            x += ch == " " and 9 or 15
        end
    end

    local function mostrar()
        local pt = lingua == "PT"
        montarTitulo(pt and "COMO FUNCIONA" or "HOW IT WORKS")
        idiomaTxt.Text = pt and "ENGLISH" or "PORTUGUÊS"
        fecharTxt.Text = pt and "ENTENDI" or "GOT IT"
        risco.Size = UDim2.fromOffset(0, 2)
        anim(risco, 0.7, { Size = UDim2.fromOffset(LARG - 20, 2) })
        for i, linha in ipairs(linhas) do
            local item = ITENS[i]
            linha.cabeca.Text = item[pt and 2 or 4]
            linha.desc.Text = item[pt and 3 or 5]
            linha.card.Position = UDim2.fromScale(1.1, 0)
            anim(linha.card, 0.45, { Position = UDim2.fromScale(0, 0) }, Enum.EasingStyle.Back, 0, false, math.min(i, 6) * 0.07)
        end
    end

    idioma.Activated:Connect(function()
        if fechando then return end
        lingua = lingua == "PT" and "EN" or "PT"
        mostrar()
    end)
    fechar.Activated:Connect(function()
        if fechando then return end
        fechando = true
        pcall(function() writefile(ARQ, "visto") end)
        anim(escala, 0.3, { Scale = 0 }, Enum.EasingStyle.Back, 0, false, 0, Enum.EasingDirection.In).Completed:Wait()
        gui:Destroy()
    end)
    gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        if not fechando then escala.Scale = escalaTela() end
    end)

    task.wait()
    mostrar()
    anim(escala, 0.45, { Scale = escalaTela() }, Enum.EasingStyle.Back)
end)
