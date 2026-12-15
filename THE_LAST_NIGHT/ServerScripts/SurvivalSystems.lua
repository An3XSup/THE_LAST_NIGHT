-- SurvivalSystems.lua
-- Módulo (ModuleScript) — mecânicas de sobrevivência: lanterna, stamina,
-- esconderijos, portas trancáveis, interações e inventário.

local Config = require(game.ReplicatedStorage.Config)
local EventBus = require(game.ReplicatedStorage.EventBus)
local GameState = require(game.ReplicatedStorage.GameState)

local GS = GameState:Get()

local Survival = {}

-- Estado por jogador
local playerData = {}

local function getData(player)
	if not playerData[player] then
		playerData[player] = {
			Alive = true,
			Health = 100,
			Stamina = 100,
			LanternBattery = 100,
			Inventory = {},
			Keys = {},
			PowerOn = false,
			Hidden = false,
			Interact = false,
		}
		-- Registra o inventário no estado global
		local inventories = GS:Set("Inventories", {})
		inventories[player] = playerData[player].Inventory
	end
	return playerData[player]
end

local function setFlag(name: string, value: boolean)
	local flags = GS:Set("Flags", GS.Flags or {})
	flags[name] = value
	return value
end

local function getFlag(name: string)
	return (GS.Flags or {})[name]
end

-- Cria o flashlight (Light) no personagem do jogador
local function createLanternLight(player)
	local data = getData(player)
	local char = player.Character
	if not char then
		return
	end
	local root = char:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	local light = Instance.new("Light")
	light.Name = "LanternaLight"
	light.Brightness = 0.8
	light.Color = Color3.fromRGB(240, 240, 240)
	light.Range = 12
	light.ShadowDirection = Vector3.new(0, 0, 1)
	light.Enabled = false
	light.Parent = root
	data.LanternLight = light
end

-- Ativa/desativa a lanterna
local function setLanternOn(player, onValue: boolean)
	local data = getData(player)
	if not data or not data.LanternLight then
		return
	end
	data.LanternLight.Enabled = onValue
end

-- Procura o item mais próximo com atributo Interactable
local function findNearestInteractable(player)
	local character = player.Character
	if not character then
		return nil
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root then
		return nil
	end
	local closest = nil
	local closestDist = 6
	for _, obj in ipairs(workspace:GetChildren()) do
		if obj:IsA("BasePart") and obj:GetAttribute("Interactable") then
			local dist = (obj.Position - root.Position).Magnitude
			if dist < closestDist then
				closestDist = dist
				closest = obj
			end
		end
	end
	return closest
end

-- Interação (pressionar E perto de um objeto)
local function tryInteract(player)
	local data = getData(player)
	if not data then
		return
	end
	local obj = findNearestInteractable(player)
	if not obj then
		return
	end
	local itemName = obj:GetAttribute("ItemName")
	if itemName then
		-- Pega o item (se ainda não está na inventário)
		local already = false
		for _, item in ipairs(data.Inventory) do
			if item == itemName then
				already = true
			end
		end
		if not already then
			table.insert(data.Inventory, itemName)
			-- Baterias aumentam a bateria da lanterna
			if itemName:find("Bateria") then
				data.LanternBattery = math.min(100, data.LanternBattery + 25)
			end
			-- Ao pegar a chave da recepção, a missão 1 é cumprida
			if itemName == "Chave_Recepção" or itemName == "Nota_Seco" then
				setFlag("RecepçãoEntered", true)
			end
			-- Documentos secretos (final 2) e origem da criatura (final 3)
			if itemName == "DocumentoSecreto1" or itemName == "DocumentoSecreto2" or itemName == "DocumentoSecreto3" then
				setFlag("ExperimentsFound", true)
				EventBus:Emit("ExperimentsFound")
			end
			if itemName == "DocumentoOrigem" then
				setFlag("CreatureOrigin", true)
				EventBus:Emit("CreatureOriginFound")
			end
			EventBus:Emit("ItemPicked", player, itemName)
			-- Transmite o item para os clientes (UI de inventário)
			local RE = GS.ServerUpdateRE
			if RE then
				RE:FireAllClients({Event = "ItemPicked", Player = player, Item = itemName})
			end
		end
		-- Objetos de painel: ligar energia
		if itemName == "Gerador" or itemName == "Fusivel" then
			data.PowerOn = true
			setFlag("PowerOn", true)
			EventBus:Emit("PowerRestored")
		end
	end
end

-- Portas trancáveis
local function findDoor()
	for _, obj in ipairs(workspace:GetChildren()) do
		if obj:IsA("BasePart") and obj:GetAttribute("Door") then
			return obj
		end
	end
	return nil
end

local function tryToggleDoor(player)
	local data = getData(player)
	if not data then
		return
	end
	local obj = findDoor()
	if not obj then
		return
	end
	-- Só permite trocar a tranca perto da porta
	local character = player.Character
	if not character then
		return
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	local dist = (obj.Position - root.Position).Magnitude
	if dist > 6 then
		return
	end
	-- Se for a porta de saída, destrancar a porta abre a saída
	if obj:GetAttribute("ExitDoor") then
		obj:SetAttribute("Locked", false)
		setFlag("ExitOpened", true)
		EventBus:Emit("ExitOpened")
		return
	end
	if obj:GetAttribute("Locked") == nil then
		obj:SetAttribute("Locked", true)
	end
	obj:SetAttribute("Locked", not obj:GetAttribute("Locked"))
end

-- Procura um esconderijo (cofre) próximo
local function findNearHideSpot(player)
	local character = player.Character
	if not character then
		return nil
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root then
		return nil
	end
	for _, obj in ipairs(workspace:GetChildren()) do
		if obj:IsA("BasePart") and obj:GetAttribute("HideSpot") then
			local dist = (obj.Position - root.Position).Magnitude
			if dist < 10 then
				return obj
			end
		end
	end
	return nil
end

-- Loop principal de sobrevivência
local function loop()
	task.wait(0.5)
	if not GS.Match then
		return
	end
	for player, data in pairs(playerData) do
		-- Stamina: corrida consome stamina
		local character = player.Character
		if character then
			-- Interação (atributo definido pelo cliente ao pressionar E)
			if character:GetAttribute("Interact") then
				data.Interact = true
			end
			local hum = character:FindFirstChild("Humanoid")
			if hum then
				local sprint = character:GetAttribute("Sprint")
				local running = hum.MoveDirection.Magnitude > 0.5
				if sprint and running then
					data.Stamina = math.max(0, data.Stamina - 10 * 0.5)
					if data.Stamina <= 0 then
						sprint = false
						character:SetAttribute("Sprint", false)
					end
				elseif data.Stamina < 100 and not sprint then
					data.Stamina = math.min(100, data.Stamina + 5)
				end
			end
			-- Lanterna: liga/desliga conforme atributo
			local lanternOn = character:GetAttribute("LanternOn")
			if lanternOn ~= nil then
				setLanternOn(player, lanternOn)
			end
		end
		-- Lanterna: bateria drena quando ligada
		if data.LanternLight and data.LanternLight.Enabled then
			data.LanternBattery = data.LanternBattery - 0.5
			if data.LanternBattery <= 0 then
				data.LanternLight.Enabled = false
				data.LanternBattery = 0
			end
		end
		-- Interação (E) e porta ao mesmo tempo
		if data.Interact then
			tryInteract(player)
			tryToggleDoor(player)
			data.Interact = false
		end
		-- Esconderijo (H) — apenas perto de armários/cofres
		if character and character:GetAttribute("HideToggle") then
			if findNearHideSpot(player) then
				data.Hidden = not data.Hidden
				-- Sincroniza com o Match
				if GS.Match and GS.Match.Players[player] then
					GS.Match.Players[player].Hidden = data.Hidden
				end
			end
			character:SetAttribute("HideToggle", false)
		end
	end
end

local function setup()
	-- Escuta início da partida e configura cada jogador
	EventBus:On("MatchStarted", function()
		for player, ps in pairs(GS.Match.Players) do
			ps.Alive = true
			ps.Health = 100
			ps.Stamina = 100
			ps.LanternBattery = 100
			ps.Hidden = false
			getData(player)
			player.CharacterAdded:Connect(function(char)
				createLanternLight(player)
			end)
			if player.Character then
				createLanternLight(player)
			end
		end
		task.spawn(loop)
	end)
end

function SurvivalSystems.Init()
	setup()
end

return SurvivalSystems
