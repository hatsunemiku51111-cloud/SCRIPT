-- AVISO: NAO ADICIONE COMENTARIOS NESTE SCRIPT. Mantenha o codigo sem nenhum comentario.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ContentProvider = game:GetService("ContentProvider")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local lp = Players.LocalPlayer

local env = (getgenv and getgenv()) or _G
if env.__CatPet then pcall(env.__CatPet.destroy) end

local CONFIG = {
	Name = "Mimi",
	FurColor = Color3.fromRGB(230, 150, 70),
	StripeColor = Color3.fromRGB(170, 95, 35),
	EyeColor = Color3.fromRGB(120, 255, 120),
	NoseColor = Color3.fromRGB(255, 150, 170),
	Breed = "caramelo",
	FollowOffset = Vector3.new(3, 0, 3),
	StartMoveDistance = 3,
	StopMoveDistance = 0.6,
	MaxSpeed = 16,
	RunSpeed = 28,
	RunDistance = 14,
	TeleportDistance = 80,
	SitAfterSeconds = 5,
	SleepAfterSeconds = 14,
	AutoSleep = true,
	AutoStretch = true,
	StretchMin = 40,
	StretchMax = 90,
	WakeStretch = true,
	WakeStretchMaxDist = 35,

	JumpMaxUp = 3.2,
	JumpWithOwner = 0.7,

	MeowShortId = "rbxassetid://134699420140804",
	MeowId = "rbxassetid://83454004588488",
	PurrId = "rbxassetid://89976106971280",
	MeowVolume = 1,
	PurrVolume = 0.5,
	IdleMeowMin = 70,
	IdleMeowMax = 160,
	MeowCooldown = 20,

	HungerStart = 85,
	HungerMinutes = 14,
	HungryBelow = 35,
	StarvingBelow = 15,
	FeedAmount = 45,
	EatSeconds = 12,
	EatCrouch = 0.42,
	GoreBlood = true,
	BloodFadeSeconds = 40,
	RipSoundId = "",
	ChewSoundId = "",
	EatDistance = 1.2,
	HungryMeowMin = 25,
	HungryMeowMax = 50,

	Gestures = true,
	GestureMin = 14,
	GestureMax = 36,

	ReactToPlayers = true,
	WatchDistance = 22,
	ReactToExplosions = true,
	ScareDistance = 70,

	ClickMaxDistance = 90,
	CarryOffset = CFrame.new(0, -0.1, -0.92),
	CarryPitch = 1.0,
	CarryYaw = 0,
	CarrySleep = 0.8,
	LockMoveDuringActions = true,
	ReleaseButtonPos = UDim2.fromScale(0.5, 0.8),
	HeadCarryOffset = Vector3.new(0, 0.3, 0.12),
	HeadCarrySeconds = 1.5,
	HeadCarryButtonSeconds = 8,
	HeadCarrySplay = 0.5,
	HeadCarryFrontRest = 0.15,
	HeadCarryHindRest = -0.1,
	HeadCarryTailRest = -0.45,
	HeadCallDistance = 1.9,
	CastShadows = true,
	OfflineDecay = true,
	OfflineMinHunger = 25,
	ExplosionScanDeep = true,
	Language = "pt",

}

local SAVE_FILE = "CatPet_save.json"
local HttpService = game:GetService("HttpService")
local SAVED = {}
do
	local okR, raw = pcall(function()
		if isfile and readfile and isfile(SAVE_FILE) then return readfile(SAVE_FILE) end
	end)
	if okR and type(raw) == "string" and #raw > 0 then
		local okJ, data = pcall(function() return HttpService:JSONDecode(raw) end)
		if okJ and type(data) == "table" then SAVED = data end
	end
	if type(SAVED.name) == "string" and #SAVED.name > 0 then CONFIG.Name = SAVED.name:sub(1, 16) end
	if type(SAVED.breed) == "string" then CONFIG.Breed = SAVED.breed end
	if type(SAVED.hunger) ~= "number" then SAVED.hunger = nil end
	if SAVED.hunger and CONFIG.OfflineDecay and type(SAVED.t) == "number" then
		local away = os.time() - SAVED.t
		if away > 0 then
			local drop = away / (CONFIG.HungerMinutes * 60) * 100
			SAVED.hunger = math.max(math.min(SAVED.hunger, CONFIG.OfflineMinHunger), SAVED.hunger - drop)
		end
	end
	if SAVED.hunger then SAVED.hunger = math.max(0, math.min(100, SAVED.hunger)) end
end
local lastSaved = nil
local function saveData(hungerValue, force)
	if not writefile then return end
	local h = math.floor(hungerValue * 10 + 0.5) / 10
	local key = CONFIG.Name .. "|" .. CONFIG.Breed .. "|" .. h
	if not force and key == lastSaved then return end
	local ok = pcall(function()
		writefile(SAVE_FILE, HttpService:JSONEncode({ v = 2, name = CONFIG.Name, breed = CONFIG.Breed, hunger = h, t = os.time() }))
	end)
	if ok then lastSaved = key end
end

local STRINGS = {
	pt = { feed = "Alimentar", full = "Estou cheio!", pet = "Fazer carinho", release = "Soltar", hunger = "Fome", namePlaceholder = "Nome do gato", headUp = "Colocar na cabeça", callCat = "%s, vem cá!" },
	en = { feed = "Feed", full = "I'm full!", pet = "Pet", release = "Put down", hunger = "Hunger", namePlaceholder = "Cat name", headUp = "Put on head", callCat = "Come here, %s!" },
}
local LANG = CONFIG.Language
if LANG ~= "pt" and LANG ~= "en" then
	local okL, loc = pcall(function() return string.lower(lp.LocaleId) end)
	LANG = (okL and loc:sub(1, 2) == "pt") and "pt" or "en"
end
local function getText(key) return STRINGS[LANG][key] end

local RGB = Color3.fromRGB
local BREEDS = {
	{ id = "caramelo", pt = "Caramelo", en = "Ginger",
		body = RGB(230, 150, 70), stripe = RGB(176, 100, 40), brow = RGB(176, 100, 40), flank = RGB(190, 110, 46), flankStyle = "bars",
		rings = RGB(190, 110, 46), tip = RGB(176, 100, 40), bib = RGB(255, 232, 200), pads = RGB(255, 226, 190), blush = RGB(255, 150, 150),
		eye = RGB(120, 255, 120), nose = RGB(255, 150, 170), earIn = RGB(255, 170, 185) },
	{ id = "siames", pt = "Siamês", en = "Siamese",
		body = RGB(240, 224, 196), head = RGB(98, 68, 54), legs = RGB(98, 68, 54), ears = RGB(98, 68, 54), tail = RGB(98, 68, 54), earScale = 1.2,
		pads = RGB(132, 98, 82), blush = RGB(255, 170, 170),
		eye = RGB(90, 180, 255), nose = RGB(140, 96, 100), earIn = RGB(170, 120, 120) },
	{ id = "preto", pt = "Preto", en = "Black",
		body = RGB(30, 30, 36), pads = RGB(62, 62, 70), blush = RGB(200, 110, 130),
		eye = RGB(255, 205, 60), nose = RGB(90, 64, 72), earIn = RGB(90, 64, 72) },
	{ id = "branco", pt = "Branco", en = "White",
		body = RGB(248, 248, 248), pads = RGB(255, 236, 242), blush = RGB(255, 170, 190), whisker = RGB(205, 205, 214),
		eyeL = RGB(110, 190, 255), eyeR = RGB(255, 200, 70), nose = RGB(255, 170, 185), earIn = RGB(255, 180, 195) },
	{ id = "cinza", pt = "Cinza", en = "Gray",
		body = RGB(142, 152, 168), chest = RGB(152, 162, 178), tip = RGB(118, 128, 146), pads = RGB(178, 188, 202), blush = RGB(232, 150, 170),
		eye = RGB(120, 255, 150), nose = RGB(115, 105, 118), earIn = RGB(190, 150, 168) },
	{ id = "tigrado", pt = "Tigrado", en = "Gray Tabby",
		body = RGB(160, 160, 166), stripe = RGB(70, 70, 80), brow = RGB(70, 70, 80), flank = RGB(78, 78, 90), flankStyle = "bars",
		rings = RGB(70, 70, 80), tip = RGB(70, 70, 80), paws = RGB(232, 232, 236), bib = RGB(226, 226, 232), pads = RGB(226, 226, 232),
		blush = RGB(255, 160, 170), eye = RGB(255, 190, 60), nose = RGB(255, 150, 170), earIn = RGB(255, 170, 185) },
	{ id = "tuxedo", pt = "Tuxedo", en = "Tuxedo",
		body = RGB(32, 32, 38), paws = RGB(248, 248, 248), bib = RGB(248, 248, 248), blaze = RGB(248, 248, 248), pads = RGB(248, 248, 248),
		blush = RGB(255, 150, 170), eye = RGB(190, 255, 100), nose = RGB(255, 150, 170), earIn = RGB(255, 170, 185) },
	{ id = "tricolor", pt = "Tricolor", en = "Calico",
		body = RGB(232, 150, 70), chest = RGB(246, 242, 236), head = RGB(246, 242, 236), legs = RGB(246, 242, 236),
		earL = RGB(232, 150, 70), earR = RGB(40, 40, 46), tail = RGB(232, 150, 70), tip = RGB(40, 40, 46),
		stripe = RGB(40, 40, 46), brow = RGB(240, 160, 80), flank = RGB(40, 40, 46), flankStyle = "spots",
		pads = RGB(255, 238, 230), blush = RGB(255, 150, 160), eye = RGB(150, 230, 120), nose = RGB(255, 150, 170), earIn = RGB(255, 170, 185) },
	{ id = "ragdoll", pt = "Ragdoll", en = "Ragdoll",
		body = RGB(238, 230, 216), chest = RGB(245, 240, 232), head = RGB(120, 130, 152), legs = RGB(120, 130, 152), ears = RGB(120, 130, 152),
		tail = RGB(120, 130, 152), paws = RGB(250, 250, 250), bib = RGB(252, 252, 252), blaze = RGB(250, 250, 250), pads = RGB(244, 240, 234),
		blush = RGB(255, 170, 180), eye = RGB(90, 170, 255), nose = RGB(200, 140, 150), earIn = RGB(225, 170, 180) },
	{ id = "bengal", pt = "Bengal", en = "Bengal", earScale = 1.1,
		body = RGB(214, 160, 84), chest = RGB(234, 196, 128), stripe = RGB(92, 52, 26), brow = RGB(92, 52, 26), flank = RGB(92, 52, 26), flankStyle = "spots",
		rings = RGB(92, 52, 26), tip = RGB(60, 34, 18), bib = RGB(240, 214, 160), pads = RGB(240, 214, 160), blush = RGB(240, 150, 130),
		eye = RGB(170, 230, 70), nose = RGB(200, 110, 100), earIn = RGB(240, 170, 150) },
	{ id = "vaquinha", pt = "Vaquinha", en = "Cow Cat",
		body = RGB(248, 248, 250), earL = RGB(30, 30, 36), earR = RGB(248, 248, 250), tail = RGB(30, 30, 36), tip = RGB(248, 248, 250),
		stripe = RGB(30, 30, 36), flank = RGB(30, 30, 36), flankStyle = "spots", paws = RGB(30, 30, 36),
		pads = RGB(255, 236, 240), blush = RGB(255, 150, 170), whisker = RGB(205, 205, 214),
		eye = RGB(255, 200, 80), nose = RGB(255, 150, 170), earIn = RGB(255, 170, 185) },
	{ id = "chocolate", pt = "Chocolate", en = "Chocolate",
		body = RGB(124, 82, 56), chest = RGB(140, 96, 68), ears = RGB(104, 68, 46), tip = RGB(96, 62, 42), pads = RGB(172, 126, 96), blush = RGB(230, 140, 140),
		eye = RGB(255, 214, 80), nose = RGB(150, 96, 96), earIn = RGB(190, 130, 120) },
}
local BREED_INDEX = {}
for i, b in ipairs(BREEDS) do BREED_INDEX[b.id] = i end
if not BREED_INDEX[CONFIG.Breed] then CONFIG.Breed = BREEDS[1].id end

local SIT = {
	ChestPitch = 0.65,
	HipsDrop = 0.43,
	HindPitch = 1.45,
}

local SLEEP = {
	PawTuck = 1.55,
	PawLift = 0.07,
	HeadDrop = 0.15,
	HeadRoll = 0.2,
}

local STRETCH = {
	Chest = -0.5,
	FrontLeg = 1.0,
	HindBack = 0.25,
	Duration = 2.4,
}

local GEST = {
	WashPaw = 2.75,
}

local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local function lerp(a, b, k) return a + (b - a) * k end
local function clamp(x, a, b) return math.max(a, math.min(b, x)) end
local function smooth(e0, e1, x)
	local k = clamp((x - e0) / (e1 - e0), 0, 1)
	return k * k * (3 - 2 * k)
end

local model = Instance.new("Model")
model.Name = "CatPet"

local nodes, byName, blinkNodes = {}, {}, {}

local function add(def)
	local part = Instance.new(def.class or "Part")
	part.Name = def.name
	if def.shape then part.Shape = def.shape end
	part.Size = def.size
	part.Color = def.color
	part.Material = def.material or Enum.Material.SmoothPlastic
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = CONFIG.CastShadows == true
	part.Massless = true
	part.Parent = model
	def.part = part
	def.pivot = def.pivot or CF()
	def.offset = def.offset or CF()
	nodes[#nodes + 1] = def
	byName[def.name] = def
	if def.blink then blinkNodes[#blinkNodes + 1] = def end
	return def
end

local fur, stripe = CONFIG.FurColor, CONFIG.StripeColor

add{ name = "Hips", size = V3(0.9, 0.8, 0.85), color = fur, pivot = CF(0, 0.85, 0), offset = CF(0, 0, 0.425),
	anim = function(s)
		local p = s.phase

		local walkBob = lerp(0.025 * math.abs(math.sin(2 * p)), 0.05 * math.abs(math.sin(p)), s.tr)
		local gallopBob = 0.1 * (0.5 + 0.5 * math.sin(p + 0.6))
		local bob = s.gait * lerp(walkBob, gallopBob, s.gl)
		local y = -SIT.HipsDrop * s.sit + bob * (1 - s.ja) - 0.12 * s.jc - s.rollDrop

		local stepSway = s.gait * (1 - s.gl)
		local roll = s.bank + s.rollAng + math.sin(s.t * 52 + 2) * 0.05 * s.shake + math.sin(p) * 0.035 * stepSway
			+ math.sin(s.t * 0.55) * 0.008 * (1 - s.sit) * (1 - s.gait)
		local yaw = math.sin(p) * 0.03 * stepSway + math.sin(s.t * 14) * 0.33 * s.wiggle + math.sin(s.t * 52) * 0.2 * s.shake
		local pitch = s.lean + math.sin(p + 0.6) * 0.1 * s.gl * s.gait * (1 - s.ja)
			+ 0.1 * s.jc + 0.25 * s.jv * s.ja
		s.hp = pitch
		return CF(0, y, 0) * ANG(pitch, yaw, roll)
	end }
add{ name = "Chest", parent = "Hips", size = V3(0.9, 0.8, 0.85), color = fur, offset = CF(0, 0, -0.425),
	anim = function(s)
		local p = s.phase
		local breathAmp = lerp(lerp(0.008, 0.012, s.sit), 0.02, s.sleep) + 0.015 * s.gait
		local pitch = SIT.ChestPitch * s.up
			+ STRETCH.Chest * s.stretch
			+ math.sin(s.breath) * breathAmp
			+ math.sin(s.t * 38) * 0.004 * s.sleep
			+ 0.03 * (1 + math.sin(p + 1.2)) * s.gait * (1 - s.gl)
			+ s.gl * s.gait * (1 - s.ja) * (0.2 * math.sin(p + 1.4) + 0.06)
			+ 0.12 * s.jc + 0.12 * s.jv * s.ja - CONFIG.EatCrouch * s.eat
			+ 0.08 * s.yawn - 0.42 * s.wiggle
		s.cp = pitch

		local yaw = -math.sin(p) * 0.05 * s.gait * (1 - s.gl) - math.sin(s.t * 52 + 0.7) * 0.14 * s.shake - 0.28 * s.curl * s.curlDir
			- math.sin(s.t * 14) * 0.33 * s.wiggle
		return ANG(pitch, yaw, 0)
	end }

local WAIST_WIDTH, BODY_HALF_HEIGHT = 0.9, 0.4
local waistWedges = {
	add{ name = "WaistWedgeA", class = "WedgePart", size = V3(WAIST_WIDTH, 0.1, 0.1), color = fur, skip = true },
	add{ name = "WaistWedgeB", class = "WedgePart", size = V3(WAIST_WIDTH, 0.1, 0.1), color = fur, skip = true },
}

for i, d in ipairs({ { "Chest", -0.4 }, { "Hips", 0.25 }, { "Hips", 0.6 } }) do
	add{ name = "Stripe" .. i, parent = d[1], size = V3(0.5, 0.05, 0.18), color = stripe, pivot = CF(0, 0.415, d[2]) }
end

local PI = math.pi
local legs = {
	{ name = "LegFL", parent = "Chest", side = -1, z = -0.6, front = true, w = 1.5 * PI, t = 2 * PI, g = PI },
	{ name = "LegFR", parent = "Chest", side = 1, z = -0.6, front = true, w = 0.5 * PI, t = PI, g = PI + 0.3 },
	{ name = "LegBL", parent = "Hips", side = -1, z = 0.6, front = false, w = PI, t = PI, g = 0.3 },
	{ name = "LegBR", parent = "Hips", side = 1, z = 0.6, front = false, w = 0, t = 0, g = 0 },
}
for _, l in ipairs(legs) do
	local function gaitValues(s)
		local off = lerp(lerp(l.w, l.t, s.tr), l.g, s.gl)
		local ph = s.phase + off
		local amp = lerp(lerp(0.5, 0.7, s.tr), 0.95, s.gl) * s.gait * (1 - s.sit) * (1 - s.stretch) * (1 - s.ja)

		local swing = (math.sin(ph) + 0.18 * math.sin(2 * ph + 0.5)) * amp

		local lift = math.max(0, math.cos(ph)) * lerp(0.13, 0.08, s.gl) * s.gait * (1 - s.sit) * (1 - s.ja)
		return swing, lift
	end
	local anim
	if l.front then
		anim = function(s)
			local swing, lift = gaitValues(s)
			local ang = swing - s.cp - s.hp * 0.6 + STRETCH.FrontLeg * s.stretch + SLEEP.PawTuck * s.sleep
				+ 0.55 * s.jc + 0.9 * s.ja

			local pw = (l.side > 0) and s.pawR or s.pawL
			local pu = (l.side > 0) and s.pawRU or s.pawLU
			ang = ang + 0.9 * pw + 0.5 * pu

			local rightK = (l.side > 0) and 1 or 0
			ang = ang + GEST.WashPaw * s.wash * rightK + 0.2 * math.sin(s.t * 9) * s.wash * rightK
				+ 0.8 * s.wiggle + 0.5 * math.sin(s.t * 6.5 + (1 - rightK) * 1.7) * s.rollK
				+ 0.4 * math.max(0, math.sin(s.t * 5.5 + rightK * PI)) * s.knead
			local ck = s.carry
			if ck > 0.001 then ang = lerp(ang, -s.cpitch * 0.7 + s.cl[l.name], ck) end

			local eatLift = 0.92 * (0.6 * math.sin(CONFIG.EatCrouch) - 0.35 * (1 - math.cos(CONFIG.EatCrouch)))
			return CF(0, lift + SLEEP.PawLift * s.sleep + eatLift * s.eat + 0.26 * pu, 0) * ANG(ang, 0, ck * (s.clr[l.name] + 0.08 * l.side) - 0.25 * s.wash * rightK)
		end
	else
		anim = function(s)
			local swing, lift = gaitValues(s)
			local k = s.sit
			local ang = swing - s.hp * 0.6 + SIT.HindPitch * k - STRETCH.HindBack * s.stretch
				- 0.55 * s.jc - 0.9 * s.ja
			local ck = s.carry
			ang = ang + 0.5 * math.sin(s.t * 6.5 + ((l.side > 0) and 3.1 or 0) + 0.9) * s.rollK
			if ck > 0.001 then ang = lerp(ang, -s.cpitch * 0.95 + s.cl[l.name], ck) end
			return CF(0.24 * l.side * k, 0.12 * k + lift, 0) * ANG(ang, 0, ck * (s.clr[l.name] + 0.1 * l.side))
		end
	end
	add{ name = l.name, parent = l.parent, size = V3(0.26, 0.6, 0.26), color = fur,
		pivot = CF(0.28 * l.side, -0.35, l.z), offset = CF(0, -0.2, 0), anim = anim }
end

add{ name = "Head", parent = "Chest", size = V3(0.75, 0.65, 0.65), color = fur, pivot = CF(0, 0.3, -1.0),
	anim = function(s)
		local p = s.phase

		local pitch = -s.cp * 0.9 - s.hp * 0.7
			+ math.sin(2 * p + 0.4) * 0.035 * s.gait * (1 - s.gl)
			+ math.sin(p + 0.9) * 0.1 * s.gl * s.gait
			+ s.lookPitch
			+ 0.2 * s.mouth + 0.1 * s.ja
			+ 0.35 * s.yawn - 0.3 * s.wash + 0.08 * math.sin(s.t * 9) * s.wash - 0.15 * s.curl
			- 0.8 * s.eat + s.lapHead + 0.12 * s.petPurr + 0.25 * s.headRip
			+ 0.18 * s.petHead + 0.5 * s.petChin - 0.1 * s.petBack + 0.04 * math.sin(s.t * 3.4) * s.petHead + 0.35 * math.sin(math.pi * s.bump)
			- 0.85 * s.cpitch * s.carry + s.chd * s.carry
		local roll = s.tilt + SLEEP.HeadRoll * s.sleep + math.sin(s.t * 52 + 1.4) * 0.22 * s.shake + 0.12 * s.petHead + 0.25 * s.petChin
		return CF(0, -SLEEP.HeadDrop * s.sleep, 0) * ANG(pitch, s.look - 0.9 * s.curl * s.curlDir, roll)
	end }

for _, side in ipairs({ -1, 1 }) do

	add{ name = "Ear" .. side, parent = "Head", size = V3(0.2, 0.26, 0.1), color = fur,
		pivot = CF(0.24 * side, 0.33, 0.02), offset = CF(0, 0.05, 0),
		anim = function(s)
			local tw = (side < 0) and s.earL or s.earR
			local roll = -side * (0.2 + tw + s.earBack * 0.35 + 0.15 * s.sleep) + math.sin(s.t * 58 + side) * 0.5 * s.shake
			return ANG(s.earBack * 0.7, 0, roll)
		end }

	add{ name = "EarIn" .. side, parent = "Ear" .. side, size = V3(0.1, 0.15, 0.08), color = CONFIG.NoseColor,
		pivot = CF(0, 0.04, -0.05) }

	add{ name = "Eye" .. side, parent = "Head", size = V3(0.2, 0.22, 0.07), color = CONFIG.EyeColor,
		material = Enum.Material.Neon, pivot = CF(0.18 * side, 0.05, -0.33), blink = true,
		anim = function(s) return ANG(0, 0, -side * 0.4 * s.hEyes) end }
	add{ name = "Pupil" .. side, parent = "Head", size = V3(0.05, 0.17, 0.02), color = Color3.new(0, 0, 0),
		pivot = CF(0.18 * side, 0.05, -0.37), blink = true, pupil = true,
		anim = function(s) return CF(s.pupilX, 0, 0) * ANG(0, 0, -side * 0.4 * s.hEyes) end }
	add{ name = "Glint" .. side, parent = "Head", size = V3(0.06, 0.06, 0.02), color = Color3.new(1, 1, 1),
		material = Enum.Material.Neon, pivot = CF(0.18 * side - 0.04, 0.105, -0.384), blink = true, glint = true,
		anim = function(s) return CF(s.pupilX * 0.3, 0, 0) * ANG(0, 0, -side * 0.4 * s.hEyes) end }

	for i, a in ipairs({ 0.2, -0.12 }) do
		add{ name = "Whisker" .. side .. "_" .. i, parent = "Head", size = V3(0.42, 0.014, 0.014),
			color = Color3.fromRGB(245, 245, 245),
			pivot = CF(0.1 * side, -0.12 - (i - 1) * 0.03, -0.365), offset = CF(0.21 * side, 0, 0),
			anim = function(s)
				return ANG(0, -s.whisk * side, a * side + math.sin(s.t * 6 + i) * 0.015 * (1 - s.sleep))
			end }
	end
end
add{ name = "Nose", parent = "Head", size = V3(0.12, 0.09, 0.1), color = CONFIG.NoseColor, pivot = CF(0, -0.08, -0.33) }

add{ name = "Mouth", parent = "Head", size = V3(0.1, 0.02, 0.03), color = Color3.fromRGB(70, 15, 25), pivot = CF(0, -0.2, -0.335) }
byName.Mouth.part.Transparency = 1

add{ name = "Tongue", parent = "Head", size = V3(0.07, 0.022, 0.05), color = Color3.fromRGB(255, 105, 135), pivot = CF(0, -0.23, -0.30),
	anim = function(s) return CF(math.sin(s.t * 16) * 0.012 * s.tongue, -0.012 * s.lapDip * s.lap, -s.tongueLen / 2) * ANG(0.42 * s.lapDip * s.lap, 0, 0) end }
byName.Tongue.part.Transparency = 1

do
	local BLOOD = Color3.fromRGB(150, 12, 22)
	local function bloodNode(name, parent, size, pivot, show, color, key)
		local n = add{ name = name, parent = parent, size = size, color = color or BLOOD, pivot = pivot }
		local m = Instance.new("SpecialMesh")
		m.MeshType = Enum.MeshType.Sphere
		m.Parent = n.part
		n.part.Transparency = 1
		local last = 1
		n.anim = function(s)
			local tr = 1 - smooth(show, show + 0.35, s[key or "blood"])
			if math.abs(tr - last) > 0.01 then
				last = tr
				n.part.Transparency = tr
			end
			return CF()
		end
		return n
	end
	bloodNode("BloodMuzzle", "Head", V3(0.38, 0.2, 0.1), CF(0, -0.15, -0.325), 0)
	bloodNode("BloodChin", "Head", V3(0.3, 0.09, 0.36), CF(0, -0.31, -0.18), 0.35)
	bloodNode("BloodPawL", "LegFL", V3(0.32, 0.26, 0.32), CF(0, -0.38, 0), 0.15)
	bloodNode("BloodPawR", "LegFR", V3(0.32, 0.26, 0.32), CF(0, -0.38, 0), 0.15)
	local MILKCOL = Color3.fromRGB(252, 252, 250)
	bloodNode("MilkMustache", "Head", V3(0.4, 0.1, 0.1), CF(0, -0.17, -0.33), 0, MILKCOL, "milk")
	bloodNode("MilkChin", "Head", V3(0.22, 0.08, 0.2), CF(0, -0.3, -0.24), 0.45, MILKCOL, "milk")
end

local function tailWave(s, lag) return math.sin(s.tailPhase + lag) * s.tailAmp end
add{ name = "Tail1", parent = "Hips", size = V3(0.16, 0.16, 0.6), color = fur, pivot = CF(0, 0.2, 0.8), offset = CF(0, 0, 0.3),
	anim = function(s)
		local base = lerp(lerp(-0.8, -0.25, s.gl), 0.85, s.sit)
		base = lerp(base, -1.1, s.stretch)
		base = lerp(base, -0.1, s.ja)
		base = lerp(base, -1.3, s.petBack)
		local ck = s.carry
		if ck > 0.001 then base = lerp(base, (math.pi / 2 - s.cpitch) * 0.95 + s.ct[1], ck) end
		return ANG(base + math.cos(s.tailPhase * 0.7) * 0.05 * (1 - s.sit) * (1 - ck) + math.sin(s.t * 28) * 0.04 * s.petBack, 0, 0)
			* ANG(0, (tailWave(s, 0) * 0.7 + s.tl1 + 0.9 * s.curl * s.curlDir) * (1 - ck) + s.cty[1] * ck, 0)
	end }
add{ name = "Tail2", parent = "Tail1", size = V3(0.14, 0.14, 0.5), color = fur, pivot = CF(0, 0, 0.55), offset = CF(0, 0, 0.25),
	anim = function(s)
		local ck = s.carry
		return ANG(lerp(lerp(-0.25, -0.8, s.sit), 0.1 + s.ct[2], ck), 0, 0)
			* ANG(0, (tailWave(s, 0.7) + 0.9 * s.sit + 0.6 * s.sleep + s.tl2 + 1.1 * s.curl * s.curlDir) * (1 - ck) + s.cty[2] * ck, 0)
	end }
add{ name = "Tail3", parent = "Tail2", size = V3(0.12, 0.12, 0.44), color = stripe, pivot = CF(0, 0, 0.45), offset = CF(0, 0, 0.22),
	anim = function(s)
		local ck = s.carry
		return ANG(lerp(lerp(-0.2, 0, s.sit), 0.1 + s.ct[3], ck), 0, 0)
			* ANG(0, (tailWave(s, 1.4) * 1.3 + 0.8 * s.sit + 0.4 * s.sleep + s.tl3 + 0.9 * s.curl * s.curlDir) * (1 - ck) + s.cty[3] * ck, 0)
	end }

local foldWedges = {}
local function newFold(name, parent, child, ax, half, width, color, dir)
	local a = add{ name = name .. "A", class = "WedgePart", size = V3(width, 0.1, 0.1), color = color, skip = true }
	local b = add{ name = name .. "B", class = "WedgePart", size = V3(width, 0.1, 0.1), color = color, skip = true }
	a.part.Transparency = 1
	b.part.Transparency = 1
	foldWedges[#foldWedges + 1] = { a = a.part, b = b.part, parent = parent, child = child, ax = ax, half = half, width = width * 0.97, dir = dir, shown = false }
end
newFold("WaistFoldYaw", "Hips", "Chest", "x", 0.45, 0.8, fur, -1)
newFold("Tail2FoldPitch", "Tail1", "Tail2", "y", 0.07, 0.14, fur, 1)
newFold("Tail2FoldYaw", "Tail1", "Tail2", "x", 0.07, 0.14, fur, 1)
newFold("Tail3FoldPitch", "Tail2", "Tail3", "y", 0.06, 0.12, stripe, 1)
newFold("Tail3FoldYaw", "Tail2", "Tail3", "x", 0.06, 0.12, stripe, 1)

for _, l in ipairs(legs) do
	add{ name = "Paw" .. l.name, parent = l.name, size = V3(0.28, 0.17, 0.28), color = fur, pivot = CF(0, -0.425, 0) }
end
add{ name = "Bib", parent = "Chest", size = V3(0.46, 0.34, 0.1), color = fur, pivot = CF(0, -0.2, -0.83) }

local function roundOff(n)
	local m = Instance.new("SpecialMesh")
	m.MeshType = Enum.MeshType.Sphere
	m.Parent = n.part
	n.part.Transparency = 1
	return n
end
for _, side in ipairs({ -1, 1 }) do
	roundOff(add{ name = "Pad" .. side, parent = "Head", size = V3(0.17, 0.12, 0.08), color = fur, pivot = CF(0.075 * side, -0.13, -0.335) })
	roundOff(add{ name = "Blush" .. side, parent = "Head", size = V3(0.14, 0.08, 0.03), color = fur, pivot = CF(0.28 * side, -0.07, -0.328) })
end
roundOff(add{ name = "Blaze", parent = "Head", size = V3(0.1, 0.34, 0.03), color = fur, pivot = CF(0, 0.1, -0.332) })
for i, x in ipairs({ -0.1, 0, 0.1 }) do
	add{ name = "Brow" .. i, parent = "Head", size = V3(0.05, 0.02, i == 2 and 0.24 or 0.18), color = fur, pivot = CF(x, 0.325, -0.04) }.part.Transparency = 1
end
for i, d in ipairs({ { "Hips", 0.25 }, { "Hips", 0.6 }, { "Chest", -0.25 }, { "Chest", -0.6 } }) do
	for _, side in ipairs({ -1, 1 }) do
		roundOff(add{ name = "Flank" .. i .. "_" .. side, parent = d[1], size = V3(0.02, 0.3, 0.05), color = fur, pivot = CF(0.45 * side, 0.05, d[2]) })
	end
end
for i, d in ipairs({ { "Tail1", 0.2, 0.17 }, { "Tail1", 0.42, 0.17 }, { "Tail2", 0.12, 0.15 }, { "Tail2", 0.32, 0.15 } }) do
	add{ name = "Ring" .. i, parent = d[1], size = V3(d[3], d[3], 0.07), color = fur, pivot = CF(0, 0, d[2]) }.part.Transparency = 1
end

local function applyBreed(b)
	local body = b.body
	local chest = b.chest or body
	local head = b.head or chest
	local tail = b.tail or body
	local tip = b.tip or b.stripe or tail
	local eyeA = b.eyeL or b.eye
	local eyeB = b.eyeR or b.eye
	local function paint(name, c)
		local n = byName[name]
		n.color = c
		n.part.Color = c
	end
	local function show(name, c, tr)
		local n = byName[name]
		if c then
			n.color = c
			n.part.Color = c
		end
		n.part.Transparency = c and (tr or 0) or 1
	end
	paint("Hips", body)
	paint("Chest", chest)
	paint("Head", head)
	paint("LegFL", b.legs or chest)
	paint("LegFR", b.legs or chest)
	paint("LegBL", b.legs or body)
	paint("LegBR", b.legs or body)
	paint("Ear-1", b.earL or b.ears or head)
	paint("Ear1", b.earR or b.ears or head)
	paint("EarIn-1", b.earIn)
	paint("EarIn1", b.earIn)
	local ek = b.earScale or 1
	for _, nm in ipairs({ "Ear-1", "Ear1", "EarIn-1", "EarIn1" }) do
		local n = byName[nm]
		n.part.Size = n.size * ek
	end
	paint("Eye-1", eyeA)
	paint("Eye1", eyeB)
	paint("Nose", b.nose)
	paint("Tail1", tail)
	paint("Tail2", tail)
	paint("Tail3", tip)
	paint("WaistWedgeA", body)
	paint("WaistWedgeB", body)
	for i, f in ipairs(foldWedges) do
		local c = (i == 1) and body or ((i <= 3) and tail or tip)
		f.a.Color = c
		f.b.Color = c
	end
	local wc = b.whisker or Color3.fromRGB(245, 245, 245)
	for _, side in ipairs({ -1, 1 }) do
		for i = 1, 2 do paint("Whisker" .. side .. "_" .. i, wc) end
		show("Pad" .. side, b.pads)
		show("Blush" .. side, b.blush, 0.4)
	end
	show("Blaze", b.blaze)
	for i = 1, 3 do
		show("Brow" .. i, b.brow)
		show("Stripe" .. i, b.stripe)
	end
	local fs = (b.flankStyle == "spots") and V3(0.025, 0.14, 0.14) or V3(0.02, 0.3, 0.05)
	for i = 1, 4 do
		for _, side in ipairs({ -1, 1 }) do
			local nm = "Flank" .. i .. "_" .. side
			show(nm, b.flank)
			byName[nm].part.Size = fs
		end
	end
	for i = 1, 4 do show("Ring" .. i, b.rings) end
	for _, l in ipairs(legs) do show("Paw" .. l.name, b.paws) end
	show("Bib", b.bib)
end
applyBreed(BREEDS[BREED_INDEX[CONFIG.Breed]])

local bb = Instance.new("BillboardGui")
bb.Adornee = byName.Head.part
bb.Size = UDim2.fromOffset(100, 24)
bb.StudsOffset = V3(0, 1.2, 0)
bb.AlwaysOnTop = false
bb.Parent = byName.Head.part
local label = Instance.new("TextLabel")
label.Size = UDim2.fromScale(1, 1)
label.BackgroundTransparency = 1
label.Text = CONFIG.Name
label.TextColor3 = Color3.new(1, 1, 1)
label.TextStrokeTransparency = 0.3
label.Font = Enum.Font.GothamBold
label.TextSize = 16
label.Parent = bb

local zGui = Instance.new("BillboardGui")
zGui.Adornee = byName.Head.part
zGui.Size = UDim2.fromOffset(160, 30)
zGui.StudsOffset = V3(0, 1.85, 0)
zGui.AlwaysOnTop = false
zGui.Enabled = false
zGui.Parent = byName.Head.part
local zLabel = Instance.new("TextLabel")
zLabel.Position = UDim2.fromOffset(126, 0)
zLabel.Size = UDim2.fromOffset(34, 30)
zLabel.BackgroundTransparency = 1
zLabel.Text = "z"
zLabel.TextColor3 = Color3.fromRGB(200, 225, 255)
zLabel.TextStrokeTransparency = 0.4
zLabel.Font = Enum.Font.GothamBold
zLabel.TextSize = 20
zLabel.TextXAlignment = Enum.TextXAlignment.Left
zLabel.Parent = zGui

local function newSound(id, volume, looped)
	if not id or id == "" then return nil end
	local s = Instance.new("Sound")
	s.SoundId = id
	s.Volume = volume
	s.Looped = looped or false
	s.RollOffMode = Enum.RollOffMode.InverseTapered
	s.RollOffMinDistance = 10
	s.RollOffMaxDistance = 90
	s.Parent = byName.Head.part
	return s
end
local meowShort = newSound(CONFIG.MeowShortId, CONFIG.MeowVolume, false)
local meowLong = newSound(CONFIG.MeowId, CONFIG.MeowVolume, false)
local purr = newSound(CONFIG.PurrId, 0, true)
task.spawn(function()
	local list = {}
	for _, s in ipairs({ meowShort, meowLong, purr }) do
		if s then list[#list + 1] = s end
	end
	if #list > 0 then
			pcall(function() ContentProvider:PreloadAsync(list) end)
			for _, snd in ipairs(list) do
				if not snd.IsLoaded and snd.TimeLength <= 0 then warn("[CatPet] som nao carregou: " .. snd.SoundId) end
			end
		end
end)

model.Parent = workspace

local pos, yaw = nil, 0
local moving, teleportNext = false, true
local idleTime, sleepTimer, speedNow, peakSpeed = 0, 0, 0, 0
local wasSleeping, stretchClock = false, nil
local stretchTimer = CONFIG.StretchMin + math.random() * (CONFIG.StretchMax - CONFIG.StretchMin)
local jump, jumpCool, ownerWasJumping = nil, 0, false
local wallProbeT = 0
local st = {
	t = 0, phase = 0, gait = 0, tr = 0, gl = 0,
	sit = 0, sleep = 0, up = 0, stretch = 0, drowsy = 0,
	wakeHold = false,
	look = 0, lookPitch = 0, tilt = 0, pupilX = 0,
	bank = 0, lean = 0, turn = 0,
	mouth = 0, breath = 0,
	tailPhase = 0, tailAmp = 0.3, tl1 = 0, tl2 = 0, tl3 = 0,
	earL = 0, earR = 0, earBack = 0, whisk = 0,
	cp = 0, hp = 0,
	jc = 0, ja = 0, jv = 0,
	eat = 0, happy = 0, petPurr = 0, petHead = 0, petBack = 0, petChin = 0, knead = 0, bump = 0,
	pawR = 0, pawL = 0, pawRU = 0, pawLU = 0, headRip = 0, mouthRip = 0, blood = 0,
	yawn = 0, wash = 0, rollK = 0, rollAng = 0, rollDrop = 0, rollDir = 1, shake = 0, wiggle = 0,
	curl = 0, curlDir = 1, hEyes = 0, pBig = 0, tongue = 0, tongueLen = 0.05,
	lap = 0, lapDip = 0, lapUp = 0, lapHead = 0, lapTongue = 0, milk = 0,
	carry = 0, cpitch = 0, chd = 0,
	cl = { LegFL = 0, LegFR = 0, LegBL = 0, LegBR = 0 }, clr = { LegFL = 0, LegFR = 0, LegBL = 0, LegBR = 0 },
	ct = { 0, 0, 0 }, cty = { 0, 0, 0 },
}
local nextBlink, blinkEnd = 1, 0
local eyeOpen, lastOpen, lastDil = 1, 1, 1
local nextGlance, glanceYaw, glancePitch, glanceTilt, pupilTarget = 2, 0, 0, 0, 0
local earStates = { l = { nextT = 1.5, t0 = -10 }, r = { nextT = 3, t0 = -10 } }
local idleMeowTimer = CONFIG.IdleMeowMin + math.random() * (CONFIG.IdleMeowMax - CONFIG.IdleMeowMin)
local mouthClock, mouthLen, nextMeowOK = 0, 0, 0
local purrOn, lastZ = false, 1
local gN = V3(0, 1, 0)
local warned = false

local UP = V3(0, 1, 0)
local Z_TEXT = { "z", "zZ", "zZz" }

local function shortest(a) return ((a + math.pi) % (2 * math.pi)) - math.pi end
local function yawTo(d) return math.atan2(-d.X, -d.Z) end

local MEOW = {
	oi = { long = false, speed = { 1.02, 1.18 }, vol = 1.0 },
	curioso = { long = false, speed = { 1.1, 1.25 }, vol = 0.9, repeats = 2, gap = 0.18 },
	longo = { long = true, speed = { 0.94, 1.06 }, vol = 1.0 },
	manhoso = { long = true, speed = { 1.12, 1.22 }, vol = 0.8 },
	fome = { long = true, speed = { 0.8, 0.9 }, vol = 1.2, repeats = 2, gap = 0.25 },
	carinho = { long = false, speed = { 1.22, 1.35 }, vol = 0.55 },
	susto = { long = false, speed = { 1.4, 1.55 }, vol = 1.1 },
}
local meowQueue = {}

local function meowNow(kind, force)
	if kind == true then kind = "longo" elseif kind == false or kind == nil then kind = "oi" end
	local def = MEOW[kind] or MEOW.oi
	if not force and st.t < nextMeowOK then return end
	nextMeowOK = st.t + CONFIG.MeowCooldown
	idleMeowTimer = math.max(idleMeowTimer, CONFIG.IdleMeowMin)
	local s = def.long and meowLong or meowShort
	local at = 0
	for i = 1, (def.repeats or 1) do
		local speed = def.speed[1] + math.random() * (def.speed[2] - def.speed[1])
		local len = def.long and 1.3 or 0.6
		if s and s.TimeLength > 0.1 then len = s.TimeLength / speed else len = len / speed end
		meowQueue[#meowQueue + 1] = { at = st.t + at, s = s, speed = speed, vol = def.vol, len = math.min(len, 3) }
		at = at + len + (def.gap or 0)
	end
end
local function processMeowQueue()
	local i = 1
	while i <= #meowQueue do
		local m = meowQueue[i]
		if st.t >= m.at then
			table.remove(meowQueue, i)
			if m.s then
				m.s.PlaybackSpeed = m.speed
				m.s.Volume = CONFIG.MeowVolume * m.vol
				pcall(function()
					m.s:Stop()
					m.s:Play()
				end)
			end
			mouthLen = m.len
			mouthClock = 0
		else
			i += 1
		end
	end
end

local function fillTriangle(a, b, c, w1, w2, width)
	local ab, ac, bc = b - a, c - a, c - b
	local abd, acd, bcd = ab:Dot(ab), ac:Dot(ac), bc:Dot(bc)
	if bcd >= abd and bcd >= acd then

	elseif abd >= acd then
		c, a = a, c
	else
		a, b = b, a
	end
	ab, ac, bc = b - a, c - a, c - b
	local right = ac:Cross(ab).Unit
	local up = bc:Cross(right).Unit
	local back = bc.Unit
	local height = math.abs(ab:Dot(up))
	w1.Size = V3(width, height, math.abs(ab:Dot(back)))
	w1.CFrame = CFrame.fromMatrix((a + b) / 2, right, up, back)
	w2.Size = V3(width, height, math.abs(ac:Dot(back)))
	w2.CFrame = CFrame.fromMatrix((a + c) / 2, -right, up, -back)
end

local function foldGap(pre, post, ax, half, dir)
	local bestZ, bestA, bestB
	for _, sgn in ipairs({ 1, -1 }) do
		local off = (ax == "y") and CF(0, half * sgn, 0) or CF(half * sgn, 0, 0)
		local bp = (post * off).Position
		local lz = pre:PointToObjectSpace(bp).Z * dir
		if not bestZ or lz > bestZ then
			bestZ, bestA, bestB = lz, (pre * off).Position, bp
		end
	end
	return bestZ, bestA, bestB
end

local wedgeShown = false
for _, w in ipairs(waistWedges) do w.part.Transparency = 1 end

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
local filterChar, filterSet = nil, false
local function useFilter(char)
	if filterSet and filterChar == char then return end
	filterSet, filterChar = true, char
	rayParams.FilterDescendantsInstances = char and { char, model } or { model }
end

local function startJump(y1, height, dur, crouchDur)
	jump = { phase = "crouch", t = 0, y0 = pos.Y, y1 = y1, h = height, dur = dur, crouchDur = crouchDur }
end

local IA = { carryK = 0, poseHeld = false, pinned = false, hunger = 0 }
local hitbox = Instance.new("Part")
hitbox.Name = "Hitbox"
hitbox.Size = V3(2.6, 2.4, 3.6)
hitbox.CFrame = CF(0, -500, 0)
hitbox.Transparency = 1
hitbox.Anchored = true
hitbox.CanCollide = false
hitbox.CanQuery = true
hitbox.CanTouch = false
hitbox.CastShadow = false
hitbox.Massless = true
hitbox.Parent = model
IA.hitbox = hitbox

do
	local TweenService = TweenService
	local Debris = game:GetService("Debris")
	local V2 = Vector2.new
	local ID = CFrame.new()
	local FONT = Enum.Font.FredokaOne

	local hunger = env.__CatPetHunger or SAVED.hunger or CONFIG.HungerStart
	local saveT = 0
	local titleLabel = nil
	local act = nil
	local carryMode = nil
	local lastChar = nil
	local fish = nil
	local meal = nil
	local lockInfo = nil
	local menu = nil
	local releaseGui = nil
	local headBtnT = 0
	local hungerMeowT = 6
	local heartT = 0
	local bumpT = 0
	local happyT = 0
	local conns = {}

	local C = {
		cream = Color3.fromRGB(255, 244, 224),
		creamEdge = Color3.fromRGB(214, 168, 118),
		orange = Color3.fromRGB(240, 150, 60),
		orangeDark = Color3.fromRGB(184, 98, 30),
		brown = Color3.fromRGB(98, 58, 32),
		pink = Color3.fromRGB(255, 165, 190),
		pinkDark = Color3.fromRGB(204, 100, 132),
		teal = Color3.fromRGB(92, 200, 206),
		tealDark = Color3.fromRGB(48, 140, 152),
		red = Color3.fromRGB(240, 100, 92),
		redDark = Color3.fromRGB(176, 56, 52),
		gray = Color3.fromRGB(190, 180, 168),
		grayDark = Color3.fromRGB(148, 138, 126),
		track = Color3.fromRGB(122, 80, 52),
		trackEdge = Color3.fromRGB(78, 46, 28),
		whisker = Color3.fromRGB(255, 238, 205),
	}

	local function mk(class, props, parent)
		local o = Instance.new(class)
		for k, v in pairs(props) do o[k] = v end
		if parent then o.Parent = parent end
		return o
	end
	local function corner(o, r) return mk("UICorner", { CornerRadius = UDim.new(0, r) }, o) end

	local PA = { char = nil, rig = nil, retryAt = 0, cur = nil, offs = {}, handOut = nil, w = 0, dirty = false }

	local function isJoint(d)
		return d:IsA("Motor6D") or d:IsA("AnimationConstraint")
	end

	local BODY_PART1 = {
		Root = "LowerTorso", Waist = "UpperTorso", Neck = "Head",
		RH = "RightUpperLeg", RK = "RightLowerLeg", RA = "RightFoot", LH = "LeftUpperLeg", LK = "LeftLowerLeg", LA = "LeftFoot",
		RW = "RightHand", LW = "LeftHand",
	}

	local function armSide(name)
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

	local function armJoints(motors)
		local J = { right = { extra = {} }, left = { extra = {} } }
		local names = { right = { "RightUpperArm", "Right Arm" }, left = { "LeftUpperArm", "Left Arm" } }
		for _, d in ipairs(motors) do
			for side, list in pairs(names) do
				if d.Part1.Name == list[1] or d.Part1.Name == list[2] then
					J[side].shoulder = J[side].shoulder or d
				end
			end
		end
		for _, d in ipairs(motors) do
			local side = armSide(d.Part1.Name) or armSide(d.Name)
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
		local Pw = p0n * sh.C0.Position
		local toT = tgt - Pw
		local dist = toT.Magnitude
		if dist < 0.05 then return end
		local dirT = toT / dist
		local uW, lW = dirT, nil
		if k.L2 then
			local L1, L2 = k.L1, k.L2
			local d = math.min(dist, (L1 + L2) * 0.999)
			local a = (L1 * L1 - L2 * L2 + d * d) / (2 * d)
			local h = math.sqrt(math.max(L1 * L1 - a * a, 0))
			local pole = bodyRight * (0.45 * sgn * (PA.poleOut or 1)) - bodyUp + bodyBack * 0.2
			pole = pole - dirT * pole:Dot(dirT)
			pole = pole.Magnitude > 1e-3 and pole.Unit or -bodyUp
			local E = Pw + dirT * a + pole * h
			uW = (E - Pw).Unit
			local lv = (Pw + dirT * d) - E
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

	local function buildRig(char)
		local hum = char:FindFirstChildOfClass("Humanoid")
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if not (hum and hrp) then return nil, "Humanoid/HumanoidRootPart ainda não existem" end
		local joints = {}
		for _, d in ipairs(char:GetDescendants()) do
			if isJoint(d) and d.Part0 and d.Part1 then joints[#joints + 1] = d end
		end
		if #joints == 0 then return nil, "nenhuma junta (Motor6D/AnimationConstraint) com Part0/Part1" end
		local rc, lc
		local arms = armJoints(joints)
		rc, lc = armChain(arms.right), armChain(arms.left)
		if not (rc and lc) then
			local dbg = {}
			for _, d in ipairs(joints) do dbg[#dbg + 1] = d.ClassName:sub(1, 1) .. ":" .. d.Part1.Name end
			return nil, "juntas dos braços não encontradas - rig: " .. table.concat(dbg, ", ")
		end
		local body = {}
		for key, p1 in pairs(BODY_PART1) do
			for _, d in ipairs(joints) do
				if d.Part1.Name == p1 then body[key] = d break end
			end
		end

		if not (body.Root and body.Waist) then body = {} end
		return { hrp = hrp, body = body, chain = { right = rc, left = lc } }
	end

	local function rigValid(rig)
		return rig.hrp.Parent ~= nil and rig.chain.right.sh.Parent ~= nil and rig.chain.left.sh.Parent ~= nil
	end

	local function releaseJoints()
		local rig = PA.rig
		if rig and PA.dirty then
			for _, j in pairs(rig.body) do
				if j.Parent then j.Transform = CFrame.new() end
			end
			for _, k in pairs(rig.chain) do
				if k.sh.Parent then k.sh.Transform = CFrame.new() end
				if k.elbow and k.elbow.Parent then k.elbow.Transform = CFrame.new() end
			end
		end
		PA.dirty = false
	end

	function PA.restore()
		releaseJoints()
		PA.poleOut = 1
		PA.offs, PA.cur, PA.handOut, PA.w = {}, nil, nil, 0
	end

	local function refreshMotors(char)
		if PA.char == char then
			if PA.rig then
				if rigValid(PA.rig) then return end
			elseif os.clock() < PA.retryAt then
				return
			end
		end
		PA.restore()
		PA.char = char
		PA.retryAt = os.clock() + 0.5
		local rig, why = buildRig(char)
		PA.rig = rig
		if not rig and why ~= PA.lastWhy then
			PA.lastWhy = why
			warn("[CatPet] animações do boneco desligadas: " .. why)
		end
	end

	local AN = { LEG = 1.15 }

	AN.ease = {
		soft = function(x) return x * x * x * (x * (6 * x - 15) + 10) end,
		smooth = function(x) return x * x * (3 - 2 * x) end,
		out = function(x) local u = 1 - x return 1 - u * u * u end,
		inn = function(x) return x * x * x end,
		back = function(x) local u = x - 1 return 1 + 2.1 * u * u * u + 1.1 * u * u end,
		lin = function(x) return x end,
	}

	function AN.leg(theta, hipH)
		local L = AN.LEG
		local s = -math.acos(clamp(hipH / L - math.cos(theta), -1, 1))
		return theta, s - theta, -s, L * (math.sin(theta) + math.sin(s))
	end

	function AN.stance(a, sp, fwd, side, ry, rz)
		sp = sp or 0
		local L = AN.LEG
		local hipH = 2 * L * math.cos(0.8 * a)
		local front = math.abs(sp) * a
		local thF, thB = 0.8 * a + 0.25 * front, 0.8 * a - 0.45 * front
		local thR, thL = thF, thB
		if sp < 0 then thR, thL = thB, thF end
		local rh, rk, ra, rx = AN.leg(thR, hipH)
		local lh, lk, la, lx = AN.leg(thL, hipH)
		return {
			Root = CF(side or 0, hipH - 2 * L, (rx + lx) * 0.5 - (fwd or 0)) * ANG(0, ry or 0, rz or 0),
			RH = ANG(rh, 0, 0), RK = ANG(rk, 0, 0), RA = ANG(ra, 0, 0),
			LH = ANG(lh, 0, 0), LK = ANG(lk, 0, 0), LA = ANG(la, 0, 0),
		}
	end

	function AN.torso(p, y, r) return { Waist = ANG(p or 0, y or 0, r or 0) } end
	function AN.wrists(x, z) return { RW = ANG(x or 0, 0, z or 0), LW = ANG(x or 0, 0, -(z or 0)) } end
	function AN.catAt(y) return V3(pos.X, pos.Y + y, pos.Z) end

	function AN.look(target, c, lk)
		if lk <= 0.001 then return end
		local w = target.Waist or ID
		local wx, wy = w:ToOrientation()
		local head = c.hrpPos + UP * (0.4 + 1.2 * math.cos(wx) + c.rootY) + c.look * (-1.2 * math.sin(wx) - c.rootZ)
		local d = c.cf:VectorToObjectSpace((c.cat + V3(0, 0.25, 0)) - head)
		if d.Magnitude < 0.1 then return end
		local yawA = math.atan2(-d.X, -d.Z)
		local elev = math.atan2(d.Y, math.sqrt(d.X * d.X + d.Z * d.Z))
		local twist = clamp(yawA, -0.8, 0.8) * 0.3 * lk
		target.Waist = w * ANG(0, twist, 0)
		local ny = clamp(yawA - wy - twist, -1.0, 1.0)
		local np = clamp(elev - wx, -0.9, 0.9)
		target.Neck = (target.Neck or ID) * ANG(np * lk, ny * lk, 0)
	end

	function AN.breath(amp, freeNeck)
		return function(t, tg)
			local br = math.sin(t * 2.1)
			tg.Waist = (tg.Waist or ID) * ANG(br * 0.025 * amp, math.sin(t * 0.7) * 0.01 * amp, math.sin(t * 1.05) * 0.012 * amp)
			if not freeNeck then tg.Neck = (tg.Neck or ID) * ANG(-br * 0.012 * amp, 0, 0) end
		end
	end

	function AN.petFx(amp, wob)
		local breath = AN.breath(1)
		return function(t, tg)
			breath(t, tg)
			local sw = math.sin(t * 0.95 * 2 * PI)
			tg.Waist = (tg.Waist or ID) * ANG(sw * 0.035 * amp, sw * 0.05 * amp, sw * 0.02 * amp)
			tg.Neck = (tg.Neck or ID) * ANG(0, 0, math.sin(t * 0.8) * 0.06)
			local w = math.sin(t * (wob or 9)) * 0.14
			tg.RW = (tg.RW or ID) * ANG(w - 0.1, 0, 0)
			tg.LW = (tg.LW or ID) * ANG(-0.1, 0, 0)
		end
	end

	function AN.finish(defs)
		for _, def in ipairs(defs) do
			local last = 0
			for _, k in ipairs(def.keys) do
				if k.lk == nil then k.lk = last else last = k.lk end
			end
		end
		return defs
	end

	local CS = { active = false }
	CS.def = {
		LegFL = { 70, 5 }, LegFR = { 70, 5 }, LegBL = { 60, 4.5 }, LegBR = { 60, 4.5 },
		rLegFL = { 55, 4 }, rLegFR = { 55, 4 }, rLegBL = { 50, 4 }, rLegBR = { 50, 4 },
		t1 = { 55, 3.6 }, t2 = { 45, 3.2 }, t3 = { 40, 2.8 },
		y1 = { 50, 3.6 }, y2 = { 42, 3.2 }, y3 = { 38, 2.8 },
		hd = { 60, 5 },
	}
	CS.defHead = {
		LegFL = { 34, 2.6 }, LegFR = { 34, 2.6 }, LegBL = { 30, 2.4 }, LegBR = { 30, 2.4 },
		rLegFL = { 28, 2.2 }, rLegFR = { 28, 2.2 }, rLegBL = { 26, 2.0 }, rLegBR = { 26, 2.0 },
		t1 = { 30, 2.2 }, t2 = { 26, 2.0 }, t3 = { 22, 1.8 },
		y1 = { 28, 2.0 }, y2 = { 24, 1.8 }, y3 = { 20, 1.6 },
		hd = { 40, 3.2 },
	}
	function CS.push()
		local sp = CS.sp
		for _, n in ipairs({ "LegFL", "LegFR", "LegBL", "LegBR" }) do
			st.cl[n] = sp[n].a
			st.clr[n] = sp["r" .. n].a
		end
		for i = 1, 3 do
			st.ct[i] = sp["t" .. i].a
			st.cty[i] = sp["y" .. i].a
		end
		st.chd = sp.hd.a
		st.cpitch = (IA.carryStyle == "head" and 0 or CONFIG.CarryPitch) + CS.pitch
	end
	function CS.reset()
		CS.active = false
		CS.off, CS.vel, CS.lv, CS.acc = V3(), V3(), V3(), V3()
		CS.ph, CS.bob, CS.pitch, CS.roll, CS.sway = 0, 0, 0, 0, 0
		CS.fresh = true
		CS.sp = {}
		for k, d in pairs(CS.def) do CS.sp[k] = { a = 0, v = 0, K = d[1], C = d[2] } end
		CS.push()
	end
	function CS.drive(n, tgt, dt)
		local m = CS.sp[n]
		m.v += ((tgt - m.a) * m.K - m.v * m.C) * dt
		m.a = clamp(m.a + m.v * dt, -1.3, 1.3)
	end
	CS.reset()

	function CS.update(dt, hrp)
		if IA.carryK <= 0.001 then
			if CS.active then CS.reset() end
			return
		end
		dt = math.min(dt, 1 / 20)
		if dt <= 0 then return end
		CS.active = true
		local lv = hrp.CFrame:VectorToObjectSpace(hrp.AssemblyLinearVelocity)
		local raw = (lv - CS.lv) / dt
		CS.lv = lv
		CS.acc = CS.acc:Lerp(V3(clamp(raw.X, -120, 120), clamp(raw.Y, -120, 120), clamp(raw.Z, -120, 120)), math.min(1, dt * 12))
		local sp = V3(lv.X, 0, lv.Z).Magnitude
		local fr = math.min(1, sp / 10)

		local tgt = V3(clamp(-lv.X * 0.02, -0.18, 0.18), clamp(-lv.Y * 0.015, -0.2, 0.2), clamp(-lv.Z * 0.02, -0.2, 0.2))
		CS.vel += ((tgt - CS.off) * 140 - CS.vel * 13) * dt
		CS.off += CS.vel * dt
		CS.ph += dt * (5 + sp * 0.45)
		local w1, w2 = math.sin(CS.ph) * fr, math.sin(CS.ph * 2) * fr
		CS.bob = w2 * 0.03
		CS.sway = w1 * 0.07
		CS.pitch = clamp(CS.off.Z * 0.8, -0.25, 0.25)
		CS.roll = clamp(-CS.off.X * 1.2, -0.25, 0.25) + CS.sway * 0.5

		local headStyle = IA.carryStyle == "head"
		local defs = headStyle and CS.defHead or CS.def
		for name, m in pairs(CS.sp) do
			local d = defs[name]
			m.K, m.C = d[1], d[2]
		end
		if headStyle then
			if CS.fresh then
				CS.fresh = false
				local S0 = CS.sp
				local fr0, hr0, sp0 = CONFIG.HeadCarryFrontRest, CONFIG.HeadCarryHindRest, CONFIG.HeadCarrySplay
				S0.LegFL.a, S0.LegFR.a = fr0, fr0
				S0.LegBL.a, S0.LegBR.a = hr0, hr0
				S0.rLegFL.a, S0.rLegBL.a = -sp0, -sp0
				S0.rLegFR.a, S0.rLegBR.a = sp0, sp0
				S0.t1.a = CONFIG.HeadCarryTailRest
			end
			CS.driveHead(dt, hrp, lv, w2)
			CS.push()
			return
		end
		local fwd = -clamp(-lv.Z * 0.012 + -CS.acc.Z * 0.004, -0.55, 0.55)
		local side = -clamp(lv.X * 0.012 + CS.acc.X * 0.004, -0.5, 0.5)
		CS.drive("LegFL", fwd + w2 * 0.07, dt)
		CS.drive("LegFR", fwd - w2 * 0.07, dt)
		CS.drive("LegBL", fwd * 1.1 - w2 * 0.09, dt)
		CS.drive("LegBR", fwd * 1.1 + w2 * 0.09, dt)
		for _, n in ipairs({ "LegFL", "LegFR", "LegBL", "LegBR" }) do
			CS.drive("r" .. n, side + CS.sway * 0.8, dt)
		end
		local S = CS.sp
		CS.drive("t1", fwd * 0.9, dt)
		CS.drive("t2", S.t1.a * 0.55 + fwd * 0.4, dt)
		CS.drive("t3", S.t2.a * 0.55 + fwd * 0.3, dt)
		CS.drive("y1", side * 0.9 + CS.sway * 0.6, dt)
		CS.drive("y2", S.y1.a * 0.55 + side * 0.4, dt)
		CS.drive("y3", S.y2.a * 0.55 + side * 0.3, dt)
		CS.drive("hd", -clamp(CS.acc.Y * 0.002 + lv.Y * 0.01, -0.2, 0.2) + w2 * 0.04, dt)
		CS.push()
	end

	function CS.driveHead(dt, hrp, lv, w2)
		local S = CS.sp
		local acc = CS.acc
		local fwd = -clamp(-lv.Z * 0.02 - acc.Z * 0.007, -0.8, 0.8)
		local side = -clamp(lv.X * 0.02 + acc.X * 0.007, -0.6, 0.6)
		local lift = clamp(acc.Y * 0.004, -0.35, 0.35)
		local yl = clamp(hrp.AssemblyAngularVelocity.Y * 0.09, -0.4, 0.4)
		local splay = CONFIG.HeadCarrySplay - lift
		local fr, hr = CONFIG.HeadCarryFrontRest, CONFIG.HeadCarryHindRest
		CS.drive("LegFL", fr + fwd + w2 * 0.1, dt)
		CS.drive("LegFR", fr + fwd - w2 * 0.1, dt)
		CS.drive("LegBL", hr + fwd * 1.15 - w2 * 0.12, dt)
		CS.drive("LegBR", hr + fwd * 1.15 + w2 * 0.12, dt)
		CS.drive("rLegFL", -splay + side + CS.sway * 1.2 + yl, dt)
		CS.drive("rLegFR", splay + side + CS.sway * 1.2 + yl, dt)
		CS.drive("rLegBL", -splay + side + CS.sway * 1.2 - yl, dt)
		CS.drive("rLegBR", splay + side + CS.sway * 1.2 - yl, dt)
		CS.drive("t1", CONFIG.HeadCarryTailRest + fwd * 1.1, dt)
		CS.drive("t2", S.t1.a * 0.55 + fwd * 0.4, dt)
		CS.drive("t3", S.t2.a * 0.55 + fwd * 0.3, dt)
		CS.drive("y1", side + CS.sway * 0.8 + yl, dt)
		CS.drive("y2", S.y1.a * 0.55 + side * 0.4, dt)
		CS.drive("y3", S.y2.a * 0.55 + side * 0.3, dt)
		CS.drive("hd", -clamp(acc.Y * 0.002 + lv.Y * 0.01, -0.2, 0.2) - fwd * 0.3 + w2 * 0.04, dt)
	end

	function CS.headSpot(hrp)
		local cf = hrp.CFrame
		local ch = hrp.Parent
		local head = ch and ch:FindFirstChild("Head")
		if head and head:IsA("BasePart") then
			return head.Position + cf.UpVector * (head.Size.Y * 0.5), cf
		end
		return cf.Position + cf.UpVector * hrp.Size.Y, cf
	end

	function CS.cfHead(hrp)
		local top, cf = CS.headSpot(hrp)
		local o = CONFIG.HeadCarryOffset
		local rot = cf - cf.Position
		return CF(top) * rot
			* CF(o.X + CS.off.X * 0.6, o.Y + CS.bob * 0.5 + CS.off.Y * 0.5, o.Z + CS.off.Z * 0.6)
			* ANG(CS.pitch, 0, CS.roll) * ANG(0, CS.sway * 0.35, 0) * CF(0, -0.85, 0)
	end

	function CS.cf(hrp)
		if IA.carryStyle == "head" then return CS.cfHead(hrp) end
		local s = hrp.Size.Y / 2
		local e = PA.w * PA.w * (3 - 2 * PA.w)
		local ro = PA.offs.Root
		local wx = PA.offs.Waist and (PA.offs.Waist:ToOrientation()) or 0
		local base = hrp.CFrame
			* CF(0, (ro and ro.Position.Y or 0) * e, (ro and ro.Position.Z or 0) * e)
			* CF(0, -0.5 * s, 0) * ANG(wx * e, 0, 0) * CF(0, 0.5 * s, 0)
		local off = CONFIG.CarryOffset.Position * s + CS.off + V3(0, CS.bob, 0)
		return base * CF(off) * ANG(CS.pitch, 0, CS.roll) * ANG(CONFIG.CarryPitch, 0, 0)
			* ANG(0, CONFIG.CarryYaw + CS.sway * 0.5, 0) * CF(0, -0.85, 0)
	end

	local HT = {
		wide = function(c, sg) return c.cat + c.right * (1.05 * c.s * sg) + V3(0, 0.12, 0) end,
		scoopOpen = function(c, sg) return c.cat + c.right * (0.95 * c.s * sg) + c.look * (0.1 * c.s) + V3(0, -0.32, 0) end,
		scoop = function(c, sg) return c.cat + c.right * (0.5 * c.s * sg) + c.look * (0.05 * c.s) + V3(0, -0.5, 0) end,
		belly = function(c, sg) return c.cat + c.rot * V3(-0.2 * sg, -0.42, sg > 0 and -0.28 or 0) end,

		bellyWide = function(c, sg) return c.cat + c.right * (0.95 * sg) + V3(0, -0.2, 0) end,

		bellyGrip = function(c, sg) return c.cat + c.right * (0.6 * sg) + V3(0, -0.4, 0) end,

		beckon = function(c, sg)
			local a = c.t * 8
			return c.hrpPos + c.look * (1.0 + 0.2 * math.sin(a)) + c.right * 0.4 + UP * (0.8 + 0.2 * math.sin(a + 1.4))
		end,

		knee = function(c, sg)
			local th = sg > 0 and c.thR or c.thL
			local L = AN.LEG
			return c.hrpPos + UP * (-0.7 + c.rootY - L * math.cos(th) + 0.2) + c.look * (L * math.sin(th) - c.rootZ) + c.right * (0.5 * sg)
		end,

		stroke = function(c, sg)
			local ph = (c.t * 0.95 + (sg < 0 and 0.5 or 0)) % 1
			local u, lift
			if ph < 0.72 then
				u, lift = AN.ease.soft(ph / 0.72), 0
			else
				local x = (ph - 0.72) / 0.28
				u, lift = 1 - AN.ease.soft(x), math.sin(PI * x) * 0.3
			end
			return AN.catAt(1.36 + 0.1 * (1 - u) + lift) + c.fwd * (0.5 - 1.0 * u) + c.catRight * (0.12 * sg)
		end,

		headPat = function(c, sg)
			local a = c.t * 3.4 + (sg < 0 and 1.6 or 0)
			return AN.catAt(1.56 + math.sin(a * 2) * 0.025) + c.fwd * (0.9 + math.cos(a) * 0.1) + c.catRight * (0.06 * sg + math.sin(a) * 0.07)
		end,

		earRub = function(c, sg)
			local a = c.t * 8 + (sg < 0 and 1.2 or 0)
			return AN.catAt(1.5 + math.sin(a) * 0.04) + c.fwd * (0.8 + math.cos(a) * 0.05) + c.catRight * (0.26 * sg)
		end,

		cheek = function(c, sg)
			local a = c.t * 4.5 + (sg < 0 and 1.5 or 0)
			return AN.catAt(1.1 + math.sin(a) * 0.04) + c.fwd * (1.0 + math.cos(a) * 0.07) + c.catRight * (0.46 * sg)
		end,

		chinTickle = function(c, sg)
			local a = c.t * 9
			return AN.catAt(0.88 + math.sin(a) * 0.04) + c.fwd * (1.1 + math.cos(a) * 0.05) + c.catRight * (0.08 * sg)
		end,

		hip = function(c, sg)
			return c.hrpPos + c.right * (0.8 * sg) + UP * (-0.6 + c.rootY) - c.look * (0.15 + c.rootZ)
		end,

		fishCarry = function(c, sg)
			return c.hrpPos + c.right * (0.3 * sg) + c.look * (1.2 - c.rootZ) + UP * (0.3 + c.rootY + math.sin(c.t * 5) * 0.03)
		end,

		floorPlace = function(c, sg)
			return V3(c.hrpPos.X, c.floorY + 0.27, c.hrpPos.Z) + c.look * 1.5 + c.right * (0.25 + 0.1 * sg)
		end,

		pourHold = function(c, sg)
			return V3(c.hrpPos.X, c.floorY + 1.45, c.hrpPos.Z) + c.look * 1.05 + c.right * (0.3 + 0.1 * sg)
		end,

		floorBack = function(c, sg)
			return V3(c.hrpPos.X, c.floorY + 0.8, c.hrpPos.Z) + c.look * 0.95 + c.right * (0.5 * sg)
		end,
	}

	local function handCtx(hrp)
		local cf = hrp.CFrame
		local look = V3(cf.LookVector.X, 0, cf.LookVector.Z)
		look = look.Magnitude > 0.01 and look.Unit or V3(0, 0, -1)
		local free = V3(pos.X, pos.Y + 0.8, pos.Z)
		local carryCF = CS.cf(hrp)
		local center
		if IA.carryStyle == "head" then
			carryCF = IA.blendHead(CF(pos) * ANG(0, yaw, 0), hrp)
			center = (carryCF * CF(0, 0.85, 0)).Position
		else
			local carried = carryCF * V3(0, 0.85, 0)
			center = free:Lerp(carried, smooth(0, 1, IA.carryK)) + V3(0, math.sin(PI * IA.carryK) * 0.5, 0)
		end
		local fwd = V3(-math.sin(yaw), 0, -math.cos(yaw))
		local ro, rh, lh = PA.offs.Root, PA.offs.RH, PA.offs.LH
		useFilter(hrp.Parent)
		local fh = workspace:Raycast(cf.Position, V3(0, -14, 0), rayParams)
		return {
			floorY = fh and fh.Position.Y or (cf.Position.Y - 3),
			cat = center, rot = carryCF - carryCF.Position, right = cf.RightVector, look = look,
			fwd = fwd, catRight = fwd:Cross(UP),
			s = hrp.Size.Y / 2, t = os.clock(),
			cf = cf, hrpPos = cf.Position,
			rootY = ro and ro.Position.Y or 0, rootZ = ro and ro.Position.Z or 0,
			thR = rh and (rh:ToOrientation()) or 0, thL = lh and (lh:ToOrientation()) or 0,
		}
	end

	local function segAt(def, t)
		local keys = def.keys
		local last = keys[#keys]
		if t >= last.t then return last, last, 1 end
		local i = 1
		while keys[i + 1].t <= t do i += 1 end
		local a, b = keys[i], keys[i + 1]
		return a, b, AN.ease[b.ease or "soft"]((t - a.t) / (b.t - a.t))
	end

	local function poseAt(def, t, out)
		local keys = def.keys
		local last = keys[#keys]
		if t >= last.t then
			for k in pairs(def.set) do
				if last.pose[k] then
					out[k] = last.pose[k]
				elseif not def.hold then
					out[k] = ID
				end
			end
			return
		end
		local a, b, e = segAt(def, t)
		for k in pairs(def.set) do
			out[k] = (a.pose[k] or ID):Lerp(b.pose[k] or ID, e)
		end
	end

	local function handsAt(def, cur, bk, ctx)
		local a, b, e = segAt(def, cur.t)
		local ec = clamp(e, 0, 1)
		local out = {}
		for _, side in ipairs({ "right", "left" }) do
			local sgn = side == "right" and 1 or -1
			local ta, tb = a.hand and a.hand[side], b.hand and b.hand[side]
			local w, p = 0, nil
			if ta or tb then
				p = HT[ta or tb](ctx, sgn):Lerp(HT[tb or ta](ctx, sgn), e)
				w = lerp(ta and 1 or 0, tb and 1 or 0, ec)
			end
			local f = cur.fromHand and cur.fromHand[side]
			if f and bk < 1 then
				if p then
					p = f.pos:Lerp(p, bk)
					w = lerp(f.w, w, bk)
				else
					p, w = f.pos, f.w * (1 - bk)
				end
			end
			if p and w > 0.001 then out[side] = { w = clamp(w, 0, 1), pos = p } end
		end
		return out
	end

	function PA.play(def, onEvent)
		if not def.set then
			def.set = {}
			for _, key in ipairs(def.keys) do
				for name in pairs(key.pose) do def.set[name] = true end
			end
		end
		local from = {}
		for k, v in pairs(PA.offs) do from[k] = v end
		local fromHand = {}
		if PA.handOut then
			for s, h in pairs(PA.handOut) do fromHand[s] = h end
		end
		PA.cur = { def = def, t = 0, from = from, fromHand = fromHand, fired = {}, onEvent = onEvent, ended = false, blend = 0.3 }
	end

	function PA.step(dt, hrp)
		PA.poleOut = lerp(PA.poleOut or 1, IA.poseHeld and 2.0 or 1, math.min(1, dt * 6))
		local cur = PA.cur
		if cur then
			cur.t += dt
			local def = cur.def
			local target = {}
			poseAt(def, cur.t, target)
			local ctx = handCtx(hrp)
			if def.dyn then def.dyn(cur.t, target, ctx) end
			local ka, kb, ke = segAt(def, cur.t)
			AN.look(target, ctx, lerp(ka.lk, kb.lk, clamp(ke, 0, 1)))
			local bk = smooth(0, cur.blend, cur.t)
			local offs = {}
			if bk < 1 then
				for k, v in pairs(cur.from) do
					if not target[k] then offs[k] = v:Lerp(ID, bk) end
				end
			end
			for k, v in pairs(target) do
				offs[k] = (cur.from[k] or ID):Lerp(v, bk)
			end
			PA.offs = offs
			PA.handOut = handsAt(def, cur, bk, ctx)

			local fire = {}
			for _, key in ipairs(def.keys) do
				if key.ev and not cur.fired[key] and cur.t >= key.t then
					cur.fired[key] = true
					fire[#fire + 1] = key.ev
				end
			end
			for _, ev in ipairs(fire) do
				if cur.onEvent then cur.onEvent(ev) end
			end
			if PA.cur == cur and cur.t >= def.keys[#def.keys].t and not cur.ended then
				cur.ended = true
				if cur.onEvent then cur.onEvent("end") end
				if PA.cur == cur and not def.hold then
					PA.cur = nil
				end
			end
		end
		local want = PA.cur and 1 or 0
		PA.w = clamp(PA.w + clamp(want - PA.w, -dt * 3.5, dt * 4), 0, 1)
		if want == 0 and PA.w <= 0 then PA.offs, PA.handOut = {}, nil end
	end

	function PA.apply()
		local rig = PA.rig
		if not rig then return end
		if PA.w <= 0.001 then
			releaseJoints()
			return
		end
		if not rigValid(rig) then return end
		PA.dirty = true
		local e = PA.w * PA.w * (3 - 2 * PA.w)
		for key, j in pairs(rig.body) do
			local o = PA.offs[key]
			if o and j.Parent then
				if key == "Root" then
					local r = j.C0 - j.C0.Position
					o = CFrame.new(r:Inverse() * o.Position) * (o - o.Position)
				end
				j.Transform = j.Transform:Lerp(o, e)
			end
		end
		local hrpCF = rig.hrp.CFrame
		local bodyRight, bodyUp, bodyBack = hrpCF.RightVector, hrpCF.UpVector, -hrpCF.LookVector
		local hands = PA.handOut
		if hands then
			for side, h in pairs(hands) do
				local k = rig.chain[side]
				if k and k.sh.Parent then
					solveArm(k, k.sh.Part0.CFrame, h.pos, side == "right" and 1 or -1, bodyRight, bodyUp, bodyBack, e * h.w)
				end
			end
		end
	end

	conns[#conns + 1] = RunService.Stepped:Connect(function()
		local ok, err = pcall(PA.apply)
		if not ok and not PA.errWarned then
			PA.errWarned = true
			warn("[CatPet] erro ao aplicar animação do boneco: " .. tostring(err))
		end
	end)

	local function merge(...)
		local out = {}
		for _, t in ipairs({ ... }) do
			for k, v in pairs(t) do out[k] = v end
		end
		return out
	end
	local function K(t, pose, ev, hand, lk, ease) return { t = t, pose = pose or {}, ev = ev, hand = hand, lk = lk, ease = ease } end
	local function H(r, l) return { right = r, left = l } end

	local DROPS, FEEDS, PETS, HEADCALL, HEADUP, HEADDOWN
	do
		local stance, torso, wr = AN.stance, AN.torso, AN.wrists
		local HOLD = merge(torso(0.1), wr(-0.3))
		local LOWER = merge(stance(0.9, 0.5, 0.1), torso(-0.5), wr(-0.3))

		DROPS = AN.finish({
			{
				dyn = AN.breath(0.8),
				keys = {
					K(0, HOLD, nil, H("belly", "belly"), 0),
					K(0.55, LOWER, nil, H("belly", "belly"), 1),
					K(0.95, LOWER, "release", H("scoop", "scoop")),
					K(1.4, LOWER, nil, H("scoopOpen", "scoopOpen")),
					K(2.0, merge(stance(0.35, 0.3), torso(-0.2)), nil, nil, 0.8),
					K(2.5, {}, nil, nil, 0),
				},
			},
			{
				dyn = AN.breath(1),
				keys = {
					K(0, HOLD, nil, H("belly", "belly"), 0),
					K(0.3, merge(stance(0.45, 0.3), torso(-0.25), wr(-0.2)), "release", H("scoopOpen", "scoopOpen"), 1, "out"),
					K(0.6, merge(stance(0.3), torso(0.08, 0.15), wr(0.25)), nil, H("wide", "wide"), 1, "back"),
					K(1.1, merge(stance(0.1), torso(0.02)), nil, nil, 0.6),
					K(1.6, {}, nil, nil, 0),
				},
			},
			{
				dyn = AN.petFx(0.8),
				keys = {
					K(0, HOLD, nil, H("belly", "belly"), 0),
					K(0.5, LOWER, nil, H("belly", "belly"), 1),
					K(0.95, LOWER, "release", H("scoop", "scoop")),
					K(1.4, merge(stance(0.9, 0.5, 0.1), torso(-0.46)), nil, H("stroke", "knee")),
					K(3.0, merge(stance(0.9, 0.5, 0.1), torso(-0.46)), nil, H("stroke", "knee")),
					K(3.6, {}, nil, nil, 0),
				},
			},
		})

		local FLOOR = merge(stance(1.25, -0.6, 0.12), torso(-0.8))
		local REACH = merge(stance(0.12), torso(0.04, -0.25))
		local function one(def) return AN.finish({ def })[1] end
		FEEDS = {
			A = one({
				hold = true,
				dyn = AN.breath(0.8),
				keys = {
					K(0, nil, nil, nil, 0),
					K(0.4, REACH, nil, H("hip", nil), 0.25),
					K(0.85, REACH, "fishOut", H("hip", nil)),
					K(1.4, merge(stance(0.2), torso(0, -0.05)), "fishShow", H("fishCarry", nil), 0.8, "out"),
					K(2.0, merge(stance(0.3), torso(-0.1)), "fishLay", H("fishCarry", nil)),
					K(3.05, FLOOR, "fishDown", H("floorPlace", "knee")),
				},
			}),
			B = one({
				dyn = AN.breath(0.9),
				keys = {
					K(0, FLOOR, nil, H("floorPlace", "knee"), 0.8),
					K(0.35, FLOOR, "fishRelease", H("floorPlace", "knee")),
					K(0.8, merge(stance(0.6, -0.3), torso(-0.3)), nil, H("floorBack", "knee"), 0.7),
					K(1.15, merge(stance(0.25), torso(-0.1)), "free", nil, 0.4),
					K(1.65, {}, nil, nil, 0),
				},
			}),
		}

		-- C: jogada suave no chão (croquete / camarão)
		FEEDS.C = one({
			hold = true,
			dyn = AN.breath(0.9),
			keys = {
				K(0, nil, nil, nil, 0),
				K(0.3, merge(stance(0.15), torso(0.08, -0.2)), nil, H("hip", nil), 0.2),
				K(0.7, merge(stance(0.1), torso(0.15, -0.3)), "fishOut", H("hip", nil)),
				K(1.1, merge(stance(0.05), torso(0.25, -0.35), wr(0.4)), "fishShow", H("hip", nil), 0.6, "out"),
				K(1.55, merge(stance(0.3), torso(-0.05, 0.1), wr(-0.15)), "fishLay", H("hip", nil)),
				K(2.2, merge(stance(0.7, 0.3, 0.08), torso(-0.4)), nil, H("floorPlace", "knee"), 0.6),
				K(2.9, FLOOR, nil, H("floorPlace", "knee")),
			},
		})

		-- D: despejar da lata (atum)
		FEEDS.D = one({
			hold = true,
			dyn = AN.breath(0.75),
			keys = {
				K(0, nil, nil, nil, 0),
				K(0.35, merge(stance(0.3), torso(0.05, -0.15)), "fishOut", H("hip", nil), 0.3),
				K(0.9, merge(stance(0.5, 0.3, 0.06), torso(-0.2, -0.1)), "fishShow", H("fishCarry", nil), 0.7, "out"),
				K(1.5, merge(stance(0.85, 0.5, 0.1), torso(-0.55, -0.08)), "fishLay", H("floorPlace", "knee")),
				K(2.2, merge(stance(0.95, 0.4, 0.1), torso(-0.65)), "fishDown", H("floorPlace", "knee")),
				K(3.1, FLOOR, nil, H("floorPlace", "knee")),
			},
		})

		FEEDS.M = one({
			hold = true,
			dyn = AN.breath(0.8),
			keys = {
				K(0, nil, nil, nil, 0),
				K(0.35, merge(stance(0.15), torso(0.08, -0.2)), nil, H("hip", nil), 0.2),
				K(0.8, merge(stance(0.1), torso(0.15, -0.3)), "fishOut", H("hip", nil)),
				K(1.3, merge(stance(0.2), torso(0.02, -0.08), wr(-0.15)), "fishShow", H("fishCarry", nil), 0.8, "out"),
				K(1.9, merge(stance(0.7, 0.3, 0.08), torso(-0.35, -0.08)), "milkBowl", H("fishCarry", "floorPlace"), 0.9),
				K(2.6, merge(stance(0.95, 0.35, 0.1), torso(-0.5, -0.05), wr(-0.2)), nil, H("pourHold", "knee"), 0.9, "out"),
				K(2.9, merge(stance(0.95, 0.35, 0.1), torso(-0.55, -0.05), wr(0.6)), "milkPour", H("pourHold", "knee")),
				K(4.7, merge(stance(0.95, 0.35, 0.1), torso(-0.55, -0.05), wr(0.6)), "milkPourEnd", H("pourHold", "knee")),
				K(5.2, merge(stance(0.95, 0.35, 0.1), torso(-0.5, -0.05), wr(-0.2)), nil, H("pourHold", "knee")),
				K(5.6, merge(stance(0.95, 0.35, 0.1), torso(-0.5, -0.05), wr(-0.2)), "milkStash", H("pourHold", "knee")),
				K(6.3, merge(stance(0.95, 0.4, 0.1), torso(-0.6)), nil, H("floorPlace", "knee"), 0.6),
			},
		})

		local PET_BODY = merge(stance(0.85, 0.5, 0.08), torso(-0.42))
		local PET_LOW = merge(stance(0.95, 0, 0.1), torso(-0.5))
		local PET_DEEP = merge(stance(1.0, -0.6, 0.12), torso(-0.52, -0.05))
		local PET_SIDE = merge(stance(0.85, -0.5, 0.1), torso(-0.4, 0.05))
		local PET_UP = merge(stance(0.4, 0.2), torso(-0.15))
		local PET_REACH = merge(stance(0.25), torso(0.04))
		PETS = AN.finish({
			{
				dyn = AN.petFx(1, 8),
				keys = {
					K(0, nil, nil, nil, 0),
					K(0.35, PET_REACH, nil, nil, 0.5),
					K(0.9, PET_BODY, "petStart", H("headPat", "knee"), 1, "out"),
					K(2.1, PET_BODY, "petEar", H("earRub", "knee")),
					K(3.3, PET_BODY, "petBack", H("stroke", "stroke")),
					K(4.7, PET_LOW, "petChin", H("chinTickle", "knee")),
					K(5.8, PET_LOW, "petEnd", H("chinTickle", "knee")),
					K(6.2, PET_BODY, "petBump", H("headPat", nil)),
					K(6.8, PET_UP, nil, nil, 0.6),
					K(7.3, {}, nil, nil, 0),
				},
			},
			{
				dyn = AN.petFx(0.8, 10),
				keys = {
					K(0, nil, nil, nil, 0),
					K(0.35, PET_REACH, nil, nil, 0.5),
					K(0.9, PET_SIDE, "petStart", H("headPat", "knee"), 1, "out"),
					K(1.9, PET_SIDE, "petEar", H("earRub", "earRub")),
					K(3.3, PET_LOW, "petCheek", H("cheek", "cheek")),
					K(4.6, PET_LOW, "petBack", H("stroke", "knee")),
					K(5.7, PET_BODY, "petEnd", H("stroke", "knee")),
					K(6.1, PET_BODY, "petBump", H("headPat", nil)),
					K(6.7, PET_UP, nil, nil, 0.6),
					K(7.2, {}, nil, nil, 0),
				},
			},
			{
				dyn = AN.petFx(1.1, 7),
				keys = {
					K(0, nil, nil, nil, 0),
					K(0.4, PET_REACH, nil, nil, 0.5),
					K(0.95, PET_BODY, "petStart", H("headPat", "knee"), 1, "out"),
					K(1.7, PET_BODY, "petBack", H("stroke", "stroke")),
					K(4.4, PET_BODY, nil, H("stroke", "stroke")),
					K(5.0, PET_LOW, "petHead", H("headPat", "knee")),
					K(6.0, PET_LOW, "petEnd", H("headPat", "knee")),
					K(6.4, PET_BODY, "petBump", H("headPat", nil)),
					K(7.0, PET_UP, nil, nil, 0.6),
					K(7.5, {}, nil, nil, 0),
				},
			},
			{
				dyn = AN.petFx(0.6, 12),
				keys = {
					K(0, nil, nil, nil, 0),
					K(0.35, PET_REACH, nil, nil, 0.5),
					K(0.9, PET_DEEP, "petStart", H("chinTickle", "knee"), 1, "out"),
					K(1.0, PET_DEEP, "petChin", H("chinTickle", "knee")),
					K(2.9, PET_DEEP, "petCheek", H("cheek", "cheek")),
					K(4.4, PET_LOW, "petHead", H("headPat", "knee")),
					K(5.6, PET_LOW, "petEnd", H("headPat", "knee")),
					K(6.0, PET_BODY, "petBump", H("headPat", nil)),
					K(6.6, PET_UP, nil, nil, 0.6),
					K(7.1, {}, nil, nil, 0),
				},
			},
		})

		local CALLP = merge(stance(0.08), torso(0.02), wr(0.2))
		local STAND = merge(stance(0.1), torso(0.1), wr(0.3))
		local GRAB = merge(stance(1.1, -0.2, 0.35), torso(-0.72), wr(-0.25))

		HEADCALL = one({
			hold = true,
			dyn = AN.breath(0.8),
			keys = {
				K(0, nil, nil, nil, 0),
				K(0.35, CALLP, nil, H("beckon", nil), 1, "out"),
				K(1.1, CALLP, "callDone", H("beckon", nil), 1),
			},
		})

		HEADUP = one({
			dyn = AN.breath(0.9),
			keys = {
				K(0, CALLP, nil, H("beckon", nil), 1),
				K(0.7, merge(stance(0.95, 0.2, 0.2), torso(-0.55)), nil, H("bellyWide", "bellyWide"), 1, "smooth"),
				K(1.05, GRAB, "grab", H("bellyGrip", "bellyGrip"), 0.8),
				K(1.3, GRAB, "lift", H("bellyGrip", "bellyGrip"), 0.5),
				K(1.9, merge(stance(0.5, 0.2, 0.1), torso(-0.25), wr(0.1)), nil, H("bellyGrip", "bellyGrip"), 0.4),
				K(2.5, STAND, nil, H("bellyGrip", "bellyGrip"), 0),
				K(2.9, STAND, "place", H("bellyGrip", "bellyGrip"), 0),
				K(3.4, merge(stance(0.1), torso(0.03)), nil, nil, 0.3),
				K(3.9, {}, nil, nil, 0),
			},
		})

		HEADDOWN = one({
			dyn = AN.breath(0.9),
			keys = {
				K(0, nil, nil, nil, 0),
				K(0.55, STAND, nil, H("bellyGrip", "bellyGrip"), 0, "out"),
				K(0.85, STAND, "gripDown", H("bellyGrip", "bellyGrip")),
				K(1.45, merge(stance(0.5, 0.2, 0.1), torso(-0.25), wr(0.1)), nil, H("bellyGrip", "bellyGrip"), 0.5),
				K(2.05, GRAB, nil, H("bellyGrip", "bellyGrip"), 0.8),
				K(2.4, GRAB, "release", H("bellyGrip", "bellyGrip")),
				K(2.85, merge(stance(0.9, 0.3, 0.1), torso(-0.5), wr(-0.2)), nil, H("bellyWide", "bellyWide"), 0.7),
				K(3.35, merge(stance(0.35, 0.3), torso(-0.2)), nil, nil, 0.6),
				K(3.9, {}, nil, nil, 0),
			},
		})
	end

	local function playAction(kind, defs, marks, handler)
		PA.play(defs[math.random(1, #defs)], handler)
	end

	local function lockMove(on)
		local ch = lp.Character
		local h = ch and ch:FindFirstChildOfClass("Humanoid")
		if on then
			if lockInfo or not h or not CONFIG.LockMoveDuringActions then return end
			lockInfo = { h = h, ws = h.WalkSpeed, jp = h.JumpPower, jh = h.JumpHeight, at = os.clock() }
			h.WalkSpeed = 0
			h.JumpPower = 0
			h.JumpHeight = 0
		elseif lockInfo then
			local li = lockInfo
			lockInfo = nil
			if li.h and li.h.Parent then
				if li.h.WalkSpeed == 0 then li.h.WalkSpeed = li.ws end
				if li.h.JumpPower == 0 then li.h.JumpPower = li.jp end
				if li.h.JumpHeight == 0 then li.h.JumpHeight = li.jh end
			end
		end
	end

	local GORE = {
		drops = {}, stains = {}, rip = nil, ended = false, gy = nil,
		tgt = { ext = { R = 0, L = 0 }, up = { R = 0, L = 0 }, head = 0, mouth = 0 },
		C = {
			red = Color3.fromRGB(176, 24, 34), dred = Color3.fromRGB(112, 10, 18), blood = Color3.fromRGB(128, 8, 16),
			bone = Color3.fromRGB(240, 236, 220), gut1 = Color3.fromRGB(222, 118, 140), gut2 = Color3.fromRGB(184, 78, 112),
		},
		mouthCol = Color3.fromRGB(70, 15, 25), mouthBlood = Color3.fromRGB(150, 10, 20),
	}
	GORE.sRip = newSound(CONFIG.RipSoundId, 1, false)
	GORE.sChew = newSound(CONFIG.ChewSoundId, 0.8, false)

	function GORE.play(snd)
		if not snd then return end
		snd.PlaybackSpeed = 0.9 + math.random() * 0.3
		pcall(function() snd:Play() end)
	end

	function GORE.newPart(name, size, color)
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.Color = color
		p.Material = Enum.Material.SmoothPlastic
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.Massless = true
		local m = Instance.new("SpecialMesh")
		m.MeshType = Enum.MeshType.Sphere
		m.Parent = p
		p.Parent = model
		return p
	end

	function GORE.newSplat(pos, dia, color)
		local p = Instance.new("Part")
		p.Name = "BloodSplat"
		p.Shape = Enum.PartType.Cylinder
		p.Size = V3(0.02, dia, dia)
		p.Color = color
		p.Material = Enum.Material.SmoothPlastic
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.Massless = true
		p.CFrame = CF(pos) * ANG(0, 0, PI / 2)
		p.Parent = model
		return p
	end

	function GORE.entry(name, size, color, rel, grp, skel)
		return { part = GORE.newPart(name, size, color), base = size, rel = rel, grp = grp, name = name, skel = skel }
	end

	GORE.PIECES = (function()
		local R, D, B, G1, G2 = GORE.C.red, GORE.C.dred, GORE.C.bone, GORE.C.gut1, GORE.C.gut2
		return {
			{ id = "tail", at = 0.02, paw = "R", burst = 10, power = 3,
				parts = { "FishPeduncle", "FishTailUp", "FishTailDown", "FishTailMid" },
				stump = {
					{ "StumpTail", V3(0.12, 0.24, 0.16), R, CF(-0.43, 0, 0) },
					{ "StumpTailShredA", V3(0.15, 0.05, 0.07), D, CF(-0.49, 0.07, 0.03) },
					{ "StumpTailShredB", V3(0.15, 0.05, 0.07), D, CF(-0.49, -0.07, -0.03) },
					{ "StumpTailBone", V3(0.2, 0.04, 0.04), B, CF(-0.54, 0, 0), true },
				},
				torn = {
					{ "TornTail", V3(0.1, 0.2, 0.13), R, CF(-0.37, 0, 0) },
					{ "TornTailBone", V3(0.18, 0.035, 0.035), B, CF(-0.33, 0, 0) },
				} },
			{ id = "dorsal", at = 0.15, paw = "L", burst = 8, power = 2.6,
				parts = { "FishDorsal" },
				stump = {
					{ "StumpDorsal", V3(0.3, 0.06, 0.1), R, CF(-0.08, 0.222, 0) },
					{ "StumpDorsalB", V3(0.16, 0.05, 0.06), D, CF(0.02, 0.22, 0.02) },
				},
				torn = { { "TornDorsal", V3(0.26, 0.05, 0.07), R, CF(-0.08, 0.2, 0) } } },
			{ id = "fins", at = 0.28, paw = "R", burst = 10, power = 2.8,
				parts = { "FishPect1", "FishPect-1", "FishVentral" },
				stump = {
					{ "StumpPectA", V3(0.12, 0.08, 0.05), R, CF(0.1, -0.11, 0.15) },
					{ "StumpPectB", V3(0.12, 0.08, 0.05), R, CF(0.1, -0.11, -0.15) },
					{ "StumpVentral", V3(0.14, 0.06, 0.07), R, CF(-0.12, -0.225, 0) },
				},
				torn = { { "TornFin", V3(0.1, 0.06, 0.1), R, CF(0, -0.11, 0) } } },
			{ id = "face", at = 0.41, paw = "L", burst = 14, power = 3.2,
				parts = { "FishEye1", "FishEye-1", "FishPupil1", "FishPupil-1", "FishMouth", "FishGill" },
				stump = {
					{ "SocketA", V3(0.14, 0.14, 0.06), D, CF(0.3, 0.06, 0.125) },
					{ "SocketB", V3(0.14, 0.14, 0.06), D, CF(0.3, 0.06, -0.125) },
					{ "MouthTorn", V3(0.1, 0.12, 0.2), R, CF(0.44, -0.04, 0) },
					{ "GillCut", V3(0.07, 0.26, 0.318), D, CF(0.19, -0.01, 0) },
				},
				torn = { { "TornFace", V3(0.08, 0.2, 0.2), R, CF(0.36, 0, 0) } } },
			{ id = "backSkin", at = 0.54, paw = "R", burst = 14, power = 3.4,
				parts = { "FishBack", "FishStripe1", "FishStripe2", "FishStripe3" },
				stump = {
					{ "FleshBack", V3(0.8, 0.24, 0.318), R, CF(-0.03, 0.1, 0) },
					{ "FleshLineA", V3(0.035, 0.2, 0.33), D, CF(-0.2, 0.1, 0) },
					{ "FleshLineB", V3(0.035, 0.2, 0.33), D, CF(-0.08, 0.1, 0) },
					{ "FleshLineC", V3(0.035, 0.2, 0.33), D, CF(0.04, 0.1, 0) },
					{ "FleshLineD", V3(0.035, 0.2, 0.33), D, CF(0.16, 0.1, 0) },
				} },
			{ id = "bellySkin", at = 0.67, paw = "L", burst = 18, power = 3.4,
				parts = { "FishBelly" },
				stump = {
					{ "FleshBelly", V3(0.82, 0.26, 0.312), R, CF(0.02, -0.1, 0) },
					{ "FleshLineE", V3(0.035, 0.22, 0.324), D, CF(-0.18, -0.1, 0) },
					{ "FleshLineF", V3(0.035, 0.22, 0.324), D, CF(-0.06, -0.1, 0) },
					{ "FleshLineG", V3(0.035, 0.22, 0.324), D, CF(0.06, -0.1, 0) },
					{ "Gut1", V3(0.22, 0.12, 0.14), G1, CF(-0.04, -0.255, 0) },
					{ "Gut2", V3(0.17, 0.1, 0.12), G2, CF(0.1, -0.28, 0.04) },
					{ "Gut3", V3(0.15, 0.09, 0.1), G1, CF(-0.2, -0.265, -0.03) },
					{ "Gut4", V3(0.3, 0.05, 0.05), G2, CF(0, -0.34, 0) },
					{ "Gut5", V3(0.12, 0.08, 0.09), G2, CF(0.2, -0.26, -0.04) },
				} },
			{ id = "fillet", at = 0.80, paw = "R", burst = 24, power = 4.2, all = true },
		}
	end)()

	function GORE.drop(pos, vel, size, color, bit)
		if not bit and not CONFIG.GoreBlood then return end
		if #GORE.drops >= 70 then return end
		local p = GORE.newPart(bit and "MeatBit" or "BloodDrop", V3(size, size, size), color)
		p.CFrame = CF(pos)
		GORE.drops[#GORE.drops + 1] = { part = p, pos = pos, vel = vel, size = size, color = color, bit = bit, life = 2.5 }
	end

	function GORE.burst(pos, n, power)
		for _ = 1, n do
			local a = math.random() * 2 * PI
			local sp = power * (0.3 + math.random())
			local vel = V3(math.cos(a) * sp, 1.5 + math.random() * 3, math.sin(a) * sp)
			if math.random() < 0.28 then
				GORE.drop(pos, vel, 0.07 + math.random() * 0.07, (math.random() < 0.5) and GORE.C.red or GORE.C.gut1, true)
			else
				GORE.drop(pos, vel, 0.05 + math.random() * 0.06, GORE.C.blood)
			end
		end
	end

	function GORE.land(d, gy)
		local list = GORE.stains
		if #list >= 48 then
			local old = table.remove(list, 1)
			old.part:Destroy()
		end
		local p
		if d.bit then
			p = GORE.newPart("MeatBitLanded", V3(d.size * 1.3, d.size * 0.7, d.size), d.color)
			p.CFrame = CF(d.pos.X, gy + d.size * 0.35, d.pos.Z) * ANG(0, math.random() * 6.28, 0)
		else
			local dia = d.size * (2.2 + math.random() * 2.6)
			p = GORE.newSplat(V3(d.pos.X, gy + 0.024 + math.random() * 0.004, d.pos.Z), dia, GORE.C.blood)
		end
		list[#list + 1] = { part = p, fade = GORE.ended and 0 or nil }
	end

	function GORE.updateDrops(dt)
		local list = GORE.drops
		local i = 1
		while i <= #list do
			local d = list[i]
			d.vel = d.vel + V3(0, -46 * dt, 0)
			d.pos = d.pos + d.vel * dt
			d.life -= dt
			local gy = GORE.gy or d.pos.Y
			if d.pos.Y <= gy + d.size * 0.5 + 0.02 or d.life <= 0 then
				table.remove(list, i)
				d.part:Destroy()
				GORE.land(d, gy)
			else
				d.part.CFrame = CF(d.pos)
				i += 1
			end
		end
	end

	function GORE.updateStains(dt)
		local list = GORE.stains
		local i = 1
		while i <= #list do
			local s = list[i]
			if s.fade then
				s.fade += dt
				if s.fade >= 7 then
					s.part:Destroy()
					table.remove(list, i)
					continue
				elseif s.fade > 5 then
					s.part.Transparency = (s.fade - 5) / 2
				end
			end
			i += 1
		end
	end

	function GORE.wipe()
		for _, d in ipairs(GORE.drops) do d.part:Destroy() end
		for _, s in ipairs(GORE.stains) do s.part:Destroy() end
		GORE.drops, GORE.stains = {}, {}
	end

	function GORE.finish()
		local r = GORE.rip
		if r then
			if r.chunk then
				for _, e in ipairs(r.chunk.parts) do e.part:Destroy() end
			end
			GORE.rip = nil
		end
		local f = fish
		if f and f.pool then
			GORE.stains[#GORE.stains + 1] = { part = f.pool.part }
			f.pool = nil
		end
		GORE.ended = true
		for _, s in ipairs(GORE.stains) do
			if not s.fade then s.fade = 0 end
		end
	end

	function GORE.pawTip(side)
		local leg = byName[side == "R" and "LegFR" or "LegFL"].part
		return (leg.CFrame * CF(0, -0.3, 0)).Position
	end

	function GORE.mouthPos()
		return (byName.Head.part.CFrame * CF(0, -0.2, -0.42)).Position
	end

	function GORE.grab(r)
		r.grabbed = true
		local f = fish
		local piece = r.piece
		if not f or not f.cf then return end
		local want = {}
		if piece.parts then
			for _, n in ipairs(piece.parts) do want[n] = true end
		end
		local take, keep = {}, {}
		for _, e in ipairs(f.parts) do
			if want[e.name] or (piece.all and not e.skel) then
				take[#take + 1] = e
			else
				keep[#keep + 1] = e
			end
		end
		if #take == 0 then return end
		for _, d in ipairs(piece.stump or {}) do
			keep[#keep + 1] = GORE.entry(d[1], d[2], d[3], d[4], nil, d[5])
		end
		for _, d in ipairs(piece.torn or {}) do
			take[#take + 1] = GORE.entry(d[1], d[2], d[3], d[4], nil, nil)
		end
		f.parts = keep
		local c0, tail = V3(0, 0, 0), false
		for _, e in ipairs(take) do
			c0 += e.rel.Position
			if e.grp == "tail" then tail = true end
		end
		c0 /= #take
		local s = f.s or 1
		r.chunk = { parts = take, c0 = c0, tail = tail }
		r.pos = (f.cf * CF(c0 * s)).Position
		r.rot = f.cf - f.cf.Position
		r.s0 = s
		f.shake, f.twitch = 1, 1
		if CONFIG.GoreBlood then st.blood = math.min(1, st.blood + 0.16) end
		GORE.burst(r.pos, piece.burst or 10, piece.power or 3)
		GORE.play(GORE.sRip)
		if CONFIG.GoreBlood and f.gx and not f.pool then
			f.pool = { part = GORE.newSplat(V3(f.gx, f.gy + 0.022, f.gz), 0.4, GORE.C.blood), d = 0.4 }
		end
		f.poolT = 0.55 + 0.16 * f.ripIdx
	end

	function GORE.moveChunk(r, dt, now)
		local c, t = r.chunk, r.t
		local a = smooth(0.28, 0.42, t)
		local b = smooth(0.62, 0.92, t)
		local pos = r.pos:Lerp(GORE.pawTip(r.paw), a):Lerp(GORE.mouthPos(), b)
		local sp = smooth(0.28, 0.95, t)
		local rot = r.rot * ANG(sp * 1.4, sp * 0.9, sp * 0.6 + math.sin(now * 33) * 0.06 * (1 - b))
		local k = r.s0 * lerp(1, 0.55, smooth(0.28, 0.9, t)) * (1 - smooth(0.95, 1.42, t))
		local wag = c.tail and math.sin(t * 30) * 0.6 * (1 - b) or 0
		local base = CF(pos) * rot
		for _, e in ipairs(c.parts) do
			local rr = e.rel
			if e.grp == "tail" then rr = CF(-0.44, 0, 0) * ANG(0, wag, 0) * CF(0.44, 0, 0) * rr end
			local o = rr.Position - c.c0
			e.part.CFrame = base * CF(o.X * k, o.Y * k, o.Z * k) * (rr - rr.Position)
			if e.lastK == nil or math.abs(k - e.lastK) > 0.002 then
				e.lastK = k
				e.part.Size = e.base * math.max(k, 0.01)
			end
		end
		r.dripT -= dt
		if r.dripT <= 0 and t < 1.45 then
			r.dripT = 0.07 + math.random() * 0.06
			GORE.drop(pos, V3((math.random() - 0.5) * 1.4, math.random() * 0.8, (math.random() - 0.5) * 1.4), 0.05 + math.random() * 0.04, GORE.C.blood)
		end
	end

	function GORE.endRip(r)
		if r.chunk then
			for _, e in ipairs(r.chunk.parts) do e.part:Destroy() end
		end
		GORE.rip = nil
	end

	function GORE.step(dt, now)
		local T = GORE.tgt
		T.ext.R, T.ext.L, T.up.R, T.up.L, T.head, T.mouth = 0, 0, 0, 0, 0, 0
		local f = fish
		if f and f.gy then GORE.gy = f.gy end
		GORE.updateDrops(dt)
		GORE.updateStains(dt)
		if not f or f.noGore or not (meal and meal.eating) then return end
		T.ext.R, T.ext.L = 0.55, 0.55
		if f.pool then
			local pl = f.pool
			pl.d += ((f.poolT or pl.d) - pl.d) * math.min(1, dt * 1.6)
			pl.part.Size = V3(0.02, pl.d, pl.d * 0.84)
		end
		if not GORE.rip and f.ripIdx < #GORE.PIECES and f.eat >= GORE.PIECES[f.ripIdx + 1].at then
			f.ripIdx += 1
			local piece = GORE.PIECES[f.ripIdx]
			GORE.rip = { piece = piece, t = 0, paw = piece.paw, grabbed = false, dripT = 0 }
		end
		local r = GORE.rip
		if r then
			r.t += dt
			local t = r.t
			local e = smooth(0, 0.28, t) * (1 - smooth(0.62, 0.95, t))
			local u = smooth(0.28, 0.62, t) * (1 - smooth(0.62, 0.95, t))
			T.ext[r.paw] = lerp(0.55, 1, e)
			T.up[r.paw] = u
			T.head = u
			local chew = (t > 0.95 and t < 1.42) and (0.3 + 0.25 * math.sin(now * 19)) or 0
			T.mouth = math.min(1, smooth(0.7, 0.92, t) * (1 - smooth(0.95, 1.0, t)) * 0.9 + chew)
			if not r.grabbed and t >= 0.28 then GORE.grab(r) end
			if not r.chewed and t >= 0.95 then
				r.chewed = true
				GORE.play(GORE.sChew)
			end
			if r.chunk then GORE.moveChunk(r, dt, now) end
			if t >= 1.5 then GORE.endRip(r) end
		elseif f.ripIdx >= #GORE.PIECES and not f.done then

			f.skelT = (f.skelT or 0) + dt
			if not f.crunched then
				f.crunched = true
				GORE.play(GORE.sChew)
			end
			f.skelS = 1 - smooth(0.2, 1.15, f.skelT)
			f.shake = math.max(f.shake, 0.6)
			T.mouth = 0.3 + 0.25 * math.sin(now * 21)
			if f.skelT >= 1.3 then f.done = true end
		end
	end

	local function makeFish()
		local W = Color3.fromRGB
		local list = {}
		local function part(name, size, color, rel, grp, skel)
			list[#list + 1] = GORE.entry(name, size, color, rel, grp, skel)
		end
		local FIN, TAIL = W(84, 156, 226), W(60, 126, 206)

		part("FishBody", V3(0.95, 0.46, 0.3), W(98, 174, 234), CF())
		part("FishBack", V3(0.8, 0.24, 0.318), W(50, 104, 184), CF(-0.03, 0.1, 0))
		part("FishBelly", V3(0.82, 0.26, 0.312), W(228, 241, 250), CF(0.02, -0.1, 0))
		for i, x in ipairs({ -0.22, -0.1, 0.02 }) do
			part("FishStripe" .. i, V3(0.07, 0.4, 0.324), W(38, 82, 154), CF(x, 0.02, 0))
		end
		part("FishGill", V3(0.05, 0.28, 0.312), W(66, 130, 200), CF(0.19, -0.01, 0))

		part("FishPeduncle", V3(0.32, 0.2, 0.13), TAIL, CF(-0.5, 0, 0), "tail")
		part("FishTailUp", V3(0.42, 0.13, 0.03), TAIL, CF(-0.74, 0.1, 0) * ANG(0, 0, -0.6), "tail")
		part("FishTailDown", V3(0.42, 0.13, 0.03), TAIL, CF(-0.74, -0.1, 0) * ANG(0, 0, 0.6), "tail")
		part("FishTailMid", V3(0.32, 0.12, 0.03), TAIL, CF(-0.76, 0, 0), "tail")

		part("FishDorsal", V3(0.34, 0.17, 0.03), W(60, 120, 200), CF(-0.08, 0.29, 0) * ANG(0, 0, -0.35))
		part("FishVentral", V3(0.16, 0.12, 0.03), FIN, CF(-0.12, -0.25, 0) * ANG(0, 0, 0.35))
		for _, sg in ipairs({ 1, -1 }) do
			part("FishPect" .. sg, V3(0.2, 0.04, 0.12), FIN, CF(0.1, -0.11, 0.19 * sg) * ANG(0.5 * sg, 0, 0))

			part("FishEye" .. sg, V3(0.12, 0.12, 0.05), W(255, 255, 255), CF(0.3, 0.06, 0.125 * sg))
			part("FishPupil" .. sg, V3(0.07, 0.07, 0.04), W(10, 10, 14), CF(0.318, 0.06, 0.147 * sg))
		end

		part("FishMouth", V3(0.07, 0.05, 0.14), W(228, 110, 120), CF(0.45, -0.05, 0))

		local BONE = GORE.C.bone
		part("FishSpine", V3(0.9, 0.04, 0.04), BONE, CF(-0.02, 0, 0), nil, true)
		part("FishSkull", V3(0.18, 0.17, 0.15), BONE, CF(0.34, 0, 0), nil, true)
		local ribX = { -0.3, -0.2, -0.1, 0, 0.1, 0.2 }
		local ribLen = { 0.18, 0.24, 0.28, 0.28, 0.24, 0.18 }
		for i, x in ipairs(ribX) do
			part("FishRib" .. i, V3(0.028, ribLen[i], 0.028), BONE, CF(x, 0, 0), nil, true)
		end
		GORE.ended = false
		return {
			parts = list, mode = "hand", pop = 0, lay = 0, laying = false, t = 0, age = 0,
			flopT = 0, eat = 0, shake = 0, twitch = 0, s = 1,
			ripIdx = 0, skelS = 1, skelT = nil, done = false, crunched = false, pool = nil, poolT = 0.55,
		}
	end

	-- ── CAMARÃO ──────────────────────────────────────────────────────────
	local function makeShrimp()
		local W = Color3.fromRGB
		local list = {}
		local function part(name, size, color, rel)
			list[#list + 1] = GORE.entry(name, size, color, rel)
		end
		local SHELL  = W(255, 110, 60)
		local FLESH  = W(255, 200, 170)
		local TAIL   = W(230, 80,  40)
		local DARK   = W(190, 55,  25)

		-- corpo segmentado (5 anéis curvados)
		local segs = { {0,0,0}, {-0.1,0.04,0}, {-0.2,0.09,0}, {-0.28,0.14,0}, {-0.34,0.17,0} }
		local szs  = { 0.26, 0.23, 0.20, 0.17, 0.13 }
		for i, s in ipairs(segs) do
			part("ShrimpSeg"..i, V3(0.14, szs[i], szs[i]), SHELL, CF(s[1], s[2], s[3]))
		end
		-- cabeça + carapaça
		part("ShrimpHead",   V3(0.3, 0.28, 0.26), SHELL, CF(0.19, 0, 0))
		part("ShrimpRostrum",V3(0.22, 0.05, 0.05), DARK, CF(0.37, 0.09, 0))
		-- antenas
		for _, sg in ipairs({1,-1}) do
			part("ShrimpAnt"..sg, V3(0.38, 0.03, 0.03), DARK, CF(0.3, 0.07, 0.06*sg))
		end
		-- cauda em leque (3 pétalas)
		part("ShrimpTailMid", V3(0.18, 0.08, 0.18), TAIL, CF(-0.4, 0.2, 0) * ANG(0,0,0.6))
		for _, sg in ipairs({1,-1}) do
			part("ShrimpTailSide"..sg, V3(0.14, 0.06, 0.12), TAIL, CF(-0.4, 0.17, 0.11*sg) * ANG(0, 0.3*sg, 0.5))
		end
		-- pernas (3 pares visíveis)
		for i = 1, 3 do
			for _, sg in ipairs({1,-1}) do
				part("ShrimpLeg"..i.."_"..sg, V3(0.14, 0.03, 0.03), FLESH,
					CF(0.08 - i*0.06, -0.11, 0.1*sg) * ANG(0, 0, 0.5*sg))
			end
		end
		-- carne (interna, semitransparente — aparece ao comer)
		local flesh = GORE.newPart("ShrimpFlesh", V3(0.5, 0.18, 0.18), FLESH)
		flesh.CFrame = CF(0, 0, 0)
		flesh.Transparency = 1
		list[#list + 1] = { part = flesh, base = V3(0.5,0.18,0.18), name = "ShrimpFlesh", rel = CF() }

		GORE.ended = false
		return {
			parts = list, mode = "hand", pop = 0, lay = 0, laying = false, t = 0, age = 0,
			flopT = 0, eat = 0, shake = 0, twitch = 0, s = 1,
			ripIdx = 0, skelS = 1, skelT = nil, done = false, crunched = false, pool = nil, poolT = 0.4,
			kind = "shrimp",
		}
	end

	-- ── ATUM (LATA) ───────────────────────────────────────────────────────
	local function makeTuna()
		local W = Color3.fromRGB
		local list = {}
		local function part(name, size, color, rel)
			list[#list + 1] = GORE.entry(name, size, color, rel)
		end
		local CAN   = W(190, 190, 195)
		local LID   = W(210, 210, 215)
		local LABEL = W(220, 70,  50)
		local TUNA  = W(210, 160, 110)
		local DARK  = W(160, 100,  70)

		-- corpo da lata
		part("TunaCan",    V3(0.08, 0.5, 0.5), CAN,   CF())
		part("TunaLidF",   V3(0.03, 0.52, 0.52), LID,  CF(0.055, 0, 0))
		part("TunaLidB",   V3(0.03, 0.52, 0.52), LID,  CF(-0.055, 0, 0))
		-- faixa do rótulo
		part("TunaLabel",  V3(0.085, 0.36, 0.36), LABEL, CF(0, 0, 0))
		-- conteúdo (atum) — aparece em fatias
		for i, x in ipairs({0.0, 0.0}) do
			part("TunaFlake"..i, V3(0.07, 0.4+i*0.02, 0.4+i*0.02), i==0 and TUNA or DARK, CF(x, 0, 0))
		end
		-- aro de abertura
		part("TunaRing",   V3(0.015, 0.46, 0.46), W(230,230,235), CF(0.047, 0, 0))

		GORE.ended = false
		return {
			parts = list, mode = "hand", pop = 0, lay = 0, laying = false, t = 0, age = 0,
			flopT = 0, eat = 0, shake = 0, twitch = 0, s = 1,
			ripIdx = 0, skelS = 1, skelT = nil, done = false, crunched = false, pool = nil, poolT = 0.6,
			kind = "tuna",
		}
	end

	-- tabela de alimentos: { make, feedAnim, icon, meow, eatSeconds }
	local FOOD_TYPES = {
		{ make = makeFish,     anim = "A", icon = "🐟", meow = "curioso",  eat = 12 },
		{ make = makeShrimp,   anim = "C", icon = "🦐", meow = "carinho",  eat = 7  },
		{ make = makeTuna,     anim = "D", icon = "🥫", meow = "curioso",  eat = 10 },
		{ make = GORE.makeMilk, anim = "M", icon = "🥛", meow = "carinho",  eat = 10 },
	}
	local currentFoodType = nil  -- guardado por refeição

	local function destroyFish()
		GORE.finish()
		if not fish then return end
		for _, f in ipairs(fish.parts) do f.part:Destroy() end
		fish = nil
	end

	function GORE.updateMilk(dt, hrp, s)
		local f = fish
		local E = AN.ease
		local hcf = hrp.CFrame
		local hrot = hcf - hcf.Position
		local lk = V3(hcf.LookVector.X, 0, hcf.LookVector.Z)
		lk = lk.Magnitude > 0.01 and lk.Unit or V3(0, 0, -1)

		f.tiltK += ((f.pouring and 1 or 0) - f.tiltK) * math.min(1, dt * 3.2)
		local tilt = 1.95 * E.smooth(clamp(f.tiltK, 0, 1))
		if f.pouring then tilt += math.sin(f.age * 6.5) * 0.04 end
		if f.cartonGone then f.goneT = math.min(1, f.goneT + dt / 0.35) end
		local ks = math.max(0.01, s * (1 - E.smooth(f.goneT)))

		local ch = lp.Character
		local hand = ch and (ch:FindFirstChild("RightHand") or ch:FindFirstChild("Right Arm"))
		if hand then
			f.cf = CFrame.new(hand.Position) * hrot * ANG(-tilt, 0, math.sin(f.age * 5) * 0.04 * (1 - f.tiltK)) * CF(0, 0.15, -0.03)
		end

		if f.bowlOn then
			f.bowlPop = math.min(1, f.bowlPop + dt / 0.4)
			if not f.bowlShown then
				f.bowlShown = true
				for _, e in ipairs(f.parts) do
					if e.grp == "bowl" then e.part.Transparency = 0 end
				end
			end
		end
		local eatK = clamp(f.eat, 0, 1)
		if eatK >= 0.999 then
			f.endT += dt
			if f.endT > 0.75 then f.done = true end
		end
		local kb = math.max(0.01, E.back(f.bowlPop)) * (1 - E.smooth(clamp((f.endT - 0.1) / 0.6, 0, 1)))
		kb = math.max(0.01, kb)
		local bp = V3(f.bx, f.by, f.bz)
		local bcf = CFrame.lookAt(bp, bp + f.blk)

		local streamOn = f.pouring and tilt > 1.25
		if streamOn then f.level = math.min(1, f.level + dt / 1.25) end
		local lvl = f.level * (1 - 0.95 * eatK)
		local lapping = meal and meal.eating and eatK < 1
		local surf = 0.05 + lvl * 0.18

		for _, e in ipairs(f.parts) do
			local g, p, r = e.grp, e.part, e.rel
			if g == "carton" then
				if f.cf then
					local o = r.Position
					p.CFrame = f.cf * CF(o.X * ks, o.Y * ks, o.Z * ks) * (r - o)
					if e.lastK == nil or math.abs(ks - e.lastK) > 0.002 then
						e.lastK = ks
						p.Size = e.base * ks
					end
				end
			elseif g == "bowl" and f.bowlShown then
				local o = r.Position
				p.CFrame = bcf * CF(o.X * kb, o.Y * kb, o.Z * kb) * (r - o)
				if e.lastK == nil or math.abs(kb - e.lastK) > 0.002 then
					e.lastK = kb
					p.Size = e.base * kb
				end
			elseif g == "milk" and f.bowlShown then
				local wob = lapping and math.sin(f.age * 21) * 0.004 or 0
				p.Transparency = (lvl > 0.03) and 0 or 1
				p.CFrame = bcf * CF(0, (surf + wob) * kb, 0) * ANG(0, 0, PI / 2)
				local d = (0.45 + 0.09 * lvl) * kb
				p.Size = V3(0.02 * kb, d, d)
			end
		end

		local surfY = f.by + surf * kb
		local landed = V3(f.bx, surfY, f.bz)
		if streamOn and f.cf and f.bowlShown then
			local spout = (f.cf * CF(0, 0.262, -0.2)).Position
			landed = V3(lerp(spout.X, f.bx, 0.8), surfY, lerp(spout.Z, f.bz, 0.8))
			local len = (spout - landed).Magnitude
			if len > 0.05 then
				local w = math.max(0.004, 0.05 * (0.85 + 0.15 * math.sin(f.age * 38)) * E.smooth(clamp((tilt - 1.2) / 0.4, 0, 1)))
				f.stream.Size = V3(w, w, len)
				f.stream.CFrame = CFrame.lookAt(spout, landed) * CF(0, 0, -len / 2)
				f.stream.Transparency = 0.05
			else
				f.stream.Transparency = 1
			end
		else
			f.stream.Transparency = 1
		end

		if (streamOn or lapping) and f.bowlShown and kb > 0.5 and lvl > 0.04 then
			local ph = (f.age * (streamOn and 1.7 or 3.4)) % 1
			local c = streamOn and landed or (V3(f.bx, surfY, f.bz) + lk * 0.2)
			local d = (streamOn and 0.5 or 0.26) * ph + 0.04
			f.ripple.Size = V3(0.008, d, d)
			f.ripple.CFrame = CF(c.X, surfY + 0.012, c.Z) * ANG(0, 0, PI / 2)
			f.ripple.Transparency = 0.35 + 0.65 * ph
		else
			f.ripple.Transparency = 1
		end

		for i, sp in ipairs(f.splash) do
			if streamOn and f.bowlShown and kb > 0.5 then
				local ph = (f.age * 3.2 + i / 3) % 1
				local a = i * 2.1 + f.age * 1.3
				local rr = 0.04 + 0.11 * ph
				sp.CFrame = CF(landed.X + math.cos(a) * rr, landed.Y + 0.02 + 0.13 * math.sin(PI * ph), landed.Z + math.sin(a) * rr)
				local sz = 0.05 * (1 - 0.5 * ph)
				sp.Size = V3(sz, sz, sz)
				sp.Transparency = 0.1 + 0.6 * ph
			else
				sp.Transparency = 1
			end
		end
	end

	local function updateFish(dt, hrp)
		if not fish then return end
		fish.age += dt
		fish.pop = math.min(1, fish.pop + dt / 0.3)
		fish.shake = math.max(0, fish.shake - dt * 5)
		fish.twitch = math.max(0, fish.twitch - dt * 2.2)
		local s = math.max(0.1, AN.ease.back(fish.pop))
		fish.s = s
		if fish.kind == "milk" then
			GORE.updateMilk(dt, hrp, s)
			return
		end
		local wag, cf = 0, nil
		local mode = fish.mode
		if mode == "hand" then
			local ch = lp.Character
			local hand = ch and (ch:FindFirstChild("RightHand") or ch:FindFirstChild("Right Arm"))
			if fish.laying then fish.lay = math.min(1, fish.lay + dt / 1.0) end
			local lay = AN.ease.smooth(fish.lay)
			if hand then

				cf = CFrame.new(hand.Position) * (hrp.CFrame - hrp.CFrame.Position)
					* ANG(0, PI / 2 * (1 - lay), 0) * ANG(0, 0, 0.3 * (1 - lay)) * ANG(lay * PI / 2, 0, 0)
					* CF(0.3 * s, -0.04, 0)
			end
			wag = math.sin(fish.age * 17) * 0.5 * (1 - 0.5 * lay)
		elseif mode == "settle" or mode == "ground" then
			local ph = V3(fish.gx, fish.gy + 0.165 * s, fish.gz)
			local p, amp
			if mode == "settle" then
				fish.t += dt / 0.22
				local k = math.min(1, fish.t)
				p = fish.from.Position:Lerp(ph, AN.ease.out(k)) + UP * (math.sin(PI * k) * 0.12)
				amp = 1
				if k >= 1 then fish.mode, fish.flopT = "ground", 0 end
			else
				fish.flopT += dt
				p = ph
				amp = math.max(0, 1 - fish.flopT / 2.4)
				amp = amp * amp
			end
			if fish.kind then amp = 0 end
			local ft = fish.flopT
			local fl = math.sin(ft * 13)
			local tw = fish.twitch
			p += UP * (math.abs(fl) * 0.09 * amp)
			p += UP * (math.abs(math.sin(fish.age * 41)) * 0.06 * tw)
			p += fish.grot * V3(math.sin(fish.age * 70) * 0.025 * fish.shake, 0, 0)
			cf = CFrame.new(p) * fish.grot * ANG(fl * 0.4 * amp, 0, math.sin(ft * 9 + 1) * 0.25 * amp + math.sin(fish.age * 47) * 0.22 * tw)
			wag = math.sin(ft * 18) * 0.85 * amp + math.sin(fish.age * 2.2) * 0.04
		end
		if not cf then return end
		fish.cf = cf
		for _, f in ipairs(fish.parts) do
			local k = s * (fish.kind and (1 - 0.85 * clamp(fish.eat, 0, 1)) or 1) * (f.skel and fish.skelS or 1)
			local r = f.rel
			if f.grp == "tail" then r = CF(-0.44, 0, 0) * ANG(0, wag, 0) * CF(0.44, 0, 0) * r end
			local o = r.Position
			f.part.CFrame = cf * CF(o.X * k, o.Y * k, o.Z * k) * (r - o)
			if f.lastK == nil or math.abs(k - f.lastK) > 0.002 then
				f.lastK = k
				f.part.Size = f.base * math.max(k, 0.01)
			end
		end
	end

	local function heart()
		local head = byName.Head.part
		local bb = Instance.new("BillboardGui")
		bb.Size = UDim2.fromOffset(30, 30)
		bb.StudsOffset = V3((math.random() - 0.5) * 0.8, 1.2, 0)
		bb.AlwaysOnTop = false
		bb.Adornee = head
		bb.Parent = head
		local l = mk("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "💗", TextScaled = true }, bb)
		TweenService:Create(bb, TweenInfo.new(1.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { StudsOffset = bb.StudsOffset + V3(0, 2, 0) }):Play()
		TweenService:Create(l, TweenInfo.new(1.4), { TextTransparency = 1 }):Play()
		Debris:AddItem(bb, 1.5)
	end

	local hb = {}
	do
		local head = byName.Head.part
		hb.gui = mk("BillboardGui", { Name = "Fome", Size = UDim2.fromOffset(90, 26), StudsOffset = V3(0, 1.85, 0), AlwaysOnTop = false, Adornee = head }, head)
		hb.icon = mk("TextLabel", { Size = UDim2.fromOffset(24, 24), BackgroundTransparency = 1, Text = "😺", TextScaled = true }, hb.gui)
		local sh = mk("Frame", { Position = UDim2.fromOffset(26, 10), Size = UDim2.fromOffset(62, 12), BackgroundColor3 = C.trackEdge, BorderSizePixel = 0 }, hb.gui)
		corner(sh, 6)
		local tr = mk("Frame", { Position = UDim2.fromOffset(26, 7), Size = UDim2.fromOffset(62, 12), BackgroundColor3 = C.track, BorderSizePixel = 0 }, hb.gui)
		corner(tr, 6)
		hb.fill = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.orange, BorderSizePixel = 0 }, tr)
		corner(hb.fill, 6)
	end

	local function hungerColor(h)
		local k = h / 100
		if k > 0.5 then
			return Color3.fromRGB(245, 200, 60):Lerp(Color3.fromRGB(110, 210, 100), (k - 0.5) * 2)
		end
		return Color3.fromRGB(235, 85, 75):Lerp(Color3.fromRGB(245, 200, 60), k * 2)
	end

	local function updateHungerBar(now)
		local f = clamp(hunger / 100, 0, 1)
		hb.fill.Size = UDim2.fromScale(math.max(f, 0.04), 1)
		hb.fill.BackgroundColor3 = hungerColor(hunger)
		local starving = hunger < CONFIG.StarvingBelow
		hb.fill.BackgroundTransparency = starving and 0.35 * (0.5 + 0.5 * math.sin(now * 8)) or 0
		local want = (hunger < CONFIG.HungryBelow) and "🐟" or "😺"
		if hb.icon.Text ~= want then hb.icon.Text = want end
		hb.icon.Rotation = (hunger < CONFIG.HungryBelow) and math.sin(now * 6) * 8 or 0
	end

	local function flatBtn(parent, o)
		local sz = o.size
		local z = o.z or 5
		local holder = mk("Frame", { AnchorPoint = o.anchor or V2(0, 0), Position = o.pos, Size = UDim2.fromOffset(sz.X, sz.Y + 6), BackgroundTransparency = 1, ZIndex = z }, parent)
		local edge = mk("Frame", { Position = UDim2.fromOffset(0, 6), Size = UDim2.fromOffset(sz.X, sz.Y), BackgroundColor3 = o.edge, BorderSizePixel = 0, ZIndex = z }, holder)
		corner(edge, o.radius or 14)
		local btn = mk("TextButton", {
			Size = UDim2.fromOffset(sz.X, sz.Y), BackgroundColor3 = o.face, BorderSizePixel = 0, AutoButtonColor = false,
			Text = o.text, TextColor3 = Color3.new(1, 1, 1), Font = FONT, TextSize = o.textSize or 20, ZIndex = z + 1,
		}, holder)
		corner(btn, o.radius or 14)
		local stroke = mk("UIStroke", { Color = o.edge, Thickness = 1.6 }, btn)
		local ctl = { enabled = true, btn = btn }
		local function press(down)
			TweenService:Create(btn, TweenInfo.new(0.07), { Position = UDim2.fromOffset(0, down and 4 or 0) }):Play()
		end
		btn.MouseButton1Down:Connect(function() if ctl.enabled then press(true) end end)
		btn.MouseButton1Up:Connect(function() press(false) end)
		btn.MouseLeave:Connect(function() press(false) end)
		btn.Activated:Connect(function() if o.onClick then o.onClick(ctl.enabled) end end)
		function ctl.set(enabled, text)
			ctl.enabled = enabled
			if text then btn.Text = text end
			btn.BackgroundColor3 = enabled and o.face or C.gray
			edge.BackgroundColor3 = enabled and o.edge or C.grayDark
			stroke.Color = enabled and o.edge or C.grayDark
		end
		return ctl
	end

	local function closeMenu(instant)
		if not menu then return end
		local m = menu
		menu = nil
		if instant then
			m.gui:Destroy()
			return
		end
		TweenService:Create(m.scale, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Scale = 0 }):Play()
		Debris:AddItem(m.gui, 0.2)
	end

	local function openMenu()
		if menu then return end
		local pg = lp:FindFirstChildOfClass("PlayerGui")
		if not pg then return end
		local gui = mk("ScreenGui", { Name = "CatPetMenu", ResetOnSpawn = false, DisplayOrder = 900, IgnoreGuiInset = true }, pg)
		local back = mk("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 0 }, gui)
		back.Activated:Connect(function() closeMenu() end)
		local root = mk("Frame", { AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(280, 444), BackgroundTransparency = 1 }, gui)
		local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or V2(800, 600)
		local baseScale = clamp(math.min(vp.X / 380, vp.Y / 524), 0.6, 1)
		local scale = mk("UIScale", { Scale = 0.5 }, root)

		for _, x in ipairs({ 52, 228 }) do
			local ear = mk("Frame", { AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromOffset(x, 4), Size = UDim2.fromOffset(54, 54), Rotation = 45, BackgroundColor3 = C.orange, BorderSizePixel = 0, ZIndex = 1 }, root)
			corner(ear, 10)
			local inner = mk("Frame", { AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromOffset(x, 7), Size = UDim2.fromOffset(28, 28), Rotation = 45, BackgroundColor3 = C.pink, BorderSizePixel = 0, ZIndex = 1 }, root)
			corner(inner, 6)
		end
		for _, side in ipairs({ -1, 1 }) do
			for i = 1, 3 do
				local w = mk("Frame", {
					AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromOffset(side < 0 and -16 or 296, 22 + i * 12),
					Size = UDim2.fromOffset(44, 4), Rotation = side * (i - 2) * 14, BackgroundColor3 = C.whisker, BorderSizePixel = 0, ZIndex = 1,
				}, root)
				corner(w, 2)
			end
		end

		local edgeF = mk("Frame", { Position = UDim2.fromOffset(0, 8), Size = UDim2.fromOffset(280, 436), BackgroundColor3 = C.creamEdge, BorderSizePixel = 0, ZIndex = 2 }, root)
		corner(edgeF, 24)
		local panel = mk("Frame", { Size = UDim2.fromOffset(280, 436), BackgroundColor3 = C.cream, BorderSizePixel = 0, ZIndex = 3 }, root)
		corner(panel, 24)

		local head = mk("Frame", { Size = UDim2.fromOffset(280, 58), BackgroundColor3 = C.orange, BorderSizePixel = 0, ZIndex = 4 }, panel)
		corner(head, 24)
		mk("Frame", { Position = UDim2.fromOffset(0, 30), Size = UDim2.fromOffset(280, 28), BackgroundColor3 = C.orange, BorderSizePixel = 0, ZIndex = 4 }, panel)
		mk("Frame", { Position = UDim2.fromOffset(0, 58), Size = UDim2.fromOffset(280, 5), BackgroundColor3 = C.orangeDark, BorderSizePixel = 0, ZIndex = 4 }, panel)
		local title = mk("TextLabel", {
			Size = UDim2.fromOffset(280, 58), BackgroundTransparency = 1, Text = "🐾 " .. string.upper(CONFIG.Name),
			TextColor3 = Color3.new(1, 1, 1), Font = FONT, TextSize = 28, ZIndex = 6,
		}, panel)
		mk("UIStroke", { Color = C.orangeDark, Thickness = 2 }, title)
		titleLabel = title

		flatBtn(panel, {
			pos = UDim2.fromOffset(240, 10), size = V2(30, 30), text = "✕", face = C.red, edge = C.redDark,
			textSize = 16, radius = 15, z = 6, onClick = function() closeMenu() end,
		})

		local nameEdge = mk("Frame", { Position = UDim2.fromOffset(20, 77), Size = UDim2.fromOffset(240, 34), BackgroundColor3 = C.creamEdge, BorderSizePixel = 0, ZIndex = 4 }, panel)
		corner(nameEdge, 12)
		local nameBox = mk("TextBox", {
			Position = UDim2.fromOffset(20, 73), Size = UDim2.fromOffset(240, 34), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
			Text = CONFIG.Name, PlaceholderText = "✏️ " .. getText("namePlaceholder"), ClearTextOnFocus = false, TextColor3 = C.brown,
			PlaceholderColor3 = Color3.fromRGB(170, 140, 110), Font = FONT, TextSize = 18, ZIndex = 5, TextTruncate = Enum.TextTruncate.AtEnd,
		}, panel)
		corner(nameBox, 12)
		mk("UIStroke", { Color = C.creamEdge, Thickness = 1.6 }, nameBox)
		nameBox.FocusLost:Connect(function()
			local t = nameBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
			t = t:sub(1, 16)
			if #t == 0 then t = CONFIG.Name end
			nameBox.Text = t
			CONFIG.Name = t
			label.Text = t
			if titleLabel and titleLabel.Parent then titleLabel.Text = "🐾 " .. string.upper(t) end
			saveData(hunger)
		end)

		local breedIdx = BREED_INDEX[CONFIG.Breed] or 1
		local breedEdge = mk("Frame", { Position = UDim2.fromOffset(62, 122), Size = UDim2.fromOffset(156, 32), BackgroundColor3 = C.creamEdge, BorderSizePixel = 0, ZIndex = 4 }, panel)
		corner(breedEdge, 12)
		local breedBox = mk("Frame", { Position = UDim2.fromOffset(62, 117), Size = UDim2.fromOffset(156, 32), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 5 }, panel)
		corner(breedBox, 12)
		mk("UIStroke", { Color = C.creamEdge, Thickness = 1.6 }, breedBox)
		local swatch = mk("Frame", { Position = UDim2.fromOffset(8, 6), Size = UDim2.fromOffset(20, 20), BackgroundColor3 = C.orange, BorderSizePixel = 0, ZIndex = 6 }, breedBox)
		corner(swatch, 10)
		mk("UIStroke", { Color = C.brown, Thickness = 1.4 }, swatch)
		local swatchEye = mk("Frame", { AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(8, 8), BackgroundColor3 = C.teal, BorderSizePixel = 0, ZIndex = 7 }, swatch)
		corner(swatchEye, 4)
		local breedName = mk("TextLabel", {
			Position = UDim2.fromOffset(34, 0), Size = UDim2.fromOffset(116, 32), BackgroundTransparency = 1, Text = "", TextColor3 = C.brown,
			Font = FONT, TextSize = 18, ZIndex = 6, TextTruncate = Enum.TextTruncate.AtEnd,
		}, breedBox)
		local function showBreed()
			local b = BREEDS[breedIdx]
			breedName.Text = b[LANG]
			swatch.BackgroundColor3 = b.body
			swatchEye.BackgroundColor3 = b.eyeL or b.eye
		end
		showBreed()
		local function stepBreed(d)
			breedIdx = (breedIdx - 1 + d) % #BREEDS + 1
			CONFIG.Breed = BREEDS[breedIdx].id
			applyBreed(BREEDS[breedIdx])
			showBreed()
			saveData(hunger, true)
			IA.sparkle(byName.Head.part)
		end
		flatBtn(panel, {
			pos = UDim2.fromOffset(20, 117), size = V2(36, 32), text = "<", face = C.teal, edge = C.tealDark,
			textSize = 22, radius = 12, z = 5, onClick = function() stepBreed(-1) end,
		})
		flatBtn(panel, {
			pos = UDim2.fromOffset(224, 117), size = V2(36, 32), text = ">", face = C.teal, edge = C.tealDark,
			textSize = 22, radius = 12, z = 5, onClick = function() stepBreed(1) end,
		})

		mk("TextLabel", {
			Position = UDim2.fromOffset(20, 164), Size = UDim2.fromOffset(150, 22), BackgroundTransparency = 1, Text = "🐟 " .. getText("hunger"),
			TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = C.brown, Font = FONT, TextSize = 18, ZIndex = 5,
		}, panel)
		local pct = mk("TextLabel", {
			Position = UDim2.fromOffset(150, 164), Size = UDim2.fromOffset(110, 22), BackgroundTransparency = 1, Text = "",
			TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = C.brown, Font = FONT, TextSize = 18, ZIndex = 5,
		}, panel)
		local tEdge = mk("Frame", { Position = UDim2.fromOffset(20, 191), Size = UDim2.fromOffset(240, 20), BackgroundColor3 = C.trackEdge, BorderSizePixel = 0, ZIndex = 4 }, panel)
		corner(tEdge, 10)
		local track = mk("Frame", { Position = UDim2.fromOffset(20, 188), Size = UDim2.fromOffset(240, 20), BackgroundColor3 = C.track, BorderSizePixel = 0, ZIndex = 5 }, panel)
		corner(track, 10)
		local fill = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.orange, BorderSizePixel = 0, ZIndex = 6 }, track)
		corner(fill, 10)

		local feedBtn = flatBtn(panel, {
			pos = UDim2.fromOffset(18, 222), size = V2(244, 54), text = "🐟  " .. getText("feed"), face = C.teal, edge = C.tealDark,
			onClick = function() IA.startFeed() end,
		})
		flatBtn(panel, {
			pos = UDim2.fromOffset(18, 290), size = V2(244, 54), text = "💗  " .. getText("pet"), face = C.pink, edge = C.pinkDark,
			onClick = function() IA.startPet() end,
		})
		flatBtn(panel, {
			pos = UDim2.fromOffset(18, 358), size = V2(244, 54), text = "🎩  " .. getText("headUp"), face = C.orange, edge = C.orangeDark,
			onClick = function() IA.startHead() end,
		})

		menu = { gui = gui, root = root, scale = scale, fill = fill, pct = pct, feedBtn = feedBtn, full = false }
		TweenService:Create(scale, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = baseScale }):Play()
	end

	local function updateMenu(hrp)
		if not menu then return end
		menu.fill.Size = UDim2.fromScale(math.max(clamp(hunger / 100, 0, 1), 0.04), 1)
		menu.fill.BackgroundColor3 = hungerColor(hunger)
		menu.pct.Text = math.floor(hunger + 0.5) .. "%"
		local full = hunger >= 95
		if full ~= menu.full then
			menu.full = full
			menu.feedBtn.set(not full, full and ("😸  " .. getText("full")) or ("🐟  " .. getText("feed")))
		end
		if pos and hrp and (hrp.Position - pos).Magnitude > 40 then closeMenu() end
	end

	local function setReleaseButton(show)
		if show then
			if not releaseGui then
				local pg = lp:FindFirstChildOfClass("PlayerGui")
				if not pg then return end
				releaseGui = mk("ScreenGui", { Name = "CatPetCarry", ResetOnSpawn = false, DisplayOrder = 899 }, pg)
				flatBtn(releaseGui, {
					anchor = V2(0.5, 1), pos = CONFIG.ReleaseButtonPos, size = V2(210, 46), text = "🐾  " .. getText("release") .. " " .. CONFIG.Name,
					face = C.orange, edge = C.orangeDark, textSize = 19, radius = 16, onClick = function() IA.startDrop() end,
				})
			end
			releaseGui.Enabled = true
		elseif releaseGui then
			releaseGui.Enabled = false
		end
	end

	local function finishAct()
		act = nil
		lockMove(false)
		if not meal then destroyFish() end
	end

	local function newAct(kind, dist)
		closeMenu()
		act = { kind = kind, phase = "approach", t = 0, dist = dist, anchor = true }
		lockMove(true)
	end

	local function groundAt(p)
		local ch = lp.Character
		useFilter(ch)
		local hit = workspace:Raycast(p + V3(0, 4, 0), V3(0, -20, 0), rayParams)
		return hit and hit.Position.Y or p.Y
	end

	local function onDrop(name)
		if not act or act.kind ~= "drop" then return end
		if name == "release" then
			local ch = lp.Character
			local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
			if hrp then
				local lk = V3(hrp.CFrame.LookVector.X, 0, hrp.CFrame.LookVector.Z)
				lk = lk.Magnitude > 0.01 and lk.Unit or V3(0, 0, -1)
				local p = hrp.Position + lk * 1.7
				pos = V3(p.X, groundAt(p), p.Z)
				yaw = yawTo(lk)
			end
			carryMode = "lowering"
			IA.poseHeld = false
			meowNow("susto", true)
		elseif name == "end" then
			finishAct()
		end
	end

	local function onHeadUp(name)
		if not act or act.kind ~= "headUp" then return end
		if name == "callDone" then
			act.callDone = true
		elseif name == "grab" then
			IA.carryStyle = "head"
			meowNow("curioso", true)
		elseif name == "lift" then
			IA.poseHeld = true
			carryMode = "headLifting"
		elseif name == "place" then
			carryMode = "headHold"
			IA.carryK = 1
			happyT = 3
			meowNow("carinho", true)
			heart()
			heart()
			IA.sparkle(byName.Head.part)
		elseif name == "end" then
			if act.phase == "anim" then finishAct() end
		end
	end

	local function onHeadDown(name)
		if not act or act.kind ~= "headDown" then return end
		local ch = lp.Character
		local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
		if name == "gripDown" then
			if hrp then
				local lk = V3(hrp.CFrame.LookVector.X, 0, hrp.CFrame.LookVector.Z)
				lk = lk.Magnitude > 0.01 and lk.Unit or V3(0, 0, -1)
				local p = hrp.Position + lk * CONFIG.HeadCallDistance
				pos = V3(p.X, groundAt(p), p.Z)
				yaw = yawTo(lk)
			end
			carryMode = "headLowering"
			meowNow("curioso", true)
		elseif name == "release" then
			IA.poseHeld = false
			happyT = 3
			meowNow("carinho", true)
			heart()
			IA.sparkle(byName.Head.part)
		elseif name == "end" then
			if carryMode == "headLowering" then
				IA.carryK, carryMode, IA.carryStyle, IA.poseHeld = 0, nil, nil, false
			end
			finishAct()
		end
	end

	local function onFeed(name)
		if not act or act.kind ~= "feed" then return end
		local ch = lp.Character
		local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
		local ft = currentFoodType or FOOD_TYPES[1]
		if name == "fishOut" then
			if not fish then fish = ft.make() end
			IA.popIcon(ft.icon)
			IA.sparkle(ch and (ch:FindFirstChild("RightHand") or ch:FindFirstChild("Right Arm")))
		elseif name == "fishShow" then
			meowNow(ft.meow, true)
		elseif name == "milkBowl" then
			IA.startMeal(hrp)
			if fish and meal then
				fish.bx, fish.by, fish.bz = meal.fishPos.X, meal.fishPos.Y, meal.fishPos.Z
				fish.gy = meal.fishPos.Y
				if hrp then
					local l = V3(hrp.CFrame.LookVector.X, 0, hrp.CFrame.LookVector.Z)
					fish.blk = l.Magnitude > 0.01 and l.Unit or V3(0, 0, -1)
				end
				fish.bowlOn = true
				IA.sparkle(fish.basePart)
			end
		elseif name == "milkPour" then
			if fish then fish.pouring = true end
		elseif name == "milkPourEnd" then
			if fish then fish.pouring = false end
		elseif name == "milkStash" then
			if fish then fish.cartonGone = true end
			IA.sparkle(ch and (ch:FindFirstChild("RightHand") or ch:FindFirstChild("Right Arm")))
		elseif name == "fishLay" then
			if fish then fish.laying = true end
			IA.startMeal(hrp)
		elseif name == "end" then
			if act.phase == "anim" then
				act.phase = "wait"
				act.waitT = 0
			end
		elseif name == "fishRelease" then
			IA.releaseFish(hrp)
		elseif name == "free" then
			finishAct()
		end
	end

	local function onPet(name)
		if not act or act.kind ~= "pet" then return end
		if name == "petStart" then
			act.petting = true
			act.petKind = "head"
			heartT = 0
			happyT = 4.5
			meowNow("carinho", true)
		elseif name == "petHead" then
			act.petKind = "head"
		elseif name == "petEar" then
			act.petKind = "ear"
		elseif name == "petCheek" then
			act.petKind = "cheek"
		elseif name == "petBack" then
			act.petKind = "back"
		elseif name == "petChin" then
			act.petKind = "chin"
		elseif name == "petEnd" then
			act.petting = false
			act.petKind = nil
		elseif name == "petBump" then
			bumpT = 0.6
			happyT = 4
			meowNow("carinho", true)
			heart()
			heart()
			heart()
			IA.sparkle(byName.Head.part)
		elseif name == "end" then
			finishAct()
		end
	end

	local function beginAnim()
		act.phase = "anim"
		if act.kind == "pet" then
			playAction("Pet", PETS, nil, onPet)
		elseif act.kind == "headUp" then
			PA.play(HEADUP, onHeadUp)
		end
	end

	function IA.startFeed()
		if act or carryMode or meal then return end
		if hunger >= 95 then
			meowNow("curioso", true)
			return
		end
		closeMenu()
		currentFoodType = FOOD_TYPES[math.random(1, #FOOD_TYPES)]
		act = { kind = "feed", phase = "anim", t = 0 }
		lockMove(true)
		PA.play(FEEDS[currentFoodType.anim], onFeed)
	end

	function IA.sparkle(adornee)
		if not adornee then return end
		for _ = 1, 3 do
			local g = Instance.new("BillboardGui")
			g.Size = UDim2.fromOffset(22, 22)
			g.StudsOffset = V3((math.random() - 0.5) * 1.4, (math.random() - 0.2) * 0.8, (math.random() - 0.5))
			g.AlwaysOnTop = false
			g.Adornee = adornee
			g.Parent = adornee
			local l = mk("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "✨", TextScaled = true }, g)
			TweenService:Create(g, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { StudsOffset = g.StudsOffset + V3(0, 1.2, 0) }):Play()
			TweenService:Create(l, TweenInfo.new(0.8), { TextTransparency = 1 }):Play()
			Debris:AddItem(g, 0.9)
		end
	end

	function IA.startMeal(hrp)
		if meal or not hrp then return end
		local cf = hrp.CFrame
		local lk = V3(cf.LookVector.X, 0, cf.LookVector.Z)
		lk = lk.Magnitude > 0.01 and lk.Unit or V3(0, 0, -1)
		local rt = lk:Cross(UP)
		local hp = hrp.Position
		local spot = hp + lk * 1.5 + rt * 0.25
		local fp = V3(spot.X, groundAt(spot), spot.Z)
		local tgt = fp + lk * CONFIG.EatDistance
		local path = {}
		local rel = V3(pos.X - hp.X, 0, pos.Z - hp.Z)
		if rel:Dot(lk) < 1.8 then
			local sg = rel:Dot(rt) >= 0 and 1 or -1
			path[1] = hp + rt * (3 * sg) + lk * 2.6
		end
		meal = { target = V3(tgt.X, pos.Y, tgt.Z), fishPos = fp, path = path, t = 0, eatT = 0 }
	end

	function IA.releaseFish(hrp)
		if fish and fish.kind == "milk" then
			if meal then meal.released = true end
			return
		end
		if not fish or not fish.cf then return end
		local p = fish.cf.Position
		local gy = groundAt(p)
		local lk = hrp and V3(hrp.CFrame.LookVector.X, 0, hrp.CFrame.LookVector.Z) or V3(0, 0, -1)
		lk = lk.Magnitude > 0.01 and lk.Unit or V3(0, 0, -1)
		fish.from = fish.cf
		fish.gx, fish.gy, fish.gz = p.X, gy, p.Z
		fish.grot = ANG(0, yawTo(lk), 0) * ANG(PI / 2, 0, 0)
		fish.t = 0
		fish.mode = "settle"
		if meal then
			meal.released = true
			meal.fishPos = V3(p.X, gy, p.Z)
			local t2 = meal.fishPos + lk * CONFIG.EatDistance
			meal.target = V3(t2.X, pos.Y, t2.Z)
		end
	end

	function IA.startPet()
		if act or carryMode or meal then return end
		newAct("pet", 2.4)
	end

	function IA.say(text)
		local ch = lp.Character
		local head = ch and ch:FindFirstChild("Head")
		if not head then return end
		local bb = mk("BillboardGui", { Size = UDim2.fromOffset(190, 36), StudsOffset = V3(0, 2.7, 0), AlwaysOnTop = false, Adornee = head }, head)
		local bubble = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.cream, BorderSizePixel = 0 }, bb)
		corner(bubble, 14)
		local stroke = mk("UIStroke", { Color = C.creamEdge, Thickness = 1.6 }, bubble)
		local l = mk("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = text, TextColor3 = C.brown, Font = FONT, TextSize = 18 }, bubble)
		TweenService:Create(bb, TweenInfo.new(2.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { StudsOffset = V3(0, 3.4, 0) }):Play()
		local fade = TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 1.5)
		TweenService:Create(bubble, fade, { BackgroundTransparency = 1 }):Play()
		TweenService:Create(l, fade, { TextTransparency = 1 }):Play()
		TweenService:Create(stroke, fade, { Transparency = 1 }):Play()
		Debris:AddItem(bb, 2.4)
	end

	function IA.startHead()
		if act or carryMode or meal then return end
		newAct("headUp", CONFIG.HeadCallDistance)
		IA.say(string.format(getText("callCat"), CONFIG.Name))
		PA.play(HEADCALL, onHeadUp)
	end

	local function turnOwnerToCat(dt, hrp)
		local d = V3(pos.X - hrp.Position.X, 0, pos.Z - hrp.Position.Z)
		if d.Magnitude < 0.5 then return end
		local cf = hrp.CFrame
		local cur = math.atan2(-cf.LookVector.X, -cf.LookVector.Z)
		local diff = shortest(yawTo(d) - cur)
		if math.abs(diff) < 0.9 then return end
		hrp.CFrame = CF(cf.Position) * ANG(0, cur + clamp(diff, -5 * dt, 5 * dt), 0)
	end

	function IA.startDrop()
		if act then return end
		if carryMode == "headHold" then
			closeMenu()
			headBtnT = 0
			act = { kind = "headDown", phase = "anim", t = 0 }
			lockMove(true)
			PA.play(HEADDOWN, onHeadDown)
			return
		end
		if carryMode ~= "hold" then return end
		closeMenu()
		act = { kind = "drop", phase = "anim", t = 0 }
		lockMove(true)
		playAction("Drop", DROPS, nil, onDrop)
	end

	function IA.onCatClicked()
		if act or meal then return end
		if carryMode == "hold" then
			IA.startDrop()
		elseif carryMode == "headHold" then
			headBtnT = (headBtnT > 0) and 0 or CONFIG.HeadCarryButtonSeconds
		elseif carryMode then
			return
		elseif menu then
			closeMenu()
		else
			openMenu()
		end
	end

	function IA.reset()
		act = nil
		meal = nil
		carryMode = nil
		IA.carryK, IA.poseHeld, IA.pinned = 0, false, false
		IA.carryStyle = nil
		headBtnT = 0
		CS.reset()
		destroyFish()
		GORE.wipe()
		lockMove(false)
		lockInfo = nil
		PA.restore()
		closeMenu(true)
		setReleaseButton(false)
	end

	function IA.busy() return act ~= nil or carryMode ~= nil or meal ~= nil end
	function IA.canSleep() return hunger > CONFIG.StarvingBelow end

	function IA.approach(owner, look)
		if meal then return meal.path[1] or meal.target end
		if not act or not act.anchor then return nil end
		if act.phase == "approach" then act.target = owner + look * act.dist end
		return act.target
	end

	function IA.faceTarget()
		if meal and meal.arrived then return meal.fishPos end
		return nil
	end

	function IA.randomIdleKind()
		if hunger < CONFIG.HungryBelow then return "fome" end
		local r = math.random()
		if r < 0.4 then return "oi" elseif r < 0.6 then return "curioso" elseif r < 0.85 then return "longo" end
		return "manhoso"
	end

	function IA.blendCarry(freeCF, hrp)
		local k = IA.carryK
		if k <= 0.001 then return freeCF end
		if IA.carryStyle == "head" then return IA.blendHead(freeCF, hrp) end
		local carryCF = CS.cf(hrp)
		local cf = freeCF:Lerp(carryCF, smooth(0, 1, k))
		return cf + V3(0, math.sin(PI * k) * 0.5, 0)
	end

	function IA.blendHead(freeCF, hrp)
		local k = IA.carryK
		if k <= 0.001 then return freeCF end
		local carryCF = CS.cfHead(hrp)
		local e = smooth(0, 1, k)
		local fl, cl = freeCF.LookVector, carryCF.LookVector
		local fy = math.atan2(-fl.X, -fl.Z)
		local cy = math.atan2(-cl.X, -cl.Z)
		local d = shortest(cy - fy)
		if math.abs(d) > 3.0 then d = (d >= 0) and PI or -PI end
		local freeTilt = (freeCF - freeCF.Position) * ANG(0, -fy, 0)
		local carryTilt = ANG(0, -cy, 0) * (carryCF - carryCF.Position)
		local rot = CF():Lerp(freeTilt, 1 - e) * ANG(0, fy + d * e, 0) * CF():Lerp(carryTilt, e)
		local p = freeCF.Position:Lerp(carryCF.Position, e) + V3(0, math.sin(PI * e) * 0.45, 0)
		return CF(p) * rot
	end

	function IA.update(dt, now, char, hrp, owner, look)
		if lastChar ~= char then
			if lastChar then IA.reset() end
			lastChar = char
		end
		refreshMotors(char)

		if lockInfo and os.clock() - lockInfo.at > 30 then lockMove(false) end

		hunger = math.max(0, hunger - dt * 100 / (CONFIG.HungerMinutes * 60))

		if act then
			act.t += dt
			if act.kind == "headUp" and act.phase == "approach" then
				turnOwnerToCat(dt, hrp)
				if not act.answered and act.t > 0.6 then
					act.answered = true
					meowNow("oi", true)
				end
			end
			if act.phase == "approach" and act.target then
				local d = V3(pos.X - act.target.X, 0, pos.Z - act.target.Z).Magnitude
				local ready = act.kind ~= "headUp" or act.callDone or act.t > 4.5
				if ready and ((d < 0.8 and speedNow < 2) or act.t > 4.5) then
					if d >= 0.8 then pos = V3(act.target.X, pos.Y, act.target.Z) end
					beginAnim()
				end
			end

			if act.kind == "feed" and act.phase == "wait" then
				act.waitT += dt
				if meal and meal.arrived then act.sniffT = (act.sniffT or 0) + dt end
				if (act.sniffT or 0) > 0.7 or act.waitT > 8 then
					act.phase = "release"
					PA.play(FEEDS.B, onFeed)
				end
			end
			if act.petting then
				heartT -= dt
				if heartT <= 0 then
					heartT = (act.petKind == "chin" or act.petKind == "cheek") and 0.45 or 0.6
					heart()
				end
			end
		end

		if meal then
			meal.t += dt
			local wp = meal.path[1]
			if wp and V3(pos.X - wp.X, 0, pos.Z - wp.Z).Magnitude < 1.0 then table.remove(meal.path, 1) end
			if not meal.arrived and #meal.path == 0 then
				local d = V3(pos.X - meal.target.X, 0, pos.Z - meal.target.Z).Magnitude
				if (d < 0.7 and speedNow < 2.5) or meal.t > 6 then
					if d >= 0.7 then pos = V3(meal.target.X, pos.Y, meal.target.Z) end
					meal.arrived = true
				end
			end
			if meal.released and meal.arrived then meal.eating = true end
			if meal.eating then
				meal.eatT += dt
				meal.fed = meal.fed or 0
				local eatSec = (currentFoodType and currentFoodType.eat) or CONFIG.EatSeconds
				local gain = math.min(dt * CONFIG.FeedAmount / eatSec, CONFIG.FeedAmount - meal.fed)
				meal.fed += gain
				hunger = math.min(100, hunger + gain)
				if fish then fish.eat = clamp(meal.eatT / eatSec, 0, 1) end
				if not fish or fish.done or meal.eatT >= eatSec + 6 then
					happyT = 3.5
					meowNow("carinho", true)
					heart()
					destroyFish()
					meal = nil
				end
			end
			if meal and (owner - meal.fishPos).Magnitude > 60 then
				destroyFish()
				meal = nil
			end
		end

		if carryMode == "lifting" then
			IA.carryK = math.min(1, IA.carryK + dt / 0.55)
			if IA.carryK >= 1 then carryMode = "hold" end
		elseif carryMode == "lowering" then
			IA.carryK = math.max(0, IA.carryK - dt / 0.45)
			if IA.carryK <= 0 then
				carryMode = nil
				st.jc = 0.9
			end
		elseif carryMode == "headLifting" then
			IA.carryK = math.min(1, IA.carryK + dt / math.max(0.2, CONFIG.HeadCarrySeconds))
			if IA.carryK >= 1 then carryMode = "headHold" end
		elseif carryMode == "headLowering" then
			IA.carryK = math.max(0, IA.carryK - dt / math.max(0.2, CONFIG.HeadCarrySeconds))
			if IA.carryK < 0.25 then IA.poseHeld = false end
			if IA.carryK <= 0 then
				carryMode = nil
				IA.carryStyle = nil
				st.jc = 0.9
			end
		end
		IA.pinned = (carryMode == "hold" or carryMode == "headHold")
		headBtnT = math.max(0, headBtnT - dt)
		setReleaseButton((carryMode == "hold" and act == nil) or (carryMode == "headHold" and act == nil and headBtnT > 0))

		local eatT = 0
		if meal then eatT = meal.eating and 1 or (meal.arrived and 0.4 or 0) end
		st.eat += (eatT - st.eat) * math.min(1, dt * 6)
		local lapT = (meal and meal.eating and fish and fish.kind == "milk") and 1 or 0
		st.lap += (lapT - st.lap) * math.min(1, dt * 5)
		if st.lap > 0.5 then st.milk = math.min(1, st.milk + dt * 0.3) else st.milk = math.max(0, st.milk - dt / 18) end
		happyT = math.max(0, happyT - dt)
		st.happy += ((happyT > 0 and 1 or 0) - st.happy) * math.min(1, dt * 3)
		local ppT = (act and act.petting) and 1 or 0
		st.petPurr += (ppT - st.petPurr) * math.min(1, dt * 3)
		local pk = (act and act.petting) and act.petKind or nil
		local pr = math.min(1, dt * 4)
		st.petHead += (((pk == "head" or pk == "ear" or pk == "cheek") and 1 or 0) - st.petHead) * pr
		st.petBack += ((pk == "back" and 1 or 0) - st.petBack) * pr
		st.petChin += ((pk == "chin" and 1 or 0) - st.petChin) * pr
		st.knead += (math.max((pk ~= nil and pk ~= "back") and 1 or 0, 0.5 * st.lap) - st.knead) * pr
		bumpT = math.max(0, bumpT - dt)
		st.bump = bumpT > 0 and (1 - bumpT / 0.6) or 0

		GORE.step(dt, now)
		local T = GORE.tgt
		local rk = math.min(1, dt * 16)
		st.pawR += (T.ext.R - st.pawR) * rk
		st.pawL += (T.ext.L - st.pawL) * rk
		st.pawRU += (T.up.R - st.pawRU) * rk
		st.pawLU += (T.up.L - st.pawLU) * rk
		st.headRip += (T.head - st.headRip) * math.min(1, dt * 12)
		st.mouthRip += (T.mouth - st.mouthRip) * math.min(1, dt * 18)
		if not (meal and meal.eating) then st.blood = math.max(0, st.blood - dt / CONFIG.BloodFadeSeconds) end
		byName.Mouth.part.Color = GORE.mouthCol:Lerp(GORE.mouthBlood, clamp(st.blood * 2, 0, 1))

		if hunger < CONFIG.HungryBelow and not act and not carryMode and st.sleep < 0.3 then
			hungerMeowT -= dt
			if hungerMeowT <= 0 then
				local f = (hunger < CONFIG.StarvingBelow) and 0.6 or 1
				hungerMeowT = f * (CONFIG.HungryMeowMin + math.random() * (CONFIG.HungryMeowMax - CONFIG.HungryMeowMin))
				meowNow("fome", true)
			end
		end

		processMeowQueue()
		CS.update(dt, hrp)
		PA.step(dt, hrp)
		updateFish(dt, hrp)
		updateHungerBar(now)
		updateMenu(hrp)
		IA.hunger = hunger
		saveT += dt
		if saveT >= 30 then saveT = 0; saveData(hunger) end
	end

	function IA.destroy()
		for _, c in ipairs(conns) do c:Disconnect() end
		conns = {}
		env.__CatPetHunger = hunger
		saveData(hunger, true)
		IA.reset()
		if releaseGui then releaseGui:Destroy() releaseGui = nil end
	end

	local function catClickedAt(p)
		local cam = workspace.CurrentCamera
		if not cam then return end
		local ray = cam:ScreenPointToRay(p.X, p.Y)
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Include
		rp.FilterDescendantsInstances = { hitbox }
		local hit = workspace:Raycast(ray.Origin, ray.Direction * CONFIG.ClickMaxDistance, rp)
		if hit then IA.onCatClicked() end
	end

	local down = nil
	conns[#conns + 1] = UserInputService.InputBegan:Connect(function(input, gp)
		local t = input.UserInputType
		if gp then
			down = nil
			return
		end
		if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
			down = { pos = V2(input.Position.X, input.Position.Y), t = os.clock(), type = t, input = input }
		end
	end)
	conns[#conns + 1] = UserInputService.InputEnded:Connect(function(input)
		local d = down
		if not d or input.UserInputType ~= d.type then return end
		if d.type == Enum.UserInputType.Touch and input ~= d.input then return end
		down = nil
		local p = V2(input.Position.X, input.Position.Y)

		if (p - d.pos).Magnitude < 14 and os.clock() - d.t < 0.6 then catClickedAt(d.pos) end
	end)
end

local function earTwitch(e, now)
	if now >= e.nextT then
		e.t0 = now
		e.nextT = now + 1.8 + math.random() * 6
	end
	local x = now - e.t0
	if x < 0.28 then return math.sin(x * 42) * 0.4 * (1 - x / 0.28) end
	return 0
end

local function popIcon(txt)
	local head = byName.Head.part
	local g = Instance.new("BillboardGui")
	g.Size = UDim2.fromOffset(34, 34)
	g.StudsOffset = V3((math.random() - 0.5) * 0.5, 2.7, 0)
	g.AlwaysOnTop = false
	g.Adornee = head
	g.Parent = head
	local l = Instance.new("TextLabel")
	l.Size = UDim2.fromScale(1, 1)
	l.BackgroundTransparency = 1
	l.Text = txt
	l.TextScaled = true
	l.Parent = g
	TweenService:Create(g, TweenInfo.new(1.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { StudsOffset = g.StudsOffset + V3(0, 1.2, 0) }):Play()
	TweenService:Create(l, TweenInfo.new(1.5), { TextTransparency = 1 }):Play()
	game:GetService("Debris"):AddItem(g, 1.6)
end
IA.popIcon = popIcon

local GX = { kind = nil, t = 0, dur = 0, dir = 1, timer = 10 + math.random() * 10, sitClock = 0, sitDelay = 2, sitDone = false, yawned = false,
	wasSleepNow = false, curlOn = false, hadScare = false, wasBusy = false, afterBusy = false, angryT = 8 }
local GDUR = { wash = 5.5, yawn = 2.4, shake = 1.1, wiggle = 1.9, roll = 5.5, blep = 2.6 }
local function gStart(kind)
	GX.kind, GX.t, GX.dur = kind, 0, GDUR[kind]
	GX.dir = math.random() < 0.5 and -1 or 1
	if kind == "roll" then st.rollDir = GX.dir end
end
local function gEnd(natural)
	local k = GX.kind
	GX.kind = nil
	GX.timer = CONFIG.GestureMin + math.random() * (CONFIG.GestureMax - CONFIG.GestureMin)
	if not natural then return end
	if k == "wash" then popIcon("✨") end
	if k == "wiggle" and not jump then startJump(pos.Y, 0.9, 0.4, 0.05) end
end

local REACT = { scare = 0, scareYaw = 0, pending = nil, target = nil, targetT = 0, w = 0, rel = 0, curiousCool = 0, iconCool = 0, conn = nil }
if CONFIG.ReactToExplosions then
	local explosionSource = (CONFIG.ExplosionScanDeep == false) and workspace.ChildAdded or workspace.DescendantAdded
	REACT.conn = explosionSource:Connect(function(inst)
		if inst:IsA("Explosion") then
			local ok, ep = pcall(function() return inst.Position end)
			if ok and ep then REACT.pending = ep end
		end
	end)
end

local function step(dt)
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	dt = math.min(dt, 0.1)
	local now = os.clock()
	st.t = now

	local look = V3(hrp.CFrame.LookVector.X, 0, hrp.CFrame.LookVector.Z)
	look = look.Magnitude > 0.01 and look.Unit or V3(0, 0, -1)
	local right = look:Cross(V3(0, 1, 0))
	local owner = hrp.Position
	local slot = owner + right * CONFIG.FollowOffset.X - look * CONFIG.FollowOffset.Z

	if st.lastOwner and (owner - st.lastOwner).Magnitude > 25 then teleportNext = true end
	st.lastOwner = owner
	if not pos or teleportNext then
		pos = V3(slot.X, owner.Y, slot.Z)
		teleportNext = false
		speedNow = 0
	end

	IA.update(dt, now, char, hrp, owner, look)
	local startD, stopD = CONFIG.StartMoveDistance, CONFIG.StopMoveDistance
	local ovSlot = IA.approach(owner, look)
	if ovSlot then
		slot = V3(ovSlot.X, owner.Y, ovSlot.Z)
		startD, stopD = 0.6, 0.3
	end

	local delta = V3(slot.X - pos.X, 0, slot.Z - pos.Z)
	local dist = delta.Magnitude
	if dist > CONFIG.TeleportDistance then
		pos = V3(slot.X, pos.Y, slot.Z)
		delta, dist = V3(), 0
		speedNow = 0
	end

	if IA.carryK > 0.02 then
		moving, speedNow, peakSpeed = false, 0, 0
		delta, dist = V3(), 0
		if IA.pinned then pos = V3(owner.X, pos.Y, owner.Z) end
	end

	if st.wakeHold and not stretchClock then st.wakeHold = false end

	if not moving and dist > startD then
		if st.wakeHold then

		elseif CONFIG.WakeStretch and wasSleeping and dist < CONFIG.WakeStretchMaxDist
			and IA.carryK < 0.02 and not IA.busy() then

			st.wakeHold = true
			stretchClock = 0
			idleTime, sleepTimer = 0, 0
		else
			moving = true
			peakSpeed = 0
		end
	elseif moving and dist < stopD then
		moving = false

		if peakSpeed > CONFIG.MaxSpeed * 0.8 and math.random() < 0.3 then meowNow(false) end
	end

	local fwdv = V3(-math.sin(yaw), 0, -math.cos(yaw))
	local desDir = dist > 1e-3 and (delta / dist) or fwdv
	local targetSpeed = 0
	if moving then
		local base = (dist > CONFIG.RunDistance) and CONFIG.RunSpeed or CONFIG.MaxSpeed
		local arrive = math.max(2.5, dist * 3.2)
		local align = clamp(fwdv:Dot(desDir), 0, 1)
		targetSpeed = math.min(base, arrive) * (0.2 + 0.8 * align)
	end
	local accRate = (targetSpeed > speedNow) and 5 or 8
	speedNow += (targetSpeed - speedNow) * math.min(1, dt * accRate)
	if targetSpeed == 0 and speedNow < 0.02 then speedNow = 0 end
	if moving then peakSpeed = math.max(peakSpeed, speedNow) end
	if jump and jump.phase == "air" and moving then speedNow = math.max(speedNow, 7) end
	pos += fwdv * speedNow * dt

	if moving or IA.busy() or st.wakeHold then idleTime = 0 else idleTime += dt end
	local wantSit = idleTime > CONFIG.SitAfterSeconds
	local sleepingNow = false
	if CONFIG.AutoSleep and wantSit and not moving and IA.canSleep() then
		sleepTimer += dt
		sleepingNow = sleepTimer > CONFIG.SleepAfterSeconds
	else
		sleepTimer = 0
	end
	if wasSleeping and not sleepingNow then

		if not moving then stretchClock = 0 end
	end
	wasSleeping = sleepingNow

	if CONFIG.AutoStretch and not wantSit and not moving and not stretchClock and st.sleep < 0.1 and not IA.busy() then
		stretchTimer -= dt
		if stretchTimer <= 0 then
			stretchClock = 0
			stretchTimer = CONFIG.StretchMin + math.random() * (CONFIG.StretchMax - CONFIG.StretchMin)
		end
	end

	local stretchTarget = 0
	if stretchClock then
		stretchClock += dt
		if moving or wantSit then
			stretchClock = nil
		elseif stretchClock > 0.35 and stretchClock < STRETCH.Duration + 0.35 then
			stretchTarget = 1
		elseif stretchClock >= STRETCH.Duration + 0.35 then
			stretchClock = nil
		end
	end
	st.stretch += (stretchTarget - st.stretch) * math.min(1, dt * (stretchTarget > 0 and 3 or 4))

	local carryHold = IA.poseHeld
	local sitT = (not carryHold and (wantSit or sleepingNow)) and 1 or 0
	local sleepT = (not carryHold and sleepingNow) and 1 or 0
	st.sit += (sitT - st.sit) * math.min(1, dt * (carryHold and 8 or 3.5))
	st.sleep += (sleepT - st.sleep) * math.min(1, dt * (carryHold and 8 or 2))
	st.carry += ((carryHold and 1 or 0) - st.carry) * math.min(1, dt * 6)
	st.up = st.sit * (1 - st.sleep)

	local drowsyT = 0
	if sleepingNow then
		drowsyT = 1
	elseif wantSit and not moving and CONFIG.AutoSleep then
		drowsyT = smooth(0.4, 1, sleepTimer / math.max(0.1, CONFIG.SleepAfterSeconds))
	end
	if carryHold then drowsyT = 0 end
	st.drowsy += (drowsyT - st.drowsy) * math.min(1, dt * 1.5)

	if REACT.pending then
		local ep = REACT.pending
		REACT.pending = nil
		local flat = V3(ep.X - pos.X, 0, ep.Z - pos.Z)
		if flat.Magnitude <= CONFIG.ScareDistance and st.sleep < 0.3 and IA.carryK < 0.02 and not IA.busy() then
			REACT.scare = 1
			popIcon("❗")
			REACT.scareYaw = flat.Magnitude > 0.5 and yawTo(flat) or yaw
			idleTime, sleepTimer = 0, 0
			meowNow("susto", true)
			if not jump and not wantSit and st.stretch < 0.3 then
				startJump(pos.Y, 1.3, 0.45, 0.05)
				jumpCool = 1
			end
		end
	end
	REACT.scare = math.max(0, REACT.scare - dt / 2.5)

	do
		local busyNow = IA.busy()
		local calmNow = not moving and not busyNow and IA.carryK < 0.02 and not jump and not st.wakeHold
			and not stretchClock and st.stretch < 0.2 and st.sleep < 0.15 and REACT.scare < 0.15

		if sleepingNow and not GX.wasSleepNow then
			GX.curlOn = math.random() < 0.6
			st.curlDir = math.random() < 0.5 and -1 or 1
		end
		if not sleepingNow then GX.curlOn = false end
		GX.wasSleepNow = sleepingNow

		if REACT.scare > 0.5 then GX.hadScare = true end
		if GX.wasBusy and not busyNow then GX.afterBusy = true end
		GX.wasBusy = busyNow
		if not wantSit then
			GX.sitClock, GX.sitDone, GX.yawned = 0, false, false
			GX.sitDelay = 1.2 + math.random() * 2.5
		else
			GX.sitClock += dt
		end

		if GX.kind then
			GX.t += dt
			local k = GX.kind
			local bad = not calmNow
				or (k == "wash" and (not wantSit or st.sit < 0.8))
				or ((k == "wiggle" or k == "roll") and wantSit)
			if bad then
				gEnd(false)
			elseif GX.t >= GX.dur then
				gEnd(true)
			end
		elseif CONFIG.Gestures and calmNow then
			if GX.hadScare and REACT.scare < 0.08 then
				GX.hadScare = false
				gStart("shake")
			elseif GX.afterBusy then
				GX.afterBusy = false
				if st.blood > 0.15 then
					gStart("blep")
					popIcon("😋")
				else
					gStart("shake")
				end
			elseif wantSit then
				if st.drowsy > 0.7 and not GX.yawned then
					GX.yawned = true
					gStart("yawn")
				elseif GX.sitClock > GX.sitDelay and not GX.sitDone and st.sit > 0.9 then
					GX.sitDone = true
					gStart(math.random() < 0.65 and "wash" or "blep")
				end
			else
				GX.timer -= dt
				if GX.timer <= 0 then
					local r = math.random()
					gStart(r < 0.30 and "wiggle" or r < 0.55 and "roll" or r < 0.75 and "shake" or r < 0.90 and "yawn" or "blep")
				end
			end
		end

		if IA.hunger < CONFIG.StarvingBelow and st.sleep < 0.3 and IA.carryK < 0.02 then
			GX.angryT -= dt
			if GX.angryT <= 0 then
				GX.angryT = 20
				popIcon("💢")
			end
		end

		local kd = GX.kind
		local gp = (kd and GX.dur > 0) and (GX.t / GX.dur) or 0
		local hold = smooth(0, 0.18, gp) * (1 - smooth(0.82, 1, gp))
		local function sm(key, target, rate) st[key] += (target - st[key]) * math.min(1, dt * rate) end
		sm("yawn", kd == "yawn" and math.max(0, math.sin(math.pi * gp)) ^ 0.5 or 0, 10)
		sm("wash", kd == "wash" and hold or 0, 5)
		sm("rollK", kd == "roll" and hold or 0, 3.5)
		sm("wiggle", kd == "wiggle" and hold or 0, 7)
		sm("shake", kd == "shake" and (1 - smooth(0.55, 1, gp)) * smooth(0, 0.08, gp) or 0, 14)
		local curlT = (GX.curlOn and st.sleep > 0.9) and 1 or 0
		sm("curl", curlT, curlT > st.curl and 0.8 or 3)

		local ra = st.rollK * st.rollDir * (PI / 2 + 0.85 * math.sin(now * 2.3))
		st.rollAng = ra
		st.rollDrop = st.rollK * math.max(0, 0.85 - (0.4 * math.abs(math.cos(ra)) + 0.46 * math.abs(math.sin(ra))))

		local tongueT = 0
		if kd == "wash" then tongueT = hold * (0.5 + 0.5 * math.sin(now * 9)) end
		if kd == "blep" then tongueT = hold * (0.75 + 0.25 * math.sin(now * 3)) end
		sm("tongue", tongueT, 16)

		sm("hEyes", math.max(st.petPurr * 0.9, st.rollK * 0.9, st.wash * 0.6, (kd == "blep") and hold * 0.5 or 0), 6)
		local pT = math.max(REACT.scare, 0.5 * REACT.w, st.wiggle, 0.5 * st.rollK, 0.6 * st.eat, 0.5 * st.petPurr, (IA.hunger < CONFIG.HungryBelow) and 0.35 or 0)
		sm("pBig", pT, 8)
	end

	useFilter(char)
	jumpCool = math.max(0, jumpCool - dt)
	wallProbeT = math.max(0, wallProbeT - dt)
	local ownerJumping = false
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then ownerJumping = hum:GetState() == Enum.HumanoidStateType.Jumping end
	if not jump and jumpCool <= 0 and not wantSit and st.sleep < 0.3 and st.stretch < 0.3 and IA.carryK < 0.02 and not IA.busy() then
		if ownerJumping and not ownerWasJumping and math.random() < CONFIG.JumpWithOwner then
			startJump(pos.Y, 1.8, 0.55, 0.12)
			if math.random() < 0.15 then meowNow(false) end
		elseif moving and speedNow > 2 and wallProbeT <= 0 then
				wallProbeT = 0.05
			local la = clamp(1.6 + speedNow * 0.18, 2, 5.5)
			local wall = workspace:Raycast(pos + V3(0, 0.6, 0), fwdv * la, rayParams)
			if wall and math.abs(wall.Normal.Y) < 0.5 then
				local over = wall.Position + fwdv * 0.9
				local reach = CONFIG.JumpMaxUp + 0.5
				local top = workspace:Raycast(V3(over.X, pos.Y + reach, over.Z), V3(0, -(reach + 2), 0), rayParams)
				if top then
					local dy = top.Position.Y - pos.Y
					if dy > 0.7 and dy <= CONFIG.JumpMaxUp then
						local eff = math.max(speedNow, 7)
						local travel = (wall.Position - pos).Magnitude + 1.4
						startJump(top.Position.Y, dy + 0.8, clamp(travel / eff, 0.4, 0.9),
							lerp(0.2, 0.04, clamp(speedNow / 12, 0, 1)))
					end
				end
			end
		end
	end
	ownerWasJumping = ownerJumping

	local jcT, jaT, inAir = 0, 0, false
	if jump then
		jump.t += dt
		if jump.phase == "crouch" then
			jcT = 1
			if jump.t >= jump.crouchDur then
				jump.phase, jump.t, jump.y0 = "air", 0, pos.Y
			end
		end
		if jump.phase == "air" then
			jaT = 1
			inAir = true
			local k = math.min(1, jump.t / jump.dur)
			local y = lerp(jump.y0, jump.y1, k) + jump.h * 4 * k * (1 - k)
			pos = V3(pos.X, y, pos.Z)
			local vy = ((jump.y1 - jump.y0) + jump.h * 4 * (1 - 2 * k)) / jump.dur
			st.jv += (clamp(vy / 8, -1, 1) - st.jv) * math.min(1, dt * 12)
			if k >= 1 then jump.phase, jump.t = "land", 0 end
		elseif jump.phase == "land" then
			jcT = 0.6
			if jump.t >= 0.22 then jump, jumpCool = nil, 0.7 end
		end
	end
	st.jc += (jcT - st.jc) * math.min(1, dt * 16)
	st.ja += (jaT - st.ja) * math.min(1, dt * 14)
	if not inAir then st.jv += (0 - st.jv) * math.min(1, dt * 10) end

	local toOwner = V3(owner.X - pos.X, 0, owner.Z - pos.Z)
	local ownerLook = 0
	local desiredYaw = yaw
	if moving and dist > 1e-3 then
		desiredYaw = yawTo(delta)
	elseif speedNow > 1 then

	elseif IA.faceTarget() then
		local ft = IA.faceTarget()
		desiredYaw = yawTo(V3(ft.X - pos.X, 0, ft.Z - pos.Z))
	elseif toOwner.Magnitude > 0.5 and st.sleep < 0.5 then
		desiredYaw = yawTo(toOwner)
		ownerLook = clamp(shortest(desiredYaw - yaw), -0.9, 0.9)
	end
	local oldYaw = yaw
	local turnCap = (moving and 12 or 4) * dt
	local dyaw = shortest(desiredYaw - yaw) * math.min(1, dt * (moving and 9 or 2.5))
	yaw += clamp(dyaw, -turnCap, turnCap)
	local yawRate = shortest(yaw - oldYaw) / math.max(dt, 1e-3)
	st.turn += (yawRate - st.turn) * math.min(1, dt * 10)

	local bankT = clamp(st.turn * 0.035 * clamp(speedNow / 10, 0, 1.3), -0.3, 0.3)
	st.bank += (bankT - st.bank) * math.min(1, dt * 8)
	local leanT = clamp(-(targetSpeed - speedNow) / CONFIG.RunSpeed * 0.22, -0.14, 0.14)
	st.lean += (leanT - st.lean) * math.min(1, dt * 8)

	st.tr = smooth(7, 11, speedNow)
	st.gl = smooth(18, 23, speedNow)
	local turnEffort = (moving or speedNow > 0.5) and 0 or clamp(math.abs(st.turn) / 3, 0, 1) * 0.5
	st.gait = math.max(math.min(1, speedNow / 5), turnEffort)
	st.phase += dt * (speedNow * lerp(1.25, 0.8, st.gl) + turnEffort * 6)

	if now >= nextGlance then
		nextGlance = now + 1.5 + math.random() * 3.5
		glanceYaw = (math.random() * 2 - 1) * 0.6
		glancePitch = (math.random() * 2 - 1) * 0.12 + 0.05
		glanceTilt = (math.random() * 2 - 1) * 0.2
		pupilTarget = (math.random() * 2 - 1) * 0.02
	end
	local headK = (IA.carryStyle == "head") and IA.carryK or 0
	local calm = (moving and 0 or 1) * (1 - st.sleep) * (1 - st.stretch) * (1 - st.drowsy * 0.8) * (1 - st.wash * 0.85) * (1 - headK)
	local nod = st.drowsy * 0.12 * math.max(0, math.sin(now * 1.3)) * (1 - st.sleep)

	REACT.targetT -= dt
	if REACT.targetT <= 0 then
		REACT.targetT = 0.25
		local best, bestD = nil, CONFIG.WatchDistance
		if CONFIG.ReactToPlayers and calm > 0.5 and IA.carryK < 0.02 and not IA.busy() then
			for _, pl in ipairs(Players:GetPlayers()) do
				if pl ~= lp then
					local c = pl.Character
					local r = c and c:FindFirstChild("HumanoidRootPart")
					if r then
						local d = (r.Position - pos).Magnitude
						if d < bestD then best, bestD = r, d end
					end
				end
			end
		end
		if best and not REACT.target then
			if REACT.iconCool <= 0 then
				REACT.iconCool = 12
				popIcon("❓")
			end
			if REACT.curiousCool <= 0 and math.random() < 0.4 then
				REACT.curiousCool = 45
				meowNow("curioso")
			end
		end
		REACT.target = best
	end
	REACT.curiousCool = math.max(0, REACT.curiousCool - dt)
	REACT.iconCool = math.max(0, REACT.iconCool - dt)
	local watchW = 0
	local tg = REACT.target
	if tg and tg.Parent and calm > 0.5 then
		local tv = V3(tg.Position.X - pos.X, 0, tg.Position.Z - pos.Z)
		if tv.Magnitude > 0.5 then
			REACT.rel = clamp(shortest(yawTo(tv) - yaw), -1.1, 1.1)
			watchW = 1
		end
	end
	REACT.w += (watchW - REACT.w) * math.min(1, dt * 4)
	local lookTarget = lerp(ownerLook, REACT.rel, REACT.w)
	if REACT.scare > 0 then
		local sw = math.min(1, REACT.scare * 2)
		lookTarget = lerp(lookTarget, clamp(shortest(REACT.scareYaw - yaw), -1.1, 1.1), sw)
	end
	st.look += ((lookTarget + glanceYaw * calm * (1 - REACT.w)) * (1 - st.sleep) - st.look) * math.min(1, dt * 6)
	st.lookPitch += (glancePitch * calm - nod - st.lookPitch) * math.min(1, dt * 5)
	st.tilt += (glanceTilt * calm - st.tilt) * math.min(1, dt * 5)
	st.pupilX += (clamp(pupilTarget * calm, -0.025, 0.025) - st.pupilX) * math.min(1, dt * 12)

	local twScale = 1 - 0.6 * st.sleep
	st.earL = earTwitch(earStates.l, now) * twScale
	st.earR = earTwitch(earStates.r, now) * twScale
	local earBackT = clamp(st.gl * 0.9 + st.tr * 0.25 + st.mouth * 0.15 + st.ja * 0.4 + REACT.scare * 0.9 + 0.5 * st.yawn + 0.4 * st.shake + 0.45 * st.petHead + 0.3 * st.petChin, 0, 1)
	st.earBack += (earBackT - st.earBack) * math.min(1, dt * 8)
	st.whisk = 0.5 * st.gl + 0.15 * st.gait + 0.3 * st.ja + 0.12 * st.lap

	local freq = lerp(lerp(lerp(lerp(1.8, 2.8, st.gait), 7, st.gl), 1.4, st.sit), 0.6, st.sleep)
	st.tailPhase += dt * freq
	st.tailAmp = lerp(lerp(lerp(lerp(0.35, 0.22, st.gait), 0.08, st.gl), 0.2, st.sit), 0.04, st.sleep) * (1 + 1.2 * st.happy + 1.5 * REACT.scare + 1.2 * st.wiggle + 0.9 * st.lap)
	local tt = clamp(st.turn * 0.05, -0.45, 0.45)
	st.tl1 += (tt * 0.6 - st.tl1) * math.min(1, dt * 7)
	st.tl2 += (tt * 0.9 - st.tl2) * math.min(1, dt * 5)
	st.tl3 += (tt * 1.2 - st.tl3) * math.min(1, dt * 3.5)

	st.breath += dt * (2.4 + 4 * st.gait - 0.9 * st.sleep)

	if not moving and st.sleep < 0.2 and st.stretch < 0.2 then
		idleMeowTimer -= dt
		if idleMeowTimer <= 0 then
			idleMeowTimer = CONFIG.IdleMeowMin + math.random() * (CONFIG.IdleMeowMax - CONFIG.IdleMeowMin)
			meowNow(IA.randomIdleKind())
		end
	end

	local mouthEnv = 0
	if mouthLen > 0 then
		mouthClock += dt
		local p = mouthClock / mouthLen
		if p >= 1 then
			mouthLen = 0
		else
			mouthEnv = math.max(0, math.sin(math.pi * p)) ^ 0.6 * (0.78 + 0.22 * math.sin(mouthClock * 17))
		end
	end
	local lapPh = (now * 3.4) % 1
	local gulp = math.max(0, math.sin(now * 2.3)) ^ 10
	st.lapDip = math.sin(math.pi * lapPh) ^ 2
	st.lapUp += (gulp - st.lapUp) * math.min(1, dt * 14)
	local lapA = st.lap * (1 - st.lapUp)
	st.lapHead = st.lap * (-0.2 * st.lapDip * (1 - st.lapUp) + 0.2 * st.lapUp)
	local lapOut = math.max(0, math.sin(math.pi * clamp((lapPh - 0.15) / 0.7, 0, 1)))
	st.lapTongue = lapA * (0.45 + 1.0 * lapOut)
	local chew = (st.eat > 0.5 and st.lap < 0.5) and (0.12 + 0.12 * math.sin(now * 16)) or 0
	chew = math.max(chew, 0.3 * lapA * st.lapDip, 0.18 * st.lap * st.lapUp)
	st.mouth = math.max(mouthEnv, smooth(0.7, 1, st.stretch) * 0.9, chew, st.mouthRip, 0.95 * st.yawn)
	local mp = byName.Mouth.part
	if st.mouth > 0.03 then
		mp.Transparency = 0
		mp.Size = V3(0.1, 0.015 + 0.13 * st.mouth, 0.03)
	else
		mp.Transparency = 1
	end

	local tp = byName.Tongue.part
	local tv = math.max(st.tongue, st.lapTongue)
	if tv > 0.04 then
		st.tongueLen = 0.05 + 0.12 * tv
		tp.Size = V3(0.07, 0.022, st.tongueLen)
		tp.Transparency = 0
	else
		tp.Transparency = 1
	end

	if now >= nextBlink then
		blinkEnd = now + lerp(0.12, 0.38, st.drowsy)
		nextBlink = now + lerp(2.5 + math.random() * 3.5, 1 + math.random() * 1.5, st.drowsy)
	end
	local blinking = now < blinkEnd
	local openT = (blinking and 0.08 or 1) * lerp(1, 0.4, st.drowsy)
	openT = lerp(openT, 0.06, st.sleep)
	openT = openT * (1 - 0.8 * smooth(0.5, 1, st.stretch)) * (1 - 0.65 * st.petPurr)
	openT = openT * (1 - 0.85 * st.yawn) * (1 - 0.8 * st.hEyes) * (1 - 0.4 * st.wash)
	eyeOpen += (openT - eyeOpen) * math.min(1, dt * (blinking and 35 or 14))
	local dil = 1 + 0.4 * st.gl + 0.3 * st.mouth + 3.0 * st.pBig
	if math.abs(eyeOpen - lastOpen) > 0.015 or math.abs(dil - lastDil) > 0.02 then
		lastOpen, lastDil = eyeOpen, dil
		for _, n in ipairs(blinkNodes) do
			if n.glint then
				n.part.Transparency = eyeOpen < 0.15 and 1 or 0
			else
				n.part.Size = V3(n.size.X * (n.pupil and dil or 1), n.size.Y * eyeOpen * (n.pupil and (1 + 0.05 * (dil - 1)) or 1), n.size.Z)
			end
		end
	end

	if purr then
		local pv = CONFIG.PurrVolume * math.max(smooth(0.3, 1, st.sleep), st.petPurr)
		purr.Volume = pv
		if pv > 0.02 and not purrOn then
			purrOn = true
			pcall(function() purr:Play() end)
		elseif pv <= 0.005 and purrOn then
			purrOn = false
			pcall(function() purr:Stop() end)
		end
	end
	zGui.Enabled = st.sleep > 0.6 and IA.carryK < 0.02
	if zGui.Enabled then
		local zi = math.floor(now * 1.1) % 3 + 1
		if zi ~= lastZ then
			lastZ = zi
			zLabel.Text = Z_TEXT[zi]
		end
	end

	useFilter(char)
	local hit = workspace:Raycast(pos + V3(0, 4, 0), V3(0, -40, 0), rayParams)
	local nTarget = UP
	if hit then
		if not inAir then
			pos = V3(pos.X, pos.Y + (hit.Position.Y - pos.Y) * math.min(1, dt * 12), pos.Z)
		end
		nTarget = hit.Normal
	end
	gN = gN + (nTarget - gN) * math.min(1, dt * 8)
	if gN.Magnitude > 0.01 then gN = gN.Unit else gN = UP end
	local tiltCF = CF()
	if gN.Y > 0.5 then
		local axis = UP:Cross(gN)
		local m = axis.Magnitude
		if m > 1e-3 then
			tiltCF = CFrame.fromAxisAngle(axis.Unit, math.min(math.asin(math.min(1, m)), 0.6) * 0.85)
		end
	end

	local rootCF = CF(pos) * tiltCF * ANG(0, yaw, 0)
	rootCF = IA.blendCarry(rootCF, hrp)
	IA.hitbox.CFrame = rootCF * CF(0, 0.9, -0.15)
	local world = {}
	local purrAmp = st.petPurr * 0.009
	local purrCF = purrAmp > 0.001
		and CF(
			math.sin(now * 73) * purrAmp,
			math.sin(now * 97) * purrAmp * 0.6,
			math.sin(now * 61) * purrAmp * 0.4
		)
		or nil
	for _, n in ipairs(nodes) do
		if not n.skip then
			local cf = (n.parent and world[n.parent] or rootCF) * n.pivot
			if n.anim then cf = cf * n.anim(st) end
			world[n.name] = cf
			n.part.CFrame = (purrCF and not n.pupil and not n.glint) and (cf * n.offset * purrCF) or (cf * n.offset)
		end
	end

	local hh = (st.cp >= 0) and -BODY_HALF_HEIGHT or BODY_HALF_HEIGHT
	local waist = world.Hips.Position
	local pA = (world.Hips * CF(0, hh, 0)).Position
	local pB = (world.Chest * CF(0, hh, 0)).Position
	local showWedge = (pA - pB).Magnitude > 0.01
	if showWedge then
		fillTriangle(waist, pA, pB, waistWedges[1].part, waistWedges[2].part, WAIST_WIDTH)
	end
	if showWedge ~= wedgeShown then
		wedgeShown = showWedge
		for _, w in ipairs(waistWedges) do w.part.Transparency = showWedge and 0 or 1 end
	end

	for _, f in ipairs(foldWedges) do
		local pre = world[f.parent] * byName[f.child].pivot
		local post = world[f.child]
		local gap, pa, pb = foldGap(pre, post, f.ax, f.half, f.dir)
		local show = gap > 0.012
		if show then
			fillTriangle(post.Position, pa, pb, f.a, f.b, f.width)
		end
		if show ~= f.shown then
			f.shown = show
			local tr = show and 0 or 1
			f.a.Transparency = tr
			f.b.Transparency = tr
		end
	end
end

local cat = {}
function cat.destroy()
	pcall(function() RunService:UnbindFromRenderStep("CatPetStep") end)
	pcall(IA.destroy)
	if REACT.conn then REACT.conn:Disconnect() REACT.conn = nil end
	model:Destroy()
	if env.__CatPet == cat then env.__CatPet = nil end
end

local errStreak, nextReset = 0, 90
RunService:BindToRenderStep("CatPetStep", Enum.RenderPriority.Last.Value, function(dt)
	local good, err = pcall(step, dt)
	if good then
		errStreak, nextReset = 0, 90
		return
	end
	errStreak += 1
	if not warned then
		warned = true
		warn("[CatPet] erro no step: " .. tostring(err))
	end
	if errStreak >= nextReset then
		nextReset = errStreak + 600
		warn("[CatPet] step falhando ha " .. errStreak .. " frames, reiniciando estado: " .. tostring(err))
		pcall(IA.reset)
		jump, moving, teleportNext = nil, false, true
	end
end)

env.__CatPet = cat
