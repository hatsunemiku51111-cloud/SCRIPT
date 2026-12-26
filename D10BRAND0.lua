local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local hum = character:WaitForChild("Humanoid")

-- ============================================================
-- ANTI FALL DAMAGE (roda junto com o script; se falhar, não quebra o resto)
-- ============================================================
task.spawn(function()
    local ok, err = pcall(function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/hatsunemiku51111-cloud/SCRIPT/refs/heads/main/antifalldamagescripts.lua"))()
    end)
    if not ok then
        warn("⚠️ Falha ao carregar o Anti Fall Damage: " .. tostring(err))
    end
end)

-- ============================================================
-- LIGHTING EXECUTOR (roda junto; se falhar, não quebra o resto)
-- ============================================================
task.spawn(function()
    local ok, err = pcall(function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/hatsunemiku51111-cloud/SCRIPT/refs/heads/main/LightingExecutor.lua"))()
    end)
    if not ok then
        warn("⚠️ Falha ao carregar o LightingExecutor: " .. tostring(err))
    end
end)

local ACCESSORY_TAG = "DioAccessory"

-- Motion Blur ao girar a câmera
local Camera = workspace.CurrentCamera
local blurEffect = Instance.new("BlurEffect")
blurEffect.Name = "TzeMotionBlur"
blurEffect.Size = 0
blurEffect.Parent = Lighting

local lastCameraCFrame = Camera.CFrame

RunService.RenderStepped:Connect(function(dt)
    if not Camera then return end
    local currentCFrame = Camera.CFrame
    local rotDiff = lastCameraCFrame.Rotation:Inverse() * currentCFrame.Rotation
    local _, yaw, _ = rotDiff:ToEulerAnglesYXZ()
    local turnSpeed = math.abs(yaw) / dt
    if turnSpeed > 3.5 then
        blurEffect.Size = math.clamp(turnSpeed * 1.2, 0, 9)
    else
        blurEffect.Size = math.max(blurEffect.Size - 45 * dt, 0)
    end
    lastCameraCFrame = currentCFrame
end)

local STAND_OFFSET = Vector3.new(-3, 1.4, 2.5)
local isTimeStopped = false
local isStandActive = false
local isAttacking = false
local currentStand = nil
local frozenParts = {}
local frozenKnives = {} -- Lista de facas congeladas
local mudaComboCount = 0
local comboDisplay = nil
local comboTweens = {}
local lastKillConfirmTime = 0
local KILL_CONFIRM_COOLDOWN = 1

-- ============================================================
-- ============================================================

local COLORS = {
    Yellow      = Color3.fromRGB(255, 215, 0),
    Gold        = Color3.fromRGB(255, 235, 100),
    Purple      = Color3.fromRGB(170, 0, 255),
    DeepPurple  = Color3.fromRGB(100, 0, 180),
    Black       = Color3.fromRGB(10, 10, 15),
    DarkGray    = Color3.fromRGB(25, 25, 35),
    BloodRed    = Color3.fromRGB(180, 0, 20),
    White       = Color3.fromRGB(255, 255, 255),
    Green       = Color3.fromRGB(0, 255, 100),  
}

local ASSETS = {
	TS_START_SFX = "rbxassetid://7514417921",
	TS_END_SFX = "rbxassetid://97139043906890",
	MUDA_SOUND = "rbxassetid://616593932",
	KNIFE_HIT_SOUND = "rbxassetid://743521337",
	ROAD_ROLLER_MESH = "rbxassetid://123055050240257",
	ROAD_ROLLER_TEXTURE = "rbxassetid://70977204379919",
	ROAD_ROLLER_DA = "124648495201789",
	ROAD_ROLLER_SPAWN_SFX = "rbxassetid://6273171415",
	ROAD_ROLLER_IMPACT_SFX1 = "rbxassetid://122293342039104",
	ROAD_ROLLER_IMPACT_SFX2 = "rbxassetid://138680390593747",
	KNIFE_THROW_DIO_SFX = "rbxassetid://4415007771", 
KNIFE_THROW_STAND_SFX = "rbxassetid://118093612783120"
}

-- ==================== FINISHER VARIABLES ====================
local FINISHER_HEALTH_THRESHOLD = 25
local FINISHER_DURATION = 1.5

local isFinisherActive = false
local finisherConnection = nil
local noclipFinisherConn = nil
local finisherTargetRoot = nil

-- ==================== TOUCH FLING (burst de velocidade, tecnica do XJ_Fling) ====================
-- Substitui o NaN Fling (patched). Tudo num so table para nao gastar locals do chunk.
-- Valores de POWER_MULT vem do XJ_Fling.txt do usuario; os marcados "nao calibrado" sao palpites.
local FF = {
	POWER_MULT = 20000000000,

	-- true: o root vai ao alvo so entre o Heartbeat e o RenderStepped e volta antes de desenhar.
	--       NAO verificado que o servidor recebe essa posicao.
	-- false: o corpo realmente fica no alvo durante o finisher (posicao replicada, tela pula).
	RESTORE_POSITION_EACH_FRAME = true,

	-- Fling so funcionava andando. Hipotese (nao verificada): parado, o root dorme e o burst
	-- nao e enviado. KEEP_AWAKE devolve velocidade minima e faz tremor minusculo de posicao.
	KEEP_AWAKE = true,
	AWAKE_SPEED_THRESHOLD = 1,   -- studs/s, nao calibrado
	WAKE_VELOCITY_Y = 0.1,       -- mesmo valor do "acordar" do codigo antigo do usuario
	WAKE_JITTER = 0.02,          -- studs, nao calibrado

	-- A camera segue um anchor invisivel que recebe a posicao "de casa" do root a cada frame:
	-- acompanha o corpo andando livre e ignora o pulo ate o alvo. O corpo (soldado ao root por
	-- Motor6D) continua indo e voltando; so a camera ignora.
	DECOUPLE_CAMERA = true,

	DEBUG = false,

	-- estado
	session = 0,
	bursts = 0,
	char = nil,
	root = nil,
	returnCFrame = nil,
	cameraAnchor = nil,
	origCameraSubject = nil,
	origCameraType = nil,
}

local endFinisher

local function startFinisher(targetRoot)
	if isFinisherActive or not targetRoot or not targetRoot.Parent then return end

	local myRoot = character and character:FindFirstChild("HumanoidRootPart")
	if not myRoot or not hum or hum.Health <= 0 then return end

	isFinisherActive = true
	finisherTargetRoot = targetRoot

	FF.session += 1
	local session = FF.session
	FF.bursts = 0
	FF.char = character
	FF.root = myRoot
	FF.returnCFrame = myRoot.CFrame

	if FF.DEBUG then
		print(string.format("[FINISHER] inicio alvo=%s distancia=%.1f restaura_posicao=%s",
			tostring(targetRoot.Parent and targetRoot.Parent.Name),
			(targetRoot.Position - myRoot.Position).Magnitude,
			tostring(FF.RESTORE_POSITION_EACH_FRAME)))
	end

	-- CAMERA: anchor invisivel que segue a posicao "de casa" do root
	if FF.DECOUPLE_CAMERA then
		local cam = workspace.CurrentCamera
		if cam then
			FF.origCameraSubject = cam.CameraSubject
			FF.origCameraType = cam.CameraType

			local anchor = Instance.new("Part")
			anchor.Name = "FinisherCameraAnchor"
			anchor.Size = Vector3.new(1, 1, 1)
			anchor.Transparency = 1
			anchor.CanCollide = false
			anchor.Anchored = true
			anchor.CFrame = myRoot.CFrame
			anchor.Parent = workspace
			FF.cameraAnchor = anchor

			cam.CameraType = Enum.CameraType.Custom
			cam.CameraSubject = anchor
		end
	end

	-- NOCLIP NO SEU PERSONAGEM (atravessa tudo) e no alvo (igual ao codigo anterior)
	noclipFinisherConn = RunService.Stepped:Connect(function()
		if not character or not character.Parent then return end
		for _, part in ipairs(character:GetDescendants()) do
			if part:IsA("BasePart") then
				part.CanCollide = false
			end
		end
		if finisherTargetRoot and finisherTargetRoot.Parent then
			for _, part in ipairs(finisherTargetRoot.Parent:GetDescendants()) do
				if part:IsA("BasePart") then
					part.CanCollide = false
				end
			end
		end
	end)

	-- BURST: o root vai ate o alvo, envia velocidade enorme e a velocidade real volta depois do RenderStepped
	local startTime = os.clock()
	local burstIndex = 0
	local con
	con = RunService.Heartbeat:Connect(function()
		if finisherConnection ~= con then
			con:Disconnect()
			return
		end

		local tRoot = finisherTargetRoot
		if os.clock() - startTime > FINISHER_DURATION
			or not myRoot.Parent
			or hum.Health <= 0
			or FF.char ~= character
			or not tRoot or not tRoot.Parent then
			endFinisher()
			return
		end

		local homeCFrame = myRoot.CFrame
		if FF.cameraAnchor then
			FF.cameraAnchor.CFrame = homeCFrame
		end
		local vel    = myRoot.AssemblyLinearVelocity
		local angVel = myRoot.AssemblyAngularVelocity

		burstIndex += 1
		FF.bursts += 1
		local sign = burstIndex % 2 == 0 and 1 or -1
		local P = FF.POWER_MULT

		myRoot.CFrame = tRoot.CFrame
		myRoot.AssemblyLinearVelocity  = Vector3.new(P * sign, P, P * -sign)
		myRoot.AssemblyAngularVelocity = Vector3.new(P * -sign, P * sign, P)

		RunService.RenderStepped:Wait()

		if finisherConnection ~= con or not myRoot.Parent then return end

		local standingStill = FF.KEEP_AWAKE and vel.Magnitude < FF.AWAKE_SPEED_THRESHOLD
		myRoot.AssemblyLinearVelocity  = standingStill and Vector3.new(0, FF.WAKE_VELOCITY_Y, 0) or vel
		myRoot.AssemblyAngularVelocity = angVel
		if FF.RESTORE_POSITION_EACH_FRAME then
			local jitter = standingStill and FF.WAKE_JITTER * sign or 0
			myRoot.CFrame = homeCFrame * CFrame.new(jitter, 0, 0)
		end
	end)
	finisherConnection = con

	-- Limpeza apos a duracao (o session evita que um timer antigo encerre um finisher novo)
	task.delay(FINISHER_DURATION, function()
		if isFinisherActive and FF.session == session then
			endFinisher()
		end
	end)
end

function endFinisher()
	if FF.DEBUG and isFinisherActive then
		print("[FINISHER] fim | bursts enviados:", FF.bursts)
	end

	if finisherConnection then
		finisherConnection:Disconnect()
		finisherConnection = nil
	end
	if noclipFinisherConn then
		noclipFinisherConn:Disconnect()
		noclipFinisherConn = nil
	end

	isFinisherActive = false

	-- Camera de volta ao normal
	if FF.cameraAnchor then
		local cam = workspace.CurrentCamera
		if cam then
			pcall(function()
				cam.CameraSubject = FF.origCameraSubject
				if FF.origCameraType then
					cam.CameraType = FF.origCameraType
				end
			end)
		end
		FF.cameraAnchor:Destroy()
		FF.cameraAnchor = nil
		FF.origCameraSubject = nil
		FF.origCameraType = nil
	end

	local myRoot, returnCFrame = FF.root, FF.returnCFrame
	local sameCharacter = FF.char ~= nil and FF.char == character
	FF.char, FF.root, FF.returnCFrame = nil, nil, nil

	-- Se o corpo ficou de verdade no alvo, volta para a posicao original e zera a velocidade.
	-- No outro modo o jogador continua livre e nada e mexido.
	if myRoot and returnCFrame and sameCharacter and myRoot.Parent
		and not FF.RESTORE_POSITION_EACH_FRAME then
		pcall(function()
			myRoot.AssemblyLinearVelocity  = Vector3.zero
			myRoot.AssemblyAngularVelocity = Vector3.zero
			myRoot.CFrame = returnCFrame
		end)
	end

	-- Restaura colisao do seu personagem
	if character and character.Parent then
		for _, part in ipairs(character:GetDescendants()) do
			if part:IsA("BasePart") then
				part.CanCollide = true
			end
		end
	end

	-- Restaura colisao do alvo
	if finisherTargetRoot and finisherTargetRoot.Parent then
		for _, part in ipairs(finisherTargetRoot.Parent:GetDescendants()) do
			if part:IsA("BasePart") then
				part.CanCollide = true
			end
		end
	end

	finisherTargetRoot = nil
end

do
	local old = player.PlayerGui:FindFirstChild("DioStandUniversal")
	if old then old:Destroy() end
end

local screenGui = Instance.new("ScreenGui", player.PlayerGui)
screenGui.Name = "DioStandUniversal"
screenGui.ResetOnSpawn = false
screenGui.DisplayOrder = 999

local function showComboCounter()
	for _, tween in ipairs(comboTweens) do
		if tween then tween:Cancel() end
	end
	comboTweens = {}
	
	if comboDisplay then
		comboDisplay:Destroy()
	end
	
	comboDisplay = Instance.new("TextLabel")
	comboDisplay.Name = "MudaComboHUD"
	comboDisplay.Size = UDim2.new(0, 60, 0, 25)
	comboDisplay.Position = UDim2.new(0.5, 90, 1, -186)
	comboDisplay.AnchorPoint = Vector2.new(0.5, 1)
	comboDisplay.BackgroundTransparency = 1
	comboDisplay.Text = "x" .. mudaComboCount
	comboDisplay.TextColor3 = Color3.fromRGB(255, 215, 0)
	comboDisplay.TextStrokeTransparency = 0
	comboDisplay.TextStrokeColor3 = Color3.fromRGB(180, 0, 0)
	comboDisplay.Font = Enum.Font.Bangers
	comboDisplay.TextSize = 20
	comboDisplay.ZIndex = 100
	comboDisplay.Parent = screenGui
	
	comboDisplay.TextTransparency = 1
	local tweenIn = TweenService:Create(comboDisplay, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		TextTransparency = 0,
		TextSize = 26
	})
	tweenIn:Play()
	table.insert(comboTweens, tweenIn)
	
	task.delay(0.15, function()
		if comboDisplay and comboDisplay.Parent then
			local tweenBack = TweenService:Create(comboDisplay, TweenInfo.new(0.15), {
				TextSize = 20
			})
			tweenBack:Play()
		end
	end)
	
	task.delay(1.5, function()
		if comboDisplay and comboDisplay.Parent then
			local tweenOut = TweenService:Create(comboDisplay, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				TextTransparency = 1
			})
			tweenOut:Play()
			tweenOut.Completed:Connect(function()
				if comboDisplay and comboDisplay.Parent then
					comboDisplay:Destroy()
					comboDisplay = nil
				end
			end)
		end
	end)
end

local function cameraShake(duration, intensity)
	if not hum then return end
	local start = tick()
	local connection
	connection = RunService.RenderStepped:Connect(function()
		local elapsed = tick() - start
		if elapsed < duration then
			local currentIntensity = intensity * (1 - (elapsed / duration))
			local rx = (math.random() - 0.5) * currentIntensity
			local ry = (math.random() - 0.5) * currentIntensity
			local rz = (math.random() - 0.5) * currentIntensity
			hum.CameraOffset = Vector3.new(rx, ry, rz)
		else
			hum.CameraOffset = Vector3.new(0, 0, 0)
			connection:Disconnect()
		end
	end)
end

local function cinematicZoom(duration, targetFOV)
	local camera = workspace.CurrentCamera
	if not camera then return end
	
	local originalFOV = camera.FieldOfView
	
	TweenService:Create(camera, TweenInfo.new(duration * 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		FieldOfView = targetFOV
	}):Play()
	
	task.delay(duration * 0.6, function()
		TweenService:Create(camera, TweenInfo.new(duration * 0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			FieldOfView = originalFOV
		}):Play()
	end)
end

-- ============================================================
-- 🎬 CINE — VFX cinematográficos DESENHADOS À MÃO (Parts Neon + Frames de GUI).
-- Sem ParticleEmitter, sem Attachment, sem Trail/Beam e sem texturas de estrela.
-- Tudo dentro de UMA tabela (CINE) pra gastar só 1 local do chunk (limite 200).
-- Os efeitos 3D ficam na pasta workspace.CineFX (nome está em TimeFreeze.IgnoreNames,
-- então o congelamento do Time Stop nunca mexe neles).
-- Valores de tempo/tamanho/intensidade: NÃO calibrados no jogo, ajuste aqui.
-- ============================================================
local CINE = {
    Gold     = Color3.fromRGB(255, 214, 60),
    GoldHot  = Color3.fromRGB(255, 244, 170),
    GoldDeep = Color3.fromRGB(255, 160, 20),
    Folder   = nil,

    -- liga/desliga cada efeito
    Enabled = {
        Shockwave    = true,   -- ideia 2
        FrozenDust   = true,   -- ideia 3
        BarrageCam   = true,   -- ideia 4
        ImpactFrames = true,   -- ideia 7
    },

    -- 2) ONDA DE CHOQUE do Time Stop
    Shock = {
        HoldTime     = 0.10,   -- "freeze" da câmera (segundos) no instante do corte
        GroundRadius = 95,     -- raio final do anel no chão (studs)
        GroundTime   = 1.15,
        WallRadius   = 60,     -- raio final do anel vertical virado pra câmera
        WallTime     = 0.85,
        RingAlpha    = 0.55,   -- transparência inicial dos anéis (0 = sólido, 1 = invisível)
        BloomPeak    = 1.4,    -- brilho (Bloom) no pico da onda
        GlowTime     = 1.4,    -- luz dourada no chão
        DialRadius   = 24,     -- relógio no chão (raio, studs)
        DialSpin     = 1.0,    -- tempo até os ponteiros pararem (s)
        DialAlpha    = 0.4,    -- transparência do relógio
        FlashAlpha   = 0.5,    -- transparência inicial do flash de tela (0 = branco total)
    },
    -- Som: ClockStopId = ID do SEU som de relógio parando (nil = não toca).
    -- Layer = reaproveita um som que o script já usa, uma oitava abaixo + reverb (grave).
    -- Não inventei nenhum asset id de relógio: cole o seu em ClockStopId.
    Sound = {
        ClockStopId = nil,
        ClockVolume = 2,
        Layer       = true,
        LayerId     = ASSETS.TS_START_SFX,
        LayerVolume = 1.5,
        LayerOctave = 0.5,     -- PitchShiftSoundEffect aceita 0.5 a 2
    },

    -- 3) POEIRA/FAÍSCAS CONGELADAS (peças Neon minúsculas)
    Dust = {
        BurstCount    = 70,     -- sobem junto da onda de choque e "travam" no ar
        AmbientCount  = 45,     -- já nascem paradas ao redor (mais longe)
        AmbientRadius = 48,
        ShardRatio    = 0.35,   -- fração que é lasca fina (resto é cubinho)
        BurstDecay    = 4.5,    -- quão rápido a explosão desacelera até "congelar"
        ReleaseTime   = 0.8,    -- quando o tempo volta: tempo até sumir
    },

    -- 4) CÂMERA DA BARRAGEM
    Barrage = {
        CreepFOV    = 5,        -- graus que o FOV fecha aos poucos durante os socos
        PulseEvery  = 3,        -- pulsa a cada N socos (TickInterval = 0.065s)
        PulseAmp    = 2.2,      -- graus de "chute" no FOV por pulso
        PulseDecay  = 16,       -- quão rápido o pulso some (1/s)
        EaseOut     = 0.10,     -- volta do FOV ao normal antes do soco final
        FinalPause  = 0.08,     -- pausa no impacto final ANTES do knockback
        SlowWindow  = 0.40,     -- duração do slow-mo depois da pausa
        SlowScale   = 0.18,     -- velocidade durante o slow-mo (1 = normal)
    },

    -- 7) IMPACT FRAMES (preto/branco invertido)
    Impact = {
        FrameA   = 0.05,        -- fundo branco + linhas pretas (segundos)
        FrameB   = 0.05,        -- fundo preto + linhas brancas
        Lines    = 46,
        BWFade   = 0.25,        -- dessaturação que desfaz depois
    },
}

-- ---------- utilidades ----------
function CINE.folder()
    if not CINE.Folder or not CINE.Folder.Parent then
        local f = Instance.new("Folder")
        f.Name = "CineFX"
        f.Parent = workspace
        CINE.Folder = f
    end
    return CINE.Folder
end

function CINE.newPart(size, color, transparency, shape, round)
    local p = Instance.new("Part")
    p.Anchored = true
    p.CanCollide = false
    p.CanQuery = false
    p.CanTouch = false
    p.CastShadow = false
    p.Material = Enum.Material.Neon
    if shape then p.Shape = shape end
    p.Size = size
    p.Color = color
    p.Transparency = transparency or 0
    if round then
        local m = Instance.new("SpecialMesh")
        m.MeshType = Enum.MeshType.Sphere
        m.Parent = p
    end
    p.Parent = CINE.folder()
    return p
end

function CINE.groundPoint(pos)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.RespectCanCollide = true
    local ex = { CINE.folder() }
    if character then table.insert(ex, character) end
    if currentStand then table.insert(ex, currentStand) end
    params.FilterDescendantsInstances = ex
    local hit = workspace:Raycast(pos + Vector3.new(0, 2, 0), Vector3.new(0, -60, 0), params)
    return hit and hit.Position or nil
end

function CINE.feetPos(root)
    local g = CINE.groundPoint(root.Position)
    if g then return g + Vector3.new(0, 0.1, 0) end
    local hip = (hum and hum.HipHeight) or 2
    return root.Position - Vector3.new(0, hip + root.Size.Y / 2, 0)
end

function CINE.randUnit(rng)
    local v = Vector3.new(rng:NextNumber(-1, 1), rng:NextNumber(-1, 1), rng:NextNumber(-1, 1))
    if v.Magnitude < 0.05 then return Vector3.new(0, 1, 0) end
    return v.Unit
end

-- Flash de tela inteira
function CINE.flash(color, startTransparency, dur)
    local pg = player:FindFirstChildOfClass("PlayerGui")
    if not pg then return end
    local g = Instance.new("ScreenGui")
    g.Name = "CineFlash"
    g.IgnoreGuiInset = true
    g.ResetOnSpawn = false
    g.DisplayOrder = 490
    local f = Instance.new("Frame")
    f.Size = UDim2.fromScale(1, 1)
    f.BackgroundColor3 = color
    f.BackgroundTransparency = startTransparency
    f.BorderSizePixel = 0
    f.Parent = g
    g.Parent = pg
    TweenService:Create(f, TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 }):Play()
    Debris:AddItem(g, dur + 0.15)
end

-- "Freeze" curto da câmera (hit-stop visual). O mundo não pausa; a câmera fica travada.
function CINE.cameraHold(dur)
    local cam = workspace.CurrentCamera
    if not cam or CINE._hold then return end
    CINE._hold = true
    local prevType = cam.CameraType
    local cf = cam.CFrame
    cam.CameraType = Enum.CameraType.Scriptable
    cam.CFrame = cf
    task.delay(dur, function()
        if cam and cam.Parent then cam.CameraType = prevType end
        CINE._hold = false
    end)
end

-- Anel feito de segmentos Neon ARREDONDADOS (elipsoides que se sobrepõem), com brilho em camadas.
-- O eixo Y do CFrame `cf` é a normal do anel.
-- o: duration, thickness (largura radial), height, color, segs, startTransparency,
--    jag (0..1: borda irregular/energia), wave (studs: ondulação do raio), spin (rad/s),
--    dash (período do tracejado em segmentos) + run (segmentos seguidos visíveis), glow (true: halo suave em volta do núcleo)
-- A expansão usa ease-out exponencial: explode rápido e desacelera.
function CINE.ring(cf, r0, r1, o)
    o = o or {}
    local segs = o.segs or 64
    local dur = o.duration or 0.9
    local thick = o.thickness or 0.8
    local height = o.height or 0.25
    local color = o.color or CINE.Gold
    local tr0 = o.startTransparency or 0.05
    local jag = o.jag or 0
    local wave = o.wave or 0
    local spin = o.spin or 0
    local dash = o.dash                 -- período do tracejado (em segmentos)
    local run = o.run or math.max(1, (dash or 2) // 2) -- quantos segmentos seguidos ficam visíveis em cada traço
    local arcMul = 3                    -- sobreposição: com 3x o anel vira uma faixa lisa, sem "contas" ovais
    local layers = o.glow and { { 1, 1 }, { 2.6, 0.28 } } or { { 1, 1 } }
    local rng = Random.new()
    local items = {}
    for i = 1, segs do
        if (not dash) or ((i - 1) % dash) < run then
            local n, ph = rng:NextNumber(0, 1), rng:NextNumber(0, math.pi * 2)
            for _, L in ipairs(layers) do
                items[#items + 1] = {
                    part = CINE.newPart(Vector3.new(thick * L[1], height, 1), color, 1, nil, true),
                    ang = (i / segs) * 2 * math.pi, n = n, ph = ph, wm = L[1], al = L[2],
                }
            end
        end
    end
    local norm = 1 - 2 ^ (-10)
    local t0 = os.clock()
    local conn
    conn = RunService.RenderStepped:Connect(function()
        local t = os.clock() - t0
        local a = t / dur
        if a >= 1 then
            conn:Disconnect()
            for _, it in ipairs(items) do it.part:Destroy() end
            return
        end
        local e = (1 - 2 ^ (-10 * a)) / norm
        local r = r0 + (r1 - r0) * e
        local arc = math.max(2 * math.pi * r / segs * arcMul, 0.05)
        local thk0 = thick * (1 - a * 0.65)
        local trBase = tr0 + (1 - tr0) * (a ^ 2.2)
        local sp = spin * t
        for _, it in ipairs(items) do
            local m = 1
            local flick = 0
            if jag > 0 then
                m = 1 + jag * (it.n * 2 - 1) * (0.6 + 0.4 * math.sin(t * 18 + it.ph))
                flick = jag * 0.12 * math.sin(t * 40 + it.ph)
            end
            local off = 0
            if wave > 0 then off = wave * math.sin(it.ang * 7 + t * 9) end
            it.part.Size = Vector3.new(
                math.max(thk0 * m * it.wm, 0.05),
                height * (1 + jag * it.n) * (1 + (it.wm - 1) * 0.35),
                arc)
            it.part.CFrame = cf * CFrame.Angles(0, -(it.ang + sp), 0) * CFrame.new(r + off, 0, 0)
            local trv = math.clamp(trBase + flick, 0, 1)
            -- as peças se sobrepõem ~arcMul vezes: compensa pra opacidade final ficar a pedida
            it.part.Transparency = (1 - (1 - trv) * it.al) ^ (1 / arcMul)
        end
    end)
end

-- Pulso de Bloom (faz o Neon "brilhar" suave) e luz dourada no chão
function CINE.bloomPulse(peak, dur)
    local b = Instance.new("BloomEffect")
    b.Name = "CineBloom"
    b.Intensity = 0
    b.Size = 36
    b.Threshold = 0.85
    b.Parent = Lighting
    TweenService:Create(b, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Intensity = peak }):Play()
    task.delay(0.12, function()
        if b.Parent then
            TweenService:Create(b, TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Intensity = 0 }):Play()
        end
    end)
    Debris:AddItem(b, dur + 0.4)
end

function CINE.groundGlow(pos, dur)
    local lp = CINE.newPart(Vector3.new(0.5, 0.5, 0.5), CINE.Gold, 1)
    lp.CFrame = CFrame.new(pos + Vector3.new(0, 4, 0))
    local l = Instance.new("PointLight")
    l.Color = CINE.Gold
    l.Range = 60
    l.Brightness = 6
    l.Parent = lp
    TweenService:Create(l, TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Brightness = 0 }):Play()
    Debris:AddItem(lp, dur + 0.2)
end

-- Faixas de velocidade que disparam do centro pelo chão
function CINE.groundStreaks(cf, count, maxR, life)
    local rng = Random.new()
    local list = {}
    for i = 1, count do
        local len = rng:NextNumber(5, 13)
        list[i] = {
            part = CINE.newPart(Vector3.new(len, 0.15, rng:NextNumber(0.2, 0.5)), (i % 3 == 0) and CINE.GoldHot or CINE.Gold, 1, nil, true),
            ang = rng:NextNumber(0, math.pi * 2),
            len = len,
            r0 = rng:NextNumber(2, 8),
            reach = maxR * rng:NextNumber(0.55, 1),
            delay = rng:NextNumber(0, 0.15),
            life = life * rng:NextNumber(0.7, 1),
        }
    end
    local t0 = os.clock()
    local conn
    conn = RunService.RenderStepped:Connect(function()
        local t = os.clock() - t0
        local alive = false
        for _, s in ipairs(list) do
            local tau = t - s.delay
            if tau < s.life then alive = true end
            if tau >= 0 and tau < s.life then
                local a = tau / s.life
                local r = s.r0 + (s.reach - s.r0) * (1 - 2 ^ (-8 * a))
                s.part.CFrame = cf * CFrame.Angles(0, -s.ang, 0) * CFrame.new(r + s.len / 2, 0, 0)
                s.part.Transparency = 0.2 + 0.8 * (a ^ 1.5)
            else
                s.part.Transparency = 1
            end
        end
        if not alive then
            conn:Disconnect()
            for _, s in ipairs(list) do s.part:Destroy() end
        end
    end)
end

-- Relógio no chão: 60 marcas + ponteiros que giram rápido e FREIAM (o tempo parando).
-- No instante em que param, uma onda extra sai do mostrador e o relógio pulsa.
function CINE.clockDial(cf)
    local S = CINE.Shock
    local R = S.DialRadius
    local H = 0.2
    local items = {}
    for i = 0, 59 do
        local hour = (i % 5 == 0)
        local L = hour and 3.4 or 1.4
        local W = hour and 0.8 or 0.3
        items[#items + 1] = {
            part = CINE.newPart(Vector3.new(L, H, W), hour and CINE.GoldHot or CINE.Gold, 1),
            ang = (i / 60) * 2 * math.pi, L = L, w = W, hand = false,
        }
    end
    items[#items + 1] = { part = CINE.newPart(Vector3.new(R * 0.86, H, 0.6), CINE.GoldHot, 1), L = R * 0.86, w = 0.6, hand = true, turns = 3.5 }
    items[#items + 1] = { part = CINE.newPart(Vector3.new(R * 0.55, H, 0.95), CINE.Gold, 1), L = R * 0.55, w = 0.95, hand = true, turns = 3.5 / 12 }

    local spinT = S.DialSpin
    local fadeAt = spinT + 0.7
    local total = spinT + 1.3
    local baseTr = S.DialAlpha
    local stopped = false
    local t0 = os.clock()
    local conn
    conn = RunService.RenderStepped:Connect(function()
        local t = os.clock() - t0
        if t >= total then
            conn:Disconnect()
            for _, it in ipairs(items) do it.part:Destroy() end
            return
        end
        if not stopped and t >= spinT then
            stopped = true
            CINE.ring(cf, R * 0.9, R * 1.8, { duration = 0.7, thickness = 1.0, height = 0.2, color = CINE.GoldHot, segs = 96, startTransparency = 0.3, jag = 0.3 })
        end
        local ap = math.clamp(t / 0.3, 0, 1)
        local sc = 0.55 + 0.45 * (1 - (1 - ap) ^ 3)
        local tr = 1 - (1 - baseTr) * math.clamp(t / 0.25, 0, 1)
        if t > spinT then
            tr = math.max(tr - 0.3 * math.clamp(1 - (t - spinT) / 0.35, 0, 1), 0.05)
        end
        if t > fadeAt then
            tr = tr + (1 - tr) * math.clamp((t - fadeAt) / (total - fadeAt), 0, 1)
        end
        for _, it in ipairs(items) do
            if it.hand then
                local u = math.clamp(t / spinT, 0, 1)
                local ang = it.turns * 2 * math.pi * (1 - (1 - u) ^ 4)
                local len = it.L * sc
                it.part.Size = Vector3.new(len, H, it.w)
                it.part.CFrame = cf * CFrame.Angles(0, -ang, 0) * CFrame.new(len / 2, 0, 0)
            else
                it.part.CFrame = cf * CFrame.Angles(0, -it.ang, 0) * CFrame.new(R * sc - it.L / 2, 0, 0)
            end
            it.part.Transparency = tr
        end
    end)
end

-- Som grave (camada) a partir de um asset que o script já usa
function CINE.deepSound(id, octave, volume)
    local s = Instance.new("Sound")
    s.SoundId = id
    s.Volume = volume
    local ps = Instance.new("PitchShiftSoundEffect")
    ps.Octave = octave
    ps.Parent = s
    local rv = Instance.new("ReverbSoundEffect")
    rv.DecayTime = 2.5
    rv.Density = 1
    rv.Diffusion = 1
    rv.DryLevel = 0
    rv.WetLevel = -6
    rv.Parent = s
    s.Parent = CINE.folder()
    s:Play()
    Debris:AddItem(s, 8)
end

-- ============================================================
-- 3) POEIRA / FAÍSCAS CONGELADAS
-- ============================================================
function CINE.dustStop(instant)
    local d = CINE._dust
    if not d then return end
    if instant then
        if d.conn then d.conn:Disconnect() end
        for _, e in ipairs(d.list) do e.part:Destroy() end
        CINE._dust = nil
    else
        d.releaseAt = d.releaseAt or os.clock()
    end
end

function CINE.dustStart(root)
    if not CINE.Enabled.FrozenDust then return end
    CINE.dustStop(true)
    local D = CINE.Dust
    local rng = Random.new()
    local center = root.Position
    local palette = { CINE.Gold, CINE.GoldHot, CINE.GoldDeep, Color3.fromRGB(255, 255, 255) }
    local list = {}

    for i = 1, D.BurstCount + D.AmbientCount do
        local burst = i <= D.BurstCount
        local part
        if rng:NextNumber() < D.ShardRatio then
            part = CINE.newPart(Vector3.new(0.1, 0.1, rng:NextNumber(0.5, 1.4)), palette[rng:NextInteger(1, #palette)], 1, nil, true)
        else
            local s = rng:NextNumber(0.1, 0.34)
            part = CINE.newPart(Vector3.new(s, s, s), palette[rng:NextInteger(1, #palette)], 1, nil, true)
        end
        local u = CINE.randUnit(rng)
        local e = {
            part = part,
            drift = CINE.randUnit(rng) * rng:NextNumber(0.03, 0.16),
            axis = CINE.randUnit(rng),
            rot0 = rng:NextNumber(0, math.pi * 2),
            spin = rng:NextNumber(-0.35, 0.35),
            phase = rng:NextNumber(0, math.pi * 2),
            freq = rng:NextNumber(2, 6),
        }
        if burst then
            e.p0 = center + Vector3.new(0, 0.5, 0) + u * rng:NextNumber(1.5, 3.5)
            e.vb = u * rng:NextNumber(35, 75)
            e.delay = 0
        else
            local ang = rng:NextNumber(0, math.pi * 2)
            local dist = rng:NextNumber(10, D.AmbientRadius)
            e.p0 = center + Vector3.new(math.cos(ang) * dist, rng:NextNumber(-1.5, 16), math.sin(ang) * dist)
            e.vb = Vector3.new(0, 0, 0)
            e.delay = rng:NextNumber(0.1, 0.9)
        end
        e.last = e.p0
        list[#list + 1] = e
    end

    local d = { list = list, t0 = os.clock(), releaseAt = nil }
    CINE._dust = d
    local k = D.BurstDecay

    d.conn = RunService.RenderStepped:Connect(function()
        local now = os.clock()
        local t = now - d.t0
        if d.releaseAt then
            local rt = now - d.releaseAt
            if rt >= D.ReleaseTime then
                d.conn:Disconnect()
                for _, e in ipairs(list) do e.part:Destroy() end
                if CINE._dust == d then CINE._dust = nil end
                return
            end
            for _, e in ipairs(list) do
                if not e.vr then
                    local away = e.last - center
                    local dir = away.Magnitude > 0.5 and away.Unit or Vector3.new(0, 1, 0)
                    e.vr = (dir + Vector3.new(0, 0.7, 0)).Unit * rng:NextNumber(8, 24)
                    e.pr = e.last
                end
                local pos = e.pr + e.vr * rt * (1 + 2.5 * rt)
                e.part.CFrame = CFrame.new(pos) * CFrame.fromAxisAngle(e.axis, e.rot0 + e.spin * t)
                e.part.Transparency = 1 - (1 - rt / D.ReleaseTime) * 0.9
            end
            return
        end
        for _, e in ipairs(list) do
            local tt = math.max(t - e.delay, 0)
            local pos = e.p0 + e.vb * ((1 - math.exp(-k * tt)) / k) + e.drift * tt
            e.last = pos
            e.part.CFrame = CFrame.new(pos) * CFrame.fromAxisAngle(e.axis, e.rot0 + e.spin * t)
            local fade = math.clamp(tt / 0.15, 0, 1)
            local tw = 0.5 + 0.5 * math.sin(t * e.freq + e.phase)
            e.part.Transparency = 1 - fade * (0.55 + 0.45 * tw)
        end
    end)
end

-- ============================================================
-- 2) ONDA DE CHOQUE (+ freeze de 0.1s + som grave) e liga a poeira congelada
-- ============================================================
function CINE.timeStopStart(root)
    if not root or not root.Parent then return end
    local S = CINE.Shock
    if CINE.Enabled.Shockwave then
        local feet = CINE.feetPos(root)
        local chest = root.Position

        CINE.cameraHold(S.HoldTime)
        CINE.flash(CINE.GoldHot, S.FlashAlpha, 0.35)

        local gcf = CFrame.new(feet)
        CINE.bloomPulse(S.BloomPeak, 1.4)
        CINE.groundGlow(feet, S.GlowTime)
        -- onda principal (borda irregular e ondulada, com halo) + 3 ecos mais finos atrás
        CINE.ring(gcf, 2, S.GroundRadius, { duration = S.GroundTime, thickness = 2.6, height = 0.3, color = CINE.GoldHot, segs = 72, startTransparency = S.RingAlpha, jag = 0.5, wave = 1.2, glow = true })
        local echoes = { { 0.08, 0.82, CINE.GoldHot }, { 0.17, 0.66, CINE.Gold }, { 0.28, 0.5, CINE.GoldDeep } }
        for _, ec in ipairs(echoes) do
            task.delay(ec[1], function()
                CINE.ring(gcf, 2, S.GroundRadius * ec[2], { duration = S.GroundTime * 0.9, thickness = 0.9, height = 0.2, color = ec[3], segs = 56, startTransparency = math.min(S.RingAlpha + 0.15, 0.9), wave = 0.8 })
            end)
        end
        CINE.groundStreaks(gcf, 34, S.GroundRadius * 0.8, 0.9)

        local cam = workspace.CurrentCamera
        local look = cam and cam.CFrame.LookVector or root.CFrame.LookVector
        local face = CFrame.lookAt(chest, chest + look) * CFrame.Angles(-math.pi / 2, 0, 0) -- eixo Y do anel = direção da câmera
        -- parede virada pra câmera: anel tracejado girando (com halo) + anel interno girando ao contrário
        CINE.ring(face, 1, S.WallRadius, { duration = S.WallTime, thickness = 1.3, height = 0.25, color = CINE.Gold, segs = 72, dash = 9, run = 5, spin = 1.6, startTransparency = S.RingAlpha, glow = true })
        CINE.ring(face, 1, S.WallRadius * 0.72, { duration = S.WallTime * 0.9, thickness = 0.7, height = 0.2, color = CINE.GoldHot, segs = 56, spin = -2.4, jag = 0.4, startTransparency = math.min(S.RingAlpha + 0.1, 0.9) })


        local snd = CINE.Sound
        if snd.ClockStopId then
            local s = Instance.new("Sound")
            s.SoundId = snd.ClockStopId
            s.Volume = snd.ClockVolume
            s.Parent = CINE.folder()
            s:Play()
            Debris:AddItem(s, 8)
        end
        if snd.Layer and snd.LayerId then
            CINE.deepSound(snd.LayerId, snd.LayerOctave, snd.LayerVolume)
        end
    end
    CINE.dustStart(root)
end

function CINE.timeStopEnd()
    CINE.dustStop(false)
end

-- ============================================================
-- 4) CÂMERA DA BARRAGEM: FOV fecha devagar + pulsa no ritmo dos socos
-- ============================================================
function CINE.barrageCamStart(totalTime)
    if not CINE.Enabled.BarrageCam then return nil end
    local cam = workspace.CurrentCamera
    if not cam then return nil end
    local C = CINE.Barrage
    local base = cam.FieldOfView
    local t0 = os.clock()
    local pulses = {}
    local ctl = { stopAt = nil, dead = false }

    local conn
    conn = RunService.RenderStepped:Connect(function()
        if ctl.dead then return end
        local now = os.clock()
        local prog = math.clamp((now - t0) / math.max(totalTime, 0.1), 0, 1)
        local fov = base - C.CreepFOV * prog
        local kick = 0
        for i = #pulses, 1, -1 do
            local age = now - pulses[i].t
            if age > 0.4 then
                table.remove(pulses, i)
            else
                kick += pulses[i].amp * math.exp(-age * C.PulseDecay)
            end
        end
        fov -= math.min(kick, C.PulseAmp * 2)
        if ctl.stopAt then
            local a = math.clamp((now - ctl.stopAt) / C.EaseOut, 0, 1)
            fov = fov + (base - fov) * a
            if a >= 1 then
                ctl.dead = true
                conn:Disconnect()
            end
        end
        cam.FieldOfView = fov
    end)

    ctl.hit = function(i)
        if ctl.stopAt or ctl.dead then return end
        if i % C.PulseEvery == 0 then
            pulses[#pulses + 1] = { t = os.clock(), amp = C.PulseAmp * (0.75 + 0.5 * math.random()) }
        end
    end
    -- começa a devolver o FOV ao normal (suave) — usar antes do soco final
    ctl.stop = function()
        if not ctl.stopAt then ctl.stopAt = os.clock() end
    end
    -- encerra já e deixa o FOV exatamente no valor original (idempotente)
    ctl.finish = function()
        if ctl.dead then return end
        ctl.dead = true
        conn:Disconnect()
        cam.FieldOfView = base
    end
    return ctl
end

-- Reduz a velocidade das animações tocando (hit-stop e slow-mo). Só mexe em tracks com
-- Speed > 0, então o que o Time Stop já congelou (Speed 0) nunca é tocado, e só restaura
-- se ninguém mais alterou a velocidade desde então.
function CINE.slowmo(models, pause, window, scale)
    local list = {}
    for _, m in ipairs(models) do
        if m and m.Parent then
            for _, d in ipairs(m:GetDescendants()) do
                if d:IsA("Animator") then
                    for _, tr in ipairs(d:GetPlayingAnimationTracks()) do
                        if tr.Speed > 0.001 then
                            list[#list + 1] = { track = tr, base = tr.Speed, set = 0 }
                        end
                    end
                end
            end
        end
    end
    for _, e in ipairs(list) do
        pcall(function() e.track:AdjustSpeed(0) end)
    end
    task.delay(pause, function()
        for _, e in ipairs(list) do
            pcall(function()
                if e.track.IsPlaying and math.abs(e.track.Speed) < 0.001 then
                    e.set = e.base * scale
                    e.track:AdjustSpeed(e.set)
                end
            end)
        end
    end)
    task.delay(pause + window, function()
        for _, e in ipairs(list) do
            pcall(function()
                if e.track.IsPlaying and math.abs(e.track.Speed - e.set) < 0.001 then
                    e.track:AdjustSpeed(e.base)
                end
            end)
        end
    end)
end

-- Knockback em câmera lenta: começa devagar e acelera até a velocidade cheia
function CINE.rampKnockback(vel, rot, fullV, fullW)
    local C = CINE.Barrage
    local t0 = os.clock()
    vel.VectorVelocity = fullV * C.SlowScale
    rot.AngularVelocity = fullW * C.SlowScale
    local conn
    conn = RunService.Heartbeat:Connect(function()
        if not vel.Parent then
            conn:Disconnect()
            return
        end
        local a = (os.clock() - t0) / C.SlowWindow
        if a >= 1 then
            vel.VectorVelocity = fullV
            rot.AngularVelocity = fullW
            conn:Disconnect()
            return
        end
        local k = C.SlowScale + (1 - C.SlowScale) * a * a
        vel.VectorVelocity = fullV * k
        rot.AngularVelocity = fullW * k
    end)
end

-- ============================================================
-- 7) IMPACT FRAMES: fundo branco + linhas pretas, depois fundo preto + linhas brancas
-- ============================================================
function CINE.impactFrames(worldPos)
    if not CINE.Enabled.ImpactFrames then return end
    local pg = player:FindFirstChildOfClass("PlayerGui")
    local cam = workspace.CurrentCamera
    if not pg or not cam then return end
    local I = CINE.Impact
    local vp = cam.ViewportSize
    local cx, cy = vp.X / 2, vp.Y / 2
    local sp = cam:WorldToViewportPoint(worldPos)
    if sp.Z > 0 then cx, cy = sp.X, sp.Y end
    local diag = math.sqrt(vp.X * vp.X + vp.Y * vp.Y)
    local rng = Random.new()

    local g = Instance.new("ScreenGui")
    g.Name = "CineImpact"
    g.IgnoreGuiInset = true
    g.ResetOnSpawn = false
    g.DisplayOrder = 600

    local bg = Instance.new("Frame")
    bg.Size = UDim2.fromScale(1, 1)
    bg.BorderSizePixel = 0
    bg.BackgroundColor3 = Color3.new(1, 1, 1)
    bg.Parent = g

    local marks = {}
    local function addLine(angDeg, inner, len, width)
        local rad = math.rad(angDeg)
        local dir = Vector2.new(math.cos(rad), math.sin(rad))
        local mid = Vector2.new(cx, cy) + dir * (inner + len / 2)
        local f = Instance.new("Frame")
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        f.Position = UDim2.fromOffset(mid.X, mid.Y)
        f.Size = UDim2.fromOffset(len, width)
        f.Rotation = angDeg
        f.BorderSizePixel = 0
        f.BackgroundColor3 = Color3.new(0, 0, 0)
        f.Parent = bg
        marks[#marks + 1] = f
    end
    for i = 1, I.Lines do
        local ang = (i / I.Lines) * 360 + rng:NextNumber(-3, 3)
        addLine(ang, rng:NextNumber(0.04, 0.12) * diag, rng:NextNumber(0.3, 0.95) * diag, rng:NextNumber(2, 9))
    end
    for i = 1, 14 do -- linhas grossas e curtas perto do centro (explosão)
        local ang = (i / 14) * 360 + rng:NextNumber(-8, 8)
        addLine(ang, rng:NextNumber(0.02, 0.05) * diag, rng:NextNumber(0.08, 0.22) * diag, rng:NextNumber(12, 26))
    end
    local core = Instance.new("Frame")
    core.AnchorPoint = Vector2.new(0.5, 0.5)
    core.Position = UDim2.fromOffset(cx, cy)
    local cs = 0.07 * diag
    core.Size = UDim2.fromOffset(cs, cs)
    core.BorderSizePixel = 0
    core.BackgroundColor3 = Color3.new(0, 0, 0)
    local cc = Instance.new("UICorner")
    cc.CornerRadius = UDim.new(0.5, 0)
    cc.Parent = core
    core.Parent = bg
    marks[#marks + 1] = core

    g.Parent = pg

    -- dessaturação rápida do mundo logo depois (ColorCorrection próprio, não mexe no TS_Effect)
    local bw = Instance.new("ColorCorrectionEffect")
    bw.Name = "CineBW"
    bw.Saturation = -1
    bw.Contrast = 0.5
    bw.Parent = Lighting

    local function waitSecs(s)
        local t = os.clock()
        repeat RunService.RenderStepped:Wait() until os.clock() - t >= s
    end
    waitSecs(I.FrameA)
    bg.BackgroundColor3 = Color3.new(0, 0, 0)
    for _, f in ipairs(marks) do f.BackgroundColor3 = Color3.new(1, 1, 1) end
    waitSecs(I.FrameB)
    g:Destroy()
    TweenService:Create(bw, TweenInfo.new(I.BWFade, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Saturation = 0, Contrast = 0 }):Play()
    Debris:AddItem(bw, I.BWFade + 0.1)
end

-- Soco final: hit-stop (FinalPause) ANTES do knockback + slow-mo das animações (sem impact frames).
-- Esta função BLOQUEIA por FinalPause segundos.
function CINE.finalImpact(targetRoot, models)
    local C = CINE.Barrage
    CINE.slowmo(models, C.FinalPause, C.SlowWindow, C.SlowScale)
    task.wait(C.FinalPause)
end

local COOLDOWNS = {Barragem = 3.5, Knife = 1, TimeStop = 10, RoadRoller = 15}
local lastUsed = {Barragem = 0, Knife = 0, TimeStop = 0, RoadRoller = 0}

local function showSpeechBubble(imageId, side, duration, customHead)
	if not customHead then
		if not character or not character:FindFirstChild("Head") then return end
		customHead = character.Head
	end
	local head = customHead
	if not head or not head.Parent then return end

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "JojoSpeechBubble"
	billboard.Adornee = head
	billboard.Size = UDim2.new(3.5, 0, 3.5, 0)
	billboard.StudsOffset = Vector3.new(side == "right" and 1.8 or -1.8, 1.5, 0)
	billboard.AlwaysOnTop = true
	billboard.LightInfluence = 0
	billboard.MaxDistance = 100
	billboard.Parent = head

	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Name = "BubbleImage"
	imageLabel.BackgroundTransparency = 1
	imageLabel.Image = "rbxassetid://" .. imageId
	imageLabel.ImageTransparency = 1
	
	imageLabel.Size = UDim2.new(0.2, 0, 0.2, 0)
	imageLabel.Position = UDim2.new(0.5, 0, 0.5, 0)
	imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	
	imageLabel.Parent = billboard

	local tweenInfoIn = TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	local tweenIn = TweenService:Create(imageLabel, tweenInfoIn, {
		Size = UDim2.new(1, 0, 1, 0),
		ImageTransparency = 0
	})
	tweenIn:Play()

	task.delay(duration, function()
		if billboard and billboard.Parent then
			local tweenInfoOut = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			local tweenOut = TweenService:Create(imageLabel, tweenInfoOut, {
				Size = UDim2.new(0.2, 0, 0.2, 0),
				ImageTransparency = 1
			})
			
			tweenOut:Play()
			tweenOut.Completed:Connect(function(playbackState)
				if playbackState == Enum.PlaybackState.Completed then
					if billboard and billboard.Parent then
						billboard:Destroy()
					end
				end
			end)
		end
	end)
end

-- ============================================================
-- HUD THE WORLD: hotbar de 5 slots (mesmo layout do King Crimson), tema DIO
-- Tudo dentro de HUD (limite de 200 locals do chunk)
-- ============================================================
local HUD = {
	GOLD = Color3.fromRGB(255, 204, 51),
	GREEN = Color3.fromRGB(46, 170, 92),
	PURPLE = Color3.fromRGB(150, 60, 220),
	SIZE = 74, GAP = 82, COUNT = 5,
	veils = {},
}

do
	local bar = Instance.new("Frame")
	bar.Name, bar.BackgroundTransparency = "Hotbar", 1
	bar.Size = UDim2.fromOffset(HUD.GAP * HUD.COUNT, HUD.SIZE)
	bar.AnchorPoint = Vector2.new(0.5, 1)
	bar.Position = UDim2.new(0.5, 0, 1, -98)
	bar.Parent = screenGui
	HUD.bar = bar

	local fit = Instance.new("UIScale", bar)
	local function refit()
		local v = screenGui.AbsoluteSize
		if v.X > 0 and v.Y > 0 then
			fit.Scale = math.clamp(math.min(v.X / 760, v.Y / 480), 0.65, 1.25)
		end
	end
	screenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(refit)
	refit()
end

function HUD.label(parent, text, size, pos, textSize, color, z)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency, l.ZIndex = 1, z
	l.Size, l.Position = size, pos
	l.Font, l.Text, l.TextColor3 = Enum.Font.Bangers, text, color
	l.TextScaled, l.TextWrapped = true, true
	l.TextStrokeTransparency, l.TextStrokeColor3 = 0, Color3.new(0, 0, 0)
	Instance.new("UITextSizeConstraint", l).MaxTextSize = textSize
	l.Parent = parent
	return l
end

function HUD.slot(name, slot, text, glyph, accent)
	local btn = Instance.new("TextButton")
	btn.Name = name
	btn.Size = UDim2.fromOffset(HUD.SIZE, HUD.SIZE)
	btn.AnchorPoint = Vector2.new(0.5, 0.5)
	btn.Position = UDim2.new(0.5, (slot - (HUD.COUNT + 1) / 2) * HUD.GAP, 0.5, 0)
	btn.BackgroundColor3 = Color3.new(1, 1, 1)
	btn.AutoButtonColor = false
	btn.Text, btn.TextTransparency = text, 1
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

	local grad = Instance.new("UIGradient", btn)
	grad.Rotation = 90
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(92, 70, 8)),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(28, 22, 10)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 26, 16)),
	})

	local stroke = Instance.new("UIStroke", btn)
	stroke.Color, stroke.Thickness = accent or HUD.GOLD, 3
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

	HUD.label(btn, glyph, UDim2.fromScale(0.84, 0.5), UDim2.fromScale(0.08, 0.15), 30, HUD.GOLD, 2)

	-- moldura interna verde e coracao (o emblema do DIO)
	local inner = Instance.new("Frame")
	inner.Name, inner.BackgroundTransparency, inner.ZIndex = "Inner", 1, 4
	inner.Size, inner.Position = UDim2.new(1, -8, 1, -8), UDim2.fromOffset(4, 4)
	Instance.new("UICorner", inner).CornerRadius = UDim.new(0, 4)
	local innerStroke = Instance.new("UIStroke", inner)
	innerStroke.Color, innerStroke.Thickness, innerStroke.Transparency = HUD.GREEN, 1, 0.35
	inner.Parent = btn
	HUD.label(btn, "\u{2665}", UDim2.fromOffset(16, 16), UDim2.new(1, -19, 0, 3), 16, HUD.GREEN, 6)
	HUD.label(btn, tostring(slot), UDim2.fromOffset(16, 18), UDim2.fromOffset(4, 1), 17, HUD.GOLD, 6)

	local lbl = HUD.label(btn, text, UDim2.fromScale(0.92, 0.3), UDim2.fromScale(0.04, 0.68), 16, Color3.new(1, 1, 1), 6)
	lbl.Name = "Lbl"
	btn:GetPropertyChangedSignal("Text"):Connect(function() lbl.Text = btn.Text end)

	Instance.new("UIScale", btn).Name = "Press"
	btn.Parent = HUD.bar
	return btn, stroke
end

function HUD.pop(btn, from)
	local sc = btn:FindFirstChild("Press")
	sc.Scale = from
	TweenService:Create(sc, TweenInfo.new(0.25, Enum.EasingStyle.Back), {Scale = 1}):Play()
end

function HUD.show(btn, on)
	btn.Visible = on
	if on then HUD.pop(btn, 0.3) end
end

function HUD.press(btn, isLocked)
	btn.InputBegan:Connect(function(input)
		local kind = input.UserInputType
		if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch then return end
		if isLocked and isLocked() then
			btn.Rotation = -7
			TweenService:Create(btn, TweenInfo.new(0.3, Enum.EasingStyle.Elastic), {Rotation = 0}):Play()
			return
		end
		HUD.pop(btn, 0.82)
	end)
end

-- veu de cooldown descendo + contagem no meio do slot
function HUD.cooldown(btn, duration)
	local old = HUD.veils[btn]
	if old then old:Destroy() end

	local holder = Instance.new("Frame")
	holder.Name, holder.BackgroundTransparency, holder.ZIndex = "Veil", 1, 5
	holder.Size = UDim2.fromScale(1, 1)
	holder.Parent = btn
	HUD.veils[btn] = holder

	local f = Instance.new("Frame")
	f.BorderSizePixel, f.ZIndex = 0, 5
	f.BackgroundColor3, f.BackgroundTransparency = HUD.GOLD, 0.6
	f.AnchorPoint, f.Position, f.Size = Vector2.new(0, 1), UDim2.fromScale(0, 1), UDim2.fromScale(1, 1)
	f.Parent = holder
	TweenService:Create(f, TweenInfo.new(duration, Enum.EasingStyle.Linear), {Size = UDim2.fromScale(1, 0)}):Play()

	local count = HUD.label(holder, "", UDim2.fromScale(0.8, 0.44), UDim2.fromScale(0.1, 0.2), 28, Color3.new(1, 1, 1), 7)
	task.spawn(function()
		local finish = os.clock() + duration
		while holder.Parent and os.clock() < finish do
			count.Text = string.format("%.1f", finish - os.clock())
			task.wait(0.1)
		end
		holder:Destroy()
		if HUD.veils[btn] == holder then
			HUD.veils[btn] = nil
			if btn.Parent then HUD.pop(btn, 1.15) end
		end
	end)
end

local activateBtn, actStroke = HUD.slot("ActivateBtn", 1, "Show", "世界")
local barragemBtn, barragemStroke = HUD.slot("BarragemBtn", 2, "Muda", "無駄")
local knifeBtn, knifeStroke = HUD.slot("KnifeBtn", 3, "Knife", "ナイフ")
local tsBtn, tsStroke = HUD.slot("TimeStopBtn", 4, "Za Warudo", "時")
local roadBtn, roadStroke = HUD.slot("RoadRollerBtn", 5, "Roller", "ロード", HUD.PURPLE)

barragemBtn.Visible = false
roadBtn.Visible = false

-- ゴゴゴ flutuando sobre a hotbar enquanto o Stand esta ativo
do
	local marks = {}
	for i = 1, 3 do
		local m = HUD.label(HUD.bar, "ゴ", UDim2.fromOffset(34, 34), UDim2.fromOffset((i - 1) * 27, -30 - i * 8), 20 + i * 4, HUD.PURPLE, 2)
		m.Rotation, m.Visible = -16 + i * 6, false
		marks[i] = m
		TweenService:Create(m, TweenInfo.new(0.55, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true, i * 0.15), {
			Position = m.Position - UDim2.fromOffset(0, 7),
		}):Play()
	end
	activateBtn:GetPropertyChangedSignal("Text"):Connect(function()
		for _, m in ipairs(marks) do m.Visible = activateBtn.Text == "Rest" end
	end)
end

-- ============================================================
-- 🦴 STAND POSE — SISTEMA DE ANIMAÇÃO PROCEDURAL (portado do TheHand)
-- Anima as juntas do Stand (Motor6D ou AnimationConstraint) pelo C0, com
-- interpolação Hermite/Catmull-Rom, reaplicada em 3 pontos do frame, com
-- re-scan automático das juntas e parada dos tracks do Animator.
-- Ângulos em graus no eixo da peça-pai:
--   braço/perna X+ = para frente | tronco/cabeça X- = inclina pra frente
--   Y+ = gira para a esquerda    | braço direito Z+ = abre pro lado (esquerdo: Z-)
--   cotovelo X+ = dobra          | joelho X- = dobra
-- ============================================================
local V3d = Vector3.new
local ZERO3 = V3d()

local SP_KEYS = { "waist", "neck", "rsh", "rel", "rwr", "lsh", "lel", "lwr", "rh", "rk", "ra", "lh", "lk", "la" }

local STAND_POSE = {
    FadeIn     = 0.05,  -- tempo para entrar na pose
    FadeOut    = 0.14,  -- tempo para sair da pose
    Intensity  = 1.0,   -- multiplicador geral dos ângulos
    KillTracks = true,  -- para os tracks do Animator do Stand enquanto a pose roda
}

local function spSmooth(a) return a * a * (3 - 2 * a) end

-- Tangente de Catmull-Rom (não uniforme)
local function spTangent(frames, i, key)
    local f = frames[i]
    if f.hold or i == 1 or i == #frames then return nil end
    local p, n = frames[i - 1], frames[i + 1]
    local dt = n.t - p.t
    if key == "crouch" then
        return ((n.crouch or 0) - (p.crouch or 0)) / dt
    end
    return ((n[key] or ZERO3) - (p[key] or ZERO3)) / dt
end

-- Avalia uma lista de keyframes no tempo t (spline Hermite)
local function spEvalFrames(frames, t)
    local last = frames[#frames]
    local pose = { crouch = 0 }
    if t >= last.t then
        pose.crouch = last.crouch or 0
        for _, k in ipairs(SP_KEYS) do pose[k] = last[k] or ZERO3 end
        return pose
    end
    local ia = 1
    for i = 1, #frames - 1 do
        if t >= frames[i].t and t < frames[i + 1].t then ia = i break end
    end
    local a, b = frames[ia], frames[ia + 1]
    local dt = b.t - a.t
    local s = (t - a.t) / dt
    local s2, s3 = s * s, s * s * s
    local h00, h10, h01, h11 = 2 * s3 - 3 * s2 + 1, s3 - 2 * s2 + s, -2 * s3 + 3 * s2, s3 - s2

    local m0 = spTangent(frames, ia, "crouch") or 0
    local m1 = spTangent(frames, ia + 1, "crouch") or 0
    pose.crouch = h00 * (a.crouch or 0) + h10 * dt * m0 + h01 * (b.crouch or 0) + h11 * dt * m1

    for _, k in ipairs(SP_KEYS) do
        local t0 = spTangent(frames, ia, k) or ZERO3
        local t1 = spTangent(frames, ia + 1, k) or ZERO3
        pose[k] = (a[k] or ZERO3) * h00 + t0 * (h10 * dt) + (b[k] or ZERO3) * h01 + t1 * (h11 * dt)
    end
    return pose
end

local function spLerpPose(a, b, w)
    local o = { crouch = (a.crouch or 0) + ((b.crouch or 0) - (a.crouch or 0)) * w }
    for _, k in ipairs(SP_KEYS) do
        o[k] = (a[k] or ZERO3):Lerp(b[k] or ZERO3, w)
    end
    return o
end

-- ===================== CORREÇÃO DE RIG: junções agnósticas ======================
-- Rigs novos (AnimationConstraint) não têm Part0/Part1/C0: usam Attachment0/Attachment1.
local function spParts(m)
    if m:IsA("AnimationConstraint") then
        local a0, a1 = m.Attachment0, m.Attachment1
        return a0 and a0.Parent, a1 and a1.Parent
    end
    return m.Part0, m.Part1
end

local function spValid(m)
    if not m.Parent then return false end
    local p0, p1 = spParts(m)
    return p0 ~= nil and p1 ~= nil
end

local function spGetC0(m)
    if m:IsA("AnimationConstraint") then
        local a = m.Attachment0
        return a and a.CFrame or CFrame.new()
    end
    return m.C0
end

local function spSetC0(m, cf)
    if m:IsA("AnimationConstraint") then
        local a = m.Attachment0
        if a then a.CFrame = cf end
    else
        m.C0 = cf
    end
end

local SP_KIN = setmetatable({}, { __mode = "k" })      -- IsKinematic original
local SP_BASE_C0 = setmetatable({}, { __mode = "k" })  -- C0 original (guardado UMA vez)

local function spJoints(ch)
    local map = {
        root  = { "LowerTorso" },
        waist = { "UpperTorso" },
        neck  = { "Head" },
        rsh = { "RightUpperArm", "Right Arm" },
        rel = { "RightLowerArm" },
        rwr = { "RightHand" },
        lsh = { "LeftUpperArm", "Left Arm" },
        lel = { "LeftLowerArm" },
        lwr = { "LeftHand" },
        rh = { "RightUpperLeg", "Right Leg" },
        rk = { "RightLowerLeg" },
        ra = { "RightFoot" },
        lh = { "LeftUpperLeg", "Left Leg" },
        lk = { "LeftLowerLeg" },
        la = { "LeftFoot" },
    }
    local J = {}
    for _, d in ipairs(ch:GetDescendants()) do
        if d:IsA("JointInstance") or d:IsA("AnimationConstraint") then
            local p0, p1 = spParts(d)
            if p0 and p1 then
                for key, names in pairs(map) do
                    if not J[key] then
                        for _, n in ipairs(names) do
                            if p1.Name == n then J[key] = d end
                        end
                    end
                end
                -- R6: o RootJoint liga HumanoidRootPart -> Torso
                if not J.root and p0.Name == "HumanoidRootPart" and p1.Name == "Torso" then
                    J.root = d
                end
            end
        end
    end
    -- AnimationConstraint: modo cinemático (move a peça direto, sem depender de física)
    for _, m in pairs(J) do
        if m:IsA("AnimationConstraint") and SP_KIN[m] == nil then
            pcall(function()
                SP_KIN[m] = m.IsKinematic
                m.IsKinematic = true
            end)
        end
    end
    return J
end

-- Conserta o rig do Stand: PrimaryPart, Humanoid, Animator, juntas ligadas e peças sem colisão/massa
local function spFixRig(model)
    if not model then return end
    local sHum = model:FindFirstChildOfClass("Humanoid")
    local sRoot = model:FindFirstChild("HumanoidRootPart")
    if sRoot and model.PrimaryPart ~= sRoot then
        pcall(function() model.PrimaryPart = sRoot end)
    end
    if sHum then
        sHum.PlatformStand = true
        sHum.AutoRotate = false
        sHum.HipHeight = 0
        pcall(function() sHum.BreakJointsOnDeath = false end)
        pcall(function() sHum.RequiresNeck = false end)
        if not sHum:FindFirstChildOfClass("Animator") then
            local an = Instance.new("Animator")
            an.Parent = sHum
        end
    end
    for _, d in ipairs(model:GetDescendants()) do
        if d:IsA("JointInstance") then
            pcall(function() d.Enabled = true end)
        elseif d:IsA("BasePart") then
            d.CanCollide = false
            d.CanQuery = false
            d.CanTouch = false
            d.Massless = true
        end
    end
end

-- ===================== MOTOR DA POSE ======================
local StandPose = { J = nil, char = nil, t0 = 0, w = 0, fading = false, fadeTime = 0.3, bound = false,
                    evalFn = nil, lastClock = 0, lastScan = 0, conns = nil,
                    isPlayer = false, muted = nil }
local SP_BIND = "DioStandPose"

local function spApply(m, rotDeg, offset, w)
    local base = SP_BASE_C0[m]
    if not base then
        base = spGetC0(m)
        SP_BASE_C0[m] = base
    end
    local c0 = base - base.Position
    local A = CFrame.Angles(math.rad(rotDeg.X), math.rad(rotDeg.Y), math.rad(rotDeg.Z))
    if offset then A = CFrame.new(offset) * A end
    local T = c0:Inverse() * A * c0
    spSetC0(m, base * CFrame.new():Lerp(T, w))
end

local function spDisconnect()
    if StandPose.conns then
        for _, c in ipairs(StandPose.conns) do
            pcall(function() c:Disconnect() end)
        end
        StandPose.conns = nil
    end
end

-- Devolve o peso das animações do boneco que foram silenciadas durante a pose
local function spRestoreMuted(fade)
    local m = StandPose.muted
    StandPose.muted = nil
    if not m then return end
    for tr, w in pairs(m) do
        if w > 0.01 then
            pcall(function()
                if tr.IsPlaying then tr:AdjustWeight(w, fade or 0.15) end
            end)
        end
    end
end

function StandPose.reset()
    if StandPose.J then
        for _, m in pairs(StandPose.J) do
            if m.Parent then
                local base = SP_BASE_C0[m]
                if base then spSetC0(m, base) end
                if m:IsA("Motor6D") or m:IsA("AnimationConstraint") then m.Transform = CFrame.new() end
                if m:IsA("AnimationConstraint") and SP_KIN[m] ~= nil then
                    local k = SP_KIN[m]
                    SP_KIN[m] = nil
                    pcall(function() m.IsKinematic = k end)
                end
            end
        end
    end
    StandPose.J, StandPose.char = nil, nil
end

function StandPose.stopNow()
    if StandPose.bound then
        pcall(function() RunService:UnbindFromRenderStep(SP_BIND) end)
        StandPose.bound = false
    end
    spDisconnect()
    StandPose.reset()
    spRestoreMuted(0.15)
    StandPose.isPlayer = false
    StandPose.fading = false
    StandPose.w = 0
end

function StandPose.stop(fade)
    if not StandPose.bound then return end
    StandPose.fading = true
    StandPose.fadeTime = math.max(fade or STAND_POSE.FadeOut, 0.01)
    spRestoreMuted(StandPose.fadeTime)
end

-- Um passo da pose (roda até 3x por frame; tempo/peso baseados em os.clock, então é seguro)
local function spStep(isMain)
    if not StandPose.bound then return end

    local char = StandPose.char
    if not char or not char.Parent then
        StandPose.stopNow()
        return
    end

    local now = os.clock()
    local dt = math.clamp(now - StandPose.lastClock, 0, 0.1)
    StandPose.lastClock = now

    local rate = StandPose.fading and (1 / StandPose.fadeTime) or (1 / math.max(STAND_POSE.FadeIn, 0.01))
    local goal = StandPose.fading and 0 or 1
    StandPose.w = StandPose.w + math.clamp(goal - StandPose.w, -rate * dt, rate * dt)
    if StandPose.fading and StandPose.w <= 0.001 then
        StandPose.stopNow()
        return
    end

    -- Animator do Stand brigando com a pose: para qualquer track enquanto ela roda
    if isMain and not StandPose.fading then
        local sh = char:FindFirstChildOfClass("Humanoid")
        local an = sh and sh:FindFirstChildOfClass("Animator")
        if an then
            if StandPose.isPlayer then
                -- Boneco: NÃO para as animações (o Animate/idle não reinicia sozinho);
                -- só zera o peso delas durante a pose e devolve no final.
                StandPose.muted = StandPose.muted or {}
                for _, tr in ipairs(an:GetPlayingAnimationTracks()) do
                    if StandPose.muted[tr] == nil then StandPose.muted[tr] = tr.WeightTarget end
                    pcall(function() tr:AdjustWeight(0, 0) end)
                end
            elseif STAND_POSE.KillTracks then
                for _, tr in ipairs(an:GetPlayingAnimationTracks()) do
                    pcall(function() tr:Stop(0) end)
                end
            end
        end
    end

    -- O jogo trocou/removeu alguma junta? Re-escaneia (no máx. 1x a cada 0.2s)
    local J = StandPose.J
    local broken = false
    for _, m in pairs(J) do
        if not spValid(m) then broken = true break end
    end
    if broken and now - StandPose.lastScan > 0.2 then
        StandPose.lastScan = now
        J = spJoints(char)
        StandPose.J = J
    end

    local ok, pose = pcall(StandPose.evalFn, now - StandPose.t0)
    if not ok or not pose then
        warn("[StandPose] erro no avaliador: " .. tostring(pose))
        StandPose.stopNow()
        return
    end

    local w = spSmooth(math.clamp(StandPose.w, 0, 1))
    local mul = STAND_POSE.Intensity

    for key, m in pairs(J) do
        if spValid(m) and key ~= "root" then
            local r = pose[key]
            if r then spApply(m, r * mul, nil, w) end
        end
    end

    -- agachada (e, no R6, a inclinação do tronco) pelo RootJoint
    local root = J.root
    if root and root.Parent then
        local rot = J.waist and V3d() or ((pose.waist or ZERO3) * mul)
        spApply(root, rot, V3d(0, -(pose.crouch or 0) * mul, 0), w)
    end
end

-- evalFn(t) -> tabela de pose (waist, neck, rsh, ... , crouch). Retorna true se iniciou.
function StandPose.start(char, evalFn, opts)
    StandPose.stopNow()
    if not char or not evalFn then return false end
    StandPose.isPlayer = (opts and opts.player) == true
    -- spFixRig mexe em CanCollide/PlatformStand/Massless: SÓ no Stand, nunca no boneco
    if not StandPose.isPlayer then spFixRig(char) end
    local J = spJoints(char)

    if not (J.root or J.waist or J.rsh) then
        warn("[StandPose] nenhuma junta encontrada no Stand (rig diferente?)")
        return false
    end

    StandPose.J, StandPose.char = J, char
    StandPose.evalFn = evalFn
    StandPose.t0 = os.clock()
    StandPose.lastClock = StandPose.t0
    StandPose.lastScan = 0
    StandPose.w = 0
    StandPose.fading = false
    StandPose.bound = true

    -- 3 pontos do frame: o ÚLTIMO a escrever antes do render é quem aparece na tela
    RunService:BindToRenderStep(SP_BIND, Enum.RenderPriority.Last.Value, function() spStep(true) end)
    StandPose.conns = {
        RunService.Stepped:Connect(function() spStep(false) end),
        RunService.Heartbeat:Connect(function() spStep(false) end),
    }
    return true
end

-- ============================================================
-- ⭐ POSE DO BARRAGE "MUDA MUDA" (The World) — procedural
-- Socos alternados em altíssima velocidade, tronco girando junto com cada soco,
-- alturas/aberturas aleatórias (determinísticas), postura baixa e firme.
-- ============================================================
local SP_BARRAGE = { Period = 0.13 }   -- segundos por soco de cada braço (os braços alternam)

local function spHash(n)
    local x = math.sin(n * 127.1 + 311.7) * 43758.5453
    return x - math.floor(x)
end

-- 0..1..0 : sai MUITO rápido, volta suave
local function spPunch(c)
    if c < 0.28 then
        local a = c / 0.28
        return 1 - (1 - a) ^ 3
    end
    return 1 - spSmooth((c - 0.28) / 0.72)
end

-- tornozelo compensa quadril+joelho para o pé ficar reto
local function spAnkle(h, k) return V3d(-(h.X + k.X), 0, 0) end

local function spBarragePose(t)
    local P = SP_BARRAGE.Period
    local amp = spSmooth(math.clamp(t / 0.16, 0, 1))
    local cR, cL = t / P, t / P + 0.5
    local iR, iL = math.floor(cR), math.floor(cL)
    local pR, pL = spPunch(cR - iR) * amp, spPunch(cL - iL) * amp
    local hR, hL = spHash(iR * 2 + 1) * 2 - 1, spHash(iL * 2 + 2) * 2 - 1   -- altura  (-1 baixo .. 1 alto)
    local sR, sL = spHash(iR * 3 + 7) * 2 - 1, spHash(iL * 3 + 9) * 2 - 1   -- abertura lateral
    local twist, both = pR - pL, pR + pL
    local sway = twist * 5

    local rh, rk = V3d(-18 + sway, 0, 9), V3d(-34, 0, 0)
    local lh, lk = V3d(32 - sway, 0, -9), V3d(-52, 0, 0)
    local bob = math.abs(math.sin(t * math.pi / P)) * 0.12 * amp

    return {
        crouch = 0.40 + bob + (1 - amp) * 0.12,
        waist = V3d(-22 - both * 7, twist * 26, -twist * 5),
        neck  = V3d(12 + math.sin(t * 13) * 4, -twist * 15, twist * 5),
        rsh = V3d(18 + (70 + hR * 30) * pR, pR * (14 + sR * 10), 10 + (sR * 14 - 6) * pR),
        rel = V3d(100 - 96 * pR, 0, 0),
        rwr = V3d(-5 - 13 * pR, 0, 0),
        lsh = V3d(18 + (70 + hL * 30) * pL, -pL * (14 + sL * 10), -10 - (sL * 14 - 6) * pL),
        lel = V3d(100 - 96 * pL, 0, 0),
        lwr = V3d(-5 - 13 * pL, 0, 0),
        rh = rh, rk = rk, ra = spAnkle(rh, rk),
        lh = lh, lk = lk, la = spAnkle(lh, lk),
    }
end

-- FINISHER: enrola o corpo (antecipação) e solta o soco final forte (hit em SP_FINISHER_HIT_T)
local SP_FINISHER_HIT_T = 0.40
local SP_FINISHER_FRAMES = {
    { t = 0.00, crouch = 0.45,
      waist = V3d(8, -30, 0),   neck = V3d(-6, 26, 0),
      rsh = V3d(-30, 0, 60),    rel = V3d(50, 0, 0),   rwr = V3d(-20, 0, 0),
      lsh = V3d(45, 0, -26),    lel = V3d(70, 0, 0),
      rh = V3d(-22, 0, 10),     rk = V3d(-36, 0, 0),
      lh = V3d(34, 0, -8),      lk = V3d(-54, 0, 0) },

    { t = 0.30, hold = true, crouch = 0.55,
      waist = V3d(14, -58, 0),  neck = V3d(-8, 48, 0),
      rsh = V3d(-70, 0, 82),    rel = V3d(40, 0, 0),   rwr = V3d(-25, 0, 0),
      lsh = V3d(35, 0, -32),    lel = V3d(55, 0, 0),
      rh = V3d(-26, 0, 12),     rk = V3d(-40, 0, 0),
      lh = V3d(38, 0, -8),      lk = V3d(-58, 0, 0) },

    { t = 0.40, crouch = 0.62,
      waist = V3d(-34, 60, 4),  neck = V3d(12, -50, 0),
      rsh = V3d(100, 0, -44),   rel = V3d(4, 0, 0),    rwr = V3d(-40, 0, 0),
      lsh = V3d(-36, 0, -52),   lel = V3d(30, 0, 0),   lwr = V3d(10, 0, 0),
      rh = V3d(-36, 0, 10),     rk = V3d(-12, 0, 0),
      lh = V3d(46, 0, -8),      lk = V3d(-56, 0, 0) },

    { t = 0.58, crouch = 0.55,
      waist = V3d(-40, 72, 6),  neck = V3d(14, -58, 0),
      rsh = V3d(86, 0, -76),    rel = V3d(5, 0, 0),    rwr = V3d(-48, 0, 0),
      lsh = V3d(-40, 0, -56),   lel = V3d(30, 0, 0),   lwr = V3d(10, 0, 0),
      rh = V3d(-32, 0, 10),     rk = V3d(-15, 0, 0),
      lh = V3d(44, 0, -8),      lk = V3d(-52, 0, 0) },

    { t = 1.00, hold = true, crouch = 0.42,
      waist = V3d(-28, 58, 0),  neck = V3d(10, -44, 0),
      rsh = V3d(78, 0, -70),    rel = V3d(5, 0, 0),    rwr = V3d(-44, 0, 0),
      lsh = V3d(-34, 0, -52),   lel = V3d(30, 0, 0),   lwr = V3d(10, 0, 0),
      rh = V3d(-30, 0, 10),     rk = V3d(-15, 0, 0),
      lh = V3d(40, 0, -8),      lk = V3d(-50, 0, 0) },
}
for _, f in ipairs(SP_FINISHER_FRAMES) do
    if f.rh and f.rk then f.ra = spAnkle(f.rh, f.rk) end
    if f.lh and f.lk then f.la = spAnkle(f.lh, f.lk) end
end

-- Avaliador do barrage: loop de socos; quando state.finishT0 existe, mistura para o finisher
local function spMakeBarrageEval(state)
    return function(t)
        local base = spBarragePose(t)
        local f0 = state.finishT0
        if not f0 then return base end
        local ft = math.max(t - f0, 0)
        local fp = spEvalFrames(SP_FINISHER_FRAMES, ft)
        return spLerpPose(base, fp, spSmooth(math.clamp(ft / 0.12, 0, 1)))
    end
end

-- ============================================================
-- 🔪 ANIMAÇÕES PROCEDURAIS DAS FACAS (sem ID de animação)
--   Player : arremesso único por cima do ombro (braço direito)
--   Stand  : duas facas alternadas, direita -> esquerda (variant do Stand)
-- release[] = momento (s) em que cada faca sai da mão | total = duração da pose
-- ============================================================
-- Convenção: waist X+ = tronco ARQUEIA pra trás | X- = inclina pra frente
-- DIO (boneco): costas arqueadas + braço aberto com a faca + mão esquerda no peito,
-- depois AFUNDO com varredura do braço, congela no impacto e termina na pose de pose.
local KNIFE_PLAYER_FRAMES = {
    -- guarda
    { t = 0.00, crouch = 0.04,
      waist = V3d(-2, -6, 0),   neck = V3d(0, 4, 0),
      rsh = V3d(15, 0, 12),     rel = V3d(30, 0, 0),
      lsh = V3d(15, 0, -12),    lel = V3d(20, 0, 0),
      rh = V3d(-6, 0, 3),       rk = V3d(-10, 0, 0),
      lh = V3d(10, 0, -3),      lk = V3d(-14, 0, 0) },
    -- ANTECIPAÇÃO: arqueia as costas, braço direito escancarado, cabeça inclinada
    { t = 0.22, hold = true, crouch = 0.10,
      waist = V3d(14, -26, -4), neck = V3d(-6, 22, -12),
      rsh = V3d(5, -10, 102),   rel = V3d(18, 0, 0),   rwr = V3d(-12, 0, 0),
      lsh = V3d(65, 10, -28),   lel = V3d(115, 0, 0),  lwr = V3d(10, 0, 0),
      rh = V3d(-14, 0, 14),     rk = V3d(-18, 0, 0),
      lh = V3d(22, 0, -12),     lk = V3d(-28, 0, 0) },
    -- SOLTURA: afundo, varredura do braço, esquerdo abre pra trás
    { t = 0.30, crouch = 0.30,
      waist = V3d(-32, 48, 6),  neck = V3d(10, -40, 0),
      rsh = V3d(105, 0, 28),    rel = V3d(0, 0, 0),    rwr = V3d(-50, 0, 0),
      lsh = V3d(-45, 0, -75),   lel = V3d(22, 0, 0),
      rh = V3d(-36, 0, 10),     rk = V3d(-6, 0, 0),
      lh = V3d(56, 0, -10),     lk = V3d(-72, 0, 0) },
    -- IMPACTO: quase congela (frame de anime)
    { t = 0.44, crouch = 0.32,
      waist = V3d(-36, 54, 6),  neck = V3d(12, -44, 0),
      rsh = V3d(98, 0, 24),     rel = V3d(2, 0, 0),    rwr = V3d(-46, 0, 0),
      lsh = V3d(-48, 0, -78),   lel = V3d(24, 0, 0),
      rh = V3d(-38, 0, 10),     rk = V3d(-6, 0, 0),
      lh = V3d(58, 0, -10),     lk = V3d(-74, 0, 0) },
    -- fecha na pose: tronco arqueado, braço apontando, mão esquerda cruzando o peito
    { t = 0.88, hold = true, crouch = 0.08,
      waist = V3d(6, 26, 0),    neck = V3d(-4, -14, 6),
      rsh = V3d(78, 0, -10),    rel = V3d(14, 0, 0),   rwr = V3d(-20, 0, 0),
      lsh = V3d(30, 0, -36),    lel = V3d(105, 0, 0),
      rh = V3d(-14, 0, 6),      rk = V3d(-16, 0, 0),
      lh = V3d(26, 0, -6),      lk = V3d(-30, 0, 0) },
}

-- STAND (The World): abre os dois braços em "V" com as facas, arqueado,
-- depois cruza e dispara direita -> esquerda em sequência, freeze e relaxa.
local KNIFE_STAND_FRAMES = {
    -- rh/lh descontam inclinação e giro do tronco: pés plantados
    -- surge
    { t = 0.00, crouch = 0.00, waist = V3d(0, 0, 0), neck = V3d(0, 0, 0),
      rsh = V3d(12, 0, 18), lsh = V3d(12, 0, -18), rh = V3d(-8, 0, 5), lh = V3d(8, 0, -5) },
    -- mergulha pra frente
    { t = 0.16, crouch = 0.00, waist = V3d(-22, 0, 0), neck = V3d(16, 0, 0),
      rsh = V3d(-35, 0, 30), lsh = V3d(-35, 0, -30), rh = V3d(-30, 0, 5), lh = V3d(-12, 0, -5) },
    -- abre os braços, imponente
    { t = 0.34, hold = true, crouch = 0.00, waist = V3d(14, 0, 0), neck = V3d(-6, 0, -8),
      rsh = V3d(20, 0, 112), lsh = V3d(20, 0, -112), rh = V3d(-6, 0, 3), lh = V3d(-26, 0, -3) },
    -- tensão: faca direita erguida
    { t = 0.42, hold = true, crouch = 0.00, waist = V3d(16, -28, 0), neck = V3d(-6, 26, -8),
      rsh = V3d(40, 0, 134), lsh = V3d(80, 0, -28), rh = V3d(-4, 0, 3), lh = V3d(-28, 0, -3) },
    -- 1ª faca (estalo)
    { t = 0.48, crouch = 0.00, waist = V3d(-8, 30, 0), neck = V3d(6, -28, 0),
      rsh = V3d(94, 0, -10), lsh = V3d(12, 0, -82), rh = V3d(-30, 0, 4), lh = V3d(-8, 0, -4) },
    -- carga esquerda
    { t = 0.57, hold = true, crouch = 0.00, waist = V3d(6, 34, 0), neck = V3d(-2, -30, 6),
      rsh = V3d(96, 0, -14), lsh = V3d(60, 0, -128), rh = V3d(-28, 0, 4), lh = V3d(-8, 0, -4) },
    -- 2ª faca (estalo)
    { t = 0.64, crouch = 0.00, waist = V3d(-10, -30, 0), neck = V3d(6, 28, 0),
      rsh = V3d(12, 0, 82), lsh = V3d(94, 0, 10), rh = V3d(-8, 0, 4), lh = V3d(-30, 0, -4) },
    -- segura o golpe
    { t = 0.80, hold = true, crouch = 0.00, waist = V3d(-6, -34, 0), neck = V3d(2, 32, -6),
      rsh = V3d(12, 0, 88), lsh = V3d(92, 0, 14), rh = V3d(-8, 0, 4), lh = V3d(-28, 0, -4) },
    -- braços cruzados, queixo alto
    { t = 1.02, hold = true, crouch = 0.00, waist = V3d(16, 0, 0), neck = V3d(-10, 0, 12),
      rsh = V3d(62, 0, -52), lsh = V3d(74, 0, 52), rh = V3d(-4, 0, 2), lh = V3d(-24, 0, -2) },
    -- encara
    { t = 1.28, hold = true, crouch = 0.00, waist = V3d(16, 0, 0), neck = V3d(-10, 0, 12),
      rsh = V3d(62, 0, -52), lsh = V3d(74, 0, 52), rh = V3d(-4, 0, 2), lh = V3d(-24, 0, -2) },
    -- volta
    { t = 1.50, hold = true, crouch = 0.00, waist = V3d(0, 0, 0), neck = V3d(0, 0, 0),
      rsh = V3d(12, 0, 18), lsh = V3d(12, 0, -18), rh = V3d(-8, 0, 5), lh = V3d(8, 0, -5) },
}

-- camadas: atraso dos braços/cabeça e rebote em cada soltura
function STAND_POSE.knifePose(frames, t, side)
    local function at(lag) return spEvalFrames(frames, math.max(t - lag, 0)) end
    local function spring(at0)
        local d = t - at0
        if d < 0 then return 0 end
        return math.exp(-d * 9) * math.sin(d * 2 * math.pi * 4)
    end
    local B, A, N = at(0), at(0.012), at(0.035)
    local s1, s2 = spring(0.48), spring(0.64)
    local f = math.sin(t * 5)
    return {
        crouch = 0,
        waist = B.waist + V3d(-6 * (s1 + s2), 0, 0),
        neck = N.neck + V3d(6 * (s1 + s2), 0, 0),
        rsh = A.rsh + V3d(f * 2, 0, 12 * (s1 + s2) + f * 3),
        lsh = A.lsh + V3d(f * 2, 0, -12 * (s1 + s2) - f * 3),
        rh = B.rh + V3d(math.sin(t * 5 - 1) * 4, 0, 0),
        lh = B.lh + V3d(math.sin(t * 5 - 2) * 4, 0, 0),
    }
end

-- trajetória de Stand: sobe flutuando, avança num rasante, coice em cada faca
function STAND_POSE.knifeMove(t, side)
    local function step(a, d) return spSmooth(math.clamp((t - a) / d, 0, 1)) end
    local function kick(at) local d = t - at return d < 0 and 0 or math.exp(-d * 14) end
    local back = step(1.2, 0.3)
    local y = (1.4 * step(0, 0.3) + math.sin(t * 5) * 0.14) * (1 - back)
    local z = -1.5 * step(0.02, 0.16) * (1 - back) + 0.5 * (kick(0.48) + kick(0.64))
    return CFrame.new(0, y, z)
end

-- rastro dourado: cópia fantasma do Stand que some rápido
function STAND_POSE.afterimage(model)
    for _, p in ipairs(model:GetDescendants()) do
        if p:IsA("BasePart") and p.Transparency < 1 then
            local ok, c = pcall(p.Clone, p)
            if ok and c then
                for _, ch in ipairs(c:GetChildren()) do
                    if not ch:IsA("SpecialMesh") then ch:Destroy() end
                end
                if c:IsA("MeshPart") then c.TextureID = "" end
                local m = c:FindFirstChildOfClass("SpecialMesh")
                if m then m.TextureId = "" end
                c.Name = "CineFX"
                c.Anchored, c.CanCollide, c.CanQuery, c.CanTouch = true, false, false, false
                c.Material, c.Color, c.Transparency = Enum.Material.Neon, Color3.fromRGB(255, 200, 40), 0.6
                c.CFrame = p.CFrame
                c.Parent = workspace
                TweenService:Create(c, TweenInfo.new(0.22), {Transparency = 1}):Play()
                Debris:AddItem(c, 0.25)
            end
        end
    end
end
for _, set in ipairs({ KNIFE_PLAYER_FRAMES, KNIFE_STAND_FRAMES }) do
    for _, f in ipairs(set) do
        if f.rh and f.rk then f.ra = spAnkle(f.rh, f.rk) end
        if f.lh and f.lk then f.la = spAnkle(f.lh, f.lk) end
    end
end

-- Espelha uma pose (troca direita <-> esquerda e inverte giro/abertura)
local function mirrorKnifeFrames(frames)
    local swap = {
        rsh = "lsh", rel = "lel", rwr = "lwr", lsh = "rsh", lel = "rel", lwr = "rwr",
        rh = "lh", rk = "lk", ra = "la", lh = "rh", lk = "rk", la = "ra",
    }
    local out = {}
    for i, f in ipairs(frames) do
        local n = { t = f.t, hold = f.hold, crouch = f.crouch }
        for _, k in ipairs({ "waist", "neck" }) do
            if f[k] then n[k] = V3d(f[k].X, -f[k].Y, -f[k].Z) end
        end
        for from, to in pairs(swap) do
            if f[from] then n[to] = V3d(f[from].X, -f[from].Y, -f[from].Z) end
        end
        out[i] = n
    end
    return out
end

local KNIFE_STAND_FRAMES_L = mirrorKnifeFrames(KNIFE_STAND_FRAMES)

local KNIFE_ANIM = {
    Player = { frames = KNIFE_PLAYER_FRAMES,  release = { 0.28 },       total = 0.88 },
    -- Variant A: direita -> esquerda
    Stand  = { frames = KNIFE_STAND_FRAMES, release = { 0.48, 0.64 }, total = 1.50, leftFirst = false },
    -- Variant B: esquerda -> direita (espelhada)
    StandL = { frames = KNIFE_STAND_FRAMES_L, release = { 0.48, 0.64 }, total = 1.50, leftFirst = true },
}

-- Qual variant do Stand usar: "alternate" (A, B, A, B...) | "right" (sempre A) | "left" (sempre B)
local STAND_KNIFE_MODE = "alternate"
local standKnifeNextLeft = false

-- mão de onde a faca sai (ímpar = direita, par = esquerda); R15 e R6
local function getKnifeHand(model, index, leftFirst)
    local isRight = (index % 2 == 1)
    if leftFirst then isRight = not isRight end
    local names = isRight and { "RightHand", "Right Arm" } or { "LeftHand", "Left Arm" }
    for _, n in ipairs(names) do
        local part = model:FindFirstChild(n)
        if part and part:IsA("BasePart") then return part end
    end
    return nil
end

-- ============================================================
-- ⏱️ TIME STOP DO STAND (animação feita à mão, pose a pose) — tudo dentro de STAND_POSE (nenhum local novo no chunk)
-- Com o Stand ativo: o Stand vai pra FRENTE do boneco (olhando pro mesmo lado que ele, chega em ArriveTime), levanta os braços
-- e o mundo congela exatamente nesse pico dos braços (FreezeTime); depois cruza, aponta e relaxa;
-- toca SoundId no lugar do som atual; fica ativo só Duration segundos, contados DEPOIS que o congelamento terminou de ativar.
-- Sem Stand: o boneco faz o Time Stop (animação e som originais), ativo por NormalDuration segundos (contados do mesmo jeito).
-- A pose é escrita no "tempo da pose": o clímax (ClimaxT) é puxado pra cair exatamente em FreezeTime,
-- então a animação toca um pouco mais rápido que o tempo escrito (velocidade = ClimaxT / FreezeTime).
-- Ângulos: convenção do motor de pose (braço X+ = frente, direito Z+ = abre pro lado, tronco X+ = arqueia, Y+ = gira pra esquerda).
-- Tempos, distância e ângulos: NÃO calibrados no jogo, ajuste aqui.
-- ============================================================
STAND_POSE.TimeStop = {
    SoundId        = "rbxassetid://119688469417636",
    ArriveTime     = 0.26,
    FreezeTime     = 0.7,   -- pico do estouro = mundo congela
    SoundStart     = 0.94,  -- segundos pulados no começo do áudio (subir = som mais cedo)
    ColorTime      = 0.56,  -- os braços começam a abrir = entram as cores e a onda de choque
    FrontDistance  = 4.5,
    FacePlayer     = false,
    Duration       = 5,
    NormalDuration = 9,
    ClimaxT        = 0.70,
    total          = 2.45,
    -- rh/lh = ângulo das pernas no MUNDO; o avaliador desconta a inclinação do tronco
    frames = {
        { t = 0.00, crouch = 0.05, waist = V3d(-4, 0, 0), neck = V3d(2, 0, 0),
          rsh = V3d(12, 0, 14), lsh = V3d(12, 0, -14), rh = V3d(-8, 0, 5), lh = V3d(10, 0, -5) },
        { t = 0.13, crouch = 0.18, waist = V3d(-42, 18, -14), neck = V3d(28, -12, 8),
          rsh = V3d(-70, 0, 30), lsh = V3d(-40, 0, -18), rh = V3d(-44, 0, 6), lh = V3d(38, 0, -6) },
        { t = 0.32, crouch = 0.36, waist = V3d(-22, -28, 6), neck = V3d(-8, 24, 0),
          rsh = V3d(70, 0, -42), lsh = V3d(58, 0, 40), rh = V3d(-24, 0, 16), lh = V3d(28, 0, -14) },
        { t = 0.54, hold = true, crouch = 0.48, waist = V3d(-36, -46, 8), neck = V3d(-24, 38, -6),
          rsh = V3d(92, 0, -62), lsh = V3d(78, 0, 60), rh = V3d(-30, 0, 20), lh = V3d(34, 0, -20) },
        { t = 0.70, hold = true, crouch = 0.00, waist = V3d(32, 8, 0), neck = V3d(30, -6, 0),
          rsh = V3d(24, 0, 158), lsh = V3d(24, 0, -158), rh = V3d(-4, 0, 28), lh = V3d(6, 0, -28) },
        { t = 0.88, crouch = 0.10, waist = V3d(12, 2, 0), neck = V3d(8, 0, 0),
          rsh = V3d(2, 0, 108), lsh = V3d(2, 0, -108), rh = V3d(-10, 0, 20), lh = V3d(12, 0, -20) },
        { t = 1.06, crouch = 0.04, waist = V3d(22, -4, 0), neck = V3d(18, 4, 0),
          rsh = V3d(14, 0, 136), lsh = V3d(14, 0, -136), rh = V3d(-8, 0, 22), lh = V3d(8, 0, -22) },
        { t = 1.30, crouch = 0.08, waist = V3d(16, -10, 0), neck = V3d(14, 8, 0),
          rsh = V3d(10, 0, 122), lsh = V3d(10, 0, -122), rh = V3d(-8, 0, 19), lh = V3d(8, 0, -19) },
        { t = 1.46, hold = true, crouch = 0.30, waist = V3d(-14, -44, 6), neck = V3d(0, 34, 0),
          rsh = V3d(-30, 0, 40), lsh = V3d(70, 0, 48), rh = V3d(-22, 0, 14), lh = V3d(24, 0, -14) },
        { t = 1.60, crouch = 0.22, waist = V3d(-12, 58, -6), neck = V3d(10, -50, 4),
          rsh = V3d(128, 0, -22), lsh = V3d(-44, 0, -48), rh = V3d(-32, 0, 12), lh = V3d(38, 0, -10) },
        { t = 1.76, crouch = 0.24, waist = V3d(-8, 40, -3), neck = V3d(5, -35, 0),
          rsh = V3d(104, 0, -10), lsh = V3d(-20, 0, -36), rh = V3d(-26, 0, 12), lh = V3d(30, 0, -10) },
        { t = 2.15, hold = true, crouch = 0.22, waist = V3d(-6, 36, 0), neck = V3d(5, -31, 0),
          rsh = V3d(100, 0, -12), lsh = V3d(-16, 0, -34), rh = V3d(-24, 0, 12), lh = V3d(28, 0, -10) },
        { t = 2.45, hold = true, crouch = 0.08, waist = V3d(0, 0, 0), neck = V3d(0, 0, 0),
          rsh = V3d(22, 0, 26), lsh = V3d(22, 0, -26), rh = V3d(-8, 0, 6), lh = V3d(10, 0, -6) },
    },
}

-- pré-carrega o áudio pra não atrasar no primeiro uso
task.spawn(function()
    local snd = Instance.new("Sound")
    snd.SoundId = STAND_POSE.TimeStop.SoundId
    pcall(function() game:GetService("ContentProvider"):PreloadAsync({snd}) end)
    snd:Destroy()
end)

-- mola amortecida depois de um impacto
function STAND_POSE.tsSpring(t, at)
    local d = t - at
    if d < 0 then return 0 end
    return math.exp(-d * 5.5) * math.sin(d * 2 * math.pi * 3.2)
end

function STAND_POSE.tsStep(a, b, t) -- smoothstep de a até a+b
    return spSmooth(math.clamp((t - a) / b, 0, 1))
end

-- camadas por cima da spline: atraso entre membros, rebote, tremor na carga e balanço
function STAND_POSE.tsPose(t)
    local f = STAND_POSE.TimeStop.frames
    local S, spring, step = math.sin, STAND_POSE.tsSpring, STAND_POSE.tsStep
    local function at(lag) return spEvalFrames(f, math.max(t - lag, 0)) end
    local B, R, L, N, G = at(0), at(0.03), at(0.05), at(0.065), at(0.02)
    local s  = spring(t, 0.70) + spring(t, 1.60) * 0.6
    local s2 = spring(t - 0.05, 0.70) + spring(t - 0.05, 1.60) * 0.6
    local tr = step(0.3, 0.2, t) * (1 - step(0.56, 0.08, t)) * S(t * 78)
    local id = step(0.9, 0.3, t) * (1 - step(2.15, 0.3, t))

    local waist = B.waist + V3d(9 * s + tr * 2 + S(t * 5) * 1.5 * id, tr * 2.5, S(t * 3.1) * 3 * id)
    return {
        crouch = B.crouch + 0.09 * s,
        waist = waist,
        neck = N.neck + V3d(-11 * s2 + tr * 3, 0, S(t * 3.1 - 0.6) * 4 * id),
        rsh = R.rsh + V3d(tr * 5 + S(t * 5 - 0.7) * 4 * id, 0, 16 * s2 + S(t * 4.2) * 4 * id),
        lsh = L.lsh + V3d(-tr * 5 + S(t * 5 - 1.3) * 4 * id, 0, -16 * s2 - S(t * 4.2 - 0.8) * 4 * id),
        rh = V3d(G.rh.X - waist.X, 0, G.rh.Z + S(t * 4) * 2 * id),
        lh = V3d(G.lh.X - waist.X, 0, G.lh.Z - S(t * 4 - 1) * 2 * id),
    }
end

-- trajetória: devolve o alpha da chegada (com passada do ponto) e o offset no espaço do boneco
function STAND_POSE.tsMove(t, a)
    local step = STAND_POSE.tsStep
    local c = a - 1
    local e = 1 + 2.2 * c ^ 3 + 1.2 * c ^ 2
    local arc = math.sin(math.pi * a)
    local rise  = step(0.62, 0.1, t) * (1 - step(2.1, 0.35, t))
    local coil  = step(0.28, 0.25, t) * (1 - step(0.6, 0.08, t))
    local lunge = step(1.5, 0.1, t) * (1 - step(2.1, 0.35, t))
    local y = arc * 0.6 - 0.5 * coil + rise * (1.1 + math.sin((t - 0.62) * 4) * 0.18) + STAND_POSE.tsSpring(t, 0.7) * 0.45
    return e, Vector3.new(arc * 2.4, y, coil * 0.6 - lunge * 0.9)
end

-- 🧍 animação do JOGADOR (restaurada da versão antiga). No R6 nenhuma animação é aplicada no boneco.
STAND_POSE.PlayerAnims = {
    TimeStop = "rbxassetid://97640991968989",
    TimeStopVariant = "rbxassetid://102345422749885",
    Barrage = "rbxassetid://105746954691593",
}

function STAND_POSE.playerAnim(animId, speed, looped)
    if not hum or not hum.Parent or hum.RigType == Enum.HumanoidRigType.R6 then return nil end
    local a = Instance.new("Animation")
    a.AnimationId = animId
    local track = hum:LoadAnimation(a)
    track.Looped = (looped == true)
    track.Priority = Enum.AnimationPriority.Action
    track:Play()
    track:AdjustSpeed(speed)
    return track
end

-- Devolve true se o Stand assumiu o Time Stop (aí o boneco NÃO anima e vale o som/duração do Stand).
function STAND_POSE.playTimeStop()
    local cfg = STAND_POSE.TimeStop
    local stand = currentStand
    if not (isStandActive and stand and stand.Parent) then return false end
    if isAttacking then return true end

    local sRoot = stand:FindFirstChild("HumanoidRootPart")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local speed = cfg.ClimaxT / math.max(cfg.FreezeTime, 0.1)
    local realTotal = cfg.total / speed

    isAttacking = true

    local poseOk = STAND_POSE.anim.play("tempo") or StandPose.start(stand, function(t)
        return STAND_POSE.tsPose(math.min(t * speed, cfg.total))
    end)
    if not poseOk then
        isAttacking = false
        warn("[TimeStop] Stand sem juntas para a pose: sem animação do Stand")
        return true
    end

    STAND_POSE.tsToken = (STAND_POSE.tsToken or 0) + 1
    local token = STAND_POSE.tsToken
    local conn
    if sRoot and root then
        local t0 = os.clock()
        local startCF = sRoot.CFrame
        local startRel = root.CFrame:ToObjectSpace(startCF)
        conn = RunService.RenderStepped:Connect(function()
            if STAND_POSE.tsToken ~= token or currentStand ~= stand or not (sRoot.Parent and root.Parent) then
                conn:Disconnect()
                return
            end
            local t = os.clock() - t0
            local a = math.clamp(t / math.max(cfg.ArriveTime, 0.05), 0, 1)
            local e, off = STAND_POSE.tsMove(t * speed, a)
            local pos = (root.CFrame * CFrame.new(0, STAND_OFFSET.Y, -cfg.FrontDistance)).Position
            local goalRot = root.CFrame - root.CFrame.Position
            if cfg.FacePlayer then
                local look = CFrame.lookAt(pos, Vector3.new(root.Position.X, pos.Y, root.Position.Z))
                goalRot = look - look.Position
            end
            local rot = (startCF - startCF.Position):Lerp(goalRot, a)
            sRoot.CFrame = CFrame.new((root.CFrame * startRel).Position:Lerp(pos, e) + root.CFrame:VectorToWorldSpace(off)) * rot
        end)
    end

    -- segundo impacto: o golpe apontando
    task.delay(1.6 / speed, function()
        if STAND_POSE.tsToken == token and isTimeStopped then cameraShake(0.3, 1.5) end
    end)

    task.delay(realTotal, function()
        if STAND_POSE.tsToken ~= token then return end
        if conn then conn:Disconnect() end
        STAND_POSE.anim.play(nil)
        StandPose.stop(STAND_POSE.FadeOut)
        if currentStand == stand then
            isAttacking = false
        end
    end)
    return true
end

-- ==================== NOVA FUNÇÃO GET STAND MODEL (IGNORA APENAS ACESSÓRIOS DO SCRIPT) ====================
local ACCESSORY_TAG = "DioAccessory"  -- Mesma tag do script de acessórios

-- ================= ANIMAÇÃO + EDITOR DO STAND (sistema do King Crimson, R6) =================
-- Sem IDs: tudo é keyframe aplicado no C0. Campos ficam em STAND_POSE.anim (não gasta locals do chunk).
;(function()
    local UIS = game:GetService("UserInputService")
    local Http = game:GetService("HttpService")
    local FILE = "TheWorldR6_anim.json"
    local PARTS_UI = {
        {"Neck", "Cabeça", "neck"}, {"Root", "Torso", "root"}, {"LA", "Braço E", "lsh"},
        {"RA", "Braço D", "rsh"}, {"LL", "Perna E", "lh"}, {"RL", "Perna D", "rh"},
    }
    local MODES = {{"idle", "Idle"}, {"walk", "Mover"}, {"muda", "Muda"}, {"faca", "Faca"}, {"tempo", "Tempo"}}
    local LOOP = {idle = true, walk = true, muda = true} -- faca/tempo tocam 1x e seguram o último quadro

    -- quadro: {t = segundos até o próximo, j = {junta = {rx, ry, rz (graus), px, py, pz}}}
    local function frame(t, pose)
        local f = {t = t, j = {}}
        for _, p in ipairs(PARTS_UI) do
            local v = pose[p[1]] or {}
            f.j[p[1]] = {v[1] or 0, v[2] or 0, v[3] or 0, v[4] or 0, v[5] or 0, v[6] or 0}
        end
        return f
    end

    -- braço/perna D: Z+ = frente, X+ = pra dentro | braço/perna E: Z- = frente, X+ = pra dentro
    -- torso: X+ = inclina pra frente, Z = giro
    local guard = {Neck = {-4, 0, 0}, RA = {32, 0, 68, -0.2, 0, 0}, LA = {32, 0, -52, 0.2, -0.2, 0}, RL = {-6, 0, 4}, LL = {-6, 0, -8}}
    local anims = {
        idle = {frame(1.5, {
            Root = {2, -13, 0},
            Neck = {25, 8, -18, 0, 0.1, -0.2},
            RA = {32, -26, 98, -0.2, 0, 0.4},
            LA = {-33, -28, -104, 0.05, 0, -1},
            RL = {-15, -23, -18, 0.2, 0.45, -0.45},
            LL = {-6, -4, 50, 0, 0.15, -0.4},
        })},
        walk = {frame(1, {Root = {24, 0, 0}, Neck = {-16, 0, 0}, RA = {-18, 0, -30}, LA = {-18, 0, 30}, RL = {0, 0, -28}, LL = {0, 0, -10}})},
        muda = {
            frame(0.07, {Root = {14, 0, 24}, Neck = {-8, 0, -20}, RA = {12, 0, 95, 0, 0, -0.5}, LA = {0, 0, -20}, RL = {0, 0, -16}, LL = {0, 0, -30}}),
            frame(0.07, {Root = {14, 0, -24}, Neck = {-8, 0, 20}, RA = {0, 0, 20}, LA = {12, 0, -95, 0, 0, -0.5}, RL = {0, 0, -16}, LL = {0, 0, -30}}),
        },
        faca = {
            frame(0.25, guard),
            frame(0.12, {Root = {-8, 0, -30}, Neck = {0, 0, 26}, RA = {-30, 0, -60}, LA = {20, 0, -60}}),
            frame(0.3, {Root = {16, 0, 30}, Neck = {-6, 0, -26}, RA = {8, 0, 105}, LA = {-20, 0, 20}}),
        },
        tempo = {
            frame(0.8, guard),
            frame(0.7, {Root = {26, 0, 0}, Neck = {-14, 0, 0}, RA = {-10, 0, -35}, LA = {-10, 0, 35}}),
            frame(1.4, {Root = {-20, 0, 0}, Neck = {-18, 0, 0}, RA = {-148, 0, 14}, LA = {-148, 0, -14}, RL = {-14, 0, 0}, LL = {-14, 0, 0}}),
            frame(1, {Root = {16, 0, 40}, Neck = {-6, 0, -34}, RA = {-14, 0, 112}, LA = {40, 0, -45}}),
        },
    }
    -- ligado = o jogo usa a animação do editor; desligado = pose procedural original (idle/mover sempre ligados)
    local enabled = {muda = false, faca = false, tempo = false}

    local function validList(list)
        if type(list) ~= "table" or #list == 0 then return false end
        for _, f in ipairs(list) do
            if type(f) ~= "table" or type(f.t) ~= "number" or f.t <= 0 or type(f.j) ~= "table" then return false end
            for _, p in ipairs(PARTS_UI) do
                local v = f.j[p[1]]
                if type(v) ~= "table" then return false end
                for i = 1, 6 do
                    if type(v[i]) ~= "number" then return false end
                end
            end
        end
        return true
    end

    -- aceita o arquivo inteiro ou só parte dele (ex.: o "idle" exportado do King Crimson)
    local function decode(text)
        local ok, data = pcall(Http.JSONDecode, Http, text)
        if not ok or type(data) ~= "table" then return false end
        local got = false
        for _, m in ipairs(MODES) do
            if validList(data[m[1]]) then anims[m[1]] = data[m[1]]; got = true end
        end
        if got and type(data.enabled) == "table" then
            for k in pairs(enabled) do enabled[k] = data.enabled[k] == true end
        end
        return got
    end
    local function encode()
        local data = {enabled = enabled, idleRev = 2}
        for _, m in ipairs(MODES) do data[m[1]] = anims[m[1]] end
        return Http:JSONEncode(data)
    end
    local newIdle = anims.idle
    pcall(function()
        if readfile and isfile and isfile(FILE) then
            local text = readfile(FILE)
            decode(text)
            -- arquivo salvo antes desta pose não sobrescreve o idle novo
            local ok, data = pcall(Http.JSONDecode, Http, text)
            if not (ok and type(data) == "table" and data.idleRev == 2) then anims.idle = newIdle end
        end
    end)

    local joints, boundModel
    local mode, index, part, kind = "idle", 1, "Neck", 1 -- kind 1 = rotação, 4 = posição
    local open, playing = false, false
    local clock, action, actionClock = 0, nil, 0
    local api = {walking = false}
    STAND_POSE.anim = api

    function api.bind(model)
        local J = spJoints(model)
        joints, boundModel = {}, model
        for _, p in ipairs(PARTS_UI) do
            local m = J[p[3]]
            if m then
                if not SP_BASE_C0[m] then SP_BASE_C0[m] = spGetC0(m) end -- mesma base do StandPose
                joints[p[1]] = {m = m, base = SP_BASE_C0[m]}
            end
        end
    end

    -- true = a ação vai tocar a animação do editor (não precisa da pose procedural)
    function api.play(name)
        if name and enabled[name] then
            StandPose.stopNow()
            action, actionClock = name, 0
            return true
        end
        action = nil
        return false
    end

    -- movimento vivo somado por cima do idle/mover
    -- respiração assimétrica + troca de peso + membros atrasados + deriva com noise
    local function sway()
        local t = os.clock()
        local k = api.walking and 0.45 or 1
        local function breath(delay)
            local p = t * 1.7 - delay
            return math.sin(p + 0.35 * math.sin(p))
        end
        local function shift(delay) return math.sin(t * 0.8 - delay) end
        local function drift(seed, speed) return 2 * math.noise(t * speed, seed) end
        local function joint(rx, ry, rz, px, py, pz)
            return {rx * k, ry * k, rz * k, (px or 0) * k, (py or 0) * k, (pz or 0) * k}
        end
        return {
            Root = joint(2.2 * breath(0) + drift(3.1, 0.3), 3 * shift(0), 3.5 * math.sin(t * 0.45) + 2 * drift(5.3, 0.2),
                0.09 * shift(0), 0.07 * breath(1.2), 0.06 * math.sin(t * 0.55)),
            Neck = joint(2.5 * breath(0.9) + 2 * drift(7.7, 0.35), -2.5 * shift(0.6), 10 * drift(1.7, 0.25) - 2.5 * math.sin(t * 0.45 - 0.7)),
            RA = joint(-4.5 * breath(0.4) + 3 * drift(11.2, 0.4), 3 * drift(13.4, 0.3), 5 * shift(0.9) + 3 * drift(2.2, 0.45), 0, 0.05 * breath(0.25)),
            LA = joint(-4.5 * breath(0.7) + 3 * drift(17.6, 0.4), 3 * drift(19.8, 0.3), -5 * shift(1.3) + 3 * drift(4.4, 0.45), 0, 0.05 * breath(0.55)),
            RL = joint(1.5 * drift(23.3, 0.3), -3 * shift(0.3), 3 * shift(0.7) + 2 * drift(29.1, 0.35)),
            LL = joint(1.5 * drift(31.7, 0.3), -3 * shift(0.5), -3 * shift(1.1) + 2 * drift(37.9, 0.35)),
        }
    end

    -- molas soltas: o corpo atrasa, passa do ponto e volta (inércia)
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
        local v = root.CFrame:VectorToObjectSpace(root.AssemblyLinearVelocity)
        local look = root.CFrame.LookVector
        local rate = lastLook and math.atan2(lastLook:Cross(look).Y, lastLook:Dot(look)) / dt or 0
        lastLook = look

        local f = push(spring.f, math.clamp(-v.Z / 16, -1.5, 1.5), dt)
        local s = push(spring.s, math.clamp(v.X / 16, -1.5, 1.5), dt)
        local u = push(spring.u, math.clamp(v.Y / 50, -1, 1), dt)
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
                spSetC0(j.m, smooth and spGetC0(j.m):Lerp(goal, smooth) or goal)
            end
        end
    end

    local function sample(list, time, loop, extra, smooth)
        local total = 0
        for _, f in ipairs(list) do total += f.t end
        if loop then
            time %= total
        elseif time >= total then
            apply(list[#list], list[#list], 0, extra, smooth)
            return
        end
        for i, f in ipairs(list) do
            if time <= f.t then
                local a = time / f.t
                local nextF = list[i + 1] or (loop and list[1] or f)
                apply(f, nextF, a * a * (3 - 2 * a), extra, smooth)
                return
            end
            time -= f.t
        end
    end

    RunService.RenderStepped:Connect(function(dt)
        if not joints or not boundModel.Parent or StandPose.bound or boundModel:GetAttribute("Windup") then return end
        dt = math.clamp(dt, 1 / 240, 1 / 30)
        clock += dt
        actionClock += dt
        local smooth = 1 - math.exp(-14 * dt)
        if open and not action then
            local list = anims[mode]
            index = math.clamp(index, 1, #list)
            if playing then
                sample(list, clock, true)
            else
                apply(list[index], list[index], 0)
            end
            return
        end
        if action then
            sample(anims[action], actionClock, LOOP[action], nil, 1 - math.exp(-40 * dt))
            return
        end
        local extra = sway()
        addMotion(extra, dt)
        sample(anims[api.walking and "walk" or "idle"], clock, true, extra, smooth)
    end)

    -- ---------- interface ----------
    local DARK, MID, SEL = Color3.fromRGB(18, 15, 10), Color3.fromRGB(48, 40, 24), Color3.fromRGB(190, 145, 20)
    local gui = Instance.new("ScreenGui")
    gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "TheWorldEditor", false, 50
    local pg = player:WaitForChild("PlayerGui")
    local old = pg:FindFirstChild(gui.Name)
    if old then old:Destroy() end
    gui.Parent = pg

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
    local panel = make("Frame", gui, 0, 0, 300, 362)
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
    local tabs = {}
    for i, m in ipairs(MODES) do
        tabs[m[1]] = button(6 + (i - 1) * 51, 6, 48, m[2], function()
            mode, index, clock, playing = m[1], 1, 0, false
            refresh()
        end)
    end
    button(262, 6, 32, "X", function()
        open, playing = false, false
        panel.Visible, opener.Visible = false, true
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
    local function fromInput(axis, input)
        local bar = sliders[axis].bar
        local a = (input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X
        setValue(axis, (math.clamp(a, 0, 1) * 2 - 1) * range())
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
        fill.BackgroundColor3 = SEL
        local label = make("TextLabel", bar, 0, 0, 224, 28)
        label.BackgroundTransparency, label.ZIndex = 1, 2
        button(266, y, 28, "+", function() step(1) end)
        sliders[axis] = {bar = bar, fill = fill, label = label, name = name}
        bar.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = {axis = axis, input = input}
                fromInput(axis, input)
            end
        end)
    end
    UIS.InputChanged:Connect(function(input)
        if not dragging then return end
        local mine = input == dragging.input or (dragging.input.UserInputType == Enum.UserInputType.MouseButton1
            and input.UserInputType == Enum.UserInputType.MouseMovement)
        if mine then fromInput(dragging.axis, input) end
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
        f.t = math.clamp(math.floor((f.t + d) * 100 + 0.5) / 100, 0.02, 5)
        refresh()
    end
    button(6, 260, 32, "-", function() addTime(-(anims[mode][index].t <= 0.2 and 0.01 or 0.05)) end)
    local timeLabel = make("TextLabel", panel, 42, 260, 216, 28)
    button(262, 260, 32, "+", function() addTime(anims[mode][index].t < 0.2 and 0.01 or 0.05) end)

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
        local ok = pcall(function() writefile(FILE, encode()) end)
        flashText(saveBtn, ok and "Salvo!" or "Use Copiar", "Salvar")
    end)
    copyBtn = button(152, 294, 69, "Copiar", function()
        if box.Visible then box.Visible = false return end
        local text = encode()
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

    local useBtn = button(6, 328, 288, "", function()
        if enabled[mode] ~= nil then enabled[mode] = not enabled[mode] end
        refresh()
    end)

    refresh = function()
        index = math.clamp(index, 1, #anims[mode])
        local f = anims[mode][index]
        for name, b in pairs(tabs) do b.BackgroundColor3 = name == mode and SEL or MID end
        for name, b in pairs(partBtns) do b.BackgroundColor3 = name == part and SEL or MID end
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
        if enabled[mode] == nil then
            useBtn.Text = "No jogo: sempre usa o editor"
        else
            useBtn.Text = enabled[mode] and "No jogo: MINHA animação" or "No jogo: pose original (toque pra usar a minha)"
        end
    end

    opener.Activated:Connect(function()
        if not currentStand or not joints then
            flashText(opener, "Show 1º", "Editor")
            return
        end
        open = true
        local view = workspace.CurrentCamera.ViewportSize
        fit.Scale = math.min(1, (view.Y - 70) / 362)
        panel.Visible, opener.Visible = true, false
        refresh()
    end)
end)()

-- ================= STUN DO ALVO (copiado do King Crimson) =================
;(function()
    local V = Vector3.new
    local function rand(a, b) return a + math.random() * (b - a) end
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
                if not (ok and d) then warn("[TheWorld] stun: GetHumanoidDescriptionFromUserId falhou: " .. tostring(d)) return nil end
                desc = d
                descCache[plr.UserId] = d
            end
            local ok, m = pcall(function() return Players:CreateHumanoidModelFromDescription(desc, rig) end)
            if not (ok and m) then warn("[TheWorld] stun: CreateHumanoidModelFromDescription falhou: " .. tostring(m)) return nil end
            return m
        end

        STAND_POSE.newStun = function(realModel)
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
                    warn("[TheWorld] stun: Clone() do alvo falhou" .. (plr and ", tentando HumanoidDescription" or ""))
                    c = plr and descClone(plr, realModel) or nil
                end
                local cH = c and c:FindFirstChild("HumanoidRootPart")
                if not cH then warn("[TheWorld] stun: sem clone, caindo no personagem real (nao pega em player)") end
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
                    c.Name = realModel.Name .. "_TWStun"
                    cH.CFrame = realHrp.CFrame
                    c.Parent = workspace
                    model, hrp, cloned = c, cH, true
                end
            end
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
            if #saved == 0 then warn("[TheWorld] stun: nenhum Motor6D/AnimationConstraint achado") abort() return nil end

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
            if #order == 0 then warn("[TheWorld] stun: ordem vazia (raiz nao bate)") if not cloned then restoreMotors() end abort() return nil end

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

            local S = {root = hrp, applied = V(0, 0, 0)}
            local offset = V(0, 0, 0)
            local R = {}
            for _, n in ipairs(ROLES) do R[n] = {a = V(0, 0, 0), v = V(0, 0, 0)} end
            local T = {p = V(0, 0, 0), v = V(0, 0, 0)}
            local level, clock, flash = 0, 0, 0
            local frozen, released, releasedAt = false, false, 0
            local FLY_DUR, FLY_DIST = 0.85, 110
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
                    warn("[TheWorld] stun: encerrou (real=" .. tostring(realModel.Parent ~= nil) .. " realHrp=" .. tostring(realHrp.Parent ~= nil)
                        .. " clone=" .. tostring(model.Parent ~= nil) .. " cloneHrp=" .. tostring(hrp.Parent ~= nil) .. ")")
                    finish() return
                end
                dbgFrames += 1
                if cloned then
                    if flying then
                        local k = math.clamp((os.clock() - flyT0) / FLY_DUR, 0, 1)
                        local e = 1 - (1 - k) ^ 3
                        local arc = math.sin(k * math.pi) * 9
                        hrp.CFrame = CFrame.new(flyStart + flyDir * FLY_DIST * e + V(0, arc, 0)) * CFrame.fromAxisAngle(flySpin, k * 22)
                        if k >= 1 then finish() return end
                    else
                        S.applied = offset * level -- empurrão/levantada do rework; volta sozinho no release
                        hrp.CFrame = lockCF + S.applied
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
                if not dbgHit then dbgHit = true print("[TheWorld] stun: 1o hit recebido") end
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

            function S.setOffset(v)
                if cloned then offset = v end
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
                if not cloned then warn("[TheWorld] launch: sem clone, usando beatdownClone") return false end
                if flying then return true end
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
                        tr.Lifetime, tr.MinLength, tr.FaceCamera, tr.LightEmission = 0.55, 0, true, 0
                        tr.Color = ColorSequence.new(Color3.fromRGB(165, 165, 165), Color3.fromRGB(95, 95, 95))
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
end)()

local function getStandModel()
    -- Stand NÃO copia nenhum avatar: sempre nasce de uma descrição vazia.
    local success, model = pcall(function()
        local description = Instance.new("HumanoidDescription")
        return Players:CreateHumanoidModelFromDescription(description, Enum.HumanoidRigType.R6)
    end)

    if not success or not model then
        warn("❌ Falha ao criar o Stand: " .. tostring(model))
        return nil
    end

    model.Name = "TheWorld"
    model.Archivable = true

    -- 🚫 REMOVE APENAS OS ACESSÓRIOS COM A TAG "DioAccessory"
    -- (Remove do MODELO antes de remover scripts)
    for _, child in ipairs(model:GetChildren()) do
        if child:GetAttribute(ACCESSORY_TAG) then
            child:Destroy()
        end
    end
    
    -- 🚫 Remove também acessórios que estão DENTRO de partes do corpo
    for _, obj in ipairs(model:GetDescendants()) do
        if obj:GetAttribute(ACCESSORY_TAG) then
            obj:Destroy()
        end
    end

    -- O modelo vem com BodyColors; o Humanoid reaplica essas cores nas partes (ficavam pretas
    -- com a descrição vazia). Pinta o BodyColors de dourado também.
    do
        local bc = model:FindFirstChildOfClass("BodyColors")
        if bc then
            local gold = Color3.fromRGB(255, 215, 0)
            pcall(function()
                bc.HeadColor3, bc.TorsoColor3 = gold, gold
                bc.LeftArmColor3, bc.RightArmColor3 = gold, gold
                bc.LeftLegColor3, bc.RightLegColor3 = gold, gold
            end)
        end
    end

    -- Agora remove scripts, colisão e sombras do RESTO do modelo
    for _, obj in ipairs(model:GetDescendants()) do
        if obj:IsA("BasePart") then
            obj.CanCollide = false
            obj.CastShadow = false
            obj.Color = Color3.fromRGB(255, 215, 0)
            obj.Material = Enum.Material.SmoothPlastic
            if obj.Name ~= "HumanoidRootPart" then
                obj.Transparency = 1
            else
                obj.Transparency = 1
            end
        elseif obj:IsA("Decal") then
            obj.Transparency = 1
        elseif obj:IsA("LocalScript") or obj:IsA("Script") or obj:IsA("ModuleScript") then
            obj:Destroy()
        end
    end

    -- Configurações do Humanoid
    local sHum = model:FindFirstChildOfClass("Humanoid")
    if sHum then
        sHum.RigType = Enum.HumanoidRigType.R6
        sHum.PlatformStand = true
        sHum.AutoRotate = false
        sHum.HipHeight = 0
    end

    spFixRig(model)  -- correção de rig (juntas, Animator, massa/colisão)
    STAND_POSE.anim.bind(model)

    -- ============================================================
    -- 🖊️ BORDA PRETA DO STAND (a mesma do TheHand)
    -- Um único Highlight no modelo inteiro: só o contorno, sem preenchimento.
    -- Pega o corpo e todos os acessórios juntos, como um traço só em volta da silhueta.
    -- (fica dentro desta função para não gastar mais um local do chunk principal)
    -- ============================================================
    do
        local STAND_OUTLINE = {
            Enabled      = true,
            Color        = Color3.fromRGB(0, 0, 0),          -- preto puro
            Transparency = 0,                                -- 0 = traço sólido; 0.3 = mais suave
            DepthMode    = Enum.HighlightDepthMode.Occluded, -- Occluded: some atrás de paredes | AlwaysOnTop: aparece através de tudo
            SyncWithFade = true,  -- a borda acompanha o fade-in/fade-out do stand (não fica um "fantasma" preto)
            RefPart      = "Torso", -- parte usada como referência de transparência
        }
        local cfg = STAND_OUTLINE
        if cfg.Enabled then
            local old = model:FindFirstChild("StandOutline")
            if old then old:Destroy() end

            local hl = Instance.new("Highlight")
            hl.Name = "StandOutline"
            hl.Adornee = model
            hl.FillTransparency = 1                 -- sem preenchimento: só a linha
            hl.OutlineColor = cfg.Color
            hl.OutlineTransparency = cfg.SyncWithFade and 1 or cfg.Transparency
            hl.DepthMode = cfg.DepthMode
            hl.Parent = model

            if cfg.SyncWithFade then
                -- Acompanha a transparência do corpo do stand a cada frame: funciona com todos os
                -- fades (ativar, desativar, respawn) sem mexer em cada um deles.
                local conn
                conn = RunService.RenderStepped:Connect(function()
                    if not hl.Parent then   -- Highlight ou stand destruído: para de rodar
                        conn:Disconnect()
                        return
                    end
                    local ref = model:FindFirstChild(cfg.RefPart) or model:FindFirstChild("Head")
                    local t = ref and ref.Transparency or 1
                    hl.OutlineTransparency = cfg.Transparency + (1 - cfg.Transparency) * t
                end)
                model.Destroying:Connect(function()
                    if conn then conn:Disconnect() end
                end)
            end
        end
    end

    -- ANTI-COLISÃO (igual ao TheHand): o Humanoid do stand religa o CanCollide das peças sozinho
    -- e o stand é teleportado/animado perto do boneco. Setar uma vez não segura, então reforça a cada
    -- Stepped (antes da física). Acompanha peças que entram depois (acessórios, VFX) via DescendantAdded.
    -- Fica dentro desta função: não gasta locals do chunk principal.
    do
        local standParts = {}
        for _, d in ipairs(model:GetDescendants()) do
            if d:IsA("BasePart") then standParts[#standParts + 1] = d end
        end
        model.DescendantAdded:Connect(function(d)
            if d:IsA("BasePart") then standParts[#standParts + 1] = d end
        end)
        local seenInWorld, noCollideConn = false, nil
        noCollideConn = RunService.Stepped:Connect(function()
            if model.Parent then
                seenInWorld = true
            elseif seenInWorld then
                noCollideConn:Disconnect()
                return
            else
                return  -- ainda não foi colocado no workspace
            end
            for i = 1, #standParts do
                local part = standParts[i]
                if part.CanCollide then part.CanCollide = false end
                if part.CanTouch then part.CanTouch = false end
                if part.CanQuery then part.CanQuery = false end
            end
        end)
    end

    -- 👕 veste o STAND (não o seu boneco) com os acessórios/roupas do The World
    -- (montagem igual ao King Crimson)
    if STAND_POSE.buildLook then
        STAND_POSE.buildLook(model)
    end

    return model
end

local function toggleStand()
	if isStandActive then
		-- === DESATIVAR STAND ===
		isStandActive = false
		isAttacking = false
		activateBtn.Text = "Show"

		STAND_POSE.anim.play(nil)

		if currentStand then
			local root = currentStand:FindFirstChild("HumanoidRootPart")
			if root then
				root.Anchored = false
				TweenService:Create(root, TweenInfo.new(0.4, Enum.EasingStyle.Quad), {CFrame = character.HumanoidRootPart.CFrame}):Play()
			end
			for _, p in ipairs(currentStand:GetDescendants()) do
				if p:IsA("BasePart") then
					TweenService:Create(p, TweenInfo.new(0.4), {Transparency = 1}):Play()
				end
			end
			Debris:AddItem(currentStand, 0.6)
			currentStand = nil
		end

		HUD.show(barragemBtn, false)


	else
		-- === ATIVAR STAND (otimizado) ===
		isStandActive = true
		activateBtn.Text = "Rest"

		-- Som e speech bubble primeiro (não bloqueia nada)
		showSpeechBubble(81663476180868, "right", 2.5)
		local standActivateSound = Instance.new("Sound", workspace)
		standActivateSound.SoundId = "rbxassetid://136125935634681"
		standActivateSound.Volume = 2
		standActivateSound:Play()
		Debris:AddItem(standActivateSound, 5)

		HUD.show(barragemBtn, true)


		-- Cria o Stand com task.spawn para NÃO travar o clique
		task.spawn(function()
			currentStand = getStandModel()
			if not currentStand then return end

			currentStand.Parent = workspace

			local sHum = currentStand:FindFirstChildOfClass("Humanoid")
			local sRoot = currentStand:FindFirstChild("HumanoidRootPart")

			if sHum then
				sHum.PlatformStand = true
				sHum.AutoRotate = false
				sHum.HipHeight = 0
			end
			if sRoot then
				sRoot.Anchored = true
				sRoot.CFrame = character.HumanoidRootPart.CFrame * CFrame.new(STAND_OFFSET)
			end

			-- === REVELA O STAND MANTENDO AS CORES ORIGINAIS ===
			for _, p in ipairs(currentStand:GetDescendants()) do
				if p:IsA("BasePart") then
					-- NÃO força branco! Mantém a cor original do avatar
					if p.Name == "HumanoidRootPart" then
						p.Transparency = 1
						p.CastShadow = false
					else
						p.Transparency = 1  -- Começa invisível
						-- Tween suave para aparecer mantendo cor original
						TweenService:Create(p, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
							Transparency = p:GetAttribute("Shown") or 0
						}):Play()
					end
				elseif p:IsA("Decal") then
					p.Transparency = 1
					TweenService:Create(p, TweenInfo.new(0.45), {Transparency = 0}):Play()
				end
			end
		end)
	end
end

-- ==================== VFX SYSTEM ====================
local function createParticle(parent, props)
	local emitter = Instance.new("ParticleEmitter")
	for property, value in pairs(props) do
		emitter[property] = value
	end
	emitter.Parent = parent
	return emitter
end

local function EmitTimeStopVFX()
	local torso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	if not torso then return end

	local vfxAttachment = Instance.new("Attachment")
	vfxAttachment.Parent = torso
	vfxAttachment.Position = Vector3.new(0, 0, 0)

	-- Emissor 1
	local emitter1 = createParticle(vfxAttachment, {
		Texture = "rbxassetid://17391818367",
		Color = ColorSequence.new(Color3.fromRGB(255, 215, 0)),
		Lifetime = NumberRange.new(0.1, 0.3),
		Rate = 0,
		Rotation = NumberRange.new(0),
		RotSpeed = NumberRange.new(0),
		EmissionDirection = Enum.NormalId.Top,
		Speed = NumberRange.new(8),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 6),
			NumberSequenceKeypoint.new(0.2, 6.5),
			NumberSequenceKeypoint.new(0.75, 2.5),
			NumberSequenceKeypoint.new(1, 0)
		}),
		LightEmission = 1,
		Orientation = Enum.ParticleOrientation.FacingCamera,
		SpreadAngle = Vector2.new(360, 360),
		Shape = Enum.ParticleEmitterShape.Box,
		ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward,
		Brightness = 5,
		ZOffset = 0.05,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.95, 0),
			NumberSequenceKeypoint.new(1, 1)
		}),
		VelocityInheritance = 0,
		LockedToPart = false,
		Enabled = false
	})
	emitter1:Emit(10)

	-- Emissor 2
	local emitter2 = createParticle(vfxAttachment, {
		Texture = "rbxassetid://16511964424",
		Color = ColorSequence.new(Color3.fromRGB(255, 215, 0)),
		Lifetime = NumberRange.new(0.1, 0.3),
		Rate = 0,
		Rotation = NumberRange.new(0),
		RotSpeed = NumberRange.new(0),
		EmissionDirection = Enum.NormalId.Top,
		Speed = NumberRange.new(8),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 6),
			NumberSequenceKeypoint.new(0.2, 6.5),
			NumberSequenceKeypoint.new(0.75, 2.5),
			NumberSequenceKeypoint.new(1, 0)
		}),
		LightEmission = 1,
		Orientation = Enum.ParticleOrientation.FacingCamera,
		SpreadAngle = Vector2.new(360, 360),
		Shape = Enum.ParticleEmitterShape.Box,
		ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward,
		Brightness = 5,
		ZOffset = 0.05,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.95, 0),
			NumberSequenceKeypoint.new(1, 1)
		}),
		VelocityInheritance = 0,
		LockedToPart = false,
		Enabled = false
	})
	emitter2:Emit(10)

	task.wait(0.25)

	-- Emissor 3 (explosÃ£o dourada)
	local emitter3 = createParticle(vfxAttachment, {
		Texture = "rbxassetid://13161986324",
		Color = ColorSequence.new(Color3.fromRGB(255, 215, 0)),
		Lifetime = NumberRange.new(0.5, 1.5),
		Rate = 0,
		Speed = NumberRange.new(30, 50),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 5),
			NumberSequenceKeypoint.new(0.1, 6),
			NumberSequenceKeypoint.new(0.3, 3),
			NumberSequenceKeypoint.new(1, 0)
		}),
		LightEmission = 1,
		SpreadAngle = Vector2.new(360, 360),
		Shape = Enum.ParticleEmitterShape.Box,
		Brightness = 10,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.3),
			NumberSequenceKeypoint.new(0.5, 0.5),
			NumberSequenceKeypoint.new(1, 1)
		}),
		VelocityInheritance = 0,
		Enabled = false
	})
	emitter3:Emit(60)

	-- Emissor 4 (raio de luz subindo)
	local emitter4 = createParticle(vfxAttachment, {
		Texture = "rbxassetid://10335418884",
		Color = ColorSequence.new(Color3.fromRGB(255, 200, 0)),
		Lifetime = NumberRange.new(0.8, 2),
		Rate = 0,
		EmissionDirection = Enum.NormalId.Top,
		Speed = NumberRange.new(20, 35),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 4),
			NumberSequenceKeypoint.new(0.08, 5),
			NumberSequenceKeypoint.new(0.1, 3),
			NumberSequenceKeypoint.new(0.75, 2),
			NumberSequenceKeypoint.new(1, 0)
		}),
		LightEmission = 0.9,
		SpreadAngle = Vector2.new(360, 360),
		Shape = Enum.ParticleEmitterShape.Box,
		Brightness = 15,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.5),
			NumberSequenceKeypoint.new(0.5, 0.5),
			NumberSequenceKeypoint.new(1, 1)
		}),
		VelocityInheritance = 0,
		Enabled = false
	})
	emitter4:Emit(80)

	-- Emissor 5 (brilho final)
	local emitter5 = createParticle(vfxAttachment, {
		Texture = "rbxassetid://13161986324",
		Color = ColorSequence.new(Color3.fromRGB(255, 220, 50)),
		Lifetime = NumberRange.new(0.3, 1),
		Rate = 0,
		Speed = NumberRange.new(25, 45),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.1, 5),
			NumberSequenceKeypoint.new(0.35, 4),
			NumberSequenceKeypoint.new(0.75, 3),
			NumberSequenceKeypoint.new(1, 0)
		}),
		LightEmission = 0.9,
		SpreadAngle = Vector2.new(360, 360),
		Shape = Enum.ParticleEmitterShape.Box,
		Brightness = 15,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(1, 0)
		}),
		VelocityInheritance = 0,
		Enabled = false
	})
	emitter5:Emit(40)

	task.delay(2, function()
		if vfxAttachment then vfxAttachment:Destroy() end
	end)
end

-- ==================== VFX COMPLETO DE SANGUE NO ALVO (18 EMISSORES - COMPLETO) ====================
local function EmitBloodVFX(character)
	if not character then return end
	local torso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	if not torso then return end

	local vfxAttachment = Instance.new("Attachment")
	vfxAttachment.Parent = torso
	vfxAttachment.Position = Vector3.new(0, 0, 0)

	local emitter1 = createParticle(vfxAttachment, {
		Texture = "rbxassetid://72464786650138", Color = ColorSequence.new(Color3.fromRGB(116, 0, 0)),
		Lifetime = NumberRange.new(0.5, 1), Rate = 0, Rotation = NumberRange.new(90), RotSpeed = NumberRange.new(0),
		EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(12),
		Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.819672), NumberSequenceKeypoint.new(1, 0)}),
		LightEmission = 0, Orientation = Enum.ParticleOrientation.VelocityParallel,
		SpreadAngle = Vector2.new(90, 90), Shape = Enum.ParticleEmitterShape.Box,
		ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward, Brightness = 1, ZOffset = 0,
		Squash = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0)}),
		Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0)}),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
		VelocityInheritance = 0, LockedToPart = false, Enabled = false
	})
	emitter1:Emit(3)

	local emitter2 = createParticle(vfxAttachment, {
		Texture = "http://www.roblox.com/asset/?id=13975880803", Color = ColorSequence.new(Color3.fromRGB(116, 0, 0)),
		Lifetime = NumberRange.new(0.5, 1), Rate = 0, Rotation = NumberRange.new(90), RotSpeed = NumberRange.new(0),
		EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(12),
		Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.819672), NumberSequenceKeypoint.new(1, 0)}),
		LightEmission = 0, Orientation = Enum.ParticleOrientation.VelocityParallel,
		SpreadAngle = Vector2.new(90, 90), Shape = Enum.ParticleEmitterShape.Box,
		ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward, Brightness = 1, ZOffset = 0,
		Squash = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0)}),
		Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0)}),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
		VelocityInheritance = 0, LockedToPart = false, Enabled = false
	})
	emitter2:Emit(3)

	local emitter3 = createParticle(vfxAttachment, {
		Texture = "rbxassetid://11362424823", Color = ColorSequence.new(Color3.fromRGB(116, 0, 0)),
		Lifetime = NumberRange.new(0.5, 1), Rate = 0, Rotation = NumberRange.new(90), RotSpeed = NumberRange.new(0),
		EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(12),
		Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.819672), NumberSequenceKeypoint.new(1, 0)}),
		LightEmission = -1, Orientation = Enum.ParticleOrientation.VelocityParallel,
		SpreadAngle = Vector2.new(90, 90), Shape = Enum.ParticleEmitterShape.Box,
		ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward, Brightness = 1, ZOffset = 0,
		Squash = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0)}),
		Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0)}),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
		VelocityInheritance = 0, LockedToPart = false, Enabled = false
	})
	emitter3:Emit(3)

	local emitter4 = createParticle(vfxAttachment, {
		Texture = "rbxassetid://75151371642650", Color = ColorSequence.new(Color3.fromRGB(116, 0, 0)),
		Lifetime = NumberRange.new(1, 2), Rate = 0, Rotation = NumberRange.new(0), RotSpeed = NumberRange.new(0),
		EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(3, 5),
		Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 2.45902), NumberSequenceKeypoint.new(1, 2.73224)}),
		LightEmission = 0, Orientation = Enum.ParticleOrientation.VelocityParallel,
		SpreadAngle = Vector2.new(90, 90), Shape = Enum.ParticleEmitterShape.Box,
		ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward, Brightness = 2, ZOffset = 0,
		Squash = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0)}),
		Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.192383, 0.448087), NumberSequenceKeypoint.new(1, 1)}),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
		VelocityInheritance = 0, LockedToPart = false, Enabled = false
	})
	emitter4:Emit(3)

	local emitter5 = createParticle(vfxAttachment, {
		Texture = "rbxassetid://16924746286", Color = ColorSequence.new(Color3.fromRGB(116, 0, 0)),
		Lifetime = NumberRange.new(1, 2), Rate = 0, Rotation = NumberRange.new(-360, 360), RotSpeed = NumberRange.new(0),
		EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(1, 3),
		Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 2.45902), NumberSequenceKeypoint.new(1, 2.73224)}),
		LightEmission = 0, Orientation = Enum.ParticleOrientation.FacingCamera,
		SpreadAngle = Vector2.new(90, 90), Shape = Enum.ParticleEmitterShape.Box,
		ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward, Brightness = 2, ZOffset = 0,
		Squash = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0)}),
		Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.192383, 0.448087), NumberSequenceKeypoint.new(1, 1)}),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
		VelocityInheritance = 0, LockedToPart = false, Enabled = false
	})
	emitter5:Emit(3)

	local emitter6 = createParticle(vfxAttachment, {
		Texture = "rbxassetid://132510741799481", Color = ColorSequence.new(Color3.fromRGB(116, 0, 0)),
		Lifetime = NumberRange.new(1, 2), Rate = 0, Rotation = NumberRange.new(-360, 360), RotSpeed = NumberRange.new(0),
		EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(3, 6),
		Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 2.45902), NumberSequenceKeypoint.new(1, 2.73224)}),
		LightEmission = -1, Orientation = Enum.ParticleOrientation.FacingCamera,
		SpreadAngle = Vector2.new(90, 90), Shape = Enum.ParticleEmitterShape.Box,
		ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward, Brightness = 2, ZOffset = 0,
		Squash = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0)}),
		Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.192383, 0.448087), NumberSequenceKeypoint.new(1, 1)}),
		FlipbookLayout = Enum.ParticleFlipbookLayout.None, FlipbookMode = Enum.ParticleFlipbookMode.Loop,
		VelocityInheritance = 0, LockedToPart = false, Enabled = false
	})
	emitter6:Emit(3)

	local emitter7 = createParticle(vfxAttachment, {
		Texture = "rbxassetid://18707464177", Color = ColorSequence.new(Color3.fromRGB(85, 0, 0)),
		Lifetime = NumberRange.new(0.5), Rate = 0, Rotation = NumberRange.new(-360, 360), RotSpeed = NumberRange.new(0),
		EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(0.01),
		Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 2.89617), NumberSequenceKeypoint.new(1, 4.37158)}),
		LightEmission = 0, Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
		SpreadAngle = Vector2.new(1000, -1000), Shape = Enum.ParticleEmitterShape.Box,
		ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward, Brightness = 2, ZOffset = 0,
		Squash = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0)}),
		Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0)}),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
		VelocityInheritance = 0, LockedToPart = false, Enabled = false
	})
	emitter7:Emit(3)

	local emitter8 = createParticle(vfxAttachment, {
		Texture = "rbxassetid://15694384576", Color = ColorSequence.new(Color3.fromRGB(255, 255, 255)),
		Lifetime = NumberRange.new(0.25), Rate = 0, Rotation = NumberRange.new(-360, 360), RotSpeed = NumberRange.new(0),
		EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(0.01),
		Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 2.51366), NumberSequenceKeypoint.new(1, 6.72131)}),
		LightEmission = -2, Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
		SpreadAngle = Vector2.new(1000, -1000), Shape = Enum.ParticleEmitterShape.Box,
		ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward, Brightness = 0, ZOffset = -2,
		Squash = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0)}),
		Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)}),
		FlipbookLayout = Enum.ParticleFlipbookLayout.None, FlipbookMode = Enum.ParticleFlipbookMode.Loop,
		VelocityInheritance = 0, LockedToPart = false, Enabled = false
	})
	emitter8:Emit(3)

	local emitter9 = createParticle(vfxAttachment, {
		Texture = "rbxassetid://16892272385", Color = ColorSequence.new(Color3.fromRGB(255, 255, 255)),
		Lifetime = NumberRange.new(0.25), Rate = 0, Rotation = NumberRange.new(-360, 360), RotSpeed = NumberRange.new(0),
		EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(0.01),
		Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 2.51366), NumberSequenceKeypoint.new(1, 6.72131)}),
		LightEmission = -2, Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
		SpreadAngle = Vector2.new(1000, -1000), Shape = Enum.ParticleEmitterShape.Box,
		ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward, Brightness = 0, ZOffset = -2,
		Squash = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0)}),
		Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)}),
		FlipbookLayout = Enum.ParticleFlipbookLayout.None, FlipbookMode = Enum.ParticleFlipbookMode.Loop,
		VelocityInheritance = 0, LockedToPart = false, Enabled = false
	})
	emitter9:Emit(3)

	local emitter10 = createParticle(vfxAttachment, {
		Texture = "rbxassetid://15694384576", Color = ColorSequence.new(Color3.fromRGB(255, 255, 255)),
		Lifetime = NumberRange.new(0.25), Rate = 0, Rotation = NumberRange.new(-360, 360), RotSpeed = NumberRange.new(0),
		EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(0.01),
		Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 2.51366), NumberSequenceKeypoint.new(1, 6.72131)}),
		LightEmission = 1, Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
		SpreadAngle = Vector2.new(1000, -1000), Shape = Enum.ParticleEmitterShape.Box,
		ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward, Brightness = 1, ZOffset = -2,
		Squash = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0)}),
		Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)}),
		FlipbookLayout = Enum.ParticleFlipbookLayout.None, FlipbookMode = Enum.ParticleFlipbookMode.Loop,
		VelocityInheritance = 0, LockedToPart = false, Enabled = false
	})
	emitter10:Emit(3)

	local emitter11 = createParticle(vfxAttachment, {
		Texture = "rbxassetid://16892272385", Color = ColorSequence.new(Color3.fromRGB(255, 255, 255)),
		Lifetime = NumberRange.new(0.25), Rate = 0, Rotation = NumberRange.new(-360, 360), RotSpeed = NumberRange.new(0),
		EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(0.01),
		Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 2.51366), NumberSequenceKeypoint.new(1, 6.72131)}),
		LightEmission = 1, Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
		SpreadAngle = Vector2.new(1000, -1000), Shape = Enum.ParticleEmitterShape.Box,
		ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward, Brightness = 1, ZOffset = -2,
		Squash = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0)}),
		Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)}),
		FlipbookLayout = Enum.ParticleFlipbookLayout.None, FlipbookMode = Enum.ParticleFlipbookMode.Loop,
		VelocityInheritance = 0, LockedToPart = false, Enabled = false
	})
	emitter11:Emit(3)

	local emitter12 = createParticle(vfxAttachment, {
		Texture = "rbxassetid://14850595833", Color = ColorSequence.new(Color3.fromRGB(255, 255, 255)),
		Lifetime = NumberRange.new(0.25, 2), Rate = 0, Rotation = NumberRange.new(-360, 360), RotSpeed = NumberRange.new(25),
		EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(0.01),
		Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 4.42623), NumberSequenceKeypoint.new(1, 5.68306)}),
		LightEmission = 0, Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
		SpreadAngle = Vector2.new(1000, -1000), Shape = Enum.ParticleEmitterShape.Box,
		ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward, Brightness = 1, ZOffset = 0,
		Squash = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0)}),
		Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.304005, 0.661202), NumberSequenceKeypoint.new(1, 1)}),
		FlipbookLayout = Enum.ParticleFlipbookLayout.None, FlipbookMode = Enum.ParticleFlipbookMode.Loop,
		VelocityInheritance = 0, LockedToPart = false, Enabled = false
	})
	emitter12:Emit(3)

	local emitter13 = createParticle(vfxAttachment, {
		Texture = "rbxassetid://16034294138", Color = ColorSequence.new(Color3.fromRGB(255, 255, 255)),
		Lifetime = NumberRange.new(1, 2), Rate = 0, Rotation = NumberRange.new(-360, 360), RotSpeed = NumberRange.new(25),
		EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(0.01),
		Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 4.42623), NumberSequenceKeypoint.new(1, 5.68306)}),
		LightEmission = 0, Orientation = Enum.ParticleOrientation.VelocityParallel,
		SpreadAngle = Vector2.new(1000, -1000), Shape = Enum.ParticleEmitterShape.Box,
		ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward, Brightness = 1, ZOffset = 0,
		Squash = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0)}),
		Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.301379, 0.863388), NumberSequenceKeypoint.new(1, 1)}),
		FlipbookLayout = Enum.ParticleFlipbookLayout.None, FlipbookMode = Enum.ParticleFlipbookMode.Loop,
		VelocityInheritance = 0, LockedToPart = false, Enabled = false
	})
	emitter13:Emit(3)

	local emitter14 = createParticle(vfxAttachment, {
		Texture = "rbxassetid://14850595833", Color = ColorSequence.new(Color3.fromRGB(255, 255, 255)),
		Lifetime = NumberRange.new(0.25, 2), Rate = 0, Rotation = NumberRange.new(-360, 360), RotSpeed = NumberRange.new(25),
		EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(0.01),
		Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 4.42623), NumberSequenceKeypoint.new(1, 5.68306)}),
		LightEmission = 0, Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
		SpreadAngle = Vector2.new(1000, -1000), Shape = Enum.ParticleEmitterShape.Box,
		ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward, Brightness = 0, ZOffset = 0,
		Squash = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0)}),
		Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.304005, 0.661202), NumberSequenceKeypoint.new(1, 1)}),
		FlipbookLayout = Enum.ParticleFlipbookLayout.None, FlipbookMode = Enum.ParticleFlipbookMode.Loop,
		VelocityInheritance = 0, LockedToPart = false, Enabled = false
	})
	emitter14:Emit(3)

	local emitter15 = createParticle(vfxAttachment, {
		Texture = "rbxassetid://108577877866926", Color = ColorSequence.new(Color3.fromRGB(255, 255, 255)),
		Lifetime = NumberRange.new(2.25, 3), Rate = 0, Rotation = NumberRange.new(-360, 360), RotSpeed = NumberRange.new(25),
		EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(0.01),
		Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 4.42623), NumberSequenceKeypoint.new(1, 5.68306)}),
		LightEmission = 0, Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
		SpreadAngle = Vector2.new(1000, -1000), Shape = Enum.ParticleEmitterShape.Box,
		ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward, Brightness = 0, ZOffset = 0,
		Squash = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0)}),
		Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.302035, 0.814208), NumberSequenceKeypoint.new(1, 1)}),
		FlipbookLayout = Enum.ParticleFlipbookLayout.None, FlipbookMode = Enum.ParticleFlipbookMode.Loop,
		VelocityInheritance = 0, LockedToPart = false, Enabled = false
	})
	emitter15:Emit(3)

	local emitter16 = createParticle(vfxAttachment, {
		Texture = "rbxassetid://108577877866926", Color = ColorSequence.new(Color3.fromRGB(255, 255, 255)),
		Lifetime = NumberRange.new(2.25, 3), Rate = 0, Rotation = NumberRange.new(-360, 360), RotSpeed = NumberRange.new(25),
		EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(0.01),
		Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 4.42623), NumberSequenceKeypoint.new(1, 5.68306)}),
		LightEmission = 0, Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
		SpreadAngle = Vector2.new(1000, -1000), Shape = Enum.ParticleEmitterShape.Box,
		ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward, Brightness = 1, ZOffset = 0,
		Squash = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0)}),
		Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.302035, 0.814208), NumberSequenceKeypoint.new(1, 1)}),
		FlipbookLayout = Enum.ParticleFlipbookLayout.None, FlipbookMode = Enum.ParticleFlipbookMode.Loop,
		VelocityInheritance = 0, LockedToPart = false, Enabled = false
	})
	emitter16:Emit(3)

	local emitter17 = createParticle(vfxAttachment, {
		Texture = "rbxassetid://14550142746", Color = ColorSequence.new(Color3.fromRGB(116, 0, 0)),
		Lifetime = NumberRange.new(0.5, 1), Rate = 0, Rotation = NumberRange.new(-360, 360), RotSpeed = NumberRange.new(0),
		EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(3, 6),
		Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 2.45902), NumberSequenceKeypoint.new(1, 2.73224)}),
		LightEmission = -2, Orientation = Enum.ParticleOrientation.FacingCamera,
		SpreadAngle = Vector2.new(90, 90), Shape = Enum.ParticleEmitterShape.Box,
		ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward, Brightness = 3, ZOffset = 0,
		Squash = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0)}),
		Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.192383, 0.448087), NumberSequenceKeypoint.new(1, 1)}),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
		VelocityInheritance = 0, LockedToPart = false, Enabled = false
	})
	emitter17:Emit(3)

	local emitter18 = createParticle(vfxAttachment, {
		Texture = "rbxassetid://135489336329641", Color = ColorSequence.new(Color3.fromRGB(116, 0, 0)),
		Lifetime = NumberRange.new(1, 2), Rate = 0, Rotation = NumberRange.new(-360, 360), RotSpeed = NumberRange.new(0),
		EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(1, 3),
		Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 2.45902), NumberSequenceKeypoint.new(1, 2.73224)}),
		LightEmission = 0, Orientation = Enum.ParticleOrientation.FacingCamera,
		SpreadAngle = Vector2.new(90, 90), Shape = Enum.ParticleEmitterShape.Box,
		ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward, Brightness = 2, ZOffset = 0,
		Squash = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0)}),
		Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.192383, 0.448087), NumberSequenceKeypoint.new(1, 1)}),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
		VelocityInheritance = 0, LockedToPart = false, Enabled = false
	})
	emitter18:Emit(3)

	task.delay(2, function()
		if vfxAttachment then vfxAttachment:Destroy() end
	end)
end

-- ==================== MESH DA FACA (ORIGINAL) ====================
local KNIFE_MESH_ID = "rbxassetid://15945983658"
local KNIFE_TEXTURE_ID = "rbxassetid://15946012483"
local KNIFE_MESH_SCALE = Vector3.new(1.25, 1.25, 1.85)

-- Rotação original da faca: em voo/cravada (target = frente) e na mão (target = dedos)
local function knifeAlign(target)
    if target.Y < -0.5 then
        return CFrame.Angles(math.rad(90), 0, 0)             -- na mão
    end
    return CFrame.Angles(math.rad(12), math.rad(-175), 0)    -- em voo / cravada
end

local function applyKnifeMesh(part)
    local m = Instance.new("SpecialMesh")
    m.MeshType = Enum.MeshType.FileMesh
    m.MeshId = KNIFE_MESH_ID
    m.TextureId = KNIFE_TEXTURE_ID
    m.Scale = KNIFE_MESH_SCALE
    m.Parent = part
    return m
end

-- ==================== PROCESSAMENTO DE MOVIMENTO DA FACA (ANTI-DUPLICADO FORTE) ====================
local function processKnifeMovement(knife, shootDir)
    if not knife or not knife.Parent then return end
    
    local lastPosition = knife.Position
    local movementConnection
    movementConnection = RunService.RenderStepped:Connect(function()
        if not knife or not knife.Parent then
            if movementConnection then movementConnection:Disconnect() end
            return
        end
        
        if knife.Anchored then
            lastPosition = knife.Position
            return
        end
        
        local currentPosition = knife.Position
        local direction = (currentPosition - lastPosition)
        local distance = direction.Magnitude
        
        if distance > 0.05 then
            local raycastParams = RaycastParams.new()
            raycastParams.FilterDescendantsInstances = {character, currentStand or {}}
            raycastParams.FilterType = Enum.RaycastFilterType.Exclude
            
            local steps = math.ceil(distance / 0.5)
            local stepDirection = direction.Unit * (distance / steps)
            
            for step = 1, steps do
                local rayOrigin = lastPosition + (stepDirection * (step - 1))
                local rayResult = workspace:Raycast(rayOrigin, stepDirection, raycastParams)
                
                if rayResult then
                    local hitPart = rayResult.Instance
                    local hitHum = hitPart.Parent:FindFirstChildOfClass("Humanoid")
                    
                    if hitHum and hitHum.Parent ~= character and hitHum.Parent ~= currentStand then
                        hitHum:TakeDamage(18)
                        
                        -- Som normal de acerto
                        local hitSound = Instance.new("Sound", workspace)
                        hitSound.SoundId = ASSETS.KNIFE_HIT_SOUND
                        hitSound.Volume = 1.0
                        hitSound:Play()
                        Debris:AddItem(hitSound, 2)

                        -- Faca cravada
                        local stuckKnife = Instance.new("Part", workspace)
                        stuckKnife.Name = "StuckKnife"
                        stuckKnife.Size = Vector3.new(1, 1, 1)
                        stuckKnife.CanCollide = false
                        stuckKnife.Anchored = true
                        stuckKnife.CFrame = CFrame.lookAt(rayResult.Position, rayResult.Position + direction.Unit) * knifeAlign(Vector3.new(0, 0, -1))
                        stuckKnife.Transparency = 0
                        stuckKnife.Color = Color3.fromRGB(255, 255, 255)
                        
                        applyKnifeMesh(stuckKnife)
                        
                        local stickWeld = Instance.new("WeldConstraint", stuckKnife)
                        stickWeld.Part0 = stuckKnife
                        stickWeld.Part1 = hitPart
                        
                        Debris:AddItem(stuckKnife, 3.5)
                        
                        -- ====================== KILL CONFIRM ANTI-DUPLICADO ======================
                        local now = tick()
                        if hitHum.Health <= 0 and (now - lastKillConfirmTime) > KILL_CONFIRM_COOLDOWN then
                            lastKillConfirmTime = now
                            
                            showSpeechBubble("92536008979873", "right", 3, character.Head)
                            
                            local dioKillSound = Instance.new("Sound", workspace)
                            dioKillSound.SoundId = "rbxassetid://110578259527952"
                            dioKillSound.Volume = 1.6
                            dioKillSound:Play()
                            Debris:AddItem(dioKillSound, 4)
                            
                            cameraShake(0.6, 2.5)
                        end
                        -- =========================================================================
                        
                        EmitBloodVFX(hitPart.Parent)
                        
                        if movementConnection then movementConnection:Disconnect() end
                        knife:Destroy()
                        return
                    end
                end
            end
        end
        
        lastPosition = currentPosition
    end)
end

-- ==================== SISTEMA DE COOLDOWN VISUAL JOJO ====================
local function showCooldownOnButton(button, abilityName)
	HUD.cooldown(button, COOLDOWNS[abilityName])
end

-- ==================== SISTEMA ANTI-SPAM (BLOQUEIO IMEDIATO) ====================
local isAbilityLocked = {
    Barragem = false,
    Knife = false,
    TimeStop = false,
    RoadRoller = false
}

-- Função que bloqueia imediatamente e libera após cooldown
local function lockAbility(abilityName)
    if isAbilityLocked[abilityName] then return false end
    
    -- Bloqueia IMEDIATAMENTE
    isAbilityLocked[abilityName] = true
    
    -- Agenda liberação após o cooldown
    task.delay(COOLDOWNS[abilityName], function()
        isAbilityLocked[abilityName] = false
    end)
    
    return true
end

-- Função de verificação aprimorada
local function canUseStrict(abilityName)
    -- Verifica se a habilidade está bloqueada
    if isAbilityLocked[abilityName] then
        return false
    end
    
    -- Verifica cooldown normal
    local currentTime = tick()
    if currentTime - lastUsed[abilityName] < COOLDOWNS[abilityName] then
        return false
    end
    
    return true
end

-- ============================================================
-- ⏱️ CONGELAMENTO DO TIME STOP (portado do Sandevistan)
-- Ao ativar: tudo no mundo para (peças soltas, outros jogadores/NPCs, animações,
-- partículas, rastros, beams, vídeos, sons, imagens/decals/luzes/GUIs no mundo).
-- Ao desativar: o mundo volta aos poucos, em lotes por frame (sem pico de FPS).
-- NÃO congela: seu boneco, seu Stand, facas, Road Roller e o que o próprio script
-- cria (efeitos, sons, balões). Tudo local (só na sua tela).
-- Tudo fica dentro da tabela TimeFreeze (não cria locals novos no topo do script).
-- ============================================================
local TimeFreeze = {
    Active = false,
    Radius = math.huge,      -- raio (studs) do congelamento; math.huge = mundo inteiro
    FreezeNew = false,       -- congelar também o que NASCE depois (desligado: efeitos/facas do script nascem livres)
    PriorityRadii = {60, 150, 320}, -- congela PRIMEIRO o que está perto de você (no mesmo frame)
    PriorityBudget = 0.012,
    PriorityMaxParts = 4000,
    FastScanFrames = 12,
    FastScanBudget = 0.008,
    ScanBudget = 0.003,
    ReleaseBudget = 0.0015,
    Parts = {}, Anims = {}, Emitters = {}, Trails = {}, Beams = {},
    Kinds = {ParticleEmitter = "emitter", Fire = "emitter", Smoke = "emitter", Sparkles = "emitter", Trail = "trail", Beam = "beam", Animator = "animator", Sound = "sound"},
    TrailFrozenLifetime = 3600,
    Videos = {},
    Props = {},
    PropEnforce = {},
    PropIndex = 1,
    PropConn = nil,
    PropBudget = 0.002,
    PropPartMax = 6000,
    PropPartCount = 0,
    PropList = {},
    PartProps = {"Transparency", "Color", "Size"},
    -- nomes de coisas criadas por este script (e seus filhos) que nunca congelam
    IgnoreNames = {DioKnife = true, DioKnifeProp = true, RoadRoller = true, JojoSpeechBubble = true, TS_Effect = true, TS_Bloom = true, CineFX = true},
    Created = setmetatable({}, {__mode = "k"}), -- tudo que nasceu entre o clique e o congelamento (efeitos/sons do script)
    PreConn = nil,
    Sounds = {},
    AnimatorConns = {},
    Conns = {},
    ScanConn = nil, ReleaseConn = nil, EnforceConn = nil, AddedConn = nil,
    Locks = {},
    LockCount = 0,
    LockMax = 4000,
    LockRadii = {80, 200, 400},
    Debug = false,
    EnforceBudget = 0.0015,
    Enforce = {},
    EnforceIndex = 1,
    Queue = nil,
    QueueIndex = 1,
}

function TimeFreeze.Root()
    return character and character:FindFirstChild("HumanoidRootPart")
end

function TimeFreeze.IsMine(inst)
    if character and inst:IsDescendantOf(character) then return true end
    if currentStand and inst:IsDescendantOf(currentStand) then return true end
    return false
end

function TimeFreeze.IsIgnored(inst)
    if TimeFreeze.Created[inst] or TimeFreeze.IsMine(inst) then return true end
    local p = inst.Parent
    while p and p ~= workspace do
        if TimeFreeze.Created[p] or TimeFreeze.IgnoreNames[p.Name] then return true end
        p = p.Parent
    end
    if TimeFreeze.IgnoreNames[inst.Name] then return true end
    return false
end

-- começa a anotar o que o PRÓPRIO script cria entre o clique e o congelamento (som, balão, efeitos)
function TimeFreeze.Begin()
    if TimeFreeze.PreConn then TimeFreeze.PreConn:Disconnect() end
    TimeFreeze.Created = setmetatable({}, {__mode = "k"})
    TimeFreeze.PreConn = workspace.DescendantAdded:Connect(function(inst)
        TimeFreeze.Created[inst] = true
    end)
end

-- Trava o CFrame: peças ancoradas movidas pelo servidor voltam pra posição de quando o tempo parou
function TimeFreeze.Lock(part)
    if TimeFreeze.Locks[part] or TimeFreeze.LockCount >= TimeFreeze.LockMax then return end
    local saved = part.CFrame
    TimeFreeze.LockCount += 1
    TimeFreeze.Locks[part] = part:GetPropertyChangedSignal("CFrame"):Connect(function()
        if TimeFreeze.Active and part.CFrame ~= saved then
            part.CFrame = saved
        end
    end)
end

function TimeFreeze.FreezePart(part)
    if part.Anchored or part:IsA("Terrain") then return end
    if TimeFreeze.IsIgnored(part) then return end
    local root = TimeFreeze.Root()
    local myRoot = root and root.AssemblyRootPart
    if myRoot and part.AssemblyRootPart == myRoot then return end
    if TimeFreeze.Radius < math.huge and root and (part.Position - root.Position).Magnitude > TimeFreeze.Radius then return end
    TimeFreeze.Parts[part] = true
    part.Anchored = true
    table.insert(TimeFreeze.Enforce, {"part", part})
    TimeFreeze.Lock(part)
end

function TimeFreeze.FreezeTrack(track)
    if TimeFreeze.Anims[track] == nil then
        TimeFreeze.Anims[track] = track.Speed
        table.insert(TimeFreeze.Enforce, {"anim", track})
    end
    track:AdjustSpeed(0)
end

function TimeFreeze.FreezeAnimator(animator)
    if TimeFreeze.IsIgnored(animator) then return end
    for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
        pcall(TimeFreeze.FreezeTrack, track)
    end
    if not TimeFreeze.AnimatorConns[animator] then
        TimeFreeze.AnimatorConns[animator] = animator.AnimationPlayed:Connect(function(track)
            if TimeFreeze.Active then pcall(TimeFreeze.FreezeTrack, track) end
        end)
    end
end

function TimeFreeze.FreezeEmitter(emitter)
    if TimeFreeze.IsIgnored(emitter) then return end
    if TimeFreeze.Emitters[emitter] == nil then
        TimeFreeze.Emitters[emitter] = emitter.TimeScale
        emitter.TimeScale = 0
        table.insert(TimeFreeze.Enforce, {"emitter", emitter})
    end
end

-- Trail: sem peça se mexendo não nasce segmento novo; Lifetime enorme impede os existentes de sumir
function TimeFreeze.FreezeTrail(trail)
    if TimeFreeze.IsIgnored(trail) then return end
    if TimeFreeze.Trails[trail] == nil then
        TimeFreeze.Trails[trail] = trail.Lifetime
        trail.Lifetime = TimeFreeze.TrailFrozenLifetime
        table.insert(TimeFreeze.Enforce, {"trail", trail})
    end
end

-- Beam: a textura que rola (TextureSpeed) para
function TimeFreeze.FreezeBeam(beam)
    if TimeFreeze.IsIgnored(beam) then return end
    if TimeFreeze.Beams[beam] == nil then
        TimeFreeze.Beams[beam] = beam.TextureSpeed
        beam.TextureSpeed = 0
        table.insert(TimeFreeze.Enforce, {"beam", beam})
    end
end

-- VÍDEO (VideoFrame em SurfaceGui): pausa
function TimeFreeze.FreezeVideo(video)
    if TimeFreeze.Videos[video] == nil then
        TimeFreeze.Videos[video] = video.Playing
        video:Pause()
        table.insert(TimeFreeze.Enforce, {"video", video})
    end
end

-- PROPRIEDADES TRAVADAS: imagens, decals, texturas, luzes, highlights, GUIs no mundo e VFX feito de peça.
function TimeFreeze.FreezeProps(inst, list)
    if TimeFreeze.Props[inst] or not list then return end
    local orig = {}
    for _, prop in ipairs(list) do
        local o = inst
        local ok, v = pcall(function() return o[prop] end)
        if ok then orig[prop] = v end
    end
    TimeFreeze.Props[inst] = {orig = orig, want = {}}
    table.insert(TimeFreeze.PropEnforce, inst)
end

function TimeFreeze.FreezePartProps(part)
    if TimeFreeze.Props[part] or TimeFreeze.PropPartCount >= TimeFreeze.PropPartMax then return end
    if part.CanCollide or part.Transparency >= 1 or part:IsA("Terrain") then return end
    if TimeFreeze.IsIgnored(part) then return end
    TimeFreeze.PropPartCount += 1
    TimeFreeze.FreezeProps(part, TimeFreeze.PartProps)
end

function TimeFreeze.EnforceProps(inst, rec)
    local o = inst
    for prop, v in pairs(rec.orig) do
        local cur = o[prop]
        if cur ~= v then
            rec.want[prop] = cur
            o[prop] = v
        end
    end
end

function TimeFreeze.InitProps()
    local L = TimeFreeze.PropList
    local gui = {"Visible", "Position", "Size", "Rotation", "BackgroundTransparency", "BackgroundColor3"}
    local function with(extra)
        local t = table.clone(gui)
        for _, p in ipairs(extra) do table.insert(t, p) end
        return t
    end
    L.Frame, L.ScrollingFrame, L.CanvasGroup = gui, gui, gui
    L.ImageLabel = with({"Image", "ImageTransparency", "ImageColor3", "ImageRectOffset", "ImageRectSize"})
    L.ImageButton = L.ImageLabel
    L.TextLabel = with({"Text", "TextTransparency", "TextColor3", "TextStrokeTransparency"})
    L.TextButton = L.TextLabel
    L.UIGradient = {"Enabled", "Offset", "Rotation", "Transparency", "Color"}
    L.UIStroke = {"Transparency", "Color", "Thickness"}
    L.Decal = {"Texture", "Transparency", "Color3"}
    L.Texture = {"Texture", "Transparency", "Color3", "OffsetStudsU", "OffsetStudsV", "StudsPerTileU", "StudsPerTileV"}
    L.PointLight = {"Enabled", "Brightness", "Range", "Color"}
    L.SpotLight = {"Enabled", "Brightness", "Range", "Angle", "Color"}
    L.SurfaceLight = L.SpotLight
    L.Highlight = {"Enabled", "FillTransparency", "OutlineTransparency", "FillColor", "OutlineColor"}
    L.SurfaceGui = {"Enabled"}
    L.BillboardGui = {"Enabled", "Size", "StudsOffset"}
    for cn in pairs(L) do TimeFreeze.Kinds[cn] = "props" end
    TimeFreeze.Kinds.VideoFrame = "video"
end
TimeFreeze.InitProps()

-- watch = true: se o som ainda não está tocando (acabou de nascer), pausa assim que começar
function TimeFreeze.FreezeSound(snd, watch)
    if TimeFreeze.IsIgnored(snd) then return end
    if snd.IsPlaying then
        if not TimeFreeze.Sounds[snd] then
            TimeFreeze.Sounds[snd] = true
            snd:Pause()
            table.insert(TimeFreeze.Enforce, {"sound", snd})
        end
    elseif watch then
        table.insert(TimeFreeze.Conns, snd.Played:Connect(function()
            if TimeFreeze.Active and not TimeFreeze.IsIgnored(snd) then
                pcall(TimeFreeze.FreezeSound, snd)
            end
        end))
    end
end

function TimeFreeze.Process(inst)
    if inst:IsA("BasePart") then
        TimeFreeze.FreezePart(inst)
        TimeFreeze.FreezePartProps(inst)
        return
    end
    local k = TimeFreeze.Kinds[inst.ClassName]
    if k == "props" then
        if not TimeFreeze.IsIgnored(inst) then
            TimeFreeze.FreezeProps(inst, TimeFreeze.PropList[inst.ClassName])
        end
    elseif k == "video" then
        TimeFreeze.FreezeVideo(inst)
    elseif k == "emitter" then
        TimeFreeze.FreezeEmitter(inst)
    elseif k == "trail" then
        TimeFreeze.FreezeTrail(inst)
    elseif k == "beam" then
        TimeFreeze.FreezeBeam(inst)
    elseif k == "animator" then
        TimeFreeze.FreezeAnimator(inst)
    elseif k == "sound" then
        TimeFreeze.FreezeSound(inst)
    end
end

-- aplica a restauração de 1 item da fila
function TimeFreeze.RestoreEntry(e)
    local kind, inst, value = e[1], e[2], e[3]
    if kind == "sound" then
        if inst.Parent then inst:Resume() end
    elseif kind == "anim" then
        if inst.IsPlaying then inst:AdjustSpeed(value) end
    elseif kind == "emitter" then
        if inst.Parent then inst.TimeScale = value end
    elseif kind == "trail" then
        if inst.Parent then inst.Lifetime = value end
    elseif kind == "beam" then
        if inst.Parent then inst.TextureSpeed = value end
    elseif kind == "video" then
        if inst.Parent and value then inst:Play() end
    elseif kind == "props" then
        if inst.Parent then
            local o = inst
            for prop, v in pairs(value) do pcall(function() o[prop] = v end) end
        end
    elseif kind == "part" then
        if inst.Parent then inst.Anchored = false end
    end
end

-- termina na hora o que ainda estiver sendo solto (usado se o Time Stop reativar)
function TimeFreeze.FlushRelease()
    if TimeFreeze.ReleaseConn then
        TimeFreeze.ReleaseConn:Disconnect()
        TimeFreeze.ReleaseConn = nil
    end
    local q = TimeFreeze.Queue
    if q then
        for i = TimeFreeze.QueueIndex, #q do
            if q[i] then pcall(TimeFreeze.RestoreEntry, q[i]) end
        end
    end
    TimeFreeze.Queue = nil
    TimeFreeze.QueueIndex = 1
end

-- partículas/sons pendurados numa peça (direto nela ou dentro de um Attachment)
function TimeFreeze.FreezeChildren(part)
    for _, c in ipairs(part:GetChildren()) do
        if c:IsA("Attachment") then
            for _, cc in ipairs(c:GetChildren()) do
                pcall(TimeFreeze.Process, cc)
            end
        elseif c:IsA("LayerCollector") then
            pcall(TimeFreeze.Process, c)
            for _, d in ipairs(c:GetDescendants()) do
                pcall(TimeFreeze.Process, d)
            end
        else
            pcall(TimeFreeze.Process, c)
        end
    end
end

-- PASSADA INSTANTÂNEA: congela primeiro tudo que está perto de você, em anéis de raio crescente
function TimeFreeze.PriorityPass()
    local root = TimeFreeze.Root()
    local origin = root and root.Position or workspace.CurrentCamera.CFrame.Position
    local params = OverlapParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local filter = {character}
    if currentStand then table.insert(filter, currentStand) end
    params.FilterDescendantsInstances = filter
    params.MaxParts = TimeFreeze.PriorityMaxParts
    local seenModels = {}
    local t0 = os.clock()
    for _, radius in ipairs(TimeFreeze.PriorityRadii) do
        for _, part in ipairs(workspace:GetPartBoundsInRadius(origin, radius, params)) do
            pcall(TimeFreeze.FreezePart, part)
            pcall(TimeFreeze.FreezePartProps, part)
            pcall(TimeFreeze.FreezeChildren, part)
            local model = part:FindFirstAncestorOfClass("Model")
            if model and not seenModels[model] then
                seenModels[model] = true
                if model:FindFirstChildWhichIsA("Humanoid") or model:FindFirstChildWhichIsA("AnimationController") then
                    local animator = model:FindFirstChildWhichIsA("Animator", true)
                    if animator then pcall(TimeFreeze.FreezeAnimator, animator) end
                end
            end
            if os.clock() - t0 > TimeFreeze.PriorityBudget then return end
        end
    end
end

function TimeFreeze.LockNearbyAnchored()
    local root = TimeFreeze.Root()
    if not root then return end
    local params = OverlapParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local filter = {character}
    if currentStand then table.insert(filter, currentStand) end
    params.FilterDescendantsInstances = filter
    params.MaxParts = TimeFreeze.LockMax
    local myRoot = root.AssemblyRootPart
    for _, radius in ipairs(TimeFreeze.LockRadii) do
        if TimeFreeze.LockCount >= TimeFreeze.LockMax then break end
        for _, part in ipairs(workspace:GetPartBoundsInRadius(root.Position, radius, params)) do
            if part.Anchored and not part:IsA("Terrain") and part.AssemblyRootPart ~= myRoot and not TimeFreeze.IsIgnored(part) then
                TimeFreeze.Lock(part)
            end
        end
    end
end

function TimeFreeze.Start()
    if TimeFreeze.Active then return end
    TimeFreeze.FlushRelease()
    TimeFreeze.Active = true
    -- a partir daqui o que nasce é do script (facas, roller, efeitos): não precisa mais anotar
    if TimeFreeze.PreConn then TimeFreeze.PreConn:Disconnect() TimeFreeze.PreConn = nil end

    -- 1) outros jogadores primeiro (o que mais aparece na tela)
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player and plr.Character then
            for _, d in ipairs(plr.Character:GetDescendants()) do
                pcall(TimeFreeze.Process, d)
            end
        end
    end

    -- 1.5) tudo que está perto de você, instantâneo
    pcall(TimeFreeze.PriorityPass)

    -- 2) sons do jogo (SoundService)
    for _, d in ipairs(game:GetService("SoundService"):GetDescendants()) do
        if d:IsA("Sound") then pcall(TimeFreeze.FreezeSound, d) end
    end

    -- 2.5) peças ANCORADAS próximas: trava o CFrame (movimentos feitos pelo servidor)
    pcall(TimeFreeze.LockNearbyAnchored)

    -- 3) resto do mundo, em fatias de tempo (sem travar a ativação)
    local list = workspace:GetDescendants()
    local idx, n, frame = 1, #list, 0
    TimeFreeze.ScanConn = RunService.Heartbeat:Connect(function()
        frame += 1
        local budget = (frame <= TimeFreeze.FastScanFrames) and TimeFreeze.FastScanBudget or TimeFreeze.ScanBudget
        local t0 = os.clock()
        while idx <= n do
            local inst = list[idx]
            idx += 1
            if inst.Parent then pcall(TimeFreeze.Process, inst) end
            if idx % 64 == 0 and os.clock() - t0 > budget then return end
        end
        if TimeFreeze.ScanConn then
            TimeFreeze.ScanConn:Disconnect()
            TimeFreeze.ScanConn = nil
        end
        if TimeFreeze.Debug then
            local function count(t) local c = 0 for _ in pairs(t) do c += 1 end return c end
            print(string.format("[TimeStop] varridas %d instâncias em %d frames | peças: %d | CFrame travado: %d | animações: %d | partículas: %d | rastros: %d | beams: %d | props: %d | sons: %d",
                n, frame, count(TimeFreeze.Parts), TimeFreeze.LockCount, count(TimeFreeze.Anims), count(TimeFreeze.Emitters), count(TimeFreeze.Trails), count(TimeFreeze.Beams), count(TimeFreeze.Props), count(TimeFreeze.Sounds)))
        end
    end)

    -- 3.5) (opcional) o que NASCE depois também congela
    if TimeFreeze.FreezeNew then
        TimeFreeze.AddedConn = workspace.DescendantAdded:Connect(function(inst)
            task.defer(function()
                if not TimeFreeze.Active or not inst.Parent then return end
                if TimeFreeze.IsIgnored(inst) then return end
                if inst:IsA("Sound") then
                    pcall(TimeFreeze.FreezeSound, inst, true)
                else
                    pcall(TimeFreeze.Process, inst)
                end
            end)
        end)
    end

    -- 3.8) VFX/imagens/decals/luzes/GUIs: desfaz qualquer mudança vinda de script/tween do jogo
    TimeFreeze.PropIndex = 1
    TimeFreeze.PropConn = RunService.RenderStepped:Connect(function()
        local list2 = TimeFreeze.PropEnforce
        local cnt = #list2
        if cnt == 0 then return end
        local t0 = os.clock()
        local checked = 0
        local i = TimeFreeze.PropIndex
        while checked < cnt do
            if i > cnt then i = 1 end
            local inst = list2[i]
            local rec = TimeFreeze.Props[inst]
            if rec and inst.Parent then pcall(TimeFreeze.EnforceProps, inst, rec) end
            i += 1
            checked += 1
            if checked % 32 == 0 and os.clock() - t0 > TimeFreeze.PropBudget then break end
        end
        TimeFreeze.PropIndex = i
    end)

    -- 4) o que entrou NÃO sai: ronda circular religa o congelamento de qualquer coisa que o jogo tente soltar
    TimeFreeze.EnforceIndex = 1
    TimeFreeze.EnforceConn = RunService.Heartbeat:Connect(function()
        local list3 = TimeFreeze.Enforce
        local cnt = #list3
        if cnt == 0 then return end
        local t0 = os.clock()
        local checked = 0
        local i = TimeFreeze.EnforceIndex
        while checked < cnt do
            if i > cnt then i = 1 end
            local e = list3[i]
            local kind, inst = e[1], e[2]
            if kind == "part" then
                if inst.Parent and not inst.Anchored then inst.Anchored = true end
            elseif kind == "emitter" then
                if inst.Parent and inst.TimeScale ~= 0 then inst.TimeScale = 0 end
            elseif kind == "sound" then
                if inst.Parent and inst.IsPlaying then inst:Pause() end
            elseif kind == "trail" then
                if inst.Parent and inst.Lifetime < TimeFreeze.TrailFrozenLifetime then inst.Lifetime = TimeFreeze.TrailFrozenLifetime end
            elseif kind == "beam" then
                if inst.Parent and inst.TextureSpeed ~= 0 then inst.TextureSpeed = 0 end
            elseif kind == "video" then
                if inst.Parent and inst.Playing then inst:Pause() end
            elseif kind == "anim" then
                if inst.IsPlaying and inst.Speed ~= 0 then inst:AdjustSpeed(0) end
            end
            i += 1
            checked += 1
            if checked % 32 == 0 and os.clock() - t0 > TimeFreeze.EnforceBudget then break end
        end
        TimeFreeze.EnforceIndex = i
    end)
end

function TimeFreeze.Stop()
    if TimeFreeze.PreConn then TimeFreeze.PreConn:Disconnect() TimeFreeze.PreConn = nil end
    if not TimeFreeze.Active then return end
    TimeFreeze.Active = false

    if TimeFreeze.ScanConn then TimeFreeze.ScanConn:Disconnect() TimeFreeze.ScanConn = nil end
    if TimeFreeze.EnforceConn then TimeFreeze.EnforceConn:Disconnect() TimeFreeze.EnforceConn = nil end
    if TimeFreeze.AddedConn then TimeFreeze.AddedConn:Disconnect() TimeFreeze.AddedConn = nil end
    if TimeFreeze.PropConn then TimeFreeze.PropConn:Disconnect() TimeFreeze.PropConn = nil end
    TimeFreeze.Enforce = {}
    TimeFreeze.EnforceIndex = 1
    for _, c in pairs(TimeFreeze.Locks) do c:Disconnect() end
    TimeFreeze.Locks = {}
    TimeFreeze.LockCount = 0
    for _, c in ipairs(TimeFreeze.Conns) do c:Disconnect() end
    TimeFreeze.Conns = {}
    for _, c in pairs(TimeFreeze.AnimatorConns) do c:Disconnect() end
    TimeFreeze.AnimatorConns = {}
    TimeFreeze.Created = setmetatable({}, {__mode = "k"})

    -- monta a fila de restauração: sons -> animações -> partículas -> peças (perto de mim primeiro)
    local queue = {}
    for snd in pairs(TimeFreeze.Sounds) do table.insert(queue, {"sound", snd}) end
    for track, speed in pairs(TimeFreeze.Anims) do table.insert(queue, {"anim", track, speed}) end
    for em, ts in pairs(TimeFreeze.Emitters) do table.insert(queue, {"emitter", em, ts}) end
    for tr, lt in pairs(TimeFreeze.Trails) do table.insert(queue, {"trail", tr, lt}) end
    for bm, sp in pairs(TimeFreeze.Beams) do table.insert(queue, {"beam", bm, sp}) end
    for vd, was in pairs(TimeFreeze.Videos) do table.insert(queue, {"video", vd, was}) end
    for inst, rec in pairs(TimeFreeze.Props) do
        if next(rec.want) ~= nil then table.insert(queue, {"props", inst, rec.want}) end
    end

    local root = TimeFreeze.Root()
    local origin = root and root.Position or Vector3.zero
    local partList = {}
    for part in pairs(TimeFreeze.Parts) do
        if part.Parent then
            table.insert(partList, {"part", part, (part.Position - origin).Magnitude})
        end
    end
    table.sort(partList, function(a, b) return a[3] < b[3] end)
    for _, e in ipairs(partList) do table.insert(queue, e) end

    TimeFreeze.Sounds, TimeFreeze.Anims, TimeFreeze.Emitters, TimeFreeze.Parts = {}, {}, {}, {}
    TimeFreeze.Trails, TimeFreeze.Beams, TimeFreeze.Videos = {}, {}, {}
    TimeFreeze.Props, TimeFreeze.PropEnforce, TimeFreeze.PropIndex, TimeFreeze.PropPartCount = {}, {}, 1, 0
    TimeFreeze.Queue = queue
    TimeFreeze.QueueIndex = 1

    -- solta em lotes: nunca gasta mais que ReleaseBudget por frame
    TimeFreeze.ReleaseConn = RunService.Heartbeat:Connect(function()
        local q = TimeFreeze.Queue
        if not q then return end
        local t0 = os.clock()
        local total = #q
        local i = TimeFreeze.QueueIndex
        while i <= total do
            pcall(TimeFreeze.RestoreEntry, q[i])
            q[i] = false
            i += 1
            if i % 16 == 0 and os.clock() - t0 > TimeFreeze.ReleaseBudget then break end
        end
        TimeFreeze.QueueIndex = i
        if i > total then
            TimeFreeze.ReleaseConn:Disconnect()
            TimeFreeze.ReleaseConn = nil
            TimeFreeze.Queue = nil
            TimeFreeze.QueueIndex = 1
        end
    end)
end


-- ==================== VARIÁVEL DE BLOQUEIO DO TIME STOP (adicione no topo com as outras) ====================
local isTimeStopLocked = false  -- Bloqueio durante animação inicial

local function toggleTime()
    -- ========== BLOQUEIO TOTAL DURANTE ANIMAÇÃO INICIAL ==========
    if isTimeStopLocked then
        return  -- Ignora qualquer clique durante a animação
    end
    
    if isTimeStopped then
        -- ========== DESATIVAR TIME STOP ==========
        isTimeStopped = false
        TimeFreeze.Session = (TimeFreeze.Session or 0) + 1 -- invalida o timer de duração pendente
        tsBtn.Text = "Za Warudo"
        TimeFreeze.Stop() -- solta o mundo em lotes (antes de liberar as facas)
        pcall(CINE.timeStopEnd) -- 🎬 poeira congelada volta a se mover
        
lastUsed["TimeStop"] = tick()
lockAbility("TimeStop")
showCooldownOnButton(tsBtn, "TimeStop")

        -- Descongela as facas e restaura movimento
        for knife, data in pairs(frozenKnives) do
            if knife and knife.Parent then
                knife.Anchored = false
                
                if data.velocity then
                    -- Verifica se o LinearVelocity ainda existe
                    if data.velocity.Parent then
                        data.velocity.Enabled = true
                        data.velocity.VectorVelocity = data.direction * 295
                    else
                        -- Recria o LinearVelocity se foi destruído
                        local newAttachment = data.attachment
                        if not newAttachment or not newAttachment.Parent then
                            newAttachment = Instance.new("Attachment", knife)
                        end
                        local newVel = Instance.new("LinearVelocity", knife)
                        newVel.Attachment0 = newAttachment
                        newVel.MaxForce = math.huge
                        newVel.VectorVelocity = data.direction * 295
                        newVel.Parent = knife
                    end
                end
                
                -- INICIA O PROCESSAMENTO DE HIT DA FACA DESCONGELADA
                processKnifeMovement(knife, data.direction)
                
                -- Define tempo de vida após descongelar
                Debris:AddItem(knife, 4)
            end
        end
        frozenKnives = {}
                
        local bloom = Lighting:FindFirstChild("TS_Bloom")
        if bloom then
            TweenService:Create(bloom, TweenInfo.new(0.5), {Intensity = 0}):Play()
            task.delay(0.5, function() if bloom then bloom:Destroy() end end)
        end
                
        HUD.show(roadBtn, false)
        
        local s = Instance.new("Sound", workspace) s.SoundId = ASSETS.TS_END_SFX s:Play() Debris:AddItem(s, 3)
        frozenParts = {}
        local cc = Lighting:FindFirstChild("TS_Effect")
        if cc then
            TweenService:Create(cc, TweenInfo.new(0.4), {TintColor = Color3.fromRGB(170, 0, 255), Saturation = -1.0, Contrast = 0.7}):Play()
            task.delay(0.3, function() if not isTimeStopped then TweenService:Create(cc, TweenInfo.new(0.4), {TintColor = Color3.fromRGB(0, 180, 255), Saturation = -0.5, Contrast = 0.6}):Play() end end)
            task.delay(0.6, function() if not isTimeStopped then TweenService:Create(cc, TweenInfo.new(0.4), {TintColor = Color3.fromRGB(255, 140, 0), Saturation = 1.2, Contrast = 0.8, Brightness = 0.3}):Play() end end)
            task.delay(0.9, function() if not isTimeStopped then TweenService:Create(cc, TweenInfo.new(0.6), {Saturation = 0, Contrast = 0, Brightness = 0, TintColor = Color3.fromRGB(255,255,255)}):Play() Debris:AddItem(cc, 0.7) end end)
        end
        
    else
        -- ========== ATIVAR TIME STOP ==========
        if not canUseStrict("TimeStop") then return end
        
        isTimeStopped = true
        tsBtn.Text = "Resume"
        TimeFreeze.Begin() -- anota o que o próprio script cria até o congelamento
        
        -- ========== BLOQUEIA CANCELAMENTO DURANTE 1.5 SEGUNDOS ==========
        isTimeStopLocked = true
        
        -- Congela todas as facas existentes no mapa
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("Part") and obj.Name == "DioKnife" and not obj.Anchored then
                local lv = obj:FindFirstChild("LinearVelocity")
                local att = obj:FindFirstChild("Attachment")
                if lv then
                    lv.Enabled = false
                end
                obj.Anchored = true
                frozenKnives[obj] = {
                    velocity = lv, 
                    direction = obj:GetAttribute("ShootDir") or Vector3.new(0,0,0),
                    attachment = att
                }
            end
        end
        
        HUD.show(roadBtn, true)
        
        local root = character:FindFirstChild("HumanoidRootPart")
        local TSCFG = STAND_POSE.TimeStop
        local standDoesIt = STAND_POSE.playTimeStop() -- com Stand ativo: o Stand vai pra frente e faz a animação (feita à mão); sem Stand: o boneco
        -- a camada grave do CINE reaproveita o som atual: com Stand ela não toca (o som atual saiu de cena)
        if CINE.Sound.LayerOrig == nil then CINE.Sound.LayerOrig = CINE.Sound.Layer end
        CINE.Sound.Layer = CINE.Sound.LayerOrig and not standDoesIt

        if not standDoesIt then
            local P = STAND_POSE.PlayerAnims
            STAND_POSE.playerAnim(math.random(1, 2) == 1 and P.TimeStop or P.TimeStopVariant, 2, false) -- 50% / 50%
        end

        TimeFreeze.Session = (TimeFreeze.Session or 0) + 1
        local session = TimeFreeze.Session
        local freezeDelay = standDoesIt and TSCFG.FreezeTime or 1.5
        local tsDuration = standDoesIt and TSCFG.Duration or TSCFG.NormalDuration
        
        if root and not standDoesIt then root.Anchored = true end
        showSpeechBubble(106366607174396, "right", 4)
        
        local function playTsSound()
            local s = Instance.new("Sound", workspace)
            s.SoundId = standDoesIt and TSCFG.SoundId or ASSETS.TS_START_SFX -- som novo só com o Stand; sem Stand continua o atual
            s.Volume = 2
            s:Play()
            if standDoesIt then
                local t0 = os.clock()
                task.spawn(function()
                    if not s.IsLoaded then s.Loaded:Wait() end
                    if s.Parent and s.IsPlaying then s.TimePosition = TSCFG.SoundStart + (os.clock() - t0) end
                end)
            end
            Debris:AddItem(s, standDoesIt and 15 or 5)
        end
        if not standDoesIt then playTsSound() end -- sem Stand: som na hora, como antes

        -- ========== CORES + ONDA DE CHOQUE: quando o The World abre os braços ==========
        -- sem Stand continua junto do congelamento
        task.delay(standDoesIt and TSCFG.ColorTime / TSCFG.ClimaxT * TSCFG.FreezeTime or freezeDelay, function()
            if not (isTimeStopped and TimeFreeze.Session == session) then return end
            task.spawn(function() pcall(CINE.timeStopStart, root) end)
            task.spawn(EmitTimeStopVFX) -- explosão de brilho dourada
            if standDoesIt then playTsSound() end
            task.delay(standDoesIt and 0 or 0.1, function() cameraShake(2, 3.0) end)

            local cc = Lighting:FindFirstChild("TS_Effect") or Instance.new("ColorCorrectionEffect", Lighting)
            cc.Name = "TS_Effect"
            cc.Saturation = 0 cc.Contrast = 0 cc.Brightness = 0 cc.TintColor = Color3.fromRGB(255, 140, 0)
            TweenService:Create(cc, TweenInfo.new(0.4), {Saturation = 1.5, Contrast = 0.8, Brightness = 0.2}):Play()
            task.delay(0.1, function() if isTimeStopped then TweenService:Create(cc, TweenInfo.new(0.4), {TintColor = Color3.fromRGB(0, 180, 255), Saturation = -0.8, Contrast = 0.6, Brightness = 0}):Play() end end)
            task.delay(0.2, function() if isTimeStopped then TweenService:Create(cc, TweenInfo.new(0.4), {TintColor = Color3.fromRGB(170, 0, 255), Saturation = -1.1, Contrast = 0.7}):Play() end end)
            task.delay(0.3, function() if isTimeStopped then TweenService:Create(cc, TweenInfo.new(0.5), {Saturation = -1.2, Contrast = 0.5, Brightness = 0, TintColor = Color3.fromRGB(180, 200, 255)}):Play() end end)
        end)
        
        -- ========== APÓS 1.5 SEGUNDOS, LIBERA O CANCELAMENTO ==========
        task.delay(freezeDelay, function()
            if not isTimeStopped then 
                isTimeStopLocked = false
                return 
            end
            
            -- Libera o bloqueio para permitir cancelamento futuro
            isTimeStopLocked = false
            
            TimeFreeze.Start() -- congelamento do Sandevistan

            -- ⏳ Duração: só começa a contar quando o congelamento terminou de ativar por inteiro
            -- (a varredura do mundo acaba quando TimeFreeze.ScanConn vira nil; teto de 5s de espera).
            task.spawn(function()
                local waited = 0
                while isTimeStopped and TimeFreeze.Session == session and TimeFreeze.ScanConn and waited < 5 do
                    waited = waited + task.wait()
                end
                if not (isTimeStopped and TimeFreeze.Session == session) then return end
                task.wait(tsDuration)
                if isTimeStopped and TimeFreeze.Session == session and not isTimeStopLocked then
                    toggleTime() -- fim do tempo: solta o mundo (mesmo caminho do botão RESUME)
                end
            end)
            
            
            cinematicZoom(1, 40)
            
            
            if root then root.Anchored = false end
            
            
        end)
        
    end
end

local function getClosestTarget(maxDist)
	local closest, minDist = nil, maxDist
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root then return nil end
	
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("Humanoid") and obj ~= hum and (not currentStand or obj.Parent ~= currentStand) and not obj.Parent:GetAttribute("StandFX") then
			local targetRoot = obj.Parent:FindFirstChild("HumanoidRootPart")
			if targetRoot then
				local dist = (targetRoot.Position - root.Position).Magnitude
				if dist < minDist then
					minDist = dist
					closest = targetRoot
				end
			end
		end
	end
	return closest
end

local function createExplosion(position)
	local explosionPart = Instance.new("Part")
	explosionPart.Transparency = 1
	explosionPart.Anchored = true
	explosionPart.CanCollide = false
	explosionPart.Position = position
	explosionPart.Size = Vector3.new(1,1,1)
	explosionPart.Parent = workspace

	local fire = Instance.new("ParticleEmitter", explosionPart)
	fire.Texture = "rbxassetid://241650899"
	fire.Color = ColorSequence.new{
		ColorSequenceKeypoint.new(0, Color3.fromRGB(170, 0, 255)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(120, 0, 200)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(80, 0, 150))
	}
	fire.Lifetime = NumberRange.new(1.8, 2.5)
	fire.Rate = 350
	fire.Speed = NumberRange.new(15, 35)
	fire.Size = NumberSequence.new{NumberSequenceKeypoint.new(0, 6), NumberSequenceKeypoint.new(1, 0)}
	fire.Transparency = NumberSequence.new{NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1)}
	fire.Acceleration = Vector3.new(0, -25, 0)
	fire.SpreadAngle = Vector2.new(30, 30)

	local dust = Instance.new("ParticleEmitter", explosionPart)
	dust.Texture = "rbxassetid://241650899"
	dust.Color = ColorSequence.new(Color3.fromRGB(170, 170, 170))
	dust.Lifetime = NumberRange.new(2, 3.5)
	dust.Rate = 180
	dust.Speed = NumberRange.new(8, 18)
	dust.Size = NumberSequence.new{NumberSequenceKeypoint.new(0, 8), NumberSequenceKeypoint.new(1, 2)}
	dust.Transparency = NumberSequence.new{NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 1)}
	dust.Acceleration = Vector3.new(0, -10, 0)

	Debris:AddItem(explosionPart, 4)
end

local function createRoadRoller()
	local model = Instance.new("Model")
	model.Name = "RoadRoller"

	local mainPart = Instance.new("Part")
	mainPart.Name = "Body"
	mainPart.Size = Vector3.new(1, 1, 1)
	mainPart.Transparency = 0
	mainPart.Color = Color3.fromRGB(80, 80, 80)
	mainPart.Anchored = true
	mainPart.CanCollide = false
	mainPart.Parent = model

	local mesh = Instance.new("SpecialMesh", mainPart)
	mesh.MeshId = ASSETS.ROAD_ROLLER_MESH
	mesh.TextureId = ASSETS.ROAD_ROLLER_TEXTURE
	mesh.Scale = Vector3.new(1.3, 1.7, 1.3)

	model.PrimaryPart = mainPart
	return model
end

local function createGroundCracks(position)
	for i = 1, 8 do
		local crack = Instance.new("Part")
		crack.Size = Vector3.new(0.15, 0.01, math.random(3, 8))
		crack.Anchored = true
		crack.CanCollide = false
		crack.Color = Color3.fromRGB(25, 25, 25)
		crack.Material = Enum.Material.CrackedLava
		crack.Transparency = 0.2
		
		local angle = math.rad(math.random(0, 360))
		local distance = math.random(1, 6)
		local offset = Vector3.new(math.cos(angle) * distance, 0.01, math.sin(angle) * distance)
		crack.CFrame = CFrame.new(position + offset) * CFrame.Angles(0, math.rad(math.random(0, 360)), 0)
		crack.Parent = workspace
		
		crack.Transparency = 0.8
		TweenService:Create(crack, TweenInfo.new(0.3), {Transparency = 0.2}):Play()
		
		Debris:AddItem(crack, 8)
	end
	
	local centerCrater = Instance.new("Part")
	centerCrater.Size = Vector3.new(4, 0.02, 4)
	centerCrater.Anchored = true
	centerCrater.CanCollide = false
	centerCrater.Color = Color3.fromRGB(30, 30, 30)
	centerCrater.Material = Enum.Material.CrackedLava
	centerCrater.Transparency = 0.4
	centerCrater.CFrame = CFrame.new(position + Vector3.new(0, 0.005, 0))
	centerCrater.Parent = workspace
	
	local decal = Instance.new("Decal", centerCrater)
	decal.Texture = "rbxassetid://154292235"
	decal.Face = Enum.NormalId.Top
	decal.Transparency = 0.3
	
	Debris:AddItem(centerCrater, 8)
end

local function performRoadRoller()
	if not isTimeStopped then
		showSpeechBubble(102362181377695, "right", 2.5)
		return
	end
	if not canUseStrict("RoadRoller") then return end
lockAbility("RoadRoller")  -- Bloqueia imediatamente
	
local activationFlash = Instance.new("Frame")
activationFlash.Name = "RoadRollerActivationFlash"
activationFlash.Size = UDim2.fromScale(2, 2)
activationFlash.Position = UDim2.fromScale(-0.5, -0.5)
activationFlash.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
activationFlash.BackgroundTransparency = 1
activationFlash.ZIndex = 100
activationFlash.Parent = screenGui

TweenService:Create(activationFlash, TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
	BackgroundTransparency = 0
}):Play()

task.delay(0.1, function()
	if activationFlash.Parent then
		TweenService:Create(activationFlash, TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundTransparency = 1
		}):Play()
		task.delay(0.15, function() 
			if activationFlash.Parent then 
				activationFlash:Destroy() 
			end 
		end)
	end
end)

	local targetRoot = getClosestTarget(100)
	if not targetRoot then return end

	showSpeechBubble(ASSETS.ROAD_ROLLER_DA, "right", 2.5)
	cameraShake(4.5, 2.5)

	local rollerModel = createRoadRoller()
	local rollerRoot = rollerModel.PrimaryPart

	local startHeight = 500
	local startPos = targetRoot.Position + Vector3.new(0, startHeight, 0)
	rollerRoot.CFrame = CFrame.new(startPos) * CFrame.Angles(math.rad(85), 0, 90)
	rollerRoot.Anchored = false
	rollerModel.Parent = workspace

	for _, part in ipairs(rollerModel:GetDescendants()) do
		if part:IsA("BasePart") then
			frozenParts[part] = nil
			part.Anchored = false
		end
	end

	local spawnSound = Instance.new("Sound")
	spawnSound.SoundId = ASSETS.ROAD_ROLLER_SPAWN_SFX
	spawnSound.Volume = 2.5
	spawnSound.Parent = rollerRoot
	spawnSound:Play()
	Debris:AddItem(spawnSound, 5)

local charRoot = character:FindFirstChild("HumanoidRootPart")
local weld = nil

if charRoot then
	charRoot.Anchored = false
	frozenParts[charRoot] = nil
	
	charRoot.CFrame = rollerRoot.CFrame * CFrame.new(0, -2.5, -17)
	
	charRoot.CFrame = CFrame.lookAt(charRoot.Position, targetRoot.Position) * CFrame.Angles(math.rad(90), 0, 0)
	
	if hum then
		weld = Instance.new("WeldConstraint")
		weld.Part0 = charRoot
		weld.Part1 = rollerRoot
		weld.Parent = charRoot
	end
end

	local bodyVel = Instance.new("BodyVelocity")
	bodyVel.Velocity = Vector3.new(0, -450, 0)
	bodyVel.MaxForce = Vector3.new(1, 1, 1) * math.huge
	bodyVel.Parent = rollerRoot
	
	local bodyForce = Instance.new("BodyForce")
	bodyForce.Force = Vector3.new(0, -rollerRoot:GetMass() * 500, 0)
	bodyForce.Parent = rollerRoot
	
	local impactTriggered = false
	local checkConnection
	checkConnection = RunService.RenderStepped:Connect(function()
		if not rollerRoot or not rollerRoot.Parent then
			checkConnection:Disconnect()
			return
		end
		
		local currentY = rollerRoot.Position.Y
		local groundY = targetRoot.Position.Y - 3
		
		if currentY <= groundY + 5 and not impactTriggered then
			impactTriggered = true
			checkConnection:Disconnect()
			
			bodyVel:Destroy()
			bodyForce:Destroy()
			
			rollerRoot.Anchored = true
			rollerRoot.CFrame = CFrame.new(targetRoot.Position + Vector3.new(0, -3, 0)) * CFrame.Angles(math.rad(-80), math.rad(180), 0)
			
			local impactSound1 = Instance.new("Sound")
			impactSound1.SoundId = ASSETS.ROAD_ROLLER_IMPACT_SFX1
			impactSound1.Volume = 3
			impactSound1.Parent = rollerRoot
			impactSound1:Play()
			Debris:AddItem(impactSound1, 5)
			
			task.delay(0.15, function()
				local impactSound2 = Instance.new("Sound")
				impactSound2.SoundId = ASSETS.ROAD_ROLLER_IMPACT_SFX2
				impactSound2.Volume = 3
				impactSound2.Parent = rollerRoot
				impactSound2:Play()
				Debris:AddItem(impactSound2, 5)
			end)
			
			lastUsed["RoadRoller"] = tick()
showCooldownOnButton(roadBtn, "RoadRoller")

cameraShake(1.5, 5.0)
			
			if charRoot and charRoot.Parent then
				if weld then weld:Destroy() end
				
				charRoot.Anchored = false
				
				local exitPos = rollerRoot.CFrame * CFrame.new(8, 6, 0)
				TweenService:Create(charRoot, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					CFrame = exitPos
				}):Play()
				
				task.delay(0.5, function()
					if charRoot and charRoot.Parent then
						local exitVel = Instance.new("BodyVelocity")
						exitVel.Velocity = Vector3.new(20, 30, 0)
						exitVel.MaxForce = Vector3.new(1, 1, 1) * 100000
						exitVel.Parent = charRoot
						Debris:AddItem(exitVel, 0.5)
					end
				end)
			end
			
			local targetHum = targetRoot.Parent:FindFirstChildOfClass("Humanoid")
			if targetHum then
				targetHum:TakeDamage(95)
			end

			createGroundCracks(targetRoot.Position)

			createExplosion(targetRoot.Position)

			if targetRoot and targetRoot.Parent then
				local knockbackDir = (targetRoot.Position - character.HumanoidRootPart.Position).Unit
				targetRoot:ApplyImpulse(Vector3.new(0, 80000, 0) + knockbackDir * 50000)
			end

			local disintegrationDelay = COOLDOWNS.RoadRoller - 4
			
			task.delay(disintegrationDelay, function()
				if rollerModel and rollerModel.Parent then
					local disintegratePart = Instance.new("Part")
					disintegratePart.Transparency = 1
					disintegratePart.Anchored = true
					disintegratePart.CanCollide = false
					disintegratePart.Position = rollerRoot.Position
					disintegratePart.Size = Vector3.new(1,1,1)
					disintegratePart.Parent = workspace
					
					local particles = Instance.new("ParticleEmitter", disintegratePart)
					particles.Texture = "rbxassetid://241650899"
					particles.Color = ColorSequence.new{
						ColorSequenceKeypoint.new(0, Color3.fromRGB(170, 0, 255)),
						ColorSequenceKeypoint.new(0.5, Color3.fromRGB(100, 0, 200)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(50, 0, 150))
					}
					particles.Lifetime = NumberRange.new(1, 2)
					particles.Rate = 200
					particles.Speed = NumberRange.new(3, 8)
					particles.Size = NumberSequence.new{NumberSequenceKeypoint.new(0, 3), NumberSequenceKeypoint.new(1, 0)}
					particles.Transparency = NumberSequence.new{NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1)}
					particles.Acceleration = Vector3.new(0, 2, 0)
					particles.SpreadAngle = Vector2.new(360, 360)
					
					Debris:AddItem(disintegratePart, 3)
					
					for _, part in ipairs(rollerModel:GetDescendants()) do
						if part:IsA("BasePart") and part ~= rollerRoot then
							TweenService:Create(part, TweenInfo.new(2.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
								Transparency = 1
							}):Play()
						end
					end
					
					TweenService:Create(rollerRoot, TweenInfo.new(2.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
						Transparency = 1
					}):Play()
					
					Debris:AddItem(rollerModel, 2.7)
				end
			end)
			
			Debris:AddItem(rollerModel, COOLDOWNS.RoadRoller)
		end
	end)
end

-- ============================================================
-- 🌟 THE WORLD BARRAGE — VFX (fiel ao anime: punhos fantasma, trilhas, "ムダ", ondas, flash)
-- ============================================================
local WORLD_GOLD     = Color3.fromRGB(255, 214, 60)
local WORLD_GOLD_HOT = Color3.fromRGB(255, 244, 170)
local WORLD_DARK     = Color3.fromRGB(70, 30, 0)

-- ============================================================
-- 💪 BARRAGEM — CONFIG + SINCRONIA COM O SOM + MUITOS BRAÇOS (estilo anime The World)
-- Tudo dentro de UMA tabela (BARRAGEM) pra não gastar locals do chunk (limite 200).
-- ============================================================
local BARRAGEM = {
    -- ⏱️ SINCRONIA COM O SOM
    -- A barragem INTEIRA dura exatamente o tempo do áudio (lido em Sound.TimeLength):
    --   [ socos em loop ................ ][ soco final ][ follow-through ]
    --   |<------------- duração do som (Sound.TimeLength) ------------->|
    SoundId        = ASSETS.MUDA_SOUND,
    SoundVolume    = 1.2,
    EaseOut        = 0.45,   -- saída suave da barragem normal (dentro dos 3.5s)
    NormalLength   = 3.5,    -- duração da barragem NORMAL (o finisher segue o tamanho do som)
    FallbackLength = 3.9,    -- só usado se o som não carregar
    TickInterval   = 0.065,  -- intervalo entre cada "muda" (hit)
    TotalDamage    = 46,     -- dano TOTAL da barragem (igual ao original: 46 hits x 1)
    FollowThrough  = 1.31,   -- tempo reservado pro soco final antes do som acabar
    MinLoopTime    = 0.6,    -- barragem mínima se o som for muito curto
    FitPlayerAnim  = false,  -- true = a animação do Dio é esticada pra dar 1 passada na duração do som
    soundLength    = nil,    -- cache da duração (preenchido sozinho)

    -- 💪 BRAÇOS EXTRAS — arco de trás pra frente, igual ao anime
    -- Cada braço nasce ATRÁS do Stand, varre em curva até o alvo e some ao chegar.
    -- Um novo braço começa imediatamente, criando a ilusão de ondas contínuas.
    Arms = {
        Enabled       = true,
        Count         = 8,      -- quantos braços no total (metade de cada lado). 6, 8, 10, 12…
        PeriodMin     = 0.18,   -- duração de 1 arco completo (trás→frente) em segundos
        PeriodMax     = 0.28,
        FanYaw        = 12,     -- abertura lateral do leque de socos (graus) — fecha até mirar no alvo no fim do arco
        FanPitch      = 8,      -- abertura vertical do leque (graus)
        ForearmAngle  = 0,      -- 0 = braço RETO (aumente para dobrar o cotovelo)
        ArcSide       = 0.6,    -- varredura lateral: o braço nasce mais aberto atrás e fecha ao chegar no alvo
        UseClothing   = true,   -- braços extras levam a roupa 3D (layered clothing) do Stand
        Reach         = 2.2,    -- distância total que o braço percorre (studs, trás→frente)
        ArcBack       = 1.4,    -- quanto o braço começa atrás do torso (studs no eixo Z negativo)
        ArcLift       = 0.5,    -- altura extra na metade do arco (efeito "gancho vindo de baixo")
        FadeIn        = 0.08,   -- fade in global da barragem (segundos)
        FadeOut       = 0.18,   -- fade out global ao terminar (segundos)
        -- Fade do braço INDIVIDUAL: aparece no início do arco, some ao chegar no alvo
        ArmFadeIn     = 0.12,   -- fração do arco em que o braço vai de 0→1 de opacidade (0.12 = 12%)
        ArmFadeOut    = 0.12,   -- fração final em que vai de 1→0 (some ao "acertar")
        TintColor     = nil,    -- nil = cor do Stand | Color3.fromRGB(255,214,60) = dourado neon
        Debug         = false,  -- true = mostra notificação com nº de braços/rigs a cada barragem
    },
}

-- Lê a duração real do som (espera carregar; cai no FallbackLength se falhar)
function BARRAGEM.getSoundLength(snd)
    if BARRAGEM.soundLength and BARRAGEM.soundLength > 0 then
        return BARRAGEM.soundLength
    end
    if snd and not snd.IsLoaded then
        local got = false
        local con = snd.Loaded:Connect(function() got = true end)
        local waited = 0
        while not got and not snd.IsLoaded and waited < 2 do
            waited += task.wait()
        end
        con:Disconnect()
    end
    if snd and snd.TimeLength > 0 then
        BARRAGEM.soundLength = snd.TimeLength
        return snd.TimeLength
    end
    warn("[BARRAGEM] Não consegui ler a duração do som, usando " .. BARRAGEM.FallbackLength .. "s")
    return BARRAGEM.FallbackLength
end

-- Pré-carrega o som ao iniciar o script (o primeiro uso da barragem já sai sincronizado, sem espera)
task.spawn(function()
    local snd = Instance.new("Sound")
    snd.Name = "BarragemPreload"
    snd.SoundId = BARRAGEM.SoundId
    snd.Volume = 0
    snd.Parent = workspace
    BARRAGEM.getSoundLength(snd)
    snd:Destroy()
end)

-- Cria os BRAÇOS EXTRAS do Stand. Cada "rig" é um CLONE COMPLETO do seu Stand (pra manter roupa, pele e
-- cor exatamente iguais); só os braços ficam visíveis e eu os movo com as juntas REAIS do R15
-- (ombro/cotovelo/pulso), então o braço fica inteiro, sem quebrar. Devolve { stop = function }.
function BARRAGEM.createArms(stand, targetRoot)
    local cfg = BARRAGEM.Arms
    local ctrl = { stop = function() end }
    if not cfg.Enabled or not stand then return ctrl end
    local torso = stand:FindFirstChild("Torso")
    local right, left = stand:FindFirstChild("Right Arm"), stand:FindFirstChild("Left Arm")
    if not (torso and right and left) then return ctrl end

    local folder = Instance.new("Model")
    folder.Name = "BarrageExtraArms"
    folder:SetAttribute("StandFX", true)
    local contorno = Instance.new("Highlight")
    contorno.FillTransparency, contorno.OutlineTransparency = 1, 0.15
    contorno.OutlineColor = Color3.new(0, 0, 0)
    contorno.DepthMode = Enum.HighlightDepthMode.Occluded
    contorno.Parent = folder
    folder.Parent = workspace

    local arms = {}
    for k = 1, cfg.Count do
        local sign = k % 2 == 1 and 1 or -1
        local p = (sign == 1 and right or left):Clone()
        p:ClearAllChildren()
        p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
        p.Transparency = 1
        if cfg.TintColor then p.Color, p.Material = cfg.TintColor, Enum.Material.Neon end
        p.Parent = folder
        -- peças do visual soldadas no braço (acessório) vão junto
        local pieces = {}
        local src = sign == 1 and right or left
        for _, w in ipairs(stand:GetDescendants()) do
            if w:IsA("Weld") and w.Part0 == src and w.Part1 then
                local c = w.Part1:Clone()
                c:ClearAllChildren()
                for _, m in ipairs(w.Part1:GetChildren()) do
                    if m:IsA("SpecialMesh") or m:IsA("SurfaceAppearance") then m:Clone().Parent = c end
                end
                c.Anchored, c.CanCollide, c.CanQuery, c.CanTouch, c.CastShadow = true, false, false, false, false
                c.Transparency = 1
                c.Parent = folder
                pieces[#pieces + 1] = {p = c, rel = w.C0 * w.C1:Inverse(), shown = w.Part1:GetAttribute("Shown") or 0}
            end
        end
        arms[k] = {
            pieces = pieces,
            part = p, sign = sign, row = math.floor((k - 1) / 2),
            period = cfg.PeriodMin + spHash(k * 5.3) * (cfg.PeriodMax - cfg.PeriodMin),
            phase = spHash(k * 9.1),
        }
    end

    local t0, tStop, conn = os.clock(), nil, nil
    conn = RunService.RenderStepped:Connect(function()
        local now = os.clock()
        local fade = tStop and 1 - math.clamp((now - tStop) / cfg.FadeOut, 0, 1) or math.clamp((now - t0) / cfg.FadeIn, 0, 1)
        if not torso.Parent or (tStop and fade <= 0) then
            conn:Disconnect()
            folder:Destroy()
            return
        end
        for i, a in ipairs(arms) do
            local c = (now - t0) / a.period + a.phase
            local n, f = math.floor(c), c % 1
            local ext = math.sin(f * math.pi)
            local from = Vector3.new(a.sign * (0.9 + (a.row % 3) * 0.3), 1.1 - (a.row % 4) * 0.55, 0.2)
            local to = Vector3.new((spHash(n * 3 + i) - 0.5) * 2.4, (spHash(n * 7 + i) - 0.5) * 2.6, -2.8)
            local origin = torso.CFrame:PointToWorldSpace(from)
            local goal = torso.CFrame:PointToWorldSpace(to)
            local dir = (goal - origin).Unit
            -- eixo -Y do braço aponta pro soco
            a.part.CFrame = CFrame.lookAt(origin + dir * (0.3 + ext * 2), goal) * CFrame.Angles(math.rad(90), 0, 0)
            local alpha = fade * (ext > 0.15 and 1 or 0)
            a.part.Transparency = 1 - alpha
            for _, piece in ipairs(a.pieces) do
                piece.p.CFrame = a.part.CFrame * piece.rel
                piece.p.Transparency = 1 - (1 - piece.shown) * alpha
            end
        end
    end)

    ctrl.stop = function()
        tStop = tStop or os.clock()
    end
    return ctrl
end

-- Trilhas douradas nos punhos
local function attachBarrageTrails(stand)
    local list = {}
    for _, name in ipairs({ "Right Arm", "Left Arm" }) do
        local hand = stand and stand:FindFirstChild(name)
        if hand and hand:IsA("BasePart") then
            local a0 = Instance.new("Attachment")
            a0.Name = "BarrageTrailA0"
            a0.Position = Vector3.new(0, -0.5, 0)
            a0.Parent = hand
            local a1 = Instance.new("Attachment")
            a1.Name = "BarrageTrailA1"
            a1.Position = Vector3.new(0, -1.1, 0)
            a1.Parent = hand
            local tr = Instance.new("Trail")
            tr.Name = "BarrageTrail"
            tr.Attachment0 = a0
            tr.Attachment1 = a1
            tr.Lifetime = 0.22
            tr.MinLength = 0
            tr.FaceCamera = true
            tr.LightEmission = 1
            tr.LightInfluence = 0
            tr.Color = ColorSequence.new(WORLD_GOLD_HOT, Color3.fromRGB(255, 170, 0))
            tr.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) })
            tr.WidthScale = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.4), NumberSequenceKeypoint.new(1, 0) })
            tr.Parent = hand
            list[#list + 1] = { a0, a1, tr }
        end
    end
    return list
end

local function cleanupBarrageTrails(list)
    for _, e in ipairs(list or {}) do
        pcall(function() e[3].Enabled = false end)
        for _, inst in ipairs(e) do Debris:AddItem(inst, 0.5) end
    end
end

-- Emissor de faíscas no alvo
local function createBarrageSparks(targetRoot)
    if not targetRoot then return nil end
    local att = Instance.new("Attachment")
    att.Name = "BarrageSparkAtt"
    att.Parent = targetRoot
    local pe = Instance.new("ParticleEmitter")
    pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    pe.Color = ColorSequence.new(WORLD_GOLD_HOT, WORLD_GOLD)
    pe.LightEmission = 1
    pe.Lifetime = NumberRange.new(0.25, 0.5)
    pe.Speed = NumberRange.new(20, 42)
    pe.SpreadAngle = Vector2.new(180, 180)
    pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(1, 0) })
    pe.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
    pe.Rate = 0
    pe.Parent = att
    return att, pe
end

-- Anel de onda de choque virado na direção do golpe
local BARRAGE_RING_IMAGE = "rbxassetid://111807562120064"   -- 02_shockwave_anel
local BARRAGE_RING_SCALE  = 2.2                              -- multiplicador do tamanho final do anel
local BARRAGE_RING_COLOR  = Color3.fromRGB(150, 150, 155)     -- cinza
local BARRAGE_RING_ALPHA  = 0.5                               -- transparência inicial (semi-transparente)

local function barrageRing(pos, dir, size, color)
    -- Placa fina invisível que só serve de "tela" pra textura do anel
    local r = Instance.new("Part")
    r.Shape = Enum.PartType.Block
    r.Anchored = true
    r.CanCollide = false
    r.CanQuery = false
    r.CanTouch = false
    r.CastShadow = false
    r.Transparency = 1
    r.Size = Vector3.new(1, 1, 0.05)
    r.CFrame = CFrame.lookAt(pos, pos + dir)   -- face da frente aponta na direção do golpe
    r.Parent = workspace

    -- Textura nos dois lados (o anel é visto de frente e de trás), tingida de dourado
    local labels = {}
    for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
        local sg = Instance.new("SurfaceGui")
        sg.Face = face
        sg.LightInfluence = 0
        sg.Brightness = 1
        sg.AlwaysOnTop = false
        sg.Parent = r
        local img = Instance.new("ImageLabel")
        img.BackgroundTransparency = 1
        img.Size = UDim2.fromScale(1, 1)
        img.Image = BARRAGE_RING_IMAGE
        img.ImageColor3 = BARRAGE_RING_COLOR
        img.ImageTransparency = BARRAGE_RING_ALPHA
        img.Parent = sg
        table.insert(labels, img)
    end

    local info = TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local fs = size * BARRAGE_RING_SCALE
    TweenService:Create(r, info, { Size = Vector3.new(fs, fs, 0.05) }):Play()
    for _, img in ipairs(labels) do
        TweenService:Create(img, info, { ImageTransparency = 1 }):Play()
    end
    Debris:AddItem(r, 0.55)
end

-- Flash dourado na tela (impacto do soco final)
local function barrageScreenFlash()
    local pg = player:FindFirstChildOfClass("PlayerGui")
    if not pg then return end
    local g = Instance.new("ScreenGui")
    g.Name = "BarrageFlash"
    g.IgnoreGuiInset = true
    g.ResetOnSpawn = false
    g.DisplayOrder = 500
    local f = Instance.new("Frame")
    f.Size = UDim2.fromScale(1, 1)
    f.BackgroundColor3 = WORLD_GOLD_HOT
    f.BackgroundTransparency = 0.35
    f.BorderSizePixel = 0
    f.Parent = g
    g.Parent = pg
    TweenService:Create(f, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        { BackgroundTransparency = 1 }):Play()
    Debris:AddItem(g, 0.4)
end

-- ============================================================
-- 👊 BARRAGEM = BARRAGE "MUDA MUDA MUDA" DO THE WORLD
-- A barragem inteira dura EXATAMENTE o tempo do som (BARRAGEM.SoundId):
-- pose, braços, câmera, dano e soco final são todos calculados em cima disso.
-- ============================================================
-- ================= BARRAGEM DO KING CRIMSON (animações portadas, R6) =================
;(function()
    local V = Vector3.new
    local function rand(a, z) return a + math.random() * (z - a) end
    local function smooth(x) return x * x * (3 - 2 * x) end
    local function outCubic(x) return 1 - (1 - x) ^ 3 end
    local function bezier(a, c, z, x) return a:Lerp(c, x):Lerp(c:Lerp(z, x), x) end
    local CFG = {
        arc = 0.7, touch = 0.8, finish = 1.9, glide = 0.16,
        -- REWORK: momento do impacto (0..1 do finisher), hit-stop, pesado a cada N socos
        hitAt = 0.40, hitStop = 0.17, heavyEvery = 7, lunge = 1.1, lift = 1.3, tempoRamp = 1.6,
        slow = 0.085, fast = 0.045, punchDur = 0.17, punchDurDrop = 0.05, t1 = 0.25, t2 = 0.55, accel = 1.8,
        ghosts = 12, ghostPerPunch = 3, ghostLife = 0.24, ghostSpread = 0.6,
        reach = -3.6, forward = 3.2, hitX = 0.8, hitTorsoLift = 0.2, hitNeckLift = 0.3, hitPad = 0.15,
        lean = 0.26, windRate = 30,
    }
    local ARMS = {[1] = "Right Arm", [-1] = "Left Arm"}
    local ALL = {"Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg"}

    local function fxPart(shape, size, cf, color, transparency, material)
        local p = Instance.new("Part")
        p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
        p.Shape, p.Material, p.Color = shape, material or Enum.Material.Neon, color
        p.Size, p.CFrame, p.Transparency = size, cf, transparency
        p.Parent = workspace
        return p
    end
    local function burst(p, goal, time)
        TweenService:Create(p, TweenInfo.new(time, Enum.EasingStyle.Quad), goal):Play()
        Debris:AddItem(p, time + 0.05)
    end
    local function smear(from, to)
        local d = to - from
        if d.Magnitude < 0.5 then return end
        local cf = CFrame.lookAt(from:Lerp(to, 0.5), to) * CFrame.Angles(0, math.pi / 2, 0)
        local p = fxPart(Enum.PartType.Cylinder, V(d.Magnitude, 0.9, 0.9), cf, WORLD_GOLD, 0.65, Enum.Material.SmoothPlastic)
        burst(p, {Size = V(d.Magnitude * 1.15, 0.25, 0.25), Transparency = 1}, 0.11)
    end
    local function wind(origin, depth, speed)
        local side = math.random() < 0.5 and -1 or 1
        local cf = origin * CFrame.new(side * rand(2, 4.5), rand(-1.5, 3.5), -depth - rand(0, 6))
        local len = rand(2.5, 5.5)
        local p = fxPart(Enum.PartType.Block, V(0.13, 0.13, len), cf, Color3.fromRGB(225, 240, 255), 0.68)
        Instance.new("SpecialMesh", p).MeshType = Enum.MeshType.Sphere
        burst(p, {CFrame = cf * CFrame.new(0, 0, speed), Transparency = 1}, 0.26)
    end

    -- braço R6 com o punho em "fist", saindo da direção de "anchor"
    local function armCF(anchor, fist, roll)
        local d = (fist - anchor).Unit
        local center = fist - d
        return CFrame.lookAt(center, center + d) * CFrame.Angles(math.pi / 2, 0, 0) * CFrame.Angles(0, roll, 0)
    end
    local function guardAt(side) return V(side * 1.05, 0.1, -1.9) end
    local function punchPath(side, hit, p)
        local guard = guardAt(side)
        local wd = V(side * (1.9 + CFG.arc * 0.7), -0.05, -0.9 + CFG.arc * 0.5)
        if p < CFG.t1 then
            return guard:Lerp(wd, smooth(p / CFG.t1)), 0
        elseif p < CFG.t2 then
            local k = ((p - CFG.t1) / (CFG.t2 - CFG.t1)) ^ CFG.accel
            local curve = V(side * (2.1 + CFG.arc * 2.6), hit.Y + 0.35 + CFG.arc * 0.4, wd.Z + (hit.Z - wd.Z) * (0.5 + CFG.arc * 0.2))
            return bezier(wd, curve, hit, k), k
        end
        local k = outCubic((p - CFG.t2) / (1 - CFG.t2))
        local back = V(side * (1.4 + CFG.arc * 0.8), hit.Y - 0.5, -2.6)
        return bezier(hit, back, guard, k), 1 - k
    end

    local function aimBand(targetRoot)
        local m = targetRoot.Parent
        local torso = m and (m:FindFirstChild("UpperTorso") or m:FindFirstChild("Torso"))
        local head = m and m:FindFirstChild("Head")
        if not (torso and head) then return nil end
        local low = torso.Position.Y + CFG.hitTorsoLift
        return low, math.max(head.Position.Y - head.Size.Y / 2 + CFG.hitNeckLift, low + 0.3)
    end
    local function hitLocalY(body, worldY, x, z)
        local y = (worldY - body.Position.Y - body.XVector.Y * x - body.ZVector.Y * z) / math.max(body.YVector.Y, 0.5)
        return math.clamp(y, -2.5, 3.5)
    end

    -- PREPARO: o Stand sai de trás, contorna você e arma a guarda na frente
    local KEYS = { -- {momento 0..1, pose em graus}
        {0.30, {Root = {24, -14, 0}, Neck = {-10, 6, -12}, RA = {-28, 0, -45}, LA = {-35, 0, 45}, RL = {-4, 0, -35}, LL = {-4, 0, 28}}},
        {0.72, {Root = {14, 0, 0}, Neck = {-9, 0, 0}, RA = {-22, 0, 65}, LA = {-22, 0, -65}, RL = {-10, 0, -22}, LL = {-10, 0, -26}}},
        {1.00, {Root = {8, 0, 20}, Neck = {-4, 0, -18}, RA = {-30, 0, 10}, LA = {-15, 0, -100}, RL = {-10, 0, -26}, LL = {-10, 0, -30}}},
    }
    local JOINT = {Root = "root", Neck = "neck", RA = "rsh", LA = "lsh", RL = "rh", LL = "lh"}
    local function deg(p) return CFrame.Angles(math.rad(p[1]), math.rad(p[2]), math.rad(p[3])) end

    function STAND_POSE.kcWindup(model, root, target)
        local sRoot = model and model:FindFirstChild("HumanoidRootPart")
        if not sRoot then return end
        StandPose.stopNow()
        local J, joints, from = spJoints(model), {}, {}
        for name, key in pairs(JOINT) do
            local m = J[key]
            if m then
                if not SP_BASE_C0[m] then SP_BASE_C0[m] = spGetC0(m) end
                joints[name], from[name] = m, spGetC0(m)
            end
        end
        model:SetAttribute("Windup", true) -- pausa o idle
        local d = (target.Position - root.Position).Magnitude
        local windTime = 0.3 + 0.5 * math.clamp((d - 6) / 24, 0, 1)
        local t0, rel, startRot = os.clock(), nil, nil
        while root.Parent and model.Parent and target.Parent do
            local k = math.clamp((os.clock() - t0) / windTime, 0, 1)
            local dir = V(target.Position.X - root.Position.X, 0, target.Position.Z - root.Position.Z)
            if dir.Magnitude < 0.1 then dir = V(0, 0, -1) end
            local origin = CFrame.lookAt(root.Position, root.Position + dir)
            local forward = CFG.forward + math.max(dir.Magnitude - 5 - CFG.forward, 0)
            if not rel then
                local start = origin:ToObjectSpace(sRoot.CFrame)
                rel, startRot = start.Position, start.Rotation
            end
            local side = rel.X > 0 and 1 or -1
            local goal = V(0, 0.25, -forward)
            local e = smooth(k)
            local u = 1 - e
            local pos = rel * u^3 + V(side * 6, 1.6, 2.5) * (3 * u^2 * e)
                + V(side * 5, 0.6, goal.Z - 0.5) * (3 * u * e^2) + goal * e^3
            local turn = -side * math.sin(math.pi * k) * 0.9
            local rot = startRot:Lerp(CFrame.Angles(0, turn, side * math.sin(math.pi * k) * 0.25), smooth(math.clamp(k / 0.25, 0, 1)))
            sRoot.CFrame = origin * CFrame.new(pos) * rot

            local prevT, prev = 0, nil
            for _, key in ipairs(KEYS) do
                if k <= key[1] then
                    local a = smooth(math.clamp((k - prevT) / (key[1] - prevT), 0, 1))
                    for name, m in pairs(joints) do
                        local base = SP_BASE_C0[m]
                        local begin = prev and base * deg(prev[name]) or from[name]
                        spSetC0(m, begin:Lerp(base * deg(key[2][name]), a))
                    end
                    break
                end
                prevT, prev = key[1], key[2]
            end
            if k >= 1 then break end
            RunService.RenderStepped:Wait()
        end
        model:SetAttribute("Windup", nil)
    end

    function STAND_POSE.kcBarrage(stand, root, target, stun)
        local rigs, conn, noclip = {}, nil, nil
        local folder = Instance.new("Folder")
        folder.Name = "TWBarrage"
        folder.Parent = workspace

        local pasta = Instance.new("Model")
        pasta.Name = "FantasmasTW"
        pasta:SetAttribute("StandFX", true)
        local contorno = Instance.new("Highlight")
        contorno.FillTransparency, contorno.OutlineTransparency = 1, 0.15
        contorno.OutlineColor = Color3.new(0, 0, 0)
        contorno.DepthMode = Enum.HighlightDepthMode.Occluded
        contorno.Parent = pasta
        pasta.Parent = folder

        local function newRig(main)
            local model = stand:Clone()
            model.Name = "StandFX"
            model:SetAttribute("StandFX", true)
            local rig = {model = model, limbs = {}, solid = {}}
            -- guarda as peças soldadas em cada membro antes de ancorar tudo
            local welded = {}
            for _, d in ipairs(model:GetDescendants()) do
                if d:IsA("Weld") and d.Part0 and d.Part1 and d.Part0.Parent == model then
                    local list = welded[d.Part0.Name] or {}
                    welded[d.Part0.Name] = list
                    list[#list + 1] = {p = d.Part1, rel = d.C0 * d.C1:Inverse()}
                    d:Destroy()
                end
            end
            for _, d in ipairs(model:GetDescendants()) do
                if d:IsA("Motor6D") or d:IsA("AnimationConstraint") or d:IsA("Trail") or (d:IsA("Highlight") and not main) then
                    d:Destroy()
                elseif d:IsA("BasePart") then
                    d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch, d.CastShadow = true, false, false, false, false
                    rig.solid[#rig.solid + 1] = d
                end
            end
            for _, name in ipairs(ALL) do
                local part = model:FindFirstChild(name)
                if part then
                    local limb = {part = part, fx = {part}, trails = {}, pieces = welded[name] or {}}
                    for _, piece in ipairs(limb.pieces) do limb.fx[#limb.fx + 1] = piece.p end
                    for _, c in ipairs(part:GetChildren()) do
                        if c:IsA("Decal") then limb.fx[#limb.fx + 1] = c end
                    end
                    if name == "Right Arm" or name == "Left Arm" then
                        for _, axis in ipairs({V(0.48, 0, 0), V(0, 0, 0.48)}) do
                            local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
                            a0.Position, a1.Position = V(0, -0.75, 0) + axis, V(0, -0.75, 0) - axis
                            a0.Parent, a1.Parent = part, part
                            local tr = Instance.new("Trail")
                            tr.Attachment0, tr.Attachment1 = a0, a1
                            tr.Color = ColorSequence.new(WORLD_GOLD_HOT, WORLD_GOLD)
                            tr.Transparency = NumberSequence.new(0.55, 1)
                            tr.WidthScale = NumberSequence.new(1, 0.4)
                            tr.Lifetime, tr.MinLength, tr.LightEmission = 0.09, 0.02, 0.15
                            tr.Enabled = false
                            tr.Parent = part
                            limb.trails[#limb.trails + 1] = tr
                        end
                    end
                    rig.limbs[name] = limb
                end
            end
            model.Parent = main and folder or pasta
            rigs[#rigs + 1] = rig
            return rig
        end

        local function move(rig, name, cf)
            local l = rig.limbs[name]
            if not l then return end
            l.part.CFrame = cf
            for _, piece in ipairs(l.pieces) do piece.p.CFrame = cf * piece.rel end
        end
        local function show(rig, name, alpha, trail, clear)
            local l = rig.limbs[name]
            if not l then return end
            for _, d in ipairs(l.fx) do d.Transparency = 1 - (1 - (d:GetAttribute("Shown") or 0)) * alpha end
            for _, tr in ipairs(l.trails) do
                if clear then tr:Clear() end
                tr.Enabled = trail == true
            end
        end
        local function hideStand(hidden)
            for _, d in ipairs(stand:GetDescendants()) do
                if d:IsA("BasePart") or d:IsA("Decal") then
                    d.LocalTransparencyModifier = hidden and 1 or 0
                elseif d:IsA("Highlight") then
                    d.Enabled = not hidden
                end
            end
        end

        local main = newRig(true)
        local ghosts = {}
        for i = 1, CFG.ghosts do
            ghosts[i] = {rig = newRig(false), start = -1, side = (i % 2 == 0) and 1 or -1, hit = Vector3.zero, shift = Vector3.zero}
        end
        hideStand(true)
        noclip = RunService.Stepped:Connect(function()
            for _, rig in ipairs(rigs) do
                for _, p in ipairs(rig.solid) do p.CanCollide = false end
            end
        end)

        local arms = {
            [1]  = {start = -10, dur = 0.28, hit = Vector3.zero, landed = true},
            [-1] = {start = -10, dur = 0.28, hit = Vector3.zero, landed = true},
        }
        local yaw, yawV, pitch, pitchV, push, pushV, shift, shiftV = 0, 0, 0, 0, 0, 0, 0, 0
        local t, nextPunch, turn, gi, windAcc = 0, 0, 1, 0, 0
        local finStart, hitDone, stopped = nil, false, false
        local finisher = math.random(2) == 1 and 1 or -1
        local lastBody
        local stop, punches = 0, 0
        local last = {bx = 0, roll = 0, crouch = 0, lunge = 0, twist = 0, lean = 0}

        local ctl = {}
        function ctl.stop()
            if stopped then return end
            stopped = true
            if conn then conn:Disconnect() end
            noclip:Disconnect()
            folder:Destroy()
            if stand.Parent then hideStand(false) end
        end
        -- saída suave: para de socar, some os fantasmas e funde a pose na do Stand real
        local easeStart, easeDur
        function ctl.ease(d)
            easeStart, easeDur = easeStart or t, d
        end

        -- soco final: trava até o frame do impacto
        function ctl.finisher()
            finStart = finStart or t
            -- volta só depois do hit-stop: o launch sai no instante em que o frame destrava
            while (not hitDone or stop > 0) and not stopped do RunService.RenderStepped:Wait() end
        end
        -- espera o follow-through terminar mesmo se o som for curto
        function ctl.settle()
            while finStart and not stopped and t - finStart < CFG.finish do RunService.RenderStepped:Wait() end
        end

        conn = RunService.RenderStepped:Connect(function(dt)
            if not (root.Parent and stand.Parent) then ctl.stop() return end
            dt = math.min(dt, 1 / 30)
            if stop > 0 then stop -= dt return end -- hit-stop: tudo congela
            t += dt
            local aimRoot = (stun and stun.root and stun.root.Parent) and stun.root or target
            local aim = aimRoot.Parent and aimRoot.Position
            if aim and stun and stun.applied then aim -= stun.applied end -- ignora o empurrão que nós mesmos demos
            local dir = aim and V(aim.X - root.Position.X, 0, aim.Z - root.Position.Z)
                or V(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
            if dir.Magnitude < 0.1 then dir = V(0, 0, -1) end
            local origin = CFrame.lookAt(root.Position, root.Position + dir)
            local forward, reach = CFG.forward, CFG.reach
            if aim then
                forward += math.max(dir.Magnitude - 5 - forward, 0) * smooth(math.clamp(t / CFG.glide, 0, 1))
                reach = math.clamp(-(dir.Magnitude - forward) + CFG.touch, -7.5, -2.5)
            end

            local finishing = finStart ~= nil
            local e = finishing and math.clamp((t - finStart) / CFG.finish, 0, 1) or 0
            local ramp = math.clamp(t / CFG.tempoRamp, 0, 1)
            local rampIn = math.clamp(t / 0.4, 0, 1)
            local bandLow, bandHigh
            if target.Parent then bandLow, bandHigh = aimBand(target) end
            local refBody = lastBody or (origin * CFrame.new(0, 0.25, -forward))

            local k = easeStart and smooth(math.clamp((t - easeStart) / easeDur, 0, 1)) or 0

            if not finishing and not easeStart and t >= nextPunch then
                punches += 1
                local heavy = punches % CFG.heavyEvery == 0
                nextPunch = t + (CFG.slow + (CFG.fast - CFG.slow) * ramp) * (heavy and 2 or 1)
                local a = arms[turn]
                a.start, a.landed = t, false
                a.dur = heavy and 0.2 or (CFG.punchDur - CFG.punchDurDrop * ramp)
                a.kind = heavy and 2 or (punches % 3 == 0 and 1 or 0) -- 0 direto, 1 gancho, 2 uppercut
                local hx, hz = rand(-CFG.hitX, CFG.hitX) + turn * 0.25, reach - rand(0, 0.7)
                local wy = bandLow and (heavy and bandHigh or rand(bandLow, bandHigh))
                local hy = wy and hitLocalY(refBody, wy, hx, hz) or rand(-0.7, 1.2)
                a.hit = V(hx, hy, hz)
                for _ = 1, CFG.ghostPerPunch do
                    gi = gi % #ghosts + 1
                    local g = ghosts[gi]
                    g.start, g.fresh, g.landed = t, true, false
                    local gx, gz = rand(-1.6, 1.6), reach - rand(-0.4, 0.8)
                    local gy = bandLow and hitLocalY(refBody, rand(bandLow - CFG.hitPad, bandHigh + CFG.hitPad), gx, gz) or rand(-1.3, 1.8)
                    g.hit = V(gx, gy, gz)
                    g.shift = V(g.side * rand(0.4, 1.7), rand(-0.25, 0.25), rand(-0.2, 0.8))
                end
                turn = -turn
            end

            yawV += (-170 * yaw - 11 * yawV) * dt;       yaw += yawV * dt
            pitchV += (-150 * pitch - 10 * pitchV) * dt; pitch += pitchV * dt
            pushV += (-130 * push - 14 * pushV) * dt;    push += pushV * dt
            shiftV += (-90 * shift - 6 * shiftV) * dt;   shift += shiftV * dt

            local sway = math.sin(t * 2.2)
            local f = finisher
            local twist, bx, roll, crouch, lunge, lean
            if not finishing then
                local on = rampIn * (1 - k)
                bx = math.sin(t * 5) * 0.32 * on                      -- balanço em 8
                roll = -math.cos(t * 5) * 0.1 * on
                crouch = (0.15 + math.abs(math.sin(t * 10)) * 0.1) * on
                lunge = smooth(math.clamp(t / 2.6, 0, 1)) * CFG.lunge * (1 - k)
                twist = math.sin(t * 10) * 0.12 * on
                lean = CFG.lean * on
                last.bx, last.roll, last.crouch, last.lunge, last.twist, last.lean = bx, roll, crouch, lunge, twist, lean
            else
                bx, roll, crouch, lunge, twist, lean = 0, 0, 0, last.lunge, 0, CFG.lean
                if e < 0.34 then            -- windup torcido e agachado
                    local q = smooth(math.clamp((e - 0.08) / 0.26, 0, 1))
                    twist, crouch, lean = -1.45 * q * f, 0.7 * q, CFG.lean - 0.5 * q
                    lunge, roll = last.lunge * (1 - q) - 1.3 * q, -0.18 * q * f
                elseif e < CFG.hitAt then   -- investida
                    local q = ((e - 0.34) / (CFG.hitAt - 0.34)) ^ 2
                    twist, crouch, lean = (-1.45 + 2.75 * q) * f, 0.7 + 0.2 * q, -0.24 + 0.85 * q
                    lunge, roll = -1.3 + 3.6 * q, (-0.18 + 0.4 * q) * f
                else                        -- follow-through com mola
                    local x = e - CFG.hitAt
                    local w = math.exp(-x * 5) * math.cos(x * 17)
                    local q = smooth(math.clamp((e - 0.66) / 0.34, 0, 1))
                    twist = (1.05 + 0.3 * w) * (1 - q) * f
                    crouch = (0.55 + 0.3 * w) * (1 - 0.8 * q)
                    lean = (0.45 + 0.2 * w) * (1 - q) - 0.1 * q
                    lunge, roll = 2.3 * (1 - 0.6 * q), 0.2 * w * f
                end
                local b = smooth(math.clamp(e / 0.08, 0, 1)) -- funde com a pose do loop
                bx = last.bx + (bx - last.bx) * b
                roll = last.roll + (roll - last.roll) * b
                crouch = last.crouch + (crouch - last.crouch) * b
                twist = last.twist + (twist - last.twist) * b
                lean = last.lean + (lean - last.lean) * b
                k = math.max(k, smooth(math.clamp((e - 0.85) / 0.15, 0, 1))) -- devolve pro Stand real
            end

            if stun and stun.setOffset then
                local lift = 0
                if finishing and not hitDone then
                    lift = math.sin(math.clamp((e - 0.06) / 0.45, 0, 1) * math.pi) * CFG.lift
                end
                local pushed = finishing and last.lunge or lunge
                stun.setOffset(origin.LookVector * pushed + V(0, lift, 0))
            end

            local body = origin
                * CFrame.new(bx + shift, math.sin(t * 5.2) * 0.04 + 0.25 - crouch, -forward - push - lunge)
                * CFrame.Angles(-lean + pitch + math.sin(t * 3.1) * 0.035, yaw + twist + sway * 0.02, roll)
            lastBody = body

            local finalY = 0.2
            if finishing and bandLow then finalY = hitLocalY(body, (bandLow + bandHigh) / 2, finisher * 0.2, reach - 2.4) end

            for side, a in pairs(arms) do
                local fist, ext = guardAt(side), 0
                if finishing then
                    local guard = guardAt(side)
                    local q = smooth(math.clamp((e - 0.66) / 0.34, 0, 1))
                    local high = V(side * 0.3, 2, reach)
                    if side ~= finisher then
                        if e < 0.08 then          -- uppercut que levanta o alvo
                            local u = outCubic(e / 0.08)
                            fist, ext = bezier(guard, V(side * 2.8, -2.4, -2), high, u), u
                        elseif e < 0.34 then      -- mira no alvo
                            fist, ext = high:Lerp(V(side * 0.5, 0.7, -3.6), smooth((e - 0.08) / 0.26)), 0.5
                        else                      -- chicoteia pra trás
                            local u = smooth(math.clamp((e - 0.34) / 0.08, 0, 1))
                            fist = V(side * 0.5, 0.7, -3.6):Lerp(V(side * 2.6, -0.7, 1), u):Lerp(V(side * 0.2, 0.5, -1.2), q)
                            ext = -0.3 * (1 - q)
                        end
                    else
                        local back = V(side * 2.6, -0.9, 1.6)
                        local slam = V(side * 0.1, finalY, reach - 2.4)
                        if e >= 0.08 and e < 0.34 then
                            local u = smooth((e - 0.08) / 0.26)
                            fist = guard:Lerp(back, u) + V(rand(-0.07, 0.07), rand(-0.07, 0.07), 0) * u
                            ext = -0.5 * u
                        elseif e >= 0.34 and e < CFG.hitAt then
                            local u = ((e - 0.34) / (CFG.hitAt - 0.34)) ^ 2
                            fist, ext = bezier(back, V(side * 3.4, -0.6, -2), slam, u), -0.5 + 2.3 * u
                        elseif e >= CFG.hitAt then
                            fist, ext = slam:Lerp(V(side * 1.2, 0.2, -1.9), q), 1.8 * (1 - q)
                        end
                    end
                else
                    local p = math.clamp((t - a.start) / a.dur, 0, 1)
                    if p > 0 and p < 1 then
                        fist, ext = punchPath(side, a.hit, p)
                        if a.kind == 1 and p < 0.8 then
                            fist += V(side * math.sin(p / 0.8 * math.pi) * 1.3, 0, 0)
                        elseif a.kind == 2 then
                            fist -= V(0, math.sin(math.clamp(p / CFG.t2, 0, 1) * math.pi) * 2.2, 0)
                        end
                        if p >= CFG.t2 and not a.landed then
                            a.landed = true
                            local h = a.kind == 2 and 2.2 or 1
                            yawV += side * (0.8 + ramp * 0.3) * 2.2 * h
                            shiftV += side * 0.6 * h
                            pitchV -= 1.2 * h
                            pushV += 3 * h
                            if a.kind == 2 then
                                stop = 0.045
                                cameraShake(0.14, 0.7)
                                barrageRing(body * a.hit, origin.LookVector, 8, WORLD_GOLD_HOT)
                            end
                            barrageRing(body * (a.hit + V(0, 0, -0.2)), origin.LookVector, 3 + ramp, WORLD_GOLD)
                            if stun then stun.hit(body * a.hit, origin.LookVector, (1.25 + ramp * 0.35) * h) end
                            smear(body * V(side * 1.3, 0.55, -0.4), body * a.hit)
                        end
                    else
                        fist = guardAt(side) + V(math.sin(t * 6 + side) * 0.1, math.sin(t * 12 + side) * 0.07, 0)
                    end
                end
                local shoulder = V(side * (1.5 - 0.25 * ext), 0.55 + 0.1 * ext, 0.25 - 0.9 * ext)
                move(main, ARMS[side], armCF(body * shoulder, body * fist, side * (-0.35 + 1.25 * ext)))
                show(main, ARMS[side], 1, ext > 0.15)
            end

            if finishing and e >= CFG.hitAt and not hitDone then
                hitDone = true
                stop = CFG.hitStop
                yawV, pitchV, pushV = 0, 2.5, -4
                local hitPos = body * V(finisher * 0.2, finalY, reach - 2.4)
                smear(body * V(finisher * 1.3, 0.55, -0.4), hitPos)
                barrageRing(hitPos, origin.LookVector, 16, WORLD_GOLD_HOT)
                for _ = 1, 40 do wind(origin, forward, -13) end
                task.spawn(CINE.impactFrames, hitPos)
            end

            move(main, "Torso", body)
            show(main, "Torso", 1)
            move(main, "Head", body * CFrame.new(0, 1.5, 0) * CFrame.Angles(-pitch * 0.9 + lean * 0.6 + math.rad(2), -yaw - twist * 0.8 + sway * 0.02, 0))
            show(main, "Head", 1)
            for side, name in pairs({[-1] = "Left Leg", [1] = "Right Leg"}) do
                local load = side * shift
                local swing = 0.35 - yaw * side * 0.6 + push * 0.2 + load * 0.35 - crouch * 0.7
                    + (finishing and 0 or side * math.sin(t * 10) * 0.14 * rampIn)
                local hip = -(yaw + twist + sway * 0.02) * 0.5
                local off = side == -1 and V(-0.28, 1.06, -0.68) or V(0, -0.28, 0.24)
                move(main, name, body * CFrame.new(side * (0.5 + crouch * 0.25), -1 + math.max(0, -load) * 0.3 + crouch * 0.5, 0)
                    * CFrame.Angles(-swing, hip, side * 0.08) * CFrame.new(off * 0.4) * CFrame.new(0, -1, 0))
                show(main, name, 1)
            end
            local hrp = main.model:FindFirstChild("HumanoidRootPart")
            if hrp then hrp.CFrame = body end

            if k > 0 then
                for _, name in ipairs(ALL) do
                    local l, real = main.limbs[name], stand:FindFirstChild(name)
                    if l and real then move(main, name, l.part.CFrame:Lerp(real.CFrame, k)) end
                end
            end

            for _, g in ipairs(ghosts) do
                local name = ARMS[g.side]
                local p = (t - g.start) / CFG.ghostLife
                for _, other in ipairs(ALL) do
                    if other ~= name then show(g.rig, other, 0) end
                end
                if g.start >= 0 and p < 1 and not finishing then
                    if stun and not g.landed and p >= 0.3 then
                        g.landed = true
                        stun.hit(body * g.hit, origin.LookVector, 0.35)
                    end
                    local q = math.min(CFG.t1 + 0.7 * p, 1)
                    local fist = punchPath(g.side, g.hit, q) + g.shift * CFG.ghostSpread
                    local shoulder = V(g.side * 1.5, 0.55, 0.2) + g.shift
                    move(g.rig, name, armCF(body * shoulder, body * fist, g.side * p))
                    show(g.rig, name, 1 - k, k < 0.5, g.fresh)
                    g.fresh = false
                else
                    show(g.rig, name, 0, false, true)
                end
            end

            if not finishing and not easeStart then
                windAcc += dt * CFG.windRate
                while windAcc >= 1 do
                    windAcc -= 1
                    wind(origin, forward, 7)
                end
            end
        end)
        return ctl
    end
end)()

local function performBarragem()
	if not canUseStrict("Barragem") then return end
lockAbility("Barragem")  -- Bloqueia imediatamente
	if not isStandActive or not currentStand or isAttacking then return end

	local root = character:FindFirstChild("HumanoidRootPart")
	if not root then return end

	local targetRoot = getClosestTarget(12)
	if not targetRoot then
		showSpeechBubble(102362181377695, "right", 2.5)
		return
	end

	local targetHum = targetRoot.Parent:FindFirstChildOfClass("Humanoid")
	if not targetHum then
		isAttacking = false
		return
	end

	isAttacking = true

	-- ══════════════════════════════════════════════════════════════════
	-- 🏃 ANIMAÇÃO DE IDA: Stand avança até o alvo antes de começar a barragem
	-- ══════════════════════════════════════════════════════════════════
	STAND_POSE.kcWindup(currentStand, root, targetRoot)
	-- ══════════════════════════════════════════════════════════════════

	-- 🔊 Carrega o som e lê a duração REAL (a barragem inteira dura isso)
	local mudaSound = Instance.new("Sound")
	mudaSound.Name = "BarragemSound"
	mudaSound.SoundId = BARRAGEM.SoundId
	mudaSound.Volume = BARRAGEM.SoundVolume
	mudaSound.Parent = workspace
	local totalTime = BARRAGEM.getSoundLength(mudaSound)
	Debris:AddItem(mudaSound, totalTime + 2)

	-- O Stand pode ter sumido enquanto o som carregava
	local stand = currentStand
	if not stand or not stand.Parent or not isStandActive then
		mudaSound:Destroy()
		isAttacking = false
		return
	end

	local normalTime = BARRAGEM.NormalLength
	mudaSound.Looped = totalTime < normalTime -- som curto: repete até fechar o tempo
	cameraShake(normalTime, 0.5)
	showSpeechBubble(82682258182370, "left", normalTime, stand:FindFirstChild("Head"))

	local sRoot = stand:FindFirstChild("HumanoidRootPart")
	local sHum = stand:FindFirstChildOfClass("Humanoid")

	-- Corrige o rig antes de animar
	spFixRig(stand)

	-- animação do jogador (Dio)
	local playerBarrageTrack = STAND_POSE.playerAnim(STAND_POSE.PlayerAnims.Barrage, 1, not BARRAGEM.FitPlayerAnim)
	if playerBarrageTrack and BARRAGEM.FitPlayerAnim then
		task.spawn(function()
			local waited = 0
			while playerBarrageTrack.Length <= 0 and waited < 2 do waited += task.wait() end
			if playerBarrageTrack.Length > 0 and playerBarrageTrack.IsPlaying then
				playerBarrageTrack:AdjustSpeed(playerBarrageTrack.Length / totalTime)
			end
		end)
	end

	-- Stand: sua animação do editor (se ligada) ou a pose procedural
	local state = { finishT0 = nil }
	local custom = STAND_POSE.anim.play("muda")
	local stun = STAND_POSE.newStun(targetRoot.Parent)
	local kc = not custom and STAND_POSE.kcBarrage(stand, root, targetRoot, stun) or nil

	-- ▶️ Som e relógio da barragem começam JUNTOS
	mudaSound:Play()
	local tStart = os.clock()
	local tEnd = tStart + totalTime                                   -- fim do som = fim do finisher
	local tNormalEnd = tStart + normalTime                           -- fim da barragem normal
	local tEase = tNormalEnd - BARRAGEM.EaseOut                      -- começa a desacelerar
	local windup = 0.76                                               -- enrolar o corpo antes do soco final
	local loopTime = math.max(totalTime - windup - BARRAGEM.FollowThrough, BARRAGEM.MinLoopTime)
	local tLoopEnd = tStart + loopTime
	local dmgPerHit = BARRAGEM.TotalDamage / math.max(1, math.floor(normalTime / BARRAGEM.TickInterval))

	-- Stand cola no alvo, de frente, tremendo de tanta velocidade
	-- standDist  = distância horizontal do Stand até o alvo (studs)
	-- standLift  = quanto o Stand sobe ACIMA do HumanoidRootPart do alvo
	--              (HRP fica na cintura; +1.5 coloca o Stand na altura do torso/pescoço)
	local standDist, standLift = 3.4, 1.5
	local followConn = RunService.RenderStepped:Connect(function(dt)
		if not (sRoot and sRoot.Parent and targetRoot and targetRoot.Parent and root.Parent) then return end
		local rp, tp = root.Position, targetRoot.Position
		local flat = Vector3.new(tp.X - rp.X, 0, tp.Z - rp.Z)
		if flat.Magnitude > 0.05 then
			flat = flat.Unit
		else
			local lv = root.CFrame.LookVector
			flat = Vector3.new(lv.X, 0, lv.Z).Unit
		end
		local calm = state.easing and math.clamp(1 - (os.clock() - state.easing) / 0.3, 0, 1) or 1
		local shake = Vector3.new(math.random() - 0.5, (math.random() - 0.5) * 0.6, math.random() - 0.5) * 0.22 * calm
		-- ✅ Altura baseada no alvo + standLift → Stand fica no torso/pescoço, não na cintura
		local pos = tp - flat * standDist + Vector3.new(0, standLift, 0) + shake
		local aimY = tp.Y + standLift   -- olha para a mesma altura que está posicionado
		local goal = CFrame.lookAt(pos, Vector3.new(tp.X, aimY, tp.Z))
		sRoot.CFrame = sRoot.CFrame:Lerp(goal, 1 - math.exp(-dt * 22))
	end)

	-- VFX contínuos: trilhas, faíscas e MUITOS BRAÇOS
	local trails = custom and attachBarrageTrails(stand) or {}
	local sparkAtt, sparks = createBarrageSparks(targetRoot)
	local arms = custom and BARRAGEM.createArms(stand, targetRoot) or nil

	local camCtl = nil -- 🎬 câmera da barragem (ideia 4)
	do local okc, c = pcall(CINE.barrageCamStart, normalTime); if okc then camCtl = c end end
	local finisherFired = false -- 1 finisher por barrage
	local interrupted = false   -- alvo sumiu no meio (o som é cortado no fim)
	local i = 0
	while os.clock() < (finisherFired and tLoopEnd or tNormalEnd) do
		if not (targetRoot and targetRoot.Parent and targetHum and targetHum.Parent) then
			interrupted = true
			break
		end
		i += 1

		if not finisherFired and not state.easing and os.clock() >= tEase then
			state.easing = os.clock()
			local d = math.max(tNormalEnd - os.clock() - 0.05, 0.1)
			if kc then kc.ease(d) end
			if arms then arms.stop() end
			if custom then STAND_POSE.anim.play(nil) end
			TweenService:Create(mudaSound, TweenInfo.new(d, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {Volume = 0}):Play()
		end

		targetHum:TakeDamage(math.min(dmgPerHit, math.max(targetHum.Health - 1, 0))) -- não mata antes do soco final

		if stun and not kc then
			local at = stun.root
			if at and at.Parent then
				stun.hit(at.Position + Vector3.new(math.random() * 1.6 - 0.8, math.random() * 2.2 - 0.6, 0), at.Position - root.Position, 0.9)
			end
		end

		-- ========== VFX DE SANGUE ==========
		if i % 3 == 0 then
			EmitBloodVFX(targetRoot.Parent)
		end

		-- ========== VFX DO BARRAGE ==========
		if sparks then sparks:Emit(5) end
		if camCtl then camCtl.hit(i) end
		if i % 6 == 0 then
			local dv = targetRoot.Position - root.Position
			if dv.Magnitude > 0.01 then barrageRing(targetRoot.Position, dv.Unit, 9, WORLD_GOLD) end
		end

		mudaComboCount = mudaComboCount + 1
		if mudaComboCount % 5 == 0 then
			showComboCounter()
		end

		if targetHum.Health <= FINISHER_HEALTH_THRESHOLD and not isFinisherActive and not finisherFired and not state.easing and os.clock() < tLoopEnd then
			finisherFired = true
			mudaSound.Looped = false
		end

		-- Dio vira de frente pro alvo
		if root and root.Parent then
			local dir = (targetRoot.Position - root.Position)
			local flatDir = Vector3.new(dir.X, 0, dir.Z)
			if flatDir.Magnitude > 0.1 then
				flatDir = flatDir.Unit
				local targetLookCF = CFrame.lookAt(root.Position, root.Position + flatDir)
				root.CFrame = root.CFrame:Lerp(targetLookCF, 0.25)
			end
		end

		task.wait(BARRAGEM.TickInterval)
	end

	-- ========== SOCO FINAL: enrola o corpo e solta o golpe forte ==========
	-- ✅ FIX: braços extras somem ANTES do soco final, igual ao anime —
	-- só o braço principal do Stand aparece no impacto final.
	if arms then arms.stop() end

	-- vida baixa só no fim da barragem também ganha finisher
	if not finisherFired and not interrupted and targetHum.Parent and targetHum.Health <= FINISHER_HEALTH_THRESHOLD then
		finisherFired = true
		mudaSound.Looped = false
	end

	if finisherFired and targetRoot and targetRoot.Parent and root and root.Parent then
		if custom then
			-- soco final com a animação do King Crimson
			STAND_POSE.anim.play(nil)
			kc = STAND_POSE.kcBarrage(stand, root, targetRoot, stun)
		end
		if camCtl then camCtl.stop() end -- 🎬 FOV volta ao normal antes do soco final
		if kc then kc.finisher() end
		if targetRoot and targetRoot.Parent then startFinisher(targetRoot) end -- fling no frame do soco

		if targetRoot and targetRoot.Parent then
			local dv = targetRoot.Position - root.Position
			local hitDir = dv.Magnitude > 0.01 and dv.Unit or root.CFrame.LookVector

			if stun then
				stun.final(targetRoot.Position + Vector3.new(0, 0.6, 0), hitDir)
				task.delay(0.35, function() stun.launch(hitDir) end)
			end
			barrageRing(targetRoot.Position, hitDir, 18, WORLD_GOLD_HOT)
			barrageRing(targetRoot.Position, hitDir, 11, WORLD_GOLD)
			if sparks then sparks:Emit(28) end
			barrageScreenFlash()
			cameraShake(0.7, 2.6)
			if camCtl then camCtl.finish() end
			cinematicZoom(0.5, 60)
			-- o lançamento visual espera o fling: senão teu root persegue um alvo que só voou na tua tela
			task.delay(0.35, function()
				endFinisher()
				if not (targetRoot and targetRoot.Parent) then return end
				pcall(CINE.finalImpact, targetRoot, {targetRoot.Parent, stand, character}) -- 🎬 pausa 0.08s + slow-mo (ideia 4)
	
				local att = Instance.new("Attachment", (targetRoot and targetRoot.Parent) and targetRoot or workspace)
				local vel = Instance.new("LinearVelocity", att)
				vel.MaxForce = math.huge
				vel.VectorVelocity = hitDir * 650 + Vector3.new(0, 220, 0)
				local rot = Instance.new("AngularVelocity", att)
				rot.MaxTorque = math.huge
				rot.AngularVelocity = Vector3.new(800, 1200, 800)
				pcall(CINE.rampKnockback, vel, rot, vel.VectorVelocity, rot.AngularVelocity) -- 🎬 knockback em câmera lenta que acelera
				Debris:AddItem(att, 0.8)
				if targetHum.Parent and targetHum.Health <= 1 then targetHum.Health = 0 end
			end)
		end

		-- follow-through: espera o RESTO do som (a barragem termina junto com o áudio)
		task.wait(math.max(tEnd - os.clock(), 0.45)) -- cobre o lançamento atrasado
	end

	task.delay(3, function()
		if isFinisherActive then
			endFinisher()
		end
	end)

	-- ========== LIMPEZA ==========
	if interrupted and kc and not state.easing then
		state.easing = os.clock()
		kc.ease(0.3)
		task.wait(0.32)
	end
	if kc and finisherFired and not interrupted then kc.settle() end
	if kc then kc.stop() end
	if stun then stun.release() end
	if playerBarrageTrack then playerBarrageTrack:Stop() end
	STAND_POSE.anim.play(nil)
	StandPose.stop(STAND_POSE.FadeOut)
	if followConn then followConn:Disconnect() end
	if arms then arms.stop() end
	cleanupBarrageTrails(trails)
	if camCtl then camCtl.finish() end
	if sparks then sparks.Enabled = false end
	if sparkAtt then Debris:AddItem(sparkAtt, 1) end

	if interrupted and mudaSound.Parent then
		-- alvo sumiu no meio: mesma saída suave
		TweenService:Create(mudaSound, TweenInfo.new(0.3), {Volume = 0}):Play()
		task.delay(0.3, function()
			if mudaSound.Parent then mudaSound:Stop() end
		end)
	elseif not finisherFired and mudaSound.Parent then
		-- o volume já desceu durante a saída suave
		task.delay(0.1, function()
			if mudaSound.Parent then mudaSound:Stop() end
		end)
	end

mudaComboCount = 0
if comboDisplay then
	comboDisplay:Destroy()
	comboDisplay = nil
end

	task.delay(0.6, function()
		if currentStand then
			local sRoot2 = currentStand:FindFirstChild("HumanoidRootPart")
			local root2  = character:FindFirstChild("HumanoidRootPart")
			if sRoot2 and root2 then
				-- ══════════════════════════════════════════════════════════════
				-- 🔙 ANIMAÇÃO DE VOLTA: Stand recua em dois tempos
				--   1) Puxa levemente para trás/cima (antecipação, 0.08s)
				--   2) Dash de volta à posição de descanso com Elastic (0.45s)
				-- ══════════════════════════════════════════════════════════════
				local homeCF = root2.CFrame * CFrame.new(STAND_OFFSET)

				-- Passo 1: leve recuo (antecipação)
				local pullbackCF = sRoot2.CFrame * CFrame.new(0, 0.6, -0.8)
				TweenService:Create(sRoot2, TweenInfo.new(
					0.08,
					Enum.EasingStyle.Quad,
					Enum.EasingDirection.Out
				), { CFrame = pullbackCF }):Play()

				task.wait(0.08)

				-- Passo 2: dash de volta com Elastic (pequeno "bounce" ao chegar)
				TweenService:Create(sRoot2, TweenInfo.new(
					0.45,
					Enum.EasingStyle.Back,
					Enum.EasingDirection.Out
				), { CFrame = homeCF }):Play()
			end
		end
		lastUsed["Barragem"] = tick()
		showCooldownOnButton(barragemBtn, "Barragem")
		isAttacking = false
	end)
end

-- ==================== FUNÇÃO DE ARREMESSO DE FACA CORRIGIDA ====================
local function performKnifeThrow()
    if not canUseStrict("Knife") then return end
    
    if isAttacking then return end
    
    lockAbility("Knife") 
    
    local isStandAttacking = (isStandActive and currentStand ~= nil)
    local attackerModel = isStandAttacking and currentStand or character
    local attackerRoot = attackerModel:FindFirstChild("HumanoidRootPart")
    local attackerHum = attackerModel:FindFirstChildOfClass("Humanoid")
    local charRoot = character:FindFirstChild("HumanoidRootPart")
    local camera = workspace.CurrentCamera
    
    if not attackerRoot or not attackerHum or not charRoot then return end
    
    local target = nil
    if isStandAttacking then 
        target = getClosestTarget(50) 
        if not target then 
            showSpeechBubble(102362181377695, "right", 2.5) 
            return 
        end 
    end
    
    isAttacking = true
    
    -- Direção do tiro
    local shootDir = (isStandAttacking and target) and (target.Position - attackerRoot.Position).Unit or camera.CFrame.LookVector
    
    -- ==================== LOOK AT PARA O PLAYER (QUANDO SEM STAND) ====================
    if not isStandAttacking then
        -- Player olha na direção do tiro (usando câmera)
        local lookTarget = charRoot.Position + Vector3.new(shootDir.X, 0, shootDir.Z).Unit * 10
        local lookCF = CFrame.lookAt(charRoot.Position, lookTarget)
        TweenService:Create(charRoot, TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            CFrame = lookCF
        }):Play()
    end
    
    -- posição de arremesso calculada a partir de onde o boneco está AGORA
    local function knifeGoal()
        if target and target.Parent then
            local d = target.Position - charRoot.Position
            if d.Magnitude > 0.1 then
                return CFrame.lookAt(charRoot.Position + d.Unit * 3.8, target.Position)
            end
        end
        return charRoot.CFrame * CFrame.new(0, 0, -3.8)
    end

    -- ==================== LOOK AT PARA O STAND (QUANDO COM STAND) ====================
    if isStandAttacking then
        local t0, fromOff = os.clock(), attackerRoot.Position - charRoot.Position
        local fromRot = attackerRoot.CFrame.Rotation
        repeat
            local a = math.clamp((os.clock() - t0) / 0.25, 0, 1)
            local e = 1 - (1 - a) ^ 4
            local goal = knifeGoal()
            attackerRoot.CFrame = CFrame.new(charRoot.Position + fromOff:Lerp(goal.Position - charRoot.Position, e))
                * fromRot:Lerp(goal.Rotation, e)
            if a < 1 then RunService.RenderStepped:Wait() end
        until a >= 1 or not attackerRoot.Parent or not charRoot.Parent
    end
    
    -- ==================== ANIMAÇÃO PROCEDURAL (SEM ID) ====================
    -- Player = arremesso único | Stand = duas facas alternadas (variant do Stand)
    local cfg = KNIFE_ANIM.Player
    if isStandAttacking then
        local useLeft
        if STAND_KNIFE_MODE == "left" then
            useLeft = true
        elseif STAND_KNIFE_MODE == "right" then
            useLeft = false
        else
            useLeft = standKnifeNextLeft
            standKnifeNextLeft = not standKnifeNextLeft
        end
        cfg = useLeft and KNIFE_ANIM.StandL or KNIFE_ANIM.Stand
    end
    local poseOk = (isStandAttacking and STAND_POSE.anim.play("faca")) or StandPose.start(attackerModel, function(t)
        if isStandAttacking then return STAND_POSE.knifePose(cfg.frames, t, cfg.leftFirst and -1 or 1) end
        return spEvalFrames(cfg.frames, t)
    end, { player = not isStandAttacking })
    local poseStart = os.clock()

    local moveConn
    if isStandAttacking then
        local side = cfg.leftFirst and -1 or 1
        moveConn = RunService.RenderStepped:Connect(function()
            local t = os.clock() - poseStart
            if not attackerRoot.Parent or t > cfg.total then
                if attackerRoot.Parent then attackerRoot.CFrame = knifeGoal() end
                moveConn:Disconnect()
                return
            end
            attackerRoot.CFrame = knifeGoal() * STAND_POSE.knifeMove(t, side)
        end)
    end

    -- facas visíveis na mão durante a preparação (somem na hora da soltura)
    local props = {}
    for i = 1, #cfg.release do
        local hand = getKnifeHand(attackerModel, i, cfg.leftFirst)
        if hand then
            local prop = Instance.new("Part")
            prop.Name = "DioKnifeProp"
            prop.Size = Vector3.new(1, 1, 1)
            prop.CanCollide = false
            prop.CanQuery = false
            prop.CanTouch = false
            prop.Massless = true
            prop.CFrame = hand.CFrame * CFrame.new(0, hand.Size.Y > 1.5 and -1 or -0.45, 0) * knifeAlign(Vector3.new(0, -1, 0))
            prop.Parent = workspace
            applyKnifeMesh(prop)
            local pw = Instance.new("WeldConstraint")
            pw.Part0 = hand
            pw.Part1 = prop
            pw.Parent = prop
            Debris:AddItem(prop, 4)
            props[i] = prop
        end
    end

    local soundPlayed = false
    for i = 1, #cfg.release do
        -- espera o instante exato da soltura de cada faca
        local waitT = cfg.release[i] - (os.clock() - poseStart)
        if waitT > 0 then task.wait(waitT) end
        if not attackerModel.Parent then break end

        if props[i] then props[i]:Destroy() props[i] = nil end
        if i == 1 or isStandAttacking then pcall(cameraShake, 0.18, isStandAttacking and 0.8 or 0.55) end

        if not soundPlayed then
            soundPlayed = true
            local throwSoundId = isStandAttacking and ASSETS.KNIFE_THROW_STAND_SFX or ASSETS.KNIFE_THROW_DIO_SFX
            local throwSound = Instance.new("Sound", workspace)
            throwSound.SoundId = throwSoundId
            throwSound.Volume = isStandAttacking and 1.6 or 1.1
            throwSound:Play()
            Debris:AddItem(throwSound, 3)
        end

        if isStandAttacking and target and target.Parent and attackerRoot then
            shootDir = (target.Position - attackerRoot.Position).Unit
        end

        local knife = Instance.new("Part")
        knife.Name = "DioKnife"
        knife.Size = Vector3.new(1, 1, 1)
        knife.CanCollide = false
        knife.Parent = workspace

        -- a faca nasce na mão que está arremessando
        local hand = getKnifeHand(attackerModel, i, cfg.leftFirst)
        local origin = (hand and hand.Position or (attackerRoot.Position + Vector3.new(0, 0.6, 0))) + shootDir * 1.4
        local baseCFrame = CFrame.lookAt(origin, origin + shootDir)
        knife.CFrame = baseCFrame * knifeAlign(Vector3.new(0, 0, -1))

        applyKnifeMesh(knife)

        knife:SetAttribute("ShootDir", shootDir)

        -- Sistema de velocidade
        local velAttachment = Instance.new("Attachment", knife)
        local linearVel = Instance.new("LinearVelocity", knife)
        linearVel.Attachment0 = velAttachment
        linearVel.MaxForce = math.huge
        linearVel.VectorVelocity = shootDir * 295

        -- Se estiver em Time Stop, congela a faca
        if isTimeStopped then
            linearVel.Enabled = false
            knife.Anchored = true
            frozenKnives[knife] = {
                velocity = linearVel,
                direction = shootDir,
                attachment = velAttachment
            }
        else
            processKnifeMovement(knife, shootDir)
            Debris:AddItem(knife, 4.2)
        end
    end

    for _, pr in pairs(props) do if pr and pr.Parent then pr:Destroy() end end

    -- Finalização: deixa a pose terminar e volta pro estado normal
    local remaining = cfg.total - (os.clock() - poseStart)
    if remaining > 0 then task.wait(remaining) end
    if moveConn then moveConn:Disconnect() end
    STAND_POSE.anim.play(nil)
    if poseOk then StandPose.stop(STAND_POSE.FadeOut) end

    lastUsed["Knife"] = tick()
    showCooldownOnButton(knifeBtn, "Knife")
    isAttacking = false
end

local function freezeCharacterOnSpawn(plr, char)
	if not isTimeStopped or plr == player then return end
	task.delay(0.2, function()
		if not char or not char.Parent or not isTimeStopped then return end
		for _, d in ipairs(char:GetDescendants()) do
			pcall(TimeFreeze.Process, d)
		end
	end)
end

for _, plr in ipairs(Players:GetPlayers()) do
	if plr ~= player then
		if plr.Character then freezeCharacterOnSpawn(plr, plr.Character) end
		plr.CharacterAdded:Connect(function(char) freezeCharacterOnSpawn(plr, char) end)
	end
end
Players.PlayerAdded:Connect(function(plr)
	if plr ~= player then plr.CharacterAdded:Connect(function(char) freezeCharacterOnSpawn(plr, char) end) end
end)

-- ==================== SISTEMA DE ANIMAÇÃO DO STAND (CORRIGIDO E ROBUSTO) ====================

RunService.RenderStepped:Connect((function()
-- ============================================================
-- VOO NATURAL DO STAND (mola amortecida + flutuação + inclinação)
-- Dentro de uma função fábrica: não gasta locals do chunk principal (limite de 200).
-- Unidades: studs, segundos, radianos. Valores não calibrados.
-- ============================================================
local FLOAT = {
    Enabled      = true,
    SpringFreq   = 2.4,    -- rigidez da mola (Hz). Maior = cola mais no player
    SpringDamp   = 0.72,   -- <1 passa um pouco do ponto e volta (flutuante); 1 = sem overshoot
    MaxDt        = 1/20,
    TeleportDist = 60,     -- acima disso (studs) o Stand teleporta para o alvo
    BobAmp       = 0.35,
    BobFreq      = 0.34,
    BobAmp2      = 0.08,
    BobFreq2     = 0.59,
    SwayAmp      = 0.28,
    SwayFreq     = 0.21,
    MovingDamp   = 0.45,   -- fração do balanço mantida em movimento rápido
    YawFollow    = 5.5,
    LeanPitch    = 0.007,  -- rad por stud/s de velocidade frontal
    LeanRoll     = 0.020,  -- rad por stud/s de velocidade lateral
    LeanMax      = 0.22,
    LeanSmooth   = 9,
    IdleTilt     = 0.05,
}

local st = {init = false, pos = Vector3.zero, vel = Vector3.zero, rot = CFrame.identity, pitch = 0, roll = 0, seed = math.random() * 100}

local function finite(v) return v == v and math.abs(v) < 1e8 end

local function floatStep(root, sRoot, dt)
    local targetCF = root.CFrame * CFrame.new(STAND_OFFSET)
    local tPos = targetCF.Position
    if not finite(tPos.X) or not finite(tPos.Y) or not finite(tPos.Z) then return end

    if (not st.init) or (sRoot.Position - tPos).Magnitude > FLOAT.TeleportDist then
        st.init = true
        st.pos = sRoot.Position
        st.vel = Vector3.zero
        st.rot = sRoot.CFrame.Rotation
        st.pitch, st.roll = 0, 0
        if (st.pos - tPos).Magnitude > FLOAT.TeleportDist then st.pos = tPos end
    end

    dt = math.clamp(dt, 0, FLOAT.MaxDt)
    local t = os.clock() + st.seed

    local pv = root.AssemblyLinearVelocity
    local speed = Vector3.new(pv.X, 0, pv.Z).Magnitude
    local calm = 1 - (1 - FLOAT.MovingDamp) * math.clamp(speed / 16, 0, 1)

    local bob = (math.sin(t * math.pi * 2 * FLOAT.BobFreq) * FLOAT.BobAmp
              + math.sin(t * math.pi * 2 * FLOAT.BobFreq2 + 1.3) * FLOAT.BobAmp2) * calm
    local sway = math.sin(t * math.pi * 2 * FLOAT.SwayFreq + 0.7) * FLOAT.SwayAmp * calm
    local goal = tPos + Vector3.yAxis * bob + targetCF.RightVector * sway

    local w = math.pi * 2 * FLOAT.SpringFreq
    local k, c = w * w, 2 * FLOAT.SpringDamp * w
    local steps = math.max(1, math.ceil(dt / (1/120)))
    local h = dt / steps
    for _ = 1, steps do
        local acc = (goal - st.pos) * k - st.vel * c
        st.vel += acc * h
        st.pos += st.vel * h
    end

    local aYaw = 1 - math.exp(-FLOAT.YawFollow * dt)
    st.rot = st.rot:Lerp(targetCF.Rotation, aYaw)

    local lv = st.rot:VectorToObjectSpace(st.vel)
    local pitchT = math.clamp(lv.Z * FLOAT.LeanPitch, -FLOAT.LeanMax, FLOAT.LeanMax)
    local rollT  = math.clamp(-lv.X * FLOAT.LeanRoll, -FLOAT.LeanMax, FLOAT.LeanMax)
    local aLean = 1 - math.exp(-FLOAT.LeanSmooth * dt)
    st.pitch += (pitchT - st.pitch) * aLean
    st.roll  += (rollT  - st.roll)  * aLean

    local idleX = math.sin(t * 1.1) * FLOAT.IdleTilt * calm
    local idleZ = math.sin(t * 0.8 + 2.0) * FLOAT.IdleTilt * calm

    sRoot.CFrame = CFrame.new(st.pos) * st.rot * CFrame.Angles(st.pitch + idleX, 0, st.roll + idleZ)

    -- cabeça: compensa a inclinação do corpo pelo C1 do Neck (as poses escrevem no C0, não briga)
    local neck = FLOAT.neck
    if not neck or not neck:IsDescendantOf(sRoot.Parent) then
        neck = sRoot.Parent:FindFirstChild("Neck", true)
        FLOAT.neck, FLOAT.neckC1 = neck, neck and neck:IsA("Motor6D") and neck.C1 or nil
    end
    FLOAT.up = -(st.pitch + idleX) -- aplicado pela mola de transição (fim do arquivo)
end

return function(dt)
	if not isStandActive or not currentStand or isAttacking then
		st.init = false
		FLOAT.up = 0
		return
	end
	
	local root = character:FindFirstChild("HumanoidRootPart")
	local sRoot = currentStand:FindFirstChild("HumanoidRootPart")
	local sHum = currentStand:FindFirstChildOfClass("Humanoid")
	
	if not root or not sRoot or not sHum then return end
	
	-- Posicionamento do Stand (voo natural; FLOAT.Enabled = false volta ao movimento antigo)
	if FLOAT.Enabled then
		floatStep(root, sRoot, dt)
	else
		sRoot.CFrame = sRoot.CFrame:Lerp(root.CFrame * CFrame.new(STAND_OFFSET), 0.12)
	end
	
	-- sem animação de andar: o Stand fica no idle mesmo se movendo
	STAND_POSE.anim.walking = false
end
end)())

tsBtn.MouseButton1Click:Connect(toggleTime)
activateBtn.MouseButton1Click:Connect(toggleStand)
barragemBtn.MouseButton1Click:Connect(performBarragem)
knifeBtn.MouseButton1Click:Connect(performKnifeThrow)
roadBtn.MouseButton1Click:Connect(performRoadRoller)

task.spawn(function()
	local sequence = {HUD.GOLD, HUD.GREEN, HUD.PURPLE}
	local i = 1
	while tsStroke.Parent do
		TweenService:Create(tsStroke, TweenInfo.new(0.7), {Color = sequence[i]}):Play()
		i = i % #sequence + 1
		task.wait(0.7)
	end
end)

HUD.press(activateBtn)
for abilityName, button in pairs({Barragem = barragemBtn, Knife = knifeBtn, TimeStop = tsBtn, RoadRoller = roadBtn}) do
	HUD.press(button, function() return isAbilityLocked[abilityName] end)
end

player.CharacterAdded:Connect(function(newChar) 
	character = newChar 
	hum = newChar:WaitForChild("Humanoid") 
	if isFinisherActive then
		endFinisher()
	end
end)

-- ═══════════════════════════════════════════
-- 🎒 SISTEMA DE ACESSÓRIOS
--   IDS_CATALOGO                 -> vai no SEU boneco
--   STAND_POSE.PARTS / CLOTHES   -> vai no STAND, via STAND_POSE.buildLook(model)
-- (tudo dentro de STAND_POSE pra não gastar locals do chunk)
-- ═══════════════════════════════════════════
local IDS_CATALOGO = {
    113152323622992, 98776148420540, 14908061685,
}

STAND_POSE.cache = {}

-- Veste `alvo` (personagem ou stand) com os IDs. Espera terminar (ou maxWait) -> chamar dentro de task.spawn/thread.
STAND_POSE.dress = function(alvo, ids, maxWait)
    local pending = #ids
    for _, id in ipairs(ids) do
        task.spawn(function()
            pcall(function()
                local base = STAND_POSE.cache[id]
                if not base then
                    local ok, objects = pcall(function()
                        return game:GetObjects("rbxassetid://" .. id)
                    end)
                    if not (ok and objects and objects[1]) then
                        warn("[TheWorld] falha ao carregar asset " .. tostring(id))
                        return
                    end
                    base = objects[1]
                    for _, v in ipairs(base:GetDescendants()) do
                        if v:IsA("LuaSourceContainer") then v:Destroy() end
                    end
                    STAND_POSE.cache[id] = base
                end

                local asset = base:Clone()
                asset:SetAttribute(ACCESSORY_TAG, true)

                for _, d in ipairs(asset:GetDescendants()) do
                    if d:IsA("BasePart") then d.CanCollide, d.Massless = false, true end
                end
                if asset:IsA("BasePart") then asset.CanCollide, asset.Massless = false, true end

                -- 👕 ROUPA (Shirt, Pants, T-Shirt)
                if asset:IsA("Shirt") or asset:IsA("Pants") or asset:IsA("ShirtGraphic") then
                    for _, oldCloth in ipairs(alvo:GetChildren()) do
                        if oldCloth.ClassName == asset.ClassName then
                            oldCloth:Destroy()
                        end
                    end
                    asset.Parent = alvo
                    return
                end

                -- 🎒 ACESSÓRIO
                local handle = asset:IsA("BasePart") and asset or asset:FindFirstChild("Handle", true)
                if not handle then asset:Destroy() return end

                asset.Parent = alvo

                local attachmentItem = handle:FindFirstChildWhichIsA("Attachment")
                local partAlvo, attachmentCorpo = nil, nil
                if attachmentItem then
                    for _, parte in ipairs(alvo:GetChildren()) do
                        if parte:IsA("BasePart") then
                            local found = parte:FindFirstChild(attachmentItem.Name)
                            if found then
                                partAlvo, attachmentCorpo = parte, found
                                break
                            end
                        end
                    end
                end
                if not partAlvo then
                    partAlvo = alvo:FindFirstChild("UpperTorso") or alvo:FindFirstChild("Torso")
                end

                if partAlvo then
                    local weld = Instance.new("Weld")
                    weld.Name = "AutoWeld_" .. id
                    weld.Part0 = partAlvo
                    weld.Part1 = handle
                    if attachmentItem and attachmentCorpo then
                        weld.C0 = attachmentCorpo.CFrame
                        weld.C1 = attachmentItem.CFrame
                    else
                        weld.C0 = CFrame.new(0, 0, 0.6) * CFrame.Angles(0, math.rad(180), 0)
                    end
                    weld.Parent = handle
                end
            end)
            pending -= 1
        end)
    end
    local t0 = os.clock()
    while pending > 0 and os.clock() - t0 < (maxWait or 6) do task.wait() end
end

-- ================= VISUAL DO STAND (mesmo método do King Crimson) =================
STAND_POSE.CLOTHES = {
    Shirt = 14315350034,
    Pants = 14315360712,
}
STAND_POSE.PARTS = {
    {Id = 112223598269143, Limb = "Head",      Offset = CFrame.new()},
    {Id = 87088095981833,  Limb = "Torso",     Offset = CFrame.new()},
    {Id = 99227827704149,  Limb = "Left Arm",  Offset = CFrame.new()},
    {Id = 127945879344676, Limb = "Right Arm", Offset = CFrame.new()},
}

STAND_POSE.loadAsset = function(id)
    if not STAND_POSE.cache[id] then
        local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. id) end)
        if not ok or not objs or not objs[1] then
            warn("[TheWorld] não carregou o asset " .. id)
            return nil
        end
        for _, d in ipairs(objs[1]:GetDescendants()) do
            if d:IsA("LuaSourceContainer") then d:Destroy() end
        end
        STAND_POSE.cache[id] = objs[1]
    end
    return STAND_POSE.cache[id]:Clone()
end

-- Handle solto dentro do model + Weld próprio no membro certo (sem Accessory, sem AccessoryWeld)
STAND_POSE.attachPart = function(model, spec)
    local asset = STAND_POSE.loadAsset(spec.Id)
    if not asset then return end
    local limb = model:FindFirstChild(spec.Limb)
    local handle = asset:IsA("BasePart") and asset or asset:FindFirstChild("Handle", true)
    if not limb or not handle then
        warn("[TheWorld] asset sem Handle: " .. spec.Id)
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
    handle:SetAttribute("Shown", handle.Transparency)
    handle.Transparency = 1
    handle.Anchored, handle.CanCollide, handle.Massless, handle.CastShadow = false, false, true, false
    handle.Parent = model
    weld.Parent = handle
    if asset ~= handle then asset:Destroy() end
end

STAND_POSE.buildLook = function(model)
    for class, id in pairs(STAND_POSE.CLOTHES) do
        local cloth = STAND_POSE.loadAsset(id)
        if cloth and cloth:IsA(class) then
            for _, old in ipairs(model:GetChildren()) do
                if old:IsA(class) then old:Destroy() end
            end
            cloth.Parent = model
        else
            warn("[TheWorld] roupa não carregou: " .. class)
        end
    end

    local head = model:FindFirstChild("Head")
    local face = head and head:FindFirstChildOfClass("Decal")
    if face then face:Destroy() end

    for _, spec in ipairs(STAND_POSE.PARTS) do
        local ok, err = pcall(STAND_POSE.attachPart, model, spec)
        if not ok then warn(err) end
    end
end

-- Seu boneco (só os 3 IDs originais; o The World vai só no stand)
local function AnexarTudo()
    local character = player.Character or player.CharacterAdded:Wait()
    for _, child in ipairs(character:GetChildren()) do
        if child:GetAttribute(ACCESSORY_TAG) then
            child:Destroy()
        end
    end
    STAND_POSE.dress(character, IDS_CATALOGO)
end

task.spawn(AnexarTudo)

player.CharacterAdded:Connect(function()
    task.wait(2)
    AnexarTudo()
end)

 -- ==================== NOTIFICAÇÃO DE BOAS-VINDAS (SEM OVERLAY) ====================
if not hasShownNotification then
    hasShownNotification = true
    
    -- Container principal da notificação (fixo no centro, sem overlay)
    local notifFrame = Instance.new("Frame")
    notifFrame.Name = "NotifBox"
    notifFrame.Size = UDim2.fromOffset(400, 220)
    notifFrame.Position = UDim2.fromScale(0.5, 0.5)
    notifFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    notifFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
    notifFrame.BorderSizePixel = 0
    notifFrame.ZIndex = 201
    notifFrame.ClipsDescendants = true
    notifFrame.Parent = screenGui  -- ⬅️ Direto no screenGui, sem overlay
    
    -- Gradiente de fundo (efeito de profundidade)
    local gradient = Instance.new("UIGradient")
    gradient.Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 25, 35)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(15, 15, 20)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 10, 15))
    }
    gradient.Rotation = 45
    gradient.Parent = notifFrame
    
    -- Borda dourada com brilho
    local border = Instance.new("UIStroke")
    border.Color = Color3.fromRGB(255, 215, 0)
    border.Thickness = 3
    border.Parent = notifFrame
    
    -- Brilho pulsante na borda
    local glowStroke = Instance.new("UIStroke")
    glowStroke.Color = Color3.fromRGB(255, 240, 150)
    glowStroke.Thickness = 1
    glowStroke.Transparency = 0.5
    glowStroke.Parent = notifFrame
    
    -- Cabeçalho decorativo
    local headerBar = Instance.new("Frame")
    headerBar.Size = UDim2.new(1, 0, 0, 40)
    headerBar.Position = UDim2.new(0, 0, 0, 0)
    headerBar.BackgroundColor3 = Color3.fromRGB(255, 215, 0)
    headerBar.BackgroundTransparency = 0.8
    headerBar.BorderSizePixel = 0
    headerBar.ZIndex = 202
    headerBar.Parent = notifFrame
    
    -- Linha dourada no topo
    local topLine = Instance.new("Frame")
    topLine.Size = UDim2.new(0.8, 0, 0, 2)
    topLine.Position = UDim2.new(0.1, 0, 0, 38)
    topLine.BackgroundColor3 = Color3.fromRGB(255, 215, 0)
    topLine.BorderSizePixel = 0
    topLine.ZIndex = 203
    topLine.Parent = notifFrame
    
    -- Ícone/Imagem com efeito de rotação na entrada
    local imageContainer = Instance.new("Frame")
    imageContainer.Size = UDim2.fromOffset(70, 70)
    imageContainer.Position = UDim2.new(0.5, -35, 0, 55)
    imageContainer.BackgroundTransparency = 1
    imageContainer.ZIndex = 202
    imageContainer.Parent = notifFrame
    
    local imageLabel = Instance.new("ImageLabel")
    imageLabel.Size = UDim2.fromScale(1, 1)
    imageLabel.Position = UDim2.fromScale(0, 0)
    imageLabel.BackgroundTransparency = 1
    imageLabel.Image = "rbxassetid://107647236597557"
    imageLabel.ScaleType = Enum.ScaleType.Fit
    imageLabel.ZIndex = 203
    imageLabel.Parent = imageContainer
    
    -- Título com efeito de brilho
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(0.85, 0, 0, 25)
    titleLabel.Position = UDim2.new(0.075, 0, 0, 120)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = "⭐ SCRIPT DIO BRANDO ⭐"
    titleLabel.TextColor3 = Color3.fromRGB(255, 215, 0)
    titleLabel.Font = Enum.Font.Bangers
    titleLabel.TextSize = 20
    titleLabel.TextStrokeTransparency = 0
    titleLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    titleLabel.ZIndex = 202
    titleLabel.Parent = notifFrame
    
    -- Mensagem
    local messageLabel = Instance.new("TextLabel")
    messageLabel.Size = UDim2.new(0.85, 0, 0, 60)
    messageLabel.Position = UDim2.new(0.075, 0, 0, 155)
    messageLabel.BackgroundTransparency = 1
    messageLabel.Text = "By mynameis909 👑 • Mahoawaga VFX 🌟✨ • eusouoamendobobo ⭐ https://discord.gg/K66SwwY98h • https://discord.gg/tfujC5pTp "
    messageLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    messageLabel.Font = Enum.Font.SourceSans
    messageLabel.TextSize = 16
    messageLabel.TextWrapped = true
    messageLabel.ZIndex = 202
    messageLabel.Parent = notifFrame
    
    -- Partículas decorativas de fundo (efeito premium)
    for i = 1, 8 do
        local particle = Instance.new("Frame")
        particle.Size = UDim2.fromOffset(math.random(4, 8), math.random(4, 8))
        particle.Position = UDim2.fromScale(math.random(), math.random())
        particle.BackgroundColor3 = Color3.fromRGB(255, 215, 0)
        particle.BackgroundTransparency = 0.7
        particle.BorderSizePixel = 0
        particle.ZIndex = 201
        particle.Parent = notifFrame
        
        spawn(function()
            while particle and particle.Parent do
                TweenService:Create(particle, TweenInfo.new(math.random(2, 4)), {
                    Position = UDim2.fromScale(math.random(), math.random()),
                    BackgroundTransparency = 0.9
                }):Play()
                task.wait(math.random(2, 4))
            end
        end)
    end
    
    -- ===== ANIMAÇÃO DE ENTRADA (EXPANSÃO ÉPICA) =====
    
    -- Frame começa esmagado (achatado verticalmente)
    notifFrame.Size = UDim2.fromOffset(450, 0.01)
    notifFrame.BackgroundTransparency = 1
    
    -- Expansão espetacular
    local entrySequence = function()
        -- Fade-in rápido do background
        TweenService:Create(notifFrame, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            BackgroundTransparency = 0
        }):Play()
        
        -- Expansão vertical com overshoot (efeito elástico)
        TweenService:Create(notifFrame, TweenInfo.new(0.6, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), {
            Size = UDim2.fromOffset(400, 220)
        }):Play()
        
        -- Rotação do ícone na entrada
        imageContainer.Rotation = -180
        TweenService:Create(imageContainer, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Rotation = 0
        }):Play()
        
        -- Título aparece com delay (stagger effect)
        titleLabel.TextTransparency = 1
        task.delay(0.15, function()
            TweenService:Create(titleLabel, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                TextTransparency = 0
            }):Play()
        end)
        
        -- Mensagem aparece com mais delay
        messageLabel.TextTransparency = 1
        task.delay(0.3, function()
            TweenService:Create(messageLabel, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                TextTransparency = 0
            }):Play()
        end)
        
        -- Brilho pulsante contínuo
        spawn(function()
            while notifFrame and notifFrame.Parent do
                TweenService:Create(glowStroke, TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                    Transparency = 0.8
                }):Play()
                task.wait(1.5)
                TweenService:Create(glowStroke, TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                    Transparency = 0.2
                }):Play()
                task.wait(1.5)
            end
        end)
    end
    
    entrySequence()
    
    -- ===== ANIMAÇÃO DE SAÍDA (ESMAGAMENTO) =====
    
    task.delay(4, function()
        if not notifFrame or not notifFrame.Parent then return end
        
        -- Efeito de "sugar" tudo antes de esmagar
        local suckEffect = function()
            -- Título e mensagem desaparecem primeiro
            TweenService:Create(titleLabel, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                TextTransparency = 1
            }):Play()
            
            TweenService:Create(messageLabel, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                TextTransparency = 1
            }):Play()
            
            -- Ícone encolhe e gira
            task.delay(0.1, function()
                TweenService:Create(imageContainer, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                    Size = UDim2.fromOffset(0, 0),
                    Rotation = 180
                }):Play()
            end)
            
            -- Header e linha dourada desaparecem
            TweenService:Create(headerBar, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                BackgroundTransparency = 1
            }):Play()
            
            TweenService:Create(topLine, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                Size = UDim2.new(0, 0, 0, 2),
                BackgroundTransparency = 1
            }):Play()
        end
        
        suckEffect()
        
        -- ESMAGAMENTO: frame colapsa verticalmente (efeito de prensa)
        task.delay(0.2, function()
            -- Borda perde a cor
            TweenService:Create(border, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                Color = Color3.fromRGB(100, 50, 0),
                Thickness = 0
            }):Play()
            
            TweenService:Create(glowStroke, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                Transparency = 1,
                Thickness = 0
            }):Play()
            
            -- Esmagamento brutal: altura vai a zero, largura aumenta levemente
            TweenService:Create(notifFrame, TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
                Size = UDim2.fromOffset(600, 0.01),
                BackgroundTransparency = 0.5
            }):Play()
        end)
        
        -- Destruição final após animação completa
        task.delay(0.7, function()
            if notifFrame and notifFrame.Parent then
                notifFrame:Destroy()
            end
        end)
    end)
end

-- ============================================================

-- ================= INVISÍVEL NO STOP TIME =================
-- Os outros recebem você DEPTH studs abaixo do chão; na sua tela você continua no lugar.
;(function()
    local RS = game:GetService("RunService")
    local plr = game:GetService("Players").LocalPlayer
    local DEPTH = 14 -- aumente se aparecer alguma parte no chão fino
    local BIND = "TW_InvisRestore"
    local realCF, fakeCF, hidden

    local function restore()
        -- só desfaz se ninguém teleportou o boneco depois da troca
        if hidden and hidden.Parent and (hidden.CFrame.Position - fakeCF.Position).Magnitude < 4 then
            hidden.CFrame = realCF
        end
        hidden = nil
    end

    pcall(function() RS:UnbindFromRenderStep(BIND) end)
    RS:BindToRenderStep(BIND, Enum.RenderPriority.First.Value, restore)
    pcall(function() RS.Stepped:Connect(restore) end) -- garante a volta antes da física

    RS.Heartbeat:Connect(function()
        if not isTimeStopped or isTimeStopLocked or isFinisherActive then return end
        local char = plr.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not root or not hum or hum.Health <= 0 or root.Anchored then return end

        restore()
        local y = math.max(root.Position.Y - DEPTH, workspace.FallenPartsDestroyHeight + 10)
        realCF = root.CFrame
        fakeCF = realCF + Vector3.new(0, y - root.Position.Y, 0)
        hidden = root
        root.CFrame = fakeCF
    end)
end)()

-- ================= TRANSIÇÃO FLUIDA DO THE WORLD =================
-- Mola em cima de qualquer pose/animação: nada corta, tudo tem arrasto e rebote.
;(function()
    local RS = game:GetService("RunService")
    local BIND = "TW_Spring"
    local kicked = false
    local stand, joints, last, off, wasAttack, offT = nil, {}, nil, CFrame.new(), false, 0

    local function axisAngle(cf)
        local axis, ang = cf:ToAxisAngle()
        if ang > math.pi then ang -= 2 * math.pi end
        return axis * ang
    end
    local function fromVec(v)
        local m = v.Magnitude
        return m > 1e-5 and CFrame.fromAxisAngle(v / m, m) or CFrame.new()
    end

    local function scan(model)
        for m, j in pairs(joints) do if m.Parent then m.C1 = j.c1 end end
        joints, stand, last, off = {}, model, nil, CFrame.new()
        if not model then return end
        for _, m in ipairs(model:GetDescendants()) do
            if m:IsA("Motor6D") then
                joints[m] = { c1 = m.C1, vel = Vector3.zero,
                    root = m.Name == "RootJoint" or m.Name == "Root", neck = m.Name == "Neck" }
            end
        end
    end

    pcall(function() RS:UnbindFromRenderStep(BIND) end)
    RS:BindToRenderStep(BIND, Enum.RenderPriority.Last.Value + 10, function(dt)
        if stand ~= currentStand then scan(currentStand) end
        local sRoot = stand and stand:FindFirstChild("HumanoidRootPart")
        if not sRoot then return end
        dt = math.min(dt, 1 / 30)
        local attack = isAttacking and true or false

        -- troca de estado: guarda onde o corpo estava e desliza até o novo lugar
        if attack ~= wasAttack and last then
            off, offT = sRoot.CFrame:ToObjectSpace(last), os.clock()
            if off.Position.Magnitude > 25 then off = CFrame.new() end
        end
        wasAttack = attack
        if isFinisherActive and not kicked then -- tranco no tronco e cabeça no socão
            for _, j in pairs(joints) do
                if j.root or j.neck then j.vel += Vector3.new(0, 0, 14) end
            end
        end
        kicked = isFinisherActive
        local k = math.clamp((os.clock() - offT) / 0.28, 0, 1)
        local carry = off:Lerp(CFrame.new(), 1 - (1 - k) ^ 3)
        last = sRoot.CFrame * carry

        local freq = attack and 13 or 5.5   -- Hz: ataque seco, idle pesado
        local damp = attack and 0.62 or 0.5 -- menor que 1 = passa do ponto e volta
        local w = 2 * math.pi * freq
        for m, j in pairs(joints) do
            if m.Parent then
                local target = m.C0 * m.Transform
                if j.neck then
                    local p = j.c1.Position
                    local turn = CFrame.new(p) * CFrame.Angles(FLOAT.up or 0, 0, 0) * CFrame.new(-p)
                    target = target * j.c1:Inverse() * turn * j.c1
                end
                local cur = j.cur or target
                local n = math.ceil(dt * 240)
                for _ = 1, n do
                    local h = dt / n
                    local err = axisAngle(cur.Rotation:Inverse() * target.Rotation)
                    j.vel += (err * (w * w) - j.vel * (2 * damp * w)) * h
                    cur = CFrame.new(cur.Position:Lerp(target.Position, 1 - math.exp(-w * h))) * cur.Rotation * fromVec(j.vel * h)
                end
                j.cur = cur
                local shown = j.root and (carry * cur) or cur
                -- C0*T*C1'^-1 = shown*C1^-1
                m.C1 = j.c1 * shown:Inverse() * (m.C0 * m.Transform)
            end
        end
    end)
end)()
