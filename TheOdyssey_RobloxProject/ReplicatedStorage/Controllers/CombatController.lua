--!strict
--[[
	CombatController.lua  (Knit Controller — CLIENTE)
	--------------------------------------------------------------------------
	Detecta los inputs de combate del jugador y los envía al servidor.
	NUNCA calcula daño localmente — solo captura teclas, reproduce
	animaciones/partículas locales y comunica la intención al servidor.

	Controles:
		Q -> Habilidad 1
		E -> Habilidad 2
		R -> Habilidad 3
		F -> Ataque básico
		G -> Bloqueo
		Space+Shift o doble tecla de movimiento -> Esquive (dash)
--]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

local Knit = require(ReplicatedStorage.Knit)

local CombatController = Knit.CreateController({
	Name = "CombatController",
})

-- Referencias a servicios del servidor (resueltas en KnitStart).
local BlessingService
local EnemyService

-- Mapeo de teclas -> índice de habilidad de la bendición.
local SKILL_KEYS = {
	[Enum.KeyCode.Q] = 1,
	[Enum.KeyCode.E] = 2,
	[Enum.KeyCode.R] = 3,
}

-- Estado local para evitar spam / bloqueo mantenido.
local isBlocking = false

-- ============================================================
-- OBJETIVO
-- ============================================================

-- Determina el/los objetivos actuales del jugador.
-- En esta fase devuelve el enemigo bajo el cursor o el más cercano.
-- (Se ampliará con raycasting/lock-on cuando existan modelos de la Zona 1.)
local function getCurrentTargets(): { any }
	-- Placeholder: la resolución real de objetivos se hace en el servidor.
	-- El cliente puede enviar un hint (ej. spawnId del enemigo apuntado).
	return {}
end

-- ============================================================
-- ACCIONES
-- ============================================================

-- Solicita al servidor usar una habilidad de la bendición equipada.
function CombatController:UseSkill(skillIndex: number)
	local targets = getCurrentTargets()
	-- Reproducir animación/partícula local anticipada (feedback inmediato).
	self:_playSkillFX(skillIndex)
	-- El servidor valida cooldown, energía y aplica el daño real.
	BlessingService:UseSkill(skillIndex, targets)
end

-- Solicita un ataque básico.
function CombatController:BasicAttack()
	self:_playBasicAttackFX()
	-- El servidor decide el objetivo y aplica el daño.
	-- (Aquí se enviaría el spawnId del enemigo apuntado en fases futuras.)
end

-- Activa/desactiva el bloqueo.
function CombatController:SetBlocking(state: boolean)
	isBlocking = state
	self:_playBlockFX(state)
	-- TODO: notificar al servidor el estado de bloqueo para reducir daño.
end

-- Ejecuta un esquive (dash).
function CombatController:Dodge()
	self:_playDodgeFX()
	-- El dash de movimiento se aplica localmente; los i-frames los concede
	-- el servidor a través de la habilidad "dash" de la bendición.
end

-- ============================================================
-- EFECTOS VISUALES (stubs locales)
-- ============================================================

function CombatController:_playSkillFX(skillIndex: number)
	-- TODO: reproducir animación y partículas de la habilidad skillIndex.
end

function CombatController:_playBasicAttackFX()
	-- TODO: reproducir animación de ataque básico.
end

function CombatController:_playBlockFX(state: boolean)
	-- TODO: mostrar/ocultar el efecto visual de escudo de bloqueo.
end

function CombatController:_playDodgeFX()
	-- TODO: reproducir efecto de estela de esquive.
end

-- ============================================================
-- INPUT
-- ============================================================

function CombatController:_bindInputs()
	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then
			return -- el input fue consumido por la UI (ej. escribiendo en chat)
		end

		local key = input.KeyCode

		-- Habilidades Q / E / R
		local skillIndex = SKILL_KEYS[key]
		if skillIndex then
			self:UseSkill(skillIndex)
			return
		end

		-- Ataque básico (F)
		if key == Enum.KeyCode.F then
			self:BasicAttack()
		-- Bloqueo (G)
		elseif key == Enum.KeyCode.G then
			self:SetBlocking(true)
		-- Esquive (Shift izquierdo)
		elseif key == Enum.KeyCode.LeftShift then
			self:Dodge()
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.G then
			self:SetBlocking(false)
		end
	end)
end

-- ============================================================
-- CICLO DE VIDA DE KNIT
-- ============================================================

function CombatController:KnitStart()
	BlessingService = Knit.GetService("BlessingService")
	EnemyService = Knit.GetService("EnemyService")
	self:_bindInputs()
end

function CombatController:KnitInit()
end

return CombatController
