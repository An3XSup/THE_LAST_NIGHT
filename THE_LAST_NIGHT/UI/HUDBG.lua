-- HUDBG.lua
-- Local: StarterGui (como LocalScript). Cria o HUD com bateria da lanterna,
-- stamina, objetivo atual, prompt de interação e inventário.

local ClientBus = require(game.ReplicatedStorage.ClientBus)

local state = {
	battery = 100,
	stamina = 100,
	objective = "",
	inventory = {},
}

local function create()
	local screen = Instance.new("ScreenGui")
	screen.Name = "HUD"
	screen.ResetOnSpawn = true
	screen.Parent = game:GetService("StarterGui")

	local frame = Instance.new("Frame")
	frame.Name = "HUDBackground"
	frame.Size = UDim2.new(0, 340, 0, 220)
	frame.Position = UDim2.new(0.5, -170, 0.9, -110)
	frame.BackgroundColor3 = Color3.fromRGB(10, 10, 12)
	frame.BorderSizePixel = 0
	frame.Parent = screen

	local lblBattery = Instance.new("TextLabel")
	lblBattery.Name = "BatteryLabel"
	lblBattery.Size = UDim2.new(1, 0, 0, 25)
	lblBattery.BackgroundTransparency = 1
	lblBattery.Text = "Lanterna: 100%"
	lblBattery.TextColor3 = Color3.new(1, 1, 1)
	lblBattery.Font = Enum.Font.Gotham
	lblBattery.Parent = frame

	local frameStamina = Instance.new("Frame")
	frameStamina.Name = "StaminaFrame"
	frameStamina.Size = UDim2.new(1, -10, 0, 15)
	frameStamina.Position = UDim2.new(0, 5, 0, 35)
	frameStamina.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
	frameStamina.Parent = frame

	local fillStamina = Instance.new("Frame")
	fillStamina.Name = "StaminaFill"
	fillStamina.Size = UDim2.new(1, 0, 1, 0)
	fillStamina.Position = UDim2.new(0, 0, 0, 0)
	fillStamina.BackgroundColor3 = Color3.fromRGB(120, 180, 255)
	fillStamina.Parent = frameStamina

	local lblObjective = Instance.new("TextLabel")
	lblObjective.Name = "ObjectiveLabel"
	lblObjective.Size = UDim2.new(1, 0, 0, 25)
	lblObjective.BackgroundTransparency = 1
	lblObjective.Position = UDim2.new(0, 0, 0, 60)
	lblObjective.Text = "Objetivo: "
	lblObjective.TextColor3 = Color3.new(1, 1, 1)
	lblObjective.Font = Enum.Font.Gotham
	lblObjective.Parent = frame

	local lblInteract = Instance.new("TextLabel")
	lblInteract.Name = "InteractLabel"
	lblInteract.Size = UDim2.new(1, 0, 0, 20)
	lblInteract.BackgroundTransparency = 1
	lblInteract.Position = UDim2.new(0, 0, 0, 90)
	lblInteract.Text = "Pressione E para interagir"
	lblInteract.TextColor3 = Color3.new(1, 1, 1)
	lblInteract.Font = Enum.Font.Gotham
	lblInteract.Parent = frame

	local lblInventory = Instance.new("TextLabel")
	lblInventory.Name = "InventoryLabel"
	lblInventory.Size = UDim2.new(1, 0, 0, 20)
	lblInventory.BackgroundTransparency = 1
	lblInventory.Position = UDim2.new(0, 0, 0, 110)
	lblInventory.Text = "Inventário: nenhum item"
	lblInventory.TextColor3 = Color3.new(1, 1, 1)
	lblInventory.Font = Enum.Font.Gotham
	lblInventory.Parent = frame

	-- Listeners
	ClientBus.On("ObjectiveChanged", function(objective)
		lblObjective.Text = "Objetivo: " .. tostring(objective)
	end)
	ClientBus.On("ScareOccurred", function(msg)
		lblInteract.Text = "Susto: " .. tostring(msg)
	end)
	ClientBus.On("PlayerCaptured", function()
		lblInteract.Text = "Capturado!"
	end)
	ClientBus.On("PlayerRevived", function()
		lblInteract.Text = "Pressione E para interagir"
	end)
	ClientBus.On("ItemPicked", function(player, item)
		state.inventory[item] = true
		local list = {}
		for k in pairs(state.inventory) do
			table.insert(list, k)
		end
		lblInventory.Text = "Inventário: " .. table.concat(list, ", ")
	end)
end

create()
