-- Persistence.lua
-- Módulo (ModuleScript) — persistência de dados com DataStoreService.

local DataStoreService = game:GetService("DataStoreService")

local Persistence = {}

local profilesStore = DataStoreService:GetDataStore("THE_LAST_NIGHT_Profiles")

local function profileKey(player)
	return "player_" .. tostring(player.UserId)
end

local function defaultProfile()
	return {
		Wins = 0,
		Defeats = 0,
		TotalTimeSurvived = 0,
		Experience = 0,
		Achievements = {},
		UnlockedItems = {},
	}
end

local function LoadProfile(player)
	local key = profileKey(player)
	local ok, result = pcall(function()
		return profilesStore:GetAsync(key)
	end)
	if ok and result then
		return result
	end
	return defaultProfile()
end

local function SaveProfile(player, profile)
	local key = profileKey(player)
	local ok = pcall(function()
		profilesStore:UpdateAsync(key, function(old)
			return profile
		end)
	end)
	if not ok then
		warn("Falha ao salvar perfil de " .. tostring(player))
	end
end

function Persistence.GetProfile(player)
	return LoadProfile(player)
end

-- Registra o resultado de uma partida
function Persistence:FinishMatch(match)
	if not match then
		return
	end
	local result = match.Result or "Defeat"
	local survivors = 0
	if match.Players then
		for _, ps in pairs(match.Players) do
			if ps and ps.Alive then
				survivors = survivors + 1
			end
		end
	end
	for player in pairs(match.Players or {}) do
		local profile = LoadProfile(player)
		if result == "Escape" then
			profile.Wins = profile.Wins + 1
		else
			profile.Defeats = profile.Defeats + 1
		end
		profile.TotalTimeSurvived = profile.TotalTimeSurvived + math.max(0, (match.EndTime or os.clock() or 0) - (match.StartTime or os.clock() or 0))
		profile.Experience = profile.Experience + (result == "Escape" and 100 or 50)
		-- Conquistas simples
		if survivors > 0 and result == "Escape" then
			profile.Achievements = profile.Achievements or {}
			profile.Achievements["TodosSobraram"] = true
		end
		SaveProfile(player, profile)
	end
end

return Persistence
