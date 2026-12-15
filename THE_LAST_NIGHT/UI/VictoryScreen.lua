-- VictoryScreen.lua
-- Local: StarterGui (como LocalScript). Tela de vitória/final.

local ClientBus = require(game.ReplicatedStorage.ClientBus)

local function create()
	local screen = Instance.new("ScreenGui")
	screen.Name = "VictoryScreen"
	screen.ResetOnSpawn = true
	screen.Parent = game:GetService("StarterGui")

	local frame = Instance.new("Frame")
	frame.Name = "VictoryFrame"
	frame.Size = UDim2.new(0, 450, 0, 250)
	frame.Position = UDim2.new(0.5, -225, 0.5, -125)
	frame.BackgroundColor3 = Color3.fromRGB(8, 8, 10)
	frame.BorderSizePixel = 0
	frame.Visible = false
	frame.Parent = screen

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, 0, 0, 50)
	title.BackgroundTransparency = 1
	title.Text = "FIM"
	title.TextColor3 = Color3.fromRGB(180, 0, 0)
	title.Font = Enum.Font.GothamBold
	title.TextSize = 40
	title.Parent = frame

	local msg = Instance.new("TextLabel")
	msg.Size = UDim2.new(1, 0, 0, 30)
	msg.BackgroundTransparency = 1
	msg.Position = UDim2.new(0, 0, 0, 55)
	msg.Text = "A partida terminou."
	msg.TextColor3 = Color3.new(1, 1, 1)
	msg.Font = Enum.Font.Gotham
	msg.TextSize = 20
	msg.Parent = frame

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 45)
	btn.Position = UDim2.new(0.1, 0, 0, 100)
	btn.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
	btn.Text = "VOLTAR AO LOBBY"
	btn.TextColor3 = Color3.new(1, 1, 1)
	btn.Font = Enum.Font.Gotham
	btn.TextSize = 22
	btn.Parent = frame

	btn.Activated:Connect(function()
		local RE = game.ReplicatedStorage:WaitForChild("RE_Leave")
		RE:FireServer()
	end)

	-- Atualiza a mensagem conforme o resultado
	ClientBus.On("MatchEnded", function(data)
		if data and data.Result then
			frame.Visible = true
			msg.Text = "Resultado: " .. tostring(data.Result)
		end
	end)
end

create()
