local __ok, __err = xpcall(function()
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
do
	local okR, isClient = pcall(function() return RunService:IsClient() end)
	if okR and not isClient then
		return
	end
end
if not game:IsLoaded() then game.Loaded:Wait() end
local player = Players.LocalPlayer
while not player do task.wait(); player = Players.LocalPlayer end
local camera = workspace.CurrentCamera or workspace:WaitForChild("Camera", 10)
local Config = {
	ShellStyle = 1,
	HeadlightsOnStart = false,
	WedgeFlip = "auto",
	BodyColor = Color3.fromRGB(17, 17, 21),
	Scale = 1.25,
	TopSpeed = 230,
	Thrust = 28,
	GearTop = { 0.2, 0.4, 0.6, 0.8, 1.0 },
	GearAccel = { 2.2, 1.7, 1.35, 1.12, 1.0 },
	RunPitchBase = { 0.62, 0.68, 0.74, 0.78, 0.8 },
	RunPitchSpan = { 0.28, 0.4, 0.55, 0.68, 0.8 },
	RunFadeIn = 0.7,
	RunFadeOut = 1.1,
	StartGear = 5,
	CamKey = Enum.KeyCode.V,
	CamMaxZoom = 60,
	CamShowBody = false,
	ShiftHoldTime = 0.45,
	RestHandOnShifter = false,
	ReverseTop = 45,
	EngineBrake = 18,
	BrakePedal = 65,
	BrakeNotch = { 40, 75, 110 },
	DriftGrip = { 2.4, 1.1, 0.45 },
	DriftTurn = { 1.15, 1.4, 1.8 },
	Grip = 9,
	MaxLatAccel = 100,
	RampJump = { Enabled = true, Tol = 0.8, MinVy = 10, GravMul = 1.15, MaxVy = 300, Gain = 1.0, LandLoss = 0.15, LandSus = 40, NoseBias = 0.08, AirK = 6, AirDamp = 0.85, AlignDist = 14 },
	HeadlightRange = 60,
	HeadlightBrightness = 3,
	RollK = 0.6,
	StepUp = 2.2,
	SeatHeight = 1.35,
	SpawnDistance = 22,
	SpawnFx = {
		Enabled = true,
		InTime = 2.4,
		InDist = 120,
		InSlip0 = 60,
		InSlipPeak = 76,
		InSlipEnd = 50,
		InArc = 100,
		InWag = 6,
		InSide = 0,
		OutEnabled = true,
		OutRevTime = 1.0,
		OutRunTime = 2.4,
		OutSpeed = 235,
		OutDist = 420,
		SoundFlash = "rbxasset://sounds/impact_explosion_03.mp3",
		SoundFlashVol = 1.3,
	},
	BoardRadius = 16,
	BoardAnim = true,
	Board = {
		OpenAngle = 64,
		OpenTime = 1.0,
		InTime = 2.1,
		SettleTime = 0.15,
		CloseTime = 0.9,
		StandX = -4.6,
		StandZ = 1.6,
	},
	SoundDoorOpen = "rbxassetid://139882610901041",
	SoundDoorClose = "rbxassetid://121381393291287",
	LimbAnim = true,
	DriveAnim = {
		Enabled = true,
		RevLook = true,
		RevLookYaw = 75,
		LampTime = 1.2,
		LampSwitch = Vector3.new(-2.9, 3.3, -0.95),
	},
	ExitAnim = true,
	Exit = {
		OpenTime = 0.9,
		OutTime = 2.0,
		CloseDelay = 0.25,
		CloseTime = 0.8,
		MaxSpeed = 3,
	},
	UseHiddenGui = true,
	SoundDial = "rbxassetid://6042053626",
	SoundInvalid = "rbxassetid://132281440773764",
	SoundLand = "rbxassetid://7340406550",
	SoundStart = "rbxassetid://118763914673708",
	SoundStartFail = "rbxassetid://111925060225158",
	SoundIdle = "rbxassetid://6399923126",
	SoundDrive = "rbxassetid://81909109039491",
	SoundRun = "rbxassetid://82036216654849",
	SoundSkid = "rbxassetid://8763693960",
	SoundEquip = "rbxassetid://129589685201945",
	KeyToolName = "Chave do Charger",
	KeyAccessoryId = 71337506344769,
	KeyLength = 1.6,
	KeyGrip = Vector3.new(0, 0, 0),
	KeyRotation = Vector3.new(0, 0, 0),
	KeyCooldown = 0.9,
	KeyIcon = "\u{1F511}",
	SoundKeyEquip = "rbxassetid://9113849492",
	EnginePerf = { Enabled = true, Hz = 20, LodDist = 120, Shake = true, Spin = false, Chain = false },
	Ignition = {
		Pos = Vector3.new(-1.33, 2.88, -0.85),
		ReachTime = 0.45,
		TurnTime = 0.3,
		CrankTime = 1.2,
		FailChance = 0.3,
		OffAngle = 0,
		OnAngle = 22,
		StartAngle = 58,
		KickRpm = 3400,
		KickShake = 2.2,
		SmokeMul = 1,
		Exhaust = { Vector3.new(-1.7, 1.12, 10.5), Vector3.new(1.7, 1.12, 10.5) },
	},
	EngineSoundId = nil,
	VolIdle = 0.22,
	VolRun = 0.15,
	Cabin = { Enabled = true, Vol = 0.55, HighGain = -26, MidGain = -7, LowGain = 3, Window = 0.8, Door = 1.0, CamNear = 6, CamFar = 18 },
	CacheDisk = false,
	Fuse = {
		Enabled = true,
		Bases = true,
		Names = {
		APillar = true, AltBracket = true, AltTerm = true, AltWire = true, ArchIn = true, ArchInWedge = true,
		BatBody = true, BatCableN = true, BatCableP = true, BatGround = true, BatLabel = true, BatLip = true,
		BatStripe = true, BatTop = true, BatTray = true, BayFloor = true, BayRear = true, BayWall = true,
		BrakeBlock = true, BrakeFit = true, BumperSlot = true, CoilBracket = true, CowlEnd = true,
		CowlPlenum = true, CowlSeal = true, FirePad = true, FuseBase = true, FuseBox = true, FuseLabel = true,
		FuseLatch = true, FuseLid = true, GlassPost = true, Header = true, HeaderEdge = true, Headliner = true,
		HornRelay = true, LoomDrop = true, MasterBase = true, MasterDivider = true, MasterFlange = true,
		MasterFluid = true, MasterRes = true, MasterStrap = true, Overflow = true, OverflowFluid = true,
		OverflowShoulder = true, OverflowStrap = true, OverflowTray = true, PSBracket = true, RValance = true,
		RadBand = true, RadBracket = true, RadChannel = true, RadCore = true, RadSupport = true,
		RearFrameTop = true, RearPanel = true, RearPanelFill = true, RelayBracket = true, RelayFeed = true,
		Roof = true, RoofEdge = true, Sail = true, SailEdge = true, ShroudArm = true, ShroudFlange = true,
		ShroudMouth = true, Sill = true, SlotRimBot = true, SlotRimEnd = true, SlotRimTop = true,
		StarterRelay = true, ThermoPad = true, Tunnel = true, WellWall = true, WireLoom = true,
		},
		SkipBody = true,
		ChunkParts = 200,
		KeepEditable = true,
		Log = true,
	},
	Perf = {
		AsyncBuild = true,
		AutoShadow = true,
		LowFps = 35,
		MobileShadowCut = true,
		KeepShadowSize = 4,
		Log = true,
		GateWrites = true,
		ParkEps = true,
		WheelNoRefl = false,
		TireNoRefl = true,
		NoShadows = true,
		WheelEvery = 2,
		WheelSkipSpeed = 20,
		Debug = true,
	},
	CrankDir = -1,
	CheapGlass = true,
	Lite = nil,
	LiteMode = "off",
}
Config.Damage = {
	Enabled = true,
	MinSpeed = 70,     -- batida abaixo disso (stud/s contra a parede) NÃO dá dano
	FatalSpeed = 240,  -- batida nessa velocidade destrói o carro de uma vez
	Curve = 1.3,       -- >1 = batidas médias machucam pouco, só as muito fortes pesam
	Cooldown = 0.4,    -- segundos entre danos (evita contar a mesma batida 2x)
	SmokeAt = 30,      -- % de dano em que começa a sair fumaça do capô
	DeadAt = 100,      -- % de dano em que o motor morre e não liga mais
	TopLoss = 0.5,     -- perda máxima de velocidade final antes de morrer (50%)
	Dents = true,      -- batida forte amassa a lataria perto do impacto
	Vital = true,      -- dano nos pontos vitais (motor, radiador, bateria, direcao, tanque, pneus)
	VitalMul = 1.3,    -- multiplicador do dano nos pontos vitais
	Break = true,      -- batida forte entorta, quebra e derruba farois, lanternas, retrovisores, placa etc
}
Config.ToolFx = {
	Reach = 9,          -- distância máxima (studs * escala) do jogador até a lataria pra usar a ferramenta
	Cooldown = 0.7,     -- tempo entre usos
	HammerRadius = 5,   -- área desamassada por golpe
	HammerFix = 0.4,    -- quanto do amassado some por golpe (0 a 1)
	WrenchRepair = 25,  -- % de dano do motor que a chave inglesa tira por uso
	HotwireLeft = 15,   -- a chave de fenda deixa o motor morto com (100 - isso)% de dano
}
Config.Call = {
	Enabled = true,
	MinDist = 90,       -- (studs * escala) acima disso a chave CHAMA o carro em vez de guarda-lo
	StopDist = 20,      -- o carro para a essa distancia de voce
	Cruise = 150,       -- velocidade de cruzeiro quando o chao esta livre
	AccelMul = 1.8,     -- multiplicador de aceleracao do piloto automatico
	Look = 80,          -- ate onde o carro "enxerga" pra calcular a rota limpa
	DetourMax = 160,    -- desvio maximo (graus) aceito pra contornar obstaculos
	GiveUp = 60,        -- segundos ate desistir
}
Config.UserTweaks = {
	SeatHeight = 1.35,
	TopSpeed = 230,
	BodyColor = Color3.fromRGB(17, 17, 21),
}
local S = Config.Scale
Config.DefaultColors = {
	Estofado = Color3.fromRGB(17, 17, 20),
	Aros = Color3.fromRGB(34, 35, 40),
	Pinca = Color3.fromRGB(208, 22, 26),
	Costura = Color3.fromRGB(176, 178, 186),
}
Config.Tweaks = {
	DashTop = 3.08, ClusterY = 3.0, ClusterZ = -0.5,
	WheelY = 3.06, WheelZ = -0.03, WheelScale = 0.82, WheelTilt = 18,
	FuelY = 2.76, FuelZ = 7.02, FuelDia = 0.6, FuelSide = 1,
	Sunroof = "fechado", SunWidth = 3.3,
	SeatHeight = Config.SeatHeight, TopSpeed = Config.TopSpeed, BodyColor = Config.BodyColor,
}
Config.DefaultOff = {
	Painel = { px = 0, py = 0.16, pz = 0, rx = 0, ry = 0, rz = 0 },
	Velocimetro = { px = 0, py = 0, pz = -0.06, rx = 0, ry = 0, rz = 0 },
	Volante = { px = 0, py = -0.18, pz = 0.12, rx = -1, ry = 0, rz = 0 },
	Coluna = { px = 0, py = -0.16, pz = -0.06, rx = -22, ry = 0, rz = 0 },
	Teto = { px = 0, py = 0.02, pz = 0, rx = 0, ry = 0, rz = 0 },
	ForroTeto = { px = 0, py = 0.02, pz = 0, rx = 0, ry = 0, rz = 0 },
	ParaBrisa = { px = 0, py = -0.08, pz = 0.06, rx = 0, ry = 0, rz = 0 },
	Pedais = { px = 0.28, py = 0, pz = 0, rx = 0, ry = 0, rz = 0 },
	TelaCentral = { px = 0, py = -0.1, pz = -0.08, rx = 0, ry = 0, rz = 0 },
	RetroInt = { px = 0, py = -0.26, pz = 0, rx = 0, ry = 0, rz = 0 },
}
local function newOff(d)
	d = d or {}
	return { px = d.px or 0, py = d.py or 0, pz = d.pz or 0, rx = d.rx or 0, ry = d.ry or 0, rz = d.rz or 0,
		sx = d.sx or 1, sy = d.sy or 1, sz = d.sz or 1, sc = d.sc or 1 }
end
Config.Tweaks.Off = {}
for n, o in pairs(Config.DefaultOff) do
	Config.Tweaks.Off[n] = newOff(o)
end
Config.Tweaks.Colors = {}
for n, c in pairs(Config.DefaultColors) do Config.Tweaks.Colors[n] = c end
do
	local U = Config.UserTweaks
	if type(U) == "table" then
		for k, v in pairs(U) do
			if k == "Off" and type(v) == "table" then
				for n, o in pairs(v) do
					local t = newOff(Config.Tweaks.Off[n])
					for f, val in pairs(o) do t[f] = val end
					Config.Tweaks.Off[n] = t
				end
			elseif k == "Colors" and type(v) == "table" then
				for n, c in pairs(v) do Config.Tweaks.Colors[n] = c end
			elseif k ~= "Scale" and k ~= "WedgeFlip" then
				Config.Tweaks[k] = v
			end
		end
		Config.BodyColor = Config.Tweaks.BodyColor
		Config.SeatHeight = Config.Tweaks.SeatHeight
		Config.TopSpeed = Config.Tweaks.TopSpeed
	end
end
if Config.WedgeFlip == "auto" then
	local flipped = false
	pcall(function()
		local w = Instance.new("WedgePart")
		w.Anchored = true
		w.CanCollide = true
		w.CanQuery = true
		w.Transparency = 1
		w.Size = Vector3.new(4, 4, 4)
		w.CFrame = CFrame.new(0, 9000, 0)
		w.Parent = workspace
		RunService.Heartbeat:Wait()
		RunService.Heartbeat:Wait()
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Include
		rp.FilterDescendantsInstances = { w }
		local front = workspace:Raycast(Vector3.new(0, 9010, -1.5), Vector3.new(0, -20, 0), rp)
		local back = workspace:Raycast(Vector3.new(0, 9010, 1.5), Vector3.new(0, -20, 0), rp)
		w:Destroy()
		if front and back then flipped = front.Position.Y > back.Position.Y + 0.5 end
	end)
	Config.WedgeFlip = flipped
end
local WR = 1.35 * S
local WHEELBASE = 11.2 * S
local R = math.rad
local CLEANUP_KEY = "__ChargerCleanup"
local genv = _G
do
	local okG, e = pcall(function() return getgenv() end)
	if okG and type(e) == "table" then genv = e end
end
if type(genv[CLEANUP_KEY]) == "function" then pcall(genv[CLEANUP_KEY]) end
local conns = {}
local function track(c) conns[#conns + 1] = c return c end
local function getGuiParent()
	if Config.UseHiddenGui then
		local okH, hui = pcall(function() return gethui and gethui() end)
		if okH and typeof(hui) == "Instance" then return hui end
		local okC, core = pcall(function() return game:GetService("CoreGui") end)
		if okC and core then
			local probe = Instance.new("Folder")
			local okP = pcall(function() probe.Parent = core end)
			pcall(function() probe:Destroy() end)
			if okP then return core end
		end
	end
	return player:FindFirstChildOfClass("PlayerGui") or player:WaitForChild("PlayerGui", 15)
end
local function parentGui(g)
	pcall(function()
		if syn and syn.protect_gui then syn.protect_gui(g)
		elseif protect_gui then protect_gui(g) end
	end)
	local p = getGuiParent()
	if p then pcall(function() g.Parent = p end) end
	if not g.Parent then
		local pg = player:FindFirstChildOfClass("PlayerGui") or player:WaitForChild("PlayerGui", 15)
		if pg then pcall(function() g.Parent = pg end) end
	end
end
local function playSound(id, vol, pitch)
	if not id then return end
	local snd
	pcall(function()
		local s = Instance.new("Sound")
		s.SoundId = id
		s.Volume = vol or 0.6
		s.PlaybackSpeed = pitch or 1
		s.Parent = SoundService
		s:Play()
		Debris:AddItem(s, 8)
		snd = s
	end)
	return snd
end
function Config.Damage.speedMul(c)
	local D = Config.Damage
	if not D.Enabled then return 1 end
	local k = math.clamp(((c.dmg or 0) - D.SmokeAt) / math.max(D.DeadAt - D.SmokeAt, 1), 0, 1)
	return 1 - D.TopLoss * k
end
function Config.Damage.smoke(c)
	local D = Config.Damage
	local d = c.dmg or 0
	if not (c.root and c.root.Parent) then return end
	if d < D.SmokeAt then
		if c.dmgSmoke and c.dmgSmoke.Parent then c.dmgSmoke.Rate = 0 end
		return
	end
	local pe = c.dmgSmoke
	if not (pe and pe.Parent) then
		local at = Instance.new("Attachment")
		at.Name = "DamageSmoke"
		at.Position = Vector3.new(0, 3.7 * S, -5.2 * S)
		at.Parent = c.root
		pe = Instance.new("ParticleEmitter")
		pe.Texture = "rbxasset://textures/particles/smoke_main.dds"
		pe.Lifetime = NumberRange.new(1.2, 2.2)
		pe.Speed = NumberRange.new(5, 9)
		pe.SpreadAngle = Vector2.new(12, 12)
		pe.Acceleration = Vector3.new(0, 5, 0)
		pe.Rotation = NumberRange.new(0, 360)
		pe.RotSpeed = NumberRange.new(-30, 30)
		pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.2 * S), NumberSequenceKeypoint.new(1, 4.5 * S) })
		pe.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(0.7, 0.7), NumberSequenceKeypoint.new(1, 1) })
		pe.Parent = at
		c.dmgSmoke = pe
	end
	local k = math.clamp((d - D.SmokeAt) / math.max(D.DeadAt - D.SmokeAt, 1), 0, 1)
	pe.Rate = 5 + 30 * k
	local g = math.floor(190 - 150 * k)
	pe.Color = ColorSequence.new(Color3.fromRGB(g, g, g))
end
-- retorna true se a batida foi forte o bastante pra causar dano
function Config.Damage.hit(c, imp, point, nrm)
	local D = Config.Damage
	if not D.Enabled or c.cine or imp < D.MinSpeed then return false end
	local now = os.clock()
	if now - (c.dmgT or 0) < D.Cooldown then return false end
	c.dmgT = now
	local sev = math.clamp((imp - D.MinSpeed) / math.max(D.FatalSpeed - D.MinSpeed, 1), 0, 1)
	local base = 100 * sev ^ D.Curve
	if D.Vital and point and c.root and c.root.Parent then
		pcall(D.vitalHit, c, c.root.CFrame:PointToObjectSpace(point), base, sev)
		c.dmg = math.min(100, c.dmg or 0)
	else
		c.dmg = math.min(100, (c.dmg or 0) + base)
	end
	c.shakeA = math.max(c.shakeA or 0, 0.4 + 1.6 * sev)
	playSound(Config.SoundLand, 0.7 + 0.5 * sev, 0.75 - 0.25 * sev)
	playSound("rbxasset://sounds/impact_explosion_03.mp3", 0.15 + 0.5 * sev, 1.5 - 0.5 * sev)
	pcall(function()
		local at = Instance.new("Attachment")
		at.Parent = workspace.Terrain
		if nrm and nrm.Magnitude > 0.01 then
			at.WorldCFrame = CFrame.lookAt(point, point + nrm) * CFrame.Angles(-math.pi / 2, 0, 0)
		else
			at.WorldPosition = point
		end
		local pe = Instance.new("ParticleEmitter")
		pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		pe.Color = ColorSequence.new(Color3.fromRGB(255, 190, 80))
		pe.LightEmission = 1
		pe.Lifetime = NumberRange.new(0.25, 0.6)
		pe.Speed = NumberRange.new(15, 45)
		pe.SpreadAngle = Vector2.new(60, 60)
		pe.Acceleration = Vector3.new(0, -70, 0)
		pe.Size = NumberSequence.new(0.35 * S, 0)
		pe.Rate = 0
		pe.Parent = at
		pe:Emit(math.floor(10 + 30 * sev))
		Debris:AddItem(at, 1.5)
	end)
	if D.Dents then pcall(D.dent, c, point, nrm, sev) end
	if D.Break then task.delay(0.05, function() pcall(D.loose, c, point, nrm, sev) end) end
	if c.dmg >= D.DeadAt then
		c.engineOn = false
		c.throttle = 0
	end
	Config.Damage.smoke(c)
	return true
end
Config.Damage.Panels = {
	Body = true, Side = true, Door = true, ArchUp = true, ArchSkin = true, ArchSkinWedge = true, SideEndWedge = true,
	BackDeckWedge = true, DoorArchWedge = true, FlareSkin = true, DoorSkin = true, ShoulderRidge = true, LowerBead = true,
	Cowl = true, TrunkDeck = true, FrontLip = true, FrontLipFill = true, Bumper = true, BumperTopRoll = true,
	BumperLowRoll = true, TailPanel = true, ExhLip = true,
}
function Config.Damage.isPanel(nm)
	if Config.Damage.Panels[nm] then return true end
	return (nm:find("^SideCap") or nm:find("^BodyCap") or nm:find("^ArchUpCap") or nm:find("^ArchSkinCap")
		or nm:find("^RBumper") or nm:find("^BumperEnd") or nm:find("^Grille") or nm:find("^Hood") or nm:find("^Valance")) ~= nil
end
-- lista as chapas que podem amassar (só as presas direto no carro ou no capô)
function Config.Damage.collect(c)
	if c.dents then return c.dents end
	local list = {}
	c.dents = list
	pcall(function()
		for _, p in ipairs(c.model:GetDescendants()) do
			if p:IsA("BasePart") and p ~= c.root and p.Name ~= "HoodRoot" and Config.Damage.isPanel(p.Name) then
				local w = p:FindFirstChildOfClass("Weld")
				local base = w and w.Part0
				if w and w.Part1 == p and base and (base == c.root or base.Name == "HoodRoot") then
					local zp = c.root.CFrame:PointToObjectSpace((base.CFrame * w.C0).Position)
					local zx, zz = zp.X / S, zp.Z / S
					local row = (zz < -7.6 and 1) or (zz < -3.3 and 2) or (zz < 4.2 and 3) or (zz < 8.0 and 4) or 5
					local col = (zx < -1.9 and 1) or (zx > 1.9 and 3) or 2
					list[#list + 1] = { p = p, w = w, base = base, c0 = w.C0, col0 = p.Color, off = Vector3.zero, rot = Vector3.zero, zone = (row - 1) * 3 + col }
				end
			end
		end
	end)
	return list
end
function Config.Damage.setDent(d, off, rot)
	d.off, d.rot = off, rot
	local pos = d.c0.Position
	d.w.C0 = CFrame.new(pos + off) * CFrame.Angles(rot.X, rot.Y, rot.Z) * (d.c0 - pos)
end
-- empurra as chapas perto do impacto pra dentro do carro (n = normal da parede apontando pro carro)
function Config.Damage.dent(c, point, nrm, sev)
	local D = Config.Damage
	if not (D.Dents and nrm and c.root and c.root.Parent) then return end
	local list = D.collect(c)
	local rc = c.root.CFrame
	local lp = rc:PointToObjectSpace(point)
	local nL = rc:VectorToObjectSpace(nrm)
	nL = Vector3.new(nL.X, 0, nL.Z)
	if nL.Magnitude < 0.01 then return end
	nL = nL.Unit
	local depth = (0.3 + 2.2 * sev) * S
	local radius = (2.6 + 4.2 * sev) * S
	local maxOff = 3.4 * S
	local rng = Random.new()
	for _, d in ipairs(list) do
		if d.p.Parent and d.base.Parent then
			local ctr = rc:PointToObjectSpace((d.base.CFrame * d.c0).Position)
			local dist = (ctr - lp).Magnitude
			if dist < radius then
				local f = 1 - (dist / radius) ^ 2
				local vBase = d.base.CFrame:VectorToObjectSpace(rc:VectorToWorldSpace(nL * depth * f))
				local off = d.off + vBase
				if off.Magnitude > maxOff then off = off.Unit * maxOff end
				local k = 0.16 * sev * f
				local rot = d.rot + Vector3.new(rng:NextNumber(-k, k), rng:NextNumber(-k, k), rng:NextNumber(-k, k))
				D.setDent(d, off, rot)
				d.p.Color = d.p.Color:Lerp(Color3.fromRGB(58, 58, 64), 0.25 * f * (0.4 + sev))
			end
		end
	end
end
function Config.Damage.dentCount(c)
	local n = 0
	for _, d in ipairs(c.dents or {}) do
		if d.off.Magnitude > 0.001 or d.rot.Magnitude > 0.001 then n = n + 1 end
	end
	for _, e in ipairs(c.loose or {}) do
		if e.gone or e.hp < e.hp0 then n = n + 1 end
	end
	return n
end
-- desamassa chapas perto do ponto lp (espaço local do carro); devolve quantas foram mexidas
function Config.Damage.fix(c, lp, radius, amt)
	local D = Config.Damage
	if not ((c.dents or c.loose) and c.root and c.root.Parent) then return 0 end
	local rc = c.root.CFrame
	local n = pcall(D.restore, c, lp, radius * 1.4, amt) and (c.restoredN or 0) or 0
	for _, d in ipairs(c.dents or {}) do
		if d.p.Parent and d.base.Parent and (d.off.Magnitude > 0.001 or d.rot.Magnitude > 0.001) then
			local dist = (rc:PointToObjectSpace((d.base.CFrame * d.c0).Position) - lp).Magnitude
			if dist < radius then
				local f = 1 - dist / radius
				local k = 1 - math.clamp(amt * (0.5 + f), 0, 1)
				local off, rot = d.off * k, d.rot * k
				if off.Magnitude < 0.02 * S and rot.Magnitude < 0.01 then
					off, rot = Vector3.zero, Vector3.zero
					d.p.Color = d.col0
				else
					d.p.Color = d.p.Color:Lerp(d.col0, 0.5)
				end
				D.setDent(d, off, rot)
				n = n + 1
			end
		end
	end
	return n
end
Config.Damage.Loose = {
	HeadLens = { hp = 0.6, glass = true }, HeadBezel = { hp = 1.2 }, HeadCup = { hp = 2.0 },
	HeadReflector = { hp = 2.0 }, HeadReflectorStep = { hp = 2.0 }, HeadBulb = { hp = 1.6 },
	AmberLamp = { hp = 0.6, glass = true }, AmberRing = { hp = 1.2 },
	MarkF = { hp = 0.7, glass = true }, MarkR = { hp = 0.7, glass = true },
	FenderBadge = { hp = 0.8 }, GrilleBadge = { hp = 0.8 },
	MirrorGlass = { hp = 0.6, glass = true }, MirrorHead = { hp = 1.2 }, MirrorArm = { hp = 1.8 },
	TailLens = { hp = 0.7, glass = true }, TailLensLow = { hp = 0.7, glass = true },
	TailLensEdge = { hp = 0.5 }, TailRib = { hp = 0.5 }, TailLowTrim = { hp = 0.9 },
	TailFrameTop = { hp = 1.4 }, TailFrameBot = { hp = 1.4 }, TailFrameEnd = { hp = 1.4 },
	RevLamp = { hp = 0.7, glass = true },
	Plate = { hp = 1.0 }, PlateBack = { hp = 1.0 }, PlatePanel = { hp = 1.4 }, ExhTip = { hp = 2.6 },
	Windshield = { hp = 3.4, glass = true }, RearGlass = { hp = 3.4, glass = true }, QuarterGlass = { hp = 3.0, glass = true },
}
function Config.Damage.collectLoose(c)
	if c.loose then return c.loose end
	local D = Config.Damage
	local list = {}
	c.loose = list
	pcall(function()
		for _, p in ipairs(c.model:GetDescendants()) do
			if p:IsA("BasePart") and p ~= c.root then
				local spec = D.Loose[(p.Name:gsub("%d+$", ""))]
				local w = spec and p:FindFirstChildOfClass("Weld")
				if w and w.Part1 == p and w.Part0 == c.root then
					local e = {
						p = p, w = w, c0 = w.C0, hp = spec.hp, hp0 = spec.hp, glass = spec.glass == true,
						off = Vector3.zero, rot = Vector3.zero, col0 = p.Color, mat0 = p.Material, tr0 = p.Transparency,
					}
					for _, L in ipairs({ c.lens, c.tails, c.revs, c.glow }) do
						if table.find(L, p) then e.list = L end
					end
					if p.Name == "HeadLens" and math.abs(math.abs(w.C0.X) / S - 2.34) < 0.1 then
						for _, l in ipairs(c.lampList or {}) do
							local em = l.light and l.light.Parent
							if em and em:IsA("BasePart") and c.root.CFrame:PointToObjectSpace(em.Position).X * w.C0.X > 0 then
								e.lamp = l
							end
						end
					end
					list[#list + 1] = e
				end
			end
		end
	end)
	return list
end
function Config.Damage.shards(wp, col, size, vel)
	local rng = Random.new()
	local n = math.clamp(math.floor(size.Magnitude / S * 2) + 3, 3, 8)
	for _ = 1, n do
		local s = Instance.new("Part")
		local k = rng:NextNumber(0.5, 1.4)
		s.Size = Vector3.new(0.24 * k, 0.03, 0.18 * k) * S
		s.Color = col
		s.Material = Enum.Material.Glass
		s.Transparency = 0.25
		s.CanTouch = false
		s.CanQuery = false
		s.CastShadow = false
		local sp = size * 0.35
		s.CFrame = CFrame.new(wp + Vector3.new(rng:NextNumber(-1, 1) * sp.X, rng:NextNumber(-1, 1) * sp.Y, rng:NextNumber(-1, 1) * sp.Z))
			* CFrame.Angles(rng:NextNumber(0, 6.28), rng:NextNumber(0, 6.28), rng:NextNumber(0, 6.28))
		s.Parent = workspace
		s.AssemblyLinearVelocity = (vel or Vector3.zero) * 0.25 + Vector3.new(rng:NextNumber(-12, 12), rng:NextNumber(6, 18), rng:NextNumber(-12, 12))
		s.AssemblyAngularVelocity = Vector3.new(rng:NextNumber(-12, 12), rng:NextNumber(-12, 12), rng:NextNumber(-12, 12))
		Debris:AddItem(s, 5)
	end
end
function Config.Damage.breakOff(c, e, nrm, sev)
	local D = Config.Damage
	local p = e.p
	if e.gone or not p.Parent then return end
	e.gone = true
	if e.list then
		local i = table.find(e.list, p)
		if i then table.remove(e.list, i) end
	end
	if e.lamp then
		e.lamp.broken = true
		pcall(function()
			e.lamp.light.Enabled = false
			e.lamp.light.Parent:SetAttribute("Broken", true)
		end)
	end
	local rc = c.root.CFrame
	if e.glass then
		D.shards(p.Position, e.col0, p.Size, c.vel)
		p.Parent = nil
		return
	end
	local rng = Random.new()
	local side = e.c0.X > 0.3 * S and 1 or (e.c0.X < -0.3 * S and -1 or (rng:NextNumber() < 0.5 and -1 or 1))
	e.w.Enabled = false
	p.Parent = workspace
	p.Anchored = false
	p.CanCollide = true
	p.CanTouch = false
	p.Massless = false
	p.CustomPhysicalProperties = PhysicalProperties.new(0.5, 0.7, 0.25)
	local v = (c.vel or Vector3.zero) * 0.3 + rc.RightVector * side * (6 + 10 * sev) + Vector3.new(0, 16 + 14 * sev, 0)
		+ (nrm or Vector3.zero) * (3 + 6 * sev) + Vector3.new(rng:NextNumber(-3, 3), 0, rng:NextNumber(-3, 3))
	p.AssemblyLinearVelocity = v
	p.AssemblyAngularVelocity = Vector3.new(rng:NextNumber(-10, 10), rng:NextNumber(-10, 10), rng:NextNumber(-10, 10))
	task.delay(120, function()
		if e.gone and p.Parent == workspace then p:Destroy() end
	end)
end
function Config.Damage.loose(c, point, nrm, sev)
	local D = Config.Damage
	if not (D.Break and nrm and c.root and c.root.Parent) then return end
	local list = D.collectLoose(c)
	local rc = c.root.CFrame
	local lp = rc:PointToObjectSpace(point)
	local nL = rc:VectorToObjectSpace(nrm)
	nL = Vector3.new(nL.X, 0, nL.Z)
	if nL.Magnitude < 0.01 then return end
	nL = nL.Unit
	local radius = (3.6 + 4.6 * sev) * S
	local rng = Random.new()
	for _, e in ipairs(list) do
		if not e.gone and e.p.Parent then
			local q = e.c0.Position - lp
			local dist = Vector3.new(q.X, q.Y * 0.5, q.Z).Magnitude
			if dist < radius then
				local f = 1 - (dist / radius) ^ 2
				e.hp = e.hp - (0.5 + 2.6 * sev) * f
				if e.hp <= 0 then
					D.breakOff(c, e, nrm, sev)
				elseif not e.glass then
					local off = e.off + nL * (0.15 + 0.7 * sev) * f * S
					if off.Magnitude > 1.2 * S then off = off.Unit * 1.2 * S end
					local k = (0.1 + 0.5 * (1 - e.hp / e.hp0)) * f
					D.setDent(e, off, e.rot + Vector3.new(rng:NextNumber(-k, k), rng:NextNumber(-k, k), rng:NextNumber(-k, k)))
					if not e.list then
						e.p.Color = e.p.Color:Lerp(Color3.fromRGB(50, 50, 55), 0.2 * f)
					end
				end
			end
		end
	end
end
function Config.Damage.restore(c, lp, radius, amt)
	local D = Config.Damage
	c.restoredN = 0
	if not (c.loose and c.model and c.model.Parent) then return end
	local cand = {}
	for _, e in ipairs(c.loose) do
		local q = e.c0.Position - lp
		local dist = Vector3.new(q.X, q.Y * 0.5, q.Z).Magnitude
		if dist < radius then
			if e.gone then
				if e.glass or e.p.Parent == workspace then cand[#cand + 1] = { e = e, d = dist } end
			elseif e.hp < e.hp0 or e.off.Magnitude > 0.001 or e.rot.Magnitude > 0.001 then
				local k = 1 - math.clamp(amt * 1.5, 0, 1)
				local off, rot = e.off * k, e.rot * k
				if off.Magnitude < 0.02 * S and rot.Magnitude < 0.01 then
					off, rot = Vector3.zero, Vector3.zero
					e.hp = e.hp0
					if not e.list then e.p.Color = e.col0 end
				end
				D.setDent(e, off, rot)
				c.restoredN = c.restoredN + 1
			end
		end
	end
	table.sort(cand, function(a, b) return a.d < b.d end)
	for i = 1, math.min(#cand, 2) do
		local e = cand[i].e
		local p = e.p
		p.AssemblyLinearVelocity = Vector3.zero
		p.AssemblyAngularVelocity = Vector3.zero
		p.CanCollide = false
		p.Massless = true
		p.CustomPhysicalProperties = nil
		p.Color = e.col0
		p.Material = e.mat0
		p.Transparency = e.tr0
		p.Parent = c.model
		e.w.Enabled = true
		e.gone = false
		e.hp = e.hp0
		D.setDent(e, Vector3.zero, Vector3.zero)
		if e.list then e.list[#e.list + 1] = p end
		if e.lamp then
			e.lamp.broken = false
			pcall(function() e.lamp.light.Parent:SetAttribute("Broken", nil) end)
		end
		c.tailState = nil
		c.revState = nil
		c.restoredN = c.restoredN + 1
	end
end
Config.Damage.Vitals = {
	{ id = "motor", name = "Motor", x = 0, z = -5.3, w = 1.0, hood = true },
	{ id = "rad", name = "Radiador", x = 0, z = -9.2, w = 1.5, hood = true },
	{ id = "bat", name = "Bateria", x = 2.49, z = -8.4, w = 1.0, hood = true },
	{ id = "dir", name = "Direcao", x = -0.9, z = -7.0, w = 0.9, hood = true },
	{ id = "tank", name = "Tanque", x = 0, z = 7.0, w = 1.2 },
}
function Config.Damage.vd(c)
	if not c.vd then c.vd = { rad = 0, bat = 0, dir = 0, tank = 0, t1 = 0, t2 = 0, t3 = 0, t4 = 0 } end
	return c.vd
end
function Config.Damage.vval(c, id)
	if id == "motor" then return c.dmg or 0 end
	return Config.Damage.vd(c)[id] or 0
end
function Config.Damage.vset(c, id, v)
	v = math.clamp(v, 0, 100)
	if id == "motor" then c.dmg = v else Config.Damage.vd(c)[id] = v end
end
function Config.Damage.points(c)
	if c.vpts then return c.vpts end
	local list = {}
	for _, v in ipairs(Config.Damage.Vitals) do
		list[#list + 1] = { id = v.id, name = v.name, x = v.x, z = v.z, w = v.w, hood = v.hood }
	end
	for i, w in ipairs(c.wheels or {}) do
		local x, z = w.base.Position.X / S, w.base.Position.Z / S
		list[#list + 1] = { id = "t" .. i, name = (z < 0 and "Pneu diant." or "Pneu tras.") .. (x < 0 and " esq." or " dir."), x = x, z = z, w = 1.6, tire = true, idx = i }
	end
	c.vpts = list
	return list
end
function Config.Damage.worstNear(c, tp, maxd)
	local best, bv = nil, 0
	for _, p in ipairs(Config.Damage.points(c)) do
		local v = Config.Damage.vval(c, p.id)
		local dx, dz = p.x * S - tp.X, p.z * S - tp.Z
		if v > bv and math.sqrt(dx * dx + dz * dz) <= maxd then best, bv = p, v end
	end
	return best
end
function Config.Damage.noStart(c)
	local vd = c.vd
	return vd ~= nil and (vd.bat >= 100 or (c.fuelLvl or 1) <= 0)
end
function Config.Damage.vitalHit(c, lp, base, sev)
	local D = Config.Damage
	local R = (6 + 7 * sev) * S
	for _, p in ipairs(D.points(c)) do
		local dx, dz = lp.X - p.x * S, lp.Z - p.z * S
		local f = math.max(0, 1 - (math.sqrt(dx * dx + dz * dz) / R) ^ 2)
		local add = base * p.w * f * D.VitalMul
		if p.id == "motor" then add = add + base * 0.12 end
		if add > 0 then
			D.vset(c, p.id, D.vval(c, p.id) + add)
			if p.id == "dir" and add > 1 and not c.pullDir then c.pullDir = math.random() < 0.5 and -1 or 1 end
		end
	end
end
function Config.Damage.emitter(c, key, pos, build)
	local pe = c[key]
	if pe and pe.Parent then return pe end
	local at = Instance.new("Attachment")
	at.Position = pos
	at.Parent = c.root
	pe = Instance.new("ParticleEmitter")
	build(pe)
	pe.Rate = 0
	pe.Parent = at
	c[key] = pe
	return pe
end
function Config.Damage.vitalStep(c, dt)
	local D = Config.Damage
	if not (D.Enabled and D.Vital and c.root and c.root.Parent) then return end
	local vd = D.vd(c)
	local mot = c.dmg or 0
	local flats, slow, pull, tp, tr = 0, 0, 0, 0, 0
	for i, w in ipairs(c.wheels) do
		local t = vd["t" .. i] or 0
		local bx, bz = w.base.Position.X, w.base.Position.Z
		if t >= 100 then
			flats = flats + 1
			pull = pull + (bx < 0 and 1 or -1)
			tp = tp + (bz < 0 and -0.035 or 0.035)
			tr = tr + (bx < 0 and 0.05 or -0.05)
			if math.abs(c.vF or 0) > 20 and c.cf then
				w.spk = (w.spk or 0) - dt
				if w.spk <= 0 then
					w.spk = 0.12
					D.sparks(c.cf:PointToWorldSpace(w.base.Position) - Vector3.new(0, 1.1 * S, 0), nil, 2)
				end
			end
		elseif t >= 50 then
			slow = slow + 1
		end
	end
	c.flats = flats
	local k = math.min(1, dt * 6)
	c.leanP = (c.leanP or 0) + (math.clamp(tp, -0.07, 0.07) - (c.leanP or 0)) * k
	c.leanR = (c.leanR or 0) + (math.clamp(tr, -0.07, 0.07) - (c.leanR or 0)) * k
	if flats > 0 and math.abs(c.vF or 0) > 20 then
		c.shakeA = math.max(c.shakeA or 0, 0.25 + 0.25 * math.clamp(math.abs(c.vF) / 200, 0, 1))
	end
	local dirK = vd.dir / 100
	c.vSteer = 1 - 0.55 * dirK
	c.vPull = (c.pullDir or 1) * 0.3 * dirK + pull * 0.1
	c.vGrip = math.clamp(1 - 0.15 * slow - 0.25 * flats, 0.35, 1)
	c.vTop = math.max(0.4, 1 - 0.2 * flats - 0.06 * slow)
	c.vAcc = 1 - 0.5 * math.clamp((mot - D.SmokeAt) / math.max(D.DeadAt - D.SmokeAt, 1), 0, 1)
	local radK = vd.rad / 100
	if radK >= 0.2 and c.engineOn then
		c.engTemp = math.min(100, (c.engTemp or 0) + radK * (0.35 + 0.65 * (c.throttle or 0)) * 9 * dt)
	else
		c.engTemp = math.max(0, (c.engTemp or 0) - 5 * dt)
	end
	if c.engTemp > 70 and c.engineOn then
		c.dmg = math.min(100, mot + (c.engTemp - 70) / 30 * 2.5 * dt)
	end
	local tankK = vd.tank / 100
	if tankK >= 0.6 and c.engineOn then
		c.fuelLvl = math.max(0, (c.fuelLvl or 1) - dt * (0.02 + 0.06 * (tankK - 0.6) / 0.4))
	end
	if c.engineOn and ((c.dmg or 0) >= D.DeadAt or (c.fuelLvl or 1) <= 0) then
		c.engineOn = false
		c.throttle = 0
	end
	if vd.bat >= 100 then c.lamps = false end
	local steam = D.emitter(c, "vSteam", Vector3.new(0, 3.4 * S, -8.6 * S), function(pe)
		pe.Texture = "rbxasset://textures/particles/smoke_main.dds"
		pe.Color = ColorSequence.new(Color3.fromRGB(235, 240, 245))
		pe.Lifetime = NumberRange.new(0.8, 1.4)
		pe.Speed = NumberRange.new(6, 12)
		pe.SpreadAngle = Vector2.new(20, 20)
		pe.Acceleration = Vector3.new(0, 8, 0)
		pe.Rotation = NumberRange.new(0, 360)
		pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.8 * S), NumberSequenceKeypoint.new(1, 3 * S) })
		pe.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 1) })
		pe.LightEmission = 0.2
	end)
	local sr = radK >= 0.2 and math.floor(6 + 40 * radK + 0.5) or 0
	if steam.Rate ~= sr then steam.Rate = sr end
	local leak = D.emitter(c, "vLeak", Vector3.new(0, 1.0 * S, 7 * S), function(pe)
		pe.Color = ColorSequence.new(Color3.fromRGB(70, 52, 22))
		pe.Lifetime = NumberRange.new(0.5, 0.8)
		pe.Speed = NumberRange.new(2, 6)
		pe.SpreadAngle = Vector2.new(40, 40)
		pe.Acceleration = Vector3.new(0, -60, 0)
		pe.Size = NumberSequence.new(0.25 * S)
		pe.Transparency = NumberSequence.new(0.15)
	end)
	local lr = (tankK >= 0.3 and (c.fuelLvl or 1) > 0) and math.floor(6 + 24 * tankK + 0.5) or 0
	if leak.Rate ~= lr then leak.Rate = lr end
	c.smokeT = (c.smokeT or 0) - dt
	if c.smokeT <= 0 then
		c.smokeT = 0.5
		D.smoke(c)
	end
end
function Config.Damage.sparks(point, nrm, count)
	pcall(function()
		local at = Instance.new("Attachment")
		at.Parent = workspace.Terrain
		if nrm and nrm.Magnitude > 0.01 then
			at.WorldCFrame = CFrame.lookAt(point, point + nrm) * CFrame.Angles(-math.pi / 2, 0, 0)
		else
			at.WorldPosition = point
		end
		local pe = Instance.new("ParticleEmitter")
		pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		pe.Color = ColorSequence.new(Color3.fromRGB(255, 190, 80))
		pe.LightEmission = 1
		pe.Lifetime = NumberRange.new(0.25, 0.6)
		pe.Speed = NumberRange.new(10, 30)
		pe.SpreadAngle = Vector2.new(70, 70)
		pe.Acceleration = Vector3.new(0, -60, 0)
		pe.Size = NumberSequence.new(0.3 * S, 0)
		pe.Rate = 0
		pe.Parent = at
		pe:Emit(count or 12)
		Debris:AddItem(at, 1.5)
	end)
end
local cabinGrp, cabinEQ = nil, nil
local function cabinGet()
	if cabinGrp and cabinGrp.Parent and cabinEQ and cabinEQ.Parent then return cabinGrp, cabinEQ end
	local ok = pcall(function()
		local g = SoundService:FindFirstChild("ChargerCabin")
		if not g then
			g = Instance.new("SoundGroup")
			g.Name = "ChargerCabin"
			g.Parent = SoundService
		end
		local eq = g:FindFirstChild("CabinEQ")
		if not eq then
			eq = Instance.new("EqualizerSoundEffect")
			eq.Name = "CabinEQ"
			eq.Parent = g
		end
		cabinGrp, cabinEQ = g, eq
	end)
	if ok then return cabinGrp, cabinEQ end
	return nil
end
local function cabinAttach(snd)
	if snd and Config.Cabin and Config.Cabin.Enabled then
		local g = cabinGet()
		if g then pcall(function() snd.SoundGroup = g end) end
	end
	return snd
end
local controls = nil
local function getMove()
	if controls == nil or (controls == false and os.clock() - (Config._ctrlTry or 0) > 2) then
		controls = false
		Config._ctrlTry = os.clock()
		pcall(function()
			local ps = player:FindFirstChild("PlayerScripts")
			local pm = ps and ps:FindFirstChild("PlayerModule")
			if pm then controls = require(pm):GetControls() or false end
		end)
	end
	local best = Vector3.new(0, 0, 0)
	if controls then
		local ok, v = pcall(function() return controls:GetMoveVector() end)
		if ok and typeof(v) == "Vector3" then best = v end
	end
	local x = (UIS:IsKeyDown(Enum.KeyCode.D) and 1 or 0) - (UIS:IsKeyDown(Enum.KeyCode.A) and 1 or 0)
	local z = (UIS:IsKeyDown(Enum.KeyCode.S) and 1 or 0) - (UIS:IsKeyDown(Enum.KeyCode.W) and 1 or 0)
	if x ~= 0 or z ~= 0 then
		local kb = Vector3.new(x, 0, z)
		if kb.Magnitude > best.Magnitude then best = kb end
	end
	if best.Magnitude < 0.05 then
		local ch = player.Character
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		local cam = workspace.CurrentCamera
		if hum and cam then
			local md = hum.MoveDirection
			local look = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
			if md.Magnitude > 0.05 and look.Magnitude > 0.01 then
				look = look.Unit
				local rgt = Vector3.new(-look.Z, 0, look.X)
				best = Vector3.new(math.clamp(md:Dot(rgt), -1, 1), 0, math.clamp(-md:Dot(look), -1, 1))
			end
		end
	end
	return best
end
local function charParts()
	local ch = player.Character
	if not ch then return nil end
	local hum = ch:FindFirstChildOfClass("Humanoid")
	local rp = ch:FindFirstChild("HumanoidRootPart")
	if hum and rp and hum.Health > 0 then return ch, hum, rp end
	return nil
end
local BODY = Config.BodyColor
local BLACK = Color3.fromRGB(14, 14, 17)
local DARK = Color3.fromRGB(30, 31, 36)
local GLASS = Color3.fromRGB(12, 17, 24)
local CHROME = Color3.fromRGB(200, 204, 211)
local RIMC = Color3.fromRGB(24, 25, 29)
local SPOKE = Color3.fromRGB(34, 35, 40)
local TIRE = Color3.fromRGB(12, 12, 14)
local RED_DIM = Color3.fromRGB(60, 0, 0)
local RED_MID = Color3.fromRGB(170, 0, 0)
local RED_HI = Color3.fromRGB(255, 30, 30)
local PLASTIC = Enum.Material.SmoothPlastic
local METAL = Enum.Material.Metal
local NEON = Enum.Material.Neon
local function V(x, y, z) return Vector3.new(x, y, z) end
local function P(x, y, z, rx, ry, rz)
	return CFrame.new(x, y, z) * CFrame.Angles(R(rx or 0), R(ry or 0), R(rz or 0))
end
local SEAT_REL = CFrame.new(-1.55 * S, (1.5 + Config.SeatHeight) * S, 1.2 * S)
local SPINS = {
	spin8 = {0, 2.55, -8.85},
	spin9 = {-1.62, 2.55, -7.45},
	spin1 = {0, 3.45, -6.7},
	spin2 = {0, 2.45, -6.7},
	spin3 = {-1.1, 3, -6.65},
	spin4 = {1.1, 3, -6.65},
	spin5 = {-0.58, 4.33, -6.665},
	spin6 = {0, 4.33, -6.665},
	spin7 = {0.58, 4.33, -6.665}
}
local PARTS = {
{"Body","b",5.84,2.225,0.23,0,2.237,-9.9,0,0,0,"B","P",0.12,0,""},
{"Side","b",0.4045,2.155,0.23,-3.1223,2.203,-9.9,0,0,0,"B","P",0.12,0,""},
{"Side","b",0.4045,2.155,0.23,3.1223,2.203,-9.9,0,0,0,"B","P",0.12,0,""},
{"Body","b",5.84,2.315,0.23,0,2.232,-9.7,0,0,0,"B","P",0.12,0,""},
{"Side","b",0.5545,2.245,0.23,-3.1972,2.197,-9.7,0,0,0,"B","P",0.12,0,""},
{"Side","b",0.5545,2.245,0.23,3.1972,2.197,-9.7,0,0,0,"B","P",0.12,0,""},
{"Body","b",5.84,0.95,0.23,0,1.425,-9.5,0,0,0,"B","P",0.12,0,""},
{"BayWall","b",0.05,1.385,0.23,-2.895,2.6025,-9.5,0,0,0,"K","P",0,0,""},
{"BayWall","b",0.05,1.385,0.23,2.895,2.6025,-9.5,0,0,0,"K","P",0,0,""},
{"Side","b",0.6445,2.32,0.23,-3.2422,2.185,-9.5,0,0,0,"B","P",0.12,0,""},
{"Side","b",0.6445,2.32,0.23,3.2422,2.185,-9.5,0,0,0,"B","P",0.12,0,""},
{"Body","b",5.84,0.95,0.23,0,1.425,-9.3,0,0,0,"B","P",0.12,0,""},
{"BayWall","b",0.05,1.3955,0.23,-2.895,2.6078,-9.3,0,0,0,"K","P",0,0,""},
{"BayWall","b",0.05,1.3955,0.23,2.895,2.6078,-9.3,0,0,0,"K","P",0,0,""},
{"Side","b",0.6745,2.359,0.23,-3.2572,2.176,-9.3,0,0,0,"B","P",0.12,0,""},
{"Side","b",0.6745,2.359,0.23,3.2572,2.176,-9.3,0,0,0,"B","P",0.12,0,""},
{"Body","b",5.84,0.95,0.23,0,1.425,-9.1,0,0,0,"B","P",0.12,0,""},
{"BayWall","b",0.05,1.405,0.23,-2.895,2.6125,-9.1,0,0,0,"K","P",0,0,""},
{"BayWall","b",0.05,1.405,0.23,2.895,2.6125,-9.1,0,0,0,"K","P",0,0,""},
{"Side","b",0.7045,2.376,0.23,-3.2722,2.177,-9.1,0,0,0,"B","P",0.12,0,""},
{"Side","b",0.7045,2.376,0.23,3.2722,2.177,-9.1,0,0,0,"B","P",0.12,0,""},
{"Body","b",5.84,0.95,0.23,0,1.425,-8.9,0,0,0,"B","P",0.12,0,""},
{"BayWall","b",0.05,1.4155,0.23,-2.895,2.6178,-8.9,0,0,0,"K","P",0,0,""},
{"BayWall","b",0.05,1.4155,0.23,2.895,2.6178,-8.9,0,0,0,"K","P",0,0,""},
{"Side","b",0.7205,2.393,0.23,-3.2802,2.179,-8.9,0,0,0,"B","P",0.12,0,""},
{"Side","b",0.7205,2.393,0.23,3.2802,2.179,-8.9,0,0,0,"B","P",0.12,0,""},
{"Body","b",5.84,0.95,0.23,0,1.425,-8.7,0,0,0,"B","P",0.12,0,""},
{"BayWall","b",0.05,1.425,0.23,-2.895,2.6225,-8.7,0,0,0,"K","P",0,0,""},
{"BayWall","b",0.05,1.425,0.23,2.895,2.6225,-8.7,0,0,0,"K","P",0,0,""},
{"Side","b",0.722,2.41,0.23,-3.281,2.18,-8.7,0,0,0,"B","P",0.12,0,""},
{"Side","b",0.722,2.41,0.23,3.281,2.18,-8.7,0,0,0,"B","P",0.12,0,""},
{"Body","b",5.84,0.95,0.23,0,1.425,-8.5,0,0,0,"B","P",0.12,0,""},
{"BayWall","b",0.05,1.4345,0.23,-2.895,2.6273,-8.5,0,0,0,"K","P",0,0,""},
{"BayWall","b",0.05,1.4345,0.23,2.895,2.6273,-8.5,0,0,0,"K","P",0,0,""},
{"Side","b",0.7235,2.427,0.23,-3.2817,2.181,-8.5,0,0,0,"B","P",0.12,0,""},
{"Side","b",0.7235,2.427,0.23,3.2817,2.181,-8.5,0,0,0,"B","P",0.12,0,""},
{"Body","b",5.84,0.95,0.23,0,1.425,-8.3,0,0,0,"B","P",0.12,0,""},
{"BayWall","b",0.05,1.445,0.23,-2.895,2.6325,-8.3,0,0,0,"K","P",0,0,""},
{"BayWall","b",0.05,1.445,0.23,2.895,2.6325,-8.3,0,0,0,"K","P",0,0,""},
{"Side","b",0.7245,2.444,0.23,-3.2822,2.183,-8.3,0,0,0,"B","P",0.12,0,""},
{"Side","b",0.7245,2.444,0.23,3.2822,2.183,-8.3,0,0,0,"B","P",0.12,0,""},
{"Body","b",5.84,0.95,0.23,0,1.425,-8.1,0,0,0,"B","P",0.12,0,""},
{"BayWall","b",0.05,1.4545,0.23,-2.895,2.6373,-8.1,0,0,0,"K","P",0,0,""},
{"BayWall","b",0.05,1.4545,0.23,2.895,2.6373,-8.1,0,0,0,"K","P",0,0,""},
{"Side","b",0.726,2.461,0.23,-3.283,2.184,-8.1,0,0,0,"B","P",0.12,0,""},
{"Side","b",0.726,2.461,0.23,3.283,2.184,-8.1,0,0,0,"B","P",0.12,0,""},
{"Body","b",5.84,0.95,0.23,0,1.425,-7.9,0,0,0,"B","P",0.12,0,""},
{"BayWall","b",0.05,1.4655,0.23,-2.895,2.6428,-7.9,0,0,0,"K","P",0,0,""},
{"BayWall","b",0.05,1.4655,0.23,2.895,2.6428,-7.9,0,0,0,"K","P",0,0,""},
{"Side","b",0.7275,2.475,0.23,-3.2837,2.188,-7.9,0,0,0,"B","P",0.12,0,""},
{"Side","b",0.7275,2.475,0.23,3.2837,2.188,-7.9,0,0,0,"B","P",0.12,0,""},
{"Body","b",5.84,0.95,0.23,0,1.425,-7.7,0,0,0,"B","P",0.12,0,""},
{"BayWall","b",0.05,1.4745,0.23,-2.895,2.6473,-7.7,0,0,0,"K","P",0,0,""},
{"BayWall","b",0.05,1.4745,0.23,2.895,2.6473,-7.7,0,0,0,"K","P",0,0,""},
{"Side","b",0.7285,2.485,0.23,-3.2843,2.192,-7.7,0,0,0,"B","P",0.12,0,""},
{"Side","b",0.7285,2.485,0.23,3.2843,2.192,-7.7,0,0,0,"B","P",0.12,0,""},
{"Body","b",5.84,0.95,0.23,0,1.425,-7.5,0,0,0,"B","P",0.12,0,""},
{"BayWall","b",0.05,1.4845,0.23,-2.895,2.6523,-7.5,0,0,0,"K","P",0,0,""},
{"BayWall","b",0.05,1.4845,0.23,2.895,2.6523,-7.5,0,0,0,"K","P",0,0,""},
{"Side","b",0.73,2.495,0.23,-3.285,2.197,-7.5,0,0,0,"B","P",0.12,0,""},
{"Side","b",0.73,2.495,0.23,3.285,2.197,-7.5,0,0,0,"B","P",0.12,0,""},
{"Body","b",5.84,0.95,0.23,0,1.425,-7.3,0,0,0,"B","P",0.12,0,""},
{"BayWall","b",0.05,1.4955,0.23,-2.895,2.6578,-7.3,0,0,0,"K","P",0,0,""},
{"BayWall","b",0.05,1.4955,0.23,2.895,2.6578,-7.3,0,0,0,"K","P",0,0,""},
{"Side","b",0.7315,2.505,0.23,-3.2858,2.203,-7.3,0,0,0,"B","P",0.12,0,""},
{"Side","b",0.7315,2.505,0.23,3.2858,2.203,-7.3,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,0.95,0.23,0,1.425,-7.1,0,0,0,"B","P",0.12,0,""},
{"BayWall","b",0.05,1.5045,0.23,-2.895,2.6623,-7.1,0,0,0,"K","P",0,0,""},
{"BayWall","b",0.05,1.5045,0.23,2.895,2.6623,-7.1,0,0,0,"K","P",0,0,""},
{"ArchIn","b",1.383,0.3,0.23,-2.711,2.2895,-7.1,0,0,0,"K","P",0,0,""},
{"ArchUp","b",0.5125,1.025,0.23,-3.1763,2.952,-7.1,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,1.325,0.23,-3.543,2.802,-7.1,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.383,0.3,0.23,2.711,2.2895,-7.1,0,0,0,"K","P",0,0,""},
{"ArchUp","b",0.5125,1.025,0.23,3.1763,2.952,-7.1,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,1.325,0.23,3.543,2.802,-7.1,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,0.95,0.23,0,1.425,-6.9,0,0,0,"B","P",0.12,0,""},
{"BayWall","b",0.05,1.5145,0.23,-2.895,2.6677,-6.9,0,0,0,"K","P",0,0,""},
{"BayWall","b",0.05,1.5145,0.23,2.895,2.6677,-6.9,0,0,0,"K","P",0,0,""},
{"ArchIn","b",1.384,0.275,0.23,-2.712,2.5905,-6.9,0,0,0,"K","P",0,0,""},
{"ArchUp","b",0.514,0.747,0.23,-3.177,3.1015,-6.9,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,1.047,0.23,-3.544,2.9515,-6.9,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.384,0.275,0.23,2.712,2.5905,-6.9,0,0,0,"K","P",0,0,""},
{"ArchUp","b",0.514,0.747,0.23,3.177,3.1015,-6.9,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,1.047,0.23,3.544,2.9515,-6.9,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,0.95,0.23,0,1.425,-6.7,0,0,0,"B","P",0.12,0,""},
{"BayWall","b",0.05,1.5245,0.23,-2.895,2.6728,-6.7,0,0,0,"K","P",0,0,""},
{"BayWall","b",0.05,1.5245,0.23,2.895,2.6728,-6.7,0,0,0,"K","P",0,0,""},
{"ArchIn","b",1.385,0.3,0.23,-2.713,2.768,-6.7,0,0,0,"K","P",0,0,""},
{"ArchUp","b",0.5155,0.567,0.23,-3.1778,3.2015,-6.7,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.867,0.23,-3.545,3.0515,-6.7,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.385,0.3,0.23,2.713,2.768,-6.7,0,0,0,"K","P",0,0,""},
{"ArchUp","b",0.5155,0.567,0.23,3.1778,3.2015,-6.7,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.867,0.23,3.545,3.0515,-6.7,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,0.95,0.23,0,1.425,-6.5,0,0,0,"B","P",0.12,0,""},
{"BayWall","b",0.05,1.5355,0.23,-2.895,2.6773,-6.5,0,0,0,"K","P",0,0,""},
{"BayWall","b",0.05,1.5355,0.23,2.895,2.6773,-6.5,0,0,0,"K","P",0,0,""},
{"ArchIn","b",1.387,0.3,0.23,-2.713,2.904,-6.5,0,0,0,"K","P",0,0,""},
{"ArchUp","b",0.5165,0.441,0.23,-3.1783,3.2745,-6.5,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.741,0.23,-3.547,3.1245,-6.5,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.387,0.3,0.23,2.713,2.904,-6.5,0,0,0,"K","P",0,0,""},
{"ArchUp","b",0.5165,0.441,0.23,3.1783,3.2745,-6.5,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.741,0.23,3.547,3.1245,-6.5,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,0.95,0.23,0,1.425,-6.3,0,0,0,"B","P",0.12,0,""},
{"BayWall","b",0.05,1.5455,0.23,-2.895,2.6822,-6.3,0,0,0,"K","P",0,0,""},
{"BayWall","b",0.05,1.5455,0.23,2.895,2.6822,-6.3,0,0,0,"K","P",0,0,""},
{"ArchIn","b",1.388,0.3,0.23,-2.714,3.001,-6.3,0,0,0,"K","P",0,0,""},
{"ArchUp","b",0.518,0.354,0.23,-3.179,3.328,-6.3,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.654,0.23,-3.548,3.178,-6.3,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.388,0.3,0.23,2.714,3.001,-6.3,0,0,0,"K","P",0,0,""},
{"ArchUp","b",0.518,0.354,0.23,3.179,3.328,-6.3,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.654,0.23,3.548,3.178,-6.3,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,0.95,0.23,0,1.425,-6.1,0,0,0,"B","P",0.12,0,""},
{"BayWall","b",0.05,1.5556,0.23,-2.895,2.6873,-6.1,0,0,0,"K","P",0,0,""},
{"BayWall","b",0.05,1.5556,0.23,2.895,2.6873,-6.1,0,0,0,"K","P",0,0,""},
{"ArchIn","b",1.389,0.3,0.23,-2.715,3.0665,-6.1,0,0,0,"K","P",0,0,""},
{"ArchUp","b",0.5195,0.2985,0.23,-3.1798,3.3658,-6.1,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.5985,0.23,-3.549,3.2157,-6.1,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.389,0.3,0.23,2.715,3.0665,-6.1,0,0,0,"K","P",0,0,""},
{"ArchUp","b",0.5195,0.2985,0.23,3.1798,3.3658,-6.1,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.5985,0.23,3.549,3.2157,-6.1,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,0.95,0.23,0,1.425,-5.9,0,0,0,"B","P",0.12,0,""},
{"BayWall","b",0.05,1.564,0.23,-2.895,2.6925,-5.9,0,0,0,"K","P",0,0,""},
{"BayWall","b",0.05,1.564,0.23,2.895,2.6925,-5.9,0,0,0,"K","P",0,0,""},
{"ArchIn","b",1.389,0.3,0.23,-2.715,3.1045,-5.9,0,0,0,"K","P",0,0,""},
{"ArchUp","b",0.5195,0.27,0.23,-3.1798,3.3895,-5.9,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.57,0.23,-3.549,3.2395,-5.9,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.389,0.3,0.23,2.715,3.1045,-5.9,0,0,0,"K","P",0,0,""},
{"ArchUp","b",0.5195,0.27,0.23,3.1798,3.3895,-5.9,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.57,0.23,3.549,3.2395,-5.9,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,0.95,0.23,0,1.425,-5.7,0,0,0,"B","P",0.12,0,""},
{"BayWall","b",0.05,1.5755,0.23,-2.895,2.6972,-5.7,0,0,0,"K","P",0,0,""},
{"BayWall","b",0.05,1.5755,0.23,2.895,2.6972,-5.7,0,0,0,"K","P",0,0,""},
{"ArchIn","b",1.388,0.3,0.23,-2.714,3.117,-5.7,0,0,0,"K","P",0,0,""},
{"ArchUp","b",0.518,0.268,0.23,-3.179,3.401,-5.7,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.568,0.23,-3.548,3.251,-5.7,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.388,0.3,0.23,2.714,3.117,-5.7,0,0,0,"K","P",0,0,""},
{"ArchUp","b",0.518,0.268,0.23,3.179,3.401,-5.7,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.568,0.23,3.548,3.251,-5.7,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,0.95,0.23,0,1.425,-5.5,0,0,0,"B","P",0.12,0,""},
{"BayWall","b",0.05,1.5845,0.23,-2.895,2.7027,-5.5,0,0,0,"K","P",0,0,""},
{"BayWall","b",0.05,1.5845,0.23,2.895,2.7027,-5.5,0,0,0,"K","P",0,0,""},
{"ArchIn","b",1.387,0.3,0.23,-2.713,3.117,-5.5,0,0,0,"K","P",0,0,""},
{"ArchUp","b",0.5165,0.278,0.23,-3.1783,3.406,-5.5,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.578,0.23,-3.547,3.256,-5.5,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.387,0.3,0.23,2.713,3.117,-5.5,0,0,0,"K","P",0,0,""},
{"ArchUp","b",0.5165,0.278,0.23,3.1783,3.406,-5.5,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.578,0.23,3.547,3.256,-5.5,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,0.95,0.23,0,1.425,-5.3,0,0,0,"B","P",0.12,0,""},
{"BayWall","b",0.05,1.594,0.23,-2.895,2.7075,-5.3,0,0,0,"K","P",0,0,""},
{"BayWall","b",0.05,1.594,0.23,2.895,2.7075,-5.3,0,0,0,"K","P",0,0,""},
{"ArchIn","b",1.385,0.3,0.23,-2.713,3.1045,-5.3,0,0,0,"K","P",0,0,""},
{"ArchUp","b",0.5155,0.3,0.23,-3.1778,3.4045,-5.3,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.6,0.23,-3.545,3.2545,-5.3,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.385,0.3,0.23,2.713,3.1045,-5.3,0,0,0,"K","P",0,0,""},
{"ArchUp","b",0.5155,0.3,0.23,3.1778,3.4045,-5.3,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.6,0.23,3.545,3.2545,-5.3,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,0.95,0.23,0,1.425,-5.1,0,0,0,"B","P",0.12,0,""},
{"BayWall","b",0.05,1.6044,0.23,-2.895,2.7127,-5.1,0,0,0,"K","P",0,0,""},
{"BayWall","b",0.05,1.6044,0.23,2.895,2.7127,-5.1,0,0,0,"K","P",0,0,""},
{"ArchIn","b",1.384,0.3,0.23,-2.712,3.0665,-5.1,0,0,0,"K","P",0,0,""},
{"ArchUp","b",0.514,0.3485,0.23,-3.177,3.3907,-5.1,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.6485,0.23,-3.544,3.2408,-5.1,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.384,0.3,0.23,2.712,3.0665,-5.1,0,0,0,"K","P",0,0,""},
{"ArchUp","b",0.514,0.3485,0.23,3.177,3.3907,-5.1,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.6485,0.23,3.544,3.2408,-5.1,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,0.95,0.23,0,1.425,-4.9,0,0,0,"B","P",0.12,0,""},
{"BayWall","b",0.05,1.6155,0.23,-2.895,2.7172,-4.9,0,0,0,"K","P",0,0,""},
{"BayWall","b",0.05,1.6155,0.23,2.895,2.7172,-4.9,0,0,0,"K","P",0,0,""},
{"ArchIn","b",1.383,0.3,0.23,-2.711,3.001,-4.9,0,0,0,"K","P",0,0,""},
{"ArchUp","b",0.5125,0.424,0.23,-3.1763,3.363,-4.9,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.724,0.23,-3.543,3.213,-4.9,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.383,0.3,0.23,2.711,3.001,-4.9,0,0,0,"K","P",0,0,""},
{"ArchUp","b",0.5125,0.424,0.23,3.1763,3.363,-4.9,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.724,0.23,3.543,3.213,-4.9,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,0.95,0.23,0,1.425,-4.7,0,0,0,"B","P",0.12,0,""},
{"BayWall","b",0.05,1.6255,0.23,-2.895,2.7222,-4.7,0,0,0,"K","P",0,0,""},
{"BayWall","b",0.05,1.6255,0.23,2.895,2.7222,-4.7,0,0,0,"K","P",0,0,""},
{"ArchIn","b",1.381,0.3,0.23,-2.711,2.904,-4.7,0,0,0,"K","P",0,0,""},
{"ArchUp","b",0.5115,0.531,0.23,-3.1757,3.3195,-4.7,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.831,0.23,-3.541,3.1695,-4.7,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.381,0.3,0.23,2.711,2.904,-4.7,0,0,0,"K","P",0,0,""},
{"ArchUp","b",0.5115,0.531,0.23,3.1757,3.3195,-4.7,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.831,0.23,3.541,3.1695,-4.7,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,0.95,0.23,0,1.425,-4.5,0,0,0,"B","P",0.12,0,""},
{"BayWall","b",0.05,1.6355,0.23,-2.895,2.7272,-4.5,0,0,0,"K","P",0,0,""},
{"BayWall","b",0.05,1.6355,0.23,2.895,2.7272,-4.5,0,0,0,"K","P",0,0,""},
{"ArchIn","b",1.38,0.3,0.23,-2.71,2.768,-4.5,0,0,0,"K","P",0,0,""},
{"ArchUp","b",0.51,0.677,0.23,-3.175,3.2565,-4.5,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.977,0.23,-3.54,3.1065,-4.5,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.38,0.3,0.23,2.71,2.768,-4.5,0,0,0,"K","P",0,0,""},
{"ArchUp","b",0.51,0.677,0.23,3.175,3.2565,-4.5,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.977,0.23,3.54,3.1065,-4.5,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,0.95,0.23,0,1.425,-4.3,0,0,0,"B","P",0.12,0,""},
{"BayWall","b",0.05,1.6455,0.23,-2.895,2.7323,-4.3,0,0,0,"K","P",0,0,""},
{"BayWall","b",0.05,1.6455,0.23,2.895,2.7323,-4.3,0,0,0,"K","P",0,0,""},
{"ArchIn","b",1.379,0.275,0.23,-2.709,2.5905,-4.3,0,0,0,"K","P",0,0,""},
{"ArchUp","b",0.5085,0.877,0.23,-3.1742,3.1665,-4.3,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,1.177,0.23,-3.539,3.0165,-4.3,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.379,0.275,0.23,2.709,2.5905,-4.3,0,0,0,"K","P",0,0,""},
{"ArchUp","b",0.5085,0.877,0.23,3.1742,3.1665,-4.3,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,1.177,0.23,3.539,3.0165,-4.3,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,0.95,0.23,0,1.425,-4.1,0,0,0,"B","P",0.12,0,""},
{"BayWall","b",0.05,1.655,0.23,-2.895,2.737,-4.1,0,0,0,"K","P",0,0,""},
{"BayWall","b",0.05,1.655,0.23,2.895,2.737,-4.1,0,0,0,"K","P",0,0,""},
{"ArchIn","b",1.377,0.3,0.23,-2.709,2.2895,-4.1,0,0,0,"K","P",0,0,""},
{"ArchUp","b",0.5075,1.175,0.23,-3.1738,3.027,-4.1,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,1.475,0.23,-3.537,2.877,-4.1,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.377,0.3,0.23,2.709,2.2895,-4.1,0,0,0,"K","P",0,0,""},
{"ArchUp","b",0.5075,1.175,0.23,3.1738,3.027,-4.1,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,1.475,0.23,3.537,2.877,-4.1,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,0.95,0.23,0,1.425,-3.9,0,0,0,"B","P",0.12,0,""},
{"BayWall","b",0.05,1.666,0.2,-2.895,2.7425,-3.885,0,0,0,"K","P",0,0,""},
{"BayWall","b",0.05,1.666,0.2,2.895,2.7425,-3.885,0,0,0,"K","P",0,0,""},
{"Side","b",1.646,2.675,0.23,-2.823,2.288,-3.9,0,0,0,"B","P",0.12,0,""},
{"Side","b",1.646,2.675,0.23,2.823,2.288,-3.9,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,0.95,0.23,0,1.425,-3.7,0,0,0,"B","P",0.12,0,""},
{"BayWall","b",0.05,1.674,0.2,-2.895,2.7475,-3.685,0,0,0,"K","P",0,0,""},
{"BayWall","b",0.05,1.674,0.2,2.895,2.7475,-3.685,0,0,0,"K","P",0,0,""},
{"Side","b",1.645,2.685,0.23,-2.822,2.292,-3.7,0,0,0,"B","P",0.12,0,""},
{"Side","b",1.645,2.685,0.23,2.822,2.292,-3.7,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,2.765,0.23,0,2.333,-3.5,0,0,0,"B","P",0.12,0,""},
{"Side","b",1.643,2.695,0.23,-2.822,2.297,-3.5,0,0,0,"B","P",0.12,0,""},
{"Side","b",1.643,2.695,0.23,2.822,2.297,-3.5,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,2.775,0.23,0,2.337,-3.3,0,0,0,"B","P",0.12,0,""},
{"Side","b",1.642,2.705,0.23,-2.821,2.303,-3.3,0,0,0,"B","P",0.12,0,""},
{"Side","b",1.642,2.705,0.23,2.821,2.303,-3.3,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,2.785,0.23,0,2.342,-3.1,0,0,0,"B","P",0.12,0,""},
{"Side","b",1.641,2.715,0.23,-2.82,2.308,-3.1,0,0,0,"B","P",0.12,0,""},
{"Side","b",1.641,2.715,0.23,2.82,2.308,-3.1,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,2.795,0.23,0,2.348,-2.9,0,0,0,"B","P",0.12,0,""},
{"Side","b",1.635,2.725,0.23,-2.817,2.312,-2.9,0,0,0,"B","P",0.12,0,""},
{"Side","b",1.635,2.725,0.23,2.817,2.312,-2.9,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,2.805,0.23,0,2.353,-2.7,0,0,0,"B","P",0.12,0,""},
{"Side","b",1.625,2.735,0.23,-2.812,2.317,-2.7,0,0,0,"B","P",0.12,0,""},
{"Side","b",1.625,2.735,0.23,2.812,2.317,-2.7,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,2.815,0.23,0,2.357,-2.5,0,0,0,"B","P",0.12,0,""},
{"Side","b",1.615,2.745,0.23,-2.808,2.323,-2.5,0,0,0,"B","P",0.12,0,""},
{"Side","b",1.615,2.745,0.23,2.808,2.323,-2.5,0,0,0,"B","P",0.12,0,""},
{"Floor","b",4,0.275,0.23,0,1.1125,-2.3,0,0,0,"K","P",0,0,""},
{"Sill","b",1.23,0.475,0.23,-2.6395,1.2125,-2.3,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.772,0.23,-3.43,2.336,-2.3,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.272,0.23,-3.13,2.586,-2.3,0,0,0,"K","P",0,0,""},
{"Sill","b",1.23,0.475,0.23,2.6395,1.2125,-2.3,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.772,0.23,3.43,2.336,-2.3,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.272,0.23,3.13,2.586,-2.3,0,0,0,"K","P",0,0,""},
{"Floor","b",4,0.3,0.23,0,1.1,-2.1,0,0,0,"K","P",0,0,""},
{"Sill","b",1.248,0.5,0.23,-2.624,1.2,-2.1,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.777,0.23,-3.423,2.338,-2.1,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.277,0.23,-3.123,2.588,-2.1,0,0,0,"K","P",0,0,""},
{"Sill","b",1.248,0.5,0.23,2.624,1.2,-2.1,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.777,0.23,3.423,2.338,-2.1,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.277,0.23,3.123,2.588,-2.1,0,0,0,"K","P",0,0,""},
{"Floor","b",4,0.3,0.23,0,1.1,-1.9,0,0,0,"K","P",0,0,""},
{"Sill","b",1.245,0.5,0.23,-2.622,1.2,-1.9,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.781,0.23,-3.42,2.341,-1.9,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.281,0.23,-3.12,2.591,-1.9,0,0,0,"K","P",0,0,""},
{"Sill","b",1.245,0.5,0.23,2.622,1.2,-1.9,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.781,0.23,3.42,2.341,-1.9,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.281,0.23,3.12,2.591,-1.9,0,0,0,"K","P",0,0,""},
{"Floor","b",4,0.3,0.23,0,1.1,-1.7,0,0,0,"K","P",0,0,""},
{"Sill","b",1.241,0.5,0.23,-2.62,1.2,-1.7,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.786,0.23,-3.416,2.343,-1.7,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.286,0.23,-3.116,2.593,-1.7,0,0,0,"K","P",0,0,""},
{"Sill","b",1.241,0.5,0.23,2.62,1.2,-1.7,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.786,0.23,3.416,2.343,-1.7,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.286,0.23,3.116,2.593,-1.7,0,0,0,"K","P",0,0,""},
{"Floor","b",4,0.3,0.23,0,1.1,-1.5,0,0,0,"K","P",0,0,""},
{"Sill","b",1.237,0.5,0.23,-2.619,1.2,-1.5,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.79,0.23,-3.412,2.345,-1.5,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.29,0.23,-3.112,2.595,-1.5,0,0,0,"K","P",0,0,""},
{"Sill","b",1.237,0.5,0.23,2.619,1.2,-1.5,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.79,0.23,3.412,2.345,-1.5,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.29,0.23,3.112,2.595,-1.5,0,0,0,"K","P",0,0,""},
{"Floor","b",4,0.3,0.23,0,1.1,-1.3,0,0,0,"K","P",0,0,""},
{"Sill","b",1.234,0.5,0.23,-2.617,1.2,-1.3,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.795,0.23,-3.409,2.348,-1.3,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.295,0.23,-3.109,2.598,-1.3,0,0,0,"K","P",0,0,""},
{"Sill","b",1.234,0.5,0.23,2.617,1.2,-1.3,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.795,0.23,3.409,2.348,-1.3,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.295,0.23,3.109,2.598,-1.3,0,0,0,"K","P",0,0,""},
{"Floor","b",4,0.3,0.23,0,1.1,-1.1,0,0,0,"K","P",0,0,""},
{"Sill","b",1.23,0.5,0.23,-2.615,1.2,-1.1,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.8,0.23,-3.405,2.35,-1.1,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.3,0.23,-3.105,2.6,-1.1,0,0,0,"K","P",0,0,""},
{"Sill","b",1.23,0.5,0.23,2.615,1.2,-1.1,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.8,0.23,3.405,2.35,-1.1,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.3,0.23,3.105,2.6,-1.1,0,0,0,"K","P",0,0,""},
{"Floor","b",4,0.3,0.23,0,1.1,-0.9,0,0,0,"K","P",0,0,""},
{"Sill","b",1.226,0.5,0.23,-2.613,1.2,-0.9,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.804,0.23,-3.401,2.352,-0.9,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.304,0.23,-3.101,2.602,-0.9,0,0,0,"K","P",0,0,""},
{"Sill","b",1.226,0.5,0.23,2.613,1.2,-0.9,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.804,0.23,3.401,2.352,-0.9,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.304,0.23,3.101,2.602,-0.9,0,0,0,"K","P",0,0,""},
{"Floor","b",4,0.3,0.23,0,1.1,-0.7,0,0,0,"K","P",0,0,""},
{"Sill","b",1.223,0.5,0.23,-2.611,1.2,-0.7,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.809,0.23,-3.398,2.354,-0.7,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.309,0.23,-3.098,2.604,-0.7,0,0,0,"K","P",0,0,""},
{"Sill","b",1.223,0.5,0.23,2.611,1.2,-0.7,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.809,0.23,3.398,2.354,-0.7,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.309,0.23,3.098,2.604,-0.7,0,0,0,"K","P",0,0,""},
{"Floor","b",4,0.3,0.23,0,1.1,-0.5,0,0,0,"K","P",0,0,""},
{"Sill","b",1.219,0.5,0.23,-2.61,1.2,-0.5,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.813,0.23,-3.394,2.357,-0.5,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.313,0.23,-3.094,2.607,-0.5,0,0,0,"K","P",0,0,""},
{"Sill","b",1.219,0.5,0.23,2.61,1.2,-0.5,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.813,0.23,3.394,2.357,-0.5,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.313,0.23,3.094,2.607,-0.5,0,0,0,"K","P",0,0,""},
{"Floor","b",4,0.3,0.23,0,1.1,-0.3,0,0,0,"K","P",0,0,""},
{"Sill","b",1.215,0.5,0.23,-2.608,1.2,-0.3,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.818,0.23,-3.39,2.359,-0.3,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.318,0.23,-3.09,2.609,-0.3,0,0,0,"K","P",0,0,""},
{"Sill","b",1.215,0.5,0.23,2.608,1.2,-0.3,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.818,0.23,3.39,2.359,-0.3,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.318,0.23,3.09,2.609,-0.3,0,0,0,"K","P",0,0,""},
{"Floor","b",4,0.3,0.23,0,1.1,-0.1,0,0,0,"K","P",0,0,""},
{"Sill","b",1.212,0.5,0.23,-2.606,1.2,-0.1,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.822,0.23,-3.387,2.361,-0.1,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.322,0.23,-3.087,2.611,-0.1,0,0,0,"K","P",0,0,""},
{"Sill","b",1.212,0.5,0.23,2.606,1.2,-0.1,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.822,0.23,3.387,2.361,-0.1,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.322,0.23,3.087,2.611,-0.1,0,0,0,"K","P",0,0,""},
{"Floor","b",4,0.3,0.23,0,1.1,0.1,0,0,0,"K","P",0,0,""},
{"Sill","b",1.212,0.5,0.23,-2.606,1.2,0.1,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.827,0.23,-3.387,2.363,0.1,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.327,0.23,-3.087,2.613,0.1,0,0,0,"K","P",0,0,""},
{"Sill","b",1.212,0.5,0.23,2.606,1.2,0.1,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.827,0.23,3.387,2.363,0.1,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.327,0.23,3.087,2.613,0.1,0,0,0,"K","P",0,0,""},
{"Floor","b",4,0.3,0.23,0,1.1,0.3,0,0,0,"K","P",0,0,""},
{"Sill","b",1.217,0.5,0.23,-2.609,1.2,0.3,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.831,0.23,-3.392,2.366,0.3,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.331,0.23,-3.092,2.616,0.3,0,0,0,"K","P",0,0,""},
{"Sill","b",1.217,0.5,0.23,2.609,1.2,0.3,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.831,0.23,3.392,2.366,0.3,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.331,0.23,3.092,2.616,0.3,0,0,0,"K","P",0,0,""},
{"Floor","b",4,0.3,0.23,0,1.1,0.5,0,0,0,"K","P",0,0,""},
{"Sill","b",1.222,0.5,0.23,-2.611,1.2,0.5,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.836,0.23,-3.397,2.368,0.5,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.336,0.23,-3.097,2.618,0.5,0,0,0,"K","P",0,0,""},
{"Sill","b",1.222,0.5,0.23,2.611,1.2,0.5,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.836,0.23,3.397,2.368,0.5,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.336,0.23,3.097,2.618,0.5,0,0,0,"K","P",0,0,""},
{"Floor","b",4,0.3,0.23,0,1.1,0.7,0,0,0,"K","P",0,0,""},
{"Sill","b",1.227,0.5,0.23,-2.613,1.2,0.7,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.84,0.23,-3.402,2.37,0.7,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.34,0.23,-3.102,2.62,0.7,0,0,0,"K","P",0,0,""},
{"Sill","b",1.227,0.5,0.23,2.613,1.2,0.7,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.84,0.23,3.402,2.37,0.7,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.34,0.23,3.102,2.62,0.7,0,0,0,"K","P",0,0,""},
{"Floor","b",4,0.3,0.23,0,1.1,0.9,0,0,0,"K","P",0,0,""},
{"Sill","b",1.232,0.5,0.23,-2.616,1.2,0.9,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.845,0.23,-3.407,2.373,0.9,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.345,0.23,-3.107,2.623,0.9,0,0,0,"K","P",0,0,""},
{"Sill","b",1.232,0.5,0.23,2.616,1.2,0.9,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.845,0.23,3.407,2.373,0.9,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.345,0.23,3.107,2.623,0.9,0,0,0,"K","P",0,0,""},
{"Floor","b",4,0.3,0.23,0,1.1,1.1,0,0,0,"K","P",0,0,""},
{"Sill","b",1.236,0.5,0.23,-2.618,1.2,1.1,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.85,0.23,-3.411,2.375,1.1,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.35,0.23,-3.111,2.625,1.1,0,0,0,"K","P",0,0,""},
{"Sill","b",1.236,0.5,0.23,2.618,1.2,1.1,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.85,0.23,3.411,2.375,1.1,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.35,0.23,3.111,2.625,1.1,0,0,0,"K","P",0,0,""},
{"Floor","b",4,0.3,0.23,0,1.1,1.3,0,0,0,"K","P",0,0,""},
{"Sill","b",1.241,0.5,0.23,-2.621,1.2,1.3,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.854,0.23,-3.416,2.377,1.3,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.354,0.23,-3.116,2.627,1.3,0,0,0,"K","P",0,0,""},
{"Sill","b",1.241,0.5,0.23,2.621,1.2,1.3,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.854,0.23,3.416,2.377,1.3,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.354,0.23,3.116,2.627,1.3,0,0,0,"K","P",0,0,""},
{"Floor","b",4,0.3,0.23,0,1.1,1.5,0,0,0,"K","P",0,0,""},
{"Sill","b",1.246,0.5,0.23,-2.623,1.2,1.5,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.859,0.23,-3.421,2.379,1.5,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.359,0.23,-3.121,2.629,1.5,0,0,0,"K","P",0,0,""},
{"Sill","b",1.246,0.5,0.23,2.623,1.2,1.5,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.859,0.23,3.421,2.379,1.5,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.359,0.23,3.121,2.629,1.5,0,0,0,"K","P",0,0,""},
{"Floor","b",4,0.3,0.23,0,1.1,1.7,0,0,0,"K","P",0,0,""},
{"Sill","b",1.251,0.5,0.23,-2.625,1.2,1.7,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.863,0.23,-3.426,2.382,1.7,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.363,0.23,-3.126,2.632,1.7,0,0,0,"K","P",0,0,""},
{"Sill","b",1.251,0.5,0.23,2.625,1.2,1.7,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.863,0.23,3.426,2.382,1.7,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.363,0.23,3.126,2.632,1.7,0,0,0,"K","P",0,0,""},
{"Floor","b",4,0.3,0.23,0,1.1,1.9,0,0,0,"K","P",0,0,""},
{"Sill","b",1.256,0.5,0.23,-2.628,1.2,1.9,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.868,0.23,-3.431,2.384,1.9,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.368,0.23,-3.131,2.634,1.9,0,0,0,"K","P",0,0,""},
{"Sill","b",1.256,0.5,0.23,2.628,1.2,1.9,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.868,0.23,3.431,2.384,1.9,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.368,0.23,3.131,2.634,1.9,0,0,0,"K","P",0,0,""},
{"Floor","b",4,0.3,0.23,0,1.1,2.1,0,0,0,"K","P",0,0,""},
{"Sill","b",1.26,0.5,0.23,-2.63,1.2,2.1,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.874,0.23,-3.435,2.387,2.1,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.374,0.23,-3.135,2.637,2.1,0,0,0,"K","P",0,0,""},
{"Sill","b",1.26,0.5,0.23,2.63,1.2,2.1,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.874,0.23,3.435,2.387,2.1,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.374,0.23,3.135,2.637,2.1,0,0,0,"K","P",0,0,""},
{"Floor","b",4,0.3,0.23,0,1.1,2.3,0,0,0,"K","P",0,0,""},
{"Sill","b",1.265,0.5,0.23,-2.633,1.2,2.3,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.883,0.23,-3.44,2.391,2.3,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.383,0.23,-3.14,2.641,2.3,0,0,0,"K","P",0,0,""},
{"Sill","b",1.265,0.5,0.23,2.633,1.2,2.3,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.883,0.23,3.44,2.391,2.3,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.383,0.23,3.14,2.641,2.3,0,0,0,"K","P",0,0,""},
{"Floor","b",4,0.3,0.23,0,1.1,2.5,0,0,0,"K","P",0,0,""},
{"Sill","b",1.27,0.5,0.23,-2.635,1.2,2.5,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.892,0.23,-3.445,2.396,2.5,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.392,0.23,-3.145,2.646,2.5,0,0,0,"K","P",0,0,""},
{"Sill","b",1.27,0.5,0.23,2.635,1.2,2.5,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.892,0.23,3.445,2.396,2.5,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.392,0.23,3.145,2.646,2.5,0,0,0,"K","P",0,0,""},
{"Floor","b",4,0.3,0.23,0,1.1,2.7,0,0,0,"K","P",0,0,""},
{"Sill","b",1.28,0.5,0.23,-2.64,1.2,2.7,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.9,0.23,-3.455,2.4,2.7,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.4,0.23,-3.155,2.65,2.7,0,0,0,"K","P",0,0,""},
{"Sill","b",1.28,0.5,0.23,2.64,1.2,2.7,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.9,0.23,3.455,2.4,2.7,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.4,0.23,3.155,2.65,2.7,0,0,0,"K","P",0,0,""},
{"Floor","b",4,0.3,0.23,0,1.1,2.9,0,0,0,"K","P",0,0,""},
{"Sill","b",1.29,0.5,0.23,-2.645,1.2,2.9,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.909,0.23,-3.465,2.405,2.9,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.409,0.23,-3.165,2.655,2.9,0,0,0,"K","P",0,0,""},
{"Sill","b",1.29,0.5,0.23,2.645,1.2,2.9,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.909,0.23,3.465,2.405,2.9,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.409,0.23,3.165,2.655,2.9,0,0,0,"K","P",0,0,""},
{"Floor","b",4,0.3,0.23,0,1.1,3.1,0,0,0,"K","P",0,0,""},
{"Sill","b",1.3,0.5,0.23,-2.65,1.2,3.1,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.918,0.23,-3.475,2.409,3.1,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.418,0.23,-3.175,2.659,3.1,0,0,0,"K","P",0,0,""},
{"Sill","b",1.3,0.5,0.23,2.65,1.2,3.1,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.918,0.23,3.475,2.409,3.1,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.418,0.23,3.175,2.659,3.1,0,0,0,"K","P",0,0,""},
{"Floor","b",4,0.3,0.23,0,1.1,3.3,0,0,0,"K","P",0,0,""},
{"Sill","b",1.31,0.5,0.23,-2.655,1.2,3.3,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.926,0.23,-3.485,2.413,3.3,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.426,0.23,-3.185,2.663,3.3,0,0,0,"K","P",0,0,""},
{"Sill","b",1.31,0.5,0.23,2.655,1.2,3.3,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.926,0.23,3.485,2.413,3.3,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.426,0.23,3.185,2.663,3.3,0,0,0,"K","P",0,0,""},
{"Floor","b",4,0.3,0.23,0,1.1,3.5,0,0,0,"K","P",0,0,""},
{"Sill","b",1.32,0.856,0.23,-2.66,1.378,3.5,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.935,0.23,-3.495,2.417,3.5,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.435,0.23,-3.195,2.667,3.5,0,0,0,"K","P",0,0,""},
{"Sill","b",1.32,0.856,0.23,2.66,1.378,3.5,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.935,0.23,3.495,2.417,3.5,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.435,0.23,3.195,2.667,3.5,0,0,0,"K","P",0,0,""},
{"Floor","b",4,0.3,0.23,0,1.1,3.7,0,0,0,"K","P",0,0,""},
{"Sill","b",1.33,1.463,0.23,-2.665,1.681,3.7,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.944,0.23,-3.505,2.422,3.7,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.444,0.23,-3.205,2.672,3.7,0,0,0,"K","P",0,0,""},
{"Sill","b",1.33,1.463,0.23,2.665,1.681,3.7,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,2.944,0.23,3.505,2.422,3.7,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.444,0.23,3.205,2.672,3.7,0,0,0,"K","P",0,0,""},
{"Floor","b",4,0.3,0.23,0,1.1,3.9,0,0,0,"K","P",0,0,""},
{"Sill","b",1.34,0.756,0.23,-2.67,2.355,3.9,0,0,0,"K","P",0,0,""},
{"WellWall","b",0.1,1.078,0.23,-2.05,1.464,3.9,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,1.925,0.23,-3.515,2.94,3.9,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.452,0.23,-3.215,2.676,3.9,0,0,0,"K","P",0,0,""},
{"Sill","b",1.34,0.756,0.23,2.67,2.355,3.9,0,0,0,"K","P",0,0,""},
{"WellWall","b",0.1,1.078,0.23,2.05,1.464,3.9,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,1.925,0.23,3.515,2.94,3.9,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.452,0.23,3.215,2.676,3.9,0,0,0,"K","P",0,0,""},
{"Floor","b",4,0.3,0.23,0,1.1,4.1,0,0,0,"K","P",0,0,""},
{"Sill","b",1.35,0.554,0.23,-2.675,2.685,4.1,0,0,0,"K","P",0,0,""},
{"WellWall","b",0.1,1.508,0.23,-2.05,1.679,4.1,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,1.503,0.23,-3.525,3.16,4.1,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.461,0.23,-3.225,2.68,4.1,0,0,0,"K","P",0,0,""},
{"Sill","b",1.35,0.554,0.23,2.675,2.685,4.1,0,0,0,"K","P",0,0,""},
{"WellWall","b",0.1,1.508,0.23,2.05,1.679,4.1,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,1.503,0.23,3.525,3.16,4.1,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.461,0.23,3.225,2.68,4.1,0,0,0,"K","P",0,0,""},
{"Floor","b",4,0.275,0.23,0,1.1125,4.3,0,0,0,"K","P",0,0,""},
{"Sill","b",1.36,0.471,0.23,-2.68,2.902,4.3,0,0,0,"K","P",0,0,""},
{"WellWall","b",0.1,1.766,0.23,-2.05,1.808,4.3,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,1.254,0.23,-3.535,3.293,4.3,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.47,0.23,-3.235,2.685,4.3,0,0,0,"K","P",0,0,""},
{"Sill","b",1.36,0.471,0.23,2.68,2.902,4.3,0,0,0,"K","P",0,0,""},
{"WellWall","b",0.1,1.766,0.23,2.05,1.808,4.3,0,0,0,"K","P",0,0,""},
{"Door","b",0.35,1.254,0.23,3.535,3.293,4.3,0,0,0,"B","P",0.12,0,""},
{"DoorTrim","b",0.25,2.47,0.23,3.235,2.685,4.3,0,0,0,"K","P",0,0,""},
{"Body","b",4,3.412,0.23,0,2.656,4.5,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.45,0.3,0.23,-2.745,3.0675,4.5,0,0,0,"K","P",0,0,""},
{"ArchUp","b",1.5,0.711,0.23,-2.75,3.573,4.5,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,1.011,0.23,-3.61,3.423,4.5,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.45,0.3,0.23,2.745,3.0675,4.5,0,0,0,"K","P",0,0,""},
{"ArchUp","b",1.5,0.711,0.23,2.75,3.573,4.5,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,1.011,0.23,3.61,3.423,4.5,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,3.345,0.23,0,2.622,4.7,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.453,0.3,0.23,-2.746,3.1865,4.7,0,0,0,"K","P",0,0,""},
{"ArchUp","b",1.503,0.6,0.23,-2.751,3.6365,4.7,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.9,0.23,-3.613,3.4865,4.7,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.453,0.3,0.23,2.746,3.1865,4.7,0,0,0,"K","P",0,0,""},
{"ArchUp","b",1.503,0.6,0.23,2.751,3.6365,4.7,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.9,0.23,3.613,3.4865,4.7,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,3.278,0.23,0,2.589,4.9,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.455,0.3,0.23,-2.748,3.2725,4.9,0,0,0,"K","P",0,0,""},
{"ArchUp","b",1.505,0.523,0.23,-2.753,3.684,4.9,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.823,0.23,-3.615,3.534,4.9,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.455,0.3,0.23,2.748,3.2725,4.9,0,0,0,"K","P",0,0,""},
{"ArchUp","b",1.505,0.523,0.23,2.753,3.684,4.9,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.823,0.23,3.615,3.534,4.9,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,3.211,0.23,0,2.556,5.1,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.458,0.3,0.23,-2.749,3.3315,5.1,0,0,0,"K","P",0,0,""},
{"ArchUp","b",1.508,0.472,0.23,-2.754,3.7175,5.1,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.772,0.23,-3.618,3.5675,5.1,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.458,0.3,0.23,2.749,3.3315,5.1,0,0,0,"K","P",0,0,""},
{"ArchUp","b",1.508,0.472,0.23,2.754,3.7175,5.1,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.772,0.23,3.618,3.5675,5.1,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,3.144,0.23,0,2.522,5.3,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.461,0.3,0.23,-2.75,3.366,5.3,0,0,0,"K","P",0,0,""},
{"ArchUp","b",1.511,0.443,0.23,-2.755,3.7375,5.3,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.743,0.23,-3.621,3.5875,5.3,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.461,0.3,0.23,2.75,3.366,5.3,0,0,0,"K","P",0,0,""},
{"ArchUp","b",1.511,0.443,0.23,2.755,3.7375,5.3,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.743,0.23,3.621,3.5875,5.3,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,3.077,0.23,0,2.489,5.5,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.463,0.3,0.23,-2.752,3.377,5.5,0,0,0,"K","P",0,0,""},
{"ArchUp","b",1.513,0.438,0.23,-2.757,3.746,5.5,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.738,0.23,-3.623,3.596,5.5,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.463,0.3,0.23,2.752,3.377,5.5,0,0,0,"K","P",0,0,""},
{"ArchUp","b",1.513,0.438,0.23,2.757,3.746,5.5,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.738,0.23,3.623,3.596,5.5,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,3.01,0.23,0,2.455,5.7,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.466,0.3,0.23,-2.753,3.377,5.7,0,0,0,"K","P",0,0,""},
{"ArchUp","b",1.516,0.444,0.23,-2.758,3.749,5.7,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.744,0.23,-3.626,3.599,5.7,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.466,0.3,0.23,2.753,3.377,5.7,0,0,0,"K","P",0,0,""},
{"ArchUp","b",1.516,0.444,0.23,2.758,3.749,5.7,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.744,0.23,3.626,3.599,5.7,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,2.943,0.23,0,2.422,5.9,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.469,0.3,0.23,-2.754,3.366,5.9,0,0,0,"K","P",0,0,""},
{"ArchUp","b",1.519,0.461,0.23,-2.759,3.7465,5.9,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.761,0.23,-3.629,3.5965,5.9,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.469,0.3,0.23,2.754,3.366,5.9,0,0,0,"K","P",0,0,""},
{"ArchUp","b",1.519,0.461,0.23,2.759,3.7465,5.9,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.761,0.23,3.629,3.5965,5.9,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,3.0117,0.23,0,2.4564,6.1,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.468,0.3,0.23,-2.754,3.3315,6.1,0,0,0,"K","P",0,0,""},
{"ArchUp","b",1.518,0.4808,0.23,-2.759,3.7219,6.1,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.7808,0.23,-3.628,3.5719,6.1,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.468,0.3,0.23,2.754,3.3315,6.1,0,0,0,"K","P",0,0,""},
{"ArchUp","b",1.518,0.4808,0.23,2.759,3.7219,6.1,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.7808,0.23,3.628,3.5719,6.1,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,2.994,0.23,0,2.4476,6.3,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.464,0.3,0.23,-2.752,3.2725,6.3,0,0,0,"K","P",0,0,""},
{"ArchUp","b",1.514,0.5221,0.23,-2.757,3.6835,6.3,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.8221,0.23,-3.624,3.5335,6.3,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.464,0.3,0.23,2.752,3.2725,6.3,0,0,0,"K","P",0,0,""},
{"ArchUp","b",1.514,0.5221,0.23,2.757,3.6835,6.3,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.8221,0.23,3.624,3.5335,6.3,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,2.9771,0.23,0,2.4386,6.5,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.46,0.3,0.23,-2.75,3.1865,6.5,0,0,0,"K","P",0,0,""},
{"ArchUp","b",1.51,0.5906,0.23,-2.755,3.6318,6.5,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.8906,0.23,-3.62,3.4818,6.5,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.46,0.3,0.23,2.75,3.1865,6.5,0,0,0,"K","P",0,0,""},
{"ArchUp","b",1.51,0.5906,0.23,2.755,3.6318,6.5,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.8906,0.23,3.62,3.4818,6.5,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,2.9588,0.23,0,2.4294,6.7,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.456,0.3,0.23,-2.748,3.0675,6.7,0,0,0,"K","P",0,0,""},
{"ArchUp","b",1.506,0.6913,0.23,-2.753,3.5632,6.7,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.9913,0.23,-3.616,3.4131,6.7,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.456,0.3,0.23,2.748,3.0675,6.7,0,0,0,"K","P",0,0,""},
{"ArchUp","b",1.506,0.6913,0.23,2.753,3.5632,6.7,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,0.9913,0.23,3.616,3.4131,6.7,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,2.9401,0.23,0,2.4201,6.9,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.452,0.3,0.23,-2.746,2.9075,6.9,0,0,0,"K","P",0,0,""},
{"ArchUp","b",1.502,0.8327,0.23,-2.751,3.4738,6.9,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,1.1326,0.23,-3.612,3.3238,6.9,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.452,0.3,0.23,2.746,2.9075,6.9,0,0,0,"K","P",0,0,""},
{"ArchUp","b",1.502,0.8327,0.23,2.751,3.4738,6.9,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,1.1326,0.23,3.612,3.3238,6.9,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,2.9212,0.23,0,2.4106,7.1,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.448,0.3,0.23,-2.744,2.687,7.1,0,0,0,"K","P",0,0,""},
{"ArchUp","b",1.498,1.0342,0.23,-2.749,3.3541,7.1,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,1.3342,0.23,-3.608,3.2041,7.1,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.448,0.3,0.23,2.744,2.687,7.1,0,0,0,"K","P",0,0,""},
{"ArchUp","b",1.498,1.0342,0.23,2.749,3.3541,7.1,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,1.3342,0.23,3.608,3.2041,7.1,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,2.9019,0.23,0,2.4009,7.3,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.444,0.3,0.23,-2.742,2.343,7.3,0,0,0,"K","P",0,0,""},
{"ArchUp","b",1.494,1.3594,0.23,-2.747,3.1727,7.3,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,1.6593,0.23,-3.604,3.0227,7.3,0,0,0,"B","P",0.12,0,""},
{"ArchIn","b",1.444,0.3,0.23,2.742,2.343,7.3,0,0,0,"K","P",0,0,""},
{"ArchUp","b",1.494,1.3594,0.23,2.747,3.1727,7.3,0,0,0,"B","P",0.12,0,""},
{"ArchSkin","b",0.22,1.6593,0.23,3.604,3.0227,7.3,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,2.8832,0.23,0,2.3911,7.5,0,0,0,"B","P",0.12,0,""},
{"Side","b",1.71,2.8832,0.23,-2.855,2.3911,7.5,0,0,0,"B","P",0.12,0,""},
{"Side","b",1.71,2.8832,0.23,2.855,2.3911,7.5,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,2.8632,0.23,0,2.3811,7.7,0,0,0,"B","P",0.12,0,""},
{"Side","b",1.706,2.8632,0.23,-2.853,2.3811,7.7,0,0,0,"B","P",0.12,0,""},
{"Side","b",1.706,2.8632,0.23,2.853,2.3811,7.7,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,2.8429,0.23,0,2.3719,7.9,0,0,0,"B","P",0.12,0,""},
{"Side","b",1.702,2.8429,0.23,-2.851,2.3719,7.9,0,0,0,"B","P",0.12,0,""},
{"Side","b",1.702,2.8429,0.23,2.851,2.3719,7.9,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,2.8192,0.23,0,2.3626,8.1,0,0,0,"B","P",0.12,0,""},
{"Side","b",1.692,2.8192,0.23,-2.846,2.3626,8.1,0,0,0,"B","P",0.12,0,""},
{"Side","b",1.692,2.8192,0.23,2.846,2.3626,8.1,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,2.7912,0.23,0,2.3561,8.3,0,0,0,"B","P",0.12,0,""},
{"Side","b",1.676,2.7912,0.23,-2.838,2.3561,8.3,0,0,0,"B","P",0.12,0,""},
{"Side","b",1.676,2.7912,0.23,2.838,2.3561,8.3,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,2.7629,0.23,0,2.3494,8.5,0,0,0,"B","P",0.12,0,""},
{"Side","b",1.66,2.7629,0.23,-2.83,2.3494,8.5,0,0,0,"B","P",0.12,0,""},
{"Side","b",1.66,2.7629,0.23,2.83,2.3494,8.5,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,2.7342,0.23,0,2.3416,8.7,0,0,0,"B","P",0.12,0,""},
{"Side","b",1.644,2.7342,0.23,-2.822,2.3416,8.7,0,0,0,"B","P",0.12,0,""},
{"Side","b",1.644,2.7342,0.23,2.822,2.3416,8.7,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,2.7051,0.23,0,2.3346,8.9,0,0,0,"B","P",0.12,0,""},
{"Side","b",1.628,2.7051,0.23,-2.814,2.3346,8.9,0,0,0,"B","P",0.12,0,""},
{"Side","b",1.628,2.7051,0.23,2.814,2.3346,8.9,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,2.6758,0.23,0,2.3274,9.1,0,0,0,"B","P",0.12,0,""},
{"Side","b",1.612,2.6758,0.23,-2.806,2.3274,9.1,0,0,0,"B","P",0.12,0,""},
{"Side","b",1.612,2.6758,0.23,2.806,2.3274,9.1,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,2.6461,0.23,0,2.32,9.3,0,0,0,"B","P",0.12,0,""},
{"Side","b",1.596,2.6461,0.23,-2.798,2.32,9.3,0,0,0,"B","P",0.12,0,""},
{"Side","b",1.596,2.6461,0.23,2.798,2.32,9.3,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,2.595,0.23,0,2.3225,9.5,0,0,0,"B","P",0.12,0,""},
{"Side","b",1.58,2.595,0.23,-2.79,2.3225,9.5,0,0,0,"B","P",0.12,0,""},
{"Side","b",1.58,2.595,0.23,2.79,2.3225,9.5,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,2.5037,0.23,0,2.3268,9.7,0,0,0,"B","P",0.12,0,""},
{"Side","b",1.508,2.5037,0.23,-2.754,2.3268,9.7,0,0,0,"B","P",0.12,0,""},
{"Side","b",1.508,2.5037,0.23,2.754,2.3268,9.7,0,0,0,"B","P",0.12,0,""},
{"Body","b",4,2.393,0.23,0,2.321,9.9,0,0,0,"B","P",0.12,0,""},
{"Side","b",1.436,2.393,0.23,-2.718,2.321,9.9,0,0,0,"B","P",0.12,0,""},
{"Side","b",1.436,2.393,0.23,2.718,2.321,9.9,0,0,0,"B","P",0.12,0,""},
{"Tunnel","b",0.9,0.45,6.4,0,1.5,0.8,0,0,0,"K","P",0,0,""},
{"DoorGlass","b",0.09,1.2713,2.5455,-3.0651,4.3455,0.6473,0,0,-12.579,"G","G",0.1,0.55,""},
{"DoorGlass","w",0.09,1.2713,1.643,-3.0651,4.3455,-1.4170,0,180,12.579,"G","G",0.1,0.55,""},
{"DoorGlass","b",0.09,1.2713,2.5455,3.0651,4.3455,0.6473,0,0,12.579,"G","G",0.1,0.55,""},
{"DoorGlass","w",0.09,1.2713,1.643,3.0651,4.3455,-1.4170,0,180,-12.579,"G","G",0.1,0.55,""},
{"Cowl","b",7.1,0.22,0.6,0,3.72,-2.62,0,0,0,"B","P",0.12,0,""},
{"Header","b",5.7,0.2,0.3,0,4.9,-0.3,0,0,0,"B","P",0.12,0,""},
{"Roof","b",5.7,0.16,3.6,0,4.92,1.45,0,0,0,"B","P",0.12,0,""},
{"RoofEdge","b",0.32,0.23,3.6,-2.99,4.885,1.45,0,0,0,"B","P",0.12,0,""},
{"HeaderEdge","b",0.32,0.24,0.55,-2.99,4.88,-0.345,0,0,0,"B","P",0.12,0,""},
{"RoofEdge","b",0.32,0.23,3.6,2.99,4.885,1.45,0,0,0,"B","P",0.12,0,""},
{"HeaderEdge","b",0.32,0.24,0.55,2.99,4.88,-0.345,0,0,0,"B","P",0.12,0,""},
{"Headliner","b",5.6,0.065,3.5,0,4.8075,1.45,0,0,0,"W","P",0,0,""},
{"RearGlass","b",4.5,0.1,3.0943,0,4.45,4.55,18.316,0,0,"G","G",0.1,0.55,""},
{"RearFrameTop","b",4.6,0.115,0.255,0,4.9125,3.1075,0,0,0,"K","P",0,0,""},
{"RearFrameBot","b",4.6,0.14,0.3,0,3.97,6,0,0,0,"K","P",0,0,""},
{"TrunkDeck","b",5.2,0.14,3.9,0,3.6819,8,6.4188,0,0,"B","P",0.12,0,""},
{"Sail","w",0.95,1.1868,4.0352,-2.62,4.4109,5.0026,0,0,0,"B","P",0.12,0,""},
{"SailEdge","w",0.3,0.7107,4.3658,-3.1,4.1734,5.1679,0,0,0,"B","P",0.12,0,""},
{"Sail","w",0.95,1.1868,4.0352,2.62,4.4109,5.0026,0,0,0,"B","P",0.12,0,""},
{"SailEdge","w",0.3,0.7107,4.3658,3.1,4.1734,5.1679,0,0,0,"B","P",0.12,0,""},
{"BodyCap","w",4,0.0193,0.22,0,3.9719,6.1,0,0,0,"B","P",0.12,0,""},
{"ArchUpCap","w",1.518,0.0193,0.22,-2.759,3.9719,6.1,0,0,0,"B","P",0.12,0,""},
{"ArchSkinCap","w",0.22,0.0193,0.22,-3.628,3.9719,6.1,0,0,0,"B","P",0.12,0,""},
{"ArchUpCap","w",1.518,0.0193,0.22,2.759,3.9719,6.1,0,0,0,"B","P",0.12,0,""},
{"ArchSkinCap","w",0.22,0.0193,0.22,3.628,3.9719,6.1,0,0,0,"B","P",0.12,0,""},
{"BodyCap","w",4,0.0196,0.22,0,3.9544,6.3,0,0,0,"B","P",0.12,0,""},
{"ArchUpCap","w",1.514,0.0196,0.22,-2.757,3.9544,6.3,0,0,0,"B","P",0.12,0,""},
{"ArchSkinCap","w",0.22,0.0196,0.22,-3.624,3.9544,6.3,0,0,0,"B","P",0.12,0,""},
{"ArchUpCap","w",1.514,0.0196,0.22,2.757,3.9544,6.3,0,0,0,"B","P",0.12,0,""},
{"ArchSkinCap","w",0.22,0.0196,0.22,3.624,3.9544,6.3,0,0,0,"B","P",0.12,0,""},
{"BodyCap","w",4,0.02,0.22,0,3.9371,6.5,0,0,0,"B","P",0.12,0,""},
{"ArchUpCap","w",1.51,0.02,0.22,-2.755,3.9371,6.5,0,0,0,"B","P",0.12,0,""},
{"ArchSkinCap","w",0.22,0.02,0.22,-3.62,3.9371,6.5,0,0,0,"B","P",0.12,0,""},
{"ArchUpCap","w",1.51,0.02,0.22,2.755,3.9371,6.5,0,0,0,"B","P",0.12,0,""},
{"ArchSkinCap","w",0.22,0.02,0.22,3.62,3.9371,6.5,0,0,0,"B","P",0.12,0,""},
{"BodyCap","w",4,0.0203,0.22,0,3.919,6.7,0,0,0,"B","P",0.12,0,""},
{"ArchUpCap","w",1.506,0.0203,0.22,-2.753,3.919,6.7,0,0,0,"B","P",0.12,0,""},
{"ArchSkinCap","w",0.22,0.0203,0.22,-3.616,3.919,6.7,0,0,0,"B","P",0.12,0,""},
{"ArchUpCap","w",1.506,0.0203,0.22,2.753,3.919,6.7,0,0,0,"B","P",0.12,0,""},
{"ArchSkinCap","w",0.22,0.0203,0.22,3.616,3.919,6.7,0,0,0,"B","P",0.12,0,""},
{"BodyCap","w",4,0.0206,0.22,0,3.9005,6.9,0,0,0,"B","P",0.12,0,""},
{"ArchUpCap","w",1.502,0.0206,0.22,-2.751,3.9005,6.9,0,0,0,"B","P",0.12,0,""},
{"ArchSkinCap","w",0.22,0.0206,0.22,-3.612,3.9005,6.9,0,0,0,"B","P",0.12,0,""},
{"ArchUpCap","w",1.502,0.0206,0.22,2.751,3.9005,6.9,0,0,0,"B","P",0.12,0,""},
{"ArchSkinCap","w",0.22,0.0206,0.22,3.612,3.9005,6.9,0,0,0,"B","P",0.12,0,""},
{"BodyCap","w",4,0.021,0.22,0,3.8817,7.1,0,0,0,"B","P",0.12,0,""},
{"ArchUpCap","w",1.498,0.021,0.22,-2.749,3.8817,7.1,0,0,0,"B","P",0.12,0,""},
{"ArchSkinCap","w",0.22,0.021,0.22,-3.608,3.8817,7.1,0,0,0,"B","P",0.12,0,""},
{"ArchUpCap","w",1.498,0.021,0.22,2.749,3.8817,7.1,0,0,0,"B","P",0.12,0,""},
{"ArchSkinCap","w",0.22,0.021,0.22,3.608,3.8817,7.1,0,0,0,"B","P",0.12,0,""},
{"BodyCap","w",4,0.0213,0.22,0,3.8626,7.3,0,0,0,"B","P",0.12,0,""},
{"ArchUpCap","w",1.494,0.0213,0.22,-2.747,3.8631,7.3,0,0,0,"B","P",0.12,0,""},
{"ArchSkinCap","w",0.22,0.0213,0.22,-3.604,3.8631,7.3,0,0,0,"B","P",0.12,0,""},
{"ArchUpCap","w",1.494,0.0213,0.22,2.747,3.8631,7.3,0,0,0,"B","P",0.12,0,""},
{"ArchSkinCap","w",0.22,0.0213,0.22,3.604,3.8631,7.3,0,0,0,"B","P",0.12,0,""},
{"BodyCap","w",4,0.0217,0.22,0,3.8435,7.5,0,0,0,"B","P",0.12,0,""},
{"SideCap","w",1.71,0.0217,0.22,-2.855,3.8435,7.5,0,0,0,"B","P",0.12,0,""},
{"SideCap","w",1.71,0.0217,0.22,2.855,3.8435,7.5,0,0,0,"B","P",0.12,0,""},
{"BodyCap","w",4,0.022,0.22,0,3.8237,7.7,0,0,0,"B","P",0.12,0,""},
{"SideCap","w",1.706,0.022,0.22,-2.853,3.8237,7.7,0,0,0,"B","P",0.12,0,""},
{"SideCap","w",1.706,0.022,0.22,2.853,3.8237,7.7,0,0,0,"B","P",0.12,0,""},
{"BodyCap","w",4,0.0223,0.22,0,3.8045,7.9,0,0,0,"B","P",0.12,0,""},
{"SideCap","w",1.702,0.0223,0.22,-2.851,3.8045,7.9,0,0,0,"B","P",0.12,0,""},
{"SideCap","w",1.702,0.0223,0.22,2.851,3.8045,7.9,0,0,0,"B","P",0.12,0,""},
{"BodyCap","w",4,0.0227,0.22,0,3.7836,8.1,0,0,0,"B","P",0.12,0,""},
{"SideCap","w",1.692,0.0227,0.22,-2.846,3.7836,8.1,0,0,0,"B","P",0.12,0,""},
{"SideCap","w",1.692,0.0227,0.22,2.846,3.7836,8.1,0,0,0,"B","P",0.12,0,""},
{"BodyCap","w",4,0.023,0.22,0,3.7632,8.3,0,0,0,"B","P",0.12,0,""},
{"SideCap","w",1.676,0.023,0.22,-2.838,3.7632,8.3,0,0,0,"B","P",0.12,0,""},
{"SideCap","w",1.676,0.023,0.22,2.838,3.7632,8.3,0,0,0,"B","P",0.12,0,""},
{"BodyCap","w",4,0.0233,0.22,0,3.7426,8.5,0,0,0,"B","P",0.12,0,""},
{"SideCap","w",1.66,0.0233,0.22,-2.83,3.7426,8.5,0,0,0,"B","P",0.12,0,""},
{"SideCap","w",1.66,0.0233,0.22,2.83,3.7426,8.5,0,0,0,"B","P",0.12,0,""},
{"BodyCap","w",4,0.0237,0.22,0,3.7205,8.7,0,0,0,"B","P",0.12,0,""},
{"SideCap","w",1.644,0.0237,0.22,-2.822,3.7205,8.7,0,0,0,"B","P",0.12,0,""},
{"SideCap","w",1.644,0.0237,0.22,2.822,3.7205,8.7,0,0,0,"B","P",0.12,0,""},
{"BodyCap","w",4,0.024,0.22,0,3.6992,8.9,0,0,0,"B","P",0.12,0,""},
{"SideCap","w",1.628,0.024,0.22,-2.814,3.6992,8.9,0,0,0,"B","P",0.12,0,""},
{"SideCap","w",1.628,0.024,0.22,2.814,3.6992,8.9,0,0,0,"B","P",0.12,0,""},
{"BodyCap","w",4,0.0244,0.22,0,3.6775,9.1,0,0,0,"B","P",0.12,0,""},
{"SideCap","w",1.612,0.0244,0.22,-2.806,3.6775,9.1,0,0,0,"B","P",0.12,0,""},
{"SideCap","w",1.612,0.0244,0.22,2.806,3.6775,9.1,0,0,0,"B","P",0.12,0,""},
{"BodyCap","w",4,0.0247,0.22,0,3.6554,9.3,0,0,0,"B","P",0.12,0,""},
{"SideCap","w",1.596,0.0247,0.22,-2.798,3.6554,9.3,0,0,0,"B","P",0.12,0,""},
{"SideCap","w",1.596,0.0247,0.22,2.798,3.6554,9.3,0,0,0,"B","P",0.12,0,""},
{"BodyCap","w",4,0.025,0.22,0,3.6326,9.5,0,0,0,"B","P",0.12,0,""},
{"SideCap","w",1.58,0.025,0.22,-2.79,3.6326,9.5,0,0,0,"B","P",0.12,0,""},
{"SideCap","w",1.58,0.025,0.22,2.79,3.6326,9.5,0,0,0,"B","P",0.12,0,""},
{"BodyCap","w",4,0.0254,0.22,0,3.5914,9.7,0,0,0,"B","P",0.12,0,""},
{"SideCap","w",1.508,0.0254,0.22,-2.754,3.5914,9.7,0,0,0,"B","P",0.12,0,""},
{"SideCap","w",1.508,0.0254,0.22,2.754,3.5914,9.7,0,0,0,"B","P",0.12,0,""},
{"BodyCap","w",4,0.0257,0.22,0,3.5303,9.9,0,0,0,"B","P",0.12,0,""},
{"SideCap","w",1.436,0.0257,0.22,-2.718,3.5303,9.9,0,0,0,"B","P",0.12,0,""},
{"SideCap","w",1.436,0.0257,0.22,2.718,3.5303,9.9,0,0,0,"B","P",0.12,0,""},
{"MarkF","b",0.04,0.18,0.4,-3.63,2.9,-9.2,0,0,0,"A","N",0,0,""},
{"MarkR","b",0.04,0.18,0.4,-3.624,2.75,9.2,0,0,0,"R","N",0,0,""},
{"FenderBadge","b",0.04,0.1,0.35,-3.661,3.1,-3.2,0,0,0,"C","M",0.3,0,""},
{"MarkF","b",0.04,0.18,0.4,3.63,2.9,-9.2,0,0,0,"A","N",0,0,""},
{"MarkR","b",0.04,0.18,0.4,3.624,2.75,9.2,0,0,0,"R","N",0,0,""},
{"FenderBadge","b",0.04,0.1,0.35,3.661,3.1,-3.2,0,0,0,"C","M",0.3,0,""},
{"MirrorArm","b",0.7,0.1,0.14,-3.9,3.815,-1.35,0,0,0,"C","M",0.3,0,""},
{"MirrorHead","b",0.28,0.3,0.5,-4.25,3.865,-1.4,0,0,0,"C","M",0.35,0,""},
{"MirrorGlass","b",0.04,0.24,0.42,-4.1,3.865,-1.4,0,0,0,"D","M",0.4,0,""},
{"FrontLip","b",7,0.3,0.3,0,3.3,-9.85,0,0,0,"B","P",0.12,0,""},
{"FrontLipFill","b",6.6,0.4,0.2,0,3.2,-9.7,0,0,0,"B","P",0.12,0,""},
{"GrilleFrameTop","b",7,0.14,0.2,0,3.06,-10.02,0,0,0,"C","M",0.5,0,""},
{"GrilleFrameBot","b",7,0.14,0.2,0,2.11,-10.02,0,0,0,"C","M",0.5,0,""},
{"GrilleFrameEnd","b",0.14,0.95,0.2,-3.46,2.58,-10.02,0,0,0,"C","M",0.5,0,""},
{"GrilleFrameIn","b",0.1,0.95,0.2,-2,2.58,-10.02,0,0,0,"C","M",0.5,0,""},
{"GrilleFrameEnd","b",0.14,0.95,0.2,3.46,2.58,-10.02,0,0,0,"C","M",0.5,0,""},
{"GrilleFrameIn","b",0.1,0.95,0.2,2,2.58,-10.02,0,0,0,"C","M",0.5,0,""},
{"GrilleBack","b",6.8,0.9,0.04,0,2.58,-10.035,0,0,0,"K","P",0,0,""},
{"GrilleMeshH","b",3.9,0.035,0.03,0,2.22,-10.06,0,0,0,"D","M",0.2,0,""},
{"GrilleMeshH","b",3.9,0.035,0.03,0,2.312,-10.06,0,0,0,"D","M",0.2,0,""},
{"GrilleMeshH","b",3.9,0.035,0.03,0,2.405,-10.06,0,0,0,"D","M",0.2,0,""},
{"GrilleMeshH","b",3.9,0.035,0.03,0,2.498,-10.06,0,0,0,"D","M",0.2,0,""},
{"GrilleMeshH","b",3.9,0.06,0.03,0,2.6025,-10.06,0,0,0,"D","M",0.2,0,""},
{"GrilleMeshH","b",3.9,0.035,0.03,0,2.683,-10.06,0,0,0,"D","M",0.2,0,""},
{"GrilleMeshH","b",3.9,0.035,0.03,0,2.775,-10.06,0,0,0,"D","M",0.2,0,""},
{"GrilleMeshH","b",3.9,0.035,0.03,0,2.868,-10.06,0,0,0,"D","M",0.2,0,""},
{"GrilleMeshH","b",3.9,0.035,0.03,0,2.96,-10.06,0,0,0,"D","M",0.2,0,""},
{"GrilleMeshV","b",0.035,0.78,0.03,-0.2,2.58,-10.08,0,0,0,"D","M",0.2,0,""},
{"GrilleMeshV","b",0.035,0.78,0.03,-0.39,2.58,-10.08,0,0,0,"D","M",0.2,0,""},
{"GrilleMeshV","b",0.035,0.78,0.03,-0.58,2.58,-10.08,0,0,0,"D","M",0.2,0,""},
{"GrilleMeshV","b",0.035,0.78,0.03,-0.77,2.58,-10.08,0,0,0,"D","M",0.2,0,""},
{"GrilleMeshV","b",0.035,0.78,0.03,-0.96,2.58,-10.08,0,0,0,"D","M",0.2,0,""},
{"GrilleMeshV","b",0.035,0.78,0.03,-1.15,2.58,-10.08,0,0,0,"D","M",0.2,0,""},
{"GrilleMeshV","b",0.035,0.78,0.03,-1.34,2.58,-10.08,0,0,0,"D","M",0.2,0,""},
{"GrilleMeshV","b",0.035,0.78,0.03,-1.53,2.58,-10.08,0,0,0,"D","M",0.2,0,""},
{"GrilleMeshV","b",0.035,0.78,0.03,-1.72,2.58,-10.08,0,0,0,"D","M",0.2,0,""},
{"GrilleMeshV","b",0.035,0.78,0.03,-1.91,2.58,-10.08,0,0,0,"D","M",0.2,0,""},
{"GrilleMeshV","b",0.035,0.78,0.03,0.2,2.58,-10.08,0,0,0,"D","M",0.2,0,""},
{"GrilleMeshV","b",0.035,0.78,0.03,0.39,2.58,-10.08,0,0,0,"D","M",0.2,0,""},
{"GrilleMeshV","b",0.035,0.78,0.03,0.58,2.58,-10.08,0,0,0,"D","M",0.2,0,""},
{"GrilleMeshV","b",0.035,0.78,0.03,0.77,2.58,-10.08,0,0,0,"D","M",0.2,0,""},
{"GrilleMeshV","b",0.035,0.78,0.03,0.96,2.58,-10.08,0,0,0,"D","M",0.2,0,""},
{"GrilleMeshV","b",0.035,0.78,0.03,1.15,2.58,-10.08,0,0,0,"D","M",0.2,0,""},
{"GrilleMeshV","b",0.035,0.78,0.03,1.34,2.58,-10.08,0,0,0,"D","M",0.2,0,""},
{"GrilleMeshV","b",0.035,0.78,0.03,1.53,2.58,-10.08,0,0,0,"D","M",0.2,0,""},
{"GrilleMeshV","b",0.035,0.78,0.03,1.72,2.58,-10.08,0,0,0,"D","M",0.2,0,""},
{"GrilleMeshV","b",0.035,0.78,0.03,1.91,2.58,-10.08,0,0,0,"D","M",0.2,0,""},
{"GrilleDivider","b",0.2,0.95,0.22,0,2.58,-10.03,0,0,0,"C","M",0.5,0,""},
{"GrilleSplit","b",0.07,0.82,0.14,-1,2.58,-10.05,0,0,0,"C","M",0.6,0,""},
{"GrilleSplit","b",0.07,0.82,0.14,1,2.58,-10.05,0,0,0,"C","M",0.6,0,""},
{"GrilleMid","b",3.9,0.06,0.12,0,2.58,-10.06,0,0,0,"C","M",0.6,0,""},
{"GrilleBadge","b",0.95,0.24,0.04,-1.47,2.31,-10.14,0,0,0,"K","P",0,0,""},
{"Bumper","b",7,0.42,0.425,0,1.72,-9.8325,0,0,0,"C","M",0.5,0,""},
{"BumperTopRoll","b",6.9,0.08,0.515,0,1.95,-9.8175,0,0,0,"C2","M",0.85,0,""},
{"BumperLowRoll","b",6.8,0.07,0.54,0,1.5,-9.805,0,0,0,"C2","M",0.85,0,""},
{"BumperSlot","b",2.7,0.15,0.055,0,1.7,-10.0475,0,0,0,"BK","P",0,0,""},
{"SlotRimTop","b",2.8,0.03,0.04,0,1.795,-10.04,0,0,0,"C2","M",0.9,0,""},
{"SlotRimBot","b",2.8,0.03,0.04,0,1.605,-10.04,0,0,0,"C2","M",0.9,0,""},
{"SlotRimEnd","b",0.03,0.2,0.04,-1.4,1.7,-10.04,0,0,0,"C2","M",0.9,0,""},
{"BumperEnd","b",0.325,0.42,1.3,-3.5125,1.72,-9.2,0,0,0,"C","M",0.5,0,""},
{"BumperEndIn","b",0.325,0.42,0.7,-3.5125,1.72,-8.6,0,0,0,"C","M",0.5,0,""},
{"Valance","b",3,0.55,0.3,-1.8,1.28,-9.7,0,0,0,"K","P",0,0,""},
{"ValanceEnd","b",0.55,0.5,0.8,-3.275,1.305,-9.4,0,0,0,"K","P",0,0,""},
{"SlotRimEnd","b",0.03,0.2,0.04,1.4,1.7,-10.04,0,0,0,"C2","M",0.9,0,""},
{"BumperEnd","b",0.325,0.42,1.3,3.5125,1.72,-9.2,0,0,0,"C","M",0.5,0,""},
{"BumperEndIn","b",0.325,0.42,0.7,3.5125,1.72,-8.6,0,0,0,"C","M",0.5,0,""},
{"Valance","b",3,0.55,0.3,1.8,1.28,-9.7,0,0,0,"K","P",0,0,""},
{"ValanceEnd","b",0.55,0.5,0.8,3.275,1.305,-9.4,0,0,0,"K","P",0,0,""},
{"ValanceCenter","b",1.6,0.55,0.3,0,1.28,-9.7,0,0,0,"K","P",0,0,""},
{"HeadBezel","c",0.1,0.68,0.68,-2.34,2.62,-10.1,0,90,0,"C","M",0.6,0,""},
{"HeadCup","c",0.04,0.6,0.6,-2.34,2.62,-10.17,0,90,0,"K","P",0,0,""},
{"HeadReflector","c",0.04,0.52,0.52,-2.34,2.62,-10.21,0,90,0,"C2","M",0.95,0,""},
{"HeadReflectorStep","c",0.04,0.36,0.36,-2.34,2.62,-10.25,0,90,0,"S","M",0.9,0,""},
{"HeadBulb","c",0.04,0.18,0.18,-2.34,2.62,-10.29,0,90,0,"WB","P",0,0,""},
{"HeadLens","c",0.02,0.56,0.56,-2.34,2.62,-10.31,0,90,0,"H","G",0.2,0.7,"lens"},
{"HeadBezel","c",0.1,0.68,0.68,-3.05,2.62,-10.1,0,90,0,"C","M",0.6,0,""},
{"HeadCup","c",0.04,0.6,0.6,-3.05,2.62,-10.17,0,90,0,"K","P",0,0,""},
{"HeadReflector","c",0.04,0.52,0.52,-3.05,2.62,-10.21,0,90,0,"C2","M",0.95,0,""},
{"HeadReflectorStep","c",0.04,0.36,0.36,-3.05,2.62,-10.25,0,90,0,"S","M",0.9,0,""},
{"HeadBulb","c",0.04,0.18,0.18,-3.05,2.62,-10.29,0,90,0,"WB","P",0,0,""},
{"HeadLens","c",0.02,0.56,0.56,-3.05,2.62,-10.31,0,90,0,"H","G",0.2,0.7,"lens2"},
{"HeadBezel","c",0.1,0.68,0.68,2.34,2.62,-10.1,0,90,0,"C","M",0.6,0,""},
{"HeadCup","c",0.04,0.6,0.6,2.34,2.62,-10.17,0,90,0,"K","P",0,0,""},
{"HeadReflector","c",0.04,0.52,0.52,2.34,2.62,-10.21,0,90,0,"C2","M",0.95,0,""},
{"HeadReflectorStep","c",0.04,0.36,0.36,2.34,2.62,-10.25,0,90,0,"S","M",0.9,0,""},
{"HeadBulb","c",0.04,0.18,0.18,2.34,2.62,-10.29,0,90,0,"WB","P",0,0,""},
{"HeadLens","c",0.02,0.56,0.56,2.34,2.62,-10.31,0,90,0,"H","G",0.2,0.7,"lens"},
{"HeadBezel","c",0.1,0.68,0.68,3.05,2.62,-10.1,0,90,0,"C","M",0.6,0,""},
{"HeadCup","c",0.04,0.6,0.6,3.05,2.62,-10.17,0,90,0,"K","P",0,0,""},
{"HeadReflector","c",0.04,0.52,0.52,3.05,2.62,-10.21,0,90,0,"C2","M",0.95,0,""},
{"HeadReflectorStep","c",0.04,0.36,0.36,3.05,2.62,-10.25,0,90,0,"S","M",0.9,0,""},
{"HeadBulb","c",0.04,0.18,0.18,3.05,2.62,-10.29,0,90,0,"WB","P",0,0,""},
{"HeadLens","c",0.02,0.56,0.56,3.05,2.62,-10.31,0,90,0,"H","G",0.2,0.7,"lens2"},
{"AmberRing","c",0.24,0.46,0.46,-3,1.2,-9.97,0,90,0,"C","M",0.6,0,""},
{"AmberLamp","c",0.04,0.36,0.36,-3,1.2,-10.11,0,90,0,"A","N",0,0,""},
{"AmberRing","c",0.24,0.46,0.46,3,1.2,-9.97,0,90,0,"C","M",0.6,0,""},
{"AmberLamp","c",0.04,0.36,0.36,3,1.2,-10.11,0,90,0,"A","N",0,0,""},
{"HoodBulge","b",3,0.12,2,0,3.525,-8.1,-3.313,0,0,"B","P",0.12,0,""},
{"HoodEdge","b",0.1,0.06,2,-1.55,3.585,-8.1,-3.313,0,0,"B","P",0.12,0,""},
{"HoodEdge","b",0.1,0.06,2,1.55,3.585,-8.1,-3.313,0,0,"B","P",0.12,0,""},
{"BayFloor","b",5.84,0.1,3.4,0,1.95,-5.3,0,0,0,"K","P",0,0,""},
{"BayRear","b",5.84,1.7,0.06,0,2.75,-3.64,0,0,0,"K","P",0,0,""},
{"BlowerBase","b",1.5,0.2,2.4,0,3.29,-5.3,0,0,0,"C","M",0.7,0,"blower"},
{"BlowerCase","b",1.35,0.65,2.3,0,3.71,-5.3,0,0,0,"C","M",0.75,0,"blower"},
{"BlowerTopPlate","b",1.45,0.08,2.4,0,4.07,-5.3,0,0,0,"C","M",0.75,0,"blower"},
{"BlowerRib","b",0.06,0.58,0.1,-0.7,3.71,-6.2,0,0,0,"C","M",0.8,0,"blower"},
{"BlowerRib","b",0.06,0.58,0.1,-0.7,3.71,-5.95,0,0,0,"C","M",0.8,0,"blower"},
{"BlowerRib","b",0.06,0.58,0.1,-0.7,3.71,-5.7,0,0,0,"C","M",0.8,0,"blower"},
{"BlowerRib","b",0.06,0.58,0.1,-0.7,3.71,-5.45,0,0,0,"C","M",0.8,0,"blower"},
{"BlowerRib","b",0.06,0.58,0.1,-0.7,3.71,-5.2,0,0,0,"C","M",0.8,0,"blower"},
{"BlowerRib","b",0.06,0.58,0.1,-0.7,3.71,-4.95,0,0,0,"C","M",0.8,0,"blower"},
{"BlowerRib","b",0.06,0.58,0.1,-0.7,3.71,-4.7,0,0,0,"C","M",0.8,0,"blower"},
{"BlowerRib","b",0.06,0.58,0.1,-0.7,3.71,-4.45,0,0,0,"C","M",0.8,0,"blower"},
{"BlowerRib","b",0.06,0.58,0.1,-0.7,3.71,-4.2,0,0,0,"C","M",0.8,0,"blower"},
{"CaseBolt","c",0.06,0.1,0.1,-0.72,3.95,-6.1,0,0,0,"C","M",0.8,0,"blower"},
{"CaseBolt","c",0.06,0.1,0.1,-0.72,3.95,-5.6,0,0,0,"C","M",0.8,0,"blower"},
{"CaseBolt","c",0.06,0.1,0.1,-0.72,3.95,-5.1,0,0,0,"C","M",0.8,0,"blower"},
{"CaseBolt","c",0.06,0.1,0.1,-0.72,3.95,-4.6,0,0,0,"C","M",0.8,0,"blower"},
{"CaseBolt","c",0.06,0.1,0.1,-0.72,3.95,-4.1,0,0,0,"C","M",0.8,0,"blower"},
{"BlowerRib","b",0.06,0.58,0.1,0.7,3.71,-6.2,0,0,0,"C","M",0.8,0,"blower"},
{"BlowerRib","b",0.06,0.58,0.1,0.7,3.71,-5.95,0,0,0,"C","M",0.8,0,"blower"},
{"BlowerRib","b",0.06,0.58,0.1,0.7,3.71,-5.7,0,0,0,"C","M",0.8,0,"blower"},
{"BlowerRib","b",0.06,0.58,0.1,0.7,3.71,-5.45,0,0,0,"C","M",0.8,0,"blower"},
{"BlowerRib","b",0.06,0.58,0.1,0.7,3.71,-5.2,0,0,0,"C","M",0.8,0,"blower"},
{"BlowerRib","b",0.06,0.58,0.1,0.7,3.71,-4.95,0,0,0,"C","M",0.8,0,"blower"},
{"BlowerRib","b",0.06,0.58,0.1,0.7,3.71,-4.7,0,0,0,"C","M",0.8,0,"blower"},
{"BlowerRib","b",0.06,0.58,0.1,0.7,3.71,-4.45,0,0,0,"C","M",0.8,0,"blower"},
{"BlowerRib","b",0.06,0.58,0.1,0.7,3.71,-4.2,0,0,0,"C","M",0.8,0,"blower"},
{"CaseBolt","c",0.06,0.1,0.1,0.72,3.95,-6.1,0,0,0,"C","M",0.8,0,"blower"},
{"CaseBolt","c",0.06,0.1,0.1,0.72,3.95,-5.6,0,0,0,"C","M",0.8,0,"blower"},
{"CaseBolt","c",0.06,0.1,0.1,0.72,3.95,-5.1,0,0,0,"C","M",0.8,0,"blower"},
{"CaseBolt","c",0.06,0.1,0.1,0.72,3.95,-4.6,0,0,0,"C","M",0.8,0,"blower"},
{"CaseBolt","c",0.06,0.1,0.1,0.72,3.95,-4.1,0,0,0,"C","M",0.8,0,"blower"},
{"EndPlate","b",1.45,0.7,0.12,0,3.71,-4.03,0,0,0,"C","M",0.8,0,"blower"},
{"ChainLink","b",0.167,0.06,0.14,0.58,0,0,0,0,90,"D","M",0.6,0,"spin1"},
{"ChainLink","b",0.167,0.066,0.15,0.5602,0.1501,0,0,0,105,"K","P",0,0,"spin1"},
{"ChainLink","b",0.167,0.06,0.14,0.5023,0.29,0,0,0,120,"D","M",0.6,0,"spin1"},
{"ChainLink","b",0.167,0.066,0.15,0.4101,0.4101,0,0,0,135,"K","P",0,0,"spin1"},
{"ChainLink","b",0.167,0.06,0.14,0.29,0.5023,0,0,0,150,"D","M",0.6,0,"spin1"},
{"ChainLink","b",0.167,0.066,0.15,0.1501,0.5602,0,0,0,165,"K","P",0,0,"spin1"},
{"ChainLink","b",0.167,0.06,0.14,0,0.58,0,0,0,180,"D","M",0.6,0,"spin1"},
{"ChainLink","b",0.167,0.066,0.15,-0.1501,0.5602,0,0,0,195,"K","P",0,0,"spin1"},
{"ChainLink","b",0.167,0.06,0.14,-0.29,0.5023,0,0,0,210,"D","M",0.6,0,"spin1"},
{"ChainLink","b",0.167,0.066,0.15,-0.4101,0.4101,0,0,0,225,"K","P",0,0,"spin1"},
{"ChainLink","b",0.167,0.06,0.14,-0.5023,0.29,0,0,0,240,"D","M",0.6,0,"spin1"},
{"ChainLink","b",0.167,0.066,0.15,-0.5602,0.1501,0,0,0,255,"K","P",0,0,"spin1"},
{"ChainLink","b",0.167,0.06,0.14,-0.58,0,0,0,0,270,"D","M",0.6,0,"spin1"},
{"ChainLink","b",0.167,0.066,0.15,-0.5602,-0.1501,0,0,0,285,"K","P",0,0,"spin1"},
{"ChainLink","b",0.167,0.06,0.14,-0.5023,-0.29,0,0,0,300,"D","M",0.6,0,"spin1"},
{"ChainLink","b",0.167,0.066,0.15,-0.4101,-0.4101,0,0,0,315,"K","P",0,0,"spin1"},
{"ChainLink","b",0.167,0.06,0.14,-0.29,-0.5023,0,0,0,330,"D","M",0.6,0,"spin1"},
{"ChainLink","b",0.167,0.066,0.15,-0.1501,-0.5602,0,0,0,345,"K","P",0,0,"spin1"},
{"ChainLink","b",0.167,0.06,0.14,-0,-0.58,0,0,0,360,"D","M",0.6,0,"spin1"},
{"ChainLink","b",0.167,0.066,0.15,0.1501,-0.5602,0,0,0,375,"K","P",0,0,"spin1"},
{"ChainLink","b",0.167,0.06,0.14,0.29,-0.5023,0,0,0,390,"D","M",0.6,0,"spin1"},
{"ChainLink","b",0.167,0.066,0.15,0.4101,-0.4101,0,0,0,405,"K","P",0,0,"spin1"},
{"ChainLink","b",0.167,0.06,0.14,0.5023,-0.29,0,0,0,420,"D","M",0.6,0,"spin1"},
{"ChainLink","b",0.167,0.066,0.15,0.5602,-0.1501,0,0,0,435,"K","P",0,0,"spin1"},
{"ChainLink","b",0.1728,0.06,0.14,0.45,0,0,0,0,90,"D","M",0.6,0,"spin2"},
{"ChainLink","b",0.1728,0.066,0.15,0.4229,0.1539,0,0,0,110,"K","P",0,0,"spin2"},
{"ChainLink","b",0.1728,0.06,0.14,0.3447,0.2893,0,0,0,130,"D","M",0.6,0,"spin2"},
{"ChainLink","b",0.1728,0.066,0.15,0.225,0.3897,0,0,0,150,"K","P",0,0,"spin2"},
{"ChainLink","b",0.1728,0.06,0.14,0.0781,0.4432,0,0,0,170,"D","M",0.6,0,"spin2"},
{"ChainLink","b",0.1728,0.066,0.15,-0.0781,0.4432,0,0,0,190,"K","P",0,0,"spin2"},
{"ChainLink","b",0.1728,0.06,0.14,-0.225,0.3897,0,0,0,210,"D","M",0.6,0,"spin2"},
{"ChainLink","b",0.1728,0.066,0.15,-0.3447,0.2893,0,0,0,230,"K","P",0,0,"spin2"},
{"ChainLink","b",0.1728,0.06,0.14,-0.4229,0.1539,0,0,0,250,"D","M",0.6,0,"spin2"},
{"ChainLink","b",0.1728,0.066,0.15,-0.45,0,0,0,0,270,"K","P",0,0,"spin2"},
{"ChainLink","b",0.1728,0.06,0.14,-0.4229,-0.1539,0,0,0,290,"D","M",0.6,0,"spin2"},
{"ChainLink","b",0.1728,0.066,0.15,-0.3447,-0.2893,0,0,0,310,"K","P",0,0,"spin2"},
{"ChainLink","b",0.1728,0.06,0.14,-0.225,-0.3897,0,0,0,330,"D","M",0.6,0,"spin2"},
{"ChainLink","b",0.1728,0.066,0.15,-0.0781,-0.4432,0,0,0,350,"K","P",0,0,"spin2"},
{"ChainLink","b",0.1728,0.06,0.14,0.0781,-0.4432,0,0,0,370,"D","M",0.6,0,"spin2"},
{"ChainLink","b",0.1728,0.066,0.15,0.225,-0.3897,0,0,0,390,"K","P",0,0,"spin2"},
{"ChainLink","b",0.1728,0.06,0.14,0.3447,-0.2893,0,0,0,410,"D","M",0.6,0,"spin2"},
{"ChainLink","b",0.1728,0.066,0.15,0.4229,-0.1539,0,0,0,430,"K","P",0,0,"spin2"},
{"ChainL0","b",0.07,0.1339,0.14,-0.4542,2.4529,-6.7,0,0,7.4696,"D","M",0.6,0,"chainL"},
{"ChainL1","b",0.076,0.1339,0.15,-0.4703,2.5758,-6.7,0,0,7.4696,"K","P",0,0,"chainL"},
{"ChainL2","b",0.07,0.1339,0.14,-0.4865,2.6987,-6.7,0,0,7.4696,"D","M",0.6,0,"chainL"},
{"ChainL3","b",0.076,0.1339,0.15,-0.5026,2.8216,-6.7,0,0,7.4696,"K","P",0,0,"chainL"},
{"ChainL4","b",0.07,0.1339,0.14,-0.5187,2.9445,-6.7,0,0,7.4696,"D","M",0.6,0,"chainL"},
{"ChainL5","b",0.076,0.1339,0.15,-0.5348,3.0674,-6.7,0,0,7.4696,"K","P",0,0,"chainL"},
{"ChainL6","b",0.07,0.1339,0.14,-0.5509,3.1903,-6.7,0,0,7.4696,"D","M",0.6,0,"chainL"},
{"ChainL7","b",0.076,0.1339,0.15,-0.567,3.3132,-6.7,0,0,7.4696,"K","P",0,0,"chainL"},
{"ChainR0","b",0.07,0.1339,0.14,0.4542,2.4529,-6.7,0,0,-7.4696,"D","M",0.6,0,"chainR"},
{"ChainR1","b",0.076,0.1339,0.15,0.4703,2.5758,-6.7,0,0,-7.4696,"K","P",0,0,"chainR"},
{"ChainR2","b",0.07,0.1339,0.14,0.4865,2.6987,-6.7,0,0,-7.4696,"D","M",0.6,0,"chainR"},
{"ChainR3","b",0.076,0.1339,0.15,0.5026,2.8216,-6.7,0,0,-7.4696,"K","P",0,0,"chainR"},
{"ChainR4","b",0.07,0.1339,0.14,0.5187,2.9445,-6.7,0,0,-7.4696,"D","M",0.6,0,"chainR"},
{"ChainR5","b",0.076,0.1339,0.15,0.5348,3.0674,-6.7,0,0,-7.4696,"K","P",0,0,"chainR"},
{"ChainR6","b",0.07,0.1339,0.14,0.5509,3.1903,-6.7,0,0,-7.4696,"D","M",0.6,0,"chainR"},
{"ChainR7","b",0.076,0.1339,0.15,0.567,3.3132,-6.7,0,0,-7.4696,"K","P",0,0,"chainR"},
{"HatNeck","b",1.5,0.2,1.3,0,4.15,-5.1,0,0,0,"C","M",0.8,0,"blower"},
{"HatShoulder","b",1.9,0.08,1.46,0,4.12,-5.8,0,0,0,"C","M",0.95,0,"blower"},
{"Hat","b",1.8,0.55,1.5,0,4.33,-5.8,0,0,0,"C","M",0.97,0,"blower"},
{"HatLid","b",1.9,0.07,1.6,0,4.63,-5.8,0,0,0,"C","M",0.98,0,"blower"},
{"HatLidInset","b",1.5,0.03,1.15,0,4.665,-5.8,0,0,0,"C","M",1,0,"blower"},
{"HatRidge","b",0.06,0.04,1.05,0,4.69,-5.8,0,0,0,"C","M",1,0,"blower"},
{"HatRidge","b",0.05,0.03,0.95,-0.58,4.685,-5.8,0,0,0,"C","M",1,0,"blower"},
{"HatRidge","b",0.05,0.03,0.95,0.58,4.685,-5.8,0,0,0,"C","M",1,0,"blower"},
{"HatFrontLip","b",1.95,0.1,0.12,0,4.64,-6.6,0,0,0,"C","M",1,0,"blower"},
{"HatLatch","b",0.05,0.3,0.7,-0.92,4.33,-5.8,0,0,0,"C","M",1,0,"blower"},
{"HatLatchBolt","c",0.04,0.09,0.09,-0.95,4.33,-6,0,0,0,"D","M",0.6,0,"blower"},
{"HatLatchBolt","c",0.04,0.09,0.09,-0.95,4.33,-5.6,0,0,0,"D","M",0.6,0,"blower"},
{"HatRivet","c",0.05,0.09,0.09,-0.86,4.18,-6.575,0,90,0,"C","M",1,0,"blower"},
{"HatRivet","c",0.05,0.09,0.09,-0.86,4.33,-6.575,0,90,0,"C","M",1,0,"blower"},
{"HatRivet","c",0.05,0.09,0.09,-0.86,4.48,-6.575,0,90,0,"C","M",1,0,"blower"},
{"HatLatch","b",0.05,0.3,0.7,0.92,4.33,-5.8,0,0,0,"C","M",1,0,"blower"},
{"HatLatchBolt","c",0.04,0.09,0.09,0.95,4.33,-6,0,0,0,"D","M",0.6,0,"blower"},
{"HatLatchBolt","c",0.04,0.09,0.09,0.95,4.33,-5.6,0,0,0,"D","M",0.6,0,"blower"},
{"HatRivet","c",0.05,0.09,0.09,0.86,4.18,-6.575,0,90,0,"C","M",1,0,"blower"},
{"HatRivet","c",0.05,0.09,0.09,0.86,4.33,-6.575,0,90,0,"C","M",1,0,"blower"},
{"HatRivet","c",0.05,0.09,0.09,0.86,4.48,-6.575,0,90,0,"C","M",1,0,"blower"},
{"LidRivet","c",0.04,0.1,0.1,-0.8,4.685,-6.3,0,0,90,"C","M",1,0,"blower"},
{"LidRivet","c",0.04,0.1,0.1,-0.8,4.685,-5.8,0,0,90,"C","M",1,0,"blower"},
{"LidRivet","c",0.04,0.1,0.1,-0.8,4.685,-5.3,0,0,90,"C","M",1,0,"blower"},
{"LidRivet","c",0.04,0.1,0.1,0.8,4.685,-6.3,0,0,90,"C","M",1,0,"blower"},
{"LidRivet","c",0.04,0.1,0.1,0.8,4.685,-5.8,0,0,90,"C","M",1,0,"blower"},
{"LidRivet","c",0.04,0.1,0.1,0.8,4.685,-5.3,0,0,90,"C","M",1,0,"blower"},
{"HatRing","c",0.09,0.46,0.46,-0.58,4.33,-6.58,0,90,0,"C","M",1,0,"blower"},
{"HatHole","c",0.05,0.37,0.37,-0.58,4.33,-6.615,0,90,0,"K","P",0,0,"blower"},
{"HatGlow","c",0.05,0.31,0.31,-0.58,4.33,-6.625,0,90,0,"R","N",0,0,"glow"},
{"HatHoleIn","c",0.05,0.24,0.24,-0.58,4.33,-6.635,0,90,0,"K","P",0,0,"blower"},
{"FanHub","c",0.05,0.07,0.07,0,0,-0.01,0,90,0,"C","M",1,0,"spin5"},
{"FanBlade","b",0.2,0.04,0.02,0,0,0,0,0,0,"C","M",1,0,"spin5"},
{"FanBlade","b",0.2,0.04,0.024,0,0,0,0,0,45,"C","M",1,0,"spin5"},
{"FanBlade","b",0.2,0.04,0.028,0,0,0,0,0,90,"C","M",1,0,"spin5"},
{"FanBlade","b",0.2,0.04,0.032,0,0,0,0,0,135,"C","M",1,0,"spin5"},
{"HatRing","c",0.09,0.46,0.46,0,4.33,-6.58,0,90,0,"C","M",1,0,"blower"},
{"HatHole","c",0.05,0.37,0.37,0,4.33,-6.615,0,90,0,"K","P",0,0,"blower"},
{"HatGlow","c",0.05,0.31,0.31,0,4.33,-6.625,0,90,0,"R","N",0,0,"glow"},
{"HatHoleIn","c",0.05,0.24,0.24,0,4.33,-6.635,0,90,0,"K","P",0,0,"blower"},
{"FanHub","c",0.05,0.07,0.07,0,0,-0.01,0,90,0,"C","M",1,0,"spin6"},
{"FanBlade","b",0.2,0.04,0.02,0,0,0,0,0,0,"C","M",1,0,"spin6"},
{"FanBlade","b",0.2,0.04,0.024,0,0,0,0,0,45,"C","M",1,0,"spin6"},
{"FanBlade","b",0.2,0.04,0.028,0,0,0,0,0,90,"C","M",1,0,"spin6"},
{"FanBlade","b",0.2,0.04,0.032,0,0,0,0,0,135,"C","M",1,0,"spin6"},
{"HatRing","c",0.09,0.46,0.46,0.58,4.33,-6.58,0,90,0,"C","M",1,0,"blower"},
{"HatHole","c",0.05,0.37,0.37,0.58,4.33,-6.615,0,90,0,"K","P",0,0,"blower"},
{"HatGlow","c",0.05,0.31,0.31,0.58,4.33,-6.625,0,90,0,"R","N",0,0,"glow"},
{"HatHoleIn","c",0.05,0.24,0.24,0.58,4.33,-6.635,0,90,0,"K","P",0,0,"blower"},
{"FanHub","c",0.05,0.07,0.07,0,0,-0.01,0,90,0,"C","M",1,0,"spin7"},
{"FanBlade","b",0.2,0.04,0.02,0,0,0,0,0,0,"C","M",1,0,"spin7"},
{"FanBlade","b",0.2,0.04,0.024,0,0,0,0,0,45,"C","M",1,0,"spin7"},
{"FanBlade","b",0.2,0.04,0.028,0,0,0,0,0,90,"C","M",1,0,"spin7"},
{"FanBlade","b",0.2,0.04,0.032,0,0,0,0,0,135,"C","M",1,0,"spin7"},
{"PulleyDisc","c",0.16,1.1,1.1,0,0,0,0,90,0,"C","M",0.85,0,"spin1"},
{"PulleyFace","c",0.06,0.9,0.9,0,0,-0.1,0,90,0,"D","M",0.5,0,"spin1"},
{"PulleyHub","c",0.1,0.44,0.44,0,0,-0.15,0,90,0,"C","M",0.9,0,"spin1"},
{"PulleyBolt","c",0.1,0.1,0.1,0.303,0,-0.18,0,90,0,"K","M",0.2,0,"spin1"},
{"PulleySpoke","b",0.08,0.14,0.2,0.193,0,-0.14,0,0,0,"C","M",0.8,0,"spin1"},
{"PulleyBolt","c",0.1,0.1,0.1,0.151,0.262,-0.18,0,90,0,"K","M",0.2,0,"spin1"},
{"PulleySpoke","b",0.08,0.14,0.2,0.096,0.167,-0.14,0,0,60,"C","M",0.8,0,"spin1"},
{"PulleyBolt","c",0.1,0.1,0.1,-0.151,0.262,-0.18,0,90,0,"K","M",0.2,0,"spin1"},
{"PulleySpoke","b",0.08,0.14,0.2,-0.096,0.167,-0.14,0,0,120,"C","M",0.8,0,"spin1"},
{"PulleyBolt","c",0.1,0.1,0.1,-0.303,0,-0.18,0,90,0,"K","M",0.2,0,"spin1"},
{"PulleySpoke","b",0.08,0.14,0.2,-0.193,0,-0.14,0,0,180,"C","M",0.8,0,"spin1"},
{"PulleyBolt","c",0.1,0.1,0.1,-0.151,-0.262,-0.18,0,90,0,"K","M",0.2,0,"spin1"},
{"PulleySpoke","b",0.08,0.14,0.2,-0.096,-0.167,-0.14,0,0,240,"C","M",0.8,0,"spin1"},
{"PulleyBolt","c",0.1,0.1,0.1,0.151,-0.262,-0.18,0,90,0,"K","M",0.2,0,"spin1"},
{"PulleySpoke","b",0.08,0.14,0.2,0.096,-0.167,-0.14,0,0,300,"C","M",0.8,0,"spin1"},
{"PulleyDisc","c",0.16,0.84,0.84,0,0,0,0,90,0,"C","M",0.85,0,"spin2"},
{"PulleyFace","c",0.06,0.64,0.64,0,0,-0.1,0,90,0,"D","M",0.5,0,"spin2"},
{"PulleyHub","c",0.1,0.336,0.336,0,0,-0.15,0,90,0,"C","M",0.9,0,"spin2"},
{"PulleyBolt","c",0.1,0.1,0.1,0.231,0,-0.18,0,90,0,"K","M",0.2,0,"spin2"},
{"PulleySpoke","b",0.08,0.14,0.2,0.147,0,-0.14,0,0,0,"C","M",0.8,0,"spin2"},
{"PulleyBolt","c",0.1,0.1,0.1,0,0.231,-0.18,0,90,0,"K","M",0.2,0,"spin2"},
{"PulleySpoke","b",0.08,0.14,0.2,0,0.147,-0.14,0,0,90,"C","M",0.8,0,"spin2"},
{"PulleyBolt","c",0.1,0.1,0.1,-0.231,0,-0.18,0,90,0,"K","M",0.2,0,"spin2"},
{"PulleySpoke","b",0.08,0.14,0.2,-0.147,0,-0.14,0,0,180,"C","M",0.8,0,"spin2"},
{"PulleyBolt","c",0.1,0.1,0.1,0,-0.231,-0.18,0,90,0,"K","M",0.2,0,"spin2"},
{"PulleySpoke","b",0.08,0.14,0.2,0,-0.147,-0.14,0,0,270,"C","M",0.8,0,"spin2"},
{"PulleyDisc","c",0.16,0.6,0.6,0,0,0,0,90,0,"C","M",0.85,0,"spin3"},
{"PulleyFace","c",0.06,0.4,0.4,0,0,-0.1,0,90,0,"D","M",0.5,0,"spin3"},
{"PulleyHub","c",0.1,0.24,0.24,0,0,-0.15,0,90,0,"C","M",0.9,0,"spin3"},
{"PulleyBolt","c",0.1,0.1,0.1,0.165,0,-0.18,0,90,0,"K","M",0.2,0,"spin3"},
{"PulleySpoke","b",0.08,0.14,0.2,0.105,0,-0.14,0,0,0,"C","M",0.8,0,"spin3"},
{"PulleyBolt","c",0.1,0.1,0.1,-0.082,0.143,-0.18,0,90,0,"K","M",0.2,0,"spin3"},
{"PulleySpoke","b",0.08,0.14,0.2,-0.052,0.091,-0.14,0,0,120,"C","M",0.8,0,"spin3"},
{"PulleyBolt","c",0.1,0.1,0.1,-0.083,-0.143,-0.18,0,90,0,"K","M",0.2,0,"spin3"},
{"PulleySpoke","b",0.08,0.14,0.2,-0.053,-0.091,-0.14,0,0,240,"C","M",0.8,0,"spin3"},
{"PulleyDisc","c",0.16,0.6,0.6,0,0,0,0,90,0,"C","M",0.85,0,"spin4"},
{"PulleyFace","c",0.06,0.4,0.4,0,0,-0.1,0,90,0,"D","M",0.5,0,"spin4"},
{"PulleyHub","c",0.1,0.24,0.24,0,0,-0.15,0,90,0,"C","M",0.9,0,"spin4"},
{"PulleyBolt","c",0.1,0.1,0.1,0.165,0,-0.18,0,90,0,"K","M",0.2,0,"spin4"},
{"PulleySpoke","b",0.08,0.14,0.2,0.105,0,-0.14,0,0,0,"C","M",0.8,0,"spin4"},
{"PulleyBolt","c",0.1,0.1,0.1,-0.082,0.143,-0.18,0,90,0,"K","M",0.2,0,"spin4"},
{"PulleySpoke","b",0.08,0.14,0.2,-0.052,0.091,-0.14,0,0,120,"C","M",0.8,0,"spin4"},
{"PulleyBolt","c",0.1,0.1,0.1,-0.083,-0.143,-0.18,0,90,0,"K","M",0.2,0,"spin4"},
{"PulleySpoke","b",0.08,0.14,0.2,-0.053,-0.091,-0.14,0,0,240,"C","M",0.8,0,"spin4"},
{"RearPanel","b",7,1.3,0.3,0,2.6,9.8,0,0,0,"B","P",0.12,0,""},
{"RearPanelFill","b",6.8,1.5,0.3,0,2.5,9.6,0,0,0,"B","P",0.12,0,""},
{"TailPanel","b",6.8,1,0.04,0,2.9,10.025,0,0,0,"K","P",0,0,""},
{"TailFrameTop","b",6.92,0.07,0.1,0,3.435,10.055,0,0,0,"C","M",0.55,0,""},
{"TailFrameTop2","b",6.6,0.02,0.06,0,3.34,10.075,0,0,0,"C2","M",0.8,0,""},
{"TailFrameBot","b",6.92,0.07,0.1,0,2.365,10.055,0,0,0,"C","M",0.55,0,""},
{"TailFrameEnd","b",0.08,1.07,0.125,-3.42,2.9,10.0425,0,0,0,"C","M",0.55,0,""},
{"TailLens","b",2.33,0.32,0.04,-1.835,2.84,10.065,0,0,0,"L","N",0,0,"tail"},
{"TailLensEdge","b",2.37,0.022,0.045,-1.835,3.01,10.09,0,0,0,"C2","M",0.8,0,""},
{"TailLensEdge","b",2.37,0.022,0.045,-1.835,2.67,10.09,0,0,0,"C2","M",0.8,0,""},
{"TailLensEdge","b",0.022,0.36,0.045,-0.665,2.84,10.09,0,0,0,"C2","M",0.8,0,""},
{"TailLensEdge","b",0.022,0.36,0.045,-3.005,2.84,10.09,0,0,0,"C2","M",0.8,0,""},
{"TailRib","b",2.2,0.014,0.045,-1.835,2.84,10.09,0,0,0,"C2","M",0.7,0,""},
{"TailRib","b",0.014,0.3,0.045,-1.45,2.84,10.09,0,0,0,"C2","M",0.7,0,""},
{"TailRib","b",0.014,0.3,0.045,-2.22,2.84,10.09,0,0,0,"C2","M",0.7,0,""},
{"TailLensLow","b",2,0.05,0.04,-1.3,2.55,10.065,0,0,0,"L","N",0,0,"tail"},
{"TailFrameEnd","b",0.08,1.07,0.125,3.42,2.9,10.0425,0,0,0,"C","M",0.55,0,""},
{"TailLens","b",2.33,0.32,0.04,1.835,2.84,10.065,0,0,0,"L","N",0,0,"tail"},
{"TailLensEdge","b",2.37,0.022,0.045,1.835,3.01,10.09,0,0,0,"C2","M",0.8,0,""},
{"TailLensEdge","b",2.37,0.022,0.045,1.835,2.67,10.09,0,0,0,"C2","M",0.8,0,""},
{"TailLensEdge","b",0.022,0.36,0.045,0.665,2.84,10.09,0,0,0,"C2","M",0.8,0,""},
{"TailLensEdge","b",0.022,0.36,0.045,3.005,2.84,10.09,0,0,0,"C2","M",0.8,0,""},
{"TailRib","b",2.2,0.014,0.045,1.835,2.84,10.09,0,0,0,"C2","M",0.7,0,""},
{"TailRib","b",0.014,0.3,0.045,1.45,2.84,10.09,0,0,0,"C2","M",0.7,0,""},
{"TailRib","b",0.014,0.3,0.045,2.22,2.84,10.09,0,0,0,"C2","M",0.7,0,""},
{"TailLensLow","b",2,0.05,0.04,1.3,2.55,10.065,0,0,0,"L","N",0,0,"tail"},
{"TailLensLow","b",0.6,0.05,0.04,0,2.55,10.065,0,0,0,"L","N",0,0,"tail"},
{"TailLowTrim","b",4.7,0.016,0.1,0,2.495,10.03,0,0,0,"C2","M",0.8,0,""},
{"TrunkKnob","c",0.04,0.12,0.12,0,3.17,10.06,0,90,0,"C2","M",0.8,0,""},
{"RevLamp","b",0.45,0.12,0.05,-2.75,1.25,9.9,0,0,0,"D","P",0,0,"rev"},
{"RevLamp","b",0.45,0.12,0.05,2.75,1.25,9.9,0,0,0,"D","P",0,0,"rev"},
{"RBumper","b",7.05,0.45,0.36,0,1.9,9.94,0,0,0,"C","M",0.5,0,""},
{"RBumperTopRoll","b",6.9,0.07,0.42,0,2.15,9.95,0,0,0,"C2","M",0.85,0,""},
{"RBumperLowRoll","b",6.8,0.06,0.42,0,1.65,9.95,0,0,0,"C2","M",0.85,0,""},
{"RBumperBulge","b",2.5,0.45,0.08,0,1.9,10.16,0,0,0,"C","M",0.6,0,""},
{"RBumperRecess","b",2.1,0.14,0.03,0,1.9,10.215,0,0,0,"S","M",0.35,0,""},
{"RBumperEnd","b",0.375,0.45,1.5,-3.4875,1.9,9.37,0,0,0,"C","M",0.5,0,""},
{"RBumperEndCap","c",0.45,0.4,0.4,-3.42,1.9,10,0,0,90,"C2","M",0.8,0,""},
{"RBumperGuard","b",0.2,1.2,0.22,-1.3,1.6,10.2,0,0,0,"C2","M",0.8,0,""},
{"RBumperGuardCap","b",0.26,0.1,0.28,-1.3,2.24,10.2,0,0,0,"C","M",0.7,0,""},
{"RBumperEnd","b",0.375,0.45,1.5,3.4875,1.9,9.37,0,0,0,"C","M",0.5,0,""},
{"RBumperEndCap","c",0.45,0.4,0.4,3.42,1.9,10,0,0,90,"C2","M",0.8,0,""},
{"RBumperGuard","b",0.2,1.2,0.22,1.3,1.6,10.2,0,0,0,"C2","M",0.8,0,""},
{"RBumperGuardCap","b",0.26,0.1,0.28,1.3,2.24,10.2,0,0,0,"C","M",0.7,0,""},
{"PlatePanel","b",2,0.7,0.175,0,1.3,9.9075,0,0,0,"K","P",0,0,""},
{"PlateBack","b",1.62,0.82,0.04,0,1.3,10.04,0,0,0,"C2","M",0.7,0,""},
{"Plate","b",1.5,0.7,0.03,0,1.3,10.07,0,0,0,"PL","P",0,0,""},
{"PlateScrew","c",0.04,0.07,0.07,-0.68,1.02,10.1,0,90,0,"C","M",0.6,0,""},
{"PlateScrew","c",0.04,0.07,0.07,-0.68,1.58,10.1,0,90,0,"C","M",0.6,0,""},
{"PlateScrew","c",0.04,0.07,0.07,0.68,1.02,10.1,0,90,0,"C","M",0.6,0,""},
{"PlateScrew","c",0.04,0.07,0.07,0.68,1.58,10.1,0,90,0,"C","M",0.6,0,""},
{"ExhTip","c",0.7,0.36,0.56,-1.7,1.12,10.05,0,90,0,"C","M",0.5,0,""},
{"ExhLip","c",0.06,0.4,0.62,-1.7,1.12,10.39,0,90,0,"C2","M",0.8,0,""},
{"ExhHole","c",0.06,0.26,0.46,-1.7,1.12,10.42,0,90,0,"K","P",0,0,""},
{"ExhTip","c",0.7,0.36,0.56,1.7,1.12,10.05,0,90,0,"C","M",0.5,0,""},
{"ExhLip","c",0.06,0.4,0.62,1.7,1.12,10.39,0,90,0,"C2","M",0.8,0,""},
{"ExhHole","c",0.06,0.26,0.46,1.7,1.12,10.42,0,90,0,"K","P",0,0,""},
{"RValance","b",6.4,0.65,0.3,0,1.3,9.7,0,0,0,"K","P",0,0,""},
{"BodyCapF","w",4,0.04,0.22,0,3.3695,-9.9,0,180,0,"B","P",0.12,0,""},
{"BodyCapFB","w",4,0.05,0.22,0,1.0995,-9.9,0,180,180,"B","P",0.12,0,""},
{"BodyCapF","w",4,0.0255,0.22,0,3.4022,-9.7,0,180,0,"B","P",0.12,0,""},
{"BodyCapFB","w",4,0.0495,0.22,0,1.0498,-9.7,0,180,180,"B","P",0.12,0,""},
{"BodyCapF","w",4,0.0105,0.22,0,3.4202,-9.5,0,180,0,"B","P",0.12,0,""},
{"BodyCapFB","w",4,0.0285,0.22,0,1.0108,-9.5,0,180,180,"B","P",0.12,0,""},
{"BodyCapF","w",4,0.0095,0.22,0,3.4303,-9.3,0,180,0,"B","P",0.12,0,""},
{"BodyCapF","w",4,0.0105,0.22,0,3.4403,-9.1,0,180,0,"B","P",0.12,0,""},
{"BodyCapF","w",4,0.0095,0.22,0,3.4503,-8.9,0,180,0,"B","P",0.12,0,""},
{"BodyCapF","w",4,0.0095,0.22,0,3.4598,-8.7,0,180,0,"B","P",0.12,0,""},
{"BodyCapF","w",4,0.0105,0.22,0,3.4697,-8.5,0,180,0,"B","P",0.12,0,""},
{"BodyCapF","w",4,0.0095,0.22,0,3.4797,-8.3,0,180,0,"B","P",0.12,0,""},
{"BodyCapF","w",4,0.01,0.22,0,3.4895,-8.1,0,180,0,"B","P",0.12,0,""},
{"BodyCapF","w",4,0.011,0.22,0,3.5,-7.9,0,180,0,"B","P",0.12,0,""},
{"BodyCapF","w",4,0.009,0.22,0,3.51,-7.7,0,180,0,"B","P",0.12,0,""},
{"BodyCapF","w",4,0.01,0.22,0,3.5195,-7.5,0,180,0,"B","P",0.12,0,""},
{"BodyCapF","w",4,0.01,0.22,0,3.5295,-7.3,0,180,0,"B","P",0.12,0,""},
{"BodyCapF","w",4,0.009,0.22,0,3.72,-3.5,0,180,0,"B","P",0.12,0,""},
{"BodyCapF","w",4,0.01,0.22,0,3.7295,-3.3,0,180,0,"B","P",0.12,0,""},
{"BodyCapF","w",4,0.011,0.22,0,3.74,-3.1,0,180,0,"B","P",0.12,0,""},
{"BodyCapF","w",4,0.01,0.22,0,3.7505,-2.9,0,180,0,"B","P",0.12,0,""},
{"BodyCapF","w",4,0.009,0.22,0,3.76,-2.7,0,180,0,"B","P",0.12,0,""},
{"SideCapF","w",0.4045,0.039,0.22,-3.1223,3.3,-9.9,0,180,0,"B","P",0.12,0,""},
{"SideCapFB","w",1.325,0.051,0.22,-2.662,1.1,-9.9,0,180,180,"B","P",0.12,0,""},
{"SideCapF","w",0.5545,0.0255,0.22,-3.1972,3.3323,-9.7,0,180,0,"B","P",0.12,0,""},
{"SideCapFB","w",1.475,0.0495,0.22,-2.737,1.0497,-9.7,0,180,180,"B","P",0.12,0,""},
{"SideCapF","w",0.6445,0.0105,0.22,-3.2422,3.3502,-9.5,0,180,0,"B","P",0.12,0,""},
{"SideCapFB","w",1.565,0.0285,0.22,-2.782,1.0108,-9.5,0,180,180,"B","P",0.12,0,""},
{"SideCapF","w",0.6745,0.0095,0.22,-3.2572,3.3603,-9.3,0,180,0,"B","P",0.12,0,""},
{"SideCapF","w",0.7045,0.0105,0.22,-3.2722,3.3702,-9.1,0,180,0,"B","P",0.12,0,""},
{"SideCapF","w",0.7205,0.0095,0.22,-3.2802,3.3803,-8.9,0,180,0,"B","P",0.12,0,""},
{"SideCapF","w",0.722,0.0095,0.22,-3.281,3.3898,-8.7,0,180,0,"B","P",0.12,0,""},
{"SideCapF","w",0.7235,0.0105,0.22,-3.2817,3.3998,-8.5,0,180,0,"B","P",0.12,0,""},
{"SideCapF","w",0.7245,0.0095,0.22,-3.2822,3.4097,-8.3,0,180,0,"B","P",0.12,0,""},
{"SideCapF","w",0.726,0.011,0.22,-3.283,3.42,-8.1,0,180,0,"B","P",0.12,0,""},
{"SideCapF","w",0.7275,0.009,0.22,-3.2837,3.43,-7.9,0,180,0,"B","P",0.12,0,""},
{"SideCapF","w",0.7285,0.01,0.22,-3.2843,3.4395,-7.7,0,180,0,"B","P",0.12,0,""},
{"SideCapF","w",0.73,0.011,0.22,-3.285,3.45,-7.5,0,180,0,"B","P",0.12,0,""},
{"SideCapF","w",0.726,0.009,0.22,-3.283,3.63,-3.9,0,180,0,"B","P",0.12,0,""},
{"SideCapF","w",0.7245,0.01,0.22,-3.2822,3.6395,-3.7,0,180,0,"B","P",0.12,0,""},
{"SideCapF","w",0.7235,0.011,0.22,-3.2817,3.65,-3.5,0,180,0,"B","P",0.12,0,""},
{"SideCapF","w",0.722,0.01,0.22,-3.281,3.6605,-3.3,0,180,0,"B","P",0.12,0,""},
{"SideCapF","w",1.641,0.009,0.22,-2.82,3.67,-3.1,0,180,0,"B","P",0.12,0,""},
{"SideCapF","w",1.635,0.01,0.22,-2.817,3.6795,-2.9,0,180,0,"B","P",0.12,0,""},
{"SideCapF","w",1.625,0.011,0.22,-2.812,3.69,-2.7,0,180,0,"B","P",0.12,0,""},
{"SideCapF","w",0.4045,0.039,0.22,3.1223,3.3,-9.9,0,180,0,"B","P",0.12,0,""},
{"SideCapFB","w",1.325,0.051,0.22,2.662,1.1,-9.9,0,180,180,"B","P",0.12,0,""},
{"SideCapF","w",0.5545,0.0255,0.22,3.1972,3.3323,-9.7,0,180,0,"B","P",0.12,0,""},
{"SideCapFB","w",1.475,0.0495,0.22,2.737,1.0497,-9.7,0,180,180,"B","P",0.12,0,""},
{"SideCapF","w",0.6445,0.0105,0.22,3.2422,3.3502,-9.5,0,180,0,"B","P",0.12,0,""},
{"SideCapFB","w",1.565,0.0285,0.22,2.782,1.0108,-9.5,0,180,180,"B","P",0.12,0,""},
{"SideCapF","w",0.6745,0.0095,0.22,3.2572,3.3603,-9.3,0,180,0,"B","P",0.12,0,""},
{"SideCapF","w",0.7045,0.0105,0.22,3.2722,3.3702,-9.1,0,180,0,"B","P",0.12,0,""},
{"SideCapF","w",0.7205,0.0095,0.22,3.2802,3.3803,-8.9,0,180,0,"B","P",0.12,0,""},
{"SideCapF","w",0.722,0.0095,0.22,3.281,3.3898,-8.7,0,180,0,"B","P",0.12,0,""},
{"SideCapF","w",0.7235,0.0105,0.22,3.2817,3.3998,-8.5,0,180,0,"B","P",0.12,0,""},
{"SideCapF","w",0.7245,0.0095,0.22,3.2822,3.4097,-8.3,0,180,0,"B","P",0.12,0,""},
{"SideCapF","w",0.726,0.011,0.22,3.283,3.42,-8.1,0,180,0,"B","P",0.12,0,""},
{"SideCapF","w",0.7275,0.009,0.22,3.2837,3.43,-7.9,0,180,0,"B","P",0.12,0,""},
{"SideCapF","w",0.7285,0.01,0.22,3.2843,3.4395,-7.7,0,180,0,"B","P",0.12,0,""},
{"SideCapF","w",0.73,0.011,0.22,3.285,3.45,-7.5,0,180,0,"B","P",0.12,0,""},
{"SideCapF","w",0.726,0.009,0.22,3.283,3.63,-3.9,0,180,0,"B","P",0.12,0,""},
{"SideCapF","w",0.7245,0.01,0.22,3.2822,3.6395,-3.7,0,180,0,"B","P",0.12,0,""},
{"SideCapF","w",0.7235,0.011,0.22,3.2817,3.65,-3.5,0,180,0,"B","P",0.12,0,""},
{"SideCapF","w",0.722,0.01,0.22,3.281,3.6605,-3.3,0,180,0,"B","P",0.12,0,""},
{"SideCapF","w",1.641,0.009,0.22,2.82,3.67,-3.1,0,180,0,"B","P",0.12,0,""},
{"SideCapF","w",1.635,0.01,0.22,2.817,3.6795,-2.9,0,180,0,"B","P",0.12,0,""},
{"SideCapF","w",1.625,0.011,0.22,2.812,3.69,-2.7,0,180,0,"B","P",0.12,0,""},
{"ArchUpCapF","w",0.5125,0.0105,0.22,-3.1763,3.4697,-7.1,0,180,0,"B","P",0.12,0,""},
{"ArchUpCapF","w",0.514,0.01,0.22,-3.177,3.48,-6.9,0,180,0,"B","P",0.12,0,""},
{"ArchUpCapF","w",0.5155,0.01,0.22,-3.1778,3.49,-6.7,0,180,0,"B","P",0.12,0,""},
{"ArchUpCapF","w",0.5165,0.01,0.22,-3.1783,3.5,-6.5,0,180,0,"B","P",0.12,0,""},
{"ArchUpCapF","w",0.518,0.01,0.22,-3.179,3.51,-6.3,0,180,0,"B","P",0.12,0,""},
{"ArchUpCapF","w",0.5195,0.0095,0.22,-3.1798,3.5198,-6.1,0,180,0,"B","P",0.12,0,""},
{"ArchUpCapF","w",0.5195,0.0105,0.22,-3.1798,3.5297,-5.9,0,180,0,"B","P",0.12,0,""},
{"ArchUpCapF","w",0.518,0.01,0.22,-3.179,3.54,-5.7,0,180,0,"B","P",0.12,0,""},
{"ArchUpCapF","w",0.5165,0.0095,0.22,-3.1783,3.5497,-5.5,0,180,0,"B","P",0.12,0,""},
{"ArchUpCapF","w",0.5155,0.0105,0.22,-3.1778,3.5598,-5.3,0,180,0,"B","P",0.12,0,""},
{"ArchUpCapF","w",0.514,0.01,0.22,-3.177,3.57,-5.1,0,180,0,"B","P",0.12,0,""},
{"ArchUpCapF","w",0.5125,0.01,0.22,-3.1763,3.58,-4.9,0,180,0,"B","P",0.12,0,""},
{"ArchUpCapF","w",0.5115,0.01,0.22,-3.1757,3.59,-4.7,0,180,0,"B","P",0.12,0,""},
{"ArchUpCapF","w",0.51,0.01,0.22,-3.175,3.6,-4.5,0,180,0,"B","P",0.12,0,""},
{"ArchUpCapF","w",0.5085,0.0095,0.22,-3.1742,3.6098,-4.3,0,180,0,"B","P",0.12,0,""},
{"ArchSkinCapF","w",0.22,0.0105,0.22,-3.543,3.4697,-7.1,0,180,0,"B","P",0.12,0,""},
{"ArchSkinCapF","w",0.22,0.01,0.22,-3.544,3.48,-6.9,0,180,0,"B","P",0.12,0,""},
{"ArchSkinCapF","w",0.22,0.01,0.22,-3.545,3.49,-6.7,0,180,0,"B","P",0.12,0,""},
{"ArchSkinCapF","w",0.22,0.01,0.22,-3.547,3.5,-6.5,0,180,0,"B","P",0.12,0,""},
{"ArchSkinCapF","w",0.22,0.01,0.22,-3.548,3.51,-6.3,0,180,0,"B","P",0.12,0,""},
{"ArchSkinCapF","w",0.22,0.0095,0.22,-3.549,3.5198,-6.1,0,180,0,"B","P",0.12,0,""},
{"ArchSkinCapF","w",0.22,0.0105,0.22,-3.549,3.5297,-5.9,0,180,0,"B","P",0.12,0,""},
{"ArchSkinCapF","w",0.22,0.01,0.22,-3.548,3.54,-5.7,0,180,0,"B","P",0.12,0,""},
{"ArchSkinCapF","w",0.22,0.0095,0.22,-3.547,3.5497,-5.5,0,180,0,"B","P",0.12,0,""},
{"ArchSkinCapF","w",0.22,0.0105,0.22,-3.545,3.5598,-5.3,0,180,0,"B","P",0.12,0,""},
{"ArchSkinCapF","w",0.22,0.01,0.22,-3.544,3.57,-5.1,0,180,0,"B","P",0.12,0,""},
{"ArchSkinCapF","w",0.22,0.01,0.22,-3.543,3.58,-4.9,0,180,0,"B","P",0.12,0,""},
{"ArchSkinCapF","w",0.22,0.01,0.22,-3.541,3.59,-4.7,0,180,0,"B","P",0.12,0,""},
{"ArchSkinCapF","w",0.22,0.01,0.22,-3.54,3.6,-4.5,0,180,0,"B","P",0.12,0,""},
{"ArchSkinCapF","w",0.22,0.0095,0.22,-3.539,3.6098,-4.3,0,180,0,"B","P",0.12,0,""},
{"ArchUpCapF","w",0.5125,0.0105,0.22,3.1763,3.4697,-7.1,0,180,0,"B","P",0.12,0,""},
{"ArchUpCapF","w",0.514,0.01,0.22,3.177,3.48,-6.9,0,180,0,"B","P",0.12,0,""},
{"ArchUpCapF","w",0.5155,0.01,0.22,3.1778,3.49,-6.7,0,180,0,"B","P",0.12,0,""},
{"ArchUpCapF","w",0.5165,0.01,0.22,3.1783,3.5,-6.5,0,180,0,"B","P",0.12,0,""},
{"ArchUpCapF","w",0.518,0.01,0.22,3.179,3.51,-6.3,0,180,0,"B","P",0.12,0,""},
{"ArchUpCapF","w",0.5195,0.0095,0.22,3.1798,3.5198,-6.1,0,180,0,"B","P",0.12,0,""},
{"ArchUpCapF","w",0.5195,0.0105,0.22,3.1798,3.5297,-5.9,0,180,0,"B","P",0.12,0,""},
{"ArchUpCapF","w",0.518,0.01,0.22,3.179,3.54,-5.7,0,180,0,"B","P",0.12,0,""},
{"ArchUpCapF","w",0.5165,0.0095,0.22,3.1783,3.5497,-5.5,0,180,0,"B","P",0.12,0,""},
{"ArchUpCapF","w",0.5155,0.0105,0.22,3.1778,3.5598,-5.3,0,180,0,"B","P",0.12,0,""},
{"ArchUpCapF","w",0.514,0.01,0.22,3.177,3.57,-5.1,0,180,0,"B","P",0.12,0,""},
{"ArchUpCapF","w",0.5125,0.01,0.22,3.1763,3.58,-4.9,0,180,0,"B","P",0.12,0,""},
{"ArchUpCapF","w",0.5115,0.01,0.22,3.1757,3.59,-4.7,0,180,0,"B","P",0.12,0,""},
{"ArchUpCapF","w",0.51,0.01,0.22,3.175,3.6,-4.5,0,180,0,"B","P",0.12,0,""},
{"ArchUpCapF","w",0.5085,0.0095,0.22,3.1742,3.6098,-4.3,0,180,0,"B","P",0.12,0,""},
{"ArchSkinCapF","w",0.22,0.0105,0.22,3.543,3.4697,-7.1,0,180,0,"B","P",0.12,0,""},
{"ArchSkinCapF","w",0.22,0.01,0.22,3.544,3.48,-6.9,0,180,0,"B","P",0.12,0,""},
{"ArchSkinCapF","w",0.22,0.01,0.22,3.545,3.49,-6.7,0,180,0,"B","P",0.12,0,""},
{"ArchSkinCapF","w",0.22,0.01,0.22,3.547,3.5,-6.5,0,180,0,"B","P",0.12,0,""},
{"ArchSkinCapF","w",0.22,0.01,0.22,3.548,3.51,-6.3,0,180,0,"B","P",0.12,0,""},
{"ArchSkinCapF","w",0.22,0.0095,0.22,3.549,3.5198,-6.1,0,180,0,"B","P",0.12,0,""},
{"ArchSkinCapF","w",0.22,0.0105,0.22,3.549,3.5297,-5.9,0,180,0,"B","P",0.12,0,""},
{"ArchSkinCapF","w",0.22,0.01,0.22,3.548,3.54,-5.7,0,180,0,"B","P",0.12,0,""},
{"ArchSkinCapF","w",0.22,0.0095,0.22,3.547,3.5497,-5.5,0,180,0,"B","P",0.12,0,""},
{"ArchSkinCapF","w",0.22,0.0105,0.22,3.545,3.5598,-5.3,0,180,0,"B","P",0.12,0,""},
{"ArchSkinCapF","w",0.22,0.01,0.22,3.544,3.57,-5.1,0,180,0,"B","P",0.12,0,""},
{"ArchSkinCapF","w",0.22,0.01,0.22,3.543,3.58,-4.9,0,180,0,"B","P",0.12,0,""},
{"ArchSkinCapF","w",0.22,0.01,0.22,3.541,3.59,-4.7,0,180,0,"B","P",0.12,0,""},
{"ArchSkinCapF","w",0.22,0.01,0.22,3.54,3.6,-4.5,0,180,0,"B","P",0.12,0,""},
{"ArchSkinCapF","w",0.22,0.0095,0.22,3.539,3.6098,-4.3,0,180,0,"B","P",0.12,0,""},
{"BayWallCapF","w",0.05,0.01,0.22,-1.475,3.5405,-6.9,0,180,0,"K","P",0,0,""},
{"BayWallCapF","w",0.05,0.009,0.22,-1.475,3.55,-6.7,0,180,0,"K","P",0,0,""},
{"BayWallCapF","w",0.05,0.01,0.22,-1.475,3.5595,-6.5,0,180,0,"K","P",0,0,""},
{"BayWallCapF","w",0.05,0.01,0.22,-1.475,3.5695,-6.3,0,180,0,"K","P",0,0,""},
{"BayWallCapF","w",0.05,0.011,0.22,-1.475,3.58,-6.1,0,180,0,"K","P",0,0,""},
{"BayWallCapF","w",0.05,0.009,0.22,-1.475,3.59,-5.9,0,180,0,"K","P",0,0,""},
{"BayWallCapF","w",0.05,0.011,0.22,-1.475,3.6,-5.7,0,180,0,"K","P",0,0,""},
{"BayWallCapF","w",0.05,0.01,0.22,-1.475,3.6105,-5.5,0,180,0,"K","P",0,0,""},
{"BayWallCapF","w",0.05,0.01,0.22,-1.475,3.6205,-5.3,0,180,0,"K","P",0,0,""},
{"BayWallCapF","w",0.05,0.009,0.22,-1.475,3.63,-5.1,0,180,0,"K","P",0,0,""},
{"BayWallCapF","w",0.05,0.01,0.22,-1.475,3.6395,-4.9,0,180,0,"K","P",0,0,""},
{"BayWallCapF","w",0.05,0.01,0.22,-1.475,3.6495,-4.7,0,180,0,"K","P",0,0,""},
{"BayWallCapF","w",0.05,0.01,0.22,-1.475,3.6595,-4.5,0,180,0,"K","P",0,0,""},
{"BayWallCapF","w",0.05,0.01,0.22,-1.475,3.6695,-4.3,0,180,0,"K","P",0,0,""},
{"BayWallCapF","w",0.05,0.01,0.22,-1.475,3.6795,-4.1,0,180,0,"K","P",0,0,""},
{"BayWallCapF","w",0.05,0.011,0.22,-1.475,3.69,-3.9,0,180,0,"K","P",0,0,""},
{"BayWallCapF","w",0.05,0.01,0.22,1.475,3.5405,-6.9,0,180,0,"K","P",0,0,""},
{"BayWallCapF","w",0.05,0.009,0.22,1.475,3.55,-6.7,0,180,0,"K","P",0,0,""},
{"BayWallCapF","w",0.05,0.01,0.22,1.475,3.5595,-6.5,0,180,0,"K","P",0,0,""},
{"BayWallCapF","w",0.05,0.01,0.22,1.475,3.5695,-6.3,0,180,0,"K","P",0,0,""},
{"BayWallCapF","w",0.05,0.011,0.22,1.475,3.58,-6.1,0,180,0,"K","P",0,0,""},
{"BayWallCapF","w",0.05,0.009,0.22,1.475,3.59,-5.9,0,180,0,"K","P",0,0,""},
{"BayWallCapF","w",0.05,0.011,0.22,1.475,3.6,-5.7,0,180,0,"K","P",0,0,""},
{"BayWallCapF","w",0.05,0.01,0.22,1.475,3.6105,-5.5,0,180,0,"K","P",0,0,""},
{"BayWallCapF","w",0.05,0.01,0.22,1.475,3.6205,-5.3,0,180,0,"K","P",0,0,""},
{"BayWallCapF","w",0.05,0.009,0.22,1.475,3.63,-5.1,0,180,0,"K","P",0,0,""},
{"BayWallCapF","w",0.05,0.01,0.22,1.475,3.6395,-4.9,0,180,0,"K","P",0,0,""},
{"BayWallCapF","w",0.05,0.01,0.22,1.475,3.6495,-4.7,0,180,0,"K","P",0,0,""},
{"BayWallCapF","w",0.05,0.01,0.22,1.475,3.6595,-4.5,0,180,0,"K","P",0,0,""},
{"BayWallCapF","w",0.05,0.01,0.22,1.475,3.6695,-4.3,0,180,0,"K","P",0,0,""},
{"BayWallCapF","w",0.05,0.01,0.22,1.475,3.6795,-4.1,0,180,0,"K","P",0,0,""},
{"BayWallCapF","w",0.05,0.011,0.22,1.475,3.69,-3.9,0,180,0,"K","P",0,0,""},
{"APillar","b",0.3,0.3,2.2007,-3.1595,4.302,-1.5398,-30.7472,7.2836,4.313,"B","P",0.12,0,""},
{"GlassPost","b",0.24,1.2407,0.3,-3.0766,4.326,1.975,0,0,-13.1999,"C","M",0.3,0,""},
{"QuarterGlass","b",0.09,1.1534,1.09,-3.105,4.305,2.575,0,0,-13.912,"G","G",0.1,0.55,""},
{"APillar","b",0.3,0.3,2.2007,3.1595,4.302,-1.5398,-30.7472,-7.2836,-4.313,"B","P",0.12,0,""},
{"GlassPost","b",0.24,1.2407,0.3,3.0766,4.326,1.975,0,0,13.1999,"C","M",0.3,0,""},
{"QuarterGlass","b",0.09,1.1534,1.09,3.105,4.305,2.575,0,0,13.912,"G","G",0.1,0.55,""},
{"Windshield","b",6.28,0.1,2.3616,0,4.39,-1.4,-30.541,0,0,"G","G",0.1,0.55,""},
{"ArchSkinWedge","w",0.22,0.1775,0.22,-3.543,2.0507,-7.1,0,0,180,"B","P",0.12,0,""},
{"ArchInWedge","w",0.5125,0.1775,0.22,-3.1763,2.0507,-7.1,0,0,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.2885,0.22,-3.544,2.2837,-6.9,0,0,180,"B","P",0.12,0,""},
{"ArchInWedge","w",0.514,0.2885,0.22,-3.177,2.2837,-6.9,0,0,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.19,0.22,-3.545,2.523,-6.7,0,0,180,"B","P",0.12,0,""},
{"ArchInWedge","w",0.5155,0.19,0.22,-3.1778,2.523,-6.7,0,0,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.136,0.22,-3.547,2.686,-6.5,0,0,180,"B","P",0.12,0,""},
{"ArchInWedge","w",0.5165,0.136,0.22,-3.1783,2.686,-6.5,0,0,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.097,0.22,-3.548,2.8025,-6.3,0,0,180,"B","P",0.12,0,""},
{"ArchInWedge","w",0.518,0.097,0.22,-3.179,2.8025,-6.3,0,0,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.0655,0.22,-3.549,2.8838,-6.1,0,0,180,"B","P",0.12,0,""},
{"ArchInWedge","w",0.5195,0.0655,0.22,-3.1798,2.8838,-6.1,0,0,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.038,0.22,-3.549,2.9355,-5.9,0,0,180,"B","P",0.12,0,""},
{"ArchInWedge","w",0.5195,0.038,0.22,-3.1798,2.9355,-5.9,0,0,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.0125,0.22,-3.548,2.9607,-5.7,0,0,180,"B","P",0.12,0,""},
{"ArchInWedge","w",0.518,0.0125,0.22,-3.179,2.9607,-5.7,0,0,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.0125,0.22,-3.547,2.9607,-5.5,0,180,180,"B","P",0.12,0,""},
{"ArchInWedge","w",0.5165,0.0125,0.22,-3.1783,2.9607,-5.5,0,180,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.038,0.22,-3.545,2.9355,-5.3,0,180,180,"B","P",0.12,0,""},
{"ArchInWedge","w",0.5155,0.038,0.22,-3.1778,2.9355,-5.3,0,180,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.0655,0.22,-3.544,2.8838,-5.1,0,180,180,"B","P",0.12,0,""},
{"ArchInWedge","w",0.514,0.0655,0.22,-3.177,2.8838,-5.1,0,180,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.097,0.22,-3.543,2.8025,-4.9,0,180,180,"B","P",0.12,0,""},
{"ArchInWedge","w",0.5125,0.097,0.22,-3.1763,2.8025,-4.9,0,180,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.136,0.22,-3.541,2.686,-4.7,0,180,180,"B","P",0.12,0,""},
{"ArchInWedge","w",0.5115,0.136,0.22,-3.1757,2.686,-4.7,0,180,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.19,0.22,-3.54,2.523,-4.5,0,180,180,"B","P",0.12,0,""},
{"ArchInWedge","w",0.51,0.19,0.22,-3.175,2.523,-4.5,0,180,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.2885,0.22,-3.539,2.2837,-4.3,0,180,180,"B","P",0.12,0,""},
{"ArchInWedge","w",0.5085,0.2885,0.22,-3.1742,2.2837,-4.3,0,180,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.1775,0.22,-3.537,2.0507,-4.1,0,180,180,"B","P",0.12,0,""},
{"ArchInWedge","w",0.5075,0.1775,0.22,-3.1738,2.0507,-4.1,0,180,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.0685,0.22,-3.61,2.8833,4.5,0,0,180,"B","P",0.12,0,""},
{"ArchInWedge","w",1.5,0.0685,0.22,-2.75,2.8833,4.5,0,0,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.119,0.22,-3.613,2.977,4.7,0,0,180,"B","P",0.12,0,""},
{"ArchInWedge","w",1.503,0.119,0.22,-2.751,2.977,4.7,0,0,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.086,0.22,-3.615,3.0795,4.9,0,0,180,"B","P",0.12,0,""},
{"ArchInWedge","w",1.505,0.086,0.22,-2.753,3.0795,4.9,0,0,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.059,0.22,-3.618,3.152,5.1,0,0,180,"B","P",0.12,0,""},
{"ArchInWedge","w",1.508,0.059,0.22,-2.754,3.152,5.1,0,0,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.0345,0.22,-3.621,3.1987,5.3,0,0,180,"B","P",0.12,0,""},
{"ArchInWedge","w",1.511,0.0345,0.22,-2.755,3.1987,5.3,0,0,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.011,0.22,-3.623,3.2215,5.5,0,0,180,"B","P",0.12,0,""},
{"ArchInWedge","w",1.513,0.011,0.22,-2.757,3.2215,5.5,0,0,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.011,0.22,-3.626,3.2215,5.7,0,180,180,"B","P",0.12,0,""},
{"ArchInWedge","w",1.516,0.011,0.22,-2.758,3.2215,5.7,0,180,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.0345,0.22,-3.629,3.1987,5.9,0,180,180,"B","P",0.12,0,""},
{"ArchInWedge","w",1.519,0.0345,0.22,-2.759,3.1987,5.9,0,180,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.059,0.22,-3.628,3.152,6.1,0,180,180,"B","P",0.12,0,""},
{"ArchInWedge","w",1.518,0.059,0.22,-2.759,3.152,6.1,0,180,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.086,0.22,-3.624,3.0795,6.3,0,180,180,"B","P",0.12,0,""},
{"ArchInWedge","w",1.514,0.086,0.22,-2.757,3.0795,6.3,0,180,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.119,0.22,-3.62,2.977,6.5,0,180,180,"B","P",0.12,0,""},
{"ArchInWedge","w",1.51,0.119,0.22,-2.755,2.977,6.5,0,180,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.16,0.22,-3.616,2.8375,6.7,0,180,180,"B","P",0.12,0,""},
{"ArchInWedge","w",1.506,0.16,0.22,-2.753,2.8375,6.7,0,180,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.2205,0.22,-3.612,2.6473,6.9,0,180,180,"B","P",0.12,0,""},
{"ArchInWedge","w",1.502,0.2205,0.22,-2.751,2.6473,6.9,0,180,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.344,0.22,-3.608,2.365,7.1,0,180,180,"B","P",0.12,0,""},
{"ArchInWedge","w",1.498,0.344,0.22,-2.749,2.365,7.1,0,180,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.215,0.22,-3.604,2.0855,7.3,0,180,180,"B","P",0.12,0,""},
{"ArchInWedge","w",1.494,0.215,0.22,-2.747,2.0855,7.3,0,180,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.1775,0.22,3.543,2.0507,-7.1,0,0,180,"B","P",0.12,0,""},
{"ArchInWedge","w",0.5125,0.1775,0.22,3.1763,2.0507,-7.1,0,0,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.2885,0.22,3.544,2.2837,-6.9,0,0,180,"B","P",0.12,0,""},
{"ArchInWedge","w",0.514,0.2885,0.22,3.177,2.2837,-6.9,0,0,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.19,0.22,3.545,2.523,-6.7,0,0,180,"B","P",0.12,0,""},
{"ArchInWedge","w",0.5155,0.19,0.22,3.1778,2.523,-6.7,0,0,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.136,0.22,3.547,2.686,-6.5,0,0,180,"B","P",0.12,0,""},
{"ArchInWedge","w",0.5165,0.136,0.22,3.1783,2.686,-6.5,0,0,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.097,0.22,3.548,2.8025,-6.3,0,0,180,"B","P",0.12,0,""},
{"ArchInWedge","w",0.518,0.097,0.22,3.179,2.8025,-6.3,0,0,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.0655,0.22,3.549,2.8838,-6.1,0,0,180,"B","P",0.12,0,""},
{"ArchInWedge","w",0.5195,0.0655,0.22,3.1798,2.8838,-6.1,0,0,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.038,0.22,3.549,2.9355,-5.9,0,0,180,"B","P",0.12,0,""},
{"ArchInWedge","w",0.5195,0.038,0.22,3.1798,2.9355,-5.9,0,0,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.0125,0.22,3.548,2.9607,-5.7,0,0,180,"B","P",0.12,0,""},
{"ArchInWedge","w",0.518,0.0125,0.22,3.179,2.9607,-5.7,0,0,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.0125,0.22,3.547,2.9607,-5.5,0,180,180,"B","P",0.12,0,""},
{"ArchInWedge","w",0.5165,0.0125,0.22,3.1783,2.9607,-5.5,0,180,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.038,0.22,3.545,2.9355,-5.3,0,180,180,"B","P",0.12,0,""},
{"ArchInWedge","w",0.5155,0.038,0.22,3.1778,2.9355,-5.3,0,180,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.0655,0.22,3.544,2.8838,-5.1,0,180,180,"B","P",0.12,0,""},
{"ArchInWedge","w",0.514,0.0655,0.22,3.177,2.8838,-5.1,0,180,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.097,0.22,3.543,2.8025,-4.9,0,180,180,"B","P",0.12,0,""},
{"ArchInWedge","w",0.5125,0.097,0.22,3.1763,2.8025,-4.9,0,180,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.136,0.22,3.541,2.686,-4.7,0,180,180,"B","P",0.12,0,""},
{"ArchInWedge","w",0.5115,0.136,0.22,3.1757,2.686,-4.7,0,180,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.19,0.22,3.54,2.523,-4.5,0,180,180,"B","P",0.12,0,""},
{"ArchInWedge","w",0.51,0.19,0.22,3.175,2.523,-4.5,0,180,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.2885,0.22,3.539,2.2837,-4.3,0,180,180,"B","P",0.12,0,""},
{"ArchInWedge","w",0.5085,0.2885,0.22,3.1742,2.2837,-4.3,0,180,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.1775,0.22,3.537,2.0507,-4.1,0,180,180,"B","P",0.12,0,""},
{"ArchInWedge","w",0.5075,0.1775,0.22,3.1738,2.0507,-4.1,0,180,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.0685,0.22,3.61,2.8833,4.5,0,0,180,"B","P",0.12,0,""},
{"ArchInWedge","w",1.5,0.0685,0.22,2.75,2.8833,4.5,0,0,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.119,0.22,3.613,2.977,4.7,0,0,180,"B","P",0.12,0,""},
{"ArchInWedge","w",1.503,0.119,0.22,2.751,2.977,4.7,0,0,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.086,0.22,3.615,3.0795,4.9,0,0,180,"B","P",0.12,0,""},
{"ArchInWedge","w",1.505,0.086,0.22,2.753,3.0795,4.9,0,0,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.059,0.22,3.618,3.152,5.1,0,0,180,"B","P",0.12,0,""},
{"ArchInWedge","w",1.508,0.059,0.22,2.754,3.152,5.1,0,0,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.0345,0.22,3.621,3.1987,5.3,0,0,180,"B","P",0.12,0,""},
{"ArchInWedge","w",1.511,0.0345,0.22,2.755,3.1987,5.3,0,0,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.011,0.22,3.623,3.2215,5.5,0,0,180,"B","P",0.12,0,""},
{"ArchInWedge","w",1.513,0.011,0.22,2.757,3.2215,5.5,0,0,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.011,0.22,3.626,3.2215,5.7,0,180,180,"B","P",0.12,0,""},
{"ArchInWedge","w",1.516,0.011,0.22,2.758,3.2215,5.7,0,180,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.0345,0.22,3.629,3.1987,5.9,0,180,180,"B","P",0.12,0,""},
{"ArchInWedge","w",1.519,0.0345,0.22,2.759,3.1987,5.9,0,180,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.059,0.22,3.628,3.152,6.1,0,180,180,"B","P",0.12,0,""},
{"ArchInWedge","w",1.518,0.059,0.22,2.759,3.152,6.1,0,180,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.086,0.22,3.624,3.0795,6.3,0,180,180,"B","P",0.12,0,""},
{"ArchInWedge","w",1.514,0.086,0.22,2.757,3.0795,6.3,0,180,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.119,0.22,3.62,2.977,6.5,0,180,180,"B","P",0.12,0,""},
{"ArchInWedge","w",1.51,0.119,0.22,2.755,2.977,6.5,0,180,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.16,0.22,3.616,2.8375,6.7,0,180,180,"B","P",0.12,0,""},
{"ArchInWedge","w",1.506,0.16,0.22,2.753,2.8375,6.7,0,180,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.2205,0.22,3.612,2.6473,6.9,0,180,180,"B","P",0.12,0,""},
{"ArchInWedge","w",1.502,0.2205,0.22,2.751,2.6473,6.9,0,180,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.344,0.22,3.608,2.365,7.1,0,180,180,"B","P",0.12,0,""},
{"ArchInWedge","w",1.498,0.344,0.22,2.749,2.365,7.1,0,180,180,"K","P",0,0,""},
{"ArchSkinWedge","w",0.22,0.215,0.22,3.604,2.0855,7.3,0,180,180,"B","P",0.12,0,""},
{"ArchInWedge","w",1.494,0.215,0.22,2.747,2.0855,7.3,0,180,180,"K","P",0,0,""},
{"DoorArchWedge","w",0.35,1.0275,0.22,-3.515,1.4638,3.9,0,0,180,"B","P",0.12,0,""},
{"DoorArchWedge","w",0.35,0.431,0.22,-3.525,2.193,4.1,0,0,180,"B","P",0.12,0,""},
{"DoorArchWedge","w",0.35,0.2575,0.22,-3.535,2.5373,4.3,0,0,180,"B","P",0.12,0,""},
{"DoorArchWedge","w",0.35,1.0275,0.22,3.515,1.4638,3.9,0,0,180,"B","P",0.12,0,""},
{"DoorArchWedge","w",0.35,0.431,0.22,3.525,2.193,4.1,0,0,180,"B","P",0.12,0,""},
{"DoorArchWedge","w",0.35,0.2575,0.22,3.535,2.5373,4.3,0,0,180,"B","P",0.12,0,""},
{"SideEndWedge","w",2.155,0.15,0.22,-3.3995,2.203,-9.9,0,180,270,"B","P",0.12,0,""},
{"SideEndWedge","w",2.245,0.09,0.22,-3.5195,2.197,-9.7,0,180,270,"B","P",0.12,0,""},
{"SideEndWedge","w",2.32,0.03,0.22,-3.5795,2.185,-9.5,0,180,270,"B","P",0.12,0,""},
{"SideEndWedge","w",2.359,0.03,0.22,-3.6095,2.176,-9.3,0,180,270,"B","P",0.12,0,""},
{"SideEndWedge","w",2.5037,0.072,0.22,-3.544,2.3268,9.7,0,0,90,"B","P",0.12,0,""},
{"SideEndWedge","w",2.393,0.072,0.22,-3.472,2.321,9.9,0,0,90,"B","P",0.12,0,""},
{"SideEndWedge","w",2.155,0.15,0.22,3.3995,2.203,-9.9,0,180,90,"B","P",0.12,0,""},
{"SideEndWedge","w",2.245,0.09,0.22,3.5195,2.197,-9.7,0,180,90,"B","P",0.12,0,""},
{"SideEndWedge","w",2.32,0.03,0.22,3.5795,2.185,-9.5,0,180,90,"B","P",0.12,0,""},
{"SideEndWedge","w",2.359,0.03,0.22,3.6095,2.176,-9.3,0,180,90,"B","P",0.12,0,""},
{"SideEndWedge","w",2.5037,0.072,0.22,3.544,2.3268,9.7,0,0,270,"B","P",0.12,0,""},
{"SideEndWedge","w",2.393,0.072,0.22,3.472,2.321,9.9,0,0,270,"B","P",0.12,0,""},
{"BackDeckWedge","w",4,0.0675,0.22,0,4.3283,4.7,0,0,0,"B","P",0.12,0,""},
{"BackDeckWedge","w",4,0.0665,0.22,0,4.2613,4.9,0,0,0,"B","P",0.12,0,""},
{"BackDeckWedge","w",4,0.0665,0.22,0,4.1947,5.1,0,0,0,"B","P",0.12,0,""},
{"BackDeckWedge","w",4,0.0675,0.22,0,4.1277,5.3,0,0,0,"B","P",0.12,0,""},
{"BackDeckWedge","w",4,0.0665,0.22,0,4.0607,5.5,0,0,0,"B","P",0.12,0,""},
{"BackDeckWedge","w",4,0.0675,0.22,0,3.9937,5.7,0,0,0,"B","P",0.12,0,""},
{"BackDeckWedge","w",4,0.0665,0.22,0,3.9268,5.9,0,0,0,"B","P",0.12,0,""},
{"Oilpan","b",1.6,0.25,2.2,0,2.125,-5.3,0,0,0,"D","M",0.3,0,"blower"},
{"Block","b",1.4,0.6,2.6,0,2.55,-5.3,0,0,0,"K","M",0.25,0,"blower"},
{"Manifold","b",1.05,0.34,2.3,0,3.02,-5.3,0,0,0,"C","M",0.6,0,"blower"},
{"Head","b",0.7,0.5,2.5,-1.05,2.75,-5.3,0,0,0,"C","M",0.55,0,"blower"},
{"ValveCover","b",0.6,0.2,2.35,-1.05,3.1,-5.3,0,0,0,"C","M",0.7,0,"blower"},
{"CoverFin","b",0.5,0.05,0.07,-1.05,3.225,-6.3,0,0,0,"C","M",0.7,0,"blower"},
{"CoverFin","b",0.5,0.05,0.07,-1.05,3.225,-6.08,0,0,0,"C","M",0.7,0,"blower"},
{"CoverFin","b",0.5,0.05,0.07,-1.05,3.225,-5.86,0,0,0,"C","M",0.7,0,"blower"},
{"CoverFin","b",0.5,0.05,0.07,-1.05,3.225,-5.64,0,0,0,"C","M",0.7,0,"blower"},
{"CoverFin","b",0.5,0.05,0.07,-1.05,3.225,-5.42,0,0,0,"C","M",0.7,0,"blower"},
{"CoverFin","b",0.5,0.05,0.07,-1.05,3.225,-5.2,0,0,0,"C","M",0.7,0,"blower"},
{"CoverFin","b",0.5,0.05,0.07,-1.05,3.225,-4.98,0,0,0,"C","M",0.7,0,"blower"},
{"CoverFin","b",0.5,0.05,0.07,-1.05,3.225,-4.76,0,0,0,"C","M",0.7,0,"blower"},
{"CoverFin","b",0.5,0.05,0.07,-1.05,3.225,-4.54,0,0,0,"C","M",0.7,0,"blower"},
{"CoverFin","b",0.5,0.05,0.07,-1.05,3.225,-4.32,0,0,0,"C","M",0.7,0,"blower"},
{"OilCap","c",0.12,0.24,0.24,-1.05,3.31,-5.95,0,0,90,"K","M",0.3,0,"blower"},
{"HeaderFlange","c",0.04,0.36,0.36,-1.42,2.75,-6.2,0,0,0,"C","M",0.6,0,"blower"},
{"HeaderStub","c",0.32,0.22,0.22,-1.6,2.75,-6.2,0,0,0,"C","M",0.6,0,"blower"},
{"HeaderPipe","c",0.29,0.22,0.22,-1.65,2.495,-6.2,0,0,90,"C","M",0.6,0,"blower"},
{"HeaderFlange","c",0.04,0.36,0.36,-1.42,2.75,-5.45,0,0,0,"C","M",0.6,0,"blower"},
{"HeaderStub","c",0.32,0.22,0.22,-1.6,2.75,-5.45,0,0,0,"C","M",0.6,0,"blower"},
{"HeaderPipe","c",0.29,0.22,0.22,-1.65,2.495,-5.45,0,0,90,"C","M",0.6,0,"blower"},
{"HeaderFlange","c",0.04,0.36,0.36,-1.42,2.75,-4.7,0,0,0,"C","M",0.6,0,"blower"},
{"HeaderStub","c",0.32,0.22,0.22,-1.6,2.75,-4.7,0,0,0,"C","M",0.6,0,"blower"},
{"HeaderPipe","c",0.29,0.22,0.22,-1.65,2.495,-4.7,0,0,90,"C","M",0.6,0,"blower"},
{"Collector","c",2.4,0.34,0.34,-1.65,2.2,-5.45,0,90,0,"C","M",0.6,0,"blower"},
{"Head","b",0.7,0.5,2.5,1.05,2.75,-5.3,0,0,0,"C","M",0.55,0,"blower"},
{"ValveCover","b",0.6,0.2,2.35,1.05,3.1,-5.3,0,0,0,"C","M",0.7,0,"blower"},
{"CoverFin","b",0.5,0.05,0.07,1.05,3.225,-6.3,0,0,0,"C","M",0.7,0,"blower"},
{"CoverFin","b",0.5,0.05,0.07,1.05,3.225,-6.08,0,0,0,"C","M",0.7,0,"blower"},
{"CoverFin","b",0.5,0.05,0.07,1.05,3.225,-5.86,0,0,0,"C","M",0.7,0,"blower"},
{"CoverFin","b",0.5,0.05,0.07,1.05,3.225,-5.64,0,0,0,"C","M",0.7,0,"blower"},
{"CoverFin","b",0.5,0.05,0.07,1.05,3.225,-5.42,0,0,0,"C","M",0.7,0,"blower"},
{"CoverFin","b",0.5,0.05,0.07,1.05,3.225,-5.2,0,0,0,"C","M",0.7,0,"blower"},
{"CoverFin","b",0.5,0.05,0.07,1.05,3.225,-4.98,0,0,0,"C","M",0.7,0,"blower"},
{"CoverFin","b",0.5,0.05,0.07,1.05,3.225,-4.76,0,0,0,"C","M",0.7,0,"blower"},
{"CoverFin","b",0.5,0.05,0.07,1.05,3.225,-4.54,0,0,0,"C","M",0.7,0,"blower"},
{"CoverFin","b",0.5,0.05,0.07,1.05,3.225,-4.32,0,0,0,"C","M",0.7,0,"blower"},
{"OilCap","c",0.12,0.24,0.24,1.05,3.31,-4.7,0,0,90,"K","M",0.3,0,"blower"},
{"HeaderFlange","c",0.04,0.36,0.36,1.42,2.75,-6.2,0,0,0,"C","M",0.6,0,"blower"},
{"HeaderStub","c",0.32,0.22,0.22,1.6,2.75,-6.2,0,0,0,"C","M",0.6,0,"blower"},
{"HeaderPipe","c",0.29,0.22,0.22,1.65,2.495,-6.2,0,0,90,"C","M",0.6,0,"blower"},
{"HeaderFlange","c",0.04,0.36,0.36,1.42,2.75,-5.45,0,0,0,"C","M",0.6,0,"blower"},
{"HeaderStub","c",0.32,0.22,0.22,1.6,2.75,-5.45,0,0,0,"C","M",0.6,0,"blower"},
{"HeaderPipe","c",0.29,0.22,0.22,1.65,2.495,-5.45,0,0,90,"C","M",0.6,0,"blower"},
{"HeaderFlange","c",0.04,0.36,0.36,1.42,2.75,-4.7,0,0,0,"C","M",0.6,0,"blower"},
{"HeaderStub","c",0.32,0.22,0.22,1.6,2.75,-4.7,0,0,0,"C","M",0.6,0,"blower"},
{"HeaderPipe","c",0.29,0.22,0.22,1.65,2.495,-4.7,0,0,90,"C","M",0.6,0,"blower"},
{"Collector","c",2.4,0.34,0.34,1.65,2.2,-5.45,0,90,0,"C","M",0.6,0,"blower"},
{"RearBracket","b",1,0.2,0.1,0,3.4,-3.92,0,0,0,"D","M",0.4,0,"blower"},
{"FanHubS","c",0.06,0.26,0.26,0,0,-0.045,0,90,0,"C","M",0.8,0,"spin8"},
{"FanBladeS","b",0.2,0.9,0.03,0,0,0,0,0,0,"D","M",0.6,0,"spin8"},
{"FanBladeS","b",0.2,0.9,0.03,0,0,0,0,0,45,"D","M",0.6,0,"spin8"},
{"FanBladeS","b",0.2,0.9,0.03,0,0,0,0,0,90,"D","M",0.6,0,"spin8"},
{"FanBladeS","b",0.2,0.9,0.03,0,0,0,0,0,135,"D","M",0.6,0,"spin8"},
{"StrutTower","c",0.8,0.5,0.5,-2.62,2.3,-7.9,0,0,90,"D","M",0.3,0,""},
{"StrutCap","c",0.1,0.44,0.44,-2.62,2.75,-7.9,0,0,90,"C","M",0.8,0,""},
{"StrutBolt","c",0.08,0.08,0.08,-2.75,2.84,-8.03,0,0,90,"C","M",0.8,0,""},
{"StrutBolt","c",0.08,0.08,0.08,-2.49,2.84,-8.03,0,0,90,"C","M",0.8,0,""},
{"StrutBolt","c",0.08,0.08,0.08,-2.49,2.84,-7.77,0,0,90,"C","M",0.8,0,""},
{"StrutBolt","c",0.08,0.08,0.08,-2.75,2.84,-7.77,0,0,90,"C","M",0.8,0,""},
{"StrutTower","c",0.8,0.5,0.5,2.62,2.3,-7.9,0,0,90,"D","M",0.3,0,""},
{"StrutCap","c",0.1,0.44,0.44,2.62,2.75,-7.9,0,0,90,"C","M",0.8,0,""},
{"StrutBolt","c",0.08,0.08,0.08,2.49,2.84,-8.03,0,0,90,"C","M",0.8,0,""},
{"StrutBolt","c",0.08,0.08,0.08,2.75,2.84,-8.03,0,0,90,"C","M",0.8,0,""},
{"StrutBolt","c",0.08,0.08,0.08,2.75,2.84,-7.77,0,0,90,"C","M",0.8,0,""},
{"StrutBolt","c",0.08,0.08,0.08,2.49,2.84,-7.77,0,0,90,"C","M",0.8,0,""},
{"Alternator","c",0.6,0.46,0.46,-1.62,2.55,-7.1,0,90,0,"D","M",0.4,0,""},
{"AltBracket","b",0.5,0.3,0.5,-1.5,2.55,-6.62,0,0,0,"D","M",0.3,0,""},
{"AltBracket","b",0.3,0.1,0.5,-1.62,2.37,-6.9,0,0,0,"D","M",0.3,0,""},
{"AltPulley","c",0.1,0.34,0.34,0,0,0,0,90,0,"C","M",0.85,0,"spin9"},
{"PowerSteer","c",0.5,0.4,0.4,1.62,2.5,-7.1,0,90,0,"D","M",0.4,0,""},
{"PSBracket","b",0.5,0.3,0.5,1.5,2.5,-6.62,0,0,0,"D","M",0.3,0,""},
{"Booster","c",0.5,0.46,0.46,-2.64,3.1,-3.9,0,90,0,"D","M",0.4,0,""},
{"MasterCyl","c",0.6,0.22,0.22,-2.64,3.1,-4.45,0,90,0,"D","M",0.4,0,""},
{"PlugBoot","c",0.12,0.1,0.1,-1.46,2.95,-5.83,0,0,0,"K","P",0,0,"blower"},
{"PlugBoot","c",0.12,0.1,0.1,-1.46,2.95,-5.08,0,0,0,"K","P",0,0,"blower"},
{"PlugBoot","c",0.12,0.1,0.1,-1.46,2.95,-4.33,0,0,0,"K","P",0,0,"blower"},
{"PlugWire","b",0.03,0.03,1.5,-1.55,2.95,-5.08,0,0,0,"K","P",0,0,"blower"},
{"CoverRail","c",2.35,0.2,0.2,-1.35,3.1,-5.3,0,90,0,"C","M",0.7,0,"blower"},
{"CoverRail","c",2.35,0.2,0.2,-0.75,3.1,-5.3,0,90,0,"C","M",0.7,0,"blower"},
{"PlugBoot","c",0.12,0.1,0.1,1.46,2.95,-5.83,0,0,0,"K","P",0,0,"blower"},
{"PlugBoot","c",0.12,0.1,0.1,1.46,2.95,-5.08,0,0,0,"K","P",0,0,"blower"},
{"PlugBoot","c",0.12,0.1,0.1,1.46,2.95,-4.33,0,0,0,"K","P",0,0,"blower"},
{"PlugWire","b",0.03,0.03,1.5,1.55,2.95,-5.08,0,0,0,"K","P",0,0,"blower"},
{"CoverRail","c",2.35,0.2,0.2,1.35,3.1,-5.3,0,90,0,"C","M",0.7,0,"blower"},
{"CoverRail","c",2.35,0.2,0.2,0.75,3.1,-5.3,0,90,0,"C","M",0.7,0,"blower"},
{"Dipstick","b",0.05,0.5,0.05,0.4,2.6,-3.975,0,0,0,"C","M",0.6,0,"blower"},
{"BlowerLobe","c",2.34,0.62,0.62,-0.33,3.98,-5.3,0,90,0,"C","M",0.8,0,"blower"},
{"BlowerLobe","c",2.34,0.62,0.62,0.33,3.98,-5.3,0,90,0,"C","M",0.8,0,"blower"},
{"BlowerBoss","c",0.12,0.95,0.95,0,3.72,-6.5,0,90,0,"C2","M",0.9,0,"blower"},
{"BlowerBoss","c",0.12,0.95,0.95,0,3.72,-4.1,0,90,0,"C2","M",0.9,0,"blower"},
{"BlowerBolt","c",0.08,0.1,0.1,-0.66,4.14,-6.25,0,0,90,"C2","M",0.9,0,"blower"},
{"BlowerBolt","c",0.08,0.1,0.1,-0.66,4.14,-5.3,0,0,90,"C2","M",0.9,0,"blower"},
{"BlowerBolt","c",0.08,0.1,0.1,-0.66,4.14,-4.35,0,0,90,"C2","M",0.9,0,"blower"},
{"BlowerBolt","c",0.08,0.1,0.1,0.66,4.14,-6.25,0,0,90,"C2","M",0.9,0,"blower"},
{"BlowerBolt","c",0.08,0.1,0.1,0.66,4.14,-5.3,0,0,90,"C2","M",0.9,0,"blower"},
{"BlowerBolt","c",0.08,0.1,0.1,0.66,4.14,-4.35,0,0,90,"C2","M",0.9,0,"blower"},
{"HeaderElbow","s",0.27,0.27,0.27,-1.7,2.72,-6.2,0,0,0,"C","M",0.6,0,"blower"},
{"HeaderElbow","s",0.27,0.27,0.27,-1.7,2.72,-5.45,0,0,0,"C","M",0.6,0,"blower"},
{"HeaderElbow","s",0.27,0.27,0.27,-1.7,2.72,-4.7,0,0,0,"C","M",0.6,0,"blower"},
{"HeaderElbow","s",0.27,0.27,0.27,1.7,2.72,-6.2,0,0,0,"C","M",0.6,0,"blower"},
{"HeaderElbow","s",0.27,0.27,0.27,1.7,2.72,-5.45,0,0,0,"C","M",0.6,0,"blower"},
{"HeaderElbow","s",0.27,0.27,0.27,1.7,2.72,-4.7,0,0,0,"C","M",0.6,0,"blower"},
{"OilFilter","c",0.55,0.34,0.34,0.95,2.2,-3.9,0,0,90,"A","M",0.3,0,"blower"},
{"OilFilterCap","c",0.06,0.26,0.26,0.95,2.5,-3.9,0,0,90,"D","M",0.4,0,"blower"},
{"FrontCover","b",1.3,0.8,0.06,0,2.55,-6.64,0,0,0,"H","M",0.5,0,"blower"},
{"StrutBase","c",0.12,0.62,0.62,-2.62,2.02,-7.9,0,0,90,"D","M",0.3,0,""},
{"StrutNut","c",0.14,0.14,0.14,-2.62,2.87,-7.9,0,0,90,"C2","M",0.9,0,""},
{"StrutBase","c",0.12,0.62,0.62,2.62,2.02,-7.9,0,0,90,"D","M",0.3,0,""},
{"StrutNut","c",0.14,0.14,0.14,2.62,2.87,-7.9,0,0,90,"C2","M",0.9,0,""},
{"FirePad","b",5.256,1.45,0.05,0,2.7,-3.7,0,0,0,"D","F",0,0,""},
{"CowlPlenum","b",3.796,0.25,0.4,0,3.2,-3.9,0,0,0,"K","P",0,0,""},
{"CowlSlat","b",3.504,0.03,0.05,0,3.335,-4.05,0,0,0,"D","P",0,0,""},
{"CowlSlat","b",3.504,0.03,0.05,0,3.335,-3.93,0,0,0,"D","P",0,0,""},
{"CowlSlat","b",3.504,0.03,0.05,0,3.335,-3.81,0,0,0,"D","P",0,0,""},
{"WireLoom","c",1.7,0.08,0.08,-2.78,3,-5,0,90,0,"K","P",0,0,""},
{"WireLoom","c",1.7,0.08,0.08,2.78,3,-5,0,90,0,"K","P",0,0,""},
{"BatTray","b",0.8,0.05,0.58,2.49,2.025,-8.43,0,0,0,"D","P",0,0,""},
{"BatBody","b",0.7,0.48,0.5,2.49,2.29,-8.43,0,0,0,"BK","P",0,0,""},
{"BatTop","b",0.72,0.07,0.52,2.49,2.565,-8.43,0,0,0,"D","P",0,0,""},
{"BatLabel","b",0.42,0.01,0.2,2.49,2.608,-8.43,0,0,0,"W","P",0,0,""},
{"BatStripe","b",0.42,0.012,0.05,2.49,2.62,-8.43,0,0,0,"R","P",0,0,""},
{"BatCell","c",0.03,0.09,0.09,2.28,2.62,-8.63,0,0,90,"K","P",0,0,""},
{"BatCell","c",0.03,0.09,0.09,2.28,2.62,-8.23,0,0,90,"K","P",0,0,""},
{"BatCell","c",0.03,0.09,0.09,2.49,2.62,-8.63,0,0,90,"K","P",0,0,""},
{"BatCell","c",0.03,0.09,0.09,2.49,2.62,-8.23,0,0,90,"K","P",0,0,""},
{"BatCell","c",0.03,0.09,0.09,2.7,2.62,-8.63,0,0,90,"K","P",0,0,""},
{"BatCell","c",0.03,0.09,0.09,2.7,2.62,-8.23,0,0,90,"K","P",0,0,""},
{"BatPost","c",0.1,0.1,0.1,2.3,2.66,-8.43,0,0,90,"C","M",0.6,0,""},
{"BatClamp","c",0.07,0.17,0.17,2.3,2.695,-8.43,0,0,90,"C","M",0.7,0,""},
{"BatCover","c",0.05,0.21,0.21,2.3,2.735,-8.43,0,0,90,"R","P",0,0,""},
{"BatBolt","b",0.12,0.05,0.04,2.3,2.7,-8.53,0,0,0,"C","M",0.7,0,""},
{"BatPost","c",0.1,0.1,0.1,2.68,2.66,-8.43,0,0,90,"C","M",0.6,0,""},
{"BatClamp","c",0.07,0.17,0.17,2.68,2.695,-8.43,0,0,90,"C","M",0.7,0,""},
{"BatCover","c",0.05,0.21,0.21,2.68,2.735,-8.43,0,0,90,"K","P",0,0,""},
{"BatBolt","b",0.12,0.05,0.04,2.68,2.7,-8.53,0,0,0,"C","M",0.7,0,""},
{"BatLip","b",0.06,0.05,0.6,2.1,2.07,-8.43,0,0,0,"D","M",0.3,0,""},
{"BatLip","b",0.06,0.05,0.6,2.88,2.07,-8.43,0,0,0,"D","M",0.3,0,""},
{"BatRod","c",0.5,0.04,0.04,2.06,2.3,-8.26,0,0,0,"C","M",0.6,0,""},
{"BatRod","c",0.5,0.04,0.04,2.92,2.3,-8.26,0,0,0,"C","M",0.6,0,""},
{"BatCableP","b",0.045,0.045,0.83,2.3,2.72,-8.015,0,0,0,"R","P",0,0,""},
{"BatCableP","s",0.06,0.06,0.06,2.3,2.72,-7.6,0,0,0,"R","P",0,0,""},
{"BatCableP","b",0.44,0.045,0.045,2.52,2.72,-7.6,0,0,0,"R","P",0,0,""},
{"BatCableP","b",0.045,0.2,0.045,2.74,2.82,-7.6,0,0,0,"R","P",0,0,""},
{"StarterRelay","b",0.14,0.22,0.18,2.79,2.9,-7.58,0,0,0,"D","M",0.3,0,""},
{"RelayTerm","b",0.04,0.05,0.04,2.76,3.03,-7.62,0,0,0,"C","M",0.7,0,""},
{"RelayTerm","b",0.04,0.05,0.04,2.82,3.03,-7.54,0,0,0,"C","M",0.7,0,""},
{"RelayBracket","b",0.03,0.26,0.24,2.86,2.9,-7.58,0,0,0,"K","M",0.2,0,""},
{"BatCableN","b",0.18,0.045,0.045,2.77,2.68,-8.43,0,0,0,"K","P",0,0,""},
{"BatGround","b",0.05,0.1,0.1,2.86,2.68,-8.43,0,0,0,"C","M",0.6,0,""},
{"RadSupport","b",0.16,1.5,0.1,-2.6718,2.65,-9.43,0,0,0,"K","P",0,0,""},
{"RadSupport","b",0.16,1.5,0.1,2.6718,2.65,-9.43,0,0,0,"K","P",0,0,""},
{"RadSupport","b",5.694,0.14,0.1,0,3.33,-9.43,0,0,0,"K","P",0,0,""},
{"RadSupport","b",5.694,0.14,0.1,0,1.97,-9.43,0,0,0,"K","P",0,0,""},
{"RadBracket","b",0.16,0.08,0.26,-1.752,3.25,-9.33,0,0,0,"K","P",0,0,""},
{"RadBracket","b",0.16,0.08,0.26,-1.752,1.99,-9.33,0,0,0,"K","P",0,0,""},
{"RadBracket","b",0.16,0.08,0.26,1.752,3.25,-9.33,0,0,0,"K","P",0,0,""},
{"RadBracket","b",0.16,0.08,0.26,1.752,1.99,-9.33,0,0,0,"K","P",0,0,""},
{"RadCore","b",4.38,1,0.16,0,2.55,-9.2,0,0,0,"CU2","M",0.15,0,""},
{"RadChannel","b",0.08,1,0.2,-2.2484,2.55,-9.2,0,0,0,"K","M",0.2,0,""},
{"RadChannel","b",0.08,1,0.2,2.2484,2.55,-9.2,0,0,0,"K","M",0.2,0,""},
{"RadFin","b",0.03,0.96,0.02,-1.752,2.55,-9.295,0,0,0,"CU","M",0.5,0,""},
{"RadFin","b",0.03,0.96,0.02,-1.168,2.55,-9.295,0,0,0,"CU","M",0.5,0,""},
{"RadFin","b",0.03,0.96,0.02,-0.584,2.55,-9.295,0,0,0,"CU","M",0.5,0,""},
{"RadFin","b",0.03,0.96,0.02,0,2.55,-9.295,0,0,0,"CU","M",0.5,0,""},
{"RadFin","b",0.03,0.96,0.02,0.584,2.55,-9.295,0,0,0,"CU","M",0.5,0,""},
{"RadFin","b",0.03,0.96,0.02,1.168,2.55,-9.295,0,0,0,"CU","M",0.5,0,""},
{"RadFin","b",0.03,0.96,0.02,1.752,2.55,-9.295,0,0,0,"CU","M",0.5,0,""},
{"RadTube","b",4.3216,0.03,0.025,0,2.2,-9.31,0,0,0,"K","M",0.1,0,""},
{"RadTube","b",4.3216,0.03,0.025,0,2.4,-9.31,0,0,0,"K","M",0.1,0,""},
{"RadTube","b",4.3216,0.03,0.025,0,2.6,-9.31,0,0,0,"K","M",0.1,0,""},
{"RadTube","b",4.3216,0.03,0.025,0,2.8,-9.31,0,0,0,"K","M",0.1,0,""},
{"RadTube","b",4.3216,0.03,0.025,0,2.95,-9.31,0,0,0,"K","M",0.1,0,""},
{"RadFin","b",0.03,0.96,0.02,-1.752,2.55,-9.105,0,0,0,"CU","M",0.5,0,""},
{"RadFin","b",0.03,0.96,0.02,-1.168,2.55,-9.105,0,0,0,"CU","M",0.5,0,""},
{"RadFin","b",0.03,0.96,0.02,-0.584,2.55,-9.105,0,0,0,"CU","M",0.5,0,""},
{"RadFin","b",0.03,0.96,0.02,0,2.55,-9.105,0,0,0,"CU","M",0.5,0,""},
{"RadFin","b",0.03,0.96,0.02,0.584,2.55,-9.105,0,0,0,"CU","M",0.5,0,""},
{"RadFin","b",0.03,0.96,0.02,1.168,2.55,-9.105,0,0,0,"CU","M",0.5,0,""},
{"RadFin","b",0.03,0.96,0.02,1.752,2.55,-9.105,0,0,0,"CU","M",0.5,0,""},
{"RadTube","b",4.3216,0.03,0.025,0,2.2,-9.09,0,0,0,"K","M",0.1,0,""},
{"RadTube","b",4.3216,0.03,0.025,0,2.4,-9.09,0,0,0,"K","M",0.1,0,""},
{"RadTube","b",4.3216,0.03,0.025,0,2.6,-9.09,0,0,0,"K","M",0.1,0,""},
{"RadTube","b",4.3216,0.03,0.025,0,2.8,-9.09,0,0,0,"K","M",0.1,0,""},
{"RadTube","b",4.3216,0.03,0.025,0,2.95,-9.09,0,0,0,"K","M",0.1,0,""},
{"RadTank","c",4.526,0.3,0.3,0,3.13,-9.2,0,0,0,"K","P",0,0,""},
{"RadTankEnd","s",0.3,0.3,0.3,-2.263,3.13,-9.2,0,0,0,"K","P",0,0,""},
{"RadTankEnd","s",0.3,0.3,0.3,2.263,3.13,-9.2,0,0,0,"K","P",0,0,""},
{"RadRib","c",0.05,0.32,0.32,-1.606,3.13,-9.2,0,0,0,"D","P",0,0,""},
{"RadRib","c",0.05,0.32,0.32,0,3.13,-9.2,0,0,0,"D","P",0,0,""},
{"RadRib","c",0.05,0.32,0.32,1.606,3.13,-9.2,0,0,0,"D","P",0,0,""},
{"RadTank","c",4.526,0.3,0.3,0,1.97,-9.2,0,0,0,"K","P",0,0,""},
{"RadTankEnd","s",0.3,0.3,0.3,-2.263,1.97,-9.2,0,0,0,"K","P",0,0,""},
{"RadTankEnd","s",0.3,0.3,0.3,2.263,1.97,-9.2,0,0,0,"K","P",0,0,""},
{"RadRib","c",0.05,0.32,0.32,-1.606,1.97,-9.2,0,0,0,"D","P",0,0,""},
{"RadRib","c",0.05,0.32,0.32,0,1.97,-9.2,0,0,0,"D","P",0,0,""},
{"RadRib","c",0.05,0.32,0.32,1.606,1.97,-9.2,0,0,0,"D","P",0,0,""},
{"RadBand","b",4.4384,0.04,0.24,0,3,-9.2,0,0,0,"C","M",0.5,0,""},
{"RadBand","b",4.4384,0.04,0.24,0,2.1,-9.2,0,0,0,"C","M",0.5,0,""},
{"RadLabel","b",0.5,0.012,0.18,0.55,3.287,-9.2,0,0,0,"YL","P",0,0,""},
{"RadLabel","b",0.5,0.013,0.04,0.55,3.297,-9.2,0,0,0,"R","P",0,0,""},
{"RadNeck","c",0.22,0.26,0.26,-0.75,3.13,-8.96,0,90,0,"K","P",0,0,""},
{"RadBead","c",0.04,0.29,0.29,-0.75,3.13,-8.88,0,90,0,"C","M",0.6,0,""},
{"RadNeck","c",0.22,0.26,0.26,1.1,1.97,-8.96,0,90,0,"K","P",0,0,""},
{"RadBead","c",0.04,0.29,0.29,1.1,1.97,-8.88,0,90,0,"C","M",0.6,0,""},
{"RadFiller","c",0.16,0.2,0.2,-1.25,3.15,-8.99,0,90,0,"K","P",0,0,""},
{"RadCap","c",0.07,0.3,0.3,-1.25,3.15,-8.875,0,90,0,"C","M",0.8,0,""},
{"RadCap","c",0.03,0.33,0.33,-1.25,3.15,-8.84,0,90,0,"H","M",0.6,0,""},
{"RadCapLever","b",0.2,0.03,0.04,-1.25,3.15,-8.815,0,0,0,"K","P",0,0,""},
{"RadNipple","c",0.12,0.07,0.07,-1.4,3.15,-8.98,0,0,0,"C","M",0.6,0,""},
{"ShroudRing","b",0.27,0.05,0.24,0,3.05,-8.92,0,0,-0,"K","P",0,0,""},
{"ShroudRing","b",0.27,0.05,0.24,0.25,2.983,-8.92,0,0,-30,"K","P",0,0,""},
{"ShroudRing","b",0.27,0.05,0.24,0.433,2.8,-8.92,0,0,-60,"K","P",0,0,""},
{"ShroudRing","b",0.27,0.05,0.24,0.5,2.55,-8.92,0,0,-90,"K","P",0,0,""},
{"ShroudRing","b",0.27,0.05,0.24,0.433,2.3,-8.92,0,0,-120,"K","P",0,0,""},
{"ShroudRing","b",0.27,0.05,0.24,0.25,2.117,-8.92,0,0,-150,"K","P",0,0,""},
{"ShroudRing","b",0.27,0.05,0.24,0,2.05,-8.92,0,0,-180,"K","P",0,0,""},
{"ShroudRing","b",0.27,0.05,0.24,-0.25,2.117,-8.92,0,0,-210,"K","P",0,0,""},
{"ShroudRing","b",0.27,0.05,0.24,-0.433,2.3,-8.92,0,0,-240,"K","P",0,0,""},
{"ShroudRing","b",0.27,0.05,0.24,-0.5,2.55,-8.92,0,0,-270,"K","P",0,0,""},
{"ShroudRing","b",0.27,0.05,0.24,-0.433,2.8,-8.92,0,0,-300,"K","P",0,0,""},
{"ShroudRing","b",0.27,0.05,0.24,-0.25,2.983,-8.92,0,0,-330,"K","P",0,0,""},
{"ShroudMouth","b",1.3,0.06,0.08,0,3.04,-9.08,0,0,0,"K","P",0,0,""},
{"ShroudMouth","b",1.3,0.06,0.08,0,2.06,-9.08,0,0,0,"K","P",0,0,""},
{"ShroudMouth","b",0.06,0.98,0.08,-0.65,2.55,-9.08,0,0,0,"K","P",0,0,""},
{"ShroudArm","b",0.95,0.06,0.24,-1.46,2.55,-8.92,0,0,0,"K","P",0,0,""},
{"ShroudFlange","b",0.06,1,0.26,-2.1754,2.55,-8.92,0,0,0,"K","P",0,0,""},
{"ShroudClip","b",0.05,0.05,0.28,-2.1754,2.2,-8.92,0,0,0,"C","M",0.6,0,""},
{"ShroudClip","b",0.05,0.05,0.28,-2.1754,2.9,-8.92,0,0,0,"C","M",0.6,0,""},
{"ShroudMouth","b",0.06,0.98,0.08,0.65,2.55,-9.08,0,0,0,"K","P",0,0,""},
{"ShroudArm","b",0.95,0.06,0.24,1.46,2.55,-8.92,0,0,0,"K","P",0,0,""},
{"ShroudFlange","b",0.06,1,0.26,2.1754,2.55,-8.92,0,0,0,"K","P",0,0,""},
{"ShroudClip","b",0.05,0.05,0.28,2.1754,2.2,-8.92,0,0,0,"C","M",0.6,0,""},
{"ShroudClip","b",0.05,0.05,0.28,2.1754,2.9,-8.92,0,0,0,"C","M",0.6,0,""},
{"HoseUp","s",0.2,0.2,0.2,-0.75,3.13,-8.86,0,0,0,"K","P",0,0,""},
{"HoseUp","c",0.46,0.2,0.2,-0.75,3.13,-8.63,0,90,0,"K","P",0,0,""},
{"HoseUp","s",0.2,0.2,0.2,-0.75,3.13,-8.4,0,0,0,"K","P",0,0,""},
{"HoseUp","c",1.442,0.2,0.2,-1.15,3.13,-7.8,0,56.31,0,"K","P",0,0,""},
{"HoseUp","s",0.2,0.2,0.2,-1.55,3.13,-7.2,0,0,0,"K","P",0,0,""},
{"HoseUp","c",0.5,0.2,0.2,-1.55,3.13,-6.975,0,90,0,"K","P",0,0,""},
{"ThermoBody","c",0.22,0.32,0.32,-1.55,3.13,-6.5,0,0,90,"H","M",0.4,0,""},
{"ThermoCap","c",0.05,0.36,0.36,-1.55,3.265,-6.5,0,0,90,"C","M",0.7,0,""},
{"ThermoNeck","c",0.22,0.24,0.24,-1.55,3.13,-6.72,0,90,0,"H","M",0.4,0,""},
{"ThermoPad","b",0.34,0.1,0.3,-1.52,2.98,-6.5,0,0,0,"D","M",0.3,0,""},
{"ThermoBolt","c",0.04,0.06,0.06,-1.65,3.31,-6.5,0,0,90,"C","M",0.7,0,""},
{"ThermoBolt","c",0.04,0.06,0.06,-1.45,3.31,-6.5,0,0,90,"C","M",0.7,0,""},
{"HoseClamp","c",0.06,0.27,0.27,-0.75,3.13,-8.9,0,90,0,"C","M",0.8,0,""},
{"HoseClamp","c",0.06,0.27,0.27,-1.55,3.13,-6.8,0,90,0,"C","M",0.8,0,""},
{"WaterPump","c",0.24,0.5,0.5,1.1,2.43,-6.5,0,90,0,"D","M",0.3,0,""},
{"WaterPumpPlate","c",0.05,0.54,0.54,1.1,2.43,-6.65,0,90,0,"H","M",0.4,0,""},
{"WaterPumpBolt","c",0.04,0.06,0.06,1.3,2.43,-6.69,0,90,0,"C","M",0.7,0,""},
{"WaterPumpBolt","c",0.04,0.06,0.06,0.9,2.43,-6.69,0,90,0,"C","M",0.7,0,""},
{"WaterPumpBolt","c",0.04,0.06,0.06,1.1,2.63,-6.69,0,90,0,"C","M",0.7,0,""},
{"WaterPumpBolt","c",0.04,0.06,0.06,1.1,2.23,-6.69,0,90,0,"C","M",0.7,0,""},
{"PumpNeck","c",0.22,0.26,0.26,1.1,2.13,-6.5,0,0,90,"D","M",0.3,0,""},
{"HoseLow","s",0.24,0.24,0.24,1.1,1.97,-6.5,0,0,0,"K","P",0,0,""},
{"HoseLow","c",2.36,0.22,0.22,1.1,1.97,-7.68,0,90,0,"K","P",0,0,""},
{"HoseLow","s",0.22,0.22,0.22,1.1,1.97,-8.86,0,0,0,"K","P",0,0,""},
{"HoseClamp","c",0.06,0.29,0.29,1.1,2.07,-6.5,0,0,90,"C","M",0.8,0,""},
{"HoseClamp","c",0.06,0.3,0.3,1.1,1.97,-8.9,0,90,0,"C","M",0.8,0,""},
{"OverflowTray","b",0.74,0.04,0.52,-2.49,2,-8.43,0,0,0,"D","P",0,0,""},
{"Overflow","b",0.64,0.56,0.46,-2.49,2.3,-8.43,0,0,0,"WF","P",0,0.5,""},
{"OverflowFluid","b",0.6,0.28,0.42,-2.49,2.18,-8.43,0,0,0,"GN","P",0,0.3,""},
{"OverflowShoulder","b",0.5,0.06,0.36,-2.49,2.61,-8.43,0,0,0,"WF","P",0,0.5,""},
{"OverflowNeck","c",0.06,0.2,0.2,-2.49,2.67,-8.43,0,0,90,"WF","P",0,0.4,""},
{"OverflowCap","c",0.1,0.28,0.28,-2.49,2.74,-8.43,0,0,90,"R","P",0,0,""},
{"OverflowCapRing","c",0.03,0.3,0.3,-2.49,2.795,-8.43,0,0,90,"K","P",0,0,""},
{"OverflowLine","b",0.32,0.015,0.01,-2.49,2.5,-8.665,0,0,0,"K","P",0,0,""},
{"OverflowLine","b",0.2,0.015,0.01,-2.49,2.12,-8.665,0,0,0,"K","P",0,0,""},
{"OverflowStrap","b",0.04,0.06,0.5,-2.82,2.3,-8.43,0,0,0,"D","M",0.3,0,""},
{"OverflowHose","c",0.22,0.07,0.07,-2.49,3.15,-8.98,0,0,0,"K","P",0,0,""},
{"OverflowHose","s",0.08,0.08,0.08,-2.6,3.15,-8.98,0,0,0,"K","P",0,0,""},
{"OverflowHose","c",0.75,0.07,0.07,-2.6,2.775,-8.98,0,0,90,"K","P",0,0,""},
{"OverflowHose","s",0.08,0.08,0.08,-2.6,2.4,-8.98,0,0,0,"K","P",0,0,""},
{"OverflowHose","c",0.29,0.07,0.07,-2.6,2.4,-8.835,0,90,0,"K","P",0,0,""},
{"OverflowNipple","c",0.06,0.09,0.09,-2.6,2.4,-8.67,0,90,0,"C","M",0.6,0,""},
{"FuseBox","b",0.4,0.24,0.38,2.62,2.18,-3.95,0,0,0,"K","P",0,0,""},
{"FuseBase","b",0.44,0.04,0.42,2.62,2.06,-3.95,0,0,0,"D","P",0,0,""},
{"FuseLid","b",0.44,0.06,0.42,2.62,2.33,-3.95,0,0,0,"D","P",0,0,""},
{"FuseRib","b",0.2,0.02,0.03,2.54,2.375,-4.05,0,0,0,"K","P",0,0,""},
{"FuseRib","b",0.2,0.02,0.03,2.54,2.375,-3.95,0,0,0,"K","P",0,0,""},
{"FuseRib","b",0.2,0.02,0.03,2.54,2.375,-3.85,0,0,0,"K","P",0,0,""},
{"FuseLabel","b",0.12,0.012,0.12,2.74,2.366,-3.95,0,0,0,"R","P",0,0,""},
{"FuseLatch","b",0.06,0.14,0.03,2.49,2.24,-4.165,0,0,0,"D","P",0,0,""},
{"FuseLatch","b",0.06,0.14,0.03,2.75,2.24,-4.165,0,0,0,"D","P",0,0,""},
{"FuseGrommet","c",0.04,0.16,0.16,2.62,2.18,-3.73,0,90,0,"K","P",0,0,""},
{"RelayFeed","b",0.06,0.6,0.06,2.78,2.685,-4.12,0,0,0,"K","P",0,0,""},
{"WireLoom","b",0.06,0.06,1.7,2.78,3,-6.7,0,0,0,"K","P",0,0,""},
{"AltTerm","b",0.06,0.06,0.05,-1.62,2.81,-7,0,0,0,"C","M",0.7,0,""},
{"AltWire","b",0.045,0.2,0.045,-1.62,2.9,-7,0,0,0,"K","P",0,0,""},
{"AltWire","b",0.24,0.045,0.045,-1.74,3,-7,0,0,0,"K","P",0,0,""},
{"WireLoom","b",0.06,0.06,1.15,-2.78,3,-6.425,0,0,0,"K","P",0,0,""},
{"LoomDrop","b",0.06,0.4,0.06,-2.78,2.8,-4.2,0,0,0,"K","P",0,0,""},
{"HornRelay","b",0.14,0.2,0.16,-2.8,2.55,-4.2,0,0,0,"D","M",0.3,0,""},
{"RelayTerm","b",0.04,0.04,0.04,-2.8,2.67,-4.2,0,0,0,"C","M",0.7,0,""},
{"MasterRes","b",0.3,0.13,0.28,-2.64,3.29,-4.5,0,0,0,"WF","P",0,0.35,""},
{"MasterFluid","b",0.26,0.06,0.24,-2.64,3.27,-4.5,0,0,0,"AM","P",0,0.2,""},
{"MasterBase","b",0.2,0.04,0.2,-2.64,3.23,-4.5,0,0,0,"K","P",0,0,""},
{"MasterDivider","b",0.28,0.1,0.015,-2.64,3.3,-4.5,0,0,0,"K","P",0,0,""},
{"MasterCap","c",0.11,0.11,0.11,-2.64,3.385,-4.57,0,0,90,"K","P",0,0,""},
{"MasterCapRing","c",0.02,0.125,0.125,-2.64,3.42,-4.57,0,0,90,"D","P",0,0,""},
{"MasterCap","c",0.11,0.11,0.11,-2.64,3.385,-4.43,0,0,90,"K","P",0,0,""},
{"MasterCapRing","c",0.02,0.125,0.125,-2.64,3.42,-4.43,0,0,90,"D","P",0,0,""},
{"MasterStrap","b",0.04,0.015,0.16,-2.64,3.4,-4.5,0,0,0,"K","P",0,0,""},
{"MasterFlange","b",0.28,0.28,0.03,-2.64,3.1,-4.17,0,0,0,"H","M",0.4,0,""},
{"BoosterSeam","c",0.04,0.5,0.5,-2.64,3.1,-4.06,0,90,0,"H","M",0.5,0,""},
{"BoosterSeam","c",0.04,0.48,0.48,-2.64,3.1,-4.06,0,90,0,"H","M",0.5,0,""},
{"BrakeFit","b",0.05,0.05,0.12,-2.64,3.1,-5.1,0,0,0,"C","M",0.7,0,""},
{"BrakeLine","c",0.205,0.03,0.03,-2.7425,3.1,-5.1,0,0,0,"S","M",0.5,0,""},
{"BrakeLine","c",0.75,0.03,0.03,-2.845,2.725,-5.1,0,0,90,"S","M",0.5,0,""},
{"BrakeBlock","b",0.08,0.12,0.1,-2.82,2.35,-5.1,0,0,0,"K","M",0.4,0,""},
{"BrakeLine","c",1.8,0.03,0.03,-2.845,2.35,-6,0,90,0,"S","M",0.5,0,""},
{"BrakeGrommet","c",0.05,0.14,0.14,-2.88,2.35,-6.9,0,0,0,"K","P",0,0,""},
{"Coil","c",0.3,0.19,0.19,-0.3,2.55,-3.9,0,0,90,"D","M",0.3,0,""},
{"CoilBand","c",0.04,0.22,0.22,-0.3,2.48,-3.9,0,0,90,"C","M",0.6,0,""},
{"CoilCap","c",0.08,0.2,0.2,-0.3,2.72,-3.9,0,0,90,"K","P",0,0,""},
{"CoilTower","c",0.08,0.1,0.1,-0.3,2.79,-3.9,0,0,90,"K","P",0,0,""},
{"CoilTerm","c",0.04,0.045,0.045,-0.36,2.77,-3.84,0,0,90,"C","M",0.7,0,""},
{"CoilWire","b",0.025,0.025,0.12,-0.36,2.77,-3.78,0,0,0,"K","P",0,0,""},
{"CoilTerm","c",0.04,0.045,0.045,-0.24,2.77,-3.84,0,0,90,"C","M",0.7,0,""},
{"CoilWire","b",0.025,0.025,0.12,-0.24,2.77,-3.78,0,0,0,"K","P",0,0,""},
{"CoilGrommet","c",0.04,0.16,0.16,-0.3,2.77,-3.72,0,90,0,"K","P",0,0,""},
{"CoilBracket","b",0.2,0.04,0.1,-0.3,2.44,-3.76,0,0,0,"D","M",0.3,0,""},
{"CowlSeal","b",3.65,0.04,0.05,0,3.34,-4.2,0,0,0,"K","P",0,0,""},
{"CowlEnd","b",0.06,0.24,0.38,-1.9418,3.2,-3.9,0,0,0,"K","P",0,0,""},
{"CowlEnd","b",0.06,0.24,0.38,1.9418,3.2,-3.9,0,0,0,"K","P",0,0,""},
{"CowlScrew","c",0.02,0.05,0.05,-1.606,3.335,-4.1,0,0,90,"C","M",0.7,0,""},
{"CowlScrew","c",0.02,0.05,0.05,0,3.335,-4.1,0,0,90,"C","M",0.7,0,""},
{"CowlScrew","c",0.02,0.05,0.05,1.606,3.335,-4.1,0,0,90,"C","M",0.7,0,""},
{"ExhPipe","c",7.5,0.2,0.2,-0.8,1,-0.5,0,90,0,"S","M",0.3,0,""},
{"ExhPipe","c",7.5,0.2,0.2,0.8,1,-0.5,0,90,0,"S","M",0.3,0,""},
{"DriveShaft","c",5,0.16,0.16,0,1,-1.5,0,90,0,"D","M",0.2,0,""},
{"Diff","s",0.7,0.6,0.6,0,1,3.2,0,0,0,"D","M",0.3,0,""}
}
local COLS = {
	LT = Color3.fromRGB(20, 20, 23),
	B = Config.BodyColor, K = Color3.fromRGB(12, 12, 14), G = Color3.fromRGB(18, 24, 32), C = Color3.fromRGB(205, 209, 217),
	T = Color3.fromRGB(10, 10, 12), W = Color3.fromRGB(214, 208, 192), R = Color3.fromRGB(200, 20, 20), A = Color3.fromRGB(255, 150, 0),
	D = Color3.fromRGB(46, 47, 53), L = Color3.fromRGB(60, 0, 0), H = Color3.fromRGB(150, 155, 160), WF = Color3.fromRGB(235, 238, 240),
	PL = Color3.fromRGB(235, 235, 235), C2 = Color3.fromRGB(238, 241, 247), S = Color3.fromRGB(160, 166, 176),
	BK = Color3.fromRGB(6, 6, 8), WB = Color3.fromRGB(255, 238, 200),
	GN = Color3.fromRGB(46, 180, 96), AM = Color3.fromRGB(190, 120, 30), YL = Color3.fromRGB(236, 196, 40),
	CU = Color3.fromRGB(205, 140, 70), CU2 = Color3.fromRGB(112, 74, 40),
}
local MATS = { P = Enum.Material.SmoothPlastic, M = Enum.Material.Metal, N = Enum.Material.Neon, G = Enum.Material.Glass, F = Enum.Material.Fabric }
if Config.CheapGlass then MATS.G = Enum.Material.SmoothPlastic end
local SHAPES = { b = "block", c = "cyl", s = "ball", w = "wedge" }
local CAR_NAME = "1970_Dodge_Charger_RTChargerToretto"
if Config.Lite == true and Config.LiteMode == "off" then Config.LiteMode = "lite" end
local LITE = Config.LiteMode ~= "off"
local LITE_SKIP = { LipBolt = true, DiscHole = true, RadFin = true, StrutBolt = true, Clamp = true, EngRibs = true, AltFin = true }
local LITE_SKIP2 = {
	TreadLug = true, TreadOutRib = true, SpokeRidge = true, ForkRidge = true, Lug = true,
	CaliperBolt = true, CaliperLogo = true, EmblemH = true, EmblemV = true,
	DoorTrim = true, PlugBoot = true, PlugWire = true,
	BatCell = true, BatRod = true, BatBolt = true, OverflowLine = true, OverflowNipple = true, FuseRib = true, CoilTerm = true, CoilWire = true, CowlScrew = true, MasterCapRing = true, BoosterSeam = true, RadTube = true, RadRib = true, RadBead = true, ShroudRing = true, ShroudClip = true, RadLabel = true, WaterPumpBolt = true, ThermoBolt = true, RelayTerm = true, RadCapLever = true,
	BlowerBolt = true, HoseClamp = true, StrutNut = true, CowlSlat = true, OilFilterCap = true,
}
local TIRE_PARTS = {}
for _, n in ipairs({
	"Tire", "SideWall", "SideWallOut", "TreadRib", "TreadLug", "TreadOutBase", "TreadOutRib",
	"WheelFloor", "RimLip", "RimStep", "LipBolt", "BrakeDisc", "DiscHole", "DiscHat",
	"SpokeRoot", "SpokeRidge", "SpokeFork", "ForkRidge", "Lug",
	"HubPlate", "HubRing", "HubCap", "EmblemRed", "EmblemH", "EmblemV",
	"Caliper", "CaliperLogo", "CaliperBolt",
}) do TIRE_PARTS[n] = true end
local DOOR_NAMES = {}
for _, n in ipairs({
	"Door", "DoorTrim", "DoorGlass", "DoorSkin", "LowerBead", "BeltMolding", "ShoulderRidge",
	"HandlePocket", "Handle", "HandlePost", "HandleButton", "LockRing", "LockSlot",
	"MirrorArm", "MirrorHead", "MirrorGlass",
	"DoorPanelIn", "DoorCap", "DoorStrip", "Armrest", "DoorPull", "DoorPullPost",
	"CrankRosette", "CrankHub", "CrankPivot", "DoorLock", "DoorPocket", "DoorPocketLip",
	"SpeakerRing", "SpeakerGrille",
}) do DOOR_NAMES[n] = true end
local DOOR_ZMIN, DOOR_ZMAX = -2.35, 2.05
local DOOR_HINGE = CFrame.new(-3.5 * S, 0, -2.42 * S)
local DOOR_HINGE_INV = DOOR_HINGE:Inverse()
local function doorSetup(c)
	local items = {}
	local winOf, crankOf = {}, {}
	for _, g in ipairs(c.win or {}) do winOf[g.w] = g end
	for _, k in ipairs(c.crank or {}) do crankOf[k.w] = k end
	local dr = Instance.new("Part")
	dr.Name = "DoorRoot"
	dr.Size = Vector3.new(0.2, 0.2, 0.2) * S
	dr.Transparency = 1
	dr.Anchored = false
	dr.CanCollide = false
	dr.CanQuery = false
	dr.CanTouch = false
	dr.Massless = true
	dr.CastShadow = false
	dr.Parent = c.model
	local dw = Instance.new("Weld")
	dw.Part0 = c.root
	dw.Part1 = dr
	dw.C0 = CFrame.new()
	dw.Parent = dr
	c.doorW = dw
	for _, p in ipairs(c.model:GetChildren()) do
		if DOOR_NAMES[p.Name] and p:IsA("BasePart") then
			local w = p:FindFirstChildOfClass("Weld")
			if w and w.Part0 == c.root and w.Part1 == p then
				local pos = w.C0.Position
				local x, z = pos.X / S, pos.Z / S
				if x < -2.3 and z >= DOOR_ZMIN and z <= DOOR_ZMAX then
					local g, k = winOf[w], crankOf[w]
					w.Part0 = dr
					items[#items + 1] = { w = w, base = (g and g.base) or (k and k.base) or w.C0, g = g, k = k }
				end
			end
		end
	end
	c.door = items
	c._doorWinQ = nil
	return items
end
local function doorApply(c)
	local a = c.doorAng or 0
	local X = (a ~= 0) and (DOOR_HINGE * CFrame.Angles(0, -a, 0) * DOOR_HINGE_INV) or CFrame.new()
	c.doorX = X
	if c.doorW then c.doorW.C0 = X end
	local list = c.door
	if not list then return end
	local wp = c.winP or 0
	if c._doorWinQ == wp then return end
	c._doorWinQ = wp
	local e = wp * wp * (3 - 2 * wp)
	local d = 1.28 * e * S
	for _, it in ipairs(list) do
		local g, k = it.g, it.k
		if g then
			local dd = (g.sd < 0) and d or 0
			it.w.C0 = CFrame.new(g.sd * 0.2236 * dd, -dd, 0) * g.base
		elseif k then
			it.w.C0 = k.base * CFrame.Angles(k.sd * ((k.sd < 0) and e or 0) * 9 * (Config.CrankDir or 1), 0, 0)
		end
	end
end
local function doorSet(c, a)
	a = a or 0
	if (c.doorAng or 0) == a then return end
	if not c.door then doorSetup(c) end
	c.doorAng = a
	doorApply(c)
end
local HOOD = { names = { BodyCapF = true, HoodRailCapF = true, BayWallCapF = true, HoodBulge = true, HoodEdge = true }, open = math.rad(62) }
HOOD.hinge = CFrame.new(0, 3.62 * S, -3.3 * S)
HOOD.hingeInv = HOOD.hinge:Inverse()
function HOOD.build(c, bodyColor)
	local model = c.model
	local old = model:FindFirstChild("HoodRoot")
	if old then
		if old:GetAttribute("V") == 6 then
			c.hoodW = old:FindFirstChildOfClass("Weld")
			HOOD.stayBuild(c)
			return
		end
		for _, p in ipairs(model:GetChildren()) do
			local w = p:FindFirstChildOfClass("Weld")
			if w and w.Part0 == old then p:Destroy() end
		end
		old:Destroy()
	end
	for _, p in ipairs(model:GetChildren()) do
		if HOOD.names[p.Name] and p:IsA("BasePart") then
			local w = p:FindFirstChildOfClass("Weld")
			if w and w.Part0 == c.root and w.Part1 == p then
				local pos = w.C0.Position
				local x, z = pos.X / S, pos.Z / S
				if math.abs(x) + p.Size.X / S / 2 <= 2.06 and z >= -9.95 and z <= -3.25 then
					p:Destroy()
				end
			end
		end
	end
	local dr = Instance.new("Part")
	dr.Name = "HoodRoot"
	dr:SetAttribute("V", 6)
	dr.Size = Vector3.new(0.2, 0.2, 0.2) * S
	dr.Transparency = 1
	dr.Anchored = false
	dr.CanCollide = false
	dr.CanQuery = false
	dr.CanTouch = false
	dr.Massless = true
	dr.CastShadow = false
	dr.Parent = model
	local dw = Instance.new("Weld")
	dw.Part0 = c.root
	dw.Part1 = dr
	dw.C0 = CFrame.new()
	dw.Parent = dr
	c.hoodW = dw
	local BLK = Color3.fromRGB(12, 12, 14)
	local CHR = Color3.fromRGB(205, 209, 217)
	local function put(nm, sx, sy, sz, px, py, pz, rx, ry, rz, col, mat, refl, cyl, wedge)
		local p = wedge and Instance.new("WedgePart") or Instance.new("Part")
		p.Name = nm
		if cyl and not wedge then p.Shape = Enum.PartType.Cylinder end
		p.Size = Vector3.new(sx, sy, sz) * S
		p.Color = col
		p.Material = mat
		p.Reflectance = refl or 0
		p.Anchored = false
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Massless = true
		p.CastShadow = false
		p.Parent = model
		local w = Instance.new("Weld")
		w.Part0 = dr
		w.Part1 = p
		w.C0 = CFrame.new(px * S, py * S, pz * S) * CFrame.Angles(math.rad(rx), math.rad(ry), math.rad(rz))
		w.Parent = p
		return p
	end
	local PL = Enum.Material.SmoothPlastic
	local MT = Enum.Material.Metal
	local LIN = Color3.fromRGB(26, 26, 30)
	local TOP = 3.70
	local CY = TOP - 0.05
	put("HoodSkin", 5.98, 0.1, 1.17, 0, 3.551, -9.275, -9.9, 0, 0, bodyColor, PL, 0.12)
	put("HoodSkin", 5.98, 0.1, 1.95, 0, CY, -7.725, 0, 0, 0, bodyColor, PL, 0.12)
	put("HoodSkin", 1.89, 0.1, 2.9, -2.045, CY, -5.3, 0, 0, 0, bodyColor, PL, 0.12)
	put("HoodSkin", 1.89, 0.1, 2.9, 2.045, CY, -5.3, 0, 0, 0, bodyColor, PL, 0.12)
	put("HoodSkin", 5.98, 0.1, 0.55, 0, CY, -3.575, 0, 0, 0, bodyColor, PL, 0.12)
	-- V3: capo com dobra (aba) e painel interno rebaixado
	local SLOPE = 3.551 - CY
	local PY = 3.47
	local FY, FH, FT = 3.45, 0.34, 0.07
	for _, sd in ipairs({ -1, 1 }) do
		put("HoodFold", FT, FH, 5.4, sd * 2.955, FY, -6.0, 0, 0, 0, bodyColor, PL, 0.12)
		put("HoodFold", FT, FH, 1.17, sd * 2.955, FY + SLOPE, -9.275, -9.9, 0, 0, bodyColor, PL, 0.12)
	end
	put("HoodFold", 5.98, 0.3, 0.06, 0, 3.32, -9.83, 0, 0, 0, bodyColor, PL, 0.12)
	put("HoodFold", 5.9, 0.17, 0.06, 0, 3.535, -3.335, 0, 0, 0, bodyColor, PL, 0.12)
	put("HoodLiner", 5.84, 0.04, 1.08, 0, PY + SLOPE, -9.26, -9.9, 0, 0, LIN, PL, 0)
	put("HoodLiner", 5.84, 0.04, 1.97, 0, PY, -7.735, 0, 0, 0, LIN, PL, 0)
	put("HoodLiner", 1.84, 0.04, 2.9, -2.0, PY, -5.3, 0, 0, 0, LIN, PL, 0)
	put("HoodLiner", 1.84, 0.04, 2.9, 2.0, PY, -5.3, 0, 0, 0, LIN, PL, 0)
	put("HoodLiner", 5.84, 0.04, 0.51, 0, PY, -3.595, 0, 0, 0, LIN, PL, 0)
	-- V4: cunhas (wedges) nas laterais do capo: chanfro do capo ate o paralama
	do
		local tall = Config.WedgeFlip and 90 or -90
		for _, sd in ipairs({ -1, 1 }) do
			local yw = sd * tall
			put("HoodWedge", 5.4, 0.3, 0.56, sd * 3.27, 3.55, -6.0, 0, yw, 0, bodyColor, PL, 0.12, false, true)
			put("HoodWedge", 1.17, 0.3, 0.56, sd * 3.27, 3.55 + SLOPE, -9.275, -9.9, yw, 0, bodyColor, PL, 0.12, false, true)
		end
	end
	put("HoodHoleWall", 0.04, 0.24, 2.9, -1.08, CY - 0.07, -5.3, 0, 0, 0, BLK, PL, 0)
	put("HoodHoleWall", 0.04, 0.24, 2.9, 1.08, CY - 0.07, -5.3, 0, 0, 0, BLK, PL, 0)
	put("HoodHoleWall", 2.16, 0.24, 0.04, 0, CY - 0.07, -6.73, 0, 0, 0, BLK, PL, 0)
	put("HoodHoleWall", 2.16, 0.24, 0.04, 0, CY - 0.07, -3.87, 0, 0, 0, BLK, PL, 0)
	put("HoodHoleBead", 0.05, 0.03, 2.9, -1.12, TOP + 0.005, -5.3, 0, 0, 0, CHR, MT, 0.5)
	put("HoodHoleBead", 0.05, 0.03, 2.9, 1.12, TOP + 0.005, -5.3, 0, 0, 0, CHR, MT, 0.5)
	put("HoodHoleBead", 2.29, 0.03, 0.05, 0, TOP + 0.005, -6.77, 0, 0, 0, CHR, MT, 0.5)
	put("HoodHoleBead", 2.29, 0.03, 0.05, 0, TOP + 0.005, -3.83, 0, 0, 0, CHR, MT, 0.5)
	put("HoodRib", 0.08, 0.18, 4.6, -2.5, 3.51, -6.2, 0, 0, 0, BLK, PL, 0)
	put("HoodRib", 0.08, 0.18, 4.6, 2.5, 3.51, -6.2, 0, 0, 0, BLK, PL, 0)
	put("HoodRib", 0.08, 0.18, 2.9, -1.3, 3.51, -5.3, 0, 0, 0, BLK, PL, 0)
	put("HoodRib", 0.08, 0.18, 2.9, 1.3, 3.51, -5.3, 0, 0, 0, BLK, PL, 0)
	put("HoodBrace", 5.7, 0.18, 0.15, 0, 3.51, -8.1, 0, 0, 0, BLK, PL, 0)
	put("HoodBrace", 5.7, 0.18, 0.15, 0, 3.51, -7.0, 0, 0, 0, BLK, PL, 0)
	-- V5: parte de baixo do capo com nervuras arredondadas, manta isolante e presilhas
	if Config.LiteMode ~= "super" then
		local RIBC = Color3.fromRGB(46, 47, 53)
		for _, sd in ipairs({ -1, 1 }) do
			put("HoodRibTube", 4.6, 0.13, 0.13, sd * 2.5, 3.42, -6.2, 0, 90, 0, RIBC, PL, 0, true)
			put("HoodRibTube", 2.9, 0.13, 0.13, sd * 1.3, 3.42, -5.3, 0, 90, 0, RIBC, PL, 0, true)
		end
		put("HoodBraceTube", 5.6, 0.13, 0.13, 0, 3.42, -8.1, 0, 0, 0, RIBC, PL, 0, true)
		put("HoodBraceTube", 5.6, 0.13, 0.13, 0, 3.42, -7.0, 0, 0, 0, RIBC, PL, 0, true)
		put("HoodInsul", 3.9, 0.05, 1.45, 0, 3.425, -7.75, 0, 0, 0, Color3.fromRGB(38, 39, 44), Enum.Material.Fabric, 0)
		for _, cx in ipairs({ -1.7, 0, 1.7 }) do
			for _, cz in ipairs({ -8.3, -7.2 }) do
				put("HoodClip", 0.03, 0.14, 0.14, cx, 3.385, cz, 0, 0, 90, BLK, PL, 0, true)
			end
		end
	end
	for _, sd in ipairs({ -1, 1 }) do
				put("HoodPin", 0.3, 0.1, 0.1, sd * 2.4, TOP + 0.15, -8.9, 0, 0, 90, CHR, MT, 0.5, true)
		put("HoodPinCap", 0.04, 0.2, 0.2, sd * 2.4, TOP + 0.31, -8.9, 0, 0, 90, CHR, MT, 0.5, true)
		put("HoodHinge", 0.3, 0.12, 0.3, sd * 2.5, 3.6, -3.42, 0, 0, 0, BLK, PL, 0)
	end
	put("PropBracket", 0.2, 0.08, 0.28, HOOD.stayA0.X / S, 3.405, HOOD.stayA0.Z / S, 0, 0, 0, BLK, PL, 0)
	put("PropEye", 0.12, 0.1, 0.1, HOOD.stayA0.X / S, HOOD.stayA0.Y / S, HOOD.stayA0.Z / S, 0, 0, 0, CHR, MT, 0.5, true)
	HOOD.stayBuild(c)
end
HOOD.stayP = Vector3.new(-2.845, 3.3, -4.6) * S
HOOD.stayA0 = Vector3.new(-2.845, 3.37, -6.0) * S
HOOD.stayTube = 1.3
function HOOD.stayBuild(c)
	local model = c.model
	for _, p in ipairs(model:GetChildren()) do
		if p.Name == "PropTube" or p.Name == "PropRod" or p.Name == "PropCollar" or p.Name == "PropPivot" or p.Name == "PropPlate" then p:Destroy() end
	end
	local function mk(nm, sx, sy, sz, col, mat, refl, shape)
		local p = Instance.new("Part")
		p.Name = nm
		if shape then p.Shape = shape end
		p.Size = Vector3.new(sx, sy, sz) * S
		p.Color = col
		p.Material = mat
		p.Reflectance = refl or 0
		p.Anchored = false
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Massless = true
		p.CastShadow = false
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = model
		local w = Instance.new("Weld")
		w.Part0 = c.root
		w.Part1 = p
		w.C0 = CFrame.new()
		w.Parent = p
		return p, w
	end
	local CYL = Enum.PartType.Cylinder
	local _, pw = mk("PropPlate", 0.03, 0.26, 0.22, Color3.fromRGB(12, 12, 14), Enum.Material.Metal, 0.2)
	pw.C0 = CFrame.new(-2.865 * S, 3.3 * S, -4.6 * S)
	local _, bw = mk("PropPivot", 0.12, 0.12, 0.12, Color3.fromRGB(205, 209, 217), Enum.Material.Metal, 0.6, Enum.PartType.Ball)
	bw.C0 = CFrame.new(HOOD.stayP)
	local _, tw = mk("PropTube", HOOD.stayTube, 0.08, 0.08, Color3.fromRGB(46, 47, 53), Enum.Material.Metal, 0.3, CYL)
	local rod, rw = mk("PropRod", 0.5, 0.045, 0.045, Color3.fromRGB(205, 209, 217), Enum.Material.Metal, 0.8, CYL)
	local _, cw = mk("PropCollar", 0.08, 0.11, 0.11, Color3.fromRGB(12, 12, 14), Enum.Material.SmoothPlastic, 0, CYL)
	c.stay = { tw = tw, rod = rod, rw = rw, cw = cw }
	HOOD.stayUpdate(c)
end
function HOOD.stayUpdate(c)
	local st = c.stay
	if not st or not st.tw.Parent then return end
	local a = c.hoodA or 0
	local X = HOOD.hinge * CFrame.Angles(a, 0, 0) * HOOD.hingeInv
	local A = X * HOOD.stayA0
	local P = HOOD.stayP
	local d = A - P
	local L = d.Magnitude
	if L < 1e-3 then return end
	local dir = d / L
	local rot = (CFrame.lookAt(P, A) * CFrame.Angles(0, math.pi / 2, 0)).Rotation
	local TL = HOOD.stayTube * S
	local RL = math.max(L - TL, 0.12 * S)
	st.tw.C0 = CFrame.new(P + dir * (TL / 2)) * rot
	st.rod.Size = Vector3.new(RL, 0.045 * S, 0.045 * S)
	st.rw.C0 = CFrame.new(P + dir * (TL + RL / 2 - 0.02 * S)) * rot
	st.cw.C0 = CFrame.new(P + dir * TL) * rot
end
function HOOD.step(c, dt)
	if not c.hoodW then return end
	local tg = c.hoodT or 0
	if c.driver and tg > 0 then
		tg = 0
		c.hoodT = 0
	end
	local ta = tg * HOOD.open
	local cur = c.hoodA or 0
	if cur == ta then return end
	cur = cur + (ta - cur) * (1 - math.exp(-5 * dt))
	if math.abs(ta - cur) < 0.002 then cur = ta end
	c.hoodA = cur
	c.hoodW.C0 = HOOD.hinge * CFrame.Angles(cur, 0, 0) * HOOD.hingeInv
	HOOD.stayUpdate(c)
end
do
	local T = {
		open = math.rad(70),
		box = { loc = "trunk", tool = nil, have = { ["Martelo"] = true, ["Chave inglesa"] = true, ["Chave de fenda"] = true } },
		order = { "Martelo", "Chave inglesa", "Chave de fenda" },
	}
	HOOD.T = T
	T.hinge = CFrame.new(0, 3.9 * S, 6.12 * S)
	T.hingeInv = T.hinge:Inverse()
	local CF, V3 = CFrame.new, Vector3.new
	local RED = Color3.fromRGB(196, 32, 36)
	local DRED = Color3.fromRGB(150, 22, 26)
	local STEEL = Color3.fromRGB(190, 194, 202)
	local DK = Color3.fromRGB(22, 22, 26)
	local WOOD = Color3.fromRGB(150, 102, 58)
	local YEL = Color3.fromRGB(238, 190, 30)
	local MT = Enum.Material.Metal
	local PL = Enum.Material.SmoothPlastic
	local WD = Enum.Material.Wood
	local function sp(nm, sx, sy, sz, off, col, mat)
		return { nm = nm, size = V3(sx, sy, sz), off = off, col = col, mat = mat }
	end
	T.LIFT = CF(0, -0.10, 0)
	T.OPEN = math.rad(108)
	T.HING = CF(0, 0.265, -0.44)
	T.HINGINV = T.HING:Inverse()
	do
		local function build()
			local CHR = Color3.fromRGB(216, 219, 226)
			local RUB = Color3.fromRGB(26, 26, 30)
			local ORG = Color3.fromRGB(232, 112, 28)
			local MSTL = Color3.fromRGB(104, 108, 117)
			local AZ = CFrame.Angles(0, math.rad(90), 0)
			local AY = CFrame.Angles(0, 0, math.rad(90))
			local function bl(nm, sx, sy, sz, off, col, mat, tr)
				return { nm = nm, size = V3(sx, sy, sz), off = off, col = col, mat = mat, tr = tr }
			end
			local function cyl(nm, len, dia, off, col, mat)
				return { nm = nm, size = V3(len, dia, dia), off = off, col = col, mat = mat, shape = Enum.PartType.Cylinder }
			end
			local function ball(nm, d, off, col, mat)
				return { nm = nm, size = V3(d, d, d), off = off, col = col, mat = mat, shape = Enum.PartType.Ball }
			end
			local function seg(nm, p1, p2, dia, col, mat)
				-- cilindro ligando dois pontos 3D
				local d = p2 - p1
				local len = d.Magnitude
				d = d.Unit
				local z = d:Cross(V3(0, 1, 0)).Unit
				local y = z:Cross(d)
				return cyl(nm, len + dia * 0.4, dia, CFrame.fromMatrix((p1 + p2) / 2, d, y, z), col, mat)
			end
			local body, lid = {}, {}
			local function add(l, s) l[#l + 1] = s end
			-- corpo: bandeja com cantos arredondados e borda enrolada
			add(body, bl("Floor", 1.8, 0.05, 0.74, CF(0, -0.225, 0), RED, MT))
			add(body, bl("FloorW", 1.68, 0.049, 0.86, CF(0, -0.2255, 0), RED, MT))
			add(body, bl("Lining", 1.7, 0.02, 0.76, CF(0, -0.2, 0), DK, PL))
			add(body, bl("WallF", 1.68, 0.45, 0.05, CF(0, 0.025, 0.405), RED, MT))
			add(body, bl("WallB", 1.68, 0.45, 0.05, CF(0, 0.025, -0.405), RED, MT))
			add(body, bl("WallL", 0.05, 0.45, 0.74, CF(-0.875, 0.025, 0), RED, MT))
			add(body, bl("WallR", 0.05, 0.45, 0.74, CF(0.875, 0.025, 0), RED, MT))
			for _, sx in ipairs({ -1, 1 }) do
				for _, sz in ipairs({ -1, 1 }) do
					add(body, cyl("Corner", 0.5, 0.12, CF(sx * 0.84, 0, sz * 0.37) * AY, RED, MT))
					add(body, ball("CornerCap", 0.13, CF(sx * 0.84, 0.245, sz * 0.37), CHR, MT))
					add(body, ball("CornerFoot", 0.13, CF(sx * 0.84, -0.245, sz * 0.37), RUB, PL))
				end
				add(body, cyl("RimSide", 0.74, 0.07, CF(sx * 0.87, 0.25, 0) * AZ, CHR, MT))
				add(body, cyl("Hinge", 0.22, 0.07, CF(sx * 0.5, 0.265, -0.44), CHR, MT))
				add(body, bl("LatchPlate", 0.2, 0.1, 0.02, CF(sx * 0.55, 0.15, 0.44), CHR, MT))
				add(body, ball("LatchPin", 0.05, CF(sx * 0.55, 0.215, 0.45), MSTL, MT))
			end
			for _, sz in ipairs({ -1, 1 }) do
				add(body, cyl("RimFront", 1.68, 0.07, CF(0, 0.25, sz * 0.4), CHR, MT))
			end
			add(body, bl("Badge", 0.3, 0.1, 0.015, CF(0, 0.02, 0.4375), CHR, MT))
			add(body, bl("BadgeIn", 0.26, 0.06, 0.02, CF(0, 0.02, 0.4385), DK, PL))
			-- tampa (gira na dobradiça)
			add(lid, bl("LidTop", 1.8, 0.04, 0.74, CF(0, 0.43, 0), DRED, MT))
			add(lid, bl("LidTopW", 1.68, 0.039, 0.86, CF(0, 0.4305, 0), DRED, MT))
			add(lid, bl("LidSkirtF", 1.68, 0.165, 0.04, CF(0, 0.3675, 0.41), DRED, MT))
			add(lid, bl("LidSkirtB", 1.68, 0.165, 0.04, CF(0, 0.3675, -0.41), DRED, MT))
			add(lid, bl("LidSkirtL", 0.04, 0.165, 0.74, CF(-0.88, 0.3675, 0), DRED, MT))
			add(lid, bl("LidSkirtR", 0.04, 0.165, 0.74, CF(0.88, 0.3675, 0), DRED, MT))
			add(lid, bl("LidLiner", 1.64, 0.02, 0.7, CF(0, 0.4, 0), DK, PL))
			for _, sx in ipairs({ -1, 1 }) do
				for _, sz in ipairs({ -1, 1 }) do
					add(lid, cyl("LidCorner", 0.165, 0.12, CF(sx * 0.84, 0.3675, sz * 0.37) * AY, DRED, MT))
					add(lid, ball("LidCap", 0.12, CF(sx * 0.84, 0.39, sz * 0.37), DRED, MT))
				end
				add(lid, cyl("LidRimSide", 0.74, 0.08, CF(sx * 0.86, 0.41, 0) * AZ, DRED, MT))
				add(lid, cyl("HandlePost", 0.09, 0.05, CF(sx * 0.32, 0.495, 0) * AY, STEEL, MT))
				add(lid, ball("GripEnd", 0.075, CF(sx * 0.4, 0.53, 0), RUB, PL))
				add(lid, bl("LatchTab", 0.14, 0.14, 0.02, CF(sx * 0.55, 0.29, 0.44), CHR, MT))
			end
			for _, sz in ipairs({ -1, 1 }) do
				add(lid, cyl("LidRimFront", 1.68, 0.08, CF(0, 0.41, sz * 0.39), DRED, MT))
			end
			add(lid, cyl("Grip", 0.8, 0.075, CF(0, 0.53, 0), RUB, PL))
			for _, s in ipairs(lid) do s.lid = true end
			T.boxBody, T.boxLid, T.boxClosed = body, lid, {}
			for _, s in ipairs(body) do T.boxClosed[#T.boxClosed + 1] = s end
			for _, s in ipairs(lid) do T.boxClosed[#T.boxClosed + 1] = s end

			-- martelo de unha: cabo, cabeça com face e garra bipartida curva
			local hammer = {
				bl("Handle", 0.1, 0.1, 0.3, CF(), WOOD, WD, 1),
				cyl("Shaft", 0.82, 0.085, CF(0, 0, 0.01) * AZ, WOOD, WD),
				cyl("Grip", 0.3, 0.11, CF(0, 0, 0.22) * AZ, RUB, PL),
				ball("GripCap", 0.12, CF(0, 0, 0.37), RUB, PL),
				cyl("GripTop", 0.02, 0.118, CF(0, 0, 0.07) * AZ, STEEL, MT),
				cyl("Collar", 0.06, 0.105, CF(0, 0, -0.355) * AZ, STEEL, MT),
				cyl("Cheek", 0.15, 0.13, CF(0, 0, -0.4), STEEL, MT),
				cyl("Neck", 0.08, 0.11, CF(0.115, 0, -0.4), STEEL, MT),
				cyl("Poll", 0.09, 0.125, CF(0.2, 0, -0.4), STEEL, MT),
				cyl("Face", 0.02, 0.13, CF(0.255, 0, -0.4), CHR, MT),
			}
			do
				local path = {
					{ -0.085, -0.4, 0.075, 0.022 },
					{ -0.17, -0.404, 0.066, 0.027 },
					{ -0.24, -0.388, 0.056, 0.033 },
					{ -0.292, -0.35, 0.046, 0.04 },
					{ -0.318, -0.3, 0.036, 0.046 },
				}
				for _, sy in ipairs({ -1, 1 }) do
					for i = 1, #path do
						local p = path[i]
						local pt = V3(p[1], sy * p[4], p[2])
						hammer[#hammer + 1] = ball("ClawJoint", p[3], CF(pt), STEEL, MT)
						if i < #path then
							local q = path[i + 1]
							hammer[#hammer + 1] = seg("Claw", pt, V3(q[1], sy * q[4], q[2]), (p[3] + q[3]) / 2, STEEL, MT)
						end
					end
				end
			end
			-- chave inglesa (ajustável): silhueta chapada feita de cunhas (triângulos), bordas arredondadas por cilindros,
			-- cabo afunilado com painel e furo, cabeça inclinada 15°, mandíbula fixa e móvel, rosca sem-fim com janela
			local function tri(nm, a, b, c, th, col, mat)
				local ab, ac, bc = b - a, c - a, c - b
				local abd, acd, bcd = ab:Dot(ab), ac:Dot(ac), bc:Dot(bc)
				if abd > acd and abd > bcd then
					c, a = a, c
				elseif acd > bcd and acd > abd then
					a, b = b, a
				end
				ab, ac, bc = b - a, c - a, c - b
				local rc = ac:Cross(ab)
				if rc.Magnitude < 1e-6 or bc.Magnitude < 1e-6 then return {} end
				local right = rc.Unit
				local up = bc:Cross(right).Unit
				local back = bc.Unit
				local h = math.max(math.abs(ab:Dot(up)), 0.001)
				local w1 = math.max(math.abs(ab:Dot(back)), 0.001)
				local w2 = math.max(math.abs(ac:Dot(back)), 0.001)
				return {
					{ nm = nm, size = V3(th, h, w1), off = CFrame.fromMatrix((a + b) / 2, right, up, back), col = col, mat = mat, wedge = true },
					{ nm = nm, size = V3(th, h, w2), off = CFrame.fromMatrix((a + c) / 2, -right, up, -back), col = col, mat = mat, wedge = true },
				}
			end
			-- polígono convexo no plano XZ (pts = {x, z}), espessura th no eixo Y, em frame opcional
			local function poly(list, nm, pts, th, col, mat, frame)
				frame = frame or CF()
				local P = {}
				for i, q in ipairs(pts) do P[i] = frame * V3(q[1], 0, q[2]) end
				for i = 2, #P - 1 do
					for _, w in ipairs(tri(nm, P[1], P[i], P[i + 1], th, col, mat)) do list[#list + 1] = w end
				end
			end
			local HF = CF(0, 0, -0.12) * CFrame.Angles(0, math.rad(15), 0)
			local WT, HT = 0.046, 0.06
			local PAN = Color3.fromRGB(166, 171, 180)
			local TZ = 0.5 -- centro da ponta redonda do cabo (cabo mais longo)
			local wrench = { bl("Handle", 0.1, 0.05, 0.3, CF(), STEEL, MT, 1) }
			local function wa(s) wrench[#wrench + 1] = s end
			-- cabo: lâmina afunilada + bordas redondas + ponta redonda com furo
			poly(wrench, "Shank", { { -0.056, -0.04 }, { 0.056, -0.04 }, { 0.042, TZ }, { -0.042, TZ } }, WT, STEEL, MT)
			wa(seg("RailL", V3(-0.056, 0, -0.03), V3(-0.042, 0, TZ), 0.054, STEEL, MT))
			wa(seg("RailR", V3(0.056, 0, -0.03), V3(0.042, 0, TZ), 0.054, STEEL, MT))
			wa(cyl("Tail", 0.054, 0.138, CF(0, 0, TZ) * AY, STEEL, MT))
			wa(cyl("TailRing", 0.056, 0.092, CF(0, 0, TZ) * AY, PAN, MT))
			wa(cyl("TailHole", 0.058, 0.056, CF(0, 0, TZ) * AY, MSTL, MT))
			poly(wrench, "Panel", { { -0.034, 0.02 }, { 0.034, 0.02 }, { 0.026, TZ - 0.09 }, { -0.026, TZ - 0.09 } }, WT + 0.005, PAN, MT)
			-- pescoço: disco de ligação entre cabo e cabeça
			wa(cyl("Joint", 0.058, 0.17, HF * CF(0, 0, 0.045) * AY, STEEL, MT))
			-- cabeça com JANELA VAZADA (x 0.05..0.12, z -0.10..0.0), montada em 4 peças em volta
			poly(wrench, "Head", { { -0.075, 0.075 }, { 0.05, 0.075 }, { 0.05, -0.17 }, { -0.135, -0.17 }, { -0.135, 0.0 } }, HT, STEEL, MT, HF)
			poly(wrench, "HeadTop", { { 0.05, 0.075 }, { 0.075, 0.075 }, { 0.135, 0.0 }, { 0.05, 0.0 } }, HT, STEEL, MT, HF)
			poly(wrench, "HeadSide", { { 0.12, 0.0 }, { 0.135, 0.0 }, { 0.135, -0.17 }, { 0.12, -0.17 } }, HT, STEEL, MT, HF)
			poly(wrench, "HeadBot", { { 0.05, -0.1 }, { 0.12, -0.1 }, { 0.12, -0.17 }, { 0.05, -0.17 } }, HT, STEEL, MT, HF)
			-- mandíbulas menores: fixa (um pouco mais longa) e móvel
			poly(wrench, "JawFixed", { { -0.135, -0.17 }, { -0.057, -0.17 }, { -0.057, -0.285 }, { -0.115, -0.27 } }, HT, STEEL, MT, HF)
			poly(wrench, "JawMoving", { { 0.057, -0.17 }, { 0.135, -0.17 }, { 0.12, -0.255 }, { 0.057, -0.27 } }, HT, CHR, MT, HF)
			-- rosca sem-fim de verdade: cremalheira fina atrás, eixo, núcleo e espiras (sem bloco preto)
			local WX, WZ = 0.085, -0.05
			wa(bl("Rack", 0.07, 0.016, 0.1, HF * CF(WX, 0, WZ), MSTL, MT))
			wa(cyl("WormAxle", 0.112, 0.016, HF * CF(WX, 0, WZ) * AZ, DK, MT))
			wa(cyl("WormCore", 0.096, 0.046, HF * CF(WX, 0, WZ) * AZ, MSTL, MT))
			for k = -4, 4 do
				wa(cyl("WormThread", 0.0085, 0.07, HF * CF(WX, 0, WZ + k * 0.0115) * CFrame.Angles(0, math.rad(14), 0) * AZ, STEEL, MT))
			end
			wa(cyl("WormCapA", 0.01, 0.052, HF * CF(WX, 0, WZ - 0.054) * AZ, CHR, MT))
			wa(cyl("WormCapB", 0.01, 0.052, HF * CF(WX, 0, WZ + 0.054) * AZ, CHR, MT))
			-- tamanho das ferramentas: martelo e chave inglesa ampliados (peças, posições e pegada)
			local KBIG = 1.25
			local function scaleParts(list, k)
				for _, sp_ in ipairs(list) do
					sp_.size = sp_.size * k
					local pos = sp_.off.Position
					sp_.off = CFrame.new(pos * k) * (sp_.off - pos)
				end
			end
			scaleParts(hammer, KBIG)
			scaleParts(wrench, KBIG)
			-- ferramentas: eixo longo em Z, cabeça/ponta em -Z, "Handle" invisível no centro
			T.tools = {
				["Martelo"] = {
					key = Enum.KeyCode.Q, ui = Vector2.new(-130, 30), grip = V3(0, 0, 0.2 * KBIG),
					parts = hammer,
				},
				["Chave inglesa"] = {
					key = Enum.KeyCode.R, ui = Vector2.new(0, 30), grip = V3(0, 0, 0.22 * KBIG),
					parts = wrench,
				},
				["Chave de fenda"] = {
					key = Enum.KeyCode.T, ui = Vector2.new(130, 30), grip = V3(0, 0, 0.2),
					parts = {
						bl("Handle", 0.1, 0.1, 0.3, CF(), ORG, PL, 1),
						cyl("Grip", 0.36, 0.14, CF(0, 0, 0.2) * AZ, ORG, PL),
						ball("GripCap", 0.14, CF(0, 0, 0.38), ORG, PL),
						cyl("Ring", 0.025, 0.148, CF(0, 0, 0.14) * AZ, DK, PL),
						cyl("Ring", 0.025, 0.148, CF(0, 0, 0.2) * AZ, DK, PL),
						cyl("Ring", 0.025, 0.148, CF(0, 0, 0.26) * AZ, DK, PL),
						cyl("Ferrule", 0.07, 0.085, CF(0, 0, -0.015) * AZ, CHR, MT),
						cyl("Shaft", 0.5, 0.045, CF(0, 0, -0.3) * AZ, STEEL, MT),
						bl("Tip", 0.055, 0.02, 0.07, CF(0, 0, -0.57), MSTL, MT),
					},
				},
			}
			T.place = {
				["Martelo"] = CF(-0.15, -0.109, -0.1) * CFrame.Angles(0, math.rad(268), 0),
				["Chave inglesa"] = CF(0.26, -0.159, 0.15) * CFrame.Angles(0, math.rad(-91), 0),
				["Chave de fenda"] = CF(0.35, -0.11, -0.3) * CFrame.Angles(0, math.rad(92), 0) * CFrame.Angles(math.rad(-6), 0, 0),
			}
		end
		build()
	end
	function T.anim(dur, fn, done)
		local t0 = os.clock()
		local con
		local finished = false
		con = RunService.Heartbeat:Connect(function()
			local a = math.clamp((os.clock() - t0) / dur, 0, 1)
			local ok = pcall(fn, a)
			if a >= 1 or not ok then
				con:Disconnect()
				if not finished then
					finished = true
					if done then pcall(done) end
				end
			end
		end)
		return function()
			finished = true
			con:Disconnect()
		end
	end
	local STRUT_A = { x = 3.16, y = 2.5, z = 8.0 }
	local STRUT_B = { x = 3.16, y = 3.6, z = 7.7 }
	function T.bindStruts(c)
		local m = c.model
		local list = {}
		for _, sd in ipairs({ -1, 1 }) do
			local tag = sd < 0 and "L" or "R"
			local o = m:FindFirstChild("TrunkStrutOut" .. tag)
			local r = m:FindFirstChild("TrunkStrutRod" .. tag)
			if o and r then
				local ow = o:FindFirstChildOfClass("Weld")
				local rw = r:FindFirstChildOfClass("Weld")
				if ow and rw then
					list[#list + 1] = { sd = sd, o = o, ow = ow, r = r, rw = rw }
				end
			end
		end
		c.trunkStruts = list
	end
	function T.strutUpdate(c, W)
		local list = c.trunkStruts
		if not list then return end
		for _, st in ipairs(list) do
			local a = V3(st.sd * STRUT_A.x, STRUT_A.y, STRUT_A.z) * S
			local b = W * (V3(st.sd * STRUT_B.x, STRUT_B.y, STRUT_B.z) * S)
			local v = b - a
			local d = v.Magnitude
			if d > 0.01 then
				local dir = v / d
				local lb = d * 0.5 + 0.25 * S
				local lr = math.max(d - lb + 0.4 * S, 0.3 * S)
				st.o.Size = V3(lb, 0.17 * S, 0.17 * S)
				local rot = CFrame.lookAt(V3(0, 0, 0), dir, V3(1, 0, 0)) * CFrame.Angles(0, math.pi / 2, 0)
				st.ow.C0 = CFrame.new(a + dir * (lb / 2)) * rot
				st.r.Size = V3(lr, 0.09 * S, 0.09 * S)
				st.rw.C0 = CFrame.new(b - dir * (lr / 2)) * rot
			end
		end
	end
	function T.build(c)
		local model = c.model
		local stale = model:FindFirstChild("TrunkItems")
		if stale then stale:Destroy() end
		local old = model:FindFirstChild("TrunkRoot")
		if old then
			c.trunkW = old:FindFirstChildOfClass("Weld")
			T.bindStruts(c)
			T.strutUpdate(c, CFrame.new())
			return
		end
		local dr = Instance.new("Part")
		dr.Name = "TrunkRoot"
		dr:SetAttribute("V", 1)
		dr.Size = V3(0.2, 0.2, 0.2) * S
		dr.Transparency = 1
		dr.Anchored = false
		dr.CanCollide = false
		dr.CanQuery = false
		dr.CanTouch = false
		dr.Massless = true
		dr.CastShadow = false
		dr.Parent = model
		local dw = Instance.new("Weld")
		dw.Part0 = c.root
		dw.Part1 = dr
		dw.C0 = CFrame.new()
		dw.Parent = dr
		c.trunkW = dw
		local deckC0, deckPart
		local HW, ZW, ZE = 3.3, 7.44, 9.385
		local th_ = math.rad(6.4188)
		local c_, s_ = math.cos(th_), math.sin(th_)
		local function lidLow(z)
			local dy = -0.11
			local dz = (z - 8 - dy * s_) / c_
			return 3.6819 + dy * c_ - dz * s_
		end
		local function topAt(z)
			return lidLow(z) - 0.05
		end
		for _, p in ipairs(model:GetChildren()) do
			if p:IsA("BasePart") then
				local w = p:FindFirstChildOfClass("Weld")
				if w and w.Part0 == c.root and w.Part1 == p then
					local pos = w.C0.Position
					local x, z = pos.X / S, pos.Z / S
					local nm = p.Name
					if nm == "Body" and math.abs(x) < 0.01 and z > 6.25 and z < 9.35 then
						p:Destroy()
					elseif nm == "RearFrameBot" then
						p.Size = V3(4.0 * S, p.Size.Y, p.Size.Z)
						w.C0 = CFrame.new(0, -0.12 * S, 0) * w.C0
					elseif nm == "TrunkDeck" then
						p.Size = V3(4.06 * S, p.Size.Y, p.Size.Z)
						w.Part0 = dr
						deckC0 = w.C0
						deckPart = p
					elseif nm == "BodyCap" and math.abs(x) < 0.01 and z > 6.05 and z < 9.95 then
						w.Part0 = dr
						p.Size = V3((z > 7.45 and 2 * (HW + 0.04) or 4.06) * S, p.Size.Y, p.Size.Z)
					elseif (nm == "Side" or nm == "SideCap") and z > 7.45 and z < 9.35 and math.abs(x) > 2.5 then
						local wd = p.Size.X / S
						local outer = math.abs(x) + wd / 2
						local nw = outer - HW
						if nw > 0.04 then
							local sg = x < 0 and -1 or 1
							p.Size = V3(nw * S, p.Size.Y, p.Size.Z)
							w.C0 = CFrame.new(sg * (outer + HW) / 2 * S, pos.Y, pos.Z) * (w.C0 - w.C0.Position)
						end
					end
				end
			end
		end
		local function put(nm, sx, sy, sz, px, py, pz, col, mat, base, shape, rx, ry, rz)
			local p = Instance.new("Part")
			p.Name = nm
			if shape then p.Shape = shape end
			p.Size = V3(sx, sy, sz) * S
			p.Color = col
			p.Material = mat
			p.Anchored = false
			p.CanCollide = false
			p.CanQuery = false
			p.CanTouch = false
			p.Massless = true
			p.CastShadow = false
			p.Parent = model
			local w = Instance.new("Weld")
			w.Part0 = base
			w.Part1 = p
			w.C0 = CFrame.new(px * S, py * S, pz * S) * CFrame.Angles(math.rad(rx or 0), math.rad(ry or 0), math.rad(rz or 0))
			w.Parent = p
			return p
		end
		local FAB = Enum.Material.Fabric
		local LINER = Color3.fromRGB(32, 32, 37)
		put("TrunkFloorBlock", 4.0, 0.55, 3.17, 0, 1.225, 7.8, Color3.fromRGB(14, 14, 17), PL, c.root)
		put("TrunkCarpet", 3.96, 0.03, 3.13, 0, 1.515, 7.8, Color3.fromRGB(44, 44, 50), FAB, c.root)
		for _, sd in ipairs({ -1, 1 }) do
			put("TrunkFloorBlockW", 1.4, 0.55, 2.0, sd * 2.6, 1.225, 8.4, Color3.fromRGB(14, 14, 17), PL, c.root)
			put("TrunkCarpetW", 1.4, 0.03, 1.97, sd * 2.6, 1.515, 8.4, Color3.fromRGB(44, 44, 50), FAB, c.root)
		end
		local nTop = topAt(7.42)
		local wsegs = { { 7.42, 8.4 }, { 8.4, 9.385 } }
		for _, sd in ipairs({ -1, 1 }) do
			put("TrunkLiner", 0.05, nTop - 1.5, 7.42 - 6.215, sd * 1.975, (nTop + 1.5) / 2, (6.215 + 7.42) / 2, LINER, FAB, c.root)
			for _, sg in ipairs(wsegs) do
				local tp = topAt(sg[2])
				put("TrunkLiner", 0.05, tp - 1.5, sg[2] - sg[1], sd * 3.275, (tp + 1.5) / 2, (sg[1] + sg[2]) / 2, LINER, FAB, c.root)
			end
			put("TrunkLinerWF", 1.4, nTop - 1.5, 0.05, sd * 2.6, (nTop + 1.5) / 2, 7.41, LINER, FAB, c.root)
			local bTop = topAt(9.385)
			put("TrunkLinerBW", 1.4, bTop - 1.5, 0.05, sd * 2.6, (bTop + 1.5) / 2, 9.36, LINER, FAB, c.root)
		end
		local fTop = topAt(6.24)
		put("TrunkLinerF", 3.9, fTop - 1.5, 0.05, 0, (fTop + 1.5) / 2, 6.24, LINER, FAB, c.root)
		local bTop2 = topAt(9.385)
		put("TrunkLinerB", 3.9, bTop2 - 1.5, 0.05, 0, (bTop2 + 1.5) / 2, 9.36, LINER, FAB, c.root)
		if not LITE then
			local k = 0.676
			local WD, DIA, RIM_IN, TIRE_OUT = 1.55, 2.9, 0.19, 0.30
			local h = WD / 2
			local rimD = DIA - 0.52
			local rimR = rimD / 2
			local hr = h - RIM_IN
			local CHR = Color3.fromRGB(205, 209, 217)
			local CHR2 = Color3.fromRGB(240, 243, 248)
			local STEEL = Color3.fromRGB(172, 178, 186)
			local TIREC = Color3.fromRGB(10, 10, 12)
			local RIBC = Color3.fromRGB(30, 30, 33)
			local LUGC = Color3.fromRGB(44, 44, 49)
			local CYL = Enum.PartType.Cylinder
			local F = CFrame.new(-2.2 * S, (1.535 + 0.775 * k) * S, 8.4 * S) * CFrame.Angles(0, 0, math.rad(90))
			local function wp(nm, sx, sy, sz, lx, ly, lz, rx, ry, rz, col, mat, shape, rf)
				local p = Instance.new("Part")
				p.Name = nm
				if shape then p.Shape = shape end
				p.Size = V3(sx, sy, sz) * k * S
				p.Color = col
				p.Material = mat
				p.Reflectance = rf or 0
				p.Anchored = false
				p.CanCollide = false
				p.CanQuery = false
				p.CanTouch = false
				p.Massless = true
				p.CastShadow = false
				p.Parent = model
				local w = Instance.new("Weld")
				w.Part0 = c.root
				w.Part1 = p
				w.C0 = F * CFrame.new(lx * k * S, ly * k * S, lz * k * S) * CFrame.Angles(math.rad(rx or 0), math.rad(ry or 0), math.rad(rz or 0))
				w.Parent = p
				return p
			end
			local function cx(nm, dd, th, face, col, mat, rf)
				return wp(nm, th, dd, dd, hr + face - th / 2, 0, 0, 0, 0, 0, col, mat, CYL, rf)
			end
			local function bx(nm, th, wd, len, y, z, face, rxd, col, mat, rf)
				return wp(nm, th, wd, len, hr + face - th / 2, y, z, rxd, 0, 0, col, mat, nil, rf)
			end
			local function segm(nm, th, wd, y0, z0, y1, z1, face, col, mat, rf)
				local dy, dz = y1 - y0, z1 - z0
				local len = math.sqrt(dy * dy + dz * dz)
				return bx(nm, th, wd, len, (y0 + y1) / 2, (z0 + z1) / 2, face, math.deg(math.atan2(-dy, dz)), col, mat, rf)
			end
			local function pol(r, deg)
				local a = math.rad(deg)
				return r * math.cos(a), r * math.sin(a)
			end
			local function ring(nm, rad, radial, from, face, n, col, mat, rf, hb)
				local th = face - from
				local arc = 2 * math.pi * rad / n * 1.07
				for i = 0, n - 1 do
					local a = i * 360 / n
					local ar = math.rad(a)
					wp(nm, th, radial, arc, (hb or hr) + from + th / 2, rad * math.cos(ar), rad * math.sin(ar), a, 0, 0, col, mat, nil, rf)
				end
			end
			wp("Tire", WD - 0.36, DIA, DIA, 0, 0, 0, 0, 0, 0, TIREC, PL, CYL, 0)
			wp("SideWall", 0.18, DIA - 0.18, DIA - 0.18, -(h - 0.09), 0, 0, 0, 0, 0, TIREC, PL, CYL, 0)
			ring("SideWallOut", DIA / 2 - 0.105, 0.17, TIRE_OUT - 0.18, TIRE_OUT, 36, TIREC, PL, 0, h)
			local tw_ = WD - 0.36
			local gap = tw_ * 0.07
			local ribW = (tw_ - 3 * gap) / 4
			local sp_ = ribW + gap
			for ri = 0, 3 do
				wp("TreadRib", ribW, DIA + 0.05, DIA + 0.05, (ri - 1.5) * sp_, 0, 0, 0, 0, 0, RIBC, PL, CYL, 0)
			end
			local x0, x1 = -0.18, TIRE_OUT - 0.18
			local Rt = DIA / 2 + 0.035
			ring("TreadOutBase", DIA / 2 - 0.095, 0.19, x0, x1, 32, TIREC, PL, 0, h)
			for i = 0, 23 do
				local a = i * 15 + 7.5
				local ar = math.rad(a)
				wp("TreadLug", (x1 - x0) * 0.8, 0.045, 0.14, h + (x0 + x1) / 2, Rt * math.cos(ar), Rt * math.sin(ar), a, 0, 0, LUGC, PL, nil, 0)
			end
			cx("WheelFloor", rimD - 0.06, 0.1, 0.06, Color3.fromRGB(16, 16, 19), MT, 0.25)
			ring("RimLip", rimR + 0.01, 0.17, 0.04, 0.33, 30, CHR, MT, 0.9)
			ring("RimStep", rimR - 0.16, 0.09, 0.04, 0.17, 26, STEEL, MT, 0.8)
			for i = 0, 19 do
				local ba = math.rad(i * 18 + 9)
				local br = rimR + 0.01
				wp("LipBolt", 0.05, 0.08, 0.08, hr + 0.38 - 0.025, br * math.cos(ba), br * math.sin(ba), 0, 0, 0, Color3.fromRGB(110, 115, 122), MT, CYL, 0.6)
			end
			cx("BrakeDisc", (rimR - 0.23) * 2, 0.06, 0.11, Color3.fromRGB(88, 92, 100), MT, 0.5)
			cx("DiscHat", 0.8, 0.1, 0.16, Color3.fromRGB(28, 28, 32), MT, 0.3)
			for i = 0, 4 do
				local t0 = i * 72
				local ry0, rz0 = pol(0.18, t0)
				local ry1, rz1 = pol(0.60, t0)
				segm("SpokeRoot", 0.2, 0.34, ry0, rz0, ry1, rz1, 0.28, CHR, MT, 0.9)
				local qy0, qz0 = pol(0.2, t0)
				local qy1, qz1 = pol(0.58, t0)
				segm("SpokeRidge", 0.05, 0.14, qy0, qz0, qy1, qz1, 0.33, CHR2, MT, 1)
				for _, sg in ipairs({ -1, 1 }) do
					local ay, az = pol(0.52, t0)
					local by, bz = pol(rimR - 0.1, t0 + sg * 15)
					segm("SpokeFork", 0.2, 0.2, ay, az, by, bz, 0.28, CHR, MT, 0.9)
					local cy2, cz2 = pol(0.56, t0)
					local dy2, dz2 = pol(rimR - 0.2, t0 + sg * 14.5)
					segm("ForkRidge", 0.05, 0.08, cy2, cz2, dy2, dz2, 0.33, CHR2, MT, 1)
				end
				local la = math.rad(i * 72 + 36)
				wp("Lug", 0.08, 0.09, 0.09, hr + 0.34 - 0.04, 0.33 * math.cos(la), 0.33 * math.sin(la), 0, 0, 0, Color3.fromRGB(150, 155, 162), MT, CYL, 0.7)
			end
			cx("HubPlate", 0.52, 0.1, 0.22, CHR, MT, 0.9)
			cx("HubRing", 0.5, 0.1, 0.34, CHR, MT, 1)
			cx("HubCap", 0.38, 0.08, 0.39, Color3.fromRGB(13, 13, 16), PL, 0.1)
			cx("EmblemRed", 0.26, 0.04, 0.43, Color3.fromRGB(190, 20, 24), PL, 0)
			bx("EmblemH", 0.03, 0.03, 0.2, 0, 0, 0.47, 0, CHR, MT, 0.8)
			bx("EmblemV", 0.03, 0.2, 0.03, 0, 0, 0.47, 0, CHR, MT, 0.8)
		end
		if deckC0 then
			local ln = Instance.new("Part")
			ln.Name = "TrunkLidLiner"
			ln.Size = V3(3.9, 0.03, 3.7) * S
			ln.Color = Color3.fromRGB(26, 26, 30)
			ln.Material = PL
			ln.Anchored = false
			ln.CanCollide = false
			ln.CanQuery = false
			ln.CanTouch = false
			ln.Massless = true
			ln.CastShadow = false
			ln.Parent = model
			local lw = Instance.new("Weld")
			lw.Part0 = dr
			lw.Part1 = ln
			lw.C0 = deckC0 * CFrame.new(0, -0.085 * S, 0)
			lw.Parent = ln
			for _, sd in ipairs({ -1, 1 }) do
				local lw2 = ln:Clone()
				lw2.Name = "TrunkLidLinerW"
				lw2.Size = V3(1.38, 0.03, 2.35) * S
				local lww = lw2:FindFirstChildOfClass("Weld")
				lww.Part0 = dr
				lww.Part1 = lw2
				lww.C0 = deckC0 * CFrame.new(sd * 2.6 * S, -0.085 * S, 0.675 * S)
				lw2.Parent = model
				if deckPart then
					local dw2 = deckPart:Clone()
					dw2.Name = "TrunkDeckW"
					dw2.Size = V3(1.44 * S, deckPart.Size.Y, 2.534 * S)
					local dww = dw2:FindFirstChildOfClass("Weld")
					dww.Part0 = dr
					dww.Part1 = dw2
					dww.C0 = deckC0 * CFrame.new(sd * 2.62 * S, 0, 0.683 * S)
					dw2.Parent = model
				end
			end
			for _, sd in ipairs({ -1, 1 }) do
				local h = Instance.new("Part")
				h.Name = "TrunkHinge"
				h.Size = V3(0.3, 0.12, 0.5) * S
				h.Color = Color3.fromRGB(12, 12, 14)
				h.Material = PL
				h.Anchored = false
				h.CanCollide = false
				h.CanQuery = false
				h.CanTouch = false
				h.Massless = true
				h.CastShadow = false
				h.Parent = model
				local hw = Instance.new("Weld")
				hw.Part0 = dr
				hw.Part1 = h
				hw.C0 = deckC0 * CFrame.new(sd * 1.7 * S, -0.15 * S, -1.7 * S)
				hw.Parent = h
			end
		end
		local DKS = Color3.fromRGB(46, 47, 53)
		local CHRS = Color3.fromRGB(205, 209, 217)
		local MNT = Color3.fromRGB(22, 22, 26)
		for _, sd in ipairs({ -1, 1 }) do
			local tag = sd < 0 and "L" or "R"
			put("TrunkStrutMountB", 0.08, 0.3, 0.3, sd * 3.21, STRUT_A.y, STRUT_A.z, MNT, PL, c.root)
			put("TrunkStrutMountL", 0.08, 0.2, 0.28, sd * 3.21, STRUT_B.y, STRUT_B.z, MNT, PL, dr)
			put("TrunkStrutOut" .. tag, 1.25, 0.17, 0.17, sd * STRUT_A.x, STRUT_A.y, STRUT_A.z, DKS, MT, c.root, Enum.PartType.Cylinder)
			put("TrunkStrutRod" .. tag, 0.5, 0.09, 0.09, sd * STRUT_A.x, STRUT_A.y, STRUT_A.z, CHRS, MT, c.root, Enum.PartType.Cylinder)
		end
		T.bindStruts(c)
		T.strutUpdate(c, CFrame.new())
	end
	function T.sync(c)
		local rec = c.trunkRec
		if not rec then return end
		local on = (c.trunkA or 0) > T.open * 0.85 and not c.driver
		rec.on = on
		rec.openLid(on)
		rec.updatePrompts()
	end
	function T.step(c, dt)
		local w = c.trunkW
		if not w then return end
		local tg = c.trunkT or 0
		if c.driver and tg > 0 then
			tg = 0
			c.trunkT = 0
		end
		if tg > 0 and not c.trunkRec then T.fill(c) end
		local ta = tg * T.open
		local cur = c.trunkA or 0
		if cur == ta then return end
		cur = cur + (ta - cur) * (1 - math.exp(-5 * dt))
		if math.abs(ta - cur) < 0.002 then cur = ta end
		c.trunkA = cur
		w.C0 = T.hinge * CFrame.Angles(-cur, 0, 0) * T.hingeInv
		T.strutUpdate(c, w.C0)
		T.sync(c)
	end
	function T.prompt(host, action, key, ui, hold, cb)
		local pp = Instance.new("ProximityPrompt")
		pp.ActionText = action
		pp.ObjectText = "Caixa de ferramentas"
		pp.KeyboardKeyCode = key
		pp.HoldDuration = hold
		pp.MaxActivationDistance = 9
		pp.RequiresLineOfSight = false
		pp.Exclusivity = Enum.ProximityPromptExclusivity.OnePerButton
		pp.UIOffset = ui
		pp.Enabled = false
		pp.Parent = host
		track(pp.Triggered:Connect(function() cb() end))
		return pp
	end
	function T.makeBox(parent, base, rel, kind, c)
		local B = T.box
		local rec = { kind = kind, car = c, prompts = {}, tools = {}, lid = {}, rel = rel, lidA = 0, lidWant = false, on = false }
		local m = Instance.new("Model")
		m.Name = "ToolBoxItem"
		m.Parent = parent
		rec.model = m
		local function put(s, cf)
			local p = Instance.new(s.wedge and "WedgePart" or "Part")
			p.Name = s.nm
			if s.shape then p.Shape = s.shape end
			p.Size = s.size
			p.Color = s.col
			p.Material = s.mat
			if s.tr then p.Transparency = s.tr end
			p.Anchored = false
			p.CanCollide = false
			p.CanQuery = false
			p.CanTouch = false
			p.Massless = true
			p.CastShadow = false
			p.Parent = m
			local w = Instance.new("Weld")
			w.Part0 = base
			w.Part1 = p
			w.C0 = rel * T.LIFT * cf
			w.Parent = p
			return p, w
		end
		function rec.setLid(a)
			rec.lidA = a
			local rot = T.HING * CFrame.Angles(-a, 0, 0) * T.HINGINV
			for _, e in ipairs(rec.lid) do e.w.C0 = rel * T.LIFT * rot * e.off end
			rec.updatePrompts()
		end
		function rec.updatePrompts()
			local en = rec.on and rec.lidA > T.OPEN * 0.8
			for _, pp in ipairs(rec.prompts) do
				if pp.Parent and pp.Enabled ~= en then pp.Enabled = en end
			end
		end
		function rec.openLid(want)
			if rec.lidWant == want then return end
			rec.lidWant = want
			if rec.cancelLid then
				rec.cancelLid()
				rec.cancelLid = nil
			end
			local from, to = rec.lidA, want and T.OPEN or 0
			local style = want and Enum.EasingStyle.Back or Enum.EasingStyle.Quad
			rec.cancelLid = T.anim(want and 0.6 or 0.35, function(a)
				local e = TweenService:GetValue(a, style, Enum.EasingDirection.Out)
				rec.setLid(from + (to - from) * e)
			end)
		end
		function rec.addTool(nm, animate)
			local d = T.tools[nm]
			if not d or rec.tools[nm] then return end
			local list, ws, base0 = {}, {}, {}
			for i, s in ipairs(d.parts) do
				local p, w = put(s, T.place[nm] * s.off)
				list[i], ws[i], base0[i] = p, w, w.C0
			end
			rec.tools[nm] = list
			local pp = T.prompt(list[1], "Pegar " .. string.lower(nm), d.key, d.ui, 0.25, function() T.takeTool(rec, nm) end)
			pp.Enabled = false
			local keep = {}
			for _, q in ipairs(rec.prompts) do
				if q.Parent then keep[#keep + 1] = q end
			end
			keep[#keep + 1] = pp
			rec.prompts = keep
			if animate then
				for i, w in ipairs(ws) do w.C0 = CF(0, 0.5, 0) * base0[i] end
				T.anim(0.22, function(a)
					local e = TweenService:GetValue(a, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
					for i, w in ipairs(ws) do w.C0 = CF(0, 0.5 * (1 - e), 0) * base0[i] end
				end)
			end
			rec.updatePrompts()
		end
		for i, s in ipairs(T.boxBody) do
			local p = put(s, s.off)
			if i == 1 then rec.base = p end
		end
		for _, s in ipairs(T.boxLid) do
			local _p, w = put(s, s.off)
			rec.lid[#rec.lid + 1] = { w = w, off = s.off }
		end
		local bp = T.prompt(rec.base, "Pegar caixa inteira", Enum.KeyCode.E, Vector2.new(0, -60), 0.4, function() T.takeBox(rec) end)
		bp.Enabled = false
		rec.prompts[#rec.prompts + 1] = bp
		for _, nm in ipairs(T.order) do
			if B.have[nm] then rec.addTool(nm, false) end
		end
		if kind == "world" then
			rec.on = true
			rec.openLid(true)
		end
		return rec
	end
	function T.buildTool(name, parts, grip, tip)
		local tool = Instance.new("Tool")
		tool.Name = name
		tool.ToolTip = tip or name
		tool.RequiresHandle = true
		tool.CanBeDropped = false
		tool.GripPos = grip or V3()
		tool:SetAttribute("ChargerTool", true)
		local handle
		local inv = parts[1].off:Inverse()
		for i, s in ipairs(parts) do
			local p = Instance.new(s.wedge and "WedgePart" or "Part")
			p.Name = (i == 1) and "Handle" or s.nm
			if s.shape then p.Shape = s.shape end
			p.Size = s.size
			p.Color = s.col
			p.Material = s.mat
			if s.tr then p.Transparency = s.tr end
			p.CanCollide = false
			p.CanQuery = false
			p.CanTouch = false
			p.Massless = true
			p.CastShadow = false
			if i == 1 then
				handle = p
			else
				local w = Instance.new("Weld")
				w.Part0 = handle
				w.Part1 = p
				w.C0 = inv * s.off
				w.Parent = p
			end
			p.Parent = tool
		end
		return tool
	end
	function T.give(tool)
		local ch, hum = charParts()
		local bp = player:FindFirstChildOfClass("Backpack")
		if bp then
			tool.Parent = bp
			if hum then pcall(function() hum:EquipTool(tool) end) end
		elseif ch then
			tool.Parent = ch
		end
	end
	function T.giveBox()
		local B = T.box
		local tool = T.buildTool("Caixa de Ferramentas", T.boxClosed, V3(0, 0.755, 0), "Clique: mire no porta-malas aberto para guardar, ou mire no chão para colocar")
		B.tool = tool
		track(tool.Activated:Connect(function() T.placeBox(tool) end))
		track(tool.AncestryChanged:Connect(function()
			if B.tool == tool and not tool:IsDescendantOf(game) then
				B.tool = nil
				B.loc = "trunk"
			end
		end))
		T.give(tool)
	end
	function T.takeTool(rec, nm)
		local B = T.box
		if not B.have[nm] then return end
		B.have[nm] = nil
		local list = rec.tools[nm]
		rec.tools[nm] = nil
		local d = T.tools[nm]
		local function finish()
			if list then
				for _, p in ipairs(list) do pcall(function() p:Destroy() end) end
			end
			if T.dead then return end
			local tips = {
				["Martelo"] = "Martelo - clique na lataria amassada pra desamassar. Perto da caixa aberta, guarda",
				["Chave inglesa"] = "Chave inglesa - com o capô aberto, clique na frente do carro pra reparar o motor",
				["Chave de fenda"] = "Chave de fenda - com o capô aberto, faz uma gambiarra se o motor morreu",
			}
			local tool = T.buildTool(nm, d.parts, d.grip, tips[nm] or nm)
			if T.hold then pcall(T.hold, tool, nm) end
			track(tool.Activated:Connect(function()
				if not T.returnTool(tool, nm) then T.use(tool, nm) end
			end))
			T.give(tool)
		end
		if not list then
			finish()
			return
		end
		local keep = {}
		for _, q in ipairs(rec.prompts) do
			if q.Parent == list[1] then q.Enabled = false else keep[#keep + 1] = q end
		end
		rec.prompts = keep
		local ws, base0 = {}, {}
		for i, p in ipairs(list) do
			local w = p:FindFirstChildOfClass("Weld")
			ws[i], base0[i] = w, w and w.C0
		end
		T.anim(0.18, function(a)
			local e = TweenService:GetValue(a, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			for i, w in ipairs(ws) do
				if w then w.C0 = CF(0, 0.55 * e, 0) * base0[i] end
			end
		end, finish)
	end
	function T.returnTool(tool, nm)
		local B = T.box
		if B.have[nm] or not tool.Parent then return end
		local ch, hum, rpart = charParts()
		if not rpart then return end
		local rec
		local c = T.car
		if c and c.trunkRec and c.model and c.model.Parent and c.root and not c.driver and (c.trunkA or 0) > T.open * 0.85 then
			local rear = c.root.CFrame:PointToWorldSpace(V3(0, 2.5 * S, 11 * S))
			if (rear - rpart.Position).Magnitude < 10 * S then rec = c.trunkRec end
		end
		if not rec and B.loc == "world" and T.worldRec and T.worldRec.base and T.worldRec.base.Parent then
			if (T.worldRec.base.Position - rpart.Position).Magnitude < 10 then rec = T.worldRec end
		end
		if not rec or rec.lidA < T.OPEN * 0.6 then return end
		B.have[nm] = true
		tool:Destroy()
		rec.addTool(nm, true)
		return true
	end
	function T.say(msg)
		pcall(function()
			local g = T.toastGui
			if not (g and g.Parent) then
				g = Instance.new("ScreenGui")
				g.Name = "ChargerToast"
				g.ResetOnSpawn = false
				g.IgnoreGuiInset = true
				g.DisplayOrder = 60
				local l = Instance.new("TextLabel")
				l.Name = "L"
				l.AnchorPoint = Vector2.new(0.5, 1)
				l.Position = UDim2.fromScale(0.5, 0.8)
				l.Size = UDim2.fromOffset(380, 38)
				l.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
				l.BackgroundTransparency = 0.2
				l.TextColor3 = Color3.fromRGB(240, 240, 245)
				l.Font = Enum.Font.GothamMedium
				l.TextSize = 15
				l.TextWrapped = true
				local cr = Instance.new("UICorner")
				cr.CornerRadius = UDim.new(0, 10)
				cr.Parent = l
				l.Parent = g
				parentGui(g)
				T.toastGui = g
			end
			local l = g:FindFirstChild("L")
			l.Text = msg
			l.Visible = true
			local t0 = os.clock()
			T.toastT = t0
			task.delay(2.4, function()
				if T.toastT == t0 and l.Parent then l.Visible = false end
			end)
		end)
	end
	-- ponto da lataria mais perto do jogador (espaço local do carro) e a distância até ele
	function T.carNear(c, rpart)
		local lp = c.root.CFrame:PointToObjectSpace(rpart.Position)
		local cx, cz = math.clamp(lp.X, -3.7 * S, 3.7 * S), math.clamp(lp.Z, -10.2 * S, 10.2 * S)
		local dist = math.sqrt((lp.X - cx) ^ 2 + (lp.Z - cz) ^ 2)
		return V3(cx, 2.4 * S, cz), dist
	end
	-- função de cada ferramenta ao clicar (fora da caixa de ferramentas)
	function T.use(tool, nm)
		local F = Config.ToolFx
		if T.dead or not tool.Parent then return end
		local now = os.clock()
		if now - (T.useT or 0) < F.Cooldown then return end
		T.useT = now
		local _ch, _hum, rpart = charParts()
		local c = T.car
		local impactT = 0.14
		local okPU, impPU = false, nil
		if T.playUse then okPU, impPU = pcall(T.playUse, tool, nm) end
		if okPU and impPU then
			impactT = impPU
		else
			pcall(function()
				local g0 = tool.Grip
				T.anim(0.32, function(a)
					local sn = math.sin(a * math.pi)
					if nm == "Martelo" then
						tool.Grip = g0 * CFrame.Angles(-1.15 * sn, 0, 0)
					elseif nm == "Chave inglesa" then
						tool.Grip = g0 * CFrame.Angles(-0.75 * sn, 0, 0.5 * sn)
					else
						tool.Grip = g0 * CFrame.Angles(0, 0, 2.2 * sn)
					end
				end, function() pcall(function() tool.Grip = g0 end) end)
			end)
		end
		task.delay(impactT, function()
			if T.dead or not rpart then return end
			if not (c and c.model and c.model.Parent and c.root) then
				T.say("Nenhum carro por perto")
				return
			end
			local D = Config.Damage
			local tp, dist = T.carNear(c, rpart)
			if dist > F.Reach * S then
				T.say("Chegue mais perto do carro")
				return
			end
			local wp = c.root.CFrame:PointToWorldSpace(tp)
			if nm == "Martelo" then
				local fixed = D.fix(c, tp, F.HammerRadius * S, F.HammerFix)
				playSound(Config.SoundLand, 0.55, fixed > 0 and 1.8 or 1.4)
				if fixed > 0 then
					D.sparks(wp, nil, 8)
					T.say(D.dentCount(c) > 0 and "Desamassando... continue batendo" or "Lataria desamassada!")
				else
					T.say(D.dentCount(c) > 0 and "Sem amassado aqui, procure em volta" or "A lataria não tem amassados")
				end
				return
			end
			if c.driver then
				T.say("Saia do carro primeiro")
				return
			end
			local dmg = c.dmg or 0
			if nm == "Chave inglesa" then
				local pt = D.worstNear(c, tp, 7 * S)
				if not pt then
					playSound(Config.SoundDial, 0.4, 1.2)
					local far = D.worstNear(c, tp, 1e9)
					T.say(far and ("Chegue perto: " .. far.name .. " danificado") or "O carro está em ótimo estado")
					return
				end
				if pt.hood and not ((c.hoodA or 0) > HOOD.open * 0.6) then
					T.say("Abra o capô pra mexer em: " .. pt.name)
					return
				end
				D.vset(c, pt.id, D.vval(c, pt.id) - (pt.tire and 100 or F.WrenchRepair))
				if pt.id == "tank" and D.vval(c, "tank") < 60 then c.fuelLvl = 1 end
				if pt.id == "rad" then c.engTemp = 0 end
				for i = 0, 2 do
					task.delay(i * 0.12, function() playSound(Config.SoundDial, 0.45, 1.5 + i * 0.12) end)
				end
				D.smoke(c)
				T.say(string.format("%s reparado, dano restante: %d%%", pt.name, math.floor(D.vval(c, pt.id) + 0.5)))
			else
				if not (tp.Z < -2 * S and (c.hoodA or 0) > HOOD.open * 0.6) then
					T.say("Abra o capô e fique na frente do carro")
					return
				end
				if dmg >= D.DeadAt then
					c.dmg = D.DeadAt - F.HotwireLeft
					playSound(Config.SoundDial, 0.6, 0.9)
					D.sparks(wp, nil, 14)
					D.smoke(c)
					T.say("Gambiarra feita: o motor volta a ligar, mas fraco")
				elseif dmg > 0 then
					playSound(Config.SoundDial, 0.4, 1.3)
					T.say("Só a chave inglesa conserta isso de vez")
				else
					playSound(Config.SoundDial, 0.4, 1.3)
					T.say("Não há nada pra ajustar no motor")
				end
			end
		end)
	end
	function T.takeBox(rec)
		local B = T.box
		if B.loc == "carried" then return end
		B.loc = "carried"
		if rec.kind == "trunk" and rec.car then
			local c = rec.car
			c.trunkRec = nil
			if c.trunkItems then
				c.trunkItems:Destroy()
				c.trunkItems = nil
			end
		elseif rec.folder then
			rec.folder:Destroy()
			if T.worldRec == rec then T.worldRec = nil end
		end
		T.giveBox()
	end
	function T.aim(ex)
		local cam = workspace.CurrentCamera
		if not cam then return nil end
		local loc
		if UIS.TouchEnabled and not UIS.MouseEnabled then
			loc = cam.ViewportSize / 2
		else
			loc = UIS:GetMouseLocation()
		end
		local ray = cam:ViewportPointToRay(loc.X, loc.Y)
		local prm = RaycastParams.new()
		prm.FilterType = Enum.RaycastFilterType.Exclude
		prm.FilterDescendantsInstances = ex
		return workspace:Raycast(ray.Origin, ray.Direction * 300, prm)
	end
	function T.placeBox(tool)
		local B = T.box
		if B.tool ~= tool then return end
		local ch, hum, rpart = charParts()
		if not rpart then return end
		local c = T.car
		-- guarda no porta-malas só se você estiver mirando nele
		if c and c.model and c.model.Parent and c.root and not c.driver and (c.trunkA or 0) > T.open * 0.85 then
			local h1 = T.aim({ ch })
			if h1 and h1.Instance:IsDescendantOf(c.model) then
				local tp = c.root.CFrame:PointToWorldSpace(V3(0.9 * S, 1.53 * S, 7.8 * S))
				if (h1.Position - tp).Magnitude < 5 * S and (tp - rpart.Position).Magnitude < 16 * S then
					B.tool = nil
					B.loc = "trunk"
					tool:Destroy()
					T.fill(c)
					return
				end
			end
		end
		-- no chão: onde você está mirando (ou à frente, se não houver mira válida)
		local ex = { ch }
		if c and c.model then ex[#ex + 1] = c.model end
		local look = rpart.CFrame.LookVector
		local fwd = V3(look.X, 0, look.Z)
		if fwd.Magnitude < 0.05 then fwd = V3(0, 0, -1) end
		fwd = fwd.Unit
		local pos
		local hit = T.aim(ex)
		if hit then
			local flat = V3(hit.Position.X - rpart.Position.X, 0, hit.Position.Z - rpart.Position.Z)
			if flat.Magnitude >= 2.5 then
				fwd = flat.Unit
				if flat.Magnitude <= 14 then
					pos = hit.Position
				else
					local p2 = rpart.Position + fwd * 14
					local prm = RaycastParams.new()
					prm.FilterType = Enum.RaycastFilterType.Exclude
					prm.FilterDescendantsInstances = ex
					local h2 = workspace:Raycast(p2 + V3(0, 10, 0), V3(0, -30, 0), prm)
					pos = h2 and h2.Position or nil
				end
			end
		end
		if not pos then
			local prm = RaycastParams.new()
			prm.FilterType = Enum.RaycastFilterType.Exclude
			prm.FilterDescendantsInstances = ex
			local from = rpart.Position + fwd * 3.5 + V3(0, 1, 0)
			local h3 = workspace:Raycast(from, V3(0, -14, 0), prm)
			pos = h3 and h3.Position or (rpart.Position + fwd * 3.5 - V3(0, 2.8, 0))
		end
		pos = pos + V3(0, 0.36, 0)
		B.tool = nil
		B.loc = "world"
		tool:Destroy()
		local f = Instance.new("Folder")
		f.Name = "ChargerToolbox"
		f.Parent = workspace
		local a = Instance.new("Part")
		a.Name = "Anchor"
		a.Size = V3(0.2, 0.2, 0.2)
		a.Transparency = 1
		a.Anchored = true
		a.CanCollide = false
		a.CanQuery = false
		a.CanTouch = false
		a.CFrame = CFrame.lookAt(pos, pos + fwd)
		a.Parent = f
		local rec = T.makeBox(f, a, CF(), "world", nil)
		rec.folder = f
		T.worldRec = rec
	end
	function T.fill(c)
		local B = T.box
		T.car = c
		if B.loc ~= "trunk" or c.trunkRec or not c.model or not c.model.Parent then return end
		local f = Instance.new("Folder")
		f.Name = "TrunkItems"
		f.Parent = c.model
		c.trunkItems = f
		c.trunkRec = T.makeBox(f, c.root, CF(0.9 * S, 1.53 * S + 0.35, 7.8 * S), "trunk", c)
		T.sync(c)
	end
	function T.cleanup()
		local B = T.box
		T.dead = true
		pcall(function() if B.tool then B.tool:Destroy() end end)
		pcall(function() if T.worldRec and T.worldRec.folder then T.worldRec.folder:Destroy() end end)
		local function sweep(holder)
			if not holder then return end
			for _, t in ipairs(holder:GetChildren()) do
				if t:IsA("Tool") and t:GetAttribute("ChargerTool") then pcall(function() t:Destroy() end) end
			end
		end
		pcall(sweep, player:FindFirstChildOfClass("Backpack"))
		pcall(sweep, player.Character)
	end
end
local function attachLogic(car, bodyColor)
	HOOD.build(car, bodyColor)
	HOOD.T.build(car)
	car.animate = function(c, dt, spd)
		HOOD.step(c, dt)
		HOOD.T.step(c, dt)
		local a = math.clamp((c.rpm or 0) / 7000, 0, 1)
		local run = math.clamp((c.rpm or 0) / 300, 0, 1)
		if c.shiftW then
			local tg = c.mode == "P" and -0.26 or (c.mode == "R" and -0.1 or (c.mode == "N" and 0.07 or 0.23))
			local roll = Config.EnginePerf.Shake and math.sin(os.clock() * 38) * 0.006 * a or 0
			local kk = c.gearKick
			if kk then
				local e = os.clock() - kk
				if e < 0.35 then roll = roll + math.sin(e / 0.35 * math.pi) * 0.1 * (c.gearDir or 1) else c.gearKick = nil end
			end
			local cur = c._shAng or tg
			cur = cur + (tg - cur) * (1 - math.exp(-16 * dt))
			c._shAng = cur
			c.shiftW.C0 = c.shiftBase * CFrame.Angles(cur, 0, roll)
		end
		local E = Config.EnginePerf
		c._engAcc = (c._engAcc or 0) + dt
		if E.Enabled and c._engAcc >= 1 / E.Hz then
			local edt = c._engAcc
			c._engAcc = 0
			local cam = workspace.CurrentCamera
			local far = cam and (cam.CFrame.Position - c.root.Position).Magnitude > E.LodDist
			local rpm = c.rpm or 0
			if not far then
				if run > 0 then
					c._bwOn = true
					if E.Shake then
						c.bw.C0 = CFrame.new(0, math.sin(os.clock() * 55) * 0.012 * S * (0.3 + a) * run, math.sin(os.clock() * 47) * 0.008 * S * a * run)
					end
				elseif c._bwOn then
					c._bwOn = false
					c.bw.C0 = CFrame.new()
				end
				if rpm > 1 or c._spinRest ~= true then
					c._spinRest = rpm <= 1
					c._ang = (c._ang or 0) + edt * rpm / 900 * 3.25
					local ang = c._ang
					local mul = { spin1 = 1.2, spin2 = 1.547, spin3 = 2.4, spin4 = 2.4, spin5 = 3.2, spin6 = 3.2, spin7 = 3.2, spin8 = 5, spin9 = 2.2 }
					do
						for nm, sp in pairs(c.spin) do
							if E.Spin or nm == "spin8" or nm == "spin9" then
							sp.w.C0 = sp.base * CFrame.Angles(0, 0, -ang * mul[nm])
							end
						end
					end
					local RUNLEN = 0.9915
					local RUNSEG = RUNLEN / 8
					local moved = ang * 1.2 * 0.58
					local dirL = Vector3.new(-0.1300, 0.9915, 0)
					local dirR = Vector3.new(0.1300, 0.9915, 0)
					if E.Chain then
						for _, ch in ipairs(c.chain) do
							local u0 = (ch.i + 0.5) * RUNSEG
							local u = (u0 + (ch.left and moved or -moved)) % RUNLEN
							ch.w.C0 = ch.base + (ch.left and dirL or dirR) * ((u - u0) * S)
						end
					end
				end
			end
		end
		local th = math.floor((c.throttle or 0) * 8 + 0.5) / 8
		if c._glowQ ~= th then
			c._glowQ = th
			local gc = Color3.fromRGB(math.floor(120 + 135 * th), math.floor(15 + 50 * th), math.floor(15 + 40 * th))
			for _, p in ipairs(c.glow) do p.Color = gc end
		end
		if c.win then
			local p = c.winP or 0
			local t = c.winT or 0
			if p ~= t then
				local st = dt / 1.4
				if p < t then p = math.min(t, p + st) else p = math.max(t, p - st) end
				c.winP = p
				local e = p * p * (3 - 2 * p)
				local d = 1.28 * e * S
				for _, g in ipairs(c.win) do
					local dd = (g.sd < 0) and d or 0
					g.w.C0 = ((g.door and c.doorX) or CFrame.new()) * CFrame.new(g.sd * 0.2236 * dd, -dd, 0) * g.base
				end
				for _, k in ipairs(c.crank) do
					k.w.C0 = ((k.door and c.doorX) or CFrame.new()) * k.base * CFrame.Angles(k.sd * ((k.sd < 0) and e or 0) * 9 * (Config.CrankDir or 1), 0, 0)
				end
			end
		end
		if c.lampKnob then
			local k = c.lampKnob
			local want = c.lamps and 1 or 0
			if k.x == nil then
				k.x, k.v, k.tgt, k.seen, k.gate = want, 0, want, want, 0
				k.dirty = true
			end
			if k.seen ~= want then
				k.seen = want
				local DAk = Config.DriveAnim
				k.gate = c.lampHandOn and (os.clock() + 0.3 * ((DAk and DAk.LampTime) or 0.9)) or 0
			end
			if k.tgt ~= want and os.clock() >= k.gate then k.tgt = want end
			local dtc = math.min(dt, 1 / 30)
			local v = k.v + ((k.tgt - k.x) * 320 - k.v * 19) * dtc
			local x = k.x + v * dtc
			if math.abs(k.tgt - x) < 0.0004 and math.abs(v) < 0.01 then x, v = k.tgt, 0 end
			if x ~= k.x or k.dirty then
				k.dirty = false
				k.x, k.v = x, v
				k.w.C0 = k.base * CFrame.new(0, 0, 0.3 * S * x) * CFrame.Angles(0, 0, 0.28 * x)
			else
				k.v = v
			end
			if c.lampLed and k.ledOn ~= (k.tgt == 1) then
				k.ledOn = k.tgt == 1
				c.lampLed.Material = k.ledOn and MATS.N or MATS.P
				c.lampLed.Color = k.ledOn and Color3.fromRGB(255, 170, 40) or Color3.fromRGB(70, 42, 10)
			end
		end
		if c._lensOn ~= c.lamps then
			c._lensOn = c.lamps
			for _, p in ipairs(c.lens) do
				if c.lamps then
					p.Material = MATS.N
					p.Color = Color3.fromRGB(255, 244, 210)
				else
					p.Material = MATS.G
					p.Color = COLS.H
				end
			end
		end
	end
	car.shellName = "Charger R/T 1970"
	car._body = bodyColor
	car.setShell = function(n) car.shellName = "Charger R/T 1970" end
	car.apply = function(T)
		if car._body ~= T.BodyColor then
			for _, p in ipairs(car.model:GetDescendants()) do
				if p:IsA("BasePart") and p.Color == car._body then p.Color = T.BodyColor end
			end
			car._body = T.BodyColor
		end
		SEAT_REL = CFrame.new(-1.55 * S, (1.5 + T.SeatHeight) * S, 1.2 * S)
		Config.TopSpeed = T.TopSpeed
	end
	car.apply(Config.Tweaks)
end
local PERF = { sliceT = os.clock(), EPS_POS = 1e-4, EPS_ROT = 2e-5, fpsAcc = 0, fpsN = 0, fpsLow = 0, keep = {} }
function PERF.yield()
	local P = Config.Perf
	if not (P and P.AsyncBuild) then return end
	if coroutine.isyieldable() and os.clock() - PERF.sliceT > 0.006 then
		task.wait()
		PERF.sliceT = os.clock()
	end
end
function PERF.moved(a, b)
	if not b or not (Config.Perf and Config.Perf.GateWrites) then return true end
	if (a.Position - b.Position).Magnitude > PERF.EPS_POS then return true end
	return (a.LookVector - b.LookVector).Magnitude > PERF.EPS_ROT or (a.UpVector - b.UpVector).Magnitude > PERF.EPS_ROT
end
function PERF.set(lw, key, w, cf)
	if PERF.moved(cf, lw[key]) then
		lw[key] = cf
		w.C0 = cf
	end
end
local function buildCarRaw()
	PERF.sliceT = os.clock()
	COLS.B = Config.Tweaks.BodyColor or Config.BodyColor
	local model = Instance.new("Model")
	model.Name = CAR_NAME
	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = Vector3.new(1, 1, 1)
	root.Transparency = 1
	root.Anchored = true
	root.CanCollide = false
	root.CanQuery = false
	root.CanTouch = false
	root.CFrame = CFrame.new(0, 1000, 0)
	root.Parent = model
	model.PrimaryPart = root
	local function add(name, size, cf, color, mat, shape, tr, base, refl)
		PERF.yield()
		if LITE and (LITE_SKIP[name] or (Config.LiteMode == "super" and LITE_SKIP2[name])) then return nil, nil end
		local p = (shape == "wedge") and Instance.new("WedgePart") or Instance.new("Part")
		p.Name = name
		if shape == "cyl" then p.Shape = Enum.PartType.Cylinder
		elseif shape == "ball" then p.Shape = Enum.PartType.Ball end
		p.Size = size * S
		p.Color = color
		p.Material = mat or MATS.P
		p.Transparency = tr or 0
		p.Reflectance = refl or 0
		p.Anchored = false
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Massless = true
		if (p.Size.Magnitude < 1.6 * S and not TIRE_PARTS[name]) or Config.LiteMode == "super" then p.CastShadow = false end
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = model
		local w = Instance.new("Weld")
		w.Part0 = base or root
		w.Part1 = p
		w.C0 = CFrame.new(cf.Position * S) * (cf - cf.Position)
		w.Parent = p
		return p, w
	end
	local car = { model = model, root = root, wheels = {}, tails = {}, revs = {}, lampList = {}, smoke = {}, wheelOff = {}, lens = {}, chain = {}, win = {}, crank = {} }
	local blowerBase, blowerW = add("BlowerBase", V(0.2, 0.2, 0.2), CFrame.new(), COLS.K, MATS.P, nil, 1, nil, 0)
	car.bw = blowerW
	car.spin = {}
	car.glow = {}
	local spinBase = {}
	for nm, ps in pairs(SPINS) do
		local bp, bw = add("SpinBase", V(0.1, 0.1, 0.1), CFrame.new(ps[1], ps[2], ps[3]), COLS.K, MATS.P, nil, 1, nil, 0)
		spinBase[nm] = bp
		car.spin[nm] = { w = bw, base = bw.C0 }
	end
	local plateText
	do
		local rng = Random.new()
		local L = "ABCDEFGHJKLMNPRSTUVWXYZ"
		local t = tostring(rng:NextInteger(1, 9))
		for _ = 1, 3 do local n = rng:NextInteger(1, #L); t = t .. string.sub(L, n, n) end
		for _ = 1, 3 do t = t .. tostring(rng:NextInteger(0, 9)) end
		plateText = t
	end
	for _, d in ipairs(PARTS) do
		local nm, sh, sx, sy, sz, x, y, z, rx, ry, rz, ck, mk, rf, tr, g = table.unpack(d)
		local base = (g == "blower") and blowerBase or spinBase[g]
		if sh == "w" and not Config.WedgeFlip then
			ry = ry + 180
			if nm == "DoorGlass" or nm == "SideEndWedge" then rz = -rz end
		end
		local p, pw = add(nm, V(sx, sy, sz), P(x, y, z, rx, ry, rz), COLS[ck], MATS[mk], SHAPES[sh], tr, base, rf)
		if nm == "DoorGlass" and pw then car.win[#car.win + 1] = { w = pw, base = pw.C0, sd = (x < 0) and -1 or 1 } end
		if nm == "GrilleBadge" then
			local sg = Instance.new("SurfaceGui")
			sg.Face = Enum.NormalId.Front
			sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
			sg.CanvasSize = Vector2.new(440, 96)
			sg.LightInfluence = 0
			sg.Parent = p
			local tl = Instance.new("TextLabel")
			tl.Size = UDim2.fromScale(1, 1)
			tl.BackgroundTransparency = 1
			tl.RichText = true
			tl.Text = '<i><font color="#e8eaee">Charger</font></i> <font color="#e0141c"><b>R/T</b></font>'
			tl.TextScaled = true
			tl.Font = Enum.Font.GothamBold
			tl.Parent = sg
		end
		if nm == "Plate" then
			local sg = Instance.new("SurfaceGui")
			sg.Face = Enum.NormalId.Back
			sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
			sg.CanvasSize = Vector2.new(300, 140)
			sg.LightInfluence = 0.6
			sg.Parent = p
			local fr = Instance.new("Frame")
			fr.AnchorPoint = Vector2.new(0.5, 0.5)
			fr.Position = UDim2.fromScale(0.5, 0.5)
			fr.Size = UDim2.fromScale(0.95, 0.86)
			fr.BackgroundTransparency = 1
			fr.Parent = sg
			local st = Instance.new("UIStroke")
			st.Thickness = 3
			st.Color = Color3.fromRGB(24, 34, 84)
			st.Parent = fr
			local tl = Instance.new("TextLabel")
			tl.AnchorPoint = Vector2.new(0.5, 0.5)
			tl.Position = UDim2.fromScale(0.5, 0.5)
			tl.Size = UDim2.fromScale(0.9, 0.62)
			tl.BackgroundTransparency = 1
			tl.TextScaled = true
			tl.Font = Enum.Font.GothamBlack
			tl.TextColor3 = Color3.fromRGB(24, 34, 84)
			tl.Text = plateText
			tl.Parent = fr
		end
		if g == "chainL" or g == "chainR" then
			car.chain[#car.chain + 1] = { w = pw, base = pw.C0, left = (g == "chainL"), i = tonumber(string.match(nm, "%d+$")) or 0 }
		end
		if g == "tail" then car.tails[#car.tails + 1] = p
		elseif g == "rev" then car.revs[#car.revs + 1] = p
		elseif g == "glow" then car.glow[#car.glow + 1] = p
		elseif g == "lens" or g == "lens2" then car.lens[#car.lens + 1] = p end
	end
	do
		local FZ = { { -9.9, 3.44 }, { -9.3, 3.595 }, { -8.7, 3.642 }, { -8.1, 3.646 }, { -3.3, 3.642 }, { -2.7, 3.624 }, { -2.3, 3.605 }, { -1.5, 3.587 }, { -0.7, 3.573 }, { 0.1, 3.562 }, { 0.9, 3.582 }, { 1.7, 3.601 }, { 2.5, 3.62 }, { 3.3, 3.66 }, { 4.1, 3.7 }, { 4.3, 3.71 }, { 7.5, 3.71 }, { 8.1, 3.692 }, { 8.7, 3.644 }, { 9.3, 3.596 }, { 9.9, 3.436 } }
		local TZ = { { -9.9, 3.28 }, { -9.3, 3.356 }, { -8.1, 3.415 }, { -7.5, 3.445 }, { -3.9, 3.625 }, { -2.7, 3.684 }, { -2.3, 3.722 }, { -1.5, 3.74 }, { -0.7, 3.759 }, { 0.1, 3.776 }, { 1.7, 3.814 }, { 3.3, 3.876 }, { 4.1, 3.912 }, { 4.3, 3.92 }, { 5.5, 3.9 }, { 7.5, 3.833 }, { 8.1, 3.77 }, { 8.7, 3.71 }, { 9.3, 3.64 }, { 9.9, 3.52 } }
		local function interp(tb, z)
			if z <= tb[1][1] then return tb[1][2] end
			for i = 2, #tb do
				local a, b = tb[i - 1], tb[i]
				if z <= b[1] then return a[2] + (b[2] - a[2]) * (z - a[1]) / (b[1] - a[1]) end
			end
			return tb[#tb][2]
		end
		local function bumpT(z)
			if z >= 7.3 and z <= 9.4 then return 0.09 * math.sin((z - 7.3) / 2.1 * math.pi) end
			if z >= -9.2 and z <= -7.3 then return 0.07 * math.sin((z + 9.2) / 1.9 * math.pi) end
			return 0
		end
		for _, sd in ipairs({ -1, 1 }) do
			local function face(z) return interp(FZ, z) end
			local function skin(z)
				local f = interp(FZ, z) + bumpT(z)
				if z > -2.2 and z < 2.4 then f = f + 0.045 end
				return f
			end
			local function put(nm, sx, sy, sz, z, y, off, col, mat, shape, refl)
				return add(nm, V(sx, sy, sz), P(sd * (skin(z) + off), y, z), col, mat, shape, 0, nil, refl or 0)
			end
			local function putF(nm, sx, sy, sz, z, y, off, col, mat, shape, refl)
				return add(nm, V(sx, sy, sz), P(sd * (face(z) + off), y, z), col, mat, shape, 0, nil, refl or 0)
			end
			for i = 0, 10 do
				local z = -2.0 + i * 0.4
				add("DoorSkin", V(0.045, 2.2, 0.43), P(sd * (face(z) + 0.0225), 2.52, z), COLS.B, MATS.P, nil, 0, nil, 0.12)
			end
			for i = 0, 6 do
				local z = -9.1 + i * 0.3
				local t = bumpT(z)
				add("FlareSkin", V(t + 0.02, 1.7, 0.33), P(sd * (face(z) + t / 2), 2.4, z), COLS.B, MATS.P, nil, 0, nil, 0.12)
				local z2 = 7.5 + i * 0.3
				local t2 = bumpT(z2)
				add("FlareSkin", V(t2 + 0.02, 1.7, 0.33), P(sd * (face(z2) + t2 / 2), 2.4, z2), COLS.B, MATS.P, nil, 0, nil, 0.12)
			end
			for i = 0, 34 do
				local z = -8.6 + i * 0.5
				local yc = interp(TZ, z) - 0.55
				put("ShoulderRidge", 0.07, 0.08, 0.55, z, yc, 0.035, COLS.B, MATS.P, nil, 0.12)
			end
			for i = 0, 14 do
				local z = -3.3 + i * 0.5
				put("LowerBead", 0.06, 0.075, 0.55, z, 1.95, 0.03, COLS.B, MATS.P, nil, 0.12)
			end
			for i = 0, 11 do
				local z = -2.2 + i * 0.5
				put("RockerChrome", 0.055, 0.13, 0.56, z, 1.2, 0.03, COLS.C, MATS.M, nil, 0.4)
			end
			for i = 0, 15 do
				local z = -2.2 + i * 0.4
				putF("BeltMolding", 0.09, 0.05, 0.45, z, interp(TZ, z) + 0.02, -0.03, COLS.C, MATS.M, nil, 0.45)
			end
			put("FenderCrease", 0.07, 1.9, 0.09, -2.62, 2.4, 0.035, COLS.B, MATS.P, nil, 0.12)
			put("HandlePocket", 0.03, 0.27, 0.82, 1.55, 3.5, 0.02, COLS.K, MATS.P, nil, 0)
			put("Handle", 0.07, 0.1, 0.64, 1.55, 3.5, 0.06, COLS.C, MATS.M, nil, 0.5)
			put("HandlePost", 0.05, 0.09, 0.08, 1.28, 3.5, 0.045, COLS.C, MATS.M, nil, 0.5)
			put("HandlePost", 0.05, 0.09, 0.08, 1.82, 3.5, 0.045, COLS.C, MATS.M, nil, 0.5)
			put("HandleButton", 0.08, 0.16, 0.16, 0.98, 3.5, 0.075, COLS.C2, MATS.M, "cyl", 0.5)
			put("LockRing", 0.05, 0.14, 0.14, 0.52, 3.5, 0.045, COLS.C, MATS.M, "cyl", 0.5)
			put("LockSlot", 0.055, 0.035, 0.08, 0.52, 3.5, 0.05, COLS.K, MATS.P, nil, 0)
			if sd == -1 then
				put("FuelRing", 0.05, 0.44, 0.44, 8.6, 2.15, 0.025, COLS.C, MATS.M, "cyl", 0.5)
				put("FuelCap", 0.06, 0.34, 0.34, 8.6, 2.15, 0.03, COLS.D, MATS.M, "cyl", 0.3)
				put("FuelKnob", 0.075, 0.1, 0.1, 8.6, 2.15, 0.045, COLS.C, MATS.M, "cyl", 0.5)
			end
		end
	end
	local defs = { { -1, -5.6, true }, { 1, -5.6, true }, { -1, 5.6, false }, { 1, 5.6, false } }
	local TIRE_OUT, RIM_IN = 0.30, 0.19
	for i, d in ipairs(defs) do
		local sd, z, front = d[1], d[2], d[3]
		local w = front and 1.1 or 1.55
		local dia = front and 2.7 or 2.9
		local yc = front and 1.35 or 1.45
		local cx = (front and 3.0 or 2.88) - TIRE_OUT
		local f = w / 2 - 0.07
		local base = CFrame.new(sd * cx * S, yc * S, z * S)
		local kn = Instance.new("Part")
		kn.Name = "Knuckle"
		kn.Size = Vector3.new(0.2, 0.2, 0.2)
		kn.Transparency = 1
		kn.CanCollide = false
		kn.CanQuery = false
		kn.CanTouch = false
		kn.Massless = true
		kn.Parent = model
		local kw = Instance.new("Weld")
		kw.Part0 = root
		kw.Part1 = kn
		kw.C0 = base
		kw.Parent = kn
		local h = w / 2
		local rimD = dia - 0.52
		local rimR = rimD / 2
		local hr = h - RIM_IN
		local CHR = Color3.fromRGB(205, 209, 217)
		local CHR2 = Color3.fromRGB(240, 243, 248)
		local STEEL = Color3.fromRGB(172, 178, 186)
		local DISC0 = Color3.fromRGB(88, 92, 100)
		local tire, tw = add("Tire", V(w - 0.36, dia, dia), P(0, 0, 0), COLS.T, MATS.P, "cyl", 0, kn, 0)
		local spokes, discs = {}, {}
		local function cx_(nm, dd, th, face, col, mat, rf, list)
			local p = add(nm, V(th, dd, dd), P(sd * (hr + face - th / 2), 0, 0), col, mat, "cyl", 0, tire, rf)
			if list then list[#list + 1] = p end
			return p
		end
		local function bx(nm, th, wd, len, y, z, face, rxd, col, mat, rf, list)
			local p = add(nm, V(th, wd, len), P(sd * (hr + face - th / 2), y, z, rxd, 0, 0), col, mat, nil, 0, tire, rf)
			if list then list[#list + 1] = p end
			return p
		end
		local function segm(nm, th, wd, y0, z0, y1, z1, face, col, mat, rf, list)
			local dy, dz = y1 - y0, z1 - z0
			local len = math.sqrt(dy * dy + dz * dz)
			return bx(nm, th, wd, len, (y0 + y1) / 2, (z0 + z1) / 2, face, math.deg(math.atan2(-dy, dz)), col, mat, rf, list)
		end
		local function pol(r, deg)
			local a = math.rad(deg)
			return r * math.cos(a), r * math.sin(a)
		end
		local function ring(nm, rad, radial, from, face, n, col, mat, rf, hb)
			local th = face - from
			local arc = 2 * math.pi * rad / n * 1.07
			for k = 0, n - 1 do
				local a = k * 360 / n
				local ar = math.rad(a)
				add(nm, V(th, radial, arc), P(sd * ((hb or hr) + from + th / 2), rad * math.cos(ar), rad * math.sin(ar), a, 0, 0), col, mat, nil, 0, tire, rf)
			end
		end
		add("SideWall", V(0.18, dia - 0.18, dia - 0.18), P(-sd * (h - 0.09), 0, 0), COLS.T, MATS.P, "cyl", 0, tire, 0)
		ring("SideWallOut", dia / 2 - 0.105, 0.17, TIRE_OUT - 0.18, TIRE_OUT, 36, COLS.T, MATS.P, 0, h)
		do
			local tw_ = w - 0.36
			local gap = tw_ * 0.07
			local ribW = (tw_ - 3 * gap) / 4
			local sp_ = ribW + gap
			for ri = 0, 3 do
				add("TreadRib", V(ribW, dia + 0.05, dia + 0.05), P((ri - 1.5) * sp_, 0, 0), Color3.fromRGB(30, 30, 33), MATS.P, "cyl", 0, tire, 0)
			end
			local Rt = dia / 2 + 0.035
			local beta = 55
			local armL = tw_ * 0.5
			local reach = armL * math.cos(math.rad(beta)) * 0.5
			for k = 0, 23 do
				local a = k * 15
				local ar = math.rad(a)
				for _, sx in ipairs({ -1, 1 }) do
					add("TreadLug", V(armL, 0.045, 0.14), P(sx * reach, Rt * math.cos(ar), Rt * math.sin(ar), a, -sx * beta, 0), Color3.fromRGB(44, 44, 49), MATS.P, nil, 0, tire, 0)
				end
			end
			local x0, x1 = -0.18, TIRE_OUT - 0.18
			ring("TreadOutBase", dia / 2 - 0.095, 0.19, x0, x1, 32, COLS.T, MATS.P, 0, h)
			local pos = x0 + gap
			while pos + 0.03 < x1 do
				ring("TreadOutRib", dia / 2 - 0.04, 0.13, pos, math.min(pos + ribW, x1), 32, Color3.fromRGB(30, 30, 33), MATS.P, 0, h)
				pos = pos + ribW + gap
			end
			for k = 0, 23 do
				local a = k * 15 + 7.5
				local ar = math.rad(a)
				add("TreadLug", V((x1 - x0) * 0.8, 0.045, 0.14), P(sd * (h + (x0 + x1) / 2), Rt * math.cos(ar), Rt * math.sin(ar), a, 0, 0), Color3.fromRGB(44, 44, 49), MATS.P, nil, 0, tire, 0)
			end
		end
		cx_("WheelFloor", rimD - 0.06, 0.1, 0.06, Color3.fromRGB(16, 16, 19), MATS.M, 0.25)
		ring("RimLip", rimR + 0.01, 0.17, 0.04, 0.33, 30, CHR, MATS.M, 0.9)
		ring("RimStep", rimR - 0.16, 0.09, 0.04, 0.17, 26, STEEL, MATS.M, 0.8)
		for k = 0, 19 do
			local ba = math.rad(k * 18 + 9)
			local br = rimR + 0.01
			add("LipBolt", V(0.05, 0.08, 0.08), P(sd * (hr + 0.38 - 0.025), br * math.cos(ba), br * math.sin(ba)), Color3.fromRGB(110, 115, 122), MATS.M, "cyl", 0, tire, 0.6)
		end
		local discR = rimR - 0.23
		cx_("BrakeDisc", discR * 2, 0.06, 0.11, DISC0, MATS.M, 0.5, discs)
		for k = 0, 13 do
			local da = math.rad(k * (360 / 14))
			local p = add("DiscHole", V(0.05, 0.075, 0.075), P(sd * (hr + 0.155 - 0.025), discR * 0.86 * math.cos(da), discR * 0.86 * math.sin(da)), Color3.fromRGB(18, 18, 22), MATS.P, "cyl", 0, tire, 0)
		end
		for k = 0, 9 do
			local da = math.rad(k * 36 + 18)
			add("DiscHole", V(0.05, 0.075, 0.075), P(sd * (hr + 0.155 - 0.025), discR * 0.58 * math.cos(da), discR * 0.58 * math.sin(da)), Color3.fromRGB(18, 18, 22), MATS.P, "cyl", 0, tire, 0)
		end
		cx_("DiscHat", 0.8, 0.1, 0.16, Color3.fromRGB(28, 28, 32), MATS.M, 0.3)
		for k = 0, 4 do
			local th = k * 72
			local ry0, rz0 = pol(0.18, th)
			local ry1, rz1 = pol(0.60, th)
			segm("SpokeRoot", 0.2, 0.34, ry0, rz0, ry1, rz1, 0.28, CHR, MATS.M, 0.9, spokes)
			local qy0, qz0 = pol(0.2, th)
			local qy1, qz1 = pol(0.58, th)
			segm("SpokeRidge", 0.05, 0.14, qy0, qz0, qy1, qz1, 0.33, CHR2, MATS.M, 1, spokes)
			for _, sg in ipairs({ -1, 1 }) do
				local ay, az = pol(0.52, th)
				local by, bz = pol(rimR - 0.1, th + sg * 15)
				segm("SpokeFork", 0.2, 0.2, ay, az, by, bz, 0.28, CHR, MATS.M, 0.9, spokes)
				local cy2, cz2 = pol(0.56, th)
				local dy2, dz2 = pol(rimR - 0.2, th + sg * 14.5)
				segm("ForkRidge", 0.05, 0.08, cy2, cz2, dy2, dz2, 0.33, CHR2, MATS.M, 1, spokes)
			end
			local la = math.rad(k * 72 + 36)
			add("Lug", V(0.08, 0.09, 0.09), P(sd * (hr + 0.34 - 0.04), 0.33 * math.cos(la), 0.33 * math.sin(la)), Color3.fromRGB(150, 155, 162), MATS.M, "cyl", 0, tire, 0.7)
		end
		cx_("HubPlate", 0.52, 0.1, 0.22, CHR, MATS.M, 0.9)
		cx_("HubRing", 0.5, 0.1, 0.34, CHR, MATS.M, 1)
		cx_("HubCap", 0.38, 0.08, 0.39, Color3.fromRGB(13, 13, 16), MATS.P, 0.1)
		cx_("EmblemRed", 0.26, 0.04, 0.43, Color3.fromRGB(190, 20, 24), MATS.P, 0)
		bx("EmblemH", 0.03, 0.03, 0.2, 0, 0, 0.47, 0, CHR, MATS.M, 0.8)
		bx("EmblemV", 0.03, 0.2, 0.03, 0, 0, 0.47, 0, CHR, MATS.M, 0.8)
		local cAng = 40
		local cyc, czc = pol(rimR * 0.62, cAng)
		local ca = math.rad(cAng)
		local radY, radZ = math.cos(ca), math.sin(ca)
		local tanY, tanZ = -math.sin(ca), math.cos(ca)
		local ch, cl = rimR * 0.30, rimR * 0.5
		local cal = add("Caliper", V(0.09, ch, cl), P(sd * (hr + 0.2 - 0.045), cyc, czc, cAng, 0, 0), Color3.fromRGB(208, 22, 26), MATS.P, nil, 0, kn, 0.15)
		add("CaliperLogo", V(0.05, ch * 0.3, cl * 0.36), P(sd * (hr + 0.235 - 0.025), cyc, czc, cAng, 0, 0), Color3.fromRGB(240, 240, 240), MATS.P, nil, 0, kn, 0)
		for _, st in ipairs({ -1, 1 }) do
			add("CaliperBolt", V(0.04, 0.06, 0.06), P(sd * (hr + 0.235 - 0.02), cyc + radY * ch * 0.32 + tanY * st * cl * 0.38, czc + radZ * ch * 0.32 + tanZ * st * cl * 0.38), Color3.fromRGB(190, 194, 200), MATS.M, "cyl", 0, kn, 0.6)
		end
		local glow = Instance.new("PointLight")
		glow.Color = Color3.fromRGB(255, 110, 40)
		glow.Range = 7
		glow.Brightness = 0
		glow.Enabled = false
		glow.Parent = cal
		local blur = cx_("WheelBlur", rimD - 0.14, 0.03, 0.5, Color3.fromRGB(165, 170, 180), MATS.P, 0)
		blur.Transparency = 1
		blur.CastShadow = false
		car.wheels[i] = { kw = kw, tw = tw, base = base, front = front, side = sd, spokes = spokes, discs = discs, blur = blur, glow = glow }
		car.wheelOff[i] = Vector3.new(sd * cx * S, 0, z * S)
	end
	local SWX, SWY, SWZ, TILT = -1.55, 3.1, -0.4, 18
	local CHRW = Color3.fromRGB(214, 218, 226)
	local SLOT = Color3.fromRGB(10, 10, 13)
	local sw, swW = add("SteerHub", V(0.22, 0.5, 0.5), P(SWX, SWY, SWZ, -TILT, 90, 0), Color3.fromRGB(14, 14, 17), MATS.P, "cyl", 0, nil, 0)
	local RR = 0.62
	local WOOD1, WOOD2 = Color3.fromRGB(132, 78, 41), Color3.fromRGB(106, 61, 31)
	local NR = 32
	for k = 0, NR - 1 do
		local a = k * (360 / NR)
		local ar = math.rad(a)
		local arc = 2 * math.pi * RR / NR * 1.12
		local th = (k % 2 == 0) and 0.17 or 0.186
		add("SteerRim", V(th, th, arc), P(0, RR * math.cos(ar), RR * math.sin(ar), a, 0, 0), (k % 2 == 0) and WOOD1 or WOOD2, Enum.Material.Wood, nil, 0, sw, 0.04)
	end
	for _, th in ipairs({ 100, 180, 260 }) do
		local tr = math.rad(th)
		local function at(r, ax) return P(ax, r * math.cos(tr), r * math.sin(tr), th, 0, 0) end
		add("SteerSpokeRoot", V(0.09, 0.2, 0.3), at(0.2, -0.04), CHRW, MATS.M, nil, 0, sw, 0.55)
		add("SteerSpoke", V(0.064, 0.36, 0.2), at(0.43, -0.05), CHRW, MATS.M, nil, 0, sw, 0.55)
		for _, rr in ipairs({ 0.35, 0.47 }) do
			add("SteerSlot", V(0.09, 0.09, 0.09), at(rr, -0.052), SLOT, MATS.P, nil, 0, sw, 0)
		end
	end
	add("SteerCenter", V(0.12, 0.42, 0.42), P(-0.1, 0, 0), CHRW, MATS.M, "cyl", 0, sw, 0.6)
	add("SteerHorn", V(0.06, 0.3, 0.3), P(-0.17, 0, 0), Color3.fromRGB(14, 14, 17), MATS.P, "cyl", 0, sw, 0.1)
	add("SteerBadge", V(0.04, 0.16, 0.16), P(-0.21, 0, 0), Color3.fromRGB(190, 20, 24), MATS.P, "cyl", 0, sw, 0.1)
	add("SteerBadgeBar", V(0.03, 0.04, 0.13), P(-0.235, 0, 0), CHRW, MATS.M, nil, 0, sw, 0.6)
	car.sw, car.swW, car.swBase = sw, swW, swW.C0
	local LEA = Color3.fromRGB(20, 20, 23)
	local LEA2 = Color3.fromRGB(31, 31, 35)
	local SEATD = Color3.fromRGB(10, 10, 12)
	local PLC = Color3.fromRGB(8, 8, 10)
	local WHT = Color3.fromRGB(236, 238, 240)
	local REDN = Color3.fromRGB(214, 26, 26)
	local PANEL = Color3.fromRGB(22, 22, 25)
	local PANEL2 = Color3.fromRGB(32, 32, 36)
	local AMB = Color3.fromRGB(226, 190, 110)
	local GZ = { bez = -1.065, face = -1.04, tick = -1.025, dec = -1.015, ndl = -0.99, hub = -0.975 }
	local function surf(part, face, cw, ch)
		local sg = Instance.new("SurfaceGui")
		sg.Face = face
		sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
		sg.CanvasSize = Vector2.new(cw, ch)
		sg.LightInfluence = 0
		sg.Parent = part
		return sg
	end
	local function txt(parent, text, x, y, w, h, col)
		local t = Instance.new("TextLabel")
		t.AnchorPoint = Vector2.new(0.5, 0.5)
		t.Position = UDim2.new(0, x, 0, y)
		t.Size = UDim2.new(0, w, 0, h)
		t.BackgroundTransparency = 1
		t.Text = text
		t.TextColor3 = col
		t.TextScaled = true
		t.Font = Enum.Font.GothamBold
		t.Parent = parent
		return t
	end
	add("DashBody", V(5.9, 2.1, 1.25), P(0, 2.35, -1.775), COLS.K, MATS.P, nil, 0, nil, 0)
	add("DashPadPass", V(3.15, 0.22, 1.32), P(1.375, 3.51, -1.74), COLS.K, MATS.P, nil, 0, nil, 0.05)
	add("DashPadBack", V(2.75, 0.22, 1.25), P(-1.575, 3.51, -1.775), COLS.K, MATS.P, nil, 0, nil, 0.05)
	add("ClusterPlate", V(2.3, 0.62, 0.08), P(-1.6, 3.31, -1.12), PLC, MATS.P, nil, 0, nil, 0)
	add("ClusterBrow", V(2.4, 0.05, 0.2), P(-1.6, 3.645, -1.06), COLS.K, MATS.P, nil, 0, nil, 0.1)
	do
		local KX, KY, KZ = -2.9, 3.3, -1.08
		local BLKP = Color3.fromRGB(20, 20, 22)
		local RIB = Color3.fromRGB(58, 58, 63)
		add("LampBezel", V(0.03, 0.46, 0.46), P(KX, KY, -1.14, 0, 90, 0), CHRW, MATS.M, "cyl", 0, nil, 0.6)
		add("LampWell", V(0.02, 0.36, 0.36), P(KX, KY, -1.12, 0, 90, 0), COLS.BK, MATS.P, "cyl", 0, nil, 0)
		local led = add("LampLed", V(0.035, 0.035, 0.035), CFrame.new(KX, KY + 0.15, -1.108), Color3.fromRGB(70, 42, 10), MATS.P, "ball", 0, nil, 0)
		local kb, kw = add("LampKnobBase", V(0.1, 0.1, 0.1), P(KX, KY, KZ), COLS.K, MATS.P, nil, 1, nil, 0)
		if kb and kw then
			add("LampKnobShaft", V(0.6, 0.07, 0.07), P(0, 0, -0.18, 0, 90, 0), CHRW, MATS.M, "cyl", 0, kb, 0.6)
			add("LampKnobHead", V(0.1, 0.24, 0.24), P(0, 0, 0.08, 0, 90, 0), BLKP, MATS.P, "cyl", 0, kb, 0.05)
			add("LampKnobCap", V(0.035, 0.17, 0.17), P(0, 0, 0.1425, 0, 90, 0), CHRW, MATS.M, "cyl", 0, kb, 0.6)
			for i = 0, 15 do
				local a = i * math.pi / 8
				add("LampKnobRib", V(0.03, 0.03, 0.09), CFrame.new(math.cos(a) * 0.12, math.sin(a) * 0.12, 0.08) * CFrame.Angles(0, 0, a), RIB, MATS.P, nil, 0, kb, 0.1)
			end
			car.lampKnob = { w = kw, base = kw.C0 }
		end
		car.lampLed = led
	end
	local function gauge(cx, cy, d, a0, sweep, nSeg, majorEvery, labels, redFrac, caption, nA)
		add("GaugeBezel", V(0.03, d + 0.09, d + 0.09), P(cx, cy, GZ.bez, 0, 90, 0), CHRW, MATS.M, "cyl", 0, nil, 0.6)
		add("GaugeFace", V(0.02, d, d), P(cx, cy, GZ.face, 0, 90, 0), PLC, MATS.P, "cyl", 0, nil, 0)
		local ro = d * 0.5 * 0.93
		for i = 0, nSeg do
			local f = i / nSeg
			local a = a0 + sweep * f
			local mj = (i % majorEvery == 0)
			local len = mj and d * 0.14 or d * 0.07
			local rc = ro - len / 2
			local ar = math.rad(a)
			local col = (redFrac and f >= redFrac) and REDN or WHT
			add("GaugeTick", V(mj and 0.016 or 0.009, len, 0.01), P(cx + rc * math.sin(ar), cy + rc * math.cos(ar), GZ.tick, 0, 0, -a), col, MATS.P, nil, 0, nil, 0)
		end
		local dec = add("GaugeDecal", V(d, d, 0.01), P(cx, cy, GZ.dec), PLC, MATS.P, nil, 1, nil, 0)
		if dec then
			local sg = surf(dec, Enum.NormalId.Back, 200, 200)
			if labels then
				for i, tx in ipairs(labels) do
					local f = (i - 1) / math.max(#labels - 1, 1)
					local ar = math.rad(a0 + sweep * f)
					txt(sg, tx, 100 + 56 * math.sin(ar), 100 - 56 * math.cos(ar), 30, 20, WHT)
				end
			end
			if caption then txt(sg, caption, 100, 150, 90, 20, REDN) end
		end
		local pv, pw = add("NeedlePivot", V(0.02, 0.02, 0.02), P(cx, cy, GZ.ndl, 0, 0, -nA), COLS.K, MATS.P, nil, 1, nil, 0)
		local nl = d * 0.5 * 0.86
		add("Needle", V(0.022, nl + 0.05, 0.02), P(0, (nl - 0.05) / 2, 0), REDN, MATS.P, nil, 0, pv, 0)
		add("NeedleHub", V(0.03, d * 0.15, d * 0.15), P(cx, cy, GZ.hub, 0, 90, 0), CHRW, MATS.M, "cyl", 0, nil, 0.7)
		return pw
	end
	car.nS = gauge(-2.4, 3.31, 0.5, -135, 270, 24, 2, { "0", "40", "80", "120", "160", "200", "240" }, nil, "KM/H", -135)
	car.nT = gauge(-1.75, 3.31, 0.5, -135, 270, 16, 2, { "0", "1", "2", "3", "4", "5", "6", "7", "8" }, 0.8125, "RPM x1000", -135)
	car.nSBase = car.nS and car.nS.C0
	car.nTBase = car.nT and car.nT.C0
	gauge(-1.15, 3.45, 0.17, -60, 120, 4, 2, nil, nil, nil, 25)
	gauge(-0.75, 3.45, 0.17, -60, 120, 4, 2, nil, nil, nil, 0)
	gauge(-1.15, 3.17, 0.17, -60, 120, 4, 2, nil, nil, nil, 12)
	gauge(-0.75, 3.17, 0.17, -60, 120, 4, 2, nil, nil, nil, 8)
	add("StackBezel", V(1.6, 1.15, 0.08), P(0, 2.375, -1.12), PANEL, MATS.P, nil, 0, nil, 0.05)
	add("StackTrimT", V(1.64, 0.04, 0.03), P(0, 2.97, -1.07), CHRW, MATS.M, nil, 0, nil, 0.6)
	add("StackTrimB", V(1.64, 0.04, 0.03), P(0, 1.78, -1.07), CHRW, MATS.M, nil, 0, nil, 0.6)
	for _, sd in ipairs({ -1, 1 }) do
		add("StackTrimS", V(0.04, 1.15, 0.03), P(sd * 0.82, 2.375, -1.07), CHRW, MATS.M, nil, 0, nil, 0.6)
	end
	add("RadioBody", V(1.4, 0.44, 0.05), P(0, 2.65, -1.065), PANEL2, MATS.P, nil, 0, nil, 0.05)
	add("RadioDial", V(0.78, 0.13, 0.02), P(-0.12, 2.72, -1.035), AMB, MATS.P, nil, 0, nil, 0)
	add("RadioNeedle", V(0.012, 0.15, 0.02), P(0.08, 2.72, -1.02), REDN, MATS.P, nil, 0, nil, 0)
	for _, sd in ipairs({ -1, 1 }) do
		add("RadioKnob", V(0.05, 0.2, 0.2), P(sd * 0.58, 2.65, -1.03, 0, 90, 0), CHRW, MATS.M, "cyl", 0, nil, 0.6)
	end
	for i = 0, 4 do
		add("RadioKey", V(0.14, 0.08, 0.03), P(-0.4 + i * 0.2, 2.55, -1.035), CHRW, MATS.M, nil, 0, nil, 0.5)
	end
	add("HvacPanel", V(1.4, 0.55, 0.05), P(0, 2.15, -1.065), PANEL2, MATS.P, nil, 0, nil, 0.05)
	for i, kx in ipairs({ -0.35, 0.15, 0.4 }) do
		local ty = 2.35 - (i - 1) * 0.15
		add("HvacSlot", V(1.1, 0.03, 0.012), P(0, ty, -1.04), SLOT, MATS.P, nil, 0, nil, 0)
		add("HvacSlider", V(0.1, 0.12, 0.05), P(kx, ty, -1.03), CHRW, MATS.M, nil, 0, nil, 0.6)
	end
	add("LighterRing", V(0.04, 0.17, 0.17), P(0.45, 1.88, -1.06, 0, 90, 0), CHRW, MATS.M, "cyl", 0, nil, 0.6)
	add("LighterPlug", V(0.02, 0.1, 0.1), P(0.45, 1.88, -1.035, 0, 90, 0), SLOT, MATS.P, "cyl", 0, nil, 0)
	add("GloveDoor", V(1.7, 0.8, 0.08), P(2.05, 2.6, -1.12), PANEL, MATS.P, nil, 0, nil, 0.05)
	add("GloveTrimT", V(1.74, 0.03, 0.03), P(2.05, 3.0, -1.075), CHRW, MATS.M, nil, 0, nil, 0.6)
	add("GloveTrimB", V(1.74, 0.03, 0.03), P(2.05, 2.2, -1.075), CHRW, MATS.M, nil, 0, nil, 0.6)
	add("GloveHandle", V(0.5, 0.07, 0.05), P(2.05, 2.88, -1.07), CHRW, MATS.M, nil, 0, nil, 0.6)
	add("KneePanelL", V(1.35, 0.7, 0.08), P(-1.5, 2.0, -1.12), PANEL, MATS.P, nil, 0, nil, 0.04)
	add("KneePanelR", V(1.35, 0.7, 0.08), P(1.6, 1.75, -1.12), PANEL, MATS.P, nil, 0, nil, 0.04)
	for _, vd in ipairs({ { -2.6, 2.7 }, { 2.6, 3.2 } }) do
		local vx, vy = vd[1], vd[2]
		add("VentFrame", V(0.56, 0.3, 0.06), P(vx, vy, -1.13), CHRW, MATS.M, nil, 0, nil, 0.6)
		add("VentInner", V(0.48, 0.22, 0.03), P(vx, vy, -1.095), PLC, MATS.P, nil, 0, nil, 0)
		for i = 0, 3 do
			add("VentSlat", V(0.46, 0.025, 0.02), P(vx, vy - 0.075 + i * 0.05, -1.07), PANEL2, MATS.P, nil, 0, nil, 0)
		end
	end
	add("Column", V(1.1, 0.34, 0.34), P(-1.55, 2.915, -0.971, -18, 90, 0), COLS.K, MATS.P, "cyl", 0, nil, 0.05)
	add("ColumnCollar", V(0.05, 0.4, 0.4), P(-1.55, 2.852, -1.165, -18, 90, 0), PANEL, MATS.P, "cyl", 0, nil, 0)
	add("StalkL", V(0.5, 0.05, 0.05), P(-1.97, 2.98, -0.78, 0, 0, 6), PANEL2, MATS.P, nil, 0, nil, 0.05)
	add("StalkLTip", V(0.14, 0.08, 0.08), P(-2.25, 2.99, -0.78), CHRW, MATS.M, nil, 0, nil, 0.6)
	add("StalkR", V(0.5, 0.05, 0.05), P(-1.13, 2.98, -0.78, 0, 0, -6), PANEL2, MATS.P, nil, 0, nil, 0.05)
	add("StalkRTip", V(0.14, 0.08, 0.08), P(-0.85, 2.99, -0.78), CHRW, MATS.M, nil, 0, nil, 0.6)
	local function pedal(nm, x, y, z, w, h, rx, ribs)
		local pd = add(nm, V(w, h, 0.09), P(x, y, z, rx, 0, 0), PANEL2, MATS.P, nil, 0, nil, 0.05)
		for i = 1, ribs do
			add(nm .. "Rib", V(w - 0.08, 0.03, 0.025), P(0, (i - (ribs + 1) / 2) * (h / (ribs + 1)), 0.052), COLS.K, MATS.P, nil, 0, pd, 0)
		end
		add(nm .. "Arm", V(0.09, 0.9, 0.06), P(x, y + 0.5, z - 0.2, -14, 0, 0), CHRW, MATS.M, nil, 0, nil, 0.5)
	end
	pedal("PedalBrake", -1.78, 1.62, -0.82, 0.62, 0.42, -35, 4)
	pedal("PedalGas", -1.2, 1.62, -0.82, 0.3, 0.78, -28, 5)
	add("DeadPedal", V(0.5, 0.34, 0.06), P(-2.35, 1.5, -0.88, -25, 0, 0), PANEL2, MATS.P, nil, 0, nil, 0.05)
	for _, sx in ipairs({ -1.55, 1.55 }) do
		add("FloorMat", V(1.7, 0.03, 2.4), P(sx, 1.265, 0), PANEL, MATS.P, nil, 0, nil, 0)
	end
	for _, sd in ipairs({ -1, 1 }) do
		local dx = sd * 2.94
		add("DoorPanelIn", V(0.06, 0.9, 4.4), P(dx, 2.5, 0.1), PANEL, MATS.P, nil, 0, nil, 0.03)
		add("DoorCap", V(0.1, 0.04, 4.2), P(sd * 2.92, 2.97, 0.1), CHRW, MATS.M, nil, 0, nil, 0.6)
		add("DoorStrip", V(0.03, 0.035, 3.9), P(sd * 2.905, 2.45, 0.1), CHRW, MATS.M, nil, 0, nil, 0.6)
		add("Armrest", V(0.3, 0.2, 1.8), P(sd * 2.78, 2.95, 0.9), PANEL2, MATS.P, nil, 0, nil, 0.05)
		add("DoorPull", V(0.07, 0.07, 0.8), P(sd * 2.86, 2.68, 0.9), CHRW, MATS.M, nil, 0, nil, 0.6)
		for _, pz in ipairs({ 0.55, 1.25 }) do
			add("DoorPullPost", V(0.08, 0.07, 0.07), P(sd * 2.875, 2.68, pz), CHRW, MATS.M, nil, 0, nil, 0.6)
		end
		add("CrankRosette", V(0.03, 0.24, 0.24), P(sd * 2.895, 2.4, -0.6, 0, 0, 0), CHRW, MATS.M, "cyl", 0, nil, 0.6)
		add("CrankHub", V(0.05, 0.1, 0.1), P(sd * 2.87, 2.4, -0.6, 0, 0, 0), CHRW, MATS.M, "cyl", 0, nil, 0.6)
		local cp, cw = add("CrankPivot", V(0.1, 0.1, 0.1), P(sd * 2.87, 2.4, -0.6), COLS.K, MATS.P, nil, 1, nil, 0)
		add("CrankArm", V(0.04, 0.04, 0.34), P(sd * -0.035, 0, 0.17), CHRW, MATS.M, nil, 0, cp, 0.6)
		add("CrankKnob", V(0.1, 0.09, 0.09), P(sd * -0.07, 0, 0.33), COLS.K, MATS.P, "cyl", 0, cp, 0)
		car.crank[#car.crank + 1] = { w = cw, base = cw.C0, sd = sd }
		add("DoorLock", V(0.04, 0.03, 0.03), P(sd * 2.9, 3.0, -0.9), CHRW, MATS.M, nil, 0, nil, 0.6)
		add("DoorPocket", V(0.08, 0.3, 3.1), P(sd * 2.895, 2.15, 0.1), PANEL2, MATS.P, nil, 0, nil, 0.05)
		add("DoorPocketLip", V(0.1, 0.04, 3.1), P(sd * 2.885, 2.32, 0.1), CHRW, MATS.M, nil, 0, nil, 0.6)
		add("SpeakerRing", V(0.04, 0.62, 0.62), P(sd * 2.895, 2.65, -1.5), CHRW, MATS.M, "cyl", 0, nil, 0.6)
		add("SpeakerGrille", V(0.05, 0.5, 0.5), P(sd * 2.88, 2.65, -1.5), COLS.K, MATS.P, "cyl", 0, nil, 0)
	end
	for _, sx in ipairs({ -1.55, 1.55 }) do
		add("SeatBase", V(1.2, 0.3, 1.2), P(sx, 1.38, 1.2), COLS.K, MATS.P, nil, 0, nil, 0)
		add("SeatCushion", V(1.0, 0.3, 1.7), P(sx, 1.62, 1.1), LEA, MATS.P, nil, 0, nil, 0.03)
		for i = 0, 4 do
			add("SeatPleat", V(0.17, 0.04, 1.55), P(sx - 0.4 + i * 0.2, 1.79, 1.1), LEA2, MATS.P, nil, 0, nil, 0.04)
		end
		for _, sd in ipairs({ -1, 1 }) do
			add("SeatBolster", V(0.34, 0.42, 1.7), P(sx + sd * 0.67, 1.72, 1.1), LEA, MATS.P, nil, 0, nil, 0.03)
		end
		add("SeatFront", V(1.68, 0.3, 0.2), P(sx, 1.6, 0.18), LEA, MATS.P, nil, 0, nil, 0.03)
		local bp = add("SeatBackPivot", V(0.1, 0.1, 0.1), P(sx, 2.7, 2.1, 10, 0, 0), COLS.K, MATS.P, nil, 1, nil, 0)
		add("SeatBackShell", V(1.7, 1.9, 0.22), P(0, 0, 0.08), SEATD, MATS.P, nil, 0, bp, 0)
		for i = 0, 4 do
			add("SeatBackPleat", V(0.17, 1.55, 0.05), P(-0.4 + i * 0.2, -0.02, -0.13), LEA2, MATS.P, nil, 0, bp, 0.04)
		end
		for _, sd in ipairs({ -1, 1 }) do
			add("SeatBackBolster", V(0.34, 1.7, 0.3), P(sd * 0.67, -0.02, -0.1), LEA, MATS.P, nil, 0, bp, 0.03)
			add("HeadrestPost", V(0.06, 0.34, 0.06), P(sd * 0.26, 0.92, 0), CHRW, MATS.M, nil, 0, bp, 0.6)
		end
		add("Headrest", V(0.9, 0.46, 0.26), P(0, 1.13, 0), LEA, MATS.P, nil, 0, bp, 0.03)
		add("HeadrestCap", V(0.74, 0.1, 0.22), P(0, 1.41, 0.01), LEA2, MATS.P, nil, 0, bp, 0.04)
	end
	add("RCushion", V(5.6, 0.34, 1.5), P(0, 1.7, 3.45), LEA, MATS.P, nil, 0, nil, 0.03)
	local rbp = add("RBackPivot", V(0.1, 0.1, 0.1), P(0, 2.55, 4.25, 8, 0, 0), COLS.K, MATS.P, nil, 1, nil, 0)
	add("RBackShell", V(5.6, 1.5, 0.3), P(0, 0, 0), LEA, MATS.P, nil, 0, rbp, 0.03)
	for i = 0, 8 do
		local px = -2.48 + i * 0.62
		add("RPleat", V(0.54, 0.04, 1.4), P(px, 1.89, 3.45), LEA2, MATS.P, nil, 0, nil, 0.04)
		add("RBackPleat", V(0.54, 1.4, 0.04), P(px, 0, -0.17), LEA2, MATS.P, nil, 0, rbp, 0.04)
	end
	add("ConsoleBody", V(1.1, 0.8, 3.4), P(0, 1.75, 0.9), COLS.K, MATS.P, nil, 0, nil, 0.05)
	add("ConsolePlate", V(1.0, 0.05, 1.95), P(0, 2.165, 0.175), PANEL, MATS.P, nil, 0, nil, 0.1)
	add("ConsoleLid", V(1.02, 0.14, 1.35), P(0, 2.22, 1.9), COLS.K, MATS.P, nil, 0, nil, 0.08)
	add("ConsoleLidPad", V(0.9, 0.03, 1.2), P(0, 2.295, 1.9), LEA2, MATS.P, nil, 0, nil, 0.04)
	add("ConsoleLidSeam", V(1.06, 0.03, 0.04), P(0, 2.2, 1.2), SLOT, MATS.P, nil, 0, nil, 0)
	for _, sd in ipairs({ -1, 1 }) do
		add("ConsoleTrim", V(0.04, 0.04, 3.4), P(sd * 0.54, 2.15, 0.9), CHRW, MATS.M, nil, 0, nil, 0.6)
		add("GateEdge", V(0.035, 0.02, 1.2), P(sd * 0.2, 2.195, 0), CHRW, MATS.M, nil, 0, nil, 0.6)
		add("GateEnd", V(0.435, 0.02, 0.035), P(0, 2.195, sd * 0.6), CHRW, MATS.M, nil, 0, nil, 0.6)
	end
	add("GateInner", V(0.37, 0.01, 1.17), P(0, 2.192, 0), Color3.fromRGB(14, 14, 16), MATS.P, nil, 0, nil, 0)
	add("GateSlot", V(0.16, 0.02, 0.95), P(0, 2.2, 0), SLOT, MATS.P, nil, 0, nil, 0)
	local lab = add("GateLabels", V(0.16, 0.6, 0.012), P(0.33, 2.196, -0.02, -90, 0, 0), PLC, MATS.P, nil, 1, nil, 0)
	if lab then
		local sg = surf(lab, Enum.NormalId.Back, 64, 240)
		for i, ch in ipairs({ "P", "R", "N", "D" }) do
			txt(sg, ch, 32, 30 + (i - 1) * 60, 40, 44, WHT)
		end
	end
	add("BadgeBack", V(0.44, 0.2, 0.012), P(0, 2.196, 0.86, -90, 0, 0), CHRW, MATS.M, nil, 0, nil, 0.6)
	local bdg = add("BadgeRed", V(0.36, 0.14, 0.012), P(0, 2.203, 0.86, -90, 0, 0), Color3.fromRGB(190, 20, 24), MATS.P, nil, 0, nil, 0)
	if bdg then
		local sg = surf(bdg, Enum.NormalId.Back, 180, 70)
		txt(sg, "R/T", 90, 35, 150, 56, WHT)
	end
	add("ConsoleVentBack", V(0.7, 0.6, 0.03), P(0, 1.7, 2.605), SLOT, MATS.P, nil, 0, nil, 0)
	for i = 0, 3 do
		add("ConsoleVent", V(0.62, 0.04, 0.03), P(0, 1.5 + i * 0.13, 2.62), CHRW, MATS.M, nil, 0, nil, 0.5)
	end
	add("ShiftBase", V(0.04, 0.26, 0.26), P(0, 2.21, 0, 0, 0, 90), CHRW, MATS.M, "cyl", 0, nil, 0.6)
	local piv, pivW = add("ShiftPivot", V(0.1, 0.1, 0.1), P(0, 2.2, 0), COLS.K, MATS.P, nil, 1, nil, 0)
	add("ShiftStick", V(0.62, 0.08, 0.08), P(0, 0.31, 0, 0, 0, 90), CHRW, MATS.M, "cyl", 0, piv, 0.7)
	add("ShiftCollar", V(0.04, 0.14, 0.14), P(0, 0.5, 0, 0, 0, 90), CHRW, MATS.M, "cyl", 0, piv, 0.7)
	add("ShiftKnob", V(0.4, 0.19, 0.19), P(0, 0.72, 0, 0, 0, 90), CHRW, MATS.M, "cyl", 0, piv, 0.8)
	add("ShiftCap", V(0.2, 0.2, 0.2), P(0, 0.93, 0), CHRW, MATS.M, "ball", 0, piv, 0.8)
	car.shiftW, car.shiftBase, car.shiftKn = pivW, pivW.C0, Vector3.new(0, 0.97 * S, 0)
	do
		local bl = add("BrakeGlow", V(0.2, 0.2, 0.2), P(0, 3.35, 10.3), COLS.K, MATS.P, nil, 1, nil, 0)
		local pl = Instance.new("PointLight")
		pl.Color = Color3.fromRGB(255, 30, 30)
		pl.Range = 10
		pl.Brightness = 1.5
		pl.Enabled = false
		pl.Parent = bl
		car.brakeLight = pl
	end
	for _, sd in ipairs({ -1, 1 }) do
		local sp = add("SmokeEmit", V(0.2, 0.2, 0.2), P(sd * 2.9, 0.4, 5.6), COLS.K, MATS.P, nil, 1, nil, 0)
		local pe = Instance.new("ParticleEmitter")
		pe.Texture = "rbxasset://textures/particles/smoke_main.dds"
		pe.Rate = 0
		pe.Lifetime = NumberRange.new(0.6, 1.2)
		pe.Speed = NumberRange.new(2, 6)
		pe.SpreadAngle = Vector2.new(25, 25)
		pe.Color = ColorSequence.new(Color3.fromRGB(215, 215, 215))
		pe.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1) })
		pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.5), NumberSequenceKeypoint.new(1, 5) })
		pe.Enabled = false
		pe.Parent = sp
		car.smoke[#car.smoke + 1] = pe
	end
	for _, sd in ipairs({ -1, 1 }) do
		local em = add("LampEmit", V(0.2, 0.2, 0.2), P(sd * 2.34, 2.62, -10.45), COLS.K, MATS.P, nil, 1, nil, 0)
		local sl = Instance.new("SpotLight")
		sl.Face = Enum.NormalId.Front
		sl.Range = math.min(Config.HeadlightRange or 60, 60)
		sl.Angle = 65
		sl.Brightness = Config.HeadlightBrightness or 3
		sl.Shadows = false
		sl.Color = Color3.fromRGB(255, 244, 225)
		sl.Enabled = false
		sl.Parent = em
		car.lampList[#car.lampList + 1] = { light = sl }
	end
	attachLogic(car, COLS.B)
	return car
end
local CACHE_VER = "v67a"
local CACHE_DIR = "CHARGER_SCRIPT/modelos"
local carTpl = nil
local function newPlate()
	local rng = Random.new()
	local L = "ABCDEFGHJKLMNPRSTUVWXYZ"
	local t = tostring(rng:NextInteger(1, 9))
	for _ = 1, 3 do local n = rng:NextInteger(1, #L); t = t .. string.sub(L, n, n) end
	for _ = 1, 3 do t = t .. tostring(rng:NextInteger(0, 9)) end
	return t
end
local function cachePath()
	return CACHE_DIR .. "/charger_" .. CACHE_VER .. "_s" .. tostring(S) .. "_g" .. tostring(Config.CheapGlass and 1 or 0) .. "_w" .. tostring(Config.WedgeFlip) .. "_l" .. tostring(Config.LiteMode) .. ".rbxm"
end
local function tagK(o, k)
	if o then o:SetAttribute("K", k) end
end
local function tagCar(c)
	tagK(c.bw, "bw")
	for nm, s in pairs(c.spin) do tagK(s.w, "sp:" .. nm) end
	for i, h in ipairs(c.chain) do
		tagK(h.w, "ch:" .. i)
		h.w:SetAttribute("L", h.left)
		h.w:SetAttribute("I", h.i)
	end
	for i, p in ipairs(c.tails) do tagK(p, "tl:" .. i) end
	for i, p in ipairs(c.revs) do tagK(p, "rv:" .. i) end
	for i, g in ipairs(c.win) do
		tagK(g.w, "wg:" .. i)
		g.w:SetAttribute("D", g.sd)
	end
	for i, g in ipairs(c.crank) do
		tagK(g.w, "ck:" .. i)
		g.w:SetAttribute("D", g.sd)
	end
	for i, p in ipairs(c.glow) do tagK(p, "gl:" .. i) end
	for i, p in ipairs(c.lens) do tagK(p, "ln:" .. i) end
	for i, l in ipairs(c.lampList) do tagK(l.light, "lp:" .. i) end
	for i, e in ipairs(c.smoke) do tagK(e, "sm:" .. i) end
	for i, w in ipairs(c.wheels) do
		tagK(w.kw, "w" .. i .. "k")
		w.kw:SetAttribute("F", w.front)
		w.kw:SetAttribute("S", w.side)
		tagK(w.tw, "w" .. i .. "t")
		tagK(w.blur, "w" .. i .. "b")
		tagK(w.glow, "w" .. i .. "g")
		for j, p in ipairs(w.spokes) do tagK(p, "w" .. i .. "s" .. j) end
		for j, p in ipairs(w.discs) do tagK(p, "w" .. i .. "d" .. j) end
	end
	tagK(c.shiftW, "shW")
	if c.shiftW then c.shiftW:SetAttribute("KN", c.shiftKn) end
	tagK(c.sw, "sw")
	tagK(c.nS, "nS")
	tagK(c.nT, "nT")
	tagK(c.swW, "swW")
	tagK(c.brakeLight, "bk")
	if c.lampKnob then tagK(c.lampKnob.w, "lkW") end
	tagK(c.lampLed, "lkL")
	c.model:SetAttribute("BodyColor", c._body)
end
local function bindCar(model)
	local K = {}
	for _, d in ipairs(model:GetDescendants()) do
		local k = d:GetAttribute("K")
		if k then K[k] = d end
	end
	local root = model.PrimaryPart or model:FindFirstChild("Root")
	assert(root and K.bw and K.sw and K.swW and K.bk and K.shW)
	model.PrimaryPart = root
	local car = { model = model, root = root, wheels = {}, tails = {}, revs = {}, lampList = {}, smoke = {}, wheelOff = {}, lens = {}, chain = {}, spin = {}, glow = {}, win = {}, crank = {} }
	car.bw = K.bw
	for k, d in pairs(K) do
		local nm = string.match(k, "^sp:(.+)$")
		if nm then car.spin[nm] = { w = d, base = d.C0 } end
	end
	local function list(prefix, out, wrap)
		local i = 1
		while K[prefix .. i] do
			local o = K[prefix .. i]
			out[i] = wrap and wrap(o) or o
			i = i + 1
		end
	end
	list("ch:", car.chain, function(w)
		return { w = w, base = w.C0, left = w:GetAttribute("L") == true, i = w:GetAttribute("I") or 0 }
	end)
	list("tl:", car.tails)
	list("wg:", car.win, function(w) return { w = w, base = w.C0, sd = w:GetAttribute("D") or 1 } end)
	list("ck:", car.crank, function(w) return { w = w, base = w.C0, sd = w:GetAttribute("D") or 1 } end)
	list("rv:", car.revs)
	list("gl:", car.glow)
	list("ln:", car.lens)
	list("lp:", car.lampList, function(l) return { light = l } end)
	list("sm:", car.smoke)
	for i = 1, 4 do
		local kw = K["w" .. i .. "k"]
		assert(kw and K["w" .. i .. "t"] and K["w" .. i .. "b"] and K["w" .. i .. "g"])
		local w = {
			kw = kw, tw = K["w" .. i .. "t"], base = kw.C0,
			front = kw:GetAttribute("F") == true, side = kw:GetAttribute("S"),
			spokes = {}, discs = {}, blur = K["w" .. i .. "b"], glow = K["w" .. i .. "g"],
		}
		list("w" .. i .. "s", w.spokes)
		list("w" .. i .. "d", w.discs)
		car.wheels[i] = w
		car.wheelOff[i] = Vector3.new(kw.C0.X, 0, kw.C0.Z)
	end
	car.sw, car.swW, car.swBase = K.sw, K.swW, K.swW.C0
	car.shiftW = K.shW
	if car.shiftW then
		car.shiftBase = car.shiftW.C0
		car.shiftKn = car.shiftW:GetAttribute("KN") or Vector3.new(0, 0.97 * S, 0)
	end
	car.nS, car.nT = K.nS, K.nT
	if car.nS then car.nSBase = car.nS.C0 end
	if car.nT then car.nTBase = car.nT.C0 end
	car.brakeLight = K.bk
	if K.lkW then car.lampKnob = { w = K.lkW, base = K.lkW.C0 } end
	car.lampLed = K.lkL
	local plate = model:FindFirstChild("Plate")
	local tl = plate and plate:FindFirstChildWhichIsA("TextLabel", true)
	if tl then tl.Text = newPlate() end
	attachLogic(car, model:GetAttribute("BodyColor") or COLS.B)
	return car
end
local function loadDisk()
	if Config.CacheDisk == false then return nil end
	if not (isfile and readfile and getcustomasset) then return nil end
	local path = cachePath()
	local okF, has = pcall(isfile, path)
	if not (okF and has) then return nil end
	local ok, objs = pcall(function() return game:GetObjects(getcustomasset(path)) end)
	if ok and type(objs) == "table" and objs[1] and objs[1]:IsA("Model") then return objs[1] end
	if delfile then pcall(delfile, path) end
	return nil
end
local function saveDisk(m)
	if Config.CacheDisk == false then return end
	if not (saveinstance and isfile and writefile) then return end
	pcall(function()
		if makefolder and isfolder then
			if not isfolder("CHARGER_SCRIPT") then makefolder("CHARGER_SCRIPT") end
			if not isfolder(CACHE_DIR) then makefolder(CACHE_DIR) end
		end
	end)
	local path = cachePath()
	local okH, has = pcall(isfile, path)
	if okH and has then return end
	local base = string.gsub(path, "%.rbxm$", "")
	local attempts = {
		{ Object = m, FilePath = base, FileName = base, IsModel = true, Decompile = false, SaveBytecode = false, ShowStatus = false, mode = "optimized" },
		{ Object = m, FileName = path, IsModel = true, Decompile = false },
	}
	m.Parent = workspace
	for _, opt in ipairs(attempts) do
		pcall(saveinstance, opt)
		local ok, h = pcall(isfile, path)
		if ok and h then break end
	end
	m.Parent = nil
end
function PERF.fusable(M, d, names)
	local nm = d.Name
	-- pecas da cor da carroceria nao sao fundidas: a faixa (addStripes) precisa do raio acertar a curvatura real
	-- (malha fundida usa colisao Box e deixava o teto plano / faixa esticada)
	if Config.Fuse.SkipBody ~= false and M._body then
		local a, b = d.Color, M._body
		if math.abs(a.R - b.R) + math.abs(a.G - b.G) + math.abs(a.B - b.B) < 0.01 then return false end
	end
	if DOOR_NAMES[nm] or HOOD.names[nm] or d:GetAttribute("K") ~= nil then return false end
	local D = Config.Damage
	if D then
		if D.isPanel and D.isPanel(nm) then return false end
		if D.Loose and D.Loose[(nm:gsub("%d+$", ""))] then return false end
	end
	local w = d:FindFirstChildOfClass("Weld")
	if not (w and w.Part0) then return false end
	if w.Part0 == M.root then return names[nm] == true end
	return Config.Fuse.Bases ~= false
end
function PERF.fuseParent(M, p, names)
	if p == M.root then return true end
	if Config.Fuse.Bases == false then return false end
	return p.Name == "BlowerBase" or p.Name == "SpinBase"
end
local TIRE_ONLY = { Tire = true, SideWall = true, SideWallOut = true, TreadRib = true, TreadLug = true, TreadOutBase = true, TreadOutRib = true }
function PERF.noShadowRefl(car)
	local P = Config.Perf
	if not P then return end
	local function fix(d)
		if not d:IsA("BasePart") then return end
		if P.NoShadows then d.CastShadow = false end
		if P.TireNoRefl and TIRE_ONLY[d.Name] then d.Reflectance = 0 end
	end
	for _, d in ipairs(car.model:GetDescendants()) do fix(d) end
	car.model.DescendantAdded:Connect(fix)
end
function PERF.wheelNoRefl(car)
	local P = Config.Perf
	if not (P and P.WheelNoRefl) then return end
	local cores = {}
	for _, w in ipairs(car.wheels) do
		if w.tw then
			cores[w.tw] = true
			w.tw.Reflectance = 0
		end
	end
	for _, d in ipairs(car.model:GetDescendants()) do
		if d:IsA("Weld") and d.Part0 and cores[d.Part0] and d.Part1 and d.Part1.Reflectance ~= 0 then
			d.Part1.Reflectance = 0
		end
	end
end
function PERF.fuse(M)
	local V3 = V
	local FZ = Config.Fuse
	if not (FZ and FZ.Enabled) then return end
	local AS = game:GetService("AssetService")
	local tStart = os.clock()
	local function log(fmt, ...)
		if FZ.Log ~= false then print("[CHARGER-FUSE] " .. string.format(fmt, ...)) end
	end

	local okP, nmode = pcall(function()
		local em = AS:CreateEditableMesh()
		local a = em:AddVertex(V3(0, 0, 0))
		local b = em:AddVertex(V3(1, 0, 0))
		local c2 = em:AddVertex(V3(0, 1, 0))
		local d3 = em:AddVertex(V3(0, 0, 1))
		local f = em:AddTriangle(a, c2, b)
		em:AddTriangle(a, b, d3)
		em:AddTriangle(a, d3, c2)
		em:AddTriangle(b, c2, d3)
		local mode = "auto"
		if pcall(function()
			local n = em:AddNormal(V3(0, 0, 1))
			em:SetFaceNormals(f, { n, n, n })
		end) then mode = "explicit" end
		local mp = AS:CreateMeshPartAsync(Content.fromObject(em))
		assert(mp and mp:IsA("MeshPart"), "CreateMeshPartAsync nao devolveu MeshPart")
		mp:Destroy()
		pcall(function() em:Destroy() end)
		return mode
	end)
	if not okP then
		log("indisponivel neste ambiente (sondagem falhou): %s", tostring(nmode))
		return
	end

	local tall = nil
	pcall(function()
		local w = Instance.new("WedgePart")
		w.Size = V3(2, 2, 2)
		w.Anchored = true
		w.CanQuery = true
		w.CFrame = CFrame.new(0, 30000, 0)
		w.Parent = workspace
		local pr = RaycastParams.new()
		pr.FilterType = Enum.RaycastFilterType.Include
		pr.FilterDescendantsInstances = { w }
		local hb = workspace:Raycast(V3(0, 30010, 0.7), V3(0, -20, 0), pr)
		local hf = workspace:Raycast(V3(0, 30010, -0.7), V3(0, -20, 0), pr)
		w:Destroy()
		if hb and hf then tall = (hb.Position.Y > hf.Position.Y) and 1 or -1 end
	end)
	if not tall then
		log("nao foi possivel medir a orientacao da cunha; fusao cancelada, nada foi alterado")
		return
	end

	local names = FZ.Names or { Cunha = true }
	local groups = {}
	local nCand = 0
	for _, d in ipairs(M.model:GetDescendants()) do
		if d:IsA("BasePart") and (d.ClassName == "WedgePart" or (d.ClassName == "Part" and d.Shape == Enum.PartType.Block))
			and d.Parent == M.model and PERF.fusable(M, d, names) then
			local kids = d:GetChildren()
			local w = kids[1]
			if #kids == 1 and w:IsA("Weld") and w.Part1 == d and w.Part0 and w.Part0 ~= d
				and PERF.fuseParent(M, w.Part0, names) and w.C1 == CFrame.new() then
				local col = d.Color
				local key = string.format("%d|%d|%d|%d|%.3f|%.3f|%s", d.Material.Value,
					math.floor(col.R * 255 + 0.5), math.floor(col.G * 255 + 0.5), math.floor(col.B * 255 + 0.5),
					d.Reflectance, d.Transparency, tostring(d.CastShadow))
				local byKey = groups[w.Part0]
				if not byKey then byKey = {} groups[w.Part0] = byKey end
				local g = byKey[key]
				if not g then
					g = { parent = w.Part0, parts = {}, ws = {}, color = col, mat = d.Material, refl = d.Reflectance,
						trans = d.Transparency, shadow = d.CastShadow }
					byKey[key] = g
				end
				g.parts[#g.parts + 1] = d
				g.ws[#g.ws + 1] = w
				nCand = nCand + 1
			end
		end
	end

	local keepAlive = {}
	local sliceT = os.clock()
	local function yieldSlice()
		if os.clock() - sliceT > 0.008 then
			task.wait()
			sliceT = os.clock()
		end
	end

	local function fuseChunk(g, i, j)
		local tris = {}
		local mn, mx = nil, nil
		local function P(C, x, y, z)
			local v = C * V3(x, y, z)
			if not mn then
				mn, mx = v, v
			else
				mn = V3(math.min(mn.X, v.X), math.min(mn.Y, v.Y), math.min(mn.Z, v.Z))
				mx = V3(math.max(mx.X, v.X), math.max(mx.Y, v.Y), math.max(mx.Z, v.Z))
			end
			return v
		end
		local function quad(a, b, c2, d2, n)
			tris[#tris + 1] = { a, b, c2, n }
			tris[#tris + 1] = { a, c2, d2, n }
			tris[#tris + 1] = { a, c2, b, n }
			tris[#tris + 1] = { a, d2, c2, n }
		end
		local function tri3(a, b, c2, n)
			tris[#tris + 1] = { a, b, c2, n }
			tris[#tris + 1] = { a, c2, b, n }
		end
		for k = i, j do
			local d, w = g.parts[k], g.ws[k]
			local C = w.C0
			local sz = d.Size
			local hx, hy, hz = sz.X / 2, sz.Y / 2, sz.Z / 2
			if d.ClassName == "WedgePart" then
				local tz = tall * hz
				quad(P(C, -hx, -hy, -hz), P(C, hx, -hy, -hz), P(C, hx, -hy, hz), P(C, -hx, -hy, hz),
					C:VectorToWorldSpace(V3(0, -1, 0)))
				quad(P(C, -hx, -hy, tz), P(C, hx, -hy, tz), P(C, hx, hy, tz), P(C, -hx, hy, tz),
					C:VectorToWorldSpace(V3(0, 0, tall)))
				quad(P(C, -hx, -hy, -tz), P(C, hx, -hy, -tz), P(C, hx, hy, tz), P(C, -hx, hy, tz),
					C:VectorToWorldSpace(V3(0, hz, -tall * hy).Unit))
				for _, sx in ipairs({ -1, 1 }) do
					tri3(P(C, sx * hx, -hy, -tz), P(C, sx * hx, -hy, tz), P(C, sx * hx, hy, tz),
						C:VectorToWorldSpace(V3(sx, 0, 0)))
				end
			else
				for _, sg in ipairs({ -1, 1 }) do
					quad(P(C, sg * hx, -hy, -hz), P(C, sg * hx, hy, -hz), P(C, sg * hx, hy, hz), P(C, sg * hx, -hy, hz),
						C:VectorToWorldSpace(V3(sg, 0, 0)))
					quad(P(C, -hx, sg * hy, -hz), P(C, hx, sg * hy, -hz), P(C, hx, sg * hy, hz), P(C, -hx, sg * hy, hz),
						C:VectorToWorldSpace(V3(0, sg, 0)))
					quad(P(C, -hx, -hy, sg * hz), P(C, hx, -hy, sg * hz), P(C, hx, hy, sg * hz), P(C, -hx, hy, sg * hz),
						C:VectorToWorldSpace(V3(0, 0, sg)))
				end
			end
		end
		if not mn then return false end
		local center = (mn + mx) / 2
		local size = mx - mn
		if size.X < 1e-3 or size.Y < 1e-3 or size.Z < 1e-3 then error("caixa da malha degenerada") end

		local em = AS:CreateEditableMesh()
		for _, t in ipairs(tris) do
			local v1 = em:AddVertex(t[1] - center)
			local v2 = em:AddVertex(t[2] - center)
			local v3 = em:AddVertex(t[3] - center)
			local f = em:AddTriangle(v1, v2, v3)
			if nmode == "explicit" then
				local nid = em:AddNormal(t[4])
				em:SetFaceNormals(f, { nid, nid, nid })
			end
			yieldSlice()
		end

		local content = Content.fromObject(em)
		local mp = nil
		pcall(function() mp = AS:CreateMeshPartAsync(content, { CollisionFidelity = Enum.CollisionFidelity.Box }) end)
		if not mp then mp = AS:CreateMeshPartAsync(content) end
		if FZ.KeepEditable ~= false then keepAlive[#keepAlive + 1] = em else pcall(function() em:Destroy() end) end

		local ms = mp.Size
		local function bad(a, b) return math.abs(a - b) > math.max(0.02, b * 0.02) end
		if bad(ms.X, size.X) or bad(ms.Y, size.Y) or bad(ms.Z, size.Z) then
			mp:Destroy()
			error(string.format("tamanho da malha %.3f,%.3f,%.3f diferente do esperado %.3f,%.3f,%.3f",
				ms.X, ms.Y, ms.Z, size.X, size.Y, size.Z))
		end

		mp.Name = "Fundido"
		mp.Color = g.color
		mp.Material = g.mat
		mp.Reflectance = g.refl
		mp.Transparency = g.trans
		mp.CastShadow = g.shadow
		mp.Anchored = false
		mp.CanCollide = false
		mp.CanQuery = false
		mp.CanTouch = false
		mp.Massless = true
		pcall(function() mp.RenderFidelity = Enum.RenderFidelity.Precise end)
		mp.CFrame = g.parent.CFrame * CFrame.new(center)
		local nw = Instance.new("Weld")
		nw.Part0 = g.parent
		nw.Part1 = mp
		nw.C0 = CFrame.new(center)
		nw.Parent = mp
		mp.Parent = M.model
		for k = i, j do
			local d = g.parts[k]
			pcall(function() d:Destroy() end)
		end
		return true
	end

	local fusedParts, meshes, failed = 0, 0, 0
	for _, byKey in pairs(groups) do
		for _, g in pairs(byKey) do
			local chunk = math.max(FZ.ChunkParts or 200, 20)
			local i = 1
			while i <= #g.parts do
				local j = math.min(i + chunk - 1, #g.parts)
				local ok, res = pcall(fuseChunk, g, i, j)
				if ok and res then
					fusedParts = fusedParts + (j - i + 1)
					meshes = meshes + 1
				else
					failed = failed + 1
					if not ok then log("bloco falhou (pecas originais mantidas): %s", tostring(res)) end
				end
				i = j + 1
			end
		end
	end
	M.fuseKeep = keepAlive
	for _, e in ipairs(keepAlive) do PERF.keep[#PERF.keep + 1] = e end
	log("%d de %d pecas fundidas em %d malhas | falhas=%d | normais=%s | cunha alta em Z=%d | malhas editaveis mantidas=%d | %.2fs",
		fusedParts, nCand, meshes, failed, nmode, tall, #keepAlive, os.clock() - tStart)
end

local function buildCar()
	if not carTpl then carTpl = loadDisk() end
	if carTpl then
		local ok, c = pcall(function() return bindCar(carTpl:Clone()) end)
		if ok and c then return c end
		carTpl = nil
		if delfile then pcall(delfile, cachePath()) end
	end
	local c = buildCarRaw()
	pcall(PERF.wheelNoRefl, c)
	pcall(PERF.fuse, c)
	pcall(tagCar, c)
	pcall(function() carTpl = c.model:Clone() end)
	if carTpl then
		local tpl = carTpl
		task.delay(4, function() pcall(saveDisk, tpl) end)
	end
	return c
end
local car = nil
local AUTO = {}
local gear = Config.StartGear
local held = { brake = false, brakeUi = false }
local saved = nil
local skidFolder = nil
local skidList = {}
local filterT = 0
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.IgnoreWater = true
rp.RespectCanCollide = true
local function refreshFilter()
	local list = {}
	if car and car.model then list[#list + 1] = car.model end
	if skidFolder and skidFolder.Parent then list[#list + 1] = skidFolder end
	for _, pl in ipairs(Players:GetPlayers()) do
		if pl.Character then list[#list + 1] = pl.Character end
	end
	rp.FilterDescendantsInstances = list
end
local RAYC = {}
RAYC.HS = { 2.2 * S, 3.6 * S }
RAYC.HW = 3.6 * S
RAYC.HL = 10 * S
function RAYC.wallHit(o, d)
	local h = workspace:Raycast(o, d, rp)
	if h and math.abs(h.Normal.Y) < 0.35 then return h end
	return nil
end
function RAYC.sweep(origin, dir, len, light)
	local u = Vector3.new(dir.X, 0, dir.Z)
	if u.Magnitude < 1e-4 then return len end
	u = u.Unit
	local side = Vector3.new(-u.Z, 0, u.X)
	local best = len
	local hw = RAYC.HW
	for _, off in ipairs(light and { 0, -hw, hw } or { 0, -hw, hw, -hw * 0.5, hw * 0.5 }) do
		for _, hh in ipairs(RAYC.HS) do
			local h = RAYC.wallHit(origin + side * off + Vector3.new(0, hh, 0), u * len)
			if h and h.Distance < best then best = h.Distance end
		end
	end
	return best
end
local hudApi = {}
local MODES = { "P", "R", "N", "D" }
local function modeIndex(m)
	for i, v in ipairs(MODES) do if v == m then return i end end
	return 1
end
local function setGear(n)
	n = math.clamp(math.floor(n + 0.5), 1, 5)
	if n == gear then return end
	if car then
		car.gearKick = os.clock()
		car.gearDir = n > gear and 1 or -1
	end
	gear = n
	playSound(Config.SoundDial, 0.7)
end
local function setMode(name, force)
	local c = car
	if not c then return false end
	if c.mode == name and not c.parkPending then return true end
	local sp = math.abs(c.vF or 0)
	if name == "P" then
		if force or sp < 3 then
			c.mode = "P"
			c.vel = Vector3.zero
			c.parkPending = false
			playSound(Config.SoundDial, 0.8, 0.8)
		else
			c.parkPending = true
		end
		return true
	end
	c.parkPending = false
	if (name == "R" and (c.vF or 0) > 8) or (name == "D" and (c.vF or 0) < -8) then
		playSound(Config.SoundInvalid, 0.6)
		return false
	end
	c.mode = name
	playSound(Config.SoundDial, 0.7)
	return true
end
local CAM = { on = false, orig = nil, snap = 0 }
function CAM.set(on, silent)
	on = on and true or false
	if on == CAM.on then return end
	local c = car
	if on and not (c and c.driver) then return end
	CAM.on = on
	CAM.snap = CAM.snap + 1
	local id = CAM.snap
	local o = CAM.orig or { min = 0.5, max = 128 }
	if on then
		pcall(function()
			player.CameraMinZoomDistance = 0.5
			player.CameraMaxZoomDistance = 0.5
		end)
		task.spawn(function()
			for _ = 1, 3 do RunService.RenderStepped:Wait() end
			if CAM.snap ~= id or not CAM.on then return end
			pcall(function() player.CameraMaxZoomDistance = math.max(Config.CamMaxZoom, 5) end)
		end)
	else
		pcall(function()
			player.CameraMaxZoomDistance = math.max(o.max, 14)
			player.CameraMinZoomDistance = 14
		end)
	end
	if hudApi.camSet then hudApi.camSet(on) end
end
function CAM.toggle() CAM.set(not CAM.on) end
function CAM.reset()
	CAM.snap = CAM.snap + 1
	local was = CAM.on
	CAM.on = false
	if CAM.orig then
		pcall(function()
			player.CameraMinZoomDistance = CAM.orig.min
			player.CameraMaxZoomDistance = CAM.orig.max
		end)
	end
	CAM.orig = nil
	if hudApi.camSet then hudApi.camSet(false) end
	return was
end
local FP_ARMS = { LeftUpperArm = 1, LeftLowerArm = 1, LeftHand = 1, RightUpperArm = 1, RightLowerArm = 1, RightHand = 1, ["Left Arm"] = 1, ["Right Arm"] = 1 }
local FP_BODY = { UpperTorso = 1, LowerTorso = 1, Torso = 1, LeftUpperLeg = 1, LeftLowerLeg = 1, LeftFoot = 1, RightUpperLeg = 1, RightLowerLeg = 1, RightFoot = 1, ["Left Leg"] = 1, ["Right Leg"] = 1 }
function CAM.fpStep()
	local ch = player.Character
	local head = ch and ch:FindFirstChild("Head")
	local cam = workspace.CurrentCamera
	local fp = CAM.on and head and cam and car and car.driver and (cam.CFrame.Position - head.Position).Magnitude < 2.5
	if fp then
		for _, d in ipairs(ch:GetChildren()) do
			if d:IsA("BasePart") and (FP_ARMS[d.Name] or (Config.CamShowBody and FP_BODY[d.Name])) then
				d.LocalTransparencyModifier = 0
			end
		end
		CAM.fpOn = true
	elseif CAM.fpOn then
		CAM.fpOn = false
		if ch then
			local near = head and cam and (cam.CFrame.Position - head.Position).Magnitude < 2.5
			for _, d in ipairs(ch:GetChildren()) do
				if d:IsA("BasePart") and (FP_ARMS[d.Name] or FP_BODY[d.Name]) then
					d.LocalTransparencyModifier = near and 1 or 0
				end
			end
		end
	end
end
local function ctrlSet(on)
	pcall(function()
		if controls == nil then getMove() end
		if controls then
			if on then controls:Enable() else controls:Disable() end
		end
	end)
end
local function ghostChar(ch)
	if not saved then return end
	for _, p in ipairs(ch:GetDescendants()) do
		if p:IsA("BasePart") then
			if saved.collide[p] == nil then saved.collide[p] = p.CanCollide end
			p.CanCollide = false
		end
	end
end
local function endBoard(c)
	c.board = nil
	c.boardFrom = nil
	doorSet(c, 0)
	ctrlSet(true)
end
local function easeIO(x)
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end
local function enterCar(c)
	if not c or c.driver or c.cine then return end
	local ch, hum, rpart = charParts()
	if not ch then return end
	saved = {
		collide = {},
		jump = hum:GetStateEnabled(Enum.HumanoidStateType.Jumping),
		auto = hum.AutoRotate,
		minZoom = player.CameraMinZoomDistance,
		maxZoom = player.CameraMaxZoomDistance,
	}
	CAM.orig = { min = player.CameraMinZoomDistance, max = player.CameraMaxZoomDistance }
	hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
	pcall(function() player.CameraMinZoomDistance = 14 end)
	c.exiting = nil
	c.doorClose = nil
	c.driver = true
	c.boardFrom = rpart.CFrame
	c.boardT0 = os.clock()
	if Config.BoardAnim ~= false then
		hum.Sit = false
		local cfg = Config.Board or {}
		local standRel = CFrame.new((cfg.StandX or -4.6) * S, 0, (cfg.StandZ or 1.6) * S)
		local wp = {}
		local lp = c.cf:PointToObjectSpace(rpart.Position)
		if lp.X > -3.8 * S then
			local zWay = (lp.Z < 0) and (-11.5 * S) or (11 * S)
			wp[1] = c.cf:PointToWorldSpace(Vector3.new(-7 * S, 0, zWay))
		end
		local dist, prev = 0, rpart.Position
		for _, w in ipairs(wp) do
			dist = dist + (Vector3.new(w.X - prev.X, 0, w.Z - prev.Z)).Magnitude
			prev = w
		end
		local stand = c.cf:PointToWorldSpace(standRel.Position)
		dist = dist + Vector3.new(stand.X - prev.X, 0, stand.Z - prev.Z).Magnitude
		local t0 = os.clock()
		c.board = {
			ph = "walk", t0 = t0, tStart = t0, standRel = standRel, wp = wp, i = 1,
			walkMax = math.clamp(1.0 + dist / math.max(hum.WalkSpeed, 8) * 1.25, 1.5, 6),
		}
		ctrlSet(false)
	else
		ghostChar(ch)
		hum.AutoRotate = false
		hum.Sit = true
	end
end
local function restoreChar()
	local ch, hum = charParts()
	if saved then
		for p, v in pairs(saved.collide) do
			if p.Parent then p.CanCollide = v end
		end
		if hum then
			pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, saved.jump ~= false) end)
			pcall(function() hum.AutoRotate = saved.auto ~= false end)
		end
		pcall(function() player.CameraMinZoomDistance = saved.minZoom or 0.5 end)
		pcall(function() player.CameraMaxZoomDistance = saved.maxZoom or 128 end)
	end
	CAM.reset()
	saved = nil
	if hum then pcall(function() hum.Sit = false end) end
end
local function setEngine(c, on)
	if not c or not c.driver then return end
	on = on and true or false
	if on then
		if c.engineOn or c.ign then return end
		if Config.Damage.Enabled and ((c.dmg or 0) >= Config.Damage.DeadAt or Config.Damage.noStart(c)) then
			playSound(Config.SoundStartFail, 0.8)
			return
		end
		c.ign = { t0 = os.clock() }
		return
	end
	if c.ign then return end
	if not c.engineOn then return end
	c.engineOn = false
end
local function ignStep(c, dt)
	local I = Config.Ignition
	local now = os.clock()
	local ign = c.ign
	if ign and not c.driver then
		c.ign = nil
		ign = nil
		if c.startSnd and c.startSnd.Parent then pcall(function() c.startSnd:Stop() end) end
		if c.failSnd and c.failSnd.Parent then pcall(function() c.failSnd:Stop() end) end
	end
	c.crankRpm = nil
	c.shakeA = (c.shakeA or 0) * math.exp(-7 * dt)
	local offA, onA, stA = math.rad(I.OffAngle), math.rad(I.OnAngle), math.rad(I.StartAngle)
	local tgt = c.engineOn and onA or offA
	local reach = 0
	if ign then
		local t = now - ign.t0
		local R, T, C = I.ReachTime, I.TurnTime, I.CrankTime
		reach = 1
		tgt = offA
		if t >= R and t < R + T then
			if not ign.click then
				ign.click = true
				playSound(Config.SoundDial, 0.5, 1.3)
			end
			tgt = offA + (stA - offA) * easeIO((t - R) / T)
		elseif t >= R + T then
			tgt = stA
			if not ign.snd then
				ign.snd = true
				if Config.SoundStartFail and not c.lastFail and math.random() < (I.FailChance or 0) then
					ign.fail = true
					c.lastFail = true
					c.failSnd = cabinAttach(playSound(Config.SoundStartFail, 0.9))
				else
					c.lastFail = false
					c.startSnd = cabinAttach(playSound(Config.SoundStart, 0.9))
					c.startT = now
				end
			end
			local k = t - R - T
			c.crankRpm = 170 + 90 * math.sin(k * 26) + 50 * math.sin(k * 9.3)
			c.shakeA = math.max(c.shakeA, 0.35)
			if ign.fail then
				local fs = c.failSnd
				if (not fs) or (not fs.Parent) or (k > 0.6 and fs.IsLoaded and not fs.IsPlaying) or (k > 1.5 and not fs.IsLoaded) or k > 5 then
					c.ign = nil
				end
			elseif k >= C then
				c.ign = nil
				c.engineOn = true
				c.rpm = math.max(c.rpm or 0, I.KickRpm)
				c.kickT = now
				c.shakeA = I.KickShake
			end
		end
	elseif c.kickT and now - c.kickT < 0.3 then
		reach = 1
	end
	if c.engineOn and math.abs(c.vF or 0) < 3 then
		c.shakeA = math.max(c.shakeA, 0.12)
	end
	if c.shakeA < 0.005 then c.shakeA = 0 end
	local ir = c.ignReach or 0
	ir = ir + math.clamp(reach - ir, -dt / 0.25, dt / math.max(I.ReachTime, 0.05))
	c.ignReach = ir
	if c.keyW and c.keyW.Parent then
		local vis = c.driver and 0 or 1
		if c.keyVis ~= vis then
			c.keyVis = vis
			for _, kp in ipairs(c.keyParts) do kp.Transparency = vis end
		end
		local a = c.keyAng or 0
		local na = a + (tgt - a) * (1 - math.exp(-18 * dt))
		if math.abs(na - a) > 1e-4 or c.keyAng == nil then
			c.keyAng = na
			c.keyW.C0 = c.keyBase * CFrame.Angles(na, 0, 0)
		end
	end
end
local function buildIgnition(c)
	local I = Config.Ignition
	local function mk(name, size, color, mat, refl)
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size * S
		p.Color = color
		p.Material = mat
		p.Reflectance = refl or 0
		p.Anchored = false
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Massless = true
		p.CastShadow = false
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = c.model
		return p
	end
	local function weld(p0, p1, cf)
		local w = Instance.new("Weld")
		w.Part0 = p0
		w.Part1 = p1
		w.C0 = cf
		w.Parent = p1
		return w
	end
	local blade = mk("IgnitionKeyBlade", Vector3.new(0.2, 0.045, 0.1), Color3.fromRGB(205, 208, 216), Enum.Material.Metal, 0.3)
	local head = mk("IgnitionKeyHead", Vector3.new(0.05, 0.26, 0.2), Color3.fromRGB(28, 28, 32), Enum.Material.Plastic, 0)
	blade.Transparency = 1
	head.Transparency = 1
	c.keyBase = CFrame.new(I.Pos * S)
	c.keyW = weld(c.root, blade, c.keyBase)
	weld(blade, head, CFrame.new(0.17 * S, 0, 0))
	c.keyParts = { blade, head }
	c.keyVis = 1
	c.keyAng = nil
	c.exh = {}
	for i, pos in ipairs(I.Exhaust) do
		local sp = mk("ExhaustEmit", Vector3.new(0.2, 0.2, 0.2), Color3.fromRGB(10, 10, 12), Enum.Material.Plastic, 0)
		sp.Transparency = 1
		weld(c.root, sp, CFrame.new(pos * S))
		local pe = Instance.new("ParticleEmitter")
		pe.Texture = "rbxasset://textures/particles/smoke_main.dds"
		pe.Rate = 0
		pe.Enabled = false
		pe.EmissionDirection = Enum.NormalId.Back
		pe.Lifetime = NumberRange.new(0.7, 1.4)
		pe.Speed = NumberRange.new(3, 7)
		pe.SpreadAngle = Vector2.new(9, 9)
		pe.Drag = 1.5
		pe.Acceleration = Vector3.new(0, 1.6, 0)
		pe.Rotation = NumberRange.new(0, 360)
		pe.RotSpeed = NumberRange.new(-40, 40)
		pe.LightInfluence = 1
		pe.Color = ColorSequence.new(Color3.fromRGB(190, 190, 190))
		pe.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(1, 1) })
		pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4 * S), NumberSequenceKeypoint.new(1, 2.6 * S) })
		pe.Parent = sp
		c.exh[i] = pe
	end
	c.exhState = nil
end
local function exhaustStep(c)
	local ex = c.exh
	if not ex then return end
	local I = Config.Ignition
	local now = os.clock()
	local kick = c.kickT and (now - c.kickT) or 99
	local rate, state = 0, 1
	if c.ign and c.ign.snd then
		rate, state = 12, 3
	elseif c.engineOn then
		local thr = c.throttle or 0
		rate = 5 + thr * 70 + math.clamp(((c.rpm or 0) - 900) / 6000, 0, 1) * 25
		if kick < 1.6 then
			rate = rate + (1 - kick / 1.6) * 60
			state = 3
		elseif thr > 0.5 then
			state = 2
		end
	end
	if c.waterOn then rate = 0 end
	rate = rate * I.SmokeMul
	rate = math.floor(rate + 0.5)
	if c.exhRate ~= rate then
		c.exhRate = rate
		for _, e in ipairs(ex) do
			e.Rate = rate
			e.Enabled = rate > 0
		end
	end
	if c.exhState ~= state then
		c.exhState = state
		local col = state == 3 and Color3.fromRGB(70, 70, 74) or (state == 2 and Color3.fromRGB(120, 120, 124) or Color3.fromRGB(190, 190, 190))
		local cs = ColorSequence.new(col)
		for _, e in ipairs(ex) do e.Color = cs end
	end
	if c.kickT and c.kickEmit ~= c.kickT then
		c.kickEmit = c.kickT
		if not c.waterOn then for _, e in ipairs(ex) do e:Emit(math.floor(26 * I.SmokeMul + 0.5)) end end
	end
end
local ANIM = {}
function ANIM.exitCarNow(c, keepDoor, noTeleport)
	if not c or not c.driver then return end
	local ch, hum, rpart = charParts()
	if c.board then c.board = nil; ctrlSet(true) end
	c.exiting = nil
	if not keepDoor then c.doorClose = nil; doorSet(c, 0) end
	c.driver = false
	c.boardFrom = nil
	restoreChar()
	if rpart and not noTeleport then
		local out = c.cf * CFrame.new(-5.2 * S, 2.5, 1.0 * S)
		rpart.CFrame = CFrame.new(out.Position) * CFrame.Angles(0, c.yaw, 0)
		rpart.AssemblyLinearVelocity = Vector3.zero
		if hum then pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end) end
	elseif hum then
		pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
	end
	setMode("P")
end
function ANIM.boardStep(c, B, ch, hum, rpart, seatCF)
	local cfg = Config.Board or {}
	local now = os.clock()
	local t = now - B.t0
	local seg = ANIM.seg
	local OA = math.rad(cfg.OpenAngle or 64)
	if now - B.tStart > 14 then
		ghostChar(ch)
		pcall(function() hum.AutoRotate = false; hum.Sit = true end)
		endBoard(c)
		return true
	end
	local ph = B.ph
	if ph == "walk" then
		local stand = c.cf:PointToWorldSpace(B.standRel.Position)
		local tgt = B.wp[B.i] or stand
		local pos = rpart.Position
		local d = Vector3.new(tgt.X - pos.X, 0, tgt.Z - pos.Z).Magnitude
		local timeout = (now - B.tStart) > B.walkMax
		if not timeout and d > 1.3 then
			pcall(function() hum:MoveTo(tgt) end)
			return false
		end
		if not timeout and B.wp[B.i] then
			B.i = B.i + 1
			return false
		end
		pcall(function() hum.AutoRotate = false end)
		local h = (hum.RigType == Enum.HumanoidRigType.R6) and 3 or (hum.HipHeight + rpart.Size.Y / 2)
		if timeout then
			rpart.CFrame = CFrame.new(stand.X, stand.Y + h, stand.Z) * rpart.CFrame.Rotation
		end
		pcall(function() hum:MoveTo(rpart.Position) end)
		B.h = h
		B.gy = rpart.Position.Y - h
		B.base = rpart.Position
		B.ph = "open"
		B.t0 = now
		B.o0 = rpart.CFrame.Rotation
		return false
	elseif ph == "open" then
		local T = cfg.OpenTime or 1.0
		local u = math.clamp(t / T, 0, 1)
		if u >= 0.3 and not B.snd then
			B.snd = true
			playSound(Config.SoundDoorOpen, 0.8)
		end
		doorSet(c, OA * seg(u, 0.3, 1.0))
		local off = c.cf:VectorToWorldSpace(Vector3.new((0.25 * seg(u, 0, 0.3) - 0.35 * seg(u, 0.45, 1)) * S, 0, 0.5 * S * seg(u, 0.4, 1)))
		local pos = B.base + off
		local face = c.cf.RightVector * Vector3.new(1, 0, 1)
		local cur = CFrame.new(pos) * B.o0
		if face.Magnitude > 0.01 then
			cur = cur:Lerp(CFrame.lookAt(pos, pos + face.Unit), seg(t, 0, 0.3))
		end
		rpart.CFrame = cur
		local v = rpart.AssemblyLinearVelocity
		rpart.AssemblyLinearVelocity = Vector3.new(0, v.Y, 0)
		if u >= 1 then
			B.ph = "in"
			B.t0 = now
			B.p0 = rpart.Position
			B.o0 = rpart.CFrame.Rotation
			local gnd = Vector3.new(B.p0.X, B.gy, B.p0.Z)
			local lk = c.cf.LookVector
			B.R0l = c.cf:PointToObjectSpace(gnd - lk * (0.3 * S))
			B.L0l = c.cf:PointToObjectSpace(gnd + lk * (0.3 * S))
			ghostChar(ch)
		end
		return false
	elseif ph == "in" then
		local u = t / (cfg.InTime or 2.1)
		if u >= 0.2 and not hum.Sit then hum.Sit = true end
		local R = ANIM.inPose(c, B, math.min(u, 1), seatCF)
		rpart.CFrame = CFrame.new(R.pos) * R.rot
		rpart.AssemblyLinearVelocity = Vector3.zero
		rpart.AssemblyAngularVelocity = Vector3.zero
		if u >= 1 then
			B.ph = "settle"
			B.t0 = now
		end
		return false
	elseif ph == "settle" then
		B.shiftV = nil
		if t >= (cfg.SettleTime or 0.15) then
			B.ph = "close"
			B.t0 = now
		end
		return true
	else
		local u = t / (cfg.CloseTime or 0.9)
		if u >= 1 then
			doorSet(c, 0)
			playSound(Config.SoundDoorClose, 0.9)
			B.shiftV = nil
			endBoard(c)
			return true
		end
		doorSet(c, OA * (1 - seg(u, 0.25, 0.95)))
		local lean = seg(u, 0, 0.3) * (1 - seg(u, 0.62, 1))
		B.shiftV = c.cf:VectorToWorldSpace(Vector3.new(-0.35 * S * lean, 0, 0))
		return true
	end
end
function ANIM.exitStep(c, X, ch, hum, rpart, seatCF)
	local cfgB = Config.Board or {}
	local cfgX = Config.Exit or {}
	local now = os.clock()
	local t = now - X.t0
	local seg = ANIM.seg
	local OA = math.rad(cfgB.OpenAngle or 64)
	if now - X.tStart > 8 then
		ANIM.exitCarNow(c)
		return
	end
	rpart.AssemblyLinearVelocity = Vector3.zero
	rpart.AssemblyAngularVelocity = Vector3.zero
	if not hum.Sit then hum.Sit = true end
	if X.ph == "open" then
		local ot = cfgX.OpenTime or 0.9
		local u = math.clamp(t / ot, 0, 1)
		if u >= 0.25 and not X.snd then
			X.snd = true
			playSound(Config.SoundDoorOpen, 0.8)
		end
		doorSet(c, OA * seg(u, 0.25, 1))
		rpart.CFrame = seatCF + c.cf:VectorToWorldSpace(Vector3.new(-0.2 * S * seg(u, 0.1, 0.5), 0, 0))
		if u >= 1 then
			X.ph = "out"
			X.t0 = now
			local st = c.cf:PointToWorldSpace(Vector3.new((cfgB.StandX or -4.6) * S - 0.5 * S, 0, (cfgB.StandZ or 1.6) * S))
			local gy = st.Y
			pcall(function()
				local rp = RaycastParams.new()
				rp.FilterType = Enum.RaycastFilterType.Exclude
				rp.FilterDescendantsInstances = { c.model, ch }
				local hit = workspace:Raycast(st + Vector3.new(0, 6, 0), Vector3.new(0, -16, 0), rp)
				if hit then gy = hit.Position.Y end
			end)
			local h = (hum.RigType == Enum.HumanoidRigType.R6) and 3 or (hum.HipHeight + rpart.Size.Y / 2)
			X.standPos = Vector3.new(st.X, gy + h + 0.1, st.Z)
			X.gnd = Vector3.new(st.X, gy, st.Z)
			X.r0 = seatCF.Rotation
			local out = -c.cf.RightVector * Vector3.new(1, 0, 1)
			if out.Magnitude < 0.01 then out = Vector3.new(-1, 0, 0) end
			X.outRot = CFrame.lookAt(Vector3.zero, out.Unit).Rotation
		end
	else
		local u = math.clamp(t / (cfgX.OutTime or 2.0), 0, 1)
		local R = ANIM.outPose(c, X, u, seatCF)
		rpart.CFrame = CFrame.new(R.pos) * R.rot
		if u >= 1 then
			rpart.CFrame = CFrame.new(X.standPos) * X.outRot
			ANIM.exitCarNow(c, true, true)
			c.doorClose = { t0 = now + (cfgX.CloseDelay or 0.25) }
		end
	end
end
function ANIM.doorCloseStep(c)
	local D = c.doorClose
	if not D then return end
	local cfgB = Config.Board or {}
	local cfgX = Config.Exit or {}
	local OA = math.rad(cfgB.OpenAngle or 64)
	local t = os.clock() - D.t0
	if t < 0 then return end
	local x = t / (cfgX.CloseTime or 0.4)
	if x >= 1 then
		doorSet(c, 0)
		playSound(Config.SoundDoorClose, 0.9)
		c.doorClose = nil
	else
		doorSet(c, OA * (1 - x * x))
	end
end
local function exitCar(c, instant)
	if not c or not c.driver then return end
	if c.exiting then return end
	local ch, hum, rpart = charParts()
	if instant or Config.ExitAnim == false or not ch or c.board or c.boardFrom
		or math.abs(c.vF or 0) > ((Config.Exit and Config.Exit.MaxSpeed) or 3) then
		ANIM.exitCarNow(c)
		return
	end
	setMode("P", true)
	c.doorClose = nil
	local t0 = os.clock()
	c.exiting = { ph = "open", t0 = t0, tStart = t0 }
end
function RAYC.skidTrail(c, i)
	c.skidTr = c.skidTr or {}
	local tr = c.skidTr[i]
	if tr and tr.Parent then return tr end
	local off = c.wheelOff and c.wheelOff[i]
	if not (off and c.root and c.root.Parent) then return nil end
	local nm = "SkidTrail" .. i
	tr = c.root:FindFirstChild(nm)
	if not tr then
		local hw = 0.6 * S
		local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
		a0.Name, a1.Name = nm .. "A", nm .. "B"
		a0.Position = Vector3.new(off.X - hw, 0.06, off.Z)
		a1.Position = Vector3.new(off.X + hw, 0.06, off.Z)
		a0.Parent, a1.Parent = c.root, c.root
		tr = Instance.new("Trail")
		tr.Name = nm
		tr.Attachment0, tr.Attachment1 = a0, a1
		tr.FaceCamera = false
		tr.Lifetime = (Config.LiteMode == "super") and 3 or 6
		tr.MinLength = 0.5
		tr.LightEmission = 0
		tr.LightInfluence = 1
		tr.Color = ColorSequence.new(Color3.fromRGB(12, 12, 14))
		tr.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.2),
			NumberSequenceKeypoint.new(0.7, 0.45),
			NumberSequenceKeypoint.new(1, 1),
		})
		tr.Enabled = false
		tr.Parent = c.root
	end
	c.skidTr[i] = tr
	return tr
end
local function addSkid(p0, p1, up)
	local d = (p1 - p0).Magnitude
	if d < 0.6 or d > 14 then return end
	if not skidFolder or not skidFolder.Parent then
		skidFolder = Instance.new("Folder")
		skidFolder.Name = "ChargerSkids"
		skidFolder.Parent = workspace
		skidList = {}
		refreshFilter()
	end
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Material = PLASTIC
	part.Color = Color3.fromRGB(14, 14, 16)
	part.Transparency = 0.2
	part.Size = Vector3.new(1.2 * S, 0.06, d + 0.15)
	local fwdV = (p1 - p0).Unit
	local right = fwdV:Cross(up)
	if right.Magnitude < 0.01 then part:Destroy() return end
	part.CFrame = CFrame.fromMatrix((p0 + p1) / 2 + up * 0.05, right.Unit, up, -fwdV)
	part.Parent = skidFolder
	skidList[#skidList + 1] = part
	while #skidList > 200 do
		local old = table.remove(skidList, 1)
		if old then old:Destroy() end
	end
	task.delay(12, function()
		if part.Parent then part:Destroy() end
	end)
end
local function tiltOf(c)
	local cu = c.up
	return math.clamp(math.sqrt(cu.X * cu.X + cu.Z * cu.Z) / math.max(cu.Y, 0.2), 0, 2.5)
end
local function groundRay(base, tilt)
	local ext = 8.4 * S * tilt
	local lift = 4.6 * S + ext
	local res = workspace:Raycast(base + Vector3.new(0, lift, 0), Vector3.new(0, -(lift + 4.5 * S + ext), 0), rp)
	if res then return res end
	local hi = 20 * S
	local r2 = workspace:Raycast(base + Vector3.new(0, hi, 0), Vector3.new(0, -(hi + 14 * S), 0), rp)
	if r2 and r2.Normal.Y > 0.3 and r2.Position.Y - base.Y < 11 * S then return r2 end
	return nil
end
local function climbable(c, hit)
	local o = hit.Position - hit.Normal * 0.3 + Vector3.new(0, 8 * S, 0)
	local t = workspace:Raycast(o, Vector3.new(0, -16 * S, 0), rp)
	if not t or t.Normal.Y < 0.5 then return false end
	local fx, fz = -math.sin(c.yaw), -math.cos(c.yaw)
	local cu = c.up
	local sl = -(cu.X * fx + cu.Z * fz) / math.max(cu.Y, 0.2)
	local along = (hit.Position.X - c.pos.X) * fx + (hit.Position.Z - c.pos.Z) * fz
	local base = c.pos.Y + math.max(math.min(sl, 1.8) * along, 0)
	return t.Position.Y - base < Config.StepUp * S * 1.2
end
local function noseNeed(c, cfY, posN)
	local lf = cfY.LookVector
	local cu = c.up
	local best = nil
	local tl = tiltOf(c)
	local rt = Vector3.new(-lf.Z, 0, lf.X)
	local sl = -(cu.X * lf.X + cu.Z * lf.Z) / math.max(cu.Y, 0.2)
	local sr = -(cu.X * rt.X + cu.Z * rt.Z) / math.max(cu.Y, 0.2)
	for _, d in ipairs({ 8.4 * S, -8.4 * S }) do
		for _, off in ipairs({ 0, 3.2 * S, -3.2 * S }) do
			local o = Vector3.new(posN.X + lf.X * d + rt.X * off, c.pos.Y, posN.Z + lf.Z * d + rt.Z * off)
			local bh = groundRay(o, tl)
			if bh and bh.Normal.Y > 0.3 then
				local need = bh.Position.Y - 0.7 * S - d * sl - off * sr
				if not best or need > best then best = need end
			end
		end
	end
	return best
end
local function landFx(c, imp, bottom)
	if imp < 55 then return end
	local n = math.clamp(math.floor(imp / 7), 6, 40)
	for _, pe in ipairs(c.smoke) do
		pcall(function() pe:Emit(n) end)
	end
	if (bottom or imp > 140) and c.root then
		if not c.fxSpark then
			local e = Instance.new("ParticleEmitter")
			e.Name = "LandSparks"
			e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
			e.Rate = 0
			e.Lifetime = NumberRange.new(0.2, 0.55)
			e.Speed = NumberRange.new(18, 48)
			e.SpreadAngle = Vector2.new(60, 60)
			e.EmissionDirection = Enum.NormalId.Top
			e.Acceleration = Vector3.new(0, -140, 0)
			e.Color = ColorSequence.new(Color3.fromRGB(255, 190, 90), Color3.fromRGB(255, 90, 20))
			e.LightEmission = 1
			e.LightInfluence = 0
			e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0) })
			e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
			e.Parent = c.root
			c.fxSpark = e
		end
		pcall(function() c.fxSpark:Emit(math.clamp(math.floor(imp / 5), 8, 45)) end)
	end
end
local function landImpact(c, imp, nrm, yaw)
	local RJ = Config.RampJump
	local fl = Vector3.new(-math.sin(yaw), 0, -math.cos(yaw))
	local rv = Vector3.new(math.cos(yaw), 0, -math.sin(yaw))
	local aP, aR = c.aP or 0, c.aR or 0
	local gP = aP
	if nrm then
		local ny = math.max(nrm.Y, 0.2)
		gP = math.atan(-(nrm.X * fl.X + nrm.Z * fl.Z) / ny)
		local gR = math.atan(-(nrm.X * rv.X + nrm.Z * rv.Z) / ny)
		c.up = nrm
		c.rkP = (c.rkP or 0) + math.clamp(aP - gP, -0.5, 0.5)
		c.rkR = (c.rkR or 0) + math.clamp(aR - gR, -0.4, 0.4)
	end
	c.rkPV = (c.rkPV or 0) + math.clamp((c.aPV or 0) * 0.35, -1.5, 1.5)
	c.rkRV = (c.rkRV or 0) + math.clamp((c.aRV or 0) * 0.35, -1.5, 1.5)
	local share = math.clamp(0.5 + (gP - aP) * 2.5, 0.08, 0.92)
	local skew = (share - 0.5) * 2
	local dv = math.min(imp * 0.16, RJ.LandSus)
	c.susV = c.susV - dv * 0.6
	c.rkPV = c.rkPV - skew * imp * 0.012
	c.landPend = {
		t = 0.07 + 0.05 * (1 - math.abs(skew)),
		sv = dv * 0.4,
		pv = skew * imp * 0.009,
		snd = imp > 60 and math.clamp(0.25 + imp / 350, 0.3, 0.8) or 0,
	}
	if imp > 35 then
		cabinAttach(playSound(Config.SoundLand, math.clamp(0.45 + imp / 220, 0.5, 1.4), math.clamp(1.1 - imp / 700, 0.7, 1.0)))
	end
	landFx(c, imp, imp * 0.16 / 10.5 > 1.3)
	return 1 - math.clamp((imp - 50) / 900, 0, RJ.LandLoss)
end
RAYC.W = { empty = {}, enabled = true, t = 0, list = {}, dirty = true, extra = {}, wc = setmetatable({}, { __mode = "k" }) }
RAYC.W.wrp = RaycastParams.new()
RAYC.W.wrp.FilterType = Enum.RaycastFilterType.Exclude
RAYC.W.wrp.IgnoreWater = false
RAYC.W.wrp.RespectCanCollide = false
RAYC.W.plain = { "agua", "\u{E1}gua", "water", "lake", "lago", "ocean", "oceano", "piscina", "swim", "nadar", "river", "pond", "lagoa" }
RAYC.W.word = { "sea", "mar", "rio" }
function RAYC.W.hasWord(n, w)
	local s = " " .. string.gsub(n, "[^%a\128-\255]", " ") .. " "
	return string.find(s, " " .. w .. " ", 1, true) ~= nil
end
function RAYC.W.isWater(inst)
	local o = inst
	for _ = 1, 3 do
		if not o or o == workspace then break end
		local n = string.lower(o.Name)
		for _, k in ipairs(RAYC.W.plain) do
			if string.find(n, k, 1, true) then return true end
		end
		for _, k in ipairs(RAYC.W.word) do
			if RAYC.W.hasWord(n, k) then return true end
		end
		o = o.Parent
	end
	return false
end
function RAYC.W.probe(c, pos)
	local W = RAYC.W
	if W.dirty then
		W.wrp.FilterDescendantsInstances = W.list
		W.dirty = false
	end
	local o = Vector3.new(pos.X, c.pos.Y + 14 * S, pos.Z)
	local dir = Vector3.new(0, -40 * S, 0)
	for _ = 1, 5 do
		local h = workspace:Raycast(o, dir, W.wrp)
		if not h then return nil end
		local ins = h.Instance
		if ins:IsA("Terrain") then
			if h.Material == Enum.Material.Water then return h.Position.Y end
			return nil
		end
		local wv = W.wc[ins]
		if wv == nil then
			wv = RAYC.W.isWater(ins)
			W.wc[ins] = wv
		end
		if wv then return h.Position.Y end
		if ins.CanCollide then return nil end
		W.list[#W.list + 1] = ins
		W.extra[#W.extra + 1] = ins
		W.wrp.FilterDescendantsInstances = W.list
	end
	return nil
end
Config.Water = { Time = 0.15, Drop = 0.5, Tilt = 0.4, Lift = 0.95, Shift = 0.9, CoverT = 0.22, CoverBottom = 0.95, Sink = 1.8, PlaneLift = 0.2 }
function RAYC.W.mk(c, cls)
	local p = Instance.new(cls)
	p.Name = "WheelCover"
	p.Size = Vector3.new(0.2, 0.2, 0.2)
	p.Material = Enum.Material.SmoothPlastic
	p.Color = c._body or Config.Tweaks.BodyColor or Config.BodyColor
	p.Reflectance = 0.12
	p.Transparency = 1
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = c.model
	local wd = Instance.new("Weld")
	wd.Part0 = c.root
	wd.Part1 = p
	wd.Parent = p
	return { p = p, w = wd }
end
RAYC.W.ARCH = {
	front = { z0 = -7.1, dz = 0.2, top = { 2.1395, 2.4280, 2.6180, 2.7540, 2.8510, 2.9165, 2.9545, 2.9670, 2.9670, 2.9545, 2.9165, 2.8510, 2.7540, 2.6180, 2.4280, 2.1395 }, x = { 3.543, 3.544, 3.545, 3.547, 3.548, 3.549, 3.549, 3.548, 3.547, 3.545, 3.544, 3.543, 3.541, 3.540, 3.539, 3.537 } },
	rear = { z0 = 3.9, dz = 0.2, top = { 1.9780, 2.4090, 2.6660, 2.9175, 3.0365, 3.1225, 3.1815, 3.2160, 3.2270, 3.2270, 3.2160, 3.1815, 3.1225, 3.0365, 2.9175, 2.7575, 2.5370, 2.1930 }, x = { 3.515, 3.525, 3.535, 3.610, 3.613, 3.615, 3.618, 3.621, 3.623, 3.626, 3.629, 3.628, 3.624, 3.620, 3.616, 3.612, 3.608, 3.604 }, th = { 0.35, 0.35, 0.35 } },
}
function RAYC.W.cover(c, w)
	if w.cover then return w.cover end
	local WC = Config.Water
	local A = w.front and RAYC.W.ARCH.front or RAYC.W.ARCH.rear
	local n = #A.top
	local function th(i) return (A.th and A.th[i]) or WC.CoverT end
	local cols = {}
	local i = 1
	while i <= n do
		local j = i + 1
		local e = RAYC.W.mk(c, "Part")
		if j <= n and th(j) == th(i) then
			e.z = (A.z0 + (i - 1) * A.dz + A.dz / 2) * S
			e.x = w.side * (A.x[i] + A.x[j]) / 2 * S
			e.top = math.max(A.top[i], A.top[j])
			e.len = (A.dz + 0.23) * S
			i = i + 2
		else
			e.z = (A.z0 + (i - 1) * A.dz) * S
			e.x = w.side * A.x[i] * S
			e.top = A.top[i]
			e.len = 0.23 * S
			i = i + 1
		end
		e.th = th(i - 1)
		e.hmax = e.top - WC.CoverBottom
		e.H = e.hmax * S
		e.p.Size = Vector3.new(e.th * S, e.H, e.len)
		e.w.C0 = CFrame.new(e.x, (e.top - e.hmax / 2) * S, e.z)
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Brick
		mesh.Parent = e.p
		e.mesh = mesh
		cols[#cols + 1] = e
	end
	local m = #cols
	for k, e in ipairs(cols) do
		e.mid = math.abs(k - (m + 1) / 2) / (m / 2)
	end
	w.cover = cols
	return cols
end
function RAYC.W.sm(x)
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end
function RAYC.W.fold(c, w, idx, dt, sv)
	local WC = Config.Water
	local goal = (c.wheelWet and c.wheelWet[idx]) and 1 or 0
	if goal ~= (w.goalPrev or 0) then
		w.goalPrev = goal
		if idx == 1 then playSound(Config.SoundDial, 0.35, 0.7) end
	end
	local r = w.ret or 0
	if r == 0 and goal == 0 then return end
	local step = dt / WC.Time
	r = r + math.clamp(goal - r, -step, step)
	w.ret = r
	local sm = RAYC.W.sm
	local pFold = sm(r / 0.4)
	local pLift = sm((r - 0.15) / 0.4)
	local pc = math.clamp((r - 0.45) / 0.55, 0, 1)
	local sd = w.side
	local sh = CFrame.new(-sd * WC.Shift * S * pLift, WC.Lift * S * pLift, 0)
	w.kw.C0 = sh * w.base * CFrame.Angles(0, sv * (1 - pFold), 0) * CFrame.Angles(0, 0, sd * math.rad(90) * pFold)
	w.covT = (w.covT or 0) - dt
	if (pc > 0 or w.coverOn) and (w.covT <= 0 or pc <= 0 or pc >= 1) then
		w.covT = 1 / 30
		local cols = RAYC.W.cover(c, w)
		local recolor = pc > 0 and not w.coverOn
		w.coverOn = pc > 0
		for _, e in ipairs(cols) do
			local t = math.clamp(pc * 1.5 - e.mid * 0.5, 0, 1)
			t = t * t * (3 - 2 * t)
			t = math.floor(t * 10 + 0.5) / 10
			if e.tq ~= t or recolor then
				e.tq = t
				if recolor and c._body then e.p.Color = c._body end
				if t < 0.01 then
					e.p.Transparency = 1
				else
					e.p.Transparency = 0
					e.mesh.Scale = Vector3.new(1, t, 1)
					e.mesh.Offset = Vector3.new(0, e.H * (1 - t) / 2, 0)
				end
			end
		end
	end
end
function RAYC.W.wave(x, z, t, a)
	return a * (math.sin(x * 0.33 + t * 1.7) + 0.6 * math.sin(z * 0.27 - t * 1.3 + x * 0.11))
end
RAYC.W.TEX = {}
RAYC.W.TEXN = 96
function RAYC.W.hash(i, j, k)
	local s = math.sin(i * 127.1 + j * 311.7 + k * 74.7) * 43758.5453
	return s - math.floor(s)
end
function RAYC.W.ss(a, b, x)
	local t = math.clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end
RAYC.W.TEXF = {
	foam = function(u, v, r)
		local n = math.noise(u * 2.6 + 7.3, v * 2.6 + 1.9, 0.5) * 0.6 + math.noise(u * 5.5 + 3.1, v * 5.5 + 8.2, 2.5) * 0.3 + math.noise(u * 11 + 1.7, v * 11 + 5.9, 4.1) * 0.12
		local a = RAYC.W.ss(0, 0.55, (1 - r) + n * 0.55 - 0.12) * RAYC.W.ss(1, 0.7, r) * 0.92
		return a, 0.88 + 0.12 * n
	end,
	mist = function(u, v, r)
		local n = math.noise(u * 1.6 + 4.2, v * 1.6 + 9.1, 3.3) * 0.6 + math.noise(u * 3.2 + 1.3, v * 3.2 + 6.4, 7.7) * 0.3
		return RAYC.W.ss(0, 0.9, (1 - r) + n * 0.5) * RAYC.W.ss(1, 0.5, r) * 0.55, 0.97
	end,
	ripple = function(u, v, r)
		local ring = math.exp(-(((r - 0.72) / 0.09) ^ 2))
		local ring2 = math.exp(-(((r - 0.5) / 0.05) ^ 2)) * 0.45
		return (ring + ring2) * RAYC.W.ss(1, 0.88, r), 1
	end,
	spray = function(u, v, r)
		local best = 0
		local gx, gy = u * 4.5, v * 4.5
		local ci, cj = math.floor(gx), math.floor(gy)
		for di = -1, 1 do
			for dj = -1, 1 do
				local i, j = ci + di, cj + dj
				local px = i + 0.2 + RAYC.W.hash(i, j, 1) * 0.6
				local py = j + 0.2 + RAYC.W.hash(i, j, 2) * 0.6
				local rad = 0.12 + RAYC.W.hash(i, j, 3) * 0.2
				local d = math.sqrt((gx - px) ^ 2 + (gy - py) ^ 2)
				local val = RAYC.W.ss(rad, rad * 0.45, d)
				if val > best then best = val end
			end
		end
		local hz = RAYC.W.ss(1, 0.2, r) * 0.18
		return math.max(best * RAYC.W.ss(1, 0.6, r), hz), 1
	end,
	drop = function(u, v, r)
		local R = 0.78
		local body = RAYC.W.ss(R, R - 0.08, r)
		local rim = RAYC.W.ss(0.35, R, r)
		local sx, sy = u + 0.28, v + 0.3
		local spec = RAYC.W.ss(0.26, 0, math.sqrt(sx * sx + sy * sy))
		return math.clamp(body * (0.4 + 0.5 * rim + 0.6 * spec), 0, 1), 0.82 + 0.18 * spec
	end,
	burst = function(u, v, r)
		local th = math.atan2(v, u)
		local sp = 0.5 + 0.5 * math.sin(th * 7 + math.noise(u * 2 + 3.3, v * 2 + 1.1, 9.1) * 4)
		local sp2 = 0.5 + 0.5 * math.sin(th * 13 + 1.7 + math.noise(u * 3 + 6.1, v * 3 + 2.7, 5.3) * 5)
		local reach = 0.32 + 0.6 * sp ^ 1.6 * (0.6 + 0.4 * sp2)
		local n = math.noise(u * 6 + 2.2, v * 6 + 4.4, 1.3)
		local a = RAYC.W.ss(reach, reach * 0.5, r) * (0.85 + 0.4 * n)
		return math.clamp(a, 0, 1), 0.9 + 0.1 * n
	end,
}
function RAYC.W.texMake(kind)
	local fn = RAYC.W.TEXF[kind]
	if not fn then return nil end
	local N = RAYC.W.TEXN
	local ok, ei = pcall(function()
		return game:GetService("AssetService"):CreateEditableImage({ Size = Vector2.new(N, N) })
	end)
	if not ok or not ei then return nil end
	local buf = buffer.create(N * N * 4)
	local o = 0
	for y = 0, N - 1 do
		for x = 0, N - 1 do
			local u = (x + 0.5) / N * 2 - 1
			local v = (y + 0.5) / N * 2 - 1
			local a, b = fn(u, v, math.sqrt(u * u + v * v))
			local c8 = math.floor(math.clamp(b, 0, 1) * 255 + 0.5)
			buffer.writeu8(buf, o, c8)
			buffer.writeu8(buf, o + 1, c8)
			buffer.writeu8(buf, o + 2, c8)
			buffer.writeu8(buf, o + 3, math.floor(math.clamp(a, 0, 1) * 255 + 0.5))
			o = o + 4
		end
	end
	local wrote = pcall(function() ei:WritePixelsBuffer(Vector2.zero, Vector2.new(N, N), buf) end)
	if not wrote then
		local ok2 = pcall(function()
			local t = table.create(N * N * 4)
			for i = 0, N * N * 4 - 1 do t[i + 1] = buffer.readu8(buf, i) / 255 end
			ei:WritePixels(Vector2.zero, Vector2.new(N, N), t)
		end)
		if not ok2 then
			pcall(function() ei:Destroy() end)
			return nil
		end
	end
	return ei
end
function RAYC.W.texProc(pe, kind)
	if not kind then return false end
	local T = RAYC.W.TEX
	if T[kind] == nil then
		local okT, r = pcall(RAYC.W.texMake, kind)
		T[kind] = okT and r or false
	end
	local ei = T[kind]
	if not ei then return false end
	return (pcall(function() pe.TextureContent = Content.fromObject(ei) end))
end
function RAYC.W.fxBuild(c)
	local F = { all = {} }
	local g = workspace.Gravity
	local function add(x, z, rot, dir, cfg)
		local m = RAYC.W.mk(c, "Part")
		m.p.Name = "WaterFx"
		local e = Instance.new("ParticleEmitter")
		e.Texture = cfg.tex or "rbxasset://textures/particles/smoke_main.dds"
		if cfg.orient then e.Orientation = cfg.orient end
		e.Rate = 0
		e.EmissionDirection = dir
		e.Lifetime = cfg.life
		e.Speed = cfg.speed
		e.SpreadAngle = cfg.spread
		e.Drag = cfg.drag or 0
		e.Acceleration = cfg.acc or Vector3.zero
		e.Rotation = NumberRange.new(0, 360)
		e.RotSpeed = NumberRange.new(-30, 30)
		e.LightInfluence = 0.5
		e.Color = ColorSequence.new(Color3.fromRGB(240, 248, 255))
		e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, cfg.t0), NumberSequenceKeypoint.new(1, 1) })
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, cfg.s0 * S), NumberSequenceKeypoint.new(1, cfg.s1 * S) })
		e.Parent = m.p
		local o = { w = m.w, pe = e, x = x, z = z, rot = rot, ek = cfg.ek }
		F.all[#F.all + 1] = o
		return o
	end
	local bow = { life = NumberRange.new(1.2, 2.0), speed = NumberRange.new(5, 10), spread = Vector2.new(20, 20), drag = 1.6, t0 = 0.4, s0 = 0.5, s1 = 2.4, tex = "rbxassetid://78412385236447", ek = "foam" }
	local stern = { life = NumberRange.new(1.6, 2.6), speed = NumberRange.new(3, 6), spread = Vector2.new(12, 12), drag = 1.2, t0 = 0.5, s0 = 0.9, s1 = 3.6, tex = "rbxassetid://78412385236447", ek = "foam" }
		local mist = { life = NumberRange.new(1.2, 2), speed = NumberRange.new(2, 5), spread = Vector2.new(25, 25), drag = 1, t0 = 0.7, s0 = 1.2, s1 = 4.5, tex = "rbxassetid://94828464667334", ek = "mist" }
		local rip = { life = NumberRange.new(0.9, 1.4), speed = NumberRange.new(0.5, 0.5), spread = Vector2.new(0, 0), t0 = 0.3, s0 = 2, s1 = 16, tex = "rbxassetid://79584576349303", ek = "ripple", orient = Enum.ParticleOrientation.VelocityPerpendicular }
	local tail = { life = NumberRange.new(0.6, 1.0), speed = NumberRange.new(22, 34), spread = Vector2.new(14, 14), acc = Vector3.new(0, -g * 0.7, 0), t0 = 0.1, s0 = 0.7, s1 = 1.9, tex = "rbxassetid://92308089132693", ek = "spray" }
	local spl = { life = NumberRange.new(0.7, 1.2), speed = NumberRange.new(18, 32), spread = Vector2.new(60, 60), acc = Vector3.new(0, -g * 0.8, 0), t0 = 0.1, s0 = 0.8, s1 = 2.2, tex = "rbxassetid://86404614759677", ek = "burst" }
	local tilt = CFrame.Angles(math.rad(50), 0, 0)
	F.bow = { add(-3.4, -6.2, CFrame.identity, Enum.NormalId.Left, bow), add(3.4, -6.2, CFrame.identity, Enum.NormalId.Right, bow) }
	F.stern = { add(-2.4, 8.4, CFrame.identity, Enum.NormalId.Back, stern), add(2.4, 8.4, CFrame.identity, Enum.NormalId.Back, stern) }
	F.tail = { add(-1.7, 10.5, tilt, Enum.NormalId.Top, tail), add(1.7, 10.5, tilt, Enum.NormalId.Top, tail) }
	F.splash = add(0, -1, CFrame.identity, Enum.NormalId.Top, spl)
	F.mist = { add(-2.4, 8.4, CFrame.identity, Enum.NormalId.Back, mist), add(2.4, 8.4, CFrame.identity, Enum.NormalId.Back, mist) }
	F.ripple = add(0, 0, CFrame.identity, Enum.NormalId.Top, rip)
	local dr = { life = NumberRange.new(0.5, 0.9), speed = NumberRange.new(0.3, 1.5), spread = Vector2.new(35, 35), acc = Vector3.new(0, -g * 0.5, 0), t0 = 0.25, s0 = 0.14, s1 = 0.1, tex = "rbxassetid://111383448207291", ek = "drop" }
	F.drip = {}
	for _, p in ipairs({ { -3.5, -4 }, { 3.5, -4 }, { -3.5, 6 }, { 3.5, 6 } }) do
		local o = add(p[1], p[2], CFrame.identity, Enum.NormalId.Bottom, dr)
		o.fy = 1.0
		o.pe.Color = ColorSequence.new(Color3.fromRGB(200, 225, 255))
		F.drip[#F.drip + 1] = o
	end
	task.spawn(function()
		local CP = game:GetService("ContentProvider")
		local smoke = "rbxasset://textures/particles/smoke_main.dds"
		local byUrl = {}
		local kinds = {}
		for _, o in ipairs(F.all) do
			local u = o.pe.Texture
			if u ~= smoke then
				byUrl[u] = byUrl[u] or {}
				table.insert(byUrl[u], o.pe)
				kinds[u] = o.ek
			end
		end
		for url, pes in pairs(byUrl) do
			task.spawn(function()
				for attempt = 1, 3 do
					pcall(function() CP:PreloadAsync({ pes[1] }) end)
					local okS, st = pcall(function() return CP:GetAssetFetchStatus(url) end)
					if not okS or st ~= Enum.AssetFetchStatus.Failure then return end
					task.wait(attempt * 3)
					for _, pe in ipairs(pes) do
						if pe.Parent then
							pe.Texture = ""
							pe.Texture = url
						end
					end
				end
				warn("[WaterFx] textura falhou: " .. tostring(url))
				for _, pe in ipairs(pes) do
					if pe.Parent then
						pe.Texture = smoke
						RAYC.W.texProc(pe, kinds[url])
					end
				end
			end)
		end
	end)
	return F
end
function RAYC.W.rate(o, r)
	r = math.floor(r * 2 + 0.5) / 2
	if o.r ~= r then
		o.r = r
		o.pe.Rate = r
	end
end
function RAYC.W.fx(c, dt, was, hv)
	-- VFX de particulas do modo agua removidas (proa, popa, jato, respingo, nevoa, ondas, gotas)
	local on = c.waterOn
	local lt = on and 1 or 0
	c.wLamp = (c.wLamp or 0) + (lt - (c.wLamp or 0)) * (1 - math.exp(-3 * dt))
	local la = c.wLamp
	if math.abs(la - (c.wLampA or 0)) > 0.01 then
		c.wLampA = la
		local cb = Color3.fromRGB(165, 215, 255)
		for _, l in ipairs(c.lampList) do
			local L = l.light
			if L and L.Parent then
				l.b0 = l.b0 or L.Brightness
				l.c0 = l.c0 or L.Color
				L.Brightness = l.b0 * (1 + 0.9 * la)
				L.Color = l.c0:Lerp(cb, la)
			end
		end
	end
end
function RAYC.W.step(c, dt)
	local W = RAYC.W
	if W.enabled and c.wheels and (c.coverN or 0) < 4 then
		c.coverN = (c.coverN or 0) + 1
		local w0 = c.wheels[c.coverN]
		if w0 then RAYC.W.cover(c, w0) end
	end
	W.t = W.t - dt
	if W.t <= 0 then
		W.t = 0.12
		W.lt = (W.lt or 0) - 0.12
		if W.lt <= 0 then
			W.lt = 4
			if #W.extra > 300 then W.extra = {} end
			local nl = table.clone(rp.FilterDescendantsInstances)
			for _, x in ipairs(W.extra) do nl[#nl + 1] = x end
			W.list = nl
			W.dirty = true
		end
		c.waterSurf = W.enabled and W.probe(c, c.pos) or nil
		c.wheelWet = c.wheelWet or {}
		c.wheelDry = c.wheelDry or {}
		local cfY = CFrame.new(c.pos) * CFrame.Angles(0, c.yaw, 0)
		for i = 1, 4 do
			local off = c.wheelOff and c.wheelOff[i]
			local wyi = W.enabled and off and W.probe(c, cfY:PointToWorldSpace(off)) or nil
			c.wheelWY = c.wheelWY or {}
			if wyi then
				c.wheelWet[i] = true
				c.wheelDry[i] = 0
				c.wheelWY[i] = wyi
			else
				c.wheelDry[i] = (c.wheelDry[i] or 0) + 0.12
				if c.wheelDry[i] > 0.1 or not W.enabled then c.wheelWet[i] = false end
				if not c.wheelWet[i] then c.wheelWY[i] = nil end
			end
		end
	end
	local rm = 0
	if c.wheels then
		for i = 1, 4 do
			local wi = c.wheels[i]
			if wi and wi.ret and wi.ret > rm then rm = wi.ret end
		end
	end
	c.wRet = rm
	local wy = c.waterSurf
	local was = c.waterOn
	if W.enabled and wy then
		local h = c.pos.Y - wy
		if c.waterOn then
			c.waterOn = h < 7 * S
		else
			c.waterOn = h < 3 * S
		end
	else
		c.waterOn = false
	end
	local hv = Vector3.new(c.vel.X, 0, c.vel.Z).Magnitude
	local pt = c.waterOn and math.clamp((hv - 28) / 80, 0, 1) or 0
	c.plane = (c.plane or 0) + (pt - (c.plane or 0)) * (1 - math.exp(-2.5 * dt))
	pcall(RAYC.W.fx, c, dt, was, hv)
end
-- ===== CHAMAR O CARRO (piloto automático: rota limpa) =====
function AUTO.dirOf(y)
	return Vector3.new(-math.sin(y), 0, -math.cos(y))
end
function AUTO.angDiff(a, b)
	local d = (b - a) % (2 * math.pi)
	if d > math.pi then d = d - 2 * math.pi end
	return d
end
function AUTO.say(txt)
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", { Title = "Charger", Text = txt, Duration = 3 })
	end)
end
function AUTO.smoke(c, on)
	if AUTO.smokeFn then pcall(AUTO.smokeFn, c, on) end
end
function AUTO.cancel(c, silent)
	local a = c and c.auto
	if not a then return end
	c.auto = nil
	c.smokeMul = nil
	AUTO.smoke(c, false)
	if not silent then c.parkPending = true end
end
-- Varre o chão numa direção. Sem wantEnd: devolve (distância do 1º problema, tipo).
-- Com wantEnd: devolve (badD, tipo, altura do obstáculo, onde o chão volta, altura desse chão).
function AUTO.scan(c, dir, len, wantEnd, coarse)
	local step = (coarse and 10 or 5) * S
	local tall = 0
	local o = c.pos
	local lastGood = o.Y
	local upO, dnO = 30 * S, 60 * S
	local badD, kind, rise, endD, landY = nil, nil, 0, nil, nil
	local prevX, prevZ = o.X, o.Z
	for i = 1, math.ceil(len / step) do
		local d = i * step
		local x, z = o.X + dir.X * d, o.Z + dir.Z * d
		local g = workspace:Raycast(Vector3.new(x, lastGood + upO, z), Vector3.new(0, -(upO + dnO), 0), rp)
		local gy = g and g.Position.Y
		local isBad, k = false, nil
		if g then
			if badD and g.Normal.Y >= 0.45 and gy <= lastGood + 3 * S and gy >= lastGood - 25 * S then
				isBad = false
			elseif g.Normal.Y < 0.45 then
				isBad, k = true, (gy > lastGood) and "rise" or "hole"
			elseif gy - lastGood > step * 0.85 + 1.5 then
				isBad, k = true, "rise"
			elseif lastGood - gy > step * 1.3 + 3 then
				isBad, k = true, "hole"
			end
		else
			isBad = true
			tall = tall + 1
			local t = (tall <= 2) and workspace:Raycast(Vector3.new(x, lastGood + 400, z), Vector3.new(0, -(400 + dnO), 0), rp) or nil
			if t and t.Position.Y > lastGood + upO then
				k, gy = "rise", t.Position.Y
			else
				k = "hole"
			end
		end
		if wantEnd and not isBad then
			for _, hh in ipairs(RAYC.HS) do
				local w = RAYC.wallHit(Vector3.new(prevX, lastGood + hh, prevZ), dir * step)
				if w then
					isBad, k = true, "rise"
					local t = workspace:Raycast(w.Position + dir * 1.5 + Vector3.new(0, 300, 0), Vector3.new(0, -(300 + dnO), 0), rp)
					gy = t and t.Position.Y or (lastGood + hh * 2)
					break
				end
			end
		end
		if not badD then
			if isBad then
				badD, kind = d, k
				if k == "rise" and gy then rise = math.max(gy - lastGood, 0) end
				if not wantEnd then break end
			else
				lastGood = gy
			end
		elseif isBad then
			if k == "rise" and gy then rise = math.max(rise, gy - lastGood) end
		else
			endD, landY = d, gy
			break
		end
		prevX, prevZ = x, z
	end
	if not wantEnd then
		local lim = badD or len
		local wd = RAYC.sweep(Vector3.new(o.X, o.Y, o.Z), dir, lim, coarse)
		if wd < lim then badD, kind = wd, "wall" end
		return badD, kind
	end
	return badD, kind, rise, endD, landY
end
function AUTO.onStuck(c, a, yawT, T)
	AUTO.say("O Charger n\u{E3}o achou caminho até voc\u{EA}")
	AUTO.cancel(c)
end
-- Calcula a rota limpa: segue reto se der, senão procura o menor desvio livre.
function AUTO.plan(c, a, yawT, dist, T)
	local Cl = Config.Call
	local look = math.min(Cl.Look * S, math.max(dist - 4 * S, 10))
	local badD, kind0 = AUTO.scan(c, AUTO.dirOf(yawT), look)
	local needD = 28 * S + math.abs(c.vF or 0) * 0.5
	if not badD or badD > needD then
		a.yaw, a.side = yawT, 0
		return
	end
	local bestA, bestS, bestCost
	local full = Cl.Look * S
	for _, deg in ipairs({ 15, 35, 60, 90, 130, 160 }) do
		if bestCost and bestCost <= deg then break end
		for _, sg in ipairs({ 1, -1 }) do
			local ang = math.rad(deg) * sg
			local bd = AUTO.scan(c, AUTO.dirOf(yawT + ang), full, nil, true)
			if not bd then
				local cost = deg + ((a.side ~= 0 and sg ~= a.side) and 45 or 0)
				if not bestCost or cost < bestCost then bestCost, bestA, bestS = cost, ang, sg end
			end
		end
	end
	if bestA and math.abs(math.deg(bestA)) <= Cl.DetourMax then
		a.yaw, a.side = yawT + bestA, bestS
		return
	end
	if bestA then
		a.yaw, a.side = yawT + bestA, bestS
	else
		a.yaw = yawT
	end
end
function AUTO.start(c)
	local now = os.clock()
	c.auto = { t0 = now, phase = "drive", lastPlan = 0, side = 0, ramps = 0, grace = now + 1.6, slowT = 0, yaw = c.yaw }
	c.mode, c.engineOn, c.parkPending, c.ign = "D", true, false, nil
	c.notch, c.notchT = 0, 0
	c.lamps = true
	c.rpm = math.max(c.rpm or 0, Config.Ignition.KickRpm)
	c.kickT = now
	c.shakeA = Config.Ignition.KickShake
	playSound(Config.SoundStart, 0.9)
	AUTO.say("Chamando o Charger...")
end
-- Chamado pela chave. Devolve true se tratou o clique (chamou ou parou o carro).
function AUTO.tryCall(holding)
	local Cl = Config.Call
	local c = car
	if not (Cl and Cl.Enabled and holding and c) then return false end
	if c.driver or c.cine or c.boardFrom or c.exiting then return false end
	if c.auto then
		AUTO.cancel(c)
		AUTO.say("Charger parado")
		return true
	end
	local ch, hum, rpart = charParts()
	if not rpart then return false end
	local dx, dz = c.pos.X - rpart.Position.X, c.pos.Z - rpart.Position.Z
	if math.sqrt(dx * dx + dz * dz) < Cl.MinDist * S then return false end
	if Config.Damage.Enabled and (c.dmg or 0) >= Config.Damage.DeadAt then
		playSound(Config.SoundStartFail, 0.9)
		AUTO.say("O motor do Charger est\u{E1} destru\u{ED}do")
		return true
	end
	AUTO.start(c)
	return true
end
-- Roda todo frame dentro do stepCar. Devolve (acelerador, freio, volante).
function AUTO.update(c, dt)
	local a = c.auto
	local Cl = Config.Call
	local now = os.clock()
	local ch, hum, rpart = charParts()
	if not rpart then
		AUTO.cancel(c)
		return 0, 1, 0
	end
	if now - a.t0 > Cl.GiveUp then
		AUTO.cancel(c)
		AUTO.say("O Charger desistiu de chegar até voc\u{EA}")
		return 0, 1, 0
	end
	local T = rpart.Position
	local dx, dz = T.X - c.pos.X, T.Z - c.pos.Z
	local dist = math.sqrt(dx * dx + dz * dz)
	local yawT = math.atan2(-dx, -dz)
	local yaw = c.yaw
	local fwd = AUTO.dirOf(yaw)
	local right = Vector3.new(-fwd.Z, 0, fwd.X)
	local vF = c.vF or 0
	local ph = a.phase
	local function steerTo(d, gain)
		local e = math.atan2(d:Dot(right), d:Dot(fwd))
		return math.clamp(e * (gain or 1.8), -1, 1), e
	end

	if ph == "arrive" then
		if c.mode == "P" then
			c.auto = nil
			c.smokeMul = nil
			AUTO.smoke(c, false)
			return 0, 0, 0
		end
		c.parkPending = true
		return 0, 0, 0
	end

	-- ph == "drive": rota limpa até o jogador
	if dist < Cl.StopDist * S then
		a.phase = "arrive"
		c.parkPending = true
		return 0, 0, 0
	end
	c.mode = "D"
	if now - a.lastPlan > ((a.side == 0) and 0.5 or 0.4) then
		a.lastPlan = now
		AUTO.plan(c, a, yawT, dist, T)
		if a.phase ~= "drive" then return 0, 1, 0 end
	end
	local st, e = steerTo(AUTO.dirOf(a.yaw or yawT))
	local vDes = Cl.Cruise
	vDes = math.min(vDes, math.sqrt(2 * 55 * math.max(dist - Cl.StopDist * S, 0)) + 8)
	vDes = vDes * (1 - 0.75 * math.min(math.abs(e), 1))
	vDes = math.max(vDes, 12)
	if now > a.grace and vF < 5 then a.slowT = a.slowT + dt else a.slowT = 0 end
	if a.slowT > 1.6 then
		a.slowT = 0
		AUTO.onStuck(c, a, yawT, T)
		if not c.auto or a.phase ~= "drive" then return 0, 1, 0 end
	end
	local thr, br = 0, 0
	if vF < vDes then
		thr = 1
	elseif vF > vDes + 10 then
		br = math.clamp((vF - vDes - 10) / 40, 0.3, 1)
	end
	return thr, br, st
end
-- ===== fim: CHAMAR O CARRO =====
local function stepCar(c, dt)
	ignStep(c, dt)
	pcall(Config.Damage.vitalStep, c, dt)
	RAYC.W.step(c, dt)
	local g = workspace.Gravity
	local driving = c.driver and not c.boardFrom and not c.exiting
	local throttle, brakePed, steerIn = 0, 0, 0
	local autoOn = false
	if driving then
		if c.auto then pcall(AUTO.cancel, c, true) end
		local mv = getMove()
		if Config.Perf and Config.Perf.Debug and os.clock() - (c._dbgT or 0) > 1 then
			c._dbgT = os.clock()
			print(string.format("[CHARGER-DBG] motor=%s marcha=%s freio=%s mv=(%.2f,%.2f) vF=%.1f cine=%s chao=%s dano=%s ign=%s",
				tostring(c.engineOn), tostring(c.mode), tostring(c.notch), mv.X, mv.Z, c.vF or 0, tostring(c.cine ~= nil), tostring(c.grounded), tostring(c.dmg), tostring(c.ign ~= nil)))
		end
		throttle = c.engineOn and math.clamp(-mv.Z, 0, 1) or 0
		brakePed = math.clamp(mv.Z, 0, 1)
		steerIn = math.clamp(mv.X, -1, 1)
	elseif c.auto then
		if c.driver then
			pcall(AUTO.cancel, c)
		else
			local okA, t1, b1, s1 = pcall(AUTO.update, c, dt)
			if okA then
				if c.auto then
					autoOn = true
					throttle, brakePed, steerIn = t1, b1, s1
				end
			else
				warn("[Charger] auto:", t1)
				pcall(AUTO.cancel, c)
			end
		end
	end
	c.throttle = throttle
	c.brakePed = brakePed
	local want = (driving and (held.brake or held.brakeUi)) and 3 or 0
	if c.parkPending then want = 3 end
	if want > c.notch then
		c.notchT = c.notchT - dt
		if c.notchT <= 0 then
			c.notch = c.notch + 1
			c.notchT = 0.14
			playSound(Config.SoundDial, 0.5)
		end
	else
		c.notch = want
		c.notchT = 0
	end
	local mode = c.mode
	local yaw = c.yaw
	local fwd = Vector3.new(-math.sin(yaw), 0, -math.cos(yaw))
	local right = Vector3.new(math.cos(yaw), 0, -math.sin(yaw))
	local vel = c.vel
	local vF, vR = vel:Dot(fwd), vel:Dot(right)
	local grounded = c.grounded
	local yawRate = 0
	local maxD = R(34)
	if mode == "P" and not c.parkPending then
		vel = Vector3.zero
		vF, vR = 0, 0
	else
		local gU, accM = gear, 1
		if autoOn then
			gU = 5
			local need = math.abs(vF) * 1.3
			for gi = 1, 5 do
				if Config.TopSpeed * Config.GearTop[gi] >= need then gU = gi break end
			end
			accM = Config.Call.AccelMul or 1
		end
		local top = Config.TopSpeed * Config.GearTop[gU] * Config.Damage.speedMul(c) * (c.vTop or 1)
		local gearAcc = Config.GearAccel[gU] * accM
		local acc = 0
		if grounded and not c.parkPending then
			if mode == "D" and throttle > 0 and brakePed == 0 then
				if vF < top then
					local r = math.max(vF, 0) / top
					acc = Config.Thrust * gearAcc * throttle * math.max(0, 1 - r * r)
				end
			elseif mode == "R" and throttle > 0 and brakePed == 0 then
				if vF > -Config.ReverseTop then
					local r = math.max(-vF, 0) / Config.ReverseTop
					acc = -Config.Thrust * 0.5 * throttle * math.max(0, 1 - r * r)
				end
			end
		end
		acc = acc * (c.vAcc or 1)
		local resist = 2.5 + 0.00015 * vF * vF
		if mode == "D" then
			if throttle == 0 then resist = resist + 6 end
			if vF > top * 1.03 then
				resist = resist + Config.EngineBrake * (1 + (vF - top) / math.max(top, 1) * 2)
			end
		elseif mode == "R" and throttle == 0 then
			resist = resist + 6
		end
		if not grounded then resist = 0.00015 * vF * vF end
		if c.waterOn then resist = resist + (5 + 0.0005 * vF * vF) * (1 - 0.6 * (c.plane or 0)) end
		local sgn = vF > 0 and 1 or -1
		local dec = math.min(resist * dt, math.abs(vF))
		vF = vF + acc * dt - sgn * dec
		if grounded then
			local n = c.up
			local gt = Vector3.new(0, -1, 0) + n * n.Y
			local sa = gt * (g * Config.RollK)
			local spd0 = math.sqrt(vF * vF + vR * vR)
			if not (spd0 < 2 and sa.Magnitude < 7) then
				local sf = sa:Dot(fwd)
				if throttle > 0 and brakePed == 0 and ((mode == "D" and sf < 0) or (mode == "R" and sf > 0)) then
					sf = sf * (1 - 0.92 * throttle)
				end
				vF = vF + sf * dt
				vR = vR + sa:Dot(right) * dt
			end
		end
		local bd = (c.notch > 0 and Config.BrakeNotch[c.notch] or 0) + brakePed * Config.BrakePedal
		if c.parkPending then bd = bd + 95 end
		if bd > 0 and grounded then
			local sp = math.sqrt(vF * vF + vR * vR)
			if sp > 0.001 then
				local k = math.max(0, sp - bd * dt) / sp
				vF, vR = vF * k, vR * k
			end
			if c.parkPending and sp < 2 then
				c.mode = "P"
				c.parkPending = false
				vF, vR = 0, 0
				playSound(Config.SoundDial, 0.8, 0.8)
			end
		end
		local k = math.clamp(math.abs(vF) / 170, 0, 1)
		maxD = R(34 + (6 - 34) * k) * (c.vSteer or 1)
		c.steer = c.steer + (steerIn - c.steer) * (1 - math.exp(-(steerIn == 0 and 10 or 6) * dt))
		if grounded then
			yawRate = -(vF / WHEELBASE) * math.tan(maxD * c.steer)
			local capMul = 1
			if c.notch > 0 then
				yawRate = yawRate * Config.DriftTurn[c.notch]
				capMul = Config.DriftTurn[c.notch]
			end
			local cap = Config.MaxLatAccel * capMul / math.max(math.abs(vF), 1)
			yawRate = math.clamp(yawRate, -cap, cap)
			yawRate = yawRate + (c.vPull or 0) * math.clamp(math.abs(vF) / 90, 0, 1) * (vF >= 0 and 1 or -1)
		end
		local vw = fwd * vF + right * vR
		yaw = yaw + yawRate * dt
		local fwd2 = Vector3.new(-math.sin(yaw), 0, -math.cos(yaw))
		local right2 = Vector3.new(math.cos(yaw), 0, -math.sin(yaw))
		vF, vR = vw:Dot(fwd2), vw:Dot(right2)
		local grip = (c.notch > 0) and Config.DriftGrip[c.notch] or Config.Grip
		grip = grip * (c.vGrip or 1)
		if c.waterOn then grip = grip * 0.35 end
		if grounded then vR = vR * math.exp(-grip * dt) end
		fwd, right = fwd2, right2
		vel = fwd * vF + right * vR
	end
	local spd = vel.Magnitude
	if spd > 0.5 then
		local dir = vel.Unit
		local lat = Vector3.new(-dir.Z, 0, dir.X)
		local reach = 1.0 + spd * dt * 1.5 + 0.6
		local upR = c.grounded and c.up or Vector3.yAxis
		local tdir = dir - upR * dir:Dot(upR)
		tdir = tdir.Magnitude > 0.05 and tdir.Unit or dir
		for _, off in ipairs({ 0, 2.8 * S, -2.8 * S }) do
			local o = c.pos + upR * (1.9 * S) + tdir * (8.2 * S - 1.0) + lat * off
			local hit = workspace:Raycast(o, tdir * reach, rp)
			if hit and math.abs(hit.Normal.Y) < 0.35 and not climbable(c, hit) then
				local n = Vector3.new(hit.Normal.X, 0, hit.Normal.Z)
				if n.Magnitude > 0.01 then
					n = n.Unit
					c.scrapeT, c.scrapeP, c.scrapeN, c.scrapeM, c.scrapeS = os.clock(), hit.Position, n, hit.Material, spd
					local into = vel:Dot(n)
					if into < 0 then
						local dmgd = Config.Damage.hit(c, -into, hit.Position, n)
						vel = vel - n * into * 1.3
						if not dmgd and -into > 35 then playSound(Config.SoundLand, 0.8, 0.8) end
						vF, vR = vel:Dot(fwd), vel:Dot(right)
					end
				end
				break
			end
		end
	end
	local posN = c.pos + Vector3.new(vel.X * dt, 0, vel.Z * dt)
	do
		local hv = Vector3.new(vel.X, 0, vel.Z)
		local hs = hv.Magnitude
		if hs > 0.5 then
			local hd = hv / hs
			local upB = c.grounded and c.up or Vector3.yAxis
			local fB = Vector3.new(-math.sin(yaw), 0, -math.cos(yaw))
			fB = fB - upB * fB:Dot(upB)
			fB = fB.Magnitude > 0.05 and fB.Unit or Vector3.new(-math.sin(yaw), 0, -math.cos(yaw))
			local rB = fB:Cross(upB).Unit
			local uB = rB:Cross(fB)
			local cfB = CFrame.fromMatrix(c.pos + uB * (2.3 * S), rB, uB, -fB)
			local tB = hd - uB * hd:Dot(uB)
			tB = tB.Magnitude > 0.05 and tB.Unit or hd
			local hf = math.max(Vector3.new(tB.X, 0, tB.Z).Magnitude, 0.2)
			local okB, bc = pcall(workspace.Blockcast, workspace, cfB, Vector3.new(6.6 * S, 1.6 * S, 16 * S), tB * ((hs * dt + 0.6) / hf), rp)
			if okB and bc and math.abs(bc.Normal.Y) < 0.5 then
				local n = Vector3.new(bc.Normal.X, 0, bc.Normal.Z)
				if n.Magnitude > 0.01 then
					n = n.Unit
					c.scrapeT, c.scrapeP, c.scrapeN, c.scrapeM, c.scrapeS = os.clock(), bc.Position, n, bc.Material, hs
					local into = vel:Dot(n)
					local d0 = hs * dt
					local allowed = math.min(d0, math.max(bc.Distance - 0.3, 0) * hf)
					if into < 0 then
						Config.Damage.hit(c, -into, bc.Position, n)
						vel = vel - n * into
						vF, vR = vel:Dot(fwd), vel:Dot(right)
					end
					posN = c.pos + hd * allowed + Vector3.new(vel.X, 0, vel.Z) * dt * (1 - allowed / math.max(d0, 1e-4))
					if bc.Distance < 0.05 then posN = posN + n * 0.3 end
				end
			end
		end
	end
	if c.waterOn and not c.engineOn then
		local td = os.clock()
		posN = posN + Vector3.new(math.sin(td * 0.21 + 1), 0, math.cos(td * 0.17)) * 1.6 * dt
		yaw = yaw + math.sin(td * 0.13) * 0.05 * dt
	end
	local cfY = CFrame.new(posN) * CFrame.Angles(0, yaw, 0)
	local hits, pts = {}, {}
	for i = 1, 4 do
		local wp = cfY:PointToWorldSpace(c.wheelOff[i])
		local res = groundRay(Vector3.new(wp.X, c.pos.Y, wp.Z), tiltOf(c))
		if res then
			hits[i] = res.Position
			c.hitMat = c.hitMat or {}
			c.hitMat[i] = res.Material
			pts[#pts + 1] = res.Position
		end
	end
	c.hits = hits
	local targetY, nrm = nil, nil
	if #pts >= 1 then
		local sum = 0
		for _, p in ipairs(pts) do sum = sum + p.Y end
		targetY = sum / #pts
		if #pts == 4 then
			nrm = (hits[2] - hits[3]):Cross(hits[1] - hits[4])
		elseif #pts == 3 then
			nrm = (pts[2] - pts[1]):Cross(pts[3] - pts[1])
		end
		if nrm and nrm.Magnitude > 1e-4 then
			nrm = nrm.Unit
			if nrm.Y < 0 then nrm = -nrm end
			if nrm.Y < 0.3 then nrm = nil end
		else
			nrm = nil
		end
	end
	if c.waterOn and c.waterSurf then
		local tt = os.clock()
		local pl = c.plane or 0
		local amp = (0.07 + 0.05 * pl) * S * (c.engineOn and 1 or 1.8)
		local wv, hsum = {}, 0
		for i = 1, 4 do
			local wp = cfY:PointToWorldSpace(c.wheelOff[i])
			local h = ((c.wheelWY and c.wheelWY[i]) or c.waterSurf) + RAYC.W.wave(wp.X, wp.Z, tt, amp)
			wv[i] = Vector3.new(wp.X, h, wp.Z)
			hsum = hsum + h
		end
		targetY = hsum / 4 - Config.Water.Sink * S * (1 - Config.Water.PlaneLift * pl)
		local nW = (wv[2] - wv[3]):Cross(wv[1] - wv[4])
		if nW.Magnitude < 1e-4 then
			nW = Vector3.yAxis
		else
			nW = nW.Unit
			if nW.Y < 0 then nW = -nW end
		end
		local flW = Vector3.new(-math.sin(yaw), 0, -math.cos(yaw))
		local rvW = Vector3.new(math.cos(yaw), 0, -math.sin(yaw))
		local hsW = Vector3.new(vel.X, 0, vel.Z).Magnitude
		local accW = (vF - (c.wPrevVF or vF)) / math.max(dt, 1e-3)
		c.wPrevVF = vF
		c.wAcc = (c.wAcc or 0) + (accW - (c.wAcc or 0)) * (1 - math.exp(-4 * dt))
		local pit = (0.09 * math.sin(math.pi * math.clamp((hsW - 15) / 100, 0, 1)) + 0.03 * pl + math.clamp(c.wAcc * 0.0012, -0.1, 0.1)) * Config.Water.Tilt
		local rol = math.clamp(yawRate * math.abs(vF) * 0.0009, -0.3, 0.3) * Config.Water.Tilt
		nrm = (nW - flW * math.tan(pit) - rvW * math.tan(rol)).Unit
		c.hits = RAYC.W.empty
	end
	if targetY and not c.waterOn and (c.wRet or 0) > 0 then
		targetY = targetY - Config.Water.Drop * S * RAYC.W.sm(c.wRet)
	end
	if targetY and c.grounded and not c.waterOn then
		local nd = noseNeed(c, cfY, posN)
		if nd and nd > targetY then targetY = nd end
	end
	local hsp = Vector3.new(vel.X, 0, vel.Z).Magnitude
	if targetY and c.grounded then
		local maxUp = c.pos.Y + Config.StepUp * S + hsp * dt * 3
		if targetY > maxUp then targetY = maxUp end
	end
	local y = c.pos.Y
	local RJ = Config.RampJump
	local rjOn = RJ and RJ.Enabled
	local gA = g * ((rjOn and RJ.GravMul) or 1)
	if targetY then
		local allow = 0.4 * S + spd * dt * 0.35
		local launch
		if c.grounded then
			launch = y > targetY + allow
			if rjOn and not launch and (c.vyG or 0) > RJ.MinVy and (c.landT or 0) < 0.35 then
				local ballY = y + (c.vyG or 0) * dt - 0.5 * gA * dt * dt
				launch = ballY > targetY + RJ.Tol * S + spd * dt * 0.08
			end
		else
			launch = y > targetY + allow or (rjOn and c.vy > 0 and y > targetY)
		end
		if launch then
			if c.grounded then
				if rjOn then
					c.vy = math.clamp((c.vyG or 0) * RJ.Gain, -RJ.MaxVy, RJ.MaxVy)
					c.susV = c.susV + math.clamp((c.vyG or 0) * 0.05, 0, 9)
					c.rkPV = (c.rkPV or 0) + math.clamp((c.vyG or 0) * 0.0035, 0, 0.45)
				else
					c.vy = math.clamp(c.vyG or 0, -60, 80)
				end
				c.grounded = false
			end
			c.vy = c.vy - gA * dt
			y = y + c.vy * dt
			if y <= targetY then
				if c.vy < -18 then
					local RJ2 = Config.RampJump
					if RJ2 and RJ2.Enabled then
						local imp = -c.vy
						if nrm then
							imp = math.max(-(Vector3.new(vel.X, c.vy, vel.Z)):Dot(nrm), 0)
						end
						vel = vel * landImpact(c, imp, nrm, yaw)
					else
						if c.vy < -30 then playSound(Config.SoundLand, 0.6) end
						c.susV = c.susV + math.clamp(c.vy * 0.25, -25, 0)
					end
				end
				c.vy = 0
				c.vyG = 0
				y = targetY
				c.grounded = true
				c.landT = 0.5
			end
		else
			if not c.grounded then c.vyG = 0 end
			c.vyG = (c.vyG or 0) + (math.clamp((targetY - y) / dt, -400, 400) - (c.vyG or 0)) * (1 - math.exp(-18 * dt))
			y = y + (targetY - y) * (1 - math.exp(-(targetY > y and 80 or 30) * dt))
			c.vy = 0
			c.grounded = true
		end
		if nrm and c.grounded then
			c.up = c.up:Lerp(nrm, 1 - math.exp(-((c.landT or 0) > 0 and 18 or math.clamp(10 + hsp * 0.05, 10, 22)) * dt)).Unit
		end
		c.landT = math.max((c.landT or 0) - dt, 0)
	else
		c.grounded = false
		c.vy = c.vy - gA * dt
		y = y + c.vy * dt
	end
	if not c.grounded and c.vy <= 0 and not c.waterOn then
		local nd = noseNeed(c, cfY, posN)
		if nd and nd > y and nd - y < 4 * S then
			y = nd
			if c.vy < -18 and Config.RampJump and Config.RampJump.Enabled then
				vel = vel * landImpact(c, -c.vy, nil, yaw)
			else
				c.susV = c.susV - math.clamp(-c.vy * 0.2, 0, 30)
			end
			c.vy = 0
			c.vyG = 0
			c.grounded = true
			c.landT = 0.5
		end
	end
	do
		local fl = Vector3.new(-math.sin(yaw), 0, -math.cos(yaw))
		local rv = Vector3.new(math.cos(yaw), 0, -math.sin(yaw))
		local cu = c.up
		local cuY = math.max(cu.Y, 0.2)
		local curP = math.atan(-(cu.X * fl.X + cu.Z * fl.Z) / cuY)
		local curR = math.atan(-(cu.X * rv.X + cu.Z * rv.Z) / cuY)
		if c.grounded then
			local k = 1 - math.exp(-12 * dt)
			local d = math.max(dt, 1e-3)
			c.pRateG = (c.pRateG or 0) + (((curP - (c.prevP or curP)) / d) - (c.pRateG or 0)) * k
			c.rRateG = (c.rRateG or 0) + (((curR - (c.prevR or curR)) / d) - (c.rRateG or 0)) * k
			c.prevP, c.prevR = curP, curR
			c.airInit = false
			c.airT = 0
			c.aP, c.aR, c.aPV, c.aRV = nil, nil, nil, nil
		else
			if not c.airInit then
				c.airInit = true
				c.aP, c.aR = curP, curR
				c.aPV = math.clamp(c.pRateG or 0, -3, 3)
				c.aRV = math.clamp(c.rRateG or 0, -3, 3)
			end
			local vfa = vel:Dot(fl)
			local tp = math.atan2(c.vy, math.max(math.abs(vfa), 1)) * (vfa >= 0 and 1 or -1)
			tp = math.clamp(tp * math.clamp(math.abs(vfa) / 15, 0, 1), -1.1, 1.1)
			local tr = 0
			local RJa = Config.RampJump or {}
			c.airT = (c.airT or 0) + dt
			tp = tp - (RJa.NoseBias or 0.08) * math.min(c.airT / 1.2, 1)
			local gh = workspace:Raycast(Vector3.new(posN.X, y, posN.Z), Vector3.new(0, -(RJa.AlignDist or 14) * 1.6 * S, 0), rp)
			if gh and gh.Normal.Y > 0.3 then
				local h = y - gh.Position.Y
				local w = math.clamp(1 - h / ((RJa.AlignDist or 14) * S), 0, 1)
				w = w * w * (3 - 2 * w)
				local gn = gh.Normal
				local gnY = math.max(gn.Y, 0.2)
				local gP = math.atan(-(gn.X * fl.X + gn.Z * fl.Z) / gnY)
				local gR = math.atan(-(gn.X * rv.X + gn.Z * rv.Z) / gnY)
				tp = tp + (gP - tp) * w
				tr = gR * w
			end
			local K = RJa.AirK or 6
			local Cd = 2 * math.sqrt(K) * (RJa.AirDamp or 0.85)
			c.aPV = c.aPV + (K * (tp - c.aP) - Cd * c.aPV) * dt
			c.aRV = c.aRV + (K * (tr - c.aR) - Cd * c.aRV) * dt
			c.aP = math.clamp(c.aP + c.aPV * dt, -1.3, 1.3)
			c.aR = math.clamp(c.aR + c.aRV * dt, -1.0, 1.0)
			c.up = (Vector3.yAxis - fl * math.tan(c.aP) - rv * math.tan(c.aR)).Unit
		end
	end
	if y < workspace.FallenPartsDestroyHeight + 40 then
		posN = c.lastSafe or c.pos
		y = posN.Y + 3
		c.vy = 0
		vel = Vector3.zero
	end
	if c.grounded then
		c.safeT = (c.safeT or 0) + dt
		if c.safeT > 1 then c.safeT = 0; c.lastSafe = Vector3.new(posN.X, y, posN.Z) end
	end
	c.pos = Vector3.new(posN.X, y, posN.Z)
	c.yaw = yaw
	c.vel = vel
	c.vF = vel:Dot(Vector3.new(-math.sin(yaw), 0, -math.cos(yaw)))
	c.vR = vel:Dot(Vector3.new(math.cos(yaw), 0, -math.sin(yaw)))
	c.maxD = maxD
	c.yawRate = yawRate
	local accL = (c.vF - (c.prevVF or c.vF)) / math.max(dt, 1e-3)
	c.prevVF = c.vF
	c.accS = (c.accS or 0) + (accL - (c.accS or 0)) * (1 - math.exp(-6 * dt))
	local latA = c.vF * yawRate
	local tp = math.clamp(c.accS * 0.0006, -0.06, 0.06)
	local tr = math.clamp(-latA * 0.0005, -0.06, 0.06)
	local kk = 1 - math.exp(-8 * dt)
	c.leanP = c.leanP + (tp - c.leanP) * kk
	c.leanR = c.leanR + (tr - c.leanR) * kk
	do
		local sa = -110 * c.susY - 9 * c.susV
		if c.susY < -1.0 then sa = sa - (c.susY + 1.0) * 420 end
		c.susV = c.susV + sa * dt
		c.susY = c.susY + c.susV * dt
		if c.susY < -1.3 then
			c.susY = -1.3
			if c.susV < 0 then c.susV = -c.susV * 0.25 end
		elseif c.susY > 0.9 then
			c.susY = 0.9
			if c.susV > 0 then c.susV = 0 end
		end
		c.rkPV = (c.rkPV or 0) + (-60 * (c.rkP or 0) - 7.7 * (c.rkPV or 0)) * dt
		c.rkP = math.clamp((c.rkP or 0) + c.rkPV * dt, -0.6, 0.6)
		c.rkRV = (c.rkRV or 0) + (-70 * (c.rkR or 0) - 8 * (c.rkRV or 0)) * dt
		c.rkR = math.clamp((c.rkR or 0) + c.rkRV * dt, -0.5, 0.5)
		local lp = c.landPend
		if lp then
			lp.t = lp.t - dt
			if lp.t <= 0 then
				c.susV = c.susV - lp.sv
				c.rkPV = c.rkPV + lp.pv
				if lp.snd > 0 then cabinAttach(playSound(Config.SoundLand, lp.snd, 1.15)) end
				c.landPend = nil
			end
		end
	end
end
local function cabinStep(c, dt)
	local CB = Config.Cabin
	if not (CB and CB.Enabled) then return end
	local g, eq = cabinGet()
	if not g then return end
	local io = 0
	local cam = workspace.CurrentCamera
	if c.driver and cam and c.cf then
		local sp = (c.cf * SEAT_REL).Position
		local d = (cam.CFrame.Position - sp).Magnitude
		io = math.clamp(1 - (d - CB.CamNear * S) / ((CB.CamFar - CB.CamNear) * S), 0, 1)
		io = io * io * (3 - 2 * io)
	end
	local wp = c.winP or 0
	local da = math.clamp(math.abs(c.doorAng or 0) / math.rad(35), 0, 1)
	local op = math.clamp(wp * CB.Window + da * CB.Door, 0, 1)
	local target = io * (1 - op)
	local m0 = c.cabinM or 0
	local m = m0 + (target - m0) * (1 - math.exp(-6 * dt))
	c.cabinM = m
	g.Volume = 1 - (1 - CB.Vol) * m
	eq.HighGain = CB.HighGain * m
	eq.MidGain = CB.MidGain * m
	eq.LowGain = CB.LowGain * m
end
local function updateWheelFx(w, omega, heat)
	local k = math.clamp((omega - 14) / 18, 0, 1)
	local q = math.floor(k * 12 + 0.5) / 12
	if w.blurQ ~= q then
		w.blurQ = q
		for _, p in ipairs(w.spokes) do p.Transparency = q * 0.7 end
		w.blur.Transparency = 1 - q * 0.6
	end
	local hq = math.floor(heat * 10 + 0.5) / 10
	if w.heatQ ~= hq then
		w.heatQ = hq
		local col = Color3.fromRGB(88, 92, 100):Lerp(Color3.fromRGB(255, 96, 24), hq)
		for _, p in ipairs(w.discs) do p.Color = col end
		w.glow.Enabled = hq > 0.15
		w.glow.Brightness = hq * 2.2
	end
end
local EXTRA = {}
do
	local DUST = {
		[Enum.Material.Ground] = Color3.fromRGB(150, 125, 95),
		[Enum.Material.Sand] = Color3.fromRGB(222, 200, 150),
		[Enum.Material.Mud] = Color3.fromRGB(95, 72, 52),
		[Enum.Material.Grass] = Color3.fromRGB(135, 125, 90),
		[Enum.Material.LeafyGrass] = Color3.fromRGB(135, 125, 90),
		[Enum.Material.Slate] = Color3.fromRGB(150, 150, 150),
		[Enum.Material.Limestone] = Color3.fromRGB(205, 195, 175),
		[Enum.Material.Salt] = Color3.fromRGB(230, 225, 215),
		[Enum.Material.Pebble] = Color3.fromRGB(165, 155, 140),
		[Enum.Material.Rock] = Color3.fromRGB(150, 145, 140),
		[Enum.Material.Sandstone] = Color3.fromRGB(200, 165, 120),
		[Enum.Material.Basalt] = Color3.fromRGB(110, 108, 105),
		[Enum.Material.Snow] = Color3.fromRGB(240, 245, 250),
	}
	local function build(c)
		local fx = { dust = {}, spark = {}, part = {}, fire = {} }
		c.fx = fx
		for i = 3, 4 do
			local p = Instance.new("Part")
			p.Name = "FxEmit"
			p.Anchored = true
			p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
			p.CastShadow = false
			p.Transparency = 1
			p.Size = Vector3.new(0.2, 0.2, 0.2)
			p.Parent = c.model
			local d = Instance.new("ParticleEmitter")
			d.Texture = "rbxasset://textures/particles/smoke_main.dds"
			d.Rate = 0
			d.Enabled = false
			d.Lifetime = NumberRange.new(0.6, 1.3)
			d.Speed = NumberRange.new(2, 7)
			d.SpreadAngle = Vector2.new(35, 35)
			d.Acceleration = Vector3.new(0, 2, 0)
			d.Drag = 1.5
			d.Rotation = NumberRange.new(0, 360)
			d.RotSpeed = NumberRange.new(-60, 60)
			d.LightInfluence = 1
			d.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1) })
			d.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.8 * S), NumberSequenceKeypoint.new(1, 3.2 * S) })
			d.Parent = p
			local sp = Instance.new("ParticleEmitter")
			sp.Texture = "rbxasset://textures/particles/sparkles_main.dds"
			sp.Rate = 0
			sp.Enabled = false
			sp.Color = ColorSequence.new(Color3.fromRGB(255, 190, 80))
			sp.LightEmission = 1
			sp.LightInfluence = 0
			sp.Lifetime = NumberRange.new(0.2, 0.45)
			sp.Speed = NumberRange.new(14, 34)
			sp.SpreadAngle = Vector2.new(40, 40)
			sp.Acceleration = Vector3.new(0, -70, 0)
			sp.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.45 * S), NumberSequenceKeypoint.new(1, 0.05 * S) })
			sp.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
			sp.Parent = p
			fx.part[#fx.part + 1] = p
			fx.dust[#fx.dust + 1] = d
			fx.spark[#fx.spark + 1] = sp
		end
		for _, pe in ipairs(c.exh or {}) do
			local em = pe.Parent
			if em then
				local fe = Instance.new("ParticleEmitter")
				fe.Texture = "rbxasset://textures/particles/fire_main.dds"
				fe.Rate = 0
				fe.Enabled = false
				fe.EmissionDirection = Enum.NormalId.Back
				fe.Lifetime = NumberRange.new(0.08, 0.2)
				fe.Speed = NumberRange.new(14, 28)
				fe.SpreadAngle = Vector2.new(6, 6)
				fe.LightEmission = 1
				fe.LightInfluence = 0
				fe.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 240, 170)),
					ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 140, 30)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(190, 40, 10)),
				})
				fe.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) })
				fe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.7 * S), NumberSequenceKeypoint.new(1, 0.15 * S) })
				fe.Parent = em
				fx.fire[#fx.fire + 1] = fe
			end
		end
	end
	local function burstFire(c, n)
		for _, fe in ipairs(c.fx.fire) do fe:Emit(n) end
		playSound("rbxasset://sounds/impact_explosion_03.mp3", 0.22, 1.7)
	end
	function EXTRA.step(c, dt)
		if Config.LiteMode == "super" then return end
		local fx = c.fx
		if not fx then
			if not c.exh then return end
			build(c)
			fx = c.fx
		end
		local now = os.clock()
		local speed = math.abs(c.vF or 0)
		local up = c.up or Vector3.yAxis
		local slideSpark = c.grounded and speed > 65 and math.abs(c.vR or 0) > 22
		for k = 1, 2 do
			local i = k + 2
			local hit = c.hits and c.hits[i]
			local d, sp, p = fx.dust[k], fx.spark[k], fx.part[k]
			if hit and c.grounded then
				p.CFrame = CFrame.new(hit + up * 0.25)
				local col = DUST[c.hitMat and c.hitMat[i]]
				local rate = 0
				local spin = (c.throttle or 0) > 0.8 and speed > 3 and speed < 50
				if col and (speed > 10 or spin) then
					local base = math.clamp((speed - 10) * 0.6, 0, 40)
					if spin then base = math.max(base, 24) end
					if math.abs(c.vR or 0) > 10 or c.fxSlide == true then base = base * 1.6 end
					rate = math.floor(math.clamp(base, 0, 64) + 0.5)
					if d:GetAttribute("C") ~= col then
						d:SetAttribute("C", col)
						d.Color = ColorSequence.new(col)
					end
				end
				if d.Rate ~= rate then d.Rate = rate end
				d.Enabled = rate > 0
				local sr = slideSpark and 35 or 0
				if sp.Rate ~= sr then sp.Rate = sr end
				sp.Enabled = sr > 0
			else
				if d.Enabled then d.Enabled = false; d.Rate = 0 end
				if sp.Enabled then sp.Enabled = false; sp.Rate = 0 end
			end
		end
		if c.grounded then
			if (c._fxAir or 0) > 0.35 then
				for k = 1, 2 do
					local col = DUST[c.hitMat and c.hitMat[k + 2]]
					if col then
						fx.dust[k].Color = ColorSequence.new(col)
						fx.dust[k]:Emit(math.clamp(math.floor(c._fxAir * 24), 6, 22))
					else
						fx.spark[k]:Emit(14)
					end
				end
			end
			c._fxAir = 0
		else
			c._fxAir = (c._fxAir or 0) + dt
		end
		if c.engineOn and c.gearKick and c.gearDir == -1 and c._flK ~= c.gearKick then
			c._flK = c.gearKick
			if (c.rpm or 0) > 2500 and speed > 20 then
				burstFire(c, 9)
				task.delay(0.1, function() if c.fx then for _, fe in ipairs(c.fx.fire) do fe:Emit(6) end end end)
			end
		end
		local thr = c.throttle or 0
		local prev = c._thrP or 0
		c._thrP = thr
		if c.engineOn and prev > 0.7 and thr < 0.15 and speed > 40 and now - (c._flT or 0) > 1.2 then
			c._flT = now
			burstFire(c, 7)
		end
	end
end
do
	local SOFT = {
		[Enum.Material.Grass] = true, [Enum.Material.LeafyGrass] = true, [Enum.Material.Sand] = true,
		[Enum.Material.Mud] = true, [Enum.Material.Snow] = true, [Enum.Material.Ground] = true,
		[Enum.Material.Water] = true,
	}
	local function mk(c, name)
		local old = c.model:FindFirstChild(name)
		if old then old:Destroy() end
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
		p.CastShadow = false
		p.Transparency = 1
		p.Size = Vector3.new(0.2, 0.2, 0.2)
		p.CFrame = CFrame.new(0, -500, 0)
		p.Parent = c.model
		return p
	end
	local function build(c)
		local fx = { wp = {}, sw = {}, bu = {}, wetP = {} }
		c.fx2 = fx
		local sp = mk(c, "Fx2Scrape")
		local e = Instance.new("ParticleEmitter")
		e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		e.Rate = 0
		e.Enabled = false
		e.EmissionDirection = Enum.NormalId.Front
		e.Color = ColorSequence.new(Color3.fromRGB(255, 200, 90), Color3.fromRGB(255, 110, 30))
		e.LightEmission = 1
		e.LightInfluence = 0
		e.Lifetime = NumberRange.new(0.2, 0.45)
		e.Speed = NumberRange.new(10, 30)
		e.SpreadAngle = Vector2.new(28, 28)
		e.Acceleration = Vector3.new(0, -70, 0)
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35 * S), NumberSequenceKeypoint.new(1, 0.03 * S) })
		e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
		e.Parent = sp
		fx.scrapeP, fx.scrapeE = sp, e
		for i = 1, 4 do
			local p = mk(c, "Fx2Water" .. i)
			local w = Instance.new("ParticleEmitter")
			w.Texture = "rbxasset://textures/particles/smoke_main.dds"
			w.Rate = 0
			w.Enabled = false
			w.EmissionDirection = Enum.NormalId.Top
			w.Color = ColorSequence.new(Color3.fromRGB(235, 245, 255))
			w.LightInfluence = 0.6
			w.Lifetime = NumberRange.new(0.5, 0.9)
			w.Speed = NumberRange.new(8, 16)
			w.SpreadAngle = Vector2.new(35, 35)
			w.Acceleration = Vector3.new(0, -45, 0)
			w.Drag = 0.5
			w.Rotation = NumberRange.new(0, 360)
			w.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 1) })
			w.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5 * S), NumberSequenceKeypoint.new(1, 2.2 * S) })
			w.Parent = p
			local b = w:Clone()
			b.Name = "Burst"
			b.Lifetime = NumberRange.new(0.6, 1.1)
			b.Speed = NumberRange.new(16, 30)
			b.SpreadAngle = Vector2.new(55, 55)
			b.Acceleration = Vector3.new(0, -70, 0)
			b.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.8 * S), NumberSequenceKeypoint.new(1, 3 * S) })
			b.Parent = p
			fx.wp[i], fx.sw[i], fx.bu[i] = p, w, b
		end
	end
	function EXTRA.fx2(c, dt)
		if Config.LiteMode == "super" then return end
		if not (c.model and c.model.Parent and c.root) then return end
		local fx = c.fx2
		if not fx then
			build(c)
			fx = c.fx2
		end
		local now = os.clock()
		-- faiscas de raspada na lataria
		local sE = fx.scrapeE
		local t = c.scrapeT
		if t and now - t < 0.12 and (c.scrapeS or 0) > 20 and c.scrapeP and not SOFT[c.scrapeM] then
			local n = c.scrapeN or Vector3.yAxis
			fx.scrapeP.CFrame = CFrame.lookAt(c.scrapeP + n * 0.2, c.scrapeP + n)
			local rate = math.floor(math.clamp(c.scrapeS * 0.9, 12, 70) + 0.5)
			if sE.Rate ~= rate then sE.Rate = rate end
			sE.Enabled = true
		elseif sE.Enabled then
			sE.Enabled = false
			sE.Rate = 0
		end
		-- respingos de agua nas rodas
		local v = c.vel
		local hv = v and math.sqrt(v.X * v.X + v.Z * v.Z) or math.abs(c.vF or 0)
		local wet, wyT = c.wheelWet, c.wheelWY
		local cfY = CFrame.new(c.pos) * CFrame.Angles(0, c.yaw, 0)
		for i = 1, 4 do
			local sw, bu, p = fx.sw[i], fx.bu[i], fx.wp[i]
			local wy = wet and wet[i] and wyT and wyT[i]
			local on = wy and math.abs(wy - c.pos.Y) < 4 * S and c.wheelOff and c.wheelOff[i] and true or false
			if on then
				local wp = cfY:PointToWorldSpace(c.wheelOff[i])
				p.CFrame = CFrame.new(wp.X, wy + 0.15, wp.Z)
				local rate = math.floor(math.clamp((hv - 8) * 0.9, 0, 48) + 0.5)
				if sw.Rate ~= rate then sw.Rate = rate end
				sw.Enabled = rate > 0
				if not fx.wetP[i] and hv > 15 then
					bu:Emit(math.clamp(math.floor(hv * 0.35), 8, 34))
				end
			elseif sw.Enabled then
				sw.Enabled = false
				sw.Rate = 0
			end
			fx.wetP[i] = on
		end
	end
end
local function carVisuals(c, dt)
	local yaw = c.yaw
	local f0 = Vector3.new(-math.sin(yaw), 0, -math.cos(yaw))
	local up = c.up
	local fwd = f0 - up * f0:Dot(up)
	if fwd.Magnitude < 1e-3 then fwd = f0 end
	fwd = fwd.Unit
	local right = fwd:Cross(up).Unit
	local up2 = right:Cross(fwd)
	local cf = CFrame.fromMatrix(c.pos + up2 * c.susY, right, up2, -fwd) * CFrame.Angles(c.leanP + (c.rkP or 0), 0, c.leanR + (c.rkR or 0))
	local sa = c.shakeA or 0
	if sa > 0.005 then
		local tt = os.clock()
		cf = cf * CFrame.new(math.sin(tt * 61 + 1) * 0.02 * sa * S, math.sin(tt * 47) * 0.03 * sa * S, 0)
			* CFrame.Angles(math.cos(tt * 43) * 0.008 * sa, 0, math.sin(tt * 39) * 0.006 * sa)
	end
	if (c.flats or 0) > 0 then cf = cf * CFrame.Angles(c.leanP or 0, 0, c.leanR or 0) end
	c.cf = cf
	local pLw = c._lw
	if not pLw then pLw = {} c._lw = pLw end
	do
		local PP = Config.Perf
		if PP and PP.ParkEps and not c.driver and math.abs(c.vF or 0) < 0.3 then
			PERF.EPS_POS, PERF.EPS_ROT = 1e-3, 1e-4
		else
			PERF.EPS_POS, PERF.EPS_ROT = 1e-4, 2e-5
		end
		if PERF.moved(cf, pLw.root) then
			pLw.root = cf
			c.root.CFrame = cf
		end
	end
	local vF = c.vF
	c.spinF = (c.spinF or 0) - vF * dt / WR
	local rearLocked = (c.notch >= 2) or c.mode == "P"
	if not rearLocked then c.spinR = (c.spinR or 0) - (vF + (c.burnV or 0)) * dt / WR end
	c.spinF = c.spinF % (math.pi * 2)
	c.spinR = (c.spinR or 0) % (math.pi * 2)
	local sv = -c.steer * c.maxD
	local omega0 = math.abs(vF) / WR
	local brk0 = c.notch > 0 or c.brakePed > 0 or c.parkPending
	local hr = (brk0 and math.abs(vF) > 12) and math.clamp(math.abs(vF) / 140, 0, 1) or 0
	c.heat = math.clamp((c.heat or 0) + (hr * 0.9 - (c.heat or 0) * 0.25) * dt, 0, 1)
	local uy = math.max(cf.UpVector.Y, 0.5)
	local pPerf = Config.Perf
	local pEvery = (pPerf and pPerf.WheelEvery) or 1
	local pSkip = pEvery > 1 and math.abs(vF) > ((pPerf and pPerf.WheelSkipSpeed) or 20)
	if pSkip then c._wf = ((c._wf or 0) + 1) % pEvery else c._wf = 0 end
	for i, w in ipairs(c.wheels) do
		local hit = c.hits and c.hits[i]
		local tgt = -0.55 * S
		if hit then
			local nomY = cf:PointToWorldSpace(w.base.Position).Y
			tgt = (hit.Y + w.base.Position.Y - nomY) / uy
		end
		tgt = math.clamp(tgt, -0.6 * S, 1.2 * S)
		local sv0 = w.sV or 0
		sv0 = sv0 + (260 * (tgt - (w.sOff or 0)) - 24 * sv0) * dt
		w.sV = sv0
		w.sOff = (w.sOff or 0) + sv0 * dt
		local lift = CFrame.new(0, w.sOff, 0)
		if w.front then
			w.kw.C0 = lift * w.base * CFrame.Angles(0, sv, 0)
			if not pSkip or c._wf == 0 then PERF.set(pLw, "tw" .. i, w.tw, CFrame.Angles(c.spinF, 0, 0)) end
			if (w.ret or 0) < 0.3 then updateWheelFx(w, omega0, c.heat) end
		else
			w.kw.C0 = lift * w.base
			if not pSkip or c._wf == 1 % pEvery then PERF.set(pLw, "tw" .. i, w.tw, CFrame.Angles(c.spinR, 0, 0)) end
			if (w.ret or 0) < 0.3 then updateWheelFx(w, rearLocked and 0 or ((math.abs(vF) + (c.burnV or 0)) / WR), c.heat) end
		end
		RAYC.W.fold(c, w, i, dt, sv)
	end
	PERF.set(pLw, "sw", c.swW, c.swBase * CFrame.Angles(c.steer * 2.6, 0, 0))
	if c.nS then PERF.set(pLw, "nS", c.nS, c.nSBase * CFrame.Angles(0, 0, -math.rad(270 * math.clamp(math.abs(c.vF) / 240, 0, 1.03)))) end
	if c.nT then
		local ta = math.floor((270 * math.clamp((c.rpm or 0) / 8000, 0, 1.03)) * 4 + 0.5) / 4
		if c._nTq ~= ta then
			c._nTq = ta
			c.nT.C0 = c.nTBase * CFrame.Angles(0, 0, -math.rad(ta))
		end
	end
	if c.animate then c.animate(c, dt, c.vel and c.vel.Magnitude or 0) end
	local braking = c.notch > 0 or c.brakePed > 0 or c.mode == "P" or c.parkPending
	local ts = braking and 3 or (c.lamps and 2 or 1)
	if c.tailState ~= ts then
		c.tailState = ts
		local col = ts == 3 and RED_HI or (ts == 2 and RED_MID or RED_DIM)
		for _, t in ipairs(c.tails) do t.Color = col end
		c.brakeLight.Enabled = ts == 3
	end
	local rv = c.mode == "R"
	if c.revState ~= rv then
		c.revState = rv
		for _, p in ipairs(c.revs) do
			p.Material = rv and NEON or PLASTIC
			p.Color = rv and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(120, 120, 120)
			local L = p:FindFirstChild("RevLight")
			if rv and not L then
				L = Instance.new("SpotLight")
				L.Name = "RevLight"
				L.Face = Enum.NormalId.Back
				L.Range = 26
				L.Angle = 75
				L.Brightness = 2.2
				L.Color = Color3.fromRGB(255, 255, 255)
				L.Shadows = false
				L.Parent = p
			end
			if L then L.Enabled = rv end
		end
	end
	local dl = (c.engineOn or c.ign ~= nil) and true or false
	if c.dashState ~= dl then
		c.dashState = dl
		if not c.dashParts then
			local L = {}
			for _, p in ipairs(c.model:GetChildren()) do
				local n = p.Name
				if n == "GaugeTick" or n == "Needle" or n == "RadioNeedle" then
					L[#L + 1] = { p = p, m = p.Material }
				end
			end
			c.dashParts = L
			local plate = c.model:FindFirstChild("ClusterPlate")
			if plate then
				local pl = Instance.new("PointLight")
				pl.Name = "DashLight"
				pl.Range = 5 * S
				pl.Brightness = 0.7
				pl.Color = Color3.fromRGB(255, 225, 170)
				pl.Shadows = false
				pl.Parent = plate
				c.dashLight = pl
			end
		end
		for _, it in ipairs(c.dashParts) do
			if it.p.Parent then it.p.Material = dl and NEON or it.m end
		end
		if c.dashLight then c.dashLight.Enabled = dl end
	end
	if c.lampState ~= c.lamps then
		c.lampState = c.lamps
		for _, l in ipairs(c.lampObjs) do l.light.Enabled = c.lamps and not l.broken end
		c._lampChk = 0
	end
	-- Brilho dos farois (estilo Charger Toretto): particulas com LightEmission, aparecem no grafico minimo
	if not c.hGlow then
		c.hGlow = {}
		local function mk(em, tex, size, tr, rate, col, minK)
			local pe = Instance.new("ParticleEmitter")
			pe.Name = "HeadGlow"
			pe.Texture = tex
			pe.Color = ColorSequence.new(col)
			pe.LightEmission = 1
			pe.LightInfluence = 0
			pe.LockedToPart = true
			pe.Lifetime = NumberRange.new(0.6)
			pe.Speed = NumberRange.new(0)
			pe.Rotation = NumberRange.new(0)
			pe.RotSpeed = NumberRange.new(0)
			pe.ZOffset = 1
			pe.Size = NumberSequence.new(size * S)
			pe.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.2, tr),
				NumberSequenceKeypoint.new(0.8, tr),
				NumberSequenceKeypoint.new(1, 1),
			})
			pe.Rate = 0
			pe.Enabled = false
			pe:SetAttribute("BR", rate)
			pe:SetAttribute("SZ", size)
			pe:SetAttribute("MK", minK)
			pe.Parent = em
			c.hGlow[#c.hGlow + 1] = pe
		end
		local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
		local STAR = "rbxasset://textures/particles/sparkles_main.dds"
		for _, l in ipairs(c.lampObjs or {}) do
			local em = l.light and l.light.Parent
			if em and em:IsA("BasePart") then
				mk(em, SMOKE, 5, 0.86, 14, Color3.fromRGB(255, 238, 205), 0.45)
				mk(em, SMOKE, 2.4, 0.55, 12, Color3.fromRGB(255, 252, 240), 0.6)
				mk(em, STAR, 5.5, 0.7, 8, Color3.fromRGB(255, 245, 225), 0)
			end
		end
	end
	-- Brilho dos farois: fade ao ligar/desligar e intensidade por farol conforme o angulo da camera
	do
		local cam = workspace.CurrentCamera
		local want = (c.lamps == true) and 1 or 0
		local f0 = c._hgF or 0
		local f = f0 + math.clamp(want - f0, -dt * 3.3, dt * 3.3)
		c._hgF = f
		local on = f > 0.01
		local day = c._hgDay or 1
		c._hgQ = c._hgQ or {}
		for _, pe in ipairs(c.hGlow) do
			local em = pe.Parent
			if em then
				local onp = on and not em:GetAttribute("Broken")
				if pe.Enabled ~= onp then pe.Enabled = onp end
				local rt = onp and math.floor((pe:GetAttribute("BR") or 10) * day * f + 0.5) or 0
				if pe.Rate ~= rt then pe.Rate = rt end
				if onp and cam and c.cf then
					local to = cam.CFrame.Position - em.Position
					local d = to.Magnitude > 0.1 and c.cf.LookVector:Dot(to.Unit) or 0
					local kk = math.clamp((d - 0.4) / 0.45, 0, 1)
					local mk0 = pe:GetAttribute("MK") or 0
					local q = math.floor((mk0 + (1 - mk0) * kk) * f * 20 + 0.5) / 20
					if c._hgQ[pe] ~= q then
						c._hgQ[pe] = q
						pe.Size = NumberSequence.new((pe:GetAttribute("SZ") or 4) * S * q)
					end
				end
			end
		end
	end
	c._lampChk = (c._lampChk or 0) - dt
	if c._lampChk <= 0 then
		c._lampChk = 0.4
		local want = c.lamps == true
		do
			local t = game:GetService("Lighting").ClockTime
			c._hgDay = (t < 6 or t > 18) and 1 or 0.45
		end
		for _, l in ipairs(c.lampObjs) do
			local L = l.light
			if L and L.Parent then
				local wl = want and not l.broken
				if L.Enabled ~= wl then L.Enabled = wl end
				if L.Range > 60 then L.Range = 60 end
				if L.Parent:IsA("BasePart") and L.Parent.Parent == nil then L.Parent.Parent = c.model end
			end
		end
		if c.brakeLight and c.brakeLight.Parent then
			local bw = c.tailState == 3
			if c.brakeLight.Enabled ~= bw then c.brakeLight.Enabled = bw end
		end
		if c._lensOn ~= nil then
			for _, p in ipairs(c.lens) do
				local wm = want and MATS.N or MATS.G
				if p.Parent and p.Material ~= wm then p.Material = wm end
			end
		end
	end
	local slip = math.abs(c.vR) + ((c.notch >= 2 and math.abs(c.vF) > 25) and math.abs(c.vF) * 0.3 or 0)
	local sliding = c.grounded and not c.waterOn and (slip > 12 or c.fxSlide == true)
	for _, pe in ipairs(c.smoke) do
		local want = sliding and math.floor(45 * (c.smokeMul or 1)) or 0
		if pe.Rate ~= want then pe.Rate = want end
		pe.Enabled = sliding
	end
	exhaustStep(c)
	pcall(EXTRA.step, c, dt)
	pcall(EXTRA.fx2, c, dt)
	-- marcas de pneu: Trail preso nas rodas traseiras (sem criar Parts)
	for i = 3, 4 do
		local h = c.hits and c.hits[i]
		local tr = RAYC.skidTrail(c, i)
		if tr then
			local on = (sliding and h) and true or false
			if tr.Enabled ~= on then tr.Enabled = on end
		end
	end
	local topG = Config.TopSpeed * Config.GearTop[gear]
	local target = 0
	if c.engineOn then
		if c.mode == "D" or c.mode == "R" then
			local lim = (c.mode == "R") and Config.ReverseTop or topG
			target = 900 + math.clamp(math.abs(vF) / lim, 0, 1) * 6200 + c.throttle * 350
		else
			target = 900 + c.throttle * 6500
		end
	end
	local rpmRate = 8
	if not c.engineOn then
		rpmRate = 1.3
		if c.crankRpm then
			target = c.crankRpm
			rpmRate = 9
		end
	elseif c.rpm < 800 then
		rpmRate = 2.2
	elseif c.kickT and os.clock() - c.kickT < 1.4 then
		rpmRate = 3
	end
	if c.cine and c.cine.rpm then target = c.cine.rpm; rpmRate = 14 end
	c.rpm = c.rpm + (target - c.rpm) * (1 - math.exp(-rpmRate * dt))
	if not c.engineOn and c.rpm < 25 then c.rpm = 0 end
	if c.engine then
		c.engine.PlaybackSpeed = 0.5 + c.rpm / 7000 * 1.2
		c.engine.Volume = c.engineOn and 0.6 or 0
	end
	cabinStep(c, dt)
	local sn = c.snd
	if sn then
		local drv = (c.driver or c.cine) and true or false
		local on = c.engineOn and true or false
		local kmh = math.abs(vF)
		local thr = on and math.clamp(c.throttle or 0, 0, 1) or 0
		local gr = math.clamp(kmh / math.max(topG, 1), 0, 1.1)
		local moving = on and (c.mode == "D" or c.mode == "R") and kmh > 3
		local function sstep(x) x = math.clamp(x, 0, 1); return x * x * (3 - 2 * x) end
		local runT = moving and (sstep((thr - 0.45) / 0.35) * sstep((kmh / math.max(topG, 1) - 0.5) / 0.25)) or 0
		local rm0 = c.runMix or 0
		local fadeT = (runT > rm0) and (Config.RunFadeIn or 0.7) or (Config.RunFadeOut or 1.1)
		c.runMix = rm0 + (runT - rm0) * (1 - math.exp(-3 / math.max(fadeT, 0.05) * dt))
		if c.runMix < 0.002 and runT == 0 then c.runMix = 0 end
		local kv = 1 - math.exp(-12 * dt)
		local kp = 1 - math.exp(-10 * dt)
		local st = c.startSnd
		local ig = 1
		if st and st.Parent and os.clock() - (c.startT or 0) < 8 then
			if not st.IsLoaded or st.TimeLength <= 0 then
				ig = 0
			elseif st.IsPlaying then
				local rem = st.TimeLength - st.TimePosition
				local f = math.clamp(rem / 1.2, 0, 1)
				ig = 1 - f
				if f < 1 then st.Volume = 0.9 * f end
			elseif os.clock() - (c.startT or 0) < 0.5 then
				ig = 0
			end
		end
		local iv = on and Config.VolIdle * ig * math.clamp(1 - kmh / 12, 0, 1) * (1 + (c.revBoost or 0) * 3) or 0
		local kk = c.kickT and math.max(0, 1 - (os.clock() - c.kickT)) or 0
		local ip = 0.95 + thr * 0.3 + kk * 0.35 + (c.revBoost or 0) * 0.7
		local cv, cp
		if thr > 0.05 then
			cv, cp = 0.5, 0.75 + gr * 0.75
		else
			cv, cp = 0.3, 0.6 + math.clamp(kmh / Config.TopSpeed, 0, 1) * 0.9
		end
		cv = on and cv * math.clamp(kmh / 8, 0, 1) * math.cos(c.runMix * math.pi / 2) or 0
		local rv = on and Config.VolRun * math.sin(c.runMix * math.pi / 2) * math.clamp(kmh / 10, 0, 1) or 0
		local rpB = (Config.RunPitchBase and Config.RunPitchBase[gear]) or 0.8
		local rpS = (Config.RunPitchSpan and Config.RunPitchSpan[gear]) or 0.8
		local rp = rpB + math.min(gr, 1) * rpS - (1 - c.runMix) * 0.1
		local sk = 0
		if drv and c.grounded and not c.waterOn then
			if sliding then
				sk = math.clamp(slip / 40, 0.35, 1)
			elseif (c.notch > 0 or c.brakePed > 0) and kmh > 18 then
				sk = math.clamp(kmh / 120, 0.2, 0.8)
			end
		end
		local skp = 0.9 + math.clamp(kmh / 200, 0, 1) * 0.3
		sn.idle.Volume = sn.idle.Volume + (iv - sn.idle.Volume) * (1 - math.exp(-6 * dt))
		sn.idle.PlaybackSpeed = sn.idle.PlaybackSpeed + (ip - sn.idle.PlaybackSpeed) * kp
		sn.cruise.Volume = sn.cruise.Volume + (cv - sn.cruise.Volume) * kv
		sn.cruise.PlaybackSpeed = math.max(0.1, sn.cruise.PlaybackSpeed + (cp - sn.cruise.PlaybackSpeed) * kp)
		sn.run.Volume = sn.run.Volume + (rv - sn.run.Volume) * kv
		sn.run.PlaybackSpeed = math.max(0.1, sn.run.PlaybackSpeed + (rp - sn.run.PlaybackSpeed) * kp)
		sn.skid.Volume = sn.skid.Volume + (0.6 * sk - sn.skid.Volume) * kv
		sn.skid.PlaybackSpeed = sn.skid.PlaybackSpeed + (skp - sn.skid.PlaybackSpeed) * kp
	end
end
local function holdChar(c)
	local ch, hum, rpart = charParts()
	if not ch then return end
	local seatCF = c.cf * SEAT_REL
	local B = c.board
	local XT = c.exiting
	if XT then
		local okX, errX = pcall(ANIM.exitStep, c, XT, ch, hum, rpart, seatCF)
		if not okX then
			pcall(ANIM.exitCarNow, c)
		end
		return
	end
	if B then
		local ok, res = pcall(ANIM.boardStep, c, B, ch, hum, rpart, seatCF)
		if not ok then
			ghostChar(ch)
			pcall(function() hum.AutoRotate = false end)
			endBoard(c)
			res = true
		end
		if not res then return end
		rpart.CFrame = seatCF + (B.shiftV or Vector3.zero)
	elseif c.boardFrom then
		local e = math.clamp((os.clock() - c.boardT0) / 0.3, 0, 1)
		e = e * e * (3 - 2 * e)
		local pos = c.boardFrom.Position:Lerp(seatCF.Position, e) + Vector3.new(0, math.sin(e * math.pi) * 1.0, 0)
		rpart.CFrame = CFrame.new(pos) * (seatCF - seatCF.Position)
		if e >= 1 then c.boardFrom = nil end
	else
		rpart.CFrame = seatCF
	end
	rpart.AssemblyLinearVelocity = Vector3.zero
	rpart.AssemblyAngularVelocity = Vector3.zero
	if not hum.Sit then hum.Sit = true end
	if saved then
		for p, _ in pairs(saved.collide) do
			if p.Parent and p.CanCollide then p.CanCollide = false end
		end
	end
end
local CINE = {}
function CINE.ss(x)
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end
function CINE.ground(c, posN, yaw, dt)
	local cfY = CFrame.new(posN) * CFrame.Angles(0, yaw, 0)
	local hits, pts = {}, {}
	for i = 1, 4 do
		local wp = cfY:PointToWorldSpace(c.wheelOff[i])
		local res = workspace:Raycast(wp + Vector3.new(0, 3.2 * S, 0), Vector3.new(0, -7.7 * S, 0), rp)
		if res then
			hits[i] = res.Position
			pts[#pts + 1] = res.Position
		end
	end
	c.hits = hits
	local y = c.pos.Y
	if #pts >= 1 then
		local sum = 0
		for _, p in ipairs(pts) do sum = sum + p.Y end
		y = y + (sum / #pts - y) * (1 - math.exp(-30 * dt))
		local nrm
		if #pts == 4 then
			nrm = (hits[2] - hits[3]):Cross(hits[1] - hits[4])
		elseif #pts == 3 then
			nrm = (pts[2] - pts[1]):Cross(pts[3] - pts[1])
		end
		if nrm and nrm.Magnitude > 1e-4 then
			nrm = nrm.Unit
			if nrm.Y < 0 then nrm = -nrm end
			if nrm.Y >= 0.45 then
				c.up = c.up:Lerp(nrm, 1 - math.exp(-10 * dt)).Unit
			end
		end
	end
	return y
end
function CINE.apply(c, dt, pos, yaw, vel)
	local y = CINE.ground(c, Vector3.new(pos.X, c.pos.Y, pos.Z), yaw, dt)
	c.pos = Vector3.new(pos.X, y, pos.Z)
	c.yaw = yaw
	c.vel = vel
	local fwd = Vector3.new(-math.sin(yaw), 0, -math.cos(yaw))
	local right = Vector3.new(math.cos(yaw), 0, -math.sin(yaw))
	c.vF = vel:Dot(fwd)
	c.vR = vel:Dot(right)
	c.grounded = true
	c.vy, c.vyG = 0, 0
	c.maxD = R(34)
	local sa = -150 * c.susY - 14 * c.susV
	c.susV = c.susV + sa * dt
	c.susY = math.clamp(c.susY + c.susV * dt, -1.2, 1.2)
end
function CINE.lean(c, dt, tp, tr, rate)
	local kk = 1 - math.exp(-rate * dt)
	c.leanP = c.leanP + (tp - c.leanP) * kk
	c.leanR = c.leanR + (tr - c.leanR) * kk
end
function CINE.smokeStyle(c, on)
	if on then
		if c.smokeOrig then return end
		c.smokeOrig = {}
		for _, pe in ipairs(c.smoke) do
			c.smokeOrig[pe] = { pe.Lifetime, pe.Size, pe.Speed, pe.Acceleration }
			pe.Lifetime = NumberRange.new(0.9, 1.5)
			pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 2 * S), NumberSequenceKeypoint.new(1, 6 * S) })
			pe.Speed = NumberRange.new(3, 9)
			pe.Acceleration = Vector3.new(0, 2.5, 0)
		end
	elseif c.smokeOrig then
		for pe, o in pairs(c.smokeOrig) do
			if pe.Parent then
				pe.Lifetime, pe.Size, pe.Speed, pe.Acceleration = o[1], o[2], o[3], o[4]
			end
		end
		c.smokeOrig = nil
	end
end
AUTO.smokeFn = CINE.smokeStyle
function CINE.flameSetup(c)
	if c.flames or not c.exh then return end
	c.flames = {}
	for _, ex in ipairs(c.exh) do
		local host = ex.Parent
		if host then
			local fe = Instance.new("ParticleEmitter")
			fe.Name = "CineFlame"
			fe.Texture = "rbxasset://textures/particles/fire_main.dds"
			fe.Rate = 0
			fe.Enabled = false
			fe.EmissionDirection = Enum.NormalId.Back
			fe.Lifetime = NumberRange.new(0.12, 0.26)
			fe.Speed = NumberRange.new(16, 30)
			fe.SpreadAngle = Vector2.new(5, 5)
			fe.LightEmission = 1
			fe.LightInfluence = 0
			fe.Rotation = NumberRange.new(0, 360)
			fe.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 236, 160)),
				ColorSequenceKeypoint.new(0.45, Color3.fromRGB(255, 140, 30)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(200, 40, 10)),
			})
			fe.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) })
			fe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.9 * S), NumberSequenceKeypoint.new(1, 0.1 * S) })
			fe.Parent = host
			c.flames[#c.flames + 1] = fe
		end
	end
end
function CINE.flameRate(c, rate)
	if not c.flames or c.flameR == rate then return end
	c.flameR = rate
	for _, fe in ipairs(c.flames) do
		fe.Rate = rate
		fe.Enabled = rate > 0
	end
end
function CINE.flamePop(c, n)
	if not c.flames then return end
	for _, fe in ipairs(c.flames) do fe:Emit(n) end
end
function CINE.flash(pos)
	local FX = Config.SpawnFx
	local base = Instance.new("Part")
	base.Name = "ChargerFlash"
	base.Anchored = true
	base.CanCollide = false
	base.CanQuery = false
	base.CanTouch = false
	base.CastShadow = false
	base.Transparency = 1
	base.Size = Vector3.new(1, 1, 1)
	base.CFrame = CFrame.new(pos + Vector3.new(0, 2.5 * S, 0))
	base.Parent = workspace
	Debris:AddItem(base, 4)
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 170, 70)
	light.Range = 70
	light.Brightness = 14
	light.Shadows = false
	light.Parent = base
	TweenService:Create(light, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Brightness = 0, Range = 20 }):Play()
	local function emitter(tex, count, life, speed, s0, s1, col, lightEm, trans0)
		local pe = Instance.new("ParticleEmitter")
		pe.Texture = tex
		pe.Rate = 0
		pe.Enabled = false
		pe.Lifetime = life
		pe.Speed = speed
		pe.SpreadAngle = Vector2.new(180, 180)
		pe.Drag = 3
		pe.LightEmission = lightEm
		pe.LightInfluence = 0
		pe.Rotation = NumberRange.new(0, 360)
		pe.RotSpeed = NumberRange.new(-120, 120)
		pe.Color = col
		pe.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, trans0), NumberSequenceKeypoint.new(1, 1) })
		pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, s0 * S), NumberSequenceKeypoint.new(1, s1 * S) })
		pe.Parent = base
		pe:Emit(count)
	end
	emitter("rbxasset://textures/particles/fire_main.dds", 30, NumberRange.new(0.35, 0.75), NumberRange.new(18, 46), 3, 9,
		ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 240, 170)),
			ColorSequenceKeypoint.new(0.4, Color3.fromRGB(255, 130, 30)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(190, 40, 10)),
		}), 1, 0.05)
	emitter("rbxasset://textures/particles/smoke_main.dds", 14, NumberRange.new(0.9, 1.8), NumberRange.new(8, 22), 4, 14,
		ColorSequence.new(Color3.fromRGB(40, 40, 44)), 0, 0.35)
	local function ball(color, s0, s1, tm)
		local b = Instance.new("Part")
		b.Name = "ChargerFlashBall"
		b.Shape = Enum.PartType.Ball
		b.Material = Enum.Material.Neon
		b.Color = color
		b.Anchored = true
		b.CanCollide = false
		b.CanQuery = false
		b.CanTouch = false
		b.CastShadow = false
		b.Transparency = 0.05
		b.Size = Vector3.new(s0, s0, s0) * S
		b.CFrame = base.CFrame
		b.Parent = workspace
		TweenService:Create(b, TweenInfo.new(tm, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Size = Vector3.new(s1, s1, s1) * S, Transparency = 1 }):Play()
		Debris:AddItem(b, tm + 0.2)
	end
	ball(Color3.fromRGB(255, 190, 90), 4, 26, 0.32)
	ball(Color3.fromRGB(255, 255, 240), 2, 12, 0.18)
	pcall(function()
		local s = Instance.new("Sound")
		s.SoundId = FX.SoundFlash or "rbxasset://sounds/impact_explosion_03.mp3"
		s.Volume = FX.SoundFlashVol or 1.2
		s.PlaybackSpeed = 1.25
		s.RollOffMinDistance = 60
		s.RollOffMaxDistance = 700
		s.Parent = base
		s:Play()
	end)
end
function CINE.destroy()
	if not car then return end
	local c = car
	pcall(AUTO.cancel, c, true)
	if c.driver then pcall(ANIM.exitCarNow, c) end
	pcall(function() c.model:Destroy() end)
	car = nil
	refreshFilter()
end
function CINE.buildIn(F, psiF, sg, dist, T, FX)
	local N = 180
	local dtS = T / N
	local slip0 = R(FX.InSlip0 or 60)
	local slipPk = R(FX.InSlipPeak or 76)
	local slipEnd = R(FX.InSlipEnd or 50)
	local arc = R(FX.InArc or 100)
	local wag = R(FX.InWag or 6)
	local phi1 = psiF - sg * slipEnd
	local phi0 = phi1 - sg * arc
	local rel, psi, phi, spd, slp = {}, {}, {}, {}, {}
	local acc = Vector3.zero
	local prevV = nil
	for i = 0, N do
		local u = i / N
		local ph = phi0 + sg * arc * (1 - (1 - u) * (1 - u))
		local sl = slip0 + (slipPk - slip0) * CINE.ss(u / 0.25)
			+ (slipEnd - slipPk) * CINE.ss((u - 0.5) / 0.5)
			+ wag * math.sin(math.pi * math.clamp((u - 0.55) / 0.45, 0, 1)) ^ 2
		local s = (1 - u ^ 1.5) ^ 1.4
		local v = Vector3.new(-math.sin(ph) * s, 0, -math.cos(ph) * s)
		if prevV then acc = acc + (prevV + v) * 0.5 * dtS end
		prevV = v
		rel[i] = acc
		phi[i], psi[i], spd[i], slp[i] = ph, ph + sg * sl, s, sl
	end
	local tot = rel[N]
	local len = Vector3.new(tot.X, 0, tot.Z).Magnitude
	if len < 1e-4 then return nil end
	local k = dist / len
	local A = Vector3.new(F.X - tot.X * k, 0, F.Z - tot.Z * k)
	local pos = {}
	for i = 0, N do
		pos[i] = Vector3.new(A.X + rel[i].X * k, 0, A.Z + rel[i].Z * k)
		spd[i] = spd[i] * k
	end
	return { N = N, sg = sg, pos = pos, psi = psi, phi = phi, spd = spd, slp = slp }
end
function CINE.pathClear(P, Fy)
	local N = P.N
	local step = math.max(1, math.floor(N / 36))
	local hs = RAYC.HS
	local hw = RAYC.HW
	local prevG, prevP = nil, nil
	local i = 0
	while true do
		local p = P.pos[i]
		local g = workspace:Raycast(p + Vector3.new(0, 50, 0), Vector3.new(0, -140, 0), rp)
		if not g or math.abs(g.Position.Y - Fy) > 16 then return false end
		local gp = Vector3.new(p.X, g.Position.Y, p.Z)
		if prevG then
			local seg = Vector3.new(gp.X - prevG.X, 0, gp.Z - prevG.Z)
			local sl = seg.Magnitude
			if math.abs(gp.Y - prevG.Y) > sl * 1.5 + 1 then return false end
			if sl > 1e-3 then
				local u = seg.Unit
				local side = Vector3.new(-u.Z, 0, u.X)
				for _, off in ipairs({ 0, -hw, hw }) do
					for _, hh in ipairs(hs) do
						local a = prevG + side * off + Vector3.new(0, hh, 0)
						local b = gp + side * off + Vector3.new(0, hh, 0)
						if RAYC.wallHit(a, b - a) then return false end
					end
				end
			end
		end
		prevG = gp
		if i >= N then break end
		i = math.min(i + step, N)
	end
	return true
end
function CINE.startIn(c)
	local FX = Config.SpawnFx
	if type(FX) ~= "table" or FX.Enabled == false then return false end
	local F = c.pos
	local psiF = c.yaw
	local T = FX.InTime or 2.4
	local first = FX.InSide
	if first ~= 1 and first ~= -1 then first = (math.random() < 0.5) and 1 or -1 end
	refreshFilter()
	local P = nil
	for _, k in ipairs({ 1, 0.8, 0.62, 0.48, 0.36, 0.26, 0.18 }) do
		for _, sg in ipairs({ first, -first }) do
			local cand = CINE.buildIn(F, psiF, sg, (FX.InDist or 120) * k, T, FX)
			if cand and CINE.pathClear(cand, F.Y) then
				P = cand
				break
			end
		end
		if P then break end
	end
	if not P then return false end
	local A = P.pos[0]
	local ga = workspace:Raycast(A + Vector3.new(0, 60, 0), Vector3.new(0, -200, 0), rp)
	local ay = ga and ga.Position.Y or F.Y
	local ph0, sp0 = P.phi[0], P.spd[0]
	c.cine = { kind = "in", t = 0, T = T, P = P, sg = P.sg, F = F, psiF = psiF, rpm = 4200 }
	c.pos = Vector3.new(A.X, ay, A.Z)
	c.yaw = P.psi[0]
	c.vel = Vector3.new(-math.sin(ph0) * sp0, 0, -math.cos(ph0) * sp0)
	c.vF = c.vel:Dot(Vector3.new(-math.sin(c.yaw), 0, -math.cos(c.yaw)))
	c.vR = c.vel:Dot(Vector3.new(math.cos(c.yaw), 0, -math.sin(c.yaw)))
	c.mode = "D"
	c.engineOn = true
	c.ign = nil
	c.rpm = 4200
	c.throttle = 1
	c.brakePed = 0
	c.notch = 0
	c.steer = 0
	c.lastSk = {}
	c.smokeMul = (Config.LiteMode == "super") and 0.6 or 1.5
	c.cf = CFrame.new(c.pos) * CFrame.Angles(0, c.yaw, 0)
	c.root.CFrame = c.cf
	c._lw = nil
	CINE.smokeStyle(c, true)
	return true
end
function CINE.lookIn(c, X, dt)
	local now = os.clock()
	if not X.rayAt or now - X.rayAt > 0.04 then
		X.rayAt = now
		local vel = c.vel or Vector3.zero
		local sp = Vector3.new(vel.X, 0, vel.Z).Magnitude
		local tgt = 1
		if sp > 1 then
			local dir = Vector3.new(vel.X, 0, vel.Z).Unit
			local L = math.max(30, sp * 0.8)
			local d = RAYC.sweep(c.pos + dir * RAYC.HL, dir, L)
			if d < L then tgt = math.clamp((d - 4) / (L - 4), 0.1, 1) end
		end
		X.advT = tgt
	end
	local a = X.adv or 1
	a = a + ((X.advT or 1) - a) * (1 - math.exp(-9 * dt))
	X.adv = a
	if a < 0.2 then
		X.blocked = (X.blocked or 0) + dt
	else
		X.blocked = 0
	end
	return a
end
function CINE.stepIn(c, X, dt)
	local adv = CINE.lookIn(c, X, dt)
	if (X.blocked or 0) > 1.2 then
		CINE.finishIn(c)
		return
	end
	X.t = X.t + dt * adv
	local P = X.P
	local N = P.N
	local u = math.clamp(X.t / X.T, 0, 1)
	local fi = u * N
	local i0 = math.min(math.floor(fi), N - 1)
	local f = fi - i0
	local pos = P.pos[i0]:Lerp(P.pos[i0 + 1], f)
	local psi = P.psi[i0] + (P.psi[i0 + 1] - P.psi[i0]) * f
	local phi = P.phi[i0] + (P.phi[i0 + 1] - P.phi[i0]) * f
	local sp = P.spd[i0] + (P.spd[i0 + 1] - P.spd[i0]) * f
	local sl = P.slp[i0] + (P.slp[i0 + 1] - P.slp[i0]) * f
	local oldVel = c.vel
	local vel = Vector3.new(-math.sin(phi) * sp, 0, -math.cos(phi) * sp)
	CINE.apply(c, dt, pos, psi, vel)
	local fwd = Vector3.new(-math.sin(psi), 0, -math.cos(psi))
	local right = Vector3.new(math.cos(psi), 0, -math.sin(psi))
	local acc = (vel - oldVel) / math.max(dt, 1e-3)
	local kA = 1 - math.exp(-6 * dt)
	X.aL = (X.aL or 0) + (acc:Dot(fwd) - (X.aL or 0)) * kA
	X.aR = (X.aR or 0) + (acc:Dot(right) - (X.aR or 0)) * kA
	CINE.lean(c, dt, math.clamp(X.aL * 0.0007, -0.09, 0.09), math.clamp(X.aR * 0.0005, -0.08, 0.08), 8)
	local st = math.clamp(X.sg * sl / R(34), -1, 1)
	c.steer = c.steer + (st - c.steer) * (1 - math.exp(-12 * dt))
	c.throttle = (u < 0.15) and 1 or ((u < 0.6) and 0.4 or 0)
	c.brakePed = (u > 0.12) and 0.8 or 0
	X.rpm = 1600 + 3000 * (1 - u)
	c.shakeA = 0
	if not X.kick and u > 0.94 then
		X.kick = true
		c.susV = c.susV - 7
	end
	if X.t >= X.T then CINE.finishIn(c) end
end
function CINE.finishIn(c)
	local X = c.cine
	c.cine = nil
	if X then
		c.pos = Vector3.new(X.F.X, c.pos.Y, X.F.Z)
		c.yaw = X.psiF
	end
	c.vel = Vector3.zero
	c.vF, c.vR = 0, 0
	c.mode = "P"
	c.engineOn = false
	c.throttle, c.brakePed, c.notch = 0, 0, 0
	c.fxSlide, c.smokeMul, c.burnV, c.revBoost = nil, nil, nil, nil
	c.lamps = Config.HeadlightsOnStart == true
	c.lastSk = {}
	pcall(CINE.smokeStyle, c, false)
end
function CINE.startOut(c)
	local FX = Config.SpawnFx
	if type(FX) ~= "table" or FX.Enabled == false or FX.OutEnabled == false then return false end
	if not c or c.cine or not c.model or not c.model.Parent or not c.exh then return false end
	if c.driver then pcall(ANIM.exitCarNow, c) end
	c.doorClose = nil
	pcall(doorSet, c, 0)
	refreshFilter()
	local yaw = c.yaw
	local fwd = Vector3.new(-math.sin(yaw), 0, -math.cos(yaw))
	local right = Vector3.new(math.cos(yaw), 0, -math.sin(yaw))
	local want = FX.OutDist or 420
	local clear = want
	local dW = RAYC.sweep(c.pos, fwd, want + RAYC.HL + 20)
	clear = math.min(clear, dW - RAYC.HL - 18)
	for d = 25, want, 25 do
		local g = workspace:Raycast(c.pos + fwd * d + Vector3.new(0, 40, 0), Vector3.new(0, -140, 0), rp)
		if not g then
			clear = math.min(clear, d - 25)
			break
		end
	end
	clear = math.max(clear, 0)
	local v0 = math.max(c.vF or 0, 0)
	local tRev = (v0 < 8) and (FX.OutRevTime or 1.0) or 0
	local Tl = FX.OutRunTime or 2.4
	local Vend, V1 = FX.OutSpeed or 235, 45
	local E = V1 * (Tl - 0.12 * (1 - math.exp(-Tl / 0.12))) + (Vend - V1) * (Tl - 0.9 * (1 - math.exp(-Tl / 0.9)))
	c.cine = {
		kind = "out", t = 0, tRev = tRev, Tl = Tl, Vend = Vend, V1 = V1,
		vk = math.clamp(clear / E, 0.4, 1), clear = clear, noRun = clear < 30, v0 = v0,
		dist = 0, p0 = c.pos, fwd = fwd, yaw = yaw, sg = (math.random() < 0.5) and 1 or -1,
		rpm = 1800, burnV = 0,
	}
	c.mode = "D"
	c.engineOn = true
	c.ign = nil
	c.notch, c.brakePed, c.throttle = 0, 0, 0
	c.parkPending = false
	c.lastSk = {}
	CINE.smokeStyle(c, true)
	CINE.flameSetup(c)
	return true
end
function CINE.stepOut(c, X, dt)
	X.t = X.t + dt
	local t = X.t
	local tau = t - X.tRev
	if X.noRun and tau >= 0 then
		CINE.finishOut(c)
		return
	end
	local yaw = X.yaw
	local v = 0
	local rpm, thr, tp, tr, rate = 1800, 0, 0, 0, 0
	if tau < 0 then
		local r = t / math.max(X.tRev, 0.01)
		if r < 0.33 then
			thr = 0.7 * math.sin(math.pi * r / 0.33)
		elseif r < 0.66 then
			thr = math.sin(math.pi * (r - 0.33) / 0.33)
		else
			thr = 1
		end
		rpm = 1800 + thr * 5600 + ((r >= 0.66) and math.sin(t * 70) * 300 or 0)
		local stage = (r < 0.33) and 1 or ((r < 0.66) and 2 or 3)
		if X.stage ~= stage then
			if X.stage then CINE.flamePop(c, 7) end
			X.stage = stage
		end
		X.burnV = (r > 0.55) and 150 * CINE.ss((r - 0.55) / 0.35) or 0
		c.fxSlide = r > 0.6
		c.shakeA = 0.5 + thr * 1.3
		c.revBoost = thr
		tr = 0.02 * thr * X.sg
	else
		if not X.launched then
			X.launched = true
			c.susV = c.susV - 11
			CINE.flamePop(c, 16)
		end
		local f = X.V1 * (1 - math.exp(-tau / 0.12)) + (X.Vend - X.V1) * (1 - math.exp(-tau / 0.9))
		v = math.min(X.Vend * X.vk, X.v0 + f * X.vk)
		X.dist = X.dist + v * dt
		yaw = X.yaw + X.sg * 0.055 * math.exp(-tau / 0.45) * math.sin(tau * 10)
		thr = 1
		rpm = 3600 + 4000 * ((tau % 0.7) / 0.7) ^ 0.8
		X.burnV = 150 * math.exp(-tau / 0.7)
		c.fxSlide = tau < 1.0
		c.shakeA = 0.35 + 2.0 * math.exp(-tau / 0.45)
		c.revBoost = math.exp(-tau / 0.15)
		tp = 0.08 * math.exp(-tau / 1.2) + 0.09 * math.exp(-tau / 0.4) * math.sin(tau * 9)
		tr = 0.015 * X.sg * math.exp(-tau / 0.6) * math.sin(tau * 7)
		rate = (Config.LiteMode == "super") and 0 or ((tau < 1.6) and 60 or 25)
	end
	CINE.apply(c, dt, X.p0 + X.fwd * X.dist, yaw, X.fwd * v)
	CINE.lean(c, dt, tp, tr, 18)
	c.steer = c.steer + (0 - c.steer) * (1 - math.exp(-6 * dt))
	c.throttle = thr
	c.brakePed = 0
	c.smokeMul = (Config.LiteMode == "super") and 0.6 or 1.4
	c.burnV = X.burnV
	X.rpm = rpm
	CINE.flameRate(c, rate)
	if tau >= 0 then
		local now = os.clock()
		if not X.rayAt or now - X.rayAt > 0.04 then
			X.rayAt = now
			local hd = Vector3.new(-math.sin(yaw), 0, -math.cos(yaw))
			local look = math.max(60, v * 0.6)
			local d = RAYC.sweep(c.pos, hd, look + RAYC.HL)
			if d < look + RAYC.HL then
				X.clear = math.min(X.clear, X.dist + d - RAYC.HL - 6 - v * 0.06)
			end
		end
	end
	if tau >= 0 and (X.dist >= X.clear - 1 or tau >= X.Tl + 0.5) then
		CINE.finishOut(c)
	end
end
function CINE.finishOut(c)
	local pos = c.pos
	pcall(CINE.flash, pos)
	if car == c then
		CINE.destroy()
	else
		pcall(function() c.model:Destroy() end)
	end
end
function CINE.step(c, dt)
	local X = c.cine
	if not X then return end
	if X.kind == "in" then
		CINE.stepIn(c, X, dt)
	else
		CINE.stepOut(c, X, dt)
	end
end
function CINE.abort(c)
	local X = c.cine
	if not X then return end
	if X.kind == "in" then
		CINE.finishIn(c)
	else
		if car == c then
			CINE.destroy()
		else
			pcall(function() c.model:Destroy() end)
		end
	end
end
local function despawnCar()
	if not car then return end
	local c = car
	if c.cine then
		if c.cine.kind == "in" then CINE.destroy() end
		return
	end
	if CINE.startOut(c) then return end
	CINE.destroy()
end
function PERF.spawnNow()
	local ch, hum, rpart = charParts()
	if not ch then return end
	if car then CINE.destroy() end
	local tBuild = os.clock()
	local c = buildCar()
	if PERF.abort or not ch.Parent then
		pcall(function() c.model:Destroy() end)
		return
	end
	c._born = os.clock()
	pcall(PERF.noShadowRefl, c)
	do
		local PF = Config.Perf
		if PF and PF.Log then
			local mdl, dtB = c.model, os.clock() - tBuild
			task.defer(function()
				local nP, nSh, nW = 0, 0, 0
				for _, d in ipairs(mdl:GetDescendants()) do
					if d:IsA("BasePart") then
						nP = nP + 1
						if d.CastShadow then nSh = nSh + 1 end
					elseif d:IsA("JointInstance") or d:IsA("WeldConstraint") then
						nW = nW + 1
					end
				end
				print(string.format("[CHARGER-PERF] spawn %.2fs | partes=%d | com sombra=%d | solda=%d", dtB, nP, nSh, nW))
			end)
		end
	end
	local look = camera and camera.CFrame.LookVector or rpart.CFrame.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	if flat.Magnitude < 0.05 then flat = Vector3.new(0, 0, -1) end
	flat = flat.Unit
	local origin = rpart.Position + flat * Config.SpawnDistance * S
	refreshFilter()
	local res = workspace:Raycast(origin + Vector3.new(0, 60, 0), Vector3.new(0, -200, 0), rp)
	local gy = res and res.Position.Y or (rpart.Position.Y - 3)
	c.pos = Vector3.new(origin.X, gy, origin.Z)
	c.yaw = math.atan2(-flat.X, -flat.Z)
	c.vel = Vector3.zero
	c.vy = 0
	c.vyG = 0
	c.up = Vector3.yAxis
	c.grounded = true
	c.mode = "P"
	c.parkPending = false
	c.notch, c.notchT = 0, 0
	c.steer = 0
	c.leanP, c.leanR = 0, 0
	c.rkP, c.rkPV, c.rkR, c.rkRV, c.landPend = 0, 0, 0, 0, nil
	c.susY, c.susV = 0, 0
	c.rpm = 0
	c.vF, c.vR = 0, 0
	c.maxD = R(34)
	c.throttle, c.brakePed = 0, 0
	c.lamps = Config.HeadlightsOnStart == true
	c.lampObjs = c.lampList
	c.lastSk = {}
	c.hits = {}
	c.lastSafe = c.pos + Vector3.new(0, 3, 0)
	c.cf = CFrame.new(c.pos)
	c.driver = false
	car = c
	c.root.CFrame = CFrame.new(c.pos)
	c.model.Parent = workspace
	buildIgnition(c)
	pcall(HOOD.T.fill, c)
	task.defer(function()
		pcall(Config.Damage.collect, c)
		pcall(Config.Damage.collectLoose, c)
		pcall(Config.Damage.points, c)
	end)
	if not Config._sndPre then
		Config._sndPre = true
		task.spawn(function()
			local list = {}
			for _, id in ipairs({ Config.SoundLand, "rbxasset://sounds/impact_explosion_03.mp3" }) do
				if id then
					local s = Instance.new("Sound")
					s.SoundId = id
					list[#list + 1] = s
				end
			end
			pcall(function() game:GetService("ContentProvider"):PreloadAsync(list) end)
			for _, s in ipairs(list) do s:Destroy() end
		end)
	end
	refreshFilter()
	do
		local pos0, yaw0 = c.pos, c.yaw
		local okIn, started = pcall(CINE.startIn, c)
		if not okIn or not started then
			c.cine = nil
			c.pos, c.yaw = pos0, yaw0
			c.vel = Vector3.zero
			c.mode, c.engineOn, c.throttle, c.lamps = "P", false, 0, Config.HeadlightsOnStart == true
			c.smokeMul = nil
			pcall(CINE.smokeStyle, c, false)
			c.root.CFrame = CFrame.new(pos0)
			c._lw = nil
		end
	end
	if Config.EngineSoundId then
		pcall(function()
			local s = Instance.new("Sound")
			s.SoundId = Config.EngineSoundId
			s.Looped = true
			s.Volume = 0
			s.RollOffMaxDistance = 120
			cabinAttach(s)
			s.Parent = c.root
			s:Play()
			c.engine = s
		end)
	end
	pcall(function()
		local function loop(id)
			local sd = Instance.new("Sound")
			sd.SoundId = id
			sd.Looped = true
			sd.Volume = 0
			sd.RollOffMinDistance = 30
			sd.RollOffMaxDistance = 200
			cabinAttach(sd)
			sd.Parent = c.root
			sd:Play()
			return sd
		end
		c.snd = {
			idle = loop(Config.SoundIdle),
			cruise = loop(Config.SoundDrive),
			run = loop(Config.SoundRun),
			skid = loop(Config.SoundSkid),
		}
	end)
	playSound(Config.SoundEquip, 0.6)
end
local function spawnCar()
	if not (Config.Perf and Config.Perf.AsyncBuild) then return PERF.spawnNow() end
	if PERF.spawning then return end
	PERF.spawning = true
	task.spawn(function()
		local ok, err = pcall(PERF.spawnNow)
		PERF.spawning = false
		if not ok then warn("[Charger] erro no spawn: " .. tostring(err)) end
	end)
end
local ACC = Color3.fromRGB(80, 170, 255)
local WHITE = Color3.fromRGB(240, 244, 250)
local HUDRED = Color3.fromRGB(255, 70, 70)
local GREEN = Color3.fromRGB(90, 235, 130)
local AMBER = Color3.fromRGB(255, 190, 70)
local PANEL = Color3.fromRGB(10, 14, 20)
local METALC = Color3.fromRGB(150, 160, 172)
local DIMC = Color3.fromRGB(40, 52, 66)
local FONT = Enum.Font.GothamBold
local gui = Instance.new("ScreenGui")
gui.Name = "ChargerHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 50
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
parentGui(gui)
local function frame(parent, x, y, w, h, color, transp, corner)
	local f = Instance.new("Frame")
	f.BorderSizePixel = 0
	f.Position = UDim2.fromOffset(x, y)
	f.Size = UDim2.fromOffset(w, h)
	f.BackgroundColor3 = color or PANEL
	f.BackgroundTransparency = transp or 0
	if corner then
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, corner)
		c.Parent = f
	end
	f.Parent = parent
	return f
end
local function stroke(o, th, color, tr)
	local s = Instance.new("UIStroke")
	s.Thickness = th
	s.Color = color
	s.Transparency = tr or 0
	s.Parent = o
	return s
end
local function label(parent, txt, size, color, x, y, w, h, align)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Position = UDim2.fromOffset(x, y)
	t.Size = UDim2.fromOffset(w, h)
	t.Text = txt
	t.TextSize = size
	t.TextColor3 = color
	t.Font = FONT
	t.TextXAlignment = align or Enum.TextXAlignment.Center
	t.TextYAlignment = Enum.TextYAlignment.Center
	t.Parent = parent
	return t
end
local function button(parent, txt, size, x, y, w, h, color, textColor)
	local b = Instance.new("TextButton")
	b.AutoButtonColor = false
	b.BorderSizePixel = 0
	b.Position = UDim2.fromOffset(x, y)
	b.Size = UDim2.fromOffset(w, h)
	b.BackgroundColor3 = color or PANEL
	b.BackgroundTransparency = 0.12
	b.Text = txt
	b.TextSize = size
	b.TextColor3 = textColor or WHITE
	b.Font = FONT
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 8)
	c.Parent = b
	stroke(b, 1.5, ACC, 0.35)
	b.Parent = parent
	return b
end
local function isPress(i)
	return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end
local scalers = {}
local function addScale(f, mult)
	local u = Instance.new("UIScale")
	u.Parent = f
	scalers[#scalers + 1] = { u = u, m = mult or 1 }
end
local function updateScale()
	local vp = camera and camera.ViewportSize or Vector2.new(800, 380)
	local s = math.clamp(math.min(vp.X / 820, vp.Y / 380), 0.75, 1.25)
	for _, e in ipairs(scalers) do e.u.Scale = s * e.m end
end
local levers = {}
local function makeLever(parent, x, y, w, h, title, labels, onPick)
	local n = #labels
	local L = { n = n, idx = 1 }
	local rootF = frame(parent, x, y, w, h, PANEL, 1)
	label(rootF, title, 9, METALC, 0, 0, w, 12)
	local top, bot = 36, h - 20
	local step = (bot - top) / (n - 1)
	local function yOf(i) return top + (i - 1) * step end
	local bez = frame(rootF, 3, top - 20, 24, (bot - top) + 40, Color3.fromRGB(30, 38, 48), 0, 12)
	stroke(bez, 2, METALC, 0.2)
	frame(rootF, 10, top - 12, 10, (bot - top) + 24, Color3.fromRGB(4, 6, 8), 0, 5)
	L.dots, L.lbls = {}, {}
	for i = 1, n do
		L.dots[i] = frame(rootF, 12, yOf(i) - 3, 6, 6, DIMC, 0, 3)
		L.lbls[i] = label(rootF, labels[i], 13, WHITE, 30, yOf(i) - 8, 24, 16, Enum.TextXAlignment.Left)
	end
	local knob = frame(rootF, 0, 0, 26, 26, METALC, 0, 13)
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.Position = UDim2.fromOffset(15, yOf(1))
	knob.ZIndex = 5
	stroke(knob, 2, Color3.fromRGB(18, 20, 24), 0)
	local ktxt = label(knob, labels[1], 12, Color3.fromRGB(10, 14, 20), 0, 0, 26, 26)
	ktxt.ZIndex = 6
	local curY, goal = yOf(1), yOf(1)
	local dragging, dragInput, lastPick = false, nil, nil
	local zone = Instance.new("TextButton")
	zone.BackgroundTransparency = 1
	zone.Text = ""
	zone.AutoButtonColor = false
	zone.Position = UDim2.fromOffset(0, 12)
	zone.Size = UDim2.fromOffset(w, h - 12)
	zone.ZIndex = 8
	zone.Parent = rootF
	local function pointer(input)
		local inset = gui.IgnoreGuiInset and GuiService:GetGuiInset().Y or 0
		local sc = rootF.AbsoluteSize.Y / h
		if sc <= 0 then sc = 1 end
		local yy = (input.Position.Y + inset - rootF.AbsolutePosition.Y) / sc
		return (yy - top) / step + 1
	end
	local function drag(input)
		local v = math.clamp(pointer(input), 1, n)
		goal = yOf(1) + (v - 1) * step
		local r = math.floor(v + 0.5)
		if r ~= lastPick then
			lastPick = r
			onPick(r)
		end
	end
	track(zone.InputBegan:Connect(function(i)
		if not isPress(i) then return end
		dragging = true
		dragInput = i
		lastPick = nil
		drag(i)
	end))
	track(UIS.InputChanged:Connect(function(i)
		if dragging and (i == dragInput or i.UserInputType == Enum.UserInputType.MouseMovement) then drag(i) end
	end))
	track(UIS.InputEnded:Connect(function(i)
		if dragging and (i == dragInput or isPress(i)) then
			dragging = false
			dragInput = nil
			goal = yOf(L.idx)
		end
	end))
	function L.set(idx)
		if idx == L.idx and not L.force then
			if not dragging then goal = yOf(idx) end
			return
		end
		L.idx = idx
		if not dragging then goal = yOf(idx) end
		for i = 1, n do
			L.dots[i].BackgroundColor3 = (i == idx) and ACC or DIMC
			L.lbls[i].TextColor3 = (i == idx) and ACC or WHITE
		end
		ktxt.Text = labels[idx]
	end
	function L.tick()
		curY = curY + (goal - curY) * 0.35
		knob.Position = UDim2.fromOffset(15, curY)
	end
	L.root = rootF
	function L.isDragging() return dragging end
	L.idx = 0
	L.set(1)
	levers[#levers + 1] = L
	return L
end
local leftF = frame(gui, 0, 0, 120, 114, PANEL, 1)
leftF.AnchorPoint = Vector2.new(0, 0.5)
leftF.Position = UDim2.new(0, 10, 0.5, -20)
addScale(leftF)
local HX = { anim = {} }
do
	function HX.line(parent, x1, y1, x2, y2, th, col)
		local dx, dy = x2 - x1, y2 - y1
		local len = math.sqrt(dx * dx + dy * dy)
		local f = Instance.new("Frame")
		f.BorderSizePixel = 0
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.fromOffset((x1 + x2) / 2, (y1 + y2) / 2)
		f.Size = UDim2.fromOffset(len + th * 0.6, th)
		f.Rotation = math.deg(math.atan2(dy, dx))
		f.BackgroundColor3 = col
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(1, 0)
		c.Parent = f
		f.Parent = parent
		return f
	end
	function HX.circ(parent, x, y, d, col, tr)
		local f = Instance.new("Frame")
		f.BorderSizePixel = 0
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.fromOffset(x, y)
		f.Size = UDim2.fromOffset(d, d)
		f.BackgroundColor3 = col
		f.BackgroundTransparency = tr or 0
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(1, 0)
		c.Parent = f
		f.Parent = parent
		return f
	end
	function HX.bez(p0, p1, p2, p3, n)
		local pts = {}
		for i = 0, n do
			local t = i / n
			local u = 1 - t
			pts[#pts + 1] = {
				u * u * u * p0[1] + 3 * u * u * t * p1[1] + 3 * u * t * t * p2[1] + t * t * t * p3[1],
				u * u * u * p0[2] + 3 * u * u * t * p1[2] + 3 * u * t * t * p2[2] + t * t * t * p3[2],
			}
		end
		return pts
	end
	function HX.shell(parent, x, y, w, h, caption)
		local b = Instance.new("TextButton")
		b.AutoButtonColor = false
		b.BorderSizePixel = 0
		b.Text = ""
		b.ClipsDescendants = true
		b.Position = UDim2.fromOffset(x, y)
		b.Size = UDim2.fromOffset(w, h)
		b.BackgroundTransparency = 1
		local cr = Instance.new("UICorner")
		cr.CornerRadius = UDim.new(0, 11)
		cr.Parent = b
		local st = stroke(b, 1.6, METALC, 1)
		local sc = Instance.new("UIScale")
		sc.Parent = b
		local ic = Instance.new("Frame")
		ic.BackgroundTransparency = 1
		ic.BorderSizePixel = 0
		ic.Size = UDim2.fromOffset(w, caption and (h - 14) or h)
		ic.ZIndex = 3
		ic.Parent = b
		if caption then
			local lb = label(b, caption, 9, METALC, 0, h - 15, w, 12)
			lb.ZIndex = 3
		end
		b.Parent = parent
		local T = { b = b, ic = ic, st = st, active = false }
		local hover = false
		local function paint(scale)
			TweenService:Create(sc, TweenInfo.new(0.12, Enum.EasingStyle.Quad), { Scale = scale }):Play()
		end
		function T.setActive(on)
			T.active = on and true or false
			paint(1)
		end
		track(b.MouseEnter:Connect(function()
			hover = true
			paint(1.06)
		end))
		track(b.MouseLeave:Connect(function()
			hover = false
			paint(1)
		end))
		track(b.InputBegan:Connect(function(i)
			if isPress(i) then paint(0.92) end
		end))
		track(b.InputEnded:Connect(function(i)
			if isPress(i) then paint(hover and 1.06 or 1) end
		end))
		return T
	end
end
local enterT = HX.shell(leftF, 0, 76, 118, 40)
local enterBtn = enterT.b
enterBtn.Visible = false
do
	local ic = enterT.ic
	local OUT = Color3.fromRGB(205, 214, 226)
	HX.line(ic, 26, 9, 36, 9, 2.6, OUT)
	HX.line(ic, 36, 9, 36, 31, 2.6, OUT)
	HX.line(ic, 36, 31, 26, 31, 2.6, OUT)
	local ag = Instance.new("Frame")
	ag.BackgroundTransparency = 1
	ag.BorderSizePixel = 0
	ag.Size = UDim2.fromOffset(118, 40)
	ag.Parent = ic
	local al = {
		HX.line(ag, 8, 20, 28, 20, 2.8, GREEN),
		HX.line(ag, 21, 13, 28, 20, 2.8, GREEN),
		HX.line(ag, 28, 20, 21, 27, 2.8, GREEN),
	}
	label(ic, "ENTRAR", 13, WHITE, 44, 4, 54, 32, Enum.TextXAlignment.Left)
	local chip = frame(ic, 98, 12, 16, 16, Color3.fromRGB(10, 14, 20), 1, 5)
	local chs = stroke(chip, 1.6, GREEN, 0)
	label(chip, "F", 11, GREEN, 0, 0, 16, 16)
	HX.anim[#HX.anim + 1] = function(t)
		local p = (t * 0.9) % 1
		ag.Position = UDim2.fromOffset(p * 10 - 4, 0)
		local tr = 0
		if p > 0.65 then tr = (p - 0.65) / 0.35 elseif p < 0.15 then tr = (0.15 - p) / 0.15 end
		for _, l in ipairs(al) do l.BackgroundTransparency = tr end
		chs.Transparency = 0.15 + 0.4 * (0.5 + 0.5 * math.sin(t * 5))
	end
end
do
	local hb = HX.shell(leftF, 0, 76, 118, 40)
	HX.hoodBtn = hb.b
	hb.b.Visible = false
	local ic = hb.ic
	local OUT = Color3.fromRGB(205, 214, 226)
	HX.line(ic, 8, 27, 34, 27, 2.6, OUT)
	HX.line(ic, 34, 27, 34, 17, 2.6, OUT)
	HX.line(ic, 34, 17, 12, 8, 2.6, GREEN)
	label(ic, "CAP\u{D4}", 13, WHITE, 44, 4, 54, 32, Enum.TextXAlignment.Left)
	local chip = frame(ic, 98, 12, 16, 16, Color3.fromRGB(10, 14, 20), 1, 5)
	stroke(chip, 1.6, GREEN, 0)
	label(chip, "G", 11, GREEN, 0, 0, 16, 16)
end
do
	local tb = HX.shell(leftF, 0, 76, 118, 40)
	HX.trunkBtn = tb.b
	tb.b.Visible = false
	local ic = tb.ic
	local OUT = Color3.fromRGB(205, 214, 226)
	HX.line(ic, 8, 27, 34, 27, 2.6, OUT)
	HX.line(ic, 8, 27, 8, 17, 2.6, OUT)
	HX.line(ic, 8, 17, 30, 8, 2.6, GREEN)
	label(ic, "MALA", 13, WHITE, 44, 4, 54, 32, Enum.TextXAlignment.Left)
	local chip = frame(ic, 98, 12, 16, 16, Color3.fromRGB(10, 14, 20), 1, 5)
	stroke(chip, 1.6, GREEN, 0)
	label(chip, "H", 11, GREEN, 0, 0, 16, 16)
end
function HX.nearZone(c)
	local _, _, rpart = charParts()
	if not rpart or not c or not c.root then return nil end
	local lp = c.root.CFrame:PointToObjectSpace(rpart.Position) / S
	if lp.X >= -11.5 and lp.X <= -2.4 and lp.Z >= -6 and lp.Z <= 8 then return "door" end
	if lp.Z <= -8.6 and lp.Z >= -19 and math.abs(lp.X) <= 5.5 then return "front" end
	if lp.Z >= 8.6 and lp.Z <= 19 and math.abs(lp.X) <= 5.5 then return "rear" end
	return nil
end
function HX.toggleHood(c)
	if not c or c.driver then return end
	c.hoodT = (c.hoodT == 1) and 0 or 1
	playSound(c.hoodT == 1 and Config.SoundDoorOpen or Config.SoundDoorClose, 0.6)
end
function HX.toggleTrunk(c)
	if not c or c.driver then return end
	c.trunkT = (c.trunkT == 1) and 0 or 1
	playSound(c.trunkT == 1 and Config.SoundDoorOpen or Config.SoundDoorClose, 0.6)
end
local K = { alive = true }
do
	local KEYDIR = "CHARGER_SCRIPT"
	local keyTpl, keyAxis, keyTried = nil, Vector3.zAxis, false
	local keyTool = nil
	local function keyPath(name)
		pcall(function()
			if makefolder and isfolder then
				if not isfolder(KEYDIR) then makefolder(KEYDIR) end
				if not isfolder(KEYDIR .. "/modelos") then makefolder(KEYDIR .. "/modelos") end
			end
		end)
		return KEYDIR .. "/modelos/" .. name
	end
	local function fromDisk(id)
		assert(writefile and readfile and isfile and getcustomasset)
		local path = keyPath(tostring(id) .. ".rbxm")
		for tentativa = 1, 2 do
			if not isfile(path) then
				local data = game:HttpGet("https://assetdelivery.roblox.com/v1/asset/?id=" .. tostring(id))
				assert(type(data) == "string" and #data > 100)
				writefile(path, data)
			end
			local okO, objs = pcall(function() return game:GetObjects(getcustomasset(path)) end)
			if okO and type(objs) == "table" and objs[1] then return objs[1] end
			if delfile then pcall(delfile, path) end
			if tentativa == 2 then error(0) end
		end
	end
	local function fetchModel(id)
		local lastErr = "desconhecido"
		for attempt = 1, 3 do
			local okD, m = pcall(fromDisk, id)
			if okD and m then return m end
			if not okD then lastErr = tostring(m) end
			local okG, objs = pcall(function() return game:GetObjects("rbxassetid://" .. tostring(id)) end)
			if okG and type(objs) == "table" and objs[1] then return objs[1] end
			if not okG then lastErr = tostring(objs) end
			if attempt < 3 then task.wait(1) end
		end
		return nil, lastErr
	end
	local function fallbackKey()
		local L = Config.KeyLength
		local h = Instance.new("Part")
		h.Name = "Handle"
		h.Size = Vector3.new(0.22, 0.22, L)
		h.Material = Enum.Material.Neon
		h.Color = ACC
		h.Anchored = false
		h.CanCollide = false
		h.CanQuery = false
		h.CanTouch = false
		h.Massless = true
		local function piece(size, off, shape)
			local q = Instance.new("Part")
			q.Size = size
			q.Shape = shape or Enum.PartType.Block
			q.Material = Enum.Material.Neon
			q.Color = ACC
			q.CanCollide = false
			q.CanQuery = false
			q.CanTouch = false
			q.Massless = true
			q.CFrame = h.CFrame * CFrame.new(off)
			local w = Instance.new("WeldConstraint")
			w.Part0 = h
			w.Part1 = q
			w.Parent = q
			q.Parent = h
		end
		piece(Vector3.new(0.7, 0.7, 0.7), Vector3.new(0, 0, -L / 2), Enum.PartType.Ball)
		piece(Vector3.new(0.5, 0.2, 0.2), Vector3.new(0.3, 0, L / 2 - 0.1))
		piece(Vector3.new(0.4, 0.2, 0.2), Vector3.new(0.25, 0, L / 2 - 0.4))
		keyAxis = Vector3.zAxis
		return h
	end
	local function loadTemplate()
		if keyTried then return keyTpl end
		keyTried = true
		local id = Config.KeyAccessoryId
		if id then
			local model, err = fetchModel(id)
			if model then
				local h
				if model:IsA("BasePart") then
					h = model
				else
					h = model:FindFirstChild("Handle", true) or model:FindFirstChildWhichIsA("BasePart", true)
				end
				if h then
					local c = h:Clone()
					pcall(function() model:Destroy() end)
					for _, d in ipairs(c:GetDescendants()) do
						if d:IsA("Attachment") or d:IsA("Weld") or d:IsA("WeldConstraint") or d:IsA("Script")
							or d:IsA("LocalScript") or d:IsA("ModuleScript") or d:IsA("Motor6D") or d:IsA("Sound")
							or d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") or d:IsA("Fire") or d:IsA("Smoke")
							or d:IsA("Sparkles") or d:IsA("PointLight") or d:IsA("SpotLight") or d:IsA("SurfaceLight") or d:IsA("Highlight") then
							d:Destroy()
						end
					end
					c.Name = "Handle"
					c.Anchored = false
					c.CanCollide = false
					c.CanQuery = false
					c.CanTouch = false
					c.Massless = true
					c.CastShadow = true
					local sz = c.Size
					local f = Config.KeyLength / math.max(math.max(sz.X, sz.Y, sz.Z), 0.01)
					c.Size = sz * f
					local sm = c:FindFirstChildOfClass("SpecialMesh")
					if sm then sm.Scale = sm.Scale * f end
					local ns = c.Size
					if ns.X >= ns.Y and ns.X >= ns.Z then
						keyAxis = Vector3.xAxis
					elseif ns.Y >= ns.Z then
						keyAxis = Vector3.yAxis
					else
						keyAxis = Vector3.zAxis
					end
					keyTpl = c
					return c
				end
				pcall(function() model:Destroy() end)
			else
			end
		end
		keyTpl = fallbackKey()
		return keyTpl
	end
	local slotBtn = Instance.new("TextButton")
	slotBtn.Name = "Slot_ChaveDoCharger"
	slotBtn.AutoButtonColor = false
	slotBtn.BorderSizePixel = 0
	slotBtn.BackgroundTransparency = 1
	slotBtn.Text = ""
	slotBtn.AnchorPoint = Vector2.new(0.5, 0.5)
	slotBtn.Position = UDim2.fromOffset(28, 28)
	slotBtn.Size = UDim2.fromOffset(52, 52)
	do
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, 14)
		c.Parent = slotBtn
	end
	local slotStroke = stroke(slotBtn, 2.5, ACC, 0.1)
	slotBtn.Parent = leftF
	local slotIcon = Instance.new("TextLabel")
	slotIcon.BackgroundTransparency = 1
	slotIcon.Size = UDim2.fromScale(1, 1)
	slotIcon.Text = Config.KeyIcon
	slotIcon.TextSize = 26
	slotIcon.Parent = slotBtn
	if Config.KeyAccessoryId then
		local img = Instance.new("ImageLabel")
		img.Name = "KeyThumb"
		img.BackgroundTransparency = 1
		img.AnchorPoint = Vector2.new(0.5, 0.5)
		img.Position = UDim2.fromScale(0.5, 0.5)
		img.Size = UDim2.new(1, -10, 1, -10)
		img.ScaleType = Enum.ScaleType.Fit
		img.Visible = false
		img.Image = "rbxthumb://type=Asset&id=" .. tostring(Config.KeyAccessoryId) .. "&w=150&h=150"
		img.Parent = slotBtn
		task.spawn(function()
			for _ = 1, 24 do
				if not (K.alive and img.Parent) then return end
				if img.IsLoaded then
					img.Visible = true
					slotIcon.Visible = false
					return
				end
				task.wait(0.25)
			end
		end)
	end
	label(leftF, "CHAVE  (M)", 9, METALC, 0, 56, 56, 12)
	local keyLast = 0
	local function keyUse()
		local ch = charParts()
		if not ch then return end
		if car and car.driver then
			return
		end
		if os.clock() - keyLast < Config.KeyCooldown then return end
		keyLast = os.clock()
		pcall(function()
			TweenService:Create(slotBtn, TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, true),
				{ Size = UDim2.fromOffset(60, 60) }):Play()
		end)
		if car then
			if not AUTO.tryCall(true) then despawnCar() end
		else
			spawnCar()
		end
	end
	local function setupKey()
		local ch, hum = charParts()
		if not ch then return end
		local backpack = player:FindFirstChildOfClass("Backpack") or player:WaitForChild("Backpack", 10)
		if not backpack then return end
		for _, v in ipairs(backpack:GetChildren()) do
			if v.Name == Config.KeyToolName then pcall(function() v:Destroy() end) end
		end
		local old = ch:FindFirstChild(Config.KeyToolName)
		if old then pcall(function() old:Destroy() end) end
		if keyTool then pcall(function() keyTool:Destroy() end) end
		local tpl = loadTemplate()
		if not tpl then return end
		local tool = Instance.new("Tool")
		tool.Name = Config.KeyToolName
		tool.ToolTip = "Chama o Charger"
		tool.RequiresHandle = true
		tool.CanBeDropped = false
		local handle = tpl:Clone()
		handle.Name = "Handle"
		handle.Parent = tool
		local rot = CFrame.new()
		if keyAxis == Vector3.xAxis then
			rot = CFrame.Angles(0, math.rad(90), 0)
		elseif keyAxis == Vector3.yAxis then
			rot = CFrame.Angles(math.rad(90), 0, 0)
		end
		local e = Config.KeyRotation
		tool.Grip = CFrame.new(Config.KeyGrip) * rot * CFrame.Angles(math.rad(e.X), math.rad(e.Y), math.rad(e.Z))
		tool.Activated:Connect(keyUse)
		tool.Equipped:Connect(function()
			K.keyOn = true
			slotStroke.Color = WHITE
			playSound(Config.SoundKeyEquip, 0.5)
			if not (car and car.driver) then
			end
		end)
		tool.Unequipped:Connect(function()
			K.keyOn = false
			slotStroke.Color = ACC
		end)
		pcall(function() tool.Parent = backpack end)
		keyTool = tool
	end
	track(slotBtn.Activated:Connect(function()
		local ch, hum = charParts()
		if not (ch and hum and keyTool) then return end
		pcall(function()
			if keyTool.Parent == ch then hum:UnequipTools() else hum:EquipTool(keyTool) end
		end)
	end))
	track(player.CharacterAdded:Connect(function()
		task.wait(0.8)
		if K.alive and keyTpl then setupKey() end
	end))
	task.spawn(function()
		pcall(loadTemplate)
		if K.alive then setupKey() end
		while K.alive do
			task.wait(1)
			local bp, ch = player:FindFirstChildOfClass("Backpack"), player.Character
			if keyTool and bp and ch and keyTool.Parent ~= bp and keyTool.Parent ~= ch then
				pcall(function() keyTool.Parent = bp end)
			end
		end
	end)
	function K.destroy()
		K.alive = false
		if keyTool then pcall(function() keyTool:Destroy() end) end
	end
end
local gaugeF = frame(gui, 0, 0, 284, 140, PANEL, 1)
gaugeF.AnchorPoint = Vector2.new(0, 0)
gaugeF.Position = UDim2.new(0, 10, 0, 56)
addScale(gaugeF, 0.55)
local CLU = { D = 140 }
local FACEC = Color3.fromRGB(9, 11, 15)
local CHROME = Color3.fromRGB(168, 176, 188)
local function dial(cx, vmax, majorStep, minorStep, labelDiv, redFrom, caption)
	local D = CLU.D
	local R = D / 2
	local face = frame(gaugeF, cx - R, 0, D, D, FACEC, 0, R)
	local st = stroke(face, 3, CHROME, 0.1)
	local inner = frame(face, 8, 8, D - 16, D - 16, FACEC, 1, R - 8)
	stroke(inner, 1, ACC, 0.65)
	local nMinor = math.floor(vmax / minorStep + 0.5)
	for i = 0, nMinor do
		local v = i * minorStep
		local a = -135 + 270 * v / vmax
		local major = math.abs(v / majorStep - math.floor(v / majorStep + 0.5)) < 1e-6
		local red = redFrom and v >= redFrom
		local len = major and 11 or 6
		local rr = R - 5 - len / 2
		local t = frame(gaugeF, 0, 0, major and 2.5 or 1.5, len, red and HUDRED or WHITE, 0)
		t.AnchorPoint = Vector2.new(0.5, 0.5)
		t.Position = UDim2.fromOffset(cx + math.sin(math.rad(a)) * rr, R - math.cos(math.rad(a)) * rr)
		t.Rotation = a
		t.ZIndex = 2
		if major then
			local lr = R - 27
			local l = label(gaugeF, tostring(math.floor(v / labelDiv + 0.5)), 10, red and HUDRED or WHITE, cx + math.sin(math.rad(a)) * lr - 14, R - math.cos(math.rad(a)) * lr - 7, 28, 14)
			l.ZIndex = 2
		end
	end
	local cap = label(gaugeF, caption, 8, METALC, cx - 35, R + 24, 70, 10)
	cap.ZIndex = 2
	local nc = frame(gaugeF, cx - R, 0, D, D, PANEL, 1)
	nc.ZIndex = 4
	nc.Rotation = -135
	local nd = frame(nc, R - 1.5, 9, 3, R - 9, HUDRED, 0, 1)
	nd.ZIndex = 4
	local tl = frame(nc, R - 1.5, R, 3, 16, HUDRED, 0, 1)
	tl.ZIndex = 4
	local hb = frame(gaugeF, cx - 8, R - 8, 16, 16, CHROME, 0, 8)
	hb.ZIndex = 5
	local hb2 = frame(hb, 4, 4, 8, 8, FACEC, 0, 4)
	hb2.ZIndex = 5
	return nc, st
end
local needleT, tachStroke = dial(70, 8000, 1000, 500, 1000, 6500, "RPM x1000")
local needleC = dial(214, 280, 40, 10, 1, nil, "KM/H")
local rightF = frame(gui, 0, 0, 206, 176, PANEL, 1)
rightF.AnchorPoint = Vector2.new(1, 1)
rightF.Position = UDim2.new(1, -8, 1, -12)
addScale(rightF)
local shifter
do
	local GW, GH = 118, 176
	local GLX = { 18, 46, 74, 102 }
	local GTOP, GMID, GBOT = 40, 92, 144
	local GSLOTS = {
		{ id = "P", lane = 1, y = GTOP, txt = "P", col = HUDRED },
		{ id = "N", lane = 1, y = GMID, txt = "N", col = WHITE },
		{ id = "R", lane = 1, y = GBOT, txt = "R", col = AMBER },
		{ id = 1, lane = 2, y = GTOP, txt = "1", col = GREEN },
		{ id = 2, lane = 2, y = GBOT, txt = "2", col = GREEN },
		{ id = 3, lane = 3, y = GTOP, txt = "3", col = GREEN },
		{ id = 4, lane = 3, y = GBOT, txt = "4", col = GREEN },
		{ id = 5, lane = 4, y = GTOP, txt = "5", col = GREEN },
	}
	local function slotIndexOf(mode, g)
		if mode == "D" then
			for i, s in ipairs(GSLOTS) do
				if s.id == g then return i end
			end
		end
		for i, s in ipairs(GSLOTS) do
			if s.id == mode then return i end
		end
		return 1
	end
	local function pick(s)
		if s.id == "P" or s.id == "N" or s.id == "R" then
			setMode(s.id)
		elseif setMode("D") then
			setGear(s.id)
		end
	end
	local rootF = frame(rightF, 0, 0, GW, GH, PANEL, 1)
	label(rootF, "CAMBIO", 9, METALC, 0, 0, GW, 12)
	local function groove(x, y, w, h, col, z)
		local g = frame(rootF, x, y, w, h, col, 0, math.min(w, h) / 2)
		g.ZIndex = z
		return g
	end
	local RIM = Color3.fromRGB(78, 90, 106)
	local DEEP = Color3.fromRGB(5, 7, 10)
	for i = 1, 4 do
		local bot = (i == 4) and GMID or GBOT
		groove(GLX[i] - 9, GTOP - 9, 18, bot - GTOP + 18, RIM, 1)
	end
	groove(GLX[1] - 9, GMID - 9, GLX[4] - GLX[1] + 18, 18, RIM, 1)
	for i = 1, 4 do
		local bot = (i == 4) and GMID or GBOT
		groove(GLX[i] - 7, GTOP - 7, 14, bot - GTOP + 14, DEEP, 2)
	end
	groove(GLX[1] - 7, GMID - 7, GLX[4] - GLX[1] + 14, 14, DEEP, 2)
	local rt = label(rootF, "R/T", 11, HUDRED, 88, GBOT - 8, 28, 16)
	rt.ZIndex = 3
	local dots, lbls = {}, {}
	for i, s in ipairs(GSLOTS) do
		local x = GLX[s.lane]
		local d = HX.circ(rootF, x, s.y, 7, DIMC, 0)
		d.ZIndex = 3
		dots[i] = d
		local ly, lx, lw = s.y - 22, x - 12, 24
		if s.y == GTOP then
			ly = s.y - 26
		elseif s.y == GBOT then
			ly = s.y + 15
		end
		if s.id == "N" then
			lx, lw = x + 9, 10
		end
		local lb = label(rootF, s.txt, 11, s.col, lx, ly, lw, 12)
		lb.ZIndex = 3
		lb.TextTransparency = 0.45
		lbls[i] = lb
	end
	local knob = Instance.new("Frame")
	knob.BorderSizePixel = 0
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.Size = UDim2.fromOffset(28, 28)
	knob.Position = UDim2.fromOffset(GLX[1], GTOP)
	knob.BackgroundColor3 = Color3.fromRGB(235, 240, 246)
	knob.ZIndex = 6
	do
		local kc = Instance.new("UICorner")
		kc.CornerRadius = UDim.new(1, 0)
		kc.Parent = knob
		local kg = Instance.new("UIGradient")
		kg.Rotation = 45
		kg.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(120, 132, 148))
		kg.Parent = knob
		stroke(knob, 2, Color3.fromRGB(14, 17, 22), 0)
	end
	knob.Parent = rootF
	local ks = Instance.new("UIScale")
	ks.Parent = knob
	local ring = Instance.new("Frame")
	ring.BackgroundTransparency = 1
	ring.BorderSizePixel = 0
	ring.AnchorPoint = Vector2.new(0.5, 0.5)
	ring.Position = UDim2.fromScale(0.5, 0.5)
	ring.Size = UDim2.fromScale(1.3, 1.3)
	do
		local rc = Instance.new("UICorner")
		rc.CornerRadius = UDim.new(1, 0)
		rc.Parent = ring
	end
	local ringStroke = stroke(ring, 2, HUDRED, 0.5)
	ring.Parent = knob
	local hl = HX.circ(knob, 9, 8, 7, WHITE, 0.55)
	hl.ZIndex = 7
	local ktxt = label(knob, "P", 14, Color3.fromRGB(10, 14, 20), 0, 0, 28, 28)
	ktxt.ZIndex = 8
	local curX, curY = GLX[1], GTOP
	local gx, gy = curX, curY
	local dragging, dragInput, lastPick = false, nil, nil
	local shownIdx = nil
	local tilt, lastX = 0, curX
	local L = { idx = 1 }
	local function laneNear(x)
		local best, bd = 1, 1e9
		for i = 1, 4 do
			local d = math.abs(x - GLX[i])
			if d < bd then best, bd = i, d end
		end
		return best, bd
	end
	local function maxYOf(l)
		return l == 4 and GMID or GBOT
	end
	local function pointer(input)
		local inset = gui.IgnoreGuiInset and GuiService:GetGuiInset().Y or 0
		local sc = rootF.AbsoluteSize.Y / GH
		if sc <= 0 then sc = 1 end
		return (input.Position.X - rootF.AbsolutePosition.X) / sc, (input.Position.Y + inset - rootF.AbsolutePosition.Y) / sc
	end
	local function toState()
		local s = GSLOTS[L.idx]
		gx, gy = GLX[s.lane], s.y
	end
	local function project(px, py)
		local bx, by, bd
		local function try(ax, ay, cx, cy)
			local dx, dy = cx - ax, cy - ay
			local t = math.clamp(((px - ax) * dx + (py - ay) * dy) / (dx * dx + dy * dy), 0, 1)
			local x, y = ax + dx * t, ay + dy * t
			local d = (x - px) ^ 2 + (y - py) ^ 2
			if not bd or d < bd then bx, by, bd = x, y, d end
		end
		local nearMid = math.abs(gy - GMID)
		if nearMid <= 10 then
			try(GLX[1], GMID, GLX[4], GMID)
		end
		for i = 1, 4 do
			local dxk = math.abs(gx - GLX[i])
			if dxk <= 0.5 or (nearMid <= 1.5 and dxk <= 10) then
				try(GLX[i], GTOP, GLX[i], maxYOf(i))
			end
		end
		if not bd then
			try(GLX[1], GMID, GLX[4], GMID)
		end
		return bx, by
	end
	local function drag(input)
		local px, py = pointer(input)
		gx, gy = project(px, py)
		curX, curY = gx, gy
		local bi, bd = nil, 1e9
		for i, s in ipairs(GSLOTS) do
			local d = math.sqrt((gx - GLX[s.lane]) ^ 2 + (gy - s.y) ^ 2)
			if d < bd then bi, bd = i, d end
		end
		if bi and bd <= 11 and bi ~= lastPick then
			lastPick = bi
			pick(GSLOTS[bi])
		end
	end
	local zone = Instance.new("TextButton")
	zone.BackgroundTransparency = 1
	zone.Text = ""
	zone.AutoButtonColor = false
	zone.Position = UDim2.fromOffset(0, 12)
	zone.Size = UDim2.fromOffset(GW, GH - 12)
	zone.ZIndex = 9
	zone.Parent = rootF
	local function grow(v)
		TweenService:Create(ks, TweenInfo.new(0.1, Enum.EasingStyle.Quad), { Scale = v }):Play()
	end
	track(zone.InputBegan:Connect(function(i)
		if not isPress(i) then return end
		dragging = true
		dragInput = i
		lastPick = nil
		toState()
		grow(1.15)
		drag(i)
	end))
	track(UIS.InputChanged:Connect(function(i)
		if dragging and (i == dragInput or i.UserInputType == Enum.UserInputType.MouseMovement) then drag(i) end
	end))
	track(UIS.InputEnded:Connect(function(i)
		if dragging and (i == dragInput or isPress(i)) then
			dragging = false
			dragInput = nil
			grow(1)
			toState()
		end
	end))
	function L.isDragging()
		return dragging
	end
	function L.setState(mode, g)
		local idx = slotIndexOf(mode, g)
		L.idx = idx
		if not dragging then toState() end
		if idx ~= shownIdx then
			shownIdx = idx
			local s = GSLOTS[idx]
			ktxt.Text = s.txt
			ringStroke.Color = s.col
			for i, d in ipairs(dots) do
				d.BackgroundColor3 = (i == idx) and GSLOTS[i].col or DIMC
			end
			for i, lb in ipairs(lbls) do
				lb.TextTransparency = (i == idx) and 0 or 0.45
			end
		end
	end
	function L.tick(t)
		if dragging then
			curX, curY = gx, gy
		elseif math.abs(curX - gx) > 1.5 then
			if math.abs(curY - GMID) > 2 then
				curY = curY + (GMID - curY) * 0.4
			else
				curY = curY + (GMID - curY) * 0.5
				curX = curX + (gx - curX) * 0.3
			end
		else
			curX = gx
			curY = curY + (gy - curY) * 0.4
		end
		knob.Position = UDim2.fromOffset(curX, curY)
		tilt = tilt + (math.clamp((curX - lastX) * 3, -18, 18) - tilt) * 0.4
		lastX = curX
		knob.Rotation = tilt
		ringStroke.Transparency = 0.45 + 0.3 * math.sin(t * 5)
		local pr = 1.28 + 0.14 * math.sin(t * 5)
		ring.Size = UDim2.fromScale(pr, pr)
	end
	L.root = rootF
	L.setState("P", 5)
	shifter = L
end
local gearLever = shifter
local PEDIDLE = Color3.fromRGB(122, 43, 43)
local PEDH = 96
local brakeBtn = Instance.new("TextButton")
brakeBtn.AutoButtonColor = false
brakeBtn.BorderSizePixel = 0
brakeBtn.AnchorPoint = Vector2.new(0.5, 1)
brakeBtn.Position = UDim2.fromOffset(166, 172)
brakeBtn.Size = UDim2.fromOffset(52, PEDH)
brakeBtn.BackgroundTransparency = 0
brakeBtn.BackgroundColor3 = Color3.fromRGB(19, 23, 29)
brakeBtn.ClipsDescendants = true
brakeBtn.Text = ""
local pedalStroke
do
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 12)
	c.Parent = brakeBtn
	pedalStroke = stroke(brakeBtn, 3, PEDIDLE, 0)
end
brakeBtn.Parent = rightF
local ribs = {}
do
	local function build()
		local CHB = Color3.fromRGB(201, 210, 221)
		local DKB = Color3.fromRGB(11, 13, 17)
		local GRB = Color3.fromRGB(123, 134, 150)
		local rod = frame(brakeBtn, 23, 12, 6, 26, GRB, 0, 2)
		HX.circ(brakeBtn, 26, 9, 12, CHB, 0)
		HX.circ(brakeBtn, 26, 9, 5, DKB, 0)
		local padG = Instance.new("Frame")
		padG.BackgroundTransparency = 1
		padG.BorderSizePixel = 0
		padG.Size = UDim2.fromScale(1, 1)
		padG.Parent = brakeBtn
		local rim = frame(padG, 6, 38, 40, 54, CHB, 0, 6)
		frame(padG, 9, 41, 34, 48, DKB, 0, 4)
		for i = 1, 5 do
			ribs[i] = frame(padG, 12, 47 + 9 * (i - 1), 28, 4, CHB, 0, 2)
		end
		local heat = 0
		function HX.brakeFx(c, dt)
			local want = (c.notch > 0 or (c.brakePed or 0) > 0 or held.brakeUi) and 1 or 0
			heat = heat + (want - heat) * math.min(1, dt * 10)
			padG.Position = UDim2.fromOffset(0, 5 * heat)
			rod.Size = UDim2.fromOffset(6, 26 + 5 * heat)
			rim.BackgroundColor3 = CHB:Lerp(HUDRED, heat)
			local n = math.max(math.floor(heat * 5 + 0.5), math.min(5, c.notch * 2))
			for i = 1, 5 do
				ribs[i].BackgroundColor3 = ((6 - i) <= n) and HUDRED or CHB
			end
		end
	end
	build()
end
label(rightF, "FREIO (B)", 9, METALC, 128, 60, 76, 12)
track(brakeBtn.InputBegan:Connect(function(i)
	if isPress(i) then held.brakeUi = true end
end))
track(brakeBtn.InputEnded:Connect(function(i)
	if isPress(i) then held.brakeUi = false end
end))
track(brakeBtn.MouseLeave:Connect(function() held.brakeUi = false end))
HX.waterBtn = { Visible = false }
function HX.waterFx() end
local quickF = frame(gui, 0, 0, 322, 60, PANEL, 1)
quickF.AnchorPoint = Vector2.new(0.5, 0)
quickF.Position = UDim2.new(0.5, 0, 0, 6)
addScale(quickF)
local camT = HX.shell(quickF, 0, 0, 58, 60, "CAMERA  (V)")
local lampT = HX.shell(quickF, 66, 0, 58, 60, "LUZ  (L)")
local exitT = HX.shell(quickF, 132, 0, 58, 60, "SAIR  (F)")
local engT = HX.shell(quickF, 198, 0, 58, 60, "MOTOR  (Y)")
local camBtn, lampBtn, exitBtn, engBtn = camT.b, lampT.b, exitT.b, engT.b
local winT = HX.shell(quickF, 264, 0, 58, 60, "VIDROS  (U)")
local winBtn = winT.b
do
	local OFFC = Color3.fromRGB(150, 162, 176)
	local ic = winT.ic
	local ol = {
		HX.line(ic, 18, 10, 40, 10, 2.4, OFFC),
		HX.line(ic, 40, 10, 46, 32, 2.4, OFFC),
		HX.line(ic, 46, 32, 12, 32, 2.4, OFFC),
		HX.line(ic, 12, 32, 18, 10, 2.4, OFFC),
	}
	-- vidro: so contorno (sem fundo) + linha do vidro que desce + brilhos
	local edge = HX.line(ic, 18, 10, 40, 10, 2.4, ACC)
	local shine = {
		HX.line(ic, 22, 17, 30, 17, 1.8, OFFC),
		HX.line(ic, 24, 23, 36, 23, 1.8, OFFC),
	}
	local lastOn = nil
	function K.setWin(p)
		local y = 10 + 22 * p
		local t = 22 * p / 22
		local xl, xr = 18 - 6 * t, 40 + 6 * t
		edge.Position = UDim2.fromOffset((xl + xr) / 2, y)
		edge.Size = UDim2.fromOffset(xr - xl, 2.4)
		edge.Visible = p < 0.97
		for i, f in ipairs(shine) do
			f.Visible = p < (i == 1 and 0.25 or 0.5)
		end
		local on = p > 0.02
		if on == lastOn then return end
		lastOn = on
		winT.setActive(on)
		for _, f in ipairs(ol) do f.BackgroundColor3 = on and ACC or OFFC end
		for _, f in ipairs(shine) do f.BackgroundColor3 = on and ACC or OFFC end
		edge.BackgroundColor3 = on and ACC or OFFC
	end
end
do
	local OFFC = Color3.fromRGB(150, 162, 176)
	local ic = engT.ic
	local cx, cy, r = 29, 24, 11
	local ls = {}
	local prev
	for i = 0, 12 do
		local a = math.rad(35 + (290 * i / 12))
		local x, y = cx + r * math.sin(a), cy - r * math.cos(a)
		if prev then ls[#ls + 1] = HX.line(ic, prev[1], prev[2], x, y, 2.8, OFFC) end
		prev = { x, y }
	end
	ls[#ls + 1] = HX.line(ic, cx, cy - 15, cx, cy - 3, 2.8, OFFC)
	local engOn = false
	function HX.setEngine(on)
		engOn = on and true or false
	end
	HX.anim[#HX.anim + 1] = function(t)
		local col, tr
		if engOn then
			col = Color3.fromRGB(90, 235, 130)
			tr = 0.15 * (0.5 + 0.5 * math.sin(t * 4))
		else
			col = (math.floor(t * 1.6) % 2 == 0) and HUDRED or OFFC
			tr = 0
		end
		for _, f in ipairs(ls) do
			f.BackgroundColor3 = col
			f.BackgroundTransparency = tr
		end
	end
end
track(engBtn.Activated:Connect(function()
	if car and car.driver then setEngine(car, not car.engineOn) end
end))
do
	local OFFC = Color3.fromRGB(150, 162, 176)
	local ic = camT.ic
	local parts = {}
	local function shp(x, y, w, h, rad, ring)
		local f = Instance.new("Frame")
		f.BorderSizePixel = 0
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.fromOffset(x, y)
		f.Size = UDim2.fromOffset(w, h)
		f.BackgroundColor3 = OFFC
		f.BackgroundTransparency = ring and 1 or 0
		local c = Instance.new("UICorner")
		c.CornerRadius = rad
		c.Parent = f
		if ring then
			local st = Instance.new("UIStroke")
			st.Thickness = 2.4
			st.Color = OFFC
			st.Parent = f
			parts[#parts + 1] = { st = st }
		else
			parts[#parts + 1] = { f = f }
		end
		f.Parent = ic
		return f
	end
	shp(29, 11, 14, 6, UDim.new(0.3, 0))
	shp(29, 25, 36, 24, UDim.new(0.22, 0), true)
	shp(29, 25, 16, 16, UDim.new(0.5, 0), true)
	local dot = shp(29, 25, 6, 6, UDim.new(0.5, 0))
	local rec = HX.circ(ic, 46, 13, 6, HUDRED, 0)
	rec.Visible = false
	local camOn = false
	HX.anim[#HX.anim + 1] = function(t)
		if not camOn then return end
		local d = 6 + 3 * (0.5 + 0.5 * math.sin(t * 6))
		dot.Size = UDim2.fromOffset(d, d)
		rec.Visible = math.floor(t * 2) % 2 == 0
	end
	function hudApi.camSet(on)
		camOn = on and true or false
		local col = camOn and ACC or OFFC
		for _, p in ipairs(parts) do
			if p.st then p.st.Color = col else p.f.BackgroundColor3 = col end
		end
		camT.setActive(camOn)
		if not camOn then
			dot.Size = UDim2.fromOffset(6, 6)
			rec.Visible = false
		end
	end
end
track(camBtn.Activated:Connect(function()
	if car and car.driver then CAM.toggle() end
end))
do
	local OFFC = Color3.fromRGB(150, 162, 176)
	local LAMPC = Color3.fromRGB(255, 226, 130)
	local ic = lampT.ic
	local k, ox, oy = 0.62, -7.6, -14.6
	local lens, ribL, beams = {}, {}, {}
	local glow = HX.circ(ic, 41, 22, 34, LAMPC, 1)
	local function seg(list, a, b, th)
		local x1, y1 = ox + a[1] * k, oy + a[2] * k
		local x2, y2 = ox + b[1] * k, oy + b[2] * k
		list[#list + 1] = HX.line(ic, x1, y1, x2, y2, th, OFFC)
	end
	local path = { { 54, 30 }, { 64, 30 } }
	local c1 = HX.bez({ 64, 30 }, { 92, 30 }, { 102, 48 }, { 102, 60 }, 8)
	local c2 = HX.bez({ 102, 60 }, { 102, 72 }, { 92, 90 }, { 64, 90 }, 8)
	for i = 2, #c1 do path[#path + 1] = c1[i] end
	for i = 2, #c2 do path[#path + 1] = c2[i] end
	path[#path + 1] = { 54, 90 }
	path[#path + 1] = { 54, 30 }
	for i = 1, #path - 1 do seg(lens, path[i], path[i + 1], 2.4) end
	for _, r in ipairs({ { 66, 40, 80 }, { 78, 36, 84 }, { 90, 44, 76 } }) do
		seg(ribL, { r[1], r[2] }, { r[1], r[3] }, 1.8)
	end
	for _, y in ipairs({ 36, 50, 64, 78 }) do
		seg(beams, { 44, y }, { 16, y + 7 }, 2.4)
	end
	local lampOn = false
	HX.anim[#HX.anim + 1] = function(t)
		if not lampOn then return end
		for i, f in ipairs(beams) do
			f.BackgroundTransparency = 0.05 + 0.5 * (0.5 + 0.5 * math.sin(t * 8 - i * 1.2))
		end
		glow.BackgroundTransparency = 0.78 + 0.12 * math.sin(t * 4)
	end
	local lampLast = nil
	function K.setLamp(on)
		on = on and true or false
		if on == lampLast then return end
		lampLast = on
		lampOn = on
		lampT.setActive(on)
		for _, f in ipairs(lens) do f.BackgroundColor3 = on and ACC or OFFC end
		for _, f in ipairs(ribL) do
			f.BackgroundColor3 = on and ACC or OFFC
			f.BackgroundTransparency = on and 0 or 0.6
		end
		for _, f in ipairs(beams) do
			f.BackgroundColor3 = on and LAMPC or OFFC
			f.BackgroundTransparency = on and 0.1 or 0.65
		end
		if not on then glow.BackgroundTransparency = 1 end
	end
	K.setLamp(false)
end
do
	local OUT = Color3.fromRGB(205, 214, 226)
	local ic = exitT.ic
	local function seg(g, a, b, th, col)
		return HX.line(g, 0.46 * a[1] - 4.6, 0.46 * a[2] - 6, 0.46 * b[1] - 4.6, 0.46 * b[2] - 6, th, col)
	end
	seg(ic, { 62, 24 }, { 34, 24 }, 2.8, OUT)
	seg(ic, { 34, 24 }, { 34, 100 }, 2.8, OUT)
	seg(ic, { 34, 100 }, { 62, 100 }, 2.8, OUT)
	local ag = Instance.new("Frame")
	ag.BackgroundTransparency = 1
	ag.BorderSizePixel = 0
	ag.Size = UDim2.fromOffset(58, 46)
	ag.Parent = ic
	local al = {
		seg(ag, { 52, 62 }, { 112, 62 }, 3, HUDRED),
		seg(ag, { 94, 44 }, { 112, 62 }, 3, HUDRED),
		seg(ag, { 112, 62 }, { 94, 80 }, 3, HUDRED),
	}
	HX.anim[#HX.anim + 1] = function(t)
		local p = (t * 0.9) % 1
		ag.Position = UDim2.fromOffset(p * 9 - 3, 0)
		local tr = 0
		if p > 0.65 then tr = (p - 0.65) / 0.35 elseif p < 0.15 then tr = (0.15 - p) / 0.15 end
		for _, l in ipairs(al) do l.BackgroundTransparency = tr end
	end
end
track(enterBtn.Activated:Connect(function()
	if car and not car.driver then enterCar(car) end
end))
track(HX.hoodBtn.Activated:Connect(function()
	if car then HX.toggleHood(car) end
end))
track(HX.trunkBtn.Activated:Connect(function()
	if car then HX.toggleTrunk(car) end
end))
track(exitBtn.Activated:Connect(function()
	if car and car.driver then exitCar(car) end
end))
track(lampBtn.Activated:Connect(function()
	if car then car.lamps = not car.lamps end
end))
track(winBtn.Activated:Connect(function()
	if car and car.driver then car.winT = (car.winT == 1) and 0 or 1 end
end))
do
	local function build()
		local ORIG = (Config.Tweaks and Config.Tweaks.BodyColor) or Config.BodyColor
		local YELLOW = Color3.fromRGB(245, 197, 0)
		local STRIPE = Color3.fromRGB(12, 12, 14)
		local themes = {
			{ body = ORIG, stripes = false },
			{ body = YELLOW, stripes = true },
		}
		local cur = 1
		local THEME_FILE = "CHARGER_SCRIPT/tema.txt"
		local function saveTheme(n)
			pcall(function()
				if not writefile then return end
				if makefolder and isfolder and not isfolder("CHARGER_SCRIPT") then makefolder("CHARGER_SCRIPT") end
				writefile(THEME_FILE, tostring(n))
			end)
		end
		local function loadTheme()
			local okR, v = pcall(function()
				if isfile and readfile and isfile(THEME_FILE) then return tonumber(readfile(THEME_FILE)) end
			end)
			if okR and v and themes[v] then return v end
			return 1
		end
		cur = loadTheme()
		Config.Tweaks.BodyColor = themes[cur].body
		local function clearStripes(c)
			if c._stripeF then
				pcall(function() c._stripeF:Destroy() end)
				c._stripeF = nil
			end
		end
		local STRIPE_W = 0.5
		local STRIPE_X = 0.4
		local STRIPE_T = 0.03
		local STRIPE_LIFT = 0.018
		local STRIPE_STEP = 0.2
		local STRIPE_Z0, STRIPE_Z1 = -10.1, 10.1
		-- cada faixa e dividida em N tiras finas lado a lado; cada tira acompanha a curvatura da carroceria
		-- (capo, teto, porta-malas) tanto no comprimento quanto na largura, em vez de uma fita reta e plana
		local STRIPE_LANES = 3
		local STRIPE_OVERLAP = 0.02
		local STRIPE_MERGE_COS = math.cos(math.rad(1.2))
		local STRIPE_MERGE_LEN = 1.6
		local function addStripes(c)
			clearStripes(c)
			local root, model = c.root, c.model
			if not (root and root.Parent and model and model.Parent) then return end
			if (c.hoodA or 0) > 0.01 or (c.hoodT or 0) > 0 or (c.trunkA or 0) > 0.01 or (c.trunkT or 0) > 0 then return end
			if os.clock() < (c._stripeNext or 0) then return end
			local folder = Instance.new("Folder")
			folder.Name = "ThemeStripes"
			folder.Parent = model
			c._stripeF = folder
			local saved = {}
			for _, p in ipairs(model:GetDescendants()) do
				if p:IsA("BasePart") then
					saved[#saved + 1] = { p, p.CanQuery }
					-- malhas "Fundido" tem caixa de colisao grande e bloqueariam o raio sobre capo/porta-malas/teto
					p.CanQuery = (p.Name ~= "Fundido")
				end
			end
			local rp = RaycastParams.new()
			rp.FilterType = Enum.RaycastFilterType.Include
			rp.FilterDescendantsInstances = { model }
			local cf = root.CFrame
			local up = cf.UpVector
			local body = c._body
			local function probe(sx, z)
				local o = cf:PointToWorldSpace(Vector3.new(sx * S, 14 * S, z * S))
				local r = workspace:Raycast(o, -up * 20 * S, rp)
				if r and r.Instance.Color == body and r.Instance.Transparency < 0.5 and r.Normal:Dot(up) > 0.5 then
					return r
				end
				return nil
			end
			local function mk(r)
				return { r = r, l = cf:PointToObjectSpace(r.Position) }
			end
			local function edge(sx, zIn, zOut)
				for _ = 1, 7 do
					local zm = (zIn + zOut) / 2
					if probe(sx, zm) then zIn = zm else zOut = zm end
				end
				return probe(sx, zIn)
			end
			local made = {}
			local ok, err = pcall(function()
				local laneW = STRIPE_W / STRIPE_LANES
				for _, sx in ipairs({ -STRIPE_X, STRIPE_X }) do
					for k = 1, STRIPE_LANES do
						local lx = sx - STRIPE_W / 2 + (k - 0.5) * laneW
						local seq = {}
						local pz, pe
						local z = STRIPE_Z0
						while z <= STRIPE_Z1 do
							local h = probe(lx, z)
							local en = h and mk(h) or false
							if pz ~= nil then
								if en and not pe then
									local eh = edge(lx, z, pz)
									if eh then seq[#seq + 1] = mk(eh) end
								elseif pe and not en then
									local eh = edge(lx, pz, z)
									if eh then seq[#seq + 1] = mk(eh) end
								end
							end
							seq[#seq + 1] = en
							pz, pe = z, en
							z = z + STRIPE_STEP
						end
						local lane = {}
						for i = 1, #seq - 1 do
							local a, b = seq[i], seq[i + 1]
							if a and b then
								local d = b.r.Position - a.r.Position
								local len = d.Magnitude
								local dy = math.abs(a.l.Y - b.l.Y)
								local dz = math.abs(a.l.Z - b.l.Z)
								if len > 0.004 * S and dy < 0.5 * S and dy <= 0.9 * dz + 0.01 * S then
									local t = d / len
									local nn = a.r.Normal + b.r.Normal
									local upv = nn - t * nn:Dot(t)
									if upv.Magnitude < 0.01 then upv = up - t * up:Dot(t) end
									lane[#lane + 1] = { s = a.r.Position, e = b.r.Position, up = upv.Unit, part = a.r.Instance }
								end
							end
						end
						-- junta trechos consecutivos quase alinhados (mesma peca) para nao gerar centenas de partes
						local i = 1
						while i <= #lane do
							local cur = lane[i]
							local t0 = (cur.e - cur.s).Unit
							local j = i + 1
							while j <= #lane do
								local nx = lane[j]
								local t1 = (nx.e - nx.s).Unit
								if nx.part == cur.part
									and (nx.s - cur.e).Magnitude < 0.02 * S
									and t0:Dot(t1) > STRIPE_MERGE_COS
									and cur.up:Dot(nx.up) > STRIPE_MERGE_COS
									and (nx.e - cur.s).Magnitude < STRIPE_MERGE_LEN * S then
									cur.e = nx.e
									j = j + 1
								else
									break
								end
							end
							local d = cur.e - cur.s
							local len = d.Magnitude
							if len > 0.004 * S then
								local t = d / len
								local upv = cur.up - t * cur.up:Dot(t)
								if upv.Magnitude < 0.01 then upv = up - t * up:Dot(t) end
								upv = upv.Unit
								local rightv = upv:Cross(t).Unit
								upv = t:Cross(rightv).Unit
								local pos = (cur.s + cur.e) / 2 + upv * (STRIPE_LIFT * S)
								made[#made + 1] = { pos = pos, x = rightv, y = upv, z = t, len = len, part = cur.part, w = laneW }
							end
							i = j
						end
					end
				end
			end)
			for _, e in ipairs(saved) do
				pcall(function() e[1].CanQuery = e[2] end)
			end
			if not ok or #made == 0 then
				warn("[Charger] faixas Camaro: nada gerado (" .. tostring(err) .. ")")
				clearStripes(c)
				c._stripeNext = os.clock() + 3
				return
			end
			for _, m in ipairs(made) do
				local st = Instance.new("Part")
				st.Name = "ThemeStripe"
				st.Size = Vector3.new((m.w + STRIPE_OVERLAP) * S, STRIPE_T * S, m.len + 0.03 * S)
				st.Color = STRIPE
				st.Material = Enum.Material.SmoothPlastic
				st.Reflectance = 0.12
				st.Anchored = false
				st.CanCollide = false
				st.CanQuery = false
				st.CanTouch = false
				st.Massless = true
				st.CastShadow = false
				st.CFrame = CFrame.fromMatrix(m.pos, m.x, m.y, m.z)
				st.Parent = folder
				local w = Instance.new("Weld")
				w.Part0 = m.part
				w.Part1 = st
				w.C0 = m.part.CFrame:ToObjectSpace(st.CFrame)
				w.Parent = st
			end
		end
		local bar = frame(gui, 0, 0, 200, 60, PANEL, 1)
		bar.AnchorPoint = Vector2.new(0.5, 0)
		bar.Position = UDim2.new(0.5, 0, 0, 6)
		bar.Visible = false
		addScale(bar)
		HX.themeF = bar
		local btns = {}
		local function paintBtns()
			for i, T in ipairs(btns) do
				T.st.Transparency = (i == cur) and 0 or 1
				T.st.Color = ACC
			end
		end
		local function setTheme(n)
			cur = n
			saveTheme(n)
			Config.Tweaks.BodyColor = themes[n].body
			if car and car.apply then pcall(car.apply, Config.Tweaks) end
			if car then
				car._stripeNext = nil
				if themes[n].stripes then pcall(addStripes, car) else clearStripes(car) end
			end
			paintBtns()
		end
		local function swatch(T, col, stripes)
			local sw = frame(T.ic, 18, 8, 60, 30, col, 0, 8)
			stroke(sw, 1.4, Color3.fromRGB(46, 55, 68), 0)
			if stripes then
				frame(sw, 0, 9, 60, 4, STRIPE, 0)
				frame(sw, 0, 17, 60, 4, STRIPE, 0)
			end
		end
		local t1 = HX.shell(bar, 0, 0, 96, 60, "1  ORIGINAL")
		local t2 = HX.shell(bar, 104, 0, 96, 60, "2  CAMARO")
		btns[1], btns[2] = t1, t2
		swatch(t1, ORIG, false)
		swatch(t2, YELLOW, true)
		track(t1.b.Activated:Connect(function() setTheme(1) end))
		track(t2.b.Activated:Connect(function() setTheme(2) end))
		paintBtns()
		task.spawn(function()
			while K.alive do
				task.wait(0.6)
				local c = car
				if c and c.model and c.model.Parent and c.root and c.root.Parent then
					local th = themes[cur]
					if c._body ~= th.body then pcall(c.apply, Config.Tweaks) end
					if th.stripes and not c._stripeF then
						pcall(addStripes, c)
					elseif not th.stripes and c._stripeF then
						clearStripes(c)
					end
				end
			end
		end)
	end
	build()
end
updateScale()
track(camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale))
-- painel de vida do carro (só aparece sentado): barra + vista de cima do carro com as zonas amassadas
do
	local W, H = 84, 124
	local sF = frame(gui, 0, 0, W, H, PANEL, 1, 0)
	sF.AnchorPoint = Vector2.new(1, 0)
	sF.Position = UDim2.new(1, -8, 0, 8)
	sF.Visible = false
	addScale(sF, 0.9)
	HX.statusF = sF
	local function soft(l)
		l.TextStrokeTransparency = 0.4
		l.TextStrokeColor3 = Color3.new(0, 0, 0)
		return l
	end
	soft(label(sF, "VIDA", 9, METALC, 0, 0, W, 12))
	local barBg = frame(sF, 8, 13, W - 16, 6, Color3.fromRGB(28, 34, 42), 0, 3)
	local barFill = frame(barBg, 0, 0, W - 16, 6, GREEN, 0, 3)
	local pct = soft(label(sF, "100%", 11, WHITE, 8, 20, 36, 14, Enum.TextXAlignment.Left))
	local stateL = soft(label(sF, "PERFEITO", 8, GREEN, 36, 20, W - 44, 14, Enum.TextXAlignment.Right))
	local VW, VH = 44, 76
	local vp = Instance.new("ViewportFrame")
	vp.Size = UDim2.fromOffset(VW, VH)
	vp.Position = UDim2.fromOffset((W - VW) // 2, 35)
	vp.BackgroundTransparency = 1
	vp.Ambient = Color3.fromRGB(175, 175, 180)
	vp.LightColor = Color3.fromRGB(255, 255, 255)
	vp.LightDirection = Vector3.new(-0.3, -1, -0.4)
	vp.Parent = sF
	local vcam = Instance.new("Camera")
	vcam.FieldOfView = 30
	vcam.CFrame = CFrame.lookAt(Vector3.new(0, 44 * S, 0), Vector3.zero, Vector3.new(0, 0, -1))
	vcam.Parent = vp
	vp.CurrentCamera = vcam
	local lineL = soft(label(sF, "", 8, WHITE, 0, 35 + VH + 1, W, 11))
	local marks = {}
	local function mcol(v)
		if v >= 70 then return HUDRED end
		if v >= 35 then return AMBER end
		return Color3.fromRGB(255, 225, 120)
	end
	local vm, vSrc, vSig, vT = nil, nil, nil, 0
	local function rebuild(c)
		if vm then vm:Destroy() vm = nil end
		local ok, m = pcall(function() return c.model:Clone() end)
		if not (ok and m) then return end
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("Light") or d:IsA("ParticleEmitter") or d:IsA("SurfaceGui") or d:IsA("Sound") or d:IsA("BaseScript") then
				d:Destroy()
			elseif d:IsA("BasePart") then
				d.CastShadow = false
				if d.Size.Magnitude < 1.2 * S then d:Destroy() end
			end
		end
		pcall(function() m:PivotTo(CFrame.new()) end)
		m.Parent = vp
		vm = m
	end
	function HX.statusUpdate(c, dt)
		local dmg = c.dmg or 0
		local D = Config.Damage
		local worst, worstV = nil, 0
		for _, pt in ipairs(D.points(c)) do
			local v = D.vval(c, pt.id)
			if v > worstV then worst, worstV = pt, v end
			local m = marks[pt.id]
			if v >= 12 then
				if not m then
					m = frame(sF, 0, 0, pt.tire and 5 or 7, pt.tire and 10 or 7, AMBER, 0, pt.tire and 2 or 4)
					m.Position = UDim2.fromOffset(math.floor(W / 2 + pt.x * 3.3 - m.Size.X.Offset / 2), math.floor(35 + VH / 2 + pt.z * 3.3 - m.Size.Y.Offset / 2))
					marks[pt.id] = m
				end
				m.Visible = true
				m.BackgroundColor3 = mcol(v)
			elseif m then
				m.Visible = false
			end
		end
		local life = math.clamp(100 - math.max(dmg, worstV), 0, 100)
		local msg, mc = "", WHITE
		if (c.fuelLvl or 1) <= 0 then
			msg, mc = "SEM COMBUSTIVEL", HUDRED
		elseif (c.engTemp or 0) > 70 then
			msg, mc = "SUPERAQUECENDO", HUDRED
		elseif worst and worstV >= 12 then
			local tail = worstV >= 100 and (worst.tire and " furado" or " quebrado") or (worstV >= 35 and " danificado" or " avariado")
			msg, mc = worst.name .. tail, mcol(worstV)
		end
		lineL.Text = msg
		lineL.TextColor3 = mc
		local lc = (life > 60 and GREEN) or (life > 30 and AMBER) or HUDRED
		barFill.Size = UDim2.fromOffset(math.floor((W - 16) * life / 100 + 0.5), 6)
		barFill.BackgroundColor3 = lc
		pct.Text = math.floor(life + 0.5) .. "%"
		local st
		if life <= 0 then
			st = (os.clock() % 1 < 0.5) and "MORTO" or ""
		else
			st = (life >= 80 and "PERFEITO") or (life >= 55 and "BOM") or (life >= 30 and "DANO") or "CRÍTICO"
		end
		stateL.Text = st
		stateL.TextColor3 = lc
		local now = os.clock()
		if now - vT > 1.5 then
			vT = now
			local sig = Config.Damage.dentCount(c) .. ":" .. tostring(c._body)
			if c.model ~= vSrc or sig ~= vSig or not vm then
				vSrc, vSig = c.model, sig
				rebuild(c)
			end
		end
	end
	updateScale()
end
local HUDC = {}
local function updateHud(dt)
	local c = car
	local seated = c ~= nil and c.driver and not c.boardFrom and not c.exiting
	gaugeF.Visible = seated
	rightF.Visible = seated
	quickF.Visible = seated
	if HX.statusF then HX.statusF.Visible = seated and true or false end
	if HX.themeF then HX.themeF.Visible = (K.keyOn and not seated) and true or false end
	HX.waterBtn.Visible = not not seated
	local zone = nil
	if c and not c.driver and not c.boardFrom and not c.exiting then zone = HX.nearZone(c) end
	enterBtn.Visible = zone == "door"
	HX.hoodBtn.Visible = zone == "front"
	HX.trunkBtn.Visible = zone == "rear"
	local nowT = os.clock()
	for _, f in ipairs(HX.anim) do f(nowT) end
	if not seated then return end
	local kmh = math.abs(c.vF)
	local ns = math.floor((-135 + math.clamp(kmh / 280, 0, 1.02) * 270) * 4 + 0.5) / 4
	if HUDC.ns ~= ns then
		HUDC.ns = ns
		needleC.Rotation = ns
	end
	local nt = math.floor((-135 + math.clamp(c.rpm / 8000, 0, 1.03) * 270) * 4 + 0.5) / 4
	if HUDC.nt ~= nt then
		HUDC.nt = nt
		needleT.Rotation = nt
	end
	local red = c.rpm >= 6500
	if HUDC.red ~= red then
		HUDC.red = red
		tachStroke.Color = red and HUDRED or Color3.fromRGB(168, 176, 188)
	end
	local shown = c.parkPending and "P" or c.mode
	shifter.setState(shown, gear)
	shifter.tick(nowT)
	pedalStroke.Color = (c.notch > 0) and HUDRED or PEDIDLE
	HX.brakeFx(c, dt)
	HX.waterFx(c)
	HX.setEngine(c.engineOn or c.ign ~= nil)
	K.setLamp(c.lamps)
	K.setWin(c.winP or 0)
	if HX.statusUpdate then pcall(HX.statusUpdate, c, dt) end
end
track(UIS.InputBegan:Connect(function(input)
	if UIS:GetFocusedTextBox() then return end
	local k = input.KeyCode
	if k == Enum.KeyCode.M then
		if car then
			if not AUTO.tryCall(K.keyOn) then despawnCar() end
		else
			spawnCar()
		end
	elseif k == Enum.KeyCode.F then
		if car then
			if car.driver then
				exitCar(car)
			else
				if HX.nearZone(car) == "door" then enterCar(car) end
			end
		end
	elseif k == Enum.KeyCode.G then
		if car and not car.driver and HX.nearZone(car) == "front" then HX.toggleHood(car) end
	elseif k == Enum.KeyCode.H then
		if car and not car.driver and HX.nearZone(car) == "rear" then HX.toggleTrunk(car) end
	elseif car and car.setShell and (k == Enum.KeyCode.One or k == Enum.KeyCode.Two or k == Enum.KeyCode.Three or k == Enum.KeyCode.Four) then
		local n = (k == Enum.KeyCode.One and 1) or (k == Enum.KeyCode.Two and 2) or (k == Enum.KeyCode.Three and 3) or 4
		Config.ShellStyle = n
		car.setShell(n)
	elseif car and car.driver then
		if k == Enum.KeyCode.P then
			if car.mode == "P" and not car.parkPending then setMode("N") else setMode("P") end
		elseif k == Enum.KeyCode.R then
			setMode("R")
		elseif k == Enum.KeyCode.N then
			setMode("N")
		elseif k == Enum.KeyCode.Z then
			local i = modeIndex(car.parkPending and "P" or car.mode)
			if i > 1 then setMode(MODES[i - 1]) end
		elseif k == Enum.KeyCode.X then
			local i = modeIndex(car.parkPending and "P" or car.mode)
			if i < #MODES then setMode(MODES[i + 1]) end
		elseif k == Enum.KeyCode.E then
			held.shiftKey = true
			setGear(gear + 1)
		elseif k == Enum.KeyCode.Q then
			held.shiftKey = true
			setGear(gear - 1)
		elseif k == Enum.KeyCode.Y then
			setEngine(car, not car.engineOn)
		elseif k == Enum.KeyCode.L then
			car.lamps = not car.lamps
		elseif k == Enum.KeyCode.U then
			car.winT = (car.winT == 1) and 0 or 1
		elseif k == Config.CamKey then
			CAM.toggle()
		elseif k == Enum.KeyCode.B or k == Enum.KeyCode.Space then
			held.brake = true
		end
	end
end))
track(UIS.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.B or input.KeyCode == Enum.KeyCode.Space then
		held.brake = false
	end
	if input.KeyCode == Enum.KeyCode.E or input.KeyCode == Enum.KeyCode.Q then
		held.shiftKey = false
	end
end))
track(player.CharacterAdded:Connect(function()
	if car and car.driver then
		car.driver = false
		car.boardFrom = nil
		car.board = nil
		car.exiting = nil
		car.doorClose = nil
		doorSet(car, 0)
		ctrlSet(true)
		saved = nil
		CAM.reset()
		setMode("P", true)
	end
end))
local ARMS = { on = false, w = 0, lean = 0, J = nil, waist = nil, ang = {}, key = nil, shT = nil }
local GRIP_A = math.rad(62)
local GRIP_PERIOD = 2.0
function ARMS.isJoint(d)
	return d:IsA("Motor6D") or d:IsA("AnimationConstraint")
end
function ARMS.armSide(name)
	local n = name:lower():gsub("[%s_]", "")
	if not (n:find("upperarm") or n == "rightarm" or n == "leftarm" or n:find("shoulder")) then return nil end
	if n:find("^right") then return "right" end
	if n:find("^left") then return "left" end
	return nil
end
local function armRotFromTo(a, b)
	a, b = a.Unit, b.Unit
	local axis = a:Cross(b)
	local dp = a:Dot(b)
	if axis.Magnitude < 1e-5 then
		if dp > 0 then return CFrame.new() end
		local perp = math.abs(a.X) < 0.9 and Vector3.xAxis or Vector3.yAxis
		return CFrame.fromAxisAngle(a:Cross(perp).Unit, math.pi)
	end
	return CFrame.fromAxisAngle(axis.Unit, math.acos(math.clamp(dp, -1, 1)))
end
local function armJoints(ch)
	local J = { right = { extra = {} }, left = { extra = {} } }
	local names = { right = { "RightUpperArm", "Right Arm" }, left = { "LeftUpperArm", "Left Arm" } }
	local motors = {}
	for _, d in ipairs(ch:GetDescendants()) do
		if ARMS.isJoint(d) and d.Part0 and d.Part1 then
			motors[#motors + 1] = d
			for side, list in pairs(names) do
				if d.Part1.Name == list[1] or d.Part1.Name == list[2] then
					J[side].shoulder = J[side].shoulder or d
				end
			end
		end
	end
	-- fallback: rig com nomes diferentes
	for _, d in ipairs(motors) do
		local side = ARMS.armSide(d.Part1.Name) or ARMS.armSide(d.Name)
		if side and not J[side].shoulder then
			local nm = d.Part1.Name:lower()
			if not (nm:find("lower") or nm:find("hand")) then J[side].shoulder = d end
		end
	end
	for _, j in pairs(J) do
		local cur = j.shoulder
		for _ = 1, 2 do
			if not cur then break end
			local nxt
			for _, m in ipairs(motors) do
				if m ~= cur and m.Part0 == cur.Part1 and not m.Part1:IsA("Accessory") then
					local nm = m.Part1.Name:lower()
					if nm:find("arm") or nm:find("hand") or nm:find("elbow") or nm:find("wrist") then nxt = m break end
				end
			end
			if not nxt then break end
			table.insert(j.extra, nxt)
			if not j.elbow then j.elbow = nxt else j.hand = nxt end
			cur = nxt
		end
	end
	return J
end
local function armChain(j)
	local sh = j.shoulder
	if not (sh and sh.Parent and sh.Part0 and sh.Part1) then return nil end
	local function rot(cf) return cf - cf.Position end
	local elbow, hand = j.elbow, j.hand
	if elbow and not (elbow.Parent and elbow.Part0 == sh.Part1 and elbow.Part1) then elbow = nil end
	if hand and not (elbow and hand.Parent and hand.Part0 == elbow.Part1 and hand.Part1) then hand = nil end
	local rrSh = rot(sh.C0) * rot(sh.C1):Inverse()
	local v1 = elbow and (elbow.C0.Position - sh.C1.Position) or Vector3.new(0, -1, 0)
	if v1.Magnitude < 1e-3 then v1 = Vector3.new(0, -1, 0) end
	local k = { sh = sh, elbow = elbow, rrSh = rrSh, d0 = rrSh * v1, L1 = sh.Part1.Size.Y * 0.95 }
	if elbow then
		k.L1 = (elbow.C0.Position - sh.C1.Position).Magnitude
		k.L2 = elbow.Part1.Size.Y * 0.9
		local v2 = Vector3.new(0, -1, 0)
		if hand then
			local hv = hand.C0.Position - elbow.C1.Position
			if hv.Magnitude > 1e-3 then v2 = hv end
			k.L2 = hv.Magnitude + hand.Part1.Size.Y * 0.4
		end
		k.rrEl = rot(elbow.C0) * rot(elbow.C1):Inverse()
		k.d2 = k.rrEl * v2
	end
	k.reach = (k.L2 and (k.L1 + k.L2) or k.L1) * 0.97
	return k
end
local function solveArm(k, p0n, tgt, sgn, bodyRight, bodyUp, bodyBack, ez)
	local sh, elbow = k.sh, k.elbow
	local P = p0n * sh.C0.Position
	local toT = tgt - P
	local dist = toT.Magnitude
	if dist < 0.05 then return end
	local dirT = toT / dist
	local uW, lW = dirT, nil
	if k.L2 then
		local L1, L2 = k.L1, k.L2
		local d = math.min(dist, (L1 + L2) * 0.999)
		local a = (L1 * L1 - L2 * L2 + d * d) / (2 * d)
		local h = math.sqrt(math.max(L1 * L1 - a * a, 0))
		local pole = bodyRight * (0.45 * sgn) - bodyUp + bodyBack * 0.2
		pole = pole - dirT * pole:Dot(dirT)
		pole = pole.Magnitude > 1e-3 and pole.Unit or -bodyUp
		local E = P + dirT * a + pole * h
		uW = (E - P).Unit
		local lv = (P + dirT * d) - E
		lW = lv.Magnitude > 1e-3 and lv.Unit or uW
	end
	local R = armRotFromTo(k.d0, p0n:VectorToObjectSpace(uW))
	local CF1 = CFrame.new(sh.C0.Position) * R * k.rrSh * CFrame.new(-sh.C1.Position)
	local B = sh.C0:Inverse() * CF1 * sh.C1
	sh.Transform = sh.Transform:Lerp(B, ez)
	if elbow and lW and k.d2 then
		local upperCF = p0n * CF1
		local R2 = armRotFromTo(k.d2, upperCF:VectorToObjectSpace(lW))
		local CF2 = CFrame.new(elbow.C0.Position) * R2 * k.rrEl * CFrame.new(-elbow.C1.Position)
		local eb = elbow.C0:Inverse() * CF2 * elbow.C1
		elbow.Transform = CFrame.new():Lerp(eb, ez)
	end
end
function ARMS.say(msg, col)
	pcall(function()
		game:GetService("StarterGui"):SetCore("ChatMakeSystemMessage", { Text = "[Charger] " .. msg, Color = col or Color3.fromRGB(255, 120, 80) })
	end)
	pcall(function()
		local TCS = game:GetService("TextChatService")
		local ch = TCS:FindFirstChild("TextChannels") and TCS.TextChannels:FindFirstChild("RBXGeneral")
		if ch then ch:DisplaySystemMessage("[Charger] " .. msg) end
	end)
end
local function armWarn(...)
	local parts = {}
	for i, v in ipairs({ ... }) do parts[i] = tostring(v) end
	local msg = table.concat(parts, " ")
	ARMS.warnSeen = ARMS.warnSeen or {}
	if not ARMS.warnSeen[msg] then
		ARMS.warnSeen[msg] = true
		ARMS.say("ERRO: " .. msg)
	end
	ARMS.warned = true
end
local function releaseArms()
	if not ARMS.on then return end
	ARMS.on = false
	ARMS.w = 0
	ARMS.ang = {}
	ARMS.key = nil
	ARMS.shT = nil
	ARMS.shUntil, ARMS.shRaw = nil, 0
	ARMS.wb = 0
	if ARMS.lean > 0 then
		ARMS.lean = 0
		if ARMS.waist and ARMS.waist.Parent then ARMS.waist.Transform = CFrame.new() end
	end
	local J = ARMS.J
	ARMS.J = nil
	ARMS.waist = nil
	if not J then return end
	for _, side in pairs(J) do
		if side.shoulder and side.shoulder.Parent then side.shoulder.Transform = CFrame.new() end
		for _, m in ipairs(side.extra) do
			if m.Parent then m.Transform = CFrame.new() end
		end
	end
end
local function driveArms(c, dt)
	local ch, hum, rpart = charParts()
	if not (ch and c.driver) then
		releaseArms()
		return
	end
	if c.boardFrom or c.exiting then return end
	if not ARMS.J or not ARMS.J.right.shoulder or not ARMS.J.right.shoulder.Parent then
		ARMS.J = armJoints(ch)
		ARMS.waist = nil
		ARMS.lean = 0
	end
	local J = ARMS.J
	local chR, chL = armChain(J.right), armChain(J.left)
	if not (chR and chL) then
		local dbg = {}
		for _, d in ipairs(ch:GetDescendants()) do
			if ARMS.isJoint(d) and d.Part0 and d.Part1 then dbg[#dbg + 1] = d.ClassName:sub(1, 1) .. ":" .. d.Part1.Name end
		end
		armWarn("juntas dos bracos nao encontradas - rig: " .. table.concat(dbg, ", "))
		return
	end
	local ck = ARMS.chk
	if ck and ARMS.on and ck.sh.Parent then
		local d = (ck.sh.Transform.Position - ck.tf.Position).Magnitude + (ck.sh.Transform.LookVector - ck.tf.LookVector).Magnitude
		if d > 0.01 then ARMS.ovr = (ARMS.ovr or 0) + 1 else ARMS.keep = (ARMS.keep or 0) + 1 end
	end
	ARMS.on = true
	ARMS.w = math.min(1, ARMS.w + dt * 4)
	local ez = ARMS.w * ARMS.w * (3 - 2 * ARMS.w)
	local seatW = c.cf * SEAT_REL
	local rootInv = rpart.CFrame:Inverse()
	local function pw(part) return seatW * (rootInv * part.CFrame) end
	local bodyRight, bodyUp, bodyBack = seatW.RightVector, seatW.UpVector, -seatW.LookVector
	local baseCF = c.cf * c.swBase
	local rim = 0.62 * S
	local off = ((c.steer * 2.6 + GRIP_PERIOD / 2) % GRIP_PERIOD) - GRIP_PERIOD / 2
	local grips = {}
	for _, sd in ipairs({ "right", "left" }) do
		local sgn = sd == "right" and 1 or -1
		local tA = sgn * GRIP_A + off
		local cur = ARMS.ang[sd] or tA
		cur = cur + (tA - cur) * math.min(1, dt * 16)
		ARMS.ang[sd] = cur
		grips[sd] = baseCF * Vector3.new(0, rim * math.cos(cur), rim * math.sin(cur))
	end
	local now = os.clock()
	local daL = 0
	do
		local DA = Config.DriveAnim
		local dA = c._da
		if not dA then
			dA = { rev = 0 }
			c._da = dA
		end
		local function ss(x) x = math.clamp(x, 0, 1) return x * x * (3 - 2 * x) end
		if DA and DA.Enabled ~= false then
			local vF = c.vF or 0
			local revWant = 0
			if DA.RevLook ~= false and c.mode == "R" and c.engineOn and (vF < -1.5 or (c.throttle or 0) > 0.05) then
				revWant = 1
			end
			dA.rev = dA.rev + math.clamp(revWant - dA.rev, -dt * 3, dt * 3)
			c.revLook = ss(dA.rev)
			if dA.rev > 0.001 then
				local rp = seatW * Vector3.new(3.1 * S - 1.2, 0.9, 1.0)
				grips.right = grips.right:Lerp(rp, ss(dA.rev))
			end
			c.lampHandOn = ARMS.w >= 0.5
			if ARMS.w < 0.5 or dA.lampSeen == nil then
				dA.lampSeen = c.lamps
				dA.lampT0 = nil
			elseif dA.lampSeen ~= c.lamps then
				dA.lampSeen = c.lamps
				dA.lampT0 = now
			end
			if dA.lampT0 then
				local p = (now - dA.lampT0) / (DA.LampTime or 0.9)
				if p >= 1 then
					dA.lampT0 = nil
				else
					local w
					if p < 0.3 then w = ss(p / 0.3) elseif p < 0.7 then w = 1 else w = 1 - ss((p - 0.7) / 0.3) end
					local sw = c.cf * ((DA.LampSwitch or Vector3.new(-2.9, 3.3, -0.95)) * S)
					local kn = c.lampKnob
					local kx = kn and kn.x or (c.lamps and 1 or 0)
					sw = sw - c.cf.LookVector * (kx * 0.3 * S)
					grips.left = grips.left:Lerp(sw, ss(w))
					daL = w
				end
			end
		else
			c.revLook = 0
			c.lampHandOn = false
		end
	end
	local key = tostring(c.mode) .. gear
	if ARMS.key == nil then ARMS.key = key end
	if ARMS.key ~= key then
		ARMS.key = key
		ARMS.shUntil = now + Config.ShiftHoldTime
	end
	local leverHeld = (shifter and shifter.isDragging and shifter.isDragging()) or (gearLever and gearLever.isDragging and gearLever.isDragging())
	if held.shiftKey or leverHeld then
		ARMS.shUntil = math.max(ARMS.shUntil or 0, now + 0.2)
	end
	local want = 0
	if (ARMS.shUntil or 0) > now then
		want = 1
	elseif Config.RestHandOnShifter and c.mode ~= "P" and math.abs(c.steer) < 0.12 then
		want = 0.85
	end
	local rate = want > (ARMS.shRaw or 0) and 6.5 or 5
	ARMS.shRaw = (ARMS.shRaw or 0) + math.clamp(want - (ARMS.shRaw or 0), -rate * dt, rate * dt)
	local sb = ARMS.shRaw * ARMS.shRaw * (3 - 2 * ARMS.shRaw)
	if sb > 0.001 and c.shiftW then
		local kn = c.cf * (c.shiftW.C0 * CFrame.new(c.shiftKn))
		local push = 0
		if c.gearKick then
			local e = now - c.gearKick
			if e < 0.35 then push = math.sin(e / 0.35 * math.pi) * 0.12 * S * (c.gearDir or 1) end
		end
		local gp = kn.Position + c.cf.LookVector * push + c.cf.UpVector * 0.05 * S
		grips.right = grips.right:Lerp(gp, sb)
	end
	local crankK
	for _, kk in ipairs(c.crank or {}) do
		if kk.sd < 0 then crankK = kk break end
	end
	local wWant = (crankK and (c.winP or 0) ~= (c.winT or 0)) and 1 or 0
	ARMS.wb = (ARMS.wb or 0) + (wWant - (ARMS.wb or 0)) * math.min(1, dt * 7)
	if wWant == 0 and ARMS.wb < 0.003 then ARMS.wb = 0 end
	local wbs = ARMS.wb * ARMS.wb * (3 - 2 * ARMS.wb)
	if wbs > 0.001 and crankK then
		local knob = c.cf * (c.doorW and c.doorW.C0 or CFrame.new()) * crankK.w.C0 * Vector3.new(crankK.sd * -0.07 * S, 0, 0.33 * S)
		grips.left = grips.left:Lerp(knob, wbs)
	end
	local ir = c.ignReach or 0
	if ir > 0.001 and c.keyBase then
		local irs = ir * ir * (3 - 2 * ir)
		local hp = c.cf * (c.keyBase * CFrame.Angles(c.keyAng or 0, 0, 0) * CFrame.new(0.2 * S, 0, 0)).Position
		grips.right = grips.right:Lerp(hp, irs)
	end
	for _, side in pairs(J) do
		for _, m in ipairs(side.extra) do
			if m.Parent then m.Transform = CFrame.new() end
		end
	end
	local sr = chR.sh
	local waist = ARMS.waist
	if waist == nil or (waist and (not waist.Parent or waist.Part1 ~= sr.Part0)) then
		waist = false
		local scope = sr.Part0:FindFirstAncestorOfClass("Model") or sr.Part0.Parent
		for _, d in ipairs(scope:GetDescendants()) do
			if ARMS.isJoint(d) and d.Part1 == sr.Part0 and d.Part0 then waist = d break end
		end
		ARMS.waist = waist
	end
	local prevLean = ARMS.lean
	local spin = nil
	if waist and waist.Parent and waist.Part0 then
		local lowerCF = pw(waist.Part0)
		local Wp = lowerCF * waist.C0.Position
		spin = function(th)
			return CFrame.new(Wp) * CFrame.fromAxisAngle(bodyRight, -th) * CFrame.new(-Wp)
		end
		local p0u = spin(prevLean):Inverse() * pw(sr.Part0)
		local need = 0
		for i = 0, 10 do
			local th = i * 0.05
			need = th
			if ((spin(th) * p0u) * sr.C0.Position - grips.right).Magnitude <= chR.reach then break end
		end
		local lw = math.max(wbs, daL)
		if lw > 0.001 then
			local sl = chL.sh
			local p0l = spin(prevLean):Inverse() * pw(sl.Part0)
			local needL = 0
			for i = 0, 14 do
				local th = i * 0.05
				needL = th
				if ((spin(th) * p0l) * sl.C0.Position - grips.left).Magnitude <= chL.reach then break end
			end
			need = math.max(need, needL * lw)
		end
		local lean = prevLean + (need * ez - prevLean) * math.min(1, dt * 10)
		if lean > 0.002 then
			local a0 = lowerCF:VectorToObjectSpace(bodyRight)
			local aC = (waist.C0 - waist.C0.Position):Inverse() * a0
			waist.Transform = CFrame.fromAxisAngle(aC, -lean)
		end
		ARMS.lean = lean
	end
	local function p0nOf(sh)
		local p0w = pw(sh.Part0)
		if spin then return spin(ARMS.lean) * (spin(prevLean):Inverse() * p0w) end
		return p0w
	end
	solveArm(chR, p0nOf(chR.sh), grips.right, 1, bodyRight, bodyUp, bodyBack, ez)
	solveArm(chL, p0nOf(chL.sh), grips.left, -1, bodyRight, bodyUp, bodyBack, ez)
	ARMS.chk = { sh = chR.sh, tf = chR.sh.Transform }
end
-- ferramentas na mao: pose certa (cabeca pra cima, face pra frente) e animacao do boneco + item ao usar
do
	local T = HOOD.T
	local rad, cos, sin = math.rad, math.cos, math.sin
	local function V(x, y, z) return Vector3.new(x, y, z) end
	-- kf = { tempo, posicao da mao (fracao do alcance do braco: x direita, y cima, z -frente), inclinacao da ferramenta (graus, 0 = cabeca pra cima, 90 = pra frente), giro no proprio eixo (graus) }
	local SPEC = {
		["Martelo"] = {
			kind = "hammer", g = V(0, 0, 0.275), th = 25, len = 0.62, impact = 0.36,
			kf = {
				{ 0.00, V(0.22, 0.10, -0.75), 25, 0 },
				{ 0.20, V(0.18, 0.85, -0.15), -65, 0 },
				{ 0.36, V(0.10, 0.00, -0.96), 38, 0, "in" },
				{ 0.45, V(0.10, 0.04, -0.90), 30, 0 },
				{ 0.62, V(0.22, 0.10, -0.75), 25, 0 },
			},
		},
		["Chave inglesa"] = {
			kind = "wrench", g = V(0, 0, 0.275), th = 20, len = 0.66, impact = 0.40,
			kf = {
				{ 0.00, V(0.22, 0.10, -0.75), 20, 0 },
				{ 0.16, V(0.10, -0.18, -0.92), 100, -35 },
				{ 0.28, V(0.10, -0.18, -0.92), 100, 35 },
				{ 0.40, V(0.10, -0.22, -0.92), 100, -25 },
				{ 0.50, V(0.10, -0.20, -0.90), 100, 20 },
				{ 0.66, V(0.22, 0.10, -0.75), 20, 0 },
			},
		},
		["Chave de fenda"] = {
			kind = "driver", g = V(0, 0, 0.2), th = 70, len = 0.60, impact = 0.34,
			kf = {
				{ 0.00, V(0.22, 0.10, -0.75), 70, 0 },
				{ 0.16, V(0.06, -0.10, -0.90), 95, 0 },
				{ 0.34, V(0.06, -0.12, -0.95), 95, 200 },
				{ 0.46, V(0.06, -0.12, -0.95), 95, 330 },
				{ 0.60, V(0.22, 0.10, -0.75), 70, 360 },
			},
		},
	}
	local active = {}
	-- orientacao da ferramenta no espaco do boneco (frente = -Z, cima = +Y); eixo longo da ferramenta = Z, cabeca em -Z
	local function toolRot(kind, th, roll)
		local t = rad(th)
		local c, s = cos(t), sin(t)
		local Z = V(0, -c, s)
		local X, Y
		if kind == "wrench" then
			Y = V(0, s, c)
			X = Y:Cross(Z)
		else
			X = V(0, -s, -c)
			Y = Z:Cross(X)
		end
		return CFrame.fromMatrix(Vector3.zero, X, Y, Z) * CFrame.Angles(0, 0, rad(roll))
	end
	local function sample(kf, t)
		local n = #kf
		if t <= kf[1][1] then return kf[1][2], kf[1][3], kf[1][4] end
		for i = 1, n - 1 do
			local a, b = kf[i], kf[i + 1]
			if t <= b[1] then
				local u = (t - a[1]) / (b[1] - a[1])
				local e = (b[5] == "in") and u * u or u * u * (3 - 2 * u)
				return a[2]:Lerp(b[2], e), a[3] + (b[3] - a[3]) * e, a[4] + (b[4] - a[4]) * e
			end
		end
		local l = kf[n]
		return l[2], l[3], l[4]
	end
	-- mantem a ferramenta na orientacao desejada (relativa ao boneco), com o ponto de pegada na palma.
	-- escreve direto na solda RightGrip (C1); se o jogo sobrescrever, cai pro tool.Grip e testa os dois sentidos
	local function angBetween(a, b) return math.acos(math.clamp(a:Dot(b), -1, 1)) end
	local function sameCF(a, b)
		return (a.Position - b.Position).Magnitude < 0.002 and (a.LookVector - b.LookVector).Magnitude < 0.01 and (a.UpVector - b.UpVector).Magnitude < 0.01
	end
	local function applyGrip(tool, st, ch, rpart, th, roll)
		local spec = st.spec
		local handle = tool:FindFirstChild("Handle")
		if not handle then return end
		local w = st.w
		if not (w and w.Parent and w.Part1 == handle) then
			w = nil
			st.w = nil
			if os.clock() - (st.wT or 0) > 0.3 then
				st.wT = os.clock()
				local f = ch:FindFirstChild("RightGrip", true)
				if f and f.Part1 == handle and f.Part0 then
					w = f
					st.w = f
					st.lastC1 = nil
				end
			end
		end
		local attach
		if w then
			attach = w.Part0.CFrame * w.C0
		else
			local hand = ch:FindFirstChild("RightHand") or ch:FindFirstChild("Right Arm")
			local att = hand and hand:FindFirstChild("RightGripAttachment")
			if not att then return end
			attach = hand.CFrame * att.CFrame
		end
		local rrot = rpart.CFrame.Rotation
		local wrot = rrot * toolRot(spec.kind, th, roll)
		-- Grip no sentido da solda: handle = attach * Grip^-1
		local g1 = CFrame.new(spec.g) * (wrot:Inverse() * attach.Rotation)
		if w and not st.viaProp then
			if st.lastC1 and not sameCF(w.C1, st.lastC1) then
				st.viaProp = true
			else
				w.C1 = g1
				st.lastC1 = g1
				return
			end
		end
		-- caminho pelo tool.Grip (com deteccao do sentido pela posicao real do cabo)
		if st.lt and (st.n or 0) >= 4 and not st.off then
			local exp = st.lrr * toolRot(spec.kind, st.lt, st.lr)
			local act = handle.CFrame
			local err = math.max(angBetween(exp.LookVector, act.LookVector), angBetween(exp.UpVector, act.UpVector))
			st.bad = (err > 0.6) and ((st.bad or 0) + 1) or 0
			if st.bad >= 4 then
				st.bad = 0
				st.n = 0
				st.flips = (st.flips or 0) + 1
				if st.flips <= 2 then
					st.mode = 3 - (st.mode or 1)
				else
					st.off = true
				end
			end
		end
		if st.off then return end
		local g
		if (st.mode or 1) == 1 then
			g = g1
		else
			g = attach:Inverse() * (CFrame.new(attach.Position) * wrot * CFrame.new(-spec.g))
		end
		tool.Grip = g
		st.lt, st.lr, st.lrr = th, roll, rrot
		st.n = (st.n or 0) + 1
	end
	local function driveRight(st, ch, rpart, pos, ez)
		local J = st.J
		if not (J and J.right.shoulder and J.right.shoulder.Parent) then
			J = armJoints(ch)
			st.J, st.k, st.waist = J, nil, nil
		end
		if not J.right.shoulder then return end
		local k = st.k
		if not (k and k.sh.Parent) then
			k = armChain(J.right)
			st.k = k
		end
		if not k then return end
		local sh = k.sh
		local p0 = sh.Part0.CFrame
		local rcf = rpart.CFrame
		local P = p0 * sh.C0.Position
		local tgt = P + rcf:VectorToWorldSpace(pos * k.reach)
		solveArm(k, p0, tgt, 1, rcf.RightVector, rcf.UpVector, -rcf.LookVector, ez)
		local hw = J.right.hand
		if hw and hw.Parent then hw.Transform = hw.Transform:Lerp(CFrame.new(), ez) end
		local waist = st.waist
		if waist == nil then
			waist = false
			for _, d in ipairs(ch:GetDescendants()) do
				if ARMS.isJoint(d) and d.Part0 and d.Part1 == sh.Part0 then waist = d break end
			end
			st.waist = waist
		end
		if waist and waist.Parent then
			local cr = waist.C0.Rotation
			if (cr.RightVector - Vector3.xAxis).Magnitude < 0.02 and (cr.UpVector - Vector3.yAxis).Magnitude < 0.02 then
				local fwd = math.clamp((-pos.Z - 0.5) / 0.45, 0, 1)
				local up = math.clamp((pos.Y - 0.3) / 0.5, 0, 1)
				waist.Transform = CFrame.Angles((-0.2 * fwd + 0.1 * up) * ez, 0, 0)
			end
		end
	end
	local function stepTool(tool, st, ch, hum, rpart, dt)
		local spec = st.spec
		local th, roll = spec.th, 0
		local u = st.use
		if u then
			local el = os.clock() - u.t0
			if el >= spec.len or (car and car.driver) then
				st.use = nil
				if st.waist and st.waist.Parent then st.waist.Transform = CFrame.new() end
			else
				local pos
				pos, th, roll = sample(spec.kf, el)
				local wgt = math.clamp(math.min(el / 0.12, (spec.len - el) / 0.14), 0, 1)
				local ez = wgt * wgt * (3 - 2 * wgt)
				if u.face and el < 0.3 and hum.MoveDirection.Magnitude < 0.1 then
					local cur = rpart.CFrame.LookVector
					cur = Vector3.new(cur.X, 0, cur.Z)
					if cur.Magnitude > 0.01 then
						local nl = cur.Unit:Lerp(u.face, 1 - math.exp(-dt * 16))
						if nl.Magnitude > 0.01 then
							rpart.CFrame = CFrame.lookAt(rpart.Position, rpart.Position + nl.Unit)
							rpart.AssemblyAngularVelocity = Vector3.zero
						end
					end
				end
				pcall(driveRight, st, ch, rpart, pos, ez)
			end
		end
		applyGrip(tool, st, ch, rpart, th, roll)
	end
	function T.hold(tool, nm)
		local spec = SPEC[nm]
		if not spec then return end
		active[tool] = { nm = nm, spec = spec }
		tool.AncestryChanged:Connect(function()
			if not tool:IsDescendantOf(game) then active[tool] = nil end
		end)
	end
	-- chamada ao clicar com a ferramenta: devolve o instante do impacto (s) ou nil se nao tiver animacao
	function T.playUse(tool, nm)
		local st = active[tool]
		if not (st and tool.Parent) then return nil end
		local ch, _hum, rpart = charParts()
		if not (ch and rpart and tool.Parent == ch) then return nil end
		local face
		local c = T.car
		if c and c.model and c.model.Parent and c.root then
			local tp, dist = T.carNear(c, rpart)
			if dist <= Config.ToolFx.Reach * S then
				local wp = c.root.CFrame:PointToWorldSpace(tp)
				local d = Vector3.new(wp.X - rpart.Position.X, 0, wp.Z - rpart.Position.Z)
				if d.Magnitude > 0.5 then face = d.Unit end
			end
		end
		st.use = { t0 = os.clock(), face = face }
		return st.spec.impact
	end
	track(RunService.Stepped:Connect(function(_, dt)
		if T.dead or not next(active) then return end
		dt = math.clamp(dt or 1 / 60, 1 / 240, 0.05)
		local ch, hum, rpart = charParts()
		if not (ch and rpart) then return end
		for tool, st in pairs(active) do
			if not tool.Parent then
				active[tool] = nil
			elseif tool.Parent == ch then
				local ok = pcall(stepTool, tool, st, ch, hum, rpart, dt)
				if not ok then st.use = nil end
			end
		end
	end))
end
ANIM.L = { J = nil, AJ = nil, ank = nil, ch = nil, cur = {}, jw = {}, aw = { R = 0, L = 0 }, lw = { R = 0, L = 0 }, ap = {}, lp = {}, ik = 0 }
ANIM.P = {
	RestHand = Vector3.new(-3.0, 3.6, 2.3),
	RoofL = Vector3.new(-2.9, 3.9, 0.4),
	FloorR = Vector3.new(-1.25, 1.25, 0.15),
	FloorL = Vector3.new(-1.95, 1.25, 0.25),
	ApexR = Vector3.new(-3.3, 2.4, 1.4),
	ApexL = Vector3.new(-3.0, 2.6, 0.8),
	DangleL = Vector3.new(-3.2, 1.7, 1.3),
}
function ANIM.limbRot(cf) return cf - cf.Position end
function ANIM.seg(t, a, b)
	local x = math.clamp((t - a) / (b - a), 0, 1)
	return x * x * (3 - 2 * x)
end
function ANIM.mild(x)
	x = math.clamp(x, 0, 1)
	return x + (x * x * (3 - 2 * x) - x) * 0.55
end
function ANIM.bez(a, b, c, u)
	local i = 1 - u
	return a * (i * i) + b * (2 * i * u) + c * (u * u)
end
function ANIM.arc(a, m, b, v)
	return ANIM.bez(a, m * 2 - (a + b) * 0.5, b, v)
end
function ANIM.limbJoints(ch)
	local map = {
		ls = { "LeftUpperArm", "Left Arm" }, rh = { "RightUpperLeg", "Right Leg" },
		lh = { "LeftUpperLeg", "Left Leg" }, rk = { "RightLowerLeg" }, lk = { "LeftLowerLeg" },
		waist = { "UpperTorso" }, neck = { "Head" },
	}
	local J = {}
	for _, d in ipairs(ch:GetDescendants()) do
		if ARMS.isJoint(d) and d.Part0 and d.Part1 then
			for key, names in pairs(map) do
				if not J[key] then
					for _, n in ipairs(names) do
						if d.Part1.Name == n then J[key] = d end
					end
				end
			end
		end
	end
	return J
end
function ANIM.limbRelease()
	local L = ANIM.L
	local J = L.J
	if J then
		for key, m in pairs(J) do
			if m.Parent and (L.jw[key] or 0) > 0 then m.Transform = CFrame.new() end
		end
	end
	L.cur, L.jw, L.aw, L.lw, L.ap, L.lp, L.ik = {}, {}, { R = 0, L = 0 }, { R = 0, L = 0 }, {}, {}, 0
end
function ANIM.doorHandleW(c)
	local X = c.doorX or CFrame.new()
	return c.cf:PointToWorldSpace(X:PointToWorldSpace(Vector3.new(-3.75 * S, 2.45 * S, 1.2 * S)))
end
function ANIM.wheelGrip(c, sd)
	local base = c.swBase and (c.cf * c.swBase) or (c.cf * CFrame.new(-1.55 * S, 3.0 * S, -0.85 * S))
	local a = (sd == "right") and GRIP_A or -GRIP_A
	local rim = 0.62 * S
	return base * Vector3.new(0, rim * math.cos(a), rim * math.sin(a))
end
function ANIM.solveLeg(k, p0n, tgt, sgn, bodyRight, bodyUp, bodyFront, ez, footRotW, kneeOut)
	local hip, knee, ankle = k.sh, k.elbow, k.ankle
	local P = p0n * hip.C0.Position
	local L1, L2 = k.L1, k.L2
	local lat = (tgt - P):Dot(bodyRight) * sgn
	if lat < -0.1 then tgt = tgt + bodyRight * sgn * (-0.1 - lat) end
	local toT = tgt - P
	local dist = toT.Magnitude
	if dist < 0.05 then return end
	local dirT = toT / dist
	local d = math.clamp(dist, (L1 + L2) * 0.55, (L1 + L2) * 0.985)
	local a = (L1 * L1 - L2 * L2 + d * d) / (2 * d)
	local h = math.sqrt(math.max(L1 * L1 - a * a, 0))
	local pole = bodyFront + bodyRight * (kneeOut * sgn) + bodyUp * 0.15
	local pp = pole - dirT * pole:Dot(dirT)
	if pp.Magnitude < 0.25 then
		pole = bodyUp + bodyRight * (0.3 * sgn)
		pp = pole - dirT * pole:Dot(dirT)
	end
	pole = pp.Magnitude > 1e-3 and pp.Unit or bodyFront
	local E = P + dirT * a + pole * h
	local uW = (E - P).Unit
	local lv = (P + dirT * d) - E
	local lW = lv.Magnitude > 1e-3 and lv.Unit or uW
	local uL = p0n:VectorToObjectSpace(uW)
	local Ru = armRotFromTo(k.d0, uL)
	local f0 = Ru * (k.rrSh * Vector3.new(0, 0, -1))
	f0 = f0 - uL * f0:Dot(uL)
	local pl = p0n:VectorToObjectSpace(pole)
	pl = pl - uL * pl:Dot(uL)
	if f0.Magnitude > 1e-3 and pl.Magnitude > 1e-3 then
		local roll = math.atan2(uL:Dot(f0:Cross(pl)), f0:Dot(pl))
		Ru = CFrame.fromAxisAngle(uL, roll) * Ru
	end
	local CF1 = CFrame.new(hip.C0.Position) * Ru * k.rrSh * CFrame.new(-hip.C1.Position)
	hip.Transform = hip.Transform:Lerp(hip.C0:Inverse() * CF1 * hip.C1, ez)
	local upperCF = p0n * CF1
	local R2 = armRotFromTo(k.d2, upperCF:VectorToObjectSpace(lW))
	local CF2 = CFrame.new(knee.C0.Position) * R2 * k.rrEl * CFrame.new(-knee.C1.Position)
	knee.Transform = CFrame.new():Lerp(knee.C0:Inverse() * CF2 * knee.C1, ez)
	if ankle and ankle.Parent and footRotW then
		local lowerCF = upperCF * CF2
		local function rot(cf) return cf - cf.Position end
		local T = rot(ankle.C0):Inverse() * rot(lowerCF):Inverse() * footRotW * rot(ankle.C1)
		ankle.Transform = CFrame.new():Lerp(T, ez)
	end
end
function ANIM.inPose(c, B, u, seatCF)
	local seg, P = ANIM.seg, ANIM.P
	local pT = seatCF.Position
	local function cl(v) return c.cf:PointToWorldSpace(v * S) end
	local function cv(x, y, z) return c.cf:VectorToWorldSpace(Vector3.new(x, y, z) * S) end
	local R = {}
	local kA = B.p0:Lerp(pT, 0.42) + cv(0, -0.45, 0)
	local kB = pT + cv(-0.5, 0.85, 0.2)
	if u < 0.28 then R.pos = B.p0:Lerp(kA, ANIM.mild(u / 0.28))
	elseif u < 0.58 then R.pos = kA:Lerp(kB, ANIM.mild((u - 0.28) / 0.3))
	elseif u < 0.8 then R.pos = kB:Lerp(pT, ANIM.mild((u - 0.58) / 0.22))
	else R.pos = pT end
	R.rot = B.o0:Lerp(seatCF.Rotation, seg(u, 0.25, 0.75))
	local env = seg(u, 0, 0.22) * (1 - seg(u, 0.5, 0.82))
	R.waist = Vector3.new(-42 * env, 0, 0)
	R.neck = Vector3.new(26 * env, 0, 0)
	local R0 = c.cf:PointToWorldSpace(B.R0l)
	local L0 = c.cf:PointToWorldSpace(B.L0l)
	local fR, fL = cl(P.FloorR), cl(P.FloorL)
	local carRot = c.cf.Rotation
	local posL = ANIM.arc(L0, cl(P.ApexL), fL, seg(u, 0.1, 0.55))
	local posR = ANIM.arc(R0, cl(P.ApexR), fR, seg(u, 0.32, 0.85))
	R.legL = { pos = posL, rot = B.o0:Lerp(carRot, seg(u, 0.1, 0.55)), w = 1 }
	R.legR = { pos = posR, rot = B.o0:Lerp(carRot, seg(u, 0.32, 0.85)), w = 1 }
	local RP, roofL, handle = cl(P.RestHand), cl(P.RoofL), ANIM.doorHandleW(c)
	R.armR = { pos = RP:Lerp(ANIM.wheelGrip(c, "right"), seg(u, 0.5, 0.85)), w = 1 }
	local lp
	if u < 0.25 then lp = handle:Lerp(roofL, seg(u, 0, 0.25))
	elseif u < 0.8 then lp = roofL
	else lp = roofL:Lerp(handle, seg(u, 0.8, 1)) end
	R.armL = { pos = lp, w = 1 }
	return R
end
function ANIM.outPose(c, X, u, seatCF)
	local seg, P = ANIM.seg, ANIM.P
	local function cl(v) return c.cf:PointToWorldSpace(v * S) end
	local function cv(x, y, z) return c.cf:VectorToWorldSpace(Vector3.new(x, y, z) * S) end
	local pT = seatCF.Position + cv(-0.2, 0, 0)
	local stand = X.standPos
	local kM = pT:Lerp(stand, 0.55) + cv(0, 0.2, 0)
	local R = {}
	if u < 0.45 then R.pos = pT:Lerp(kM, ANIM.mild(u / 0.45)) else R.pos = kM:Lerp(stand, ANIM.mild((u - 0.45) / 0.55)) end
	R.rot = X.r0:Lerp(X.outRot, seg(u, 0, 0.5))
	local env = seg(u, 0.08, 0.4) * (1 - seg(u, 0.62, 0.95))
	R.waist = Vector3.new(-36 * env, 0, 0)
	R.neck = Vector3.new(22 * env, 0, 0)
	local lk = c.cf.LookVector
	local GR = X.gnd + lk * (0.3 * S)
	local GL = X.gnd - lk * (0.3 * S)
	local carRot = c.cf.Rotation
	R.legL = { pos = ANIM.arc(cl(P.FloorL), cl(P.ApexL), GL, seg(u, 0.05, 0.42)), rot = carRot:Lerp(X.outRot, seg(u, 0.2, 0.45)), w = 1 }
	R.legR = { pos = ANIM.arc(cl(P.FloorR), cl(P.ApexR), GR, seg(u, 0.3, 0.78)), rot = carRot:Lerp(X.outRot, seg(u, 0.5, 0.78)), w = 1 }
	R.armR = { pos = ANIM.wheelGrip(c, "right"):Lerp(cl(P.RestHand), seg(u, 0.25, 0.55)), w = 1 - seg(u, 0.75, 0.95) }
	R.armL = { pos = ANIM.doorHandleW(c):Lerp(cl(P.RoofL), seg(u, 0, 0.3)), w = 1 - seg(u, 0.55, 0.8) }
	return R
end
function ANIM.limbTargets(c, now, rpart)
	local B, X, D = c.board, c.exiting, c.doorClose
	local cfgB, cfgX = Config.Board or {}, Config.Exit or {}
	local V3, seg, P = Vector3.new, ANIM.seg, ANIM.P
	local tgt, arms, legs = {}, {}, {}
	local seatCF = c.cf * SEAT_REL
	local function cl(v) return c.cf:PointToWorldSpace(v * S) end
	if B and B.ph ~= "walk" then
		local t = now - B.t0
		if B.ph == "open" then
			local u = math.clamp(t / (cfgB.OpenTime or 1.0), 0, 1)
			tgt.waist = V3(-14 * seg(u, 0, 0.3), 0, 0)
			arms.L = { pos = ANIM.doorHandleW(c), w = seg(u, 0, 0.3) }
			arms.R = { pos = cl(P.RestHand), w = seg(u, 0.1, 0.4) }
		else
			local u = 1
			if B.ph == "in" then u = math.clamp(t / (cfgB.InTime or 2.1), 0, 1) end
			local R = ANIM.inPose(c, B, u, seatCF)
			legs.R, legs.L = R.legR, R.legL
			if B.ph == "in" then
				tgt.waist, tgt.neck = R.waist, R.neck
				arms.R, arms.L = R.armR, R.armL
			else
				arms.R = { pos = ANIM.wheelGrip(c, "right"), w = 1 }
				if B.ph == "close" then
					local cu = math.clamp(t / (cfgB.CloseTime or 0.9), 0, 1)
					local lean = seg(cu, 0, 0.3) * (1 - seg(cu, 0.62, 1))
					tgt.waist = V3(-8 * lean, 0, 22 * lean)
					tgt.neck = V3(6 * lean, 24 * lean, 0)
					arms.L = { pos = ANIM.doorHandleW(c), w = seg(cu, 0, 0.2) * (1 - seg(cu, 0.85, 1)) }
				end
			end
		end
	elseif X then
		local t = now - X.t0
		if X.ph == "open" then
			local u = math.clamp(t / (cfgX.OpenTime or 0.9), 0, 1)
			tgt.waist = V3(-3 * seg(u, 0, 0.5), 0, 16 * seg(u, 0.1, 0.6))
			tgt.neck = V3(0, 18 * seg(u, 0.1, 0.6), 0)
			arms.R = { pos = ANIM.wheelGrip(c, "right"), w = 1 }
			arms.L = { pos = ANIM.doorHandleW(c), w = seg(u, 0, 0.3) }
			local rot = c.cf.Rotation
			legs.R = { pos = cl(P.FloorR), rot = rot, w = 1 }
			legs.L = { pos = cl(P.FloorL), rot = rot, w = 1 }
		else
			local u = math.clamp(t / (cfgX.OutTime or 2.0), 0, 1)
			local R = ANIM.outPose(c, X, u, seatCF)
			tgt.waist, tgt.neck = R.waist, R.neck
			arms.R, arms.L, legs.R, legs.L = R.armR, R.armL, R.legR, R.legL
		end
	elseif D then
		local tau = now - D.t0
		local CT = cfgX.CloseTime or 0.8
		local env = seg(tau, -0.35, 0.05) * (1 - seg(tau, CT * 0.75, CT + 0.1))
		local handle = ANIM.doorHandleW(c)
		if rpart and (handle - rpart.Position).Magnitude < 7 * S then
			arms.R = { pos = handle, w = env }
			tgt.waist = V3(-6, -22 * env, 0)
		end
	elseif c.driver and not c.boardFrom and (c.revLook or 0) > 0.02 then
		local yaw = (Config.DriveAnim and Config.DriveAnim.RevLookYaw) or 75
		tgt.neck = V3(0, -yaw * c.revLook, 0)
	end
	return tgt, arms, legs
end
function ANIM.limbStep(c, dt)
	if Config.LimbAnim == false then return end
	local ch, hum, rpart = charParts()
	local now = os.clock()
	local L = ANIM.L
	local tgt, arms, legs = {}, {}, {}
	if ch then tgt, arms, legs = ANIM.limbTargets(c, now, rpart) end
	local any = next(tgt) ~= nil or next(arms) ~= nil or next(legs) ~= nil
	if not any and not L.J then return end
	if not ch then L.J, L.AJ, L.ank, L.ch = nil, nil, nil, nil return end
	if L.ch ~= ch or not L.J then
		L.ch = ch
		L.J = ANIM.limbJoints(ch)
		L.AJ = armJoints(ch)
		L.ank = nil
		L.cur, L.jw, L.aw, L.lw, L.ap, L.lp = {}, {}, { R = 0, L = 0 }, { R = 0, L = 0 }, {}, {}
	end
	local active = false
	local k = math.min(1, dt * 12)
	for key, m in pairs(L.J) do
		if m.Parent and m.Part0 and m.Part1 then
			local want = tgt[key]
			local jw = L.jw[key] or 0
			jw = jw + ((want and 1 or 0) - jw) * math.min(1, dt * 8)
			if not want and jw < 0.01 then jw = 0 end
			L.jw[key] = jw
			if want then
				L.cur[key] = (L.cur[key] or want):Lerp(want, k)
			end
			local cur = L.cur[key]
			if jw > 0 and cur then
				active = true
				local c0 = ANIM.limbRot(m.C0)
				local T = c0:Inverse() * CFrame.Angles(math.rad(cur.X), math.rad(cur.Y), math.rad(cur.Z)) * c0
				local e = jw * jw * (3 - 2 * jw)
				m.Transform = m.Transform:Lerp(T, e)
			end
		end
	end
	local sk = rpart.CFrame
	local bR, bU, bB, bF = sk.RightVector, sk.UpVector, -sk.LookVector, sk.LookVector
	local J = L.J
	local waist = J.waist
	local upper
	if waist and waist.Parent and waist.Part0 and waist.Part1 then
		upper = waist.Part0.CFrame * waist.C0 * waist.Transform * waist.C1:Inverse()
	end
	for _, s in ipairs({ { "R", "right", 1 }, { "L", "left", -1 } }) do
		local key, name, sgn = s[1], s[2], s[3]
		local want = arms[key]
		if want then L.ap[key] = want.pos end
		local wt = want and want.w or 0
		local w0 = L.aw[key] or 0
		w0 = w0 + (wt - w0) * math.min(1, dt * 10)
		if wt <= 0 and w0 < 0.01 then w0 = 0 end
		L.aw[key] = w0
		if w0 > 0 and L.ap[key] and L.AJ and L.AJ[name] then
			local chn = armChain(L.AJ[name])
			if chn then
				active = true
				local p0 = chn.sh.Part0.CFrame
				if upper and chn.sh.Part0 == waist.Part1 then p0 = upper end
				solveArm(chn, p0, L.ap[key], sgn, bR, bU, bB, w0 * w0 * (3 - 2 * w0))
			end
		end
	end
	if J.rh and J.rk and J.lh and J.lk then
		if not L.ank then
			L.ank = {}
			for _, d in ipairs(ch:GetDescendants()) do
				if ARMS.isJoint(d) and d.Part0 and d.Part1 then
					if d.Part1.Name == "RightFoot" then L.ank.R = d
					elseif d.Part1.Name == "LeftFoot" then L.ank.L = d end
				end
			end
		end
		for _, s in ipairs({ { "R", J.rh, J.rk, 1 }, { "L", J.lh, J.lk, -1 } }) do
			local key, hip, knee, sgn = s[1], s[2], s[3], s[4]
			local want = legs[key]
			if want then L.lp[key] = want end
			local wt = want and want.w or 0
			local w0 = L.lw[key] or 0
			w0 = w0 + (wt - w0) * math.min(1, dt * 10)
			if wt <= 0 and w0 < 0.01 then w0 = 0 end
			L.lw[key] = w0
			local ank = L.ank[key]
			if w0 > 0 and L.lp[key] and ank and ank.Parent and hip.Parent and knee.Parent then
				local kk = armChain({ shoulder = hip, elbow = knee, hand = ank })
				if kk and kk.elbow and kk.L2 then
					kk.ankle = ank
					active = true
					local lift = ank.Part1.Size.Y * 0.5 + 0.05
					local p = L.lp[key].pos + Vector3.yAxis * lift
					ANIM.solveLeg(kk, hip.Part0.CFrame, p, sgn, bR, bU, bF, w0 * w0 * (3 - 2 * w0), L.lp[key].rot, 0.3)
				end
			end
		end
	end
	if not active and not any then
		L.J = nil
		ANIM.limbRelease()
	end
end
track(player.CharacterAdded:Connect(function()
	ANIM.L.J, ANIM.L.AJ, ANIM.L.ch = nil, nil, nil
	ANIM.L.cur, ANIM.L.jw, ANIM.L.ik = {}, {}, 0
end))
track(player.CharacterAdded:Connect(function()
	ARMS.on = false
	ARMS.w = 0
	ARMS.lean = 0
	ARMS.J = nil
	ARMS.waist = nil
	ARMS.ang = {}
	ARMS.shUntil, ARMS.shRaw = nil, 0
	ARMS.warned = nil
end))
do
	local LITE_NAMES = { off = "LITE DESATIVADO (visual completo)", lite = "MODO LITE ATIVADO", super = "MODO SUPER LITE ATIVADO" }
	local function say(msg)
		local ok = pcall(function()
			game:GetService("StarterGui"):SetCore("ChatMakeSystemMessage", { Text = "[Charger] " .. msg, Color = Color3.fromRGB(80, 170, 255) })
		end)
		pcall(function()
			local TCS = game:GetService("TextChatService")
			local ch = TCS:FindFirstChild("TextChannels") and TCS.TextChannels:FindFirstChild("RBXGeneral")
			if ch then ch:DisplaySystemMessage("[Charger] " .. msg) end
		end)
	end
	local lastCmd, lastT = nil, 0
	local function liteCmd(text)
		text = tostring(text or ""):gsub("^%s+", ""):gsub("%s+$", "")
		if text == "-4" then
			local ch, hum = charParts()
			local J = ARMS.J
			local function f(j) return j and "ok" or "NAO" end
			local n = 0
			for _ in pairs(ANIM.L.J or {}) do n = n + 1 end
			local blue = Color3.fromRGB(80, 170, 255)
			ARMS.say("rig=" .. (hum and tostring(hum.RigType) or "?") .. " | Animate=" .. ((ch and ch:FindFirstChild("Animate")) and "sim" or "nao") .. " | carro=" .. tostring(car ~= nil) .. " | motorista=" .. tostring(car ~= nil and car.driver ~= nil), blue)
			ARMS.say("ARMS.on=" .. tostring(ARMS.on) .. " | ombroD=" .. f(J and J.right.shoulder) .. " ombroE=" .. f(J and J.left.shoulder) .. " cotoveloD=" .. f(J and J.right.elbow) .. " | juntasLimb=" .. n, blue)
			ARMS.say("sobrescrito pelo jogo=" .. tostring(ARMS.ovr or 0) .. " | quadros mantidos=" .. tostring(ARMS.keep or 0), blue)
			return
		end
		local mode = (text == "-1" and "off") or (text == "-2" and "lite") or (text == "-3" and "super") or nil
		if not mode then return end
		local now = os.clock()
		if lastCmd == text and now - lastT < 0.6 then return end
		lastCmd, lastT = text, now
		Config.LiteMode = mode
		LITE = mode ~= "off"
		carTpl = nil
		if car and not car.driver and not car.cine then
			CINE.destroy()
			spawnCar()
			say(LITE_NAMES[mode] .. " - carro reconstruido.")
		elseif car then
			say(LITE_NAMES[mode] .. " - vale a partir do proximo spawn.")
		else
			say(LITE_NAMES[mode] .. ".")
		end
	end
	track(player.Chatted:Connect(liteCmd))
	pcall(function()
		local TCS = game:GetService("TextChatService")
		track(TCS.MessageReceived:Connect(function(m)
			if m.TextSource and m.TextSource.UserId == player.UserId then liteCmd(m.Text) end
		end))
	end)
	task.delay(3, function()
		local mname = (Config.LiteMode == "super" and "3 (SUPER LITE)") or (Config.LiteMode == "lite" and "2 (LITE)") or "1 (COMPLETO)"
		say("Modo atual: " .. mname .. ". Digite no chat para trocar:")
		say("-1 = COMPLETO: todos os detalhes do carro, sombras e fumaca/derrapagem normais.")
		say("-2 = LITE: tira detalhes pequenos (parafusos e furos dos discos). Visual quase igual, um pouco mais leve.")
		say("-3 = SUPER LITE: tira mais detalhes (frisos, logos, desenhos dos pneus/rodas), sem sombra nas pecas, menos fumaca, sem fumaca de escapamento, menos marcas de pneu. Para celular fraco.")
		say("O carro e reconstruido ao trocar. Dica: -4 mostra diagnostico dos bracos.")
	end)
end
-- Pre-carregamento de sons e texturas, com caixa de aviso e barra de progresso
do
	local list, seen = {}, {}
	local function add(v)
		if type(v) == "string" and v:find("^rbxasset") and not seen[v] then
			seen[v] = true
			list[#list + 1] = v
		end
	end
	for k, v in pairs(Config) do
		if type(v) == "string" and tostring(k):find("Sound") then add(v) end
		if type(v) == "table" then
			for k2, v2 in pairs(v) do
				if type(v2) == "string" and tostring(k2):find("Sound") then add(v2) end
			end
		end
	end
	add("rbxasset://textures/particles/smoke_main.dds")
	add("rbxasset://textures/particles/sparkles_main.dds")
	add("rbxasset://textures/particles/fire_main.dds")
	local total = #list
	if total > 0 then
		local box = Instance.new("Frame")
		box.Name = "PreloadBox"
		box.AnchorPoint = Vector2.new(0.5, 0)
		box.Position = UDim2.new(0.5, 0, 0, 70)
		box.Size = UDim2.fromOffset(290, 62)
		box.BackgroundColor3 = PANEL
		box.BackgroundTransparency = 0.12
		box.BorderSizePixel = 0
		local bc = Instance.new("UICorner")
		bc.CornerRadius = UDim.new(0, 10)
		bc.Parent = box
		local bs = Instance.new("UIStroke")
		bs.Color = AMBER
		bs.Thickness = 1.5
		bs.Parent = box
		local lbl = Instance.new("TextLabel")
		lbl.BackgroundTransparency = 1
		lbl.Position = UDim2.fromOffset(10, 6)
		lbl.Size = UDim2.new(1, -20, 0, 28)
		lbl.Font = FONT
		lbl.TextSize = 15
		lbl.TextColor3 = Color3.fromRGB(235, 235, 235)
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Text = "Charger: carregando recursos 0/" .. total
		lbl.Parent = box
		local barBg = Instance.new("Frame")
		barBg.Position = UDim2.fromOffset(10, 40)
		barBg.Size = UDim2.new(1, -20, 0, 8)
		barBg.BackgroundColor3 = DIMC
		barBg.BorderSizePixel = 0
		local bgc = Instance.new("UICorner")
		bgc.CornerRadius = UDim.new(1, 0)
		bgc.Parent = barBg
		barBg.Parent = box
		local bar = Instance.new("Frame")
		bar.Size = UDim2.fromScale(0, 1)
		bar.BackgroundColor3 = AMBER
		bar.BorderSizePixel = 0
		local brc = Instance.new("UICorner")
		brc.CornerRadius = UDim.new(1, 0)
		brc.Parent = bar
		bar.Parent = barBg
		box.Parent = gui
		task.spawn(function()
			local done = 0
			pcall(function()
				game:GetService("ContentProvider"):PreloadAsync(list, function()
					done = done + 1
					if box.Parent then
						lbl.Text = "Charger: carregando recursos " .. math.min(done, total) .. "/" .. total
						bar.Size = UDim2.fromScale(math.clamp(done / total, 0, 1), 1)
					end
				end)
			end)
			if box.Parent then
				lbl.Text = "Charger: tudo carregado!"
				bar.Size = UDim2.fromScale(1, 1)
				bar.BackgroundColor3 = GREEN
				task.wait(1.5)
				pcall(function()
					TweenService:Create(box, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play()
					TweenService:Create(lbl, TweenInfo.new(0.5), { TextTransparency = 1 }):Play()
					TweenService:Create(bs, TweenInfo.new(0.5), { Transparency = 1 }):Play()
					TweenService:Create(barBg, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play()
					TweenService:Create(bar, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play()
				end)
				task.wait(0.6)
				box:Destroy()
			end
		end)
	end
end
function PERF.cut(c, why)
	c._shadowCut = true
	local P = Config.Perf
	local keep, cut = (P.KeepShadowSize or 4) * S, 0
	for _, d in ipairs(c.model:GetDescendants()) do
		if d:IsA("BasePart") and d.CastShadow and d.Size.Magnitude < keep then
			d.CastShadow = false
			cut = cut + 1
		end
	end
	if P.Log then
		warn(string.format("[CHARGER-PERF] %s: sombra desligada em %d pecas (so projecao de sombra, geometria intacta)", why, cut))
	end
end
function PERF.govern(rawDt)
	local P = Config.Perf
	local c = car
	if not (P and P.AutoShadow) or not (c and c.model and c.model.Parent) or c.cine or c._shadowCut then
		PERF.fpsAcc, PERF.fpsN, PERF.fpsLow = 0, 0, 0
		return
	end
	if P.MobileShadowCut and UIS.TouchEnabled and not UIS.KeyboardEnabled then
		PERF.cut(c, "celular")
		return
	end
	if os.clock() - (c._born or 0) < 4 then
		PERF.fpsAcc, PERF.fpsN, PERF.fpsLow = 0, 0, 0
		return
	end
	PERF.fpsAcc = PERF.fpsAcc + rawDt
	PERF.fpsN = PERF.fpsN + 1
	if PERF.fpsAcc < 1 then return end
	local fps = PERF.fpsN / PERF.fpsAcc
	PERF.fpsAcc, PERF.fpsN = 0, 0
	if fps < (P.LowFps or 35) then PERF.fpsLow = PERF.fpsLow + 1 else PERF.fpsLow = 0 end
	if PERF.fpsLow >= 2 then PERF.cut(c, string.format("FPS %.0f", fps)) end
end
local STEP_ID = "ChargerStep"
pcall(function() RunService:UnbindFromRenderStep(STEP_ID) end)
RunService:BindToRenderStep(STEP_ID, Enum.RenderPriority.Camera.Value - 2, function(dt)
	pcall(PERF.govern, dt)
	dt = math.clamp(dt, 1 / 240, 0.05)
	local c = car
	if c and c.model.Parent then
		filterT = filterT - dt
		if filterT <= 0 then
			filterT = 0.5
			refreshFilter()
		end
		if c.cine then
			local okC = pcall(CINE.step, c, dt)
			if not okC then pcall(CINE.abort, c) end
		else
			stepCar(c, dt)
		end
		if c.model.Parent then
			carVisuals(c, dt)
			if c.doorClose then pcall(ANIM.doorCloseStep, c) end
			if c.driver then
				holdChar(c)
			end
		end
	else
		if c then car = nil end
	end
	local okH, errH = pcall(updateHud, dt)
	if not okH and not HUDC.warned then
		HUDC.warned = true
	end
end)
track(RunService.Stepped:Connect(function(_, dt)
	dt = math.clamp(dt or 1 / 60, 1 / 240, 0.05)
	local c = car
	if c and c.model and c.model.Parent then
		local okL, errL = pcall(ANIM.limbStep, c, dt)
		if not okL then armWarn("limb:", errL) end
		if c.driver or ARMS.on then
			local okA, errA = pcall(driveArms, c, dt)
			if not okA then armWarn(errA) end
		end
	elseif ARMS.on then
		pcall(releaseArms)
	end
end))
local FP_ID = "ChargerFirstPerson"
pcall(function() RunService:UnbindFromRenderStep(FP_ID) end)
RunService:BindToRenderStep(FP_ID, Enum.RenderPriority.Camera.Value + 1, function()
	pcall(CAM.fpStep)
end)
genv[CLEANUP_KEY] = function()
	PERF.abort = true
	pcall(function() RunService:UnbindFromRenderStep(STEP_ID) end)
	pcall(function() RunService:UnbindFromRenderStep(FP_ID) end)
	pcall(CAM.reset)
	pcall(releaseArms)
	pcall(ANIM.limbRelease)
	pcall(CINE.destroy)
	pcall(HOOD.T.cleanup)
	pcall(K.destroy)
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
	pcall(function() gui:Destroy() end)
	pcall(function() if skidFolder then skidFolder:Destroy() end end)
	genv[CLEANUP_KEY] = nil
end
end, debug.traceback)
if not __ok then
	pcall(function()
		game:GetService("StarterGui"):SetCore("ChatMakeSystemMessage", { Text = "[Charger] ERRO FATAL: " .. tostring(__err), Color = Color3.fromRGB(255, 80, 80) })
	end)
	warn("[Charger] ERRO FATAL: " .. tostring(__err))
end
