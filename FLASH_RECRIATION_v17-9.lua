-- =========================================================
-- FLASH UNIFICADO v17.3
-- Animações de corrida em 4 níveis + Velocímetro + Trails +
-- Efeitos de câmera
-- =========================================================
-- Se o script for executado de novo, desliga a versão anterior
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
    ChargePose  = "rbxassetid://104930844061263", -- Postura Apex (espera do arranque)
    IdleVariant = "rbxassetid://82199315861193",
    Fall        = "rbxassetid://122194794537519",
}

local SETTINGS = {
    -- Velocidade (controle do Flash)
    DefaultSpeed       = 16,
    MaxSpeed           = 1000,
    SpeedIncrement     = 10,
    FlashStartSpeed    = 40,     -- velocidade ao ligar o modo Flash
    BurstSpeed         = 250,    -- velocidade do arranque
    TurboResetaVelocidade = false, -- false = quando o turbo desativa a velocidade PERMANECE (250); true = volta pra FlashStartSpeed (40)
    ShockSoundId       = "rbxassetid://74149238738530",   -- som da onda de choque
    DashSoundId        = "rbxassetid://126172750038425",  -- som do arranque
    ShakeDuration      = 0.8,    -- tremor no arranque (s)
    ShakePower         = 1,      -- força do tremor (1 = normal)
    DebrisAmount       = 30,     -- detritos do arranque (reduza se travar)
    BoomVolume         = 2,
    HoldInterval       = 0.12,
    ResetTime          = 1.5,    -- Tempo para desacelerar ao desequipar
    KeepSpeedOnUnequip = false,  -- true = continua rápido ao trocar de ferramenta
    CrouchMaxSpeed     = 16,     -- Velocidade máxima agachado
    AntiSlide          = true,   -- Para na hora ao soltar o controle

    -- Animações (do mais rápido para o mais lento)
    RunAnimSpeed = 1.0,
    -- SSRun fica mais rápido conforme a velocidade passa de AnimBoostDe (vale na Speed Force também)
    AnimBoostDe    = 250,   -- a partir daqui a animação começa a acelerar
    AnimBoostFator = 1.0,   -- 1.0 = proporcional (500 de velocidade = 2x mais rápida que a 250); 0.5 = metade disso
    AnimBoostMax   = 4,     -- limite do multiplicador (4 = no máximo 4x a velocidade base do SSRun)
    DebugAnim    = false,   -- true = imprime no output a animação de corrida e a velocidade real da track
    Tiers = {
        { Name = "SSRun", Above = 80, AnimSpeed = 4.0, Loop = true, Boost = true },   -- 4x normal; na Speed Force vira 2x (SFAnimEscala = 0.5)
        { Name = "SRun",  Above = 45, AnimSpeed = 1.8, Restart = 0.9 },
        { Name = "MRun",  Above = 18, AnimSpeed = 1.3, Restart = 0.7 },
    },

    -- Trails
    TrailStart = 80,   -- = início do SSRun (antes 86: ficava um trecho com SSRun e sem trail)
    TrailFull  = 90,
    TrailAlpha = 0.5,

    -- Câmera
    FOVDinamico = true,                            -- FOV sobe com a velocidade (só no modo Flash)
    FOVPontos   = { {18, 0}, {80, 15}, {250, 30} }, -- {velocidade, FOV extra}; interpola entre os pontos
    RollMax     = 5,                               -- graus de inclinação nas curvas (0 desliga, negativo inverte)

    -- Speed Force (tecla B / botão ⏳): câmera lenta só no cliente
    SFEscala    = 0.2,    -- velocidade do mundo (0.2 = 20%)
    SFMax       = 12,     -- segundos máximos de câmera lenta (o replay precisa de memória); depois volta sozinho
    SFRetorno   = 4,      -- velocidade do replay ao voltar ao normal (x)
    SFRaio      = 200,    -- alcance (studs) de personagens/objetos afetados
    SFMaxPartes = 160,    -- limite de partes com replay (reduza se o celular travar)
    SFFov       = 8,      -- FOV extra durante a Speed Force
    SFVantagem  = 1.5,    -- quanto você fica mais rápido que o mundo, conforme sua velocidade (0 = igual ao mundo)
    SFMeusEscala = 0.2,   -- sons, partículas, raios, trails e efeitos do arranque SEUS na Speed Force (0.2 = igual ao mundo)
    SFAnimEscala = 0.5,   -- animação de corrida, sons e efeitos SEUS na Speed Force (0.5 = a animação 2x vira 1x)
    SFVelRef    = 250,    -- velocidade em que a vantagem é total (com 250 e 1.5: você a 50% enquanto o mundo está a 20%)

    -- Shiftlock (botão 🔒 ao lado dos outros, ou tecla L)
    ShiftLockSuavidade   = 25,    -- velocidade com que o boneco gira até a câmera (0 = instantâneo)
    ShiftLockTravarMouse = true,  -- PC: trava o mouse no centro enquanto ligado (false = só o boneco gira)

    -- Outros
    JumpPower         = 50,
    Enabled           = true,
    FlashMode         = false,  -- começa com as animações normais
    CrouchEnabled     = false,
}

local TRAIL_TEXTURES = { "rbxassetid://6091329339", "rbxassetid://6091341618" }
local TRAIL_COLOR = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(0.15, Color3.fromRGB(255, 255, 0)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 170, 0)),
})

-- =========================================================
-- SERVIÇOS E ESTADO
-- =========================================================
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
local fovSF = 0          -- FOV extra da Speed Force
local SpeedForce         -- definido mais abaixo
local baseSpeed = SETTINGS.DefaultSpeed

-- velocidade
local speedValue = SETTINGS.DefaultSpeed
local speedEquipped = false
local rampRate = 0           -- > 0 enquanto desacelera
local lastApplied = nil
local horizSpeed = 0         -- leitura única usada por TODO o script
local shownSpeed = 0
local holdDirection = 0
local holdTimer = 0

-- animações / ações
local trackCache = {}
local Arrancada = { turbo = false, armada = false, parado = false, ocupado = false, pose = nil, tremorAte = 0 }
local activeTier = nil
local lastTierPlay = 0
local idleVariantTrack, idleTimer = nil, nil
local idleToken = 0
local isIdle = false
local activeJumpTrack = nil

-- efeitos
local trailAlpha = 0
local trails = {}
local alive = true

local connections = {}       -- duram o script inteiro
local charConnections = {}   -- duram um personagem
local function keep(connection, list)
    table.insert(list or connections, connection)
    return connection
end
local function disconnectAll(list)
    for _, c in ipairs(list) do c:Disconnect() end
    table.clear(list)
end


-- =========================================================
-- ANIMAÇÕES (tracks carregadas uma vez por personagem)
-- =========================================================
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
    if SETTINGS.Enabled and SETTINGS.FlashMode and not SETTINGS.CrouchEnabled then
        for _, t in ipairs(SETTINGS.Tiers) do
            -- histerese: o nível atual só cai 4 abaixo do limite (evita piscar Stop/Play perto de 80)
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
        -- com Loop a animação nunca é reiniciada no meio (sem corte)
        -- Speed Force: a animação toca na escala da Speed Force (2x normal -> 1x)
        local kAnim = SpeedForce and SpeedForce.escalaAnim() or 1
        local boost = 1
        if tier.Boost and shownSpeed > SETTINGS.AnimBoostDe then
            boost = math.min(1 + (shownSpeed - SETTINGS.AnimBoostDe) / SETTINGS.AnimBoostDe * SETTINGS.AnimBoostFator,
                SETTINGS.AnimBoostMax)
        end
        local alvo = tier.AnimSpeed * boost * kAnim
        if SpeedForce then SpeedForce.reservadas[track] = true end   -- o animarJogador não mexe nesta track
        if not track.IsPlaying or (not tier.Loop and os.clock() - lastTierPlay >= tier.Restart) then
            if track.IsPlaying then track:Stop(0) end
            track:Play(0.1, 1, alvo)
            lastTierPlay = os.clock()
        end
        -- garante a velocidade (4x no SSRun) mesmo se a track já estava tocando/fading
        if math.abs(track.Speed - alvo) > 0.01 then
            track:AdjustSpeed(alvo)
        end
        -- o Animate do Roblox toca Run/Walk ao mesmo tempo (e acelera pela velocidade): isso se mistura
        -- com o SSRun e esconde o 2x. Enquanto o nível está ativo, essas tracks ficam com peso 0.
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
        -- corrida normal (tocada pelo Animate do Roblox)
        local kAnim = SpeedForce and SpeedForce.escalaAnim() or 1
        for _, track in ipairs(Animator:GetPlayingAnimationTracks()) do
            local aid = track.Animation and track.Animation.AnimationId
            if aid == ID_CONFIG.Run then
                if SpeedForce then SpeedForce.reservadas[track] = true end
                track:AdjustSpeed(SETTINGS.RunAnimSpeed * kAnim)
            end
            if (aid == ID_CONFIG.Run or aid == ID_CONFIG.Walk) and track.WeightTarget < 1 then
                track:AdjustWeight(1, 0.1)   -- saiu do nível: devolve o peso que o SSRun tirou
            end
        end
    end
end

-- =========================================================
-- VELOCIDADE: um único lugar decide o WalkSpeed
-- =========================================================
local function targetSpeed()
    local speed = speedValue
    if SETTINGS.CrouchEnabled then speed = math.min(speed, SETTINGS.CrouchMaxSpeed) end
    if SpeedForce then speed *= SpeedForce.escalaJogador() end   -- Speed Force: você também fica lento
    return speed
end

local function updateMovementStats(force)
    if not Humanoid then return end
    local speed = targetSpeed()
    -- escreve quando o alvo muda OU quando o jogo/outro script mexeu no WalkSpeed
    -- (antes só comparava com lastApplied: se o jogo resetasse o WalkSpeed, a velocidade
    --  ficava baixa até você mudar o valor manualmente -> sem trail e sem SSRun)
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

local function preventSliding(root)
    if not SETTINGS.AntiSlide or not Humanoid or speedValue <= 20 then return end
    if Humanoid.MoveDirection.Magnitude > 0.05 or Humanoid.FloorMaterial == Enum.Material.Air then return end
    local v = root.AssemblyLinearVelocity
    root.AssemblyLinearVelocity = Vector3.new(0, v.Y, 0)
end

-- =========================================================
-- TRAILS
-- =========================================================
local trailK = 0   -- 0 = força reaplicar o Lifetime na próxima atualização
local function setupTrails(char)
    trailK = 0
    table.clear(trails)
    trailAlpha = 0
    -- remove sobras de uma montagem anterior (evita trails duplicados)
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
    -- se os membros ainda não existiam no spawn (ou o avatar foi recarregado), refaz os trails
    trailCheck += dt
    if trailCheck >= 1 then
        trailCheck = 0
        local first = trails[1]
        if Character and (not first or not first:IsDescendantOf(Character)) then
            setupTrails(Character)
        end
    end
    -- Speed Force: o rastro dura mais (o tempo dele passa mais devagar)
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

-- =========================================================
-- ANIMATE
-- =========================================================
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
        -- fora do modo Flash: animações do boneco (só o idle continua)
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

-- =========================================================
-- RAIOS (só ligam no modo Flash)
-- =========================================================
if shared.RaiosBeamStop then pcall(shared.RaiosBeamStop) shared.RaiosBeamStop = nil end

local Raios = (function()
	local player = Player
	local terrain = Workspace.Terrain

	local CFG = {
		Cor = Color3.fromRGB(255, 190, 40),
		Nucleo = Color3.fromRGB(255, 255, 220),
		VelAparecer = 70,    -- acima disso só os raios de movimento; abaixo, os parados continuam
		VelMistura = 45,     -- a partir daqui os raios de movimento começam a sair (junto com os parados)
		Raios = 16,          -- total na reserva; reduza se o celular travar
		Pontos = 13,         -- quebras do zigue-zague
		VelMin = 12,         -- velocidade pra frente que ativa o modo ambiente
		RaiosParado = 3,     -- quantos raios parado
		PausaParado = 0.5,   -- pausa máxima entre raios parado (s)
		RaiosPorMembro = 2,  -- máximo de raios por braço/perna/torso em movimento
		PausaMembroMin = 0.08,
		PausaMembroMax = 0.3,
		FadeSaida = 0.45,    -- fade ao diminuir a velocidade (s)
		VelParar = 8,        -- abaixo disso volta pro modo parado
		Transicao = 0.7,     -- tempo da transição (s)
		FadeEntrada = 0.15,
		AberturaAlta = 3,    -- abertura do arco só em alta velocidade
		VelAlta = 30,        -- a partir daqui estica, espalha e dura mais
		Alcance = 28,        -- busca de superfícies
		Esticar = 45,        -- acima disso o raio apaga
		-- EFEITO DE CORDA: o meio do raio fica preso ao corpo por uma mola e arrasta/balança nas curvas (igual Trail)
		Corda = true,        -- liga/desliga o efeito de corda
		CordaRigidez = 600,  -- mais alto = corda mais dura (acompanha rápido); mais baixo = mais solta e arrastada
		CordaAmort = 50,     -- mais baixo = balança mais depois da curva (chicote); mais alto = para seco
		CordaMax = 3,        -- o quanto (studs) o meio do raio pode ficar pra trás do caminho reto
	}

	local rng = Random.new()
	local conns, bolts = {}, {}
	local ativo = false
	local escondido = false
	local veloz = false
	local proxNasc = 0
	local modoCorrendo, tModo = false, 0

	-- cada membro é um emissor próprio em movimento
	-- lado: -1 esquerda, 1 direita, 0 sorteia | cima: faixa vertical da direção do raio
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

	for i = 1, CFG.Raios do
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
		bolts[i] = bolt
	end

	local function grupoDe(nome)
		if nome:find("Torso") then return "Torso" end
		local lado = nome:find("Left") and "E" or nome:find("Right") and "D"
		if not lado then return nil end
		if nome:find("Arm") or nome:find("Hand") then return "Braco" .. lado end
		if nome:find("Leg") or nome:find("Foot") then return "Perna" .. lado end
		return nil
	end

	-- devolve todas as partes e também separadas por membro (R6 e R15)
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

	-- ponto aleatório na superfície de uma parte (offset local)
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

	local function nascer(b, partes, root, correndo, params, rapido, membro)
		b.p0 = partes[rng:NextInteger(1, #partes)]
		b.o0 = naPele(b.p0)
		b.atras = correndo
		b.look = root.CFrame.LookVector    -- direção do corpo no nascimento (o raio não gira junto nas curvas)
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

		if correndo then
			local origem = b.p0.CFrame:PointToWorldSpace(b.o0)
			local cf = root.CFrame
			for _ = 1, 12 do
				local dir = cf.RightVector * b.lado * rand(0.2, 0.8) * abre + cf.UpVector * rand(cimaMin, cimaMax) + cf.LookVector * rand(-1.2, -0.3)
				if dir.Magnitude > 0.1 then
					local hit = workspace:Raycast(origem, dir.Unit * CFG.Alcance * abre, params)
					if hit and hit.Instance.Transparency < 0.9 then
						b.mundo = hit.Position + hit.Normal * 0.05
						break
					end
				end
			end
		end

		if correndo and not b.mundo then -- em movimento só liga no ambiente
			b.vida = 0
			return
		end

		if not b.mundo then -- parado: liga corpo a corpo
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
		b.corda, b.cordaV = nil, nil   -- a corda recomeça do zero no próximo raio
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
		-- sorteia um novo formato quebrado várias vezes por segundo
		if agora >= b.prox then
			b.prox = agora + rand(0.04, 0.08)
			b.zig = {}
			b.zig[1], b.zig[n] = Vector3.zero, Vector3.zero
			-- quebra grande no meio e cada vez menor nas divisões (raio fractal)
			local function quebrar(i, j, amp)
				if j - i < 2 then return end
				local m = (i + j) // 2
				b.zig[m] = b.zig[i]:Lerp(b.zig[j], 0.5) + randVec() * amp
				quebrar(i, m, amp * 0.75)
				quebrar(m, j, amp * 0.75)
			end
			quebrar(1, n, b.mundo and math.clamp(dist * 0.09, 0.4, 3.5) or 0.4)
		end

		-- caminho base (curva suave, sem zigue-zague)
		local base = {}
		for i = 1, n do
			local t = (i - 1) / (n - 1)
			local u = 1 - t
			base[i] = A * u^3 + C1 * 3 * u * u * t + C2 * 3 * u * t * t + B * t^3
		end

		-- EFEITO DE CORDA: cada ponto do meio é uma mola presa ao caminho base.
		-- As pontas ficam fixas (corpo e alvo); o meio fica pra trás e balança quando você curva.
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
					-- perto das pontas a corda é mais dura; no meio é mais solta (arrasta mais)
					local t = (i - 1) / (n - 1)
					local solta = 1 - 0.55 * math.sin(math.pi * t)
					local k = CFG.CordaRigidez * solta
					v[i] += ((base[i] - x[i]) * k - v[i] * CFG.CordaAmort) * h
					x[i] += v[i] * h
				end
			end
			-- limita o desvio pra corda nunca ficar muito longe do caminho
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
					-- espelha pontos que ficariam na frente, usando o plano do nascimento (só acompanha a posição)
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
	end

	local relogio = os.clock()   -- relógio dos raios: anda mais devagar na Speed Force
	table.insert(conns, RunService.RenderStepped:Connect(function(dt)
		dt = dt * math.max(SpeedForce and SpeedForce.escalaMeus() or 1, 0.05)
		relogio += dt
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local partes, grupos = {}, {}
		if char then partes, grupos = partesCorpo(char) end
		-- margem pequena pra não piscar quando a velocidade oscila perto de 70
		local kJog = math.max(SpeedForce and SpeedForce.escalaJogador() or 1, 0.05)   -- Speed Force: velocidade nominal
		local vel = root and (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude / kJog or 0
		veloz = vel >= CFG.VelAparecer - (veloz and 5 or 1)

		if not ativo or not root or not hum or hum.Health <= 0 or #partes == 0 then
			modoCorrendo = false
			if not escondido then
				for _, b in ipairs(bolts) do esconder(b) end
				escondido = true
			end
			return
		end
		escondido = false

		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { char }
		params.IgnoreWater = false

		local frente = root.AssemblyLinearVelocity:Dot(root.CFrame.LookVector) / kJog
		local agora = relogio
		-- folga entre ligar e desligar pra não ficar piscando entre os modos
		-- modo movimento: liga ao chegar perto de 70 (VelMistura) e desliga 5 abaixo disso
		local quer = frente > (modoCorrendo and CFG.VelMistura - 5 or CFG.VelMistura)
		if quer ~= modoCorrendo then
			modoCorrendo, tModo = quer, agora
			proxNasc = agora
			-- começo dessincronizado pra cada membro
			for _, m in ipairs(MEMBROS) do m.prox = agora + rand(0, 0.3) end
		end
		local correndo = modoCorrendo
		local rampa = math.clamp((agora - tModo) / CFG.Transicao, 0, 1)
		rampa = rampa * rampa * (3 - 2 * rampa)
		local piso = workspace:Raycast(root.Position, Vector3.new(0, -8, 0), params)

		local rapido = frente > CFG.VelAlta
		-- 0 = começo da mistura, 1 = já em 70: controla quantos raios de movimento saem
		local mistura = math.clamp((vel - CFG.VelMistura) / (CFG.VelAparecer - CFG.VelMistura), 0.15, 1)

		local vivos, porMembro = 0, {}
		for _, b in ipairs(bolts) do
			if b.vida > 0 then
				b.idade += dt
				-- raio de movimento some quando sai do modo movimento;
				-- raio parado some quando passa de VelAparecer (só movimento a partir daí)
				local deveFicar
				if b.atras then deveFicar = correndo else deveFicar = not veloz end
				if not deveFicar and not b.saindo then
					b.saindo = true
					b.fade = b.atras and CFG.FadeSaida or 0.3
					b.vida = math.min(b.vida, b.idade + rand(0, 0.3) + b.fade)
				end
				if b.idade >= b.vida or not b.p0.Parent or (b.p1 and not b.p1.Parent) then
					esconder(b)
				elseif not b.saindo then
					if not b.atras then vivos += 1 end   -- só conta os parados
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
			-- cada membro tem seu próprio relógio: podem soltar raios ao mesmo tempo
			local maximo = math.max(1, math.ceil(CFG.RaiosPorMembro * rampa * mistura))
			for _, m in ipairs(MEMBROS) do
				local lista = grupos[m.nome]
				if lista and agora >= m.prox and (porMembro[m.nome] or 0) < maximo then
					local b = livre()
					if not b then break end
					nascer(b, lista, root, true, params, rapido, m)
					if b.vida > 0 then
						b.abertura *= 0.3 + 0.7 * rampa
						-- perto da faixa de mistura saem menos raios (pausa maior)
						m.prox = agora + rand(CFG.PausaMembroMin, CFG.PausaMembroMax) * (1 + (1 - mistura) * 4)
					else
						m.prox = agora + 0.12 -- não achou superfície, tenta de novo
					end
				end
			end
		end

		-- raios parados: continuam mesmo em movimento, até passar de VelAparecer
		if not veloz and agora >= proxNasc and vivos < CFG.RaiosParado then
			local b = livre()
			if b then
				nascer(b, partes, root, false, params, false)
				proxNasc = agora + rand(0.2, CFG.PausaParado)
			end
		end

		for _, b in ipairs(bolts) do
			if b.vida > 0 then
				desenhar(b, root, agora, piso and piso.Position.Y)
			end
		end
	end))

	local function setCor(cor, nucleo)
		CFG.Cor, CFG.Nucleo = cor, nucleo
		for _, b in ipairs(bolts) do
			for s = 1, CFG.Pontos - 1 do
				b.glow[s].Color = ColorSequence.new(cor)
				b.core[s].Color = ColorSequence.new(nucleo)
			end
		end
	end
	local function cores() return CFG.Cor, CFG.Nucleo end

	return {
		setCor = setCor, cores = cores,
		setActive = function(on) ativo = on end,
		unload = function()
			for _, c in ipairs(conns) do c:Disconnect() end
			for _, b in ipairs(bolts) do
				for _, a in ipairs(b.atts) do a:Destroy() end
			end
		end,
	}
end)()

-- =========================================================
-- INTERFACE
-- =========================================================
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

-- Botões horizontais: Crouch e Flash
local ButtonsFrame = make("Frame", {
    Size = UDim2.new(0, 280, 0, 70), Position = UDim2.new(1, -290, 0, 10), BackgroundTransparency = 1,
}, MainGui)
make("UIListLayout", {
    Padding = UDim.new(0, 10), FillDirection = Enum.FillDirection.Horizontal,
    SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Right,
    VerticalAlignment = Enum.VerticalAlignment.Center,
}, ButtonsFrame)

-- =========================================================
-- SKIN DOS BOTÕES: Dark Flat 3D + borda Red Dark + animação de clique
-- =========================================================
local Skin = (function()
    local FACE_OFF, FACE_ON = Color3.fromRGB(26, 24, 28), Color3.fromRGB(58, 12, 18)
    local BORDA_OFF, BORDA_ON = Color3.fromRGB(120, 18, 28), Color3.fromRGB(235, 45, 60)
    local PROF = 6   -- altura do relevo 3D (px)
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

        -- base: é a "lateral" do botão, que dá o volume 3D
        local base = make("Frame", {
            Size = UDim2.new(1, 0, 1, 0), Position = UDim2.new(0, 0, 0, PROF),
            BackgroundColor3 = Color3.fromRGB(62, 8, 15), BorderSizePixel = 0, ZIndex = 2,
        }, button)
        round(base, 14)
        make("UIStroke", { Color = Color3.fromRGB(12, 4, 6), Thickness = 2 }, base)

        -- face: a tampa que afunda no clique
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

    -- estado ligado/desligado (atalho de teclado também anima o botão)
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

-- =========================================================
-- ÍCONES DAS HABILIDADES: desenhados só com Frames (grade 40x40)
-- =========================================================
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

    local function bloco(pai, x, y, w, h, cor, z, rot, redondo)
        local f = make("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(x / 40, 0, y / 40, 0),
            Size = UDim2.new(w / 40, 0, h / 40, 0), Rotation = rot or 0,
            BackgroundColor3 = cor, BorderSizePixel = 0, ZIndex = z,
        }, pai)
        if redondo then make("UICorner", { CornerRadius = UDim.new(1, 0) }, f) end
    end

    local desenhar = {
        L = function(pai, p)   -- linha com pontas redondas
            local dx, dy, w = p[4] - p[2], p[5] - p[3], p[6]
            bloco(pai, (p[2] + p[4]) / 2, (p[3] + p[5]) / 2, math.sqrt(dx * dx + dy * dy) + w, w,
                p[7], p[8], math.deg(math.atan2(dy, dx)), true)
        end,
        D = function(pai, p) bloco(pai, p[2], p[3], p[4], p[4], p[5], p[6], 0, true) end,
        P = function(pai, p)   -- polígono preenchido por faixas, com degradê vertical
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
        if nome == "lock" then grupos[2].Position = UDim2.new(0.5, 0, 0.4, 0) end   -- cadeado aberto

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

-- Botão do modo Flash
local flashButton = make("TextButton", {
    Size = UDim2.new(0, 55, 0, 55), BackgroundColor3 = Color3.fromRGB(35, 35, 45),
    Text = "", TextSize = 28, Font = Enum.Font.GothamBold,
    TextColor3 = Color3.new(1, 1, 1), LayoutOrder = 4,
}, ButtonsFrame)
Skin.aplicar(flashButton)
Icones.aplicar(flashButton, "flash")

-- Botão do arranque
local burstButton = make("TextButton", {
    Size = UDim2.new(0, 55, 0, 55), BackgroundColor3 = Color3.fromRGB(35, 35, 45),
    Text = "", TextSize = 28, Font = Enum.Font.GothamBold,
    TextColor3 = Color3.new(1, 1, 1),
    AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, 12),
}, crouchButton)  -- filho do botão: fica sempre logo abaixo dele
Skin.aplicar(burstButton)
Icones.aplicar(burstButton, "burst")

-- Botão da Speed Force (câmera lenta)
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

-- =========================================================
-- PAINEL DO VELOCÍMETRO
-- =========================================================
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

    -- corpo 3D: sombra/lateral + face + miolo afundado
    disco(150, UDim2.new(0, 75, 0, 81), Color3.fromRGB(62, 8, 15), 1, root)
    local face = disco(150, UDim2.new(0, 75, 0, 75), Color3.fromRGB(24, 22, 26), 2, root)
    local borda = make("UIStroke", { Color = Color3.fromRGB(120, 18, 28), Thickness = 3 }, face)
    local miolo = disco(96, UDim2.new(0.5, 0, 0.5, 0), Color3.fromRGB(14, 12, 15), 2, face)
    make("UIStroke", { Color = Color3.fromRGB(70, 12, 20), Thickness = 2 }, miolo)

    -- escala em arco de 270 graus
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

    -- ponteiro: gira em volta do centro sem cobrir o número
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

        -- borda pulsa e o número treme em velocidade extrema
        local pulso = value >= 600 and (0.5 + 0.5 * math.sin(os.clock() * 14)) or 0
        borda.Color = Color3.fromRGB(120, 18, 28):Lerp(Color3.fromRGB(255, 70, 80), pulso)
        borda.Thickness = 3 + pulso * 1.5
        numero.Rotation = value >= 600 and math.sin(os.clock() * 45) * 1.5 or 0
    end
end

-- Liga/desliga o modo Flash (animações + raios + speed painel)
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

-- =========================================================
-- ARRANQUE: pose de espera -> primeiro passo -> 250 + estrondo
-- =========================================================
function Arrancada.cancelar()
    Arrancada.armada, Arrancada.parado = false, false
    stopTrack(Arrancada.pose, 0.15)
    Arrancada.pose = nil
    updateButtonVisuals()
end

-- Bolha de distorção do BubbleModule: malha de vidro + Highlight desligado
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
            -- .rbxm binário começa com "<roblox!"; qualquer outra coisa (HTML/JSON de erro) é inválida
            local function valido(dados) return type(dados) == "string" and dados:sub(1, 8) == "<roblox!" end

            -- já está no workspace do executor? só carrega. Senão baixa uma vez e guarda.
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

-- mesmo comportamento do BubbleModule.CreateBubble
function Arrancada.bolha(cf, inicio, fim, transparencia, tempo)
    tempo = tempo / math.max(SpeedForce and SpeedForce.escalaMeus() or 1, 0.05)   -- Speed Force: o efeito dura mais
    local info = TweenInfo.new(tempo, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
    local parte, malha
    if Arrancada.molde then
        parte = Arrancada.molde:Clone()
        parte.Size = inicio
    else
        parte = make("Part", { Size = inicio }, nil)
        malha = make("SpecialMesh", {   -- a malha original mede 2x2x2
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

-- pedaços arrancados do chão, com o mesmo material e cor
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
            -- voa para trás, para cima e abrindo para os lados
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

-- anel em pé, de frente para a direção da corrida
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

    -- onda de choque ATRÁS do boneco: distorção + dois anéis em pé
    direcao = Vector3.new(direcao.X, 0, direcao.Z).Unit
    local origem = root.Position - direcao * 3.5
    local cf = CFrame.lookAt(origem, origem + direcao)

    -- bolha que fica no ponto de partida
    Arrancada.bolha(cf, Vector3.one * 4, Vector3.one * 40, 0, 0.6)

    -- segunda bolha, menor, junto da primeira (fica parada no ponto de partida)
    Arrancada.bolha(cf, Vector3.one * 5, Vector3.one * 22, 0.1, 0.55)

    Arrancada.detritos(origem, direcao)
    Arrancada.anel(cf, select(2, Raios.cores()), 2.5, 14, 0.45)
    Arrancada.anel(cf * CFrame.new(0, 0, 1.5), (Raios.cores()), 2, 19, 0.65)

    -- clarão rápido na tela
    local clarao = make("ColorCorrectionEffect", {
        Brightness = 0.45, TintColor = Color3.fromRGB(255, 230, 170),
    }, Lighting)
    TweenService:Create(clarao, TweenInfo.new(0.4 / kEf), { Brightness = 0, TintColor = Color3.new(1, 1, 1) }):Play()
    Debris:AddItem(clarao, 0.5 / kEf)

    -- soco de câmera
    fovPunch = 30   -- decai sozinho no loop da câmera (somado ao FOV dinâmico)
    Arrancada.tremorDur = SETTINGS.ShakeDuration / kEf
    Arrancada.tremorAte = os.clock() + Arrancada.tremorDur
end

-- Termina o turbo sozinho ao parar de se mover; a velocidade permanece (V continua ligado)
function Arrancada.encerrar()
    if not Arrancada.turbo then return end
    Arrancada.turbo = false
    rampRate = 0
    if SETTINGS.TurboResetaVelocidade then speedValue = SETTINGS.FlashStartSpeed end   -- por padrão mantém a velocidade (250)
    updateMovementStats(true)
    updateButtonVisuals()
end

function Arrancada.disparar(root, direcao)
    Arrancada.cancelar()
    Arrancada.turbo = true
    updateButtonVisuals()
    speedValue, rampRate = SETTINGS.BurstSpeed, 0
    updateMovementStats(true)
    -- já sai na velocidade cheia, sem aceleração
    local v = root.AssemblyLinearVelocity
    local impulso = direcao.Unit * SETTINGS.BurstSpeed * (SpeedForce and SpeedForce.escalaJogador() or 1)
    root.AssemblyLinearVelocity = Vector3.new(impulso.X, v.Y, impulso.Z)
    Arrancada.estrondo(root, direcao)
end

function Arrancada.alternar()
    if Arrancada.ocupado then return end
    -- segundo toque: desliga o turbo e o modo Flash
    if Arrancada.armada or Arrancada.turbo then
        Arrancada.ocupado = true
        Arrancada.cancelar()
        Arrancada.turbo = false
        speedValue, rampRate = baseSpeed, 0   -- volta ao normal na hora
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
    updateButtonVisuals()
end

function Arrancada.atualizar(root)
    -- depois de usar o arranque, o turbo desliga sozinho quando você para de se mover
    if Arrancada.turbo then
        if Humanoid.MoveDirection.Magnitude < 0.1 then Arrancada.encerrar() end
        return
    end
    if not Arrancada.armada then return end
    local direcao = Humanoid.MoveDirection
    if direcao.Magnitude < 0.1 then
        Arrancada.parado = true          -- precisa ficar parado antes de disparar
    elseif Arrancada.parado then
        Arrancada.disparar(root, direcao)
    end
end

burstButton.MouseButton1Click:Connect(Arrancada.alternar)

flashButton.MouseButton1Click:Connect(toggleFlashMode)
keep(UIS.InputBegan:Connect(function(input, gameProcessed)
    if not gameProcessed and input.KeyCode == Enum.KeyCode.V then toggleFlashMode() end
end))

-- =========================================================
-- SPEED FORCE: tudo em câmera lenta (só no seu cliente)
-- Técnica: o que você vê é um "replay atrasado" do mundo.
--  * personagens e objetos soltos viram clones (fantasmas) que tocam o histórico
--    gravado em velocidade reduzida; os reais ficam invisíveis só pra você
--  * partículas (TimeScale) e sons (PlaybackSpeed) ficam lentos/graves
--  * você continua em velocidade normal
-- =========================================================
SpeedForce = (function()
    local ativo, voltando = false, false
    local escala, escalaAplicada = 1, 1
    local lag = 0                         -- quanto o que você vê está atrás do tempo real (s)
    local itens, ordem = {}, {}           -- [parte real] = item | lista de itens
    local modelos = {}                    -- personagens já adotados
    local humOrig = setmetatable({}, { __mode = "k" })
    local emissores = setmetatable({}, { __mode = "k" })
    local sons = setmetatable({}, { __mode = "k" })       -- [som] = { base, ap }
    local meus = setmetatable({}, { __mode = "k" })       -- [emissor/som] = true se é SEU (segue a escala da animação)
    local reservadas = setmetatable({}, { __mode = "k" }) -- tracks de corrida: só o updateRunAnimation mexe na velocidade
    local ultSons = 0
    local ligacoes = {}
    local pasta, correcao, ligacao
    local varrendo = false
    local ultSync = 0
    local gravOrig = nil
    local animBase = setmetatable({}, { __mode = "k" })   -- [track] = { base, ap }

    -- escala de tempo do SEU personagem: um pouco mais rápido que o mundo, conforme a velocidade
    local function escalaJogador()
        if not (ativo or voltando) and escala >= 0.999 then return 1 end
        local frac = math.clamp(speedValue / SETTINGS.SFVelRef, 0, 1)
        return math.clamp(escala * (1 + SETTINGS.SFVantagem * frac), escala, 1)
    end

    -- escala da SUA animação de corrida/sons/efeitos: 1 -> SFAnimEscala, suave junto com a câmera lenta
    local function escalaAnim()
        if not (ativo or voltando) and escala >= 0.999 then return 1 end
        local k = math.clamp((1 - escala) / (1 - SETTINGS.SFEscala), 0, 1)
        return 1 - (1 - SETTINGS.SFAnimEscala) * k
    end

    -- escala dos SEUS efeitos (sons, partículas, raios, trails, arranque): 1 -> SFMeusEscala
    local function escalaMeus()
        if not (ativo or voltando) and escala >= 0.999 then return 1 end
        local k = math.clamp((1 - escala) / (1 - SETTINGS.SFEscala), 0, 1)
        return 1 - (1 - SETTINGS.SFMeusEscala) * k
    end

    -- som/partícula que pertence a você (personagem, mochila, câmera)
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

    -- ---------- fantasmas ----------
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
        if h then   -- o nome/vida flutuante seguiria o corpo real, então some durante a habilidade
            humOrig[h] = h.DisplayDistanceType
            h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
        end
        for _, d in ipairs(model:GetDescendants()) do
            if d:IsA("BasePart") then adicionar(d, novo) end
        end
    end

    -- ---------- partículas e sons ----------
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

    -- ---------- varredura inicial (em pedaços, pra não travar) ----------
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
                for _, d in ipairs(m:GetDescendants()) do   -- acessórios/ferramentas novos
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

    -- ---------- encerramento ----------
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
            pcall(function()
                game:GetService("StarterGui"):SetCore("SendNotification", {
                    Title = "⏳ Speed Force", Text = "Ative o modo Flash (V) primeiro.", Duration = 3,
                })
            end)
            return
        end
        if voltando then   -- apertou de novo na volta: retoma a câmera lenta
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
                task.defer(function()   -- espera Anchored/CFrame serem definidos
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

    -- ---------- loop ----------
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
        if gravOrig then   -- tempo mais lento => aceleração ~ escala² (queda e pulo ficam coerentes)
            local own = escalaJogador()
            Workspace.Gravity = gravOrig * own * own
        end
        if voltando then
            lag -= dt * (SETTINGS.SFRetorno - 1)      -- replay acelerado até alcançar o tempo real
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
            if not it.fim and real.Parent == nil then it.fim = agora end   -- sumiu: some no replay também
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
                -- parte nova só aparece quando o replay chega ao momento em que ela nasceu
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
                if i > 48 then   -- descarta o que já passou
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
                    if math.abs(atual - r.ap) > 1e-3 then r.base = atual end   -- outro script mudou: vira a nova base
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

    -- suas animações: multiplica a velocidade de cada track pela escala do jogador.
    -- Se outro script (Animate, tiers) muda a velocidade, essa vira a nova base.
    local function animarJogador()
        if not Animator then return end
        local own = escalaJogador()
        if own >= 0.999 and next(animBase) == nil then return end
        for _, tr in ipairs(Animator:GetPlayingAnimationTracks()) do
            if reservadas[tr] then   -- corrida: já escalada pelo updateRunAnimation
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

-- =========================================================
-- EFEITOS DE CÂMERA (vento, tremor e motion blur)
-- =========================================================
local oldBlur = Lighting:FindFirstChild("TzeMotionBlur")
if oldBlur then oldBlur:Destroy() end
local blurEffect = make("BlurEffect", { Name = "TzeMotionBlur", Size = 0 }, Lighting)

-- ParticleEmitter precisa de uma Part para aparecer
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
    if running then
        local intensity = math.min(0.045 + math.max(horizSpeed - 20, 0) * 0.0022, 0.3)
        local t = os.clock()
        cam.CFrame *= CFrame.new(math.sin(t * 28) * intensity, math.sin(t * 19) * intensity * 0.7, 0)
    end

    local flashOn = SETTINGS.Enabled and SETTINGS.FlashMode

    -- FOV dinâmico + soco do arranque (o soco decai sozinho)
    local alvoFOV = (SETTINGS.FOVDinamico and flashOn) and fovPorVelocidade(shownSpeed) or 0
    fovBonus += (alvoFOV - fovBonus) * math.min(dt * 4, 1)
    if alvoFOV == 0 and fovBonus < 0.01 then fovBonus = 0 end
    fovPunch *= math.exp(-dt * 5)
    if fovPunch < 0.01 then fovPunch = 0 end
    local totalFOV = fovBonus + fovPunch + fovSF
    if totalFOV > 0 or fovAplicado then
        cam.FieldOfView = originalFOV + totalFOV
        fovAplicado = totalFOV > 0
    end

    -- inclinação (roll) da câmera nas curvas, proporcional à velocidade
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

-- =========================================================
-- SHIFTLOCK (só o BONECO gira para onde a câmera olha; a câmera NÃO é deslocada pro lado)
-- Botão com cadeado desenhado à mão com Frames: aberto (desligado) / fechado e brilhando (ligado)
-- Tecla L liga/desliga também.
-- =========================================================
local ShiftLock = (function()
    local ligado = false
    local hum, autoRotateOriginal, mouseTravado = nil, nil, false

    -- ---------- botão ----------
    local button = make("TextButton", {
        Name = "ShiftLockButton", Size = UDim2.new(0, 55, 0, 55), BackgroundColor3 = Color3.fromRGB(35, 35, 45),
        Text = "", AutoButtonColor = false, LayoutOrder = 1,
    }, ButtonsFrame)
    Skin.aplicar(button)
    Icones.aplicar(button, "lock")

    -- ---------- aparência ligado / desligado ----------
    local function aplicarVisual()
        Skin.ligar(button, ligado)
    end

    -- ---------- lógica ----------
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

    pcall(function() RunService:UnbindFromRenderStep("FlashShiftLock") end)
    -- depois da câmera do Roblox (Camera) e do FlashCamera (Camera + 1)
    RunService:BindToRenderStep("FlashShiftLock", Enum.RenderPriority.Camera.Value + 2, function(dt)
        if not ligado then return end
        local cam = Workspace.CurrentCamera
        local char = Player.Character
        local h = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not (cam and h and root) or h.Health <= 0 then return end

        -- guarda o AutoRotate original de cada Humanoid (respawn troca de Humanoid)
        if h ~= hum then
            hum, autoRotateOriginal = h, h.AutoRotate
        end

        -- PC: trava o mouse no centro (igual shiftlock).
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
        if plano.Magnitude < 0.05 then return end   -- olhando reto pra cima/baixo: mantém a direção
        local alvo = CFrame.lookAt(Vector3.zero, plano)
        local k = SETTINGS.ShiftLockSuavidade
        local rot = alvo
        if k and k > 0 then
            rot = root.CFrame.Rotation:Lerp(alvo, 1 - math.exp(-k * dt))
        end
        root.CFrame = CFrame.new(root.Position) * rot   -- só gira; a posição e a câmera ficam onde estão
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
            pcall(function() RunService:UnbindFromRenderStep("FlashShiftLock") end)
        end,
    }
end)()

-- =========================================================
-- PAINEL DE TRAJES: cor dos raios, rastros e anéis do arranque
-- =========================================================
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
    }, ButtonsFrame:WaitForChild("ShiftLockButton"))   -- filho do Shift Lock: fica logo abaixo dele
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

    -- salva o traje no executor (se ele não tiver writefile, só não salva)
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
        for i, m in ipairs(marcas) do
            m.Color = i == n and Color3.new(1, 1, 1) or C(70, 20, 28)
            m.Thickness = i == n and 3 or 1.5
        end
        -- o raio do ícone acompanha a cor escolhida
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

-- =========================================================
-- LOOP PRINCIPAL (um único Heartbeat para tudo)
-- =========================================================
local function onHeartbeat(dt)
    if not Character or not Humanoid or Humanoid.Health <= 0 then return end
    local root = Character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local v = root.AssemblyLinearVelocity
    -- na Speed Force o corpo anda mais devagar; os números (tiers, trails, velocímetro) seguem nominais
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
    preventSliding(root)
    updateIdleStatus()
    updateRunAnimation()
    updateTrails(dt)
    updateSpeedPanel()
end

-- =========================================================
-- PERSONAGEM
-- =========================================================
local function cleanup()
    if SpeedForce then SpeedForce.forcar() end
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
    speedEquipped, rampRate, holdDirection, lastApplied = false, 0, 0, nil
    showSpeedPanel(false)
    updateButtonVisuals()
end

local function onCharacterAdded(char)
    cleanup()
    Character = char
    local hum = char:WaitForChild("Humanoid")
    local animator = hum:WaitForChild("Animator")

    -- lê a velocidade base antes de o loop principal enxergar o Humanoid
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

-- =========================================================
-- INICIALIZAÇÃO E DESLIGAMENTO
-- =========================================================
shared.FlashUnload = function()
    alive = false
    cleanup()
    disconnectAll(connections)
    Raios.unload()
    ShiftLock.desligar()
    -- devolve as animações originais (evita "herdar" as do Flash ao executar de novo)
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
    windPart:Destroy()
end

keep(RunService.Heartbeat:Connect(onHeartbeat))
keep(Player.CharacterRemoving:Connect(cleanup))
keep(Player.CharacterAdded:Connect(onCharacterAdded))
if Player.Character then task.spawn(onCharacterAdded, Player.Character) end

pcall(function()
    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = "⚡ Flash Unificado v17.3",
        Text = "Toque no ⚡ para ativar o modo Flash!",
        Duration = 5,
    })
end)
