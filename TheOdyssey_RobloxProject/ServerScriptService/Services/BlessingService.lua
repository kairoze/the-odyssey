--!strict
--[[
	BlessingService.lua  (Knit Service)
	--------------------------------------------------------------------------
	Gestiona las Bendiciones Divinas: equipar/desequipar, consultar datos,
	afinidad y el uso de habilidades (que delega el daño al CombatService).

	Nunca aplica daño directamente — solo valida cooldowns y energía, y
	luego pide al CombatService que ejecute el efecto (separación de
	responsabilidades y seguridad servidor).
--]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Knit)

local Constants = require(ReplicatedStorage.Shared.Constants)
local Types = require(ReplicatedStorage.Shared.Types)
local BlessingsData = require(ReplicatedStorage.Data.Blessings)

local BlessingService = Knit.CreateService({
	Name = "BlessingService",

	Client = {
		-- Notifica al cliente el estado de cooldowns tras usar una skill.
		SkillUsed = Knit.CreateSignal(),
		-- Notifica cuando la afinidad de una bendición llega al 100%.
		AfinidadMaxed = Knit.CreateSignal(),
	},
})

-- Registro de cooldowns activos por jugador y por skill.
-- cooldowns[userId][skillId] = os.clock() en que estará disponible de nuevo.
local cooldowns: { [number]: { [string]: number } } = {}

-- Referencias a otros servicios (resueltas en KnitStart).
local PlayerService
local CombatService

-- ============================================================
-- CONSULTA DE DATOS
-- ============================================================

-- Devuelve la data completa de una bendición por id.
function BlessingService:GetBlessingData(blessingId: string): Types.BlessingData?
	return BlessingsData.get(blessingId)
end

-- ============================================================
-- EQUIPAR / DESEQUIPAR
-- ============================================================

-- Equipa una bendición al jugador tras validar que existe.
function BlessingService:EquipBlessing(player: Player, blessingId: string): boolean
	local blessing = BlessingsData.get(blessingId)
	if not blessing then
		warn(("[BlessingService] Bendición inexistente: %s"):format(tostring(blessingId)))
		return false
	end

	PlayerService:EquipBlessing(player, blessingId)

	-- Reinicia los cooldowns de la nueva bendición.
	cooldowns[player.UserId] = {}
	return true
end

-- Desequipa la bendición actual del jugador.
function BlessingService:UnequipBlessing(player: Player)
	local data = PlayerService:GetPlayerData(player)
	if data then
		data.equippedBlessing = nil
	end
	cooldowns[player.UserId] = {}
end

-- ============================================================
-- AFINIDAD
-- ============================================================

-- Suma afinidad a la bendición equipada. Al llegar a 100% dispara evento.
function BlessingService:AddAfinidad(player: Player, amount: number)
	local data = PlayerService:GetPlayerData(player)
	if not data or not data.equippedBlessing then
		return
	end
	local blessingId = data.equippedBlessing
	local current = data.afinidad[blessingId] or 0
	local newValue = math.clamp(current + amount, 0, Constants.MAX_AFINIDAD)
	data.afinidad[blessingId] = newValue

	if current < Constants.MAX_AFINIDAD and newValue >= Constants.MAX_AFINIDAD then
		-- Maestría alcanzada.
		self.Client.AfinidadMaxed:Fire(player, blessingId)
	end
end

-- ============================================================
-- USO DE HABILIDADES
-- ============================================================

-- Valida cooldown y energía, consume recursos y delega el efecto al Combat.
-- skillIndex: 1, 2 o 3 (habilidades Q, E, R).
function BlessingService:UseSkill(player: Player, skillIndex: number, targets: { any }?): boolean
	local data = PlayerService:GetPlayerData(player)
	if not data or not data.equippedBlessing then
		return false
	end

	local blessing = BlessingsData.get(data.equippedBlessing)
	if not blessing then
		return false
	end

	local skill = blessing.skills[skillIndex]
	if not skill then
		warn(("[BlessingService] Índice de skill inválido: %s"):format(tostring(skillIndex)))
		return false
	end

	local userId = player.UserId
	cooldowns[userId] = cooldowns[userId] or {}

	-- 1) Validar cooldown
	local now = os.clock()
	local readyAt = cooldowns[userId][skill.id]
	if readyAt and now < readyAt then
		return false -- todavía en cooldown
	end

	-- 2) Validar y consumir energía (delegado al CombatService, que gestiona
	--    la energía actual de cada jugador).
	if not CombatService:ConsumeEnergy(player, skill.energyCost) then
		return false -- energía insuficiente
	end

	-- 3) Registrar cooldown
	cooldowns[userId][skill.id] = now + skill.cooldown

	-- 4) Delegar el efecto de la habilidad al CombatService
	CombatService:ApplySkillEffect(player, skill, targets or {})

	-- 5) Caso especial: "Sabiduría Divina" reinicia todos los cooldowns.
	if skill.id == "sabiduria_3" then
		cooldowns[userId] = {}
	end

	-- 6) Ganar un poco de afinidad al usar habilidades
	self:AddAfinidad(player, 1)

	-- 7) Avisar al cliente para actualizar UI de cooldown
	self.Client.SkillUsed:Fire(player, skillIndex, skill.cooldown)
	return true
end

-- ============================================================
-- API DE CLIENTE
-- ============================================================

-- El cliente equipa una bendición (ej. desde un menú).
function BlessingService.Client:Equip(player: Player, blessingId: string): boolean
	return self.Server:EquipBlessing(player, blessingId)
end

-- El cliente solicita usar una habilidad. targets se resuelve/valida en servidor.
function BlessingService.Client:UseSkill(player: Player, skillIndex: number, targets: { any }?): boolean
	return self.Server:UseSkill(player, skillIndex, targets)
end

-- El cliente pide la data de una bendición (para mostrar en UI).
function BlessingService.Client:GetBlessingData(player: Player, blessingId: string): Types.BlessingData?
	return self.Server:GetBlessingData(blessingId)
end

-- ============================================================
-- CICLO DE VIDA DE KNIT
-- ============================================================

function BlessingService:KnitStart()
	PlayerService = Knit.GetService("PlayerService")
	CombatService = Knit.GetService("CombatService")
end

function BlessingService:KnitInit()
end

return BlessingService
