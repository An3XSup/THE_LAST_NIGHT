-- MonsterAI.lua
-- Módulo (ModuleScript) — inteligência artificial do THE WATCHER.
-- Estados: Patrol, Investigation, Chase, Search, Vanishing, Attack.

local Config = require(game.ReplicatedStorage.Config)
local EventBus = require(game.ReplicatedStorage.EventBus)
local GameState = require(game.ReplicatedStorage.GameState)

local GS = GameState:Get()

local MonsterAI = {}

-- Pontos de patrulha
local PATROL_POINTS = {
	Vector3.new(5, 1, 5), Vector3.new(-5, 1, 5), Vector3.new(5, 1, -5),
	Vector3.new(-5, 1, -5), Vector3.new(0, 1, 0), Vector3.new(10, 1, 10),
	Vector3.new(-10, 1, -10), Vector3.new(0, 1, -10),
}

local monsterModel = nil
local humanoid = nil
local state = "Patrol"
local investigatePos = nil
local isVanishing = false
local playerLastPos = {}

-- Áudio (substitua pelos assets autorizados em Assets/Sounds)
local SoundIds = {
	Breath = "rbxassetid://10000001",
	Steps = "rbxassetid://10000002",
	Chase = "rbxassetid://10000003",
	Attack = "rbxassetid://10000004",
}

local function playSound(id: string, position: Vector3)
	local sound = Instance.new("Sound")
	sound.SoundId = id
	sound.Volume = 0.7
	local part = Instance.new("Part")
	part.Size = Vector3.new(0.5, 0.5, 0.5)
	part.Position = position
	part.CanCollide = false
	part.Parent = workspace
	sound.Parent = part
	task.wait(0.1)
	sound:Play()
	task.wait(1)
	sound:Stop()
	sound.Parent:Destroy()
	part:Destroy()
end

-- Cria o modelo do monstro (corpo humanoide alto, rosto deformado, olhos brilhantes)
local function createMonsterModel()
	local model = Instance.new("Model")
	model.Name = Config.Monster.Name
	model.Parent = workspace

	local function addPart(name: string, size: Vector3, position: Vector3, color: Color3, transparency: number?)
		local part = Instance.new("Part")
		part.Name = name
		part.Size = size
		part.Position = position
		part.Anchored = true
		part.CanCollide = true
		part.Color = color
		part.Transparency = transparency or 0
		part.Parent = model
		return part
	end

	local bodyColor = Color3.fromRGB(15, 15, 18)
	addPart("Torso", Vector3.new(2, 2.5, 1), Vector3.new(0, 3.5, 0), bodyColor)
	addPart("Head", Vector3.new(1.5, 1.5, 1), Vector3.new(0, 6, 0), bodyColor)
	addPart("EyeL", Vector3.new(0.4, 0.4, 0.1), Vector3.new(-0.4, 6.2, 0.7), Color3.fromRGB(255, 0, 0))
	addPart("EyeR", Vector3.new(0.4, 0.4, 0.1), Vector3.new(0.4, 6.2, 0.7), Color3.fromRGB(255, 0, 0))

	local hum = Instance.new("Humanoid")
	hum.Health = 100
	hum.MaxHealth = 100
	hum.WalkSpeed = Config.Monster.MaxSpeed
	hum.Parent = model
	return model
end

local function getRoot()
	if monsterModel then
		return monsterModel:GetRootPart()
	end
	return nil
end

local function spawnMonster()
	if monsterModel then
		return
	end
	local model = createMonsterModel()
	model:SetPrimaryPartCFrame(CFrame.new(Vector3.new(0, 5, 0)))
	monsterModel = model
	GS:Set("Monster", model)
	local hum = model:FindFirstChildOfClass("Humanoid")
	if hum then
		humanoid = hum
	end
	state = "Patrol"
	investigatePos = nil
end

local function despawnMonster()
	if monsterModel then
		monsterModel:Destroy()
		monsterModel = nil
		GS:Set("Monster", nil)
		humanoid = nil
	end
	state = "Patrol"
	investigatePos = nil
end

-- Interface pública
function MonsterAI.NotifyNoise(position: Vector3)
	investigatePos = position
	state = "Investigation"
end

-- Spawn público (usado por eventos de susto)
MonsterAI.PublicSpawn = spawnMonster

-- Navegação via PathfindingService
local pathTarget = nil
local pathIndex = 1
local currentPath = nil

local function computePath(targetPos: Vector3)
	local root = getRoot()
	if not root or not targetPos then
		return
	end
	local path = PathfindingService:CreatePath({AgentRadius = 2, AgentHeight = 5})
	local ok = path:ComputeAsync(root.Position, targetPos)
	if not ok then
		return
	end
	currentPath = path:GetWaypoints()
	pathIndex = 1
end

local function advancePath()
	if not currentPath or pathIndex > #currentPath then
		return
	end
	local wp = currentPath[pathIndex]
	if not humanoid then
		return
	end
	humanoid:MoveTo(wp.Position)
	local root = getRoot()
	if root and (root.Position - wp.Position).Magnitude < 2 then
		pathIndex = pathIndex + 1
	end
end

function MonsterAI.NotifyPlayerHidden(player)
	-- usado quando um jogador se esconde
	-- o monstro entra em estado Search perto da última posição conhecida
end

-- Lista de jogadores vivos
local function alivePlayers()
	local result = {}
	if not GS.Match then
		return result
	end
	for player, ps in pairs(GS.Match.Players) do
		if ps and ps.Alive then
			table.insert(result, player)
		end
	end
	return result
end

-- Procura o jogador mais próximo dentro do raio de visão
local function findVisibleTarget()
	local root = getRoot()
	if not root then
		return nil
	end
	local best = nil
	local bestDist = Config.Monster.SightRadius
	for _, player in ipairs(alivePlayers()) do
		local ps = GS.Match.Players[player]
		if ps and ps.Character then
			local rp = ps.Character:FindFirstChild("HumanoidRootPart")
			if rp then
				local dist = (rp.Position - root.Position).Magnitude
				if dist < bestDist then
					bestDist = dist
					best = player
				end
			end
		end
	end
	return best
end

-- Atualização do estado
local function update()
	if not monsterModel or not humanoid then
		return
	end
	if isVanishing then
		return
	end
	-- 1) Se algum jogador está visível -> Chase
	local targetPlayer = findVisibleTarget()
	if targetPlayer then
		state = "Chase"
		local rp = GS.Match.Players[targetPlayer].Character and GS.Match.Players[targetPlayer].Character:FindFirstChild("HumanoidRootPart")
		if rp then
			computePath(rp.Position)
		end
		-- Se estiver próximo demais, captura
		local root = getRoot()
		if root and rp and (root.Position - rp.Position).Magnitude < Config.Monster.CaptureRange then
			EventBus:Emit("PlayerCaptured", targetPlayer)
		end
		return
	end
	-- 2) Se há investigação em andamento -> Investigation
	if investigatePos then
		state = "Investigation"
		computePath(investigatePos)
		return
	end
	-- 3) Se algum jogador está escondido -> Search (persegue o último conhecido)
	local hiddenPlayer = nil
	for _, player in ipairs(alivePlayers()) do
		local ps = GS.Match.Players[player]
		if ps and ps.Hidden then
			hiddenPlayer = player
			break
		end
	end
	if hiddenPlayer then
		state = "Search"
		local last = playerLastPos[hiddenPlayer] or Vector3.new(0, 1, 0)
		computePath(last)
		return
	end
	-- 4) Patrulha
	state = "Patrol"
	local point = PATROL_POINTS[math.random(1, #PATROL_POINTS)]
	computePath(point)
end

-- Loop principal
local function loop()
	while true do
		task.wait(0.2)
		if not monsterModel then
			task.wait(1)
			continue
		end
		-- Atualiza a última posição conhecida dos jogadores
		for _, player in ipairs(alivePlayers()) do
			local ps = GS.Match.Players[player]
			if ps and ps.Character then
				local rp = ps.Character:FindFirstChild("HumanoidRootPart")
				if rp then
					playerLastPos[player] = rp.Position
				end
			end
		end
		update()
		advancePath()
		-- Passos e respiração aleatórios
		local root = getRoot()
		if root then
			if math.random(1, 5) == 1 then
				playSound(SoundIds.Steps, root.Position + Vector3.new(0, -0.5, 0))
			end
			if math.random(1, 8) == 1 then
				playSound(SoundIds.Breath, root.Position + Vector3.new(0, 0.2, 0))
			end
		end
	end
end

-- Desaparecimento: o monstro some e reaparece em outro local
local function scheduleVanish()
	task.spawn(function()
		isVanishing = true
		despawnMonster()
		task.wait(math.random(4, 10))
		isVanishing = false
		local point = PATROL_POINTS[math.random(1, #PATROL_POINTS)]
		spawnMonster()
		local root = getRoot()
		if root then
			root.CFrame = CFrame.new(point + Vector3.new(0, 5, 0))
		end
	end)
end

local function setup()
	EventBus:On("MatchStarted", function()
		task.spawn(function()
			spawnMonster()
			task.spawn(loop)
			-- reaparece periodicamente
			task.spawn(function()
				while true do
					task.wait(math.random(25, 40))
					scheduleVanish()
				end
			end)
		end)
	end)
end

function MonsterAI.Init()
	setup()
end

return MonsterAI
