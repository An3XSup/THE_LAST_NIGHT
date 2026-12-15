-- AudioManager.lua
-- Módulo (ModuleScript) — sistema de áudio: música de suspense, ventilação,
-- batimentos, respiração do monstro e volume dinâmico conforme proximidade.

local Config = require(game.ReplicatedStorage.Config)
local GameState = require(game.ReplicatedStorage.GameState)

local GS = GameState:Get()

local AudioManager = {}

-- IDs de áudio (substitua pelos assets autorizados em Assets/Sounds)
local SoundIds = {
	Music = "rbxassetid://30000001",
	Wind = "rbxassetid://30000002",
	Ventilation = "rbxassetid://30000003",
	Heartbeat = "rbxassetid://30000004",
	MonsterBreath = "rbxassetid://30000005",
	Persecution = "rbxassetid://30000006",
	Footsteps = "rbxassetid://30000007",
}

local emitter = nil
local sounds = {}

local function createEmitter()
	if emitter then
		return emitter
	end
	local part = Instance.new("Part")
	part.Name = "AudioEmitter"
	part.Size = Vector3.new(0.5, 0.5, 0.5)
	part.Anchored = true
	part.CanCollide = false
	part.Parent = workspace
	emitter = part
	return part
end

local function createSound(name: string, soundId: string)
	local sound = Instance.new("Sound")
	sound.Name = name
	sound.SoundId = soundId
	sound.Volume = 0.5
	sound.Looped = true
	local part = createEmitter()
	sound.Parent = part
	sound:Play()
	table.insert(sounds, sound)
	return sound
end

local function getMonsterRoot()
	if GS.Monster then
		return GS.Monster
	end
	return nil
end

local function getMonsterPosition()
	local m = GS.Monster
	if not m then
		return nil
	end
	if m.GetRootPart then
		local root = m:GetRootPart()
		if root then
			return root.Position
		end
	end
	-- Fallback: primeira parte descendente
	for _, child in ipairs(m:GetChildren()) do
		if child:IsA("BasePart") then
			return child.Position
		end
	end
	return nil
end

local function getPlayerRoots()
	local roots = {}
	if GS.Match then
		for player, ps in pairs(GS.Match.Players) do
			if ps and ps.Alive and ps.Character then
				local rp = ps.Character:FindFirstChild("HumanoidRootPart")
				if rp then
					table.insert(roots, rp)
				end
			end
		end
	end
	return roots
end

local function updateVolumes()
	if #sounds == 0 then
		return
	end
	local maxDist = 60
	for i, sound in ipairs(sounds) do
		-- Volume base
		local vol = 0.5
		local monsterPos = getMonsterPosition()
		if monsterPos then
			for _, root in ipairs(getPlayerRoots()) do
				local dist = (root.Position - monsterPos).Magnitude
				local factor = math.max(0, 1 - dist / maxDist)
				vol = vol * (0.5 + 0.5 * factor)
			end
		end
		-- Batimentos aceleram perto do monstro
		sound.Volume = vol
	end
end

local function loop()
	while true do
		task.wait(1)
		updateVolumes()
	end
end

function AudioManager.Init()
	-- Cria os sons ambientes
	createSound("Music", SoundIds.Music)
	createSound("Wind", SoundIds.Wind)
	createSound("Ventilation", SoundIds.Ventilation)
	createSound("Heartbeat", SoundIds.Heartbeat)
	createSound("MonsterBreath", SoundIds.MonsterBreath)
	createSound("Persecution", SoundIds.Persecution)
	createSound("Footsteps", SoundIds.Footsteps)
	task.spawn(loop)
end

return AudioManager
