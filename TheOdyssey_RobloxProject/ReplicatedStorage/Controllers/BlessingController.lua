--!strict
--[[
	BlessingController.lua  (Knit Controller — CLIENTE)
	--------------------------------------------------------------------------
	Capa cliente de las Bendiciones Divinas. Se encarga de:
		- Solicitar equipar bendiciones al servidor (desde menús/UI)
		- Escuchar el uso de habilidades para mostrar cooldowns en el HUD
		- Escuchar cuando la afinidad llega al 100% (efecto de maestría)

	Todo el balance y la validación reales están en el servidor. Aquí solo
	se refleja el estado para la interfaz.
--]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Knit)
local Signal = require(ReplicatedStorage.Knit.Util.Signal)

local BlessingsData = require(ReplicatedStorage.Data.Blessings)

local BlessingController = Knit.CreateController({
	Name = "BlessingController",
})

-- Señales locales que el UIController puede escuchar.
BlessingController.SkillCooldownStarted = nil -- (skillIndex, cooldown)
BlessingController.AfinidadMaxed = nil        -- (blessingId)

local BlessingService

-- ============================================================
-- ACCIONES
-- ============================================================

-- Pide al servidor equipar una bendición por su id.
function BlessingController:Equip(blessingId: string)
	local ok = BlessingService:Equip(blessingId)
	return ok
end

-- Devuelve la data local de una bendición (para mostrar tooltips/menús).
function BlessingController:GetBlessingData(blessingId: string)
	return BlessingsData.get(blessingId)
end

-- ============================================================
-- CICLO DE VIDA DE KNIT
-- ============================================================

function BlessingController:KnitStart()
	BlessingService = Knit.GetService("BlessingService")

	self.SkillCooldownStarted = Signal.new()
	self.AfinidadMaxed = Signal.new()

	-- El servidor confirma el uso de una skill -> arrancar cooldown en UI.
	BlessingService.SkillUsed:Connect(function(skillIndex: number, cooldown: number)
		self.SkillCooldownStarted:Fire(skillIndex, cooldown)
	end)

	-- Afinidad al máximo -> notificar (maestría de la bendición).
	BlessingService.AfinidadMaxed:Connect(function(blessingId: string)
		self.AfinidadMaxed:Fire(blessingId)
	end)
end

function BlessingController:KnitInit()
end

return BlessingController
