-- AVISO: NAO ADICIONAR COMENTARIOS NESTE SCRIPT. Todos os comentarios foram removidos de proposito e nao devem ser reinseridos.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local rad, sin, cos, clamp = math.rad, math.sin, math.cos, math.clamp

local SMOOTH_FACTOR = 0.25
local loopConnectionRender = nil
local loopConnectionStepped = nil

local typingMode = false
local typingTimer = 0
local currentEmote = nil
local emoteTimer = 0
local emoteDuration = 3

local apontarCamera = false
local APONTAR_MAX_YAW = 90
local APONTAR_MAX_PITCH = 90

local freezeEmote = false

local animConfig = {
	direita = true,
	esquerda = true,
	torso = false,
	cabeca = false,
	pernas = false,
}

local EMOTES_TOGGLE = {
	["Braços Cruzados"] = true, ["Deitado de Frente"] = true,
	Sentar = true, Ajoelhar = true, Dormir = true, Dormir2 = true, Relaxar = true,
	["Pirulito"] = true, ["Gatinho"] = true, Treino = true, Teleporte = true,
	["Boquinha M"] = true, ["Boquinha F"] = true,
}

local EMOTES_IMOVEIS = {
	Sentido = true, ["Braços Cruzados"] = true, ["Deitado de Frente"] = true,
	Sentar = true, Ajoelhar = true, Dormir = true, Dormir2 = true, Relaxar = true,
	["Pirulito"] = true, ["Gatinho"] = true, Treino = true, Kamehameha = true, ["Super Saiyajin"] = true,
	["Boquinha M"] = true, ["Boquinha F"] = true,
}

local EMOTES_CORPO = {
	Bow = true, ["Deitado de Frente"] = true, Sentar = true, Ajoelhar = true, Dormir = true, Dormir2 = true,
	["Gatinho"] = true,
}

local EMOTES_BAIXOS = {
	Sentar = -1.5, Ajoelhar = -1.2, Dormir = -2.5, Dormir2 = -2.5,
	["Gatinho"] = 0, -- pose já tem a descida embutida (torso pz -1.59); -0.9 afundava membros no chão
}

local DORMIR = {
	emotes = { Dormir = true, Dormir2 = true },
	zzzQtd = 3,
	zzzTempo = 3.2,
	zzzAltura = 3.5,
	zzzTamanho = 1.6,
	zzzCor = Color3.fromRGB(190, 220, 255),
	zzzContorno = Color3.fromRGB(45, 75, 150),
}

local RELAX = {
	emotes = { Relaxar = true },
	delay = 10,
	buildup = 12,
	maxRate = 45,
	minRate = 3,
	partSize = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.14),
		NumberSequenceKeypoint.new(0.4, 0.22),
		NumberSequenceKeypoint.new(1, 0.06),
	}),
	lifetime = NumberRange.new(0.5, 1.1),

	speed = NumberRange.new(0.8, 2.2),
	spread = 10,
	cor = Color3.fromRGB(255, 250, 245),

	texturaParticula = "rbxassetid://128887072856049",

	transparencia = 0.28,

	texturaChao = "rbxassetid://116805447475504",
	pocasMax = 14,
	pocaDuracao = 4.5,
	pocaSpawnInterval = 0.16,
	pocaTamanhoMin = 0.28,
	pocaTamanhoMax = 0.55,

	rubExtra = 0.14,
	rubVelExtra = 5,
	tremor = 0.035,

	soundId = "rbxassetid://122039713538884",
	soundVolume = 0.5,
}

local relaxTempo = 0
local relaxSoundPlayed = false

local KAME = {
	ciclo = 5,           
	tFase2 = 0.85,       
	tFase3 = 2.7,        
	somRecarga = "rbxassetid://1370232812",
	somDisparo = "rbxassetid://79853512837585",
	volume = 1,

	fadeEntrada = 0.18,  
	fadeSaida = 0.45,    
	fadeParar = 0.3,     

	cor = Color3.fromRGB(70, 180, 255),
	corNucleo = Color3.fromRGB(235, 250, 255),
	alcance = 80,        
	raio = 3.2,          
	bolaMax = 3.4,       
	trailTex = "rbxassetid://6561033515",
	trailQtd = 28,       
	trailRaio = 5,       
	trailTransp = 0.35,  
	camDur = 0.55,       
	fovPuxa = 14,        
	camPuxa = 1.2,       
	shakeForca = 0.18,   
	shakeAng = 0.012,    
	ventoQtd = 22,       
	ventoCasca = 0.82,   
	flingForca = 250,    
	flingCima = 60,      
	flingGiro = 30,      
	bolaCorFim = Color3.fromRGB(240, 252, 255),
	recuoVel = 32,       
	recuoDur = 0.32,     
	feixeTex = "rbxassetid://6561033515",
	feixeTexLen = 6,     
	feixeTexVel = 10,    
	repelRaio = 14,      
	repelForca = 90,     
	repelGiro = 15,      
	bolaFrente = 0,      
	fxEntrada = 0.25,
	fxSaida = 0.4,
}

KAME.victory = {
	keyframe = 3,                             
	somId = "rbxassetid://81440297692832",
	volume = 1,
	texto = "VICTORYY!",                      
	emocao = "victory",                       
	intensidade = 3,                          
	leitura = 1.2,                            
}

local Pegar = {
	ativo = false,
	pesado = false,
	usaDireita = false,
	usaEsquerda = false,
	alvoDir = Vector3.new(1.5, 0.6, -2),
	alvoEsq = Vector3.new(-1.5, 0.6, -2),

	massaLeve = 40,
	massaMax = 50000,
	puxarTempo = 0.2,
	somPouso = "rbxassetid://83323788759262",
	volumePouso = 0.3,
	alcance = 2.4,
	lentidaoLeve = 0.9,
	lentidaoPesado = 0.6,
}

local TELE = {
	cooldown = 3,

	vfx = true,
	camDeslizar = true,   
	camDur = 0.3,         
	preparo = 0.55,       
	piscaSaida = { 0.05, 0.14, 0.25, 0.37, 0.5 },  
	piscaChegada = { 0.01, 0.025, 0.04, 0.055, 0.07, 0.085, 0.1 },
	sons = { "rbxassetid://130812445847353", "rbxassetid://124934430745275" },
	volume = 1,
}

local CITACAO_AMP = 0.3
local CITACAO_VEL = 6

local defaultEmotes = {
	["Tchau"] = {
		dir = { x = 4, y = -78, z = 180, px = 0.4, py = 0.3, pz = 0.5 }, palmaDir = { x = 0, y = 0, z = 0 },
		dedosDir = { {0,0}, {0,0}, {0,0}, {0,0}, {0,0} }, afastDir = 0,
		esq = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, palmaEsq = { x = 0, y = 0, z = 0 },
		dedosEsq = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastEsq = 0
	},
	["Paz"] = {
		dir = { x = 43, y = 69, z = 120, px = 0.0, py = -0.6, pz = 0.0 }, palmaDir = { x = 0, y = 0, z = 0 },
		dedosDir = { {53,65}, {0,0}, {0,0}, {85,90}, {85,90} }, afastDir = 20,
		esq = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, palmaEsq = { x = 0, y = 0, z = 0 },
		dedosEsq = { {0,0}, {0,0}, {0,0}, {0,0}, {0,0} }, afastEsq = 0
	},
	["Sim"] = {
		dir = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, palmaDir = { x = 0, y = 0, z = 0 },
		dedosDir = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastDir = 0,
		esq = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, palmaEsq = { x = 0, y = 0, z = 0 },
		dedosEsq = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastEsq = 0
	},
	["Maçaneta"] = {
		dir = { x = 45, y = 29, z = 26, px = 0, py = 0, pz = 0 }, palmaDir = { x = 0, y = 0, z = 0 },
		dedosDir = { {5,70}, {18,71}, {17,72}, {17,71}, {18,70} }, afastDir = 0,
		esq = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, palmaEsq = { x = 0, y = 0, z = 0 },
		dedosEsq = { {15,15}, {15,15}, {15,15}, {15,15}, {15,15} }, afastEsq = 0,
		cabeca = { x = 0, y = 0, z = 0 }, torso = { x = 0, y = 0, z = 0 },
		pernaDir = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, pernaEsq = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }
	},
	["Bow"] = {
		animado = true, duracao = 1, loop = true, suave = true,
		usa = { cabeca = true, torso = true, pernas = true },
		frames = {
			{ t = 0,
				dir = { x = -11, y = 0, z = 165, px = 0.58, py = -1.28, pz = -1.16 }, palmaDir = { x = 0, y = 0, z = -7 },
				dedosDir = { {34,56,-247,10,0,0,0,0}, {6,46}, {0,64}, {8,55}, {10,36} }, afastDir = 0,
				esq = { x = -11, y = 0, z = -165, px = -0.58, py = -1.28, pz = -1.16 }, palmaEsq = { x = 0, y = 0, z = 7 },
				dedosEsq = { {34,56,-247,10,0,0,0,0}, {6,46}, {0,64}, {8,55}, {10,36} }, afastEsq = 0,
				cabeca = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, torso = { x = -16, y = 0, z = 0, px = 0, py = 0, pz = -1.45 },
				pernaDir = { x = 3, y = 21, z = -106, px = 0.37, py = -0.17, pz = 0.16 }, pernaEsq = { x = 3, y = -21, z = 106, px = -0.37, py = -0.17, pz = 0.16 } },
			{ t = 0.3,
				dir = { x = -15.25, y = 12, z = 155, px = 0.66, py = -1.31, pz = -0.94 }, palmaDir = { x = 10, y = 0, z = 0 },
				dedosDir = { {34,56,-247,10,0,0,0,0}, {24,31}, {25,34}, {27,36}, {21,43} }, afastDir = 0,
				esq = { x = -15.25, y = -12, z = -155, px = -0.66, py = -1.31, pz = -0.94 }, palmaEsq = { x = 10, y = 0, z = 0 },
				dedosEsq = { {34,56,-247,10,0,0,0,0}, {24,31}, {25,34}, {27,36}, {21,43} }, afastEsq = 0,
				cabeca = { x = 16, y = 0, z = 0, px = 0, py = -0.15, pz = 0.01 }, torso = { x = -8.87, y = 0, z = 0, px = 0, py = 0.06, pz = -1.45 },
				pernaDir = { x = 3, y = 21, z = -98.87, px = 0.51, py = -0.11, pz = 0.16 }, pernaEsq = { x = 3, y = -21, z = 98.87, px = -0.51, py = -0.11, pz = 0.16 } },
			{ t = 0.6,
				dir = { x = -13, y = 0, z = 165, px = 0.5, py = -1.31, pz = -1.12 }, palmaDir = { x = 0, y = 0, z = 10 },
				dedosDir = { {34,56,-247,10,0,0,0,0}, {41,24}, {36,33.99}, {38,35.99}, {50,23} }, afastDir = 0,
				esq = { x = -27.99, y = 0, z = -165, px = -0.65, py = -1.34, pz = -0.53 }, palmaEsq = { x = 0, y = 0, z = -10 },
				dedosEsq = { {34,56,-247,10,0,0,0,0}, {41,24}, {36,33.99}, {38,35.99}, {50,23} }, afastEsq = 0,
				cabeca = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, torso = { x = -8.87, y = 0, z = 0, px = 0, py = 0.06, pz = -1.45 },
				pernaDir = { x = 3, y = 21, z = -98.87, px = 0.51, py = -0.11, pz = 0.16 }, pernaEsq = { x = 3, y = -21, z = 98.87, px = -0.51, py = -0.11, pz = 0.16 } },
		},
	},
	["Dedo"] = {
		dir = { x = 66, y = 72, z = 107, px = 0.04, py = -0.97, pz = 0 }, palmaDir = { x = 0, y = 4, z = 0 },
		dedosDir = { {60,70}, {90,90}, {0,0}, {90,90}, {90,90} }, afastDir = 0,
		esq = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, palmaEsq = { x = 0, y = 0, z = 0 },
		dedosEsq = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastEsq = 0,
		cabeca = { x = 0, y = 0, z = 0 }, torso = { x = 0, y = 0, z = 0 },
		pernaDir = { x = 0, y = 0, z = 0 }, pernaEsq = { x = 0, y = 0, z = 0 }
	},
	["Citação"] = {
		dir = { x = 0, y = 64, z = 80, px = 0.45, py = -0.24, pz = 0.47 }, palmaDir = { x = 0, y = 90, z = 0 },
		dedosDir = { {90,90}, {0,0}, {90,90}, {90,90}, {90,90} }, afastDir = 0,
		esq = { x = 0, y = -23, z = -80, px = 0, py = 0, pz = 0 }, palmaEsq = { x = 0, y = -90, z = 0 },
		dedosEsq = { {28,31}, {28,60}, {0,0}, {0,0}, {0,0} }, afastEsq = 0,
		cabeca = { x = 0, y = 0, z = 0 }, torso = { x = 0, y = 0, z = 0 },
		pernaDir = { x = 0, y = 0, z = 0 }, pernaEsq = { x = 0, y = 0, z = 0 }
	},
	["Sentido"] = {
		dir = { x = -23, y = -61, z = -42, px = -0.01, py = -0.24, pz = -0.6 }, palmaDir = { x = 0, y = 0, z = 0 },
		dedosDir = { {0,0}, {0,0}, {0,0}, {0,0}, {0,0} }, afastDir = 0,
		esq = { x = -7, y = 61, z = 29, px = 0.27, py = -0.16, pz = -0.39 }, palmaEsq = { x = 0, y = 0, z = 0 },
		dedosEsq = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastEsq = 0,
		cabeca = { x = -19, y = 0, z = 0 }, torso = { x = 13, y = 0, z = 0 },
		pernaDir = { x = 2, y = -20, z = 11 }, pernaEsq = { x = -3, y = 20, z = -11 }
	},
	["Convidando"] = {
		dir = { x = -30, y = 6, z = 110, px = 0.2, py = -0.58, pz = -0.29 }, palmaDir = { x = 0, y = -90, z = 0 },
		dedosDir = { {60,60}, {40,40}, {90,90}, {90,90}, {90,90} }, afastDir = 0,
		esq = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, palmaEsq = { x = 0, y = 0, z = 0 },
		dedosEsq = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastEsq = 0,
		cabeca = { x = 0, y = 0, z = 0 }, torso = { x = 0, y = 0, z = 0 },
		pernaDir = { x = 0, y = 0, z = 0 }, pernaEsq = { x = 0, y = 0, z = 0 }
	},
	["Cala a Boca"] = {
		dir = { x = -39, y = -5, z = 144, px = 0.13, py = -1.35, pz = -0.55 }, palmaDir = { x = 0, y = 0, z = 0 },
		dedosDir = { {60,60}, {0,0}, {90,90}, {90,90}, {90,90} }, afastDir = 0,
		esq = { x = 0, y = -15, z = -122, px = 0, py = 0, pz = 0 }, palmaEsq = { x = -2, y = -90, z = 0 },
		dedosEsq = { {20,25}, {40,35}, {40,35}, {40,35}, {40,35} }, afastEsq = 0,
		cabeca = { x = -3, y = 0, z = 0 }, torso = { x = 0, y = 0, z = 0 },
		pernaDir = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, pernaEsq = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }
	},
	["Deitado de Frente"] = {
		dir = { x = -180, y = -118, z = -59, px = 0.21, py = 0, pz = 0 }, palmaDir = { x = 0, y = 0, z = 0 },
		dedosDir = { {15,20}, {25,35}, {25,35}, {25,35}, {25,35} }, afastDir = 0,
		esq = { x = -180, y = 119, z = 39, px = -0.33, py = 0.27, pz = 0 }, palmaEsq = { x = 0, y = 0, z = 0 },
		dedosEsq = { {15,20}, {25,35}, {25,35}, {25,35}, {25,35} }, afastEsq = 0,
		cabeca = { x = -86, y = 0, z = 0 }, torso = { x = 90, y = 0, z = 0 },
		pernaDir = { x = -25, y = 0, z = 15, px = 0, py = 0.3, pz = 0.07 }, pernaEsq = { x = -25, y = 0, z = -13, px = 0, py = 0.3, pz = 0.07 }
	},
	["Sentar"] = {
		dir = { x = -27, y = -2, z = 14, px = 0, py = -0.65, pz = 0 }, palmaDir = { x = 0, y = 0, z = 0 },
		dedosDir = { {10,10,0,0,41,0,0,0}, {10,10,0,0,7,0,0,0}, {10,10,0,0,35,0,0,0}, {10,13,0,0,35,0,0,0}, {0,8,0,0,24,0,0,0} }, afastDir = 0,
		esq = { x = -27, y = 2, z = -14, px = 0, py = -0.65, pz = 0 }, palmaEsq = { x = 0, y = 0, z = 0 },
		dedosEsq = { {10,10,0,0,41,0,0,0}, {10,10,0,0,7,0,0,0}, {10,10,0,0,35,0,0,0}, {10,13,0,0,35,0,0,0}, {0,8,0,0,24,0,0,0} }, afastEsq = 0,
		cabeca = { x = 0, y = 0, z = 0 }, torso = { x = 0, y = 0, z = 0 },
		pernaDir = { x = -4, y = -22, z = 90, px = 0, py = 0, pz = 0 }, pernaEsq = { x = -4, y = 22, z = -90, px = 0, py = 0, pz = 0 }
	},
	["Ajoelhar"] = {
		dir = { x = -6, y = 0, z = 10, px = 0.03, py = -0.22, pz = 0 }, palmaDir = { x = 0, y = 0, z = 0 },
		dedosDir = { {0,9,0,0,-9,0,0,0}, {10,10}, {10,10}, {10,10}, {10,10} }, afastDir = 0,
		esq = { x = -20, y = -46, z = -77, px = -0.17, py = -0.25, pz = 0 }, palmaEsq = { x = 14, y = 1, z = 11 },
		dedosEsq = { {25,23,0,-90,0,0,0,0}, {10,10,0,0,-35,0,0,0}, {10,10,0,0,-39,0,0,0}, {10,10,0,0,-43,0,0,0}, {10,10,0,0,-56,0,0,0} }, afastEsq = 11,
		cabeca = { x = 7, y = -1, z = 4 }, torso = { x = 10, y = 0, z = 0 },
		pernaDir = { x = -2, y = 14, z = -85, px = 1.03, py = -0.36, pz = -0.01 }, pernaEsq = { x = 0, y = -1, z = 7, px = -1.15, py = 1.05, pz = 0 }
	},
	["Dormir"] = {
		animado = true, duracao = 60, loop = true, suave = true,
		usa = { cabeca = true, torso = true, pernas = true },
		frames = {
			{ t = 0,
				dir = { x = -6, y = 0, z = 0, px = 0, py = 0, pz = 0 }, palmaDir = { x = 0, y = 0, z = 0 },
				dedosDir = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastDir = 0,
				esq = { x = -6, y = 0, z = 0, px = 0, py = 0, pz = 0 }, palmaEsq = { x = 0, y = 0, z = 0 },
				dedosEsq = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastEsq = 0,
				cabeca = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, torso = { x = -90, y = 0, z = 0, px = 0, py = 0, pz = 0 },
				pernaDir = { x = -5, y = 0, z = 0, px = 0, py = 0, pz = 0 }, pernaEsq = { x = -5, y = 0, z = 0, px = 0, py = 0, pz = 0 } },
			{ t = 0.3,
				dir = { x = -57, y = -4, z = 190, px = -0.24, py = -0.3, pz = 0.08 }, palmaDir = { x = 0, y = 0, z = 0 },
				dedosDir = { {10,10}, {6,38}, {10,36}, {10,28}, {10,23} }, afastDir = 0,
				esq = { x = -57, y = 4, z = -190, px = 0.24, py = -0.3, pz = 0.08 }, palmaEsq = { x = 0, y = 0, z = 0 },
				dedosEsq = { {10,10}, {6,38}, {10,36}, {10,28}, {10,23} }, afastEsq = 0,
				cabeca = { x = 16, y = 0, z = 0, px = 0, py = -0.06, pz = 0 }, torso = { x = -80, y = 0, z = 0, px = 0, py = 0, pz = 0 },
				pernaDir = { x = -5, y = 0, z = 9, px = 0, py = 0, pz = 0 }, pernaEsq = { x = -5, y = 0, z = -9, px = 0, py = 0, pz = 0 } },
			{ t = 60,
				dir = { x = -57, y = -4, z = 190, px = -0.24, py = -0.3, pz = 0.08 }, palmaDir = { x = 0, y = 0, z = 0 },
				dedosDir = { {10,10}, {6,38}, {10,36}, {10,28}, {10,23} }, afastDir = 0,
				esq = { x = -57, y = 4, z = -190, px = 0.24, py = -0.3, pz = 0.08 }, palmaEsq = { x = 0, y = 0, z = 0 },
				dedosEsq = { {10,10}, {6,38}, {10,36}, {10,28}, {10,23} }, afastEsq = 0,
				cabeca = { x = 16, y = 0, z = 0, px = 0, py = -0.06, pz = 0 }, torso = { x = -80, y = 0, z = 0, px = 0, py = 0, pz = 0 },
				pernaDir = { x = -5, y = 0, z = 9, px = 0, py = 0, pz = 0 }, pernaEsq = { x = -5, y = 0, z = -9, px = 0, py = 0, pz = 0 } },
		},
	},
	["Dormir2"] = {
		dir = { x = 43, y = 67, z = 36, px = 0, py = 0, pz = 0 }, palmaDir = { x = -4, y = 0, z = 0 },
		dedosDir = { {70,90}, {17,13}, {20,10}, {14,19}, {17,29} }, afastDir = 0,
		esq = { x = 56, y = -107, z = -134, px = 0, py = 0, pz = 0 }, palmaEsq = { x = 0, y = 180, z = 1 },
		dedosEsq = { {90,8,-1,-78,-13,0.02,-0.08,0}, {10,22,-26,4,0,0,0,0}, {12,17,-29,9,0,0,0,0}, {14,44,-39,0,0,0,0,0}, {90,90} }, afastEsq = 6,
		cabeca = { x = -6, y = -25, z = 9, px = -0.05, py = 0, pz = 0 }, torso = { x = -78, y = 0, z = 90, px = 0, py = 0, pz = 0 },
		pernaDir = { x = -14, y = 15, z = 19, px = 0.01, py = -0.02, pz = 0.12 }, pernaEsq = { x = 13, y = 0, z = 0, px = 0, py = 0, pz = 0 },
		itens = {
			{ tipo = "acessorio", id = "17135170320", parte = "Left Arm", pos = { x = -0.05, y = -0.41, z = 0.48 }, rot = { x = -36, y = 85, z = 12 }, size = { x = 1, y = 1, z = 1 } },
		}
	},
	["Braços Cruzados"] = {
		dir = { x = -20, y = 60, z = 88, px = 0.23, py = -0.31, pz = -0.29 }, palmaDir = { x = 0, y = 0, z = 0 },
		dedosDir = { {40,50}, {40,50}, {40,50}, {40,50}, {40,50} }, afastDir = 0,
		esq = { x = 0, y = -60, z = -82, px = -0.38, py = -0.35, pz = -0.11 }, palmaEsq = { x = 0, y = 0, z = 0 },
		dedosEsq = { {40,50}, {40,50}, {40,50}, {40,50}, {40,50} }, afastEsq = 0,
		cabeca = { x = -6, y = 8, z = 0 }, torso = { x = 0, y = 0, z = 0 },
		pernaDir = { x = -3, y = -12, z = 0, px = 0, py = 0, pz = 0 }, pernaEsq = { x = -2, y = 14, z = 0, px = 0, py = 0, pz = 0 }
	},
	["Relaxar"] = {
		dir = { x = -84, y = 103, z = 98, px = 0.14, py = 0.14, pz = -0.19 }, palmaDir = { x = 10, y = 4, z = 0 },
		dedosDir = { {70,55}, {26,46,17,0,0,0,0,0}, {16,50}, {50,60}, {40,50} }, afastDir = 0,
		esq = { x = 171, y = 180, z = -143, px = 0.61, py = -0.6, pz = -0.36 }, palmaEsq = { x = 0, y = -20, z = -5 },
		dedosEsq = { {27,32,0,0,30,0,0,0}, {0,80,0,0,90,0,0,0}, {0,65,0,0,75,0,0,0}, {0,60,0,0,52,0,0,0}, {0,39,0,0,11,0,0,0} }, afastEsq = 8,
		cabeca = { x = 12, y = -5, z = 0 }, torso = { x = -16, y = 0, z = 0, px = 0, py = 0, pz = -1.15 },
		pernaDir = { x = -19, y = -60, z = -6, px = 0.09, py = 0.86, pz = 0 }, pernaEsq = { x = -19, y = 60, z = 6, px = -0.09, py = 0.91, pz = 0 }
	},

	["Pirulito"] = {
		dir = { x = 69, y = 96, z = 81, px = 0.05, py = -1.16, pz = -0.39 }, palmaDir = { x = 0, y = 0, z = 0 },
		dedosDir = { {50,55}, {18,63}, {70,80}, {75,85}, {80,90} }, afastDir = 0,
		esq = { x = 19, y = -23, z = -12, px = 0.31, py = -0.02, pz = -0.15 }, palmaEsq = { x = 0, y = 0, z = 0 },
		dedosEsq = { {12,12}, {4,12,-10,0,20,0,0,0}, {12,12,-6,-7,42,0,0,0}, {12,12,-9,-8,39,0,0,0}, {30,9,-5,-23,52,0,0,0} }, afastEsq = 0,
		cabeca = { x = -8, y = 12, z = 0 }, torso = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 },
		pernaDir = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, pernaEsq = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }
	},

	-- DUPLA: EU = "Boquinha M" | BONECO = "Boquinha F"
	["Boquinha M"] = {
		animado = true, duracao = 2, loop = true, suave = true,
		dupla = { parceiro = "Boquinha F", dist = 3, lado = 0, altura = 0, giro = 180, toque = true, velPainel = true },
		usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
		frames = {
			{ t = 0,
				usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
				dir = { x = -11, y = 33, z = 69, px = 0.14, py = -0.11, pz = 0 }, palmaDir = { x = 0, y = 0, z = 0 },
				dedosDir = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastDir = 0,
				esq = { x = -11, y = -33, z = -69, px = -0.14, py = -0.11, pz = 0 }, palmaEsq = { x = 0, y = 0, z = 0 },
				dedosEsq = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastEsq = 0,
				cabeca = { x = 37, y = 0, z = 0, px = 0, py = 0, pz = 0 }, torso = { x = -13, y = 0, z = 0, px = 0, py = 0, pz = 0 },
				pernaDir = { x = -6, y = -18, z = -13, px = 0, py = 0, pz = 0 }, pernaEsq = { x = -6, y = 18, z = 13, px = 0, py = 0, pz = 0 } },
			{ t = 1,
				usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
				dir = { x = -23, y = 37, z = 88, px = 0, py = -0.4, pz = 0 }, palmaDir = { x = 0, y = 0, z = 0 },
				dedosDir = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastDir = 0,
				esq = { x = -23, y = -37, z = -88, px = 0, py = -0.4, pz = 0 }, palmaEsq = { x = 0, y = 0, z = 0 },
				dedosEsq = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastEsq = 0,
				cabeca = { x = 45, y = 0, z = 0, px = 0, py = 0, pz = 0 }, torso = { x = -13, y = 0, z = 0, px = 0, py = 0, pz = 0 },
				pernaDir = { x = -6, y = -18, z = -13, px = 0, py = 0, pz = 0 }, pernaEsq = { x = -6, y = 18, z = 13, px = 0, py = 0, pz = 0 } },
		},
	},
	-- BONECO = "Boquinha F"
	["Boquinha F"] = {
		animado = true, duracao = 2, loop = true, suave = true,
		parceiroDe = "Boquinha M",
		usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
		frames = {
			{ t = 0,
				usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
				dir = { x = -4, y = 21, z = 73, px = 0, py = 0, pz = 0 }, palmaDir = { x = 0, y = 0, z = 0 },
				dedosDir = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastDir = 0,
				esq = { x = -4, y = -21, z = -73, px = 0, py = 0, pz = 0 }, palmaEsq = { x = 0, y = 0, z = 0 },
				dedosEsq = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastEsq = 0,
				cabeca = { x = 25, y = 0, z = 0, px = 0, py = 0, pz = 0 }, torso = { x = -13, y = 0, z = 0, px = 0, py = -1.19, pz = -1.5 },
				pernaDir = { x = -1, y = 19, z = -100, px = 0.3, py = -0.08, pz = 0 }, pernaEsq = { x = -1, y = -19, z = 100, px = -0.3, py = -0.08, pz = 0 } },
			{ t = 1,
				usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
				dir = { x = -4, y = 21, z = 95, px = 0, py = 0, pz = -0.13 }, palmaDir = { x = 0, y = 0, z = 0 },
				dedosDir = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastDir = 0,
				esq = { x = -4, y = -21, z = -95, px = 0, py = 0, pz = -0.13 }, palmaEsq = { x = 0, y = 0, z = 0 },
				dedosEsq = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastEsq = 0,
				cabeca = { x = 25, y = 0, z = 0, px = 0, py = 0, pz = 0 }, torso = { x = 2, y = 0, z = 0, px = 0, py = -1.19, pz = -1.78 },
				pernaDir = { x = -1, y = 19, z = -88, px = 0.71, py = 0.24, pz = 0 }, pernaEsq = { x = -1, y = -19, z = 88, px = -0.71, py = 0.24, pz = 0 } },
		},
	},

	["Gatinho"] = {
		animado = true, duracao = 1, loop = true, suave = false,
		usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
		frames = {
			{ t = 0,
				usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
				dir = { x = -82, y = -106, z = 74, px = 0.78, py = 0.58, pz = 0.25 }, palmaDir = { x = 0, y = 0, z = -8 },
				dedosDir = { {90,79,0,23,-50,0,0,0}, {90,90,8,2,54,0,0,0}, {90,90,1,1,38,0,0,0}, {90,90,1,4,37,0,0,0}, {90,90,0,6,43,0,0,0} }, afastDir = 0,
				esq = { x = -82, y = 106, z = -74, px = -0.78, py = 0.58, pz = 0.25 }, palmaEsq = { x = 0, y = 0, z = 8 },
				dedosEsq = { {90,79,0,23,-50,0,0,0}, {90,90,8,2,54,0,0,0}, {90,90,1,1,38,0,0,0}, {90,90,1,4,37,0,0,0}, {90,90,0,6,43,0,0,0} }, afastEsq = 0,
				cabeca = { x = -109, y = 0, z = 0, px = 0, py = 0, pz = 0.35 }, torso = { x = 115, y = 0, z = -1, px = 0, py = 0, pz = -1.59 },
				pernaDir = { x = -15, y = -9, z = 117, px = -0.14, py = -0.18, pz = 0.19 }, pernaEsq = { x = -15, y = 9, z = -117, px = 0.14, py = -0.18, pz = 0.19 } },
			{ t = 0.48,
				usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
				dir = { x = -82, y = -106, z = 74, px = 0.78, py = 0.58, pz = 0.25 }, palmaDir = { x = 0, y = 0, z = -8 },
				dedosDir = { {90,79,0,23,-50,0,0,0}, {90,90,8,2,54,0,0,0}, {90,90,1,1,38,0,0,0}, {90,90,1,4,37,0,0,0}, {90,90,0,6,43,0,0,0} }, afastDir = 0,
				esq = { x = -82, y = 106, z = -74, px = -0.78, py = 0.58, pz = 0.25 }, palmaEsq = { x = 0, y = 0, z = 8 },
				dedosEsq = { {90,79,0,23,-50,0,0,0}, {90,90,8,2,54,0,0,0}, {90,90,1,1,38,0,0,0}, {90,90,1,4,37,0,0,0}, {90,90,0,6,43,0,0,0} }, afastEsq = 0,
				cabeca = { x = -109, y = 0, z = 0, px = 0, py = 0, pz = 0.35 }, torso = { x = 115, y = 0, z = -1, px = 0, py = 0, pz = -1.59 },
				pernaDir = { x = -15, y = -9, z = 117, px = -0.14, py = -0.18, pz = 0.19 }, pernaEsq = { x = -15, y = 9, z = -117, px = 0.14, py = -0.18, pz = 0.19 } },
			{ t = 0.51,
				usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
				dir = { x = -90, y = -119, z = 92, px = 0.75, py = 0.85, pz = 0.25 }, palmaDir = { x = 0, y = 0, z = -8 },
				dedosDir = { {90,79,0,23,-50,0,0,0}, {90,90,8,2,54,0,0,0}, {90,90,1,1,38,0,0,0}, {90,90,1,4,37,0,0,0}, {90,90,0,6,43,0,0,0} }, afastDir = 0,
				esq = { x = -90, y = 119, z = -92, px = -0.75, py = 0.85, pz = 0.25 }, palmaEsq = { x = 0, y = 0, z = 8 },
				dedosEsq = { {90,79,0,23,-50,0,0,0}, {90,90,8,2,54,0,0,0}, {90,90,1,1,38,0,0,0}, {90,90,1,4,37,0,0,0}, {90,90,0,6,43,0,0,0} }, afastEsq = 0,
				cabeca = { x = -109, y = 0, z = 0, px = 0, py = 0, pz = 0.35 }, torso = { x = 120.99, y = 0, z = -1, px = 0, py = -0.28, pz = -1.6 },
				pernaDir = { x = -15, y = -9, z = 114.01, px = -0.01, py = -0.18, pz = 0.19 }, pernaEsq = { x = -15, y = 9, z = -114.01, px = 0.01, py = -0.18, pz = 0.19 } },
		},
	},

	["Treino"] = {
		animado = true, duracao = 1, loop = true, suave = true,
		dupla = { parceiro = "Gatinho", dist = 2.5, lado = 0, altura = 0, giro = 0, toque = true, velPainel = true },
		usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
		frames = {
			{ t = 0,
				usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
				dir = { x = -4, y = 27, z = 50, px = -0.06, py = -0.22, pz = 0.1 }, palmaDir = { x = 0, y = 0, z = 0 },
				dedosDir = { {17,20,0,-14,-64,0,0,0}, {10,17,0,-11,41,0,0,0}, {10,22,-8,-4,39,0,0,0}, {10,34,-16,-11,0,0,0,0}, {10,28,-20,-13,-17,0,0,0} }, afastDir = 0,
				esq = { x = -4, y = -27, z = -50, px = 0.06, py = -0.22, pz = 0.1 }, palmaEsq = { x = 0, y = 0, z = 0 },
				dedosEsq = { {17,22,0,-14,-64,0,0,0}, {10,17,0,-11,41,0,0,0}, {10,26,-8,-4,39,0,0,0}, {10,34,-16,-11,0,0,0,0}, {10,28,-20,-13,-17,0,0,0} }, afastEsq = 0,
				cabeca = { x = -17, y = 0, z = 0, px = 0, py = 0, pz = 0 }, torso = { x = 20, y = 0, z = 0, px = 0, py = 0, pz = 0 },
				pernaDir = { x = -1, y = 1, z = 31, px = 0.02, py = -0.01, pz = 0 }, pernaEsq = { x = -1, y = -1, z = -31, px = -0.02, py = -0.01, pz = 0 } },
			{ t = 0.5,
				usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
				dir = { x = -1, y = 33, z = 22, px = 0, py = -0.26, pz = 0 }, palmaDir = { x = 0, y = 0, z = 0 },
				dedosDir = { {10,34,0,0,-71,0,0,0}, {10,26,0,0,35,0,0,0}, {10,22,0,0,27,0,0,0}, {10,34,-25,-7,0,0,0,0}, {10,36,-28,-4,-19,0,0,0} }, afastDir = 0,
				esq = { x = -1, y = -33, z = -22, px = 0, py = -0.26, pz = 0 }, palmaEsq = { x = 0, y = 0, z = 0 },
				dedosEsq = { {10,34,0,0,-71,0,0,0}, {10,26,0,0,35,0,0,0}, {10,22,0,0,27,0,0,0}, {10,34,-25,-7,0,0,0,0}, {10,36,-28,-4,-19,0,0,0} }, afastEsq = 0,
				cabeca = { x = 18, y = 0, z = 0, px = 0, py = 0, pz = 0 }, torso = { x = -11, y = 0, z = 0, px = 0, py = 0, pz = 0 },
				pernaDir = { x = -1, y = 1, z = -14, px = 0, py = -0.03, pz = 0 }, pernaEsq = { x = -1, y = -1, z = 14, px = 0, py = -0.03, pz = 0 } },
		},
	},

	["Kamehameha"] = {
		animado = true, duracao = 5, loop = true, suave = true,
		usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
		frames = {
			{ t = 0,
				usa = { bracoDir = false, bracoEsq = false, cabeca = false, torso = false, pernas = false },
				dir = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, palmaDir = { x = 0, y = 0, z = 0 },
				dedosDir = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastDir = 0,
				esq = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, palmaEsq = { x = 0, y = 0, z = 0 },
				dedosEsq = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastEsq = 0,
				cabeca = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, torso = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 },
				pernaDir = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, pernaEsq = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 } },
			{ t = 0.3,
				usa = { bracoDir = true, bracoEsq = true, cabeca = false, torso = true, pernas = false },
				dir = { x = 12, y = 31, z = 91, px = 0, py = -0.8, pz = 0 }, palmaDir = { x = 0, y = 0, z = 0 },
				dedosDir = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastDir = 0,
				esq = { x = -23, y = -46, z = -93, px = -0.1, py = -0.26, pz = -0.13 }, palmaEsq = { x = 0, y = 0, z = 0 },
				dedosEsq = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastEsq = 0,
				cabeca = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, torso = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 },
				pernaDir = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, pernaEsq = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 } },
			{ t = 0.6,
				usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = false },
				dir = { x = 39, y = -58, z = 83.5, px = -0.61, py = -0.17, pz = -0.58 }, palmaDir = { x = 0, y = 0, z = 0 },
				dedosDir = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastDir = 0,
				esq = { x = -22, y = -124, z = -85.33, px = -0.81, py = -0.52, pz = -1.17 }, palmaEsq = { x = 0, y = 0, z = 0 },
				dedosEsq = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastEsq = 0,
				cabeca = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, torso = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 },
				pernaDir = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, pernaEsq = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 } },
			{ t = 0.85,
				usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
				dir = { x = 33, y = -55, z = 89, px = -0.65, py = -0.43, pz = -0.67 }, palmaDir = { x = 0, y = 0, z = 0 },
				dedosDir = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastDir = 0,
				esq = { x = -29, y = -122, z = -92, px = -0.81, py = -0.52, pz = -1.17 }, palmaEsq = { x = 0, y = 0, z = 0 },
				dedosEsq = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastEsq = 0,
				cabeca = { x = -8.95, y = -2, z = 25, px = 0, py = 0, pz = 0 }, torso = { x = 11.06, y = 0, z = 0, px = 0, py = 0, pz = 0 },
				pernaDir = { x = -2.11, y = -10.53, z = 1, px = 0.06, py = 0.02, pz = 0.04 }, pernaEsq = { x = 6.32, y = 40, z = -11, px = 0.02, py = 0, pz = 0.02 } },
			{ t = 1.1,
				usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
				dir = { x = 33, y = -55, z = 89, px = -0.65, py = -0.43, pz = -0.67 }, palmaDir = { x = 0, y = 0, z = 0 },
				dedosDir = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastDir = 0,
				esq = { x = -29, y = -122, z = -92, px = -0.81, py = -0.52, pz = -1.17 }, palmaEsq = { x = 0, y = 0, z = 0 },
				dedosEsq = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastEsq = 0,
				cabeca = { x = -8.95, y = -2, z = 25, px = 0, py = 0, pz = 0 }, torso = { x = 11.06, y = 0, z = 0, px = 0, py = 0, pz = 0 },
				pernaDir = { x = -2.11, y = -10.53, z = -1, px = 0.06, py = 0.02, pz = 0.04 }, pernaEsq = { x = 6.32, y = 40, z = -39, px = 0.06, py = -0.01, pz = 0.35 } },
			{ t = 1.4,
				usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
				dir = { x = 16, y = -58, z = 83.5, px = -0.68, py = -0.67, pz = -0.76 }, palmaDir = { x = 0, y = 0, z = 0 },
				dedosDir = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastDir = 0,
				esq = { x = -22, y = -124, z = -85.33, px = -0.81, py = -0.52, pz = -1.17 }, palmaEsq = { x = 0, y = 0, z = 0 },
				dedosEsq = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastEsq = 0,
				cabeca = { x = -25, y = 0, z = 25, px = 0, py = 0, pz = 0 }, torso = { x = 21, y = 0, z = 0, px = 0, py = 0, pz = 0 },
				pernaDir = { x = -4, y = -20, z = -8, px = 0.12, py = 0.05, pz = 0.08 }, pernaEsq = { x = 12, y = 28, z = -35, px = -0.3, py = 0.02, pz = 0.37 } },
			{ t = 1.5,
				usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
				dir = { x = 16, y = -58, z = 83.5, px = -0.68, py = -0.67, pz = -0.76 }, palmaDir = { x = 0, y = 0, z = 0 },
				dedosDir = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastDir = 0,
				esq = { x = -22, y = -124, z = -85.33, px = -0.81, py = -0.52, pz = -1.17 }, palmaEsq = { x = 0, y = 0, z = 0 },
				dedosEsq = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastEsq = 0,
				cabeca = { x = -20, y = 0, z = 25, px = 0, py = 0, pz = 0 }, torso = { x = 21, y = 0, z = 0, px = 0, py = 0, pz = 0 },
				pernaDir = { x = -4, y = -20, z = -30, px = 0.12, py = -0.22, pz = 0 }, pernaEsq = { x = 5, y = 20, z = -35, px = -0.3, py = 0.02, pz = 0.3 } },
			{ t = 1.9,
				usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
				dir = { x = 16, y = -58, z = 83.5, px = -0.68, py = -0.67, pz = -0.76 }, palmaDir = { x = 0, y = 0, z = 0 },
				dedosDir = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastDir = 0,
				esq = { x = -22, y = -124, z = -85.33, px = -0.81, py = -0.52, pz = -1.17 }, palmaEsq = { x = 0, y = 0, z = 0 },
				dedosEsq = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastEsq = 0,
				cabeca = { x = -20, y = 0, z = 25, px = 0, py = 0, pz = 0 }, torso = { x = 21, y = 0, z = 0, px = 0, py = 0, pz = 0 },
				pernaDir = { x = -4, y = -20, z = -30, px = 0.12, py = -0.22, pz = 0 }, pernaEsq = { x = 5, y = 20, z = -35, px = -0.3, py = 0.02, pz = 0.3 } },
			{ t = 2.5,
				usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
				dir = { x = 12.06, y = -43.73, z = 62.95, px = -0.51, py = -0.51, pz = -0.57 }, palmaDir = { x = 0, y = 0, z = 0 },
				dedosDir = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastDir = 0,
				esq = { x = -16.59, y = -93.48, z = -64.33, px = -0.61, py = -0.39, pz = -0.88 }, palmaEsq = { x = 0, y = 0, z = 0 },
				dedosEsq = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastEsq = 0,
				cabeca = { x = -12.82, y = 0, z = 25, px = 0, py = 0, pz = 0 }, torso = { x = 16, y = 0, z = -22, px = 0, py = 0, pz = 0 },
				pernaDir = { x = 7, y = -7, z = -17, px = -0.06, py = -0.27, pz = 0 }, pernaEsq = { x = 4, y = 35, z = -25, px = -0.21, py = 0.19, pz = 0.45 } },
			{ t = 2.7,
				usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
				dir = { x = 20, y = 45, z = 100, px = 0.27, py = -0.71, pz = -0.32 }, palmaDir = { x = 0, y = 0, z = 42 },
				dedosDir = { {10,33,0,-87,-57,0,0.05,-0.08}, {10,10}, {10,10}, {10,10}, {10,10} }, afastDir = 0,
				esq = { x = -30, y = -20, z = -105, px = -0.17, py = -0.05, pz = 0.01 }, palmaEsq = { x = 0, y = 0, z = -26 },
				dedosEsq = { {10,33,0,-87,-57,0,0.05,-0.08}, {10,10}, {10,10}, {10,10}, {10,10} }, afastEsq = 0,
				cabeca = { x = -10, y = 0, z = 15, px = 0, py = 0, pz = 0 }, torso = { x = 16, y = 0, z = -5, px = 0, py = 0, pz = 0 },
				pernaDir = { x = 0, y = 1, z = -29, px = 0.01, py = -0.37, pz = 0.17 }, pernaEsq = { x = 4, y = 15, z = -28, px = -0.21, py = 0.11, pz = 0.35 } },
			{ t = 5,
				usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
				dir = { x = 20, y = 45, z = 100, px = 0.27, py = -0.71, pz = -0.32 }, palmaDir = { x = 0, y = 0, z = 42 },
				dedosDir = { {10,33,0,-87,-57,0,0.05,-0.08}, {10,10}, {10,10}, {10,10}, {10,10} }, afastDir = 0,
				esq = { x = -30, y = -20, z = -105, px = -0.17, py = -0.05, pz = 0.01 }, palmaEsq = { x = 0, y = 0, z = -26 },
				dedosEsq = { {10,33,0,-87,-57,0,0.05,-0.08}, {10,10}, {10,10}, {10,10}, {10,10} }, afastEsq = 0,
				cabeca = { x = -10, y = 0, z = 15, px = 0, py = 0, pz = 0 }, torso = { x = 16, y = 0, z = -5, px = 0, py = 0, pz = 0 },
				pernaDir = { x = 0, y = 1, z = -29, px = 0.01, py = -0.37, pz = 0.17 }, pernaEsq = { x = 4, y = 15, z = -28, px = -0.21, py = 0.11, pz = 0.35 } },
		},
	},
	["Victoryy"] = {
		animado = true, duracao = 2, loop = false, suave = true,
		usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
		itens = {
			{ tipo = "acessorio", id = "137385629059642", parte = "Torso", pos = { x = 0, y = 0, z = 0 }, rot = { x = 0, y = 0, z = 0 }, size = { x = 1, y = 1, z = 1 } },
			{ tipo = "acessorio", id = "93005124669278", parte = "Right Arm", pos = { x = 0, y = 0, z = 0 }, rot = { x = 0, y = 0, z = 0 }, size = { x = 1, y = 1, z = 1 } },
			{ tipo = "acessorio", id = "121377346113736", parte = "Left Arm", pos = { x = 0, y = 0, z = 0 }, rot = { x = 0, y = 0, z = 0 }, size = { x = 1, y = 1, z = 1 } },
		},
		frames = {
			{ t = 0,
				usa = { bracoDir = false, bracoEsq = false, cabeca = false, torso = false, pernas = false },
				dir = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, palmaDir = { x = 0, y = 0, z = 0 },
				dedosDir = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastDir = 0,
				esq = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, palmaEsq = { x = 0, y = 0, z = 0 },
				dedosEsq = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastEsq = 0,
				cabeca = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, torso = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 },
				pernaDir = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, pernaEsq = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 } },
			{ t = 0.25,
				usa = { bracoDir = false, bracoEsq = false, cabeca = false, torso = false, pernas = false },
				dir = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, palmaDir = { x = 0, y = 0, z = 0 },
				dedosDir = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastDir = 0,
				esq = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, palmaEsq = { x = 0, y = 0, z = 0 },
				dedosEsq = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastEsq = 0,
				cabeca = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, torso = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 },
				pernaDir = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, pernaEsq = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 } },
			{ t = 0.5,
				usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
				dir = { x = -166, y = 92, z = -17, px = -0.58, py = 0.49, pz = 0.44 }, palmaDir = { x = 0, y = 180, z = 0 },
				dedosDir = { {54,55,0,-51,0,0,0,0}, {1,0}, {56,90}, {50,90}, {50,90} }, afastDir = 0,
				esq = { x = -17, y = -8, z = 18, px = 0, py = -0.2, pz = 0.05 }, palmaEsq = { x = 0, y = 0, z = 0 },
				dedosEsq = { {61,80,0,-89,0,0,0,0}, {60,80}, {60,80}, {60,80}, {60,80} }, afastEsq = 0,
				cabeca = { x = 3, y = 10, z = 12, px = 0, py = 0, pz = 0 }, torso = { x = 0, y = -8, z = -14, px = 0, py = 0, pz = 0 },
				pernaDir = { x = -7, y = -32, z = 4, px = 0.09, py = 0.11, pz = 0.16 }, pernaEsq = { x = 3, y = -3, z = 1, px = 0, py = -0.17, pz = 0.12 } },
			{ t = 2,
				usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
				dir = { x = -166, y = 92, z = -17, px = -0.58, py = 0.49, pz = 0.44 }, palmaDir = { x = 0, y = 180, z = 0 },
				dedosDir = { {54,55,0,-51,0,0,0,0}, {1,0}, {56,90}, {50,90}, {50,90} }, afastDir = 0,
				esq = { x = -17, y = -8, z = 18, px = 0, py = -0.2, pz = 0.05 }, palmaEsq = { x = 0, y = 0, z = 0 },
				dedosEsq = { {61,80,0,-89,0,0,0,0}, {60,80}, {60,80}, {60,80}, {60,80} }, afastEsq = 0,
				cabeca = { x = 3, y = 10, z = 12, px = 0, py = 0, pz = 0 }, torso = { x = 0, y = -8, z = -14, px = 0, py = 0, pz = 0 },
				pernaDir = { x = -7, y = -32, z = 4, px = 0.09, py = 0.11, pz = 0.16 }, pernaEsq = { x = 3, y = -3, z = 1, px = 0, py = -0.17, pz = 0.12 } },
		},
	},
	["Teleporte"] = {
		animado = true, duracao = 1, loop = false, suave = true,
		usa = { bracoDir = true, bracoEsq = false, cabeca = true, torso = false, pernas = false },
		frames = {
			{ t = 0,
				dir = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, palmaDir = { x = 0, y = 0, z = 0 },
				dedosDir = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastDir = 0,
				esq = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, palmaEsq = { x = 0, y = 0, z = 0 },
				dedosEsq = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastEsq = 0,
				cabeca = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, torso = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 },
				pernaDir = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, pernaEsq = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 } },
			{ t = 0.4,
				dir = { x = 0, y = 88, z = 152, px = 0.26, py = -0.91, pz = -0.2 }, palmaDir = { x = 0, y = 0, z = -23 },
				dedosDir = { {49,53,0,-42,0,0,0,0}, {10,10}, {10,10}, {39,89}, {44,82} }, afastDir = 0,
				esq = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, palmaEsq = { x = 0, y = 0, z = 0 },
				dedosEsq = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastEsq = 0,
				cabeca = { x = 9, y = 0, z = 0, px = 0, py = 0, pz = 0 }, torso = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 },
				pernaDir = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, pernaEsq = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 } },
			{ t = 1,
				dir = { x = 0, y = 88, z = 152, px = 0.26, py = -0.91, pz = -0.2 }, palmaDir = { x = 0, y = 0, z = -23 },
				dedosDir = { {49,53,0,-42,0,0,0,0}, {10,10}, {10,10}, {39,89}, {44,82} }, afastDir = 0,
				esq = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, palmaEsq = { x = 0, y = 0, z = 0 },
				dedosEsq = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastEsq = 0,
				cabeca = { x = 9, y = 0, z = 0, px = 0, py = 0, pz = 0 }, torso = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 },
				pernaDir = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, pernaEsq = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 } },
		},
	},
	["Lapse Azul"] = {
		animado = true, duracao = 3, loop = true, suave = true,
		usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
		frames = {
			{ t = 0,
				usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = false, pernas = true },
				vel = 0,
				dir = { x = -30, y = 30, z = 85, px = 0, py = 0, pz = 0 }, palmaDir = { x = 0, y = 0, z = 3 },
				dedosDir = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastDir = 0,
				esq = { x = 39, y = -30, z = -85, px = 0, py = -1.05, pz = 0 }, palmaEsq = { x = 0, y = 0, z = -3 },
				dedosEsq = { {10,10}, {10,36,0,0,19,0,0,0}, {10,29,0,0,16,0,0,0}, {10,10}, {45,45,0,0,73,0,0,0} }, afastEsq = 0,
				cabeca = { x = 19, y = 0, z = 0, px = 0, py = 0, pz = 0 }, torso = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 },
				pernaDir = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, pernaEsq = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 } },
			{ t = 0.26,
				usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = false, pernas = true },
				vel = 0,
				dir = { x = 3, y = 30, z = 85, px = 0, py = -0.42, pz = 0 }, palmaDir = { x = 0, y = 0, z = 0 },
				dedosDir = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastDir = 0,
				esq = { x = 3, y = -30, z = -85, px = 0, py = -0.42, pz = 0 }, palmaEsq = { x = 0, y = 0, z = 0 },
				dedosEsq = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastEsq = 0,
				cabeca = { x = 19, y = 0, z = 0, px = 0, py = 0, pz = 0 }, torso = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 },
				pernaDir = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, pernaEsq = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 } },
			{ t = 0.52,
				usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
				vel = 0,
				dir = { x = 39, y = 30, z = 85, px = 0, py = -1.05, pz = 0 }, palmaDir = { x = 0, y = 0, z = 0 },
				dedosDir = { {10,10}, {10,26,0,0,20,0,0,0}, {10,10}, {10,10}, {10,10} }, afastDir = 0,
				esq = { x = -30, y = -30, z = -85, px = 0, py = 0, pz = 0 }, palmaEsq = { x = 0, y = 0, z = 0 },
				dedosEsq = { {10,10}, {10,10,0,0,25,0,0,0}, {10,26,0,0,25,0,0,0}, {10,10}, {10,10} }, afastEsq = 0,
				cabeca = { x = 14, y = 0, z = 0, px = 0, py = 0, pz = 0 }, torso = { x = 8, y = 0, z = 0, px = 0, py = 0, pz = 0 },
				pernaDir = { x = 0, y = -26, z = 10, px = 0, py = -0.02, pz = 0 }, pernaEsq = { x = 0, y = 36, z = 17, px = 0, py = 0, pz = 0 } },
		},
	},
	["Vazio Roxo"] = {
		animado = true, duracao = 3.5, loop = false, suave = false,
		usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
		itens = {
			{ tipo = "acessorio", id = "82260344488673", parte = "Right Arm", pos = { x = -0.15, y = -1.56, z = -0.17 }, rot = { x = -83, y = 0, z = 0 }, size = { x = 1, y = 1, z = 1 } },
			{ tipo = "acessorio", id = "82260344488673", parte = "Right Arm", pos = { x = -0.15, y = -1.56, z = -0.17 }, rot = { x = 0, y = 0, z = 0 }, size = { x = 1, y = 1, z = 1 } },
			{ tipo = "acessorio", id = "82260344488673", parte = "Right Arm", pos = { x = -0.15, y = -1.56, z = -0.17 }, rot = { x = -181, y = 0, z = 0 }, size = { x = 1, y = 1, z = 1 } },
		},
		frames = {
			{ t = 0,
				usa = { bracoDir = false, bracoEsq = false, cabeca = false, torso = false, pernas = false },
				itensVis = { false, false, false },
				dir = { x = -50, y = 16, z = 173, px = 0.65, py = -1.31, pz = 0.06 }, palmaDir = { x = 0, y = 0, z = 0 },
				dedosDir = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastDir = 0,
				esq = { x = -50, y = -16, z = -173, px = -0.65, py = -1.31, pz = 0.06 }, palmaEsq = { x = 0, y = 0, z = 0 },
				dedosEsq = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastEsq = 0,
				cabeca = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, torso = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 },
				pernaDir = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, pernaEsq = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 } },
			{ t = 0.15,
				usa = { bracoDir = true, bracoEsq = true, cabeca = false, torso = true, pernas = true },
				vel = 0,
				itensVis = { false, false, false },
				dir = { x = -50, y = 16, z = 173, px = 0.65, py = -1.31, pz = 0.06 }, palmaDir = { x = 0, y = 0, z = 0 },
				dedosDir = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastDir = 0,
				esq = { x = -50, y = -16, z = -173, px = -0.65, py = -1.31, pz = 0.06 }, palmaEsq = { x = 0, y = 0, z = 0 },
				dedosEsq = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastEsq = 0,
				cabeca = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, torso = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 },
				pernaDir = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, pernaEsq = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 } },
			{ t = 1.5,
				usa = { bracoDir = true, bracoEsq = true, cabeca = false, torso = true, pernas = true },
				vel = 0,
				itensVis = { false, false, false },
				dir = { x = -50, y = 16, z = 173, px = 0.65, py = -1.31, pz = 0.06 }, palmaDir = { x = 0, y = 0, z = 0 },
				dedosDir = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastDir = 0,
				esq = { x = -50, y = -16, z = -173, px = -0.65, py = -1.31, pz = 0.06 }, palmaEsq = { x = 0, y = 0, z = 0 },
				dedosEsq = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastEsq = 0,
				cabeca = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, torso = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 },
				pernaDir = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, pernaEsq = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 } },
			{ t = 1.6,
				usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
				vel = 0,
				itensVis = { false, false, false },
				dir = { x = 16, y = 13.5, z = 124.5, px = 0.65, py = -0.62, pz = 0.06 }, palmaDir = { x = 0, y = 0, z = 0 },
				dedosDir = { {8,35,0,-17,22.5,0,0,0}, {10,10}, {5,40,0,-4.5,-20,0,0,0}, {10,10}, {10,10} }, afastDir = 0,
				esq = { x = -30, y = -16, z = -173, px = -0.65, py = -1.34, pz = 0.06 }, palmaEsq = { x = 0, y = -11, z = 0 },
				dedosEsq = { {5,22.5,0,0,-31,-0.05,-0.02,0.01}, {10,10,-1.5,0,9.5,0,0,0}, {10,10,0,1.5,7,0,0,0}, {10,10,0,1.5,8.5,0,0,0}, {10,10,0,0,15.5,0,0,0} }, afastEsq = 0,
				cabeca = { x = 0, y = 0, z = -23, px = 0, py = 0, pz = 0 }, torso = { x = 0, y = 0, z = 8, px = 0, py = 0, pz = 0 },
				pernaDir = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 }, pernaEsq = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 } },
			{ t = 1.7,
				usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
				vel = 0,
				dir = { x = 82, y = 11, z = 115, px = 0.23, py = -0.04, pz = -0.15 }, palmaDir = { x = 0, y = 0, z = 0 },
				dedosDir = { {6,60,0,-34,45,0,0,0}, {10,10}, {0,70,0,-9,-40,0,0,0}, {10,10}, {10,10} }, afastDir = 0,
				esq = { x = -70, y = -16, z = -173, px = -0.65, py = -1.26, pz = -0.08 }, palmaEsq = { x = 0, y = -22, z = 0 },
				dedosEsq = { {0,49,0,0,-72,-0.11,0.11,0.07}, {10,10,-3,0,19,0,0,0}, {10,10,0,3,14,0,0,0}, {10,10,0,3,17,0,0,0}, {10,10,0,0,31,0,0,0} }, afastEsq = 0,
				cabeca = { x = 0, y = -8, z = -25, px = 0, py = 0, pz = 0 }, torso = { x = 0, y = 0, z = 25, px = 0, py = 0, pz = 0 },
				pernaDir = { x = 0, y = -26, z = 0, px = -0.17, py = 0, pz = 0 }, pernaEsq = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 } },
			{ t = 2.6,
				usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
				vel = 0,
				dir = { x = 82, y = 11, z = 115, px = 0.23, py = -0.04, pz = -0.15 }, palmaDir = { x = 0, y = 0, z = 0 },
				dedosDir = { {6,60,0,-34,45,0,0,0}, {10,10}, {0,70,0,-9,-40,0,0,0}, {10,10}, {10,10} }, afastDir = 0,
				esq = { x = -70, y = -16, z = -173, px = -0.65, py = -1.26, pz = -0.08 }, palmaEsq = { x = 0, y = -22, z = 0 },
				dedosEsq = { {0,49,0,0,-72,-0.11,0.11,0.07}, {10,10,-3,0,19,0,0,0}, {10,10,0,3,14,0,0,0}, {10,10,0,3,17,0,0,0}, {10,10,0,0,31,0,0,0} }, afastEsq = 0,
				cabeca = { x = 0, y = -8, z = -25, px = 0, py = 0, pz = 0 }, torso = { x = 0, y = 0, z = 25, px = 0, py = 0, pz = 0 },
				pernaDir = { x = 0, y = -26, z = 0, px = -0.17, py = 0, pz = 0 }, pernaEsq = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 } },
			{ t = 2.75,
				usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
				vel = 0,
				dir = { x = 82, y = 28, z = 115, px = 0.23, py = -0.04, pz = -0.15 }, palmaDir = { x = 0, y = 0, z = 0 },
				dedosDir = { {6,60,0,-34,45,0,0,0}, {10,10}, {0,70,0,-9,-40,0,0,0}, {10,10}, {10,10} }, afastDir = 0,
				esq = { x = -70, y = 3, z = -165, px = -0.65, py = -1.26, pz = -0.08 }, palmaEsq = { x = 0, y = -25, z = -20 },
				dedosEsq = { {0,49,0,0,-72,-0.11,0.11,0.07}, {10,10,-3,0,19,0,0,0}, {10,10,0,3,14,0,0,0}, {10,10,0,3,17,0,0,0}, {10,10,0,0,31,0,0,0} }, afastEsq = 0,
				cabeca = { x = 14, y = 0, z = -25, px = 0, py = 0, pz = 0 }, torso = { x = -11, y = 0, z = 25, px = 0, py = 0, pz = 0 },
				pernaDir = { x = 0, y = -26, z = -15, px = -0.1, py = -0.1, pz = 0 }, pernaEsq = { x = -5, y = 0, z = 15, px = 0.05, py = 0.04, pz = 0 } },
			{ t = 2.9,
				usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
				vel = 0,
				itensVis = { false, false, false },
				dir = { x = 82, y = 11, z = 115, px = 0.23, py = -0.04, pz = -0.15 }, palmaDir = { x = 0, y = 0, z = 0 },
				dedosDir = { {6,60,0,-34,45,0,0,0}, {10,10}, {0,70,0,-9,-40,0,0,0}, {10,10}, {10,10} }, afastDir = 0,
				esq = { x = -70, y = -16, z = -173, px = -0.65, py = -1.26, pz = -0.08 }, palmaEsq = { x = 0, y = -22, z = 0 },
				dedosEsq = { {0,49,0,0,-72,-0.11,0.11,0.07}, {10,10,-3,0,19,0,0,0}, {10,10,0,3,14,0,0,0}, {10,10,0,3,17,0,0,0}, {10,10,0,0,31,0,0,0} }, afastEsq = 0,
				cabeca = { x = 0, y = -8, z = -25, px = 0, py = 0, pz = 0 }, torso = { x = 0, y = 0, z = 25, px = 0, py = 0, pz = 0 },
				pernaDir = { x = 0, y = -26, z = 0, px = -0.17, py = 0, pz = 0 }, pernaEsq = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 } },
			{ t = 3.5,
				usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
				vel = 0,
				itensVis = { false, false, false },
				dir = { x = 82, y = 11, z = 115, px = 0.23, py = -0.04, pz = -0.15 }, palmaDir = { x = 0, y = 0, z = 0 },
				dedosDir = { {6,60,0,-34,45,0,0,0}, {10,10}, {0,70,0,-9,-40,0,0,0}, {10,10}, {10,10} }, afastDir = 0,
				esq = { x = -70, y = -16, z = -173, px = -0.65, py = -1.26, pz = -0.08 }, palmaEsq = { x = 0, y = -22, z = 0 },
				dedosEsq = { {0,49,0,0,-72,-0.11,0.11,0.07}, {10,10,-3,0,19,0,0,0}, {10,10,0,3,14,0,0,0}, {10,10,0,3,17,0,0,0}, {10,10,0,0,31,0,0,0} }, afastEsq = 0,
				cabeca = { x = 0, y = -8, z = -25, px = 0, py = 0, pz = 0 }, torso = { x = 0, y = 0, z = 25, px = 0, py = 0, pz = 0 },
				pernaDir = { x = 0, y = -26, z = 0, px = -0.17, py = 0, pz = 0 }, pernaEsq = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 } },
		},
	},
}

-- ===== SUPER SAIYAJIN (transformação do Goku) =====
-- Poses/keyframes da transformação. O cabelo dourado, a aura, o flash e a função de
-- ocultar os acessórios do boneco ficam no módulo KAME.GOKU / KAME.ACC (mais abaixo).
-- Para ajustar o tempo: T_FLASH (momento do grito/transformação) em KAME.GOKU.CONFIG
-- precisa bater com o frame do grito (t = 4.4) aqui.
defaultEmotes["Super Saiyajin"] = (function()
	local function dedos(punho)
		local d = {}
		for i = 1, 5 do
			if punho then
				d[i] = (i == 1) and { 45, 55 } or { 85, 90 }
			else
				d[i] = { 10, 10 }
			end
		end
		return d
	end

	local frames = {}
	local function add(t, o)
		o = o or {}
		local punho = o.punho ~= false
		frames[#frames + 1] = {
			t = t,
			usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = false },
			dir = o.dir, esq = o.esq, cabeca = o.cabeca, torso = o.torso,
			dedosDir = dedos(punho), dedosEsq = dedos(punho),
		}
	end

	-- 0) parado, mão relaxada
	add(0, { punho = false })
	-- 1) abaixa a cabeça e fecha os punhos (concentrando)
	add(0.8, { dir = { x = -8, z = 10 }, esq = { x = -8, z = -10 }, torso = { x = 14 }, cabeca = { x = 20 } })
	-- 2) tremor crescente (vários keyframes curtos alternando o lado)
	local s, t = 1, 1.0
	while t < 3.45 do
		local a = 1 + 3 * (t - 1.0) / 2.4
		add(t, {
			dir = { x = -8, z = 12 + a * s }, esq = { x = -8, z = -(12 + a * s) },
			torso = { x = 14, y = a * 0.8 * s, z = a * 0.6 * s },
			cabeca = { x = 20, y = a * s },
		})
		s = -s
		t = t + 0.1
	end
	-- 3) acumula energia: braços abrindo, cabeça subindo
	add(3.6, { dir = { x = -10, z = 30 }, esq = { x = -10, z = -30 }, torso = { x = 6 }, cabeca = { x = -4 } })
	add(4.2, { dir = { x = -6, z = 50 }, esq = { x = -6, z = -50 }, torso = { x = -4 }, cabeca = { x = -24 } })
	-- 4) GRITO (aqui acontece o flash / cabelo dourado: T_FLASH = 4.4)
	add(4.4, { dir = { x = -4, z = 66 }, esq = { x = -4, z = -66 }, torso = { x = -10 }, cabeca = { x = -34 } })
	add(4.8, { dir = { x = -4, z = 63 }, esq = { x = -4, z = -63 }, torso = { x = -9, z = 1.5 }, cabeca = { x = -32 } })
	-- 5) assenta na pose de Super Saiyajin e segura
	add(5.8, { dir = { x = -6, z = 30 }, esq = { x = -6, z = -30 }, torso = { x = 4 }, cabeca = { x = -6 } })
	add(9.5, { dir = { x = -6, z = 30 }, esq = { x = -6, z = -30 }, torso = { x = 4 }, cabeca = { x = -6 } })

	return {
		animado = true, duracao = 9.5, loop = false, suave = true,
		usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = false },
		frames = frames,
	}
end)()

local function poseMaoVazia()
	return {
		braco = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 },
		palma = { x = 0, y = 0, z = 0 },

		dedos = { { 0, 0, 0, 0, 0, 0, 0, 0 }, { 0, 0, 0, 0, 0, 0, 0, 0 }, { 0, 0, 0, 0, 0, 0, 0, 0 }, { 0, 0, 0, 0, 0, 0, 0, 0 }, { 0, 0, 0, 0, 0, 0, 0, 0 } },
		afastamento = 0,
	}
end

local customPose = {
	itens = {},
	direita = poseMaoVazia(),
	esquerda = poseMaoVazia(),
	torso = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 },
	cabeca = { x = 0, y = 0, z = 0 },
	pernaDir = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 },
	pernaEsq = { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 },
}

local function criarMola(stiffness, damping)
	return {
		x = 0, v = 0, t = 0,
		s = stiffness or 250,
		d = damping or 15,
		update = function(self, dt)
			local f = (self.t - self.x) * self.s - self.v * self.d
			self.v = self.v + f * dt
			self.x = self.x + self.v * dt
			return self.x
		end,
	}
end

local molaBracoDireito = criarMola(250, 15)
local molaBracoEsquerdo = criarMola(250, 15)
local molaCabeca = criarMola(250, 15)
local molaCorpo = criarMola(250, 15)
local molaPernas = criarMola(250, 15)

local PALMA_SIZE = Vector3.new(1, 0.1, 1)

local MESH_DEDO_ID = "rbxassetid://7901148353"
local USAR_MESH_DEDO = true
local meshDedoModelo = nil

local JUNTA_ATIVA = true
local JUNTA_ESCALA = 1.0
local JUNTA_PROFUND = 0.98

local function carregarMeshDedo()
	if not USAR_MESH_DEDO or meshDedoModelo then return end
	local ok, mp = pcall(function()
		return game:GetService("AssetService"):CreateMeshPartAsync(MESH_DEDO_ID)
	end)
	if ok and mp then
		mp.Anchored = false
		mp.CanCollide = false
		mp.CanQuery = false
		mp.CanTouch = false
		mp.Massless = true
		mp.TextureID = ""
		meshDedoModelo = mp
	else
		warn("[Mãos] não consegui carregar a mesh dos dedos, usando o formato antigo:", mp)
	end
end

local function pecaDoMembro(membro, tamanho, isPalma)
	local p
	if isPalma then

		tamanho = Vector3.new(membro.Size.X, tamanho.Y, membro.Size.Z)
	end
	if meshDedoModelo then
		p = meshDedoModelo:Clone()
		p.Name = isPalma and "Palma" or "Dedo"
		p.Size = tamanho
		p.Color = membro.Color
		p.Material = isPalma and Enum.Material.SmoothPlastic or membro.Material
		p.Transparency = 0
		return p
	end
	if membro:IsA("Part") then
		local ok, c = pcall(function() return membro:Clone() end)
		p = ok and c or nil
	end
	if p then
		for _, c in ipairs(p:GetChildren()) do
			if not c:IsA("DataModelMesh") then c:Destroy() end
		end
	else
		p = Instance.new("Part")
	end
	p.Name = isPalma and "Palma" or "Dedo"
	p.Size = tamanho
	p.BrickColor = membro.BrickColor
	p.Material = isPalma and Enum.Material.SmoothPlastic or membro.Material
	p.Transparency = 0
	return p
end

local function juntaDoMembro(membro)
	local function nova()
		local p = Instance.new("WedgePart")
		p.Name = "Junta"
		p.Size = Vector3.new(0.2, 0.01, 0.01)
		p.Color = membro.Color
		p.Material = membro.Material
		p.Transparency = 0
		return p
	end
	return { nova(), nova() }
end

local NOMES_DEDOS = { "Polegar", "Indicador", "Médio", "Anelar", "Mindinho" }

local CONFIG_DEDOS = {
	{ tampBase = Vector3.new(0.24, 0.24, 0.24), tampPonta = Vector3.new(0.24, 0.22, 0.24) },
	{ tampBase = Vector3.new(0.22, 0.29, 0.22), tampPonta = Vector3.new(0.22, 0.26, 0.22) },
	{ tampBase = Vector3.new(0.23, 0.34, 0.23), tampPonta = Vector3.new(0.23, 0.30, 0.23) },
	{ tampBase = Vector3.new(0.22, 0.30, 0.22), tampPonta = Vector3.new(0.22, 0.28, 0.22) },
	{ tampBase = Vector3.new(0.19, 0.24, 0.19), tampPonta = Vector3.new(0.19, 0.22, 0.19) },
}

local CONFIG_POS = {
	Direita = {
		{ pos = Vector3.new(-0.35, -0.05, -0.38), eixo = Vector3.new(0, 0, 1), dir = 1 },
		{ pos = Vector3.new(0.38, -0.05, -0.36), eixo = Vector3.new(0, 0, 1), dir = -1 },
		{ pos = Vector3.new(0.38, -0.05, -0.12), eixo = Vector3.new(0, 0, 1), dir = -1 },
		{ pos = Vector3.new(0.38, -0.05, 0.12), eixo = Vector3.new(0, 0, 1), dir = -1 },
		{ pos = Vector3.new(0.38, -0.05, 0.36), eixo = Vector3.new(0, 0, 1), dir = -1 },
	},
	Esquerda = {
		{ pos = Vector3.new(0.35, -0.05, -0.38), eixo = Vector3.new(0, 0, 1), dir = -1 },
		{ pos = Vector3.new(-0.38, -0.05, -0.36), eixo = Vector3.new(0, 0, 1), dir = 1 },
		{ pos = Vector3.new(-0.38, -0.05, -0.12), eixo = Vector3.new(0, 0, 1), dir = 1 },
		{ pos = Vector3.new(-0.38, -0.05, 0.12), eixo = Vector3.new(0, 0, 1), dir = 1 },
		{ pos = Vector3.new(-0.38, -0.05, 0.36), eixo = Vector3.new(0, 0, 1), dir = 1 },
	},
}

local ANG_AFASTAR = { -45, -18, 0, 18, 40 }

local function afastGraus(id, ehDireito, afastVal)
	local a = (ANG_AFASTAR[id] / 45) * afastVal
	if not ehDireito then a = -a end
	return a
end

local function copiaDedo(t)
	t = t or {}
	return { t[1] or 0, t[2] or 0, t[3] or 0, t[4] or 0, t[5] or 0, t[6] or 0, t[7] or 0, t[8] or 0 }
end

local function dedoTemExtra(t)
	if not t then return false end
	for i = 3, 8 do
		if (t[i] or 0) ~= 0 then return true end
	end
	return false
end

local ItensEmote = { MAX = 12, orig = {} }
ItensEmote.TIPOS = {
	{ id = "acessorio", nome = "Acessório" },
	{ id = "roupa", nome = "Roupa" },
	{ id = "mesh", nome = "Mesh" },
}
ItensEmote.PARTES = {
	{ id = "Head", nome = "Cabeça" }, { id = "Torso", nome = "Torso" },
	{ id = "Right Arm", nome = "Braço D" }, { id = "Left Arm", nome = "Braço E" },
	{ id = "Right Leg", nome = "Perna D" }, { id = "Left Leg", nome = "Perna E" },
}
ItensEmote.ESPELHO = {
	["Right Arm"] = "Left Arm", ["Left Arm"] = "Right Arm",
	["Right Leg"] = "Left Leg", ["Left Leg"] = "Right Leg",
}
function ItensEmote.status(it) end
ItensEmote.aoKind = nil

do
	local TIPO_OK, PARTE_OK = {}, {}
	for _, t in ipairs(ItensEmote.TIPOS) do TIPO_OK[t.id] = true end
	for _, p in ipairs(ItensEmote.PARTES) do PARTE_OK[p.id] = true end
	local R15 = {
		Head = "Head", Torso = "UpperTorso",
		["Right Arm"] = "RightUpperArm", ["Left Arm"] = "LeftUpperArm",
		["Right Leg"] = "RightUpperLeg", ["Left Leg"] = "LeftUpperLeg",
	}

	local function v3(t, padrao, lo, hi)
		t = type(t) == "table" and t or {}
		local function n(v)
			v = tonumber(v)
			if not v or v ~= v then return padrao end
			return clamp(v, lo, hi)
		end
		return { x = n(t.x), y = n(t.y), z = n(t.z) }
	end

	function ItensEmote.copiar(lista)
		local r = {}
		if type(lista) ~= "table" then return r end
		for _, it in ipairs(lista) do
			if type(it) == "table" and #r < ItensEmote.MAX then
				local id = tostring(it.id or ""):match("%d+")
				if id and #id <= 20 then
					local tex = tostring(it.tex or ""):match("%d+")
					r[#r + 1] = {
						tipo = TIPO_OK[it.tipo] and it.tipo or "acessorio",
						id = id,
						parte = PARTE_OK[it.parte] and it.parte or "Head",
						tex = (tex and #tex <= 20) and tex or "",
						pos = v3(it.pos, 0, -50, 50),
						rot = v3(it.rot, 0, -720, 720),
						size = v3(it.size, 1, 0.01, 50),
						kind = (it.kind == "roupa") and "roupa" or nil,
					}
				end
			end
		end
		return r
	end

	function ItensEmote.texto(lista, ind)
		if type(lista) ~= "table" or #lista == 0 then return nil end
		local function f(n)
			n = math.floor((tonumber(n) or 0) * 100 + 0.5) / 100 + 0
			return tostring(n)
		end
		local function v(t) return string.format("{ x = %s, y = %s, z = %s }", f(t.x), f(t.y), f(t.z)) end
		local l = {}
		l[#l + 1] = ind .. "itens = {"
		for _, it in ipairs(lista) do
			local tex = (it.tex and it.tex ~= "") and (' tex = "' .. it.tex .. '",') or ""
			l[#l + 1] = string.format('%s\t{ tipo = "%s", id = "%s", parte = "%s",%s pos = %s, rot = %s, size = %s },',
				ind, it.tipo, it.id, it.parte, tex, v(it.pos), v(it.rot), v(it.size))
		end
		l[#l + 1] = ind .. "}"
		return table.concat(l, "\n")
	end

	function ItensEmote.visNorm(v)
		if type(v) ~= "table" then return nil end
		local r, algum = {}, false
		for i = 1, ItensEmote.MAX do
			local on = v[i] ~= false
			r[i] = on
			if not on then algum = true end
		end
		if not algum then return nil end
		return r
	end

	function ItensEmote.visTexto(v, n)
		v = ItensEmote.visNorm(v)
		if not v then return nil end
		n = math.max(1, math.min(tonumber(n) or ItensEmote.MAX, ItensEmote.MAX))
		local p = {}
		for i = 1, n do p[i] = tostring(v[i] ~= false) end
		return "itensVis = { " .. table.concat(p, ", ") .. " }"
	end

	function ItensEmote.visOcultos(v)
		v = ItensEmote.visNorm(v)
		if not v then return "" end
		local p = {}
		for i = 1, ItensEmote.MAX do
			if v[i] == false then p[#p + 1] = tostring(i) end
		end
		return table.concat(p, ",")
	end

	function ItensEmote.visPreview(custom, emote)
		if custom then return customPose.itensVis end
		local d = (type(emote) == "string") and defaultEmotes[emote] or nil
		return d and d.itensVisAtual or nil
	end

	function ItensEmote.parteDoChar(char, nome)
		return char:FindFirstChild(nome) or char:FindFirstChild(R15[nome] or "")
	end

	local cache = {}

	local function classificar(obj)
		if obj:IsA("Accessory") then return { kind = "acc", inst = obj } end
		if obj:IsA("Shirt") or obj:IsA("Pants") or obj:IsA("ShirtGraphic") then return { kind = "roupa", inst = obj } end
		if obj:IsA("BasePart") then return { kind = "parte", inst = obj } end
		for _, d in ipairs(obj:GetDescendants()) do
			if d:IsA("Accessory") then return { kind = "acc", inst = d } end
		end
		for _, d in ipairs(obj:GetDescendants()) do
			if d:IsA("Shirt") or d:IsA("Pants") or d:IsA("ShirtGraphic") then return { kind = "roupa", inst = d } end
		end
		for _, d in ipairs(obj:GetDescendants()) do
			if d:IsA("BasePart") then return { kind = "parte", inst = d } end
		end
		return nil
	end

	local function carregar(id, cb)
		local c = cache[id]
		if c then
			if c.estado == "carregando" then c.espera[#c.espera + 1] = cb else cb(c.res) end
			return
		end
		c = { estado = "carregando", espera = { cb } }
		cache[id] = c
		task.spawn(function()
			local obj
			local ok, r = pcall(function() return game:GetObjects("rbxassetid://" .. id) end)
			if ok and type(r) == "table" then obj = r[1] end
			if not obj then
				local ok2, r2 = pcall(function() return game:GetService("InsertService"):LoadAsset(tonumber(id)) end)
				if ok2 then obj = r2 end
			end
			local res = obj and classificar(obj) or nil
			c.res = res
			c.estado = res and "ok" or "erro"
			local espera = c.espera
			c.espera = nil
			for _, f in ipairs(espera) do pcall(f, res) end
			if not res then
				task.delay(5, function() if cache[id] == c then cache[id] = nil end end)
			end
		end)
	end

	local function limparClone(raiz)
		for _, d in ipairs(raiz:GetDescendants()) do
			if d:IsA("JointInstance") or d:IsA("WeldConstraint") or d:IsA("BaseScript") or d:IsA("Sound")
				or d:IsA("WrapLayer") or d:IsA("WrapTarget") or d:IsA("Constraint") then
				d:Destroy()
			end
		end
	end

	local function objDe(peca, atts)
		local o = { peca = peca, base = peca.Size, atts = atts, meshes = {} }
		for _, m in ipairs(peca:GetChildren()) do
			if m:IsA("SpecialMesh") then o.meshes[#o.meshes + 1] = { m = m, base = m.Scale } end
		end
		return o
	end

	function ItensEmote.criar(it, cb)
		if it.tipo == "mesh" then
			local p = Instance.new("Part")
			p.Name = "EMOTEZ_ITEM"
			p.Size = Vector3.new(1, 1, 1)
			local m = Instance.new("SpecialMesh")
			m.MeshType = Enum.MeshType.FileMesh
			m.MeshId = "rbxassetid://" .. it.id
			if it.tex and it.tex ~= "" then m.TextureId = "rbxassetid://" .. it.tex end
			m.Scale = Vector3.new(1, 1, 1)
			m.Parent = p
			cb(objDe(p, nil), "mesh")
			return
		end
		carregar(it.id, function(res)
			if not res then cb(nil, "erro") return end
			if res.kind == "roupa" then cb({ roupa = res.inst }, "roupa") return end
			local h = res.inst
			if res.kind == "acc" then
				h = res.inst:FindFirstChild("Handle")
				if not (h and h:IsA("BasePart")) then
					h = nil
					for _, d in ipairs(res.inst:GetDescendants()) do
						if d:IsA("BasePart") then h = d break end
					end
				end
			end
			if not h then cb(nil, "erro") return end
			h.Archivable = true
			local p = h:Clone()
			if not p then cb(nil, "erro") return end
			local atts = {}
			for _, a in ipairs(p:GetChildren()) do
				if a:IsA("Attachment") then atts[a.Name] = a.CFrame end
			end
			limparClone(p)
			for _, a in ipairs(p:GetChildren()) do
				if a:IsA("Attachment") then a:Destroy() end
			end
			p.Name = "EMOTEZ_ITEM"
			if res.kind == "acc" then cb(objDe(p, atts), "acessorio") else cb(objDe(p, nil), "parte") end
		end)
	end

	function ItensEmote.tamanho(obj, s)
		local v = Vector3.new(clamp(s.x, 0.01, 50), clamp(s.y, 0.01, 50), clamp(s.z, 0.01, 50))
		if obj.ultimo == v then return end
		obj.ultimo = v
		obj.peca.Size = obj.base * v
		for _, mm in ipairs(obj.meshes) do mm.m.Scale = mm.base * v end
	end

	local function aplicarRoupa(raiz, modelo, real)
		local classe = modelo.ClassName
		local prop = (classe == "Shirt" and "ShirtTemplate") or (classe == "Pants" and "PantsTemplate") or "Graphic"
		local novo = modelo[prop]
		local orig = ItensEmote.orig
		local atual = raiz:FindFirstChildOfClass(classe)
		if atual then
			local antigo = atual[prop]
			if real then
				if orig[classe] == nil then orig[classe] = antigo end
			elseif orig[classe] ~= nil then
				antigo = (orig[classe] == false) and "" or orig[classe]
			end
			atual[prop] = novo
			return function()
				if atual.Parent then atual[prop] = antigo end
				if real and orig[classe] == antigo then orig[classe] = nil end
			end
		end
		if real and orig[classe] == nil then orig[classe] = false end
		local c = Instance.new(classe)
		c[prop] = novo
		c.Parent = raiz
		return function()
			c:Destroy()
			if real and orig[classe] == false then orig[classe] = nil end
		end
	end

	function ItensEmote.novo(modo, resolver)
		local A = { vivos = {}, assin = "", raiz = nil, ger = 0, undo = {}, pasta = nil, lista = nil }
		local real = (modo == "weld")

		local function limpar()
			A.ger += 1
			for i = #A.undo, 1, -1 do pcall(A.undo[i]) end
			A.undo = {}
			for _, v in pairs(A.vivos) do pcall(function() v.peca:Destroy() end) end
			A.vivos = {}
			if A.pasta then
				pcall(function() A.pasta:Destroy() end)
				A.pasta = nil
			end
			A.assin, A.raiz = "", nil
		end
		A.limpar = limpar

		local function pastaDe()
			if not A.pasta then
				local f = Instance.new("Folder")
				f.Name = "EMOTEZ_ITENS"
				f.Parent = workspace
				A.pasta = f
			end
			return A.pasta
		end

		function A.sincronizar(raiz, lista)
			A.lista = lista
			if not raiz or not raiz.Parent or type(lista) ~= "table" or #lista == 0 then
				if A.raiz ~= nil then limpar() end
				return
			end
			local s = {}
			for i, it in ipairs(lista) do s[i] = it.tipo .. "|" .. it.id .. "|" .. it.parte .. "|" .. (it.tex or "") end
			local assin = table.concat(s, ";")
			if A.raiz == raiz and A.assin == assin then return end

			limpar()
			A.raiz, A.assin = raiz, assin
			local ger = A.ger
			for i, it0 in ipairs(lista) do
				it0.status = "carregando…"
				ItensEmote.status(it0)
				ItensEmote.criar(it0, function(obj, kind)
					if ger ~= A.ger or not raiz.Parent then return end
					local it = (A.lista and A.lista[i]) or it0
					if not obj then
						it.status = "falhou: ID inválido, sem permissão ou executor sem GetObjects"
						ItensEmote.status(it)
						return
					end
					local k0 = it.kind
					it.kind = (kind == "roupa") and "roupa" or nil
					if obj.roupa then
						A.undo[#A.undo + 1] = aplicarRoupa(raiz, obj.roupa, real)
						it.status = "roupa aplicada (textura 2D: sem posição/rotação/tamanho)"
					else
						local body = resolver(raiz, it.parte)
						if not body then
							it.status = "parte do corpo não encontrada"
							ItensEmote.status(it)
							return
						end
						local peca = obj.peca
						peca.Anchored = not real
						peca.CanCollide = false
						peca.CanQuery = false
						peca.CanTouch = false
						peca.Massless = true
						local v = { peca = peca, obj = obj, body = body, base = CFrame.new() }
						if obj.atts then
							for nome, ha in pairs(obj.atts) do
								local b = body:FindFirstChild(nome)
								if b and b:IsA("Attachment") then
									v.base = b.CFrame * ha:Inverse()
									break
								end
							end
						end
						if real then
							local w = Instance.new("Weld")
							w.Part0 = body
							w.Part1 = peca
							w.Parent = peca
							v.weld = w
							peca.Parent = pastaDe()
						else
							peca.Parent = raiz
						end
						A.vivos[i] = v
						it.status = "ok"
					end
					ItensEmote.status(it)
					if k0 ~= it.kind and ItensEmote.aoKind then ItensEmote.aoKind() end
				end)
			end
		end

		function A.atualizar(lista, vis)
			A.lista = lista
			if A.raiz == nil or type(lista) ~= "table" then return end
			for i, v in pairs(A.vivos) do
				local it = lista[i]
				if it then
					local ocultar = type(vis) == "table" and vis[i] == false
					if ocultar ~= (v.oculto == true) then
						v.oculto = ocultar
						pcall(function()
							if ocultar then
								v.peca.Parent = nil
							else
								v.peca.Parent = real and pastaDe() or A.raiz
							end
						end)
					end
					if not v.oculto and v.peca.Parent then
						ItensEmote.tamanho(v.obj, it.size)
						local p, r = it.pos, it.rot
						local cf = v.base * CFrame.new(p.x, p.y, p.z) * CFrame.Angles(rad(r.x), rad(r.y), rad(r.z))
						if v.weld then v.weld.C0 = cf else v.peca.CFrame = v.body.CFrame * cf end
					end
				end
			end
		end

		return A
	end

	ItensEmote.real = ItensEmote.novo("weld", ItensEmote.parteDoChar)

	function ItensEmote.novoPreview()
		return ItensEmote.novo("preview", function(m, n) return m:FindFirstChild(n) end)
	end

	function ItensEmote.listaPreview(custom, emote)
		if custom then return customPose.itens end
		local d = (type(emote) == "string") and defaultEmotes[emote] or nil
		return d and d.itens or nil
	end
end

local USA = {}
function USA.norm(u)
	if type(u) ~= "table" then return nil end
	return {
		bracoDir = u.bracoDir ~= false, bracoEsq = u.bracoEsq ~= false,
		cabeca = u.cabeca == true, torso = u.torso == true, pernas = u.pernas == true,
	}
end

function USA.uniao(frames, base)
	local r = { bracoDir = false, bracoEsq = false, cabeca = false, torso = false, pernas = false }
	local fallback = USA.norm(base) or USA.norm({})
	for _, f in ipairs(frames) do
		local u = USA.norm(f.usa) or fallback
		for k in pairs(r) do
			if u[k] then r[k] = true end
		end
	end
	return r
end

function USA.texto(u)
	u = USA.norm(u) or USA.norm({})
	return string.format("usa = { bracoDir = %s, bracoEsq = %s, cabeca = %s, torso = %s, pernas = %s }",
		tostring(u.bracoDir), tostring(u.bracoEsq), tostring(u.cabeca), tostring(u.torso), tostring(u.pernas))
end

function USA.atual(d0, frame)
	return (frame and frame.usa) or d0.usaAtual or d0.usa
end

local gatoSync = { inicio = nil, pendente = false, fase = 0, ultimo = 0, emote = "Treino", mult = 1, gerEmote = nil, gerFase = 0, gerUltimo = 0 }
KAME.velParMult = function() return KAME.duplaEsperando and 0 or gatoSync.mult end
local SYNC_ACELERA_APOS = 10  
local SYNC_VELOCIDADE = 1.25  

local emoteAnimado
do
local emoteAnimInicio = 0
local emoteAnimUltimo = nil

function emoteAnimado(nome)
	local d = nome and defaultEmotes[nome]
	return d ~= nil and d.animado == true
end

local function n6(t)
	t = t or {}
	return { x = t.x or 0, y = t.y or 0, z = t.z or 0, px = t.px or 0, py = t.py or 0, pz = t.pz or 0 }
end

local function n3(t)
	t = t or {}
	return { x = t.x or 0, y = t.y or 0, z = t.z or 0 }
end

local function lerpAnim(a, b, t)
	if type(a) == "number" then
		if type(b) == "number" then return a + (b - a) * t end
		return a
	end
	if type(a) ~= "table" then return a end
	local r = {}
	for k, v in pairs(a) do
		if k == "usa" or k == "vel" or k == "itensVis" then r[k] = v
		elseif b[k] ~= nil then r[k] = lerpAnim(v, b[k], t) else r[k] = v end
	end
	return r
end

local function prepararEmoteAnimado(d)
	d.usa = d.usa or {}
	d.duracao = d.duracao or 1
	for _, f in ipairs(d.frames) do
		f.t = f.t or 0
		f.dir, f.esq = n6(f.dir), n6(f.esq)
		f.palmaDir, f.palmaEsq = n3(f.palmaDir), n3(f.palmaEsq)
		f.cabeca, f.torso = n6(f.cabeca), n6(f.torso)
		f.pernaDir, f.pernaEsq = n6(f.pernaDir), n6(f.pernaEsq)
		f.afastDir, f.afastEsq = f.afastDir or 0, f.afastEsq or 0
		f.usa = USA.norm(f.usa)
		f.vel = (type(f.vel) == "number") and clamp(f.vel, 0, 500) or nil
		f.itensVis = ItensEmote.visNorm(f.itensVis)
		f.dedosDir, f.dedosEsq = f.dedosDir or {}, f.dedosEsq or {}
		for i = 1, 5 do
			f.dedosDir[i] = copiaDedo(f.dedosDir[i])
			f.dedosEsq[i] = copiaDedo(f.dedosEsq[i])
		end
	end
	table.sort(d.frames, function(a, b) return a.t < b.t end)
end

local function amostrarFrame(d, tempo)
	local ks = d.frames
	local n = #ks
	local function suav(u)
		if d.suave then return u * u * (3 - 2 * u) end
		return u
	end
	if n == 1 or tempo <= ks[1].t then return ks[1] end
	local ultimo = ks[n]
	if tempo >= ultimo.t then
		if d.loop and d.duracao > ultimo.t + 0.001 then
			local u = clamp((tempo - ultimo.t) / (d.duracao - ultimo.t), 0, 1)
			return lerpAnim(ultimo, ks[1], suav(u))
		end
		return ultimo
	end
	for i = 1, n - 1 do
		local a, b = ks[i], ks[i + 1]
		if tempo >= a.t and tempo <= b.t then
			local u = (tempo - a.t) / math.max(b.t - a.t, 0.0001)
			return lerpAnim(a, b, suav(u))
		end
	end
	return ultimo
end

KAME.amostrar = amostrarFrame

local function atualizarEmotesAnimados()
	local agora = os.clock()
	if currentEmote ~= emoteAnimUltimo then
		emoteAnimUltimo = currentEmote
		emoteAnimInicio = agora
		gatoSync.mult = 1
	end
	if gatoSync.pendente and currentEmote == gatoSync.emote then
		gatoSync.inicio = emoteAnimInicio
		gatoSync.fase = 0
		gatoSync.ultimo = agora
		gatoSync.pendente = false
	end
	local donoVel, parVel, multVel = nil, nil, gatoSync.mult
	local defAtual = currentEmote and defaultEmotes[currentEmote]
	local cfgVel = defAtual and defAtual.dupla
	if type(cfgVel) == "table" and type(cfgVel.parceiro) == "string" then
		donoVel, parVel = currentEmote, cfgVel.parceiro
		if KAME.duplaEsperando then multVel = 0 end
	elseif currentEmote and KAME.velDoAlvo then
		local okV, deV, vmV = pcall(KAME.velDoAlvo)
		if okV and deV then donoVel, parVel, multVel = deV, currentEmote, vmV or 1 end
	end
	if gatoSync.gerEmote ~= donoVel then
		gatoSync.gerEmote = donoVel
		gatoSync.gerFase = 0
		gatoSync.gerUltimo = agora
	end
	local dtGer = agora - gatoSync.gerUltimo
	gatoSync.gerUltimo = agora
	if donoVel then gatoSync.gerFase = gatoSync.gerFase + dtGer * multVel end
	if gatoSync.inicio then
		local dtSync = agora - gatoSync.ultimo
		gatoSync.ultimo = agora
		local vel = (agora - gatoSync.inicio >= SYNC_ACELERA_APOS) and SYNC_VELOCIDADE or 1
		gatoSync.fase = gatoSync.fase + dtSync * vel * multVel
	end
	for nome, d in pairs(defaultEmotes) do
		if d.animado and d.frames and #d.frames > 0 then
			local tempo = agora - (((nome == currentEmote) or (d.parceiroDe ~= nil and d.parceiroDe == currentEmote)) and emoteAnimInicio or 0)
			if donoVel and (nome == donoVel or nome == parVel or d.parceiroDe == donoVel) then tempo = gatoSync.gerFase end
			if nome == "Gatinho" then
				tempo = gatoSync.inicio and gatoSync.fase or 0
			elseif nome == "Treino" then
				if gatoSync.inicio then
					tempo = gatoSync.fase
				elseif currentEmote ~= "Treino" then
					tempo = 0
				end
			end
			if d.loop and d.duracao > 0 then
				tempo = tempo % d.duracao
			else
				tempo = clamp(tempo, 0, d.duracao)
			end
			local f = amostrarFrame(d, tempo)
			d.usaAtual = f.usa
			d.velAtual = f.vel
			d.itensVisAtual = f.itensVis
			d.dir, d.esq = f.dir, f.esq
			d.palmaDir, d.palmaEsq = f.palmaDir, f.palmaEsq
			d.dedosDir, d.dedosEsq = f.dedosDir, f.dedosEsq
			d.afastDir, d.afastEsq = f.afastDir, f.afastEsq
			d.cabeca, d.torso = f.cabeca, f.torso
			d.pernaDir, d.pernaEsq = f.pernaDir, f.pernaEsq
		end
	end
end

for _, d in pairs(defaultEmotes) do
	if d.animado and d.frames and #d.frames > 0 then
		prepararEmoteAnimado(d)
		local f = d.frames[1]
		d.usaAtual = f.usa
		d.velAtual = f.vel
		d.itensVisAtual = f.itensVis
		d.dir, d.esq = f.dir, f.esq
		d.palmaDir, d.palmaEsq = f.palmaDir, f.palmaEsq
		d.dedosDir, d.dedosEsq = f.dedosDir, f.dedosEsq
		d.afastDir, d.afastEsq = f.afastDir, f.afastEsq
		d.cabeca, d.torso = f.cabeca, f.torso
		d.pernaDir, d.pernaEsq = f.pernaDir, f.pernaEsq
	end
end

pcall(function() RunService:UnbindFromRenderStep("EmotesAnimados") end)
RunService:BindToRenderStep("EmotesAnimados", Enum.RenderPriority.First.Value, atualizarEmotesAnimados)
end

do
	local function f2(n)
		n = math.floor((tonumber(n) or 0) * 100 + 0.5) / 100 + 0
		return tostring(n)
	end
	local function v3s(t)
		t = t or {}
		return string.format("{ x = %s, y = %s, z = %s }", f2(t.x), f2(t.y), f2(t.z))
	end
	local function b6s(t)
		t = t or {}
		return string.format("{ x = %s, y = %s, z = %s, px = %s, py = %s, pz = %s }",
			f2(t.x), f2(t.y), f2(t.z), f2(t.px), f2(t.py), f2(t.pz))
	end
	local function dedosS(lista)
		local s = {}
		for i = 1, 5 do
			local d = copiaDedo(lista and lista[i])
			if dedoTemExtra(d) then
				s[i] = string.format("{%s,%s,%s,%s,%s,%s,%s,%s}", f2(d[1]), f2(d[2]), f2(d[3]), f2(d[4]), f2(d[5]), f2(d[6]), f2(d[7]), f2(d[8]))
			else
				s[i] = string.format("{%s,%s}", f2(d[1]), f2(d[2]))
			end
		end
		return "{ " .. table.concat(s, ", ") .. " }"
	end
	local function linhasPose(d, ind)
		return string.format(
			"%sdir = %s, palmaDir = %s,\n%sdedosDir = %s, afastDir = %s,\n%sesq = %s, palmaEsq = %s,\n%sdedosEsq = %s, afastEsq = %s,\n%scabeca = %s, torso = %s,\n%spernaDir = %s, pernaEsq = %s",
			ind, b6s(d.dir), v3s(d.palmaDir),
			ind, dedosS(d.dedosDir), f2(d.afastDir),
			ind, b6s(d.esq), v3s(d.palmaEsq),
			ind, dedosS(d.dedosEsq), f2(d.afastEsq),
			ind, b6s(d.cabeca), b6s(d.torso),
			ind, b6s(d.pernaDir), b6s(d.pernaEsq))
	end
	local function emoteParaTexto(nome, d)
		local nm = tostring(nome):gsub('"', "'")
		if d.animado and d.frames and #d.frames > 0 then
			local u = USA.uniao(d.frames, d.usa)
			local l = {}
			l[#l + 1] = string.format('["%s"] = {', nm)
			l[#l + 1] = string.format("\tanimado = true, duracao = %s, loop = %s, suave = %s,", f2(d.duracao or 1), tostring(d.loop == true), tostring(d.suave == true))
			l[#l + 1] = string.format("\tusa = { bracoDir = %s, bracoEsq = %s, cabeca = %s, torso = %s, pernas = %s },", tostring(u.bracoDir ~= false), tostring(u.bracoEsq ~= false), tostring(u.cabeca == true), tostring(u.torso == true), tostring(u.pernas == true))
			local itensTxt = ItensEmote.texto(d.itens, "\t")
			if itensTxt then l[#l + 1] = itensTxt .. "," end
			l[#l + 1] = "\tframes = {"
			for _, f in ipairs(d.frames) do
				l[#l + 1] = string.format("\t\t{ t = %s,", f2(f.t))
				l[#l + 1] = "\t\t\t" .. USA.texto(f.usa or d.usa) .. ","
				if f.vel ~= nil then l[#l + 1] = "\t\t\tvel = " .. f2(f.vel) .. "," end
				local visTxt = ItensEmote.visTexto(f.itensVis, #(d.itens or {}))
				if visTxt then l[#l + 1] = "\t\t\t" .. visTxt .. "," end
				l[#l + 1] = linhasPose(f, "\t\t\t") .. " },"
			end
			l[#l + 1] = "\t},"
			l[#l + 1] = "},"
			return table.concat(l, "\n")
		end
		local corpo = linhasPose(d, "\t")
		local itensTxt = ItensEmote.texto(d.itens, "\t")
		if itensTxt then corpo = corpo .. ",\n" .. itensTxt end
		return string.format('["%s"] = {\n%s\n},', nm, corpo)
	end

	local e = (getgenv and getgenv()) or _G
	e.EMOTEZ_PONTE = {
		listar = function()
			local n = {}
			for nome, d in pairs(defaultEmotes) do
				if type(d) == "table" and (d.dir or d.frames) and not d.loco and not d.parceiroDe then n[#n + 1] = nome end
			end
			table.sort(n)
			return n
		end,
		animado = function(nome)
			local d = defaultEmotes[nome]
			return d ~= nil and d.animado == true
		end,
		texto = function(nome)
			local d = defaultEmotes[nome]
			if not d then return nil end
			return emoteParaTexto(nome, d)
		end,
	}
end

local function bracoLivre(emote, ehDireito, frame)
	local d = emote and defaultEmotes[emote]
	if not (d and d.animado and d.usa) then return false end
	local u = USA.atual(d, frame) or d.usa
	if ehDireito then return u.bracoDir == false end
	return u.bracoEsq == false
end

local function extraDedoEmote(emote, id, ehDireito, frame)
	local d = frame or (emote and defaultEmotes[emote])
	if not d then return nil end
	local lista = ehDireito and d.dedosDir or d.dedosEsq
	return lista and lista[id] or nil
end

local function calcFingerCFrames(id, ehDireito, angBase, angPonta, afastDeg, ext)
	local c = CONFIG_DEDOS[id]
	local l = (ehDireito and CONFIG_POS.Direita or CONFIG_POS.Esquerda)[id]
	local radBase = rad(angBase * l.dir)
	local radPonta = rad(angPonta * l.dir)
	local rot = CFrame.fromAxisAngle(l.eixo, radBase)
	if afastDeg and afastDeg ~= 0 then
		rot = CFrame.Angles(rad(afastDeg), 0, 0) * rot
	end
	local origem = l.pos
	if ext then
		local m = ehDireito and 1 or -1
		local rx, ry, rz = ext[3] or 0, ext[4] or 0, ext[5] or 0
		local px, py, pz = ext[6] or 0, ext[7] or 0, ext[8] or 0
		origem = l.pos + Vector3.new(px * m, py, pz)
		rot = CFrame.Angles(rad(rx), rad(ry * m), rad(rz * m)) * rot
	end
	local baseCF = CFrame.new(origem) * rot * CFrame.new(0, -c.tampBase.Y / 2, 0)
	local pivot = baseCF * CFrame.new(0, -c.tampBase.Y / 2, 0)
	local pontaCF = pivot * CFrame.fromAxisAngle(l.eixo, radPonta) * CFrame.new(0, -c.tampPonta.Y / 2, 0)
	return baseCF, pontaCF, pivot
end

local function calcJuntaCFrames(id, ehDireito, angPonta, pivotCF)
	local c = CONFIG_DEDOS[id]
	local l = (ehDireito and CONFIG_POS.Direita or CONFIG_POS.Esquerda)[id]
	local th = rad(angPonta * l.dir)
	th = clamp(th, rad(-170), rad(170))
	local lado = (th > 0) and -1 or 1
	local r = (c.tampBase.X / 2) * JUNTA_ESCALA
	local prof = c.tampBase.Z * JUNTA_PROFUND

	local P = Vector3.new(0, 0, 0)
	local A = Vector3.new(lado * r, 0, 0)
	local C = Vector3.new(lado * r * cos(th), lado * r * sin(th), 0)
	local M = (A + C) / 2

	local back = (M - P).Unit
	local perp = Vector3.new(-back.Y, back.X, 0)
	local up1 = ((A - M):Dot(perp) >= 0) and perp or -perp
	local up2 = -up1

	local a = (M - P).Magnitude
	local b = (A - M).Magnitude
	a, b = math.max(a, 0.001), math.max(b, 0.001)

	local cf1 = pivotCF * CFrame.fromMatrix((A + P) / 2, up1:Cross(back), up1, back)
	local cf2 = pivotCF * CFrame.fromMatrix((C + P) / 2, up2:Cross(back), up2, back)
	return cf1, Vector3.new(prof, b, a), cf2, Vector3.new(prof, b, a)
end

local function alvoDedosEmote(emote, id, ehDireito, frame)
	if emoteAnimado(emote) then
		local d = frame or defaultEmotes[emote]
		local f = (ehDireito and d.dedosDir or d.dedosEsq)[id]
		return f[1], f[2]
	elseif emote == "Tchau" then
		return math.random(-5, 5), 0
	elseif emote == "Paz" then
		if id == 1 then
			return 53, 65
		elseif ehDireito and (id == 2 or id == 3) then
			return 0, 0
		end
		return 85, 90
	elseif emote == "Apontar" then
		if id == 2 and ehDireito then return 0, 0 end
		return 90, 90
	elseif emote == "Bow" then
		return 30, 80
	elseif emote == "Cala a Boca" then
		if ehDireito then

			if id == 2 then return 0, 0 end
			if id == 1 then return 60, 60 end
			return 90, 90
		end

		local k = 0.5 + 0.5 * sin(tick() * 10)
		if id == 1 then return 10 + 25 * k, 10 + 25 * k end
		return 5 + 55 * k, 5 + 45 * k
	elseif emote == "Braços Cruzados" then
		local d = defaultEmotes["Braços Cruzados"]
		local f = (ehDireito and d.dedosDir or d.dedosEsq)[id]
		return f[1], f[2]
	elseif emote == "Maçaneta" or emote == "Deitado de Frente" or emote == "Sentar" or emote == "Ajoelhar" or emote == "Dormir" or emote == "Dormir2"
		or emote == "Gatinho" or emote == "Treino" then

		local d = defaultEmotes[emote]
		local f = (ehDireito and d.dedosDir or d.dedosEsq)[id]
		return f[1], f[2]
	elseif emote == "Pirulito" then

		local d = defaultEmotes["Pirulito"]
		local f = (ehDireito and d.dedosDir or d.dedosEsq)[id]
		if ehDireito and id == 2 then
			local k = 0.5 + 0.5 * sin(tick() * 7)
			return (f[1] or 18) + 6 * k, (f[2] or 63) + 4 * k
		end
		return f[1], f[2]
	elseif emote == "Dedo" then
		if not ehDireito then return 10, 10 end
		if id == 3 then return 0, 0 end
		if id == 1 then return 60, 70 end
		return 90, 90
	elseif emote == "Citação" then
		if ehDireito then
			if id == 2 then return 0, 0 end
			return 90, 90
		end

		if id == 1 then return 28, 31 end
		if id == 2 then return 28, 60 end
		return 0, 0
	elseif emote == "Sentido" then
		if not ehDireito then return 10, 10 end
		return 0, 0
	elseif emote == "Convidando" then
		if not ehDireito then return 10, 10 end
		if id == 2 then
			local c = 40 + 40 * sin(tick() * 8)
			return c, c
		elseif id == 1 then
			return 60, 60
		end
		return 90, 90
	elseif emote == "Relaxar" then
		local d = defaultEmotes["Relaxar"]
		local f = (ehDireito and d.dedosDir or d.dedosEsq)[id]
		if not ehDireito then return f[1], f[2] end

		local inten = 0
		if relaxTempo > RELAX.delay then
			inten = clamp((relaxTempo - RELAX.delay) / RELAX.buildup, 0, 1)
		end
		local vel = 9 + RELAX.rubVelExtra * inten
		local k = 0.5 + 0.5 * sin(tick() * vel)
		local ampBase = 12 + 10 * inten
		local ampPonta = 10 + 8 * inten
		if id == 2 or id == 3 then
			return f[1] + ampBase * k, f[2] + ampPonta * k
		end
		return f[1], f[2]
	end
	return nil
end

local function poseVazia()
	return {
		wR = 0, wL = 0, wN = 0, wB = 0, wP = 0,
		R = CFrame.new(), L = CFrame.new(), N = CFrame.new(), B = CFrame.new(),
		PR = CFrame.new(), PL = CFrame.new(),
	}
end

local function cfBraco(p)
	return CFrame.new(p.px, p.py, p.pz) * CFrame.Angles(rad(p.x), rad(p.y), rad(p.z))
end

local function cfRot(p)
	return CFrame.new(p.px or 0, p.py or 0, p.pz or 0) * CFrame.Angles(rad(p.x), rad(p.y), rad(p.z))
end

local function cfPerna(p)
	return CFrame.new(p.px or 0, p.py or 0, p.pz or 0) * CFrame.Angles(rad(p.x), rad(p.y), rad(p.z))
end

local C0_R6 = {
	root = CFrame.new(0, 0, 0, -1, 0, 0, 0, 0, 1, 0, 1, 0),
	neck = CFrame.new(0, 1, 0, -1, 0, 0, 0, 0, 1, 0, 1, 0),
	rs = CFrame.new(1, 0.5, 0, 0, 0, 1, 0, 1, 0, -1, 0, 0),
	ls = CFrame.new(-1, 0.5, 0, 0, 0, -1, 0, 1, 0, 1, 0, 0),
	rh = CFrame.new(1, -1, 0, 0, 0, 1, 0, 1, 0, -1, 0, 0),
	lh = CFrame.new(-1, -1, 0, 0, 0, -1, 0, 1, 0, 1, 0, 0),
}

local function fixaNoMundo(c0, T, D)
	local R = C0_R6.root
	return c0:Inverse() * R * D:Inverse() * R:Inverse() * c0 * T
end

local function calcularPoseCustom(src, cfg)
	src = src or customPose
	cfg = cfg or animConfig
	local P = poseVazia()
	if cfg.direita then
		P.wR = 1
		P.R = cfBraco(src.direita.braco)
	end
	if cfg.esquerda then
		P.wL = 1
		P.L = cfBraco(src.esquerda.braco)
	end
	if cfg.cabeca then
		P.wN = 1
		P.N = cfRot(src.cabeca)
	end
	if cfg.torso then
		P.wB = 1
		P.B = cfPerna(src.torso)
	end
	if cfg.pernas then
		P.wP = 1
		P.PR = cfPerna(src.pernaDir)
		P.PL = cfPerna(src.pernaEsq)
	end
	return P
end

do
	local LOCO = {
		ativo = false,
		mesclarComEmote = true,
		limiteCorrida = 16,
		histerese = 0.4,
		atrasoQueda = 0.31,
		nome = nil,
		tempo = 0,
		fade = 1,
		arDesde = nil,
		de = {}, saida = {}, buf = {},
	}
	KAME.LOCO = LOCO

	LOCO.anims = {
		idle = {
			loop = true, cr = true, duracao = 4, modo = "tempo", fade = 0.25,
			frames = {
				{ t = 0,
					dir = { x = -4, z = 3 }, esq = { x = -4, z = -4.3 },
					pernaDir = { x = -3 }, pernaEsq = { x = -3 },
					torso = { x = 1.2 }, cabeca = { x = -1, y = 1.4 } },
				{ t = 0.5,
					dir = { x = -5, z = 4.4 }, esq = { x = -5, z = -5 },
					pernaDir = { x = -3, z = 1.1 }, pernaEsq = { x = -3, z = 1.1 },
					torso = { x = 2, pz = 0.03 }, cabeca = { x = -1.8, y = 1.4, z = 2.8 } },
				{ t = 1,
					dir = { x = -4, z = 5 }, esq = { x = -4, z = -4.5 },
					pernaDir = { x = -3, z = 1.5 }, pernaEsq = { x = -3, z = 1.5 },
					torso = { x = 1.2 }, cabeca = { x = -1, y = 0.5, z = 4 } },
				{ t = 1.5,
					dir = { x = -3, z = 4.4 }, esq = { x = -3, z = -3.2 },
					pernaDir = { x = -3, z = 1.1 }, pernaEsq = { x = -3, z = 1.1 },
					torso = { x = 0.4, pz = -0.03 }, cabeca = { x = -0.2, y = -0.6, z = 2.8 } },
				{ t = 2,
					dir = { x = -4, z = 3 }, esq = { x = -4, z = -1.7 },
					pernaDir = { x = -3 }, pernaEsq = { x = -3 },
					torso = { x = 1.2 }, cabeca = { x = -1, y = -1.4 } },
				{ t = 2.5,
					dir = { x = -5, z = 1.6 }, esq = { x = -5, z = -1 },
					pernaDir = { x = -3, z = -1.1 }, pernaEsq = { x = -3, z = -1.1 },
					torso = { x = 2, pz = 0.03 }, cabeca = { x = -1.8, y = -1.4, z = -2.8 } },
				{ t = 3,
					dir = { x = -4, z = 1 }, esq = { x = -4, z = -1.5 },
					pernaDir = { x = -3, z = -1.5 }, pernaEsq = { x = -3, z = -1.5 },
					torso = { x = 1.2 }, cabeca = { x = -1, y = -0.5, z = -4 } },
				{ t = 3.5,
					dir = { x = -3, z = 1.6 }, esq = { x = -3, z = -2.8 },
					pernaDir = { x = -3, z = -1.1 }, pernaEsq = { x = -3, z = -1.1 },
					torso = { x = 0.4, pz = -0.03 }, cabeca = { x = -0.2, y = 0.6, z = -2.8 } },
			},
		},
		walk = {
			loop = true, cr = true, duracao = 1, modo = "dist", passo = 5.4, grupo = "andar", fade = 0.15,
			frames = {
				{ t = 0,
					dir = { x = -5, z = -28 }, esq = { x = -5, z = -28 },
					pernaDir = { x = -3, z = 32 }, pernaEsq = { x = -3, z = 32 },
					torso = { x = 3, z = -5, pz = -0.14 }, cabeca = { x = -2, z = 3.5 } },
				{ t = 0.083,
					dir = { x = -5, z = -24.2 }, esq = { x = -5, z = -24.2 },
					pernaDir = { x = -3, z = 27.7 }, pernaEsq = { x = -3, z = 27.7, py = 0.06 },
					torso = { x = 3, z = -4.3, pz = -0.11 }, cabeca = { x = -2, z = 3 } },
				{ t = 0.167,
					dir = { x = -5, z = -14 }, esq = { x = -5, z = -14 },
					pernaDir = { x = -3, z = 16 }, pernaEsq = { x = -3, z = 16, py = 0.1 },
					torso = { x = 3, z = -2.5, pz = -0.04 }, cabeca = { x = -2, z = 1.8 } },
				{ t = 0.25,
					dir = { x = -5 }, esq = { x = -5 },
					pernaDir = { x = -3 }, pernaEsq = { x = -3, py = 0.12 },
					torso = { x = 3 }, cabeca = { x = -2 } },
				{ t = 0.333,
					dir = { x = -5, z = 14 }, esq = { x = -5, z = 14 },
					pernaDir = { x = -3, z = -16 }, pernaEsq = { x = -3, z = -16, py = 0.1 },
					torso = { x = 3, z = 2.5, pz = -0.03 }, cabeca = { x = -2, z = -1.7 } },
				{ t = 0.417,
					dir = { x = -5, z = 24.2 }, esq = { x = -5, z = 24.2 },
					pernaDir = { x = -3, z = -27.7 }, pernaEsq = { x = -3, z = -27.7, py = 0.06 },
					torso = { x = 3, z = 4.3, pz = -0.11 }, cabeca = { x = -2, z = -3 } },
				{ t = 0.5,
					dir = { x = -5, z = 28 }, esq = { x = -5, z = 28 },
					pernaDir = { x = -3, z = -32 }, pernaEsq = { x = -3, z = -32 },
					torso = { x = 3, z = 5, pz = -0.14 }, cabeca = { x = -2, z = -3.5 } },
				{ t = 0.583,
					dir = { x = -5, z = 24.2 }, esq = { x = -5, z = 24.2 },
					pernaDir = { x = -3, z = -27.7, py = 0.06 }, pernaEsq = { x = -3, z = -27.7 },
					torso = { x = 3, z = 4.3, pz = -0.1 }, cabeca = { x = -2, z = -3 } },
				{ t = 0.667,
					dir = { x = -5, z = 14 }, esq = { x = -5, z = 14 },
					pernaDir = { x = -3, z = -16, py = 0.1 }, pernaEsq = { x = -3, z = -16 },
					torso = { x = 3, z = 2.5, pz = -0.04 }, cabeca = { x = -2, z = -1.8 } },
				{ t = 0.75,
					dir = { x = -5 }, esq = { x = -5 },
					pernaDir = { x = -3, py = 0.12 }, pernaEsq = { x = -3 },
					torso = { x = 3 }, cabeca = { x = -2 } },
				{ t = 0.833,
					dir = { x = -5, z = -14 }, esq = { x = -5, z = -14 },
					pernaDir = { x = -3, z = 16, py = 0.1 }, pernaEsq = { x = -3, z = 16 },
					torso = { x = 3, z = -2.5, pz = -0.04 }, cabeca = { x = -2, z = 1.8 } },
				{ t = 0.917,
					dir = { x = -5, z = -24.2 }, esq = { x = -5, z = -24.2 },
					pernaDir = { x = -3, z = 27.7, py = 0.06 }, pernaEsq = { x = -3, z = 27.7 },
					torso = { x = 3, z = -4.3, pz = -0.1 }, cabeca = { x = -2, z = 3 } },
			},
		},
		run = {
			loop = true, cr = false, duracao = 1, modo = "dist", passo = 7.6, grupo = "andar", fade = 0.15,
			usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
			frames = {
				{ t = 0,
					usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
					dir = { x = -8, y = 0, z = -54, px = -0.39, py = -0.25, pz = 0 }, palmaDir = { x = 0, y = 0, z = 0 },
					dedosDir = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastDir = 0,
					esq = { x = -8, y = 0, z = -54, px = -0.39, py = -0.25, pz = 0 }, palmaEsq = { x = 0, y = 0, z = 0 },
					dedosEsq = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastEsq = 0,
					cabeca = { x = -10, y = 0, z = 6, px = 0, py = 0, pz = 0 }, torso = { x = 15.5, y = 0, z = -8, px = 0, py = 0, pz = -0.28 },
					pernaDir = { x = 0, y = 0, z = 58, px = 0.66, py = 0.06, pz = 0 }, pernaEsq = { x = -3, y = 0, z = 58, px = 0.4, py = -0.1, pz = 0 } },
				{ t = 0.25,
					usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
					dir = { x = -8, y = 0, z = 0, px = 0, py = -0.25, pz = 0 }, palmaDir = { x = 0, y = 0, z = 0 },
					dedosDir = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastDir = 0,
					esq = { x = -8, y = 0, z = 0, px = 0, py = -0.25, pz = 0 }, palmaEsq = { x = 0, y = 0, z = 0 },
					dedosEsq = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastEsq = 0,
					cabeca = { x = -10, y = 0, z = 0, px = 0, py = 0, pz = 0 }, torso = { x = 10, y = 0, z = 0, px = 0, py = 0, pz = 0 },
					pernaDir = { x = -3, y = 0, z = 0, px = 0.33, py = 0.03, pz = 0 }, pernaEsq = { x = -3, y = 0, z = 0, px = -0.33, py = 0.03, pz = 0 } },
				{ t = 0.5,
					usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
					dir = { x = -8, y = 0, z = 54, px = 0.39, py = -0.25, pz = 0 }, palmaDir = { x = 0, y = 0, z = 0 },
					dedosDir = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastDir = 0,
					esq = { x = -8, y = 0, z = 54, px = 0.39, py = -0.25, pz = 0 }, palmaEsq = { x = 0, y = 0, z = 0 },
					dedosEsq = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastEsq = 0,
					cabeca = { x = -10, y = 0, z = -6, px = 0, py = 0, pz = 0 }, torso = { x = 15.5, y = 0, z = 8, px = 0, py = 0, pz = -0.28 },
					pernaDir = { x = 0, y = 0, z = -58, px = -0.4, py = -0.1, pz = 0 }, pernaEsq = { x = -3, y = 0, z = -58, px = -0.4, py = 0.06, pz = 0 } },
				{ t = 0.75,
					usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
					dir = { x = -8, y = 0, z = 0, px = 0, py = -0.25, pz = 0 }, palmaDir = { x = 0, y = 0, z = 0 },
					dedosDir = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastDir = 0,
					esq = { x = -8, y = 0, z = 0, px = 0, py = -0.25, pz = 0 }, palmaEsq = { x = 0, y = 0, z = 0 },
					dedosEsq = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastEsq = 0,
					cabeca = { x = -10, y = 0, z = 0, px = 0, py = 0, pz = 0 }, torso = { x = 10, y = 0, z = 0, px = 0, py = 0, pz = 0 },
					pernaDir = { x = -3, y = 0, z = 0, px = 0.33, py = 0.03, pz = 0 }, pernaEsq = { x = -3, y = 0, z = 0, px = -0.33, py = 0.03, pz = 0 } },
			},
		},
		jump = {
			loop = true, cr = true, duracao = 0.31, modo = "tempo", fade = 0.08,
			usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
			frames = {
				{ t = 0,
					usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
					dir = { x = -80, y = 15, z = 28, px = 0.15, py = -0.29, pz = 0.49 }, palmaDir = { x = 0, y = 0, z = 0 },
					dedosDir = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastDir = 0,
					esq = { x = -80, y = -15, z = -28, px = -0.15, py = -0.29, pz = 0.49 }, palmaEsq = { x = 0, y = 0, z = 0 },
					dedosEsq = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastEsq = 0,
					cabeca = { x = 20, y = 0, z = 0, px = 0, py = -0.1, pz = 0.05 }, torso = { x = -4, y = 0, z = 0, px = 0, py = 0, pz = 0 },
					pernaDir = { x = -5, y = -2, z = -25, px = 1.17, py = 0.67, pz = 0.09 }, pernaEsq = { x = -5, y = 2, z = 12, px = 0, py = 0, pz = 0 } },
				{ t = 0.31,
					usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
					dir = { x = -80, y = 15, z = 28, px = 0.15, py = -0.29, pz = 0.49 }, palmaDir = { x = 0, y = 0, z = 0 },
					dedosDir = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastDir = 0,
					esq = { x = -80, y = -15, z = -28, px = -0.15, py = -0.29, pz = 0.49 }, palmaEsq = { x = 0, y = 0, z = 0 },
					dedosEsq = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastEsq = 0,
					cabeca = { x = 20, y = 0, z = 0, px = 0, py = -0.1, pz = 0.05 }, torso = { x = -4, y = 0, z = 0, px = 0, py = 0, pz = 0 },
					pernaDir = { x = -5, y = -2, z = -25, px = 1.17, py = 0.67, pz = 0.09 }, pernaEsq = { x = -5, y = 2, z = 12, px = 0, py = 0, pz = 0 } },
			},
		},
		fall = {
			loop = true, cr = true, duracao = 1, modo = "tempo", fade = 0.2,
			usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
			frames = {
				{ t = 0,
					usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
					dir = { x = -90, y = 0, z = 20, px = 0.07, py = -0.2, pz = 0.48 }, palmaDir = { x = 0, y = 0, z = 0 },
					dedosDir = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastDir = 0,
					esq = { x = -90, y = 0, z = -20, px = -0.07, py = -0.2, pz = 0.48 }, palmaEsq = { x = 0, y = 0, z = 0 },
					dedosEsq = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastEsq = 0,
					cabeca = { x = 10, y = 0, z = 0, px = 0, py = 0, pz = 0 }, torso = { x = 7.1, y = 0, z = 0, px = 0, py = 0, pz = 0 },
					pernaDir = { x = 0, y = 11, z = -39, px = 1.14, py = 0.52, pz = 0.09 }, pernaEsq = { x = 0, y = -11, z = 39, px = -1.14, py = 0.52, pz = 0.09 } },
				{ t = 1,
					usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
					dir = { x = -90, y = 0, z = 20, px = 0.07, py = -0.2, pz = 0.48 }, palmaDir = { x = 0, y = 0, z = 0 },
					dedosDir = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastDir = 0,
					esq = { x = -90, y = 0, z = -20, px = -0.07, py = -0.2, pz = 0.48 }, palmaEsq = { x = 0, y = 0, z = 0 },
					dedosEsq = { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} }, afastEsq = 0,
					cabeca = { x = 10, y = 0, z = 0, px = 0, py = 0, pz = 0 }, torso = { x = 7.1, y = 0, z = 0, px = 0, py = 0, pz = 0 },
					pernaDir = { x = 0, y = 11, z = -39, px = 1.14, py = 0.52, pz = 0.09 }, pernaEsq = { x = 0, y = -11, z = 39, px = -1.14, py = 0.52, pz = 0.09 } },
			},
		},
		climb = {
			loop = true, cr = true, duracao = 1, modo = "distY", passo = 6, fade = 0.15,
			frames = {
				{ t = 0,
					dir = { x = -15, z = 150 }, esq = { x = -15, z = -150 },
					pernaDir = { x = -4, z = 14 }, pernaEsq = { x = -4, z = -14 },
					torso = {}, cabeca = { x = -12 } },
				{ t = 0.083,
					dir = { x = -15, z = 162.5 }, esq = { x = -15, z = -137.5 },
					pernaDir = { x = -4, z = 4 }, pernaEsq = { x = -4, z = -24, py = 0.07 },
					torso = { z = 2, pz = 0.03 }, cabeca = { x = -12, z = -1.5 } },
				{ t = 0.167,
					dir = { x = -15, z = 171.7 }, esq = { x = -15, z = -128.3 },
					pernaDir = { x = -4, z = -3.3 }, pernaEsq = { x = -4, z = -31.3, py = 0.13 },
					torso = { z = 3.5, pz = 0.03 }, cabeca = { x = -12, z = -2.6 } },
				{ t = 0.25,
					dir = { x = -15, z = 175 }, esq = { x = -15, z = -125 },
					pernaDir = { x = -4, z = -6 }, pernaEsq = { x = -4, z = -34, py = 0.15 },
					torso = { z = 4 }, cabeca = { x = -12, z = -3 } },
				{ t = 0.333,
					dir = { x = -15, z = 171.7 }, esq = { x = -15, z = -128.3 },
					pernaDir = { x = -4, z = -3.3 }, pernaEsq = { x = -4, z = -31.3, py = 0.13 },
					torso = { z = 3.5, pz = -0.03 }, cabeca = { x = -12, z = -2.6 } },
				{ t = 0.417,
					dir = { x = -15, z = 162.5 }, esq = { x = -15, z = -137.5 },
					pernaDir = { x = -4, z = 4 }, pernaEsq = { x = -4, z = -24, py = 0.07 },
					torso = { z = 2, pz = -0.03 }, cabeca = { x = -12, z = -1.5 } },
				{ t = 0.5,
					dir = { x = -15, z = 150 }, esq = { x = -15, z = -150 },
					pernaDir = { x = -4, z = 14 }, pernaEsq = { x = -4, z = -14 },
					torso = {}, cabeca = { x = -12 } },
				{ t = 0.583,
					dir = { x = -15, z = 137.5 }, esq = { x = -15, z = -162.5 },
					pernaDir = { x = -4, z = 24, py = 0.07 }, pernaEsq = { x = -4, z = -4 },
					torso = { z = -2, pz = 0.03 }, cabeca = { x = -12, z = 1.5 } },
				{ t = 0.667,
					dir = { x = -15, z = 128.3 }, esq = { x = -15, z = -171.7 },
					pernaDir = { x = -4, z = 31.3, py = 0.13 }, pernaEsq = { x = -4, z = 3.3 },
					torso = { z = -3.5, pz = 0.03 }, cabeca = { x = -12, z = 2.6 } },
				{ t = 0.75,
					dir = { x = -15, z = 125 }, esq = { x = -15, z = -175 },
					pernaDir = { x = -4, z = 34, py = 0.15 }, pernaEsq = { x = -4, z = 6 },
					torso = { z = -4 }, cabeca = { x = -12, z = 3 } },
				{ t = 0.833,
					dir = { x = -15, z = 128.3 }, esq = { x = -15, z = -171.7 },
					pernaDir = { x = -4, z = 31.3, py = 0.13 }, pernaEsq = { x = -4, z = 3.3 },
					torso = { z = -3.5, pz = -0.03 }, cabeca = { x = -12, z = 2.6 } },
				{ t = 0.917,
					dir = { x = -15, z = 137.5 }, esq = { x = -15, z = -162.5 },
					pernaDir = { x = -4, z = 24, py = 0.08 }, pernaEsq = { x = -4, z = -4 },
					torso = { z = -2, pz = -0.03 }, cabeca = { x = -12, z = 1.5 } },
			},
		},
		swim = {
			loop = true, cr = true, duracao = 1, modo = "vel", ref = 9, rmin = 0.7, rmax = 1.8, fade = 0.25,
			giro = { [3] = -360, [9] = 360 },
			frames = {
				{ t = 0,
					dir = { x = -10, z = 180 }, esq = { x = -10 },
					pernaDir = { x = -4 }, pernaEsq = { x = -4 },
					torso = { x = 65 }, cabeca = { x = -55 } },
				{ t = 0.083,
					dir = { x = -10, z = 139.2 }, esq = { x = -10, z = 40.8 },
					pernaDir = { x = -4, z = 15.6 }, pernaEsq = { x = -4, z = 15.6 },
					torso = { x = 65, z = 3 }, cabeca = { x = -55, z = -2 } },
				{ t = 0.167,
					dir = { x = -10, z = 101.3 }, esq = { x = -10, z = 78.7 },
					pernaDir = { x = -4, z = 15.6 }, pernaEsq = { x = -4, z = 15.6 },
					torso = { x = 65, z = 5.2 }, cabeca = { x = -55, z = -3.5 } },
				{ t = 0.25,
					dir = { x = -10, z = 68.4 }, esq = { x = -10, z = 111.6 },
					pernaDir = { x = -4 }, pernaEsq = { x = -4 },
					torso = { x = 65, z = 6 }, cabeca = { x = -55, z = -4 } },
				{ t = 0.333,
					dir = { x = -10, z = 41.3 }, esq = { x = -10, z = 138.7 },
					pernaDir = { x = -4, z = -15.6 }, pernaEsq = { x = -4, z = -15.6 },
					torso = { x = 65, z = 5.2 }, cabeca = { x = -55, z = -3.5 } },
				{ t = 0.417,
					dir = { x = -10, z = 19.2 }, esq = { x = -10, z = 160.8 },
					pernaDir = { x = -4, z = -15.6 }, pernaEsq = { x = -4, z = -15.6 },
					torso = { x = 65, z = 3 }, cabeca = { x = -55, z = -2 } },
				{ t = 0.5,
					dir = { x = -10 }, esq = { x = -10, z = 180 },
					pernaDir = { x = -4 }, pernaEsq = { x = -4 },
					torso = { x = 65 }, cabeca = { x = -55 } },
				{ t = 0.583,
					dir = { x = -10, z = -19.2 }, esq = { x = -10, z = 199.2 },
					pernaDir = { x = -4, z = 15.6 }, pernaEsq = { x = -4, z = 15.6 },
					torso = { x = 65, z = -3 }, cabeca = { x = -55, z = 2 } },
				{ t = 0.667,
					dir = { x = -10, z = -41.3 }, esq = { x = -10, z = 221.3 },
					pernaDir = { x = -4, z = 15.6 }, pernaEsq = { x = -4, z = 15.6 },
					torso = { x = 65, z = -5.2 }, cabeca = { x = -55, z = 3.5 } },
				{ t = 0.75,
					dir = { x = -10, z = -68.4 }, esq = { x = -10, z = 248.4 },
					pernaDir = { x = -4 }, pernaEsq = { x = -4 },
					torso = { x = 65, z = -6 }, cabeca = { x = -55, z = 4 } },
				{ t = 0.833,
					dir = { x = -10, z = -101.3 }, esq = { x = -10, z = 281.3 },
					pernaDir = { x = -4, z = -15.6 }, pernaEsq = { x = -4, z = -15.6 },
					torso = { x = 65, z = -5.2 }, cabeca = { x = -55, z = 3.5 } },
				{ t = 0.917,
					dir = { x = -10, z = -139.2 }, esq = { x = -10, z = 319.2 },
					pernaDir = { x = -4, z = -15.6 }, pernaEsq = { x = -4, z = -15.6 },
					torso = { x = 65, z = -3 }, cabeca = { x = -55, z = 2 } },
			},
		},
		swimIdle = {
			loop = true, cr = true, duracao = 1.2, modo = "tempo", fade = 0.25,
			frames = {
				{ t = 0,
					dir = { x = -60, z = 24 }, esq = { x = -60, z = -24 },
					pernaDir = { x = -8 }, pernaEsq = { x = -8 },
					torso = {}, cabeca = { x = -4 } },
				{ t = 0.15,
					dir = { x = -52.9, z = 20.5 }, esq = { x = -52.9, z = -20.5 },
					pernaDir = { x = -8, z = 15.6 }, pernaEsq = { x = -8, z = 15.6 },
					torso = { pz = 0.04 }, cabeca = { x = -4 } },
				{ t = 0.3,
					dir = { x = -50, z = 12 }, esq = { x = -50, z = -12 },
					pernaDir = { x = -8, z = 22 }, pernaEsq = { x = -8, z = 22 },
					torso = { pz = 0.06 }, cabeca = { x = -4 } },
				{ t = 0.45,
					dir = { x = -52.9, z = 3.5 }, esq = { x = -52.9, z = -3.5 },
					pernaDir = { x = -8, z = 15.6 }, pernaEsq = { x = -8, z = 15.6 },
					torso = { pz = 0.04 }, cabeca = { x = -4 } },
				{ t = 0.6,
					dir = { x = -60 }, esq = { x = -60 },
					pernaDir = { x = -8 }, pernaEsq = { x = -8 },
					torso = {}, cabeca = { x = -4 } },
				{ t = 0.75,
					dir = { x = -67.1, z = 3.5 }, esq = { x = -67.1, z = -3.5 },
					pernaDir = { x = -8, z = -15.6 }, pernaEsq = { x = -8, z = -15.6 },
					torso = { pz = -0.04 }, cabeca = { x = -4 } },
				{ t = 0.9,
					dir = { x = -70, z = 12 }, esq = { x = -70, z = -12 },
					pernaDir = { x = -8, z = -22 }, pernaEsq = { x = -8, z = -22 },
					torso = { pz = -0.06 }, cabeca = { x = -4 } },
				{ t = 1.05,
					dir = { x = -67.1, z = 20.5 }, esq = { x = -67.1, z = -20.5 },
					pernaDir = { x = -8, z = -15.6 }, pernaEsq = { x = -8, z = -15.6 },
					torso = { pz = -0.04 }, cabeca = { x = -4 } },
			},
		},
	}

	local PARTES = { "dir", "esq", "pernaDir", "pernaEsq", "torso", "cabeca" }
	local CAMPOS = { "x", "y", "z", "px", "py", "pz" }
	local NV = #PARTES * #CAMPOS

	for _, A in pairs(LOCO.anims) do
		table.sort(A.frames, function(a, b) return a.t < b.t end)
		A.n = #A.frames
		A.v, A.t = {}, {}
		for i, f in ipairs(A.frames) do
			local v = {}
			for p, nomeP in ipairs(PARTES) do
				local tb = f[nomeP] or {}
				for c, campo in ipairs(CAMPOS) do
					v[(p - 1) * 6 + c] = tb[campo] or 0
				end
			end
			A.v[i], A.t[i] = v, f.t
		end
	end
	for i = 1, NV do
		LOCO.de[i], LOCO.saida[i], LOCO.buf[i] = 0, 0, 0
	end

	local function ch(A, idx, c)
		local n = A.n
		if A.loop then
			local k = (idx - 1) % n + 1
			local val = A.v[k][c]
			local g = A.giro and A.giro[c]
			if g then val = val + g * ((idx - k) / n) end
			return val
		end
		if idx < 1 then idx = 1 elseif idx > n then idx = n end
		return A.v[idx][c]
	end

	local function amostrar(A, tempo, out)
		local n, ts = A.n, A.t
		if n == 1 then
			for c = 1, NV do out[c] = A.v[1][c] end
			return
		end
		local j, u
		if A.loop then
			j = n
			for i = 1, n - 1 do
				if tempo < ts[i + 1] then
					j = i
					break
				end
			end
			local ini = ts[j]
			local fim = (j < n) and ts[j + 1] or (A.duracao + ts[1])
			u = (tempo - ini) / math.max(fim - ini, 1e-4)
		else
			if tempo <= ts[1] then
				j, u = 1, 0
			elseif tempo >= ts[n] then
				j, u = n - 1, 1
			else
				j = n - 1
				for i = 1, n - 1 do
					if tempo < ts[i + 1] then
						j = i
						break
					end
				end
				u = (tempo - ts[j]) / math.max(ts[j + 1] - ts[j], 1e-4)
			end
		end
		u = clamp(u, 0, 1)
		if A.cr then
			local u2, u3 = u * u, u * u * u
			for c = 1, NV do
				local p0, p1, p2, p3 = ch(A, j - 1, c), ch(A, j, c), ch(A, j + 1, c), ch(A, j + 2, c)
				out[c] = 0.5 * (2 * p1 + (-p0 + p2) * u + (2 * p0 - 5 * p1 + 4 * p2 - p3) * u2 + (-p0 + 3 * p1 - 3 * p2 + p3) * u3)
			end
		else
			local s = u * u * (3 - 2 * u)
			for c = 1, NV do
				local a, b = ch(A, j, c), ch(A, j + 1, c)
				out[c] = a + (b - a) * s
			end
		end
	end

	local function avancar(A, dt, vh, vy)
		local rate = 1
		local m = A.modo
		if m == "dist" then
			rate = vh * A.duracao / A.passo
		elseif m == "distY" then
			rate = (math.abs(vy) > 0.4) and (vy * A.duracao / A.passo) or 0
		elseif m == "vel" then
			rate = clamp(vh / A.ref, A.rmin, A.rmax)
		end
		local t = LOCO.tempo + dt * rate
		if A.loop then
			t = t % A.duracao
		else
			t = math.min(t, A.duracao)
		end
		LOCO.tempo = t
	end

	local HS = Enum.HumanoidStateType
	local ESTADOS_LIVRES = {
		[HS.Dead] = true, [HS.Seated] = true, [HS.Physics] = true, [HS.Ragdoll] = true,
		[HS.FallingDown] = true, [HS.GettingUp] = true, [HS.PlatformStanding] = true, [HS.Flying] = true,
	}

	local function escolher(hum, root)
		if hum.Health <= 0 or hum.Sit or hum.PlatformStand then return nil end
		local st = hum:GetState()
		if ESTADOS_LIVRES[st] then return nil end
		local vel = root.AssemblyLinearVelocity
		local vh = math.sqrt(vel.X * vel.X + vel.Z * vel.Z)
		local vy = vel.Y

		if st == HS.Climbing then
			LOCO.arDesde = nil
			return "climb", vh, vy
		end
		if st == HS.Swimming then
			LOCO.arDesde = nil
			return (vh > 1.5) and "swim" or "swimIdle", vh, vy
		end
		if st == HS.Jumping or st == HS.Freefall then
			local agora = os.clock()
			if not LOCO.arDesde then LOCO.arDesde = agora end
			if st == HS.Jumping or vy > 4 then return "jump", vh, vy end
			if agora - LOCO.arDesde >= LOCO.atrasoQueda then return "fall", vh, vy end
		else
			LOCO.arDesde = nil
		end

		if vh < 0.6 then return "idle", vh, vy end
		local lim = LOCO.limiteCorrida
		if LOCO.nome == "run" then
			return (vh < lim - LOCO.histerese) and "walk" or "run", vh, vy
		end
		return (vh > lim + LOCO.histerese) and "run" or "walk", vh, vy
	end

	local function cf6(v, o)
		return CFrame.new(v[o + 3], v[o + 4], v[o + 5]) * CFrame.Angles(rad(v[o]), rad(v[o + 1]), rad(v[o + 2]))
	end

	local function angDif(d)
		return ((d + 180) % 360) - 180
	end

	function LOCO.aplicar(P, hum, root, dt, toolD, toolE)
		local nome, vh, vy = escolher(hum, root)
		if not nome then
			LOCO.nome = nil
			return
		end
		local A = LOCO.anims[nome]
		if not A then return end

		if nome ~= LOCO.nome then
			local velho = LOCO.nome and LOCO.anims[LOCO.nome] or nil
			if velho then
				for i = 1, NV do LOCO.de[i] = LOCO.saida[i] end
				LOCO.fade = 0
				if velho.grupo and velho.grupo == A.grupo then
					LOCO.tempo = LOCO.tempo / velho.duracao * A.duracao
				else
					LOCO.tempo = 0
				end
			else
				LOCO.fade = 1
				LOCO.tempo = 0
			end
			LOCO.nome = nome
		end

		avancar(A, dt, vh, vy)
		amostrar(A, LOCO.tempo, LOCO.buf)

		local buf, saida = LOCO.buf, LOCO.saida
		if LOCO.fade < 1 then
			LOCO.fade = math.min(1, LOCO.fade + dt / math.max(A.fade or 0.15, 0.01))
			local u = LOCO.fade
			u = u * u * (3 - 2 * u)
			local de = LOCO.de
			for i = 1, NV do
				local d = buf[i] - de[i]
				if ((i - 1) % 6) < 3 then d = angDif(d) end
				saida[i] = de[i] + d * u
			end
		else
			for i = 1, NV do saida[i] = buf[i] end
		end

		if P.wR == 0 and not toolD then P.wR = 1; P.R = cf6(saida, 1); P.sR = true end
		if P.wL == 0 and not toolE then P.wL = 1; P.L = cf6(saida, 7); P.sL = true end
		if P.wP == 0 then P.wP = 1; P.PR = cf6(saida, 13); P.PL = cf6(saida, 19); P.sP = true end
		if P.wB == 0 then P.wB = 1; P.B = cf6(saida, 25); P.sB = true end
		if P.wN == 0 then P.wN = 1; P.N = cf6(saida, 31); P.sN = true end
	end

	_G.__LocoAnim = {
		cfg = LOCO,
		ligar = function(b) LOCO.ativo = (b ~= false); LOCO.nome = nil; if KAME.SAVE and KAME.SAVE.salvarConfig then pcall(KAME.SAVE.salvarConfig) end end,
		estado = function() return LOCO.nome end,
	}
end

local function calcularPoseEmote(emote, tempo, usar, frame)
	local P = poseVazia()
	local dirOn = (not usar) or animConfig.direita
	local esqOn = (not usar) or animConfig.esquerda

	if emoteAnimado(emote) then
		local d0 = defaultEmotes[emote]
		local d = frame or d0
		local u = USA.atual(d0, frame) or {}
		if dirOn and u.bracoDir ~= false then
			P.wR = 1
			P.R = cfBraco(d.dir)
		end
		if esqOn and u.bracoEsq ~= false then
			P.wL = 1
			P.L = cfBraco(d.esq)
		end
		if u.cabeca then
			P.wN = 1
			P.N = cfRot(d.cabeca)
		end
		if u.torso then
			P.wB = 1
			P.B = cfPerna(d.torso)
		end
		if u.pernas then
			P.wP = 1
			P.PR = cfPerna(d.pernaDir)
			P.PL = cfPerna(d.pernaEsq)
		end
	elseif emote == "Tchau" then
		if dirOn then
			P.wR = 1
			P.R = CFrame.new(0.4, 0.3, 0.5) * CFrame.Angles(rad(4), rad(-78), rad(180) + rad(30) * sin(tempo * 12))
		end
	elseif emote == "Paz" then
		if dirOn then
			P.wR = 1
			P.R = CFrame.new(0.0, -0.6, 0.0) * CFrame.Angles(rad(43), rad(69), rad(120))
		end
	elseif emote == "Sim" then
		if dirOn then
			P.wN = 1
			P.N = CFrame.Angles(rad(22) * sin(tempo * 10), 0, 0)
		end
	elseif emote == "Maçaneta" then

		local d = defaultEmotes["Maçaneta"]
		if dirOn then
			P.wR = 1
			P.R = cfBraco(d.dir) * CFrame.Angles(0, 0, rad(20) * sin(tempo * 12))
		end
	elseif emote == "Apontar" then
		if dirOn then
			P.wR = 1
			P.R = CFrame.Angles(0, 0, rad(90))
		end
	elseif emote == "Dedo" then
		if dirOn then
			P.wR = 1
			P.R = CFrame.new(0.04, -0.97, 0) * CFrame.Angles(rad(66), rad(72), rad(107))
		end
	elseif emote == "Citação" then
		if dirOn then
			P.wR = 1
			P.R = CFrame.new(0.45, -0.24, 0.47 + CITACAO_AMP * sin(tempo * CITACAO_VEL)) * CFrame.Angles(0, rad(64), rad(80))
		end
		if esqOn then
			P.wL = 1
			P.L = CFrame.Angles(0, rad(-23), rad(-80))
		end
	elseif emote == "Sentido" then
		if dirOn then
			P.wR = 1
			P.R = CFrame.new(-0.01, -0.24, -0.6) * CFrame.Angles(rad(-23), rad(-61), rad(-42))
		end
		if esqOn then
			P.wL = 1
			P.L = CFrame.new(0.27, -0.16, -0.39) * CFrame.Angles(rad(-7), rad(61), rad(29))
		end
		P.wN = 1
		P.wB = 1
		P.wP = 1
		P.N = CFrame.Angles(rad(-19), 0, 0)
		P.B = CFrame.Angles(rad(13), 0, 0)
		P.PR = CFrame.Angles(rad(2), rad(-20), rad(11))
		P.PL = CFrame.Angles(rad(-3), rad(20), rad(-11))
	elseif emote == "Convidando" then
		if dirOn then
			P.wR = 1
			P.R = CFrame.new(0.2, -0.58, -0.29) * CFrame.Angles(rad(-30), rad(6), rad(110))
		end
	elseif emote == "Cala a Boca" then

		local d = defaultEmotes["Cala a Boca"]
		if dirOn then
			P.wR = 1
			P.R = cfBraco(d.dir)
		end
		if esqOn then
			P.wL = 1
			P.L = cfBraco(d.esq)
		end
		P.wN = 1
		P.N = CFrame.new(d.cabeca.px or 0, d.cabeca.py or 0, d.cabeca.pz or 0) * CFrame.Angles(rad(d.cabeca.x + 3 * sin(tempo * 10)), rad(d.cabeca.y), rad(d.cabeca.z))
	elseif emote == "Braços Cruzados" then

		local d = defaultEmotes["Braços Cruzados"]
		if dirOn then
			P.wR = 1
			P.R = cfBraco(d.dir)
		end
		if esqOn then
			P.wL = 1
			P.L = cfBraco(d.esq)
		end
		P.wN = 1
		P.wP = 1
		P.N = cfRot(d.cabeca)
		P.PR = cfPerna(d.pernaDir)
		P.PL = cfPerna(d.pernaEsq)
	elseif emote == "Deitado de Frente" then

		local d = defaultEmotes["Deitado de Frente"]
		if dirOn then
			P.wR = 1
			P.R = cfBraco(d.dir)
		end
		if esqOn then
			P.wL = 1
			P.L = cfBraco(d.esq)
		end
		P.wN = 1
		P.wB = 1
		P.wP = 1
		P.N = cfRot(d.cabeca)
		P.B = cfPerna(d.torso)
		P.PR = cfPerna(d.pernaDir)
		P.PL = cfPerna(d.pernaEsq)
	elseif emote == "Sentar" or emote == "Ajoelhar" or emote == "Dormir" or emote == "Dormir2" then

		local d = defaultEmotes[emote]
		if dirOn then
			P.wR = 1
			P.R = cfBraco(d.dir)
		end
		if esqOn then
			P.wL = 1
			P.L = cfBraco(d.esq)
		end
		P.wN = 1
		P.wB = 1
		P.wP = 1

		local respiro = (emote == "Sentar") and rad(1.5 * sin(tempo * 1.6)) or 0
		P.N = cfRot(d.cabeca) * CFrame.Angles(respiro, 0, 0)
		P.B = cfPerna(d.torso)
		P.PR = cfPerna(d.pernaDir)
		P.PL = cfPerna(d.pernaEsq)
	elseif emote == "Bow" then

		local d = defaultEmotes["Bow"]
		if dirOn then
			P.wR = 1
			P.R = cfBraco(d.dir)
		end
		if esqOn then
			P.wL = 1
			P.L = cfBraco(d.esq)
		end
		P.wN = 1
		P.wB = 1
		P.wP = 1
		local bob = sin(tempo * 7.2) * 26
		P.N = cfRot(d.cabeca) * CFrame.Angles(rad(-bob), rad(8 * sin(tempo * 4)), 0)
		P.B = cfPerna(d.torso) * CFrame.Angles(0, 0, rad(8 * cos(tempo * 2.5)))
		P.PR = cfPerna(d.pernaDir)
		P.PL = cfPerna(d.pernaEsq)
	elseif emote == "Relaxar" then

		local d = defaultEmotes["Relaxar"]
		local inten = 0
		if relaxTempo > RELAX.delay then
			inten = clamp((relaxTempo - RELAX.delay) / RELAX.buildup, 0, 1)
		end
		if dirOn then
			P.wR = 1
			local amp = 0.06 + RELAX.rubExtra * inten
			local vel = 9 + RELAX.rubVelExtra * inten
			local rub = amp * sin(tempo * vel)
			P.R = CFrame.new(d.dir.px, d.dir.py + rub, d.dir.pz) * CFrame.Angles(rad(d.dir.x), rad(d.dir.y), rad(d.dir.z))
		end
		if esqOn then
			P.wL = 1
			P.L = cfBraco(d.esq)
		end
		P.wN = 1
		P.wB = 1
		P.wP = 1

		local tr = RELAX.tremor * inten
		local shakeX = tr * sin(tempo * 22)
		local shakeZ = tr * cos(tempo * 18)
		P.N = cfRot(d.cabeca) * CFrame.Angles(shakeX * 1.4, 0, shakeZ)
		P.B = cfPerna(d.torso) * CFrame.Angles(shakeX * 0.6, 0, shakeZ * 0.8)
		P.PR = cfPerna(d.pernaDir)
		P.PL = cfPerna(d.pernaEsq)
	elseif emote == "Pirulito" then
		local d = defaultEmotes["Pirulito"]
		if dirOn then
			P.wR = 1
			P.R = cfBraco(d.dir)
		end
		if esqOn then
			P.wL = 1
			P.L = cfBraco(d.esq)
		end
		P.wN = 1

		P.N = cfRot(d.cabeca) * CFrame.Angles(rad(3 * sin(tempo * 7)), rad(2 * cos(tempo * 5)), 0)
	elseif emote == "Gatinho" then
		local d = defaultEmotes["Gatinho"]

		local SWAY_YAW, SWAY_ROLL = 0, 0
		local D = CFrame.Angles(0, rad(SWAY_YAW * sin(tempo * 4.2)), rad(SWAY_ROLL * cos(tempo * 3)))
		if dirOn then
			P.wR = 1
			P.R = fixaNoMundo(C0_R6.rs, cfBraco(d.dir), D)
		end
		if esqOn then
			P.wL = 1
			P.L = fixaNoMundo(C0_R6.ls, cfBraco(d.esq), D)
		end
		P.wN = 1
		P.wB = 1
		P.wP = 1
		P.N = cfRot(d.cabeca)
		P.B = cfPerna(d.torso) * D
		P.PR = fixaNoMundo(C0_R6.rh, cfPerna(d.pernaDir), D)
		P.PL = fixaNoMundo(C0_R6.lh, cfPerna(d.pernaEsq), D)
	elseif emote == "Treino" then

		local d = defaultEmotes["Treino"]
		local t = tempo * 8.2
		local s = sin(t)
		local c = cos(t)
		local thrust = 0.48 * s
		local bob = 0.07 * c
		local pitch = rad(8 * s)
		local roll = rad(2.5 * c)
		local D = CFrame.new(0, bob, thrust) * CFrame.Angles(pitch, 0, roll)

		local spring = sin(t - 0.35)
		local springC = cos(t - 0.35)
		local legCompress = 0.055 * spring
		local legBend = rad(6 * spring)
		local legPush = 0.04 * spring
		local legRoll = rad(1.8 * springC)

		if dirOn then
			P.wR = 1
			P.R = fixaNoMundo(C0_R6.rs, cfBraco(d.dir), D)
		end
		if esqOn then
			P.wL = 1
			P.L = fixaNoMundo(C0_R6.ls, cfBraco(d.esq), D)
		end
		P.wN = 1
		P.wB = 1
		P.wP = 1

		P.N = cfRot(d.cabeca) * CFrame.Angles(rad(7 * s), rad(3 * c), 0)
		P.B = cfPerna(d.torso) * D

		local legExtraR = CFrame.new(0.02 * spring, legCompress, legPush) * CFrame.Angles(legBend, 0, legRoll)
		local legExtraL = CFrame.new(-0.02 * spring, legCompress, legPush) * CFrame.Angles(legBend, 0, -legRoll)
		P.PR = fixaNoMundo(C0_R6.rh, cfPerna(d.pernaDir) * legExtraR, D)
		P.PL = fixaNoMundo(C0_R6.lh, cfPerna(d.pernaEsq) * legExtraL, D)
	end
	return P
end

local function ligarCorpoDev(P, cabeca, torso, pernas)
	local cp = customPose
	if cabeca then P.wN = 1; P.N = cfRot(cp.cabeca) end
	if torso then P.wB = 1; P.B = cfPerna(cp.torso) end
	if pernas then
		P.wP = 1
		P.PR = cfPerna(cp.pernaDir)
		P.PL = cfPerna(cp.pernaEsq)
	end
end

local function calcularPoseCustomAnimada(emote, tempo)
	local P = calcularPoseCustom()
	if not emote then return P end
	local cp = customPose
	local dirOn, esqOn = animConfig.direita, animConfig.esquerda

	if emote == "Tchau" then
		if dirOn then
			P.R = cfBraco(cp.direita.braco) * CFrame.Angles(0, 0, rad(30) * sin(tempo * 12))
		end
	elseif emote == "Maçaneta" then
		if dirOn then
			P.R = cfBraco(cp.direita.braco) * CFrame.Angles(0, 0, rad(20) * sin(tempo * 12))
		end
	elseif emote == "Citação" then
		if dirOn then
			P.R = CFrame.new(0, 0, CITACAO_AMP * sin(tempo * CITACAO_VEL)) * cfBraco(cp.direita.braco)
		end
	elseif emote == "Sim" then
		ligarCorpoDev(P, true, false, false)
		P.N = cfRot(cp.cabeca) * CFrame.Angles(rad(22) * sin(tempo * 10), 0, 0)
	elseif emote == "Cala a Boca" then
		ligarCorpoDev(P, true, false, false)
		P.N = cfRot(cp.cabeca) * CFrame.Angles(rad(3 * sin(tempo * 10)), 0, 0)
	elseif emote == "Sentar" then
		ligarCorpoDev(P, true, true, true)
		P.N = cfRot(cp.cabeca) * CFrame.Angles(rad(1.5 * sin(tempo * 1.6)), 0, 0)
	elseif emote == "Bow" then
		ligarCorpoDev(P, true, true, true)
		local bob = sin(tempo * 7.2) * 26
		P.N = cfRot(cp.cabeca) * CFrame.Angles(rad(-bob), rad(8 * sin(tempo * 4)), 0)
		P.B = cfPerna(cp.torso) * CFrame.Angles(0, 0, rad(8 * cos(tempo * 2.5)))
	elseif emote == "Relaxar" then
		local inten = 0
		if relaxTempo > RELAX.delay then
			inten = clamp((relaxTempo - RELAX.delay) / RELAX.buildup, 0, 1)
		end
		ligarCorpoDev(P, true, true, true)
		if dirOn then
			local amp = 0.06 + RELAX.rubExtra * inten
			local vel = 9 + RELAX.rubVelExtra * inten
			P.R = CFrame.new(0, amp * sin(tempo * vel), 0) * cfBraco(cp.direita.braco)
		end
		local tr = RELAX.tremor * inten
		local shakeX, shakeZ = tr * sin(tempo * 22), tr * cos(tempo * 18)
		P.N = cfRot(cp.cabeca) * CFrame.Angles(shakeX * 1.4, 0, shakeZ)
		P.B = cfPerna(cp.torso) * CFrame.Angles(shakeX * 0.6, 0, shakeZ * 0.8)
	elseif emote == "Pirulito" then
		ligarCorpoDev(P, true, false, false)
		P.N = cfRot(cp.cabeca) * CFrame.Angles(rad(3 * sin(tempo * 7)), rad(2 * cos(tempo * 5)), 0)
	elseif emote == "Gatinho" then

		local D = CFrame.Angles(0, 0, 0)
		ligarCorpoDev(P, true, true, true)
		if dirOn then P.R = fixaNoMundo(C0_R6.rs, cfBraco(cp.direita.braco), D) end
		if esqOn then P.L = fixaNoMundo(C0_R6.ls, cfBraco(cp.esquerda.braco), D) end
		P.B = cfPerna(cp.torso) * D
		P.PR = fixaNoMundo(C0_R6.rh, cfPerna(cp.pernaDir), D)
		P.PL = fixaNoMundo(C0_R6.lh, cfPerna(cp.pernaEsq), D)
	elseif emote == "Treino" then

		local t = tempo * 8.2
		local s = sin(t)
		local c = cos(t)
		local thrust = 0.48 * s
		local bob = 0.07 * c
		local pitch = rad(8 * s)
		local roll = rad(2.5 * c)
		local D = CFrame.new(0, bob, thrust) * CFrame.Angles(pitch, 0, roll)

		local spring = sin(t - 0.35)
		local springC = cos(t - 0.35)
		local legCompress = 0.055 * spring
		local legBend = rad(6 * spring)
		local legPush = 0.04 * spring
		local legRoll = rad(1.8 * springC)

		ligarCorpoDev(P, true, true, true)
		if dirOn then P.R = fixaNoMundo(C0_R6.rs, cfBraco(cp.direita.braco), D) end
		if esqOn then P.L = fixaNoMundo(C0_R6.ls, cfBraco(cp.esquerda.braco), D) end
		P.N = cfRot(cp.cabeca) * CFrame.Angles(rad(7 * s), rad(3 * c), 0)
		P.B = cfPerna(cp.torso) * D

		local legExtraR = CFrame.new(0.02 * spring, legCompress, legPush) * CFrame.Angles(legBend, 0, legRoll)
		local legExtraL = CFrame.new(-0.02 * spring, legCompress, legPush) * CFrame.Angles(legBend, 0, -legRoll)
		P.PR = fixaNoMundo(C0_R6.rh, cfPerna(cp.pernaDir) * legExtraR, D)
		P.PL = fixaNoMundo(C0_R6.lh, cfPerna(cp.pernaEsq) * legExtraL, D)
	end
	return P
end

local function dedoAnimadoDev(emote, id, ehDireito, b, p, tempo)
	if emote == "Tchau" then
		return b + math.random(-5, 5), p
	elseif emote == "Cala a Boca" then
		if not ehDireito then

			local k = 0.5 + 0.5 * sin(tempo * 10) - 0.5
			if id == 1 then return b + 25 * k, p + 25 * k end
			return b + 55 * k, p + 45 * k
		end
	elseif emote == "Convidando" then
		if ehDireito and id == 2 then
			local c = 40 * sin(tempo * 8)
			return b + c, p + c
		end
	elseif emote == "Pirulito" then
		if ehDireito and id == 2 then
			local k = 0.5 + 0.5 * sin(tempo * 7)
			return b + 6 * k, p + 4 * k
		end
	elseif emote == "Relaxar" then
		if ehDireito and (id == 2 or id == 3) then
			local inten = 0
			if relaxTempo > RELAX.delay then
				inten = clamp((relaxTempo - RELAX.delay) / RELAX.buildup, 0, 1)
			end
			local k = 0.5 + 0.5 * sin(tempo * (9 + RELAX.rubVelExtra * inten))
			return b + (12 + 10 * inten) * k, p + (10 + 8 * inten) * k
		end
	end
	return b, p
end

local ZERO3 = { x = 0, y = 0, z = 0 }
local function copia3(t)
	t = t or ZERO3
	return { x = t.x, y = t.y, z = t.z }
end
local function naoZero(t)
	return t.x ~= 0 or t.y ~= 0 or t.z ~= 0 or (t.px or 0) ~= 0 or (t.py or 0) ~= 0 or (t.pz or 0) ~= 0
end

local function copiaPerna(t)
	t = t or ZERO3
	return { x = t.x, y = t.y, z = t.z, px = t.px or 0, py = t.py or 0, pz = t.pz or 0 }
end

local function copiaProfunda(v)
	if type(v) ~= "table" then return v end
	local c = {}
	for k, x in pairs(v) do c[k] = copiaProfunda(x) end
	return c
end

local historicoPose = {}
local HISTORICO_MAX = 20

local function salvarSnapshotPose()
	if not currentEmote then return end
	table.insert(historicoPose, {
		emote = currentEmote,
		pose = copiaProfunda(customPose),
		anim = copiaProfunda(animConfig),
	})
	if #historicoPose > HISTORICO_MAX then table.remove(historicoPose, 1) end
end

local function restaurarSnapshotPose()
	local snap = table.remove(historicoPose)
	if not snap then return nil end
	currentEmote = snap.emote
	freezeEmote = true

	for _, lado in ipairs({ "direita", "esquerda" }) do
		for k, v in pairs(snap.pose[lado]) do customPose[lado][k] = v end
	end
	for _, parte in ipairs({ "cabeca", "torso", "pernaDir", "pernaEsq", "itens" }) do
		customPose[parte] = snap.pose[parte] or customPose[parte]
	end
	for k, v in pairs(snap.anim) do animConfig[k] = v end
	return snap.emote
end

local function carregarEmote(nome)
	local d = defaultEmotes[nome]
	if not d then return false end
	salvarSnapshotPose()
	currentEmote = nome
	freezeEmote = true

	local D, E = customPose.direita, customPose.esquerda
	D.braco = { x = d.dir.x, y = d.dir.y, z = d.dir.z, px = d.dir.px, py = d.dir.py, pz = d.dir.pz }
	D.palma = copia3(d.palmaDir)
	D.afastamento = d.afastDir
	E.braco = { x = d.esq.x, y = d.esq.y, z = d.esq.z, px = d.esq.px, py = d.esq.py, pz = d.esq.pz }
	E.palma = copia3(d.palmaEsq)
	E.afastamento = d.afastEsq
	for j = 1, 5 do
		D.dedos[j] = copiaDedo(d.dedosDir[j])
		E.dedos[j] = copiaDedo(d.dedosEsq[j])
	end

	customPose.cabeca = copiaPerna(d.cabeca)
	customPose.torso = copiaPerna(d.torso)
	customPose.pernaDir = copiaPerna(d.pernaDir)
	customPose.pernaEsq = copiaPerna(d.pernaEsq)
	customPose.itens = ItensEmote.copiar(d.itens)
	customPose.itensVis = ItensEmote.visNorm(d.itensVisAtual)

	animConfig.direita = not (d.animado and d.usa and d.usa.bracoDir == false)
	animConfig.esquerda = not (d.animado and d.usa and d.usa.bracoEsq == false)
	animConfig.cabeca = naoZero(customPose.cabeca)
	animConfig.torso = naoZero(customPose.torso)
	animConfig.pernas = naoZero(customPose.pernaDir) or naoZero(customPose.pernaEsq)
	return true
end

local function resetarParte(parte)
	local d = currentEmote and defaultEmotes[currentEmote]
	if not d then return false end
	salvarSnapshotPose()

	local D, E = customPose.direita, customPose.esquerda
	if parte == "bracos" then
		D.braco = { x = d.dir.x, y = d.dir.y, z = d.dir.z, px = d.dir.px or 0, py = d.dir.py or 0, pz = d.dir.pz or 0 }
		E.braco = { x = d.esq.x, y = d.esq.y, z = d.esq.z, px = d.esq.px or 0, py = d.esq.py or 0, pz = d.esq.pz or 0 }
	elseif parte == "maos" then
		D.palma = copia3(d.palmaDir)
		E.palma = copia3(d.palmaEsq)
		D.afastamento = d.afastDir or 0
		E.afastamento = d.afastEsq or 0
		for j = 1, 5 do
			D.dedos[j] = copiaDedo(d.dedosDir[j])
			E.dedos[j] = copiaDedo(d.dedosEsq[j])
		end
	elseif parte == "torso" then
		customPose.torso = copiaPerna(d.torso)
	elseif parte == "cabeca" then
		customPose.cabeca = copiaPerna(d.cabeca)
	elseif parte == "pernas" then
		customPose.pernaDir = copiaPerna(d.pernaDir)
		customPose.pernaEsq = copiaPerna(d.pernaEsq)
	elseif parte == "itens" then
		customPose.itens = ItensEmote.copiar(d.itens)
	else
		return false
	end
	return true
end

local T = {
	bg = Color3.fromRGB(15, 17, 24),
	surface = Color3.fromRGB(22, 25, 35),
	surface2 = Color3.fromRGB(30, 34, 47),
	surface3 = Color3.fromRGB(42, 47, 64),
	stroke = Color3.fromRGB(52, 58, 80),
	text = Color3.fromRGB(236, 239, 247),
	sub = Color3.fromRGB(152, 160, 184),
	dim = Color3.fromRGB(104, 112, 136),
	accent = Color3.fromRGB(124, 108, 255),
	accentSoft = Color3.fromRGB(46, 41, 98),
	ok = Color3.fromRGB(62, 200, 128),
	danger = Color3.fromRGB(236, 86, 92),
	warn = Color3.fromRGB(246, 182, 70),
	ax = { Color3.fromRGB(240, 98, 98), Color3.fromRGB(80, 200, 130), Color3.fromRGB(88, 140, 250) },
}

local F = Enum.Font
local LEFT, CENTER, RIGHT = Enum.TextXAlignment.Left, Enum.TextXAlignment.Center, Enum.TextXAlignment.Right

local function new(class, props, kids)
	local o = Instance.new(class)
	local parent
	for k, v in pairs(props or {}) do
		if k == "Parent" then parent = v else o[k] = v end
	end
	for _, c in ipairs(kids or {}) do c.Parent = o end
	if parent then o.Parent = parent end
	return o
end

local function merge(base, props)
	for k, v in pairs(props or {}) do base[k] = v end
	return base
end

local function frame(props, kids)
	return new("Frame", merge({ BorderSizePixel = 0, BackgroundColor3 = T.surface }, props), kids)
end

local function txt(props, kids)
	return new("TextLabel", merge({
		BackgroundTransparency = 1, BorderSizePixel = 0, Font = F.Gotham, TextColor3 = T.text,
		TextSize = 12, TextXAlignment = LEFT, Text = "",
	}, props), kids)
end

local function btn(props, kids)
	return new("TextButton", merge({
		AutoButtonColor = false, BorderSizePixel = 0, Text = "", BackgroundColor3 = T.surface2,
		Font = F.GothamMedium, TextColor3 = T.text, TextSize = 12,
	}, props), kids)
end

local function round(r)
	return new("UICorner", { CornerRadius = UDim.new(0, r) })
end

local function outline(color, th, tr)
	return new("UIStroke", {
		Color = color or T.stroke, Thickness = th or 1, Transparency = tr or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
end

local function padding(l, t, r, b)
	t = t or l; r = r or l; b = b or t
	return new("UIPadding", {
		PaddingLeft = UDim.new(0, l), PaddingTop = UDim.new(0, t),
		PaddingRight = UDim.new(0, r), PaddingBottom = UDim.new(0, b),
	})
end

local function lista(gap, dir, align)
	return new("UIListLayout", {
		Padding = UDim.new(0, gap or 0), SortOrder = Enum.SortOrder.LayoutOrder,
		FillDirection = dir or Enum.FillDirection.Vertical,
		HorizontalAlignment = align or Enum.HorizontalAlignment.Left,
	})
end

local function tw(o, t, props, style, dir)
	local tween = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	tween:Play()
	return tween
end

local function hoverFX(b, normal, over)
	b.MouseEnter:Connect(function() tw(b, 0.12, { BackgroundColor3 = over }) end)
	b.MouseLeave:Connect(function() tw(b, 0.12, { BackgroundColor3 = normal }) end)
end

local function makeDraggable(root, handle, aoSoltar)
	local dragging, dragStart, startPos = false, nil, nil
	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = root.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
					if aoSoltar then aoSoltar() end
				end
			end)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local d = input.Position - dragStart
			root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
end

local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local oldGui = PlayerGui:FindFirstChild("DynamicHandsGUI")
if oldGui then oldGui:Destroy() end

local MainGui = new("ScreenGui", {
	Name = "DynamicHandsGUI", ResetOnSpawn = false, IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 10, Parent = PlayerGui,
})

local function ajustarEscala(uiScale, w, h)
	local function aplicar()
		local vp = MainGui.AbsoluteSize
		if vp.X <= 0 or vp.Y <= 0 then return end
		uiScale.Scale = math.min(1, (vp.X - 24) / w, (vp.Y - 24) / h)
	end
	MainGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(aplicar)
	aplicar()
end

KAME.SAVE = (function()
	local S = { dados = {}, restaurando = false, disponivel = false }

	function S.ler(nome) return nil end
	function S.salvar(nome, provedor) end

	S.dados.favoritos = nil
	S.dados.config = nil
	S.dados.posicoes = {}

	function S.salvarConfig()
		if S.provedorConfig then S.salvar("config", S.provedorConfig) end
	end

	function S.salvarPosicao(chave, obj)
		local p = obj.Position
		S.dados.posicoes[chave] = { p.X.Scale, p.X.Offset, p.Y.Scale, p.Y.Offset }
		S.salvar("posicoes", function() return S.dados.posicoes end)
	end

	function S.aplicarPosicao(chave, obj, modo)
		local p = S.dados.posicoes[chave]
		if type(p) ~= "table" then return end
		local xs, xo, ys, yo = p[1], p[2], p[3], p[4]
		if type(xs) ~= "number" or type(xo) ~= "number" or type(ys) ~= "number" or type(yo) ~= "number" then return end
		local vp = MainGui.AbsoluteSize
		if vp.X > 0 and vp.Y > 0 then
			local px, py = xs * vp.X + xo, ys * vp.Y + yo
			if px ~= px or py ~= py then return end
			if modo == "botao" then
				px, py = clamp(px, 40, vp.X), clamp(py, 0, vp.Y - 40)
				obj.Position = UDim2.new(px / vp.X, 0, py / vp.Y, 0)
			else
				px, py = clamp(px, 0, vp.X - 80), clamp(py, 0, vp.Y - 60)
				obj.Position = UDim2.fromOffset(px, py)
			end
		else
			obj.Position = UDim2.new(xs, xo, ys, yo)
		end
	end

	return S
end)()

local function janelaControles(cfg)
	local win, head, scale = cfg.win, cfg.head, cfg.scale
	local fullW, fullH, headH = cfg.w, cfg.h, cfg.headH or 34
	local sz = cfg.size or 26
	local minimizado, fechada, animando = false, false, false
	local curH = fullH
	local guardados = {}
	local clipOriginal = win.ClipsDescendants

	local btnMin = btn({ Text = "", TextSize = 16, TextColor3 = T.sub, Size = UDim2.fromOffset(sz, sz), Position = cfg.posMin, Parent = head }, { round(cfg.radius or 8) })
	hoverFX(btnMin, T.surface2, T.surface3)
	T.Icones.centro(btnMin, "_min", 14, 2)
	local btnX = cfg.btnX
	if not btnX then
		btnX = btn({ Text = "", TextSize = 13, TextColor3 = T.danger, Size = UDim2.fromOffset(sz, sz), Position = cfg.posX, Parent = head }, { round(cfg.radius or 8) })
		hoverFX(btnX, T.surface2, T.danger)
		T.Icones.centro(btnX, "_fechar_r", 14, 2)
	end

	local chip
	if not cfg.semChip then
		chip = btn({
			Text = "", TextSize = 18, TextColor3 = T.accent, Size = UDim2.fromOffset(34, 34),
			BackgroundColor3 = T.surface, Visible = false, ZIndex = 40, Parent = MainGui,
		}, { round(10), outline(T.stroke, 1, 0.1) })
		hoverFX(chip, T.surface, T.surface3)
		T.Icones.centro(chip, "_restaurar", 18, 41)
	end
	local function atualizarChip()
		if chip then chip.Visible = fechada and ((not cfg.ativo) or cfg.ativo()) end
	end
	if cfg.expor then cfg.expor.atualizarChip = atualizarChip end

	local function minimizar(min)
		if animando or fechada then return end
		animando = true
		minimizado = min
		T.Icones.centro(btnMin, min and "_restaurar" or "_min", 14, 2)
		if cfg.onMin then cfg.onMin(min) end

		local novaH = min and headH or fullH
		local novaPos = cfg.fixaBase and win.Position or (win.Position + UDim2.fromOffset(0, win.AnchorPoint.Y * (novaH - curH) * scale.Scale))
		curH = novaH
		win.ClipsDescendants = true
		if not min then
			for o, vis in pairs(guardados) do
				if o.Parent then o.Visible = vis end
			end
			guardados = {}
		end
		local t = tw(win, 0.22, { Size = UDim2.fromOffset(fullW, novaH), Position = novaPos }, Enum.EasingStyle.Quint)
		t.Completed:Once(function()
			if min then
				for _, o in ipairs(win:GetChildren()) do
					if o:IsA("GuiObject") and o ~= head then
						guardados[o] = o.Visible
						o.Visible = false
					end
				end
			else
				win.ClipsDescendants = clipOriginal
			end
			animando = false
		end)
	end

	local function fechar()
		if animando or fechada then return end
		fechada = true
		animando = true
		local base = scale.Scale
		if chip then
			local ap = win.AbsolutePosition
			chip.Position = UDim2.fromOffset(ap.X, ap.Y)
		end
		local t = tw(scale, 0.16, { Scale = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
		t.Completed:Once(function()
			win.Visible = false
			scale.Scale = base
			animando = false
			if cfg.onHide then cfg.onHide() end
			atualizarChip()
		end)
	end

	local function abrir()
		if animando or not fechada then return end
		fechada = false
		if chip then chip.Visible = false end
		local base = scale.Scale
		scale.Scale = 0
		win.Visible = true
		tw(scale, 0.22, { Scale = base }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		if cfg.onShow then cfg.onShow() end
	end

	btnMin.MouseButton1Click:Connect(function() minimizar(not minimizado) end)

	if cfg.iniciarMin then
		minimizado = true
		T.Icones.centro(btnMin, "_restaurar", 14, 2)
		curH = headH
		win.ClipsDescendants = true
		win.Size = UDim2.fromOffset(fullW, headH)
		if not cfg.fixaBase then
			win.Position = win.Position + UDim2.fromOffset(0, win.AnchorPoint.Y * (headH - fullH) * scale.Scale)
		end
		for _, o in ipairs(win:GetChildren()) do
			if o:IsA("GuiObject") and o ~= head then
				guardados[o] = o.Visible
				o.Visible = false
			end
		end
		if cfg.onMin then cfg.onMin(true) end
	end
	if not cfg.btnX then btnX.MouseButton1Click:Connect(fechar) end
	if chip then chip.MouseButton1Click:Connect(abrir) end

	win:GetPropertyChangedSignal("Visible"):Connect(function()
		if win.Visible and fechada and not animando then fechada = false end
		atualizarChip()
	end)
	if cfg.ativo and cfg.pai then
		cfg.pai:GetPropertyChangedSignal("Visible"):Connect(atualizarChip)
	end
end

local J_R6 = {
	root = { CFrame.new(0, 0, 0, -1, 0, 0, 0, 0, 1, 0, 1, 0), CFrame.new(0, 0, 0, -1, 0, 0, 0, 0, 1, 0, 1, 0) },
	neck = { CFrame.new(0, 1, 0, -1, 0, 0, 0, 0, 1, 0, 1, 0), CFrame.new(0, -0.5, 0, -1, 0, 0, 0, 0, 1, 0, 1, 0) },
	rs = { CFrame.new(1, 0.5, 0, 0, 0, 1, 0, 1, 0, -1, 0, 0), CFrame.new(-0.5, 0.5, 0, 0, 0, 1, 0, 1, 0, -1, 0, 0) },
	ls = { CFrame.new(-1, 0.5, 0, 0, 0, -1, 0, 1, 0, 1, 0, 0), CFrame.new(0.5, 0.5, 0, 0, 0, -1, 0, 1, 0, 1, 0, 0) },
	rh = { CFrame.new(1, -1, 0, 0, 0, 1, 0, 1, 0, -1, 0, 0), CFrame.new(0.5, 1, 0, 0, 0, 1, 0, 1, 0, -1, 0, 0) },
	lh = { CFrame.new(-1, -1, 0, 0, 0, -1, 0, 1, 0, 1, 0, 0), CFrame.new(-0.5, 1, 0, 0, 0, -1, 0, 1, 0, 1, 0, 0) },
}

local function aplicarJ(j, p0, p1, transform)
	p1.CFrame = p0.CFrame * j[1] * transform * j[2]:Inverse()
end

local CORPO_R6 = { Head = true, Torso = true, ["Right Arm"] = true, ["Left Arm"] = true, ["Right Leg"] = true, ["Left Leg"] = true }

local function criarPreview(viewport)
	local self = {}
	local cam = Instance.new("Camera")
	cam.FieldOfView = 38
	cam.Parent = viewport
	viewport.CurrentCamera = cam
	viewport.Ambient = Color3.fromRGB(150, 150, 168)
	viewport.LightColor = Color3.fromRGB(255, 252, 246)
	viewport.LightDirection = Vector3.new(-0.35, -0.55, 0.9)

	local rig, rigChar = nil, nil
	local emote, custom, active = nil, false, false
	local animar = true
	local theta, dist = 0.35, 9.5
	local lastTry = 0
	local CENTRO = Vector3.new(0, -0.4, 0)
	local itensPrev = ItensEmote.novoPreview()

	local function destruir()
		itensPrev.limpar()
		if rig then rig.model:Destroy() end
		rig, rigChar = nil, nil
	end

	local function limparJoints(raiz)
		for _, d in ipairs(raiz:GetDescendants()) do
			if d:IsA("JointInstance") or d:IsA("WeldConstraint") or d:IsA("BaseScript") or d:IsA("Sound")
				or d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") or d:IsA("Fire") or d:IsA("Smoke")
				or d:IsA("Sparkles") or d:IsA("PointLight") or d:IsA("SpotLight") or d:IsA("SurfaceLight") then
				d:Destroy()
			end
		end
	end

	local function prepararPeca(p)
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Massless = true
		p.LocalTransparencyModifier = 0
	end

	local function clonar(inst)
		local wasArch = inst.Archivable
		inst.Archivable = true
		local ok, c = pcall(function() return inst:Clone() end)
		inst.Archivable = wasArch
		if ok then return c end
		return nil
	end

	local function construir()
		destruir()
		local char = LocalPlayer.Character
		if not char then return end

		local model = Instance.new("Model")
		model.Name = "PreviewRig"
		local pt = {}

		for nome in pairs(CORPO_R6) do
			local src = char:FindFirstChild(nome)
			if not (src and src:IsA("BasePart")) then model:Destroy() return end
			local c = clonar(src)
			if not c then model:Destroy() return end
			limparJoints(c)
			prepararPeca(c)
			c.Transparency = 0
			c.CFrame = CFrame.new()
			c.Parent = model
			pt[nome] = c
		end

		for _, ch in ipairs(char:GetChildren()) do
			if ch:IsA("Shirt") or ch:IsA("Pants") or ch:IsA("ShirtGraphic") or ch:IsA("BodyColors") or ch:IsA("CharacterMesh") then
				local c = clonar(ch)
				if c then c.Parent = model end
			end
		end

		local accs = {}
		for _, a in ipairs(char:GetChildren()) do
			if a:IsA("Accessory") then
				local ac = clonar(a)
				local handle = ac and ac:FindFirstChild("Handle")
				if handle and handle:IsA("BasePart") then
					limparJoints(ac)
					for _, d in ipairs(ac:GetDescendants()) do
						if d:IsA("BasePart") then prepararPeca(d) end
					end
					prepararPeca(handle)
					local achou = nil
					for _, att in ipairs(handle:GetChildren()) do
						if att:IsA("Attachment") then
							for _, parte in pairs(pt) do
								local b = parte:FindFirstChild(att.Name)
								if b and b:IsA("Attachment") then
									achou = { handle = handle, body = parte, ba = b.CFrame, ha = att.CFrame }
									break
								end
							end
						end
						if achou then break end
					end
					if achou then
						table.insert(accs, achou)
						ac.Parent = model
					else
						ac:Destroy()
					end
				elseif ac then
					ac:Destroy()
				end
			end
		end

		local hum = Instance.new("Humanoid")
		hum.RigType = Enum.HumanoidRigType.R6
		hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
		hum.Parent = model

		local function mk(size, brace, isPalma)
			local p = pecaDoMembro(brace, size, isPalma)
			prepararPeca(p)
			p.Parent = model
			return p
		end

		local function criarMao(brace, ehDireito)
			local h = { arm = brace, ehDireito = ehDireito, palma = mk(PALMA_SIZE, brace, true), dedos = {} }
			for id = 1, 5 do
				h.dedos[id] = {
					base = mk(CONFIG_DEDOS[id].tampBase, brace, false),
					ponta = mk(CONFIG_DEDOS[id].tampPonta, brace, false),
					ab = 0, ap = 0,
				}
				if JUNTA_ATIVA then
					local j = juntaDoMembro(brace)
					for _, cunha in ipairs(j) do
						prepararPeca(cunha)
						cunha.Parent = model
					end
					h.dedos[id].junta = j
				end
			end
			return h
		end

		rig = {
			model = model, pt = pt, accs = accs,
			hands = { criarMao(pt["Right Arm"], true), criarMao(pt["Left Arm"], false) },
			cur = { R = CFrame.new(), L = CFrame.new(), N = CFrame.new(), B = CFrame.new(), PR = CFrame.new(), PL = CFrame.new() },
		}
		rigChar = char
		model.Parent = viewport

		limparJoints(model)
		task.defer(function() if model.Parent then limparJoints(model) end end)
		print(("[Preview] boneco montado: %d acessórios"):format(#accs))
	end

	local function alvo(cf, w)
		return CFrame.new():Lerp(cf, clamp(w, 0, 1))
	end

	local function atualizar()
		local t = tick()
		local P
		if custom then
			if animar and currentEmote then
				P = calcularPoseCustomAnimada(currentEmote, t)
			else
				P = calcularPoseCustom()
			end
		else
			P = calcularPoseEmote(emote, t, false)
		end

		local c = rig.cur
		c.R = c.R:Lerp(alvo(P.R, P.wR), 0.25)
		c.L = c.L:Lerp(alvo(P.L, P.wL), 0.25)
		c.N = c.N:Lerp(alvo(P.N, P.wN), 0.25)
		c.B = c.B:Lerp(alvo(P.B, P.wB), 0.25)
		c.PR = c.PR:Lerp(alvo(P.PR, P.wP), 0.25)
		c.PL = c.PL:Lerp(alvo(P.PL, P.wP), 0.25)

		local pt = rig.pt
		pt.Torso.CFrame = J_R6.root[1] * c.B * J_R6.root[2]:Inverse()
		aplicarJ(J_R6.rs, pt.Torso, pt["Right Arm"], c.R)
		aplicarJ(J_R6.ls, pt.Torso, pt["Left Arm"], c.L)
		aplicarJ(J_R6.neck, pt.Torso, pt.Head, c.N)
		aplicarJ(J_R6.rh, pt.Torso, pt["Right Leg"], c.PR)
		aplicarJ(J_R6.lh, pt.Torso, pt["Left Leg"], c.PL)

		for _, a in ipairs(rig.accs) do
			a.handle.CFrame = a.body.CFrame * a.ba * a.ha:Inverse()
		end

		local listaItens = ItensEmote.listaPreview(custom, emote)
		itensPrev.sincronizar(rig.model, listaItens)
		itensPrev.atualizar(listaItens, ItensEmote.visPreview(custom, emote))

		for _, h in ipairs(rig.hands) do
			if h then
				local pm = h.ehDireito and customPose.direita or customPose.esquerda
				local ativo
				if h.ehDireito then ativo = animConfig.direita else ativo = animConfig.esquerda end
				local palmaCF = h.arm.CFrame * CFrame.new(0, -1.0, 0)
				local modoCustom = custom and ativo
				if modoCustom then
					palmaCF = palmaCF * CFrame.Angles(rad(pm.palma.x), rad(pm.palma.y), rad(pm.palma.z))
				end
				h.palma.CFrame = palmaCF

				for id = 1, 5 do
					local d = h.dedos[id]
					local alvoB, alvoP = 0, 0
					local afast = 0
					local ext = nil
					if modoCustom then
						alvoB, alvoP = pm.dedos[id][1], pm.dedos[id][2]
						if animar and currentEmote then
							alvoB, alvoP = dedoAnimadoDev(currentEmote, id, h.ehDireito, alvoB, alvoP, t)
						end
						afast = afastGraus(id, h.ehDireito, pm.afastamento)
						ext = pm.dedos[id]
					elseif (not custom) and emote and not bracoLivre(emote, h.ehDireito) then
						local b, p = alvoDedosEmote(emote, id, h.ehDireito)
						alvoB, alvoP = b or 0, p or 0
						ext = extraDedoEmote(emote, id, h.ehDireito)
					else
						local curva = (id == 1) and 3 or (id * 3)
						alvoB = curva + sin(t * 2 - id * 0.3) * 3
						alvoP = curva * 0.8 + cos(t * 2 - id * 0.3) * 2
					end
					d.ab = d.ab + (alvoB - d.ab) * SMOOTH_FACTOR
					d.ap = d.ap + (alvoP - d.ap) * SMOOTH_FACTOR
					local baseCF, pontaCF, pivotCF = calcFingerCFrames(id, h.ehDireito, d.ab, d.ap, afast, ext)
					d.base.CFrame = palmaCF * baseCF
					d.ponta.CFrame = palmaCF * pontaCF
					if d.junta then
						local cf1, s1, cf2, s2 = calcJuntaCFrames(id, h.ehDireito, d.ap, palmaCF * pivotCF)
						d.junta[1].Size, d.junta[1].CFrame = s1, cf1
						d.junta[2].Size, d.junta[2].CFrame = s2, cf2
					end
				end
			end
		end
	end

	RunService.RenderStepped:Connect(function()
		if not active or not viewport.Visible or viewport.AbsoluteSize.X <= 0 then return end

		if (not rig) or rigChar ~= LocalPlayer.Character or not rigChar.Parent then
			if tick() - lastTry < 0.5 then return end
			lastTry = tick()
			construir()
			if not rig then return end
		end

		local pos = CENTRO + Vector3.new(sin(theta), 0.12, -cos(theta)).Unit * dist
		cam.CFrame = CFrame.lookAt(pos, CENTRO)
		atualizar()
	end)

	local arrastando = false
	local pinchBase = nil
	viewport.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			arrastando = true
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			arrastando = false
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if arrastando and not pinchBase and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			theta = theta - input.Delta.X * 0.012
		end
	end)
	viewport.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseWheel then
			dist = clamp(dist - input.Position.Z * 0.8, 5, 16)
		end
	end)
	UserInputService.TouchPinch:Connect(function(pos, escala, _, estado)
		if estado == Enum.UserInputState.Begin then
			pinchBase = nil
			local p = pos[1]
			if p and pos[2] then p = (pos[1] + pos[2]) / 2 end
			if p and active and viewport.Visible then
				local a, sz = viewport.AbsolutePosition, viewport.AbsoluteSize
				if p.X >= a.X - 20 and p.X <= a.X + sz.X + 20 and p.Y >= a.Y - 60 and p.Y <= a.Y + sz.Y + 60 then
					pinchBase = dist
				end
			end
		elseif estado == Enum.UserInputState.Change then
			if pinchBase then dist = clamp(pinchBase / math.max(escala, 0.1), 5, 16) end
		else
			pinchBase = nil
		end
	end)

	function self.setEmote(nome) emote = nome end
	function self.setCustom(b) custom = b end
	function self.setActive(b) active = b end
	function self.setAnimar(b) animar = b end
	function self.resetCamera() theta, dist = 0.35, 9.5 end
	function self.girar() theta = theta + math.pi end
	function self.rebuild() lastTry = 0; destruir() end
	return self
end

local function novoViewport(props)
	return new("ViewportFrame", merge({
		BackgroundColor3 = T.surface, BorderSizePixel = 0, Ambient = Color3.fromRGB(150, 150, 168),
	}, props), { round(10) })
end

local Ragdoll = (function()
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")

local api = {}
local KEYBIND = nil

local SOUNDS_RAGDOLL = {
    "83123564520089",
    "91358197736651",
    "125172888675723",
    "70742968288690",
}
local SOUND_GETUP = "136774133309136"
local SOUND_JUMP = "73013473893740"
local SOUND_VOLUME = 1
local GETUP_TIME = 0.7

local JUMP_POWER = 70
local JUMP_PUSH = 30

local IMPACT_MIN_SPEED = 6
local IMPACT_COOLDOWN = 0.25
local JUMP_COOLDOWN = 0.6
local JUMP_NEEDS_GROUND = true

local function playSound(ids, parent)
    if not parent then return end
    local id = type(ids) == "table" and ids[math.random(#ids)] or ids
    local ok = pcall(function()
        local s = Instance.new("Sound")
        s.SoundId = "rbxassetid://" .. id
        s.Volume = SOUND_VOLUME
        s.RollOffMaxDistance = 120
        s.Parent = parent
        s:Play()
        Debris:AddItem(s, 10)
    end)
    return ok
end

local env = (getgenv and getgenv()) or _G
if env.__RagdollCleanup then
    pcall(env.__RagdollCleanup)
end

local LIMITS = {
    Neck = {cone = 50, twist = 40},
    Shoulder = {cone = 110, twist = 60},
    Hip = {cone = 80, twist = 35},
    Knee = {cone = 70, twist = 10},
    Elbow = {cone = 80, twist = 10},
    Ankle = {cone = 35, twist = 15},
    Wrist = {cone = 40, twist = 20},
    Waist = {cone = 35, twist = 20},
    Default = {cone = 50, twist = 25},
}

local JOINT_FREEDOM = 1.3
local USE_HINGES = true
local MOMENTUM_KEEP = 1
local SPIN_DAMPING = 0.8
local LIMB_FRICTION = 0.8
local LIMB_ELASTICITY = 0.05
local DENSITY = {Head = 1.0, Torso = 1.0, Limb = 0.6}
local NEVER_STAND = true
local STAND_LIMIT = 0.4
local TIP_TORQUE = 38
local TIP_MAX_SPIN = 7
local FLAT_SLOPE = 0.03
local TIP_GROUND_RANGE = 7
local SELF_COLLIDE = false

local VFX_ENABLED = true
local AIR_VFX_MIN_SPEED = 35
local IMPACT_VFX_MIN_SPEED = 14
local TRAIL_DELAY = 2
local TRAIL_FADE = 1.5
local AUTO_RAGDOLL = true
local AUTO_RAGDOLL_DELAY = TRAIL_DELAY
local SHAKE_POWER = 1
local AIR_SHAKE = 0.25
local FOV_BOOST = 12
local STABLE_CAMERA = true

local function getLimits(name)
    local base = LIMITS.Default
    for key, v in pairs(LIMITS) do
        if key ~= "Default" and name:find(key) then
            base = v
            break
        end
    end
    return {
        cone = math.min(base.cone * JOINT_FREEDOM, 175),
        twist = math.min(base.twist * JOINT_FREEDOM, 175),
    }
end

local function getDensity(partName)
    if partName == "Head" then return DENSITY.Head end
    if partName:find("Torso") then return DENSITY.Torso end
    return DENSITY.Limb
end

local ragdolled = false
local gettingUp = false
local lastImpact = 0
local lastGroundTouch = 0
local ragConns = {}
local created = {}
local motors = {}
local collideBackup = {}
local physBackup = {}
local connections = {}

local ui = {}
local setRagdoll
local camSubjectBackup = nil

local function getChar()
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    return char, hum, root
end

local vfx = {
    air = 0,
    shake = 0,
    airTime = 0,
    trail = 0,
    rayParams = nil,
    trails = {},
    trailChar = nil,
    fovActive = false,
    baseFov = 70,
    folder = nil,
}

local function fxFolder()
    if not vfx.folder or not vfx.folder.Parent then
        local f = Instance.new("Folder")
        f.Name = "RagdollFX"
        f.Parent = workspace
        vfx.folder = f
    end
    return vfx.folder
end

local TRAIL_PARTS = {
    "Head", "LeftHand", "RightHand", "LeftFoot", "RightFoot",
    "Left Arm", "Right Arm", "Left Leg", "Right Leg",
}

local function clearTrails()
    for _, inst in ipairs(vfx.trails) do
        if inst and inst.Parent then inst:Destroy() end
    end
    table.clear(vfx.trails)
    vfx.trailChar = nil
end

local function ensureTrails(char)
    if vfx.trailChar == char then return end
    clearTrails()
    vfx.trailChar = char
    for _, name in ipairs(TRAIL_PARTS) do
        local p = char:FindFirstChild(name)
        if p and p:IsA("BasePart") then
            local a0 = Instance.new("Attachment")
            a0.Name = "FXTrailA0"
            a0.Position = Vector3.new(0, p.Size.Y * 0.35, 0)
            a0.Parent = p

            local a1 = Instance.new("Attachment")
            a1.Name = "FXTrailA1"
            a1.Position = Vector3.new(0, -p.Size.Y * 0.35, 0)
            a1.Parent = p

            local t = Instance.new("Trail")
            t.Name = "FXTrail"
            t.Attachment0 = a0
            t.Attachment1 = a1
            t.Lifetime = 0.3
            t.MinLength = 0.05
            t.FaceCamera = true
            t.LightEmission = 0.5
            t.Color = ColorSequence.new(Color3.fromRGB(235, 245, 255))
            t.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.35),
                NumberSequenceKeypoint.new(1, 1),
            })
            t.WidthScale = NumberSequence.new(1, 0.2)
            t.Enabled = false
            t.Parent = p

            table.insert(vfx.trails, a0)
            table.insert(vfx.trails, a1)
            table.insert(vfx.trails, t)
        end
    end
end

local function spawnDust(pos, normal, speed, color)
    local part = Instance.new("Part")
    part.Anchored = true
    part.CanCollide = false
    part.CanQuery = false
    part.CanTouch = false
    part.Transparency = 1
    part.Size = Vector3.new(1, 1, 1)
    part.CFrame = CFrame.new(pos, pos + normal) * CFrame.Angles(-math.pi / 2, 0, 0)
    part.Parent = fxFolder()

    local s = math.clamp(speed / 30, 0.6, 2)
    local e = Instance.new("ParticleEmitter")
    e.Texture = "rbxasset://textures/particles/smoke_main.dds"
    e.Color = ColorSequence.new(color:Lerp(Color3.fromRGB(190, 190, 190), 0.5))
    e.Size = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.8 * s),
        NumberSequenceKeypoint.new(1, 2.8 * s),
    })
    e.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.35),
        NumberSequenceKeypoint.new(1, 1),
    })
    e.Lifetime = NumberRange.new(0.5, 1.1)
    e.Speed = NumberRange.new(5 * s, 12 * s)
    e.SpreadAngle = Vector2.new(75, 75)
    e.Drag = 3
    e.Rotation = NumberRange.new(0, 360)
    e.RotSpeed = NumberRange.new(-90, 90)
    e.EmissionDirection = Enum.NormalId.Top
    e.Rate = 0
    e.Parent = part
    e:Emit(math.clamp(math.floor(speed * 0.6), 6, 30))

    Debris:AddItem(part, 2)
end

local function vfxImpactAt(pos, normal, speed, color)
    spawnDust(pos, normal, speed, color)
    if speed >= 20 then
        vfx.shake = math.max(vfx.shake, math.clamp(speed / 70, 0.15, 1) * SHAKE_POWER)
    end
end

local function vfxImpact(part, other, speed, char)
    if not VFX_ENABLED or speed < IMPACT_VFX_MIN_SPEED then return end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {char, fxFolder()}
    local res = workspace:Raycast(part.Position + Vector3.new(0, 1, 0), Vector3.new(0, -6, 0), params)
    local pos = res and res.Position or part.Position
    local normal = res and res.Normal or Vector3.yAxis
    vfxImpactAt(pos, normal, speed, other.Color)
end

local function vfxStep(dt)
    local cam = workspace.CurrentCamera
    local char, hum, root = getChar()

    if char and hum and root and hum.Health > 0 then
        if not vfx.rayParams then
            vfx.rayParams = RaycastParams.new()
            vfx.rayParams.FilterType = Enum.RaycastFilterType.Exclude
        end
        vfx.rayParams.FilterDescendantsInstances = {char, fxFolder()}
        local airborne = workspace:Raycast(root.Position, Vector3.new(0, -6, 0), vfx.rayParams) == nil
        if airborne and not ragdolled then

            airborne = hum:GetState() == Enum.HumanoidStateType.Freefall
        end
        if airborne and not gettingUp then
            vfx.airTime = vfx.airTime + dt
        else
            vfx.airTime = 0
        end

        if AUTO_RAGDOLL and not ragdolled and not gettingUp
            and not (api.blocked and api.blocked())
            and vfx.airTime >= AUTO_RAGDOLL_DELAY then
            setRagdoll(true)
        end
    else
        vfx.airTime = 0
    end

    local active = char and root and VFX_ENABLED and ragdolled
    local target = 0
    local trailTarget = 0
    if active then
        ensureTrails(char)
        local speed = root.AssemblyLinearVelocity.Magnitude
        target = math.clamp((speed - AIR_VFX_MIN_SPEED) / 50, 0, 1)
        trailTarget = math.clamp((vfx.airTime - TRAIL_DELAY) / TRAIL_FADE, 0, 1)
    elseif vfx.trailChar then
        clearTrails()
    end

    vfx.air = vfx.air + (target - vfx.air) * math.min(1, dt * 8)
    vfx.trail = vfx.trail + (trailTarget - vfx.trail) * math.min(1, dt * 8)

    local t = vfx.trail
    local on = t > 0.03
    local seq = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1 - 0.65 * t),
        NumberSequenceKeypoint.new(1, 1),
    })
    for _, inst in ipairs(vfx.trails) do
        if inst:IsA("Trail") then
            inst.Enabled = on
            inst.Lifetime = 0.12 + 0.3 * t
            inst.Transparency = seq
        end
    end

    if cam then
        if vfx.air > 0.02 then
            if not vfx.fovActive then
                vfx.baseFov = cam.FieldOfView
                vfx.fovActive = true
            end
            cam.FieldOfView = vfx.baseFov + FOV_BOOST * vfx.air
        elseif vfx.fovActive then
            cam.FieldOfView = vfx.baseFov
            vfx.fovActive = false
        end

        local s = math.max(vfx.shake, vfx.air * AIR_SHAKE)
        if s > 0.01 then

            cam.CFrame = cam.CFrame
                * CFrame.new((math.random() - 0.5) * s * 0.6, (math.random() - 0.5) * s * 0.6, 0)
        end
        vfx.shake = vfx.shake * math.max(0, 1 - 7 * dt)
    end
end

local function vfxCleanup()
    pcall(function() RunService:UnbindFromRenderStep("RagdollFX") end)
    clearTrails()
    local cam = workspace.CurrentCamera
    if cam and vfx.fovActive then cam.FieldOfView = vfx.baseFov end
    if vfx.folder then vfx.folder:Destroy() end
end

local function enableRagdoll()
    local char, hum, root = getChar()
    if not (char and hum and root) or hum.Health <= 0 then return false end

    local jointParts, extras = {}, {}
    for _, d in ipairs(char:GetDescendants()) do
        local p0, p1, jc0, jc1, own0, own1
        if d:IsA("AnimationConstraint") then
            own0, own1 = d.Attachment0, d.Attachment1
            if own0 and own1 then p0, p1 = own0.Parent, own1.Parent end
        elseif d:IsA("Motor6D") or d:IsA("Weld") then
            p0, p1, jc0, jc1 = d.Part0, d.Part1, d.C0, d.C1
        elseif d:IsA("WeldConstraint") then
            p0, p1 = d.Part0, d.Part1
            if p0 and p1 then
                jc0 = p0.CFrame:Inverse() * p1.CFrame
                jc1 = CFrame.new()
            end
        end

        if p0 and p1 and p0:IsA("BasePart") and p1:IsA("BasePart")
            and p0.Name ~= "HumanoidRootPart" and p1.Name ~= "HumanoidRootPart"
            and p0.Parent == char and p1.Parent == char then

            local lim = getLimits(d.Name)

            local a0, a1 = own0, own1
            if not a0 then
                a0 = Instance.new("Attachment")
                a0.Name = "RagA0"
                a0.CFrame = jc0
                a0.Parent = p0

                a1 = Instance.new("Attachment")
                a1.Name = "RagA1"
                a1.CFrame = jc1
                a1.Parent = p1

                table.insert(created, a0)
                table.insert(created, a1)
            end

            local isR15 = hum.RigType == Enum.HumanoidRigType.R15
            local isKnee = d.Name:find("Knee") ~= nil
            local isElbow = d.Name:find("Elbow") ~= nil

            local joint
            if USE_HINGES and isR15 and (isKnee or isElbow) then
                local hinge = Instance.new("HingeConstraint")
                hinge.Name = "RagConstraint"
                hinge.Attachment0 = a0
                hinge.Attachment1 = a1
                hinge.LimitsEnabled = true
                if isKnee then
                    hinge.LowerAngle = -140
                    hinge.UpperAngle = 5
                else
                    hinge.LowerAngle = -5
                    hinge.UpperAngle = 140
                end
                hinge.Restitution = 0
                joint = hinge
            else
                local bs = Instance.new("BallSocketConstraint")
                bs.Name = "RagConstraint"
                bs.Attachment0 = a0
                bs.Attachment1 = a1
                bs.LimitsEnabled = true
                bs.UpperAngle = lim.cone
                bs.TwistLimitsEnabled = true
                bs.TwistLowerAngle = -lim.twist
                bs.TwistUpperAngle = lim.twist
                bs.Restitution = 0
                joint = bs
            end
            joint.Parent = p0

            local nc = Instance.new("NoCollisionConstraint")
            nc.Name = "RagNoCollide"
            nc.Part0 = p0
            nc.Part1 = p1
            nc.Parent = p0

            table.insert(created, joint)
            table.insert(created, nc)
            jointParts[p0] = true
            jointParts[p1] = true

            d.Enabled = false
            table.insert(motors, d)
        end
    end

    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("BallSocketConstraint") and d.Name ~= "RagConstraint" and d.Enabled then
            d.Enabled = false
            table.insert(motors, d)
        end
    end

    if not SELF_COLLIDE then
        local list = {}
        for part in pairs(jointParts) do list[#list + 1] = part end
        for i = 1, #list do
            for j = i + 1, #list do
                local pair = Instance.new("NoCollisionConstraint")
                pair.Name = "RagNoCollide"
                pair.Part0, pair.Part1 = list[i], list[j]
                pair.Parent = list[i]
                table.insert(created, pair)
            end
        end
    end

    local startVel = root.AssemblyLinearVelocity

    table.insert(ragConns, RunService.Heartbeat:Connect(function()
        if not ragdolled or gettingUp then return end
        for _, m in ipairs(motors) do
            if m.Parent and m.Enabled then m.Enabled = false end
        end
        if root.CanCollide then root.CanCollide = false end
        for _, x in ipairs(extras) do
            if x.Parent and x.CanCollide then x.CanCollide = false end
        end
        if not hum.PlatformStand then hum.PlatformStand = true end
    end))

    local onlyJointParts = next(jointParts) ~= nil
    for _, p in ipairs(char:GetChildren()) do
        if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
            collideBackup[p] = p.CanCollide
            if onlyJointParts and not jointParts[p] then
                p.CanCollide = false
                table.insert(extras, p)
            else
                p.CanCollide = true
                physBackup[p] = {p.CustomPhysicalProperties}
                p.CustomPhysicalProperties = PhysicalProperties.new(
                    getDensity(p.Name), LIMB_FRICTION, LIMB_ELASTICITY, 50, 50
                )
            end
        end
    end
    root.CanCollide = false

    hum.AutoRotate = false
    hum.PlatformStand = true
    hum:ChangeState(Enum.HumanoidStateType.Physics)

    if STABLE_CAMERA then
        local cam = workspace.CurrentCamera
        local subject = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
        if cam and subject then
            camSubjectBackup = cam.CameraSubject
            cam.CameraSubject = subject
        end
    end

    for _, p in ipairs(char:GetChildren()) do
        if p:IsA("BasePart") then
            p.AssemblyLinearVelocity = startVel * MOMENTUM_KEEP
        end
    end

    if SPIN_DAMPING > 0 then
        table.insert(ragConns, RunService.Heartbeat:Connect(function(dt)
            if not ragdolled or gettingUp then return end
            local f = math.max(0, 1 - SPIN_DAMPING * dt)
            for _, p in ipairs(char:GetChildren()) do
                if p:IsA("BasePart") then
                    p.AssemblyAngularVelocity = p.AssemblyAngularVelocity * f
                end
            end
        end))
    end

    if NEVER_STAND then
        local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = {char, fxFolder()}

        local function newRandomDir()
            local a = math.random() * math.pi * 2
            return Vector3.new(math.cos(a), 0, math.sin(a))
        end
        local randomDir = newRandomDir()

        if torso then
            table.insert(ragConns, RunService.Heartbeat:Connect(function(dt)
                if not ragdolled or gettingUp or not torso.Parent then return end

                local up = torso.CFrame.UpVector
                if up.Y <= STAND_LIMIT then
                    randomDir = newRandomDir()
                    return
                end
                if torso.AssemblyLinearVelocity.Y > 30 then return end

                local hit = workspace:Raycast(torso.Position, Vector3.new(0, -TIP_GROUND_RANGE, 0), params)
                if not hit then return end

                local slope = Vector3.new(hit.Normal.X, 0, hit.Normal.Z)
                local lean = Vector3.new(up.X, 0, up.Z)
                local dir
                if slope.Magnitude > FLAT_SLOPE then
                    dir = slope.Unit
                elseif lean.Magnitude > 0.12 then
                    dir = lean.Unit
                else
                    dir = randomDir
                end

                local axis = Vector3.yAxis:Cross(dir)
                if axis.Magnitude < 1e-3 then return end
                axis = axis.Unit

                local ang = torso.AssemblyAngularVelocity
                if ang:Dot(axis) < TIP_MAX_SPIN then
                    local strength = 0.3 + 0.7 * up.Y
                    torso.AssemblyAngularVelocity = ang + axis * TIP_TORQUE * strength * dt
                end
            end))
        end
    end

    table.insert(ragConns, hum.StateChanged:Connect(function(_, new)
        if ragdolled and new ~= Enum.HumanoidStateType.Physics
            and new ~= Enum.HumanoidStateType.Dead then
            hum:ChangeState(Enum.HumanoidStateType.Physics)
        end
    end))

    for _, p in ipairs(char:GetChildren()) do
        if p:IsA("BasePart") then
            table.insert(ragConns, p.Touched:Connect(function(other)
                if not ragdolled or gettingUp then return end
                if not other.CanCollide or other:IsDescendantOf(char) then return end
                lastGroundTouch = os.clock()
                local speed = (p.AssemblyLinearVelocity - other.AssemblyLinearVelocity).Magnitude
                if speed < IMPACT_MIN_SPEED then return end
                if os.clock() - lastImpact < IMPACT_COOLDOWN then return end
                lastImpact = os.clock()
                playSound(SOUNDS_RAGDOLL, p)
                vfxImpact(p, other, speed, char)
            end))
        end
    end

    return true
end

local function disableRagdoll(instant)
    local char, hum, root = getChar()

    if camSubjectBackup then
        local cam = workspace.CurrentCamera
        if cam and hum and hum.Parent then cam.CameraSubject = hum end
        camSubjectBackup = nil
    end

    for _, c in ipairs(ragConns) do c:Disconnect() end
    table.clear(ragConns)

    for _, inst in ipairs(created) do
        if inst and inst.Parent then inst:Destroy() end
    end
    table.clear(created)

    local motorList = motors
    motors = {}

    local function finish()
        for p, v in pairs(collideBackup) do
            if p and p.Parent then p.CanCollide = v end
        end
        table.clear(collideBackup)
        for p, v in pairs(physBackup) do
            if p and p.Parent then p.CustomPhysicalProperties = v[1] end
        end
        table.clear(physBackup)
        if root and root.Parent then root.CanCollide = true end
        if hum and hum.Parent then
            hum.PlatformStand = false
            hum.AutoRotate = true
            hum:ChangeState(Enum.HumanoidStateType.GettingUp)
        end
        gettingUp = false
    end

    if instant or not (char and hum and root) then
        for _, m in ipairs(motorList) do
            if m and m.Parent then m.Enabled = true end
        end
        if root then
            local _, yaw = root.CFrame:ToEulerAnglesYXZ()
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            root.CFrame = CFrame.new(root.Position + Vector3.new(0, 3, 0)) * CFrame.Angles(0, yaw, 0)
        end
        finish()
        return
    end

    local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or root
    local faceUp = torso.CFrame.LookVector.Y > 0
    local head = Vector3.new(torso.CFrame.UpVector.X, 0, torso.CFrame.UpVector.Z)
    local yawCF
    if head.Magnitude > 0.2 then
        yawCF = CFrame.lookAt(Vector3.zero, faceUp and -head.Unit or head.Unit)
    else
        local _, yaw = root.CFrame:ToEulerAnglesYXZ()
        yawCF = CFrame.Angles(0, yaw, 0)
    end

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {char}
    local origin = root.Position
    local hit = workspace:Raycast(origin, Vector3.new(0, -25, 0), params)
    local groundY = hit and hit.Position.Y or (origin.Y - 2.5)
    local r6Extra = (hum.RigType == Enum.HumanoidRigType.R6) and 2 or 0
    local standY = groundY + hum.HipHeight + root.Size.Y / 2 + r6Extra + 0.2

    local sc = 1
    pcall(function() sc = char:GetScale() end)
    local pitch = math.rad(faceUp and 90 or -90)
    local startCF = CFrame.new(origin.X, groundY + 1.1 * sc, origin.Z) * yawCF * CFrame.Angles(pitch, 0, 0)
    local endCF = CFrame.new(origin.X, standY, origin.Z) * yawCF

    local origC0, rnd = {}, {}
    for _, m in ipairs(motorList) do
        if m and m.Parent then
            if m:IsA("Motor6D") or m:IsA("Weld") then origC0[m] = m.C0 end
            rnd[m] = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 2
            m.Enabled = true
        end
    end

    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
    root.CFrame = startCF

    playSound(SOUND_GETUP, root)

    task.spawn(function()
        local t0 = os.clock()
        while true do
            if not (root and root.Parent and hum and hum.Parent) then break end
            local a = math.clamp((os.clock() - t0) / GETUP_TIME, 0, 1)
            local e = 1 - (1 - a) ^ 3
            local k = math.rad(45) * (1 - e)

            root.CFrame = startCF:Lerp(endCF, e)
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero

            for m, c0 in pairs(origC0) do
                if m.Parent then
                    local r = rnd[m]
                    m.C0 = c0 * CFrame.Angles(r.X * k, r.Y * k * 0.5, r.Z * k * 0.5)
                end
            end

            if a >= 1 then break end
            RunService.Heartbeat:Wait()
        end

        for m, c0 in pairs(origC0) do
            if m.Parent then m.C0 = c0 end
        end
        if root and root.Parent then root.CFrame = endCF end
        finish()
    end)
end

local lastJump = 0

local function ragdollJump()
    if not ragdolled or gettingUp then return end
    if os.clock() - lastJump < JUMP_COOLDOWN then return end

    local char, hum, root = getChar()
    if not (char and hum and root) then return end

    if JUMP_NEEDS_GROUND and os.clock() - lastGroundTouch > 0.3 then
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = {char, fxFolder()}
        local sc = 1
        pcall(function() sc = char:GetScale() end)
        local len = 4.5 * sc
        local grounded = false
        for _, name in ipairs({"HumanoidRootPart", "UpperTorso", "Torso", "LowerTorso",
            "Head", "LeftFoot", "RightFoot", "Left Leg", "Right Leg"}) do
            local part = char:FindFirstChild(name)
            if part and workspace:Raycast(part.Position, Vector3.new(0, -len, 0), params) then
                grounded = true
                break
            end
        end
        if not grounded then return end
    end

    lastJump = os.clock()
    playSound(SOUND_JUMP, root)

    local v = root.AssemblyLinearVelocity
    local dir = hum.MoveDirection
    local launch = Vector3.new(
        v.X + dir.X * JUMP_PUSH,
        JUMP_POWER,
        v.Z + dir.Z * JUMP_PUSH
    )

    for _, p in ipairs(char:GetChildren()) do
        if p:IsA("BasePart") then
            p.AssemblyLinearVelocity = launch
        end
    end

    root.AssemblyAngularVelocity = Vector3.new(
        math.random(-4, 4), math.random(-2, 2), math.random(-4, 4)
    )
end

local function refreshUI()
    if api.onChange then api.onChange() end
end

function setRagdoll(state)
    if state == ragdolled or gettingUp then return end
    if state then
        ragdolled = enableRagdoll()
        if ragdolled then
            local ponte = _G.__DedosRagdoll
            if ponte and ponte.ligar then pcall(ponte.ligar) end
        end
    else
        ragdolled = false
        gettingUp = true
        local ponte = _G.__DedosRagdoll
        if ponte and ponte.desligar then pcall(ponte.desligar) end
        disableRagdoll()
    end
    refreshUI()
end

RunService:BindToRenderStep("RagdollFX", Enum.RenderPriority.Camera.Value + 1, vfxStep)

local function userToggle()
    if api.request then api.request() else setRagdoll(not ragdolled) end
end

local persistent = {}

table.insert(persistent, UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if KEYBIND and input.KeyCode == KEYBIND then
        userToggle()
    end
end))

table.insert(persistent, UIS.JumpRequest:Connect(ragdollJump))

table.insert(persistent, UIS.InputBegan:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.Space and not UIS:GetFocusedTextBox() then
        ragdollJump()
    end
end))

local function hookJump(char)
    local hum = char:WaitForChild("Humanoid", 10)
    if not hum then return end
    table.insert(persistent, hum:GetPropertyChangedSignal("Jump"):Connect(function()
        if hum.Jump and ragdolled then
            ragdollJump()
            hum.Jump = false
        end
    end))
end
task.spawn(function()
    if player.Character then hookJump(player.Character) end
end)
table.insert(persistent, player.CharacterAdded:Connect(hookJump))

table.insert(persistent, player.CharacterAdded:Connect(function(char)
    ragdolled = false
    gettingUp = false
    camSubjectBackup = nil
    for _, c in ipairs(ragConns) do c:Disconnect() end
    table.clear(ragConns)
    table.clear(created); table.clear(motors); table.clear(collideBackup); table.clear(physBackup)
    refreshUI()
    local hum = char:WaitForChild("Humanoid", 10)
    if hum then
        hum.Died:Connect(function()
            ragdolled = false
            refreshUI()
        end)
    end
end))

env.__RagdollCleanup = function()
    do
        local ponte = _G.__DedosRagdoll
        if ponte and ponte.desligar then pcall(ponte.desligar) end
    end
    if ragdolled then pcall(disableRagdoll, true) end
    pcall(vfxCleanup)
    for _, c in ipairs(ragConns) do c:Disconnect() end
    for _, c in ipairs(persistent) do c:Disconnect() end
    for _, c in ipairs(connections) do c:Disconnect() end
    if ui.gui then ui.gui:Destroy() end
end

api.set = setRagdoll
api.toggle = function() setRagdoll(not ragdolled) end
api.isOn = function() return ragdolled end
api.busy = function() return gettingUp end
return api
end)()

T.Icones = (function()
	local M = {}
	local c3 = Color3.fromRGB
	local PAL = {
		blue = c3(88, 140, 250),
		blueD = c3(52, 92, 190),
		blueO = c3(24, 40, 100),
		blueL = c3(150, 190, 255),
		grnL = c3(150, 235, 185),
		pinkL = c3(255, 185, 200),
		orgL = c3(255, 195, 130),
		redL = c3(255, 150, 150),
		blush = c3(255, 150, 120),
		brn = c3(176, 120, 74),
		brnD = c3(124, 80, 46),
		brnO = c3(62, 38, 22),
		cyan = c3(120, 230, 255),
		cyanD = c3(40, 170, 230),
		cyanL = c3(200, 246, 255),
		cyanO = c3(14, 70, 120),
		dk = c3(40, 30, 40),
		gold = c3(255, 206, 70),
		goldD = c3(214, 150, 30),
		goldO = c3(110, 70, 10),
		grn = c3(62, 200, 128),
		grnD = c3(36, 140, 86),
		grnO = c3(14, 70, 44),
		gry = c3(200, 206, 222),
		gryD = c3(140, 148, 172),
		gryL = c3(236, 240, 250),
		gryO = c3(52, 58, 80),
		hole = c3(20, 22, 32),
		night = c3(34, 40, 86),
		org = c3(255, 150, 60),
		orgD = c3(220, 100, 30),
		orgO = c3(110, 50, 14),
		pink = c3(255, 130, 150),
		pinkD = c3(214, 84, 110),
		pinkO = c3(130, 40, 66),
		pur = c3(150, 110, 255),
		purD = c3(96, 64, 200),
		purL = c3(196, 170, 255),
		purO = c3(40, 24, 98),
		red = c3(236, 86, 92),
		redD = c3(176, 48, 60),
		redO = c3(100, 22, 34),
		skin = c3(255, 212, 166),
		skinD = c3(226, 164, 116),
		skinL = c3(255, 236, 208),
		skinO = c3(120, 70, 48),
		wh = c3(255, 255, 255),
		yel = c3(255, 214, 72),
		yelD = c3(240, 170, 40),
		yelL = c3(255, 240, 170),
		yelO = c3(122, 78, 20),
		pants = c3(92, 108, 176),
		pantsD = c3(60, 72, 132),
		nightD = c3(20, 24, 62),
		nightO = c3(10, 12, 38),
		brnL = c3(214, 160, 108),
		cheek = c3(255, 140, 120),
	}
	local DADOS = {
		["Tchau"] = {
			{"r",1.4,1.4,21.2,21.2,6.4,"blueD",0.9,"blueO"},
			{"r",1.4,1.4,21.2,18.4,6.4,"blue",0,false},
			{"l",4.8,4.6,8.2,4.6,1.3,"blueL",false,false},
			{"c",10.6,4.6,1.3,"blueL",false,false},
			{"a",12,11.4,9.6,158,205,1.2,"blueL",false,false},
			{"a",12,11.4,9.6,-25,22,1.2,"blueL",false,false},
			{"a",12,11.4,7.6,165,200,1,"blueL",false,false},
			{"a",12,11.4,7.6,-20,15,1,"blueL",false,false},
			{"l",8.49,17.55,17.01,16.35,2.6,"wh","T0.8","blueO"},
			{"q",12.08,12.19,8.4,7.6,-8,2.8,"skin","T0.8","blueO"},
			{"l",8.6,9.65,6.65,4.83,2.3,"skin","T0.8","blueO"},
			{"l",10.63,9.37,9.34,3.3,2.3,"skin","T0.8","blueO"},
			{"l",12.71,9.08,12.4,3.29,2.3,"skin","T0.8","blueO"},
			{"l",14.74,8.79,15.27,4.42,2.3,"skin","T0.8","blueO"},
			{"l",8.94,14.25,5.18,11.95,2.5,"skin","T0.8","blueO"},
		},
		["Paz"] = {
			{"r",1.4,1.4,21.2,21.2,6.4,"purD",0.9,"purO"},
			{"r",1.4,1.4,21.2,18.4,6.4,"pur",0,false},
			{"l",4.8,4.6,8.2,4.6,1.3,"purL",false,false},
			{"c",10.6,4.6,1.3,"purL",false,false},
			{"l",7.7,17.2,16.3,17.2,2.6,"wh","T0.8","purO"},
			{"q",12,12.4,8.4,7.6,0,2.8,"skin","T0.8","purO"},
			{"l",8.9,9.2,8.9,7.6,2.3,"skin","T0.8","purO"},
			{"l",10.95,9.4,9.58,2.94,2.3,"skin","T0.8","purO"},
			{"l",13.05,9.4,14.42,2.94,2.3,"skin","T0.8","purO"},
			{"l",15.1,9.2,15.1,7.6,2.3,"skin","T0.8","purO"},
			{"l",8.6,14,8.4,12.2,2.5,"skin","T0.8","purO"},
			{"q",5,6,1.09,2.6,0,0.52,"purL",false,false},
			{"q",5,6,2.6,1.09,0,0.52,"purL",false,false},
			{"q",19.4,5.4,0.84,2,0,0.4,"purL",false,false},
			{"q",19.4,5.4,2,0.84,0,0.4,"purL",false,false},
		},
		["Sim"] = {
			{"r",1.4,1.4,21.2,21.2,6.4,"grnD",0.9,"grnO"},
			{"r",1.4,1.4,21.2,18.4,6.4,"grn",0,false},
			{"l",4.8,4.6,8.2,4.6,1.3,"grnL",false,false},
			{"c",10.6,4.6,1.3,"grnL",false,false},
			{"q",10,11.2,12.6,12.6,0,4.03,"yel","T0.8","grnO"},
			{"r",6.2,8.6,2,3.4,1,"dk","D",false},
			{"r",11.8,8.6,2,3.4,1,"dk","D",false},
			{"c",7.2,9.4,0.9,"wh","D",false},
			{"c",12.8,9.4,0.9,"wh","D",false},
			{"a",10,11.8,3.4,25,155,1.5,"dk","D",false},
			{"c",4.8,13.4,2.4,"cheek","D",false},
			{"c",15.2,13.4,2.4,"cheek","D",false},
			{"l",18.2,8.6,19.8,7,1.3,"grnL",false,false},
			{"l",19.8,7,21.4,8.6,1.3,"grnL",false,false},
			{"l",18.2,13.6,19.8,15.2,1.3,"grnL",false,false},
			{"l",19.8,15.2,21.4,13.6,1.3,"grnL",false,false},
		},
		["Maçaneta"] = {
			{"r",1.4,1.4,21.2,21.2,6.4,"orgD",0.9,"orgO"},
			{"r",1.4,1.4,21.2,18.4,6.4,"org",0,false},
			{"l",4.8,4.6,8.2,4.6,1.3,"orgL",false,false},
			{"c",10.6,4.6,1.3,"orgL",false,false},
			{"q",12,11.4,13.4,13.4,0,4.29,"yel","T0.8","orgO"},
			{"r",6.4,10,4.6,3,1.2,"wh","D",false},
			{"r",13,10,4.6,3,1.2,"wh","D",false},
			{"c",9.6,11.6,1.7,"dk","D",false},
			{"c",16.2,11.6,1.7,"dk","D",false},
			{"r",6,8.8,5.4,1.5,0.6,"yelD","D",false},
			{"r",12.6,8.8,5.4,1.5,0.6,"yelD","D",false},
			{"l",13.4,7.2,18,6,1.1,"yelO","D",false},
			{"l",7.4,7.6,10.8,7.6,1.1,"yelO","D",false},
			{"l",8.4,16.2,14,15.4,1.1,"dk","D",false},
			{"l",14,15.4,15.6,14.2,1.1,"dk","D",false},
			{"c",5.8,14.8,2.2,"cheek","D",false},
		},
		["Apontar"] = {
			{"r",1.4,1.4,21.2,21.2,6.4,"blueD",0.9,"cyanO"},
			{"r",1.4,1.4,21.2,18.4,6.4,"cyanD",0,false},
			{"l",4.8,4.6,8.2,4.6,1.3,"cyanL",false,false},
			{"c",10.6,4.6,1.3,"cyanL",false,false},
			{"l",3.8,7.5,3.8,16.1,2.6,"wh","T0.8","cyanO"},
			{"q",8.6,11.8,8.4,7.6,90,2.8,"skin","T0.8","cyanO"},
			{"l",11.8,8.7,13.4,8.7,2.3,"skin","T0.8","cyanO"},
			{"l",11.6,10.75,18.8,10.75,2.3,"skin","T0.8","cyanO"},
			{"l",11.8,12.85,13.4,12.85,2.3,"skin","T0.8","cyanO"},
			{"l",11.8,14.9,13.4,14.9,2.3,"skin","T0.8","cyanO"},
			{"l",7,15.2,10.6,12.4,2.5,"skin","T0.8","cyanO"},
			{"a",20.2,8.6,1.8,-50,50,1,"cyanL",false,false},
			{"a",20.2,8.6,3.4,-50,50,1,"cyanL",false,false},
		},
		["Bow"] = {
			{"r",1.4,1.4,21.2,21.2,6.4,"blueD",0.9,"blueO"},
			{"r",1.4,1.4,21.2,18.4,6.4,"blue",0,false},
			{"l",4.8,4.6,8.2,4.6,1.3,"blueL",false,false},
			{"c",10.6,4.6,1.3,"blueL",false,false},
			{"l",10,13.4,10,18.4,2.8,"pants","T0.8","blueO"},
			{"r",8.6,17.8,4.6,2,1,"wh","T0.8","blueO"},
			{"q",13.2,11.6,6.4,4.6,-30,1.5,"wh","T0.8","blueO"},
			{"q",18.4,10,5.2,5.2,24,1.66,"yel","T0.8","blueO"},
			{"c",20,10.6,0.95,"dk","D",false},
			{"l",15,11.2,16.2,16,2.2,"yel","T0.8","blueO"},
			{"q",5.4,7,1.09,2.6,0,0.52,"blueL",false,false},
			{"q",5.4,7,2.6,1.09,0,0.52,"blueL",false,false},
			{"q",8.6,3.8,0.67,1.6,0,0.32,"blueL",false,false},
			{"q",8.6,3.8,1.6,0.67,0,0.32,"blueL",false,false},
		},
		["Dedo"] = {
			{"r",1.4,1.4,21.2,21.2,6.4,"redD",0.9,"redO"},
			{"r",1.4,1.4,21.2,18.4,6.4,"red",0,false},
			{"l",4.8,4.6,8.2,4.6,1.3,"redL",false,false},
			{"c",10.6,4.6,1.3,"redL",false,false},
			{"l",7.7,17.8,16.3,17.8,2.6,"wh","T0.8","redO"},
			{"q",12,13,8.4,7.6,0,2.8,"skin","T0.8","redO"},
			{"l",8.9,9.8,8.9,8.2,2.3,"skin","T0.8","redO"},
			{"l",10.95,10,10.95,4,2.3,"skin","T0.8","redO"},
			{"l",13.05,9.8,13.05,8.2,2.3,"skin","T0.8","redO"},
			{"l",15.1,9.8,15.1,8.2,2.3,"skin","T0.8","redO"},
			{"l",8.6,14.6,8.5,12.6,2.5,"skin","T0.8","redO"},
		},
		["Citação"] = {
			{"r",1.4,1.4,21.2,21.2,6.4,"pinkD",0.9,"pinkO"},
			{"r",1.4,1.4,21.2,18.4,6.4,"pink",0,false},
			{"l",4.8,4.6,8.2,4.6,1.3,"pinkL",false,false},
			{"c",10.6,4.6,1.3,"pinkL",false,false},
			{"l",8.13,17.49,16.71,18.09,2.6,"wh","T0.8","pinkO"},
			{"q",12.76,13,8.4,7.6,4,2.8,"skin","T0.8","pinkO"},
			{"l",11.92,9.93,11.92,3.53,2.3,"skin","T0.8","pinkO"},
			{"l",14.01,10.08,15.09,3.97,2.3,"skin","T0.8","pinkO"},
			{"l",16.06,10.22,17.7,5.71,2.3,"skin","T0.8","pinkO"},
			{"c",10.04,8.8,6.6,"skin","T0.8","pinkO"},
			{"c",10.04,8.8,3,"pink","D",false},
			{"c",8.34,6.9,1,"skinL","D",false},
			{"q",19.6,4.8,0.92,2.2,0,0.44,"pinkL",false,false},
			{"q",19.6,4.8,2.2,0.92,0,0.44,"pinkL",false,false},
		},
		["Sentido"] = {
			{"r",1.4,1.4,21.2,21.2,6.4,"goldD",0.9,"goldO"},
			{"r",1.4,1.4,21.2,18.4,6.4,"gold",0,false},
			{"l",4.8,4.6,8.2,4.6,1.3,"yelL",false,false},
			{"c",10.6,4.6,1.3,"yelL",false,false},
			{"l",9.6,9.8,6.4,12.6,2.4,"yel","T0.8","goldO"},
			{"l",6.4,12.6,10.6,13.4,2.4,"yel","T0.8","goldO"},
			{"l",14.4,9.8,17.6,12.6,2.4,"yel","T0.8","goldO"},
			{"l",17.6,12.6,13.4,13.4,2.4,"yel","T0.8","goldO"},
			{"l",10.4,14,10.4,18.2,2.8,"pants","T0.8","goldO"},
			{"l",13.6,14,13.6,18.2,2.8,"pants","T0.8","goldO"},
			{"r",8.6,17.8,3.8,1.9,0.9,"wh","T0.8","goldO"},
			{"r",13,17.8,3.8,1.9,0.9,"wh","T0.8","goldO"},
			{"q",12,11.4,6.8,6.2,0,1.8,"wh","T0.8","goldO"},
			{"c",14.2,10.6,1.8,"gold","D",false},
			{"c",14.2,10.6,0.8,"goldD","D",false},
			{"l",9.4,9.6,14.6,9.6,0.5,"gry","D",false},
			{"q",12,6.2,5.6,5.6,0,1.79,"yel","T0.8","goldO"},
			{"q",12,3.4,6.8,3,0,1.4,"redD","T0.8","goldO"},
			{"r",9.6,2.2,4.8,1,0.5,"red","D",false},
			{"c",10.4,6.8,0.95,"dk","D",false},
			{"c",13.6,6.8,0.95,"dk","D",false},
			{"l",11,8.4,13,8.4,0.7,"dk","D",false},
		},
		["Convidando"] = {
			{"r",1.4,1.4,21.2,21.2,6.4,"purD",0.9,"purO"},
			{"r",1.4,1.4,21.2,18.4,6.4,"pur",0,false},
			{"l",4.8,4.6,8.2,4.6,1.3,"purL",false,false},
			{"c",10.6,4.6,1.3,"purL",false,false},
			{"l",6.89,19.82,15.44,18.92,2.6,"wh","T0.8","purO"},
			{"q",10.66,14.6,8.4,7.6,-6,2.8,"skin","T0.8","purO"},
			{"l",7.25,11.74,7.08,10.15,2.3,"skin","T0.8","purO"},
			{"l",9.28,11.52,9.12,9.93,2.3,"skin","T0.8","purO"},
			{"l",11.37,11.3,11.21,9.71,2.3,"skin","T0.8","purO"},
			{"l",13.41,11.09,13.24,9.5,2.3,"skin","T0.8","purO"},
			{"l",7.45,16.54,7.35,13.74,2.5,"skin","T0.8","purO"},
			{"l",9.3,11.72,8.89,7.74,2.3,"skin","T0.8","purO"},
			{"l",8.89,7.74,12.15,5.79,2.3,"skin","T0.8","purO"},
			{"a",18,7.4,3.4,-70,70,1.1,"purL",false,false},
			{"a",18,7.4,5.4,-60,60,1,"purL",false,false},
		},
		["Cala a Boca"] = {
			{"r",1.4,1.4,21.2,21.2,6.4,"blueD",0.9,"cyanO"},
			{"r",1.4,1.4,21.2,18.4,6.4,"cyanD",0,false},
			{"l",4.8,4.6,8.2,4.6,1.3,"cyanL",false,false},
			{"c",10.6,4.6,1.3,"cyanL",false,false},
			{"q",12,8.6,13.2,13.2,0,4.22,"yel","T0.8","cyanO"},
			{"c",8.4,6.8,3,"wh","D",false},
			{"c",15.6,6.8,3,"wh","D",false},
			{"c",9,7,1.5,"dk","D",false},
			{"c",16.2,7,1.5,"dk","D",false},
			{"c",5.4,10.6,2,"cheek","D",false},
			{"c",18.6,10.6,2,"cheek","D",false},
			{"l",7.6,12.2,10.4,12.2,0.9,"dk","D",false},
			{"l",13.6,12.2,16.4,12.2,0.9,"dk","D",false},
			{"l",8.35,20.99,15.65,20.99,2.21,"wh","T0.8","cyanO"},
			{"q",12,16.91,7.14,6.46,0,2.38,"skin","T0.8","cyanO"},
			{"l",9.37,14.19,9.37,12.83,1.95,"skin","T0.8","cyanO"},
			{"l",11.11,14.36,11.11,11.3,1.95,"skin","T0.8","cyanO"},
			{"l",12.89,14.19,12.89,12.83,1.95,"skin","T0.8","cyanO"},
			{"l",14.63,14.19,14.63,12.83,1.95,"skin","T0.8","cyanO"},
			{"l",9.11,18.27,8.94,16.91,2.12,"skin","T0.8","cyanO"},
			{"a",20.4,5.2,2.2,-60,60,1,"cyanL",false,false},
		},
		["Braços Cruzados"] = {
			{"r",1.4,1.4,21.2,21.2,6.4,"gryO",0.9,"gryO"},
			{"r",1.4,1.4,21.2,18.4,6.4,"gryD",0,false},
			{"l",4.8,4.6,8.2,4.6,1.3,"gryL",false,false},
			{"c",10.6,4.6,1.3,"gryL",false,false},
			{"q",12,14.6,10.8,8.4,0,3,"wh","T0.8","gryO"},
			{"q",12,6.4,6.4,6.4,0,2.05,"yel","T0.8","gryO"},
			{"r",8.6,5,2.6,2,0.8,"wh","D",false},
			{"r",12.8,5,2.6,2,0.8,"wh","D",false},
			{"c",9.9,6.2,1,"dk","D",false},
			{"c",14.1,6.2,1,"dk","D",false},
			{"l",8.4,4.8,11.4,4.8,0.8,"yelD","D",false},
			{"l",12.6,4.8,15.6,4.8,0.8,"yelD","D",false},
			{"l",10.2,8.6,13.8,8.6,0.8,"dk","D",false},
			{"l",7,11.8,16.4,15.6,2.8,"yel","T0.8","gryO"},
			{"l",17,11.8,7.6,15.6,2.8,"yel","T0.8","gryO"},
			{"c",16.8,15.8,3,"yel","T0.8","gryO"},
			{"c",7.2,15.8,3,"yel","T0.8","gryO"},
		},
		["Deitado de Frente"] = {
			{"r",1.4,1.4,21.2,21.2,6.4,"orgD",0.9,"orgO"},
			{"r",1.4,1.4,21.2,18.4,6.4,"org",0,false},
			{"l",4.8,4.6,8.2,4.6,1.3,"orgL",false,false},
			{"c",10.6,4.6,1.3,"orgL",false,false},
			{"q",12.6,15.4,9.4,4.4,0,1.5,"wh","T0.8","orgO"},
			{"l",16.6,15.6,20.6,15.6,2.8,"pants","T0.8","orgO"},
			{"l",20.6,15.6,20.4,11.8,2.8,"pants","T0.8","orgO"},
			{"l",7.6,14.6,7.8,18.2,2.4,"yel","T0.8","orgO"},
			{"q",5.8,11.4,5.4,5.4,-6,1.73,"yel","T0.8","orgO"},
			{"c",4.4,11.2,0.95,"dk","D",false},
			{"l",3.6,13,4.8,13,0.7,"dk","D",false},
		},
		["Sentar"] = {
			{"r",1.4,1.4,21.2,21.2,6.4,"orgD",0.9,"orgO"},
			{"r",1.4,1.4,21.2,18.4,6.4,"org",0,false},
			{"l",4.8,4.6,8.2,4.6,1.3,"orgL",false,false},
			{"c",10.6,4.6,1.3,"orgL",false,false},
			{"l",5.6,4.8,5.6,18.6,1.8,"brnL","T0.8","orgO"},
			{"l",5.6,13.8,16.6,13.8,2,"brnL","T0.8","orgO"},
			{"l",15.6,13.8,15.6,19,1.8,"brnL","T0.8","orgO"},
			{"l",6,14,6,19,1.8,"brnL","T0.8","orgO"},
			{"q",10,10,4.6,5.6,0,1.5,"wh","T0.8","orgO"},
			{"l",10.2,12.6,16.2,12.4,2.8,"pants","T0.8","orgO"},
			{"l",16.2,12.6,16.6,17.8,2.6,"pants","T0.8","orgO"},
			{"r",15.4,17.4,4.6,2,1,"wh","T0.8","orgO"},
			{"l",10.4,9.2,13.2,11.6,2.2,"yel","T0.8","orgO"},
			{"q",10.8,4.8,5.2,5.2,0,1.66,"yel","T0.8","orgO"},
			{"c",12.6,4.6,0.95,"dk","D",false},
		},
		["Ajoelhar"] = {
			{"r",1.4,1.4,21.2,21.2,6.4,"grnD",0.9,"grnO"},
			{"r",1.4,1.4,21.2,18.4,6.4,"grn",0,false},
			{"l",4.8,4.6,8.2,4.6,1.3,"grnL",false,false},
			{"c",10.6,4.6,1.3,"grnL",false,false},
			{"q",9.8,10,4.6,5.6,0,1.5,"wh","T0.8","grnO"},
			{"l",9.6,12.8,14.4,13.2,2.8,"pants","T0.8","grnO"},
			{"l",14.4,13.4,14.8,18.2,2.6,"pants","T0.8","grnO"},
			{"r",14,17.8,4.6,2,1,"wh","T0.8","grnO"},
			{"l",9.2,13,8.4,17.6,2.8,"pants","T0.8","grnO"},
			{"l",8.4,17.8,3.6,17.8,2.6,"pants","T0.8","grnO"},
			{"l",10.2,9.2,13.6,11.8,2.2,"yel","T0.8","grnO"},
			{"q",10.6,4.8,5.2,5.2,0,1.66,"yel","T0.8","grnO"},
			{"c",12.4,4.6,0.95,"dk","D",false},
		},
		["Dormir"] = {
			{"r",1.4,1.4,21.2,21.2,6.4,"nightD",0.9,"nightO"},
			{"r",1.4,1.4,21.2,18.4,6.4,"night",0,false},
			{"l",4.8,4.6,8.2,4.6,1.3,"purL",false,false},
			{"c",10.6,4.6,1.3,"purL",false,false},
			{"r",3.2,7.8,2.2,10.6,0.8,"brnL","T0.8","nightO"},
			{"r",3.2,16.4,17.6,2.2,0.8,"brnL","T0.8","nightO"},
			{"r",18.6,12.8,2.2,5.8,0.8,"brnL","T0.8","nightO"},
			{"r",5.2,11,6.6,3.4,1.4,"wh","T0.8","nightO"},
			{"q",8,11.2,4.6,4.6,0,1.47,"yel","T0.8","nightO"},
			{"a",8.6,11.2,1,20,160,0.7,"dk","D",false},
			{"r",9.8,11.6,9.6,5,2,"blue","T0.8","nightO"},
			{"l",11.4,13.4,18,13.4,0.7,"blueD","D",false},
			{"l",12.4,4,15.4,4,1,"cyanL","D",false},
			{"l",15.4,4,12.4,7,1,"cyanL","D",false},
			{"l",12.4,7,15.4,7,1,"cyanL","D",false},
			{"l",17,7.4,19.2,7.4,1,"cyanL","D",false},
			{"l",19.2,7.4,17,9.6,1,"cyanL","D",false},
			{"l",17,9.6,19.2,9.6,1,"cyanL","D",false},
		},
		["Dormir2"] = {
			{"r",1.4,1.4,21.2,21.2,6.4,"nightD",0.9,"nightO"},
			{"r",1.4,1.4,21.2,18.4,6.4,"night",0,false},
			{"l",4.8,4.6,8.2,4.6,1.3,"purL",false,false},
			{"c",10.6,4.6,1.3,"purL",false,false},
			{"c",10.6,11.6,13.4,"gold","T0.8","nightO"},
			{"c",15,9.4,11,"night","D",false},
			{"r",7.6,12.4,3,0.1,0.1,"goldD","D",false},
			{"a",7.4,12.6,1.5,20,160,0.8,"goldO","D",false},
			{"c",5.6,14.6,1.9,"orgL","D",false},
			{"q",17.4,5.2,1.09,2.6,0,0.52,"yelL","D",false},
			{"q",17.4,5.2,2.6,1.09,0,0.52,"yelL","D",false},
			{"q",19.6,13,0.76,1.8,0,0.36,"yelL","D",false},
			{"q",19.6,13,1.8,0.76,0,0.36,"yelL","D",false},
			{"q",13.8,17,0.67,1.6,0,0.32,"yelL","D",false},
			{"q",13.8,17,1.6,0.67,0,0.32,"yelL","D",false},
			{"l",16,16.4,18.6,16.4,0.9,"cyanL","D",false},
			{"l",18.6,16.4,16,19,0.9,"cyanL","D",false},
			{"l",16,19,18.6,19,0.9,"cyanL","D",false},
		},
		["Ragdoll"] = {
			{"r",1.4,1.4,21.2,21.2,6.4,"purD",0.9,"purO"},
			{"r",1.4,1.4,21.2,18.4,6.4,"pur",0,false},
			{"l",4.8,4.6,8.2,4.6,1.3,"purL",false,false},
			{"c",10.6,4.6,1.3,"purL",false,false},
			{"l",10.2,13.6,7,16.4,2.8,"pants","T0.8","purO"},
			{"l",7,16.4,9.6,19,2.8,"pants","T0.8","purO"},
			{"l",12.4,14.2,16.2,15.4,2.8,"pants","T0.8","purO"},
			{"l",16.2,15.4,14.6,18.8,2.8,"pants","T0.8","purO"},
			{"q",11.6,10.6,4.6,5.4,32,1.5,"wh","T0.8","purO"},
			{"l",9.4,9,5.4,6.6,2.4,"yel","T0.8","purO"},
			{"l",5.4,6.6,4.2,10.4,2.4,"yel","T0.8","purO"},
			{"l",14,11,18.4,12.6,2.4,"yel","T0.8","purO"},
			{"l",18.4,12.6,20,8.6,2.4,"yel","T0.8","purO"},
			{"q",14.2,5.4,5.4,5.4,28,1.73,"yel","T0.8","purO"},
			{"l",12.2,4.4,13.8,6,0.8,"purD","D",false},
			{"l",12.2,6,13.8,4.4,0.8,"purD","D",false},
			{"l",14.8,5,16.4,6.6,0.8,"purD","D",false},
			{"l",14.8,6.6,16.4,5,0.8,"purD","D",false},
			{"q",5.2,4.6,0.84,2,0,0.4,"yelL",false,false},
			{"q",5.2,4.6,2,0.84,0,0.4,"yelL",false,false},
			{"q",19.8,15.8,0.67,1.6,0,0.32,"yelL",false,false},
			{"q",19.8,15.8,1.6,0.67,0,0.32,"yelL",false,false},
		},
		["Relaxar"] = {
			{"c",12,12,22.6,"blue",0.9,"blueO"},
			{"a",12,12,9.6,20,95,1.7,"blueD",false,false},
			{"a",12,12,9.6,205,250,1.2,"blueL",false,false},
			{"q",8.8,12.2,5.4,5.4,45,0.6,"cyanL","T0.8","blueO"},
			{"c",8.8,14.4,8.6,"cyanL","T0.8","blueO"},
			{"q",16.6,7.4,3.6,3.6,45,0.4,"cyanL","T0.8","blueO"},
			{"c",16.6,9,6,"cyanL","T0.8","blueO"},
			{"q",16.4,16.2,3,3,45,0.3,"cyanL","T0.8","blueO"},
			{"c",16.4,17.6,5,"cyanL","T0.8","blueO"},
			{"a",8.8,14.4,3.4,20,80,0.9,"cyanD","D",false},
			{"c",7.2,12.8,1.6,"wh","D",false},
		},
		["Gatinho"] = {
			{"c",12,12,22.6,"org",0.9,"orgO"},
			{"a",12,12,9.6,20,95,1.7,"orgD",false,false},
			{"a",12,12,9.6,205,250,1.2,"orgL",false,false},
			{"l",4.4,20.4,19.6,20.4,1.6,"gryL","T0.8","orgO"},
			{"l",7.4,19,7.4,13.4,2.6,"wh","T0.8","orgO"},
			{"l",15,19,15,13.4,2.6,"wh","T0.8","orgO"},
			{"l",7.4,12.8,15,12.8,4.4,"wh","T0.8","orgO"},
			{"c",18.6,10.8,5.2,"wh","T0.8","orgO"},
			{"l",19.6,11.2,19.6,11.3,1,"dk","D",false},
		},
		["Treino"] = {
			{"c",12,12,22.6,"yel",0.9,"yelO"},
			{"a",12,12,9.6,20,95,1.7,"yelD",false,false},
			{"a",12,12,9.6,205,250,1.2,"yelL",false,false},
			{"l",7.6,17,14.2,10.4,7.6,"pur","T0.8","purO"},
			{"l",8.8,15.6,11.8,12.6,1.3,"purL","D",false},
			{"q",16.6,7.6,6.4,3.8,-45,1.8,"grn","T0.8","grnO"},
			{"l",17.4,6.8,20,4.2,1.8,"grn","T0.8","grnO"},
			{"l",16.4,7.4,18.2,9.2,0.7,"grnD","D",false},
		},
		["Boquinha M"] = {
			{"c",12,12,22.6,"blue",0.9,"blueO"},
			{"a",12,12,9.6,20,95,1.7,"blueD",false,false},
			{"a",12,12,9.6,205,250,1.2,"blueL",false,false},
			{"l",12,10,12,16,3,"wh","T0.8","blueO"},
			{"l",12,11.2,7.6,14.4,2.2,"wh","T0.8","blueO"},
			{"l",12,11.2,16.4,14.4,2.2,"wh","T0.8","blueO"},
			{"l",12,16,9.8,20.4,2.4,"wh","T0.8","blueO"},
			{"l",12,16,14.2,20.4,2.4,"wh","T0.8","blueO"},
			{"c",12,6.6,5,"wh","T0.8","blueO"},
			{"l",10.4,6.4,10.4,6.5,1,"dk","D",false},
			{"l",13.6,6.4,13.6,6.5,1,"dk","D",false},
		},
		["Boquinha F"] = {
			{"c",12,12,22.6,"pink",0.9,"pinkO"},
			{"a",12,12,9.6,20,95,1.7,"pinkD",false,false},
			{"a",12,12,9.6,205,250,1.2,"pinkL",false,false},
			{"l",12,13.2,12,18,3,"wh","T0.8","pinkO"},
			{"l",12,14.2,8,16.8,2.2,"wh","T0.8","pinkO"},
			{"l",12,14.2,16,16.8,2.2,"wh","T0.8","pinkO"},
			{"l",12,18,8.6,20.6,2.4,"wh","T0.8","pinkO"},
			{"l",12,18,15.4,20.6,2.4,"wh","T0.8","pinkO"},
			{"c",12,10.2,5,"wh","T0.8","pinkO"},
			{"c",9.4,7.8,2.6,"pinkD","T0.6","pinkO"},
			{"c",14.6,7.8,2.6,"pinkD","T0.6","pinkO"},
			{"l",10.6,10,10.6,10.1,1,"dk","D",false},
			{"l",13.4,10,13.4,10.1,1,"dk","D",false},
		},
		["Teleporte"] = {
			{"r",1.4,1.4,21.2,21.2,6.4,"purD",0.9,"purO"},
			{"r",1.4,1.4,21.2,18.4,6.4,"pur",0,false},
			{"l",4.8,4.6,8.2,4.6,1.3,"purL",false,false},
			{"c",10.6,4.6,1.3,"purL",false,false},
			{"a",12,13,6.6,0,360,2.2,"cyan",false,false},
			{"a",12,13,3.4,0,360,1.4,"cyanL",false,false},
			{"c",12,13,1.8,"wh",false,false},
			{"q",5.2,6.8,1.09,2.6,0,0.52,"purL",false,false},
			{"q",5.2,6.8,2.6,1.09,0,0.52,"purL",false,false},
			{"q",19.2,6.4,0.84,2,0,0.4,"purL",false,false},
			{"q",19.2,6.4,2,0.84,0,0.4,"purL",false,false},
		},
		["Kamehameha"] = {
			{"r",1.4,1.4,21.2,21.2,6.4,"nightD",0.9,"nightO"},
			{"r",1.4,1.4,21.2,18.4,6.4,"night",0,false},
			{"l",4.8,4.6,8.2,4.6,1.3,"purL",false,false},
			{"c",10.6,4.6,1.3,"purL",false,false},
			{"r",8,8.6,14,6.8,3,"cyanD",0,false},
			{"r",8,9.6,14.2,4.8,2.2,"cyan",0,false},
			{"r",8,10.6,14.4,2.8,1.4,"cyanL",0,false},
			{"r",8,11.4,14.4,1.2,0.6,"wh",0,false},
			{"c",8.6,12,11.6,"cyanD",0,false},
			{"c",8.6,12,9.2,"cyan",0,false},
			{"c",8.6,12,6.4,"cyanL",0,false},
			{"c",8.6,12,3.4,"wh",0,false},
			{"l",15.2,12,17.2,12,1,"cyanL",false,false},
			{"l",13.27,16.67,14.68,18.08,1,"cyanL",false,false},
			{"l",8.6,18.6,8.6,20.6,1,"cyanL",false,false},
			{"l",3.93,16.67,2.52,18.08,1,"cyanL",false,false},
			{"l",2,12,0,12,1,"cyanL",false,false},
			{"l",3.93,7.33,2.52,5.92,1,"cyanL",false,false},
			{"l",8.6,5.4,8.6,3.4,1,"cyanL",false,false},
			{"l",13.27,7.33,14.68,5.92,1,"cyanL",false,false},
			{"l",15,5.6,21,5.6,0.9,"cyanL",false,false},
			{"l",16.6,17.2,21,17.2,0.9,"cyanL",false,false},
		},
		["Pegar"] = {
			{"r",1.4,1.4,21.2,21.2,6.4,"orgD",0.9,"orgO"},
			{"r",1.4,1.4,21.2,18.4,6.4,"org",0,false},
			{"l",4.8,4.6,8.2,4.6,1.3,"orgL",false,false},
			{"c",10.6,4.6,1.3,"orgL",false,false},
			{"r",6,4.6,12,11.8,1.6,"brnL","T0.8","orgO"},
			{"r",10.8,4.6,2.4,11.8,0.4,"brn","D",false},
			{"l",6.8,7.8,17.2,7.8,0.6,"brn","D",false},
			{"r",2.2,10,4,7,2,"skin","T0.8","orgO"},
			{"r",17.8,10,4,7,2,"skin","T0.8","orgO"},
			{"l",5.2,10.4,8.2,10.4,2.4,"skin","T0.8","orgO"},
			{"l",18.8,10.4,15.8,10.4,2.4,"skin","T0.8","orgO"},
			{"l",5.2,14.2,8.2,14.2,2.4,"skin","T0.8","orgO"},
			{"l",18.8,14.2,15.8,14.2,2.4,"skin","T0.8","orgO"},
			{"q",12,2.4,0.76,1.8,0,0.36,"orgL",false,false},
			{"q",12,2.4,1.8,0.76,0,0.36,"orgL",false,false},
		},
		["_star_on"] = {
			{"l",12,13.2,12,8.69,5,"gold",0.9,"goldO"},
			{"l",12,13.2,12,7.3,3.8,"gold",0.9,"goldO"},
			{"l",12,13.2,12,5.98,2.6,"gold",0.9,"goldO"},
			{"l",12,13.2,12,5,1.5,"gold",0.9,"goldO"},
			{"l",12,13.2,16.29,11.81,5,"gold",0.9,"goldO"},
			{"l",12,13.2,17.62,11.38,3.8,"gold",0.9,"goldO"},
			{"l",12,13.2,18.86,10.97,2.6,"gold",0.9,"goldO"},
			{"l",12,13.2,19.8,10.67,1.5,"gold",0.9,"goldO"},
			{"l",12,13.2,14.65,16.85,5,"gold",0.9,"goldO"},
			{"l",12,13.2,15.47,17.98,3.8,"gold",0.9,"goldO"},
			{"l",12,13.2,16.24,19.04,2.6,"gold",0.9,"goldO"},
			{"l",12,13.2,16.82,19.83,1.5,"gold",0.9,"goldO"},
			{"l",12,13.2,9.35,16.85,5,"gold",0.9,"goldO"},
			{"l",12,13.2,8.53,17.98,3.8,"gold",0.9,"goldO"},
			{"l",12,13.2,7.76,19.04,2.6,"gold",0.9,"goldO"},
			{"l",12,13.2,7.18,19.83,1.5,"gold",0.9,"goldO"},
			{"l",12,13.2,7.71,11.81,5,"gold",0.9,"goldO"},
			{"l",12,13.2,6.38,11.38,3.8,"gold",0.9,"goldO"},
			{"l",12,13.2,5.14,10.97,2.6,"gold",0.9,"goldO"},
			{"l",12,13.2,4.2,10.67,1.5,"gold",0.9,"goldO"},
			{"c",12,13.2,8.4,"gold",0.9,"goldO"},
			{"l",9.6,8.6,10.8,6.8,0.8,"yelL",false,false},
			{"a",12,13.2,4.2,200,250,0.9,"yelL",false,false},
		},
		["_star_off"] = {
			{"l",12,13.2,12,8.69,5,"gryO",0.9,"gryD"},
			{"l",12,13.2,12,7.3,3.8,"gryO",0.9,"gryD"},
			{"l",12,13.2,12,5.98,2.6,"gryO",0.9,"gryD"},
			{"l",12,13.2,12,5,1.5,"gryO",0.9,"gryD"},
			{"l",12,13.2,16.29,11.81,5,"gryO",0.9,"gryD"},
			{"l",12,13.2,17.62,11.38,3.8,"gryO",0.9,"gryD"},
			{"l",12,13.2,18.86,10.97,2.6,"gryO",0.9,"gryD"},
			{"l",12,13.2,19.8,10.67,1.5,"gryO",0.9,"gryD"},
			{"l",12,13.2,14.65,16.85,5,"gryO",0.9,"gryD"},
			{"l",12,13.2,15.47,17.98,3.8,"gryO",0.9,"gryD"},
			{"l",12,13.2,16.24,19.04,2.6,"gryO",0.9,"gryD"},
			{"l",12,13.2,16.82,19.83,1.5,"gryO",0.9,"gryD"},
			{"l",12,13.2,9.35,16.85,5,"gryO",0.9,"gryD"},
			{"l",12,13.2,8.53,17.98,3.8,"gryO",0.9,"gryD"},
			{"l",12,13.2,7.76,19.04,2.6,"gryO",0.9,"gryD"},
			{"l",12,13.2,7.18,19.83,1.5,"gryO",0.9,"gryD"},
			{"l",12,13.2,7.71,11.81,5,"gryO",0.9,"gryD"},
			{"l",12,13.2,6.38,11.38,3.8,"gryO",0.9,"gryD"},
			{"l",12,13.2,5.14,10.97,2.6,"gryO",0.9,"gryD"},
			{"l",12,13.2,4.2,10.67,1.5,"gryO",0.9,"gryD"},
			{"c",12,13.2,8.4,"gryO",0.9,"gryD"},
			{"l",9.6,8.6,10.8,6.8,0.7,"gryD",false,false},
		},
		["_todos"] = {
			{"r",2.8,2.8,8.4,8.4,2.4,"blue",0.9,"blueO"},
			{"r",12.8,2.8,8.4,8.4,2.4,"pink",0.9,"pinkO"},
			{"r",2.8,12.8,8.4,8.4,2.4,"grn",0.9,"grnO"},
			{"r",12.8,12.8,8.4,8.4,2.4,"yel",0.9,"yelO"},
			{"l",4.2,4.4,4.2,6.6,0.8,"wh",false,false},
			{"l",14.2,4.4,14.2,6.6,0.8,"wh",false,false},
			{"l",4.2,14.4,4.2,16.6,0.8,"wh",false,false},
			{"l",14.2,14.4,14.2,16.6,0.8,"wh",false,false},
		},
		["_clone"] = {
			{"c",8.2,6.6,6.2,"gry",0.9,"gryO"},
			{"r",3.6,12.4,9.2,8.6,3.6,"gry",0.9,"gryO"},
			{"c",15.4,9.2,7.6,"skin","T0.9","skinO"},
			{"a",15.4,8.8,3.6,180,350,2.2,"brnD","D",false},
			{"r",9.6,16.6,11.8,6,3.4,"blue","T0.9","blueO"},
			{"l",14,9.8,14,9.8,0.9,"dk","D",false},
			{"l",17.2,9.8,17.2,9.8,0.9,"dk","D",false},
		},
		["_plus18"] = {
			{"r",1.6,5.2,20.8,13.6,5.4,"red",0.9,"redO"},
			{"a",12,12,8.2,205,250,0.9,"pink",false,false},
			{"l",4.6,12,8.4,12,1.5,"wh",false,false},
			{"l",6.5,10.1,6.5,13.9,1.5,"wh",false,false},
			{"l",11.3,9,11.3,15,1.5,"wh",false,false},
			{"l",9.8,10.2,11.3,9,1.2,"wh",false,false},
			{"a",16.6,10.6,1.5,0,360,1.15,"wh",false,false},
			{"a",16.6,13.5,1.9,0,360,1.15,"wh",false,false},
		},
		["_importar"] = {
			{"l",3.8,14,3.8,19,2.6,"gry",0.9,"gryO"},
			{"l",20.2,14,20.2,19,2.6,"gry",0.9,"gryO"},
			{"l",3.8,19.2,20.2,19.2,2.8,"gry",0.9,"gryO"},
			{"l",12,3.4,12,12.4,3.6,"cyan","T0.9","cyanO"},
			{"l",12,15.2,7.4,10.4,3.2,"cyan","T0.9","cyanO"},
			{"l",12,15.2,16.6,10.4,3.2,"cyan","T0.9","cyanO"},
			{"l",12,12,12,12.6,3.4,"cyan","D",false},
			{"l",10.8,4.6,10.8,10,0.8,"cyanL","D",false},
		},
		["_colar"] = {
			{"r",4.4,4.2,15.2,17.6,2.8,"brn",0.9,"brnO"},
			{"r",6.8,7.2,10.4,12.8,1.4,"gryL",0.9,"gryO"},
			{"l",8.6,11,15.4,11,0.9,"gryD",false,false},
			{"l",8.6,13.8,15.4,13.8,0.9,"gryD",false,false},
			{"l",8.6,16.6,12.6,16.6,0.9,"gryD",false,false},
			{"r",8.2,2.4,7.6,4.6,1.8,"gry","T0.9","gryO"},
			{"c",12,4.7,1.4,"gryO","D",false},
		},
		["_play"] = {
			{"l",8.2,6.6,8.2,17.4,3.4,"grn",0.9,"grnO"},
			{"l",8.2,17.4,16.8,12,3.4,"grn",0.9,"grnO"},
			{"l",16.8,12,8.2,6.6,3.4,"grn",0.9,"grnO"},
			{"r",8.2,6.75,0.2,0.9,0,"grn",0,false},
			{"r",8.2,7.55,1.57,0.9,0,"grn",0,false},
			{"r",8.2,8.35,2.93,0.9,0,"grn",0,false},
			{"r",8.2,9.15,4.3,0.9,0,"grn",0,false},
			{"r",8.2,9.95,5.67,0.9,0,"grn",0,false},
			{"r",8.2,10.75,7.03,0.9,0,"grn",0,false},
			{"r",8.2,11.55,8.4,0.9,0,"grn",0,false},
			{"r",8.2,12.35,7.03,0.9,0,"grn",0,false},
			{"r",8.2,13.15,5.67,0.9,0,"grn",0,false},
			{"r",8.2,13.95,4.3,0.9,0,"grn",0,false},
			{"r",8.2,14.75,2.93,0.9,0,"grn",0,false},
			{"r",8.2,15.55,1.57,0.9,0,"grn",0,false},
			{"l",9.2,7.6,9.2,11.6,0.8,"wh","D",false},
		},
		["_stop"] = {
			{"r",5.4,5.4,13.2,13.2,3,"red",0.9,"redO"},
			{"l",7.4,7.6,7.4,11.2,0.8,"pink",false,false},
		},
		["_trocar"] = {
			{"l",4,8,18.6,8,2.4,"cyan",0.9,"cyanO"},
			{"l",19.2,8,15,4.2,2.4,"cyan",0.9,"cyanO"},
			{"l",19.2,8,15,11.8,2.4,"cyan",0.9,"cyanO"},
			{"l",20,16,5.4,16,2.4,"pur",0.9,"purO"},
			{"l",4.8,16,9,12.2,2.4,"pur",0.9,"purO"},
			{"l",4.8,16,9,19.8,2.4,"pur",0.9,"purO"},
		},
		["_partes"] = {
			{"l",9.6,10.6,5,14.4,2.4,"cyan",0.9,"cyanO"},
			{"l",14.4,10.6,19,14.4,2.4,"cyan",0.9,"cyanO"},
			{"l",10.6,16,9.4,20.6,2.6,"cyan",0.9,"cyanO"},
			{"l",13.4,16,14.6,20.6,2.6,"cyan",0.9,"cyanO"},
			{"r",8.8,9,6.4,8,2.4,"pur",0.9,"purO"},
			{"c",12,5,5.2,"purL",0.9,"purO"},
			{"c",4.8,14.6,2.6,"yel",0.9,"yelO"},
			{"c",19.2,14.6,2.6,"yel",0.9,"yelO"},
			{"c",9.4,20.8,2.6,"yel",0.9,"yelO"},
			{"c",14.6,20.8,2.6,"yel",0.9,"yelO"},
			{"l",10.4,11,10.4,14.2,0.8,"purL",false,false},
			{"a",12,5,3,200,250,0.8,"wh",false,false},
			{"c",10.9,4.6,0.9,"dk",false,false},
			{"c",13.1,4.6,0.9,"dk",false,false},
		},
		["_vel"] = {
			{"a",12,13.6,8.2,150,330,2.6,"cyan",0.9,"cyanO"},
			{"a",12,13.6,8.2,330,390,2.6,"red",0.9,"redO"},
			{"l",5.6,13.6,7.2,13.6,0.9,"cyanL",false,false},
			{"l",7.2,8.7,8.4,9.8,0.9,"cyanL",false,false},
			{"l",12,6.6,12,8.2,0.9,"cyanL",false,false},
			{"l",16.8,8.7,15.6,9.8,0.9,"yelL",false,false},
			{"l",12,13.6,16.4,9.2,2.2,"yel",0.9,"yelO"},
			{"c",12,13.6,4.2,"gryL",0.9,"gryO"},
			{"c",12,13.6,1.6,"dk",false,false},
			{"l",4.4,20.4,9.6,20.4,1.6,"cyan",0.9,"cyanO"},
			{"l",14.4,20.4,19.6,20.4,1.6,"cyan",0.9,"cyanO"},
		},
		["_check"] = {
			{"l",5,12.8,9.8,17.6,3.6,"grn",0.9,"grnO"},
			{"l",9.8,17.6,19.4,6.6,3.6,"grn",0.9,"grnO"},
			{"l",6.2,12,9.8,15.6,0.8,"wh",false,false},
		},
		["_fechar"] = {
			{"l",6.4,6.4,17.6,17.6,3.2,"gry",0.9,"gryO"},
			{"l",17.6,6.4,6.4,17.6,3.2,"gry",0.9,"gryO"},
		},
		["_fechar_r"] = {
			{"l",6.4,6.4,17.6,17.6,3.4,"red",0.9,"redO"},
			{"l",17.6,6.4,6.4,17.6,3.4,"red",0.9,"redO"},
			{"l",7.2,8,8.6,9.4,0.8,"pink",false,false},
		},
		["_min"] = {
			{"l",5.6,12,18.4,12,3.6,"gry",0.9,"gryO"},
			{"l",7,11,12,11,0.8,"gryL",false,false},
		},
		["_restaurar"] = {
			{"r",4.4,4.4,15.2,15.2,3.6,"cyan",0.9,"cyanO"},
			{"r",8.6,8.6,6.8,6.8,1.4,"hole",false,false},
			{"l",6.2,7,6.2,11,0.8,"cyanL",false,false},
		},
		["_mais"] = {
			{"l",12,4.8,12,19.2,4,"wh",0.9,"purO"},
			{"l",4.8,12,19.2,12,4,"wh",0.9,"purO"},
		},
		["_pause"] = {
			{"r",5.6,4.6,5,14.8,1.8,"yel",0.9,"yelO"},
			{"r",13.4,4.6,5,14.8,1.8,"yel",0.9,"yelO"},
			{"l",7,6.6,7,11,0.8,"yelL",false,false},
			{"l",14.8,6.6,14.8,11,0.8,"yelL",false,false},
		},
		["_prev"] = {
			{"l",13.04,6.6,13.04,17.4,3.4,"cyan",0.9,"cyanO"},
			{"l",13.04,17.4,6.16,12,3.4,"cyan",0.9,"cyanO"},
			{"l",6.16,12,13.04,6.6,3.4,"cyan",0.9,"cyanO"},
			{"r",12.88,6.75,0.16,0.9,0,"cyan",0,false},
			{"r",11.78,7.55,1.26,0.9,0,"cyan",0,false},
			{"r",10.7,8.35,2.34,0.9,0,"cyan",0,false},
			{"r",9.6,9.15,3.44,0.9,0,"cyan",0,false},
			{"r",8.5,9.95,4.54,0.9,0,"cyan",0,false},
			{"r",7.42,10.75,5.62,0.9,0,"cyan",0,false},
			{"r",6.32,11.55,6.72,0.9,0,"cyan",0,false},
			{"r",7.42,12.35,5.62,0.9,0,"cyan",0,false},
			{"r",8.5,13.15,4.54,0.9,0,"cyan",0,false},
			{"r",9.6,13.95,3.44,0.9,0,"cyan",0,false},
			{"r",10.7,14.75,2.34,0.9,0,"cyan",0,false},
			{"r",11.78,15.55,1.26,0.9,0,"cyan",0,false},
			{"r",3.2,5.6,3,12.8,1.2,"cyan",0.9,"cyanO"},
		},
		["_next"] = {
			{"l",5.36,6.6,5.36,17.4,3.4,"cyan",0.9,"cyanO"},
			{"l",5.36,17.4,12.24,12,3.4,"cyan",0.9,"cyanO"},
			{"l",12.24,12,5.36,6.6,3.4,"cyan",0.9,"cyanO"},
			{"r",5.36,6.75,0.16,0.9,0,"cyan",0,false},
			{"r",5.36,7.55,1.26,0.9,0,"cyan",0,false},
			{"r",5.36,8.35,2.34,0.9,0,"cyan",0,false},
			{"r",5.36,9.15,3.44,0.9,0,"cyan",0,false},
			{"r",5.36,9.95,4.54,0.9,0,"cyan",0,false},
			{"r",5.36,10.75,5.62,0.9,0,"cyan",0,false},
			{"r",5.36,11.55,6.72,0.9,0,"cyan",0,false},
			{"r",5.36,12.35,5.62,0.9,0,"cyan",0,false},
			{"r",5.36,13.15,4.54,0.9,0,"cyan",0,false},
			{"r",5.36,13.95,3.44,0.9,0,"cyan",0,false},
			{"r",5.36,14.75,2.34,0.9,0,"cyan",0,false},
			{"r",5.36,15.55,1.26,0.9,0,"cyan",0,false},
			{"r",17.8,5.6,3,12.8,1.2,"cyan",0.9,"cyanO"},
		},
		["_copiar"] = {
			{"r",3.6,3.4,11.4,14.6,2.4,"gry",0.9,"gryO"},
			{"r",9.2,7.2,11.4,14.6,2.4,"gryL","T0.9","gryO"},
			{"l",11.4,11.4,17.8,11.4,0.9,"gryD","D",false},
			{"l",11.4,14.4,17.8,14.4,0.9,"gryD","D",false},
			{"l",11.4,17.4,15.2,17.4,0.9,"gryD","D",false},
		},
		["_chev_down"] = {
			{"l",6.4,9,12,15,3,"gryL",0.9,"gryO"},
			{"l",17.6,9,12,15,3,"gryL",0.9,"gryO"},
		},
		["_chev_right"] = {
			{"l",9,6.4,15,12,3,"gryL",0.9,"gryO"},
			{"l",9,17.6,15,12,3,"gryL",0.9,"gryO"},
		},
		["_gear"] = {
			{"q",20.2,12,4.2,4.6,90,0.9,"gry",0.9,"gryO"},
			{"q",17.8,17.8,4.2,4.6,135,0.9,"gry",0.9,"gryO"},
			{"q",12,20.2,4.2,4.6,180,0.9,"gry",0.9,"gryO"},
			{"q",6.2,17.8,4.2,4.6,225,0.9,"gry",0.9,"gryO"},
			{"q",3.8,12,4.2,4.6,270,0.9,"gry",0.9,"gryO"},
			{"q",6.2,6.2,4.2,4.6,315,0.9,"gry",0.9,"gryO"},
			{"q",12,3.8,4.2,4.6,360,0.9,"gry",0.9,"gryO"},
			{"q",17.8,6.2,4.2,4.6,405,0.9,"gry",0.9,"gryO"},
			{"c",12,12,14,"gry",0.9,"gryO"},
			{"a",12,12,5.6,200,260,1,"gryL",false,false},
			{"c",12,12,6.2,"hole",false,false},
		},
		["Lapse Azul"] = {
			{"r",1.4,1.4,21.2,21.2,6.4,"nightD",0.9,"nightO"},
			{"r",1.4,1.4,21.2,18.4,6.4,"night",0,false},
			{"l",4.8,4.6,8.2,4.6,1.3,"blueL",false,false},
			{"c",10.6,4.6,1.3,"blueL",false,false},
			{"c",12,13,15.2,"blueD",0,false},
			{"c",12,13,12.6,"blue",0,false},
			{"c",12,13,9.4,"cyan",0,false},
			{"c",12,13,6,"cyanL",0,false},
			{"c",12,13,2.8,"wh",0,false},
			{"a",12,13,8.6,205,335,0.9,"wh",false,false},
			{"a",12,13,8.6,25,155,0.9,"cyanL",false,false},
			{"q",19.6,5.6,0.9,2.2,0,0.45,"cyanL",false,false},
			{"q",19.6,5.6,2.2,0.9,0,0.45,"cyanL",false,false},
		},
		["Vazio Roxo"] = {
			{"r",1.4,1.4,21.2,21.2,6.4,"nightD",0.9,"nightO"},
			{"r",1.4,1.4,21.2,18.4,6.4,"night",0,false},
			{"l",4.8,4.6,8.2,4.6,1.3,"purL",false,false},
			{"c",10.6,4.6,1.3,"purL",false,false},
			{"c",4.6,13,5.2,"blueD",0,false},
			{"c",4.6,13,3.2,"cyan",0,false},
			{"c",19.4,13,5.2,"redD",0,false},
			{"c",19.4,13,3.2,"redL",0,false},
			{"c",12,13,14,"purD",0,false},
			{"c",12,13,11.4,"pur",0,false},
			{"c",12,13,8.2,"purL",0,false},
			{"c",12,13,4.8,"pinkL",0,false},
			{"c",12,13,2.4,"wh",0,false},
			{"a",12,13,8.8,200,340,0.9,"pinkL",false,false},
			{"q",19.8,5.4,0.9,2.2,0,0.45,"purL",false,false},
			{"q",19.8,5.4,2.2,0.9,0,0.45,"purL",false,false},
		},
		["_menu"] = {
			{"c",11.6,13,16.6,"yel",1,"yelO"},
			{"a",11.6,13,7,25,85,1.1,"yelD",false,false},
			{"a",11.6,13,7,205,250,1,"yelL",false,false},
			{"r",7.85,10.8,1.7,2.8,0.85,"dk",false,false},
			{"r",13.65,10.8,1.7,2.8,0.85,"dk",false,false},
			{"c",8.7,11.6,0.7,"wh",false,false},
			{"c",14.5,11.6,0.7,"wh",false,false},
			{"a",11.6,12,4.8,38,142,1.3,"dk",false,false},
			{"c",7.2,14.8,2.2,"blush",false,false},
			{"c",16,14.8,2.2,"blush",false,false},
			{"q",19.6,4.6,1.5,3.6,0,0.75,"wh",1,"purO"},
			{"q",19.6,4.6,3.6,1.5,0,0.75,"wh",1,"purO"},
			{"q",21,10,0.8,1.92,0,0.4,"yelL",false,false},
			{"q",21,10,1.92,0.8,0,0.4,"yelL",false,false},
		},
		["_lock"] = {
			{"a",12,10.6,4.2,180,360,2.2,"gry",0.9,"gryO"},
			{"l",7.8,10.6,7.8,12,2.2,"gry",0.9,"gryO"},
			{"l",16.2,10.6,16.2,12,2.2,"gry",0.9,"gryO"},
			{"r",5.2,11,13.6,10.6,2.6,"gold",0.9,"goldO"},
			{"c",12,15.2,2.8,"dk",false,false},
			{"l",12,15.6,12,18.2,1.4,"dk",false,false},
			{"l",7.2,12.6,7.2,19,0.7,"yelL",false,false},
		},
		["_nenhum"] = {
			{"a",12,12,8.6,0,360,2.4,"red",0.9,"redO"},
			{"l",6.6,17.4,17.4,6.6,2.4,"red",0.9,"redO"},
		},
		["Victoryy"] = {
			{"r",1.4,1.4,21.2,21.2,6.4,"yelD",0.9,"yelO"},
			{"r",1.4,1.4,21.2,18.4,6.4,"yel",0,false},
			{"l",4.8,4.6,7.4,4.6,1.3,"yelL",false,false},
			{"c",9.4,4.6,1.3,"yelL",false,false},
			{"l",8.2,5.6,6.8,4.2,1.2,"yelL",false,false},
			{"l",18.2,5.6,19.6,4.2,1.2,"yelL",false,false},
			{"l",8,19.2,16,19.2,2.6,"wh","T0.8","yelO"},
			{"q",12,14.2,8.4,7,0,2.8,"skin","T0.8","yelO"},
			{"l",13.2,11.4,13.2,4.2,2.3,"skin","T0.8","yelO"},
			{"l",9.2,13.7,13.6,15.4,2.4,"skin","T0.8","yelO"},
			{"l",8.6,12.6,10.8,12.6,0.7,"skinD","D",false},
		},
		["_novo"] = {
			{"q",11,12,3.6,8.64,0,1.8,"gold",0.9,"goldO"},
			{"q",11,12,8.64,3.6,0,1.8,"gold",0.9,"goldO"},
			{"q",19,5.2,1.6,3.84,0,0.8,"yelL",0.9,"goldO"},
			{"q",19,5.2,3.84,1.6,0,0.8,"yelL",0.9,"goldO"},
			{"q",18.4,18.6,1.2,2.88,0,0.6,"cyanL",0.9,"cyanO"},
			{"q",18.4,18.6,2.88,1.2,0,0.6,"cyanL",0.9,"cyanO"},
		},
	}

	local mrad, mcos, msin, msqrt, matan2, mdeg, mmax, mmin, mfloor, mabs =
		math.rad, math.cos, math.sin, math.sqrt, math.atan2, math.deg, math.max, math.min, math.floor, math.abs
	local MODELOS = {}
	local PX_BASE = 36

	local function expandirArco(p, out)
		local cx, cy, r, a1, a2, th, col, o, oc = p[2], p[3], p[4], p[5], p[6], p[7], p[8], p[9], p[10]
		local n = mmax(3, mfloor(mabs(a2 - a1) / 14) + 1)
		for i = 0, n - 1 do
			local s = a1 + (a2 - a1) * i / n
			local e = a1 + (a2 - a1) * (i + 1) / n
			out[#out + 1] = {
				"l", cx + r * mcos(mrad(s)), cy + r * msin(mrad(s)),
				cx + r * mcos(mrad(e)), cy + r * msin(mrad(e)), th, col, o, oc,
			}
		end
	end

	local function normalizar(p)
		local k = p[1]
		if k == "r" then
			return p[2] + p[4] / 2, p[3] + p[5] / 2, p[4], p[5], 0, p[6], p[7], p[8], p[9]
		elseif k == "c" then
			return p[2], p[3], p[4], p[4], 0, p[4] / 2, p[5], p[6], p[7]
		elseif k == "l" then
			local dx, dy = p[4] - p[2], p[5] - p[3]
			local dist = msqrt(dx * dx + dy * dy)
			return (p[2] + p[4]) / 2, (p[3] + p[5]) / 2, dist + p[6], p[6], mdeg(matan2(dy, dx)), p[6] / 2, p[7], p[8], p[9]
		end
		return p[2], p[3], p[4], p[5], p[6], p[7], p[8], p[9], p[10]
	end

	local function peca(root, cx, cy, w, h, rot, rad, cor, z, minU)
		if w < minU then w = minU end
		if h < minU then h = minU end
		local f = Instance.new("Frame")
		f.BorderSizePixel = 0
		f.BackgroundColor3 = cor
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.fromScale(cx / 24, cy / 24)
		f.Size = UDim2.fromScale(w / 24, h / 24)
		f.Rotation = rot
		f.ZIndex = z
		local m = mmin(w, h)
		if rad > 0 then
			local u = Instance.new("UICorner")
			u.CornerRadius = UDim.new(mmin(0.5, rad / m), 0)
			u.Parent = f
		end
		f.Parent = root
	end

	local function montar(nome)
		local dados = DADOS[nome] or DADOS._novo
		local root = Instance.new("Frame")
		root.Name = "Icone"
		root.BackgroundTransparency = 1
		root.BorderSizePixel = 0
		root.Size = UDim2.fromOffset(PX_BASE, PX_BASE)
		local minU = 1.1 / (PX_BASE / 24)
		local lista = {}
		for _, p in ipairs(dados) do
			if p[1] == "a" then expandirArco(p, lista) else lista[#lista + 1] = p end
		end
		for _, p in ipairs(lista) do
			local cx, cy, w, h, rot, rad, col, o, oc = normalizar(p)
			local cor = PAL[col]
			if o == false then
				peca(root, cx, cy, w, h, rot, rad, cor, 4, minU)
			elseif o == 0 then
				peca(root, cx, cy, w, h, rot, rad, cor, 3, minU)
			elseif o == -1 then
				peca(root, cx, cy, w, h, rot, rad, cor, 1, minU)
			elseif type(o) == "string" then
				if o:sub(1, 1) == "T" then
					local ow = tonumber(o:sub(2)) or 0
					if ow > 0 then
						peca(root, cx, cy, w + 2 * ow, h + 2 * ow, rot, rad + ow, PAL[oc], 5, minU)
					end
					peca(root, cx, cy, w, h, rot, rad, cor, 6, minU)
				else
					peca(root, cx, cy, w, h, rot, rad, cor, 7, minU)
				end
			else
				peca(root, cx, cy, w + 2 * o, h + 2 * o, rot, rad + o, PAL[oc], 2, minU)
				peca(root, cx, cy, w, h, rot, rad, cor, 3, minU)
			end
		end
		return root
	end

	local SEM_ICONE = { ["Pirulito"] = true }
	function M.semIcone(nome) return SEM_ICONE[nome] == true end

	function M.criar(nome, pai, px, props)
		if SEM_ICONE[nome] then
			local vazio = Instance.new("Frame")
			vazio.BackgroundTransparency = 1
			vazio.BorderSizePixel = 0
			vazio.Size = UDim2.fromOffset(0, 0)
			for k, v in pairs(props or {}) do if k ~= "Position" then vazio[k] = v end end
			vazio.Parent = pai
			return vazio
		end
		local modelo = MODELOS[nome]
		if not modelo then
			modelo = montar(nome)
			MODELOS[nome] = modelo
		end
		local f = modelo:Clone()
		f.Size = UDim2.fromOffset(px, px)
		for k, v in pairs(props or {}) do f[k] = v end
		f.Parent = pai
		return f
	end

	local function limpar(pai)
		local ant = pai:FindFirstChild("IcBtn")
		if ant then ant:Destroy() end
	end
	function M.centro(pai, nome, px, z)
		limpar(pai)
		return M.criar(nome, pai, px, { Name = "IcBtn", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = z or 2 })
	end
	function M.lado(pai, nome, px, z, recuo)
		limpar(pai)
		return M.criar(nome, pai, px, { Name = "IcBtn", Position = UDim2.new(0, -recuo, 0.5, -math.floor(px / 2)), ZIndex = z or 2 })
	end
	function M.direita(pai, nome, px, z, folga)
		limpar(pai)
		return M.criar(nome, pai, px, { Name = "IcBtn", Position = UDim2.new(1, -(px + (folga or 0)), 0.5, -math.floor(px / 2)), ZIndex = z or 2 })
	end
	function M.limpar(pai) limpar(pai) end

	function M.tem(nome) return DADOS[nome] ~= nil end

	return M
end)()

local EMOTES = {
	{ nome = "Tchau", icone = "👋", cat = "Cumprimentos" },
	{ nome = "Paz", icone = "✌️", cat = "Cumprimentos" },
	{ nome = "Sim", icone = "🙂", cat = "Gestos" },
	{ nome = "Maçaneta", icone = "🚪", cat = "Extra" },
	{ nome = "Apontar", icone = "👉", cat = "Gestos", toggle = true },
	{ nome = "Bow", icone = "🙇", cat = "Extra" },
	{ nome = "Dedo", icone = "🖕", cat = "Gestos" },
	{ nome = "Citação", icone = "👌", cat = "Extra" },
	{ nome = "Sentido", icone = "🎖️", cat = "Gestos" },
	{ nome = "Convidando", icone = "🎩", cat = "Extra" },
	{ nome = "Cala a Boca", icone = "🤫", cat = "Gestos" },
	{ nome = "Victoryy", icone = "✌️", cat = "Gestos" },
	{ nome = "Braços Cruzados", icone = "😒", cat = "Gestos", toggle = true },
	{ nome = "Deitado de Frente", icone = "🐾", cat = "Gestos", toggle = true },
	{ nome = "Sentar", icone = "🪑", cat = "Gestos", toggle = true },
	{ nome = "Ajoelhar", icone = "🧎", cat = "Gestos", toggle = true },
	{ nome = "Dormir", icone = "🛌", cat = "Gestos", toggle = true },
	{ nome = "Dormir2", icone = "🛏️", cat = "Gestos", toggle = true },
	{ nome = "Ragdoll", icone = "🤸", cat = "Gestos", toggle = true },
	{ nome = "Pegar", icone = "🤲", cat = "Gestos", toggle = true },
	{ nome = "Relaxar", icone = "🧘", cat = "Extra", toggle = true },
	{ nome = "Pirulito", icone = "🍭", cat = "Extra", toggle = true },
	{ nome = "Gatinho", icone = "🐱", cat = "Extra", toggle = true },
	{ nome = "Treino", icone = "🏋️", cat = "Extra", toggle = true },
	{ nome = "Boquinha M", icone = "🕺", cat = "Extra", toggle = true },
	{ nome = "Boquinha F", icone = "💃", cat = "Extra", toggle = true },
	{ nome = "Kamehameha", icone = "🌀", cat = "Habilidades", toggle = true },
	{ nome = "Teleporte", icone = "✨", cat = "Habilidades", toggle = true },
	{ nome = "Lapse Azul", icone = "🔵", cat = "Habilidades", toggle = true },
	{ nome = "Vazio Roxo", icone = "🟣", cat = "Habilidades", toggle = true },
	{ nome = "Super Saiyajin", icone = "⚡", cat = "Habilidades" },
}
local EMOTE_POR_NOME = {}
for _, e in ipairs(EMOTES) do EMOTE_POR_NOME[e.nome] = e end

local favList = { "Tchau", "Bow", "Paz" }
if KAME.SAVE.dados.favoritos and type(KAME.SAVE.dados.favoritos.favoritos) == "table" then
	favList = {}
	for _, n in ipairs(KAME.SAVE.dados.favoritos.favoritos) do
		if type(n) == "string" and EMOTE_POR_NOME[n] and not table.find(favList, n) then table.insert(favList, n) end
	end
end
local favSet = {}
for _, n in ipairs(favList) do favSet[n] = true end

local ativoRefreshers = {}
local favRefreshers = {}

local lockRefreshers = {}
local function liberadoExtra()
	return true -- aba Extra sempre liberada (senha removida)
end
local function liberar18()
	LocalPlayer:SetAttribute("Emote18Liberado", true)
	for _, f in ipairs(lockRefreshers) do f() end
end

local function refreshAtivos()
	for _, f in ipairs(ativoRefreshers) do f() end
end

local function emoteAtivo(nome)
	if nome == "Apontar" then return apontarCamera end
	if nome == "Ragdoll" then return Ragdoll.isOn() end
	if nome == "Pegar" then return Pegar.ativo == true end
	if nome == "Kamehameha" then return KAME.habilidade ~= nil and KAME.habilidade.ativo == true end
	if nome == "Teleporte" then return TELE.habilidade ~= nil and TELE.habilidade.ativo == true end
	if nome == "Lapse Azul" or nome == "Vazio Roxo" then return KAME.GOJO ~= nil and KAME.GOJO.ativo(nome) end
	if EMOTES_TOGGLE[nome] then return currentEmote == nome and emoteTimer > 0 end
	return currentEmote == nome and (emoteTimer > 0 or freezeEmote)
end

local function tocarEmote(nome, direto)
	local def = EMOTE_POR_NOME[nome]
	if def and def.cat == "Extra" and not liberadoExtra() then return end
	if nome == "Kamehameha" and not direto then
		local h = KAME.habilidade
		if h and h.alternar then h.alternar() end
		refreshAtivos()
		return
	end
	if nome == "Teleporte" and not direto then
		local h = TELE.habilidade
		if h and h.alternar then h.alternar() end
		refreshAtivos()
		return
	end
	if (nome == "Lapse Azul" or nome == "Vazio Roxo") and not direto then
		if KAME.GOJO then KAME.GOJO.alternar(nome) end
		refreshAtivos()
		return
	end
	if nome == "Pegar" then
		if Pegar.ativo then Pegar.soltar() else Pegar.pegar() end
		refreshAtivos()
		return
	end
	if nome == "Ragdoll" then
		local querLigar = not Ragdoll.isOn()
		local emoteAntes = currentEmote
		currentEmote = nil
		emoteTimer = 0
		relaxTempo = 0
		task.spawn(function()
			if querLigar and emoteAntes ~= nil then

				RunService.RenderStepped:Wait()
				RunService.RenderStepped:Wait()
			end
			Ragdoll.set(querLigar)
		end)
		refreshAtivos()
		return
	end
	if Ragdoll.isOn() and (EMOTES_CORPO[nome] or EMOTES_IMOVEIS[nome]) then
		return
	end
	if nome == "Apontar" then
		apontarCamera = not apontarCamera
		if apontarCamera then
			currentEmote = nil
			emoteTimer = 0
			relaxTempo = 0
		end
	elseif EMOTES_TOGGLE[nome] then

		if currentEmote == nome and emoteTimer > 0 then
			currentEmote = nil
			emoteTimer = 0
			relaxTempo = 0
		else
			if nome ~= "Relaxar" then relaxTempo = 0 end
			currentEmote = nome
			emoteTimer = math.huge
			if nome == "Relaxar" then relaxTempo = 0 end
		end
	else
		if nome == "Kamehameha" and currentEmote == nome and emoteTimer > 0 then return end
		if nome == "Super Saiyajin" and currentEmote == nome and emoteTimer > 0 then
			currentEmote = nil
			emoteTimer = 0
			relaxTempo = 0
			refreshAtivos()
			return
		end
		if nome ~= "Relaxar" then relaxTempo = 0 end
		currentEmote = nome
		emoteTimer = (nome == "Kamehameha") and KAME.ciclo or ((nome == "Super Saiyajin") and ((defaultEmotes[nome].duracao or 9.5) + 0.5) or emoteDuration)
		if nome == "Relaxar" then relaxTempo = 0 end
	end
	refreshAtivos()
end

Ragdoll.onChange = refreshAtivos
Ragdoll.blocked = function() return currentEmote ~= nil and EMOTES_CORPO[currentEmote] == true end
Ragdoll.request = function() tocarEmote("Ragdoll") end

-- ============================================================================
-- OCULTAR / MOSTRAR ACESSÓRIOS DO SEU BONECO  (KAME.ACC)
-- Igual ao "itensVis" dos itens do emote, só que para os acessórios REAIS do seu avatar.
-- É só visual local (só você vê). Guarda o valor original e devolve certinho.
--
--   KAME.ACC.ocultar()                                -- some TODOS os acessórios
--   KAME.ACC.ocultar({ tipos = { Hair = true } })     -- só cabelo
--   KAME.ACC.ocultar({ tipos = { Hair = true, Hat = true } })
--   KAME.ACC.ocultar({ nomes = { "Cabelo", "Boné" } }) -- por nome (contém o texto)
--   KAME.ACC.ocultar("NomeDoAcessorio")               -- um só, por nome
--   KAME.ACC.mostrar()                                -- tudo volta
--   KAME.ACC.mostrar({ tipos = { Hair = true } })     -- só volta o cabelo
--   KAME.ACC.listar()                                 -- lista os acessórios do boneco
-- Também disponível no executor: getgenv().EMOTEZ_ACC
-- ============================================================================
KAME.ACC = (function()
	local A = { guardados = {} }

	local function char() return LocalPlayer.Character end

	local function casa(acc, filtro)
		if filtro == nil or filtro == true then return true end
		if type(filtro) == "string" then filtro = { nomes = { filtro } } end
		if type(filtro) ~= "table" then return false end
		if filtro.todos == true then return true end
		if filtro.tipos then
			local ok, tipo = pcall(function() return acc.AccessoryType.Name end)
			if ok and filtro.tipos[tipo] then return true end
		end
		if filtro.nomes then
			local n = string.lower(acc.Name)
			for _, nome in ipairs(filtro.nomes) do
				if string.find(n, string.lower(nome), 1, true) then return true end
			end
		end
		return false
	end

	function A.listar(filtro)
		local r, c = {}, char()
		if not c then return r end
		for _, a in ipairs(c:GetChildren()) do
			if a:IsA("Accessory") and casa(a, filtro) then r[#r + 1] = a end
		end
		return r
	end

	local function esconder(d)
		if A.guardados[d] then return end
		if d:IsA("BasePart") then
			A.guardados[d] = { prop = "Transparency", valor = d.Transparency }
			d.Transparency = 1
		elseif d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") or d:IsA("Fire")
			or d:IsA("Smoke") or d:IsA("Sparkles") or d:IsA("Light") then
			A.guardados[d] = { prop = "Enabled", valor = d.Enabled }
			d.Enabled = false
		end
	end

	-- retorna quantos acessórios foram ocultados
	function A.ocultar(filtro)
		local n = 0
		for _, acc in ipairs(A.listar(filtro)) do
			for _, d in ipairs(acc:GetDescendants()) do esconder(d) end
			n = n + 1
		end
		return n
	end

	-- sem filtro: devolve tudo que foi ocultado
	function A.mostrar(filtro)
		for d, g in pairs(A.guardados) do
			local acc = d:FindFirstAncestorOfClass("Accessory")
			if filtro == nil or (acc and casa(acc, filtro)) then
				if d.Parent then pcall(function() d[g.prop] = g.valor end) end
				A.guardados[d] = nil
			end
		end
	end

	function A.escondido()
		return next(A.guardados) ~= nil
	end

	return A
end)()

do
	local e = (getgenv and getgenv()) or _G
	e.EMOTEZ_ACC = KAME.ACC
end

-- ============================================================================
-- TRANSFORMAÇÃO DO GOKU (Super Saiyajin)  (KAME.GOKU)
-- Dispara sozinho quando o emote "Super Saiyajin" começa e desfaz quando ele acaba:
--   * tensão: faíscas e luz crescendo enquanto o boneco treme
--   * no grito (T_FLASH): flash branco, anel de choque, som, aura dourada,
--     OCULTA os acessórios definidos em CONFIG.OCULTAR (cabelo preto) e mostra o cabelo dourado
--   * no fim do emote: some o cabelo dourado/aura e os acessórios do boneco REAPARECEM
-- ============================================================================
KAME.GOKU = (function()
	local G = {}
	local RunService = game:GetService("RunService")
	local TweenService = game:GetService("TweenService")
	local Debris = game:GetService("Debris")
	local NOME = "Super Saiyajin"

	local CONFIG = {
		T_FLASH = 4.4,                               -- segundos desde o início até o grito
		COR = Color3.fromRGB(255, 214, 64),          -- dourado do cabelo e da aura
		COR_CLARA = Color3.fromRGB(255, 244, 170),   -- faíscas da tensão
		OCULTAR = { tipos = { Hair = true } },       -- o que some do SEU boneco no grito
		-- ex.: OCULTAR = { tipos = { Hair = true, Hat = true } }
		-- ex.: OCULTAR = { nomes = { "Cabelo preto" } }   |   OCULTAR = true (tudo)
		CABELO_ID = nil,                             -- id de um acessório de cabelo dourado do catálogo (opcional)
		-- se CABELO_ID for nil, o cabelo dourado é montado com espinhos neon
		VOLUME = 1,
	}
	G.CONFIG = CONFIG

	local ativo, transformou, inicio = false, false, 0
	local fx = nil

	local function tw(obj, tempo, props)
		local t = TweenService:Create(obj, TweenInfo.new(tempo, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
		t:Play()
		return t
	end

	local function partes()
		local c = LocalPlayer.Character
		if not c then return nil end
		return c, c:FindFirstChild("HumanoidRootPart"), c:FindFirstChild("Head"), c:FindFirstChildOfClass("Humanoid")
	end

	local function emissor(pai, cor, taxa)
		local e = Instance.new("ParticleEmitter")
		e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		e.Color = ColorSequence.new(cor)
		e.LightEmission = 1
		e.Lifetime = NumberRange.new(0.6, 1.2)
		e.Rate = taxa
		e.Speed = NumberRange.new(4, 10)
		e.SpreadAngle = Vector2.new(25, 25)
		e.EmissionDirection = Enum.NormalId.Top
		e.Acceleration = Vector3.new(0, 10, 0)
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.1), NumberSequenceKeypoint.new(1, 0) })
		e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
		pcall(function() e.Shape = Enum.ParticleEmitterShape.Box end)
		e.Parent = pai
		return e
	end

	-- espinhos: x, z, altura, largura, inclinação X (+ = pra trás), inclinação Z (+ = pra esquerda)
	local ESPINHOS = {
		{ 0, -0.05, 1.9, 0.75, 12, 0 },
		{ -0.5, -0.05, 1.5, 0.6, 8, 16 },
		{ 0.5, -0.05, 1.5, 0.6, 8, -16 },
		{ -0.85, 0, 1.1, 0.5, 4, 34 },
		{ 0.85, 0, 1.1, 0.5, 4, -34 },
		{ -0.3, -0.4, 1.0, 0.45, -26, 8 },
		{ 0.3, -0.4, 1.0, 0.45, -26, -8 },
		{ 0, -0.45, 0.8, 0.4, -32, 0 },
		{ 0, 0.4, 1.4, 0.6, 40, 0 },
	}
	local CAMADAS = { 1, 0.62, 0.28 } -- cada espinho = 3 blocos empilhados afinando

	local function criarCabelo(head, pasta)
		local lista = {}
		for _, sp in ipairs(ESPINHOS) do
			local x, z, h, w, ix, iz = sp[1], sp[2], sp[3], sp[4], sp[5], sp[6]
			local base = head.CFrame * CFrame.new(x, 0.45, z) * CFrame.Angles(math.rad(ix), 0, math.rad(iz))
			for k = 1, #CAMADAS do
				local f = CAMADAS[k]
				local p = Instance.new("Part")
				p.Size = Vector3.new(w * f, h / #CAMADAS, w * f * 0.8)
				p.Material = Enum.Material.Neon
				p.Color = CONFIG.COR
				p.Transparency = 1
				p.CanCollide = false
				p.CanQuery = false
				p.CanTouch = false
				p.Massless = true
				p.CFrame = base * CFrame.new(0, (k - 0.5) * h / #CAMADAS, 0)
				p.Parent = pasta
				local wd = Instance.new("WeldConstraint")
				wd.Part0 = head
				wd.Part1 = p
				wd.Parent = p
				tw(p, 0.25, { Transparency = 0 })
				lista[#lista + 1] = p
			end
		end
		return lista
	end

	local function flash()
		local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
		if not pg then return end
		local gui = Instance.new("ScreenGui")
		gui.Name = "SSJ_Flash"
		gui.IgnoreGuiInset = true
		gui.ResetOnSpawn = false
		gui.DisplayOrder = 50
		local f = Instance.new("Frame")
		f.Size = UDim2.fromScale(1, 1)
		f.BackgroundColor3 = Color3.fromRGB(255, 246, 200)
		f.BackgroundTransparency = 0.15
		f.BorderSizePixel = 0
		f.Parent = gui
		gui.Parent = pg
		tw(f, 0.9, { BackgroundTransparency = 1 })
		Debris:AddItem(gui, 1.2)
	end

	local function anel(root, pasta)
		local p = Instance.new("Part")
		p.Shape = Enum.PartType.Cylinder
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Material = Enum.Material.Neon
		p.Color = CONFIG.COR
		p.Transparency = 0.2
		p.Size = Vector3.new(0.3, 4, 4)
		p.CFrame = CFrame.new(root.Position - Vector3.new(0, 2.9, 0)) * CFrame.Angles(0, 0, math.rad(90))
		p.Parent = pasta
		tw(p, 0.7, { Size = Vector3.new(0.3, 46, 46), Transparency = 1 })
	end

	local function som(root)
		local s = Instance.new("Sound")
		s.SoundId = "rbxasset://sounds/impact_water.mp3"
		s.PlaybackSpeed = 0.45
		s.Volume = CONFIG.VOLUME
		s.Parent = root
		s:Play()
		Debris:AddItem(s, 4)
	end

	local function iniciarFx()
		local c, root, head, hum = partes()
		if not root then return end
		local pasta = Instance.new("Folder")
		pasta.Name = "SSJ_VFX"
		pasta.Parent = workspace
		local luz = Instance.new("PointLight")
		luz.Color = CONFIG.COR
		luz.Range = 18
		luz.Brightness = 0
		luz.Parent = root
		fx = { pasta = pasta, c = c, root = root, head = head, hum = hum, luz = luz, faiscas = emissor(root, CONFIG.COR_CLARA, 10) }
		if CONFIG.CABELO_ID then
			task.spawn(function()
				local ok, r = pcall(function() return game:GetObjects("rbxassetid://" .. tostring(CONFIG.CABELO_ID)) end)
				if not (ok and type(r) == "table" and fx and fx.pasta == pasta) then return end
				for _, o in ipairs(r) do
					local a = o:IsA("Accessory") and o or o:FindFirstChildWhichIsA("Accessory", true)
					if a then fx.hairObj = a break end
				end
			end)
		end
	end

	local function transformar()
		transformou = true
		if not fx or not fx.root then return end
		local c, root, head, hum = fx.c, fx.root, fx.head, fx.hum
		-- 1) some os acessórios do seu boneco que precisam sumir (cabelo preto)
		KAME.ACC.ocultar(CONFIG.OCULTAR)
		-- 2) cabelo dourado (acessório por ID, ou espinhos neon)
		local usouId = false
		if fx.hairObj and hum then
			local ok = pcall(function()
				local cp = fx.hairObj:Clone()
				hum:AddAccessory(cp)
				fx.hairAcc = cp
			end)
			usouId = ok and fx.hairAcc ~= nil
		end
		if not usouId and head then fx.espinhos = criarCabelo(head, fx.pasta) end
		-- 3) aura dourada
		local br = Instance.new("Highlight")
		br.Adornee = c
		br.FillColor = CONFIG.COR
		br.OutlineColor = CONFIG.COR
		br.FillTransparency = 0.82
		br.OutlineTransparency = 0.25
		br.DepthMode = Enum.HighlightDepthMode.Occluded
		br.Parent = fx.pasta
		fx.brilho = br
		if fx.faiscas then
			fx.faiscas.Color = ColorSequence.new(CONFIG.COR)
			fx.faiscas.Rate = 60
			pcall(function() fx.faiscas:Emit(60) end)
		end
		flash()
		anel(root, fx.pasta)
		som(root)
	end

	local function terminar()
		ativo, transformou = false, false
		KAME.ACC.mostrar() -- os acessórios do boneco REAPARECEM
		local f = fx
		fx = nil
		if not f then return end
		pcall(function() if f.hairAcc then f.hairAcc:Destroy() end end)
		pcall(function() if f.luz then f.luz:Destroy() end end)
		pcall(function()
			if f.faiscas then
				f.faiscas.Enabled = false
				Debris:AddItem(f.faiscas, 1.5)
			end
		end)
		if f.espinhos then
			for _, p in ipairs(f.espinhos) do pcall(tw, p, 0.3, { Transparency = 1 }) end
		end
		if f.brilho then pcall(tw, f.brilho, 0.3, { FillTransparency = 1, OutlineTransparency = 1 }) end
		if f.pasta then Debris:AddItem(f.pasta, 1) end
	end

	local function atualizar(t)
		if not fx then return end
		if not transformou then
			local u = math.clamp(t / CONFIG.T_FLASH, 0, 1)
			if fx.faiscas then fx.faiscas.Rate = 10 + 30 * u end
			if fx.luz then fx.luz.Brightness = 2 * u end
			if t >= CONFIG.T_FLASH then transformar() end
		else
			local k = math.sin((t - CONFIG.T_FLASH) * 16)
			if fx.brilho then fx.brilho.FillTransparency = 0.82 + 0.06 * k end
			if fx.luz then fx.luz.Brightness = 3 + 0.8 * k end
		end
	end

	local e = (getgenv and getgenv()) or _G
	if e.__SSJCleanup then pcall(e.__SSJCleanup) end

	local conn = RunService.Heartbeat:Connect(function()
		local tocando = currentEmote == NOME and (emoteTimer > 0 or freezeEmote)
		if tocando and not ativo then
			ativo, transformou, inicio = true, false, os.clock()
			iniciarFx()
		elseif not tocando and ativo then
			terminar()
		end
		if ativo then atualizar(os.clock() - inicio) end
	end)
	local connChar = LocalPlayer.CharacterAdded:Connect(function()
		if ativo then terminar() end
		table.clear(KAME.ACC.guardados)
	end)

	e.__SSJCleanup = function()
		pcall(terminar)
		pcall(function() conn:Disconnect() end)
		pcall(function() connChar:Disconnect() end)
	end

	G.ocultarAcessorios = KAME.ACC.ocultar
	G.mostrarAcessorios = KAME.ACC.mostrar
	return G
end)()

local function toggleFav(nome)
	if favSet[nome] then
		favSet[nome] = nil
		local i = table.find(favList, nome)
		if i then table.remove(favList, i) end
	else
		favSet[nome] = true
		table.insert(favList, nome)
	end
	KAME.SAVE.salvar("favoritos", function() return { favoritos = favList } end)
	for _, f in ipairs(favRefreshers) do f() end
end

local toggleMenu
local abrirPainelDev
local configPreviewDev = false
if KAME.SAVE.dados.config and KAME.SAVE.dados.config.previewDev == true then configPreviewDev = true end
if KAME.LOCO and KAME.SAVE.dados.config and KAME.SAVE.dados.config.locomocao == true then KAME.LOCO.ativo = true end
KAME.SAVE.provedorConfig = function()
	return {
		previewDev = configPreviewDev,
		locomocao = KAME.LOCO ~= nil and KAME.LOCO.ativo == true,
		idioma = KAME.I18N and KAME.I18N.lang or "pt",
		maosOff = KAME.maosOff == true,
		kamehameha = KAME.habilidade ~= nil and KAME.habilidade.ativo == true,
		teleporte = TELE.habilidade ~= nil and TELE.habilidade.ativo == true,
		lapseAzul = KAME.GOJO ~= nil and KAME.GOJO.ativo("Lapse Azul") == true,
		vazioRoxo = KAME.GOJO ~= nil and KAME.GOJO.ativo("Vazio Roxo") == true,
	}
end
local aoMudarPreviewDev
do
local MENU_W, MENU_H = 480, 320
local menuAberto = false
local catAtual = "Todos"
local CATEGORIAS = { "Todos", "Favoritos", "Clone", "Habilidades", "Extra" }

local Menu = new("CanvasGroup", {
	Name = "EmoteMenu", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(MENU_W, MENU_H), BackgroundColor3 = T.bg, GroupTransparency = 1,
	Visible = false, Parent = MainGui,
}, { round(18), outline(T.stroke, 1, 0.1) })
local menuScale = new("UIScale", { Parent = Menu })
ajustarEscala(menuScale, MENU_W, MENU_H)

btn({
	Text = "Emotes", Font = F.GothamBold, TextSize = 17, TextColor3 = T.text, TextXAlignment = LEFT,
	BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 10), Size = UDim2.fromOffset(80, 22), Parent = Menu,
}).MouseButton1Click:Connect(function() if abrirPainelDev then abrirPainelDev() end end)
txt({ Text = "Passe o mouse para ver o preview", TextSize = 10, TextColor3 = T.dim, Position = UDim2.fromOffset(16, 32), Size = UDim2.fromOffset(300, 14), Parent = Menu })

local closeMenuBtn = btn({
	Text = "", TextSize = 13, TextColor3 = T.sub, Size = UDim2.fromOffset(26, 26), Position = UDim2.new(1, -38, 0, 10), Parent = Menu,
}, { round(13) })
hoverFX(closeMenuBtn, T.surface2, T.surface3)
T.Icones.centro(closeMenuBtn, "_fechar", 14, 2)

local configBtn = btn({
	Text = "", TextSize = 15, TextColor3 = T.sub, Size = UDim2.fromOffset(26, 26), Position = UDim2.new(1, -70, 0, 10), Parent = Menu,
}, { round(13) })
hoverFX(configBtn, T.surface2, T.surface3)
T.Icones.criar("_gear", configBtn, 18, { Position = UDim2.fromOffset(4, 4) })

local configOverlay = frame({
	BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, Size = UDim2.fromScale(1, 1),
	Visible = false, ZIndex = 60, Active = true, Parent = Menu,
}, { round(18) })
local configCard = frame({
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(300, 304),
	BackgroundColor3 = T.surface, ZIndex = 61, Parent = configOverlay,
}, { round(14), outline(T.stroke, 1, 0.2) })
txt({ Text = "Configurações", Font = F.GothamBold, TextSize = 14, Position = UDim2.fromOffset(16, 12), Size = UDim2.new(1, -60, 0, 18), ZIndex = 62, Parent = configCard })
local configClose = btn({
	Text = "", TextSize = 12, TextColor3 = T.sub, Size = UDim2.fromOffset(24, 24), Position = UDim2.new(1, -36, 0, 10), ZIndex = 62, Parent = configCard,
}, { round(12) })
hoverFX(configClose, T.surface2, T.surface3)
T.Icones.centro(configClose, "_fechar", 12, 63)

local cfgRow = frame({
	BackgroundColor3 = T.surface2, Position = UDim2.fromOffset(12, 44), Size = UDim2.new(1, -24, 0, 56), ZIndex = 62, Parent = configCard,
}, { round(10) })
txt({ Text = "Preview do PainelDeAnimação", Font = F.GothamMedium, TextSize = 12, Position = UDim2.fromOffset(12, 9), Size = UDim2.new(1, -76, 0, 16), ZIndex = 63, Parent = cfgRow })
txt({ Text = "mostra o boneco ao editar emotes", TextSize = 10, TextColor3 = T.dim, Position = UDim2.fromOffset(12, 28), Size = UDim2.new(1, -76, 0, 14), ZIndex = 63, Parent = cfgRow })
local cfgSwitch = btn({
	BackgroundColor3 = T.surface3, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(40, 22), ZIndex = 63, Parent = cfgRow,
}, { round(11) })
local cfgKnob = frame({
	BackgroundColor3 = Color3.new(1, 1, 1), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0), Size = UDim2.fromOffset(16, 16), ZIndex = 64, Parent = cfgSwitch,
}, { round(8) })

local function pintarSwitch()
	local on = configPreviewDev
	tw(cfgSwitch, 0.12, { BackgroundColor3 = on and T.ok or T.surface3 })
	tw(cfgKnob, 0.12, { Position = UDim2.new(0, on and 21 or 3, 0.5, 0) })
end
pintarSwitch()

cfgSwitch.MouseButton1Click:Connect(function()
	configPreviewDev = not configPreviewDev
	KAME.SAVE.salvarConfig()
	pintarSwitch()
	if aoMudarPreviewDev then aoMudarPreviewDev(configPreviewDev) end
end)
local cfgRowLoco = frame({
	BackgroundColor3 = T.surface2, Position = UDim2.fromOffset(12, 108), Size = UDim2.new(1, -24, 0, 56), ZIndex = 62, Parent = configCard,
}, { round(10) })
txt({ Text = "Animações de movimento", Font = F.GothamMedium, TextSize = 12, Position = UDim2.fromOffset(12, 9), Size = UDim2.new(1, -76, 0, 16), ZIndex = 63, Parent = cfgRowLoco })
txt({ Text = "idle, andar, correr, pulo, queda, escalar, nadar", TextSize = 10, TextColor3 = T.dim, Position = UDim2.fromOffset(12, 28), Size = UDim2.new(1, -76, 0, 14), ZIndex = 63, Parent = cfgRowLoco })
local locoSwitch = btn({
	BackgroundColor3 = T.surface3, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(40, 22), ZIndex = 63, Parent = cfgRowLoco,
}, { round(11) })
local locoKnob = frame({
	BackgroundColor3 = Color3.new(1, 1, 1), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0), Size = UDim2.fromOffset(16, 16), ZIndex = 64, Parent = locoSwitch,
}, { round(8) })
local function pintarLoco()
	local on = KAME.LOCO ~= nil and KAME.LOCO.ativo == true
	tw(locoSwitch, 0.12, { BackgroundColor3 = on and T.ok or T.surface3 })
	tw(locoKnob, 0.12, { Position = UDim2.new(0, on and 21 or 3, 0.5, 0) })
end
pintarLoco()
locoSwitch.MouseButton1Click:Connect(function()
	if not KAME.LOCO then return end
	KAME.LOCO.ativo = not KAME.LOCO.ativo
	KAME.LOCO.nome = nil
	KAME.SAVE.salvarConfig()
	pintarLoco()
end)


;(function()
	local L = KAME.I18N or {}
	KAME.I18N = L
	local cfgSalva = KAME.SAVE.dados.config
	L.lang = (type(cfgSalva) == "table" and cfgSalva.idioma == "en") and "en" or "pt"
	KAME.maosOff = type(cfgSalva) == "table" and cfgSalva.maosOff == true
	L.dict = {
		["Emotes"] = "Emotes",
		["Passe o mouse para ver o preview"] = "Hover to see the preview",
		["Configurações"] = "Settings",
		["Preview do PainelDeAnimação"] = "Animation Panel preview",
		["mostra o boneco ao editar emotes"] = "shows the dummy while editing emotes",
		["Animações de movimento"] = "Movement animations",
		["idle, andar, correr, pulo, queda, escalar, nadar"] = "idle, walk, run, jump, fall, climb, swim",
		["Todos"] = "All",
		["Favoritos"] = "Favorites",
		["Habilidades"] = "Abilities",
		["Nenhum favorito ainda.\nToque na estrela de um emote para fixar."] = "No favorites yet.\nTap an emote's star to pin it.",
		["Nenhum item neste emote ainda.\nAdicione um acima para abrir a toolbox."] = "No items in this emote yet.\nAdd one above to open the toolbox.",
		["Nenhum clone ainda.\nDigite um usuário (ou deixe vazio) e toque em Criar."] = "No clones yet.\nType a username (or leave empty) and tap Create.",
		["O clone aparece só pra você. Skin de outro jogador funciona mesmo fora do servidor."] = "The clone only appears for you. Another player's skin works even outside the server.",
		["Neste keyframe: VISÍVEL"] = "In this keyframe: VISIBLE",
		["Neste keyframe: OCULTO"] = "In this keyframe: HIDDEN",
		["Edite no animador e toque em Exportar pra me mandar. Liga/desliga na engrenagem do menu de emotes."] = "Edit in the animator and tap Export to send it to me. Toggle it in the emote menu gear.",
		["Selecione tudo e copie. Cole dentro de defaultEmotes.\nDedo: {base, ponta} ou {base, ponta, rotX, rotY, rotZ, posX, posY, posZ}"] = "Select all and copy. Paste inside defaultEmotes.\nFinger: {base, tip} or {base, tip, rotX, rotY, rotZ, posX, posY, posZ}",
		["Acessório e Roupa: ID do catálogo (precisa de executor com GetObjects). Mesh: MeshId, e TextureId se quiser textura. Os Exportar já levam os itens."] = "Accessory and Clothing: catalog ID (needs an executor with GetObjects). Mesh: MeshId, plus TextureId if you want a texture. Exports already include the items.",
		["Cole o código da animação (o texto do Exportar: [\"Nome\"] = { ... }). Ele vira um emote aqui no DEV pra você ver e editar. O texto colado não é executado."] = "Paste the animation code (the Export text: [\"Name\"] = { ... }). It becomes an emote here in DEV so you can view and edit it. Pasted text is never executed.",
		["Importar animação (colar código)"] = "Import animation (paste code)",
		["Importar animação"] = "Import animation",
		["Animações do jogador"] = "Player animations",
		["Animar braço direito"] = "Animate right arm",
		["Animar braço esquerdo"] = "Animate left arm",
		["BRAÇO DIREITO"] = "RIGHT ARM",
		["BRAÇO ESQUERDO"] = "LEFT ARM",
		["CABEÇA"] = "HEAD",
		["Cabeça"] = "Head",
		["Braços"] = "Arms",
		["Braço D"] = "Arm R",
		["Braço E"] = "Arm L",
		["Mão direita"] = "Right hand",
		["Mão esquerda"] = "Left hand",
		["Mãos"] = "Hands",
		["Mãos ocupadas"] = "Hands busy",
		["Precisa das 2 mãos"] = "Needs both hands",
		["Controlar cabeça"] = "Control head",
		["Controlar pernas"] = "Control legs",
		["Controlar torso"] = "Control torso",
		["ATIVAÇÃO"] = "ACTIVATION",
		["Acessório"] = "Accessory",
		["Roupa"] = "Clothing",
		["Digite o número do ID."] = "Type the ID number.",
		["Distância"] = "Distance",
		["Emote não iniciou"] = "Emote did not start",
		["Esse usuário não existe"] = "That user doesn't exist",
		["Está preso"] = "Stuck",
		["Frente / trás"] = "Front / back",
		["ID do asset (número)"] = "Asset ID (number)",
		["Já existe um emote com esse nome."] = "An emote with that name already exists.",
		["MeshId (número)"] = "MeshId (number)",
		["Modelo R6 inválido"] = "Invalid R6 model",
		["Máx."] = "Max.",
		["Máximo de "] = "Maximum of ",
		["Médio"] = "Middle",
		["Mín."] = "Min.",
		["Não consegui copiar seu personagem"] = "Couldn't copy your character",
		["Não consegui ler o clipboard. Toque no campo e cole com Ctrl+V / segurar e colar."] = "Couldn't read the clipboard. Tap the field and paste with Ctrl+V / long-press and paste.",
		["Não deu pra criar o clone."] = "Couldn't create the clone.",
		["Olha só isso!"] = "Look at this!",
		["Preste atenção!"] = "Pay attention!",
		["Vou te mostrar!"] = "I'll show you!",
		["Hora do meu golpe!"] = "Time for my strike!",
		["POSIÇÃO DO BONECO"] = "DUMMY POSITION",
		["Pitch — frente / trás"] = "Pitch — forward / back",
		["Pitch — olhar cima / baixo"] = "Pitch — look up / down",
		["Yaw — para os lados"] = "Yaw — sideways",
		["Yaw — virar"] = "Yaw — turn",
		["Roll — girar"] = "Roll — spin",
		["Roll — inclinar"] = "Roll — tilt",
		["Posição"] = "Position",
		["Rotação"] = "Rotation",
		["Rápido"] = "Fast",
		["Seu personagem não está pronto"] = "Your character isn't ready",
		["Usuário não encontrado: usei a sua skin"] = "User not found: used your skin",
		["Zona clicável: corpo todo"] = "Clickable zone: whole body",
		["arraste para girar • pinça = zoom"] = "drag to rotate • pinch = zoom",
		["arraste para girar • scroll = zoom"] = "drag to rotate • scroll = zoom",
		["boiando na água"] = "floating on water",
		["cole o código da animação primeiro"] = "paste the animation code first",
		["código grande demais"] = "code too large",
		["emotes demais de uma vez (máximo 30)"] = "too many emotes at once (max 30)",
		["falhou: ID inválido, sem permissão ou executor sem GetObjects"] = "failed: invalid ID, no permission or executor without GetObjects",
		["não achei nenhuma animação nesse código"] = "no animation found in that code",
		["não encontrado neste servidor (servidor diferente?)"] = "not found on this server (different server?)",
		["número inválido"] = "invalid number",
		["número, ex: 24"] = "number, e.g. 24",
		["parte do corpo não encontrada"] = "body part not found",
		["roupa aplicada (textura 2D: sem posição/rotação/tamanho)"] = "clothing applied (2D texture: no position/rotation/size)",
		["vale desta key até a próxima"] = "applies from this key to the next",
		["Código inválido: "] = "Invalid code: ",
		["Abertura"] = "Opening",
		["ABERTURA DOS DEDOS"] = "FINGER SPREAD",
		["ABERT."] = "OPEN",
		["Abrir / fechar lado"] = "Open / close sides",
		["Adicionar"] = "Add",
		["Afastamento total"] = "Total spread",
		["Altura"] = "Height",
		["Anelar"] = "Ring",
		["Mindinho"] = "Pinky",
		["Polegar"] = "Thumb",
		["Indicador"] = "Index",
		["Meio"] = "Middle",
		["Apagar"] = "Delete",
		["Aplicado: toque em Key"] = "Applied: tap Key",
		["Arraste para mover"] = "Drag to move",
		["Ative a Dupla pra animar o boneco"] = "Enable Pair to animate the dummy",
		["BONECO"] = "DUMMY",
		["Boneco vazio: use Importar ou grave keys"] = "Empty dummy: use Import or record keys",
		["Cancelar"] = "Cancel",
		["Categoria Extra"] = "Extra category",
		["Cima / baixo"] = "Up / down",
		["Clone criado!"] = "Clone created!",
		["Clones removidos."] = "Clones removed.",
		["Colado do clipboard."] = "Pasted from clipboard.",
		["Colar"] = "Paste",
		["Convidando"] = "Inviting",
		["Copiado"] = "Copied",
		["Copiado!"] = "Copied!",
		["Copiar"] = "Copy",
		["Copiar do Eu (espelhado)"] = "Copy from Me (mirrored)",
		["Copiar do Eu (igual)"] = "Copy from Me (same)",
		["Copiar espelhado do outro"] = "Copy mirrored from the other",
		["Correr"] = "Run",
		["Andar"] = "Walk",
		["Criando clone..."] = "Creating clone...",
		["Criar"] = "Create",
		["DIREITA"] = "RIGHT",
		["ESQUERDA"] = "LEFT",
		["Dentro / fora"] = "In / out",
		["Desfazer"] = "Undo",
		["Digite a senha para liberar"] = "Type the password to unlock",
		["Digite um nome para o emote."] = "Type a name for the emote.",
		["Dobra"] = "Bend",
		["DOBRA"] = "BEND",
		["Dobrar extra"] = "Extra bend",
		["Duplicar"] = "Duplicate",
		["Dupla"] = "Pair",
		["Editando: Boneco"] = "Editing: Dummy",
		["Editando: Eu"] = "Editing: Me",
		["Em emote"] = "In emote",
		["Em ragdoll"] = "In ragdoll",
		["Emote do clone"] = "Clone emote",
		["Emote: nenhum"] = "Emote: none",
		["Entrar"] = "Enter",
		["Entre dedos"] = "Between fingers",
		["Escala"] = "Scale",
		["Escolha o emote"] = "Choose the emote",
		["Espelhar"] = "Mirror",
		["Exportar"] = "Export",
		["Exportar pose"] = "Export pose",
		["Fala"] = "Speech",
		["Fechar"] = "Close",
		["Girar no eixo"] = "Spin on axis",
		["Giro (°)"] = "Turn (°)",
		["IMPORTAR NO BONECO"] = "IMPORT INTO DUMMY",
		["Igualar X"] = "Match X",
		["Importada"] = "Imported",
		["Importar"] = "Import",
		["Inverter X"] = "Flip X",
		["Inverter Y"] = "Flip Y",
		["Inverter Z"] = "Flip Z",
		["Itens"] = "Items",
		["Jogador: "] = "Player: ",
		["Largura"] = "Width",
		["Lado"] = "Side",
		["Lento"] = "Slow",
		["Libere os emotes Extra"] = "Unlock the Extra emotes",
		["Limite de "] = "Limit of ",
		["Mover"] = "Move",
		["Muito pesado"] = "Too heavy",
		["Nada perto"] = "Nothing nearby",
		["Nenhum"] = "None",
		["PARTES ANIMADAS"] = "ANIMATED PARTS",
		["PERNA DIREITA"] = "RIGHT LEG",
		["PERNA ESQUERDA"] = "LEFT LEG",
		["Painel de velocidade: LIGADO"] = "Speed panel: ON",
		["Painel de velocidade: desligado"] = "Speed panel: off",
		["Parado"] = "Still",
		["Parar"] = "Stop",
		["Parceiro"] = "Partner",
		["Parte do corpo"] = "Body part",
		["Perdeu o objeto"] = "Lost the object",
		["Perna D"] = "Leg R",
		["Perna E"] = "Leg L",
		["Pernas"] = "Legs",
		["Profundidade"] = "Depth",
		["Proporcional (os 3 eixos juntos)"] = "Proportional (all 3 axes together)",
		["Punho / ponta"] = "Fist / tip",
		["Raio"] = "Radius",
		["Remover"] = "Remove",
		["Remover todos"] = "Remove all",
		["Resetar"] = "Reset",
		["SOLTAR"] = "RELEASE",
		["✕  Sair da dupla"] = "✕  Leave pair",
		["Sem alvo"] = "No target",
		["Senha"] = "Password",
		["Senha incorreta"] = "Wrong password",
		["Sentido"] = "Direction",
		["Sim"] = "Yes",
		["Skin de quem? (vazio = a minha)"] = "Whose skin? (empty = mine)",
		["Suave"] = "Smooth",
		["Sugado"] = "Sucked in",
		["Tamanho"] = "Size",
		["Tempo"] = "Time",
		["Textura"] = "Texture",
		["TextureId (opcional)"] = "TextureId (optional)",
		["Toque onde quer ir"] = "Tap where you want to go",
		["Touch TP: LIGADO"] = "Touch TP: ON",
		["Touch TP: desligado"] = "Touch TP: off",
		["Trava"] = "Lock",
		["Trocar lados"] = "Swap sides",
		["VELOCIDADE"] = "SPEED",
		["Vel"] = "Speed",
		["Zerar"] = "Zero",
		["buscar emote"] = "search emote",
		["carregando…"] = "loading…",
		["minha skin"] = "my skin",
		["nome (opcional)"] = "name (optional)",
		["nome do novo emote"] = "new emote name",
		["nome vazio"] = "empty name",
		["Seguir"] = "Follow",
		["Teleporte ativado"] = "Teleport enabled",
		["Teleporte desativado"] = "Teleport disabled",
		["Teleporte cancelado"] = "Teleport cancelled",
		["Kamehameha ativado"] = "Kamehameha enabled",
		["Kamehameha desativado"] = "Kamehameha disabled",
		["Clone"] = "Clone",
		["Mãos do script"] = "Script hands",
		["esconde os dedos e a palma do script"] = "hides the script's fingers and palm",
		["português ou inglês no script todo"] = "Portuguese or English for the whole script",
	}
	L.frag = {
		{ "^Máximo de ", "Maximum of " }, { "^Limite de ", "Limit of " }, { "^Jogador: ", "Player: " },
		{ "^Zona clicável: raio ", "Clickable zone: radius " }, { "^Código inválido: ", "Invalid code: " },
		{ "^Boneco de ", "Dummy from " }, { "^Vel ", "Speed " }, { " ativado$", " enabled" }, { " desativado$", " disabled" },
		{ "Resetar ", "Reset " }, { "mãos e dedos$", "hands and fingers" }, { "braços$", "arms" }, { "cabeça$", "head" },
		{ "^DEDO ", "FINGER " }, { "^ADICIONAR ITEM", "ADD ITEM" },
	}
	local function mk() return setmetatable({}, { __mode = "k" }) end
	L.orig = { Text = mk(), PlaceholderText = mk() }
	L.traz = { Text = mk(), PlaceholderText = mk() }
	L.visto = mk()
	L.ocupado = false

	function L.traduzir(s)
		local e = L.dict[s]
		if e then return e end
		local r = s
		for _, p in ipairs(L.frag) do r = r:gsub(p[1], p[2]) end
		return r
	end

	function L.aplicar(o, prop)
		if L.ocupado then return end
		local t = o[prop]
		if L.orig[prop][o] ~= nil and t == L.traz[prop][o] then return end
		L.orig[prop][o] = t
		L.traz[prop][o] = nil
		if L.lang == "en" and t ~= "" then
			local en = L.traduzir(t)
			if en ~= t then
				L.traz[prop][o] = en
				L.ocupado = true
				o[prop] = en
				L.ocupado = false
			end
		end
	end

	function L.reaplicar(o, prop)
		local pt = L.orig[prop][o]
		if pt == nil then return end
		local out = pt
		if L.lang == "en" and pt ~= "" then out = L.traduzir(pt) end
		L.traz[prop][o] = (out ~= pt) and out or nil
		if o[prop] ~= out then
			L.ocupado = true
			o[prop] = out
			L.ocupado = false
		end
	end

	function L.vigiar(o)
		if L.visto[o] then return end
		if not (o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox")) then return end
		L.visto[o] = true
		o:GetPropertyChangedSignal("Text"):Connect(function() L.aplicar(o, "Text") end)
		L.aplicar(o, "Text")
		if o:IsA("TextBox") then
			o:GetPropertyChangedSignal("PlaceholderText"):Connect(function() L.aplicar(o, "PlaceholderText") end)
			L.aplicar(o, "PlaceholderText")
		end
	end

	local rowLang = frame({
		BackgroundColor3 = T.surface2, Position = UDim2.fromOffset(12, 172), Size = UDim2.new(1, -24, 0, 56), ZIndex = 62, Parent = configCard,
	}, { round(10) })
	txt({ Text = "Idioma / Language", Font = F.GothamMedium, TextSize = 12, Position = UDim2.fromOffset(12, 9), Size = UDim2.new(1, -110, 0, 16), ZIndex = 63, Parent = rowLang })
	txt({ Text = "português ou inglês no script todo", TextSize = 10, TextColor3 = T.dim, Position = UDim2.fromOffset(12, 28), Size = UDim2.new(1, -110, 0, 14), ZIndex = 63, Parent = rowLang })
	local langPT = btn({
		Text = "PT", Font = F.GothamBold, TextSize = 11, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -54, 0.5, 0),
		Size = UDim2.fromOffset(38, 24), ZIndex = 63, Parent = rowLang,
	}, { round(8) })
	local langEN = btn({
		Text = "EN", Font = F.GothamBold, TextSize = 11, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(38, 24), ZIndex = 63, Parent = rowLang,
	}, { round(8) })
	function L.pintar()
		local en = L.lang == "en"
		langPT.BackgroundColor3 = en and T.surface3 or T.accentSoft
		langPT.TextColor3 = en and T.dim or T.ok
		langEN.BackgroundColor3 = en and T.accentSoft or T.surface3
		langEN.TextColor3 = en and T.ok or T.dim
	end
	function L.definir(lang)
		if lang ~= "en" then lang = "pt" end
		L.lang = lang
		for _, o in ipairs(MainGui:GetDescendants()) do
			if L.visto[o] then
				L.reaplicar(o, "Text")
				if o:IsA("TextBox") then L.reaplicar(o, "PlaceholderText") end
			end
		end
		L.pintar()
		KAME.SAVE.salvarConfig()
	end
	langPT.MouseButton1Click:Connect(function() L.definir("pt") end)
	langEN.MouseButton1Click:Connect(function() L.definir("en") end)

	local rowMaos = frame({
		BackgroundColor3 = T.surface2, Position = UDim2.fromOffset(12, 236), Size = UDim2.new(1, -24, 0, 56), ZIndex = 62, Parent = configCard,
	}, { round(10) })
	txt({ Text = "Mãos do script", Font = F.GothamMedium, TextSize = 12, Position = UDim2.fromOffset(12, 9), Size = UDim2.new(1, -76, 0, 16), ZIndex = 63, Parent = rowMaos })
	txt({ Text = "esconde os dedos e a palma do script", TextSize = 10, TextColor3 = T.dim, Position = UDim2.fromOffset(12, 28), Size = UDim2.new(1, -76, 0, 14), ZIndex = 63, Parent = rowMaos })
	local maosSwitch = btn({
		BackgroundColor3 = T.surface3, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(40, 22), ZIndex = 63, Parent = rowMaos,
	}, { round(11) })
	local maosKnob = frame({
		BackgroundColor3 = Color3.new(1, 1, 1), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0), Size = UDim2.fromOffset(16, 16), ZIndex = 64, Parent = maosSwitch,
	}, { round(8) })

	local function aplicarMaos()
		local pasta = workspace:FindFirstChild("DynamicFingersFolder")
		if not pasta then return end
		local m = KAME.maosOff and 1 or 0
		for _, d in ipairs(pasta:GetDescendants()) do
			if d:IsA("BasePart") then
				if d.LocalTransparencyModifier ~= m then d.LocalTransparencyModifier = m end
			elseif KAME.maosOff and d:IsA("Trail") and d.Enabled then
				d.Enabled = false
			end
		end
	end
	KAME.aplicarMaos = aplicarMaos
	RunService.RenderStepped:Connect(function()
		if KAME.maosOff then aplicarMaos() end
	end)
	local function pintarMaos()
		local on = KAME.maosOff ~= true
		tw(maosSwitch, 0.12, { BackgroundColor3 = on and T.ok or T.surface3 })
		tw(maosKnob, 0.12, { Position = UDim2.new(0, on and 21 or 3, 0.5, 0) })
	end
	maosSwitch.MouseButton1Click:Connect(function()
		KAME.maosOff = not KAME.maosOff
		aplicarMaos()
		KAME.SAVE.salvarConfig()
		pintarMaos()
	end)
	pintarMaos()
	L.pintar()

	MainGui.DescendantAdded:Connect(L.vigiar)
	for _, o in ipairs(MainGui:GetDescendants()) do L.vigiar(o) end
end)()

configBtn.MouseButton1Click:Connect(function() configOverlay.Visible = not configOverlay.Visible end)
configClose.MouseButton1Click:Connect(function() configOverlay.Visible = false end)

local chipsBar = frame({ BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 54), Size = UDim2.new(1, -32, 0, 24), Parent = Menu }, {
	lista(6, Enum.FillDirection.Horizontal),
})
local chipRefs = {}

local GridScroll = new("ScrollingFrame", {
	BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(16, 88), Size = UDim2.new(0, 286, 1, -88 - 34),
	CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3,
	ScrollBarImageColor3 = T.stroke, Parent = Menu,
}, {
	new("UIGridLayout", { CellSize = UDim2.fromOffset(84, 88), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
	padding(2, 2, 6, 6),
})
local semFavLabel = txt({
	Text = "Nenhum favorito ainda.\nToque na estrela de um emote para fixar.", TextWrapped = true, TextSize = 12, TextColor3 = T.dim,
	TextXAlignment = CENTER, Position = UDim2.fromOffset(16, 120), Size = UDim2.fromOffset(286, 40), Visible = false, Parent = Menu,
})

local previewPane = frame({
	Position = UDim2.fromOffset(MENU_W - 16 - 150, 88), Size = UDim2.new(0, 150, 1, -88 - 34), Parent = Menu,
}, { round(14), outline(T.stroke, 1, 0.5) })
local previewVP = novoViewport({ Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -16, 0, 136), BackgroundColor3 = T.bg, Parent = previewPane })
local menuPreview = criarPreview(previewVP)
local previewNome = txt({ Text = "—", Font = F.GothamBold, TextSize = 14, Position = UDim2.fromOffset(40, 148), Size = UDim2.new(1, -50, 0, 18), Parent = previewPane })
local previewCat = txt({ Text = "", TextSize = 11, TextColor3 = T.dim, Position = UDim2.fromOffset(40, 166), Size = UDim2.new(1, -50, 0, 14), Parent = previewPane })

local clonePanel, atualizarClonePanel = (function()
	local function CS() return _G.__ClonesHands end

	local painel = frame({
		BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 88), Size = UDim2.new(1, -32, 1, -88 - 34),
		Visible = false, Parent = Menu,
	})

	local skinBox = new("TextBox", {
		BackgroundColor3 = T.surface2, BorderSizePixel = 0, Font = F.Gotham, TextSize = 12, TextColor3 = T.text,
		PlaceholderText = "Skin de quem? (vazio = a minha)", PlaceholderColor3 = T.dim,
		ClearTextOnFocus = false, Text = "", TextXAlignment = LEFT, ClipsDescendants = true,
		Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, -196, 0, 30), Parent = painel,
	}, { round(8), padding(10, 0, 10, 0), outline(T.stroke, 1, 0.5) })

	local criarBtn = btn({
		Text = "Criar", TextSize = 12, Font = F.GothamBold, BackgroundColor3 = T.accent, TextColor3 = Color3.new(1, 1, 1),
		Position = UDim2.new(1, -188, 0, 0), Size = UDim2.fromOffset(90, 30), Parent = painel,
	}, { round(8), padding(22, 0, 6, 0) })
	T.Icones.lado(criarBtn, "_mais", 14, 2, 18)
	hoverFX(criarBtn, T.accent, Color3.fromRGB(148, 134, 255))

	local removerTodosBtn = btn({
		Text = "Remover todos", TextSize = 11, TextColor3 = T.sub,
		Position = UDim2.new(1, -92, 0, 0), Size = UDim2.fromOffset(92, 30), Parent = painel,
	}, { round(8) })
	hoverFX(removerTodosBtn, T.surface2, T.surface3)

	local status = txt({
		Text = "O clone aparece só pra você. Skin de outro jogador funciona mesmo fora do servidor.",
		TextSize = 10, TextColor3 = T.dim, TextTruncate = Enum.TextTruncate.AtEnd,
		Position = UDim2.fromOffset(2, 34), Size = UDim2.new(1, -4, 0, 14), Parent = painel,
	})

	local listaFrame = new("ScrollingFrame", {
		BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(0, 54), Size = UDim2.new(1, 0, 1, -54),
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3,
		ScrollBarImageColor3 = T.stroke, Parent = painel,
	}, { lista(6), padding(0, 0, 6, 0) })

	local vazioLabel = txt({
		Text = "Nenhum clone ainda.\nDigite um usuário (ou deixe vazio) e toque em Criar.", TextWrapped = true,
		TextSize = 12, TextColor3 = T.dim, TextXAlignment = CENTER,
		Position = UDim2.fromOffset(0, 80), Size = UDim2.new(1, 0, 0, 40), Visible = false, Parent = painel,
	})

	local pickerOverlay = btn({
		BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.4, Size = UDim2.fromScale(1, 1),
		Visible = false, ZIndex = 20, Parent = painel,
	}, { round(10) })
	local pickerCard = frame({
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(230, 182),
		BackgroundColor3 = T.surface, ZIndex = 21, Active = true, Parent = pickerOverlay,
	}, { round(12), outline(T.stroke, 1, 0.3) })
	txt({
		Text = "Emote do clone", Font = F.GothamBold, TextSize = 13, Position = UDim2.fromOffset(14, 8),
		Size = UDim2.new(1, -28, 0, 18), ZIndex = 22, Parent = pickerCard,
	})
	local pickerLista = new("ScrollingFrame", {
		BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(8, 30), Size = UDim2.new(1, -16, 1, -38),
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3,
		ScrollBarImageColor3 = T.stroke, ZIndex = 22, Parent = pickerCard,
	}, { lista(3), padding(0, 0, 4, 0) })
	local pickerAlvo = nil

	local function fecharPicker()
		pickerOverlay.Visible = false
		pickerAlvo = nil
	end
	pickerOverlay.MouseButton1Click:Connect(fecharPicker)

	local function abrirPicker(cloneId)
		pickerAlvo = cloneId
		for _, ch in ipairs(pickerLista:GetChildren()) do
			if ch:IsA("GuiObject") then ch:Destroy() end
		end
		local function item(rotulo, nome, ordem, ic)
			local b = btn({
				Text = "", BackgroundColor3 = T.surface2, LayoutOrder = ordem,
				Size = UDim2.new(1, 0, 0, 26), ZIndex = 23, Parent = pickerLista,
			}, { round(7) })
			T.Icones.criar(ic, b, 20, { Position = UDim2.fromOffset(6, 3), ZIndex = 24 })
			txt({ Text = rotulo, Font = F.GothamMedium, TextSize = 12, Position = UDim2.fromOffset(32, 0), Size = UDim2.new(1, -38, 1, 0), ZIndex = 24, Parent = b })
			hoverFX(b, T.surface2, T.surface3)
			b.MouseButton1Click:Connect(function()
				local cs = CS()
				if cs and pickerAlvo then cs.setEmote(pickerAlvo, nome) end
				fecharPicker()
			end)
		end
		item("Nenhum", nil, 0, "_nenhum")
		local cs = CS()
		if cs then
			for i, e in ipairs(cs.emotesDisponiveis()) do
				item(e.nome, e.nome, i, e.nome)
			end
		end
		pickerLista.CanvasPosition = Vector2.zero
		pickerOverlay.Visible = true
	end

	local function atualizar()
		local cs = CS()
		for _, ch in ipairs(listaFrame:GetChildren()) do
			if ch:IsA("GuiObject") then ch:Destroy() end
		end
		local lst = cs and cs.lista() or {}
		vazioLabel.Visible = (#lst == 0)

		for i, c in ipairs(lst) do
			local linha = frame({
				BackgroundColor3 = T.surface, LayoutOrder = i, Size = UDim2.new(1, 0, 0, 40), Parent = listaFrame,
			}, { round(10), outline(T.stroke, 1, 0.5) })

			txt({
				Text = c.nome, Font = F.GothamBold, TextSize = 12, Position = UDim2.fromOffset(10, 5),
				Size = UDim2.fromOffset(104, 16), TextTruncate = Enum.TextTruncate.AtEnd, Parent = linha,
			})
			txt({
				Text = c.skin, TextSize = 9, TextColor3 = T.dim, Position = UDim2.fromOffset(10, 21),
				Size = UDim2.fromOffset(104, 13), TextTruncate = Enum.TextTruncate.AtEnd, Parent = linha,
			})

			local emoteDef = c.emote and EMOTE_POR_NOME[c.emote]
			local emoteBtn = btn({
				Text = emoteDef and c.emote or "Emote: nenhum", TextSize = 11,
				TextColor3 = c.emote and T.text or T.sub, BackgroundColor3 = c.emote and T.accentSoft or T.surface2,
				TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(120, 6), Size = UDim2.fromOffset(140, 28),
				Parent = linha,
			}, { round(8), padding(emoteDef and 30 or 8, 0, 8, 0) })
			hoverFX(emoteBtn, c.emote and T.accentSoft or T.surface2, T.surface3)
			if emoteDef then T.Icones.criar(emoteDef.nome, emoteBtn, 18, { Position = UDim2.new(0, -24, 0.5, -9) }) end
			emoteBtn.MouseButton1Click:Connect(function() abrirPicker(c.id) end)

			local seguirBtn = btn({
				Text = c.seguir and "Parar" or "Seguir", TextSize = 11, Font = F.GothamBold,
				TextColor3 = c.seguir and Color3.new(1, 1, 1) or T.text,
				BackgroundColor3 = c.seguir and T.accent or T.surface2,
				Position = UDim2.fromOffset(266, 6), Size = UDim2.fromOffset(78, 28), Parent = linha,
			}, { round(8), padding(22, 0, 6, 0) })
			T.Icones.criar(c.seguir and "_stop" or "_play", seguirBtn, 16, { Position = UDim2.new(0, -17, 0.5, -8), ZIndex = 3 })
			hoverFX(seguirBtn, c.seguir and T.accent or T.surface2, c.seguir and Color3.fromRGB(148, 134, 255) or T.surface3)
			seguirBtn.MouseButton1Click:Connect(function()
				local cs2 = CS()
				if cs2 then cs2.setSeguir(c.id, not c.seguir) end
			end)

			local removerBtn = btn({
				Text = "Remover", TextSize = 11, TextColor3 = T.danger, BackgroundColor3 = T.surface2,
				Position = UDim2.fromOffset(350, 6), Size = UDim2.fromOffset(78, 28), Parent = linha,
			}, { round(8) })
			hoverFX(removerBtn, T.surface2, T.surface3)
			removerBtn.MouseButton1Click:Connect(function()
				local cs2 = CS()
				if cs2 then cs2.remover(c.id) end
			end)
		end
	end

	local criando = false
	local function tentarCriar()
		local cs = CS()
		if not cs or criando then return end
		criando = true
		status.TextColor3 = T.sub
		status.Text = "Criando clone..."
		task.spawn(function()
			local ok, msg = cs.criar(skinBox.Text)
			criando = false
			if ok then
				status.TextColor3 = msg and T.warn or T.ok
				status.Text = msg or "Clone criado!"
			else
				status.TextColor3 = T.danger
				status.Text = msg or "Não deu pra criar o clone."
			end
		end)
	end
	criarBtn.MouseButton1Click:Connect(tentarCriar)
	skinBox.FocusLost:Connect(function(enter)
		if enter then tentarCriar() end
	end)

	removerTodosBtn.MouseButton1Click:Connect(function()
		local cs = CS()
		if cs then cs.removerTodos() end
		status.TextColor3 = T.dim
		status.Text = "Clones removidos."
	end)

	local function registrar()
		local cs = CS()
		if cs then cs.onChange = atualizar end
		atualizar()
	end

	return painel, registrar
end)()

local function mostrarPreview(e)
	if not e then return end
	previewNome.Text = e.nome
	local antigo = previewPane:FindFirstChild("IconeAtual")
	if antigo then antigo:Destroy() end
	T.Icones.criar(e.nome, previewPane, 24, { Name = "IconeAtual", Position = UDim2.fromOffset(10, 152) })
	previewCat.Text = e.cat .. (e.toggle and " • liga/desliga" or "")
	menuPreview.setEmote(e.nome)
end

local cardRefs = {}

local function passaFiltro(e)
	local bloqueado = (e.cat == "Extra" and not liberadoExtra())
	if catAtual == "Todos" then return e.cat ~= "Extra" and e.cat ~= "Habilidades" end
	if catAtual == "Favoritos" then return favSet[e.nome] == true and not bloqueado end
	return e.cat == catAtual and not bloqueado
end

local function atualizarCards()
	for nome, r in pairs(cardRefs) do
		local ativo = emoteAtivo(nome)
		r.card.BackgroundColor3 = ativo and T.accentSoft or T.surface
		r.stroke.Color = ativo and T.accent or T.stroke
		r.stroke.Transparency = ativo and 0 or 0.5
		r.dot.Visible = ativo
		local fav = favSet[nome] and true or false
		local sOn, sOff = r.star:FindFirstChild("On"), r.star:FindFirstChild("Off")
		if sOn then sOn.Visible = fav end
		if sOff then sOff.Visible = not fav end
	end
end

local function construirCards()
	for _, c in ipairs(GridScroll:GetChildren()) do
		if c:IsA("GuiObject") then c:Destroy() end
	end
	cardRefs = {}

	local modoClone = (catAtual == "Clone")
	GridScroll.Visible = not modoClone
	previewPane.Visible = not modoClone
	clonePanel.Visible = modoClone
	if modoClone then
		semFavLabel.Visible = false
		atualizarClonePanel()
		return
	end
	local n = 0
	for i, e in ipairs(EMOTES) do
		if passaFiltro(e) then
			n += 1
			local card = btn({ BackgroundColor3 = T.surface, LayoutOrder = i, Parent = GridScroll }, { round(14) })
			local st = outline(T.stroke, 1, 0.5)
			st.Parent = card
			T.Icones.criar(e.nome, card, 36, { Position = UDim2.new(0.5, -18, 0, 9) })
			local soTexto = T.Icones.semIcone(e.nome)
			txt({ Text = e.nome, Font = F.GothamMedium, TextSize = soTexto and 13 or 11, TextXAlignment = CENTER, Position = UDim2.fromOffset(0, soTexto and 26 or 48), Size = UDim2.new(1, 0, 0, 16), Parent = card })
			txt({ Text = e.cat, TextSize = 9, TextColor3 = T.dim, TextXAlignment = CENTER, Position = UDim2.fromOffset(0, soTexto and 44 or 65), Size = UDim2.new(1, 0, 0, 14), Parent = card })
			local dot = frame({ BackgroundColor3 = T.ok, Size = UDim2.fromOffset(8, 8), Position = UDim2.fromOffset(10, 10), Visible = false, Parent = card }, { round(4) })
			local star = btn({
				BackgroundTransparency = 1, Text = "", TextSize = 16, Size = UDim2.fromOffset(26, 26),
				Position = UDim2.new(1, -28, 0, 2), ZIndex = 3, Parent = card,
			})
			T.Icones.criar("_star_on", star, 18, { Name = "On", Position = UDim2.fromOffset(4, 4), ZIndex = 4, Visible = false })
			T.Icones.criar("_star_off", star, 18, { Name = "Off", Position = UDim2.fromOffset(4, 4), ZIndex = 4 })
			star.MouseButton1Click:Connect(function() toggleFav(e.nome) end)
			card.MouseEnter:Connect(function()
				if not emoteAtivo(e.nome) then tw(card, 0.12, { BackgroundColor3 = T.surface2 }) end
				mostrarPreview(e)
			end)
			card.MouseLeave:Connect(function() atualizarCards() end)
			card.MouseButton1Click:Connect(function()
				tocarEmote(e.nome)
				task.defer(function() toggleMenu(false) end)
			end)
			cardRefs[e.nome] = { card = card, stroke = st, dot = dot, star = star }
		end
	end
	semFavLabel.Visible = (n == 0 and catAtual == "Favoritos")
	atualizarCards()
end

local function atualizarChips()
	for nome, r in pairs(chipRefs) do
		local sel = (nome == catAtual)
		r.BackgroundColor3 = sel and T.accent or T.surface2
		r.TextColor3 = sel and Color3.new(1, 1, 1) or T.sub
	end
end

local senhaOverlay = frame({
	BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.35, Size = UDim2.fromScale(1, 1),
	Active = true, Visible = false, ZIndex = 50, Parent = Menu,
})
local senhaCard = frame({
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(260, 156),
	BackgroundColor3 = T.surface, ZIndex = 51, Parent = senhaOverlay,
}, { round(14), outline(T.stroke, 1, 0.3) })
T.Icones.criar("_lock", senhaCard, 20, { Position = UDim2.fromOffset(20, 13), ZIndex = 52 })
txt({ Text = "Categoria Extra", Font = F.GothamBold, TextSize = 14, Position = UDim2.fromOffset(46, 14), Size = UDim2.new(1, -66, 0, 18), ZIndex = 52, Parent = senhaCard })
txt({ Text = "Digite a senha para liberar", TextSize = 11, TextColor3 = T.dim, Position = UDim2.fromOffset(20, 34), Size = UDim2.new(1, -40, 0, 14), ZIndex = 52, Parent = senhaCard })
local senhaBox = new("TextBox", {
	BackgroundColor3 = T.surface3, BorderSizePixel = 0, Font = F.Code, TextSize = 14, TextColor3 = T.text,
	PlaceholderText = "Senha", PlaceholderColor3 = T.dim, ClearTextOnFocus = false, Text = "",
	Position = UDim2.fromOffset(20, 58), Size = UDim2.new(1, -40, 0, 30), ZIndex = 52, Parent = senhaCard,
}, { round(8) })
local senhaErro = txt({ Text = "", TextSize = 11, TextColor3 = T.danger, Position = UDim2.fromOffset(20, 92), Size = UDim2.new(1, -40, 0, 14), ZIndex = 52, Parent = senhaCard })
local senhaCancelar = btn({
	Text = "Cancelar", TextSize = 12, TextColor3 = T.sub, Position = UDim2.fromOffset(20, 114), Size = UDim2.new(0.5, -26, 0, 28), ZIndex = 52, Parent = senhaCard,
}, { round(8) })
local senhaEntrar = btn({
	Text = "Entrar", TextSize = 12, Font = F.GothamBold, BackgroundColor3 = T.accent, TextColor3 = Color3.new(1, 1, 1),
	Position = UDim2.new(0.5, 6, 0, 114), Size = UDim2.new(0.5, -26, 0, 28), ZIndex = 52, Parent = senhaCard,
}, { round(8) })
hoverFX(senhaCancelar, T.surface2, T.surface3)
hoverFX(senhaEntrar, T.accent, Color3.fromRGB(148, 134, 255))

local function abrirSenha()
	senhaBox.Text = ""
	senhaErro.Text = ""
	senhaOverlay.Visible = true
	task.defer(function() senhaBox:CaptureFocus() end)
end
local function fecharSenha()
	senhaBox:ReleaseFocus()
	senhaOverlay.Visible = false
end
local function tentarSenha()
	if true then
		liberar18()
		fecharSenha()
		catAtual = "Extra"
		atualizarChips()
		construirCards()
	else
		senhaErro.Text = "Senha incorreta"
		senhaBox.Text = ""
		task.defer(function() senhaBox:CaptureFocus() end)
	end
end
senhaEntrar.MouseButton1Click:Connect(tentarSenha)
senhaCancelar.MouseButton1Click:Connect(fecharSenha)
senhaBox.FocusLost:Connect(function(enter) if enter then tentarSenha() end end)

for i, nome in ipairs(CATEGORIAS) do
	local chip = btn({
		Text = nome, TextSize = 10, Font = F.GothamMedium, AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 0, 1, 0), LayoutOrder = i, Parent = chipsBar,
	}, { round(12), padding(nome == "Extra" and 10 or 28, 0, 10, 0) })
	local icAba = ({ Todos = "_todos", Favoritos = "_star_on", Clone = "_clone", Habilidades = "Kamehameha" })[nome]
	if icAba then T.Icones.criar(icAba, chip, 14, { Name = "IconeAba", Position = UDim2.new(0, -19, 0.5, -7), ZIndex = 3 }) end
	chip.MouseButton1Click:Connect(function()
		if nome == "Extra" and not liberadoExtra() then abrirSenha() return end
		catAtual = nome
		atualizarChips()
		construirCards()
	end)
	chipRefs[nome] = chip
end
atualizarChips()

local function atualizarLockChip()
	local chipExtra = chipRefs["Extra"]
	chipExtra.Text = "Extra"
	local trava = chipExtra:FindFirstChild("Trava")
	local pad = chipExtra:FindFirstChildOfClass("UIPadding")
	if liberadoExtra() then
		if trava then trava:Destroy() end
		if pad then pad.PaddingLeft = UDim.new(0, 28) end
		if not chipExtra:FindFirstChild("Mais18") then T.Icones.criar("_plus18", chipExtra, 16, { Name = "Mais18", Position = UDim2.new(0, -20, 0.5, -8), ZIndex = 3 }) end
	else
		local m18 = chipExtra:FindFirstChild("Mais18")
		if m18 then m18:Destroy() end
		if pad then pad.PaddingLeft = UDim.new(0, 28) end
		if not trava then T.Icones.criar("_lock", chipExtra, 14, { Name = "Trava", Position = UDim2.new(0, -19, 0.5, -7) }) end
	end
end
atualizarLockChip()
table.insert(lockRefreshers, atualizarLockChip)

table.insert(ativoRefreshers, atualizarCards)
table.insert(favRefreshers, function() construirCards() end)

function toggleMenu(abrir)
	if abrir == nil then abrir = not menuAberto end
	if abrir == menuAberto then return end
	menuAberto = abrir
	if abrir then
		Menu.Visible = true
		Menu.Position = UDim2.new(0.5, 0, 0.5, 14)
		Menu.GroupTransparency = 1
		tw(Menu, 0.22, { GroupTransparency = 0, Position = UDim2.fromScale(0.5, 0.5) }, Enum.EasingStyle.Quint)
		construirCards()
		menuPreview.setActive(true)
		menuPreview.setCustom(false)
		mostrarPreview(EMOTE_POR_NOME[currentEmote or ""] or EMOTES[1])
	else
		senhaOverlay.Visible = false
		configOverlay.Visible = false
		tw(Menu, 0.16, { GroupTransparency = 1, Position = UDim2.new(0.5, 0, 0.5, 10) })
		menuPreview.setActive(false)
		task.delay(0.17, function()
			if not menuAberto then Menu.Visible = false end
		end)
	end
end
closeMenuBtn.MouseButton1Click:Connect(function() toggleMenu(false) end)
end

local EmoteButton = btn({
	Text = "", BackgroundColor3 = Color3.new(1, 1, 1),
	AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -20, 0, 64), Size = UDim2.fromOffset(48, 48), Parent = MainGui,
}, {
	round(10),
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(152, 136, 255), Color3.fromRGB(98, 80, 232)) }),
	outline(Color3.fromRGB(196, 186, 255), 1.5, 0.3),
	new("UIScale", { Name = "Escala" }),
})
T.Icones.criar("_menu", EmoteButton, 36, { Position = UDim2.fromOffset(6, 6) })
do
	local esc = EmoteButton.Escala
	EmoteButton.MouseEnter:Connect(function() tw(esc, 0.12, { Scale = 1.07 }) end)
	EmoteButton.MouseLeave:Connect(function() tw(esc, 0.12, { Scale = 1 }) end)
	EmoteButton.MouseButton1Down:Connect(function() tw(esc, 0.08, { Scale = 0.92 }) end)
	EmoteButton.MouseButton1Up:Connect(function() tw(esc, 0.1, { Scale = 1 }) end)
end
function T.arrastavel(botao, tam, aoClique, chave)
	if chave then KAME.SAVE.aplicarPosicao(chave, botao, "botao") end
	local HOLD = 1.5       
	local TOLERANCIA = 14  
	local MouseB1, Touch, MouseMov = Enum.UserInputType.MouseButton1, Enum.UserInputType.Touch, Enum.UserInputType.MouseMovement

	local stroke = botao:FindFirstChildOfClass("UIStroke")
	local strokeNormal = stroke and { stroke.Color, stroke.Thickness, stroke.Transparency } or nil
	local estado = nil     
	local bloqueia = false 

	local function marcar(on)
		if not stroke then return end
		if on then
			stroke.Color, stroke.Thickness, stroke.Transparency = Color3.new(1, 1, 1), 3, 0
		else
			stroke.Color, stroke.Thickness, stroke.Transparency = strokeNormal[1], strokeNormal[2], strokeNormal[3]
		end
	end

	botao.InputBegan:Connect(function(input)
		local tipo = input.UserInputType
		if tipo ~= MouseB1 and tipo ~= Touch then return end
		local est = {
			input = input,
			inicio = Vector2.new(input.Position.X, input.Position.Y),
			abs = botao.AbsolutePosition,
			armado = false,
		}
		estado = est
		task.delay(HOLD, function()
			if estado ~= est or est.armado then return end
			est.armado = true
			bloqueia = true
			marcar(true)
			if Pegar and Pegar.aviso then Pegar.aviso("Arraste para mover") end
		end)
	end)

	UserInputService.InputChanged:Connect(function(input)
		local est = estado
		if not est then return end
		local ok = (est.input.UserInputType == MouseB1 and input.UserInputType == MouseMov)
			or (est.input.UserInputType == Touch and input == est.input)
		if not ok then return end

		local delta = Vector2.new(input.Position.X, input.Position.Y) - est.inicio
		if not est.armado then
			if delta.Magnitude > TOLERANCIA then estado = nil end
			return
		end

		local vp = MainGui.AbsoluteSize
		if vp.X <= 0 or vp.Y <= 0 then return end
		local pos = est.abs + delta
		local x = clamp(pos.X + tam, tam, vp.X)  
		local y = clamp(pos.Y, 0, vp.Y - tam)
		botao.Position = UDim2.new(x / vp.X, 0, y / vp.Y, 0)
	end)

	UserInputService.InputEnded:Connect(function(input)
		local est = estado
		if not est then return end
		if est.input.UserInputType == Touch and input ~= est.input then return end
		if est.input.UserInputType == MouseB1 and input.UserInputType ~= MouseB1 then return end
		estado = nil
		if est.armado then
			marcar(false)
			if chave then KAME.SAVE.salvarPosicao(chave, botao) end
			task.delay(0.25, function() bloqueia = false end)
		end
	end)

	botao.MouseButton1Click:Connect(function()
		if bloqueia then return end
		aoClique()
	end)
end

T.arrastavel(EmoteButton, 48, function() toggleMenu() end, "menu_botao")

do
	local HAB = KAME.habilidade or {}
	KAME.habilidade = HAB
	HAB.ativo = false

	local TAM = 56
	local botao = btn({
		Text = "", BackgroundColor3 = Color3.fromRGB(20, 40, 90), ClipsDescendants = true, Visible = false,
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -20, 0, 124), Size = UDim2.fromOffset(TAM, TAM),
		ZIndex = 5, Parent = MainGui,
	}, {
		round(14),
		new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(46, 110, 200), Color3.fromRGB(16, 30, 78)) }),
		outline(Color3.fromRGB(120, 230, 255), 2, 0.15),
	})
	local esc = new("UIScale", { Parent = botao })
	T.Icones.criar("Kamehameha", botao, 44, { Position = UDim2.fromOffset(6, 6), ZIndex = 6 })

	local sombra = frame({
		BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, Size = UDim2.fromScale(1, 1),
		Visible = false, ZIndex = 7, Parent = botao,
	}, { round(14) })
	local tempoLbl = txt({
		Font = F.GothamBold, TextSize = 16, TextXAlignment = CENTER, TextColor3 = Color3.new(1, 1, 1),
		Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 8, Parent = botao,
	})

	function HAB.alternar(ligar)
		if ligar == nil then ligar = not HAB.ativo end
		HAB.ativo = ligar
		if ligar then
			esc.Scale = 0
			botao.Visible = true
			tw(esc, 0.22, { Scale = 1 }, Enum.EasingStyle.Back)
		else
			botao.Visible = false
			sombra.Visible = false
			tempoLbl.Visible = false
		end
		if Pegar and Pegar.aviso then Pegar.aviso(ligar and "Kamehameha ativado" or "Kamehameha desativado") end
		KAME.SAVE.salvarConfig()
		refreshAtivos()
	end

	local COOLDOWN = 5
	HAB.recargaAte = 0
	local estavaTocando = false

	RunService.RenderStepped:Connect(function()
		local tocando = currentEmote == "Kamehameha" and not freezeEmote and emoteTimer > 0 and emoteTimer < math.huge
		if estavaTocando and not tocando then HAB.recargaAte = os.clock() + COOLDOWN end
		estavaTocando = tocando
		if not HAB.ativo then return end

		local resto = HAB.recargaAte - os.clock()
		local emRecarga = (not tocando) and resto > 0
		sombra.Visible = tocando or emRecarga
		tempoLbl.Visible = tocando or emRecarga
		if tocando then
			tempoLbl.Text = string.format("%.1f", emoteTimer)
		elseif emRecarga then
			tempoLbl.Text = string.format("%.1f", resto)
		end
	end)

	T.arrastavel(botao, TAM, function()
		if not HAB.ativo then return end
		if os.clock() < HAB.recargaAte then return end
		if Ragdoll.isOn() then
			if Pegar and Pegar.aviso then Pegar.aviso("Em ragdoll") end
			return
		end
		tocarEmote("Kamehameha", true)
	end, "kamehameha")
end


do
	local HAB = TELE.habilidade or {}
	TELE.habilidade = HAB
	HAB.ativo = false
	HAB.armado = false
	HAB.recargaAte = 0

	local TAM = 56
	local PRATA = Color3.fromRGB(205, 212, 230)
	local COR_BORDA = Color3.fromRGB(190, 170, 255)
	local botao = btn({
		Text = "", BackgroundColor3 = Color3.fromRGB(60, 40, 120), ClipsDescendants = true, Visible = false,
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -20, 0, 188), Size = UDim2.fromOffset(TAM, TAM),
		ZIndex = 5, Parent = MainGui,
	}, {
		round(14),
		new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(120, 90, 230), Color3.fromRGB(44, 28, 98)) }),
		outline(COR_BORDA, 2, 0.15),
	})
	local esc = new("UIScale", { Parent = botao })
	local stroke = botao:FindFirstChildOfClass("UIStroke")
	T.Icones.criar("Teleporte", botao, 44, { Position = UDim2.fromOffset(6, 6), ZIndex = 6 })

	local sombra = frame({
		BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, Size = UDim2.fromScale(1, 1),
		Visible = false, ZIndex = 7, Parent = botao,
	}, { round(14) })
	local tempoLbl = txt({
		Font = F.GothamBold, TextSize = 16, TextXAlignment = CENTER, TextColor3 = Color3.new(1, 1, 1),
		Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 8, Parent = botao,
	})

	local function cancelar()
		if not HAB.armado then return end
		HAB.armado = false
		if currentEmote == "Teleporte" then tocarEmote("Teleporte", true) end
	end

	function HAB.alternar(ligar)
		if ligar == nil then ligar = not HAB.ativo end
		HAB.ativo = ligar
		if ligar then
			esc.Scale = 0
			botao.Visible = true
			tw(esc, 0.22, { Scale = 1 }, Enum.EasingStyle.Back)
		else
			cancelar()
			botao.Visible = false
			sombra.Visible = false
			tempoLbl.Visible = false
		end
		if Pegar and Pegar.aviso then Pegar.aviso(ligar and "Teleporte ativado" or "Teleporte desativado") end
		KAME.SAVE.salvarConfig()
		refreshAtivos()
	end

	local function alvoDoClique(input)
		local cam = workspace.CurrentCamera
		if not cam then return nil end
		local ray
		if input.UserInputType == Enum.UserInputType.Touch then
			ray = cam:ScreenPointToRay(input.Position.X, input.Position.Y)
		else
			local m = UserInputService:GetMouseLocation()
			ray = cam:ViewportPointToRay(m.X, m.Y)
		end
		local excluir = { LocalPlayer.Character }
		for _, n in ipairs({ "DynamicFingersFolder", "PegarFolder", "DynamicClonesFolder", "EMOTEZ_ITENS" }) do
			local f = workspace:FindFirstChild(n)
			if f then excluir[#excluir + 1] = f end
		end
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		rp.FilterDescendantsInstances = excluir
		return workspace:Raycast(ray.Origin, ray.Direction * 1000, rp)
	end

	local Debris = game:GetService("Debris")
	local pastaFx = workspace:FindFirstChild("TeleporteVFX")
	if not pastaFx then
		pastaFx = Instance.new("Folder")
		pastaFx.Name = "TeleporteVFX"
		pastaFx.Parent = workspace
	end

	local function fxParte(props)
		local p = Instance.new("Part")
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Material = Enum.Material.Neon
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		for k, v in pairs(props) do p[k] = v end
		p.Parent = pastaFx
		return p
	end

	local function fxTween(obj, dur, goal, estilo, dir)
		local t = TweenService:Create(obj, TweenInfo.new(dur, estilo or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), goal)
		t:Play()
		return t
	end

	local SoundService = game:GetService("SoundService")
	local function fxSom()
		local sons = TELE.sons
		if type(sons) ~= "table" or #sons == 0 then return end
		local id = sons[math.random(1, #sons)]
		if type(id) ~= "string" or id == "" then return end
		local snd = Instance.new("Sound")
		snd.Name = "TeleporteSom"
		snd.SoundId = id
		snd.Volume = TELE.volume or 1
		snd.Parent = SoundService
		snd:Play()
		snd.Ended:Once(function() snd:Destroy() end)
		Debris:AddItem(snd, 8)
	end

	task.spawn(function()
		local lista = {}
		for _, id in ipairs(TELE.sons or {}) do
			if type(id) == "string" and id ~= "" then
				local x = Instance.new("Sound")
				x.SoundId = id
				lista[#lista + 1] = x
			end
		end
		pcall(function() game:GetService("ContentProvider"):PreloadAsync(lista) end)
		for _, x in ipairs(lista) do x:Destroy() end
	end)

	local function pePos(root, hum)
		return root.Position - Vector3.new(0, hum.HipHeight + root.Size.Y / 2 - 0.1, 0)
	end

	local function fxPiscar(char, tempos, inicio, fim)
		local lista = {}
		for _, d in ipairs(char:GetDescendants()) do
			if d:IsA("BasePart") then lista[#lista + 1] = d end
		end
		local pastaMaos = workspace:FindFirstChild("DynamicFingersFolder")
		if pastaMaos then
			for _, d in ipairs(pastaMaos:GetDescendants()) do
				if d:IsA("BasePart") then lista[#lista + 1] = d end
			end
		end
		local function set(vis)
			for _, d in ipairs(lista) do
				if d.Parent then d.LocalTransparencyModifier = vis and 0 or 1 end
			end
		end
		local estado = inicio
		set(estado)
		local ultimo = 0
		for _, t in ipairs(tempos) do
			ultimo = math.max(ultimo, t)
			task.delay(t, function()
				estado = not estado
				set(estado)
			end)
		end
		task.delay(ultimo + 0.04, function() set(fim) end)
	end

	local camConexao = false
	local function fxCamDeslizar(deslocamento, dur)
		if not TELE.camDeslizar then return end
		local cam = workspace.CurrentCamera
		if not cam then return end
		if camConexao then pcall(function() RunService:UnbindFromRenderStep("TeleporteCamDeslizar") end) end
		camConexao = true
		local off0 = -deslocamento
		local t0 = os.clock()
		dur = math.max(dur, 0.05)
		local function parar()
			camConexao = false
			pcall(function() RunService:UnbindFromRenderStep("TeleporteCamDeslizar") end)
		end
		RunService:BindToRenderStep("TeleporteCamDeslizar", Enum.RenderPriority.Camera.Value + 1, function()
			local c = workspace.CurrentCamera
			local a = math.clamp((os.clock() - t0) / dur, 0, 1)
			if not c or a >= 1 then parar() return end
			local e = TweenService:GetValue(a, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			c.CFrame = c.CFrame + off0 * (1 - e)
		end)
		task.delay(dur + 0.3, function() if camConexao and os.clock() - t0 >= dur then parar() end end)
	end

	local function fxSaida(char, root, hum)
		if not TELE.vfx then return end
		local prep = math.max(TELE.preparo or 0, 0.2)
		local centro = root.Position
		fxPiscar(char, TELE.piscaSaida, true, false)
		task.delay(math.max(prep - 0.03, 0), function()
			fxSom()
		end)
		task.delay(prep + 0.8, function()
			for _, d in ipairs(char:GetDescendants()) do
				if d:IsA("BasePart") then d.LocalTransparencyModifier = 0 end
			end
			local pm = workspace:FindFirstChild("DynamicFingersFolder")
			if pm then
				for _, d in ipairs(pm:GetDescendants()) do
					if d:IsA("BasePart") then d.LocalTransparencyModifier = 0 end
				end
			end
		end)
	end

	local function fxChegada(char, root, hum, origem)
		if not TELE.vfx then return end
		fxPiscar(char, TELE.piscaChegada, false, true)
	end
	TELE.fxSaida, TELE.fxChegada = fxSaida, fxChegada

	local function teleportar(res)
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not (root and hum) or hum.Health <= 0 then return false end
		local origem = root.Position
		local n = res.Normal
		local dest = res.Position + Vector3.new(n.X, 0, n.Z) * 1.5 + Vector3.new(0, hum.HipHeight + root.Size.Y / 2 + 2.1, 0)
		pcall(fxSaida, char, root, hum)
		pcall(function()
			local net = _G.__EmotzNet
			if net and net.evento then net.evento("tp") end
		end)

		local function mover()
			if not (root.Parent and hum.Parent) or hum.Health <= 0 then return end
			local antes = root.Position
			if TELE.vfx then pcall(fxCamDeslizar, dest - antes, TELE.camDur or 0.3) end
			root.CFrame = CFrame.new(dest) * root.CFrame.Rotation
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
			pcall(fxChegada, char, root, hum, origem)
		end
		local prep = TELE.vfx and (TELE.preparo or 0) or 0
		if prep > 0 then task.delay(prep, mover) else mover() end
		return true
	end

	UserInputService.InputBegan:Connect(function(input, gp)
		if gp or not HAB.armado then return end
		local tipo = input.UserInputType
		if tipo ~= Enum.UserInputType.MouseButton1 and tipo ~= Enum.UserInputType.Touch then return end
		local res = alvoDoClique(input)
		if not res then
			if Pegar and Pegar.aviso then Pegar.aviso("Sem alvo") end
			return
		end
		if not teleportar(res) then return end
		HAB.armado = false
		HAB.recargaAte = os.clock() + TELE.cooldown
		task.delay((TELE.vfx and TELE.preparo or 0) + 0.03, function()
			if currentEmote == "Teleporte" then tocarEmote("Teleporte", true) end
		end)
	end)

	RunService.RenderStepped:Connect(function()
		if HAB.armado then
			local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
			if currentEmote ~= "Teleporte" or not hum or hum.Health <= 0 then HAB.armado = false end
		end

		if stroke and stroke.Color ~= Color3.new(1, 1, 1) then
			if HAB.armado then
				stroke.Color, stroke.Thickness, stroke.Transparency = PRATA, 3.5, 0
			else
				stroke.Color, stroke.Thickness, stroke.Transparency = COR_BORDA, 2, 0.15
			end
		end

		if not HAB.ativo then return end
		local resto = HAB.recargaAte - os.clock()
		local emRecarga = (not HAB.armado) and resto > 0
		sombra.Visible = emRecarga
		tempoLbl.Visible = emRecarga
		if emRecarga then tempoLbl.Text = string.format("%.1f", resto) end
	end)

	T.arrastavel(botao, TAM, function()
		if not HAB.ativo then return end
		if HAB.armado then
			cancelar()
			if Pegar and Pegar.aviso then Pegar.aviso("Teleporte cancelado") end
			return
		end
		if os.clock() < HAB.recargaAte then return end
		if Ragdoll.isOn() then
			if Pegar and Pegar.aviso then Pegar.aviso("Em ragdoll") end
			return
		end
		tocarEmote("Teleporte", true)
		if currentEmote == "Teleporte" then
			HAB.armado = true
			if Pegar and Pegar.aviso then Pegar.aviso("Toque onde quer ir") end
		end
	end, "teleporte")
end

KAME.GOJO = (function()
	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local TweenService = game:GetService("TweenService")
	local Lighting = game:GetService("Lighting")
	local ContentProvider = game:GetService("ContentProvider")

	local player = LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")

	local G = { habilidades = {}, aoFase = nil }

	local CONFIG = {
		IMPACT_FRAMES = true,
		SHAKE = 1,
		PARTICLES = 1,
		VOLUME = 0.7,
		VIRAR_PARA_CAMERA = false,
		SEGUIR_MAOS = false,
		AZUL_POSICAO = Vector3.new(0, -0.3, -2.8),
		AZUL_COOLDOWN = 7,
		ROXO_COOLDOWN = 18,
		ROXO_JUNTA = 0.55,
		ROXO_ORBS_Z = 2,
		ROXO_FUNDE = 1.0,
		ROXO_CARGA = 1.2,
		ROXO_NASCE_Z = -14,
		ROXO_GLOW_INTENSITY = 1.3,
		AZUL_CARGA = 1.6,
		AZUL_DURATION = 8,
		AZUL_DISTANCE = 24,
		AZUL_CAMERA_PULL = 1,
		AZUL_RADIUS = 90,
		AZUL_MAX_BODIES = 120,
		AZUL_FORCA = 1.6,
		AZUL_ANCORA_LOCAL = true,
		AZUL_FANTASMA = true,
		AZUL_GROUND_REACH = 24,
		AZUL_MAX_DEBRIS = 40,
		AZUL_PART_MAX = 6,
		AZUL_MAX_REAL = 25,
		AZUL_CORE_TRANSPARENCY = 0.35,
		AZUL_SHELL_MATERIAL = Enum.Material.Neon,
		AZUL_SHELL_OUTLINE = true,
		WIND_TEXTURE = "rbxassetid://17823202921",
		WIND_TRANSPARENCY = 0.45,
	}
	G.CONFIG = CONFIG

	local SFX = {
		charge = { id = "rbxasset://sounds/action_falling.mp3", speed = 1.8 },
		release = { id = "rbxasset://sounds/action_jump.mp3", speed = 0.55 },
		impact = { id = "rbxasset://sounds/impact_water.mp3", speed = 0.5 },
		ping = { id = "rbxasset://sounds/electronicpingshort.wav", speed = 0.7 },
	}

	local BLUE = Color3.fromRGB(40, 130, 255)
	local CYAN = Color3.fromRGB(130, 225, 255)
	local LIGHT_BLUE = Color3.fromRGB(95, 180, 255)
	local RED = Color3.fromRGB(255, 35, 55)
	local ORANGE = Color3.fromRGB(255, 150, 90)
	local PURPLE = Color3.fromRGB(165, 55, 255)
	local PINK = Color3.fromRGB(235, 160, 255)
	local WHITE = Color3.fromRGB(235, 245, 255)
	local BLACK = Color3.new(0, 0, 0)

	local SPARK = "rbxasset://textures/particles/sparkles_main.dds"
	local SMOKE = "rbxasset://textures/particles/smoke_main.dds"

	local alive = true
	local busy = false
	local remoteThreads = setmetatable({}, { __mode = "k" })
	local remoteScopes = {}
	local function remoteCtx() return remoteThreads[coroutine.running()] end
	local function isRemote() return remoteThreads[coroutine.running()] ~= nil end
	local function remoteState()
		local x = remoteThreads[coroutine.running()]
		return x and x.c or nil
	end
	local function remoteLook()
		local x = remoteThreads[coroutine.running()]
		if not x then return nil end
		return x.look or x.c.root.CFrame.LookVector
	end

	local connections = {}
	local activeScopes = {}
	local random = Random.new()

	do
		local oldFx = workspace:FindFirstChild("GojoVFX")
		if oldFx then oldFx:Destroy() end
		local oldGui = playerGui:FindFirstChild("GojoFXGui")
		if oldGui then oldGui:Destroy() end
		for _, nome in ipairs({ "GojoImpact", "GojoBloom" }) do
			local e = Lighting:FindFirstChild(nome)
			if e then e:Destroy() end
		end
	end

	local function make(className, props)
		local instance = Instance.new(className)
		local parent = props.Parent
		props.Parent = nil
		for key, value in pairs(props) do
			instance[key] = value
		end
		instance.Parent = parent
		return instance
	end

	local fx = make("Folder", { Name = "GojoVFX", Parent = workspace })

	local gui = make("ScreenGui", {
		Name = "GojoFXGui", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 9,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = playerGui,
	})

	local grade = make("ColorCorrectionEffect", { Name = "GojoImpact", Enabled = false, Parent = Lighting })
	local bloom = make("BloomEffect", {
		Name = "GojoBloom", Intensity = 0.5, Size = 24, Threshold = 1.1, Enabled = false, Parent = Lighting,
	})

	local function connect(signal, fn)
		local c = signal:Connect(fn)
		table.insert(connections, c)
		return c
	end

	local function getRoot()
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if hum and root and hum.Health > 0 then
			return root, char, hum
		end
		return nil
	end

	local function part(props)
		props.Anchored = true
		props.CanCollide = false
		props.CanQuery = false
		props.CanTouch = false
		props.CastShadow = false
		props.Material = props.Material or Enum.Material.Neon
		props.Parent = props.Parent or fx
		return make("Part", props)
	end

	local function tween(instance, time, goal, style, direction)
		local t = TweenService:Create(instance, TweenInfo.new(time, style or Enum.EasingStyle.Quint, direction or Enum.EasingDirection.Out), goal)
		t:Play()
		return t
	end

	local function expire(instance, time)
		task.delay(time, function() instance:Destroy() end)
	end

	local function orb(position, diameter, color, transparency)
		return part({
			Shape = Enum.PartType.Ball,
			Size = Vector3.one * diameter,
			Position = position,
			Color = color,
			Transparency = transparency or 0,
		})
	end

	local function light(parent, color, range, brightness)
		return make("PointLight", { Color = color, Range = range, Brightness = brightness, Parent = parent })
	end

	local function fade(p, time, endDiameter)
		if not p.Parent then return end
		tween(p, time, { Size = Vector3.one * endDiameter, Transparency = 1 })
		expire(p, time)
	end

	local function emitter(parent, props)
		local base = {
			Texture = SPARK,
			LightEmission = 1,
			Rate = 0,
			Lifetime = NumberRange.new(0.25, 0.7),
			Speed = NumberRange.new(10, 30),
			SpreadAngle = Vector2.new(180, 180),
			Rotation = NumberRange.new(0, 360),
			RotSpeed = NumberRange.new(-200, 200),
			Size = NumberSequence.new(1.5, 0),
			Transparency = NumberSequence.new(0, 1),
			Drag = 3,
			Parent = parent,
		}
		for key, value in pairs(props) do
			base[key] = value
		end
		return make("ParticleEmitter", base)
	end

	local function burst(position, color, count, speed, size, texture)
		local holder = part({ Size = Vector3.one * 0.2, Position = position, Transparency = 1 })
		local e = emitter(holder, {
			Color = ColorSequence.new(color),
			Texture = texture or SPARK,
			Speed = NumberRange.new(speed * 0.4, speed),
			Size = NumberSequence.new(size, 0),
			LightEmission = texture == SMOKE and 0.2 or 1,
		})
		e:Emit(math.floor(count * CONFIG.PARTICLES))
		expire(holder, 1.2)
	end

	local function ring(cframe, radius, endRadius, color, time, thickness)
		local count = math.max(12, math.floor(28 * CONFIG.PARTICLES))
		for i = 1, count do
			local rot = CFrame.Angles(0, i / count * math.pi * 2, 0)
			local p = part({
				Size = Vector3.new(radius * 6.4 / count, thickness, thickness),
				CFrame = cframe * rot * CFrame.new(0, 0, -radius),
				Color = color,
			})
			tween(p, time, {
				CFrame = cframe * rot * CFrame.new(0, 0, -endRadius),
				Size = Vector3.new(endRadius * 6.4 / count, 0.05, 0.05),
				Transparency = 1,
			})
			expire(p, time)
		end
	end

	local function segment(a, b, color, thickness, time)
		local length = (b - a).Magnitude
		if length < 0.05 then return end
		local p = part({
			Size = Vector3.new(thickness, thickness, length),
			CFrame = CFrame.lookAt(a:Lerp(b, 0.5), b),
			Color = color,
		})
		tween(p, time, { Transparency = 1, Size = Vector3.new(0.03, 0.03, length) })
		expire(p, time)
	end

	local function lightning(a, b, color, jitter, thickness)
		local previous = a
		for i = 1, 6 do
			local point = a:Lerp(b, i / 6)
			if i < 6 then point = point + random:NextUnitVector() * jitter end
			segment(previous, point, color, thickness, 0.12)
			previous = point
		end
	end

	local function arcs(center, radius, color, count)
		for _ = 1, math.ceil(count * CONFIG.PARTICLES) do
			lightning(center, center + random:NextUnitVector() * radius, color, radius * 0.18, 0.18)
		end
	end

	local function debris(position, color, count)
		for _ = 1, math.floor(count * CONFIG.PARTICLES) do
			local dir = random:NextUnitVector()
			dir = Vector3.new(dir.X, math.abs(dir.Y), dir.Z)
			local size = random:NextNumber(0.4, 1.8)
			local p = part({
				Size = Vector3.one * size,
				CFrame = CFrame.new(position) * CFrame.Angles(random:NextNumber(0, 6), random:NextNumber(0, 6), 0),
				Color = color,
				Material = Enum.Material.Slate,
			})
			tween(p, 0.7, {
				CFrame = CFrame.new(position + dir * random:NextNumber(8, 24)) * CFrame.Angles(random:NextNumber(0, 6), 0, random:NextNumber(0, 6)),
				Size = Vector3.one * 0.05,
			})
			expire(p, 0.7)
		end
	end

	local function soundParent()
		local x = remoteThreads[coroutine.running()]
		return x and x.c.root or gui
	end

	local function sound(name, volume, pitch)
		local info = SFX[name]
		local s = make("Sound", {
			SoundId = info.id,
			Volume = (volume or 1) * CONFIG.VOLUME,
			PlaybackSpeed = info.speed * (pitch or 1) * random:NextNumber(0.96, 1.04),
			Parent = soundParent(),
		})
		make("ReverbSoundEffect", { DecayTime = 1.6, WetLevel = -4, Parent = s })
		if remoteCtx() then
			s.RollOffMode = Enum.RollOffMode.InverseTapered
			s.RollOffMinDistance = 10
			s.RollOffMaxDistance = 140
		end
		s:Play()
		expire(s, 3)
	end

	task.spawn(function()
		local ids = {}
		for _, info in pairs(SFX) do table.insert(ids, info.id) end
		table.insert(ids, CONFIG.WIND_TEXTURE)
		pcall(function()
			ContentProvider:PreloadAsync(ids)
		end)
	end)

	local function gframe(props)
		props.BorderSizePixel = 0
		return make("Frame", props)
	end

	local function glabel(props)
		props.BackgroundTransparency = 1
		props.Font = props.Font or Enum.Font.GothamBlack
		props.TextStrokeTransparency = props.TextStrokeTransparency or 0.2
		return make("TextLabel", props)
	end

	local screenFx = gframe({ Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = gui })

	local function flash(color, strength, time)
		if isRemote() then return end
		if not CONFIG.IMPACT_FRAMES then return end
		local f = gframe({ Size = UDim2.fromScale(1, 1), BackgroundColor3 = color, BackgroundTransparency = 1 - strength, Parent = screenFx })
		tween(f, time, { BackgroundTransparency = 1 })
		expire(f, time)
	end

	local function speedLines(color, count)
		if isRemote() then return end
		local size = workspace.CurrentCamera.ViewportSize
		local reach = size.Magnitude / 2
		for _ = 1, math.floor(count * CONFIG.PARTICLES) do
			local angle = random:NextNumber(0, math.pi * 2)
			local length = random:NextNumber(reach * 0.25, reach * 0.6)
			local distance = reach - length * 0.4
			local f = gframe({
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, math.cos(angle) * distance, 0.5, math.sin(angle) * distance),
				Size = UDim2.fromOffset(length, random:NextNumber(1, 5)),
				Rotation = math.deg(angle),
				BackgroundColor3 = color,
				Parent = screenFx,
			})
			make("UIGradient", { Transparency = NumberSequence.new(1, 0), Rotation = 0, Parent = f })
			tween(f, 0.3, { BackgroundTransparency = 1, Size = UDim2.fromOffset(length * 0.3, 1) })
			expire(f, 0.3)
		end
	end

	local shakePower = 0
	local fovKick = 0
	local fovZoom = 0
	local appliedShake = CFrame.identity
	local appliedFov = 0
	local camPull = 0
	local camPullPoint = Vector3.zero
	local camBound = false

	local function shake(power)
		if isRemote() then return end
		shakePower = math.max(shakePower, power * CONFIG.SHAKE)
	end

	local function kick(amount)
		if isRemote() then return end
		fovKick = amount
	end

	local function bindCamera()
		if camBound then return end
		camBound = true
		RunService:BindToRenderStep("GojoCamPre", Enum.RenderPriority.Camera.Value - 1, function()
			local camera = workspace.CurrentCamera
			camera.CFrame = camera.CFrame * appliedShake:Inverse()
			camera.FieldOfView = camera.FieldOfView - appliedFov
			appliedShake, appliedFov = CFrame.identity, 0
		end)
		RunService:BindToRenderStep("GojoCamPost", Enum.RenderPriority.Camera.Value + 1, function(dt)
			local camera = workspace.CurrentCamera
			shakePower = shakePower * math.exp(-6 * dt)
			fovKick = fovKick * math.exp(-7 * dt)
			local base = camera.CFrame
			local result = base
			local offset = camPullPoint - base.Position
			if math.abs(camPull) > 0.001 and offset.Magnitude > 1 then
				local amount = camPull * CONFIG.AZUL_CAMERA_PULL
				local turned = base.Rotation:Lerp(CFrame.lookAt(base.Position, camPullPoint).Rotation, math.clamp(amount * 0.22, 0, 1))
				local move = offset.Unit * math.min(4.5, offset.Magnitude * 0.2) * amount
				result = CFrame.new(base.Position + move) * turned
			end
			if shakePower > 0.01 then
				local a = math.rad(shakePower)
				result = result * CFrame.Angles(random:NextNumber(-a, a), random:NextNumber(-a, a), random:NextNumber(-a, a) * 2)
			end
			if result ~= base then
				appliedShake = base:ToObjectSpace(result)
				camera.CFrame = result
			end
			local before = camera.FieldOfView
			camera.FieldOfView = before + fovKick + fovZoom
			appliedFov = camera.FieldOfView - before
		end)
	end

	local function unbindCamera()
		if not camBound then return end
		camBound = false
		pcall(function() RunService:UnbindFromRenderStep("GojoCamPre") end)
		pcall(function() RunService:UnbindFromRenderStep("GojoCamPost") end)
		local camera = workspace.CurrentCamera
		if camera then
			camera.CFrame = camera.CFrame * appliedShake:Inverse()
			camera.FieldOfView = camera.FieldOfView - appliedFov
		end
		appliedShake, appliedFov = CFrame.identity, 0
		shakePower, fovKick, fovZoom, camPull = 0, 0, 0, 0
	end

	local gradeToken = 0

	local function impactFrames(color, targets)
		if isRemote() then return end
		if not CONFIG.IMPACT_FRAMES then return end
		gradeToken = gradeToken + 1
		local token = gradeToken
		task.spawn(function()
			local highlights = {}
			for _, model in ipairs(targets or {}) do
				table.insert(highlights, make("Highlight", {
					Adornee = model, FillTransparency = 0, OutlineTransparency = 0,
					DepthMode = Enum.HighlightDepthMode.Occluded, Parent = fx,
				}))
			end
			local steps = {
				{ -1, 3, 0.1, WHITE, BLACK, WHITE },
				{ -1, -3, 0.2, WHITE, WHITE, BLACK },
				{ -0.4, 1.2, 0.05, color, BLACK, color },
			}
			for _, s in ipairs(steps) do
				if token ~= gradeToken or not alive then break end
				grade.Saturation, grade.Contrast, grade.Brightness, grade.TintColor = s[1], s[2], s[3], s[4]
				grade.Enabled = true
				for _, h in ipairs(highlights) do
					h.FillColor, h.OutlineColor = s[5], s[6]
				end
				task.wait(0.055)
			end
			for _, h in ipairs(highlights) do h:Destroy() end
			if token == gradeToken and grade.Parent then grade.Enabled = false end
		end)
	end

	local function callout(text, color, subtitle)
		if isRemote() then return end
		local holder = gframe({ Size = UDim2.fromScale(1, 0.22), Position = UDim2.fromScale(0, 0.62), BackgroundTransparency = 1, Parent = screenFx })
		local main = glabel({
			Size = UDim2.fromScale(1, 0.62), Text = text, TextColor3 = WHITE, TextScaled = true,
			TextStrokeColor3 = color, TextStrokeTransparency = 0, Parent = holder,
		})
		local scale = make("UIScale", { Scale = 2.2, Parent = main })
		tween(scale, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
		local sub = glabel({
			Size = UDim2.fromScale(1, 0.26), Position = UDim2.fromScale(0, 0.66),
			Text = subtitle or "", TextColor3 = color, TextScaled = true, Parent = holder,
		})
		task.delay(1.1, function()
			if not holder.Parent then return end
			tween(main, 0.3, { TextTransparency = 1, TextStrokeTransparency = 1 })
			tween(sub, 0.3, { TextTransparency = 1, TextStrokeTransparency = 1 })
			expire(holder, 0.3)
		end)
	end

	local function letterbox(scope)
		if isRemote() then return function() end end
		local top = gframe({ Size = UDim2.fromScale(1, 0), BackgroundColor3 = BLACK, Parent = screenFx })
		local bottom = gframe({ Size = UDim2.fromScale(1, 0), AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), BackgroundColor3 = BLACK, Parent = screenFx })
		tween(top, 0.35, { Size = UDim2.fromScale(1, 0.1) })
		tween(bottom, 0.35, { Size = UDim2.fromScale(1, 0.1) })
		local closed = false
		local function close()
			if closed then return end
			closed = true
			tween(top, 0.3, { Size = UDim2.fromScale(1, 0) })
			tween(bottom, 0.3, { Size = UDim2.fromScale(1, 0) })
			expire(top, 0.3)
			expire(bottom, 0.3)
		end
		table.insert(scope.cleanups, close)
		return close
	end

	local function fase(nome, habilidade)
		if isRemote() then return end
		local cb = G.aoFase
		if type(cb) == "function" then
			task.spawn(function() pcall(cb, nome, habilidade) end)
		end
	end

	local function characterModel(p)
		local model = p:FindFirstAncestorOfClass("Model")
		while model do
			if model:FindFirstChildOfClass("Humanoid") then return model end
			model = model:FindFirstAncestorOfClass("Model")
		end
		return nil
	end

	local function excluidos()
		local lista = { fx }
		if player.Character then table.insert(lista, player.Character) end
		for _, nome in ipairs({ "DynamicFingersFolder", "PegarFolder", "DynamicClonesFolder", "EMOTEZ_ITENS", "TeleporteVFX" }) do
			local f = workspace:FindFirstChild(nome)
			if f then table.insert(lista, f) end
		end
		return lista
	end

	local function targetsInRadius(position, radius)
		if isRemote() then return {}, {} end
		local params = OverlapParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = excluidos()
		local found, models, seen = {}, {}, {}
		for _, p in ipairs(workspace:GetPartBoundsInRadius(position, radius, params)) do
			local root = p.AssemblyRootPart
			if root and not root.Anchored and not seen[root] then
				seen[root] = true
				local model = characterModel(root)
				if not (model and Players:GetPlayerFromCharacter(model)) then
					table.insert(found, root)
					if model and #models < 8 then table.insert(models, model) end
				end
			end
		end
		return found, models
	end

	local function pushAway(center, radius, speed)
		if isRemote() then return 0, {} end
		local parts, models = targetsInRadius(center, radius)
		for _, p in ipairs(parts) do
			local offset = p.Position - center
			local dir = offset.Magnitude > 0.1 and offset.Unit or Vector3.yAxis
			p.AssemblyLinearVelocity = dir * speed + Vector3.new(0, speed * 0.35, 0)
		end
		return #parts, models
	end

	local function rayParams()
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = excluidos()
		return params
	end

	local function aimPoint(maxDistance)
		local camera = workspace.CurrentCamera
		local origin = camera.CFrame.Position
		local direction = camera.CFrame.LookVector * maxDistance
		local hit = workspace:Raycast(origin, direction, rayParams())
		return hit and hit.Position or origin + direction
	end

	local function aimDirection(from)
		local rl = remoteLook()
		if rl then return rl end
		local offset = aimPoint(300) - from
		if offset.Magnitude < 1 then return workspace.CurrentCamera.CFrame.LookVector end
		return offset.Unit
	end

	local function face(root)
		if isRemote() then return end
		if not CONFIG.VIRAR_PARA_CAMERA then return end
		local look = workspace.CurrentCamera.CFrame.LookVector * Vector3.new(1, 0, 1)
		if look.Magnitude > 0.05 then
			root.CFrame = CFrame.lookAt(root.Position, root.Position + look)
		end
	end

	local function during(scope, seconds, step)
		local elapsed = 0
		while scope.ok() and elapsed < seconds do
			local dt = RunService.Heartbeat:Wait()
			if not scope.ok() then break end
			elapsed = elapsed + dt
			if step(dt, elapsed) == false then break end
		end
		return scope.ok()
	end

	local function own(scope, instance)
		table.insert(scope.cleanups, function() instance:Destroy() end)
		return instance
	end

	local function inward(center, color, radius)
		local from = center + random:NextUnitVector() * radius
		segment(from, from:Lerp(center, 0.35), color, 0.2, 0.15)
	end

	local function explosion(position, color, accent, radius, power, silent)
		local _, models = pushAway(position, radius, power)
		impactFrames(color, models)
		if not silent then
			sound("impact", 1, 1)
			sound("impact", 0.8, 0.6)
		end
		flash(color, 0.55, 0.35)
		speedLines(WHITE, 40)
		shake(4)
		kick(14)
		local core = orb(position, radius * 0.3, WHITE)
		light(core, color, 60, 8)
		fade(core, 0.25, radius * 0.9)
		fade(orb(position, radius * 0.4, color, 0.2), 0.5, radius * 1.7)
		fade(orb(position, radius * 0.5, accent, 0.6), 0.7, radius * 2.4)
		ring(CFrame.new(position), 3, radius * 1.8, accent, 0.55, 1.2)
		ring(CFrame.new(position) * CFrame.Angles(math.rad(65), 0, math.rad(20)), 2, radius * 1.4, color, 0.45, 0.7)
		burst(position, color, 90, 90, 3)
		burst(position, accent, 40, 50, 1.6)
		burst(position, Color3.fromRGB(80, 80, 90), 25, 30, 8, SMOKE)
		arcs(position, radius, accent, 10)
		debris(position, Color3.fromRGB(60, 55, 65), 22)
	end

	local function handPosition(char, root, side)
		if CONFIG.SEGUIR_MAOS then
			local prefix = side > 0 and "Right" or "Left"
			local hand = char:FindFirstChild(prefix .. "Hand")
			if hand then return hand.Position end
			local arm = char:FindFirstChild(prefix .. " Arm")
			if arm then return arm.CFrame:PointToWorldSpace(Vector3.new(0, -1.1, 0)) end
		end
		return root.CFrame:PointToWorldSpace(Vector3.new(side * 1.4, 0.9, -1.8))
	end

	local function palmPoint(char, root)
		if CONFIG.SEGUIR_MAOS then
			return (handPosition(char, root, -1) + handPosition(char, root, 1)) / 2 + root.CFrame.LookVector * 0.9 + root.CFrame.UpVector * 0.5
		end
		return root.CFrame:PointToWorldSpace(CONFIG.AZUL_POSICAO)
	end

	local function windVortex(scope, amount)
		local streaks = {}
		for i = 1, math.max(8, math.floor(amount * CONFIG.PARTICLES)) do
			local holder = own(scope, part({ Size = Vector3.one * 0.05, Transparency = 1 }))
			local a = make("Attachment", { Parent = holder })
			local b = make("Attachment", { Parent = holder })
			local trail = make("Trail", {
				Attachment0 = a, Attachment1 = b, FaceCamera = true, Enabled = false,
				Lifetime = random:NextNumber(0.22, 0.45), MinLength = 0.05,
				Texture = CONFIG.WIND_TEXTURE,
				TextureMode = Enum.TextureMode.Stretch,
				TextureLength = 1,
				LightEmission = 0.25, LightInfluence = 0,
				Color = ColorSequence.new(Color3.new(1, 1, 1)),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, CONFIG.WIND_TRANSPARENCY),
					NumberSequenceKeypoint.new(0.5, math.min(1, CONFIG.WIND_TRANSPARENCY + 0.2)),
					NumberSequenceKeypoint.new(1, 1),
				}),
				WidthScale = NumberSequence.new(1, 0),
				Parent = holder,
			})
			streaks[i] = { holder = holder, a = a, b = b, trail = trail, x = 1, delay = random:NextNumber(0, 0.6) }
		end

		return function(dt, center, reach, inner)
			for _, w in ipairs(streaks) do
				if w.delay > 0 then
					w.delay = w.delay - dt
				else
					if w.x >= 1 then
						w.x = 0
						w.trail.Enabled = false
						w.trail:Clear()
						w.axis = (random:NextUnitVector() * 0.8 + Vector3.yAxis).Unit
						w.u = w.axis:Cross(math.abs(w.axis.X) < 0.9 and Vector3.xAxis or Vector3.zAxis).Unit
						w.v = w.axis:Cross(w.u)
						w.angle = random:NextNumber(0, math.pi * 2)
						w.start = random:NextNumber(0.5, 1)
						w.height = random:NextNumber(-0.45, 0.45)
						w.time = random:NextNumber(0.5, 1.1)
						local width = random:NextNumber(0.6, 2) * math.clamp(reach / 25, 0.15, 1.3)
						w.a.Position = Vector3.new(0, width / 2, 0)
						w.b.Position = Vector3.new(0, -width / 2, 0)
						w.fresh = true
					end
					w.x = math.min(1, w.x + dt / w.time)
					local left = 1 - w.x
					local radius = inner + (reach * w.start - inner) * left ^ 1.6
					w.angle = w.angle + dt * (3 + 11 * w.x * w.x)
					local at = center
						+ (w.u * math.cos(w.angle) + w.v * math.sin(w.angle)) * radius
						+ w.axis * (w.height * reach * left * left)
					w.holder.CFrame = CFrame.new(at)
					if w.fresh then
						w.fresh = false
					else
						w.trail.Enabled = true
					end
				end
			end
		end
	end

	local LAPSE_SHELLS = {
		{ color = CYAN, scale = 0.7, transparency = 0.72 },
		{ color = LIGHT_BLUE, scale = 0.86, transparency = 0.7 },
		{ color = BLUE, scale = 1, transparency = 0.66 },
	}
	local LAPSE_CORE_SCALE = 0.5
	local OUTLINE_SEGMENTS = 28

	local function lapseOrb(scope, position)
		local core = own(scope, orb(position, 0.1, WHITE, CONFIG.AZUL_CORE_TRANSPARENCY))
		local shells = {}
		for i, def in ipairs(LAPSE_SHELLS) do
			local shell = own(scope, orb(position, 0.1, def.color, def.transparency))
			shell.Material = CONFIG.AZUL_SHELL_MATERIAL
			shells[i] = shell
		end
		local outlines = {}
		if CONFIG.AZUL_SHELL_OUTLINE then
			for i, def in ipairs(LAPSE_SHELLS) do
				local list = {}
				for k = 1, OUTLINE_SEGMENTS do
					list[k] = own(scope, part({ Size = Vector3.one * 0.1, Position = position, Color = def.color, Transparency = 0.05 }))
				end
				outlines[i] = list
			end
		end
		local lapse = { core = core, shells = shells }

		function lapse.update(at, diameter)
			local now = os.clock()
			core.Position = at
			core.Size = Vector3.one * diameter * LAPSE_CORE_SCALE
			for i, shell in ipairs(shells) do
				local pulse = 1 + math.sin(now * 11 + i * 2.1) * 0.035
				local d = diameter * LAPSE_SHELLS[i].scale * pulse
				shell.Position = at
				shell.Size = Vector3.one * d

				local list = outlines[i]
				if list then
					local r = d / 2
					local thick = math.max(0.06, diameter * 0.02)
					local spin = CFrame.new(at) * CFrame.Angles(i * 1.1, now * (i % 2 == 0 and -1 or 1) * (1.5 + i), i * 0.7)
					for k, p in ipairs(list) do
						p.Size = Vector3.new(thick, thick, 2 * math.pi * r / #list * 1.1)
						p.CFrame = spin * CFrame.Angles(0, k / #list * math.pi * 2, 0) * CFrame.new(r, 0, 0)
					end
				end
			end
		end

		function lapse.hide()
			core.Transparency = 1
			for _, shell in ipairs(shells) do shell.Transparency = 1 end
			for _, list in ipairs(outlines) do
				for _, p in ipairs(list) do p.Transparency = 1 end
			end
		end

		return lapse
	end

	local function claimSimulation()
		if isRemote() then return function() end, function() end end
		local previous
		pcall(function() previous = gethiddenproperty(player, "SimulationRadius") end)
		local function apply()
			pcall(function() sethiddenproperty(player, "SimulationRadius", 1e9) end)
			pcall(function() player.MaximumSimulationRadius = 1e9 end)
			if setsimulationradius then pcall(setsimulationradius, 1e9, 1e9) end
		end
		local function release()
			if previous then pcall(function() sethiddenproperty(player, "SimulationRadius", previous) end) end
		end
		apply()
		return apply, release
	end

	local function debrisSource(hit)
		local instance = hit.Instance
		if instance:IsA("Terrain") then
			return workspace.Terrain:GetMaterialColor(hit.Material), hit.Material, nil
		end
		return instance.Color, instance.Material, instance
	end

	local function newDebrisState()
		return { list = {}, taken = {}, takenCount = 0, spawned = 0 }
	end

	local function restoreTaken(state)
		for source, saved in pairs(state.taken) do
			if source.Parent then
				source.LocalTransparencyModifier = saved.modifier
				source.CanCollide = saved.collide
			end
		end
		table.clear(state.taken)
		state.takenCount = 0
	end

	local function copyOf(source)
		local ok, copy = pcall(function() return source:Clone() end)
		if not ok or not copy then return nil end
		for _, d in ipairs(copy:GetDescendants()) do
			if d:IsA("LuaSourceContainer") or d:IsA("JointInstance") or d:IsA("Constraint") or d:IsA("Attachment") then
				d:Destroy()
			end
		end
		copy.Anchored = true
		copy.CanCollide = false
		copy.CanQuery = false
		copy.CanTouch = false
		copy.CastShadow = false
		copy.Parent = fx
		return copy
	end

	local function spawnDebris(scope, state, position, reach, clock, orbitSize)
		if isRemote() then return end
		local flat = Vector3.new(random:NextNumber(-1, 1), 0, random:NextNumber(-1, 1))
		if flat.Magnitude < 0.05 then return end
		local origin = position + flat.Unit * random:NextNumber(0, reach)
		local hit = workspace:Raycast(origin, Vector3.new(0, -(reach + 10), 0), rayParams())
		if not hit or position.Y - hit.Position.Y > reach then return end
		local instance = hit.Instance
		if not instance.Anchored or instance.Transparency > 0.9 or characterModel(instance) then return end

		local color, material, source = debrisSource(hit)
		local piece
		local realSource
		if source and not state.taken[source] and state.takenCount < CONFIG.AZUL_MAX_REAL
			and math.max(source.Size.X, source.Size.Y, source.Size.Z) <= CONFIG.AZUL_PART_MAX then
			piece = copyOf(source)
			if piece then
				realSource = source
				state.taken[source] = { modifier = source.LocalTransparencyModifier, collide = source.CanCollide }
				state.takenCount = state.takenCount + 1
				source.LocalTransparencyModifier = 1
				source.CanCollide = false
			end
		end
		if not piece then
			piece = part({
				Size = Vector3.one * random:NextNumber(0.5, 1.8),
				CFrame = CFrame.new(hit.Position + Vector3.new(0, 0.3, 0)) * CFrame.Angles(random:NextNumber(0, 6), random:NextNumber(0, 6), 0),
				Color = color,
				Material = material,
			})
		end
		own(scope, piece)

		local list = state.list
		if #list >= math.max(8, math.floor(CONFIG.AZUL_MAX_DEBRIS * CONFIG.PARTICLES)) then
			local oldest = table.remove(list, 1)
			oldest.part:Destroy()
		end
		table.insert(list, {
			part = piece,
			axis = (random:NextUnitVector() + Vector3.yAxis * 1.4).Unit,
			phase = random:NextNumber(0, 6.3),
			radius = random:NextNumber(orbitSize * 0.8, orbitSize * 2.2),
			speed = random:NextNumber(3, 7),
			spin = random:NextUnitVector(),
			born = clock,
			real = realSource ~= nil,
		})
		state.spawned = state.spawned + 1
		if state.spawned % 3 == 0 then
			burst(hit.Position, color, 4, 12, 3, SMOKE)
		end
	end

	local function azul(scope, root, char)
		local ab = scope.ab

		fase("azulCriar", ab.nome)
		local S = remoteState() or KAME
		S.azulT0, S.azulAlvo = os.clock(), nil
		table.insert(scope.cleanups, function() S.azulT0, S.azulAlvo = nil, nil end)
		face(root)
		local wind = windVortex(scope, 44)
		local lapse = lapseOrb(scope, palmPoint(char, root))
		light(lapse.core, BLUE, 40, 6)
		sound("charge", 0.9, 0.9)
		callout("AZUL", BLUE, "術式順転「蒼」")
		local carga = CONFIG.AZUL_CARGA
		local amount, nextArc, chargeSize = 0, 0, 0.3
		if not during(scope, carga, function(dt, t)
			face(root)
			amount = math.min(1, t / carga)
			local grow = math.min(1, t / 0.65)
			local at = palmPoint(char, root)
			wind(dt, at, 5 + amount * 11, 0.3)

			if random:NextNumber() < 0.5 then
				lightning(handPosition(char, root, random:NextNumber() < 0.5 and -1 or 1), at, CYAN, 0.35, 0.1)
			end
			chargeSize = 0.3 + grow * 0.9 + amount * 0.9 + math.sin(t * 38) * 0.12
			lapse.update(at, chargeSize)
			inward(at, CYAN, 2 + amount * 5)
			if t > nextArc then
				nextArc = t + 0.09
				arcs(at, 1 + amount * 2, CYAN, 2)
			end
			if not isRemote() then fovZoom = -9 * amount end
			shake(amount * 0.4)
		end) then return end
		if not isRemote() then fovZoom = 0 end

		fase("azulSoltar", ab.nome)
		if not during(scope, 0.14, function(dt)
			face(root)
			local at = palmPoint(char, root)
			wind(dt, at, 14, 0.5)
			lapse.update(at, chargeSize)
		end) then return end
		sound("release", 1, 0.7)
		impactFrames(BLUE)
		speedLines(CYAN, 35)
		kick(14)
		shake(2.5)

		local size = 5 + amount * 4

		local startSize = chargeSize

		local dstate = newDebrisState()
		local nextDebris = 0
		local claim, releaseClaim = claimSimulation()

		local function orbit(axis, angle)
			local u = axis:Cross(math.abs(axis.X) < 0.9 and Vector3.xAxis or Vector3.zAxis).Unit
			local v = axis:Cross(u)
			return u * math.cos(angle) + v * math.sin(angle), v * math.cos(angle) - u * math.sin(angle)
		end

		local position, velocity = lapse.core.Position, aimDirection(lapse.core.Position) * 90
		local bodies, count = {}, 0
		local nextScan, clock, nextRing = 0, 0, 0
		local collapsing = false
		local radius = CONFIG.AZUL_RADIUS

		table.insert(scope.cleanups, function()
			ab.controlando, ab.fire = false, false
			restoreTaken(dstate)
			releaseClaim()
			for _, body in pairs(bodies) do
				if body.humanoid and body.humanoid.Parent and body.humanoid.Health > 0 then
					body.humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
				end
			end
		end)

		local ghosted = {}
		local function ghost(rootPart)
			if not CONFIG.AZUL_FANTASMA then return end
			local ok, parts = pcall(rootPart.GetConnectedParts, rootPart, true)
			if not ok then parts = { rootPart } end
			for i, q in ipairs(parts) do
				if i > 48 then break end
				if ghosted[q] == nil then
					ghosted[q] = q.CanCollide
					q.CanCollide = false
				end
			end
		end
		local function unghost()
			for q, was in pairs(ghosted) do
				if q.Parent then q.CanCollide = was end
			end
			table.clear(ghosted)
		end
		table.insert(scope.cleanups, unghost)

		local function soltarLocal()
			for p, body in pairs(bodies) do
				if body.isLocal then
					body.isLocal = false
					if p.Parent then
						p.Anchored = false
						p.AssemblyLinearVelocity = body.vel
					end
				end
			end
		end
		table.insert(scope.cleanups, soltarLocal)

		local function capture()
			for _, p in ipairs(targetsInRadius(position, radius)) do
				if count >= CONFIG.AZUL_MAX_BODIES then break end
				if not bodies[p] then
					ghost(p)
					local model = characterModel(p)
					local humanoid = model and model:FindFirstChildOfClass("Humanoid")
					if humanoid then humanoid:ChangeState(Enum.HumanoidStateType.Physics) end
					count = count + 1
					bodies[p] = {
						humanoid = humanoid,
						axis = (random:NextUnitVector() + Vector3.yAxis * 1.4).Unit,
						phase = random:NextNumber(0, 6.3),
						radius = size * 0.6 + random:NextNumber(1, 7) + math.min(p.Size.Magnitude * 0.4, 12),
						speed = random:NextNumber(2.5, 5.5),
						tumble = random:NextUnitVector() * random:NextNumber(2, 8),
						age = 0,
						vel = p.AssemblyLinearVelocity,
						isLocal = CONFIG.AZUL_ANCORA_LOCAL,
					}
					if CONFIG.AZUL_ANCORA_LOCAL then p.Anchored = true end
				end
			end
		end

		local function simulate(dt)
			clock = clock + dt
			wind(dt, position, math.min(radius * 0.7, 20 + size * 3), size * 0.45)
			local grown = startSize + (size - startSize)
				* TweenService:GetValue(math.min(1, clock / 0.35), Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			lapse.update(position, grown)

			local lean = CFrame.Angles(math.clamp(velocity.Z / 120, -1, 1), 0, math.clamp(-velocity.X / 120, -1, 1))

			local ground = workspace:Raycast(position, Vector3.new(0, -45, 0), rayParams())

			nextDebris = nextDebris - dt
			if nextDebris <= 0 and not collapsing then
				nextDebris = 0.06
				spawnDebris(scope, dstate, position, CONFIG.AZUL_GROUND_REACH, clock, size)
			end
			for _, c in ipairs(dstate.list) do
				local age = clock - c.born
				local dir = orbit(c.axis, c.phase + clock * c.speed)
				local goal = position + dir * c.radius
				local rate = 1.5 + math.min(age, 1.5) * 3
				local at = c.part.Position:Lerp(goal, 1 - math.exp(-dt * rate))
				c.part.CFrame = CFrame.new(at) * CFrame.fromAxisAngle(c.spin, clock * c.speed)
			end

			claim()
			nextScan = nextScan - dt
			if nextScan <= 0 then
				nextScan = 0.08
				capture()
			end
			for p, body in pairs(bodies) do
				if not p.Parent or (p.Anchored and not body.isLocal) then
					bodies[p] = nil
					count = count - 1
				elseif body.isLocal then
					body.age = body.age + dt
					body.radius = math.max(size * 0.55, body.radius - dt * 0.7)
					local dir, tangent = orbit(body.axis, body.phase + clock * body.speed)
					local goal = position + dir * body.radius
					local forca = CONFIG.AZUL_FORCA
					local wanted = (goal - p.Position) * 6 * forca + tangent * body.radius * body.speed + velocity * 0.8
					local teto = 230 * forca
					if wanted.Magnitude > teto then wanted = wanted.Unit * teto end
					local grip = 1 - math.exp(-dt * (6 + 18 * math.min(1, body.age * 3)) * forca)
					body.vel = body.vel:Lerp(wanted, grip)
					local cf = p.CFrame
					local spin = body.tumble.Magnitude > 0.01 and CFrame.fromAxisAngle(body.tumble.Unit, body.tumble.Magnitude * dt) or CFrame.identity
					p.CFrame = CFrame.new(cf.Position + body.vel * dt) * (spin * cf.Rotation)
				else
					body.age = body.age + dt
					body.radius = math.max(size * 0.55, body.radius - dt * 0.7)
					local dir, tangent = orbit(body.axis, body.phase + clock * body.speed)
					local goal = position + dir * body.radius
					local forca = CONFIG.AZUL_FORCA
					local wanted = (goal - p.Position) * 6 * forca + tangent * body.radius * body.speed + velocity * 0.8
					local teto = 230 * forca
					if wanted.Magnitude > teto then wanted = wanted.Unit * teto end
					local grip = 1 - math.exp(-dt * (6 + 18 * math.min(1, body.age * 3)) * forca)
					p.AssemblyLinearVelocity = p.AssemblyLinearVelocity:Lerp(wanted, grip) + Vector3.new(0, workspace.Gravity * dt, 0)
					p.AssemblyAngularVelocity = p.AssemblyAngularVelocity:Lerp(body.tumble, grip)
				end
			end

			inward(position, CYAN, size * 3)
			inward(position, BLUE, size * 2)
			if clock > nextRing then
				nextRing = clock + 0.2
				ring(CFrame.new(position) * lean, size * 2.6, size * 0.5, BLUE, 0.4, 0.3)
				arcs(position, size * 1.1, CYAN, 3)
				if ground then
					burst(ground.Position, (debrisSource(ground)), 4, 14, 4, SMOKE)
				end
			end
			if (root.Position - position).Magnitude < 50 then shake(0.45) end
		end

		fase("azulControla", ab.nome)
		ab.controlando, ab.fire = true, false

		if not during(scope, CONFIG.AZUL_DURATION, function(dt)
			dt = math.min(dt, 1 / 30)
			face(root)
			local look = remoteLook() or workspace.CurrentCamera.CFrame.LookVector
			local from = root.Position + Vector3.new(0, 3, 0)
			local goal = from + look * CONFIG.AZUL_DISTANCE
			local wall = workspace:Raycast(from, goal - from, rayParams())
			if wall and wall.Instance.Anchored then
				goal = wall.Position + wall.Normal * size * 0.6
			end
			velocity = velocity + (goal - position) * 30 * dt
			velocity = velocity * math.exp(-4.2 * dt)
			position = position + velocity * dt
			S.azulAlvo = position
			simulate(dt)
			return not ab.fire
		end) then return end

		ab.controlando = false
		fase("azulFinal", ab.nome)
		collapsing = true
		sound("charge", 1, 1.5)
		if not isRemote() then camPullPoint = position end
		table.insert(scope.cleanups, function()
			if not isRemote() then camPull, fovZoom = 0, 0 end
		end)

		local fullSize = size
		local nextImplode = 0
		if not during(scope, 0.75, function(dt, t)
			local a = math.min(1, t / 0.75)
			velocity = velocity * math.exp(-10 * dt)
			position = position + velocity * dt
			if not isRemote() then camPullPoint = position end

			size = fullSize * (1 + 0.18 * math.sin(math.min(1, a * 2.5) * math.pi)) * (1 - a ^ 3 * 0.94)
			for _, body in pairs(bodies) do
				body.radius = body.radius * math.exp(-3.5 * a * dt)
			end
			for _, c in ipairs(dstate.list) do
				c.radius = c.radius * math.exp(-4 * a * dt)
			end
			simulate(dt)
			wind(dt * 1.5, position, 24, 0.2)
			if not isRemote() then camPull = a * a end
			if not isRemote() then fovZoom = -7 * a * a * CONFIG.AZUL_CAMERA_PULL end
			if t > nextImplode then
				nextImplode = t + 0.12
				ring(CFrame.lookAt(position, workspace.CurrentCamera.CFrame.Position) * CFrame.Angles(math.pi / 2, 0, 0), 16, 0.5, CYAN, 0.2, 0.2)
			end
			shake(a * 0.7)
		end) then return end

		lapse.hide()
		for _, c in ipairs(dstate.list) do
			tween(c.part, 0.5, { Position = c.part.Position - Vector3.new(0, 8, 0), Transparency = 1, Size = Vector3.one * 0.05 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		end
		soltarLocal()
		local _, models = pushAway(position, fullSize + 8, 28)
		impactFrames(BLUE, models)
		flash(CYAN, 0.3, 0.25)
		sound("impact", 0.9, 1.3)
		sound("ping", 0.7, 0.5)
		local spark = orb(position, 0.5, WHITE)
		light(spark, CYAN, 50, 8)
		fade(spark, 0.18, 5)
		fade(orb(position, 1, CYAN, 0.55), 0.35, fullSize * 2.2)
		ring(CFrame.new(position), 0.5, fullSize * 2.8, WHITE, 0.4, 0.35)
		ring(CFrame.lookAt(position, workspace.CurrentCamera.CFrame.Position) * CFrame.Angles(math.pi / 2, 0, 0), 0.5, fullSize * 2, CYAN, 0.35, 0.3)
		burst(position, CYAN, 45, 45, 1.2)
		shake(2.2)

		during(scope, 0.45, function(_, t)
			local a = math.min(1, t / 0.45)
			local left = (1 - a) ^ 2
			if not isRemote() then camPull = left * math.cos(a * math.pi * 1.5) end
			if not isRemote() then fovZoom = (-7 * left * math.cos(a * math.pi * 2)) * CONFIG.AZUL_CAMERA_PULL end
		end)
		if not isRemote() then camPull, fovZoom = 0, 0 end
	end

	local AZUL_NUCLEO = Color3.fromRGB(2, 10, 36)
	local VERMELHO = Color3.fromRGB(255, 60, 50)
	local VERMELHO_NUCLEO = Color3.fromRGB(36, 4, 4)

	local GLOW_LAYERS = {
		{ 1.12, 0.86 }, { 1.25, 0.90 }, { 1.4, 0.93 }, { 1.6, 0.95 },
		{ 1.85, 0.965 }, { 2.2, 0.975 }, { 2.7, 0.985 },
	}
	local GLOW_ORB = { { 1.12, 0.88 }, { 1.3, 0.93 }, { 1.6, 0.965 }, { 2.1, 0.982 } }

	local function glowCreate(scope, position, diameter, color, defs)
		defs = defs or GLOW_LAYERS
		local layers = { defs = defs }
		if CONFIG.ROXO_GLOW_INTENSITY <= 0 then return layers end
		for i, def in ipairs(defs) do
			local l = own(scope, orb(position, diameter * def[1], color, def[2]))
			layers[i] = l
		end
		return layers
	end

	local function glowSet(layers, position, diameter)
		for i, l in ipairs(layers) do
			l.Position = position
			if diameter then l.Size = Vector3.one * diameter * layers.defs[i][1] end
		end
	end

	local function glowSize(layers, diameter, time, style)
		for i, l in ipairs(layers) do
			tween(l, time, { Size = Vector3.one * diameter * layers.defs[i][1] }, style)
		end
	end

	local function glowDestroy(layers)
		for _, l in ipairs(layers) do l:Destroy() end
	end

	local function glowBloom(scope)
		if CONFIG.ROXO_GLOW_INTENSITY <= 0 then return nil end
		local b = own(scope, make("BloomEffect", { Intensity = 0, Size = 42, Threshold = 0.65, Parent = (isRemote() and fx or Lighting) }))
		tween(b, 0.6, { Intensity = CONFIG.ROXO_GLOW_INTENSITY })
		return b
	end

	local function roxoOrb(scope, position, diameter, core, rim, glow)
		local body = own(scope, orb(position, diameter, core))
		body.Material = Enum.Material.SmoothPlastic
		local shell = own(scope, orb(position, diameter * 1.1, rim))
		shell.Material = Enum.Material.ForceField
		shell.Transparency = 0.5
		local halo = own(scope, orb(position, diameter * 2.2, glow, 0.96))
		light(body, glow, 30, 6)
		local layers = glowCreate(scope, position, diameter, glow, GLOW_ORB)
		return { body = body, shell = shell, halo = halo, glow = layers, diameter = diameter }
	end

	local function roxoMove(o, position)
		o.body.Position = position
		o.shell.Position = position
		o.halo.Position = position
		glowSet(o.glow, position)
	end

	local function roxoSize(o, diameter, time, style)
		tween(o.body, time, { Size = Vector3.one * diameter }, style)
		tween(o.shell, time, { Size = Vector3.one * diameter * 1.1 }, style)
		tween(o.halo, time, { Size = Vector3.one * diameter * 2.2 }, style)
		glowSize(o.glow, diameter, time, style)
	end

	local function roxoDestroy(o)
		o.body:Destroy()
		o.shell:Destroy()
		o.halo:Destroy()
		glowDestroy(o.glow)
	end

	local function tocarId(id, volume, speed)
		local s = make("Sound", {
			SoundId = "rbxassetid://" .. id,
			Volume = (volume or 1) * CONFIG.VOLUME,
			PlaybackSpeed = speed or 1,
			Parent = soundParent(),
		})
		if remoteCtx() then
			s.RollOffMode = Enum.RollOffMode.InverseTapered
			s.RollOffMinDistance = 10
			s.RollOffMaxDistance = 140
		end
		s:Play()
		s.Ended:Connect(function() s:Destroy() end)
		expire(s, 20)
	end

	local function raioVivo(a, b, color, amplitude, espessura, ramificar)
		local dist = (b - a).Magnitude
		if dist < 0.5 then return end
		local dir = (b - a).Unit
		local ref = math.abs(dir.Y) > 0.9 and Vector3.xAxis or Vector3.yAxis
		local u = dir:Cross(ref).Unit
		local v = dir:Cross(u).Unit
		local n = math.max(8, math.floor(dist / 1.2))
		local pts = { a }
		for i = 1, n - 1 do
			local f = i / n
			local env = math.sin(f * math.pi)
			local off = (u * random:NextNumber(-1, 1) + v * random:NextNumber(-1, 1)) * amplitude * env
			table.insert(pts, a:Lerp(b, f + random:NextNumber(-0.25, 0.25) / n) + off)
		end
		table.insert(pts, b)
		local function seg(p0, p1, grossura)
			local len = (p1 - p0).Magnitude
			if len < 0.05 then return end
			local cf = CFrame.lookAt(p0:Lerp(p1, 0.5), p1)
			local glow = part({ Size = Vector3.new(grossura * 2.6, grossura * 2.6, len * 1.15), CFrame = cf, Color = color, Transparency = 0.55 })
			local core = part({ Size = Vector3.new(grossura, grossura, len * 1.15), CFrame = cf, Color = Color3.new(1, 1, 1) })
			tween(glow, 0.14, { Transparency = 1 })
			tween(core, 0.12, { Transparency = 1 })
			expire(glow, 0.16)
			expire(core, 0.16)
		end
		for i = 1, #pts - 1 do
			seg(pts[i], pts[i + 1], espessura)
			if ramificar and i > 1 and i < #pts - 1 and random:NextNumber() < 0.3 then
				local from = pts[i]
				local dirR = (dir + (u * random:NextNumber(-1, 1) + v * random:NextNumber(-1, 1)) * 1.2).Unit
				local mid = from + dirR * dist * 0.12 + (u * random:NextNumber(-1, 1)) * amplitude * 0.3
				local tip = mid + dirR * dist * 0.1 + (v * random:NextNumber(-1, 1)) * amplitude * 0.3
				seg(from, mid, espessura * 0.6)
				seg(mid, tip, espessura * 0.4)
			end
		end
	end

	local function raiosMundo(center, radius, color, count)
		local desenhados = 0
		for _ = 1, math.ceil(count * CONFIG.PARTICLES) * 3 do
			if desenhados >= math.ceil(count * CONFIG.PARTICLES) then break end
			local dir = random:NextUnitVector()
			local hit = workspace:Raycast(center, dir * radius * 1.6, rayParams())
			if hit then
				desenhados = desenhados + 1
				raioVivo(center, hit.Position, color, radius * 0.12, 0.12, true)
				local tang = hit.Normal:Cross(random:NextUnitVector())
				if tang.Magnitude > 0.05 then
					raioVivo(hit.Position, hit.Position + tang.Unit * radius * 0.5, color, radius * 0.05, 0.08, false)
				end
				if random:NextNumber() < 0.4 then
					pushAway(hit.Position, 5, 22)
				end
			end
		end
	end

	local function roxoImpact(color, targets, caster)
		if isRemote() then return end
		if not CONFIG.IMPACT_FRAMES then return end
		gradeToken = gradeToken + 1
		local token = gradeToken
		task.spawn(function()
			local highlights = {}
			local lista = {}
			for _, model in ipairs(targets or {}) do table.insert(lista, model) end
			if caster then table.insert(lista, caster) end
			for _, model in ipairs(lista) do
				table.insert(highlights, make("Highlight", {
					Adornee = model, FillTransparency = 0, OutlineTransparency = 0,
					DepthMode = Enum.HighlightDepthMode.Occluded, Parent = fx,
				}))
			end
			local steps = {
				{ -1, 3, 0.15, WHITE, BLACK, WHITE },
				{ -1, -3, 0.25, WHITE, WHITE, BLACK },
				{ -1, 3, 0.15, WHITE, BLACK, WHITE },
				{ -1, -3, 0.25, WHITE, WHITE, BLACK },
				{ -0.4, 1.5, 0.1, color, BLACK, color },
			}
			for _, st in ipairs(steps) do
				if token ~= gradeToken or not alive then break end
				grade.Saturation, grade.Contrast, grade.Brightness, grade.TintColor = st[1], st[2], st[3], st[4]
				grade.Enabled = true
				for _, h in ipairs(highlights) do
					h.FillColor, h.OutlineColor = st[5], st[6]
				end
				task.wait(0.07)
			end
			for _, h in ipairs(highlights) do h:Destroy() end
			if token == gradeToken and grade.Parent then grade.Enabled = false end
		end)
	end

	local function roxo(scope, root)
		local closeBars = letterbox(scope)
		local tint = own(scope, make("ColorCorrectionEffect", { Parent = (isRemote() and fx or Lighting) }))
		tween(tint, 0.5, { Brightness = -0.25, Contrast = 0.25, Saturation = -0.3 })
		face(root)
		local vento = windVortex(scope, 14)
		glowBloom(scope)

		local function hand(x, y, z)
			return root.CFrame:PointToWorldSpace(Vector3.new(x, y, z))
		end
		local blue = roxoOrb(scope, hand(-5, 1, CONFIG.ROXO_ORBS_Z), 0.2, AZUL_NUCLEO, CYAN, BLUE)
		local red = roxoOrb(scope, hand(5, 1, CONFIG.ROXO_ORBS_Z), 0.2, VERMELHO_NUCLEO, ORANGE, VERMELHO)
		roxoSize(blue, 4, 0.5, Enum.EasingStyle.Back)
		roxoSize(red, 4, 0.5, Enum.EasingStyle.Back)

		fase("roxoJunta", scope.ab.nome)
		sound("charge", 1, 0.8)
		callout("AZUL  +  VERMELHO", PURPLE, "虚式")
		during(scope, CONFIG.ROXO_JUNTA, function(dt, t)
			face(root)
			if not isRemote() then root.AssemblyLinearVelocity = Vector3.zero end
			local bp = hand(-5, 1 + math.sin(t * 6) * 0.4, CONFIG.ROXO_ORBS_Z)
			local rp = hand(5, 1 - math.sin(t * 6) * 0.4, CONFIG.ROXO_ORBS_Z)
			roxoMove(blue, bp)
			roxoMove(red, rp)
			vento(dt, hand(0, 1, CONFIG.ROXO_ORBS_Z), 6, 1.5)
			inward(bp, CYAN, 4)
			inward(rp, ORANGE, 4)
			if not isRemote() then fovZoom = -14 * math.min(1, t / CONFIG.ROXO_JUNTA) end
			shake(0.4)
		end)

		fase("roxoFunde", scope.ab.nome)
		sound("charge", 1, 1.3)
		local nextArc = 0
		during(scope, CONFIG.ROXO_FUNDE, function(dt, t)
			face(root)
			if not isRemote() then root.AssemblyLinearVelocity = Vector3.zero end
			local a = math.min(1, t / CONFIG.ROXO_FUNDE)
			local spread = 5 * (1 - a * a)
			local angle = a * a * math.pi * 6
			local offset = Vector3.new(math.cos(angle) * spread, math.sin(angle) * spread * 0.5, 0)
			local depth = CONFIG.ROXO_ORBS_Z + 2 * a
			roxoMove(blue, hand(-offset.X, 1 - offset.Y, depth))
			roxoMove(red, hand(offset.X, 1 + offset.Y, depth))
			vento(dt, hand(0, 1, depth), 6 + a * 4, 1.5)
			if t > nextArc then
				nextArc = t + 0.07
				raioVivo(blue.body.Position, red.body.Position, PINK, 1.6, 0.2, true)
				raiosMundo(hand(0, 1, depth), 4 + a * 8, PINK, 3)
			end
			shake(0.5 + a * 1.5)
		end)
		if not scope.ok() then return end
		roxoDestroy(blue)
		roxoDestroy(red)

		local position = hand(0, 1.5, CONFIG.ROXO_NASCE_Z)
		impactFrames(PURPLE)
		flash(WHITE, 0.9, 0.5)
		sound("impact", 1, 1.4)
		local core = own(scope, orb(position, 1, WHITE))
		local inner = own(scope, orb(position, 2, PURPLE, 0.2))
		local outer = own(scope, orb(position, 3, PINK, 0.93))
		local aura = glowCreate(scope, position, 3, PURPLE)
		light(inner, PURPLE, 60, 8)
		tween(core, 0.45, { Size = Vector3.one * 7 }, Enum.EasingStyle.Back)
		tween(inner, 0.45, { Size = Vector3.one * 12 }, Enum.EasingStyle.Back)
		tween(outer, 0.45, { Size = Vector3.one * 18 }, Enum.EasingStyle.Back)
		glowSize(aura, 12, 0.45, Enum.EasingStyle.Back)
		ring(CFrame.new(position), 2, 24, PINK, 0.5, 0.8)
		if not during(scope, CONFIG.ROXO_CARGA, function(dt)
			inward(position, PINK, 20)
			vento(dt, position, 18, 7)
			raiosMundo(position, 10, PURPLE, 2)
			shake(1.5)
		end) then return end

		fase("roxoSolta", scope.ab.nome)
		callout("ROXO", PURPLE, "虚式「茈」")
		local direction = root.CFrame.LookVector
		local _, models = targetsInRadius(position + direction * 25, 30)
		roxoImpact(PURPLE, models, root.Parent)
		flash(PURPLE, 0.7, 0.4)
		tocarId("99096916544234", 1.2, 1)
		speedLines(PINK, 70)
		if not isRemote() then fovZoom = 0 end
		kick(30)
		shake(5)
		closeBars()
		tween(tint, 1.8, { Brightness = 0, Contrast = 0, Saturation = 0 })

		local travelled, nextRing, nextCrater = 0, 0, 0
		during(scope, 2.4, function(dt)
			local step = 140 * dt
			local previous = position
			position = position + direction * step
			travelled = travelled + step
			core.Position, inner.Position, outer.Position = position, position, position
			outer.Size = Vector3.one * (18 + math.sin(travelled) * 2)
			glowSet(aura, position, 12 + math.sin(travelled * 0.8) * 1.2)
			pushAway(position, 18, 190)
			vento(dt, position, 24, 9)
			fade(orb(previous, 13, PURPLE, 0.88), 0.5, 1)
			raiosMundo(position, 16, PINK, 3)
			if travelled > nextRing then
				nextRing = nextRing + 22
				ring(CFrame.lookAt(position, position + direction) * CFrame.Angles(math.pi / 2, 0, 0), 8, 26, PURPLE, 0.45, 0.8)
			end
			if travelled > nextCrater then
				nextCrater = nextCrater + 12
				local ground = workspace:Raycast(position, Vector3.new(0, -14, 0), rayParams())
				if ground then
					debris(ground.Position, ground.Instance.Color, 8)
					burst(ground.Position, ground.Instance.Color, 8, 25, 5, SMOKE)
				end
			end
			shake(1.5)
			return travelled < 300
		end)
		if not scope.ok() then return end
		explosion(position, PURPLE, PINK, 34, 200, true)
	end

	local function ligarEfeitos()
		bloom.Enabled = true
		bindCamera()
	end

	local function desligarEfeitos()
		bloom.Enabled = false
		unbindCamera()
	end

	local function iniciar(ab)
		if ab.controlando then
			ab.fire = true
			return
		end
		local root, char = getRoot()
		if not alive or not root or busy then return end
		if os.clock() < ab.readyAt then return end
		busy = true
		ab.emUso = true
		G.seq = (G.seq or 0) + 1
		G.ativoAgora = ab
		ab.fire = false
		ab.readyAt = os.clock() + CONFIG[ab.cooldownKey]
		ligarEfeitos()

		local scope = { cleanups = {}, ab = ab }
		function scope.ok()
			return alive and not scope.stop and player.Character == char and getRoot() == root
		end
		activeScopes[scope] = true

		task.spawn(function()
			local ok, err = pcall(ab.run, scope, root, char)
			for _, cleanup in ipairs(scope.cleanups) do pcall(cleanup) end
			activeScopes[scope] = nil
			if ab.recargaNoFim then ab.readyAt = os.clock() + CONFIG[ab.cooldownKey] end
			ab.emUso = false
			ab.controlando = false
			busy = false
			G.ativoAgora = nil
			fovZoom = 0
			fase("fim", ab.nome)
			task.delay(1.2, function()
				if alive and not busy then desligarEfeitos() end
			end)
			if not ok then warn("[Gojo] " .. ab.nome .. ": " .. tostring(err)) end
		end)
	end

	local TAM = 56

	local function criarBotao(ab, cfg)
		local botao = btn({
			Text = "", BackgroundColor3 = cfg.fundo, ClipsDescendants = true, Visible = false,
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -84, 0, cfg.y), Size = UDim2.fromOffset(TAM, TAM),
			ZIndex = 5, Parent = MainGui,
		}, {
			round(14),
			new("UIGradient", { Rotation = 90, Color = ColorSequence.new(cfg.corA, cfg.corB) }),
			outline(cfg.borda, 2, 0.15),
		})
		local esc = new("UIScale", { Parent = botao })
		T.Icones.criar(ab.nome, botao, 44, { Position = UDim2.fromOffset(6, 6), ZIndex = 6 })

		local sombra = frame({
			BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, Size = UDim2.fromScale(1, 1),
			Visible = false, ZIndex = 7, Parent = botao,
		}, { round(14) })
		local tempoLbl = txt({
			Font = F.GothamBold, TextSize = 16, TextXAlignment = CENTER, TextColor3 = Color3.new(1, 1, 1),
			TextStrokeTransparency = 0.3, Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 8, Parent = botao,
		})
		ab.botao, ab.esc, ab.sombra, ab.tempoLbl = botao, esc, sombra, tempoLbl

		function ab.alternar(ligar)
			if ligar == nil then ligar = not ab.ativo end
			ab.ativo = ligar
			if ligar then
				esc.Scale = 0
				botao.Visible = true
				tw(esc, 0.22, { Scale = 1 }, Enum.EasingStyle.Back)
			else
				botao.Visible = false
				sombra.Visible = false
				tempoLbl.Visible = false
			end
			if Pegar and Pegar.aviso then Pegar.aviso(ab.nome .. (ligar and " ativado" or " desativado")) end
			KAME.SAVE.salvarConfig()
			refreshAtivos()
		end

		T.arrastavel(botao, TAM, function()
			if not ab.ativo then return end
			if ab.controlando then
				ab.fire = true
				return
			end
			if busy or os.clock() < ab.readyAt then return end
			if Ragdoll.isOn() then
				if Pegar and Pegar.aviso then Pegar.aviso("Em ragdoll") end
				return
			end
			iniciar(ab)
		end, cfg.chave)
	end

	local AB_AZUL = { nome = "Lapse Azul", cooldownKey = "AZUL_COOLDOWN", run = azul, readyAt = 0, ativo = false, recargaNoFim = true }
	local AB_ROXO = { nome = "Vazio Roxo", cooldownKey = "ROXO_COOLDOWN", run = roxo, readyAt = 0, ativo = false, recargaNoFim = false }
	G.habilidades["Lapse Azul"] = AB_AZUL
	G.habilidades["Vazio Roxo"] = AB_ROXO

	criarBotao(AB_AZUL, {
		y = 124, chave = "lapse_azul", fundo = Color3.fromRGB(16, 36, 96),
		corA = Color3.fromRGB(44, 110, 230), corB = Color3.fromRGB(12, 26, 80), borda = Color3.fromRGB(130, 225, 255),
	})
	criarBotao(AB_ROXO, {
		y = 188, chave = "vazio_roxo", fundo = Color3.fromRGB(46, 20, 96),
		corA = Color3.fromRGB(140, 70, 235), corB = Color3.fromRGB(34, 14, 80), borda = Color3.fromRGB(235, 160, 255),
	})

	function G.estado()
		return G.ativoAgora, G.seq or 0
	end

	function G.remoto(nome, c)
		local ab0 = G.habilidades[nome]
		if not (alive and ab0 and ab0.run and c and c.root and c.model) then return nil end
		local ab = { nome = nome, controlando = false, fire = false }
		local scope = { cleanups = {}, ab = ab }
		local ctx = { c = c, ab = ab, scope = scope, ini = os.clock() }
		function scope.ok()
			return alive and not scope.stop and c.root.Parent ~= nil and c.model.Parent ~= nil
		end
		remoteScopes[scope] = true
		task.spawn(function()
			remoteThreads[coroutine.running()] = ctx
			local ok, err = pcall(ab0.run, scope, c.root, c.model)
			for _, cleanup in ipairs(scope.cleanups) do pcall(cleanup) end
			remoteScopes[scope] = nil
			ctx.terminou = true
			if not ok then warn("[Gojo remoto] " .. nome .. ": " .. tostring(err)) end
		end)
		return ctx
	end

	function G.pararRemoto(ctx)
		if ctx and ctx.scope then ctx.scope.stop = true end
	end

	function G.ocupado() return busy end

	function G.soltar(nome)
		local ab = G.habilidades[nome]
		if ab and ab.controlando then ab.fire = true end
	end

	function G.parar()
		for scope in pairs(activeScopes) do scope.stop = true end
		for _, ab in pairs(G.habilidades) do ab.readyAt = 0 end
	end

	local previaId = 0
	function G.previa(nome)
		local ab = G.habilidades[nome]
		if not ab then return end
		previaId = previaId + 1
		local id = previaId
		G.parar()
		task.spawn(function()
			for _ = 1, 60 do
				if not busy then break end
				task.wait()
			end
			if id ~= previaId or busy or not alive then return end
			ab.readyAt = 0
			iniciar(ab)
		end)
	end

	function G.ativo(nome)
		local h = G.habilidades[nome]
		return h ~= nil and h.ativo == true
	end

	function G.alternar(nome, ligar)
		local h = G.habilidades[nome]
		if h and h.alternar then h.alternar(ligar) end
	end

	function G.usar(nome)
		local h = G.habilidades[nome]
		if h then iniciar(h) end
	end

	connect(RunService.RenderStepped, function()
		for _, ab in pairs(G.habilidades) do
			if ab.ativo and ab.sombra then
				local resto = ab.readyAt - os.clock()
				if ab.controlando then
					ab.sombra.Visible = false
					ab.tempoLbl.Visible = true
					ab.tempoLbl.TextSize = 11
					ab.tempoLbl.Text = "SOLTAR"
				elseif busy then
					ab.sombra.Visible = true
					ab.tempoLbl.Visible = false
				elseif resto > 0 then
					ab.sombra.Visible = true
					ab.tempoLbl.Visible = true
					ab.tempoLbl.TextSize = 16
					ab.tempoLbl.Text = string.format("%.1f", resto)
				else
					ab.sombra.Visible = false
					ab.tempoLbl.Visible = false
				end
			end
		end
	end)

	MainGui.Destroying:Connect(function()
		alive = false
		for _, c in ipairs(connections) do c:Disconnect() end
		unbindCamera()
		for scope in pairs(activeScopes) do
			for _, cleanup in ipairs(scope.cleanups) do pcall(cleanup) end
		end
		grade:Destroy()
		bloom:Destroy()
		gui:Destroy()
		fx:Destroy()
	end)

	return G
end)()

do
	local FASE_INICIO = { azulCriar = true, roxoJunta = true }
	local TETO_SEGUNDOS = 40
	local AZUL_MAX_GIRO = math.rad(128)
	KAME.azulBracos = function(tempo, rootPart, estado)
		local d = defaultEmotes["Lapse Azul"]
		local S = estado or KAME
		local t0 = S.azulT0
		if not (d and d.frames and t0) then return nil end
		local ultimo = d.frames[#d.frames]
		if os.clock() - t0 < ultimo.t then return nil end
		local alvo = S.azulAlvo
		local P = calcularPoseEmote("Lapse Azul", tempo, true, ultimo)
		if alvo then
			local cf = rootPart.CFrame
			local lado = cf:PointToObjectSpace(alvo).X >= 0 and 1 or -1
			local ombro = cf:PointToWorldSpace(Vector3.new(1.25 * lado, 0.5, 0))
			local v = cf:VectorToObjectSpace(alvo - ombro)
			if v.Magnitude > 0.1 then
				v = v.Unit
				local frente, direita, cima = -v.Z, v.X, v.Y
				local yaw = math.clamp(math.atan2(direita, frente), -AZUL_MAX_GIRO, AZUL_MAX_GIRO)
				local pitch = math.clamp(math.atan2(cima, math.sqrt(direita * direita + frente * frente)), -math.pi / 2, math.pi / 2)
				if lado > 0 then
					P.wR = 1
					P.R = CFrame.Angles(0, -yaw, math.rad(90) + pitch)
				else
					P.wL = 1
					P.L = CFrame.Angles(0, -yaw, -(math.rad(90) + pitch))
				end
			end
		end
		return P
	end

	KAME.GOJO.aoFase = function(fase, nome)
		if FASE_INICIO[fase] then
			if freezeEmote then return end
			tocarEmote(nome, true)
			local d = defaultEmotes[nome]
			if d and d.loop ~= true and type(d.duracao) == "number" then
				emoteTimer = d.duracao
			else
				emoteTimer = TETO_SEGUNDOS
			end
		elseif fase == "fim" then
			if currentEmote == nome and not freezeEmote then
				currentEmote = nil
				emoteTimer = 0
			end
		end
	end
end


do
	local avisoCard = frame({
		AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -96), Size = UDim2.fromOffset(190, 34),
		BackgroundColor3 = T.bg, BackgroundTransparency = 0.08, Visible = false, ZIndex = 40, Parent = MainGui,
	}, { round(12), outline(T.stroke, 1, 0.2) })
	local avisoTxt = txt({ Font = F.GothamBold, TextSize = 13, TextXAlignment = CENTER, Size = UDim2.fromScale(1, 1), ZIndex = 41, Parent = avisoCard })

	function Pegar.atualizarBotao()
		refreshAtivos()
	end

	function Pegar.aviso(msg)
		Pegar.avisoId = (Pegar.avisoId or 0) + 1
		local id = Pegar.avisoId
		avisoTxt.Text = msg
		avisoCard.Visible = true
		task.delay(1.3, function()
			if Pegar.avisoId == id then avisoCard.Visible = false end
		end)
	end

	local function distSuperficie(p, pos)
		local o = p.CFrame:PointToObjectSpace(pos)
		local h = p.Size * 0.5
		local c = Vector3.new(clamp(o.X, -h.X, h.X), clamp(o.Y, -h.Y, h.Y), clamp(o.Z, -h.Z, h.Z))
		return (o - c).Magnitude
	end

	local function ehPersonagem(p)
		local a = p.Parent
		while a and a ~= workspace do
			if a:IsA("Model") and a:FindFirstChildOfClass("Humanoid") then return true end
			a = a.Parent
		end
		return false
	end

	local function achar(char, root)
		local excluir = { char }
		for _, n in ipairs({ "DynamicFingersFolder", "PegarFolder" }) do
			local f = workspace:FindFirstChild(n)
			if f then excluir[#excluir + 1] = f end
		end

		local op = OverlapParams.new()
		op.FilterType = Enum.RaycastFilterType.Exclude
		op.FilterDescendantsInstances = excluir

		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		rp.FilterDescendantsInstances = { char }
		local chao = workspace:Raycast(root.Position, Vector3.new(0, -4.5, 0), rp)
		local chaoRaiz = chao and chao.Instance and chao.Instance.AssemblyRootPart

		local centro = (root.CFrame * CFrame.new(0, 0, -Pegar.alcance)).Position
		local melhor, melhorD = nil, nil
		for _, p in ipairs(workspace:GetPartBoundsInRadius(centro, Pegar.alcance + 0.4, op)) do
			if not p.Anchored and (p.CanCollide or p.Transparency < 0.95) then
				local raiz = p.AssemblyRootPart
				if raiz and not raiz.Anchored and raiz ~= chaoRaiz and not ehPersonagem(p) then
					local d = distSuperficie(p, centro)
					if d <= 2.8 and (not melhorD or d < melhorD) then
						melhor, melhorD = raiz, d
					end
				end
			end
		end
		return melhor
	end

	local function medir(raiz, cfRoot)
		local conjunto, preso = {}, false
		local minV = Vector3.new(math.huge, math.huge, math.huge)
		local maxV = Vector3.new(-math.huge, -math.huge, -math.huge)
		for _, q in ipairs(raiz:GetConnectedParts(true)) do
			if q.AssemblyRootPart == raiz then
				conjunto[#conjunto + 1] = q
				local r = cfRoot:ToObjectSpace(q.CFrame)
				local _, _, _, r00, r01, r02, r10, r11, r12, r20, r21, r22 = r:GetComponents()
				local s = q.Size
				local hx = (math.abs(r00) * s.X + math.abs(r01) * s.Y + math.abs(r02) * s.Z) * 0.5
				local hy = (math.abs(r10) * s.X + math.abs(r11) * s.Y + math.abs(r12) * s.Z) * 0.5
				local hz = (math.abs(r20) * s.X + math.abs(r21) * s.Y + math.abs(r22) * s.Z) * 0.5
				local pos = r.Position
				minV = Vector3.new(math.min(minV.X, pos.X - hx), math.min(minV.Y, pos.Y - hy), math.min(minV.Z, pos.Z - hz))
				maxV = Vector3.new(math.max(maxV.X, pos.X + hx), math.max(maxV.Y, pos.Y + hy), math.max(maxV.Z, pos.Z + hz))
			elseif q.AssemblyRootPart and q.AssemblyRootPart.Anchored then
				preso = true
			end
		end
		return conjunto, maxV - minV, (minV + maxV) * 0.5, preso
	end

	local function poeira(pos, normal, cor, tam, vel)
		local fx, fz = clamp(tam.X, 2, 10), clamp(tam.Z, 2, 10)
		local part = Instance.new("Part")
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.Transparency = 1
		part.Size = Vector3.new(fx, 0.2, fz)
		part.CFrame = CFrame.new(pos, pos + normal) * CFrame.Angles(-math.pi / 2, 0, 0)
		part.Parent = workspace:FindFirstChild("PegarFolder") or workspace

		local s = clamp(vel / 25, 0.8, 2)
		local e = Instance.new("ParticleEmitter")
		e.Texture = "rbxasset://textures/particles/smoke_main.dds"
		e.Color = ColorSequence.new(cor:Lerp(Color3.fromRGB(190, 190, 190), 0.5))
		e.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1.0 * s),
			NumberSequenceKeypoint.new(1, 3.5 * s),
		})
		e.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.4),
			NumberSequenceKeypoint.new(1, 1),
		})
		e.Lifetime = NumberRange.new(0.6, 1.3)
		e.Speed = NumberRange.new(4 * s, 10 * s)
		e.SpreadAngle = Vector2.new(80, 80)
		e.Drag = 3
		e.Rotation = NumberRange.new(0, 360)
		e.RotSpeed = NumberRange.new(-90, 90)
		e.EmissionDirection = Enum.NormalId.Top
		e.Rate = 0
		e.Parent = part
		e:Emit(clamp(math.floor(10 + fx * fz * 0.5), 12, 45))

		local som = Instance.new("Sound")
		som.SoundId = Pegar.somPouso
		som.Volume = Pegar.volumePouso
		som.RollOffMaxDistance = 80
		som.Parent = part
		som:Play()

		task.delay(6, function()
			if part.Parent then part:Destroy() end
		end)
	end

	function Pegar.efeitoPouso(raiz, tam, conjunto, char)
		local excluir = { char }
		for _, q in ipairs(conjunto) do excluir[#excluir + 1] = q end
		for _, n in ipairs({ "DynamicFingersFolder", "PegarFolder" }) do
			local f = workspace:FindFirstChild(n)
			if f then excluir[#excluir + 1] = f end
		end
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		rp.FilterDescendantsInstances = excluir

		local meioY = tam.Y * 0.5
		local t0 = os.clock()
		local velAnt = 0
		local conn
		conn = RunService.Heartbeat:Connect(function()
			if not raiz.Parent or os.clock() - t0 > 4 then
				conn:Disconnect()
				return
			end
			local res = workspace:Raycast(raiz.Position, Vector3.new(0, -(meioY + 0.5), 0), rp)
			if res then
				conn:Disconnect()
				poeira(res.Position, res.Normal, res.Instance.Color, tam, math.max(velAnt, 12))
				return
			end
			velAnt = math.abs(math.min(raiz.AssemblyLinearVelocity.Y, 0))
		end)
	end

	function Pegar.soltar()
		if not Pegar.ativo then return end
		local raizSolta, eraPesado, tamSolta, conjSolto = Pegar.raiz, Pegar.pesado, Pegar.tam, Pegar.conjunto
		local charSolto = LocalPlayer.Character
		Pegar.ativo = false
		Pegar.pesado = false
		Pegar.usaDireita = false
		Pegar.usaEsquerda = false

		if Pegar.conn then Pegar.conn:Disconnect(); Pegar.conn = nil end
		if Pegar.conn2 then Pegar.conn2:Disconnect(); Pegar.conn2 = nil end
		for _, i in ipairs(Pegar.inst or {}) do i:Destroy() end
		Pegar.inst = nil

		local cons = Pegar.cons
		Pegar.cons = nil
		if cons then
			task.delay(0.7, function()
				for _, c in ipairs(cons) do c:Destroy() end
			end)
		end

		local hum = Pegar.hum
		if hum and hum.Parent and Pegar.velAplicada and math.abs(hum.WalkSpeed - Pegar.velAplicada) < 0.01 then
			hum.WalkSpeed = Pegar.velBase
		end
		Pegar.hum = nil
		Pegar.raiz, Pegar.tam, Pegar.conjunto = nil, nil, nil

		Pegar.atualizarBotao()

		if eraPesado and raizSolta and raizSolta.Parent and charSolto then
			Pegar.efeitoPouso(raizSolta, tamSolta, conjSolto, charSolto)
		end
	end

	function Pegar.pegar()
		if Pegar.ativo then return end
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local bD = char and char:FindFirstChild("Right Arm")
		local bE = char and char:FindFirstChild("Left Arm")
		if not (hum and root and bD and bE) or hum.Health <= 0 then return end

		if currentEmote ~= nil then Pegar.aviso("Em emote"); return end

		local raiz = achar(char, root)
		if not raiz then Pegar.aviso("Nada perto"); return end

		local livreD = bD:FindFirstChild("RightGrip") == nil
		local livreE = bE:FindFirstChild("LeftGrip") == nil
		if not livreD and not livreE then Pegar.aviso("Mãos ocupadas"); return end

		local massa = raiz.AssemblyMass
		if massa > Pegar.massaMax then Pegar.aviso("Muito pesado"); return end
		local pesado = massa > Pegar.massaLeve
		if pesado and not (livreD and livreE) then Pegar.aviso("Precisa das 2 mãos"); return end

		local cfRoot = root.CFrame
		local conjunto, tam, centroBox, preso = medir(raiz, cfRoot)
		if preso then Pegar.aviso("Está preso"); return end

		local usaD, usaE
		if pesado then
			usaD, usaE = true, true
		elseif livreD and (centroBox.X >= 0 or not livreE) then
			usaD, usaE = true, false
		else
			usaD, usaE = false, true
		end

		local meio = tam * 0.5
		local pertoZ = pesado and -1.6 or -1.7
		local cx = pesado and 0 or (usaD and 1.5 or -1.5)
		local cy = math.max(pesado and 0.2 or 0.6, meio.Y - 2.9)
		local cz = pertoZ - meio.Z
		local relRaiz = cfRoot:ToObjectSpace(raiz.CFrame)
		local alvoCF = CFrame.new(Vector3.new(cx, cy, cz) - centroBox) * relRaiz

		local hy = math.max(cy - meio.Y, math.min(cy + meio.Y, 0.6))
		if pesado then
			local hx = math.max(0.4, math.min(1.4, meio.X * 0.8))
			Pegar.alvoDir = Vector3.new(hx, hy, pertoZ)
			Pegar.alvoEsq = Vector3.new(-hx, hy, pertoZ)
		elseif usaD then
			Pegar.alvoDir = Vector3.new(1.5, hy, pertoZ)
		else
			Pegar.alvoEsq = Vector3.new(-1.5, hy, pertoZ)
		end

		local pasta = workspace:FindFirstChild("PegarFolder")
		if not pasta then
			pasta = Instance.new("Folder")
			pasta.Name = "PegarFolder"
			pasta.Parent = workspace
		end

		local cons = {}
		local partesChar = {}
		for _, c in ipairs(char:GetChildren()) do
			if c:IsA("BasePart") then partesChar[#partesChar + 1] = c end
		end
		for i = 1, math.min(#conjunto, 30) do
			for _, c in ipairs(partesChar) do
				local n = Instance.new("NoCollisionConstraint")
				n.Part0, n.Part1 = conjunto[i], c
				n.Parent = pasta
				cons[#cons + 1] = n
			end
		end

		Pegar.ativo = true
		Pegar.pesado = pesado
		Pegar.usaDireita = usaD
		Pegar.usaEsquerda = usaE
		Pegar.inst = {}
		Pegar.raiz, Pegar.tam, Pegar.conjunto = raiz, tam, conjunto
		Pegar.cons = cons

		Pegar.hum = hum
		Pegar.velBase = hum.WalkSpeed
		hum.WalkSpeed = Pegar.velBase * (pesado and Pegar.lentidaoPesado or Pegar.lentidaoLeve)
		Pegar.velAplicada = hum.WalkSpeed

		local cfIni = raiz.CFrame
		local inicio = os.clock()
		local ultimoCF = cfIni
		local function atualizar()
			if not root.Parent or hum.Health <= 0 or not raiz.Parent or raiz.Anchored then
				Pegar.soltar()
				return
			end
			local t = clamp((os.clock() - inicio) / Pegar.puxarTempo, 0, 1)
			if t >= 1 and (raiz.Position - ultimoCF.Position).Magnitude > 6 then
				Pegar.soltar()
				Pegar.aviso("Perdeu o objeto")
				return
			end
			local e = 1 - (1 - t) * (1 - t)
			local alvoMundo = root.CFrame * alvoCF
			ultimoCF = cfIni:Lerp(alvoMundo, e)
			raiz.CFrame = ultimoCF
			raiz.AssemblyLinearVelocity = root.AssemblyLinearVelocity
			raiz.AssemblyAngularVelocity = Vector3.zero
		end
		Pegar.conn = RunService.RenderStepped:Connect(atualizar)
		Pegar.conn2 = RunService.Stepped:Connect(atualizar)

		Pegar.atualizarBotao()
	end

	function Pegar.pose(P)
		local function angulos(alvo, lado)
			local d = alvo - Vector3.new(lado * 1.5, 0.5, 0)
			return math.atan2(d.X, -d.Z), math.atan2(d.Y, math.sqrt(d.X * d.X + d.Z * d.Z))
		end
		if Pegar.usaDireita then
			local yaw, pitch = angulos(Pegar.alvoDir, 1)
			P.wR = 1
			P.R = CFrame.Angles(0, -yaw, rad(90) + pitch)
		end
		if Pegar.usaEsquerda then
			local yaw, pitch = angulos(Pegar.alvoEsq, -1)
			P.wL = 1
			P.L = CFrame.Angles(0, -yaw, -(rad(90) + pitch))
		end
		return P
	end

end

local acumAtivo = 0
RunService.Heartbeat:Connect(function(dt)
	acumAtivo += dt
	if acumAtivo >= 0.15 then
		acumAtivo = 0
		refreshAtivos()
	end
end)

local function montarDevPanel()
local DEV_W, DEV_H = 320, 548
local devTab = "Bracos"
local currentHand = "direita"
local secOpen = {}
local rebuildTab

local DevPanel = frame({
	Name = "DevPanel", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0), Size = UDim2.fromOffset(DEV_W, DEV_H),
	BackgroundColor3 = T.bg, Visible = false, Parent = MainGui,
}, { round(16), outline(T.stroke, 1, 0.1) })
local devScale = new("UIScale", { Parent = DevPanel })
ajustarEscala(devScale, DEV_W + 24, DEV_H + 24)

local devHead = frame({ BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 52), Parent = DevPanel })
makeDraggable(DevPanel, devHead)
local badge = frame({ BackgroundColor3 = Color3.fromRGB(64, 48, 14), Size = UDim2.fromOffset(40, 22), Position = UDim2.fromOffset(14, 15), Parent = devHead }, { round(7) })
txt({ Text = "ANIM", Font = F.GothamBold, TextSize = 11, TextColor3 = T.warn, TextXAlignment = CENTER, Size = UDim2.fromScale(1, 1), Parent = badge })
txt({ Text = "PainelDeAnimação", Font = F.GothamBold, TextSize = 14, Position = UDim2.fromOffset(64, 8), Size = UDim2.new(1, -196, 0, 20), Parent = devHead })
local devTitle = txt({ Text = "—", TextSize = 11, TextColor3 = T.sub, Position = UDim2.fromOffset(64, 28), Size = UDim2.new(1, -196, 0, 16), Parent = devHead })

local trocarBtn = btn({ Text = "", TextSize = 15, TextColor3 = T.sub, Size = UDim2.fromOffset(30, 30), Position = UDim2.new(1, -114, 0, 11), Parent = devHead }, { round(15) })
T.Icones.criar("_trocar", trocarBtn, 18, { Position = UDim2.fromOffset(6, 6), ZIndex = 3 })
local closeDevBtn = btn({ Text = "", Font = F.GothamBold, TextSize = 13, TextColor3 = T.sub, Size = UDim2.fromOffset(30, 30), Position = UDim2.new(1, -42, 0, 11), Parent = devHead }, { round(15) })
hoverFX(trocarBtn, T.surface2, T.surface3)
hoverFX(closeDevBtn, T.surface2, T.danger)
T.Icones.centro(closeDevBtn, "_fechar", 14, 2)
janelaControles({
	win = DevPanel, head = devHead, scale = devScale, w = DEV_W, h = DEV_H, headH = 52,
	posMin = UDim2.new(1, -78, 0, 11), size = 30, radius = 15, btnX = closeDevBtn, semChip = true,
})

local STATUS_H_FECHADO, STATUS_H_ABERTO = 34, 186
local statusAberto = false
local statusCard = frame({ ClipsDescendants = true, Position = UDim2.fromOffset(12, 56), Size = UDim2.new(1, -24, 0, STATUS_H_FECHADO), Parent = DevPanel }, { round(12), outline(T.stroke, 1, 0.5) })
local statusHead = btn({ BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, STATUS_H_FECHADO), Parent = statusCard })
txt({ Text = "STATUS", Font = F.GothamBold, TextSize = 10, TextColor3 = T.dim, Position = UDim2.fromOffset(12, 0), Size = UDim2.fromOffset(48, STATUS_H_FECHADO), Parent = statusHead })
local statusResumo = txt({ Font = F.GothamBold, TextSize = 11, RichText = true, Position = UDim2.fromOffset(64, 0), Size = UDim2.new(1, -96, 0, STATUS_H_FECHADO), Parent = statusHead })
local statusChev = txt({ Text = "", TextSize = 12, TextColor3 = T.dim, TextXAlignment = RIGHT, Size = UDim2.new(1, -12, 0, STATUS_H_FECHADO), Parent = statusHead })
T.Icones.direita(statusChev, "_chev_right", 12, 2, 4)

local function criarColunaStatus(titulo, x, ehDireito)
	local col = frame({ BackgroundColor3 = T.surface2, Position = UDim2.new(x, x == 0 and 8 or 3, 0, 28), Size = UDim2.new(0.5, -11, 0, 100), Parent = statusCard }, { round(9) })
	local dot = frame({ BackgroundColor3 = T.ok, Size = UDim2.fromOffset(6, 6), Position = UDim2.fromOffset(9, 9), Parent = col }, { round(3) })
	txt({ Text = titulo, Font = F.GothamBold, TextSize = 10, Position = UDim2.fromOffset(20, 4), Size = UDim2.fromOffset(70, 14), Parent = col })
	local afs = txt({ Font = F.Code, TextSize = 10, TextColor3 = T.dim, TextXAlignment = RIGHT, Position = UDim2.new(1, -60, 0, 4), Size = UDim2.fromOffset(52, 14), Parent = col })
	local lines = txt({
		Font = F.Code, TextSize = 10, TextColor3 = T.sub, TextYAlignment = Enum.TextYAlignment.Top, RichText = true,
		Position = UDim2.fromOffset(9, 22), Size = UDim2.new(1, -18, 0, 50), Parent = col,
	})
	local bars = frame({ BackgroundTransparency = 1, Position = UDim2.new(0, 9, 1, -22), Size = UDim2.new(1, -18, 0, 18), Parent = col }, { lista(3, Enum.FillDirection.Horizontal) })
	local fills = {}
	for i = 1, 5 do
		local bg = frame({ BackgroundColor3 = T.surface3, Size = UDim2.new(0.2, -3, 1, 0), LayoutOrder = i, Parent = bars }, { round(3) })
		fills[i] = frame({ BackgroundColor3 = T.accent, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, 0), Parent = bg }, { round(3) })
	end
	return { col = col, dot = dot, lines = lines, afs = afs, fills = fills, ehDireito = ehDireito }
end

local colDir = criarColunaStatus("DIREITA", 0, true)
local colEsq = criarColunaStatus("ESQUERDA", 0.5, false)
colDir.col.Visible, colEsq.col.Visible = false, false
local statusFoot = txt({
	Font = F.Code, TextSize = 10, TextColor3 = T.sub, RichText = true,
	Position = UDim2.new(0, 12, 1, -56), Size = UDim2.new(1, -24, 0, 52), Visible = false, Parent = statusCard,
})

local function hex(c) return c:ToHex() end
local function f0(n) return string.format("%4.0f", n) end

local function pintarColuna(col, pose, ativo)
	col.dot.BackgroundColor3 = ativo and T.ok or T.danger
	local ax = { hex(T.ax[1]), hex(T.ax[2]), hex(T.ax[3]) }
	local function tri(a, b, c, fmt)
		return string.format('<font color="#%s">' .. fmt .. '</font><font color="#%s">' .. fmt .. '</font><font color="#%s">' .. fmt .. '</font>', ax[1], a, ax[2], b, ax[3], c)
	end
	local b, p = pose.braco, pose.palma
	col.afs.Text = string.format("AFS %.0f", pose.afastamento)

	local extras = {}
	for i = 1, 5 do
		if dedoTemExtra(pose.dedos[i]) then extras[#extras + 1] = tostring(i) end
	end
	col.lines.Text = string.format(
		"ROT %s\nPOS %s\nPLM %s\nEXT %s",
		tri(b.x, b.y, b.z, "%4.0f"),
		tri(b.px, b.py, b.pz, "%5.1f"),
		tri(p.x, p.y, p.z, "%4.0f"),
		#extras > 0 and ('<font color="#' .. hex(T.warn) .. '">' .. table.concat(extras, " ") .. "</font>") or "—"
	)
	for i = 1, 5 do
		local v = (pose.dedos[i][1] + pose.dedos[i][2]) / 180
		col.fills[i].Size = UDim2.fromScale(1, clamp(v, 0, 1))
		col.fills[i].BackgroundColor3 = dedoTemExtra(pose.dedos[i]) and T.warn or T.accent
	end
end

local function parteFoot(nome, t, ligado)
	local cor = ligado and hex(T.text) or hex(T.dim)
	return string.format('<font color="#%s">%s %.0f,%.0f,%.0f</font>', cor, nome, t.x, t.y, t.z)
end

local function parteFootPerna(nome, t, ligado)
	local cor = ligado and hex(T.text) or hex(T.dim)
	return string.format('<font color="#%s">%s %.0f,%.0f,%.0f | %.2f,%.2f,%.2f</font>', cor, nome, t.x, t.y, t.z, t.px or 0, t.py or 0, t.pz or 0)
end

local function resumoStatus()
	local function p(letra, on)
		return string.format('<font color="#%s">%s</font>', hex(on and T.ok or T.dim), letra)
	end
	return p("D", animConfig.direita) .. "   " .. p("E", animConfig.esquerda) .. "   " .. p("C", animConfig.cabeca)
		.. "   " .. p("T", animConfig.torso) .. "   " .. p("P", animConfig.pernas)
end

local acumStatus = 0
RunService.RenderStepped:Connect(function(dt)
	if not DevPanel.Visible then return end
	acumStatus += dt
	if acumStatus < 0.08 then return end
	acumStatus = 0
	statusResumo.Text = resumoStatus()
	if not statusAberto then return end
	pintarColuna(colDir, customPose.direita, animConfig.direita)
	pintarColuna(colEsq, customPose.esquerda, animConfig.esquerda)
	statusFoot.Text = parteFootPerna("TOR", customPose.torso, animConfig.torso) .. "\n"
		.. parteFootPerna("CAB", customPose.cabeca, animConfig.cabeca) .. "\n"
		.. parteFootPerna("PD", customPose.pernaDir, animConfig.pernas) .. "\n"
		.. parteFootPerna("PE", customPose.pernaEsq, animConfig.pernas)
end)

local TABS = {
	{ id = "Bracos", nome = "Braços" },
	{ id = "Maos", nome = "Mãos" },
	{ id = "Torso", nome = "Torso" },
	{ id = "Cabeca", nome = "Cabeça" },
	{ id = "Pernas", nome = "Pernas" },
	{ id = "Itens", nome = "Itens" },
}
local tabBar = frame({ BackgroundColor3 = T.surface, Position = UDim2.fromOffset(12, 250), Size = UDim2.new(1, -24, 0, 34), Parent = DevPanel }, { round(10), padding(3), lista(2, Enum.FillDirection.Horizontal) })
local tabBtns = {}
for i, tb in ipairs(TABS) do
	local b = btn({ Text = tb.nome, Font = F.GothamBold, TextSize = 10, BackgroundTransparency = 1, TextColor3 = T.sub, Size = UDim2.new(1 / #TABS, -2, 1, 0), LayoutOrder = i, Parent = tabBar }, { round(8) })
	b.MouseButton1Click:Connect(function()
		devTab = tb.id
		rebuildTab()
	end)
	tabBtns[tb.id] = b
end

local Content = new("ScrollingFrame", {
	BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(12, 292), Size = UDim2.new(1, -24, 1, -292 - 62),
	CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3, ScrollBarImageColor3 = T.stroke,
	Parent = DevPanel,
}, { lista(8), padding(0, 0, 6, 4) })

local toolBar = frame({ BackgroundTransparency = 1, Size = UDim2.new(1, -24, 0, 28), Parent = DevPanel }, { lista(6, Enum.FillDirection.Horizontal) })

local function layoutPainel()
	local h = statusAberto and STATUS_H_ABERTO or STATUS_H_FECHADO
	statusCard.Size = UDim2.new(1, -24, 0, h)
	colDir.col.Visible, colEsq.col.Visible, statusFoot.Visible = statusAberto, statusAberto, statusAberto
	T.Icones.direita(statusChev, statusAberto and "_chev_down" or "_chev_right", 12, 2, 4)
	local yTabs = 56 + h + 8
	local yTool = yTabs + 34 + 6
	local yCont = yTool + 28 + 8
	tabBar.Position = UDim2.fromOffset(12, yTabs)
	toolBar.Position = UDim2.fromOffset(12, yTool)
	Content.Position = UDim2.fromOffset(12, yCont)
	Content.Size = UDim2.new(1, -24, 1, -yCont - 62)
end
statusHead.MouseButton1Click:Connect(function()
	statusAberto = not statusAberto
	layoutPainel()
end)
layoutPainel()

local activeSlider = nil
UserInputService.InputChanged:Connect(function(input)
	if activeSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		activeSlider(input.Position.X)
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		activeSlider = nil
	end
end)

local function criarSlider(parent, o)
	local dec = o.dec or 0
	local mult = 10 ^ dec
	local function arred(v) return math.floor(v * mult + 0.5) / mult end
	local cor = o.axis and T.ax[o.axis] or T.accent

	local c = frame({ BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 40), LayoutOrder = o.order or 0, Parent = parent })
	local x0 = 0
	if o.axis then
		local chip = frame({ BackgroundColor3 = cor, BackgroundTransparency = 0.78, Size = UDim2.fromOffset(18, 18), Parent = c }, { round(5) })
		txt({ Text = ({ "X", "Y", "Z" })[o.axis], Font = F.GothamBold, TextSize = 10, TextColor3 = cor, TextXAlignment = CENTER, Size = UDim2.fromScale(1, 1), Parent = chip })
		x0 = 26
	end
	txt({ Text = o.label, TextSize = 11, TextColor3 = T.sub, Position = UDim2.fromOffset(x0, 0), Size = UDim2.new(1, -(x0 + 62), 0, 18), Parent = c })
	local box = new("TextBox", {
		BackgroundColor3 = T.surface3, BorderSizePixel = 0, Font = F.Code, TextSize = 11, TextColor3 = T.text,
		ClearTextOnFocus = false, Size = UDim2.fromOffset(54, 20), Position = UDim2.new(1, -54, 0, -1), Parent = c,
	}, { round(6) })

	local track = frame({ BackgroundColor3 = T.surface3, Size = UDim2.new(1, 0, 0, 6), Position = UDim2.fromOffset(0, 28), Parent = c }, { round(3) })
	local fill = frame({ BackgroundColor3 = cor, Size = UDim2.fromScale(0, 1), Parent = track }, { round(3) })
	local knob = frame({ BackgroundColor3 = Color3.new(1, 1, 1), AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(14, 14), Position = UDim2.fromScale(0, 0.5), Parent = track }, { round(7) })

	local function visual(v)
		local r = clamp((v - o.min) / (o.max - o.min), 0, 1)
		fill.Size = UDim2.fromScale(r, 1)
		knob.Position = UDim2.fromScale(r, 0.5)
		box.Text = string.format("%." .. dec .. "f", v)
	end
	visual(o.value)

	local function porX(x)
		local r = clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		local v = arred(o.min + r * (o.max - o.min))
		visual(v)
		o.onChange(v)
	end

	local hit = btn({ BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 22), Position = UDim2.fromOffset(0, 20), Parent = c })
	hit.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			activeSlider = porX
			porX(input.Position.X)
		end
	end)
	box.FocusLost:Connect(function()
		local n = tonumber(box.Text)
		if n then
			n = arred(clamp(n, o.min, o.max))
			visual(n)
			o.onChange(n)
		else
			box.Text = string.format("%." .. dec .. "f", o.value)
		end
	end)
	return c
end

local function criarToggle(parent, texto, get, set, order)
	local row = frame({ BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 28), LayoutOrder = order or 0, Parent = parent })
	txt({ Text = texto, TextSize = 12, Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, -52, 1, 0), Parent = row })
	local sw = btn({ BackgroundColor3 = get() and T.ok or T.surface3, Size = UDim2.fromOffset(38, 20), Position = UDim2.new(1, -38, 0.5, -10), Parent = row }, { round(10) })
	local knob = frame({ BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.fromOffset(14, 14), Position = get() and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7), Parent = sw }, { round(7) })
	sw.MouseButton1Click:Connect(function()
		set(not get())
		local on = get()
		tw(sw, 0.15, { BackgroundColor3 = on and T.ok or T.surface3 })
		tw(knob, 0.15, { Position = on and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7) })
	end)
	return row
end

local function criarSegmentado(parent, opcoes, atual, onSelect, order)
	local seg = frame({ BackgroundColor3 = T.surface, Size = UDim2.new(1, 0, 0, 34), LayoutOrder = order or 0, Parent = parent }, { round(10), padding(3), lista(3, Enum.FillDirection.Horizontal) })
	for i, op in ipairs(opcoes) do
		local sel = (op.id == atual)
		local b = btn({
			Text = op.nome, Font = F.GothamBold, TextSize = 11, BackgroundColor3 = sel and T.accent or T.surface,
			BackgroundTransparency = sel and 0 or 1, TextColor3 = sel and Color3.new(1, 1, 1) or T.sub,
			Size = UDim2.new(1 / #opcoes, -3, 1, 0), LayoutOrder = i, Parent = seg,
		}, { round(8) })
		b.MouseButton1Click:Connect(function() onSelect(op.id) end)
	end
	return seg
end

local function criarSecao(parent, key, titulo, cor, order, abertaPadrao)
	if secOpen[key] == nil then secOpen[key] = (abertaPadrao ~= false) end
	local wrap = frame({
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = order or 0, Parent = parent,
	}, { round(12), outline(T.stroke, 1, 0.55), lista(0) })
	local head = btn({ BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 36), LayoutOrder = 1, Parent = wrap })
	frame({ BackgroundColor3 = cor or T.accent, Size = UDim2.fromOffset(3, 14), Position = UDim2.fromOffset(12, 11), Parent = head }, { round(2) })
	txt({ Text = titulo, Font = F.GothamBold, TextSize = 11, Position = UDim2.fromOffset(24, 0), Size = UDim2.new(1, -50, 1, 0), Parent = head })
	local chev = txt({ Text = "", TextSize = 12, TextColor3 = T.dim, TextXAlignment = RIGHT, Size = UDim2.new(1, -12, 1, 0), Parent = head })
	local body = frame({
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2,
		Visible = secOpen[key], Parent = wrap,
	}, { padding(12, 2, 12, 12), lista(6) })
	T.Icones.direita(chev, secOpen[key] and "_chev_down" or "_chev_right", 12, 2, 4)
	head.MouseButton1Click:Connect(function()
		secOpen[key] = not secOpen[key]
		body.Visible = secOpen[key]
		T.Icones.direita(chev, secOpen[key] and "_chev_down" or "_chev_right", 12, 2, 4)
	end)
	return body
end

local function seletorMao(parent, order)
	return criarSegmentado(parent, { { id = "direita", nome = "Mão direita" }, { id = "esquerda", nome = "Mão esquerda" } }, currentHand, function(id)
		currentHand = id
		rebuildTab()
	end, order)
end

local espelhar = false

local function espelharPose(maoOrigem, pernaOrigem)
	if not espelhar then return end
	if maoOrigem then
		local de = customPose[maoOrigem]
		local para = customPose[maoOrigem == "direita" and "esquerda" or "direita"]
		if devTab == "Bracos" then
			local b, d = de.braco, para.braco
			d.x, d.y, d.z = b.x, 0 - b.y, 0 - b.z
			d.px, d.py, d.pz = 0 - (b.px or 0), b.py or 0, b.pz or 0
		elseif devTab == "Maos" then
			para.palma.x, para.palma.y, para.palma.z = de.palma.x, 0 - de.palma.y, 0 - de.palma.z
			para.afastamento = de.afastamento
			for i = 1, 5 do
				for k = 1, 8 do para.dedos[i][k] = de.dedos[i][k] or 0 end
			end
		end
	end
	if pernaOrigem then
		local de = customPose[pernaOrigem]
		local para = customPose[pernaOrigem == "pernaDir" and "pernaEsq" or "pernaDir"]
		para.x, para.y, para.z = de.x, 0 - de.y, 0 - de.z
		para.px, para.py, para.pz = 0 - (de.px or 0), de.py or 0, de.pz or 0
	end
end

local function ecoMao() espelharPose(currentHand, nil) end

local function trocarLados()
	salvarSnapshotPose()
	local D, E = customPose.direita, customPose.esquerda

	local function invRot(t)
		return { x = t.x, y = 0 - t.y, z = 0 - t.z, px = 0 - (t.px or 0), py = t.py or 0, pz = t.pz or 0 }
	end
	local function invPalma(p) return { x = p.x, y = 0 - p.y, z = 0 - p.z } end
	local function copiaDedos(h)
		local out = {}
		for i = 1, 5 do
			out[i] = {}
			for k = 1, 8 do out[i][k] = h.dedos[i][k] or 0 end
		end
		return out
	end

	if devTab == "Bracos" then
		local bD, bE = invRot(D.braco), invRot(E.braco)
		D.braco, E.braco = bE, bD
		animConfig.direita, animConfig.esquerda = animConfig.esquerda, animConfig.direita
	elseif devTab == "Maos" then
		local pD, pE = invPalma(D.palma), invPalma(E.palma)
		local dD, dE = copiaDedos(D), copiaDedos(E)
		local aD, aE = D.afastamento, E.afastamento
		D.palma, E.palma = pE, pD
		D.dedos, E.dedos = dE, dD
		D.afastamento, E.afastamento = aE, aD
	elseif devTab == "Torso" then
		customPose.torso = invRot(customPose.torso)
	elseif devTab == "Cabeca" then
		customPose.cabeca = invRot(customPose.cabeca)
	elseif devTab == "Pernas" then
		local pd, pe = invRot(customPose.pernaDir), invRot(customPose.pernaEsq)
		customPose.pernaDir, customPose.pernaEsq = pe, pd
	elseif devTab == "Itens" then
		for _, it in ipairs(customPose.itens) do
			it.parte = ItensEmote.ESPELHO[it.parte] or it.parte
			it.pos.x = 0 - it.pos.x
			it.rot.y, it.rot.z = 0 - it.rot.y, 0 - it.rot.z
		end
	end
end

local function slidersRot(parent, getTabela, dec, min, max, labels, prefix, aoMudar)
	for i, eixo in ipairs({ "x", "y", "z" }) do
		criarSlider(parent, {
			label = labels[i], axis = i, min = min, max = max, dec = dec, order = i,
			value = getTabela()[prefix and (prefix .. eixo) or eixo],
			onChange = function(v) getTabela()[prefix and (prefix .. eixo) or eixo] = v; if aoMudar then aoMudar() end end,
		})
	end
end

local ROT_LABELS = { "Pitch — frente / trás", "Yaw — para os lados", "Roll — girar" }

local function botaoResetParte(parte, rotulo)
	local b = btn({
		Text = "⟲  Resetar " .. rotulo, Font = F.GothamBold, TextSize = 11, TextColor3 = T.sub,
		BackgroundColor3 = T.surface2, Size = UDim2.new(1, 0, 0, 30), LayoutOrder = 0, Parent = Content,
	}, { round(9), outline(T.stroke, 1, 0.3) })
	hoverFX(b, T.surface2, T.surface3)
	b.MouseButton1Click:Connect(function()
		if resetarParte(parte) then rebuildTab() end
	end)
	return b
end

local TB = { est = {} }

function TB.eixo(parent, o)
	local mult = 10 ^ o.dec
	local fmtS = "%." .. o.dec .. "f"
	local cor = o.axis and T.ax[o.axis] or o.cor or T.accent
	local rng = o.max - o.min
	local x0 = o.axis and 24 or 0
	local function arred(v) return math.floor(v * mult + 0.5) / mult end

	local c = frame({ BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 48), LayoutOrder = o.order or 0, Parent = parent })
	if o.axis then
		local chip = frame({ BackgroundColor3 = cor, BackgroundTransparency = 0.78, Size = UDim2.fromOffset(18, 18), Parent = c }, { round(5) })
		txt({ Text = ({ "X", "Y", "Z" })[o.axis], Font = F.GothamBold, TextSize = 10, TextColor3 = cor, TextXAlignment = CENTER, Size = UDim2.fromScale(1, 1), Parent = chip })
	end
	txt({ Text = o.label, TextSize = 11, TextColor3 = T.sub, Position = UDim2.fromOffset(x0, 0), Size = UDim2.new(1, -(x0 + 96), 0, 18), TextTruncate = Enum.TextTruncate.AtEnd, Parent = c })

	local function mini(t, x)
		local b = btn({
			Text = t, Font = F.GothamBold, TextSize = 14, TextColor3 = T.sub, BackgroundColor3 = T.surface3,
			Size = UDim2.fromOffset(20, 20), Position = UDim2.new(1, x, 0, -1), Parent = c,
		}, { round(6) })
		hoverFX(b, T.surface3, T.accentSoft)
		return b
	end
	local minus, plus = mini("-", -92), mini("+", -20)
	local box = new("TextBox", {
		BackgroundColor3 = T.surface3, BorderSizePixel = 0, Font = F.Code, TextSize = 11, TextColor3 = T.text,
		ClearTextOnFocus = false, TextXAlignment = CENTER, Size = UDim2.fromOffset(48, 20), Position = UDim2.new(1, -70, 0, -1), Parent = c,
	}, { round(6) })

	local track = frame({ BackgroundColor3 = T.surface3, Size = UDim2.new(1, 0, 0, 6), Position = UDim2.fromOffset(0, 34), Parent = c }, { round(3) })
	local marca = o.marca or o.min
	local r0 = clamp((marca - o.min) / rng, 0, 1)
	local fill = frame({ BackgroundColor3 = cor, Size = UDim2.fromScale(0, 1), Parent = track }, { round(3) })
	if marca > o.min and marca < o.max then
		frame({ BackgroundColor3 = T.text, BackgroundTransparency = 0.55, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(2, 12), Position = UDim2.fromScale(r0, 0.5), Parent = track })
	end
	local knob = frame({ BackgroundColor3 = Color3.new(1, 1, 1), AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(14, 14), Position = UDim2.fromScale(0, 0.5), Parent = track }, { round(7), outline(cor, 2, 0.2) })

	local function visual(v)
		local r = clamp((v - o.min) / rng, 0, 1)
		local a, b = math.min(r0, r), math.max(r0, r)
		fill.Position = UDim2.fromScale(a, 0)
		fill.Size = UDim2.fromScale(b - a, 1)
		knob.Position = UDim2.fromScale(r, 0.5)
		box.Text = string.format(fmtS, v)
	end
	local function aplicar(v)
		v = arred(clamp(v, o.hmin, o.hmax))
		visual(v)
		o.set(v)
	end
	visual(o.get())

	local function porX(x)
		local r = clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		aplicar(o.min + r * rng)
	end
	local hit = btn({ BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 24), Position = UDim2.fromOffset(0, 25), Parent = c })
	hit.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			salvarSnapshotPose()
			activeSlider = porX
			porX(input.Position.X)
		end
	end)

	local function segurar(b, dir)
		b.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
			salvarSnapshotPose()
			aplicar(o.get() + dir * o.passo())
			local marcador = function() end
			activeSlider = marcador
			task.spawn(function()
				task.wait(0.4)
				while activeSlider == marcador and c.Parent do
					aplicar(o.get() + dir * o.passo())
					task.wait(0.06)
				end
			end)
		end)
	end
	segurar(minus, -1)
	segurar(plus, 1)

	box.FocusLost:Connect(function()
		local n = tonumber(box.Text)
		if n then
			salvarSnapshotPose()
			aplicar(n)
		else
			visual(o.get())
		end
	end)
	return { visual = visual, frame = c }
end

function TB.abas(parent, order, modos, atual, aoEscolher)
	local seg = frame({ BackgroundColor3 = T.surface, Size = UDim2.new(1, 0, 0, 32), LayoutOrder = order, Parent = parent }, { round(10), padding(3), lista(3, Enum.FillDirection.Horizontal) })
	local bts = {}
	local function pintar(id)
		for _, m in ipairs(modos) do
			local sel = (m.id == id)
			tw(bts[m.id], 0.12, {
				BackgroundTransparency = sel and 0 or 1, BackgroundColor3 = sel and m.cor or T.surface,
				TextColor3 = sel and T.bg or T.sub,
			})
		end
	end
	for i, m in ipairs(modos) do
		local sel = (m.id == atual)
		bts[m.id] = btn({
			Text = m.nome, Font = F.GothamBold, TextSize = 11, BackgroundColor3 = sel and m.cor or T.surface,
			BackgroundTransparency = sel and 0 or 1, TextColor3 = sel and T.bg or T.sub,
			Size = UDim2.new(1 / #modos, -2, 1, 0), LayoutOrder = i, Parent = seg,
		}, { round(8) })
		bts[m.id].MouseButton1Click:Connect(function()
			pintar(m.id)
			aoEscolher(m.id)
		end)
	end
	return seg
end

function TB.atalhos(parent, order, defs)
	local n = #defs
	local row = frame({ BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 26), LayoutOrder = order, Parent = parent }, { lista(4, Enum.FillDirection.Horizontal) })
	for i, d in ipairs(defs) do
		local b = btn({
			Text = d[1], Font = F.GothamBold, TextSize = 10, TextColor3 = T.sub, BackgroundColor3 = T.surface2,
			Size = UDim2.new(1 / n, -math.ceil(4 * (n - 1) / n), 1, 0), LayoutOrder = i, Parent = row,
		}, { round(8), outline(T.stroke, 1, 0.35) })
		hoverFX(b, T.surface2, T.surface3)
		b.MouseButton1Click:Connect(d[2])
	end
	return row
end

function TB.estado(key, modos)
	local e = TB.est[key]
	if not e then
		e = { modo = modos[1].id, passo = {} }
		for _, m in ipairs(modos) do e.passo[m.id] = m.passo or m.passos[1] end
		TB.est[key] = e
	end
	return e
end

function TB.presets(m, acao)
	local C = m.campos
	local base = m.marca or 0
	local zerar = { "Zerar", acao(function(t) for _, c in ipairs(C) do t[c] = base end end) }
	if m.tipo == "rot" and #C == 3 then
		local function mais90(c)
			return acao(function(t)
				local v = (t[c] or 0) + 90
				if v > m.hmax then v = v - (m.hmax - m.hmin) end
				t[c] = v
			end)
		end
		return { zerar, { "+90° X", mais90(C[1]) }, { "+90° Y", mais90(C[2]) }, { "+90° Z", mais90(C[3]) } }
	elseif m.tipo == "pos" and #C == 3 then
		local function inv(c) return acao(function(t) t[c] = 0 - (t[c] or 0) end) end
		return { zerar, { "Inverter X", inv(C[1]) }, { "Inverter Y", inv(C[2]) }, { "Inverter Z", inv(C[3]) } }
	elseif m.tipo == "faixa" then
		local function todos(v) return acao(function(t) for _, c in ipairs(C) do t[c] = v end end) end
		return { { "Mín.", todos(m.min) }, { "Meio", todos((m.min + m.max) / 2) }, { "Máx.", todos(m.max) } }
	end
	return { zerar }
end

function TB.modoRot(get, labels, campos)
	return {
		id = "rot", nome = "Rotação", sigla = "ROT", cor = T.ax[1], tipo = "rot", campos = campos or { "x", "y", "z" }, eixos = { 1, 2, 3 },
		labels = labels or ROT_LABELS, min = -360, max = 360, hmin = -360, hmax = 360, dec = 0, marca = 0,
		passos = { 1, 5, 15, 45 }, passo = 5, sufixo = "°", get = get,
	}
end
function TB.modoPos(get, labels, campos)
	return {
		id = "pos", nome = "Posição", sigla = "POS", cor = T.ax[3], tipo = "pos", campos = campos or { "px", "py", "pz" }, eixos = { 1, 2, 3 },
		labels = labels, min = -2, max = 2, hmin = -4, hmax = 4, dec = 2, marca = 0,
		passos = { 0.01, 0.05, 0.1, 0.5 }, passo = 0.05, sufixo = "", get = get,
	}
end

function TB.bloco(parent, o)
	local body = criarSecao(parent, o.key, o.titulo, o.cor, o.order, o.aberta)
	local e = TB.estado(o.key, o.modos)

	local resumoLbl
	if o.resumo ~= false then
		local box = frame({
			BackgroundColor3 = T.surface2, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1, Parent = body,
		}, { round(9), padding(10, 6, 10, 6), outline(T.stroke, 1, 0.5) })
		resumoLbl = txt({
			Font = F.Code, TextSize = 10, RichText = true, TextColor3 = T.sub, Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y, Parent = box,
		})
	end
	local function resumo()
		if not resumoLbl then return end
		local linhas = {}
		for _, m in ipairs(o.modos) do
			local t, vs = m.get(), {}
			for k, c in ipairs(m.campos) do vs[k] = string.format("%." .. m.dec .. "f", t[c] or 0) .. (m.sufixo or "") end
			linhas[#linhas + 1] = string.format('<font color="#%s">%s</font>  %s', m.cor:ToHex(), m.sigla, table.concat(vs, "  "))
		end
		resumoLbl.Text = table.concat(linhas, "\n")
	end

	local paineis = {}
	if #o.modos > 1 then
		TB.abas(body, 2, o.modos, e.modo, function(id)
			e.modo = id
			for mid, p in pairs(paineis) do p.Visible = (mid == id) end
		end)
	end

	for _, m in ipairs(o.modos) do
		local ao = m.ao or o.ao
		local P = frame({
			BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 3, Visible = (m.id == e.modo), Parent = body,
		}, { lista(4) })
		paineis[m.id] = P

		local linha = frame({ BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 24), LayoutOrder = 1, Parent = P }, { lista(4, Enum.FillDirection.Horizontal) })
		txt({ Text = "Passo", TextSize = 10, TextColor3 = T.dim, Size = UDim2.fromOffset(40, 24), LayoutOrder = 0, Parent = linha })
		local chips = {}
		local function pintarPassos()
			for v, b in pairs(chips) do
				local sel = (v == e.passo[m.id])
				b.BackgroundColor3 = sel and T.accentSoft or T.surface2
				b.TextColor3 = sel and T.text or T.sub
			end
		end
		for k, v in ipairs(m.passos) do
			local b = btn({
				Text = tostring(v) .. (m.sufixo or ""), Font = F.Code, TextSize = 10, TextColor3 = T.sub, BackgroundColor3 = T.surface2,
				Size = UDim2.fromOffset(46, 24), LayoutOrder = k, Parent = linha,
			}, { round(7), outline(T.stroke, 1, 0.5) })
			chips[v] = b
			b.MouseButton1Click:Connect(function()
				e.passo[m.id] = v
				pintarPassos()
			end)
		end
		pintarPassos()

		local ctr = {}
		for k, campo in ipairs(m.campos) do
			ctr[k] = TB.eixo(P, {
				axis = m.eixos and m.eixos[k] or nil, cor = m.cor, label = m.labels[k],
				min = m.min, max = m.max, hmin = m.hmin or m.min, hmax = m.hmax or m.max, dec = m.dec, marca = m.marca or 0, order = 1 + k,
				get = function() return m.get()[campo] or 0 end,
				passo = function() return e.passo[m.id] end,
				set = function(v)
					m.get()[campo] = v
					resumo()
					if ao then ao() end
				end,
			})
		end

		local function acao(fn)
			return function()
				salvarSnapshotPose()
				fn(m.get())
				for k, campo in ipairs(m.campos) do ctr[k].visual(m.get()[campo] or 0) end
				resumo()
				if ao then ao() end
			end
		end
		TB.atalhos(P, 9, TB.presets(m, acao))
	end
	resumo()
	return body
end

local function montarBracos()
	botaoResetParte("bracos", "braços")
	local S1 = criarSecao(Content, "br_ativ", "ATIVAÇÃO", T.ok, 1)
	criarToggle(S1, "Animar braço direito", function() return animConfig.direita end, function(v) animConfig.direita = v end, 1)
	criarToggle(S1, "Animar braço esquerdo", function() return animConfig.esquerda end, function(v) animConfig.esquerda = v end, 2)
	seletorMao(Content, 2)
	local mao = currentHand
	local function braco() return customPose[mao].braco end
	TB.bloco(Content, {
		key = "br_" .. mao, titulo = (mao == "direita") and "BRAÇO DIREITO" or "BRAÇO ESQUERDO", cor = T.accent, order = 3, ao = ecoMao,
		modos = { TB.modoRot(braco), TB.modoPos(braco, { "Lado", "Cima / baixo", "Frente / trás" }) },
	})
end

local function montarMaos()
	botaoResetParte("maos", "mãos e dedos")
	seletorMao(Content, 1)
	local mao = currentHand
	local function pose() return customPose[mao] end

	TB.bloco(Content, {
		key = "mao_palma", titulo = "PALMA", cor = T.ax[2], order = 2, ao = ecoMao,
		modos = { TB.modoRot(function() return pose().palma end) },
	})
	TB.bloco(Content, {
		key = "mao_afast", titulo = "ABERTURA DOS DEDOS", cor = T.warn, order = 3, ao = ecoMao, resumo = false,
		modos = { {
			id = "abre", nome = "Abertura", sigla = "ABERT.", cor = T.warn, tipo = "faixa", campos = { "afastamento" }, labels = { "Afastamento total" },
			min = 0, max = 90, hmin = 0, hmax = 90, dec = 0, marca = 0, passos = { 1, 5, 15 }, passo = 5, sufixo = "°",
			get = pose,
		} },
	})

	local ROT_DEDO = { "Abrir / fechar lado", "Girar no eixo", "Dobrar extra" }
	local POS_DEDO = { "Dentro / fora", "Punho / ponta", "Entre dedos" }
	for i = 1, 5 do
		local function dedo() return pose().dedos[i] end
		TB.bloco(Content, {
			key = "dedo" .. i .. "_" .. mao, titulo = "DEDO " .. i .. " — " .. string.upper(NOMES_DEDOS[i]), cor = T.accent, order = 3 + i, aberta = false, ao = ecoMao,
			modos = {
				{
					id = "dobra", nome = "Dobra", sigla = "DOBRA", cor = T.warn, tipo = "faixa", campos = { 1, 2 }, labels = { "Base", "Ponta" },
					min = 0, max = 90, hmin = 0, hmax = 90, dec = 0, marca = 0, passos = { 1, 5, 15 }, passo = 5, sufixo = "°", get = dedo,
				},
				{
					id = "rot", nome = "Rotação", sigla = "ROT", cor = T.ax[1], tipo = "rot", campos = { 3, 4, 5 }, eixos = { 1, 2, 3 }, labels = ROT_DEDO,
					min = -360, max = 360, hmin = -360, hmax = 360, dec = 0, marca = 0, passos = { 1, 5, 15, 45 }, passo = 5, sufixo = "°", get = dedo,
				},
				{
					id = "pos", nome = "Posição", sigla = "POS", cor = T.ax[3], tipo = "pos", campos = { 6, 7, 8 }, eixos = { 1, 2, 3 }, labels = POS_DEDO,
					min = -0.5, max = 0.5, hmin = -1, hmax = 1, dec = 2, marca = 0, passos = { 0.01, 0.05, 0.1 }, passo = 0.01, sufixo = "", get = dedo,
				},
			},
		})
	end
end

local function montarTorso()
	botaoResetParte("torso", "torso")
	local S1 = criarSecao(Content, "to_ativ", "ATIVAÇÃO", T.ok, 1)
	criarToggle(S1, "Controlar torso", function() return animConfig.torso end, function(v) animConfig.torso = v end, 1)
	local function torso() return customPose.torso end
	TB.bloco(Content, {
		key = "to_bloco", titulo = "TORSO", cor = T.accent, order = 2,
		modos = { TB.modoRot(torso), TB.modoPos(torso, { "Lado", "Frente / trás", "Cima / baixo" }) },
	})
end

local function montarCabeca()
	botaoResetParte("cabeca", "cabeça")
	local S1 = criarSecao(Content, "ca_ativ", "ATIVAÇÃO", T.ok, 1)
	criarToggle(S1, "Controlar cabeça", function() return animConfig.cabeca end, function(v) animConfig.cabeca = v end, 1)
	local function cabeca() return customPose.cabeca end
	TB.bloco(Content, {
		key = "ca_bloco", titulo = "CABEÇA", cor = T.accent, order = 2,
		modos = {
			TB.modoRot(cabeca, { "Pitch — olhar cima / baixo", "Yaw — virar", "Roll — inclinar" }),
			TB.modoPos(cabeca, { "Lado", "Frente / trás", "Cima / baixo" }),
		},
	})
end

local function montarPernas()
	botaoResetParte("pernas", "pernas")
	local S1 = criarSecao(Content, "pe_ativ", "ATIVAÇÃO", T.ok, 1)
	criarToggle(S1, "Controlar pernas", function() return animConfig.pernas end, function(v) animConfig.pernas = v end, 1)
	local function perna(chave, titulo, ordem)
		local function get() return customPose[chave] end
		TB.bloco(Content, {
			key = "pe_" .. chave, titulo = titulo, cor = T.accent, order = ordem, ao = function() espelharPose(nil, chave) end,
			modos = { TB.modoRot(get), TB.modoPos(get, { "Frente / trás", "Cima / baixo", "Lado" }) },
		})
	end
	perna("pernaDir", "PERNA DIREITA", 2)
	perna("pernaEsq", "PERNA ESQUERDA", 3)
end

local ITU = {
	tipo = "acessorio", parte = "Head", id = "", tex = "", aberto = 1, foco = nil,
	refs = setmetatable({}, { __mode = "k" }),
	est = setmetatable({}, { __mode = "k" }),
}

ItensEmote.status = function(it)
	local l = ITU.refs[it]
	if l and l.Parent then l.Text = it.status or "" end
end
ItensEmote.aoKind = function()
	if devTab == "Itens" then rebuildTab() end
end

local function itemBox(parent, placeholder, texto, order, aoMudar)
	local b = new("TextBox", {
		BackgroundColor3 = T.surface3, BorderSizePixel = 0, Font = F.Code, TextSize = 11, TextColor3 = T.text,
		PlaceholderText = placeholder, PlaceholderColor3 = T.dim, Text = texto, ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 30), LayoutOrder = order, Parent = parent,
	}, { round(8), padding(10, 0, 8, 0), outline(T.stroke, 1, 0.5) })
	b:GetPropertyChangedSignal("Text"):Connect(function() aoMudar(b.Text) end)
	return b
end

local function seletorParte(parent, atual, aoEscolher, order)
	local w = frame({
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = order, Parent = parent,
	}, { lista(4) })
	local P = ItensEmote.PARTES
	criarSegmentado(w, { P[1], P[2], P[3] }, atual, aoEscolher, 1)
	criarSegmentado(w, { P[4], P[5], P[6] }, atual, aoEscolher, 2)
	return w
end

local function nomeDe(opcoes, id)
	for _, x in ipairs(opcoes) do
		if x.id == id then return x.nome end
	end
	return id
end

ITU.MODOS = {
	{ id = "pos", nome = "Posição", cor = T.ax[3] },
	{ id = "rot", nome = "Rotação", cor = T.ax[1] },
	{ id = "size", nome = "Tamanho", cor = T.ax[2] },
}
ITU.CFG = {
	pos = { campo = "pos", min = -5, max = 5, hmin = -50, hmax = 50, dec = 2, marca = 0, passos = { 0.01, 0.1, 0.5 }, sufixo = "", labels = { "Lado", "Cima / baixo", "Frente / trás" } },
	rot = { campo = "rot", min = -360, max = 360, hmin = -720, hmax = 720, dec = 0, marca = 0, passos = { 1, 5, 15, 45 }, sufixo = "°", labels = ROT_LABELS },
	size = { campo = "size", min = 0.05, max = 6, hmin = 0.01, hmax = 50, dec = 2, marca = 1, passos = { 0.01, 0.05, 0.25, 1 }, sufixo = "", labels = { "Largura", "Altura", "Profundidade" } },
}
ITU.COR_TIPO = { acessorio = T.warn, roupa = T.ok, mesh = T.accent }

function ITU.reindexar(modo, idx)
	local function ajustar(v)
		v = ItensEmote.visNorm(v)
		if not v then return nil end
		local r = {}
		if modo == "remover" then
			for j = 1, ItensEmote.MAX - 1 do r[j] = (v[j >= idx and j + 1 or j] ~= false) end
			r[ItensEmote.MAX] = true
		else
			for j = 1, ItensEmote.MAX do
				if j < idx then r[j] = v[j] ~= false
				elseif j == idx then r[j] = v[idx - 1] ~= false
				else r[j] = v[j - 1] ~= false end
			end
		end
		return ItensEmote.visNorm(r)
	end
	customPose.itensVis = ajustar(customPose.itensVis)
	if ItensEmote.aoReindexarKeys then ItensEmote.aoReindexarKeys(ajustar) end
end

function ITU.estado(it)
	local e = ITU.est[it]
	if not e then
		e = { modo = "pos", passo = { pos = 0.1, rot = 5, size = 0.05 }, prop = true }
		ITU.est[it] = e
	end
	return e
end

function ITU.card(B, it, i, refazer)
	local e = ITU.estado(it)
	local EIXOS = { "x", "y", "z" }

	ITU.refs[it] = txt({
		Text = it.status or "", TextSize = 10, TextColor3 = T.dim, TextWrapped = true,
		Size = UDim2.new(1, 0, 0, 14), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 0, Parent = B,
	})

	local function rodape(ordem)
		local linha = frame({ BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 30), LayoutOrder = ordem, Parent = B }, { lista(4, Enum.FillDirection.Horizontal) })
		return linha
	end

	if it.kind == "roupa" then
		local linha = rodape(20)
		local remover = btn({
			Text = "Remover", Font = F.GothamBold, TextSize = 10, TextColor3 = T.danger, BackgroundColor3 = T.surface2,
			Size = UDim2.new(1, 0, 1, 0), Parent = linha,
		}, { round(9), outline(T.stroke, 1, 0.3) })
		hoverFX(remover, T.surface2, T.surface3)
		remover.MouseButton1Click:Connect(function()
			salvarSnapshotPose()
			table.remove(customPose.itens, i)
			ITU.reindexar("remover", i)
			ITU.refs[it] = nil
			refazer()
		end)
		return
	end

	do
		local function visivel()
			local v = customPose.itensVis
			return not (v and v[i] == false)
		end
		local visBtn = btn({
			Font = F.GothamBold, TextSize = 10, BackgroundColor3 = T.surface2,
			Size = UDim2.new(1, 0, 0, 28), LayoutOrder = 1, Parent = B,
		}, { round(9), outline(T.stroke, 1, 0.3) })
		hoverFX(visBtn, T.surface2, T.surface3)
		local function pintar()
			local on = visivel()
			visBtn.Text = on and "Neste keyframe: VISÍVEL" or "Neste keyframe: OCULTO"
			visBtn.TextColor3 = on and T.ok or T.danger
		end
		pintar()
		visBtn.MouseButton1Click:Connect(function()
			local novo = {}
			for j = 1, #customPose.itens do
				local v = customPose.itensVis
				novo[j] = not (v and v[j] == false)
			end
			novo[i] = not visivel()
			customPose.itensVis = ItensEmote.visNorm(novo)
			pintar()
			if ItensEmote.aoMudarVis then ItensEmote.aoMudarVis() end
		end)
	end

	seletorParte(B, it.parte, function(id)
		salvarSnapshotPose()
		it.parte = id
		refazer()
	end, 2)

	local resumoBox = frame({
		BackgroundColor3 = T.surface2, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 3, Parent = B,
	}, { round(9), padding(10, 6, 10, 6), outline(T.stroke, 1, 0.5) })
	local resumoLbl = txt({
		Font = F.Code, TextSize = 10, RichText = true, TextColor3 = T.sub, Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y, Parent = resumoBox,
	})
	local function resumo()
		local p, r, s = it.pos, it.rot, it.size
		local function lin(m, valores)
			return string.format('<font color="#%s">%s</font>  %s', ITU.MODOS[m].cor:ToHex(), ({ "POS", "ROT", "TAM" })[m], valores)
		end
		resumoLbl.Text = lin(1, string.format("%.2f  %.2f  %.2f", p.x, p.y, p.z)) .. "\n"
			.. lin(2, string.format("%.0f°  %.0f°  %.0f°", r.x, r.y, r.z)) .. "\n"
			.. lin(3, string.format("%.2f  %.2f  %.2f", s.x, s.y, s.z))
	end
	resumo()

	local paineis = {}
	TB.abas(B, 4, ITU.MODOS, e.modo, function(id)
		e.modo = id
		for mid, p in pairs(paineis) do p.Visible = (mid == id) end
	end)

	local function criarPainel(m)
		local cfg = ITU.CFG[m.id]
		local function tab() return it[cfg.campo] end
		local P = frame({
			BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 5, Visible = (m.id == e.modo), Parent = B,
		}, { lista(4) })
		paineis[m.id] = P

		local linha = frame({ BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 24), LayoutOrder = 1, Parent = P }, { lista(4, Enum.FillDirection.Horizontal) })
		txt({ Text = "Passo", TextSize = 10, TextColor3 = T.dim, Size = UDim2.fromOffset(40, 24), LayoutOrder = 0, Parent = linha })
		local chips = {}
		local function pintarPassos()
			for v, b in pairs(chips) do
				local sel = (v == e.passo[m.id])
				b.BackgroundColor3 = sel and T.accentSoft or T.surface2
				b.TextColor3 = sel and T.text or T.sub
			end
		end
		for k, v in ipairs(cfg.passos) do
			local b = btn({
				Text = tostring(v) .. cfg.sufixo, Font = F.Code, TextSize = 10, TextColor3 = T.sub, BackgroundColor3 = T.surface2,
				Size = UDim2.fromOffset(46, 24), LayoutOrder = k, Parent = linha,
			}, { round(7), outline(T.stroke, 1, 0.5) })
			chips[v] = b
			b.MouseButton1Click:Connect(function()
				e.passo[m.id] = v
				pintarPassos()
			end)
		end
		pintarPassos()

		local ctr = {}
		local function sync()
			for k, eixo in ipairs(EIXOS) do ctr[k].visual(tab()[eixo]) end
			resumo()
		end
		for k, eixo in ipairs(EIXOS) do
			ctr[k] = TB.eixo(P, {
				axis = k, label = cfg.labels[k], min = cfg.min, max = cfg.max, hmin = cfg.hmin, hmax = cfg.hmax,
				dec = cfg.dec, marca = cfg.marca, order = 1 + k,
				get = function() return tab()[eixo] end,
				passo = function() return e.passo[m.id] end,
				set = function(v)
					local t = tab()
					local antes = t[eixo]
					t[eixo] = v
					if m.id == "size" and e.prop and antes and antes > 0 then
						local f = v / antes
						for j, eixo2 in ipairs(EIXOS) do
							if j ~= k then
								local nv = clamp(math.floor(t[eixo2] * f * 100 + 0.5) / 100, cfg.hmin, cfg.hmax)
								t[eixo2] = nv
								ctr[j].visual(nv)
							end
						end
					end
					resumo()
				end,
			})
		end

		local function acao(fn)
			return function()
				salvarSnapshotPose()
				fn(tab())
				sync()
			end
		end
		if m.id == "pos" then
			TB.atalhos(P, 5, {
				{ "Zerar", acao(function(t) t.x, t.y, t.z = 0, 0, 0 end) },
				{ "Inverter X", acao(function(t) t.x = 0 - t.x end) },
				{ "Inverter Y", acao(function(t) t.y = 0 - t.y end) },
				{ "Inverter Z", acao(function(t) t.z = 0 - t.z end) },
			})
		elseif m.id == "rot" then
			local function mais90(eixo)
				return acao(function(t)
					local v = t[eixo] + 90
					if v > 360 then v = v - 720 end
					t[eixo] = v
				end)
			end
			TB.atalhos(P, 5, {
				{ "Zerar", acao(function(t) t.x, t.y, t.z = 0, 0, 0 end) },
				{ "+90° X", mais90("x") },
				{ "+90° Y", mais90("y") },
				{ "+90° Z", mais90("z") },
			})
		else
			criarToggle(P, "Proporcional (os 3 eixos juntos)", function() return e.prop end, function(v) e.prop = v end, 5)
			local function mult(f)
				return acao(function(t)
					for _, eixo in ipairs(EIXOS) do t[eixo] = clamp(math.floor(t[eixo] * f * 100 + 0.5) / 100, cfg.hmin, cfg.hmax) end
				end)
			end
			TB.atalhos(P, 6, {
				{ "1 : 1", acao(function(t) t.x, t.y, t.z = 1, 1, 1 end) },
				{ "× 2", mult(2) },
				{ "÷ 2", mult(0.5) },
				{ "Igualar X", acao(function(t) t.y, t.z = t.x, t.x end) },
			})
		end
	end
	for _, m in ipairs(ITU.MODOS) do criarPainel(m) end

	local linha = rodape(20)
	local function botaoRodape(texto, cor, ordem)
		local b = btn({
			Text = texto, Font = F.GothamBold, TextSize = 10, TextColor3 = cor, BackgroundColor3 = T.surface2,
			Size = UDim2.new(1 / 3, -3, 1, 0), LayoutOrder = ordem, Parent = linha,
		}, { round(9), outline(T.stroke, 1, 0.3) })
		hoverFX(b, T.surface2, T.surface3)
		return b
	end
	botaoRodape("Duplicar", T.sub, 1).MouseButton1Click:Connect(function()
		if #customPose.itens >= ItensEmote.MAX then return end
		salvarSnapshotPose()
		local copia = ItensEmote.copiar({ it })[1]
		if not copia then return end
		table.insert(customPose.itens, i + 1, copia)
		ITU.reindexar("inserir", i + 1)
		ITU.aberto = i + 1
		refazer(i + 1)
	end)
	botaoRodape("Resetar", T.sub, 2).MouseButton1Click:Connect(function()
		salvarSnapshotPose()
		it.pos.x, it.pos.y, it.pos.z = 0, 0, 0
		it.rot.x, it.rot.y, it.rot.z = 0, 0, 0
		it.size.x, it.size.y, it.size.z = 1, 1, 1
		refazer()
	end)
	botaoRodape("Remover", T.danger, 3).MouseButton1Click:Connect(function()
		salvarSnapshotPose()
		table.remove(customPose.itens, i)
		ITU.reindexar("remover", i)
		ITU.refs[it] = nil
		refazer()
	end)
end

local function montarItens()
	botaoResetParte("itens", "itens")

	local function refazer(foco)
		if foco then
			ITU.foco = foco
			rebuildTab()
		else
			local cp = Content.CanvasPosition
			rebuildTab()
			task.delay(0.04, function() Content.CanvasPosition = cp end)
		end
	end

	local S1 = criarSecao(Content, "it_add", string.format("ADICIONAR ITEM  •  %d/%d", #customPose.itens, ItensEmote.MAX), T.ok, 1)
	criarSegmentado(S1, ItensEmote.TIPOS, ITU.tipo, function(id)
		ITU.tipo = id
		rebuildTab()
	end, 1)
	itemBox(S1, ITU.tipo == "mesh" and "MeshId (número)" or "ID do asset (número)", ITU.id, 2, function(s) ITU.id = s end)
	if ITU.tipo == "mesh" then
		itemBox(S1, "TextureId (opcional)", ITU.tex, 3, function(s) ITU.tex = s end)
	end
	txt({ Text = "Parte do corpo", Font = F.GothamBold, TextSize = 10, TextColor3 = T.dim, Size = UDim2.new(1, 0, 0, 16), LayoutOrder = 4, Parent = S1 })
	seletorParte(S1, ITU.parte, function(id)
		ITU.parte = id
		rebuildTab()
	end, 5)
	local addBtn = btn({
		Text = "Adicionar", Font = F.GothamBold, TextSize = 12, BackgroundColor3 = T.accent, TextColor3 = Color3.new(1, 1, 1),
		Size = UDim2.new(1, 0, 0, 34), LayoutOrder = 6, Parent = S1,
	}, { round(10), padding(24, 0, 8, 0) })
	T.Icones.lado(addBtn, "_mais", 14, 2, 20)
	hoverFX(addBtn, T.accent, Color3.fromRGB(148, 134, 255))
	local aviso = txt({ Text = "", TextSize = 10, TextColor3 = T.danger, TextWrapped = true, Size = UDim2.new(1, 0, 0, 14), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 7, Parent = S1 })
	txt({
		Text = "Acessório e Roupa: ID do catálogo (precisa de executor com GetObjects). Mesh: MeshId, e TextureId se quiser textura. Os Exportar já levam os itens.",
		TextSize = 10, TextColor3 = T.dim, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top,
		Size = UDim2.new(1, 0, 0, 40), LayoutOrder = 8, Parent = S1,
	})
	addBtn.MouseButton1Click:Connect(function()
		local id = ITU.id:match("%d+")
		if not id or #id > 20 then
			aviso.Text = "Digite o número do ID."
			return
		end
		if #customPose.itens >= ItensEmote.MAX then
			aviso.Text = "Máximo de " .. ItensEmote.MAX .. " itens por emote."
			return
		end
		salvarSnapshotPose()
		local tex = (ITU.tipo == "mesh") and ITU.tex:match("%d+") or nil
		table.insert(customPose.itens, {
			tipo = ITU.tipo, id = id, parte = ITU.parte, tex = tex or "",
			pos = { x = 0, y = 0, z = 0 }, rot = { x = 0, y = 0, z = 0 }, size = { x = 1, y = 1, z = 1 },
		})
		ITU.id, ITU.tex = "", ""
		ITU.aberto = #customPose.itens
		refazer(#customPose.itens)
	end)

	if #customPose.itens == 0 then
		local vazio = frame({
			BackgroundColor3 = T.surface, Size = UDim2.new(1, 0, 0, 54), LayoutOrder = 2, Parent = Content,
		}, { round(12), outline(T.stroke, 1, 0.55) })
		txt({
			Text = "Nenhum item neste emote ainda.\nAdicione um acima para abrir a toolbox.", TextSize = 11, TextColor3 = T.dim,
			TextXAlignment = CENTER, TextWrapped = true, Size = UDim2.fromScale(1, 1), Parent = vazio,
		})
	end

	local focoSec = nil
	for i, it in ipairs(customPose.itens) do
		local key = "it_item" .. i
		if i == ITU.foco then secOpen[key] = true end
		local titulo = string.format("#%d  %s  ·  %s  →  %s", i, nomeDe(ItensEmote.TIPOS, it.tipo), it.id, nomeDe(ItensEmote.PARTES, it.parte))
		local B = criarSecao(Content, key, titulo, ITU.COR_TIPO[it.tipo] or T.warn, 10 + i, i == ITU.aberto)
		if i == ITU.foco then focoSec = B.Parent end
		ITU.card(B, it, i, refazer)
	end

	if focoSec then
		ITU.foco = nil
		task.delay(0.06, function()
			if focoSec.Parent then
				local y = (focoSec.AbsolutePosition.Y - Content.AbsolutePosition.Y) / devScale.Scale + Content.CanvasPosition.Y - 4
				Content.CanvasPosition = Vector2.new(0, math.max(0, y))
			end
		end)
	end
end

local MONTADORES = { Bracos = montarBracos, Maos = montarMaos, Torso = montarTorso, Cabeca = montarCabeca, Pernas = montarPernas, Itens = montarItens }

function rebuildTab()
	for _, c in ipairs(Content:GetChildren()) do
		if c:IsA("GuiObject") then c:Destroy() end
	end
	for id, b in pairs(tabBtns) do
		local sel = (id == devTab)
		b.BackgroundTransparency = sel and 0 or 1
		b.BackgroundColor3 = T.accent
		b.TextColor3 = sel and Color3.new(1, 1, 1) or T.sub
	end
	Content.CanvasPosition = Vector2.new(0, 0)
	MONTADORES[devTab]()
end

local devFoot = frame({ BackgroundTransparency = 1, Position = UDim2.new(0, 12, 1, -54), Size = UDim2.new(1, -24, 0, 42), Parent = DevPanel }, { lista(8, Enum.FillDirection.Horizontal) })
local resetBtn = btn({ Text = "Resetar", Font = F.GothamBold, TextSize = 11, Size = UDim2.new(0.26, -6, 1, 0), LayoutOrder = 2, Parent = devFoot }, { round(11), outline(T.stroke, 1, 0.3) })
local exportBtn = btn({ Text = "Exportar", Font = F.GothamBold, TextSize = 11, BackgroundColor3 = T.accent, TextColor3 = Color3.new(1, 1, 1), Size = UDim2.new(0.48, -4, 1, 0), LayoutOrder = 3, Parent = devFoot }, { round(11) })
hoverFX(resetBtn, T.surface2, T.surface3)
local desfazerBtn = btn({ Text = "Desfazer", Font = F.GothamBold, TextSize = 11, Size = UDim2.new(0.26, -6, 1, 0), LayoutOrder = 1, Parent = devFoot }, { round(11), outline(T.stroke, 1, 0.3) })
hoverFX(desfazerBtn, T.surface2, T.surface3)
hoverFX(exportBtn, T.accent, Color3.fromRGB(148, 134, 255))

local espelharBtn = btn({ Text = "Espelhar", Font = F.GothamBold, TextSize = 11, Size = UDim2.new(0.5, -3, 1, 0), LayoutOrder = 1, Parent = toolBar }, { round(11), outline(T.stroke, 1, 0.3) })
local espelharV2Btn = btn({ Text = "Trocar lados", Font = F.GothamBold, TextSize = 11, Size = UDim2.new(0.5, -3, 1, 0), LayoutOrder = 2, Parent = toolBar }, { round(11), outline(T.stroke, 1, 0.3) })
hoverFX(espelharV2Btn, T.surface2, T.surface3)
espelharV2Btn.MouseButton1Click:Connect(function()
	trocarLados()
	rebuildTab()
end)
local function pintarEspelhar()
	espelharBtn.BackgroundColor3 = espelhar and T.ok or T.surface2
	espelharBtn.TextColor3 = espelhar and T.bg or T.sub
	espelharBtn.Text = "Espelhar"
	if espelhar then T.Icones.direita(espelharBtn, "_check", 12, 3, 6) else T.Icones.limpar(espelharBtn) end
end
pintarEspelhar()
espelharBtn.MouseButton1Click:Connect(function()
	espelhar = not espelhar
	pintarEspelhar()
	if espelhar then

		espelharPose(currentHand, devTab == "Pernas" and "pernaDir" or nil)
		rebuildTab()
	end
end)

local function fmt(n)
	n = math.floor(n * 100 + 0.5) / 100 + 0
	return tostring(n)
end

local function gerarLuaBase()
	local function v3(t) return string.format("{ x = %s, y = %s, z = %s }", fmt(t.x), fmt(t.y), fmt(t.z)) end
	local function br(t) return string.format("{ x = %s, y = %s, z = %s, px = %s, py = %s, pz = %s }", fmt(t.x), fmt(t.y), fmt(t.z), fmt(t.px or 0), fmt(t.py or 0), fmt(t.pz or 0)) end
	local function dedos(h)
		local s = {}
		for i = 1, 5 do
			local d = h.dedos[i]
			if dedoTemExtra(d) then

				s[i] = string.format("{%s,%s,%s,%s,%s,%s,%s,%s}", fmt(d[1]), fmt(d[2]), fmt(d[3] or 0), fmt(d[4] or 0), fmt(d[5] or 0), fmt(d[6] or 0), fmt(d[7] or 0), fmt(d[8] or 0))
			else
				s[i] = string.format("{%s,%s}", fmt(d[1]), fmt(d[2]))
			end
		end
		return "{ " .. table.concat(s, ", ") .. " }"
	end
	local D, E = customPose.direita, customPose.esquerda
	return string.format(
		'["%s"] = {\n\tdir = %s, palmaDir = %s,\n\tdedosDir = %s, afastDir = %s,\n\tesq = %s, palmaEsq = %s,\n\tdedosEsq = %s, afastEsq = %s,\n\tcabeca = %s, torso = %s,\n\tpernaDir = %s, pernaEsq = %s\n},',
		currentEmote or "Nenhum",
		br(D.braco), v3(D.palma), dedos(D), fmt(D.afastamento),
		br(E.braco), v3(E.palma), dedos(E), fmt(E.afastamento),
		br(customPose.cabeca), br(customPose.torso), br(customPose.pernaDir), br(customPose.pernaEsq)
	)
end

local function gerarLua()
	local s = gerarLuaBase()
	local itensTxt = ItensEmote.texto(customPose.itens, "\t")
	if itensTxt then s = s:sub(1, -4) .. ",\n" .. itensTxt .. "\n}," end
	return s
end

local ExportModal = frame({
	BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.35, Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 20, Parent = DevPanel,
}, { round(16) })
local exportCard = frame({
	BackgroundColor3 = T.surface, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -28, 0, 330), ZIndex = 21, Parent = ExportModal,
}, { round(14), outline(T.stroke, 1, 0.1) })
txt({ Text = "Exportar pose", Font = F.GothamBold, TextSize = 14, Position = UDim2.fromOffset(16, 12), Size = UDim2.new(1, -32, 0, 20), ZIndex = 22, Parent = exportCard })
txt({ Text = "Selecione tudo e copie. Cole dentro de defaultEmotes.\nDedo: {base, ponta} ou {base, ponta, rotX, rotY, rotZ, posX, posY, posZ}", TextSize = 11, TextColor3 = T.dim, TextYAlignment = Enum.TextYAlignment.Top, Position = UDim2.fromOffset(16, 32), Size = UDim2.new(1, -32, 0, 30), ZIndex = 22, Parent = exportCard })
local exportBox = new("TextBox", {
	BackgroundColor3 = T.bg, BorderSizePixel = 0, Font = F.Code, TextSize = 10, TextColor3 = T.ok, TextXAlignment = LEFT,
	TextYAlignment = Enum.TextYAlignment.Top, MultiLine = true, TextEditable = false, ClearTextOnFocus = false, TextWrapped = true,
	Position = UDim2.fromOffset(14, 68), Size = UDim2.new(1, -28, 1, -122), ZIndex = 22, Parent = exportCard,
}, { round(8), padding(8) })
local exportClose = btn({ Text = "Fechar", Font = F.GothamBold, TextSize = 12, Size = UDim2.new(1, -28, 0, 34), Position = UDim2.new(0, 14, 1, -46), ZIndex = 22, Parent = exportCard }, { round(10) })
hoverFX(exportClose, T.surface2, T.surface3)
exportClose.MouseButton1Click:Connect(function() ExportModal.Visible = false end)

do
	local e = (getgenv and getgenv()) or _G
	if e.EMOTEZ_PONTE then
		e.EMOTEZ_PONTE.textoDev = function()
			if not (currentEmote and DevPanel.Visible) then return nil end
			return gerarLua()
		end
		e.EMOTEZ_PONTE.nomeDev = function()
			if currentEmote and DevPanel.Visible then return currentEmote end
			return nil
		end
	end
end

exportBtn.MouseButton1Click:Connect(function()
	local s = gerarLua()
	exportBox.Text = s
	ExportModal.Visible = true
	print("========== COPIE A POSE ABAIXO ==========")
	print(s)
	print("=========================================")
	pcall(function() setclipboard(s) end)
end)

resetBtn.MouseButton1Click:Connect(function()
	if currentEmote and defaultEmotes[currentEmote] then
		carregarEmote(currentEmote)
		rebuildTab()
	end
end)

local prevNome
desfazerBtn.MouseButton1Click:Connect(function()
	local nome = restaurarSnapshotPose()
	if not nome then return end
	devTitle.Text = nome
	prevNome.Text = nome
	rebuildTab()
end)

local PREV_W, PREV_H = 230, 250
local ANIM_H_REF = 202
local DevPreviewWin = frame({
	Name = "DevPreview", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -12, 1, -(12 + ANIM_H_REF + 8)), Size = UDim2.fromOffset(PREV_W, PREV_H),
	BackgroundColor3 = T.bg, Visible = false, Parent = MainGui,
}, { round(16), outline(T.stroke, 1, 0.1) })
local prevScale = new("UIScale", { Parent = DevPreviewWin })
prevScale.Scale = 1
do
	local function aplicar()
		local vp = MainGui.AbsoluteSize
		if vp.X > 0 then prevScale.Scale = math.min(1, (vp.X - 24) / PREV_W, (vp.Y - 24) / PREV_H) end
	end
	MainGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(aplicar)
	aplicar()
end
local prevHead = frame({ BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 40), Parent = DevPreviewWin })
makeDraggable(DevPreviewWin, prevHead)
txt({ Text = "PREVIEW", Font = F.GothamBold, TextSize = 10, TextColor3 = T.dim, Position = UDim2.fromOffset(16, 8), Size = UDim2.fromOffset(100, 14), Parent = prevHead })
prevNome = txt({ Text = "—", Font = F.GothamBold, TextSize = 13, TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(16, 21), Size = UDim2.new(1, -146, 0, 16), Parent = prevHead })
local prevReset = btn({ Text = "180°", Font = F.GothamBold, TextSize = 10, TextColor3 = T.sub, Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, -94, 0, 6), Parent = prevHead }, { round(14) })
hoverFX(prevReset, T.surface2, T.surface3)
local prevAnim = btn({ Text = "", TextSize = 13, TextColor3 = T.ok, Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, -124, 0, 6), Parent = prevHead }, { round(14) })
hoverFX(prevAnim, T.surface2, T.surface3)
T.Icones.centro(prevAnim, "_play", 14, 2)
local devVP = novoViewport({ Position = UDim2.fromOffset(10, 44), Size = UDim2.new(1, -20, 1, -44 - 34), BackgroundColor3 = T.surface, Parent = DevPreviewWin })
local devPreview = criarPreview(devVP)
devPreview.setCustom(true)
prevReset.MouseButton1Click:Connect(function() devPreview.girar() end)
do
	local animando = true
	devPreview.setAnimar(true)
	prevAnim.MouseButton1Click:Connect(function()
		animando = not animando
		devPreview.setAnimar(animando)
		T.Icones.centro(prevAnim, animando and "_play" or "_pause", 14, 2)
		prevAnim.TextColor3 = animando and T.ok or T.dim
	end)
end
txt({ Text = (UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled) and "arraste para girar • pinça = zoom" or "arraste para girar • scroll = zoom", TextSize = 10, TextColor3 = T.dim, TextXAlignment = CENTER, Position = UDim2.new(0, 0, 1, -26), Size = UDim2.new(1, 0, 0, 16), Parent = DevPreviewWin })
janelaControles({
	win = DevPreviewWin, head = prevHead, scale = prevScale, w = PREV_W, h = PREV_H, headH = 40,
	posMin = UDim2.new(1, -64, 0, 7), posX = UDim2.new(1, -34, 0, 7), size = 26,
	iniciarMin = true, fixaBase = true,
	ativo = function() return DevPanel.Visible end, pai = DevPanel,
	onMin = function(min) devPreview.setActive((not min) and DevPanel.Visible) end,
	onHide = function() devPreview.setActive(false) end,
	onShow = function() devPreview.setActive(DevPanel.Visible) end,
})

local SEL_W, SEL_H = 230, 374
local LOCO_PAINEL_W = 210
local DevSelector = frame({
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, -(LOCO_PAINEL_W + 10) / 2, 0.5, 0), Size = UDim2.fromOffset(SEL_W, SEL_H),
	BackgroundColor3 = T.bg, Visible = false, ZIndex = 30, Parent = MainGui,
}, { round(14), outline(T.stroke, 1, 0.1), padding(10) })
local selScale = new("UIScale", { Parent = DevSelector })
ajustarEscala(selScale, SEL_W + 24 + LOCO_PAINEL_W + 10, SEL_H + 24)
local selHead = frame({ BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 30), Position = UDim2.fromOffset(0, 0), ZIndex = 30, Parent = DevSelector })
local selList = new("ScrollingFrame", {
	BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(0, 108), Size = UDim2.new(1, 0, 1, -108),
	CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3,
	ScrollBarImageColor3 = T.stroke, ScrollingDirection = Enum.ScrollingDirection.Y, ZIndex = 30, Parent = DevSelector,
}, { lista(4), padding(0, 0, 6, 2) })
makeDraggable(DevSelector, selHead)
local selBadge = frame({ BackgroundColor3 = Color3.fromRGB(64, 48, 14), Size = UDim2.fromOffset(36, 20), Position = UDim2.fromOffset(0, 5), ZIndex = 31, Parent = selHead }, { round(7) })
txt({ Text = "ANIM", Font = F.GothamBold, TextSize = 11, TextColor3 = T.warn, TextXAlignment = CENTER, Size = UDim2.fromScale(1, 1), ZIndex = 32, Parent = selBadge })
txt({ Text = "Escolha o emote", Font = F.GothamBold, TextSize = 12, Position = UDim2.fromOffset(44, 0), Size = UDim2.new(1, -80, 1, 0), ZIndex = 31, Parent = selHead })
local closeSel = btn({ Text = "", TextSize = 13, TextColor3 = T.sub, Size = UDim2.fromOffset(26, 26), Position = UDim2.new(1, -26, 0, 2), ZIndex = 31, Parent = selHead }, { round(13) })
hoverFX(closeSel, T.surface2, T.danger)
T.Icones.centro(closeSel, "_fechar", 14, 32)
closeSel.MouseButton1Click:Connect(function() DevSelector.Visible = false end)

local animNovo
local animCarregar

local criarNomeBox = new("TextBox", {
	BackgroundColor3 = T.surface3, BorderSizePixel = 0, Font = F.Code, TextSize = 11, TextColor3 = T.text,
	PlaceholderText = "nome do novo emote", PlaceholderColor3 = T.dim, Text = "", ClearTextOnFocus = false,
	TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(0, 34), Size = UDim2.new(1, -78, 0, 28), ZIndex = 31, Parent = DevSelector,
}, { round(7), padding(8, 0, 8, 0) })
local criarBtn = btn({
	Text = "Criar", Font = F.GothamBold, TextSize = 11, BackgroundColor3 = T.accent, TextColor3 = Color3.new(1, 1, 1),
	Position = UDim2.new(1, -72, 0, 34), Size = UDim2.fromOffset(72, 28), ZIndex = 31, Parent = DevSelector,
}, { round(7), padding(20, 0, 4, 0) })
T.Icones.lado(criarBtn, "_mais", 14, 32, 17)
hoverFX(criarBtn, T.accent, Color3.fromRGB(148, 134, 255))
local criarMsg = txt({
	Text = "", TextSize = 10, TextColor3 = T.danger, Position = UDim2.fromOffset(0, 62), Size = UDim2.new(1, 0, 0, 12), ZIndex = 31, Parent = DevSelector,
})

local function poseEmBranco()
	local function b6() return { x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0 } end
	local function v3() return { x = 0, y = 0, z = 0 } end
	local function mao() return { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} } end
	return {
		dir = b6(), palmaDir = v3(), dedosDir = mao(), afastDir = 0,
		esq = b6(), palmaEsq = v3(), dedosEsq = mao(), afastEsq = 0,
		cabeca = b6(), torso = b6(), pernaDir = b6(), pernaEsq = b6(),
	}
end

local abrirDev
local adicionarLinhaDev

local function criarEmoteNovo()
	local n = criarNomeBox.Text:gsub('["\\%c]', ""):gsub("^%s+", ""):gsub("%s+$", "")
	if n == "" then
		criarMsg.Text = "Digite um nome para o emote."
		return
	end
	if defaultEmotes[n] or EMOTE_POR_NOME[n] then
		criarMsg.Text = "Já existe um emote com esse nome."
		return
	end
	criarMsg.Text = ""
	defaultEmotes[n] = poseEmBranco()
	criarNomeBox.Text = ""
	adicionarLinhaDev(n, "✨")
	abrirDev(n)
	if animNovo then animNovo(n) end
end

criarBtn.MouseButton1Click:Connect(criarEmoteNovo)
criarNomeBox.FocusLost:Connect(function(enter)
	if enter then criarEmoteNovo() end
end)
criarNomeBox:GetPropertyChangedSignal("Text"):Connect(function() criarMsg.Text = "" end)

do
	local function lerTabelaLua(src)
		src = src:gsub("%-%-%[(=*)%[.-%]%1%]", " "):gsub("%-%-[^\n]*", " ")
		src = src:gsub("^%s*return%s+", "")
		src = src:gsub("^%s*local%s+[%w_]+%s*=%s*", "")
		src = src:gsub("^%s*defaultEmotes%s*%[", "[")
		if #src > 400000 then error("código grande demais", 0) end
		local ini = src:find("%S")
		if not ini then error("cole o código da animação primeiro", 0) end
		if src:sub(ini, ini) ~= "{" then
			src = "{" .. src .. "\n}"
			ini = 1
		end

		local len = #src
		local pos = ini

		local function erro(msg)
			error("linha " .. select(2, src:sub(1, pos):gsub("\n", "\n")) + 1 .. ": " .. msg, 0)
		end
		local function pular()
			pos = src:find("%S", pos) or (len + 1)
		end

		local parseValor

		local function parseString()
			local q = src:sub(pos, pos)
			local i = pos + 1
			local buf = {}
			while i <= len do
				local c = src:sub(i, i)
				if c == "\\" then
					local n = src:sub(i + 1, i + 1)
					if n == "n" then buf[#buf + 1] = "\n"
					elseif n == "t" then buf[#buf + 1] = "\t"
					else buf[#buf + 1] = n end
					i = i + 2
				elseif c == q then
					pos = i + 1
					return table.concat(buf)
				else
					buf[#buf + 1] = c
					i = i + 1
				end
			end
			erro("texto sem fechar as aspas")
		end

		local function parseTabela(prof)
			if prof > 16 then erro("tabelas aninhadas demais") end
			pos = pos + 1
			local t, n = {}, 0
			while true do
				pular()
				if pos > len then erro("faltou fechar uma chave }") end
				local c = src:sub(pos, pos)
				if c == "}" then
					pos = pos + 1
					return t
				elseif c == "," or c == ";" then
					pos = pos + 1
				elseif c == "[" then
					pos = pos + 1
					local chave = parseValor(prof + 1)
					pular()
					if src:sub(pos, pos) ~= "]" then erro("esperava ]") end
					pos = pos + 1
					pular()
					if src:sub(pos, pos) ~= "=" then erro("esperava =") end
					pos = pos + 1
					local v = parseValor(prof + 1)
					if chave == nil then erro("nome vazio") end
					t[chave] = v
				else
					local nome = src:match("^[%a_][%w_]*", pos)
					local eq = nome and src:match("^%s*()=", pos + #nome)
					if eq then
						pos = eq + 1
						t[nome] = parseValor(prof + 1)
					else
						n = n + 1
						t[n] = parseValor(prof + 1)
					end
				end
			end
		end

		function parseValor(prof)
			pular()
			local c = src:sub(pos, pos)
			if c == "{" then
				return parseTabela(prof)
			elseif c == '"' or c == "'" then
				return parseString()
			elseif c ~= "" and c:match("[%d%-%.]") then
				local s = src:match("^%-?%d+%.?%d*[eE][%+%-]?%d+", pos) or src:match("^%-?%d+%.?%d*", pos) or src:match("^%-?%.%d+", pos)
				if not s then erro("número inválido") end
				pos = pos + #s
				return tonumber(s)
			end
			local nome = src:match("^[%a_][%w_]*", pos)
			if nome == "true" then pos = pos + 4 return true end
			if nome == "false" then pos = pos + 5 return false end
			if nome == "nil" then pos = pos + 3 return nil end
			erro("não entendi '" .. src:sub(pos, pos + 12) .. "' (só aceito tabelas, números, textos e true/false)")
		end

		return parseTabela(1)
	end

	local function num(v, padrao)
		if type(v) == "number" and v == v and v > -1e6 and v < 1e6 then return v end
		return padrao or 0
	end
	local function b6(t)
		t = type(t) == "table" and t or {}
		return { x = num(t.x), y = num(t.y), z = num(t.z), px = num(t.px), py = num(t.py), pz = num(t.pz) }
	end
	local function b3(t)
		t = type(t) == "table" and t or {}
		return { x = num(t.x), y = num(t.y), z = num(t.z) }
	end
	local function mao(t)
		local r = {}
		for i = 1, 5 do
			local s = type(t) == "table" and type(t[i]) == "table" and t[i] or nil
			if s then
				local d = {}
				for k = 1, 8 do d[k] = num(s[k]) end
				r[i] = d
			else
				r[i] = { 10, 10, 0, 0, 0, 0, 0, 0 }
			end
		end
		return r
	end
	local function poseDe(s)
		return {
			dir = b6(s.dir), palmaDir = b3(s.palmaDir), dedosDir = mao(s.dedosDir), afastDir = num(s.afastDir),
			esq = b6(s.esq), palmaEsq = b3(s.palmaEsq), dedosEsq = mao(s.dedosEsq), afastEsq = num(s.afastEsq),
			cabeca = b6(s.cabeca), torso = b6(s.torso), pernaDir = b6(s.pernaDir), pernaEsq = b6(s.pernaEsq),
			usa = USA.norm(s.usa),
			vel = (type(s.vel) == "number") and clamp(s.vel, 0, 500) or nil,
			itensVis = ItensEmote.visNorm(s.itensVis),
		}
	end

	local function emoteDe(s)
		if type(s.frames) == "table" then
			local frames = {}
			for _, f in ipairs(s.frames) do
				if type(f) == "table" and #frames < 200 then
					local p = poseDe(f)
					p.t = math.max(num(f.t), 0)
					frames[#frames + 1] = p
				end
			end
			if #frames > 0 then
				table.sort(frames, function(a, b) return a.t < b.t end)
				local ultimo = frames[#frames].t
				local usa
				if type(s.usa) == "table" then
					usa = { bracoDir = s.usa.bracoDir ~= false, bracoEsq = s.usa.bracoEsq ~= false, cabeca = s.usa.cabeca == true, torso = s.usa.torso == true, pernas = s.usa.pernas == true }
				else
					usa = { bracoDir = true, bracoEsq = true, cabeca = false, torso = false, pernas = false }
					for _, f in ipairs(frames) do
						if naoZero(f.cabeca) then usa.cabeca = true end
						if naoZero(f.torso) then usa.torso = true end
						if naoZero(f.pernaDir) or naoZero(f.pernaEsq) then usa.pernas = true end
					end
				end
				for _, f in ipairs(frames) do
					if f.usa then usa = USA.uniao(frames, usa) break end
				end
				local d = {
					animado = true,
					duracao = math.max(num(s.duracao, ultimo > 0 and ultimo or 1), ultimo, 0.1),
					loop = s.loop ~= false,
					suave = s.suave ~= false,
					usa = usa,
					frames = frames,
					itens = ItensEmote.copiar(s.itens),
				}
				local f = frames[1]
				d.dir, d.esq = f.dir, f.esq
				d.palmaDir, d.palmaEsq = f.palmaDir, f.palmaEsq
				d.dedosDir, d.dedosEsq = f.dedosDir, f.dedosEsq
				d.afastDir, d.afastEsq = f.afastDir, f.afastEsq
				d.cabeca, d.torso = f.cabeca, f.torso
				d.pernaDir, d.pernaEsq = f.pernaDir, f.pernaEsq
				return d
			end
		end
		local p = poseDe(s)
		p.itens = ItensEmote.copiar(s.itens)
		return p
	end

	local function ehEmote(t)
		return type(t) == "table" and (t.dir ~= nil or t.esq ~= nil or t.frames ~= nil or t.animado ~= nil)
	end

	local function acharEmotes(src)
		local raw = lerTabelaLua(src)
		local lista = {}
		if ehEmote(raw) then
			lista[1] = { nome = nil, dados = raw }
		else
			local nomes, soltos = {}, {}
			for k, v in pairs(raw) do
				if ehEmote(v) then
					if type(k) == "string" then nomes[#nomes + 1] = k else soltos[#soltos + 1] = v end
				end
			end
			table.sort(nomes)
			for _, k in ipairs(nomes) do lista[#lista + 1] = { nome = k, dados = raw[k] } end
			for _, v in ipairs(soltos) do lista[#lista + 1] = { nome = nil, dados = v } end
		end
		if #lista == 0 then error("não achei nenhuma animação nesse código", 0) end
		if #lista > 30 then error("emotes demais de uma vez (máximo 30)", 0) end
		return lista
	end

	local function limparNome(s)
		local n = (s or ""):gsub('[%c"\\]', ""):gsub("^%s+", ""):gsub("%s+$", "")
		return n
	end

	local function nomeLivre(base)
		base = limparNome(base)
		if base == "" then base = "Importada" end
		local nome, i = base, 1
		while defaultEmotes[nome] or EMOTE_POR_NOME[nome] do
			i = i + 1
			nome = base .. " (" .. i .. ")"
		end
		return nome
	end

	local IMP_W, IMP_H = 300, 364
	local ImpModal = frame({
		BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.4, Size = UDim2.fromScale(1, 1),
		Active = true, Visible = false, ZIndex = 40, Parent = MainGui,
	})
	local impCard = frame({
		BackgroundColor3 = T.bg, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(IMP_W, IMP_H), ZIndex = 41, Parent = ImpModal,
	}, { round(14), outline(T.stroke, 1, 0.1), padding(12) })
	local impScale = new("UIScale", { Parent = impCard })
	ajustarEscala(impScale, IMP_W + 24, IMP_H + 24)

	local impHead = frame({ BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 26), ZIndex = 41, Parent = impCard })
	makeDraggable(impCard, impHead)
	local impBadge = frame({ BackgroundColor3 = Color3.fromRGB(64, 48, 14), Size = UDim2.fromOffset(36, 20), Position = UDim2.fromOffset(0, 3), ZIndex = 42, Parent = impHead }, { round(7) })
	txt({ Text = "ANIM", Font = F.GothamBold, TextSize = 11, TextColor3 = T.warn, TextXAlignment = CENTER, Size = UDim2.fromScale(1, 1), ZIndex = 43, Parent = impBadge })
	txt({ Text = "Importar animação", Font = F.GothamBold, TextSize = 13, Position = UDim2.fromOffset(44, 0), Size = UDim2.new(1, -80, 1, 0), ZIndex = 42, Parent = impHead })
	local impX = btn({ Text = "", TextSize = 13, TextColor3 = T.sub, Size = UDim2.fromOffset(26, 26), Position = UDim2.new(1, -26, 0, 0), ZIndex = 42, Parent = impHead }, { round(13) })
	hoverFX(impX, T.surface2, T.danger)
	T.Icones.centro(impX, "_fechar", 14, 43)

	txt({
		Text = "Cole o código da animação (o texto do Exportar: [\"Nome\"] = { ... }). Ele vira um emote aqui no DEV pra você ver e editar. O texto colado não é executado.",
		TextSize = 10, TextColor3 = T.dim, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top,
		Position = UDim2.fromOffset(0, 30), Size = UDim2.new(1, 0, 0, 38), ZIndex = 42, Parent = impCard,
	})

	local impNome = new("TextBox", {
		BackgroundColor3 = T.surface3, BorderSizePixel = 0, Font = F.Code, TextSize = 11, TextColor3 = T.text,
		PlaceholderText = "nome (opcional)", PlaceholderColor3 = T.dim, Text = "", ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(0, 72), Size = UDim2.new(1, -84, 0, 28), ZIndex = 42, Parent = impCard,
	}, { round(7), padding(8, 0, 8, 0) })
	local impColar = btn({
		Text = "Colar", Font = F.GothamBold, TextSize = 11, Position = UDim2.new(1, -78, 0, 72), Size = UDim2.fromOffset(78, 28), ZIndex = 42, Parent = impCard,
	}, { round(7), outline(T.stroke, 1, 0.3), padding(20, 0, 4, 0) })
	T.Icones.criar("_colar", impColar, 16, { Position = UDim2.new(0, -17, 0.5, -8), ZIndex = 43 })
	hoverFX(impColar, T.surface2, T.surface3)

	local impCodigo = new("TextBox", {
		BackgroundColor3 = T.surface, BorderSizePixel = 0, Font = F.Code, TextSize = 10, TextColor3 = T.ok,
		PlaceholderText = "[\"MinhaAnimacao\"] = {\n\tanimado = true, duracao = 1, ...", PlaceholderColor3 = T.dim,
		Text = "", ClearTextOnFocus = false, MultiLine = true, TextWrapped = true, ClipsDescendants = true,
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
		Position = UDim2.fromOffset(0, 106), Size = UDim2.new(1, 0, 0, 164), ZIndex = 42, Parent = impCard,
	}, { round(8), padding(8), outline(T.stroke, 1, 0.4) })

	local impMsg = txt({
		Text = "", TextSize = 10, TextColor3 = T.danger, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top,
		Position = UDim2.fromOffset(0, 274), Size = UDim2.new(1, 0, 0, 28), ZIndex = 42, Parent = impCard,
	})
	local function msg(t, cor)
		impMsg.Text = t
		impMsg.TextColor3 = cor or T.danger
	end

	local impCancelar = btn({
		Text = "Cancelar", Font = F.GothamBold, TextSize = 12, Position = UDim2.new(0, 0, 0, 306), Size = UDim2.new(0.4, -4, 0, 34), ZIndex = 42, Parent = impCard,
	}, { round(10), outline(T.stroke, 1, 0.3) })
	local impOk = btn({
		Text = "Importar", Font = F.GothamBold, TextSize = 12, BackgroundColor3 = T.accent, TextColor3 = Color3.new(1, 1, 1),
		Position = UDim2.new(0.4, 4, 0, 306), Size = UDim2.new(0.6, -4, 0, 34), ZIndex = 42, Parent = impCard,
	}, { round(10) })
	hoverFX(impCancelar, T.surface2, T.surface3)
	hoverFX(impOk, T.accent, Color3.fromRGB(148, 134, 255))

	local function fecharImportar() ImpModal.Visible = false end
	impX.MouseButton1Click:Connect(fecharImportar)
	impCancelar.MouseButton1Click:Connect(fecharImportar)

	impCodigo:GetPropertyChangedSignal("Text"):Connect(function() msg("") end)

	if UserInputService.TouchEnabled then
		local function topo(sobe)
			impCard.AnchorPoint = sobe and Vector2.new(0.5, 0) or Vector2.new(0.5, 0.5)
			impCard.Position = sobe and UDim2.new(0.5, 0, 0, 8) or UDim2.fromScale(0.5, 0.5)
		end
		for _, caixa in ipairs({ impCodigo, impNome }) do
			caixa.Focused:Connect(function() topo(true) end)
			caixa.FocusLost:Connect(function() topo(false) end)
		end
	end

	impColar.MouseButton1Click:Connect(function()
		local ok, t = pcall(function() return getclipboard() end)
		if ok and type(t) == "string" and t:find("%S") then
			impCodigo.Text = t
			msg("Colado do clipboard.", T.ok)
		else
			msg("Não consegui ler o clipboard. Toque no campo e cole com Ctrl+V / segurar e colar.", T.warn)
		end
	end)

	local function fazerImportar()
		local ok, lista = pcall(acharEmotes, impCodigo.Text)
		if not ok then
			msg("Código inválido: " .. tostring(lista))
			return
		end
		local manual = limparNome(impNome.Text)
		local primeiro
		for _, e in ipairs(lista) do
			local base = e.nome
			if #lista == 1 and manual ~= "" then base = manual end
			local nome = nomeLivre(base or manual)
			local okE, dados = pcall(emoteDe, e.dados)
			if okE then
				defaultEmotes[nome] = dados
				adicionarLinhaDev(nome, "📥")
				primeiro = primeiro or nome
			else
				msg("Não consegui ler '" .. nome .. "': " .. tostring(dados))
			end
		end
		if not primeiro then return end
		impCodigo.Text = ""
		impNome.Text = ""
		ImpModal.Visible = false
		abrirDev(primeiro)
	end
	impOk.MouseButton1Click:Connect(fazerImportar)

	local importarBtn = btn({
		Text = "Importar animação (colar código)", Font = F.GothamBold, TextSize = 11, TextColor3 = T.ok,
		Position = UDim2.fromOffset(0, 76), Size = UDim2.new(1, 0, 0, 26), ZIndex = 31, Parent = DevSelector,
	}, { round(7), outline(T.stroke, 1, 0.3), padding(24, 0, 6, 0) })
	T.Icones.criar("_importar", importarBtn, 16, { Position = UDim2.new(0, -19, 0.5, -8), ZIndex = 32 })
	hoverFX(importarBtn, T.surface2, T.surface3)
	importarBtn.MouseButton1Click:Connect(function()
		msg("")
		ImpModal.Visible = true
	end)
end

function abrirDev(nome)
	if not carregarEmote(nome) then return end
	if animCarregar then animCarregar(nome) end
	devTitle.Text = nome
	prevNome.Text = nome
	DevPanel.Visible = true
	DevPreviewWin.Visible = configPreviewDev
	devPreview.setActive(configPreviewDev)
	ExportModal.Visible = false
	DevSelector.Visible = false
	toggleMenu(false)
	rebuildTab()
end

local function fecharDev()
	DevPanel.Visible = false
	DevPreviewWin.Visible = false
	devPreview.setActive(false)
	ExportModal.Visible = false
	freezeEmote = false
end

closeDevBtn.MouseButton1Click:Connect(fecharDev)
trocarBtn.MouseButton1Click:Connect(function() DevSelector.Visible = true end)

do
	local TL_W, TL_H = 380, 268
	local anim = {
		nome = "MinhaAnimacao",
		duracao = 2,
		loop = true,
		suave = true,
		keys = {},
		tempo = 0,
		tocando = false,
		sel = nil,
		dupla = { ativo = false, edit = "eu", dist = 3, lado = 0, altura = 0, giro = 180, toque = false, velPainel = false, zx = 0, zy = 0, zd = 0, zr = 0 },
	}

	local DUA = {}

	local function chavePose()
		return "pose"
	end

	local function chaveUsa()
		return "usa"
	end

	local function usaDe(k)
		return k[chaveUsa()] or k.usa
	end

	local TLWin = frame({
		Name = "AnimadorTL", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -12, 1, -12), Size = UDim2.fromOffset(TL_W, TL_H),
		BackgroundColor3 = T.bg, Visible = false, Parent = MainGui,
	}, { round(16), outline(T.stroke, 1, 0.1) })
	local tlScale = new("UIScale", { Parent = TLWin })
	ajustarEscala(tlScale, TL_W + 24, TL_H + 24)

	local tlHead = frame({ BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 34), Parent = TLWin })
	makeDraggable(TLWin, tlHead)
	local tlTitulo = txt({ Text = "ANIMADOR", Font = F.GothamBold, TextSize = 11, TextColor3 = T.warn, Position = UDim2.fromOffset(14, 10), Size = UDim2.fromOffset(76, 14), Parent = tlHead })
	local info = txt({ Text = "0 keys", TextSize = 10, TextColor3 = T.dim, TextXAlignment = CENTER, Position = UDim2.fromOffset(144, 125), Size = UDim2.fromOffset(40, 14), ZIndex = 3, Parent = TLWin })

	local function caixa(props)
		return new("TextBox", merge({
			BackgroundColor3 = T.surface3, BorderSizePixel = 0, Font = F.Code, TextSize = 11, TextColor3 = T.text,
			ClearTextOnFocus = false, Parent = TLWin,
		}, props), { round(6) })
	end

	local nomeBox = caixa({ Text = anim.nome, PlaceholderText = "nome", Position = UDim2.fromOffset(12, 40), Size = UDim2.fromOffset(150, 26) })
	local durBox = caixa({ Text = "2.0s", Position = UDim2.fromOffset(170, 40), Size = UDim2.fromOffset(56, 26) })
	local loopBtn = btn({ Text = "Loop", TextSize = 11, Position = UDim2.fromOffset(232, 40), Size = UDim2.fromOffset(68, 26), Parent = TLWin }, { round(6) })
	local suaveBtn = btn({ Text = "Suave", TextSize = 11, Position = UDim2.fromOffset(306, 40), Size = UDim2.fromOffset(62, 26), Parent = TLWin }, { round(6) })
	hoverFX(loopBtn, T.surface2, T.surface3)
	hoverFX(suaveBtn, T.surface2, T.surface3)

	frame({ BackgroundColor3 = T.surface, Position = UDim2.fromOffset(8, 72), Size = UDim2.new(1, -16, 0, 84), Parent = TLWin }, { round(10), outline(T.stroke, 1, 0.55) })
	local track = frame({ BackgroundColor3 = T.surface3, Position = UDim2.fromOffset(22, 92), Size = UDim2.new(1, -44, 0, 6), Parent = TLWin }, { round(3) })
	local cursor = frame({
		BackgroundColor3 = Color3.new(1, 1, 1), AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(4, 22),
		Position = UDim2.fromScale(0, 0.5), ZIndex = 3, Parent = track,
	}, { round(2) })
	local hit = btn({ BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 82), Size = UDim2.new(1, -24, 0, 26), ZIndex = 2, Parent = TLWin })
	local marcas = frame({ BackgroundTransparency = 1, Position = track.Position, Size = track.Size, ZIndex = 4, Parent = TLWin })

	txt({ Text = "Tempo", TextSize = 11, TextColor3 = T.sub, Position = UDim2.fromOffset(186, 123), Size = UDim2.fromOffset(40, 18), Parent = TLWin })
	local timeBox = caixa({ Text = "0.00", Position = UDim2.fromOffset(228, 118), Size = UDim2.fromOffset(62, 28) })
	local durLbl = txt({ Text = "/ 2.00s", TextSize = 11, TextColor3 = T.sub, Position = UDim2.fromOffset(296, 123), Size = UDim2.fromOffset(70, 18), Parent = TLWin })

	local prevBtn = btn({ Text = "", TextSize = 13, Position = UDim2.fromOffset(16, 118), Size = UDim2.fromOffset(36, 28), Parent = TLWin }, { round(8) })
	T.Icones.centro(prevBtn, "_prev", 16, 2)
	local playBtn = btn({ Text = "", TextSize = 14, TextColor3 = T.ok, Position = UDim2.fromOffset(56, 118), Size = UDim2.fromOffset(46, 28), Parent = TLWin }, { round(8) })
	T.Icones.centro(playBtn, "_play", 16, 2)
	local nextBtn = btn({ Text = "", TextSize = 12, Position = UDim2.fromOffset(106, 118), Size = UDim2.fromOffset(36, 28), Parent = TLWin }, { round(8) })
	T.Icones.centro(nextBtn, "_next", 16, 2)
	local addBtn = btn({ Text = "Key", Font = F.GothamBold, TextSize = 12, BackgroundColor3 = T.accent, TextColor3 = Color3.new(1, 1, 1), Position = UDim2.fromOffset(12, 164), Size = UDim2.fromOffset(80, 28), Parent = TLWin }, { round(8), padding(22, 0, 4, 0) })
	T.Icones.lado(addBtn, "_mais", 14, 2, 18)
	local delBtn = btn({ Text = "Apagar", TextSize = 11, TextColor3 = T.danger, Position = UDim2.fromOffset(306, 164), Size = UDim2.fromOffset(62, 28), Parent = TLWin }, { round(8) })
	local expBtn = btn({ Text = "Exportar", Font = F.GothamBold, TextSize = 11, TextColor3 = T.ok, Position = UDim2.new(1, -136, 0, 6), Size = UDim2.fromOffset(62, 22), Parent = TLWin }, { round(7) })
	for _, b in ipairs({ prevBtn, playBtn, nextBtn, delBtn, expBtn }) do hoverFX(b, T.surface2, T.surface3) end
	hoverFX(addBtn, T.accent, Color3.fromRGB(148, 134, 255))

	local usaChips = {}
	local usaPintar
	local sincronizarUsaAnim
	local PARTES = { { "direita", "Braço D" }, { "esquerda", "Braço E" }, { "cabeca", "Cabeça" }, { "torso", "Torso" }, { "pernas", "Pernas" } }

	local rigBtn = btn({
		Text = "Rig", Font = F.GothamBold, TextSize = 11, Position = UDim2.new(1, -216, 0, 6), Size = UDim2.fromOffset(74, 22), Parent = TLWin,
	}, { round(7), padding(20, 0, 4, 0) })
	T.Icones.lado(rigBtn, "_partes", 16, 2, 18)
	hoverFX(rigBtn, T.surface2, T.surface3)

	local rigCatcher = btn({ BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 29, Visible = false, Parent = TLWin })
	local RIG_Y = 32
	local rigMenu = frame({
		Name = "RigMenu", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -142, 0, RIG_Y), Size = UDim2.fromOffset(170, 166),
		BackgroundColor3 = T.surface, Active = true, Visible = false, ZIndex = 30, Parent = TLWin,
	}, { round(12), outline(T.stroke, 1, 0.1) })
	T.Icones.criar("_partes", rigMenu, 16, { Position = UDim2.fromOffset(10, 8), ZIndex = 31 })
	txt({ Text = "PARTES ANIMADAS", Font = F.GothamBold, TextSize = 9, TextColor3 = T.dim, Position = UDim2.fromOffset(32, 8), Size = UDim2.fromOffset(100, 16), ZIndex = 31, Parent = rigMenu })
	local rigCont = txt({ Text = "0/5", Font = F.GothamBold, TextSize = 10, TextColor3 = T.ok, TextXAlignment = RIGHT, Position = UDim2.new(1, -42, 0, 8), Size = UDim2.fromOffset(32, 16), ZIndex = 31, Parent = rigMenu })

	local VEL = { v = nil }
	local function rigFechar()
		rigMenu.Visible = false
		if VEL.menu then VEL.menu.Visible = false end
		if VEL.dupMenu then VEL.dupMenu.Visible = false end
		if VEL.impMenu then VEL.impMenu.Visible = false end
		rigCatcher.Visible = false
	end
	local function rigAbrir()
		rigCatcher.Visible = true
		rigMenu.Position = UDim2.new(1, -142, 0, RIG_Y - 6)
		rigMenu.Visible = true
		tw(rigMenu, 0.14, { Position = UDim2.new(1, -142, 0, RIG_Y) }, Enum.EasingStyle.Quint)
	end
	rigBtn.MouseButton1Click:Connect(function() if rigMenu.Visible then rigFechar() else rigAbrir() end end)
	rigCatcher.MouseButton1Click:Connect(rigFechar)
	TLWin:GetPropertyChangedSignal("Visible"):Connect(function() if not TLWin.Visible then rigFechar() end end)

	usaPintar = function()
		local n = 0
		for _, c in ipairs(usaChips) do
			local on = animConfig[c.chave] == true
			if on then n += 1 end
			if c.on ~= on then
				c.on = on
				c.b.BackgroundColor3 = on and T.accentSoft or T.surface2
				c.b.TextColor3 = on and T.ok or T.dim
				if on then T.Icones.direita(c.b, "_check", 12, 33, 8) else T.Icones.limpar(c.b) end
			end
		end
		local rotulo = "Rig " .. n .. "/" .. #PARTES
		if rigBtn.Text ~= rotulo then rigBtn.Text = rotulo end
		local cont = n .. "/" .. #PARTES
		if rigCont.Text ~= cont then rigCont.Text = cont end
	end
	do
		for i, pr in ipairs(PARTES) do
			local b = btn({
				Text = pr[2], Font = F.GothamBold, TextSize = 11, TextColor3 = T.dim, TextXAlignment = LEFT,
				Position = UDim2.fromOffset(8, 32 + (i - 1) * 26), Size = UDim2.new(1, -16, 0, 24), ZIndex = 31, Parent = rigMenu,
			}, { round(8), padding(12, 0, 0, 0) })
			table.insert(usaChips, { b = b, chave = pr[1] })
			b.MouseButton1Click:Connect(function()
				animConfig[pr[1]] = not animConfig[pr[1]]
				usaPintar()
				if sincronizarUsaAnim then sincronizarUsaAnim() end
				rebuildTab()
			end)
		end
		local acumUsa = 0
		RunService.RenderStepped:Connect(function(dt)
			acumUsa += dt
			if acumUsa < 0.2 or not TLWin.Visible then return end
			acumUsa = 0
			if sincronizarUsaAnim then sincronizarUsaAnim() end
			usaPintar()
		end)
		usaPintar()
	end


	local moveBtn = btn({ Text = "Mover", TextSize = 11, Position = UDim2.fromOffset(96, 164), Size = UDim2.fromOffset(70, 28), Parent = TLWin }, { round(8), padding(22, 0, 4, 0) })
	T.Icones.lado(moveBtn, "_trocar", 16, 2, 19)
	local copyBtn = btn({ Text = "Copiar", TextSize = 11, Position = UDim2.fromOffset(170, 164), Size = UDim2.fromOffset(66, 28), Parent = TLWin }, { round(8), padding(22, 0, 4, 0) })
	T.Icones.lado(copyBtn, "_copiar", 16, 2, 19)
	local pasteBtn = btn({ Text = "Colar", TextSize = 11, TextColor3 = T.dim, Position = UDim2.fromOffset(240, 164), Size = UDim2.fromOffset(62, 28), Parent = TLWin }, { round(8), padding(20, 0, 4, 0) })
	T.Icones.criar("_colar", pasteBtn, 16, { Position = UDim2.new(0, -19, 0.5, -8), ZIndex = 3 })
	for _, b in ipairs({ moveBtn, copyBtn, pasteBtn }) do hoverFX(b, T.surface2, T.surface3) end
	local clipPose = nil

	local function lerpTab(a, b, t)
		if type(a) == "number" then
			if type(b) == "number" then return a + (b - a) * t end
			return a
		end
		if type(a) ~= "table" then return a end
		if type(b) ~= "table" then return copiaProfunda(a) end
		local r = {}
		for k, v in pairs(a) do
			if b[k] ~= nil then r[k] = lerpTab(v, b[k], t) else r[k] = copiaProfunda(v) end
		end
		return r
	end

	local function suavizar(u, C)
		if (C or anim).suave then return u * u * (3 - 2 * u) end
		return u
	end

	local function ordenar()
		table.sort(anim.keys, function(a, b) return a.t < b.t end)
	end

	local function poseDaKey(k, ch)
		return k[ch] or k.pose
	end

	local function poseEm(tempo, ch, C)
		ch = ch or chavePose()
		C = C or anim
		local ks = C.keys
		local n = #ks
		if n == 0 then return nil end
		if n == 1 or tempo <= ks[1].t then return poseDaKey(ks[1], ch) end
		local ultimo = ks[n]
		if tempo >= ultimo.t then
			if C.loop and C.duracao > ultimo.t + 0.001 then
				local u = clamp((tempo - ultimo.t) / (C.duracao - ultimo.t), 0, 1)
				return lerpTab(poseDaKey(ultimo, ch), poseDaKey(ks[1], ch), suavizar(u, C))
			end
			return poseDaKey(ultimo, ch)
		end
		for i = 1, n - 1 do
			local a, b = ks[i], ks[i + 1]
			if tempo >= a.t and tempo <= b.t then
				local u = (tempo - a.t) / math.max(b.t - a.t, 0.0001)
				return lerpTab(poseDaKey(a, ch), poseDaKey(b, ch), suavizar(u, C))
			end
		end
		return poseDaKey(ultimo, ch)
	end

	local function aplicarPose(p)
		if not p then return end
		for _, lado in ipairs({ "direita", "esquerda" }) do
			for k, v in pairs(p[lado]) do customPose[lado][k] = copiaProfunda(v) end
		end
		for _, parte in ipairs({ "cabeca", "torso", "pernaDir", "pernaEsq" }) do
			customPose[parte] = copiaProfunda(p[parte])
		end
	end

	local function usaDosChips()
		return {
			bracoDir = animConfig.direita == true, bracoEsq = animConfig.esquerda == true,
			cabeca = animConfig.cabeca == true, torso = animConfig.torso == true, pernas = animConfig.pernas == true,
		}
	end

	local function aplicarUsaNosChips(u)
		if not u then return end
		animConfig.direita = u.bracoDir == true
		animConfig.esquerda = u.bracoEsq == true
		animConfig.cabeca = u.cabeca == true
		animConfig.torso = u.torso == true
		animConfig.pernas = u.pernas == true
		if usaPintar then usaPintar() end
	end

	local function usaIgual(a, b)
		if not a or not b then return false end
		return a.bracoDir == b.bracoDir and a.bracoEsq == b.bracoEsq and a.cabeca == b.cabeca
			and a.torso == b.torso and a.pernas == b.pernas
	end

	local function keyExata(t)
		for _, k in ipairs(anim.keys) do
			if math.abs(k.t - t) < 0.02 then return k end
		end
	end

	local function keyBase(tempo, C)
		local ks = (C or anim).keys
		local base = ks[1]
		for _, k in ipairs(ks) do
			if k.t <= tempo + 0.001 then base = k end
		end
		return base
	end

	local function completarKey() end

	local function sincronizarUsa()
		if anim.tocando then return end
		local k = keyExata(anim.tempo)
		if not k then return end
		local u = usaDosChips()
		local cu = chaveUsa()
		if not usaIgual(k[cu], u) then k[cu] = u end
	end

	sincronizarUsaAnim = sincronizarUsa

	do
		local velBtn = btn({
			Text = "Vel", Font = F.GothamBold, TextSize = 11, Position = UDim2.new(1, -288, 0, 6), Size = UDim2.fromOffset(66, 22), Parent = TLWin,
		}, { round(7), padding(20, 0, 4, 0) })
		T.Icones.lado(velBtn, "_vel", 16, 2, 18)
		hoverFX(velBtn, T.surface2, T.surface3)

		local velMenu = frame({
			Name = "VelMenu", Position = UDim2.new(1, -288, 0, RIG_Y), Size = UDim2.fromOffset(170, 166),
			BackgroundColor3 = T.surface, Active = true, Visible = false, ZIndex = 30, Parent = TLWin,
		}, { round(12), outline(T.stroke, 1, 0.1) })
		VEL.menu = velMenu
		T.Icones.criar("_vel", velMenu, 16, { Position = UDim2.fromOffset(10, 8), ZIndex = 31 })
		txt({ Text = "VELOCIDADE", Font = F.GothamBold, TextSize = 9, TextColor3 = T.dim, Position = UDim2.fromOffset(32, 8), Size = UDim2.fromOffset(70, 16), ZIndex = 31, Parent = velMenu })
		local velVal = txt({ Text = "normal", Font = F.GothamBold, TextSize = 10, TextColor3 = T.ok, TextXAlignment = RIGHT, Position = UDim2.new(1, -72, 0, 8), Size = UDim2.fromOffset(62, 16), ZIndex = 31, Parent = velMenu })
		local velBox = caixa({ Text = "", PlaceholderText = "número, ex: 24", Position = UDim2.fromOffset(10, 30), Size = UDim2.new(1, -20, 0, 26), ZIndex = 31, Parent = velMenu })

		local function fmtVel(v)
			if v == math.floor(v) then return string.format("%d", v) end
			return string.format("%.1f", v)
		end

		local PRESETS = {
			{ "Normal", nil }, { "Parado", 0 }, { "Lento", 8 }, { "Andar", 16 }, { "Correr", 32 }, { "Rápido", 60 },
		}
		local velChips = {}
		local function velPintar()
			for _, c in ipairs(velChips) do
				local on = (c.v == VEL.v)
				if c.on ~= on then
					c.on = on
					c.b.BackgroundColor3 = on and T.accentSoft or T.surface2
					c.b.TextColor3 = on and T.ok or T.dim
				end
			end
			local rotulo = VEL.v and ("Vel " .. fmtVel(VEL.v)) or "Vel"
			if velBtn.Text ~= rotulo then velBtn.Text = rotulo end
			local val = VEL.v and fmtVel(VEL.v) or "normal"
			if velVal.Text ~= val then velVal.Text = val end
			if not velBox:IsFocused() then
				local caixaTxt = VEL.v and fmtVel(VEL.v) or ""
				if velBox.Text ~= caixaTxt then velBox.Text = caixaTxt end
			end
		end

		local function gravarNaKey()
			if anim.tocando then return end
			local k = keyExata(anim.tempo)
			if k then
				k.vel = VEL.v
				if VEL.redesenhar then VEL.redesenhar() end
			end
		end

		for i, pr in ipairs(PRESETS) do
			local col, lin = (i - 1) % 2, math.floor((i - 1) / 2)
			local b = btn({
				Text = pr[1] .. (pr[2] and (" " .. pr[2]) or ""), Font = F.GothamBold, TextSize = 10, TextColor3 = T.dim,
				Position = UDim2.fromOffset(10 + col * 77, 62 + lin * 28), Size = UDim2.fromOffset(73, 24), ZIndex = 31, Parent = velMenu,
			}, { round(8) })
			table.insert(velChips, { b = b, v = pr[2] })
			b.MouseButton1Click:Connect(function()
				VEL.v = pr[2]
				gravarNaKey()
				velPintar()
			end)
		end
		txt({ Text = "vale desta key até a próxima", TextSize = 9, TextColor3 = T.dim, TextXAlignment = CENTER, Position = UDim2.fromOffset(0, 148), Size = UDim2.new(1, 0, 0, 14), ZIndex = 31, Parent = velMenu })

		velBox.FocusLost:Connect(function()
			local n = tonumber((velBox.Text:gsub("[^%d%.]", "")))
			if n then n = math.floor(clamp(n, 0, 500) * 10 + 0.5) / 10 end
			VEL.v = n
			gravarNaKey()
			velPintar()
		end)

		velBtn.MouseButton1Click:Connect(function()
			if velMenu.Visible then rigFechar() return end
			rigFechar()
			rigCatcher.Visible = true
			velMenu.Position = UDim2.new(1, -288, 0, RIG_Y - 6)
			velMenu.Visible = true
			tw(velMenu, 0.14, { Position = UDim2.new(1, -288, 0, RIG_Y) }, Enum.EasingStyle.Quint)
		end)

		VEL.aplicar = function(v)
			VEL.v = v
			velPintar()
		end
		velPintar()
	end

	local irPara

	local function atualizarPlay()
		T.Icones.centro(playBtn, anim.tocando and "_pause" or "_play", 16, 2)
	end

	local function desenhar()
		for _, c in ipairs(marcas:GetChildren()) do c:Destroy() end
		for _, k in ipairs(anim.keys) do
			local m = btn({
				BackgroundColor3 = (k == anim.sel) and T.warn or T.accent, AnchorPoint = Vector2.new(0.5, 0.5), Rotation = 45,
				Position = UDim2.new(clamp(k.t / anim.duracao, 0, 1), 0, 0.5, 0), Size = UDim2.fromOffset(13, 13), ZIndex = 5, Parent = marcas,
			}, { round(2) })
			if k.vel ~= nil then
				txt({
					Text = (k.vel == math.floor(k.vel)) and string.format("%d", k.vel) or string.format("%.1f", k.vel),
					Font = F.GothamBold, TextSize = 9, TextColor3 = (k == anim.sel) and T.warn or T.ok, TextXAlignment = CENTER,
					AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(clamp(k.t / anim.duracao, 0, 1), 0, 0.5, 10),
					Size = UDim2.fromOffset(30, 11), ZIndex = 5, Parent = marcas,
				})
			end
			do
				local oc = ItensEmote.visOcultos(k.itensVis)
				if oc ~= "" then
					txt({
						Text = "oculta " .. oc, Font = F.GothamBold, TextSize = 9, TextColor3 = T.danger, TextXAlignment = CENTER,
						AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(clamp(k.t / anim.duracao, 0, 1), 0, 0.5, -9),
						Size = UDim2.fromOffset(50, 11), ZIndex = 5, Parent = marcas,
					})
				end
			end
			m.MouseButton1Click:Connect(function()
				anim.tocando = false
				atualizarPlay()
				anim.sel = k
				desenhar()
				irPara(k.t, true)
			end)
		end
		info.Text = #anim.keys .. (#anim.keys == 1 and " key" or " keys")
		durLbl.Text = string.format("/ %.2fs", anim.duracao)
		durBox.Text = string.format("%.1fs", anim.duracao)
		if DUA.pintarInfo then DUA.pintarInfo() end
	end

	VEL.redesenhar = desenhar

	ItensEmote.aoMudarVis = function()
		if anim.tocando then return end
		local k = keyExata(anim.tempo)
		if k then
			k.itensVis = ItensEmote.visNorm(customPose.itensVis)
			desenhar()
		end
	end
	ItensEmote.aoReindexarKeys = function(ajustar)
		for _, k in ipairs(anim.keys) do k.itensVis = ajustar(k.itensVis) end
		desenhar()
	end

	function irPara(tempo, reconstruir)
		sincronizarUsa()
		anim.tempo = clamp(tempo, 0, anim.duracao)
		aplicarPose(poseEm(anim.tempo))
		local ke = keyExata(anim.tempo)
		if ke then
			aplicarUsaNosChips(usaDe(ke))
			VEL.aplicar(ke.vel)
		elseif anim.tocando then
			local kb = keyBase(anim.tempo)
			if kb then aplicarUsaNosChips(usaDe(kb)) VEL.aplicar(kb.vel) end
		end
		do
			local kv = ke or keyBase(anim.tempo)
			customPose.itensVis = kv and ItensEmote.visNorm(kv.itensVis) or nil
		end
		cursor.Position = UDim2.fromScale(clamp(anim.tempo / anim.duracao, 0, 1), 0.5)
		timeBox.Text = string.format("%.2f", anim.tempo)
		DUA.atualizarPrevia()
		if reconstruir then rebuildTab() end
	end

	nomeBox.FocusLost:Connect(function()
		local n = nomeBox.Text:gsub('["\\%c]', ""):gsub("^%s+", ""):gsub("%s+$", "")
		if n == "" then n = "MinhaAnimacao" end
		anim.nome = n
		nomeBox.Text = n
	end)

	durBox.FocusLost:Connect(function()
		local v = tonumber((durBox.Text:gsub("[^%d%.]", "")))
		if v then
			anim.duracao = clamp(v, 0.2, 60)
			for _, k in ipairs(anim.keys) do k.t = math.min(k.t, anim.duracao) end
		end
		desenhar()
		irPara(anim.tempo, false)
	end)

	timeBox.FocusLost:Connect(function()
		local v = tonumber(timeBox.Text)
		anim.tocando = false
		atualizarPlay()
		irPara(v or anim.tempo, true)
	end)

	local function atualizarToggles()
		loopBtn.Text = "Loop"
		T.Icones.direita(loopBtn, anim.loop and "_check" or "_fechar_r", 12, 2, 8)
		loopBtn.TextColor3 = anim.loop and T.ok or T.dim
		suaveBtn.Text = anim.suave and "Suave" or "Linear"
		suaveBtn.TextColor3 = anim.suave and T.ok or T.sub
	end
	atualizarToggles()
	loopBtn.MouseButton1Click:Connect(function() anim.loop = not anim.loop; atualizarToggles() end)
	suaveBtn.MouseButton1Click:Connect(function() anim.suave = not anim.suave; atualizarToggles() end)

	hit.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			anim.tocando = false
			atualizarPlay()
			local function porX(x)
				local r = clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
				irPara(r * anim.duracao, false)
			end
			activeSlider = porX
			porX(input.Position.X)
		end
	end)
	hit.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			rebuildTab()
		end
	end)

	playBtn.MouseButton1Click:Connect(function()
		if #anim.keys == 0 then return end
		anim.tocando = not anim.tocando
		if anim.tocando and anim.tempo >= anim.duracao - 0.001 then anim.tempo = 0 end
		if not anim.tocando then rebuildTab() end
		atualizarPlay()
	end)

	local function saltar(dir)
		local alvo
		local ks = anim.keys
		if dir < 0 then
			for i = #ks, 1, -1 do
				if ks[i].t < anim.tempo - 0.005 then
					alvo = ks[i]
					break
				end
			end
		else
			for i = 1, #ks do
				if ks[i].t > anim.tempo + 0.005 then
					alvo = ks[i]
					break
				end
			end
		end
		if alvo then
			anim.tocando = false
			atualizarPlay()
			anim.sel = alvo
			desenhar()
			irPara(alvo.t, true)
		end
	end
	prevBtn.MouseButton1Click:Connect(function() saltar(-1) end)
	nextBtn.MouseButton1Click:Connect(function() saltar(1) end)

	addBtn.MouseButton1Click:Connect(function()
		anim.tocando = false
		atualizarPlay()
		local t = math.floor(anim.tempo * 100 + 0.5) / 100
		local existente
		for _, k in ipairs(anim.keys) do
			if math.abs(k.t - t) < 0.02 then existente = k end
		end
		if existente then
			existente[chavePose()] = copiaProfunda(customPose)
			existente[chaveUsa()] = usaDosChips()
			existente.vel = VEL.v
			existente.itensVis = ItensEmote.visNorm(customPose.itensVis)
			completarKey(existente, t)
			anim.sel = existente
		else
			local k = { t = t, vel = VEL.v, itensVis = ItensEmote.visNorm(customPose.itensVis) }
			k[chavePose()] = copiaProfunda(customPose)
			k[chaveUsa()] = usaDosChips()
			completarKey(k, t)
			table.insert(anim.keys, k)
			ordenar()
			anim.sel = k
		end
		desenhar()
	end)

	delBtn.MouseButton1Click:Connect(function()
		local alvo = anim.sel
		if not alvo then
			for _, k in ipairs(anim.keys) do
				if math.abs(k.t - anim.tempo) < 0.02 then alvo = k end
			end
		end
		if not alvo then return end
		for i, k in ipairs(anim.keys) do
			if k == alvo then table.remove(anim.keys, i) break end
		end
		anim.sel = nil
		desenhar()
	end)

	local function keyNoTempo(t, ignorar)
		for _, k in ipairs(anim.keys) do
			if k ~= ignorar and math.abs(k.t - t) < 0.02 then return k end
		end
	end

	moveBtn.MouseButton1Click:Connect(function()
		anim.tocando = false
		atualizarPlay()
		local alvo = anim.sel
		if not alvo or not table.find(anim.keys, alvo) then return end
		local t = math.floor(anim.tempo * 100 + 0.5) / 100
		local outro = keyNoTempo(t, alvo)
		if outro then
			local i = table.find(anim.keys, outro)
			if i then table.remove(anim.keys, i) end
		end
		alvo.t = t
		ordenar()
		desenhar()
		irPara(t, true)
	end)

	copyBtn.MouseButton1Click:Connect(function()
		local fonte = anim.sel
		if not fonte or not table.find(anim.keys, fonte) then fonte = keyNoTempo(anim.tempo) end
		clipPose = copiaProfunda(fonte and (fonte[chavePose()] or fonte.pose) or customPose)
		pasteBtn.TextColor3 = T.ok
		copyBtn.Text = "Copiado"
		T.Icones.lado(copyBtn, "_check", 16, 2, 19)
		task.delay(0.8, function()
			copyBtn.Text = "Copiar"
			T.Icones.lado(copyBtn, "_copiar", 16, 2, 19)
		end)
	end)

	pasteBtn.MouseButton1Click:Connect(function()
		if not clipPose then return end
		anim.tocando = false
		atualizarPlay()
		local t = math.floor(anim.tempo * 100 + 0.5) / 100
		local k = keyNoTempo(t)
		if k then
			k[chavePose()] = copiaProfunda(clipPose)
			k[chaveUsa()] = usaDosChips()
			k.vel = VEL.v
			k.itensVis = ItensEmote.visNorm(customPose.itensVis)
			completarKey(k, t)
		else
			k = { t = t, vel = VEL.v, itensVis = ItensEmote.visNorm(customPose.itensVis) }
			k[chavePose()] = copiaProfunda(clipPose)
			k[chaveUsa()] = usaDosChips()
			completarKey(k, t)
			table.insert(anim.keys, k)
			ordenar()
		end
		anim.sel = k
		desenhar()
		irPara(t, true)
	end)

	local duplaBtn = btn({ Text = "Dupla", Font = F.GothamBold, TextSize = 11, Position = UDim2.fromOffset(12, 198), Size = UDim2.fromOffset(84, 28), Parent = TLWin }, { round(8) })
	local editBtn = btn({ Text = "Editando: Eu", Font = F.GothamBold, TextSize = 11, Position = UDim2.fromOffset(100, 198), Size = UDim2.fromOffset(156, 28), Parent = TLWin }, { round(8) })
	local posBtn = btn({ Text = "Posição", Font = F.GothamBold, TextSize = 11, Position = UDim2.fromOffset(260, 198), Size = UDim2.fromOffset(108, 28), Parent = TLWin }, { round(8) })
	DUA.importBtn = btn({ Text = "Importar", Font = F.GothamBold, TextSize = 11, Position = UDim2.fromOffset(12, 232), Size = UDim2.fromOffset(84, 28), Parent = TLWin }, { round(8) })
	DUA.infoPar = txt({ Text = "", TextSize = 10, TextColor3 = T.dim, TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(104, 238), Size = UDim2.fromOffset(264, 16), Parent = TLWin })
	for _, b in ipairs({ duplaBtn, editBtn, posBtn, DUA.importBtn }) do hoverFX(b, T.surface2, T.surface3) end

	DUA.CAMPOS = { "nome", "duracao", "loop", "suave", "keys", "tempo", "sel", "loco", "locoProps", "locoSuave", "origem", "base" }

	function DUA.nova()
		return { ativo = false, edit = "eu", dist = 3, lado = 0, altura = 0, giro = 180, toque = false, velPainel = false, zx = 0, zy = 0, zd = 0, zr = 0, outro = nil }
	end

	function DUA.snap()
		local c = {}
		for _, f in ipairs(DUA.CAMPOS) do c[f] = anim[f] end
		return c
	end

	function DUA.aplicar(c)
		for _, f in ipairs(DUA.CAMPOS) do anim[f] = c[f] end
	end

	function DUA.ctxEu()
		local d = anim.dupla
		if d.edit == "par" and d.outro then return d.outro end
		return anim
	end

	function DUA.ctxPar()
		local d = anim.dupla
		if d.edit == "par" then return anim end
		return d.outro
	end

	function DUA.nomeParceiro()
		local pc = DUA.ctxPar()
		local o = pc and pc.origem
		local eu = DUA.ctxEu().nome
		if o and o ~= eu and defaultEmotes[o] and not defaultEmotes[o].parceiroDe then return o end
		return eu .. " (P2)"
	end

	function DUA.pintarInfo()
		local d = anim.dupla
		local pc = DUA.ctxPar()
		if d.ativo and pc then
			local src = pc.origem and (" de " .. pc.origem) or ""
			DUA.infoPar.Text = string.format("Boneco%s: %d keys, %.1fs", src, #pc.keys, pc.duracao)
		elseif d.ativo then
			DUA.infoPar.Text = "Boneco vazio: use Importar ou grave keys"
		else
			DUA.infoPar.Text = "Ative a Dupla pra animar o boneco"
		end
	end

	function DUA.pintar()
		local d = anim.dupla
		local par = d.ativo and d.edit == "par"
		duplaBtn.TextColor3 = d.ativo and T.ok or T.dim
		if d.ativo then T.Icones.direita(duplaBtn, "_check", 12, 2, 8) else T.Icones.limpar(duplaBtn) end
		editBtn.Text = (d.edit == "par") and "Editando: Boneco" or "Editando: Eu"
		editBtn.TextColor3 = d.ativo and ((d.edit == "par") and T.warn or T.ok) or T.dim
		posBtn.TextColor3 = d.ativo and T.text or T.dim
		DUA.importBtn.TextColor3 = d.ativo and T.text or T.dim
		tlTitulo.Text = par and "BONECO" or "ANIMADOR"
		tlTitulo.TextColor3 = par and T.ok or T.warn
		nomeBox.TextEditable = not par
		DUA.pintarInfo()
	end

	function DUA.resetar()
		anim.dupla = DUA.nova()
		if KAME.DUPLA then KAME.DUPLA.previa = nil end
		DUA.pintar()
	end

	function DUA.espelhar(p)
		local function invRot(t)
			return { x = t.x, y = 0 - t.y, z = 0 - t.z, px = 0 - (t.px or 0), py = t.py or 0, pz = t.pz or 0 }
		end
		local function lado(h)
			local o = { braco = invRot(h.braco), palma = { x = h.palma.x, y = 0 - h.palma.y, z = 0 - h.palma.z }, dedos = {}, afastamento = h.afastamento or 0 }
			for i = 1, 5 do o.dedos[i] = copiaDedo(h.dedos[i]) end
			return o
		end
		return {
			direita = lado(p.esquerda), esquerda = lado(p.direita),
			cabeca = invRot(p.cabeca), torso = invRot(p.torso),
			pernaDir = invRot(p.pernaEsq), pernaEsq = invRot(p.pernaDir),
		}
	end

	function DUA.frameParaPose(f)
		local function lado(braco, palma, dedos, afast)
			local h = { braco = copiaPerna(braco), palma = copia3(palma), dedos = {}, afastamento = afast or 0 }
			for i = 1, 5 do h.dedos[i] = copiaDedo(dedos and dedos[i]) end
			return h
		end
		return {
			direita = lado(f.dir, f.palmaDir, f.dedosDir, f.afastDir),
			esquerda = lado(f.esq, f.palmaEsq, f.dedosEsq, f.afastEsq),
			cabeca = copiaPerna(f.cabeca),
			torso = copiaPerna(f.torso),
			pernaDir = copiaPerna(f.pernaDir),
			pernaEsq = copiaPerna(f.pernaEsq),
		}
	end

	function DUA.ctxDeEmote(d, nome, origem)
		local estatico = not (d.frames and #d.frames > 0)
		local fontes = estatico and { d } or d.frames
		local usaEstatico = {
			bracoDir = true, bracoEsq = true,
			cabeca = naoZero(copiaPerna(d.cabeca)), torso = naoZero(copiaPerna(d.torso)),
			pernas = naoZero(copiaPerna(d.pernaDir)) or naoZero(copiaPerna(d.pernaEsq)),
		}
		local keys = {}
		for _, f in ipairs(fontes) do
			keys[#keys + 1] = {
				t = estatico and 0 or (f.t or 0),
				pose = DUA.frameParaPose(f),
				usa = USA.norm(f.usa) or USA.norm(estatico and (d.usa or usaEstatico) or d.usa) or USA.norm({}),
			}
		end
		table.sort(keys, function(a, b) return a.t < b.t end)
		local ctx = {
			nome = nome, duracao = estatico and 2 or (d.duracao or 1), loop = estatico or d.loop == true, suave = d.suave == true,
			keys = keys, tempo = 0, sel = keys[1], origem = origem,
		}
		if origem then
			local refs = {}
			for i, k in ipairs(keys) do refs[i] = { k = k, t = k.t, pose = k.pose, usa = k.usa } end
			ctx.base = { duracao = ctx.duracao, loop = ctx.loop, suave = ctx.suave, refs = refs }
		end
		return ctx
	end

	function DUA.intacto(c)
		local b = c and c.base
		if not (b and c.origem) then return false end
		if c.duracao ~= b.duracao or c.loop ~= b.loop or c.suave ~= b.suave or #c.keys ~= #b.refs then return false end
		for i, r in ipairs(b.refs) do
			local k = c.keys[i]
			if not k or k ~= r.k or k.t ~= r.t or k.pose ~= r.pose or k.usa ~= r.usa then return false end
		end
		return true
	end

	DUA.PRESET = {
		Gatinho = { dist = 2.5, lado = 0, altura = 0, giro = 0 },
		Treino = { dist = -2.5, lado = 0, altura = 0, giro = 0 },
	}

	function DUA.copiaDoEu(espelhado)
		sincronizarUsa()
		local eu = DUA.ctxEu()
		local keys = {}
		for i, k in ipairs(eu.keys) do
			local u = USA.norm(k.usa) or USA.norm(usaDosChips())
			local pose = copiaProfunda(k.pose)
			if espelhado then
				pose = DUA.espelhar(pose)
				u = { bracoDir = u.bracoEsq, bracoEsq = u.bracoDir, cabeca = u.cabeca, torso = u.torso, pernas = u.pernas }
			end
			keys[i] = { t = k.t, pose = pose, usa = u }
		end
		return {
			nome = eu.nome .. " (P2)", duracao = eu.duracao, loop = eu.loop, suave = eu.suave,
			keys = keys, tempo = 0, sel = keys[1], origem = nil,
		}
	end

	function DUA.carregarDupla(d)
		local dd = DUA.nova()
		anim.dupla = dd
		local cfg = d.dupla
		local pn = type(cfg) == "table" and cfg.parceiro or nil
		local toqueCfg = type(cfg) == "table" and cfg.toque == true
		local velFallback = false
		if not pn then
			-- emote sem "dupla" própria (ex.: Gatinho): procura quem aponta pra ele (ex.: Treino)
			for nome, ed in pairs(defaultEmotes) do
				if type(ed) == "table" and type(ed.dupla) == "table" and ed.dupla.parceiro == anim.nome and nome ~= anim.nome then
					pn = nome
					toqueCfg = ed.dupla.toque == true
					velFallback = ed.dupla.velPainel == true
					cfg = DUA.PRESET[nome] or { dist = -(ed.dupla.dist or 3), lado = 0, altura = 0, giro = ed.dupla.giro or 0 }
					break
				end
			end
		end
		local pd = pn and defaultEmotes[pn] or nil
		if pd and pd.frames and #pd.frames > 0 then
			dd.ativo = true
			dd.dist, dd.lado, dd.altura, dd.giro = cfg.dist or 3, cfg.lado or 0, cfg.altura or 0, cfg.giro or 180
			dd.toque = toqueCfg
			dd.velPainel = (type(d.dupla) == "table" and d.dupla.velPainel == true) or velFallback
			local zn = type(d.dupla) == "table" and d.dupla.zona or nil
			if type(zn) == "table" then dd.zx, dd.zy, dd.zd, dd.zr = zn.x or 0, zn.y or 0, zn.z or 0, zn.raio or 0 end
			dd.outro = DUA.ctxDeEmote(pd, anim.nome .. " (P2)", pn)
		end
		if KAME.DUPLA then KAME.DUPLA.previa = nil end
		DUA.pintar()
	end

	function DUA.tempoNoOutro(oc)
		local t = anim.tempo
		if oc.duracao > 0.001 then
			if oc.loop then t = t % oc.duracao else t = math.min(t, oc.duracao) end
		end
		return t
	end

	function DUA.atualizarPrevia()
		local DU = KAME.DUPLA
		if not DU then return end
		local d = anim.dupla
		if not (d.ativo and TLWin.Visible) then
			DU.previa = nil
			return
		end
		local par = d.edit == "par"
		local oc = d.outro
		-- o clone mostra o contexto que está no BONECO: em "Editando: Boneco" é o que o painel edita (ao vivo), senão o outro
		local cc = par and anim or oc
		local fr
		if cc and #cc.keys > 0 then
			local t = DUA.tempoNoOutro(cc)
			local p = poseEm(t, "pose", cc)
			local kb = keyBase(t, cc)
			if p then
				fr = DU.poseParaFrame(p, kb and kb.usa or nil)
			end
		end
		if not fr then
			fr = DU.poseParaFrame(DUA.frameParaPose({}), { bracoDir = false, bracoEsq = false, cabeca = false, torso = false, pernas = false })
		end
		local real = (not par) and DUA.intacto(cc) and cc.origem or nil
		if real == "Gatinho" or real == "Treino" then real = nil end
		local nomeBoneco = cc and (cc.origem or (par and cc.nome) or nil) or nil
		if type(nomeBoneco) == "string" then nomeBoneco = (nomeBoneco:gsub(" %(P2%)$", "")) end
		local baixo = nomeBoneco and EMOTES_BAIXOS[nomeBoneco] or nil
		DU.previa = {
			emote = real,
			frame = (not real) and fr or nil,
			frameVivo = par and function() return DU.poseParaFrame(customPose, usaDosChips()) end or nil,
			cfg = { dist = d.dist, lado = d.lado, altura = d.altura, giro = d.giro },
			baixo = baixo,
			inverso = false,
			valida = function() return TLWin.Visible and anim.dupla.ativo == true end,
		}
	end

	function DUA.trocarEdicao(novo)
		local d = anim.dupla
		if not d.ativo or d.edit == novo or not d.outro then return end
		anim.tocando = false
		atualizarPlay()
		sincronizarUsa()
		local atual = DUA.snap()
		local alvo = d.outro
		if novo == "par" then alvo.nome = DUA.nomeParceiro() end
		alvo.tempo = atual.tempo
		d.outro = atual
		DUA.aplicar(alvo)
		d.edit = novo
		atualizarToggles()
		nomeBox.Text = anim.nome
		desenhar()
		DUA.pintar()
		irPara(anim.tempo, true)
		local kk = keyExata(anim.tempo) or keyBase(anim.tempo)
		if kk then aplicarUsaNosChips(usaDe(kk)) end
	end

	function DUA.voltarParaEu()
		if anim.dupla.edit == "par" then DUA.trocarEdicao("eu") end
	end

	function DUA.definirBoneco(ctx)
		local d = anim.dupla
		if not d.ativo then return end
		anim.tocando = false
		atualizarPlay()
		if d.edit == "par" then
			ctx.nome = DUA.nomeParceiro()
			ctx.tempo = anim.tempo
			DUA.aplicar(ctx)
			atualizarToggles()
			nomeBox.Text = anim.nome
			desenhar()
			DUA.pintar()
			irPara(anim.tempo, true)
		else
			ctx.nome = anim.nome .. " (P2)"
			d.outro = ctx
			DUA.pintar()
			irPara(anim.tempo, false)
		end
	end

	duplaBtn.MouseButton1Click:Connect(function()
		anim.tocando = false
		atualizarPlay()
		sincronizarUsa()
		local d = anim.dupla
		if d.ativo then
			if d.edit == "par" then DUA.trocarEdicao("eu") end
			d.ativo = false
			local DU = KAME.DUPLA
			if DU then
				DU.previa = nil
				if DU.removerAgora then DU.removerAgora() end
			end
		else
			if anim.loco then return end
			d.ativo = true
			d.edit = "eu"
			if not d.outro then d.outro = DUA.copiaDoEu(false) end
		end
		local kk = keyExata(anim.tempo) or keyBase(anim.tempo)
		if kk then aplicarUsaNosChips(usaDe(kk)) end
		DUA.pintar()
		irPara(anim.tempo, true)
	end)

	editBtn.MouseButton1Click:Connect(function()
		DUA.trocarEdicao((anim.dupla.edit == "eu") and "par" or "eu")
	end)

	do
		local menu = frame({
			Name = "DuplaMenu", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -12, 0, 194), Size = UDim2.fromOffset(204, 242),
			BackgroundColor3 = T.surface, Active = true, Visible = false, ZIndex = 30, Parent = TLWin,
		}, { round(12), outline(T.stroke, 1, 0.1) })
		VEL.dupMenu = menu
		txt({ Text = "POSIÇÃO DO BONECO", Font = F.GothamBold, TextSize = 9, TextColor3 = T.dim, Position = UDim2.fromOffset(12, 10), Size = UDim2.fromOffset(180, 14), ZIndex = 31, Parent = menu })

		local CAMPOS = {
			{ "dist", "Distância", -30, 30 },
			{ "lado", "Lado", -30, 30 },
			{ "altura", "Altura", -10, 10 },
			{ "giro", "Giro (°)", -360, 360 },
		}
		local caixas = {}
		for i, c in ipairs(CAMPOS) do
			local y = 28 + (i - 1) * 27
			txt({ Text = c[2], TextSize = 11, TextColor3 = T.sub, Position = UDim2.fromOffset(12, y + 3), Size = UDim2.fromOffset(90, 18), ZIndex = 31, Parent = menu })
			local box = caixa({ Text = "", Position = UDim2.fromOffset(108, y), Size = UDim2.fromOffset(84, 24), ZIndex = 31, Parent = menu })
			caixas[c[1]] = box
			box.FocusLost:Connect(function()
				local v = tonumber(box.Text)
				if v then anim.dupla[c[1]] = math.floor(clamp(v, c[3], c[4]) * 100 + 0.5) / 100 end
				box.Text = fmt(anim.dupla[c[1]])
				DUA.atualizarPrevia()
			end)
		end

		local toqueBtn = btn({ Text = "", Font = F.GothamBold, TextSize = 10, Position = UDim2.fromOffset(12, 137), Size = UDim2.fromOffset(180, 22), ZIndex = 31, Parent = menu }, { round(8) })
		hoverFX(toqueBtn, T.surface2, T.surface3)
		local zonaMenos = btn({ Text = "-", Font = F.GothamBold, TextSize = 13, Position = UDim2.fromOffset(12, 163), Size = UDim2.fromOffset(30, 22), ZIndex = 31, Parent = menu }, { round(8) })
		local zonaMais = btn({ Text = "+", Font = F.GothamBold, TextSize = 13, Position = UDim2.fromOffset(162, 163), Size = UDim2.fromOffset(30, 22), ZIndex = 31, Parent = menu }, { round(8) })
		local zonaTxt = txt({ Text = "", Font = F.GothamMedium, TextSize = 10, TextColor3 = T.dim, TextXAlignment = CENTER, Position = UDim2.fromOffset(46, 163), Size = UDim2.fromOffset(112, 22), ZIndex = 31, Parent = menu })
		hoverFX(zonaMenos, T.surface2, T.surface3)
		hoverFX(zonaMais, T.surface2, T.surface3)
		local velPBtn = btn({ Text = "", Font = F.GothamBold, TextSize = 10, Position = UDim2.fromOffset(12, 215), Size = UDim2.fromOffset(180, 22), ZIndex = 31, Parent = menu }, { round(8) })
		hoverFX(velPBtn, T.surface2, T.surface3)
		local function pintarToque()
			local d = anim.dupla
			local on = d.toque == true
			velPBtn.Text = (d.velPainel == true) and "Painel de velocidade: LIGADO" or "Painel de velocidade: desligado"
			velPBtn.TextColor3 = (d.velPainel == true) and T.ok or T.dim
			toqueBtn.Text = on and "Touch TP: LIGADO" or "Touch TP: desligado"
			toqueBtn.TextColor3 = on and T.ok or T.dim
			zonaTxt.Text = ((d.zr or 0) > 0) and ("Zona clicável: raio " .. fmt(d.zr)) or "Zona clicável: corpo todo"
			zonaTxt.TextColor3 = on and T.sub or T.dim
			zonaMenos.TextColor3 = on and T.text or T.dim
			zonaMais.TextColor3 = on and T.text or T.dim
		end
		toqueBtn.MouseButton1Click:Connect(function()
			if not anim.dupla.ativo then return end
			anim.dupla.toque = not (anim.dupla.toque == true)
			pintarToque()
		end)
		velPBtn.MouseButton1Click:Connect(function()
			if not anim.dupla.ativo then return end
			anim.dupla.velPainel = not (anim.dupla.velPainel == true)
			pintarToque()
		end)
		zonaMais.MouseButton1Click:Connect(function()
			local d = anim.dupla
			if not (d.ativo and d.toque) then return end
			d.zr = ((d.zr or 0) <= 0) and 1.5 or math.min(6, d.zr + 0.25)
			pintarToque()
		end)
		zonaMenos.MouseButton1Click:Connect(function()
			local d = anim.dupla
			if not (d.ativo and d.toque) then return end
			local n = (d.zr or 0) - 0.25
			d.zr = (n < 0.5) and 0 or n
			pintarToque()
		end)

		function DUA.sincCaixas()
			for chave, box in pairs(caixas) do
				if not box:IsFocused() then box.Text = fmt(anim.dupla[chave]) end
			end
			pintarToque()
		end

		local espBtn = btn({ Text = "Copiar espelhado do outro", Font = F.GothamBold, TextSize = 10, Position = UDim2.fromOffset(12, 189), Size = UDim2.fromOffset(180, 22), ZIndex = 31, Parent = menu }, { round(8) })
		hoverFX(espBtn, T.surface2, T.surface3)
		espBtn.MouseButton1Click:Connect(function()
			local d = anim.dupla
			if not d.ativo then return end
			anim.tocando = false
			atualizarPlay()
			local oc = d.outro
			if not (oc and #oc.keys > 0) then return end
			local outra = poseEm(DUA.tempoNoOutro(oc), "pose", oc)
			if not outra then return end
			aplicarPose(DUA.espelhar(outra))
			rebuildTab()
			espBtn.Text = "Aplicado: toque em Key"
			task.delay(1.2, function() espBtn.Text = "Copiar espelhado do outro" end)
		end)

		posBtn.MouseButton1Click:Connect(function()
			if menu.Visible then rigFechar() return end
			rigFechar()
			if not anim.dupla.ativo then return end
			DUA.sincCaixas()
			rigCatcher.Visible = true
			menu.Visible = true
		end)
	end

	do
		local IW, IH = 204, 186
		local menu = frame({
			Name = "ImportMenu", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 12, 0, 194), Size = UDim2.fromOffset(IW, IH),
			BackgroundColor3 = T.surface, Active = true, Visible = false, ZIndex = 30, Parent = TLWin,
		}, { round(12), outline(T.stroke, 1, 0.1) })
		VEL.impMenu = menu
		txt({ Text = "IMPORTAR NO BONECO", Font = F.GothamBold, TextSize = 9, TextColor3 = T.dim, Position = UDim2.fromOffset(12, 9), Size = UDim2.fromOffset(180, 14), ZIndex = 31, Parent = menu })
		local busca = caixa({ Text = "", PlaceholderText = "buscar emote", TextXAlignment = LEFT, Position = UDim2.fromOffset(10, 28), Size = UDim2.fromOffset(IW - 20, 24), ZIndex = 31, Parent = menu })
		local rolagem = new("ScrollingFrame", {
			BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(10, 58), Size = UDim2.fromOffset(IW - 20, IH - 66),
			CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3,
			ScrollBarImageColor3 = T.stroke, ScrollingDirection = Enum.ScrollingDirection.Y, ZIndex = 31, Parent = menu,
		}, { lista(3) })

		local function linha(texto, ordem, cor, acao)
			local b = btn({
				Text = texto, Font = F.GothamMedium, TextSize = 11, TextColor3 = cor or T.text, TextXAlignment = LEFT,
				TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = ordem, Size = UDim2.new(1, -4, 0, 24), ZIndex = 32, Parent = rolagem,
			}, { round(7), padding(8, 0, 4, 0) })
			hoverFX(b, T.surface2, T.surface3)
			b.MouseButton1Click:Connect(function()
				rigFechar()
				acao()
			end)
		end

		local function reconstruir()
			for _, c in ipairs(rolagem:GetChildren()) do
				if c:IsA("GuiButton") then c:Destroy() end
			end
			local filtro = string.lower(busca.Text or "")
			local ordem = 0
			if filtro == "" then
				ordem += 1
				linha("Copiar do Eu (igual)", ordem, T.ok, function() DUA.definirBoneco(DUA.copiaDoEu(false)) end)
				ordem += 1
				linha("Copiar do Eu (espelhado)", ordem, T.ok, function() DUA.definirBoneco(DUA.copiaDoEu(true)) end)
			end
			local nomes = {}
			for nome, ed in pairs(defaultEmotes) do
				if type(ed) == "table" and (ed.dir or ed.frames) and not ed.loco then nomes[#nomes + 1] = nome end
			end
			table.sort(nomes)
			for _, nome in ipairs(nomes) do
				if filtro == "" or string.find(string.lower(nome), filtro, 1, true) then
					ordem += 1
					linha(nome, ordem, T.text, function()
						sincronizarUsa()
						local pre = DUA.PRESET[nome]
						if pre then
							for chave, v in pairs(pre) do anim.dupla[chave] = v end
						end
						DUA.definirBoneco(DUA.ctxDeEmote(defaultEmotes[nome], "", nome))
					end)
				end
			end
		end
		busca:GetPropertyChangedSignal("Text"):Connect(reconstruir)

		DUA.importBtn.MouseButton1Click:Connect(function()
			if menu.Visible then rigFechar() return end
			rigFechar()
			if not anim.dupla.ativo then return end
			busca.Text = ""
			reconstruir()
			rigCatcher.Visible = true
			menu.Visible = true
		end)
	end

	KAME.editorAnimAberto = function() return TLWin.Visible == true end

	-- setas 3D (KAME.SETAS): lê/escreve a posição do boneco e a zona de toque direto no estado do animador
	KAME.gizmoDupla = {
		visivel = function() return TLWin.Visible == true and anim.dupla.ativo == true end,
		dados = function() return anim.dupla end,
		mudou = function()
			if DUA.sincCaixas then DUA.sincCaixas() end
			DUA.atualizarPrevia()
		end,
	}

	-- editando o BONECO: meu corpo mostra a pose do "Eu", então a altura (Gatinho abaixado) segue o emote do Eu
	KAME.nomeCorpoEditor = function()
		if not TLWin.Visible then return nil end
		local d = anim.dupla
		if not (d and d.ativo and d.edit == "par") then return nil end
		local n = d.outro and d.outro.origem
		if type(n) == "string" and defaultEmotes[n] then return n end
		return nil
	end

	-- pose (e quais partes) do "Eu" que o meu corpo mostra enquanto o painel edita o BONECO
	KAME.poseCorpoEditor = function()
		if not TLWin.Visible then return nil end
		local d = anim.dupla
		if not (d and d.ativo and d.edit == "par" and d.outro) then return nil end
		local oc = d.outro
		local cfgOff = { direita = false, esquerda = false, cabeca = false, torso = false, pernas = false }
		if #oc.keys == 0 then return DUA.frameParaPose({}), cfgOff end
		local t = DUA.tempoNoOutro(oc)
		local p = poseEm(t, "pose", oc)
		if not p then return DUA.frameParaPose({}), cfgOff end
		local kb = keyBase(t, oc)
		local u = USA.norm(kb and kb.usa) or USA.norm({})
		return p, { direita = u.bracoDir, esquerda = u.bracoEsq, cabeca = u.cabeca, torso = u.torso, pernas = u.pernas }
	end

	TLWin:GetPropertyChangedSignal("Visible"):Connect(function() DUA.atualizarPrevia() end)

	DUA.pintar()

	function anim.locoLua()
		if #anim.keys == 0 then return "-- adicione pelo menos 1 keyframe (Key)" end
		local P0 = anim.locoProps or {}

		local function v3(t) t = t or {} return string.format("{ x = %s, y = %s, z = %s }", fmt(t.x or 0), fmt(t.y or 0), fmt(t.z or 0)) end
		local function br(t) t = t or {} return string.format("{ x = %s, y = %s, z = %s, px = %s, py = %s, pz = %s }", fmt(t.x or 0), fmt(t.y or 0), fmt(t.z or 0), fmt(t.px or 0), fmt(t.py or 0), fmt(t.pz or 0)) end
		local function dedos(h)
			local o = {}
			for i = 1, 5 do
				local d = h.dedos[i]
				if dedoTemExtra(d) then
					o[i] = string.format("{%s,%s,%s,%s,%s,%s,%s,%s}", fmt(d[1]), fmt(d[2]), fmt(d[3] or 0), fmt(d[4] or 0), fmt(d[5] or 0), fmt(d[6] or 0), fmt(d[7] or 0), fmt(d[8] or 0))
				else
					o[i] = string.format("{%s,%s}", fmt(d[1]), fmt(d[2]))
				end
			end
			return "{ " .. table.concat(o, ", ") .. " }"
		end

		local cr = P0.cr
		if cr == nil or anim.suave ~= (anim.locoSuave == true) then cr = anim.suave end

		local cab = {
			"loop = " .. tostring(anim.loop == true),
			"cr = " .. tostring(cr == true),
			"duracao = " .. fmt(anim.duracao),
		}
		if P0.modo then cab[#cab + 1] = string.format('modo = "%s"', P0.modo) end
		for _, k in ipairs({ "passo", "ref", "rmin", "rmax" }) do
			if type(P0[k]) == "number" then cab[#cab + 1] = k .. " = " .. fmt(P0[k]) end
		end
		if P0.grupo then cab[#cab + 1] = string.format('grupo = "%s"', P0.grupo) end
		if type(P0.fade) == "number" then cab[#cab + 1] = "fade = " .. fmt(P0.fade) end

		local l = {}
		l[#l + 1] = "\t\t" .. anim.loco .. " = {"
		l[#l + 1] = "\t\t\t" .. table.concat(cab, ", ") .. ","
		if type(P0.giro) == "table" then
			local ks = {}
			for idx in pairs(P0.giro) do ks[#ks + 1] = idx end
			table.sort(ks)
			local g = {}
			for _, idx in ipairs(ks) do g[#g + 1] = string.format("[%d] = %s", idx, fmt(P0.giro[idx])) end
			l[#l + 1] = "\t\t\tgiro = { " .. table.concat(g, ", ") .. " },"
		end
		sincronizarUsa()
		l[#l + 1] = "\t\t\t" .. USA.texto(USA.uniao(anim.keys, usaDosChips())) .. ","
		local itensTxt = ItensEmote.texto(customPose.itens, "\t\t\t")
		if itensTxt then l[#l + 1] = itensTxt .. "," end
		l[#l + 1] = "\t\t\tframes = {"
		for _, k in ipairs(anim.keys) do
			local P = k.pose
			local D, E = P.direita, P.esquerda
			l[#l + 1] = string.format("\t\t\t\t{ t = %s,", fmt(k.t))
			l[#l + 1] = "\t\t\t\t\t" .. USA.texto(k.usa or usaDosChips()) .. ","
			if k.vel ~= nil then l[#l + 1] = "\t\t\t\t\tvel = " .. fmt(k.vel) .. "," end
			do
				local vt = ItensEmote.visTexto(k.itensVis, #customPose.itens)
				if vt then l[#l + 1] = "\t\t\t\t\t" .. vt .. "," end
			end
			l[#l + 1] = string.format("\t\t\t\t\tdir = %s, palmaDir = %s,", br(D.braco), v3(D.palma))
			l[#l + 1] = string.format("\t\t\t\t\tdedosDir = %s, afastDir = %s,", dedos(D), fmt(D.afastamento))
			l[#l + 1] = string.format("\t\t\t\t\tesq = %s, palmaEsq = %s,", br(E.braco), v3(E.palma))
			l[#l + 1] = string.format("\t\t\t\t\tdedosEsq = %s, afastEsq = %s,", dedos(E), fmt(E.afastamento))
			l[#l + 1] = string.format("\t\t\t\t\tcabeca = %s, torso = %s,", br(P.cabeca), br(P.torso))
			l[#l + 1] = string.format("\t\t\t\t\tpernaDir = %s, pernaEsq = %s },", br(P.pernaDir), br(P.pernaEsq))
		end
		l[#l + 1] = "\t\t\t},"
		l[#l + 1] = "\t\t},"
		return table.concat(l, "\n")
	end

	local function gerarAnimLuaUm(parceiro)
		local C = parceiro and DUA.ctxPar() or DUA.ctxEu()
		if not C or #C.keys == 0 then return "-- adicione pelo menos 1 keyframe (Key)" end
		if not parceiro and C.loco then return anim.locoLua() end

		local function v3(t) return string.format("{ x = %s, y = %s, z = %s }", fmt(t.x), fmt(t.y), fmt(t.z)) end
		local function br(t) return string.format("{ x = %s, y = %s, z = %s, px = %s, py = %s, pz = %s }", fmt(t.x), fmt(t.y), fmt(t.z), fmt(t.px or 0), fmt(t.py or 0), fmt(t.pz or 0)) end
		local function dedos(h)
			local o = {}
			for i = 1, 5 do
				local d = h.dedos[i]
				if dedoTemExtra(d) then
					o[i] = string.format("{%s,%s,%s,%s,%s,%s,%s,%s}", fmt(d[1]), fmt(d[2]), fmt(d[3] or 0), fmt(d[4] or 0), fmt(d[5] or 0), fmt(d[6] or 0), fmt(d[7] or 0), fmt(d[8] or 0))
				else
					o[i] = string.format("{%s,%s}", fmt(d[1]), fmt(d[2]))
				end
			end
			return "{ " .. table.concat(o, ", ") .. " }"
		end

		sincronizarUsa()
		local pc = DUA.ctxPar()
		local linhas = {}
		if parceiro then
			local origemP = pc and pc.origem
			linhas[#linhas + 1] = string.format('-- BONECO = emote "%s" (editado no boneco)', origemP or "sem origem")
		else
			linhas[#linhas + 1] = string.format('-- EU = emote "%s"', C.nome)
		end
		linhas[#linhas + 1] = string.format('["%s"] = {', parceiro and DUA.nomeParceiro() or C.nome)
		linhas[#linhas + 1] = string.format("\tanimado = true, duracao = %s, loop = %s, suave = %s,", fmt(C.duracao), tostring(C.loop == true), tostring(C.suave == true))
		if parceiro then
			if string.find(DUA.nomeParceiro(), " (P2)", 1, true) then
				linhas[#linhas + 1] = string.format('\tparceiroDe = "%s",', DUA.ctxEu().nome)
			end
		elseif anim.dupla.ativo and pc and #pc.keys > 0 then
			local dd = anim.dupla
			linhas[#linhas + 1] = string.format('\tdupla = { parceiro = "%s", dist = %s, lado = %s, altura = %s, giro = %s%s%s },', DUA.nomeParceiro(), fmt(dd.dist), fmt(dd.lado), fmt(dd.altura), fmt(dd.giro), (dd.toque and (", toque = true" .. (((dd.zr or 0) > 0) and string.format(", zona = { x = %s, y = %s, z = %s, raio = %s }", fmt(dd.zx or 0), fmt(dd.zy or 0), fmt(dd.zd or 0), fmt(dd.zr)) or "")) or ""), (dd.velPainel and ", velPainel = true" or ""))
		end
		linhas[#linhas + 1] = "\t" .. USA.texto(USA.uniao(C.keys, usaDosChips())) .. ","
		if not parceiro then
			local itensTxt = ItensEmote.texto(customPose.itens, "\t")
			if itensTxt then linhas[#linhas + 1] = itensTxt .. "," end
		end
		linhas[#linhas + 1] = "\tframes = {"
		for _, k in ipairs(C.keys) do
			local P = k.pose
			local D, E = P.direita, P.esquerda
			linhas[#linhas + 1] = string.format("\t\t{ t = %s,", fmt(k.t))
			linhas[#linhas + 1] = "\t\t\t" .. USA.texto(k.usa or usaDosChips()) .. ","
			if k.vel ~= nil and not parceiro then linhas[#linhas + 1] = "\t\t\tvel = " .. fmt(k.vel) .. "," end
			if not parceiro then
				local vt = ItensEmote.visTexto(k.itensVis, #customPose.itens)
				if vt then linhas[#linhas + 1] = "\t\t\t" .. vt .. "," end
			end
			linhas[#linhas + 1] = string.format("\t\t\tdir = %s, palmaDir = %s,", br(D.braco), v3(D.palma))
			linhas[#linhas + 1] = string.format("\t\t\tdedosDir = %s, afastDir = %s,", dedos(D), fmt(D.afastamento))
			linhas[#linhas + 1] = string.format("\t\t\tesq = %s, palmaEsq = %s,", br(E.braco), v3(E.palma))
			linhas[#linhas + 1] = string.format("\t\t\tdedosEsq = %s, afastEsq = %s,", dedos(E), fmt(E.afastamento))
			linhas[#linhas + 1] = string.format("\t\t\tcabeca = %s, torso = %s,", br(P.cabeca), br(P.torso))
			linhas[#linhas + 1] = string.format("\t\t\tpernaDir = %s, pernaEsq = %s },", br(P.pernaDir), br(P.pernaEsq))
		end
		linhas[#linhas + 1] = "\t},"
		linhas[#linhas + 1] = "},"
		return table.concat(linhas, "\n")
	end

	local function gerarAnimLua()
		local principal = gerarAnimLuaUm(false)
		local pc = DUA.ctxPar()
		local eu = DUA.ctxEu()
		if anim.dupla.ativo and not eu.loco and #eu.keys > 0 and pc and #pc.keys > 0 then
			local cab = string.format('-- DUPLA: EU = "%s" | BONECO = "%s"  (atualizar os DOIS emotes)', eu.nome, pc.origem or "sem origem")
			return cab .. "\n" .. principal .. "\n" .. gerarAnimLuaUm(true)
		end
		return principal
	end

	expBtn.MouseButton1Click:Connect(function()
		anim.tocando = false
		atualizarPlay()
		local out = gerarAnimLua()
		print("========== COPIE A ANIMAÇÃO ABAIXO ==========")
		print(out)
		print("=============================================")
		local ok = pcall(function() setclipboard(out) end)
		if ok then
			expBtn.Text = "Copiado!"
			task.delay(1.5, function() expBtn.Text = "Exportar" end)
		else
			exportBox.Text = out
			ExportModal.Visible = true
		end
	end)

	RunService.RenderStepped:Connect(function(dt)
		if not anim.tocando then return end
		if not TLWin.Visible or #anim.keys == 0 then
			anim.tocando = false
			atualizarPlay()
			return
		end
		local t = anim.tempo + dt
		if t >= anim.duracao then
			if anim.loop then
				t = t % anim.duracao
			else
				t = anim.duracao
				anim.tocando = false
				atualizarPlay()
			end
		end
		irPara(t, false)
	end)

	do
		local eraTocando, ultimoT = false, 0
		RunService.RenderStepped:Connect(function()
			local G = KAME.GOJO
			local nome = anim.nome
			KAME.previa = { nome = nome, tempo = anim.tempo, ativo = TLWin.Visible }
			local toc = G ~= nil and (nome == "Vazio Roxo" or nome == "Lapse Azul") and anim.tocando == true
			local voltou = anim.tempo < ultimoT - 0.05
			if toc then
				if not eraTocando then
					G.previa(nome)
				elseif voltou then
					if G.ocupado() then G.soltar(nome) else G.previa(nome) end
				end
			elseif eraTocando and G then
				if anim.tempo >= anim.duracao - 0.001 then G.soltar(nome) else G.parar() end
			end
			eraTocando = toc
			ultimoT = anim.tempo
		end)
	end

	function animNovo(nome)
		anim.tocando = false
		atualizarPlay()
		DUA.voltarParaEu()
		anim.loco, anim.locoProps, anim.locoSuave = nil, nil, nil
		anim.nome = nome
		nomeBox.Text = nome
		anim.keys = {}
		DUA.resetar()
		anim.sel = nil
		anim.tempo = 0
		cursor.Position = UDim2.fromScale(0, 0.5)
		timeBox.Text = "0.00"
		desenhar()
	end

	function animCarregar(nome)
		local d = defaultEmotes[nome]
		if not (d and d.animado and d.frames and #d.frames > 0) then
			animNovo(nome)
			return
		end

		anim.tocando = false
		atualizarPlay()
		DUA.voltarParaEu()
		anim.nome = nome
		nomeBox.Text = nome
		anim.duracao = d.duracao or 1
		anim.loco, anim.locoProps, anim.locoSuave = d.loco, d.locoProps, d.suave == true
		anim.loop = d.loop == true
		anim.suave = d.suave == true
		atualizarToggles()

		local function lado(braco, palma, dedos, afast)
			local h = { braco = copiaProfunda(braco), palma = copiaProfunda(palma), dedos = {}, afastamento = afast or 0 }
			for i = 1, 5 do h.dedos[i] = copiaDedo(dedos and dedos[i]) end
			return h
		end

		anim.keys = {}
		for _, f in ipairs(d.frames) do
			table.insert(anim.keys, {
				t = f.t,
				pose = {
					direita = lado(f.dir, f.palmaDir, f.dedosDir, f.afastDir),
					esquerda = lado(f.esq, f.palmaEsq, f.dedosEsq, f.afastEsq),
					cabeca = copiaProfunda(f.cabeca),
					torso = copiaProfunda(f.torso),
					pernaDir = copiaProfunda(f.pernaDir),
					pernaEsq = copiaProfunda(f.pernaEsq),
				},
				usa = USA.norm(f.usa) or USA.norm(d.usa) or USA.norm({}),
				vel = (type(f.vel) == "number") and f.vel or nil,
				itensVis = ItensEmote.visNorm(f.itensVis),
			})
		end
		ordenar()

		DUA.carregarDupla(d)

		local u = d.usa or {}
		animConfig.direita = u.bracoDir ~= false
		animConfig.esquerda = u.bracoEsq ~= false
		animConfig.cabeca = u.cabeca == true
		animConfig.torso = u.torso == true
		animConfig.pernas = u.pernas == true
		anim.tempo = 0
		aplicarUsaNosChips(anim.keys[1].usa)
		VEL.aplicar(anim.keys[1].vel)
		if usaPintar then usaPintar() end

		anim.sel = anim.keys[1]
		desenhar()
		irPara(0, false)

		if nome == "Lapse Azul" or nome == "Vazio Roxo" then
			if #anim.keys <= 1 then
				anim.loop = true
				atualizarToggles()
			end
			task.spawn(function()
				for _ = 1, 30 do
					if TLWin.Visible then break end
					task.wait()
				end
				if anim.nome == nome and TLWin.Visible and #anim.keys > 0 then
					anim.tocando = true
					atualizarPlay()
				end
			end)
		end
	end

	TLWin.Visible = DevPanel.Visible
	DevPanel:GetPropertyChangedSignal("Visible"):Connect(function()
		TLWin.Visible = DevPanel.Visible
		if not DevPanel.Visible then
			anim.tocando = false
			atualizarPlay()
		end
	end)

	janelaControles({
		win = TLWin, head = tlHead, scale = tlScale, w = TL_W, h = TL_H, headH = 34,
		posMin = UDim2.new(1, -66, 0, 4), posX = UDim2.new(1, -34, 0, 4), size = 26,
		ativo = function() return DevPanel.Visible end, pai = DevPanel,
		onHide = function() anim.tocando = false; atualizarPlay() end,
	})

	desenhar()
end

local emotesDev = {
	"Tchau", "Paz", "Sim", "Maçaneta", "Bow", "Dedo", "Citação", "Sentido", "Convidando",
	"Cala a Boca", "Victoryy", "Braços Cruzados", "Deitado de Frente", "Sentar", "Ajoelhar",
	"Dormir", "Dormir2", "Relaxar",
	"Pirulito", "Gatinho", "Treino", "Kamehameha",
	"Lapse Azul", "Vazio Roxo",
}
local ordemLinhaDev = 0
function adicionarLinhaDev(nome, icone)
	ordemLinhaDev = ordemLinhaDev + 1
	local row = btn({ BackgroundColor3 = T.surface, Size = UDim2.new(1, 0, 0, 30), LayoutOrder = ordemLinhaDev, ZIndex = 30, Parent = selList }, { round(8) })
	T.Icones.criar((not T.Icones.tem(nome) and icone == "📥") and "_importar" or nome, row, 24, { Position = UDim2.fromOffset(5, 3), ZIndex = 31 })
	txt({ Text = nome, Font = F.GothamMedium, TextSize = 12, Position = UDim2.fromOffset(36, 0), Size = UDim2.new(1, -44, 1, 0), ZIndex = 31, Parent = row })
	hoverFX(row, T.surface, T.surface3)
	row.MouseButton1Click:Connect(function() abrirDev(nome) end)
end
local jaNaListaDev = {}
for _, nome in ipairs(emotesDev) do
	jaNaListaDev[nome] = true
	adicionarLinhaDev(nome, EMOTE_POR_NOME[nome].icone)
end
do
	local extras = {}
	for nome, d in pairs(defaultEmotes) do
		if not jaNaListaDev[nome] and type(d) == "table" and (d.dir or d.frames) and not d.loco and not d.parceiroDe then extras[#extras + 1] = nome end
	end
	table.sort(extras)
	for _, nome in ipairs(extras) do
		jaNaListaDev[nome] = true
		adicionarLinhaDev(nome, EMOTE_POR_NOME[nome] and EMOTE_POR_NOME[nome].icone or "✨")
	end
end

do
	local LOCO = KAME.LOCO
	if LOCO and LOCO.anims then
		local PREFIXO = "Jogador: "
		local LISTA = {
			{ "idle", "Idle", "parado" },
			{ "walk", "Walk", "andando" },
			{ "run", "Run", "correndo" },
			{ "jump", "Jump", "pulo" },
			{ "fall", "Fall", "caindo" },
			{ "climb", "Climb", "escalando" },
			{ "swim", "Swim", "nadando" },
			{ "swimIdle", "SwimIdle", "boiando na água" },
		}

		local function b6(t)
			t = t or {}
			return { x = t.x or 0, y = t.y or 0, z = t.z or 0, px = t.px or 0, py = t.py or 0, pz = t.pz or 0 }
		end
		local function v3() return { x = 0, y = 0, z = 0 } end
		local function mao() return { {10,10}, {10,10}, {10,10}, {10,10}, {10,10} } end

		local function registrar(id)
			local A = LOCO.anims[id]
			if not A then return nil end
			local chave = PREFIXO .. id
			local usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true }
			local frames = {}
			for _, f in ipairs(A.frames) do
				frames[#frames + 1] = {
					t = f.t,
					dir = b6(f.dir), palmaDir = v3(), dedosDir = mao(), afastDir = 0,
					esq = b6(f.esq), palmaEsq = v3(), dedosEsq = mao(), afastEsq = 0,
					cabeca = b6(f.cabeca), torso = b6(f.torso),
					pernaDir = b6(f.pernaDir), pernaEsq = b6(f.pernaEsq),
					usa = USA.norm(usa),
				}
			end
			local props = {}
			for _, k in ipairs({ "modo", "passo", "ref", "rmin", "rmax", "grupo", "fade", "cr" }) do props[k] = A[k] end
			if A.giro then props.giro = copiaProfunda(A.giro) end

			local d = {
				animado = true, loco = id, locoProps = props,
				duracao = A.duracao, loop = A.loop == true, suave = A.cr == true,
				usa = USA.norm(usa), frames = frames, itens = ItensEmote.copiar(nil),
			}
			local f1 = frames[1]
			d.dir, d.esq = f1.dir, f1.esq
			d.palmaDir, d.palmaEsq = f1.palmaDir, f1.palmaEsq
			d.dedosDir, d.dedosEsq = f1.dedosDir, f1.dedosEsq
			d.afastDir, d.afastEsq = f1.afastDir, f1.afastEsq
			d.cabeca, d.torso = f1.cabeca, f1.torso
			d.pernaDir, d.pernaEsq = f1.pernaDir, f1.pernaEsq
			defaultEmotes[chave] = d
			return chave
		end

		local painel = frame({
			Name = "LocoSelector", AnchorPoint = Vector2.new(0, 0), Position = UDim2.new(1, 20, 0, -10),
			Size = UDim2.new(0, LOCO_PAINEL_W, 1, 20), BackgroundColor3 = T.bg, ZIndex = 30, Parent = DevSelector,
		}, { round(14), outline(T.stroke, 1, 0.1), padding(10) })

		local cabLoco = frame({ BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 30), ZIndex = 31, Parent = painel })
		local bdLoco = frame({ BackgroundColor3 = Color3.fromRGB(14, 56, 40), Size = UDim2.fromOffset(40, 20), Position = UDim2.fromOffset(0, 5), ZIndex = 31, Parent = cabLoco }, { round(7) })
		txt({ Text = "LOCO", Font = F.GothamBold, TextSize = 11, TextColor3 = T.ok, TextXAlignment = CENTER, Size = UDim2.fromScale(1, 1), ZIndex = 32, Parent = bdLoco })
		txt({
			Text = "Animações do jogador", Font = F.GothamBold, TextSize = 11, TextTruncate = Enum.TextTruncate.AtEnd,
			Position = UDim2.fromOffset(48, 0), Size = UDim2.new(1, -48, 1, 0), ZIndex = 31, Parent = cabLoco,
		})
		txt({
			Text = "Edite no animador e toque em Exportar pra me mandar. Liga/desliga na engrenagem do menu de emotes.",
			TextSize = 10, TextColor3 = T.dim, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top,
			Position = UDim2.fromOffset(0, 36), Size = UDim2.new(1, 0, 0, 40), ZIndex = 31, Parent = painel,
		})

		local listaLoco = new("ScrollingFrame", {
			BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(0, 82), Size = UDim2.new(1, 0, 1, -82),
			CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3,
			ScrollBarImageColor3 = T.stroke, ScrollingDirection = Enum.ScrollingDirection.Y, ZIndex = 31, Parent = painel,
		}, { lista(4), padding(0, 0, 6, 2) })

		local function linhaLoco(id, nome, desc, ordem)
			local A = LOCO.anims[id]
			if not A then return end
			local dur = math.floor(A.duracao * 100 + 0.5) / 100
			local row = btn({ BackgroundColor3 = T.surface, Size = UDim2.new(1, 0, 0, 40), LayoutOrder = ordem, ZIndex = 31, Parent = listaLoco }, { round(8) })
			frame({ BackgroundColor3 = T.ok, Size = UDim2.fromOffset(3, 18), Position = UDim2.fromOffset(8, 11), ZIndex = 32, Parent = row }, { round(2) })
			txt({ Text = nome, Font = F.GothamMedium, TextSize = 12, Position = UDim2.fromOffset(20, 4), Size = UDim2.new(1, -28, 0, 16), ZIndex = 32, Parent = row })
			txt({
				Text = string.format("%s • %d keys • %ss", desc, #A.frames, tostring(dur)),
				TextSize = 10, TextColor3 = T.dim, TextTruncate = Enum.TextTruncate.AtEnd,
				Position = UDim2.fromOffset(20, 21), Size = UDim2.new(1, -28, 0, 14), ZIndex = 32, Parent = row,
			})
			hoverFX(row, T.surface, T.surface3)
			row.MouseButton1Click:Connect(function()
				local chave = registrar(id)
				if chave then abrirDev(chave) end
			end)
		end

		local jaLoco = {}
		local ordemLoco = 0
		for _, it in ipairs(LISTA) do
			jaLoco[it[1]] = true
			ordemLoco = ordemLoco + 1
			linhaLoco(it[1], it[2], it[3], ordemLoco)
		end
		local outras = {}
		for id in pairs(LOCO.anims) do
			if not jaLoco[id] then outras[#outras + 1] = id end
		end
		table.sort(outras)
		for _, id in ipairs(outras) do
			ordemLoco = ordemLoco + 1
			linhaLoco(id, id, "movimento", ordemLoco)
		end
	end
end

abrirPainelDev = function()
	DevSelector.Visible = true
	toggleMenu(false)
end
aoMudarPreviewDev = function(on)
	if DevPanel.Visible then
		DevPreviewWin.Visible = on
		devPreview.setActive(on)
	end
end
end
montarDevPanel()

local function limparAgachamentoBow(character)
	local humanoid = character:FindFirstChild("Humanoid")
	if humanoid then
		local originalHeight = character:GetAttribute("OriginalHipHeight")
		if originalHeight then humanoid.HipHeight = originalHeight end -- sem fallback 2: R6 original é 0, 2 deixava o boneco flutuando
		humanoid.AutoRotate = true
		humanoid.PlatformStand = false
	end

	local rootPart = character:FindFirstChild("HumanoidRootPart")
	if rootPart then
		local bodyVelocity = rootPart:FindFirstChild("BowVelocityLock")
		local bodyGyro = rootPart:FindFirstChild("BowGyroLock")
		if bodyVelocity then bodyVelocity:Destroy() end
		if bodyGyro then bodyGyro:Destroy() end
	end
end

local function aplicarCorpoBow(character, humanoid, rootPart, comTravas, emote)
	if not character:GetAttribute("OriginalHipHeight") then
		character:SetAttribute("OriginalHipHeight", humanoid.HipHeight)
	end

	local altura = emote and EMOTES_BAIXOS[emote]
	if altura then
		humanoid.HipHeight = altura
		humanoid.AutoRotate = false
		humanoid.PlatformStand = false
	else
		humanoid.HipHeight = 0.5
		humanoid.AutoRotate = false
		humanoid.PlatformStand = true
	end

	if comTravas and rootPart then
		local bodyVelocity = rootPart:FindFirstChild("BowVelocityLock")
		local bodyGyro = rootPart:FindFirstChild("BowGyroLock")
		if not bodyVelocity then
			bodyVelocity = Instance.new("BodyVelocity")
			bodyVelocity.Name = "BowVelocityLock"
			bodyVelocity.MaxForce = Vector3.new(1, 0, 1) * 10000
			bodyVelocity.Velocity = Vector3.new(0, 0, 0)
			bodyVelocity.Parent = rootPart
		end
		if not bodyGyro then
			bodyGyro = Instance.new("BodyGyro")
			bodyGyro.Name = "BowGyroLock"
			bodyGyro.MaxTorque = Vector3.new(4000, 4000, 4000)
			bodyGyro.D = 1000
			bodyGyro.P = 10000
			bodyGyro.CFrame = rootPart.CFrame
			bodyGyro.Parent = rootPart
		end
	end
end

function KAME.criar(ctx)
	local character, rootPart = ctx.character, ctx.rootPart
	local rightArm, leftArm = ctx.rightArm, ctx.leftArm
	local folder, partesMao, ehLocal = ctx.folder, ctx.partesMao, ctx.ehLocal == true
	local kameSnds = {}

	local function kameSomParar(imediato)
		local agora = os.clock()
		for i = #kameSnds, 1, -1 do
			local e = kameSnds[i]
			if imediato or not (e.inst and e.inst.Parent) then
				pcall(function() e.inst:Stop() e.inst:Destroy() end)
				table.remove(kameSnds, i)
			elseif not e.morrendo then
				e.morrendo = true
				e.mInicio = agora
				e.mVol = e.inst.Volume
			end
		end
	end

	local function kameSomTocar(id, fimClock)
		kameSomParar()
		if not (rootPart and rootPart.Parent) then return end
		local s = Instance.new("Sound")
		s.Name = "SomKamehameha"
		s.SoundId = id
		s.Volume = 0
		s.RollOffMode = Enum.RollOffMode.InverseTapered
		s.MaxDistance = 120
		s.Parent = rootPart
		s:Play()
		game:GetService("Debris"):AddItem(s, 10)
		table.insert(kameSnds, { inst = s, inicio = os.clock(), fim = fimClock })
	end

	local function kameSomAtualizar()
		local agora = os.clock()
		for i = #kameSnds, 1, -1 do
			local e = kameSnds[i]
			local s = e.inst
			if not (s and s.Parent) then
				table.remove(kameSnds, i)
			elseif e.morrendo then
				local a = (agora - e.mInicio) / KAME.fadeParar
				if a >= 1 then
					pcall(function() s:Stop() s:Destroy() end)
					table.remove(kameSnds, i)
				else
					s.Volume = e.mVol * (1 - a)
				end
			else
				local v = clamp((agora - e.inicio) / KAME.fadeEntrada, 0, 1)
				if e.fim then v = v * clamp((e.fim - agora) / KAME.fadeSaida, 0, 1) end
				v = v * v * (3 - 2 * v)
				s.Volume = KAME.volume * v
			end
		end
	end

	local kameFala = (function()
		local TextService = game:GetService("TextService")

		local ATIVO = true
		local TAM_BASE = 16         
		local LARGURA_MAX = 260     
		local ALTURA_CABECA = 2.1   

		local EMOCOES = {
			calmo = { cor = Color3.fromRGB(255, 190, 80),  vel = 0.035, tremor = 0,   pulso = 0.02 },
			carga = { cor = Color3.fromRGB(110, 200, 255), vel = 0.022, tremor = 0.8, pulso = 0.06 },
			grito = { cor = Color3.fromRGB(235, 250, 255), vel = 0.014, tremor = 2.0, pulso = 0.12, pulo = true },
			victory = { cor = Color3.fromRGB(255, 215, 90), vel = 0.03, tremor = 1.2, pulso = 0.1, pulo = true },
		}

		local FALAS_INICIO = {
			{ "Preste atenção!", "calmo" },
			{ "Olha só isso!", "calmo" },
			{ "Vou te mostrar!", "calmo" },
			{ "Hora do meu golpe!", "calmo" },
		}

		local SILABAS = {
			{ 0.00, "KA...", "carga", 1, 0.35 },
			{ 0.45, "ME...", "carga", 1, 0.35 },
			{ 0.90, "HA...", "carga", 2, 0.35 },
			{ 1.40, "ME...", "carga", 2, 0.35 },
		}

		local FALAS_DISPARO = {
			{ "HAAAAAAAAAAAA!!!", "grito", 3 },
			{ "KAMEHAMEHAAAAA!!!", "grito", 3 },
			{ "HAAAAAAAAAA!!!", "grito", 3 },
		}

		local S = { gui = nil, caixa = nil, token = 0, ciclo = 0, ultimo = nil }

		local function garantirGui()
			local head = character and character:FindFirstChild("Head")
			if not head then return nil end
			if S.gui and S.gui.Parent then
				if S.gui.Adornee ~= head then S.gui.Adornee = head end
				return S.gui
			end
			local gui = Instance.new("BillboardGui")
			gui.Name = "GokuFalas"
			gui.Adornee = head
			gui.AlwaysOnTop = true
			gui.LightInfluence = 0
			gui.ResetOnSpawn = false
			gui.Active = false
			gui.Size = UDim2.fromOffset(40, 24)
			gui.StudsOffsetWorldSpace = Vector3.new(0, ALTURA_CABECA, 0)
			gui.Parent = LocalPlayer:WaitForChild("PlayerGui")

			local caixa = Instance.new("Frame")
			caixa.Name = "Fala"
			caixa.AnchorPoint = Vector2.new(0.5, 0.5)
			caixa.Position = UDim2.fromScale(0.5, 0.5)
			caixa.Size = UDim2.fromOffset(40, 20)
			caixa.BackgroundTransparency = 1
			caixa.Visible = false
			caixa.Parent = gui

			S.gui, S.caixa = gui, caixa
			return gui
		end

		local function parar()
			S.token += 1
			S.ciclo += 1
			if S.caixa then
				S.caixa.Visible = false
				S.caixa:ClearAllChildren()
			end
		end

		local function mostrar(texto, emo, inten, ler)
			if not ATIVO then return end
			local gui = garantirGui()
			if not gui then return end
			local caixa = S.caixa
			local e = EMOCOES[emo] or EMOCOES.calmo
			inten = math.clamp(inten or 1, 1, 3)

			S.token += 1
			local meuToken = S.token
			local tam = TAM_BASE + (inten - 1) * 4
			local altLinha = tam + 4

			caixa:ClearAllChildren()

			local function larguraChar(ch)
				if ch == " " then return tam * 0.32 end
				local ok, v = pcall(function()
					return TextService:GetTextSize(ch, tam, Enum.Font.GothamBold, Vector2.new(1000, 1000))
				end)
				return (ok and v) and v.X or tam * 0.6
			end

			local palavras = {}
			for palavra in texto:gmatch("%S+") do
				local chars, larg = {}, 0
				for _, cp in utf8.codes(palavra) do
					local ch = utf8.char(cp)
					local lw = larguraChar(ch)
					table.insert(chars, { ch = ch, w = lw })
					larg += lw
				end
				table.insert(palavras, { chars = chars, w = larg })
			end

			local espaco = larguraChar(" ")
			local linhas, atual, atualW = {}, {}, 0
			for _, p in ipairs(palavras) do
				local extra = (#atual > 0) and espaco or 0
				if #atual > 0 and atualW + extra + p.w > LARGURA_MAX then
					table.insert(linhas, { palavras = atual, w = atualW })
					atual, atualW, extra = {}, 0, 0
				end
				table.insert(atual, p)
				atualW += extra + p.w
			end
			if #atual > 0 then table.insert(linhas, { palavras = atual, w = atualW }) end

			local larguraTotal = 0
			for _, l in ipairs(linhas) do larguraTotal = math.max(larguraTotal, l.w) end
			local alturaTotal = #linhas * altLinha

			local letras = {}
			for li, l in ipairs(linhas) do
				local x = (larguraTotal - l.w) / 2
				local y = (li - 1) * altLinha
				for pi, p in ipairs(l.palavras) do
					for _, c in ipairs(p.chars) do
						local lbl = Instance.new("TextLabel")
						lbl.BackgroundTransparency = 1
						lbl.Size = UDim2.fromOffset(c.w + 4, altLinha)
						lbl.Position = UDim2.fromOffset(x - 2, y)
						lbl.Font = Enum.Font.GothamBold
						lbl.Text = c.ch
						lbl.TextSize = tam
						lbl.TextColor3 = e.cor
						lbl.TextTransparency = 1
						lbl.TextStrokeTransparency = 1
						lbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
						lbl.Parent = caixa
						table.insert(letras, { lbl = lbl, ch = c.ch, bx = x - 2, by = y, dx = 0, dy = 0, fase = math.random() * 6.28 })
						x += c.w
					end
					if pi < #l.palavras then x += espaco end
				end
			end

			local margem = 20 + e.tremor * inten * 2
			gui.Size = UDim2.fromOffset(larguraTotal + margem * 2, alturaTotal + margem * 2)
			caixa.Size = UDim2.fromOffset(larguraTotal, alturaTotal)
			caixa.Position = UDim2.fromScale(0.5, 0.5)
			caixa.Visible = true

			local total = #letras
			local vel = e.vel / (0.75 + 0.25 * inten)
			local tDigitar = total * vel
			local tLer = ler or (1.1 + total * 0.045)
			local tFade = 0.3
			local tFim = tDigitar + tLer + tFade
			local amp = e.tremor * inten * 0.8

			task.spawn(function()
				local t0 = os.clock()
				local proxTremor = 0
				while S.token == meuToken do
					local t = os.clock() - t0
					if t >= tFim then break end

					local sorteia = t >= proxTremor
					if sorteia then proxTremor = t + 0.04 end

					local tFadeIni = tDigitar + tLer
					local fadeK = (t > tFadeIni) and math.clamp((t - tFadeIni) / tFade, 0, 1) or 0

					for i, L in ipairs(letras) do
						local lbl = L.lbl
						local tLetra = t - (i - 1) * vel
						if tLetra < 0 then
							lbl.TextTransparency = 1
							lbl.TextStrokeTransparency = 1
						else
							if sorteia and amp > 0 then
								L.dx = (math.random() * 2 - 1) * amp
								L.dy = (math.random() * 2 - 1) * amp
							end
							local dx, dy = L.dx, L.dy

							if e.pulo then dy -= math.abs(math.sin(t * 9 + i * 0.55)) * 2.2 * inten end

							local entra = math.clamp(tLetra / 0.1, 0, 1)
							dy += (1 - entra) * 5

							lbl.Position = UDim2.fromOffset(L.bx + dx, L.by + dy)

							local pulso = e.pulso * inten * math.sin(t * 11 + L.fase)
							lbl.TextSize = tam * (1 + pulso) * (0.8 + 0.2 * entra)

							lbl.TextTransparency = fadeK + (1 - entra) * (1 - fadeK)
							lbl.TextStrokeTransparency = 0.35 + 0.65 * lbl.TextTransparency
						end
					end

					RunService.RenderStepped:Wait()
				end
				if S.token == meuToken then
					caixa.Visible = false
					caixa:ClearAllChildren()
				end
			end)
		end

		local function sortear(lista)
			local f = lista[math.random(1, #lista)]
			if f[1] == S.ultimo and #lista > 1 then
				f = lista[(table.find(lista, f) % #lista) + 1]
			end
			S.ultimo = f[1]
			return f
		end

		local function entrar(fase, t)
			if not ATIVO then return end
			S.ciclo += 1
			local meu = S.ciclo

			if fase == 1 then
				local f = sortear(FALAS_INICIO)
				mostrar(f[1], f[2], 1, 0.4)

			elseif fase == 2 then
				for _, s in ipairs(SILABAS) do
					task.spawn(function()
						local espera = (KAME.tFase2 + s[1]) - t
						if espera < -0.25 then return end
						if espera > 0 then task.wait(espera) end
						if S.ciclo ~= meu then return end
						mostrar(s[2], s[3], s[4], s[5])
					end)
				end

			elseif fase == 3 then
				local f = sortear(FALAS_DISPARO)
				local ler = math.max(0.6, KAME.ciclo - t - 0.8)
				mostrar(f[1], f[2], f[3], ler)
			end
		end

		return {
			entrar = entrar, parar = parar,
			dizer = mostrar,
			destruir = function()
				parar()
				if S.gui then S.gui:Destroy() S.gui = nil S.caixa = nil end
			end,
		}
	end)()

	local kameFX = nil
	local kameRay = RaycastParams.new()
	kameRay.FilterType = Enum.RaycastFilterType.Exclude
	kameRay.FilterDescendantsInstances = ctx.filtro and ctx.filtro() or { character, folder }

	local function kameParte(nome, forma)
		local p = Instance.new("Part")
		p.Name = nome
		p.Shape = forma or Enum.PartType.Ball
		p.Material = Enum.Material.Neon
		p.Color = KAME.cor
		p.Size = Vector3.new(1, 1, 1)
		p.Transparency = 1
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		return p
	end

	local function kameEmissor(pai, cfg)
		local e = Instance.new("ParticleEmitter")
		e.Texture = cfg.tex or "rbxasset://textures/particles/sparkles_main.dds"
		e.Color = ColorSequence.new(cfg.cor or KAME.cor)
		e.LightEmission = cfg.luz or 1
		e.Lifetime = cfg.vida
		e.Speed = cfg.vel
		e.Size = cfg.tam
		e.Transparency = cfg.transp or NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.1),
			NumberSequenceKeypoint.new(0.7, 0.3),
			NumberSequenceKeypoint.new(1, 1),
		})
		e.Rate = 0
		e.Rotation = NumberRange.new(0, 360)
		e.Acceleration = cfg.acel or Vector3.new(0, 0, 0)
		e.Drag = cfg.drag or 0
		e.Shape = cfg.forma or Enum.ParticleEmitterShape.Box
		e.ShapeInOut = cfg.dentro or Enum.ParticleEmitterShapeInOut.Outward
		e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
		e.SpreadAngle = cfg.spread or Vector2.new(0, 0)
		e.EmissionDirection = cfg.dir or Enum.NormalId.Top
		e.Parent = pai
		return e
	end

	local function kameVfxCriar()
		local pasta = Instance.new("Folder")
		pasta.Name = "KamehamehaFX"
		pasta.Parent = folder

		local fx = { pasta = pasta, g = 0, ondas = {}, raios = {}, disparou = false }
		local function nova(nome, forma)
			local p = kameParte(nome, forma)
			p.Parent = pasta
			return p
		end

		fx.brilho = nova("Brilho")
		fx.nucleo = nova("Nucleo")
		fx.nucleo.Color = KAME.corNucleo
		fx.luz = Instance.new("PointLight")
		fx.luz.Color = KAME.cor
		fx.luz.Range = 24
		fx.luz.Brightness = 0
		fx.luz.Shadows = false
		fx.luz.Parent = fx.brilho

		for i = 1, 9 do
			local p = nova("Raio", Enum.PartType.Block)
			p.Color = (i % 2 == 0) and KAME.corNucleo or KAME.cor
			fx.raios[i] = {
				p = p,
				d0 = Vector3.new(math.random() * 2 - 1, math.random() * 2 - 1, math.random() * 2 - 1).Unit,
				vel = (math.random() * 2 - 1) * 2.4,
				ph = math.random() * 6.28,
				esp = 0.08 + math.random() * 0.1,
			}
		end

		fx.conv = nova("Ancora")
		fx.sugados = {}
		fx.sugAcc = 0
		for i = 1, KAME.trailQtd do
			local tp = nova("Sugado")
			tp.Size = Vector3.new(0.2, 0.2, 0.2)
			local a0 = Instance.new("Attachment")
			a0.Position = Vector3.new(0, 0.15, 0)
			a0.Parent = tp
			local a1 = Instance.new("Attachment")
			a1.Position = Vector3.new(0, -0.15, 0)
			a1.Parent = tp
			local tr = Instance.new("Trail")
			tr.Texture = KAME.trailTex
			tr.TextureMode = Enum.TextureMode.Stretch
			tr.Attachment0 = a0
			tr.Attachment1 = a1
			tr.Lifetime = 0.25
			tr.MinLength = 0.02
			tr.FaceCamera = true
			tr.LightEmission = 1
			tr.Color = ColorSequence.new(KAME.cor, KAME.corNucleo)
			tr.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, KAME.trailTransp),
				NumberSequenceKeypoint.new(1, 1),
			})
			tr.WidthScale = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(1, 0),
			})
			tr.Enabled = false
			tr.Parent = tp
			fx.sugados[i] = { p = tp, tr = tr, vivo = false, t = 0, dur = 0.5, d = Vector3.new(0, 1, 0), r = 0, giro = 0 }
		end
		fx.conv.Size = Vector3.new(7, 7, 7)

		fx.feixeFora = nova("FeixeFora", Enum.PartType.Cylinder)
		fx.feixeMeio = nova("FeixeMeio", Enum.PartType.Cylinder)
		fx.feixeNucleo = nova("FeixeNucleo", Enum.PartType.Cylinder)
		fx.feixeNucleo.Color = KAME.corNucleo
		fx.feixeMeio.Color = Color3.fromRGB(150, 220, 255)

		fx.feixeIni = nova("FeixeIni")
		fx.feixeFim = nova("FeixeFim")
		fx.beams = {}
		local function criarBeam(k, vel, transp)
			local a0 = Instance.new("Attachment")
			a0.Parent = fx.feixeIni
			local a1 = Instance.new("Attachment")
			a1.Parent = fx.feixeFim
			local b = Instance.new("Beam")
			b.Attachment0 = a0
			b.Attachment1 = a1
			b.Texture = KAME.feixeTex
			b.TextureMode = Enum.TextureMode.Wrap
			b.TextureLength = KAME.feixeTexLen
			b.TextureSpeed = vel
			b.LightEmission = 1
			b.LightInfluence = 0
			b.FaceCamera = true
			b.Segments = 1
			b.Color = ColorSequence.new(KAME.cor, KAME.corNucleo)
			b.Transparency = NumberSequence.new(transp)
			b.Width0 = 0
			b.Width1 = 0
			b.Enabled = false
			b.Parent = fx.feixeIni
			table.insert(fx.beams, { b = b, k = k })
		end
		criarBeam(1.5, KAME.feixeTexVel, 0.25)
		criarBeam(2.2, KAME.feixeTexVel * 0.6, 0.55)

		fx.ventoCasca = nova("VentoCasca", Enum.PartType.Cylinder)
		fx.ventoCasca.Material = Enum.Material.ForceField
		fx.ventoCasca.Color = Color3.fromRGB(215, 240, 255)
		fx.ventoLigado = false
		fx.vento = {}
		for i = 1, KAME.ventoQtd do
			local vp = nova("Vento")
			vp.Size = Vector3.new(0.2, 0.2, 0.2)
			local a0 = Instance.new("Attachment")
			a0.Position = Vector3.new(0, 0.12, 0)
			a0.Parent = vp
			local a1 = Instance.new("Attachment")
			a1.Position = Vector3.new(0, -0.12, 0)
			a1.Parent = vp
			local tr = Instance.new("Trail")
			tr.Texture = KAME.trailTex
			tr.TextureMode = Enum.TextureMode.Stretch
			tr.Attachment0 = a0
			tr.Attachment1 = a1
			tr.Lifetime = 0.2
			tr.MinLength = 0.02
			tr.FaceCamera = true
			tr.LightEmission = 0.5
			tr.Color = ColorSequence.new(Color3.fromRGB(235, 248, 255), Color3.fromRGB(160, 215, 255))
			tr.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.55),
				NumberSequenceKeypoint.new(1, 1),
			})
			tr.WidthScale = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(1, 0),
			})
			tr.Enabled = false
			tr.Parent = vp
			fx.vento[i] = { p = vp, tr = tr, s = 0, ang = 0, rad = 1, vel = 80, giro = 0 }
		end

		fx.imp = nova("Impacto")
		fx.impBola = nova("ImpactoBola")
		fx.impLuz = Instance.new("PointLight")
		fx.impLuz.Color = KAME.cor
		fx.impLuz.Range = 28
		fx.impLuz.Brightness = 0
		fx.impLuz.Shadows = false
		fx.impLuz.Parent = fx.imp
		fx.impPoeiraE = kameEmissor(fx.imp, {
			tex = "rbxasset://textures/particles/smoke_main.dds", luz = 0.5,
			vida = NumberRange.new(0.8, 1.5), vel = NumberRange.new(10, 22), drag = 2,
			spread = Vector2.new(80, 80),
			tam = NumberSequence.new({ NumberSequenceKeypoint.new(0, 3), NumberSequenceKeypoint.new(1, 9) }),
			transp = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 1) }),
		})

		kameFX = fx
		return fx
	end

	local kameCam = nil
	local KAME_CAM_NOME = "KamehamehaCam"

	local function kameCamParar()
		local st = kameCam
		if not st then return end
		kameCam = nil
		pcall(function() RunService:UnbindFromRenderStep(KAME_CAM_NOME) end)
		local cam = workspace.CurrentCamera
		if cam then cam.FieldOfView = st.baseFov end
	end

	local function kameCamPasso()
		local st = kameCam
		local cam = workspace.CurrentCamera
		if not st or not cam then kameCamParar() return end
		local agora = os.clock()
		local a = (agora - st.t0) / KAME.camDur
		if a >= 1 then kameCamParar() return end

		local env
		if a < 0.18 then env = a / 0.18 else env = (1 - (a - 0.18) / 0.82) ^ 2 end
		local amp = (1 - a) ^ 2

		cam.FieldOfView = st.baseFov - KAME.fovPuxa * env
		local off = Vector3.new(math.sin(agora * 71), math.sin(agora * 89 + 1.3), math.sin(agora * 53 + 2.1)) * (KAME.shakeForca * amp)
		local rot = Vector3.new(math.sin(agora * 77 + 0.7), math.sin(agora * 61 + 2.4), math.sin(agora * 47)) * (KAME.shakeAng * amp)
		cam.CFrame = CFrame.new(st.dir * (KAME.camPuxa * env)) * cam.CFrame * CFrame.new(off) * CFrame.Angles(rot.X, rot.Y, rot.Z)
	end

	local function kameCamIniciar(dir)
		local cam = workspace.CurrentCamera
		if not cam then return end
		kameCamParar()
		kameCam = { t0 = os.clock(), dir = dir, baseFov = cam.FieldOfView }
		RunService:BindToRenderStep(KAME_CAM_NOME, Enum.RenderPriority.Camera.Value + 2, kameCamPasso)
	end

	local function kameVfxDestruir()
		kameCamParar()
		if kameFX then
			pcall(function() kameFX.pasta:Destroy() end)
			kameFX = nil
		end
	end

	local function kameMaoPonta(braco)
		local soma, n, vistos = Vector3.new(0, 0, 0), 0, {}
		for _, m in ipairs(partesMao) do
			if m.braco == braco then
				for _, p in ipairs({ m.palma, m.pBase, m.pPonta }) do
					if p and p.Parent and not vistos[p] then
						vistos[p] = true
						soma = soma + p.Position
						n = n + 1
					end
				end
			end
		end
		if n == 0 then
			return (braco.CFrame * CFrame.new(0, -1, 0)).Position
		end
		return soma / n
	end

	local function kameOnda(fx, pos, anel, s0, s1, dur, tr0, normal)
		local p = kameParte(anel and "Anel" or "Onda", anel and Enum.PartType.Cylinder or Enum.PartType.Ball)
		p.Material = Enum.Material.ForceField
		p.Transparency = tr0
		if anel and normal then
			p.CFrame = CFrame.lookAt(pos, pos + normal) * CFrame.Angles(0, math.pi / 2, 0)
		else
			p.CFrame = anel and (CFrame.new(pos) * CFrame.Angles(0, 0, math.pi / 2)) or CFrame.new(pos)
		end
		p.Parent = fx.pasta
		table.insert(fx.ondas, { p = p, t0 = os.clock(), dur = dur, s0 = s0, s1 = s1, tr0 = tr0, anel = anel })
	end

	local function kameVentoSortear(v, s0)
		v.s = s0
		v.ang = math.random() * math.pi * 2
		v.rad = 0.9 + math.random() * 1.0
		v.vel = 70 + math.random() * 50
		v.giro = (math.random() * 2 - 1) * 2.5
	end

	local function kameVentoAtualizar(fx, origem, dir, len, esp, dt, ligado)
		if not ligado then
			fx.ventoCasca.Transparency = 1
			if fx.ventoLigado then
				fx.ventoLigado = false
				for _, v in ipairs(fx.vento) do v.tr.Enabled = false end
			end
			return
		end

		local base = CFrame.lookAt(origem, origem + dir)
		local dirDe, cimaDe = base.RightVector, base.UpVector

		local mid = origem + dir * (len / 2)
		local cf = CFrame.lookAt(mid, mid + dir) * CFrame.Angles(0, math.pi / 2, 0)
		fx.ventoCasca.Size = Vector3.new(len, esp * 2.8, esp * 2.8)
		fx.ventoCasca.CFrame = cf
		fx.ventoCasca.Transparency = KAME.ventoCasca

		local primeiro = not fx.ventoLigado
		fx.ventoLigado = true
		for _, v in ipairs(fx.vento) do
			if primeiro then
				kameVentoSortear(v, math.random() * len)
				v.tr.Enabled = true
				v.tr:Clear()
			end
			v.s = v.s + v.vel * dt
			v.ang = v.ang + v.giro * dt
			if v.s > len then
				kameVentoSortear(v, 0)
				v.tr.Enabled = false
				v.tr.Enabled = true
				v.tr:Clear()
			end
			local r = esp * v.rad
			local pos = origem + dir * v.s + (dirDe * math.cos(v.ang) + cimaDe * math.sin(v.ang)) * r
			v.p.CFrame = CFrame.lookAt(pos, pos + dir)
		end
	end

	local function kameVfxAtualizar(fase, t, dt)
		local ativo = (fase == 2 or fase == 3)
		if ativo and not kameFX then kameVfxCriar() end
		local fx = kameFX
		if not fx then return end
		if not fx.pasta.Parent then kameFX = nil return end

		local alvo = ativo and 1 or 0
		local passo = dt / (ativo and KAME.fxEntrada or KAME.fxSaida)
		fx.g = fx.g + clamp(alvo - fx.g, -passo, passo)
		if not ativo and fx.g <= 0.001 then kameVfxDestruir() return end
		local g = fx.g
		local agora = os.clock()

		local dir = rootPart.CFrame.LookVector
		local origem = (kameMaoPonta(rightArm) + kameMaoPonta(leftArm)) / 2 + dir * KAME.bolaFrente

		local prog = 0
		local tr = 0
		if fase == 2 then
			prog = clamp((t - KAME.tFase2) / (KAME.tFase3 - KAME.tFase2), 0, 1)
		elseif fase == 3 then
			prog = 1
			tr = t - KAME.tFase3
		end
		local fimFade = (fase == 3) and clamp((KAME.ciclo - t) / 0.5, 0, 1) or 1

		local pulso = 1 + 0.07 * math.sin(agora * 32)
		local diam = KAME.bolaMax * (0.15 + 0.85 * prog ^ 1.4)
		if fase == 3 then
			diam = KAME.bolaMax * (1.1 - 0.25 * clamp(tr / 0.5, 0, 1))
		end
		diam = math.max(diam * g * fimFade * pulso, 0.05)
		fx.brilho.Size = Vector3.new(diam, diam, diam)
		fx.brilho.CFrame = CFrame.new(origem)
		fx.brilho.Transparency = 0.45 + (1 - g) * 0.55
		local corBola = KAME.cor:Lerp(KAME.bolaCorFim, prog ^ 1.2)
		fx.brilho.Color = corBola
		fx.luz.Color = corBola
		fx.nucleo.Size = Vector3.new(diam * 0.62, diam * 0.62, diam * 0.62)
		fx.nucleo.CFrame = CFrame.new(origem)
		fx.nucleo.Transparency = (1 - g)
		fx.luz.Brightness = (2 + 4 * prog) * g * fimFade

		local raioAmt = (fase == 2) and prog or (fase == 3 and (1 - clamp(tr / 0.5, 0, 1)) or 0)
		for _, r in ipairs(fx.raios) do
			local d = CFrame.Angles(0, agora * r.vel, 0):VectorToWorldSpace(r.d0)
			local flick = 0.55 + 0.45 * math.abs(math.sin(agora * 14 + r.ph))
			local len = math.max((1.5 + 5.5 * raioAmt) * flick * g, 0.05)
			local pos = origem + d * (diam * 0.4 + len / 2)
			r.p.Size = Vector3.new(r.esp, r.esp, len)
			r.p.CFrame = CFrame.lookAt(pos, pos + d)
			r.p.Transparency = 1 - clamp(raioAmt * 1.6, 0, 0.85) * g
		end

		fx.conv.CFrame = CFrame.new(origem)
		local taxaSug = (fase == 2) and (25 + 35 * prog) * g or 0
		fx.sugAcc = fx.sugAcc + taxaSug * dt
		for _, sg in ipairs(fx.sugados) do
			if not sg.vivo and fx.sugAcc >= 1 then
				fx.sugAcc = fx.sugAcc - 1
				sg.vivo = true
				sg.t = 0
				sg.dur = 0.35 + math.random() * 0.25
				sg.d = Vector3.new(math.random() * 2 - 1, math.random() * 2 - 1, math.random() * 2 - 1).Unit
				sg.r = KAME.trailRaio * (0.7 + 0.5 * math.random())
				sg.giro = (math.random() * 2 - 1) * 2.5
				sg.p.CFrame = CFrame.new(origem + sg.d * sg.r)
				sg.tr:Clear()
				sg.tr.Enabled = true
			end
			if sg.vivo then
				sg.t = sg.t + dt / sg.dur
				if sg.t >= 1 then
					sg.vivo = false
					sg.tr.Enabled = false
				else
					local e = sg.t ^ 1.6
					local dd = CFrame.Angles(0, sg.giro * sg.t, 0):VectorToWorldSpace(sg.d)
					sg.p.CFrame = CFrame.new(origem + dd * (sg.r * (1 - e)))
				end
			end
		end

		if fase == 3 and not fx.disparou then
			fx.disparou = true
			if ehLocal then kameCamIniciar(dir) end
			local plano = Vector3.new(dir.X, 0, dir.Z)
			if plano.Magnitude > 0.01 then
				fx.recuoDir = -plano.Unit
				fx.recuoT0 = agora
			end
		elseif fase ~= 3 then
			fx.disparou = false
		end

		if fx.recuoT0 then
			local a = (agora - fx.recuoT0) / KAME.recuoDur
			if a >= 1 then
				fx.recuoT0 = nil
			else
				local v = KAME.recuoVel * (1 - a) ^ 2
				local vy = rootPart.AssemblyLinearVelocity.Y
				rootPart.AssemblyLinearVelocity = Vector3.new(fx.recuoDir.X * v, vy, fx.recuoDir.Z * v)
			end
		end

		for i = #fx.ondas, 1, -1 do
			local o = fx.ondas[i]
			local a = (agora - o.t0) / o.dur
			if a >= 1 then
				o.p:Destroy()
				table.remove(fx.ondas, i)
			else
				local e = 1 - (1 - a) ^ 3
				local s = o.s0 + (o.s1 - o.s0) * e
				o.p.Size = o.anel and Vector3.new(0.4, s, s) or Vector3.new(s, s, s)
				o.p.Transparency = o.tr0 + (1 - o.tr0) * a
			end
		end

		local visivel = false
		local ventoLen, ventoEsp = 0, 0
		if fase == 3 then
			if ctx.filtro then kameRay.FilterDescendantsInstances = ctx.filtro() end
			local res = workspace:Raycast(origem, dir * KAME.alcance, kameRay)
			local alc = res and (res.Position - origem).Magnitude or KAME.alcance
			local cresce = 1 - (1 - clamp(tr / 0.3, 0, 1)) ^ 3
			local len = math.max(alc * cresce, 0.1)
			local esp = KAME.raio * (1 + 0.08 * math.sin(agora * 45)) * fimFade * clamp(tr / 0.12, 0, 1)
			if esp > 0.05 then
				visivel = true
				ventoLen, ventoEsp = len, esp
				local mid = origem + dir * (len / 2)
				local cf = CFrame.lookAt(mid, mid + dir) * CFrame.Angles(0, math.pi / 2, 0)
				fx.feixeNucleo.Size = Vector3.new(len, esp * 0.55, esp * 0.55)
				fx.feixeMeio.Size = Vector3.new(len, esp * 0.9, esp * 0.9)
				fx.feixeFora.Size = Vector3.new(len, esp * 1.6, esp * 1.6)
				fx.feixeNucleo.CFrame = cf
				fx.feixeMeio.CFrame = cf
				fx.feixeFora.CFrame = cf
				fx.feixeNucleo.Transparency = 0
				fx.feixeMeio.Transparency = 0.2
				fx.feixeFora.Transparency = 0.6

				fx.feixeIni.CFrame = CFrame.new(origem)
				fx.feixeFim.CFrame = CFrame.new(origem + dir * len)
				for _, bm in ipairs(fx.beams) do
					bm.b.Enabled = true
					bm.b.Width0 = esp * bm.k
					bm.b.Width1 = esp * bm.k
				end

				local op = fx.flingParams
				if not op then
					op = OverlapParams.new()
					op.FilterType = Enum.RaycastFilterType.Exclude
					op.FilterDescendantsInstances = ctx.filtro and ctx.filtro() or { character, folder }
					fx.flingParams = op
					fx.flingTempo = setmetatable({}, { __mode = "k" })
				end
				local caixa = CFrame.lookAt(mid, mid + dir)
				local partes = workspace:GetPartBoundsInBox(caixa, Vector3.new(esp * 1.6, esp * 1.6, len), op)
				local feitos = {}
				for _, part in ipairs(partes) do
					local modelo = part:FindFirstAncestorOfClass("Model")
					if modelo and modelo:FindFirstChildOfClass("Humanoid") then continue end
					local raiz = part.AssemblyRootPart or part
					if feitos[raiz] or raiz.Anchored then continue end
					local dono = raiz:FindFirstAncestorOfClass("Model")
					if dono and dono:FindFirstChildOfClass("Humanoid") then continue end
					feitos[raiz] = true

					local ultimo = fx.flingTempo[raiz]
					local novo = (not ultimo) or (agora - ultimo > 0.4)
					fx.flingTempo[raiz] = agora

					pcall(function()
						raiz.AssemblyLinearVelocity = dir * KAME.flingForca + Vector3.new(0, KAME.flingCima, 0)
						if novo then
							raiz:ApplyImpulse(Vector3.new(0, raiz.AssemblyMass * KAME.flingCima, 0))
							raiz.AssemblyAngularVelocity = Vector3.new(math.random() * 2 - 1, math.random() * 2 - 1, math.random() * 2 - 1) * KAME.flingGiro
						end
					end)
				end
			end

			if res and visivel and cresce >= 0.98 then
				local ip = res.Position + res.Normal * 0.6
				local ib = esp * 2.4 * (1 + 0.1 * math.sin(agora * 38))
				fx.imp.CFrame = CFrame.lookAt(ip, ip + res.Normal)
				fx.impBola.Size = Vector3.new(ib, ib, ib)
				fx.impBola.CFrame = CFrame.new(ip)
				fx.impBola.Transparency = 0.35
				fx.impLuz.Brightness = 5 * fimFade
				fx.impPoeiraE.Rate = 18 * fimFade

				if agora - (fx.repelT or 0) > 0.16 then
					fx.repelT = agora
					kameOnda(fx, res.Position + res.Normal * 0.2, true, 2, 16, 0.5, 0.3, res.Normal)

					local repelidos = {}
					local ao_redor = workspace:GetPartBoundsInRadius(res.Position, KAME.repelRaio, fx.flingParams)
					for _, part in ipairs(ao_redor) do
						local modelo = part:FindFirstAncestorOfClass("Model")
						if modelo and modelo:FindFirstChildOfClass("Humanoid") then continue end
						local raiz = part.AssemblyRootPart or part
						if repelidos[raiz] or raiz.Anchored then continue end
						local dono = raiz:FindFirstAncestorOfClass("Model")
						if dono and dono:FindFirstChildOfClass("Humanoid") then continue end
						repelidos[raiz] = true

						local fora = raiz.Position - res.Position
						if fora.Magnitude < 0.1 then fora = res.Normal end
						local d = (fora.Unit + res.Normal * 0.6).Unit
						pcall(function()
							raiz.AssemblyLinearVelocity = d * KAME.repelForca
							raiz:ApplyImpulse(Vector3.new(0, raiz.AssemblyMass * 20, 0))
							raiz.AssemblyAngularVelocity = Vector3.new(math.random() * 2 - 1, math.random() * 2 - 1, math.random() * 2 - 1) * KAME.repelGiro
						end)
					end
				end
			else
				fx.impBola.Transparency = 1
				fx.impLuz.Brightness = 0
				fx.impPoeiraE.Rate = 0
			end
		end
		if not visivel then
			for _, bm in ipairs(fx.beams) do bm.b.Enabled = false end
			fx.feixeNucleo.Transparency = 1
			fx.feixeMeio.Transparency = 1
			fx.feixeFora.Transparency = 1
			fx.impBola.Transparency = 1
			fx.impLuz.Brightness = 0
			fx.impPoeiraE.Rate = 0
		end
		kameVentoAtualizar(fx, origem, dir, ventoLen, ventoEsp, dt, visivel)
	end

	return {
		somParar = kameSomParar, somTocar = kameSomTocar, somAtualizar = kameSomAtualizar,
		fala = kameFala, vfxAtualizar = kameVfxAtualizar, vfxDestruir = kameVfxDestruir,
		destruir = function()
			kameSomParar(true)
			kameFala.destruir()
			kameVfxDestruir()
		end,
	}
end

do
	local antigo = _G.__ClonesHands
	if antigo and antigo.destruir then pcall(antigo.destruir) end
end

_G.__ClonesHands = (function()
	local PathfindingService = game:GetService("PathfindingService")
	local api = {}
	local clones = {}
	local proxId = 0
	local conexoes = {}

	local MAX_CLONES = 8
	local DIST_SEGUIR = 7
	local DIST_PARAR = 7.3
	local DIST_ANDAR = 8.6
	local DIST_TELEPORTE = 110
	local EMOTES_OCULTOS = { Ragdoll = true, Apontar = true, Pegar = true, Teleporte = true, ["Lapse Azul"] = true, ["Vazio Roxo"] = true }

	local NOMES_CLONE = { "HumanoidRootPart", "Torso", "Head", "Left Leg", "Right Leg" }
	local NOMES_MEUS = { "HumanoidRootPart", "Torso", "Head", "Left Leg", "Right Leg", "Left Arm", "Right Arm" }

	local pasta = Instance.new("Folder")
	pasta.Name = "DynamicClonesFolder"
	pasta.Parent = workspace

	local function avisar()
		if api.onChange then pcall(api.onChange) end
	end

	local function clonarInst(inst)
		local arq = inst.Archivable
		inst.Archivable = true
		local ok, c = pcall(function() return inst:Clone() end)
		inst.Archivable = arq
		if ok then return c end
		return nil
	end

	local function limparModelo(model)
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BaseScript") or d:IsA("Tool") or d:IsA("ForceField") or d:IsA("Sound")
				or d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") or d:IsA("BillboardGui") then
				d:Destroy()
			elseif d:IsA("Weld") and (d.Name == "RightGrip" or d.Name == "LeftGrip") then
				d:Destroy()
			end
		end
	end

	local function modeloDeUsuario(nome)
		local ok, userId = pcall(function()
			return tonumber(nome) or Players:GetUserIdFromNameAsync(nome)
		end)
		if not (ok and userId) then return nil end
		if userId == 7547934481 then return nil end
		local ok2, desc = pcall(function() return Players:GetHumanoidDescriptionFromUserId(userId) end)
		if not (ok2 and desc) then return nil end
		local ok3, m = pcall(function() return Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R6) end)
		if ok3 and m then return m end
		return nil
	end

	local function semColisao(c)
		if c.ncc then
			for _, x in ipairs(c.ncc) do x:Destroy() end
		end
		c.ncc = {}
		local meu = LocalPlayer.Character
		if not meu then return end
		for _, a in ipairs(NOMES_CLONE) do
			local pa = c.model:FindFirstChild(a)
			if pa and pa:IsA("BasePart") then
				for _, b in ipairs(NOMES_MEUS) do
					local pb = meu:FindFirstChild(b)
					if pb and pb:IsA("BasePart") then
						local n = Instance.new("NoCollisionConstraint")
						n.Part0, n.Part1 = pa, pb
						n.Parent = c.model
						table.insert(c.ncc, n)
					end
				end
			end
		end
	end

	local function montarMao(model, membro, ehDireito, lista)
		local function criarPeca(tamanho, isPalma)
			local p = pecaDoMembro(membro, tamanho, isPalma)
			p.Anchored = false
			p.CanCollide = false
			p.CanQuery = false
			p.CanTouch = false
			p.Massless = true
			p.Parent = model
			return p
		end
		local function criarWeld(part0, peca, c0)
			local w = Instance.new("Weld")
			w.Part0 = part0
			w.Part1 = peca
			w.C0 = c0 or CFrame.new()
			w.Parent = peca
			return w
		end

		local palma = criarPeca(PALMA_SIZE, true)
		local palmaWeld = criarWeld(membro, palma, CFrame.new(0, -1.0, 0))

		for id = 1, 5 do
			local cfg = CONFIG_DEDOS[id]
			local dedoBase = criarPeca(cfg.tampBase, false)
			local dedoPonta = criarPeca(cfg.tampPonta, false)
			local baseWeld = criarWeld(palma, dedoBase)
			local pontaWeld = criarWeld(palma, dedoPonta)

			local juntaWeld = nil
			if JUNTA_ATIVA then
				juntaWeld = {}
				for i, cunha in ipairs(juntaDoMembro(membro)) do
					cunha.Anchored = false
					cunha.CanCollide = false
					cunha.CanQuery = false
					cunha.CanTouch = false
					cunha.Massless = true
					cunha.Parent = model
					juntaWeld[i] = criarWeld(palma, cunha)
				end
			end

			table.insert(lista, {
				palmaWeld = palmaWeld, baseWeld = baseWeld, pontaWeld = pontaWeld, juntaWeld = juntaWeld,
				id = id, ehDireito = ehDireito, ab = 0, ap = 0,
				braco = membro, palma = palma, pBase = dedoBase, pPonta = dedoPonta,
			})
		end
	end

	function api.criar(nomeSkin)
		local nLocais = 0
		for _, x in ipairs(clones) do if not x.remoto then nLocais += 1 end end
		if nLocais >= MAX_CLONES then return false, "Limite de " .. MAX_CLONES .. " clones" end
		nomeSkin = (nomeSkin or ""):match("^%s*(.-)%s*$")

		local PROIBIDOS = { baiquinha90 = true }
		local PROIBIDOS_ID = { [7547934481] = true }
		if PROIBIDOS[string.lower(nomeSkin)] or PROIBIDOS_ID[tonumber(nomeSkin)] then
			return false, "Esse usuário não existe"
		end

		local model, skinUsada, aviso = nil, "minha skin", nil
		if nomeSkin ~= "" then
			model = modeloDeUsuario(nomeSkin)
			if model then
				skinUsada = nomeSkin
			else
				aviso = "Usuário não encontrado: usei a sua skin"
			end
		end

		local meu = LocalPlayer.Character
		local meuRoot = meu and meu:FindFirstChild("HumanoidRootPart")
		if not meuRoot then
			if model then model:Destroy() end
			return false, "Seu personagem não está pronto"
		end
		if not model then model = clonarInst(meu) end
		if not model then return false, "Não consegui copiar seu personagem" end

		local hum = model:FindFirstChildOfClass("Humanoid")
		local root = model:FindFirstChild("HumanoidRootPart")
		local torso = model:FindFirstChild("Torso")
		local bracoD, bracoE = model:FindFirstChild("Right Arm"), model:FindFirstChild("Left Arm")
		if not (hum and root and torso and bracoD and bracoE) then
			model:Destroy()
			return false, "Modelo R6 inválido"
		end

		limparModelo(model)
		for _, n in ipairs({ "BowVelocityLock", "BowGyroLock" }) do
			local x = root:FindFirstChild(n)
			if x then x:Destroy() end
		end
		local orig = model:GetAttribute("OriginalHipHeight")
		if orig then hum.HipHeight = orig end
		model:SetAttribute("OriginalHipHeight", hum.HipHeight)
		hum.PlatformStand = false
		hum.AutoRotate = true
		hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
		hum.BreakJointsOnDeath = false
		hum.RequiresNeck = false
		hum.MaxHealth = 1e9
		hum.Health = 1e9
		hum.WalkSpeed = 16
		hum.UseJumpPower = true
		hum.JumpPower = 50

		proxId += 1
		model.Name = "Clone" .. proxId
		model.PrimaryPart = root
		model:PivotTo(meuRoot.CFrame * CFrame.new(0, 0, DIST_SEGUIR))

		local dedos = {}
		montarMao(model, bracoD, true, dedos)
		montarMao(model, bracoE, false, dedos)
		model.Parent = pasta

		local c = {
			id = proxId, nome = "Clone " .. proxId, skin = skinUsada,
			model = model, hum = hum, root = root, torso = torso, dedos = dedos,
			bracoD = bracoD, bracoE = bracoE,
			emote = nil, seguir = false, movendo = false,
			fase = 0, amp = 0, corpoAplicado = false, travado = false,
			cur = { R = CFrame.new(), L = CFrame.new(), N = CFrame.new(), B = CFrame.new(), PR = CFrame.new(), PL = CFrame.new() },
			joints = {
				rs = torso:FindFirstChild("Right Shoulder"), ls = torso:FindFirstChild("Left Shoulder"),
				neck = torso:FindFirstChild("Neck"), rh = torso:FindFirstChild("Right Hip"),
				lh = torso:FindFirstChild("Left Hip"), root = root:FindFirstChild("RootJoint"),
			},
			ultimaPos = root.Position, tStuck = 0, stuck = 0,
			waypoints = nil, wpIdx = 1, pathGoal = nil, proxPath = 0, pathBusy = false, forcaPath = false,
			tLos = 0, bloqueado = false,
		}
		table.insert(clones, c)
		semColisao(c)
		avisar()
		return true, aviso
	end

	local function limparKame(c)
		if c.kame then
			pcall(c.kame.destruir)
			c.kame = nil
		end
		if c.kameFolder then
			pcall(function() c.kameFolder:Destroy() end)
			c.kameFolder = nil
		end
	end

	local function limparReal(c)
		limparKame(c)
		for _, art in ipairs(c.dedos or {}) do
			for _, pc in ipairs({ art.palma, art.pBase, art.pPonta }) do
				if pc then pcall(function() pc:Destroy() end) end
			end
			if art.juntaWeld then
				for _, jw in ipairs(art.juntaWeld) do
					pcall(function() jw.Part1:Destroy() end)
				end
			end
		end
		local j = c.joints
		if j then
			for _, k in ipairs({ "rs", "ls", "neck", "root", "rh", "lh" }) do
				if j[k] then pcall(function() j[k].Transform = CFrame.new() end) end
			end
		end
		pcall(limparAgachamentoBow, c.model)
	end

	function api.adotar(char)
		local hum = char:FindFirstChildOfClass("Humanoid")
		local root = char:FindFirstChild("HumanoidRootPart")
		local torso = char:FindFirstChild("Torso")
		local bracoD, bracoE = char:FindFirstChild("Right Arm"), char:FindFirstChild("Left Arm")
		if not (hum and root and torso and bracoD and bracoE) then return nil end
		if not char:GetAttribute("OriginalHipHeight") then
			char:SetAttribute("OriginalHipHeight", hum.HipHeight)
		end
		local dedos = {}
		montarMao(char, bracoD, true, dedos)
		montarMao(char, bracoE, false, dedos)
		proxId += 1
		local c = {
			id = proxId, nome = "Remoto " .. proxId, skin = "real",
			model = char, hum = hum, root = root, torso = torso, dedos = dedos,
			bracoD = bracoD, bracoE = bracoE,
			emote = nil, seguir = false, movendo = false,
			fase = 0, amp = 0, corpoAplicado = false, travado = false,
			cur = { R = CFrame.new(), L = CFrame.new(), N = CFrame.new(), B = CFrame.new(), PR = CFrame.new(), PL = CFrame.new() },
			joints = {
				rs = torso:FindFirstChild("Right Shoulder"), ls = torso:FindFirstChild("Left Shoulder"),
				neck = torso:FindFirstChild("Neck"), rh = torso:FindFirstChild("Right Hip"),
				lh = torso:FindFirstChild("Left Hip"), root = root:FindFirstChild("RootJoint"),
			},
			ultimaPos = root.Position, tStuck = 0, stuck = 0,
			waypoints = nil, wpIdx = 1, pathGoal = nil, proxPath = 0, pathBusy = false, forcaPath = false,
			tLos = 0, bloqueado = false,
			remoto = true, real = true,
		}
		table.insert(clones, c)
		avisar()
		return c
	end

	function api.todos() return clones end

	function api.remover(id)
		for i, c in ipairs(clones) do
			if c.id == id then
				if c.real then limparReal(c) else
					limparKame(c)
					if c.model then c.model:Destroy() end
				end
				table.remove(clones, i)
				break
			end
		end
		avisar()
	end

	function api.removerTodos()
		for i = #clones, 1, -1 do
			local c = clones[i]
			if not c.remoto then
				limparKame(c)
				if c.model then c.model:Destroy() end
				table.remove(clones, i)
			end
		end
		avisar()
	end

	local function achar(id)
		for _, c in ipairs(clones) do
			if c.id == id then return c end
		end
		return nil
	end

	function api.setEmote(id, nome)
		local c = achar(id)
		if not c then return end
		if nome == nil or nome == "" then c.emote = nil else c.emote = nome end
		avisar()
	end

	function api.setSeguir(id, ligado)
		local c = achar(id)
		if not c then return end
		c.seguir = ligado == true
		if not c.seguir then
			c.waypoints = nil
			c.movendo = false
			if c.root.Parent then c.hum:MoveTo(c.root.Position) end
		end
		avisar()
	end

	function api.lista()
		local out = {}
		for _, c in ipairs(clones) do
			if not c.remoto then out[#out + 1] = c end
		end
		return out
	end

	function api.emotesDisponiveis()
		local r = {}
		local liberado = liberadoExtra()
		for _, e in ipairs(EMOTES) do
			if not EMOTES_OCULTOS[e.nome] and (e.cat ~= "Extra" or liberado) then
				table.insert(r, e)
			end
		end
		return r
	end

	function api.max() return MAX_CLONES end

	local function pedirCaminho(c, goal)
		if c.pathBusy then return end
		c.pathBusy = true
		c.proxPath = os.clock() + 0.8
		task.spawn(function()
			local ok, path = pcall(function()
				local p = PathfindingService:CreatePath({
					AgentRadius = 2, AgentHeight = 5, AgentCanJump = true, WaypointSpacing = 4,
				})
				p:ComputeAsync(c.root.Position, goal)
				return p
			end)
			c.pathBusy = false
			if ok and path and path.Status == Enum.PathStatus.Success then
				c.waypoints = path:GetWaypoints()
				c.wpIdx = 2
				c.pathGoal = goal
			else
				c.waypoints = nil
			end
		end)
	end

	local function kameClone(c, dt)
		local emote = c.emote
		local agora = os.clock()
		local fase, t = nil, 0

		if emote == "Kamehameha" then
			if not c.kame then
				local pf = Instance.new("Folder")
				pf.Name = "KameFX" .. c.id
				pf.Parent = pasta
				c.kameFolder = pf
				c.kame = KAME.criar({
					character = c.model, rootPart = c.root, rightArm = c.bracoD, leftArm = c.bracoE,
					folder = pf, partesMao = c.dedos, ehLocal = false,
					filtro = function() return { c.model, pf, pasta, LocalPlayer.Character } end,
				})
			end
			if c.kameUltimoEmote ~= "Kamehameha" then
				c.kameInicio = agora
				c.kameFase = nil
			end
			t = (agora - c.kameInicio) % KAME.ciclo
			fase = (t < KAME.tFase2) and 1 or ((t < KAME.tFase3) and 2 or 3)
			if fase ~= c.kameFase then
				c.kameFase = fase
				c.kame.fala.entrar(fase, t)
				if fase == 2 then
					c.kame.somTocar(KAME.somRecarga, agora + (KAME.tFase3 - t))
				elseif fase == 3 then
					c.kame.somTocar(KAME.somDisparo, agora + (KAME.ciclo - t))
				else
					c.kame.somParar()
				end
			end
			c.kameFrame = KAME.amostrar(defaultEmotes["Kamehameha"], t)
		else
			if c.kameFase ~= nil and c.kame then
				c.kame.somParar()
				c.kame.fala.parar()
			end
			c.kameFase = nil
			c.kameFrame = nil
		end
		c.kameUltimoEmote = emote

		if c.kame then
			c.kame.somAtualizar()
			c.kame.vfxAtualizar(fase, t, dt)
		end
	end

	local function ia(c, dt, agora)
		local hum, root = c.hum, c.root
		local meu = LocalPlayer.Character
		local meuRoot = meu and meu:FindFirstChild("HumanoidRootPart")
		local meuHum = meu and meu:FindFirstChildOfClass("Humanoid")
		local emote = c.emote
		local parado = emote ~= nil and (EMOTES_IMOVEIS[emote] == true or EMOTES_CORPO[emote] == true)
		if emote == "Kamehameha" then parado = (c.kameFase or 1) ~= 1 end

		if parado then
			if not c.travado then
				c.travado = true
				hum.JumpPower = 0
				hum.JumpHeight = 0
			end
			hum.WalkSpeed = 0
			hum.AutoRotate = false
			if c.movendo then
				hum:MoveTo(root.Position)
				c.movendo = false
				c.waypoints = nil
			end
			return
		elseif c.travado then
			c.travado = false
			hum.WalkSpeed = 16
			hum.JumpPower = 50
			hum.JumpHeight = 7.2
			hum.AutoRotate = true
		end

		if not c.seguir or not meuRoot then return end

		local delta = meuRoot.Position - root.Position
		local plano = Vector3.new(delta.X, 0, delta.Z)
		local dist = plano.Magnitude

		if dist > DIST_TELEPORTE or root.Position.Y < workspace.FallenPartsDestroyHeight + 40 then
			c.model:PivotTo(meuRoot.CFrame * CFrame.new(0, 0, DIST_SEGUIR))
			c.waypoints = nil
			c.movendo = false
			return
		end

		if c.movendo then
			if dist <= DIST_PARAR then
				c.movendo = false
				c.waypoints = nil
				hum:MoveTo(root.Position)
				return
			end
		else
			if dist > DIST_ANDAR then
				c.movendo = true
			else
				return
			end
		end

		local dirParaMim = plano.Magnitude > 0.01 and plano.Unit or Vector3.zAxis
		local goal = meuRoot.Position - dirParaMim * DIST_SEGUIR

		local vMeu = meuHum and meuHum.WalkSpeed or 16
		hum.WalkSpeed = clamp(vMeu + math.max(0, dist - 10) * 0.6, 8, 45)

		if agora - c.tLos > 0.25 then
			c.tLos = agora
			local rp = RaycastParams.new()
			rp.FilterType = Enum.RaycastFilterType.Exclude
			rp.FilterDescendantsInstances = { c.model, meu, pasta }
			local origem = root.Position + Vector3.new(0, 0.5, 0)
			local alvoRay = Vector3.new(goal.X, origem.Y, goal.Z)
			c.bloqueado = workspace:Raycast(origem, alvoRay - origem, rp) ~= nil
		end

		if c.waypoints and c.pathGoal and (goal - c.pathGoal).Magnitude > 12 then
			c.waypoints = nil
		end
		if (c.bloqueado or c.forcaPath) and not c.waypoints and agora >= c.proxPath then
			c.forcaPath = false
			pedirCaminho(c, goal)
		end
		if not c.bloqueado and not c.forcaPath then
			c.waypoints = nil
		end

		local alvoMover = goal
		if c.waypoints then
			local wp = c.waypoints[c.wpIdx]
			if wp then
				local d = Vector3.new(wp.Position.X - root.Position.X, 0, wp.Position.Z - root.Position.Z).Magnitude
				if d < 3.2 then
					c.wpIdx += 1
					wp = c.waypoints[c.wpIdx]
				end
			end
			if wp then
				alvoMover = wp.Position
				if wp.Action == Enum.PathWaypointAction.Jump then hum.Jump = true end
			else
				c.waypoints = nil
			end
		end
		hum:MoveTo(alvoMover)

		if agora - c.tStuck > 0.6 then
			local d = (root.Position - c.ultimaPos).Magnitude
			if c.movendo and d < 0.5 then
				hum.Jump = true
				c.stuck += 1
				if c.stuck >= 2 then
					c.waypoints = nil
					c.proxPath = 0
					c.forcaPath = true
				end
			else
				c.stuck = 0
			end
			c.ultimaPos = root.Position
			c.tStuck = agora
		end
	end

	local function locoNovo(L)
		local s = { tempo = 0, nome = nil, fade = 1, arDesde = nil, de = {}, saida = {}, buf = {} }
		for i = 1, #L.buf do s.de[i], s.saida[i], s.buf[i] = 0, 0, 0 end
		return s
	end

	local function locoRemoto(c, P, hum, root, dt)
		local L = KAME.LOCO
		if not (L and L.aplicar) then return end
		local s = c.locoEstado
		if not s then
			s = locoNovo(L)
			c.locoEstado = s
		end
		local b1, b2, b3, b4, b5, b6, b7 = L.tempo, L.nome, L.fade, L.arDesde, L.de, L.saida, L.buf
		L.tempo, L.nome, L.fade, L.arDesde, L.de, L.saida, L.buf = s.tempo, s.nome, s.fade, s.arDesde, s.de, s.saida, s.buf
		local ok, err = pcall(L.aplicar, P, hum, root, dt, false, false)
		s.tempo, s.nome, s.fade, s.arDesde = L.tempo, L.nome, L.fade, L.arDesde
		L.tempo, L.nome, L.fade, L.arDesde, L.de, L.saida, L.buf = b1, b2, b3, b4, b5, b6, b7
		if not ok and not c.locoAvisou then
			c.locoAvisou = true
			warn("[EMOTZ NET] locomocao remota: " .. tostring(err))
		end
	end

	local function animar(c, dt, t)
		local hum, root = c.hum, c.root
		local emote = c.emote

		local corpo = emote ~= nil and EMOTES_CORPO[emote] == true
		if corpo then
			aplicarCorpoBow(c.model, hum, root, true, emote)
			c.corpoAplicado = true
		elseif c.corpoAplicado then
			limparAgachamentoBow(c.model)
			c.corpoAplicado = false
		end

		local v = root.AssemblyLinearVelocity
		local vel = Vector3.new(v.X, 0, v.Z).Magnitude
		local noAr = hum.FloorMaterial == Enum.Material.Air
		c.amp = c.amp + (clamp(vel / 6, 0, 1) - c.amp) * clamp(dt * 10, 0, 1)
		c.fase = c.fase + dt * clamp(vel, 0, 40) * 0.55
		local s = sin(c.fase) * c.amp

		local kf = (emote == "Kamehameha") and c.kameFrame or c.duplaFrame
		if c.remoto and emote ~= nil then
			if c._emoteAnim ~= emote then
				c._emoteAnim = emote
				c._emoteAnimInicio = os.clock()
				c._emoteFase = 0
			end
			c._emoteFase = (c._emoteFase or 0) + dt * clamp(c.velRemota or 1, 0, 3)
		else
			c._emoteAnim = nil
			c._emoteAnimInicio = nil
			c._emoteFase = nil
		end
		local kfRemoto = nil
		if c.remoto and emote ~= nil and kf == nil then
			local d = defaultEmotes[emote]
			if d and d.animado and d.frames and #d.frames > 0 then
				local agora = os.clock()
				local tempoAnim = c._emoteFase or (agora - (c._emoteAnimInicio or agora))
				if d.loop and d.duracao > 0 then
					tempoAnim = tempoAnim % d.duracao
				else
					tempoAnim = clamp(tempoAnim, 0, d.duracao)
				end
				kfRemoto = KAME.amostrar(d, tempoAnim)
			end
		end
		local P = emote and calcularPoseEmote(emote, t, false, kf or kfRemoto) or poseVazia()
		if c.remoto and (emote == nil or emote == "Apontar") then
			if c.pegar then
				local pg = c.pegar
				local function ang(alvo, lado)
					local d = alvo - Vector3.new(lado * 1.5, 0.5, 0)
					return math.atan2(d.X, -d.Z), math.atan2(d.Y, math.sqrt(d.X * d.X + d.Z * d.Z))
				end
				P = poseVazia()
				if pg.d then
					local yaw, pitch = ang(pg.ad, 1)
					P.wR = 1
					P.R = CFrame.Angles(0, -yaw, rad(90) + pitch)
				end
				if pg.e then
					local yaw, pitch = ang(pg.ae, -1)
					P.wL = 1
					P.L = CFrame.Angles(0, -yaw, -(rad(90) + pitch))
				end
			elseif c.aim then
				P = poseVazia()
				P.wR = 1
				P.R = CFrame.Angles(0, -c.aim.yaw, rad(90) + c.aim.pitch)
			end
		elseif c.remoto and emote == "Lapse Azul" and KAME.azulBracos then
			P = KAME.azulBracos(t, c.root, c) or P
		end
		if c.remoto and c.real and c.locoOn and not corpo and KAME.LOCO and (emote == nil or KAME.LOCO.mesclarComEmote) then
			locoRemoto(c, P, hum, root, dt)
		elseif c.locoEstado then
			c.locoEstado.nome = nil
		end
		local ident = CFrame.new()

		local andarBraco = CFrame.Angles(0, 0, -rad(40) * s)
		local andarPerna = CFrame.Angles(0, 0, rad(50) * s)

		local k = clamp(dt * 14, 0, 1)
		local cur = c.cur
		cur.R = cur.R:Lerp(P.wR > 0.01 and P.R or andarBraco, k)
		cur.L = cur.L:Lerp(P.wL > 0.01 and P.L or andarBraco, k)
		cur.N = cur.N:Lerp(P.wN > 0.01 and P.N or ident, k)
		cur.B = cur.B:Lerp(P.wB > 0.01 and P.B or ident, k)
		cur.PR = cur.PR:Lerp(P.wP > 0.01 and P.PR or andarPerna, k)
		cur.PL = cur.PL:Lerp(P.wP > 0.01 and P.PL or andarPerna, k)

		local j = c.joints
		if j.rs then j.rs.Transform = cur.R end
		if j.ls then j.ls.Transform = cur.L end
		if j.neck then j.neck.Transform = cur.N end
		if j.root then j.root.Transform = cur.B end
		if j.rh then j.rh.Transform = cur.PR end
		if j.lh then j.lh.Transform = cur.PL end
		c.wAtivo = {
			rs = P.wR > 0.01, ls = P.wL > 0.01, neck = P.wN > 0.01,
			root = P.wB > 0.01, rh = P.wP > 0.01, lh = P.wP > 0.01,
		}

		local kd = clamp(dt * 15, 0, 1)
		local defE = kf or kfRemoto or (emote and defaultEmotes[emote])
		for _, art in ipairs(c.dedos) do
			local alvoB, alvoP, ext = 0, 0, nil
			local frameAtual = kf or kfRemoto
			local livre = emote and bracoLivre(emote, art.ehDireito, frameAtual)
			local pp = (not livre) and defE and (art.ehDireito and defE.palmaDir or defE.palmaEsq)
			if pp then
				art.palmaWeld.C0 = CFrame.new(0, -1.0, 0) * CFrame.Angles(rad(pp.x), rad(pp.y), rad(pp.z))
			else
				art.palmaWeld.C0 = CFrame.new(0, -1.0, 0)
			end

			local livrePose = c.remoto and (emote == nil or emote == "Apontar")
			local modoPegar = livrePose and c.pegar and ((art.ehDireito and c.pegar.d) or (not art.ehDireito and c.pegar.e))
			local modoAponta = livrePose and (not c.pegar) and c.aim
			if art.trail then art.trail.Enabled = (modoAponta and true or false) end
			if modoPegar then
				if art.id == 1 then
					alvoB, alvoP = 12, 18
				elseif c.pegar.p then
					alvoB, alvoP = 18, 24
				else
					alvoB, alvoP = 28, 38
				end
			elseif modoAponta then
				if art.id == 2 and art.ehDireito then
					alvoB, alvoP = 0, 0
				else
					alvoB, alvoP = 90, 90
				end
			elseif emote and not livre then
				local b, p = alvoDedosEmote(emote, art.id, art.ehDireito, frameAtual)
				alvoB, alvoP = b or 0, p or 0
				ext = extraDedoEmote(emote, art.id, art.ehDireito, frameAtual)
			elseif noAr then
				alvoB, alvoP = -15, -10
			elseif vel > 18 then
				alvoB = 45 + sin(t * 15) * 5
				alvoP = 50 + cos(t * 15) * 5
			elseif vel > 0.5 then
				local curva = (art.id == 1) and 5 or (art.id * 4)
				local atraso = art.id * 0.25
				alvoB = curva + sin(t * 10 - atraso) * 12
				alvoP = (curva * 0.8) + cos(t * 10 - atraso) * 10
			else
				local curva = (art.id == 1) and 3 or (art.id * 3)
				local atraso = art.id * 0.3
				alvoB = curva + sin(t * 2 - atraso) * 3
				alvoP = (curva * 0.8) + cos(t * 2 - atraso) * 2
			end

			art.ab = art.ab + (alvoB - art.ab) * kd
			art.ap = art.ap + (alvoP - art.ap) * kd

			local baseCF, pontaCF, pivotCF = calcFingerCFrames(art.id, art.ehDireito, art.ab, art.ap, 0, ext)
			art.baseWeld.C0 = baseCF
			art.pontaWeld.C0 = pontaCF
			if art.juntaWeld then
				local cf1, s1, cf2, s2 = calcJuntaCFrames(art.id, art.ehDireito, art.ap, pivotCF)
				art.juntaWeld[1].Part1.Size, art.juntaWeld[1].C0 = s1, cf1
				art.juntaWeld[2].Part1.Size, art.juntaWeld[2].C0 = s2, cf2
			end
		end
	end

	function api.trocarDefRemota(c)
		local nome = c.emote
		if not (c.remoto and nome and c.defRemota and c.defRemotaNome == nome) then return nil end
		local orig = defaultEmotes[nome]
		defaultEmotes[nome] = c.defRemota
		return function() defaultEmotes[nome] = orig end
	end

	function api.garantirKame(c)
		if c.kame then return c.kame end
		local pf = Instance.new("Folder")
		pf.Name = "KameFX" .. c.id
		pf.Parent = pasta
		c.kameFolder = pf
		c.kame = KAME.criar({
			character = c.model, rootPart = c.root, rightArm = c.bracoD, leftArm = c.bracoE,
			folder = pf, partesMao = c.dedos, ehLocal = false,
			filtro = function() return { c.model, pf, pasta, LocalPlayer.Character } end,
		})
		return c.kame
	end

	function api.victoryClone(c, agora)
		local VC = KAME.victory
		if c.emote == "Victoryy" then
			if c.victoryUltimo ~= "Victoryy" then
				c.victoryInicio = agora
				c.victoryDisparou = false
			end
			local dV = defaultEmotes["Victoryy"]
			local kfV = dV and dV.frames and dV.frames[VC.keyframe]
			if not c.victoryDisparou and (agora - c.victoryInicio) >= ((kfV and kfV.t) or 0.5) then
				c.victoryDisparou = true
				local k = api.garantirKame(c)
				local snd = Instance.new("Sound")
				snd.Name = "SomVictoryy"
				snd.SoundId = VC.somId
				snd.Volume = VC.volume
				snd.RollOffMode = Enum.RollOffMode.InverseTapered
				snd.MaxDistance = 120
				snd.Parent = c.root
				snd:Play()
				game:GetService("Debris"):AddItem(snd, 10)
				k.fala.dizer(VC.texto, VC.emocao, VC.intensidade, VC.leitura)
			end
		else
			if c.victoryUltimo == "Victoryy" and c.kame then c.kame.fala.parar() end
			c.victoryDisparou = false
		end
		c.victoryUltimo = c.emote
	end

	conexoes[#conexoes + 1] = RunService.RenderStepped:Connect(function(dt)
		local t = tick()
		local agora = os.clock()
		for i = #clones, 1, -1 do
			local c = clones[i]
			if not (c.model and c.model.Parent and c.root.Parent) then
				limparKame(c)
				table.remove(clones, i)
				avisar()
			else
				local restaurarDef = api.trocarDefRemota(c)
				local ok, err = pcall(kameClone, c, dt)
				if not ok then warn("[Clone] Kamehameha:", err) end
				if c.remoto then
					ok, err = pcall(api.victoryClone, c, agora)
					if not ok then warn("[Clone] Victoryy:", err) end
				else
					ok, err = pcall(ia, c, dt, agora)
					if not ok then warn("[Clone] IA:", err) end
				end
				ok, err = pcall(animar, c, dt, t)
				if not ok then warn("[Clone] animação:", err) end
				if restaurarDef then restaurarDef() end
			end
		end
	end)

	conexoes[#conexoes + 1] = RunService.Stepped:Connect(function()
		for _, c in ipairs(clones) do
			if c.real and c.remoto and c.wAtivo and c.emote ~= nil and c.cur and c.joints then
				local j, w, cur = c.joints, c.wAtivo, c.cur
				pcall(function()
					if w.rs and j.rs then j.rs.Transform = cur.R end
					if w.ls and j.ls then j.ls.Transform = cur.L end
					if w.neck and j.neck then j.neck.Transform = cur.N end
					if w.root and j.root then j.root.Transform = cur.B end
					if w.rh and j.rh then j.rh.Transform = cur.PR end
					if w.lh and j.lh then j.lh.Transform = cur.PL end
				end)
			end
		end
	end)

	conexoes[#conexoes + 1] = LocalPlayer.CharacterAdded:Connect(function()
		task.wait(1.2)
		for _, c in ipairs(clones) do
			if c.model.Parent and not c.real then semColisao(c) end
		end
	end)

	function api.destruir()
		for _, cn in ipairs(conexoes) do cn:Disconnect() end
		table.clear(conexoes)
		for _, c in ipairs(clones) do
			if c.real then limparReal(c) else limparKame(c) end
		end
		table.clear(clones)
		if pasta then pasta:Destroy() end
	end

	return api
end)()

do
	local DU = { clone = nil, previa = nil, removerEm = nil }
	KAME.DUPLA = DU
	local PREVIA = "__DuplaPrev"
	local PADRAO = { dist = 3, lado = 0, altura = 0, giro = 180 }

	defaultEmotes[PREVIA] = {
		animado = true, duracao = 1, loop = true,
		usa = { bracoDir = true, bracoEsq = true, cabeca = true, torso = true, pernas = true },
	}
	EMOTES_IMOVEIS[PREVIA] = true

	for nome, d in pairs(defaultEmotes) do
		if type(d) == "table" and type(d.dupla) == "table" and d.dupla.parceiro then
			EMOTES_TOGGLE[nome] = true
			if d.dupla.imovel ~= false then EMOTES_IMOVEIS[nome] = true end
			if d.dupla.toque == true then EMOTES_TOGGLE[d.dupla.parceiro] = true end
			local p = defaultEmotes[d.dupla.parceiro]
			if type(p) == "table" then
				if not EMOTE_POR_NOME[d.dupla.parceiro] then p.parceiroDe = nome end
				EMOTES_IMOVEIS[d.dupla.parceiro] = true
			end
		end
	end

	local function cs() return _G.__ClonesHands end

	function DU.cfRelativo(cfg)
		local c = cfg or PADRAO
		return CFrame.new(c.lado or PADRAO.lado, c.altura or PADRAO.altura, -(c.dist or PADRAO.dist))
			* CFrame.Angles(0, rad(c.giro or PADRAO.giro), 0)
	end

	function DU.poseParaFrame(p, usa)
		local function dedos(h)
			local o = {}
			for i = 1, 5 do o[i] = copiaDedo(h.dedos[i]) end
			return o
		end
		local D, E = p.direita, p.esquerda
		return {
			dir = copiaProfunda(D.braco), palmaDir = copiaProfunda(D.palma), dedosDir = dedos(D), afastDir = D.afastamento or 0,
			esq = copiaProfunda(E.braco), palmaEsq = copiaProfunda(E.palma), dedosEsq = dedos(E), afastEsq = E.afastamento or 0,
			cabeca = copiaProfunda(p.cabeca), torso = copiaProfunda(p.torso),
			pernaDir = copiaProfunda(p.pernaDir), pernaEsq = copiaProfunda(p.pernaEsq),
			usa = USA.norm(usa) or USA.norm({}),
		}
	end

	function DU.removerAgora()
		local api = cs()
		local c = DU.clone
		if c and api and api.remover then pcall(api.remover, c.id) end
		DU.clone = nil
		DU.removerEm = nil
	end

	local NOMES_CORPO = { "HumanoidRootPart", "Torso", "Head", "Left Leg", "Right Leg", "Left Arm", "Right Arm" }

	-- boneco da dupla não pode colidir com NENHUMA parte do meu corpo (inclui os braços do boneco)
	local function semColisaoBoneco(c)
		local meu = LocalPlayer.Character
		if not (c and c.model and meu) then return end
		if c.dupNCC then
			for _, x in ipairs(c.dupNCC) do x:Destroy() end
		end
		c.dupNCC = {}
		c.dupNCCChar = meu
		for _, a in ipairs(NOMES_CORPO) do
			local pa = c.model:FindFirstChild(a)
			if pa and pa:IsA("BasePart") then
				for _, b in ipairs(NOMES_CORPO) do
					local pb = meu:FindFirstChild(b)
					if pb and pb:IsA("BasePart") then
						local n = Instance.new("NoCollisionConstraint")
						n.Part0, n.Part1 = pa, pb
						n.Parent = c.model
						c.dupNCC[#c.dupNCC + 1] = n
					end
				end
			end
		end
	end

	local function novoClone()
		local api = cs()
		if not (api and api.criar and api.todos) then return nil end
		if DU.proxTentativa and os.clock() < DU.proxTentativa then return nil end
		local ok = api.criar("")
		if not ok then
			DU.proxTentativa = os.clock() + 2
			return nil
		end
		local todos = api.todos()
		local c = todos[#todos]
		if c and not c.remoto then
			c.nome = "Parceiro"
			c.seguir = false
			c.root.Anchored = true
			semColisaoBoneco(c)
			return c
		end
		return nil
	end

	local function desejado()
		if DU.previa then
			if DU.previa.valida and not DU.previa.valida() then
				DU.previa = nil
			else
				return DU.previa.emote or PREVIA, DU.previa.cfg, DU.previa.inverso, (DU.previa.frameVivo and DU.previa.frameVivo()) or DU.previa.frame, DU.previa.baixo
			end
		end
		if KAME.editorAnimAberto and KAME.editorAnimAberto() then return nil end
		return nil
	end

	RunService.RenderStepped:Connect(function()
		local api = cs()
		local ch = LocalPlayer.Character
		local raiz = ch and ch:FindFirstChild("HumanoidRootPart")
		if not (api and raiz) then return end
		local c = DU.clone
		if c and not (c.model and c.model.Parent) then
			DU.clone = nil
			c = nil
		end
		local emote, cfg, inverso, frame, baixo = desejado()
		if emote then
			DU.removerEm = nil
			if not c then
				c = novoClone()
				DU.clone = c
			end
			if c then
				if c.dupNCCChar ~= ch then semColisaoBoneco(c) end
				if c.emote ~= emote then api.setEmote(c.id, emote) end
				c.duplaFrame = frame
				local rel = DU.cfRelativo(cfg)
				if inverso then rel = rel:Inverse() end
				local alvoCF = raiz.CFrame * rel
				local rp = RaycastParams.new()
				rp.FilterType = Enum.RaycastFilterType.Exclude
				rp.FilterDescendantsInstances = { ch, c.model }
				local hit = workspace:Raycast(alvoCF.Position + Vector3.new(0, 6, 0), Vector3.new(0, -60, 0), rp)
				if hit then
					local hip = baixo or (ch:GetAttribute("OriginalHipHeight") or 0)
					local alt = (cfg and cfg.altura or 0) * (inverso and -1 or 1)
					local y = hit.Position.Y + 3 + hip + alt
					alvoCF = CFrame.new(alvoCF.Position.X, y, alvoCF.Position.Z) * alvoCF.Rotation
				end
				c.root.CFrame = alvoCF
				c.root.AssemblyLinearVelocity = Vector3.zero
				c.root.AssemblyAngularVelocity = Vector3.zero
			end
		elseif c then
			if c.emote ~= nil then api.setEmote(c.id, nil) end
			c.duplaFrame = nil
			local editando = KAME.editorAnimAberto and KAME.editorAnimAberto()
			DU.removerEm = editando and os.clock() or (DU.removerEm or (os.clock() + 1.5))
			if os.clock() >= DU.removerEm then
				api.remover(c.id)
				DU.clone = nil
				DU.removerEm = nil
			end
		end
	end)

	-- Posição do torso (px/py/pz) desloca o Torso em relação ao HRP; se ele entrar no chão ou no outro boneco,
	-- a física empurra e o corpo gira no ar. Em poses baixas (Gatinho) e no boneco da dupla, as partes não colidem.
	local PARTES_CORPO = { "Torso", "Head", "Left Leg", "Right Leg", "Left Arm", "Right Arm", "HumanoidRootPart" }
	local PADRAO_COLISAO = { Torso = true, Head = true, ["Left Leg"] = true, ["Right Leg"] = true }
	local semColisaoLigado = false
	RunService.Stepped:Connect(function()
		local ch = LocalPlayer.Character
		if ch then
			local alvo = currentEmote
			if freezeEmote and currentEmote ~= nil and KAME.nomeCorpoEditor then
				local okc, nc = pcall(KAME.nomeCorpoEditor)
				if okc and type(nc) == "string" then alvo = nc end
			end
			local ligar = alvo ~= nil and EMOTES_BAIXOS[alvo] ~= nil
			if ligar then
				semColisaoLigado = true
				for _, nome in ipairs(PARTES_CORPO) do
					local pt = ch:FindFirstChild(nome)
					if pt and pt:IsA("BasePart") and pt.CanCollide then pt.CanCollide = false end
				end
				local rt = ch:FindFirstChild("HumanoidRootPart")
				if rt and freezeEmote then rt.AssemblyAngularVelocity = Vector3.zero end
			elseif semColisaoLigado then
				semColisaoLigado = false
				for nome in pairs(PADRAO_COLISAO) do
					local pt = ch:FindFirstChild(nome)
					if pt and pt:IsA("BasePart") then pt.CanCollide = true end
				end
			end
		end
		local bc = DU.clone
		if bc and bc.model and bc.model.Parent then
			for _, nome in ipairs(PARTES_CORPO) do
				local pt = bc.model:FindFirstChild(nome)
				if pt and pt:IsA("BasePart") and pt.CanCollide then pt.CanCollide = false end
			end
		end
	end)
end

local function limparMaos()
	Pegar.soltar()
	ItensEmote.real.limpar()
	if loopConnectionRender then loopConnectionRender:Disconnect(); loopConnectionRender = nil end
	if loopConnectionStepped then loopConnectionStepped:Disconnect(); loopConnectionStepped = nil end
	local antigo = workspace:FindFirstChild("DynamicFingersFolder")
	if antigo then antigo:Destroy() end
end

local function calcularEspessuraCabo(tool)
	local handle = tool:FindFirstChild("Handle") or tool:FindFirstChildOfClass("MeshPart") or tool:FindFirstChildOfClass("Part")
	if handle then
		return 90 - clamp(math.min(handle.Size.X, handle.Size.Z) * 35, 10, 60)
	end
	return 75
end

local function tweenValue(current, target, factor)
	return current + (target - current) * factor
end

local function criarMaoDinamica(character)
	do
		local ponte = _G.__DedosRagdoll
		if ponte and ponte.desligar then pcall(ponte.desligar) end
	end
	limparMaos()

	local rightArm = character:WaitForChild("Right Arm", 2)
	local leftArm = character:WaitForChild("Left Arm", 2)
	local torso = character:WaitForChild("Torso", 2)
	local humanoid = character:WaitForChild("Humanoid", 2)
	local rootPart = character:WaitForChild("HumanoidRootPart", 2)

	if not rightArm or not leftArm or not humanoid or not rootPart or not torso then return end

	local folder = Instance.new("Folder")
	folder.Name = "DynamicFingersFolder"
	folder.Parent = workspace

	local partesMao = {}

	local function criarPeca(tamanho, membro, isPalma)
		local p = pecaDoMembro(membro, tamanho, isPalma)
		p.Anchored = false
		p.CanCollide = false
		p.CanQuery = false
		p.Massless = true
		p.Parent = folder
		return p
	end

	local function criarWeld(part0, peca, c0)
		local w = Instance.new("Weld")
		w.Part0 = part0
		w.Part1 = peca
		w.C0 = c0 or CFrame.new()
		w.Parent = peca
		return w
	end

	local function montarMaoBruta(membro, ehDireito)
		local palma = criarPeca(PALMA_SIZE, membro, true)
		local palmaWeld = criarWeld(membro, palma, CFrame.new(0, -1.0, 0))

		for id = 1, 5 do
			local c = CONFIG_DEDOS[id]
			local dedoBase = criarPeca(c.tampBase, membro, false)
			local dedoPonta = criarPeca(c.tampPonta, membro, false)

			local baseWeld = criarWeld(palma, dedoBase)
			local pontaWeld = criarWeld(palma, dedoPonta)

			local junta, juntaWeld = nil, nil
			if JUNTA_ATIVA then
				junta = juntaDoMembro(membro)
				juntaWeld = {}
				for i, cunha in ipairs(junta) do
					cunha.Anchored = false
					cunha.CanCollide = false
					cunha.CanQuery = false
					cunha.CanTouch = false
					cunha.Massless = true
					cunha.Parent = folder
					juntaWeld[i] = criarWeld(palma, cunha)
				end
			end

			local trail = nil
			if ehDireito and id == 2 then
				local a0 = Instance.new("Attachment", dedoPonta)
				a0.Position = Vector3.new(0, c.tampPonta.Y / 2, 0)
				local a1 = Instance.new("Attachment", dedoPonta)
				a1.Position = Vector3.new(0, -c.tampPonta.Y / 2, 0)

				trail = Instance.new("Trail", dedoPonta)
				trail.Attachment0 = a0
				trail.Attachment1 = a1
				trail.Color = ColorSequence.new(Color3.fromRGB(150, 150, 150))
				trail.Transparency = NumberSequence.new(0.5, 1)
				trail.Lifetime = 0.25
				trail.Enabled = false
			end

			table.insert(partesMao, {
				pBase = dedoBase, pPonta = dedoPonta,
				baseWeld = baseWeld, pontaWeld = pontaWeld, juntaWeld = juntaWeld,
				palmaWeld = palmaWeld, palma = palma,
				trail = trail, braco = membro,
				angBase = 0, angPonta = 0,
				id = id, ehDireito = ehDireito,
				origTamanhoPonta = c.tampPonta,
			})
		end
	end

	montarMaoBruta(rightArm, true)
	montarMaoBruta(leftArm, false)

	local DEDOS_RAGDOLL = {
		ativo = true,
		colidirPonta = true,
		densidade = 3,
		amortecimento = 6,
		limBase = { -25, 100 },
		limPonta = { -10, 115 },
	}

	local dedosRagdollAtivo = false
	local ragdollDedosConn = nil
	local ragdollDedosCriados = {}

	local function limitesDobradica(cur, amin, amax, dir)
		local a, b = amin * dir, amax * dir

		local lo = math.min(a, b, cur)
		local hi = math.max(a, b, cur)
		return clamp(lo, -180, 180), clamp(hi, -180, 180)
	end

	local function ragdollDedosDesligar()
		if not dedosRagdollAtivo then return end
		dedosRagdollAtivo = false
		if ragdollDedosConn then ragdollDedosConn:Disconnect(); ragdollDedosConn = nil end

		for _, inst in ipairs(ragdollDedosCriados) do
			if inst and inst.Parent then inst:Destroy() end
		end
		table.clear(ragdollDedosCriados)

		for _, art in ipairs(partesMao) do
			if art.baseWeld and art.baseWeld.Parent then art.baseWeld.Enabled = true end
			if art.pontaWeld and art.pontaWeld.Parent then art.pontaWeld.Enabled = true end
			if art.juntaWeld then
				for _, w in ipairs(art.juntaWeld) do
					if w.Parent and art.palma and art.palma.Parent then w.Part0 = art.palma end
				end
			end
			for _, p in ipairs({ art.pBase, art.pPonta }) do
				if p and p.Parent then
					p.CanCollide = false
					p.Massless = true
					p.CustomPhysicalProperties = nil
				end
			end
			if art.pPonta and art.pPonta.Parent then art.pPonta.Size = art.origTamanhoPonta end
		end
	end

	local function ragdollDedosLigar()
		if dedosRagdollAtivo or not DEDOS_RAGDOLL.ativo then return end
		dedosRagdollAtivo = true

		local HO = CFrame.fromMatrix(Vector3.zero, Vector3.zAxis, Vector3.yAxis)

		local function novoAttachment(parte, cf)
			local a = Instance.new("Attachment")
			a.Name = "RagDedoAtt"
			a.CFrame = cf
			a.Parent = parte
			table.insert(ragdollDedosCriados, a)
			return a
		end

		local function novaDobradica(a0, a1, lo, hi, pai)
			local h = Instance.new("HingeConstraint")
			h.Name = "RagDedoHinge"
			h.Attachment0 = a0
			h.Attachment1 = a1
			h.LimitsEnabled = true
			h.LowerAngle = lo
			h.UpperAngle = hi
			h.Restitution = 0
			h.Parent = pai
			table.insert(ragdollDedosCriados, h)
			return h
		end

		for _, art in ipairs(partesMao) do
			if not (art.braco and art.braco.Parent and art.palma and art.palma.Parent) then continue end

			local l = (art.ehDireito and CONFIG_POS.Direita or CONFIG_POS.Esquerda)[art.id]
			local c = CONFIG_DEDOS[art.id]
			local dir = l.dir
			local hb, hp = c.tampBase.Y, c.tampPonta.Y
			local pBase, pPonta, palma = art.pBase, art.pPonta, art.palma
			art.ragDir, art.ragHb = dir, hb

			pPonta.Size = art.origTamanhoPonta

			local curBase = art.angBase * dir
			local curPonta = art.angPonta * dir

			local K = art.baseWeld.C0 * CFrame.new(0, hb / 2, 0)
			local Ks = K * CFrame.Angles(0, 0, -rad(curBase))

			art.baseWeld.Enabled = false
			art.pontaWeld.Enabled = false
			pPonta.CFrame = pBase.CFrame
				* CFrame.new(0, -hb / 2, 0)
				* CFrame.Angles(0, 0, rad(curPonta))
				* CFrame.new(0, -hp / 2, 0)

			for _, p in ipairs({ pBase, pPonta }) do
				p.Massless = false
				p.CustomPhysicalProperties = PhysicalProperties.new(DEDOS_RAGDOLL.densidade, 0.8, 0, 1, 1)
			end
			pPonta.CanCollide = DEDOS_RAGDOLL.colidirPonta

			local lo1, hi1 = limitesDobradica(curBase, DEDOS_RAGDOLL.limBase[1], DEDOS_RAGDOLL.limBase[2], dir)
			local a0 = novoAttachment(palma, Ks * HO)
			local a1 = novoAttachment(pBase, CFrame.new(0, hb / 2, 0) * HO)
			novaDobradica(a0, a1, lo1, hi1, pBase)

			local lo2, hi2 = limitesDobradica(curPonta, DEDOS_RAGDOLL.limPonta[1], DEDOS_RAGDOLL.limPonta[2], dir)
			local a2 = novoAttachment(pBase, CFrame.new(0, -hb / 2, 0) * HO)
			local a3 = novoAttachment(pPonta, CFrame.new(0, hp / 2, 0) * HO)
			novaDobradica(a2, a3, lo2, hi2, pPonta)

			if art.juntaWeld then
				for _, w in ipairs(art.juntaWeld) do w.Part0 = pBase end
			end

			local v, w = palma.AssemblyLinearVelocity, palma.AssemblyAngularVelocity
			pBase.AssemblyLinearVelocity, pPonta.AssemblyLinearVelocity = v, v
			pBase.AssemblyAngularVelocity, pPonta.AssemblyAngularVelocity = w, w
		end

		if DEDOS_RAGDOLL.colidirPonta then
			local outros, vistos = {}, {}
			for _, d in ipairs(character:GetDescendants()) do
				if d:IsA("BasePart") then table.insert(outros, d); vistos[d] = true end
			end
			for _, art in ipairs(partesMao) do
				for _, p in ipairs({ art.pBase, art.pPonta, art.palma }) do
					if p and not vistos[p] then table.insert(outros, p); vistos[p] = true end
				end
			end
			for _, art in ipairs(partesMao) do
				if art.pPonta and art.pPonta.Parent then
					for _, q in ipairs(outros) do
						if q ~= art.pPonta then
							local nc = Instance.new("NoCollisionConstraint")
							nc.Name = "RagDedoNoCollide"
							nc.Part0, nc.Part1 = art.pPonta, q
							nc.Parent = art.pPonta
							table.insert(ragdollDedosCriados, nc)
						end
					end
				end
			end
		end

		ragdollDedosConn = RunService.Heartbeat:Connect(function(dt)
			if not folder.Parent or not dedosRagdollAtivo then
				if ragdollDedosConn then ragdollDedosConn:Disconnect(); ragdollDedosConn = nil end
				return
			end
			local f = math.max(0, 1 - DEDOS_RAGDOLL.amortecimento * dt)
			for _, art in ipairs(partesMao) do
				local pBase, pPonta = art.pBase, art.pPonta
				if pBase and pPonta and pBase.Parent and pPonta.Parent then
					pBase.AssemblyAngularVelocity = pBase.AssemblyAngularVelocity * f
					pPonta.AssemblyAngularVelocity = pPonta.AssemblyAngularVelocity * f

					if art.juntaWeld and art.ragDir then
						local rel = pBase.CFrame:ToObjectSpace(pPonta.CFrame)
						local th = math.deg(math.atan2(rel.RightVector.Y, rel.RightVector.X))
						local cf1, s1, cf2, s2 = calcJuntaCFrames(
							art.id, art.ehDireito, th * art.ragDir, CFrame.new(0, -art.ragHb / 2, 0)
						)
						art.juntaWeld[1].Part1.Size, art.juntaWeld[1].C0 = s1, cf1
						art.juntaWeld[2].Part1.Size, art.juntaWeld[2].C0 = s2, cf2
					end
				end
			end
		end)
	end

	_G.__DedosRagdoll = { ligar = ragdollDedosLigar, desligar = ragdollDedosDesligar }

	local rightShoulder = torso:FindFirstChild("Right Shoulder")
	local leftShoulder = torso:FindFirstChild("Left Shoulder")
	local neck = torso:FindFirstChild("Neck")
	local rightHip = torso:FindFirstChild("Right Hip")
	local leftHip = torso:FindFirstChild("Left Hip")
	local rootJoint = rootPart:FindFirstChild("RootJoint")

	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.FilterDescendantsInstances = { character, folder }

	local atualTargetRight, atualTargetLeft = CFrame.new(), CFrame.new()
	local atualTargetNeck, atualTargetRoot = CFrame.new(), CFrame.new()
	local atualTargetHipR, atualTargetHipL = CFrame.new(), CFrame.new()

	loopConnectionStepped = RunService.Stepped:Connect(function(_, dt)
		if not character or humanoid.Health <= 0 then return end

		local pesoD = molaBracoDireito:update(dt)
		local pesoE = molaBracoEsquerdo:update(dt)
		local pesoC = molaCabeca:update(dt)
		local pesoB = molaCorpo:update(dt)
		local pesoP = molaPernas:update(dt)

		if rightShoulder and math.abs(pesoD) > 0.001 then
			rightShoulder.Transform = rightShoulder.Transform:Lerp(atualTargetRight, clamp(pesoD, 0, 1.5))
		end
		if leftShoulder and math.abs(pesoE) > 0.001 then
			leftShoulder.Transform = leftShoulder.Transform:Lerp(atualTargetLeft, clamp(pesoE, 0, 1.5))
		end
		if neck and math.abs(pesoC) > 0.001 then
			neck.Transform = neck.Transform:Lerp(atualTargetNeck, clamp(pesoC, 0, 1.5))
		end
		if rootJoint and math.abs(pesoB) > 0.001 then
			rootJoint.Transform = rootJoint.Transform:Lerp(atualTargetRoot, clamp(pesoB, 0, 1.5))
		end
		if math.abs(pesoP) > 0.001 then
			if rightHip then rightHip.Transform = rightHip.Transform:Lerp(atualTargetHipR, clamp(pesoP, 0, 1.5)) end
			if leftHip then leftHip.Transform = leftHip.Transform:Lerp(atualTargetHipL, clamp(pesoP, 0, 1.5)) end
		end
	end)

	local dormirFX = nil

	local function dormirLigar()
		if dormirFX and dormirFX.pasta.Parent then return end

		local pasta = Instance.new("Folder")
		pasta.Name = "DormirFX"
		pasta.Parent = folder

		local function peca(nome)
			local p = Instance.new("Part")
			p.Name = nome
			p.Anchored = true
			p.CanCollide = false
			p.CanQuery = false
			p.CanTouch = false
			p.CastShadow = false
			p.Massless = true
			p.Parent = pasta
			return p
		end

		local ancora = peca("ZzzAncora")
		ancora.Size = Vector3.new(0.2, 0.2, 0.2)
		ancora.Transparency = 1

		local zs = {}
		for i = 1, DORMIR.zzzQtd do
			local bb = Instance.new("BillboardGui")
			bb.Name = "Z" .. i
			bb.Adornee = ancora
			bb.Size = UDim2.fromScale(0.5, 0.5)
			bb.LightInfluence = 0
			bb.AlwaysOnTop = false
			bb.MaxDistance = 120
			bb.Parent = ancora

			local lbl = Instance.new("TextLabel")
			lbl.BackgroundTransparency = 1
			lbl.Size = UDim2.fromScale(1, 1)
			lbl.AnchorPoint = Vector2.new(0.5, 0.5)
			lbl.Position = UDim2.fromScale(0.5, 0.5)
			lbl.Text = "Z"
			lbl.Font = Enum.Font.FredokaOne
			lbl.TextScaled = true
			lbl.TextColor3 = DORMIR.zzzCor
			lbl.TextStrokeColor3 = DORMIR.zzzContorno
			lbl.TextStrokeTransparency = 0.2
			lbl.TextTransparency = 1
			lbl.Parent = bb

			zs[i] = { bb = bb, lbl = lbl }
		end

		dormirFX = { pasta = pasta, ancora = ancora, zs = zs }
	end

	local function dormirDesligar()
		if dormirFX then
			dormirFX.pasta:Destroy()
			dormirFX = nil
		end
	end

	local function dormirAtualizar(tempo)
		local fx = dormirFX
		local head = character:FindFirstChild("Head")
		if not fx or not head then return end

		local up = torso.CFrame.UpVector
		local dir = Vector3.new(up.X, 0, up.Z)
		if dir.Magnitude < 0.3 then
			local l = rootPart.CFrame.LookVector
			dir = Vector3.new(l.X, 0, l.Z)
		end
		if dir.Magnitude < 0.001 then dir = Vector3.new(0, 0, -1) end
		dir = dir.Unit
		local right = dir:Cross(Vector3.yAxis)
		local hp = head.Position

		local origem = hp + Vector3.yAxis * 0.9 + dir * 0.2
		fx.ancora.CFrame = CFrame.new(origem)
		local n = #fx.zs
		for i, z in ipairs(fx.zs) do
			local fase = (tempo / DORMIR.zzzTempo + (i - 1) / n) % 1
			local sobe = fase * DORMIR.zzzAltura
			local lado = sin(fase * 6.28 * 1.5 + i * 1.7) * 0.35 + fase * 0.9
			z.bb.StudsOffsetWorldSpace = Vector3.yAxis * sobe + right * lado + dir * (fase * 0.4)
			local tam = 0.5 + (DORMIR.zzzTamanho - 0.5) * fase
			z.bb.Size = UDim2.fromScale(tam, tam)
			z.lbl.Rotation = sin(fase * 6.28 * 2 + i) * 12
			local a = clamp(fase / 0.15, 0, 1) * clamp((1 - fase) / 0.35, 0, 1)
			z.lbl.TextTransparency = 1 - a
			z.lbl.TextStrokeTransparency = 1 - a * 0.8
		end
	end

	local relaxFX = nil
	local relaxRayParams = RaycastParams.new()
	relaxRayParams.FilterType = Enum.RaycastFilterType.Exclude
	relaxRayParams.FilterDescendantsInstances = { character, folder }

	local function relaxLigar()
		if relaxFX and relaxFX.pasta.Parent then return end

		local pasta = Instance.new("Folder")
		pasta.Name = "RelaxFX"
		pasta.Parent = folder

		local ancora = Instance.new("Part")
		ancora.Name = "RelaxAncora"
		ancora.Anchored = true
		ancora.CanCollide = false
		ancora.CanQuery = false
		ancora.CanTouch = false
		ancora.CastShadow = false
		ancora.Massless = true
		ancora.Size = Vector3.new(0.25, 0.25, 0.25)
		ancora.Transparency = 1
		ancora.Parent = pasta

		local att = Instance.new("Attachment")
		att.Name = "RelaxAtt"

		att.CFrame = CFrame.Angles(rad(90), 0, 0)
		att.Parent = ancora

		local tr0 = RELAX.transparencia
		local function criarEmitter(nome, sizeSeq, speedRange, spread)
			local pe = Instance.new("ParticleEmitter")
			pe.Name = nome
			pe.Texture = RELAX.texturaParticula
			pe.Color = ColorSequence.new(RELAX.cor)
			pe.Size = sizeSeq
			pe.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, tr0),
				NumberSequenceKeypoint.new(0.45, tr0 + 0.15),
				NumberSequenceKeypoint.new(1, 1),
			})
			pe.Lifetime = RELAX.lifetime
			pe.Speed = speedRange
			pe.SpreadAngle = Vector2.new(spread, spread)

			pe.Acceleration = Vector3.new(0, -22, 0)
			pe.Drag = 0.8
			pe.Rate = 0
			pe.Rotation = NumberRange.new(0, 360)
			pe.RotSpeed = NumberRange.new(-60, 60)
			pe.LightEmission = 0.2
			pe.LightInfluence = 0.12
			pe.EmissionDirection = Enum.NormalId.Front
			pe.Enabled = true
			pe.Parent = att
			return pe
		end

		local pe = criarEmitter(
			"Relax",
			RELAX.partSize,
			RELAX.speed,
			RELAX.spread
		)
		local pe2 = criarEmitter(
			"Relax2",
			NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.1),
				NumberSequenceKeypoint.new(0.5, 0.16),
				NumberSequenceKeypoint.new(1, 0.04),
			}),
			NumberRange.new(0.5, 1.6),
			8
		)

		local pocasPasta = Instance.new("Folder")
		pocasPasta.Name = "Pocas"
		pocasPasta.Parent = pasta

		relaxFX = {
			pasta = pasta,
			ancora = ancora,
			pe = pe,
			pe2 = pe2,
			pocas = pocasPasta,
			pocasAtivas = {},
			acumPoca = 0,
		}
	end

	local function relaxDesligar()
		if relaxFX then
			relaxFX.pasta:Destroy()
			relaxFX = nil
		end
	end

	local function spawnPoca(hitPos, hitNormal, inten)
		local fx = relaxFX
		if not fx then return end

		while #fx.pocasAtivas >= RELAX.pocasMax do
			local antiga = table.remove(fx.pocasAtivas, 1)
			if antiga and antiga.Parent then antiga:Destroy() end
		end

		local tam = RELAX.pocaTamanhoMin + (RELAX.pocaTamanhoMax - RELAX.pocaTamanhoMin) * (0.35 + 0.65 * inten)
		tam = tam * (0.85 + math.random() * 0.3)

		local poca = Instance.new("Part")
		poca.Name = "Poca"
		poca.Anchored = true
		poca.CanCollide = false
		poca.CanQuery = false
		poca.CanTouch = false
		poca.CastShadow = false
		poca.Massless = true
		poca.Material = Enum.Material.SmoothPlastic
		poca.Color = Color3.fromRGB(255, 252, 248)
		poca.Transparency = 1
		poca.Size = Vector3.new(tam, 0.04, tam)

		local up = hitNormal.Magnitude > 0.01 and hitNormal.Unit or Vector3.yAxis
		local cf = CFrame.lookAt(hitPos + up * 0.025, hitPos + up * 0.025 + up)

		poca.CFrame = cf * CFrame.Angles(rad(-90), rad(math.random() * 360), 0)
		poca.Parent = fx.pocas

		local trBase = RELAX.transparencia
		local decal = Instance.new("Decal")
		decal.Name = "Textura"
		decal.Face = Enum.NormalId.Top
		decal.Texture = RELAX.texturaChao
		decal.Transparency = trBase
		decal.Parent = poca

		table.insert(fx.pocasAtivas, poca)

		local dur = RELAX.pocaDuracao * (0.85 + math.random() * 0.3)
		task.spawn(function()
			local t0 = tick()
			while poca.Parent do
				local t = tick() - t0
				if t >= dur then break end
				local fade = clamp((t - dur * 0.55) / (dur * 0.45), 0, 1)
				decal.Transparency = trBase + (1 - trBase) * fade

				local s = 1 - 0.25 * fade
				poca.Size = Vector3.new(tam * s, 0.04, tam * s)
				task.wait(0.08)
			end
			if poca.Parent then poca:Destroy() end

			if fx.pocasAtivas then
				local i = table.find(fx.pocasAtivas, poca)
				if i then table.remove(fx.pocasAtivas, i) end
			end
		end)
	end

	local function relaxAtualizar(inten, dt)
		local fx = relaxFX
		if not fx then return end

		local torsoPart = character:FindFirstChild("Torso")
		if not torsoPart then return end

		local origem = torsoPart.CFrame * CFrame.new(0, -0.85, -0.55)
		fx.ancora.CFrame = origem

		local rate = RELAX.minRate + (RELAX.maxRate - RELAX.minRate) * inten
		fx.pe.Rate = rate
		fx.pe2.Rate = rate * 0.55

		local velExtra = 0.6 * inten
		fx.pe.Acceleration = Vector3.new(0, -22 - 6 * inten, 0)
		fx.pe.Speed = NumberRange.new(0.8 + velExtra * 0.3, 2.2 + velExtra)
		fx.pe2.Speed = NumberRange.new(0.5 + velExtra * 0.2, 1.6 + velExtra * 0.7)
		fx.pe.SpreadAngle = Vector2.new(RELAX.spread, RELAX.spread)
		fx.pe2.SpreadAngle = Vector2.new(8, 8)

		fx.acumPoca = (fx.acumPoca or 0) + (dt or 0.03)
		local intervalo = RELAX.pocaSpawnInterval / (0.4 + 0.6 * inten)
		if fx.acumPoca >= intervalo then
			fx.acumPoca = 0
			local look = torsoPart.CFrame.LookVector
			local right = torsoPart.CFrame.RightVector
			for _ = 1, (inten > 0.6 and 2 or 1) do
				local ox = (math.random() - 0.5) * 0.55
				local oz = -0.15 - math.random() * 0.45
				local origemRay = origem.Position + right * ox + look * oz + Vector3.yAxis * 0.15
				local hit = workspace:Raycast(origemRay, Vector3.new(0, -8, 0), relaxRayParams)
				if hit then
					spawnPoca(hit.Position, hit.Normal, inten)
				end
			end
		end
	end

	local imovelOrig = nil
	local corpoAplicado = false
	local function travarImovel(ligar)
		if ligar then
			if not imovelOrig then
				imovelOrig = {
					ws = humanoid.WalkSpeed, jp = humanoid.JumpPower,
					jh = humanoid.JumpHeight, ar = humanoid.AutoRotate,
				}
				humanoid.JumpPower = 0
				humanoid.JumpHeight = 0
				humanoid.AutoRotate = false
			end
			humanoid.WalkSpeed = 0
		elseif imovelOrig then
			humanoid.WalkSpeed = imovelOrig.ws
			humanoid.JumpPower = imovelOrig.jp
			humanoid.JumpHeight = imovelOrig.jh
			humanoid.AutoRotate = imovelOrig.ar
			imovelOrig = nil
		end
	end

	local velCtl = { orig = nil, aplic = nil }
	velCtl.aplicar = function(v)
		if v ~= nil then
			if velCtl.orig == nil then velCtl.orig = humanoid.WalkSpeed end
			velCtl.aplic = v
			humanoid.WalkSpeed = v
		elseif velCtl.orig ~= nil then
			if math.abs(humanoid.WalkSpeed - (velCtl.aplic or 0)) < 0.01 then humanoid.WalkSpeed = velCtl.orig end
			velCtl.orig, velCtl.aplic = nil, nil
		end
	end

	local kameFase, kameInicio, kameUltimoEmote = nil, 0, nil
	local kameFxFase, kameFxT = nil, 0
	local kame = KAME.criar({
		character = character, rootPart = rootPart, rightArm = rightArm, leftArm = leftArm,
		folder = folder, partesMao = partesMao, ehLocal = true,
	})
	local kameSomParar, kameSomTocar, kameSomAtualizar = kame.somParar, kame.somTocar, kame.somAtualizar
	local kameFala = kame.fala
	local kameVfxAtualizar, kameVfxDestruir = kame.vfxAtualizar, kame.vfxDestruir

	-- editando o BONECO: meu corpo mostra a pose do "Eu" (outro contexto) e o clone mostra a pose que está sendo editada
	local poseOutraEditor, usaOutraEditor = nil, nil
	loopConnectionRender = RunService.RenderStepped:Connect(function(dt)
		if not character or not character.Parent or humanoid.Health <= 0 then
			dormirDesligar()
			relaxDesligar()
			relaxTempo = 0
			relaxSoundPlayed = false
			travarImovel(false)
			kameSomParar(true)
			kameFala.parar()
			kameVfxDestruir()
			limparMaos(); return
		end

		if typingTimer > 0 then typingTimer -= dt else typingMode = false end

		if emoteTimer > 0 then
			emoteTimer -= dt
		else
			if currentEmote ~= nil then
				if EMOTES_CORPO[currentEmote] then
					limparAgachamentoBow(character)
				end
			end
			if not freezeEmote then
				currentEmote = nil
			end
		end

		local kameParado = false
		kameFxFase, kameFxT = nil, 0
		if currentEmote == "Kamehameha" and not freezeEmote and emoteTimer > 0 then
			if kameUltimoEmote ~= "Kamehameha" then kameInicio = os.clock() end
			local t = (os.clock() - kameInicio) % KAME.ciclo
			local fase = (t < KAME.tFase2) and 1 or ((t < KAME.tFase3) and 2 or 3)
			kameParado = (fase ~= 1)
			kameFxFase, kameFxT = fase, t
			if fase ~= kameFase then
				kameFase = fase
				kameFala.entrar(fase, t)
				if fase == 2 then
					kameSomTocar(KAME.somRecarga, os.clock() + (KAME.tFase3 - t))
				elseif fase == 3 then
					kameSomTocar(KAME.somDisparo, os.clock() + (KAME.ciclo - t))
				else
					kameSomParar()
				end
			end
		elseif kameFase ~= nil then
			kameFase = nil
			kameSomParar()
			kameFala.parar()
		end
		local victoryParado = false
		if currentEmote == "Victoryy" and not freezeEmote and emoteTimer > 0 then
			local dV = defaultEmotes["Victoryy"]
			local VC = KAME.victory
			if kameUltimoEmote ~= "Victoryy" or emoteTimer > (dV.timerAnt or 0) + 0.05 then
				dV.inicioReal = os.clock()
				dV.disparou = false
			end
			dV.timerAnt = emoteTimer
			local kfV = dV.frames and dV.frames[VC.keyframe]
			victoryParado = (os.clock() - (dV.inicioReal or os.clock())) >= ((kfV and kfV.t) or 0.5)

			if victoryParado and not dV.disparou then
				dV.disparou = true
				if dV.somInst then pcall(function() dV.somInst:Destroy() end) end
				local snd = Instance.new("Sound")
				snd.Name = "SomVictoryy"
				snd.SoundId = VC.somId
				snd.Volume = VC.volume
				snd.RollOffMode = Enum.RollOffMode.InverseTapered
				snd.MaxDistance = 120
				snd.Parent = rootPart
				snd:Play()
				game:GetService("Debris"):AddItem(snd, 10)
				dV.somInst = snd
				kameFala.dizer(VC.texto, VC.emocao, VC.intensidade, VC.leitura)
			end
		elseif kameUltimoEmote == "Victoryy" then
			kameFala.parar()
			defaultEmotes["Victoryy"].disparou = false
			defaultEmotes["Victoryy"].timerAnt = nil
		end
		kameUltimoEmote = currentEmote
		kameSomAtualizar()
		do
			local pv = KAME.previa
			if pv and pv.ativo and pv.nome == "Kamehameha" then
				local t = pv.tempo % KAME.ciclo
				kameFxFase = (t < KAME.tFase2) and 1 or ((t < KAME.tFase3) and 2 or 3)
				kameFxT = t
			end
		end
		kameVfxAtualizar(kameFxFase, kameFxT, dt)

		poseOutraEditor, usaOutraEditor = nil, nil
		if freezeEmote and currentEmote ~= nil and KAME.poseCorpoEditor then
			local okp, pp, uu = pcall(KAME.poseCorpoEditor)
			if okp and pp then poseOutraEditor, usaOutraEditor = pp, uu end
		end
		local emoteCorpo = currentEmote
		if freezeEmote and currentEmote ~= nil and KAME.nomeCorpoEditor then
			local okc, nc = pcall(KAME.nomeCorpoEditor)
			if okc and type(nc) == "string" then emoteCorpo = nc end
		end
		local devBaixo = freezeEmote and currentEmote ~= nil and EMOTES_BAIXOS[emoteCorpo] ~= nil
		local travar = currentEmote ~= nil and EMOTES_IMOVEIS[currentEmote] == true and ((not freezeEmote and emoteTimer > 0) or devBaixo)
		if currentEmote == "Kamehameha" and not freezeEmote then
			travar = travar and kameParado
		end
		if victoryParado then travar = true end
		do
			local dVel = (not travar and currentEmote ~= nil and not freezeEmote and emoteTimer > 0) and defaultEmotes[currentEmote] or nil
			if travar then velCtl.aplicar(nil) end
			travarImovel(travar)
			if not travar then velCtl.aplicar(dVel and dVel.animado and dVel.velAtual or nil) end
		end

		local tempo = tick()

		do
			local listaItens = nil
			if currentEmote ~= nil then
				if freezeEmote then
					listaItens = customPose.itens
				elseif emoteTimer > 0 then
					local dEmote = defaultEmotes[currentEmote]
					listaItens = dEmote and dEmote.itens
				end
			end
			local visItens = nil
			if currentEmote ~= nil then
				if freezeEmote then
					visItens = customPose.itensVis
				elseif emoteTimer > 0 then
					local dVis = defaultEmotes[currentEmote]
					visItens = dVis and dVis.itensVisAtual
				end
			end
			ItensEmote.real.sincronizar(character, listaItens)
			ItensEmote.real.atualizar(listaItens, visItens)
		end

		if currentEmote ~= nil and DORMIR.emotes[currentEmote] then
			dormirLigar()
			dormirAtualizar(tempo)
		elseif dormirFX then
			dormirDesligar()
		end

		if currentEmote == "Relaxar" and (emoteTimer > 0 or freezeEmote) then
			relaxTempo = relaxTempo + dt
			local inten = 0
			if relaxTempo > RELAX.delay then
				inten = clamp((relaxTempo - RELAX.delay) / RELAX.buildup, 0, 1)
				relaxLigar()
				relaxAtualizar(inten, dt)

				if inten >= 1 and not relaxSoundPlayed then
					relaxSoundPlayed = true
					local s = Instance.new("Sound")
					s.Name = "RelaxNivel3"
					s.SoundId = RELAX.soundId
					s.Volume = RELAX.soundVolume or 0.5
					s.RollOffMode = Enum.RollOffMode.InverseTapered
					s.MaxDistance = 80
					s.Parent = rootPart
					s:Play()
					s.Ended:Connect(function()
						if s and s.Parent then s:Destroy() end
					end)
					task.delay(12, function()
						if s and s.Parent then s:Destroy() end
					end)
				end
			end
		else
			if relaxTempo > 0 then
				relaxTempo = 0
			end
			relaxSoundPlayed = false
			if relaxFX then
				relaxDesligar()
			end
		end

		local toolEquipada = character:FindFirstChildOfClass("Tool")

		local rightGrip = rightArm:FindFirstChild("RightGrip")
		local leftGrip = leftArm:FindFirstChild("LeftGrip")
		local segurandoToolRight = (rightGrip ~= nil)
		local segurandoToolLeft = (leftGrip ~= nil)
		local anguloAdaptativo = toolEquipada and calcularEspessuraCabo(toolEquipada) or 0

		if Pegar.ativo and (currentEmote ~= nil or (Pegar.usaDireita and segurandoToolRight) or (Pegar.usaEsquerda and segurandoToolLeft)) then
			Pegar.soltar()
		end

		local P
		local corpoAtivo = emoteCorpo ~= nil and EMOTES_CORPO[emoteCorpo] == true

		if corpoAplicado and not corpoAtivo then
			limparAgachamentoBow(character)
			corpoAplicado = false
		end
		if freezeEmote and currentEmote then
			P = calcularPoseCustom(poseOutraEditor, usaOutraEditor)
			if corpoAtivo then

				aplicarCorpoBow(character, humanoid, rootPart, EMOTES_BAIXOS[emoteCorpo] ~= nil, emoteCorpo)
				corpoAplicado = true
			end
		elseif currentEmote then
			P = calcularPoseEmote(currentEmote, tempo, true)
			if currentEmote == "Lapse Azul" and KAME.azulBracos then
				P = KAME.azulBracos(tempo, rootPart) or P
			end
			if corpoAtivo then
				aplicarCorpoBow(character, humanoid, rootPart, true, currentEmote)
				corpoAplicado = true
			end
		elseif Pegar.ativo then
			P = Pegar.pose(poseVazia())
		elseif apontarCamera then
			P = poseVazia()
			if animConfig.direita then
				local camLook = Camera.CFrame.LookVector
				local charCF = rootPart.CFrame

				local rightComp = camLook:Dot(charCF.RightVector)
				local upComp = camLook:Dot(charCF.UpVector)
				local fwdComp = camLook:Dot(charCF.LookVector)

				local pitch = math.atan2(upComp, math.sqrt(rightComp ^ 2 + fwdComp ^ 2))
				local yaw = math.atan2(rightComp, fwdComp)

				yaw = clamp(yaw, rad(-APONTAR_MAX_YAW), rad(APONTAR_MAX_YAW))
				pitch = clamp(pitch, rad(-APONTAR_MAX_PITCH), rad(APONTAR_MAX_PITCH))

				P.wR = 1
				P.R = CFrame.Angles(0, -yaw, rad(90) + pitch)
			end
		else
			P = poseVazia()
		end

		do
			local L = KAME.LOCO
			if L and L.ativo and not freezeEmote and not corpoAtivo and (currentEmote == nil or L.mesclarComEmote) then
				L.aplicar(P, humanoid, rootPart, dt, segurandoToolRight, segurandoToolLeft)
			elseif L then
				L.nome = nil
			end
		end

		molaBracoDireito.t = P.wR
		molaBracoEsquerdo.t = P.wL
		molaCabeca.t = P.wN
		molaCorpo.t = P.wB
		molaPernas.t = P.wP

		atualTargetRight = P.sR and P.R or atualTargetRight:Lerp(P.R, 0.18)
		atualTargetLeft = P.sL and P.L or atualTargetLeft:Lerp(P.L, 0.18)
		atualTargetNeck = P.sN and P.N or atualTargetNeck:Lerp(P.N, 0.18)
		atualTargetRoot = P.sB and P.B or atualTargetRoot:Lerp(P.B, 0.18)
		atualTargetHipR = P.sP and P.PR or atualTargetHipR:Lerp(P.PR, 0.18)
		atualTargetHipL = P.sP and P.PL or atualTargetHipL:Lerp(P.PL, 0.18)

		local velY = rootPart.Velocity.Y
		local noAr = (velY > 5 or velY < -15)
		local velocidade = humanoid.MoveDirection.Magnitude
		local isRunning = (velocidade > 0 and humanoid.WalkSpeed > 16)

		for _, art in ipairs(partesMao) do
			if not art.braco or not art.braco.Parent then continue end
			if dedosRagdollAtivo then continue end

			if art.trail then
				art.trail.Enabled = (currentEmote == "Apontar" or (apontarCamera and not Pegar.ativo))
			end

			local alvoBase, alvoPonta = 0, 0
			local ext = nil
			local cpMao = poseOutraEditor or customPose
			local cfgMao = usaOutraEditor or animConfig
			local poseMao = art.ehDireito and cpMao.direita or cpMao.esquerda
			local bracoAtivo
			if art.ehDireito then bracoAtivo = cfgMao.direita else bracoAtivo = cfgMao.esquerda end
			if not freezeEmote and currentEmote and bracoLivre(currentEmote, art.ehDireito) then bracoAtivo = false end
			local modoDev = (freezeEmote and currentEmote ~= nil and bracoAtivo)

			if modoDev then
				art.palmaWeld.C0 = CFrame.new(0, -1.0, 0) * CFrame.Angles(rad(poseMao.palma.x), rad(poseMao.palma.y), rad(poseMao.palma.z))
			else
				local defE = currentEmote and bracoAtivo and defaultEmotes[currentEmote]
				if defE then
					local pp = art.ehDireito and defE.palmaDir or defE.palmaEsq
					art.palmaWeld.C0 = CFrame.new(0, -1.0, 0) * CFrame.Angles(rad(pp.x), rad(pp.y), rad(pp.z))
				else
					art.palmaWeld.C0 = CFrame.new(0, -1.0, 0)
				end
			end

			if modoDev then
				local dedoConfig = poseMao.dedos[art.id]
				alvoBase = dedoConfig[1]
				alvoPonta = dedoConfig[2]
				ext = dedoConfig

			elseif currentEmote and bracoAtivo then
				local b, p = alvoDedosEmote(currentEmote, art.id, art.ehDireito)
				alvoBase, alvoPonta = b or 0, p or 0
				ext = extraDedoEmote(currentEmote, art.id, art.ehDireito)

			elseif (art.ehDireito and Pegar.usaDireita) or (not art.ehDireito and Pegar.usaEsquerda) then
				if art.id == 1 then
					alvoBase, alvoPonta = 12, 18
				elseif Pegar.pesado then
					alvoBase, alvoPonta = 18, 24
				else
					alvoBase, alvoPonta = 28, 38
				end

			elseif apontarCamera and not Pegar.ativo and bracoAtivo then
				if art.id == 2 and art.ehDireito then
					alvoBase, alvoPonta = 0, 0
				else
					alvoBase, alvoPonta = 90, 90
				end

			elseif typingMode and bracoAtivo then
				alvoBase = math.random(-10, 30)
				alvoPonta = math.random(-10, 30)

			elseif (art.ehDireito and segurandoToolRight) or (not art.ehDireito and segurandoToolLeft) then
				if art.id == 1 then
					alvoBase, alvoPonta = anguloAdaptativo * 0.6, anguloAdaptativo * 0.5
				else
					alvoBase, alvoPonta = anguloAdaptativo, anguloAdaptativo * 1.05
				end

			elseif noAr then
				alvoBase, alvoPonta = -15, -10

			elseif isRunning then
				alvoBase = 45 + sin(tempo * 15) * 5
				alvoPonta = 50 + cos(tempo * 15) * 5

			elseif velocidade > 0 then
				local curva = (art.id == 1) and 5 or (art.id * 4)
				local atraso = art.id * 0.25
				alvoBase = curva + sin(tempo * 10 - atraso) * 12
				alvoPonta = (curva * 0.8) + cos(tempo * 10 - atraso) * 10

			else
				local curva = (art.id == 1) and 3 or (art.id * 3)
				local atraso = art.id * 0.3
				alvoBase = curva + sin(tempo * 2 - atraso) * 3
				alvoPonta = (curva * 0.8) + cos(tempo * 2 - atraso) * 2
			end

			art.angBase = tweenValue(art.angBase, alvoBase, SMOOTH_FACTOR)
			art.angPonta = tweenValue(art.angPonta, alvoPonta, SMOOTH_FACTOR)

			local afast = 0
			if modoDev then
				afast = afastGraus(art.id, art.ehDireito, poseMao.afastamento)
			end

			local localBaseCF, localPontaCF, localPivotCF = calcFingerCFrames(art.id, art.ehDireito, art.angBase, art.angPonta, afast, ext)
			art.baseWeld.C0 = localBaseCF
			if art.juntaWeld then
				local cf1, s1, cf2, s2 = calcJuntaCFrames(art.id, art.ehDireito, art.angPonta, localPivotCF)
				art.juntaWeld[1].Part1.Size, art.juntaWeld[1].C0 = s1, cf1
				art.juntaWeld[2].Part1.Size, art.juntaWeld[2].C0 = s2, cf2
			end

			local pontaWorldCFrame = art.palma.CFrame * localPontaCF
			local raio = workspace:Raycast(pontaWorldCFrame.Position, pontaWorldCFrame.UpVector * -0.3, rayParams)
			if raio then
				art.pPonta.Size = Vector3.new(art.origTamanhoPonta.X, art.origTamanhoPonta.Y * 0.7, art.origTamanhoPonta.Z)
				art.pontaWeld.C0 = localPontaCF * CFrame.new(0, art.origTamanhoPonta.Y * 0.15, 0)
			else
				art.pPonta.Size = art.origTamanhoPonta
				art.pontaWeld.C0 = localPontaCF
			end
		end
	end)

	humanoid.Died:Connect(limparMaos)
end

carregarMeshDedo()

if LocalPlayer.Character then criarMaoDinamica(LocalPlayer.Character) end
LocalPlayer.CharacterAdded:Connect(function(char)
	task.wait(1)
	criarMaoDinamica(char)
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.UserInputType == Enum.UserInputType.Keyboard then
		typingMode = true
		typingTimer = 3
	end
end)

-- SETAS 3D: no Animador (Dupla ligada) aparecem setas arrastáveis no mundo pra posicionar o BONECO (onde o parceiro fica)
-- e a ZONA DE TOQUE (onde a pessoa precisa clicar). Também desenha o destaque do Touch TP em jogo.
do
	local S = {}
	KAME.SETAS = S
	local CAS = game:GetService("ContextActionService")
	local CORES = {
		x = Color3.fromRGB(255, 85, 85), y = Color3.fromRGB(90, 220, 110), z = Color3.fromRGB(80, 150, 255),
		giro = Color3.fromRGB(255, 210, 60), zona = Color3.fromRGB(70, 225, 255),
	}

	S.pasta = Instance.new("Folder")
	S.pasta.Name = "EmotzSetas"
	pcall(function() S.pasta.Parent = workspace end)

	function S.ancora()
		local p = Instance.new("Part")
		p.Name = "A"
		p.Anchored = true
		p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
		p.Transparency = 1
		p.Size = Vector3.new(0.2, 0.2, 0.2)
		p.CFrame = CFrame.new(0, -500, 0)
		p.Parent = S.pasta
		return p
	end

	function S.adorno(classe, ancora, props, cf)
		local a = Instance.new(classe)
		a.Adornee = ancora
		a.AlwaysOnTop = true
		a.ZIndex = 5
		a.CFrame = cf or CFrame.new()
		for k, v in pairs(props) do a[k] = v end
		a.Parent = ancora
		return a
	end

	local CF_CHAO = CFrame.fromMatrix(Vector3.zero, Vector3.xAxis, -Vector3.zAxis, Vector3.yAxis) -- eixo Z do cilindro vira "pra cima"

	-- seta: haste + ponta escalonada, aponta pra -Z local da âncora (CFrame.lookAt)
	function S.seta(cor, comp)
		local o = { ancora = S.ancora(), comp = comp, adornos = {}, total = comp + 0.55, visivel = false }
		local function add(classe, props, cf)
			o.adornos[#o.adornos + 1] = S.adorno(classe, o.ancora, props, cf)
		end
		add("CylinderHandleAdornment", { Color3 = cor, Radius = 0.07, Height = comp, Transparency = 0.1 }, CFrame.new(0, 0, -comp / 2))
		for i = 1, 3 do
			add("CylinderHandleAdornment", { Color3 = cor, Radius = 0.26 - i * 0.07, Height = 0.18, Transparency = 0.05 }, CFrame.new(0, 0, -(comp + 0.09 + (i - 1) * 0.18)))
		end
		add("SphereHandleAdornment", { Color3 = cor, Radius = 0.12, Transparency = 0.2 }, CFrame.new())
		function o.mover(origem, dir)
			o.origem, o.dir = origem, dir
			local up = (math.abs(dir.Y) > 0.99) and Vector3.xAxis or Vector3.yAxis
			o.ancora.CFrame = CFrame.lookAt(origem, origem + dir, up)
		end
		function o.mostrar(b)
			if o.visivel == b then return end
			o.visivel = b
			for _, a in ipairs(o.adornos) do a.Visible = b end
		end
		function o.destruir() o.ancora:Destroy() end
		o.mostrar(true)
		o.mostrar(false)
		return o
	end

	-- anel/disco horizontal
	function S.disco(cor, raio, aberto, transp)
		local o = { ancora = S.ancora(), visivel = false }
		o.adorno = S.adorno("CylinderHandleAdornment", o.ancora, {
			Color3 = cor, Radius = raio, InnerRadius = aberto and (raio - 0.07) or 0, Height = aberto and 0.05 or 0.06, Transparency = transp or 0.45,
		}, CF_CHAO)
		function o.mover(pos) o.ancora.CFrame = CFrame.new(pos) end
		function o.mostrar(b)
			if o.visivel == b then return end
			o.visivel = b
			o.adorno.Visible = b
		end
		o.mostrar(true)
		o.mostrar(false)
		return o
	end

	function S.esfera(cor, raio, transp)
		local o = { ancora = S.ancora(), visivel = false }
		o.adorno = S.adorno("SphereHandleAdornment", o.ancora, { Color3 = cor, Radius = raio, Transparency = transp or 0.7 })
		function o.mover(pos, r)
			o.ancora.CFrame = CFrame.new(pos)
			if r and o.adorno.Radius ~= r then o.adorno.Radius = r end
		end
		function o.mostrar(b)
			if o.visivel == b then return end
			o.visivel = b
			o.adorno.Visible = b
		end
		o.mostrar(true)
		o.mostrar(false)
		return o
	end

	-- ---------- matemática de raio da câmera ----------
	function S.raio(pos)
		local r = workspace.CurrentCamera:ViewportPointToRay(pos.X, pos.Y)
		return r.Origin, r.Direction.Unit
	end

	-- parâmetro t, ao longo da reta (p0 + t*d), do ponto mais próximo do raio (o + s*r)
	function S.tNaReta(p0, d, o, r)
		local w = p0 - o
		local b = d:Dot(r)
		local den = 1 - b * b
		if den < 1e-4 then return nil end
		return (b * r:Dot(w) - d:Dot(w)) / den
	end

	function S.distSegmento(a, d, len, o, r)
		local t = S.tNaReta(a, d, o, r)
		if not t then return math.huge end
		t = math.clamp(t, 0, len)
		local v = (a + d * t) - o
		local s = v:Dot(r)
		if s < 0 then return math.huge end
		return (v - r * s).Magnitude, t
	end

	function S.distPonto(p, o, r)
		local v = p - o
		local s = v:Dot(r)
		if s < 0 then return math.huge end
		return (v - r * s).Magnitude
	end

	-- ---------- gizmo do Animador ----------
	local E = { hs = {}, drag = nil, ativo = false, erro = false }
	E.defs = {
		{ id = "lado",   campo = "lado",   min = -30, max = 30, zona = false, cor = CORES.x, dir = function(b) return b.RightVector end },
		{ id = "altura", campo = "altura", min = -10, max = 10, zona = false, cor = CORES.y, dir = function(b) return b.UpVector end },
		{ id = "dist",   campo = "dist",   min = -30, max = 30, zona = false, cor = CORES.z, dir = function(b) return b.LookVector end },
		{ id = "zx",     campo = "zx",     min = -6,  max = 6,  zona = true,  cor = CORES.x, dir = function(b) return b.RightVector end },
		{ id = "zy",     campo = "zy",     min = -6,  max = 6,  zona = true,  cor = CORES.y, dir = function(b) return b.UpVector end },
		{ id = "zd",     campo = "zd",     min = -6,  max = 6,  zona = true,  cor = CORES.z, dir = function(b) return b.LookVector end },
	}

	function E.criar()
		if E.pronto then return end
		E.pronto = true
		for _, df in ipairs(E.defs) do
			E.hs[df.id] = { def = df, seta = S.seta(df.cor, df.zona and 1.4 or 1.8) }
		end
		E.giroSeta = S.seta(CORES.giro, 1.5)
		E.anel = S.disco(CORES.giro, 2.1, true, 0.2)
		E.zona = S.esfera(CORES.zona, 1, 0.72)
		E.zonaCentro = S.esfera(CORES.zona, 0.12, 0.1)
	end

	function E.ocultar()
		E.ativo = false
		E.drag = nil
		if not E.pronto then return end
		for _, h in pairs(E.hs) do h.seta.mostrar(false) end
		E.giroSeta.mostrar(false)
		E.anel.mostrar(false)
		E.zona.mostrar(false)
		E.zonaCentro.mostrar(false)
	end

	function E.contexto()
		local h = KAME.gizmoDupla
		if not (h and h.visivel()) then return nil end
		local ch = LocalPlayer.Character
		local raiz = ch and ch:FindFirstChild("HumanoidRootPart")
		if not raiz then return nil end
		return h.dados(), raiz.CFrame, raiz, h
	end

	function E.ponteiro(input)
		if input and input.UserInputType == Enum.UserInputType.Touch then
			return Vector2.new(input.Position.X, input.Position.Y)
		end
		return UserInputService:GetMouseLocation()
	end

	function E.tentar(input)
		local d, base, raiz = E.contexto()
		if not (d and E.pronto) then return false end
		local o, r = S.raio(E.ponteiro(input))
		local camDist = (workspace.CurrentCamera.CFrame.Position - raiz.Position).Magnitude
		local lim = math.max(0.5, camDist * 0.04)
		local melhor, md = nil, lim
		for _, df in ipairs(E.defs) do
			local s = E.hs[df.id].seta
			if s.visivel then
				local dist, t = S.distSegmento(s.origem, s.dir, s.total, o, r)
				if dist < md then melhor, md = { def = df, seta = s }, dist end
			end
		end
		if E.giroSeta.visivel then
			local gs = E.giroSeta
			local ponta = gs.origem + gs.dir * (gs.total - 0.15)
			local dist = S.distPonto(ponta, o, r)
			if dist < md * 1.3 then melhor, md = { giro = true, seta = gs }, dist end
		end
		if not melhor then return false end
		if melhor.giro then
			E.drag = { giro = true, py = melhor.seta.origem.Y, input = input }
		else
			local s = melhor.seta
			E.drag = {
				def = melhor.def, p0 = s.origem, dir = s.dir, input = input,
				t0 = S.tNaReta(s.origem, s.dir, o, r) or 0, v0 = d[melhor.def.campo] or 0,
			}
		end
		return true
	end

	function E.arrastar(d, base, h)
		local dr = E.drag
		local o, r = S.raio(E.ponteiro(dr.input))
		if dr.giro then
			if math.abs(r.Y) < 1e-3 then return end
			local s = (dr.py - o.Y) / r.Y
			if s <= 0 then return end
			local loc = base:PointToObjectSpace(o + r * s)
			local dx, dz = loc.X - (d.lado or 0), loc.Z + (d.dist or 0)
			if dx * dx + dz * dz < 0.04 then return end
			local g = math.deg(math.atan2(-dx, -dz))
			d.giro = math.floor(g / 5 + 0.5) * 5
		else
			local t = S.tNaReta(dr.p0, dr.dir, o, r)
			if not t then return end
			local v = dr.v0 + (t - dr.t0)
			d[dr.def.campo] = math.clamp(math.floor(v * 20 + 0.5) / 20, dr.def.min, dr.def.max)
		end
		if h.mudou then h.mudou() end
	end

	function E.passo()
		local d, base, raiz, h = E.contexto()
		if not d then
			if E.ativo or E.pronto then E.ocultar() end
			return
		end
		E.criar()
		E.ativo = true
		if E.drag then E.arrastar(d, base, h) end

		local rel = KAME.DUPLA.cfRelativo(d)
		local oP = base * rel
		local oZ = base * CFrame.new(d.zx or 0, d.zy or 0, -(d.zd or 0))
		local zonaOn = d.toque == true and (d.zr or 0) > 0
		for _, df in ipairs(E.defs) do
			local s = E.hs[df.id].seta
			local ver = (not df.zona) or zonaOn
			s.mostrar(ver)
			if ver then s.mover((df.zona and oZ or oP).Position, df.dir(base)) end
		end
		local pg = oP.Position
		local look = Vector3.new(oP.LookVector.X, 0, oP.LookVector.Z)
		if look.Magnitude < 0.01 then look = Vector3.new(0, 0, -1) end
		E.giroSeta.mover(pg + Vector3.new(0, 0.15, 0), look.Unit)
		E.giroSeta.mostrar(true)
		E.anel.mover(pg + Vector3.new(0, -1.2, 0))
		E.anel.mostrar(true)
		if zonaOn then
			E.zona.mover(oZ.Position, d.zr)
			E.zona.mostrar(true)
			E.zonaCentro.mover(oZ.Position)
			E.zonaCentro.mostrar(true)
		else
			E.zona.mostrar(false)
			E.zonaCentro.mostrar(false)
		end
	end

	RunService.RenderStepped:Connect(function()
		local ok, err = pcall(E.passo)
		if not ok and not E.erro then
			E.erro = true
			warn("[EMOTZ SETAS]", err)
		end
	end)

	-- clique numa seta: sink (a câmera não gira junto); clique fora: passa pro resto
	pcall(function()
		CAS:BindActionAtPriority("EmotzSetas3D", function(_, estado, input)
			if estado == Enum.UserInputState.Begin then
				if E.drag or not E.ativo then return Enum.ContextActionResult.Pass end
				if E.tentar(input) then return Enum.ContextActionResult.Sink end
				return Enum.ContextActionResult.Pass
			end
			if E.drag and input == E.drag.input then
				E.drag = nil
				return Enum.ContextActionResult.Sink
			end
			return Enum.ContextActionResult.Pass
		end, false, 3100, Enum.UserInputType.MouseButton1, Enum.UserInputType.Touch)
	end)
	UserInputService.InputEnded:Connect(function(input)
		if E.drag and (input == E.drag.input or (input.UserInputType == Enum.UserInputType.MouseButton1 and E.drag.input.UserInputType == Enum.UserInputType.MouseButton1)) then
			E.drag = nil
		end
	end)
end

-- TOUCH TP GENÉRICO: toque num jogador que está fazendo o emote de um par de dupla (dupla.toque = true)
-- teleporta pra posição certa do par e toca o emote complementar. Liga/desliga no Animador (Dupla > Posição > Touch TP).
-- Em jogo: quem pode ser tocado fica destacado, com o disco/seta de onde você vai ficar e a zona clicável.
do
	local X = { alvo = nil, alvoEmote = nil, meuEmote = nil, inicio = 0, som = nil, GRACA = 0.8, DIST = 3.5, VER = 22, prox = 0 }
	local S = KAME.SETAS

	function X.aviso(t)
		if Pegar and Pegar.aviso then Pegar.aviso(t) end
	end

	function X.cloneDe(char)
		local cs = _G.__ClonesHands
		if not (cs and cs.lista) then return nil end
		for _, c in ipairs((cs.todos or cs.lista)()) do
			if c.model == char then return c end
		end
		return nil
	end

	-- Gatinho de quem NÃO usa o script (sem clone): reconhece pela inclinação do torso
	function X.gatinhoFisico(char)
		local hum = char:FindFirstChildOfClass("Humanoid")
		local torso = char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")
		local raiz = char:FindFirstChild("HumanoidRootPart")
		if not (hum and torso and raiz) or hum.Health <= 0 then return false end
		local up = torso.CFrame.UpVector.Y
		return up < 0.5 and up > -0.85
	end

	-- nome do emote que o alvo está fazendo agora (nil se não dá pra saber)
	function X.emoteDe(char)
		local clone = X.cloneDe(char)
		if clone then return clone.emote end
		if X.gatinhoFisico(char) then return "Gatinho" end
		return nil
	end

	-- todos os pares com toque ligado (lidos de defaultEmotes na hora: vale pra emote novo colado no script)
	function X.pares()
		local lista = {}
		for nome, d in pairs(defaultEmotes) do
			local c = type(d) == "table" and d.dupla or nil
			if type(c) == "table" and c.toque == true and type(c.parceiro) == "string" and type(defaultEmotes[c.parceiro]) == "table" then
				lista[#lista + 1] = { dono = nome, par = c.parceiro, cfg = c }
			end
		end
		table.sort(lista, function(a, b) return a.dono < b.dono end)
		return lista
	end

	-- decide se dá pra entrar num par com esse alvo. op.hit = ponto clicado (checa a zona), op.raio = distância máxima
	function X.planejar(alvoChar, op)
		local meu = LocalPlayer.Character
		local meuRoot = meu and meu:FindFirstChild("HumanoidRootPart")
		local alvoRoot = alvoChar and alvoChar:FindFirstChild("HumanoidRootPart")
		if not (meuRoot and alvoRoot) then return nil end
		local emoteAlvo = X.emoteDe(alvoChar)
		if not emoteAlvo then return nil end

		local frente = Vector3.new(alvoRoot.CFrame.LookVector.X, 0, alvoRoot.CFrame.LookVector.Z)
		if frente.Magnitude < 0.01 then return nil end
		frente = frente.Unit

		local delta = meuRoot.Position - alvoRoot.Position
		if Vector3.new(delta.X, 0, delta.Z).Magnitude > ((op and op.raio) or X.DIST) then return nil end

		local alvoCF = CFrame.lookAt(alvoRoot.Position, alvoRoot.Position + frente)
		local loc = alvoCF:PointToObjectSpace(meuRoot.Position)

		for _, p in ipairs(X.pares()) do
			local papel
			if p.par == emoteAlvo then papel = "dono"       -- alvo faz o parceiro -> eu faço o emote dono
			elseif p.dono == emoteAlvo then papel = "par"   -- alvo faz o dono -> eu faço o parceiro
			end
			if papel then
				-- rel = onde o BONECO (parceiro) fica em relação ao dono, igual ao Animador
				local rel = KAME.DUPLA.cfRelativo(p.cfg)
				local off = (papel == "dono") and rel:Inverse() or rel -- onde EU fico em relação ao alvo
				local zn = p.cfg.zona
				local temZona = papel == "par" and type(zn) == "table" and (zn.raio or 0) > 0
				local ok = true
				if temZona then
					-- zona de toque: o clique precisa cair dentro da esfera definida no Animador (no corpo de quem faz o emote dono)
					if op and op.hit then
						local zc = alvoCF * CFrame.new(zn.x or 0, zn.y or 0, -(zn.z or 0))
						ok = (op.hit - zc.Position).Magnitude <= zn.raio
					end
				else
					-- sem zona: precisa tocar do lado certo (ex.: por trás do Gatinho); deslocamento pequeno = qualquer lado
					local ox, oz = off.Position.X, off.Position.Z
					if (ox * ox + oz * oz) > 0.25 then
						ok = (loc.X * ox + loc.Z * oz) >= 0
					end
				end
				if ok then
					return {
						p = p, papel = papel, emoteAlvo = emoteAlvo, alvoCF = alvoCF, frente = frente,
						meuEmote = (papel == "dono") and p.dono or p.par, destCF = alvoCF * off,
						zona = temZona and zn or nil,
					}
				end
			end
		end
		return nil
	end

	function X.soltarParceiro(char, nomeEmote)
		local cs = _G.__ClonesHands
		local clone = char and X.cloneDe(char)
		if clone and not clone.remoto and cs and cs.setEmote and nomeEmote and clone.emote == nomeEmote then
			pcall(cs.setEmote, clone.id, nil)
		end
	end

	-- som do par Gatinho/Treino (só o par original)
	function X.pararSom()
		gatoSync.inicio = nil
		gatoSync.pendente = false
		if X.som then
			pcall(function() X.som:Stop() X.som:Destroy() end)
			X.som = nil
		end
	end
	function X.iniciarSom()
		X.pararSom()
		local raiz = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		if not raiz then return end
		local snd = Instance.new("Sound")
		snd.Name = "SomGatinho"
		snd.SoundId = "rbxassetid://18609250427"
		snd.Looped = true
		snd.Volume = 0.1
		snd.Parent = raiz
		snd:Play()
		X.som = snd
	end

	function X.tentarTP(alvoChar, hit)
		local meu = LocalPlayer.Character
		local meuRoot = meu and meu:FindFirstChild("HumanoidRootPart")
		if not meuRoot then return end
		if currentEmote ~= nil then return end

		local plano = X.planejar(alvoChar, { hit = hit })
		if not plano then return end
		local meuEmote = plano.meuEmote
		local destCF = plano.destCF

		local olhar = Vector3.new(destCF.LookVector.X, 0, destCF.LookVector.Z)
		if olhar.Magnitude < 0.01 then olhar = plano.frente else olhar = olhar.Unit end

		-- checa ANTES de teleportar: tocarEmote some em silêncio se Extra estiver bloqueado ou em ragdoll
		local def = EMOTE_POR_NOME[meuEmote]
		if def and def.cat == "Extra" and not liberadoExtra() then
			X.aviso("Libere os emotes Extra")
			return
		end
		if Ragdoll.isOn() then
			X.aviso("Em ragdoll")
			return
		end

		local cfAntes = meuRoot.CFrame
		local destino = Vector3.new(destCF.Position.X, meuRoot.Position.Y, destCF.Position.Z)
		meuRoot.CFrame = CFrame.lookAt(destino, destino + olhar)

		tocarEmote(meuEmote)
		if currentEmote ~= meuEmote then
			-- emote não começou: desfaz o teleporte pra não ficar travado do lado do parceiro
			meuRoot.CFrame = cfAntes
			X.aviso("Emote não iniciou")
			return
		end

		X.alvo = alvoChar
		X.alvoEmote = plano.emoteAlvo
		X.meuEmote = meuEmote
		X.inicio = os.clock()
		if plano.p.dono == "Treino" and plano.p.par == "Gatinho" then
			X.iniciarSom()
			gatoSync.emote = meuEmote
			gatoSync.pendente = true
		end
	end

	-- ---------- destaque em jogo ----------
	function X.fxCriar()
		if X.fx then return X.fx end
		local fx = {}
		fx.hl = Instance.new("Highlight")
		fx.hl.FillColor = Color3.fromRGB(80, 225, 255)
		fx.hl.FillTransparency = 0.75
		fx.hl.OutlineColor = Color3.fromRGB(255, 255, 255)
		fx.hl.OutlineTransparency = 0
		fx.hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		fx.hl.Enabled = false
		fx.hl.Parent = S.pasta
		fx.disco = S.disco(Color3.fromRGB(80, 225, 255), 1.15, false, 0.5)
		fx.anel = S.disco(Color3.fromRGB(255, 255, 255), 1.15, true, 0.1)
		fx.seta = S.seta(Color3.fromRGB(255, 210, 60), 1.1)
		fx.zona = S.esfera(Color3.fromRGB(80, 225, 255), 1, 0.65)
		X.fx = fx
		return fx
	end

	function X.fxOcultar()
		local fx = X.fx
		if not fx then return end
		fx.hl.Enabled = false
		fx.hl.Adornee = nil
		fx.disco.mostrar(false)
		fx.anel.mostrar(false)
		fx.seta.mostrar(false)
		fx.zona.mostrar(false)
		X.cand = nil
	end

	function X.fxPasso()
		local meu = LocalPlayer.Character
		local raiz = meu and meu:FindFirstChild("HumanoidRootPart")
		if not raiz or currentEmote ~= nil or X.alvo ~= nil then
			X.fxOcultar()
			return
		end
		local agora = os.clock()
		if agora >= X.prox then
			X.prox = agora + 0.15
			local melhor, md = nil, X.VER
			local vistos = {}
			local function cand(model)
				if not model or model == meu or vistos[model] then return end
				vistos[model] = true
				local r = model:FindFirstChild("HumanoidRootPart")
				if not r then return end
				local dl = r.Position - raiz.Position
				local dist = Vector3.new(dl.X, 0, dl.Z).Magnitude
				if dist < md and X.planejar(model, { raio = X.VER }) then melhor, md = model, dist end
			end
			local cs = _G.__ClonesHands
			local lista = cs and (cs.todos or cs.lista)
			if lista then
				for _, c in ipairs(lista()) do cand(c.model) end
			end
			for _, pl in ipairs(Players:GetPlayers()) do
				if pl ~= LocalPlayer then cand(pl.Character) end
			end
			X.cand = melhor
		end
		local model = X.cand
		local plano = model and model.Parent and X.planejar(model, { raio = X.VER })
		if not plano then
			X.fxOcultar()
			return
		end
		local fx = X.fxCriar()
		fx.hl.Adornee = model
		fx.hl.Enabled = true
		fx.hl.FillTransparency = 0.72 + 0.12 * math.sin(agora * 5)

		local dest = plano.destCF.Position
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		rp.FilterDescendantsInstances = { meu, model, S.pasta }
		local hit = workspace:Raycast(dest + Vector3.new(0, 3, 0), Vector3.new(0, -14, 0), rp)
		local chao = hit and (hit.Position + Vector3.new(0, 0.06, 0)) or Vector3.new(dest.X, raiz.Position.Y - 2.9, dest.Z)
		fx.disco.mover(chao)
		fx.disco.mostrar(true)
		fx.anel.mover(chao + Vector3.new(0, 0.02, 0))
		fx.anel.mostrar(true)
		local olhar = Vector3.new(plano.destCF.LookVector.X, 0, plano.destCF.LookVector.Z)
		if olhar.Magnitude < 0.01 then olhar = plano.frente else olhar = olhar.Unit end
		fx.seta.mover(chao + Vector3.new(0, 0.2, 0) - olhar * 0.9, olhar)
		fx.seta.mostrar(true)
		if plano.zona then
			local zc = plano.alvoCF * CFrame.new(plano.zona.x or 0, plano.zona.y or 0, -(plano.zona.z or 0))
			fx.zona.mover(zc.Position, plano.zona.raio)
			fx.zona.mostrar(true)
		else
			fx.zona.mostrar(false)
		end
	end

	-- ---------- sair de emote de dupla ----------
	-- Saídas: pular, andar (joystick/WASD por um instante), botão "Sair da dupla", ou o parceiro parar de fazer o emote.
	X.dn, X.dInicio, X.compVisto, X.compPerdido, X.mov, X.proxComp = nil, 0, nil, nil, nil, 0

	-- nomes dos emotes complementares de `nome` (nil se `nome` não faz parte de nenhum par)
	function X.complementos(nome)
		local r
		for n, d in pairs(defaultEmotes) do
			local c = type(d) == "table" and d.dupla or nil
			if type(c) == "table" and type(c.parceiro) == "string" then
				if n == nome then r = r or {}; r[c.parceiro] = true end
				if c.parceiro == nome then r = r or {}; r[n] = true end
			end
		end
		return r
	end

	function X.sair()
		local n = currentEmote
		if n == nil then return end
		tocarEmote(n) -- emote toggle: desliga
		if currentEmote == n then -- não era toggle: força
			currentEmote = nil
			emoteTimer = 0
			relaxTempo = 0
			pcall(refreshAtivos)
		end
	end

	X.sairBtn = btn({
		Text = "✕  Sair da dupla", Font = F.GothamBold, TextSize = 12, TextColor3 = T.text, BackgroundColor3 = T.surface,
		AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -96), Size = UDim2.fromOffset(150, 34),
		Visible = false, ZIndex = 40, Parent = MainGui,
	}, { round(17), outline(T.stroke, 1, 0.1) })
	hoverFX(X.sairBtn, T.surface, T.surface3)
	X.sairBtn.MouseButton1Click:Connect(function() X.sair() end)

	X.VEL_MIN, X.VEL_MAX, X.VEL_PASSO = 0.25, 3, 0.25
	X.velPainel = frame({
		Name = "VelPainelDupla", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -136), Size = UDim2.fromOffset(150, 30),
		BackgroundColor3 = T.surface, Visible = false, ZIndex = 40, Parent = MainGui,
	}, { round(15), outline(T.stroke, 1, 0.1) })
	X.velMenos = btn({
		Text = "-", Font = F.GothamBold, TextSize = 16, TextColor3 = T.text, BackgroundColor3 = T.surface2,
		Position = UDim2.fromOffset(4, 4), Size = UDim2.fromOffset(34, 22), ZIndex = 41, Parent = X.velPainel,
	}, { round(11) })
	X.velMais = btn({
		Text = "+", Font = F.GothamBold, TextSize = 16, TextColor3 = T.text, BackgroundColor3 = T.surface2,
		Position = UDim2.fromOffset(112, 4), Size = UDim2.fromOffset(34, 22), ZIndex = 41, Parent = X.velPainel,
	}, { round(11) })
	X.velTxt = txt({
		Text = "1.0x", Font = F.GothamBold, TextSize = 12, TextColor3 = T.ok, TextXAlignment = Enum.TextXAlignment.Center,
		Position = UDim2.fromOffset(40, 4), Size = UDim2.fromOffset(70, 22), ZIndex = 41, Parent = X.velPainel,
	})
	hoverFX(X.velMenos, T.surface2, T.surface3)
	hoverFX(X.velMais, T.surface2, T.surface3)

	function X.velMudar(delta)
		local n = math.floor((gatoSync.mult + delta) / X.VEL_PASSO + 0.5) * X.VEL_PASSO
		gatoSync.mult = math.clamp(n, X.VEL_MIN, X.VEL_MAX)
	end
	X.velMenos.MouseButton1Click:Connect(function() X.velMudar(-X.VEL_PASSO) end)
	X.velMais.MouseButton1Click:Connect(function() X.velMudar(X.VEL_PASSO) end)

	function X.velRotulo()
		local s = string.format("%.2f", gatoSync.mult)
		s = s:gsub("0+$", ""):gsub("%.$", ".0")
		return s .. "x"
	end

	KAME.velDoAlvo = function()
		if not X.alvo or not X.alvoEmote then return nil end
		local dd = defaultEmotes[X.alvoEmote]
		local cfg = dd and dd.dupla
		if not (type(cfg) == "table" and type(cfg.parceiro) == "string") then return nil end
		local cl = X.cloneDe(X.alvo)
		local v = cl and cl.remoto and cl.velRemota or 1
		return X.alvoEmote, math.clamp(v, 0, 3)
	end

	function X.duplaPasso(agora)
		local n = currentEmote
		local comps = (n ~= nil and not freezeEmote and emoteTimer > 0) and X.complementos(n) or nil
		if n ~= X.dn then
			X.dn, X.dInicio, X.compVisto, X.compPerdido, X.mov = n, agora, nil, nil, nil
			X.parAchou = false
		end
		X.sairBtn.Visible = comps ~= nil
		local defN = n ~= nil and defaultEmotes[n] or nil
		local cfgN = defN and defN.dupla
		local mostrarVel = comps ~= nil and type(cfgN) == "table" and cfgN.velPainel == true
		X.velPainel.Visible = mostrarVel
		if mostrarVel then
			local rot = X.velRotulo()
			if X.velTxt.Text ~= rot then X.velTxt.Text = rot end
		end
		KAME.duplaEsperando = comps ~= nil and type(cfgN) == "table" and type(cfgN.parceiro) == "string" and X.alvo == nil and not X.parAchou
		if not comps then return end

		-- andar (joystick/WASD) por um instante sai da dupla
		local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum and hum.MoveDirection.Magnitude > 0.3 and agora - X.dInicio > 0.7 then
			X.mov = X.mov or agora
			if agora - X.mov > 0.3 then X.mov = nil X.sair() return end
		else
			X.mov = nil
		end

		-- parceiro parou o emote (ou saiu) -> sai também. (Se foi o Touch TP, o Heartbeat de baixo já cuida disso.)
		if X.alvo == nil and agora >= X.proxComp then
			X.proxComp = agora + 0.2
			local meu = LocalPlayer.Character
			local raiz = meu and meu:FindFirstChild("HumanoidRootPart")
			local achou = false
			local cs = _G.__ClonesHands
			local lista = cs and (cs.todos or cs.lista)
			if raiz and lista then
				for _, c in ipairs(lista()) do
					local r = c.model and c.model ~= meu and c.model:FindFirstChild("HumanoidRootPart")
					if r and c.emote and comps[c.emote] and (r.Position - raiz.Position).Magnitude <= 14 then achou = true break end
				end
			end
			X.parAchou = achou
			if achou then
				X.compVisto, X.compPerdido = agora, nil
			elseif X.compVisto and agora - X.dInicio > 1 then
				X.compPerdido = X.compPerdido or agora
				if agora - X.compPerdido > 0.9 then X.sair() end
			end
		end
	end

	RunService.Heartbeat:Connect(function()
		pcall(X.duplaPasso, os.clock())
		local ok, err = pcall(X.fxPasso)
		if not ok and not X.erroFx then
			X.erroFx = true
			warn("[EMOTZ TOQUE FX]", err)
		end

		if not X.alvo then
			if X.som then X.pararSom() end
			return
		end
		local meuEmote = X.meuEmote
		if currentEmote ~= meuEmote then
			X.soltarParceiro(X.alvo, X.alvoEmote)
			X.alvo = nil
			X.pararSom()
			return
		end
		if os.clock() - X.inicio < X.GRACA then return end
		local aindaOk = X.alvo.Parent ~= nil and X.emoteDe(X.alvo) == X.alvoEmote
		if not aindaOk then
			X.alvo = nil
			X.pararSom()
			if currentEmote == meuEmote then tocarEmote(meuEmote) end
		end
	end)

	-- pular também sai do emote de dupla (com uma folguinha pra não sair sem querer ao começar)
	UserInputService.JumpRequest:Connect(function()
		if X.dn ~= nil and X.dn == currentEmote and not freezeEmote and os.clock() - X.dInicio > 0.4 and X.complementos(X.dn) then
			X.sair()
		end
	end)

	UserInputService.InputBegan:Connect(function(input, gp)
		if gp then return end
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
		local cam = workspace.CurrentCamera
		local pos = UserInputService:GetMouseLocation()
		if input.UserInputType == Enum.UserInputType.Touch then pos = Vector2.new(input.Position.X, input.Position.Y) end
		local ray = cam:ViewportPointToRay(pos.X, pos.Y)
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		rp.FilterDescendantsInstances = { LocalPlayer.Character, S.pasta }
		local res = workspace:Raycast(ray.Origin, ray.Direction * 500, rp)
		if not (res and res.Instance) then return end
		local char = res.Instance:FindFirstAncestorOfClass("Model")
		if not char then return end
		local plr = Players:GetPlayerFromCharacter(char)
		if (plr and plr ~= LocalPlayer) or X.cloneDe(char) then X.tentarTP(char, res.Position) end
	end)
end

task.defer(function()
	local c = KAME.SAVE.dados.config
	if type(c) ~= "table" then return end
	KAME.SAVE.restaurando = true
	if c.kamehameha == true and KAME.habilidade and KAME.habilidade.alternar and not KAME.habilidade.ativo then
		pcall(KAME.habilidade.alternar, true)
	end
	if c.teleporte == true and TELE.habilidade and TELE.habilidade.alternar and not TELE.habilidade.ativo then
		pcall(TELE.habilidade.alternar, true)
	end
	if c.lapseAzul == true and KAME.GOJO and not KAME.GOJO.ativo("Lapse Azul") then
		pcall(KAME.GOJO.alternar, "Lapse Azul", true)
	end
	if c.vazioRoxo == true and KAME.GOJO and not KAME.GOJO.ativo("Vazio Roxo") then
		pcall(KAME.GOJO.alternar, "Vazio Roxo", true)
	end
	KAME.SAVE.restaurando = false
end)

task.defer(function()
	KAME.SAVE.salvarConfig()
	KAME.SAVE.salvar("favoritos", function() return { favoritos = favList } end)
	KAME.SAVE.salvar("posicoes", function() return KAME.SAVE.dados.posicoes end)
end)

;(function()
	if not (WebSocket and WebSocket.connect) then
		warn("[EMOTZ NET] Seu executor não tem WebSocket.connect")
		return
	end
	local HttpService = game:GetService("HttpService")
	local NET_URL = "wss://emotz-relay.onrender.com"
	local ROOM = "emotz_" .. game.PlaceId .. "_" .. game.JobId
	local SEND_DT, TIMEOUT = 0.1, 6
	local remotos, criando = {}, {}
	local ws

	local DEBUG = true
	local ultimoLog = {}
	local function dlog(chave, ...)
		if not DEBUG then return end
		local agora = os.clock()
		if ultimoLog[chave] and agora - ultimoLog[chave] < 5 then return end
		ultimoLog[chave] = agora
		print("[EMOTZ NET]", ...)
	end
	dlog("sala", "sala:", ROOM)

	local function CS() return _G.__ClonesHands end

	local clamp, sin, rad = math.clamp, math.sin, math.rad
	local CFG = { aceitarItens = true }
	local X_PERIODO = 2

	local pastaFx
	local function pastaFxRemoto()
		if not (pastaFx and pastaFx.Parent) then
			pastaFx = Instance.new("Folder")
			pastaFx.Name = "EmotzFxRemoto"
			pastaFx.Parent = workspace
		end
		return pastaFx
	end

	local CHAVES_RUNTIME = {
		somInst = true, inicioReal = true, disparou = true, timerAnt = true,
		itens = true, itensVisAtual = true,
	}

	local function sanear(v, prof, cont)
		local tv = type(v)
		if tv == "number" then
			if v ~= v or v == math.huge or v == -math.huge then return nil end
			return v
		elseif tv == "boolean" then
			return v
		elseif tv == "string" then
			if #v > 200 then return nil end
			return v
		elseif tv ~= "table" or prof > 8 then
			return nil
		end
		cont.n += 1
		if cont.n > 6000 then return nil end

		local temTexto, maxI = false, 0
		for k in pairs(v) do
			cont.n += 1
			if type(k) == "string" then
				temTexto = true
			elseif type(k) == "number" and k >= 1 and k % 1 == 0 and k > maxI then
				maxI = k
			end
		end
		if cont.n > 6000 then return nil end

		local out = {}
		if temTexto then
			for k, val in pairs(v) do
				if type(k) == "string" and not CHAVES_RUNTIME[k] then
					local s = sanear(val, prof + 1, cont)
					if s ~= nil then out[k] = s end
				end
			end
		else
			if maxI > 64 then return nil end
			for i = 1, maxI do
				local s = sanear(v[i], prof + 1, cont)
				if s == nil then s = 0 end
				out[i] = s
			end
		end
		return out
	end

	local ultimoX, ultimoEmoteX, ultimoSig = 0, nil, ""
	local evPendente, evSeq, evTicks = nil, 0, 0

	local function montarX(emote, agora)
		local x
		local lista, vis
		if emote ~= nil and emote == currentEmote then
			if freezeEmote then
				lista, vis = customPose.itens, customPose.itensVis
			elseif emoteTimer > 0 then
				local d = defaultEmotes[emote]
				if d then lista, vis = d.itens, d.itensVisAtual end
			end
		end
		local itens = lista and ItensEmote.copiar(lista) or {}
		local visN = ItensEmote.visNorm(vis)
		local partes = {}
		for i, it in ipairs(itens) do
			partes[i] = it.tipo .. "|" .. it.id .. "|" .. it.parte .. "|" .. it.tex .. "|"
				.. ((visN and visN[i] == false) and "0" or "1")
		end
		local sig = table.concat(partes, ";")

		if emote ~= nil and (emote ~= ultimoEmoteX or sig ~= ultimoSig or agora - ultimoX >= X_PERIODO) then
			ultimoX = agora
			x = { itens = itens, itensVis = visN, sirT = relaxTempo }
			local d = defaultEmotes[emote]
			if d then
				local s = sanear(d, 0, { n = 0 })
				if s then x.def, x.defNome = s, emote end
			end
		end
		ultimoEmoteX, ultimoSig = emote, sig

		if evTicks > 0 then
			evTicks -= 1
			x = x or {}
			x.ev, x.evSeq = evPendente, evSeq
		end
		return x
	end

	local gSeqVisto, gFimTicks = nil, 99
	local function r3(v) return math.floor(v * 1000 + 0.5) / 1000 end
	local function montarG()
		local G = KAME.GOJO
		if not (G and G.estado) then return nil end
		local ab, seq = G.estado()
		if ab then
			gSeqVisto, gFimTicks = seq, 0
			local look = workspace.CurrentCamera.CFrame.LookVector
			return { s = seq, n = ab.nome, c = ab.controlando == true, l = { r3(look.X), r3(look.Y), r3(look.Z) } }
		end
		if gSeqVisto and gFimTicks < 8 then
			gFimTicks += 1
			return { s = gSeqVisto, n = false, c = false }
		end
		return nil
	end

	_G.__EmotzNet = {
		evento = function(nome)
			if nome == "tp" then
				evSeq += 1
				evPendente = "tp"
				evTicks = 3
			end
		end,
	}

	local function dormirDesligar(r)
		if r.dormir then
			pcall(function() r.dormir.pasta:Destroy() end)
			r.dormir = nil
		end
	end

	local function dormirLigar(r)
		local fx = r.dormir
		if fx and fx.pasta.Parent then return fx end

		local pasta = Instance.new("Folder")
		pasta.Name = "DormirFX"
		pasta.Parent = pastaFxRemoto()

		local ancora = Instance.new("Part")
		ancora.Name = "ZzzAncora"
		ancora.Anchored = true
		ancora.CanCollide = false
		ancora.CanQuery = false
		ancora.CanTouch = false
		ancora.CastShadow = false
		ancora.Massless = true
		ancora.Size = Vector3.new(0.2, 0.2, 0.2)
		ancora.Transparency = 1
		ancora.Parent = pasta

		local zs = {}
		for i = 1, DORMIR.zzzQtd do
			local bb = Instance.new("BillboardGui")
			bb.Name = "Z" .. i
			bb.Adornee = ancora
			bb.Size = UDim2.fromScale(0.5, 0.5)
			bb.LightInfluence = 0
			bb.AlwaysOnTop = false
			bb.MaxDistance = 120
			bb.Parent = ancora

			local lbl = Instance.new("TextLabel")
			lbl.BackgroundTransparency = 1
			lbl.Size = UDim2.fromScale(1, 1)
			lbl.AnchorPoint = Vector2.new(0.5, 0.5)
			lbl.Position = UDim2.fromScale(0.5, 0.5)
			lbl.Text = "Z"
			lbl.Font = Enum.Font.FredokaOne
			lbl.TextScaled = true
			lbl.TextColor3 = DORMIR.zzzCor
			lbl.TextStrokeColor3 = DORMIR.zzzContorno
			lbl.TextStrokeTransparency = 0.2
			lbl.TextTransparency = 1
			lbl.Parent = bb

			zs[i] = { bb = bb, lbl = lbl }
		end

		r.dormir = { pasta = pasta, ancora = ancora, zs = zs }
		return r.dormir
	end

	local function dormirAtualizar(fx, c, tempo)
		local head = c.model:FindFirstChild("Head")
		local torso = c.torso or c.model:FindFirstChild("Torso")
		if not (fx and head and torso and c.root) then return end

		local up = torso.CFrame.UpVector
		local dir = Vector3.new(up.X, 0, up.Z)
		if dir.Magnitude < 0.3 then
			local l = c.root.CFrame.LookVector
			dir = Vector3.new(l.X, 0, l.Z)
		end
		if dir.Magnitude < 0.001 then dir = Vector3.new(0, 0, -1) end
		dir = dir.Unit
		local right = dir:Cross(Vector3.yAxis)

		fx.ancora.CFrame = CFrame.new(head.Position + Vector3.yAxis * 0.9 + dir * 0.2)
		local n = #fx.zs
		for i, z in ipairs(fx.zs) do
			local fase = (tempo / DORMIR.zzzTempo + (i - 1) / n) % 1
			local sobe = fase * DORMIR.zzzAltura
			local lado = sin(fase * 6.28 * 1.5 + i * 1.7) * 0.35 + fase * 0.9
			z.bb.StudsOffsetWorldSpace = Vector3.yAxis * sobe + right * lado + dir * (fase * 0.4)
			local tam = 0.5 + (DORMIR.zzzTamanho - 0.5) * fase
			z.bb.Size = UDim2.fromScale(tam, tam)
			z.lbl.Rotation = sin(fase * 6.28 * 2 + i) * 12
			local a = clamp(fase / 0.15, 0, 1) * clamp((1 - fase) / 0.35, 0, 1)
			z.lbl.TextTransparency = 1 - a
			z.lbl.TextStrokeTransparency = 1 - a * 0.8
		end
	end

	local function relaxDesligar(r)
		if r.relax then
			pcall(function() r.relax.pasta:Destroy() end)
			r.relax = nil
		end
	end

	local function relaxLigar(r, c)
		local fx = r.relax
		if fx and fx.pasta.Parent then return fx end

		local pasta = Instance.new("Folder")
		pasta.Name = "RelaxFX"
		pasta.Parent = pastaFxRemoto()

		local ancora = Instance.new("Part")
		ancora.Name = "RelaxAncora"
		ancora.Anchored = true
		ancora.CanCollide = false
		ancora.CanQuery = false
		ancora.CanTouch = false
		ancora.CastShadow = false
		ancora.Massless = true
		ancora.Size = Vector3.new(0.25, 0.25, 0.25)
		ancora.Transparency = 1
		ancora.Parent = pasta

		local att = Instance.new("Attachment")
		att.Name = "RelaxAtt"
		att.CFrame = CFrame.Angles(rad(90), 0, 0)
		att.Parent = ancora

		local tr0 = RELAX.transparencia
		local function criarEmitter(nome, sizeSeq, speedRange, spread)
			local pe = Instance.new("ParticleEmitter")
			pe.Name = nome
			pe.Texture = RELAX.texturaParticula
			pe.Color = ColorSequence.new(RELAX.cor)
			pe.Size = sizeSeq
			pe.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, tr0),
				NumberSequenceKeypoint.new(0.45, tr0 + 0.15),
				NumberSequenceKeypoint.new(1, 1),
			})
			pe.Lifetime = RELAX.lifetime
			pe.Speed = speedRange
			pe.SpreadAngle = Vector2.new(spread, spread)
			pe.Acceleration = Vector3.new(0, -22, 0)
			pe.Drag = 0.8
			pe.Rate = 0
			pe.Rotation = NumberRange.new(0, 360)
			pe.RotSpeed = NumberRange.new(-60, 60)
			pe.LightEmission = 0.2
			pe.LightInfluence = 0.12
			pe.EmissionDirection = Enum.NormalId.Front
			pe.Enabled = true
			pe.Parent = att
			return pe
		end

		local pe = criarEmitter("Relax", RELAX.partSize, RELAX.speed, RELAX.spread)
		local pe2 = criarEmitter("Relax2", NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.1),
			NumberSequenceKeypoint.new(0.5, 0.16),
			NumberSequenceKeypoint.new(1, 0.04),
		}), NumberRange.new(0.5, 1.6), 8)

		local pocasPasta = Instance.new("Folder")
		pocasPasta.Name = "Pocas"
		pocasPasta.Parent = pasta

		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		rp.FilterDescendantsInstances = { c.model, pastaFxRemoto() }

		r.relax = {
			pasta = pasta, ancora = ancora, pe = pe, pe2 = pe2, pocas = pocasPasta,
			pocasAtivas = {}, acumPoca = 0, rayParams = rp,
		}
		return r.relax
	end

	local function spawnPoca(fx, hitPos, hitNormal, inten)
		while #fx.pocasAtivas >= RELAX.pocasMax do
			local antiga = table.remove(fx.pocasAtivas, 1)
			if antiga and antiga.Parent then antiga:Destroy() end
		end

		local tam = RELAX.pocaTamanhoMin + (RELAX.pocaTamanhoMax - RELAX.pocaTamanhoMin) * (0.35 + 0.65 * inten)
		tam = tam * (0.85 + math.random() * 0.3)

		local poca = Instance.new("Part")
		poca.Name = "Poca"
		poca.Anchored = true
		poca.CanCollide = false
		poca.CanQuery = false
		poca.CanTouch = false
		poca.CastShadow = false
		poca.Massless = true
		poca.Material = Enum.Material.SmoothPlastic
		poca.Color = Color3.fromRGB(255, 252, 248)
		poca.Transparency = 1
		poca.Size = Vector3.new(tam, 0.04, tam)

		local up = hitNormal.Magnitude > 0.01 and hitNormal.Unit or Vector3.yAxis
		local cf = CFrame.lookAt(hitPos + up * 0.025, hitPos + up * 0.025 + up)
		poca.CFrame = cf * CFrame.Angles(rad(-90), rad(math.random() * 360), 0)
		poca.Parent = fx.pocas

		local trBase = RELAX.transparencia
		local decal = Instance.new("Decal")
		decal.Name = "Textura"
		decal.Face = Enum.NormalId.Top
		decal.Texture = RELAX.texturaChao
		decal.Transparency = trBase
		decal.Parent = poca

		table.insert(fx.pocasAtivas, poca)

		local dur = RELAX.pocaDuracao * (0.85 + math.random() * 0.3)
		task.spawn(function()
			local t0 = tick()
			while poca.Parent do
				local t = tick() - t0
				if t >= dur then break end
				local fade = clamp((t - dur * 0.55) / (dur * 0.45), 0, 1)
				decal.Transparency = trBase + (1 - trBase) * fade
				local s = 1 - 0.25 * fade
				poca.Size = Vector3.new(tam * s, 0.04, tam * s)
				task.wait(0.08)
			end
			if poca.Parent then poca:Destroy() end
			local i = table.find(fx.pocasAtivas, poca)
			if i then table.remove(fx.pocasAtivas, i) end
		end)
	end

	local function relaxAtualizar(fx, c, inten, dt)
		local torsoPart = c.model:FindFirstChild("Torso")
		if not torsoPart then return end

		local origem = torsoPart.CFrame * CFrame.new(0, -0.85, -0.55)
		fx.ancora.CFrame = origem

		local rate = RELAX.minRate + (RELAX.maxRate - RELAX.minRate) * inten
		fx.pe.Rate = rate
		fx.pe2.Rate = rate * 0.55

		local velExtra = 0.6 * inten
		fx.pe.Acceleration = Vector3.new(0, -22 - 6 * inten, 0)
		fx.pe.Speed = NumberRange.new(0.8 + velExtra * 0.3, 2.2 + velExtra)
		fx.pe2.Speed = NumberRange.new(0.5 + velExtra * 0.2, 1.6 + velExtra * 0.7)
		fx.pe.SpreadAngle = Vector2.new(RELAX.spread, RELAX.spread)
		fx.pe2.SpreadAngle = Vector2.new(8, 8)

		fx.acumPoca += dt or 0.03
		local intervalo = RELAX.pocaSpawnInterval / (0.4 + 0.6 * inten)
		if fx.acumPoca >= intervalo then
			fx.acumPoca = 0
			local look = torsoPart.CFrame.LookVector
			local right = torsoPart.CFrame.RightVector
			for _ = 1, (inten > 0.6 and 2 or 1) do
				local ox = (math.random() - 0.5) * 0.55
				local oz = -0.15 - math.random() * 0.45
				local origemRay = origem.Position + right * ox + look * oz + Vector3.yAxis * 0.15
				local hit = workspace:Raycast(origemRay, Vector3.new(0, -8, 0), fx.rayParams)
				if hit then spawnPoca(fx, hit.Position, hit.Normal, inten) end
			end
		end
	end

	local function fxAtualizar(r, c, dt)
		local emote = r.emote

		if emote ~= nil and DORMIR.emotes[emote] then
			dormirAtualizar(dormirLigar(r), c, tick())
		elseif r.dormir then
			dormirDesligar(r)
		end

		if emote == "Relaxar" then
			r.sirTempo = (r.sirTempo or 0) + dt
			if r.sirTempo > RELAX.delay then
				local inten = clamp((r.sirTempo - RELAX.delay) / RELAX.buildup, 0, 1)
				relaxAtualizar(relaxLigar(r, c), c, inten, dt)
				if inten >= 1 and not r.sirSom then
					r.sirSom = true
					local s = Instance.new("Sound")
					s.Name = "RelaxNivel3"
					s.SoundId = RELAX.soundId
					s.Volume = RELAX.soundVolume or 0.5
					s.RollOffMode = Enum.RollOffMode.InverseTapered
					s.MaxDistance = 80
					s.Parent = c.root
					s:Play()
					game:GetService("Debris"):AddItem(s, 12)
				end
			end
		else
			r.sirTempo, r.sirSom = 0, false
			if r.relax then relaxDesligar(r) end
		end
	end

	local function itensAtualizar(r, c)
		if not CFG.aceitarItens then return end
		local lista = (r.emote ~= nil) and r.itensLista or nil
		if not r.itensMgr then
			if not lista or #lista == 0 then return end
			r.itensMgr = ItensEmote.novo("weld", ItensEmote.parteDoChar)
		end
		r.itensMgr.sincronizar(c.model, lista)
		r.itensMgr.atualizar(lista, r.itensVis)
	end

	local function numFinito(v)
		v = tonumber(v)
		if v == nil or v ~= v or v == math.huge or v == -math.huge then return nil end
		return v
	end

	local function gojoLimpar(r)
		local G = KAME.GOJO
		if r.gojoCtx and G and G.pararRemoto then pcall(G.pararRemoto, r.gojoCtx) end
		r.gojoCtx, r.gojoSeq = nil, nil
	end

	local function gojoReceber(r, c, g)
		local G = KAME.GOJO
		if not (G and G.remoto) then return end
		if type(g.s) ~= "number" or g.s ~= g.s then return end
		if g.s ~= r.gojoSeq then
			if r.gojoCtx then pcall(G.pararRemoto, r.gojoCtx) end
			r.gojoCtx = nil
			r.gojoSeq = g.s
			if g.n == "Lapse Azul" or g.n == "Vazio Roxo" then
				r.gojoCtx = G.remoto(g.n, c)
			end
		end
		local ctx = r.gojoCtx
		if not ctx then return end
		if type(g.l) == "table" then
			local lx, ly, lz = numFinito(g.l[1]), numFinito(g.l[2]), numFinito(g.l[3])
			if lx and ly and lz then
				local v = Vector3.new(lx, ly, lz)
				if v.Magnitude > 0.01 then ctx.look = v.Unit end
			end
		end
		if g.n == false then
			ctx.fimEm = ctx.fimEm or (os.clock() + 1)
		elseif g.c == true then
			ctx.viuControle = true
		elseif g.c == false and ctx.viuControle then
			ctx.ab.fire = true
		end
	end

	local function gojoTick(r)
		local ctx = r.gojoCtx
		if not ctx then return end
		if ctx.terminou then
			r.gojoCtx = nil
			return
		end
		local agora = os.clock()
		if (ctx.fimEm and agora > ctx.fimEm) or agora - ctx.ini > 30 then
			local G = KAME.GOJO
			if G and G.pararRemoto then pcall(G.pararRemoto, ctx) end
		end
	end

	local function fxLimpar(r)
		pcall(gojoLimpar, r)
		dormirDesligar(r)
		relaxDesligar(r)
		if r.itensMgr then
			pcall(r.itensMgr.limpar)
			r.itensMgr = nil
		end
	end

	local function evTeleporte(c)
		if not (TELE.fxSaida and TELE.fxChegada) then return end
		local ch, root, hum = c.model, c.root, c.hum
		if not (ch and root and hum) then return end
		pcall(TELE.fxSaida, ch, root, hum)
		task.delay(math.max(TELE.preparo or 0, 0), function()
			if ch.Parent and root.Parent then
				pcall(TELE.fxChegada, ch, root, hum, root.Position)
			end
		end)
	end

	local avisouX = false
	local function aplicarExtra(r, c, x, nome)
		if type(x) ~= "table" then return end
		if not avisouX then
			avisouX = true
			print("[EMOTZ NET] dados extras recebidos de " .. tostring(nome))
		end
		if type(x.def) == "table" and type(x.defNome) == "string" then
			local d = sanear(x.def, 0, { n = 0 })
			if d then c.defRemota, c.defRemotaNome = d, x.defNome end
		end
		if type(x.itens) == "table" then
			r.itensLista = ItensEmote.copiar(x.itens)
			r.itensVis = ItensEmote.visNorm(x.itensVis)
		end
		if type(x.sirT) == "number" and math.abs((r.sirTempo or 0) - x.sirT) > 1 then
			r.sirTempo = x.sirT
		end
		if x.ev == "tp" and type(x.evSeq) == "number" and x.evSeq ~= r.evSeq then
			r.evSeq = x.evSeq
			evTeleporte(c)
		end
	end

	local origDecal = setmetatable({}, { __mode = "k" })
	local function esconderReal(id, esconder)
		local plr = Players:GetPlayerByUserId(id)
		local ch = plr and plr.Character
		if not ch then return end
		for _, d in ipairs(ch:GetDescendants()) do
			if d:IsA("BasePart") then
				d.LocalTransparencyModifier = esconder and 1 or 0
			elseif d:IsA("Decal") or d:IsA("Texture") then
				if esconder then
					if origDecal[d] == nil then origDecal[d] = d.Transparency end
					d.Transparency = 1
				elseif origDecal[d] ~= nil then
					d.Transparency = origDecal[d]
					origDecal[d] = nil
				end
			end
		end
	end

	local LIM_RAG = { Neck = 50, ["Right Shoulder"] = 100, ["Left Shoulder"] = 100, ["Right Hip"] = 80, ["Left Hip"] = 80 }
	local NOMES_R6 = { Head = true, Torso = true, ["Left Arm"] = true, ["Right Arm"] = true, ["Left Leg"] = true, ["Right Leg"] = true }
	local pastaRag

	local function iniciarRag(id, r)
		if r.ragModel then return end
		local plr = Players:GetPlayerByUserId(id)
		local ch = plr and plr.Character
		if not ch then return end
		local raiz = ch:FindFirstChild("HumanoidRootPart")
		local vel = raiz and raiz.AssemblyLinearVelocity or Vector3.new()

		local arq = ch.Archivable
		ch.Archivable = true
		local okc, m = pcall(function() return ch:Clone() end)
		ch.Archivable = arq
		if not okc or not m then return end

		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("LuaSourceContainer") then pcall(function() d:Destroy() end) end
		end
		local humC = m:FindFirstChildOfClass("Humanoid")
		if humC then
			humC.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			humC.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
			humC.BreakJointsOnDeath = false
			humC.RequiresNeck = false
			humC.MaxHealth = 1e9
			humC.Health = 1e9
			humC.AutoRotate = false
			humC.PlatformStand = true
			pcall(function() humC.EvaluateStateMachine = false end)
			pcall(function() humC:ChangeState(Enum.HumanoidStateType.Physics) end)
			r.ragHum = humC
		end

		for _, pc in ipairs(m:GetChildren()) do
			if pc:IsA("BasePart") then
				pc.Anchored = false
				pc.AssemblyLinearVelocity = vel
				if pc.Name == "HumanoidRootPart" then
					pc.CanCollide = false
				elseif NOMES_R6[pc.Name] then
					pc.CanCollide = true
				end
			end
		end

		local juntas = {}
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("Motor6D") and d.Part0 and d.Part1
				and d.Part0.Name ~= "HumanoidRootPart" and d.Part1.Name ~= "HumanoidRootPart"
				and d.Part0.Parent == m and d.Part1.Parent == m then
				local a0 = Instance.new("Attachment")
				a0.CFrame = d.C0
				a0.Parent = d.Part0
				local a1 = Instance.new("Attachment")
				a1.CFrame = d.C1
				a1.Parent = d.Part1
				local bs = Instance.new("BallSocketConstraint")
				bs.Attachment0, bs.Attachment1 = a0, a1
				bs.LimitsEnabled = true
				bs.UpperAngle = LIM_RAG[d.Name] or 70
				bs.TwistLimitsEnabled = true
				bs.TwistLowerAngle, bs.TwistUpperAngle = -40, 40
				bs.Restitution = 0
				bs.Parent = d.Part0
				d.Enabled = false
				juntas[d.Part0] = true
				juntas[d.Part1] = true
			end
		end

		local lista = {}
		for pc in pairs(juntas) do lista[#lista + 1] = pc end
		for i = 1, #lista do
			for j = i + 1, #lista do
				local nc = Instance.new("NoCollisionConstraint")
				nc.Part0, nc.Part1 = lista[i], lista[j]
				nc.Parent = lista[i]
			end
		end

		if not (pastaRag and pastaRag.Parent) then
			pastaRag = Instance.new("Folder")
			pastaRag.Name = "EmotzRagRemoto"
			pastaRag.Parent = workspace
		end
		m.Name = "RagRemoto" .. id
		m.Parent = pastaRag
		r.ragModel = m
		r.ragInicio = os.clock()
		pcall(esconderReal, id, true)
	end

	local function pararRag(id, r)
		if r.ragModel then
			pcall(function() r.ragModel:Destroy() end)
			r.ragModel = nil
		end
		pcall(esconderReal, id, false)
	end

	local function removerRemoto(id)
		local r = remotos[id]
		if not r then return end
		remotos[id] = nil
		pcall(fxLimpar, r)
		if r.ragModel then pararRag(id, r) end
		if not r.c.real then pcall(esconderReal, id, false) end
		local cs = CS()
		if cs and r.c then pcall(cs.remover, r.c.id) end
	end

	local function receber(raw)
		local ok, m = pcall(HttpService.JSONDecode, HttpService, raw)
		if not ok or type(m) ~= "table" or m.id == LocalPlayer.UserId then return end
		if m.type == "bye" then removerRemoto(m.id) return end
		if type(m.cf) ~= "table" or #m.cf ~= 12 then dlog("badcf", "pacote com cf inválido ignorado") return end

		local r = remotos[m.id]
		if not r then
			if criando[m.id] then return end
			local cs = CS()
			if not cs then dlog("nocs", "recebi dados mas _G.__ClonesHands é nil") return end
			local plr = Players:GetPlayerByUserId(m.id)
			local ch = plr and plr.Character
			local hum = ch and ch:FindFirstChildOfClass("Humanoid")
			if not hum then dlog("nohum" .. tostring(m.id), "player/personagem de", tostring(m.name), "não encontrado neste servidor (servidor diferente?)") return end

			criando[m.id] = true
			local c
			if hum.RigType == Enum.HumanoidRigType.R6 then
				c = cs.adotar(ch)
			else
				local okc = cs.criar(tostring(m.id))
				if okc then
					local todos = cs.todos()
					c = todos[#todos]
					if c then
						c.remoto, c.seguir = true, false
						c.root.Anchored = true
					end
				end
			end
			criando[m.id] = nil
			if not c then dlog("noclone" .. tostring(m.id), "falha ao criar/adotar clone de", tostring(m.name)) return end
			print("[EMOTZ NET] jogador conectado:", tostring(m.name))
			c.nome = m.name or ("Player " .. m.id)
			r = { c = c }
			remotos[m.id] = r
		end
		r.cf = CFrame.new(table.unpack(m.cf))
		r.emote = m.emote
		r.vv = tonumber(m.vv)
		r.rag = m.rag == true
		r.t = os.clock()
		do
			local c2 = r.c
			local ap, pg = m.ap, m.pg
			if type(ap) == "table" and type(ap.yaw) == "number" and type(ap.pitch) == "number" then
				c2.aim = { yaw = ap.yaw, pitch = ap.pitch }
			else
				c2.aim = nil
			end
			if type(pg) == "table" and type(pg.ad) == "table" and type(pg.ae) == "table" then
				local function v3(t) return Vector3.new(tonumber(t[1]) or 0, tonumber(t[2]) or 0, tonumber(t[3]) or 0) end
				c2.pegar = { d = pg.d == true, e = pg.e == true, p = pg.p == true, ad = v3(pg.ad), ae = v3(pg.ae) }
			else
				c2.pegar = nil
			end
		end
		if m.x ~= nil then pcall(aplicarExtra, r, r.c, m.x, m.name) end
		r.c.locoOn = (m.lo == true)
		if type(m.g) == "table" then pcall(gojoReceber, r, r.c, m.g) end
	end

	local function conectar()
		dlog("tentando", "conectando em", NET_URL, "(relay no Render pode demorar até 60s pra acordar)")
		local ok, sock = pcall(function() return WebSocket.connect(NET_URL) end)
		if not ok or not sock then
			dlog("falhou", "falha ao conectar:", tostring(sock))
			return nil
		end
		print("[EMOTZ NET] conectado ✔ | sala:", ROOM)
		sock.OnMessage:Connect(receber)
		sock.OnClose:Connect(function() print("[EMOTZ NET] conexão caiu, reconectando..."); ws = nil end)
		return sock
	end

	task.spawn(function()
		while true do
			if not ws then ws = conectar() end
			task.wait(3)
		end
	end)

	local acum = 0
	RunService.Heartbeat:Connect(function(dt)
		acum += dt
		if acum < SEND_DT or not ws then return end
		acum = 0
		local char = LocalPlayer.Character
		local raiz = char and char:FindFirstChild("HumanoidRootPart")
		if not raiz then return end
		local emote = currentEmote
		if not emote and apontarCamera then emote = "Apontar" end
		local rag = false
		pcall(function() rag = Ragdoll.isOn() == true end)
		local ap, pg
		pcall(function()
			if currentEmote ~= nil then return end
			if Pegar.ativo then
				pg = {
					d = Pegar.usaDireita == true, e = Pegar.usaEsquerda == true, p = Pegar.pesado == true,
					ad = { Pegar.alvoDir.X, Pegar.alvoDir.Y, Pegar.alvoDir.Z },
					ae = { Pegar.alvoEsq.X, Pegar.alvoEsq.Y, Pegar.alvoEsq.Z },
				}
			elseif apontarCamera then
				local look = workspace.CurrentCamera.CFrame.LookVector
				local cf = raiz.CFrame
				local rc, uc, fc = look:Dot(cf.RightVector), look:Dot(cf.UpVector), look:Dot(cf.LookVector)
				local pitch = math.atan2(uc, math.sqrt(rc ^ 2 + fc ^ 2))
				local yaw = math.atan2(rc, fc)
				ap = {
					yaw = math.clamp(yaw, -math.rad(APONTAR_MAX_YAW), math.rad(APONTAR_MAX_YAW)),
					pitch = math.clamp(pitch, -math.rad(APONTAR_MAX_PITCH), math.rad(APONTAR_MAX_PITCH)),
				}
			end
		end)
		local x
		local okx, resx = pcall(montarX, emote, os.clock())
		if okx then x = resx end
		local g
		local okg, resg = pcall(montarG)
		if okg then g = resg end
		local lo = false
		pcall(function() lo = KAME.LOCO ~= nil and KAME.LOCO.ativo == true end)
		local vv = KAME.velParMult and KAME.velParMult() or nil
		if vv == 1 then vv = nil end
		local payload = {
			room = ROOM, id = LocalPlayer.UserId, name = LocalPlayer.Name,
			cf = { raiz.CFrame:GetComponents() }, emote = emote, rag = rag, x = x, ap = ap, pg = pg,
			lo = lo, g = g, vv = vv,
		}
		local okE, js = pcall(HttpService.JSONEncode, HttpService, payload)
		if not okE then
			payload.x = nil
			okE, js = pcall(HttpService.JSONEncode, HttpService, payload)
		end
		if okE then pcall(function() ws:Send(js) end) end
	end)

	local tEsconder = 0
	RunService.RenderStepped:Connect(function(dtR)
		local cs = CS()
		if not cs then return end
		local refrescar = os.clock() - tEsconder > 0.5
		if refrescar then tEsconder = os.clock() end
		for id, r in pairs(remotos) do
			local c = r.c
			local plr = Players:GetPlayerByUserId(id)
			if os.clock() - (r.t or 0) > TIMEOUT
				or not (c.model and c.model.Parent)
				or (c.real and (not plr or plr.Character ~= c.model)) then
				removerRemoto(id)
			else
				if not c.real and r.cf then
					if refrescar then pcall(esconderReal, id, true) end
					local antes = c.root.Position
					if (r.cf.Position - antes).Magnitude > 12 then
						c.root.CFrame = r.cf
					else
						c.root.CFrame = c.root.CFrame:Lerp(r.cf, 0.35)
					end
					local d = (c.root.Position - antes).Magnitude
					c.movendo = d > 0.05 and d < 12
				end
				c.velRemota = r.vv
				if c.emote ~= r.emote then cs.setEmote(c.id, r.emote) end
				if r.emote == nil then c.defRemota, c.defRemotaNome = nil, nil end
				pcall(fxAtualizar, r, c, dtR)
				pcall(gojoTick, r)
				pcall(itensAtualizar, r, c)
				if c.real then
					if r.ragModel then
						pcall(function()
							local ch = plr and plr.Character
							local rt = ch and ch:FindFirstChild("Torso")
							local ct = r.ragModel:FindFirstChild("Torso")
							if rt and ct then
								local delta = rt.Position - ct.Position
								if delta.Magnitude > 6 then
									r.ragModel:PivotTo(r.ragModel:GetPivot() + delta)
								else
									ct.AssemblyLinearVelocity = rt.AssemblyLinearVelocity + delta * 10
								end
							end
							if r.ragHum and r.ragHum.PlatformStand == false then r.ragHum.PlatformStand = true end
							for _, pc in ipairs(r.ragModel:GetChildren()) do
								if pc:IsA("BasePart") and NOMES_R6[pc.Name] and not pc.CanCollide then
									pc.CanCollide = true
								end
							end
						end)
					end
					if r.rag and not r.ragModel then pcall(iniciarRag, id, r) end
					if r.ragModel and (not r.rag or os.clock() - (r.ragInicio or 0) > 60) then pararRag(id, r) end
				end
			end
		end
	end)
end)()
