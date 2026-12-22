local TARGET_FILE = "V80-60.lua"
local RUN_TARGET = true
local MAX_LINES = 400

local Players = game:GetService("Players")
local LogService = game:GetService("LogService")
local ScriptContext = game:GetService("ScriptContext")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")

local G = (getgenv and getgenv()) or _G

if G.RoCDiagGui then
	pcall(function() G.RoCDiagGui:Destroy() end)
end
if G.RoCDiagConns then
	for _, c in ipairs(G.RoCDiagConns) do
		pcall(function() c:Disconnect() end)
	end
end
G.RoCDiagConns = {}

local function api(name)
	local f = G[name]
	if type(f) == "function" then
		return f
	end
	local ok, v = pcall(function() return getfenv(0)[name] end)
	if ok and type(v) == "function" then
		return v
	end
	return nil
end

local function getParent()
	local gh = api("gethui")
	if gh then
		local ok, h = pcall(gh)
		if ok and typeof(h) == "Instance" then
			return h
		end
	end
	local ok, cg = pcall(function() return game:GetService("CoreGui") end)
	if ok and cg then
		return cg
	end
	return Players.LocalPlayer:WaitForChild("PlayerGui")
end

local function round(inst, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = inst
end

local gui = Instance.new("ScreenGui")
gui.Name = "RoCDiagnostico"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999999
gui.IgnoreGuiInset = true
gui.Parent = getParent()
G.RoCDiagGui = gui

local main = Instance.new("Frame")
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.Position = UDim2.new(0.5, 0, 0.5, 0)
main.Size = UDim2.new(0.94, 0, 0, 330)
main.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
main.BorderSizePixel = 0
main.Active = true
main.Parent = gui
round(main, 10)

local sizeLimit = Instance.new("UISizeConstraint")
sizeLimit.MaxSize = Vector2.new(540, 600)
sizeLimit.Parent = main

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(70, 70, 95)
stroke.Thickness = 1
stroke.Parent = main

local bar = Instance.new("Frame")
bar.Size = UDim2.new(1, 0, 0, 34)
bar.BackgroundColor3 = Color3.fromRGB(26, 26, 36)
bar.BorderSizePixel = 0
bar.Active = true
bar.Parent = main
round(bar, 10)

local titleLabel = Instance.new("TextLabel")
titleLabel.BackgroundTransparency = 1
titleLabel.Position = UDim2.new(0, 10, 0, 0)
titleLabel.Size = UDim2.new(1, -160, 1, 0)
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 12
titleLabel.TextColor3 = Color3.fromRGB(235, 235, 245)
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
titleLabel.Text = "Diagnóstico RoC"
titleLabel.Parent = bar

local function makeButton(text, offsetX, width, color)
	local b = Instance.new("TextButton")
	b.AnchorPoint = Vector2.new(1, 0.5)
	b.Position = UDim2.new(1, offsetX, 0.5, 0)
	b.Size = UDim2.new(0, width, 0, 24)
	b.BackgroundColor3 = color
	b.BorderSizePixel = 0
	b.Font = Enum.Font.GothamBold
	b.TextSize = 11
	b.TextColor3 = Color3.fromRGB(255, 255, 255)
	b.Text = text
	b.AutoButtonColor = true
	b.Parent = bar
	round(b, 6)
	return b
end

local closeBtn = makeButton("X", -6, 26, Color3.fromRGB(170, 50, 60))
local clearBtn = makeButton("Limpar", -38, 54, Color3.fromRGB(70, 70, 95))
local copyBtn = makeButton("Copiar", -98, 54, Color3.fromRGB(40, 110, 170))

local scroll = Instance.new("ScrollingFrame")
scroll.Position = UDim2.new(0, 6, 0, 40)
scroll.Size = UDim2.new(1, -12, 1, -46)
scroll.BackgroundColor3 = Color3.fromRGB(9, 9, 13)
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 4
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.Parent = main
round(scroll, 6)

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 2)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = scroll

local pad = Instance.new("UIPadding")
pad.PaddingLeft = UDim.new(0, 6)
pad.PaddingRight = UDim.new(0, 6)
pad.PaddingTop = UDim.new(0, 4)
pad.PaddingBottom = UDim.new(0, 4)
pad.Parent = scroll

local colors = {
	OK = Color3.fromRGB(90, 220, 130),
	INFO = Color3.fromRGB(205, 205, 215),
	WARN = Color3.fromRGB(245, 200, 80),
	ERRO = Color3.fromRGB(255, 90, 100),
	DICA = Color3.fromRGB(100, 200, 255),
	SEC = Color3.fromRGB(190, 140, 255),
}

local counts = { ERRO = 0, WARN = 0 }
local plain = {}
local queue = {}
local order = 0

local function refreshTitle()
	titleLabel.Text = "Diagnóstico RoC  |  erros: " .. counts.ERRO .. "  avisos: " .. counts.WARN
end

local function log(level, text)
	text = tostring(text)
	if counts[level] then
		counts[level] += 1
		refreshTitle()
	end
	order += 1
	local full = "[" .. os.date("%H:%M:%S") .. "] [" .. level .. "] " .. text
	table.insert(plain, full)
	local l = Instance.new("TextLabel")
	l.LayoutOrder = order
	l.BackgroundTransparency = 1
	l.Size = UDim2.new(1, 0, 0, 0)
	l.AutomaticSize = Enum.AutomaticSize.Y
	l.Font = Enum.Font.Code
	l.TextSize = 12
	l.TextWrapped = true
	l.RichText = false
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextYAlignment = Enum.TextYAlignment.Top
	l.TextColor3 = colors[level] or colors.INFO
	l.Text = full
	l.Parent = scroll
	table.insert(queue, l)
	if #queue > MAX_LINES then
		local old = table.remove(queue, 1)
		old:Destroy()
		table.remove(plain, 1)
	end
	task.defer(function()
		scroll.CanvasPosition = Vector2.new(0, 1e7)
	end)
end

local function sep(name)
	log("SEC", "---- " .. name .. " ----")
end

local dragging, dragStart, startPos
bar.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = i.Position
		startPos = main.Position
		i.Changed:Connect(function()
			if i.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)
table.insert(G.RoCDiagConns, UserInputService.InputChanged:Connect(function(i)
	if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
		local d = i.Position - dragStart
		main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
	end
end))

closeBtn.MouseButton1Click:Connect(function()
	for _, c in ipairs(G.RoCDiagConns) do
		pcall(function() c:Disconnect() end)
	end
	gui:Destroy()
end)

clearBtn.MouseButton1Click:Connect(function()
	for _, l in ipairs(queue) do
		l:Destroy()
	end
	queue = {}
	plain = {}
	counts.ERRO = 0
	counts.WARN = 0
	refreshTitle()
end)

copyBtn.MouseButton1Click:Connect(function()
	local clip = api("setclipboard") or api("toclipboard")
	if clip then
		pcall(clip, table.concat(plain, "\n"))
		copyBtn.Text = "Copiado"
		task.delay(1.5, function()
			if copyBtn.Parent then
				copyBtn.Text = "Copiar"
			end
		end)
	else
		log("WARN", "executor sem setclipboard")
	end
end)

local sourceLines = {}

local function trunc(s, n)
	s = s:match("^%s*(.-)%s*$") or s
	if #s > n then
		return s:sub(1, n) .. "..."
	end
	return s
end

local function showContext(n)
	log("INFO", "trecho do arquivo perto da linha " .. n .. ":")
	for i = n - 2, n + 2 do
		if sourceLines[i] then
			log(i == n and "ERRO" or "INFO", (i == n and ">> " or "   ") .. i .. ": " .. trunc(sourceLines[i], 110))
		end
	end
end

local seenErr = {}

local function handleError(msg, trace)
	msg = tostring(msg)
	local key = msg .. tostring(trace or "")
	if seenErr[key] then
		return
	end
	seenErr[key] = true
	log("ERRO", msg)
	if trace and tostring(trace) ~= "" then
		log("INFO", tostring(trace))
	end
	local n = tonumber(msg:match(":(%d+):%s"))
	if n and #sourceLines > 0 then
		showContext(n)
	elseif n then
		log("INFO", "linha do erro: " .. n .. " (coloque " .. TARGET_FILE .. " no workspace para ver o trecho)")
	end
	if msg:find("ClothingBundle") then
		log("DICA", "um bundle usado pelo menu não existe na tabela Bundle; veja BUNDLES SALVOS e ANÁLISE ESTÁTICA")
	end
end

local function checkApis()
	sep("AMBIENTE")
	local names = { "readfile", "writefile", "isfile", "isfolder", "listfiles", "loadstring", "setclipboard", "getcustomasset" }
	for _, n in ipairs(names) do
		if api(n) then
			log("OK", n)
		else
			log("WARN", n .. " indisponível")
		end
	end
end

local function checkFiles()
	sep("PASTAS E ARQUIVOS")
	local isfolder, isfile = api("isfolder"), api("isfile")
	if not (isfolder and isfile) then
		log("ERRO", "executor sem isfolder/isfile")
		return
	end
	local folders = {
		{ "RClothesLerp", "WARN" },
		{ "RClothesLerp/Bundles", "WARN" },
		{ "RClothesContent", "INFO" },
	}
	for _, f in ipairs(folders) do
		local ok, r = pcall(isfolder, f[1])
		if ok and r then
			log("OK", "pasta " .. f[1])
		else
			log(f[2], "pasta ausente: " .. f[1])
		end
	end
	local ok, r = pcall(isfile, "RClothesLerp/BundleLoader.json")
	if ok and r then
		log("OK", "arquivo RClothesLerp/BundleLoader.json")
	else
		log("INFO", "sem RClothesLerp/BundleLoader.json")
	end
	if not (ok and r) then
		return
	end
end

local function checkBundleTable(origin, name, b)
	if type(name) ~= "string" or name == "" then
		log("ERRO", origin .. ": chave inválida (" .. typeof(name) .. ")")
		return
	end
	if type(b) ~= "table" then
		log("ERRO", origin .. ": '" .. name .. "' não é tabela (" .. typeof(b) .. ")")
		return
	end
	if next(b) == nil then
		log("WARN", origin .. ": '" .. name .. "' está vazio")
	end
	if b.ClothingBundle ~= nil and type(b.ClothingBundle) ~= "boolean" then
		log("WARN", origin .. ": '" .. name .. "' ClothingBundle não é boolean (" .. typeof(b.ClothingBundle) .. ")")
	end
	if b.IsPreset ~= nil and type(b.IsPreset) ~= "boolean" then
		log("WARN", origin .. ": '" .. name .. "' IsPreset não é boolean (" .. typeof(b.IsPreset) .. ")")
	end
end

local function decodeFile(path)
	local readfile = api("readfile")
	local okR, raw = pcall(readfile, path)
	if not okR then
		log("ERRO", "não consegui ler " .. path)
		return nil
	end
	local okD, data = pcall(function()
		return HttpService:JSONDecode(raw)
	end)
	if not okD then
		log("ERRO", "JSON inválido em " .. path)
		return nil
	end
	if type(data) ~= "table" then
		log("ERRO", path .. " não contém tabela")
		return nil
	end
	return data
end

local function checkBundleFiles()
	sep("BUNDLES SALVOS")
	local listfiles, readfile, isfile = api("listfiles"), api("readfile"), api("isfile")
	if not (listfiles and readfile and isfile) then
		log("WARN", "sem listfiles/readfile/isfile, pulando")
		return
	end
	local ok, files = pcall(listfiles, "RClothesLerp/Bundles")
	if ok and type(files) == "table" then
		log("INFO", #files .. " arquivo(s) em RClothesLerp/Bundles")
		local seen = {}
		for _, path in ipairs(files) do
			local okF, isf = pcall(isfile, path)
			if okF and isf then
				local data = decodeFile(path)
				if data then
					local nm = data.BundleName
					if type(nm) ~= "string" or nm == "" then
						log("ERRO", path .. " sem BundleName válido")
					else
						if seen[nm] then
							log("WARN", "nome duplicado '" .. nm .. "' em " .. path .. " e " .. seen[nm])
						else
							seen[nm] = path
						end
						checkBundleTable(path, nm, data)
					end
				end
			end
		end
	else
		log("INFO", "RClothesLerp/Bundles não listável")
	end
	local okL, hasLoader = pcall(isfile, "RClothesLerp/BundleLoader.json")
	if okL and hasLoader then
		local data = decodeFile("RClothesLerp/BundleLoader.json")
		if data then
			local n = 0
			for name, b in pairs(data) do
				n += 1
				checkBundleTable("BundleLoader.json", name, b)
			end
			log("INFO", n .. " bundle(s) em BundleLoader.json")
		end
	end
end

local function scanSource()
	sep("ANÁLISE ESTÁTICA")
	local found = 0
	for ln, line in ipairs(sourceLines) do
		if line:find("Bundle%[[^%]]+%]%.ClothingBundle") or line:find("Bundle%[[^%]]+%]%.IsPreset") then
			found += 1
			log("WARN", "linha " .. ln .. " lê campo sem checar nil: " .. trunc(line, 90))
		end
	end
	log("INFO", found .. " ponto(s) de risco encontrados")
end

local function runTarget(src)
	local ls = api("loadstring")
	if not ls then
		log("ERRO", "loadstring indisponível")
		return
	end
	local f, cerr = ls(src, "=RoC")
	if not f then
		handleError("sintaxe: " .. tostring(cerr))
		return
	end
	log("INFO", "executando " .. TARGET_FILE)
	task.spawn(function()
		local ok, err = xpcall(f, function(e)
			return debug.traceback(tostring(e), 2)
		end)
		if ok then
			log("OK", "execução terminou sem erro propagado")
		else
			handleError(err)
		end
	end)
end

local function isRelevant(msg, mtype)
	if msg:find("erro ao iniciar") or msg:find("attempt to") then
		return true
	end
	if mtype == Enum.MessageType.MessageError and (msg:find("RoC") or msg:find("RClothes")) then
		return true
	end
	return false
end

refreshTitle()
checkApis()
checkFiles()
checkBundleFiles()

local readfile, isfile = api("readfile"), api("isfile")
local src
if readfile and isfile then
	local ok, exists = pcall(isfile, TARGET_FILE)
	if ok and exists then
		local okR, raw = pcall(readfile, TARGET_FILE)
		if okR then
			src = raw
		end
	end
end

if src then
	for line in (src .. "\n"):gmatch("(.-)\n") do
		table.insert(sourceLines, line)
	end
	log("OK", TARGET_FILE .. " carregado: " .. #sourceLines .. " linhas")
	scanSource()
else
	sep("ARQUIVO ALVO")
	log("WARN", TARGET_FILE .. " não encontrado no workspace, só vou escutar erros")
end

sep("ERROS")

local okH, history = pcall(function()
	return LogService:GetLogHistory()
end)
if okH and type(history) == "table" then
	for _, entry in ipairs(history) do
		local m = tostring(entry.message)
		if isRelevant(m, entry.messageType) then
			handleError(m)
		end
	end
end

table.insert(G.RoCDiagConns, LogService.MessageOut:Connect(function(m, t)
	if isRelevant(m, t) then
		handleError(m)
	end
end))

table.insert(G.RoCDiagConns, ScriptContext.Error:Connect(function(m, trace)
	if tostring(m):find("RoC") or tostring(m):find("ClothingBundle") or tostring(m):find("RClothes") then
		handleError(m, trace)
	end
end))

if src and RUN_TARGET then
	runTarget(src)
else
	log("INFO", "aguardando erros, execute o script RoC agora")
end
