--@ArceusMetadata:OnAmITwnMCUUXjByOwNfMHZAYwVrDUQ/Z3IBLXlAWFFYVEYaZ0BDRQcQPF1nCg96R0AARHNhQkU5GWc4IAANIRxSCQFuQwF1YHV9YmtzdVcRPz82DFM3IQ4kRmlAAiwzaxEoPgFRBhtFSkNpCkFfBkBPGyQIAXsVRgxFI2dPFXwEdnhrSVgxCxVBeT1YDXZnd3JsYGtjDlU2fHEXRDE1DigLPRZKaGF+BX15QwFeUUtSVSIFRFcWBxEbf0RKOhYK
--[[
	LightingExecutor.lua
	Versão para executor: aplica a iluminação do model.rbxm em qualquer jogo (só no seu cliente).

	- Visual apenas: não mexe em personagens, remotes nem lógica do jogo.
	- Reexecutar o script reaplica; rode _G.LightingRestore() para voltar ao original do jogo.
	- Technology é definido com sethiddenproperty (se o executor suportar).
]]

local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")

-- Se já havia uma execução anterior, restaura antes de aplicar de novo
if _G.LightingRestore then
	pcall(_G.LightingRestore)
end

local FADE_TIME = 2 -- segundos (0 = instantâneo)

local CONFIG = {
	Tweened = {
		Brightness = 3,
		Ambient = Color3.fromRGB(70, 70, 70),
		OutdoorAmbient = Color3.fromRGB(70, 70, 70),
		FogColor = Color3.fromRGB(192, 192, 192),
		ShadowSoftness = 0.2,
		EnvironmentDiffuseScale = 1,
		EnvironmentSpecularScale = 1,
		ClockTime = 14.5, -- 14:30
	},
	Direct = {
		LightingStyle = Enum.LightingStyle.Soft,
		GlobalShadows = true,
		GeographicLatitude = 0,
		Outlines = false,
	},
	Atmosphere = {
		Density = 0.3,
		Offset = 0.25,
		Color = Color3.fromRGB(199, 199, 199),
		Decay = Color3.fromRGB(106, 112, 125),
	},
	Sky = {
		SkyboxBk = "rbxassetid://591058823",
		SkyboxDn = "rbxassetid://591059876",
		SkyboxFt = "rbxassetid://591058104",
		SkyboxLf = "rbxassetid://591057861",
		SkyboxRt = "rbxassetid://591057625",
		SkyboxUp = "rbxassetid://591059642",
	},
	Bloom = { Intensity = 1, Size = 24, Threshold = 2 },
	SunRays = { Intensity = 0.01, Spread = 0.1 },
	DepthOfField = { Enabled = false, FarIntensity = 0.1, InFocusRadius = 30 },
}

local EFFECT_CLASSES = { "Atmosphere", "Sky", "BloomEffect", "SunRaysEffect", "DepthOfFieldEffect" }

--------------------------------------------------------------------
-- BACKUP DO ESTADO ORIGINAL (para restaurar depois)
--------------------------------------------------------------------
local backup = { props = {}, hiddenTech = nil, disabled = {} }

for name in pairs(CONFIG.Tweened) do
	backup.props[name] = Lighting[name]
end
for name in pairs(CONFIG.Direct) do
	backup.props[name] = Lighting[name]
end
if gethiddenproperty then
	local ok, v = pcall(gethiddenproperty, Lighting, "Technology")
	if ok then
		backup.hiddenTech = v
	end
end

-- Desativa efeitos existentes do jogo (em vez de destruir) para poder restaurar
for _, child in ipairs(Lighting:GetChildren()) do
	for _, cls in ipairs(EFFECT_CLASSES) do
		if child:IsA(cls) then
			if cls == "Sky" or cls == "Atmosphere" then
				-- Sky/Atmosphere não têm Enabled: tira do Lighting temporariamente
				table.insert(backup.disabled, { inst = child, parent = child.Parent })
				child.Parent = nil
			else
				table.insert(backup.disabled, { inst = child, enabled = child.Enabled })
				child.Enabled = false
			end
		end
	end
end

--------------------------------------------------------------------
-- AUXILIARES
--------------------------------------------------------------------
local created = {}

local function apply(instance, props)
	for name, value in pairs(props) do
		local ok, err = pcall(function()
			instance[name] = value
		end)
		if not ok then
			warn(("[LightingExecutor] %s.%s falhou: %s"):format(instance.Name, name, tostring(err)))
		end
	end
end

local function make(className, name, props)
	local obj = Instance.new(className)
	obj.Name = name
	apply(obj, props)
	obj.Parent = Lighting
	table.insert(created, obj)
	return obj
end

--------------------------------------------------------------------
-- APLICAÇÃO
--------------------------------------------------------------------
-- Future (precisa de sethiddenproperty; sem ele, ignora)
if sethiddenproperty then
	pcall(sethiddenproperty, Lighting, "Technology", Enum.Technology.Future)
else
	warn("[LightingExecutor] sethiddenproperty indisponível: Technology não alterado.")
end

apply(Lighting, CONFIG.Direct)

make("Sky", "Sky", CONFIG.Sky)
make("BloomEffect", "Bloom", CONFIG.Bloom)
make("SunRaysEffect", "SunRays", CONFIG.SunRays)
make("DepthOfFieldEffect", "DepthOfField", CONFIG.DepthOfField)

local atmosphere = make("Atmosphere", "Atmosphere", {
	Color = CONFIG.Atmosphere.Color,
	Decay = CONFIG.Atmosphere.Decay,
	Offset = CONFIG.Atmosphere.Offset,
	Density = FADE_TIME > 0 and 0 or CONFIG.Atmosphere.Density,
})

if FADE_TIME > 0 then
	local info = TweenInfo.new(FADE_TIME, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	TweenService:Create(Lighting, info, CONFIG.Tweened):Play()
	TweenService:Create(atmosphere, info, { Density = CONFIG.Atmosphere.Density }):Play()
else
	apply(Lighting, CONFIG.Tweened)
end

--------------------------------------------------------------------
-- RESTAURAR
--------------------------------------------------------------------
_G.LightingRestore = function()
	for _, obj in ipairs(created) do
		pcall(function()
			obj:Destroy()
		end)
	end
	table.clear(created)

	for _, item in ipairs(backup.disabled) do
		pcall(function()
			if item.parent then
				item.inst.Parent = item.parent
			else
				item.inst.Enabled = item.enabled
			end
		end)
	end

	apply(Lighting, backup.props)
	if backup.hiddenTech and sethiddenproperty then
		pcall(sethiddenproperty, Lighting, "Technology", backup.hiddenTech)
	end
	_G.LightingRestore = nil
	print("[LightingExecutor] Iluminação original restaurada.")
end

print("[LightingExecutor] Aplicado. Use _G.LightingRestore() para desfazer.")
