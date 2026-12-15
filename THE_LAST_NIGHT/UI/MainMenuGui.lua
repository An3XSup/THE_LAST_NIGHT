-- MainMenuGui.lua
-- Local: StarterGui (como LocalScript). Cria o menu principal.

local ClientBus = require(game.ReplicatedStorage.ClientBus)

local function create()
	local screen = Instance.new("ScreenGui")
	screen.Name = "MainMenu"
	screen.ResetOnSpawn = true
	screen.Parent = game:GetService("StarterGui")

	local frame = Instance.new("Frame")
	frame.Name = "MainMenuFrame"
	frame.Size = UDim2.new(0, 500, 0, 400)
	frame.Position = UDim2.new(0.5, -250, 0.5, -200)
	frame.BackgroundColor3 = Color3.fromRGB(10, 10, 12)
	frame.BorderSizePixel = 0
	frame.Parent = screen

	-- Esconde o menu quando a partida começa
	ClientBus.On("MatchStarted", function()
		frame.Visible = false
	end)

	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.Size = UDim2.new(1, 0, 0, 60)
	title.BackgroundTransparency = 1
	title.Text = "THE LAST NIGHT"
	title.TextColor3 = Color3.fromRGB(180, 0, 0)
	title.Font = Enum.Font.GothamBold
	title.TextSize = 48
	title.Parent = frame

	local btnJogar = Instance.new("TextButton")
	btnJogar.Name = "BtnJogar"
	btnJogar.Size = UDim2.new(1, 0, 0, 50)
	btnJogar.Position = UDim2.new(0.1, 0, 0.2, 0)
	btnJogar.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
	btnJogar.Text = "JOGAR"
	btnJogar.TextColor3 = Color3.new(1, 1, 1)
	btnJogar.Font = Enum.Font.Gotham
	btnJogar.TextSize = 24
	btnJogar.Parent = frame

	local btnMultiplayer = Instance.new("TextButton")
	btnMultiplayer.Name = "BtnMultiplayer"
	btnMultiplayer.Size = UDim2.new(1, 0, 0, 50)
	btnMultiplayer.Position = UDim2.new(0.1, 0, 0.3, 0)
	btnMultiplayer.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
	btnMultiplayer.Text = "MULTIPLAYER"
	btnMultiplayer.TextColor3 = Color3.new(1, 1, 1)
	btnMultiplayer.Font = Enum.Font.Gotham
	btnMultiplayer.TextSize = 24
	btnMultiplayer.Parent = frame

	local btnConfig = Instance.new("TextButton")
	btnConfig.Name = "BtnConfig"
	btnConfig.Size = UDim2.new(1, 0, 0, 50)
	btnConfig.Position = UDim2.new(0.1, 0, 0.4, 0)
	btnConfig.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
	btnConfig.Text = "CONFIGURAÇÕES"
	btnConfig.TextColor3 = Color3.new(1, 1, 1)
	btnConfig.Font = Enum.Font.Gotham
	btnConfig.TextSize = 24
	btnConfig.Parent = frame

	local btnCredits = Instance.new("TextButton")
	btnCredits.Name = "BtnCredits"
	btnCredits.Size = UDim2.new(1, 0, 0, 50)
	btnCredits.Position = UDim2.new(0.1, 0, 0.5, 0)
	btnCredits.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
	btnCredits.Text = "CRÉDITOS"
	btnCredits.TextColor3 = Color3.new(1, 1, 1)
	btnCredits.Font = Enum.Font.Gotham
	btnCredits.TextSize = 24
	btnCredits.Parent = frame

	-- Ações dos botões
	btnJogar.Activated:Connect(function()
		local RE = game.ReplicatedStorage:WaitForChild("RE_CreateMatch")
		RE:FireServer("public")
	end)
	btnMultiplayer.Activated:Connect(function()
		local RE = game.ReplicatedStorage:WaitForChild("RE_CreateMatch")
		RE:FireServer("public")
	end)
	btnConfig.Activated:Connect(function()
		-- Abre um painel simples de configurações
		local cfg = Instance.new("Frame")
		cfg.Name = "ConfigPanel"
		cfg.Size = UDim2.new(0, 300, 0, 200)
		cfg.Position = UDim2.new(0.5, -150, 0.5, -100)
		cfg.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
		cfg.Parent = frame
		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, 0, 0, 30)
		lbl.BackgroundTransparency = 1
		lbl.Text = "Configurações (volume, qualidade)"
		lbl.TextColor3 = Color3.new(1, 1, 1)
		lbl.Parent = cfg
	end)
	btnCredits.Activated:Connect(function()
		local screen2 = Instance.new("ScreenGui")
		screen2.Name = "Credits"
		screen2.Parent = game:GetService("StarterGui")
		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, 0, 0, 100)
		lbl.BackgroundTransparency = 1
		lbl.Text = "THE LAST NIGHT\nUm jogo de terror em Roblox."
		lbl.TextColor3 = Color3.new(1, 1, 1)
		lbl.Font = Enum.Font.Gotham
		lbl.Parent = screen2
	end)
end

create()
