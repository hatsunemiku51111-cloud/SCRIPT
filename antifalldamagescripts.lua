local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")

local player = Players.LocalPlayer
if player:GetAttribute("AntiMenuShown") then return end
player:SetAttribute("AntiMenuShown", true)

local antiFallEnabled = false
local antiFallConnection = nil
local antiFlingEnabled = false
local lastSafe = nil
local lastChar = nil
local ghosted = {}

local function protect(char)
	if not antiFallEnabled then return end
	if game.PlaceId ~= 189707 then return end
	if not char then return end

	local root = char:FindFirstChild("HumanoidRootPart") or char:WaitForChild("HumanoidRootPart", 5)
	if not root then return end

	if antiFallConnection then
		antiFallConnection:Disconnect()
		antiFallConnection = nil
	end

	local hb = RunService.Heartbeat
	local rsd = RunService.RenderStepped
	local zero = Vector3.zero

	local con
	con = hb:Connect(function()
		if not antiFallEnabled or not root or not root.Parent then
			if con then con:Disconnect() end
			return
		end

		local vel = root.AssemblyLinearVelocity
		root.AssemblyLinearVelocity = zero
		rsd:Wait()
		root.AssemblyLinearVelocity = vel
	end)

	antiFallConnection = con
end

RunService.Stepped:Connect(function()
	if not antiFlingEnabled then return end

	for _, other in ipairs(Players:GetPlayers()) do
		if other ~= player and other.Character then
			for _, part in ipairs(other.Character:GetDescendants()) do
				if part:IsA("BasePart") and part.CanCollide then
					ghosted[part] = true
					part.CanCollide = false
				end
			end
		end
	end

	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end

	if char ~= lastChar then
		lastChar = char
		lastSafe = nil
	end

	local vel = root.AssemblyLinearVelocity
	local flat = Vector3.new(vel.X, 0, vel.Z).Magnitude
	local spin = root.AssemblyAngularVelocity.Magnitude

	if spin > 60 or flat > 200 or vel.Y > 250 then
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		if lastSafe then
			root.CFrame = lastSafe
		end
	elseif spin < 20 and flat < 80 and math.abs(vel.Y) < 50 then
		lastSafe = root.CFrame
	end
end)

local INK = Color3.fromRGB(17, 17, 17)
local PAPER = Color3.fromRGB(250, 240, 215)
local YELLOW = Color3.fromRGB(255, 210, 31)
local MAGENTA = Color3.fromRGB(214, 36, 122)
local PURPLE = Color3.fromRGB(106, 47, 201)
local AURA = Color3.fromRGB(155, 77, 255)
local WHITE = Color3.new(1, 1, 1)

local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do
		o[k] = v
	end
	o.Parent = parent
	return o
end

local function tween(o, time, props, style, dir, reps, rev, delay)
	local t = TweenService:Create(o, TweenInfo.new(time, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out, reps or 0, rev or false, delay or 0), props)
	t:Play()
	return t
end

local gui = new("ScreenGui", {
	Name = "AntiFallChoiceMenu",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 50,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, player:WaitForChild("PlayerGui"))

local dim = new("Frame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(20, 8, 31),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
}, gui)

local holder = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(360, 304),
	BackgroundTransparency = 1,
	ZIndex = 2,
}, gui)

local scale = new("UIScale", {Scale = 2.4}, holder)

local panel = new("CanvasGroup", {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = PAPER,
	BorderSizePixel = 0,
}, holder)
new("UIStroke", {Color = INK, Thickness = 6, LineJoinMode = Enum.LineJoinMode.Miter}, panel)

local lines = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1}, panel)
for i = 0, 35 do
	local a = math.rad(i * 10 + math.random(-3, 3))
	local r = math.random(200, 240)
	new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, math.cos(a) * r, 0.5, math.sin(a) * r),
		Size = UDim2.fromOffset(math.random(110, 160), math.random(2, 4)),
		Rotation = math.deg(a),
		BackgroundColor3 = INK,
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
	}, lines)
end

local function text(parent, str, size, color, stroke, props)
	local l = new("TextLabel", {
		BackgroundTransparency = 1,
		Font = Enum.Font.Bangers,
		Text = str,
		TextSize = size,
		TextColor3 = color,
		TextWrapped = true,
		ZIndex = 3,
	}, parent)
	for k, v in pairs(props) do
		l[k] = v
	end
	if stroke > 0 then
		new("UIStroke", {Color = INK, Thickness = stroke}, l)
	end
	return l
end

local banner = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0, 48),
	Size = UDim2.new(1.15, 0, 0, 66),
	Rotation = -4,
	BackgroundColor3 = MAGENTA,
	BorderSizePixel = 0,
	ZIndex = 2,
}, panel)
new("UIStroke", {Color = INK, Thickness = 4}, banner)
text(banner, "ANTI-FALL!!", 50, YELLOW, 4, {Size = UDim2.fromScale(1, 1)})

text(panel, "「 STAND: NO FALL 」", 24, INK, 0, {
	Position = UDim2.fromOffset(0, 92),
	Size = UDim2.new(1, 0, 0, 28),
})

local box = text(panel, "ATIVAR SEM DANO DE QUEDA? (NDS)", 17, INK, 0, {
	Position = UDim2.fromOffset(34, 126),
	Size = UDim2.new(1, -68, 0, 42),
	BackgroundColor3 = WHITE,
	BackgroundTransparency = 0,
	BorderSizePixel = 0,
})
new("UIStroke", {Color = INK, Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, box)

local function button(str, x, y, width, height, bg, fg, rot)
	local b = new("TextButton", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(x, 0, 0, y),
		Size = UDim2.fromOffset(width, height),
		Rotation = rot,
		BackgroundColor3 = bg,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = Enum.Font.Bangers,
		Text = str,
		TextSize = 26,
		TextColor3 = fg,
		ZIndex = 3,
	}, panel)
	new("UIStroke", {Color = INK, Thickness = 5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, LineJoinMode = Enum.LineJoinMode.Miter}, b)
	local s = new("UIScale", {}, b)
	b.MouseEnter:Connect(function()
		tween(s, 0.12, {Scale = 1.08}, Enum.EasingStyle.Back)
	end)
	b.MouseLeave:Connect(function()
		tween(s, 0.12, {Scale = 1})
	end)
	return b
end

local btnFling = button("ANTI-FLING: OFF", 0.5, 204, 292, 40, MAGENTA, WHITE, -1)
local btnSim = button("SIM! ORA!", 0.27, 262, 148, 50, YELLOW, INK, -3)
local btnNao = button("NÃO... MUDA", 0.73, 262, 148, 50, PURPLE, WHITE, 3)

btnFling.Activated:Connect(function()
	antiFlingEnabled = not antiFlingEnabled
	lastSafe = nil
	btnFling.Text = antiFlingEnabled and "ANTI-FLING: ORA!" or "ANTI-FLING: OFF"
	btnFling.BackgroundColor3 = antiFlingEnabled and YELLOW or MAGENTA
	btnFling.TextColor3 = antiFlingEnabled and INK or WHITE
	if not antiFlingEnabled then
		for part in pairs(ghosted) do
			if part.Parent then part.CanCollide = true end
		end
		table.clear(ghosted)
	end
end)

local kana = {
	{-22, -14, 46, -14},
	{18, -34, 32, 10},
	{-30, 36, 28, -6},
	{382, 314, 46, 12},
	{342, 332, 32, -8},
	{392, 272, 28, 6},
}
for i, k in ipairs(kana) do
	local l = text(holder, "ゴ", k[3], AURA, 4, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(k[1], k[2]),
		Size = UDim2.fromOffset(50, 50),
		Rotation = k[4],
	})
	tween(l, 0.35, {Position = UDim2.fromOffset(k[1] + 4, k[2] - 10), Rotation = -k[4]}, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true, i * 0.08)
end

tween(dim, 0.3, {BackgroundTransparency = 0.45})
tween(scale, 0.3, {Scale = 1}, Enum.EasingStyle.Back)

local chosen = false

btnSim.Activated:Connect(function()
	if chosen then return end
	chosen = true
	antiFallEnabled = true
	task.spawn(protect, player.Character)

	holder.Visible = false
	dim.BackgroundColor3 = WHITE
	dim.BackgroundTransparency = 0

	local cc = new("ColorCorrectionEffect", {Saturation = -1, Contrast = 0.6, TintColor = Color3.fromRGB(190, 150, 255)}, Lighting)
	local boom = text(gui, "ドン!!", 100, YELLOW, 8, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(400, 160),
		Rotation = -8,
	})
	local bs = new("UIScale", {Scale = 3}, boom)

	tween(bs, 0.2, {Scale = 1}, Enum.EasingStyle.Back)
	tween(dim, 0.5, {BackgroundTransparency = 1})
	tween(cc, 1, {Saturation = 0, Contrast = 0, TintColor = WHITE}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

	task.wait(1)
	cc:Destroy()
	gui:Destroy()
end)

btnNao.Activated:Connect(function()
	if chosen then return end
	chosen = true
	antiFallEnabled = false
	tween(dim, 0.35, {BackgroundTransparency = 1})
	tween(holder, 0.35, {Position = UDim2.new(-0.5, 0, 0.5, 0), Rotation = -20}, Enum.EasingStyle.Back, Enum.EasingDirection.In).Completed:Wait()
	gui:Destroy()
end)

player.CharacterAdded:Connect(function(char)
	if antiFallEnabled then
		protect(char)
	end
end)
