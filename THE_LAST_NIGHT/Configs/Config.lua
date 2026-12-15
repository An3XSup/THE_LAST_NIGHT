-- Config.lua
-- Configuração global do jogo THE LAST NIGHT
-- Colocar em: ReplicatedStorage (via Roblox Project) ou em ReplicatedStorage/Configs

local Config = {}

Config.GameName = "THE LAST NIGHT"

Config.MaxPlayers = 6
Config.MinPlayersToStart = 1

-- RemoteEvents
Config.RemoteEvents = {
	ServerToClient = "RE_ServerUpdate",
	ClientToServer = {
		"RE_CreateMatch",
		"RE_JoinMatch",
		"RE_Invite",
		"RE_Leave",
		"RE_StartMatch",
		"RE_RequestRevive",
	},
}

-- Missões da história
Config.Missions = {
	{ Id = "M1", Name = "A Porta da Recepção", Objective = "Entrar na Recepção" },
	{ Id = "M2", Name = "A Chave da Recepção", Objective = "Obter a chave da recepção" },
	{ Id = "M3", Name = "Restaurar a Energia", Objective = "Restaurar a energia elétrica" },
	{ Id = "M4", Name = "Documentos Secretos", Objective = "Encontrar os documentos secretos" },
	{ Id = "M5", Name = "O Código do Laboratório", Objective = "Descobrir o código do laboratório" },
	{ Id = "M6", Name = "Acesso ao Subsolo", Objective = "Abrir o acesso ao subsolo" },
	{ Id = "M7", Name = "A Origem da Criatura", Objective = "Descobrir a origem da criatura" },
	{ Id = "M8", Name = "A Saída", Objective = "Encontrar a saída" },
}

-- Eventos de susto
Config.ScareEvents = {
	"DoorOpensAlone",
	"LightFlicker",
	"ObjectFalls",
	"FootstepsBehind",
	"Silhouette",
	"MysteriousVoice",
	"Elevator",
	"MonsterAppearance",
	"SuddenSound",
	"AloneEvent",
}

-- Monstro principal
Config.Monster = {
	Name = "The Watcher",
	States = { "Patrol", "Investigation", "Chase", "Search", "Vanishing", "Attack" },
	MaxSpeed = 14,
	SightRadius = 45,
	HearRadius = 32,
	CaptureRange = 6,
}

-- Finais possíveis
Config.Endings = {
	{ Id = "Escape", Name = "O Jogador Escapa" },
	{ Id = "Experiments", Name = "Experimentos Secretos" },
	{ Id = "Origin", Name = "Origem da Criatura" },
	{ Id = "Loop", Name = "O Jogo Recomeça" },
}

return Config
