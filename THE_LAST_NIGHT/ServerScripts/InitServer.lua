-- InitServer.lua
-- Script (não ModuleScript) localizado em ServerScriptService.
-- Cria os RemoteEvents e inicia os módulos de servidor.

local Config = require(game.ReplicatedStorage.Config)
local GameState = require(game.ReplicatedStorage.GameState)

local function createRemoteEvent(name: string): Instance
	local re = Instance.new("RemoteEvent")
	re.Name = name
	re.Parent = game.ReplicatedStorage
	return re
end

-- RemoteEvent do servidor para o cliente
local serverToClient = createRemoteEvent(Config.RemoteEvents.ServerToClient)

-- Eventos do cliente para o servidor
for _, name in ipairs(Config.RemoteEvents.ClientToServer) do
	createRemoteEvent(name)
end

-- Registra o RemoteEvent para broadcast
GameState:Set("ServerUpdateRE", serverToClient)

-- Carrega e inicializa os módulos de servidor (todos são ModuleScripts
-- localizados na pasta ServerScriptService).
local function loadModule(name: string)
	local ok, mod = pcall(require, game.ServerScriptService[name])
	if ok and mod then
		return mod
	end
	return nil
end

local modules = {
	"LobbyManager",
	"MatchManager",
	"WorldBuilder",
	"MonsterAI",
	"ScareEvents",
	"AudioManager",
	"MissionManager",
	"SurvivalSystems",
	"Persistence",
}

for _, name in ipairs(modules) do
	local mod = loadModule(name)
	if mod and mod.Init then
		task.spawn(function()
			mod.Init()
		end)
	end
end
