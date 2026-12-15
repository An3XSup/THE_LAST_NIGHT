-- LobbyManager.lua
-- Módulo (ModuleScript) — lógica do lobby: criar partida, entrar, convite, sair.

local Config = require(game.ReplicatedStorage.Config)
local EventBus = require(game.ReplicatedStorage.EventBus)
local GameState = require(game.ReplicatedStorage.GameState)

local GS = GameState:Get()

local matches = {}

local function broadcast(match)
	local RE = GS.ServerUpdateRE
	if RE then
		RE:FireAllClients({Event = "LobbyUpdate", Match = match})
	end
end

local function countPlayers(playerTable)
	local count = 0
	for _ in pairs(playerTable) do
		count = count + 1
	end
	return count
end

local function addPlayer(match, player)
	match.Players[player] = {
		Alive = true,
		Dead = false,
		Hidden = false,
		Health = 100,
	}
end

local function findMatchByPlayer(player)
	for _, match in pairs(matches) do
		if match.Players[player] then
			return match
		end
	end
	return nil
end

local function findMatchByCode(code)
	return matches[code]
end

local function setup()
	local RECreate = game.ReplicatedStorage:WaitForChild("RE_CreateMatch")
	local REJoin = game.ReplicatedStorage:WaitForChild("RE_JoinMatch")
	local REInvite = game.ReplicatedStorage:WaitForChild("RE_Invite")
	local RELeave = game.ReplicatedStorage:WaitForChild("RE_Leave")

	RECreate.OnServerEvent:Connect(function(player, mode)
		mode = mode or "public"
		local code = string.format("%06d", math.random(100000, 999999))
		local match = {
			Code = code,
			Mode = mode,
			State = "Lobby",
			Players = {},
			Invites = {},
		}
		addPlayer(match, player)
		matches[code] = match
		broadcast(match)
		EventBus:Emit("MatchCreated", match)
	end)

	REJoin.OnServerEvent:Connect(function(player, code)
		local match = findMatchByCode(code)
		if not match then
			return
		end
		if match.Players[player] then
			return
		end
		if countPlayers(match.Players) >= Config.MaxPlayers then
			return
		end
		addPlayer(match, player)
		broadcast(match)
		EventBus:Emit("PlayerJoined", player, match)
	end)

	REInvite.OnServerEvent:Connect(function(player, userId)
		local match = findMatchByPlayer(player)
		if not match then
			return
		end
		if not userId or not userId.UserId then
			return
		end
		if not match.Invites[userId.UserId] then
			match.Invites[userId.UserId] = true
			broadcast(match)
		end
	end)

	RELeave.OnServerEvent:Connect(function(player)
		local match = findMatchByPlayer(player)
		if not match then
			return
		end
		match.Players[player] = nil
		matches[match.Code] = nil
		broadcast(match)
		EventBus:Emit("PlayerLeft", player, match)
	end)
end

function LobbyManager.Init()
	task.spawn(setup)
end

return LobbyManager
