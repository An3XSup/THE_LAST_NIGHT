-- WorldBuilder.lua
-- Módulo (ModuleScript) — constrói o mapa do hospital Saint Mary.
-- Cria as salas, móveis, portas, itens e configura iluminação/fog.

local Config = require(game.ReplicatedStorage.Config)
local GameState = require(game.ReplicatedStorage.GameState)
local EventBus = require(game.ReplicatedStorage.EventBus)

local GS = GameState:Get()

local rooms = {
	{Name = "Recepção", C = Vector3.new(0, 0, 0), S = Vector3.new(14, 10, 4), Props = {"Desk", "Cofre", "Papel"}},
	{Name = "CorredorNorte", C = Vector3.new(0, 20, 0), S = Vector3.new(4, 12, 4), Props = {"LampOff"}},
	{Name = "CorredorSul", C = Vector3.new(0, -20, 0), S = Vector3.new(4, 12, 4), Props = {"LampOff"}},
	{Name = "QuartosNW", C = Vector3.new(-16, 16, 0), S = Vector3.new(12, 8, 4), Props = {"Bed", "Cofre", "Papel"}},
	{Name = "QuartosNE", C = Vector3.new(16, 16, 0), S = Vector3.new(12, 8, 4), Props = {"Bed", "Cofre", "Papel"}},
	{Name = "SalaCirurgia", C = Vector3.new(16, 0, 0), S = Vector3.new(12, 8, 4), Props = {"OperacaoTable"}},
	{Name = "Necrotório", C = Vector3.new(-16, 0, 0), S = Vector3.new(12, 8, 4), Props = {"Cofre", "Cofre"}},
	{Name = "ArquivoMedico", C = Vector3.new(-8, -16, 0), S = Vector3.new(8, 6, 4), Props = {"Arquivo"}},
	{Name = "SalaGeradores", C = Vector3.new(0, -16, 0), S = Vector3.new(8, 6, 4), Props = {"Gerador", "Fusivel"}},
	{Name = "Escritório", C = Vector3.new(0, 0, 4), S = Vector3.new(12, 9, 4), Props = {"Escritorio", "Projeto"}},
	{Name = "LaboratórioSecreto", C = Vector3.new(0, 0, 8), S = Vector3.new(12, 9, 4), Props = {"Laboratorio", "Equipamento"}},
	{Name = "Subsolo", C = Vector3.new(0, 0, -4), S = Vector3.new(12, 9, 4), Props = {"Tubenios"}},
	{Name = "Saída de Emergência", C = Vector3.new(0, 0, -8), S = Vector3.new(8, 8, 4), Exit = true},
}

local Items = {
	{Name = "Chave_Recepção", Room = "Recepção", Offset = Vector3.new(2, 1, 2)},
	{Name = "Chave_SubSolo", Room = "Subsolo", Offset = Vector3.new(2, 1, 2)},
	{Name = "Bateria_1", Room = "SalaGeradores", Offset = Vector3.new(2, 1, 2)},
	{Name = "Bateria_2", Room = "CorredorSul", Offset = Vector3.new(2, 1, 2)},
	{Name = "Bateria_3", Room = "Necrotório", Offset = Vector3.new(2, 1, 2)},
	{Name = "Nota_Seco", Room = "Recepção", Offset = Vector3.new(4, 1, 1)},
	{Name = "DocumentoSecreto1", Room = "Escritório", Offset = Vector3.new(2, 1, 2)},
	{Name = "DocumentoSecreto2", Room = "LaboratórioSecreto", Offset = Vector3.new(2, 1, 2)},
	{Name = "DocumentoSecreto3", Room = "Subsolo", Offset = Vector3.new(2, 1, 2)},
	{Name = "DocumentoOrigem", Room = "ArquivoMedico", Offset = Vector3.new(2, 1, 2)},
	{Name = "CodigoLaboratorio", Room = "LaboratórioSecreto", Offset = Vector3.new(4, 1, 1)},
}

-- Cores padrão dos móveis
local PropColors = {
	Desk = Color3.fromRGB(60, 55, 50),
	Bed = Color3.fromRGB(45, 45, 50),
	Cofre = Color3.fromRGB(35, 35, 40),
	Papel = Color3.fromRGB(70, 65, 55),
	LampOff = Color3.fromRGB(20, 20, 22),
	OperacaoTable = Color3.fromRGB(50, 45, 40),
	Arquivo = Color3.fromRGB(40, 42, 45),
	Gerador = Color3.fromRGB(30, 32, 35),
	Fusivel = Color3.fromRGB(40, 38, 35),
	Escritorio = Color3.fromRGB(55, 50, 45),
	Projeto = Color3.fromRGB(45, 42, 38),
	Laboratorio = Color3.fromRGB(35, 38, 42),
	Equipamento = Color3.fromRGB(40, 40, 45),
	Tubenios = Color3.fromRGB(25, 25, 28),
}

local function mkPart(name: string, size: Vector3, position: Vector3, color: Color3, transparency: number? = 0)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Position = position
	part.Anchored = true
	part.CanCollide = true
	if color then
		part.Color = color
	end
	part.Transparency = transparency or 0
	return part
end

local function buildRoom(room)
	-- Chão
	local floor = mkPart(room.Name .. "_Floor", room.S, room.C + Vector3.new(0, room.S.Y / 2, 0), Color3.fromRGB(18, 18, 20))
	floor.Parent = workspace
	-- Paredes simples (4 paredes)
	local cx = room.C.X
	local cy = room.C.Y
	local cz = room.C.Z
	local w = room.S.X
	local d = room.S.Y
	local h = room.S.Z
	-- Parede norte/sul (larguras w) e leste/oeste (profundidade d)
	local pn = mkPart(room.Name .. "_WallN", Vector3.new(w, h, 0.3), Vector3.new(cx, cy + d / 2, cz), Color3.fromRGB(25, 25, 28))
	local ps = mkPart(room.Name .. "_WallS", Vector3.new(w, h, 0.3), Vector3.new(cx, cy - d / 2, cz), Color3.fromRGB(25, 25, 28))
	local pe = mkPart(room.Name .. "_WallE", Vector3.new(0.3, h, d), Vector3.new(cx + w / 2, cy + d / 2, cz), Color3.fromRGB(25, 25, 28))
	local pw = mkPart(room.Name .. "_WallW", Vector3.new(0.3, h, d), Vector3.new(cx - w / 2, cy + d / 2, cz), Color3.fromRGB(25, 25, 28))
	for _, p in ipairs({pn, ps, pe, pw}) do
		p.Parent = workspace
	end
	-- Objetos da sala conforme a lista de props
	for _, propName in ipairs(room.Props or {}) do
		local color = PropColors[propName] or Color3.fromRGB(30, 30, 32)
		local prop = mkPart(room.Name .. "_" .. propName, Vector3.new(4, 1, 2), Vector3.new(cx, d / 2 + 0.5, cz), color)
		prop.Parent = workspace
		-- Marca como item interativo apenas para certos objetos
		if propName == "Cofre" or propName == "Gerador" or propName == "Arquivo" or propName == "Laboratorio" or propName == "Fusivel" then
			prop:SetAttribute("Interactable", true)
		end
		-- Armários podem ser usados como esconderijo
		if propName == "Cofre" then
			prop:SetAttribute("HideSpot", true)
		end
	end
end

local function buildItems()
	for _, item in ipairs(Items) do
		local room = nil
		for _, r in ipairs(rooms) do
			if r.Name == item.Room then
				room = r
				break
			end
		end
		if room then
			local itemPart = mkPart("Item_" .. item.Name, Vector3.new(1, 1, 1), room.C + item.Offset, Color3.fromRGB(70, 60, 50))
			itemPart:SetAttribute("ItemName", item.Name)
			itemPart:SetAttribute("Interactable", true)
			itemPart.Parent = workspace
		end
	end
end

local function buildDoors()
	-- Porta da saída (inicia trancada)
	local exitDoor = mkPart("Porta_Saída", Vector3.new(1, 2, 0.5), Vector3.new(0, 1, -6.5), Color3.fromRGB(20, 20, 25))
	exitDoor:SetAttribute("Door", true)
	exitDoor:SetAttribute("ExitDoor", true)
	exitDoor:SetAttribute("Locked", true)
	exitDoor.Parent = workspace
	-- Portas internas (trancadas)
	local doors = {
		Vector3.new(7, 1, 0),
		Vector3.new(-7, 1, 0),
		Vector3.new(0, 1, 10),
		Vector3.new(0, 1, -10),
	}
	for i, pos in ipairs(doors) do
		local d = mkPart("Porta_" .. i, Vector3.new(1, 2, 0.5), pos, Color3.fromRGB(20, 20, 25))
		d:SetAttribute("Door", true)
		d:SetAttribute("Locked", true)
		d.Parent = workspace
	end
end

function WorldBuilder.Init()
	-- Limpa mapas antigos
	for _, child in ipairs(workspace:GetChildren()) do
		if child:IsA("BasePart") and child.Name:find("Saint") then
			child:Destroy()
		end
	end
	for _, room in ipairs(rooms) do
		buildRoom(room)
	end
	buildItems()
	buildDoors()
	-- Configura iluminação global (neblina e luz fraca)
	local fog = Instance.new("Fog")
	fog.Name = "FogHospital"
	fog.Parent = workspace
	fog.Color = Color3.fromRGB(10, 10, 12)
	fog.Opacity = 0.6
	-- Ponto de luz ambiente
	local light = Instance.new("PointLight")
	light.Name = "LightAmbient"
	light.Brightness = 0.2
	light.Color = Color3.fromRGB(30, 30, 35)
	light.Parent = workspace
	-- Evento para os sistemas de sobrevivência saberem que o mundo existe
	EventBus:Emit("WorldBuilt", nil)
end

return WorldBuilder
