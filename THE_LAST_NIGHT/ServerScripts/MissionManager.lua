-- MissionManager.lua
-- Módulo (ModuleScript) — gerencia as missões e expõe o objetivo atual.

local Config = require(game.ReplicatedStorage.Config)
local EventBus = require(game.ReplicatedStorage.EventBus)
local GameState = require(game.ReplicatedStorage.GameState)

local GS = GameState:Get()

local MissionManager = {}

local function getInventories()
	return GS:Get().Inventories or {}
end

local function hasInventoryItem(_player, itemName)
	local inventories = getInventories()
	for _, items in pairs(inventories) do
		for _, item in ipairs(items) do
			if item == itemName then
				return true
			end
		end
	end
	return false
end

local function getFlag(name: string)
	return (GS.Flags or {})[name]
end

-- Verifica se uma missão está concluída
local function checkMission(missionId: string): boolean
	if missionId == "M1" then
		return getFlag("RecepçãoEntered") == true
	end
	if missionId == "M2" then
		return hasInventoryItem(nil, "Chave_Recepção")
	end
	if missionId == "M3" then
		return getFlag("PowerOn") == true
	end
	if missionId == "M4" then
		return hasInventoryItem(nil, "DocumentoSecreto1")
			and hasInventoryItem(nil, "DocumentoSecreto2")
			and hasInventoryItem(nil, "DocumentoSecreto3")
	end
	if missionId == "M5" then
		return hasInventoryItem(nil, "CodigoLaboratorio")
	end
	if missionId == "M6" then
		return hasInventoryItem(nil, "Chave_SubSolo")
	end
	if missionId == "M7" then
		return hasInventoryItem(nil, "DocumentoOrigem")
	end
	if missionId == "M8" then
		return getFlag("ExitOpened") == true
	end
	return false
end

-- Atualiza o estado das missões e emite o objetivo atual
local function updateMissions()
	local completed = {}
	for _, mission in ipairs(Config.Missions) do
		if not completed[mission.Id] and checkMission(mission.Id) then
			completed[mission.Id] = true
		end
	end
	-- Emite objetivo atual (próxima missão não concluída)
	local current = nil
	for _, mission in ipairs(Config.Missions) do
		if not completed[mission.Id] then
			current = mission
			break
		end
	end
	if current then
		local objective = current.Objective
		EventBus:Emit("ObjectiveChanged", objective)
		local RE = GS.ServerUpdateRE
		if RE then
			RE:FireAllClients({Event = "ObjectiveChanged", Objective = objective})
		end
	end
end

local function loop()
	while true do
		task.wait(1)
		updateMissions()
	end
end

local function setup()
	EventBus:On("MatchStarted", function()
		task.spawn(loop)
	end)
end

function MissionManager.Init()
	setup()
end

return MissionManager
