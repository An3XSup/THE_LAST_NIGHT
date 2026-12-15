-- InitClient.lua
-- Script (não ModuleScript) localizado em StarterPlayerScripts.
-- Configura input (E, H, F, sprint) e escuta atualizações do servidor.

local Config = require(game.ReplicatedStorage.Config)
local ClientBus = require(game.ReplicatedStorage.ClientBus)

local function pressAttr(player, attr, duration)
	if not player or not player.Character then
		return
	end
	player.Character:SetAttribute(attr, true)
	task.spawn(function()
		task.wait(duration or 0.5)
		if player.Character then
			player.Character:SetAttribute(attr, false)
		end
	end)
end

local function setupInput()
	local UserInputService = game:GetService("UserInputService")
	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then
			return
		end
		local player = game.Players.LocalPlayer
		if not player then
			return
		end
		local char = player.Character
		if not char then
			return
		end
		if input.KeyCode == Enum.KeyCode.E then
			pressAttr(player, "Interact", 0.5)
		elseif input.KeyCode == Enum.KeyCode.H then
			pressAttr(player, "HideToggle", 0.5)
		elseif input.KeyCode == Enum.KeyCode.F then
			pressAttr(player, "LanternOn", 0.5)
		end
	end)
	-- Sprint (Shift)
	UserInputService.InputBegan:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
			local player = game.Players.LocalPlayer
			if player and player.Character then
				player.Character:SetAttribute("Sprint", true)
			end
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
			local player = game.Players.LocalPlayer
			if player and player.Character then
				player.Character:SetAttribute("Sprint", false)
			end
		end
	end)
end

local function setup()
	setupInput()
	local RE = game.ReplicatedStorage:WaitForChild("RE_ServerUpdate")
	RE.OnClientEvent:Connect(function(data)
		if not data then
			return
		end
		local eventName = data.Event
		if eventName == "ObjectiveChanged" then
			ClientBus.Emit("ObjectiveChanged", data.Objective)
		elseif eventName == "ItemPicked" then
			ClientBus.Emit("ItemPicked", data.Player, data.Item)
		elseif eventName == "PlayerCaptured" then
			ClientBus.Emit("PlayerCaptured", data.Player)
		elseif eventName == "PlayerRevived" then
			ClientBus.Emit("PlayerRevived", data.Player)
		elseif eventName == "MatchEnded" then
			ClientBus.Emit("MatchEnded", data)
		elseif eventName == "ScareOccurred" then
			ClientBus.Emit("ScareOccurred", data.Message)
		end
	end)
end

setup()
