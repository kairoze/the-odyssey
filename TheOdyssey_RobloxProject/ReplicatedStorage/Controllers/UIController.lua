--!strict
--[[
	UIController.lua  (Knit Controller — CLIENTE)
	--------------------------------------------------------------------------
	Controla el HUD del jugador en tiempo real:
		- Barra de HP
		- Barra de Energía Divina
		- Nivel actual y barra de XP
		- Dracmas
		- Cooldowns de habilidades
		- Notificaciones de subida de nivel
		- Nombre y stats de la bendición equipada

	Escucha las señales de PlayerService, CombatService y BlessingController
	y actualiza los elementos del ScreenGui/HUD.
--]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Knit = require(ReplicatedStorage.Knit)

local Constants = require(ReplicatedStorage.Shared.Constants)
local Utils = require(ReplicatedStorage.Shared.Utils)
local Types = require(ReplicatedStorage.Shared.Types)
local LevelData = require(ReplicatedStorage.Data.LevelData)
local BlessingsData = require(ReplicatedStorage.Data.Blessings)

local UIController = Knit.CreateController({
	Name = "UIController",
})

local player = Players.LocalPlayer

-- Servicios / controllers
local PlayerService
local CombatService
local BlessingController

-- Referencia al HUD (se resuelve al iniciar).
local hud: Instance? = nil

-- ============================================================
-- RESOLUCIÓN DEL HUD
-- ============================================================

-- Busca el HUD dentro del PlayerGui. Espera a que StarterGui lo replique.
local function resolveHUD(): Instance?
	local playerGui = player:WaitForChild("PlayerGui")
	local screenGui = playerGui:FindFirstChild("HUD") or playerGui:WaitForChild("HUD", 10)
	return screenGui
end

-- Helper seguro para obtener un descendiente del HUD por nombre.
local function getElement(name: string): Instance?
	if not hud then
		return nil
	end
	return hud:FindFirstChild(name, true)
end

-- ============================================================
-- ACTUALIZACIÓN DE ELEMENTOS
-- ============================================================

-- Actualiza todo el HUD con los datos del jugador.
function UIController:UpdateFromData(data: Types.PlayerData)
	-- Nivel y barra de XP
	local levelLabel = getElement("LevelLabel")
	if levelLabel and levelLabel:IsA("TextLabel") then
		levelLabel.Text = ("Nv. %d (%s)"):format(data.level, data.rank)
	end

	local xpBar = getElement("XPBarFill")
	if xpBar and xpBar:IsA("Frame") then
		local needed = LevelData.getXPForNextLevel(data.level)
		local ratio = needed > 0 and math.clamp(data.xp / needed, 0, 1) or 1
		xpBar.Size = UDim2.new(ratio, 0, 1, 0)
	end

	-- Dracmas
	local dracmasLabel = getElement("DracmasLabel")
	if dracmasLabel and dracmasLabel:IsA("TextLabel") then
		dracmasLabel.Text = ("%s dracmas"):format(Utils.formatNumber(data.dracmas))
	end

	-- HP máximo (el HP actual lo actualiza el Humanoid; aquí el tope).
	local hpLabel = getElement("HPLabel")
	if hpLabel and hpLabel:IsA("TextLabel") then
		hpLabel.Text = ("HP: %d"):format(data.maxHP)
	end

	-- Bendición equipada
	self:UpdateBlessingDisplay(data.equippedBlessing)
end

-- Actualiza la barra de energía divina.
function UIController:UpdateEnergy(current: number, max: number)
	local energyBar = getElement("EnergyBarFill")
	if energyBar and energyBar:IsA("Frame") then
		energyBar.Size = UDim2.new(math.clamp(current / max, 0, 1), 0, 1, 0)
	end
	local energyLabel = getElement("EnergyLabel")
	if energyLabel and energyLabel:IsA("TextLabel") then
		energyLabel.Text = ("%d / %d"):format(current, max)
	end
end

-- Muestra el nombre y las habilidades de la bendición equipada.
function UIController:UpdateBlessingDisplay(blessingId: string?)
	local nameLabel = getElement("BlessingNameLabel")
	if not (nameLabel and nameLabel:IsA("TextLabel")) then
		return
	end

	if not blessingId then
		nameLabel.Text = "Sin bendición"
		return
	end

	local blessing = BlessingsData.get(blessingId)
	if blessing then
		nameLabel.Text = ("%s (%s)"):format(blessing.name, blessing.god)
	end
end

-- Inicia la animación de cooldown de una habilidad en el HUD.
function UIController:StartCooldown(skillIndex: number, cooldown: number)
	local slot = getElement(("SkillSlot%d"):format(skillIndex))
	if not slot then
		return
	end
	local overlay = slot:FindFirstChild("CooldownOverlay")
	if overlay and overlay:IsA("TextLabel") then
		-- Cuenta regresiva simple en el overlay.
		task.spawn(function()
			local remaining = cooldown
			while remaining > 0 do
				overlay.Visible = true
				overlay.Text = ("%.1f"):format(remaining)
				task.wait(0.1)
				remaining -= 0.1
			end
			overlay.Visible = false
		end)
	end
end

-- Muestra una notificación de subida de nivel.
function UIController:ShowLevelUp(newLevel: number)
	local notif = getElement("LevelUpNotification")
	if notif and notif:IsA("TextLabel") then
		notif.Text = ("¡Subiste al nivel %d!"):format(newLevel)
		notif.Visible = true
		task.delay(3, function()
			notif.Visible = false
		end)
	end
end

-- ============================================================
-- CICLO DE VIDA DE KNIT
-- ============================================================

function UIController:KnitStart()
	PlayerService = Knit.GetService("PlayerService")
	CombatService = Knit.GetService("CombatService")
	BlessingController = Knit.GetController("BlessingController")

	hud = resolveHUD()

	-- Pedir datos iniciales y pintar el HUD.
	task.spawn(function()
		local data = PlayerService:GetData()
		if data then
			self:UpdateFromData(data)
		end
	end)

	-- Datos del jugador cambiaron (nivel, xp, dracmas, stats, bendición).
	PlayerService.DataUpdated:Connect(function(data: Types.PlayerData)
		self:UpdateFromData(data)
	end)

	-- Subida de nivel -> notificación.
	PlayerService.LeveledUp:Connect(function(newLevel: number)
		self:ShowLevelUp(newLevel)
	end)

	-- Cambios de energía divina.
	CombatService.EnergyChanged:Connect(function(current: number, max: number)
		self:UpdateEnergy(current, max)
	end)

	-- Cooldown de habilidad iniciado (viene del BlessingController).
	BlessingController.SkillCooldownStarted:Connect(function(skillIndex: number, cooldown: number)
		self:StartCooldown(skillIndex, cooldown)
	end)
end

function UIController:KnitInit()
end

return UIController
