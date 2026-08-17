--!strict
--[[
	HUD.lua  (LocalScript en StarterGui)
	--------------------------------------------------------------------------
	Construye por CÓDIGO la estructura base del HUD de "The Odyssey".
	Genera un ScreenGui llamado "HUD" con todos los elementos que el
	UIController busca y actualiza en tiempo real:

		- HPLabel            (vida)
		- EnergyBarFill / EnergyLabel   (energía divina)
		- LevelLabel / XPBarFill        (nivel y experiencia)
		- DracmasLabel                  (economía)
		- BlessingNameLabel             (bendición equipada)
		- SkillSlot1/2/3 + CooldownOverlay (habilidades Q/E/R)
		- LevelUpNotification           (aviso de subida de nivel)

	NOTA: Este script se coloca en StarterGui. Al crear el ScreenGui por
	código garantizamos que existan exactamente los nombres que el
	UIController espera. También puedes construir el HUD manualmente en
	el editor respetando estos nombres.

	Colócalo como LocalScript. En Rojo/estructura de archivos el nombre
	final del script debe ser "HUD" dentro de StarterGui.
--]]

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Paleta de colores temática (mitología griega: dorado, azul mar, mármol).
local COLORS = {
	gold = Color3.fromRGB(212, 175, 55),
	marble = Color3.fromRGB(240, 240, 230),
	sea = Color3.fromRGB(38, 120, 171),
	energy = Color3.fromRGB(90, 200, 250),
	hp = Color3.fromRGB(200, 60, 60),
	xp = Color3.fromRGB(120, 200, 90),
	panel = Color3.fromRGB(25, 25, 35),
}

-- ============================================================
-- HELPERS DE CONSTRUCCIÓN
-- ============================================================

local function createLabel(name: string, parent: Instance, props: { [string]: any }): TextLabel
	local lbl = Instance.new("TextLabel")
	lbl.Name = name
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBold
	lbl.TextColor3 = COLORS.marble
	lbl.TextScaled = true
	for k, v in pairs(props) do
		(lbl :: any)[k] = v
	end
	lbl.Parent = parent
	return lbl
end

local function createFrame(name: string, parent: Instance, props: { [string]: any }): Frame
	local f = Instance.new("Frame")
	f.Name = name
	f.BorderSizePixel = 0
	for k, v in pairs(props) do
		(f :: any)[k] = v
	end
	f.Parent = parent
	return f
end

-- Crea una barra (fondo + relleno). Devuelve el frame de relleno ("...Fill").
local function createBar(name: string, parent: Instance, position: UDim2, size: UDim2, color: Color3): Frame
	local bg = createFrame(name .. "BG", parent, {
		Position = position,
		Size = size,
		BackgroundColor3 = COLORS.panel,
		BackgroundTransparency = 0.2,
	})
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = bg

	local fill = createFrame(name .. "Fill", bg, {
		Position = UDim2.new(0, 0, 0, 0),
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = color,
	})
	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(0, 6)
	fillCorner.Parent = fill

	return fill
end

-- ============================================================
-- CONSTRUCCIÓN DEL HUD
-- ============================================================

local function build()
	-- Evitar duplicados si el script se recarga.
	local existing = playerGui:FindFirstChild("HUD")
	if existing then
		existing:Destroy()
	end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "HUD"
	screenGui.ResetOnSpawn = false
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.IgnoreGuiInset = true
	screenGui.Parent = playerGui

	-- ---------- Panel inferior izquierdo: HP / Energía / Nivel ----------
	local statsPanel = createFrame("StatsPanel", screenGui, {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 20, 1, -20),
		Size = UDim2.new(0, 300, 0, 130),
		BackgroundColor3 = COLORS.panel,
		BackgroundTransparency = 0.35,
	})
	local spCorner = Instance.new("UICorner")
	spCorner.CornerRadius = UDim.new(0, 10)
	spCorner.Parent = statsPanel

	-- Nivel + rango
	createLabel("LevelLabel", statsPanel, {
		Position = UDim2.new(0, 12, 0, 6),
		Size = UDim2.new(1, -24, 0, 22),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = COLORS.gold,
		Text = "Nv. 1 (Mortal)",
	})

	-- Barra de XP
	createBar("XPBar", statsPanel, UDim2.new(0, 12, 0, 32), UDim2.new(1, -24, 0, 10), COLORS.xp)

	-- Barra de HP
	createLabel("HPLabel", statsPanel, {
		Position = UDim2.new(0, 12, 0, 48),
		Size = UDim2.new(1, -24, 0, 18),
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "HP: 100",
	})
	createBar("HPBar", statsPanel, UDim2.new(0, 12, 0, 68), UDim2.new(1, -24, 0, 12), COLORS.hp)

	-- Barra de Energía Divina
	createBar("EnergyBar", statsPanel, UDim2.new(0, 12, 0, 86), UDim2.new(1, -24, 0, 12), COLORS.energy)
	createLabel("EnergyLabel", statsPanel, {
		Position = UDim2.new(0, 12, 0, 100),
		Size = UDim2.new(1, -24, 0, 18),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = COLORS.energy,
		Text = "100 / 100",
	})

	-- ---------- Panel superior derecho: Dracmas ----------
	local economyPanel = createFrame("EconomyPanel", screenGui, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -20, 0, 20),
		Size = UDim2.new(0, 200, 0, 40),
		BackgroundColor3 = COLORS.panel,
		BackgroundTransparency = 0.35,
	})
	local ecCorner = Instance.new("UICorner")
	ecCorner.CornerRadius = UDim.new(0, 10)
	ecCorner.Parent = economyPanel

	createLabel("DracmasLabel", economyPanel, {
		Position = UDim2.new(0, 10, 0, 5),
		Size = UDim2.new(1, -20, 1, -10),
		TextXAlignment = Enum.TextXAlignment.Right,
		TextColor3 = COLORS.gold,
		Text = "50 dracmas",
	})

	-- ---------- Panel superior izquierdo: Bendición equipada ----------
	local blessingPanel = createFrame("BlessingPanel", screenGui, {
		Position = UDim2.new(0, 20, 0, 20),
		Size = UDim2.new(0, 260, 0, 40),
		BackgroundColor3 = COLORS.panel,
		BackgroundTransparency = 0.35,
	})
	local blCorner = Instance.new("UICorner")
	blCorner.CornerRadius = UDim.new(0, 10)
	blCorner.Parent = blessingPanel

	createLabel("BlessingNameLabel", blessingPanel, {
		Position = UDim2.new(0, 10, 0, 5),
		Size = UDim2.new(1, -20, 1, -10),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = COLORS.gold,
		Text = "Sin bendición",
	})

	-- ---------- Panel inferior centro: Slots de habilidades (Q/E/R) ----------
	local skillBar = createFrame("SkillBar", screenGui, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -20),
		Size = UDim2.new(0, 230, 0, 70),
		BackgroundTransparency = 1,
	})
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.Padding = UDim.new(0, 10)
	layout.Parent = skillBar

	local keyLabels = { "Q", "E", "R" }
	for i = 1, 3 do
		local slot = createFrame(("SkillSlot%d"):format(i), skillBar, {
			Size = UDim2.new(0, 64, 0, 64),
			BackgroundColor3 = COLORS.panel,
			BackgroundTransparency = 0.2,
			LayoutOrder = i,
		})
		local slotCorner = Instance.new("UICorner")
		slotCorner.CornerRadius = UDim.new(0, 8)
		slotCorner.Parent = slot

		local stroke = Instance.new("UIStroke")
		stroke.Color = COLORS.gold
		stroke.Thickness = 2
		stroke.Parent = slot

		-- Tecla asociada
		createLabel("KeyLabel", slot, {
			Position = UDim2.new(0, 0, 0, 2),
			Size = UDim2.new(1, 0, 0, 16),
			TextColor3 = COLORS.gold,
			Text = keyLabels[i],
		})

		-- Overlay de cooldown (oculto por defecto)
		local overlay = createLabel("CooldownOverlay", slot, {
			Position = UDim2.new(0, 0, 0, 0),
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 0.4,
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			TextColor3 = COLORS.marble,
			Text = "",
		})
		overlay.BackgroundTransparency = 0.4
		overlay.Visible = false
	end

	-- ---------- Notificación de subida de nivel (centro) ----------
	local levelUp = createLabel("LevelUpNotification", screenGui, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.3, 0),
		Size = UDim2.new(0, 400, 0, 60),
		TextColor3 = COLORS.gold,
		Text = "",
	})
	levelUp.Visible = false

	return screenGui
end

build()
