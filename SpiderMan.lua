-- AVISO: NÃO ADICIONAR COMENTÁRIOS NESTE CÓDIGO.
local ok0, err0 = xpcall(function()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local Debris = game:GetService("Debris")
if not game:IsLoaded() then game.Loaded:Wait() end
local player = Players.LocalPlayer
while not player do task.wait(); player = Players.LocalPlayer end

if _G.__SPIDER_JXZ_CLEANUP then pcall(_G.__SPIDER_JXZ_CLEANUP) end

local Config = {
	Key = Enum.KeyCode.E,
	ClimbKey = Enum.KeyCode.Q,
	SprintKey = Enum.KeyCode.LeftShift,
	SprintSpeed = 38,
	SprintAnim = "rbxassetid://85769408710168",
	SprintAnimSpeed = 1,
	ClimbIdleAnim = "rbxassetid://80962050925505",
	ClimbMoveAnim = "rbxassetid://97796906157079",
	ClimbAnimRefSpeed = 16,
	PackSprint = 124864749745421,
	PackClimb = 0,
	PackClimbIdle = 0,
	ClimbIdleFrozen = false,
	ClimbRot = -90,
	ClimbBodyGap = 1,
	ClimbAnimMinSpeed = 0.3,
	ClimbAnimMaxSpeed = 3,
	ClimbWallDot = 0.8,

	MaxDist = 230,
	MinDist = 14,
	MinAbove = 18,
	AllowSkyAnchor = true,
	SkyForward = 60,
	SkyUp = 75,
	WebFlyTime = 0.14,
	ShotCooldown = 0.25,

	HoldToSwing = true,
	GroundClear = 8,
	FastReel = 45,
	PullImpulse = 12,
	ForwardImpulse = 6,
	GroundHop = 18,
	Pump = 0,
	Steer = 28,
	TurnRate = 1.9,
	MaxWebTurn = 110,
	SideAnchor = 0.35,
	DiveGravity = 0.22,
	ApexFloat = 0.30,
	AntiGravity = 0,
	ReelSpeed = 4,
	MinRope = 16,
	MinRopeFrac = 0.45,
	MaxSpeed = 150,
	AutoRelease = false,
	AutoReleaseDot = -0.38,
	ReleaseBoost = 1.0,
	ReleaseUp = 0,

	FlipMinSpeed = 45,
	FlipTime = 0.75,
	LandAnimMinFall = 42,

	DynamicFOV = true,
	MaxFOVAdd = 20,

	SenseKey = Enum.KeyCode.G,
	DodgeKey = Enum.KeyCode.F,
	SenseRadius = 70,
	SenseTime = 1.1,
	SenseMinSpeed = 16,
	SenseAuto = true,
	SenseKillerRadius = 45,
	SenseDanger = 18,
	SenseProjSpeed = 18,
	SenseProjTime = 0.7,
	DodgeCooldown = 0.6,
	SenseKillerWords = { "killer", "assassin", "assassino", "murder", "murderer", "slasher", "psycho", "monster", "beast", "zombie", "enemy", "boss" },
	SenseWeaponWords = { "knife", "faca", "sword", "espada", "axe", "machado", "gun", "revolver", "pistol", "katana", "blade", "scythe", "chainsaw", "dagger" },
	DodgeSpeed = 55,
	DodgeUp = 46,
	GrabKey = Enum.KeyCode.T,
	GrabRange = 200,
	GrabMaxMass = 3000,
	GrabReelSpeed = 90,
	GrabOrbit = 7,
	GrabSpin = 7,
	GrabThrow = 230,
	DualKey = Enum.KeyCode.R,
	DualRange = 320,
	DualMinDist = 12,
	DualPullTime = 0.52,
	DualPullBack = 4.5,
	DualStartSpeed = 110,
	DualMaxSpeed = 210,
	DualAccel = 320,
	DualEndHop = 32,
	DualAirGround = 3.5,
	DualAirSpin = 1,

	GlideKey = Enum.KeyCode.P,
	SoundPull = "rbxassetid://70842048363619",
	SoundPullVol = 1,
	GlideWebWidth = 0.07,
	GlideWebSag = 0.035,
	GlideWebInset = 0.55,
	GlideWebLeg = 0.7,
	GlideWebLegGap = 0.55,
	GlideWebFlutter = 0.22,
	GlideSpeed = 78,
	GlideMinSpeed = 34,
	GlideMaxSpeed = 175,
	GlideEnergy = 52,
	GlideDrag = 0.55,
	GlideSink = 0.07,
	GlideTurn = 1.7,
	GlideThrust = 16,
	GlidePitchRate = 2.2,
	GlideMaxClimb = 0.55,
	GlideMaxDive = 1.2,
	GlideLaunchUp = 46,
	GlideLaunchForward = 34,
	GlideOpenTime = 0.35,
	GlideWing = 0.35,

	SoundShoot = "rbxassetid://125810333784296",
	SoundShootVol = 0.8,

	WebColor = Color3.fromRGB(245, 248, 255),
	WebWidth = 0.14,
	AimCamUp = 2,
	AimCamRate = 6,

	Anim = {
		LimbRate = 15,
		RootRate = 9,
		NeckRate = 12,
		IKRate = 20,
		ShootTime = 0.20,
	},

	Drone = {
		Scale = 0.5, -- TAMANHO FINAL do mini bot (v39). Velocidade, pulo, passos e câmera acompanham.
		Radius = 0.9,
		Range = 320,
		Speed = 46,
		Turbo = 2.3,
		Accel = 6,
		ChaseSpeed = 140,
		FollowSpeed = 260,
		EmergeTime = 2.3,       -- duração total do lançamento (voo + pouso + assentar)
		EmergeFlight = 0.7,     -- fração do lançamento que é voo em arco (o resto é pouso)
		RetractWind = 0.26,     -- tempo de preparação (agacha) antes de saltar de volta pra você
		HoverSide = 2.4,
		HoverUp = 3.6,
		HoverBack = 0.4,

		-- ===== MODO CAMINHADA =====
		-- Walk = true  -> o mini bot ANDA no chão com as pernas (padrão)
		-- Walk = false -> volta ao comportamento antigo (voando)
		Walk = true,
		BodyHeight = 1.75,   -- altura do corpo em relação ao chão
		WalkSpeed = 24,      -- velocidade controlando o mini bot
		WalkTurbo = 1.8,     -- multiplicador do SHIFT (correr)
		WalkAccel = 9,
		WalkFollow = 30,     -- velocidade seguindo você
		WalkChase = 42,      -- velocidade perseguindo alvo
		WalkOrbitRadius = 10,
		WalkTeleport = 110,  -- se ficar mais longe que isso, reaparece perto de você
		JumpPower = 38,
		StepLength = 1.7,    -- distância que a pata aguenta antes de dar um passo
		StepTime = 0.2,
		StepLift = 0.65,
		OrbitRadius = 14,
		OrbitHeight = 6.5,
		OrbitSpeed = 0.32,
		PickRange = 600,
		AssistAngle = 9,
		CamDist = 9,
		CamMin = 3,
		CamMax = 22,
		FOV1 = 88,
		FOV3 = 74,
		Sens = 0.0042,
		LaunchKey = Enum.KeyCode.Y,
		TargetKey = Enum.KeyCode.U,
		ClearKey = Enum.KeyCode.X,   -- desmarca o alvo do mini bot
		VisionKey = Enum.KeyCode.B,  -- alterna visão: normal / noturna / térmica (no controle)
		MapKey = Enum.KeyCode.N,     -- liga/desliga o mapa de reconhecimento
		Map = { Cells = 32, Range = 110, Size = 170, Budget = 48, Refresh = 6 },
		ControlKey = Enum.KeyCode.I,
		ViewKey = Enum.KeyCode.V,
		DownKey = Enum.KeyCode.LeftControl,
	},

	UI = {
		Face = Color3.fromRGB(27, 31, 43),
		FaceHi = Color3.fromRGB(37, 42, 58),
		Base = Color3.fromRGB(9, 11, 16),
		Edge = Color3.fromRGB(56, 63, 84),
		Red = Color3.fromRGB(230, 36, 41),
		Blue = Color3.fromRGB(46, 108, 230),
		Gold = Color3.fromRGB(255, 184, 28),
		Text = Color3.fromRGB(228, 231, 240),
		Muted = Color3.fromRGB(122, 130, 150),
	},
}

local PK = {}

PK.id = function(packId, nome)
	local ok, res = pcall(function() return game:GetObjects("rbxassetid://" .. packId) end)
	if not ok or type(res) ~= "table" then return nil end
	local primeira
	for _, inst in ipairs(res) do
		if inst:IsA("Animation") then
			primeira = primeira or inst.AnimationId
			if inst.Name == nome then return inst.AnimationId end
		end
		for _, d in ipairs(inst:GetDescendants()) do
			if d:IsA("Animation") then
				primeira = primeira or d.AnimationId
				if d.Name == nome then return d.AnimationId end
			end
		end
	end
	return primeira
end

PK.doAnimate = function(ch, pasta)
	local an = ch and ch:FindFirstChild("Animate")
	local f = an and an:FindFirstChild(pasta)
	return f and f:FindFirstChildWhichIsA("Animation")
end

PK.load = function(animator, id, fallbackAnim)
	local a = Instance.new("Animation")
	a.AnimationId = id
	local ok, tr = pcall(animator.LoadAnimation, animator, a)
	if ok and tr then
		local t = 0
		while tr.Length == 0 and t < 2 do t += task.wait() end
		if tr.Length > 0 then return tr end
		pcall(function() tr:Destroy() end)
	end
	local okG, objs = pcall(function() return game:GetObjects(id) end)
	if okG and type(objs) == "table" and objs[1] then
		local o = objs[1]
		local an = o:IsA("Animation") and o or o:FindFirstChildWhichIsA("Animation", true)
		if an then
			local ok2, tr2 = pcall(animator.LoadAnimation, animator, an)
			if ok2 and tr2 then return tr2 end
		end
	end
	if fallbackAnim then
		local ok3, tr3 = pcall(animator.LoadAnimation, animator, fallbackAnim)
		if ok3 and tr3 then return tr3 end
	end
	return nil
end

PK.k = 0

do
	local rid = Config.PackSprint > 0 and PK.id(Config.PackSprint, "RunAnim")
	if rid then Config.SprintAnim = rid end
	local cid = Config.PackClimb > 0 and PK.id(Config.PackClimb, "ClimbAnim")
	if cid then
		Config.ClimbMoveAnim = cid
	end
	local iid = Config.PackClimbIdle > 0 and PK.id(Config.PackClimbIdle, "Animation1")
	if iid then
		Config.ClimbIdleAnim = iid
		Config.ClimbIdleFrozen = false
	end
end

local V3 = Vector3.new
local rad, deg = math.rad, math.deg
local exp, sin, cos, atan2 = math.exp, math.sin, math.cos, math.atan2
local function clamp(x, a, b) return math.max(a, math.min(b, x)) end
local function sm01(x) x = clamp(x, 0, 1) return x * x * (3 - 2 * x) end

local conns = {}
local function track(cn) conns[#conns + 1] = cn return cn end

local lastDbg, lastDbgT = "", 0
local function dbg(msg)
	msg = tostring(msg)
	warn("[ARANHA] " .. msg)
	if msg == lastDbg and os.clock() - lastDbgT < 4 then return end
	lastDbg, lastDbgT = msg, os.clock()
end

local function charParts()
	local ch = player.Character
	if not ch then return nil end
	local hum = ch:FindFirstChildOfClass("Humanoid")
	local rp = ch:FindFirstChild("HumanoidRootPart")
	if hum and rp and hum.Health > 0 then return ch, hum, rp end
	return nil
end

local function rotOnly(cf) return cf - cf.Position end

local function jointRot(j, rotCF)
	local c0 = rotOnly(j.C0)
	return c0:Inverse() * rotCF * c0
end
local function angs(x, y, z)
	return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0))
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
	return CFrame.fromAxisAngle(axis.Unit, math.acos(clamp(dp, -1, 1)))
end

local function armChain(j)
	local sh = j.shoulder
	if not (sh and sh.Parent and sh.Part0 and sh.Part1) then return nil end
	local elbow, hand = j.elbow, j.hand
	if elbow and not (elbow.Parent and elbow.Part0 == sh.Part1 and elbow.Part1) then elbow = nil end
	if hand and not (elbow and hand.Parent and hand.Part0 == elbow.Part1 and hand.Part1) then hand = nil end
	local rrSh = rotOnly(sh.C0) * rotOnly(sh.C1):Inverse()
	local v1 = elbow and (elbow.C0.Position - sh.C1.Position) or V3(0, -1, 0)
	if v1.Magnitude < 1e-3 then v1 = V3(0, -1, 0) end
	local k = { sh = sh, elbow = elbow, hand = hand, rrSh = rrSh, d0 = rrSh * v1, L1 = sh.Part1.Size.Y * 0.95 }
	if elbow then
		k.L1 = (elbow.C0.Position - sh.C1.Position).Magnitude
		k.L2 = elbow.Part1.Size.Y * 0.9
		local v2 = V3(0, -1, 0)
		if hand then
			local hv = hand.C0.Position - elbow.C1.Position
			if hv.Magnitude > 1e-3 then v2 = hv end
			k.L2 = hv.Magnitude + hand.Part1.Size.Y * 0.4
		end
		k.rrEl = rotOnly(elbow.C0) * rotOnly(elbow.C1):Inverse()
		k.d2 = k.rrEl * v2
	end
	k.reach = (k.L2 and (k.L1 + k.L2) or k.L1) * 0.97
	return k
end

local function solveArm(k, p0n, tgt, sgn, bodyRight, bodyUp, bodyBack)
	local sh, elbow = k.sh, k.elbow
	local P = p0n * sh.C0.Position
	local toT = tgt - P
	local dist = toT.Magnitude
	if dist < 0.05 then return nil end
	local dirT = toT / dist
	local uW, lW = dirT, nil
	if k.L2 then
		local L1, L2 = k.L1, k.L2
		local d = math.min(dist, (L1 + L2) * 0.999)
		local a = (L1 * L1 - L2 * L2 + d * d) / (2 * d)
		local h = math.sqrt(math.max(L1 * L1 - a * a, 0))
		local pole = bodyRight * (0.45 * sgn) - bodyUp + bodyBack * 0.15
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
	local eb = nil
	if elbow and lW and k.d2 then
		local upperCF = p0n * CF1
		local R2 = armRotFromTo(k.d2, upperCF:VectorToObjectSpace(lW))
		local CF2 = CFrame.new(elbow.C0.Position) * R2 * k.rrEl * CFrame.new(-elbow.C1.Position)
		eb = elbow.C0:Inverse() * CF2 * elbow.C1
	end
	return B, eb
end

local ROLES = {
	root  = { "LowerTorso", "Torso" },
	waist = { "UpperTorso" },
	neck  = { "Head" },
	rsh   = { "RightUpperArm", "Right Arm" },
	lsh   = { "LeftUpperArm", "Left Arm" },
	rel   = { "RightLowerArm" },
	lel   = { "LeftLowerArm" },
	rwr   = { "RightHand" },
	lwr   = { "LeftHand" },
	rhip  = { "RightUpperLeg", "Right Leg" },
	lhip  = { "LeftUpperLeg", "Left Leg" },
	rkn   = { "RightLowerLeg" },
	lkn   = { "LeftLowerLeg" },
	ran   = { "RightFoot" },
	lan   = { "LeftFoot" },
}

local function wrapAC(d)
	local a0, a1 = d.Attachment0, d.Attachment1
	if not (a0 and a1 and a0.Parent and a1.Parent) then return nil end
	local p0, p1 = a0.Parent, a1.Parent
	if not (p0:IsA("BasePart") and p1:IsA("BasePart")) then return nil end
	return setmetatable({}, {
		__index = function(_, k)
			if k == "Part0" then return p0 end
			if k == "Part1" then return p1 end
			if k == "C0" then return a0.CFrame * d.C0 end
			if k == "C1" then return a1.CFrame * d.C1 end
			return d[k]
		end,
		__newindex = function(_, k, v) d[k] = v end,
	})
end

local function buildRig(ch)
	local hum = ch:FindFirstChildOfClass("Humanoid")
	local hrp = ch:FindFirstChild("HumanoidRootPart")
	if not (hum and hrp) then return nil end
	local R = { ch = ch, hum = hum, hrp = hrp, J = {}, byP1 = {}, list = {} }
	for _, d in ipairs(ch:GetDescendants()) do
		local isMotor = d:IsA("Motor6D")
		local isAC = (not isMotor) and d:IsA("AnimationConstraint")
		local j = nil
		if isMotor then
			j = d
		elseif isAC then
			j = wrapAC(d)
		end
		if j and j.Part0 and j.Part1 then
			R.byP1[j.Part1] = j
			for role, names in pairs(ROLES) do
				if not R.J[role] then
					for _, n in ipairs(names) do
						if j.Part1.Name == n then R.J[role] = j end
					end
				end
			end
		end
	end
	local J = R.J
	local missing = {}
	for _, role in ipairs({ "root", "rsh", "lsh" }) do
		if not J[role] then missing[#missing + 1] = role end
	end
	if #missing > 0 then
		local n = 0
		for _ in pairs(R.byP1) do n = n + 1 end
		return nil, "rig nao reconhecido (faltou: " .. table.concat(missing, ",") .. " | juntas achadas: " .. n .. ")"
	end
	if J.root.Part0 ~= hrp then
		return nil, "RootJoint nao liga ao HumanoidRootPart"
	end
	R.isR15 = hum.RigType == Enum.HumanoidRigType.R15
	R.armR = armChain({ shoulder = J.rsh, elbow = J.rel, hand = J.rwr })
	R.armL = armChain({ shoulder = J.lsh, elbow = J.lel, hand = J.lwr })
	if not (R.armR and R.armL) then return nil, "nao montou a cadeia dos bracos" end
	for _, m in pairs(J) do R.list[#R.list + 1] = m end
	return R
end

local function predCF(R, part, depth)
	depth = depth or 0
	if part == R.hrp or depth > 6 then return part.CFrame end
	local j = R.byP1[part]
	if not (j and j.Part0) then return part.CFrame end
	return predCF(R, j.Part0, depth + 1) * j.C0 * j.Transform * j.C1:Inverse()
end

local Rig = nil
local Cur = {}
local P = {
	engaged = false, want = false, w = 0,
	phase = "none", t = 0, side = 1,
	pitch = 0, roll = 0, yaw = 0, flip = 0, flipT = 0,
	fall = 0, landT = 0, fov0 = nil, animate = nil, animWas = false,
	air0 = 0,
}

local function commit(j, tgt, rate, dt)
	if not (j and j.Parent) then return end
	local cur = Cur[j] or CFrame.new()
	cur = cur:Lerp(tgt or CFrame.new(), 1 - exp(-rate * dt))
	Cur[j] = cur
	if P.w >= 0.999 then j.Transform = cur else j.Transform = CFrame.new():Lerp(cur, P.w) end
end

local function resetJoints()
	if Rig then
		for _, j in ipairs(Rig.list) do
			if j.Parent then j.Transform = CFrame.new() end
		end
	end
	Cur = {}
end

local Sw = {
	on = false, flying = false, side = -1, t = 0, lastShot = 0,
	anchorPos = nil, anchorNormal = nil, folder = nil, anchor = nil,
	handAtt = nil, beam = nil, rope = nil, vf = nil, att0 = nil,
	flyT = 0, flyDur = 0.14, startPos = nil, len = 0,
}

local Z = { on = false, extra = {}, gl = { on = false, open = 0, t = 0, speed = 0, gamma = 0, bank = 0, steer = 0 } }
local Dr = { out = false, ctrl = false }

local function newFolder()
	if not (Sw.folder and Sw.folder.Parent) then
		Sw.folder = Instance.new("Folder")
		Sw.folder.Name = "SpiderWeb_JXz"
		Sw.folder.Parent = Workspace
	end
	return Sw.folder
end

local function playSound(id, vol, pitch)
	pcall(function()
		local s = Instance.new("Sound")
		s.SoundId = id
		s.Volume = vol or 0.5
		s.PlaybackSpeed = pitch or 1
		s.Parent = Workspace
		s:Play()
		Debris:AddItem(s, 2)
	end)
end

local function raycastParams()
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	local ign = { player.Character }
	if Sw.folder then ign[#ign + 1] = Sw.folder end
	rp.FilterDescendantsInstances = ign
	rp.RespectCanCollide = true
	return rp
end

local function pickAnchor(hrp)
	local cam = Workspace.CurrentCamera
	local rp = raycastParams()
	local pos = hrp.Position
	local look = cam and cam.CFrame.LookVector or hrp.CFrame.LookVector
	local flat = V3(look.X, 0, look.Z)
	if flat.Magnitude < 0.05 then
		local hl = hrp.CFrame.LookVector
		flat = V3(hl.X, 0, hl.Z)
	end
	flat = flat.Magnitude > 0.01 and flat.Unit or V3(0, 0, -1)

	local function valid(res)
		if not res then return false end
		local d = (res.Position - pos).Magnitude
		return d >= Config.MinDist and d <= Config.MaxDist + 20 and res.Position.Y > pos.Y + Config.MinAbove
	end

	local _, hm = charParts()
	local md = hm and hm.MoveDirection or V3(0, 0, 0)
	local aim = flat
	if md.Magnitude > 0.1 then
		local mix = flat * 0.5 + V3(md.X, 0, md.Z)
		if mix.Magnitude > 0.1 then aim = mix.Unit end
	end
	local right = V3(-aim.Z, 0, aim.X)
	local sided = (aim + right * (-Sw.side * Config.SideAnchor)).Unit

	if cam then
		local res = Workspace:Raycast(cam.CFrame.Position, look * (Config.MaxDist + 60), rp)
		if valid(res) then return res.Position, res.Normal, true end
	end

	local dir = (sided * 0.65 + V3(0, 0.85, 0)).Unit
	local res2 = Workspace:Raycast(pos, dir * Config.MaxDist, rp)
	if valid(res2) then return res2.Position, res2.Normal, true end

	if Config.AllowSkyAnchor then
		return pos + sided * Config.SkyForward + V3(0, Config.SkyUp, 0), -flat, false
	end
	return nil
end

local function handPartFor(R, side)
	local J = R.J
	local j = (side == 1) and (J.rwr or J.rsh) or (J.lwr or J.lsh)
	return j and j.Part1 or nil
end

local function destroyWeb()
	for _, o in ipairs(Z.extra) do pcall(function() o:Destroy() end) end
	table.clear(Z.extra)
	Sw.dual = false
	for _, k in ipairs({ "vf", "rope", "beam", "att0", "handAtt" }) do
		local o = Sw[k]
		if o then pcall(function() o:Destroy() end) end
		Sw[k] = nil
	end
	if Sw.anchor then
		local a = Sw.anchor
		Sw.anchor = nil
		pcall(function() a:Destroy() end)
	end
end

local function engage()
	local ch, hum, hrp = charParts()
	if not ch then return false end
	if not Rig or Rig.ch ~= ch or not Rig.hrp.Parent then
		local why
		Rig, why = buildRig(ch)
		Cur = {}
		if not Rig then dbg(why or "falha ao ler o rig") end
	end
	if not Rig then return false end
	if not P.engaged then
		P.engaged = true
		P.w = 0
		P.t = 0
		P.flip, P.flipT, P.pitch, P.roll = 0, 0, 0, 0
		P.lastV, P.acc, P.sp, P.twist, P.pv, P.rv = nil, nil, nil, 0, 0, 0
		local an = ch:FindFirstChild("Animate")
		if an and an:IsA("LocalScript") then
			P.animate = an
			P.animWas = not an.Disabled
			an.Disabled = true
		else
			P.animate = nil
		end
		pcall(function()
			for _, tr in ipairs(hum:GetPlayingAnimationTracks()) do tr:Stop(0.1) end
		end)
		local lv = hrp.CFrame.LookVector
		P.yaw = atan2(-lv.X, -lv.Z)
		local cam = Workspace.CurrentCamera
		if cam then P.fov0 = cam.FieldOfView end
	end
	P.want = true
	return true
end

local function disengage()
	if not P.engaged then return end
	P.engaged = false
	P.want = false
	P.phase = "none"
	P.w = 0
	resetJoints()
	if P.animate and P.animate.Parent and P.animWas then
		pcall(function() P.animate.Disabled = false end)
	end
	P.animate = nil
end

local function setPhase(ph)
	P.phase = ph
	P.t = 0
end

local function fireWeb()
	local ch, hum, hrp = charParts()
	if not ch then dbg("personagem nao encontrado (morto/carregando)") return end
	if hum.Sit then dbg("nao da para balancar sentado") return end
	if os.clock() - Sw.lastShot < Config.ShotCooldown then return end
	if Sw.on then return end
	if not engage() then return end

	local apos, anorm, real = pickAnchor(hrp)
	if not apos then dbg("sem ponto para prender a teia (olhe para um predio)") return end

	Sw.lastShot = os.clock()
	P.flipT = 0
	Sw.side = -Sw.side
	P.side = Sw.side
	Sw.count = (Sw.count or 0) + 1
	P.grip = Sw.count % 3 == 0
	Sw.on = true
	Sw.flying = true
	Sw.t = 0
	Sw.groundT = 0
	Sw.anchorPos = apos
	Sw.anchorNormal = anorm
	Sw.real = real
	Sw.len = (apos - hrp.Position).Magnitude
	Sw.flyT = 0
	Sw.flyDur = clamp(Config.WebFlyTime * (Sw.len / 80), 0.08, 0.25)

	hum.PlatformStand = true

	local hand = handPartFor(Rig, Sw.side)
	local startPos = hand and hand.Position or hrp.Position
	Sw.startPos = startPos
	local folder = newFolder()

	local a = Instance.new("Part")
	a.Name = "WebAnchor"
	a.Anchored = true
	a.CanCollide = false
	a.CanQuery = false
	a.CanTouch = false
	a.Transparency = 1
	a.Size = V3(0.3, 0.3, 0.3)
	a.CFrame = CFrame.new(startPos)
	a.Parent = folder
	Sw.anchor = a
	local att1 = Instance.new("Attachment")
	att1.Name = "A1"
	att1.Parent = a

	if hand then
		local ha = Instance.new("Attachment")
		ha.Name = "SpiderHand"
		ha.Position = V3(0, -hand.Size.Y * 0.45, 0)
		ha.Parent = hand
		Sw.handAtt = ha
		local b = Instance.new("Beam")
		b.Attachment0 = ha
		b.Attachment1 = att1
		b.FaceCamera = true
		b.Segments = 20
		b.Width0 = Config.WebWidth
		b.Width1 = Config.WebWidth
		b.LightEmission = 0.8
		b.LightInfluence = 0
		b.Color = ColorSequence.new(Config.WebColor)
		b.Transparency = NumberSequence.new(0.05)
		b.Parent = a
		Sw.beam = b
	end

	playSound(Config.SoundShoot, Config.SoundShootVol, 1)
	setPhase("shoot")
end

local function onWebArrive()
	local ch, hum, hrp = charParts()
	if not ch then return end
	Sw.flying = false
	local a = Sw.anchor
	if not a then return end
	a.CFrame = CFrame.new(Sw.anchorPos)

	pcall(function()
		local pe = Instance.new("ParticleEmitter")
		pe.Rate = 0
		pe.Lifetime = NumberRange.new(0.25, 0.5)
		pe.Speed = NumberRange.new(8, 16)
		pe.SpreadAngle = Vector2.new(180, 180)
		pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(1, 0) })
		pe.LightEmission = 1
		pe.Color = ColorSequence.new(Config.WebColor)
		pe.Parent = a
		pe:Emit(14)
	end)

	local att0 = Instance.new("Attachment")
	att0.Name = "SpiderRoot"
	att0.Parent = hrp
	Sw.att0 = att0
	local att1 = a:FindFirstChild("A1")
	local rope = Instance.new("RopeConstraint")
	rope.Attachment0 = att0
	rope.Attachment1 = att1
	rope.Length = math.max((Sw.anchorPos - hrp.Position).Magnitude, 8)
	rope.Restitution = 0
	rope.Visible = false
	rope.Parent = a
	Sw.rope = rope
	Sw.len = rope.Length
	Sw.turned = 0
	Sw.lean = 0

	local vf = Instance.new("VectorForce")
	vf.Attachment0 = att0
	vf.RelativeTo = Enum.ActuatorRelativeTo.World
	vf.ApplyAtCenterOfMass = true
	vf.Force = V3(0, 0, 0)
	vf.Parent = hrp
	Sw.vf = vf

	local m = hrp.AssemblyMass
	local toA = (Sw.anchorPos - hrp.Position).Unit
	local cam = Workspace.CurrentCamera
	local look = cam and cam.CFrame.LookVector or hrp.CFrame.LookVector
	local flat = V3(look.X, 0, look.Z)
	flat = flat.Magnitude > 0.01 and flat.Unit or V3(0, 0, -1)
	local imp = toA * m * Config.PullImpulse + flat * m * Config.ForwardImpulse
	if Z.venom and Z.venom.on then imp = imp * 1.35 end
	local grounded = hum.FloorMaterial ~= Enum.Material.Air
	if grounded then imp = imp + V3(0, m * Config.GroundHop, 0) end
	hrp:ApplyImpulse(imp)

	setPhase("swing")
end

local function releaseWeb(manual)
	if not Sw.on then return end
	local ch, hum, hrp = charParts()
	local wasSwing = (P.phase == "swing")
	Sw.on = false
	Sw.flying = false
	destroyWeb()
	if not ch then return end

	local v = hrp.AssemblyLinearVelocity
	if wasSwing then
		hrp.AssemblyLinearVelocity = v * Config.ReleaseBoost + V3(0, Config.ReleaseUp, 0)
		v = hrp.AssemblyLinearVelocity
	end

	local pos = hrp.Position
	hrp.CFrame = CFrame.new(pos) * CFrame.Angles(0, P.yaw, 0)
	hrp.AssemblyAngularVelocity = V3(0, 0, 0)
	hum.PlatformStand = false
	pcall(function() hum:ChangeState(Enum.HumanoidStateType.Freefall) end)

	P.air0 = os.clock()
	P.fall = 0
	if wasSwing and v.Magnitude >= Config.FlipMinSpeed and v.Y > 0 then
		P.flip, P.flipT = 0, 0
		P.kind = (P.kind or 0) % 3 + 1
		setPhase("flip")
		playSound("rbxasset://sounds/swordslash.wav", 0.35, 1.5)
	else
		setPhase("air")
	end
end

Z.target = function(hrp)
	local cam = Workspace.CurrentCamera
	if not cam then return nil end
	local from = cam.CFrame.Position
	local reach = Config.DualRange + (from - hrp.Position).Magnitude
	local res = Workspace:Raycast(from, cam.CFrame.LookVector * reach, raycastParams())
	if not res then return nil end
	local d = (res.Position - hrp.Position).Magnitude
	if d < Config.DualMinDist or d > Config.DualRange then return nil end
	return res
end

Z.dest = function(res)
	local n = res.Normal
	if n.Y > 0.7 then return res.Position + V3(0, 3.5, 0) end
	if n.Y > -0.5 then
		local top = Workspace:Raycast(res.Position - n * 1.2 + V3(0, 9, 0), V3(0, -9.5, 0), raycastParams())
		if top and top.Normal.Y > 0.7 and top.Distance > 0.05 then
			return top.Position + V3(0, 3.5, 0), true
		end
	end
	return res.Position + n * 2.5
end

Z.fire = function()
	local ch, hum, hrp = charParts()
	if not ch or hum.Sit or Sw.on then return end
	if os.clock() - Sw.lastShot < Config.ShotCooldown then return end
	local res = Z.target(hrp)
	if not res then return end
	if not engage() then return end

	local legH = (Rig and Rig.isR15) and hum.HipHeight or 2
	local floorHit = Workspace:Raycast(hrp.Position, V3(0, -(hrp.Size.Y / 2 + legH + Config.DualAirGround), 0), raycastParams())
	Z.air = hum.FloorMaterial == Enum.Material.Air and floorHit == nil

	local d = res.Position - hrp.Position
	P.yaw = atan2(-d.X, -d.Z)
	P.flip, P.flipT = 0, 0
	Sw.lastShot = os.clock()
	Sw.on = true
	Sw.dual = true
	Sw.flying = false
	Sw.t = 0
	Sw.anchorPos = res.Position
	Z.destPos, Z.ledge = Z.dest(res)
	Z.stage = "shoot"
	Z.t = 0
	Z.hold = hrp.Position
	Z.flyDur = clamp(d.Magnitude / 700, 0.16, 0.3)
	Z.near = 0
	Z.total = math.max(d.Magnitude, 1)
	Z.hands = {}
	Z.beams = {}
	hum.PlatformStand = true

	local folder = newFolder()
	local a = Instance.new("Part")
	a.Name = "WebAnchor"
	a.Anchored = true
	a.CanCollide = false
	a.CanQuery = false
	a.CanTouch = false
	a.Transparency = 1
	a.Size = V3(0.3, 0.3, 0.3)
	a.CFrame = CFrame.new(hrp.Position)
	a.Parent = folder
	Sw.anchor = a

	local right = CFrame.Angles(0, P.yaw, 0).RightVector
	for _, sd in ipairs({ 1, -1 }) do
		local hand = handPartFor(Rig, sd)
		if hand then
			local h0 = Instance.new("Attachment")
			h0.Position = V3(0, -hand.Size.Y * 0.45, 0)
			h0.Parent = hand
			local h1 = Instance.new("Attachment")
			h1.Parent = a
			h1.WorldPosition = hand.Position
			local b = Instance.new("Beam")
			b.Attachment0 = h0
			b.Attachment1 = h1
			b.FaceCamera = true
			b.Segments = 24
			b.Width0 = Config.WebWidth
			b.Width1 = Config.WebWidth
			b.LightEmission = 0.8
			b.LightInfluence = 0
			b.Color = ColorSequence.new(Config.WebColor)
			b.Transparency = NumberSequence.new(0.05)
			b.Parent = a
			Z.beams[#Z.beams + 1] = { b = b, sd = sd }
			Z.extra[#Z.extra + 1] = h0
			Z.hands[#Z.hands + 1] = { att = h1, from = hand.Position, off = right * (sd * 0.6) }
		end
	end

	playSound(Config.SoundShoot, Config.SoundShootVol, 1)
	playSound(Config.SoundShoot, Config.SoundShootVol * 0.6, 1.2)
	setPhase("zshoot")
end

Z.cutWebs = function()
	for _, o in ipairs(Z.extra) do pcall(function() o:Destroy() end) end
	table.clear(Z.extra)
	if Sw.anchor then
		Sw.anchor:Destroy()
		Sw.anchor = nil
	end
end

Z.wave = function()
	local amp
	if Z.stage == "shoot" then
		amp = 3.2 * (1 - clamp(Z.t / Z.flyDur, 0, 1)) + 1.4
	elseif Z.stage == "pull" then
		amp = 1.4 * exp(-9 * Z.t) * cos(Z.t * 40)
	else
		amp = 0.9 * sin(Z.t * 26) * exp(-4 * Z.t)
	end
	for _, w in ipairs(Z.beams) do
		if w.b.Parent then
			w.b.CurveSize0 = amp * w.sd
			w.b.CurveSize1 = amp * w.sd
			if Z.stage == "pull" then
				local th = Config.WebWidth * (1 - 0.35 * sm01(Z.t / Config.DualPullTime))
				w.b.Width0, w.b.Width1 = th, th
			end
		end
	end
end

Z.step = function(dt, hum, hrp)
	Z.t = Z.t + dt
	Z.wave()
	local face = CFrame.Angles(0, P.yaw, 0)
	if Z.stage == "shoot" then
		local f = clamp(Z.t / Z.flyDur, 0, 1)
		if Sw.anchor then
			Sw.anchor.CFrame = CFrame.new(Sw.anchorPos)
			for _, h in ipairs(Z.hands) do
				h.att.WorldPosition = h.from:Lerp(Sw.anchorPos + h.off, f)
			end
		end
		hrp.CFrame = CFrame.new(Z.hold) * face
		hrp.AssemblyLinearVelocity = V3(0, 0, 0)
		if f >= 1 then
			Z.stage, Z.t = "pull", 0
			local d = Sw.anchorPos - Z.hold
			local flat = V3(d.X, 0, d.Z)
			flat = flat.Magnitude > 0.1 and flat.Unit or face.LookVector
			local hit = Workspace:Raycast(Z.hold, -flat * (Config.DualPullBack + 1.2), raycastParams())
			local back = hit and math.max(hit.Distance - 1.2, 0) or Config.DualPullBack
			Z.backPos = Z.hold - flat * back
			setPhase("zpull")
		end
	elseif Z.stage == "pull" then
		local f = clamp(Z.t / Config.DualPullTime, 0, 1)
		local e = 1 - (1 - f) ^ 3
		local dip = V3(0, -0.6 * sin(f * math.pi * 0.85), 0)
		local shake = face.RightVector * (sin(Z.t * 47) * 0.07 * f)
		hrp.CFrame = CFrame.new(Z.hold:Lerp(Z.backPos, e) + dip + shake) * face
		hrp.AssemblyLinearVelocity = V3(0, 0, 0)
		if f >= 1 then
			Z.stage, Z.t = "zip", 0
			local d = Z.destPos - hrp.Position
			Z.total = math.max(d.Magnitude, 1)
			Z.speed = Config.DualStartSpeed
			Z.best = d.Magnitude
			Z.stuck = 0
			playSound("rbxasset://sounds/swordslash.wav", 0.5, 1.2)
			setPhase("zip")
		end
	else
		local d = Z.destPos - hrp.Position
		local dist = d.Magnitude
		Z.speed = math.min(Config.DualMaxSpeed, Z.speed + Config.DualAccel * dt)
		if dist < Z.best - 0.5 then
			Z.best, Z.stuck = dist, 0
		else
			Z.stuck = Z.stuck + dt
		end
		Z.near = clamp(1 - (dist - 4) / 20, 0, 1) * clamp(Z.t / 0.15, 0, 1)
		if dist <= math.max(3.5, Z.speed * dt * 1.5) or Z.stuck > 0.2 or Z.t > Z.total / Config.DualStartSpeed + 0.6 then
			local dir = dist > 0.1 and d.Unit or face.LookVector
			local out = V3(dir.X, 0, dir.Z) * 14 + V3(0, Z.ledge and Config.DualEndHop * 1.2 or Config.DualEndHop, 0)
			releaseWeb(false)
			hrp.AssemblyLinearVelocity = out
			if Z.total > 45 then
				P.flip, P.flipT = 0, 0
				setPhase("flip")
			end
			return
		end
		hrp.AssemblyLinearVelocity = d.Unit * Z.speed
		hrp.CFrame = CFrame.new(hrp.Position) * face
		if Sw.anchor then
			if 1 - dist / Z.total > 0.4 then
				Z.cutWebs()
			else
				for _, h in ipairs(Z.hands) do h.att.WorldPosition = Sw.anchorPos + h.off end
			end
		end
	end
	hrp.AssemblyAngularVelocity = V3(0, 0, 0)
end

local function toggleSwing()
	if Sw.on then releaseWeb(true) else fireWeb() end
end

local Cl = (function()
	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local UIS = game:GetService("UserInputService")

	local player = Players.LocalPlayer

	-- controle próprio (não depende do PlayerModule do jogo)
	local toqueMover, origemMover, vetorToque = nil, nil, Vector3.zero

	local function vetorMovimento()
		local x, z = 0, 0
		if not UIS:GetFocusedTextBox() then
			if UIS:IsKeyDown(Enum.KeyCode.W) or UIS:IsKeyDown(Enum.KeyCode.Up) then z -= 1 end
			if UIS:IsKeyDown(Enum.KeyCode.S) or UIS:IsKeyDown(Enum.KeyCode.Down) then z += 1 end
			if UIS:IsKeyDown(Enum.KeyCode.A) or UIS:IsKeyDown(Enum.KeyCode.Left) then x -= 1 end
			if UIS:IsKeyDown(Enum.KeyCode.D) or UIS:IsKeyDown(Enum.KeyCode.Right) then x += 1 end
		end
		local v = vetorToque + Vector3.new(x, 0, z)
		return v.Magnitude > 1 and v.Unit or v
	end

	if _G.AndarEmTudoLimpar then _G.AndarEmTudoLimpar() end

	local Y = Vector3.yAxis
	local ativo = false
	local char, hum, root
	local up, frente, camUp, camFrente = Y, -Vector3.zAxis, Y, -Vector3.zAxis
	local pitch, zoom = math.rad(-15), 14
	local velQueda, noChao, tempoAr = 0, true, 0
	local andando, ignorarAte = 0, 0
	local colisoes, conexoes = {}, {}

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.RespectCanCollide = true

	local function conectar(sinal, fn)
		table.insert(conexoes, sinal:Connect(fn))
	end

	local function raio(origem, direcao)
		return workspace:Raycast(origem, direcao, params)
	end

	local function noPlano(v, normal, reserva)
		local p = v - normal * v:Dot(normal)
		if p.Magnitude < 1e-3 then
			p = reserva - normal * reserva:Dot(normal)
		end
		if p.Magnitude < 1e-3 then
			p = normal:Cross(Vector3.xAxis)
			if p.Magnitude < 1e-3 then p = normal:Cross(Vector3.zAxis) end
		end
		return p.Unit
	end

	-- rotação que leva o vetor "de" até "para"
	local function rotacao(de, para, alpha, eixoReserva)
		local ang = math.acos(math.clamp(de:Dot(para), -1, 1))
		if ang < 1e-4 then return CFrame.identity end
		local eixo = de:Cross(para)
		if eixo.Magnitude < 1e-4 then eixo = eixoReserva end
		return CFrame.fromAxisAngle(eixo.Unit, ang * alpha)
	end

	local function alturaDoCentro()
		if hum.RigType == Enum.HumanoidRigType.R15 then
			return hum.HipHeight + root.Size.Y / 2
		end
		return 3 + hum.HipHeight
	end

	---------------------------------------------------------------- SUAS ANIMAÇÕES
	local faixas, atual = {}, nil

	local function pararFaixas()
		if atual then atual:Stop(0.2) end
		atual = nil
	end

	-- lê os IDs do script "Animate" do seu boneco (inclui o pacote que você usa)
	local function carregarFaixas()
		if not (char and hum) then return end
		if PK.fc == char or PK.loading == char then return end
		local meu = char
		local animate = meu:FindFirstChild("Animate")
		local animator = hum:FindFirstChildOfClass("Animator")
		if not (animate and animator) then return end
		PK.loading = meu
		pararFaixas()
		table.clear(faixas)
		for _, nome in ipairs({ "idle", "walk", "run", "jump", "fall" }) do
			local pasta = animate:FindFirstChild(nome)
			local anim = pasta and pasta:FindFirstChildWhichIsA("Animation")
			if anim then
				local ok, faixa = pcall(animator.LoadAnimation, animator, anim)
				if ok then
					faixa.Priority = Enum.AnimationPriority.Movement
					faixa.Looped = nome ~= "jump"
					faixas[nome] = faixa
				end
			end
		end
		local pend = 2
		task.spawn(function()
			local f = PK.load(animator, Config.ClimbIdleAnim, PK.doAnimate(meu, "idle"))
			if f and char == meu then
				f.Priority = Enum.AnimationPriority.Movement
				f.Looped = true
				faixas.idle = f
			end
			pend -= 1
		end)
		task.spawn(function()
			local f = PK.load(animator, Config.ClimbMoveAnim, PK.doAnimate(meu, "climb"))
			if f and char == meu then
				f.Priority = Enum.AnimationPriority.Movement
				f.Looped = true
				faixas.climb = f
			end
			pend -= 1
		end)
		local t0 = os.clock()
		while pend > 0 and os.clock() - t0 < 6 do task.wait() end
		if PK.loading == meu then PK.loading = nil end
		if char == meu then PK.fc = meu end
	end

	---------------------------------------------------------------- INTERFACE
	local gui = Instance.new("ScreenGui")
	gui.Name = "AndarEmTudoGUI"
	gui.ResetOnSpawn = false
	gui.Parent = player:WaitForChild("PlayerGui")

	local function botao(texto, y)
		local b = Instance.new("TextButton")
		b.AnchorPoint = Vector2.new(1, 0)
		b.Position = UDim2.new(1, -222, 0.3, y)
		b.Size = UDim2.fromOffset(140, 42)
		b.BackgroundColor3 = Color3.fromRGB(18, 16, 28)
		b.TextColor3 = Color3.new(1, 1, 1)
		b.Font = Enum.Font.Bangers
		b.TextSize = 13
		b.Text = texto
		b.Parent = gui
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 12)
		local s = Instance.new("UIStroke", b)
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		s.Thickness = 2
		s.Color = Color3.fromRGB(90, 90, 110)
		return b, s
	end

	local bPular = botao("PULAR", 50)
	bPular.Name = "Pular"
	bPular.Visible = false

	---------------------------------------------------------------- LIGAR / DESLIGAR
	local function definirAtivo(v)
		if v == ativo or not (hum and root and hum.Health > 0) then return end
		ativo = v
		local camera = workspace.CurrentCamera

		if ativo then
			up, camUp = Y, Y
			PK.cf, PK.k = nil, 0
			frente = noPlano(root.CFrame.LookVector, Y, -Vector3.zAxis)
			camFrente = noPlano(camera.CFrame.LookVector, Y, frente)
			velQueda, tempoAr, noChao = 0, 0, true
			task.spawn(carregarFaixas)
			hum.PlatformStand = true
			camera.CameraType = Enum.CameraType.Scriptable
		else
			pararFaixas()
			hum.PlatformStand = false
			for parte, antes in pairs(colisoes) do
				if parte.Parent then parte.CanCollide = antes end
			end
			table.clear(colisoes)
			local b = PK.cf or root.CFrame
			root.CFrame = CFrame.lookAt(b.Position, b.Position + noPlano(b.LookVector, Y, camFrente))
			PK.cf, PK.k = nil, 0
			hum:ChangeState(Enum.HumanoidStateType.GettingUp)
			camera.CameraType = Enum.CameraType.Custom
			camera.CameraSubject = hum
			UIS.MouseBehavior = Enum.MouseBehavior.Default
		end

		bPular.Visible = ativo
		toqueMover, vetorToque = nil, Vector3.zero
	end

	local function voltarAoChao()
		if not ativo then return end
		up, noChao, velQueda, tempoAr = Y, false, 0, 0
		ignorarAte = os.clock() + 0.4
	end

	local function pular()
		if ativo and noChao then
			velQueda = hum.UseJumpPower and hum.JumpPower or math.sqrt(2 * workspace.Gravity * hum.JumpHeight)
			noChao, tempoAr = false, 0
			ignorarAte = os.clock() + 0.15
		end
	end

	---------------------------------------------------------------- PERSONAGEM
	local function aoNascer(novo)
		if ativo then
			ativo = false
			workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
			bPular.Visible = false
			toqueMover, vetorToque = nil, Vector3.zero
		end
		table.clear(colisoes)
		char = novo
		hum = novo:WaitForChild("Humanoid")
		root = novo:WaitForChild("HumanoidRootPart")
		params.FilterDescendantsInstances = { novo }
		atual = nil
		table.clear(faixas)
		PK.fc, PK.loading = nil, nil
		hum.Died:Connect(function() definirAtivo(false) end)
		local meuChar = novo
		task.spawn(function()
			hum:WaitForChild("Animator", 10)
			novo:WaitForChild("Animate", 10)
			task.wait(1)
			if char == meuChar then carregarFaixas() end
		end)
	end

	conectar(player.CharacterAdded, aoNascer)
	if player.Character then task.spawn(aoNascer, player.Character) end

	---------------------------------------------------------------- CONTROLES
	local toqueCamera, ultimoPinch = nil, 1
	local girando = false

	local function girar(dx, dy, sens)
		camFrente = CFrame.fromAxisAngle(camUp, -dx * sens):VectorToWorldSpace(camFrente)
		pitch = math.clamp(pitch - dy * sens, math.rad(-80), math.rad(70))
	end

	conectar(bPular.Activated, pular)
	conectar(UIS.JumpRequest, pular)

	conectar(UIS.InputBegan, function(i, processado)
		-- lado esquerdo de baixo da tela = analógico (mesmo se o jogo já usar o toque)
		if ativo and i.UserInputType == Enum.UserInputType.Touch then
			local tela = workspace.CurrentCamera.ViewportSize
			if i.Position.X < tela.X * 0.45 and i.Position.Y > tela.Y * 0.35 then
				if not toqueMover then toqueMover, origemMover = i, i.Position end
				return
			end
		end
		if processado then return end
		if i.KeyCode == Enum.KeyCode.H then
			voltarAoChao()
		elseif i.UserInputType == Enum.UserInputType.MouseButton2 and ativo then
			girando = true
			UIS.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
		elseif i.UserInputType == Enum.UserInputType.Touch and ativo then
			toqueCamera = i
		end
	end)

	conectar(UIS.InputChanged, function(i, processado)
		if not ativo then return end
		if i == toqueMover then
			local d = (i.Position - origemMover) / 70
			local v = Vector3.new(d.X, 0, d.Y)
			vetorToque = v.Magnitude > 1 and v.Unit or v
		elseif i.UserInputType == Enum.UserInputType.MouseMovement and girando then
			girar(i.Delta.X, i.Delta.Y, 0.005)
		elseif i == toqueCamera then
			girar(i.Delta.X, i.Delta.Y, 0.008)
		elseif i.UserInputType == Enum.UserInputType.MouseWheel and not processado then
			zoom = math.clamp(zoom - i.Position.Z * 2, 5, 35)
		end
	end)

	conectar(UIS.InputEnded, function(i)
		if i == toqueMover then
			toqueMover, vetorToque = nil, Vector3.zero
		end
		if i.UserInputType == Enum.UserInputType.MouseButton2 then
			girando = false
			if ativo then UIS.MouseBehavior = Enum.MouseBehavior.Default end
		elseif i == toqueCamera then
			toqueCamera = nil
		end
	end)

	conectar(UIS.TouchPinch, function(_, escala, _, estado)
		if not ativo or toqueMover then return end
		if estado == Enum.UserInputState.Change then
			zoom = math.clamp(zoom * ultimoPinch / escala, 5, 35)
		end
		ultimoPinch = estado == Enum.UserInputState.End and 1 or escala
	end)

	---------------------------------------------------------------- MOVIMENTO
	local function mover(dt)
		local altura = alturaDoCentro()
		local pos = PK.cf and PK.cf.Position or root.Position
		local mv = vetorMovimento()

		local f = noPlano(camFrente, up, frente)
		local direita = f:Cross(up)
		local dir = direita * mv.X + f * -mv.Z
		andando = math.min(dir.Magnitude, 1)

		if andando > 0.05 then
			local d = dir.Unit
			frente = noPlano(frente:Lerp(d, math.min(dt * 14, 1)), up, d)
			local passo = hum.WalkSpeed * andando * dt

			-- parede na frente: sobe nela
			local parede = raio(pos, d * (1.6 + passo)) or raio(pos - up * (altura - 1), d * (1.6 + passo))
			if parede and parede.Normal:Dot(up) < 0.7 then
				up = parede.Normal
				pos = parede.Position + up * altura
				frente = noPlano(frente, up, f)
				noChao, velQueda = true, 0
			else
				pos += d * passo
			end
		end

		local podeGrudar = os.clock() > ignorarAte
		local chao = podeGrudar and velQueda <= 0 and raio(pos, -up * (altura + (noChao and 1.2 or -velQueda * dt + 0.2)))

		-- quina: o chão acabou, contorna a borda
		if not chao and noChao and podeGrudar and andando > 0.05 then
			local d = dir.Unit
			local quina = raio(pos - up * (altura + 0.8) + d * 0.3, -d * 3)
			if quina then
				up = quina.Normal
				pos = quina.Position + up * altura
				frente = noPlano(d, up, frente)
				chao = quina
			end
		end

		if chao then
			up = chao.Normal
			local alvo = chao.Position + up * altura
			pos = pos:Lerp(alvo, math.min(dt * 20, 1))
			noChao, velQueda, tempoAr = true, 0, 0
		else
			noChao = false
			tempoAr += dt
			velQueda -= workspace.Gravity * dt
			local deslocamento = up * velQueda * dt
			local teto = velQueda > 0 and raio(pos, up * (2.5 + deslocamento.Magnitude))
			if teto and podeGrudar then
				-- pulou até o teto: gruda nele
				up = teto.Normal
				pos = teto.Position + up * altura
				velQueda, noChao = 0, true
			else
				pos += deslocamento
			end
			-- caindo muito tempo: gravidade volta ao normal
			if tempoAr > 1.5 and up:Dot(Y) < 0.99 then
				up, velQueda, tempoAr = Y, 0, 0
			end
		end

		-- orientação suave do corpo
		local atualUp = PK.cf and PK.cf.UpVector or root.CFrame.UpVector
		local rot = rotacao(atualUp, up, math.min(dt * 12, 1), direita)
		local visualUp = rot:VectorToWorldSpace(atualUp).Unit
		local look = noPlano(frente, visualUp, f)
		local cf = CFrame.fromMatrix(pos, look:Cross(visualUp), visualUp)
		PK.cf = cf
		local alvoK = (noChao and andando > 0.05 and up:Dot(Y) < Config.ClimbWallDot) and 1 or 0
		PK.k += (alvoK - PK.k) * math.min(dt * 10, 1)
		local rc = cf * CFrame.Angles(rad(Config.ClimbRot) * PK.k, 0, 0)
		root.CFrame = rc - visualUp * (math.max(altura - Config.ClimbBodyGap, 0) * PK.k)
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
	end

	---------------------------------------------------------------- ANIMAÇÃO
	local function animar()
		local nome = "idle"
		if not noChao then
			nome = (velQueda > 0 and faixas.jump) and "jump" or "fall"
		elseif andando > 0.05 then
			nome = faixas.run and "run" or "walk"
			if faixas.climb and up:Dot(Y) < Config.ClimbWallDot then nome = "climb" end
		end

		local faixa = faixas[nome]
		if faixa ~= atual then
			if atual then atual:Stop(0.2) end
			atual = faixa
			if faixa then faixa:Play(0.2) end
		end
		if atual and nome == "climb" then
			atual:AdjustSpeed(clamp(hum.WalkSpeed * andando / Config.ClimbAnimRefSpeed, Config.ClimbAnimMinSpeed, Config.ClimbAnimMaxSpeed))
		elseif atual and nome == "idle" and Config.ClimbIdleFrozen then
			atual:AdjustSpeed(0)
		elseif atual and (nome == "run" or nome == "walk") then
			atual:AdjustSpeed(math.max(hum.WalkSpeed * andando / (nome == "run" and 16 or 8), 0.3))
		end
	end

	conectar(RunService.Stepped, function(_, dt)
		if not (ativo and char and root) then return end
		for _, p in ipairs(char:GetDescendants()) do
			if p:IsA("BasePart") and p.CanCollide then
				colisoes[p] = true
				p.CanCollide = false
			end
		end
		mover(math.min(dt, 1 / 30))
		animar()
	end)

	---------------------------------------------------------------- CÂMERA
	RunService:BindToRenderStep("AndarEmTudoCam", Enum.RenderPriority.Camera.Value + 1, function(dt)
		if not (ativo and root) then return end
		local camera = workspace.CurrentCamera
		camera.CameraType = Enum.CameraType.Scriptable

		-- a câmera gira junto com a superfície
		local direita = camFrente:Cross(camUp)
		local rot = rotacao(camUp, up, math.min(dt * 7, 1), direita)
		camUp = rot:VectorToWorldSpace(camUp).Unit
		camFrente = noPlano(rot:VectorToWorldSpace(camFrente), camUp, frente)

		local base = CFrame.fromMatrix(Vector3.zero, camFrente:Cross(camUp), camUp)
		local giro = base * CFrame.Angles(pitch, 0, 0)
		local foco = root.Position + camUp * 1.5
		local atras = -giro.LookVector * zoom
		local bateu = raio(foco, atras)
		local posicao = bateu and bateu.Position + bateu.Normal * 0.4 or foco + atras
		camera.CFrame = giro + posicao
		camera.Focus = CFrame.new(foco)
	end)

	---------------------------------------------------------------- LIMPEZA
	_G.AndarEmTudoLimpar = function()
		definirAtivo(false)
		RunService:UnbindFromRenderStep("AndarEmTudoCam")
		for _, c in ipairs(conexoes) do c:Disconnect() end
		gui:Destroy()
	end

	return {
		isOn = function() return ativo end,
		set = definirAtivo,
		up = function() return up end,
		groundRun = function() return noChao and andando > 0.05 and up:Dot(Y) >= Config.ClimbWallDot end,
		cleanup = function() if _G.AndarEmTudoLimpar then _G.AndarEmTudoLimpar() end end,
	}
end)()

local function climbToggle()
	if Dr.ctrl then return end
	if Z.gl.on then Z.gl.stop("air") end
	if Z.drop then Z.drop() end
	if Cl.isOn() then Cl.set(false) return end
	local ch, hum = charParts()
	if not ch or hum.Sit then return end
	if Sw.on then releaseWeb(true) end
	disengage()
	Cl.set(true)
end

local function climbExitToSwing()
	if not Cl.isOn() then return end
	local up = Cl.up()
	Cl.set(false)
	local ch, hum, hrp = charParts()
	if ch then hrp.AssemblyLinearVelocity = up * 30 + Vector3.new(0, 20, 0) end
end

local function groundNear(hrp, hum, extra)
	local legH = (Rig and Rig.isR15) and hum.HipHeight or 2
	local len = hrp.Size.Y / 2 + legH + (extra or 1.6)
	return Workspace:Raycast(hrp.Position, V3(0, -len, 0), raycastParams()) ~= nil
end

local function swingPhysics(dt)
	local ch, hum, hrp = charParts()
	if not ch then
		if Sw.on then Sw.on = false destroyWeb() end
		return
	end
	if not Sw.on then return end
	Sw.t = Sw.t + dt

	if Sw.dual then
		Z.step(dt, hum, hrp)
		return
	end

	if Sw.flying then
		Sw.flyT = Sw.flyT + dt
		local f = clamp(Sw.flyT / Sw.flyDur, 0, 1)
		if Sw.anchor then
			Sw.anchor.CFrame = CFrame.new(Sw.startPos:Lerp(Sw.anchorPos, f))
		end
		if f >= 1 then onWebArrive() end

		hrp.CFrame = CFrame.new(hrp.Position) * CFrame.Angles(0, P.yaw, 0)
		hrp.AssemblyAngularVelocity = V3(0, 0, 0)
		return
	end

	if not (Sw.vf and Sw.vf.Parent and Sw.anchor) then
		releaseWeb(false)
		return
	end

	local v = hrp.AssemblyLinearVelocity
	local speed = v.Magnitude
	local m = hrp.AssemblyMass

	local g = Config.AntiGravity
	if v.Y < -5 then
		g = g - Config.DiveGravity * clamp(-v.Y / 60, 0, 1)
	else
		g = g + Config.ApexFloat * (1 - clamp(math.abs(v.Y) / 40, 0, 1))
	end
	local f = V3(0, m * Workspace.Gravity * g, 0)
	if speed > 3 and speed < Config.MaxSpeed then
		f = f + v.Unit * m * Config.Pump
	end
	local md = hum.MoveDirection
	local turn = 0
	local wish = V3(md.X, 0, md.Z)
	local hv = V3(v.X, 0, v.Z)
	if wish.Magnitude > 0.1 then
		wish = wish.Unit
		f = f + wish * m * Config.Steer
		if hv.Magnitude > 4 then
			local ang = atan2(hv.Unit:Cross(wish).Y, hv.Unit:Dot(wish))
			turn = clamp(ang, -Config.TurnRate * dt, Config.TurnRate * dt)
			local cap = rad(Config.MaxWebTurn)
			turn = clamp(Sw.turned + turn, -cap, cap) - Sw.turned
			Sw.turned = Sw.turned + turn

			local rot = CFrame.Angles(0, turn, 0)
			v = rot:VectorToWorldSpace(v)
			hrp.AssemblyLinearVelocity = v
			Sw.anchorPos = hrp.Position + rot:VectorToWorldSpace(Sw.anchorPos - hrp.Position)
			Sw.anchor.CFrame = CFrame.new(Sw.anchorPos)
		end
	end

	local leanWant = clamp(-turn / math.max(dt, 1 / 240) * 0.22, -0.45, 0.45)
	Sw.lean = Sw.lean + (leanWant - Sw.lean) * math.min(1, dt * 6)
	Sw.vf.Force = f

	if Sw.rope and Sw.rope.Parent then
		local gRes = Workspace:Raycast(hrp.Position, V3(0, -400, 0), raycastParams())
		local groundY = gRes and gRes.Position.Y or (hrp.Position.Y - 60)
		local lmax = math.max((Sw.anchorPos.Y - groundY) - Config.GroundClear, Config.MinRope)
		local curLen = Sw.rope.Length
		if curLen > lmax then

			Sw.rope.Length = math.max(lmax, curLen - Config.FastReel * dt)
		elseif Config.ReelSpeed > 0 then

			local minLen = math.max(Config.MinRope, Sw.len * Config.MinRopeFrac)
			local dist = (Sw.anchorPos - hrp.Position).Magnitude
			if dist >= curLen - 1.5 and curLen > minLen then
				Sw.rope.Length = math.max(minLen, curLen - Config.ReelSpeed * dt)
			end
		end
	end

	if speed > Config.MaxSpeed * 1.1 then
		hrp.AssemblyLinearVelocity = v.Unit * Config.MaxSpeed * 1.1
	end

	local vh = V3(v.X, 0, v.Z)
	local want
	if vh.Magnitude > 6 then
		want = atan2(-vh.X, -vh.Z)
	else
		local d = Sw.anchorPos - hrp.Position
		want = atan2(-d.X, -d.Z)
	end
	local diff = (want - P.yaw + math.pi) % (2 * math.pi) - math.pi
	P.yaw = P.yaw + diff * math.min(1, dt * 6)
	hrp.CFrame = CFrame.new(hrp.Position) * CFrame.Angles(0, P.yaw, 0)
	hrp.AssemblyAngularVelocity = V3(0, 0, 0)

	local toA = (Sw.anchorPos - hrp.Position)
	if toA.Magnitude > 1 then
		local T = vh.Magnitude > 4 and vh.Unit or V3(-sin(P.yaw), 0, -cos(P.yaw))
		local a = toA.Unit:Dot(T)
		if Config.AutoRelease and Sw.t > 0.55 and a < Config.AutoReleaseDot and v.Y > -5 then
			releaseWeb(false)
			return
		end
	end
	if v.Y <= 2 and groundNear(hrp, hum, 1.0) then
		Sw.groundT = (Sw.groundT or 0) + dt
	else
		Sw.groundT = 0
	end
	if Sw.t > 0.5 and Sw.groundT > 0.25 then
		releaseWeb(false)
	end
end

local function poseStep(dt)
	if not P.engaged then return end
	local ch, hum, hrp = charParts()
	if not ch or not Rig or Rig.ch ~= ch or not Rig.hrp.Parent then
		disengage()
		return
	end
	local R, J = Rig, Rig.J
	local AN = Config.Anim

	P.t = P.t + dt
	if P.want then P.w = math.min(1, P.w + dt * 5) else P.w = math.max(0, P.w - dt * 4) end
	if not P.want and P.w <= 0 then disengage() return end

	local v = hrp.AssemblyLinearVelocity
	local speed = v.Magnitude
	local hs = V3(v.X, 0, v.Z).Magnitude
	local gam = atan2(v.Y, math.max(hs, 1))
	local now = os.clock()
	local S1 = P.side
	local O = -S1
	local ph = P.phase

	local arm = { [1] = { s = V3(0, 0, 0), e = 0 }, [-1] = { s = V3(0, 0, 0), e = 0 } }
	local leg = { [1] = { h = V3(0, 0, 0), k = 0, a = 0 }, [-1] = { h = V3(0, 0, 0), k = 0, a = 0 } }
	local pitch, roll, waistX, waistY = 0, 0, 0, 0
	local useIK = false
	local flipping = 0
	if ph ~= "flip" and P.twist and math.abs(P.twist) > math.pi then
		P.twist = (P.twist + math.pi) % (2 * math.pi) - math.pi
	end
	local dualIK, reachK = false, 1

	local twist, springy = 0, false

	if ph == "zshoot" then
		useIK, dualIK, springy = true, true, true
		local f = clamp(P.t / (Z.flyDur or 0.2), 0, 1)
		local snap = 1 + 2.7 * (f - 1) ^ 3 + 1.7 * (f - 1) ^ 2
		reachK = 0.45 + 0.55 * snap
		pitch = -0.32 * sin(f * math.pi) + 0.08 * f
		waistX = -12 * (1 - f)
		waistY = 16 * sin(f * math.pi)
		leg[1].h = V3(44 - 24 * f, 0, 10)
		leg[1].k = -70 + 40 * f
		leg[1].a = 14
		leg[-1].h = V3(10 - 14 * f, 0, -10)
		leg[-1].k = -60 + 25 * f
		leg[-1].a = -8
		if Z.air then
			pitch = -0.5 * sin(f * math.pi) + 0.18 * f
			roll = sin(f * math.pi) * 0.16 * S1
			waistX = -8 * (1 - f)
			waistY = 22 * sin(f * math.pi)
			leg[1].h = V3(62 - 18 * f, 0, 10)
			leg[1].k = -105 + 30 * f
			leg[1].a = 22
			leg[-1].h = V3(34 - 10 * f, 0, -12)
			leg[-1].k = -88 + 24 * f
			leg[-1].a = -12
		end

	elseif ph == "zpull" then
		useIK, dualIK, springy = true, true, true
		local f = sm01(P.t / Config.DualPullTime)
		local strain = sin(now * 34) * f * f
		pitch = 0.08 + 0.92 * f + strain * 0.035
		roll = sin(P.t * 11) * 0.13 * (1 - f * 0.5)
		waistX = 16 * f + strain * 2.5
		waistY = sin(P.t * 9) * 12 * (1 - f)
		reachK = 1 - 0.46 * f + strain * 0.015
		leg[1].h = V3(20 + 62 * f, 0, 9 + 5 * f)
		leg[1].k = -30 - 18 * f + strain * 3
		leg[1].a = 8 + 14 * f
		leg[-1].h = V3(-6 + 16 * f, 0, -9 - 6 * f)
		leg[-1].k = -35 - 72 * f
		leg[-1].a = -10 - 18 * f
		if Z.air then
			pitch = 0.06 + 1.1 * f + strain * 0.03
			roll = sin(P.t * 7) * 0.2 * (1 - f)
			waistX = 22 * f + strain * 2.5
			waistY = sin(P.t * 6) * 16 * (1 - f)
			leg[1].h = V3(48 + 52 * f, 0, 12 + 6 * f)
			leg[1].k = -75 - 50 * f + strain * 3
			leg[1].a = 16 + 14 * f
			leg[-1].h = V3(30 + 56 * f, 0, -12 - 8 * f)
			leg[-1].k = -70 - 58 * f
			leg[-1].a = -14 - 14 * f
		end

	elseif ph == "zip" then
		springy = true
		local launch = sm01(P.t / 0.28)
		local near = Z.near or 0
		local decay = exp(-1.6 * P.t)
		local flutter = sin(now * 17)
		local sway = sin(P.t * 8.5)
		local dive = -1.05 + clamp(gam, -1.2, 1.2) * 0.85
		pitch = dive * launch * (1 - near) + 0.55 * (1 - launch) + 0.2 * near
		roll = sway * (0.3 * decay + 0.07) * (1 - near)
		waistX = -18 * (1 - launch) + 10 * (1 - near) * launch
		waistY = sin(P.t * 8.5 - 0.9) * 14 * (1 - near)
		if Z.air then
			if (Z.total or 0) > 25 then
				twist = sm01((P.t - 0.05) / 0.5) * math.pi * 2 * Config.DualAirSpin * S1
			end
		elseif (Z.total or 0) > 70 then
			twist = sm01((P.t - 0.1) / 0.55) * math.pi * 2
		end
		for _, sd in ipairs({ 1, -1 }) do
			local open = near
			if Z.air then
				arm[sd].s = V3(70 * (1 - launch) + 150 * launch * (1 - near) + 20 * open, 0, sd * (10 + 10 * (1 - launch) + sway * sd * 3 + 50 * open))
				arm[sd].e = 45 * (1 - launch) + 4 + 14 * open
			else
				arm[sd].s = V3(70 * (1 - launch) - 42 * launch + flutter * sd * 4 + 30 * open, 0, sd * (14 + 14 * (1 - launch) + sway * sd * 7 + 45 * open))
				arm[sd].e = 45 * (1 - launch) + 8 + 18 * open
			end
		end
		leg[1].h = V3(-8 + 40 * (1 - launch) + flutter * 6 + 62 * near, 0, 4 + 6 * near)
		leg[1].k = -14 - 45 * (1 - launch) - flutter * 7 - 30 * near
		leg[1].a = -32 + 30 * near
		leg[-1].h = V3(22 + 20 * (1 - launch) - flutter * 8 + 24 * near, 0, -4 - 8 * near)
		leg[-1].k = -68 + flutter * 10 - 18 * near
		leg[-1].a = -24 + 14 * near

	elseif ph == "shoot" then
		useIK, springy = true, true
		local f = clamp(P.t / 0.2, 0, 1)
		local e = sm01(f)
		pitch = 0.24 - 0.55 * e
		waistX = -14 * e
		waistY = S1 * (28 * (1 - e) - 10 * e)
		arm[O].s = V3(-62 + 44 * e, 0, O * (42 + 22 * e))
		arm[O].e = 32 - 18 * e
		for _, sd in ipairs({ 1, -1 }) do
			leg[sd].h = V3((sd == S1 and 58 or 22) * (1 - e) - 8 * e, 0, sd * 6)
			leg[sd].k = (sd == S1 and -104 or -70) * (1 - e) - 14 * e
			leg[sd].a = 10 - 30 * e
		end

	elseif ph == "swing" then
		useIK, springy = true, true
		local toA = (Sw.anchorPos or hrp.Position + V3(0, 10, 0)) - hrp.Position
		local ropeDir = toA.Magnitude > 0.5 and toA.Unit or V3(0, 1, 0)
		local T = hs > 4 and V3(v.X, 0, v.Z).Unit or hrp.CFrame.LookVector
		local a = ropeDir:Dot(T)
		local ropeLocal = hrp.CFrame:VectorToObjectSpace(ropeDir)
		local spd = clamp(speed / 90, 0, 1)

		local q = clamp(-a * 1.5, -1, 1)
		local down = sm01(clamp(-q, 0, 1))
		local rise = sm01(clamp(q, 0, 1))
		local mid = 1 - math.max(down, rise)
		local sp80 = clamp(speed / 80, 0, 1)
		local pump = sin(now * 5.2 + S1)
		local breathe = sin(now * 2.6)
		local wind = sin(now * 15) * sp80
		local turn = clamp(Sw.lean or 0, -1, 1)

		pitch = clamp(-atan2(a, math.max(ropeDir.Y, 0.25)) * 1.1, -1.1, 1.1) - 0.35 * mid * sp80 + clamp(gam, -1, 1) * 0.2
		roll = clamp(-ropeLocal.X * 0.7 - turn * 1.1, -0.9, 0.9) + sin(now * 1.9) * 0.05 + pump * 0.04 * sp80
		waistX = -26 * down + 6 * mid + 24 * rise + breathe * 3
		waistY = S1 * (10 + 24 * rise - 8 * down) + turn * 14 + pump * 5
		twist = S1 * (0.38 * rise - 0.2 * down) + turn * 0.25

		arm[O].s = V3(-78 * down - 62 * mid + 150 * rise + pump * 8 + breathe * 6, 0, O * (36 * down + 18 * mid + 34 * rise + wind * 5))
		arm[O].e = 12 * down + 8 * mid + 38 * rise + breathe * 6

		leg[O].h = V3(-28 * down - 14 * mid + 88 * rise + pump * 12, 0, O * (10 + 6 * down + 8 * rise))
		leg[O].k = -34 * down - 14 * mid - 70 * rise - wind * 6
		leg[O].a = -18 * down - 30 * mid - 10 * rise
		leg[S1].h = V3(-48 * down - 8 * mid + 52 * rise - pump * 12, 0, S1 * (8 + 5 * rise))
		leg[S1].k = -75 * down - 12 * mid - 24 * rise + wind * 7
		leg[S1].a = -26 * down - 34 * mid - 6 * rise

		if P.grip and speed > 30 and a > -0.45 and a < 0.35 then
			dualIK = true
			waistY = sin(now * 2.2) * 5
			twist = 0
		end

		if Sw.beam and Sw.beam.Parent then
			local amp = exp(-6 * P.t) * sin(P.t * 34) * 2.2
			Sw.beam.CurveSize0, Sw.beam.CurveSize1 = amp, -amp
		end

	elseif ph == "flip" then
		local kind = P.kind or 1
		P.flipT = math.min(1, P.flipT + dt / (Config.FlipTime * (kind == 1 and 1 or 1.2)))
		local f = P.flipT
		local e = sm01(f)
		local tuck = sin(math.pi * clamp(f * 1.05, 0, 1)) ^ 0.8
		flipping = 1
		if kind == 1 then
			P.flip = e * math.pi * 2
			pitch = -0.1
			for _, sd in ipairs({ 1, -1 }) do
				leg[sd].h = V3(14 + 74 * tuck + sd * 7, 0, sd * 6)
				leg[sd].k = -20 - 92 * tuck + sd * 8
				leg[sd].a = -10
				arm[sd].s = V3(40 + 62 * tuck - sd * 12, 0, sd * (22 + 30 * (1 - tuck)))
				arm[sd].e = 20 + 58 * tuck
			end
		elseif kind == 2 then
			twist = e * math.pi * 2 * S1
			pitch = -0.75 * sin(math.pi * f)
			waistY = S1 * 22 * sin(math.pi * f)
			arm[S1].s = V3(125 * tuck, 0, S1 * (20 + 25 * (1 - tuck)))
			arm[S1].e = 10
			arm[O].s = V3(25 * tuck, 0, O * (18 + 20 * (1 - tuck)))
			arm[O].e = 95 * tuck
			leg[S1].h = V3(-12, 0, S1 * 3)
			leg[S1].k = -12
			leg[S1].a = -34
			leg[O].h = V3(48 * tuck, 0, O * 4)
			leg[O].k = -100 * tuck
			leg[O].a = -20
		else
			P.flip = -e * math.pi * 2
			pitch = 0.2 * sin(math.pi * f)
			waistX = 18 * tuck
			for _, sd in ipairs({ 1, -1 }) do
				arm[sd].s = V3(-10, 0, sd * (25 + 80 * tuck))
				arm[sd].e = 8
				leg[sd].h = V3(-18 * tuck + (sd == S1 and 45 * tuck or 0), 0, sd * (4 + 14 * tuck))
				leg[sd].k = sd == S1 and -85 * tuck or -10
				leg[sd].a = -28
			end
		end
		if f >= 1 then P.flip = 0 setPhase("air") end

	elseif ph == "air" then
		springy = true
		local spd = clamp(speed / 90, 0, 1)
		local fall = sm01(-v.Y / 60)
		local w1, w2 = sin(now * 7), sin(now * 5.3 + 1.7)
		pitch = -0.2 * spd + clamp(gam, -1, 1) * 0.3 - 0.45 * fall
		roll = sin(now * 2.3) * 0.11 - (Sw.lean or 0) * 0.3
		waistX = 8 * fall + w2 * 3
		waistY = sin(now * 2.9) * 10
		for _, sd in ipairs({ 1, -1 }) do
			arm[sd].s = V3(-22 + 40 * fall + w1 * sd * 13, 0, sd * (55 + 22 * fall + w2 * 7))
			arm[sd].e = 20 + w2 * sd * 14
		end
		leg[1].h = V3(-10 + w1 * 14 + 30 * fall, 0, 7 + 7 * fall)
		leg[1].k = -30 - w2 * 16 - 25 * fall
		leg[1].a = -26
		leg[-1].h = V3(24 - w1 * 14 - 30 * fall, 0, -7 - 7 * fall)
		leg[-1].k = -52 + w2 * 16
		leg[-1].a = -14

	elseif ph == "glide" then
		springy = true
		local gl = Z.gl
		local o = sm01(gl.open)
		local fl = sin(now * 8.5) * 0.6 + sin(now * 4.7 + 1.3) * 0.4
		local sp = clamp(speed / 120, 0, 1)
		pitch = (-1.36 + clamp(gam, -1, 0.7) * 0.8) * o + 0.3 * (1 - o)
		roll = gl.bank
		waistX = -5 * o
		waistY = -gl.steer * 9 * o
		for _, sd in ipairs({ 1, -1 }) do
			local into = clamp(-gl.bank * sd, -1, 1)
			arm[sd].s = V3(-(12 + 10 * into) * o + fl * sd * 2.5 * sp, 0, sd * (24 + (64 - 6 * into) * o + fl * 3 * sp))
			arm[sd].e = 5 * o + fl * sd * 3 * sp
			leg[sd].h = V3((-6 - 6 * into) * o - fl * 4 * sp, 0, sd * (5 + 24 * o))
			leg[sd].k = -6 * o
			leg[sd].a = -32 * o
		end

	elseif ph == "land" then
		local f = sm01(P.t / 0.12) * (1 - sm01((P.t - 0.18) / 0.18))
		pitch = -0.30 * f
		waistX = -14 * f
		for _, sd in ipairs({ 1, -1 }) do
			leg[sd].h = V3(68 * f, 0, sd * 10 * f)
			leg[sd].k = -118 * f
			leg[sd].a = 0
			arm[sd].s = V3(20 * f, 0, sd * 28 * f)
			arm[sd].e = 25 * f
		end
		if P.t >= 0.36 then P.want = false end
	end

	do
		local h = math.min(dt, 1 / 30)
		local raw = (v - (P.lastV or v)) / math.max(dt, 1 / 240)
		P.lastV = v
		P.acc = (P.acc or V3(0, 0, 0)):Lerp(raw, 1 - exp(-7 * dt))
		if ph == "swing" or ph == "air" or ph == "zip" then
			local lc = hrp.CFrame:VectorToObjectSpace(P.acc)
			local lagX = clamp(lc.Z * 0.14, -24, 24)
			local lagZ = clamp(-lc.X * 0.14, -20, 20)
			P.sp = P.sp or {}
			local function spring(key, goal, k, d)
				local st = P.sp[key]
				if not st then
					st = { x = goal, v = goal * 0 }
					P.sp[key] = st
				end
				st.v = st.v + ((goal - st.x) * k - st.v * d) * h
				st.x = st.x + st.v * h
				return st.x
			end
			for _, sd in ipairs({ 1, -1 }) do
				local id = tostring(sd)
				leg[sd].h = spring("lh" .. id, leg[sd].h + V3(lagX, 0, lagZ), 85, 10)
				leg[sd].k = spring("lk" .. id, leg[sd].k - math.abs(lagX) * 0.6, 70, 8)
				leg[sd].a = spring("la" .. id, leg[sd].a, 60, 7)
				arm[sd].s = spring("as" .. id, arm[sd].s + V3(lagX * 0.7, 0, lagZ * 0.7), 110, 12)
				arm[sd].e = spring("ae" .. id, arm[sd].e, 80, 9)
			end
			waistX = spring("wx", waistX, 100, 13)
			waistY = spring("wy", waistY, 80, 11)
		else
			P.sp = nil
		end
		if ph == "flip" then
			P.twist = twist
		else
			P.twist = (P.twist or 0) + (twist - (P.twist or 0)) * (1 - exp(-9 * dt))
		end
	end

	if (ph == "air" or ph == "flip") and not Sw.on and now - P.air0 > 0.25 then
		P.fall = math.max(P.fall, -v.Y)
		if hum.FloorMaterial ~= Enum.Material.Air then
			if P.fall >= Config.LandAnimMinFall then
				P.flip = 0
				setPhase("land")
			else
				P.want = false
			end
		end
	end
	if ph == "air" and now - P.air0 > 12 then P.want = false end

	if ph ~= "flip" and P.flip ~= 0 then
		local wrapped = (P.flip + math.pi) % (2 * math.pi) - math.pi
		P.flip = wrapped * exp(-14 * dt)
		if math.abs(P.flip) < 0.01 then P.flip = 0 end
		flipping = clamp(math.abs(P.flip) / 0.3, 0, 1)
	end

	if springy then
		local h = math.min(dt, 1 / 30)
		P.pv = (P.pv or 0) + ((pitch - P.pitch) * 190 - (P.pv or 0) * 15) * h
		P.rv = (P.rv or 0) + ((roll - P.roll) * 150 - (P.rv or 0) * 11) * h
		P.pitch = P.pitch + P.pv * h
		P.roll = P.roll + P.rv * h
	else
		P.pv, P.rv = 0, 0
		P.pitch = P.pitch + (pitch - P.pitch) * (1 - exp(-AN.RootRate * dt))
		P.roll = P.roll + (roll - P.roll) * (1 - exp(-AN.RootRate * dt))
	end
	local rootRot = CFrame.Angles(0, 0, P.roll * (1 - flipping)) * CFrame.Angles(P.pitch - P.flip, 0, 0) * CFrame.Angles(0, ph == "zip" and twist or P.twist, 0)
	local rootT = jointRot(J.root, rootRot)
	if P.w >= 0.999 then J.root.Transform = rootT else J.root.Transform = CFrame.new():Lerp(rootT, P.w) end

	if J.waist then
		commit(J.waist, jointRot(J.waist, angs(waistX, waistY, 0)), AN.LimbRate, dt)
	end
	if J.neck then
		local nx = -deg(P.pitch) * 0.7
		if flipping > 0 then nx = 0 end
		commit(J.neck, jointRot(J.neck, angs(nx, 0, 0)), AN.NeckRate, dt)
	end

	local sides = {
		[1] = { chain = R.armR, el = J.rel, wr = J.rwr },
		[-1] = { chain = R.armL, el = J.lel, wr = J.lwr },
	}
	for sd, info in pairs(sides) do
		local ch2 = info.chain
		local doneIK = false
		if useIK and (dualIK or sd == S1) and Sw.anchorPos then
			local p0n = predCF(R, ch2.sh.Part0)
			local shW = (p0n * ch2.sh.C0).Position
			local dir = Sw.anchorPos - shW
			if dir.Magnitude > 0.5 then
				local tgt = shW + dir.Unit * ch2.reach * reachK
				local B, eb = solveArm(ch2, p0n, tgt, sd, p0n.RightVector, p0n.UpVector, -p0n.LookVector)
				if B then
					commit(ch2.sh, B, AN.IKRate, dt)
					if ch2.elbow then commit(ch2.elbow, eb or CFrame.new(), AN.IKRate, dt) end
					if info.wr then commit(info.wr, jointRot(info.wr, angs(-8, 0, 0)), AN.LimbRate, dt) end
					doneIK = true
				end
			end
		end
		if not doneIK then
			local a = arm[sd]
			commit(ch2.sh, jointRot(ch2.sh, angs(a.s.X, a.s.Y, a.s.Z)), AN.LimbRate, dt)
			if info.el then commit(info.el, jointRot(info.el, angs(a.e, 0, 0)), AN.LimbRate, dt) end
			if info.wr then commit(info.wr, CFrame.new(), AN.LimbRate, dt) end
		end
	end

	local hipScale = R.isR15 and 1 or 0.65
	local legJ = {
		[1] = { hip = J.rhip, kn = J.rkn, an = J.ran },
		[-1] = { hip = J.lhip, kn = J.lkn, an = J.lan },
	}
	for sd, info in pairs(legJ) do
		local l = leg[sd]
		if info.hip then commit(info.hip, jointRot(info.hip, angs(l.h.X * hipScale, l.h.Y, l.h.Z)), AN.LimbRate, dt) end
		if info.kn then commit(info.kn, jointRot(info.kn, angs(l.k, 0, 0)), AN.LimbRate, dt) end
		if info.an then commit(info.an, jointRot(info.an, angs(l.a, 0, 0)), AN.LimbRate, dt) end
	end
end

local function fovStep(dt)
	if not Config.DynamicFOV then return end
	local cam = Workspace.CurrentCamera
	if not cam then return end
	local ch, hum, hrp = charParts()
	if P.engaged and ch and P.fov0 then
		local spd = clamp(hrp.AssemblyLinearVelocity.Magnitude / 110, 0, 1)
		local target = P.fov0 + Config.MaxFOVAdd * spd
		cam.FieldOfView = cam.FieldOfView + (target - cam.FieldOfView) * math.min(1, dt * 4)
	elseif P.fov0 then
		cam.FieldOfView = cam.FieldOfView + (P.fov0 - cam.FieldOfView) * math.min(1, dt * 5)
		if math.abs(cam.FieldOfView - P.fov0) < 0.15 then
			cam.FieldOfView = P.fov0
			P.fov0 = nil
		end
	end
end

local UI = Config.UI
local function getGuiParent()
	return player:FindFirstChildOfClass("PlayerGui") or player:WaitForChild("PlayerGui", 15)
end

local function round(o, r)
	local u = Instance.new("UICorner")
	u.CornerRadius = UDim.new(0, r)
	u.Parent = o
	return u
end
local function stroke(o, col, th, tr)
	local s = Instance.new("UIStroke")
	s.Color = col
	s.Thickness = th
	s.Transparency = tr or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = o
	return s
end

Z.lang = (function()
	local L = { cur = "pt" }
	local FILE = "SpiderJXz/Idioma.txt"
	local subs = {}
	pcall(function()
		if isfile and isfile(FILE) then
			local v = readfile(FILE)
			if v == "en" or v == "pt" then L.cur = v end
		end
	end)

	local PH = {
		{ "EXPLOSÃO PRONTA", "BLAST READY" },
		{ "TOQUE EM UM BOTÃO", "TAP A BUTTON" },
		{ "ALVO SEM VISAO", "TARGET NOT VISIBLE" },
		{ "SALVAR E SAIR", "SAVE & EXIT" },
		{ "RESETAR ESTE", "RESET THIS" },
		{ "RESETAR TUDO", "RESET ALL" },
		{ "SINAL FRACO", "WEAK SIGNAL" },
		{ "1ª PESSOA", "1ST PERSON" },
		{ "3ª PESSOA", "3RD PERSON" },
		{ "COM FOME", "HUNGRY" },
	}
	local W = {
		["HABILIDADES"] = "ABILITIES", ["PRONTO"] = "READY", ["ATIVO"] = "ACTIVE", ["DESLIGADO"] = "OFF",
		["SEGURANDO"] = "HOLDING", ["SEGURE"] = "HOLD", ["SOLTAR"] = "RELEASE", ["BALANÇO"] = "SWING",
		["ESCALAR"] = "CLIMB", ["DUPLA"] = "DOUBLE", ["PUXAR"] = "PULL", ["ESQUIVAR"] = "DODGE",
		["SENSOR"] = "SENSE", ["VESTIDA"] = "WORN", ["MÁSCARA"] = "MASK", ["PULAR"] = "JUMP",
		["COLETAR"] = "COLLECT", ["ARREMESSAR"] = "THROW", ["FOGO"] = "FIRE", ["NOTURNA"] = "NIGHT",
		["TERMICA"] = "THERMAL", ["PULA"] = "JUMP", ["SOBE"] = "UP", ["BAIXA"] = "CROUCH",
		["DESCE"] = "DOWN", ["CORRE"] = "RUN", ["ALVO"] = "TARGET", ["CONTROLE"] = "CONTROL",
		["VISÃO"] = "VISION", ["VISAO"] = "VISION", ["FILTRO"] = "FILTER", ["GUARDADO"] = "STOWED",
		["EDITAR"] = "EDIT", ["BOTÕES"] = "BUTTONS", ["RECOLHENDO"] = "RECALLING", ["MONITORANDO"] = "TRACKING",
		["LIVRE"] = "FREE", ["CONTROLANDO"] = "CONTROLLING", ["PLANADOR"] = "GLIDER", ["GUARDADOS"] = "HIDDEN",
		["SOLTOS"] = "OUT", ["PLANANDO"] = "GLIDING", ["TENTÁCULOS"] = "TENTACLES", ["EDITANDO"] = "EDITING",
		["VEL"] = "SPD", ["SINAL"] = "SIGNAL", ["ESPACO"] = "SPACE",
		["andar"] = "walk", ["mover"] = "move", ["subir"] = "rise", ["descer"] = "descend",
		["pular"] = "jump", ["agachar"] = "crouch", ["correr"] = "run", ["visao"] = "vision",
		["alvo"] = "target", ["desmarcar"] = "untarget", ["sair"] = "exit",
	}

	local cache, cacheN = {}, 0
	function L.tr(s)
		if L.cur ~= "en" or s == "" then return s end
		local hit = cache[s]
		if hit then return hit end
		local out = s
		for _, p in ipairs(PH) do
			local a, b = string.find(out, p[1], 1, true)
			while a do
				out = string.sub(out, 1, a - 1) .. p[2] .. string.sub(out, b + 1)
				a, b = string.find(out, p[1], a + #p[2], true)
			end
		end
		out = (string.gsub(out, "[%w\128-\255]+", function(w) return W[w] end))
		cacheN += 1
		if cacheN > 400 then cache, cacheN = {}, 1 end
		cache[s] = out
		return out
	end

	function L.pick(pt, en)
		return L.cur == "en" and en or pt
	end

	function L.on(f)
		subs[#subs + 1] = f
		return function()
			for i, g in ipairs(subs) do
				if g == f then table.remove(subs, i) break end
			end
		end
	end

	local rec = setmetatable({}, { __mode = "k" })
	local mine = setmetatable({}, { __mode = "k" })

	local function show(o)
		local pt = rec[o]
		if pt == nil then return end
		local want = L.tr(pt)
		if o.Text ~= want then
			mine[o] = want
			o.Text = want
		end
	end

	local function ours(n)
		if n == "SpiderUI_JXz" or n == "AlvoDrone" or n == "AndarEmTudoGUI" then return true end
		return string.sub(n, -4) == "_JXz" and n ~= "SpiderTutorial_JXz" and n ~= "SpiderLang_JXz"
	end

	local function adopt(o)
		if rec[o] ~= nil then return end
		if not (o:IsA("TextLabel") or o:IsA("TextButton")) then return end
		local sg = o:FindFirstAncestorWhichIsA("ScreenGui")
		if not sg or not ours(sg.Name) then return end
		rec[o] = o.Text
		if not o.TextScaled and o.TextSize < 20 then
			o.TextSize = math.floor(o.TextSize * 1.12 + 0.5)
		end
		o:GetPropertyChangedSignal("Text"):Connect(function()
			local t = o.Text
			if mine[o] == t then return end
			rec[o] = t
			show(o)
		end)
		show(o)
	end

	function L.set(v)
		if v ~= "pt" and v ~= "en" then return end
		L.cur = v
		pcall(function()
			if makefolder and isfolder and not isfolder("SpiderJXz") then makefolder("SpiderJXz") end
			writefile(FILE, v)
		end)
		for o in pairs(rec) do pcall(show, o) end
		for _, f in ipairs({ table.unpack(subs) }) do pcall(f, v) end
	end

	local pg = getGuiParent()
	if pg then
		for _, d in ipairs(pg:GetDescendants()) do pcall(adopt, d) end
		track(pg.DescendantAdded:Connect(function(d) pcall(adopt, d) end))
	end
	return L
end)()


local gui = Instance.new("ScreenGui")
gui.Name = "SpiderUI_JXz"
gui.ResetOnSpawn = false
gui.DisplayOrder = 60
gui.IgnoreGuiInset = true
gui.Parent = getGuiParent()

local bar = Instance.new("Frame")
bar.Name = "Habilidades"
bar.AnchorPoint = Vector2.new(1, 0.5)
bar.Position = UDim2.new(1, -22, 0.45, 0)
bar.Size = UDim2.fromOffset(186, 224)
bar.BackgroundTransparency = 1
bar.Parent = gui

local barScale = Instance.new("UIScale")
barScale.Parent = bar
do
	local cam = Workspace.CurrentCamera
	if cam then
		local k = cam.ViewportSize.X < 700 and 0.85 or 1
		barScale.Scale = math.min(k, (cam.ViewportSize.Y * 0.86) / 224)
	end
end

local title = Instance.new("TextLabel")
title.Position = UDim2.fromOffset(98, 0)
title.Size = UDim2.fromOffset(88, 14)
title.BackgroundTransparency = 1
title.Font = Enum.Font.Bangers
title.TextSize = 10
title.TextColor3 = UI.Muted
title.Text = "HABILIDADES"
title.LayoutOrder = 0
title.Parent = bar

local slots = {}

local function buildSpiderIcon(parent, color)
	local ic = Instance.new("Frame")
	ic.Name = "Aranha"
	ic.AnchorPoint = Vector2.new(0.5, 0.5)
	ic.Position = UDim2.fromScale(0.5, 0.5)
	ic.Size = UDim2.fromOffset(40, 34)
	ic.BackgroundTransparency = 1
	ic.Parent = parent
	local parts = {}
	for _, r in ipairs({ -58, -24, 24, 58 }) do
		local leg = Instance.new("Frame")
		leg.AnchorPoint = Vector2.new(0.5, 0.5)
		leg.Position = UDim2.fromScale(0.5, 0.5)
		leg.Size = UDim2.fromOffset(40, 3)
		leg.Rotation = r
		leg.BackgroundColor3 = color
		leg.BorderSizePixel = 0
		leg.Parent = ic
		round(leg, 2)
		parts[#parts + 1] = leg
	end
	local body = Instance.new("Frame")
	body.AnchorPoint = Vector2.new(0.5, 0.5)
	body.Position = UDim2.fromScale(0.5, 0.56)
	body.Size = UDim2.fromOffset(15, 19)
	body.BackgroundColor3 = color
	body.BorderSizePixel = 0
	body.Parent = ic
	round(body, 8)
	parts[#parts + 1] = body
	local head = Instance.new("Frame")
	head.AnchorPoint = Vector2.new(0.5, 0.5)
	head.Position = UDim2.fromScale(0.5, 0.26)
	head.Size = UDim2.fromOffset(9, 9)
	head.BackgroundColor3 = color
	head.BorderSizePixel = 0
	head.Parent = ic
	round(head, 5)
	parts[#parts + 1] = head
	return parts
end

local function makeAbilityButton(def)
	local slot = Instance.new("Frame")
	slot.Name = def.name
	slot.Size = UDim2.fromOffset(88, 96)
	slot.BackgroundTransparency = 1
	slot.Position = UDim2.fromOffset(def.x, def.y)
	slot.Parent = bar

	local base = Instance.new("Frame")
	base.Name = "Base"
	base.Position = UDim2.fromOffset(0, 8)
	base.Size = UDim2.fromOffset(88, 88)
	base.BackgroundColor3 = UI.Base
	base.BorderSizePixel = 0
	base.Parent = slot
	round(base, 18)
	stroke(base, Color3.fromRGB(0, 0, 0), 1, 0.6)

	local face = Instance.new("TextButton")
	face.Name = "Face"
	face.AutoButtonColor = false
	face.Text = ""
	face.Position = UDim2.fromOffset(0, 0)
	face.Size = UDim2.fromOffset(88, 88)
	face.BackgroundColor3 = UI.Face
	face.BorderSizePixel = 0
	face.ClipsDescendants = true
	face.Parent = slot
	round(face, 18)
	local edge = stroke(face, UI.Edge, 2, 0)

	local hi = Instance.new("Frame")
	hi.Name = "Brilho"
	hi.AnchorPoint = Vector2.new(0.5, 0)
	hi.Position = UDim2.new(0.5, 0, 0, 3)
	hi.Size = UDim2.new(1, -28, 0, 3)
	hi.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	hi.BackgroundTransparency = 0.9
	hi.BorderSizePixel = 0
	hi.Parent = face
	round(hi, 2)

	local glow = Instance.new("Frame")
	glow.Name = "Faixa"
	glow.AnchorPoint = Vector2.new(0.5, 1)
	glow.Position = UDim2.new(0.5, 0, 1, -3)
	glow.Size = UDim2.new(0.55, 0, 0, 4)
	glow.BackgroundColor3 = UI.Red
	glow.BorderSizePixel = 0
	glow.Parent = face
	round(glow, 2)

	local iconHolder = Instance.new("Frame")
	iconHolder.Name = "Icone"
	iconHolder.AnchorPoint = Vector2.new(0.5, 0)
	iconHolder.Position = UDim2.new(0.5, 0, 0, 10)
	iconHolder.Size = UDim2.fromOffset(44, 38)
	iconHolder.BackgroundTransparency = 1
	iconHolder.Parent = face
	local iconParts = buildSpiderIcon(iconHolder, UI.Text)

	local lbl = Instance.new("TextLabel")
	lbl.Name = "Nome"
	lbl.AnchorPoint = Vector2.new(0.5, 0)
	lbl.Position = UDim2.new(0.5, 0, 0, 54)
	lbl.Size = UDim2.new(1, -8, 0, 14)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.Bangers
	lbl.TextSize = 12
	lbl.TextColor3 = UI.Text
	lbl.Text = def.label
	lbl.Parent = face

	local st = Instance.new("TextLabel")
	st.Name = "Estado"
	st.AnchorPoint = Vector2.new(0.5, 0)
	st.Position = UDim2.new(0.5, 0, 0, 69)
	st.Size = UDim2.new(1, -8, 0, 10)
	st.BackgroundTransparency = 1
	st.Font = Enum.Font.Bangers
	st.TextSize = 9
	st.TextColor3 = UI.Muted
	st.Text = "PRONTO"
	st.Parent = face

	local key = Instance.new("TextLabel")
	key.Name = "Tecla"
	key.Position = UDim2.fromOffset(7, 6)
	key.Size = UDim2.fromOffset(16, 16)
	key.BackgroundColor3 = UI.Base
	key.BorderSizePixel = 0
	key.Font = Enum.Font.Bangers
	key.TextSize = 10
	key.TextColor3 = UI.Muted
	key.Text = def.key or ""
	key.Visible = UIS.KeyboardEnabled
	key.Parent = face
	round(key, 5)

	local cd = Instance.new("Frame")
	cd.Name = "Recarga"
	cd.AnchorPoint = Vector2.new(0, 1)
	cd.Position = UDim2.new(0, 0, 1, 0)
	cd.Size = UDim2.new(1, 0, 0, 0)
	cd.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	cd.BackgroundTransparency = 0.55
	cd.BorderSizePixel = 0
	cd.ZIndex = 5
	cd.Parent = face
	round(cd, 18)

	local tw = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local pressed = false
	local function press(on)
		pressed = on
		TweenService:Create(face, tw, { Position = on and UDim2.fromOffset(0, 6) or UDim2.fromOffset(0, 0) }):Play()
	end
	track(face.MouseLeave:Connect(function()
		TweenService:Create(face, tw, { BackgroundColor3 = UI.Face }):Play()
	end))
	track(face.MouseEnter:Connect(function()
		TweenService:Create(face, tw, { BackgroundColor3 = UI.FaceHi }):Play()
	end))

	track(face.InputBegan:Connect(function(input)
		local t = input.UserInputType
		if Z.editing and def.name ~= "DroneEditar" then return end
		if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
			press(true)
			if def.onDown then def.onDown() end
			local c
			c = input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					if c then c:Disconnect() end
					press(false)
					if def.onUp then def.onUp() end
				end
			end)
		end
	end))

	local obj = { def = def, face = face, edge = edge, glow = glow, st = st, cd = cd, lbl = lbl, icon = iconParts, key = key }
	slots[#slots + 1] = obj
	return obj
end

local function safeCall(fn)
	local ok, e = pcall(fn)
	if not ok then dbg("erro ao atirar: " .. tostring(e)) end
end
local swingPress, swingRelease
swingPress = function()
	safeCall(function()
		if Dr.ctrl then return end
		if Z.gl.on then Z.gl.stop("air") end
		climbExitToSwing()
		if Z.pullOn then
			Z.grab()
		elseif Z.on then
			Z.fire()
		elseif Config.HoldToSwing then
			if not Sw.on then fireWeb() end
		else
			toggleSwing()
		end
	end)
end
swingRelease = function()
	if Z.pullOn then safeCall(Z.letGo) end
	if Config.HoldToSwing and Sw.on and not Sw.dual then safeCall(function() releaseWeb(true) end) end
end

local balancoBtn = makeAbilityButton({
	name = "Balanco",
	label = "BALANÇO",
	key = "E",
	x = 98,
	y = 20,
	onDown = function() swingPress() end,
	onUp = function() swingRelease() end,
})

local climbBtn = makeAbilityButton({
	name = "Escalar",
	label = "ESCALAR",
	key = "Q",
	x = 98,
	y = 126,
	onDown = function() safeCall(climbToggle) end,
})

local lastClimbState = nil
local Sp = { on = false, track = nil, hum = nil, base = nil, failHum = nil }

local function spStopTrack()
	if Sp.track then pcall(function() Sp.track:Stop(0.2) end) end
end

local function spRestore()
	if Sp.hum and Sp.base and Sp.hum.Parent then Sp.hum.WalkSpeed = Sp.base end
	Sp.base = nil
end

local function spLoad(hum)
	if Sp.hum == hum and Sp.track then return Sp.track end
	if Sp.failHum == hum then return nil end
	local animator = hum:FindFirstChildOfClass("Animator")
	if not animator then return nil end
	if Sp.loading then return nil end
	Sp.loading = true
	task.spawn(function()
		local tr = PK.load(animator, Config.SprintAnim, PK.doAnimate(hum.Parent, "run"))
		Sp.loading = false
		if not tr then
			Sp.failHum = hum
			dbg("animacao de sprint nao carregou")
			return
		end
		tr.Priority = Enum.AnimationPriority.Action4
		tr.Looped = true
		Sp.hum, Sp.track = hum, tr
	end)
	return nil
end

local function sprintToggle()
	Sp.on = not Sp.on
	if not Sp.on then
		spRestore()
		spStopTrack()
	end
end

local function spStep()
	local ch, hum, hrp = charParts()
	if not ch then return end
	local climbing = Cl.isOn()
	local allowed = Sp.on and not Sw.on and not P.engaged and not hum.Sit
	if allowed then
		if Sp.hum ~= hum then Sp.base = nil end
		Sp.hum = hum
		if not Sp.base then Sp.base = hum.WalkSpeed end
		hum.WalkSpeed = Config.SprintSpeed
	else
		spRestore()
	end
	local v = hrp.AssemblyLinearVelocity
	local hs = Vector3.new(v.X, 0, v.Z).Magnitude
	local running
	if climbing then
		running = allowed and Cl.groundRun()
	else
		running = allowed and hum.MoveDirection.Magnitude > 0.1 and hum.FloorMaterial ~= Enum.Material.Air and hs > 6
	end
	if running then
		local tr = spLoad(hum)
		if tr then
			if not tr.IsPlaying then tr:Play(0.15) end
			tr:AdjustSpeed(Config.SprintAnimSpeed)
		end
	elseif Sp.track and Sp.track.IsPlaying then
		Sp.track:Stop(0.2)
	end
end

local sprintBtn = makeAbilityButton({
	name = "Sprint",
	label = "SPRINT",
	key = "SH",
	x = 0,
	y = 126,
	onDown = function() safeCall(sprintToggle) end,
})

local lastSprintState = nil
local function sprintUI()
	local active = Sp.on
	if active == lastSprintState then return end
	lastSprintState = active
	local tw = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(sprintBtn.edge, tw, { Color = active and UI.Gold or UI.Edge }):Play()
	TweenService:Create(sprintBtn.glow, tw, { BackgroundColor3 = UI.Gold, Size = active and UDim2.new(1, -28, 0, 4) or UDim2.new(0.55, 0, 0, 4) }):Play()
	sprintBtn.st.Text = active and "ATIVO" or "DESLIGADO"
	sprintBtn.st.TextColor3 = active and UI.Gold or UI.Muted
	for _, p in ipairs(sprintBtn.icon) do
		TweenService:Create(p, tw, { BackgroundColor3 = active and UI.Gold or UI.Text }):Play()
	end
end

local function climbUI()
	local active = Cl.isOn()
	if active == lastClimbState then return end
	lastClimbState = active
	local tw = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(climbBtn.edge, tw, { Color = active and UI.Blue or UI.Edge }):Play()
	TweenService:Create(climbBtn.glow, tw, { BackgroundColor3 = UI.Blue, Size = active and UDim2.new(1, -28, 0, 4) or UDim2.new(0.55, 0, 0, 4) }):Play()
	climbBtn.st.Text = active and "ATIVO" or "DESLIGADO"
	climbBtn.st.TextColor3 = active and UI.Blue or UI.Muted
	for _, p in ipairs(climbBtn.icon) do
		TweenService:Create(p, tw, { BackgroundColor3 = active and UI.Blue or UI.Text }):Play()
	end
end

local lastUIState = nil
local function uiStep(dt)
	climbUI()
	sprintUI()
	local ch = charParts()
	local active = Sw.on
	local cdLeft = clamp(1 - (os.clock() - Sw.lastShot) / Config.ShotCooldown, 0, 1)
	if active then cdLeft = 0 end
	balancoBtn.cd.Size = UDim2.new(1, 0, cdLeft, 0)
	local state = active and "on" or "off"
	if state ~= lastUIState then
		lastUIState = state
		local tw = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local col = active and UI.Red or UI.Text
		TweenService:Create(balancoBtn.edge, tw, { Color = active and UI.Red or UI.Edge }):Play()
		TweenService:Create(balancoBtn.glow, tw, { Size = active and UDim2.new(1, -28, 0, 4) or UDim2.new(0.55, 0, 0, 4) }):Play()
		if Config.HoldToSwing then
			balancoBtn.st.Text = active and "SEGURANDO" or "SEGURE"
		else
			balancoBtn.st.Text = active and "SOLTAR" or "PRONTO"
		end
		balancoBtn.st.TextColor3 = active and UI.Red or UI.Muted
		for _, p in ipairs(balancoBtn.icon) do
			TweenService:Create(p, tw, { BackgroundColor3 = col }):Play()
		end
	end
end

Z.dot = Instance.new("Frame")
Z.dot.Name = "Mira"
Z.dot.AnchorPoint = Vector2.new(0.5, 0.5)
Z.dot.Position = UDim2.fromScale(0.5, 0.5)
Z.dot.Size = UDim2.fromOffset(4, 4)
Z.dot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
Z.dot.BorderSizePixel = 0
Z.dot.Visible = false
Z.dot.Parent = gui
round(Z.dot, 2)
Z.dotEdge = stroke(Z.dot, Color3.fromRGB(0, 0, 0), 1, 0.6)

Z.btn = makeAbilityButton({
	name = "Variante",
	label = "DUPLA",
	key = "R",
	x = 37,
	y = 42,
	onDown = function() safeCall(Z.toggle) end,
})
Z.btn.st.Text = "DESLIGADO"
Instance.new("UIScale", Z.btn.face.Parent).Scale = 0.6

Z.toggle = function()
	Z.drop()
	if Sw.on then releaseWeb(true) end
	Z.on = not Z.on
	if Z.on and Z.pullOn then
		Z.pullOn = false
		Z.paint(Z.pbtn, false)
	end
	local tw = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(Z.btn.edge, tw, { Color = Z.on and UI.Red or UI.Edge }):Play()
	TweenService:Create(Z.btn.glow, tw, { Size = Z.on and UDim2.new(1, -28, 0, 4) or UDim2.new(0.55, 0, 0, 4) }):Play()
	Z.btn.st.Text = Z.on and "ATIVO" or "DESLIGADO"
	Z.btn.st.TextColor3 = Z.on and UI.Red or UI.Muted
	for _, p in ipairs(Z.btn.icon) do
		TweenService:Create(p, tw, { BackgroundColor3 = Z.on and UI.Red or UI.Text }):Play()
	end
end

Z.paint = function(btn, on)
	local tw = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(btn.edge, tw, { Color = on and UI.Red or UI.Edge }):Play()
	TweenService:Create(btn.glow, tw, { Size = on and UDim2.new(1, -28, 0, 4) or UDim2.new(0.55, 0, 0, 4) }):Play()
	btn.st.Text = on and "ATIVO" or "DESLIGADO"
	btn.st.TextColor3 = on and UI.Red or UI.Muted
	for _, p in ipairs(btn.icon) do
		TweenService:Create(p, tw, { BackgroundColor3 = on and UI.Red or UI.Text }):Play()
	end
end

Z.ray = function(hrp, extra)
	local cam = Workspace.CurrentCamera
	if not cam then return nil end
	local from = cam.CFrame.Position
	local rp = raycastParams()
	rp.RespectCanCollide = false
	if extra then
		local list = rp.FilterDescendantsInstances
		list[#list + 1] = extra
		rp.FilterDescendantsInstances = list
	end
	local dir = cam.CFrame.LookVector * (Config.GrabRange + (from - hrp.Position).Magnitude)
	return Workspace:Raycast(from, dir, rp), from + dir
end

Z.grabTarget = function(hrp)
	local res = Z.ray(hrp)
	if not res then return nil end
	local part = res.Instance
	if not part:IsA("BasePart") or part:IsA("Terrain") then return nil end
	local root = part.AssemblyRootPart
	if not root or root.Anchored or root.AssemblyMass > Config.GrabMaxMass then return nil end
	local m = part:FindFirstAncestorWhichIsA("Model")
	while m do
		if m:FindFirstChildOfClass("Humanoid") then return nil end
		m = m:FindFirstAncestorWhichIsA("Model")
	end
	if (res.Position - hrp.Position).Magnitude > Config.GrabRange then return nil end
	return root, res.Position
end

Z.drop = function()
	local g = Z.g
	if not g then return end
	Z.g = nil
	for _, o in ipairs(g.objs) do pcall(function() o:Destroy() end) end
	for p, old in pairs(g.col) do
		task.delay(0.15, function()
			if p.Parent then p.CanCollide = old end
		end)
	end
	if g.hum.Parent then
		local root = g.hum.Parent:FindFirstChild("HumanoidRootPart")
		if root and g.faceYaw then
			root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, g.faceYaw, 0)
			root.AssemblyAngularVelocity = V3(0, 0, 0)
		end
		g.hum.AutoRotate = g.autoRot
	end
	if Rig then
		for _, j in ipairs(Rig.list) do
			if j.Parent then j.Transform = CFrame.new() end
		end
	end
end

Z.grab = function()
	local ch, hum, hrp = charParts()
	if not ch or hum.Sit or Z.g then return end
	local part, hitPos = Z.grabTarget(hrp)
	if not part then return end
	if Sw.on then releaseWeb(true) end
	disengage()
	if not Rig or Rig.ch ~= ch or not Rig.hrp.Parent then
		Rig = buildRig(ch)
	end
	if not Rig then return end

	local g = {
		part = part, hum = hum, stage = "shoot", t = 0, w = 0, ang = 0,
		objs = {}, beams = {}, col = {}, autoRot = hum.AutoRotate, held = true,
		offset = part.CFrame:PointToObjectSpace(hitPos),
	}
	hum.AutoRotate = false
	local att = Instance.new("Attachment")
	att.Parent = part
	att.WorldPosition = hrp.Position
	g.att = att
	g.objs[1] = att
	for _, sd in ipairs({ 1, -1 }) do
		local hand = handPartFor(Rig, sd)
		if hand then
			local h0 = Instance.new("Attachment")
			h0.Position = V3(0, -hand.Size.Y * 0.45, 0)
			h0.Parent = hand
			local b = Instance.new("Beam")
			b.Attachment0 = h0
			b.Attachment1 = att
			b.FaceCamera = true
			b.Segments = 20
			b.Width0 = Config.WebWidth
			b.Width1 = Config.WebWidth
			b.LightEmission = 0.8
			b.LightInfluence = 0
			b.Color = ColorSequence.new(Config.WebColor)
			b.Transparency = NumberSequence.new(0.05)
			b.Parent = h0
			g.beams[#g.beams + 1] = { b = b, sd = sd }
			g.objs[#g.objs + 1] = h0
		end
	end
	Z.g = g
	playSound(Config.SoundPull, Config.SoundPullVol, 1)
end

Z.letGo = function()
	if Z.g then Z.g.held = false end
end

Z.throw = function(g, hrp)
	local part = g.part
	local res, far = Z.ray(hrp, part)
	local goal = res and res.Position or far
	local dir = goal and (goal - part.Position) or hrp.CFrame.LookVector
	dir = dir.Magnitude > 0.1 and dir.Unit or hrp.CFrame.LookVector
	part.AssemblyLinearVelocity = dir * Config.GrabThrow + V3(0, 8, 0)
	part.AssemblyAngularVelocity = V3(math.random(-12, 12), math.random(-12, 12), math.random(-12, 12))
	for _, o in ipairs(g.objs) do pcall(function() o:Destroy() end) end
	table.clear(g.objs)
	table.clear(g.beams)
	local flat = V3(dir.X, 0, dir.Z)
	if flat.Magnitude < 0.1 then
		local look = Workspace.CurrentCamera.CFrame.LookVector
		flat = V3(look.X, 0, look.Z)
	end
	if flat.Magnitude > 0.01 then g.faceYaw = atan2(-flat.X, -flat.Z) end
	g.stage, g.t = "throw", 0
	playSound("rbxasset://sounds/swordslash.wav", 0.6, 0.9)
end

Z.grabStep = function(dt)
	local g = Z.g
	if not g then return end
	local ch, hum, hrp = charParts()
	local part = g.part
	if not ch or hum ~= g.hum or not Rig or not Rig.hrp.Parent or (g.stage ~= "throw" and (not part.Parent or part.Anchored)) then
		Z.drop()
		return
	end
	g.t = g.t + dt
	g.w = math.min(1, g.w + dt * 7)

	if g.stage == "shoot" then
		local f = clamp(g.t / 0.16, 0, 1)
		g.att.WorldPosition = hrp.Position:Lerp(part.CFrame:PointToWorldSpace(g.offset), f)
		if f >= 1 then
			g.stage, g.t = "reel", 0
			g.ang = atan2(part.Position.Z - hrp.Position.Z, part.Position.X - hrp.Position.X)
			g.att.Position = g.offset
			g.start = (part.Position - hrp.Position).Magnitude
			for _, p in ipairs(part:GetConnectedParts(true)) do
				g.col[p] = p.CanCollide
				p.CanCollide = false
			end
		end
	elseif g.stage == "reel" or g.stage == "hold" or g.stage == "wind" then
		local size = part.Size.Magnitude * 0.5
		local wf = 0
		if g.stage == "wind" then
			wf = clamp(g.t / g.windT, 0, 1)
			g.ang = g.a0 + g.rem * wf ^ 1.6
		else
			g.ang = g.ang + dt * Config.GrabSpin * (g.stage == "hold" and 0.3 + 0.7 * sm01(g.t / 0.9) or 0.2)
		end
		local r = Config.GrabOrbit + size
		r = r + wf * 2
		local goal = hrp.Position + V3(cos(g.ang) * r, 3 + size * 0.5 + sin(g.ang * 1.0) * 1.8 + wf * 2.5, sin(g.ang) * r)
		local d = goal - part.Position
		local cap = g.stage == "reel" and Config.GrabReelSpeed or 220
		local vel = d * 14
		if vel.Magnitude > cap then vel = vel.Unit * cap end
		part.AssemblyLinearVelocity = vel
		part.AssemblyAngularVelocity = V3(2, 5, 1)
		if g.stage == "reel" then
			if d.Magnitude < 5 then
				g.stage, g.t = "hold", 0
				g.ang = atan2(part.Position.Z - hrp.Position.Z, part.Position.X - hrp.Position.X)
			elseif g.t > 2.5 then
				dbg("o jogo nao deixou puxar essa peca")
				Z.drop()
				return
			end
		elseif g.stage == "hold" and not g.held and g.t > 0.25 then
			local res, far = Z.ray(hrp, part)
			local aim = (res and res.Position or far) - hrp.Position
			g.a0 = g.ang
			g.rem = (atan2(aim.Z, aim.X) - g.ang) % (2 * math.pi)
			if g.rem < math.pi then g.rem = g.rem + 2 * math.pi end
			g.windT = clamp(g.rem / 11, 0.35, 0.75)
			g.stage, g.t = "wind", 0
			playSound("rbxasset://sounds/swordslash.wav", 0.3, 0.7)
		elseif g.stage == "wind" and wf >= 1 then
			Z.throw(g, hrp)
		end
	elseif g.t > 0.6 then
		Z.drop()
		return
	end

	for _, w in ipairs(g.beams) do
		local amp = g.stage == "shoot" and 2.4 or exp(-4 * g.t) * sin(g.t * 30) * 1.4
		w.b.CurveSize0, w.b.CurveSize1 = amp * w.sd, -amp * w.sd
	end

	local d = part.Position - hrp.Position
	local cy = select(2, hrp.CFrame:ToEulerAnglesYXZ())
	if g.stage == "throw" then
		g.yaw = g.faceYaw or cy
	else
		g.yaw = atan2(-d.X, -d.Z)
	end
	local diff = ((g.yaw or cy) - cy + math.pi) % (2 * math.pi) - math.pi
	hrp.CFrame = CFrame.new(hrp.Position) * CFrame.Angles(0, cy + diff * math.min(1, dt * 22), 0)

	local J = Rig.J
	local now = os.clock()
	local moving = hum.MoveDirection.Magnitude > 0.1
	local air = hum.FloorMaterial == Enum.Material.Air
	local step = sin(g.ang * 2)
	local whip = g.stage == "throw" and sm01(g.t / 0.16) or 0
	local out = g.stage == "throw" and 1 - sm01((g.t - 0.34) / 0.26) or 1
	local pitch, roll, wx, wy, crouch = 0, 0, 0, 0, 0
	local legs = { [1] = { h = V3(0, 0, 0), k = 0, a = 0 }, [-1] = { h = V3(0, 0, 0), k = 0, a = 0 } }

	if g.stage == "shoot" then
		local f = clamp(g.t / 0.16, 0, 1)
		pitch = -0.4 * sin(f * math.pi)
		wy = 34 * (1 - f) - 14 * f
		wx = -10
		crouch = 0.35 * sin(f * math.pi)
		legs[1] = { h = V3(38, 0, 10), k = -42, a = 6 }
		legs[-1] = { h = V3(-24, 0, -12), k = -22, a = -14 }
	elseif g.stage == "reel" then
		local tug = sin(g.t * 9)
		local hard = math.max(tug, 0)
		pitch = 0.3 + 0.28 * hard
		roll = sin(g.t * 4.5) * 0.14
		wy = tug * 28
		wx = 6 + 12 * hard
		crouch = 0.45 + 0.3 * hard
		legs[1] = { h = V3(42 + 10 * hard, 0, 14), k = -34 - 20 * hard, a = 10 }
		legs[-1] = { h = V3(-18 + 8 * hard, 0, -16), k = -55 - 15 * hard, a = -18 }
	elseif g.stage == "hold" or g.stage == "wind" then
		local power = g.stage == "wind" and 1 + sm01(g.t / g.windT) or sm01(g.t / 0.8)
		pitch = 0.2 + 0.2 * power + sin(g.ang * 2) * 0.07
		roll = sin(g.ang) * 0.2 * power
		wy = sin(g.ang * 2 + 0.8) * 9
		wx = 6 * power + cos(g.ang * 2) * 4
		crouch = 0.25 + 0.3 * power + math.abs(step) * 0.18
		for _, sd in ipairs({ 1, -1 }) do
			local lift = math.max(step * sd, 0)
			legs[sd] = {
				h = V3(8 + lift * 42 - (1 - lift) * 10 * power, 0, sd * (16 + 8 * power)),
				k = -28 - lift * 62,
				a = -6 - lift * 18,
			}
		end
	else
		pitch = 0.4 - 1.05 * whip
		roll = -0.22 * sin(whip * math.pi)
		wy = 40 * (1 - whip) - 22 * sin(whip * math.pi)
		wx = 14 - 40 * whip
		crouch = 0.2 + 0.5 * whip
		legs[1] = { h = V3(58 * whip, 0, 10), k = -20 - 55 * whip, a = 4 }
		legs[-1] = { h = V3(-42 * whip, 0, -14), k = -15 - 20 * whip, a = -30 }
	end

	if air then
		crouch = 0
		for _, sd in ipairs({ 1, -1 }) do
			legs[sd].h = legs[sd].h + V3(sin(now * 8 + sd) * 10, 0, 0)
			legs[sd].k = legs[sd].k - 18
		end
	end

	local h = math.min(dt, 1 / 30)
	local function spring(key, goal, stiff, damp)
		local st = g.sp[key]
		if not st then
			st = { x = goal * 0, v = goal * 0 }
			g.sp[key] = st
		end
		st.v = st.v + ((goal - st.x) * stiff - st.v * damp) * h
		st.x = st.x + st.v * h
		return st.x
	end
	g.sp = g.sp or {}
	pitch = spring("p", pitch, 170, 15)
	roll = spring("r", roll, 130, 12)
	wx = spring("wx", wx, 150, 14)
	wy = spring("wy", wy, 150, 13)
	crouch = spring("c", crouch, 160, 16)

	local k = g.w * out
	local legK = (moving and not air) and 0 or k
	g.legK = (g.legK or 0) + (legK - (g.legK or 0)) * math.min(1, dt * 8)
	if moving and not air then crouch = crouch * 0.3 end

	local function set(j, target, alpha)
		if j then j.Transform = j.Transform:Lerp(target, clamp(alpha, 0, 1)) end
	end
	set(J.root, J.root.Transform * jointRot(J.root, CFrame.new(0, -crouch, 0) * CFrame.Angles(0, 0, roll) * CFrame.Angles(pitch, 0, 0)), k)
	if J.waist then set(J.waist, jointRot(J.waist, angs(wx, wy, roll * 14)), k) end
	if J.neck then set(J.neck, jointRot(J.neck, angs(-deg(pitch) * 0.55 - wx * 0.4, -wy * 0.6, -roll * 20)), k) end

	for sd, info in pairs({
		[1] = { hip = J.rhip, kn = J.rkn, an = J.ran },
		[-1] = { hip = J.lhip, kn = J.lkn, an = J.lan },
	}) do
		local l = legs[sd]
		local id = tostring(sd)
		local hip = spring("lh" .. id, l.h, 150, 15)
		local kn = spring("lk" .. id, l.k, 140, 14)
		local an = spring("la" .. id, l.a, 120, 13)
		local scale = Rig.isR15 and 1 or 0.65
		if info.hip then set(info.hip, jointRot(info.hip, angs(hip.X * scale, hip.Y, hip.Z)), g.legK) end
		if info.kn then set(info.kn, jointRot(info.kn, angs(kn, 0, 0)), g.legK) end
		if info.an then set(info.an, jointRot(info.an, angs(an, 0, 0)), g.legK) end
	end

	for sd, info in pairs({
		[1] = { chain = Rig.armR, el = J.rel },
		[-1] = { chain = Rig.armL, el = J.lel },
	}) do
		local arm = info.chain
		local p0n = predCF(Rig, arm.sh.Part0)
		local sh = (p0n * arm.sh.C0).Position
		local dir = part.Position - sh
		if g.stage == "throw" then
			local fwd = hrp.CFrame.LookVector
			local side = hrp.CFrame.RightVector * (sd * 0.35 - whip * 0.5)
			dir = V3(0, 1, 0):Lerp(fwd - V3(0, 0.95, 0), whip) + side
		end
		if dir.Magnitude > 0.1 then
			local pull = 0.95
			if g.stage == "reel" then
				pull = 0.68 + sin(g.t * 9 + (sd == 1 and 0 or math.pi)) * 0.3
			elseif g.stage == "hold" then
				pull = 0.92 + sin(g.ang * 2 + sd) * 0.07
			end
			local B, eb = solveArm(arm, p0n, sh + dir.Unit * arm.reach * pull, sd, p0n.RightVector, p0n.UpVector, -p0n.LookVector)
			if B then
				set(arm.sh, B, k)
				if arm.elbow and eb then set(arm.elbow, eb, k) end
			end
		end
	end
end

Z.pbtn = makeAbilityButton({
	name = "Puxar",
	label = "PUXAR",
	key = "T",
	x = 37,
	y = -18,
	onDown = function() safeCall(Z.togglePull) end,
})
Z.pbtn.st.Text = "DESLIGADO"
Instance.new("UIScale", Z.pbtn.face.Parent).Scale = 0.6

Z.togglePull = function()
	Z.drop()
	if Sw.on then releaseWeb(true) end
	Z.pullOn = not Z.pullOn
	Z.paint(Z.pbtn, Z.pullOn)
	if Z.pullOn and Z.on then
		Z.on = false
		Z.paint(Z.btn, false)
	end
end

Z.aim = function()
	local ch, hum, hrp = charParts()
	Z.dot.Visible = (Z.on or Z.pullOn) and ch ~= nil and not Cl.isOn()
	if not Z.dot.Visible then return end
	local ok
	if Z.pullOn then
		ok = Z.g ~= nil or Z.grabTarget(hrp) ~= nil
	else
		ok = Z.target(hrp) ~= nil
	end
	Z.dot.BackgroundTransparency = ok and 0 or 0.6
	Z.dotEdge.Transparency = ok and 0.6 or 0.85
end

Z.cam = { y = 0, base = 0, set = false }

Z.camStep = function(dt)
	local C = Z.cam
	local ch, hum = charParts()
	if not hum then
		C.y, C.set = 0, false
		return
	end
	local want = 0
	if (Z.on or Z.pullOn or Z.g) and not Cl.isOn() then want = Config.AimCamUp end
	if want == 0 and not C.set then return end
	if not C.set then C.base = hum.CameraOffset.Y end
	C.y = C.y + (want - C.y) * math.min(1, dt * Config.AimCamRate)
	if want == 0 and C.y < 0.02 then C.y = 0 end
	local o = hum.CameraOffset
	hum.CameraOffset = V3(o.X, C.base + C.y, o.Z)
	C.set = C.y ~= 0
end

do
	local Sn = { on = false, level = 0, shown = 0, threat = nil, pos = nil, scanT = 0, dodgeT = 0 }
	Z.sn = Sn
	local RED = Color3.fromRGB(230, 36, 41)
	local WHITE = Color3.fromRGB(255, 255, 255)

	local function mk(class, props)
		local o = Instance.new(class)
		for k, v in pairs(props) do
			if k ~= "Parent" then o[k] = v end
		end
		o.Parent = props.Parent
		return o
	end

	-- tela própria para a vinheta: ignora a área segura e a barra do topo
	local full = mk("ScreenGui", { Name = "SpiderVignette_JXz", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = -1 })
	pcall(function()
		full.ScreenInsets = Enum.ScreenInsets.None
		full.ClipToDeviceSafeArea = false
		full.SafeAreaCompatibility = Enum.SafeAreaCompatibility.None
	end)
	full.Parent = getGuiParent()
	Sn.full = full

	local edges = {}
	for _, d in ipairs({
		{ UDim2.fromScale(0, 0), UDim2.new(1, 0, 0, 14), Vector2.new(0, 0) },
		{ UDim2.fromScale(0, 1), UDim2.new(1, 0, 0, 14), Vector2.new(0, 1) },
		{ UDim2.fromScale(0, 0), UDim2.new(0, 14, 1, 0), Vector2.new(0, 0) },
		{ UDim2.fromScale(1, 0), UDim2.new(0, 14, 1, 0), Vector2.new(1, 0) },
	}) do
		edges[#edges + 1] = mk("Frame", { Position = d[1], Size = d[2], AnchorPoint = d[3], BackgroundColor3 = RED, BackgroundTransparency = 1, BorderSizePixel = 0, Parent = full })
	end

	local arrow = mk("TextLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(40, 40), BackgroundTransparency = 1, Text = "▲", TextColor3 = RED, TextSize = 34, Font = Enum.Font.Bangers, Visible = false, Parent = gui })

	local board = mk("BillboardGui", { Size = UDim2.fromScale(5, 5), StudsOffsetWorldSpace = V3(0, 0.3, 0), AlwaysOnTop = true, Enabled = false, ResetOnSpawn = false, Parent = getGuiParent() })
	Sn.board = board
	-- linhas onduladas: camada preta (contorno) por baixo da camada colorida
	local SEG = 12
	local rays = {}
	local function piece(z, color)
		local f = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0, BackgroundColor3 = color, ZIndex = z, Parent = board })
		mk("UICorner", { CornerRadius = UDim.new(1, 0), Parent = f })
		return f
	end
	for i = 1, 7 do
		rays[i] = {}
		for j = 1, SEG do
			rays[i][j] = { back = piece(1, Color3.new(0, 0, 0)), front = piece(2, WHITE) }
		end
	end
	local popT = -10

	local function drawRays(lv, now)
		local x = clamp((now - popT) / 0.22, 0, 1) - 1
		local pop = 1 + 2.7 * x * x * x + 1.7 * x * x -- Back Out
		local size = board.AbsoluteSize.X
		local thick = math.max(2, size * (0.014 + 0.008 * lv))
		local edge = math.max(2, size * 0.008)
		local color = lv > 0.7 and RED or WHITE
		local flow = now * (10 + 8 * lv) -- a onda corre para fora da cabeça
		for i, ray in ipairs(rays) do
			local a = math.pi + (i - 1) * math.pi / 6
			local dx, dy = cos(a), sin(a)
			local r0 = 0.22 * pop
			local len = (0.17 + 0.07 * lv + (i % 2) * 0.04) * pop
			local function point(t)
				local r = r0 + len * t
				local w = sin(t * math.pi * 3 - flow + i * 1.7) * 0.022 * (0.4 + 0.6 * t)
				return 0.5 + dx * r - dy * w, 0.5 + dy * r + dx * w
			end
			local px, py = point(0)
			for j, p in ipairs(ray) do
				local qx, qy = point(j / SEG)
				local vx, vy = qx - px, qy - py
				local d = math.sqrt(vx * vx + vy * vy)
				local th = thick * (0.45 + 0.55 * sin(math.pi * (j - 0.5) / SEG)) -- pontas afinadas
				local pos, rot = UDim2.fromScale((px + qx) / 2, (py + qy) / 2), deg(atan2(vy, vx))
				p.front.Position, p.front.Rotation = pos, rot
				p.front.Size = UDim2.new(d, th, 0, th)
				p.front.BackgroundColor3 = color
				p.back.Position, p.back.Rotation = pos, rot
				p.back.Size = UDim2.new(d, th + edge * 2, 0, th + edge * 2)
				px, py = qx, qy
			end
		end
	end

	local tag = mk("TextLabel", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.16), Size = UDim2.fromOffset(280, 24), BackgroundTransparency = 1, TextColor3 = WHITE, TextStrokeTransparency = 0, Font = Enum.Font.Bangers, TextSize = 16, Visible = false, Parent = gui })

	local high = mk("Highlight", { FillTransparency = 1, OutlineColor = RED, Enabled = false, Parent = newFolder() })

	local dodgeBtn = mk("TextButton", { Name = "Esquivar", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.72), Size = UDim2.fromOffset(130, 46), BackgroundColor3 = UI.Base, Text = "ESQUIVAR", TextColor3 = WHITE, Font = Enum.Font.Bangers, TextSize = 15, Visible = false, Parent = gui })
	round(dodgeBtn, 14)
	stroke(dodgeBtn, RED, 2, 0)

	local function clearFx()
		for _, e in ipairs(edges) do e.BackgroundTransparency = 1 end
		arrow.Visible, board.Enabled, high.Enabled, dodgeBtn.Visible = false, false, false, false
		tag.Visible, Sn.was, Sn.label, Sn.auto = false, false, nil, false
		high.Adornee = nil
		Sn.level, Sn.shown, Sn.threat, Sn.pos = 0, 0, nil, nil
	end

	local function set(list)
		local t = {}
		for _, w in ipairs(list) do t[w] = true end
		return t
	end
	local KILLER, WEAPON = set(Config.SenseKillerWords), set(Config.SenseWeaponWords)
	local function has(name, words)
		for w in name:gsub("(%l)(%u)", "%1 %2"):lower():gmatch("%a+") do
			if words[w] or words[(w:gsub("s$", ""))] then return true end
		end
		return false
	end

	local hums = {}
	local function addHum(o)
		if o:IsA("Humanoid") then hums[o] = true end
	end
	for _, o in ipairs(Workspace:GetDescendants()) do addHum(o) end
	track(Workspace.DescendantAdded:Connect(addHum))

	-- só conta o que está visível: arma na mão ou time de assassino
	local function isKiller(pl, c)
		if pl.Team and pl.Team ~= player.Team and has(pl.Team.Name, KILLER) then return true end
		local tool = c:FindFirstChildOfClass("Tool")
		return tool ~= nil and has(tool.Name, WEAPON)
	end

	local function rateKiller(r, hrp)
		local rel = hrp.Position - r.Position
		local dist = rel.Magnitude
		if dist > Config.SenseKillerRadius then return 0 end
		if dist <= Config.SenseDanger then return 1 end
		local k = 0.3 + 0.35 * (1 - (dist - Config.SenseDanger) / (Config.SenseKillerRadius - Config.SenseDanger))
		if r.AssemblyLinearVelocity:Dot(rel.Unit) > 10 then k = k + 0.2 end
		return k
	end

	local function rate(pos, vel, hrp)
		local rel = hrp.Position - pos
		local dist = rel.Magnitude
		if dist < 0.5 or dist > Config.SenseRadius then return 0 end
		local rv = vel - hrp.AssemblyLinearVelocity
		local closing = rv:Dot(rel.Unit)
		local behind = hrp.CFrame.LookVector:Dot(-rel.Unit) < -0.3
		if closing < (behind and Config.SenseMinSpeed * 0.5 or Config.SenseMinSpeed) then return 0 end
		local tca = clamp(rel:Dot(rv) / math.max(rv:Dot(rv), 1), 0, 3)
		if (rel - rv * tca).Magnitude > 8 or tca > Config.SenseTime then
			if not (behind and dist < 16) then return 0 end
			return 0.45
		end
		return clamp(1.15 - tca / Config.SenseTime, 0.2, 1)
	end

	local function scan(ch, hrp)
		local best, obj, src, auto, label = 0, nil, nil, false, nil
		local function consider(k, o, r, a, l)
			if k > best then best, obj, src, auto, label = k, o, r, a, l end
		end
		for _, pl in ipairs(Players:GetPlayers()) do
			local c = pl ~= player and pl.Character
			local r = c and c:FindFirstChild("HumanoidRootPart")
			local h = c and c:FindFirstChildOfClass("Humanoid")
			if r and h and h.Health > 0 then
				if isKiller(pl, c) then
					consider(rateKiller(r, hrp), c, r, true, pl.DisplayName)
				else
					consider(rate(r.Position, r.AssemblyLinearVelocity, hrp), c, r, false, nil)
				end
			end
		end
		for h in pairs(hums) do
			local m = h.Parent
			if not (m and h:IsDescendantOf(Workspace)) then
				if not m then hums[h] = nil end
			elseif m ~= ch and not m:GetAttribute("SpiderGhost") and h.Health > 0 and not Players:GetPlayerFromCharacter(m) then
				if has(m.Name, KILLER) or (m.Parent ~= Workspace and has(m.Parent.Name, KILLER)) then
					local r = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
					if r then consider(rateKiller(r, hrp), m, r, true, m.Name) end
				end
			end
		end
		local op = OverlapParams.new()
		op.FilterType = Enum.RaycastFilterType.Exclude
		op.FilterDescendantsInstances = { ch, Z.g and Z.g.part or nil }
		op.MaxParts = 120
		for _, p in ipairs(Workspace:GetPartBoundsInRadius(hrp.Position, Config.SenseRadius, op)) do
			local v = p.AssemblyLinearVelocity
			if not p.Anchored and v.Magnitude > Config.SenseMinSpeed then
				local m = p:FindFirstAncestorWhichIsA("Model")
				if not (m and m:FindFirstChildOfClass("Humanoid")) then
					local k = rate(p.Position, v, hrp)
					consider(k, p, p, true, nil)
				end
			end
		end
		local vy = hrp.AssemblyLinearVelocity.Y
		if vy < -75 and not Sw.on then
			local hit = Workspace:Raycast(hrp.Position, V3(0, vy * 0.7, 0), raycastParams())
			if hit then consider(0.7, nil, nil, false, nil) end
		end
		Sn.level, Sn.threat, Sn.src, Sn.auto, Sn.label = best, obj, src, auto, label
	end

	local cc
	local slowT, fovAdd = -10, 0

	-- clones com Humanoid e colisão forçada desligada (mesmo método do TheHand)
	local ghostParts = {}
	track(RunService.Stepped:Connect(function()
		for part in pairs(ghostParts) do
			if not part.Parent then
				ghostParts[part] = nil
			elseif part.CanCollide then
				part.CanCollide = false -- o Humanoid religa sozinho
			end
		end
	end))

	local function ghost(ch, color)
		local old = ch.Archivable
		ch.Archivable = true
		local model = ch:Clone()
		ch.Archivable = old
		if not model then return end
		model.Name = "SpiderClone"
		model:SetAttribute("SpiderGhost", true) -- o sensor ignora

		for _, o in ipairs(model:GetDescendants()) do
			if o:IsA("LuaSourceContainer") or o:IsA("Tool") or o:IsA("Sound") or o:IsA("BillboardGui")
				or o:IsA("ParticleEmitter") or o:IsA("Trail") or o:IsA("Beam") or o:IsA("Highlight") then
				o:Destroy()
			end
		end

		local hum = model:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
			hum.BreakJointsOnDeath = false
			hum.RequiresNeck = false
			hum.AutoRotate = false
			hum.PlatformStand = true
		end

		local fade = {}
		for _, o in ipairs(model:GetDescendants()) do
			if o:IsA("BasePart") then
				o.Anchored, o.CanCollide, o.CanTouch, o.CanQuery, o.CastShadow = true, false, false, false, false
				o.Massless = true
				ghostParts[o] = true
				if o.Transparency < 1 then
					o.Transparency = math.max(o.Transparency, 0.35)
					fade[#fade + 1] = o
				end
			elseif o:IsA("Decal") then
				fade[#fade + 1] = o
			end
		end

		local hl = mk("Highlight", { FillColor = color, OutlineColor = color, FillTransparency = 0.35, OutlineTransparency = 0, DepthMode = Enum.HighlightDepthMode.Occluded, Parent = model })
		model.Parent = newFolder()

		local info = TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		for _, o in ipairs(fade) do
			TweenService:Create(o, info, { Transparency = 1 }):Play()
		end
		TweenService:Create(hl, info, { FillTransparency = 1, OutlineTransparency = 1 }):Play()
		Debris:AddItem(model, 0.5)
	end

	local function dodgeFx(ch)
		slowT = os.clock()
		if not (cc and cc.Parent) then
			cc = mk("ColorCorrectionEffect", { Name = "SpiderSlow_JXz", Parent = game:GetService("Lighting") })
			Sn.cc = cc
		end
		for i = 0, 3 do
			task.delay(i * 0.06, function()
				if ch.Parent then ghost(ch, i % 2 == 0 and RED or UI.Blue) end
			end)
		end
	end

	local function slowStep()
		local k = clamp(1 - (os.clock() - slowT) / 0.4, 0, 1)
		if cc then
			cc.Saturation, cc.Contrast = -0.75 * k, 0.2 * k
		end
		local want = -10 * sin(k * math.pi)
		local cam = Workspace.CurrentCamera
		if cam and want ~= fovAdd then
			cam.FieldOfView = cam.FieldOfView + (want - fovAdd)
			fovAdd = want
		end
	end

	local function safeDir(hrp, away, angles)
		local params = raycastParams()
		for _, ang in ipairs(angles or { 40, -40, 0, 90, -90, 135, -135 }) do
			local d = CFrame.Angles(0, math.rad(ang), 0):VectorToWorldSpace(away)
			if not Workspace:Raycast(hrp.Position, d * 16, params)
				and Workspace:Raycast(hrp.Position + d * 16, V3(0, -40, 0), params) then
				return d
			end
		end
		return away
	end

	-- projéteis: mede o movimento real (vale para peça ancorada movida por CFrame/Tween)
	local hot, cold = {}, {} -- hot = todo frame; cold = paradas, revisadas a cada 0,1s
	local queryT = 0

	track(Workspace.DescendantAdded:Connect(function(o)
		if (Sn.on or Sn.blocked) and o:IsA("BasePart") then
			hot[o] = { pos = o.Position, t = os.clock(), moved = os.clock() }
		end
	end))

	local function ignored(p, ch)
		if p:IsDescendantOf(ch) or (Sw.folder and p:IsDescendantOf(Sw.folder)) then return true end
		if Workspace.CurrentCamera and p:IsDescendantOf(Workspace.CurrentCamera) then return true end
		if Z.g and p == Z.g.part then return true end
		local m = p:FindFirstAncestorWhichIsA("Model")
		while m and m ~= Workspace do
			if m:FindFirstChildOfClass("Humanoid") then return true end
			m = m.Parent
		end
		return false
	end

	local function impact(p, v, hrp)
		local g = p.Anchored and V3(0, 0, 0) or V3(0, -Workspace.Gravity, 0) -- arco de arremesso
		local reach = 4.5 + math.min(p.Size.Magnitude / 2, 4)
		local mine = hrp.AssemblyLinearVelocity
		for t = 0, Config.SenseProjTime, 0.04 do
			local at = p.Position + v * t + g * (0.5 * t * t)
			if (at - (hrp.Position + mine * t)).Magnitude < reach then return t end
		end
		return nil
	end

	local function projStep(ch, hrp)
		local now = os.clock()
		if now >= queryT then
			queryT = now + 0.1
			local op = OverlapParams.new()
			op.FilterType = Enum.RaycastFilterType.Exclude
			op.FilterDescendantsInstances = { ch }
			local near = {}
			for _, p in ipairs(Workspace:GetPartBoundsInRadius(hrp.Position, Config.SenseRadius, op)) do
				if not hot[p] then
					local old = cold[p]
					if old and (p.Position - old).Magnitude > 0.5 or p.AssemblyLinearVelocity.Magnitude > Config.SenseProjSpeed then
						hot[p] = { pos = old or p.Position, t = now - 0.1, moved = now }
					else
						near[p] = p.Position
					end
				end
			end
			cold = near
		end

		local bestT, part, vel = nil, nil, nil
		for p, d in pairs(hot) do
			local dt = now - d.t
			if not p:IsDescendantOf(Workspace) or now - d.moved > 1.5 then
				hot[p] = nil
			elseif dt > 0.008 then
				local v = (p.Position - d.pos) / dt
				local asm = p.AssemblyLinearVelocity
				if asm.Magnitude > Config.SenseProjSpeed then v = asm end
				d.pos, d.t = p.Position, now
				local spd = v.Magnitude
				if spd > 1 then d.moved = now end
				if spd > Config.SenseProjSpeed and spd < 2000
					and (p.Position - hrp.Position).Magnitude < Config.SenseRadius and not ignored(p, ch) then
					local t = impact(p, v, hrp)
					if t and (not bestT or t < bestT) then bestT, part, vel = t, p, v end
				end
			end
		end

		if part then
			Sn.level, Sn.threat, Sn.src, Sn.auto, Sn.label = 1, part, part, true, nil
			Sn.projVel, Sn.projT = vel, now
		end
	end

	Sn.dodge = function()
		local ch, hum, hrp = charParts()
		if not ch or hum.Sit or os.clock() - Sn.dodgeT < Config.DodgeCooldown then return end
		Sn.dodgeT = os.clock()
		Z.drop()
		if Cl.isOn() then Cl.set(false) end
		if Sw.on then releaseWeb(true) end
		if Z.gl.on then Z.gl.stop("air") end
		local from = Sn.pos or (hrp.Position + hrp.CFrame.LookVector * 5)
		local d = hrp.Position - from
		d = V3(d.X, 0, d.Z)
		d = d.Magnitude > 0.5 and d.Unit or -hrp.CFrame.LookVector
		local angles
		if Sn.projVel and os.clock() - (Sn.projT or 0) < 0.25 then
			-- projétil: sai de lado, para fora da trajetória
			local side = V3(-Sn.projVel.Z, 0, Sn.projVel.X)
			if side.Magnitude > 0.5 then
				side = side.Unit
				if side:Dot(d) < 0 then side = -side end
				d, angles = side, { 0, 180, 40, -40, 140, -140 }
			end
		end
		local out = safeDir(hrp, d, angles) * Config.DodgeSpeed + V3(0, Config.DodgeUp, 0)
		hum:ChangeState(Enum.HumanoidStateType.Jumping)
		if engage() then
			P.kind = 2
			P.flip, P.flipT = 0, 0
			P.air0 = os.clock()
			P.fall = 0
			setPhase("flip")
		end
		hrp.AssemblyLinearVelocity = out
		playSound("rbxasset://sounds/swordslash.wav", 0.5, 1.4)
		dodgeFx(ch)
	end
	track(dodgeBtn.Activated:Connect(function() safeCall(Sn.dodge) end))

	Sn.neck = function()
		if not Sn.on or Sn.shown < 0.2 or P.engaged or Z.g or Cl.isOn() or not Sn.pos then return end
		local ch, _, hrp = charParts()
		if not ch then return end
		if not Rig or Rig.ch ~= ch then Rig = buildRig(ch) end
		local j = Rig and Rig.J.neck
		if not j then return end
		local lc = hrp.CFrame:PointToObjectSpace(Sn.pos)
		local yaw = clamp(atan2(-lc.X, -lc.Z), -1.3, 1.3)
		j.Transform = j.Transform:Lerp(jointRot(j, CFrame.Angles(0, yaw, 0)), clamp(Sn.shown * 1.4, 0, 1))
	end

	Sn.guard = function(dt)
		local ch, hum, hrp = charParts()
		if not ch or not hum or hum.Health <= 0 then
			Sn.level, Sn.threat, Sn.src, Sn.auto, Sn.pos = 0, nil, nil, false, nil
			return
		end
		if Z.tk then safeCall(function() Z.tk.fall(dt) end) end
		Sn.scanT = Sn.scanT - dt
		if Sn.scanT <= 0 then
			Sn.scanT = 0.08
			scan(ch, hrp)
		end
		projStep(ch, hrp)
		Sn.pos = Sn.src and Sn.src.Parent and Sn.src.Position or nil
		if Config.SenseAuto and Sn.auto and Sn.level > 0.7 and Sn.threat and Z.tk then
			safeCall(function() Z.tk.guard(Sn.threat, Sn.src, Sn.projVel) end)
		end
	end

	Sn.step = function(dt)
		slowStep()
		-- sentido aranha é só do Homem-Aranha normal: bloqueado na variante Venom
		local venom = Z.venom ~= nil and Z.venom.on == true
		if venom ~= (Sn.blocked == true) then
			Sn.blocked = venom
			local slot = Sn.btn.face.Parent
			if venom then
				Sn.wasOn, Sn.wasVisible = Sn.on, slot.Visible
				if Sn.on then Sn.toggle() end
				slot.Visible = false
			else
				slot.Visible = Sn.wasVisible
				if Sn.wasOn and not Sn.on then Sn.toggle() end
				Sn.level, Sn.threat, Sn.src, Sn.auto, Sn.pos = 0, nil, nil, false, nil
			end
		end
		if venom then
			Sn.guard(dt)
			return
		end
		if not Sn.on then return end
		local ch, hum, hrp = charParts()
		if not ch then clearFx() return end
		Sn.scanT = Sn.scanT - dt
		if Sn.scanT <= 0 then
			Sn.scanT = 0.08
			scan(ch, hrp)
		end
		projStep(ch, hrp)
		Sn.pos = Sn.src and Sn.src.Parent and Sn.src.Position or nil
		local goal = Sn.level
		Sn.shown = Sn.shown + (goal - Sn.shown) * math.min(1, dt * (goal > Sn.shown and 16 or 4))
		local lv, now = Sn.shown, os.clock()
		local active = lv > 0.08

		local pulse = 0.6 + 0.4 * math.abs(sin(now * (5 + lv * 9)))
		for _, e in ipairs(edges) do
			e.BackgroundTransparency = active and 1 - lv * pulse * 0.7 or 1
		end

		local head = ch:FindFirstChild("Head")
		board.Adornee = head
		board.Enabled = active and head ~= nil
		if not active then
			Sn.was = false
		else
			if not Sn.was then Sn.was, popT = true, now end
			if board.Enabled then drawRays(lv, now) end
		end

		tag.Visible = active and Sn.label ~= nil and Sn.pos ~= nil
		if tag.Visible then
			tag.Text = "⚠ " .. Sn.label .. "  " .. math.floor((Sn.pos - hrp.Position).Magnitude) .. "m"
		end

		local cam = Workspace.CurrentCamera
		arrow.Visible = active and Sn.pos ~= nil and cam ~= nil
		if arrow.Visible then
			local lc = cam.CFrame:PointToObjectSpace(Sn.pos)
			local a = atan2(lc.X, -lc.Z)
			local rad2 = math.min(cam.ViewportSize.X, cam.ViewportSize.Y) * (0.3 + 0.015 * sin(now * 18))
			arrow.Position = UDim2.new(0.5, sin(a) * rad2, 0.5, -cos(a) * rad2)
			arrow.Rotation = deg(a)
		end

		if not high.Parent then
			high = mk("Highlight", { FillTransparency = 1, OutlineColor = RED, Parent = newFolder() })
		end
		high.Adornee = active and Sn.threat or nil
		high.Enabled = active and Sn.threat ~= nil
		dodgeBtn.Visible = lv > 0.25
		if Config.SenseAuto and Sn.auto and Sn.level > 0.7 and Sn.threat then safeCall(Sn.dodge) end
	end

	local btn = makeAbilityButton({
		name = "Sensor",
		label = "SENSOR",
		key = "G",
		x = -22,
		y = 42,
		onDown = function() safeCall(Sn.toggle) end,
	})
	btn.st.Text = "DESLIGADO"
	Instance.new("UIScale", btn.face.Parent).Scale = 0.6

	Sn.btn = btn
	Sn.toggle = function()
		if not Sn.on and Z.venom and Z.venom.on then return end
		Sn.on = not Sn.on
		Z.paint(btn, Sn.on)
		if not Sn.on then clearFx() end
	end
end

-- ===== MÁSCARA: animação de vestir / tirar =====
do
	local M = { id = 107734727305197, key = Enum.KeyCode.M, dur = 1.5, t = 0, dir = 0, part = nil, hair = {} }
	Z.mask = M
	local btn

	local function load()
		local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. M.id) end)
		local asset = ok and objs and objs[1]
		if not asset then return nil end
		local h = asset:IsA("BasePart") and asset or asset:FindFirstChild("Handle", true)
		if not h then return nil end
		for _, o in ipairs(h:GetDescendants()) do
			if o:IsA("LuaSourceContainer") or o:IsA("JointInstance") or o:IsA("WeldConstraint") then o:Destroy() end
		end
		h.Name = "SpiderMask"
		h.Anchored, h.CanCollide, h.CanTouch, h.CanQuery, h.Massless = true, false, false, false, true
		return h
	end

	-- posição final na cabeça, usando o attachment do acessório
	local function fit(head, h)
		local a = h:FindFirstChildWhichIsA("Attachment")
		local b = a and head:FindFirstChild(a.Name)
		if a and b then return b.CFrame, a.CFrame end
		return CFrame.new(), CFrame.new()
	end

	local HEAD_ATT = { "HairAttachment", "HatAttachment", "FaceFrontAttachment", "FaceCenterAttachment" }
	local HEAD_TYPE = { Hair = true, Hat = true, Face = true, Eyebrow = true, Eyelash = true }

	local function onHead(acc, head)
		if HEAD_TYPE[acc.AccessoryType.Name] then return true end
		local h = acc:FindFirstChild("Handle")
		if not h then return false end
		for _, n in ipairs(HEAD_ATT) do
			if h:FindFirstChild(n) then return true end
		end
		for _, w in ipairs(h:GetChildren()) do
			if w:IsA("JointInstance") and (w.Part0 == head or w.Part1 == head) then return true end
		end
		return false
	end

	local function hideHead(ch) -- repetido todo frame: o jogo pode devolver a transparência
		local head = ch:FindFirstChild("Head")
		for _, acc in ipairs(ch:GetChildren()) do
			if acc:IsA("Accessory") and onHead(acc, head) then
				for _, o in ipairs(acc:GetDescendants()) do
					if o:IsA("BasePart") or o:IsA("Decal") then
						if M.hair[o] == nil then M.hair[o] = o.Transparency end
						o.Transparency = 1
					end
				end
			end
		end
	end

	local function showHead()
		M.worn = false
		for o, tr in pairs(M.hair) do o.Transparency = tr end
		M.hair = {}
	end

	M.destroy = function()
		if M.part then M.part:Destroy() end
		M.part, M.dir, M.t, M.on = nil, 0, 0, false
		showHead()
		if btn then Z.paint(btn, false) btn.st.Text = "DESLIGADO" end
	end

	M.toggle = function()
		local ch, hum = charParts()
		if not M.enabled or not ch or M.dir ~= 0 then return end
		if P.engaged or Z.g or Cl.isOn() or hum.Sit then
			dbg("Pouse no chão para mexer na máscara")
			return
		end
		if not M.on then
			local h = load()
			if not h then dbg("não consegui carregar a máscara") return end
			h.Transparency = 1
			h.Parent = ch
			M.part, M.t, M.dir = h, 0, 1
		else
			local weld = M.part and M.part:FindFirstChild("MaskWeld")
			if weld then weld:Destroy() M.part.Anchored = true end
			showHead()
			M.t, M.dir = M.dur, -1
		end
		M.on = not M.on
		Z.paint(btn, M.on)
		btn.st.Text = M.on and "VESTIDA" or "DESLIGADO"
		playSound("rbxasset://sounds/swordslash.wav", 0.25, 0.7)
	end

	-- tempo, afastamento da cabeça, altura (em cabeças), distância à frente, inclinação do pescoço
	local KEYS = {
		{ 0.00, 0.15, -1.30, 0.90, 0 },
		{ 0.30, 0.10, -1.20, 1.00, -18 }, -- segura no peito
		{ 0.70, 0.20, 0.85, 0.35, 5 }, -- ergue acima da cabeça
		{ 1.10, 0.20, 0.00, 0.35, -15 }, -- puxa pelo rosto
		{ 1.30, 0.12, -0.40, 0.45, 8 }, -- ajeita
		{ 1.50, 0.15, -1.30, 0.90, 0 },
	}

	M.step = function(dt)
		if M.dir == 0 then
			local c = M.worn and charParts()
			if c then hideHead(c) end
			return
		end
		local ch = charParts()
		local head = ch and ch:FindFirstChild("Head")
		local h = M.part
		if not (head and h and h.Parent) then M.destroy() return end
		M.t = clamp(M.t + dt * M.dir, 0, M.dur)
		local t = M.t

		local a, b = KEYS[1], KEYS[2]
		for i = 2, #KEYS do
			a, b = KEYS[i - 1], KEYS[i]
			if t <= b[1] then break end
		end
		local k = clamp((t - a[1]) / (b[1] - a[1]), 0, 1)
		k = k * k * (3 - 2 * k) -- suaviza entrada e saída
		local function v(n) return a[n] + (b[n] - a[n]) * k end
		local w = clamp(math.min(t / 0.15, (M.dur - t) / 0.2), 0, 1)

		if not Rig or Rig.ch ~= ch then Rig = buildRig(ch) end
		local hrp = ch:FindFirstChild("HumanoidRootPart")
		if Rig and hrp then
			local function set(j, tf)
				if j and tf then j.Transform = j.Transform:Lerp(tf, w) end
			end
			if Rig.J.neck then set(Rig.J.neck, jointRot(Rig.J.neck, angs(v(5), 0, 0))) end
			local base = CFrame.new(head.Position) * hrp.CFrame.Rotation
			local cf = hrp.CFrame
			for _, arm in ipairs({ { Rig.armR, 1 }, { Rig.armL, -1 } }) do
				local chain, sgn = arm[1], arm[2]
				local target = base * V3(sgn * (head.Size.X / 2 + v(2)), head.Size.Y * v(3), -v(4))
				local sh, el = solveArm(chain, predCF(Rig, chain.sh.Part0), target, sgn, cf.RightVector, cf.UpVector, -cf.LookVector)
				set(chain.sh, sh)
				set(chain.elbow, el)
			end
		end

		local r = ch:FindFirstChild("RightHand") or ch:FindFirstChild("Right Arm")
		local l = ch:FindFirstChild("LeftHand") or ch:FindFirstChild("Left Arm")
		local c0, c1 = fit(head, h)
		local final = head.CFrame * c0 * c1:Inverse()
		if r and l then
			local held = head.CFrame.Rotation + (r.Position + l.Position) / 2
			h.CFrame = held:Lerp(final, clamp((t - 0.7) / 0.45, 0, 1))
		else
			h.CFrame = final
		end
		h.Transparency = 1 - clamp((t - 0.1) / 0.2, 0, 1)

		if M.dir > 0 and t >= M.dur then
			M.dir = 0
			local weld = Instance.new("Weld")
			weld.Name, weld.Part0, weld.Part1, weld.C0, weld.C1 = "MaskWeld", head, h, c0, c1
			weld.Parent = h
			h.Anchored = false
			M.worn = true
		elseif M.dir < 0 and t <= 0 then
			M.destroy()
		end
	end

	btn = makeAbilityButton({
		name = "Mascara",
		label = "MÁSCARA",
		key = "M",
		x = -22,
		y = -18,
		onDown = function() safeCall(M.toggle) end,
	})
	btn.st.Text = "DESLIGADO"
	Instance.new("UIScale", btn.face.Parent).Scale = 0.6
	M.slot = btn.face.Parent
	M.load, M.fit, M.hideHead, M.showHead = load, fit, hideHead, showHead
	M.paintState = function()
		Z.paint(btn, M.on)
		btn.st.Text = M.on and "VESTIDA" or "DESLIGADO"
	end
	M.slot.Visible = false

	track(UIS.InputBegan:Connect(function(input, gp)
		if not gp and input.KeyCode == M.key then safeCall(M.toggle) end
	end))
	track(player.CharacterRemoving:Connect(function() M.destroy() end))
end

-- ===== OUTFIT: comando ;spider =====
do
	local O = { on = false, last = 0, saved = {}, added = {}, layered = {}, cache = {} }
	Z.outfit = O
	local ITEMS = { { "Shirt", 136147686189125 }, { "Pants", 78102846782591 } }
	local CLOTH_TYPE = { TShirt = true, Shirt = true, Pants = true, Jacket = true, Sweater = true, Shorts = true, DressSkirt = true }

	local function load(class, id)
		if O.cache[class] then return O.cache[class]:Clone() end
		local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. id) end)
		local a = ok and objs and objs[1]
		local item = a and (a:IsA(class) and a or a:FindFirstChildWhichIsA(class, true))
		if not item then dbg("não consegui carregar " .. class) return nil end
		O.cache[class] = item
		return item:Clone()
	end

	O.restore = function()
		for _, o in ipairs(O.added) do o:Destroy() end
		for _, e in ipairs(O.saved) do
			if e[2].Parent then pcall(function() e[1].Parent = e[2] end) end
		end
		for o, tr in pairs(O.layered) do o.Transparency = tr end
		O.added, O.saved, O.layered = {}, {}, {}
	end

	O.apply = function()
		local ch = player.Character
		if not ch then return end
		local new = {}
		for _, it in ipairs(ITEMS) do new[#new + 1] = load(it[1], it[2]) end
		if not O.on or ch ~= player.Character then return end
		O.restore()
		for _, o in ipairs(ch:GetChildren()) do
			if o:IsA("Shirt") or o:IsA("Pants") or o:IsA("ShirtGraphic") then
				O.saved[#O.saved + 1] = { o, ch }
				o.Parent = nil
			elseif o:IsA("Accessory") and CLOTH_TYPE[o.AccessoryType.Name] then
				-- roupa 3D cobriria o traje
				local h = o:FindFirstChild("Handle")
				if h then
					O.layered[h] = h.Transparency
					h.Transparency = 1
				end
			end
		end
		for _, o in ipairs(new) do
			o.Parent = ch
			O.added[#O.added + 1] = o
		end
	end

	O.toggle = function()
		if os.clock() - O.last < 1 then return end -- o chat avisa por dois caminhos
		O.last = os.clock()
		O.on = not O.on
		Z.mask.enabled = O.on
		Z.mask.slot.Visible = O.on
		if O.on then
			task.spawn(safeCall, O.apply)
		else
			Z.mask.destroy()
			O.restore()
		end
	end

	local function onMsg(msg)
		if msg:lower():match("^%s*;spider%s*$") then
			if Z.venom and Z.venom.on then safeCall(function() Z.venom.set(false) end) end
			safeCall(O.toggle)
		end
	end
	track(player.Chatted:Connect(onMsg))
	pcall(function()
		track(game:GetService("TextChatService").SendingMessage:Connect(function(m) onMsg(m.Text) end))
	end)
	track(player.CharacterAdded:Connect(function(ch)
		O.added, O.saved, O.layered = {}, {}, {}
		if not O.on then return end
		task.wait(2) -- espera o avatar terminar de carregar
		if player.Character == ch then safeCall(O.apply) end
	end))
end

do
	local V = { on = false, k = 0, dir = 0, last = 0, fury = 50, open = 0, burst = 0, roar = 0, weak = 0, t = 0 }
	Z.venom = V
	local BLACK = Color3.fromRGB(10, 10, 13)
	local WHITE = Color3.fromRGB(232, 234, 240)
	local GUM = Color3.fromRGB(95, 8, 22)
	local TIME = 1.2
	local KEY = Enum.KeyCode.K
	local webColor, sprint = Config.WebColor, Config.SprintSpeed
	local folder, cc, hum0, hp
	local body, other, details, jaw, tents, rope, spikes = {}, {}, {}, {}, {}, {}, {}
	local scan, fire = 0, 0

	local panel = Instance.new("Frame")
	panel.AnchorPoint = Vector2.new(0.5, 0)
	panel.Position = UDim2.new(0.5, 0, 0, 8)
	panel.Size = UDim2.fromOffset(230, 46)
	panel.BackgroundColor3 = BLACK
	panel.Visible = false
	panel.Parent = gui
	Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 12)
	Instance.new("UIStroke", panel).Color = WHITE

	local title = Instance.new("TextButton")
	title.BackgroundTransparency = 1
	title.Size = UDim2.new(1, 0, 0, 28)
	title.Font = Enum.Font.Bangers
	title.TextSize = 13
	title.TextColor3 = WHITE
	title.Parent = panel

	local back = Instance.new("Frame")
	back.Position = UDim2.new(0, 12, 1, -14)
	back.Size = UDim2.new(1, -24, 0, 6)
	back.BackgroundColor3 = Color3.fromRGB(48, 48, 56)
	back.BorderSizePixel = 0
	back.Parent = panel
	local fill = Instance.new("Frame")
	fill.BackgroundColor3 = WHITE
	fill.BorderSizePixel = 0
	fill.Parent = back

	local function part(class, size, color, mat)
		local p = Instance.new(class or "Part")
		p.Size = size
		p.Color = color
		p.Material = mat or Enum.Material.SmoothPlastic
		p.CanCollide, p.CanTouch, p.CanQuery, p.Massless, p.CastShadow = false, false, false, true, false
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		return p
	end

	local function stick(base, p, c0, list)
		local w = Instance.new("Weld")
		w.Part0, w.Part1, w.C0 = base, p, c0
		w.Parent = p
		p.Transparency = 1
		p.Parent = folder
		details[#details + 1] = p
		if list then list[#list + 1] = { w = w, c = c0 } end
		return p
	end

	local function ball(base, size, color, c0, mat)
		local p = part("Part", size, color, mat)
		Instance.new("SpecialMesh", p).MeshType = Enum.MeshType.Sphere
		return stick(base, p, c0)
	end

	local function chain(n, list)
		local c = {}
		for i = 1, n do
			local p = part("Part", Vector3.new(1, 0.2, 0.2), BLACK, Enum.Material.Glass)
			p.Shape = Enum.PartType.Cylinder
			p.Reflectance = 0.04
			p.Anchored = true
			p.Transparency = 1
			p.Parent = folder
			c[i] = p
		end
		if list then list[#list + 1] = c end
		return c
	end

	local function hide(c)
		for _, p in ipairs(c) do p.Transparency = 1 end
	end

	local function curve(c, p0, p1, p2, p3, d0, d1, grow)
		local n, prev = #c, p0
		for i = 1, n do
			local t = i / n * grow
			local u = 1 - t
			local pt = p0 * (u * u * u) + p1 * (3 * u * u * t) + p2 * (3 * u * t * t) + p3 * (t * t * t)
			local len = (pt - prev).Magnitude
			local p = c[i]
			if len > 0.01 then
				local d = d0 + (d1 - d0) * (i / n)
				p.Size = Vector3.new(len + d * 0.6, d, d)
				p.CFrame = CFrame.lookAt((pt + prev) / 2, pt) * CFrame.Angles(0, math.pi / 2, 0)
				p.Transparency = 0
			else
				p.Transparency = 1
			end
			prev = pt
		end
	end

	local function restoreBody()
		for _, e in ipairs(body) do
			local p = e.p
			p.Color, p.Material = e.color, e.mat
			if e.tex then p.TextureID = e.tex end
			if e.mesh then e.mesh.TextureId = e.meshTex end
			for _, s in ipairs(e.looks) do pcall(function() s[1].Parent = s[2] end) end
		end
		for _, e in ipairs(other) do
			if e.tr then
				e.o.Transparency = e.tr
			else
				pcall(function() e.o.Parent = e.parent end)
			end
		end
		body, other = {}, {}
	end

	local function clear()
		restoreBody()
		if folder then folder:Destroy() end
		folder = nil
		details, jaw, tents, rope, spikes = {}, {}, {}, {}, {}
		if cc then cc:Destroy() cc = nil end
		Config.WebColor, Config.SprintSpeed = webColor, sprint
		panel.Visible = false
		V.k, V.dir, V.burst, V.open = 0, 0, 0, 0
	end

	local function build(ch)
		local head = ch:FindFirstChild("Head")
		local torso = ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso")
		local root = ch:FindFirstChild("HumanoidRootPart")
		if not (head and torso and root) then return false end
		folder = Instance.new("Folder")
		folder.Name = "Venom_JXz"
		folder.Parent = newFolder()

		for _ = 1, 4 do chain(22, tents) end
		rope = chain(18)
		for _ = 1, 12 do chain(6, spikes) end
		return true
	end

	local function paint(k)
		for _, e in ipairs(body) do
			local a = clamp((k - e.at) / 0.25, 0, 1)
			local p = e.p
			p.Color = e.color:Lerp(BLACK, a)
			local on = a > 0.35
			if on ~= e.done then
				e.done = on
				p.Material = on and Enum.Material.Glass or e.mat
				if e.tex then p.TextureID = on and "" or e.tex end
				if e.mesh then e.mesh.TextureId = on and "" or e.meshTex end
				if on then
					for _, c in ipairs(p:GetChildren()) do
						if c:IsA("SurfaceAppearance") then
							e.looks[#e.looks + 1] = { c, p }
							c.Parent = nil
						end
					end
				else
					for _, s in ipairs(e.looks) do s[1].Parent = s[2] end
					e.looks = {}
				end
			end
		end
		for _, e in ipairs(other) do
			if e.tr then
				e.o.Transparency = k > 0.5 and 1 or e.tr
			else
				e.o.Parent = (k <= 0.3) and e.parent or nil
			end
		end
		local alpha = 1 - clamp((k - 0.7) / 0.3, 0, 1)
		for _, p in ipairs(details) do p.Transparency = alpha end
	end

	V.set = function(on)
		if on == V.on and V.dir == 0 then return end
		local ch = player.Character
		if not ch then return end
		if on then
			if Z.outfit.on then
				Z.outfit.last = 0
				Z.outfit.toggle()
			end
			Z.mask.destroy()
			clear()
			if not build(ch) then clear() return end
			Config.WebColor, Config.SprintSpeed = BLACK, 54
			V.on, V.dir, V.roar = true, 1, 1.6
			playSound(Config.SoundPull, 1, 0.45)
		else
			V.on, V.dir = false, -1
			panel.Visible = false
			playSound(Config.SoundPull, 0.7, 0.65)
		end
	end

	V.destroy = function()
		V.on = false
		clear()
	end

	V.blast = function()
		local ch, _, hrp = charParts()
		if not (V.on and ch) then return end
		V.fury, V.burst, V.roar = 0, 0.6, 1
		playSound(Config.SoundPull, 1, 0.35)
		playSound(Config.SoundShoot, 1, 0.5)
		local op = OverlapParams.new()
		op.FilterType = Enum.RaycastFilterType.Exclude
		op.FilterDescendantsInstances = { ch, Sw.folder }
		for _, p in ipairs(Workspace:GetPartBoundsInRadius(hrp.Position, 26, op)) do
			local m = p:FindFirstAncestorWhichIsA("Model")
			if not p.Anchored and not (m and m:FindFirstChildWhichIsA("Humanoid")) then
				local d = p.Position - hrp.Position
				if d.Magnitude > 0.1 then p.AssemblyLinearVelocity = d.Unit * 90 + Vector3.new(0, 45, 0) end
			end
		end
	end

	local function darken(o)
		if o:IsA("Beam") or o:IsA("Trail") then
			o.LightEmission, o.LightInfluence = 0, 0
			o.Color = ColorSequence.new(BLACK)
			if o:IsA("Beam") and not o:GetAttribute("Venom") then
				o:SetAttribute("Venom", true)
				o.Width0, o.Width1 = o.Width0 * 2.2, o.Width1 * 2.2
			end
		end
	end

	local function onFire(hrp)
		local op = OverlapParams.new()
		op.FilterType = Enum.RaycastFilterType.Exclude
		op.FilterDescendantsInstances = { player.Character, Sw.folder }
		for _, p in ipairs(Workspace:GetPartBoundsInRadius(hrp.Position, 7, op)) do
			if p:FindFirstChildWhichIsA("Fire") then return true end
		end
		return false
	end

	local function step(dt)
		if Z.tbtn then Z.tbtn.face.Parent.Visible = V.on end
		if not V.on and V.dir == 0 then return end
		local ch, hum, hrp = charParts()
		if not ch or not folder or not folder.Parent then return end
		local torso = ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso")
		if not torso then return end
		V.t += dt
		V.k = clamp(V.k + dt / TIME * V.dir, 0, 1)
		paint(V.k)
		if V.dir > 0 and V.k >= 1 then V.dir = 0 end
		if V.dir < 0 and V.k <= 0 then clear() return end

		if hum ~= hum0 then hum0, hp = hum, hum.Health end
		if hum.Health < hp then V.fury += (hp - hum.Health) * 1.5 end
		hp = hum.Health
		local vel = hrp.AssemblyLinearVelocity
		local speed = Vector3.new(vel.X, 0, vel.Z).Magnitude
		local running = speed > 25 and hum.FloorMaterial ~= Enum.Material.Air
		if Sw.on or Cl.isOn() then
			V.fury += dt * 7
		elseif running then
			V.fury += dt * 4
		else
			V.fury -= dt * 0.6
		end
		scan -= dt
		if scan <= 0 then
			scan = 0.5
			fire = onFire(hrp) and 1 or 0
		end
		if fire == 1 then V.fury -= dt * 30 end
		V.fury = clamp(V.fury, 0, 100)
		if fire == 1 and math.random() < 0.25 then
			for _, p in ipairs(details) do p.Transparency = 1 end
		end

		V.roar = math.max(V.roar - dt, 0)
		local want = (V.roar > 0 or running or Sw.on) and 1 or 0
		V.open += (want - V.open) * math.min(dt * 9, 1)
		for _, j in ipairs(jaw) do j.w.C0 = CFrame.new(0, -V.open * 0.16, 0) * j.c end

		local cf = torso.CFrame
		local grow = sm01((V.k - 0.45) / 0.55)
		-- recolher/soltar suave (0.5s)
		V.ret = clamp((V.ret or 0) + (Z.tentHide and dt or -dt) / 0.5, 0, 1)
		grow *= 1 - sm01(V.ret)
		-- TENTÁCULOS: física de mola (peso/atraso), passos apoiados e balanço
		local h = math.min(dt, 1 / 30)
		local climbing, grabbing = Cl.isOn(), Z.g and Z.g.part and Z.g.part.Parent and Z.g.part
		local upv = climbing and Cl.up() or Vector3.yAxis
		local rootPos = hrp.Position
		local carry = V.lastPos and (rootPos - V.lastPos) or Vector3.zero
		if carry.Magnitude > 30 then carry = Vector3.zero end
		V.lastPos = rootPos
		V.sv = (V.sv or Vector3.zero):Lerp(vel, 1 - math.exp(-6 * h))
		local drag = -V.sv * 0.045
		if drag.Magnitude > 4 then drag = drag.Unit * 4 end
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		rp.FilterDescendantsInstances = { ch, folder }

		for i, c in ipairs(tents) do
			local s = (i % 2 == 0) and 1 or -1
			local up = (i <= 2) and 1 or -1
			local group = (i == 1 or i == 4) and 1 or 2
			local ph = V.t * 1.6 + i * 1.9
			local right, top, back = cf.RightVector, cf.UpVector, -cf.LookVector
			local p0 = cf * Vector3.new(s * 0.4, up * 0.35, torso.Size.Z / 2)
			-- pose parada: respiração lenta e cada tentáculo no seu ritmo
			local p1 = p0 + right * s * 1.8 + top * up * 1.6 + back * 2.4
			local p2 = p0 + right * s * (4.2 + math.sin(ph) * 0.6) + top * (up * 2.6 + math.cos(ph * 0.7) * 0.7) + back * 1.6
			local p3 = p0 + right * s * (4 + math.cos(ph * 0.9) * 0.9) + top * (up * 1.8 + math.sin(ph * 1.3)) - back * (0.4 + math.sin(ph * 0.6))
			local hold, planted = 0, false

			if grabbing then
				local r = math.min(grabbing.Size.Magnitude * 0.3, 3)
				p3 = grabbing.Position + right * s * r + top * up * r * 0.6
				local d = p3 - p0
				p1 = p0 + d * 0.2 + right * s * 3.5 + top * up * 2.5
				p2 = p0 + d * 0.7 + right * s * 3 + top * up * 2
				hold = 1
			elseif Sw.on then
				-- balançando na teia: arrastam atrás e chicoteiam
				local sway = math.sin(V.t * 5 + i * 1.4)
				p2 = p2 + drag * 1.3 + right * sway * 0.8
				p3 = p3 + drag * 2.2 + top * sway * 1.2
			elseif climbing or (running and (up < 0 or Sp.on)) then
				local ahead = vel * 0.12
				if ahead.Magnitude > 3 then ahead = ahead.Unit * 3 end
				local from = cf.Position + right * s * 4.5 + (climbing and top * up * 3.2 or Vector3.zero) + ahead + upv * 2
				if Sp.on and not climbing then from += cf.LookVector * up * 2.8 end
				local hit = Workspace:Raycast(from, -upv * 12, rp)
				if hit then
					local goal = hit.Position
					if not c.foot then c.foot, c.from, c.to, c.tp = c.node and c.node[#c] or goal, nil, nil, 1 end
					local other = false
					for j, o in ipairs(tents) do
						local g = (j == 1 or j == 4) and 1 or 2
						if g ~= group and o.foot and (o.tp or 1) < 1 then other = true end
					end
					local far = (goal - c.foot).Magnitude
					if (c.tp or 1) >= 1 and far > 1.8 and (not other or far > 6) then c.from, c.to, c.tp = c.foot, goal, 0 end
					if (c.tp or 1) < 1 then
						c.tp = math.min(c.tp + h / math.clamp(0.26 - speed * 0.002, 0.12, 0.26), 1)
						local e = c.tp * c.tp * (3 - 2 * c.tp)
						c.foot = c.from:Lerp(c.to, e) + upv * math.sin(c.tp * math.pi) * 1.8
						if c.tp >= 1 then c.foot = c.to end
					end
					p3 = c.foot
					p1 = p0 + right * s * 2.5 + upv * 2 + top * up
					p2 = p3 + upv * 3.5 + right * s * 1.2
					planted = true
				end
			end
			if not planted then c.foot, c.tp = nil, 1 end
			local hinfo -- Collect: dados extras do tentáculo (nil = comportamento antigo)
			if Z.tk and not grabbing then
				local a1, a2, a3, a4 = Z.tk.pose(i, p0, right * s, top * up)
				if a1 then p1, p2, p3, hold, planted, hinfo = a1, a2, a3, 1, false, a4 end
			end

			local n = #c
			if grow <= 0.02 then
				c.node = nil
				hide(c)
			else
				if not c.node then
					c.node, c.v = {}, {}
					for k = 1, n do c.node[k], c.v[k] = p0, Vector3.zero end
				end
				local prev = p0
				local split = (hinfo and hinfo.wrap) and (n - 6) or n
				local wsum, wcount = Vector3.zero, 0
				for k = 1, n do
					local t = k / n * grow
					local goal
					if k <= split then
						local tb = k / split * grow
						local u = 1 - tb
						goal = p0 * (u * u * u) + p1 * (3 * u * u * tb) + p2 * (3 * u * tb * tb) + p3 * (tb * tb * tb)
					else
						-- trecho final: espiral em volta do centro da peça (a "enrolada")
						local j = (k - split) / 6
						local ang = hinfo.a0 + j * 8.8
						local off = (hinfo.u * math.cos(ang) + hinfo.v * math.sin(ang)) * hinfo.r * (1 - 0.12 * j) + hinfo.dir * ((j * 2 - 1) * hinfo.r * 0.8)
						goal = (p3 + hinfo.dir * (j * 0.35)):Lerp(hinfo.ctr + off, hinfo.wrap)
					end
					-- onda orgânica que viaja da raiz até a ponta
					local amp = math.sin(t * math.pi) * (hinfo and hinfo.wave or (1 - hold) * (planted and 0.15 or 0.55))
					if k <= split then
						goal += (right * math.sin(V.t * 3 - t * 6 + i) + top * math.cos(V.t * 2.4 - t * 5 + i * 2)) * amp
					end
					goal += drag * t * t * (planted and 0.1 or 1)
					if hinfo then goal -= Vector3.yAxis * (hinfo.sag * t * t) end -- peso da peça
					local stiff = 260 - 190 * t + hold * 200
					if planted then stiff = 200 + 300 * t end
					if hinfo then stiff = hinfo.k * (1 - 0.55 * t) end
					local dmp = hinfo and hinfo.zeta or 1.1
					local pos, v = c.node[k] + carry, c.v[k]
					for _ = 1, 2 do
						v += ((goal - pos) * stiff - v * (dmp * math.sqrt(stiff))) * (h / 2)
						pos += v * (h / 2)
					end
					if planted and k == n then pos, v = goal, Vector3.zero end
					c.node[k], c.v[k] = pos, v
					if k > split then
						wsum += pos - goal
						wcount += 1
					end

					local len = (pos - prev).Magnitude
					local p = c[k]
					if len > 0.01 then
						local d = 0.55 - 0.47 * (k / n) ^ 0.8
						p.Size = Vector3.new(len + d * 0.6, d, d)
						p.CFrame = CFrame.lookAt((pos + prev) / 2, pos) * CFrame.Angles(0, math.pi / 2, 0)
						p.Transparency = 0
					else
						p.Transparency = 1
					end
					prev = pos
				end
				-- centro real da enrolada = alvo + atraso médio dos nós (a peça fica pendurada aqui)
				if wcount > 0 then
					Z.tk.tip[i], Z.tk.tipT[i] = hinfo.ctr + wsum / wcount, os.clock()
				end
			end
		end

		local a0, a = Sw.handAtt, Sw.anchor
		if Sw.on and a0 and a0.Parent and a then
			if Sw.beam then Sw.beam.Transparency = NumberSequence.new(1) end
			local p0, p3 = a0.WorldPosition, a.Position
			local d = p3 - p0
			local wob = cf.RightVector * math.sin(V.t * 11) * (Sw.flying and 2.2 or 0.35)
			curve(rope, p0, p0 + d * 0.33 + wob, p0 + d * 0.66 - wob, p3, 0.5, 0.2, 1)
		else
			hide(rope)
		end

		if V.burst > 0 then
			V.burst = math.max(V.burst - dt, 0)
			local g = math.sin((1 - V.burst / 0.6) * math.pi)
			local o = cf.Position
			for i, c in ipairs(spikes) do
				local ang = i / #spikes * math.pi * 2
				local dir = Vector3.new(math.cos(ang), (i % 3 - 0.6) * 0.45, math.sin(ang)).Unit
				local side = dir:Cross(Vector3.yAxis) * 2.5
				curve(c, o, o + dir * 4 + side, o + dir * 9 - side, o + dir * 14, 0.8, 0.05, math.max(g, 0.05))
			end
		else
			for _, c in ipairs(spikes) do hide(c) end
		end

		if V.on then
			if Sw.folder then
				for _, o in ipairs(Sw.folder:GetDescendants()) do darken(o) end
			end
			local gl = Workspace:FindFirstChild("SpiderGlide_JXz")
			if gl then
				for _, o in ipairs(gl:GetDescendants()) do darken(o) end
			end
			for _, o in ipairs(ch:GetDescendants()) do darken(o) end
		end
	end

	local function onMsg(msg)
		if not msg:lower():match("^%s*;venom%s*$") then return end
		if os.clock() - V.last < 1.3 then return end
		V.last = os.clock()
		safeCall(function() V.set(not V.on) end)
	end

	track(player.Chatted:Connect(onMsg))
	pcall(function()
		track(game:GetService("TextChatService").SendingMessage:Connect(function(m) onMsg(m.Text) end))
	end)
	track(title.Activated:Connect(function() safeCall(V.blast) end))
	track(UIS.InputBegan:Connect(function(input, gp)
		if not gp and input.KeyCode == KEY then safeCall(V.blast) end
	end))
	track(RunService.RenderStepped:Connect(function(dt)
		local ok, err = pcall(step, math.min(dt, 1 / 20))
		if not ok then dbg("erro venom: " .. tostring(err)) end
	end))
	track(player.CharacterAdded:Connect(function(ch)
		local was = V.on
		V.on = false
		clear()
		if not was then return end
		task.wait(2)
		if player.Character == ch then safeCall(function() V.set(true) end) end
	end))
end

;(function()
	local V = Z.venom
	local T = { held = {}, hits = {}, grip = {}, follow = {}, tip = {}, tipT = {}, seen = setmetatable({}, { __mode = "k" }) }
	Z.tk = T

	local cbtn = Instance.new("TextButton")
	cbtn.Name = "Coletar"
	cbtn.AnchorPoint = Vector2.new(0.5, 0)
	cbtn.Position = UDim2.new(0.5, 0, 0, 60)
	cbtn.Size = UDim2.fromOffset(110, 40)
	cbtn.BackgroundColor3 = Color3.fromRGB(10, 10, 13)
	cbtn.TextColor3 = Color3.fromRGB(232, 234, 240)
	cbtn.Font = Enum.Font.Bangers
	cbtn.TextSize = 11
	cbtn.Text = "COLETAR\n[C]"
	cbtn.Visible = false
	cbtn.Parent = gui
	Instance.new("UICorner", cbtn).CornerRadius = UDim.new(0, 10)
	local edge = Instance.new("UIStroke", cbtn)
	edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	edge.Thickness = 1.5
	edge.Color = Color3.fromRGB(90, 92, 105)

	local function light(on)
		edge.Color = on and Color3.fromRGB(235, 40, 60) or Color3.fromRGB(90, 92, 105)
		cbtn.Text = on and "ARREMESSAR\n[C]" or "COLETAR\n[C]"
	end

	-- ===== BOTÃO DEFESA (ocupa o lugar do SENSOR, que não existe no Venom) =====
	T.guardOn = true
	local dbtn = makeAbilityButton({
		name = "Defesa",
		label = "DEFESA",
		key = "G",
		x = -22,
		y = 42,
		onDown = function() safeCall(T.toggleGuard) end,
	})
	Instance.new("UIScale", dbtn.face.Parent).Scale = 0.6
	dbtn.face.Parent.Visible = false
	T.dbtn = dbtn
	do -- ícone de escudo no lugar da aranha
		local holder = dbtn.face:FindFirstChild("Icone")
		local parts = {}
		if holder then
			for _, c in ipairs(holder:GetChildren()) do c:Destroy() end
			local function box(w, h, x, y, rot, col, tint)
				local f = Instance.new("Frame")
				f.AnchorPoint = Vector2.new(0.5, 0.5)
				f.Position = UDim2.fromOffset(x, y)
				f.Size = UDim2.fromOffset(w, h)
				f.Rotation = rot
				f.BackgroundColor3 = col
				f.BorderSizePixel = 0
				f.Parent = holder
				round(f, 3)
				if tint then parts[#parts + 1] = f end
			end
			box(28, 20, 22, 13, 0, UI.Text, true)  -- topo do escudo
			box(19, 19, 22, 22, 45, UI.Text, true) -- ponta do escudo
			box(4, 18, 22, 18, 0, UI.Face, false)  -- emblema
			box(14, 4, 22, 14, 0, UI.Face, false)
		end
		dbtn.icon = parts
	end
	T.toggleGuard = function()
		if not V.on then return end
		T.guardOn = not T.guardOn
		Z.paint(dbtn, T.guardOn)
		if not T.guardOn then T.hits = {} end
		playSound(Config.SoundPull, 0.5, T.guardOn and 0.9 or 0.6)
	end
	Z.paint(dbtn, true)

	local function ready()
		local ch, hum, hrp = charParts()
		if not (V.on and ch and hum and hrp) or hum.Health <= 0 or hum.Sit or Dr.ctrl then return nil end
		if Z.tentHide then Z.tentToggle() end
		return ch, hum, hrp
	end

	local function looseRoot(p, ch)
		if p:IsDescendantOf(ch) or (Sw.folder and p:IsDescendantOf(Sw.folder)) then return nil end
		local root = p.AssemblyRootPart
		if not root or root.Anchored or root.AssemblyMass > Config.GrabMaxMass then return nil end
		if Z.g and Z.g.part == root then return nil end
		local m = p:FindFirstAncestorWhichIsA("Model")
		while m do
			if m:FindFirstChildOfClass("Humanoid") then return nil end
			m = m:FindFirstAncestorWhichIsA("Model")
		end
		return root
	end

	local function nearby(ch, pos, radius)
		local op = OverlapParams.new()
		op.FilterType = Enum.RaycastFilterType.Exclude
		op.FilterDescendantsInstances = { ch, Sw.folder }
		local list, used = {}, {}
		for _, p in ipairs(Workspace:GetPartBoundsInRadius(pos, radius, op)) do
			local root = looseRoot(p, ch)
			if root and not used[root] then
				used[root] = true
				list[#list + 1] = root
			end
		end
		return list
	end

	-- mira: raio saindo do CENTRO da tela (onde fica a mira)
	local function centerRay()
		local cam = Workspace.CurrentCamera
		if not cam then return nil end
		local vp = cam.ViewportSize
		return cam:ViewportPointToRay(vp.X / 2, vp.Y / 2)
	end

	local function freeHeld(throw)
		local ch, _, hrp = charParts()
		local cam = Workspace.CurrentCamera
		local goal
		if throw and ch and cam then
			local rp = RaycastParams.new()
			rp.FilterType = Enum.RaycastFilterType.Exclude
			local ex = { ch, Sw.folder }
			for _, h in ipairs(T.held) do ex[#ex + 1] = h.p end
			rp.FilterDescendantsInstances = ex
			local ray = centerRay() or Ray.new(cam.CFrame.Position, cam.CFrame.LookVector)
			local from, dir = ray.Origin, ray.Direction.Unit * 500
			local res = Workspace:Raycast(from, dir, rp)
			goal = res and res.Position or from + dir
		end
		for _, h in ipairs(T.held) do
			if h.p.Parent then
				if throw then
					task.delay(0.4, function() if h.p.Parent then h.p.CanCollide = h.col end end)
				else
					h.p.CanCollide = h.col
				end
				if goal and hrp then
					local d = goal - h.p.Position
					if d.Magnitude > 0.1 then
						h.p.AssemblyLinearVelocity = d.Unit * Config.GrabThrow * 1.3 + Vector3.new(0, 8, 0)
						h.p.AssemblyAngularVelocity = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 9
					end
				end
			end
		end
		T.held = {}
		light(false)
	end

	-- ===== REWORK DO COLLECT: tentáculos com peso, balanço e a ponta enrolando a peça =====
	local function easeOutBack(x)
		x = clamp(x, 0, 1)
		return 1 + 1.8 * (x - 1) ^ 3 + 0.8 * (x - 1) ^ 2
	end

	local function aimDir(hrp)
		local ray = centerRay()
		return ray and ray.Direction.Unit or hrp.CFrame.LookVector
	end

	-- ponto de repouso do item (cada tentáculo tem seu lado e sua altura)
	local function homeOf(i, hrp, extra)
		local cf = hrp.CFrame
		local sd = (i % 2 == 0) and 1 or -1
		local upper = i <= 2
		return cf.Position
			+ cf.RightVector * sd * ((upper and 6.5 or 8.5) + extra)
			+ cf.UpVector * ((upper and 6 or 1) + (upper and extra * 0.5 or 0))
			+ cf.LookVector * (upper and 0.5 or 2)
	end

	local function basis(dir, upv, right)
		local u = dir:Cross(upv)
		if u.Magnitude < 0.2 then u = dir:Cross(right) end
		u = u.Unit
		return u, dir:Cross(u)
	end

	-- pose do tentáculo que SEGURA uma peça (reach -> pull -> carry -> wind)
	local function carryPose(h, i, p0, side, vert, hrp)
		local cf = hrp.CFrame
		local look, right, upv = cf.LookVector, cf.RightVector, cf.UpVector
		local info, st, clk = h.info, h.st, V.t
		local home = homeOf(i, hrp, h.extra)

		if st == "reach" then
			-- CHICOTE: a ponta dispara até a peça e ultrapassa um pouco (easeOutBack)
			local f = clamp(h.t / h.dur, 0, 1)
			local tip = home:Lerp(h.p.Position, easeOutBack(f))
			local d = tip - p0
			info.wrap, info.k, info.zeta, info.wave, info.sag = nil, 380, 0.95, 0.5 * (1 - f), 0
			return p0 + d * 0.2 + side * (2.5 * (1 - 0.6 * f)) + vert * (2 * (1 - 0.5 * f)),
				p0 + d * 0.7 + side * (2 * (1 - 0.8 * f)) + vert * (1.5 * (1 - 0.8 * f)),
				tip, info
		end

		local mix = (st == "pull") and sm01(h.pf) or 1
		local base = (st == "pull") and h.P0:Lerp(home, mix) or home
		local x = clamp((T.throwT or 0) / 0.9, 0, 1)
		-- antecipação: dá um leve "empurrão" pra frente antes de puxar tudo pra trás
		local e = (st == "wind") and (sm01(x) - 0.12 * math.sin(math.min(x / 0.35, 1) * math.pi) * (1 - x)) or 0
		local bt = (st == "wind" and T.bangT) and clamp((os.clock() - T.bangT) / 0.2, 0, 1) or 1
		local sd = (i % 2 == 0) and 1 or -1
		local ctr = base + h.sw * mix
		-- respiração/oscilação lenta (peça pesada mexe menos)
		local idle = (1 - 0.5 * h.soft) * mix * (1 - e)
		ctr += (right * math.sin(clk * 1.3 + h.ph) * 0.45 + upv * math.sin(clk * 1.9 + h.ph * 1.7) * 0.3 + look * math.cos(clk * 1.1 + h.ph * 0.6) * 0.35) * idle
		-- preparando o arremesso: recua e sobe, como quem arma o golpe
		if st == "wind" then
			-- recua muito, sobe e abre pros lados; a tensão faz o tentáculo tremer cada vez mais
			ctr += (-aimDir(hrp) * 16 + upv * 5 + right * sd * 4) * e
			ctr += (right * math.sin(clk * 55) + upv * math.cos(clk * 47)) * 0.3 * e * e
		end
		-- BANG: trava segurando a peça e sacode forte com o impacto
		if bt < 1 then ctr += (right * math.sin(clk * 90) + upv * math.cos(clk * 77)) * 0.9 * (1 - bt) end
		-- nunca afunda no chão
		local floorY = hrp.Position.Y - 1
		if ctr.Y < floorY then ctr = Vector3.new(ctr.X, floorY, ctr.Z) end

		local dvec = ctr - p0
		local dist = dvec.Magnitude
		local dir = dist > 0.01 and dvec / dist or look
		local u, v = basis(dir, upv, right)
		local p3 = ctr - dir * h.r * 0.95
		local d = p3 - p0
		local bow = h.swv * -0.05 -- o meio do tentáculo "arqueia" contra o balanço

		info.ctr, info.dir, info.u, info.v, info.r = ctr, dir, u, v, h.r
		info.a0 = h.ph + math.sin(clk * 0.8 + h.ph) * 0.35
		info.wrap = (st == "pull") and h.wrap or 1
		info.k = (st == "pull") and 260 or ((st == "wind") and (T.bangT and 520 or 300) or 210 * (1 - 0.3 * h.soft))
		info.zeta = (st == "wind") and 1 or 0.75
		info.wave = (st == "wind") and 0.08 or 0.22 * (1 - 0.5 * h.soft)
		info.sag = h.sagMax * info.wrap * (1 - e)
		return p0 + d * 0.25 + side * (2.6 + 2.2 * e) + vert * (1.7 + 1.2 * e),
			p0 + d * 0.7 + side * (1.7 + 2 * e) + vert * 1.2 + bow,
			p3, info
	end

	-- depois de soltar: o tentáculo chicoteia na direção do arremesso e volta
	local function followPose(i, p0, side, vert, hrp)
		local fo = T.follow[i]
		local f = clamp(1 - fo.t / fo.dur, 0, 1)
		local tip = homeOf(i, hrp, 1) + fo.aim * (32 * (1 - f) ^ 1.2)
		local d = tip - p0
		local info = fo.info
		info.wrap, info.k, info.zeta, info.wave, info.sag = nil, 460, 0.6, 0.7 * (1 - f), 0
		return p0 + d * 0.2 + side * (2.2 + 2.5 * (1 - f)) + vert * 1.8,
			p0 + d * 0.7 + side * (1.4 + 1.5 * (1 - f)) + vert * 1,
			tip, info
	end

	T.collect = function()
		if #T.held > 0 then
			-- ARREMESSAR: o tentáculo recua (arma o golpe) e só então solta e chicoteia
			if T.throwT then return end
			T.throwT, T.bangT = 0, nil
			for _, h in ipairs(T.held) do
				if h.st == "carry" or h.st == "pull" then h.st = "wind" end
			end
			playSound(Config.SoundPull, 0.6, 0.9)
			return
		end
		local ch, _, hrp = ready()
		if not ch then return end
		local list = nearby(ch, hrp.Position, 35)
		table.sort(list, function(a, b) return (a.Position - hrp.Position).Magnitude < (b.Position - hrp.Position).Magnitude end)
		for i = 1, math.min(4, #list) do
			local p = list[i]
			local dist = (p.Position - hrp.Position).Magnitude
			local soft = clamp(p.AssemblyMass / 400, 0, 1) ^ 0.6 -- 0 leve ... 1 pesado
			T.held[i] = {
				p = p, col = p.CanCollide,
				st = "reach", t = -(i - 1) * 0.07, -- cada tentáculo sai um pouquinho depois do outro
				dur = clamp(0.16 + dist / 110, 0.2, 0.5),
				pullDur = clamp(0.28 + dist / 90, 0.3, 0.65),
				pf = 0, wrap = 0, soft = soft, sagMax = 0.35 + 1.5 * soft,
				r = clamp(p.Size.Magnitude * 0.28, 0.7, 2.4),
				extra = math.min(p.Size.Magnitude * 0.3, 6),
				w = 5.4 / (1 + 0.25 * soft), z = 0.16 + 0.1 * soft, -- pêndulo: freq. e amortecimento
				sw = Vector3.zero, swv = Vector3.zero, aS = Vector3.zero,
				tv = hrp.AssemblyLinearVelocity,
				ph = math.random() * 6.28,
				info = {},
			}
		end
		if #T.held > 0 then
			light(true)
			playSound(Config.SoundPull, 1, 0.6)
		end
	end

	T.pose = function(i, p0, side, vert)
		local _, _, hrp = charParts()
		if not hrp then return nil end
		local cf = hrp.CFrame
		local look, right = cf.LookVector, cf.RightVector
		local sd = (i % 2 == 0) and 1 or -1
		local upper = i <= 2
		local goal

		local hit = T.hits[i]
		if hit and ((hit.p and hit.p.Parent) or hit.pos) then
			goal = (hit.p and hit.p.Parent) and hit.p.Position or hit.pos
		elseif T.held[i] and T.held[i].p.Parent then
			return carryPose(T.held[i], i, p0, side, vert, hrp)
		elseif T.follow[i] then
			return followPose(i, p0, side, vert, hrp)
		elseif Z.gl.on then
			local flap = math.sin(V.t * 4) * 0.5
			goal = cf.Position + right * sd * (upper and 9 or 6) - look * (upper and 0 or 4) + cf.UpVector * ((upper and 2 or -1) + flap)
		elseif Sw.on and Sw.dual and Sw.anchorPos then
			if not upper then return nil end
			local d = Sw.anchorPos - p0
			goal = p0 + d.Unit * math.min(d.Magnitude, 22) + right * sd * 2
		elseif Sw.on then
			local g = T.grip[i]
			if g and (g - p0).Magnitude > 18 then g, T.grip[i] = nil, nil end
			if not g then
				local vel = hrp.AssemblyLinearVelocity
				local fwd = vel.Magnitude > 5 and vel.Unit or look
				local rp = RaycastParams.new()
				rp.FilterType = Enum.RaycastFilterType.Exclude
				rp.FilterDescendantsInstances = { player.Character, Sw.folder }
				local hit = Workspace:Raycast(p0, (right * sd + fwd * 0.8 + Vector3.yAxis * (upper and 0.5 or -0.7)).Unit * 16, rp)
				if hit then g = hit.Position T.grip[i] = g end
			end
			goal = g
		end

		if not goal then return nil end
		local d = goal - p0
		return p0 + d * 0.2 + side * 2.5 + vert * 2, p0 + d * 0.7 + side * 2 + vert * 1.5, goal
	end

	T.reset = function()
		freeHeld(false)
		T.hits, T.grip = {}, {}
		T.follow, T.throwT, T.bangT = {}, nil, nil
		T.cush, T.cushHit = false, false
	end

	local function strike(pos, hrp, t)
		local side = hrp.CFrame:PointToObjectSpace(pos)
		local i = (side.Y >= 0 and 1 or 3) + (side.X >= 0 and 1 or 0)
		T.hits[i] = { pos = pos, t = t or 0.35 }
		return i
	end

	local function swat(p, hrp)
		local d = hrp.Position - p.Position
		if d.Magnitude < 0.1 then d = -hrp.CFrame.LookVector end
		T.seen[p] = os.clock()
		p.AssemblyLinearVelocity = -d.Unit * 100 + Vector3.new(0, 20, 0)
		local side = hrp.CFrame:PointToObjectSpace(p.Position)
		local i = (side.Y >= 0 and 1 or 3) + (side.X >= 0 and 1 or 0)
		T.hits[i] = { p = p, t = 0.35 }
		V.fury = math.min(V.fury + 8, 100)
		playSound("rbxasset://sounds/swordslash.wav", 0.6, 1.2)
	end

	T.guard = function(threat, src, vel)
		if not T.guardOn then return end
		local ch, hum, hrp = charParts()
		if not (V.on and ch and hum and hrp) or hum.Health <= 0 or Dr.ctrl then return end
		local now = os.clock()
		if now - (T.seen[threat] or 0) < 0.5 then return end
		for _, h in ipairs(T.held) do
			if h.p == threat or h.p == src then return end
		end
		if Z.tentHide then Z.tentToggle() end
		local root = threat:IsA("BasePart") and looseRoot(threat, ch) or nil
		if root then
			local reach = clamp(18 + root.AssemblyLinearVelocity.Magnitude * 0.12, 18, 45)
			if (root.Position - hrp.Position).Magnitude <= reach then swat(root, hrp) end
			return
		end
		T.seen[threat] = now
		if src and src.Parent then strike(src.Position, hrp, 0.4) end
		V.fury = math.min(V.fury + 8, 100)
		playSound("rbxasset://sounds/swordslash.wav", 0.6, 1.2)
		safeCall(Z.sn.dodge)
	end

	T.fall = function(dt)
		local ch, hum, hrp = charParts()
		if not (V.on and ch and hum and hrp) or hum.Health <= 0 then
			T.cush, T.cushHit = false, false
			return
		end
		local vel = hrp.AssemblyLinearVelocity
		T.cush = (T.cush and vel.Y < -40) or vel.Y < -75
		if not T.cush then
			T.cushHit = false
			return
		end
		if Sw.on or Z.gl.on then return end
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		rp.FilterDescendantsInstances = { ch, Sw.folder }
		local hit = Workspace:Raycast(hrp.Position, Vector3.new(0, -math.max(30, -vel.Y * 0.3), 0), rp)
		if not hit then
			T.cushHit = false
			return
		end
		if Z.tentHide then Z.tentToggle() end
		strike(hit.Position, hrp, 0.2)
		hrp.AssemblyLinearVelocity = Vector3.new(vel.X, vel.Y + (-28 - vel.Y) * math.min(1, dt * 14), vel.Z)
		if not T.cushHit then playSound(Config.SoundPull, 0.7, 0.8) end
		T.cushHit = true
	end

	cbtn.Activated:Connect(function() safeCall(T.collect) end)
	track(UIS.InputBegan:Connect(function(input, gp)
		if input.KeyCode == Enum.KeyCode.C and not gp and not Dr.ctrl and V.on then safeCall(T.collect) end
	end))

	local function step(dt)
		cbtn.Visible = V.on
		dbtn.face.Parent.Visible = V.on
		local ch, hum, hrp = charParts()
		if not (V.on and ch and hum and hrp) or hum.Health <= 0 or Z.tentHide then
			if #T.held > 0 then T.reset() end
			T.hits, T.grip = {}, {}
			T.follow, T.throwT, T.bangT = {}, nil, nil
			return
		end
		if not Sw.on then T.grip = {} end

		local now = os.clock()
		local dtS = math.max(dt, 1 / 240)

		-- arremesso: espera o tentáculo armar o golpe, solta e deixa o chicote de follow-through
		if T.throwT then
			T.throwT += dt
			if T.throwT >= 0.9 and not T.bangT then
				T.bangT = os.clock()
				playSound(Config.SoundShoot, 1, 0.5)
				playSound(Config.SoundPull, 1, 0.35)
			end
			if T.throwT >= 1.1 then
				local count, aim = #T.held, aimDir(hrp)
				T.throwT, T.bangT = nil, nil
				for _, h in ipairs(T.held) do T.seen[h.p] = os.clock() + 1.5 end
				freeHeld(true)
				playSound("rbxasset://sounds/swordslash.wav", 0.7, 0.8)
				for i = 1, count do T.follow[i] = { t = 0.9, dur = 0.9, aim = aim, info = {} } end
			end
		end
		for i, fo in pairs(T.follow) do
			fo.t -= dt
			if fo.t <= 0 then T.follow[i] = nil end
		end

		for i = #T.held, 1, -1 do
			local h = T.held[i]
			local p = h.p
			if not p.Parent or p.Anchored or (p.Position - hrp.Position).Magnitude > 60 then
				if p.Parent then p.CanCollide = h.col end
				table.remove(T.held, i)
			else
				h.t += dt
				if h.st == "reach" then
					-- a ponta chegou: agarra a peça e começa a puxar
					if h.t >= h.dur then
						h.st, h.pf, h.wrap, h.P0 = "pull", 0, 0, p.Position
						p.CanCollide = false
						playSound(Config.SoundPull, 0.45, 1.25)
					end
				else
					if h.st == "pull" then
						h.pf = math.min(h.pf + dt / h.pullDur, 1)
						h.wrap = math.min(h.wrap + dt / 0.22, 1)
						if h.pf >= 1 then h.st = "carry" end
					end

					-- PÊNDULO: a peça balança com a aceleração do ponto de repouso (andar, virar, pular, teia)
					local H = homeOf(i, hrp, h.extra)
					if h.lastH and (H - h.lastH).Magnitude < 25 then
						local vH = (H - h.lastH) / dtS
						if h.lastVH then
							local a = (vH - h.lastVH) / dtS
							if a.Magnitude > 160 then a = a.Unit * 160 end
							h.aS = h.aS:Lerp(a, 1 - math.exp(-16 * dtS))
						end
						h.lastVH = vH
					else
						h.lastVH = nil
					end
					h.lastH = H
					h.swv += (-(h.w * h.w) * h.sw - 2 * h.z * h.w * h.swv - h.aS) * dtS
					h.sw += h.swv * dtS
					local m = h.sw.Magnitude
					if m > 4.5 then
						local nrm = h.sw / m
						h.sw = nrm * 4.5
						local out = h.swv:Dot(nrm)
						if out > 0 then h.swv -= nrm * out end
					end

					-- a peça fica presa no CENTRO DA ENROLADA (o que o tentáculo realmente está segurando)
					local stamp = T.tipT[i]
					local target
					if stamp and now - stamp < 0.12 then
						target = T.tip[i]
						if stamp ~= h.stamp then
							if h.stamp and h.lastTip then
								h.tv = h.tv:Lerp((target - h.lastTip) / math.max(stamp - h.stamp, 1 / 120), 0.5)
							end
							h.stamp, h.lastTip = stamp, target
						end
					else
						local k = (h.st == "pull") and sm01(h.pf) or 1
						target = ((h.st == "pull") and h.P0:Lerp(H, k) or H) + h.sw * k
						h.stamp, h.lastTip = nil, nil
						h.tv = h.tv:Lerp(hrp.AssemblyLinearVelocity, 0.3)
					end
					local vel = (target - p.Position) * 20 + h.tv
					if vel.Magnitude > 240 then vel = vel.Unit * 240 end
					p.AssemblyLinearVelocity = vel
					-- giro leve: a peça inclina junto com o balanço
					local spin = Vector3.yAxis:Cross(h.swv) * 0.25 + Vector3.yAxis * (math.sin(V.t * 0.9 + h.ph) * 0.6)
					if spin.Magnitude > 4 then spin = spin.Unit * 4 end
					p.AssemblyAngularVelocity = spin
				end
			end
		end
		if #T.held == 0 then
			light(false)
		end

		for i, h in pairs(T.hits) do
			h.t -= dt
			if h.t <= 0 then T.hits[i] = nil end
		end

		if T.guardOn then -- defesa dos tentáculos (botão DEFESA liga/desliga)
			local busy = {}
			for _, h in ipairs(T.held) do busy[h.p] = true end
			for _, p in ipairs(nearby(ch, hrp.Position, 18)) do
				local d = hrp.Position - p.Position
				local vel = p.AssemblyLinearVelocity - hrp.AssemblyLinearVelocity
				if not busy[p] and p.AssemblyLinearVelocity.Magnitude > 16 and d.Magnitude > 0.1 and vel:Dot(d.Unit) > 25 and os.clock() - (T.seen[p] or 0) > 0.5 then
					swat(p, hrp)
				end
			end
		end
	end

	track(RunService.Heartbeat:Connect(function(dt)
		local ok, err = pcall(step, math.min(dt, 1 / 20))
		if not ok then dbg("erro tentaculos: " .. tostring(err)) end
	end))
end)()

-- ===== OUTFIT DO MODO VENOM (mesmo método do ;spider, com ids próprios) =====
do
	local V = Z.venom
	local VO = { added = {}, token = 0, cache = {} }
	Z.venomOutfit = VO
	-- Shirt / Pants / acessório de cabeça usados enquanto o ;venom estiver ligado
	local ITEMS = {
		{ "Shirt", 14182225063 },
		{ "Pants", 14182240659 },
	}
	local VENOM_MASK = 109875267299440 -- máscara/acessório de cabeça (mesma animação de vestir do ;spider)

	local function load(class, id)
		if VO.cache[class] then return VO.cache[class]:Clone() end
		local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. id) end)
		local a = ok and objs and objs[1]
		local item = a and (a:IsA(class) and a or a:FindFirstChildWhichIsA(class, true))
		if not item then dbg("venom: não consegui carregar " .. class) return nil end
		VO.cache[class] = item
		return item:Clone()
	end

	local CLOTH_TYPE = { TShirt = true, Shirt = true, Pants = true, Jacket = true, Sweater = true, Shorts = true, DressSkirt = true }
	VO.saved, VO.layered = {}, {}

	VO.remove = function()
		VO.token += 1
		for _, o in ipairs(VO.added) do pcall(function() o:Destroy() end) end
		VO.added = {}
		for _, e in ipairs(VO.saved) do
			if e[2].Parent then pcall(function() e[1].Parent = e[2] end) end
		end
		for h, tr in pairs(VO.layered) do pcall(function() h.Transparency = tr end) end
		VO.saved, VO.layered = {}, {}
	end

	VO.apply = function()
		VO.token += 1
		local my = VO.token
		local ch = player.Character
		if not ch then return end
		local new = {}
		for _, it in ipairs(ITEMS) do
			local o = load(it[1], it[2])
			if o then new[#new + 1] = o end
		end
		-- o jogador pode ter desligado o venom / trocado de personagem durante o carregamento
		if my ~= VO.token or not V.on or ch ~= player.Character then
			for _, o in ipairs(new) do o:Destroy() end
			return
		end
		VO.remove()
		VO.token = my
		for _, o in ipairs(ch:GetChildren()) do
			if o:IsA("Shirt") or o:IsA("Pants") or o:IsA("ShirtGraphic") then
				VO.saved[#VO.saved + 1] = { o, ch }
				o.Parent = nil
			elseif o:IsA("Accessory") and CLOTH_TYPE[o.AccessoryType.Name] then
				local h = o:FindFirstChild("Handle")
				if h then
					VO.layered[h] = h.Transparency
					h.Transparency = 1
				end
			end
		end
		for _, o in ipairs(new) do
			o.Parent = ch
			VO.added[#VO.added + 1] = o
		end
	end

	-- liga junto com o ;venom (depois do build, assim o traje novo não é pintado de preto)
	local origSet = V.set
	V.set = function(on)
		local was = V.on
		origSet(on)
		if on and V.on and not was then
			task.spawn(safeCall, function()
				VO.apply()
				-- máscara: mesmo módulo do ;spider (botão M + animação de vestir), só com outro id
				local M = Z.mask
				if V.on and M then
					VO.defaultMask = VO.defaultMask or M.id
					M.id, M.enabled, VO.maskOn = VENOM_MASK, true, true
					M.slot.Visible = true
					task.wait(0.5)
					if V.on and not M.on then safeCall(M.toggle) end
				end
			end)
		end
	end

	VO.dropMask = function()
		local M = Z.mask
		if not (VO.maskOn and M) then return end
		VO.maskOn = false
		M.destroy()
		if not Z.outfit.on then -- se o ;spider ligou logo depois, o botão M continua para ele
			M.enabled = false
			M.slot.Visible = false
		end
		if VO.defaultMask then M.id = VO.defaultMask end
	end

	-- desliga junto com o ;venom e devolve a roupa original
	local origDestroy = V.destroy
	V.destroy = function()
		VO.remove()
		VO.dropMask()
		origDestroy()
	end
	track(RunService.Heartbeat:Connect(function()
		if (#VO.added > 0 or #VO.saved > 0 or VO.maskOn) and not V.on then
			VO.remove()
			VO.dropMask()
		end
	end))
end

do
	local M, VO = Z.mask, Z.venomOutfit
	local baseToggle, baseStep, baseDestroy = M.toggle, M.step, M.destroy
	local BLACK = Color3.fromRGB(10, 10, 13)
	local WHITE = Color3.fromRGB(232, 234, 240)
	local EXP = 2.6
	local RINGS = { -1.3, -1.05, -0.8, -0.55, -0.3, -0.05, 0.2, 0.45, 0.7, 0.95, 1.2, 1.4 }
	local fx

	local function seg(t, a, b) return sm01((t - a) / (b - a)) end

	local function make(folder, class, color, mat)
		local p = Instance.new(class)
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
		p.Color, p.Material, p.Transparency = color, mat or Enum.Material.SmoothPlastic, 1
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Parent = folder
		return p
	end

	local function ball(folder, color, mat)
		local p = make(folder, "Part", color, mat)
		Instance.new("SpecialMesh", p).MeshType = Enum.MeshType.Sphere
		return p
	end

	local function headShape(head, h)
		local sz = head.Size
		local vis = sz
		local sm = head:FindFirstChildOfClass("SpecialMesh")
		if sm and not head:IsA("MeshPart") then
			vis = V3(math.min(sz.X, sz.Z), sz.Y, sz.Z) * sm.Scale
		end
		local lo, hi = -vis / 2, vis / 2
		if h and h:IsA("MeshPart") then
			local px, py, pz, r00, r01, r02, r10, r11, r12, r20, r21, r22 = head.CFrame:ToObjectSpace(h.CFrame):GetComponents()
			local hs = h.Size / 2
			local ex = math.abs(r00) * hs.X + math.abs(r01) * hs.Y + math.abs(r02) * hs.Z
			local ey = math.abs(r10) * hs.X + math.abs(r11) * hs.Y + math.abs(r12) * hs.Z
			local ez = math.abs(r20) * hs.X + math.abs(r21) * hs.Y + math.abs(r22) * hs.Z
			local lim = vis * 0.75
			lo = V3(
				math.max(math.min(lo.X, px - ex), -lim.X),
				math.max(math.min(lo.Y, py - ey), -lim.Y),
				math.max(math.min(lo.Z, pz - ez), -lim.Z)
			)
			hi = V3(
				math.min(math.max(hi.X, px + ex), lim.X),
				math.min(math.max(hi.Y, py + ey), lim.Y),
				math.min(math.max(hi.Z, pz + ez), lim.Z)
			)
		end
		return { lo = lo, hi = hi, ctr = (lo + hi) / 2, half = (hi - lo) / 2, s = vis.Y }
	end

	local function surf(shape, d)
		local hf = shape.half
		local tp = 1 - 0.14 * clamp(-d.Y, 0, 1)
		local hx, hy, hz = hf.X * tp, hf.Y, hf.Z * tp
		local ax, ay, az = math.abs(d.X) / hx, math.abs(d.Y) / hy, math.abs(d.Z) / hz
		local r = (ax ^ EXP + ay ^ EXP + az ^ EXP) ^ (-1 / EXP)
		local q = d * r
		local g = V3(
			math.sign(q.X) * (math.abs(q.X) / hx) ^ (EXP - 1) / hx,
			math.sign(q.Y) * (math.abs(q.Y) / hy) ^ (EXP - 1) / hy,
			math.sign(q.Z) * (math.abs(q.Z) / hz) ^ (EXP - 1) / hz
		)
		local n = g.Magnitude > 1e-4 and g.Unit or d
		return shape.ctr + q, n
	end

	local function newShell(folder, shape)
		local s = shape.s
		local list = {}
		local idx = 0
		local function add(d)
			idx += 1
			local lp, ln = surf(shape, d)
			local side = ln:Cross(V3(0, 1, 0))
			side = side.Magnitude > 0.05 and side.Unit or V3(1, 0, 0)
			local j = (idx * 0.618034) % 1
			list[#list + 1] = {
				p = ball(folder, BLACK, Enum.Material.Glass),
				lp = lp + ln * (0.03 * s),
				ln = ln,
				side = side,
				hn = clamp((lp.Y - shape.lo.Y) / (shape.hi.Y - shape.lo.Y), 0, 1),
				j = j,
				ph = j * 6.28,
				n0 = V3(lp.X * 0.38, shape.lo.Y - 0.12 * s, lp.Z * 0.38),
			}
		end
		for ri, pitch in ipairs(RINGS) do
			local cp = math.cos(pitch)
			local n = math.max(5, math.floor(2 * math.pi * cp / 0.33 + 0.5))
			for i = 0, n - 1 do
				local yaw = (i + 0.5 * (ri % 2)) / n * math.pi * 2 - math.pi
				add(V3(math.sin(yaw) * cp, math.sin(pitch), -math.cos(yaw) * cp))
			end
		end
		add(V3(0, 1, 0))
		add(V3(0, -1, 0))
		for _, sg in ipairs({ -1, 1 }) do
			local yaw, pitch = sg * 0.45, 0.14
			local d = V3(math.sin(yaw) * math.cos(pitch), math.sin(pitch), -math.cos(yaw) * math.cos(pitch))
			local lp, ln = surf(shape, d)
			list[#list + 1] = { p = ball(folder, WHITE, Enum.Material.Neon), lp = lp + ln * (0.05 * s), ln = ln, eye = sg }
		end
		return list
	end

	local function newPool(folder)
		local list = {}
		for i = 0, 8 do
			list[#list + 1] = { p = ball(folder, BLACK, Enum.Material.Glass), a = i / 9 * math.pi * 2 }
		end
		return list
	end

	local function flow(e, s, u)
		local sw = math.sin(u * math.pi)
		local pos = e.n0:Lerp(e.lp, sm01(u))
		return pos + e.ln * (sw * s * 0.26) + e.side * (math.sin(u * 5 + e.ph) * (1 - u) * sw * s * 0.4)
	end

	local function bead(e, head, s, u, vis, grow)
		local sw = math.sin(u * math.pi)
		local k = math.max((0.3 + 0.7 * sm01(u)) * grow, 0.02)
		local w = 0.3 * s * k
		e.p.Size = V3(w, w * (1 + 0.9 * sw), 0.17 * s * k)
		e.p.CFrame = head.CFrame * CFrame.new(flow(e, s, u)) * CFrame.lookAt(V3(), e.ln)
		e.p.Transparency = 1 - clamp(vis, 0, 1)
	end

	local function eye(e, head, s, a, vis)
		e.p.Size = V3(0.36, 0.15, 0.08) * s * math.max(a, 0.02)
		e.p.CFrame = head.CFrame * CFrame.new(e.lp) * CFrame.lookAt(V3(), e.ln) * CFrame.Angles(0, 0, e.eye * 0.45)
		e.p.Transparency = 1 - clamp(vis, 0, 1)
	end

	local function stepPool(head, amt, t)
		local shape = fx.shape
		local s = shape.s
		local y = shape.lo.Y - 0.12 * s
		for i, e in ipairs(fx.pool) do
			local wob = 1 + 0.2 * math.sin(t * 9 + i * 1.7)
			local pos = V3(math.sin(e.a) * 0.3 * s, y + 0.05 * s * math.sin(t * 7 + i), -math.cos(e.a) * 0.3 * s)
			e.p.Size = V3(0.36, 0.26, 0.36) * s * math.max(amt, 0.02) * wob
			e.p.CFrame = head.CFrame * CFrame.new(pos)
			e.p.Transparency = 1 - clamp(amt * 6, 0, 1)
		end
	end

	local function stepCover(head, t)
		local s = fx.shape.s
		local fade = seg(t, 1.45, 1.8)
		local grow = 1 - 0.35 * fade
		for _, e in ipairs(fx.shell) do
			if e.eye then
				local a = seg(t, 1.0, 1.12) * (1 + 0.45 * (1 - seg(t, 1.12, 1.4)))
				eye(e, head, s, a, seg(t, 1.0, 1.06) * (1 - fade))
			else
				local t0 = 0.05 + e.hn ^ 0.9 * 0.62 + e.j * 0.14
				local u = clamp((t - t0) / 0.5, 0, 1)
				local settle = 1
				if u >= 1 then
					local dt = t - t0 - 0.5
					settle = 1 + 0.12 * math.sin(dt * 16) * math.exp(-dt * 5)
				end
				bead(e, head, s, u, seg(u, 0, 0.12) * (1 - fade), grow * settle)
			end
		end
		stepPool(head, seg(t, 0, 0.2) * (1 - seg(t, 0.85, 1.35)), t)
	end

	local function stepReveal(head, t)
		local s = fx.shape.s
		local show = seg(t, 0, 0.12)
		for _, e in ipairs(fx.shell) do
			if e.eye then
				local a = (1 + 0.3 * (1 - seg(t, 0, 0.25))) * (1 - seg(t, 0.3, 0.55))
				eye(e, head, s, a, show * (1 - seg(t, 0.5, 0.56)))
			else
				local tr = 0.3 + (1 - e.hn) * 0.7 + e.j * 0.1
				local ul = clamp((t - tr) / 0.5, 0, 1)
				bead(e, head, s, 1 - ul, show * (1 - seg(ul, 0.85, 1)), 1)
			end
		end
		stepPool(head, seg(t, 0.45, 0.9) * (1 - seg(t, 1.5, 1.85)), t)
	end

	local function stop()
		if not fx then return end
		fx.folder:Destroy()
		fx = nil
	end

	local function startFx(mode, head, h)
		local folder = Instance.new("Folder")
		folder.Name = "VenomMaskFX"
		folder.Parent = newFolder()
		local shape = headShape(head, h)
		fx = { folder = folder, t = 0, mode = mode, shape = shape, shell = newShell(folder, shape), pool = newPool(folder) }
	end

	local function label()
		M.paintState()
	end

	M.destroy = function()
		stop()
		baseDestroy()
	end

	M.toggle = function()
		if not VO.maskOn then return baseToggle() end
		local ch, hum = charParts()
		if not M.enabled or not ch or M.dir ~= 0 then return end
		if P.engaged or Z.g or Cl.isOn() or hum.Sit then
			dbg("Pouse no chão para mexer na máscara")
			return
		end
		local head = ch:FindFirstChild("Head")
		if not head then return end
		if not M.on then
			local h = M.load()
			if not h then dbg("não consegui carregar a máscara") return end
			h.Transparency = 1
			h.Parent = ch
			local c0, c1 = M.fit(head, h)
			h.CFrame = head.CFrame * c0 * c1:Inverse()
			M.part = h
			startFx("cover", head, h)
			M.dir = 1
			playSound(Config.SoundPull, 1, 0.45)
		else
			if not M.part then return end
			local weld = M.part:FindFirstChild("MaskWeld")
			if weld then weld:Destroy() end
			M.part.Anchored = true
			startFx("reveal", head, M.part)
			M.dir = -1
			playSound(Config.SoundPull, 0.8, 0.7)
		end
		M.on = not M.on
		label()
	end

	M.step = function(dt)
		if not fx then return baseStep(dt) end
		local ch = charParts()
		local head = ch and ch:FindFirstChild("Head")
		local h = M.part
		if not (head and h and h.Parent) then M.destroy() return end
		local old = fx.t
		fx.t += dt
		local t = fx.t
		local c0, c1 = M.fit(head, h)
		h.CFrame = head.CFrame * c0 * c1:Inverse()

		local nx = 0
		if fx.mode == "cover" then
			nx = 12 * seg(t, 0.1, 0.5) * (1 - seg(t, 1.2, 1.7))
		else
			nx = 12 * seg(t, 0.8, 1.1) * (1 - seg(t, 1.5, 1.9))
		end
		if not Rig or Rig.ch ~= ch then Rig = buildRig(ch) end
		if Rig and Rig.J.neck then
			local j = Rig.J.neck
			j.Transform = j.Transform:Lerp(jointRot(j, angs(nx, 0, 0)), 0.85)
		end

		if fx.mode == "cover" then
			stepCover(head, t)
			h.Transparency = 1 - seg(t, 1.3, 1.5)
			if old < 1.15 and t >= 1.15 then playSound("rbxasset://sounds/swordslash.wav", 0.4, 0.5) end
			if t >= 0.95 then
				M.worn = true
				M.hideHead(ch)
			end
			if t >= 1.85 then
				local weld = Instance.new("Weld")
				weld.Name, weld.Part0, weld.Part1, weld.C0, weld.C1 = "MaskWeld", head, h, c0, c1
				weld.Parent = h
				h.Anchored, h.Transparency = false, 0
				M.dir = 0
				stop()
			end
		else
			stepReveal(head, t)
			h.Transparency = seg(t, 0.05, 0.25)
			if t < 0.6 then M.hideHead(ch) elseif old < 0.6 then M.showHead() end
			if t >= 1.9 then M.destroy() end
		end
	end
end

do
	local DC = Config.Drone
	-- v39: TAMANHO FINAL = DC.Scale (0.5). O nascimento continua em 0.14 (tamanho absoluto).
	-- SCL escala velocidades/distâncias; SQ escala o que depende de raiz (pulo e cadência dos passos).
	local SCL = DC.Scale
	local SQ = math.sqrt(SCL)
	local SC0 = 0.14 / SCL -- escala inicial RELATIVA (0.14 absoluto sempre)
	local HALF_PI = math.pi / 2
	local C_IDLE = Color3.fromRGB(90, 170, 255)
	local C_MON = Color3.fromRGB(255, 62, 52)
	local C_CTL = Color3.fromRGB(86, 255, 156)
	local C_WARN = Color3.fromRGB(255, 184, 28)
	local RED = Color3.fromRGB(214, 62, 40)
	local RED_DARK = Color3.fromRGB(122, 24, 26)
	local CREAM = Color3.fromRGB(238, 212, 190)
	local BLACK = Color3.fromRGB(18, 17, 22)
	local GUN = Color3.fromRGB(32, 36, 50)
	local RIB = Color3.fromRGB(74, 84, 108)
	local ORANGE = Color3.fromRGB(232, 104, 46)
	local ORANGE_HI = Color3.fromRGB(255, 176, 96)
	local ORANGE_DK = Color3.fromRGB(142, 48, 28)
	local LENS = Color3.fromRGB(122, 142, 170)
	local L1, L2 = 1.35, 2.0

	local D, Tg = nil, nil
	local S = {}
	local viewMode = 1
	local errN = 0
	local ui = {}
	local hud = {}
	local hudGui, panel

	local function lerp(a, b, k) return a + (b - a) * k end
	local function angLerp(a, b, k)
		local d = (b - a + math.pi) % (2 * math.pi) - math.pi
		return a + d * k
	end
	local function easeOutBack(x)
		local c1, c3 = 1.70158, 2.70158
		return 1 + c3 * (x - 1) ^ 3 + c1 * (x - 1) ^ 2
	end
	local function mk(class, props, parent)
		local o = Instance.new(class)
		for k, v in pairs(props) do o[k] = v end
		o.Parent = parent
		return o
	end
	local function dirAngles(v)
		local m = v.Magnitude
		if m < 1e-4 then return S.yaw or 0, S.pitch or 0 end
		local u = v / m
		return atan2(-u.X, -u.Z), math.asin(clamp(u.Y, -1, 1))
	end
	local function lookOf(yaw, pitch)
		local cp = cos(pitch)
		return V3(-sin(yaw) * cp, sin(pitch), -cos(yaw) * cp)
	end

	local function newPart(size, color, mat, kind)
		local p = Instance.new("Part")
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Massless = true
		p.CastShadow = false
		p.Size = size
		p.Color = color
		p.Material = mat or Enum.Material.SmoothPlastic
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		if kind == "ball" then
			local m = Instance.new("SpecialMesh")
			m.MeshType = Enum.MeshType.Sphere
			m.Parent = p
		elseif kind == "cyl" then
			p.Shape = Enum.PartType.Cylinder
		end
		return p
	end

	local function build()
		local model = Instance.new("Model")
		model.Name = "SpiderDrone_JXz"
		local list, cores = {}, {}
		local function B(size, color, mat, kind, g, pos, rot)
			local p = newPart(size, color, mat, kind)
			p.Parent = model
			list[#list + 1] = { p = p, g = g, pos = pos or V3(0, 0, 0), rot = rot or CFrame.new(), size = size }
			return p
		end

		local abd = B(V3(1.7, 1.45, 1.95), RED, nil, "ball", 0, V3(0, 0.18, 0.4))
		abd.Reflectance = 0.06
		B(V3(1.5, 1.2, 1.1), RED_DARK, nil, "ball", 0, V3(0, 0.22, 0.85))

		local C0 = V3(0, 0.18, 0.4)
		local R0 = V3(0.86, 0.735, 0.99)
		local n0 = V3(0, 0.8, -0.6).Unit
		local ax = n0:Cross(V3(1, 0, 0)).Unit
		local ay = n0:Cross(ax)
		local function surf(theta, phi)
			local u = n0 * cos(theta) + (ax * cos(phi) + ay * sin(phi)) * sin(theta)
			return C0 + V3(u.X * R0.X, u.Y * R0.Y, u.Z * R0.Z)
		end
		local function seg(a, b)
			local len = (b - a).Magnitude
			if len < 0.02 then return end
			B(V3(0.035, 0.035, len + 0.01), BLACK, nil, nil, 0, (a + b) * 0.5, CFrame.lookAt(V3(0, 0, 0), b - a))
		end
		for k = 0, 4 do
			local phi = k * (2 * math.pi / 5)
			for j = 0, 3 do
				seg(surf(j * 0.4, phi), surf((j + 1) * 0.4, phi))
			end
		end
		for _, th in ipairs({ 0.6, 1.15 }) do
			for k = 0, 9 do
				seg(surf(th, k * (2 * math.pi / 10)), surf(th, (k + 1) * (2 * math.pi / 10)))
			end
		end

		local FC, FR = V3(0, -0.14, -0.5), V3(0.65, 0.5, 0.5)
		local face = B(V3(1.3, 1.0, 1.0), CREAM, nil, "ball", 0, FC)
		B(V3(0.62, 0.26, 0.34), BLACK, nil, "ball", 0, V3(0, -0.5, -0.92))
		B(V3(0.12, 0.3, 0.12), BLACK, nil, "ball", 0, V3(-0.17, -0.62, -1.0), CFrame.Angles(0.3, 0, -0.2))
		B(V3(0.12, 0.3, 0.12), BLACK, nil, "ball", 0, V3(0.17, -0.62, -1.0), CFrame.Angles(0.3, 0, 0.2))

		local eyeDefs = { { 0.18, 0.2, 18, 0.27, 0.42 }, { 0.38, 0.0, 38, 0.30, 0.50 }, { 0.5, -0.2, 58, 0.2, 0.34 } }
		for _, e in ipairs(eyeDefs) do
			for _, sd in ipairs({ -1, 1 }) do
				local dx, dy = e[1] * sd, e[2]
				local q = 1 - (dx / FR.X) ^ 2 - (dy / FR.Y) ^ 2
				if q > 0.02 then
					local pz = FC.Z - FR.Z * math.sqrt(q)
					local pos = V3(FC.X + dx, FC.Y + dy, pz)
					local nrm = V3(dx / (FR.X * FR.X), dy / (FR.Y * FR.Y), (pz - FC.Z) / (FR.Z * FR.Z)).Unit
					local base = CFrame.lookAt(V3(0, 0, 0), nrm) * CFrame.Angles(0, 0, sd * rad(e[3]))
					local w, h = e[4], e[5]
					B(V3(w + 0.07, h + 0.07, 0.1), BLACK, nil, "ball", 0, pos, base)
					local lens = B(V3(w * 0.84, h * 0.88, 0.11), LENS, Enum.Material.Metal, "ball", 0, pos + nrm * 0.02, base)
					lens.Reflectance = 0.25
					local core = B(V3(w * 0.5, h * 0.58, 0.11), C_IDLE, Enum.Material.Neon, "ball", 0, pos + nrm * 0.045, base)
					core.Transparency = 0.1
					cores[#cores + 1] = core
					local gl = B(V3(w * 0.17, h * 0.15, 0.1), Color3.new(1, 1, 1), nil, "ball", 0, pos + nrm * 0.07 + base:VectorToWorldSpace(V3(-w * 0.18, h * 0.22, 0)), base)
					gl.Transparency = 0.15
				end
			end
		end

		local disc = B(V3(0.08, 0.9, 0.9), C_IDLE, Enum.Material.Neon, "cyl", 0, V3(0, -0.6, 0.35), CFrame.Angles(0, 0, HALF_PI))
		disc.Transparency = 0.4
		local light = Instance.new("PointLight")
		light.Brightness = 0.9
		light.Range = 9
		light.Color = C_IDLE
		light.Parent = face

		local zs = { -0.5, -0.12, 0.3, 0.72 }
		local footZ = { -1.9, -0.85, 0.55, 1.75 }
		local footX = { 1.95, 2.45, 2.45, 1.95 }
		local footY = { -0.1, -0.65, -0.65, -0.15 }
		local legs = {}
		local gi = 0
		for i = 1, 4 do
			for _, sd in ipairs({ -1, 1 }) do
				gi = gi + 1
				local gU, gL = gi, gi + 8
				B(V3(0.34, 0.34, 0.34), GUN, nil, "ball", 0, V3(sd * 0.62, 0.1, zs[i]))
				B(V3(L1, 0.2, 0.2), GUN, nil, "cyl", gU, V3(0, 0, 0))
				for k = 0, 4 do
					B(V3(0.075, 0.32, 0.32), RIB, nil, "cyl", gU, V3(-L1 / 2 + L1 * (0.1 + 0.2 * k), 0, 0))
				end
				B(V3(0.3, 0.3, 0.3), GUN, nil, "ball", gU, V3(L1 / 2, 0, 0))
				B(V3(L2 * 1.08, 0.4, 0.17), ORANGE, nil, "ball", gL, V3(-L2 * 0.05, 0, 0))
				B(V3(L2 * 0.7, 0.12, 0.19), ORANGE_HI, nil, "ball", gL, V3(0, 0.1, 0))
				B(V3(L2 * 0.6, 0.12, 0.19), ORANGE_DK, nil, "ball", gL, V3(L2 * 0.05, -0.11, 0))
				B(V3(0.14, 0.34, 0.34), GUN, nil, "cyl", gL, V3(-L2 * 0.28, 0, 0))
				legs[gi] = {
					gU = gU,
					gL = gL,
					sd = sd,
					i = i,
					hip = V3(sd * 0.62, 0.1, zs[i]),
					rest = V3(sd * footX[i], footY[i], footZ[i]),
					folded = V3(sd * 0.95, 0.75, zs[i] * 0.8),
					pole = V3(sd * 0.55, 1, i <= 2 and -0.3 or 0.3).Unit,
					phase = gi * 1.7,
					grp = (i + (sd > 0 and 1 or 0)) % 2,
				}
			end
		end

		-- contorno preto em volta do mini bot (efeito 2D / cartoon)
		local outline = mk("Highlight", {
			Name = "SpiderDroneOutline_JXz",
			Adornee = model,
			FillTransparency = 1,
			OutlineColor = Color3.new(0, 0, 0),
			OutlineTransparency = 0,
			DepthMode = Enum.HighlightDepthMode.Occluded,
		}, model)
		return { model = model, outline = outline, list = list, cores = cores, disc = disc, light = light, face = face, legs = legs, abd = abd }
	end

	local function legIK(Hp, Fp, a1, a2, pole)
		local v = Fp - Hp
		local d = v.Magnitude
		local dmax = (a1 + a2) * 0.998
		local dmin = math.abs(a1 - a2) + 0.05
		local dir
		if d < 1e-4 then
			dir = V3(0, 1, 0)
			d = dmin
		else
			dir = v / d
		end
		if d > dmax then d = dmax end
		if d < dmin then d = dmin end
		Fp = Hp + dir * d
		local a = (a1 * a1 - a2 * a2 + d * d) / (2 * d)
		local h = math.sqrt(math.max(a1 * a1 - a * a, 0))
		local po = pole - dir * pole:Dot(dir)
		if po.Magnitude < 1e-3 then po = dir:Cross(V3(0, 0, 1)) end
		if po.Magnitude < 1e-3 then po = V3(1, 0, 0) end
		return Hp + dir * a + po.Unit * h, Fp
	end

	local function segFrame(a, b, upRef)
		local dir = (b - a)
		local up = upRef
		if dir.Magnitude > 1e-4 and math.abs(dir.Unit:Dot(upRef)) > 0.98 then up = V3(0, 1, 0) end
		if dir.Magnitude > 1e-4 and math.abs(dir.Unit:Dot(up)) > 0.98 then up = V3(1, 0, 0) end
		return CFrame.lookAt((a + b) * 0.5, b, up) * CFrame.Angles(0, HALF_PI, 0)
	end

	local function chestPoint(ch, hrp)
		local tor = ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso") or hrp
		return tor.CFrame:PointToWorldSpace(V3(0, tor.Size.Y * 0.12, -tor.Size.Z * 0.5 - 0.1))
	end

	local function homePoint(hrp, t)
		local cf = hrp.CFrame
		local bob = sin(t * 1.8) * 0.18
		return cf.Position + cf.RightVector * DC.HoverSide + V3(0, DC.HoverUp + bob, 0) - cf.LookVector * DC.HoverBack
	end

	local function paramsFor(withTarget)
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		rp.RespectCanCollide = true
		local f = { player.Character }
		if D then f[#f + 1] = D.model end
		if withTarget and Tg and Tg.model then f[#f + 1] = Tg.model end
		rp.FilterDescendantsInstances = f
		return rp
	end

	local function tgPos()
		if not Tg or not Tg.part or not Tg.part.Parent then return nil end
		if Tg.hum then
			if Tg.hum.Health <= 0 then return nil end
			return Tg.part.Position
		end
		return Tg.part.CFrame:PointToWorldSpace(Tg.off)
	end

	local function clearTarget()
		if Tg then
			local old = Tg
			pcall(function() if old.hl then old.hl:Destroy() end end)
			pcall(function() if old.tag then old.tag.gui:Destroy() end end)
		end
		Tg = nil
		if D then D.rpT = nil end
	end

	local function setTarget(info)
		clearTarget()
		Tg = info
		if info.model then
			info.hl = mk("Highlight", {
				Adornee = info.model,
				FillTransparency = 1,
				OutlineColor = C_MON,
				OutlineTransparency = 0,
				DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
			}, info.model)
		end
		-- caixa do alvo: acompanha o tamanho real do alvo na tela (atualizada todo frame)
		local g = mk("ScreenGui", { Name = "AlvoDrone", ResetOnSpawn = false, DisplayOrder = 65, IgnoreGuiInset = true }, getGuiParent())
		pcall(function() g.ScreenInsets = Enum.ScreenInsets.None end)
		local box = mk("Frame", {
			Size = UDim2.fromOffset(54, 54),
			BackgroundTransparency = 1,
			Visible = false,
		}, g)
		local st = mk("UIStroke", { Color = C_MON, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, box)
		mk("UICorner", { CornerRadius = UDim.new(0, 6) }, box)
		local nm = mk("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0),
			Size = UDim2.fromOffset(170, 16),
			BackgroundTransparency = 1,
			Font = Enum.Font.Bangers,
			TextSize = 13,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextStrokeTransparency = 0.5,
			Text = string.upper(info.name),
			Visible = false,
		}, g)
		local inf = mk("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0),
			Size = UDim2.fromOffset(170, 14),
			BackgroundTransparency = 1,
			Font = Enum.Font.Bangers,
			TextSize = 12,
			TextColor3 = C_MON,
			TextStrokeTransparency = 0.5,
			Text = "",
			Visible = false,
		}, g)
		info.tag = { gui = g, stroke = st, name = nm, info = inf, box = box }
		if D then D.rpT = paramsFor(true) end
	end

	local function updateTag(owner)
		if not Tg or not Tg.tag then return end
		local tp = tgPos()
		if not tp then return end
		local dist = math.floor((tp - owner).Magnitude + 0.5)
		local txt
		if Tg.hum then
			local mx = Tg.hum.MaxHealth
			local hp = mx > 0 and Tg.hum.Health / mx or 0
			txt = string.format("%d st  |  HP %d%%", dist, math.floor(hp * 100 + 0.5))
		else
			txt = string.format("%d st", dist)
		end
		local col = (S.sees == false or S.far) and C_WARN or C_MON
		Tg.tag.info.Text = txt
		Tg.tag.info.TextColor3 = col
		Tg.tag.stroke.Color = col
		if Tg.hl then Tg.hl.OutlineColor = col end
	end

	local function updateBox()
		local tg = Tg and Tg.tag
		if not tg then return end
		local cam = Workspace.CurrentCamera
		local function hide()
			tg.box.Visible, tg.name.Visible, tg.info.Visible = false, false, false
		end
		if not cam then return hide() end
		local cf, size
		if Tg.model and Tg.model.Parent then
			local ok, c, sz = pcall(function() return Tg.model:GetBoundingBox() end)
			if ok then cf, size = c, sz end
		end
		if not cf and Tg.part and Tg.part.Parent then cf, size = Tg.part.CFrame, Tg.part.Size end
		if not cf then return hide() end
		local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
		local h = size / 2
		for sx = -1, 1, 2 do
			for sy = -1, 1, 2 do
				for sz = -1, 1, 2 do
					local v, onScreen = cam:WorldToViewportPoint(cf:PointToWorldSpace(V3(h.X * sx, h.Y * sy, h.Z * sz)))
					if v.Z <= 0 then return hide() end
					if v.X < minX then minX = v.X end
					if v.X > maxX then maxX = v.X end
					if v.Y < minY then minY = v.Y end
					if v.Y > maxY then maxY = v.Y end
				end
			end
		end
		local pad = 4
		local w = math.max(maxX - minX + pad * 2, 28)
		local hh = math.max(maxY - minY + pad * 2, 28)
		local cx, cy = (minX + maxX) / 2, (minY + maxY) / 2
		tg.box.Position = UDim2.fromOffset(cx - w / 2, cy - hh / 2)
		tg.box.Size = UDim2.fromOffset(w, hh)
		tg.name.Position = UDim2.fromOffset(cx, cy + hh / 2 + 2)
		tg.info.Position = UDim2.fromOffset(cx, cy + hh / 2 + 18)
		tg.box.Visible, tg.name.Visible, tg.info.Visible = true, true, true
	end

	local function findHum(inst)
		local m = inst
		while m and m ~= Workspace do
			if m:IsA("Model") then
				local h = m:FindFirstChildOfClass("Humanoid")
				if h then return m, h end
			end
			m = m.Parent
		end
		return nil, nil
	end

	local function infoFromModel(m, h)
		local part = m:FindFirstChild("Head") or m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart")
		if not part then return nil end
		local pl = Players:GetPlayerFromCharacter(m)
		return { model = m, hum = h, part = part, name = pl and pl.DisplayName or m.Name }
	end

	local function pickRay()
		local cam = Workspace.CurrentCamera
		local vp = cam.ViewportSize
		local pt
		if Dr.ctrl or (UIS.TouchEnabled and not UIS.KeyboardEnabled) then
			pt = Vector2.new(vp.X / 2, vp.Y / 2)
		else
			pt = UIS:GetMouseLocation()
		end
		return cam:ViewportPointToRay(pt.X, pt.Y)
	end

	local function pickTarget()
		local ray = pickRay()
		local ignore = { player.Character }
		if D then ignore[#ignore + 1] = D.model end
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		rp.RespectCanCollide = false
		local res
		for _ = 1, 8 do
			rp.FilterDescendantsInstances = ignore
			res = Workspace:Raycast(ray.Origin, ray.Direction * DC.PickRange, rp)
			if res and res.Instance.Transparency >= 0.98 and not res.Instance:IsA("Terrain") then
				ignore[#ignore + 1] = res.Instance
			else
				break
			end
		end
		if res then
			local m, h = findHum(res.Instance)
			if m and h and m ~= player.Character and h.Health > 0 then
				local info = infoFromModel(m, h)
				if info then return info end
			end
		end
		local best, bestAng
		for _, h in ipairs(Workspace:GetDescendants()) do
			if h:IsA("Humanoid") and h.Health > 0 and h.Parent and h.Parent ~= player.Character then
				local m = h.Parent
				local pp = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChild("Head") or m.PrimaryPart
				if pp and pp:IsA("BasePart") then
					local v = pp.Position - ray.Origin
					local dist = v.Magnitude
					if dist > 1 and dist < DC.PickRange then
						local ang = deg(math.acos(clamp(v.Unit:Dot(ray.Direction), -1, 1)))
						if ang < DC.AssistAngle and (not bestAng or ang < bestAng) then
							best, bestAng = h, ang
						end
					end
				end
			end
		end
		if best then
			local info = infoFromModel(best.Parent, best)
			if info then return info end
		end
		if res and res.Instance and not res.Instance:IsA("Terrain") then
			return {
				part = res.Instance,
				off = res.Instance.CFrame:PointToObjectSpace(res.Position),
				name = res.Instance.Name,
			}
		end
		return nil
	end

	local function castSphere(p, dir, len)
		local R = DC.Radius * (S.scale or 1)
		local ok, res = pcall(Workspace.Spherecast, Workspace, p, R, dir * len, D.rp)
		if ok then
			if not res then return nil end
			if res.Distance < 0.001 and res.Normal.Magnitude < 0.01 then return nil end
			return { dist = res.Distance, normal = res.Normal }
		end
		local r = Workspace:Raycast(p, dir * (len + R), D.rp)
		if r then return { dist = math.max(r.Distance - R, 0), normal = r.Normal } end
		return nil
	end

	local function moveClip(p, d)
		local len = d.Magnitude
		if len < 1e-5 then return p, nil end
		local dir = d / len
		local res = castSphere(p, dir, len)
		if not res then return p + d, nil end
		local allow = math.max(res.dist - 0.02, 0)
		local np = p + dir * allow
		local rem = len - allow
		local n = res.normal
		local slide = dir * rem
		slide = slide - n * slide:Dot(n)
		local len2 = slide.Magnitude
		if len2 > 1e-4 then
			local dir2 = slide / len2
			local res2 = castSphere(np, dir2, len2)
			if res2 then
				np = np + dir2 * math.max(res2.dist - 0.02, 0)
			else
				np = np + slide
			end
		end
		return np, n
	end


	-- ======================= MODO CAMINHADA =======================
	local W = {}
	function W.groundAt(p, sc)
		if not D then return nil end
		local r = Workspace:Raycast(p + V3(0, 0.6 * sc, 0), V3(0, -(DC.BodyHeight * sc + 14 * sc), 0), D.rp)
		if r then return r.Position.Y, r.Normal end
		return nil
	end

	function W.baseRot()
		local up = S.up
		if up.Y > 0.9999 then return CFrame.Angles(0, S.yaw, 0) end
		local fw = S.fwdV - up * S.fwdV:Dot(up)
		if fw.Magnitude < 1e-3 then
			fw = V3(-sin(S.yaw), 0, -cos(S.yaw))
			fw = fw - up * fw:Dot(up)
		end
		if fw.Magnitude < 1e-3 then fw = V3(1, 0, 0) - up * up.X end
		fw = fw.Unit
		return CFrame.fromMatrix(V3(0, 0, 0), fw:Cross(up).Unit, up)
	end

	function W.enterCling(n)
		S.cling = true
		S.noSurf = 0
		S.grounded = false
		S.vy = 0
		S.upGoal = n
		S.fi = false
		local f = V3(0, 1, 0) - n * n.Y
		if f.Magnitude < 0.2 then f = S.fwdV - n * S.fwdV:Dot(n) end
		if f.Magnitude > 1e-3 then S.fwdV = f.Unit end
	end

	function W.clingExit(grounded)
		S.cling = false
		S.upGoal = V3(0, 1, 0)
		S.grounded = grounded
		S.fi = false
		S.vy = 0
		S.clingCd = 0.35
		S.lastSafe = nil
		local fv = V3(S.fwdV.X, 0, S.fwdV.Z)
		if fv.Magnitude > 0.05 then
			fv = fv.Unit
			S.yaw = atan2(-fv.X, -fv.Z)
		end
	end

	local function rotUp(de, para, alpha, reserva)
		local ang = math.acos(clamp(de:Dot(para), -1, 1))
		if ang < 1e-4 then return CFrame.identity end
		local eixo = de:Cross(para)
		if eixo.Magnitude < 1e-4 then eixo = reserva end
		return CFrame.fromAxisAngle(eixo.Unit, ang * alpha)
	end

	function W.camRot()
		if not S.camSurf then return CFrame.fromEulerAnglesYXZ(S.cpitch, S.cyaw, 0) end
		return CFrame.fromMatrix(V3(0, 0, 0), S.cf:Cross(S.cu), S.cu) * CFrame.Angles(S.cpitch, 0, 0)
	end

	function W.camSync(dt)
		local ug = S.upGoal
		if not S.camSurf then
			if (ug - V3(0, 1, 0)).Magnitude < 0.002 then return end
			S.camSurf = true
			S.cu = V3(0, 1, 0)
			S.cf = V3(-sin(S.cyaw), 0, -cos(S.cyaw))
		end
		local rot = rotUp(S.cu, ug, clamp(dt * 7, 0, 1), S.cf:Cross(S.cu))
		S.cu = rot:VectorToWorldSpace(S.cu).Unit
		local f2 = rot:VectorToWorldSpace(S.cf)
		f2 = f2 - S.cu * f2:Dot(S.cu)
		if f2.Magnitude > 1e-3 then S.cf = f2.Unit end
		if not S.cling then
			local hx = V3(S.cf.X, 0, S.cf.Z)
			if hx.Magnitude > 0.2 then S.cyaw = atan2(-hx.X, -hx.Z) end
			if (S.cu - V3(0, 1, 0)).Magnitude < 0.003 then S.camSurf = false end
		end
	end

	function W.stick()
		if W.ctl == nil then
			W.ctl = false
			pcall(function()
				local ps = player:FindFirstChild("PlayerScripts")
				local pm = ps and ps:FindFirstChild("PlayerModule")
				if pm then W.ctl = require(pm):GetControls() end
			end)
		end
		if not W.ctl then return nil end
		local ok, v = pcall(function() return W.ctl:GetMoveVector() end)
		if ok and typeof(v) == "Vector3" then return v end
		return nil
	end

	function W.clingMove(dt, wish, spd, hrp)
		local sc = S.scale
		local H = DC.BodyHeight * sc
		local up = S.upGoal
		local pos = S.pos
		local before = pos
		local tw = wish - up * wish:Dot(up)
		local mag = math.min(tw.Magnitude, 1)
		local d = tw.Magnitude > 1e-3 and tw.Unit or nil
		if d then
			local passo = spd * mag * dt
			local reach = H * 0.8 + passo
			local wall = Workspace:Raycast(pos, d * reach, D.rp) or Workspace:Raycast(pos - up * (H * 0.7), d * reach, D.rp)
			if wall and wall.Normal:Dot(up) < 0.7 then
				up = wall.Normal
				pos = wall.Position + up * H
				S.upGoal = up
				if up.Y > 0.85 then
					S.pos = pos
					W.clingExit(true)
					return
				end
			else
				pos = pos + d * passo
			end
			S.cvel = d * (spd * mag)
		else
			S.cvel = V3(0, 0, 0)
		end
		local chao = Workspace:Raycast(pos, -up * (H * 1.45), D.rp)
		if not chao and d then
			local quina = Workspace:Raycast(pos - up * (H * 1.25) + d * (H * 0.1), -d * (H * 1.3), D.rp)
			if quina then
				up = quina.Normal
				pos = quina.Position + up * H
				S.upGoal = up
				chao = quina
			end
		end
		if chao then
			local n = chao.Normal
			pos = pos:Lerp(chao.Position + n * H, clamp(dt * 20, 0, 1))
			S.pos = pos
			S.noSurf = 0
			if n.Y > 0.85 then
				W.clingExit(true)
				return
			end
			S.upGoal = n
		else
			S.noSurf = (S.noSurf or 0) + dt
			S.pos = before
			S.cvel = V3(0, 0, 0)
			if S.noSurf > 0.35 then
				W.clingExit(false)
				return
			end
		end
		local ug = S.upGoal
		local fv = S.fwdV
		if S.cvel.Magnitude > 0.3 * SCL then fv = fv:Lerp(S.cvel.Unit, clamp(dt * 10, 0, 1)) end
		fv = fv - ug * fv:Dot(ug)
		if fv.Magnitude > 1e-3 then S.fwdV = fv.Unit end
		local hx = V3(S.fwdV.X, 0, S.fwdV.Z)
		if hx.Magnitude > 0.3 then S.yaw = atan2(-hx.X, -hx.Z) end
		S.pitch = 0
	end

	function W.flat(p, d)
		local len = d.Magnitude
		if len < 1e-5 then return p, nil end
		local dir = d / len
		local hit = castSphere(p, dir, len)
		if not hit then return p + d, nil end
		local n = hit.normal
		if n.Y >= 0.7 then return moveClip(p, d) end
		local go = math.max(hit.dist - 0.02, 0)
		local np = p + dir * go
		local nh = V3(n.X, 0, n.Z)
		if nh.Magnitude > 0.05 then
			nh = nh.Unit
			local sl = dir * (len - go)
			sl = sl - nh * sl:Dot(nh)
			sl = V3(sl.X, 0, sl.Z)
			local l2 = sl.Magnitude
			if l2 > 1e-4 then
				local h2 = castSphere(np, sl / l2, l2)
				np = np + (sl / l2) * (h2 and math.max(h2.dist - 0.02, 0) or l2)
			end
		end
		return np, n
	end

	function W.move(p, d)
		local np, n = W.flat(p, d)
		if n and S.grounded and n.Y < 0.7 and (S.clingCd or 0) <= 0 and d.Magnitude > 1e-4 then
			W.enterCling(n)
		end
		return np, n
	end

	function W.homeGround(hrp, sc)
		local cf = hrp.CFrame
		local base = cf.Position + cf.RightVector * DC.HoverSide * 1.2 - cf.LookVector * (DC.HoverBack + 1.4)
		local r = Workspace:Raycast(V3(base.X, hrp.Position.Y, base.Z), V3(0, -60, 0), D.rp)
		local gy = r and r.Position.Y or (hrp.Position.Y - 3)
		return V3(base.X, gy + DC.BodyHeight * sc, base.Z), gy
	end

	function W.footTarget(flat, leg, sc, lead)
		local up = S.up
		local p = flat:PointToWorldSpace(V3(leg.rest.X, 0, leg.rest.Z) * sc) + lead
		local r = Workspace:Raycast(p + up * (0.5 * sc), -up * (DC.BodyHeight * sc + 5 * sc), D.rp)
		if r then return r.Position + up * (0.04 * sc) end
		return p - up * (DC.BodyHeight * sc * 0.6)
	end

	-- patas plantadas no chão: cada pata só dá um passo quando estica demais
	function W.walkFeet(dt, sc, planar)
		local flat = CFrame.new(S.pos) * W.baseRot()
		local legs = D.legs
		local zero = V3(0, 0, 0)
		if not S.fi then
			S.fi = true
			for _, leg in ipairs(legs) do
				leg.fw = W.footTarget(flat, leg, sc, zero)
				leg.stepT = nil
			end
		end
		local spd = planar.Magnitude / SCL -- velocidade normalizada pro tamanho 1
		local lead = planar * 0.16
		local stepTime = clamp(DC.StepTime - spd * 0.0018, 0.09, DC.StepTime) * SQ -- pernas menores = passos mais rápidos
		local stepLen = DC.StepLength * sc
		local active = { [0] = 0, [1] = 0 }
		for _, leg in ipairs(legs) do
			if leg.stepT then active[leg.grp] = active[leg.grp] + 1 end
		end
		local sumAll, sumF, sumB, nF, nB = 0, 0, 0, 0, 0
		for _, leg in ipairs(legs) do
			if leg.stepT then
				leg.stepT = leg.stepT + dt / stepTime
				local u = clamp(leg.stepT, 0, 1)
				leg.fw = leg.from:Lerp(leg.to, sm01(u)) + S.up * (sin(u * math.pi) * DC.StepLift * sc * (0.6 + clamp(spd / 20, 0, 0.8)))
				if leg.stepT >= 1 then
					leg.fw = leg.to
					leg.stepT = nil
					active[leg.grp] = active[leg.grp] - 1
				end
			else
				local want = W.footTarget(flat, leg, sc, lead)
				local d = want - leg.fw
				local dh = (d - S.up * d:Dot(S.up)).Magnitude
				if dh > stepLen * 1.9 or (dh > stepLen and active[1 - leg.grp] == 0) then
					leg.stepT = 0
					leg.from = leg.fw
					leg.to = want
					active[leg.grp] = active[leg.grp] + 1
				end
			end
			local y = leg.stepT and leg.to.Y or leg.fw.Y
			sumAll = sumAll + y
			if leg.i <= 2 then
				sumF, nF = sumF + y, nF + 1
			else
				sumB, nB = sumB + y, nB + 1
			end
		end
		S.footY = sumAll / #legs
		local slopeT = (S.up.Y > 0.99) and atan2((sumF / nF) - (sumB / nB), 2.5 * sc) or 0
		S.slopeP = lerp(S.slopeP or 0, clamp(slopeT, -0.55, 0.55), clamp(dt * 8, 0, 1))
	end

	-- gravidade, pulo, agachar e ajuste de altura ao terreno
	function W.walkVertical(dt, hrp)
		S.clingCd = math.max(0, (S.clingCd or 0) - dt)
		local sc = S.scale
		local H = DC.BodyHeight * sc * (1 - 0.38 * (S.crouch or 0))
		local gy = W.groundAt(S.pos, sc)
		if S.grounded then
			if S.jumpReq then
				S.vy = DC.JumpPower * SQ
				S.grounded = false
			elseif not gy or (S.pos.Y - H - gy) > 2.5 * sc then
				S.grounded = false
				S.vy = 0
			else
				local want = (S.footY or gy) + H
				local ny = lerp(S.pos.Y, want, clamp(dt * (want > S.pos.Y and 26 or 14), 0, 1))
				S.pos = moveClip(S.pos, V3(0, ny - S.pos.Y, 0))
			end
		end
		S.jumpReq = false
		if not S.grounded then
			S.vy = S.vy - Workspace.Gravity * dt
			local want = V3(0, S.vy * dt, 0)
			local np = moveClip(S.pos, want)
			if S.vy > 0 and (np.Y - S.pos.Y) < want.Y - 1e-3 then S.vy = 0 end
			S.pos = np
			local gy2 = W.groundAt(S.pos, sc)
			if gy2 and S.vy <= 0 and (S.pos.Y - H) <= gy2 + 0.05 then
				S.pos = V3(S.pos.X, gy2 + H, S.pos.Z)
				S.vy = 0
				S.grounded = true
				S.fi = false
			end
			if S.pos.Y < Workspace.FallenPartsDestroyHeight + 50 then
				S.pos = (W.homeGround(hrp, sc)) + V3(0, 2, 0)
				S.vy = 0
				S.skipVel = true
			end
		end
	end

	-- IA: segue você ou persegue o alvo, sempre a pé
	function W.walkAI(dt, hrp, cf, t)
		local sc = S.scale
		local tp = tgPos()
		if Tg and not tp then
			dbg("Alvo perdido. Mini bot voltou pra você.")
			clearTarget()
		end
		local owner = hrp.Position
		local desired, vmax, wantYaw, wantPitch, rate
		S.far = false
		if Tg and tp then
			S.orbit = S.orbit + DC.OrbitSpeed * dt * 0.6
			local R = DC.WalkOrbitRadius * SCL
			desired = V3(tp.X + cos(S.orbit) * R, 0, tp.Z + sin(S.orbit) * R)
			local off = V3(desired.X - owner.X, 0, desired.Z - owner.Z)
			if off.Magnitude > DC.Range then
				local u = off.Unit
				desired = V3(owner.X + u.X * DC.Range, 0, owner.Z + u.Z * DC.Range)
				S.far = true
			end
			vmax = DC.WalkChase * SCL
			wantYaw, wantPitch = dirAngles(tp - S.pos)
			wantPitch = clamp(wantPitch, -0.3, 0.45)
			rate = 9
		else
			desired = (W.homeGround(hrp, sc))
			vmax = DC.WalkFollow * SCL
			rate = 8
		end
		if S.cling then
			local gp = (Tg and tp) and V3(desired.X, tp.Y, desired.Z) or desired
			local v = gp - S.pos
			local dd = v.Magnitude
			if dd > DC.WalkTeleport then
				S.pos = (W.homeGround(hrp, sc)) + V3(0, 1.5, 0)
				S.skipVel = true
				W.clingExit(false)
				return wantYaw, wantPitch, rate
			end
			local wv = dd > 0.35 * SCL and v.Unit or V3(0, 0, 0)
			W.clingMove(dt, wv, math.min(vmax, dd * 4.5), hrp)
			return nil, nil, rate
		end
		local to = V3(desired.X - S.pos.X, 0, desired.Z - S.pos.Z)
		local dist = to.Magnitude
		if dist > DC.WalkTeleport then
			S.pos = (W.homeGround(hrp, sc)) + V3(0, 1.5, 0)
			S.grounded, S.vy, S.fi = false, 0, false
			S.skipVel = true
			to, dist = V3(0, 0, 0), 0
		end
		if dist > 0.35 * SCL then
			local spd = math.min(vmax, dist * 4.5)
			local np = W.move(S.pos, to.Unit * spd * dt)
			S.pos = np
		end
		if not (Tg and tp) then
			if dist > 1.2 * SCL then
				wantYaw = dirAngles(to)
				wantPitch = 0
			else
				wantYaw = atan2(-cf.LookVector.X, -cf.LookVector.Z) + sin(t * 0.7) * 0.5
				wantPitch = 0.05 + sin(t * 1.1) * 0.08
			end
		end
		return wantYaw, wantPitch, rate
	end

	-- ===== VISAO TERMICA / NOTURNA + MAPA DE RECONHECIMENTO =====
	local Lighting = game:GetService("Lighting")
	local MC = DC.Map
	local VIS_NAMES = { "NORMAL", "NOTURNA", "TERMICA" }
	local visMode = 1
	local visCC, visBloom
	local thermal = { hl = {}, t = 0 }
	local map = { cache = {}, cells = {}, order = {}, dots = {}, ents = {}, cur = 0, n = 0, entT = 0, show = true, sweep = 0 }
	local UNKNOWN = Color3.fromRGB(12, 18, 26)

	local function thermalClear()
		for _, h in pairs(thermal.hl) do pcall(function() h:Destroy() end) end
		thermal.hl = {}
	end

	local function visApply()
		local on = Dr.ctrl and D ~= nil and visMode ~= 1
		if not on then
			if visCC then pcall(function() visCC:Destroy() end) visCC = nil end
			if visBloom then pcall(function() visBloom:Destroy() end) visBloom = nil end
			thermalClear()
			return
		end
		if not (visCC and visCC.Parent) then
			visCC = mk("ColorCorrectionEffect", { Name = "SpiderVision_JXz" }, Lighting)
		end
		if visMode == 2 then
			visCC.Brightness = 0.14
			visCC.Contrast = 0.35
			visCC.Saturation = -0.75
			visCC.TintColor = Color3.fromRGB(130, 255, 150)
			if not (visBloom and visBloom.Parent) then
				visBloom = mk("BloomEffect", { Name = "SpiderVisionBloom_JXz", Intensity = 0.6, Size = 24, Threshold = 0.9 }, Lighting)
			end
			thermalClear()
		else
			visCC.Brightness = -0.04
			visCC.Contrast = 0.55
			visCC.Saturation = -1
			visCC.TintColor = Color3.fromRGB(150, 175, 255)
			if visBloom then pcall(function() visBloom:Destroy() end) visBloom = nil end
			thermal.t = 0
		end
	end

	local function thermalUpdate(dt)
		if not (Dr.ctrl and D and visMode == 3) then return end
		thermal.t = thermal.t - dt
		if thermal.t > 0 then return end
		thermal.t = 0.4
		local op = OverlapParams.new()
		op.MaxParts = 500
		local parts = Workspace:GetPartBoundsInRadius(S.pos, 260, op)
		local seen, list = {}, {}
		for _, p in ipairs(parts) do
			local m = p.Parent
			if m and m:IsA("Accessory") then m = m.Parent end
			if m and m:IsA("Model") and not seen[m] then
				local h = m:FindFirstChildOfClass("Humanoid")
				local r = h and (m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart)
				if h and r and h.Health > 0 then
					seen[m] = true
					list[#list + 1] = { m = m, d = (r.Position - S.pos).Magnitude }
				end
			end
		end
		table.sort(list, function(a, b) return a.d < b.d end)
		local keep = {}
		for i = 1, math.min(#list, 28) do
			local m = list[i].m
			keep[m] = true
			if not (thermal.hl[m] and thermal.hl[m].Parent) then
				thermal.hl[m] = mk("Highlight", {
					Name = "SpiderThermal_JXz",
					Adornee = m,
					FillColor = Color3.fromRGB(255, 120, 30),
					FillTransparency = 0.1,
					OutlineColor = Color3.fromRGB(255, 240, 160),
					OutlineTransparency = 0,
					DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
				}, m)
			end
		end
		for m, h in pairs(thermal.hl) do
			if not keep[m] then
				pcall(function() h:Destroy() end)
				thermal.hl[m] = nil
			end
		end
	end

	Dr.cycleVision = function()
		if not Dr.ctrl then
			dbg("Entre no controle do mini bot (I) para usar a visão.")
			return
		end
		visMode = visMode % 3 + 1
		visApply()
		ui.sig = nil
		dbg("Visão do mini bot: " .. VIS_NAMES[visMode])
	end

	local function mapKey(ix, iz)
		return (ix + 50000) * 100000 + (iz + 50000)
	end

	local function mapBuild()
		if map.gui then return end
		local N = MC.Cells
		map.gui = mk("ScreenGui", { Name = "SpiderDroneMap_JXz", ResetOnSpawn = false, DisplayOrder = 75, IgnoreGuiInset = true, Enabled = false }, getGuiParent())
		pcall(function() map.gui.ScreenInsets = Enum.ScreenInsets.None end)
		local frame = mk("Frame", {
			Name = "Mapa",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 14),
			Size = UDim2.fromOffset(MC.Size, MC.Size),
			BackgroundColor3 = UNKNOWN,
			BorderSizePixel = 0,
			ClipsDescendants = true,
		}, map.gui)
		-- quadrado de propósito: ClipsDescendants não respeita UICorner, então cantos
		-- arredondados deixavam as pontas das células vazarem para fora da borda
		stroke(frame, C_CTL, 2, 0.15)
		if UIS.TouchEnabled and not UIS.KeyboardEnabled then
			mk("UIScale", { Scale = 0.78 }, frame)
		end
		local vs = N / (N - 2)
		map.vs = vs
		map.view = mk("Frame", { Name = "Vista", Size = UDim2.fromScale(vs, vs), BackgroundTransparency = 1 }, frame)
		for j = 0, N - 1 do
			for i = 0, N - 1 do
				map.cells[j * N + i + 1] = mk("Frame", {
					Position = UDim2.fromScale(i / N, j / N),
					Size = UDim2.fromScale(1 / N + 0.004, 1 / N + 0.004),
					BackgroundColor3 = UNKNOWN,
					BorderSizePixel = 0,
				}, map.view)
			end
		end
		local list = {}
		for j = 0, N - 1 do
			for i = 0, N - 1 do
				list[#list + 1] = { i = i, j = j, d = (i - (N - 1) / 2) ^ 2 + (j - (N - 1) / 2) ^ 2 }
			end
		end
		table.sort(list, function(a, b) return a.d < b.d end)
		map.order = list

		for k = 1, 24 do
			local d = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(6, 6), BackgroundColor3 = C_MON, BorderSizePixel = 0, Visible = false, ZIndex = 4 }, map.view)
			round(d, 3)
			map.dots[k] = d
		end
		map.tg = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(18, 18), BackgroundTransparency = 1, Visible = false, ZIndex = 5 }, map.view)
		round(map.tg, 9)
		stroke(map.tg, C_WARN, 2, 0)
		map.me = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(8, 8), BackgroundColor3 = Color3.fromRGB(255, 255, 255), BorderSizePixel = 0, ZIndex = 6 }, map.view)
		round(map.me, 4)
		stroke(map.me, Color3.new(0, 0, 0), 1, 0.2)
		map.arrow = mk("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(18, 18),
			BackgroundTransparency = 1,
			Font = Enum.Font.Bangers,
			Text = "▲",
			TextSize = 16,
			TextColor3 = C_CTL,
			TextStrokeTransparency = 0.2,
			ZIndex = 7,
		}, map.view)

		map.sweepLine = mk("Frame", { Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = C_CTL, BackgroundTransparency = 0.55, BorderSizePixel = 0, ZIndex = 8 }, frame)
		local function lbl(text, ax, ay, pos, sz)
			return mk("TextLabel", {
				AnchorPoint = Vector2.new(ax, ay),
				Position = pos,
				Size = UDim2.fromOffset(60, 14),
				BackgroundTransparency = 1,
				Font = Enum.Font.Bangers,
				Text = text,
				TextSize = sz or 10,
				TextColor3 = Color3.fromRGB(235, 242, 255),
				TextStrokeTransparency = 0.3,
				TextXAlignment = ax == 0 and Enum.TextXAlignment.Left or (ax == 1 and Enum.TextXAlignment.Right or Enum.TextXAlignment.Center),
				ZIndex = 10,
			}, frame)
		end
		lbl("RECON", 0, 0, UDim2.fromOffset(8, 5))
		lbl("N", 0.5, 0, UDim2.new(0.5, 0, 0, 5), 12)
		lbl(string.format("%dm", math.floor(MC.Range * 2 + 0.5)), 1, 1, UDim2.new(1, -8, 1, -5))
	end

	local function mapSample(wx, wz, cy)
		local origin = V3(wx, cy + 250, wz)
		local res
		for _ = 1, 3 do
			res = Workspace:Raycast(origin, V3(0, -700, 0), map.rp)
			if res and res.Instance.Transparency > 0.9 and not res.Instance:IsA("Terrain") then
				origin = res.Position - V3(0, 0.05, 0)
			else
				break
			end
		end
		if not res then return UNKNOWN end
		local col
		if res.Instance:IsA("Terrain") then
			if res.Material == Enum.Material.Water then
				col = Color3.fromRGB(40, 110, 190)
			else
				col = Workspace.Terrain:GetMaterialColor(res.Material)
			end
		else
			col = res.Instance.Color
		end
		local k = 0.75 + clamp((res.Position.Y - cy) / 60, -1, 1) * 0.25
		col = col:Lerp(Color3.fromRGB(30, 60, 90), 0.25)
		return Color3.new(col.R * k, col.G * k, col.B * k)
	end

	local function mapScanEntities()
		local op = OverlapParams.new()
		op.MaxParts = 400
		local parts = Workspace:GetPartBoundsInRadius(S.pos, MC.Range * 1.6, op)
		local seen, list = {}, {}
		for _, p in ipairs(parts) do
			local m = p.Parent
			if m and m:IsA("Accessory") then m = m.Parent end
			if m and m:IsA("Model") and not seen[m] and m ~= player.Character then
				local h = m:FindFirstChildOfClass("Humanoid")
				local r = h and (m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart)
				if h and r and h.Health > 0 then
					seen[m] = true
					list[#list + 1] = { r = r, pl = Players:GetPlayerFromCharacter(m) ~= nil }
					if #list >= #map.dots then break end
				end
			end
		end
		map.ents = list
	end

	local function mapUpdate(dt, hrp)
		local want = map.show and Dr.ctrl and D ~= nil and S.pos ~= nil and S.state ~= "retract"
		if not want then
			if map.gui and map.gui.Enabled then map.gui.Enabled = false end
			return
		end
		mapBuild()
		map.gui.Enabled = true
		local N = MC.Cells
		local cs = (MC.Range * 2) / (N - 2)
		local px, pz = S.pos.X / cs, S.pos.Z / cs
		local fx, fz = math.floor(px), math.floor(pz)
		local ix0, iz0 = fx - N / 2, fz - N / 2
		local vs = map.vs
		-- rolagem suave: o mini bot fica sempre no centro do mapa
		map.view.Position = UDim2.fromScale(0.5 - (0.5 + (px - fx) / N) * vs, 0.5 - (0.5 + (pz - fz) / N) * vs)

		if not map.rp then
			map.rp = RaycastParams.new()
			map.rp.FilterType = Enum.RaycastFilterType.Exclude
			map.rp.RespectCanCollide = false
		end
		map.rp.FilterDescendantsInstances = { player.Character, D.model, D.folder }

		if map.n > 20000 then
			map.cache, map.n, map.ix0 = {}, 0, nil
		end
		if ix0 ~= map.ix0 or iz0 ~= map.iz0 then
			map.ix0, map.iz0 = ix0, iz0
			for j = 0, N - 1 do
				for i = 0, N - 1 do
					local e = map.cache[mapKey(ix0 + i, iz0 + j)]
					map.cells[j * N + i + 1].BackgroundColor3 = e and e.c or UNKNOWN
				end
			end
			map.cur = 0
		end

		-- varredura: cria/atualiza as células mais próximas do mini bot primeiro
		local now = os.clock()
		local budget, steps, ord = MC.Budget, 0, map.order
		while budget > 0 and steps < 300 do
			steps = steps + 1
			map.cur = map.cur % #ord + 1
			local o = ord[map.cur]
			local ci, cj = ix0 + o.i, iz0 + o.j
			local key = mapKey(ci, cj)
			local e = map.cache[key]
			if not e or now - e.t > MC.Refresh then
				budget = budget - 1
				local col = mapSample((ci + 0.5) * cs, (cj + 0.5) * cs, S.pos.Y)
				if not e then map.n = map.n + 1 end
				map.cache[key] = { c = col, t = now }
				map.cells[o.j * N + o.i + 1].BackgroundColor3 = col
			end
		end

		local function setPos(obj, wx, wz)
			obj.Position = UDim2.fromScale((wx / cs - ix0) / N, (wz / cs - iz0) / N)
		end

		map.entT = map.entT - dt
		if map.entT <= 0 then
			map.entT = 0.5
			mapScanEntities()
		end
		for k, dot in ipairs(map.dots) do
			local e = map.ents[k]
			if e and e.r.Parent then
				local p = e.r.Position
				setPos(dot, p.X, p.Z)
				dot.BackgroundColor3 = e.pl and C_IDLE or C_MON
				dot.Visible = true
			else
				dot.Visible = false
			end
		end

		local tp = Tg and tgPos()
		if tp then
			setPos(map.tg, tp.X, tp.Z)
			local s = 18 + math.sin(os.clock() * 6) * 3
			map.tg.Size = UDim2.fromOffset(s, s)
			map.tg.Visible = true
		else
			map.tg.Visible = false
		end

		if hrp then setPos(map.me, hrp.Position.X, hrp.Position.Z) end
		setPos(map.arrow, S.pos.X, S.pos.Z)
		local heading
		if Dr.ctrl then
			local cam = Workspace.CurrentCamera
			local lv = cam and cam.CFrame.LookVector
			heading = lv and deg(atan2(lv.X, -lv.Z)) or 0
		else
			heading = -deg(S.yaw or 0)
		end
		map.arrow.Rotation = heading

		map.sweep = (map.sweep + dt / 2.6) % 1
		map.sweepLine.Position = UDim2.fromScale(0, map.sweep)
	end

	local function buildHud()
		hudGui = mk("ScreenGui", { Name = "SpiderDroneHUD_JXz", ResetOnSpawn = false, DisplayOrder = 70, IgnoreGuiInset = true, Enabled = false }, getGuiParent())
		-- tela cheia de verdade: sem barra do topo, sem entalhe, sem área segura do aparelho
		pcall(function()
			hudGui.ScreenInsets = Enum.ScreenInsets.None
			hudGui.ClipToDeviceSafeArea = false
			hudGui.SafeAreaCompatibility = Enum.SafeAreaCompatibility.None
		end)
		local root = mk("Frame", { Name = "Root", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, hudGui)
		hud.root = root
		hud.tint = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = C_CTL, BackgroundTransparency = 0.94, BorderSizePixel = 0 }, root)
		local function edge(anchor, pos, size, rot)
			local f = mk("Frame", { AnchorPoint = anchor, Position = pos, Size = size, BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0 }, root)
			mk("UIGradient", {
				Rotation = rot,
				Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1) }),
			}, f)
		end
		edge(Vector2.new(0, 0), UDim2.fromScale(0, 0), UDim2.fromScale(0.16, 1), 0)
		edge(Vector2.new(1, 0), UDim2.fromScale(1, 0), UDim2.fromScale(0.16, 1), 180)
		edge(Vector2.new(0, 0), UDim2.fromScale(0, 0), UDim2.fromScale(1, 0.2), 90)
		edge(Vector2.new(0, 1), UDim2.fromScale(0, 1), UDim2.fromScale(1, 0.2), 270)

		local function corner(ax, ay)
			local sx = ax == 0 and 1 or -1
			local sy = ay == 0 and 1 or -1
			for _, sz in ipairs({ { 32, 3 }, { 3, 32 } }) do
				mk("Frame", {
					AnchorPoint = Vector2.new(ax, ay),
					Position = UDim2.new(ax, sx * 26, ay, sy * 26),
					Size = UDim2.fromOffset(sz[1], sz[2]),
					BackgroundColor3 = Color3.fromRGB(235, 242, 255),
					BackgroundTransparency = 0.15,
					BorderSizePixel = 0,
				}, root)
			end
		end
		corner(0, 0)
		corner(1, 0)
		corner(0, 1)
		corner(1, 1)

		local ret = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(64, 64), BackgroundTransparency = 1 }, root)
		local function rbar(ax, ay, w, h)
			mk("Frame", {
				AnchorPoint = Vector2.new(ax, ay),
				Position = UDim2.fromScale(ax, ay),
				Size = UDim2.fromOffset(w, h),
				BackgroundColor3 = Color3.fromRGB(235, 242, 255),
				BackgroundTransparency = 0.1,
				BorderSizePixel = 0,
			}, ret)
		end
		rbar(0.5, 0, 2, 14)
		rbar(0.5, 1, 2, 14)
		rbar(0, 0.5, 14, 2)
		rbar(1, 0.5, 14, 2)
		hud.dot = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(4, 4), BackgroundColor3 = C_CTL, BorderSizePixel = 0 }, ret)
		mk("UICorner", { CornerRadius = UDim.new(1, 0) }, hud.dot)

		hud.rec = mk("Frame", { Position = UDim2.fromOffset(62, 66), Size = UDim2.fromOffset(12, 12), BackgroundColor3 = Color3.fromRGB(255, 50, 50), BorderSizePixel = 0 }, root)
		mk("UICorner", { CornerRadius = UDim.new(1, 0) }, hud.rec)
		hud.recTxt = mk("TextLabel", {
			Position = UDim2.fromOffset(82, 60),
			Size = UDim2.fromOffset(260, 24),
			BackgroundTransparency = 1,
			Font = Enum.Font.Bangers,
			TextSize = 15,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = Color3.fromRGB(235, 242, 255),
			Text = "REC 00:00  MINI BOT-ARANHA 01",
		}, root)
		hud.tele = mk("TextLabel", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -62, 0, 60),
			Size = UDim2.fromOffset(250, 130),
			BackgroundTransparency = 1,
			Font = Enum.Font.Bangers,
			TextSize = 14,
			TextXAlignment = Enum.TextXAlignment.Right,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextColor3 = Color3.fromRGB(210, 235, 255),
			Text = "",
		}, root)
		hud.warn = mk("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0.5, 56),
			Size = UDim2.fromOffset(320, 22),
			BackgroundTransparency = 1,
			Font = Enum.Font.Bangers,
			TextSize = 15,
			TextColor3 = C_WARN,
			TextStrokeTransparency = 0.4,
			Text = "",
		}, root)
		hud.hint = mk("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -34),
			Size = UDim2.fromOffset(620, 20),
			BackgroundTransparency = 1,
			Font = Enum.Font.Bangers,
			TextSize = 13,
			TextColor3 = Color3.fromRGB(190, 205, 225),
			TextTransparency = 0.2,
			Text = DC.Walk and "WASD andar   ESPACO pular   CTRL agachar   SHIFT correr   V camera   B visao   U alvo   X desmarcar   I sair" or "WASD mover   ESPACO subir   CTRL descer   SHIFT turbo   V camera   B visao   U alvo   X desmarcar   I sair",
			Visible = UIS.KeyboardEnabled,
		}, root)

		local fxf = mk("Frame", { Name = "SignalFx", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 5, Visible = false }, root)
		local fx = { frame = fxf, level = 0, t = 0, tick = 0, burst = false, burstT = 0.6, vig = {}, bars = {}, blocks = {} }
		local function vEdge(anchor, pos, size, rot)
			local f = mk("Frame", { AnchorPoint = anchor, Position = pos, Size = size, BackgroundColor3 = Color3.fromRGB(255, 50, 40), BackgroundTransparency = 1, BorderSizePixel = 0 }, fxf)
			mk("UIGradient", {
				Rotation = rot,
				Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) }),
			}, f)
			fx.vig[#fx.vig + 1] = f
		end
		vEdge(Vector2.new(0, 0), UDim2.fromScale(0, 0), UDim2.fromScale(0.2, 1), 0)
		vEdge(Vector2.new(1, 0), UDim2.fromScale(1, 0), UDim2.fromScale(0.2, 1), 180)
		vEdge(Vector2.new(0, 0), UDim2.fromScale(0, 0), UDim2.fromScale(1, 0.26), 90)
		vEdge(Vector2.new(0, 1), UDim2.fromScale(0, 1), UDim2.fromScale(1, 0.26), 270)
		for i = 1, 14 do
			fx.bars[i] = mk("Frame", { Size = UDim2.new(1, 0, 0, 2), BackgroundTransparency = 1, BorderSizePixel = 0 }, fxf)
		end
		for i = 1, 16 do
			fx.blocks[i] = mk("Frame", { Size = UDim2.fromOffset(12, 4), BackgroundTransparency = 1, BorderSizePixel = 0 }, fxf)
		end
		fx.flash = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, BorderSizePixel = 0 }, fxf)
		hud.fx = fx
		hud.warn.ZIndex = 8

		if UIS.TouchEnabled then
			local function hold(text, y, key)
				local b = mk("TextButton", {
					Name = key,
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -150, 0.5, y),
					Size = UDim2.fromOffset(68, 52),
					BackgroundColor3 = Color3.fromRGB(9, 11, 16),
					BackgroundTransparency = 0.25,
					AutoButtonColor = false,
					Font = Enum.Font.Bangers,
					TextSize = 12,
					TextColor3 = Color3.fromRGB(228, 231, 240),
					Text = text,
				}, root)
				round(b, 14)
				stroke(b, Color3.fromRGB(56, 63, 84), 2, 0)
				track(b.InputBegan:Connect(function(input)
					local t = input.UserInputType
					if t == Enum.UserInputType.Touch or t == Enum.UserInputType.MouseButton1 then
						S[key] = true
						local c
						c = input.Changed:Connect(function()
							if input.UserInputState == Enum.UserInputState.End then
								if c then c:Disconnect() end
								S[key] = false
							end
						end)
					end
				end))
			end
			hold(DC.Walk and "PULA" or "SOBE", -64, "mobUp")
			hold(DC.Walk and "BAIXA" or "DESCE", 0, "mobDown")
			hold(DC.Walk and "CORRE" or "TURBO", 64, "mobTurbo")
		end
	end

	local function setIcon(btn, builder)
		local holder = btn.face:FindFirstChild("Icone")
		if not holder then return end
		for _, c in ipairs(holder:GetChildren()) do c:Destroy() end
		btn.icon = builder(holder)
	end
	local function iconShape(parent, w, h, x, y, color, r)
		local f = mk("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, x, 0.5, y),
			Size = UDim2.fromOffset(w, h),
			BackgroundColor3 = color,
			BorderSizePixel = 0,
		}, parent)
		if r then round(f, r) end
		return f
	end
	local function iconTarget(holder)
		local parts = {}
		parts[#parts + 1] = iconShape(holder, 26, 26, 0, 0, UI.Text, 13)
		iconShape(holder, 18, 18, 0, 0, UI.Face, 9)
		parts[#parts + 1] = iconShape(holder, 6, 6, 0, 0, UI.Text, 3)
		parts[#parts + 1] = iconShape(holder, 3, 8, 0, -15, UI.Text, 1)
		parts[#parts + 1] = iconShape(holder, 3, 8, 0, 15, UI.Text, 1)
		parts[#parts + 1] = iconShape(holder, 8, 3, -17, 0, UI.Text, 1)
		parts[#parts + 1] = iconShape(holder, 8, 3, 17, 0, UI.Text, 1)
		return parts
	end
	local function iconPad(holder)
		local parts = {}
		parts[#parts + 1] = iconShape(holder, 38, 22, 0, 0, UI.Text, 11)
		iconShape(holder, 12, 3, -10, 0, UI.Face, 1)
		iconShape(holder, 3, 12, -10, 0, UI.Face, 1)
		iconShape(holder, 5, 5, 9, -4, UI.Face, 3)
		iconShape(holder, 5, 5, 13, 3, UI.Face, 3)
		return parts
	end
	local function iconEye(holder)
		local parts = {}
		parts[#parts + 1] = iconShape(holder, 38, 20, 0, 0, UI.Text, 10)
		iconShape(holder, 14, 14, 0, 0, UI.Face, 7)
		parts[#parts + 1] = iconShape(holder, 6, 6, 0, 0, UI.Text, 3)
		return parts
	end

	local function paintBtn(btn, on, col, text)
		local tw = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		TweenService:Create(btn.edge, tw, { Color = on and col or UI.Edge }):Play()
		TweenService:Create(btn.glow, tw, { BackgroundColor3 = col, Size = on and UDim2.new(1, -28, 0, 4) or UDim2.new(0.55, 0, 0, 4) }):Play()
		btn.st.Text = text
		btn.st.TextColor3 = on and col or UI.Muted
		for _, p in ipairs(btn.icon) do
			TweenService:Create(p, tw, { BackgroundColor3 = on and col or UI.Text }):Play()
		end
	end

	local function buildPanel()
		panel = mk("Frame", { Name = "Drone", BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 72), Size = UDim2.fromOffset(54, 434) }, gui)
		local sc = mk("UIScale", {}, panel)
		local cam = Workspace.CurrentCamera
		if cam then sc.Scale = math.min(1, (cam.ViewportSize.Y * 0.66) / 434) end
		local defs = {
			{ id = "launch", name = "DroneLancar", label = "MINI BOT", key = "Y", fn = "toggleLaunch" },
			{ id = "target", name = "DroneAlvo", label = "ALVO", key = "U", fn = "targetButton", icon = iconTarget },
			{ id = "control", name = "DroneControle", label = "CONTROLE", key = "I", fn = "toggleControl", icon = iconPad },
			{ id = "view", name = "DroneVisao", label = "VISÃO", key = "V", fn = "toggleView", icon = iconEye },
			{ id = "filter", name = "DroneFiltro", label = "FILTRO", key = "B", fn = "cycleVision" },
		}
		ui.btns = {}
		for i, d in ipairs(defs) do
			local btn = makeAbilityButton({
				name = d.name,
				label = d.label,
				key = d.key,
				x = 0,
				y = 0,
				onDown = function() safeCall(Dr[d.fn]) end,
			})
			local slot = btn.face.Parent
			slot.Parent = panel
			slot.Position = UDim2.fromOffset(0, i == 1 and 0 or i * 62)
			mk("UIScale", { Scale = 0.6 }, slot)
			if d.icon then setIcon(btn, d.icon) end
			btn.slot = slot
			ui.btns[d.id] = btn
			if i > 1 then slot.Visible = false end
		end
		paintBtn(ui.btns.launch, false, C_IDLE, "GUARDADO")

		local edit = makeAbilityButton({
			name = "DroneEditar",
			label = "EDITAR",
			key = "",
			x = 0,
			y = 0,
			onDown = function() if Z.editToggle then safeCall(Z.editToggle) end end,
		})
		local es = edit.face.Parent
		es.Parent = panel
		es.Position = UDim2.fromOffset(0, 62)
		mk("UIScale", { Scale = 0.6 }, es)
		edit.key.Visible = false
		edit.st.Text = "BOTÕES"
		Z.editBtn = edit
	end

	local function refreshUi()
		if not ui.btns then return end
		local out = D ~= nil
		local retr = out and S.state == "retract"
		local sig = table.concat({ tostring(out), tostring(retr), tostring(Tg ~= nil), tostring(Dr.ctrl), tostring(viewMode), tostring(visMode) }, "|")
		if sig == ui.sig then return end
		ui.sig = sig
		local b = ui.btns
		paintBtn(b.launch, out and not retr, C_IDLE, retr and "RECOLHENDO" or (out and "ATIVO" or "GUARDADO"))
		for _, id in ipairs({ "target", "control", "view" }) do b[id].slot.Visible = out end
		b.filter.slot.Visible = out and Dr.ctrl == true
		paintBtn(b.target, Tg ~= nil, C_MON, Tg and "MONITORANDO" or "LIVRE")
		paintBtn(b.control, Dr.ctrl, C_CTL, Dr.ctrl and "CONTROLANDO" or "PRONTO")
		paintBtn(b.view, Dr.ctrl, C_CTL, viewMode == 1 and "1ª PESSOA" or "3ª PESSOA")
		paintBtn(b.filter, visMode ~= 1, C_CTL, VIS_NAMES[visMode])
	end

	local function applyView()
		if not D then return end
		local m = (Dr.ctrl and viewMode == 1) and 1 or 0
		for _, e in ipairs(D.list) do e.p.LocalTransparencyModifier = m end
		if D.outline then D.outline.Enabled = (m == 0) end
	end

	local function resetState(chest, hrp)
		for k in pairs(S) do S[k] = nil end
		local lv = hrp.CFrame.LookVector
		S.state = "emerge"
		S.p = 0
		S.t = 0
		S.pos = chest
		S.vel = V3(0, 0, 0)
		S.speed = 0
		S.yaw = atan2(-lv.X, -lv.Z)
		S.pitch = 0.25
		S.roll, S.tilt = 0, 0
		S.scaleBase = SC0
		S.scale = 0.14
		S.lastSc = -1
		S.unfold, S.alert = 0, 0
		S.orbit = 0
		S.losT = 0
		S.sees = true
		S.far = false
		S.cvel = V3(0, 0, 0)
		S.camDist = DC.CamDist * SCL
		S.tdx, S.tdy = 0, 0
		S.hudT = 0
		S.tagT = 0
		S.ctrlT = 0
		S.grounded, S.vy, S.fi = false, 0, false
		S.crouch, S.slopeP, S.jumpReq = 0, 0, false
		S.up, S.upGoal, S.fwdV, S.cling, S.clingCd = V3(0, 1, 0), V3(0, 1, 0), V3(0, 0, -1), false, 0
		-- molas de balanço (corpo) e extras da animação de lançar/recolher
		S.dy, S.dv, S.pk, S.pkv, S.rk, S.rkv = 0, 0, 0, 0, 0, 0
		S.exP, S.exR, S.aDy, S.aP = 0, 0, 0, 0
		S.touched, S.fb, S.wasPlanted = false, 1, nil
	end

	local function destroyDrone()
		Dr.cerEnd()
		if Dr.ctrl then Dr.exitControl() end
		clearTarget()
		if D then
			local old = D
			pcall(function() if old.a1 then old.a1:Destroy() end end)
			pcall(function() old.model:Destroy() end)
			pcall(function() if old.folder then old.folder:Destroy() end end)
		end
		D = nil
		visApply()
		if map.gui then map.gui.Enabled = false end
		Dr.out = false
		for k in pairs(S) do S[k] = nil end
		ui.sig = nil
	end

	local function controlStep(dt, hum, hrp)
		local md = UIS:GetMouseDelta()
		local ddx, ddy = md.X + S.tdx, md.Y + S.tdy
		S.cyaw = S.cyaw - ddx * DC.Sens
		S.cpitch = clamp(S.cpitch - ddy * DC.Sens, -1.45, 1.45)
		S.tdx, S.tdy = 0, 0
		UIS.MouseBehavior = Enum.MouseBehavior.LockCenter
		if S.camSurf then S.cf = CFrame.fromAxisAngle(S.cu, -ddx * DC.Sens):VectorToWorldSpace(S.cf) end
		W.camSync(dt)
		local look = S.camSurf and W.camRot().LookVector or lookOf(S.cyaw, S.cpitch)
		local f, r, u = 0, 0, 0
		if UIS:IsKeyDown(Enum.KeyCode.W) then f = f + 1 end
		if UIS:IsKeyDown(Enum.KeyCode.S) then f = f - 1 end
		if UIS:IsKeyDown(Enum.KeyCode.D) then r = r + 1 end
		if UIS:IsKeyDown(Enum.KeyCode.A) then r = r - 1 end
		if UIS:IsKeyDown(Enum.KeyCode.Space) or S.mobUp then u = u + 1 end
		if UIS:IsKeyDown(DC.DownKey) or UIS:IsKeyDown(Enum.KeyCode.C) or S.mobDown then u = u - 1 end
		local sv = (f == 0 and r == 0 and S.camSurf) and W.stick() or nil
		if sv and sv.Magnitude > 0.05 then
			f, r = -sv.Z, sv.X
		end
		if f == 0 and r == 0 then
			local mdv = hum.MoveDirection
			if mdv.Magnitude > 0.05 then
				local fl = V3(look.X, 0, look.Z)
				if fl.Magnitude > 0.01 then fl = fl.Unit else fl = V3(0, 0, -1) end
				f = mdv:Dot(fl)
				r = mdv:Dot(V3(-fl.Z, 0, fl.X))
			end
		end
		local rightV = V3(-look.Z, 0, look.X)
		if rightV.Magnitude > 0.01 then rightV = rightV.Unit else rightV = V3(1, 0, 0) end
		local turbo = UIS:IsKeyDown(Enum.KeyCode.LeftShift) or S.mobTurbo

		if DC.Walk then
			-- ===== ANDANDO NO CHÃO =====
			if S.cling then
				local up = S.upGoal
				local fw = S.cf or S.fwdV
				fw = fw - up * fw:Dot(up)
				if fw.Magnitude > 1e-3 then fw = fw.Unit else fw = S.fwdV end
				local wishC = fw * f + fw:Cross(up) * r
				if wishC.Magnitude > 1 then wishC = wishC.Unit end
				if u > 0 then
					local ou = S.upGoal
					W.clingExit(false)
					S.vy = DC.JumpPower * SQ * 0.7
					S.cvel = ou * 10 * SCL
					S.ctrlT = S.ctrlT + dt
					return
				end
				W.clingMove(dt, wishC, DC.WalkSpeed * SCL * (turbo and DC.WalkTurbo or 1), hrp)
				local offc = S.pos - hrp.Position
				if offc.Magnitude > DC.Range then
					S.pos = hrp.Position + offc.Unit * DC.Range
				end
				S.ctrlT = S.ctrlT + dt
				return
			end
			local fl = V3(look.X, 0, look.Z)
			if fl.Magnitude > 0.01 then fl = fl.Unit else fl = V3(0, 0, -1) end
			local wish = fl * f + rightV * r
			if wish.Magnitude > 1 then wish = wish.Unit end
			local crouching = u < 0
			S.crouch = lerp(S.crouch or 0, crouching and 1 or 0, clamp(dt * 10, 0, 1))
			local spd = DC.WalkSpeed * SCL * ((turbo and not crouching) and DC.WalkTurbo or 1) * (1 - 0.4 * S.crouch)
			local tv = wish * spd
			S.cvel = S.cvel:Lerp(V3(tv.X, 0, tv.Z), 1 - math.exp(-dt * DC.WalkAccel))
			local np, n = W.move(S.pos, V3(S.cvel.X, 0, S.cvel.Z) * dt)
			if n then
				local nh = V3(n.X, 0, n.Z)
				if nh.Magnitude > 0.05 then
					nh = nh.Unit
					local into = S.cvel:Dot(nh)
					if into < 0 then S.cvel = S.cvel - nh * into end
				end
			end
			S.pos = np
			if u > 0 then S.jumpReq = true end
			local offh = V3(S.pos.X - hrp.Position.X, 0, S.pos.Z - hrp.Position.Z)
			if offh.Magnitude > DC.Range then
				local dirOut = offh.Unit
				S.pos = V3(hrp.Position.X + dirOut.X * DC.Range, S.pos.Y, hrp.Position.Z + dirOut.Z * DC.Range)
				local outv = S.cvel:Dot(dirOut)
				if outv > 0 then S.cvel = S.cvel - dirOut * outv end
			end
			S.yaw = S.cyaw
			S.pitch = clamp(S.cpitch, -0.4, 0.4) * 0.7
			S.ctrlT = S.ctrlT + dt
			return
		end

		-- ===== VOANDO (modo antigo, Walk = false) =====
		local wish = look * f + rightV * r + V3(0, u, 0)
		if wish.Magnitude > 1 then wish = wish.Unit end
		local spd = DC.Speed * (turbo and DC.Turbo or 1)
		S.cvel = S.cvel:Lerp(wish * spd, 1 - math.exp(-dt * DC.Accel))
		local np, n = moveClip(S.pos, S.cvel * dt)
		if n then
			local into = S.cvel:Dot(n)
			if into < 0 then S.cvel = S.cvel - n * into end
		end
		local off = np - hrp.Position
		if off.Magnitude > DC.Range then
			local dirOut = off.Unit
			np = hrp.Position + dirOut * DC.Range
			local outv = S.cvel:Dot(dirOut)
			if outv > 0 then S.cvel = S.cvel - dirOut * outv end
		end
		S.pos = np
		S.yaw, S.pitch = S.cyaw, S.cpitch
		S.ctrlT = S.ctrlT + dt
	end

	local function controlCamera(dt)
		local cam = Workspace.CurrentCamera
		if not cam then return end
		local rot = S.camSurf and W.camRot() or CFrame.fromEulerAnglesYXZ(S.cpitch, S.cyaw, 0)
		local look = S.camSurf and rot.LookVector or lookOf(S.cyaw, S.cpitch)
		local target
		if viewMode == 1 then
			target = CFrame.new(S.pos + look * S.scale) * rot * CFrame.Angles(0, 0, S.roll * 0.5)
			cam.FieldOfView = lerp(cam.FieldOfView, DC.FOV1, clamp(dt * 8, 0, 1))
		else
			local pivot = S.pos + S.up * (0.9 * S.scale)
			local want = pivot - look * S.camDist
			local r = Workspace:Raycast(pivot, want - pivot, D.rp)
			if r then want = r.Position + r.Normal * 0.4 * SCL end
			if S.camPos then S.camPos = S.camPos:Lerp(want, clamp(dt * 16, 0, 1)) else S.camPos = want end
			target = CFrame.lookAt(S.camPos, pivot + look * 30, S.camSurf and S.cu or V3(0, 1, 0))
			cam.FieldOfView = lerp(cam.FieldOfView, DC.FOV3, clamp(dt * 8, 0, 1))
		end
		if S.blend < 1 then
			S.blend = math.min(1, S.blend + dt / 0.4)
			target = S.blendFrom:Lerp(target, sm01(S.blend))
		end
		cam.CameraType = Enum.CameraType.Scriptable
		cam.CFrame = target
	end

	local FX_COLS = {
		Color3.fromRGB(255, 255, 255),
		Color3.fromRGB(110, 255, 255),
		Color3.fromRGB(255, 70, 70),
		Color3.fromRGB(170, 190, 255),
	}

	local function resetSignalFx()
		local fx = hud.fx
		if not fx then return end
		fx.level, fx.burst, fx.burstT, fx.tick = 0, false, 0.6, 0
		fx.frame.Visible = false
		if hud.root then hud.root.Position = UDim2.fromOffset(0, 0) end
		if hud.warn then hud.warn.TextTransparency = 0 end
	end

	local function updateSignalFx(dt, hrp)
		local fx = hud.fx
		if not fx then return end
		local ratio = (S.pos - hrp.Position).Magnitude / DC.Range
		local target = clamp((ratio - 0.85) / 0.15, 0, 1)
		fx.level = fx.level + (target - fx.level) * clamp(dt * (target > fx.level and 6 or 2.5), 0, 1)
		local lv = fx.level
		if lv < 0.02 then
			if fx.frame.Visible then resetSignalFx() end
			return
		end
		fx.frame.Visible = true
		fx.t = fx.t + dt
		local rnd = math.random
		fx.burstT = fx.burstT - dt
		if fx.burstT <= 0 then
			fx.burst = not fx.burst
			fx.burstT = fx.burst and (0.08 + rnd() * 0.18 * lv) or (0.25 + rnd() * 1.1 * (1.2 - lv))
		end
		local burst = fx.burst
		local pulse = 0.5 + 0.5 * sin(fx.t * 7)
		local va = lv * (0.3 + 0.35 * pulse) + (burst and 0.2 * lv or 0)
		for _, f in ipairs(fx.vig) do f.BackgroundTransparency = 1 - clamp(va, 0, 0.85) end
		hud.warn.TextTransparency = (math.floor(fx.t * 4) % 2 == 0 and 0 or 0.4) * lv
		fx.tick = fx.tick - dt
		if fx.tick > 0 then return end
		fx.tick = burst and 0.035 or 0.08
		local chanceBar = lv * (burst and 0.9 or 0.35)
		for _, b in ipairs(fx.bars) do
			if rnd() < chanceBar then
				b.Position = UDim2.new(rnd() * 0.4, 0, rnd(), 0)
				b.Size = UDim2.new(0.3 + rnd() * 0.6, 0, 0, rnd(1, burst and 18 or 7))
				b.BackgroundColor3 = FX_COLS[rnd(1, #FX_COLS)]
				b.BackgroundTransparency = 0.6 + rnd() * 0.3 - (burst and 0.15 or 0)
			else
				b.BackgroundTransparency = 1
			end
		end
		local chanceBlk = lv * (burst and 0.8 or 0.3)
		for _, b in ipairs(fx.blocks) do
			if rnd() < chanceBlk then
				b.Position = UDim2.fromScale(rnd(), rnd())
				b.Size = UDim2.fromOffset(rnd(4, 38), rnd(2, 9))
				b.BackgroundColor3 = FX_COLS[rnd(1, #FX_COLS)]
				b.BackgroundTransparency = 0.5 + rnd() * 0.4
			else
				b.BackgroundTransparency = 1
			end
		end
		fx.flash.BackgroundTransparency = (burst and rnd() < 0.3 * lv) and (0.86 + rnd() * 0.06) or 1
		local amp = lv * (burst and 5 or 1.2)
		hud.root.Position = UDim2.fromOffset((rnd() * 2 - 1) * amp, (rnd() * 2 - 1) * amp)
	end

	local function updateHud(dt, hrp)
		updateSignalFx(dt, hrp)
		hud.rec.BackgroundTransparency = (math.floor(S.t * 2) % 2 == 0) and 0 or 0.75
		S.hudT = S.hudT - dt
		if S.hudT > 0 then return end
		S.hudT = 0.1
		local ownerDist = (S.pos - hrp.Position).Magnitude
		local sigN = math.floor(clamp(1 - ownerDist / DC.Range, 0, 1) * 5 + 0.5)
		local mm, ss = math.floor(S.ctrlT / 60), math.floor(S.ctrlT % 60)
		hud.recTxt.Text = string.format("REC %02d:%02d  MINI BOT-ARANHA 01", mm, ss)
		hud.tele.Text = string.format(
			"ALT %d\nVEL %d\nDIST %d / %d\nSINAL [%s%s]\nCAM %s\nVIS %s\nALVO %s",
			math.floor(S.pos.Y + 0.5),
			math.floor(S.cvel.Magnitude + 0.5),
			math.floor(ownerDist + 0.5),
			DC.Range,
			string.rep("|", sigN),
			string.rep(" ", 5 - sigN),
			viewMode == 1 and "1P" or "3P",
			VIS_NAMES[visMode],
			Tg and string.upper(Tg.name) or "---"
		)
		local w = ""
		if ownerDist > DC.Range * 0.85 then
			w = "SINAL FRACO"
		elseif Tg and S.sees == false then
			w = "ALVO SEM VISAO"
		end
		hud.warn.Text = w
		hud.tint.BackgroundColor3 = S.col or C_CTL
		hud.dot.BackgroundColor3 = S.col or C_CTL
	end

	Dr.step = function(dt)
		dt = math.min(dt, 0.1)
		refreshUi()
		if not D then
			if map.gui and map.gui.Enabled then map.gui.Enabled = false end
			return
		end
		local ch, hum, hrp = charParts()
		if not ch then
			Dr.reset()
			return
		end
		S.t = S.t + dt
		local t = S.t
		if S.cling and S.state ~= "active" then W.clingExit(false) end
		local prev = S.pos
		local wantYaw, wantPitch
		local rate = 8
		local cf = hrp.CFrame
		local chest = chestPoint(ch, hrp)

		if S.state == "emerge" then
			S.p = S.p + dt / (DC.EmergeTime * (S.cer and 1.3 or 1)) -- cerimonia de agachar fica 30% mais lenta
			local u = clamp(S.p, 0, 1)
			if S.cer then
				wantYaw, wantPitch, rate = Dr.cerStep(dt, u, hrp, cf, chest)
			else
				local F = DC.EmergeFlight
				local u1 = clamp(u / F, 0, 1)
				-- pop rápido: nasce pequeno do peito e estoura de tamanho com overshoot
				S.scaleBase = lerp(SC0, 1, easeOutBack(clamp(u / 0.35, 0, 1)))
				S.unfold = sm01((u - 0.08) / 0.5)
				wantYaw = atan2(-cf.LookVector.X, -cf.LookVector.Z)
				wantPitch = S.touched and 0 or 0.25
				if not S.touched then
					-- voo em arco (curva de Bezier) com giro frontal, balanço lateral e leve espiral
					local home = DC.Walk and (W.homeGround(hrp, SCL)) or homePoint(hrp, t)
					local e = u1 * (1.3 - 0.3 * u1)
					local dist = (home - chest).Magnitude
					local rightO = cf.RightVector
					local mid = chest:Lerp(home, 0.5) + V3(0, 3.2 + dist * 0.22, 0) + rightO * 1.2
					local a, b = chest:Lerp(mid, e), mid:Lerp(home, e)
					S.pos = a:Lerp(b, e) + rightO * (sin(u1 * math.pi * 2) * 0.55 * (1 - u1))
					S.exP = -2 * math.pi * (1 - e) ^ 1.4
					S.exR = sin(u1 * math.pi * 3) * 0.4 * (1 - e)
					if D.beam then D.beam.Transparency = NumberSequence.new(clamp(0.1 + u1 * 0.9, 0, 1)) end
					if u1 >= 1 then
						-- TOQUE NO CHÃO: impacto, mola de balanço e pata plantando
						S.touched = true
						S.grounded, S.vy, S.fi = true, 0, false
						S.exP, S.exR = 0, 0
						local impact = clamp(4 + math.abs(S.vel.Y) * 0.22, 4, 9)
						S.dv = -impact
						S.pkv = -2.1
						S.rkv = (S.vel:Dot(cf.RightVector) >= 0) and -1.7 or 1.7
						if D.beam then
							D.beam:Destroy()
							D.beam = nil
						end
					end
				else
					S.exP, S.exR = 0, 0
					if DC.Walk then
						W.walkVertical(dt, hrp)
					else
						S.pos = homePoint(hrp, t)
					end
				end
			end
			if S.p >= 1 then
				Dr.cerEnd()
				S.cer = false
				S.state = "active"
				S.scaleBase, S.unfold = 1, 1
				S.grounded, S.vy = true, 0
				S.exP, S.exR = 0, 0
				if D.beam then
					D.beam:Destroy()
					D.beam = nil
				end
				if S.pendingCtrl then
					S.pendingCtrl = false
					Dr.enterControl()
				end
			end
		elseif S.state == "retract" then
			S.rt = S.rt + dt
			local ant = S.rAnt
			local to = chest - S.pos
			if S.rt < ant then
				-- PREPARAÇÃO: agacha, inclina pra trás, treme e olha pra você
				local a = sm01(S.rt / ant)
				S.aDy = -0.5 * a
				S.aP = 0.32 * a
				S.exP, S.exR = 0, sin(S.rt * 34) * 0.06 * a
				S.pos = S.r0
				S.scaleBase, S.unfold = S.rSc, S.rUnf
				wantYaw, wantPitch = dirAngles(to)
				wantPitch = 0
				rate = 10
			else
				if not S.launched then
					S.launched = true
					S.grounded, S.vy = false, 0
					S.dv = S.dv + 5
				end
				S.aDy = S.aDy * math.exp(-dt * 22)
				S.aP = S.aP * math.exp(-dt * 12)
				local u = clamp((S.rt - ant) / math.max(S.rDur - ant, 0.1), 0, 1)
				local d0 = (chest - S.r0).Magnitude
				local rightO = cf.RightVector
				local mid = S.r0:Lerp(chest, 0.4) + V3(0, 2.6 + d0 * 0.18, 0) + rightO * 1.6
				-- acelera pra dentro (ease-in), em arco, girando e encolhendo no final
				local e = u * u * (1.4 - 0.4 * u)
				local a, b = S.r0:Lerp(mid, e), mid:Lerp(chest, e)
				S.pos = a:Lerp(b, e) + rightO * (sin(u * math.pi * 2) * 0.5 * (1 - u))
				S.exP = -2 * math.pi * e ^ 1.2
				S.exR = sin(u * math.pi * 3) * 0.35 * (1 - u)
				S.scaleBase = lerp(S.rSc, SC0, sm01((u - 0.3) / 0.7))
				S.unfold = S.rUnf * (1 - sm01(u / 0.5))
				if to.Magnitude > 0.05 then
					wantYaw, wantPitch = dirAngles(to)
				end
				rate = 12
				if u >= 1 or to.Magnitude <= 0.5 then
					destroyDrone()
					return
				end
			end
		else
			S.scaleBase = 1
			S.unfold = S.unfold + (1 - S.unfold) * clamp(dt * 4, 0, 1)
			if DC.Walk then
				if Dr.ctrl then
					S.far = false
					controlStep(dt, hum, hrp)
				else
					wantYaw, wantPitch, rate = W.walkAI(dt, hrp, cf, t)
				end
				if not S.cling then W.walkVertical(dt, hrp) end
				if S.cling or S.skipVel or not S.lastSafe then
					S.lastSafe = S.pos
				else
					local dl = S.pos - S.lastSafe
					local ln = dl.Magnitude
					if ln > 1e-3 then
						local hit = castSphere(S.lastSafe, dl / ln, ln)
						if hit and hit.dist < ln - 0.05 * S.scale then
							S.pos = S.lastSafe + (dl / ln) * math.max(hit.dist - 0.02, 0)
							S.cvel = S.cvel * 0.5
							if dl.Y > 0 and S.vy > 0 then S.vy = 0 end
						end
					end
					S.lastSafe = S.pos
				end
			elseif Dr.ctrl then
				S.far = false
				controlStep(dt, hum, hrp)
			else
				local tp = tgPos()
				if Tg and not tp then
					dbg("Alvo perdido. Mini bot voltou pra você.")
					clearTarget()
				end
				if Tg and tp then
					S.orbit = S.orbit + DC.OrbitSpeed * dt
					local owner = hrp.Position
					local desired = tp + V3(cos(S.orbit) * DC.OrbitRadius, DC.OrbitHeight, sin(S.orbit) * DC.OrbitRadius)
					local ray = Workspace:Raycast(tp, desired - tp, D.rpT or paramsFor(true))
					if ray then desired = ray.Position + ray.Normal * 1.4 end
					local off = desired - owner
					S.far = false
					if off.Magnitude > DC.Range then
						desired = owner + off.Unit * DC.Range
						S.far = true
					end
					local sv = (desired - prev) * (1 - math.exp(-dt * 4.5))
					local cap = DC.ChaseSpeed * dt
					if sv.Magnitude > cap then sv = sv.Unit * cap end
					S.pos = prev + sv
					wantYaw, wantPitch = dirAngles(tp - S.pos)
					rate = 9
				else
					S.far = false
					local home = homePoint(hrp, t)
					local sv = (home - prev) * (1 - math.exp(-dt * 6))
					local cap = DC.FollowSpeed * dt
					if sv.Magnitude > cap then sv = sv.Unit * cap end
					S.pos = prev + sv
					wantYaw = atan2(-cf.LookVector.X, -cf.LookVector.Z) + sin(t * 0.7) * 0.55
					wantPitch = -0.05 + sin(t * 1.1) * 0.08
				end
			end
		end

		if wantYaw then
			local k = 1 - math.exp(-dt * rate)
			S.yaw = angLerp(S.yaw, wantYaw, k)
			S.pitch = lerp(S.pitch, wantPitch, k)
		end

		local inst = (S.pos - prev) / math.max(dt, 1e-3)
		if S.skipVel then
			inst = V3(0, 0, 0)
			S.skipVel = false
		end
		S.vel = S.vel:Lerp(inst, clamp(dt * 10, 0, 1))
		S.speed = S.vel.Magnitude
		-- molas de balanço (corpo sobe/desce, cabeceia e rola) com sub-passos estáveis
		do
			local nsub = math.max(1, math.ceil(dt / 0.016))
			local h = dt / nsub
			for _ = 1, nsub do
				S.dv = S.dv + (-340 * S.dy - 15 * S.dv) * h
				S.dy = S.dy + S.dv * h
				S.pkv = S.pkv + (-260 * S.pk - 11 * S.pkv) * h
				S.pk = S.pk + S.pkv * h
				S.rkv = S.rkv + (-220 * S.rk - 10 * S.rkv) * h
				S.rk = S.rk + S.rkv * h
			end
			S.dy = clamp(S.dy, -0.9, 0.9)
		end
		local aT = (Tg and not Dr.ctrl and S.state == "active") and 1 or 0
		S.alert = S.alert + (aT - S.alert) * clamp(dt * 5, 0, 1)

		if Tg and S.state == "active" then
			S.losT = S.losT - dt
			if S.losT <= 0 then
				S.losT = 0.25
				local tp2 = tgPos()
				if tp2 then S.sees = Workspace:Raycast(S.pos, tp2 - S.pos, D.rpT or paramsFor(true)) == nil end
			end
		else
			S.sees = true
		end

		local lookFlat = V3(-sin(S.yaw), 0, -cos(S.yaw))
		local rightV = V3(cos(S.yaw), 0, -sin(S.yaw))
		if not S.cling then
			S.fwdV = S.fwdV:Lerp(lookFlat, clamp(dt * 12, 0, 1))
			if S.fwdV.Magnitude < 1e-3 then S.fwdV = lookFlat end
		end
		if (S.up - S.upGoal).Magnitude < 0.002 then
			S.up = S.upGoal
		else
			S.up = S.up:Lerp(S.upGoal, clamp(dt * 10, 0, 1))
			if S.up.Magnitude < 1e-3 then S.up = S.upGoal end
			S.up = S.up.Unit
		end
		local lat = S.vel:Dot(rightV)
		local fwd = S.vel:Dot(lookFlat)
		if S.cling then lat, fwd = 0, 0 end
		S.roll = lerp(S.roll, clamp(-lat * 0.012, -0.45, 0.45), clamp(dt * 8, 0, 1))
		S.tilt = lerp(S.tilt, clamp(-fwd * 0.006, -0.35, 0.35), clamp(dt * 8, 0, 1))

		local sc = DC.Scale * S.scaleBase
		S.scale = sc
		local planted = DC.Walk and (S.grounded == true or S.cling == true) and (
			S.state == "active"
			or (S.state == "emerge" and S.touched)
			or (S.state == "retract" and S.rt < S.rAnt)
		)
		local bob, slope = 0, 0
		if planted then
			W.walkFeet(dt, sc, S.vel - S.up * S.vel:Dot(S.up))
			slope = S.slopeP or 0
			local still = 1 - clamp(S.speed / (6 * SCL), 0, 1)
			bob = sin(t * 13) * 0.045 * sc * clamp(S.speed / (22 * SCL), 0, 1) + sin(t * 2.2) * 0.03 * sc * still
		else
			S.fi = false
			S.slopeP = (S.slopeP or 0) * 0.9
			slope = S.slopeP
		end
		local idleP = (planted and S.state == "active") and sin(t * 1.3) * 0.02 * (1 - clamp(S.speed / (6 * SCL), 0, 1)) or 0
		local idleR = (planted and S.state == "active") and sin(t * 1.7 + 1) * 0.015 * (1 - clamp(S.speed / (6 * SCL), 0, 1)) or 0
		local bodyCF = CFrame.new(S.pos + S.up * (bob + (S.dy + S.aDy) * SCL))
			* W.baseRot()
			* CFrame.fromEulerAnglesYXZ(S.pitch + S.tilt + slope + S.exP + S.pk + S.aP + idleP, 0, S.roll + S.exR + S.rk + idleR)
		local frames = { [0] = bodyCF }
		local lv = bodyCF:VectorToObjectSpace(S.vel)
		local sp = clamp(S.speed / (28 * SCL), 0, 1)
		local trail = V3(clamp(-lv.X * 0.035, -0.9, 0.9), clamp(-lv.Y * 0.03, -0.9, 0.9), clamp(-lv.Z * 0.035, -0.9, 0.9))
		local upRef = bodyCF.LookVector
		if planted ~= S.wasPlanted then
			S.wasPlanted = planted
			S.fb = 0
			for _, lg in ipairs(D.legs) do lg.fprev = lg.fout end
		end
		S.fb = math.min(1, S.fb + dt / 0.15)
		for _, leg in ipairs(D.legs) do
			local ph = leg.phase
			local lu
			if S.state == "emerge" then
				-- pernas abrem em sequência com overshoot (elástico)
				local dl = (leg.i - 1) * 0.1 + (leg.sd > 0 and 0.04 or 0)
				lu = easeOutBack(clamp((S.unfold - dl) / 0.65, 0, 1))
			elseif S.state == "retract" then
				-- pernas recolhem em sequência (de trás pra frente)
				local dl = (4 - leg.i) * 0.08
				lu = 1 - sm01((1 - S.unfold - dl) / 0.7)
			else
				lu = S.unfold
			end
			local fl = leg.folded:Lerp(leg.rest, lu)
			fl = fl + trail + V3(
				sin(t * 1.6 + ph) * 0.07 * leg.sd,
				sin(t * 2.3 + ph) * 0.14 + sin(t * 13 + ph) * 0.1 * sp,
				cos(t * 1.9 + ph * 1.3) * 0.08
			)
			if leg.i <= 2 and S.alert > 0.01 then
				local lift = (leg.i == 1) and 1 or 0.55
				fl = fl + V3(leg.sd * 0.35, lift + sin(t * 5 + ph) * 0.12, -0.5) * S.alert
			end
			local Hw = bodyCF * (leg.hip * sc)
			local Fw = planted and leg.fw or (bodyCF * (fl * sc))
			if planted and leg.i == 1 and S.alert > 0.01 then
				Fw = Fw + V3(0, 1.1 * sc * S.alert, 0) + bodyCF.LookVector * (0.4 * sc * S.alert)
			end
			if S.fb < 1 and leg.fprev then Fw = leg.fprev:Lerp(Fw, sm01(S.fb)) end
			leg.fout = Fw
			local K, F2 = legIK(Hw, Fw, L1 * sc, L2 * sc, bodyCF:VectorToWorldSpace(leg.pole))
			frames[leg.gU] = segFrame(Hw, K, upRef)
			frames[leg.gL] = segFrame(K, F2, upRef)
		end

		local list = D.list
		local n = #list
		if math.abs(sc - S.lastSc) > 0.001 then
			S.lastSc = sc
			for k = 1, n do
				local e = list[k]
				e.p.Size = e.size * sc
			end
		end
		local parts, cfs = table.create(n), table.create(n)
		for k = 1, n do
			local e = list[k]
			parts[k] = e.p
			cfs[k] = frames[e.g] * CFrame.new(e.pos * sc) * e.rot
		end
		Workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)

		local col = C_IDLE
		if Dr.ctrl then
			col = C_CTL
		elseif Tg then
			col = (S.sees and not S.far) and C_MON or C_WARN
		end
		if col ~= S.col then
			S.col = col
			for _, c in ipairs(D.cores) do c.Color = col end
			D.disc.Color = col
			D.light.Color = col
		end
		D.disc.Transparency = DC.Walk and 1 or (0.4 + 0.12 * sin(t * 7))

		if Dr.ctrl then
			controlCamera(dt)
			updateHud(dt, hrp)
		end
		local okv, ev = pcall(thermalUpdate, dt)
		if not okv then dbg("erro termica: " .. tostring(ev)) end
		pcall(updateBox)
		local okm, em = pcall(mapUpdate, dt, hrp)
		if not okm then
			map.show = false
			if map.gui then map.gui.Enabled = false end
			dbg("erro mapa: " .. tostring(em))
		end
		S.tagT = S.tagT - dt
		if S.tagT <= 0 then
			S.tagT = 0.12
			updateTag(hrp.Position)
		end
	end

	Dr.cerEnd = function()
		if Dr.cerWS then
			local _, hum = charParts()
			if hum then pcall(function() hum.WalkSpeed = Dr.cerWS end) end
			Dr.cerWS = nil
		end
	end

	Dr.cerStep = function(dt, u, hrp, cf, chest)
		local look = V3(cf.LookVector.X, 0, cf.LookVector.Z)
		look = look.Magnitude > 0.01 and look.Unit or V3(0, 0, -1)
		local rightV = V3(cf.RightVector.X, 0, cf.RightVector.Z)
		rightV = rightV.Magnitude > 0.01 and rightV.Unit or V3(1, 0, 0)
		local up = V3(0, 1, 0)
		local P0 = S.placeP
		-- linha do tempo: tira do peito (A,B) -> leva até em cima do chão (C) -> desce (E) -> segura + CLICK -> solta (Dd)
		local A, B, C, E, Dd = 0.16, 0.28, 0.48, 0.56, 0.74
		local pluck = chest + look * 0.45 + up * 0.12
		local over = P0 + up * 0.5
		local mid = pluck:Lerp(over, 0.5) + look * 0.35 + up * 0.3
		local H, cr
		local function fl2(k) return k * 0.55 + sm01(k) * 0.45 end -- ease que não zera a velocidade nas emendas
		if u < A then
			local k = sm01(u / A)
			H, cr = chest, 0.15 * k
		elseif u < B then
			local k = fl2((u - A) / (B - A))
			H = chest:Lerp(pluck, k) + rightV * sin(k * math.pi) * 0.1
			cr = 0.15 + 0.1 * k
		elseif u < C then
			local k = fl2((u - B) / (C - B))
			H = pluck:Lerp(mid, k):Lerp(mid:Lerp(over, k), k)
			cr = 0.25 + 0.75 * k
		elseif u < E then
			local k = fl2((u - C) / (E - C))
			H, cr = over:Lerp(P0 + up * 0.2, k), 1
		elseif u < Dd then
			-- segura o mini bot rente ao chão enquanto a mão esquerda dá o click
			H, cr = P0 + up * 0.2, 1
		else
			local k = sm01((u - Dd) / 0.22)
			H = (P0 + up * 0.2):Lerp(P0 + up * 1.5 - look * 0.4, k)
			cr = 1 - k
		end

		-- FIX DO BRAÇO PARANDO NO MEIO: guarda o alvo "puro" (o regulador do agachamento usa ele)
		-- e, se mesmo agachado o braço não alcançar, o mini bot fica preso na mão (nunca separa do braço)
		S.cerHraw = H
		if u < Dd and S.cerSh and S.cerRch then
			local off = H - S.cerSh
			if off.Magnitude > S.cerRch then
				H = S.cerSh + off.Unit * S.cerRch
			end
		end
		S.cerH, S.cerC, S.cerU = H, cr, u
		if u < Dd then S.cerLT = H end -- ponto onde o dedo esquerdo vai clicar

		-- BRAÇO ESQUERDO: chega por cima do mini bot, aperta (click) e recua antes de soltar
		local lw = 0
		if u > 0.50 then
			if u < 0.58 then
				lw = sm01((u - 0.50) / 0.08)
			elseif u < 0.69 then
				lw = 1
			elseif u < 0.77 then
				lw = 1 - sm01((u - 0.69) / 0.08)
			end
		end
		local dip = 0
		if u > 0.62 and u < 0.67 then dip = sin((u - 0.62) / 0.05 * math.pi) end
		S.cerLW, S.cerDip = lw, dip
		if u >= 0.645 and not S.cerClicked then
			S.cerClicked = true
			playSound("rbxasset://sounds/electronicpingshort.wav", 0.4, 1.4) -- som de ativação (o mesmo que já existia)
		end

		if u < Dd then
			S.pos = H + up * 0.1
			S.scaleBase = SC0 * (1 + 0.12 * sin(u * 38)) * (1 + 0.3 * dip)
			S.unfold = 0
			S.exP = -HALF_PI * (1 - sm01((u - B) / (C - B)))
			S.exR = 0
			S.grounded = false
			S.skipVel = true
		else
			if not S.touched then
				S.touched, S.grounded, S.vy, S.fi = true, true, 0, false
				S.pos = V3(P0.X, P0.Y + DC.BodyHeight * 0.14, P0.Z)
				S.dv = -3
				S.pkv = -1.2
				S.skipVel = true
			end
			S.exP, S.exR = 0, 0
			local g = clamp((u - Dd) / 0.26, 0, 1)
			S.scaleBase = lerp(SC0, 1, easeOutBack(g))
			S.unfold = sm01((u - Dd - 0.02) / 0.3)
			W.walkVertical(dt, hrp)
		end
		return atan2(-look.X, -look.Z), 0, 12
	end

	Dr.cerPose = function(dt)
		if not (D and S.state == "emerge" and S.cer and S.cerH) then return end
		local ch, hum, hrp = charParts()
		if not ch or hum.FloorMaterial == Enum.Material.Air then return end
		if not Rig or Rig.ch ~= ch or not Rig.hrp.Parent then Rig = buildRig(ch) end
		if not Rig then return end
		local J = Rig.J
		local u, c = S.cerU, S.cerC
		local w = clamp(math.min(u / 0.08, (1 - u) / 0.1), 0, 1)
		local function set(j, tf)
			if j and tf then j.Transform = j.Transform:Lerp(tf, w) end
		end
		-- ===== molas: dao inercia, overshoot e acomodacao (nada de movimento seco) =====
		local now = os.clock()
		local sp = S.cerSp
		if not sp then sp = {} S.cerSp = sp end
		local hStep = math.min(dt, 1 / 30)
		local function spr(key, goal, stiff, damp)
			local st = sp[key]
			if not st then st = { x = goal, v = 0 } sp[key] = st end
			st.v = st.v + ((goal - st.x) * stiff - st.v * damp) * hStep
			st.x = st.x + st.v * hStep
			return st.x
		end
		local breath = sin(now * 2.6)
		local sway = sin(now * 1.45 + 0.6)

		-- AGACHAMENTO SEM AFUNDAR NO CHAO (pes plantados abaixo do quadril: joelho = 2 x quadril)
		-- a mola faz o corpo descer com peso, passar um pouquinho e assentar; levantar tem o mesmo balanço
		local cS = math.max(spr("c", c, 80, 10), 0)
		-- regulador de alcance: se o braço não chega no mini bot, agacha e inclina um pouco mais
		local ext = clamp(S.cerExt or 0, 0, 1)
		cS = cS * (1 + 0.27 * ext)
		local hasKnee = J.rkn ~= nil and J.lkn ~= nil
		local legH = (Rig.isR15 and hum.HipHeight > 0.5) and hum.HipHeight or 2
		local hipDeg = hasKnee and (64 * cS) or 0
		local drop = hasKnee and (legH - 0.2) * (1 - cos(rad(hipDeg))) * 0.97 or 0
		local leanDeg = 28 * cS

		-- ===== CABECA OLHA PRA MAO =====
		-- calcula a direção cabeça -> mão (mini bot) no referencial do personagem
		local head = ch:FindFirstChild("Head")
		local yawGoal, dGoal = 0, 20
		if head then
			local v = hrp.CFrame:VectorToObjectSpace(S.cerH - head.Position)
			local hor = math.sqrt(v.X * v.X + v.Z * v.Z)
			yawGoal = deg(atan2(v.X, -v.Z))
			dGoal = deg(atan2(-v.Y, math.max(hor, 0.05))) -- graus pra baixo
		end
		local yawS = spr("yaw", clamp(yawGoal, -80, 80), 110, 13) -- a cabeça persegue a mão com um leve atraso
		local dS = spr("d", clamp(dGoal, -20, 85), 110, 13)
		local waistFwd = 10 * cS + clamp((dS - 35) * 0.3, 0, 16) + 34 * ext * math.min(cS, 1) -- o tronco ajuda quando a cabeça já está muito baixa
		local twistR = 0.35 * clamp(yawS, -60, 60) + 8 * cS -- o tronco gira junto, a cabeça completa o resto
		local neckX = clamp((leanDeg + waistFwd) - dS, -50, 30) - breath * 0.8
		local neckY = clamp(twistR - yawS, -55, 55)

		-- peso do corpo: o ombro direito desce na direção da mão, com respiração e balanço sutil
		local rollDeg = spr("roll", -5 * cS, 60, 9) + sway * 1.1 * (1 - 0.5 * cS)

		set(J.root, J.root.Transform * jointRot(J.root, CFrame.new(0, -drop, 0) * angs(-leanDeg, 0, rollDeg)))
		if J.waist then set(J.waist, jointRot(J.waist, angs(-waistFwd + breath * 1.2 * (1 - 0.5 * cS), -twistR, -rollDeg * 1.4))) end
		if J.neck then set(J.neck, jointRot(J.neck, angs(neckX, neckY, -yawS * 0.08))) end
		if hasKnee then
			for sd, info in pairs({
				[1] = { J.rhip, J.rkn, J.ran },
				[-1] = { J.lhip, J.lkn, J.lan },
			}) do
				local hip, kn, an = info[1], info[2], info[3]
				if hip then set(hip, jointRot(hip, angs(hipDeg + leanDeg, 0, sd * 10 * cS))) end
				if kn then set(kn, jointRot(kn, angs(-2 * hipDeg, 0, 0))) end
				if an then set(an, jointRot(an, angs(hipDeg, 0, 0))) end
			end
		end

		-- braço esquerdo livre: só contrapeso, com inércia (balança atrás do corpo e acomoda)
		local lsX = spr("lsx", -16 * cS + breath * 1.5, 60, 7)
		local lsZ = spr("lsz", -(10 + 8 * cS) + sway * 1.5, 60, 7)
		local lelX = spr("lel", 20 + 16 * cS, 60, 7)
		if J.lsh then set(J.lsh, jointRot(J.lsh, angs(lsX, 0, lsZ))) end
		if J.lel then set(J.lel, jointRot(J.lel, angs(lelX, 0, 0))) end

		-- SO O BRACO DIREITO pega o mini bot do peito e leva ate o chao
		local chain = Rig.armR
		local cf = hrp.CFrame
		local shP = predCF(Rig, chain.sh.Part0) * chain.sh.C0.Position
		local errR = ((S.cerHraw or S.cerH) - shP).Magnitude - chain.reach * 0.93
		-- v38: o braço ESQUERDO também entra no regulador (antes só o direito agachava/inclinava mais)
		if (S.cerLW or 0) > 0.05 and S.cerLT and Rig.armL then
			local shLp = predCF(Rig, Rig.armL.sh.Part0) * Rig.armL.sh.C0.Position
			local errL = (S.cerLT + V3(0, 0.34, 0) - shLp).Magnitude - Rig.armL.reach * 0.93
			errR = math.max(errR, errL)
		end
		S.cerExt = clamp((S.cerExt or 0) + clamp(errR, -0.5, 1.2) * 5 * hStep, 0, 1)
		S.cerSh, S.cerRch = shP, chain.reach
		local sh, el = solveArm(chain, predCF(Rig, chain.sh.Part0), S.cerH, 1, cf.RightVector, cf.UpVector, -cf.LookVector)
		set(chain.sh, sh)
		set(chain.elbow, el)

		-- braço esquerdo: vai até o mini bot, aperta e volta (mistura com o contrapeso)
		local lw = S.cerLW or 0
		local armL = Rig.armL
		if lw > 0.001 and armL and S.cerLT then
			local tgtL = S.cerLT + V3(0, 0.34 - 0.22 * (S.cerDip or 0), 0)
			local shL, elL = solveArm(armL, predCF(Rig, armL.sh.Part0), tgtL, -1, cf.RightVector, cf.UpVector, -cf.LookVector)
			local kk = lw * w
			if shL then armL.sh.Transform = armL.sh.Transform:Lerp(shL, kk) end
			if elL and armL.elbow then armL.elbow.Transform = armL.elbow.Transform:Lerp(elL, kk) end
		end
	end

	-- v38: ACHA ATÉ ONDE O MINI BOT PODE SER COLOCADO SEM PASSAR DO ALCANCE DOS BRAÇOS
	-- simula a postura agachada (mesma conta do cerPose, com folga) e escolhe a maior distância
	-- à frente em que o braço direito (segura) e o esquerdo (click) ainda alcançam o mini bot.
	Dr.cerFitPlace = function(R, pf, fMax, fMin)
		local J, hum = R.J, R.hum
		local cS = 1.13
		local hasKnee = J.rkn ~= nil and J.lkn ~= nil
		local legH = (R.isR15 and hum.HipHeight > 0.5) and hum.HipHeight or 2
		local hipDeg = hasKnee and (64 * cS) or 0
		local drop = hasKnee and (legH - 0.2) * (1 - cos(rad(hipDeg))) * 0.97 or 0
		local leanDeg = 28 * cS
		local waistFwd = 10 * cS + 6 + 17
		local jr, jw = J.root, J.waist
		local oldR, oldW = jr.Transform, jw and jw.Transform
		local okS, shR, shL = pcall(function()
			jr.Transform = jr.Transform * jointRot(jr, CFrame.new(0, -drop, 0) * angs(-leanDeg, 0, 0))
			if jw then jw.Transform = jointRot(jw, angs(-waistFwd, 0, 0)) end
			return predCF(R, R.armR.sh.Part0) * R.armR.sh.C0.Position, predCF(R, R.armL.sh.Part0) * R.armL.sh.C0.Position
		end)
		jr.Transform = oldR
		if jw and oldW then jw.Transform = oldW end
		if not okS or not shR then return fMax end
		local f = fMax
		while f >= fMin do
			local P = pf(f)
			if (P + V3(0, 0.2, 0) - shR).Magnitude <= R.armR.reach * 0.9
				and (P + V3(0, 0.54, 0) - shL).Magnitude <= R.armL.reach * 0.9 then
				return f
			end
			f = f - 0.05
		end
		return fMin
	end

	Dr.launch = function()
		if D then return end
		local ch, hum, hrp = charParts()
		if not ch then return end
		D = build()
		Dr.out = true
		D.folder = mk("Folder", { Name = "SpiderDrone_JXz" }, Workspace)
		D.model.Parent = D.folder
		D.rp = paramsFor(false)
		local chest = chestPoint(ch, hrp)
		resetState(chest, hrp)
		local tor = ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso") or hrp
		D.a1 = mk("Attachment", { Position = V3(0, tor.Size.Y * 0.12, -tor.Size.Z * 0.5) }, tor)
		local a2 = mk("Attachment", { Position = V3(0, 0, 0.95) }, D.abd)
		D.beam = mk("Beam", {
			Attachment0 = D.a1,
			Attachment1 = a2,
			Width0 = 0.06,
			Width1 = 0.04,
			Color = ColorSequence.new(Color3.new(1, 1, 1)),
			LightEmission = 0.4,
			FaceCamera = true,
			Segments = 1,
			Transparency = NumberSequence.new(0.1),
		}, D.model)
		if hum.FloorMaterial ~= Enum.Material.Air and not Sw.on and not Cl.isOn() and not Z.g and not P.engaged then
			S.cer = true
			S.cerSp = {}
			S.cerExt, S.cerHraw, S.cerSh, S.cerRch = 0, nil, nil, nil
			S.cerLW, S.cerDip, S.cerLT, S.cerClicked = 0, 0, nil, false
			local fl = V3(hrp.CFrame.LookVector.X, 0, hrp.CFrame.LookVector.Z).Unit
			local rt = V3(hrp.CFrame.RightVector.X, 0, hrp.CFrame.RightVector.Z).Unit
			-- mini bot colocado BEM NA FRENTE (na linha da cabeça), longe das pernas; ajuste PLACE_FWD pra aproximar/afastar
			local PLACE_FWD = 2.3
			local PLACE_MIN = 1.2 -- nunca mais perto que isso (senão encosta nas pernas)
			local function placeAt(f)
				local base = hrp.Position + fl * f + rt * 0.2
				local r = Workspace:Raycast(V3(base.X, hrp.Position.Y, base.Z), V3(0, -12, 0), D.rp)
				return r and r.Position or (base - V3(0, 3, 0))
			end
			-- v38: ajusta a distância ao ALCANCE REAL dos braços (antes ficava fora do alcance e o braço ficava no torso)
			if not Rig or Rig.ch ~= ch or not Rig.hrp.Parent then Rig = buildRig(ch) end
			if Rig and Rig.armR and Rig.armL and Rig.J.root then
				local okF, fOut = pcall(Dr.cerFitPlace, Rig, placeAt, PLACE_FWD, PLACE_MIN)
				if okF and fOut then PLACE_FWD = fOut end
			end
			S.placeP = placeAt(PLACE_FWD)
			if D.beam then
				D.beam:Destroy()
				D.beam = nil
			end
			Dr.cerEnd()
			Dr.cerWS = hum.WalkSpeed
			hum.WalkSpeed = 0
		end
		Dr.step(0.016)
	end

	Dr.recall = function()
		if not D or S.state == "retract" then return end
		Dr.cerEnd()
		S.cer = false
		if Dr.ctrl then Dr.exitControl() end
		clearTarget()
		S.pendingCtrl = false
		local ch2, _, hrp2 = charParts()
		local d0 = 6
		if ch2 then d0 = (chestPoint(ch2, hrp2) - S.pos).Magnitude end
		S.state = "retract"
		S.rt = 0
		S.rAnt = DC.RetractWind
		S.rDur = S.rAnt + clamp(0.5 + d0 / 110, 0.55, 1.1)
		S.r0 = S.pos
		S.rSc = S.scaleBase or 1
		S.rUnf = S.unfold or 1
		S.launched = false
		S.exP, S.exR = 0, 0
	end

	Dr.toggleLaunch = function()
		if D then
			if S.state ~= "retract" then Dr.recall() end
		else
			Dr.launch()
		end
	end

	Dr.targetKey = function()
		if not D or S.state == "retract" then
			dbg("Lance o mini bot primeiro (Y).")
			return
		end
		local info = pickTarget()
		if info and Tg and ((info.model and info.model == Tg.model) or (not info.model and info.part == Tg.part)) then
			-- mirou no mesmo alvo já marcado: desmarca
			clearTarget()
			dbg("Alvo desmarcado.")
		elseif info then
			setTarget(info)
			local tp = tgPos() or S.pos
			S.orbit = atan2(S.pos.Z - tp.Z, S.pos.X - tp.X)
			S.losT = 0
			S.sees = true
		elseif Tg then
			clearTarget()
		else
			dbg("Nenhum alvo ali. Mire em alguém ou em algo e aperte U.")
		end
	end

	Dr.untarget = function()
		if Tg then
			clearTarget()
			dbg("Alvo desmarcado. Mini bot voltou pra você.")
		end
	end

	-- botão ALVO: se já tem alvo, desmarca; senão marca
	Dr.targetButton = function()
		if Tg then Dr.untarget() else Dr.targetKey() end
	end

	Dr.enterControl = function()
		if Dr.ctrl then return end
		local ch, hum, hrp = charParts()
		if not ch then return end
		if not D then
			Dr.launch()
			if D then S.pendingCtrl = true end
			return
		end
		if S.state == "emerge" then
			S.pendingCtrl = true
			return
		end
		if S.state == "retract" then return end
		if Cl.isOn() then
			dbg("Saia da parede para controlar o mini bot.")
			return
		end
		if Sw.on then releaseWeb(true) end
		if Z.drop then Z.drop() end
		disengage()
		if hum.FloorMaterial == Enum.Material.Air and not hum.Sit then
			dbg("Pouse no chão para controlar o mini bot.")
			return
		end
		local cam = Workspace.CurrentCamera
		Dr.ctrl = true
		S.saved = { fov = cam.FieldOfView, mouseIcon = UIS.MouseIconEnabled, anchored = hrp.Anchored }
		hrp.AssemblyLinearVelocity = V3(0, 0, 0)
		hrp.Anchored = true
		S.cyaw, S.cpitch = S.yaw, clamp(S.pitch, -1.2, 1.2)
		S.camSurf = false
		S.cvel = S.vel * 0.5
		S.camPos = nil
		S.ctrlT = 0
		S.blendFrom = cam.CFrame
		S.blend = 0
		S.lastHp = hum.Health
		S.hpConn = hum.HealthChanged:Connect(function(h)
			if h < (S.lastHp or h) - 0.01 then
				dbg("Dano recebido: conexão com o mini bot cortada.")
				Dr.exitControl()
			end
			S.lastHp = h
		end)
		UIS.MouseIconEnabled = false
		bar.Visible = false
		resetSignalFx()
		hudGui.Enabled = true
		applyView()
		visApply()
	end

	Dr.exitControl = function()
		if not Dr.ctrl then return end
		Dr.ctrl = false
		local sv = S.saved or {}
		if S.hpConn then
			S.hpConn:Disconnect()
			S.hpConn = nil
		end
		S.mobUp, S.mobDown, S.mobTurbo = false, false, false
		pcall(function()
			local c = player.Character
			local r = c and c:FindFirstChild("HumanoidRootPart")
			if r then r.Anchored = sv.anchored or false end
		end)
		local cam = Workspace.CurrentCamera
		if cam then
			cam.CameraType = Enum.CameraType.Custom
			local c = player.Character
			local h = c and c:FindFirstChildOfClass("Humanoid")
			if h then cam.CameraSubject = h end
			if sv.fov then cam.FieldOfView = sv.fov end
		end
		UIS.MouseBehavior = Enum.MouseBehavior.Default
		UIS.MouseIconEnabled = sv.mouseIcon ~= false
		bar.Visible = true
		if hudGui then hudGui.Enabled = false end
		resetSignalFx()
		applyView()
		visApply()
	end

	Dr.toggleControl = function()
		if Dr.ctrl then Dr.exitControl() else Dr.enterControl() end
	end

	Dr.toggleView = function()
		viewMode = viewMode == 1 and 3 or 1
		if S then S.camPos = nil end
		if Dr.ctrl then applyView() end
		ui.sig = nil
	end

	Dr.reset = function()
		pcall(Dr.exitControl)
		destroyDrone()
	end

	Dr.destroy = function()
		pcall(Dr.reset)
		pcall(function() RunService:UnbindFromRenderStep("SpiderDroneJXz") end)
		pcall(function() if hudGui then hudGui:Destroy() end end)
		pcall(function() if map.gui then map.gui:Destroy() end end)
		pcall(visApply)
	end

	track(UIS.InputBegan:Connect(function(input, gp)
		if gp then return end
		local k = input.KeyCode
		if Z.venom and Z.venom.on then return end -- Venom não tem mini bot
		if k == DC.LaunchKey then
			safeCall(Dr.toggleLaunch)
		elseif k == DC.TargetKey then
			safeCall(Dr.targetKey)
		elseif k == DC.ClearKey then
			safeCall(Dr.untarget)
		elseif k == DC.VisionKey then
			safeCall(Dr.cycleVision)
		elseif k == DC.ControlKey then
			safeCall(Dr.toggleControl)
		elseif k == DC.ViewKey then
			safeCall(Dr.toggleView)
		elseif input.UserInputType == Enum.UserInputType.MouseButton1 and Dr.ctrl then
			safeCall(Dr.targetKey)
		end
	end))

	local touchLook = {}

	track(UIS.InputBegan:Connect(function(input, gp)
		if input.UserInputType ~= Enum.UserInputType.Touch then return end
		local cam = Workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		touchLook[input] = (not gp) and input.Position.X > vp.X * 0.5
	end))

	track(UIS.InputEnded:Connect(function(input)
		touchLook[input] = nil
	end))

	track(UIS.InputChanged:Connect(function(input, gp)
		if not Dr.ctrl or gp then return end
		if input.UserInputType == Enum.UserInputType.MouseWheel then
			if viewMode == 3 then
				S.camDist = clamp(S.camDist - input.Position.Z * 1.5 * SCL, DC.CamMin * SCL, DC.CamMax * SCL)
			end
		elseif input.UserInputType == Enum.UserInputType.Touch and touchLook[input] then
			S.tdx = S.tdx + input.Delta.X
			S.tdy = S.tdy + input.Delta.Y
		end
	end))

	buildHud()
	buildPanel()

	RunService:BindToRenderStep("SpiderDroneJXz", Enum.RenderPriority.Camera.Value + 2, function(dt)
		-- modo Venom: esconde os botões e recolhe o mini bot
		local venom = Z.venom ~= nil and Z.venom.on
		local launch = panel and panel:FindFirstChild("DroneLancar")
		if launch then launch.Visible = not venom end
		if venom and D then pcall(Dr.reset) end
		local ok, e = pcall(Dr.step, dt)
		if not ok then
			errN = errN + 1
			dbg("erro mini bot: " .. tostring(e))
			if errN > 8 then
				errN = 0
				pcall(Dr.reset)
			end
		end
	end)
end

do
	local g = Z.gl

	local function topOf(p) return p.CFrame * V3(0, p.Size.Y / 2, 0) end
	local function botOf(p) return p.CFrame * V3(0, -p.Size.Y / 2, 0) end

	local function sidePoints(ch, r15, sd)
		local pre = sd == 1 and "Right" or "Left"
		if r15 then
			local ua = ch:FindFirstChild(pre .. "UpperArm")
			local hd = ch:FindFirstChild(pre .. "Hand")
			local ul = ch:FindFirstChild(pre .. "UpperLeg")
			local ft = ch:FindFirstChild(pre .. "Foot")
			if not (ua and hd and ul and ft) then return nil end
			return topOf(ua), botOf(hd), topOf(ul), botOf(ft)
		end
		local arm = ch:FindFirstChild(pre .. " Arm")
		local leg = ch:FindFirstChild(pre .. " Leg")
		if not (arm and leg) then return nil end
		return topOf(arm), botOf(arm), topOf(leg), botOf(leg)
	end

	local function tri(a, b, c, w1, w2)
		local ab, ac, bc = b - a, c - a, c - b
		local abd, acd, bcd = ab:Dot(ab), ac:Dot(ac), bc:Dot(bc)
		if abd > acd and abd > bcd then
			c, a = a, c
		elseif acd > bcd and acd > abd then
			a, b = b, a
		end
		ab, ac, bc = b - a, c - a, c - b
		local cr = ac:Cross(ab)
		if cr.Magnitude < 1e-3 or bc.Magnitude < 1e-3 then
			w1.Size = V3(0.05, 0.05, 0.05)
			w2.Size = V3(0.05, 0.05, 0.05)
			return
		end
		local right = cr.Unit
		local up = bc:Cross(right).Unit
		local back = bc.Unit
		local height = math.abs(ab:Dot(up))
		w1.Size = V3(0.05, math.max(height, 0.05), math.max(math.abs(ab:Dot(back)), 0.05))
		w2.Size = V3(0.05, math.max(height, 0.05), math.max(math.abs(ac:Dot(back)), 0.05))
		w1.CFrame = CFrame.fromMatrix((a + b) / 2, right, up, back)
		w2.CFrame = CFrame.fromMatrix((a + c) / 2, -right, up, -back)
	end

	local webLines
	local function webTopology()
		if webLines then return webLines end
		local lines = {}
		local function straight(x1, y1, x2, y2, n)
			local pts = {}
			for i = 0, n do
				local a = i / n
				pts[#pts + 1] = { x1 + (x2 - x1) * a, y1 + (y2 - y1) * a }
			end
			lines[#lines + 1] = pts
		end
		straight(0, 0, 1, 0, 4)
		straight(0, 0, 0, 1, 8)
		straight(1, 0, 0, 1, 4)
		local N, K = 5, 6
		for i = 1, N do
			local t = i / (N + 1)
			straight(0, t, t, 0, 4)
		end
		local sag = Config.GlideWebSag
		for k = 1, K - 1 do
			local r = k / K
			local hx, hy = 1 - r, r
			local pts = {}
			for i = 1, N do
				local t0, t1 = i / (N + 1), (i + 1) / (N + 1)
				local ax, ay = hx * t0, hy * t0
				local bx, by = hx * t1, hy * t1
				local cx = (ax + bx) / 2 - sag * 1.4142
				local cy = (ay + by) / 2 + sag * 1.4142
				if i == 1 then pts[#pts + 1] = { ax, ay } end
				pts[#pts + 1] = { 0.25 * ax + 0.5 * cx + 0.25 * bx, 0.25 * ay + 0.5 * cy + 0.25 * by }
				pts[#pts + 1] = { bx, by }
			end
			lines[#lines + 1] = pts
		end
		webLines = lines
		return lines
	end

	g.clear = function()
		g.wings = false
		g.panels, g.holder = nil, nil
		if g.folder then
			pcall(function() g.folder:Destroy() end)
			g.folder = nil
		end
		if g.trails then
			for _, t in ipairs(g.trails) do
				for _, o in ipairs(t) do pcall(function() o:Destroy() end) end
			end
			g.trails = nil
		end
	end

	g.build = function()
		g.clear()
		local f = Instance.new("Folder")
		f.Name = "SpiderGlide_JXz"
		f.Parent = Workspace
		g.folder = f

		g.panels = {}
		local lines = webTopology()
		for _, sd in ipairs({ 1, -1 }) do
			local p = Instance.new("Part")
			p.Name = "AsaTeia"
			p.Anchored = true
			p.CanCollide = false
			p.CanQuery = false
			p.CanTouch = false
			p.Massless = true
			p.CastShadow = false
			p.Transparency = 1
			p.Size = V3(0.2, 0.2, 0.2)
			p.Parent = f
			local nodes, beams = {}, {}
			for _, pts in ipairs(lines) do
				local prev
				for _, pc in ipairs(pts) do
					local ca, cb = clamp(pc[1], 0, 1), clamp(pc[2], 0, 1)
					local at = Instance.new("Attachment")
					at.Parent = p
					nodes[#nodes + 1] = { att = at, a = ca, b = cb, w = 2 * math.sqrt(ca * cb), ph = ca * 5 + cb * 3 }
					if prev then
						local bm = Instance.new("Beam")
						bm.Attachment0 = prev
						bm.Attachment1 = at
						bm.FaceCamera = true
						bm.Segments = 1
						bm.Width0 = Config.GlideWebWidth
						bm.Width1 = Config.GlideWebWidth
						bm.LightEmission = 0.6
						bm.LightInfluence = 0
						bm.Color = ColorSequence.new(Config.WebColor)
						bm.Transparency = NumberSequence.new(1)
						bm.Parent = p
						beams[#beams + 1] = bm
					end
					prev = at
				end
			end
			g.panels[sd] = { part = p, nodes = nodes, beams = beams, fade = -1 }
		end

		g.trails = {}
		local ch = player.Character
		if ch then
			for _, sd in ipairs({ 1, -1 }) do
				local pre = sd == 1 and "Right" or "Left"
				local hd = ch:FindFirstChild(pre .. "Hand") or ch:FindFirstChild(pre .. " Arm")
				if hd then
					local a0 = Instance.new("Attachment")
					a0.Name = "SpiderGlideA0"
					a0.Position = V3(0.5, -hd.Size.Y * 0.5, 0)
					a0.Parent = hd
					local a1 = Instance.new("Attachment")
					a1.Name = "SpiderGlideA1"
					a1.Position = V3(-0.5, -hd.Size.Y * 0.5, 0)
					a1.Parent = hd
					local tr = Instance.new("Trail")
					tr.Attachment0 = a0
					tr.Attachment1 = a1
					tr.Lifetime = 0.4
					tr.FaceCamera = true
					tr.LightEmission = 0.7
					tr.LightInfluence = 0
					tr.Color = ColorSequence.new(Config.WebColor)
					tr.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(1, 1) })
					tr.Enabled = false
					tr.Parent = hd
					g.trails[#g.trails + 1] = { a0, a1, tr }
				end
			end
		end
		g.wings = true
	end

	g.render = function(dt)
		if not g.wings then return end
		if not g.on and g.open <= 0.01 then
			g.clear()
			return
		end
		local ch = player.Character
		if not (ch and Rig and Rig.ch == ch and g.panels) then return end
		local o = sm01(g.open)
		g.wt = (g.wt or 0) + dt
		local tt = g.wt
		local R = {}
		for _, sd in ipairs({ 1, -1 }) do
			local sh, wr, hp, an = sidePoints(ch, Rig.isR15, sd)
			R[sd] = sh and { sh, wr, hp, an } or false
		end
		if R[1] and R[-1] then
			local midS = (R[1][1] + R[-1][1]) / 2
			local midH = (R[1][3] + R[-1][3]) / 2
			local downv = midH - midS
			if downv.Magnitude > 0.5 then
				local down = downv.Unit
				local ins = Config.GlideWebInset
				for _, sd in ipairs({ 1, -1 }) do
					local pn = g.panels[sd]
					local sh, wr, hp, an = R[sd][1], R[sd][2], R[sd][3], R[sd][4]
					local lat = sh - midS
					if pn and lat.Magnitude > 0.2 then
						local out = lat.Unit
						local Bs = midS + lat * 0.667 + down * ins + out * 0.05
						local Bh = midH + (hp - midH) * 2 + out * 0.05
						local P1 = wr + down * ins
						local legv = an - hp
						local legd = legv.Magnitude > 0.1 and legv.Unit or down
						local perp = out - legd * out:Dot(legd)
						perp = perp.Magnitude > 0.1 and perp.Unit or out
						local Ba = hp:Lerp(an, Config.GlideWebLeg) + perp * Config.GlideWebLegGap
						local d1 = (Bh - Bs).Magnitude
						local d2 = (Ba - Bh).Magnitude
						if d1 + d2 > 0.8 then
							local bh = clamp(d1 / (d1 + d2), 0.08, 0.92)
							local P1o = Bs:Lerp(P1, o)
							local nrm = (P1 - Bs):Cross(Ba - Bs)
							nrm = nrm.Magnitude > 0.01 and nrm.Unit or V3(0, 1, 0)
							local amp = Config.GlideWebFlutter * o
							for _, nd in ipairs(pn.nodes) do
								local beta = nd.b
								local Bp
								if beta <= bh then
									Bp = Bs:Lerp(Bh, beta / bh)
								else
									Bp = Bh:Lerp(Ba, (beta - bh) / (1 - bh))
								end
								local Hp = P1o:Lerp(Ba, beta)
								local sv = beta < 0.999 and clamp(nd.a / (1 - beta), 0, 1) or 0
								local wv = amp * nd.w * (sin(tt * 7 + nd.ph) + 0.5 * sin(tt * 13 + nd.ph * 1.7))
								nd.att.WorldPosition = Bp:Lerp(Hp, sv) + nrm * wv
							end
							if pn.fade ~= o then
								pn.fade = o
								local ts = NumberSequence.new(1 - o)
								for _, bm in ipairs(pn.beams) do bm.Transparency = ts end
							end
						end
					end
				end
			end
		end
		if g.trails then
			local on = g.on and o > 0.5
			for _, t in ipairs(g.trails) do
				if t[3] and t[3].Parent then t[3].Enabled = on end
			end
		end
	end

	g.btn = makeAbilityButton({
		name = "Planador",
		label = "PLANADOR",
		key = "P",
		x = -81,
		y = 42,
		onDown = function() safeCall(g.toggle) end,
	})
	g.btn.st.Text = "DESLIGADO"
	Instance.new("UIScale", g.btn.face.Parent).Scale = 0.6

	-- botão TENTÁCULOS (J): recolhe atrás das costas / solta de novo
	local function tentSound(rev)
		pcall(function()
			local s = Instance.new("Sound")
			s.SoundId = "rbxassetid://126937807303854"
			s.Volume = 1
			s.Parent = Workspace
			if not rev then
				s:Play()
				Debris:AddItem(s, 8)
				return
			end
			task.spawn(function()
				local t0 = os.clock()
				while not s.IsLoaded and os.clock() - t0 < 3 do task.wait() end
				local len = s.TimeLength
				if len <= 0 then s:Destroy() return end
				Debris:AddItem(s, len + 2)
				s.PlaybackSpeed = -1
				s.TimePosition = len
				s:Play()
				task.wait(0.15)
				if not s.Parent then return end
				if s.PlaybackSpeed >= 0 or s.TimePosition >= len - 0.05 then
					s:Stop()
					s.PlaybackSpeed = 1
					local pos = len
					local last = os.clock()
					s.TimePosition = pos
					s:Play()
					while s.Parent and pos > 0 do
						task.wait()
						local now = os.clock()
						pos = pos - (now - last)
						last = now
						s.TimePosition = math.max(pos, 0)
					end
					s:Stop()
				end
			end)
		end)
	end

	Z.tentToggle = function()
		if not (Z.venom and Z.venom.on) then return end
		Z.tentHide = not Z.tentHide
		Z.tbtn.st.Text = Z.tentHide and "GUARDADOS" or "SOLTOS"
		Z.paint(Z.tbtn, not Z.tentHide)
		tentSound(Z.tentHide)
	end
	Z.tbtn = makeAbilityButton({
		name = "Tentaculos",
		label = "TENTÁCULOS",
		key = "J",
		x = -81,
		y = -18,
		onDown = function() safeCall(Z.tentToggle) end,
	})
	Z.tbtn.st.Text = "SOLTOS"
	Z.paint(Z.tbtn, true)
	Instance.new("UIScale", Z.tbtn.face.Parent).Scale = 0.6
	Z.tbtn.face.Parent.Visible = false

	do
		local holder = g.btn.face:FindFirstChild("Icone")
		local parts = {}
		if holder then
			for _, c in ipairs(holder:GetChildren()) do c:Destroy() end
			local ic = Instance.new("Frame")
			ic.AnchorPoint = Vector2.new(0.5, 0.5)
			ic.Position = UDim2.fromScale(0.5, 0.5)
			ic.Size = UDim2.fromOffset(44, 34)
			ic.BackgroundTransparency = 1
			ic.Parent = holder
			local function bar(w, h, x, y, rot)
				local f = Instance.new("Frame")
				f.AnchorPoint = Vector2.new(0.5, 0.5)
				f.Position = UDim2.fromOffset(x, y)
				f.Size = UDim2.fromOffset(w, h)
				f.Rotation = rot
				f.BackgroundColor3 = UI.Text
				f.BorderSizePixel = 0
				f.Parent = ic
				round(f, 2)
				parts[#parts + 1] = f
			end
			bar(5, 22, 22, 17, 0)
			for _, sd in ipairs({ 1, -1 }) do
				for _, spec in ipairs({ { 20, 6 }, { 17, 26 }, { 13, 46 } }) do
					local L, ang = spec[1], rad(spec[2])
					local cx = 22 + sd * (3 + cos(ang) * L / 2)
					local cy = 21 - sin(ang) * L / 2
					bar(L, 3, cx, cy, -sd * spec[2])
				end
			end
		end
		g.btn.icon = parts
	end

	g.paint = function(on)
		local b = g.btn
		if not b then return end
		local tw = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		TweenService:Create(b.edge, tw, { Color = on and UI.Blue or UI.Edge }):Play()
		TweenService:Create(b.glow, tw, { BackgroundColor3 = UI.Blue, Size = on and UDim2.new(1, -28, 0, 4) or UDim2.new(0.55, 0, 0, 4) }):Play()
		b.st.Text = on and "PLANANDO" or "DESLIGADO"
		b.st.TextColor3 = on and UI.Blue or UI.Muted
		for _, p in ipairs(b.icon) do
			TweenService:Create(p, tw, { BackgroundColor3 = on and UI.Blue or UI.Text }):Play()
		end
	end

	g.start = function()
		local ch, hum, hrp = charParts()
		if not ch or hum.Sit or Dr.ctrl or g.on then return end
		if Cl.isOn() then return end
		if Sw.on then releaseWeb(true) end
		if not engage() then return end

		local v = hrp.AssemblyLinearVelocity
		local hv = V3(v.X, 0, v.Z)
		local grounded = hum.FloorMaterial ~= Enum.Material.Air or groundNear(hrp, hum, 1.2)
		local heading
		if hv.Magnitude > 10 then
			heading = hv.Unit
		else
			local cam = Workspace.CurrentCamera
			local cl = cam and cam.CFrame.LookVector or hrp.CFrame.LookVector
			heading = V3(cl.X, 0, cl.Z)
			if heading.Magnitude < 0.05 then
				local hl = hrp.CFrame.LookVector
				heading = V3(hl.X, 0, hl.Z)
			end
			heading = heading.Magnitude > 0.01 and heading.Unit or V3(0, 0, -1)
		end

		hum.PlatformStand = true
		if grounded then
			v = heading * Config.GlideLaunchForward + V3(0, Config.GlideLaunchUp, 0)
			hrp.CFrame = hrp.CFrame + V3(0, 0.6, 0)
		end
		P.yaw = atan2(-heading.X, -heading.Z)
		hrp.CFrame = CFrame.new(hrp.Position) * CFrame.Angles(0, P.yaw, 0)
		hrp.AssemblyAngularVelocity = V3(0, 0, 0)
		hrp.AssemblyLinearVelocity = v

		g.on = true
		g.t = 0
		g.open = 0
		g.bank, g.steer = 0, 0
		g.speed = clamp(v.Magnitude, Config.GlideMinSpeed * 1.05, Config.GlideMaxSpeed)
		g.gamma = atan2(v.Y, math.max(V3(v.X, 0, v.Z).Magnitude, 1))

		P.flip, P.flipT = 0, 0
		P.want = true
		setPhase("glide")
		g.build()
		g.paint(true)
		playSound(Config.SoundShoot, 0.55, 1.35)
	end

	g.stop = function(reason)
		if not g.on then return end
		g.on = false
		g.paint(false)
		local ch, hum, hrp = charParts()
		if not ch then return end
		hum.PlatformStand = false
		hrp.CFrame = CFrame.new(hrp.Position) * CFrame.Angles(0, P.yaw, 0)
		hrp.AssemblyAngularVelocity = V3(0, 0, 0)
		local v = hrp.AssemblyLinearVelocity
		if reason == "ground" then
			P.fall = math.max(0, -v.Y)
			hrp.AssemblyLinearVelocity = V3(v.X * 0.6, math.min(v.Y, 0) * 0.15, v.Z * 0.6)
			pcall(function() hum:ChangeState(Enum.HumanoidStateType.Landed) end)
			if P.fall >= Config.LandAnimMinFall * 0.7 then
				P.flip = 0
				setPhase("land")
			else
				P.want = false
			end
		else
			pcall(function() hum:ChangeState(Enum.HumanoidStateType.Freefall) end)
			P.air0 = os.clock()
			P.fall = 0
			P.flip = 0
			setPhase("air")
		end
	end

	g.toggle = function()
		if g.on then g.stop("air") else g.start() end
	end

	g.reset = function()
		local was = g.on
		g.on = false
		g.open = 0
		g.bank, g.steer = 0, 0
		g.clear()
		pcall(g.paint, false)
		if was then
			pcall(function()
				local _, hum = charParts()
				if hum then hum.PlatformStand = false end
			end)
		end
		if P.phase == "glide" then P.want = false end
	end

	g.destroy = function()
		g.reset()
		pcall(function() g.btn.face.Parent:Destroy() end)
	end

	g.step = function(dt)
		if not g.on then
			if g.open > 0 then g.open = math.max(0, g.open - dt / (Config.GlideOpenTime * 0.7)) end
			return
		end
		local ch, hum, hrp = charParts()
		if not ch then
			g.reset()
			return
		end
		if Sw.on or Cl.isOn() or Dr.ctrl or hum.Sit then
			g.stop("air")
			return
		end
		if not P.engaged then
			if not engage() then
				g.stop("air")
				return
			end
		end
		P.want = true
		if P.phase ~= "glide" then setPhase("glide") end
		if not hum.PlatformStand then hum.PlatformStand = true end

		g.t = g.t + dt
		g.open = math.min(1, g.open + dt / Config.GlideOpenTime)

		local md = hum.MoveDirection
		local steer, fwd = 0, 0
		if md.Magnitude > 0.1 then
			local lm = hrp.CFrame:VectorToObjectSpace(V3(md.X, 0, md.Z))
			steer = clamp(lm.X * 1.3, -1, 1)
			fwd = clamp(-lm.Z, -1, 1)
		end
		local cam = Workspace.CurrentCamera
		local pin = 0
		if cam then pin = clamp((cam.CFrame.LookVector.Y + 0.12) * 1.7, -1, 1) end
		local target = pin >= 0 and pin * Config.GlideMaxClimb or pin * Config.GlideMaxDive

		g.gamma = g.gamma + (target - g.gamma) * (1 - exp(-Config.GlidePitchRate * dt))
		local stall = clamp((Config.GlideMinSpeed - g.speed) / Config.GlideMinSpeed, 0, 1)
		local geff = g.gamma - Config.GlideSink - stall * 1.0
		local acc = -sin(geff) * Config.GlideEnergy - (g.speed - Config.GlideSpeed) * Config.GlideDrag + fwd * Config.GlideThrust
		g.speed = clamp(g.speed + acc * dt, 18, Config.GlideMaxSpeed)

		g.steer = g.steer + (steer - g.steer) * math.min(1, dt * 5)
		g.bank = g.bank + ((-g.steer * 0.8) - g.bank) * math.min(1, dt * 4)
		P.yaw = P.yaw - g.steer * Config.GlideTurn * dt * (0.7 + 0.3 * clamp(g.speed / Config.GlideSpeed, 0, 1.5))

		local dir = V3(-sin(P.yaw), 0, -cos(P.yaw))
		local vel = dir * (g.speed * cos(geff)) + V3(0, g.speed * sin(geff), 0)
		local pos = hrp.Position
		local rp = raycastParams()

		if g.t > 0.12 and vel.Magnitude > 1 then
			local ahead = Workspace:Raycast(pos, vel.Unit * (vel.Magnitude * dt * 2 + 3.5), rp)
			if ahead then
				local n = ahead.Normal
				if n.Y > 0.6 then
					hrp.AssemblyLinearVelocity = vel
					g.stop("ground")
					return
				end
				local slide = vel - n * vel:Dot(n)
				hrp.AssemblyLinearVelocity = slide * 0.35 + n * 10
				g.stop("wall")
				return
			end
		end
		if g.t > 0.3 then
			local legH = (Rig and Rig.isR15) and hum.HipHeight or 2
			local dl = hrp.Size.Y / 2 + legH + 1.4 + math.max(0, -vel.Y) * dt * 2
			if Workspace:Raycast(pos, V3(0, -dl, 0), rp) then
				hrp.AssemblyLinearVelocity = vel
				g.stop("ground")
				return
			end
		end

		hrp.AssemblyLinearVelocity = vel
		hrp.CFrame = CFrame.new(pos) * CFrame.Angles(0, P.yaw, 0)
		hrp.AssemblyAngularVelocity = V3(0, 0, 0)
	end
end

track(UIS.InputBegan:Connect(function(input, gp)
	if gp or Dr.ctrl then return end
	if input.KeyCode == Config.SenseKey then
		if Z.venom and Z.venom.on and Z.tk and Z.tk.toggleGuard then safeCall(Z.tk.toggleGuard) else safeCall(Z.sn.toggle) end
	end
	if input.KeyCode == Config.DodgeKey and Z.sn.on then safeCall(Z.sn.dodge) end
	if input.KeyCode == Config.DualKey then safeCall(Z.toggle) end
	if input.KeyCode == Config.GrabKey then safeCall(Z.togglePull) end
	if input.KeyCode == Config.Key then swingPress() end
	if input.KeyCode == Config.ClimbKey then safeCall(climbToggle) end
	if input.KeyCode == Config.SprintKey then safeCall(sprintToggle) end
	if input.KeyCode == Config.GlideKey then safeCall(Z.gl.toggle) end
	if input.KeyCode == Enum.KeyCode.J then safeCall(Z.tentToggle) end
end))
track(UIS.InputEnded:Connect(function(input)
	if input.KeyCode == Config.Key then swingRelease() end
end))

track(UIS.JumpRequest:Connect(function()
	if Sw.on and not Sw.flying then releaseWeb(true) end
	if Z.gl.on and Z.gl.t > 0.35 then Z.gl.stop("air") end
end))

track(RunService.Stepped:Connect(function(_, dt)
	dt = math.clamp(dt or 1 / 60, 1 / 240, 0.05)
	local ok1, e1 = pcall(swingPhysics, dt)
	if not ok1 then dbg("erro fisica: " .. tostring(e1)) end
	local okG, eG = pcall(Z.gl.step, dt)
	if not okG then
		dbg("erro planador: " .. tostring(eG))
		pcall(Z.gl.reset)
	end
	local ok4, e4 = pcall(spStep)
	if not ok4 then dbg("erro sprint: " .. tostring(e4)) end
	local ok2, e2 = pcall(poseStep, dt)
	if not ok2 then dbg("erro animacao: " .. tostring(e2)) end
	pcall(Z.sn.neck)
	pcall(Z.mask.step, dt)
	pcall(Dr.cerPose, dt)
	local ok5, e5 = pcall(Z.grabStep, dt)
	if not ok5 then dbg("erro puxar: " .. tostring(e5)) Z.drop() end
end))

RunService:BindToRenderStep("SpiderJXz", Enum.RenderPriority.Camera.Value + 1, function(dt)
	dt = math.min(dt, 1 / 20)
	pcall(fovStep, dt)
	pcall(Z.gl.render, dt)
	pcall(Z.aim)
	pcall(Z.camStep, dt)
	local ok6, e6 = pcall(Z.sn.step, dt)
	if not ok6 then dbg("erro sensor: " .. tostring(e6)) end
	local ok3, e3 = pcall(uiStep, dt)
	if not ok3 then dbg("erro UI: " .. tostring(e3)) end
end)

local function fullReset()
	pcall(Z.gl.reset)
	pcall(Dr.reset)
	pcall(Z.drop)
	pcall(spRestore)
	pcall(spStopTrack)
	Sp.track, Sp.hum, Sp.failHum = nil, nil, nil
	Cl.set(false)
	if Z.cam.set then
		pcall(function()
			local _, h = charParts()
			if h then h.CameraOffset = V3(h.CameraOffset.X, Z.cam.base, h.CameraOffset.Z) end
		end)
	end
	Z.cam.y, Z.cam.set = 0, false
	Sw.on = false
	Sw.flying = false
	destroyWeb()
	if P.engaged then
		P.want = false
		pcall(function()
			local _, hum = charParts()
			if hum then hum.PlatformStand = false end
		end)
		disengage()
	end
	Rig = nil
	Cur = {}
end

track(player.CharacterAdded:Connect(function()
	fullReset()
end))
track(player.CharacterRemoving:Connect(function()
	fullReset()
end))

_G.__SPIDER_JXZ_CLEANUP = function()
	pcall(Dr.destroy)
	pcall(Z.gl.destroy)
	Sp.on = false
	pcall(spRestore)
	pcall(spStopTrack)
	pcall(Cl.cleanup)
	pcall(function() RunService:UnbindFromRenderStep("SpiderJXz") end)
	pcall(function()
		local _, hum = charParts()
		if hum then hum.PlatformStand = false end
	end)
	pcall(fullReset)
	for _, cn in ipairs(conns) do pcall(function() cn:Disconnect() end) end
	if Sw.folder then pcall(function() Sw.folder:Destroy() end) end
	pcall(function() Z.editDestroy() end)
	pcall(function() gui:Destroy() end)
	pcall(function() Z.sn.board:Destroy() end)
	pcall(function() Z.sn.cc:Destroy() end)
	pcall(function() Z.sn.full:Destroy() end)
	pcall(Z.mask.destroy)
	pcall(Z.outfit.restore)
	pcall(function() Z.tk.reset() end)
	pcall(function() Z.venom.destroy() end)
	_G.__SPIDER_JXZ_CLEANUP = nil
end

;(function()
	local DIR = "SpiderJXz"
	local FLAG = DIR .. "/TutorialVisto.txt"
	local FONT = Enum.Font.Bangers
	local L = Z.lang
	local INK = Color3.fromRGB(8, 9, 16)
	local PANEL = Color3.fromRGB(15, 18, 30)
	local ROWC = Color3.fromRGB(24, 28, 45)
	local SHADOW = Color3.fromRGB(150, 14, 26)
	local WHITEC = Color3.fromRGB(255, 255, 255)
	local VIOLET = Color3.fromRGB(150, 98, 255)
	local MINT = Color3.fromRGB(64, 214, 160)
	pcall(function()
		if makefolder and isfolder and not isfolder(DIR) then makefolder(DIR) end
	end)
	local seen = false
	pcall(function()
		if isfile and isfile(FLAG) then seen = true end
	end)

	local function p(pt, en) return { pt = pt, en = en } end

	local STR = {
		title = p("HOMEM-ARANHA", "SPIDER-MAN"),
		sub = p("GUIA RÁPIDO DE COMANDOS", "QUICK COMMAND GUIDE"),
		lang = p("IDIOMA", "LANGUAGE"),
		ok = p("ENTENDI  •  NÃO MOSTRAR MAIS", "GOT IT  •  DON'T SHOW AGAIN"),
		close = p("FECHAR", "CLOSE"),
	}

	local SECTIONS = {
		{ name = p("HABILIDADES", "ABILITIES"), col = UI.Red, ink = WHITEC, items = {
			{ "E", p("Teia / Balanço", "Web Swing"), p("Segure para balançar na teia e solte para ganhar impulso.", "Hold to swing on your web and release for a speed boost.") },
			{ "R", p("Teia dupla", "Double Web"), p("Liga ou desliga a variante de teia dupla.", "Turns the double-web variant on or off.") },
			{ "T", p("Puxar", "Pull"), p("Puxa com a teia o alvo ou objeto mirado.", "Yanks the aimed target or object toward you with a web.") },
			{ "G", p("Sentido Aranha", "Spider-Sense"), p("Liga ou desliga o sensor de perigo. Ele também ativa sozinho em alta velocidade.", "Toggles the danger sensor. It also switches on by itself at high speed.") },
			{ "G", p("Defesa (Venom)", "Defense (Venom)"), p("No modo Venom, liga ou desliga a defesa automática dos tentáculos.", "In Venom mode, toggles the tentacles' automatic defense.") },
			{ "F", p("Esquivar", "Dodge"), p("Desvia de projéteis. Só funciona com o sensor (G) ligado.", "Evades projectiles. Only works with the sense (G) turned on.") },
			{ "Q", p("Escalar", "Climb"), p("Gruda e anda em paredes. Aperte de novo para soltar.", "Stick to walls and walk on them. Press again to let go.") },
			{ "Shift", p("Sprint", "Sprint"), p("Liga ou desliga a corrida rápida.", "Toggles fast running.") },
			{ "P", p("Planador de teia", "Web Glider"), p("Abre ou fecha o planador de teia no ar.", "Opens or closes the web glider in mid-air.") },
			{ "M", p("Máscara", "Mask"), p("Veste ou tira a máscara com animação.", "Puts the mask on or takes it off with an animation.") },
			{ "V", p("Câmera", "Camera"), p("Alterna entre 1ª e 3ª pessoa no controle do mini bot.", "Switches between 1st and 3rd person while controlling the mini bot.") },
		} },
		{ name = p("MINI BOT", "MINI BOT"), col = UI.Blue, ink = WHITEC, items = {
			{ "Y", p("Lançar", "Launch"), p("Solta ou recolhe o mini bot.", "Releases or recalls the mini bot.") },
			{ "U", p("Marcar alvo", "Mark target"), p("Marca o alvo para o mini bot seguir.", "Marks the target for the mini bot to follow.") },
			{ "X", p("Limpar alvo", "Clear target"), p("Desmarca o alvo atual.", "Unmarks the current target.") },
			{ "I", p("Controlar", "Control"), p("Assume o controle manual. WASD move, Espaço sobe, Ctrl desce, Shift é turbo.", "Takes manual control. WASD moves, Space goes up, Ctrl goes down, Shift is turbo.") },
			{ "B", p("Visão", "Vision"), p("No controle, troca entre normal, noturna e térmica.", "While controlling, cycles between normal, night and thermal vision.") },
			{ "N", p("Mapa", "Map"), p("Liga ou desliga o mapa de reconhecimento.", "Toggles the recon map.") },
		} },
		{ name = p("VENOM (SÓ COM ;venom ATIVO)", "VENOM (ONLY WITH ;venom ON)"), col = VIOLET, ink = WHITEC, items = {
			{ "K", p("Rajada", "Blast"), p("Dispara a explosão do simbionte.", "Fires the symbiote explosion.") },
			{ "J", p("Tentáculos", "Tentacles"), p("Alterna entre tentáculos soltos e guardados.", "Switches between loose and stowed tentacles.") },
			{ "C", p("Coletar", "Collect"), p("Coleta itens próximos.", "Picks up nearby items.") },
		} },
		{ name = p("TRAJES TEST (COMANDOS NO CHAT)", "TEST SUITS (CHAT COMMANDS)"), col = UI.Gold, ink = INK, items = {
			{ ";spider", p("Traje Homem-Aranha", "Spider-Man Suit"), p("Digite ;spider no chat e envie. Veste camisa, calça e máscara. Digite de novo para tirar e voltar à roupa original. Se o ;venom estiver ligado, ele é desligado antes.", "Type ;spider in the chat and send it. Equips shirt, pants and mask. Type it again to take the suit off and go back to your original outfit. If ;venom is on, it is turned off first.") },
			{ ";venom", p("Traje Venom (simbionte)", "Venom Suit (symbiote)"), p("Digite ;venom no chat e envie. Liga o simbionte com tentáculos e rajada. Digite de novo para desligar e restaurar sua roupa.", "Type ;venom in the chat and send it. Turns on the symbiote with tentacles and blast. Type it again to turn it off and restore your outfit.") },
		} },
		{ name = p("EDITAR BOTÕES", "EDIT BUTTONS"), col = MINT, ink = INK, items = {
			{ p("EDITAR", "EDIT"), p("Reposicionar", "Reposition"), p("Toque no botão de lápis para arrastar e redimensionar os botões. As posições ficam salvas na pasta SpiderJXz do workspace.", "Tap the pencil button to drag and resize the buttons. Positions are saved in the SpiderJXz folder of your workspace.") },
		} },
	}

	local function tween(o, t, props, style, dir)
		local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
		tw:Play()
		return tw
	end

	local function textStroke(o, th)
		local s = Instance.new("UIStroke")
		s.Color = INK
		s.Thickness = th
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
		s.Parent = o
		return s
	end

	local function seg(parent, x1, y1, x2, y2, th, col, tr)
		local dx, dy = x2 - x1, y2 - y1
		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.fromOffset((x1 + x2) / 2, (y1 + y2) / 2)
		f.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy), th)
		f.Rotation = math.deg(math.atan2(dy, dx))
		f.BackgroundColor3 = col
		f.BackgroundTransparency = tr
		f.BorderSizePixel = 0
		f.Parent = parent
		return f
	end

	local function buildWeb(parent)
		local box = Instance.new("Frame")
		box.AnchorPoint = Vector2.new(1, 0)
		box.Position = UDim2.fromScale(1, 0)
		box.Size = UDim2.fromOffset(190, 86)
		box.BackgroundTransparency = 1
		box.ClipsDescendants = true
		box.Parent = parent
		local ox, oy = 190, 0
		local angles = { 90, 112, 135, 157, 180 }
		local col = Color3.fromRGB(255, 255, 255)
		for _, a in ipairs(angles) do
			local r = math.rad(a)
			seg(box, ox, oy, ox + 220 * math.cos(r), oy + 220 * math.sin(r), 1.5, col, 0.72)
		end
		for _, rad0 in ipairs({ 34, 66, 98, 130, 162 }) do
			for i = 1, #angles - 1 do
				local a1, a2 = math.rad(angles[i]), math.rad(angles[i + 1])
				local am = (a1 + a2) / 2
				local x1, y1 = ox + rad0 * math.cos(a1), oy + rad0 * math.sin(a1)
				local x2, y2 = ox + rad0 * math.cos(a2), oy + rad0 * math.sin(a2)
				local xm, ym = ox + rad0 * 0.86 * math.cos(am), oy + rad0 * 0.86 * math.sin(am)
				seg(box, x1, y1, xm, ym, 1.5, col, 0.72)
				seg(box, xm, ym, x2, y2, 1.5, col, 0.72)
			end
		end
		return box
	end

	local current

	local function closeGuide(saveFlag)
		local g = current
		if not g then return end
		current = nil
		if g.off then g.off() end
		if saveFlag then
			pcall(function()
				if makefolder and isfolder and not isfolder(DIR) then makefolder(DIR) end
				writefile(FLAG, "1")
			end)
		end
		tween(g.scale, 0.16, { Scale = 0.88 })
		tween(g.veil, 0.16, { BackgroundTransparency = 1 })
		task.delay(0.18, function()
			pcall(function() g.gui:Destroy() end)
		end)
	end

	local function render(scroll)
		for _, c in ipairs(scroll:GetChildren()) do
			if c:IsA("GuiObject") then c:Destroy() end
		end
		local lang = L.cur
		local order = 0
		for _, sec in ipairs(SECTIONS) do
			order += 1
			local head = Instance.new("TextLabel")
			head.LayoutOrder = order
			head.Size = UDim2.new(1, 0, 0, 32)
			head.BackgroundColor3 = sec.col
			head.BorderSizePixel = 0
			head.Font = FONT
			head.TextSize = 21
			head.TextColor3 = sec.ink
			head.TextXAlignment = Enum.TextXAlignment.Left
			head.Text = sec.name[lang]
			head.Parent = scroll
			round(head, 6)
			stroke(head, INK, 2, 0)
			local hp = Instance.new("UIPadding")
			hp.PaddingLeft = UDim.new(0, 12)
			hp.Parent = head

			for _, it in ipairs(sec.items) do
				order += 1
				local keyText = type(it[1]) == "table" and it[1][lang] or it[1]

				local row = Instance.new("Frame")
				row.LayoutOrder = order
				row.Size = UDim2.new(1, 0, 0, 58)
				row.AutomaticSize = Enum.AutomaticSize.Y
				row.BackgroundColor3 = ROWC
				row.BorderSizePixel = 0
				row.Parent = scroll
				round(row, 10)
				stroke(row, sec.col, 1.5, 0.55)
				local rp = Instance.new("UIPadding")
				rp.PaddingBottom = UDim.new(0, 10)
				rp.Parent = row

				local badge = Instance.new("Frame")
				badge.Position = UDim2.fromOffset(10, 10)
				badge.Size = UDim2.fromOffset(66, 38)
				badge.Rotation = -4
				badge.BackgroundColor3 = sec.col
				badge.BorderSizePixel = 0
				badge.Parent = row
				round(badge, 8)
				stroke(badge, INK, 2, 0)

				local kl = Instance.new("TextLabel")
				kl.Position = UDim2.fromOffset(4, 3)
				kl.Size = UDim2.new(1, -8, 1, -6)
				kl.BackgroundTransparency = 1
				kl.Font = FONT
				kl.TextScaled = true
				kl.TextColor3 = sec.ink
				kl.Text = keyText
				kl.Parent = badge
				local kc = Instance.new("UITextSizeConstraint")
				kc.MaxTextSize = 26
				kc.MinTextSize = 8
				kc.Parent = kl

				local txt = Instance.new("TextLabel")
				txt.Position = UDim2.fromOffset(90, 8)
				txt.Size = UDim2.new(1, -100, 0, 0)
				txt.AutomaticSize = Enum.AutomaticSize.Y
				txt.BackgroundTransparency = 1
				txt.Font = FONT
				txt.TextSize = 16
				txt.RichText = true
				txt.TextWrapped = true
				txt.TextXAlignment = Enum.TextXAlignment.Left
				txt.TextYAlignment = Enum.TextYAlignment.Top
				txt.TextColor3 = Color3.fromRGB(150, 160, 184)
				txt.Text = string.format('<font color="rgb(255,255,255)" size="22">%s</font>\n%s', it[2][lang], it[3][lang])
				txt.Parent = row
			end
		end
	end

	local function openGuide()
		if current then
			closeGuide(false)
			return
		end

		local menu = Instance.new("ScreenGui")
		menu.Name = "SpiderTutorial_JXz"
		menu.ResetOnSpawn = false
		menu.DisplayOrder = 200
		menu.IgnoreGuiInset = true
		menu.Parent = getGuiParent()

		local veil = Instance.new("Frame")
		veil.Size = UDim2.fromScale(1, 1)
		veil.BackgroundColor3 = Color3.fromRGB(3, 4, 10)
		veil.BackgroundTransparency = 1
		veil.BorderSizePixel = 0
		veil.Active = true
		veil.Parent = menu

		local holder = Instance.new("Frame")
		holder.AnchorPoint = Vector2.new(0.5, 0.5)
		holder.Position = UDim2.fromScale(0.5, 0.5)
		holder.Size = UDim2.fromScale(0.94, 0.9)
		holder.BackgroundTransparency = 1
		holder.Parent = veil
		local lim = Instance.new("UISizeConstraint")
		lim.MaxSize = Vector2.new(560, 660)
		lim.MinSize = Vector2.new(260, 300)
		lim.Parent = holder
		local scale = Instance.new("UIScale")
		scale.Scale = 0.82
		scale.Parent = holder

		local shadow = Instance.new("Frame")
		shadow.Position = UDim2.fromOffset(7, 7)
		shadow.Size = UDim2.fromScale(1, 1)
		shadow.BackgroundColor3 = SHADOW
		shadow.BorderSizePixel = 0
		shadow.Parent = holder
		round(shadow, 16)

		local card = Instance.new("Frame")
		card.Size = UDim2.fromScale(1, 1)
		card.BackgroundColor3 = PANEL
		card.BorderSizePixel = 0
		card.Parent = holder
		round(card, 16)
		stroke(card, WHITEC, 3, 0)

		local head = Instance.new("Frame")
		head.Size = UDim2.new(1, 0, 0, 86)
		head.BackgroundColor3 = Color3.fromRGB(226, 34, 44)
		head.BorderSizePixel = 0
		head.Parent = card
		round(head, 14)
		local fill = Instance.new("Frame")
		fill.Position = UDim2.fromOffset(0, 60)
		fill.Size = UDim2.new(1, 0, 0, 26)
		fill.BackgroundColor3 = Color3.fromRGB(226, 34, 44)
		fill.BorderSizePixel = 0
		fill.Parent = head

		local edge = Instance.new("Frame")
		edge.Position = UDim2.fromOffset(0, 86)
		edge.Size = UDim2.new(1, 0, 0, 4)
		edge.BackgroundColor3 = UI.Gold
		edge.BorderSizePixel = 0
		edge.Parent = card

		buildWeb(head)

		local title = Instance.new("TextLabel")
		title.Position = UDim2.fromOffset(18, 6)
		title.Size = UDim2.new(1, -150, 0, 44)
		title.BackgroundTransparency = 1
		title.Font = FONT
		title.TextSize = 40
		title.TextColor3 = WHITEC
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.Parent = head
		textStroke(title, 3)

		local sub = Instance.new("TextLabel")
		sub.Position = UDim2.fromOffset(20, 52)
		sub.Size = UDim2.new(1, -150, 0, 22)
		sub.BackgroundTransparency = 1
		sub.Font = FONT
		sub.TextSize = 19
		sub.TextColor3 = UI.Gold
		sub.TextXAlignment = Enum.TextXAlignment.Left
		sub.Parent = head
		textStroke(sub, 1.5)

		local sw = Instance.new("Frame")
		sw.AnchorPoint = Vector2.new(1, 0)
		sw.Position = UDim2.new(1, -14, 0, 12)
		sw.Size = UDim2.fromOffset(112, 34)
		sw.BackgroundColor3 = INK
		sw.BackgroundTransparency = 0.1
		sw.BorderSizePixel = 0
		sw.Parent = head
		round(sw, 17)
		stroke(sw, WHITEC, 2, 0)

		local pill = Instance.new("Frame")
		pill.Size = UDim2.new(0.5, -4, 1, -6)
		pill.BackgroundColor3 = UI.Gold
		pill.BorderSizePixel = 0
		pill.Parent = sw
		round(pill, 14)

		local langCap = Instance.new("TextLabel")
		langCap.AnchorPoint = Vector2.new(1, 0)
		langCap.Position = UDim2.new(1, -14, 0, 50)
		langCap.Size = UDim2.fromOffset(112, 18)
		langCap.BackgroundTransparency = 1
		langCap.Font = FONT
		langCap.TextSize = 15
		langCap.TextColor3 = WHITEC
		langCap.Parent = head
		textStroke(langCap, 1.5)

		local langBtns = {}
		for i, code in ipairs({ "pt", "en" }) do
			local b = Instance.new("TextButton")
			b.Position = UDim2.fromScale((i - 1) * 0.5, 0)
			b.Size = UDim2.fromScale(0.5, 1)
			b.BackgroundTransparency = 1
			b.AutoButtonColor = false
			b.Font = FONT
			b.TextSize = 22
			b.Text = string.upper(code)
			b.ZIndex = 3
			b.Parent = sw
			langBtns[code] = b
			b.Activated:Connect(function()
				if L.cur ~= code then L.set(code) end
			end)
		end

		local scroll = Instance.new("ScrollingFrame")
		scroll.Position = UDim2.fromOffset(12, 100)
		scroll.Size = UDim2.new(1, -24, 1, -176)
		scroll.BackgroundTransparency = 1
		scroll.BorderSizePixel = 0
		scroll.ScrollBarThickness = 5
		scroll.ScrollBarImageColor3 = UI.Red
		scroll.CanvasSize = UDim2.new()
		scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		scroll.Parent = card
		local list = Instance.new("UIListLayout")
		list.Padding = UDim.new(0, 8)
		list.SortOrder = Enum.SortOrder.LayoutOrder
		list.Parent = scroll
		local sp = Instance.new("UIPadding")
		sp.PaddingRight = UDim.new(0, 9)
		sp.PaddingTop = UDim.new(0, 2)
		sp.PaddingBottom = UDim.new(0, 6)
		sp.Parent = scroll

		local foot = Instance.new("Frame")
		foot.AnchorPoint = Vector2.new(0, 1)
		foot.Position = UDim2.fromScale(0, 1)
		foot.Size = UDim2.new(1, 0, 0, 70)
		foot.BackgroundTransparency = 1
		foot.Parent = card
		local div = Instance.new("Frame")
		div.Size = UDim2.new(1, -24, 0, 2)
		div.Position = UDim2.fromOffset(12, 0)
		div.BackgroundColor3 = UI.Edge
		div.BorderSizePixel = 0
		div.Parent = foot

		local okBtn = Instance.new("TextButton")
		okBtn.Position = UDim2.fromOffset(12, 12)
		okBtn.Size = UDim2.new(1, -128, 0, 46)
		okBtn.BackgroundColor3 = UI.Red
		okBtn.BorderSizePixel = 0
		okBtn.AutoButtonColor = true
		okBtn.Font = FONT
		okBtn.TextScaled = true
		okBtn.TextColor3 = WHITEC
		okBtn.Parent = foot
		round(okBtn, 12)
		stroke(okBtn, WHITEC, 2, 0.15)
		textStroke(okBtn, 2)
		local oc = Instance.new("UITextSizeConstraint")
		oc.MaxTextSize = 26
		oc.MinTextSize = 10
		oc.Parent = okBtn
		local okp = Instance.new("UIPadding")
		okp.PaddingLeft = UDim.new(0, 8)
		okp.PaddingRight = UDim.new(0, 8)
		okp.PaddingTop = UDim.new(0, 6)
		okp.PaddingBottom = UDim.new(0, 6)
		okp.Parent = okBtn

		local clBtn = Instance.new("TextButton")
		clBtn.AnchorPoint = Vector2.new(1, 0)
		clBtn.Position = UDim2.new(1, -12, 0, 12)
		clBtn.Size = UDim2.fromOffset(94, 46)
		clBtn.BackgroundColor3 = ROWC
		clBtn.BorderSizePixel = 0
		clBtn.AutoButtonColor = true
		clBtn.Font = FONT
		clBtn.TextSize = 22
		clBtn.TextColor3 = WHITEC
		clBtn.Parent = foot
		round(clBtn, 12)
		stroke(clBtn, UI.Edge, 2, 0)

		local function paintSwitch(animate)
			local lang = L.cur
			local target = lang == "pt" and UDim2.new(0, 3, 0, 3) or UDim2.new(0.5, 1, 0, 3)
			if animate then
				tween(pill, 0.2, { Position = target }, Enum.EasingStyle.Back)
			else
				pill.Position = target
			end
			langBtns.pt.TextColor3 = lang == "pt" and INK or WHITEC
			langBtns.en.TextColor3 = lang == "en" and INK or WHITEC
		end

		local function retext()
			local lang = L.cur
			title.Text = STR.title[lang]
			sub.Text = STR.sub[lang]
			langCap.Text = STR.lang[lang]
			okBtn.Text = STR.ok[lang]
			clBtn.Text = STR.close[lang]
			local keep = scroll.CanvasPosition
			render(scroll)
			scroll.CanvasPosition = keep
		end

		paintSwitch(false)
		retext()

		local off = L.on(function()
			paintSwitch(true)
			retext()
		end)

		okBtn.Activated:Connect(function() closeGuide(true) end)
		clBtn.Activated:Connect(function() closeGuide(false) end)

		current = { gui = menu, scale = scale, veil = veil, off = off }
		tween(veil, 0.25, { BackgroundTransparency = 0.35 })
		tween(scale, 0.32, { Scale = 1 }, Enum.EasingStyle.Back)
	end

	local prev = _G.__SPIDER_JXZ_CLEANUP
	_G.__SPIDER_JXZ_CLEANUP = function()
		pcall(function() if current then current.gui:Destroy() end end)
		if prev then pcall(prev) end
	end

	if not seen then
		local ok = pcall(openGuide)
		if not ok then dbg("não foi possível abrir o guia") end
	end
end)()

;(function()
	local Http = game:GetService("HttpService")
	local GuiService = game:GetService("GuiService")
	local DIR = "SpiderJXz"
	local FILE = DIR .. "/Botoes.json"
	pcall(function()
		if makefolder and isfolder and not isfolder(DIR) then makefolder(DIR) end
	end)
	pcall(function()
		local old = "SpiderBotoes_JXz.json"
		if isfile and isfile(old) then
			if not isfile(FILE) then writefile(FILE, readfile(old)) end
			if delfile then delfile(old) end
		end
	end)
	local WHITE = Color3.fromRGB(240, 242, 248)
	local DARK = Color3.fromRGB(10, 11, 16)
	local RED = Color3.fromRGB(235, 40, 60)
	local BLUE = Color3.fromRGB(60, 140, 255)
	local data = {}
	local over, veil, bar2, info, sel
	local ghosts, edConns = {}, {}
	local drag
	local dirty = false

	local function new(class, props, parent)
		local o = Instance.new(class)
		for k, v in pairs(props) do o[k] = v end
		o.Parent = parent
		return o
	end

	pcall(function()
		if isfile and not isfile(FILE) then return end
		local t = Http:JSONDecode(readfile(FILE))
		if type(t) == "table" then
			for id, v in pairs(t) do
				if type(v) == "table" then
					data[id] = { x = tonumber(v.x) or 0, y = tonumber(v.y) or 0, s = clamp(tonumber(v.s) or 1, 0.5, 2.2) }
				end
			end
		end
	end)

	local function save()
		local ok = pcall(function()
			if makefolder and isfolder and not isfolder(DIR) then makefolder(DIR) end
			writefile(FILE, Http:JSONEncode(data))
		end)
		if ok then dirty = false end
		return ok
	end

	local function pgui() return getGuiParent() end
	local function inBar(n) return function() return bar:FindFirstChild(n) end end
	local function inDrone(n) return function()
		local p = gui:FindFirstChild("Drone")
		return p and p:FindFirstChild(n)
	end end
	local function inGui(n) return function() return gui:FindFirstChild(n) end end
	local function inHud(n) return function()
		local h = pgui():FindFirstChild("SpiderDroneHUD_JXz")
		local r = h and h:FindFirstChild("Root")
		return r and r:FindFirstChild(n)
	end end

	local items = {
		{ id = "Balanco", label = "BALANÇO", get = inBar("Balanco") },
		{ id = "Escalar", label = "ESCALAR", get = inBar("Escalar") },
		{ id = "Sprint", label = "SPRINT", get = inBar("Sprint") },
		{ id = "Variante", label = "DUPLA", get = inBar("Variante") },
		{ id = "Puxar", label = "PUXAR", get = inBar("Puxar") },
		{ id = "Sensor", label = "SENSOR", get = inBar("Sensor") },
		{ id = "Mascara", label = "MÁSCARA", get = inBar("Mascara") },
		{ id = "DroneLancar", label = "MINI BOT", get = inDrone("DroneLancar") },
		{ id = "DroneEditar", label = "EDITAR", get = inDrone("DroneEditar") },
		{ id = "DroneAlvo", label = "ALVO", get = inDrone("DroneAlvo") },
		{ id = "DroneControle", label = "CONTROLE", get = inDrone("DroneControle") },
		{ id = "DroneVisao", label = "VISÃO", get = inDrone("DroneVisao") },
		{ id = "DroneFiltro", label = "FILTRO", get = inDrone("DroneFiltro") },
		{ id = "Esquivar", label = "ESQUIVAR", get = inGui("Esquivar") },
		{ id = "Coletar", label = "COLETAR", get = inGui("Coletar") },
		{ id = "Pular", label = "PULAR", get = function()
			local g = pgui():FindFirstChild("AndarEmTudoGUI")
			return g and g:FindFirstChild("Pular")
		end },
		{ id = "mobUp", label = "SOBE", get = inHud("mobUp") },
		{ id = "mobDown", label = "DESCE", get = inHud("mobDown") },
		{ id = "mobTurbo", label = "TURBO", get = inHud("mobTurbo") },
	}

	local function screen()
		if over and over.Parent then return veil.AbsoluteSize end
		local cam = Workspace.CurrentCamera
		return cam and cam.ViewportSize or Vector2.new(1280, 720)
	end

	local function rect(o)
		local p = o.Parent
		if not p then return nil end
		local px, py, pw, ph, k
		if p:IsA("ScreenGui") then
			local full = screen()
			local top = 0
			if not p.IgnoreGuiInset then top = GuiService:GetGuiInset().Y end
			px, py, pw, ph, k = 0, top, full.X, full.Y - top, 1
			if veil and p.AbsoluteSize.X > 0 then
				local d = p.AbsolutePosition - veil.AbsolutePosition
				px, py, pw, ph = d.X, d.Y, p.AbsoluteSize.X, p.AbsoluteSize.Y
			end
		else
			local x, y, w, h, pk = rect(p)
			if not x then return nil end
			px, py, pw, ph, k = x, y, w, h, pk
		end
		local sc = o:FindFirstChildOfClass("UIScale")
		local s = sc and sc.Scale or 1
		local w = (o.Size.X.Scale * pw + o.Size.X.Offset * k) * s
		local h = (o.Size.Y.Scale * ph + o.Size.Y.Offset * k) * s
		local x = px + o.Position.X.Scale * pw + o.Position.X.Offset * k - o.AnchorPoint.X * w
		local y = py + o.Position.Y.Scale * ph + o.Position.Y.Offset * k - o.AnchorPoint.Y * h
		return x, y, w, h, k * s
	end

	local function parentScale(o)
		local k, p = 1, o.Parent
		while p and p:IsA("GuiObject") do
			local sc = p:FindFirstChildOfClass("UIScale")
			if sc then k = k * sc.Scale end
			p = p.Parent
		end
		return math.max(k, 0.05)
	end

	local function apply(it)
		local o = it.get()
		if not o then return end
		local d = data[it.id]
		local base = o:GetAttribute("EdPos")
		if not base then
			if not d then return o end
			base = o.Position
			o:SetAttribute("EdPos", base)
		end
		local sc = o:FindFirstChildOfClass("UIScale")
		if not sc then sc = new("UIScale", {}, o) end
		local bs = o:GetAttribute("EdScale")
		if not bs then
			bs = sc.Scale
			o:SetAttribute("EdScale", bs)
		end
		local full, k = screen(), parentScale(o)
		sc.Scale = bs * (d and d.s or 1)
		o.Position = base + UDim2.fromOffset((d and d.x or 0) * full.X / k, (d and d.y or 0) * full.Y / k)
		return o
	end

	local function applyAll()
		for _, it in ipairs(items) do pcall(apply, it) end
	end

	local function entry(id)
		if not data[id] then data[id] = { x = 0, y = 0, s = 1 } end
		return data[id]
	end

	local function refresh()
		for _, g in ipairs(ghosts) do
			local o = g.it.get()
			local ok, x, y, w, h = pcall(function() return rect(o) end)
			local show = o ~= nil and ok and x ~= nil
			g.box.Visible = show
			if show then
				g.box.Position = UDim2.fromOffset(x, y)
				g.box.Size = UDim2.fromOffset(w, h)
				local on = sel == g.it
				g.line.Color = on and RED or WHITE
				g.line.Thickness = on and 2.5 or 1.2
				g.box.BackgroundTransparency = on and 0.55 or 0.75
				g.grip.BackgroundColor3 = on and RED or BLUE
				g.box.ZIndex = on and 4 or 2
			end
		end
		if info then
			info.Text = sel and (sel.label .. "  •  " .. math.floor((data[sel.id] and data[sel.id].s or 1) * 100 + 0.5) .. "%") or "TOQUE EM UM BOTÃO"
		end
	end

	local function resize(it, value)
		entry(it.id).s = clamp(value, 0.5, 2.2)
		dirty = true
		apply(it)
		refresh()
	end

	local function isPress(i)
		return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
	end

	local function startDrag(mode, it, input)
		if drag then return end
		local d = it and entry(it.id)
		local x, y, w, h
		if it then
			local o = it.get()
			if not o then return end
			x, y, w, h = rect(o)
		end
		drag = { mode = mode, it = it, input = input, from = input.Position, x = d and d.x, y = d and d.y, s = d and d.s, rx = x, ry = y, w = w, h = h, bar = bar2 and bar2.Position }
	end

	local function onMove(input)
		if not drag then return end
		local touch = drag.input.UserInputType == Enum.UserInputType.Touch
		if touch then
			if input ~= drag.input then return end
		elseif input.UserInputType ~= Enum.UserInputType.MouseMovement then
			return
		end
		local dx, dy = input.Position.X - drag.from.X, input.Position.Y - drag.from.Y
		if drag.mode == "bar" then
			bar2.Position = drag.bar + UDim2.fromOffset(dx, dy)
			return
		end
		local full, d = screen(), entry(drag.it.id)
		if drag.mode == "move" then
			dx = clamp(dx, -drag.rx - drag.w / 2, full.X - drag.rx - drag.w / 2)
			dy = clamp(dy, -drag.ry - drag.h / 2, full.Y - drag.ry - drag.h / 2)
			d.x, d.y = drag.x + dx / full.X, drag.y + dy / full.Y
			dirty = true
			apply(drag.it)
			refresh()
		else
			local grow = math.max((drag.w + dx) / math.max(drag.w, 1), (drag.h + dy) / math.max(drag.h, 1))
			resize(drag.it, drag.s * grow)
		end
	end

	local function onEnd(input)
		if not drag then return end
		local same = input == drag.input or (drag.input.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1)
		if not same then return end
		drag = nil
		if dirty then save() end
	end

	local function paintEdit(on)
		local b = Z.editBtn
		if not b then return end
		b.edge.Color = on and RED or UI.Edge
		b.glow.BackgroundColor3 = on and RED or UI.Blue
		b.st.Text = on and "EDITANDO" or "BOTÕES"
		b.st.TextColor3 = on and RED or UI.Muted
		for _, p in ipairs(b.icon) do p.BackgroundColor3 = on and RED or UI.Text end
	end

	local function close()
		if dirty then save() end
		Z.editing = false
		drag, sel = nil, nil
		for _, c in ipairs(edConns) do c:Disconnect() end
		edConns, ghosts = {}, {}
		if over then over:Destroy() end
		over, veil, bar2, info = nil, nil, nil, nil
		paintEdit(false)
	end

	local function toolButton(text, x, y, w, color, fn)
		local b = new("TextButton", { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, 30), BackgroundColor3 = color, BorderSizePixel = 0, Text = text, TextColor3 = WHITE, Font = Enum.Font.Bangers, TextSize = 12, ZIndex = 11 }, bar2)
		round(b, 9)
		b.Activated:Connect(fn)
		return b
	end

	local function open()
		Z.editing = true
		over = new("ScreenGui", { Name = "SpiderEditor_JXz", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 200, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, pgui())
		veil = new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.6, BorderSizePixel = 0, Text = "", AutoButtonColor = false }, over)
		for _, it in ipairs(items) do
			local box = new("TextButton", { BackgroundColor3 = DARK, BorderSizePixel = 0, AutoButtonColor = false, Text = "", ZIndex = 2 }, over)
			round(box, 10)
			local line = stroke(box, WHITE, 1.2, 0)
			new("TextLabel", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -2), Size = UDim2.new(1, -4, 0, 12), BackgroundTransparency = 1, Text = it.label, TextColor3 = WHITE, TextStrokeTransparency = 0.3, Font = Enum.Font.Bangers, TextScaled = true, ZIndex = 3 }, box)
			local grip = new("TextButton", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(1, 1), Size = UDim2.fromOffset(20, 20), BorderSizePixel = 0, AutoButtonColor = false, Text = "", ZIndex = 5 }, box)
			round(grip, 10)
			stroke(grip, WHITE, 1.5, 0)
			for i = 0, 2 do
				new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(7 + i * 3, 13 - i * 3), Size = UDim2.fromOffset(3, 3), BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 6 }, grip)
			end
			box.InputBegan:Connect(function(i)
				if not isPress(i) then return end
				sel = it
				startDrag("move", it, i)
				refresh()
			end)
			grip.InputBegan:Connect(function(i)
				if not isPress(i) then return end
				sel = it
				startDrag("size", it, i)
				refresh()
			end)
			ghosts[#ghosts + 1] = { it = it, box = box, line = line, grip = grip }
		end

		bar2 = new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 10), Size = UDim2.fromOffset(296, 104), BackgroundColor3 = DARK, BorderSizePixel = 0, Active = true, ZIndex = 10 }, over)
		round(bar2, 14)
		stroke(bar2, RED, 1.5, 0)
		info = new("TextLabel", { Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, TextColor3 = WHITE, Font = Enum.Font.Bangers, TextSize = 13, Active = true, ZIndex = 11 }, bar2)
		info.InputBegan:Connect(function(i)
			if isPress(i) then startDrag("bar", nil, i) end
		end)
		local grey = Color3.fromRGB(34, 36, 48)
		toolButton("−", 10, 32, 60, grey, function()
			if sel then resize(sel, entry(sel.id).s - 0.1) save() end
		end)
		toolButton("+", 76, 32, 60, grey, function()
			if sel then resize(sel, entry(sel.id).s + 0.1) save() end
		end)
		toolButton("RESETAR ESTE", 142, 32, 144, grey, function()
			if not sel then return end
			data[sel.id] = nil
			apply(sel)
			save()
			refresh()
		end)
		toolButton("RESETAR TUDO", 10, 68, 134, grey, function()
			data = {}
			applyAll()
			save()
			refresh()
		end)
		toolButton("SALVAR E SAIR", 150, 68, 136, RED, function()
			if not save() then dbg("writefile indisponível: posições valem só nesta sessão") end
			close()
		end)

		edConns[#edConns + 1] = UIS.InputChanged:Connect(onMove)
		edConns[#edConns + 1] = UIS.InputEnded:Connect(onEnd)
		edConns[#edConns + 1] = RunService.RenderStepped:Connect(refresh)
		paintEdit(true)
		refresh()
	end

	Z.editToggle = function()
		if Z.editing then close() else open() end
	end
	Z.editDestroy = close

	if Z.editBtn then
		local holder = Z.editBtn.face:FindFirstChild("Icone")
		if holder then
			for _, c in ipairs(holder:GetChildren()) do c:Destroy() end
			local parts = {}
			local function px(parent, w, h, x, y, color, r, rot)
				local f = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, x, 0.5, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = color, BorderSizePixel = 0, Rotation = rot or 0 }, parent)
				if r then round(f, r) end
				return f
			end
			local function ink(...)
				local f = px(...)
				parts[#parts + 1] = f
				return f
			end
			for _, sx in ipairs({ -1, 1 }) do
				for _, sy in ipairs({ -1, 1 }) do
					ink(holder, 10, 3, sx * 16, sy * 17, UI.Text, 1)
					ink(holder, 3, 10, sx * 19.5, sy * 13.5, UI.Text, 1)
				end
			end
			local pen = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(10, 34), BackgroundTransparency = 1, Rotation = 45 }, holder)
			ink(pen, 10, 6, 0, -13, UI.Text, 3)
			px(pen, 10, 2, 0, -9, UI.Red)
			ink(pen, 10, 16, 0, 0, UI.Text)
			px(pen, 2, 16, 0, 0, UI.Face)
			for i, w in ipairs({ 8, 6, 4 }) do ink(pen, w, 2, 0, 7 + i * 2, UI.Text) end
			px(pen, 2, 3, 0, 15.5, UI.Red, 1)
			Z.editBtn.icon = parts
		end
	end

	local acc = 0
	track(RunService.Heartbeat:Connect(function(dt)
		acc = acc + dt
		if acc < 1 or drag then return end
		acc = 0
		applyAll()
	end))
	task.defer(applyAll)
end)()


end, debug.traceback)
if not ok0 then
	pcall(function()
		game:GetService("StarterGui"):SetCore("ChatMakeSystemMessage", { Text = "[Aranha] ERRO FATAL: " .. tostring(err0), Color = Color3.fromRGB(255, 80, 80) })
	end)
	warn("[ARANHA] erro: " .. tostring(err0))
end
