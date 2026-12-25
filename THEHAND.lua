local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Debris = game:GetService("Debris")

-- Executa junto o script anti-fall-damage (em task.spawn + pcall: se falhar, não afeta o resto)
task.spawn(function()
    local ok, err = pcall(function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/hatsunemiku51111-cloud/SCRIPT/refs/heads/main/antifalldamagescripts.lua"))()
    end)
    if not ok then warn("[antifall] falhou ao carregar: " .. tostring(err)) end
end)

-- Executa junto o script de iluminação (em task.spawn + pcall: se falhar, não afeta o resto)
task.spawn(function()
    local ok, err = pcall(function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/hatsunemiku51111-cloud/SCRIPT/refs/heads/main/LightingExecutor.lua"))()
    end)
    if not ok then warn("[LightingExecutor] falhou ao carregar: " .. tostring(err)) end
end)

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local hum = character:WaitForChild("Humanoid")

-- ============================================================
-- SISTEMA DE FALAS = LEGENDAS (estilo Sandevistan, tema JoJo)
-- Okuyasu Nijimura + The Hand: as legendas substituem os balões de fala.
-- ============================================================
local Falar, legendaCancelar   -- o resto fica dentro de um bloco (limite de 200 locals do Lua)
do
local LEGENDA_ATIVA = true
local LEGENDA_NOME = "OKUYASU NIJIMURA"   -- nome do falante mostrado em cima do texto
local LEGENDA_BASE = 245                  -- distância (px) da base da tela: fica acima da hotbar
local LEGENDA_COR_NOME = Color3.fromRGB(255, 214, 40)   -- amarelo JoJo
local LEGENDA_CAMADA_A = Color3.fromRGB(170, 60, 255)   -- roxo (esquerda)
local LEGENDA_CAMADA_B = Color3.fromRGB(40, 140, 255)   -- azul The Hand (direita)
local LEGENDA_BRANCO = Color3.new(1, 1, 1)
local LEGENDA_FONTE = Enum.Font.Bangers

-- estilo por emoção: tremor, pulo, estouros de glitch (letras viram símbolos), gogogo
local LEGENDA_EMOCOES = {
    calmo   = {tremor = 0,   pulso = 0},
    bobo    = {tremor = 0,   pulso = 0.03, pulo = true},
    raiva   = {tremor = 1.6, pulso = 0.07, gogogo = true},
    euforia = {tremor = 0.7, pulso = 0.10, pulo = true, gogogo = true},
    dor     = {tremor = 1.0, pulso = 0.04, balanca = true},
    epico   = {tremor = 1.2, pulso = 0.08, gogogo = true, glitch = true},
}

local LEGENDA_EVENTOS = {
    stand_on = {prio = 3, recarga = 1, falas = {
        {"Aparece, The Hand! Quem se meter vai sumir!", "epico"},
        {"Eu não sou inteligente, mas isso eu sei fazer!", "raiva"},
        {"Vem, The Hand! Hora de apagar!", "euforia"},
        {"Okuyasu Nijimura na área!", "euforia"},
    }},
    stand_off = {prio = 2, recarga = 1, falas = {
        {"Tá, tá... descansa, The Hand.", "calmo"},
        {"Hã? Já acabou? Beleza.", "bobo"},
        {"Depois a gente apaga mais coisa.", "calmo"},
    }},
    erase = {prio = 4, recarga = 0.5, falas = {
        {"Vou apagar você!", "raiva"},
        {"Some daqui! The Hand!", "epico"},
        {"Nem vai sentir... porque não vai sobrar nada!", "raiva"},
        {"Pega ele, The Hand!", "euforia"},
    }},
    erase_hit = {prio = 4, recarga = 0.5, falas = {
        {"Apagado! Nem sobrou cinza!", "euforia"},
        {"Eu avisei, não avisei?", "bobo"},
        {"Hehe... foi mal, apaguei tudo.", "bobo"},
        {"O espaço entre nós sumiu. E você junto!", "epico"},
    }},
    erase_obj = {prio = 4, recarga = 0.5, falas = {
        {"Some daí, The Hand!", "raiva"},
        {"Não preciso de parede nenhuma!", "euforia"},
        {"Vou apagar isso aí!", "raiva"},
        {"Eu sou burro, mas apagar coisa eu sei!", "bobo"},
    }},
    pull = {prio = 4, recarga = 0.5, falas = {
        {"Vem pra cá!", "euforia"},
        {"Eu apago o espaço entre a gente!", "epico"},
        {"Aproxima, The Hand!", "raiva"},
        {"Se eu cortar o espaço, você vem até mim!", "epico"},
    }},
    pull_hit = {prio = 4, recarga = 0.5, falas = {
        {"Chegou rapidinho, né?", "bobo"},
        {"O espaço sumiu! Agora tá aqui!", "euforia"},
        {"Hehe... a distância foi apagada.", "calmo"},
    }},
    kuso = {prio = 4, recarga = 0.5, falas = {
        {"Kuso!", "raiva"},
        {"Maldição! Escapou!", "raiva"},
        {"Droga! Errei de novo!", "dor"},
    }},
    selferase = {prio = 3, recarga = 0.5, falas = {
        {"Corta o espaço, The Hand!", "euforia"},
        {"Aqui, ali... tanto faz!", "bobo"},
        {"Lá vou eu!", "euforia"},
    }},
    cutscene = {prio = 5, recarga = 0, falas = {
        {"Omae wa kono Nijimura Okuyasu no Za Hando ga kesu!", "epico"},
    }},
    ocioso = {prio = 1, recarga = 0, falas = {
        {"Hã? Eu ia falar uma coisa... esqueci.", "bobo"},
        {"Ei, Josuke! ...cadê o Josuke?", "bobo"},
        {"Eu sou burro, mas meu poder não é!", "calmo"},
        {"Será que sobrou croquete?", "bobo"},
    }},
    dano = {prio = 2, recarga = 3, falas = {
        {"Ai! Isso doeu, seu cara!", "dor"},
        {"Eu não vou cair assim fácil!", "raiva"},
        {"Tá, isso foi forte...", "dor"},
    }},
    morte = {prio = 6, recarga = 0, falas = {
        {"Josuke... desculpa...", "dor"},
        {"Pelo menos... apaguei bastante coisa...", "dor"},
    }},
}

local legenda = {gui = nil, raiz = nil, nome = nil, a = nil, b = nil, principal = nil, gogogo = nil, token = 0, prio = 0, fim = 0}
local legendaUltimoUso = {}
local legendaBag = {}
local LEGENDA_SIMBOLOS = {"#", "@", "%", "&", "?", "!", "/", "|", "<", ">", "X", "*"}

local function legendaEmbaralhar(texto, q)
    local out = {}
    for _, cp in utf8.codes(texto) do
        if cp ~= 32 and math.random() < q then
            table.insert(out, LEGENDA_SIMBOLOS[math.random(1, #LEGENDA_SIMBOLOS)])
        else
            table.insert(out, utf8.char(cp))
        end
    end
    return table.concat(out)
end

local function legendaGarantirGui()
    if legenda.gui and legenda.gui.Parent then return legenda end
    local gui = Instance.new("ScreenGui")
    gui.Name = "TheHandFalas"
    gui.IgnoreGuiInset = true
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 850
    pcall(function() gui.ScreenInsets = Enum.ScreenInsets.None end)
    gui.Parent = player:WaitForChild("PlayerGui")

    local raiz = Instance.new("Frame")
    raiz.Name = "Legenda"
    raiz.Size = UDim2.new(0.84, 0, 0, 84)
    raiz.AnchorPoint = Vector2.new(0, 1)
    raiz.Position = UDim2.new(0.08, 0, 1, -LEGENDA_BASE)
    raiz.BackgroundTransparency = 1
    raiz.Visible = false
    raiz.ZIndex = 17
    raiz.Parent = gui

    local nome = Instance.new("TextLabel")
    nome.Name = "Nome"
    nome.Size = UDim2.new(1, 0, 0, 20)
    nome.BackgroundTransparency = 1
    nome.Text = ""
    nome.TextColor3 = LEGENDA_COR_NOME
    nome.Font = LEGENDA_FONTE
    nome.TextSize = 18
    nome.TextXAlignment = Enum.TextXAlignment.Left
    nome.ZIndex = 19
    nome.Parent = raiz
    local nomeStroke = Instance.new("UIStroke")
    nomeStroke.Color = Color3.fromRGB(60, 0, 110)
    nomeStroke.Thickness = 1.5
    nomeStroke.Parent = nome

    local function camada(cor, z)
        local l = Instance.new("TextLabel")
        l.Size = UDim2.new(1, 0, 1, -22)
        l.Position = UDim2.new(0, 0, 0, 22)
        l.BackgroundTransparency = 1
        l.Text = ""
        l.TextColor3 = cor
        l.Font = LEGENDA_FONTE
        l.TextScaled = true
        l.TextWrapped = true
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.TextYAlignment = Enum.TextYAlignment.Top
        l.ZIndex = z
        l.Parent = raiz
        local c = Instance.new("UITextSizeConstraint")
        c.MaxTextSize = 30
        c.MinTextSize = 10
        c.Parent = l
        return l
    end
    legenda.gui, legenda.raiz, legenda.nome = gui, raiz, nome
    legenda.a = camada(LEGENDA_CAMADA_A, 17)
    legenda.b = camada(LEGENDA_CAMADA_B, 17)
    legenda.principal = camada(LEGENDA_BRANCO, 18)
    local pst = Instance.new("UIStroke")
    pst.Color = Color3.fromRGB(30, 0, 60)
    pst.Thickness = 1.2
    pst.Parent = legenda.principal

    -- "ゴゴゴ" (efeito sonoro de JoJo) tremendo atrás da legenda
    local gg = Instance.new("TextLabel")
    gg.Name = "GoGoGo"
    gg.Size = UDim2.new(0, 160, 0, 30)
    gg.AnchorPoint = Vector2.new(1, 1)
    gg.Position = UDim2.new(1, 0, 0, 14)
    gg.BackgroundTransparency = 1
    gg.Text = "ゴゴゴゴ"
    gg.TextColor3 = Color3.fromRGB(255, 80, 200)
    gg.Font = Enum.Font.GothamBlack
    gg.TextSize = 24
    gg.TextXAlignment = Enum.TextXAlignment.Right
    gg.Visible = false
    gg.ZIndex = 16
    gg.Parent = raiz
    legenda.gogogo = gg
    return legenda
end

local function legendaMostrar(texto, emo, prio, duracao)
    local ui = legendaGarantirGui()
    local e = LEGENDA_EMOCOES[emo] or LEGENDA_EMOCOES.calmo
    legenda.token += 1
    local meuToken = legenda.token

    local n = utf8.len(texto) or #texto
    local tEntrada = 0.18
    local tLer = duracao or (1.3 + n * 0.05)
    local tFade = 0.4
    local tFim = tLer + tFade
    local jitBase = 1 + math.floor(e.tremor)
    local chanceKick = e.glitch and 1.4 or (e.tremor * 0.25)

    legenda.prio = prio
    legenda.fim = os.clock() + tFim

    ui.nome.Text = LEGENDA_NOME
    ui.principal.Text, ui.a.Text, ui.b.Text = texto, texto, texto
    ui.gogogo.Visible = e.gogogo == true
    ui.raiz.Visible = true

    task.spawn(function()
        local t0 = os.clock()
        local ultimo = t0
        local kick = 1
        while legenda.token == meuToken do
            local agora = os.clock()
            local dt = agora - ultimo
            ultimo = agora
            local t = agora - t0
            if t >= tFim then break end

            kick = math.max(0, kick - dt * 5)
            if chanceKick > 0 and math.random() < chanceKick * dt then kick = 1 end

            local fadeK = (t > tLer) and math.clamp((t - tLer) / tFade, 0, 1) or 0
            local entra = math.clamp(t / tEntrada, 0, 1)
            local trans = 1 - (1 - fadeK) * entra
            local transCamada = 1 - (1 - 0.35) * (1 - trans)

            local jit = jitBase + math.floor(kick * 8) + ((t < tEntrada) and 4 or 0)
            ui.a.Position = UDim2.new(0, -math.random(0, jit), 0, 22 + math.random(-1, 1))
            ui.b.Position = UDim2.new(0, math.random(0, jit), 0, 22 + math.random(-1, 1))

            local scr = (kick > 0.4) and (0.12 * kick) or 0
            if e.glitch then scr = math.max(scr, 0.03) end
            if t < tEntrada then scr = math.max(scr, 0.25) end
            local novo = (scr > 0) and legendaEmbaralhar(texto, scr) or texto
            if ui.principal.Text ~= novo then ui.principal.Text = novo end

            ui.principal.TextTransparency = trans
            ui.nome.TextTransparency = trans
            ui.a.TextTransparency = transCamada
            ui.b.TextTransparency = transCamada
            if e.gogogo then
                ui.gogogo.TextTransparency = trans
                ui.gogogo.Position = UDim2.new(1, math.random(-2, 2), 0, 14 + math.random(-2, 2))
            end

            local dy = 0
            if e.pulo then dy = -math.abs(math.sin(t * 9)) * 3 end
            if e.balanca then dy = math.sin(t * 3) * 1.5 end
            ui.raiz.Position = UDim2.new(0.08, 0, 1, dy - LEGENDA_BASE)

            RunService.RenderStepped:Wait()
        end
        if legenda.token == meuToken then
            ui.raiz.Visible = false
            legenda.prio = 0
            legenda.fim = 0
        end
    end)
end

-- Esconde a legenda atual (só se a prioridade dela for <= prioMax)
legendaCancelar = function(prioMax)
    if legenda.raiz and legenda.fim > os.clock() and legenda.prio <= (prioMax or 99) then
        legenda.token += 1
        legenda.raiz.Visible = false
        legenda.prio = 0
        legenda.fim = 0
    end
end

Falar = function(evento, forcar, duracao)
    if not LEGENDA_ATIVA then return end
    local def = LEGENDA_EVENTOS[evento]
    if not def then return end
    local agora = os.clock()
    if not forcar and agora - (legendaUltimoUso[evento] or -999) < (def.recarga or 0) then return end
    if agora < legenda.fim and def.prio < legenda.prio then return end   -- só interrompe se for igual ou mais importante
    local bag = legendaBag[evento]
    if not bag or #bag == 0 then
        bag = {}
        for i = 1, #def.falas do bag[i] = i end
        for i = #bag, 2, -1 do
            local j = math.random(1, i)
            bag[i], bag[j] = bag[j], bag[i]
        end
        legendaBag[evento] = bag
    end
    local f = def.falas[table.remove(bag)]
    legendaUltimoUso[evento] = agora
    legendaMostrar(f[1], f[2], def.prio, duracao)
end

-- Reação a dano e morte
local function legendaLigarHumanoid(h)
    if not h then return end
    local ultimaVida = h.Health
    h.HealthChanged:Connect(function(v)
        local dano = ultimaVida - v
        ultimaVida = v
        if v <= 0 then
            Falar("morte", true)
        elseif dano >= 8 then
            Falar("dano")
        end
    end)
end
legendaLigarHumanoid(hum)
player.CharacterAdded:Connect(function(c)
    legendaCancelar(99)
    legendaLigarHumanoid(c:WaitForChild("Humanoid"))
end)
end

-- =========================================================
-- Animações customizadas do player, idle variant e pegadas: REMOVIDOS.
-- Fica só o básico que o resto do script ainda usa (WalkSpeed original e JumpPower).
-- =========================================================

local SETTINGS = { JumpPower = 50 }
local originalWalkSpeed_anim = 16

local function onCharacterAddedBase(char)
    character = char
    hum = char:WaitForChild("Humanoid")
    originalWalkSpeed_anim = hum.WalkSpeed
    if hum.RigType == Enum.HumanoidRigType.R15 then
        hum.JumpPower = SETTINGS.JumpPower
    end
end

player.CharacterAdded:Connect(onCharacterAddedBase)
if player.Character then onCharacterAddedBase(player.Character) end

-- ============================================================
-- ASSETS DO THE HAND
-- ============================================================
local ASSETS = {
    STAND_ACTIVATE_SFX = "rbxassetid://1228344855",
    ERASE_SOUND = "rbxassetid://102671360937528",
    STAND_IDLE = "rbxassetid://98789048056989",
    STAND_WALK = "rbxassetid://91106826233224",
    STAND_RUN = "rbxassetid://99823081022996",  
    ERASE_ANIM = "rbxassetid://139217391004393",
    STAND_IMAGE = "rbxassetid://71063600838165",
    ERASE_IMAGE = "rbxassetid://107526909795121",
    OI_IMAGE = "94794505267303",
    KUSO_IMAGE = "83774881013358",
 
    ACTIVATE_BUBBLES = {
    "94794505267303",   
    "119730997112794",  
    "81663476180868",   
    "106366607174396",  
},
    ACTIVATE_VARIATIONS = {
        {
            sound = "rbxassetid://6977509859",
            bubble = "94794505267303",
        },
        {
            sound = "rbxassetid://1228344855",
            bubble = "91845561226836",
        },
    },
    DEACTIVATE_BUBBLES = {
        "84402000641079",
        "120879643794125",
    },
}

local COLORS = {
    Blue       = Color3.fromRGB(0, 100, 255),
    LightBlue  = Color3.fromRGB(100, 180, 255),
    White      = Color3.fromRGB(255, 255, 255),
    Black      = Color3.fromRGB(10, 10, 15),
    Yellow     = Color3.fromRGB(255, 255, 100),
}

-- ============================================================
-- VARIÁVEIS DO STAND
-- ============================================================
local STAND_OFFSET = Vector3.new(3, 2.5, 2.5)
local isStandActive = false
local isAttacking = false
local currentStand = nil
local idleTrack = nil
local walkTrack = nil
local runTrack = nil  
local buttonDebounce = false
local flingNoclipHumans = {}
local flingNoclipConstraints = {}
local FlingTargetRoot = nil

local COOLDOWNS = {
    Erase = 1.7,
    SelfErase = 2.5,
}

local lastUsed = {Erase = 0, SelfErase = 0}
local isAbilityLocked = {Erase = false, SelfErase = false}

-- ============================================================
-- FUNÇÃO AUXILIAR: ENCONTRAR MÃO DIREITA (CORRIGIDO)
-- ============================================================
local function findRightHand(model)
    if not model then return nil end
    
    -- Tenta encontrar diretamente
    local rightHand = model:FindFirstChild("RightHand")
    if rightHand and rightHand:IsA("BasePart") then
        return rightHand
    end
    
    -- Procura no Right Arm (R15/Rthro)
    local rightArm = model:FindFirstChild("Right Arm") or model:FindFirstChild("RightArm")
    if rightArm and rightArm:IsA("BasePart") then
        rightHand = rightArm:FindFirstChild("RightHand")
        if rightHand then return rightHand end
    end
    
    -- Procura recursivamente em todos os descendentes
    for _, descendant in ipairs(model:GetDescendants()) do
        if descendant.Name == "RightHand" and descendant:IsA("BasePart") then
            return descendant
        end
    end
    
    -- Fallback: usa qualquer parte que contenha "RightHand" no nome
    for _, descendant in ipairs(model:GetDescendants()) do
        if descendant:IsA("BasePart") and descendant.Name:find("RightHand") then
            return descendant
        end
    end
    
    warn("⚠️ Não foi possível encontrar a mão direita do Stand")
    return nil
end

-- ============================================================
-- 🧱 NOCLIP TEMPORÁRIO (SÓ ATIVA NO ERASE POR 3 SEGUNDOS)
-- ============================================================
local tempNoclipConnection = nil
local tempNoclipEndTime = 0

local function desativarColisaoModelo(model)
    for _, part in ipairs(model:GetDescendants()) do
        if part:IsA("BasePart") then
            part.CanCollide = false
        end
    end
end

local function ativarNoClipTemporario()
    -- Se já existe uma conexão, limpa
    if tempNoclipConnection then
        tempNoclipConnection:Disconnect()
        tempNoclipConnection = nil
    end
    
    -- Marca o tempo de início
    tempNoclipEndTime = tick() + 3  -- 3 segundos
    
    local localPlayer = Players.LocalPlayer
    
    tempNoclipConnection = RunService.Stepped:Connect(function()
        -- Verifica se passou 3 segundos
        if tick() >= tempNoclipEndTime then
            if tempNoclipConnection then
                tempNoclipConnection:Disconnect()
                tempNoclipConnection = nil
                print("🔓 Noclip temporário desativado")
            end
            return
        end
        
        -- Desativa colisão de outros jogadores
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= localPlayer and player.Character then
                pcall(function()
                    desativarColisaoModelo(player.Character)
                end)
            end
        end
        
        -- Desativa colisão de NPCs
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("Humanoid") then
                local npc = obj.Parent
                if npc and npc:IsA("Model") and npc ~= character then
                    if npc:FindFirstChild("HumanoidRootPart") then
                        pcall(function()
                            desativarColisaoModelo(npc)
                        end)
                    end
                end
            end
        end
    end)
    
    print("🔒 Noclip temporário ativado (3 segundos)")
end

local function desativarNoClipTemporario()
    if tempNoclipConnection then
        tempNoclipConnection:Disconnect()
        tempNoclipConnection = nil
        print("🔓 Noclip temporário desativado manualmente")
    end
end

-- ============================================================
-- TOUCH FLING (burst de velocidade, tecnica do XJ_Fling)
-- O meu corpo vai ate o root do alvo e, a cada Heartbeat, envia uma velocidade
-- enorme que e devolvida depois do RenderStepped. Substitui o NaN Fling (patched).
-- Valores abaixo vem do XJ_Fling.txt do usuario; nao foram calibrados por mim.
-- ============================================================
local FLING_POWER_MULT = 20000000000
local FLING_MAX_TIME   = 3
-- true: o corpo vai ao alvo so entre o Heartbeat e o RenderStepped e volta antes de desenhar,
--       entao na sua tela ele nao sai do lugar. NAO verificado que o servidor recebe essa posicao.
-- false: o corpo realmente fica no alvo durante o fling (posicao sempre replicada, mas a tela pula).
local FLING_RESTORE_POSITION_EACH_FRAME = true

-- Fling so funcionava andando: com o corpo parado nada garante que o servidor receba o burst.
-- Hipotese minha (nao verificada): parado, o root fica "dormindo" e a fisica nao e enviada.
-- KEEP_AWAKE devolve uma velocidade minima e faz um tremor minusculo de posicao quando voce esta parado.
local FLING_KEEP_AWAKE = true
local FLING_AWAKE_SPEED_THRESHOLD = 1   -- studs/s; abaixo disso conta como parado (nao calibrado)
local FLING_WAKE_VELOCITY_Y = 0.1       -- mesmo valor do BodyVelocity "acordar" do seu codigo antigo
local FLING_WAKE_JITTER = 0.02          -- studs, alternando o sinal por frame (palpite meu, nao calibrado)

local FLING_DEBUG = true -- imprime no console o que o fling fez
local flingBursts = 0

local flingConnection = nil
local flingChar = nil
local flingRoot = nil
local flingReturnCFrame = nil

-- Desacopla a camera do vaivem do root durante o fling: a camera segue um anchor
-- invisivel que, a cada Heartbeat, recebe a posicao "de casa" do root (onde ele
-- estava antes de ser levado ao alvo naquele frame). Assim a camera acompanha o
-- corpo andando livremente, sem acompanhar o pulo ate o alvo. O corpo (bracos,
-- pernas, torso) continua soldado ao root por Motor6D, entao ele ainda vai e
-- volta a cada frame; so a camera ignora isso.
local FLING_DECOUPLE_CAMERA = true
local flingCameraAnchor = nil
local flingOriginalCameraSubject = nil
local flingOriginalCameraType = nil

local CleanUpFling

local function StartFling(targetRoot, duration)
    local charRoot = character and character:FindFirstChild("HumanoidRootPart")
    if not charRoot or not hum or hum.Health <= 0 then return end
    if not targetRoot or not targetRoot.Parent then return end

    CleanUpFling()

    FlingTargetRoot = targetRoot
    flingChar = character
    flingRoot = charRoot
    flingReturnCFrame = charRoot.CFrame

    if FLING_DECOUPLE_CAMERA then
        local cam = workspace.CurrentCamera
        if cam then
            flingOriginalCameraSubject = cam.CameraSubject
            flingOriginalCameraType = cam.CameraType

            local anchor = Instance.new("Part")
            anchor.Name = "FlingCameraAnchor"
            anchor.Size = Vector3.new(1, 1, 1)
            anchor.Transparency = 1
            anchor.CanCollide = false
            anchor.Anchored = true
            anchor.CFrame = charRoot.CFrame
            anchor.Parent = workspace
            flingCameraAnchor = anchor

            cam.CameraType = Enum.CameraType.Custom
            cam.CameraSubject = anchor
        end
    end

    local maxTime = duration or FLING_MAX_TIME
    flingBursts = 0
    if FLING_DEBUG then
        print(string.format("[FLING] inicio alvo=%s distancia=%.1f modo_restaura_posicao=%s",
            tostring(targetRoot.Parent and targetRoot.Parent.Name), (targetRoot.Position - charRoot.Position).Magnitude,
            tostring(FLING_RESTORE_POSITION_EACH_FRAME)))
    end
    local startTime = os.clock()
    local burstIndex = 0
    local con
    con = RunService.Heartbeat:Connect(function()
        if flingConnection ~= con then
            con:Disconnect()
            return
        end

        if os.clock() - startTime > maxTime
            or not charRoot.Parent
            or hum.Health <= 0
            or flingChar ~= character then
            CleanUpFling()
            return
        end

        local tRoot = FlingTargetRoot
        if not tRoot or not tRoot.Parent then
            CleanUpFling()
            return
        end
        local tHum = tRoot.Parent:FindFirstChildOfClass("Humanoid")
        if tHum and tHum.Health <= 0 then
            CleanUpFling()
            return
        end

        local homeCFrame = charRoot.CFrame
        if flingCameraAnchor then
            flingCameraAnchor.CFrame = homeCFrame
        end
        local vel    = charRoot.AssemblyLinearVelocity
        local angVel = charRoot.AssemblyAngularVelocity

        burstIndex += 1
        flingBursts += 1
        local sign = burstIndex % 2 == 0 and 1 or -1
        local P = FLING_POWER_MULT

        charRoot.CFrame = tRoot.CFrame
        charRoot.AssemblyLinearVelocity  = Vector3.new(P * sign, P, P * -sign)
        charRoot.AssemblyAngularVelocity = Vector3.new(P * -sign, P * sign, P)

        RunService.RenderStepped:Wait()

        if flingConnection ~= con or not charRoot.Parent then return end
        local standingStill = FLING_KEEP_AWAKE and vel.Magnitude < FLING_AWAKE_SPEED_THRESHOLD
        charRoot.AssemblyLinearVelocity  = standingStill and Vector3.new(0, FLING_WAKE_VELOCITY_Y, 0) or vel
        charRoot.AssemblyAngularVelocity = angVel
        if FLING_RESTORE_POSITION_EACH_FRAME then
            local jitter = standingStill and FLING_WAKE_JITTER * sign or 0
            charRoot.CFrame = homeCFrame * CFrame.new(jitter, 0, 0)
        end
    end)
    flingConnection = con
end

function CleanUpFling()
    if FLING_DEBUG and flingChar ~= nil then
        print("[FLING] fim | bursts enviados:", flingBursts)
    end

    if flingCameraAnchor then
        local cam = workspace.CurrentCamera
        if cam then
            pcall(function()
                cam.CameraSubject = flingOriginalCameraSubject
                if flingOriginalCameraType then
                    cam.CameraType = flingOriginalCameraType
                end
            end)
        end
        flingCameraAnchor:Destroy()
        flingCameraAnchor = nil
        flingOriginalCameraSubject = nil
        flingOriginalCameraType = nil
    end

    FlingTargetRoot = nil

    if flingConnection then
        flingConnection:Disconnect()
        flingConnection = nil
    end

    local root, returnCFrame = flingRoot, flingReturnCFrame
    local sameCharacter = flingChar ~= nil and flingChar == character
    flingChar, flingRoot, flingReturnCFrame = nil, nil, nil

    -- so no modo em que o corpo realmente fica no alvo; no outro modo o jogador continua livre
    if root and returnCFrame and sameCharacter and root.Parent
        and not FLING_RESTORE_POSITION_EACH_FRAME then
        pcall(function()
            root.AssemblyLinearVelocity  = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            root.CFrame = returnCFrame
        end)
    end
end

-- ============================================================
-- SISTEMA DE STAND MODEL
-- ============================================================
local ACCESSORY_TAG = "TheHandAccessory"

-- ============================================================
-- VISUAL DO STAND (assets do catálogo informados pelo usuário)
-- ============================================================
local STAND_CLOTHES = {
    Shirt = 6066472614,
    Pants = 6066441244,
}

-- FallbackPart: parte do rig R15 usada só se o asset não tiver Attachment que case com o corpo
local STAND_ACCESSORIES = {
    { Name = "Cabeça",  Id = 78442790782716,  FallbackPart = "Head" },
    { Name = "Torso",   Id = 139412598027616, FallbackPart = "UpperTorso" },
    { Name = "Ombros",  Id = 98107532080663,  FallbackPart = "UpperTorso" },
}

local standAssetCache = {}

local function fetchStandAsset(id)
    local cached = standAssetCache[id]
    if cached then return cached end
    local ok, objects = pcall(function()
        return game:GetObjects("rbxassetid://" .. id)
    end)
    if not ok or not objects or not objects[1] then
        warn("❌ [TheHand] não consegui carregar o asset " .. tostring(id))
        return nil
    end
    local root = objects[1]
    for _, v in ipairs(root:GetDescendants()) do
        if v:IsA("LuaSourceContainer") then v:Destroy() end
    end
    standAssetCache[id] = root
    return root
end

local function loadStandAsset(id)
    local root = fetchStandAsset(id)
    return root and root:Clone() or nil
end

-- pré-carrega em segundo plano para a primeira ativação não demorar
task.spawn(function()
    for _, spec in ipairs(STAND_ACCESSORIES) do
        pcall(fetchStandAsset, spec.Id)
    end
end)

local function weldStandHandle(model, handle, fallbackPartName)
    handle.CanCollide = false
    handle.Massless = true

    local targetPart, bodyAttachment
    local itemAttachment = handle:FindFirstChildWhichIsA("Attachment")
    if itemAttachment then
        for _, part in ipairs(model:GetChildren()) do
            if part:IsA("BasePart") and part ~= handle then
                local found = part:FindFirstChild(itemAttachment.Name)
                if found and found:IsA("Attachment") then
                    targetPart, bodyAttachment = part, found
                    break
                end
            end
        end
    end
    if not targetPart then
        targetPart = model:FindFirstChild(fallbackPartName)
        if not (targetPart and targetPart:IsA("BasePart")) then
            warn("❌ [TheHand] sem parte para prender " .. handle:GetFullName())
            return false
        end
        warn("⚠️ [TheHand] " .. handle.Parent.Name .. " sem Attachment compatível; preso em " .. fallbackPartName .. " sem ajuste de posição")
    end

    local weld = Instance.new("Weld")
    weld.Name = "StandAssetWeld"
    weld.Part0 = targetPart
    weld.Part1 = handle
    if itemAttachment and bodyAttachment then
        weld.C0 = bodyAttachment.CFrame
        weld.C1 = itemAttachment.CFrame
    end
    weld.Parent = handle
    return true
end

local function attachStandAsset(model, sHum, spec)
    local asset = loadStandAsset(spec.Id)
    if not asset then return end
    print("🎒 [TheHand] " .. spec.Name .. " (" .. spec.Id .. ") = " .. asset.ClassName)

    -- roupa clássica
    if asset:IsA("Shirt") or asset:IsA("Pants") or asset:IsA("ShirtGraphic") then
        for _, old in ipairs(model:GetChildren()) do
            if old.ClassName == asset.ClassName then old:Destroy() end
        end
        asset.Parent = model
        return
    end

    -- acessório padrão
    if asset:IsA("Accessory") then
        local handle = asset:FindFirstChild("Handle")
        local attached = false
        if sHum then
            attached = pcall(function() sHum:AddAccessory(asset) end)
        end
        if not attached then asset.Parent = model end
        if handle and not handle:FindFirstChildWhichIsA("Weld") then
            weldStandHandle(model, handle, spec.FallbackPart)
        end
        return
    end

    -- Part solta, Model ou Tool com Handle
    local handle = asset:IsA("BasePart") and asset or asset:FindFirstChild("Handle", true)
    if handle and handle:IsA("BasePart") then
        asset.Parent = model
        weldStandHandle(model, handle, spec.FallbackPart)
        return
    end

    warn("❌ [TheHand] asset " .. spec.Id .. " é " .. asset.ClassName .. " e não é suportado")
    asset:Destroy()
end

local function applyStandAssets(model)
    local sHum = model:FindFirstChildOfClass("Humanoid")
    for _, spec in ipairs(STAND_ACCESSORIES) do
        local ok, err = pcall(attachStandAsset, model, sHum, spec)
        if not ok then
            warn("❌ [TheHand] falha ao aplicar " .. spec.Name .. ": " .. tostring(err))
        end
    end
end

-- ============================================================
-- 🖊️ BORDA PRETA DO STAND (estilo item de catálogo / desenho)
-- Um único Highlight no modelo inteiro: só o contorno, sem preenchimento.
-- Pega o corpo e todos os acessórios juntos, como um traço só em volta da silhueta.
-- ============================================================
local STAND_OUTLINE = {
    Enabled      = true,
    Color        = Color3.fromRGB(0, 0, 0),          -- preto puro
    Transparency = 0,                                -- 0 = traço sólido; 0.3 = mais suave
    DepthMode    = Enum.HighlightDepthMode.Occluded, -- Occluded: some atrás de paredes | AlwaysOnTop: aparece através de tudo
    SyncWithFade = true,  -- a borda acompanha o fade-in/fade-out do stand (não fica um "fantasma" preto)
    RefPart      = "UpperTorso", -- parte usada como referência de transparência
}

local function addStandOutline(model)
    local cfg = STAND_OUTLINE
    if not cfg.Enabled or not model then return end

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

    if not cfg.SyncWithFade then return end

    -- Acompanha a transparência do corpo do stand a cada frame.
    -- Assim funciona com TODOS os fades do script (ativar, desativar, respawn, Erase)
    -- sem precisar mexer em cada um deles.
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

local function getStandModel(depth)
    depth = depth or 0
    
    -- Proteção contra loop infinito
    if depth > 3 then
        warn("❌ Falha crítica: Não foi possível criar o Stand após 3 tentativas")
        return nil
    end
    
    local success, model = pcall(function()
        -- HumanoidDescription própria (nunca o avatar de ninguém): só Shirt e Pants do stand
        local function build(withClothes)
            local description = Instance.new("HumanoidDescription")
            if withClothes then
                description.Shirt = STAND_CLOTHES.Shirt
                description.Pants = STAND_CLOTHES.Pants
            end
            local standModel = Players:CreateHumanoidModelFromDescription(description, Enum.HumanoidRigType.R15)
            description:Destroy()
            return standModel
        end
        local ok, built = pcall(build, true)
        if ok and built then return built end
        warn("⚠️ [TheHand] Shirt/Pants falharam (" .. tostring(built) .. "); criando rig sem roupa")
        return build(false)
    end)
    
    if not success or not model then
        warn("❌ Falha ao criar Stand (tentativa " .. depth .. "). Tentando de novo...")
        return getStandModel(depth + 1)  -- ✅ Agora tem limite de profundidade
    end
    
    model.Name = "TheHand"
    model.Archivable = true
    
    -- Marca o modelo com tag para identificação
    model:SetAttribute(ACCESSORY_TAG, true)
    
    -- assets entram antes do loop abaixo: ele deixa tudo invisível e o fade-in do stand revela
    applyStandAssets(model)
    
    for _, child in ipairs(model:GetChildren()) do
        if child:GetAttribute(ACCESSORY_TAG) then child:Destroy() end
    end
    for _, obj in ipairs(model:GetDescendants()) do
        if obj:GetAttribute(ACCESSORY_TAG) then obj:Destroy() end
        if obj:IsA("BasePart") then
            obj.CanCollide = false
            obj.CastShadow = false
            if obj.Name ~= "HumanoidRootPart" then
                obj.Transparency = 1
            else
                obj.Transparency = 1
            end
        elseif obj:IsA("Decal") then
            obj.Transparency = 1
        elseif obj:IsA("LuaSourceContainer") then
            obj:Destroy()
        end
    end
    
    local sHum = model:FindFirstChildOfClass("Humanoid")
    if sHum then
        sHum.RigType = Enum.HumanoidRigType.R15
        sHum.PlatformStand = true
        sHum.AutoRotate = false
        sHum.HipHeight = 0
    end

    addStandOutline(model)

    -- ANTI-COLISÃO: o Humanoid do stand religa o CanCollide das peças sozinho (e o stand é teletransportado
    -- na frente do player no SelfErase). Setar uma vez não segura, então reforça a cada Stepped (antes da física).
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
        end
    end)

    return model
end

-- ============================================================
-- 🌌 EFEITO FOV ZOOM (RASGANDO O ESPAÇO-TEMPO) - SEM LINHAS
-- ============================================================
local FOV_ZOOM_CONFIG = {
    ZoomIntensity = 20,         
    ZoomSpeed = 0.04,           
    ReturnSpeed = 0.35,         
}

local function playSpaceTimeSlash(dashDirection)
    if not character or not character:FindFirstChild("HumanoidRootPart") then return end
    
    local camera = workspace.CurrentCamera
    if not camera then return end
    
    local originalFOV = camera.FieldOfView
    
    -- =============================================
    -- EFEITO 1: ZOOM RÁPIDO (FOV diminui e volta)
    -- =============================================
    local zoomConnection
    local zoomStart = tick()
    local targetFOV = originalFOV - FOV_ZOOM_CONFIG.ZoomIntensity
    
    zoomConnection = RunService.RenderStepped:Connect(function()
        local elapsed = tick() - zoomStart
        
        -- Fase 1: Zoom IN rápido
        if elapsed < FOV_ZOOM_CONFIG.ZoomSpeed then
            local progress = elapsed / FOV_ZOOM_CONFIG.ZoomSpeed
            -- Easing Out para dar impacto
            local eased = 1 - (1 - progress) * (1 - progress)
            camera.FieldOfView = originalFOV + (targetFOV - originalFOV) * eased
        
        -- Fase 2: Zoom OUT lento (recuperação)
        elseif elapsed < FOV_ZOOM_CONFIG.ZoomSpeed + FOV_ZOOM_CONFIG.ReturnSpeed then
            local returnElapsed = elapsed - FOV_ZOOM_CONFIG.ZoomSpeed
            local returnProgress = returnElapsed / FOV_ZOOM_CONFIG.ReturnSpeed
            -- Easing InOut suave
            local eased = returnProgress < 0.5 
                and 2 * returnProgress * returnProgress 
                or 1 - (-2 * returnProgress + 2) * (-2 * returnProgress + 2) / 2
            camera.FieldOfView = targetFOV + (originalFOV - targetFOV) * eased
        
        -- Fim do efeito
        else
            camera.FieldOfView = originalFOV
            zoomConnection:Disconnect()
        end
    end)
    
    -- =============================================
    -- EFEITO 2: CHROMA SHIFT (cores azuladas)
    -- =============================================
    local colorCorrection = Instance.new("ColorCorrectionEffect")
    colorCorrection.Name = "SpaceTimeShift"
    colorCorrection.Saturation = 0.3
    colorCorrection.Contrast = 0.4
    colorCorrection.TintColor = Color3.fromRGB(100, 180, 255)
    colorCorrection.Parent = Lighting
    
    task.spawn(function()
        -- Fase 1: Cores ficam azuladas rapidamente
        TweenService:Create(colorCorrection, TweenInfo.new(0.06, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Saturation = -0.6,
            Contrast = 0.7,
        }):Play()
        task.wait(0.1)
        
        -- Fase 2: Retorno suave ao normal
        local fadeBack = TweenService:Create(colorCorrection, 
            TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
            Saturation = 0,
            Contrast = 0,
            TintColor = Color3.fromRGB(255, 255, 255),
        })
        fadeBack:Play()
        fadeBack.Completed:Wait()
        
        colorCorrection:Destroy()
    end)
    
    -- =============================================
    -- EFEITO 3: BLUR (borrão nas bordas)
    -- =============================================
    local blur = Instance.new("BlurEffect")
    blur.Name = "SpaceTimeBlur"
    blur.Size = 0
    blur.Parent = Lighting
    
    task.spawn(function()
        -- Aparece rápido
        TweenService:Create(blur, TweenInfo.new(0.06, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Size = 4,
        }):Play()
        task.wait(0.08)
        
        -- Desaparece lentamente
        TweenService:Create(blur, TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
            Size = 0,
        }):Play()
        task.wait(0.7)
        
        blur:Destroy()
    end)
    
    -- Garante que o FOV volte ao normal
    task.delay(1, function()
        if zoomConnection then
            zoomConnection:Disconnect()
        end
        if camera then
            camera.FieldOfView = originalFOV
        end
    end)
    
    print("🌌 Rasgo espaço-temporal ativado!")
end

-- ============================================================
-- FUNÇÕES UTILITÁRIAS
-- ============================================================
local function playAnim(target, animId, speed, looped, priority)
    if not target or not target.Parent then return end
    local a = Instance.new("Animation")
    a.AnimationId = animId
    local track = target:LoadAnimation(a)
    track.Looped = (looped == true)
    if priority then track.Priority = priority end
    track:Play()
    if speed then track:AdjustSpeed(speed) end
    return track
end

local function getClosestTarget(maxDist)
    local closest, minDist = nil, maxDist
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then return nil end
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Humanoid") and obj ~= hum and (not currentStand or obj.Parent ~= currentStand) then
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

local function lockAbility(abilityName)
    if isAbilityLocked[abilityName] then return false end
    isAbilityLocked[abilityName] = true
    task.delay(COOLDOWNS[abilityName], function()
        isAbilityLocked[abilityName] = false
    end)
    return true
end

local function canUseStrict(abilityName)
    if isAbilityLocked[abilityName] then return false end
    if tick() - lastUsed[abilityName] < COOLDOWNS[abilityName] then return false end
    return true
end

-- ============================================================
-- HUD "THE HAND": hotbar estilo Battlegrounds (mesmo padrão do King Crimson)
-- Slots: 1 Stand | 2 Erase | 3 Dash (Self Erase) | 4 Modo do Erase
-- Tudo fica dentro da tabela HUD para não estourar o limite de 200 locals.
-- ============================================================
local HUD = {
    NAVY   = Color3.fromRGB(8, 12, 30),
    DEEP   = Color3.fromRGB(18, 34, 84),
    BLUE   = Color3.fromRGB(0, 140, 255),
    CYAN   = Color3.fromRGB(90, 225, 255),
    SILVER = Color3.fromRGB(215, 228, 245),
    GOLD   = Color3.fromRGB(255, 208, 70),
    SIZE = 74, GAP = 82,
}

do
    for _, n in ipairs({"TheHandStand"}) do
        local old = player.PlayerGui:FindFirstChild(n)
        if old then old:Destroy() end
    end

    local gui = Instance.new("ScreenGui")
    gui.Name = "TheHandStand"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder = 999
    gui.Parent = player.PlayerGui
    HUD.gui = gui

    local bar = Instance.new("Frame") -- todos os slots escalam juntos com a tela
    bar.Name, bar.BackgroundTransparency = "Hotbar", 1
    bar.Size = UDim2.fromOffset(320, HUD.SIZE)
    bar.AnchorPoint = Vector2.new(0.5, 1)
    bar.Position = UDim2.new(0.5, 0, 1, -98) -- acima da hotbar do Roblox
    bar.Parent = gui
    HUD.bar = bar

    local fit = Instance.new("UIScale", bar)
    local function refit()
        local v = gui.AbsoluteSize
        if v.X > 0 and v.Y > 0 then
            fit.Scale = math.clamp(math.min(v.X / 760, v.Y / 480), 0.65, 1.25)
        end
    end
    gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(refit)
    refit()

    local function label(parent, name, size, pos, text, maxSize, color, z)
        local l = Instance.new("TextLabel")
        l.Name, l.BackgroundTransparency, l.ZIndex = name, 1, z
        l.Size, l.Position = size, pos
        l.Font, l.Text, l.TextColor3 = Enum.Font.Bangers, text, color
        l.TextScaled = true
        l.TextStrokeTransparency, l.TextStrokeColor3 = 0, Color3.new(0, 0, 0)
        Instance.new("UITextSizeConstraint", l).MaxTextSize = maxSize
        l.Parent = parent
        return l
    end
    HUD.label = label

    -- ícone: 1) arquivo local via executor, 2) rbxassetid, 3) thumbnail (igual ao King Crimson)
    local function fetchLocal(id)
        local gca = getcustomasset or getsynasset
        if not (gca and writefile) then return nil end
        local function get(url)
            local ok, body = pcall(function() return game:HttpGet(url) end)
            if ok and type(body) == "string" and #body > 0 then return body end
        end
        local body = get("https://assetdelivery.roblox.com/v1/asset/?id=" .. id)
        if body and body:sub(1, 7) == "<roblox" then -- Decal: pega a imagem de dentro
            local inner = body:match("[?&]id=(%d+)") or body:match("rbxassetid://(%d+)")
            body = inner and get("https://assetdelivery.roblox.com/v1/asset/?id=" .. inner)
        end
        if not body then return nil end
        local isPng = body:sub(2, 4) == "PNG"
        local isJpg = body:byte(1) == 255 and body:byte(2) == 216
        if not (isPng or isJpg) then return nil end
        local name = "thehand_icon_" .. id .. (isPng and ".png" or ".jpg")
        writefile(name, body)
        return gca(name)
    end

    local function setIcon(image, id)
        task.spawn(function()
            local ok, custom = pcall(fetchLocal, id)
            if ok and custom then image.Image = custom return end
            image.Image = "rbxassetid://" .. id
            local t0 = os.clock()
            while not image.IsLoaded and os.clock() - t0 < 4 do task.wait(0.1) end
            if not image.IsLoaded then
                image.Image = "rbxthumb://type=Asset&id=" .. id .. "&w=420&h=420"
            end
        end)
    end

    -- cria um slot. O texto nativo fica invisível e o "Lbl" espelha btn.Text
    function HUD.slot(name, index, text, color, iconId)
        local btn = Instance.new("TextButton")
        btn.Name = name
        btn.Size = UDim2.fromOffset(HUD.SIZE, HUD.SIZE)
        btn.AnchorPoint = Vector2.new(0.5, 0.5)
        btn.Position = UDim2.new(0.5, (index - 2.5) * HUD.GAP, 0.5, 0)
        btn.BackgroundColor3 = Color3.new(1, 1, 1) -- o gradiente dá a cor
        btn.AutoButtonColor = false
        btn.Text, btn.TextTransparency = text, 1
        btn.Parent = bar
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

        local grad = Instance.new("UIGradient", btn)
        grad.Color = ColorSequence.new(HUD.DEEP, HUD.NAVY)
        grad.Rotation = 90

        local stroke = Instance.new("UIStroke", btn)
        stroke.Name, stroke.Color, stroke.Thickness = "MainStroke", color, 3
        stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        local shine = Instance.new("UIGradient", stroke) -- borda metálica
        shine.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
            ColorSequenceKeypoint.new(0.45, Color3.fromRGB(150, 165, 190)),
            ColorSequenceKeypoint.new(1, Color3.new(1, 1, 1)),
        })
        shine.Rotation = 45

        -- moldura de brilho (um segundo UIStroke no mesmo botão não é confiável)
        local halo = Instance.new("Frame")
        halo.Name, halo.BackgroundTransparency = "Halo", 1
        halo.AnchorPoint, halo.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
        halo.Size = UDim2.new(1, 8, 1, 8)
        halo.Parent = btn
        Instance.new("UICorner", halo).CornerRadius = UDim.new(0, 10)
        local glow = Instance.new("UIStroke", halo)
        glow.Name, glow.Color, glow.Thickness, glow.Transparency = "GlowStroke", color, 2, 0.6

        if iconId then
            local icon = Instance.new("ImageLabel")
            icon.Name, icon.BackgroundTransparency, icon.BorderSizePixel = "Icon", 1, 0
            icon.Size, icon.ScaleType, icon.ZIndex = UDim2.fromScale(1, 1), Enum.ScaleType.Crop, 2
            icon.Parent = btn
            Instance.new("UICorner", icon).CornerRadius = UDim.new(0, 6)
            setIcon(icon, iconId)
        end

        local lbl = label(btn, "Lbl", UDim2.fromScale(0.92, 0.3), UDim2.fromScale(0.04, 0.68), text, 17, Color3.new(1, 1, 1), 3)
        btn:GetPropertyChangedSignal("Text"):Connect(function() lbl.Text = btn.Text end)
        label(btn, "Num", UDim2.fromOffset(16, 18), UDim2.fromOffset(4, 1), tostring(index), 17, HUD.GOLD, 6)

        local pop = Instance.new("UIScale")
        pop.Name, pop.Parent = "Pop", btn
        btn.MouseEnter:Connect(function()
            TweenService:Create(glow, TweenInfo.new(0.15), {Transparency = 0.15, Thickness = 4}):Play()
        end)
        btn.MouseLeave:Connect(function()
            TweenService:Create(glow, TweenInfo.new(0.25), {Transparency = 0.6, Thickness = 2}):Play()
        end)

        return btn, stroke, glow
    end

    -- "corte de espaço": uma faixa branca varre o slot quando ele é usado
    function HUD.swipe(button)
        local f = Instance.new("Frame")
        f.Name, f.BorderSizePixel, f.ZIndex = "Swipe", 0, 7
        f.BackgroundColor3, f.Size = Color3.new(1, 1, 1), UDim2.fromScale(1, 1)
        f.Parent = button
        Instance.new("UICorner", f).CornerRadius = UDim.new(0, 6)
        local g = Instance.new("UIGradient", f)
        g.Rotation, g.Offset = 20, Vector2.new(-1, 0)
        g.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.4, 1),
            NumberSequenceKeypoint.new(0.5, 0),
            NumberSequenceKeypoint.new(0.6, 1),
            NumberSequenceKeypoint.new(1, 1),
        })
        TweenService:Create(g, TweenInfo.new(0.28, Enum.EasingStyle.Quad), {Offset = Vector2.new(1, 0)}):Play()
        task.delay(0.3, function() f:Destroy() end)
    end

    -- placa com o nome do Stand, acima da hotbar
    local plate = Instance.new("Frame")
    plate.Name = "Plate"
    plate.AnchorPoint, plate.Position = Vector2.new(0.5, 1), UDim2.new(0.5, 0, 0, -10)
    plate.Size = UDim2.fromOffset(170, 24)
    plate.BackgroundColor3, plate.BorderSizePixel = Color3.new(1, 1, 1), 0
    plate.Parent = bar
    local pg = Instance.new("UIGradient", plate)
    pg.Color = ColorSequence.new(HUD.NAVY, HUD.DEEP)
    pg.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.25, 0.1),
        NumberSequenceKeypoint.new(0.75, 0.1),
        NumberSequenceKeypoint.new(1, 1),
    })
    local title = label(plate, "Title", UDim2.fromScale(1, 1), UDim2.new(), "THE HAND", 22, HUD.SILVER, 2)
    local tg = Instance.new("UIGradient", title)
    tg.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, HUD.CYAN),
        ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)),
        ColorSequenceKeypoint.new(1, HUD.CYAN),
    })
    label(plate, "Kanji", UDim2.fromOffset(22, 22), UDim2.fromOffset(2, 1), "億", 18, HUD.GOLD, 2)
    label(plate, "Yen", UDim2.fromOffset(22, 22), UDim2.new(1, -24, 0, 1), "¥$", 16, HUD.GOLD, 2)

    local line = Instance.new("Frame")
    line.AnchorPoint, line.Position = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 1, 0)
    line.Size, line.BorderSizePixel, line.BackgroundColor3 = UDim2.fromOffset(150, 2), 0, HUD.BLUE
    line.Parent = plate

    -- ゴ ゴ ゴ tremendo ao lado da placa enquanto o Stand está ativo
    local menace = {}
    for i, x in ipairs({-152, -124, -97, 97, 124, 152}) do
        local m = label(bar, "Go", UDim2.fromOffset(26, 26), UDim2.new(0.5, x, 0, -24), "ゴ", 22, HUD.CYAN, 2)
        m.AnchorPoint, m.Visible = Vector2.new(0.5, 0.5), false
        menace[i] = m
    end

    function HUD.setStand(on)
        for _, m in ipairs(menace) do m.Visible = on end
        TweenService:Create(line, TweenInfo.new(0.35, Enum.EasingStyle.Back), {
            Size = UDim2.fromOffset(on and 190 or 150, on and 3 or 2),
            BackgroundColor3 = on and HUD.GOLD or HUD.BLUE,
        }):Play()
    end

    local conn
    conn = RunService.RenderStepped:Connect(function()
        if not gui.Parent then conn:Disconnect() return end
        local t = os.clock()
        tg.Offset = Vector2.new(math.sin(t * 1.4) * 0.5, 0)
        if menace[1].Visible then
            for i, m in ipairs(menace) do
                m.Position = UDim2.new(0.5, m.Position.X.Offset, 0, -24 + math.sin(t * 5 + i * 1.3) * 4)
                m.Rotation = math.sin(t * 9 + i) * 8
                m.TextTransparency = 0.15 + 0.25 * math.abs(math.sin(t * 2 + i))
            end
        end
    end)
end

local activateBtn, actStroke, actGlow = HUD.slot("ActivateBtn", 1, "Show", HUD.BLUE, 90779096925802)
local eraseBtn, eraseStroke, eraseGlow = HUD.slot("EraseBtn", 2, "Erase", HUD.BLUE, 118242534572091)
local selfEraseBtn, seStroke, seGlow = HUD.slot("SelfEraseBtn", 3, "Dash", HUD.CYAN, 100962685865638)
eraseBtn.Visible = false

-- slot 4: mostra o modo atual do Erase (tocar troca; segurar o Erase também troca)
do
    local btn, stroke, glow = HUD.slot("ModeBtn", 4, "ALVO", HUD.BLUE, nil)
    btn.Visible = false
    local glyph = HUD.label(btn, "Glyph", UDim2.fromScale(0.8, 0.5), UDim2.fromScale(0.1, 0.15), "◎", 36, HUD.BLUE, 2)
    HUD.modeBtn = btn

    function HUD.onVariant(v)
        btn.Text = v.label
        glyph.Text = v.label == "PUXAR" and "»«" or "◎"
        glyph.TextColor3, stroke.Color, glow.Color = v.color, v.color, v.color
        HUD.swipe(btn)
    end
end

-- ============================================================
-- SISTEMA DE COOLDOWN VISUAL (véu descendo + contagem, como no King Crimson)
-- ============================================================

local cooldownBars = {}

local function showCooldownOnButton(button, abilityName)
    local old = cooldownBars[abilityName]
    if old and old.Parent then old:Destroy() end

    local duration = COOLDOWNS[abilityName]

    local veil = Instance.new("Frame")
    veil.Name = abilityName .. "_Cooldown"
    veil.BackgroundTransparency, veil.Size, veil.ZIndex = 1, UDim2.fromScale(1, 1), 5
    veil.Parent = button
    cooldownBars[abilityName] = veil

    local shade = Instance.new("Frame")
    shade.BorderSizePixel = 0
    shade.BackgroundColor3, shade.BackgroundTransparency = Color3.fromRGB(150, 215, 255), 0.55
    shade.AnchorPoint, shade.Position, shade.Size = Vector2.new(0, 1), UDim2.fromScale(0, 1), UDim2.fromScale(1, 1)
    shade.Parent = veil
    Instance.new("UICorner", shade).CornerRadius = UDim.new(0, 6)
    TweenService:Create(shade, TweenInfo.new(duration, Enum.EasingStyle.Linear), {Size = UDim2.fromScale(1, 0)}):Play()

    local count = Instance.new("TextLabel")
    count.BackgroundTransparency, count.ZIndex = 1, 2
    count.Size, count.Position = UDim2.fromScale(1, 0.55), UDim2.fromScale(0, 0.14)
    count.Font, count.TextSize, count.TextColor3 = Enum.Font.Bangers, 28, Color3.new(1, 1, 1)
    count.TextStrokeTransparency = 0
    count.Text = string.format("%.1f", duration)
    count.Parent = veil

    local endTime = tick() + duration
    local conn
    conn = RunService.RenderStepped:Connect(function()
        if not veil.Parent then conn:Disconnect() return end
        local remaining = endTime - tick()
        if remaining <= 0 then
            conn:Disconnect()
            veil:Destroy()
            if button.Visible then HUD.swipe(button) end -- pronto!
            return
        end
        count.Text = string.format("%.1f", remaining)
    end)
end

-- ============================================================
-- FUNÇÕES DE ANIMAÇÃO DOS BOTÕES (aparecer / sumir)
-- ============================================================

local function animateButtonOut(button, delay)
    task.wait(delay or 0)
    local pop = button:FindFirstChild("Pop")
    if not pop or not isStandActive then return end
    pop.Scale = 0
    button.Visible = true
    TweenService:Create(pop, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
end

local function animateButtonIn(button)
    local pop = button:FindFirstChild("Pop")
    if not pop then return end
    local shrink = TweenService:Create(pop, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Scale = 0})
    shrink.Completed:Connect(function(state)
        if state == Enum.PlaybackState.Completed and not isStandActive then button.Visible = false end
    end)
    shrink:Play()
end

-- ============================================================
-- HABILIDADE DO THE HAND - ERASE (COM FLING)
-- ============================================================

-- ============================================================
-- ANIMAÇÃO PROCEDURAL "THE HAND" (sistema de Motor6D da Moto)
-- Substitui a animação de ERASE (rbxassetid://139217391004393) do Stand
-- Anima: cabeça, tronco, braços, antebraços, mãos, pernas, joelhos e pés
-- Ângulos em graus, no eixo da peça-pai (X+ = braço/perna para frente,
-- tronco/cabeça X- = inclina para frente, Y+ = gira para a esquerda).
-- ============================================================
local HAND_POSE = {
    EraseDuration = 0.9,  -- duração da fase do golpe (a partir da chegada ao alvo)
    TotalDuration = 1.65, -- timeline completa: dash + golpe + retorno (segundos)
    FadeIn        = 0.04, -- tempo para entrar na pose
    FadeOut       = 0.12, -- tempo para sair da pose
    Intensity     = 1.0,  -- multiplicador geral dos ângulos
    KillTracks    = true, -- para tracks de animação do Stand enquanto a pose roda (evita briga com o Animator)
    Debug         = false, -- true = mostra o painel de diagnóstico na tela durante o Erase (útil se a pose falhar em algum jogo)
}

local V3d = Vector3.new

-- Timeline CONTÍNUA em segundos (dash -> chegada -> preparação -> golpe -> follow-through -> retorno).
-- O stand nunca fica sem animação: a pose roda do 1º ao último instante do Erase.
-- Interpolação por spline (Hermite/Catmull-Rom): sem "paradas" robóticas entre keyframes.
-- Chave ausente = 0. hold=true zera a velocidade no keyframe (pausa de antecipação).
local HAND_ERASE_FRAMES = {
    -- 0) DASH: corpo inclinado pra frente, braços jogados pra trás, pernas arrastando
    { t = 0.00, crouch = 0.10,
      waist = V3d(-20, 0, 0),  neck = V3d(14, 0, 0),
      rsh = V3d(-55, 0, 14),   rel = V3d(15, 0, 0),   rwr = V3d(-10, 0, 0),
      lsh = V3d(-60, 0, -14),  lel = V3d(18, 0, 0),   lwr = V3d(-10, 0, 0),
      rh = V3d(-40, 0, 6),     rk = V3d(-45, 0, 0),
      lh = V3d(25, 0, -6),     lk = V3d(-20, 0, 0) },

    { t = 0.28, crouch = 0.14,
      waist = V3d(-26, -6, 0), neck = V3d(18, 4, 0),
      rsh = V3d(-65, 0, 18),   rel = V3d(20, 0, 0),   rwr = V3d(-15, 0, 0),
      lsh = V3d(-70, 0, -18),  lel = V3d(20, 0, 0),   lwr = V3d(-10, 0, 0),
      rh = V3d(-30, 0, 6),     rk = V3d(-35, 0, 0),
      lh = V3d(35, 0, -6),     lk = V3d(-30, 0, 0) },

    -- 1) FREADA: chega no alvo, tronco joga pra trás, braços sobem (freio)
    { t = 0.42, crouch = 0.28,
      waist = V3d(10, -14, 0), neck = V3d(-8, 10, 0),
      rsh = V3d(35, 0, 25),    rel = V3d(25, 0, 0),   rwr = V3d(-10, 0, 0),
      lsh = V3d(25, 0, -25),   lel = V3d(30, 0, 0),   lwr = V3d(0, 0, 0),
      rh = V3d(-12, 0, 8),     rk = V3d(-30, 0, 0),
      lh = V3d(42, 0, -8),     lk = V3d(-48, 0, 0) },

    -- 2) PREPARAÇÃO: braço direito abre pra trás/lado, tronco gira pra direita (antecipação)
    { t = 0.64, hold = true, crouch = 0.24,
      waist = V3d(12, -52, 0), neck = V3d(-8, 44, 0),
      rsh = V3d(-35, 0, 100),  rel = V3d(35, 0, 0),   rwr = V3d(-25, 0, 0),
      lsh = V3d(25, 0, -35),   lel = V3d(45, 0, 0),
      rh = V3d(-22, 0, 10),    rk = V3d(-35, 0, 0),
      lh = V3d(32, 0, -8),     lk = V3d(-28, 0, 0) },

    -- 3) GOLPE: varre da direita pra esquerda, mão em garra, corpo inteiro chicoteia
    { t = 0.78, crouch = 0.50,
      waist = V3d(-28, 54, 0), neck = V3d(10, -44, 0),
      rsh = V3d(100, 0, -48),  rel = V3d(4, 0, 0),    rwr = V3d(-38, 0, 0),
      lsh = V3d(-34, 0, -55),  lel = V3d(30, 0, 0),   lwr = V3d(10, 0, 0),
      rh = V3d(-34, 0, 10),    rk = V3d(-12, 0, 0),
      lh = V3d(44, 0, -8),     lk = V3d(-54, 0, 0) },

    -- 4) FOLLOW-THROUGH: passa do ponto (overshoot) e assenta
    { t = 0.94, crouch = 0.44,
      waist = V3d(-33, 68, 0), neck = V3d(13, -54, 0),
      rsh = V3d(84, 0, -78),   rel = V3d(5, 0, 0),    rwr = V3d(-48, 0, 0),
      lsh = V3d(-38, 0, -58),  lel = V3d(30, 0, 0),   lwr = V3d(10, 0, 0),
      rh = V3d(-30, 0, 10),    rk = V3d(-15, 0, 0),
      lh = V3d(42, 0, -8),     lk = V3d(-50, 0, 0) },

    { t = 1.18, crouch = 0.40,
      waist = V3d(-30, 62, 0), neck = V3d(12, -50, 0),
      rsh = V3d(78, 0, -72),   rel = V3d(5, 0, 0),    rwr = V3d(-45, 0, 0),
      lsh = V3d(-35, 0, -55),  lel = V3d(30, 0, 0),   lwr = V3d(10, 0, 0),
      rh = V3d(-30, 0, 10),    rk = V3d(-15, 0, 0),
      lh = V3d(40, 0, -8),     lk = V3d(-50, 0, 0) },

    -- 5) RETORNO: gira o corpo de volta enquanto o stand voa pra trás do player
    { t = 1.42, crouch = 0.12,
      waist = V3d(6, 14, 0),   neck = V3d(-4, -8, 0),
      rsh = V3d(20, 0, 28),    rel = V3d(18, 0, 0),   rwr = V3d(-8, 0, 0),
      lsh = V3d(14, 0, -28),   lel = V3d(18, 0, 0),
      rh = V3d(-14, 0, 6),     rk = V3d(-18, 0, 0),
      lh = V3d(14, 0, -6),     lk = V3d(-12, 0, 0) },

    { t = 1.65, hold = true, crouch = 0.0 },
}

-- ============================================================
-- VARIAÇÕES DE CORTE: mesmo dash/freada/retorno, só mudam preparação -> golpe -> follow-through.
-- Os tempos (0.64 / 0.78 / 0.94 / 1.18) são os mesmos, então o hit (HAND_HIT_T) continua sincronizado.
-- ============================================================
local function hpBuildVariant(mid)
    local f = {}
    for i = 1, 3 do f[#f + 1] = HAND_ERASE_FRAMES[i] end   -- dash + freada
    for _, m in ipairs(mid) do f[#f + 1] = m end            -- preparação, golpe, follow-through
    for i = 8, 9 do f[#f + 1] = HAND_ERASE_FRAMES[i] end   -- retorno
    return f
end

local HAND_ERASE_VARIANTS = {
    -- 1) HORIZONTAL (original): direita -> esquerda
    HAND_ERASE_FRAMES,

    -- 2) VERTICAL: braço sobe por cima da cabeça e desce em machadada
    hpBuildVariant({
        { t = 0.64, hold = true, crouch = 0.08,
          waist = V3d(16, 0, 0),   neck = V3d(-12, 0, 0),
          rsh = V3d(165, 0, 12),   rel = V3d(25, 0, 0),   rwr = V3d(-20, 0, 0),
          lsh = V3d(40, 0, -30),   lel = V3d(40, 0, 0),
          rh = V3d(-18, 0, 8),     rk = V3d(-28, 0, 0),
          lh = V3d(30, 0, -8),     lk = V3d(-25, 0, 0) },
        { t = 0.78, crouch = 0.55,
          waist = V3d(-38, 0, 0),  neck = V3d(16, 0, 0),
          rsh = V3d(28, 0, -4),    rel = V3d(6, 0, 0),    rwr = V3d(-42, 0, 0),
          lsh = V3d(-40, 0, -42),  lel = V3d(30, 0, 0),
          rh = V3d(-36, 0, 10),    rk = V3d(-12, 0, 0),
          lh = V3d(46, 0, -8),     lk = V3d(-56, 0, 0) },
        { t = 0.94, crouch = 0.50,
          waist = V3d(-44, 0, 0),  neck = V3d(20, 0, 0),
          rsh = V3d(12, 0, -6),    rel = V3d(5, 0, 0),    rwr = V3d(-48, 0, 0),
          lsh = V3d(-44, 0, -46),  lel = V3d(30, 0, 0),
          rh = V3d(-34, 0, 10),    rk = V3d(-14, 0, 0),
          lh = V3d(44, 0, -8),     lk = V3d(-54, 0, 0) },
        { t = 1.18, crouch = 0.46,
          waist = V3d(-40, 0, 0),  neck = V3d(16, 0, 0),
          rsh = V3d(10, 0, -6),    rel = V3d(5, 0, 0),    rwr = V3d(-45, 0, 0),
          lsh = V3d(-40, 0, -45),  lel = V3d(30, 0, 0),
          rh = V3d(-32, 0, 10),    rk = V3d(-15, 0, 0),
          lh = V3d(42, 0, -8),     lk = V3d(-52, 0, 0) },
    }),

    -- 3) DIAGONAL: de cima-direita para baixo-esquerda, corpo girando junto
    hpBuildVariant({
        { t = 0.64, hold = true, crouch = 0.15,
          waist = V3d(10, -46, -8), neck = V3d(-10, 40, 0),
          rsh = V3d(-15, 0, 135),   rel = V3d(30, 0, 0),   rwr = V3d(-25, 0, 0),
          lsh = V3d(25, 0, -35),    lel = V3d(45, 0, 0),
          rh = V3d(-22, 0, 10),     rk = V3d(-32, 0, 0),
          lh = V3d(32, 0, -8),      lk = V3d(-28, 0, 0) },
        { t = 0.78, crouch = 0.52,
          waist = V3d(-36, 52, 6),  neck = V3d(12, -42, 0),
          rsh = V3d(75, 0, -58),    rel = V3d(4, 0, 0),    rwr = V3d(-40, 0, 0),
          lsh = V3d(-34, 0, -55),   lel = V3d(30, 0, 0),
          rh = V3d(-34, 0, 10),     rk = V3d(-12, 0, 0),
          lh = V3d(44, 0, -8),      lk = V3d(-54, 0, 0) },
        { t = 0.94, crouch = 0.46,
          waist = V3d(-42, 66, 8),  neck = V3d(14, -52, 0),
          rsh = V3d(58, 0, -86),    rel = V3d(5, 0, 0),    rwr = V3d(-48, 0, 0),
          lsh = V3d(-38, 0, -58),   lel = V3d(30, 0, 0),
          rh = V3d(-30, 0, 10),     rk = V3d(-15, 0, 0),
          lh = V3d(42, 0, -8),      lk = V3d(-50, 0, 0) },
        { t = 1.18, crouch = 0.42,
          waist = V3d(-38, 60, 6),  neck = V3d(12, -48, 0),
          rsh = V3d(55, 0, -82),    rel = V3d(5, 0, 0),    rwr = V3d(-45, 0, 0),
          lsh = V3d(-35, 0, -55),   lel = V3d(30, 0, 0),
          rh = V3d(-30, 0, 10),     rk = V3d(-15, 0, 0),
          lh = V3d(40, 0, -8),      lk = V3d(-50, 0, 0) },
    }),

    -- 4) BACKHAND: braço cruza o peito e abre de costas pra direita (antecipação curta)
    hpBuildVariant({
        { t = 0.64, hold = true, crouch = 0.22,
          waist = V3d(-6, 42, 0),   neck = V3d(0, -30, 0),
          rsh = V3d(55, 0, -85),    rel = V3d(65, 0, 0),   rwr = V3d(10, 0, 0),
          lsh = V3d(15, 0, -30),    lel = V3d(40, 0, 0),
          rh = V3d(-18, 0, 8),      rk = V3d(-30, 0, 0),
          lh = V3d(34, 0, -8),      lk = V3d(-28, 0, 0) },
        { t = 0.78, crouch = 0.48,
          waist = V3d(-12, -58, 0), neck = V3d(8, 46, 0),
          rsh = V3d(15, 0, 95),     rel = V3d(4, 0, 0),    rwr = V3d(35, 0, 0),
          lsh = V3d(-30, 0, -50),   lel = V3d(30, 0, 0),
          rh = V3d(-34, 0, 10),     rk = V3d(-12, 0, 0),
          lh = V3d(44, 0, -8),      lk = V3d(-52, 0, 0) },
        { t = 0.94, crouch = 0.44,
          waist = V3d(-14, -72, 0), neck = V3d(10, 56, 0),
          rsh = V3d(8, 0, 112),     rel = V3d(5, 0, 0),    rwr = V3d(42, 0, 0),
          lsh = V3d(-34, 0, -54),   lel = V3d(30, 0, 0),
          rh = V3d(-32, 0, 10),     rk = V3d(-14, 0, 0),
          lh = V3d(42, 0, -8),      lk = V3d(-50, 0, 0) },
        { t = 1.18, crouch = 0.40,
          waist = V3d(-12, -66, 0), neck = V3d(8, 50, 0),
          rsh = V3d(8, 0, 105),     rel = V3d(5, 0, 0),    rwr = V3d(38, 0, 0),
          lsh = V3d(-32, 0, -52),   lel = V3d(30, 0, 0),
          rh = V3d(-30, 0, 10),     rk = V3d(-15, 0, 0),
          lh = V3d(40, 0, -8),      lk = V3d(-50, 0, 0) },
    }),
}
-- Sorteia entre o corte HORIZONTAL (1) e o VERTICAL (2) a cada Erase
local function pickEraseVariant()
    return HAND_ERASE_VARIANTS[math.random(1, 2)]
end

local HAND_KEYS = { "waist", "neck", "rsh", "rel", "rwr", "lsh", "lel", "lwr", "rh", "rk", "ra", "lh", "lk", "la" }

local function hpSmooth(a) return a * a * (3 - 2 * a) end

local ZERO3 = V3d()

-- Tangente de Catmull-Rom (não uniforme) de um valor no keyframe i
local function hpTangent(frames, i, key)
    local f = frames[i]
    if f.hold or i == 1 or i == #frames then return nil end
    local p, n = frames[i - 1], frames[i + 1]
    local dt = n.t - p.t
    if key == "crouch" then
        return ((n.crouch or 0) - (p.crouch or 0)) / dt
    end
    return ((n[key] or ZERO3) - (p[key] or ZERO3)) / dt
end

local function hpEval(frames, t)
    local last = frames[#frames]
    local pose = { crouch = 0 }
    if t >= last.t then
        pose.crouch = last.crouch or 0
        for _, k in ipairs(HAND_KEYS) do pose[k] = last[k] or ZERO3 end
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
    local h00, h10, h01, h11 = 2*s3 - 3*s2 + 1, s3 - 2*s2 + s, -2*s3 + 3*s2, s3 - s2

    local m0 = hpTangent(frames, ia, "crouch") or 0
    local m1 = hpTangent(frames, ia + 1, "crouch") or 0
    pose.crouch = h00 * (a.crouch or 0) + h10 * dt * m0 + h01 * (b.crouch or 0) + h11 * dt * m1

    for _, k in ipairs(HAND_KEYS) do
        local t0 = hpTangent(frames, ia, k) or ZERO3
        local t1 = hpTangent(frames, ia + 1, k) or ZERO3
        pose[k] = (a[k] or ZERO3) * h00 + t0 * (h10 * dt) + (b[k] or ZERO3) * h01 + t1 * (h11 * dt)
    end

    return pose
end

-- Rigs novos (AnimationConstraint) não têm Part0/Part1/C0: usam Attachment0/Attachment1.
-- Attachment0.CFrame faz o papel do C0 e Attachment1.CFrame o do C1.
local function hpParts(m)
    if m:IsA("AnimationConstraint") then
        local a0, a1 = m.Attachment0, m.Attachment1
        return a0 and a0.Parent, a1 and a1.Parent
    end
    return m.Part0, m.Part1
end

local function hpValid(m)
    if not m.Parent then return false end
    local p0, p1 = hpParts(m)
    return p0 ~= nil and p1 ~= nil
end

local function hpGetC0(m)
    if m:IsA("AnimationConstraint") then
        local a = m.Attachment0
        return a and a.CFrame or CFrame.new()
    end
    return m.C0
end

local function hpSetC0(m, cf)
    if m:IsA("AnimationConstraint") then
        local a = m.Attachment0
        if a then a.CFrame = cf end
    else
        m.C0 = cf
    end
end

-- IsKinematic original das AnimationConstraint (para restaurar no fim)
local HAND_KIN = setmetatable({}, { __mode = "k" })

local function hpJoints(ch)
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
            local p0, p1 = hpParts(d)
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
    -- AnimationConstraint: força modo cinemático (move a peça direto, sem depender de física/força)
    for _, m in pairs(J) do
        if m:IsA("AnimationConstraint") and HAND_KIN[m] == nil then
            pcall(function()
                HAND_KIN[m] = m.IsKinematic
                m.IsKinematic = true
            end)
        end
    end
    return J
end

local HandPose = { J = nil, char = nil, t0 = 0, w = 0, fading = false, fadeTime = 0.3, bound = false, frames = nil, speed = 1, fadeIn = 0.05, lastClock = 0, lastScan = 0, conns = nil }
local HAND_BIND = "TheHandEraseAnim"

-- ============================================================
-- v2 ROBUSTA (funciona em jogos "complexos", não só nos básicos)
-- Antes: a pose escrevia Motor6D.Transform uma vez por frame (RenderStepped).
--   Em muitos jogos o Animator ou scripts do próprio jogo reescrevem o Transform
--   depois de nós, e a pose some/pisca.
-- Agora:
--   1) a pose é aplicada no C0 do Motor6D (o Animator e os scripts do jogo NÃO mexem em C0);
--   2) é reaplicada em 3 pontos do frame (RenderStep final + Stepped + Heartbeat);
--   3) enquanto a pose roda, qualquer track de animação tocando no Stand é parada;
--   4) se o jogo trocar/remover Motor6D, as juntas são re-escaneadas sozinhas.
-- ============================================================

-- C0 original de cada Motor6D (tabela fraca): guardado UMA vez e nunca sobrescrito
local HAND_BASE_C0 = setmetatable({}, { __mode = "k" })
local HAND_LAST_C0 = setmetatable({}, { __mode = "k" })
local HAND_DIAG = { overwritten = 0, steps = 0, text = "" }

local function hpShowDiag(text)
    if not HAND_POSE.Debug then return end
    pcall(function()
        local pg = player:FindFirstChildOfClass("PlayerGui")
        if not pg then return end
        local g = pg:FindFirstChild("TheHandPoseDiag")
        if not g then
            g = Instance.new("ScreenGui")
            g.Name = "TheHandPoseDiag"
            g.ResetOnSpawn = false
            g.IgnoreGuiInset = true
            g.DisplayOrder = 9999
            local l = Instance.new("TextLabel")
            l.Name = "L"
            l.Size = UDim2.new(0, 330, 0, 150)
            l.Position = UDim2.new(0, 6, 0, 40)
            l.BackgroundColor3 = Color3.new(0, 0, 0)
            l.BackgroundTransparency = 0.35
            l.TextColor3 = Color3.new(1, 1, 1)
            l.TextXAlignment = Enum.TextXAlignment.Left
            l.TextYAlignment = Enum.TextYAlignment.Top
            l.Font = Enum.Font.Code
            l.TextSize = 13
            l.Parent = g
            g.Parent = pg
        end
        g.L.Text = text
    end)
end

local function hpApply(m, rotDeg, offset, w)
    local base = HAND_BASE_C0[m]
    if not base then
        base = hpGetC0(m)
        HAND_BASE_C0[m] = base
    end
    local c0 = base - base.Position
    local A = CFrame.Angles(math.rad(rotDeg.X), math.rad(rotDeg.Y), math.rad(rotDeg.Z))
    if offset then A = CFrame.new(offset) * A end
    local T = c0:Inverse() * A * c0
    hpSetC0(m, base * CFrame.new():Lerp(T, w))
    HAND_LAST_C0[m] = hpGetC0(m)
end

local function hpDisconnect()
    if HandPose.conns then
        for _, c in ipairs(HandPose.conns) do
            pcall(function() c:Disconnect() end)
        end
        HandPose.conns = nil
    end
end

function HandPose.reset()
    if HandPose.J then
        for _, m in pairs(HandPose.J) do
            if m.Parent then
                local base = HAND_BASE_C0[m]
                if base then hpSetC0(m, base) end
                if m:IsA("Motor6D") or m:IsA("AnimationConstraint") then m.Transform = CFrame.new() end
                if m:IsA("AnimationConstraint") and HAND_KIN[m] ~= nil then
                    local k = HAND_KIN[m]
                    HAND_KIN[m] = nil
                    pcall(function() m.IsKinematic = k end)
                end
            end
        end
    end
    HandPose.J, HandPose.char = nil, nil
end

function HandPose.stopNow()
    if HandPose.bound then
        pcall(function() RunService:UnbindFromRenderStep(HAND_BIND) end)
        HandPose.bound = false
    end
    hpDisconnect()
    HandPose.reset()
    HandPose.fading = false
    HandPose.w = 0
end

function HandPose.stop(fade)
    if not HandPose.bound then return end
    HandPose.fading = true
    HandPose.fadeTime = math.max(fade or HAND_POSE.FadeOut, 0.01)
end

-- Um passo da pose. Pode rodar até 3x por frame (tempo/peso são baseados em os.clock, então é seguro).
local function hpStep(isMain)
    if not HandPose.bound then return end

    local char = HandPose.char
    if not char or not char.Parent then
        HandPose.stopNow()
        return
    end

    local now = os.clock()
    local dt = math.clamp(now - HandPose.lastClock, 0, 0.1)
    HandPose.lastClock = now

    local rate = HandPose.fading and (1 / HandPose.fadeTime) or (1 / math.max(HAND_POSE.FadeIn, 0.01))
    local goal = HandPose.fading and 0 or 1
    HandPose.w = HandPose.w + math.clamp(goal - HandPose.w, -rate * dt, rate * dt)
    if HandPose.fading and HandPose.w <= 0.001 then
        HandPose.stopNow()
        return
    end

    -- Animator do Stand brigando com a pose: para qualquer track enquanto o golpe roda
    if isMain and HAND_POSE.KillTracks and not HandPose.fading then
        local sh = char:FindFirstChildOfClass("Humanoid")
        local an = sh and sh:FindFirstChildOfClass("Animator")
        if an then
            for _, tr in ipairs(an:GetPlayingAnimationTracks()) do
                pcall(function() tr:Stop(0) end)
            end
        end
    end

    -- O jogo trocou/removeu algum Motor6D? Re-escaneia (no máx. 1x a cada 0.2s)
    local J = HandPose.J
    local broken = false
    for _, m in pairs(J) do
        if not hpValid(m) then broken = true break end
    end
    if broken and now - HandPose.lastScan > 0.2 then
        HandPose.lastScan = now
        J = hpJoints(char)
        HandPose.J = J
    end

    if HAND_POSE.Debug then
        for _, m in pairs(J) do
            local last = HAND_LAST_C0[m]
            if last and hpGetC0(m) ~= last then HAND_DIAG.overwritten += 1 end
        end
    end

    local t = (now - HandPose.t0) * HandPose.speed
    local pose = hpEval(HandPose.frames, t)

    -- Vida extra procedural: respiração/flutuação o tempo todo + tremor da mão no auge do apagamento
    pose.waist = pose.waist + V3d(math.sin(t * 9) * 1.5, math.sin(t * 6) * 2, 0)
    pose.neck  = pose.neck  + V3d(0, math.sin(t * 7 + 1) * 2, 0)
    pose.lsh   = pose.lsh   + V3d(math.sin(t * 8) * 2, 0, math.sin(t * 6) * 2)
    local shake = math.clamp(1 - math.abs(t - 1.0) / 0.35, 0, 1) -- pico em ~1.0s
    if shake > 0 then
        pose.rwr = pose.rwr + V3d(math.sin(t * 70) * 7, math.sin(t * 53) * 5, math.sin(t * 61) * 4) * shake
        pose.rel = pose.rel + V3d(math.sin(t * 64) * 3, 0, 0) * shake
    end
    local w = hpSmooth(math.clamp(HandPose.w, 0, 1))
    local mul = HAND_POSE.Intensity

    for key, m in pairs(J) do
        if hpValid(m) and key ~= "root" then
            local r = pose[key]
            if r then hpApply(m, r * mul, nil, w) end
        end
    end

    -- agachada (e, no R6, a inclinação do tronco) pelo RootJoint
    local root = J.root
    if root and root.Parent then
        local rot = J.waist and V3d() or (pose.waist * mul)
        hpApply(root, rot, V3d(0, -pose.crouch * mul, 0), w)
    end

    if HAND_POSE.Debug and isMain then
        HAND_DIAG.steps += 1
        if HAND_DIAG.steps % 6 == 0 then
            local n, miss = 0, {}
            for _, k in ipairs({ "root", "waist", "neck", "rsh", "rel", "rwr", "lsh", "lel", "lwr", "rh", "rk", "lh", "lk" }) do
                if J[k] then n += 1 else miss[#miss + 1] = k end
            end
            local sh = char:FindFirstChildOfClass("Humanoid")
            local an = sh and sh:FindFirstChildOfClass("Animator")
            local sr = char:FindFirstChild("HumanoidRootPart")
            local ex = J.rsh or J.waist
            hpShowDiag(string.format(
                "[TheHand Pose]\nt=%.2f  w=%.2f  passos=%d\njuntas=%d  faltando=%s\nC0 sobrescrito por outro script: %d\nStand no workspace=%s  root anchored=%s\nAnimator=%s  tracks=%d  HP=%s\nrsh.C0 mudou do base=%s",
                t, w, HAND_DIAG.steps, n, #miss > 0 and table.concat(miss, ",") or "nenhuma",
                HAND_DIAG.overwritten, tostring(char:IsDescendantOf(workspace)),
                tostring(sr and sr.Anchored), tostring(an ~= nil), an and #an:GetPlayingAnimationTracks() or -1,
                tostring(sh and sh.Health), tostring(ex and HAND_BASE_C0[ex] ~= nil and hpGetC0(ex) ~= HAND_BASE_C0[ex])))
        end
    end
end

function HandPose.start(char, frames, speed)
    HandPose.stopNow()
    if not char then return false end
    local J = hpJoints(char)

    if HAND_POSE.Debug then
        local found, missing = {}, {}
        for _, k in ipairs({ "root", "waist", "neck", "rsh", "rel", "rwr", "lsh", "lel", "lwr", "rh", "rk", "lh", "lk" }) do
            if J[k] then found[#found + 1] = k else missing[#missing + 1] = k end
        end
        print("[TheHand][Pose] juntas OK: " .. table.concat(found, ",") .. " | faltando: " .. table.concat(missing, ","))
    end

    if not (J.root or J.waist or J.rsh) then
        warn("[TheHand] Pose procedural: nenhum Motor6D encontrado no Stand (rig diferente?)")
        local cls, parts, jn = {}, 0, {}
        for _, d in ipairs(char:GetDescendants()) do
            cls[d.ClassName] = (cls[d.ClassName] or 0) + 1
            if d:IsA("BasePart") then
                parts += 1
                if #jn < 8 then jn[#jn + 1] = d.Name end
            end
        end
        local cl = {}
        for k, v in pairs(cls) do
            if k:find("Weld") or k:find("Motor") or k:find("Joint") or k:find("Constraint") or k == "Humanoid" or k == "Animator" or k == "Bone" or k == "MeshPart" or k == "Part" then
                cl[#cl + 1] = k .. "=" .. v
            end
        end
        hpShowDiag("[TheHand Pose]\nSTART FALHOU: sem juntas\nStand=" .. char.Name .. " (" .. char.ClassName .. ")\npartes=" .. parts .. "\n" .. table.concat(cl, " ") .. "\n" .. table.concat(jn, ","))
        return false
    end

    HandPose.J, HandPose.char = J, char
    HandPose.frames, HandPose.speed = frames, speed or 1
    HandPose.t0 = os.clock()
    HandPose.lastClock = HandPose.t0
    HandPose.lastScan = 0
    HAND_DIAG.overwritten, HAND_DIAG.steps = 0, 0
    HandPose.w = 0
    HandPose.fading = false
    HandPose.bound = true

    -- 3 pontos do frame: o ÚLTIMO a escrever antes do render é quem aparece na tela
    RunService:BindToRenderStep(HAND_BIND, Enum.RenderPriority.Last.Value, function() hpStep(true) end)
    HandPose.conns = {
        RunService.Stepped:Connect(function() hpStep(false) end),
        RunService.Heartbeat:Connect(function() hpStep(false) end),
    }
    return true
end

-- ============================================================
-- VOO DO STAND (ida e volta do Erase): arco em curva, rastro, imagens residuais e poeira
-- ============================================================
local function easeOutQuad(a) return 1 - (1 - a) * (1 - a) end
local function easeOutBack(a) local c1, c3 = 1.4, 2.4 return 1 + c3 * (a - 1)^3 + c1 * (a - 1)^2 end

local function spawnStandGhost(stand, color)
    local n = 0
    for _, d in ipairs(stand:GetDescendants()) do
        if d:IsA("BasePart") and d.Transparency < 0.95 and d.Name ~= "HumanoidRootPart" and not d.Name:find("Trail") then
            n += 1
            if n > 18 then break end
            local ok, g = pcall(function() return d:Clone() end)
            if ok and g then
                for _, c in ipairs(g:GetChildren()) do
                    if not c:IsA("DataModelMesh") then c:Destroy() end
                end
                g.Anchored = true
                g.CanCollide = false
                g.CanQuery = false
                g.CanTouch = false
                g.CastShadow = false
                g.Material = Enum.Material.Neon
                g.Color = color
                g.Transparency = 0.45
                g.CFrame = d.CFrame
                if g:IsA("MeshPart") then pcall(function() g.TextureID = "" end) end
                g.Parent = workspace
                TweenService:Create(g, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                    { Transparency = 1, Size = g.Size * 0.85 }):Play()
                Debris:AddItem(g, 0.4)
            end
        end
    end
end

local function dustBurst(pos, size)
    local part = Instance.new("Part")
    part.Size = Vector3.new(0.5, 0.5, 0.5)
    part.Position = pos
    part.Anchored = true
    part.CanCollide = false
    part.Transparency = 1
    part.Parent = workspace
    Debris:AddItem(part, 1.5)
    local at = Instance.new("Attachment", part)
    local pe = Instance.new("ParticleEmitter", at)
    pe.Texture = "rbxassetid://14317181033"
    pe.Color = ColorSequence.new(Color3.fromRGB(0, 200, 255), Color3.fromRGB(255, 255, 255))
    pe.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, size), NumberSequenceKeypoint.new(1, 0)})
    pe.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1)})
    pe.Lifetime = NumberRange.new(0.3, 0.6)
    pe.Speed = NumberRange.new(12, 24)
    pe.SpreadAngle = Vector2.new(180, 180)
    pe.LightEmission = 1
    pe.Rate = 0
    pe:Emit(22)
end

-- Voa a stand de onde está até toCF em "dur" segundos, em arco, com rastro e afterimages.
-- toCF pode ser um CFrame ou uma função que devolve o CFrame destino ATUAL (acompanha o player).
local function standFlight(stand, sRoot, toCFArg, dur, easeFn, arc, side)
    local function getTo() if typeof(toCFArg) == "function" then return toCFArg() end return toCFArg end
    local fromCF = sRoot.CFrame
    local p0 = fromCF.Position
    local dir = (getTo().Position - p0)
    local flat = Vector3.new(dir.X, 0, dir.Z)
    local right = flat.Magnitude > 0.01 and flat.Unit:Cross(Vector3.yAxis) or Vector3.xAxis
    local p1off = Vector3.new(0, arc, 0) + right * side

    local color = Color3.fromRGB(0, 180, 255)
    local t0, lastGhost = os.clock(), 0
    while true do
        local a = math.clamp((os.clock() - t0) / dur, 0, 1)
        local e = easeFn(a)
        local omE = 1 - e
        -- destino recalculado a cada frame: o stand termina EXATAMENTE na posição atual do player
        local toCF = getTo()
        local p2 = toCF.Position
        local p1 = (p0 + p2) / 2 + p1off
        local pos = p0 * (omE * omE) + p1 * (2 * omE * e) + p2 * (e * e)
        local rotCF = fromCF.Rotation:Lerp(toCF.Rotation, math.clamp(e, 0, 1))
        local roll = CFrame.Angles(0, 0, math.sin(a * math.pi) * 0.3 * (side >= 0 and 1 or -1))
        sRoot.CFrame = CFrame.new(pos) * rotCF * roll
        if a >= 1 then break end
        RunService.Heartbeat:Wait()
    end
    sRoot.CFrame = getTo()
end

local HAND_HIT_T = 0.72  -- segundos desde o início da pose: mão cruzando o alvo

-- ============================================================
-- 🎞️ FLASH NEGATIVO: a tela inverte as cores (negativo de foto) na hora do golpe
-- ColorCorrection com Contrast = -2 vira a conta "cor = 1 - cor" (inverte tudo)
-- ============================================================
local ERASE_NEGATIVE_FLASH = {
    Enabled   = true,
    Hold      = 0.08,  -- tempo em negativo total (segundos)
    FadeOut   = 0.18,  -- tempo voltando ao normal
    Flickers  = 1,     -- piscadas extras depois do primeiro flash (0 = só um)
    TintColor = Color3.fromRGB(200, 225, 255), -- leve tom azulado no negativo (branco = sem tom)
}

local function negativeFlash()
    local cfg = ERASE_NEGATIVE_FLASH
    if not cfg.Enabled then return end
    task.spawn(function()
        local cc = Instance.new("ColorCorrectionEffect")
        cc.Name = "TheHandNegativeFlash"
        cc.TintColor = cfg.TintColor
        cc.Parent = Lighting
        for i = 0, cfg.Flickers do
            cc.Contrast = -2              -- negativo total
            task.wait(cfg.Hold)
            if i < cfg.Flickers then
                cc.Contrast = 0           -- pisca normal rapidinho
                task.wait(0.04)
            end
        end
        -- volta suave: -2 passa por -1 (tela cinza) até 0 (normal)
        local tw = TweenService:Create(cc, TweenInfo.new(cfg.FadeOut, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            { Contrast = 0, TintColor = Color3.new(1, 1, 1) })
        tw:Play()
        tw.Completed:Wait()
        cc:Destroy()
    end)
end

-- Shake de impacto: um único tremor curto, amortecido, sem brigar com outros shakes
local hitShakeToken = 0
local function hitShake(duration, intensity)
    if not hum then return end
    hitShakeToken += 1
    local my = hitShakeToken
    local start = os.clock()
    task.spawn(function()
        while my == hitShakeToken do
            local el = os.clock() - start
            if el >= duration then break end
            local k = (1 - el / duration)
            k = k * k
            local f = el * 55
            hum.CameraOffset = Vector3.new(math.sin(f) * 0.5, math.sin(f * 1.3 + 1) * 0.35, 0) * intensity * k
            RunService.RenderStepped:Wait()
        end
        if my == hitShakeToken then hum.CameraOffset = Vector3.new(0, 0, 0) end
    end)
end

-- ============================================================
-- ALCANCE DO STAND (igual ao anime: cada Stand tem um alcance a partir do usuário)
-- ============================================================
local ERASE_RANGE = {
    Range         = 18,    -- alcance do Stand (studs) a partir de VOCÊ: só dá pra apagar alvos dentro dessa área
    LeashExtra    = 4,     -- tolerância: se o alvo fugir, o Stand ainda persegue até Range + isso (depois perde o alvo)
    StandDistance = 3.5,   -- distância do Stand ao alvo na hora do golpe (perto!)
    StandHeight   = 2.5,   -- altura do Stand em relação ao alvo
    Follow        = true,  -- Stand persegue o alvo se ele estiver andando
    LeadTime      = 0.12,  -- antecipa o movimento do alvo (segundos)
    ShowArea      = false, -- mostra a área de alcance no chão enquanto o Stand está ativo
    AreaColor     = Color3.fromRGB(0, 200, 255),
    AreaSegments  = 48,    -- tracinhos da borda
}

local RangeArea = { folder = nil, disc = nil, segs = {}, alpha = 0, flash = 0, spin = 0 }

local function rangeAreaDestroy()
    if RangeArea.folder then
        pcall(function() RangeArea.folder:Destroy() end)
    end
    RangeArea.folder, RangeArea.disc, RangeArea.segs = nil, nil, {}
end

local function rangeAreaBuild()
    rangeAreaDestroy()
    local R = ERASE_RANGE.Range
    local folder = Instance.new("Folder")
    folder.Name = "TheHandRangeArea"

    local function neon(size, transp)
        local part = Instance.new("Part")
        part.Anchored = true
        part.CanCollide = false
        part.CanQuery = false
        part.CanTouch = false
        part.CastShadow = false
        part.Material = Enum.Material.Neon
        part.Color = ERASE_RANGE.AreaColor
        part.Size = size
        part.Transparency = transp
        part.Parent = folder
        return part
    end

    local disc = neon(Vector3.new(0.1, R * 2, R * 2), 1)
    disc.Shape = Enum.PartType.Cylinder
    RangeArea.disc = disc

    local n = ERASE_RANGE.AreaSegments
    local len = (2 * math.pi * R / n) * 0.62
    for i = 1, n do
        RangeArea.segs[i] = neon(Vector3.new(0.28, 0.14, len), 1)
    end

    folder.Parent = workspace
    RangeArea.folder = folder
end

RunService.Heartbeat:Connect(function(dt)
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local want = ERASE_RANGE.ShowArea and isStandActive and root ~= nil and hum ~= nil and hum.Health > 0
    RangeArea.alpha = math.clamp(RangeArea.alpha + (want and 1 or -1) * dt * 4, 0, 1)
    RangeArea.flash = math.max(0, RangeArea.flash - dt * 2)

    if RangeArea.alpha <= 0 then
        if RangeArea.folder then rangeAreaDestroy() end
        return
    end
    if not root then return end
    if not RangeArea.folder or not RangeArea.folder.Parent then rangeAreaBuild() end

    -- posição do chão embaixo do jogador
    local gpos = root.Position - Vector3.new(0, (hum.HipHeight or 2) + root.Size.Y / 2, 0)
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    rp.FilterDescendantsInstances = { character, RangeArea.folder, currentStand }
    local hit = workspace:Raycast(root.Position, Vector3.new(0, -12, 0), rp)
    if hit then gpos = hit.Position end
    gpos = gpos + Vector3.new(0, 0.12, 0)

    local a, f = RangeArea.alpha, RangeArea.flash
    local R = ERASE_RANGE.Range

    RangeArea.disc.CFrame = CFrame.new(gpos) * CFrame.Angles(0, 0, math.pi / 2)
    RangeArea.disc.Transparency = math.clamp(1 - (0.07 * a + 0.28 * f), 0, 1)

    RangeArea.spin += dt * 0.12
    local n = #RangeArea.segs
    local segT = math.clamp(0.45 + 0.55 * (1 - a) - 0.4 * f, 0, 1)
    for i, seg in ipairs(RangeArea.segs) do
        local ang = (i / n) * math.pi * 2 + RangeArea.spin
        local pos = gpos + Vector3.new(math.cos(ang) * R, 0.05, math.sin(ang) * R)
        seg.CFrame = CFrame.lookAt(pos, pos + Vector3.new(-math.sin(ang), 0, math.cos(ang)))
        seg.Transparency = segT
    end
end)

player.CharacterAdded:Connect(rangeAreaDestroy)

-- ============================================================
-- TRAIL DE BLOCOS DA MÃO DO STAND (Parts quadradas, tamanho da mão)
-- Visual: blocos de vidro com gradiente de cor (claro na ponta, escuro na cauda),
-- surgem com "pop", variam levemente de tamanho/inclinação, derivam e giram
-- enquanto somem, e uma onda de shimmer corre ao longo do rastro.
-- ============================================================
local ERASE_TRAIL_BLOCKS = {
    UseCube           = true,   -- true: cubo com a maior dimensão da mão; false: exatamente o Size da mão
    Spacing           = 0.12,   -- distância entre blocos como fração do tamanho do bloco (menor = rastro mais contínuo)
    Lifetime          = 0.7,    -- segundos até sumir
    StartTransparency = 0.5,    -- usado só quando Fill.Enabled = false
    EndScale          = 0.1,    -- tamanho final relativo ao inicial
    Color             = Color3.fromRGB(40, 110, 255),
    Material          = Enum.Material.SmoothPlastic,

    -- ===== ESTILO (o que deixa o rastro menos "quadradão") =====
    Style = {
        PopInStart = 0.45,  -- tamanho inicial do bloco (fração) antes do "pop"
        PopInTime  = 0.12,  -- fração da vida usada pro pop (0.12 = primeiros 12%)
        TaperPower = 1.7,   -- curva do encolhimento: 1 = linear | 2 = segura o tamanho e some no fim
        SizeJitter = 0.16,  -- variação aleatória de tamanho por bloco (±16%). 0 = todos iguais
        TiltJitter = 14,    -- inclinação aleatória em graus por eixo. 0 = todos alinhados com a mão
        Drift      = 1.4,   -- studs/s de deriva aleatória enquanto o bloco some. 0 = fica parado
        Spin       = 70,    -- graus/s de giro aleatório. 0 = não gira
        Gradient   = true,  -- cor muda da ponta (HeadColor) pra cauda (TailColor) ao longo da vida
        HeadColor  = Color3.fromRGB(15, 50, 170),
        TailColor  = Color3.fromRGB(5, 15, 80),
    },

    Fill = {
        Enabled           = true,
        -- "Glass" = vidro que distorce o fundo | "Flat" = cor chapada | "Paper" = opaco e fosco
        Mode              = "Flat",
        -- ===== modo Paper =====
        PaperColor        = Color3.fromRGB(35, 55, 185),
        PaperTransparency = 0,
        PaperFadeStart    = 0.75,
        -- ===== modo Glass =====
        -- Com Style.Gradient = true a cor do vidro vem do gradiente; GlassColor só vale com Gradient = false.
        GlassColor        = Color3.fromRGB(35, 55, 185),
        GlassTransparency = 0.45,  -- 0.2 = vidro bem marcado | 0.45 = equilibrado | 0.7 = quase invisível
        GlassFadeStart    = 0.6,   -- fica "ligado" até 60% da vida, depois apaga
        Shimmer           = true,
        ShimmerSpeed      = 14,    -- velocidade da onda (maior = corre mais rápido)
        ShimmerAlpha      = 0.12,  -- quanto a transparência oscila (±)
        ShimmerScale      = 0.05,  -- quanto o tamanho oscila (±5%)
        WaveStep          = 0.45,  -- defasagem entre blocos vizinhos: faz a onda correr pelo rastro (0 = todos juntos)
        -- ===== modo Flat =====
        Color             = Color3.fromRGB(10, 35, 140),
        StartTransparency = -1000,
    },

    -- Arestas claras e finas: dão forma ao bloco de vidro sem o peso da borda preta.
    Outline = {
        Enabled           = true,
        Color             = Color3.fromRGB(190, 235, 255),  -- cor da aresta na ponta do rastro
        TailColor         = Color3.fromRGB(40, 80, 220),    -- cor da aresta no fim da vida
        Thickness         = 0.03,  -- 0.02 fina | 0.06 grossa
        StartTransparency = 0.1,
    },

    MaxAlive          = 500,    -- teto de blocos vivos ao mesmo tempo
    MaxPerFrame       = 30,     -- teto de blocos criados por frame
    MaxDuration       = 8,      -- segurança: para de criar blocos depois disso

    -- Highlight (um só no contêiner): preenchimento e contorno roxos (85, 0, 255), sólidos.
    Highlight = {
        Enabled             = true,
        FillColor           = Color3.fromRGB(85, 0, 255),
        OutlineColor        = Color3.fromRGB(85, 0, 255),
        FillTransparency    = -1000,  -- igual ao Properties do Studio (na prática: totalmente opaco)
        OutlineTransparency = 0,
        DepthMode           = Enum.HighlightDepthMode.Occluded,
    },
}

-- Solta blocos atrás da mão enquanto ela se move. Devolve uma função que para de criar blocos;
-- os que já existem terminam de sumir sozinhos. Um único Heartbeat anima todos (sem um Tween por bloco).
local function startBlockTrail(handPart)
    if not (handPart and handPart:IsA("BasePart")) then return nil end
    local cfg  = ERASE_TRAIL_BLOCKS
    local st   = cfg.Style
    local fill = cfg.Fill

    local maxDim = math.max(handPart.Size.X, handPart.Size.Y, handPart.Size.Z)
    local blockSize = cfg.UseCube and Vector3.one * maxDim or handPart.Size
    local spacing = math.max(0.1, maxDim * cfg.Spacing)

    local glass = fill.Enabled and fill.Mode == "Glass"
    local paper = fill.Enabled and fill.Mode == "Paper"
    local flat  = fill.Enabled and not glass and not paper
    local useGradient = st.Gradient and not paper

    local container = workspace:FindFirstChild("TheHandTrailBlocks")
    if not container then
        container = Instance.new("Model")
        container.Name = "TheHandTrailBlocks"
        container.Parent = workspace
    end
    if cfg.Highlight.Enabled then
        local hl = container:FindFirstChildOfClass("Highlight") or Instance.new("Highlight")
        hl.Name = "TrailHighlight"
        hl.Adornee = container
        hl.FillColor = cfg.Highlight.FillColor
        hl.OutlineColor = cfg.Highlight.OutlineColor
        hl.FillTransparency = cfg.Highlight.FillTransparency
        hl.OutlineTransparency = cfg.Highlight.OutlineTransparency
        hl.DepthMode = cfg.Highlight.DepthMode
        hl.Parent = container
    end

    local blocks = {}
    local count = 0
    local spawnIndex = 0
    local startedAt = os.clock()
    local lastCF = handPart.CFrame
    local stopped = false
    local conn

    local function rand1() return math.random() * 2 - 1 end

    local function spawnBlock(cf, now)
        spawnIndex += 1

        local sizeMul = 1 + rand1() * st.SizeJitter
        local tilt = CFrame.Angles(
            math.rad(rand1() * st.TiltJitter),
            math.rad(rand1() * st.TiltJitter),
            math.rad(rand1() * st.TiltJitter)
        )
        local baseCF = cf * tilt

        local dir = Vector3.new(rand1(), rand1(), rand1())
        local vel = dir.Magnitude > 0.01 and dir.Unit * st.Drift * math.random() or Vector3.zero
        local axis = Vector3.new(rand1(), rand1(), rand1())
        if axis.Magnitude < 0.01 then axis = Vector3.yAxis else axis = axis.Unit end
        local spin = math.rad(st.Spin) * rand1()

        local b = Instance.new("Part")
        b.Name = "TheHandTrailBlock"
        b.Anchored = true
        b.CanCollide = false
        b.CanTouch = false
        b.CanQuery = false
        b.CastShadow = false
        b.Material = cfg.Material
        b.Color = useGradient and st.HeadColor or cfg.Color
        b.Size = blockSize * sizeMul * st.PopInStart

        if paper then
            if not pcall(function() b.Material = Enum.Material.Plaster end) then
                b.Material = Enum.Material.SmoothPlastic
            end
            b.Color = fill.PaperColor
            b.Reflectance = 0
            b.Transparency = fill.PaperTransparency
        elseif glass then
            b.Material = Enum.Material.Glass
            b.Color = useGradient and st.HeadColor or fill.GlassColor
            b.Reflectance = 0
            b.Transparency = fill.GlassTransparency
        else
            b.Transparency = flat and 1 or cfg.StartTransparency
        end
        b.CFrame = baseCF

        local box
        if flat or cfg.Outline.Enabled then
            box = Instance.new("SelectionBox")
            box.Name = "BlockFillOutline"
            box.Adornee = b
            box.SurfaceColor3 = useGradient and st.HeadColor or fill.Color
            box.SurfaceTransparency = flat and math.max(0, fill.StartTransparency) or 1
            box.Color3 = cfg.Outline.Color
            box.LineThickness = cfg.Outline.Enabled and cfg.Outline.Thickness or 0
            box.Transparency = cfg.Outline.Enabled and cfg.Outline.StartTransparency or 1
            box.Parent = b
        end

        b.Parent = container
        count += 1
        blocks[count] = {
            part = b, box = box, born = now,
            phase = spawnIndex * fill.WaveStep,
            sizeMul = sizeMul, baseCF = baseCF,
            vel = vel, axis = axis, spin = spin,
        }
    end

    conn = RunService.Heartbeat:Connect(function()
        local now = os.clock()

        -- 1) cria blocos ao longo do caminho, espaçados por igual
        if not stopped then
            if not handPart.Parent or now - startedAt > cfg.MaxDuration then
                stopped = true
            else
                local curCF = handPart.CFrame
                local dist = (curCF.Position - lastCF.Position).Magnitude
                if dist >= spacing then
                    local possible = math.floor(dist / spacing)
                    local steps = math.min(possible, cfg.MaxPerFrame)
                    for i = 1, steps do
                        if count >= cfg.MaxAlive then break end
                        spawnBlock(lastCF:Lerp(curCF, (i * spacing) / dist), now)
                    end
                    if steps == possible then
                        -- avança só o que foi usado: o resto da distância vira o próximo bloco
                        lastCF = lastCF:Lerp(curCF, (steps * spacing) / dist)
                    else
                        lastCF = curCF -- passou do teto por frame: não acumula atraso
                    end
                end
            end
        end

        -- 2) anima e remove os que expiraram
        local write = 0
        for read = 1, count do
            local entry = blocks[read]
            local age = now - entry.born
            local t = age / cfg.Lifetime
            if t >= 1 or not entry.part.Parent then
                entry.part:Destroy()
            else
                local e = t * t

                -- tamanho: pop-in no começo, encolhe até EndScale
                local pop = 1
                if t < st.PopInTime then
                    local u = t / st.PopInTime
                    pop = st.PopInStart + (1 - st.PopInStart) * (1 - (1 - u) ^ 3)
                end
                local scale = entry.sizeMul * pop * (1 - (1 - cfg.EndScale) * t ^ st.TaperPower)

                if glass or paper then
                    local g  = paper and fill.PaperTransparency or fill.GlassTransparency
                    local fs = paper and fill.PaperFadeStart or fill.GlassFadeStart
                    local k = t < fs and 0 or (t - fs) / (1 - fs)
                    local tr = g + (1 - g) * k
                    if glass and fill.Shimmer then
                        local w = math.sin(now * fill.ShimmerSpeed + entry.phase)
                        tr = tr + w * fill.ShimmerAlpha * (1 - k)
                        scale = scale * (1 + math.cos(now * fill.ShimmerSpeed * 0.8 + entry.phase) * fill.ShimmerScale)
                    end
                    entry.part.Transparency = math.clamp(tr, 0, 1)
                elseif not fill.Enabled then
                    entry.part.Transparency = cfg.StartTransparency + (1 - cfg.StartTransparency) * e
                end

                entry.part.Size = blockSize * scale
                entry.part.CFrame = CFrame.new(entry.vel * age) * entry.baseCF * CFrame.fromAxisAngle(entry.axis, entry.spin * age)

                if useGradient then
                    local c = st.HeadColor:Lerp(st.TailColor, t)
                    if flat and entry.box then
                        entry.box.SurfaceColor3 = c
                    elseif not paper then
                        entry.part.Color = c
                    end
                end

                if entry.box then
                    if flat then
                        local f = fill.StartTransparency
                        entry.box.SurfaceTransparency = math.max(0, f + (1 - f) * e)
                    end
                    if cfg.Outline.Enabled then
                        local s = cfg.Outline.StartTransparency
                        entry.box.Transparency = s + (1 - s) * e
                        entry.box.Color3 = cfg.Outline.Color:Lerp(cfg.Outline.TailColor, t)
                    end
                end

                write += 1
                blocks[write] = entry
            end
        end
        for i = write + 1, count do blocks[i] = nil end
        count = write

        if stopped and count == 0 then
            conn:Disconnect()
        end
    end)

    return function()
        stopped = true
    end
end

local function performErase()
    if not canUseStrict("Erase") then return end
    if not isStandActive or not currentStand or isAttacking then return end
    
    local targetRoot = getClosestTarget(ERASE_RANGE.Range)
    
    if not targetRoot then
        -- 🗯️ Balão de fala "KUSO!"
        Falar("kuso", true)
        
        -- 🔊 Som de erro/grunhido
        local noTargetSound = Instance.new("Sound")
        noTargetSound.SoundId = "rbxassetid://110528754168298"
        noTargetSound.Volume = 1.5
        noTargetSound.Parent = character:FindFirstChild("Head") or workspace
        noTargetSound:Play()
        Debris:AddItem(noTargetSound, 3)
        
        -- ⏱️ Ativa cooldown no botão
        lockAbility("Erase")
        lastUsed["Erase"] = tick()
        showCooldownOnButton(eraseBtn, "Erase")
        
        RangeArea.flash = 1  -- a área pisca: nada dentro do alcance
        print("❌ Nenhum alvo dentro do alcance (" .. ERASE_RANGE.Range .. " studs)")
        return
    end
    
    -- ⏱️ Trava a habilidade
    lockAbility("Erase")
    
    isAttacking = true
    local sHum = currentStand:FindFirstChildOfClass("Humanoid")
    local sRoot = currentStand:FindFirstChild("HumanoidRootPart")
    local charRoot = character:FindFirstChild("HumanoidRootPart")
    
    if not sHum or not sRoot or not charRoot then
        isAttacking = false
        return
    end
    
    Falar("erase", true)
    
    -- Guarda a posição de retorno
    local returnCFrame = charRoot.CFrame * CFrame.new(STAND_OFFSET)
    
    -- =============================================
    -- FASE 1: STAND VAI ATÉ O ALVO
    -- =============================================
    if idleTrack and idleTrack.IsPlaying then idleTrack:Stop(0.05) end
    if walkTrack and walkTrack.IsPlaying then walkTrack:Stop(0.05) end
    if runTrack and runTrack.IsPlaying then runTrack:Stop(0.05) end
    for _, tr in ipairs(sHum:GetPlayingAnimationTracks()) do
        pcall(function() tr:Stop(0.05) end)
    end
    -- Animação procedural CONTÍNUA: começa já no dash e só termina no retorno (sem tempo morto)
    HandPose.start(currentStand, pickEraseVariant(), 1)
    
    -- Destino VIVO: acompanha o alvo se ele estiver andando, fica perto dele e nunca passa do alcance
    local lastTargetPos = targetRoot.Position
    local function eraseDestinationCF()
        local alive = targetRoot and targetRoot.Parent
        if alive then lastTargetPos = targetRoot.Position end
        local tp = lastTargetPos
        local cp = charRoot.Position
        local lead = Vector3.zero
        if ERASE_RANGE.Follow and alive then
            local v = targetRoot.AssemblyLinearVelocity
            lead = Vector3.new(v.X, 0, v.Z) * ERASE_RANGE.LeadTime
        end
        local aim = tp + lead
        local flat = Vector3.new(aim.X - cp.X, 0, aim.Z - cp.Z)
        local dir = flat.Magnitude > 0.1 and flat.Unit or charRoot.CFrame.LookVector
        local dest = aim - dir * ERASE_RANGE.StandDistance
        dest = Vector3.new(dest.X, tp.Y + ERASE_RANGE.StandHeight, dest.Z)
        -- trela: o Stand não passa do alcance (a partir de você)
        local off = dest - cp
        local maxR = ERASE_RANGE.Range + ERASE_RANGE.LeashExtra
        if off.Magnitude > maxR then dest = cp + off.Unit * maxR end
        if (tp - dest).Magnitude < 0.5 then dest = dest - dir * 0.5 end
        return CFrame.lookAt(dest, tp)
    end

    local flightDist = (eraseDestinationCF().Position - sRoot.Position).Magnitude
    local flightDur = math.clamp(flightDist / 90, 0.25, 0.45)

    dustBurst(sRoot.Position, 3)  -- explosão de partida
    standFlight(currentStand, sRoot, eraseDestinationCF, flightDur, easeOutQuad, 3, 4)
    dustBurst(sRoot.Position, 4)  -- impacto na chegada

    -- Depois de chegar, continua colado no alvo (se ele andar, o Stand anda junto) até a hora de voltar
    local followConn
    if ERASE_RANGE.Follow then
        followConn = RunService.Heartbeat:Connect(function(dt)
            if not (sRoot and sRoot.Parent) then return end
            sRoot.CFrame = sRoot.CFrame:Lerp(eraseDestinationCF(), math.clamp(dt * 18, 0, 1))
        end)
    end
    
-- =============================================
-- FASE 2: GOLPE (a pose procedural já está rodando desde o dash)
-- =============================================
local ERASE_END_T = HAND_POSE.TotalDuration - 0.35  -- instante em que o stand começa a voltar
    -- Trail de blocos na mão direita
    local sRightHand = findRightHand(currentStand)
    local stopTrail = sRightHand and startBlockTrail(sRightHand) or nil

    -- Som
    local eraseSound = Instance.new("Sound", workspace)
    eraseSound.SoundId = ASSETS.ERASE_SOUND
    eraseSound.Volume = 2
    eraseSound:Play()
    Debris:AddItem(eraseSound, 3)
    
    -- Espera o instante exato em que a mão do stand passa pelo alvo (meio da varrida) e dispara
    -- o shake + o apagamento juntos, sincronizados com a animação.
    task.wait(math.max(0, (HandPose.t0 + HAND_HIT_T) - os.clock()))
    -- O golpe só acerta se o alvo ainda está dentro do alcance E a mão do Stand chegou perto dele
    local erasedHit = false
    if targetRoot and targetRoot.Parent then
        local inRange = (targetRoot.Position - charRoot.Position).Magnitude <= ERASE_RANGE.Range + ERASE_RANGE.LeashExtra
        local closeEnough = (sRoot.Position - targetRoot.Position).Magnitude <= ERASE_RANGE.StandDistance + 5
        erasedHit = inRange and closeEnough
    end
    if erasedHit then
        hitShake(0.28, 1.6)
        negativeFlash()
        Falar("erase_hit", true)
    else
        RangeArea.flash = 1
        Falar("kuso", true)  -- alvo escapou do alcance
    end

    -- =============================================
-- FASE 3: VFX E FLING (RODA EM PARALELO!)
-- =============================================
task.spawn(function()
    if not erasedHit then return end
    
    ativarNoClipTemporario()
    
    local targetChar = targetRoot.Parent
    local originalSizes = {}
    local originalMeshScales = {}

        if targetChar then
            -- Highlight
            local highlight = Instance.new("Highlight")
            highlight.Name = "EraseHighlight"
            highlight.OutlineColor = Color3.fromRGB(0, 0, 0)
            highlight.OutlineTransparency = 1
            highlight.FillColor = Color3.fromRGB(0, 80, 200)
            highlight.FillTransparency = 1
            highlight.Parent = targetChar
            
            TweenService:Create(highlight, TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), 
                { OutlineTransparency = 0.5, FillTransparency = 0.5 }
            ):Play()

            -- Vórtice
            local corePart = Instance.new("Part")
            corePart.Name = "ErasureVortex"
            corePart.Size = Vector3.new(1, 1, 1)
            corePart.Position = targetRoot.Position
            corePart.Anchored = true
            corePart.CanCollide = false
            corePart.Transparency = 1
            corePart.Parent = workspace
            Debris:AddItem(corePart, 3)

            local attachmentVortex = Instance.new("Attachment", corePart)

            local pe_dark = Instance.new("ParticleEmitter", attachmentVortex)
            pe_dark.Texture = "rbxassetid://14317181033"
            pe_dark.Color = ColorSequence.new(Color3.fromRGB(0, 0, 0))
            pe_dark.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 5), NumberSequenceKeypoint.new(1, 0)})
            pe_dark.Lifetime = NumberRange.new(0.5, 0.8)
            pe_dark.Rate = 150
            pe_dark.Speed = NumberRange.new(0, 2)
            pe_dark.SpreadAngle = Vector2.new(180, 180)
            pe_dark.RotSpeed = NumberRange.new(-100, 100)
            pe_dark.Acceleration = Vector3.new(0, 5, 0)
            pe_dark.ZOffset = 1

            local pe_blue = pe_dark:Clone()
            pe_blue.Parent = attachmentVortex
            pe_blue.Color = ColorSequence.new(Color3.fromRGB(0, 150, 255))
            pe_blue.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 3), NumberSequenceKeypoint.new(1, 0)})
            pe_blue.LightEmission = 1
            pe_blue.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})

            task.delay(0.6, function()
                pe_dark.Enabled = false
                pe_blue.Enabled = false
            end)

            -- Encolhimento
            local tweenInfoErasure = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            for _, part in ipairs(targetChar:GetDescendants()) do
                if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                    originalSizes[part] = part.Size
                    TweenService:Create(part, tweenInfoErasure, { Size = Vector3.new(0.05, 0.05, 0.05), Transparency = 1 }):Play()
                elseif part:IsA("SpecialMesh") then
                    originalMeshScales[part] = part.Scale
                    TweenService:Create(part, tweenInfoErasure, { Scale = Vector3.new(0, 0, 0) }):Play()
                end
            end
            
            task.delay(1.8, function()
                if highlight and highlight.Parent then
                    highlight:Destroy()
                end
            end)
        end

        task.wait(0.15)
        
        -- FLING (burst do XJ_Fling: o meu corpo vai ate o alvo, nada e movido no alvo)
        local SYNC_DURATION = 2

        print("💥 Touch Fling iniciado")
        StartFling(targetRoot, SYNC_DURATION)

        task.delay(SYNC_DURATION, function()
            print("⏰ Restaurando Fling...")

            desativarNoClipTemporario()

            CleanUpFling()

            local targetHumCheck = targetChar and targetChar:FindFirstChildOfClass("Humanoid")
            if targetHumCheck and targetHumCheck.Health > 0 and targetChar then
                local restoreInfo = TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
                for part, originalSize in pairs(originalSizes) do
                    if part and part.Parent then
                        pcall(function() TweenService:Create(part, restoreInfo, { Size = originalSize, Transparency = 0 }):Play() end)
                    end
                end
                for mesh, originalScale in pairs(originalMeshScales) do
                    if mesh and mesh.Parent then
                        pcall(function() TweenService:Create(mesh, restoreInfo, { Scale = originalScale }):Play() end)
                    end
                end
            end
        end)
    end) 

    -- =============================================
    -- FASE 4: STAND VOLTA IMEDIATAMENTE!
    -- =============================================
    
    -- Espera a animação de erase terminar
    task.wait(math.max(0, (HandPose.t0 + ERASE_END_T) - os.clock()))
    
    if followConn then followConn:Disconnect() followConn = nil end
    -- (a pose continua no retorno; ela termina sozinha ao fim da timeline)
    
    -- Para o trail (os blocos já criados somem sozinhos)
    if stopTrail then
        stopTrail()
        stopTrail = nil
    end
    

    
    -- 💨 Partículas de retorno
    local returnVFX = Instance.new("Part")
    returnVFX.Name = "ReturnVFX"
    returnVFX.Size = Vector3.new(0.5, 0.5, 0.5)
    returnVFX.Position = sRoot.Position
    returnVFX.Anchored = true
    returnVFX.CanCollide = false
    returnVFX.Transparency = 1
    returnVFX.Parent = workspace
    Debris:AddItem(returnVFX, 2)
    
    local attachReturn = Instance.new("Attachment", returnVFX)
    local peReturn = Instance.new("ParticleEmitter", attachReturn)
    peReturn.Texture = "rbxassetid://14317181033"
    peReturn.Color = ColorSequence.new(Color3.fromRGB(0, 200, 255))
    peReturn.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 4), NumberSequenceKeypoint.new(1, 0)})
    peReturn.Lifetime = NumberRange.new(0.3, 0.6)
    peReturn.Rate = 60
    peReturn.Speed = NumberRange.new(2, 5)
    peReturn.SpreadAngle = Vector2.new(180, 180)
    peReturn.LightEmission = 1
    task.delay(0.5, function() peReturn.Enabled = false end)
    
    -- STAND VOLTA PARA TRÁS DO PLAYER
    standFlight(currentStand, sRoot, function()
        local r = character and character:FindFirstChild("HumanoidRootPart") or charRoot
        return r.CFrame * CFrame.new(STAND_OFFSET)
    end, 0.35, easeOutBack, 2, -3)
    
    -- Termina a pose suavemente e volta ao idle sem buraco
    HandPose.stop(HAND_POSE.FadeOut)
    idleTrack = playAnim(sHum, ASSETS.STAND_IDLE, 1, true, Enum.AnimationPriority.Idle)
    
    -- ✅ Finaliza (não espera o Fling!)
    lastUsed["Erase"] = tick()
    isAttacking = false
    showCooldownOnButton(eraseBtn, "Erase")
    
    print("✨ Stand já retornou! Fling continua em paralelo...")
end

-- ============================================================
-- HABILIDADE SELF ERASE (DASH DE APAGAMENTO) - VELOCITY
-- Fica DEPOIS do performErase de propósito: usa HandPose, standFlight e startBlockTrail,
-- que são locals definidos acima. Antes ela ficava antes deles e enxergava tudo como nil.
-- ============================================================

local function performSelfErase()
    if not canUseStrict("SelfErase") then return end
    if isAttacking then return end

    lockAbility("SelfErase")
    isAttacking = true

    local charRoot = character:FindFirstChild("HumanoidRootPart")
    if not charRoot then isAttacking = false return end

    -- ═══════════════════════════════════════════════════════
    -- CONFIGURAÇÕES DO SELF ERASE (ajuste aqui se quiser)
    -- ═══════════════════════════════════════════════════════
    local STAND_LUNGE_DIST   = 5     -- studs à frente do player onde o stand vai parar
    local STAND_LUNGE_TIME   = 0.18  -- tempo (s) do stand indo pra frente
    local SLASH_WAIT         = 0.14  -- pausa entre o stand chegar e o corte acontecer
    local DASH_POWER         = 70    -- studs do dash do player
    local DASH_SPEED         = 500   -- velocidade (studs/s)
    local SLASH_COLOR_A      = Color3.fromRGB(0, 220, 255)
    local SLASH_COLOR_B      = Color3.fromRGB(180, 0, 255)
    local STAND_RETURN_TIME  = 0.3   -- tempo (s) do stand voltando pro lado do player depois do dash
    local SLASH_VARIANT      = 2     -- pose do corte (as mesmas do Erase): 1 = horizontal | 2 = vertical (combina com o rasgo vertical) | nil = sorteia
    local TRAIL_DURING_DASH  = true  -- false = o trail para na hora do corte (menos blocos durante o dash)

    local DASH_NEGATIVE_FLASH = true  -- flash negativo da tela (o mesmo do Erase) quando o dash começa
    local DASH_STAND_GHOSTS   = true  -- imagens residuais do stand ao longo do dash

    -- ⚡ Direção do dash (look vector do player)
    local moveDirection = charRoot.CFrame.LookVector
    local startPos      = charRoot.Position

    -- 🗯️ Fala do Okuyasu
    Falar("selferase", true)

    -- ════════════════════════════════════════════════════════
    -- FASE 1 — O STAND VAI PRA FRENTE DO PLAYER
    -- ════════════════════════════════════════════════════════
    local sRoot = currentStand and currentStand:FindFirstChild("HumanoidRootPart")
    local sHum  = currentStand and currentStand:FindFirstChildOfClass("Humanoid")

    -- ANIMAÇÃO DO STAND: reaproveita a pose procedural do Erase (HandPose).
    -- A velocidade da pose é ajustada para o instante do golpe (HAND_HIT_T) cair
    -- exatamente no corte do espaço (STAND_LUNGE_TIME + SLASH_WAIT).
    local slashAt  = STAND_LUNGE_TIME + SLASH_WAIT
    local standOn  = sRoot ~= nil and sHum ~= nil
    local finished = false
    local stopTrail, dashConn, followConn, bodyVelocity, bodyGyro

    if standOn then
        if idleTrack and idleTrack.IsPlaying then idleTrack:Stop(0.05) end
        if walkTrack and walkTrack.IsPlaying then walkTrack:Stop(0.05) end
        if runTrack and runTrack.IsPlaying then runTrack:Stop(0.05) end
        for _, tr in ipairs(sHum:GetPlayingAnimationTracks()) do
            pcall(function() tr:Stop(0.05) end)
        end
        local variant = SLASH_VARIANT and HAND_ERASE_VARIANTS[SLASH_VARIANT] or pickEraseVariant()
        HandPose.start(currentStand, variant, math.clamp(HAND_HIT_T / slashAt, 1, 4))

        -- TRAIL de blocos na mão direita (o mesmo do Erase): começa quando o stand chega à frente
        task.delay(STAND_LUNGE_TIME, function()
            if finished then return end
            local hand = findRightHand(currentStand)
            if hand then stopTrail = startBlockTrail(hand) end
        end)
    end

    -- Posição alvo do stand: SEMPRE na frente do player, mesma altura.
    -- Recalculada a cada frame a partir do CFrame atual do player (se ele estiver andando, o alvo anda junto).
    local function standFrontCF()
        return charRoot.CFrame * CFrame.new(0, 0, -STAND_LUNGE_DIST)
    end

    if sRoot and sHum then
        -- Paralisa a IA do stand temporariamente
        sHum.WalkSpeed = 0

        -- Voa suavemente até a posição à frente e DEPOIS continua grudado nela até o corte
        -- (antes: ia até um ponto fixo calculado uma vez e ficava parado lá)
        local t0 = os.clock()
        local originCF = sRoot.CFrame
        followConn = RunService.Heartbeat:Connect(function()
            if not sRoot.Parent or not charRoot.Parent then
                if followConn then followConn:Disconnect() followConn = nil end
                return
            end
            local progress = math.clamp((os.clock() - t0) / STAND_LUNGE_TIME, 0, 1)
            -- Easing Out Cubic para movimento fluido e impactante
            local eased = 1 - (1 - progress)^3
            sRoot.CFrame = originCF:Lerp(standFrontCF(), eased)
        end)
    end

    -- ════════════════════════════════════════════════════════
    -- FASE 2 — CORTE DO ESPAÇO (depois que o stand chegou lá)
    -- ════════════════════════════════════════════════════════
    task.delay(slashAt, function()
    local ok, err = pcall(function()
            if not charRoot or not charRoot.Parent then return end

            -- Passa o controle do stand para o follow do dash (sem os dois brigando pelo CFrame)
            if followConn then followConn:Disconnect() followConn = nil end

            -- O player pode ter andado/virado desde o clique: o dash e o corte usam a posição e a direção de AGORA,
            -- assim o stand fica exatamente na frente do caminho do dash
            moveDirection = charRoot.CFrame.LookVector
            startPos      = charRoot.Position

            if not TRAIL_DURING_DASH and stopTrail then stopTrail() stopTrail = nil end

            -- 🔊 Som do corte do espaço (próprio do SelfErase)
            local eraseCutSound = Instance.new("Sound", workspace)
            eraseCutSound.SoundId = "rbxassetid://104923150462110"
            eraseCutSound.Volume = 2
            eraseCutSound:Play()
            Debris:AddItem(eraseCutSound, 3)

            -- ✂️ VFX DO CORTE — rasgo no espaço à frente do stand
            local slashPos = standFrontCF().Position
            local slashPart = Instance.new("Part")
            slashPart.Name   = "SpaceSlashVFX"
            slashPart.Size   = Vector3.new(0.1, 6, 0.1)
            slashPart.CFrame = CFrame.new(slashPos) * CFrame.Angles(0, math.atan2(moveDirection.X, moveDirection.Z), 0)
            slashPart.Anchored   = true
            slashPart.CanCollide = false
            slashPart.Transparency = 1
            slashPart.Parent = workspace
            Debris:AddItem(slashPart, 1.2)

            -- Rastros do corte (linhas de partículas verticais, como o espaço rasgando)
            for _, offsetY in ipairs({-2.5, -1.5, 0, 1.5, 2.5}) do
                local att = Instance.new("Attachment", slashPart)
                att.Position = Vector3.new(0, offsetY, 0)

                local pe = Instance.new("ParticleEmitter", att)
                pe.Texture      = "rbxassetid://14317181033"
                pe.Color        = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, SLASH_COLOR_A),
                    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, SLASH_COLOR_B),
                })
                pe.Size         = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 1.6),
                    NumberSequenceKeypoint.new(0.4, 0.8),
                    NumberSequenceKeypoint.new(1, 0),
                })
                pe.Lifetime     = NumberRange.new(0.2, 0.45)
                pe.Rate         = 0
                pe.Speed        = NumberRange.new(3, 7)
                pe.SpreadAngle  = Vector2.new(60, 10)
                pe.LightEmission = 1
                pe.RotSpeed     = NumberRange.new(-180, 180)
                pe.Rotation     = NumberRange.new(0, 360)
                pe.Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0),
                    NumberSequenceKeypoint.new(0.7, 0.2),
                    NumberSequenceKeypoint.new(1, 1),
                })
                -- Burst único (efeito de corte instantâneo)
                pe:Emit(18)
            end

            -- Linha central do rasgo (Beam entre dois attachments)
            local beamPartA = Instance.new("Part")
            beamPartA.Size = Vector3.new(0.05, 0.05, 0.05)
            beamPartA.CFrame = CFrame.new(slashPos + Vector3.new(0, 3.5, 0))
            beamPartA.Anchored = true
            beamPartA.CanCollide = false
            beamPartA.Transparency = 1
            beamPartA.Parent = workspace
            Debris:AddItem(beamPartA, 1)

            local beamPartB = Instance.new("Part")
            beamPartB.Size = Vector3.new(0.05, 0.05, 0.05)
            beamPartB.CFrame = CFrame.new(slashPos + Vector3.new(0, -3.5, 0))
            beamPartB.Anchored = true
            beamPartB.CanCollide = false
            beamPartB.Transparency = 1
            beamPartB.Parent = workspace
            Debris:AddItem(beamPartB, 1)

            local attA = Instance.new("Attachment", beamPartA)
            local attB = Instance.new("Attachment", beamPartB)
            local beam = Instance.new("Beam", beamPartA)
            beam.Attachment0 = attA
            beam.Attachment1 = attB
            beam.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                ColorSequenceKeypoint.new(0.3, SLASH_COLOR_A),
                ColorSequenceKeypoint.new(0.7, SLASH_COLOR_B),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
            })
            beam.Width0 = 0.9
            beam.Width1 = 0.9
            beam.FaceCamera = true
            beam.LightInfluence = 0
            beam.LightEmission = 1
            beam.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0),
                NumberSequenceKeypoint.new(0.6, 0.1),
                NumberSequenceKeypoint.new(1, 1),
            })
            -- Fade out do beam
            TweenService:Create(beam, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Width0 = 0, Width1 = 0
            }):Play()

            -- 💥 Camera shake no momento do corte
            cameraShake(0.5, 2.5)

            -- 🌌 Efeito espaço-tempo (FOV + chroma)
            playSpaceTimeSlash(moveDirection)

            -- ════════════════════════════════════════════════════════
            -- FASE 3 — DASH DO PLAYER (e o stand junto, preso na frente)
            -- ════════════════════════════════════════════════════════

            -- VFX da posição inicial (onde o player estava antes do dash)
            local vfxOrigin = Instance.new("Part")
            vfxOrigin.Name        = "SelfEraseVFX"
            vfxOrigin.Size        = Vector3.new(0.5, 0.5, 0.5)
            vfxOrigin.Position    = startPos
            vfxOrigin.Anchored    = true
            vfxOrigin.CanCollide  = false
            vfxOrigin.Transparency = 1
            vfxOrigin.Parent      = workspace
            Debris:AddItem(vfxOrigin, 2)

            local att1 = Instance.new("Attachment", vfxOrigin)
            local pe1  = Instance.new("ParticleEmitter", att1)
            pe1.Texture      = "rbxassetid://14317181033"
            pe1.Color        = ColorSequence.new(SLASH_COLOR_A)
            pe1.Size         = NumberSequence.new({NumberSequenceKeypoint.new(0, 3), NumberSequenceKeypoint.new(1, 0)})
            pe1.Lifetime     = NumberRange.new(0.3, 0.6)
            pe1.Rate         = 0
            pe1.Speed        = NumberRange.new(1, 3)
            pe1.SpreadAngle  = Vector2.new(180, 180)
            pe1.LightEmission = 1
            pe1.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})
            pe1:Emit(60)

            -- Congela controles do player para o dash
            if hum then
                hum.WalkSpeed = 0
                hum.JumpPower = 0
            end

            local dashDuration = DASH_POWER / DASH_SPEED

            -- Aplica impulso no player
            charRoot.Velocity = moveDirection * DASH_SPEED

            bodyVelocity = Instance.new("BodyVelocity")
            bodyVelocity.Name     = "DashForce"
            bodyVelocity.Velocity  = moveDirection * DASH_SPEED
            bodyVelocity.MaxForce  = Vector3.new(100000, 0, 100000)
            bodyVelocity.P        = 10000
            bodyVelocity.Parent   = charRoot

            bodyGyro = Instance.new("BodyGyro")
            bodyGyro.Name       = "DashGyro"
            bodyGyro.CFrame     = charRoot.CFrame
            bodyGyro.MaxTorque  = Vector3.new(0, 100000, 0)
            bodyGyro.P          = 10000
            bodyGyro.Parent     = charRoot

            -- Durante o dash: mantém o stand travado à frente do player (acompanha o movimento)
            local lastGhost, ghostN = 0, 0
            if standOn and sRoot.Parent then
                dashConn = RunService.Heartbeat:Connect(function()
                    if not charRoot or not charRoot.Parent or not sRoot or not sRoot.Parent then
                        if dashConn then dashConn:Disconnect() dashConn = nil end
                        return
                    end
                    -- O stand fica STAND_LUNGE_DIST studs à frente do player o tempo todo
                    sRoot.CFrame = charRoot.CFrame * CFrame.new(0, 0, -STAND_LUNGE_DIST)

                    -- imagens residuais do stand (o spawnStandGhost do Erase), a cada 0.03 s, alternando as duas cores
                    if DASH_STAND_GHOSTS and os.clock() - lastGhost >= 0.03 then
                        lastGhost = os.clock()
                        ghostN += 1
                        spawnStandGhost(currentStand, ghostN % 2 == 0 and SLASH_COLOR_A or SLASH_COLOR_B)
                    end
                end)
            end

            -- VFX no destino do dash
            local targetPos = startPos + (moveDirection * DASH_POWER)

            if DASH_NEGATIVE_FLASH then negativeFlash() end

            task.delay(dashDuration * 0.6, function()
                local endVFX = Instance.new("Part")
                endVFX.Name        = "SelfEraseEnd"
                endVFX.Size        = Vector3.new(0.5, 0.5, 0.5)
                endVFX.Position    = targetPos
                endVFX.Anchored    = true
                endVFX.CanCollide  = false
                endVFX.Transparency = 1
                endVFX.Parent      = workspace
                Debris:AddItem(endVFX, 2)

                local att2 = Instance.new("Attachment", endVFX)
                local pe2  = Instance.new("ParticleEmitter", att2)
                pe2.Texture       = "rbxassetid://14317181033"
                pe2.Color         = ColorSequence.new(SLASH_COLOR_B)
                pe2.Size          = NumberSequence.new({NumberSequenceKeypoint.new(0, 5), NumberSequenceKeypoint.new(1, 0)})
                pe2.Lifetime      = NumberRange.new(0.3, 0.5)
                pe2.Rate          = 0
                pe2.Speed         = NumberRange.new(2, 5)
                pe2.SpreadAngle   = Vector2.new(180, 180)
                pe2.LightEmission = 1
                pe2.Transparency  = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})
                pe2.Acceleration  = Vector3.new(0, 10, 0)
                pe2:Emit(80)
            end)

            -- Remove as forças de dash e restaura o player
            task.delay(dashDuration, function()
                if bodyVelocity and bodyVelocity.Parent then bodyVelocity:Destroy() end
                if bodyGyro     and bodyGyro.Parent     then bodyGyro:Destroy()     end

                if hum then
                    hum.WalkSpeed = originalWalkSpeed_anim
                    hum.JumpPower = SETTINGS.JumpPower
                end

                charRoot.Velocity = Vector3.new(0, 0, 0)
            end)

            lastUsed["SelfErase"] = tick()
            showCooldownOnButton(selfEraseBtn, "SelfErase")

            print("⚔️ The Hand cortou o espaço e o dash foi executado!")

            -- Espera o dash acabar, solta o trail (os blocos já criados somem sozinhos)
            -- e o stand VOA de volta pro lado do player (igual ao retorno do Erase)
            task.wait(dashDuration + 0.05)
            if dashConn then dashConn:Disconnect() dashConn = nil end
            if stopTrail then stopTrail() stopTrail = nil end
            if standOn and sRoot.Parent then
                standFlight(currentStand, sRoot, function()
                    local r = character and character:FindFirstChild("HumanoidRootPart") or charRoot
                    return r.CFrame * CFrame.new(STAND_OFFSET)
                end, STAND_RETURN_TIME, easeOutBack, 2, -3)
            end
    end)

    -- LIMPEZA ÚNICA (roda mesmo se algo acima falhar: nada fica travado)
    finished = true
    if not ok then
        warn("[TheHand] SelfErase falhou: " .. tostring(err))
        if hum and hum.Parent then
            hum.WalkSpeed = originalWalkSpeed_anim
            hum.JumpPower = SETTINGS.JumpPower
        end
    end
    if followConn then followConn:Disconnect() followConn = nil end
    if dashConn then dashConn:Disconnect() dashConn = nil end
    if stopTrail then stopTrail() stopTrail = nil end
    if bodyVelocity and bodyVelocity.Parent then bodyVelocity:Destroy() end
    if bodyGyro and bodyGyro.Parent then bodyGyro:Destroy() end
    if standOn and sHum and sHum.Parent then
        sHum.WalkSpeed = 16
        HandPose.stop(HAND_POSE.FadeOut)
        idleTrack = playAnim(sHum, ASSETS.STAND_IDLE, 1, true, Enum.AnimationPriority.Idle)
    end
    isAttacking = false
    end)
end

-- ============================================================
-- 🔀 VARIANTS DO ERASE
--   [1] ALVO   : o Erase original (apaga/arremessa quem estiver na mira).
--   [2] APAGAR : apaga COISAS do mapa (parede, prop, modelo). Só no seu cliente.
--   [3] PUXAR  : corta o espaço e puxa a coisa até você: treme bagunçada, 1 frame esticada, chega.
-- Mira: ponto da tela (centro no celular, mouse no PC). Um contorno mostra o que vai ser atingido.
-- O botão pequeno em cima do Erase troca de variant. Segurar ~0.6s nele restaura tudo que foi apagado/puxado.
-- Fica DEPOIS de performErase/performSelfErase de propósito (usa HandPose, standFlight, dustBurst...).
-- Tudo roda dentro de uma função anônima: não cria NENHUM local novo no escopo principal (limite de 200).
-- O estado fica em HandPose.EV (usado por toggleStand, pelo clique do Erase e por fullCleanup).
-- ============================================================
xpcall(function()
    local UserInputService = game:GetService("UserInputService")
    local rad, rnd = math.rad, math.random
    local function rs() return rnd() * 2 - 1 end -- aleatório em [-1, 1]

    -- ----------------------------------------------------------
    -- CONFIG (valores de feeling, NÃO calibrados: ajuste em jogo)
    -- ----------------------------------------------------------
    local VCFG = {
        -- mira / limites
        ObjectRange       = nil,   -- alcance do APAGAR em studs a partir de você (nil = usa ERASE_RANGE.Range)
        PullRange         = 32,    -- alcance do PUXAR em studs a partir de você
        MaxPartDim        = 80,    -- parte maior que isso (em qualquer eixo) é recusada
        MaxModelDim       = 40,    -- sobe pro Model pai (casa, carro...) só se ele couber nisso
        MaxParts          = 250,   -- máximo de partes por alvo (custo por frame)
        PullCharacters    = true,  -- PUXAR aceita personagens/NPCs (só visual no seu cliente)
        -- apagar
        ShrinkTime        = 0.22,  -- tempo encolhendo até sumir
        EraseRestoreAfter = 0,     -- 0 = fica apagado até restaurar; >0 = volta sozinho depois de N segundos
        -- puxar
        JitterTime        = 0.5,   -- tempo da tremida bagunçada (corte do espaço)
        JitterAmp         = 0.35,  -- força da tremida (fração do tamanho; cresce até o fim)
        StretchFrames     = 1,     -- quantos frames a coisa fica esticada
        StretchFactor     = 5,     -- quanto estica no eixo do puxão
        StretchThin       = 0.7,   -- quanto afina nos outros eixos (1 = não afina)
        PullStopDist      = 5,     -- onde a coisa para: studs de você até a superfície dela
        PullStandReach    = 6,     -- o Stand fica a essa distância na frente de você ao puxar
        SettleTime        = 0.14,  -- tempo do assentamento (recuo) depois que chega
        PullKeepAnchored  = true,  -- coisa puxada fica parada onde chegou (personagens são sempre soltos)
        PullRestoreAfter  = 0,     -- 0 = fica onde chegou; >0 = volta ao lugar sozinha depois de N segundos
        RealPull          = true,  -- puxão REAL (todo mundo vê): só em coisa SOLTA da qual você é dono da física; o resto vira visual local
        PullAssemblyFallback = true, -- se o Model mirado tem parte ancorada, tenta puxar só a assembly solta da parte mirada

        AllowVisualPull   = false, -- false = só puxa DE VERDADE; ancorado / sem ownership não puxa (nem visual). true = volta o visual local
        OwnerWait         = 0.6,   -- segundos tentando virar dono da física antes de desistir do puxão
        RealPullHold      = 0.45,  -- segundos segurando a pose final antes de soltar a física (deixa a posição assentar e replicar)
        RealPullMaxDrift  = 6,     -- studs: se a coisa for lida tão longe da pose escrita, o servidor está devolvendo ela
        RealPullLossTime  = 0.4,   -- segundos de desvio contínuo até desistir do puxão real (dá tempo do ownership chegar)
        RealPullMaxAssemblies = 40, -- máximo de assemblies soltas movidas de uma vez
        HoldToRestore     = 0.6,   -- segundos segurando o botão de variant para restaurar tudo
    }

    local VARIANTS = {
        { label = "ALVO",  color = Color3.fromRGB(0, 150, 255) },
        { label = "PUXAR", color = Color3.fromRGB(0, 220, 255) },
    }

    local EV = { variant = 1, history = {}, switchShown = false }
    HandPose.EV = EV

    local function clampSize(v) return math.clamp(v, 0.05, 2000) end
    local function scaleSize(s, k) return Vector3.new(clampSize(s.X * k), clampSize(s.Y * k), clampSize(s.Z * k)) end

    local function sfx(id, vol, speed)
        local s = Instance.new("Sound")
        s.SoundId = id
        s.Volume = vol
        s.PlaybackSpeed = speed or 1
        s.Parent = workspace
        s:Play()
        Debris:AddItem(s, 3)
    end

    -- ----------------------------------------------------------
    -- MIRA: raio do ponto da tela (centro no celular, mouse no PC)
    -- ----------------------------------------------------------
    local function aimRay()
        local cam = workspace.CurrentCamera
        if not cam then return nil end
        local vs = cam.ViewportSize
        -- sempre o centro da tela (a mira/crosshair), no celular e no PC
        return cam:ViewportPointToRay(vs.X / 2, vs.Y / 2)
    end

    local function humanoidModelOf(inst)
        local cur = inst
        while cur and cur ~= workspace do
            if cur:IsA("Model") and cur:FindFirstChildOfClass("Humanoid") then return cur end
            cur = cur.Parent
        end
        return nil
    end

    -- Acha a parte visível sob a mira, dentro do alcance. Parte transparente é atravessada;
    -- personagens são atravessados no APAGAR (allowCharacters = false) para dar pra apagar a parede atrás deles.
    -- Devolve (parte, ponto) ou nil.
    local function castAim(range, allowCharacters)
        local ray = aimRay()
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not (ray and root) then return nil end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.IgnoreWater = true
        local ignore = { character }
        if currentStand then ignore[#ignore + 1] = currentStand end
        local trail = workspace:FindFirstChild("TheHandTrailBlocks")
        if trail then ignore[#ignore + 1] = trail end
        for _ = 1, 8 do
            params.FilterDescendantsInstances = ignore
            local hit = workspace:Raycast(ray.Origin, ray.Direction * 400, params)
            if not hit then return nil end
            local inst = hit.Instance
            if inst:IsA("Terrain") then return nil end
            if inst.Transparency >= 0.98 then
                ignore[#ignore + 1] = inst
            else
                local hm = humanoidModelOf(inst)
                if hm and not allowCharacters then
                    ignore[#ignore + 1] = hm
                else
                    if (hit.Position - root.Position).Magnitude > range then return nil end
                    return inst, hit.Position
                end
            end
        end
        return nil
    end

    -- cache do tamanho dos Models (GetExtentsSize em Model gigante custa caro e a mira roda 12x por segundo)
    local extCache = setmetatable({}, { __mode = "k" })
    local function modelMaxDim(m)
        local c = extCache[m]
        local now = os.clock()
        if c and now - c.t < 3 then return c.v end
        local ok, ext = pcall(function() return m:GetExtentsSize() end)
        local v = ok and math.max(ext.X, ext.Y, ext.Z) or math.huge
        extCache[m] = { t = now, v = v }
        return v
    end

    -- A "coisa" é a parte tocada, ou o Model mais alto que ainda caiba em MaxModelDim; personagem = o Model dele.
    local function resolveTarget(inst)
        local hm = humanoidModelOf(inst)
        if hm then return hm end
        local best = inst
        local cur = inst.Parent
        while cur and cur ~= workspace and cur:IsA("Model") do
            if modelMaxDim(cur) > VCFG.MaxModelDim then break end
            best = cur
            cur = cur.Parent
        end
        return best
    end

    local function pickTarget(forPull)
        local range = forPull and VCFG.PullRange or (VCFG.ObjectRange or ERASE_RANGE.Range)
        local inst, point = castAim(range, forPull and VCFG.PullCharacters)
        if not inst then return nil end
        return resolveTarget(inst), point, inst
    end

    -- ----------------------------------------------------------
    -- SNAPSHOT do alvo: guarda tudo para animar e para restaurar
    -- ----------------------------------------------------------
    local function extraProp(d)
        if d:IsA("Decal") then return "Transparency", 1 end -- Decal e Texture
        if d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail") or d:IsA("Fire")
            or d:IsA("Smoke") or d:IsA("Sparkles") or d:IsA("Light") or d:IsA("LayerCollector") then
            return "Enabled", false
        end
        return nil
    end

    local function bboxOfParts(list)
        local mn = Vector3.new(math.huge, math.huge, math.huge)
        local mx = Vector3.new(-math.huge, -math.huge, -math.huge)
        for _, q in ipairs(list) do
            local _, _, _, r00, r01, r02, r10, r11, r12, r20, r21, r22 = q.CFrame:GetComponents()
            local s, pos = q.Size, q.Position
            local hx = (math.abs(r00) * s.X + math.abs(r01) * s.Y + math.abs(r02) * s.Z) * 0.5
            local hy = (math.abs(r10) * s.X + math.abs(r11) * s.Y + math.abs(r12) * s.Z) * 0.5
            local hz = (math.abs(r20) * s.X + math.abs(r21) * s.Y + math.abs(r22) * s.Z) * 0.5
            mn = Vector3.new(math.min(mn.X, pos.X - hx), math.min(mn.Y, pos.Y - hy), math.min(mn.Z, pos.Z - hz))
            mx = Vector3.new(math.max(mx.X, pos.X + hx), math.max(mx.Y, pos.Y + hy), math.max(mx.Z, pos.Z + hz))
        end
        return CFrame.new((mn + mx) * 0.5), mx - mn
    end

    -- forced = lista de partes (assembly inteira); sem ela, usa a parte/Model como antes
    local function capture(root, forced)
        local list = {}
        if forced then
            list = forced
        elseif root:IsA("BasePart") then
            list[1] = root
        else
            for _, d in ipairs(root:GetDescendants()) do
                if d:IsA("BasePart") then list[#list + 1] = d end
            end
        end
        if #list == 0 or #list > VCFG.MaxParts then return nil end

        local cf, size
        if forced then
            cf, size = bboxOfParts(list)
        elseif root:IsA("Model") then
            local ok, c, s = pcall(function() return root:GetBoundingBox() end)
            if not ok then return nil end
            cf, size = c, s
        else
            cf, size = root.CFrame, root.Size
        end

        local isChar = root:IsA("Model") and root:FindFirstChildOfClass("Humanoid") ~= nil
        local maxDim = math.max(size.X, size.Y, size.Z)
        local limit = (forced or root:IsA("Model")) and VCFG.MaxModelDim or VCFG.MaxPartDim
        if (not isChar) and maxDim > limit then return nil end

        local snap = {
            root = root, isChar = isChar,
            center = cf.Position, extent = size,
            radius = maxDim / 2,
            parts = {}, extras = {}, dirtySize = false,
        }
        for i, p in ipairs(list) do
            snap.parts[i] = {
                p = p, cf = p.CFrame, size = p.Size, anchored = p.Anchored,
                tr = p.Transparency, cc = p.CanCollide, cq = p.CanQuery, ct = p.CanTouch,
            }
        end
        for _, d in ipairs(root:GetDescendants()) do
            if #snap.extras >= 400 then break end
            local prop, hidden = extraProp(d)
            if prop then snap.extras[#snap.extras + 1] = { d, prop, d[prop], hidden } end
        end

        function snap.restore()
            if snap.pinStop then snap.pinStop() end
            for _, d in ipairs(snap.parts) do
                local p = d.p
                if p.Parent then
                    pcall(function()
                        p.Size = d.size
                        p.CFrame = d.cf
                        p.Transparency = d.tr
                        p.CanCollide = d.cc
                        p.CanQuery = d.cq
                        p.CanTouch = d.ct
                        p.Anchored = d.anchored
                    end)
                end
            end
            for _, e in ipairs(snap.extras) do
                if e[1].Parent then pcall(function() e[1][e[2]] = e[3] end) end
            end
        end
        return snap
    end

    local function captureTarget(root, inst)
        local snap = capture(root)
        if not snap and inst and root ~= inst then snap = capture(inst) end
        return snap
    end

    -- assembly solta inteira da parte (peças soldadas entre si), como o Pegar mede o objeto
    local function captureAssembly(part)
        local r = part.AssemblyRootPart
        if not r or r.Anchored then return nil end
        local list, hasRoot = {}, false
        for _, q in ipairs(r:GetConnectedParts(true)) do
            if q.AssemblyRootPart == r then
                list[#list + 1] = q
                if q == r then hasRoot = true end
            end
        end
        if not hasRoot then list[#list + 1] = r end
        return capture(part, list)
    end

    local function pushHistory(snap, restoreAfter)
        EV.history[#EV.history + 1] = snap
        if #EV.history > 150 then table.remove(EV.history, 1) end
        if restoreAfter and restoreAfter > 0 then
            task.delay(restoreAfter, function() pcall(snap.restore) end)
        end
    end

    function EV.restoreAll()
        local n = #EV.history
        for i = n, 1, -1 do pcall(EV.history[i].restore) end
        EV.history = {}
        return n
    end

    -- ----------------------------------------------------------
    -- TRANSFORMAÇÕES (todas partem do estado original guardado no snapshot)
    -- ----------------------------------------------------------
    -- k = escala uniforme em torno do centro | off = deslocamento | rot = rotação em torno do centro
    -- slice = {n, sd, mag}: partes de um lado do plano n deslizam +sd, do outro lado -sd (espaço "cortado" desalinhado)
    -- ----------------------------------------------------------
    -- PUXÃO REAL (sistema do "Pegar" do EMOTZ-HAND, melhorado)
    --   * a coisa é movida pela RAIZ de cada assembly (não parte por parte)
    --   * a pose é reaplicada a CADA passo de física (Stepped + RenderStepped) com a velocidade zerada
    --   * NoCollisionConstraint com você e com o Stand, para não ser empurrada nem te empurrar
    --   * se o servidor devolver a coisa (desvio contínuo), vira puxão visual sem quebrar a animação
    -- ----------------------------------------------------------
    -- Pede ao servidor mais raio de simulação (para virar dono da física de coisas soltas mais longe).
    -- Depende do executor (sethiddenproperty); sem ele só tenta a propriedade pública. Tudo em pcall.
    local function claimSimulation()
        if type(sethiddenproperty) == "function" then
            pcall(sethiddenproperty, player, "SimulationRadius", 1e8)
        end
        pcall(function() player.MaximumSimulationRadius = 1e8 end)
    end

    local function buildGroups(snap)
        local groups, seen = {}, {}
        for _, d in ipairs(snap.parts) do
            local p = d.p
            local r = p.Parent and p.AssemblyRootPart
            if r and not seen[r] then
                seen[r] = true
                local g = { root = r, cf = r.CFrame, parts = {} }
                local hasRoot = false
                for _, q in ipairs(r:GetConnectedParts(true)) do
                    if q.AssemblyRootPart == r then
                        g.parts[#g.parts + 1] = q
                        if q == r then hasRoot = true end
                    end
                end
                if not hasRoot then g.parts[#g.parts + 1] = r end
                groups[#groups + 1] = g
            end
        end
        return groups
    end

    -- você é o dono da física de todas as assemblies? (sem isnetworkowner no executor: não dá pra saber, assume que sim)
    local function ownsAll(snap)
        if type(isnetworkowner) ~= "function" then return true end
        for _, g in ipairs(snap.groups or {}) do
            local ok, o = pcall(isnetworkowner, g.root)
            if ok and not o then return false end
        end
        return true
    end

    -- perdeu o ownership no meio: por padrão CANCELA (devolve a coisa ao lugar, nada de puxão só visual)
    local function degradeToVisual(snap, err, reason)
        if not snap.real then return end
        snap.real = false
        local msg = err and ("o servidor devolveu a coisa (" .. string.format("%.1f", err) .. " studs de erro): sem ownership")
            or tostring(reason)
        if VCFG.AllowVisualPull then
            for _, d in ipairs(snap.parts) do
                if d.p.Parent then pcall(function() d.p.Anchored = true end) end -- local: fica onde a animação puser
            end
            warn("[TheHand][Variants] puxão virou só VISUAL: " .. msg)
        else
            snap.aborted = true
            warn("[TheHand][Variants] puxão cancelado: " .. msg)
        end
    end

    local function pinStop(snap)
        if snap.pinStop then snap.pinStop() end
    end

    local function pinStart(snap)
        if snap.pinStop then return end
        snap.pinned = {}
        for _, g in ipairs(snap.groups) do snap.pinned[g] = g.root.CFrame end

        local function write()
            if not snap.real or snap.stretching then return end
            for _, g in ipairs(snap.groups) do
                local want, r = snap.pinned[g], g.root
                if want and r.Parent then
                    r.CFrame = want
                    r.AssemblyLinearVelocity = Vector3.zero
                    r.AssemblyAngularVelocity = Vector3.zero
                end
            end
        end

        local driftSince, lastClaim = nil, os.clock()
        -- lê DEPOIS da física e compara com a pose que escrevemos: longe = o servidor devolveu a coisa
        local function check()
            if not snap.real or snap.stretching then return end
            local worst = 0
            for _, g in ipairs(snap.groups) do
                local want = snap.pinned[g]
                if want and g.root.Parent then
                    local e = (g.root.Position - want.Position).Magnitude
                    if e > worst then worst = e end
                end
            end
            if worst > VCFG.RealPullMaxDrift then
                driftSince = driftSince or os.clock()
                if os.clock() - driftSince >= VCFG.RealPullLossTime then degradeToVisual(snap, worst) end
            else
                driftSince = nil
            end
            if os.clock() - lastClaim > 0.5 then
                lastClaim = os.clock()
                claimSimulation()
            end
        end

        local conns = {
            RunService.Stepped:Connect(write),
            RunService.RenderStepped:Connect(write),
            RunService.Heartbeat:Connect(check),
        }

        -- sem colisão com você e com o Stand (só enquanto a coisa é segurada)
        local made, n = {}, 0
        local mine = {}
        for _, holder in ipairs({ character, currentStand }) do
            if holder then
                for _, c in ipairs(holder:GetChildren()) do
                    if c:IsA("BasePart") then mine[#mine + 1] = c end
                end
            end
        end
        for _, g in ipairs(snap.groups) do
            for _, q in ipairs(g.parts) do
                if n >= 30 then break end
                n += 1
                for _, c in ipairs(mine) do
                    local nc = Instance.new("NoCollisionConstraint")
                    nc.Part0, nc.Part1 = q, c
                    nc.Parent = q
                    made[#made + 1] = nc
                end
            end
        end

        snap.pinStop = function()
            snap.pinStop = nil
            for _, c in ipairs(conns) do c:Disconnect() end
            task.delay(1, function() -- depois de soltar, dá um tempo para não empurrar você
                for _, nc in ipairs(made) do nc:Destroy() end
            end)
        end
    end

    -- move cada assembly pela raiz: mesmo deslocamento/rotação em torno do centro do snapshot
    local function applyRigidReal(snap, off, rot, slice)
        local c = snap.center
        if snap.dirtySize then
            for _, d in ipairs(snap.parts) do
                if d.p.Parent then d.p.Size = d.size end
            end
            snap.dirtySize = false
        end
        snap.stretching = false
        snap.pinned = snap.pinned or {}
        for _, g in ipairs(snap.groups) do
            local r = g.root
            if r.Parent then
                local rel = g.cf.Position - c
                local pos = c + off + (rot and rot:VectorToWorldSpace(rel) or rel)
                if slice then
                    pos += slice.sd * (slice.mag * ((rel:Dot(slice.n) >= 0) and 1 or -1))
                end
                local cf = CFrame.new(pos) * (rot and (rot * g.cf.Rotation) or g.cf.Rotation)
                snap.pinned[g] = cf
                r.CFrame = cf
                r.AssemblyLinearVelocity = Vector3.zero
                r.AssemblyAngularVelocity = Vector3.zero
            end
        end
    end

    local function applyRigid(snap, k, off, rot, slice)
        if snap.real and snap.groups then
            return applyRigidReal(snap, off, rot, slice)
        end
        local c = snap.center
        for _, d in ipairs(snap.parts) do
            local p = d.p
            if p.Parent then
                local rel = d.cf.Position - c
                local pos = c + off + (rot and rot:VectorToWorldSpace(rel) or rel) * k
                if slice then
                    pos += slice.sd * (slice.mag * ((rel:Dot(slice.n) >= 0) and 1 or -1))
                end
                p.CFrame = CFrame.new(pos) * (rot and (rot * d.cf.Rotation) or d.cf.Rotation)
                if k ~= 1 or snap.dirtySize then p.Size = scaleSize(d.size, k) end
            end
        end
        snap.dirtySize = (k ~= 1)
    end

    -- estica tudo ao longo de dir (posições x s, eixo local mais alinhado x s, os outros x thin) e desloca por shift
    local function applyStretch(snap, dir, s, thin, shift)
        -- esticar é só VISUAL (como antes): enquanto dura, o pin não reaplica a pose nem checa desvio;
        -- o applyRigid seguinte devolve tamanho e pose pela raiz
        if snap.real and snap.groups then snap.stretching = true end
        local c = snap.center
        for _, d in ipairs(snap.parts) do
            local p = d.p
            if p.Parent then
                local rel = d.cf.Position - c
                local along = rel:Dot(dir)
                local newRel = dir * (along * s) + (rel - dir * along) * thin
                p.CFrame = CFrame.new(c + shift + newRel) * d.cf.Rotation

                local cf = d.cf
                local axes = { cf.RightVector, cf.UpVector, cf.LookVector }
                local best, bestV = 1, -1
                for i = 1, 3 do
                    local v = math.abs(axes[i]:Dot(dir))
                    if v > bestV then best, bestV = i, v end
                end
                local sz = d.size
                local comp = { sz.X, sz.Y, sz.Z }
                for i = 1, 3 do comp[i] = comp[i] * ((i == best) and s or thin) end
                p.Size = Vector3.new(clampSize(comp[1]), clampSize(comp[2]), clampSize(comp[3]))
                if snap.real and snap.groups then
                    p.AssemblyLinearVelocity = Vector3.zero
                    p.AssemblyAngularVelocity = Vector3.zero
                end
            end
        end
        snap.dirtySize = true
    end

    -- ----------------------------------------------------------
    -- VFX
    -- ----------------------------------------------------------
    local GHOST_COLORS = { Color3.fromRGB(0, 0, 0), Color3.fromRGB(0, 160, 255), Color3.fromRGB(255, 255, 255) }

    local function spawnVortex(pos, size)
        local core = Instance.new("Part")
        core.Name = "ErasureVortex"
        core.Size = Vector3.one
        core.Position = pos
        core.Anchored = true
        core.CanCollide = false
        core.CanQuery = false
        core.CanTouch = false
        core.Transparency = 1
        core.Parent = workspace
        Debris:AddItem(core, 2)
        local at = Instance.new("Attachment", core)
        local function emitter(color, sz, glow)
            local pe = Instance.new("ParticleEmitter", at)
            pe.Texture = "rbxassetid://14317181033"
            pe.Color = ColorSequence.new(color)
            pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, sz), NumberSequenceKeypoint.new(1, 0) })
            pe.Lifetime = NumberRange.new(0.5, 0.8)
            pe.Rate = 150
            pe.Speed = NumberRange.new(0, 2)
            pe.SpreadAngle = Vector2.new(180, 180)
            pe.RotSpeed = NumberRange.new(-100, 100)
            pe.Acceleration = Vector3.new(0, 5, 0)
            pe.ZOffset = 1
            if glow then
                pe.LightEmission = 1
                pe.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
            end
            task.delay(0.5, function() pe.Enabled = false end)
        end
        emitter(Color3.new(0, 0, 0), size, false)
        emitter(Color3.fromRGB(0, 150, 255), size * 0.6, true)
    end

    -- rastro do puxão: do lugar de origem até onde a coisa vai parar
    local function spawnStreak(a, b, thick)
        local len = (b - a).Magnitude
        if len < 0.5 then return end
        local mid = (a + b) / 2
        for i = 1, 2 do
            local p = Instance.new("Part")
            p.Anchored = true
            p.CanCollide = false
            p.CanQuery = false
            p.CanTouch = false
            p.CastShadow = false
            p.Material = Enum.Material.Neon
            p.Color = (i == 1) and Color3.fromRGB(0, 170, 255) or Color3.new(1, 1, 1)
            local t = (i == 1) and thick or thick * 0.4
            p.Size = Vector3.new(t, t, len)
            p.CFrame = CFrame.lookAt(mid, b)
            p.Transparency = 0.25
            p.Parent = workspace
            TweenService:Create(p, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                { Transparency = 1, Size = Vector3.new(0.05, 0.05, len) }):Play()
            Debris:AddItem(p, 0.3)
        end
    end

    -- cópias neon que piscam por ~1-2 frames em outro lugar (só em alvos pequenos)
    local function spawnGlitchGhosts(snap, amp)
        if #snap.parts > 12 then return end
        for _, d in ipairs(snap.parts) do
            local p = d.p
            if p.Parent and p.Transparency < 0.95 then
                local ok, g = pcall(function() return p:Clone() end)
                if ok and g then
                    for _, ch in ipairs(g:GetChildren()) do
                        if not ch:IsA("DataModelMesh") then ch:Destroy() end
                    end
                    g.Anchored = true
                    g.CanCollide = false
                    g.CanQuery = false
                    g.CanTouch = false
                    g.CastShadow = false
                    g.Material = Enum.Material.Neon
                    g.Color = GHOST_COLORS[rnd(1, #GHOST_COLORS)]
                    g.Transparency = 0.35 + rnd() * 0.3
                    if g:IsA("MeshPart") then pcall(function() g.TextureID = "" end) end
                    g.CFrame = p.CFrame + Vector3.new(rs(), rs(), rs()) * amp
                    g.Parent = workspace
                    Debris:AddItem(g, 0.07)
                end
            end
        end
    end

    -- ----------------------------------------------------------
    -- ANIMAÇÃO: APAGAR coisa (encolhe em torno do centro + vórtice)
    -- ----------------------------------------------------------
    local function eraseAnim(snap)
        spawnVortex(snap.center, math.clamp(snap.radius * 1.2, 3, 14))

        local hl = Instance.new("Highlight")
        hl.Name = "TheHandEraseHighlight"
        hl.OutlineColor = Color3.new(0, 0, 0)
        hl.FillColor = Color3.fromRGB(0, 80, 200)
        hl.FillTransparency = 0.5
        hl.OutlineTransparency = 0.5
        hl.Adornee = snap.root
        hl.Parent = snap.root

        for _, d in ipairs(snap.parts) do
            local p = d.p
            if p.Parent then
                p.Anchored = true
                p.CanCollide = false
                p.CanQuery = false
                p.CanTouch = false
            end
        end
        for _, e in ipairs(snap.extras) do
            if e[1].Parent then pcall(function() e[1][e[2]] = e[4] end) end
        end

        local t0 = os.clock()
        while true do
            local a = math.clamp((os.clock() - t0) / VCFG.ShrinkTime, 0, 1)
            applyRigid(snap, math.max(0.03, 1 - a * a), Vector3.zero, nil, nil)
            for _, d in ipairs(snap.parts) do
                if d.p.Parent then d.p.Transparency = d.tr + (1 - d.tr) * a end
            end
            if a >= 1 then break end
            RunService.RenderStepped:Wait()
        end
        for _, d in ipairs(snap.parts) do
            if d.p.Parent then d.p.Transparency = 1 end
        end
        hl:Destroy()
    end

    -- ----------------------------------------------------------
    -- ANIMAÇÃO: PUXAR coisa
    --   1) tremida bagunçada (passos irregulares de 1-3 frames, deslocamento + rotação + fatias desalinhadas + cópias neon)
    --   2) UM frame esticada ao longo do puxão, a meio caminho, com rastro
    --   3) chega no destino com um recuo curto e poeira
    -- ----------------------------------------------------------
    local function pullAnim(snap, destCenter)
        local c0 = snap.center
        local delta = destCenter - c0
        local dist = delta.Magnitude
        if dist < 0.5 then return end
        local dir = delta.Unit

        for _, d in ipairs(snap.parts) do
            local p = d.p
            if p.Parent then
                if not snap.real then p.Anchored = true end -- real: continua solta, senão não replica
                p.CanCollide = false
                p.CanTouch = false
            end
        end
        if snap.real and snap.groups then pinStart(snap) end

        local hl = Instance.new("Highlight")
        hl.Name = "TheHandPullGlitch"
        hl.OutlineColor = Color3.new(1, 1, 1)
        hl.FillColor = Color3.fromRGB(0, 120, 255)
        hl.FillTransparency = 0.6
        hl.OutlineTransparency = 0.2
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Adornee = snap.root
        hl.Parent = snap.root

        sfx(ASSETS.ERASE_SOUND, 1.2, 0.7)

        -- FASE 1: tremida bagunçada
        local t0 = os.clock()
        local nextTick = 0
        while true do
            local now = os.clock()
            local el = now - t0
            if el >= VCFG.JitterTime or snap.aborted then break end
            if now >= nextTick then
                nextTick = now + rnd(1, 3) / 60
                local ramp = el / VCFG.JitterTime
                local amp = VCFG.JitterAmp * math.clamp(snap.radius * 2, 1.5, 10) * (0.35 + 0.65 * ramp)
                local off = Vector3.new(rs(), rs() * 0.7, rs()) * amp
                local ang = 3 + 11 * ramp
                local rot = CFrame.Angles(rad(rs() * ang), rad(rs() * ang), rad(rs() * ang))
                if rnd() < 0.2 then off, rot = Vector3.zero, CFrame.new() end -- "pulo" de volta ao lugar: dá o tranco
                local slice
                if #snap.parts > 1 and rnd() < 0.55 then
                    local n = Vector3.new(rs(), rs(), rs())
                    if n.Magnitude < 0.1 then n = Vector3.yAxis end
                    local sd = Vector3.new(rs(), rs(), rs())
                    if sd.Magnitude < 0.1 then sd = Vector3.xAxis end
                    slice = { n = n.Unit, sd = sd.Unit, mag = amp * 0.9 }
                end
                applyRigid(snap, 1, off, rot, slice)
                hl.FillColor = GHOST_COLORS[rnd(1, #GHOST_COLORS)]
                hl.FillTransparency = 0.3 + rnd() * 0.6
                if rnd() < 0.6 then spawnGlitchGhosts(snap, amp) end
            end
            RunService.RenderStepped:Wait()
        end

        -- antes do teleporte: sem ownership o puxão não replicaria
        if snap.real and snap.groups and not ownsAll(snap) then
            degradeToVisual(snap, nil, "você ainda não é o dono da física depois da tremida")
        end

        local function bail()
            hl:Destroy()
            pinStop(snap)
            pcall(snap.restore)
        end
        if snap.aborted then return bail() end

        -- FASE 2: um frame esticada e já a caminho
        local maxDim = math.max(snap.extent.X, snap.extent.Y, snap.extent.Z, 0.1)
        local s = math.min(VCFG.StretchFactor, 1800 / maxDim)
        local thick = math.clamp(snap.radius * 0.8, 0.4, 3)
        sfx(ASSETS.ERASE_SOUND, 1.4, 1.8)
        spawnStreak(c0, destCenter, thick)
        for _ = 1, math.max(1, VCFG.StretchFrames) do
            applyStretch(snap, dir, s, VCFG.StretchThin, dir * (dist * 0.4))
            RunService.RenderStepped:Wait()
        end
        if snap.aborted then return bail() end

        -- FASE 3: chegou (recuo curto passando um pouco do ponto e assentando)
        applyRigid(snap, 1, delta, nil, nil) -- também devolve o tamanho original
        dustBurst(destCenter, 3)
        hitShake(0.22, 1.0)
        hl:Destroy()
        local ov = math.min(1.6, dist * 0.1)
        local st = os.clock()
        while true do
            local a = math.clamp((os.clock() - st) / VCFG.SettleTime, 0, 1)
            applyRigid(snap, 1, delta + dir * (ov * (1 - a) * (1 - a)), nil, nil)
            if a >= 1 or snap.aborted then break end
            RunService.RenderStepped:Wait()
        end
        if snap.aborted then return bail() end
        applyRigid(snap, 1, delta, nil, nil)

        -- real: segura a pose final por um tempo (reaplicando a cada passo) para assentar e replicar antes de soltar a física
        if snap.real then
            local th = os.clock()
            while snap.real and os.clock() - th < VCFG.RealPullHold do
                RunService.Heartbeat:Wait()
            end
        end
        if snap.aborted then return bail() end
        pinStop(snap)

        local keep = VCFG.PullKeepAnchored and not snap.isChar and not snap.real
        for _, d in ipairs(snap.parts) do
            local p = d.p
            if p.Parent then
                p.CanCollide = d.cc
                p.CanTouch = d.ct
                p.Anchored = keep and true or d.anchored
            end
        end

        -- diagnóstico do puxão real: se o servidor devolveu a coisa, você não era o dono da física
        if snap.real then
            task.delay(0.6, function()
                local d1 = snap.parts[1]
                if not (d1 and d1.p.Parent) then return end
                local expected = d1.cf.Position + delta
                local cur = d1.p.Position
                local h = Vector3.new(cur.X - expected.X, 0, cur.Z - expected.Z).Magnitude
                if h > 4 then
                    warn("[TheHand][Variants] o servidor devolveu a coisa (" .. string.format("%.1f", h)
                        .. " studs de erro): sem ownership, o puxão ficou só visual pra você")
                else
                    print("[TheHand][Variants] puxão real: a coisa ficou no destino")
                end
            end)
        end
    end

    -- ----------------------------------------------------------
    -- GOLPE em comum (voo do Stand, pose, trail, som, hit, retorno). Só muda o que acontece no hit.
    -- cfg = { frames = pose, getDest = function() -> CFrame do Stand, onHit = function(sRoot) }
    -- ----------------------------------------------------------
    local function noTarget()
        Falar("kuso", true)
        sfx("rbxassetid://110528754168298", 1.5, 1)
        lockAbility("Erase")
        lastUsed["Erase"] = tick()
        showCooldownOnButton(eraseBtn, "Erase")
        RangeArea.flash = 1
    end

    local function runStrike(cfg)
        local stand = currentStand
        local sHum = stand and stand:FindFirstChildOfClass("Humanoid")
        local sRoot = stand and stand:FindFirstChild("HumanoidRootPart")
        local charRoot = character and character:FindFirstChild("HumanoidRootPart")
        if not (sHum and sRoot and charRoot) then
            isAttacking = false
            return
        end

        local stopTrail
        local ok, err = pcall(function()
            if idleTrack and idleTrack.IsPlaying then idleTrack:Stop(0.05) end
            if walkTrack and walkTrack.IsPlaying then walkTrack:Stop(0.05) end
            if runTrack and runTrack.IsPlaying then runTrack:Stop(0.05) end
            for _, tr in ipairs(sHum:GetPlayingAnimationTracks()) do
                pcall(function() tr:Stop(0.05) end)
            end
            HandPose.start(stand, cfg.frames, 1)

            local destCF = cfg.getDest()
            local flightDur = math.clamp((destCF.Position - sRoot.Position).Magnitude / 90, 0.25, 0.45)
            dustBurst(sRoot.Position, 3)
            standFlight(stand, sRoot, destCF, flightDur, easeOutQuad, 3, 4)
            dustBurst(sRoot.Position, 4)

            local sRightHand = findRightHand(stand)
            stopTrail = sRightHand and startBlockTrail(sRightHand) or nil
            sfx(ASSETS.ERASE_SOUND, 2, 1)

            task.wait(math.max(0, (HandPose.t0 + HAND_HIT_T) - os.clock()))
            if not (isStandActive and currentStand == stand) then return end
            cfg.onHit(sRoot)

            task.wait(math.max(0, (HandPose.t0 + (HAND_POSE.TotalDuration - 0.35)) - os.clock()))
            if not (isStandActive and currentStand == stand) then return end
            if stopTrail then stopTrail() stopTrail = nil end

            dustBurst(sRoot.Position, 3)
            standFlight(stand, sRoot, function()
                local r = character and character:FindFirstChild("HumanoidRootPart") or charRoot
                return r.CFrame * CFrame.new(STAND_OFFSET)
            end, 0.35, easeOutBack, 2, -3)
            HandPose.stop(HAND_POSE.FadeOut)
            idleTrack = playAnim(sHum, ASSETS.STAND_IDLE, 1, true, Enum.AnimationPriority.Idle)
        end)

        -- caminho único de saída (normal, abortado ou com erro)
        if stopTrail then pcall(stopTrail) end
        if not ok then
            warn("[TheHand][Variants] erro no golpe: " .. tostring(err))
            pcall(HandPose.stop, HAND_POSE.FadeOut)
        end
        lastUsed["Erase"] = tick()
        isAttacking = false
        showCooldownOnButton(eraseBtn, "Erase")
    end

    -- pose do PUXAR: prepara e varre como o corte horizontal, mas no fim o braço é puxado pro peito
    local PULL_FRAMES = hpBuildVariant({
        HAND_ERASE_FRAMES[4], -- preparação (igual ao corte horizontal)
        HAND_ERASE_FRAMES[5], -- varrida (o corte do espaço)
        { t = 0.94, crouch = 0.38,
          waist = V3d(-14, 30, 0), neck = V3d(6, -22, 0),
          rsh = V3d(58, 0, -30),   rel = V3d(85, 0, 0),   rwr = V3d(-20, 0, 0),
          lsh = V3d(-30, 0, -50),  lel = V3d(30, 0, 0),   lwr = V3d(10, 0, 0),
          rh = V3d(-30, 0, 10),    rk = V3d(-15, 0, 0),
          lh = V3d(42, 0, -8),     lk = V3d(-50, 0, 0) },
        { t = 1.18, crouch = 0.32,
          waist = V3d(-8, 14, 0),  neck = V3d(4, -10, 0),
          rsh = V3d(40, 0, -18),   rel = V3d(100, 0, 0),  rwr = V3d(-12, 0, 0),
          lsh = V3d(-24, 0, -44),  lel = V3d(30, 0, 0),   lwr = V3d(10, 0, 0),
          rh = V3d(-28, 0, 10),    rk = V3d(-15, 0, 0),
          lh = V3d(40, 0, -8),     lk = V3d(-48, 0, 0) },
    })

    -- ----------------------------------------------------------
    -- VARIANT 2: PUXAR
    -- ----------------------------------------------------------
    -- Só dá pra mover DE VERDADE (replicando pra todos) o que o seu cliente simula:
    -- coisa solta de verdade (a RAIZ da assembly não pode ser ancorada, nem por solda com algo ancorado).
    -- Personagem de outro jogador = o dono da física é o cliente dele.
    -- O ownership NÃO barra aqui: ele pode chegar durante a tremida; é checado de novo antes do teleporte.
    local function canPullForReal(snap)
        if not VCFG.RealPull then return false, "RealPull desligado no VCFG" end
        if snap.isChar and Players:GetPlayerFromCharacter(snap.root) then
            return false, "personagem de outro jogador (a física dele é do cliente dele)"
        end
        for _, d in ipairs(snap.parts) do
            local p = d.p
            local r = p.Parent and p.AssemblyRootPart
            if not r then return false, "parte sem assembly" end
            if r.Anchored then
                return false, p.Anchored and "tem parte ancorada (só o servidor move)"
                    or "está soldada a algo ancorado (só o servidor move)"
            end
        end
        local groups = buildGroups(snap)
        if #groups == 0 then return false, "sem assembly solta" end
        if #groups > VCFG.RealPullMaxAssemblies then
            return false, "assemblies demais (" .. #groups .. ")"
        end
        snap.groups = groups
        if type(isnetworkowner) == "function" then
            local own = 0
            for _, g in ipairs(groups) do
                local ok, o = pcall(isnetworkowner, g.root)
                if ok and o then own += 1 end
            end
            print("[TheHand][Variants] ownership agora: " .. own .. "/" .. #groups .. " assemblies")
        end
        return true
    end

    -- tenta o alvo mirado; se o Model tem parte ancorada, tenta só a assembly solta da parte mirada
    local function resolveRealSnap(snap, inst, root)
        local real, why = canPullForReal(snap)
        if not real and VCFG.PullAssemblyFallback and inst and inst:IsA("BasePart") and not snap.isChar and root ~= inst then
            local asnap = captureAssembly(inst)
            if asnap then
                local r2 = canPullForReal(asnap)
                if r2 then
                    print("[TheHand][Variants] Model não é solto (" .. tostring(why) .. "): usando só a assembly solta da parte mirada")
                    return asnap, true, nil
                end
            end
        end
        return snap, real, why
    end

    -- pede raio de simulação e espera até OwnerWait para virar dono da física
    local function waitOwnership(snap)
        if type(isnetworkowner) ~= "function" then return true end
        claimSimulation()
        local t0 = os.clock()
        while not ownsAll(snap) and os.clock() - t0 < VCFG.OwnerWait do
            claimSimulation()
            RunService.Heartbeat:Wait()
        end
        return ownsAll(snap)
    end
    EV.canPullForReal, EV.waitOwnership = canPullForReal, waitOwnership

    local function pullDestination(snap, charRoot)
        local cp, tp = charRoot.Position, snap.center
        local off = tp - cp
        local stop = VCFG.PullStopDist + snap.radius
        if off.Magnitude <= stop + 1 then return nil end -- já está perto demais
        return cp + off.Unit * stop
    end

    function EV.performPull()
        if not canUseStrict("Erase") then return end
        if not isStandActive or not currentStand or isAttacking then return end
        local charRoot = character and character:FindFirstChild("HumanoidRootPart")
        if not charRoot then return end

        local root, _, inst = pickTarget(true)
        local snap = root and captureTarget(root, inst)
        if not snap then return noTarget() end

        claimSimulation()
        local real, why
        snap, real, why = resolveRealSnap(snap, inst, root)
        if not real and not VCFG.AllowVisualPull then
            print("[TheHand][Variants] não dá pra puxar: " .. tostring(why))
            return noTarget()
        end
        local dest = pullDestination(snap, charRoot)
        if not dest then return noTarget() end
        snap.real = real
        if not real then print("[TheHand][Variants] puxão só VISUAL (local): " .. tostring(why)) end

        -- tenta virar dono da física antes de golpear; sem ownership não puxa
        if real and not waitOwnership(snap) then
            print("[TheHand][Variants] não dá pra puxar: você não é o dono da física dessa coisa")
            if not VCFG.AllowVisualPull then return noTarget() end
            snap.real = false
        end

        lockAbility("Erase")
        isAttacking = true
        Falar("pull", true)

        runStrike({
            frames = PULL_FRAMES,
            getDest = function()
                local cp, tp = charRoot.Position, snap.center
                local flat = Vector3.new(tp.X - cp.X, 0, tp.Z - cp.Z)
                local dir = flat.Magnitude > 0.1 and flat.Unit or charRoot.CFrame.LookVector
                local pos = cp + dir * VCFG.PullStandReach + Vector3.new(0, ERASE_RANGE.StandHeight, 0)
                local look = Vector3.new(tp.X, pos.Y, tp.Z)
                if (look - pos).Magnitude < 0.1 then look = pos + dir end
                return CFrame.lookAt(pos, look)
            end,
            onHit = function(sRoot)
                if not (snap.root and snap.root.Parent) then
                    RangeArea.flash = 1
                    Falar("kuso", true)
                    return
                end
                hitShake(0.3, 1.4)
                negativeFlash()
                Falar("pull_hit", true)
                pushHistory(snap, VCFG.PullRestoreAfter)
                task.spawn(function()
                    local ok, e = pcall(pullAnim, snap, dest)
                    if not ok then
                        warn("[TheHand][Variants] erro ao puxar: " .. tostring(e))
                        pcall(snap.restore)
                    end
                end)
            end,
        })
    end

    -- chamado pelo botão Erase: despacha para a variant escolhida
    function EV.perform()
        if EV.variant == 2 then return EV.performPull() end
        return performErase()
    end

    -- ----------------------------------------------------------
    -- ----------------------------------------------------------
    -- CONTORNO DA MIRA
    -- ----------------------------------------------------------
    local previewFolder = Instance.new("Folder")
    previewFolder.Name = "TheHandAimPreview"
    previewFolder.Parent = workspace
    -- Highlight sem Adornee destaca o próprio Parent: por isso fica dentro de uma pasta vazia
    local preview = Instance.new("Highlight")
    preview.Name = "AimPreview"
    preview.FillTransparency = 1
    preview.OutlineTransparency = 0
    preview.DepthMode = Enum.HighlightDepthMode.Occluded -- não aparece através das coisas
    preview.OutlineColor = Color3.new(0, 0, 0)
    preview.Enabled = false
    preview.Parent = previewFolder

    -- crosshair no centro exato da tela (ScreenGui próprio com IgnoreGuiInset: bate com o raio da mira)
    local crossGui = Instance.new("ScreenGui")
    crossGui.Name = "TheHandCrosshair"
    crossGui.ResetOnSpawn = false
    crossGui.IgnoreGuiInset = true
    crossGui.DisplayOrder = 998
    crossGui.Parent = player.PlayerGui
    local crossRing = Instance.new("Frame")
    crossRing.Name = "Ring"
    crossRing.AnchorPoint = Vector2.new(0.5, 0.5)
    crossRing.Position = UDim2.fromScale(0.5, 0.5)
    crossRing.Size = UDim2.fromOffset(22, 22)
    crossRing.BackgroundTransparency = 1
    crossRing.Visible = false
    crossRing.Parent = crossGui
    local crossDot = Instance.new("Frame")
    crossDot.Name = "Dot"
    crossDot.AnchorPoint = Vector2.new(0.5, 0.5)
    crossDot.Position = UDim2.fromScale(0.5, 0.5)
    crossDot.Size = UDim2.fromOffset(4, 4)
    crossDot.BackgroundColor3 = Color3.new(1, 1, 1)
    crossDot.BorderSizePixel = 0
    crossDot.Parent = crossRing
    Instance.new("UICorner", crossDot).CornerRadius = UDim.new(1, 0)

    local function setVariant(i)
        EV.variant = i
        local v = VARIANTS[i]
        eraseStroke.Color = v.color
        eraseGlow.Color = v.color
        HUD.onVariant(v)
        if i == 1 then
            preview.Adornee = nil
            preview.Enabled = false
        end
    end

    function EV.setSwitchVisible(on)
        EV.switchShown = on
        if not on then
            preview.Adornee = nil
            preview.Enabled = false
        end
    end

    -- ciclo de variant exposto pro duplo clique do eraseBtn
    EV._variants = VARIANTS
    function EV.cycleVariant()
        if isAttacking then return end
        setVariant(EV.variant % #VARIANTS + 1)
    end

    local acc = 0
    EV.previewConn = RunService.Heartbeat:Connect(function(dt)
        acc += dt
        if acc < 0.08 then return end
        acc = 0
        local root, hitInst
        crossRing.Visible = isStandActive and EV.variant ~= 1
        if isStandActive and not isAttacking and EV.variant ~= 1 and hum and hum.Health > 0 then
            local ok, r, _, hi = pcall(pickTarget, true)
            if ok then root, hitInst = r, hi end
        end
        -- ponto branco = parado | ciano = dá pra mover | vermelho = ancorado ou personagem de jogador | âmbar = solto, mas sem ownership agora
        local dotColor = Color3.new(1, 1, 1) -- branco (parado, sem alvo)
        local canPull = false
        if hitInst then
            local aroot = hitInst.AssemblyRootPart
            local hm = humanoidModelOf(hitInst)
            if not aroot or aroot.Anchored or (hm and Players:GetPlayerFromCharacter(hm)) then
                dotColor = Color3.fromRGB(255, 40, 40)
                canPull = false
            elseif type(isnetworkowner) == "function" then
                local okk, own = pcall(isnetworkowner, aroot)
                if okk and not own then
                    dotColor = Color3.fromRGB(255, 175, 0)
                    canPull = false
                else
                    canPull = true
                end
            else
                canPull = true
            end
        end
        if canPull then dotColor = Color3.fromRGB(0, 255, 255) end -- ciano = dá pra puxar
        crossDot.BackgroundColor3 = dotColor
        -- highlight preto removido: o contorno da mira fica sempre desligado
        preview.Adornee = nil
        preview.Enabled = false
    end)

    function EV.cleanup(destroy)
        EV.setSwitchVisible(false)
        if destroy then
            if EV.previewConn then EV.previewConn:Disconnect() EV.previewConn = nil end
            pcall(function() previewFolder:Destroy() end)
            pcall(function() crossGui:Destroy() end)
        end
    end

    setVariant(1)
    print("[TheHand][Variants] carregado: ALVO / APAGAR / PUXAR | executor: isnetworkowner="
        .. tostring(type(isnetworkowner) == "function") .. " sethiddenproperty=" .. tostring(type(sethiddenproperty) == "function"))
end, function(e)
    warn("[TheHand][Variants] falhou ao iniciar: " .. tostring(e) .. "\n" .. debug.traceback())
end)

-- ============================================================
-- EFEITO DE PULSAÇÃO NO BOTÃO STAND
-- ============================================================
local standPulseConnection = nil

local function startStandPulse()
    if standPulseConnection then 
        standPulseConnection:Disconnect() 
    end
    
    standPulseConnection = RunService.Heartbeat:Connect(function()
        if not isStandActive then
            if standPulseConnection then
                standPulseConnection:Disconnect()
                standPulseConnection = nil
            end
            return
        end
        
        local wave = math.abs(math.sin(tick() * 3))
        actGlow.Thickness = 2 + wave * 4
        actGlow.Transparency = 0.15 + wave * 0.45
    end)
end

-- ═══════════════════════════════════════════
-- 🌌 SISTEMA VFX DE SPAWN TEMPORAL
-- ═══════════════════════════════════════════

local SPAWN_VFX = {
    DistortionSphere = {
        InitialSize = Vector3.new(35, 35, 35),
        FinalSize = Vector3.new(0.01, 0.01, 0.01),
        Transparency = 0.99,                -- mais transparente que antes (era 0.985)
        Reflectance = 0,                    -- 0 a 1: brilho de espelho na superfície
        ShellScales = {1, 0.85, 0.7},       -- cascas Glass concêntricas: cada uma soma refração. {1} = só uma casca
        Material = Enum.Material.Glass,
        Color = Color3.fromRGB(100, 180, 255),
        Duration = 0.6,
        EasingStyle = Enum.EasingStyle.Exponential,
        EasingDirection = Enum.EasingDirection.In,
    },
}

-- Esfera de distorção com material Glass (várias cascas concêntricas somam a refração)
local function createDistortionSphere(position)
    local cfg = SPAWN_VFX.DistortionSphere
    local tweenInfo = TweenInfo.new(cfg.Duration, cfg.EasingStyle, cfg.EasingDirection)
    local main

    for i, scale in ipairs(cfg.ShellScales) do
        local shell = Instance.new("Part")
        shell.Name = "TemporalDistortion"
        shell.Shape = Enum.PartType.Ball
        shell.Size = cfg.InitialSize * scale
        shell.Position = position
        shell.Anchored = true
        shell.CanCollide = false
        shell.CanQuery = false
        shell.CanTouch = false
        shell.Material = cfg.Material
        shell.Color = cfg.Color
        shell.Transparency = cfg.Transparency
        shell.Reflectance = cfg.Reflectance
        shell.CastShadow = false
        shell.Parent = workspace

        TweenService:Create(shell, tweenInfo, {Size = cfg.FinalSize * scale, Transparency = 1}):Play()
        Debris:AddItem(shell, cfg.Duration + 0.1)
        if i == 1 then main = shell end
    end
    if not main then return end

    -- PointLight dentro da esfera para brilho azul
    local pointLight = Instance.new("PointLight")
    pointLight.Brightness = 0
    pointLight.Range = 35
    pointLight.Color = Color3.fromRGB(100, 180, 255)
    pointLight.Parent = main

    -- SurfaceLight na borda para glow
    local surfaceLight = Instance.new("SurfaceLight")
    surfaceLight.Brightness = 0.2
    surfaceLight.Range = 30
    surfaceLight.Color = Color3.fromRGB(0, 120, 255)
    surfaceLight.Face = Enum.NormalId.Front
    surfaceLight.Parent = main

    TweenService:Create(pointLight, tweenInfo, {Brightness = 8}):Play()
end

-- Camera Shake Premium (bem suave e polido)
local function cameraShakePremium(duration, intensity)
    if not hum then return end
    
    local start = tick()
    local connection
    
    connection = RunService.RenderStepped:Connect(function()
        local elapsed = tick() - start
        
        if elapsed < duration then
            -- Fade out suave da intensidade
            local progress = elapsed / duration
            local currentIntensity = intensity * (1 - progress) * (1 - progress)
            
            -- Movimento orgânico usando seno/coseno
            local rx = math.sin(elapsed * 20) * currentIntensity * 0.4
            local ry = math.cos(elapsed * 17) * currentIntensity * 0.3
            local rz = math.sin(elapsed * 23) * currentIntensity * 0.25
            
            hum.CameraOffset = Vector3.new(rx, ry, rz)
        else
            -- Reset suave no final
            hum.CameraOffset = Vector3.new(0, 0, 0)
            connection:Disconnect()
        end
    end)
end

-- Função principal
local function spawnTemporalVFX()
    if not character or not character:FindFirstChild("HumanoidRootPart") then return end
    
    local charRoot = character.HumanoidRootPart
    local spawnPosition = charRoot.CFrame * CFrame.new(STAND_OFFSET)
    local spawnPos = spawnPosition.Position
    
    -- 1. Esfera de vidro gigante
    createDistortionSphere(spawnPos)
    
    -- 2. Camera shake premium
    cameraShakePremium(0.6, 2.0)
end

print("✅ VFX de Spawn carregado!")

local firstActivation = true   

-- ==================== FAIXAS DA CUTSCENE (ENTRADA E SAÍDA COM TWEEN) ====================
local CUTSCENE_BANDS = {
    HeightScale = 0.14,                       -- altura de cada faixa (fração da tela)
    Color = Color3.fromRGB(0, 0, 0),
    EnterTime = 0.35,
    EnterStyle = Enum.EasingStyle.Quint,
    ExitTime = 0.45,
    ExitStyle = Enum.EasingStyle.Quint,
    SafetyLifetime = 20,                      -- remove a GUI sozinha se a cutscene quebrar no meio
}

local function createCutsceneBands()
    local cfg = CUTSCENE_BANDS
    local gui = Instance.new("ScreenGui")
    gui.Name = "TheHandCutsceneBands"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true                 -- cobre a tela toda, inclusive o notch no celular
    pcall(function() gui.ScreenInsets = Enum.ScreenInsets.None end)
    gui.DisplayOrder = 1000
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = player:WaitForChild("PlayerGui")
    Debris:AddItem(gui, cfg.SafetyLifetime)

    local function makeBand(name, hiddenPos, shownPos)
        local band = Instance.new("Frame")
        band.Name = name
        band.AnchorPoint = Vector2.new(0, 0)
        band.Size = UDim2.new(1, 0, cfg.HeightScale, 2)
        band.Position = hiddenPos
        band.BackgroundColor3 = cfg.Color
        band.BorderSizePixel = 0
        band.ZIndex = 1400
        band.Parent = gui
        return band, shownPos
    end

    local h = cfg.HeightScale
    local topHidden, topShown = UDim2.new(0, 0, -h, -2), UDim2.new(0, 0, 0, 0)
    local botHidden, botShown = UDim2.new(0, 0, 1, 0),   UDim2.new(0, 0, 1 - h, -2)
    local top = makeBand("TopBand", topHidden, topShown)
    local bottom = makeBand("BottomBand", botHidden, botShown)

    local enterInfo = TweenInfo.new(cfg.EnterTime, cfg.EnterStyle, Enum.EasingDirection.Out)
    TweenService:Create(top, enterInfo, {Position = topShown}):Play()
    TweenService:Create(bottom, enterInfo, {Position = botShown}):Play()

    local exiting = false
    local handle = {}
    function handle.Exit()
        if exiting then return end
        exiting = true
        if not gui.Parent then return end
        local exitInfo = TweenInfo.new(cfg.ExitTime, cfg.ExitStyle, Enum.EasingDirection.In)
        TweenService:Create(top, exitInfo, {Position = topHidden}):Play()
        local t = TweenService:Create(bottom, exitInfo, {Position = botHidden})
        t.Completed:Once(function() gui:Destroy() end)
        t:Play()
    end
    return handle
end

-- ==================== CUTSCENE OKUYASU - THE HAND (CINEMÁTICA ESTILO ANIME) ====================
-- Sequência medida frame a frame (0.1s) no vídeo de referência: rosto/olhos do Okuyasu -> sorriso + Stand aparece ->
-- palma vindo na câmera -> macro -> pulseira -> costas da mão -> olhos do Stand -> tilt no corpo -> punho -> palma
-- com rastros -> pull-back -> Okuyasu entra -> plano heroico com linhas radiais -> volta pro gameplay.
-- Sem nenhum ID de animação: o Stand usa a pose procedural (HandPose) e o player só inclina a cabeça.
local function playOkuyasuCutscene()
    if not character or not character:FindFirstChild("HumanoidRootPart") or not character:FindFirstChild("Head") then return end

    local root = character.HumanoidRootPart
    local head = character.Head
    local camera = workspace.CurrentCamera
    if not camera or not hum then return end

    local Lighting = game:GetService("Lighting")
    local standModel = currentStand
    local sRoot = standModel and standModel:FindFirstChild("HumanoidRootPart")
    local rad, sin, cos, clamp = math.rad, math.sin, math.cos, math.clamp
    local up = Vector3.new(0, 1, 0)

    isAttacking = true

    -- ==================== CONGELA O PLAYER ====================
    hum.WalkSpeed = 0
    hum.JumpPower = 0
    hum.AutoRotate = false
    local animate = character:FindFirstChild("Animate")
    if animate then animate.Disabled = true end
    for _, tr in ipairs(hum:GetPlayingAnimationTracks()) do
        pcall(function() tr:Stop(0) end)
    end

    -- ==================== SALVA CÂMERA ====================
    local originalCameraType = camera.CameraType
    local originalCameraSubject = camera.CameraSubject
    local originalFOV = camera.FieldOfView
    camera.CameraType = Enum.CameraType.Scriptable

    -- ==================== FAIXAS CINEMA ====================
    local cutsceneBands = createCutsceneBands()

    -- ==================== ESCALAS (câmera se adapta ao tamanho dos rigs) ====================
    local pScale, sScale = 1, 1
    pcall(function() pScale = clamp(character:GetExtentsSize().Y / 5.4, 0.6, 3) end)
    pcall(function() if standModel then sScale = clamp(standModel:GetExtentsSize().Y / 5.4, 0.6, 4) end end)

    local fwd = root.CFrame.LookVector
    local rgt = root.CFrame.RightVector
    local sBase = sRoot and sRoot.CFrame or (root.CFrame * CFrame.new(STAND_OFFSET))
    local sFwd, sRgt = fwd, rgt -- câmera usa o referencial do player (o Stand se move e gira)

    local function standPoint(name, fallback)
        local p = standModel and standModel:FindFirstChild(name, true)
        if p and p:IsA("BasePart") then return p.Position end
        return sBase:PointToWorldSpace(fallback)
    end

    local function lerp(a, b, t) return a + (b - a) * t end
    local function smooth(a) return a * a * (3 - 2 * a) end

    -- ==================== SOM ====================
    local function playSfx(id, vol, speed)
        local s = Instance.new("Sound")
        s.SoundId = id
        s.Volume = vol or 1
        s.PlaybackSpeed = speed or 1
        s.Parent = head
        s:Play()
        Debris:AddItem(s, 5)
    end
    playSfx("rbxassetid://5375544504", 0.3, 1)

    -- ==================== GUI DE EFEITOS (linhas de velocidade + flash) ====================
    local fxGui = Instance.new("ScreenGui")
    fxGui.Name = "TheHandCutsceneFX"
    fxGui.ResetOnSpawn = false
    fxGui.IgnoreGuiInset = true
    fxGui.DisplayOrder = 900
    fxGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    fxGui.Parent = player:WaitForChild("PlayerGui")
    Debris:AddItem(fxGui, 20)

    local linesHolder = Instance.new("Frame")
    linesHolder.BackgroundTransparency = 1
    linesHolder.Size = UDim2.fromScale(1, 1)
    linesHolder.ClipsDescendants = true
    linesHolder.ZIndex = 1
    linesHolder.Parent = fxGui

    local flash = Instance.new("Frame")
    flash.Size = UDim2.new(1, 120, 1, 120)
    flash.Position = UDim2.new(0, -60, 0, -60)
    flash.BorderSizePixel = 0
    flash.BackgroundColor3 = Color3.new(0, 0, 0)
    flash.BackgroundTransparency = 0
    flash.ZIndex = 20
    flash.Parent = fxGui

    local function flashCut(color, strength, dur)
        flash.BackgroundColor3 = color
        flash.BackgroundTransparency = 1 - strength
        TweenService:Create(flash, TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            { BackgroundTransparency = 1 }):Play()
    end

    local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
    local PAL_GREY     = { Color3.fromRGB(25, 25, 30), Color3.fromRGB(110, 110, 120), Color3.fromRGB(235, 235, 240) }
    local PAL_GREYBLUE = { Color3.fromRGB(25, 25, 30), Color3.fromRGB(120, 120, 130), Color3.fromRGB(240, 240, 245), Color3.fromRGB(110, 210, 255) }
    local PAL_CYAN     = { Color3.fromRGB(90, 220, 255), Color3.fromRGB(170, 240, 255), Color3.fromRGB(255, 255, 255) }
    local PAL_HERO  = { Color3.fromRGB(10, 20, 120), Color3.fromRGB(70, 150, 255), Color3.fromRGB(190, 240, 255), Color3.fromRGB(255, 220, 90) }

    local lineFrames, lineMode, linePalette = {}, nil, nil
    local function setLines(mode, palette)
        for _, f in ipairs(lineFrames) do f:Destroy() end
        table.clear(lineFrames)
        lineMode, linePalette = mode, palette
        if not mode then return end
        for _ = 1, (mode == "radial") and 56 or 40 do
            local f = Instance.new("Frame")
            f.BorderSizePixel = 0
            f.AnchorPoint = Vector2.new(0.5, 0.5)
            f.ZIndex = 1
            f.Parent = linesHolder
            if mode == "radial" then
                local g = Instance.new("UIGradient")
                g.Rotation = 90 -- topo (ponta de fora) visível, base (centro) some
                g.Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
                g.Parent = f
            end
            table.insert(lineFrames, f)
        end
    end

    -- "boil" das linhas: reposiciona a cada ~0.05s, como no anime
    local function boilLines()
        if not lineMode then return end
        local vp = camera.ViewportSize
        local diag = vp.Magnitude
        for _, f in ipairs(lineFrames) do
            f.BackgroundColor3 = linePalette[math.random(#linePalette)]
            f.BackgroundTransparency = 0.12 + math.random() * 0.4
            if lineMode == "vertical" then
                f.Rotation = 0
                f.Size = UDim2.fromOffset(math.random(2, 12), vp.Y * (0.55 + math.random() * 0.6))
                f.Position = UDim2.fromOffset(math.random() * vp.X, vp.Y * (0.5 + (math.random() - 0.5) * 0.35))
            elseif lineMode == "horizontal" then
                f.Rotation = 0
                f.Size = UDim2.fromOffset(vp.X * (0.15 + math.random() * 0.45), math.random(3, 14))
                f.Position = UDim2.fromOffset(math.random() * vp.X, math.random() * vp.Y)
            else
                local ang = math.random() * math.pi * 2
                local r = diag * (0.2 + math.random() * 0.2)
                local len = diag * (0.2 + math.random() * 0.4)
                local mid = r + len / 2
                f.Size = UDim2.fromOffset(math.random(2, 10), len)
                f.Position = UDim2.fromOffset(vp.X / 2 + sin(ang) * mid, vp.Y / 2 - cos(ang) * mid)
                f.Rotation = math.deg(ang)
            end
        end
    end

    -- ==================== COR (tint/contraste por plano) ====================
    local cc = Instance.new("ColorCorrectionEffect")
    cc.Name = "TheHandCutsceneCC"
    cc.Parent = Lighting
    local function grade(tint, contrast, sat, dur)
        TweenService:Create(cc, TweenInfo.new(dur or 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            { TintColor = tint, Contrast = contrast, Saturation = sat }):Play()
    end

    -- ==================== STAND: esconde até o reveal ====================
    local origTransparency = {}
    if standModel then
        for _, p in ipairs(standModel:GetDescendants()) do
            if (p:IsA("BasePart") and p.Name ~= "HumanoidRootPart") or p:IsA("Decal") then
                origTransparency[p] = 0
                p.Transparency = 1
            end
        end
    end
    local function revealStand(fadeTime)
        for p, tr in pairs(origTransparency) do
            if p.Parent then
                TweenService:Create(p, TweenInfo.new(fadeTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                    { Transparency = 0 }):Play()
            end
        end
    end

    -- mão direita sai de dentro do Okuyasu; o resto do corpo aparece logo depois
    local function revealStandPart(rightArmOnly, fadeTime)
        for p, _ in pairs(origTransparency) do
            local isArm = p:IsA("BasePart") and p.Name:find("^Right") and (p.Name:find("Arm") or p.Name:find("Hand"))
            if p.Parent and ((rightArmOnly and isArm) or (not rightArmOnly and not isArm)) then
                TweenService:Create(p, TweenInfo.new(fadeTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                    { Transparency = 0 }):Play()
            end
        end
    end

    -- Trajetória do Stand (tempo da cutscene em segundos):
    -- 0.28-1.0  sai de dentro do Okuyasu DEITADO (de lado), olhando pra câmera, e avança pra frente
    -- 1.0-2.05  flutua deitado na frente do Okuyasu
    -- 2.05-2.75 levanta (fica de pé)
    -- 2.75-3.3  contorna o player voando suave (pela direita) até as COSTAS dele, de pé, mãos abertas
    local cut0, standMove = os.clock(), false
    local rootRot = root.CFrame - root.CFrame.Position
    local STAND_BACK = Vector3.new(1.1, 1.0, 1.9) -- costas, levemente à esquerda na tela (igual à foto) do Okuyasu, na altura do ombro (espaço local do player)
    local STAND_END = root.CFrame * CFrame.new(STAND_BACK)
    local LYING = 75 -- graus de "deitado"
    local function W(v) return root.CFrame:PointToWorldSpace(v) end
    local P0, P1, P2 = Vector3.new(0, 0.3, 0.3), Vector3.new(0, 1.2, -2.8), Vector3.new(0, 1.4, -3.4)
    local function standCFAt(t)
        if t < 2.05 then
            local pos
            if t < 1.0 then
                local a = clamp((t - 0.28) / 0.72, 0, 1)
                pos = P0:Lerp(P1, 1 - (1 - a) ^ 3)
            else
                pos = P1:Lerp(P2, smooth((t - 1.0) / 1.05))
            end
            pos = pos + Vector3.new(0, sin(t * 3) * 0.08, 0)
            return CFrame.new(W(pos)) * rootRot * CFrame.Angles(0, 0, -rad(LYING))
        elseif t < 2.75 then
            local a = smooth(clamp((t - 2.05) / 0.7, 0, 1))
            local pos = P2 + Vector3.new(0, 0.7 * a, 0)
            return CFrame.new(W(pos)) * rootRot * CFrame.Angles(0, 0, -rad(LYING * (1 - a)))
        elseif t < 3.3 then
            local a = smooth(clamp((t - 2.75) / 0.55, 0, 1))
            local phi = a * math.pi
            local R = lerp(3.4, STAND_BACK.Z, a)
            local y = lerp(P2.Y + 0.7, STAND_BACK.Y, a)
            return CFrame.new(W(Vector3.new(R * sin(phi) + STAND_BACK.X * a, y, -R * cos(phi)))) * rootRot
        end
        return STAND_END
    end

    local aura, auraFx
    local function auraPulse()
        if not standModel then return end
        if not aura then
            aura = Instance.new("Highlight")
            aura.FillColor = Color3.fromRGB(0, 170, 255)
            aura.OutlineColor = Color3.fromRGB(150, 235, 255)
            aura.FillTransparency = 1
            aura.OutlineTransparency = 1
            aura.DepthMode = Enum.HighlightDepthMode.Occluded
            aura.Parent = standModel
        end
        if not auraFx then
            local host = standModel:FindFirstChild("UpperTorso", true) or sRoot
            if host and host:IsA("BasePart") then
                auraFx = Instance.new("ParticleEmitter")
                auraFx.Texture = "rbxassetid://14317181033"
                auraFx.Color = ColorSequence.new(Color3.fromRGB(120, 220, 255), Color3.fromRGB(0, 110, 255))
                auraFx.LightEmission = 1
                auraFx.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.6 * sScale), NumberSequenceKeypoint.new(1, 0) })
                auraFx.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
                auraFx.Lifetime = NumberRange.new(0.35, 0.7)
                auraFx.Speed = NumberRange.new(3, 8)
                auraFx.Acceleration = Vector3.new(0, 10, 0)
                auraFx.SpreadAngle = Vector2.new(180, 180)
                auraFx.Rate = 90
                auraFx.Parent = host
            end
        end
        aura.FillTransparency, aura.OutlineTransparency = 0.55, 0
        TweenService:Create(aura, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            { FillTransparency = 0.9, OutlineTransparency = 0.25 }):Play()
    end

    -- ==================== POSE PROCEDURAL DO STAND (braços abertos, palmas pra cima) ====================
    local standLegs = { rh = V3d(-8, 0, 6), rk = V3d(-12, 0, 0), lh = V3d(8, 0, -6), lk = V3d(-16, 0, 0) }
    local function fr(t, d)
        for k, v in pairs(standLegs) do if d[k] == nil then d[k] = v end end
        d.t = t
        return d
    end
    -- Linha do tempo da pose (1 unidade = 1/1.5s reais; o Stand surge em 0.28s da cutscene):
    -- 0.25 palma direita avança pra câmera -> 1.2 recolhe -> 2.5 braços cruzados no peito
    -- -> 3.6 punho -> 4.2 pose final: braços à frente e levemente abertos, palmas pra câmera (igual à foto)
    local standFrames = {
        fr(0.00, { crouch = 0.05, waist = V3d(4, 0, 0), neck = V3d(-4, 0, 0),
            rsh = V3d(-20, 0, 12), rel = V3d(15, 0, 0), rwr = V3d(-10, 0, 0),
            lsh = V3d(-20, 0, -12), lel = V3d(15, 0, 0), lwr = V3d(-10, 0, 0) }),
        fr(0.25, { crouch = 0.10, waist = V3d(-12, -8, 0), neck = V3d(8, 6, 0),
            rsh = V3d(98, 0, 8), rel = V3d(4, 0, 0), rwr = V3d(-14, 0, 0),
            lsh = V3d(35, 0, -38), lel = V3d(60, 0, 0), lwr = V3d(-10, 0, 0) }),
        fr(0.60, { crouch = 0.10, waist = V3d(-14, -6, 0), neck = V3d(8, 4, 0),
            rsh = V3d(102, 0, 10), rel = V3d(3, 0, 0), rwr = V3d(-24, 0, 0),
            lsh = V3d(52, 0, -48), lel = V3d(72, 0, 0), lwr = V3d(-40, 0, 0) }),
        fr(1.20, { crouch = 0.08, waist = V3d(-10, 0, 0), neck = V3d(6, 0, 0),
            rsh = V3d(58, 0, 4), rel = V3d(68, 0, 0), rwr = V3d(-10, 0, 0),
            lsh = V3d(58, 0, -4), lel = V3d(68, 0, 0), lwr = V3d(-10, 0, 0) }),
        fr(2.50, { crouch = 0.09, waist = V3d(-12, 0, 0), neck = V3d(8, 0, 0),
            rsh = V3d(62, 0, -8), rel = V3d(88, 0, 0), rwr = V3d(-6, 0, 0),
            lsh = V3d(62, 0, 8), lel = V3d(88, 0, 0), lwr = V3d(-6, 0, 0) }),
        fr(3.60, { crouch = 0.12, waist = V3d(-16, 0, 0), neck = V3d(10, 0, 0),
            rsh = V3d(70, 0, -4), rel = V3d(95, 0, 0), rwr = V3d(0, 0, 0),
            lsh = V3d(70, 0, 4), lel = V3d(95, 0, 0), lwr = V3d(0, 0, 0) }),
        fr(4.20, { crouch = 0.10, waist = V3d(-12, 0, 0), neck = V3d(8, 0, 0),
            rsh = V3d(48, 0, 26), rel = V3d(58, 0, 0), rwr = V3d(-12, 0, 0),
            lsh = V3d(48, 0, -26), lel = V3d(58, 0, 0), lwr = V3d(-30, 0, 0) }),
        fr(5.00, { crouch = 0.09, waist = V3d(-12, 0, 0), neck = V3d(9, 0, 0),
            rsh = V3d(42, 0, 24), rel = V3d(64, 0, 0), rwr = V3d(-14, 0, 0),
            lsh = V3d(42, 0, -24), lel = V3d(64, 0, 0), lwr = V3d(-32, 0, 0) }),
        fr(12.0, { hold = true, crouch = 0.09, waist = V3d(-12, 0, 0), neck = V3d(9, 0, 0),
            rsh = V3d(42, 0, 24), rel = V3d(64, 0, 0), rwr = V3d(-14, 0, 0),
            lsh = V3d(42, 0, -24), lel = V3d(64, 0, 0), lwr = V3d(-32, 0, 0) }),
    }

    -- ==================== POSE DO PLAYER (cabeça inclinada, olhar de desafio) ====================
    local neckMotor = character:FindFirstChild("Neck", true)
    local neckTilt = Vector3.new(0, 0, 0)

    -- ==================== CÂMERA: sistema de planos ====================
    local current, shotStart = nil, os.clock()
    local kick = 0
    local BIND = "TheHandCutsceneCam"
    local lastBoil, lastClock = 0, os.clock()

    local function shakeOffset(now, amp)
        if amp <= 0.001 then return CFrame.new() end
        return CFrame.new(sin(now * 47) * amp, cos(now * 39) * amp, sin(now * 53) * amp * 0.5)
            * CFrame.Angles(0, 0, sin(now * 61) * amp * 0.04)
    end

    RunService:BindToRenderStep(BIND, Enum.RenderPriority.Last.Value, function()
        local now = os.clock()
        local dt = clamp(now - lastClock, 0, 0.1)
        lastClock = now
        kick = kick * math.exp(-dt * 7)

        if standMove and sRoot and sRoot.Parent then
            sRoot.CFrame = standCFAt(now - cut0)
        end

        if neckMotor and neckMotor.Parent then
            neckMotor.Transform = CFrame.Angles(rad(neckTilt.X), rad(neckTilt.Y), rad(neckTilt.Z))
        end

        if now - lastBoil > 0.05 then
            lastBoil = now
            boilLines()
        end

        if not current then return end
        local a = clamp((now - shotStart) / current.dur, 0, 1)
        local ok, cf = pcall(current.cam, a)
        if ok and cf then
            camera.CFrame = cf * shakeOffset(now, (current.shake or 0) + kick)
            camera.FieldOfView = lerp(current.fov[1], current.fov[2], smooth(a))
        end
    end)

    local function startShot(s)
        current = s
        shotStart = os.clock()
        if s.onStart then task.spawn(s.onStart) end
        task.wait(s.dur)
    end

    -- ==================== DEFINIÇÃO DOS PLANOS ====================
    local heroCF -- usado pelo plano final de saída

    local function heroCam(a)
        local sPos = sRoot and sRoot.Position or root.Position
        local center = root.Position:Lerp(sPos, 0.5) + up * (0.4 * pScale)
        local s = smooth(a)
        local pos = center + fwd * lerp(9.5, 8.2, s) * pScale + up * (-1.3 * pScale) + rgt * lerp(0.6, 0.3, s) * pScale
        local tgt = center + up * lerp(0.1, 0.8, s) * pScale
        return CFrame.new(pos, tgt) * CFrame.Angles(0, 0, rad(lerp(-5, 0, s)))
    end

    local shots = {
        -- 1) [0.00-0.28s] ROSTO DO OKUYASU -> olhos (whip-zoom rápido)
        { dur = 0.28, fov = { 32, 13 }, shake = 0.01,
          onStart = function()
              flashCut(BLACK, 1, 0.2)
              grade(Color3.fromRGB(255, 240, 225), 1.15, 0.05, 0.1)
              setLines("vertical", PAL_GREY)
              neckTilt = Vector3.new(4, -5, 7)
          end,
          cam = function(a)
              local hp = head.Position
              local hl = head.CFrame.LookVector
              local pos = hp + hl * lerp(3.3, 2.9, a) * pScale + up * (-0.2 * pScale)
              return CFrame.new(pos, hp + up * (0.1 * pScale)) * CFrame.Angles(0, 0, rad(lerp(-3, 4, a)))
          end },

        -- 2) [0.28-0.45s] OKUYASU do peito pra cima, sorriso; Stand aparece (flash + aura)
        { dur = 0.17, fov = { 48, 44 }, shake = 0.015,
          onStart = function()
              flashCut(Color3.fromRGB(190, 235, 255), 0.85, 0.18)
              grade(Color3.fromRGB(215, 235, 255), 1.15, 0.12, 0.1)
              setLines("vertical", PAL_GREY)
              revealStandPart(true, 0.1)
              task.delay(0.3, function() revealStandPart(false, 0.2) end)
              standMove = true
              auraPulse()
              spawnTemporalVFX()
              kick = 0.35
              neckTilt = Vector3.new(-3, 3, -7)
              if standModel then HandPose.start(standModel, standFrames, 1.5) end
          end,
          cam = function(a)
              local tgt = head.Position + up * (-0.7 * pScale)
              local pos = tgt + fwd * lerp(4.3, 3.9, a) * pScale + up * (-0.35 * pScale)
              return CFrame.new(pos, tgt) * CFrame.Angles(0, 0, rad(lerp(2, -1, a)))
          end },

        -- 3) [0.45-0.78s] PALMA do Stand vem em direção à câmera
        { dur = 0.33, fov = { 52, 38 }, shake = 0.012,
          onStart = function()
              setLines("vertical", PAL_GREYBLUE)
          end,
          cam = function(a)
              local hand = standPoint("RightHand", Vector3.new(-2.4, 0.4, -1.8))
              local pos = hand + sFwd * lerp(5.0, 2.4, smooth(a)) * sScale + up * (0.5 * sScale) + sRgt * (0.2 * sScale)
              return CFrame.new(pos, hand + up * (0.2 * sScale)) * CFrame.Angles(0, 0, rad(lerp(0, -4, a)))
          end },

        -- 4) [0.78-0.95s] MACRO da palma (câmera entra na mão)
        { dur = 0.17, fov = { 30, 22 }, shake = 0.012,
          onStart = function() setLines("vertical", PAL_GREYBLUE) end,
          cam = function(a)
              local hand = standPoint("RightHand", Vector3.new(-2.4, 0.4, -1.8))
              local pos = hand + sFwd * lerp(1.8, 0.9, a) * sScale + up * (0.15 * sScale)
              return CFrame.new(pos, hand) * CFrame.Angles(0, 0, rad(lerp(6, -2, a)))
          end },

        -- 5) [0.95-1.20s] ANTEBRAÇO -> pulseira (tilt diagonal)
        { dur = 0.25, fov = { 44, 38 }, shake = 0.012,
          onStart = function()
              flashCut(WHITE, 0.4, 0.1)
              setLines("vertical", PAL_GREYBLUE)
          end,
          cam = function(a)
              local p0 = standPoint("LeftLowerArm", Vector3.new(2.0, 0.9, -0.5))
              local p1 = standPoint("LeftHand", Vector3.new(2.4, 0.4, -1.8))
              local tgt = p0:Lerp(p1, smooth(a))
              local pos = tgt + sFwd * 2.4 * sScale + sRgt * (0.6 * sScale) + up * (0.2 * sScale)
              return CFrame.new(pos, tgt) * CFrame.Angles(0, 0, rad(lerp(18, 6, a)))
          end },

        -- 6) [1.20-1.55s] COSTAS DA MÃO com o emblema ¥ (órbita lenta)
        { dur = 0.35, fov = { 38, 32 }, shake = 0.01,
          onStart = function() setLines("vertical", PAL_GREYBLUE) end,
          cam = function(a)
              local hand = standPoint("LeftHand", Vector3.new(2.4, 0.4, -1.8))
              local pos = hand + up * lerp(1.8, 1.4, a) * sScale + sFwd * lerp(0.6, 1.0, a) * sScale + sRgt * (0.8 * sScale)
              return CFrame.new(pos, hand) * CFrame.Angles(0, 0, rad(lerp(-6, 8, a)))
          end },

        -- 7) [1.55-2.05s] OLHOS DO STAND (ângulo holandês, push lento)
        { dur = 0.5, fov = { 26, 20 }, shake = 0.012,
          onStart = function()
              flashCut(WHITE, 0.5, 0.1)
              setLines("vertical", PAL_GREYBLUE)
          end,
          cam = function(a)
              local hp = standPoint("Head", Vector3.new(0, 2.3, 0))
              local pos = hp + sFwd * lerp(3.5, 2.8, a) * sScale + sRgt * lerp(-0.25, 0.15, a) * sScale + up * (-0.15 * sScale)
              return CFrame.new(pos, hp + up * (0.1 * sScale)) * CFrame.Angles(0, 0, rad(lerp(-22, -8, a)))
          end },

        -- 8) [2.05-2.35s] TILT pra baixo: cabeça -> pescoço -> ombros -> peito
        { dur = 0.3, fov = { 32, 42 }, shake = 0.012,
          onStart = function() setLines("vertical", PAL_GREYBLUE) end,
          cam = function(a)
              local p0 = standPoint("Head", Vector3.new(0, 2.3, 0))
              local p1 = standPoint("UpperTorso", Vector3.new(0, 0.9, 0))
              local tgt = p0:Lerp(p1, smooth(a))
              local pos = tgt + sFwd * lerp(2.6, 3.2, a) * sScale + up * (0.1 * sScale)
              return CFrame.new(pos, tgt) * CFrame.Angles(0, 0, rad(lerp(10, -8, a)))
          end },

        -- 9) [2.35-2.75s] PLANO BAIXO: punho com pulseira dourada sobre o torso
        { dur = 0.4, fov = { 40, 34 }, shake = 0.012,
          onStart = function() setLines("vertical", PAL_GREYBLUE) end,
          cam = function(a)
              local tgt = standPoint("LowerTorso", Vector3.new(0, -0.5, 0)) + up * (0.3 * sScale)
              local pos = tgt + sFwd * lerp(2.8, 2.0, a) * sScale + up * (-0.9 * sScale)
              return CFrame.new(pos, tgt) * CFrame.Angles(0, 0, rad(lerp(-5, 3, a)))
          end },

        -- 10) [2.75-2.97s] PALMA com rastros ciano horizontais
        { dur = 0.22, fov = { 30, 26 }, shake = 0.015,
          onStart = function()
              flashCut(Color3.fromRGB(150, 230, 255), 0.6, 0.12)
              grade(Color3.fromRGB(190, 235, 255), 1.15, 0.1, 0.1)
              setLines("horizontal", PAL_CYAN)
          end,
          cam = function(a)
              local hand = standPoint("RightHand", Vector3.new(-2.4, 0.4, -1.8))
              local pos = hand + sFwd * lerp(1.5, 1.1, a) * sScale + up * (0.2 * sScale)
              return CFrame.new(pos, hand) * CFrame.Angles(0, 0, rad(8))
          end },

        -- 11) [2.97-3.10s] PULL-BACK relâmpago, Stand estourado em ciano
        { dur = 0.13, fov = { 45, 56 }, shake = 0.02,
          onStart = function()
              flashCut(WHITE, 0.9, 0.14)
              grade(Color3.fromRGB(150, 230, 255), 1.3, 0.3, 0.05)
              setLines("vertical", PAL_GREYBLUE)
              auraPulse()
              kick = 0.4
          end,
          cam = function(a)
              local tgt = standPoint("UpperTorso", Vector3.new(0, 0.9, 0))
              local pos = tgt + sFwd * lerp(3.6, 5.0, a) * sScale + up * (-1.0 * sScale)
              return CFrame.new(pos, tgt) * CFrame.Angles(0, 0, rad(lerp(-6, 0, a)))
          end },

        -- 12) [3.10-3.40s] OKUYASU ENTRA no quadro (ombro em primeiro plano, Stand atrás)
        { dur = 0.3, fov = { 52, 50 }, shake = 0.012,
          onStart = function()
              grade(Color3.fromRGB(225, 240, 255), 1.1, 0.2, 0.1)
              setLines("vertical", PAL_GREYBLUE)
              neckTilt = Vector3.new(-3, 4, -8)
          end,
          cam = function(a)
              local sPos = sRoot and sRoot.Position or root.Position
              local center = root.Position:Lerp(sPos, 0.5) + up * (0.4 * pScale)
              local s = smooth(a)
              local pos = center + fwd * lerp(6.2, 7.2, s) * pScale + rgt * lerp(-0.9, 0.3, s) * pScale + up * (-1.5 * pScale)
              local tgt = center + up * (0.5 * pScale) + rgt * lerp(-0.7, 0, s) * pScale
              return CFrame.new(pos, tgt) * CFrame.Angles(0, 0, rad(lerp(-6, -2, a)))
          end },

        -- 13) [3.40-4.25s] PLANO HEROICO: linhas radiais, aura, push-in lento
        { dur = 0.85, fov = { 58, 50 }, shake = 0.02,
          onStart = function()
              flashCut(WHITE, 1, 0.25)
              grade(Color3.fromRGB(225, 240, 255), 1.1, 0.2, 0.15)
              setLines("radial", PAL_HERO)
              auraPulse()
              kick = 0.7
              if sRoot then dustBurst(sRoot.Position, 5) end
              dustBurst(root.Position, 4)
              Falar("cutscene", true, 2.8)
          end,
          cam = heroCam },

        -- 14) SAÍDA: câmera recua suave pro gameplay enquanto as faixas saem
        { dur = 0.55, fov = { 50, originalFOV },
          onStart = function()
              flashCut(WHITE, 0.25, 0.2)
              TweenService:Create(cc, TweenInfo.new(0.35), { Saturation = 0, Contrast = 0, TintColor = WHITE }):Play()
              setLines(nil)
              cutsceneBands.Exit()
          end,
          cam = function(a)
              local endPos = root.Position + fwd * -10 + Vector3.new(0, 5, 0)
              local endCF = CFrame.new(endPos, root.Position + Vector3.new(0, 3, 0))
              heroCF = heroCF or heroCam(1)
              return heroCF:Lerp(endCF, smooth(a))
          end },
    }

    -- ==================== LIMPEZA (sempre roda, mesmo se algo quebrar) ====================
    local function cleanup()
        pcall(function() RunService:UnbindFromRenderStep(BIND) end)
        pcall(function() if neckMotor and neckMotor.Parent then neckMotor.Transform = CFrame.new() end end)
        pcall(function() fxGui:Destroy() end)
        pcall(function() cc:Destroy() end)
        pcall(function() if aura then aura:Destroy() end end)
        pcall(function() if auraFx then auraFx:Destroy() end end)
        pcall(function() cutsceneBands.Exit() end)
        for p, tr in pairs(origTransparency) do
            if p.Parent then p.Transparency = 0 end
        end
        standMove = false
        pcall(function() if sRoot then sRoot.CFrame = STAND_END end end)
        pcall(function() hum.CameraOffset = Vector3.new(0, 0, 0) end)

        camera.CameraType = originalCameraType
        camera.CameraSubject = originalCameraSubject
        camera.FieldOfView = originalFOV

        pcall(function() HandPose.stop(0.3) end)
        if standModel then
            local sHum = standModel:FindFirstChildOfClass("Humanoid")
            if sHum then
                idleTrack = playAnim(sHum, ASSETS.STAND_IDLE, 1, true, Enum.AnimationPriority.Idle)
            end
        end

        hum.WalkSpeed = originalWalkSpeed_anim
        hum.JumpPower = SETTINGS.JumpPower
        hum.AutoRotate = true
        if animate then animate.Disabled = false end
        isAttacking = false
    end

    -- ==================== EXECUÇÃO ====================
    -- posiciona câmera no 1º quadro (preto) antes de começar
    local okInit, cf0 = pcall(shots[1].cam, 0)
    if okInit and cf0 then camera.CFrame = cf0 end
    camera.FieldOfView = shots[1].fov[1]
    setLines(nil)

    local ok, err = xpcall(function()
        task.wait(0.12) -- frame preto inicial
        for _, s in ipairs(shots) do startShot(s) end
    end, debug.traceback)
    if not ok then warn("[TheHand] Cutscene falhou: " .. tostring(err)) end

    cleanup()
    cameraShakePremium(0.15, 0.5)
    print("🎬 Cutscene THE HAND finalizada!")
end

-- ==================== TOGGLE STAND ====================
local function toggleStand()
    if isStandActive then
    -- DESATIVAR
    isStandActive = false
    isAttacking = false
    activateBtn.Text = "Show"

    CleanUpFling()
    
    Falar("stand_off", true)

        -- Anima o Erase saindo
        animateButtonIn(eraseBtn)
        animateButtonIn(HUD.modeBtn)
        HUD.setStand(false)
        actStroke.Color = HUD.BLUE
        if HandPose.EV then HandPose.EV.setSwitchVisible(false) end
        

        if idleTrack then idleTrack:Stop(0.1) end
        if walkTrack then walkTrack:Stop(0.1) end
        if runTrack then runTrack:Stop(0.1) end  

        if currentStand then
            local root = currentStand:FindFirstChild("HumanoidRootPart")
            if root then
                root.Anchored = false
                TweenService:Create(root, TweenInfo.new(0.4, Enum.EasingStyle.Quad), {
                    CFrame = character.HumanoidRootPart.CFrame
                }):Play()
            end
            for _, p in ipairs(currentStand:GetDescendants()) do
                if p:IsA("BasePart") then
                    TweenService:Create(p, TweenInfo.new(0.4), {Transparency = 1}):Play()
                end
            end
            Debris:AddItem(currentStand, 0.6)
            currentStand = nil
        end
    else
        -- ATIVAR STAND
        isStandActive = true
        startStandPulse()
        activateBtn.Text = "Rest"

        -- Anima o Erase aparecendo
        task.spawn(animateButtonOut, eraseBtn, 0.08)
        task.spawn(animateButtonOut, HUD.modeBtn, 0.16)
        HUD.setStand(true)
        actStroke.Color = HUD.GOLD
        if HandPose.EV then HandPose.EV.setSwitchVisible(true) end
        

        if firstActivation then
            firstActivation = false
            print("🎬 Primeira ativação - Iniciando cutscene")
            
            task.spawn(function()
                currentStand = getStandModel()
                if not currentStand then return end
                currentStand.Parent = workspace
                
                local sHum = currentStand:FindFirstChildOfClass("Humanoid")
                local sRoot = currentStand:FindFirstChild("HumanoidRootPart")

                if sHum then
                    sHum.PlatformStand = true
                    sHum.AutoRotate = false
                end
                if sRoot then
                    sRoot.Anchored = true
                    sRoot.CFrame = character.HumanoidRootPart.CFrame * CFrame.new(STAND_OFFSET)
                end

                playOkuyasuCutscene()

                task.delay(1.3, function()
                    if currentStand then
                        for _, p in ipairs(currentStand:GetDescendants()) do
                            if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
                                TweenService:Create(p, TweenInfo.new(0.6), {Transparency = 0}):Play()
                            elseif p:IsA("Decal") then
                                TweenService:Create(p, TweenInfo.new(0.6), {Transparency = 0}):Play()
                            end
                        end
                        if sHum then
                            idleTrack = playAnim(sHum, ASSETS.STAND_IDLE, 1, true, Enum.AnimationPriority.Idle)
                        end
                    end
                end)
            end)
        else
    -- Ativação normal
    spawnTemporalVFX()
    
    local variation = ASSETS.ACTIVATE_VARIATIONS[math.random(1, #ASSETS.ACTIVATE_VARIATIONS)]
    Falar("stand_on", true)

            local sound = Instance.new("Sound", workspace)
            sound.SoundId = variation.sound
            sound.Volume = 1.5
            sound:Play()
            Debris:AddItem(sound, 5)

            task.spawn(function()
                currentStand = getStandModel()
                currentStand.Parent = workspace
                local sHum = currentStand:FindFirstChildOfClass("Humanoid")
                local sRoot = currentStand:FindFirstChild("HumanoidRootPart")

                if sHum then 
                    sHum.PlatformStand = true
                    sHum.AutoRotate = false 
                end
                if sRoot then 
                    sRoot.Anchored = true 
                    sRoot.CFrame = character.HumanoidRootPart.CFrame * CFrame.new(STAND_OFFSET)
                end

                for _, p in ipairs(currentStand:GetDescendants()) do
                    if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
                        p.Transparency = 1
                        TweenService:Create(p, TweenInfo.new(0.45), {Transparency = 0}):Play()
                    elseif p:IsA("Decal") then
                        TweenService:Create(p, TweenInfo.new(0.45), {Transparency = 0}):Play()
                    end
                end

                if sHum then
                    idleTrack = playAnim(sHum, ASSETS.STAND_IDLE, 1, true, Enum.AnimationPriority.Idle)
                end
            end)
        end
    end
end

-- ============================================================
-- ANIMAÇÃO DO STAND SEGUINDO (IDLE / WALK / RUN)
-- ============================================================
local lastStandState = "Idle"

-- ✅ Configurações das animações
local STAND_ANIM_SPEEDS = {
    Idle = 1.0,
    Walk = 1.5,   -- Velocidade da animação de walk
    Run = 0.8,    -- Velocidade da animação de run (ajuste conforme necessário)
}

-- ✅ Limiares de velocidade
local WALK_THRESHOLD = 5   -- Acima de 5 studs/s = Walk
local RUN_THRESHOLD = 14   -- Acima de 14 studs/s = Run

do -- bloco próprio: não consome slot de local do chunk principal (limite de 200)
-- ============================================================
-- VOO NATURAL DO STAND (mola amortecida + flutuação + inclinação)
-- Tudo em unidades de Roblox: studs, segundos, radianos.
-- ============================================================
local FLOAT = {
    Enabled      = true,
    SpringFreq   = 2.4,    -- rigidez da mola (Hz). Maior = cola mais no player
    SpringDamp   = 0.72,   -- <1 passa um pouco do ponto e volta (flutuante); 1 = sem overshoot
    MaxDt        = 1/20,   -- limita dt para a mola não explodir em lag
    TeleportDist = 60,     -- acima disso (studs) o Stand teleporta para o alvo
    BobAmp       = 0.35,   -- sobe/desce principal (studs)
    BobFreq      = 0.34,   -- Hz do sobe/desce
    BobAmp2      = 0.08,   -- harmônica menor para não parecer senoide pura
    BobFreq2     = 0.59,
    SwayAmp      = 0.28,   -- deriva lateral (studs)
    SwayFreq     = 0.21,
    MovingDamp   = 0.45,   -- fração do balanço mantida em movimento rápido
    YawFollow    = 5.5,    -- quão rápido o Stand gira para a direção do player (1/s)
    LeanPitch    = 0.016,  -- rad por stud/s de velocidade frontal
    LeanRoll     = 0.020,  -- rad por stud/s de velocidade lateral
    LeanMax      = 0.38,   -- limite de inclinação (rad)
    LeanSmooth   = 9,      -- suavização da inclinação (1/s)
    IdleTilt     = 0.05,   -- balanço de rotação em repouso (rad)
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

    -- velocidade do player define quanto do balanço de repouso sobra
    local pv = root.AssemblyLinearVelocity
    local speed = Vector3.new(pv.X, 0, pv.Z).Magnitude
    local calm = 1 - (1 - FLOAT.MovingDamp) * math.clamp(speed / 16, 0, 1)

    -- alvo com flutuação (sobe/desce em duas frequências + deriva lateral no eixo do player)
    local bob = (math.sin(t * math.pi * 2 * FLOAT.BobFreq) * FLOAT.BobAmp
              + math.sin(t * math.pi * 2 * FLOAT.BobFreq2 + 1.3) * FLOAT.BobAmp2) * calm
    local sway = math.sin(t * math.pi * 2 * FLOAT.SwayFreq + 0.7) * FLOAT.SwayAmp * calm
    local goal = tPos + Vector3.yAxis * bob + targetCF.RightVector * sway

    -- mola amortecida (semi-implícita, em passos pequenos: independe do FPS)
    local w = math.pi * 2 * FLOAT.SpringFreq
    local k, c = w * w, 2 * FLOAT.SpringDamp * w
    local steps = math.max(1, math.ceil(dt / (1/120)))
    local h = dt / steps
    for _ = 1, steps do
        local acc = (goal - st.pos) * k - st.vel * c
        st.vel += acc * h
        st.pos += st.vel * h
    end

    -- rotação: acompanha a direção do player com atraso
    local aYaw = 1 - math.exp(-FLOAT.YawFollow * dt)
    st.rot = st.rot:Lerp(targetCF.Rotation, aYaw)

    -- inclinação pela velocidade do próprio Stand, no espaço local dele (frente = -Z)
    local lv = st.rot:VectorToObjectSpace(st.vel)
    local pitchT = math.clamp(lv.Z * FLOAT.LeanPitch, -FLOAT.LeanMax, FLOAT.LeanMax)
    local rollT  = math.clamp(-lv.X * FLOAT.LeanRoll, -FLOAT.LeanMax, FLOAT.LeanMax)
    local aLean = 1 - math.exp(-FLOAT.LeanSmooth * dt)
    st.pitch += (pitchT - st.pitch) * aLean
    st.roll  += (rollT  - st.roll)  * aLean

    local idleX = math.sin(t * 1.1) * FLOAT.IdleTilt * calm
    local idleZ = math.sin(t * 0.8 + 2.0) * FLOAT.IdleTilt * calm

    sRoot.CFrame = CFrame.new(st.pos) * st.rot * CFrame.Angles(st.pitch + idleX, 0, st.roll + idleZ)
end

RunService.RenderStepped:Connect(function(dt)
    if not isStandActive or not currentStand or isAttacking then st.init = false return end
    
    local root = character:FindFirstChild("HumanoidRootPart")
    local sRoot = currentStand:FindFirstChild("HumanoidRootPart")
    local sHum = currentStand:FindFirstChildOfClass("Humanoid")
    
    if not root or not sRoot or not sHum then return end
    
    -- Movimento suave do Stand seguindo o player
    if FLOAT.Enabled then
        floatStep(root, sRoot, dt)
    else
        sRoot.CFrame = sRoot.CFrame:Lerp(root.CFrame * CFrame.new(STAND_OFFSET), 0.12)
    end
    
    -- Velocidade horizontal do player
    local velocity = root.Velocity
    local horizSpeed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
    
    -- ═══════════════════════════════════════
    -- LÓGICA DE TRANSIÇÃO DE ANIMAÇÕES
    -- ═══════════════════════════════════════
    
    if horizSpeed >= RUN_THRESHOLD then
        -- 🏃‍♂️ VELOCIDADE ALTA = ANIMAÇÃO DE RUN
        if lastStandState ~= "Run" then
            lastStandState = "Run"
            
            -- Para Idle
            if idleTrack and idleTrack.IsPlaying then 
                idleTrack:Stop(0.15) 
            end
            
            -- Para Walk
            if walkTrack and walkTrack.IsPlaying then 
                walkTrack:Stop(0.1) 
            end
            
            -- Toca Run
            runTrack = playAnim(sHum, ASSETS.STAND_RUN, STAND_ANIM_SPEEDS.Run, true, Enum.AnimationPriority.Movement)
        end
        
        -- ✅ Ajusta a velocidade da animação de run baseado na velocidade do player
        if runTrack and runTrack.IsPlaying then
            local speedMultiplier = math.clamp(horizSpeed / RUN_THRESHOLD, 0.8, 2.0)
            pcall(function()
                runTrack:AdjustSpeed(STAND_ANIM_SPEEDS.Run * speedMultiplier)
            end)
        end
        
    elseif horizSpeed >= WALK_THRESHOLD then
        -- 🚶‍♂️ VELOCIDADE MÉDIA = ANIMAÇÃO DE WALK
        if lastStandState ~= "Walk" then
            lastStandState = "Walk"
            
            -- Para Idle
            if idleTrack and idleTrack.IsPlaying then 
                idleTrack:Stop(0.15) 
            end
            
            -- Para Run
            if runTrack and runTrack.IsPlaying then 
                runTrack:Stop(0.1) 
                runTrack = nil
            end
            
            -- Toca Walk
            walkTrack = playAnim(sHum, ASSETS.STAND_WALK, STAND_ANIM_SPEEDS.Walk, true, Enum.AnimationPriority.Movement)
        end
        
        -- ✅ Ajusta a velocidade da animação de walk baseado na velocidade do player
        if walkTrack and walkTrack.IsPlaying then
            local speedMultiplier = math.clamp(horizSpeed / WALK_THRESHOLD, 0.8, 1.8)
            pcall(function()
                walkTrack:AdjustSpeed(STAND_ANIM_SPEEDS.Walk * speedMultiplier)
            end)
        end
        
    else
        -- 🧍‍♂️ PARADO OU MUITO DEVAGAR = ANIMAÇÃO DE IDLE
        if lastStandState ~= "Idle" then
            lastStandState = "Idle"
            
            -- Para Walk
            if walkTrack and walkTrack.IsPlaying then 
                walkTrack:Stop(0.2) 
            end
            
            -- Para Run
            if runTrack and runTrack.IsPlaying then 
                runTrack:Stop(0.2) 
                runTrack = nil
            end
            
            -- Toca Idle
            idleTrack = playAnim(sHum, ASSETS.STAND_IDLE, STAND_ANIM_SPEEDS.Idle, true, Enum.AnimationPriority.Idle)
        end
    end
end)
end -- fim do bloco do voo do Stand

-- ============================================================
-- ANIMAÇÃO DE CLIQUE NOS BOTÕES
-- ============================================================
local function animateClick(button)
    local pop = button:FindFirstChild("Pop")
    if not pop then return end
    HUD.swipe(button)
    local down = TweenService:Create(pop, TweenInfo.new(0.08), {Scale = 0.82})
    down:Play()
    down.Completed:Wait()
    TweenService:Create(pop, TweenInfo.new(0.25, Enum.EasingStyle.Back), {Scale = 1}):Play()
end

-- ============================================================
-- CONEXÕES
-- ============================================================

activateBtn.MouseButton1Click:Connect(function()
    if buttonDebounce then return end
    buttonDebounce = true
    animateClick(activateBtn)  
    toggleStand()
    task.wait(0.3)
    buttonDebounce = false
end)

do
    local HOLD_SWITCH = 0.4   -- segundos segurando o Erase para trocar de variant
    local holdTask, held = nil, false

    eraseBtn.MouseButton1Down:Connect(function()
        held = false
        if holdTask then task.cancel(holdTask) end
        holdTask = task.delay(HOLD_SWITCH, function()
            holdTask = nil
            if buttonDebounce then return end
            held = true
            if HandPose.EV then HandPose.EV.cycleVariant() end
            animateClick(eraseBtn)
        end)
    end)

    eraseBtn.MouseButton1Click:Connect(function()
        if holdTask then task.cancel(holdTask) holdTask = nil end
        if held then held = false return end   -- era segurar: só trocou de variant
        if buttonDebounce then return end
        buttonDebounce = true
        animateClick(eraseBtn)
        if HandPose.EV then HandPose.EV.perform() else performErase() end
        task.wait(0.3)
        buttonDebounce = false
    end)
end

HUD.modeBtn.MouseButton1Click:Connect(function()
    if buttonDebounce or not HandPose.EV then return end
    buttonDebounce = true
    HandPose.EV.cycleVariant()
    animateClick(HUD.modeBtn)
    buttonDebounce = false
end)

selfEraseBtn.MouseButton1Click:Connect(function()
    if buttonDebounce then return end
    buttonDebounce = true
    animateClick(selfEraseBtn)  
    performSelfErase()
    task.wait(0.3)
    buttonDebounce = false
end)

player.CharacterAdded:Connect(function(newChar)
    character = newChar
    hum = newChar:WaitForChild("Humanoid")
    CleanUpFling()
    
    -- Se o Stand estava ativo, mantém ativo com o novo corpo
    if isStandActive and currentStand then
        task.wait(0.3)
        
        local charRoot = character:FindFirstChild("HumanoidRootPart")
        local sRoot = currentStand:FindFirstChild("HumanoidRootPart")
        local sHum = currentStand:FindFirstChildOfClass("Humanoid")
        
        if charRoot and sRoot and sHum then
            sRoot.Anchored = true
            sRoot.CFrame = charRoot.CFrame * CFrame.new(STAND_OFFSET)
            
            if idleTrack then pcall(function() idleTrack:Stop() end) end
            idleTrack = playAnim(sHum, ASSETS.STAND_IDLE, 1, true, Enum.AnimationPriority.Idle)
            
            for _, p in ipairs(currentStand:GetDescendants()) do
                if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
                    p.Transparency = 0
                elseif p:IsA("Decal") then
                    p.Transparency = 0
                end
            end
            
            print("🔄 Stand reconectado ao novo personagem!")
        end
    end
end)

-- ═══════════════════════════════════════════
-- 🎒 SISTEMA DE ACESSÓRIOS (ANTI-CLONE)
-- ═══════════════════════════════════════════

local ACCESSORY_TAG = "TheHandAccessory"

local IDS_CATALOGO = {
    14790235358, 70875299727788, 94509636088732,
}

local function AnexarTudo()
    local character = player.Character or player.CharacterAdded:Wait()
    
    -- Limpa os itens antigos que o script colocou
    for _, child in ipairs(character:GetChildren()) do
        if child:GetAttribute(ACCESSORY_TAG) then
            child:Destroy()
        end
    end
    
    for _, id in pairs(IDS_CATALOGO) do
        task.spawn(function()
            local sucesso, objects = pcall(function()
                return game:GetObjects("rbxassetid://" .. id)
            end)

            if sucesso and objects and objects[1] then
                local asset = objects[1]:Clone()
                
                -- Limpa scripts maliciosos do asset
                for _, v in pairs(asset:GetDescendants()) do
                    if v:IsA("LuaSourceContainer") then v:Destroy() end
                end

                asset:SetAttribute(ACCESSORY_TAG, true)

                -- 👕 SE FOR ROUPA (Shirt, Pants, T-Shirt)
                if asset:IsA("Shirt") or asset:IsA("Pants") or asset:IsA("ShirtGraphic") then
                    -- Remove a roupa padrão do personagem para a nova aparecer
                    for _, oldCloth in ipairs(character:GetChildren()) do
                        if oldCloth.ClassName == asset.ClassName then
                            oldCloth:Destroy()
                        end
                    end
                    -- Aplica a roupa nova no personagem
                    asset.Parent = character

                -- 🎒 SE FOR ACESSÓRIO (Chapéus, espadas, etc)
                else
                    local handle = asset:IsA("BasePart") and asset or asset:FindFirstChild("Handle", true)

                    if handle then
                        handle.CanCollide = false
                        handle.Massless = true
                        
                        asset.Parent = character

                        local attachmentItem = handle:FindFirstChildWhichIsA("Attachment")
                        local partAlvo = nil
                        local attachmentCorpo = nil

                        if attachmentItem then
                            for _, parte in pairs(character:GetChildren()) do
                                if parte:IsA("BasePart") then
                                    local found = parte:FindFirstChild(attachmentItem.Name)
                                    if found then
                                        partAlvo = parte
                                        attachmentCorpo = found
                                        break
                                    end
                                end
                            end
                        end

                        if not partAlvo then
                            partAlvo = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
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
                    end
                end
                
                objects[1]:Destroy()
            end
        end)
    end
end

AnexarTudo()

player.CharacterAdded:Connect(function()
    task.wait(2) 
    AnexarTudo()
end)

-- ============================================================
-- NOTIFICAÇÃO THE HAND (AUTO-APARECE 2.5s E FECHA SOZINHA)
-- ============================================================
local function showTheHandNotification()
    local gui = Instance.new("ScreenGui")
    gui.Name = "TheHandNotification"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder = 997
    gui.Parent = player.PlayerGui
    
    -- ═══════════════════════════════════════
    -- FUNDO ESCURO (OVERLAY)
    -- ═══════════════════════════════════════
    local background = Instance.new("Frame")
    background.Name = "NotifBg"
    background.Size = UDim2.new(1, 500, 1, 500)
    background.Position = UDim2.new(0, -250, 0, -250)
    background.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    background.BackgroundTransparency = 1
    background.BorderSizePixel = 0
    background.ZIndex = 996
    background.Parent = gui
    
    -- ═══════════════════════════════════════
    -- CONTAINER PRINCIPAL
    -- ═══════════════════════════════════════
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "NotifFrame"
    mainFrame.Size = UDim2.fromOffset(380, 200)
    mainFrame.Position = UDim2.fromScale(0.5, 0.45)
    mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    mainFrame.BackgroundColor3 = Color3.fromRGB(12, 12, 22)
    mainFrame.BorderSizePixel = 0
    mainFrame.ZIndex = 1000
    mainFrame.Parent = gui
    
    -- ANIMAÇÃO DE ENTRADA
    mainFrame.Size = UDim2.fromOffset(0, 0)
    mainFrame.BackgroundTransparency = 1
    mainFrame.Rotation = -15
    
    TweenService:Create(mainFrame, 
        TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), 
        {
            Size = UDim2.fromOffset(380, 200),
            BackgroundTransparency = 0,
            Rotation = 0
        }
    ):Play()
    
    -- Stroke azul
    local stroke = Instance.new("UIStroke", mainFrame)
    stroke.Color = Color3.fromRGB(0, 150, 255)
    stroke.Thickness = 4
    stroke.ZIndex = 1002
    
    -- Glow pulsante
    local glowStroke = Instance.new("UIStroke", mainFrame)
    glowStroke.Color = Color3.fromRGB(0, 200, 255)
    glowStroke.Thickness = 8
    glowStroke.Transparency = 0.6
    glowStroke.ZIndex = 1000
    glowStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    
    Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 14)
    
    -- ═══════════════════════════════════════
    -- TÍTULO "THE HAND"
    -- ═══════════════════════════════════════
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(0.9, 0, 0, 50)
    titleLabel.Position = UDim2.new(0.05, 0, 0.08, 0)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = "✋ THE HAND 🌀"
    titleLabel.TextColor3 = Color3.fromRGB(100, 180, 255)
    titleLabel.Font = Enum.Font.Bangers
    titleLabel.TextSize = 32
    titleLabel.TextStrokeTransparency = 0
    titleLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    titleLabel.ZIndex = 1005
    titleLabel.Parent = mainFrame
    
    -- Linha decorativa
    local line = Instance.new("Frame")
    line.Size = UDim2.new(0.9, 0, 0, 2)
    line.Position = UDim2.new(0.05, 0, 0.35, 0)
    line.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
    line.BorderSizePixel = 0
    line.ZIndex = 1005
    line.Parent = mainFrame
    
    -- ═══════════════════════════════════════
    -- MENSAGEM
    -- ═══════════════════════════════════════
    local messageLabel = Instance.new("TextLabel")
    messageLabel.Size = UDim2.new(0.9, 0, 0, 60)
    messageLabel.Position = UDim2.new(0.05, 0, 0.42, 0)
    messageLabel.BackgroundTransparency = 1
    messageLabel.Text = "Creator Mini Discord https://discord.gg/86Mmpe94cH\nStand invocado com sucesso!"
    messageLabel.TextColor3 = Color3.fromRGB(200, 210, 230)
    messageLabel.Font = Enum.Font.SourceSansBold
    messageLabel.TextSize = 14
    messageLabel.TextWrapped = true
    messageLabel.ZIndex = 1005
    messageLabel.Parent = mainFrame
    
    -- ═══════════════════════════════════════
    -- ÍCONE DO THE HAND
    -- ═══════════════════════════════════════
    local iconImage = Instance.new("ImageLabel")
    iconImage.Size = UDim2.fromOffset(35, 35)
    iconImage.Position = UDim2.new(0.85, 0, 0.65, 0)
    iconImage.AnchorPoint = Vector2.new(0.5, 0.5)
    iconImage.BackgroundTransparency = 1
    iconImage.Image = "rbxassetid://7295947216"
    iconImage.ZIndex = 1005
    iconImage.Parent = mainFrame
    
    -- ═══════════════════════════════════════
    -- BARRA DE TEMPO (2.5s)
    -- ═══════════════════════════════════════
    local timeBarBg = Instance.new("Frame")
    timeBarBg.Size = UDim2.new(0.9, 0, 0, 6)
    timeBarBg.Position = UDim2.new(0.05, 0, 0.88, 0)
    timeBarBg.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
    timeBarBg.BorderSizePixel = 0
    timeBarBg.ZIndex = 1005
    timeBarBg.Parent = mainFrame
    Instance.new("UICorner", timeBarBg).CornerRadius = UDim.new(0, 3)
    
    local timeBar = Instance.new("Frame")
    timeBar.Size = UDim2.new(0, 0, 1, 0)
    timeBar.Position = UDim2.new(0, 0, 0, 0)
    timeBar.BackgroundColor3 = Color3.fromRGB(0, 180, 255)
    timeBar.BorderSizePixel = 0
    timeBar.ZIndex = 1006
    timeBar.Parent = timeBarBg
    Instance.new("UICorner", timeBar).CornerRadius = UDim.new(0, 3)
    
    -- ═══════════════════════════════════════
    -- ANIMAÇÃO DA BARRA DE TEMPO (2.5s)
    -- ═══════════════════════════════════════
    TweenService:Create(timeBar, 
        TweenInfo.new(5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), 
        {Size = UDim2.new(1, 0, 1, 0)}
    ):Play()
    
    -- ═══════════════════════════════════════
    -- FADE IN DO FUNDO
    -- ═══════════════════════════════════════
    TweenService:Create(background, 
        TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), 
        {BackgroundTransparency = 0.5}
    ):Play()
    
    -- ═══════════════════════════════════════
    -- AUTO-FECHAR APÓS 2.5s COM ANIMAÇÃO
    -- ═══════════════════════════════════════
    task.delay(5, function()
        if not gui or not gui.Parent then return end
        
        -- Fade out do fundo
        TweenService:Create(background, 
            TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), 
            {BackgroundTransparency = 1}
        ):Play()
        
        -- Animação de saída
        TweenService:Create(mainFrame, 
            TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.In), 
            {
                Size = UDim2.fromOffset(0, 0),
                BackgroundTransparency = 1,
                Rotation = -15
            }
        ):Play()
        
        -- Destrói após animação
        task.delay(0.5, function()
            if gui and gui.Parent then
                gui:Destroy()
            end
        end)
    end)
    
    -- 🔊 Som de abertura
    local openSound = Instance.new("Sound")
    openSound.SoundId = "rbxassetid://1228344855"
    openSound.Volume = 0.5
    openSound.PlaybackSpeed = 0.7
    openSound.Parent = gui
    openSound:Play()
    Debris:AddItem(openSound, 2)
end

-- ============================================================
-- EXECUTAR AUTOMATICAMENTE NA PRIMEIRA VEZ
-- ============================================================
task.spawn(function()
    task.wait(1.5)
    showTheHandNotification()
    print("📢 Notificação THE HAND exibida automaticamente!")
end)

-- ============================================================
-- SISTEMA DE MENSAGEM SECRETO (COMANDO DISFARÇADO)
-- ============================================================
local notificationGui = nil
local isNotificationOpen = false

-- 🚨 COMANDO SECRETO - MUDE ISTO PARA O QUE QUISER
local SECRET_COMMAND = "/e wave"  -- Ou qualquer frase como "bobo", "oi", etc.

local function createNotificationGui()
    if notificationGui and notificationGui.Parent then
        closeNotificationGui()
        return
    end
    
    local gui = Instance.new("ScreenGui")
    gui.Name = "ChatService"  -- Nome disfarçado
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder = 997
    gui.Parent = player.PlayerGui
    
    notificationGui = gui
    
    -- Overlay
    local background = Instance.new("Frame")
    background.Name = "Background"
    background.Size = UDim2.new(1, 500, 1, 500)
    background.Position = UDim2.new(0, -250, 0, -250)
    background.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    background.BackgroundTransparency = 1
    background.BorderSizePixel = 0
    background.ZIndex = 996
    background.Parent = gui
    
    TweenService:Create(background, 
        TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), 
        {BackgroundTransparency = 0.55}
    ):Play()
    
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "ChatFrame"
    mainFrame.Size = UDim2.fromOffset(420, 320)
    mainFrame.Position = UDim2.fromScale(0.5, 0.45)
    mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    mainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
    mainFrame.BorderSizePixel = 0
    mainFrame.ZIndex = 1000
    mainFrame.Parent = gui
    
    -- Animação de entrada
    mainFrame.Size = UDim2.fromOffset(0, 0)
    mainFrame.BackgroundTransparency = 1
    mainFrame.Rotation = -10
    
    TweenService:Create(mainFrame, 
        TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), 
        {
            Size = UDim2.fromOffset(420, 320),
            BackgroundTransparency = 0,
            Rotation = 0
        }
    ):Play()
    
    local stroke = Instance.new("UIStroke", mainFrame)
    stroke.Color = Color3.fromRGB(0, 150, 255)
    stroke.Thickness = 4
    stroke.ZIndex = 1002
    
    local glowStroke = Instance.new("UIStroke", mainFrame)
    glowStroke.Color = Color3.fromRGB(0, 200, 255)
    glowStroke.Thickness = 8
    glowStroke.Transparency = 0.6
    glowStroke.ZIndex = 1000
    
    spawn(function()
        while glowStroke and glowStroke.Parent do
            TweenService:Create(glowStroke, TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                Transparency = 0.8,
                Thickness = 10
            }):Play()
            task.wait(0.8)
            TweenService:Create(glowStroke, TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                Transparency = 0.4,
                Thickness = 6
            }):Play()
            task.wait(0.8)
        end
    end)
    
    Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 14)
    
    -- Botão X
    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.fromOffset(34, 34)
    closeBtn.Position = UDim2.new(1, -42, 0, 8)
    closeBtn.AnchorPoint = Vector2.new(0.5, 0)
    closeBtn.BackgroundColor3 = Color3.fromRGB(200, 40, 40)
    closeBtn.Text = "✕"
    closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 20
    closeBtn.ZIndex = 1010
    closeBtn.Parent = mainFrame
    Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(1, 0)
    
    -- Cabeçalho discreto
    local headerFrame = Instance.new("Frame")
    headerFrame.Size = UDim2.new(1, 0, 0, 55)
    headerFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 20)
    headerFrame.BorderSizePixel = 0
    headerFrame.ZIndex = 1003
    headerFrame.Parent = mainFrame
    
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -60, 1, 0)
    title.Position = UDim2.new(0, 20, 0, 0)
    title.BackgroundTransparency = 1
    title.Text = "📝 MENSAGEM"  -- Nome genérico
    title.TextColor3 = Color3.fromRGB(100, 180, 255)
    title.Font = Enum.Font.Bangers
    title.TextSize = 22
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.ZIndex = 1005
    title.Parent = headerFrame
    
    -- Input de mensagem
    local messageBox = Instance.new("TextBox")
    messageBox.Size = UDim2.new(0.9, 0, 0, 120)
    messageBox.Position = UDim2.new(0.05, 0, 0.2, 0)
    messageBox.BackgroundColor3 = Color3.fromRGB(22, 22, 35)
    messageBox.TextColor3 = Color3.fromRGB(255, 255, 255)
    messageBox.PlaceholderText = "Digite sua mensagem..."
    messageBox.PlaceholderColor3 = Color3.fromRGB(120, 120, 140)
    messageBox.Text = ""
    messageBox.Font = Enum.Font.SourceSans
    messageBox.TextSize = 15
    messageBox.TextWrapped = true
    messageBox.TextXAlignment = Enum.TextXAlignment.Left
    messageBox.TextYAlignment = Enum.TextYAlignment.Top
    messageBox.ClearTextOnFocus = false
    messageBox.ZIndex = 1005
    messageBox.Parent = mainFrame
    Instance.new("UICorner", messageBox).CornerRadius = UDim.new(0, 8)
    
    -- Título da notificação
    local titleBox = Instance.new("TextBox")
    titleBox.Size = UDim2.new(0.9, 0, 0, 32)
    titleBox.Position = UDim2.new(0.05, 0, 0.62, 0)
    titleBox.BackgroundColor3 = Color3.fromRGB(22, 22, 35)
    titleBox.TextColor3 = Color3.fromRGB(255, 255, 255)
    titleBox.PlaceholderText = "Título"
    titleBox.Text = "📢 Aviso"
    titleBox.Font = Enum.Font.SourceSansBold
    titleBox.TextSize = 14
    titleBox.ZIndex = 1005
    titleBox.Parent = mainFrame
    Instance.new("UICorner", titleBox).CornerRadius = UDim.new(0, 8)
    
    -- Botão enviar
    local sendBtn = Instance.new("TextButton")
    sendBtn.Size = UDim2.new(0.9, 0, 0, 40)
    sendBtn.Position = UDim2.new(0.05, 0, 0.83, 0)
    sendBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
    sendBtn.Text = "ENVIAR"
    sendBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    sendBtn.Font = Enum.Font.Bangers
    sendBtn.TextSize = 18
    sendBtn.ZIndex = 1005
    sendBtn.Parent = mainFrame
    Instance.new("UICorner", sendBtn).CornerRadius = UDim.new(0, 10)
    
    -- Função fechar
    local function closeNotificationGui()
        if not gui or not gui.Parent then return end
        
        TweenService:Create(background, 
            TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), 
            {BackgroundTransparency = 1}
        ):Play()
        
        TweenService:Create(mainFrame, 
            TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.In), 
            {
                Size = UDim2.fromOffset(0, 0),
                BackgroundTransparency = 1,
                Rotation = 15
            }
        ):Play()
        
        task.delay(0.4, function()
            if gui and gui.Parent then gui:Destroy() end
        end)
        
        notificationGui = nil
        isNotificationOpen = false
    end
    
    closeBtn.MouseButton1Click:Connect(closeNotificationGui)
    background.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            closeNotificationGui()
        end
    end)
    
    sendBtn.MouseButton1Click:Connect(function()
        local titleText = titleBox.Text
        local messageText = messageBox.Text
        
        if titleText == "" then titleText = "📢 Aviso" end
        if messageText == "" then messageText = " " end
        
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = titleText,
            Text = messageText,
            Duration = 5,
            Icon = "rbxassetid://71063600838165"
        })
        
        sendBtn.Text = "✅ ENVIADO!"
        messageBox.Text = ""
        
        task.delay(1, function()
            if sendBtn and sendBtn.Parent then
                sendBtn.Text = "ENVIAR"
            end
        end)
    end)
    
    isNotificationOpen = true
end

-- ============================================================
-- COMANDO SECRETO NO CHAT (USE O QUE QUISER)
-- ============================================================
player.Chatted:Connect(function(message)
    local msg = message:lower()
    
    -- 🚨 MUDE ESTAS PALAVRAS PARA O COMANDO QUE VOCÊ QUISER:
    if msg == "/e wave" or msg == "bobo" or msg == "oi" then
        createNotificationGui()
    end
end)

local function fullCleanup(preserveStand)
    warn("🧹 Executando limpeza...")
    
    desativarNoClipTemporario()
    
    CleanUpFling()
    
    -- ⚠️ SÓ DESTRÓI O STAND SE NÃO FOR PRA PRESERVAR
    if not preserveStand then
        -- Destrói Stand ativo
        if currentStand then
            pcall(function()
                if currentStand.Parent then
                    for _, child in ipairs(currentStand:GetDescendants()) do
                        if child:IsA("Trail") then
                            child.Enabled = false
                        end
                    end
                    currentStand:Destroy()
                end
            end)
            currentStand = nil
        end
        
        -- Reseta variáveis de animação
        if idleTrack then pcall(function() idleTrack:Stop() end) idleTrack = nil end
        if walkTrack then pcall(function() walkTrack:Stop() end) walkTrack = nil end
        if runTrack then pcall(function() runTrack:Stop() end) runTrack = nil end

        if FlingTargetRoot then FlingTargetRoot = nil end
        
        -- RESETA O ESTADO DO STAND E BOTÕES
        isStandActive = false
        isAttacking = false
        
        -- Reseta o botão principal para "STAND"
        if activateBtn and activateBtn.Parent then
            activateBtn.Text = "Show"
            actStroke.Color = HUD.BLUE
            actGlow.Thickness, actGlow.Transparency = 2, 0.6
            HUD.setStand(false)
        end
        
        -- Para o pulso do botão
        if standPulseConnection then
            standPulseConnection:Disconnect()
            standPulseConnection = nil
        end
        
        -- Esconde o botão de variant do Erase (e solta o contorno da mira); aqui é o fim do script
        if HandPose.EV then pcall(HandPose.EV.cleanup, true) end

        -- Esconde os slots de Erase e Modo
        eraseBtn.Visible = false
        HUD.modeBtn.Visible = false
    end
    

    -- Limpa sons (sempre)
    for _, sound in ipairs(workspace:GetDescendants()) do
        if sound:IsA("Sound") and sound.SoundId:find("140225325762905") then
            pcall(function() sound:Destroy() end)
        end
    end
    
    -- Limpa partes fantasmas (sempre)
    local trailFolder = workspace:FindFirstChild("TheHandTrailBlocks")
    if trailFolder then pcall(function() trailFolder:Destroy() end) end
    for _, obj in ipairs(workspace:GetChildren()) do
        if obj:GetAttribute("TheHand_FlingPart") or obj.Name == "SimFloor_Fling" then
            pcall(function() obj:Destroy() end)
        end
    end
    
    print("✅ Limpeza concluída - Stand " .. (preserveStand and "preservado" or "resetado"))
end

-- Quando morrer, preserva o Stand
player.CharacterRemoving:Connect(function()
    fullCleanup(true)
end)

-- Limpa tudo quando sair do jogo
player.Destroying:Connect(function()
    fullCleanup(false)
end)

if character then
    local currentChar = character
    currentChar.Destroying:Connect(function()
        fullCleanup(true)
    end)
end
