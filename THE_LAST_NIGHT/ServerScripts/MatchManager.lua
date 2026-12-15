-- MatchManager.lua
-- Módulo (ModuleScript) — lógica da partida: criação da partida, captura,
-- revive, fim da partida e seleção do final.

local Config = require(game.ReplicatedStorage.Config)
local EventBus = require(game.ReplicatedStorage.EventBus)
local GameState = require(game.ReplicatedStorage.GameState)

local GS = GameState:Get()

local match = nil
local world = nil
local survival = nil
local monster = nil

local ReviveRange = 14

local function broadcastToClients(data)
	local RE = GS.ServerUpdateRE
	if RE then
		RE:FireAllClients(data)
	end
end

local function emitMatchEvent(event, ...)
	local args = { ... }
	EventBus:Emit(event, table.unpack(args))
end

local function setupWorld()
	local okWorld, WorldBuilder = pcall(require, game.ServerScriptService.WorldBuilder)
	if okWorld and WorldBuilder then
		WorldBuilder.Init()
	end
end

local function setupSurvival()
	local okSurv, Survival = pcall(require, game.ServerScriptService.SurvivalSystems)
	if okSurv and Survival then
		Survival.Init()
	end
end

local function setupMonster()
	local okMon, MonsterAI = pcall(require, game.ServerScriptService.MonsterAI)
	if okMon and MonsterAI then
		MonsterAI.Init()
	end
end

local function onMatchCreated(createdMatch)
	match = createdMatch
	match.State = "Running"
	GS:Set("Match", match)
	-- Monta o mundo hospitalar e inicia as sub-sistemas
	setupWorld()
	setupSurvival()
	setupMonster()
	-- Eventos de missões
	local okMis, MissionManager = pcall(require, game.ServerScriptService.MissionManager)
	if okMis and MissionManager then
		MissionManager.Init()
	end
	-- Eventos de susto e áudio
	local okScare, ScareEvents = pcall(require, game.ServerScriptService.ScareEvents)
	if okScare and ScareEvents then
		ScareEvents.Init()
	end
	local okAudio, AudioManager = pcall(require, game.ServerScriptService.AudioManager)
	if okAudio and AudioManager then
		AudioManager.Init()
	end
	-- Desbloqueia a sala inicial para os jogadores
	emitMatchEvent("MatchStarted", match)
	broadcastToClients({Event = "MatchStarted"})
end

local function findAlivePlayers()
	local alive = {}
	if not match then
		return alive
	end
	for player in pairs(match.Players) do
		local ps = match.Players[player]
		if ps and ps.Alive then
			table.insert(alive, player)
		end
	end
	return alive
end

local function endMatch(result)
	if not match then
		return
	end
	match.State = "Ended"
	match.Result = result
	-- Salva o progresso
	local okPersist, Persistence = pcall(require, game.ServerScriptService.Persistence)
	if okPersist and Persistence then
		Persistence:FinishMatch(match)
	end
	-- Notifica todos os clientes
	local RE = GS.ServerUpdateRE
	if RE then
		RE:FireAllClients({Event = "MatchEnded", Result = result})
	end
	EventBus:Emit("MatchEnded", result)
	-- Limpa estado
	match = nil
end

local function onPlayerCaptured(player)
	-- Jogador capturado: marca como morto e verifica se ainda há sobreviventes
	local ps = match and match.Players[player]
	if not ps then
		return
	end
	ps.Alive = false
	ps.Dead = true
	emitMatchEvent("PlayerCaptured", player)
	-- Notifica apenas o jogador capturado
	local RE = GS.ServerUpdateRE
	if RE then
		RE:FireClient(player, {Event = "PlayerCaptured", Player = player})
	end
	-- Se não há jogadores vivos, encerra a partida
	local alive = findAlivePlayers()
	if #alive == 0 then
		endMatch("Defeat")
	end
end

local function onPlayerRevived(player)
	local ps = match and match.Players[player]
	if not ps then
		return
	end
	ps.Alive = true
	ps.Dead = false
	ps.Health = 20
	emitMatchEvent("PlayerRevived", player)
	-- Notifica apenas o jogador revivido
	local RE = GS.ServerUpdateRE
	if RE then
		RE:FireClient(player, {Event = "PlayerRevived", Player = player})
	end
end

local function requestRevive(player)
	-- Encontra o jogador mais próximo de um jogador morto
	local dead = nil
	for p, ps in pairs(match and match.Players or {}) do
		if ps and ps.Dead then
			dead = p
			break
		end
	end
	if not dead then
		return
	end
	local deadRoot = dead.Character and dead.Character:FindFirstChild("HumanoidRootPart")
	if not deadRoot then
		return
	end
	local best = nil
	local bestDist = ReviveRange
	for p, ps in pairs(match.Players) do
		if ps and ps.Alive then
			local root = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
			if root then
				local dist = (root.Position - deadRoot.Position).Magnitude
				if dist < bestDist then
					bestDist = dist
					best = p
				end
			end
		end
	end
	if best then
		-- Teleporta o jogador morto de volta ao lobby do jogo
		local ps = match.Players[dead]
		if ps.Character then
			ps.Character:SetPrimaryPartCFrame(CFrame.new(deadRoot.Position + Vector3.new(0, 5, 0)))
		end
		onPlayerRevived(dead)
	end
end

local function setup()
	-- Escuta a criação de partida
	EventBus:On("MatchCreated", function(createdMatch)
		onMatchCreated(createdMatch)
	end)
	-- Escuta captura
	EventBus:On("PlayerCaptured", function(player)
		onPlayerCaptured(player)
	end)
	-- Escuta revive
	EventBus:On("PlayerRevived", function(player)
		onPlayerRevived(player)
	end)
	-- Solicitação de revive pelo jogador (RemoteEvent RE_RequestRevive)
	local RERevive = game.ReplicatedStorage:WaitForChild("RE_RequestRevive")
	RERevive.OnServerEvent:Connect(function(player)
		requestRevive(player)
	end)
	-- Finais baseados em descobertas
	EventBus:On("ExitOpened", function()
		if match then
			endMatch("Escape")
		end
	end)
	EventBus:On("ExperimentsFound", function()
		if match then
			endMatch("Experiments")
		end
	end)
	EventBus:On("CreatureOriginFound", function()
		if match then
			endMatch("Origin")
		end
	end)
	-- Final da partida
	EventBus:On("MatchEnded", function(result)
		endMatch(result)
	end)
end

function MatchManager.Init()
	task.spawn(setup)
end

return MatchManager
