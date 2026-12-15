-- GameState.lua
-- Estado global compartilhado entre os módulos do servidor.

local GameState = {}
GameState.__index = GameState

local state = {
	Lobby = nil,
	Match = nil,
	World = nil,
	Monster = nil,
	Missions = {},
	Survival = {},
	Flags = {},
	Players = {},
	Inventories = {},
}

function GameState:Get()
	return state
end

function GameState:Set(key, value)
	state[key] = value
	return value
end

return GameState
