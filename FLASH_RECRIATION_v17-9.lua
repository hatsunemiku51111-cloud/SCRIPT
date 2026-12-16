-- =========================================================
-- FLASH UNIFICADO v18.0 (v98 - vibração: borrão, som com fade, 10 clones, vibração lenta na Speed Force)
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
    -- Controle total de velocidade (acaba com o deslize em velocidade alta)
    ControleDe         = 20,         -- liga o controle quando a velocidade passa disso
    RespostaAcel       = 30,         -- aceleração / curvas: maior = mais preso ao comando (math.huge = instantâneo)
    RespostaFreio      = math.huge,  -- frenagem ao soltar o controle: math.huge = para na hora; ~15 = desliza um pouco
    ControleNoAr       = 0,          -- 0 = mantém a inércia no ar; ~4 = permite curvar no ar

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

    -- Dimensão da Speed Force (fenda no tecido temporal)
    DimAtiva     = true,
    DimBotao     = 850,    -- a partir desta velocidade aparece o botão ABRIR SPEED FORCE DIMENSION
    DimBotaoFica = 2,      -- segundos que o botão continua na tela se a velocidade cair
    DimAbrir     = 0.7,    -- duração da fenda se rasgando depois de tocar no botão (s)
    DimDistancia = 90,     -- distância da fenda à sua frente enquanto ela abre (studs)
    DimDistLock  = 200,    -- ao rasgar, a fenda salta pra esta distância e fica fixa (você corre até ela)
    DimTimeout   = 2,      -- segundos esperando você ENTRAR na fenda; passou disso sem entrar, ela fecha (s)
    DimVidro     = false,  -- quebra de vidro na tela ao atravessar (desligada)
    DimContorno  = false,  -- contorno em volta da fenda (bordas, rachaduras, raios, luzes correndo). false = só o espelho/interior
    DimSomAbrir  = "rbxassetid://122252210397654",   -- som da fenda abrindo
    DimFechar    = 0.9,    -- duração da fenda se fechando: as duas bordas costuram até o meio (s)
    DimFendaTam  = 0.4,    -- tamanho da fenda (0.4 = 32 studs de altura; 0.25 = 20). Maior também ajuda a não sumir em gráfico baixo
    DimFendaEstilo = "aleatorio", -- "aleatorio" | "rasgo" (Rasgo temporal) | "x" (Corte em X)
    DimFendaTipo = "aleatoria", -- "aleatoria" | "de_pe" | "deitada" | "diagonal_esq" | "diagonal_dir" | "inclinada_esq" | "inclinada_dir"
    DimFendaLuz  = false,  -- true = a fenda ilumina o chão e as paredes em volta
    DimFendaVida = 1,      -- animação do interior (névoa girando, brilho pulsando). 0 = parado, 2 = bem forte
    -- Quebra da realidade: a fenda estilhaça o mundo e, ao fechar, os pedaços se remontam
    DimQuebraRealidade = true,  -- true = cacos viram pedaços do mundo e se remontam ao fechar; false = vidro azul que some (v87)
    DimRemontagem      = 1.5,   -- duração do fechamento com remontagem (s); sem a quebra de realidade vale DimFechar
    DimHitStop         = 0.1,   -- pausa de impacto antes dos cacos explodirem (s)
    DimCacosCorMundo   = true,  -- cada caco pega a cor/material do que está atrás dele (false = vidro azul)
    DimCacosSolda      = true,  -- ao encaixar, o caco pisca branco e solta faíscas
    DimTrincas         = "breve", -- trincas em teia (a "grade"): "breve" = só no rasgo e somem logo após o estouro | "sempre" | "nunca"
    DimAltura    = 7000,   -- altura (Y) onde a dimensão é montada (longe de tudo)
    DimRaio      = 1100,    -- alcance dos riscos de velocidade da dimensão
    DimStreaks   = 60,     -- riscos finos de velocidade (reduza se o celular travar)
    DimNuvens    = 90,     -- nuvens do Big Bang (reduza para 60 se o celular travar)
    DimEstrelas  = 5000,   -- estrelas do céu da dimensão (máx. 5000)
    DimFluxo     = 120,    -- a Speed Force "corre" pra trás mesmo com você parado (studs/s)
    DimRecentrar = 12000,  -- recentra o mundo da dimensão se você correr tão longe (evita perda de precisão)
    DimTecla     = Enum.KeyCode.N,
    DimAtalho    = true,   -- tecla N abre a fenda na hora (entrar / sair), mesmo sem velocidade
    DimPrevia      = true, -- dentro da dimensão, a fenda de saída mostra uma prévia de onde você vai sair
    DimPreviaRaio  = 170,  -- raio (studs) do mapa copiado em volta do ponto de saída
    DimPreviaPecas = 300,  -- máximo de peças copiadas pra prévia (reduza se o celular travar)
    DimTempestade  = false, -- tempestade de raios gigantes no céu da dimensão (DESLIGADA; true = volta a aparecer)
    DimTempestadeRaios = 6,    -- raios ao mesmo tempo (reduza se o celular travar)
    DimTempestadeForca = 1,    -- espessura dos raios (1 = padrão; 0.5 = mais finos)
    DimCorrida     = true, -- fantasma com vida própria na dimensão
    DimCorridaRaiosAzuis = true, -- true = raios de velocidade do fantasma azuis (combinam com ele); false = mesma cor dos seus
    DimCorridaVel  = 40,   -- acima disso o fantasma considera que você está correndo
    -- Aparição rara do fantasma
    DimFantasmaVel       = 600,  -- surge a partir desta velocidade e fica até você cair abaixo dela
    DimFantasmaChance    = 0.15, -- chance em cada sorteio (0.15 = 15%)
    DimFantasmaSorteio   = 4,    -- segundos em alta velocidade entre um sorteio e outro
    DimFantasmaDescanso  = 25,   -- depois que some, não volta antes disso (s)
    DimFantasmaSumir     = 0.6,  -- duração do desaparecimento (s)
    DimPreviaAoVivo = true, -- a saída na fenda é AO VIVO (jogadores, NPCs, carros, portas...). false = foto parada
    DimPreviaFPS    = 30,   -- atualizações por segundo do ao vivo (20 se o celular travar)
    DimPreviaFatias = 48,  -- faixas do espelho (mais = acompanha melhor cada curva; menos = mais leve. 24 se travar)
    DimJanela       = true, -- a fenda de ENTRADA mostra a dimensão lá dentro (ViewportFrame)
    DimJanelaFatias = 32,   -- faixas da janela de entrada (20 se o celular travar)
    DimFaixaPreta   = 0.14, -- largura do contorno preto da fenda (studs). 0 = sem contorno

    -- Fendas aleatórias DENTRO da dimensão: surgem sozinhas e te levam a algum lugar do mapa
    DimFendasAtiva     = true,
    DimFendasPrimeira  = 3,                 -- segundos até a 1ª fenda depois de entrar
    DimFendasIntervalo = { 35, 50 },        -- sorteia o tempo (s) entre uma fenda e a próxima
    DimFendasTempo     = 12,                -- segundos que cada fenda fica aberta esperando você (a normal é DimTimeout)
    DimFendasDistMin   = 110,               -- a fenda aparece em QUALQUER direção (360°) a partir de você, nesta faixa de distância (studs)
    DimFendasDistMax   = 260,
    DimFendasSeta      = true,              -- triângulo Flash nas bordas da tela apontando pra fenda quando ela está fora da sua visão
    DimFendasDestinos  = { "jogador", "lugar", "aleatorio" },  -- tipos de destino: "jogador" | "lugar" (ilhas/plataformas) | "aleatorio" (ponto qualquer)
    DimFendasRaio      = 2500,              -- raio (studs) do sorteio de pontos aleatórios, a partir de onde você entrou
    DimFendasTopo      = 2000,              -- altura (Y) de onde se procura o chão
    DimFendasAreaMin   = 1500,              -- área mínima (X*Z) para uma peça contar como "lugar/ilha"
    DimFendasAviso     = true,              -- notificação com o destino da fenda
    DimFendasTecla     = Enum.KeyCode.M,    -- DENTRO da dimensão, força uma fenda aleatória na hora (teste)
    DimFendasDebug     = true,              -- avisa no Output (F9) e na tela o que aconteceu com cada fenda

    -- Shiftlock (botão 🔒 ao lado dos outros, ou tecla L)
    ShiftLockSuavidade   = 25,    -- velocidade com que o boneco gira até a câmera (0 = instantâneo)
    ShiftLockTravarMouse = true,  -- PC: trava o mouse no centro enquanto ligado (false = só o boneco gira)
    ShiftLockOffsetX     = 1.8,   -- câmera de ombro: desloca pro lado (+ direita, - esquerda, 0 = centralizada)
    ShiftLockOffsetY     = 0.5,   -- altura extra da câmera no shiftlock
    ShiftLockTransicao   = 4,     -- suavidade ao entrar/sair do shiftlock (menor = mais lento e suave)
    ShiftLockSway        = 1,     -- intensidade do balanço realista (0 = desliga, 1 = normal, 2 = exagerado)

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
local fovDim, shakeDim = 0, 0   -- FOV e tremor extras da fenda da dimensão
local fovZoom, rolDimAlvo, rolDimAtual = 0, 0, 0   -- zoom elástico do rasgo e giro (roll) da câmera ao cruzar a fenda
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
    if SETTINGS.Enabled and SETTINGS.FlashMode and not SETTINGS.CrouchEnabled and not Arrancada.armada then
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
    if Arrancada.armada then return 0 end   -- carregando o arranque: o boneco fica parado na pose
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
    -- a velocidade horizontal segue o comando (direção x WalkSpeed); o Y (pulo/queda/rampa) fica intocado
    local v = root.AssemblyLinearVelocity
    local atual = Vector3.new(v.X, 0, v.Z)
    local alvo = movendo and dir * Humanoid.WalkSpeed or Vector3.zero
    local nova = atual:Lerp(alvo, 1 - math.exp(-taxa * dt))
    if not movendo and nova.Magnitude < 1 then nova = Vector3.zero end
    root.AssemblyLinearVelocity = Vector3.new(nova.X, v.Y, nova.Z)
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
		-- RAIOS DENTRO DO SPEEDTRAIL (ligam junto com o trail, TrailStart)
		NoTrail = true,
		TrailChance = 0.65,  -- fração dos raios dos braços/pernas que vai pro trail (o resto toca o ambiente)
		TrailTremor = 0.6,   -- quanto o raio treme dentro da fita (studs)
		-- CONTATO COM O AMBIENTE
		Rastejo = true,      -- arco que corre pela parede/chão/teto a partir do contato
		Faiscas = true,      -- faíscas e clarão no contato
		LuzNoMapa = false,   -- true = o raio ilumina o cenário (PointLight); false = só o brilho do próprio raio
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
	local taAtual = 0   -- intensidade do rastro usada pelos raios (do jogador ou do fantasma)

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
		-- rastejo na superfície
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
		-- clarão e faíscas no contato (ficam na última ponta do raio)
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

	-- "radar": quais superfícies existem em volta agora (chão, teto, parede esquerda/direita)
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

	-- escolhe uma superfície pro membro e devolve o ponto de contato (um pouco atrás do corpo)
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

	-- histórico de posições dos braços/pernas: é o mesmo caminho que o SpeedTrail desenha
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
		b.f = rand(0.15, 0.85)   -- altura dentro da fita (0 = base, 1 = topo)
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
		-- quanto da fita o raio percorre: cresce com a velocidade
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

		b.normal, b.impacto = nil, false
		b.luz.Enabled = false

		if correndo then
			local origem = b.p0.CFrame:PointToWorldSpace(b.o0)
			b.mundo, b.normal = contato(origem, root, params, b.membro, b.lado)
		end

		-- Dimensão da Speed Force: o chão é invisível e não há superfícies, então cria o ponto de impacto
		if correndo and not b.mundo and root.Position.Y > SETTINGS.DimAltura - 200 then
			local origem = b.p0.CFrame:PointToWorldSpace(b.o0)
			local cf = root.CFrame
			local dir = (cf.RightVector * b.lado * rand(0.2, 0.8) * abre + cf.UpVector * rand(cimaMin, cimaMax)
				+ cf.LookVector * rand(-1.2, -0.3)).Unit
			local alvo = origem + dir * rand(7, 16) * abre
			b.mundo = Vector3.new(alvo.X, math.max(alvo.Y, SETTINGS.DimAltura + 0.1), alvo.Z)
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
		for _, beam in ipairs(b.rbeams) do beam.Enabled = false end
		b.luz.Enabled = false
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
			-- rastejo: caminho quebrado colado na superfície, correndo pra trás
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
			if CFG.LuzNoMapa then   -- luz que o raio acende no cenário (desligada); os raios continuam brilhantes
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

	-- ---------- SOM DOS RAIOS EM MOVIMENTO ----------
	-- toca enquanto os raios de movimento estão ativos: uma passada normal, outra "invertida", e assim por diante,
	-- com crossfade (a próxima começa enquanto a atual some) e fade geral ao ligar/desligar
	local SOM = {
		id = "rbxassetid://9116273112",   -- Lightning Flashes Quick Electrical Bursts 19
		idInvertido = nil,   -- se você tiver o MESMO som já revertido (rbxassetid://...), coloque aqui: toca o áudio de verdade ao contrário
		vol = 0.04,
		tom = 1.4,           -- tonalidade (pitch): 1 = original, menor = mais grave, maior = mais agudo
		xfade = 0.35,        -- duração da transição entre uma passada e outra (s)
		fadeEntrada = 0.15,  -- fade ao começar a correr (s)
		fadeSaida = 0.45,    -- fade ao parar de correr (s)
	}
	local somRaios = { faixas = {}, geral = 0, ligado = false, n = 0, t = os.clock() }

	local function iniciarFaixa(root)
		somRaios.n += 1
		local inv = somRaios.n % 2 == 0   -- 1ª normal, 2ª invertida, 3ª normal...
		local snd = Instance.new("Sound")
		snd.Name = "FlashRaioSom"
		snd.SoundId = (inv and SOM.idInvertido) or SOM.id
		snd.Volume = 0
		snd.RollOffMaxDistance = 300
		local pitch = Instance.new("PitchShiftSoundEffect")
		pitch.Octave = SOM.tom   -- muda só o tom, sem mudar a duração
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
			local xf = math.min(SOM.xfade, len * 0.4)   -- som curto: a transição nunca passa de 40% da duração
			local acabou = (t - f.t0 > 0.5 and not snd.IsPlaying) or (t - f.t0 > len + 3)
			if acabou or not snd.Parent then
				snd:Destroy()
				table.remove(faixas, i)
			else
				-- crossfade: entra rápido, sai nos últimos xfade segundos
				local ent = math.clamp(pos / xf, 0, 1)
				local sai = math.clamp((len - pos) / xf, 0, 1)
				local env = math.min(ent, sai)
				if f.inv and not f.real then
					-- sem asset revertido: imita o "reverse" com swell crescente + afinação subindo
					local k = math.clamp(pos / len, 0, 1)
					env = math.min(env * (0.2 + 0.8 * k * k), 1)
					snd.PlaybackSpeed = 0.8 + 0.3 * k
				end
				snd.Volume = SOM.vol * env * somRaios.geral

				-- a próxima passada (normal/invertida) começa durante a saída desta
				if not f.proximo and querTocar and root and pos >= len - xf then
					f.proximo = true
					iniciarFaixa(root)
				end
			end
		end
	end

	local relogio = os.clock()   -- relógio dos raios: anda mais devagar na Speed Force
	-- um "passo" do sistema de raios. char = boneco (o seu ou o clone do fantasma).
	-- ext (só fantasma) = { vel, frente, ta }: o clone é ancorado, então a velocidade e o rastro vêm da gravação.
	local function passo(dt, char, ext)
		if not ext then dt = dt * math.max(SpeedForce and SpeedForce.escalaMeus() or 1, 0.05) end
		relogio += dt
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local partes, grupos = {}, {}
		if char then partes, grupos = partesCorpo(char) end
		-- margem pequena pra não piscar quando a velocidade oscila perto de 70
		local kJog = ext and 1 or math.max(SpeedForce and SpeedForce.escalaJogador() or 1, 0.05)   -- Speed Force: velocidade nominal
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
				if b.idade >= b.vida or (b.trilha and not comTrail) or not b.p0.Parent or (b.p1 and not b.p1.Parent) then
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
					if comTrail and m.nome ~= "Torso" and rng:NextNumber() < CFG.TrailChance then
						nascerNoTrail(b, lista, m)
					else
						nascer(b, lista, root, true, params, rapido, m)
					end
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
	local ghosts = {}   -- contextos de fantasmas: acompanham a cor do traje
	local function setCor(cor, nucleo)
		CFG.Cor, CFG.Nucleo = cor, nucleo
		pintar(bolts, cor, nucleo)
		for c in pairs(ghosts) do
			if not c.corFixa then pintar(c.bolts, cor, nucleo) end
		end
	end
	local function cores() return CFG.Cor, CFG.Nucleo end

	-- ---------- RAIOS PARA OUTROS BONECOS (fantasma da corrida) ----------
	-- Cada contexto tem a SUA reserva de raios e o SEU estado, mas roda o mesmo código dos seus raios:
	-- raios dos membros, dentro do rastro, corda, contato, faíscas. Por isso ficam idênticos.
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
		-- guarda o estado dos SEUS raios, carrega o do fantasma, roda um passo e devolve tudo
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
        fase = {   -- seta atravessando uma parede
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
    -- se estava em movimento: trava o WalkSpeed e zera a velocidade horizontal no mesmo frame
    updateMovementStats(true)
    local raiz = Humanoid and Humanoid.RootPart
    if raiz then
        local v = raiz.AssemblyLinearVelocity
        raiz.AssemblyLinearVelocity = Vector3.new(0, v.Y, 0)
    end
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
-- DIMENSÃO DA SPEED FORCE: fenda no tecido temporal
--  1) a partir de DimBotao de velocidade aparece o botão ABRIR SPEED FORCE DIMENSION
--  2) ao tocar, a fenda se rasga à sua frente, salta pra longe e fica fixa
--  3) ao atravessar: clarão branco -> você é levado pra dimensão (montada só no seu cliente)
--  4) dentro: vazio de Big Bang (nuvens em todas as direções), raios azuis
--  5) pra sair: corra de novo até o botão aparecer (ou aperte N); a fenda te devolve ao ponto de entrada
--     (a fenda de saída mostra uma PRÉVIA do lugar onde você vai sair, num ViewportFrame)
-- Tudo é local (só você vê a fenda e a dimensão). Peças com nome "Flash..." não entram no replay da Speed Force.
-- =========================================================
local Dimensao = (function()
    local C3 = Color3.fromRGB
    local Debris = game:GetService("Debris")
    local rng = Random.new()
    local TEX_FAISCA = "rbxassetid://241650885"   -- mesma textura do vento da câmera

    local fase = "livre"            -- livre | abrindo | travada | fechando | transicao
    local dentro = false
    local token = 0                 -- invalida transições em andamento (morte/respawn/desligar)
    local riftP, botaoAte = 0, 0    -- progresso da fenda se rasgando (0..1) e até quando o botão fica na tela
    local dirV = Vector3.new(0, 0, -1)
    local eixo = Vector3.new(0, 0, -1)   -- direção FIXA do fluxo da Speed Force (não gira com a câmera)
    local cor, nucleoCor = C3(255, 190, 40), C3(255, 255, 220)

    -- paleta da dimensão: espaço profundo, NÃO usa a cor do traje
    local ESP = {
        azul = C3(70, 140, 255), ciano = C3(130, 225, 255), branco = C3(235, 245, 255),
        roxo = C3(150, 95, 255), marinho = C3(4, 8, 26),
    }

    local pasta, fenda, mundo, hud, previa
    local fenda2                -- segundo corte (só no Corte em X)
    local ABRE_X = math.rad(35) -- abertura de cada corte do X em relação ao eixo
    local guardado              -- Lighting original
    local retorno               -- CFrame de onde você entrou
    local lock                  -- { pos, dir, t0, escala }
    local variante              -- formato da fenda atual (nome em VARIANTES)
    local zoomX, zoomV = 0, 0   -- mola do zoom de rasgo (FOV)
    local bangFlash = 0         -- clarão do estouro (luz + faíscas), decai sozinho
    local fechaLin = 0          -- progresso LINEAR (0..1) do fechamento: os cacos voltam por ele
    local ultVariante

    -- formatos da fenda. roll = giro (graus) em volta do eixo de quem olha; tam = multiplicador do tamanho;
    -- pe = base encostada no chão; senão o centro fica dy studs acima do HumanoidRootPart
    -- perfil = silhueta do rasgo (largura ao longo da altura, u = -1 base .. 1 topo); cor = { borda, branco, arco de raio }
    local PERFIS = {
        lente    = function(u) return math.max(1 - u * u, 0) ^ 0.8 end,                    -- clássico, fino nas pontas
        olho     = function(u) return math.max(1 - u * u, 0) ^ 0.5 end,                    -- redondo, parece um portal
        diamante = function(u) return math.max(1 - math.abs(u), 0) ^ 0.85 * 1.15 end,     -- pontudo, losango
        lasca    = function(u) return math.max(1 - u * u, 0) ^ 0.8 * (1 - 0.4 * u) * 1.1 end, -- ferida: larga embaixo, afunila em cima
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

    -- Corte em X: os mesmos ângulos, com dois rasgos cruzados e vermelhos
    for _, nome in ipairs(LISTA_VAR) do
        local v = table.clone(VARIANTES[nome])
        v.x, v.larg, v.perfil = true, 0.7, "lente"
        v.cor = { C3(255, 51, 72), C3(255, 217, 221), C3(255, 215, 70) }
        VARIANTES["x_" .. nome] = v
    end

    local function sortearVariante()
        -- dentro da dimensão a saída usa o espelho (prévia), que só funciona com a fenda de pé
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

    -- altura (Y) do centro da fenda: de pé = base no chão; os outros formatos = centro no corpo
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

    -- ---------- raios fractais (igual aos do boneco: quebram sozinhos, ramificam, piscam e deixam clarão no impacto) ----------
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

    -- nMain pontos no tronco; nRamos ramificações de nRamo pontos; pasta (opcional) = cria luz + faíscas no ponto de impacto
    local function novoRaio(ancora, nMain, nRamos, nRamo, pasta)
        local b = { canais = {}, ramos = {}, nRamos = nRamos or 0, vida = 0, idade = 0, larg = 1, prox = 0, semente = rng:NextNumber(1, 100) }
        b.canais[1] = novoCanal(ancora, nMain)
        for i = 1, b.nRamos do b.canais[i + 1] = novoCanal(ancora, nRamo) end
        if pasta then
            b.imp = peca("FlashDimImpact", Vector3.new(1, 1, 1), { Transparency = 1 }, pasta)
            b.luz = make("PointLight", { Range = 50, Brightness = 0, Shadows = false, Color = cor }, b.imp)
            b.fagulhas = make("ParticleEmitter", {
                Texture = TEX_FAISCA, LightEmission = 1, Rate = 0, Lifetime = NumberRange.new(0.25, 0.7),
                Speed = NumberRange.new(30, 120), SpreadAngle = Vector2.new(60, 60),
                EmissionDirection = Enum.NormalId.Top, Acceleration = Vector3.new(0, -120, 0),
                Color = ColorSequence.new(nucleoCor, cor),
                Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.4), NumberSequenceKeypoint.new(1, 0) }),
                Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) }),
            }, b.imp)
        end
        return b
    end

    local function corRaio(b, c1, c2)
        for _, c in ipairs(b.canais) do
            for s = 1, c.n - 1 do
                c.glow[s].Color = ColorSequence.new(c1)
                c.core[s].Color = ColorSequence.new(c2)
            end
        end
        if b.luz then b.luz.Color = c1 end
    end

    local function ligarRaio(b, on)
        for ci, c in ipairs(b.canais) do
            local usado = on and (ci == 1 or b.ramos[ci - 1] ~= nil)
            for s = 1, c.n - 1 do
                c.glow[s].Enabled = usado
                c.core[s].Enabled = usado
            end
        end
    end

    -- deslocamentos fractais: grande no meio, cada vez menor nas divisões
    local function fractal(n, amp, fator)
        local z = {}
        z[1], z[n] = Vector3.zero, Vector3.zero
        local function q(i, j, a)
            if j - i < 2 then return end
            local m = (i + j) // 2
            z[m] = z[i]:Lerp(z[j], 0.5) + rng:NextUnitVector() * a
            q(i, m, a * fator)
            q(m, j, a * fator)
        end
        q(1, n, amp)
        return z
    end

    local function montarRaio(b)
        local main = b.canais[1]
        local d = b.B - b.A
        local pts = {}
        for i = 1, main.n do
            local t = (i - 1) / (main.n - 1)
            pts[i] = b.A + d * t + b.zig[i]
            main.atts[i].WorldPosition = pts[i]
        end
        for i = 1, b.nRamos do
            local r, c = b.ramos[i], b.canais[i + 1]
            if r then
                local ini = pts[r.idx]
                for k = 1, c.n do
                    local u = (k - 1) / (c.n - 1)
                    c.atts[k].WorldPosition = ini + r.dir * r.len * u + r.zig[k]
                end
            end
        end
    end

    local function dispararRaio(b, A, B, jag, larg, vida)
        local d = B - A
        local len = d.Magnitude
        if len < 0.01 then return end
        local main = b.canais[1]
        b.A, b.B, b.jag, b.larg, b.vida, b.idade, b.prox = A, B, jag, larg, vida, 0, 0
        b.zig = fractal(main.n, jag, 0.62)
        local dir = d / len
        for i = 1, b.nRamos do
            local c = b.canais[i + 1]
            local comp = len * rng:NextNumber(0.12, 0.3)
            b.ramos[i] = {
                idx = rng:NextInteger(3, math.max(main.n - 2, 3)),
                dir = (dir * 0.55 + rng:NextUnitVector() * 0.9).Unit,
                len = comp, zig = fractal(c.n, comp * 0.2, 0.6),
            }
        end
        if b.imp then
            b.imp.CFrame = CFrame.new(B)
            b.fagulhas:Emit(28)
        end
        ligarRaio(b, true)
        montarRaio(b)
    end

    local function envelhecerRaio(b, dt)
        if b.vida <= 0 then return end
        b.idade = b.idade + dt
        if b.idade >= b.vida then
            b.vida = 0
            ligarRaio(b, false)
            if b.luz then b.luz.Brightness = 0 end
            return
        end
        -- o formato treme várias vezes por segundo (mistura o antigo com um novo: o raio "vive" sem trocar de lugar)
        if relogio >= b.prox then
            b.prox = relogio + rng:NextNumber(0.035, 0.07)
            local novoZ = fractal(b.canais[1].n, b.jag, 0.62)
            for i = 1, #b.zig do b.zig[i] = b.zig[i]:Lerp(novoZ[i], 0.45) end
            for i = 1, b.nRamos do
                local r = b.ramos[i]
                if r then
                    local nz = fractal(b.canais[i + 1].n, r.len * 0.2, 0.6)
                    for k = 1, #r.zig do r.zig[k] = r.zig[k]:Lerp(nz[k], 0.45) end
                end
            end
            montarRaio(b)
        end
        local f = math.min(b.idade / 0.03, 1) * math.clamp((b.vida - b.idade) / 0.14, 0, 1)
        local golpe = b.idade < 0.06 and 1.8 or 1    -- "golpe de retorno": começa mais grosso e brilhante
        local pisca = 0.75 + math.abs(math.noise(relogio * 30, b.semente)) * 0.6
        local larg = b.larg * f * golpe * pisca
        local trG, trC = 0.2 + 0.8 * (1 - f), 0.9 * (1 - f)
        for ci, c in ipairs(b.canais) do
            if ci == 1 or b.ramos[ci - 1] then
                local mult = ci == 1 and 1 or 0.5
                local fr = ci == 1 and 1 or math.clamp((b.vida * 0.8 - b.idade) / 0.08, 0, 1)
                for s = 1, c.n - 1 do
                    local w0 = larg * mult * fr * (1 - 0.65 * (s - 1) / (c.n - 1))
                    local w1 = larg * mult * fr * (1 - 0.65 * s / (c.n - 1))
                    local g, k = c.glow[s], c.core[s]
                    g.Width0, g.Width1 = w0 * 2.6, w1 * 2.6
                    k.Width0, k.Width1 = w0 * 0.9, w1 * 0.9
                    g.Transparency = NumberSequence.new(trG)
                    k.Transparency = NumberSequence.new(trC)
                end
            end
        end
        if b.luz then b.luz.Brightness = 9 * f * golpe end
    end

    -- ---------- som oco (eco) dentro da dimensão (só no seu cliente) ----------
    local efeitosSom, conexoesSom = {}, {}

    local function abafarSom(s)
        if not s:IsA("Sound") or s:FindFirstChild("FlashDimReverb") then return end
        local rv = Instance.new("ReverbSoundEffect")         -- eco curto e fechado: oco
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

    -- ---------- fonte, ícone e título ----------
    local function fonte(lbl, peso, italico)
        pcall(function()
            lbl.FontFace = Font.new("rbxasset://fonts/families/Michroma.json", peso, italico)
        end)
    end

    local function barrinha(pai, x1, y1, x2, y2, esp, c, z)   -- linha feita de Frame (grade 40x40)
        local dx, dy = x2 - x1, y2 - y1
        local f = make("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale((x1 + x2) / 80, (y1 + y2) / 80),
            Size = UDim2.fromScale((math.sqrt(dx * dx + dy * dy) + esp * 0.7) / 40, esp / 40),
            Rotation = math.deg(math.atan2(dy, dx)), BackgroundColor3 = c, BorderSizePixel = 0, ZIndex = z,
        }, pai)
        make("UICorner", { CornerRadius = UDim.new(1, 0) }, f)
        return f
    end

    -- portal: fenda oval com borda girando, raio no meio e faíscas em volta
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
        -- riscos de velocidade (linhas que afinam nas pontas)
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

    -- ---------- animação do botão ABRIR SPEED FORCE DIMENSION ----------
    --  aparecer: sobe de baixo com "pulo" elástico + onda de energia + brilho
    --  clicar:   aperta, estoura em ondas de luz e some
    --  sumir:    encolhe, sobe e desaparece (fade)
    local BOTAO_Y = 96   -- centro do botão (px do topo)
    local botaoEstado = "oculto"     -- oculto | entrando | visivel | saindo | clicado
    local botaoItens = {}            -- transparências originais de tudo que faz parte do botão
    local botaoVis, botaoEsc         -- NumberValue (0 = invisível, 1 = visível) e UIScale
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

    -- anel de luz que se expande a partir do botão (e some)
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
        -- brilho: a borda acende branca e esfria pro azul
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
        -- 1) aperta
        botaoTween(botaoEsc, 0.07, { Scale = 0.86 }, Enum.EasingStyle.Quad)
        hud.brilho.Color = C3(255, 255, 255)
        task.delay(0.07, function()
            if vez ~= botaoVez or not hud then return end
            -- 2) estoura: cresce, esmaece e solta ondas de luz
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

    -- ---------- HUD (botão da fenda, clarão e título) ----------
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

    -- ---------- prévia da saída (espelho dentro da fenda) ----------
    --  A fenda é um polígono irregular e o ViewportFrame só desenha retângulos. Por isso o espelho é feito de
    --  FAIXAS horizontais finas: uma SurfaceGui + ViewportFrame por faixa. Cada faixa ocupa exatamente o pedaço
    --  do rasgo naquela altura (acompanha cada curva da borda) e a câmera dela olha pro pedaço certo da imagem.
    --  Cada peça do mapa só é copiada para as faixas que ela realmente atravessa (menos peso no celular).
    --  Obs.: Terrain (terreno) não aparece em ViewportFrame, só peças (Part, MeshPart, União...).
    local VISUAIS_PREVIA = { SpecialMesh = true, Decal = true, Texture = true, SurfaceAppearance = true }
    local TH_PREVIA = math.tan(math.rad(40))   -- meia altura da imagem inteira do espelho (plano a 1 stud da câmera)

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

        -- ===== AO VIVO =====
        pv.objs, pv.chars, pv.ultimo, pv.busca = {}, {}, 0, 0

        -- em que altura da imagem (y no plano a 1 stud da câmera) algo aparece: devolve menor, maior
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

        -- põe a cópia da peça só nas faixas que ela atravessa agora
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

        -- jogadores e NPCs: uma cópia do boneco (com roupa) em cada faixa que ele ocupa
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

        -- procura quem/o que entrou na área da saída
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

            -- peças do mapa: só mexe no que mudou
            for p, e in pairs(pv.objs) do
                if p.Parent then
                    local cf, tam, cor, transp = p.CFrame, p.Size, p.Color, p.Transparency
                    if cf ~= e.cf or tam ~= e.tam or cor ~= e.cor or transp ~= e.transp then
                        e.cf, e.tam, e.cor, e.transp = cf, tam, cor, transp
                        posicionar(e)
                    end
                elseif e.solta then   -- sumiu: some do espelho (ancorada = só saiu do streaming, mantém)
                    for _, c in pairs(e.c) do c:Destroy() end
                    pv.objs[p] = nil
                end
            end

            -- bonecos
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

        -- copia o mapa aos poucos (espera um frame a cada ~120 cópias, pra não dar soluço no celular)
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
                    for _ = 1, 8 do   -- ignora efeitos do próprio Flash
                        if not a or a == Workspace then break end
                        if a.Name:sub(1, 5) == "Flash" or a.Name:sub(1, 3) == "Tze" then ok = false break end
                        a = a.Parent
                    end
                    local modelo = p:FindFirstAncestorOfClass("Model")
                    if ok and not (modelo and modelo:FindFirstChildOfClass("Humanoid")) then
                        -- prioridade: peças perto do ponto de saída e peças grandes (chão, prédios)
                        lista[#lista + 1] = { p = p, s = (p.Position - origem).Magnitude - p.Size.Magnitude * 0.5 }
                    end
                end
            end
            table.sort(lista, function(a, b) return a.s < b.s end)

            local n, maximo = 0, math.max(SETTINGS.DimPreviaPecas, 20)
            local tFrame = os.clock()   -- copia o máximo que der em ~12 ms por frame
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

    -- ---------- a fenda: um RASGO no espaço-tempo ----------
    --  p 0.00-0.35: uma rachadura fina rasga do centro pra cima e pra baixo
    --  p 0.25-1.00: as bordas se abrem e mostram a Speed Force lá dentro
    --  junto: rachaduras no ar, estilhaços sendo sugados para dentro
    local FATIAS, QUEBRAS, NCACOS = 22, 20, 28
    local COR_VAZIO = C3(10, 8, 40)
    local TEX_FUMO = "rbxasset://textures/particles/smoke_main.dds"
    local AZUL_BORDA, AZUL_BRANCO = C3(35, 100, 255), C3(220, 240, 255)

    -- ---------- o céu da dimensão (UMA lista só: a janela de entrada e o mundo real usam a mesma) ----------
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
        for i = 1, n do   -- espiral de Fibonacci: cobre a esfera inteira
            local y = 1 - 2 * (i - 0.5) / n
            local r = math.sqrt(1 - y * y)
            local a = i * 2.39996
            local dir = Vector3.new(math.cos(a) * r, y, math.sin(a) * r)
            local quente = math.noise(dir.X * 1.7 + 4.2, dir.Y * 1.7, dir.Z * 1.7) > 0.12
            local cores = quente and quentes or azuis
            add(dir, 900 + rng:NextNumber(0, 120), rng:NextNumber(560, 820),
                cores[rng:NextInteger(1, #cores)], rng:NextNumber(0.25, 0.5), rng:NextNumber(-1.5, 1.5))
        end
        for _ = 1, n // 3 do   -- filamentos claros
            local c = ({ C3(60, 120, 255), C3(140, 60, 220), C3(230, 90, 50), C3(40, 170, 255) })[rng:NextInteger(1, 4)]
            add(rng:NextUnitVector(), 900 - rng:NextNumber(60, 180), rng:NextNumber(130, 300),
                c, rng:NextNumber(0.5, 0.72), rng:NextNumber(-3, 3))
        end
        -- núcleo da explosão (a direção dele é a da sua entrada)
        add(nil, 700, 260, C3(255, 100, 25), 0.35, 4, true)
        add(nil, 690, 140, C3(255, 180, 70), 0.15, -6, true)
        add(nil, 680, 65, C3(255, 245, 215), 0, 9, true)
        ESP.ceuDim = lista
        return lista
    end

    -- ---------- janela de ENTRADA: a dimensão vista através da fenda ----------
    --  Cada faixa tem 3 camadas: fundo escuro, estrelas (projetadas pela mesma
    --  câmera) e um ViewportFrame com os riscos de velocidade em 3D. O "olho" acompanha a sua câmera:
    --  ande pros lados, pra cima ou chegue perto e a vista muda como numa janela de verdade.
    ESP.criarJanela = function(pasta)
        local N = math.clamp(math.floor(SETTINGS.DimJanelaFatias), 8, 60)
        local pv = { n = N, eye = Vector3.zero, dir = Vector3.new(0, 0, -1), tiras = {}, telas = {} }
        for j = 1, N do
            local tela = peca("FlashRiftView", Vector3.new(1, 1, 0.05), { Transparency = 1 }, pasta)
            local gui = make("SurfaceGui", {   -- no GuiParent: dentro do mapa o ViewportFrame não desenha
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

        -- céu: só estrelas (sem nuvens, pra não tampar a visão)
        local ceu = {}
        for _ = 1, 450 do
            ceu[#ceu + 1] = { estrela = true, dir = rng:NextUnitVector(), ang = rng:NextNumber(0.003, 0.008),
                transp = rng:NextNumber(0, 0.5), imgs = {}, v = Vector3.zero }
        end

        -- riscos de velocidade: paralelos, correndo na sua direção (iguais aos de dentro)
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

        pasta.Destroying:Connect(function()   -- as telas somem junto com a fenda
            for _, t in ipairs(pv.tiras) do t.gui:Destroy() end
        end)

        local antes = os.clock()
        -- chamado 1x por frame, antes das faixas
        pv.quadro = function(cf, atras, ex, ey, Dv, Hh)
            local agora = os.clock()
            local dt = math.min(agora - antes, 0.1)
            antes = agora

            -- o horizonte fica em pé mesmo com a fenda deitada ou na diagonal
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

        -- céu de uma faixa: projeta cada nuvem/estrela com a mesma câmera do ViewportFrame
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

    -- barra de luz entre dois pontos (passa um pouco das pontas: não deixa fresta)
    local function barra(p, a, b, esp)
        local d = (b - a).Magnitude
        if d < 0.02 or esp <= 0.01 then p.Transparency = 1 return false end
        p.Size = Vector3.new(esp, esp, d + esp * 0.8)
        p.CFrame = CFrame.lookAt(a:Lerp(b, 0.5), b)
        return true
    end

    -- névoa desenhada na própria superfície de uma peça: move no MESMO frame da fenda
    -- (BillboardGui atrasa 1 frame e, em alta velocidade, ficava deslocada)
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

    -- dois WedgeParts formam o triângulo de um pedaço que caiu da realidade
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

    -- desenha um triângulo do interior (esconde se ficar fino demais)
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
        local cB, cW = AZUL_BORDA, AZUL_BRANCO   -- cores originais (azul/branco)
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
        -- formato irregular fixo de cada borda
        f.forma = { {}, {} }
        -- dentro da dimensão (com espelho) a borda é irregular mas SUAVE: o espelho acompanha cada curva sem degraus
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
                tb = rng:NextNumber(0, 0.55),   -- transparência mínima do caco: de sólido (0) até semitransparente (0.55)
            }
        end
        -- névoa girando dentro do rasgo + coração branco/laranja no fundo
        f.nevoa[1] = brilhoPlano(pf, C3(40, 90, 255), 0.25)
        f.nevoa[2] = brilhoPlano(pf, C3(130, 50, 220), 0.35)
        f.nevoa[3] = brilhoPlano(pf, C3(255, 130, 40), 0.3)
        f.nevoa[4] = brilhoPlano(pf, C3(255, 245, 225), 0.05)
        f.raiz = peca("FlashRiftAnchor", Vector3.new(1, 1, 1), { Transparency = 1 }, pf)
        f.py, f.pe, f.pd = {}, {}, {}   -- vértices do rasgo deste frame (o espelho usa)
        if previa then   -- dentro da dimensão: uma peça invisível por faixa do espelho da saída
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
            LockedToPart = true,   -- as faíscas acompanham a fenda em alta velocidade
            Speed = NumberRange.new(30, 60), Shape = Enum.ParticleEmitterShape.Sphere,
            ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward, Orientation = Enum.ParticleOrientation.VelocityParallel,
            Color = ColorSequence.new(cW, cB), Squash = NumberSequence.new(1.5),
            Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 1.2), NumberSequenceKeypoint.new(1, 0) }),
        }, f.raiz)
        -- luzes correndo pelo contorno
        f.corre = {}
        for n = 1, 8 do f.corre[n] = barraNova(cW, 1) end
        return f
    end

    local function suave(x)
        x = math.clamp(x, 0, 1)
        return x * x * (3 - 2 * x)
    end

    -- espelho da saída: faixas horizontais que preenchem EXATAMENTE o polígono do rasgo
    -- usa os vértices (f.py / f.pe / f.pd) calculados no mesmo frame pelas bordas brilhantes
    -- devolve true quando o espelho está sendo mostrado
    local function esquinaPrevia(rot, xi, yi)
        local l = rot:PointToObjectSpace(Vector3.new(xi, yi, -1))
        local prof = math.max(-l.Z, 0.05)
        return math.abs(l.X) / prof, math.abs(l.Y) / prof
    end

    local function atualizarPrevia(f, cf, k, H, rasga, abre, esp)
        local pv, telas = f.janela or previa, f.janela and f.janela.telas or f.telas
        if not pv or not telas then return false end
        local Hh = H * 0.5 * rasga                       -- meia altura do rasgo
        if not (f.janela or SETTINGS.DimPrevia) or abre <= 0.1 or Hh < 1 then
            for _, t in ipairs(pv.tiras) do t.gui.Enabled = false end
            return false
        end
        if pv.atualizar then pv.atualizar() end
        local N, pe, pd = pv.n, f.pe, f.pd
        local s = TH_PREVIA / Hh                         -- studs do rasgo -> plano da imagem
        local pps = 800 / (2 * Hh)                       -- pixels por stud (800 px na altura toda)
        local zc = 0.16                        -- na frente do fundo da fenda, atrás das bordas

        -- câmera base no ponto de saída, com um pouco de paralaxe conforme o seu ângulo
        local cam = Workspace.CurrentCamera
        local px, atras = 0, false
        if cam then
            local olho = cf:PointToObjectSpace(cam.CFrame.Position)
            atras = olho.Z < 0                           -- olhando a fenda por trás
            px = math.clamp(olho.X * (atras and -0.12 or 0.12), -20, 20)
        end
        local B = CFrame.lookAt(pv.eye, pv.eye + pv.dir) * CFrame.new(px, 0, 0)

        -- janela de entrada: o olho virtual segue a sua câmera (mesmo ângulo de visão)
        local J, ex, ey, Dv = f.janela, 0, 0, 1
        if J then
            local olho = cam and cf:PointToObjectSpace(cam.CFrame.Position) or Vector3.new(0, 0, 40)
            local D = math.max(math.abs(olho.Z), 2)
            Dv = math.min(D, Hh * 1.43)   -- de longe, mantém uns 70° de vista (senão vira um borrão só)
            ex = math.clamp((atras and -olho.X or olho.X) / D, -2.5, 2.5) * Dv
            ey = math.clamp(olho.Y / D, -2.5, 2.5) * Dv
            J.quadro(cf, atras, ex, ey, Dv, Hh)
        end

        local function borda(u)   -- borda esquerda/direita do rasgo na altura u (-1..1), entre os vértices
            local x = (u + 1) * 0.5 * FATIAS
            local i = math.clamp(math.floor(x), 0, FATIAS - 1)
            local a = x - i
            return pe[i] + (pe[i + 1] - pe[i]) * a, pd[i] + (pd[i + 1] - pd[i]) * a
        end

        for j = 1, N do
            local t, tela = pv.tiras[j], telas[j]
            local u0, u1 = -1 + 2 * (j - 1) / N, -1 + 2 * j / N
            -- o que cabe dentro do polígono nessa faixa (vértices dentro da faixa também contam)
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
            -- sai um pouco pra fora da borda (fica escondido embaixo do brilho da borda): sem fresta escura
            local eU = (eIn + eOut) * 0.5     -- borda da faixa no meio do degrau (erro de meio degrau pra cada lado)
            local dU = (dIn + dOut) * 0.5
            local ancho = dU - eU
            if ancho < 0.4 then
                t.gui.Enabled = false
            else
                local dy = (u1 - u0) * Hh
                local ya, yb = u0 * Hh - dy * 0.02, u1 * Hh + dy * 0.02   -- leve sobreposição: sem fresta entre faixas
                tela.Size = Vector3.new(ancho, yb - ya, 0.05)
                local z = zc + (j % 2) * 0.008 + (f.secundaria and 0.012 or 0)
                tela.CFrame = cf * CFrame.new((eU + dU) * 0.5, (ya + yb) * 0.5, atras and (-0.42 - z) or z)
                t.gui.Face = atras and Enum.NormalId.Front or Enum.NormalId.Back
                if atras then eU, dU = -dU, -eU end      -- por trás a imagem continua em pé e sem espelhar
                if t.gui.Adornee ~= tela then t.gui.Adornee = tela end

                -- câmera da faixa: aponta pro centro do pedaço da imagem e abre o FOV só pro tamanho dele
                local ond = (math.sin(relogio * 2.4 + j * 0.5) + 0.6 * math.sin(relogio * 3.7 + j * 0.9)) * 0.02   -- ondulação de calor
                -- inclinação dos raios do olho até os 4 cantos da faixa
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

                -- o canvas tem que ter a proporção da janela da imagem; só redimensiona se mudou de verdade
                local hpx = math.clamp(math.floor((yb - ya) * pps + 0.5), 6, 160)
                local wpx = math.clamp(math.floor(hpx * tanX / tanY / 4 + 0.5) * 4, 8, 1400)
                local aspNovo, aspAtual = wpx / hpx, t.ch > 0 and t.cw / t.ch or 0
                if aspAtual == 0 or math.abs(aspNovo - aspAtual) > aspAtual * 0.04 or hpx > t.ch * 1.5 or hpx < t.ch * 0.6 then
                    t.cw, t.ch = wpx, hpx
                    t.gui.CanvasSize = Vector2.new(wpx, hpx)
                end
                t.gui.Enabled = true
                -- a imagem da saída surge do meio da fenda pra fora, conforme ela abre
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
        local cf = CFrame.lookAt(pos, pos + dir) * CFrame.Angles(0, 0, roll or 0)   -- local +Z = lado de quem está olhando
        local H = (6 + 74 * p) * k * (1 + ((bang or 1) - 1) * 0.35)
        local rasga = suave(p / 0.35)                                   -- comprimento da rachadura
        local abre = suave((p - 0.25) / 0.75)
        local W = (0.25 + 17 * abre) * k * (1 + 0.04 * math.sin(relogio * 18))   -- meia largura
        local esp = math.max((0.25 + 0.8 * p) * k, 0.45)   -- espessura mínima: peça fina some em gráfico baixo
        -- costura: as duas bordas andam até o meio do rasgo (0 = aberta, 1 = fechada); a luz da emenda aumenta
        local mC = 1 - math.clamp(costura or 0, 0, 1)
        W = W * mC * (bang or 1) * (vd and vd.larg or 1)
        esp = esp * (1 + (1 - mC) * 1.3)

        -- as bordas tremem em "estalos"
        if relogio >= f.prox then
            f.prox = relogio + 0.06
            for i = 0, FATIAS do f.jit[i] = rng:NextNumber(-1, 1) end
        end

        local function W3(x, y, z) return cf:PointToWorldSpace(Vector3.new(x, y, z)) end
        local function W3p(v) return cf:PointToWorldSpace(v) end
        f.cf = cf
        local function perfil(i)
            local u = i / FATIAS * 2 - 1                                -- -1 (base) .. 1 (topo)
            local y = u * H * 0.5 * rasga
            local corpo = (PERFIS[vd and vd.perfil] or PERFIS.lente)(u)
            local meio = f.torto[i] * (0.6 + 2.2 * abre) * k * (1 - math.abs(u)) * mC
            local tremor = (f.jit[i] or 0) * ((f.telas or f.janela) and 0 or 0.2) * k * corpo * math.sqrt(mC)   -- com espelho: tremor menor
            return y, meio - W * corpo * f.forma[1][i] + tremor, meio + W * corpo * f.forma[2][i] + tremor
        end

        -- contorno original do rasgo (a teia de vidro nasce nele)
        f.lente = f.lente or { py = {}, pe = {}, pd = {} }
        f.lente.cf = cf
        for i = 0, FATIAS do
            f.lente.py[i], f.lente.pe[i], f.lente.pd[i] = perfil(i)
        end
        -- com o vidro estourado, a visão da dimensão ocupa o buraco INTEIRO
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
            -- cada faixa são 2 triângulos presos aos vértices do rasgo: contorno sem degraus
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

        -- moldura escura: cobre os degraus do interior/prévia e liga os pedaços numa borda contínua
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

        -- luzes correndo pelo contorno
        local function perim(t)   -- ponto do contorno: sobe pela esquerda e desce pela direita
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

        -- estilhaços da realidade espiralando pra dentro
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

        -- interior (com a prévia da saída ligada, a névoa sai: ela cobriria a imagem)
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
                face.sg.Brightness = 2 + 0.8 * pulso      -- brilha a imagem sem iluminar o cenário
                face.sg.Enabled = abre > 0.02 and not f.janela and not usaPrevia and fenda ~= fenda2 and not f.secundaria
            end
        end

        if not SETTINGS.DimContorno then   -- esconde todo o contorno: sobra só o interior (espelho da prévia)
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

        -- vida: estilhaços cintilando
        local vida, viva = SETTINGS.DimFendaVida, f.viva
        for i, c in ipairs(f.cacos) do
            local base = (i % 3 == 0) and viva.cW or viva.cB
            local cintila = math.max(math.sin(relogio * 9 + i * 1.7), 0) ^ 4
            c.p.Color = base:Lerp(Color3.new(1, 1, 1), math.clamp(cintila * vida, 0, 1))
        end
        f.emissor.Rate = (15 + 90 * p) * (forte and 1.8 or 1) + 700 * bangFlash
    end

    -- esconde o que de um corte passa por dentro do outro: o X fica com um contorno só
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

    -- ---------- quebra de realidade: vidro estilhaçando, com a Speed Force nos buracos ----------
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
                        dl = (j == 2 and 0 or 0.25) + rng:NextNumber(0, 0.12),   -- atraso da volta: os de fora encaixam primeiro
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

    -- cor e material do que está ATRÁS do ponto (raio da câmera atravessando o rasgo): o caco vira um pedaço do mundo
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
        local cr = real and math.clamp(fechaLin, 0, 1) or c01   -- progresso da volta dos cacos
        local esc = k / 0.4
        local agora = os.clock()
        local function W2(pt, z) return cf:PointToWorldSpace(Vector3.new(pt.X, pt.Y, z)) end

        if p >= 0.35 and not v.t0 then   -- o estouro
            v.t0 = agora
            bangFlash = math.max(bangFlash, 1)
        end
        local idade = v.t0 and (agora - v.t0) or 0
        local idE = real and math.max(idade - SETTINGS.DimHitStop, 0) or idade   -- pausa de impacto antes de explodir
        local ex = 1 - (1 - math.clamp(idE / 0.75, 0, 1)) ^ 4                   -- explode rápido e desacelera
        local E = ex * (1 - math.clamp(cr / 0.75, 0, 1) ^ 3)                    -- no fechamento é sugado de volta
        local flutBase = math.clamp((idE - 0.6) / 0.4, 0, 1)
        local flut = flutBase * (1 - cr)
        local some = real and (1 - math.clamp((cr - 0.8) / 0.2, 0, 1)) or (1 - math.clamp((c01 - 0.85) / 0.15, 0, 1))
        if real and cr >= 0.8 and not v.t1 then v.t1 = agora end   -- selamento: anel de choque

        local function borda(ang)
            for d = 45 * k, 0, -0.3 do
                local ponto = W2(Vector2.new(math.cos(ang) * d, math.sin(ang) * d), 0)
                if dentroDe(f.lente, ponto) or (outro and dentroDe(outro.lente, ponto)) then return d end
            end
            return 0
        end

        -- vértices da teia: 4 anéis, o primeiro colado na borda da fenda
        local nos = {}
        for i, q in ipairs(v.raios) do
            local d0 = borda(q.ang)
            nos[i] = {}
            for j = 1, 4 do
                local d, a = d0 + q.d[j] * esc, q.ang + q.torto[j]
                nos[i][j] = Vector2.new(math.cos(a) * d, math.sin(a) * d)
            end
        end

        -- remontagem: cada caco volta no seu tempo (os de fora primeiro) acelerando até encaixar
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

        -- buraco: cresce da borda do rasgo até o 3º anel da teia (vale a partir do próximo frame)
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

        -- trincas correndo de dentro pra fora
        local trincaVis, aneisOn = 1, true
        if real then
            if SETTINGS.DimTrincas == "nunca" then
                trincaVis, aneisOn = 0, false
            elseif SETTINGS.DimTrincas == "breve" then
                trincaVis, aneisOn = 1 - math.clamp((idade - 0.15) / 0.45, 0, 1), false
            end
        end
        local fi = real and math.clamp(1 - Em * 4, 0, 1) or (E < 0.1 and 1 or 0)   -- trincas internas voltam quando os cacos voltam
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

        -- cacos (pedaços de vidro ou do mundo) e os buracos que eles deixam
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
                    if c.land > 0 and SETTINGS.DimCacosSolda then   -- solda: pisca branco ao encaixar
                        col = col:Lerp(Color3.new(1, 1, 1), c.land)
                        mat = Enum.Material.Neon
                    end
                    if c.matAt ~= mat then c.matAt = mat c.g1.Material = mat c.g2.Material = mat end
                    c.g1.Color, c.g2.Color = col, col
                    c.g1.Reflectance, c.g2.Reflectance = 0, 0
                    c.g1.Transparency, c.g2.Transparency = 0.04, 0.04
                else
                    local brilho = math.max(math.sin(giro * 2 + c.fase), 0) ^ 6   -- reflexo passando no vidro
                    local transp = 0.5 - 0.45 * brilho
                    c.g1.Transparency, c.g2.Transparency = transp, transp
                end
            else
                c.g1.Transparency, c.g2.Transparency = 1, 1
            end
        end

        -- onda de choque: no estouro e, com a remontagem, também no selamento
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

    -- desenha a fenda no estilo sorteado (o X são dois rasgos; o segundo golpe entra um pouco depois)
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
        fenda2.emissor.Enabled = false   -- poupa desempenho
        if fenda2.luz then fenda2.luz.Enabled = false end
        recortar(fenda, fenda2)
        recortar(fenda2, fenda)
        atualizarQuebras(fenda, fenda2, k, p, costura)
    end

    -- ---------- Lighting ----------
    local PROPS_LIGHT = { "Ambient", "OutdoorAmbient", "Brightness", "ClockTime", "ColorShift_Top", "ColorShift_Bottom",
        "FogColor", "FogEnd", "FogStart", "ExposureCompensation", "EnvironmentDiffuseScale", "EnvironmentSpecularScale", "GlobalShadows" }

    local function aplicarLuz()
        Lighting.Ambient = C3(40, 55, 120)
        Lighting.OutdoorAmbient = C3(70, 95, 180)
        Lighting.Brightness = 1.4
        Lighting.ClockTime = 0                       -- noite: as estrelas aparecem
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
        -- céu preto só com estrelas; a cor vem das nuvens do Big Bang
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

    -- ---------- TEMPESTADE DE RAIOS NO CÉU (efeito chicote) ----------
    -- Cada raio nasce de um Ponto A lá no alto e FICA GRUDADO nele; a outra ponta faz uma trajetória aleatória
    -- pelo céu e o raio ondula como um chicote. Só usa a paleta da dimensão (azul, ciano, roxo, branco).
    -- Os raios ficam SÓ NA BEIRADA da dimensão: o Ponto A fica fora da borda e a ponta livre entra nela, cruzando-a.
    -- Tudo é medido a partir de você (acompanha como o céu), então a beirada está sempre no horizonte.
    -- Quanto mais rápido você corre, mais raios saem e mais grossos ficam.
    local BORDA_TEMPESTADE = 900   -- raio da "casca" da dimensão (a mesma distância das nuvens do Big Bang)
    local PALETA_TEMPESTADE = {
        { ESP.azul, ESP.branco }, { ESP.roxo, ESP.ciano }, { ESP.ciano, ESP.branco }, { ESP.azul, ESP.ciano },
    }

    local function criarTempestade(m)
        if not SETTINGS.DimTempestade then return end
        local t = { raios = {}, prox = relogio + 0.5 }
        for i = 1, math.clamp(math.floor(SETTINGS.DimTempestadeRaios), 1, 14) do
            local b = novoRaio(m.ancora, 28, 0, 2, nil)   -- 28 pontos, sem ramificações: curva lisa
            corRaio(b, ESP.azul, ESP.branco)
            t.raios[i] = b
        end
        m.tempestade = t
    end

    -- a cada frame: move a ponta livre (ruído suave = trajetória aleatória) e passa uma onda pelo corpo do raio
    local function chicotear(b, pp)
        local c = b.chi
        local o = Vector3.new(pp.X, 0, pp.Z)
        b.A = o + c.offA
        local centro = o + c.offB
        local t = relogio - c.t0
        local s, f = c.raio, c.freq
        local B = centro + Vector3.new(
            math.noise(t * f, c.seed, 0.31) * 2 * s,
            0,
            math.noise(t * f, c.seed, 9.13) * 2 * s)
        -- altura: sempre acima do chão, sem quina (soma um valor sempre positivo)
        B = Vector3.new(B.X, centro.Y + (math.noise(t * f, c.seed, 5.77) + 0.6) * s * 0.9, B.Z)
        -- a ponta livre nunca chega perto do meio da dimensão: limite SUAVE (softplus), sem trancos
        local h = Vector3.new(B.X - o.X, 0, B.Z - o.Z)
        local r = h.Magnitude
        local minimo = BORDA_TEMPESTADE * 0.72
        local novoR = minimo + 60 * math.log(1 + math.exp(math.clamp((r - minimo) / 60, -30, 30)))
        if r > 0.01 then
            local hh = h / r
            B = Vector3.new(o.X + hh.X * novoR, B.Y, o.Z + hh.Z * novoR)
        end
        b.B = B

        local d = B - b.A
        local len = d.Magnitude
        if len < 1 then return end
        local dir = d / len
        local p1 = dir:Cross(Vector3.yAxis)
        if p1.Magnitude < 0.1 then p1 = dir:Cross(Vector3.xAxis) end
        p1 = p1.Unit
        local p2 = dir:Cross(p1)

        local n = #b.zig
        for i = 1, n do
            local u = (i - 1) / (n - 1)
            local env = math.sin(u * math.pi)   -- as duas pontas ficam presas; a onda cresce no meio
            local onda = (p1 * math.sin(t * c.w1 - u * c.k1) + p2 * math.cos(t * c.w2 - u * c.k2)) * len * 0.07 * env
            b.zig[i] = c.base[i] + onda
        end
        montarRaio(b)
    end

    -- vida do raio sem tremor nem "golpe": entra e sai em fade lento, respira devagar e afina nas duas pontas
    local function envelhecerSuave(b, dt)
        if b.vida <= 0 then return end
        b.idade = b.idade + dt
        if b.idade >= b.vida then
            b.vida = 0
            ligarRaio(b, false)
            return
        end
        local x = math.min(math.clamp(b.idade / 1.4, 0, 1), math.clamp((b.vida - b.idade) / 1.8, 0, 1))
        local f = x * x * (3 - 2 * x)
        local resp = 0.9 + 0.1 * math.sin(relogio * 1.1 + b.semente)
        local larg = b.larg * f * resp
        local trG, trC = 0.55 + 0.45 * (1 - f), 0.25 + 0.75 * (1 - f)
        local c = b.canais[1]
        for s = 1, c.n - 1 do
            local u0, u1 = (s - 1) / (c.n - 1), s / (c.n - 1)
            local w0 = larg * (0.15 + 0.85 * math.sin(u0 * math.pi))
            local w1 = larg * (0.15 + 0.85 * math.sin(u1 * math.pi))
            local g, k = c.glow[s], c.core[s]
            g.Width0, g.Width1 = w0 * 3.2, w1 * 3.2
            k.Width0, k.Width1 = w0 * 0.8, w1 * 0.8
            g.Transparency = NumberSequence.new(trG)
            k.Transparency = NumberSequence.new(trC)
        end
    end

    local function atualizarTempestade(dt, root)
        local m = mundo
        local t = m and m.tempestade
        if not t then return end
        for _, b in ipairs(t.raios) do
            envelhecerSuave(b, dt)
            if b.vida > 0 and b.chi then chicotear(b, root.Position) end
        end
        if relogio < t.prox then return end

        local livre
        for _, b in ipairs(t.raios) do
            if b.vida <= 0 then livre = b break end
        end
        local vel = math.clamp(shownSpeed / 850, 0, 1)
        t.prox = relogio + rng:NextNumber(1.2, 3.0) * (1 - 0.6 * vel)   -- em velocidade máxima: ~4x mais raios
        if not livre then return end

        -- só na beirada: ponto A FORA da borda (lá no alto) e ponta livre DENTRO dela, cruzando a casca da dimensão
        local ang = rng:NextNumber(0, math.pi * 2)
        if rng:NextNumber() < 0.5 then
            ang = math.atan2(eixo.Z, eixo.X) + rng:NextNumber(-1.1, 1.1)
        end
        local dirH = Vector3.new(math.cos(ang), 0, math.sin(ang))
        local lado = Vector3.new(-dirH.Z, 0, dirH.X) * rng:NextNumber(-120, 120)
        local Y0 = SETTINGS.DimAltura
        local offA = dirH * (BORDA_TEMPESTADE + rng:NextNumber(60, 200)) + lado + Vector3.new(0, Y0 + rng:NextNumber(420, 720), 0)
        local offB = dirH * (BORDA_TEMPESTADE - rng:NextNumber(40, 160)) + Vector3.new(0, Y0 + rng:NextNumber(0, 25), 0)
        local pp = root.Position
        local o = Vector3.new(pp.X, 0, pp.Z)
        local A, base = o + offA, o + offB

        local par = PALETA_TEMPESTADE[rng:NextInteger(1, #PALETA_TEMPESTADE)]
        corRaio(livre, par[1], par[2])
        local larg = rng:NextNumber(1.6, 2.8) * (1 + vel * 0.5) * SETTINGS.DimTempestadeForca
        local vida = rng:NextNumber(5, 9)
        dispararRaio(livre, A, base, 0, larg, vida)   -- jag 0: sem quebras no contorno
        livre.prox = math.huge   -- quem refaz o formato é o chicote, não o tremor padrão
        livre.chi = {
            t0 = relogio, seed = rng:NextNumber(1, 500),
            offA = offA, offB = offB, raio = rng:NextNumber(120, 220),   -- amplitude da trajetória da ponta livre (relativa a você)
            freq = rng:NextNumber(0.08, 0.2) * (1 + vel * 0.5),   -- ponta livre à deriva, bem devagar
            w1 = rng:NextNumber(0.9, 1.7), w2 = rng:NextNumber(0.7, 1.4), k1 = rng:NextNumber(2, 3.5), k2 = rng:NextNumber(1.5, 3),
            base = table.clone(livre.zig), proxZ = 0,
        }
    end

    -- ---------- O FANTASMA (vida própria) ----------
    -- Um eco seu que mora na dimensão: decide sozinho o que fazer (correr ao lado, disparar na frente,
    -- cortar seu caminho, rondar, parar e te encarar) e some em raios quando fica longe demais.
    local corrida = {}
    local partesFantasma = {}     -- colisão forçada desligada (o Humanoid religa sozinho)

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

    -- clone do seu boneco em energia ciano. Só a HumanoidRootPart fica ancorada (a posição vem da gravação);
    -- o resto do corpo fica solto e é movido pelas juntas + Animator, tocando as MESMAS animações do script.
    -- Os Trails do script (SpeedTrail) são mantidos no clone.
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
                o.Color = ColorSequence.new(ESP.azul)   -- VFX do fantasma na cor dele: azul
                trilhas[#trilhas + 1] = o
            end
        end

        local raiz = modelo:FindFirstChild("HumanoidRootPart")
        if not raiz then modelo:Destroy() return nil end
        -- raios de velocidade: o MESMO sistema dos seus (Raios), com reserva e estado próprios do fantasma
        local corR, nucR
        if SETTINGS.DimCorridaRaiosAzuis then corR, nucR = ESP.azul, ESP.ciano end   -- nil = cor do seu traje
        local raios = Raios.novoContexto(12, corR, nucR)

        modelo.Parent = Workspace.CurrentCamera or Workspace   -- fora do replay da Speed Force
        return {
            modelo = modelo, partes = partes, membros = membros, trilhas = trilhas, raios = raios,
            animator = animator, tracks = {}, anims = {}, ta = -1, prox = 0,
        }
    end

    -- o fantasma toca as suas animações no ritmo DELE (sem copiar o tempo do seu boneco)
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

    -- VFX do script no fantasma: rastros (SpeedTrail) na mesma intensidade e raios saindo dos membros
    local function vfxFantasma(f, q, dt)
        if q.ta ~= f.ta then
            f.ta = q.ta
            local seq = NumberSequence.new(1 - q.ta, 1)
            for _, tr in ipairs(f.trilhas) do tr.Transparency = seq end
        end
        -- raios de velocidade idênticos aos seus: velocidade e rastro vêm da volta gravada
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

    -- humor do fantasma: { duração mínima, máxima }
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

    -- some num estouro de raios e reaparece em outro ponto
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

        -- aprende suas animações de correr e de ficar parado
        if rapidez >= SETTINGS.DimCorridaVel then
            c.animCorre, c.refVel = lerAnimacoes(), rapidez
        elseif rapidez < 2 then
            c.animParado = lerAnimacoes()
        end

        -- surge raramente, só em alta velocidade, e fica enquanto você mantiver o ritmo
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

        -- você desacelerou ou parou: ele se desfaz
        if not c.sumindo and not alta then c.sumindo = relogio end
        if c.sumindo and relogio - c.sumindo >= SETTINGS.DimFantasmaSumir then
            destruirFantasma(c.fantasma)
            c.fantasma, c.sumindo, c.acumulado = nil, nil, 0
            c.livreEm = relogio + SETTINGS.DimFantasmaDescanso
            return
        end

        local parado = rapidez < SETTINGS.DimCorridaVel * 0.5
        if relogio >= c.ate or parado ~= c.paradoAntes then novoHumor(c, parado) end

        -- onde ele QUER estar agora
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
        else -- encara
            alvo = alvo + frente * 16 + lado * (c.lado * 3)
        end
        alvo = Vector3.new(alvo.X, root.Position.Y, alvo.Z)

        if (c.pos - root.Position).Magnitude > 220 then
            saltar(c, alvo - frente * 20)
        end

        -- persegue o alvo com inércia: acelera, passa um pouco do ponto e corrige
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

        -- inclina o corpo nas curvas
        local puxao = (c.vel - antes):Dot(c.dir:Cross(Vector3.yAxis)) / math.max(passo, 0.001)
        c.rolar = (c.rolar or 0) + (math.clamp(-puxao * 0.0025, -0.35, 0.35) - (c.rolar or 0)) * math.min(passo * 6, 1)

        local f = c.fantasma
        local y = veloz < 8 and math.sin(t * 3) * 0.15 or 0
        local base = c.pos + Vector3.new(0, y, 0)
        f.modelo:PivotTo(CFrame.lookAt(base, base + c.dir) * CFrame.Angles(0, 0, c.rolar))

        -- pisca ao reaparecer e oscila como energia viva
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

    -- ---------- o mundo da dimensão ----------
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

    -- risco fino e discreto, em qualquer altura (acima e abaixo de você)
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

    -- ---------- Big Bang: nuvens de energia em TODAS as direções (acompanham a câmera) ----------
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
        for _, c in ipairs(ESP.listaCeu()) do   -- a mesma lista que aparece na fenda de entrada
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
        -- chão INVISÍVEL (mas sólido: você corre em cima dele)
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

        -- poeira estelar passando pela câmera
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

        -- recentra se foi muito longe (o mundo é uniforme: ninguém percebe)
        if math.abs(pp.X) > SETTINGS.DimRecentrar or math.abs(pp.Z) > SETTINGS.DimRecentrar then
            local off = Vector3.new(pp.X, 0, pp.Z)
            Character:PivotTo(Character:GetPivot() - off)
            for _, s in ipairs(m.streaks) do s.pos = s.pos - off end
            if lock then   -- a fenda aberta acompanha o recentro, senão ela ficaria no lugar errado
                lock.pos = lock.pos - off
                lock.centro = lock.centro - off
                if lock.antW then lock.antW = lock.antW - off end
            end
            pp = pp - off
        end

        m.piso.CFrame = CFrame.new(pp.X, Y0 - 3, pp.Z)
        m.luz.CFrame = CFrame.new(pp.X, Y0 + 5, pp.Z)

        -- riscos finos: eixo FIXO no mundo, dão a volta numa caixa em torno de você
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

        -- poeira estelar segue a câmera
        local cam = Workspace.CurrentCamera
        if cam and m.brasas then
            if m.brasas.Parent ~= cam then m.brasas.Parent = cam end
            m.brasas.CFrame = cam.CFrame * CFrame.new(0, 0, -30)
        end

        atualizarTempestade(dt, root)
        atualizarCorrida(dt, root)
    end

    -- ---------- transição (clarão -> troca de mundo -> clarão some) ----------
    local function som(root, id, vol)
        if not id or id == "" then return end
        local s = Instance.new("Sound")
        s.SoundId, s.Volume = id, vol
        s.Parent = root
        s:Play()
        Debris:AddItem(s, 6)
    end

    -- quebra de vidro: a tela racha a partir da fenda e os cacos são sugados pra dentro dela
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
        -- rachaduras saindo do ponto da fenda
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
        -- cacos de vidro: aparecem em volta e são puxados pro buraco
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

    -- ---------- fendas aleatórias da dimensão ----------
    local destinoAlt            -- { cf, nome }: enquanto a fenda aberta leva a OUTRO lugar do mapa
    local previaOrig            -- { origem, dir, hora }: prévia da saída normal (restaurada se a fenda fechar)
    local proxFenda = 0         -- os.clock() da próxima fenda aleatória
    local pecasMapa             -- plataformas/ilhas grandes do mapa (montado 1x a cada entrada)

    local function avisar(titulo, texto)
        if not SETTINGS.DimFendasAviso then return end
        pcall(function()
            game:GetService("StarterGui"):SetCore("SendNotification", { Title = titulo, Text = texto, Duration = 4 })
        end)
    end

    local function agendarFenda(primeira)
        local iv = SETTINGS.DimFendasIntervalo
        local espera = primeira and SETTINGS.DimFendasPrimeira or rng:NextNumber(iv[1], iv[2])
        proxFenda = os.clock() + espera
    end

    -- varre o mapa em segundo plano atrás de plataformas grandes (ilhas, prédios, chão de construções)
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

    -- procura chão firme em (x, z): ignora água e parede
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
        for i = #tipos, 2, -1 do   -- embaralha: tenta cada tipo até achar um destino válido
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
                    local ponto = a.hrp.Position + frente * 9    -- você aparece na frente do jogador, olhando pra ele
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
            else   -- "aleatorio"
                for i = 1, 40 do   -- começa perto e vai alargando: acha chão mesmo em mapa pequeno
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
        -- nada achado: leva de volta ao ponto onde você entrou (a fenda ainda aparece)
        if retorno then
            return { cf = retorno.cf, nome = "Ponto onde você entrou" }
        end
        return nil
    end

    -- a fenda aleatória fechou sem você entrar: volta a prévia da saída normal e agenda outra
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
                if SETTINGS.DimPrevia then   -- copia o mapa em volta daqui: a fenda de saída vai mostrar isso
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
                if nomeDest then avisar("⚡ Você saiu em", nomeDest) end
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

    -- a fenda rasga de vez: salta pra longe, fica fixa e espera você atravessar
    local function travar(root, op)
        if fase ~= "livre" or not root then return end
        fase = "travada"
        local dir = op and op.dir or dirV
        variante = variante or sortearVariante()
        local vd = VARIANTES[variante] or VARIANTES.de_pe
        local v = root.AssemblyLinearVelocity
        local vel = Vector3.new(v.X, 0, v.Z).Magnitude
        -- a distância acompanha sua velocidade: parado/andando a fenda abre perto, correndo abre longe
        local dist = op and op.dist or math.clamp(vel * 0.5, 28, SETTINGS.DimDistLock)
        local kF = SETTINGS.DimFendaTam * vd.tam * ((op and op.tamMult) or 1)
        local pos = root.Position + dir * dist
        local yBase = (op and op.y0) or root.Position.Y
        lock = {
            pos = pos, dir = dir, t0 = os.clock(), vd = vd, dist = dist, kF = kF, y0 = yBase,
            rad = math.rad(vd.roll), tout = op and op.tout, aleat = op and op.aleat,
            sc = 0.45, scv = 10,                                  -- mola de escala: nasce pequena e ESTOURA passando do tamanho
            ang = 0, angv = (rng:NextInteger(0, 1) * 2 - 1) * 1.8,   -- balanço (pêndulo) da fenda em volta do centro
            centro = Vector3.new(pos.X, centroY(yBase, 80 * kF, vd), pos.Z),   -- centro final (usado pra testar a travessia)
        }
        riftP = 1
        bangFlash = 1
        fovPunch = 28
        zoomV = zoomV + 190   -- zoom de rasgo: FOV estica rápido e volta com pancada de borracha
        shakeDim = 1.2
        som(root, SETTINGS.DimSomAbrir, 2.5)
    end

    -- molas da fenda: escala (estouro e assentamento) e balanço (pêndulo que vai acalmando)
    local function molas(l, dt)
        local sd = math.min(dt, 1 / 30)
        l.scv = l.scv + (-420 * (l.sc - 1) - 17 * l.scv) * sd
        l.sc = math.clamp(l.sc + l.scv * sd, 0.2, 1.6)
        l.angv = l.angv + (-90 * l.ang - 5 * l.angv) * sd
        l.ang = l.ang + l.angv * sd
    end

    -- abre uma fenda num ponto aleatório da dimensão que leva a um lugar sorteado do mapa
    local function abrirAleatoria(root)
        if fase ~= "livre" or not dentro then return end
        local ok, d = pcall(sortearDestino)
        if not ok or not d then
            if SETTINGS.DimFendasDebug then
                warn("[FLASH] fenda aleatória: sem destino -> " .. tostring(d))
                avisar("Fenda aleatória", "Sem destino agora, tentando de novo...")
            end
            agendarFenda(true)   -- tenta de novo em instantes
            return
        end
        destinoAlt = d
        if SETTINGS.DimPrevia and previaOrig then   -- o espelho da fenda mostra o DESTINO sorteado, ao vivo
            criarPrevia(d.cf.Position, d.cf.LookVector, previaOrig.hora)
        end
        -- aparece em QUALQUER ponto ao redor de você (360°): se estiver fora da visão, a seta Flash nas bordas da tela guia
        local ang = rng:NextNumber(0, math.pi * 2)
        local dir = Vector3.new(math.cos(ang), 0, math.sin(ang))
        local dMin = math.max(SETTINGS.DimFendasDistMin, 40)
        local dist = rng:NextNumber(dMin, math.max(SETTINGS.DimFendasDistMax, dMin + 1))
        if SETTINGS.DimFendasDebug then print("[FLASH] fenda aleatória aberta ->", d.nome) end
        travar(root, {
            dir = dir, dist = dist, tout = SETTINGS.DimFendasTempo, aleat = true,
            y0 = SETTINGS.DimAltura + 3.5,                 -- base da fenda no chão da dimensão, não importa a sua altura
            tamMult = math.clamp(dist / 150, 1, 1.7),      -- as mais longe nascem maiores pra dar pra ver
        })
        avisar("⚡ Fenda aberta", d.nome)
    end

    -- ---------- seta Speed Force: ícone 3D (facetas com gradiente, extrusão, anel girando) apontando pra fenda ----------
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

        local function caixa(z, dy)   -- quadro que gira (o dy desloca na TELA, então a extrusão não gira junto com a luz)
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
        -- preenche um triângulo qualquer com faixas horizontais finas; a cor varia de cima (0) pra baixo (1)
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

        -- imagem com anti-serrilhado (EditableImage, em 2x): bordas lisas em qualquer ângulo.
        -- Devolve nil se o jogo/executor não permitir; aí usa as faixas + contorno arredondado.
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
        -- forma inteira (sem emenda no meio). esq/dir = gradientes de cada faceta. Retorna a imagem, se houver.
        local function forma(pai, pT, pL, pN, pR, esq, dir, z, lista)
            local y0, y1 = pT.Y, math.max(pL.Y, pR.Y)
            local function corXY(x, y)
                return (x < pT.X and esq or dir)(math.clamp((y - y0) / (y1 - y0), 0, 1))
            end
            local lab = imagemLisa(pai, { pT, pR, pN, pL }, corXY, z)
            if lab then return lab end
            preencher(pai, pT, pL, pN, esq, z, lista)
            preencher(pai, pT, pN, pR, dir, z, lista)
            -- reserva: contorno arredondado (anti-serrilhado do UICorner) cobre os degraus das faixas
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

        -- forma: ponta de flecha (dardo) apontando pra cima, com entalhe atrás
        local T, R, N, L = Vector2.new(38, 6), Vector2.new(66, 64), Vector2.new(38, 50), Vector2.new(10, 64)
        local CEN = Vector2.new(38, 40)
        local function ampliar(P, k) return CEN + (P - CEN) * k end

        -- anel girando atrás (igual ao portal do botão) + brilho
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

        -- extrusão (profundidade): duas cópias escuras, deslocadas pra baixo na tela
        local sombra2, sombra1 = caixa(45, 8), caixa(46, 4)
        local gSomb2 = grad(C3(4, 8, 30), C3(8, 14, 52), C3(10, 8, 44))
        local gSomb1 = grad(C3(25, 50, 160), C3(20, 40, 140), C3(30, 25, 120))
        local eT, eL, eN, eR = ampliar(T, 1.14), ampliar(L, 1.14), ampliar(N, 1.14), ampliar(R, 1.14)
        forma(sombra2, eT, eL, eN, eR, gSomb2, gSomb2, 45)
        forma(sombra1, eT, eL, eN, eR, gSomb1, gSomb1, 46)

        -- face: borda clara (bisel) + duas facetas (esquerda iluminada, direita no escuro)
        local tri = caixa(47, 0)
        local rim = {}
        local gRim = grad(C3(255, 255, 255), C3(185, 238, 255), C3(95, 175, 255))
        local flashImg
        if forma(tri, eT, eL, eN, eR, gRim, gRim, 47, rim) then
            local function branco() return Color3.new(1, 1, 1) end
            flashImg = imagemLisa(tri, { eT, eR, eN, eL }, branco, 47)   -- borda branca do aviso de "fechando"
            if flashImg then flashImg.Visible = false end
        end
        forma(tri, T, L, N, R, grad(C3(255, 255, 255), C3(150, 230, 255), C3(45, 100, 255)),
            grad(C3(140, 215, 255), C3(45, 110, 255), C3(45, 25, 130)), 48)
        linha(tri, T, N, 1.8, C3(255, 255, 255), 49, 0.15)                 -- aresta central brilhando
        linha(tri, T + Vector2.new(-1, 3), L + Vector2.new(3, -3), 1.6, C3(255, 255, 255), 49, 0.35)   -- brilho da borda esquerda
        linha(tri, N + Vector2.new(-6, 0), N + Vector2.new(6, 0), 1.4, C3(150, 95, 255), 49, 0.2)       -- vinco do entalhe
        -- rastro de velocidade atrás da seta (gira junto)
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

        -- distância: fonte e gradiente do título SPEED FORCE (Michroma negrito itálico), do lado de dentro da tela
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
            esconderSeta()   -- a fenda está na sua visão: sem seta
            return
        end
        local sd = criarSeta()
        -- direção na tela (vale também pra fenda ATRÁS da câmera: a seta aponta pro lado em que você deve virar)
        local rel = cam.CFrame:PointToObjectSpace(alvo)
        local d = Vector2.new(rel.X, -rel.Y)
        if d.Magnitude < 0.5 then d = Vector2.new(0, 1) end
        d = d.Unit
        sd.dir = sd.dir:Lerp(d, math.min(dt * 14, 1))
        if sd.dir.Magnitude < 0.05 then sd.dir = d end
        local u = sd.dir.Unit
        -- ponto na borda do retângulo da tela (com margem)
        local mx, my = 62, 84
        local hx, hy = vp.X / 2 - mx, vp.Y / 2 - my
        local tx = math.abs(u.X) > 1e-4 and hx / math.abs(u.X) or math.huge
        local ty = math.abs(u.Y) > 1e-4 and hy / math.abs(u.Y) or math.huge
        local pos = vp / 2 + u * math.min(tx, ty)
        sd.raiz.Position = UDim2.fromOffset(pos.X, pos.Y)
        local rot = math.deg(math.atan2(u.X, -u.Y))
        for _, c in ipairs(sd.giram) do c.Rotation = rot end
        -- pulso; nos últimos 3s a fenda está fechando: pisca branco e pulsa mais rápido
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
            r.BackgroundTransparency = 0.25 + 0.35 * math.abs(math.sin(relogio * 12 + i * 2))   -- rastro cintilando
        end
        -- distância, empurrada pro lado de dentro da tela
        local dd = (alvo - root.Position).Magnitude
        sd.dist.Text = tostring(math.floor(dd + 0.5))
        sd.dist.Position = UDim2.new(0.5, -u.X * 52, 0.5, -u.Y * 50)
        sd.raiz.Visible = true
    end

    -- ---------- loop (RenderStepped) ----------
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

        -- direção estável do movimento (para a fenda e os riscos)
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
        -- botão: aparece a partir de DimBotao de velocidade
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
            hud.brilho.Thickness = 2 + math.abs(math.sin(relogio * 6)) * 1.5   -- pulsa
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
            local pe = riftP ^ 1.6   -- começa devagar (rachadura) e rasga rápido no fim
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
            -- fenda aleatória: ela se vira de frente pra você enquanto está longe e TRAVA a direção quando você chega perto
            if lock.aleat and not lock.fixo then
                local dd = Vector3.new(lock.pos.X - root.Position.X, 0, lock.pos.Z - root.Position.Z)
                if dd.Magnitude < 60 then lock.fixo = true
                elseif dd.Magnitude > 0.01 then lock.dir = dd.Unit end
            end
            local k = lock.kF * lock.sc
            local H = 80 * k
            local centro = Vector3.new(lock.pos.X, centroY(lock.y0, H, lock.vd), lock.pos.Z)
            local respira = 1 + 0.035 * math.sin(relogio * 3.1) + 0.02 * math.sin(relogio * 5.3)   -- a fenda "respira" parada
            posicionarEstilo(centro, lock.dir, 1, k, dt, true, lock.rad + lock.ang, nil, lock.vd, respira)
            if lock.aleat then   -- longe: tremor e FOV leves; ficam fortes só quando você se aproxima
                local pr = math.clamp(1 - (lock.centro - root.Position).Magnitude / 180, 0, 1)
                fovDim = (14 + 10 * ease) * (0.35 + 0.65 * pr)
                shakeDim = 0.12 + 0.88 * pr * pr
            else
                fovDim = 14 + 10 * ease
                shakeDim = 1
            end

            -- só entra se ATRAVESSAR o rasgo (teste pelo trajeto: em alta velocidade você anda vários studs por frame)
            local cf = CFrame.lookAt(lock.centro, lock.centro + lock.dir) * CFrame.Angles(0, 0, lock.rad + lock.ang)
            local L = cf:PointToObjectSpace(root.Position)
            local ant = lock.antW and cf:PointToObjectSpace(lock.antW) or L
            lock.antW = root.Position
            local prox = math.clamp(1 - L.Z / math.max(lock.dist, 1), 0, 1)
            rolDimAlvo = lock.rad * 0.35 * (0.3 + 0.7 * prox)
            if (ant.Z > 0 and L.Z <= 0) or (lock.aleat and ant.Z < 0 and L.Z >= 0) then   -- a aleatória vale dos dois lados
                local a = ant.Z / (ant.Z - L.Z)
                local x = ant.X + (L.X - ant.X) * a
                local y = ant.Y + (L.Y - ant.Y) * a
                -- no X vale passar por qualquer um dos dois cortes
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
            -- 2s sem entrar: a fenda fecha (puxão: balança e depois costura)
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
                local ce = c ^ 2.4   -- aperta devagar e BATE no final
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

    -- atalho: abre/fecha a fenda na hora (teste ou se ficar preso)
    keep(UIS.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed or not SETTINGS.DimAtalho or not SETTINGS.DimAtiva then return end
        if input.KeyCode ~= SETTINGS.DimTecla or fase ~= "livre" then return end
        local root = Character and Character:FindFirstChild("HumanoidRootPart")
        if root then criarHud() travar(root) end
    end))

    -- tecla de teste: dentro da dimensão, abre uma fenda aleatória na hora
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
        forcar = limpar,   -- morte/respawn/desligar: restaura tudo sem teleportar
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
    if shakeDim > 0.01 then
        local tt = os.clock() * 42
        cam.CFrame *= CFrame.new(math.noise(tt, 3.1) * 0.5 * shakeDim, math.noise(tt, 9.3) * 0.5 * shakeDim, 0)
            * CFrame.Angles(0, 0, math.noise(tt, 17.7) * 0.025 * shakeDim)
    end
    -- rolagem da câmera: inclina junto com a fenda (diagonal / deitada) enquanto você cruza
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

    -- FOV dinâmico + soco do arranque (o soco decai sozinho)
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
-- SHIFTLOCK (o BONECO gira para onde a câmera olha; câmera de ombro com transição suave + balanço realista)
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

    -- ---------- estado da câmera de ombro / balanço ----------
    local blend = 0                                   -- 0 = câmera normal, 1 = shiftlock completo (suavizado)
    local molaPos, molaVel = Vector3.zero, Vector3.zero   -- mola de inércia da câmera (espaço da câmera)
    local fase, bobAmp, rollLean = 0, 0, 0
    local noArAntes, vyAntes = false, 0

    local function resetarBalanco()
        molaPos, molaVel = Vector3.zero, Vector3.zero
        bobAmp, rollLean, noArAntes, vyAntes = 0, 0, false, 0
    end

    -- ombro suave + inércia por mola + balanço de passada + respiração + inclinação lateral + impacto ao pousar
    local function balancoCamera(cam, h, root, dt)
        dt = math.min(dt, 1 / 30)
        local kJ = math.max(SpeedForce and SpeedForce.escalaJogador() or 1, 0.05)
        local v = root.AssemblyLinearVelocity / kJ
        local vH = Vector3.new(v.X, 0, v.Z)
        local vl = cam.CFrame:VectorToObjectSpace(vH)      -- velocidade no espaço da câmera
        local velH = vH.Magnitude
        local fator = math.clamp(velH / 50, 0, 1)
        local noAr = h.FloorMaterial == Enum.Material.Air
        local t = os.clock()

        -- impacto ao pousar: a câmera afunda e volta pela mola
        if noArAntes and not noAr and vyAntes < -20 then
            molaVel += Vector3.new(0, math.max(vyAntes * 0.06, -10), 0)
        end
        noArAntes, vyAntes = noAr, v.Y

        -- mola: câmera fica pra trás ao acelerar pra frente, escorrega no strafe e acompanha o pulo/queda
        local alvo = Vector3.new(
            math.clamp(-vl.X * 0.010, -1.2, 1.2),
            math.clamp(-v.Y * 0.012, -1.5, 1.5),
            math.clamp(-vl.Z * 0.012, -1, 3))
        molaVel += ((alvo - molaPos) * 55 - molaVel * 10) * dt
        molaPos += molaVel * dt

        -- balanço de passada (só no chão e andando), cresce com a velocidade
        local alvoAmp = (not noAr and velH > 2) and fator or 0
        bobAmp += (alvoAmp - bobAmp) * (1 - math.exp(-8 * dt))
        fase += dt * (7 + 7 * fator)
        local parado = 1 - bobAmp
        local bx = math.sin(fase) * 0.07 * bobAmp + math.sin(t * 0.9) * 0.025 * parado
        local by = math.sin(fase * 2) * 0.09 * bobAmp + math.sin(t * 1.7) * 0.02 * parado
        local br = math.sin(fase) * 0.012 * bobAmp + math.sin(t * 0.7) * 0.002 * parado

        -- inclinação lateral no strafe (sem mexer no pitch: a mira não sobe/desce sozinha)
        rollLean += (math.clamp(-vl.X * 0.0011, -0.07, 0.07) - rollLean) * (1 - math.exp(-6 * dt))

        local e = blend * blend * (3 - 2 * blend)           -- smoothstep: entrada/saída bem suave
        local s = e * SETTINGS.ShiftLockSway
        local ombro = Vector3.new(SETTINGS.ShiftLockOffsetX, SETTINGS.ShiftLockOffsetY, 0) * e
        cam.CFrame = cam.CFrame * CFrame.new(ombro + (molaPos + Vector3.new(bx, by, 0)) * s)
            * CFrame.Angles(0, 0, (rollLean + br) * s)
    end

    -- ---------- gira o boneco até onde a câmera olha ----------
    local function girar(cam, h, root, dt)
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

        local olhar = cam.CFrame.LookVector                 -- lido ANTES do balanço (sem realimentação)
        local plano = Vector3.new(olhar.X, 0, olhar.Z)
        if plano.Magnitude < 0.05 then return end           -- olhando reto pra cima/baixo: mantém a direção
        local alvo = CFrame.lookAt(Vector3.zero, plano)
        local k = SETTINGS.ShiftLockSuavidade
        local rot = alvo
        if k and k > 0 then
            rot = root.CFrame.Rotation:Lerp(alvo, 1 - math.exp(-k * dt))
        end
        root.CFrame = CFrame.new(root.Position) * rot       -- só gira; posição fica onde está
    end

    pcall(function() RunService:UnbindFromRenderStep("FlashShiftLock") end)
    -- depois da câmera do Roblox (Camera) e do FlashCamera (Camera + 1)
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
            -- guarda o AutoRotate original de cada Humanoid (respawn troca de Humanoid)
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
        Dimensao.setCor(t.cor, t.nucleo)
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
    preventSliding(root, dt)
    updateIdleStatus()
    updateRunAnimation()
    updateTrails(dt)
    updateSpeedPanel()
end

-- =========================================================
-- PERSONAGEM
-- =========================================================
-- ATRAVESSAR PAREDES (botão / tecla G): o corpo vibra e passa pelos obstáculos
-- =========================================================
do
    local TECLA = Enum.KeyCode.G
    local VIBRA = 0.18   -- força da vibração (studs); 0 desliga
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

    -- ainda tem parede no meio do corpo? (a caixa não encosta no chão)
    local function dentroDeParede(char, root)
        local params = OverlapParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = { char }
        params.RespectCanCollide = true
        return #Workspace:GetPartBoundsInBox(root.CFrame, Vector3.new(1.8, 3, 1.4), params) > 0
    end

    -- ---------- clones vibrando dentro do corpo (mesmo método dos clones do desvio do Homem-Aranha) ----------
    local N_CLONES = 10      -- quantidade de clones (mais cópias = borrão mais contínuo)
    local VIBRA_HZ = 60      -- quantas vezes por segundo a vibração sorteia uma posição nova (velocidade normal)
    local RAIO_CLONES = 0.3  -- vibração máxima (studs) para os lados e para frente/trás
    local VEL_ENTRA_SAI = 5  -- velocidade do "sai e entra" no corpo (rad/s)
    -- EFEITO DE BORRÃO
    local CLONE_TRANSP = 0.55   -- transparência das cópias (0.4 = borrão mais forte, 0.7 = mais fraco)
    local GIRO_BORRAO = 0.06    -- tremida de rotação (rad) de cada cópia, deixa o contorno "esfumaçado"
    local ALTURA_BORRAO = 0.12  -- tremida vertical (studs)
    local BLUR_TELA = 3         -- borrão leve na tela enquanto vibra (0 desliga)
    local blurVibra = Instance.new("BlurEffect")
    blurVibra.Name = "FlashDimVibra"   -- "FlashDim..." = não é desligado pela Speed Force
    blurVibra.Size = 0
    blurVibra.Parent = Lighting
    local clones, clonesChar = {}, nil
    local partesClones = {}   -- partes dos clones: a colisão é desligada à força todo frame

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
                Instance.new("Animator").Parent = hum   -- o clone precisa de um Animator pra tocar as animações
            end
        end

        local partes = {}
        for _, o in ipairs(modelo:GetDescendants()) do
            if o:IsA("BasePart") then
                -- só a HumanoidRootPart fica ancorada: se TODAS as partes forem ancoradas, as juntas
                -- (Motor6D) não movem mais os membros e a animação congela na pose do momento do clone
                o.Anchored = (o.Name == "HumanoidRootPart")
                o.CanCollide, o.CanTouch, o.CanQuery, o.CastShadow = false, false, false, false
                o.Massless = true
                -- cópia semi-transparente: várias cópias sobrepostas = borrão
                if o.Transparency < CLONE_TRANSP then o.Transparency = CLONE_TRANSP end
                partes[#partes + 1] = o
                partesClones[o] = true
            elseif o:IsA("Decal") or o:IsA("Texture") then
                if o.Transparency < CLONE_TRANSP then o.Transparency = CLONE_TRANSP end   -- rosto também esmaece
            end
        end

        -- copia a pose (animação) do corpo real para o clone, junta por junta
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
            ox = 0, oy = 0, oz = 0, giro = 0,        -- posição atual da vibração
            tx = 0, ty = 0, tz = 0, tg = 0, prox = 0, -- alvo sorteado e quando sortear o próximo
            animator = hum and hum:FindFirstChildOfClass("Animator"), tracks = {},
            fase = math.random() * 6.283,           -- cada clone entra/sai do corpo em um ritmo próprio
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

    -- o clone toca as MESMAS animações que o seu boneco está tocando agora (mesmo id, tempo, velocidade e peso)
    local function espelharAnimacoes(c, hum)
        local real = hum:FindFirstChildOfClass("Animator")
        if not real or not c.animator then
            -- sem Animator: copia a pose junta por junta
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
                    ct.TimePosition = rt.TimePosition   -- só corrige se saiu do compasso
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

    -- colisão forçada desligada (o Humanoid do clone tenta religar sozinho)
    keep(RunService.Stepped:Connect(function()
        for part in pairs(partesClones) do
            if not part.Parent then
                partesClones[part] = nil
            elseif part.CanCollide then
                part.CanCollide = false
            end
        end
    end))

    -- ---------- SOM da vibração (fade ao ativar / fade abafado ao desativar) ----------
    local SOM_ID = "rbxassetid://117018931729046"
    local SOM_VOLUME = 0.8       -- volume final
    local SOM_LOOP = true        -- true = toca em loop enquanto vibra; false = toca uma vez
    local FADE_ENTRADA = 0.35    -- segundos do fade-in
    local FADE_SAIDA = 0.7       -- segundos do fade-out
    local ABAFADO_ALTO = -45     -- quanto os agudos somem no abafado (0 = nada, -80 = máximo)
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
            abafo.MidGain, abafo.HighGain = ABAFADO_MEDIO, ABAFADO_ALTO   -- começa abafado e "abre"
            som.TimePosition = 0
            som:Play()
            TweenService:Create(som, TweenInfo.new(FADE_ENTRADA, Enum.EasingStyle.Quad), { Volume = SOM_VOLUME }):Play()
            TweenService:Create(abafo, TweenInfo.new(FADE_ENTRADA * 1.5, Enum.EasingStyle.Quad), { MidGain = 0, HighGain = 0 }):Play()
        elseif som.IsPlaying then
            -- desativando: o som vai ficando abafado (sem agudos) enquanto some
            TweenService:Create(abafo, TweenInfo.new(FADE_SAIDA, Enum.EasingStyle.Quad), { MidGain = ABAFADO_MEDIO, HighGain = ABAFADO_ALTO }):Play()
            TweenService:Create(som, TweenInfo.new(FADE_SAIDA, Enum.EasingStyle.Quad), { Volume = 0 }):Play()
            task.delay(FADE_SAIDA + 0.05, function()
                if somToken == meu then som:Stop() end   -- se ligou de novo no meio, não para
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

    -- velocidade da vibração: 1 normal; na Speed Force (câmera lenta) cai junto com os seus efeitos
    local function escalaVibra()
        local ok, v = pcall(function() return SpeedForce and SpeedForce.escalaMeus() or 1 end)
        return math.clamp(ok and v or 1, 0.05, 1)
    end
    local jx, jz, jtx, jtz, jprox = 0, 0, 0, 0, 0   -- tremida do corpo real (junta Root)

    botao.MouseButton1Click:Connect(function() definir(not ligado) end)
    keep(UIS.InputBegan:Connect(function(input, processado)
        if not processado and input.KeyCode == TECLA then definir(not ligado) end
    end))

    keep(RunService.Stepped:Connect(function(_, dtS)
        local char = Player.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not root then return end

        if not ligado then
            -- só volta a colidir depois de sair da parede (senão você é arremessado)
            if next(originais) and not dentroDeParede(char, root) then restaurar() end
            return
        end

        for _, d in ipairs(char:GetDescendants()) do
            if d:IsA("BasePart") and d.CanCollide then
                originais[d] = true
                d.CanCollide = false
            end
        end

        apagarBrilho()   -- a habilidade não usa mais Highlight

        local tronco = char:FindFirstChild("LowerTorso")
        local junta = tronco and tronco:FindFirstChild("Root") or root:FindFirstChild("RootJoint")
        if junta and VIBRA > 0 then
            -- sorteia uma posição nova VIBRA_HZ * escala vezes por segundo e desliza até ela (câmera lenta = tremida lenta)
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

    -- os clones vibram aleatoriamente 1 stud para os lados e frente/trás (RenderStepped = sem atraso visual)
    keep(RunService.RenderStepped:Connect(function(dt)
        -- borrão de tela: treme levemente enquanto vibra e some suave ao desligar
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
        if clonesChar ~= char then criarClones(char) end   -- ligou agora ou renasceu

        local esc = escalaVibra()
        local agora = os.clock()
        local a = math.min(1, dt * VIBRA_HZ * esc)   -- esc = 1: pula direto pro alvo (igual antes); esc baixo: desliza devagar

        local cam = Workspace.CurrentCamera
        if not cam then return end
        -- câmera colada no corpo (1ª pessoa): esconde os clones pra não tampar a tela
        local perto = (cam.CFrame.Position - root.Position).Magnitude < 3

        for _, c in ipairs(clones) do
            local modelo = c.modelo
            if modelo.Parent ~= cam then modelo.Parent = cam end   -- fora do Workspace: nenhum outro sistema do script enxerga

            espelharAnimacoes(c, hum)

            -- vibração independente em cada eixo (X = esquerda/direita, Z = frente/trás),
            -- modulada por um "sai e entra" no corpo: 0 = dentro do boneco, 1 = RAIO_CLONES para fora
            c.fase += dt * c.vel * esc   -- o "sai e entra" também desacelera na câmera lenta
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

    -- morte / respawn / descarregar o script
    function Arrancada.desligarFase()
        definir(false)
        restaurar()
    end
end

-- =========================================================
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
    Dimensao.descarregar()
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

pcall(function()
    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = "Flash Unificado v18.0",
        Text = "Toque no botão do raio para ativar o modo Flash! Chegue a 850 de velocidade para abrir a Speed Force Dimension.",
        Duration = 5,
    })
end)
