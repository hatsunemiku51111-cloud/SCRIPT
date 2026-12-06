--[[
  CATALAGO v5.30 (MENU DE PACK: removidos o card de preview do boneco e os botoes de play das animacoes; packs de animacao nao mostram mais a linha Proporcoes) / v5.29 (EMOTES: botao + da roleta agora fica ABAIXO da estrela do favorito; o play do card vira PAUSE (duas barrinhas) enquanto aquele emote toca; PREVIEW: o "Meu avatar" volta a espelhar o personagem em tempo real mesmo quando o clone diverge do vivo (casa as pecas pelo caminho de nomes); o boneco do preview de pack agora e um clone do SEU avatar (mesmo metodo do "Meu avatar"), com descricao so como reserva) / v5.28 (MENU DE BUNDLE/PACK: cada parte da bundle ganha um card com a imagem; pack de animacao ganha preview do boneco fazendo a animacao, com botao de play em cada linha) / (ROLETA: botao fixo ao lado da pilula do catalogo minimizado; abrir = botoes voam de pontos aleatorios da tela e formam a roda em 0.3s; fechar = gira em espiral e some em 0.2s; removidos Editar/Tecla/Botao; icone novo desenhado com frames, sem fundo) / v5.27 (ROLETA DE EMOTES: ate 10 emotes escolhidos no catalogo pelo botao +/-, abre com a tecla B ou botao redondo, salva em CATALAGO/emotewheel.json) / v5.26 (MODO SO SKINS: escolhendo "Skins salvas" o catalogo nao abre por tras, nao aparece botao dele e o respawn so remonta o que estava aberto; abre pelo /CTopen) / v5.25 (SKINS SALVAS SIMPLES: abre, toca na skin e pronto; sem botoes Usar/Desequipar nem rodape) / v5.24 (COPIAR AVATAR agora traz TUDO: tambem altura, largura, profundidade, cabeca, tipo e proporcao do corpo) / v5.23 (TIPO DE CORPO NO CLIENTE: o triangulo Classico/Esguio/Normal agora muda mesmo o corpo, usando so client-side) / v5.22 (PACK DE ANIMACAO EXCLUSIVO: as animacoes originais substituidas sao paradas, sem mistura na visao dos outros) / v5.21 (ITENS: mostra os itens do seu avatar real do Roblox para remover) / v5.20 (FIX: desequipar item deixava ele no boneco; agora o item e achado pelo proprio ID, nao pelo tipo do acessorio) / v5.19 (PREVIEW INCREMENTAL: o "Meu avatar" so tira/poe os itens que mudaram, sem clonar o personagem de novo) / v5.18 (APPLY INCREMENTAL: ao equipar/tirar acessorio ou roupa Classic so o que saiu/entrou e atualizado, sem refazer o boneco inteiro => sem congelar) / v5.17 (TELA 3D REFEITA: moldura de metal, luz de borda neon, scanner, cantoneiras que trocam de cor, halo que respira, sombra suave e particulas; a tela continua plana e todas as animacoes levam a moldura junto) / v5.16 (ENGRENAGEM REFEITA: painel organizado em Modo / Funcoes / Info, uma linha por funcao, status ao vivo do relay e do script) / v5.15 (skin compartilhada via relay WebSocket) / v5.14 (respawn: removidas as 2 rodadas extras de reaplicacao; uma unica aplicacao certeira apos o jogo estabilizar) / v5.13 (vigia dos itens nao age com o personagem morto) / v5.12 (respawn: espera o jogo estabilizar a aparencia antes de aplicar a skin; log [CAT respawn]) / v5.11 (VIGIA DOS ITENS: restaura a solda dos itens quando outro script os desloca; interruptor em Configuracoes) / v5.10d (animKind: leitor novo + fallback no antigo quando nao reconhece o formato; log [CAT anim] de aplicada/ignorada) / v5.10c (animKind nao destroi mais o clip lido) / v5.10b (animKind sem o aviso de KeyframeSequenceProvider deprecado; tela 3D passa a ficar atras do boneco) / v5.10 (preview "Meu avatar" NASCE na barra lateral, abaixo de PRESETS (continua movel e redimensionavel)) / v5.9 (TUDO no modo 3D no mapa: menu de bundle/pack, balao dos sliders, tutorial, configuracoes, quick menu de skins e launcher agora aparecem NA tela 3D; arrastos (janela do preview, sliders do EDIT, cor da pele, seletores) usam o ponto do canvas sob o mouse via raio da camera) / v5.6 (TUTORIAL atualizado: passo da engrenagem/modo 3D no mapa, minimizar animado, 'novidades' versao 3) / v5.5 (MINIMIZAR no modo 3D: a tela do mapa encolhe e VOA ate a pilula na tela) / v5.4 (transicao ANIMADA entre o modo 2D na tela e o modo 3D no mapa, nos dois sentidos) / v5.3 (engrenagem CONFIG: modo CATALAGO na tela OU 3D no mapa) / v4.1 (botao COMPRAR dentro do menu de bundle/pack + tutorial atualizado: passos novos e 'novidades' para quem ja viu o tutorial) / v4.0 (menu de bundle/pack REFEITO: cabecalho com miniatura, linhas com interruptor, grupos com marcar/limpar, estado equipado, carregando animado, rodape com status) / v3.11 (removida a opcao 'Cores do corpo' do menu de bundle/pack) / v3.10 (COMPRAR: toque na etiqueta de preco abre o prompt oficial) / v3.9 (PRECO nos cards) / v3.8b (TUTORIAL na primeira vez: ver ou pular, destaque em cada funcao, botao Proximo apos 2s, flag em writefile) / v3.7 (pilula VERTICAL em LEFT/RIGHT, horizontal em TOP/BOTTOM; removido o botao hide duplicado) / v3.6 (botao MINIMIZAR: janela vira uma pilula pequena, 4 posicoes fixas) / v3.5 (EDIT mostra o nome real do item) / v3.4 (EDIT: edicoes salvas no preset, passo fino, miniatura 3D + busca) / v3.3 (EDIT com sliders) / v3.2 (interruptor animacao do rosto) / v3.1 (so cabeca dinamica) / v3.0 (bundle fiel: tipo/proporcao + cores do outfit) / v2.8 - 3D Flat + animacoes + preview ao vivo + favoritos + filtros + bundle completa  (Luau, executor)
  Cliente apenas (visual local). Tecla RightControl esconde/mostra.
  Pasta de dados no workspace do executor: CATALAGO/presets/<nome>.json
  NAO testado em executor real: ver status na conversa.
]]

local Players       = game:GetService("Players")
local HttpService   = game:GetService("HttpService")
local UIS           = game:GetService("UserInputService")
local RunService    = game:GetService("RunService")
local TweenService  = game:GetService("TweenService")
local AES           = game:GetService("AvatarEditorService")
local MPS           = game:GetService("MarketplaceService")
local AssetService  = game:GetService("AssetService")
local LP            = Players.LocalPlayer

local genv = (getgenv and getgenv()) or _G
if genv.__CATALAGO_UNLOAD then pcall(genv.__CATALAGO_UNLOAD) end

---------------------------------------------------------------- util
local conns = {}
local function track(c) conns[#conns + 1] = c return c end

local function mk(cls, props, parent)
    local o = Instance.new(cls)
    for k, v in pairs(props or {}) do o[k] = v end
    if parent then o.Parent = parent end
    return o
end

local function deepcopy(t)
    if type(t) ~= "table" then return t end
    local r = {}
    for k, v in pairs(t) do r[k] = deepcopy(v) end
    return r
end

local function getHum()
    local c = LP.Character
    return c and c:FindFirstChildOfClass("Humanoid"), c
end

---------------------------------------------------------------- filesystem
local FS_OK = type(writefile) == "function" and type(readfile) == "function"
    and type(isfolder) == "function" and type(makefolder) == "function"
    and type(listfiles) == "function" and type(delfile) == "function"
local ROOT, PRESETS = "CATALAGO", "CATALAGO/presets"
if FS_OK then
    pcall(function()
        if not isfolder(ROOT) then makefolder(ROOT) end
        if not isfolder(PRESETS) then makefolder(PRESETS) end
    end)
end

---------------------------------------------------------------- dados
local ANIM_TYPE = { [48] = "ClimbAnimation", [50] = "FallAnimation", [51] = "IdleAnimation",
    [52] = "JumpAnimation", [53] = "RunAnimation", [54] = "SwimAnimation", [55] = "WalkAnimation" }
local ANIM_LABEL = { ClimbAnimation = "Escalar", FallAnimation = "Queda", IdleAnimation = "Parado",
    JumpAnimation = "Pulo", RunAnimation = "Correr", SwimAnimation = "Nadar", WalkAnimation = "Andar" }
local BODY_LABEL = { Head = "Cabeça", Face = "Rosto", Torso = "Torso", RightArm = "Braço dir.",
    LeftArm = "Braço esq.", LeftLeg = "Perna esq.", RightLeg = "Perna dir." }
local BODY_TYPE = { [17] = "Head", [18] = "Face", [27] = "Torso", [28] = "RightArm",
    [29] = "LeftArm", [30] = "LeftLeg", [31] = "RightLeg", [79] = "Head" }
local LAYERED = { TShirt = true, Shirt = true, Pants = true, Jacket = true, Sweater = true,
    Shorts = true, LeftShoe = true, RightShoe = true, DressSkirt = true }

-- asset = Enum.AvatarAssetType, acc = Enum.AccessoryType (lista), prop = propriedade do HumanoidDescription
local TABS = {
    { id = "acc", title = "Acessórios", cats = {
        { title = "Chapéu",  asset = "Hat",               acc = "Hat" },
        { title = "Rosto",   asset = "FaceAccessory",     acc = "Face" },
        { title = "Pescoço", asset = "NeckAccessory",     acc = "Neck" },
        { title = "Ombros",  asset = "ShoulderAccessory", acc = "Shoulder" },
        { title = "Costas",  asset = "BackAccessory",     acc = "Back" },
        { title = "Frente",  asset = "FrontAccessory",    acc = "Front" },
        { title = "Cintura", asset = "WaistAccessory",    acc = "Waist" },
    } },
    { id = "body", title = "Body", cats = {
        { title = "Rostos Dinâmicos", asset = "DynamicHead",   prop = "Head", dynhead = true },
        { title = "Cabelos",          asset = "HairAccessory", acc = "Hair" },
        { title = "Pele",             skin = true },
        { title = "Avatar",           bundle = "BodyParts",    special = "avatar" },
        { title = "Construir",        build = true },
    } },
    { id = "clothes", title = "Roupas", cats = {
        { title = "Camisa Classic",    asset = "Shirt",  prop = "Shirt" },
        { title = "T-Shirt Classic",   asset = "TShirt", prop = "GraphicTShirt" },
        { title = "Calça Classic",     asset = "Pants",  prop = "Pants" },
        { title = "T-Shirt 3D",        asset = "TShirtAccessory",    acc = "TShirt" },
        { title = "Camisa 3D",         asset = "ShirtAccessory",     acc = "Shirt" },
        { title = "Calça 3D",          asset = "PantsAccessory",     acc = "Pants" },
        { title = "Jaqueta 3D",        asset = "JacketAccessory",    acc = "Jacket" },
        { title = "Suéter 3D",         asset = "SweaterAccessory",   acc = "Sweater" },
        { title = "Shorts 3D",         asset = "ShortsAccessory",    acc = "Shorts" },
        { title = "Vestido/Saia 3D",   asset = "DressSkirtAccessory", acc = "DressSkirt" },
        { title = "Sapato Esq. 3D",    asset = "LeftShoeAccessory",  acc = "LeftShoe" },
        { title = "Sapato Dir. 3D",    asset = "RightShoeAccessory", acc = "RightShoe" },
    } },
    { id = "emotes", title = "Emotes / Packs", cats = {
        { title = "Emotes",             asset = "EmoteAnimation", emote = true },
        { title = "Packs de Animação",  bundle = "Animations",    animpack = true },
    } },
    { id = "favs", title = "Favoritos", cats = {
        { title = "Todos",        favs = true },
        { title = "Acessórios",   favs = true, group = "acc" },
        { title = "Body",         favs = true, group = "body" },
        { title = "Roupas",       favs = true, group = "clothes" },
        { title = "Emotes/Packs", favs = true, group = "emotes" },
    } },
    { id = "presets", title = "PRESETS" },
}

---------------------------------------------------------------- estado
local function emptyState() return { acc = {}, prop = {}, emotes = {}, colors = {}, scale = {}, accEdit = {} } end
local state = emptyState()
local active = false            -- reaplica sempre enquanto true
local equippedPreset = nil
local bundleCache = {}
local notify

-- Humanoid:ApplyDescription so funciona no servidor. Este motor aplica TUDO localmente no cliente:
-- carrega os assets (game:GetObjects), guarda em cache e monta o visual no seu personagem.
local ANIM_MAP = {
    IdleAnimation  = { { "idle", "Animation1" }, { "idle", "Animation2" } },
    WalkAnimation  = { { "walk", "WalkAnim" } },
    RunAnimation   = { { "run", "RunAnim" } },
    JumpAnimation  = { { "jump", "JumpAnim" } },
    FallAnimation  = { { "fall", "FallAnim" } },
    ClimbAnimation = { { "climb", "ClimbAnim" } },
    SwimAnimation  = { { "swim", "Swim" } },
}
local BODY_PARTS = { "Head", "UpperTorso", "LowerTorso", "LeftUpperArm", "LeftLowerArm", "LeftHand",
    "RightUpperArm", "RightLowerArm", "RightHand", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot",
    "RightUpperLeg", "RightLowerLeg", "RightFoot" }
local BODY_SET = {}
for _, n in ipairs(BODY_PARTS) do BODY_SET[n] = true end
local COLOR_KEYS = { "HeadColor", "LeftArmColor", "RightArmColor", "TorsoColor", "LeftLegColor", "RightLegColor" }
local DESC_PROPS = { "Shirt", "Pants", "GraphicTShirt", "Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg",
    "IdleAnimation", "WalkAnimation", "RunAnimation", "JumpAnimation", "FallAnimation", "ClimbAnimation", "SwimAnimation" }

-- v2.8: extensoes (bundle completa, escala do corpo, animacao facial). Tudo fica em UMA tabela porque o arquivo
-- ja esta perto do limite de 200 locals do Luau: nao crie novos locals de topo.
local XT = {
    SCALE_ORDER = { "Height", "Width", "Depth", "Head", "BodyType", "Proportion" },
    -- nome do NumberValue no Humanoid
    SCALE_VALUE = { Height = "BodyHeightScale", Width = "BodyWidthScale", Depth = "BodyDepthScale",
        Head = "HeadScale", BodyType = "BodyTypeScale", Proportion = "BodyProportionScale" },
    -- nome da propriedade no HumanoidDescription
    SCALE_DESC = { Height = "HeightScale", Width = "WidthScale", Depth = "DepthScale",
        Head = "HeadScale", BodyType = "BodyTypeScale", Proportion = "ProportionScale" },
    SCALE_SHORT = { Height = "Alt", Width = "Larg", Depth = "Prof", Head = "Cab", BodyType = "Tipo", Proportion = "Prop" },
    outfitOf = {}, outfitCache = {},
    items = { names = {}, rows = {}, fetching = {}, mode = "skins" },   -- v3.6: aba ITENS (dentro de PRESETS)
    toastOn = false,     -- v3.7: true => volta o aviso (toast) que sobe embaixo da tela
    statusOn = false,    -- v3.7: true => volta a linha de status embaixo do catalogo ("N itens carregados", erros de busca)
    pvDebug = false,     -- v3.3: true => imprime modo do apply (none/colors/anims/full) e tempo de cada rebuild do preview
    faceAnimOn = false,   -- v3.2: interruptor das animacoes do rosto dinamico (ligado por padrao)
    emotePlayingId = nil, -- v5.29: id do emote tocando agora (nil = nenhum); os cards escutam por XT.emoteOnChange
    emoteFns = {},
}
-- v5.29: avisa os cards quando o emote tocando muda (play <-> pause). Funcao que devolve false = card destruido, sai da lista.
XT.emoteOnChange = function(f) XT.emoteFns[#XT.emoteFns + 1] = f end
XT.emoteSet = function(id)
    XT.emotePlayingId = id
    for i = #XT.emoteFns, 1, -1 do
        local ok, alive = pcall(XT.emoteFns[i])
        if not ok or alive == false then table.remove(XT.emoteFns, i) end
    end
end
-- AssetTypeId da animacao facial: lido do enum em runtime (nao fixo no codigo). nil se este cliente nao tiver o enum.
do
    local okE, v = pcall(function() return Enum.AssetType.MoodAnimation.Value end)
    if okE and type(v) == "number" then XT.MOOD_TYPE = v end
end
---------------------------------------------------------------- v5.11: VIGIA DOS ITENS
-- Outro script que mexa na solda (Part0/Part1/C0/C1) de um item do CATALAGO desloca o item: a solda guarda CFrames fixos.
-- O vigia guarda a posicao "certa" de cada item (acessorio com atributo CAT_ITEM, so no seu personagem) e a restaura quando
-- algo externo a muda. Tudo que o PROPRIO script escreve na solda (escala, aba EDIT, edicoes salvas, solda nova) chama
-- XT.guardSnap logo depois da escrita, e isso vira a nova posicao certa. A checagem roda em task.defer (depois da thread que
-- escreveu), entao o snapshot proprio sempre chega antes. Anti-briga: mais de 6 restauracoes em 1,5s num item = outro script
-- reescreve em loop => vigia pausado 4s nesse item. NAO testado no jogo. Sem locals de topo (limite de 200): tudo em XT.
XT.guard = { recs = {}, char = nil, cconn = nil }

XT.guardOn = function()
    return not (XT.cfg and XT.cfg.guard == false)
end

XT.cfEq = function(a, b)
    local ca, cb = { a:GetComponents() }, { b:GetComponents() }
    for i = 1, 12 do
        if math.abs(ca[i] - cb[i]) > 1e-4 then return false end
    end
    return true
end

-- joint principal do Handle (mesma regra da aba EDIT e do scaleAccessories: primeiro JointInstance filho do Handle)
XT.guardJoint = function(h)
    for _, c in ipairs(h:GetChildren()) do
        if c:IsA("JointInstance") then return c end
    end
    return nil
end

XT.guardDrop = function(acc)
    local G = XT.guard
    local r = G.recs[acc]
    if not r then return end
    G.recs[acc] = nil
    for _, c in ipairs(r.conns) do pcall(function() c:Disconnect() end) end
    for _, c in ipairs(r.jconns) do pcall(function() c:Disconnect() end) end
end

XT.guardClear = function()
    local G = XT.guard
    if G.cconn then pcall(function() G.cconn:Disconnect() end) G.cconn = nil end
    for acc in pairs(table.clone(G.recs)) do XT.guardDrop(acc) end
    G.char = nil
end

XT.guardSchedule = function(acc)
    local r = XT.guard.recs[acc]
    if not r or r.pending then return end
    r.pending = true
    task.defer(XT.guardCheck, acc)
end

XT.guardBindJoint = function(acc, r, w)
    for _, c in ipairs(r.jconns) do pcall(function() c:Disconnect() end) end
    r.jconns = {}
    r.j = w
    local function hit() XT.guardSchedule(acc) end
    for _, prop in ipairs({ "C0", "C1", "Part0", "Part1" }) do
        r.jconns[#r.jconns + 1] = w:GetPropertyChangedSignal(prop):Connect(hit)
    end
    r.jconns[#r.jconns + 1] = w.AncestryChanged:Connect(hit)
end

XT.guardBindAcc = function(acc, r)
    local function hit(ch) if ch:IsA("JointInstance") then XT.guardSchedule(acc) end end
    r.conns[#r.conns + 1] = r.h.ChildAdded:Connect(hit)
    r.conns[#r.conns + 1] = r.h.ChildRemoved:Connect(hit)
    r.conns[#r.conns + 1] = acc.AncestryChanged:Connect(function()
        if acc.Parent ~= XT.guard.char then XT.guardDrop(acc) end
    end)
end

-- "register or refresh": w = solda do Handle de um acessorio CAT_ITEM do seu personagem; grava os valores atuais como os certos
XT.guardSnap = function(w)
    if typeof(w) ~= "Instance" or not w:IsA("JointInstance") then return end
    local h = w.Parent
    local acc = h and h.Parent
    if not (h and h:IsA("BasePart") and acc and acc:IsA("Accessory") and acc:GetAttribute("CAT_ITEM")) then return end
    local G = XT.guard
    if not G.char or acc.Parent ~= G.char then return end   -- preview e modelos fora do personagem ficam de fora
    if not (w.Part0 and w.Part1) then return end            -- solda ainda sem alvo: nao e uma posicao valida
    local r = G.recs[acc]
    if not r then
        r = { conns = {}, jconns = {}, hist = {}, mute = 0, pending = false, h = h }
        G.recs[acc] = r
        XT.guardBindAcc(acc, r)
    end
    r.name, r.class = w.Name, w.ClassName
    r.p0, r.p1, r.c0, r.c1 = w.Part0, w.Part1, w.C0, w.C1
    if r.j ~= w then XT.guardBindJoint(acc, r, w) end
end

XT.guardCheck = function(acc)
    local G = XT.guard
    local r = G.recs[acc]
    if not r then return end
    r.pending = false
    local char, h = G.char, r.h
    if not (XT.guardOn() and char and char.Parent and acc.Parent == char and h.Parent == acc) then return end
    -- personagem morrendo/morto: o motor quebra as juntas de proposito (BreakJointsOnDeath/ragdoll); nao brigar com isso
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 or hum:GetState() == Enum.HumanoidStateType.Dead then r.hist = {} return end
    local now = os.clock()
    if now < r.mute then return end
    local p0, p1 = r.p0, r.p1
    -- alvo da solda sumiu ou saiu do personagem (peca trocada/respawn): nao inventa, deixa como esta
    if not (p0.Parent and p1.Parent and p0:IsDescendantOf(char) and p1:IsDescendantOf(char)) then return end
    local j = XT.guardJoint(h)
    local bad = (j == nil) or j.Part0 ~= p0 or j.Part1 ~= p1 or not XT.cfEq(j.C0, r.c0) or not XT.cfEq(j.C1, r.c1)
    if not bad then
        if j ~= r.j then XT.guardBindJoint(acc, r, j) end
        return
    end
    local hist = r.hist
    hist[#hist + 1] = now
    while #hist > 0 and now - hist[1] > 1.5 do table.remove(hist, 1) end
    if #hist > 6 then
        r.hist = {}
        r.mute = now + 4
        warn(("[CAT guard] %s: outro script reescreve a solda em loop; vigia pausado 4s neste item"):format(acc.Name))
        task.delay(4.05, XT.guardSchedule, acc)
        return
    end
    if j then
        pcall(function() j.Part0, j.Part1, j.C0, j.C1 = p0, p1, r.c0, r.c1 end)
    else
        -- solda apagada por outro script: recria com os valores guardados
        local ok, nj = pcall(Instance.new, r.class)
        if not ok then return end
        nj.Name = r.name
        pcall(function() nj.Part0, nj.Part1, nj.C0, nj.C1 = p0, p1, r.c0, r.c1 end)
        nj.Parent = h
        j = nj
    end
    if j ~= r.j then XT.guardBindJoint(acc, r, j) end
end

-- registra os itens CAT_ITEM que ainda nao tem registro (item restaurado pelo motor, solda que nasceu depois, etc.). Idempotente
XT.guardScan = function(char)
    local G = XT.guard
    if G.char ~= char then return end
    for _, acc in ipairs(char:GetChildren()) do
        if acc:IsA("Accessory") and acc:GetAttribute("CAT_ITEM") and not G.recs[acc] then
            local h = acc:FindFirstChild("Handle")
            local j = h and h:IsA("BasePart") and XT.guardJoint(h)
            if j then XT.guardSnap(j) end
        end
    end
end

XT.guardAttach = function(char)
    XT.guardClear()
    local G = XT.guard
    G.char = char
    G.cconn = char.ChildAdded:Connect(function(ch)
        if not ch:IsA("Accessory") then return end
        for _, d in ipairs({ 0.3, 1.2, 3 }) do task.delay(d, XT.guardScan, char) end
    end)
    XT.guardScan(char)
end

XT.scaleOk = function(key, v)
    if type(v) ~= "number" or v ~= v then return false end
    if key == "BodyType" or key == "Proportion" then return v >= 0 and v <= 1 end
    return v >= 0.05 and v <= 10
end
XT.sameScale = function(a, b)
    if type(a) ~= "table" or type(b) ~= "table" or next(b) == nil then return false end
    for k, v in pairs(b) do
        if type(a[k]) ~= "number" or math.abs(a[k] - v) > 1e-4 then return false end
    end
    return true
end
XT.sameColors = function(a, b)
    if type(a) ~= "table" or type(b) ~= "table" or next(b) == nil then return false end
    for k, v in pairs(b) do
        local x = a[k]
        if type(x) ~= "table" then return false end
        for i = 1, 3 do if math.abs((x[i] or -1) - v[i]) > 1e-3 then return false end end
    end
    return true
end
XT.scaleText = function(t)
    local parts = {}
    for _, key in ipairs(XT.SCALE_ORDER) do
        if t[key] then parts[#parts + 1] = ("%s %.2f"):format(XT.SCALE_SHORT[key], t[key]) end
    end
    return table.concat(parts, " · ")
end

-- v2.9: escala EFETIVA (o que o script aplicou). So vale para o personagem real; clones de preview leem o Humanoid.
XT.KEY_OF = {}
for k, vn in pairs(XT.SCALE_VALUE) do XT.KEY_OF[vn] = k end
XT.nv = function(model, hum, valueName)
    local key = XT.KEY_OF[valueName]
    if XT.eff and key and XT.eff[key] and model == LP.Character then return XT.eff[key] end
    local x = hum and hum:FindFirstChild(valueName)
    return (x and x:IsA("NumberValue") and x.Value) or 1
end
XT.mulV = function(a, b) return Vector3.new(a.X * b.X, a.Y * b.Y, a.Z * b.Z) end
XT.vecFor = function(name, f)
    local v
    if name == "Head" then v = Vector3.new(f.Head, f.Head, f.Head)
    else v = Vector3.new(f.Width, f.Height, f.Depth) end
    -- v5.23: tipo de corpo = razao de tamanho por parte (calculada em XT.btCalc); nil => sem efeito
    local r = XT.btRatio and XT.btRatio[name]
    if r then v = Vector3.new(v.X * r.X, v.Y * r.Y, v.Z * r.Z) end
    return v
end
XT.scaleCF = function(cf, v) return CFrame.new(XT.mulV(cf.Position, v)) * (cf - cf.Position) end

-- ===== carregamento + cache de assets =====
local assetCache, assetLoading = {}, {}
local function loadAsset(id)
    if assetCache[id] ~= nil then return assetCache[id] or nil end
    if assetLoading[id] then
        local t0 = os.clock()
        while assetLoading[id] and os.clock() - t0 < 20 do task.wait() end
        return assetCache[id] or nil
    end
    assetLoading[id] = true
    local obj
    local ok, res = pcall(function() return game:GetObjects("rbxassetid://" .. id) end)
    if ok and type(res) == "table" and #res > 0 then
        obj = res
    else
        local ok2, m = pcall(function() return game:GetService("InsertService"):LoadAsset(id) end)
        if ok2 and m then obj = m:GetChildren() end
    end
    assetCache[id] = obj or false
    assetLoading[id] = nil
    return obj
end

local function findFirst(list, class)
    for _, inst in ipairs(list) do
        if inst:IsA(class) then return inst end
        local d = inst:FindFirstChildWhichIsA(class, true)
        if d then return d end
    end
end

local function collectIds(st)
    local ids, seen = {}, {}
    local function add(id)
        if type(id) == "number" and id > 0 and not seen[id] then seen[id] = true ids[#ids + 1] = id end
    end
    for _, l in pairs(st.acc) do for _, id in ipairs(l) do add(id) end end
    -- FIX: animacoes tambem precisam ser carregadas (o asset do pack NAO e o AnimationId real)
    for _, v in pairs(st.prop) do add(v) end
    return ids
end

-- FIX packs: o ID do item do catalogo e um "pacote"; o AnimationId real fica dentro do asset (Animation1/Animation2/WalkAnim...)
local function resolveAnimId(id, index)
    local list = assetCache[id]
    if not list then return "rbxassetid://" .. id end
    local anims = {}
    for _, inst in ipairs(list) do
        if inst:IsA("Animation") then anims[#anims + 1] = inst end
        for _, d in ipairs(inst:GetDescendants()) do
            if d:IsA("Animation") then anims[#anims + 1] = d end
        end
    end
    if #anims == 0 then return "rbxassetid://" .. id end
    table.sort(anims, function(a, b) return a.Name < b.Name end)
    local pick = anims[index] or anims[1]
    local aid = pick.AnimationId
    if aid == nil or aid == "" then return "rbxassetid://" .. id end
    return aid
end

local function preload(ids)
    local pending = 0
    for _, id in ipairs(ids) do
        if assetCache[id] == nil then
            pending += 1
            task.spawn(function() loadAsset(id) pending -= 1 end)
        end
    end
    local t0 = os.clock()
    while pending > 0 and os.clock() - t0 < 25 do task.wait() end
end

-- ===== original do personagem =====
local orig = nil
local lastAnimSig = ""

local function isTracked(ch)
    return ch:IsA("Accessory") or ch:IsA("Shirt") or ch:IsA("Pants") or ch:IsA("ShirtGraphic")
end

local function animNode(model, path)
    local a = model:FindFirstChild("Animate")
    local f = a and a:FindFirstChild(path[1])
    return f and f:FindFirstChild(path[2])
end

local function takeOriginal(char)
    local o = { items = {}, parts = {}, anim = {} }
    for _, ch in ipairs(char:GetChildren()) do
        if isTracked(ch) then
            local ok, cl = pcall(function() return ch:Clone() end)
            if ok and cl then o.items[#o.items + 1] = cl end
        end
    end
    for _, n in ipairs(BODY_PARTS) do
        local p = char:FindFirstChild(n)
        if p and p:IsA("BasePart") then
            local ok, cl = pcall(function() return p:Clone() end)
            if ok and cl then o.parts[n] = cl end
        end
    end
    local rp = char:FindFirstChild("HumanoidRootPart")
    if rp and rp:IsA("BasePart") then
        local ok, cl = pcall(function() return rp:Clone() end)
        if ok and cl then o.root = cl end
    end
    o.joints = {}
    for _, j in ipairs(char:GetDescendants()) do
        if j:IsA("Motor6D") and j.Part0 and j.Part1 and j.Part0.Parent == char and j.Part1.Parent == char then
            o.joints[j] = { j.C0, j.C1 }
        end
    end
    local hum1 = char:FindFirstChildOfClass("Humanoid")
    o.hip = hum1 and hum1.HipHeight or nil
    local bc = char:FindFirstChildOfClass("BodyColors")
    if bc then o.colors = bc:Clone() end
    local head = char:FindFirstChild("Head")
    local fd = head and head:FindFirstChild("face")
    if fd then o.face = fd:Clone() end
    for prop, paths in pairs(ANIM_MAP) do
        for i, path in ipairs(paths) do
            local n = animNode(char, path)
            if n then o.anim[prop .. i] = n.AnimationId end
        end
    end
    o.scale = {}
    local hum0 = char:FindFirstChildOfClass("Humanoid")
    for key, vn in pairs(XT.SCALE_VALUE) do
        local nv = hum0 and hum0:FindFirstChild(vn)
        if nv and nv:IsA("NumberValue") then o.scale[key] = nv.Value end
    end
    orig = o
    lastAnimSig = ""
    XT.lastApplied = nil   -- v3.3: personagem/original novo => proximo apply e completo
end

-- v2.8/v2.9: ESCALA do corpo. bodyMetric = soma do tamanho das partes, usada para medir antes/depois.
XT.bodyMetric = function(model)
    local sum = 0
    for _, n in ipairs(BODY_PARTS) do
        local p = model:FindFirstChild(n)
        if p and p:IsA("BasePart") then sum += p.Size.Magnitude end
    end
    return sum
end

-- v5.23: TIPO DE CORPO (Classico / Esguio / Normal) so no cliente.
-- O cliente nao troca BodyTypeScale/ProportionScale do personagem real, mas Players:CreateHumanoidModelFromDescription monta
-- um R15 de referencia JA com esse tipo/proporcao. Medimos o tamanho de cada parte nesse modelo (cache por tipo|proporcao) e
-- usamos a RAZAO entre o tipo desejado e o tipo original do personagem como fator extra de escala por parte (XT.btRatio).
-- Assim o resto do pipeline (Size, Attachments, Motor6D, HipHeight, acessorios) continua igual e idempotente.
XT.btRef = {}
XT.btSizes = function(bt, pr)
    local key = ("%.3f|%.3f"):format(bt, pr)
    local c = XT.btRef[key]
    if c ~= nil then return c or nil end
    local out = false
    pcall(function()
        local d = Instance.new("HumanoidDescription")
        d.HeightScale, d.WidthScale, d.DepthScale, d.HeadScale = 1, 1, 1, 1
        d.BodyTypeScale = bt
        d.ProportionScale = pr
        local m
        local ok1, r1 = pcall(function()
            return Players:CreateHumanoidModelFromDescription(d, Enum.HumanoidRigType.R15, Enum.AssetTypeVerification.Always)
        end)
        if ok1 and r1 then m = r1 else m = Players:CreateHumanoidModelFromDescription(d, Enum.HumanoidRigType.R15) end
        local t = {}
        for _, n in ipairs(BODY_PARTS) do
            local part = m:FindFirstChild(n)
            if part and part:IsA("BasePart") then t[n] = part.Size end
        end
        local h = m:FindFirstChildOfClass("Humanoid")
        t.__hip = h and h.HipHeight or nil
        m:Destroy()
        if next(t) then out = t end
    end)
    XT.btRef[key] = out
    return out or nil
end

-- devolve ratio (tabela nome -> Vector3), hipRatio, nota. ratio nil => tipo/proporcao iguais aos originais
XT.btCalc = function(want)
    local o = orig and orig.scale or {}
    local ob = XT.scaleOk("BodyType", o.BodyType) and o.BodyType or 0
    local op = XT.scaleOk("Proportion", o.Proportion) and o.Proportion or 0
    local wb = XT.scaleOk("BodyType", want.BodyType) and want.BodyType or ob
    local wp = XT.scaleOk("Proportion", want.Proportion) and want.Proportion or op
    if math.abs(wb - ob) < 1e-3 and math.abs(wp - op) < 1e-3 then return nil, 1, nil end
    local refN, refO = XT.btSizes(wb, wp), XT.btSizes(ob, op)
    if not refN or not refO then return nil, 1, "Tipo de corpo: o Roblox não montou o corpo de referência" end
    local ratio, any = {}, false
    for _, n in ipairs(BODY_PARTS) do
        local a, b = refN[n], refO[n]
        if a and b and b.X > 1e-3 and b.Y > 1e-3 and b.Z > 1e-3 then
            local r = Vector3.new(a.X / b.X, a.Y / b.Y, a.Z / b.Z)
            ratio[n] = r
            if math.abs(r.X - 1) > 1e-3 or math.abs(r.Y - 1) > 1e-3 or math.abs(r.Z - 1) > 1e-3 then any = true end
        end
    end
    if not any then return nil, 1, "Tipo de corpo: sem diferença de tamanho entre os tipos neste personagem" end
    local hip = 1
    if refN.__hip and refO.__hip and refO.__hip > 1e-3 then hip = refN.__hip / refO.__hip end
    return ratio, hip, nil
end

-- v2.9: ESCALA MANUAL (so R15). O cliente NAO redimensiona as partes ao mudar os NumberValues (o aviso na tela confirmou),
-- entao o script escala sozinho: Size das partes e do HumanoidRootPart, posicao dos Attachments, C0/C1 dos Motor6D e HipHeight,
-- sempre a partir do original capturado em takeOriginal (idempotente: aplicar duas vezes da o mesmo resultado).
-- Os NumberValues do Humanoid nao sao mais alterados. BodyType/Proportion: v5.23 aplica por razao de tamanho (XT.btCalc).
-- retorna ({ before, after, changed, note }|nil, {})
XT.applyScale = function(model, st)
    local hum = model:FindFirstChildOfClass("Humanoid")
    if not hum or not orig then return nil, {} end
    if hum.RigType ~= Enum.HumanoidRigType.R15 then
        XT.eff, XT.fac, XT.btRatio = nil, nil, nil
        if next(st.scale or {}) then return { note = "Escala: só funciona em rig R15" }, {} end
        return nil, {}
    end
    local want = st.scale or {}
    local eff, f = {}, {}
    for _, key in ipairs({ "Height", "Width", "Depth", "Head" }) do
        local base = orig.scale and orig.scale[key]
        if not XT.scaleOk(key, base) then base = 1 end
        local t = want[key]
        if not XT.scaleOk(key, t) then t = base end
        eff[key], f[key] = t, t / base
    end
    XT.eff, XT.fac = eff, f
    local btHip, btNote = 1, nil
    XT.btRatio, btHip, btNote = XT.btCalc(want)   -- v5.23: tipo de corpo (pode yieldar na 1a vez; depois vem do cache)
    local before = XT.bodyMetric(model)
    local names = table.clone(BODY_PARTS)
    names[#names + 1] = "HumanoidRootPart"
    for _, name in ipairs(names) do
        local p = model:FindFirstChild(name)
        local o = (name == "HumanoidRootPart") and orig.root or orig.parts[name]
        if p and o and p:IsA("BasePart") and o:IsA("BasePart") then
            local v = XT.vecFor(name, f)
            pcall(function() p.Size = XT.mulV(o.Size, v) end)
            for _, a in ipairs(o:GetChildren()) do
                if a:IsA("Attachment") then
                    local mine = p:FindFirstChild(a.Name)
                    if mine and mine:IsA("Attachment") and not mine:GetAttribute("CAT_ADD") then
                        mine.CFrame = XT.scaleCF(a.CFrame, v)
                    end
                end
            end
        end
    end
    for j, rec in pairs(orig.joints or {}) do
        if j.Parent and j.Part0 and j.Part1 then
            pcall(function()
                j.C0 = XT.scaleCF(rec[1], XT.vecFor(j.Part0.Name, f))
                j.C1 = XT.scaleCF(rec[2], XT.vecFor(j.Part1.Name, f))
            end)
        end
    end
    if type(orig.hip) == "number" then pcall(function() hum.HipHeight = orig.hip * f.Height * btHip end) end
    local after = XT.bodyMetric(model)
    local res = { before = before, after = after, changed = math.abs(after - before) > 1e-3 }
    if btNote then res.note = btNote end   -- v5.23: so avisa quando o tipo de corpo nao pode ser aplicado
    if XT.btRatio then res.changed = true end
    return res, {}
end

-- v2.9: escala dos acessorios (Handle, Attachments, SpecialMesh e solda). Roda depois que o AccessoryWeld existe; idempotente
-- por acessorio (atributo CAT_ASC). NAO verificado no jogo: que fator o Roblox usa por tipo de acessorio.
XT.scaleAccessories = function(model)
    local f = XT.fac
    if not f or model ~= LP.Character then return end
    local trivial = true
    for _, k in ipairs({ "Height", "Width", "Depth", "Head" }) do
        if math.abs(f[k] - 1) > 1e-4 then trivial = false end
    end
    if trivial and not XT.btRatio then return end   -- v5.23: tipo de corpo tambem escala acessorios
    for _, acc in ipairs(model:GetChildren()) do
        if acc:IsA("Accessory") and not acc:GetAttribute("CAT_ASC") then
            local h = acc:FindFirstChild("Handle")
            local w = h and h:IsA("BasePart") and h:FindFirstChildWhichIsA("JointInstance")
            if w and w.Part0 and w.Part1 and (w.Part0 == h or w.Part1 == h) then
                local handleIs0 = (w.Part0 == h)
                local body = handleIs0 and w.Part1 or w.Part0
                local v = XT.vecFor(body.Name, f)
                h.Size = XT.mulV(h.Size, v)
                local hAtt, bAtt
                for _, c in ipairs(h:GetChildren()) do
                    if c:IsA("Attachment") then
                        c.CFrame = XT.scaleCF(c.CFrame, v)
                        if not hAtt then
                            local m = body:FindFirstChild(c.Name)
                            if m and m:IsA("Attachment") then hAtt, bAtt = c, m end
                        end
                    elseif c:IsA("SpecialMesh") then
                        c.Scale = XT.mulV(c.Scale, v)
                        c.Offset = XT.mulV(c.Offset, v)
                    end
                end
                if hAtt then
                    if handleIs0 then w.C0, w.C1 = hAtt.CFrame, bAtt.CFrame
                    else w.C0, w.C1 = bAtt.CFrame, hAtt.CFrame end
                end
                XT.guardSnap(w)   -- v5.11: a posicao escalada vira a posicao certa do vigia
                acc:SetAttribute("CAT_ASC", true)
            end
        end
    end
end

-- v2.8: ANIMACAO FACIAL (MoodAnimation). Toca no Animator do Humanoid; so faz efeito se a cabeca tiver FaceControls.
-- retorna nil (nada pedido), "ok" ou o motivo da falha.
XT.applyMood = function(model, st)
    local id = XT.faceAnimOn and st.prop and st.prop.MoodAnimation or nil   -- desligado: id nil => para a track e nao toca
    local hum = model:FindFirstChildOfClass("Humanoid")
    local animator = hum and hum:FindFirstChildOfClass("Animator")
    local cur = XT.mood
    if cur and (not id or cur.id ~= id or cur.animator ~= animator or not cur.track.IsPlaying) then
        pcall(function() cur.track:Stop(0.1) end)
        pcall(function() cur.track:Destroy() end)
        XT.mood, cur = nil, nil
    end
    if not id then return nil end
    if cur then return "ok" end
    if not animator then return "sem Animator" end
    local head = model:FindFirstChild("CAT_Head") or model:FindFirstChild("Head")
    if not (head and head:FindFirstChildOfClass("FaceControls")) then
        return "a cabeça equipada não tem FaceControls (não é dinâmica)"
    end
    local anim = Instance.new("Animation")
    anim.AnimationId = resolveAnimId(id, 1)
    local okL, tr = pcall(function() return animator:LoadAnimation(anim) end)
    if not okL or not tr then return "LoadAnimation falhou" end
    tr.Priority = Enum.AnimationPriority.Idle
    tr.Looped = true
    tr:Play(0.2)
    XT.mood = { id = id, animator = animator, track = tr }
    return "ok"
end

-- ===== aplicacao local =====
-- v1.3: NAO destroi mais as partes originais (isso matava o boneco e soltava as pecas no mapa).
-- A parte original fica invisivel e a nova e soldada nela (overlay).
local InsertSvc = game:GetService("InsertService")
-- attachment da junta com o "pai" (usado pra alinhar partes de bundles com proporcoes diferentes, ex.: Rthro)
local JOINT_ATT = { Head = "NeckRigAttachment", UpperTorso = "WaistRigAttachment", LowerTorso = "RootRigAttachment",
    LeftUpperArm = "LeftShoulderRigAttachment", LeftLowerArm = "LeftElbowRigAttachment", LeftHand = "LeftWristRigAttachment",
    RightUpperArm = "RightShoulderRigAttachment", RightLowerArm = "RightElbowRigAttachment", RightHand = "RightWristRigAttachment",
    LeftUpperLeg = "LeftHipRigAttachment", LeftLowerLeg = "LeftKneeRigAttachment", LeftFoot = "LeftAnkleRigAttachment",
    RightUpperLeg = "RightHipRigAttachment", RightLowerLeg = "RightKneeRigAttachment", RightFoot = "RightAnkleRigAttachment" }
local function overlayPart(model, src)
    local old = model:FindFirstChild(src.Name)
    if not old or not old:IsA("BasePart") or old:GetAttribute("CAT_OVL") then return false end
    local new
    if src:IsA("MeshPart") and src.MeshId ~= "" then
        local okM, m = pcall(function()
            return InsertSvc:CreateMeshPartAsync(src.MeshId, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Performance)
        end)
        if okM and m then
            new = m
            local sa = src:FindFirstChildOfClass("SurfaceAppearance")
            if sa then sa:Clone().Parent = new
            elseif src.TextureID ~= "" then new.TextureID = src.TextureID end
            for _, c in ipairs(src:GetChildren()) do
                if c:IsA("Decal") or c:IsA("Texture") then c:Clone().Parent = new end
            end
        end
    end
    if not new then
        new = src:Clone()
        for _, c in ipairs(new:GetChildren()) do
            if c:IsA("JointInstance") or c:IsA("Attachment") or c:IsA("Script") or c:IsA("LocalScript") then c:Destroy() end
        end
    end
    new.Name = "CAT_" .. src.Name
    new:SetAttribute("CAT_OVL", true)
    new:SetAttribute("CAT_FOR", src.Name)
    new.Anchored = false
    pcall(function() new.CanCollide = false new.CanTouch = false new.CanQuery = false new.Massless = true end)
    new.CFrame = old.CFrame
    pcall(function() new.Color = old.Color new.Material = old.Material end)
    -- v1.6: tamanho acompanha a escala do personagem (evita rosto "desfigurado" apos respawn)
    local native = new.Size
    do local ss = src.Size if ss.X > 0.01 and ss.Y > 0.01 and ss.Z > 0.01 then native = ss end end   -- v3.0
    local weld
    local jn = JOINT_ATT[src.Name]
    local attN = jn and src:FindFirstChild(jn)
    local attO = jn and old:FindFirstChild(jn)
    if not (attN and attN:IsA("Attachment") and attO and attO:IsA("Attachment")) then attN, attO = nil, nil end
    local function fit()
        pcall(function()
            local hum = model:FindFirstChildOfClass("Humanoid")
            local function v(n) return XT.nv(model, hum, n) end
            local sc
            if src.Name == "Head" then local h = v("HeadScale") sc = Vector3.new(h, h, h)
            else sc = Vector3.new(v("BodyWidthScale"), v("BodyHeightScale"), v("BodyDepthScale")) end
            new.Size = Vector3.new(native.X * sc.X, native.Y * sc.Y, native.Z * sc.Z)
            if weld and attN and attO then
                local c = attN.CFrame
                weld.C0 = attO.CFrame
                weld.C1 = CFrame.new(c.Position * sc) * (c - c.Position)
            end
        end)
    end
    fit()
    -- cor acompanha SEMPRE a parte original (BodyColors / mudancas do jogo)
    local cs = {}
    cs[#cs + 1] = old:GetPropertyChangedSignal("Color"):Connect(function() pcall(function() new.Color = old.Color end) end)
    cs[#cs + 1] = old:GetPropertyChangedSignal("Size"):Connect(fit)
    new.Destroying:Connect(function() for _, c in ipairs(cs) do pcall(function() c:Disconnect() end) end end)
    new.Parent = model
    local w = Instance.new("Weld")
    w.Name = "CAT_Weld"
    w.Part0 = old
    w.Part1 = new
    w.C0 = CFrame.new()
    w.C1 = CFrame.new()
    w.Parent = new
    weld = w
    fit()
    if old:GetAttribute("CAT_T") == nil then old:SetAttribute("CAT_T", old.Transparency) end
    old.Transparency = 1
    -- esconde o rosto (decal) da cabeca original
    for _, d in ipairs(old:GetChildren()) do
        if d:IsA("Decal") and d:GetAttribute("CAT_DT") == nil then
            d:SetAttribute("CAT_DT", d.Transparency)
            d.Transparency = 1
        end
    end
    return true
end

-- v1.8: METODO PRINCIPAL = troca no lugar (como bundle real): ApplyMesh na propria parte + attachments + C0/C1 dos Motor6D.
-- Se o executor nao liberar ApplyMesh, cai automaticamente no overlay (overlayPart).
local function scaleOf(model, name)
    local hum = model:FindFirstChildOfClass("Humanoid")
    local function v(n) return XT.nv(model, hum, n) end
    if name == "Head" then local h = v("HeadScale") return Vector3.new(h, h, h) end
    return Vector3.new(v("BodyWidthScale"), v("BodyHeightScale"), v("BodyDepthScale"))
end

local function inplacePart(model, old, src)
    if not (old and old:IsA("MeshPart") and src:IsA("MeshPart") and src.MeshId ~= "") then return false end
    if old:GetAttribute("CAT_INP") or old:GetAttribute("CAT_OVL") then return false end
    local okM, fresh = pcall(function()
        return InsertSvc:CreateMeshPartAsync(src.MeshId, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Performance)
    end)
    if not okM or not fresh then return false end
    local okA = pcall(function() old:ApplyMesh(fresh) end)
    if not okA then fresh:Destroy() return false end
    old:SetAttribute("CAT_INP", true)
    model:SetAttribute("CAT_INPLACE", true)
    local sc = scaleOf(model, old.Name)
    local nat = fresh.Size
    local ss = src.Size
    if ss.X > 0.01 and ss.Y > 0.01 and ss.Z > 0.01 then nat = ss end   -- v3.0
    pcall(function() old.Size = Vector3.new(nat.X * sc.X, nat.Y * sc.Y, nat.Z * sc.Z) end)
    -- textura
    for _, c in ipairs(old:GetChildren()) do
        if c:IsA("SurfaceAppearance") and not c:GetAttribute("CAT_ADD") then c:Destroy() end
    end
    local sa = src:FindFirstChildOfClass("SurfaceAppearance")
    if sa then
        pcall(function() old.TextureID = "" end)
        local cl = sa:Clone() cl:SetAttribute("CAT_ADD", true) cl.Parent = old
    else
        pcall(function() old.TextureID = src.TextureID end)
    end
    -- attachments (proporcoes/juntas) com a escala do personagem
    for _, a in ipairs(src:GetChildren()) do
        if a:IsA("Attachment") then
            local mine = old:FindFirstChild(a.Name)
            local c = a.CFrame
            local scaled = CFrame.new(c.Position * sc) * (c - c.Position)
            if mine and mine:IsA("Attachment") then
                if mine:GetAttribute("CAT_AC") == nil then mine:SetAttribute("CAT_AC", mine.CFrame) end
                mine.CFrame = scaled
            else
                local na = a:Clone() na.CFrame = scaled na:SetAttribute("CAT_ADD", true) na.Parent = old
            end
        end
    end
    -- rosto (decal) e FaceControls da cabeca dinamica
    local hasFC = src:FindFirstChildOfClass("FaceControls") ~= nil
    for _, d in ipairs(old:GetChildren()) do
        if d:IsA("Decal") and not d:GetAttribute("CAT_ADD") and d:GetAttribute("CAT_DT") == nil and (hasFC or src:FindFirstChildOfClass("Decal")) then
            d:SetAttribute("CAT_DT", d.Transparency)
            d.Transparency = 1
        end
    end
    for _, c in ipairs(src:GetChildren()) do
        if c:IsA("Decal") or c:IsA("Texture") or c:IsA("FaceControls") then
            local cl = c:Clone() cl:SetAttribute("CAT_ADD", true) cl.Parent = old
        end
    end
    fresh:Destroy()
    return true
end

-- recalcula C0/C1 dos Motor6D a partir das RigAttachments (igual ao rig de uma bundle real)
local function fixJoints(model)
    for _, j in ipairs(model:GetDescendants()) do
        if j:IsA("Motor6D") and j.Part0 and j.Part1 then
            local n = j.Name .. "RigAttachment"
            local a0, a1 = j.Part0:FindFirstChild(n), j.Part1:FindFirstChild(n)
            if a0 and a1 and a0:IsA("Attachment") and a1:IsA("Attachment") then
                if j:GetAttribute("CAT_C0") == nil then
                    j:SetAttribute("CAT_C0", j.C0)
                    j:SetAttribute("CAT_C1", j.C1)
                end
                j.C0, j.C1 = a0.CFrame, a1.CFrame
            end
        end
    end
end

local methodUsed = nil
local function graftAll(model, list)
    local n = 0
    for _, inst in ipairs(list) do
        local all = inst:GetDescendants()
        all[#all + 1] = inst
        for _, d in ipairs(all) do
            if d:IsA("MeshPart") and BODY_SET[d.Name] then
                local oldPart = model:FindFirstChild(d.Name)
                if inplacePart(model, oldPart, d) then n += 1 methodUsed = "troca no lugar (ApplyMesh)"
                elseif overlayPart(model, d) then n += 1 if methodUsed == nil then methodUsed = "overlay (reserva)" end end
            end
        end
    end
    return n
end


-- v1.3: fallback para cabecas/corpos que o GetObjects nao entrega: monta via HumanoidDescription e pega so as partes do slot
local SLOT_PARTS = { Head = { "Head" }, Torso = { "UpperTorso", "LowerTorso" },
    LeftArm = { "LeftUpperArm", "LeftLowerArm", "LeftHand" }, RightArm = { "RightUpperArm", "RightLowerArm", "RightHand" },
    LeftLeg = { "LeftUpperLeg", "LeftLowerLeg", "LeftFoot" }, RightLeg = { "RightUpperLeg", "RightLowerLeg", "RightFoot" } }
local descCache = {}
local function descParts(slot, id, sc)
    sc = sc or state.scale or {}
    local bt = type(sc.BodyType) == "number" and sc.BodyType or nil
    local pr = type(sc.Proportion) == "number" and sc.Proportion or nil
    local key = slot .. id .. "|" .. tostring(bt) .. "|" .. tostring(pr)
    if descCache[key] ~= nil then return descCache[key] or nil end
    local out = false
    local ok = pcall(function()
        local d = Instance.new("HumanoidDescription")
        if bt then d.BodyTypeScale = bt end          -- v3.0: partes montadas com o MESMO tipo/proporcao da bundle real
        if pr then d.ProportionScale = pr end
        d[slot] = id
        local m
        local ok1, r1 = pcall(function() return Players:CreateHumanoidModelFromDescription(d, Enum.HumanoidRigType.R15, Enum.AssetTypeVerification.Always) end)
        if ok1 and r1 then m = r1 else m = Players:CreateHumanoidModelFromDescription(d, Enum.HumanoidRigType.R15) end
        local list = {}
        for _, n in ipairs(SLOT_PARTS[slot]) do
            local part = m:FindFirstChild(n)
            if part and part:IsA("MeshPart") then list[#list + 1] = part:Clone() end
        end
        m:Destroy()
        if #list > 0 then out = list end
    end)
    descCache[key] = out
    return out or nil
end

local function removeType(model, t)
    for _, ch in ipairs(model:GetChildren()) do
        if ch:IsA("Accessory") then
            local ok, name = pcall(function() return ch.AccessoryType.Name end)
            if ok and name == t then ch:Destroy() end
        end
    end
end

-- FIX "spawna no mapa": garante que o Handle esta solto (sem Anchored) e soldado ao personagem
local function weldAccessory(model, cl)
    local h = cl:FindFirstChild("Handle")
    if not h or not h:IsA("BasePart") then return end
    h.Anchored = false
    pcall(function() h.CanCollide = false h.CanTouch = false h.CanQuery = false h.Massless = true end)
    local existing = h:FindFirstChildWhichIsA("JointInstance")
    if existing and existing.Part0 and existing.Part0:IsDescendantOf(model) then XT.guardSnap(existing) return end
    local att = h:FindFirstChildWhichIsA("Attachment")
    local target
    if att then
        for _, d in ipairs(model:GetDescendants()) do
            if d:IsA("Attachment") and d.Name == att.Name and d.Parent:IsA("BasePart") and not d:IsDescendantOf(cl) then
                target = d
                break
            end
        end
    end
    local w = Instance.new("Weld")
    w.Name = "AccessoryWeld"
    if target then
        w.Part0 = target.Parent
        w.Part1 = h
        w.C0 = target.CFrame
        w.C1 = att.CFrame
    else
        local head = model:FindFirstChild("Head")
        if not head then w:Destroy() return end
        w.Part0 = head
        w.Part1 = h
        w.C0 = CFrame.new(0, head.Size.Y / 2, 0)
        w.C1 = CFrame.new()
    end
    w.Parent = h
    XT.guardSnap(w)
end

local function addAccessory(model, hum, list, assetId)
    local acc = findFirst(list, "Accessory")
    if not acc then return false end
    local cl = acc:Clone()
    cl:SetAttribute("CAT_ITEM", true)
    if type(assetId) == "number" then cl:SetAttribute("CAT_ID", assetId) end   -- v3.5: nome real na aba EDIT
    local h = cl:FindFirstChild("Handle")
    if h and h:IsA("BasePart") then h.Anchored = false end
    local ok = pcall(function() hum:AddAccessory(cl) end)
    if not ok or not cl.Parent then cl.Parent = model end
    if not model:IsDescendantOf(workspace) then
        -- preview (modelo fora do mundo): sem engine para soldar, entao solda na hora
        pcall(weldAccessory, model, cl)
    else
        task.defer(function()
            task.wait(0.15)
            if cl.Parent and model.Parent then pcall(weldAccessory, model, cl) end
        end)
    end
    return true
end

local function putClothing(model, class, list)
    local inst = findFirst(list, class)
    if not inst and class == "ShirtGraphic" then
        local dec = findFirst(list, "Decal")
        if dec then
            inst = Instance.new("ShirtGraphic")
            inst.Graphic = dec.Texture
        end
    end
    if not inst then return false end
    for _, ch in ipairs(model:GetChildren()) do if ch:IsA(class) then ch:Destroy() end end
    local cl = inst:Clone()
    cl:SetAttribute("CAT_ITEM", true)
    cl.Parent = model
    return true
end

local function resetModel(model)
    local hum = model:FindFirstChildOfClass("Humanoid")
    -- restaura partes trocadas no lugar
    if model:GetAttribute("CAT_INPLACE") then
        for _, j in ipairs(model:GetDescendants()) do
            if j:IsA("Motor6D") and j:GetAttribute("CAT_C0") ~= nil then
                j.C0, j.C1 = j:GetAttribute("CAT_C0"), j:GetAttribute("CAT_C1")
                j:SetAttribute("CAT_C0", nil) j:SetAttribute("CAT_C1", nil)
            end
        end
        for _, n in ipairs(BODY_PARTS) do
            local p = model:FindFirstChild(n)
            local o = orig and orig.parts[n]
            if p and p:GetAttribute("CAT_INP") then
                for _, c in ipairs(p:GetChildren()) do
                    if c:GetAttribute("CAT_ADD") then c:Destroy() end
                end
                if o then
                    pcall(function() p:ApplyMesh(o) end)
                    pcall(function() p.Size = o.Size p.TextureID = o.TextureID end)
                    for _, c in ipairs(p:GetChildren()) do
                        if c:IsA("SurfaceAppearance") then c:Destroy() end
                    end
                    for _, c in ipairs(o:GetChildren()) do
                        if c:IsA("SurfaceAppearance") then c:Clone().Parent = p end
                    end
                end
                for _, a in ipairs(p:GetChildren()) do
                    if a:IsA("Attachment") and a:GetAttribute("CAT_AC") ~= nil then
                        a.CFrame = a:GetAttribute("CAT_AC") a:SetAttribute("CAT_AC", nil)
                    end
                end
                p:SetAttribute("CAT_INP", nil)
            end
        end
        model:SetAttribute("CAT_INPLACE", nil)
    end
    for _, ch in ipairs(model:GetChildren()) do if isTracked(ch) then ch:Destroy() end end
    for _, src in ipairs(orig.items) do
        local cl = src:Clone()
        if cl:IsA("Accessory") and hum then
            local ok = pcall(function() hum:AddAccessory(cl) end)
            if not ok then cl.Parent = model end
        else
            cl.Parent = model
        end
    end
    for _, ch in ipairs(model:GetChildren()) do
        if ch:GetAttribute("CAT_OVL") then ch:Destroy() end
    end
    for _, n in ipairs(BODY_PARTS) do
        local p = model:FindFirstChild(n)
        local t = p and p:GetAttribute("CAT_T")
        if t ~= nil then p.Transparency = t p:SetAttribute("CAT_T", nil) end
        if p then
            for _, d in ipairs(p:GetChildren()) do
                local dt = d:GetAttribute("CAT_DT")
                if dt ~= nil then d.Transparency = dt d:SetAttribute("CAT_DT", nil) end
            end
        end
    end
    if orig.colors then
        local bc = model:FindFirstChildOfClass("BodyColors")
        if bc then bc:Destroy() end
        orig.colors:Clone().Parent = model
    end
    local head = model:FindFirstChild("Head")
    local fd = head and head:FindFirstChild("face")
    if fd and fd:GetAttribute("CAT_FACE") then
        fd:Destroy()
        if orig.face then orig.face:Clone().Parent = head end
    end
end

---------------------------------------------------------------- v5.2: VERIFICADOR DE RIG (R6 / R15)
-- Causa comum de "boneco sem animacao": pack de animacao feito para R15 aplicado em personagem R6 (ou o contrario), ou pack que
-- nao carregou (o AnimationId vira o id do "pacote", que nao e uma animacao). Aqui o script le as poses (KeyframeSequence) da
-- animacao: R15 usa UpperTorso/LeftUpperArm..., R6 usa Torso/"Left Arm"... Tudo em XT (limite de 200 locals).
XT.R6_POSE = { Torso = true, ["Left Arm"] = true, ["Right Arm"] = true, ["Left Leg"] = true, ["Right Leg"] = true }
XT.R15_POSE = { UpperTorso = true, LowerTorso = true, LeftUpperArm = true, RightUpperArm = true, LeftLowerArm = true,
    RightLowerArm = true, LeftHand = true, RightHand = true, LeftUpperLeg = true, RightUpperLeg = true, LeftLowerLeg = true,
    RightLowerLeg = true, LeftFoot = true, RightFoot = true }
XT.ANIM_ORDER = { "IdleAnimation", "WalkAnimation", "RunAnimation", "JumpAnimation", "FallAnimation", "ClimbAnimation", "SwimAnimation" }
XT.animKindCache = {}
XT.animBad = {}

XT.rigOf = function(hum)
    return hum and hum.RigType == Enum.HumanoidRigType.R6 and "R6" or "R15"
end

-- "R6" | "R15" | "both" | "unknown" (nao deu para ler: executor bloqueia, asset invalido ou demorou)
XT.animKind = function(animId)
    animId = tostring(animId or "")
    if animId == "" then return "unknown" end
    local cached = XT.animKindCache[animId]
    if cached ~= nil then return cached end

    -- le o clip com o leitor novo (useOld = false) ou com o antigo (useOld = true); espera no maximo 4s
    local function fetch(useOld)
        local done, ok, res = false, false, nil
        task.spawn(function()
            ok, res = pcall(function()
                if useOld then
                    return game:GetService("KeyframeSequenceProvider"):GetKeyframeSequenceAsync(animId)
                end
                return game:GetService("AnimationClipProvider"):GetAnimationClipAsync(animId)
            end)
            done = true
        end)
        local t0 = os.clock()
        while not done and os.clock() - t0 < 4 do task.wait() end
        return done, ok, res
    end

    -- KeyframeSequence: so objetos Pose (como no v5.10). CurveAnimation: nome do osso em qualquer objeto da arvore
    -- (estrutura NAO confirmada no jogo; se nada for reconhecido cai no leitor antigo, que ja foi validado)
    local function classify(clip)
        local onlyPose = clip:IsA("KeyframeSequence")
        local r6, r15, seen = false, false, {}
        for _, d in ipairs(clip:GetDescendants()) do
            if not onlyPose or d:IsA("Pose") then
                if XT.R15_POSE[d.Name] then r15 = true elseif XT.R6_POSE[d.Name] then r6 = true end
            end
            if #seen < 8 then seen[#seen + 1] = d.ClassName .. ":" .. d.Name end
        end
        local kind = "unknown"
        if r15 and r6 then kind = "both" elseif r15 then kind = "R15" elseif r6 then kind = "R6" end
        return kind, seen
    end

    local done, ok, clip = fetch(false)
    if not done then return "unknown" end   -- nao guarda: pode funcionar na proxima
    local kind = "unknown"
    if ok and clip then
        -- NAO destruir o clip do leitor novo: pode ser a instancia em cache do motor (hipotese, nao confirmada)
        local okc, k, seen = pcall(classify, clip)
        if okc then kind = k end
        if kind == "unknown" then
            warn(("[CAT rig] %s: formato %s sem osso reconhecido (%s); usando o leitor antigo"):format(
                animId, tostring(typeof(clip) == "Instance" and clip.ClassName or typeof(clip)), table.concat(okc and seen or {}, ", ")))
        end
    end
    -- leitor novo deu erro ou nao reconheceu o formato: leitor antigo (converte CurveAnimation em KeyframeSequence; emite o aviso de API deprecada)
    -- asset invalido (resultado nil sem erro) nao repete a tentativa
    if kind == "unknown" and (not ok or clip ~= nil) then
        local done2, ok2, old = fetch(true)
        if not done2 then return "unknown" end
        if ok2 and old then
            local okc, k = pcall(classify, old)
            if okc then kind = k end
            pcall(function() old:Destroy() end)   -- o leitor antigo devolve copia: pode destruir
        end
    end
    XT.animKindCache[animId] = kind
    return kind
end

-- nil = ok/indeterminado (aplica como antes); texto = motivo para NAO aplicar esta animacao
XT.animProblem = function(resolvedId, packId, rig)
    local kind = XT.animKind(resolvedId)
    if kind == "R6" or kind == "R15" then
        if kind ~= rig then return ("é para %s e o seu rig é %s"):format(kind, rig) end
        return nil
    end
    if kind == "unknown" and tostring(resolvedId) == "rbxassetid://" .. tostring(packId) then
        return "o pack não carregou (asset indisponível)"
    end
    return nil
end

XT.restartAnimate = function(char)
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local animator = hum and hum:FindFirstChildOfClass("Animator")
    if animator then
        for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do pcall(function() tr:Stop() end) end
    end
    local a = char and char:FindFirstChild("Animate")
    if a then a.Disabled = true task.wait() a.Disabled = false return true end
    return false
end

-- relatorio de diagnostico: lista de linhas { texto, nivel } nivel: "ok" | "warn" | "bad"
XT.rigCheck = function()
    local hum, char = getHum()
    local L, bad = {}, 0
    local function add(t, lv) L[#L + 1] = { t, lv or "ok" } if lv == "bad" then bad += 1 end end
    if not hum or not char then add("Sem personagem carregado.", "bad") return L, bad end
    local rig = XT.rigOf(hum)
    add("Rig do personagem: " .. rig .. "  (o jogo define; o script não troca)")
    local want = rig == "R6" and { "Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg" } or BODY_PARTS
    local missing = {}
    for _, n in ipairs(want) do if not char:FindFirstChild(n) then missing[#missing + 1] = n end end
    if #missing == 0 then add("Partes do corpo: ok")
    else add("Partes que faltam para " .. rig .. ": " .. table.concat(missing, ", "), "bad") end
    local a = char:FindFirstChild("Animate")
    if not a then add("Script Animate: NÃO existe (o jogo usa animação própria; packs não têm efeito)", "warn")
    elseif a.Disabled then add("Script Animate: DESATIVADO (use Reparar animação)", "bad")
    else add("Script Animate: ativo") end
    local animator = hum:FindFirstChildOfClass("Animator")
    if animator then add("Animator: ok (" .. #animator:GetPlayingAnimationTracks() .. " animação(ões) tocando)")
    else add("Animator: não encontrado", "warn") end
    if a then
        for _, prop in ipairs(XT.ANIM_ORDER) do
            local node = animNode(char, ANIM_MAP[prop][1])
            local nm = ANIM_LABEL[prop] or prop
            local fromSkin = state.prop[prop] and " (da skin)" or ""
            if not node then add(nm .. ": nó do Animate não encontrado", "warn")
            else
                local id = node.AnimationId
                if id == nil or id == "" then add(nm .. ": sem AnimationId" .. fromSkin, "bad")
                else
                    local kind = XT.animKind(id)
                    if kind == "R6" or kind == "R15" then
                        if kind == rig then add(nm .. ": " .. kind .. " ✔" .. fromSkin)
                        else add(nm .. ": animação " .. kind .. " em rig " .. rig .. " ✘ INCOMPATÍVEL" .. fromSkin, "bad") end
                    elseif kind == "both" then add(nm .. ": ok (R6/R15)" .. fromSkin)
                    else
                        local sp = state.prop[prop]
                        if sp and tostring(id) == "rbxassetid://" .. tostring(sp) then
                            add(nm .. ": o pack da skin não carregou (id do pacote, não é animação) ✘" , "bad")
                        else add(nm .. ": não deu para inspecionar" .. fromSkin, "warn") end
                    end
                end
            end
        end
    end
    for prop, why in pairs(XT.animBad or {}) do
        add("Ignorada na última aplicação: " .. (ANIM_LABEL[prop] or prop) .. " — " .. why, "warn")
    end
    return L, bad
end

-- conserta: devolve ao original o que for incompativel/quebrado, tira da skin e reinicia o Animate
XT.rigFix = function()
    local hum, char = getHum()
    if not hum or not char then return 0, false end
    local rig = XT.rigOf(hum)
    local fixed = 0
    for prop, paths in pairs(ANIM_MAP) do
        for i, path in ipairs(paths) do
            local n = animNode(char, path)
            if n then
                local id = n.AnimationId
                local kind = XT.animKind(id)
                local sp = state.prop[prop]
                local wrong = (kind == "R6" or kind == "R15") and kind ~= rig
                local broken = sp ~= nil and kind == "unknown" and tostring(id) == "rbxassetid://" .. tostring(sp)
                if wrong or broken then
                    local o = orig and orig.anim[prop .. i]
                    if o then n.AnimationId = o end
                    state.prop[prop] = nil
                    fixed += 1
                end
            end
        end
    end
    lastAnimSig = ""
    XT.animBad = {}
    local restarted = XT.restartAnimate(char)
    return fixed, restarted
end

-- v5.22: PACK DE ANIMACAO EXCLUSIVO. O Animate local troca os AnimationId, mas as animacoes originais do avatar podem continuar
-- tocando no Animator (e REPLICAM para os outros jogadores => o amigo ve as duas misturadas). Enquanto um pack estiver equipado,
-- qualquer track tocando com o id de uma animacao ORIGINAL substituida pelo pack e parada na hora (AnimationPlayed + varredura).
-- Sem locals de topo (limite de 200): tudo em XT.
XT.animKill = {}
XT.animNum = function(id)
    if id == nil then return nil end
    local n = tostring(id):match("(%d+)%s*$")
    return n and tonumber(n) or nil
end
XT.animKillTrack = function(tr)
    local okA, anim = pcall(function() return tr.Animation end)
    local nid = okA and anim and XT.animNum(anim.AnimationId)
    if nid and XT.animKill[nid] then
        pcall(function() tr:AdjustWeight(0, 0) tr:Stop(0) end)
        return true
    end
    return false
end
XT.animSweep = function(hum)
    if next(XT.animKill) == nil then return end
    local animator = hum and hum:FindFirstChildOfClass("Animator")
    if not animator then return end
    for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do XT.animKillTrack(tr) end
end
XT.animHook = function(hum)
    if XT.animConn then XT.animConn:Disconnect() XT.animConn = nil end
    local animator = hum and hum:FindFirstChildOfClass("Animator")
    if not animator then return end
    XT.animConn = animator.AnimationPlayed:Connect(function(tr)
        if next(XT.animKill) ~= nil then XT.animKillTrack(tr) end
    end)
end
XT.animSweepT = 0
track(RunService.Heartbeat:Connect(function(dt)
    XT.animSweepT += dt
    if XT.animSweepT < 0.4 then return end
    XT.animSweepT = 0
    if next(XT.animKill) == nil then return end
    local hum = getHum()
    if hum and hum.Health > 0 then XT.animSweep(hum) end
end))

local function applyAnims(model, st)
    local sig = {}
    for prop in pairs(ANIM_MAP) do sig[#sig + 1] = prop .. "=" .. tostring(st.prop[prop] or 0) end
    table.sort(sig)
    sig = table.concat(sig, ";")
    if sig == lastAnimSig then return end
    lastAnimSig = sig
    local hum0 = model:FindFirstChildOfClass("Humanoid")
    local rig = XT.rigOf(hum0)
    XT.animBad = {}
    local killSet, keepSet = {}, {}   -- v5.22: ids das animacoes ORIGINAIS que o pack substituiu (a eliminar) e dos ids novos (a manter)
    for prop, paths in pairs(ANIM_MAP) do
        local id = st.prop[prop]
        for i, path in ipairs(paths) do
            local n = animNode(model, path)
            if n then
                local useId = nil
                if id then
                    local rid = resolveAnimId(id, i)
                    local why = hum0 and XT.animProblem(rid, id, rig)
                    if why then XT.animBad[prop] = why else useId = rid end
                    if i == 1 then
                        print(("[CAT anim] %s: %s"):format(ANIM_LABEL[prop] or prop,
                            why and ("IGNORADA (" .. why .. ")") or ("aplicada (rig " .. rig .. ")")))
                    end
                end
                if useId then
                    n.AnimationId = useId
                    local nid = XT.animNum(useId)
                    if nid then keepSet[nid] = true end
                    local oid = XT.animNum(orig.anim[prop .. i])
                    if oid then killSet[oid] = true end
                elseif orig.anim[prop .. i] then n.AnimationId = orig.anim[prop .. i] end   -- sem animacao da skin OU incompativel: mantem a original
            end
        end
    end
    for id in pairs(keepSet) do killSet[id] = nil end
    XT.animKill = killSet
    local a = model:FindFirstChild("Animate")
    local hum = hum0
    if hum then
        local animator = hum:FindFirstChildOfClass("Animator")
        if animator then
            for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do pcall(function() tr:AdjustWeight(0, 0) tr:Stop(0) end) end
        end
        XT.animHook(hum)
    end
    if a then a.Disabled = true task.wait() a.Disabled = false end
    if hum then XT.animSweep(hum) end
    if next(XT.animBad) then
        local parts = {}
        for prop, why in pairs(XT.animBad) do parts[#parts + 1] = (ANIM_LABEL[prop] or prop) .. " (" .. why .. ")" end
        table.sort(parts)
        pcall(notify, "Animação da skin ignorada para não travar o boneco: " .. table.concat(parts, "; "))
    end
end

-- v3.3: DIFF antes de aplicar. Compara o ultimo estado aplicado COM SUCESSO com o atual.
-- "none" | "colors" | "anims" | "colors+anims" | "full". Tudo que nao for cor ou animacao de locomocao
-- (acc, scale, emotes, Shirt/Pants/partes do corpo, MoodAnimation, interruptor do rosto) cai em "full".
-- Sem locals de topo (limite de 200): tudo em XT.
XT.tableEq = function(a, b)
    if a == b then return true end
    if type(a) ~= "table" or type(b) ~= "table" then return false end
    for k, v in pairs(a) do if not XT.tableEq(v, b[k]) then return false end end
    for k in pairs(b) do if a[k] == nil then return false end end
    return true
end

XT.heavySig = function(st)
    local prop = {}
    for k, v in pairs(st.prop) do if not ANIM_MAP[k] then prop[k] = v end end
    return { acc = st.acc, prop = prop, emotes = st.emotes, scale = st.scale or {}, face = XT.faceAnimOn and true or false }
end

XT.markApplied = function(char, st, ok)
    if not ok then XT.lastApplied = nil return end
    local anims = {}
    for k in pairs(ANIM_MAP) do anims[k] = st.prop[k] end
    XT.lastApplied = { char = char, heavy = deepcopy(XT.heavySig(st)), colors = deepcopy(st.colors), anims = anims }
end

-- v5.18: APPLY INCREMENTAL. Quando so acessorios e/ou roupas Classic (Shirt/Pants/GraphicTShirt) mudaram, o boneco
-- NAO e refeito: tira so o que saiu e poe so o que entrou (sem resetModel, sem regraft das partes do corpo).
XT.CLOTH = { Shirt = "Shirt", Pants = "Pants", GraphicTShirt = "ShirtGraphic" }

XT.incrOnly = function(ho, hn)
    for k, v in pairs(hn) do
        if k ~= "acc" and k ~= "prop" and not XT.tableEq(v, ho[k]) then return false end
    end
    for k in pairs(ho) do
        if k ~= "acc" and k ~= "prop" and hn[k] == nil then return false end
    end
    local pa, pb = ho.prop or {}, hn.prop or {}
    for k, v in pairs(pb) do if not XT.CLOTH[k] and pa[k] ~= v then return false end end
    for k, v in pairs(pa) do if not XT.CLOTH[k] and pb[k] ~= v then return false end end
    return true
end

-- aplica so a diferenca entre o ultimo estado aplicado (old = lastApplied.heavy) e o atual. Devolve quantos itens faltaram.
XT.applyAccDiff = function(model, st, old)
    local hum = model:FindFirstChildOfClass("Humanoid")
    if not hum or not orig then error("sem Humanoid/personagem") end
    local oldAcc, oldProp = old.acc or {}, old.prop or {}
    local missing = 0

    -- tipos de acessorio que mudaram
    local changed, ids = {}, {}
    for t, list in pairs(st.acc) do
        if not XT.tableEq(list, oldAcc[t] or {}) then
            changed[t] = true
            for _, id in ipairs(list) do ids[#ids + 1] = id end
        end
    end
    for t, list in pairs(oldAcc) do
        if not XT.tableEq(st.acc[t] or {}, list) then changed[t] = true end
    end
    for prop in pairs(XT.CLOTH) do
        if oldProp[prop] ~= st.prop[prop] and st.prop[prop] then ids[#ids + 1] = st.prop[prop] end
    end
    preload(ids)   -- so baixa o que ainda nao esta em cache

    -- v5.20: o item e achado pelo CAT_ID (o que ELE mesmo recebeu ao ser posto), nao pelo AccessoryType.
    -- Itens legados (chapeus antigos) tem AccessoryType "Unknown" e nunca casavam com o slot => ficavam no boneco ao desequipar.
    for t in pairs(changed) do
        local newIds, oldIds = st.acc[t] or {}, oldAcc[t] or {}
        local need, oc = {}, {}
        for _, id in ipairs(newIds) do need[id] = (need[id] or 0) + 1 end
        for _, id in ipairs(oldIds) do oc[id] = (oc[id] or 0) + 1 end
        -- 1) tira o que saiu do estado
        for _, ch in ipairs(model:GetChildren()) do
            if ch:IsA("Accessory") and ch:GetAttribute("CAT_ITEM") then
                local id = ch:GetAttribute("CAT_ID")
                if id and oc[id] and oc[id] > (need[id] or 0) then
                    oc[id] -= 1
                    ch:Destroy()
                end
            end
        end
        -- algum item que devia sair nao foi encontrado no boneco => nao arrisca: cai no caminho completo
        for id, n in pairs(oc) do
            if n > (need[id] or 0) then error("item " .. tostring(id) .. " nao encontrado no personagem") end
        end
        if #newIds > 0 then
            -- o acessorio ORIGINAL do jogo desse tipo sai (igual ao removeType do caminho completo)
            for _, ch in ipairs(model:GetChildren()) do
                if ch:IsA("Accessory") and not ch:GetAttribute("CAT_ITEM") then
                    local ok, name = pcall(function() return ch.AccessoryType.Name end)
                    if ok and name == t then ch:Destroy() end
                end
            end
            -- 2) poe so o que falta
            local present = {}
            for _, ch in ipairs(model:GetChildren()) do
                if ch:IsA("Accessory") and ch:GetAttribute("CAT_ITEM") then
                    local id = ch:GetAttribute("CAT_ID")
                    if id then present[id] = (present[id] or 0) + 1 end
                end
            end
            for id, n in pairs(need) do
                for _ = 1, n - (present[id] or 0) do
                    local list = assetCache[id]
                    local ok, res = pcall(function() return list and addAccessory(model, hum, list, id) or false end)
                    if not ok or res == false then missing += 1 end
                end
            end
        else
            -- ficou sem item desse tipo: volta o acessorio ORIGINAL do jogo (se ele ja nao estiver la)
            for _, src in ipairs(orig.items) do
                if src:IsA("Accessory") then
                    local ok, name = pcall(function() return src.AccessoryType.Name end)
                    if ok and name == t then
                        local exists = false
                        for _, ch in ipairs(model:GetChildren()) do
                            if ch:IsA("Accessory") and not ch:GetAttribute("CAT_ITEM") and ch.Name == src.Name then exists = true break end
                        end
                        if not exists then
                            local cl = src:Clone()
                            if not pcall(function() hum:AddAccessory(cl) end) then cl.Parent = model end
                        end
                    end
                end
            end
        end
    end

    -- roupas Classic
    for prop, class in pairs(XT.CLOTH) do
        local a, b = oldProp[prop], st.prop[prop]
        if a ~= b then
            if b then
                local list = assetCache[b]
                local ok, res = pcall(function() return list and putClothing(model, class, list) or false end)
                if not ok or res == false then missing += 1 end
            else
                for _, ch in ipairs(model:GetChildren()) do if ch:IsA(class) then ch:Destroy() end end
                for _, src in ipairs(orig.items) do
                    if src:IsA(class) then src:Clone().Parent = model end
                end
            end
        end
    end
    return missing
end

XT.classify = function(st)
    local last = XT.lastApplied
    local _, char = getHum()
    if not last or not char or not char.Parent or last.char ~= char then return "full" end
    local accOnly = false
    local hn = XT.heavySig(st)
    if not XT.tableEq(last.heavy, hn) then
        if not XT.incrOnly(last.heavy, hn) then return "full" end
        accOnly = true
    end
    local dc = not XT.tableEq(last.colors, st.colors)
    local da = false
    for k in pairs(ANIM_MAP) do
        if last.anims[k] ~= st.prop[k] then da = true break end
    end
    local rest = "none"
    if dc and da then rest = "colors+anims" elseif dc then rest = "colors" elseif da then rest = "anims" end
    if accOnly then XT.accRest = rest return "acc" end
    return rest
end

-- so cores: cor definida => aplica; cor removida do estado => volta ao BodyColors original. Sem resetModel.
XT.applyColorsTo = function(model, st)
    local bc = model:FindFirstChildOfClass("BodyColors")
    if not bc then bc = Instance.new("BodyColors") bc.Parent = model end
    for _, k in ipairs(COLOR_KEYS) do
        local c, prop = st.colors[k], k .. "3"
        if c then bc[prop] = Color3.new(c[1], c[2], c[3])
        elseif orig and orig.colors then bc[prop] = orig.colors[prop] end
    end
    local function paintOverlays()
        for _, o in ipairs(model:GetChildren()) do
            if o:GetAttribute("CAT_OVL") and o:IsA("BasePart") then
                local base = model:FindFirstChild(o:GetAttribute("CAT_FOR") or "")
                if base then pcall(function() o.Color = base.Color end) end
            end
        end
    end
    paintOverlays()
    task.defer(paintOverlays)   -- o motor atualiza Color das partes depois do BodyColors
end

XT.applyFast = function(char, st, mode)
    if mode == "none" then return end
    if mode == "colors" or mode == "colors+anims" then XT.applyColorsTo(char, st) end
    if mode == "anims" or mode == "colors+anims" then
        preload(collectIds(st))      -- resolveAnimId depende do assetCache; ids ja em cache nao custam nada
        applyAnims(char, st)
    end
    XT.markApplied(char, st, true)
end

-- aplica um estado em qualquer modelo (personagem real ou clone para preview)
local function applyStateTo(model, st, live)
    local hum = model:FindFirstChildOfClass("Humanoid")
    if not hum or not orig then return nil, "sem Humanoid/personagem" end
    preload(collectIds(st))
    resetModel(model)
    if live then
        -- escala ANTES de trocar as partes: inplacePart/scaleOf leem os NumberValues do Humanoid
        local okS, rs, miss = pcall(XT.applyScale, model, st)
        if not okS then XT.lastScale = { err = tostring(rs) }
        elseif type(rs) == "table" and (rs.changed or rs.note) then XT.lastScale = { r = rs, miss = miss } end
    end
    local missing, lastErr = 0, nil
    local function try(f)
        local ok, e = pcall(f)
        if not ok then missing += 1 lastErr = e
        elseif e == false then missing += 1 end
    end
    local P = st.prop
    for prop, class in pairs({ Shirt = "Shirt", Pants = "Pants", GraphicTShirt = "ShirtGraphic" }) do
        if P[prop] then
            try(function()
                local list = assetCache[P[prop]]
                return list and putClothing(model, class, list) or false
            end)
        end
    end
    for _, k in ipairs({ "Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg" }) do
        if P[k] then
            try(function()
                local n = 0
                local l1 = descParts(k, P[k], st.scale)
                if l1 then n = graftAll(model, l1) end
                if n == 0 then
                    local list = assetCache[P[k]]
                    n = list and graftAll(model, list) or 0
                end
                return n > 0
            end)
        end
    end
    if model:GetAttribute("CAT_INPLACE") then pcall(fixJoints, model) end
    for t, ids in pairs(st.acc) do if #ids > 0 then removeType(model, t) end end
    for _, ids in pairs(st.acc) do
        for _, id in ipairs(ids) do
            try(function()
                local list = assetCache[id]
                return list and addAccessory(model, hum, list, id) or false
            end)
        end
    end
    -- v3.1: sem rosto Classic (decal). O rosto vem da cabeca dinamica (FaceControls).
    if next(st.colors) then
        pcall(function()
            local bc = model:FindFirstChildOfClass("BodyColors") or Instance.new("BodyColors", model)
            for _, k in ipairs(COLOR_KEYS) do
                local c = st.colors[k]
                if c then bc[k .. "3"] = Color3.new(c[1], c[2], c[3]) end
            end
        end)
    end
    -- cor das partes novas acompanha o BodyColors (evita cabeca/corpo preto)
    for _, o in ipairs(model:GetChildren()) do
        if o:GetAttribute("CAT_OVL") and o:IsA("BasePart") then
            local base = model:FindFirstChild(o:GetAttribute("CAT_FOR") or "")
            if base then pcall(function() o.Color = base.Color end) end
        end
    end
    if live then pcall(applyAnims, model, st) end
    if live then
        local okM, status = pcall(XT.applyMood, model, st)
        XT.lastMood = okM and status or ("erro: " .. tostring(status))
    end
    if live then
        pcall(XT.scaleAccessories, model)
        task.delay(0.5, function() if model.Parent then pcall(XT.scaleAccessories, model) end end)
    end
    return missing, lastErr
end

local function descToState(d)
    local st = emptyState()
    local okA, list = pcall(function() return d:GetAccessories(true) end)
    if okA and type(list) == "table" then
        for _, a in ipairs(list) do
            local t = a.AccessoryType.Name
            st.acc[t] = st.acc[t] or {}
            table.insert(st.acc[t], a.AssetId)
        end
    end
    for _, k in ipairs(DESC_PROPS) do
        local ok, v = pcall(function() return d[k] end)
        if ok and type(v) == "number" and v > 0 then st.prop[k] = v end
    end
    for _, k in ipairs(COLOR_KEYS) do
        local ok, c = pcall(function() return d[k] end)
        if ok and typeof(c) == "Color3" then st.colors[k] = { c.R, c.G, c.B } end
    end
    -- v5.24: proporcoes do corpo (altura, largura, profundidade, cabeca, tipo, proporcao) vem junto na copia do avatar
    st.scale = st.scale or {}
    for key, prop in pairs(XT.SCALE_DESC) do
        local ok, v = pcall(function() return d[prop] end)
        if ok and XT.scaleOk(key, v) then st.scale[key] = v end
    end
    return st
end

---------------------------------------------------------------- aplicar + cache de restauracao
local cache = { items = {} }
local applying, dirty, applyToken = false, false, 0
local restoreWindow = { t = 0, n = 0 }
local refreshLivePreview  -- definido na secao PREVIEW AO VIVO

local function snapshot(char)
    local items = {}
    for _, ch in ipairs(char:GetChildren()) do
        if isTracked(ch) then
            local ok, cl = pcall(function() return ch:Clone() end)
            if ok and cl then items[#items + 1] = cl end
        end
    end
    cache.items = items
end

-- v3.4: edicoes da aba EDIT (posicao/rotacao/tamanho de acessorios) guardadas em state.accEdit:
-- { ["Nome#n"] = { c0 = {12 numeros}, sz = {x,y,z}, o0 = C0 original, osz = tamanho original } }
-- "n" = ordem entre acessorios de mesmo nome. NAO entra no heavySig: editar nao dispara reaplicacao completa.
-- Sem locals de topo (limite de 200): tudo em XT.
XT.accKey = function(char, acc)
    local n = 0
    for _, ch in ipairs(char:GetChildren()) do
        if ch:IsA("Accessory") and ch.Name == acc.Name then
            n = n + 1
            if ch == acc then return acc.Name .. "#" .. n end
        end
    end
    return nil
end

XT.cfPack = function(cf) return { cf:GetComponents() } end

XT.cfUnpack = function(t)
    if type(t) ~= "table" or #t ~= 12 then return nil end
    for i = 1, 12 do
        local v = t[i]
        if type(v) ~= "number" or v ~= v or v == math.huge or v == -math.huge then return nil end
    end
    if math.abs(t[1]) > 1000 or math.abs(t[2]) > 1000 or math.abs(t[3]) > 1000 then return nil end
    return CFrame.new(table.unpack(t))
end

XT.vecUnpack = function(t)
    if type(t) ~= "table" or #t ~= 3 then return nil end
    for i = 1, 3 do
        local v = t[i]
        if type(v) ~= "number" or v ~= v or v < 0.01 or v > 2048 then return nil end
    end
    return Vector3.new(t[1], t[2], t[3])
end

-- valida/normaliza um accEdit vindo de arquivo ou codigo (no maximo 100 entradas)
XT.cleanAccEdit = function(src)
    local out, n = {}, 0
    if type(src) ~= "table" then return out end
    for k, rec in pairs(src) do
        if type(k) == "string" and #k <= 80 and type(rec) == "table" and n < 100 then
            local r = {}
            if XT.cfUnpack(rec.c0) then r.c0 = rec.c0 end
            if XT.cfUnpack(rec.o0) then r.o0 = rec.o0 end
            if XT.vecUnpack(rec.sz) then r.sz = rec.sz end
            if XT.vecUnpack(rec.osz) then r.osz = rec.osz end
            if r.c0 or r.sz then out[k] = r n = n + 1 end
        end
    end
    return out
end

XT.applyAccEdits = function(char)
    local edits = state.accEdit
    if type(edits) ~= "table" or next(edits) == nil then return end
    local counts = {}
    for _, acc in ipairs(char:GetChildren()) do
        if acc:IsA("Accessory") then
            counts[acc.Name] = (counts[acc.Name] or 0) + 1
            local rec = edits[acc.Name .. "#" .. counts[acc.Name]]
            local h = rec and acc:FindFirstChild("Handle")
            if h then
                local c0, sz = XT.cfUnpack(rec.c0), XT.vecUnpack(rec.sz)
                if c0 then
                    for _, w in ipairs(h:GetChildren()) do
                        if w:IsA("JointInstance") then pcall(function() w.C0 = c0 end) XT.guardSnap(w) break end
                    end
                end
                if sz then pcall(function() h.Size = sz end) end
            end
        end
    end
end

-- depois de editar, refaz o cache de restauracao (debounce) para o respawn de itens usar os valores editados
XT.accEditSoon = function()
    XT.accEditTok = (XT.accEditTok or 0) + 1
    local my = XT.accEditTok
    task.delay(0.5, function()
        if my ~= XT.accEditTok or applying then return end
        local _, ch = getHum()
        if ch and ch.Parent then pcall(snapshot, ch) end
    end)
end

local function applyState()
    if applying then dirty = true return end
    applying = true
    repeat
        dirty = false
        local hum, char = getHum()
        if hum and char then
            if not orig then takeOriginal(char) end
            local mode = XT.classify(state)
            if XT.pvDebug then print("[CAT apply] modo=" .. mode) end
            if mode == "acc" then
                -- v5.18: so acessorios/roupas mudaram => tira/poe apenas o que saiu/entrou (sem resetModel nem regraft)
                local last = XT.lastApplied
                XT.incrBusy = true   -- o restaurador de itens (ChildRemoved) nao ressuscita o que acabamos de tirar
                local okA, missA = pcall(XT.applyAccDiff, char, state, last and last.heavy or {})
                if not okA then
                    XT.lastApplied = nil
                    dirty = true   -- cai no caminho completo na proxima volta do loop
                    notify("Falha no apply incremental (refazendo completo): " .. tostring(missA))
                else
                    if missA > 0 then notify(("%d item(ns) não carregaram"):format(missA)) end
                    pcall(XT.scaleAccessories, char)
                    task.delay(0.5, function() if char.Parent then pcall(XT.scaleAccessories, char) end end)
                    pcall(XT.applyAccEdits, char)
                    local rest = XT.accRest or "none"
                    if rest ~= "none" then pcall(XT.applyFast, char, state, rest) end
                    XT.markApplied(char, state, missA == 0)   -- falta de asset => proximo apply refaz tudo
                    pcall(snapshot, char)
                    task.delay(0.35, function()   -- o weld do acessorio nasce depois do apply
                        if char.Parent and not applying then
                            pcall(XT.applyAccEdits, char)
                            pcall(snapshot, char)
                        end
                    end)
                    if XT.pv and XT.pv.refreshAcc then XT.pv.refreshAcc()   -- v5.19: preview so troca o que mudou
                    elseif refreshLivePreview then refreshLivePreview() end
                end
                task.delay(0.6, function() XT.incrBusy = false end)
            elseif mode ~= "full" then
                -- v3.3: so cor e/ou animacao mudaram => sem resetModel/graftAll/snapshot
                local okf, errf = pcall(XT.applyFast, char, state, mode)
                if not okf then
                    XT.lastApplied = nil
                    dirty = true   -- cai no caminho completo na proxima volta do loop
                    notify("Falha no apply rápido (refazendo completo): " .. tostring(errf))
                elseif mode ~= "none" and not XT.previewLive and refreshLivePreview then
                    refreshLivePreview()   -- com o espelho ao vivo ativo, cor/pose ja chegam sozinhas
                end
            else
                local okc, missing, err = pcall(applyStateTo, char, state, true)
                if not okc then missing, err = nil, missing end
                if missing == nil then
                    notify("Falha ao aplicar: " .. tostring(err))
                elseif missing > 0 then
                    notify(("%d item(ns) não carregaram (%s)"):format(missing, tostring(err or "asset indisponível")))
                end
                if char.Parent then
                    pcall(XT.applyAccEdits, char)
                    task.delay(0.35, function()   -- o weld do acessorio pode nascer depois do apply
                        if char.Parent and not applying then
                            pcall(XT.applyAccEdits, char)
                            pcall(snapshot, char)
                        end
                    end)
                    snapshot(char)
                end
                XT.markApplied(char, state, okc and missing == 0)   -- falha/asset faltando => proximo apply refaz tudo
                if refreshLivePreview then refreshLivePreview() end
                local notes = {}
                if methodUsed then
                    notes[#notes + 1] = "Partes do corpo: " .. methodUsed
                    methodUsed = nil
                end
                local ls = XT.lastScale
                XT.lastScale = nil
                if ls then
                    if ls.err then notes[#notes + 1] = "Escala falhou: " .. ls.err end
                    if ls.r then
                        if ls.r.changed then
                            notes[#notes + 1] = ("Escala aplicada pelo script (partes %.1f → %.1f)"):format(ls.r.before, ls.r.after)
                        end
                        if ls.r.note then notes[#notes + 1] = ls.r.note end
                    end
                end
                local lm = XT.lastMood
                if lm ~= nil and lm ~= "ok" and lm ~= XT.moodNote then notes[#notes + 1] = "Animação facial: " .. lm end
                XT.moodNote = lm
                if #notes > 0 then notify(table.concat(notes, "  •  ")) end
            end
        end
    until not dirty
    applying = false
end

local function scheduleApply()
    applyToken += 1
    local my = applyToken
    task.delay(0.3, function()
        if my == applyToken then task.spawn(applyState) end
    end)
end

local function unequipAll()
    state = emptyState()
    XT.items.baseLoaded, XT.items.rows = false, {}   -- v5.21: a aba ITENS volta a ler o avatar real
    active = false
    equippedPreset = nil
    cache.items = {}
    XT.lastApplied = nil
    task.spawn(function()
        while applying do task.wait() end
        applying = true
        local hum, char = getHum()
        if hum and char and orig then pcall(applyStateTo, char, emptyState(), true) end
        applying = false
        if refreshLivePreview then refreshLivePreview() end
    end)
end

-- reaplica quando o personagem renasce; restaura itens removidos pelo jogo a partir do cache
-- v5.12: respawn => o jogo costuma recolocar a aparencia padrao depois do spawn; sem esperar, a skin aparece, some, aparece...
-- Espera ate nao entrar/sair nenhum descendente do personagem por SETTLE_QUIET segundos (maximo SETTLE_MAX). Ajuste aqui se precisar.
XT.SETTLE_QUIET, XT.SETTLE_MAX = 1.0, 4
XT.waitAppearanceSettled = function(char, quiet, maxWait)
    local last = os.clock()
    local c1 = char.DescendantAdded:Connect(function() last = os.clock() end)
    local c2 = char.DescendantRemoving:Connect(function() last = os.clock() end)
    local t0 = os.clock()
    while char.Parent and os.clock() - t0 < maxWait and os.clock() - last < quiet do task.wait(0.1) end
    c1:Disconnect()
    c2:Disconnect()
end

local charConn
local function hookChar(char, fresh)
    if charConn then charConn:Disconnect() charConn = nil end
    orig = nil
    local hum = char:WaitForChild("Humanoid", 10)
    if not hum then return end
    local t0 = os.clock()
    while os.clock() - t0 < 6 do
        local ok, loaded = pcall(function() return LP:HasAppearanceLoaded() end)
        if not ok or loaded then break end
        task.wait(0.2)
    end
    if not char.Parent then return end
    -- espera o corpo e o Animate existirem (respawn) antes de pegar o original / reaplicar
    local t1 = os.clock()
    while char.Parent and os.clock() - t1 < 5 and not (char:FindFirstChild("Head") and char:FindFirstChild("Animate")) do
        task.wait(0.1)
    end
    if not char.Parent then return end
    if fresh and active then
        local ts = os.clock()
        XT.waitAppearanceSettled(char, XT.SETTLE_QUIET, XT.SETTLE_MAX)
        print(("[CAT respawn] aparência estabilizou em %.1fs"):format(os.clock() - ts))
        if not char.Parent or LP.Character ~= char then return end
    end
    takeOriginal(char)
    pcall(XT.guardAttach, char)   -- v5.11: vigia dos itens neste personagem
    if refreshLivePreview then refreshLivePreview() end
    if active then
        -- reaplica a skin ao renascer (rodada unica e certeira, apos o jogo estabilizar)
        task.spawn(function()
            applying = false
            lastAnimSig = ""
            XT.lastApplied = nil   -- forcado: garante aplicacao mesmo que o jogo tenha recolocado a aparencia padrao
            applyState()
        end)
    end
    charConn = char.ChildRemoved:Connect(function(ch)
        if not active or applying or XT.incrBusy or not isTracked(ch) then return end
        if hum.Health <= 0 or not char.Parent then return end
        local now = os.clock()
        if now - restoreWindow.t > 1 then restoreWindow.t = now restoreWindow.n = 0 end
        restoreWindow.n += 1
        if restoreWindow.n > 10 then return end
        for _, src in ipairs(cache.items) do
            if src.ClassName == ch.ClassName and src.Name == ch.Name then
                local cl = src:Clone()
                if cl:IsA("Accessory") then pcall(function() hum:AddAccessory(cl) end)
                else cl.Parent = char end
                break
            end
        end
    end)
end

---------------------------------------------------------------- v5.15: SKIN COMPARTILHADA (relay WebSocket)
-- Quem roda este script e se conecta ao mesmo relay (mesmo canal + mesmo servidor do Roblox) ve a skin dos outros.
-- Cada cliente publica o proprio estado (acc, partes do corpo, roupas, cores) e aplica LOCALMENTE nos personagens dos outros.
-- NAO e compartilhado: animacoes, emotes, escala, edicoes da aba EDIT (o Animate dos outros roda no cliente deles).
-- Config (opcional, antes de executar o script):  getgenv().CATALAGO_SHARE = { url = "ws://HOST:8787", channel = "meucanal" }
-- Controle em runtime: getgenv().CATALAGO_SHARE_API.start() / .stop() / .status()
-- Sem locals de topo (limite de 200): tudo em do-block + XT.
do
    local MPS_ = MPS
    local SH = { running = false, ready = false, ws = nil, token = 0, peers = {}, queue = {}, resend = false, rejected = {} }
    XT.share = SH
    SH.cfg = {
        url = "wss://catalago-relay.onrender.com", -- relay no Render (URL fixa)
        channel = "meucanal",       -- so enxerga quem usa o mesmo canal
        verifyAssetType = true,     -- confere o tipo do asset recebido (GetProductInfo) antes de carregar
        publishEvery = 0.5,         -- segundos entre checagens do proprio estado
    }
    local user = genv.CATALAGO_SHARE
    if type(user) == "table" then for k, v in pairs(user) do SH.cfg[k] = v end end

    local MAX_BYTES, MAX_PER_TYPE, MAX_TOTAL = 12000, 12, 40
    local SHARE_PROPS = { "Shirt", "Pants", "GraphicTShirt", "Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg" }

    local ACC_TYPES = {}
    for _, it in ipairs(Enum.AccessoryType:GetEnumItems()) do ACC_TYPES[it.Name] = true end

    -- Nomes de Enum.AssetType aceitos como "visual de avatar". Lista minha (nao validada em jogo): se um item legitimo for
    -- rejeitado, o log [CAT share] mostra o nome do tipo; acrescente aqui.
    local ALLOWED_ASSET = {}
    for _, n in ipairs({ "Hat", "TShirt", "Shirt", "Pants", "Head", "Face", "Torso", "RightArm", "LeftArm", "LeftLeg", "RightLeg",
        "HairAccessory", "FaceAccessory", "NeckAccessory", "ShoulderAccessory", "FrontAccessory", "BackAccessory", "WaistAccessory",
        "TShirtAccessory", "ShirtAccessory", "PantsAccessory", "JacketAccessory", "SweaterAccessory", "ShortsAccessory",
        "LeftShoeAccessory", "RightShoeAccessory", "DressSkirtAccessory", "EyebrowAccessory", "EyelashAccessory", "DynamicHead" }) do
        ALLOWED_ASSET[n] = true
    end

    local function say(msg)
        print("[CAT share] " .. msg)
        if notify then pcall(notify, "Compartilhar: " .. msg) end
    end

    local function validId(v)
        return type(v) == "number" and v == v and v > 0 and v < 2 ^ 53 and v == math.floor(v)
    end

    -- Reduz QUALQUER estado (proprio ou recebido) ao subconjunto compartilhavel, com limites. Nunca confia no formato.
    local function sanitize(st)
        if type(st) ~= "table" then return nil end
        local out = { acc = {}, prop = {}, colors = {}, emotes = {}, scale = {}, accEdit = {} }
        local total = 0
        if type(st.acc) == "table" then
            for t, list in pairs(st.acc) do
                if type(t) == "string" and ACC_TYPES[t] and type(list) == "table" then
                    local l = {}
                    for i = 1, math.min(#list, MAX_PER_TYPE) do
                        local id = list[i]
                        if validId(id) and total < MAX_TOTAL then l[#l + 1] = id total += 1 end
                    end
                    if #l > 0 then out.acc[t] = l end
                end
            end
        end
        if type(st.prop) == "table" then
            for _, k in ipairs(SHARE_PROPS) do
                local v = st.prop[k]
                if validId(v) then out.prop[k] = v end
            end
        end
        if type(st.colors) == "table" then
            for _, k in ipairs(COLOR_KEYS) do
                local c = st.colors[k]
                if type(c) == "table" then
                    local r, g, b = c[1], c[2], c[3]
                    local function ok01(x) return type(x) == "number" and x == x and x >= 0 and x <= 1 end
                    if ok01(r) and ok01(g) and ok01(b) then out.colors[k] = { r, g, b } end
                end
            end
        end
        return out
    end

    -- assinatura canonica (ordem fixa) para detectar mudanca sem depender da ordem de pairs
    local function canon(st)
        local parts, types = {}, {}
        for t in pairs(st.acc) do types[#types + 1] = t end
        table.sort(types)
        for _, t in ipairs(types) do
            local ids = {}
            for i, id in ipairs(st.acc[t]) do ids[i] = string.format("%.0f", id) end
            parts[#parts + 1] = "a:" .. t .. "=" .. table.concat(ids, ",")
        end
        for _, k in ipairs(SHARE_PROPS) do
            if st.prop[k] then parts[#parts + 1] = "p:" .. k .. "=" .. string.format("%.0f", st.prop[k]) end
        end
        for _, k in ipairs(COLOR_KEYS) do
            local c = st.colors[k]
            if c then parts[#parts + 1] = string.format("c:%s=%.4f,%.4f,%.4f", k, c[1], c[2], c[3]) end
        end
        return table.concat(parts, ";")
    end

    ---------------------------------------------------------------- verificacao do tipo do asset
    local typeCache = {}   -- id -> nome do AssetType | false (id existe mas tipo desconhecido)
    local function assetTypeName(id)
        local c = typeCache[id]
        if c ~= nil then return c end
        local ok, info = pcall(function() return MPS_:GetProductInfo(id, Enum.InfoType.Asset) end)
        if not ok then return nil end   -- falha de rede: nao grava, tenta de novo depois
        local name = false
        if type(info) == "table" and type(info.AssetTypeId) == "number" then
            local ok2, item = pcall(function() return Enum.AssetType:FromValue(info.AssetTypeId) end)
            if ok2 and item then name = item.Name end
        end
        typeCache[id] = name
        return name
    end

    -- devolve copia do estado so com os ids cujo tipo e permitido
    local function filterVerified(st)
        local ids, seen = {}, {}
        local function add(id) if not seen[id] then seen[id] = true ids[#ids + 1] = id end end
        for _, l in pairs(st.acc) do for _, id in ipairs(l) do add(id) end end
        for _, v in pairs(st.prop) do add(v) end
        local pending = 0
        for _, id in ipairs(ids) do
            if typeCache[id] == nil then
                pending += 1
                task.spawn(function() assetTypeName(id) pending -= 1 end)
            end
        end
        local t0 = os.clock()
        while pending > 0 and os.clock() - t0 < 12 do task.wait(0.1) end
        local function good(id)
            local n = typeCache[id]
            if n and ALLOWED_ASSET[n] then return true end
            if not SH.rejected[id] then
                SH.rejected[id] = true
                print(("[CAT share] id %.0f rejeitado (tipo: %s)"):format(id, tostring(n)))
            end
            return false
        end
        local out = { acc = {}, prop = {}, colors = st.colors, emotes = {}, scale = {}, accEdit = {} }
        for t, l in pairs(st.acc) do
            local nl = {}
            for _, id in ipairs(l) do if good(id) then nl[#nl + 1] = id end end
            if #nl > 0 then out.acc[t] = nl end
        end
        for k, v in pairs(st.prop) do if good(v) then out.prop[k] = v end end
        return out
    end

    ---------------------------------------------------------------- aplicar no personagem de outro jogador
    -- applyStateTo usa o `orig` GLOBAL (original do SEU personagem). Aqui cada jogador remoto tem o proprio `orig`, trocado so durante a
    -- aplicacao. A parte que yielda (carregar assets) roda ANTES da troca; a troca em si e sincrona.
    local function applyNow(peer, plr, char, st)
        while applying do task.wait() end
        applying = true
        local sOrig, sAnim, sLast, sMethod = orig, lastAnimSig, XT.lastApplied, methodUsed
        local ok, missing, err = pcall(function()
            if peer.char ~= char or not peer.orig then
                takeOriginal(char)
                peer.orig, peer.char = orig, char
            end
            orig = peer.orig
            return applyStateTo(char, st, false)   -- live=false: sem escala/animacao/mood (dependem do SEU personagem)
        end)
        orig, lastAnimSig, XT.lastApplied, methodUsed = sOrig, sAnim, sLast, sMethod
        applying = false
        if dirty then task.spawn(applyState) end   -- um apply local pedido durante o nosso foi adiado: dispara agora
        if not ok then print("[CAT share] erro ao aplicar em " .. plr.Name .. ": " .. tostring(missing)) return false end
        if missing == nil then print("[CAT share] falha ao aplicar em " .. plr.Name .. ": " .. tostring(err)) return false end
        if missing > 0 then print(("[CAT share] %s: %d item(ns) nao carregaram"):format(plr.Name, missing)) end
        return true
    end

    local function applyPeer(uid)
        local peer = SH.peers[uid]
        local plr = Players:GetPlayerByUserId(uid)
        if not peer or not plr or plr == LP then return end
        local char = plr.Character
        if not char or not char.Parent then return end   -- CharacterAdded recoloca na fila
        if not char:WaitForChild("Humanoid", 10) then return end
        local t0 = os.clock()
        while os.clock() - t0 < 6 do
            local okL, loaded = pcall(function() return plr:HasAppearanceLoaded() end)
            if not okL or loaded then break end
            task.wait(0.2)
        end
        if peer.char ~= char then XT.waitAppearanceSettled(char, XT.SETTLE_QUIET, XT.SETTLE_MAX) end
        peer = SH.peers[uid]
        if not peer or plr.Character ~= char or not char.Parent then return end
        local sig = peer.sig
        local st = peer.st
        if SH.cfg.verifyAssetType then st = filterVerified(st) end
        preload(collectIds(st))
        peer = SH.peers[uid]
        if not peer or peer.sig ~= sig or plr.Character ~= char or not char.Parent then
            SH.queue[uid] = true   -- mudou enquanto carregava: refaz com o estado novo
            return
        end
        if applyNow(peer, plr, char, st) then
            peer.applied = sig
            pcall(function() char:SetAttribute("CAT_SHARED", sig) end)
        end
    end

    -- remove a skin compartilhada de um personagem (volta ao original dele)
    local function revertPeer(peer, plr)
        local char = plr and plr.Character
        if not peer or not peer.orig or peer.char ~= char or not char or not char.Parent then return end
        while applying do task.wait() end
        applying = true
        local sOrig, sAnim, sLast, sMethod = orig, lastAnimSig, XT.lastApplied, methodUsed
        orig = peer.orig
        pcall(applyStateTo, char, emptyState(), false)
        orig, lastAnimSig, XT.lastApplied, methodUsed = sOrig, sAnim, sLast, sMethod
        applying = false
        if dirty then task.spawn(applyState) end
        pcall(function() char:SetAttribute("CAT_SHARED", nil) end)
    end

    SH.clearPeer = function(uid)
        local peer = SH.peers[uid]
        SH.peers[uid] = nil
        SH.queue[uid] = nil
        if peer then task.spawn(revertPeer, peer, Players:GetPlayerByUserId(uid)) end
    end

    SH.setPeer = function(uid, st)
        local sig = canon(st)
        if sig == "" then SH.clearPeer(uid) return end
        local peer = SH.peers[uid]
        if peer and peer.sig == sig then return end
        if peer then
            peer.st, peer.sig = st, sig
        else
            SH.peers[uid] = { st = st, sig = sig }
        end
        SH.queue[uid] = true
    end

    ---------------------------------------------------------------- rede
    local function roomName()
        local job = game.JobId
        if job == "" then job = "place" .. tostring(game.PlaceId) end
        return tostring(SH.cfg.channel) .. "|" .. job
    end

    SH.send = function(tbl)
        local ws = SH.ws
        if not ws or not SH.ready then return false end
        local ok, js = pcall(function() return HttpService:JSONEncode(tbl) end)
        if not ok then return false end
        if #js > MAX_BYTES then say("estado grande demais para enviar (" .. #js .. " bytes)") return false end
        local sent = pcall(function() ws:Send(js) end)
        if sent then SH.lastTx = os.clock() end   -- v5.16: so para o painel de info
        return sent
    end

    SH.onMessage = function(raw)
        if type(raw) ~= "string" or #raw > MAX_BYTES * 2 then return end
        local ok, msg = pcall(function() return HttpService:JSONDecode(raw) end)
        if not ok or type(msg) ~= "table" then return end
        SH.lastRx = os.clock()   -- v5.16: so para o painel de info
        local uid = msg.uid
        if type(uid) ~= "number" or uid ~= math.floor(uid) or uid == LP.UserId then return end
        if msg.t == "state" then
            local st = sanitize(msg.st)
            if st then SH.setPeer(uid, st) end
        elseif msg.t == "clear" or msg.t == "leave" then
            SH.clearPeer(uid)
        end
    end

    local function connectOnce(tok)
        local okW, WS = pcall(function() return WebSocket end)
        if not okW or type(WS) ~= "table" or type(WS.connect) ~= "function" then
            say("este executor nao tem WebSocket.connect")
            SH.err = "executor sem WebSocket"
            return false
        end
        local ok, ws = pcall(function() return WS.connect(SH.cfg.url) end)
        if not ok or not ws then
            SH.err = ok and "sem resposta" or tostring(ws):sub(1, 40)
            return false
        end
        SH.ws = ws
        ws.OnMessage:Connect(function(m) if SH.token == tok then SH.onMessage(m) end end)
        ws.OnClose:Connect(function()
            if SH.token == tok and SH.ws == ws then SH.ready = false SH.ws = nil SH.err = "conexao fechada" end
        end)
        SH.ready = true
        SH.err, SH.since = nil, os.clock()
        SH.send({ t = "hello", v = 1, room = roomName(), uid = LP.UserId })
        SH.resend = true
        return true
    end

    local function netLoop(tok)
        local backoff = 2
        while SH.running and SH.token == tok do
            if not SH.ws then
                if connectOnce(tok) then
                    say("conectado (canal " .. tostring(SH.cfg.channel) .. ")")
                    backoff = 2
                    SH.fails = 0
                else
                    SH.fails = (SH.fails or 0) + 1
                    task.wait(backoff)
                    backoff = math.min(backoff * 2, 30)
                end
            else
                task.wait(1)
            end
        end
    end

    local function publishLoop(tok)
        local lastSig = nil
        local lastPing = os.clock()
        while SH.running and SH.token == tok do
            if SH.ws and SH.ready then
                local mine = active and sanitize(state) or nil
                local sig = mine and canon(mine) or ""
                if sig == "" then mine = nil end
                if sig ~= lastSig or SH.resend then
                    SH.resend = false
                    local payload = mine and { t = "state", st = mine } or { t = "clear" }
                    if SH.send(payload) then lastSig = sig end
                end
                if os.clock() - lastPing > 240 then   -- keepalive: hosts gratis (ex.: Render) hibernam sem trafego por ~15 min
                    lastPing = os.clock()
                    SH.send({ t = "ping" })
                end
            else
                lastSig = nil
            end
            task.wait(SH.cfg.publishEvery)
        end
    end

    local function workerLoop(tok)
        while SH.running and SH.token == tok do
            local uid = next(SH.queue)
            if uid == nil then
                task.wait(0.2)
            else
                SH.queue[uid] = nil
                local ok, e = pcall(applyPeer, uid)
                if not ok then print("[CAT share] applyPeer: " .. tostring(e)) end
            end
        end
    end

    ---------------------------------------------------------------- jogadores / respawn
    local function watchPlayer(plr)
        if plr == LP then return end
        SH.conns[#SH.conns + 1] = plr.CharacterAdded:Connect(function()
            if SH.peers[plr.UserId] then SH.queue[plr.UserId] = true end
        end)
        if plr.Character and SH.peers[plr.UserId] then SH.queue[plr.UserId] = true end
    end

    SH.conns = {}
    SH.start = function()
        if SH.running then return end
        local url = SH.cfg.url
        if type(url) ~= "string" or url == "" then say("sem url: defina getgenv().CATALAGO_SHARE = { url = \"ws://HOST:PORTA\" }") return end
        SH.running = true
        SH.token += 1
        local tok = SH.token
        for _, plr in ipairs(Players:GetPlayers()) do watchPlayer(plr) end
        SH.conns[#SH.conns + 1] = Players.PlayerAdded:Connect(watchPlayer)
        SH.conns[#SH.conns + 1] = Players.PlayerRemoving:Connect(function(plr) SH.clearPeer(plr.UserId) end)
        task.spawn(netLoop, tok)
        task.spawn(publishLoop, tok)
        task.spawn(workerLoop, tok)
    end

    SH.stop = function()
        if not SH.running then return end
        SH.running = false
        SH.token += 1
        if SH.ws and SH.ready then SH.send({ t = "clear" }) end
        local ws = SH.ws
        SH.ws, SH.ready = nil, false
        if ws then pcall(function() ws:Close() end) end
        for _, c in ipairs(SH.conns) do pcall(function() c:Disconnect() end) end
        SH.conns = {}
        for uid in pairs(SH.peers) do SH.clearPeer(uid) end
    end

    SH.status = function()
        local n = 0
        for _ in pairs(SH.peers) do n += 1 end
        return { running = SH.running, connected = SH.ready, peers = n, url = SH.cfg.url, channel = SH.cfg.channel }
    end

    genv.CATALAGO_SHARE_API = { start = SH.start, stop = SH.stop, status = SH.status }
    track({ Disconnect = function() SH.stop() genv.CATALAGO_SHARE_API = nil end })   -- unload() desconecta tudo em conns
    if type(SH.cfg.url) == "string" and SH.cfg.url ~= "" then task.spawn(SH.start) end
end

---------------------------------------------------------------- GUI base
local function guiParent()
    local ok, p = pcall(function() return gethui and gethui() end)
    if ok and p then return p end
    ok, p = pcall(function() return game:GetService("CoreGui") end)
    if ok and p then return p end
    return LP:WaitForChild("PlayerGui")
end

local C = {
    bg      = Color3.fromRGB(18, 18, 28),
    side    = Color3.fromRGB(12, 12, 20),
    card    = Color3.fromRGB(32, 32, 52),
    btn     = Color3.fromRGB(44, 44, 70),
    accent  = Color3.fromRGB(100, 88, 255),
    good    = Color3.fromRGB(38, 200, 110),
    bad     = Color3.fromRGB(240, 60, 80),
    text    = Color3.fromRGB(240, 240, 255),
    dim     = Color3.fromRGB(130, 130, 170),
    shadow  = Color3.fromRGB(8, 8, 14),
    rim     = Color3.fromRGB(55, 55, 85),
}

local gui = mk("ScreenGui", {
    Name = "CATALAGO_GUI", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 999999,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
-- desativa as margens de proteção de tela (notch / barras do Roblox)
pcall(function() gui.ScreenInsets = Enum.ScreenInsets.None end)
pcall(function() gui.SafeAreaCompatibility = Enum.SafeAreaCompatibility.None end)
gui.Parent = guiParent()

local function corner(o, r) mk("UICorner", { CornerRadius = UDim.new(0, r or 8) }, o) return o end

local function tw(o, t, props, style, dir, delay)
    local tr = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quint,
        dir or Enum.EasingDirection.Out, 0, false, delay or 0), props)
    tr:Play()
    return tr
end

local function lip(o, px)
    px = px or 5
    local h = o.Size.Y.Offset
    local frac = (h > 0) and math.clamp(px / h, 0.02, 0.28) or 0.1
    local top = Color3.new(1, 1, 1)
    local bot = Color3.new(0.62, 0.62, 0.62)
    local g = Instance.new("UIGradient")
    g.Rotation = 90
    g.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0,              top),
        ColorSequenceKeypoint.new(math.max(0, 1 - frac - 0.001), top),
        ColorSequenceKeypoint.new(1 - frac,       bot),
        ColorSequenceKeypoint.new(1,              bot),
    })
    g.Parent = o
    local stroke = mk("UIStroke", {
        Color = C.shadow, Thickness = 1.2,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Transparency = 0.55,
    }, o)
    return o
end

local function button(text, parent, size, pos, color, cb)
    local b = mk("TextButton", {
        Text = text, Size = size, Position = pos or UDim2.new(),
        BackgroundColor3 = color or C.btn,
        TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 13,
        AutoButtonColor = false, TextWrapped = true,
    }, parent)
    corner(b, 9)
    lip(b, 5)
    local sc = mk("UIScale", { Name = "Press", Scale = 1 }, b)
    b.MouseEnter:Connect(function() tw(sc, 0.13, { Scale = 1.045 }) end)
    b.MouseLeave:Connect(function() tw(sc, 0.13, { Scale = 1 }) end)
    b.MouseButton1Down:Connect(function() tw(sc, 0.07, { Scale = 0.94 }) end)
    b.MouseButton1Up:Connect(function() tw(sc, 0.22, { Scale = 1.03 }, Enum.EasingStyle.Back) end)
    if cb then b.MouseButton1Click:Connect(cb) end
    return b
end

local function label(text, parent, size, pos, ts, color, align)
    return mk("TextLabel", {
        Text = text, Size = size, Position = pos or UDim2.new(),
        BackgroundTransparency = 1, TextColor3 = color or C.text,
        Font = Enum.Font.Gotham, TextSize = ts or 13,
        TextXAlignment = align or Enum.TextXAlignment.Left, TextWrapped = true,
    }, parent)
end

local function icon(kind, parent, size, color)
    color = color or C.text
    local box = mk("Frame", {
        Name = "Icon_" .. kind, Size = UDim2.fromOffset(size, size),
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        BackgroundTransparency = 1, Active = false,
    }, parent)
    local function bar(len, thick, x, y, rot)
        local f = mk("Frame", {
            Size = UDim2.fromOffset(len, thick), AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromOffset(x, y), Rotation = rot or 0,
            BackgroundColor3 = color, BorderSizePixel = 0, Active = false,
        }, box)
        corner(f, thick / 2)
    end
    local s, t = size, math.max(2, math.floor(size * 0.14 + 0.5))
    if kind == "menu" then
        for i = 1, 3 do
            local y = s * (0.22 + 0.28 * (i - 1))
            bar(s * 0.76, t, s / 2, y, 0)
        end
    elseif kind == "search" then
        local r = s * 0.28
        local cx, cy = s * 0.42, s * 0.42
        local segs = 12
        for i = 0, segs - 1 do
            local a = math.rad(i * 360 / segs)
            bar(r * 0.5, t, cx + r * math.cos(a), cy + r * math.sin(a), math.deg(a) + 90)
        end
        bar(s * 0.3, t, s * 0.7, s * 0.68, -45)
    elseif kind == "filter" then
        bar(s * 0.76, t, s / 2, s * 0.28, 0)
        bar(s * 0.52, t, s / 2, s / 2, 0)
        bar(s * 0.28, t, s / 2, s * 0.72, 0)
    elseif kind == "plus" then
        bar(s * 0.68, t, s / 2, s / 2, 0)
        bar(s * 0.68, t, s / 2, s / 2, 90)
    elseif kind == "play" then
        -- triangulo preenchido: fatias horizontais que crescem ate o meio e voltam a diminuir
        local n = 9
        for i = 1, n do
            local fy = 0.2 + 0.6 * (i - 0.5) / n
            local f = 1 - math.abs(fy - 0.5) / 0.3
            local len = math.max(s * 0.5 * f, t)
            bar(len, s * 0.6 / n + 0.6, s * 0.32 + len / 2, s * fy, 0)
        end
    elseif kind == "pause" then
        bar(s * 0.56, t * 1.5, s * 0.36, s / 2, 90)
        bar(s * 0.56, t * 1.5, s * 0.64, s / 2, 90)
    elseif kind == "minimize" then
        bar(s * 0.7, t, s / 2, s * 0.72, 0)
    elseif kind == "expand" then
        bar(s * 0.62, t, s / 2, s * 0.2, 0)
        bar(s * 0.62, t, s / 2, s * 0.8, 0)
        bar(s * 0.62, t, s * 0.2, s / 2, 90)
        bar(s * 0.62, t, s * 0.8, s / 2, 90)
    elseif kind == "check" then
        bar(s * 0.32, t, s * 0.3, s * 0.62, 45)
        bar(s * 0.62, t, s * 0.59, s * 0.52, -45)
    elseif kind == "chevron" then
        bar(s * 0.44, t, s * 0.34, s * 0.5, 45)
        bar(s * 0.44, t, s * 0.66, s * 0.5, -45)
    elseif kind == "close" then
        bar(s * 0.68, t, s / 2, s / 2, 45)
        bar(s * 0.68, t, s / 2, s / 2, -45)
    elseif kind == "reset" then
        local segs2, r2 = 10, s * 0.3
        for i = 0, segs2 - 1 do
            local a = math.rad(i * 270 / segs2)
            bar(r2 * 0.55, t, s / 2 + r2 * math.cos(a), s / 2 + r2 * math.sin(a), math.deg(a) + 90)
        end
        bar(s * 0.26, t, s * 0.68, s * 0.32, 0)
        bar(s * 0.26, t, s * 0.68, s * 0.32, 90)
    elseif kind == "hide" then
        bar(s * 0.68, t, s / 2, s * 0.4, 0)
        bar(s * 0.3, t, s * 0.3, s * 0.56, -30)
        bar(s * 0.3, t, s * 0.7, s * 0.56, 30)
    elseif kind == "exit" then
        bar(s * 0.6, t, s / 2, s / 2, 45)
        bar(s * 0.6, t, s / 2, s / 2, -45)
        bar(s * 0.76, t, s / 2, s * 0.14, 0)
    elseif kind == "save" then
        bar(s * 0.72, t, s / 2, s * 0.14, 0)
        bar(s * 0.72, t, s / 2, s * 0.86, 0)
        bar(s * 0.72, t, s * 0.14, s / 2, 90)
        bar(s * 0.72, t, s * 0.86, s / 2, 90)
        bar(s * 0.36, t, s / 2, s * 0.42, 0)
        bar(s * 0.26, t, s / 2, s * 0.64, 0)
    elseif kind == "copy" then
        bar(s * 0.5, t, s * 0.4, s * 0.4, 0)
        bar(s * 0.5, t, s * 0.4, s * 0.4, 90)
        bar(s * 0.42, t, s * 0.4, s * 0.14, 0)
        bar(s * 0.42, t, s * 0.4, s * 0.66, 0)
        bar(s * 0.42, t, s * 0.14, s * 0.4, 90)
        bar(s * 0.42, t, s * 0.66, s * 0.4, 90)
        bar(s * 0.36, t, s * 0.65, s * 0.65, 0)
        bar(s * 0.36, t, s * 0.65, s * 0.65, 90)
    elseif kind == "idadd" then
        bar(s * 0.5, t, s / 2, s / 2, 0)
        bar(s * 0.5, t, s / 2, s / 2, 90)
        bar(s * 0.68, t, s / 2, s * 0.14, 0)
        elseif kind == "gear" then
        local segsG, rG = 8, s * 0.28
        for i = 0, segsG - 1 do
            local a = math.rad(i * 360 / segsG)
            bar(rG * 0.42, t, s / 2 + rG * math.cos(a), s / 2 + rG * math.sin(a), math.deg(a) + 90)
        end
        local hub = mk("Frame", {
            Size = UDim2.fromOffset(math.max(4, s * 0.28), math.max(4, s * 0.28)),
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            BackgroundColor3 = color, BorderSizePixel = 0, Active = false,
        }, box)
        corner(hub, s)
    elseif kind == "play" then
        local n = 9
        local rowH = (s * 0.8) / n
        for i = 0, n - 1 do
            local w = (1 - math.abs(2 * (i + 0.5) / n - 1)) * s * 0.62
            local r = mk("Frame", {
                Size = UDim2.fromOffset(math.max(1, w), rowH + 1), AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.fromOffset(s * 0.3, s * 0.1 + rowH * (i + 0.5)), BackgroundColor3 = color,
                BorderSizePixel = 0, Active = false,
            }, box)
        end
    end
    return box
end

local root = mk("Frame", {
    Size = UDim2.fromScale(1, 1), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    BackgroundColor3 = C.bg, BorderSizePixel = 0, Visible = false,
}, gui)
local rootScale = mk("UIScale", { Scale = 0.9 }, root)
local rootOpen, rootToken = false, 0

-- v5.9: HOST UNICO. O catalogo (root) e TODOS os overlays (menu de bundle/pack, balao dos sliders, tutorial, configuracoes,
-- quick menu de skins, launcher) vivem no "host" atual: a ScreenGui (modo tela) ou o SurfaceGui da tela 3D (modo mapa).
-- Tudo em XT porque o arquivo esta no limite de 200 locals do Luau.
XT.ov = { launcher = false, quick = false, own = false }   -- own = a tela 3D foi montada so para o quick menu
XT.ovl = setmetatable({}, { __mode = "k" })               -- overlays registrados (chave fraca)
XT.host = function()
    local m = XT.map3d
    if m and m.attached and m.surface and m.surface.Parent then return m.surface end
    return gui
end
-- tamanho do host em pixels: tela inteira (modo tela) ou canvas do SurfaceGui (modo 3D)
XT.hostSize = function()
    local h = XT.host()
    local s = h.AbsoluteSize
    if (s.X < 2 or s.Y < 2) and h:IsA("SurfaceGui") then s = h.CanvasSize end
    return s
end
-- modo tela: ViewportSize da camera (como sempre foi); modo 3D: canvas da tela 3D
XT.viewSize = function()
    local m = XT.map3d
    if m and m.attached then return XT.hostSize() end
    local cam = workspace.CurrentCamera
    return cam and cam.ViewportSize or XT.hostSize()
end
-- registra um overlay: ele passa a seguir o host (tela <-> SurfaceGui) e ja nasce no host atual
XT.overlay = function(o)
    XT.ovl[o] = true
    local h = XT.host()
    if o.Parent ~= h then o.Parent = h end
    return o
end
XT.hostSync = function()
    local h = XT.host()
    for o in pairs(XT.ovl) do
        if o.Parent and o.Parent ~= h then o.Parent = h end
    end
end
-- ponto de viewport (mesmo espaco de GetMouseLocation) -> pixel do canvas da tela 3D (SurfaceGui na face Front).
-- Intersecao raio da camera x plano da face da frente; continua valendo fora das bordas (arrasto nao "solta").
-- Front = direcao do LookVector; olhando a face de frente, o X do canvas cresce para -X local da parte.
XT.surfacePt = function(sp)
    local m = XT.map3d
    local part, sg, cam = m and m.screenPart, m and m.surface, workspace.CurrentCamera
    if not (part and part.Parent and sg and sg.Parent and cam) then return nil end
    local ray = cam:ViewportPointToRay(sp.X, sp.Y)
    local cf, size = part.CFrame, part.Size
    local n = cf.LookVector
    local p0 = cf.Position + n * (size.Z / 2)
    local den = ray.Direction:Dot(n)
    if math.abs(den) < 1e-4 then return nil end
    local t = (p0 - ray.Origin):Dot(n) / den
    if t <= 0 then return nil end
    local lp = cf:PointToObjectSpace(ray.Origin + ray.Direction * t)
    local cs = sg.CanvasSize
    return Vector2.new((size.X / 2 - lp.X) / size.X * cs.X, (size.Y / 2 - lp.Y) / size.Y * cs.Y)
end
-- posicao de um InputObject no espaco do host. Modo tela: input.Position (igual ao que o script sempre usou).
-- Modo 3D: ponto do canvas sob o mouse/dedo; se o raio nao pega o plano, repete o ultimo ponto valido.
XT.pt = function(input)
    local p = input.Position
    local m = XT.map3d
    if m and m.attached then
        local sp = (input.UserInputType == Enum.UserInputType.Touch) and Vector2.new(p.X, p.Y) or UIS:GetMouseLocation()
        local c = XT.surfacePt(sp)
        if c then m.lastPt = c return c end
        if m.lastPt then return m.lastPt end
    end
    return Vector2.new(p.X, p.Y)
end

local fab = button("", gui, UDim2.fromOffset(52, 52), UDim2.new(1, -66, 1, -66), C.accent)
icon("menu", fab, 24, C.text)
fab.ZIndex = 200
fab.Visible = false
mk("UIStroke", { Color = C.shadow, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Transparency = 0.3 }, fab)
local rootFirstOpen = true
local selectTab   -- v5.15: declarada antes de showRoot (antes era global nil na 1a abertura)
local function showRoot()
    rootToken += 1
    rootOpen = true
    XT.skinsOnly = false   -- v5.26: abriu o catalogo de proposito => sai do modo so skins
    XT.ov.own = false
    if XT.miniHide then XT.miniHide() end   -- v3.6: sai do modo minimizado
    -- v5.3: modo 3D no mapa => monta/anexa o catálogo INTEIRO na estrutura do mundo
    if XT.cfg and XT.cfg.mode == "map3d" then
        if XT.trans and XT.trans.minimizing and XT.map3dCancelMin then XT.map3dCancelMin() end   -- v5.5
        if not (XT.map3d and XT.map3d.model and XT.map3d.model.Parent) then
            if XT.map3dBuild then XT.map3dBuild() end
        elseif XT.map3dAttachUI then
            XT.map3dAttachUI()
        end
        root.Visible = true
        fab.Visible = false
        if rootScale then rootScale.Scale = 1 end
        if refreshLivePreview then refreshLivePreview() end
    else
        if XT.map3dDetachUI then XT.map3dDetachUI() end
        root.Visible = true
        fab.Visible = false
        if refreshLivePreview then refreshLivePreview() end
        rootScale.Scale = 0.9
        tw(rootScale, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
    end
    -- v5.1: na primeira vez que abre o catálogo completo, seleciona a aba inicial e corre tutorial
    if rootFirstOpen then
        rootFirstOpen = false
        task.spawn(function()
            selectTab(TABS[1])
            task.wait(1.2)
            if gui.Parent then
                local st = XT.tutState()
                if st == nil then XT.runTutorial()
                elseif st ~= XT.tutVer then XT.runTutorial("new") end
            end
        end)
    end
end
local function hideRoot()
    rootToken += 1
    local my = rootToken
    rootOpen = false
    if XT.cfg and XT.cfg.mode == "map3d" then
        -- fecha o catálogo E remove a telona do mapa
        root.Visible = false
        if XT.map3dDestroy then XT.map3dDestroy() end
        local fs = fab:FindFirstChild("Press")
        if fs then fs.Scale = 0 end
        fab.Visible = true
        if fs then tw(fs, 0.4, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0.15) end
        return
    end
    local t = tw(rootScale, 0.25, { Scale = 0.9 }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
    t.Completed:Connect(function() if my == rootToken then root.Visible = false end end)
    local fs = fab:FindFirstChild("Press")
    if fs then fs.Scale = 0 end
    fab.Visible = true
    if fs then tw(fs, 0.4, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0.15) end
end
local function toggleRoot() if rootOpen then hideRoot() else showRoot() end end
fab.MouseButton1Click:Connect(showRoot)

---------------------------------------------------------------- MINIMIZAR (v3.6)
-- Minimizar = a janela inteira (inclusive o preview "Meu avatar", que mora dentro dela) some e fica so uma pilula
-- pequena. A pilula usa o mesmo metodo de lugares fixos do ScriptBundlesClient-Side: SEGURAR 1.5s parado, aparecem os
-- 4 previews (TOP / BOTTOM / LEFT / RIGHT), arrastar ate o mais proximo e soltar: ela desliza ate la.
-- Toque rapido na pilula (ou no botao) = voltar a janela. Sem locals de topo (limite de 200): estado em XT.mini.
XT.mini = { on = false, spot = 1, tween = nil }
do
    local MARGIN, HOLD, TOL = 12, 1.5, 12
    local SPOTS = { "TOP", "BOTTOM", "LEFT", "RIGHT" }
    local PW, PH = 168, 40      -- pilula horizontal (TOP / BOTTOM)
    local VW, VH = 44, 168      -- pilula vertical (LEFT / RIGHT)
    local function isVert(i) return i == 3 or i == 4 end
    local function sizeOf(i)
        if isVert(i) then return Vector2.new(VW, VH) end
        return Vector2.new(PW, PH)
    end

    local mini = mk("Frame", {
        Name = "CatalagoMini", Size = UDim2.fromOffset(PW, PH), BackgroundColor3 = C.card, BorderSizePixel = 0,
        Visible = false, Active = true, ZIndex = 150,
    }, gui)
    corner(mini, 12) lip(mini, 5)
    local miniGrad = mini:FindFirstChildOfClass("UIGradient")
    mk("UIStroke", { Color = C.accent, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Transparency = 0.35 }, mini)
    local miniScale = mk("UIScale", { Scale = 1 }, mini)
    local miniTitle = label("CATALAGO", mini, UDim2.new(1, -52, 0, 20), UDim2.fromOffset(12, 3), 13, C.accent)
    miniTitle.Font = Enum.Font.GothamBold
    local miniSub = label("segure 1.5s p/ mover", mini, UDim2.new(1, -52, 0, 14), UDim2.fromOffset(12, 22), 10, C.dim)
    miniSub.TextTruncate = Enum.TextTruncate.AtEnd
    local expandBtn = button("", mini, UDim2.fromOffset(32, 28), UDim2.new(1, -38, 0, 6), C.accent)
    icon("expand", expandBtn, 14, C.text)

    -- v3.7: monta o conteudo da pilula conforme a posicao (LEFT/RIGHT = vertical, texto girado; TOP/BOTTOM = horizontal)
    local function applyLayout(i)
        local sz = sizeOf(i)
        if miniGrad then   -- refaz a "borda de baixo" do lip() para a altura atual
            local frac = math.clamp(5 / sz.Y, 0.02, 0.28)
            local top, bot = Color3.new(1, 1, 1), Color3.new(0.62, 0.62, 0.62)
            miniGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, top),
                ColorSequenceKeypoint.new(math.max(0, 1 - frac - 0.001), top),
                ColorSequenceKeypoint.new(1 - frac, bot),
                ColorSequenceKeypoint.new(1, bot),
            })
        end
        if isVert(i) then
            local LEN = VH - 52                    -- comprimento util do texto, abaixo do botao expandir
            local cy = 46 + LEN / 2
            local rot = (i == 3) and -90 or 90     -- LEFT le de baixo p/ cima, RIGHT de cima p/ baixo
            local titleX, subX
            if rot == 90 then subX, titleX = 12, 29 else titleX, subX = 15, 32 end
            for _, o in ipairs({ miniTitle, miniSub }) do
                o.AnchorPoint = Vector2.new(0.5, 0.5)
                o.Rotation = rot
                o.TextXAlignment = Enum.TextXAlignment.Center
            end
            miniTitle.Size = UDim2.fromOffset(LEN, 20)
            miniTitle.Position = UDim2.fromOffset(titleX, cy)
            miniSub.Size = UDim2.fromOffset(LEN, 14)
            miniSub.Position = UDim2.fromOffset(subX, cy)
            expandBtn.Position = UDim2.fromOffset(6, 6)
        else
            for _, o in ipairs({ miniTitle, miniSub }) do
                o.AnchorPoint = Vector2.zero
                o.Rotation = 0
                o.TextXAlignment = Enum.TextXAlignment.Left
            end
            miniTitle.Size = UDim2.new(1, -52, 0, 20)
            miniTitle.Position = UDim2.fromOffset(12, 3)
            miniSub.Size = UDim2.new(1, -52, 0, 14)
            miniSub.Position = UDim2.fromOffset(12, 22)
            expandBtn.Position = UDim2.new(1, -38, 0, 6)
        end
    end

    local ghosts = {}
    for i, nm in ipairs(SPOTS) do
        local f = mk("Frame", {
            Name = "MiniSnap" .. nm, Size = UDim2.fromOffset(sizeOf(i).X, sizeOf(i).Y), BackgroundColor3 = C.good, BackgroundTransparency = 1,
            BorderSizePixel = 0, Active = false, Visible = false, ZIndex = 140,
        }, gui)
        corner(f, 12)
        local st = mk("UIStroke", { Color = C.accent, Thickness = 2, Transparency = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, f)
        local lb = mk("TextLabel", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = Enum.Font.Code, Text = nm, TextSize = 16,
            TextColor3 = C.good, TextTransparency = 1,
        }, f)
        ghosts[i] = { f = f, st = st, lb = lb }
    end

    -- canto superior esquerdo da pilula em cada posicao fixa (centralizada na borda escolhida)
    local function spotPos(i)
        local S = gui.AbsoluteSize
        local sz = sizeOf(i)
        local x, y = (S.X - sz.X) / 2, (S.Y - sz.Y) / 2
        if i == 1 then y = MARGIN
        elseif i == 2 then y = S.Y - sz.Y - MARGIN
        elseif i == 3 then x = MARGIN
        else x = S.X - sz.X - MARGIN end
        return Vector2.new(math.clamp(x, 0, math.max(S.X - sz.X, 0)), math.clamp(y, 0, math.max(S.Y - sz.Y, 0)))
    end

    local function place(animate)
        local i = XT.mini.spot
        local p, sz = spotPos(i), sizeOf(i)
        applyLayout(i)
        local pos = UDim2.fromOffset(math.round(p.X), math.round(p.Y))
        local size = UDim2.fromOffset(sz.X, sz.Y)
        if animate then XT.mini.tween = tw(mini, 0.25, { Position = pos, Size = size })
        else mini.Position, mini.Size = pos, size end
    end

    local D = { input = nil, moving = false, start = Vector2.zero, base = Vector2.zero, t0 = 0, spot = nil }

    local function pointer(input)
        if input.UserInputType == Enum.UserInputType.Touch then return Vector2.new(input.Position.X, input.Position.Y) end
        return UIS:GetMouseLocation()
    end

    local function highlight(idx)
        D.spot = idx
        for i, g in ipairs(ghosts) do
            local on = i == idx
            tw(g.f, 0.12, { BackgroundTransparency = on and 0.82 or 1 }, Enum.EasingStyle.Quad)
            tw(g.st, 0.12, { Color = on and C.good or C.accent, Thickness = on and 3 or 2, Transparency = on and 0.05 or 0.78 }, Enum.EasingStyle.Quad)
            tw(g.lb, 0.12, { TextTransparency = on and 0.1 or 1 }, Enum.EasingStyle.Quad)
        end
    end

    local function hideGhosts()
        for _, g in ipairs(ghosts) do
            tw(g.f, 0.15, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quad)
            tw(g.st, 0.15, { Transparency = 1 }, Enum.EasingStyle.Quad)
            tw(g.lb, 0.15, { TextTransparency = 1 }, Enum.EasingStyle.Quad)
            task.delay(0.18, function() if not D.moving and g.f.Parent then g.f.Visible = false end end)
        end
    end

    local function engage()
        if XT.mini.tween then pcall(function() XT.mini.tween:Cancel() end) end
        D.moving = true
        D.spot = nil
        D.base = Vector2.new(mini.AbsolutePosition.X, mini.AbsolutePosition.Y)
        mini.Position = UDim2.fromOffset(math.round(D.base.X), math.round(D.base.Y))
        for i, g in ipairs(ghosts) do
            local p = spotPos(i)
            g.f.Position = UDim2.fromOffset(math.round(p.X), math.round(p.Y))
            g.f.BackgroundTransparency, g.st.Transparency, g.lb.TextTransparency = 1, 1, 1
            g.f.Visible = true
        end
    end

    local function update(cursor)
        local S = gui.AbsoluteSize
        local want = D.base + (cursor - D.start)
        local cur = sizeOf(XT.mini.spot)   -- durante o arrasto a pilula mantem o formato da posicao de origem
        local pos = Vector2.new(
            math.clamp(want.X, -cur.X + 60, S.X - 60),
            math.clamp(want.Y, 0, math.max(S.Y - 30, 0))
        )
        mini.Position = UDim2.fromOffset(math.round(pos.X), math.round(pos.Y))
        local center = pos + cur / 2
        local best, bestD = 1, math.huge
        for i = 1, #ghosts do
            local d = (spotPos(i) + sizeOf(i) / 2 - center).Magnitude
            if d < bestD then best, bestD = i, d end
        end
        if best ~= D.spot then highlight(best) end
    end

    local function restore()
        if XT.miniHide then XT.miniHide() end
        showRoot()
    end

    local function finish(cancel)
        if not D.input then return end
        local moving = D.moving
        local quick = (os.clock() - D.t0) < HOLD
        D.input, D.moving = nil, false
        if moving then
            hideGhosts()
            if D.spot and not cancel then XT.mini.spot = D.spot end
            place(true) -- desliza ate a posicao escolhida
        elseif quick and not cancel then
            restore()   -- toque rapido sem mexer = voltar a janela
        end
    end

    track(mini.InputBegan:Connect(function(input)
        if D.input or not XT.mini.on then return end
        local t = input.UserInputType
        if t ~= Enum.UserInputType.MouseButton1 and t ~= Enum.UserInputType.Touch then return end
        D.input, D.moving, D.start, D.t0 = input, false, pointer(input), os.clock()
    end))
    track(UIS.InputChanged:Connect(function(input)
        local held = D.input
        if not held then return end
        if held.UserInputType == Enum.UserInputType.Touch then
            if input ~= held then return end
        elseif input.UserInputType ~= Enum.UserInputType.MouseMovement then
            return
        end
        local cur = pointer(held)
        if not D.moving then
            if (cur - D.start).Magnitude > TOL then D.input = nil end   -- mexeu antes dos 1.5s: cancela
            return
        end
        update(cur)
    end))
    track(UIS.InputEnded:Connect(function(input)
        local held = D.input
        if not held then return end
        if input == held or (held.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1) then
            finish(false)
        end
    end))
    track(RunService.RenderStepped:Connect(function()
        if D.input and not D.moving and XT.mini.on then
            local cur = pointer(D.input)
            if (cur - D.start).Magnitude > TOL then
                D.input = nil
            elseif os.clock() - D.t0 >= HOLD then
                engage()
                D.start = cur   -- o arrasto comeca daqui, sem pulo
                update(cur)
            end
        end
    end))
    track(gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        if XT.mini.on and not D.moving then place(false) end
    end))

    expandBtn.MouseButton1Click:Connect(restore)

    function XT.miniShow()
        XT.mini.on = true
        miniSub.Text = equippedPreset and ("skin: " .. equippedPreset) or "segure 1.5s p/ mover"
        mini.Visible = true
        place(false)
        miniScale.Scale = 0.6
        tw(miniScale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
    end

    function XT.miniHide()
        XT.mini.on = false
        D.input, D.moving = nil, false
        for _, g in ipairs(ghosts) do g.f.Visible = false end
        mini.Visible = false
    end

    -- v5.5: centro e tamanho (em pixels da ScreenGui) da pilula na posicao fixa atual; usado pela animacao 3D -> pilula
    function XT.miniTarget()
        local i = XT.mini.spot
        local sz = sizeOf(i)
        return spotPos(i) + sz / 2, sz
    end

    function XT.minimize()
        if not rootOpen then return end
        rootToken += 1
        local my = rootToken
        rootOpen = false
        -- v5.3: no modo 3D a telona do mapa também some ao minimizar
        if XT.cfg and XT.cfg.mode == "map3d" and XT.map3dDestroy then
            local m = XT.map3d
            -- v5.5: com a tela 3D no mapa, ela encolhe e voa ate a pilula; so depois a pilula aparece
            if m and m.model and m.model.Parent and XT.map3dMinOutro and XT.map3dCamCF() then
                XT.map3dMinOutro(function()
                    root.Visible = false
                    XT.map3dDestroy()
                    XT.miniShow()
                end)
                return
            end
            root.Visible = false
            XT.map3dDestroy()
        else
            local t = tw(rootScale, 0.25, { Scale = 0.9 }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
            t.Completed:Connect(function() if my == rootToken then root.Visible = false end end)
        end
        XT.miniShow()
    end
end

local toast = mk("TextLabel", {
    Size = UDim2.fromOffset(440, 34),
    AnchorPoint = Vector2.new(0.5, 1),
    Position = UDim2.new(0.5, 0, 1, -18),
    BackgroundColor3 = C.card,
    BackgroundTransparency = 0.08,
    TextColor3 = C.text,
    Font = Enum.Font.GothamMedium,
    TextSize = 13, Visible = false, ZIndex = 100,
}, gui)
corner(toast, 8)
mk("UIStroke", { Color = C.rim, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Transparency = 0.2 }, toast)
lip(toast, 4)
local toastToken = 0
notify = function(msg)
    if not XT.toastOn then return end
    toastToken += 1
    local my = toastToken
    toast.Text = tostring(msg)
    toast.Visible = true
    toast.Position = UDim2.new(0.5, 0, 1, 50)
    toast.BackgroundTransparency, toast.TextTransparency = 1, 1
    tw(toast, 0.35, { Position = UDim2.new(0.5, 0, 1, -14), BackgroundTransparency = 0.12, TextTransparency = 0 }, Enum.EasingStyle.Back)
    task.delay(3.5, function()
        if my ~= toastToken then return end
        local t = tw(toast, 0.25, { Position = UDim2.new(0.5, 0, 1, 50), BackgroundTransparency = 1, TextTransparency = 1 })
        t.Completed:Connect(function() if my == toastToken then toast.Visible = false end end)
    end)
end

---------------------------------------------------------------- sidebar
local SIDE_W = 160
local side = mk("Frame", {
    Size = UDim2.new(0, SIDE_W, 1, 0),
    BackgroundColor3 = C.side, BorderSizePixel = 0,
}, root)
mk("Frame", {
    Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(1, -1, 0, 0),
    BackgroundColor3 = C.rim, BorderSizePixel = 0,
}, side)
local titleLbl = mk("TextLabel", {
    Text = "CATALAGO", Size = UDim2.new(1, -20, 0, 28),
    Position = UDim2.fromOffset(14, 10),
    BackgroundTransparency = 1, TextColor3 = C.accent,
    Font = Enum.Font.GothamBlack, TextSize = 20,
    TextXAlignment = Enum.TextXAlignment.Left,
}, side)
local subLbl = mk("TextLabel", {
    Text = "AVATAR EDITOR", Size = UDim2.new(1, -20, 0, 14),
    Position = UDim2.fromOffset(14, 36),
    BackgroundTransparency = 1, TextColor3 = C.dim,
    Font = Enum.Font.GothamBold, TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left,
}, side)
local tabBtns = {}
local tabInd = mk("Frame", {
    Size = UDim2.fromOffset(4, 28),
    Position = UDim2.fromOffset(0, 60),
    BackgroundColor3 = C.accent, BorderSizePixel = 0,
}, side)
corner(tabInd, 2)

local main = mk("Frame", {
    Size = UDim2.new(1, -SIDE_W, 1, 0),
    Position = UDim2.fromOffset(SIDE_W, 0),
    BackgroundTransparency = 1,
}, root)

-- barra de categorias
local catBar = mk("ScrollingFrame", {
    Size = UDim2.new(1, -16, 0, 44), Position = UDim2.fromOffset(8, 6),
    BackgroundTransparency = 1, BorderSizePixel = 0,
    ScrollBarThickness = 2, CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.X,
    ScrollingDirection = Enum.ScrollingDirection.X,
}, main)
mk("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 5),
    VerticalAlignment = Enum.VerticalAlignment.Center,
}, catBar)

-- barra de busca: row1 (search + filtros), row2 (id + reset + hide + exit)
local SB_H = 36
local searchBar = mk("Frame", {
    Size = UDim2.new(1, -16, 0, SB_H * 2 + 6),
    Position = UDim2.fromOffset(8, 54),
    BackgroundTransparency = 1,
}, main)

-- row1
local searchBox = mk("TextBox", {
    PlaceholderText = "Buscar no catálogo...", Text = "",
    Size = UDim2.new(1, -(SB_H + SB_H + 10), 0, SB_H),
    Position = UDim2.fromOffset(0, 0),
    BackgroundColor3 = C.card,
    TextColor3 = C.text, PlaceholderColor3 = C.dim,
    Font = Enum.Font.Gotham, TextSize = 13, ClearTextOnFocus = false,
}, searchBar)
corner(searchBox, 8)
mk("UIStroke", { Color = C.rim, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, searchBox)

local searchBtn = mk("TextButton", {
    Text = "", Size = UDim2.fromOffset(SB_H, SB_H),
    Position = UDim2.new(1, -(SB_H + SB_H + 6), 0, 0),
    BackgroundColor3 = C.accent, AutoButtonColor = false,
}, searchBar)
corner(searchBtn, 8) lip(searchBtn, 4)
icon("search", searchBtn, 20, C.text)
do
    local sc = mk("UIScale", { Name = "Press", Scale = 1 }, searchBtn)
    searchBtn.MouseEnter:Connect(function() tw(sc, 0.13, { Scale = 1.06 }) end)
    searchBtn.MouseLeave:Connect(function() tw(sc, 0.13, { Scale = 1 }) end)
    searchBtn.MouseButton1Down:Connect(function() tw(sc, 0.07, { Scale = 0.93 }) end)
    searchBtn.MouseButton1Up:Connect(function() tw(sc, 0.22, { Scale = 1.03 }, Enum.EasingStyle.Back) end)
end

local filtBtn = mk("TextButton", {
    Text = "", Size = UDim2.fromOffset(SB_H, SB_H),
    Position = UDim2.new(1, -SB_H, 0, 0),
    BackgroundColor3 = C.btn, AutoButtonColor = false,
}, searchBar)
corner(filtBtn, 8) lip(filtBtn, 4)
icon("filter", filtBtn, 18, C.text)
do
    local sc = mk("UIScale", { Name = "Press", Scale = 1 }, filtBtn)
    filtBtn.MouseEnter:Connect(function() tw(sc, 0.13, { Scale = 1.06 }) end)
    filtBtn.MouseLeave:Connect(function() tw(sc, 0.13, { Scale = 1 }) end)
    filtBtn.MouseButton1Down:Connect(function() tw(sc, 0.07, { Scale = 0.93 }) end)
    filtBtn.MouseButton1Up:Connect(function() tw(sc, 0.22, { Scale = 1.03 }, Enum.EasingStyle.Back) end)
end

-- row2
local ROW2 = SB_H + 4
local idBox = mk("TextBox", {
    PlaceholderText = "ID do item", Text = "",
    Size = UDim2.fromOffset(120, SB_H),
    Position = UDim2.fromOffset(0, ROW2),
    BackgroundColor3 = C.card,
    TextColor3 = C.text, PlaceholderColor3 = C.dim,
    Font = Enum.Font.Gotham, TextSize = 13, ClearTextOnFocus = false,
}, searchBar)
corner(idBox, 8)
mk("UIStroke", { Color = C.rim, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, idBox)

local idBtn = mk("TextButton", {
    Text = "", Size = UDim2.fromOffset(SB_H, SB_H),
    Position = UDim2.fromOffset(124, ROW2),
    BackgroundColor3 = C.btn, AutoButtonColor = false,
}, searchBar)
corner(idBtn, 8) lip(idBtn, 4)
icon("idadd", idBtn, 18, C.text)
do
    local sc = mk("UIScale", { Name = "Press", Scale = 1 }, idBtn)
    idBtn.MouseEnter:Connect(function() tw(sc, 0.13, { Scale = 1.06 }) end)
    idBtn.MouseLeave:Connect(function() tw(sc, 0.13, { Scale = 1 }) end)
    idBtn.MouseButton1Down:Connect(function() tw(sc, 0.07, { Scale = 0.93 }) end)
    idBtn.MouseButton1Up:Connect(function() tw(sc, 0.22, { Scale = 1.03 }, Enum.EasingStyle.Back) end)
end

local resetBtn = mk("TextButton", {
    Text = "", Size = UDim2.fromOffset(SB_H, SB_H),
    Position = UDim2.fromOffset(SB_H + 128, ROW2),
    BackgroundColor3 = C.bad, AutoButtonColor = false,
}, searchBar)
corner(resetBtn, 8) lip(resetBtn, 4)
icon("reset", resetBtn, 18, C.text)
do
    local sc = mk("UIScale", { Name = "Press", Scale = 1 }, resetBtn)
    resetBtn.MouseEnter:Connect(function() tw(sc, 0.13, { Scale = 1.06 }) end)
    resetBtn.MouseLeave:Connect(function() tw(sc, 0.13, { Scale = 1 }) end)
    resetBtn.MouseButton1Down:Connect(function() tw(sc, 0.07, { Scale = 0.93 }) end)
    resetBtn.MouseButton1Up:Connect(function() tw(sc, 0.22, { Scale = 1.03 }, Enum.EasingStyle.Back) end)
end

local minBtn = mk("TextButton", {
    Text = "", Size = UDim2.fromOffset(SB_H, SB_H),
    Position = UDim2.new(1, -(SB_H * 3 + 8), 0, ROW2),
    BackgroundColor3 = C.btn, AutoButtonColor = false,
}, searchBar)
corner(minBtn, 8) lip(minBtn, 4)
icon("minimize", minBtn, 18, C.text)
do
    local sc = mk("UIScale", { Name = "Press", Scale = 1 }, minBtn)
    minBtn.MouseEnter:Connect(function() tw(sc, 0.13, { Scale = 1.06 }) end)
    minBtn.MouseLeave:Connect(function() tw(sc, 0.13, { Scale = 1 }) end)
    minBtn.MouseButton1Down:Connect(function() tw(sc, 0.07, { Scale = 0.93 }) end)
    minBtn.MouseButton1Up:Connect(function() tw(sc, 0.22, { Scale = 1.03 }, Enum.EasingStyle.Back) end)
end
minBtn.MouseButton1Click:Connect(function() if XT.minimize then XT.minimize() end end)

-- v5.3: ENGRENAGEM (configurações)
local gearBtn = mk("TextButton", {
    Text = "", Size = UDim2.fromOffset(SB_H, SB_H),
    Position = UDim2.new(1, -(SB_H * 2 + 4), 0, ROW2),
    BackgroundColor3 = C.btn, AutoButtonColor = false,
}, searchBar)
corner(gearBtn, 8) lip(gearBtn, 4)
icon("gear", gearBtn, 18, C.text)
do
    local sc = mk("UIScale", { Name = "Press", Scale = 1 }, gearBtn)
    gearBtn.MouseEnter:Connect(function() tw(sc, 0.13, { Scale = 1.06 }) end)
    gearBtn.MouseLeave:Connect(function() tw(sc, 0.13, { Scale = 1 }) end)
    gearBtn.MouseButton1Down:Connect(function() tw(sc, 0.07, { Scale = 0.93 }) end)
    gearBtn.MouseButton1Up:Connect(function() tw(sc, 0.22, { Scale = 1.03 }, Enum.EasingStyle.Back) end)
end

local exitBtn = mk("TextButton", {
    Text = "", Size = UDim2.fromOffset(SB_H, SB_H),
    Position = UDim2.new(1, -SB_H, 0, ROW2),
    BackgroundColor3 = C.bad, AutoButtonColor = false,
}, searchBar)
corner(exitBtn, 8) lip(exitBtn, 4)
icon("exit", exitBtn, 18, C.text)
do
    local sc = mk("UIScale", { Name = "Press", Scale = 1 }, exitBtn)
    exitBtn.MouseEnter:Connect(function() tw(sc, 0.13, { Scale = 1.06 }) end)
    exitBtn.MouseLeave:Connect(function() tw(sc, 0.13, { Scale = 1 }) end)
    exitBtn.MouseButton1Down:Connect(function() tw(sc, 0.07, { Scale = 0.93 }) end)
    exitBtn.MouseButton1Up:Connect(function() tw(sc, 0.22, { Scale = 1.03 }, Enum.EasingStyle.Back) end)
end

-- toggle animado de animação facial (interruptor 3D Flat)
local function makeToggle(parent, pos, onCb)
    local TW, TH = 52, 28
    local track = mk("Frame", {
        Size = UDim2.fromOffset(TW, TH), Position = pos,
        BackgroundColor3 = C.bad, BorderSizePixel = 0, Active = true,
    }, parent)
    corner(track, TH / 2)
    lip(track, 4)
    mk("UIStroke", { Color = C.shadow, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Transparency = 0.5 }, track)
    local thumb = mk("Frame", {
        Size = UDim2.fromOffset(TH - 6, TH - 6),
        Position = UDim2.fromOffset(3, 3),
        BackgroundColor3 = C.text, BorderSizePixel = 0,
    }, track)
    corner(thumb, (TH - 6) / 2)
    mk("UIStroke", { Color = C.shadow, Thickness = 1.5, Transparency = 0.3 }, thumb)
    local on = false
    local function setState(v, animate)
        on = v
        local tx = v and (TW - (TH - 6) - 3) or 3
        local col = v and C.good or C.bad
        if animate then
            tw(thumb, 0.22, { Position = UDim2.fromOffset(tx, 3) }, Enum.EasingStyle.Back)
            tw(track, 0.22, { BackgroundColor3 = col })
        else
            thumb.Position = UDim2.fromOffset(tx, 3)
            track.BackgroundColor3 = col
        end
    end
    local btn = mk("TextButton", {
        Text = "", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        AutoButtonColor = false,
    }, track)
    btn.MouseButton1Click:Connect(function()
        setState(not on, true)
        if onCb then onCb(on) end
    end)
    return { setState = setState, track = track }
end

local faceBtnContainer = mk("Frame", {
    Size = UDim2.fromOffset(SB_H * 2 + 56, SB_H),
    Position = UDim2.fromOffset(SB_H * 2 + 132 + 4, ROW2),
    BackgroundTransparency = 1, Visible = false,
}, searchBar)
local faceToggle = makeToggle(faceBtnContainer, UDim2.fromOffset(0, (SB_H - 28) / 2), function(on)
    XT.faceAnimOn = on
    XT.moodNote = nil
    scheduleApply()
    notify(on and "Animações do rosto: LIGADAS." or "Animações do rosto: DESLIGADAS.")
end)
XT.faceBtn = faceBtnContainer
XT.faceBtnRefresh = function()
    faceToggle.setState(XT.faceAnimOn, false)
end

local SEARCH_BOTTOM = 54 + SB_H * 2 + 6 + 4

-- barra do Avatar
local avatarBar = mk("Frame", {
    Size = UDim2.new(1, -16, 0, SB_H),
    Position = UDim2.fromOffset(8, SEARCH_BOTTOM),
    BackgroundTransparency = 1, Visible = false,
}, main)
-- v5.2 FIX mobile: antes o botao "Meu" ficava POR CIMA do botao de copiar (sobreposicao de ~34px),
-- entao o toque nunca chegava no copiar e so o Enter do teclado funcionava. Agora: [usuario][Meu][Aplicar], sem sobrepor.
local AV_APPLY_W, AV_MY_W, AV_GAP = 84, 56, 6
local userBox = mk("TextBox", {
    PlaceholderText = "Usuário Roblox para copiar o avatar", Text = "",
    Size = UDim2.new(1, -(AV_APPLY_W + AV_MY_W + AV_GAP * 2), 0, SB_H),
    BackgroundColor3 = C.card, TextColor3 = C.text, PlaceholderColor3 = C.dim,
    Font = Enum.Font.Gotham, TextSize = 13, ClearTextOnFocus = false,
    TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 1,
}, avatarBar)
corner(userBox, 8)
mk("UIStroke", { Color = C.rim, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, userBox)
local myAvBtn = button("Meu", avatarBar, UDim2.fromOffset(AV_MY_W, SB_H),
    UDim2.new(1, -(AV_APPLY_W + AV_GAP + AV_MY_W), 0, 0))
local copyBtn = button("Aplicar", avatarBar, UDim2.fromOffset(AV_APPLY_W, SB_H),
    UDim2.new(1, -AV_APPLY_W, 0, 0), C.good)

-- grade de itens
local GRID_TOP_BASE = SEARCH_BOTTOM + 4
local grid = mk("ScrollingFrame", {
    Size = UDim2.new(1, -16, 1, -(GRID_TOP_BASE + 24)),
    Position = UDim2.fromOffset(8, GRID_TOP_BASE),
    BackgroundTransparency = 1, BorderSizePixel = 0,
    ScrollBarThickness = 5, CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, main)
mk("UIGridLayout", { CellSize = UDim2.fromOffset(126, 162), CellPadding = UDim2.fromOffset(6, 6) }, grid)
mk("UIPadding", { PaddingTop = UDim.new(0, 2), PaddingLeft = UDim.new(0, 2) }, grid)
local statusLbl = label("", main, UDim2.new(1, -16, 0, 18), UDim2.new(0, 8, 1, -22), 12, C.dim)
statusLbl.TextTransparency = XT.statusOn and 0 or 1

---------------------------------------------------------------- catálogo
local pages, currentCat, loadToken = nil, nil, 0
local cardRefs = {}
local cardIndex = 0
local currentTab = nil

local function itemIsBundle(it) return tostring(it.ItemType):find("Bundle") ~= nil end
local function thumbUrl(it)
    if it.bundle then return "rbxthumb://type=BundleThumbnail&id=" .. it.id .. "&w=150&h=150" end
    return "rbxthumb://type=Asset&id=" .. it.id .. "&w=150&h=150"
end

local function listHas(list, id)
    for i, v in ipairs(list) do if v == id then return i end end
end

local function isSelected(cat, it)
    if cat.acc then return state.acc[cat.acc] and listHas(state.acc[cat.acc], it.id) ~= nil end
    if cat.prop then return state.prop[cat.prop] == it.id end
    if cat.emote then
        if XT.wheelHas and XT.wheelHas(it.id) then return true end   -- v5.27: emote que esta na roda
        for _, e in ipairs(state.emotes) do if e.id == it.id then return true end end
    end
    return false
end

local function refreshSelection()
    for _, r in ipairs(cardRefs) do
        if r.stroke.Parent then
            local sel = isSelected(r.cat, r.it) and true or false
            if sel ~= r.sel then
                r.sel = sel
                tw(r.stroke, 0.22, { Thickness = sel and 3 or 0 }, Enum.EasingStyle.Back)
            end
        end
    end
end

local bundleItems, openPack, playEmote

local function bundleItemsImpl(id)
    if bundleCache[id] then return bundleCache[id] end
    local ok, det = pcall(function() return AssetService:GetBundleDetailsAsync(id) end)
    if not ok or type(det) ~= "table" then return nil end
    local res, pending = { failed = 0 }, 0
    for _, it in ipairs(det.Items or {}) do
        if it.Type == "Asset" then
            pending += 1
            task.spawn(function()
                local ok2, info = pcall(function() return MPS:GetProductInfo(it.Id, Enum.InfoType.Asset) end)
                if ok2 and info then res[#res + 1] = { id = it.Id, name = it.Name, typeId = info.AssetTypeId }
                else res.failed += 1 end
                pending -= 1
            end)
        elseif it.Type == "UserOutfit" and type(it.Id) == "number" then
            XT.outfitOf[id] = it.Id   -- outfit da bundle: fonte das escalas (v2.8)
        end
    end
    local t0 = os.clock()
    while pending > 0 and os.clock() - t0 < 10 do task.wait() end
    bundleCache[id] = res
    return res
end
bundleItems = bundleItemsImpl

-- v2.8: escalas e animacao facial vindas do outfit da bundle. Chamar DEPOIS de bundleItems(id). Pode esperar rede.
-- retorna (escala|nil, moodId|nil, motivo_se_sem_escala)
XT.bundleOutfit = function(id)
    local c = XT.outfitCache[id]
    if c then return c.scale, c.mood, c.note end
    local out = { note = "esta bundle não traz outfit" }
    local oid = XT.outfitOf[id]
    if oid then
        out.note = "não consegui ler o outfit da bundle"
        local okD, d = pcall(function() return Players:GetHumanoidDescriptionFromOutfitId(oid) end)
        if okD and typeof(d) == "Instance" then
            local t = {}
            for _, key in ipairs(XT.SCALE_ORDER) do
                local okV, v = pcall(function() return d[XT.SCALE_DESC[key]] end)
                if okV and XT.scaleOk(key, v) then t[key] = v end
            end
            if next(t) then out.scale, out.note = t, nil else out.note = "o outfit não tem valores de escala" end
            local cols = {}
            for _, ck in ipairs(COLOR_KEYS) do
                local okC, c = pcall(function() return d[ck] end)
                if okC and typeof(c) == "Color3" then cols[ck] = { c.R, c.G, c.B } end
            end
            if next(cols) then out.colors = cols end
            local okM, mv = pcall(function() return d.MoodAnimation end)
            if okM and type(mv) == "number" and mv > 0 then out.mood = mv end
            pcall(function() d:Destroy() end)
        end
    end
    XT.outfitCache[id] = out
    return out.scale, out.mood, out.note
end

XT.bundleColors = function(id) local c = XT.outfitCache[id] return c and c.colors end

local function onItem(cat, it)
    if it and type(it.id) == "number" and it.name then XT.items.names[it.id] = it.name end
    if it.bundle and cat.dynhead then
        notify("Carregando cabeça...")
        task.spawn(function()
            local items = bundleItems(it.id)
            local hid, mid
            for _, c in ipairs(items or {}) do
                if (c.typeId == 79 or c.typeId == 17) and not hid then hid = c.id end
                if XT.MOOD_TYPE and c.typeId == XT.MOOD_TYPE and not mid then mid = c.id end
            end
            if not hid then notify("Esse bundle não tem cabeça.") return end
            if not mid and items then
                local _, om = XT.bundleOutfit(it.id)   -- animacao facial so listada no outfit
                mid = om
            end
            if state.prop.Head == hid then
                state.prop.Head = nil
                if mid and state.prop.MoodAnimation == mid then state.prop.MoodAnimation = nil end
                notify("Cabeça removida.")
            else
                state.prop.Head = hid
                if mid then state.prop.MoodAnimation = mid end
                notify(mid and "Cabeça + animação facial equipadas." or "Cabeça equipada (a bundle não tem animação facial).")
            end
            active = true
            refreshSelection()
            scheduleApply()
        end)
        return
    end
    if cat.special == "avatar" then
        openPack(it, "body")
        return
    elseif cat.animpack then
        openPack(it, "anim")
        return
    elseif cat.emote then
        playEmote(it.id)
        return
    elseif cat.acc then
        local l = state.acc[cat.acc] or {}
        state.acc[cat.acc] = l
        local i = listHas(l, it.id)
        if i then table.remove(l, i) else l[#l + 1] = it.id end
    elseif cat.prop then
        state.prop[cat.prop] = (state.prop[cat.prop] == it.id) and nil or it.id
    end
    active = true
    refreshSelection()
    scheduleApply()
end

---------------------------------------------------------------- FAVORITOS
-- Lista salva em CATALAGO/favorites.json. O mais novo fica sempre em primeiro (indice 1).
-- Cada favorito guarda: id, nome, se e bundle e o titulo da categoria onde foi favoritado (para equipar do jeito certo).
local FAV = { list = {}, catByTitle = {}, tabOf = {}, warned = false }
do
    local PATH = ROOT .. "/favorites.json"
    for _, tab in ipairs(TABS) do
        for _, cat in ipairs(tab.cats or {}) do
            if not cat.favs and not cat.skin then
                FAV.catByTitle[cat.title] = cat
                FAV.tabOf[cat.title] = tab.id
            end
        end
    end
    local function save()
        if not FS_OK then return end
        pcall(function() writefile(PATH, HttpService:JSONEncode({ version = 1, items = FAV.list })) end)
    end
    if FS_OK then
        local ok, data = pcall(function() return HttpService:JSONDecode(readfile(PATH)) end)
        if ok and type(data) == "table" and type(data.items) == "table" then
            for _, f in ipairs(data.items) do
                if type(f) == "table" and type(f.id) == "number" and type(f.cat) == "string" and FAV.catByTitle[f.cat] then
                    FAV.list[#FAV.list + 1] = {
                        id = f.id, name = tostring(f.name or ("ID " .. f.id)), bundle = f.bundle == true, cat = f.cat,
                    }
                end
            end
        end
    end
    function FAV.index(cat, id)
        for i, f in ipairs(FAV.list) do
            if f.id == id and f.cat == cat.title then return i end
        end
    end
    function FAV.has(cat, id) return FAV.index(cat, id) ~= nil end
    -- devolve true se ficou favoritado, false se foi removido
    function FAV.toggle(cat, it)
        local i = FAV.index(cat, it.id)
        if i then
            table.remove(FAV.list, i)
            save()
            return false
        end
        table.insert(FAV.list, 1, { id = it.id, name = it.name, bundle = it.bundle == true, cat = cat.title })
        save()
        if not FS_OK and not FAV.warned then
            FAV.warned = true
            notify("Executor sem arquivos: favoritos valem só nesta sessão.")
        end
        return true
    end
    -- estrela de 5 pontas desenhada com Frames: contorno branco (nao favorito) ou o mesmo contorno amarelo (favorito)
    function FAV.star(parent, s)
        local box = mk("Frame", { Size = UDim2.fromOffset(s, s), BackgroundTransparency = 1, Active = false }, parent)
        local R, c = s * 0.46, s / 2
        local pts = {}
        for k = 1, 5 do
            local a = math.rad(-90 + 72 * (k - 1))
            pts[k] = Vector2.new(c + R * math.cos(a), c + R * math.sin(a))
        end
        local bars = {}
        for k = 1, 5 do
            local p1, p2 = pts[k], pts[(k + 1) % 5 + 1]
            local d = p2 - p1
            local bar = mk("Frame", {
                Size = UDim2.fromOffset(d.Magnitude, 2), AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromOffset((p1.X + p2.X) / 2, (p1.Y + p2.Y) / 2),
                Rotation = math.deg(math.atan2(d.Y, d.X)), BorderSizePixel = 0, Active = false,
            }, box)
            corner(bar, 2)
            bars[k] = bar
        end
        local pop = mk("UIScale", { Scale = 1 }, box)
        local cur, ready = false, false
        local function set(filled)
            -- v5.28: favorito = a MESMA estrela de contorno, so que amarela (sem barras grossas)
            for _, b in ipairs(bars) do
                b.Size = UDim2.fromOffset(b.Size.X.Offset, 2)
                b.BackgroundColor3 = filled and Color3.fromRGB(255, 205, 60) or Color3.fromRGB(235, 238, 255)
            end
            if ready and filled and not cur then
                pop.Scale = 1.35
                tw(pop, 0.28, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
            end
            cur = filled
        end
        set(false)
        ready = true
        return { box = box, set = set }
    end
end

local function makeCard(cat, it)
    cardIndex += 1
    local card = mk("Frame", { Size = UDim2.fromOffset(128, 164), BackgroundColor3 = C.card }, grid)
    corner(card, 12) lip(card, 6)
    local pop = mk("UIScale", { Scale = 0 }, card)
    tw(pop, 0.4, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out, math.min(cardIndex, 18) * 0.03)
    local stroke = mk("UIStroke", { Color = C.good, Thickness = 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, card)
    local thumb = mk("ImageButton", {
        Size = UDim2.fromOffset(116, 112), Position = UDim2.fromOffset(6, 6), BackgroundColor3 = C.bg, Image = thumbUrl(it),
        AutoButtonColor = false,
    }, card) corner(thumb, 9)
    local hs = mk("UIScale", { Scale = 1 }, thumb)
    thumb.MouseEnter:Connect(function() tw(hs, 0.18, { Scale = 1.07 }) end)
    thumb.MouseLeave:Connect(function() tw(hs, 0.18, { Scale = 1 }) end)
    -- v3.9: mini etiqueta de preco no canto de baixo da imagem (aparece so quando a API devolve o dado)
    local priceChip = mk("TextLabel", {
        Name = "PriceChip", Text = "", Visible = false, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 18),
        AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 4, 1, -4), BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 0.3, BorderSizePixel = 0, TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 11,
        ZIndex = 3, Active = false,
    }, thumb)
    corner(priceChip, 6)
    mk("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }, priceChip)
    -- v5.3: a etiqueta e so informativa (a compra por toque nela foi removida; compra fica em PRESETS > ITENS)
    local function setPrice(txt, kind)
        if not txt or not priceChip.Parent then return end
        priceChip.Text = txt
        priceChip.TextColor3 = (kind == "free" and C.good) or (kind == "paid" and Color3.fromRGB(255, 205, 60))
            or (kind == "resale" and Color3.fromRGB(150, 190, 255)) or C.dim
        priceChip.Visible = true
    end
    setPrice(it.ptxt, it.pkind)
    mk("TextLabel", {
        Text = it.name, Size = UDim2.new(1, -8, 0, 36), Position = UDim2.fromOffset(4, 120), BackgroundTransparency = 1,
        TextColor3 = C.text, Font = Enum.Font.GothamMedium, TextSize = 12, TextWrapped = true, TextTruncate = Enum.TextTruncate.AtEnd,
    }, card)
    thumb.MouseButton1Click:Connect(function()
        tw(pop, 0.08, { Scale = 0.94 })
        task.delay(0.08, function() tw(pop, 0.35, { Scale = 1 }, Enum.EasingStyle.Back) end)
        onItem(cat, it)
    end)
    if cat.emote then
        local pb = button("", card, UDim2.fromOffset(28, 28), UDim2.fromOffset(92, 10), C.accent, function() playEmote(it.id) end)
        local icPlay = icon("play", pb, 16, C.text)
        local icPause = icon("pause", pb, 16, C.text)   -- v5.29: duas barrinhas enquanto ESTE emote toca
        icPause.Visible = false
        pb.ZIndex = 3
        local function pbUpd()
            if not pb.Parent then return false end
            local on = XT.emotePlayingId == it.id
            icPlay.Visible, icPause.Visible = not on, on
            return true
        end
        pbUpd()
        XT.emoteOnChange(pbUpd)
        -- v5.27: botao + / - para por / tirar o emote da ROLETA (ate 10, salva em CATALAGO/emotewheel.json)
        local wb = button("+", card, UDim2.fromOffset(30, 30), UDim2.fromOffset(10, 44), C.btn, nil)   -- v5.29: logo abaixo da estrela do favorito
        wb.ZIndex = 3 wb.TextSize = 20
        local function wbUpd()
            if not wb.Parent then return false end
            local has = XT.wheelHas and XT.wheelHas(it.id)
            wb.Text = has and "-" or "+"
            wb.BackgroundColor3 = has and C.good or C.btn
            return true
        end
        wbUpd()
        wb.MouseButton1Click:Connect(function()
            if not XT.wheelToggle then return end
            local _, msg = XT.wheelToggle(it.id, it.name)
            notify(msg)
        end)
        if XT.wheelOnChange then XT.wheelOnChange(wbUpd) end
    end
    local starBtn = mk("TextButton", {
        Text = "", Size = UDim2.fromOffset(30, 30), Position = UDim2.fromOffset(10, 10), BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 0.45, AutoButtonColor = false, ZIndex = 3,
    }, card) corner(starBtn, 15)
    local star = FAV.star(starBtn, 22)
    star.box.AnchorPoint = Vector2.new(0.5, 0.5)
    star.box.Position = UDim2.fromScale(0.5, 0.5)
    star.set(FAV.has(cat, it.id))
    local entry = { cat = cat, it = it, stroke = stroke, sel = false, card = card, setPrice = setPrice }
    starBtn.MouseButton1Click:Connect(function()
        local nowFav = FAV.toggle(cat, it)
        star.set(nowFav)
        notify(nowFav and ("Favoritado: " .. it.name) or "Removido dos favoritos.")
        if not nowFav and currentCat and currentCat.favs then
            for i, r in ipairs(cardRefs) do
                if r == entry then table.remove(cardRefs, i) break end
            end
            card:Destroy()
            statusLbl.Text = ("%d favoritos"):format(#cardRefs)
        end
    end)
    cardRefs[#cardRefs + 1] = entry
end

-- v3.9: campos usados do GetBatchItemDetails: Id, Name, Price (number), PriceStatus (string: "Free", "Off Sale", "No Resellers"),
-- LowestPrice / LowestResalePrice (number). Fonte: referencia da API (robloxapi.github.io, "Item Details Response").
local function details(ids, itemType)
    local out, info = {}, {}
    for i = 1, #ids, 50 do
        local chunk = {}
        for j = i, math.min(i + 49, #ids) do chunk[#chunk + 1] = ids[j] end
        local ok, res = pcall(function() return AES:GetBatchItemDetails(chunk, itemType) end)
        if ok and type(res) == "table" then
            for _, d in ipairs(res) do
                out[d.Id] = d.Name
                info[d.Id] = d
            end
        end
    end
    return out, info
end

XT.fmtRobux = function(n)
    local s = tostring(math.floor(n))
    s = s:reverse():gsub("(%d%d%d)", "%1."):reverse()
    if s:sub(1, 1) == "." then s = s:sub(2) end
    return s
end

-- texto + tipo da etiqueta de preco a partir dos detalhes do item (nil = sem etiqueta)
XT.priceText = function(d)
    if type(d) ~= "table" then return nil end
    local price, status = d.Price, d.PriceStatus
    local blocked = (status == "Off Sale" or status == "No Resellers")
    -- colecionavel (CollectibleItemId preenchido) NAO usa PromptPurchase: vende por outro fluxo, entao nao fica compravel aqui
    local coll = type(d.CollectibleItemId) == "string" and d.CollectibleItemId ~= ""
    if status == "Free" or (price == 0 and not blocked) then return "Grátis", "free", not coll end
    if type(price) == "number" and price > 0 then return "R$ " .. XT.fmtRobux(price), "paid", not coll end
    local low = d.LowestResalePrice or d.LowestPrice
    if type(low) == "number" and low > 0 then return "desde R$ " .. XT.fmtRobux(low), "resale", false end
    if status == "Off Sale" then return "Fora de venda", "off", false end
    if status == "No Resellers" then return "Sem revendedores", "off", false end
    return nil
end

-- abre o prompt OFICIAL de compra (MarketplaceService:PromptPurchase / PromptBundlePurchase). O script nunca confirma nada:
-- quem aceita ou cancela e voce, na janela do Roblox. equipIfPurchased = false (nao mexe no seu avatar real).
XT.buyItem = function(it)
    if type(it) ~= "table" or type(it.id) ~= "number" then return end
    if os.clock() - (XT.buyAt or 0) < 1.5 then return end   -- evita empilhar prompts com toques repetidos
    XT.buyAt = os.clock()
    local ok, err = pcall(function()
        if it.bundle then MPS:PromptBundlePurchase(LP, it.id) else MPS:PromptPurchase(LP, it.id, false) end
    end)
    notify(ok and ("Abrindo a compra: " .. tostring(it.name)) or ("Não consegui abrir a compra: " .. tostring(err)))
end
-- avisos de resultado (best effort: no cliente esses eventos nem sempre disparam)
pcall(function()
    track(MPS.PromptPurchaseFinished:Connect(function(plr, id, bought)
        if plr == LP then notify(bought and ("Compra concluída (ID " .. tostring(id) .. ").") or "Compra cancelada.") end
    end))
    track(MPS.PromptBundlePurchaseFinished:Connect(function(plr, id, bought)
        if plr == LP then notify(bought and ("Compra da bundle concluída (ID " .. tostring(id) .. ").") or "Compra da bundle cancelada.") end
    end))
end)

-- favoritos nao carregam preco na busca: busca em segundo plano e preenche as etiquetas dos cards que ja existem
XT.fillPrices = function(refs, token)
    local aIds, bIds, byKey = {}, {}, {}
    for _, e in ipairs(refs) do
        local id = e.it and e.it.id
        if e.setPrice and type(id) == "number" then
            byKey[(e.it.bundle and "b" or "a") .. id] = e
            if e.it.bundle then bIds[#bIds + 1] = id else aIds[#aIds + 1] = id end
        end
    end
    if #aIds + #bIds == 0 then return end
    task.spawn(function()
        local _, ai = details(aIds, Enum.AvatarItemType.Asset)
        local _, bi = details(bIds, Enum.AvatarItemType.Bundle)
        if token ~= loadToken then return end
        for key, e in pairs(byKey) do
            local d = ((key:sub(1, 1) == "b") and bi or ai)[e.it.id]
            if e.card.Parent then e.setPrice(XT.priceText(d)) end
        end
    end)
end

local function clearGrid()
    cardRefs = {}
    for _, c in ipairs(grid:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
end

-- monta a grade de favoritos (mais novo primeiro); o texto da busca filtra pelo nome
FAV.show = function(cat, keyword)
    pages = nil
    clearGrid()
    cardIndex = 0
    local kw = (keyword or ""):lower()
    local n = 0
    for _, f in ipairs(FAV.list) do
        local real = FAV.catByTitle[f.cat]
        if real and (not cat.group or FAV.tabOf[f.cat] == cat.group) and (kw == "" or f.name:lower():find(kw, 1, true)) then
            makeCard(real, { id = f.id, name = f.name, bundle = f.bundle })
            n += 1
        end
    end
    refreshSelection()
    XT.fillPrices(cardRefs, loadToken)
    statusLbl.Text = (n == 0) and "Nenhum favorito aqui. Toque na estrela de um item para favoritar."
        or ("%d favoritos"):format(n)
end

local function showPage(cat, token)
    local ok, raw = pcall(function() return pages:GetCurrentPage() end)
    if not ok then statusLbl.Text = "Erro lendo página: " .. tostring(raw) return end
    local aIds, bIds = {}, {}
    for _, r in ipairs(raw) do
        if itemIsBundle(r) then bIds[#bIds + 1] = r.Id else aIds[#aIds + 1] = r.Id end
    end
    local an, ai = details(aIds, Enum.AvatarItemType.Asset)
    local bn, bi = details(bIds, Enum.AvatarItemType.Bundle)
    if token ~= loadToken then return end
    cardIndex = 0
    for _, r in ipairs(raw) do
        local isB = itemIsBundle(r)
        local nm = (isB and bn[r.Id] or an[r.Id]) or ("ID " .. r.Id)
        local ptxt, pkind, pbuy = XT.priceText((isB and bi or ai)[r.Id])
        makeCard(cat, { id = r.Id, name = nm, bundle = isB, ptxt = ptxt, pkind = pkind, pbuy = pbuy })
    end
    refreshSelection()
    statusLbl.Text = ("%d itens carregados%s"):format(#cardRefs, pages.IsFinished and " (fim)" or "")
end

-- filtros de busca do catalogo (valores sao NOMES de itens dos enums do Roblox; nil = padrao do Roblox)
local FILTER = { sort = "Relevance", agg = nil, sales = nil, cat = nil, creatorType = nil, minP = nil, maxP = nil, creator = "", offSale = false }

local function startSearch(cat, keyword)
    loadToken += 1
    local my = loadToken
    if cat.favs then FAV.show(cat, keyword) return end
    clearGrid()
    pages = nil
    statusLbl.Text = "Buscando..."
    task.spawn(function()
        local function run(assetTypes, bundleTypes)
            local p = CatalogSearchParams.new()
            p.SearchKeyword = keyword or ""
            pcall(function() p.SortType = Enum.CatalogSortType[FILTER.sort] end)
            if FILTER.agg then pcall(function() p.SortAggregation = Enum.CatalogSortAggregation[FILTER.agg] end) end
            if FILTER.sales then pcall(function() p.SalesTypeFilter = Enum.SalesTypeFilter[FILTER.sales] end) end
            if FILTER.cat then pcall(function() p.CategoryFilter = Enum.CatalogCategoryFilter[FILTER.cat] end) end
            if FILTER.minP then pcall(function() p.MinPrice = FILTER.minP end) end
            if FILTER.maxP then pcall(function() p.MaxPrice = FILTER.maxP end) end
            if FILTER.creator ~= "" then
                pcall(function() p.CreatorName = FILTER.creator end)
                if FILTER.creatorType then pcall(function() p.CreatorType = Enum.CreatorTypeFilter[FILTER.creatorType] end) end
            end
            pcall(function() p.IncludeOffSale = FILTER.offSale end)
            if assetTypes then p.AssetTypes = assetTypes end
            if bundleTypes then p.BundleTypes = bundleTypes end
            return AES:SearchCatalog(p)
        end
        local ok, res = pcall(function()
            if cat.dynhead then
                -- FIX Rostos Dinamicos: tenta DynamicHead, depois Head, depois bundles DynamicHead
                local attempts = {
                    function()
                        local bt = {}
                        for _, nme in ipairs({ "DynamicHead", "DynamicHeadAvatar" }) do
                            local okE, v = pcall(function() return Enum.BundleType[nme] end)
                            if okE and v then bt[#bt + 1] = v end
                        end
                        if #bt == 0 then error("sem BundleType") end
                        return run(nil, bt)
                    end,
                    function() return run({ Enum.AvatarAssetType.DynamicHead }) end,
                    function() return run({ Enum.AvatarAssetType.Head }) end,
                }
                local lastRes, lastErr
                for _, f in ipairs(attempts) do
                    local okA, r = pcall(f)
                    if okA and r then
                        local okP, cur = pcall(function() return r:GetCurrentPage() end)
                        if okP and type(cur) == "table" and #cur > 0 then return r end
                        lastRes = r
                    else
                        lastErr = r
                    end
                end
                if lastRes then return lastRes end
                error(tostring(lastErr or "sem resultados"))
            end
            local at = cat.asset and { Enum.AvatarAssetType[cat.asset] } or nil
            local bt = cat.bundle and { Enum.BundleType[cat.bundle] } or nil
            return run(at, bt)
        end)
        if my ~= loadToken then return end
        if not ok or not res then
            statusLbl.Text = "SearchCatalog falhou: " .. tostring(res) .. "  (use 'Add ID' para itens específicos)"
            return
        end
        pages = res
        showPage(cat, my)
    end)
end

-- Carrega a proxima pagina sozinho quando a rolagem chega perto do fim da grade, ou quando a grade ainda
-- nao enche a janela. So reage a eventos (CanvasPosition / AbsoluteCanvasSize mudando); nao ha loop em segundo plano.
do
    local loadingMore, retryAt = false, 0
    local function loadMore()
        if loadingMore or os.clock() < retryAt then return end
        if not pages or pages.IsFinished or not currentCat or not grid.Visible then return end
        loadingMore = true
        local my = loadToken
        task.spawn(function()
            local ok, err = pcall(function() pages:AdvanceToNextPageAsync() end)
            if not ok then
                statusLbl.Text = "Erro: " .. tostring(err)
                retryAt = os.clock() + 3
            elseif my == loadToken then
                showPage(currentCat, my)
            end
            loadingMore = false
        end)
    end
    local function checkMore()
        if grid.CanvasPosition.Y + grid.AbsoluteWindowSize.Y >= grid.AbsoluteCanvasSize.Y - 400 then loadMore() end
    end
    grid:GetPropertyChangedSignal("CanvasPosition"):Connect(checkMore)
    grid:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(checkMore)
end

searchBtn.MouseButton1Click:Connect(function() if currentCat then startSearch(currentCat, searchBox.Text) end end)
searchBox.FocusLost:Connect(function(enter) if enter and currentCat then startSearch(currentCat, searchBox.Text) end end)

-- ===== painel de filtros do catalogo =====
-- As opcoes de ordenar/periodo/venda/categoria/tipo de criador sao lidas dos enums do proprio Roblox em tempo de execucao
-- (Enum.X:GetEnumItems()); o que o seu cliente nao tiver simplesmente nao aparece. Padrao de ordenacao: Relevante.
do
    local LABELS = {
        Relevance = "Relevante", MostFavorited = "Mais favoritados", Bestselling = "Mais vendidos",
        RecentlyCreated = "Mais recentes", PriceHighToLow = "Maior preço", PriceLowToHigh = "Menor preço",
        PastDay = "Hoje", PastWeek = "Semana", PastMonth = "Mês", AllTime = "Sempre",
        All = "Todos", Collectibles = "Colecionáveis", Premium = "Premium", TimedOptions = "Tempo limitado",
        None = "Nenhuma", Featured = "Destaques", CommunityCreations = "Criações da comunidade", Recommended = "Recomendados",
        User = "Usuário", Group = "Grupo",
    }
    local function enumItems(name)
        local ok, items = pcall(function() return Enum[name]:GetEnumItems() end)
        if not ok or type(items) ~= "table" then return {} end
        table.sort(items, function(a, b) return a.Value < b.Value end)
        return items
    end

    local panel = mk("Frame", {
        Name = "Filters",
        Size = UDim2.new(1, -16, 1, -(SEARCH_BOTTOM + 8)),
        Position = UDim2.fromOffset(8, SEARCH_BOTTOM),
        BackgroundColor3 = C.side, Visible = false, ZIndex = 20,
    }, main)
    corner(panel, 10)
    mk("UIStroke", { Color = C.rim, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Transparency = 0.3 }, panel)
    local head = label("Filtros", panel, UDim2.fromOffset(120, 40), UDim2.fromOffset(14, 4), 18, C.accent)
    head.Font = Enum.Font.GothamBold
    local applyBtn = button("Aplicar", panel, UDim2.fromOffset(92, 34), UDim2.new(1, -102, 0, 7), C.good)
    local clearBtn = button("Limpar", panel, UDim2.fromOffset(84, 34), UDim2.new(1, -194, 0, 7), C.bad)
    local body = mk("ScrollingFrame", {
        Size = UDim2.new(1, -20, 1, -54), Position = UDim2.fromOffset(10, 48), BackgroundTransparency = 1, BorderSizePixel = 0,
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 4,
    }, panel)
    mk("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, body)

    local order = 0
    local function nxt() order += 1 return order end
    local paints = {}

    local function section(text)
        local l = label(text, body, UDim2.new(1, 0, 0, 20), nil, 13, C.dim)
        l.Font = Enum.Font.GothamBold
        l.LayoutOrder = nxt()
    end

    local function chipRow(title, enumName, key, allowNone, fallback)
        local items = enumItems(enumName)
        if #items == 0 then return end
        section(title)
        local sc = mk("ScrollingFrame", {
            Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
            CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollingDirection = Enum.ScrollingDirection.X,
            LayoutOrder = nxt(),
        }, body)
        mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), VerticalAlignment = Enum.VerticalAlignment.Center }, sc)
        local btns = {}
        local function paint()
            for name, b in pairs(btns) do tw(b, 0.15, { BackgroundColor3 = (FILTER[key] == name) and C.accent or C.btn }) end
        end
        for _, item in ipairs(items) do
            local text = LABELS[item.Name] or item.Name
            btns[item.Name] = button(text, sc, UDim2.fromOffset((utf8.len(text) or #text) * 8 + 26, 32), nil, C.btn, function()
                if allowNone and FILTER[key] == item.Name then FILTER[key] = fallback else FILTER[key] = item.Name end
                paint()
            end)
        end
        paint()
        paints[#paints + 1] = paint
    end

    chipRow("Ordenar por", "CatalogSortType", "sort", false, "Relevance")
    chipRow("Período (vale para Mais vendidos / Mais favoritados)", "CatalogSortAggregation", "agg", true, nil)
    chipRow("Tipo de venda", "SalesTypeFilter", "sales", true, nil)
    chipRow("Categoria", "CatalogCategoryFilter", "cat", true, nil)

    local function box(placeholder, parent, size, pos)
        local b = mk("TextBox", {
            PlaceholderText = placeholder, Text = "", Size = size, Position = pos or UDim2.new(), BackgroundColor3 = C.card,
            TextColor3 = C.text, PlaceholderColor3 = C.dim, Font = Enum.Font.Gotham, TextSize = 14, ClearTextOnFocus = false,
        }, parent) corner(b, 8)
        return b
    end

    section("Preço (Robux)")
    local priceRow = mk("Frame", { Size = UDim2.new(1, 0, 0, 38), BackgroundTransparency = 1, LayoutOrder = nxt() }, body)
    local minBox = box("Mínimo", priceRow, UDim2.fromOffset(120, 36))
    local maxBox = box("Máximo", priceRow, UDim2.fromOffset(120, 36), UDim2.fromOffset(128, 0))

    section("Criador (usuário ou grupo)")
    local creatorBox = box("Nome do criador", body, UDim2.new(1, 0, 0, 36))
    creatorBox.LayoutOrder = nxt()
    chipRow("Tipo do criador (se o nome não achar nada)", "CreatorTypeFilter", "creatorType", true, nil)

    local offBtn = button("Mostrar indisponíveis: NÃO", body, UDim2.fromOffset(250, 34), nil, C.btn)
    offBtn.LayoutOrder = nxt()
    local function paintOff()
        offBtn.Text = "Mostrar indisponíveis: " .. (FILTER.offSale and "SIM" or "NÃO")
        tw(offBtn, 0.15, { BackgroundColor3 = FILTER.offSale and C.accent or C.btn })
    end
    offBtn.MouseButton1Click:Connect(function() FILTER.offSale = not FILTER.offSale paintOff() end)

    local function isDefault()
        return FILTER.sort == "Relevance" and not FILTER.agg and not FILTER.sales and not FILTER.cat and not FILTER.creatorType
            and not FILTER.minP and not FILTER.maxP and FILTER.creator == "" and not FILTER.offSale
    end
    local function markBtn() tw(filtBtn, 0.2, { BackgroundColor3 = isDefault() and C.btn or C.accent }) end
    local function num(t)
        local n = tonumber(t)
        if n and n >= 0 then return math.floor(n) end
    end
    local function readBoxes()
        FILTER.minP, FILTER.maxP = num(minBox.Text), num(maxBox.Text)
        if FILTER.minP and FILTER.maxP and FILTER.minP > FILTER.maxP then FILTER.minP, FILTER.maxP = FILTER.maxP, FILTER.minP end
        FILTER.creator = creatorBox.Text:match("^%s*(.-)%s*$")
    end
    local function rerun()
        if currentCat and not currentCat.favs and not currentCat.skin then startSearch(currentCat, searchBox.Text) end
    end

    applyBtn.MouseButton1Click:Connect(function()
        readBoxes()
        panel.Visible = false
        markBtn()
        rerun()
    end)
    clearBtn.MouseButton1Click:Connect(function()
        FILTER.sort, FILTER.agg, FILTER.sales, FILTER.cat, FILTER.creatorType = "Relevance", nil, nil, nil, nil
        FILTER.minP, FILTER.maxP, FILTER.creator, FILTER.offSale = nil, nil, "", false
        minBox.Text, maxBox.Text, creatorBox.Text = "", "", ""
        for _, p in ipairs(paints) do p() end
        paintOff()
        markBtn()
        rerun()
    end)
    filtBtn.MouseButton1Click:Connect(function() panel.Visible = not panel.Visible end)
    FILTER.close = function() panel.Visible = false end
end

idBtn.MouseButton1Click:Connect(function()
    local id = tonumber(idBox.Text)
    if not id or not currentCat then notify("ID inválido.") return end
    task.spawn(function()
        local nm = "ID " .. id
        local ok, info = pcall(function() return MPS:GetProductInfo(id, Enum.InfoType.Asset) end)
        if ok and info and info.Name then nm = info.Name end
        onItem(currentCat, { id = id, name = nm, bundle = currentCat.bundle ~= nil })
    end)
end)

---------------------------------------------------------------- emote play
local playing, playingId, emoteConn
local function stopEmote()
    if emoteConn then emoteConn:Disconnect() emoteConn = nil end
    local t = playing
    playing, playingId = nil, nil
    XT.emoteSet(nil)
    if t then pcall(function() t:Stop(0.2) end) end
end
playEmote = function(id)
    local hum = getHum()
    if not hum then return end
    -- clicar no mesmo emote de novo para (toggle), igual ao menu real
    if playing and playingId == id then stopEmote() return end
    stopEmote()
    task.spawn(function()
        local list = loadAsset(id)
        local anim = list and findFirst(list, "Animation")
        if not anim then
            local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. id) end)
            anim = ok and objs and (objs[1]:IsA("Animation") and objs[1] or objs[1]:FindFirstChildWhichIsA("Animation", true))
        end
        if anim then
            local animator = hum:FindFirstChildOfClass("Animator") or hum
            local ok2, tr = pcall(function() return animator:LoadAnimation(anim) end)
            if ok2 and tr then
                tr.Priority = Enum.AnimationPriority.Action
                tr:Play(0.2)
                playing, playingId = tr, id
                XT.emoteSet(id)
                local t0 = os.clock()
                -- emote termina sozinho se nao for loop; para ao andar/pular/morrer (igual aos emotes reais)
                emoteConn = RunService.Heartbeat:Connect(function()
                    if playing ~= tr then return end
                    local h = getHum()
                    local moving = h and (h.MoveDirection.Magnitude > 0.1 or h:GetState() == Enum.HumanoidStateType.Jumping
                        or h:GetState() == Enum.HumanoidStateType.Freefall or h.Health <= 0)
                    if (moving and os.clock() - t0 > 0.25) or not h or h ~= hum then
                        stopEmote()
                    end
                end)
                tr.Stopped:Connect(function() if playing == tr then playing, playingId = nil, nil XT.emoteSet(nil) if emoteConn then emoteConn:Disconnect() emoteConn = nil end end end)
                return
            end
        end
        notify("Não consegui tocar este emote (GetObjects indisponível ou não é Animation).")
    end)
end

---------------------------------------------------------------- ROLETA DE EMOTES (v5.27)
-- Ate 10 emotes escolhidos no catalogo (botao +/- no card). Salva em CATALAGO/emotewheel.json (writefile).
-- Abre com a tecla (padrao B, pode trocar) ou pelo botao redondo (arrastavel). ScreenGui propria => funciona nos modos tela e 3D.
-- Tudo dentro de uma funcao: nao consome locals do chunk principal.
;(function()
    local MAX = 10
    local FILE = "CATALAGO/emotewheel.json"
    local W = { slots = {}, key = "B", btn = true, bx = 14, by = nil, edit = false, listening = false, isOpen = false }
    XT.W = W

    local canFS = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
    local function save()
        if not canFS then return end
        pcall(function()
            if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder("CATALAGO") then makefolder("CATALAGO") end
            local out = { slots = {}, key = W.key, btn = W.btn, bx = W.bx, by = W.by }
            for _, s in ipairs(W.slots) do out.slots[#out.slots + 1] = { id = tostring(s.id), name = s.name } end
            writefile(FILE, HttpService:JSONEncode(out))
        end)
    end
    if canFS then
        pcall(function()
            if not isfile(FILE) then return end
            local d = HttpService:JSONDecode(readfile(FILE))
            if type(d) ~= "table" then return end
            for _, s in ipairs(d.slots or {}) do
                local id = type(s) == "table" and tonumber(s.id)
                if id and #W.slots < MAX then W.slots[#W.slots + 1] = { id = id, name = tostring(s.name or id) } end
            end
            if type(d.key) == "string" then
                local ok, kc = pcall(function() return Enum.KeyCode[d.key] end)
                if ok and kc then W.key = d.key end
            end
            if type(d.btn) == "boolean" then W.btn = d.btn end
            if type(d.bx) == "number" then W.bx = d.bx end
            if type(d.by) == "number" then W.by = d.by end
        end)
    end

    local function indexOf(id) for i, s in ipairs(W.slots) do if s.id == id then return i end end end
    local changed = {}
    local function fire()
        for i = #changed, 1, -1 do
            local ok, alive = pcall(changed[i])
            if not ok or alive == false then table.remove(changed, i) end
        end
    end
    XT.wheelHas = function(id) return indexOf(id) ~= nil end
    XT.wheelOnChange = function(f) changed[#changed + 1] = f end
    -- devolve: true (adicionou) / false (removeu) / nil (cheia), e uma mensagem
    XT.wheelToggle = function(id, name)
        local i = indexOf(id)
        if i then
            table.remove(W.slots, i) save() fire()
            return false, ("Removido da roda (%d/%d)"):format(#W.slots, MAX)
        end
        if #W.slots >= MAX then return nil, "A roda está cheia (10/10). Remova um emote antes." end
        W.slots[#W.slots + 1] = { id = id, name = tostring(name or id) }
        save() fire()
        return true, ("Adicionado à roda (%d/%d): %s"):format(#W.slots, MAX, tostring(name or id))
    end

    ------------------------------------------------ UI
    W.btn = true   -- v5.28: o botao redondo e sempre visivel (os botoes Editar/Tecla/Botao foram removidos)
    local wg = mk("ScreenGui", {
        Name = "CATALAGO_WHEEL", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 1000000,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    pcall(function() wg.ScreenInsets = Enum.ScreenInsets.None end)
    wg.Parent = guiParent()
    XT.wheelDestroy = function() pcall(function() wg:Destroy() end) end

    local back = mk("TextButton", {
        Text = "", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1,
        AutoButtonColor = false, Visible = false, ZIndex = 1,
    }, wg)
    local root = mk("Frame", {
        Size = UDim2.fromOffset(400, 400), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        BackgroundTransparency = 1, Visible = false, ZIndex = 2,
    }, wg)
    local rscale = mk("UIScale", { Scale = 1 }, root)
    local disc = mk("Frame", {
        Size = UDim2.fromOffset(400, 400), BackgroundTransparency = 1, ZIndex = 2,
    }, root)
    local centerLbl = mk("TextLabel", {
        Size = UDim2.fromOffset(150, 70), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(200, 200),
        BackgroundTransparency = 1, TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 15, TextWrapped = true,
        Text = "", ZIndex = 3, TextStrokeTransparency = 0.3,
    }, disc)

    local RAD = 140
    local function idleText() return ("ROLETA\n%d/%d"):format(#W.slots, MAX) end
    local function slotAng(i) return math.rad(-90 + (i - 1) * 36) end
    local function slotPos(i) return UDim2.fromOffset(200 + math.cos(slotAng(i)) * RAD, 200 + math.sin(slotAng(i)) * RAD) end

    local slotBtns = {}
    local close, render
    -- animate = true: cada botao nasce num ponto ALEATORIO da tela e voa (tween 0.3s) ate o lugar dele na roda
    render = function(animate)
        for _, d in ipairs(slotBtns) do pcall(function() d.b:Destroy() end) end
        table.clear(slotBtns)
        centerLbl.Text = idleText()
        local cam = workspace.CurrentCamera
        local vs = cam and cam.ViewportSize or Vector2.new(800, 600)
        local k = math.max(rscale.Scale, 0.05)
        for i = 1, MAX do
            local s = W.slots[i]
            local pos = slotPos(i)
            local b
            if s then
                b = mk("ImageButton", {
                    Size = UDim2.fromOffset(76, 76), AnchorPoint = Vector2.new(0.5, 0.5), Position = pos,
                    BackgroundColor3 = C.card, Image = "rbxthumb://type=Asset&id=" .. s.id .. "&w=150&h=150",
                    ScaleType = Enum.ScaleType.Crop, AutoButtonColor = false, ZIndex = 4,
                }, disc)
            else
                b = mk("TextButton", {
                    Size = UDim2.fromOffset(76, 76), AnchorPoint = Vector2.new(0.5, 0.5), Position = pos,
                    BackgroundColor3 = C.card, BackgroundTransparency = 0.5, Text = "+", TextColor3 = C.dim,
                    Font = Enum.Font.GothamBold, TextSize = 26, AutoButtonColor = false, ZIndex = 4,
                }, disc)
            end
            corner(b, 38)
            local st = mk("UIStroke", { Color = C.rim, Thickness = 2.5 }, b)
            local sc = mk("UIScale", { Scale = 1 }, b)
            local d = { b = b, sc = sc, ang = slotAng(i), tws = {} }
            if animate then
                -- ponto aleatorio da tela convertido para o espaco do disco (a roda fica no centro da tela)
                local rx, ry = math.random() * vs.X, math.random() * vs.Y
                b.Position = UDim2.fromOffset(200 + (rx - vs.X / 2) / k, 200 + (ry - vs.Y / 2) / k)
                b.Rotation = math.random(-300, 300)
                sc.Scale = 0.3
                d.tws[1] = tw(b, 0.3, { Position = pos, Rotation = 0 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
                d.tws[2] = tw(sc, 0.3, { Scale = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
            end
            b.MouseEnter:Connect(function()
                if not W.isOpen then return end
                d.tws[2] = tw(sc, 0.12, { Scale = 1.1 })
                st.Color = C.accent
                centerLbl.Text = s and s.name or "Vazio\n(adicione pelo catálogo)"
            end)
            b.MouseLeave:Connect(function()
                if not W.isOpen then return end
                d.tws[2] = tw(sc, 0.12, { Scale = 1 })
                st.Color = C.rim
                centerLbl.Text = idleText()
            end)
            b.MouseButton1Click:Connect(function()
                if not W.isOpen then return end
                if not s then notify("Slot vazio: no catálogo, toque no + do emote para pôr aqui.") return end
                close()
                playEmote(s.id)
            end)
            slotBtns[#slotBtns + 1] = d
        end
    end
    changed[#changed + 1] = function()
        if not wg.Parent then return false end
        if W.isOpen then render(false) end
        pcall(refreshSelection)   -- atualiza o contorno verde dos cards do catalogo
        return true
    end

    ------------------------------------------------ ICONE do botao (desenhado so com Frames, sem fundo)
    local FBS = 54
    local DARK = Color3.fromRGB(10, 10, 22)
    local CYAN = Color3.fromRGB(80, 220, 255)
    local LILAC = Color3.fromRGB(176, 166, 255)
    local fb = mk("TextButton", {
        Text = "", AutoButtonColor = false, BackgroundTransparency = 1, BorderSizePixel = 0,
        Size = UDim2.fromOffset(FBS, FBS), Visible = true, ZIndex = 6,
        Position = UDim2.fromOffset(14, 14),
    }, wg)
    local icon = mk("Frame", {
        Size = UDim2.fromOffset(FBS, FBS), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(27, 27),
        BackgroundTransparency = 1, ZIndex = 7,
    }, fb)
    local iscale = mk("UIScale", { Scale = 1 }, icon)

    -- v5.28: o botao fica NO MESMO LUGAR da pilula do catalogo minimizado (mesma borda, mesma posicao fixa),
    -- mas ao lado dela, sem ficar por cima. Se a pilula mudar de lugar (TOP/BOTTOM/LEFT/RIGHT), o botao acompanha.
    local dockSpot, dockX, dockY
    local function dock()
        local ok, c, sz = pcall(function() return XT.miniTarget() end)
        if not ok or not c then return end
        local S = gui.AbsoluteSize
        if S.X < 100 or S.Y < 100 then return end
        local spot = XT.mini.spot
        if spot == dockSpot and S.X == dockX and S.Y == dockY then return end
        local first = dockSpot == nil
        dockSpot, dockX, dockY = spot, S.X, S.Y
        local x, y
        if spot >= 3 then x, y = c.X - FBS / 2, c.Y + sz.Y / 2 + 8      -- pilula vertical: botao embaixo dela
        else x, y = c.X + sz.X / 2 + 8, c.Y - FBS / 2 end               -- pilula horizontal: botao a direita dela
        x = math.clamp(x, 0, math.max(S.X - FBS, 0))
        y = math.clamp(y, 0, math.max(S.Y - FBS, 0))
        local pos = UDim2.fromOffset(math.round(x), math.round(y))
        if first then fb.Position = pos else tw(fb, 0.25, { Position = pos }) end
    end
    dock()

    local function group(parent, z)
        return mk("Frame", {
            Size = UDim2.fromOffset(FBS, FBS), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(27, 27),
            BackgroundTransparency = 1, ZIndex = z,
        }, parent)
    end
    local function dot(parent, x, y, dia, col, z)
        local f = mk("Frame", {
            Size = UDim2.fromOffset(dia, dia), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x, y),
            BackgroundColor3 = col, BorderSizePixel = 0, ZIndex = z,
        }, parent)
        mk("UICorner", { CornerRadius = UDim.new(0.5, 0) }, f)
        mk("UIStroke", { Color = DARK, Thickness = 1.2, Transparency = 0.35 }, f)
        return f
    end
    local function bar(parent, x1, y1, x2, y2, th, col, z)
        local dx, dy = x2 - x1, y2 - y1
        local len = math.sqrt(dx * dx + dy * dy) + th * 0.6
        local f = mk("Frame", {
            Size = UDim2.fromOffset(th, len), AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromOffset((x1 + x2) / 2, (y1 + y2) / 2), Rotation = math.deg(math.atan2(-dx, dy)),
            BackgroundColor3 = col, BorderSizePixel = 0, ZIndex = z,
        }, parent)
        mk("UICorner", { CornerRadius = UDim.new(0.5, 0) }, f)
        mk("UIStroke", { Color = DARK, Thickness = 1.2, Transparency = 0.35 }, f)
        return f
    end

    -- aro com gradiente + 8 contas girando
    local orbit = group(icon, 7)
    local ringShadow = mk("Frame", {
        Size = UDim2.fromOffset(42, 42), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(27, 27),
        BackgroundTransparency = 1, ZIndex = 7,
    }, orbit)
    mk("UICorner", { CornerRadius = UDim.new(0.5, 0) }, ringShadow)
    mk("UIStroke", { Color = DARK, Thickness = 5.5, Transparency = 0.55 }, ringShadow)
    local ring = mk("Frame", {
        Size = UDim2.fromOffset(42, 42), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(27, 27),
        BackgroundTransparency = 1, ZIndex = 8,
    }, orbit)
    mk("UICorner", { CornerRadius = UDim.new(0.5, 0) }, ring)
    local ringStroke = mk("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2.5 }, ring)
    mk("UIGradient", {
        Rotation = 45,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, C.accent), ColorSequenceKeypoint.new(0.5, CYAN), ColorSequenceKeypoint.new(1, C.accent),
        }),
    }, ringStroke)
    for n = 0, 7 do
        local a = math.rad(n * 45 - 90)
        local big = n % 2 == 0
        dot(orbit, 27 + math.cos(a) * 22.2, 27 + math.sin(a) * 22.2, big and 6.5 or 4.5, big and C.text or LILAC, 9)
    end

    -- X (estado ABERTO)
    local xg = group(icon, 10)
    xg.Rotation = -90
    local xscale = mk("UIScale", { Scale = 0.001 }, xg)
    bar(xg, 19.5, 19.5, 34.5, 34.5, 4, C.text, 10)
    bar(xg, 34.5, 19.5, 19.5, 34.5, 4, C.text, 10)

    local function setIcon(isOpen)
        tw(xscale, 0.22, { Scale = isOpen and 1 or 0.001 }, isOpen and Enum.EasingStyle.Back or Enum.EasingStyle.Quint)
        tw(xg, 0.22, { Rotation = isOpen and 0 or -90 }, Enum.EasingStyle.Quint)
    end

    -- vida do icone: o aro gira
    local dockAcc = 0
    track(RunService.Heartbeat:Connect(function(dt)
        if not wg.Parent then return end
        dockAcc += dt
        if dockAcc > 0.25 then dockAcc = 0 dock() end
        orbit.Rotation = (orbit.Rotation + dt * (W.isOpen and 70 or 24)) % 360
    end))
    fb.MouseEnter:Connect(function() tw(iscale, 0.12, { Scale = 1.1 }) end)
    fb.MouseLeave:Connect(function() tw(iscale, 0.12, { Scale = 1 }) end)

    -- abrir / fechar
    local token = 0
    local function fit()
        local cam = workspace.CurrentCamera
        local v = cam and cam.ViewportSize or Vector2.new(800, 600)
        return math.clamp(math.min(v.X / 430, v.Y / 430), 0.5, 1)
    end
    local function open()
        token += 1
        W.isOpen = true
        rscale.Scale = fit()
        back.Visible, root.Visible = true, true
        back.BackgroundTransparency = 1
        tw(back, 0.2, { BackgroundTransparency = 0.55 })
        render(true)
        centerLbl.TextTransparency = 1
        tw(centerLbl, 0.3, { TextTransparency = 0 })
        setIcon(true)
    end
    -- fechar: a roleta GIRA EM ESPIRAL (raio -> 0, giro, encolhendo) e some em 0.2s
    close = function()
        if not W.isOpen then return end
        token += 1
        local my = token
        W.isOpen = false
        setIcon(false)
        tw(back, 0.2, { BackgroundTransparency = 1 })
        tw(centerLbl, 0.2, { TextTransparency = 1 })
        local items = {}
        for i, d in ipairs(slotBtns) do
            items[i] = d
            for _, t in ipairs(d.tws) do pcall(function() t:Cancel() end) end
        end
        task.spawn(function()
            local t0 = os.clock()
            while my == token do
                local a = math.clamp((os.clock() - t0) / 0.2, 0, 1)
                local e = a * a
                for _, d in ipairs(items) do
                    if d.b.Parent then
                        local r = RAD * (1 - e)
                        local ang = d.ang + e * math.rad(300)
                        d.b.Position = UDim2.fromOffset(200 + math.cos(ang) * r, 200 + math.sin(ang) * r)
                        d.b.Rotation = e * 360
                        d.sc.Scale = math.max(0.001, 1 - e)
                    end
                end
                if a >= 1 then break end
                RunService.RenderStepped:Wait()
            end
            if my ~= token then return end
            back.Visible, root.Visible = false, false
        end)
    end
    W.toggle = function() if W.isOpen then close() else open() end end
    back.MouseButton1Click:Connect(close)

    -- toque: abre / fecha (a posicao agora e fixa, colada na pilula do catalogo)
    fb.MouseButton1Down:Connect(function() tw(iscale, 0.08, { Scale = 0.88 }) end)
    fb.MouseButton1Up:Connect(function() tw(iscale, 0.12, { Scale = 1 }) end)
    fb.MouseButton1Click:Connect(function() W.toggle() end)

    -- tecla de atalho (a salva em emotewheel.json, padrao B)
    track(UIS.InputBegan:Connect(function(input, gp)
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        if gp or UIS:GetFocusedTextBox() or XT.tutOn then return end
        if input.KeyCode.Name == W.key then
            W.toggle()
        elseif input.KeyCode == Enum.KeyCode.Escape and W.isOpen then
            close()
        end
    end))
end)()

---------------------------------------------------------------- avatar
local copying = false
local function copyAvatarFromBox()
    local name = (userBox.Text or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if name == "" then notify("Digite um usuário.") return end
    if copying then return end
    copying = true
    task.spawn(function()
        local ok, uid = pcall(function() return Players:GetUserIdFromNameAsync(name) end)
        if not ok or not uid then copying = false notify("Usuário não encontrado.") return end
        local ok2, d = pcall(function() return Players:GetHumanoidDescriptionFromUserId(uid) end)
        if not ok2 or not d then copying = false notify("Não consegui ler o avatar: " .. tostring(d)) return end
        local st = descToState(d)
        state = st
        active = true
        notify("Copiando avatar de " .. name)
        scheduleApply()
        copying = false
    end)
end
copyBtn.MouseButton1Click:Connect(function()
    userBox:ReleaseFocus() -- fecha o teclado do celular
    copyAvatarFromBox()
end)
userBox.FocusLost:Connect(function(enter) if enter then copyAvatarFromBox() end end)
myAvBtn.MouseButton1Click:Connect(function()
    unequipAll()
    notify("Voltando ao seu avatar base.")
end)

---------------------------------------------------------------- menu de bundle / pack de animação (v4.0: refeito)
-- Mesmo modal para "Avatar" (bundle de corpo) e "Packs de Animação". A logica de equipar/remover e a mesma da v3.11;
-- mudou so a interface. Os locals ficam dentro do bloco `do` / na tabela P (limite de 200 locals do Luau).
local backdrop = mk("TextButton", {
    Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, Text = "",
    Visible = false, ZIndex = 49, AutoButtonColor = false,
}, gui)
local modal = mk("Frame", {
    Size = UDim2.fromOffset(460, 560), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    BackgroundColor3 = C.side, Visible = false, ZIndex = 50,
}, gui) corner(modal, 16) lip(modal, 8)
XT.overlay(backdrop) XT.overlay(modal)   -- v5.9: segue o catalogo para a tela 3D
mk("UIStroke", { Color = C.accent, Thickness = 1.5, Transparency = 0.6, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, modal)
local modalScale = mk("UIScale", { Scale = 0.8 }, modal)
local modalToken = 0
local function showModal()
    modalToken += 1
    -- cabe em telas pequenas (celular): 460x560 no maximo, 24 px de folga
    -- v5.9: no modo 3D o limite e o canvas da tela 3D (XT.viewSize), nao a tela do jogador
    local vp = XT.viewSize()
    if vp.X > 1 and vp.Y > 1 then
        modal.Size = UDim2.fromOffset(math.clamp(vp.X - 24, 300, 460), math.clamp(vp.Y - 24, 380, 560))
    end
    backdrop.Visible, modal.Visible = true, true
    backdrop.BackgroundTransparency = 1
    modalScale.Scale = 0.8
    tw(backdrop, 0.3, { BackgroundTransparency = 0.45 })
    tw(modalScale, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
end
local function closeModal()
    modalToken += 1
    local my = modalToken
    if XT.packUI then XT.packUI.clearSkeleton() end   -- para o pulso do "carregando" se fechar no meio
    if XT.packUI and XT.packUI.pv then XT.packUI.pv.stop() end   -- v5.28: para o boneco do preview
    tw(backdrop, 0.22, { BackgroundTransparency = 1 })
    local t = tw(modalScale, 0.22, { Scale = 0.85 }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
    t.Completed:Connect(function() if my == modalToken then modal.Visible, backdrop.Visible = false, false end end)
end
backdrop.MouseButton1Click:Connect(closeModal)

do
    local P = {
        GROUPS = {
            { key = "body", title = "CORPO",          color = Color3.fromRGB(120, 130, 255) },
            { key = "head", title = "CABEÇA",         color = Color3.fromRGB(255, 172, 72) },
            { key = "face", title = "ROSTO DINÂMICO", color = Color3.fromRGB(255, 112, 178) },
            { key = "anim", title = "ANIMAÇÕES",      color = Color3.fromRGB(72, 188, 255) },
        },
        sel = {}, rows = {}, hdrs = {}, skel = {}, order = 0, stoken = 0,
    }
    XT.packUI = P
    P.GOLD = Color3.fromRGB(255, 205, 60)

    ------------------------------------------------ cabecalho
    P.thumb = mk("ImageLabel", {
        Size = UDim2.fromOffset(56, 56), Position = UDim2.fromOffset(16, 14), BackgroundColor3 = C.card,
        Image = "", ScaleType = Enum.ScaleType.Fit, ZIndex = 51,
    }, modal)
    corner(P.thumb, 12)
    mk("UIStroke", { Color = C.rim, Thickness = 1.2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, P.thumb)

    P.title = label("", modal, UDim2.new(1, -150, 0, 24), UDim2.fromOffset(84, 16), 18, C.text)
    P.title.Font = Enum.Font.GothamBold
    P.title.ZIndex = 51
    P.title.TextWrapped = false
    P.title.TextTruncate = Enum.TextTruncate.AtEnd

    P.sub = label("", modal, UDim2.new(1, -150, 0, 18), UDim2.fromOffset(84, 44), 12, C.dim)
    P.sub.ZIndex = 51
    P.sub.TextWrapped = false
    P.sub.TextTruncate = Enum.TextTruncate.AtEnd

    P.closeBtn = button("", modal, UDim2.fromOffset(34, 34), UDim2.new(1, -50, 0, 16), C.btn, closeModal)
    P.closeBtn.ZIndex = 52
    icon("close", P.closeBtn, 16, C.text)

    mk("Frame", {
        Size = UDim2.new(1, -32, 0, 1), Position = UDim2.fromOffset(16, 82), BackgroundColor3 = C.rim,
        BackgroundTransparency = 0.4, BorderSizePixel = 0, ZIndex = 51,
    }, modal)

    ------------------------------------------------ lista
    P.list = mk("ScrollingFrame", {
        Size = UDim2.new(1, -24, 1, -(90 + 136)), Position = UDim2.fromOffset(12, 90),
        BackgroundTransparency = 1, BorderSizePixel = 0, CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 4, ScrollBarImageColor3 = C.accent, ZIndex = 51,
    }, modal)
    mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, P.list)
    mk("UIPadding", { PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6) }, P.list)

    ------------------------------------------------ rodape
    P.foot = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 132), Position = UDim2.new(0, 0, 1, -132), BackgroundColor3 = C.bg,
        BorderSizePixel = 0, ZIndex = 51,
    }, modal)
    corner(P.foot, 16)
    mk("Frame", { Size = UDim2.new(1, 0, 0, 20), BackgroundColor3 = C.bg, BorderSizePixel = 0, ZIndex = 51 }, P.foot)   -- esquadra o topo do rodape

    P.status = label("", P.foot, UDim2.new(1, -32, 0, 16), UDim2.fromOffset(16, 10), 12, C.dim)
    P.status.ZIndex = 52
    P.status.TextWrapped = false
    P.status.TextTruncate = Enum.TextTruncate.AtEnd

    ------------------------------------------------ logica
    -- AssetTypeId -> grupo, slot (chave em state.prop) e rotulo
    P.classify = function(typeId)
        if typeId == 17 or typeId == 79 then return "head", "Head", BODY_LABEL.Head end
        if XT.MOOD_TYPE and typeId == XT.MOOD_TYPE then return "face", "MoodAnimation", "Animação facial" end
        local bslot = BODY_TYPE[typeId]
        if bslot then return "body", bslot, BODY_LABEL[bslot] end
        local aslot = ANIM_TYPE[typeId]
        if aslot then return "anim", aslot, ANIM_LABEL[aslot] end
    end

    -- esta linha ja esta equipada (no state) ou so marcada?
    P.isApplied = function(r)
        if r.kind == "scale" then return XT.sameScale(state.scale, r.scale) end
        if r.kind == "colors" then return XT.sameColors(state.colors, r.colors) end
        return state.prop[r.slot] == r.id
    end

    -- visual de uma linha: desligado (cinza), marcado mas ainda nao aplicado (roxo), marcado e equipado (verde)
    P.paint = function(r)
        local on = P.sel[r.slot] and true or false
        local applied = P.isApplied(r) and true or false
        local base = on and C.card:Lerp(C.accent, 0.16) or C.card
        if r.hover then base = base:Lerp(Color3.new(1, 1, 1), 0.06) end
        tw(r.row, 0.15, { BackgroundColor3 = base })
        tw(r.stroke, 0.18, { Transparency = on and 0.25 or 1 })
        tw(r.track, 0.18, { BackgroundColor3 = on and (applied and C.good or C.accent) or C.btn })
        tw(r.knob, 0.2, { Position = on and UDim2.fromOffset(25, 3) or UDim2.fromOffset(3, 3) }, Enum.EasingStyle.Back)
        r.slotLbl.Text = r.label .. (applied and "  ·  equipado" or "")
    end

    P.refreshAll = function()
        local total, on = #P.rows, 0
        for _, r in ipairs(P.rows) do
            if P.sel[r.slot] then on += 1 end
            P.paint(r)
        end
        for _, h in ipairs(P.hdrs) do
            local n, m = 0, 0
            for _, r in ipairs(P.rows) do
                if r.group == h.key then
                    m += 1
                    if P.sel[r.slot] then n += 1 end
                end
            end
            h.count.Text = n .. "/" .. m
            h.btn.Text = (m > 0 and n == m) and "Limpar" or "Marcar todos"
        end
        P.status.TextColor3 = C.dim
        P.status.Text = (total == 0) and "Carregando componentes..." or (on .. " de " .. total .. " marcados")
    end

    -- mensagem curta no rodape (o toast global vem desligado por padrao, entao o retorno visual fica aqui)
    P.flash = function(text, color)
        P.stoken += 1
        local my = P.stoken
        P.status.Text = text
        P.status.TextColor3 = color or C.good
        task.delay(2.2, function()
            if my == P.stoken and P.status.Parent then P.refreshAll() end
        end)
    end

    P.applyRows = function()
        state.scale = state.scale or {}
        for _, r in ipairs(P.rows) do
            if r.kind == "scale" then
                if P.sel[r.slot] then state.scale = deepcopy(r.scale)
                elseif XT.sameScale(state.scale, r.scale) then state.scale = {} end
            elseif r.kind == "colors" then
                if P.sel[r.slot] then state.colors = deepcopy(r.colors)
                elseif XT.sameColors(state.colors, r.colors) then state.colors = {} end
            elseif P.sel[r.slot] then
                state.prop[r.slot] = r.id
            elseif state.prop[r.slot] == r.id then
                state.prop[r.slot] = nil
            end
        end
        active = true
        scheduleApply()
    end

    ------------------------------------------------ pecas da lista
    P.addHeader = function(g)
        P.order += 1
        local h = mk("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, ZIndex = 52, LayoutOrder = P.order }, P.list)
        local dot = mk("Frame", {
            Size = UDim2.fromOffset(8, 8), Position = UDim2.new(0, 4, 0.5, -4), BackgroundColor3 = g.color, BorderSizePixel = 0, ZIndex = 53,
        }, h)
        corner(dot, 4)
        local t = label(g.title, h, UDim2.new(1, -200, 1, 0), UDim2.fromOffset(20, 0), 12, g.color)
        t.Font = Enum.Font.GothamBold
        t.ZIndex = 53
        t.TextWrapped = false
        local cnt = label("", h, UDim2.fromOffset(44, 30), UDim2.new(1, -144, 0, 0), 12, C.dim, Enum.TextXAlignment.Right)
        cnt.ZIndex = 53
        cnt.TextWrapped = false
        local b = button("Marcar todos", h, UDim2.fromOffset(92, 24), UDim2.new(1, -92, 0.5, -12), C.btn, function()
            local n, m = 0, 0
            for _, r in ipairs(P.rows) do
                if r.group == g.key then
                    m += 1
                    if P.sel[r.slot] then n += 1 end
                end
            end
            local setTo = (n < m) and true or nil
            for _, r in ipairs(P.rows) do
                if r.group == g.key then P.sel[r.slot] = setTo end
            end
            P.refreshAll()
        end)
        b.TextSize = 11
        b.ZIndex = 53
        P.hdrs[#P.hdrs + 1] = { key = g.key, count = cnt, btn = b }
    end

    P.addNote = function(text, color, bold)
        P.order += 1
        local l = label(text, P.list, UDim2.new(1, 0, 0, 20), nil, 12, color or C.dim)
        l.ZIndex = 52
        l.LayoutOrder = P.order
        l.TextTruncate = Enum.TextTruncate.AtEnd
        if bold then l.Font = Enum.Font.GothamBold end
    end

    P.addRow = function(g, labelText, nameText, slot, kind, id, scale, colors)
        P.order += 1
        local isAnim = false   -- v5.30: sem botao de play (o preview do pack foi removido)
        local hasThumb = (g.key ~= "anim")   -- v5.28: partes da bundle ganham um card com a imagem; animacoes ganham o play do preview
        local row = mk("TextButton", {
            Size = UDim2.new(1, 0, 0, hasThumb and 60 or 52), BackgroundColor3 = C.card, Text = "", AutoButtonColor = false,
            ZIndex = 52, LayoutOrder = P.order,
        }, P.list)
        corner(row, 11) lip(row, 4)
        local pop = mk("UIScale", { Scale = 0 }, row)
        tw(pop, 0.35, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out, math.min(#P.rows, 12) * 0.03)
        local stroke = mk("UIStroke", { Color = C.accent, Thickness = 1.5, Transparency = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, row)

        local textX, yOff = 24, 0
        if hasThumb then
            textX, yOff = 66, 4
            local thumb = mk("Frame", {
                Size = UDim2.fromOffset(44, 44), Position = UDim2.fromOffset(8, 8), BackgroundColor3 = C.bg, BorderSizePixel = 0, ZIndex = 53,
            }, row)
            corner(thumb, 10)
            mk("UIStroke", { Color = g.color, Thickness = 1.5, Transparency = 0.4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, thumb)
            if kind == "asset" and id then
                local img = mk("ImageLabel", {
                    Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, ZIndex = 54,
                    Image = "rbxthumb://type=Asset&id=" .. tostring(id) .. "&w=150&h=150",
                }, thumb)
                corner(img, 10)
            else
                -- proporcoes: regua desenhada com Frames
                local function rb(w, h, x, y)
                    local f = mk("Frame", {
                        Size = UDim2.fromOffset(w, h), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x, y),
                        BackgroundColor3 = g.color, BorderSizePixel = 0, ZIndex = 54,
                    }, thumb)
                    corner(f, 2)
                end
                rb(3, 26, 22, 22) rb(16, 3, 22, 9) rb(16, 3, 22, 35)
                rb(9, 2, 28, 15) rb(12, 2, 28, 22) rb(9, 2, 28, 29)
            end
        else
            local bar = mk("Frame", {
                Size = UDim2.new(0, 4, 1, -20), Position = UDim2.fromOffset(10, 10), BackgroundColor3 = g.color, BorderSizePixel = 0, ZIndex = 53,
            }, row)
            corner(bar, 2)
        end
        local tw_ = -(textX + (isAnim and 112 or 72))

        local slotLbl = label(labelText, row, UDim2.new(1, tw_, 0, 16), UDim2.fromOffset(textX, 8 + yOff), 11, g.color)
        slotLbl.Font = Enum.Font.GothamBold
        slotLbl.ZIndex = 53
        slotLbl.TextWrapped = false
        slotLbl.TextTruncate = Enum.TextTruncate.AtEnd

        local nameLbl = label(nameText, row, UDim2.new(1, tw_, 0, 20), UDim2.fromOffset(textX, 25 + yOff), 14, C.text)
        nameLbl.ZIndex = 53
        nameLbl.TextWrapped = false
        nameLbl.TextTruncate = Enum.TextTruncate.AtEnd

        local track = mk("Frame", {
            Size = UDim2.fromOffset(46, 24), Position = UDim2.new(1, -58, 0.5, -12), BackgroundColor3 = C.btn, BorderSizePixel = 0, ZIndex = 53,
        }, row)
        corner(track, 12)
        local knob = mk("Frame", {
            Size = UDim2.fromOffset(18, 18), Position = UDim2.fromOffset(3, 3), BackgroundColor3 = C.text, BorderSizePixel = 0, ZIndex = 54,
        }, track)
        corner(knob, 9)

        local r = {
            kind = kind, slot = slot, id = id, scale = scale, colors = colors, group = g.key, label = labelText, nameText = nameText,
            row = row, track = track, knob = knob, stroke = stroke, slotLbl = slotLbl, hover = false,
        }
        P.rows[#P.rows + 1] = r
        if isAnim then
            local pb = mk("TextButton", {
                Text = "", Size = UDim2.fromOffset(32, 32), Position = UDim2.new(1, -100, 0.5, -16), BackgroundColor3 = C.btn,
                AutoButtonColor = false, ZIndex = 54,
            }, row)
            corner(pb, 16)
            icon("play", pb, 16, C.text)
            r.playBtn = pb
            pb.MouseButton1Click:Connect(function() P.pv.play(r) end)
        end
        if kind == "scale" then P.sel[slot] = XT.sameScale(state.scale, scale) or nil
        elseif kind == "colors" then P.sel[slot] = XT.sameColors(state.colors, colors) or nil
        else P.sel[slot] = (state.prop[slot] == id) or nil end

        row.MouseEnter:Connect(function() r.hover = true P.paint(r) end)
        row.MouseLeave:Connect(function() r.hover = false P.paint(r) end)
        row.MouseButton1Click:Connect(function()
            P.sel[slot] = (not P.sel[slot]) or nil
            P.refreshAll()   -- repinta todas: duas linhas podem dividir o mesmo slot
        end)
    end

    -- "carregando": cartoes que pulsam (repeticao finita, nao fica rodando para sempre)
    P.showSkeleton = function()
        for i = 1, 5 do
            local f = mk("Frame", { Size = UDim2.new(1, 0, 0, 52), BackgroundColor3 = C.card, ZIndex = 52, LayoutOrder = i }, P.list)
            corner(f, 11)
            local tr = TweenService:Create(f, TweenInfo.new(0.7 + i * 0.08, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 30, true), { BackgroundTransparency = 0.65 })
            tr:Play()
            P.skel[#P.skel + 1] = { f = f, tr = tr }
        end
    end
    P.clearSkeleton = function()
        for _, s in ipairs(P.skel) do
            pcall(function() s.tr:Cancel() end)
            s.f:Destroy()
        end
        P.skel = {}
    end

    P.showMessage = function(text, color, retry)
        P.clearSkeleton()
        P.order += 1
        local box = mk("Frame", {
            Size = UDim2.new(1, 0, 0, retry and 100 or 64), BackgroundColor3 = C.card, ZIndex = 52, LayoutOrder = P.order,
        }, P.list)
        corner(box, 11)
        local l = label(text, box, UDim2.new(1, -24, 0, 38), UDim2.fromOffset(12, 10), 13, color or C.dim)
        l.ZIndex = 53
        if retry then
            local b = button("Tentar de novo", box, UDim2.fromOffset(140, 32), UDim2.fromOffset(12, 56), C.accent, retry)
            b.ZIndex = 53
        end
    end

    ------------------------------------------------ PREVIEW DO BONECO (v5.28)
    -- Um card no topo do menu mostra um boneco fazendo a animacao escolhida (botao de play em cada linha de animacao).
    -- A animacao e lida como KeyframeSequence e aplicada na mao (Motor6D.Transform + juntas), porque o ViewportFrame
    -- nao tem fisica nem Animator confiavel. Roda em loop e so enquanto o menu esta aberto.
    local PV = { rigs = {}, clips = {}, token = 0, paused = false, t0 = 0, pauseAt = 0 }
    P.pv = PV
    PV.card = mk("Frame", {
        Name = "AnimPreview", Size = UDim2.new(1, -24, 0, 120), Position = UDim2.fromOffset(12, 90),
        BackgroundColor3 = C.bg, BorderSizePixel = 0, Visible = false, ZIndex = 51,
    }, modal)
    corner(PV.card, 12)
    mk("UIStroke", { Color = C.rim, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Transparency = 0.35 }, PV.card)
    PV.vp = mk("ViewportFrame", {
        Size = UDim2.fromOffset(108, 108), Position = UDim2.fromOffset(6, 6), BackgroundColor3 = C.card, BorderSizePixel = 0,
        Ambient = Color3.fromRGB(180, 180, 190), LightColor = Color3.fromRGB(255, 255, 255), ZIndex = 52,
    }, PV.card)
    corner(PV.vp, 10)
    PV.cam = mk("Camera", { FieldOfView = 30 }, PV.vp)
    PV.vp.CurrentCamera = PV.cam
    PV.info = mk("Frame", { Size = UDim2.new(1, -130, 1, -12), Position = UDim2.fromOffset(120, 6), BackgroundTransparency = 1, ZIndex = 52 }, PV.card)
    PV.tag = label("PRÉ-VISUALIZAÇÃO", PV.info, UDim2.new(1, 0, 0, 14), UDim2.fromOffset(0, 0), 10, C.accent)
    PV.tag.Font = Enum.Font.GothamBold PV.tag.ZIndex = 53 PV.tag.TextWrapped = false
    PV.name = label("", PV.info, UDim2.new(1, 0, 0, 22), UDim2.fromOffset(0, 16), 15, C.text)
    PV.name.Font = Enum.Font.GothamBold PV.name.ZIndex = 53 PV.name.TextWrapped = false PV.name.TextTruncate = Enum.TextTruncate.AtEnd
    PV.status = label("", PV.info, UDim2.new(1, -40, 0, 14), UDim2.fromOffset(0, 40), 12, C.dim)
    PV.status.ZIndex = 53 PV.status.TextWrapped = false PV.status.TextTruncate = Enum.TextTruncate.AtEnd
    PV.pauseBtn = button("", PV.info, UDim2.fromOffset(34, 28), UDim2.new(1, -34, 1, -28), C.btn)
    PV.pauseBtn.ZIndex = 53
    PV.icPause = icon("pause", PV.pauseBtn, 16, C.text)
    PV.icPlay = icon("play", PV.pauseBtn, 16, C.text)
    PV.icPlay.Visible = false

    PV.setPaused = function(on)
        if on == PV.paused then return end
        PV.paused = on
        if on then PV.pauseAt = os.clock() else PV.t0 += os.clock() - PV.pauseAt end
        PV.icPause.Visible, PV.icPlay.Visible = not on, on
        PV.status.Text = on and "Pausado" or "Tocando em loop"
    end
    PV.pauseBtn.MouseButton1Click:Connect(function()
        if PV.clip then PV.setPaused(not PV.paused) end
    end)

    -- tamanho do card conforme a altura do menu; a lista de componentes fica logo abaixo
    P.layoutList = function(withPV)
        local H = modal.Size.Y.Offset
        if withPV then
            local ph = math.clamp(math.floor((H - 226) * 0.42), 84, 132)
            PV.card.Size = UDim2.new(1, -24, 0, ph)
            PV.card.Visible = true
            PV.vp.Size = UDim2.fromOffset(ph - 12, ph - 12)
            PV.info.Position = UDim2.fromOffset(ph + 2, 6)
            PV.info.Size = UDim2.new(1, -(ph + 12), 1, -12)
            P.list.Position = UDim2.fromOffset(12, 90 + ph + 8)
            P.list.Size = UDim2.new(1, -24, 1, -(90 + ph + 8 + 136))
        else
            PV.card.Visible = false
            P.list.Position = UDim2.fromOffset(12, 90)
            P.list.Size = UDim2.new(1, -24, 1, -(90 + 136))
        end
    end

    -- monta (uma vez por tipo de rig) o boneco do preview; roda numa task (pode esperar a rede)
    PV.getRig = function(kind)
        local cached = PV.rigs[kind]
        if cached and cached.model then return cached end
        local rigType = (kind == "R6") and Enum.HumanoidRigType.R6 or Enum.HumanoidRigType.R15
        local m, via = nil, "descricao"
        -- v5.29: prefere um CLONE do seu personagem (mesmo metodo do "Meu avatar", que aparece certo) quando o tipo de rig
        -- (R6/R15) bate com o da animacao. Se nao bater ou nao der para clonar, cai no modelo da HumanoidDescription.
        do
            local hum, ch = getHum()
            if hum and ch and hum.RigType == rigType then
                pcall(function() ch.Archivable = true end)
                local okc, cl = pcall(function() return ch:Clone() end)
                if okc and cl then m, via = cl, "clone" end
            end
        end
        if not m then
            if PV.desc == nil then
                local ok, d = pcall(function() return Players:GetHumanoidDescriptionFromUserId(LP.UserId) end)
                PV.desc = (ok and d) or false
            end
            local ok
            ok, m = pcall(function() return Players:CreateHumanoidModelFromDescription(PV.desc or Instance.new("HumanoidDescription"), rigType) end)
            if not ok or not m then
                ok, m = pcall(function() return Players:CreateHumanoidModelFromDescription(Instance.new("HumanoidDescription"), rigType) end)
            end
            if not ok or not m then return nil end
        end
        for _, d in ipairs(m:GetDescendants()) do
            if d:IsA("BaseScript") then d:Destroy()
            elseif d:IsA("BasePart") then d.Anchored = true end
        end
        local root = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChildWhichIsA("BasePart", true)
        if not root then m:Destroy() return nil end
        local joints, motors = {}, {}
        for _, d in ipairs(m:GetDescendants()) do
            if d:IsA("JointInstance") and d.Part0 and d.Part1 then
                joints[#joints + 1] = d
                if d:IsA("Motor6D") then motors[d.Part1.Name] = d end
            end
        end
        -- ordem de posicionamento: da raiz para as pontas (acessorios entram por Weld)
        local placed, order = { [root] = true }, {}
        local changed, guard = true, 0
        while changed and guard < 80 do
            changed, guard = false, guard + 1
            for _, j in ipairs(joints) do
                if placed[j.Part0] and not placed[j.Part1] then
                    order[#order + 1] = { j = j, a = j.Part0, b = j.Part1, fwd = true }
                    placed[j.Part1] = true changed = true
                elseif placed[j.Part1] and not placed[j.Part0] then
                    order[#order + 1] = { j = j, a = j.Part1, b = j.Part0, fwd = false }
                    placed[j.Part0] = true changed = true
                end
            end
        end
        local rig = { model = m, root = root, motors = motors }
        rig.pose = function(tf)   -- tf: nome do osso -> CFrame (nil = pose de descanso)
            for name, mot in pairs(motors) do mot.Transform = (tf and tf[name]) or CFrame.new() end
            for _, o in ipairs(order) do
                local j = o.j
                local t = j:IsA("Motor6D") and j.Transform or CFrame.new()
                if o.fwd then o.b.CFrame = o.a.CFrame * j.C0 * t * j.C1:Inverse()
                else o.b.CFrame = o.a.CFrame * j.C1 * t:Inverse() * j.C0:Inverse() end
            end
        end
        root.CFrame = CFrame.new(0, 3, 0)
        rig.pose(nil)
        -- v5.29: enquadra so o que e visivel (sem o HumanoidRootPart e sem peca solta longe), como o "Meu avatar"
        local mn, mx
        for _, d in ipairs(m:GetDescendants()) do
            if d:IsA("BasePart") and d ~= root and d.Transparency < 0.95 and (d.Position - root.Position).Magnitude < 12 then
                local h = d.Size / 2
                local lo, hi = d.Position - h, d.Position + h
                mn = mn and Vector3.new(math.min(mn.X, lo.X), math.min(mn.Y, lo.Y), math.min(mn.Z, lo.Z)) or lo
                mx = mx and Vector3.new(math.max(mx.X, hi.X), math.max(mx.Y, hi.Y), math.max(mx.Z, hi.Z)) or hi
            end
        end
        if mn and mx and (mx - mn).Y > 0.5 then
            rig.center, rig.size = (mn + mx) / 2, mx - mn
        else
            local cf, size = m:GetBoundingBox()
            rig.center, rig.size = cf.Position, size
        end
        print(("[CAT animprev] rig %s via %s: %d pecas, tamanho %.1f x %.1f x %.1f"):format(
            kind, via, #m:GetDescendants(), rig.size.X, rig.size.Y, rig.size.Z))
        PV.rigs[kind] = rig
        return rig
    end

    -- le a animacao (KeyframeSequence): leitor novo e, se nao der, o antigo (converte CurveAnimation)
    PV.fetchSeq = function(animId)
        if PV.clips[animId] then return PV.clips[animId] end
        local function try(old)
            local done, ok, res = false, false, nil
            task.spawn(function()
                ok, res = pcall(function()
                    if old then return game:GetService("KeyframeSequenceProvider"):GetKeyframeSequenceAsync(animId) end
                    return game:GetService("AnimationClipProvider"):GetAnimationClipAsync(animId)
                end)
                done = true
            end)
            local t0 = os.clock()
            while not done and os.clock() - t0 < 6 do task.wait() end
            if done and ok and typeof(res) == "Instance" and res:IsA("KeyframeSequence") then return res end
        end
        local seq = try(false) or try(true)
        if seq then PV.clips[animId] = seq end
        return seq
    end

    PV.compile = function(seq)
        local tracks, len, r6, r15 = {}, 0, false, false
        for _, kf in ipairs(seq:GetKeyframes()) do
            if kf.Time > len then len = kf.Time end
            for _, ps in ipairs(kf:GetDescendants()) do
                if ps:IsA("Pose") then
                    if XT.R15_POSE[ps.Name] then r15 = true elseif XT.R6_POSE[ps.Name] then r6 = true end
                    if ps.Weight > 0 then
                        local l = tracks[ps.Name]
                        if not l then l = {} tracks[ps.Name] = l end
                        l[#l + 1] = { t = kf.Time, cf = ps.CFrame, es = ps.EasingStyle, ed = ps.EasingDirection }
                    end
                end
            end
        end
        for _, l in pairs(tracks) do table.sort(l, function(a, b) return a.t < b.t end) end
        return { tracks = tracks, len = math.max(len, 0.05), kind = (r6 and not r15) and "R6" or "R15" }
    end

    local function ease(a, es, ed)
        if es == Enum.PoseEasingStyle.Constant then return 0 end
        local style
        if es == Enum.PoseEasingStyle.Elastic then style = Enum.EasingStyle.Elastic
        elseif es == Enum.PoseEasingStyle.Bounce then style = Enum.EasingStyle.Bounce
        elseif es == Enum.PoseEasingStyle.Cubic or es == Enum.PoseEasingStyle.CubicV2 then style = Enum.EasingStyle.Quad end
        if not style then return a end
        local dir = Enum.EasingDirection.InOut
        if ed == Enum.PoseEasingDirection.In then dir = Enum.EasingDirection.In
        elseif ed == Enum.PoseEasingDirection.Out then dir = Enum.EasingDirection.Out end
        return TweenService:GetValue(a, style, dir)
    end
    PV.sample = function(clip, t)
        local out = {}
        for name, l in pairs(clip.tracks) do
            local n = #l
            if n == 1 or t <= l[1].t then out[name] = l[1].cf
            elseif t >= l[n].t then out[name] = l[n].cf
            else
                for i = 1, n - 1 do
                    if t <= l[i + 1].t then
                        local a, b = l[i], l[i + 1]
                        local span = b.t - a.t
                        local k = span > 0 and (t - a.t) / span or 1
                        out[name] = a.cf:Lerp(b.cf, ease(k, b.es, b.ed))
                        break
                    end
                end
            end
        end
        return out
    end

    PV.aim = function(rig)
        local t = 2 * math.tan(math.rad(PV.cam.FieldOfView / 2))
        local a2 = PV.vp.AbsoluteSize
        local aspect = (a2.Y > 1) and math.max(a2.X / a2.Y, 0.2) or 1
        local dist = math.max(rig.size.Y * 1.2 / t, rig.size.X * 1.9 / (t * aspect)) + rig.size.Z * 0.5
        local yaw = math.rad(22)
        local pos = rig.center + Vector3.new(math.sin(yaw) * dist, rig.size.Y * 0.05, -math.cos(yaw) * dist)
        PV.cam.CFrame = CFrame.lookAt(pos, rig.center)
        pcall(function() PV.vp.LightDirection = (rig.center - pos).Unit + Vector3.new(0.3, -0.4, 0) end)
    end

    PV.paint = function()
        for _, r in ipairs(P.rows) do
            if r.playBtn then
                local on = (r == PV.cur)
                tw(r.playBtn, 0.15, { BackgroundColor3 = on and C.accent or C.btn })
            end
        end
    end

    PV.stop = function()
        PV.token += 1
        if PV.conn then PV.conn:Disconnect() PV.conn = nil end
        PV.clip, PV.cur = nil, nil
        -- v5.29: o boneco do preview e clone do seu avatar: descarta ao fechar/trocar de item para o proximo refletir o que voce veste agora
        for k, r in pairs(PV.rigs) do
            if r.model then r.model:Destroy() end
            PV.rigs[k] = nil
        end
        PV.shown, PV.rig = nil, nil
    end

    PV.play = function(r)
        PV.token += 1
        local my = PV.token
        PV.cur = r
        PV.clip = nil
        PV.paused = false
        PV.icPause.Visible, PV.icPlay.Visible = true, false
        PV.name.Text = r.label .. "  ·  " .. tostring(r.nameText or "")
        PV.status.Text = "Carregando animação..."
        PV.paint()
        task.spawn(function()
            loadAsset(r.id)
            if my ~= PV.token then return end
            local seq = PV.fetchSeq(resolveAnimId(r.id))
            if my ~= PV.token then return end
            if not seq then PV.status.Text = "Não consegui ler esta animação" return end
            local okc, clip = pcall(PV.compile, seq)
            if not okc or not clip then PV.status.Text = "Formato de animação não suportado" return end
            PV.status.Text = "Montando o boneco..."
            local rig = PV.getRig(clip.kind)
            if my ~= PV.token then return end
            if not rig then PV.status.Text = "Não consegui montar o boneco" return end
            if PV.shown and PV.shown ~= rig then PV.shown.model.Parent = nil end
            rig.model.Parent = PV.vp
            PV.shown = rig
            PV.aim(rig)
            PV.rig, PV.clip, PV.t0 = rig, clip, os.clock()
            PV.status.Text = "Tocando em loop"
            if not PV.conn then
                PV.conn = track(RunService.RenderStepped:Connect(function()
                    local rg, cl = PV.rig, PV.clip
                    if not rg or not cl or PV.paused or not modal.Visible then return end
                    rg.pose(PV.sample(cl, (os.clock() - PV.t0) % cl.len))
                end))
            end
        end)
    end
    PV.vp:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() if PV.shown then PV.aim(PV.shown) end end)

    ------------------------------------------------ abrir
    openPack = function(it)   -- 2o argumento antigo ("body"/"anim") e ignorado: o modal e o mesmo para tudo
        showModal()
        local my = modalToken
        P.stoken += 1
        P.title.Text = tostring(it.name or "Bundle")
        P.priceTxt, P.buyOk = nil, false
        P.buyId = (type(it.id) == "number") and it.id or nil
        P.buyName = tostring(it.name or "")
        P.setSub("Carregando componentes...")
        P.layoutFoot(false)
        P.thumb.Image = it.id and ("rbxthumb://type=BundleThumbnail&id=" .. tostring(it.id) .. "&w=150&h=150") or ""
        P.clearSkeleton()
        for _, c in ipairs(P.list:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
        P.sel, P.rows, P.hdrs, P.order = {}, {}, {}, 0
        P.pv.stop()          -- v5.28: para o boneco do item anterior
        P.layoutList(false)
        P.showSkeleton()
        P.refreshAll()

        -- preco: o card do catalogo ja traz (ptxt/pkind/pbuy); vindo dos favoritos nao traz, entao busca aqui
        if it.ptxt then
            P.applyPrice(it.ptxt, it.pkind, it.pbuy)
        elseif P.buyId then
            local bid = P.buyId
            task.spawn(function()
                local _, bi = details({ bid }, Enum.AvatarItemType.Bundle)
                if my ~= modalToken then return end
                local txt, kind, buy = XT.priceText(bi[bid])
                if txt then P.applyPrice(txt, kind, buy) end
            end)
        end

        task.spawn(function()
            local items = bundleItems(it.id)
            if my ~= modalToken then return end  -- modal fechado ou reaberto com outro item enquanto carregava
            if not items or #items == 0 then
                P.setSub("Falha ao carregar")
                P.showMessage("Não consegui ler este pack. Verifique a conexão e tente de novo.", C.bad, function() openPack(it) end)
                P.status.Text = "Nenhum componente carregado"
                return
            end
            local sc, outfitMood, outfitNote = XT.bundleOutfit(it.id)
            if my ~= modalToken then return end
            P.clearSkeleton()

            -- classifica; dois itens no mesmo slot do corpo: vale o ultimo (cabeca: prefere a dinamica, tipo 79)
            local entries, seen, others = {}, {}, {}
            for _, c in ipairs(items) do
                local group, slot, lbl = nil, nil, nil
                if c.typeId ~= 18 then group, slot, lbl = P.classify(c.typeId) end   -- v3.1: Face classic nao existe mais
                if c.typeId == 18 then
                elseif group then
                    local prev = seen[slot]
                    if prev and group ~= "anim" then
                        if not (slot == "Head" and c.typeId ~= 79) then
                            entries[prev] = { group = group, slot = slot, label = lbl, c = c }
                        end
                    else
                        entries[#entries + 1] = { group = group, slot = slot, label = lbl, c = c }
                        seen[slot] = #entries
                    end
                else
                    others[#others + 1] = c
                end
            end
            if outfitMood and not seen.MoodAnimation then
                entries[#entries + 1] = { group = "face", slot = "MoodAnimation", label = "Animação facial",
                    c = { id = outfitMood, name = "(do outfit da bundle)" } }
            end
            local gi = {}
            for i, g in ipairs(P.GROUPS) do gi[g.key] = i end
            table.sort(entries, function(x, y)
                if x.group ~= y.group then return gi[x.group] < gi[y.group] end
                if x.label ~= y.label then return x.label < y.label end
                return x.c.id < y.c.id
            end)

            local shown, bodyShown, hasAnim, hasBody = 0, false, false, false
            local packHasAnim = false
            for _, e in ipairs(entries) do if e.group == "anim" then packHasAnim = true break end end
            for _, g in ipairs(P.GROUPS) do
                local has = {}
                for _, e in ipairs(entries) do if e.group == g.key then has[#has + 1] = e end end
                local withScale = (g.key == "body" and sc ~= nil and not packHasAnim)   -- v5.30: pack de animacao nao mostra Proporcoes
                if #has > 0 or withScale then
                    P.addHeader(g)
                    for _, e in ipairs(has) do
                        P.addRow(g, e.label, tostring(e.c.name or ("ID " .. tostring(e.c.id))), e.slot, "asset", e.c.id)
                        shown += 1
                    end
                    if withScale then
                        P.addRow(g, "Proporções", XT.scaleText(sc), "Scale", "scale", nil, sc)
                        shown += 1
                    end
                    if g.key == "anim" then hasAnim = true else hasBody = true end
                end
                if g.key == "body" or g.key == "head" then bodyShown = bodyShown or #has > 0 end
            end
            if not sc and bodyShown then P.addNote("Proporções: " .. tostring(outfitNote)) end
            if #others > 0 then
                P.addNote("OUTROS (não aplicados aqui)", C.dim, true)
                for i, c in ipairs(others) do
                    if i > 8 then P.addNote("... +" .. (#others - 8) .. " itens") break end
                    P.addNote(tostring(c.name) .. " (tipo " .. tostring(c.typeId) .. ")")
                end
            end
            if items.failed and items.failed > 0 then P.addNote(items.failed .. " item(ns) não puderam ser lidos", C.bad) end
            if shown == 0 and #others == 0 then P.showMessage("Nenhum componente reconhecido neste item.", C.dim) end

            local kindTxt = (hasAnim and not hasBody) and "Pack de animação" or (hasBody and "Bundle de avatar" or "Bundle")
            P.setSub(kindTxt .. " · " .. shown .. (shown == 1 and " componente" or " componentes"))
            P.refreshAll()
        end)
    end

    ------------------------------------------------ botoes do rodape
    P.equipAll = function()
        if #P.rows == 0 then P.flash("Aguarde os componentes carregarem.", C.dim) return end
        for _, r in ipairs(P.rows) do P.sel[r.slot] = true end
        P.applyRows()
        P.refreshAll()
        P.flash("Tudo equipado.", C.good)
        notify("Bundle inteira equipada.")
    end

    P.applySel = function()
        if #P.rows == 0 then P.flash("Aguarde os componentes carregarem.", C.dim) return end
        P.applyRows()
        P.refreshAll()
        P.flash("Seleção aplicada.", C.good)
        notify("Seleção aplicada.")
    end

    P.removeSel = function()
        if #P.rows == 0 then P.flash("Aguarde os componentes carregarem.", C.dim) return end
        state.scale = state.scale or {}
        local removed = 0
        for _, r in ipairs(P.rows) do
            if P.sel[r.slot] then
                if r.kind == "scale" then
                    if XT.sameScale(state.scale, r.scale) then state.scale = {} end
                elseif r.kind == "colors" then
                    if XT.sameColors(state.colors, r.colors) then state.colors = {} end
                elseif state.prop[r.slot] == r.id then
                    state.prop[r.slot] = nil
                end
                removed += 1
            end
            P.sel[r.slot] = nil
        end
        scheduleApply()
        P.refreshAll()
        P.flash(removed > 0 and "Marcadas removidas." or "Nada estava marcado.", removed > 0 and C.text or C.dim)
    end

    ------------------------------------------------ COMPRAR (v4.1)
    -- o botao so aparece quando o preco diz que o bundle e comprável (mesma regra da etiqueta dos cards: XT.priceText)
    P.setSub = function(text)
        if text then P.subBase = text end
        P.sub.Text = (P.subBase or "") .. (P.priceTxt and ("  ·  " .. P.priceTxt) or "")
    end

    P.layoutFoot = function(showBuy)
        P.buyBtn.Visible = showBuy
        if showBuy then
            P.mainBtn.Size = UDim2.new(0.62, -20, 0, 40)
            P.mainBtn.Position = UDim2.new(0.38, 4, 0, 32)
        else
            P.mainBtn.Size = UDim2.new(1, -32, 0, 40)
            P.mainBtn.Position = UDim2.fromOffset(16, 32)
        end
    end

    P.applyPrice = function(txt, kind, buy)
        P.priceTxt = txt
        P.buyOk = (buy == true) and P.buyId ~= nil
        if txt then P.buyBtn.Text = ((kind == "free") and "Obter\n" or "Comprar\n") .. txt end
        P.layoutFoot(P.buyOk)
        P.setSub()
    end

    -- abre o prompt OFICIAL do Roblox (XT.buyItem); quem confirma e voce
    P.buy = function()
        if not (P.buyOk and P.buyId) then return end
        P.flash("Abrindo a compra no Roblox...", P.GOLD)
        if XT.buyItem then XT.buyItem({ id = P.buyId, name = P.buyName, bundle = true }) end
    end

    P.mainBtn = button("Equipar tudo", P.foot, UDim2.new(1, -32, 0, 40), UDim2.fromOffset(16, 32), C.accent, P.equipAll)
    P.mainBtn.TextSize = 15
    P.mainBtn.ZIndex = 52
    P.buyBtn = button("Comprar", P.foot, UDim2.new(0.38, -20, 0, 40), UDim2.fromOffset(16, 32), P.GOLD, P.buy)
    P.buyBtn.TextSize = 12
    P.buyBtn.TextColor3 = Color3.fromRGB(35, 26, 0)
    P.buyBtn.ZIndex = 52
    P.buyBtn.Visible = false
    local applyBtn = button("Aplicar seleção", P.foot, UDim2.new(0.5, -20, 0, 34), UDim2.fromOffset(16, 80), C.good, P.applySel)
    applyBtn.ZIndex = 52
    local removeBtn = button("Remover marcadas", P.foot, UDim2.new(0.5, -20, 0, 34), UDim2.new(0.5, 4, 0, 80), C.bad, P.removeSel)
    removeBtn.ZIndex = 52

    -- resultado da compra no rodape (best effort: no cliente esse evento nem sempre dispara)
    pcall(function()
        track(MPS.PromptBundlePurchaseFinished:Connect(function(plr, id, bought)
            if plr == LP and id == P.buyId and modal.Visible then
                P.flash(bought and "Compra concluída." or "Compra cancelada.", bought and C.good or C.dim)
            end
        end))
    end)
end

---------------------------------------------------------------- PRESETS
local presetFrame = mk("Frame", {
    Size = UDim2.new(1, -16, 1, -(SB_H + 10)),
    Position = UDim2.fromOffset(8, 8),
    BackgroundTransparency = 1, Visible = false,
}, main)
local presetList = mk("ScrollingFrame", {
    Size = UDim2.new(1, 0, 1, -(SB_H + 46)),
    Position = UDim2.fromOffset(0, SB_H + 44),
    BackgroundTransparency = 1, BorderSizePixel = 0,
    CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollBarThickness = 4,
}, presetFrame)
mk("UIListLayout", { Padding = UDim.new(0, 6) }, presetList)
local nameBox = mk("TextBox", {
    PlaceholderText = "Nome da skin", Text = "",
    Size = UDim2.new(1, -(SB_H + 8), 0, SB_H),
    BackgroundColor3 = C.card, TextColor3 = C.text,
    PlaceholderColor3 = C.dim, Font = Enum.Font.Gotham, TextSize = 13, ClearTextOnFocus = false,
}, presetFrame)
corner(nameBox, 8)
mk("UIStroke", { Color = C.rim, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, nameBox)
local saveBtn = mk("TextButton", {
    Text = "", Size = UDim2.fromOffset(SB_H, SB_H),
    Position = UDim2.new(1, -SB_H, 0, 0),
    BackgroundColor3 = C.good, AutoButtonColor = false,
}, presetFrame)
corner(saveBtn, 8) lip(saveBtn, 4)
icon("save", saveBtn, 18, C.text)
do
    local sc = mk("UIScale", { Name = "Press", Scale = 1 }, saveBtn)
    saveBtn.MouseEnter:Connect(function() tw(sc, 0.13, { Scale = 1.06 }) end)
    saveBtn.MouseLeave:Connect(function() tw(sc, 0.13, { Scale = 1 }) end)
    saveBtn.MouseButton1Down:Connect(function() tw(sc, 0.07, { Scale = 0.93 }) end)
    saveBtn.MouseButton1Up:Connect(function() tw(sc, 0.22, { Scale = 1.03 }, Enum.EasingStyle.Back) end)
end

---------------------------------------------------------------- EXPORTAR / IMPORTAR SKIN (texto)
-- Codigo = "CATv1:" + base64(JSON {version=1, state=...}). Exportar usa a skin equipada AGORA (para exportar um preset salvo,
-- toque em "Usar" nele primeiro). Importar valida tudo (ids inteiros positivos, chaves conhecidas, cores 0-1, escala dentro
-- dos limites, no maximo 300 ids) antes de tocar no estado. Emotes nao sao importados. Sem locals de topo: tudo em XT.
XT.B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
XT.b64enc = function(s)
    local out, B = {}, XT.B64
    for i = 1, #s, 3 do
        local a, b, c = s:byte(i, i + 2)
        local n = a * 65536 + (b or 0) * 256 + (c or 0)
        local i1, i2, i3, i4 = math.floor(n / 262144) % 64, math.floor(n / 4096) % 64, math.floor(n / 64) % 64, n % 64
        out[#out + 1] = B:sub(i1 + 1, i1 + 1) .. B:sub(i2 + 1, i2 + 1)
            .. (b and B:sub(i3 + 1, i3 + 1) or "=") .. (c and B:sub(i4 + 1, i4 + 1) or "=")
    end
    return table.concat(out)
end
XT.b64dec = function(s)
    s = s:gsub("[^%w%+/=]", "")
    if #s == 0 or #s % 4 ~= 0 then return nil end
    local rev, out = {}, {}
    for i = 1, 64 do rev[XT.B64:byte(i)] = i - 1 end
    for i = 1, #s, 4 do
        local a, b, c, d = s:byte(i, i + 3)
        local va, vb = rev[a], rev[b]
        local vc = (c == 61) and 0 or rev[c]
        local vd = (d == 61) and 0 or rev[d]
        if va == nil or vb == nil or vc == nil or vd == nil then return nil end
        local n = va * 262144 + vb * 4096 + vc * 64 + vd
        local x = string.char(math.floor(n / 65536) % 256)
        if c ~= 61 then x = x .. string.char(math.floor(n / 256) % 256) end
        if d ~= 61 then x = x .. string.char(n % 256) end
        out[#out + 1] = x
    end
    return table.concat(out)
end

XT.makeCode = function()
    local has = next(state.prop) ~= nil or next(state.colors) ~= nil or next(state.scale or {}) ~= nil
    for _, l in pairs(state.acc) do if #l > 0 then has = true end end
    if not has then return nil, "Nada equipado para exportar." end
    local ok, json = pcall(function() return HttpService:JSONEncode({ version = 1, state = deepcopy(state) }) end)
    if not ok then return nil, "Falha ao gerar o código: " .. tostring(json) end
    return "CATv1:" .. XT.b64enc(json)
end

-- retorna estado novo (ja normalizado) ou nil, motivo
XT.parseCode = function(text)
    text = tostring(text or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if #text > 200000 then return nil, "Código grande demais." end
    local body = text:match("^CATv1:(.+)$")
    if not body then return nil, "Formato inválido (o código começa com CATv1:)." end
    local raw = XT.b64dec(body)
    if not raw then return nil, "Código corrompido (base64 inválido)." end
    local ok, data = pcall(function() return HttpService:JSONDecode(raw) end)
    if not ok or type(data) ~= "table" or type(data.state) ~= "table" then return nil, "Conteúdo do código inválido." end
    local src, st, total = data.state, emptyState(), 0
    local function okId(v) return type(v) == "number" and v == math.floor(v) and v > 0 and v < 9007199254740992 end
    if type(src.acc) == "table" then
        for t, list in pairs(src.acc) do
            if type(t) == "string" and #t <= 32 and type(list) == "table" then
                local l = {}
                for _, id in ipairs(list) do
                    if okId(id) and total < 300 then l[#l + 1] = id total += 1 end
                end
                if #l > 0 then st.acc[t] = l end
            end
        end
    end
    local allowed = { MoodAnimation = true }
    for _, k in ipairs(DESC_PROPS) do allowed[k] = true end
    if type(src.prop) == "table" then
        for k, v in pairs(src.prop) do
            if allowed[k] and okId(v) and total < 300 then st.prop[k] = v total += 1 end
        end
    end
    if type(src.colors) == "table" then
        for _, k in ipairs(COLOR_KEYS) do
            local c = src.colors[k]
            if type(c) == "table" and type(c[1]) == "number" and type(c[2]) == "number" and type(c[3]) == "number"
                and c[1] >= 0 and c[1] <= 1 and c[2] >= 0 and c[2] <= 1 and c[3] >= 0 and c[3] <= 1 then
                st.colors[k] = { c[1], c[2], c[3] }
            end
        end
    end
    if type(src.scale) == "table" then
        for k, v in pairs(src.scale) do
            if XT.SCALE_VALUE[k] and XT.scaleOk(k, v) then st.scale[k] = v end
        end
    end
    st.accEdit = XT.cleanAccEdit(src.accEdit)
    local has = next(st.prop) ~= nil or next(st.colors) ~= nil or next(st.scale) ~= nil
    for _ in pairs(st.acc) do has = true end
    if not has then return nil, "O código não tem nenhum item válido." end
    return st
end

-- painel com caixa de texto (cobre a lista de PRESETS/ITENS) + botoes Exportar/Importar na barra
XT.buildCodes = function(bar, tabH)
    local panel = mk("Frame", {
        Size = UDim2.new(1, 0, 1, -(SB_H + 46)), Position = UDim2.fromOffset(0, SB_H + 44),
        BackgroundColor3 = C.card, Visible = false, ZIndex = 5,
    }, presetFrame)
    corner(panel, 12)
    local title = label("", panel, UDim2.new(1, -20, 0, 22), UDim2.fromOffset(10, 6), 15, C.accent)
    title.Font = Enum.Font.GothamBold
    local box = mk("TextBox", {
        Text = "", PlaceholderText = "", Size = UDim2.new(1, -20, 1, -102), Position = UDim2.fromOffset(10, 32),
        BackgroundColor3 = C.bg, TextColor3 = C.text, PlaceholderColor3 = C.dim, Font = Enum.Font.Code, TextSize = 12,
        MultiLine = true, TextWrapped = true, ClearTextOnFocus = false, BorderSizePixel = 0,
        TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
    }, panel)
    corner(box, 8)
    mk("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6) }, box)
    local msg = label("", panel, UDim2.new(1, -20, 0, 20), UDim2.new(0, 10, 1, -66), 12, C.dim)
    local primary = button("", panel, UDim2.fromOffset(120, 34), UDim2.new(0, 10, 1, -40), C.good)
    local closeB = button("Fechar", panel, UDim2.fromOffset(90, 34), UDim2.new(0, 138, 1, -40), C.btn)
    local mode = nil

    local function say(t, col) msg.Text = t msg.TextColor3 = col or C.dim end
    local function close() panel.Visible = false mode = nil end
    local function clip(text)
        local f = (type(setclipboard) == "function" and setclipboard) or (type(toclipboard) == "function" and toclipboard) or nil
        if not f then return false end
        return (pcall(f, text))
    end
    local function open(m)
        mode = m
        panel.Visible = true
        if m == "export" then
            title.Text = "Exportar skin (código em texto)"
            primary.Text = "Copiar"
            local code, err = XT.makeCode()
            if not code then box.Text = "" say(err, C.bad) return end
            box.Text = code
            if clip(code) then say("Copiado para a área de transferência.", C.good)
            else say("Este executor não tem setclipboard: selecione o texto e copie.", C.dim) end
        else
            title.Text = "Importar skin (cole o código)"
            primary.Text = "Aplicar"
            box.Text = ""
            box.PlaceholderText = "CATv1:..."
            say("")
        end
    end
    primary.MouseButton1Click:Connect(function()
        if mode == "export" then
            if box.Text ~= "" and clip(box.Text) then say("Copiado para a área de transferência.", C.good)
            else say("Sem clipboard neste executor (ou nada para copiar): selecione o texto e copie.", C.dim) end
        elseif mode == "import" then
            local st, err = XT.parseCode(box.Text)
            if not st then say(err, C.bad) return end
            state = st
            active = true
            equippedPreset = nil
            XT.items.rows = {}
            refreshSelection()
            if XT.refreshBuild then XT.refreshBuild() end
            scheduleApply()
            if XT.refreshPresets then XT.refreshPresets() end
            close()
            if XT.items.refresh then XT.items.refresh() end
        end
    end)
    closeB.MouseButton1Click:Connect(close)
    button("Exportar", bar, UDim2.fromOffset(84, tabH), nil, C.btn, function() open("export") end)
    button("Importar", bar, UDim2.fromOffset(84, tabH), nil, C.btn, function() open("import") end)
    XT.codes = { open = open, close = close }
end

---------------------------------------------------------------- ITENS (sub-aba de PRESETS)
-- Lista tudo que a skin tem agora (acessorios, roupas, partes do corpo, animacoes). "Remover" tira o item da skin
-- na hora mas ele continua na lista (opaco) com "Restaurar". "Excluir" (2 toques) tira da lista de vez.
-- Tudo dentro de uma funcao (limite de 200 locals do arquivo).
XT.buildItems = function()
    local I = XT.items
    local TAB_H = 30
    local PROP_LABEL = { Shirt = "Camisa", Pants = "Calça", GraphicTShirt = "Camiseta gráfica", MoodAnimation = "Animação facial" }
    local lblsById = {}
    local priceById, buyRefs, pricing = {}, {}, {}   -- v5.3: preco/compravel por id de asset, botoes Comprar vivos, ids em consulta

    local bar = mk("Frame", { Size = UDim2.new(1, 0, 0, TAB_H), Position = UDim2.fromOffset(0, SB_H + 8), BackgroundTransparency = 1 }, presetFrame)
    mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6) }, bar)
    local bSkins = button("SKINS", bar, UDim2.fromOffset(84, TAB_H), nil, C.accent)
    local bItems = button("ITENS", bar, UDim2.fromOffset(84, TAB_H), nil, C.btn)
    local bEdit  = button("EDIT",  bar, UDim2.fromOffset(84, TAB_H), nil, C.btn)
    XT.buildCodes(bar, TAB_H)

    local list = mk("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, -(SB_H + 46)), Position = UDim2.fromOffset(0, SB_H + 44),
        BackgroundTransparency = 1, BorderSizePixel = 0, CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 4, Visible = false,
    }, presetFrame)
    mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, list)

    local editList = mk("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, -(SB_H + 46)), Position = UDim2.fromOffset(0, SB_H + 44),
        BackgroundTransparency = 1, BorderSizePixel = 0, CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 4, Visible = false,
    }, presetFrame)
    mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, editList)
    I.editList = editList

    local function slotLabel(kind, slot)
        if kind == "acc" then return "Acessório · " .. tostring(slot) end
        if kind == "emote" then return "Emote" end
        return ANIM_LABEL[slot] and ("Animação · " .. ANIM_LABEL[slot])
            or BODY_LABEL[slot] and ("Corpo · " .. BODY_LABEL[slot])
            or PROP_LABEL[slot] or tostring(slot)
    end

    -- tudo que o estado tem agora, em ordem estavel
    local function collect()
        local out, types, slots = {}, {}, {}
        for t in pairs(state.acc) do types[#types + 1] = t end
        table.sort(types)
        for _, t in ipairs(types) do
            for _, id in ipairs(state.acc[t]) do
                if type(id) == "number" then out[#out + 1] = { key = "acc:" .. t .. ":" .. id, kind = "acc", slot = t, id = id } end
            end
        end
        for s, v in pairs(state.prop) do if type(v) == "number" then slots[#slots + 1] = s end end
        table.sort(slots)
        for _, s in ipairs(slots) do
            out[#out + 1] = { key = "prop:" .. s .. ":" .. state.prop[s], kind = "prop", slot = s, id = state.prop[s] }
        end
        for _, e in ipairs(state.emotes) do
            if type(e) == "table" and type(e.id) == "number" then
                out[#out + 1] = { key = "emote:" .. e.id, kind = "emote", slot = "Emote", id = e.id, ref = e, name = e.name }
            end
        end
        return out
    end

    -- junta o estado com a lista: "off" fica sempre (ou volta a "on" se equiparam de novo no catalogo);
    -- "on" que sumiu do estado (removido no catalogo) sai da lista; item novo entra no fim
    local function sync()
        local cur, seen, keep, have = collect(), {}, {}, {}
        for _, e in ipairs(cur) do seen[e.key] = true end
        for _, r in ipairs(I.rows) do
            if r.status == "off" then
                if seen[r.key] then r.status = "on" end
                keep[#keep + 1] = r
            elseif seen[r.key] then
                keep[#keep + 1] = r
            end
        end
        for _, r in ipairs(keep) do have[r.key] = true end
        for _, e in ipairs(cur) do
            if not have[e.key] then e.status = "on" keep[#keep + 1] = e end
        end
        I.rows = keep
    end

    local function nameFor(r)
        local n = I.names[r.id]
        if n then return n end
        for _, f in ipairs(FAV.list) do
            if f.id == r.id then I.names[r.id] = f.name return f.name end
        end
        return r.name
    end

    local function fetchName(id)
        if I.names[id] or I.fetching[id] then return end
        I.fetching[id] = true
        task.spawn(function()
            local ok, info = pcall(function() return MPS:GetProductInfo(id, Enum.InfoType.Asset) end)
            I.fetching[id] = nil
            local nm = ok and type(info) == "table" and info.Name or nil
            if nm then
                I.names[id] = nm
                for _, l in ipairs(lblsById[id] or {}) do if l.Parent then l.Text = nm end end
            end
        end)
    end

    -- v5.3: botao Comprar so aparece quando o item e realmente compravel (preco > 0 ou gratis, nao colecionavel, nao fora de venda)
    local GOLD, GOLD_TXT = Color3.fromRGB(255, 205, 60), Color3.fromRGB(35, 26, 0)
    local function applyBuy(id)
        local p = priceById[id]
        for _, b in ipairs(buyRefs[id] or {}) do
            if b.Parent then
                b.Visible = true
                if p == nil then
                    b.Text, b.BackgroundColor3, b.TextColor3 = "Comprar", GOLD, GOLD_TXT
                elseif p.buy then
                    b.Text = ((p.kind == "free") and "Obter\n" or "Comprar\n") .. p.txt
                    b.BackgroundColor3, b.TextColor3 = GOLD, GOLD_TXT
                else
                    b.Text = p.txt and ("Indisp.\n" .. p.txt) or "Indisp."
                    b.BackgroundColor3, b.TextColor3 = C.btn, C.dim
                end
            end
        end
    end

    local function fetchPrices(ids)
        local need = {}
        for _, id in ipairs(ids) do
            if priceById[id] == nil and not pricing[id] then
                pricing[id] = true
                need[#need + 1] = id
            end
        end
        if #need == 0 then return end
        task.spawn(function()
            local _, info = details(need, Enum.AvatarItemType.Asset)
            for _, id in ipairs(need) do
                pricing[id] = nil
                local d = info[id]
                if d then   -- sem resposta da API: nao grava, tenta de novo no proximo render
                    local txt, kind, buy = XT.priceText(d)
                    priceById[id] = { txt = txt, kind = kind, buy = (buy == true and txt ~= nil) }
                    applyBuy(id)
                end
            end
        end)
    end

    local render
    -- v5.21: a aba ITENS mostra o SEU avatar real do Roblox (acessorios, roupas, corpo, animacoes) assim que abre,
    -- para voce poder remover o que quiser. So carrega se a skin estiver vazia (nao mexe em preset/skin ja equipada).
    local function loadBase()
        if I.baseLoaded or I.loadingBase then return end
        if next(state.acc) or next(state.prop) or #state.emotes > 0 then I.baseLoaded = true return end
        I.loadingBase = true
        task.spawn(function()
            local ok, d = pcall(function() return Players:GetHumanoidDescriptionFromUserId(LP.UserId) end)
            I.loadingBase = false
            if not ok or not d then notify("Não consegui ler seu avatar: " .. tostring(d)) if render then render() end return end
            I.baseLoaded = true
            if next(state.acc) or next(state.prop) or #state.emotes > 0 then return end   -- equiparam algo enquanto carregava
            local st = descToState(d)
            state.acc, state.prop = st.acc, st.prop
            if I.mode == "items" and presetFrame.Visible then sync() render() end
        end)
    end
    I.loadBase = loadBase

    local function commit()
        active = true
        refreshSelection()
        scheduleApply()
        render()
    end

    local function takeOut(r)
        if r.kind == "acc" then
            local l = state.acc[r.slot]
            local i = l and listHas(l, r.id)
            if i then table.remove(l, i) end
        elseif r.kind == "prop" then
            if state.prop[r.slot] == r.id then state.prop[r.slot] = nil end
        else
            for i, e in ipairs(state.emotes) do
                if e == r.ref or (type(e) == "table" and e.id == r.id) then table.remove(state.emotes, i) break end
            end
        end
    end

    local function putBack(r)
        if r.kind == "acc" then
            local l = state.acc[r.slot] or {}
            state.acc[r.slot] = l
            if not listHas(l, r.id) then l[#l + 1] = r.id end
        elseif r.kind == "prop" then
            state.prop[r.slot] = r.id
        else
            for _, e in ipairs(state.emotes) do
                if e == r.ref then return end
            end
            table.insert(state.emotes, r.ref)
        end
    end

    render = function()
        for _, c in ipairs(list:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
        lblsById, buyRefs = {}, {}
        if #I.rows == 0 then
            label(I.loadingBase and "Carregando seu avatar..." or "Nenhum item na skin. Equipe itens nas outras abas.", list, UDim2.new(1, -8, 0, 40), nil, 14, C.dim)
            return
        end
        local priceIds = {}
        for idx, r in ipairs(I.rows) do
            local off = r.status == "off"
            local card = mk("Frame", { Size = UDim2.new(1, -8, 0, 64), BackgroundColor3 = C.card, LayoutOrder = idx }, list)
            corner(card, 12) lip(card, 5)
            mk("ImageLabel", {
                Size = UDim2.fromOffset(48, 48), Position = UDim2.fromOffset(8, 8), BackgroundColor3 = C.bg,
                Image = "rbxthumb://type=Asset&id=" .. r.id .. "&w=150&h=150", ImageTransparency = off and 0.6 or 0, BorderSizePixel = 0,
            }, card)
            local nm = nameFor(r)
            local nameLbl = label(nm or ("ID " .. r.id), card, UDim2.new(1, -72, 0, 26), UDim2.fromOffset(64, 8), 14, off and C.dim or C.text)
            nameLbl.Font = Enum.Font.GothamMedium
            nameLbl.TextWrapped = false
            nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
            local sub = label(slotLabel(r.kind, r.slot) .. (off and "  ·  removido (temporário)" or ""), card, UDim2.new(1, -72, 0, 18), UDim2.fromOffset(64, 36), 11, C.dim)
            sub.TextWrapped = false
            sub.TextTruncate = Enum.TextTruncate.AtEnd
            lblsById[r.id] = lblsById[r.id] or {}
            table.insert(lblsById[r.id], nameLbl)
            if not nm then fetchName(r.id) end

            -- v5.3: fileira de botoes alinhada a direita (UIListLayout). Quando outro botao aparece no mesmo lugar
            -- (Remover -> Restaurar/Excluir, ou o Comprar chegando depois da consulta de preco), os demais deslocam
            -- para a esquerda sozinhos e nunca ficam um dentro do outro; o texto do card encolhe junto.
            local act = mk("Frame", {
                Size = UDim2.fromOffset(0, 34), AutomaticSize = Enum.AutomaticSize.X, AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -8, 0.5, 0), BackgroundTransparency = 1,
            }, card)
            mk("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
                VerticalAlignment = Enum.VerticalAlignment.Center,
            }, act)
            local function fitText()
                local w = math.max(40, card.AbsoluteSize.X - act.AbsoluteSize.X - 64 - 16)
                nameLbl.Size = UDim2.new(0, w, 0, 26)
                sub.Size = UDim2.new(0, w, 0, 18)
            end
            act:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitText)
            card:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitText)
            fitText()

            local buyBtn = button("Comprar", act, UDim2.fromOffset(86, 34), nil, Color3.fromRGB(255, 205, 60), function()
                local p = priceById[r.id]
                if p ~= nil and not p.buy then
                    notify("Item indisponível para compra aqui (fora de venda, só revenda ou colecionável).")
                    return
                end
                XT.buyItem({ id = r.id, name = nameFor(r) or ("ID " .. r.id) })
            end)
            buyBtn.LayoutOrder = 1
            buyBtn.TextColor3 = Color3.fromRGB(35, 26, 0)
            buyBtn.TextSize = 11
            buyRefs[r.id] = buyRefs[r.id] or {}
            table.insert(buyRefs[r.id], buyBtn)
            applyBuy(r.id)
            if priceById[r.id] == nil then priceIds[#priceIds + 1] = r.id end

            if not off then
                local rem = button("Remover", act, UDim2.fromOffset(86, 34), nil, C.bad, function()
                    takeOut(r)
                    r.status = "off"
                    commit()
                    notify("Item removido (temporário). Restaure na aba ITENS.")
                end)
                rem.LayoutOrder = 2
            else
                local rest = button("Restaurar", act, UDim2.fromOffset(88, 34), nil, C.good, function()
                    putBack(r)
                    r.status = "on"
                    commit()
                    notify("Item restaurado.")
                end)
                rest.LayoutOrder = 2
                local del = button("Excluir", act, UDim2.fromOffset(76, 34), nil, C.bad)
                del.LayoutOrder = 3
                local stage, tok = 0, 0
                del.MouseButton1Click:Connect(function()
                    stage += 1
                    tok += 1
                    local my = tok
                    if stage == 1 then
                        del.Text = "Confirmar (1/2)"
                        tw(del, 0.2, { BackgroundColor3 = Color3.fromRGB(255, 190, 50) })
                        task.delay(4, function()
                            if my == tok and del.Parent then stage = 0 del.Text = "Excluir" tw(del, 0.25, { BackgroundColor3 = C.bad }) end
                        end)
                    else
                        for i, x in ipairs(I.rows) do
                            if x == r then table.remove(I.rows, i) break end
                        end
                        render()
                        notify("Item excluído da lista.")
                    end
                end)
            end
        end
        fetchPrices(priceIds)
    end

    local function setMode(m)
        I.mode = m
        local sk = m == "skins"
        local it = m == "items"
        local ed = m == "edit"
        presetList.Visible = sk
        nameBox.Visible, saveBtn.Visible = sk, sk
        list.Visible = it
        editList.Visible = ed
        tw(bSkins, 0.2, { BackgroundColor3 = sk and C.accent or C.btn })
        tw(bItems, 0.2, { BackgroundColor3 = it and C.accent or C.btn })
        tw(bEdit,  0.2, { BackgroundColor3 = ed and C.accent or C.btn })
        if it then loadBase() sync() render() end
        if ed and XT.editRefresh then XT.editRefresh() end
    end
    bSkins.MouseButton1Click:Connect(function() setMode("skins") end)
    bItems.MouseButton1Click:Connect(function() setMode("items") end)
    bEdit.MouseButton1Click:Connect(function() setMode("edit") end)
    I.show = function() if XT.codes then XT.codes.close() end setMode(I.mode) end   -- ao entrar na aba PRESETS
    I.refresh = function() if I.mode == "items" and presetFrame.Visible then loadBase() sync() render() end end
end
XT.buildItems()

---------------------------------------------------------------- EDIT — editor de acessórios (Position / Rotation / Size)
-- Fica na sub-aba EDIT dentro de PRESETS. Para cada Accessory no personagem, mostra um card expansível
-- com 3 seções (Posição em studs, Rotação em graus, Tamanho em studs), cada uma com sliders X/Y/Z + caixinha de valor.
-- Edita weld.C0 (posição + rotação) e handle.Size em tempo real. Redefinir volta ao estado do momento em que o card foi criado.
XT.buildEdit = function()
    local I = XT.items
    local eList = I.editList
    if not eList then return end

    local AXIS_COL  = { Color3.fromRGB(220,60,60), Color3.fromRGB(80,195,80), Color3.fromRGB(60,120,230) }
    local AXIS_NAME = { "X", "Y", "Z" }

    -- weld principal do Handle (AccessoryWeld, CAT_Weld ou qualquer JointInstance filho do Handle)
    local function getWeld(acc)
        local h = acc:FindFirstChild("Handle")
        if not h then return nil, nil end
        for _, w in ipairs(h:GetChildren()) do
            if w:IsA("JointInstance") then return w, h end
        end
        return nil, h
    end

    -- ===== SLIDERS (mesmo visual e comportamento do MenuSlider do ScriptBundlesClient-Side) =====
    -- Linha: [eixo]  [====●------]  [caixinha]. A caixinha continua aceitando digitacao.
    -- Trava global: so um slider por vez; enquanto segura, o slider segue o dedo/mouse em qualquer lugar da tela.
    local SL = { active = nil, input = nil, scrolls = nil }
    local SL_ROW_H = 34
    local POS_RANGE = 4        -- posicao: -4 .. 4 studs (se o valor real estiver fora, a escala acompanha)
    local POS_STEPS = { 0.1, 0.01, 0.001 }   -- chip "Passo": grosso / normal / fino
    local ROT_STEPS = { 5, 0.5, 0.05 }
    local SZ_STEPS  = { 0.1, 0.01, 0.001 }

    local function slFormat(v, step)
        local st = tostring(step)
        local dot = string.find(st, ".", 1, true)
        local dec = dot and (#st - dot) or 0
        if dec <= 0 then return tostring(math.round(v)) end
        local t = string.format("%." .. dec .. "f", v)
        t = string.gsub(t, "0+$", "")
        t = string.gsub(t, "%.$", "")
        if t == "-0" then t = "0" end
        return t
    end

    -- balao com o valor em cima do knob enquanto arrasta (um so, filho do ScreenGui)
    local bubble
    local function getBubble()
        if bubble and bubble.frame.Parent then return bubble end
        local f = mk("Frame", {
            Name = "SliderValueBubble", AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.fromOffset(40, 26),
            BackgroundColor3 = C.card, BackgroundTransparency = 1, BorderSizePixel = 0,
            Visible = false, ZIndex = 1000,
        })
        corner(f, 8)
        local st = mk("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = C.good, Thickness = 1.5, Transparency = 1 }, f)
        local sc = mk("UIScale", { Scale = 0.6 }, f)
        local ptr = mk("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 1, -2), Size = UDim2.fromOffset(9, 9),
            Rotation = 45, BackgroundColor3 = C.card, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 1000,
        }, f)
        local lb = mk("TextLabel", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = Enum.Font.Code, TextSize = 14,
            TextColor3 = C.good, TextTransparency = 1, Text = "", ZIndex = 1001,
        }, f)
        XT.overlay(f)   -- v5.9: nasce no host atual (tela ou tela 3D) e acompanha a troca
        bubble = { frame = f, stroke = st, scale = sc, pointer = ptr, label = lb, token = 0 }
        return bubble
    end

    local function bubbleShow()
        local b = getBubble()
        b.token = b.token + 1
        b.frame.Visible = true
        tw(b.scale, 0.18, { Scale = 1 }, Enum.EasingStyle.Back)
        tw(b.frame, 0.12, { BackgroundTransparency = 0.05 }, Enum.EasingStyle.Quad)
        tw(b.pointer, 0.12, { BackgroundTransparency = 0.05 }, Enum.EasingStyle.Quad)
        tw(b.stroke, 0.12, { Transparency = 0.1 }, Enum.EasingStyle.Quad)
        tw(b.label, 0.12, { TextTransparency = 0 }, Enum.EasingStyle.Quad)
    end

    local function bubbleHide()
        if not (bubble and bubble.frame.Parent) then return end
        local b = bubble
        b.token = b.token + 1
        local my = b.token
        tw(b.scale, 0.12, { Scale = 0.6 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        tw(b.frame, 0.12, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quad)
        tw(b.pointer, 0.12, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quad)
        tw(b.stroke, 0.12, { Transparency = 1 }, Enum.EasingStyle.Quad)
        tw(b.label, 0.12, { TextTransparency = 1 }, Enum.EasingStyle.Quad)
        task.delay(0.14, function()
            if b.token == my and b.frame.Parent then b.frame.Visible = false end
        end)
    end

    local function bubbleMove(rail, knob, frac, text)
        local b = getBubble()
        b.label.Text = text
        b.frame.Size = UDim2.fromOffset(math.max(40, math.ceil(b.label.TextBounds.X) + 20), 26)
        local x = rail.AbsolutePosition.X + frac * rail.AbsoluteSize.X
        local y = rail.AbsolutePosition.Y + rail.AbsoluteSize.Y / 2 - knob.AbsoluteSize.Y / 2 - 10
        local sw = XT.hostSize().X   -- v5.9: largura do host (tela ou canvas 3D)
        x = math.clamp(x, 32, math.max(sw - 32, 32))
        y = math.max(y, 36)
        b.frame.Position = UDim2.fromOffset(math.round(x), math.round(y))
    end

    local function slRelease()
        local s = SL.active
        if not s then return end
        SL.active, SL.input = nil, nil
        if SL.scrolls then
            for sc, was in pairs(SL.scrolls) do
                if sc.Parent then sc.ScrollingEnabled = was end
            end
        end
        SL.scrolls = nil
        pcall(s.finish)
    end

    -- movimento em QUALQUER lugar da tela vai para o slider travado
    track(UIS.InputChanged:Connect(function(input)
        local s = SL.active
        if not s or not SL.input then return end
        if SL.input.UserInputType == Enum.UserInputType.Touch then
            if input ~= SL.input then return end
        elseif input.UserInputType ~= Enum.UserInputType.MouseMovement then
            return
        end
        s.move(XT.pt(input).X)   -- v5.9: pixel do host (no 3D = canvas da tela 3D)
    end))
    -- so solta quando o MESMO dedo/botao que segurou for solto
    track(UIS.InputEnded:Connect(function(input)
        if not SL.active or not SL.input then return end
        local held = SL.input.UserInputType
        if input == SL.input or (held == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1) then
            slRelease()
        end
    end))
    track(UIS.WindowFocusReleased:Connect(slRelease))

    -- seção XYZ: title + 3 linhas (label colorido + [-] slider [+] caixinha) + chip "Passo" no titulo
    -- getV() -> Vector3 ; setV(x,y,z) ; cfg = { min, max, steps = {grosso, normal, fino}, lo (minimo absoluto, opcional) }
    local function axisSection(parent, title, getV, setV, order, cfg)
        local SH, TOP = SL_ROW_H, 20
        local steps = cfg.steps
        XT.editStepIdx = XT.editStepIdx or {}
        local stepIdx = XT.editStepIdx[title] or 2
        local step = steps[stepIdx]
        local cont = mk("Frame", {
            Size = UDim2.new(1, 0, 0, TOP + SH * 3 + 4),
            BackgroundTransparency = 1, LayoutOrder = order,
        }, parent)
        mk("TextLabel", {
            Text = "  " .. title, Size = UDim2.new(1, 0, 0, TOP),
            BackgroundTransparency = 1, TextColor3 = C.dim,
            Font = Enum.Font.GothamBold, TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, cont)
        local chip = button("Passo: " .. slFormat(step, step), cont, UDim2.fromOffset(92, 18), UDim2.new(1, -98, 0, 1), C.btn)
        chip.TextSize = 10
        chip.MouseButton1Click:Connect(function()
            stepIdx = stepIdx % #steps + 1
            step = steps[stepIdx]
            XT.editStepIdx[title] = stepIdx
            chip.Text = "Passo: " .. slFormat(step, step)
        end)

        local function readVals()
            local v = getV()
            return { v.X, v.Y, v.Z }
        end
        local vals = readVals()
        local rows = {}

        local function apply()
            pcall(setV, vals[1], vals[2], vals[3])
        end
        -- le o valor real do jogo e redesenha as 3 linhas
        local function syncAll(instant)
            vals = readVals()
            for k = 1, 3 do rows[k].show(vals[k], instant) end
        end

        for i = 1, 3 do
            local yy = TOP + (i - 1) * SH
            mk("TextLabel", {
                Text = AXIS_NAME[i], Size = UDim2.fromOffset(18, 22),
                Position = UDim2.fromOffset(8, yy + (SH - 22) / 2), BackgroundTransparency = 1,
                TextColor3 = AXIS_COL[i], Font = Enum.Font.GothamBold, TextSize = 14,
            }, cont)

            local minus = button("-", cont, UDim2.fromOffset(22, 24), UDim2.fromOffset(28, yy + (SH - 24) / 2), C.btn)
            minus.TextSize = 16
            local plus = button("+", cont, UDim2.fromOffset(22, 24), UDim2.new(1, -104, 0, yy + (SH - 24) / 2), C.btn)
            plus.TextSize = 16

            local hit = mk("TextButton", {
                Name = "SliderHit", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Active = true,
                Size = UDim2.new(1, -160, 0, SH), Position = UDim2.fromOffset(52, yy),
            }, cont)
            local rail = mk("Frame", {
                Name = "Track", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 9, 0.5, 0),
                Size = UDim2.new(1, -18, 0, 6), BackgroundColor3 = C.bg, BorderSizePixel = 0,
            }, hit)
            corner(rail, 3)
            local railStroke = mk("UIStroke", { Color = C.accent, Thickness = 1, Transparency = 0.55 }, rail)
            for _, m in ipairs({ 0.25, 0.5, 0.75 }) do
                mk("Frame", {
                    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(m, 0, 0.5, 0),
                    Size = UDim2.new(0, 1, 0.5, 0), BackgroundColor3 = C.dim,
                    BackgroundTransparency = 0.6, BorderSizePixel = 0,
                }, rail)
            end
            local fill = mk("Frame", {
                Name = "Fill", BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Size = UDim2.new(0, 0, 1, 0),
            }, rail)
            corner(fill, 3)
            mk("UIGradient", { Color = ColorSequence.new(C.accent, C.good) }, fill)

            local knob = mk("Frame", {
                Name = "Knob", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
                Size = UDim2.fromOffset(18, 18), BackgroundColor3 = C.card, BorderSizePixel = 0,
            }, rail)
            corner(knob, 9)
            local knobStroke = mk("UIStroke", { Color = C.accent, Thickness = 2 }, knob)
            local knobScale = mk("UIScale", { Scale = 1 }, knob)
            local core = mk("Frame", {
                Name = "Core", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(8, 8), BackgroundColor3 = C.accent, BorderSizePixel = 0,
            }, knob)
            corner(core, 4)

            local box = mk("TextBox", {
                Size = UDim2.fromOffset(72, 24), AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -6, 0, yy + SH / 2),
                BackgroundColor3 = C.bg, TextColor3 = C.good,
                Font = Enum.Font.Code, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Center,
                ClearTextOnFocus = false, BorderSizePixel = 0, Text = "0.000",
            }, cont)
            corner(box, 6)
            local boxStroke = mk("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = C.accent, Thickness = 1.2, Transparency = 0.3,
            }, box)

            local baseMin, baseMax = cfg.min, cfg.max
            local Min, Max = baseMin, baseMax
            local row = {}
            rows[i] = row

            local function alpha(v)
                if Max <= Min then return 0 end
                return math.clamp((v - Min) / (Max - Min), 0, 1)
            end
            -- valor fora da faixa base: a escala acompanha; dentro dela volta ao normal
            local function fit(v)
                Max = (v > baseMax) and v or baseMax
                Min = (v < baseMin) and v or baseMin
            end
            local function render(v, instant)
                local a = alpha(v)
                if instant then
                    fill.Size = UDim2.new(a, 0, 1, 0)
                    knob.Position = UDim2.new(a, 0, 0.5, 0)
                else
                    tw(fill, 0.18, { Size = UDim2.new(a, 0, 1, 0) })
                    tw(knob, 0.18, { Position = UDim2.new(a, 0, 0.5, 0) })
                end
            end
            local function snap(v)
                v = math.clamp(v, Min, Max)
                v = math.round(v / step) * step
                return math.clamp(v, Min, Max) + 0
            end
            local function setActive(on)
                local col = on and C.good or C.accent
                tw(knobScale, 0.15, { Scale = on and 1.3 or 1 })
                tw(knobStroke, 0.15, { Color = col, Thickness = on and 3 or 2 })
                tw(core, 0.15, { BackgroundColor3 = col })
                tw(railStroke, 0.15, { Transparency = on and 0.1 or 0.55, Color = col })
                tw(boxStroke, 0.15, { Transparency = on and 0 or 0.3, Color = col })
            end

            function row.show(v, instant)
                fit(v)
                render(v, instant)
                if not box:IsFocused() then box.Text = string.format("%.3f", v) end
            end

            function row.move(x)
                local left, w = rail.AbsolutePosition.X, rail.AbsoluteSize.X
                if w <= 0 then return end
                local v = snap(Min + (x - left) / w * (Max - Min))
                if cfg.lo and v < cfg.lo then v = cfg.lo end
                vals[i] = v
                render(v, true)
                bubbleMove(rail, knob, alpha(v), slFormat(v, step))
                box.Text = string.format("%.3f", v)
                apply()
            end

            function row.finish()
                setActive(false)
                bubbleHide()
            end

            hit.InputBegan:Connect(function(input)
                local t = input.UserInputType
                if t ~= Enum.UserInputType.MouseButton1 and t ~= Enum.UserInputType.Touch then return end
                if SL.active then return end -- outro slider ja esta sendo segurado
                SL.active, SL.input = row, input
                -- trava a rolagem das listas enquanto segura
                SL.scrolls = {}
                local p = cont.Parent
                while p do
                    if p:IsA("ScrollingFrame") then
                        SL.scrolls[p] = p.ScrollingEnabled
                        p.ScrollingEnabled = false
                    end
                    p = p.Parent
                end
                if box:IsFocused() then box:ReleaseFocus() end
                syncAll(true) -- le o valor real (outro codigo pode ter mexido no weld)
                setActive(true)
                bubbleShow()
                row.move(XT.pt(input).X)
            end)

            hit.MouseEnter:Connect(function()
                if SL.active ~= row then tw(railStroke, 0.15, { Transparency = 0.25 }) end
            end)
            hit.MouseLeave:Connect(function()
                if SL.active ~= row then tw(railStroke, 0.15, { Transparency = 0.55 }) end
            end)

            -- [-] / [+]: soma ou subtrai o passo atual; segurando, repete
            local holdTok = 0
            local function bindNudge(btn, dir)
                btn.MouseButton1Down:Connect(function()
                    if SL.active then return end
                    holdTok = holdTok + 1
                    local my = holdTok
                    syncAll(true)
                    local function once()
                        local v = math.round((vals[i] + dir * step) / step) * step + 0
                        if cfg.lo and v < cfg.lo then v = cfg.lo end
                        vals[i] = v
                        row.show(v, false)
                        apply()
                    end
                    once()
                    task.spawn(function()
                        task.wait(0.4)
                        local n = 0
                        while holdTok == my and btn.Parent and n < 400 do
                            once()
                            n = n + 1
                            task.wait(0.07)
                        end
                    end)
                end)
                local function stop() holdTok = holdTok + 1 end
                btn.MouseButton1Up:Connect(stop)
                btn.MouseLeave:Connect(stop)
            end
            bindNudge(minus, -1)
            bindNudge(plus, 1)

            box.Focused:Connect(function()
                tw(boxStroke, 0.15, { Transparency = 0, Color = C.good })
            end)
            box.FocusLost:Connect(function()
                tw(boxStroke, 0.15, { Transparency = 0.3, Color = C.accent })
                local n = tonumber(box.Text)
                if not n or n ~= n or n == math.huge or n == -math.huge then
                    row.show(vals[i], false)
                    return
                end
                if cfg.lo and n < cfg.lo then n = cfg.lo end
                vals = readVals()
                vals[i] = n
                apply()
                syncAll(false) -- mostra o que o jogo realmente ficou com
            end)

            row.show(vals[i], true)
        end
        return cont
    end

    -- altura total do painel expandido:
    -- 3 seções × (20 + 34*3 + 4) = 3 × 126 = 378
    -- UIListLayout: 3 gaps × 4 px = 12
    -- botão redefinir: 30 + último gap 4 = 34
    -- total = 424; arredondado com margem
    local PANEL_H = 430

    -- miniatura 3D do acessorio: copia do Handle dentro de uma ViewportFrame (nao depende de ID de asset)
    local function makeThumb(parent, handle)
        return (pcall(function()
            local vp = mk("ViewportFrame", {
                Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
                Ambient = Color3.fromRGB(170, 170, 190), LightColor = Color3.new(1, 1, 1),
                LightDirection = Vector3.new(-1, -1, -1),
            }, parent)
            corner(vp, 8)
            local cl = handle:Clone()
            if not cl then error("clone") end
            for _, d in ipairs(cl:GetDescendants()) do
                if d:IsA("JointInstance") or d:IsA("LuaSourceContainer") or d:IsA("Sound")
                    or d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") then
                    d:Destroy()
                end
            end
            cl.Anchored = true
            cl.CFrame = CFrame.new()
            if cl.Transparency > 0.95 then cl.Transparency = 0 end
            cl.Parent = vp
            local cam = mk("Camera", { FieldOfView = 35 }, vp)
            local r = math.max(cl.Size.Magnitude / 2, 0.05)
            local dist = r / math.sin(math.rad(cam.FieldOfView / 2)) * 1.05
            cam.CFrame = CFrame.lookAt(Vector3.new(0.7, 0.45, 1).Unit * dist, Vector3.zero)
            vp.CurrentCamera = cam
        end))
    end

    -- v3.5: nome real do item. Acessorio vindo do catalogo carrega o atributo CAT_ID (id do asset): nome pelo
    -- cache da aba ITENS ou por MarketplaceService:GetProductInfo (assincrono, atualiza o card quando chega).
    -- Sem id (acessorio original do jogo): usa o nome da instancia, sem o embrulho "Accessory (...)".
    local function niceName(acc)
        local id = acc:GetAttribute("CAT_ID")
        if type(id) ~= "number" then id = nil end
        local real = id and I.names[id] or nil
        if real then return real, id end
        local inner = acc.Name:match("^Accessory %((.+)%)$")
        if inner and not inner:match("^%d+$") then return inner, id end
        return acc.Name, id
    end

    local function fetchRealName(id, onName)
        XT.accNameBusy = XT.accNameBusy or {}
        local waiting = XT.accNameBusy[id]
        if waiting then waiting[#waiting + 1] = onName return end
        XT.accNameBusy[id] = { onName }
        task.spawn(function()
            local ok, info = pcall(function() return MPS:GetProductInfo(id, Enum.InfoType.Asset) end)
            local list = XT.accNameBusy[id] or {}
            XT.accNameBusy[id] = nil
            local nm = ok and type(info) == "table" and type(info.Name) == "string" and info.Name or nil
            if nm then
                I.names[id] = nm
                for _, cb in ipairs(list) do pcall(cb, nm) end
            end
        end)
    end

    XT.editRefresh = function()
        for _, c in ipairs(eList:GetChildren()) do
            if c:IsA("GuiObject") then c:Destroy() end
        end
        local _, char = getHum()
        if not char then
            label("Personagem não carregado.", eList, UDim2.new(1,-8,0,40), nil, 14, C.dim)
            return
        end
        local accs = {}
        for _, ch in ipairs(char:GetChildren()) do
            if ch:IsA("Accessory") then accs[#accs+1] = ch end
        end
        if #accs == 0 then
            label("Nenhum acessório equipado.", eList, UDim2.new(1,-8,0,40), nil, 14, C.dim)
            return
        end

        -- busca por nome (filtra os cards sem reconstruir a lista)
        local cards = {}
        local function applyFilter()
            local q = string.lower(XT.editSearch or "")
            for _, it in ipairs(cards) do
                it.card.Visible = (q == "") or (string.find(it.name, q, 1, true) ~= nil)
            end
        end
        local sbox = mk("TextBox", {
            Size = UDim2.new(1,-8,0,32), LayoutOrder = 0, BackgroundColor3 = C.card, TextColor3 = C.text,
            PlaceholderText = "Buscar acessório pelo nome...", PlaceholderColor3 = C.dim,
            Text = XT.editSearch or "", Font = Enum.Font.Gotham, TextSize = 13,
            ClearTextOnFocus = false, BorderSizePixel = 0, TextXAlignment = Enum.TextXAlignment.Left,
        }, eList)
        corner(sbox, 10)
        mk("UIPadding", { PaddingLeft = UDim.new(0,10), PaddingRight = UDim.new(0,10) }, sbox)
        sbox:GetPropertyChangedSignal("Text"):Connect(function()
            XT.editSearch = sbox.Text
            applyFilter()
        end)

        for idx, acc in ipairs(accs) do
            local weld, handle = getWeld(acc)
            if not handle then continue end

            -- originais: se ja existe edicao salva, o "original" e o que foi gravado antes da primeira edicao
            local key0 = XT.accKey(char, acc)
            local rec0 = key0 and state.accEdit and state.accEdit[key0]
            local origCF = (rec0 and XT.cfUnpack(rec0.o0)) or (weld and weld.C0 or CFrame.new())
            local origSz = (rec0 and XT.vecUnpack(rec0.osz)) or handle.Size

            -- grava a edicao atual em state.accEdit (vai para presets, export e reaplicacao)
            local function record()
                if weld then XT.guardSnap(weld) end   -- v5.11: edicao propria = nova posicao certa do vigia
                local _, ch = getHum()
                if not (ch and acc.Parent == ch) then return end
                local k = XT.accKey(ch, acc)
                if not k then return end
                state.accEdit = state.accEdit or {}
                local r = state.accEdit[k]
                if not r then
                    r = { o0 = XT.cfPack(origCF), osz = { origSz.X, origSz.Y, origSz.Z } }
                    state.accEdit[k] = r
                end
                r.c0 = weld and XT.cfPack(weld.C0) or nil
                r.sz = { handle.Size.X, handle.Size.Y, handle.Size.Z }
                XT.accEditSoon()
            end

            local card = mk("Frame", {
                Size = UDim2.new(1,-8,0,52), BackgroundColor3 = C.card, LayoutOrder = idx,
            }, eList)
            corner(card, 12) lip(card, 5)
            local shown, cid = niceName(acc)
            local entry = { card = card, name = string.lower(shown) .. " " .. string.lower(acc.Name) }
            cards[#cards+1] = entry

            local thumb = mk("Frame", {
                Size = UDim2.fromOffset(40,40), Position = UDim2.fromOffset(8,6),
                BackgroundColor3 = C.btn, BorderSizePixel = 0,
            }, card)
            corner(thumb, 8)
            if not makeThumb(thumb, handle) then
                -- fallback: mini boneco desenhado com frames
                mk("Frame", { Size = UDim2.fromOffset(10,10), AnchorPoint = Vector2.new(0.5,0),
                    Position = UDim2.new(0.5,0,0,4), BackgroundColor3 = C.dim, BorderSizePixel=0 }, thumb)
                mk("Frame", { Size = UDim2.fromOffset(16,12), AnchorPoint = Vector2.new(0.5,0),
                    Position = UDim2.new(0.5,0,0,16), BackgroundColor3 = C.dim, BorderSizePixel=0 }, thumb)
            end

            local nl = label(shown, card, UDim2.new(1,-124,0,22), UDim2.fromOffset(56,6), 13, C.text)
            nl.Font = Enum.Font.GothamMedium
            nl.TextTruncate = Enum.TextTruncate.AtEnd
            if cid and not I.names[cid] then
                fetchRealName(cid, function(nm)
                    if nl.Parent then nl.Text = nm end
                    entry.name = string.lower(nm) .. " " .. string.lower(acc.Name)
                    applyFilter()
                end)
            end

            local wn = (weld and weld.Name or "sem weld") .. (rec0 and "  • editado" or "")
            local sl = label(wn, card, UDim2.new(1,-124,0,18), UDim2.fromOffset(56,28), 10, rec0 and C.good or C.dim)
            sl.TextTruncate = Enum.TextTruncate.AtEnd

            local editBtn = button("Editar", card, UDim2.fromOffset(68,28), UDim2.new(1,-76,0,12), C.accent)

            local panel = mk("Frame", {
                Size = UDim2.new(1,0,0,0), Position = UDim2.fromOffset(0,52),
                BackgroundTransparency = 1, ClipsDescendants = true,
            }, card)
            mk("UIListLayout", { Padding = UDim.new(0,4), SortOrder = Enum.SortOrder.LayoutOrder }, panel)

            local panelOpen = false

            -- getters
            local function getPos()
                if weld then return weld.C0.Position end
                return handle.CFrame.Position
            end
            local function getRot()
                local cf = weld and weld.C0 or handle.CFrame
                local rx,ry,rz = cf:ToEulerAnglesXYZ()
                return Vector3.new(math.deg(rx), math.deg(ry), math.deg(rz))
            end
            local function getSz() return handle.Size end

            -- setters (todos gravam a edicao no estado)
            local function setPos(x,y,z)
                if not weld then return end
                local rot = weld.C0 - weld.C0.Position
                weld.C0 = CFrame.new(x,y,z) * rot
                record()
            end
            local function setRot(x,y,z)
                if not weld then return end
                weld.C0 = CFrame.new(weld.C0.Position) *
                    CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
                record()
            end
            local function setSz(x,y,z)
                handle.Size = Vector3.new(math.max(0.01,x), math.max(0.01,y), math.max(0.01,z))
                record()
            end

            local function buildPanel()
                for _, c in ipairs(panel:GetChildren()) do
                    if c:IsA("GuiObject") then c:Destroy() end
                end
                local szMax = math.max(4, math.ceil(math.max(origSz.X, origSz.Y, origSz.Z) * 3))
                axisSection(panel, "Posição (studs)", getPos, setPos, 1, { min = -POS_RANGE, max = POS_RANGE, steps = POS_STEPS })
                axisSection(panel, "Rotação (graus)", getRot, setRot, 2, { min = -180, max = 180, steps = ROT_STEPS })
                axisSection(panel, "Tamanho (studs)", getSz,  setSz,  3, { min = 0.01, max = szMax, steps = SZ_STEPS, lo = 0.01 })
                local rb = button("⟳  Redefinir tudo", panel, UDim2.new(1,-16,0,30), nil, C.bad)
                rb.LayoutOrder = 4
                rb.MouseButton1Click:Connect(function()
                    if weld then weld.C0 = origCF XT.guardSnap(weld) end
                    handle.Size = origSz
                    local _, ch = getHum()
                    local k = ch and XT.accKey(ch, acc)
                    if k and state.accEdit then state.accEdit[k] = nil end
                    XT.accEditSoon()
                    buildPanel()   -- recria os boxes com valores restaurados
                end)
            end

            editBtn.MouseButton1Click:Connect(function()
                panelOpen = not panelOpen
                if panelOpen then
                    buildPanel()
                    tw(panel, 0.2, { Size = UDim2.new(1,0,0,PANEL_H) })
                    tw(card,  0.2, { Size = UDim2.new(1,-8,0,52 + PANEL_H + 8) })
                    editBtn.Text = "✕"
                else
                    tw(panel, 0.2, { Size = UDim2.new(1,0,0,0) })
                    tw(card,  0.2, { Size = UDim2.new(1,-8,0,52) })
                    editBtn.Text = "Editar"
                end
            end)
        end
        applyFilter()
    end
end
XT.buildEdit()

---------------------------------------------------------------- PREVIEW AO VIVO (meu avatar)
-- Janela flutuante dentro do menu: mostra o seu personagem COMO ESTA AGORA (skin aplicada), em qualquer aba.
-- Cabecalho: mover. Boneco: girar. Alca do canto inferior direito: redimensionar. Botao do cabecalho: recolher/expandir.
-- solveRig: posiciona as partes seguindo juntas/soldas (o viewport nao tem fisica): HRP -> LowerTorso -> ... -> acessorios
local function solveRig(m)
    local rigRoot = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChildWhichIsA("BasePart", true)
    if not rigRoot then return end
    local placed = { [rigRoot] = true }
    local joints = {}
    for _, d in ipairs(m:GetDescendants()) do
        if d:IsA("JointInstance") and d.Part0 and d.Part1 then joints[#joints + 1] = d end
    end
    local changed, guard = true, 0
    while changed and guard < 80 do
        changed, guard = false, guard + 1
        for _, j in ipairs(joints) do
            local p0, p1 = j.Part0, j.Part1
            if placed[p0] and not placed[p1] then
                p1.CFrame = p0.CFrame * j.C0 * j.C1:Inverse()
                placed[p1] = true
                changed = true
            elseif placed[p1] and not placed[p0] then
                p0.CFrame = p1.CFrame * j.C1 * j.C0:Inverse()
                placed[p0] = true
                changed = true
            end
        end
    end
end

do
    local HEAD_H, MIN_W, MIN_H, MAX_W, MAX_H = 28, 120, 150, 380, 520
    -- v5.10: continua uma janela FLUTUANTE (mover pelo cabecalho, girar o boneco, redimensionar pela alca), mas ela agora
    -- NASCE na barra lateral, logo abaixo do ultimo botao de aba (PRESETS), onde ha espaco livre (antes nascia sobre a grade).
    local pw, ph = SIDE_W - 16, 220
    local panel = mk("Frame", {
        Name = "LivePreview", Size = UDim2.fromOffset(pw, ph),
        Position = UDim2.fromOffset(8, 56 + (#TABS - 1) * 46 + 38 + 10),
        BackgroundColor3 = C.card, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 30,
    }, root)
    corner(panel, 10)
    mk("UIStroke", { Color = C.rim, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Transparency = 0.3 }, panel)

    local head = mk("Frame", { Size = UDim2.new(1, 0, 0, HEAD_H), BackgroundTransparency = 1 }, panel)
    local title = label("Meu avatar", head, UDim2.new(1, -76, 1, 0), UDim2.fromOffset(10, 0), 14, C.accent)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 12 title.TextTruncate = Enum.TextTruncate.AtEnd   -- barra lateral e estreita
    local togBtn = button("", head, UDim2.fromOffset(28, 22), UDim2.new(1, -34, 0, 3), C.btn)
    local arrow = icon("chevron", togBtn, 12, C.text)
    arrow.Rotation = 180
    local refBtn = button("", head, UDim2.fromOffset(28, 22), UDim2.new(1, -66, 0, 3), C.btn)   -- v3.5: atualizar preview
    local refIcon = icon("reset", refBtn, 12, C.text)

    local vp = mk("ViewportFrame", {
        Size = UDim2.new(1, -16, 1, -(HEAD_H + 8)), Position = UDim2.fromOffset(8, HEAD_H), BackgroundColor3 = C.bg,
        BorderSizePixel = 0, Ambient = Color3.fromRGB(180, 180, 190), LightColor = Color3.fromRGB(255, 255, 255),
    }, panel) corner(vp, 10)
    local msg = label("Carregando...", vp, UDim2.fromScale(1, 1), nil, 13, C.dim, Enum.TextXAlignment.Center)
    local cam = mk("Camera", { FieldOfView = 38 }, vp)
    vp.CurrentCamera = cam

    -- alca de redimensionar (canto inferior direito), desenhada com Frames
    local grip = mk("Frame", {
        Name = "Grip", Size = UDim2.fromOffset(24, 24), AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -2, 1, -2),
        BackgroundTransparency = 1, Active = true,
    }, panel)
    for _, g in ipairs({ { 14, 13 }, { 8, 17 } }) do
        local bar = mk("Frame", {
            Size = UDim2.fromOffset(g[1], 3), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(g[2], g[2]),
            Rotation = -45, BackgroundColor3 = C.dim, BorderSizePixel = 0, Active = false,
        }, grip) corner(bar, 2)
    end

    local open = true
    local model, center, size, yaw = nil, Vector3.zero, Vector3.zero, math.rad(28)
    XT.pv = { mirror = nil, rebuildTok = 0 }   -- v3.3: estado do espelho ao vivo (sem locals novos: limite de 200)
    -- v5.29: acha a peca VIVA que corresponde a uma peca do clone, pelo caminho de nomes a partir da raiz
    -- (o n-esimo filho de mesmo nome em cada nivel). Serve quando o clone nao tem a mesma estrutura do vivo.
    XT.pv.findLive = function(liveRoot, cloneRoot, cp)
        local path, cur = {}, cp
        while cur and cur ~= cloneRoot do
            local par, n = cur.Parent, 1
            if not par then return nil end
            for _, s in ipairs(par:GetChildren()) do
                if s == cur then break end
                if s.Name == cur.Name then n += 1 end
            end
            table.insert(path, 1, { cur.Name, n })
            cur = par
        end
        if cur ~= cloneRoot then return nil end
        local node = liveRoot
        for _, st in ipairs(path) do
            local k, nxt = 0, nil
            for _, s in ipairs(node:GetChildren()) do
                if s.Name == st[1] then
                    k += 1
                    if k == st[2] then nxt = s break end
                end
            end
            if not nxt then return nil end
            node = nxt
        end
        return node
    end

    -- foto: frente do boneco (-Z) girada por yaw; a distancia cabe o boneco inteiro na proporcao atual da janela
    local function aim()
        if not model then return end
        local a2 = vp.AbsoluteSize
        local aspect = (a2.Y > 1) and math.max(a2.X / a2.Y, 0.2) or 0.7
        local t = 2 * math.tan(math.rad(cam.FieldOfView / 2))
        local dist = math.max(size.Y * 1.2 / t, size.X * 1.2 / (t * aspect)) + size.Z * 0.5
        local pos = center + Vector3.new(math.sin(yaw) * dist, size.Y * 0.06, -math.cos(yaw) * dist)
        cam.CFrame = CFrame.lookAt(pos, center + Vector3.new(0, size.Y * 0.02, 0))
        pcall(function() vp.LightDirection = (center - pos).Unit + Vector3.new(0.3, -0.4, 0) end)
    end
    vp:GetPropertyChangedSignal("AbsoluteSize"):Connect(aim)

    local function say(text)
        msg.Text = text
        msg.Visible = text ~= ""
    end

    local function build()
        local _, char = getHum()
        if not char or not char.Parent then say("Personagem não carregado") return end
        pcall(function() char.Archivable = true end)
        local ok, cl = pcall(function() return char:Clone() end)
        if not ok or not cl then say("Não consegui clonar o personagem") return end
        -- v3.3: mapa peca viva -> peca do clone, feito ANTES de apagar scripts (a ordem dos filhos precisa bater).
        -- Se divergir em qualquer ponto, nao ha espelho: o preview fica na pose estatica de antes.
        local map = {}
        local function mapParts(a, b)
            if a.ClassName ~= b.ClassName or a.Name ~= b.Name then return false end
            if a:IsA("BasePart") then map[#map + 1] = { live = a, clone = b } end
            local ca, cb = a:GetChildren(), b:GetChildren()
            if #ca ~= #cb then return false end
            for i = 1, #ca do
                if not mapParts(ca[i], cb[i]) then return false end
            end
            return true
        end
        local mapped = mapParts(char, cl)
        if not mapped then
            -- v5.29: o clone divergiu do vivo (item Archivable=false, filho extra...). Antes o espelho era desistido e o preview
            -- ficava parado. Agora cada peca do clone e casada com a viva pelo caminho de nomes; so as que nao casam ficam fixas.
            map = {}
            local miss = 0
            for _, d in ipairs(cl:GetDescendants()) do
                if d:IsA("BasePart") then
                    local lv = XT.pv.findLive(char, cl, d)
                    if lv and lv:IsA("BasePart") and lv.ClassName == d.ClassName then
                        map[#map + 1] = { live = lv, clone = d }
                    else
                        miss += 1
                    end
                end
            end
            mapped = #map > 0
            if XT.pvDebug then print(("[CAT preview] clone divergiu: %d pecas casadas, %d sem par"):format(#map, miss)) end
        end
        for _, d in ipairs(cl:GetDescendants()) do
            if d:IsA("BaseScript") then d:Destroy()
            elseif d:IsA("BasePart") then d.Anchored = true end
        end
        pcall(solveRig, cl)
        -- posiciona pelo HumanoidRootPart (nao pelo pivot do modelo) e mede so o que e visivel
        local hrp = cl:FindFirstChild("HumanoidRootPart") or cl:FindFirstChildWhichIsA("BasePart", true)
        if hrp then
            local delta = hrp.CFrame:Inverse()
            for _, d in ipairs(cl:GetDescendants()) do
                if d:IsA("BasePart") then d.CFrame = delta * d.CFrame end
            end
        end
        local mn, mx
        for _, d in ipairs(cl:GetDescendants()) do
            if d:IsA("BasePart") and d.Transparency < 0.95 and d.Name ~= "HumanoidRootPart" and d.Position.Magnitude < 12 then
                local h = d.Size / 2
                local lo, hi = d.Position - h, d.Position + h
                mn = mn and Vector3.new(math.min(mn.X, lo.X), math.min(mn.Y, lo.Y), math.min(mn.Z, lo.Z)) or lo
                mx = mx and Vector3.new(math.max(mx.X, hi.X), math.max(mx.Y, hi.Y), math.max(mx.Z, hi.Z)) or hi
            end
        end
        if not mn then cl:Destroy() say("Nada visível para mostrar") return end
        local newMirror = nil
        if mapped and hrp then
            for _, p in ipairs(map) do
                if p.clone == hrp then newMirror = { root = p.live, parts = map } break end
            end
        end
        if not newMirror and not XT.pv.warned then
            XT.pv.warned = true
            warn("[CAT preview] sem espelho ao vivo (HumanoidRootPart nao casou): o preview fica na pose parada")
        end
        if model then model:Destroy() end
        model = cl
        XT.pv.mirror = newMirror
        XT.previewLive = newMirror ~= nil
        if newMirror then pcall(XT.pv.sync, newMirror) end
        if XT.pv.watched ~= char then
            XT.pv.watched = char
            if XT.pv.cAdd then XT.pv.cAdd:Disconnect() end
            if XT.pv.cRem then XT.pv.cRem:Disconnect() end
            local function onStruct(d)
                if applying or XT.incrBusy or not d:IsA("BasePart") then return end   -- durante o apply, quem refaz e o proprio applyState
                XT.pv.rebuildTok += 1
                local my = XT.pv.rebuildTok
                task.delay(0.2, function()
                    if my == XT.pv.rebuildTok and not applying then refreshLivePreview() end
                end)
            end
            XT.pv.cAdd = track(char.DescendantAdded:Connect(onStruct))
            XT.pv.cRem = track(char.DescendantRemoving:Connect(onStruct))
        end
        model.Parent = vp
        size, center = mx - mn, (mn + mx) / 2
        aim()
        say("")
    end

    -- Atualizacao POR EVENTO: so roda quando algo chama refreshLivePreview (equipar, tirar, cor, respawn, abrir menu,
    -- expandir a janela). Sem loop, sem polling. Varias chamadas no mesmo instante viram uma so; espera 1 frame
    -- (Heartbeat) apenas para o Roblox aplicar a mudanca no personagem antes de clonar. Janela recolhida/menu oculto: nao faz nada.
    local pending = false
    refreshLivePreview = function()
        if pending then return end
        pending = true
        task.defer(function()
            RunService.Heartbeat:Wait()
            -- v3.3: durante um apply completo o personagem esta pela metade (resetModel -> graft). Espera acabar (max 30s).
            local t0 = os.clock()
            while applying and os.clock() - t0 < 30 do RunService.Heartbeat:Wait() end
            local waited = os.clock() - t0
            pending = false
            if not open or not root.Visible or not panel.Parent then return end
            local t1 = os.clock()
            local okb, err = pcall(build)
            if not okb then say("Preview falhou: " .. tostring(err)) end
            if XT.pvDebug then
                print(("[CAT preview] rebuild %.0f ms (esperou apply %.0f ms) espelho=%s ok=%s"):format(
                    (os.clock() - t1) * 1000, waited * 1000, tostring(XT.previewLive), tostring(okb)))
            end
        end)
    end

    -- v5.19: ATUALIZACAO INCREMENTAL do preview. Quando so acessorios/roupas mudaram, NAO clona o personagem de novo:
    -- tira do clone os itens que sairam, clona so os que entraram e liga ao espelho ao vivo. Devolve false se nao deu
    -- (sem espelho, personagem diferente, estrutura estranha) e quem chamou reconstroi tudo como antes.
    XT.pv.patch = function()
        local _, char = getHum()
        local m = XT.pv.mirror
        if not (model and model.Parent and m and char and char.Parent and XT.pv.watched == char) then return false end
        local keep, accMap, dead = {}, {}, {}
        for _, p in ipairs(m.parts) do
            local cacc = p.clone:FindFirstAncestorWhichIsA("Accessory")
            if cacc and cacc.Parent == model then
                if not dead[cacc] then
                    local lacc = p.live:FindFirstAncestorWhichIsA("Accessory")
                    if lacc and lacc.Parent == char then
                        accMap[lacc] = cacc
                        keep[#keep + 1] = p
                    else
                        dead[cacc] = true
                        cacc:Destroy()   -- o item saiu do personagem
                    end
                end
            else
                keep[#keep + 1] = p      -- corpo e o resto ficam como estao
            end
        end
        -- itens que entraram: clona so cada um deles
        for _, acc in ipairs(char:GetChildren()) do
            if acc:IsA("Accessory") and not accMap[acc] then
                local ok, cl = pcall(function() return acc:Clone() end)
                if not ok or not cl then return false end
                local novos = {}
                local function mp(a, b)
                    if a.ClassName ~= b.ClassName or a.Name ~= b.Name then return false end
                    if a:IsA("BasePart") then novos[#novos + 1] = { live = a, clone = b } end
                    local ca, cb = a:GetChildren(), b:GetChildren()
                    if #ca ~= #cb then return false end
                    for i = 1, #ca do
                        if not mp(ca[i], cb[i]) then return false end
                    end
                    return true
                end
                if not mp(acc, cl) then cl:Destroy() return false end
                for _, d in ipairs(cl:GetDescendants()) do
                    if d:IsA("BaseScript") then d:Destroy()
                    elseif d:IsA("BasePart") then d.Anchored = true end
                end
                cl.Parent = model
                for _, p in ipairs(novos) do keep[#keep + 1] = p end
            end
        end
        -- roupas Classic: poucas e baratas, troca direto
        for _, class in pairs(XT.CLOTH) do
            for _, c in ipairs(model:GetChildren()) do
                if c:IsA(class) then c:Destroy() end
            end
            for _, c in ipairs(char:GetChildren()) do
                if c:IsA(class) then
                    local ok, cl = pcall(function() return c:Clone() end)
                    if ok and cl then cl.Parent = model end
                end
            end
        end
        m.parts = keep
        pcall(XT.pv.sync, m)   -- ja nasce na posicao certa
        return true
    end

    XT.pv.refreshAcc = function()
        task.defer(function()
            task.wait(0.25)   -- espera o Roblox soldar os itens novos no personagem
            if not open or not root.Visible or not panel.Parent then return end
            if applying then refreshLivePreview() return end   -- veio outro apply: o refresh normal espera acabar
            local ok, done = pcall(XT.pv.patch)
            if not ok or not done then refreshLivePreview() end
        end)
    end

    -- v3.3: ESPELHO AO VIVO. Enquanto o painel esta aberto e visivel, copia a pose (CFrame relativo ao HumanoidRootPart),
    -- Color, Transparency e Size de cada peca viva para o clone. Sem Clone/solveRig por mudanca: cor, slider de tom,
    -- animacao (idle/walk/...) e escala de acessorio aparecem no mesmo frame. Estrutura (peca nova/removida) reconstroi.
    XT.pv.sync = function(m)
        local liveRoot = m.root
        if not liveRoot.Parent then return false end
        local inv = liveRoot.CFrame:Inverse()
        local alive = true
        for _, p in ipairs(m.parts) do
            local lp, cp = p.live, p.clone
            if lp.Parent then
                cp.CFrame = inv * lp.CFrame
                if cp.Color ~= lp.Color then cp.Color = lp.Color end
                if cp.Transparency ~= lp.Transparency then cp.Transparency = lp.Transparency end
                if cp.Size ~= lp.Size then cp.Size = lp.Size end
            else
                alive = false
            end
        end
        return alive
    end
    track(RunService.RenderStepped:Connect(function()
        local m = XT.pv.mirror
        if not m or not open or not vp.Visible or not root.Visible then return end
        if not XT.pv.sync(m) and not applying and not XT.incrBusy then
            -- peca viva sumiu fora de um apply (jogo mexeu no personagem): reconstroi
            if XT.pvDebug then print("[CAT preview] peca viva sumiu fora do apply -> rebuild") end
            XT.pv.mirror, XT.previewLive = nil, false
            refreshLivePreview()
        end
    end))

    -- v3.5: ATUALIZAR PREVIEW = o mesmo que fechar e abrir: descarta clone, espelho e watcher e reconstroi do zero.
    -- Zera `pending` para funcionar mesmo se um refresh anterior travou.
    refBtn.MouseButton1Click:Connect(function()
        XT.pv.mirror, XT.previewLive, XT.pv.watched = nil, false, nil
        XT.pv.rebuildTok += 1
        if model then model:Destroy() model = nil end
        tw(refIcon, 0.45, { Rotation = refIcon.Rotation + 360 })
        say("Atualizando...")
        pending = false
        refreshLivePreview()
    end)

    togBtn.MouseButton1Click:Connect(function()
        open = not open
        arrow.Rotation = open and 180 or 0
        vp.Visible = open
        grip.Visible = open
        tw(panel, 0.25, { Size = UDim2.fromOffset(pw, open and ph or HEAD_H) })
        if open then refreshLivePreview() end
    end)

    -- mover (cabecalho), girar (viewport), redimensionar (alca)
    local function isPress(i)
        return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
    end
    local movingWin, rotating, resizing = false, false, false
    local winStart, ptrStart, sizeStart = Vector2.zero, Vector2.zero, Vector2.zero
    head.InputBegan:Connect(function(i)
        if not isPress(i) then return end
        local sc = math.max(rootScale.Scale, 0.01)
        movingWin = true
        winStart = (panel.AbsolutePosition - root.AbsolutePosition) / sc
        ptrStart = XT.pt(i)   -- v5.9: pixel do host (tela ou canvas 3D)
    end)
    vp.InputBegan:Connect(function(i)
        if isPress(i) then rotating = true end
    end)
    grip.InputBegan:Connect(function(i)
        if not isPress(i) then return end
        resizing = true
        sizeStart = Vector2.new(pw, ph)
        ptrStart = XT.pt(i)
    end)
    track(UIS.InputChanged:Connect(function(i)
        if i.UserInputType ~= Enum.UserInputType.MouseMovement and i.UserInputType ~= Enum.UserInputType.Touch then return end
        local sc = math.max(rootScale.Scale, 0.01)
        if movingWin then
            local d = (XT.pt(i) - ptrStart) / sc
            local maxX = (root.AbsoluteSize.X - panel.AbsoluteSize.X) / sc
            local maxY = (root.AbsoluteSize.Y - panel.AbsoluteSize.Y) / sc
            panel.Position = UDim2.fromOffset(
                math.clamp(winStart.X + d.X, 0, math.max(maxX, 0)),
                math.clamp(winStart.Y + d.Y, 0, math.max(maxY, 0)))
        elseif resizing then
            local d = (XT.pt(i) - ptrStart) / sc
            local off = (panel.AbsolutePosition - root.AbsolutePosition) / sc
            local limW = math.max(MIN_W, math.min(MAX_W, root.AbsoluteSize.X / sc - off.X))
            local limH = math.max(MIN_H, math.min(MAX_H, root.AbsoluteSize.Y / sc - off.Y))
            pw = math.clamp(sizeStart.X + d.X, MIN_W, limW)
            ph = math.clamp(sizeStart.Y + d.Y, MIN_H, limH)
            panel.Size = UDim2.fromOffset(pw, ph)
        elseif rotating then
            yaw += i.Delta.X * 0.012
            aim()
        end
    end))
    track(UIS.InputEnded:Connect(function(i)
        if isPress(i) then movingWin, rotating, resizing = false, false, false end
    end))
end

local function sanitize(n) return (n:gsub("[^%w _%-]", ""):sub(1, 40)) end

local function readPreset(name)
    local ok, data = pcall(function() return HttpService:JSONDecode(readfile(PRESETS .. "/" .. name .. ".json")) end)
    if ok and type(data) == "table" and type(data.state) == "table" then
        local st = data.state
        st.acc = st.acc or {} st.prop = st.prop or {} st.emotes = st.emotes or {} st.colors = st.colors or {} st.scale = st.scale or {}
        st.accEdit = XT.cleanAccEdit(st.accEdit)
        return st
    end
end

local refreshPresets
local function presetCard(name)
    local card = mk("Frame", { Size = UDim2.new(1, -8, 0, 84), BackgroundColor3 = C.card }, presetList) corner(card, 12) lip(card, 5)
    local cpop = mk("UIScale", { Scale = 0 }, card)
    tw(cpop, 0.4, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out, #presetList:GetChildren() * 0.04)
    mk("TextLabel", {
        Text = name, Size = UDim2.new(1, -20, 0, 28), Position = UDim2.fromOffset(10, 4), BackgroundTransparency = 1,
        TextColor3 = C.text, Font = Enum.Font.GothamMedium, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, card)
    local useBtn = button(equippedPreset == name and "Desequipar" or "Usar", card, UDim2.new(1 / 3, -8, 0, 34), UDim2.new(0, 6, 0, 38), equippedPreset == name and C.btn or C.accent)
    useBtn.TextSize = 12
    useBtn.MouseButton1Click:Connect(function()
        if equippedPreset == name then
            unequipAll()
            notify("Skin desequipada.")
        else
            local st = readPreset(name)
            if not st then notify("Preset ilegível.") return end
            state = deepcopy(st)
            active = true
            equippedPreset = name
            scheduleApply()
            notify("Skin equipada: " .. name)
        end
        refreshPresets()
    end)

    -- ATUALIZAR: 2 toques para confirmar; sobrescreve a skin salva com o que esta equipado agora e refaz o preview
    local updBtn = button("Atualizar", card, UDim2.new(1 / 3, -8, 0, 34), UDim2.new(1 / 3, 2, 0, 38), C.good)
    updBtn.TextSize = 12
    local ustage, utok = 0, 0
    updBtn.MouseButton1Click:Connect(function()
        ustage += 1
        utok += 1
        local my = utok
        if ustage == 1 then
            updBtn.Text = "Atualizar? (1/2)"
            tw(updBtn, 0.2, { BackgroundColor3 = Color3.fromRGB(255, 190, 50) })
        else
            ustage = 0
            local nothing = next(state.acc) == nil and next(state.prop) == nil and next(state.colors) == nil and next(state.scale or {}) == nil
            if nothing then
                updBtn.Text = "Atualizar"
                tw(updBtn, 0.2, { BackgroundColor3 = C.good })
                notify("Nada equipado para salvar. Equipe a skin primeiro.")
                return
            end
            local snap = deepcopy(state)
            local ok, err = pcall(function()
                writefile(PRESETS .. "/" .. name .. ".json", HttpService:JSONEncode({ name = name, version = 1, state = snap }))
            end)
            if not ok then notify("Erro ao atualizar: " .. tostring(err)) return end
            equippedPreset = name
            notify("Skin atualizada: " .. name)
            refreshPresets()
            return
        end
        task.delay(4, function()
            if my == utok and updBtn.Parent then
                ustage = 0
                updBtn.Text = "Atualizar"
                tw(updBtn, 0.25, { BackgroundColor3 = C.good })
            end
        end)
    end)

    local delBtn = button("Deletar", card, UDim2.new(1 / 3, -8, 0, 34), UDim2.new(2 / 3, 2, 0, 38), C.bad)
    delBtn.TextSize = 12
    local stage, tok = 0, 0
    delBtn.MouseButton1Click:Connect(function()
        stage += 1
        tok += 1
        local my = tok
        if stage == 1 then
            delBtn.Text = "Certeza? (1/2)"
            tw(delBtn, 0.2, { BackgroundColor3 = Color3.fromRGB(255, 140, 50) })
        elseif stage == 2 then
            delBtn.Text = "APAGAR? (2/2)"
            tw(delBtn, 0.2, { BackgroundColor3 = Color3.fromRGB(190, 20, 40) })
        else
            pcall(function() delfile(PRESETS .. "/" .. name .. ".json") end)
            if equippedPreset == name then unequipAll() end
            notify("Preset apagado: " .. name)
            refreshPresets()
            return
        end
        task.delay(4, function()
            if my == tok and delBtn.Parent then stage = 0 delBtn.Text = "Deletar" tw(delBtn, 0.25, { BackgroundColor3 = C.bad }) end
        end)
    end)
end

refreshPresets = function()
    for _, c in ipairs(presetList:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
    if not FS_OK then
        label("Executor sem funções de arquivo (writefile/readfile/listfiles/delfile/isfolder/makefolder).", presetList, UDim2.new(1, 0, 0, 50), nil, 14, C.bad)
        return
    end
    local ok, files = pcall(function() return listfiles(PRESETS) end)
    if not ok then return end
    local names = {}
    for _, f in ipairs(files) do
        local n = tostring(f):match("([^/\\]+)%.json$")
        if n then names[#names + 1] = n end
    end
    table.sort(names)
    for _, n in ipairs(names) do presetCard(n) end
end
XT.refreshPresets = refreshPresets

saveBtn.MouseButton1Click:Connect(function()
    if not FS_OK then notify("Sem funções de arquivo neste executor.") return end
    local name = sanitize(nameBox.Text)
    if name == "" then notify("Dê um nome para a skin.") return end
    local snap = deepcopy(state)
    local ok, err = pcall(function()
        writefile(PRESETS .. "/" .. name .. ".json", HttpService:JSONEncode({ name = name, version = 1, state = snap }))
    end)
    if not ok then notify("Erro ao salvar: " .. tostring(err)) return end
    refreshPresets()
    notify("Skin salva: " .. name)
end)

---------------------------------------------------------------- abas / categorias
local catBtns = {}
---------------------------------------------------------------- PELE (cores do corpo)
local skinFrame, skinRefresh  -- (limite de 200 locals do Luau: o resto fica dentro de uma funcao)
do
local function buildSkin()
-- Paleta no estilo do Avatar Editor + slider de tom (claro <-> escuro) + modo avancado (cor por parte)
local SKIN_PALETTE = {
    {255,237,223},{249,215,190},{245,205,169},{234,184,146},{224,172,125},{204,142,105},{198,134,66},
    {174,122,89},{160,95,53},{124,92,70},{105,64,40},{85,52,36},{59,37,26},
    {242,243,243},{163,162,165},{99,95,98},{27,42,53},{196,40,28},{218,133,65},{245,205,48},
    {164,189,71},{75,151,75},{4,175,236},{13,105,172},{107,50,124},{255,102,204},{215,197,154},
    {18,238,212},{255,152,220},{180,128,255},{255,89,89},{255,170,0},
}
local SKIN_PARTS = {
    { "ALL", "Todas" }, { "HeadColor", "Cabeça" }, { "TorsoColor", "Torso" }, { "LeftArmColor", "Braço Esq." },
    { "RightArmColor", "Braço Dir." }, { "LeftLegColor", "Perna Esq." }, { "RightLegColor", "Perna Dir." },
}
local skinAdv, skinTarget = false, "ALL"
local skinBase, skinTone = {}, {}

skinFrame = mk("ScrollingFrame", {
    Size = UDim2.new(1, -16, 1, -(SEARCH_BOTTOM + 24)),
    Position = UDim2.fromOffset(8, SEARCH_BOTTOM),
    BackgroundTransparency = 1, BorderSizePixel = 0,
    ScrollBarThickness = 4, CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false,
}, main)
mk("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, skinFrame)
mk("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingRight = UDim.new(0, 8) }, skinFrame)

local function toneColor(base, t)
    if t < 0.5 then return base:Lerp(Color3.new(1, 1, 1), (0.5 - t) * 1.2) end
    return base:Lerp(Color3.new(0, 0, 0), (t - 0.5) * 1.2)
end
local function toHex(c)
    return ("#%02X%02X%02X"):format(math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
end
local function keysFor(target)
    if target == "ALL" then return COLOR_KEYS end
    return { target }
end
-- cor atual de uma parte: estado -> BodyColors do personagem -> cinza
local function currentColor(k)
    local c = state.colors[k]
    if c then return Color3.new(c[1], c[2], c[3]) end
    local _, char = getHum()
    local bc = char and char:FindFirstChildOfClass("BodyColors")
    if bc then
        local ok, v = pcall(function() return bc[k .. "3"] end)
        if ok and typeof(v) == "Color3" then return v end
    end
    return Color3.fromRGB(163, 162, 165)
end
local function targetKey() return skinTarget == "ALL" and "TorsoColor" or skinTarget end
local function currentBaseTone()
    local k = targetKey()
    return skinBase[k] or currentColor(k), skinTone[k] or 0.5
end

-- aplica so as cores (leve, sem refazer o avatar inteiro); o estado guarda p/ respawn e presets
local function applyColorsFast()
    local _, char = getHum()
    if not char then return end
    pcall(function()
        local bc = char:FindFirstChildOfClass("BodyColors") or Instance.new("BodyColors", char)
        for _, k in ipairs(COLOR_KEYS) do
            local c = state.colors[k]
            if c then bc[k .. "3"] = Color3.new(c[1], c[2], c[3]) end
        end
    end)
    if refreshLivePreview and not XT.previewLive then refreshLivePreview() end
end
local function setSkin(target, base, tone)
    for _, k in ipairs(keysFor(target)) do
        skinBase[k], skinTone[k] = base, tone
        local c = toneColor(base, tone)
        state.colors[k] = { c.R, c.G, c.B }
    end
    active = true
    applyColorsFast()
    if skinRefresh then skinRefresh() end
end

-- cabecalho
local skinHead = mk("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, LayoutOrder = 1 }, skinFrame)
label("Tom de pele", skinHead, UDim2.fromOffset(150, 40), UDim2.fromOffset(2, 0), 17, C.accent).Font = Enum.Font.GothamBold
local advBtn = button("Modo avançado: OFF", skinHead, UDim2.fromOffset(170, 34), UDim2.fromOffset(154, 3), C.btn)
local skinResetBtn = button("Cor original", skinHead, UDim2.fromOffset(110, 34), UDim2.new(1, -114, 0, 3), C.bad)

-- partes (so no modo avancado)
local partsRow = mk("ScrollingFrame", {
    Size = UDim2.new(1, 0, 0, 44), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, LayoutOrder = 2,
    CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollingDirection = Enum.ScrollingDirection.X, Visible = false,
}, skinFrame)
mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), VerticalAlignment = Enum.VerticalAlignment.Center }, partsRow)
local partChips = {}
for _, p in ipairs(SKIN_PARTS) do
    local key = p[1]
    local b = button(p[2], partsRow, UDim2.fromOffset(#p[2] * 9 + 34, 36), nil, C.btn, function()
        skinTarget = key
        skinRefresh()
    end)
    local st = mk("UIStroke", { Color = C.text, Thickness = 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b)
    partChips[key] = { btn = b, stroke = st }
end

-- paleta
local palFrame = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 3 }, skinFrame)
mk("UIGridLayout", { CellSize = UDim2.fromOffset(42, 42), CellPadding = UDim2.fromOffset(7, 7) }, palFrame)
local swatches = {}
for _, rgb in ipairs(SKIN_PALETTE) do
    local col = Color3.fromRGB(rgb[1], rgb[2], rgb[3])
    local sw = mk("TextButton", { Text = "", BackgroundColor3 = col, AutoButtonColor = false }, palFrame)
    corner(sw, 10)
    local stroke = mk("UIStroke", { Color = C.text, Thickness = 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, sw)
    sw.MouseButton1Click:Connect(function() setSkin(skinTarget, col, 0.5) end)
    swatches[#swatches + 1] = { col = col, stroke = stroke }
end

-- slider de tom + hex
local slideSec = mk("Frame", { Size = UDim2.new(1, 0, 0, 120), BackgroundTransparency = 1, LayoutOrder = 4 }, skinFrame)
label("Tom (arraste: mais claro ou mais escuro)", slideSec, UDim2.new(1, 0, 0, 20), UDim2.fromOffset(2, 0), 14, C.dim)
local bar = mk("Frame", { Size = UDim2.new(1, -150, 0, 26), Position = UDim2.fromOffset(2, 28), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Active = true }, slideSec)
corner(bar, 13)
local barGrad = mk("UIGradient", {}, bar)
local knob = mk("Frame", { Size = UDim2.fromOffset(20, 36), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = C.text, BorderSizePixel = 0 }, bar)
corner(knob, 8)
mk("UIStroke", { Color = Color3.fromRGB(10, 11, 26), Thickness = 2 }, knob)
local preview = mk("Frame", { Size = UDim2.fromOffset(120, 54), Position = UDim2.new(1, -124, 0, 14), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0 }, slideSec)
corner(preview, 12)
local hexLbl = label("", preview, UDim2.fromScale(1, 1), nil, 14, C.text, Enum.TextXAlignment.Center)
hexLbl.Font = Enum.Font.GothamBold
mk("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 1, Transparency = 0.6 }, hexLbl)
local hexBox = mk("TextBox", {
    PlaceholderText = "#RRGGBB (cor personalizada)", Text = "", Size = UDim2.fromOffset(230, 36), Position = UDim2.fromOffset(2, 72),
    BackgroundColor3 = C.card, TextColor3 = C.text, PlaceholderColor3 = C.dim, Font = Enum.Font.Gotham, TextSize = 14, ClearTextOnFocus = false,
}, slideSec) corner(hexBox, 8)

local dragging = false
local function slideTo(x)
    local w = bar.AbsoluteSize.X
    if w <= 0 then return end
    local t = math.clamp((x - bar.AbsolutePosition.X) / w, 0, 1)
    local base = currentBaseTone()
    setSkin(skinTarget, base, t)
end
bar.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        skinFrame.ScrollingEnabled = false
        slideTo(XT.pt(i).X)
    end
end)
track(UIS.InputChanged:Connect(function(i)
    if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        slideTo(XT.pt(i).X)
    end
end))
track(UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging = false
        skinFrame.ScrollingEnabled = true
    end
end))
hexBox.FocusLost:Connect(function()
    local h = hexBox.Text:match("#?(%x%x%x%x%x%x)")
    if not h then notify("Use o formato #RRGGBB") return end
    local c = Color3.fromRGB(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16))
    setSkin(skinTarget, c, 0.5)
end)

advBtn.MouseButton1Click:Connect(function()
    skinAdv = not skinAdv
    if not skinAdv then skinTarget = "ALL" end
    skinRefresh()
end)
skinResetBtn.MouseButton1Click:Connect(function()
    state.colors = {}
    skinBase, skinTone = {}, {}
    local _, char = getHum()
    if char and orig and orig.colors then
        pcall(function()
            local bc = char:FindFirstChildOfClass("BodyColors")
            if bc then bc:Destroy() end
            orig.colors:Clone().Parent = char
        end)
    end
    notify("Cor original restaurada.")
    skinRefresh()
end)

skinRefresh = function()
    advBtn.Text = "Modo avançado: " .. (skinAdv and "ON" or "OFF")
    tw(advBtn, 0.2, { BackgroundColor3 = skinAdv and C.good or C.btn })
    partsRow.Visible = skinAdv
    for key, ch in pairs(partChips) do
        ch.stroke.Thickness = (key == skinTarget) and 3 or 0
        ch.btn.BackgroundColor3 = (key == "ALL") and C.accent or currentColor(key)
        local c = ch.btn.BackgroundColor3
        ch.btn.TextColor3 = ((c.R + c.G + c.B) / 3 > 0.55) and Color3.fromRGB(20, 22, 44) or C.text
    end
    local base, tone = currentBaseTone()
    barGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, toneColor(base, 0)),
        ColorSequenceKeypoint.new(0.5, base),
        ColorSequenceKeypoint.new(1, toneColor(base, 1)),
    })
    knob.Position = UDim2.fromScale(tone, 0.5)
    local cur = toneColor(base, tone)
    preview.BackgroundColor3 = cur
    hexLbl.Text = toHex(cur)
    hexLbl.TextColor3 = ((cur.R + cur.G + cur.B) / 3 > 0.55) and Color3.fromRGB(20, 22, 44) or C.text
    for _, s in ipairs(swatches) do
        local d = math.abs(s.col.R - base.R) + math.abs(s.col.G - base.G) + math.abs(s.col.B - base.B)
        s.stroke.Thickness = (d < 0.01) and 3 or 0
    end
end


end
buildSkin()
end

---------------------------------------------------------------- CONSTRUIR (escala do corpo, estilo Avatar Editor do Roblox)
-- Nenhum local novo de topo: tudo roda dentro de uma funcao (XT.buildBody) por causa do limite de 200 locals do Luau.
XT.buildBody = function()
-- true  = faixas padrao do Avatar Editor (altura 0.9-1.05, largura/profundidade 0.7-1, cabeca 0.95-1).
-- false = faixas largas 0.5-1.5 (as que este script usava antes); o ponto padrao fica no centro do quadrado.
local ROBLOX_LIMITS = true
-- true = a profundidade acompanha a largura (o quadrado so tem 2 eixos, como no Avatar Editor).
local LINK_DEPTH_TO_WIDTH = true

local BUILD_RANGE = ROBLOX_LIMITS and {
    Height     = { min = 0.9,  max = 1.05, def = 1 },
    Width      = { min = 0.7,  max = 1,    def = 1 },
    Depth      = { min = 0.7,  max = 1,    def = 1 },
    Head       = { min = 0.95, max = 1,    def = 1 },
    BodyType   = { min = 0,    max = 1,    def = 0 },
    Proportion = { min = 0,    max = 1,    def = 0 },
} or {
    Height     = { min = 0.5, max = 1.5, def = 1 },
    Width      = { min = 0.5, max = 1.5, def = 1 },
    Depth      = { min = 0.5, max = 1.5, def = 1 },
    Head       = { min = 0.5, max = 1.5, def = 1 },
    BodyType   = { min = 0,   max = 1,   def = 0 },
    Proportion = { min = 0,   max = 1,   def = 0 },
}

local PAD_W_TRI, PAD_H_TRI = 280, 220
local PAD_SIZE_SQ = 220
local PAD_TOP = 46          -- espaco acima da area para os icones de cima
local PAD_BOTTOM = 50       -- espaco abaixo da area para os icones de baixo

local frame = mk("ScrollingFrame", {
    Size = UDim2.new(1, -16, 1, -(SEARCH_BOTTOM + 24)),
    Position = UDim2.fromOffset(8, SEARCH_BOTTOM),
    BackgroundTransparency = 1, BorderSizePixel = 0,
    ScrollBarThickness = 4, CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false,
}, main)
mk("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, frame)
mk("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 10), PaddingRight = UDim.new(0, 8) }, frame)
XT.buildFrame = frame

local order = 0
local function nextOrder() order += 1 return order end
local refreshers = {}   -- [chave] = função que relê state.scale e redesenha o controle
local dragFn = nil      -- função do controle que está sendo arrastado (recebe a posição do ponteiro)

local function currentValue(key)
    local r = BUILD_RANGE[key]
    local sv = state.scale and state.scale[key]
    if XT.scaleOk(key, sv) then return sv end
    local ov = orig and orig.scale and orig.scale[key]
    if XT.scaleOk(key, ov) then return ov end
    return r.def
end

local function setScale(key, v)
    if not XT.scaleOk(key, v) then return end
    state.scale = state.scale or {}
    state.scale[key] = v
end

local function commit()
    active = true
    scheduleApply()
end

local function addTitle(text)
    local h = label(text, frame, UDim2.new(1, 0, 0, 30), nil, 17, C.text)
    h.Font = Enum.Font.GothamBold
    h.LayoutOrder = nextOrder()
    return h
end

-- silhueta desenhada com Frames (cabeça + tronco + pernas), como os ícones dos cantos do Avatar Editor
local function figure(parent, pos, bw, bh)
    local hd = 9
    local box = mk("Frame", {
        Size = UDim2.fromOffset(bw, bh + hd + 2), AnchorPoint = Vector2.new(0.5, 0.5), Position = pos,
        BackgroundTransparency = 1, Active = false,
    }, parent)
    local head = mk("Frame", {
        Size = UDim2.fromOffset(hd, hd), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 0),
        BackgroundColor3 = C.text, BorderSizePixel = 0, Active = false,
    }, box) corner(head, hd / 2)
    local torsoH = math.max(4, bh * 0.55)
    local torso = mk("Frame", {
        Size = UDim2.new(1, 0, 0, torsoH), Position = UDim2.fromOffset(0, hd + 2),
        BackgroundColor3 = C.text, BorderSizePixel = 0, Active = false,
    }, box) corner(torso, 3)
    local legW = math.max(2, bw * 0.4)
    local legH = math.max(2, bh - torsoH)
    for s = 0, 1 do
        mk("Frame", {
            Size = UDim2.fromOffset(legW, legH), Position = UDim2.fromOffset(s == 0 and 0 or (bw - legW), hd + 2 + torsoH + 1),
            BackgroundColor3 = C.text, BorderSizePixel = 0, Active = false,
        }, box)
    end
    return box
end

local function makeKnob(parent, size)
    local k = mk("Frame", {
        Size = UDim2.fromOffset(size, size), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        BackgroundColor3 = C.text, BorderSizePixel = 0, ZIndex = 5, Active = false,
    }, parent) corner(k, size / 2)
    mk("UIStroke", { Color = Color3.fromRGB(10, 11, 26), Thickness = 2 }, k)
    return k
end

-- area de arraste: fn(nx, ny) recebe a posição normalizada (0..1) dentro da area
local function bindDrag(area, fn)
    local function go(pos)
        local sz, ap = area.AbsoluteSize, area.AbsolutePosition
        if sz.X <= 0 or sz.Y <= 0 then return end
        fn(math.clamp((pos.X - ap.X) / sz.X, 0, 1), math.clamp((pos.Y - ap.Y) / sz.Y, 0, 1))
    end
    area.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragFn = go
            frame.ScrollingEnabled = false
            go(XT.pt(i))
        end
    end)
end

local function addArea(w, h)
    local holder = mk("Frame", {
        Size = UDim2.new(1, 0, 0, PAD_TOP + h + PAD_BOTTOM), BackgroundTransparency = 1, LayoutOrder = nextOrder(),
    }, frame)
    local area = mk("Frame", {
        Size = UDim2.fromOffset(w, h), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, PAD_TOP),
        BackgroundTransparency = 1, BorderSizePixel = 0, Active = true,
    }, holder)
    return area
end

---------------- Tipo de corpo: triângulo (embaixo = Clássico; em cima, esquerda = Esguio, direita = Normal)
-- BodyTypeScale = 1 - y (0 no vértice de baixo, 1 na borda de cima); BodyProportionScale = 1 - t (t = 0 na esquerda, 1 na direita da linha).
-- Isto foi deduzido das capturas de tela: se o preview mostrar o lado invertido, troque `1 - t` por `t` nas duas funções.
local function triToValues(nx, ny)
    local xl, xr = 0.5 * ny, 1 - 0.5 * ny
    local bodyType = 1 - ny
    if xr - xl < 0.04 then return bodyType, nil end   -- perto do vértice a proporção não tem efeito: mantém a atual
    local t = math.clamp((nx - xl) / (xr - xl), 0, 1)
    return bodyType, 1 - t
end
local function triToNorm(bodyType, proportion)
    local ny = 1 - bodyType
    local xl, xr = 0.5 * ny, 1 - 0.5 * ny
    return xl + (1 - proportion) * (xr - xl), ny
end

addTitle("Tipo de corpo")
do
    local area = addArea(PAD_W_TRI, PAD_H_TRI)
    local N = 56
    for i = 0, N - 1 do
        local ym = (i + 0.5) / N
        mk("Frame", {
            Size = UDim2.new(1 - ym, 0, 1 / N, 1), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, i / N, 0),
            BackgroundColor3 = C.card, BorderSizePixel = 0, Active = false,
        }, area)
    end
    figure(area, UDim2.new(0, -26, 0, 16), 10, 22)    -- esguio
    figure(area, UDim2.new(1, 28, 0, 16), 18, 20)     -- normal
    figure(area, UDim2.new(0.5, 0, 1, 30), 14, 12)    -- clássico
    local knob = makeKnob(area, 28)
    local function redraw()
        local nx, ny = triToNorm(currentValue("BodyType"), currentValue("Proportion"))
        knob.Position = UDim2.fromScale(nx, ny)
    end
    redraw()
    refreshers.tri = redraw
    bindDrag(area, function(nx, ny)
        local bt, pr = triToValues(nx, ny)
        setScale("BodyType", bt)
        setScale("Proportion", pr or currentValue("Proportion"))
        redraw()
        commit()
    end)
end

---------------- Tamanho do corpo: quadrado (x = largura, y = altura; em cima = alto, à direita = largo)
addTitle("Tamanho do corpo")
do
    local area = addArea(PAD_SIZE_SQ, PAD_SIZE_SQ)
    area.BackgroundTransparency = 0
    area.BackgroundColor3 = C.card
    corner(area, 10)
    figure(area, UDim2.new(0.5, 0, 0, -26), 9, 24)        -- alto
    figure(area, UDim2.new(0.5, 0, 1, 28), 16, 11)        -- baixo
    figure(area, UDim2.new(0, -24, 0.5, 0), 8, 16)        -- fino
    figure(area, UDim2.new(1, 28, 0.5, 0), 20, 16)        -- largo
    local knob = makeKnob(area, 28)
    local rW, rH = BUILD_RANGE.Width, BUILD_RANGE.Height
    local function redraw()
        local nx = math.clamp((currentValue("Width") - rW.min) / (rW.max - rW.min), 0, 1)
        local ny = 1 - math.clamp((currentValue("Height") - rH.min) / (rH.max - rH.min), 0, 1)
        knob.Position = UDim2.fromScale(nx, ny)
    end
    redraw()
    refreshers.size = redraw
    bindDrag(area, function(nx, ny)
        local w = rW.min + nx * (rW.max - rW.min)
        setScale("Width", w)
        setScale("Height", rH.min + (1 - ny) * (rH.max - rH.min))
        if LINK_DEPTH_TO_WIDTH then setScale("Depth", w) end
        redraw()
        commit()
    end)
end

---------------- Tamanho da cabeça: barra única
addTitle("Tamanho da cabeça")
do
    local r = BUILD_RANGE.Head
    local row = mk("Frame", { Size = UDim2.new(1, 0, 0, 44), BackgroundTransparency = 1, LayoutOrder = nextOrder() }, frame)
    local trk = mk("Frame", {
        Size = UDim2.new(1, -28, 0, 16), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 14, 0.5, 0),
        BackgroundColor3 = C.card, BorderSizePixel = 0, Active = true,
    }, row) corner(trk, 8)
    local fill = mk("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.text, BorderSizePixel = 0, Active = false }, trk) corner(fill, 8)
    local knob = makeKnob(trk, 26)
    local function redraw()
        local t = math.clamp((currentValue("Head") - r.min) / (r.max - r.min), 0, 1)
        fill.Size = UDim2.fromScale(t, 1)
        knob.Position = UDim2.fromScale(t, 0.5)
    end
    redraw()
    refreshers.head = redraw
    bindDrag(trk, function(nx)
        setScale("Head", r.min + nx * (r.max - r.min))
        redraw()
        commit()
    end)
end

---------------- R6/R15: mostra o rig atual do personagem (o client não consegue trocar o rig)
addTitle("R6/R15")
do
    local row = mk("Frame", { Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1, LayoutOrder = nextOrder() }, frame)
    local seg = mk("Frame", {
        Size = UDim2.fromOffset(150, 36), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0),
        BackgroundColor3 = C.card, BorderSizePixel = 0,
    }, row) corner(seg, 18)
    local segBtns = {}
    for i, name in ipairs({ "R6", "R15" }) do
        local b = mk("TextButton", {
            Text = name, Size = UDim2.new(0.5, -4, 1, -8), Position = UDim2.new((i - 1) * 0.5, i == 1 and 4 or 0, 0, 4),
            BackgroundColor3 = C.btn, BackgroundTransparency = 1, BorderSizePixel = 0, AutoButtonColor = false,
            TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 14,
        }, seg) corner(b, 14)
        segBtns[name] = b
        b.MouseButton1Click:Connect(function()
            local hum = getHum()
            local cur = hum and (hum.RigType == Enum.HumanoidRigType.R6 and "R6" or "R15")
            if cur ~= name then notify("O rig (R6/R15) é definido pelo jogo: o client não consegue trocar.") end
        end)
    end
    refreshers.rig = function()
        local hum = getHum()
        local cur = hum and (hum.RigType == Enum.HumanoidRigType.R6 and "R6" or "R15")
        for name, b in pairs(segBtns) do b.BackgroundTransparency = (name == cur) and 0 or 1 end
    end
    refreshers.rig()

    -- v5.2: VERIFICADOR DE RIG. Mostra se o rig, o Animate e cada animacao (parado/andar/correr...) combinam.
    local row2 = mk("Frame", { Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1, LayoutOrder = nextOrder() }, frame)
    local chkBtn = button("Verificar rig", row2, UDim2.new(0.5, -3, 1, 0), UDim2.fromOffset(0, 0), C.accent)
    local fixBtn = button("Reparar animação", row2, UDim2.new(0.5, -3, 1, 0), UDim2.new(0.5, 3, 0, 0), C.good)
    local rep = mk("TextLabel", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
        TextColor3 = C.dim, Font = Enum.Font.Gotham, TextSize = 12, TextWrapped = true, RichText = true,
        TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
        Text = "Boneco sem animação? Toque em Verificar rig para ver se o rig (R6/R15) combina com as animações da skin.",
        LayoutOrder = nextOrder(),
    }, frame)
    local LV = { ok = "rgb(120,220,140)", warn = "rgb(255,205,60)", bad = "rgb(255,110,110)" }
    local MARK = { ok = "✔ ", warn = "! ", bad = "✘ " }
    local busy = false
    local function runCheck()
        if busy then return end
        busy = true
        rep.Text = "Verificando..."
        task.spawn(function()
            local ok, L, bad = pcall(XT.rigCheck)
            busy = false
            if not ok then rep.Text = "Erro no verificador: " .. tostring(L) return end
            local out = {}
            for _, ln in ipairs(L) do
                local t = ln[1]:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
                out[#out + 1] = ('<font color="%s">%s%s</font>'):format(LV[ln[2]] or LV.ok, MARK[ln[2]] or "", t)
                print("[CAT rig] " .. ln[1])
            end
            out[#out + 1] = bad == 0 and "<b>Nenhum problema encontrado.</b>"
                or ("<b>" .. bad .. " problema(s) encontrado(s). Toque em Reparar animação.</b>")
            rep.Text = table.concat(out, "\n")
        end)
    end
    XT.runRigCheck = runCheck
    chkBtn.MouseButton1Click:Connect(runCheck)
    fixBtn.MouseButton1Click:Connect(function()
        task.spawn(function()
            local ok, n, restarted = pcall(XT.rigFix)
            if not ok then notify("Erro ao reparar: " .. tostring(n)) return end
            if n > 0 then notify(("Reparado: %d animação(ões) incompatível(is) saiu(íram) da skin e o Animate foi reiniciado."):format(n))
            elseif restarted then notify("Nada incompatível. Animate reiniciado.")
            else notify("Este jogo não tem o script Animate: não há o que reparar.") end
            runCheck()
        end)
    end)
end

track(UIS.InputChanged:Connect(function(i)
    if dragFn and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        dragFn(XT.pt(i))
    end
end))
track(UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragFn = nil
        frame.ScrollingEnabled = true
    end
end))

local rst = mk("TextButton", {
    Text = "", Size = UDim2.new(1, 0, 0, 38),
    BackgroundColor3 = C.bad, AutoButtonColor = false,
    LayoutOrder = nextOrder(),
}, frame)
corner(rst, 9) lip(rst, 5)
icon("reset", rst, 20, C.text)
do
    local sc2 = mk("UIScale", { Name = "Press", Scale = 1 }, rst)
    rst.MouseEnter:Connect(function() tw(sc2, 0.13, { Scale = 1.04 }) end)
    rst.MouseLeave:Connect(function() tw(sc2, 0.13, { Scale = 1 }) end)
    rst.MouseButton1Down:Connect(function() tw(sc2, 0.07, { Scale = 0.94 }) end)
    rst.MouseButton1Up:Connect(function() tw(sc2, 0.22, { Scale = 1.03 }, Enum.EasingStyle.Back) end)
end
rst.MouseButton1Click:Connect(function()
    state.scale = {}
    active = true
    scheduleApply()
    for _, f in pairs(refreshers) do f() end
    notify("Proporções redefinidas.")
end)

XT.refreshBuild = function() for _, f in pairs(refreshers) do f() end end
end
XT.buildBody()

local function selectCat(cat)
    currentCat = cat
    for c, b in pairs(catBtns) do tw(b, 0.25, { BackgroundColor3 = (c == cat) and C.accent or C.btn }) end
    local isSkin = cat.skin == true
    local isBuild = cat.build == true
    local custom = isSkin or isBuild
    skinFrame.Visible = isSkin
    XT.buildFrame.Visible = isBuild
    grid.Visible = not custom
    statusLbl.Visible = not custom
    if FILTER.close then FILTER.close() end
    searchBox.PlaceholderText = cat.favs and "Buscar nos favoritos..." or "Buscar no catálogo..."
    for _, o in ipairs({ searchBox, searchBtn }) do o.Visible = not custom end
    for _, o in ipairs({ idBox, idBtn, filtBtn }) do o.Visible = not custom and not cat.favs end
    XT.faceBtn.Visible = cat.dynhead == true   -- v3.2: interruptor so na categoria Rostos Dinamicos
    if cat.dynhead then XT.faceBtnRefresh() end
    if isSkin then
        avatarBar.Visible = false
        skinRefresh()
        return
    end
    if isBuild then
        avatarBar.Visible = false
        XT.refreshBuild()
        return
    end
    avatarBar.Visible = cat.special == "avatar"
    local gt = GRID_TOP_BASE + (avatarBar.Visible and SB_H + 4 or 0)
    grid.Position = UDim2.fromOffset(8, gt)
    grid.Size = UDim2.new(1, -16, 1, -(gt + 24))
    startSearch(cat, searchBox.Text)
end

function selectTab(tab)
    currentTab = tab
    if FILTER.close then FILTER.close() end
    skinFrame.Visible = false
    XT.buildFrame.Visible = false
    local idx = 1
    for i, t in ipairs(TABS) do if t == tab then idx = i end end
    tw(tabInd, 0.45, { Position = UDim2.fromOffset(0, 56 + (idx - 1) * 46 + 7) }, Enum.EasingStyle.Back)
    for t, b in pairs(tabBtns) do tw(b, 0.25, { BackgroundColor3 = (t == tab) and C.accent or C.btn }) end
    for _, b in pairs(catBtns) do b:Destroy() end
    catBtns = {}
    local isPresets = tab.id == "presets"
    presetFrame.Visible = isPresets
    catBar.Visible, searchBar.Visible, grid.Visible, statusLbl.Visible = not isPresets, true, not isPresets, not isPresets
    avatarBar.Visible = false
    for _, o in ipairs({ searchBox, searchBtn, idBox, idBtn, filtBtn }) do o.Visible = not isPresets end
    if isPresets then XT.faceBtn.Visible = false end
    if isPresets then
        searchBar.Position = UDim2.new(0, 8, 1, -(SB_H * 2 + 14))
        presetFrame.Size = UDim2.new(1, -16, 1, -(SB_H + 10))
        refreshPresets()
        XT.items.show()
        return
    end
    searchBar.Position = UDim2.fromOffset(8, 54)
    for _, cat in ipairs(tab.cats) do
        local b = button(cat.title, catBar, UDim2.fromOffset(#cat.title * 9 + 28, 34), nil, C.btn, function() selectCat(cat) end)
        catBtns[cat] = b
        local ps = b:FindFirstChild("Press")
        if ps then
            ps.Scale = 0
            tw(ps, 0.4, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out, (_ - 1) * 0.04)
        end
    end
    selectCat(tab.cats[1])
end

for i, tab in ipairs(TABS) do
    local b = button(tab.title, side, UDim2.new(1, -16, 0, 38), UDim2.fromOffset(8, 56 + (i - 1) * 46), C.btn, function() selectTab(tab) end)
    tabBtns[tab] = b
end

resetBtn.MouseButton1Click:Connect(function()
    unequipAll()
    refreshSelection()
    XT.refreshBuild()
    XT.items.rows = {}
    if currentTab and currentTab.id == "presets" then refreshPresets() XT.items.refresh() end
    notify("Avatar restaurado ao original.")
end)

---------------------------------------------------------------- TUTORIAL (v3.8)
-- 1a vez: pergunta "Ver tutorial / Pular". "Pular" (ou terminar o tutorial) grava CATALAGO/tutorial_done.txt com writefile
-- e nao pergunta mais. Cada passo escurece o resto da tela, destaca o elemento (contorno dourado pulsando) e explica a funcao;
-- depois de 2 s aparece o botao "Proximo". Tudo dentro de funcoes em XT (limite de 200 locals do arquivo).
XT.tutFile = ROOT .. "/tutorial_done.txt"

XT.tutVer = "3"   -- sobe quando o tutorial ganha passos novos: quem ja viu uma versao antiga recebe so as "novidades"

-- nil = nunca viu; senao o texto gravado no arquivo ("1" = tutorial antigo, XT.tutVer = atual)
XT.tutState = function()
    if genv.__CATALAGO_TUT_SEEN == XT.tutVer then return XT.tutVer end   -- so existe se o writefile falhou ou nao existe
    local exists = nil
    if type(isfile) == "function" then
        local ok, r = pcall(isfile, XT.tutFile)
        exists = ok and r == true
        if not exists then return nil end
    end
    if type(readfile) == "function" then
        local ok, r = pcall(readfile, XT.tutFile)
        if ok and type(r) == "string" then
            local v = r:gsub("%s+", "")
            if v ~= "" then return v end
        end
        return exists and XT.tutVer or nil   -- existe mas nao deu para ler: nao insiste
    end
    return exists and XT.tutVer or nil
end

XT.tutSeen = function() return XT.tutState() ~= nil end

XT.tutMark = function()
    local ok = false
    if type(writefile) == "function" then
        ok = pcall(function()
            if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder(ROOT) then makefolder(ROOT) end
            writefile(XT.tutFile, XT.tutVer)
        end)
    end
    if not ok then genv.__CATALAGO_TUT_SEEN = XT.tutVer end   -- sem arquivo: lembra so ate fechar o executor
end

XT.runTutorial = function(mode)   -- mode = "new": so as novidades (para quem ja viu o tutorial antigo)
    if XT.tutOn or not gui.Parent then return end
    XT.tutOn = true
    local GOLD = Color3.fromRGB(255, 205, 60)
    local PAD = 6

    -- [[texto]] vira destaque dourado em negrito
    local function hl(s) return (s:gsub("%[%[(.-)%]%]", '<font color="rgb(255,205,60)"><b>%1</b></font>')) end

    -- visivel de verdade = ele e todos os pais ate o host (ScreenGui ou SurfaceGui da tela 3D) estao com Visible ligado
    local function shown(o)
        local p = o
        while p do
            if p == gui or p:IsA("SurfaceGui") then return true end
            if p:IsA("GuiObject") and not p.Visible then return false end
            p = p.Parent
        end
        return false
    end
    local function selTab(id)
        if currentTab and currentTab.id == id then return end
        for _, t in ipairs(TABS) do
            if t.id == id then selectTab(t) return end
        end
    end
    local function selCat(tabId, title)
        selTab(tabId)
        for _, t in ipairs(TABS) do
            if t.id == tabId then
                for _, c in ipairs(t.cats or {}) do
                    if c.title == title and currentCat ~= c then selectCat(c) end
                end
            end
        end
    end
    local function tabBtn(id)
        for t, b in pairs(tabBtns) do
            if t.id == id then return b end
        end
    end
    local function findBtn(text)
        for _, d in ipairs(presetFrame:GetDescendants()) do
            if d:IsA("TextButton") and d.Text == text then return d end
        end
    end
    local function firstCard()
        for _, c in ipairs(grid:GetChildren()) do
            if c:IsA("Frame") and shown(c) then return c end
        end
    end

    -- abre o menu do pack com o 1o card de "Packs de Animação" (a lista chega pela rede: espera ate ~10 s)
    local function demoPack()
        if modal.Visible then return end
        selCat("emotes", "Packs de Animação")
        local at = XT.tutStep
        task.spawn(function()
            local waited = 0
            while XT.tutOn and XT.tutStep == at and waited < 10 and not modal.Visible do
                local e = cardRefs[1]
                if e and e.it and e.it.bundle and e.card and e.card.Parent then
                    openPack(e.it)
                    return
                end
                task.wait(0.3)
                waited += 0.3
            end
        end)
    end

    ------------------------------------------------------------ passos
    local steps = {
        { ask = true, title = "Bem-vindo ao CATALAGO!",
          body = "Parece que é a sua [[primeira vez]] por aqui. Quer ver um tutorial que mostra, uma coisa de cada vez, o que cada parte do menu faz?\n\nSe preferir, toque em [[Pular]]: o script grava essa escolha e não pergunta de novo." },

        { title = "Abas (menu lateral)",
          body = "Cada botão desta coluna é uma aba: [[Acessórios]], [[Body]], [[Roupas]], [[Emotes / Packs]], [[Favoritos]] e [[PRESETS]].\n\nA barrinha roxa mostra em qual aba você está. Ao trocar de aba, as categorias lá em cima mudam.",
          prep = function() selTab("acc") end,
          target = function() return side end },

        { title = "Categorias",
          body = "Cada aba tem as suas categorias aqui. Em Acessórios: [[Chapéu]], [[Rosto]], [[Pescoço]], [[Ombros]], [[Costas]], [[Frente]] e [[Cintura]].\n\nA categoria selecionada fica roxa. Se não couber tudo, deslize para o lado.",
          target = function() return catBar end },

        { title = "Busca",
          body = "Digite o nome do que procura e aperte [[Enter]] ou toque na [[lupa]]. A busca acontece na categoria atual.\n\nNa aba Favoritos ela procura só entre os seus favoritos.",
          target = function() return table.pack(searchBox, searchBtn) end },

        { title = "Filtros",
          body = "Abre o painel de filtros: [[Ordenar por]], período, tipo de venda, categoria, [[preço em Robux]] (mínimo e máximo), criador (usuário ou grupo) e \"Mostrar indisponíveis\".\n\nToque em [[Aplicar]] para refazer a busca. O botão fica roxo quando há filtro ativo e [[Limpar]] volta tudo ao padrão.",
          target = function() return filtBtn end },

        { title = "ID do item",
          body = "Já sabe o ID do item? Digite aqui e toque no botão ao lado: o item é equipado direto na categoria atual, sem precisar procurar.",
          target = function() return table.pack(idBox, idBtn) end },

        { title = "Cards dos itens",
          body = "Cada card é um item do catálogo. Toque na [[imagem]] para equipar e toque de novo para tirar.\n\nO contorno [[verde]] marca o que está equipado agora. No canto de baixo da imagem aparece o [[preço]] em Robux (ou Grátis / Fora de venda). Para [[comprar]] um item, use o botão [[Comprar]] na aba PRESETS > ITENS. Tudo é aplicado só no seu cliente: apenas você vê.",
          target = function() return firstCard() or grid end },

        { title = "Favoritar",
          body = "A [[estrela]] no canto do card salva o item na aba Favoritos. Toque de novo para remover.\n\nOs favoritos ficam gravados em arquivo e continuam lá na próxima vez que você abrir o script.",
          target = function()
              local c = firstCard()
              if c then
                  for _, x in ipairs(c:GetChildren()) do
                      if x:IsA("TextButton") then return x end
                  end
                  return c
              end
              return grid
          end },

        { title = "Meu avatar (preview ao vivo)",
          body = "Esta janelinha, que começa na [[barra lateral]] logo abaixo de PRESETS, mostra o seu boneco [[como está agora]], com a skin aplicada, em qualquer aba.\n\nArraste o [[cabeçalho]] para mover, arraste o [[boneco]] para girar, use a [[alça]] do canto de baixo para redimensionar. A setinha recolhe/expande e o botão de recarregar atualiza a imagem.",
          target = function() return root:FindFirstChild("LivePreview") end },

        { title = "Restaurar avatar",
          body = "O botão vermelho com a seta circular devolve o avatar ao [[original]]: tira tudo que você equipou e zera os ajustes. Use quando quiser recomeçar do zero.",
          target = function() return resetBtn end },

        { new = true, title = "Configurações: modo 3D no mapa",
          body = "A [[engrenagem]] abre as configurações. Em [[Modo do catálogo]] escolha entre [[CATALAGO na tela]] (o menu 2D de sempre) e [[CATALAGO 3D no mapa]] (o menu inteiro numa tela 3D no mundo, sempre virada para você).\n\nA troca é [[animada]]: ao ir para o 3D o menu se solta da tela e voa até o mapa; ao voltar para a tela ele é sugado pela câmera. No 3D, se você se afastar, a tela [[vem até você]]. A escolha fica salva.",
          target = function() return gearBtn end },

        { new = true, title = "Minimizar",
          body = "Transforma a janela inteira numa [[pílula]] pequena.\n\nNo [[modo 3D]], a tela do mapa [[encolhe e voa]] até a pílula na tela antes dela aparecer.\n\nNa pílula, [[segure 1,5 s parado]] e aparecem as 4 posições: TOP, BOTTOM, LEFT e RIGHT. Arraste até a mais próxima e solte. Em LEFT e RIGHT ela fica [[vertical]].\n\nUm toque rápido na pílula (ou no botão de expandir) abre a janela de novo.",
          target = function() return minBtn end },

        { title = "Sair",
          body = "O botão vermelho fecha e [[descarrega o script]] por completo.\n\nPara só esconder ou mostrar a janela, sem fechar nada, use o atalho [[RightControl]] no teclado.",
          target = function() return exitBtn end },

        { title = "Aba Body",
          body = "Aqui fica tudo do corpo: [[Rostos Dinâmicos]], [[Cabelos]], [[Pele]], [[Avatar]] e [[Construir]]. Vamos ver as que têm uma função própria.",
          prep = function() selTab("body") end,
          target = function() return catBar end },

        { title = "Rostos Dinâmicos",
          body = "Escolha uma cabeça dinâmica no catálogo. Este [[interruptor]] liga e desliga as [[animações do rosto]] (verde = ligado).\n\nA cabeça dinâmica troca só o rosto; o resto do corpo continua como está.",
          prep = function() selCat("body", "Rostos Dinâmicos") end,
          target = function() return XT.faceBtn end },

        { title = "Pele",
          body = "Escolha a [[parte do corpo]] (cabeça, braços, pernas, torso), depois uma cor da [[paleta]] ou ajuste no [[slider de cor]]. A prévia da cor aparece ao lado do slider.",
          prep = function() selCat("body", "Pele") end,
          target = function() return skinFrame end },

        { title = "Avatar",
          body = "Digite o nome de um [[usuário do Roblox]] e toque em [[Aplicar]] (ou aperte Enter): o avatar dele é copiado e aplicado em você. O botão [[Meu]] volta ao seu avatar base.\n\nAbaixo ficam os bundles de corpo: ao tocar em um, abre um menu com as partes para equipar e, se o bundle for vendido, o botão [[Comprar]].",
          prep = function() selCat("body", "Avatar") end,
          target = function() return avatarBar end },

        { title = "Construir",
          body = "Funciona como o editor de avatar do Roblox: o [[triângulo]] controla o tipo de corpo (Clássico, Esguio, Normal), o [[quadrado]] controla largura e altura e a [[barra]] muda o tamanho da cabeça.\n\nO R6/R15 é só informativo (o cliente não consegue trocar o rig). Se o boneco ficar sem animação, use [[Verificar rig]] e [[Reparar animação]]. O botão vermelho no fim redefine as proporções.",
          prep = function() selCat("body", "Construir") end,
          target = function() return XT.buildFrame end },

        { title = "Roupas",
          body = "Roupas [[Classic]] (camisa, t-shirt, calça) e roupas [[3D]] em camadas: camisa, t-shirt, calça, jaqueta, suéter, shorts, vestido/saia e sapatos.\n\nFuncionam como os acessórios: toque no card para equipar.",
          prep = function() selTab("clothes") end,
          target = function() return catBar end },

        { title = "Emotes / Packs",
          body = "[[Emotes]]: toque no card (ou no botão de play) para tocar a animação; toque de novo para parar. Ela também para sozinha se você andar ou pular.\n\n[[Roleta]]: o botão [[+]] do card põe o emote na roleta (até 10) e o [[-]] tira. Abra a roleta com a tecla [[B]] ou pelo botão redondo; ela fica salva.\n\n[[Packs de Animação]]: abre um menu com as animações do pack (parado, andar, correr, pular...) para marcar e equipar, com o botão [[Comprar]] quando o pack é vendido.",
          prep = function() selTab("emotes") end,
          target = function() return catBar end },

        { new = true, modal = true, title = "Menu do pack / bundle",
          body = "Ao tocar num card de [[Packs de Animação]] (ou de um bundle na aba Avatar), abre este menu com as partes do item, separadas em grupos.\n\nToque numa [[linha]] para marcar ou desmarcar. O interruptor fica [[roxo]] quando está marcado mas ainda não aplicado e [[verde]] quando já está equipado. Em cada grupo, [[Marcar todos]] e [[Limpar]] mexem no grupo inteiro.",
          prep = function() demoPack() end,
          target = function()
              if modal.Visible and XT.packUI then return XT.packUI.list end
              return grid
          end },

        { new = true, modal = true, title = "Equipar, remover e comprar",
          body = "[[Equipar tudo]] marca e aplica tudo de uma vez. [[Aplicar seleção]] aplica só o que está marcado e tira o que você desmarcou. [[Remover marcadas]] tira as marcadas do seu avatar.\n\nSe o bundle for vendido, aparece o botão dourado [[Comprar]] com o preço: ele abre a janela oficial de compra do Roblox e quem confirma é você. Para fechar o menu, toque no [[X]] ou fora dele.",
          prep = function() demoPack() end,
          target = function()
              if modal.Visible and XT.packUI then return XT.packUI.foot end
              return grid
          end },

        { title = "Favoritos",
          body = "Tudo que você marcou com a estrela, separado por grupo (Acessórios, Body, Roupas, Emotes/Packs) ou em [[Todos]]. Equipar funciona igual ao catálogo e a busca procura só nos favoritos.",
          prep = function() selTab("favs") end,
          target = function() return table.pack(tabBtn("favs"), catBar) end },

        { title = "PRESETS: salvar skin",
          body = "Digite um nome e toque no botão verde: a skin que você está usando agora vira um [[preset]], gravado em arquivo.\n\nNa lista logo abaixo, o botão [[Usar]] equipa o preset quando você quiser.",
          prep = function() selTab("presets") end,
          target = function() return table.pack(nameBox, saveBtn) end },

        { title = "SKINS, ITENS e EDIT",
          body = "[[SKINS]]: a lista dos presets salvos.\n\n[[ITENS]]: tudo que a skin tem agora (acessórios, roupas, partes do corpo, animações), com [[Comprar]] (quando o item é vendido; abre a janela oficial do Roblox e quem confirma é você), [[Remover]], [[Restaurar]] e [[Excluir]].\n\n[[EDIT]]: ajusta cada acessório em tempo real com sliders de [[Position]], [[Rotation]] e [[Size]], com passo fino. As edições entram no preset salvo.",
          prep = function() selTab("presets") end,
          target = function() return table.pack(findBtn("SKINS"), findBtn("ITENS"), findBtn("EDIT")) end },

        { title = "Exportar e Importar",
          body = "[[Exportar]] gera um código de texto (começa com CATv1:) da skin equipada agora, para você copiar e compartilhar. [[Importar]] cola um código e aplica a skin, validando tudo antes.\n\nPara exportar um preset salvo, toque em Usar nele primeiro.",
          target = function() return table.pack(findBtn("Exportar"), findBtn("Importar")) end },

        { title = "Pronto!",
          body = "Agora você conhece o CATALAGO. Lembre: [[RightControl]] esconde e mostra a janela, a [[pílula]] minimiza sem fechar e a [[engrenagem]] troca entre o menu na tela e o 3D no mapa.\n\nEste tutorial não aparece mais sozinho. Para ver de novo, toque em [[❓ Tutorial]] no menu inicial (ao abrir o script).",
          prep = function() selTab("acc") end },
    }

    -- modo "novidades": so o convite, os passos marcados com new e o ultimo
    if mode == "new" then
        local kept = {}
        for i, st in ipairs(steps) do
            if st.ask or st.new or i == #steps then kept[#kept + 1] = st end
        end
        steps = kept
        steps[1] = { ask = true, title = "Novidades do CATALAGO",
            body = "O CATALAGO ganhou o [[modo 3D no mapa]] (na engrenagem), a animação ao [[minimizar]] e o menu dos [[Packs de Animação]] e dos [[bundles]] refeito, com o botão [[Comprar]]. Quer ver as novidades em " .. (#steps - 2) .. " passos rápidos?\n\nSe preferir, toque em [[Pular]]: o script grava essa escolha e não mostra de novo." }
    end

    ------------------------------------------------------------ interface
    local layer = mk("Frame", {
        Name = "CatalagoTutorial", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        BorderSizePixel = 0, ZIndex = 400, Active = false,
    }, XT.host())
    XT.overlay(layer)   -- v5.9: o tutorial roda na tela 3D quando o catalogo esta no mapa

    -- 4 faixas escuras em volta do alvo (bloqueiam toques) + tampa transparente em cima do alvo (tutorial so explica)
    local function dimPart()
        return mk("TextButton", {
            Text = "", AutoButtonColor = false, BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.38,
            BorderSizePixel = 0, Active = true, ZIndex = 1,
        }, layer)
    end
    local dT, dB, dL, dR = dimPart(), dimPart(), dimPart(), dimPart()
    local holeCap = mk("TextButton", {
        Text = "", AutoButtonColor = false, BackgroundTransparency = 1, BorderSizePixel = 0, Active = true, ZIndex = 1,
    }, layer)
    local hi = mk("Frame", { BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 2, Active = false, Visible = false }, layer)
    corner(hi, 10)
    local hiStroke = mk("UIStroke", { Color = GOLD, Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Transparency = 0.05 }, hi)
    TweenService:Create(hiStroke, TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Transparency = 0.6 }):Play()

    local card = mk("Frame", {
        BackgroundColor3 = C.card, BorderSizePixel = 0, ZIndex = 3, Active = true,
        AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.fromOffset(400, 0),
    }, layer)
    corner(card, 14)
    mk("UIStroke", { Color = C.accent, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Transparency = 0.15 }, card)
    mk("UIPadding", {
        PaddingTop = UDim.new(0, 14), PaddingBottom = UDim.new(0, 14), PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16),
    }, card)
    mk("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, card)

    local stepLbl = mk("TextLabel", {
        Size = UDim2.new(1, 0, 0, 14), BackgroundTransparency = 1, TextColor3 = C.dim, Font = Enum.Font.GothamBold,
        TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 1,
    }, card)
    local titleLbl = mk("TextLabel", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, TextColor3 = C.accent,
        Font = Enum.Font.GothamBlack, TextSize = 19, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 2,
    }, card)
    local bodyLbl = mk("TextLabel", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, TextColor3 = C.text,
        Font = Enum.Font.Gotham, TextSize = 14, TextWrapped = true, RichText = true, TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 3,
    }, card)

    local barTrack = mk("Frame", { Size = UDim2.new(1, 0, 0, 4), BackgroundColor3 = C.btn, BorderSizePixel = 0, LayoutOrder = 4 }, card)
    corner(barTrack, 2)
    local fill = mk("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = GOLD, BorderSizePixel = 0 }, barTrack)
    corner(fill, 2)

    local footer = mk("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, LayoutOrder = 5 }, card)
    local skipBtn = button("Pular tutorial", footer, UDim2.fromOffset(124, 34), UDim2.fromOffset(0, 0), C.bad)
    local nextBtn = button("Próximo", footer, UDim2.fromOffset(116, 34), UDim2.new(1, -116, 0, 0), C.good)
    nextBtn.Visible = false

    ------------------------------------------------------------ controle
    local idx, token = 1, 0
    local conn

    local function finish()
        XT.tutMark()
        pcall(closeModal)
        if conn then conn:Disconnect() end
        XT.tutOn = false
        layer:Destroy()
        pcall(function() selTab("acc") end)
        notify("Tutorial encerrado.")
    end

    local function show(i)
        idx = i
        token += 1
        local my = token
        XT.tutStep = my
        local s = steps[i]
        if not s.modal and modal.Visible then pcall(closeModal) end   -- so os passos do menu deixam o menu aberto
        if s.prep then pcall(s.prep) end
        local last = i == #steps
        stepLbl.Text = s.ask and "BEM-VINDO" or ("PASSO " .. (i - 1) .. " DE " .. (#steps - 1))
        titleLbl.Text = s.title
        bodyLbl.Text = hl(s.body)
        skipBtn.Text = s.ask and "Pular" or "Pular tutorial"
        skipBtn.Visible = not last
        nextBtn.Text = s.ask and "Ver tutorial" or (last and "Concluir" or "Próximo")
        local function reveal()
            if my ~= token or not layer.Parent then return end
            barTrack.Visible = false
            nextBtn.Visible = true
            local ps = nextBtn:FindFirstChild("Press")
            if ps then
                ps.Scale = 0
                tw(ps, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
            end
        end
        if s.ask then
            reveal()   -- a pergunta inicial nao espera os 2 s
        else
            nextBtn.Visible = false
            barTrack.Visible = true
            fill.Size = UDim2.fromScale(0, 1)
            tw(fill, 2, { Size = UDim2.fromScale(1, 1) }, Enum.EasingStyle.Linear)
            task.delay(2, reveal)
        end
    end

    nextBtn.MouseButton1Click:Connect(function()
        if idx >= #steps then finish() else show(idx + 1) end
    end)
    skipBtn.MouseButton1Click:Connect(finish)

    -- retangulo (com folga) que cobre um ou mais elementos visiveis; nil se nenhum estiver visivel
    local function rectOf(t)
        if not t then return nil end
        local list = (typeof(t) == "Instance") and { t } or t
        local x0, y0, x1, y1 = math.huge, math.huge, -math.huge, -math.huge
        local any = false
        for i = 1, (list.n or #list) do
            local o = list[i]
            if o and o.Parent and shown(o) then
                local p, sz = o.AbsolutePosition, o.AbsoluteSize
                if sz.X > 0 and sz.Y > 0 then
                    any = true
                    x0, y0 = math.min(x0, p.X), math.min(y0, p.Y)
                    x1, y1 = math.max(x1, p.X + sz.X), math.max(y1, p.Y + sz.Y)
                end
            end
        end
        if not any then return nil end
        -- coordenadas RELATIVAS a camada do tutorial (nao da tela): assim qualquer deslocamento do gui (inset, executor) cancela
        local org, LS = layer.AbsolutePosition, layer.AbsoluteSize
        local rx0, ry0 = math.max(x0 - PAD - org.X, 0), math.max(y0 - PAD - org.Y, 0)
        local rx1, ry1 = math.min(x1 + PAD - org.X, LS.X), math.min(y1 + PAD - org.Y, LS.Y)
        if rx1 - rx0 < 2 or ry1 - ry0 < 2 then return nil end   -- fora da tela: sem destaque, so o cartao
        return { x = rx0, y = ry0, w = rx1 - rx0, h = ry1 - ry0 }
    end

    local cur, cpos, lastCw = nil, nil, nil
    conn = track(RunService.RenderStepped:Connect(function(dt)
        if not layer.Parent then return end
        local S = layer.AbsoluteSize
        if S.X < 2 or S.Y < 2 then return end
        local s = steps[idx]
        local want = s and s.target and rectOf(s.target())
        local goal = want or { x = S.X / 2, y = S.Y / 2, w = 0, h = 0 }
        cur = goal   -- sem deslize: o destaque fica sempre exatamente em cima do alvo
        local x, y, w, h = cur.x, cur.y, cur.w, cur.h
        dT.Position, dT.Size = UDim2.fromOffset(0, 0), UDim2.fromOffset(S.X, math.max(y, 0))
        dB.Position, dB.Size = UDim2.fromOffset(0, y + h), UDim2.fromOffset(S.X, math.max(S.Y - y - h, 0))
        dL.Position, dL.Size = UDim2.fromOffset(0, y), UDim2.fromOffset(math.max(x, 0), math.max(h, 0))
        dR.Position, dR.Size = UDim2.fromOffset(x + w, y), UDim2.fromOffset(math.max(S.X - x - w, 0), math.max(h, 0))
        holeCap.Position, holeCap.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(math.max(w, 0), math.max(h, 0))
        hi.Visible = want ~= nil
        hi.Position, hi.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(math.max(w, 0), math.max(h, 0))

        -- cartao de texto: abaixo do alvo, senao acima, senao ao lado, senao sobre a tela; sem alvo = centro
        local cw = math.min(400, S.X - 24)
        if cw ~= lastCw then
            lastCw = cw
            card.Size = UDim2.fromOffset(cw, 0)
        end
        local ch = card.AbsoluteSize.Y
        local px, py
        if want then
            if S.Y - (y + h) - 12 >= ch + 12 then
                py = y + h + 12
            elseif y - 12 >= ch + 12 then
                py = y - ch - 12
            elseif S.X - (x + w) >= cw + 24 then
                px, py = x + w + 12, y
            elseif x >= cw + 24 then
                px, py = x - cw - 12, y
            else
                py = S.Y - ch - 12
            end
            px = px or (x + w / 2 - cw / 2)
        else
            px, py = (S.X - cw) / 2, (S.Y - ch) / 2
        end
        px = math.clamp(px, 12, math.max(S.X - cw - 12, 12))
        py = math.clamp(py, 12, math.max(S.Y - ch - 12, 12))
        cpos = Vector2.new(px, py)
        card.Position = UDim2.fromOffset(math.round(cpos.X), math.round(cpos.Y))
    end))

    show(1)
end


---------------------------------------------------------------- CONFIG / ENGRENAGEM (v5.3)
-- Modo de exibição do catálogo:
--   "screen" = CATALAGO na tela (GUI 2D igual ao atual)
--   "map3d"  = CATALAGO INTEIRO em 3D no mapa (a UI completa fica numa estrutura 3D no mundo)
-- Estado e funções em XT (limite de 200 locals).
XT.cfgFile = ROOT .. "/config.json"
XT.cfg = { mode = "screen", guard = true }   -- mode: screen | map3d; guard: vigia dos itens (ligado por padrao)

XT.cfgLoad = function()
    if not FS_OK or type(readfile) ~= "function" then return end
    local ok, raw = pcall(readfile, XT.cfgFile)
    if not ok or type(raw) ~= "string" or raw == "" then return end
    local ok2, data = pcall(function() return HttpService:JSONDecode(raw) end)
    if ok2 and type(data) == "table" then
        if data.mode == "map3d" or data.mode == "screen" then XT.cfg.mode = data.mode end
        if type(data.guard) == "boolean" then XT.cfg.guard = data.guard end
    end
end

XT.cfgSave = function()
    if not FS_OK or type(writefile) ~= "function" then return end
    pcall(function()
        if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder(ROOT) then makefolder(ROOT) end
        writefile(XT.cfgFile, HttpService:JSONEncode(XT.cfg))
    end)
end

pcall(XT.cfgLoad)

-- ===== painel de configuracoes (v5.16: Modo / Funcoes / Info) =====
local cfgLayer = mk("Frame", {
    Name = "CatalagoConfig", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
    BorderSizePixel = 0, Visible = false, ZIndex = 450, Active = true,
}, gui)
XT.overlay(cfgLayer)   -- v5.9: configuracoes abrem na tela 3D quando o catalogo esta no mapa
local cfgDim = mk("TextButton", {
    Text = "", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0),
    BackgroundTransparency = 0.45, BorderSizePixel = 0, AutoButtonColor = false, ZIndex = 1,
}, cfgLayer)
local modeScreenBtn, modeMapBtn, cfgCloseBtn   -- criados em XT.buildCfgPanel (usados pelos handlers mais abaixo)
XT.VERSION = "5.16"
XT.cfgVals = {}

-- Estrutura: cabecalho, MODO, FUNCOES (interruptor + 1 linha), RELAY e SCRIPT (info ao vivo), Fechar.
-- Cada funcao nova entra com XT.cfgFuncRow(titulo, "o que faz em 1 linha", callback).
XT.buildCfgPanel = function()
    local order = 0
    local function nextOrder() order = order + 1 return order end

    local card = mk("Frame", {
        Size = UDim2.fromOffset(400, 0), AutomaticSize = Enum.AutomaticSize.Y,
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        BackgroundColor3 = C.card, BorderSizePixel = 0, ZIndex = 2, Active = true,
    }, cfgLayer)
    corner(card, 14)
    mk("UIStroke", { Color = C.accent, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Transparency = 0.15 }, card)
    mk("UIPadding", {
        PaddingTop = UDim.new(0, 14), PaddingBottom = UDim.new(0, 14),
        PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16),
    }, card)
    mk("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, card)

    mk("TextLabel", {
        Text = "⚙  CONFIGURAÇÕES", Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1,
        TextColor3 = C.accent, Font = Enum.Font.GothamBlack, TextSize = 18,
        TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = nextOrder(), ZIndex = 3,
    }, card)

    local function section(text)
        local row = mk("Frame", { Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, LayoutOrder = nextOrder(), ZIndex = 3 }, card)
        mk("TextLabel", {
            Text = text, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1,
            TextColor3 = C.dim, Font = Enum.Font.GothamBold, TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3,
        }, row)
        mk("Frame", {   -- linha fina depois do titulo da secao
            Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -2),
            BackgroundColor3 = C.rim, BorderSizePixel = 0, ZIndex = 3,
        }, row)
    end

    -- MODO ---------------------------------------------------------------
    section("MODO DO CATÁLOGO")
    local modeRow = mk("Frame", { Size = UDim2.new(1, 0, 0, 54), BackgroundTransparency = 1, LayoutOrder = nextOrder(), ZIndex = 3 }, card)
    modeScreenBtn = button("🖥  Na tela\nMenu 2D normal", modeRow, UDim2.new(0.5, -4, 1, 0), UDim2.fromOffset(0, 0), C.btn)
    modeScreenBtn.TextSize = 12
    modeScreenBtn.ZIndex = 4
    modeMapBtn = button("🗺  3D no mapa\nMenu numa tela 3D", modeRow, UDim2.new(0.5, -4, 1, 0), UDim2.new(0.5, 4, 0, 0), C.btn)
    modeMapBtn.TextSize = 12
    modeMapBtn.ZIndex = 4

    -- FUNCOES ------------------------------------------------------------
    section("FUNÇÕES")
    XT.cfgFuncRow = function(title, desc, cb)
        local row = mk("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, LayoutOrder = nextOrder(), ZIndex = 3 }, card)
        mk("TextLabel", {
            Text = title, Size = UDim2.new(1, -64, 0, 18), Position = UDim2.fromOffset(0, 2), BackgroundTransparency = 1,
            TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 13, TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3,
        }, row)
        mk("TextLabel", {
            Text = desc, Size = UDim2.new(1, -64, 0, 16), Position = UDim2.fromOffset(0, 21), BackgroundTransparency = 1,
            TextColor3 = C.dim, Font = Enum.Font.Gotham, TextSize = 11, TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3,
        }, row)
        return makeToggle(row, UDim2.new(1, -52, 0.5, -14), cb)
    end
    XT.guardToggle = XT.cfgFuncRow("Vigia dos itens", "Recoloca itens movidos por outro script.", function(on)
        XT.cfg.guard = on
        XT.cfgSave()
        if on then for acc in pairs(XT.guard.recs) do XT.guardSchedule(acc) end end
        notify(on and "Vigia dos itens: LIGADO." or "Vigia dos itens: DESLIGADO.")
    end)
    XT.guardToggle.setState(XT.guardOn(), false)

    -- INFO ---------------------------------------------------------------
    local function infoRow(key, name)
        local row = mk("Frame", { Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, LayoutOrder = nextOrder(), ZIndex = 3 }, card)
        mk("TextLabel", {
            Text = name, Size = UDim2.new(0.38, 0, 1, 0), BackgroundTransparency = 1,
            TextColor3 = C.dim, Font = Enum.Font.Gotham, TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3,
        }, row)
        XT.cfgVals[key] = mk("TextLabel", {
            Text = "-", Size = UDim2.new(0.62, 0, 1, 0), Position = UDim2.fromScale(0.38, 0), BackgroundTransparency = 1,
            TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 3,
        }, row)
    end
    section("RELAY (SKIN COMPARTILHADA)")
    infoRow("relay", "Status")
    infoRow("channel", "Canal")
    infoRow("room", "Servidor")
    infoRow("peers", "Jogadores com skin")
    infoRow("tx", "Último envio")
    infoRow("rx", "Última msg recebida")
    section("SCRIPT")
    infoRow("ver", "Versão")
    infoRow("mode", "Modo")
    infoRow("skin", "Skin ativa")
    infoRow("guard", "Vigia dos itens")
    infoRow("cfg", "Config salva")

    cfgCloseBtn = button("Fechar", card, UDim2.new(1, 0, 0, 36), nil, C.accent)
    cfgCloseBtn.LayoutOrder = nextOrder()
    cfgCloseBtn.ZIndex = 4
end
XT.buildCfgPanel()

-- info ao vivo: atualiza a cada 1s so enquanto o painel esta aberto
XT.cfgInfoRefresh = function()
    local V = XT.cfgVals
    local YEL = Color3.fromRGB(240, 190, 60)
    local function set(key, text, color)
        local l = V[key]
        if l then l.Text = text l.TextColor3 = color or C.text end
    end
    local function ago(t)
        if not t then return "nunca", C.dim end
        local s = os.clock() - t
        if s < 2 then return "agora", C.text end
        if s < 60 then return ("há %ds"):format(math.floor(s)), C.text end
        return ("há %dmin"):format(math.floor(s / 60)), C.text
    end

    local SH = XT.share
    if not SH then
        set("relay", "● Indisponível", C.bad)
    elseif not SH.running then
        set("relay", "○ Desligado", C.dim)
    elseif SH.ready then
        set("relay", "● Conectado", C.good)
    else
        set("relay", ("● Conectando… (%d)%s"):format(SH.fails or 0, SH.err and (" · " .. SH.err) or ""), YEL)
    end
    set("channel", SH and tostring(SH.cfg.channel) or "-")
    local job = game.JobId
    set("room", job ~= "" and job:sub(1, 8) or ("place" .. tostring(game.PlaceId)))
    local n = 0
    if SH then for _ in pairs(SH.peers) do n = n + 1 end end
    set("peers", tostring(n))
    set("tx", ago(SH and SH.lastTx))
    set("rx", ago(SH and SH.lastRx))

    local exec
    if type(identifyexecutor) == "function" then
        local okE, nm = pcall(identifyexecutor)
        if okE and nm then exec = tostring(nm) end
    end
    set("ver", "v" .. XT.VERSION .. (exec and (" · " .. exec) or ""))
    set("mode", XT.cfg.mode == "map3d" and "3D no mapa" or "Na tela")
    set("skin", active and "Sim" or "Não", active and C.good or C.dim)
    if XT.guardOn() then
        local items = 0
        for _ in pairs(XT.guard.recs) do items = items + 1 end
        set("guard", ("Ligado · %d %s"):format(items, items == 1 and "item" or "itens"), C.good)
    else
        set("guard", "Desligado", C.dim)
    end
    set("cfg", FS_OK and "Sim" or "Não (executor sem arquivos)", FS_OK and C.good or C.bad)
end

XT.cfgTick = 0
XT.cfgStartTick = function()
    XT.cfgTick = XT.cfgTick + 1
    local tok = XT.cfgTick
    task.spawn(function()
        while XT.cfgTick == tok and cfgLayer.Parent and cfgLayer.Visible do
            local ok, e = pcall(XT.cfgInfoRefresh)
            if not ok then print("[CAT config] info: " .. tostring(e)) end
            task.wait(1)
        end
    end)
end

local function refreshModeUI()
    local m = XT.cfg.mode
    modeScreenBtn.BackgroundColor3 = (m == "screen") and C.accent or C.btn
    modeMapBtn.BackgroundColor3 = (m == "map3d") and C.good or C.btn
end

XT.cfgOpen = function()
    refreshModeUI()
    if XT.guardToggle then XT.guardToggle.setState(XT.guardOn(), false) end
    pcall(XT.cfgInfoRefresh)
    cfgLayer.Visible = true
    XT.cfgStartTick()
end
XT.cfgClose = function()
    cfgLayer.Visible = false
    XT.cfgTick = XT.cfgTick + 1   -- encerra o laco de atualizacao
end
gearBtn.MouseButton1Click:Connect(function()
    if cfgLayer.Visible then XT.cfgClose() else XT.cfgOpen() end
end)
cfgDim.MouseButton1Click:Connect(function() XT.cfgClose() end)
cfgCloseBtn.MouseButton1Click:Connect(function() XT.cfgClose() end)

-- ===== CATALAGO 3D NO MAPA (UI completa no mundo) =====
-- Monta uma "loja" 3D e reparenta o frame `root` (o catálogo inteiro) para um SurfaceGui
-- colado na parede principal. Assim o menu real roda no mapa, não um atalho.
-- v5.4: estado das animações de transição 2D <-> 3D
XT.trans = { token = 0, outro = false, flash = nil }
XT.map3d = { model = nil, surface = nil, screenPart = nil, rimPart = nil, attached = false, followConn = nil, tweening = false, lastFollow = 0 }

local function map3dFolder()
    local f = workspace:FindFirstChild("CATALAGO_MAP3D")
    if not f then
        f = Instance.new("Folder")
        f.Name = "CATALAGO_MAP3D"
        f.Parent = workspace
    end
    return f
end

XT.map3dDetachUI = function()
    -- devolve o catálogo E todos os overlays para a ScreenGui (modo tela)
    XT.map3d.attached = false
    XT.map3d.lastPt = nil
    XT.hostSync()   -- v5.9: overlays (modal, tutorial, config, quick menu, launcher...) voltam para a tela
    if root and root.Parent ~= gui then
        root.Parent = gui
        root.Size = UDim2.fromScale(1, 1)
        root.Position = UDim2.fromScale(0.5, 0.5)
        root.AnchorPoint = Vector2.new(0.5, 0.5)
        root.BackgroundTransparency = 0
    end
end

-- overlayOnly = true: a tela 3D existe so para mostrar um overlay (quick menu); o catalogo (root) fica escondido
XT.map3dAttachUI = function(overlayOnly)
    local sg = XT.map3d.surface
    if not sg or not sg.Parent then return false end
    root.Parent = sg
    root.AnchorPoint = Vector2.new(0, 0)
    root.Position = UDim2.fromOffset(0, 0)
    root.Size = UDim2.fromScale(1, 1)
    root.BackgroundTransparency = 0
    root.Visible = not overlayOnly
    XT.map3d.attached = true
    XT.hostSync()   -- v5.9: overlays acompanham o catalogo para a tela 3D
    return true
end

XT.map3dDestroy = function()
    XT.trans.token += 1      -- v5.4: cancela qualquer animação de transição em andamento
    XT.trans.outro = false
    XT.trans.minimizing = false   -- v5.5
    if XT.map3d.followConn then
        pcall(function() XT.map3d.followConn:Disconnect() end)
        XT.map3d.followConn = nil
    end
    XT.map3d.tweening = false
    if XT.map3d.idleConn then pcall(function() XT.map3d.idleConn:Disconnect() end) XT.map3d.idleConn = nil end
    XT.map3d.glideTok = (XT.map3d.glideTok or 0) + 1
    XT.map3dDetachUI()
    if XT.map3d.model then pcall(function() XT.map3d.model:Destroy() end) end
    XT.map3d.model, XT.map3d.surface, XT.map3d.screenPart, XT.map3d.rimPart = nil, nil, nil, nil
    XT.map3d.rig, XT.map3d.edges, XT.map3d.halos, XT.map3d.brackets, XT.map3d.emitters, XT.map3d.scanner = nil, nil, nil, nil, nil, nil
    local f = workspace:FindFirstChild("CATALAGO_MAP3D")
    if f then pcall(function() f:Destroy() end) end
end

XT.map3dPart = function(name, size, cf, color, material, parent)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.CFrame = cf
    p.Anchored = true
    p.CanCollide = false
    p.CanQuery = false
    p.CanTouch = false
    p.CastShadow = false
    p.Material = material or Enum.Material.SmoothPlastic
    p.Color = color or Color3.fromRGB(18, 18, 28)
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.Parent = parent
    return p
end

-- v5.17: posiciona a tela INTEIRA (tela + moldura + brilho + detalhes) a partir de um CFrame e uma escala k.
-- Todas as animacoes (entrada, saida, minimizar, vir ate voce) passam por aqui, entao a moldura nunca descola da tela.
XT.map3dPlace = function(cf, k)
    local m = XT.map3d
    local rig = m.rig
    if not rig then return end
    k = k or 1
    for i = 1, #rig do
        local e = rig[i]
        local p = e.part
        if p.Parent then
            local s, o = e.size, e.off
            if k == 1 then
                p.Size = s
            else
                p.Size = Vector3.new(math.max(s.X * k, 0.02), math.max(s.Y * k, 0.02), math.max(s.Z * k, 0.02))
            end
            local ox = e.dynX and (m.scanX or 0) or o.X
            p.CFrame = cf * CFrame.new(ox * k, o.Y * k, o.Z * k)
        end
    end
    if m.emitters then
        local on = k > 0.85
        for i = 1, #m.emitters do
            local em = m.emitters[i]
            if em.Parent and em.Enabled ~= on then em.Enabled = on end
        end
    end
end

-- cor das luzes de borda (as animacoes levam para branco e voltam)
XT.map3dTint = function(c)
    local e = XT.map3d.edges
    if not e then return end
    for i = 1, #e do
        if e[i].Parent then e[i].Color = c end
    end
end

XT.map3dTargetCF = function(hrp)
    local dist = 12
    local pos = hrp.Position + hrp.CFrame.LookVector * dist + Vector3.new(0, 2.2, 0)
    return CFrame.lookAt(pos, hrp.Position + Vector3.new(0, 1.5, 0))
end

XT.map3dMoveTo = function(cf, instant)
    local m = XT.map3d
    local screen = m.screenPart
    if not screen or not screen.Parent then return end
    if instant then
        XT.map3dPlace(cf, 1)
        return
    end
    if m.tweening then return end
    m.tweening = true
    m.glideTok = (m.glideTok or 0) + 1
    local my, c0, t0 = m.glideTok, screen.CFrame, os.clock()
    local conn
    conn = RunService.RenderStepped:Connect(function()
        if my ~= m.glideTok or not screen.Parent then conn:Disconnect() return end
        local a = math.clamp((os.clock() - t0) / 0.45, 0, 1)
        XT.map3dPlace(c0:Lerp(cf, TweenService:GetValue(a, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)), 1)
        if a >= 1 then
            conn:Disconnect()
            m.tweening = false
        end
    end)
end

XT.map3dStartFollow = function()
    if XT.map3d.followConn then
        pcall(function() XT.map3d.followConn:Disconnect() end)
        XT.map3d.followConn = nil
    end
    -- se afastar demais: a tela VEM ATÉ VOCÊ com tween; se estiver fechada e longe, some
    local FAR = 22          -- distancia para puxar a tela
    local CLOSE_HIDE = 55   -- se o menu estiver fechado e muito longe, destroi
    XT.map3d.followConn = track(RunService.Heartbeat:Connect(function()
        if XT.cfg.mode ~= "map3d" then return end
        local screen = XT.map3d.screenPart
        if not screen or not screen.Parent then return end
        local hum, char = getHum()
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        local now = os.clock()
        if now - (XT.map3d.lastFollow or 0) < 0.2 then return end  -- throttle
        XT.map3d.lastFollow = now
        local dist = (hrp.Position - screen.Position).Magnitude
        -- v5.9: launcher / quick menu tambem "usam" a tela 3D, mesmo com o catalogo fechado
        local inUse = XT.ov.launcher or XT.ov.quick or (rootOpen and root.Visible)
        if not inUse then
            if dist > CLOSE_HIDE then
                -- menu fechado + muito longe => fecha/remove a tela sozinha
                XT.map3dDestroy()
                if fab and not XT.skinsOnly then fab.Visible = true end   -- v5.26: modo so skins nao mostra o botao do catalogo
            end
            return
        end
        if dist > FAR and not XT.map3d.tweening then
            XT.map3dMoveTo(XT.map3dTargetCF(hrp), false)
        end
    end))
end

XT.map3dBuild = function(fromScreen, overlayOnly)
    -- v5.17: TELA 3D REFEITA. Antes: uma caixa quadrada com uma cor solida atras.
    -- Agora: tela com moldura de metal escovado, luz de borda neon, scanner correndo na borda superior,
    -- cantoneiras em L que trocam de cor, brilho (halo) que respira, sombra suave e particulas subindo pelas laterais.
    -- A tela continua PLANA (o toque/arrasto depende do plano da face da frente), sempre virada para o jogador.
    local hum, char = getHum()
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then
        notify("Sem personagem para montar o CATALAGO 3D.")
        return false
    end

    XT.map3dDestroy()

    local folder = map3dFolder()
    local model = Instance.new("Model")
    model.Name = "Catalago3D"
    model.Parent = folder

    local m = XT.map3d
    local W, H, D = 16, 9.5, 0.12
    local BT, EL = 0.35, 0.07                      -- espessura da moldura / da luz de borda
    local screenCF = XT.map3dTargetCF(hrp)
    local frameColor = Color3.fromRGB(100, 88, 255)
    local accent2 = Color3.fromRGB(0, 229, 255)
    local metal = Enum.Material.Metal
    local neon = Enum.Material.Neon
    local V3 = Vector3.new

    local rig, edges, halos, brackets, emitters = {}, {}, {}, {}, {}
    -- local do CFrame da tela: +Z = atras da tela, -Z = frente (virada para o jogador)
    local function add(name, size, off, color, material, o)
        o = o or {}
        local p = XT.map3dPart(name, size, screenCF * CFrame.new(off), color, material, model)
        if o.transp then p.Transparency = o.transp end
        if o.reflect then p.Reflectance = o.reflect end
        rig[#rig + 1] = { part = p, size = size, off = off, dynX = o.dynX }
        return p
    end

    -- 1) a tela (tem que ser o primeiro item e continuar com 16 x 9.5: o toque usa essa area)
    local screen = add("CatalogScreen", V3(W, H, D), V3(0, 0, 0), Color3.fromRGB(8, 8, 14), Enum.Material.SmoothPlastic)
    screen.CanQuery = true

    -- 2) sombra suave + halos de brilho atras de tudo
    add("Shadow", V3(W + 2.8, H + 2.4, 0.02), V3(0, -0.2, 0.8), Color3.new(0, 0, 0), Enum.Material.SmoothPlastic, { transp = 0.6 })
    local h1 = add("Halo1", V3(W + 1.2, H + 1.2, 0.02), V3(0, 0, 0.6), frameColor, neon, { transp = 0.88 })
    local h2 = add("Halo2", V3(W + 2.4, H + 2.4, 0.02), V3(0, 0, 0.65), frameColor, neon, { transp = 0.94 })
    halos[1] = { part = h1, base = 0.88 }
    halos[2] = { part = h2, base = 0.94 }

    -- 3) corpo de metal atras da tela
    add("Body", V3(W + 0.6, H + 0.6, 0.24), V3(0, 0, 0.2), Color3.fromRGB(26, 26, 38), metal, { reflect = 0.05 })

    -- 4) moldura (4 barras ao redor da tela, a tela fica "afundada")
    local bezel = Color3.fromRGB(20, 20, 32)
    add("BezelTop", V3(W + 2 * BT, BT, 0.34), V3(0, H / 2 + BT / 2, 0.03), bezel, metal, { reflect = 0.08 })
    add("BezelBottom", V3(W + 2 * BT, BT, 0.34), V3(0, -(H / 2 + BT / 2), 0.03), bezel, metal, { reflect = 0.08 })
    local bl = add("BezelLeft", V3(BT, H, 0.34), V3(-(W / 2 + BT / 2), 0, 0.03), bezel, metal, { reflect = 0.08 })
    local br = add("BezelRight", V3(BT, H, 0.34), V3(W / 2 + BT / 2, 0, 0.03), bezel, metal, { reflect = 0.08 })

    -- 5) luz de borda neon colada na tela
    edges[#edges + 1] = add("EdgeTop", V3(W + 2 * EL, EL, 0.04), V3(0, H / 2 + EL / 2, -0.155), frameColor, neon)
    edges[#edges + 1] = add("EdgeBottom", V3(W + 2 * EL, EL, 0.04), V3(0, -(H / 2 + EL / 2), -0.155), frameColor, neon)
    edges[#edges + 1] = add("EdgeLeft", V3(EL, H, 0.04), V3(-(W / 2 + EL / 2), 0, -0.155), frameColor, neon)
    edges[#edges + 1] = add("EdgeRight", V3(EL, H, 0.04), V3(W / 2 + EL / 2, 0, -0.155), frameColor, neon)

    -- 6) cantoneiras em L nos 4 cantos (trocam de cor devagar)
    local ox, oy, len, th = W / 2 + BT + 0.15, H / 2 + BT + 0.15, 1.5, 0.14
    for _, sx in ipairs({ -1, 1 }) do
        for _, sy in ipairs({ -1, 1 }) do
            brackets[#brackets + 1] = add("CornerH", V3(len, th, 0.12), V3(sx * (ox - len / 2), sy * (oy - th / 2), -0.02), accent2, neon)
            brackets[#brackets + 1] = add("CornerV", V3(th, len, 0.12), V3(sx * (ox - th / 2), sy * (oy - len / 2), -0.02), accent2, neon)
        end
    end

    -- 7) detalhes: pilula no topo e embaixo + scanner correndo na borda de cima
    add("TopPill", V3(3.2, 0.14, 0.14), V3(0, H / 2 + BT + 0.05, 0.03), accent2, neon)
    edges[#edges + 1] = add("BottomPill", V3(1.8, 0.1, 0.14), V3(0, -(H / 2 + BT + 0.03), 0.03), frameColor, neon)
    local scanOff = V3(0, H / 2 + EL / 2, -0.17)
    local scanner = add("Scanner", V3(1.8, 0.09, 0.05), scanOff, Color3.fromRGB(210, 245, 255), neon, { dynX = true })

    -- 8) particulas subindo pelas laterais (fora da area da tela, nao atrapalham a UI)
    for _, bar in ipairs({ bl, br }) do
        local pe = Instance.new("ParticleEmitter")
        pe.Rate = 4
        pe.Lifetime = NumberRange.new(3, 5)
        pe.Speed = NumberRange.new(0.4, 1.0)
        pe.SpreadAngle = Vector2.new(12, 12)
        pe.EmissionDirection = Enum.NormalId.Top
        pe.Acceleration = Vector3.new(0, 0.25, 0)
        pe.LightEmission = 1
        pe.LockedToPart = false
        pe.Color = ColorSequence.new(frameColor, accent2)
        pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.14), NumberSequenceKeypoint.new(0.5, 0.1), NumberSequenceKeypoint.new(1, 0) })
        pe.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, 0.25), NumberSequenceKeypoint.new(0.85, 0.45), NumberSequenceKeypoint.new(1, 1) })
        pe.Parent = bar
        emitters[#emitters + 1] = pe
    end

    local sg = Instance.new("SurfaceGui")
    sg.Name = "CatalagoSurface"
    sg.Adornee = screen
    sg.Face = Enum.NormalId.Front
    -- v5.4: canvas FIXO (16x9.5 studs a 70px/stud) => durante a animação a UI inteira cresce/encolhe junto com a tela
    sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling   -- v5.9: mesma ordem de camadas da ScreenGui (overlays acima do root)
    sg.CanvasSize = Vector2.new(16 * 70, 9.5 * 70)
    sg.LightInfluence = 0
    sg.AlwaysOnTop = false   -- v5.10b: com true a UI era desenhada por cima do boneco quando ele passava na frente da tela
    sg.ClipsDescendants = true
    sg.ZOffset = 0.1
    sg.MaxDistance = 90
    pcall(function() sg.Active = true end)
    sg.Parent = screen

    local light = Instance.new("PointLight")
    light.Color = Color3.fromRGB(140, 130, 255)
    light.Brightness = 1.6
    light.Range = 22
    light.Parent = screen

    model.PrimaryPart = screen
    m.model = model
    m.surface = sg
    m.screenPart = screen
    m.rimPart = edges[1]
    m.rig, m.edges, m.halos, m.brackets, m.emitters = rig, edges, halos, brackets, emitters
    m.scanner, m.scanOff, m.scanX = scanner, scanOff, 0
    m.frameColor = frameColor
    m.accent2 = accent2
    m.light = light

    -- vida da moldura: halo respira, cantoneiras mudam de cor, scanner vai e volta na borda de cima
    if m.idleConn then pcall(function() m.idleConn:Disconnect() end) end
    m.idleConn = track(RunService.RenderStepped:Connect(function()
        local scr = m.screenPart
        if not (scr and scr.Parent and m.rig) then return end
        local t = os.clock()
        local pulse = (math.sin(t * 1.6) + 1) / 2
        for i = 1, #halos do
            local h = halos[i]
            if h.part.Parent then h.part.Transparency = h.base + pulse * 0.035 end
        end
        local col = Color3.fromRGB(150, 140, 255):Lerp(accent2, (math.sin(t * 0.9) + 1) / 2)
        for i = 1, #brackets do
            if brackets[i].Parent then brackets[i].Color = col end
        end
        m.scanX = math.sin(t * 1.2) * (W / 2 - 1.0)
        if scanner.Parent then
            local k = scr.Size.X / W
            scanner.CFrame = scr.CFrame * CFrame.new(m.scanX * k, scanOff.Y * k, scanOff.Z * k)
        end
    end))

    XT.map3dAttachUI(overlayOnly)
    root.Visible = not overlayOnly
    rootOpen = not overlayOnly
    fab.Visible = false
    if rootScale then rootScale.Scale = 1 end
    if not overlayOnly and refreshLivePreview then refreshLivePreview() end

    XT.map3dStartFollow()
    pcall(XT.map3dIntro, fromScreen)   -- v5.4: animação de entrada (2D -> 3D)

    notify("CATALAGO 3D: tela virada para você — se afastar, ela vem até você.")
    return true
end

---------------------------------------------------------------- TRANSIÇÃO ANIMADA 2D <-> 3D (v5.4)
-- 2D -> 3D: o menu "se solta" da tela (clarão), aparece grudado na câmera e VOA para o lugar dele no mundo
--           (a tela 3D chega com uma faísca de neon). Se o menu estava fechado, ela nasce pequena perto do
--           jogador, girando, e cresce com efeito "pop".
-- 3D -> 2D: a tela 3D recua um pouquinho (antecipação), é SUGADA para a câmera até preencher a vista, o neon
--           vai a branco, dá um clarão e o menu 2D aparece na tela com zoom suave.
-- Tudo roda em RenderStepped (XT.run) e é cancelado se você trocar de modo no meio.

XT.ease = function(a, style, dir)
    return TweenService:GetValue(a, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out)
end

-- executa f(a) com a = 0..1 durante `dur` segundos; done() ao terminar (não roda se for cancelada)
XT.run = function(dur, f, done)
    XT.trans.token += 1
    local my = XT.trans.token
    local t0 = os.clock()
    local conn
    conn = RunService.RenderStepped:Connect(function()
        if my ~= XT.trans.token or not gui.Parent then conn:Disconnect() return end
        local a = math.clamp((os.clock() - t0) / dur, 0, 1)
        local ok = pcall(f, a)
        if not ok then conn:Disconnect() return end
        if a >= 1 then
            conn:Disconnect()
            if done then pcall(done) end
        end
    end)
    track(conn)
end

-- clarão de tela cheia que some sozinho (esconde a troca 2D <-> 3D)
XT.flash = function(color, startT, dur)
    local f = XT.trans.flash
    if not f or not f.Parent then
        f = mk("Frame", {
            Name = "TransFlash", Size = UDim2.fromScale(1, 1), BorderSizePixel = 0,
            BackgroundColor3 = C.accent, BackgroundTransparency = 1, Visible = false,
            Active = false, ZIndex = 900,
        }, gui)
        XT.trans.flash = f
    end
    f.BackgroundColor3 = color or C.accent
    f.BackgroundTransparency = startT or 0.3
    f.Visible = true
    local t = tw(f, dur or 0.45, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quad)
    t.Completed:Connect(function()
        if f.Parent and f.BackgroundTransparency >= 0.99 then f.Visible = false end
    end)
end

-- CFrame da tela 3D "colada" na câmera, de modo que ela preencha a vista (acompanha a câmera ao vivo)
XT.map3dCamCF = function()
    local cam = workspace.CurrentCamera
    if not cam then return nil end
    local vs = cam.ViewportSize
    if vs.Y <= 0 then return nil end
    local t = math.tan(math.rad(cam.FieldOfView) / 2)
    if t <= 0 then return nil end
    local aspect = vs.X / vs.Y
    local d = math.max(9.5 / (2 * t), 16 / (2 * t * aspect))   -- tela inteira visível
    local cf = cam.CFrame
    return CFrame.lookAt(cf.Position + cf.LookVector * d, cf.Position, cf.UpVector)
end

XT.map3dSpark = function(part)
    pcall(function()
        local pe = Instance.new("ParticleEmitter")
        pe.Rate = 0
        pe.Lifetime = NumberRange.new(0.5, 0.9)
        pe.Speed = NumberRange.new(8, 18)
        pe.SpreadAngle = Vector2.new(180, 180)
        pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0) })
        pe.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
        pe.LightEmission = 1
        pe.Color = ColorSequence.new(C.accent, Color3.new(1, 1, 1))
        pe.Parent = part
        pe:Emit(30)
    end)
end

-- ENTRADA no mundo (2D -> 3D)
XT.map3dIntro = function(fromScreen)
    local m = XT.map3d
    local screen = m.screenPart
    if not (screen and screen.Parent and m.rig) then return end
    local _, char = getHum()
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    m.glideTok = (m.glideTok or 0) + 1   -- v5.17: cancela um "vir ate voce" em andamento
    local finalCF = screen.CFrame
    local camCF = fromScreen and XT.map3dCamCF() or nil
    local startCF, s0, dur, style
    if camCF then
        startCF, s0, dur, style = camCF, 1, 0.65, Enum.EasingStyle.Quint
    else
        local rot = finalCF - finalCF.Position
        startCF = (rot + (hrp.Position + Vector3.new(0, 2.5, 0) + hrp.CFrame.LookVector * 2.5))
            * CFrame.Angles(0, math.rad(-90), 0)
        s0, dur, style = 0.02, 0.75, Enum.EasingStyle.Back
    end

    local white, fc = Color3.new(1, 1, 1), m.frameColor or C.accent
    local function place(e, a)
        XT.map3dPlace(startCF:Lerp(finalCF, e), s0 + (1 - s0) * e)
        XT.map3dTint(white:Lerp(fc, math.clamp(a * 1.4, 0, 1)))
        if m.light then m.light.Brightness = 1.6 + (1 - a) * 4 end
    end

    m.tweening = true          -- segura o "segue o jogador" enquanto anima
    place(0, 0)
    XT.run(dur, function(a)
        place(XT.ease(a, style, Enum.EasingDirection.Out), a)
    end, function()
        place(1, 1)
        m.tweening = false
        XT.map3dSpark(screen)
    end)
end

-- SAÍDA do mundo (3D -> 2D): chama done() quando a tela 3D chegar na câmera
XT.map3dOutro = function(done)
    local m = XT.map3d
    local screen = m.screenPart
    if not (screen and screen.Parent and m.rig and XT.map3dCamCF()) then
        if done then done() end
        return
    end
    m.glideTok = (m.glideTok or 0) + 1
    local startCF = screen.CFrame
    local white, fc = Color3.new(1, 1, 1), m.frameColor or C.accent
    m.tweening = true
    XT.trans.outro = true
    XT.run(0.6, function(a)
        local target = XT.map3dCamCF()
        if not target then return end
        local e = XT.ease(a, Enum.EasingStyle.Back, Enum.EasingDirection.In)
        XT.map3dPlace(startCF:Lerp(target, e), 1)
        XT.map3dTint(fc:Lerp(white, math.clamp(a * 1.2, 0, 1)))
        if m.light then m.light.Brightness = 1.6 + a * 4 end
    end, function()
        XT.trans.outro = false
        if done then done() end
    end)
end

-- v5.5: MINIMIZAR no modo 3D. A tela do mapa recua um pouco (antecipação), encolhe e VOA até o lugar da pílula
-- na tela (o ponto 3D é calculado por raio da câmera, acompanha a câmera ao vivo), o neon vai a branco e
-- só então a tela 3D é destruída e a pílula aparece com o pop de sempre. Chama done() ao chegar.
XT.map3dMinOutro = function(done)
    local m = XT.map3d
    local screen = m.screenPart
    if not (screen and screen.Parent and m.rig and workspace.CurrentCamera and XT.miniTarget) then
        if done then done() end
        return
    end
    m.glideTok = (m.glideTok or 0) + 1
    local startCF = screen.CFrame
    m.minActive = true
    local white, fc = Color3.new(1, 1, 1), m.frameColor or C.accent
    local DEPTH = 8   -- studs à frente da câmera onde a tela "pousa" sobre a pílula
    -- CFrame e escala finais: tela minúscula centrada no pixel da pílula, virada para a câmera
    local function target()
        local c = workspace.CurrentCamera
        if not c then return nil end
        local vs = c.ViewportSize
        if vs.X <= 0 or vs.Y <= 0 then return nil end
        local center, psz = XT.miniTarget()
        local ray = c:ViewportPointToRay(center.X, center.Y)
        local pos = ray.Origin + ray.Direction * DEPTH
        local tn = math.tan(math.rad(c.FieldOfView) / 2)
        local worldH = 2 * DEPTH * tn
        local worldW = worldH * vs.X / vs.Y
        local k = math.max(psz.X / vs.X * worldW / 16, psz.Y / vs.Y * worldH / 9.5)   -- 16 x 9.5 = tamanho da tela 3D
        return CFrame.lookAt(pos, c.CFrame.Position, c.CFrame.UpVector), math.clamp(k, 0.01, 1)
    end

    m.tweening = true            -- segura o "segue o jogador" enquanto anima
    XT.trans.minimizing = true
    XT.run(0.6, function(a)
        local tcf, kEnd = target()
        if not tcf then return end
        local e = XT.ease(a, Enum.EasingStyle.Back, Enum.EasingDirection.In)       -- recua e dispara
        local ek = XT.ease(a, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut)  -- encolhe suave
        XT.map3dPlace(startCF:Lerp(tcf, e), 1 + (kEnd - 1) * ek)
        XT.map3dTint(fc:Lerp(white, math.clamp(a * 1.3, 0, 1)))
        if m.light then m.light.Brightness = 1.6 + a * 4 end
    end, function()
        XT.trans.minimizing = false
        m.minActive = nil
        XT.flash(C.accent, 0.85, 0.3)
        if done then done() end
    end)
end

-- se o jogador reabrir o catálogo no meio da animação de minimizar: cancela e a tela volta inteira ao lugar
XT.map3dCancelMin = function()
    local m = XT.map3d
    XT.trans.token += 1
    XT.trans.minimizing = false
    m.tweening = false
    local screen = m.screenPart
    if m.minActive and screen and screen.Parent and m.rig then
        XT.map3dPlace(screen.CFrame, 1)   -- tamanho cheio de volta
        XT.map3dTint(m.frameColor or C.accent)
        if m.light then m.light.Brightness = 1.6 end
        local _, char = getHum()
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then XT.map3dMoveTo(XT.map3dTargetCF(hrp), false) end
    end
    m.minActive = nil
end

-- vai para o modo 3D (menu 2D da tela -> tela 3D no mapa)
XT.go3D = function(overlayOnly)
    local m = XT.map3d
    if m.model and m.model.Parent then
        -- já está em 3D; se estava voltando para 2D e o jogador desistiu, a tela volta para o lugar
        if XT.trans.outro then
            XT.trans.token += 1
            XT.trans.outro = false
            m.tweening = false
            local _, char = getHum()
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            XT.map3dTint(m.frameColor or C.accent)
            if m.light then m.light.Brightness = 1.6 end
            if hrp then XT.map3dMoveTo(XT.map3dTargetCF(hrp), false) end
        end
        return
    end
    -- v5.9: launcher / quick menu na tela 2D tambem "voam" para o mundo junto com a tela 3D
    local fromScreen = ((rootOpen and root.Visible) or XT.ov.launcher or XT.ov.quick) and XT.map3dCamCF() ~= nil
    fromScreen = fromScreen and true or false
    if fromScreen then XT.flash(C.accent, 0.15, 0.55) end
    -- v5.26: com o launcher aberto a tela 3D nasce SEM o catalogo (so serve de fundo do launcher / quick menu)
    if XT.map3dBuild(fromScreen, overlayOnly and true or nil) and overlayOnly then XT.ov.own = true end
end

-- vai para o modo 2D (tela 3D no mapa -> menu 2D na tela)
XT.go2D = function()
    local m = XT.map3d
    if m.model and m.model.Parent and rootOpen and XT.map3dCamCF() then
        if XT.trans.outro then return end
        XT.map3dOutro(function()
            XT.flash(C.accent, 0.1, 0.55)
            XT.map3dDestroy()                 -- devolve o catálogo para a ScreenGui
            root.Visible = true
            rootOpen = true
            if fab then fab.Visible = false end
            rootScale.Scale = 1.12
            tw(rootScale, 0.5, { Scale = 1 }, Enum.EasingStyle.Quint)
            if refreshLivePreview then refreshLivePreview() end
        end)
        return
    end
    -- sem 3D aberto (ou menu fechado): troca direta, sem animação
    local wasOpen = rootOpen
    XT.map3dDestroy()
    root.Visible = wasOpen
    if fab then fab.Visible = not wasOpen and not XT.skinsOnly and not XT.ov.launcher end   -- v5.26
    if wasOpen and refreshLivePreview then refreshLivePreview() end
end

XT.applyDisplayMode = function(overlayOnly)
    if XT.cfg.mode == "map3d" then
        XT.go3D(overlayOnly)
    else
        XT.go2D()
    end
end

modeScreenBtn.MouseButton1Click:Connect(function()
    XT.cfg.mode = "screen"
    XT.cfgSave()
    refreshModeUI()
    XT.cfgClose()   -- v5.4: fecha o painel p/ a animação de transição aparecer inteira
    XT.applyDisplayMode()
    notify("Modo: CATALAGO na tela.")
end)
modeMapBtn.MouseButton1Click:Connect(function()
    XT.cfg.mode = "map3d"
    XT.cfgSave()
    refreshModeUI()
    XT.cfgClose()   -- v5.4: fecha o painel p/ a animação de transição aparecer inteira
    XT.applyDisplayMode()
    notify("Modo: CATALAGO 3D no mapa (menu inteiro).")
end)

-- no respawn, remonta a loja 3D se o modo estiver ativo
-- v5.26: so remonta o que ESTAVA aberto antes do respawn. Antes remontava o catalogo inteiro sempre (ele "abria sozinho").
track(LP.CharacterAdded:Connect(function()
    local wasRoot, wasQuick = rootOpen, XT.ov.quick
    task.delay(2.8, function()
        if XT.cfg.mode ~= "map3d" or not gui.Parent then return end
        if wasRoot then
            XT.map3dBuild(nil, false)
        elseif wasQuick then
            if XT.map3dBuild(nil, true) then XT.ov.own = true end   -- so o quick menu, sem o catalogo
        end
    end)
end))

---------------------------------------------------------------- toggle / unload
local function unload()
    active = false
    pcall(XT.guardClear)
    pcall(function()
        if XT.map3dDetachUI then XT.map3dDetachUI() end
        if XT.map3dDestroy then XT.map3dDestroy() end
    end)
    local folder = workspace:FindFirstChild("CATALAGO_MAP3D")
    if folder then pcall(function() folder:Destroy() end) end
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    if charConn then charConn:Disconnect() end
    pcall(function() if XT.wheelDestroy then XT.wheelDestroy() end end)
    gui:Destroy()
    genv.__CATALAGO_UNLOAD = nil
end
genv.__CATALAGO_UNLOAD = unload

exitBtn.MouseButton1Click:Connect(unload)
track(UIS.InputBegan:Connect(function(input, gp)
    if input.KeyCode == Enum.KeyCode.RightControl and not UIS:GetFocusedTextBox() and not XT.tutOn then
        toggleRoot()
    end
end))

---------------------------------------------------------------- MENU LAUNCHER (v5.1)
-- Aparece ANTES de tudo. Duas opções: "CATÁLOGO FULL" abre o menu normal; "SKINS SALVAS" abre o quick-menu.
-- /CTopen abre o quick-menu de skins salvas enquanto o catálogo está escondido.
-- Ao selecionar uma skin no quick-menu o menu fecha; ao usar outra skin fecha também.
-- No respawn a skin continua sendo reaplicada normalmente (active=true).

local launcherOpen = false
local quickMenuOpen = false

-- ===== QUICK MENU DE SKINS SALVAS =====
local quickGui = mk("Frame", {
    Name = "CT_QuickMenu",
    Size = UDim2.fromOffset(320, 420),
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    BackgroundColor3 = C.bg,
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 500,
}, gui)
corner(quickGui, 14)
mk("UIStroke", { Color = C.accent, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Transparency = 0.2 }, quickGui)
lip(quickGui, 6)

-- sombra
-- v5.2 FIX overlay: a sombra era filha de `gui` (tela inteira) e nascia VISIVEL -> escurecia a tela toda apos o menu inicial.
-- Agora tem o tamanho do quick menu (320x420 + 12) e nasce escondida; so aparece em openQuickMenu.
local qShadow = mk("Frame", {
    Size = UDim2.fromOffset(332, 432),
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    BackgroundColor3 = C.shadow,
    BorderSizePixel = 0,
    Visible = false, Active = false,
    ZIndex = 499,
}, gui)
corner(qShadow, 16)
XT.overlay(quickGui) XT.overlay(qShadow)   -- v5.9: quick menu aparece na tela 3D quando o modo e 3D no mapa
mk("UIGradient", {
    Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1) }),
    Rotation = 90,
}, qShadow)

local qScale = mk("UIScale", { Scale = 0.9 }, quickGui)

-- cabeçalho
local qHead = mk("Frame", {
    Size = UDim2.new(1, 0, 0, 52),
    BackgroundTransparency = 1,
    ZIndex = 501,
}, quickGui)
mk("TextLabel", {
    Text = "⚡  SKINS SALVAS", Size = UDim2.new(1, -50, 0, 28),
    Position = UDim2.fromOffset(16, 12),
    BackgroundTransparency = 1, TextColor3 = C.accent,
    Font = Enum.Font.GothamBlack, TextSize = 18,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 502,
}, qHead)
mk("TextLabel", {
    Text = "Escolha uma skin para equipar", Size = UDim2.new(1, -50, 0, 16),
    Position = UDim2.fromOffset(16, 36),
    BackgroundTransparency = 1, TextColor3 = C.dim,
    Font = Enum.Font.Gotham, TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 502,
}, qHead)
local qCloseBtn = button("✕", quickGui, UDim2.fromOffset(32, 32), UDim2.new(1, -40, 0, 10), C.btn)
qCloseBtn.TextSize = 14
qCloseBtn.ZIndex = 503

-- separador
mk("Frame", {
    Size = UDim2.new(1, -32, 0, 1),
    Position = UDim2.fromOffset(16, 52),
    BackgroundColor3 = C.rim, BorderSizePixel = 0, ZIndex = 501,
}, quickGui)

-- lista de skins
local qList = mk("ScrollingFrame", {
    Size = UDim2.new(1, -16, 1, -66),
    Position = UDim2.fromOffset(8, 58),
    BackgroundTransparency = 1, BorderSizePixel = 0,
    ScrollBarThickness = 4,
    CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ZIndex = 501,
}, quickGui)
mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, qList)
mk("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4), PaddingBottom = UDim.new(0, 6) }, qList)

-- v5.25: sem rodape. O catalogo completo abre pelo launcher.


-- v5.9: no modo 3D o quick menu aparece NA tela 3D (o mesmo SurfaceGui do catalogo).
-- alone = true: so o quick menu, sem o catalogo por tras (launcher "Skins salvas" ou /CTopen com o catalogo fechado).
-- Se nao existe tela 3D, monta uma so para ele (XT.ov.own) e ela some quando o quick menu fecha.
local function openQuickMenu(alone)
    quickMenuOpen = true
    XT.ov.quick = true
    if XT.cfg.mode == "map3d" then
        local m = XT.map3d
        if not (m.model and m.model.Parent) then
            if XT.map3dBuild(false, true) then XT.ov.own = true end
        elseif alone and rootOpen then
            -- a tela 3D ja esta aberta com o catalogo (ex.: aberta por tras do launcher): esconde o catalogo
            rootToken += 1
            rootOpen = false
            root.Visible = false
            XT.ov.own = true
        end
    end
    qShadow.Visible = true
    quickGui.Visible = true
    qScale.Scale = 0.88
    tw(qScale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
end

-- keep = true: nao desmonta a tela 3D (o catalogo vai abrir em seguida)
local function closeQuickMenu(keep)
    quickMenuOpen = false
    XT.ov.quick = false
    local t = tw(qScale, 0.2, { Scale = 0.88 }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
    t.Completed:Connect(function()
        quickGui.Visible = false
        qShadow.Visible = false
    end)
    task.delay(0.5, function()
        if not quickMenuOpen then quickGui.Visible = false qShadow.Visible = false end
    end)
    if XT.ov.own then
        XT.ov.own = false
        if keep ~= true then
            -- a tela 3D existia so por causa do quick menu: depois da animacao de fechar, ela some
            task.delay(0.25, function()
                if not quickMenuOpen and not rootOpen and not XT.ov.launcher and XT.cfg.mode == "map3d" then
                    XT.map3dDestroy()
                end
            end)
        end
    end
end

local function buildQuickList()
    for _, c in ipairs(qList:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
    if not FS_OK then
        mk("TextLabel", {
            Text = "Executor sem funções de arquivo.\nUse o Catálogo Completo.", Size = UDim2.new(1, 0, 0, 60),
            BackgroundTransparency = 1, TextColor3 = C.bad, Font = Enum.Font.GothamMedium,
            TextSize = 13, TextWrapped = true, ZIndex = 502,
        }, qList)
        return
    end
    local ok, files = pcall(function() return listfiles(PRESETS) end)
    if not ok or #files == 0 then
        mk("TextLabel", {
            Text = "Nenhuma skin salva encontrada.\nPara salvar skins, escolha CATÁLOGO FULL ao abrir o script (aba PRESETS).", Size = UDim2.new(1, 0, 0, 60),
            BackgroundTransparency = 1, TextColor3 = C.dim, Font = Enum.Font.Gotham,
            TextSize = 13, TextWrapped = true, ZIndex = 502,
        }, qList)
        return
    end
    local names = {}
    for _, f in ipairs(files) do
        local n = tostring(f):match("([^/\\]+)%.json$")
        if n then names[#names + 1] = n end
    end
    table.sort(names)

    -- v5.25: UM toque escolhe a skin e fecha o menu. Sem botao "Usar"/"Desequipar".
    local function pick(skinName)
        local st = readPreset(skinName)
        if not st then return end
        state = deepcopy(st)
        active = true
        equippedPreset = skinName
        scheduleApply()
        closeQuickMenu()
    end
    local function makeRow(idx, title, on, onTap)
        local row = mk("TextButton", {
            Text = "", AutoButtonColor = false, Size = UDim2.new(1, 0, 0, 46),
            BackgroundColor3 = on and Color3.fromRGB(28, 28, 50) or C.card,
            BorderSizePixel = 0, LayoutOrder = idx, ZIndex = 502,
        }, qList)
        corner(row, 10)
        mk("UIStroke", { Color = on and C.accent or C.rim, Thickness = on and 2 or 1,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Transparency = on and 0.1 or 0.5 }, row)
        mk("TextLabel", {
            Text = title, Size = UDim2.new(1, -52, 1, 0), Position = UDim2.fromOffset(14, 0),
            BackgroundTransparency = 1, TextColor3 = on and C.accent or C.text,
            Font = on and Enum.Font.GothamBold or Enum.Font.GothamMedium, TextSize = 15,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 503,
        }, row)
        if on then
            mk("TextLabel", {
                Text = "✓", Size = UDim2.fromOffset(32, 46), Position = UDim2.new(1, -38, 0, 0),
                BackgroundTransparency = 1, TextColor3 = C.good, Font = Enum.Font.GothamBold,
                TextSize = 20, ZIndex = 503,
            }, row)
        end
        row.MouseButton1Click:Connect(onTap)
    end

    -- skin equipada: uma linha no topo para voltar ao avatar normal
    local o = 0
    if equippedPreset then
        o += 1
        makeRow(o, "↩  Avatar normal", false, function()
            unequipAll()
            closeQuickMenu()
        end)
    end
    for _, skinName in ipairs(names) do
        o += 1
        local isEq = equippedPreset == skinName
        makeRow(o, skinName, isEq, function()
            if isEq then closeQuickMenu() return end   -- ja esta equipada: so fecha
            pick(skinName)
        end)
    end
end

qCloseBtn.MouseButton1Click:Connect(function() closeQuickMenu() end)

-- /CTopen abre o quick menu de skins salvas
track(Players.LocalPlayer.Chatted:Connect(function(msg)
    if msg:lower() == "/ctopen" then
        buildQuickList()
        openQuickMenu(not rootOpen)   -- v5.9: catalogo fechado => no modo 3D so o quick menu na tela do mapa
    elseif msg:lower() == "/ctrig" then   -- v5.2: relatorio do rig no Output (F9)
        task.spawn(function()
            local ok, L, bad = pcall(XT.rigCheck)
            if ok then
                for _, ln in ipairs(L) do print("[CAT rig] " .. ln[1]) end
                notify(bad == 0 and "Rig verificado: sem problemas (detalhes no Output)." or (bad .. " problema(s) de rig: veja o Output (F9)."))
            end
        end)
    end
end))

-- também ouvir via UIS (chat bloqueado em alguns executors): digitar /CTopen no chat
-- já cobre o CharacterAdded para re-equip (hookChar já faz isso)

-- ===== TELA LAUNCHER =====
local launcher = mk("Frame", {
    Name = "CT_Launcher",
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Color3.fromRGB(8, 8, 16),
    BorderSizePixel = 0,
    Visible = true,
    ZIndex = 1000,
}, gui)
XT.overlay(launcher)   -- v5.9: no modo 3D o launcher aparece na tela 3D (ela sobe junto com a animacao de entrada)

-- Fundo com partículas/grid decorativo
do
    local grid = mk("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 1000,
    }, launcher)
    for i = 1, 8 do
        mk("Frame", {
            Size = UDim2.new(0, 1, 1, 0),
            Position = UDim2.fromScale(i / 9, 0),
            BackgroundColor3 = Color3.fromRGB(40, 40, 70),
            BorderSizePixel = 0, ZIndex = 1000,
        }, grid)
    end
    for i = 1, 6 do
        mk("Frame", {
            Size = UDim2.new(1, 0, 0, 1),
            Position = UDim2.fromScale(0, i / 7),
            BackgroundColor3 = Color3.fromRGB(40, 40, 70),
            BorderSizePixel = 0, ZIndex = 1000,
        }, grid)
    end
    -- Overlay escuro sobre a grade
    local ov = mk("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(8, 8, 16),
        BackgroundTransparency = 0.35, BorderSizePixel = 0, ZIndex = 1001,
    }, launcher)
end

-- Painel central
local lPanel = mk("Frame", {
    Size = UDim2.fromOffset(440, 380),
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    BackgroundColor3 = Color3.fromRGB(14, 14, 24),
    BorderSizePixel = 0,
    ZIndex = 1002,
}, launcher)
corner(lPanel, 20)
mk("UIStroke", { Color = C.accent, Thickness = 2.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Transparency = 0.15 }, lPanel)
lip(lPanel, 8)

local lScale = mk("UIScale", { Scale = 0.85 }, lPanel)
tw(lScale, 0.5, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0.1)

-- Logo / título
mk("TextLabel", {
    Text = "CATÁLOGO", Size = UDim2.new(1, 0, 0, 52),
    Position = UDim2.fromOffset(0, 28),
    BackgroundTransparency = 1, TextColor3 = C.accent,
    Font = Enum.Font.GothamBlack, TextSize = 42,
    TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 1003,
}, lPanel)
mk("TextLabel", {
    Text = "AVATAR EDITOR  ·  v5.2", Size = UDim2.new(1, 0, 0, 20),
    Position = UDim2.fromOffset(0, 78),
    BackgroundTransparency = 1, TextColor3 = C.dim,
    Font = Enum.Font.GothamBold, TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 1003,
}, lPanel)

-- Linha divisória
mk("Frame", {
    Size = UDim2.new(0.7, 0, 0, 1),
    AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.new(0.5, 0, 0, 108),
    BackgroundColor3 = C.rim, BorderSizePixel = 0, ZIndex = 1003,
}, lPanel)

-- Subtítulo
mk("TextLabel", {
    Text = "Escolha como deseja abrir:", Size = UDim2.new(1, -48, 0, 20),
    Position = UDim2.fromOffset(24, 122),
    BackgroundTransparency = 1, TextColor3 = C.dim,
    Font = Enum.Font.Gotham, TextSize = 13,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 1003,
}, lPanel)

-- ===== Botão 1: CATÁLOGO FULL =====
local btnFull = mk("TextButton", {
    Text = "", Size = UDim2.new(1, -48, 0, 88),
    Position = UDim2.fromOffset(24, 148),
    BackgroundColor3 = C.accent, BorderSizePixel = 0,
    AutoButtonColor = false, ZIndex = 1003,
}, lPanel)
corner(btnFull, 14)
lip(btnFull, 6)
mk("UIStroke", { Color = Color3.fromRGB(140, 120, 255), Thickness = 1.5,
    ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Transparency = 0.3 }, btnFull)

local bfSc = mk("UIScale", { Scale = 1, Name = "Press" }, btnFull)
btnFull.MouseEnter:Connect(function() tw(bfSc, 0.13, { Scale = 1.025 }) end)
btnFull.MouseLeave:Connect(function() tw(bfSc, 0.13, { Scale = 1 }) end)
btnFull.MouseButton1Down:Connect(function() tw(bfSc, 0.07, { Scale = 0.97 }) end)
btnFull.MouseButton1Up:Connect(function() tw(bfSc, 0.22, { Scale = 1.03 }, Enum.EasingStyle.Back) end)

mk("TextLabel", {
    Text = "🗂  CATÁLOGO FULL", Size = UDim2.new(1, -20, 0, 28),
    Position = UDim2.fromOffset(10, 12),
    BackgroundTransparency = 1, TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBlack, TextSize = 20,
    TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 1004,
}, btnFull)
mk("TextLabel", {
    Text = "Acesse todas as abas: acessórios, roupas,\nbody, emotes, favoritos e presets.", Size = UDim2.new(1, -20, 0, 36),
    Position = UDim2.fromOffset(10, 44),
    BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(210, 205, 255),
    Font = Enum.Font.Gotham, TextSize = 12, TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 1004,
}, btnFull)

-- ===== Botão 2: SKINS SALVAS =====
local btnSkins = mk("TextButton", {
    Text = "", Size = UDim2.new(1, -48, 0, 88),
    Position = UDim2.fromOffset(24, 248),
    BackgroundColor3 = Color3.fromRGB(28, 28, 52), BorderSizePixel = 0,
    AutoButtonColor = false, ZIndex = 1003,
}, lPanel)
corner(btnSkins, 14)
lip(btnSkins, 6)
mk("UIStroke", { Color = C.good, Thickness = 1.8,
    ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Transparency = 0.25 }, btnSkins)

local bsSc = mk("UIScale", { Scale = 1, Name = "Press" }, btnSkins)
btnSkins.MouseEnter:Connect(function() tw(bsSc, 0.13, { Scale = 1.025 }) end)
btnSkins.MouseLeave:Connect(function() tw(bsSc, 0.13, { Scale = 1 }) end)
btnSkins.MouseButton1Down:Connect(function() tw(bsSc, 0.07, { Scale = 0.97 }) end)
btnSkins.MouseButton1Up:Connect(function() tw(bsSc, 0.22, { Scale = 1.03 }, Enum.EasingStyle.Back) end)

mk("TextLabel", {
    Text = "⚡  SKINS SALVAS", Size = UDim2.new(1, -20, 0, 28),
    Position = UDim2.fromOffset(10, 12),
    BackgroundTransparency = 1, TextColor3 = C.good,
    Font = Enum.Font.GothamBlack, TextSize = 20,
    TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 1004,
}, btnSkins)
mk("TextLabel", {
    Text = "Acesse rapidamente suas skins salvas\ne equipe com um toque. Fecha sozinho!", Size = UDim2.new(1, -20, 0, 36),
    Position = UDim2.fromOffset(10, 44),
    BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(160, 220, 180),
    Font = Enum.Font.Gotham, TextSize = 12, TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 1004,
}, btnSkins)

-- Dica inferior
mk("TextLabel", {
    Text = "💡  Dica: use /CTopen a qualquer momento para abrir as Skins Salvas",
    Size = UDim2.new(1, -48, 0, 28),
    Position = UDim2.new(0, 24, 1, -38),
    BackgroundTransparency = 1, TextColor3 = C.dim,
    Font = Enum.Font.Gotham, TextSize = 11, TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 1003,
}, lPanel)

local function closeLauncher()
    launcherOpen = false
    XT.ov.launcher = false
    if not launcher.Parent then return end
    launcher.Active = false
    local t = tw(lScale, 0.22, { Scale = 0.9 }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
    t.Completed:Connect(function() launcher:Destroy() end)
    task.delay(0.6, function() if launcher.Parent then launcher:Destroy() end end)   -- v5.2: garante que o fundo escuro some mesmo se o tween nao completar
end

btnFull.MouseButton1Click:Connect(function()
    XT.skinsOnly = false
    closeLauncher()
    task.delay(0.18, showRoot)
end)

btnSkins.MouseButton1Click:Connect(function()
    XT.skinsOnly = true   -- v5.26: o catalogo nao interfere: sem botao, sem abrir no respawn; so /CTopen
    closeLauncher()
    task.delay(0.18, function()
        buildQuickList()
        openQuickMenu(true)   -- v5.9: modo 3D => so o quick menu na tela do mapa (sem o catalogo por tras)
    end)
end)

-- v5.2: botao "Tutorial" no menu inicial. Antes o tutorial so reaparecia apagando tutorial_done.txt (impossivel no celular).
do
    local tutLauncherBtn = button("❓ Tutorial", lPanel, UDim2.fromOffset(92, 26), UDim2.new(1, -104, 0, 12), C.btn)
    tutLauncherBtn.ZIndex = 1004
    tutLauncherBtn.TextSize = 12
    tutLauncherBtn.MouseButton1Click:Connect(function()
        closeLauncher()
        task.delay(0.18, showRoot)
        task.delay(1.6, function()
            if gui.Parent and not XT.tutOn then XT.runTutorial() end
        end)
    end)
end

---------------------------------------------------------------- init
-- input boxes: sem lip (são campos de texto, não botões)
-- NÃO chama showRoot() aqui: o launcher cuida disso
launcherOpen = true
XT.ov.launcher = true
task.spawn(function()
    local hum
    repeat
        hum = getHum()
        if not hum then task.wait(0.2) end
    until hum
    if LP.Character then task.spawn(hookChar, LP.Character) end
    track(LP.CharacterAdded:Connect(function(c) task.spawn(hookChar, c, true) end))
    -- tutorial só corre depois que o usuário abrir o catálogo completo
    task.delay(1.0, function()
        if gui.Parent and XT.applyDisplayMode then XT.applyDisplayMode(XT.ov.launcher) end   -- v5.26: launcher aberto => tela 3D sem catalogo
    end)
end)
