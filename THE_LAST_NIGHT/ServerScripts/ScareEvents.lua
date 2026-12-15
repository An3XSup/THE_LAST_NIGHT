-- ScareEvents.lua
-- Módulo (ModuleScript) — eventos assustadores aleatórios.

local Config = require(game.ReplicatedStorage.Config)
local EventBus = require(game.ReplicatedStorage.EventBus)
local GameState = require(game.ReplicatedStorage.GameState)

local GS = GameState:Get()

local ScareEvents = {}

-- Utilitários
local function findParts(pred)
	local result = {}
	for _, obj in ipairs(workspace:GetChildren()) do
		if obj:IsA("BasePart") and pred(obj) then
			table.insert(result, obj)
		end
	end
	return result
end

local function findDoor()
	return findParts(function(obj)
		return obj:GetAttribute("Door") ~= nil
	end)[1]
end

local function findLight()
	for _, obj in ipairs(workspace:GetChildren()) do
		if obj:IsA("PointLight") then
			return obj
		end
	end
	return nil
end

local function playSoundId(id: string, position: Vector3)
	local sound = Instance.new("Sound")
	sound.SoundId = id
	sound.Volume = 0.8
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

-- Centraliza o aviso de susto (servidor e clientes)
local function scare(message: string)
	EventBus:Emit("ScareOccurred", message)
	local RE = GS.ServerUpdateRE
	if RE then
		RE:FireAllClients({Event = "ScareOccurred", Message = message})
	end
end

-- Handlers
local function eventDoorOpensAlone()
	local door = findDoor()
	if not door then
		return
	end
	local originalCFrame = door.CFrame
	door.CFrame = CFrame.new(originalCFrame.Position + Vector3.new(0, 0, 1.5))
	task.wait(2)
	door.CFrame = originalCFrame
	playSoundId("rbxassetid://20000001", door.Position)
	scare("Porta abriu sozinha")
end

local function eventLightFlicker()
	local light = findLight()
	if not light then
		return
	end
	light.Brightness = 0
	task.wait(0.3)
	light.Brightness = 0.5
	scare("Luz piscou")
end

local function eventObjectFalls()
	local parts = findParts(function(obj)
		return obj.Name:find("Desk") or obj.Name:find("Bed") or obj.Name:find("Cofre")
	end)
	if #parts == 0 then
		return
	end
	local obj = parts[math.random(1, #parts)]
	local pos = obj.Position
	obj.Position = pos + Vector3.new(0, -3, 0)
	task.wait(0.5)
	obj.Position = pos
	scare("Objeto caiu")
end

local function eventFootstepsBehind()
	local players = {}
	if GS.Match then
		for player, ps in pairs(GS.Match.Players) do
			if ps and ps.Alive then
				table.insert(players, player)
			end
		end
	end
	if #players == 0 then
		return
	end
	local player = players[math.random(1, #players)]
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	playSoundId("rbxassetid://20000002", root.Position + Vector3.new(0, 0.5, -1))
	scare("Passos atrás de você")
end

local function eventSilhouette()
	local part = Instance.new("Part")
	part.Name = "Silhouette"
	part.Size = Vector3.new(3, 6, 0.2)
	part.Position = Vector3.new(0, 3, -30)
	part.Color = Color3.fromRGB(5, 5, 8)
	part.Transparency = 0.9
	part.CanCollide = false
	part.Parent = workspace
	task.wait(2)
	part:Destroy()
	scare("Silhueta no corredor")
end

local function eventMysteriousVoice()
	playSoundId("rbxassetid://20000003", Vector3.new(0, 1, 5))
	scare("Voz misteriosa")
end

local function eventElevator()
	local part = Instance.new("Part")
	part.Name = "Elevator"
	part.Size = Vector3.new(2, 2, 2)
	part.Position = Vector3.new(0, 1, -20)
	part.CanCollide = false
	part.Anchored = false
	part.Parent = workspace
	local TweenService = game:GetService("TweenService")
	local tiUp = TweenInfo.new(1.5, Enum.EasingStyle.Sinusoidal, Enum.EasingDirection.Out)
	local tiDown = TweenInfo.new(1.5, Enum.EasingStyle.Sinusoidal, Enum.EasingDirection.In)
	local tween = TweenService:Create(part, tiUp, {CFrame = CFrame.new(0, 5, -20)})
	tween:Play()
	task.wait(1.5)
	local tween2 = TweenService:Create(part, tiDown, {CFrame = CFrame.new(0, 1, -20)})
	tween2:Play()
	task.wait(1.5)
	part:Destroy()
	scare("Elevador funcionou sozinho")
end

local function eventMonsterAppearance()
	local ok, MonsterAI = pcall(require, game.ServerScriptService.MonsterAI)
	if ok and MonsterAI and MonsterAI.PublicSpawn then
		MonsterAI.PublicSpawn()
	end
	scare("O Monstro apareceu")
end

local function eventSuddenSound()
	playSoundId("rbxassetid://20000004", Vector3.new(0, 1, 0))
	scare("Som repentino")
end

local function eventAlone()
	scare("Você está sozinho")
end

local handlers = {
	DoorOpensAlone = eventDoorOpensAlone,
	LightFlicker = eventLightFlicker,
	ObjectFalls = eventObjectFalls,
	FootstepsBehind = eventFootstepsBehind,
	Silhouette = eventSilhouette,
	MysteriousVoice = eventMysteriousVoice,
	Elevator = eventElevator,
	MonsterAppearance = eventMonsterAppearance,
	SuddenSound = eventSuddenSound,
	AloneEvent = eventAlone,
}

local lastUsed = {}

local function scheduleNext()
	local candidates = {}
	for _, name in ipairs(Config.ScareEvents) do
		if not lastUsed[name] then
			table.insert(candidates, name)
		end
	end
	if #candidates == 0 then
		return
	end
	local eventName = candidates[math.random(1, #candidates)]
	lastUsed[eventName] = true
	local handler = handlers[eventName]
	if handler then
		task.spawn(function()
			task.wait(math.random(5, 15))
			handler()
		end)
	end
end

local function setup()
	task.spawn(function()
		while true do
			task.wait(math.random(10, 25))
			scheduleNext()
		end
	end)
end

function ScareEvents.Init()
	setup()
end

return ScareEvents
