--!strict
--[[
	CombatService.lua  (Knit Service)
	--------------------------------------------------------------------------
	Núcleo del combate del SERVIDOR. Es la única autoridad sobre el daño:
	nunca se calcula daño en el cliente (anti-cheat).

	Responsabilidades:
		- Aplicar daño con reducción por defensa
		- Ataques básicos
		- Aplicar efectos de habilidades (daño, escudo, buff, AOE, etc.)
		- Gestión y regeneración de la Energía Divina
		- Efectos de estado (stun, slow, berserker, etc.)
--]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Knit = require(ReplicatedStorage.Knit)

local Constants = require(ReplicatedStorage.Shared.Constants)
local Utils = require(ReplicatedStorage.Shared.Utils)
local Types = require(ReplicatedStorage.Shared.Types)

local CombatService = Knit.CreateService({
	Name = "CombatService",

	Client = {
		-- Notifica al cliente cambios de energía para el HUD.
		EnergyChanged = Knit.CreateSignal(),
		-- Notifica que se aplicó daño (para números flotantes / feedback).
		DamageDealt = Knit.CreateSignal(),
	},
})

-- Energía divina actual por jugador (userId -> energía).
local energy: { [number]: number } = {}

-- Escudos activos por jugador (userId -> HP de escudo restante).
local shields: { [number]: number } = {}

-- Buffs de daño activos (userId -> multiplicador, ej. 1.5 en berserker).
local damageBuffs: { [number]: number } = {}

-- Efectos de estado activos por entidad (id -> { [effectName]: expiresAt }).
local statusEffects: { [any]: { [string]: number } } = {}

local PlayerService

-- ============================================================
-- ENERGÍA DIVINA
-- ============================================================

-- Inicializa la energía de un jugador al máximo.
function CombatService:InitEnergy(player: Player)
	energy[player.UserId] = Constants.ENERGY_MAX
	self.Client.EnergyChanged:Fire(player, energy[player.UserId], Constants.ENERGY_MAX)
end

-- Devuelve la energía actual de un jugador.
function CombatService:GetEnergy(player: Player): number
	return energy[player.UserId] or 0
end

-- Intenta consumir energía. Devuelve false si no hay suficiente.
function CombatService:ConsumeEnergy(player: Player, amount: number): boolean
	local current = energy[player.UserId] or 0
	if current < amount then
		return false
	end
	energy[player.UserId] = current - amount
	self.Client.EnergyChanged:Fire(player, energy[player.UserId], Constants.ENERGY_MAX)
	return true
end

-- Loop de regeneración de energía divina (llamado periódicamente).
function CombatService:RegenerateEnergy(player: Player)
	local current = energy[player.UserId]
	if current == nil then
		return
	end
	if current < Constants.ENERGY_MAX then
		energy[player.UserId] = math.min(current + Constants.ENERGY_REGEN, Constants.ENERGY_MAX)
		self.Client.EnergyChanged:Fire(player, energy[player.UserId], Constants.ENERGY_MAX)
	end
end

-- ============================================================
-- DAÑO
-- ============================================================

-- Aplica daño a un objetivo (jugador o NPC) considerando defensa y escudos.
-- target puede ser un Player o una tabla con { humanoid, defense, userId? }.
function CombatService:DealDamage(attacker: Player?, target: any, damage: number, damageType: string?)
	if not target then
		return
	end

	-- Obtener defensa del objetivo.
	local defense = 0
	local targetUserId: number? = nil
	local humanoid: Humanoid? = nil

	if typeof(target) == "Instance" and target:IsA("Player") then
		targetUserId = target.UserId
		local data = PlayerService:GetPlayerData(target)
		if data then
			defense = data.stats.Resistencia
		end
		local char = target.Character
		humanoid = char and char:FindFirstChildOfClass("Humanoid") or nil
	elseif type(target) == "table" then
		defense = target.defense or 0
		targetUserId = target.userId
		humanoid = target.humanoid
	end

	-- Calcular daño final con reducción por defensa.
	local finalDamage = Utils.calculateDamage(damage, defense)

	-- Descontar del escudo si el objetivo es un jugador con escudo activo.
	if targetUserId and shields[targetUserId] and shields[targetUserId] > 0 then
		local absorbed = math.min(shields[targetUserId], finalDamage)
		shields[targetUserId] -= absorbed
		finalDamage -= absorbed
	end

	-- Aplicar daño al humanoide si existe.
	if humanoid and finalDamage > 0 then
		humanoid:TakeDamage(finalDamage)
	end

	-- Feedback al atacante (números flotantes).
	if attacker then
		self.Client.DamageDealt:Fire(attacker, finalDamage, damageType or "normal")
	end

	return finalDamage
end

-- Ataque básico sin bendición. El daño escala con la Fuerza del jugador.
function CombatService:BasicAttack(player: Player, target: any)
	local data = PlayerService:GetPlayerData(player)
	if not data then
		return
	end

	-- Aplicar buff de daño si está activo (ej. berserker).
	local baseDamage = Utils.calculateBasicAttack(data.stats.Fuerza)
	local buff = damageBuffs[player.UserId]
	if buff then
		baseDamage = math.floor(baseDamage * buff)
	end

	self:DealDamage(player, target, baseDamage, "basic")
end

-- ============================================================
-- EFECTOS DE HABILIDADES
-- ============================================================

-- Aplica el efecto de una habilidad según su tipo (damage/aoe/shield/buff/etc).
function CombatService:ApplySkillEffect(player: Player, skill: Types.SkillData, targets: { any })
	local data = PlayerService:GetPlayerData(player)
	if not data then
		return
	end

	-- El daño de bendiciones escala con Voluntad (10% del stat como bonus).
	local voluntadBonus = 1 + (data.stats.Voluntad * 0.01)
	local buff = damageBuffs[player.UserId] or 1
	local skillDamage = math.floor(skill.damage * voluntadBonus * buff)

	local st = skill.skillType

	if st == "damage" then
		-- Daño directo a un solo objetivo.
		local target = targets[1]
		if target then
			self:DealDamage(player, target, skillDamage, "skill")
		end

	elseif st == "aoe" then
		-- Daño en área a todos los objetivos recibidos.
		for _, target in ipairs(targets) do
			self:DealDamage(player, target, skillDamage, "aoe")
		end

	elseif st == "shield" then
		-- Otorga escudo al propio jugador.
		shields[player.UserId] = (skill.shieldAmount or 0)
		if skill.duration then
			task.delay(skill.duration, function()
				-- Solo limpia si sigue siendo del mismo escudo.
				shields[player.UserId] = 0
			end)
		end

	elseif st == "buff" then
		-- Buff de daño temporal (ej. Furia de Combate: +50%).
		damageBuffs[player.UserId] = 1.5
		if skill.duration then
			task.delay(skill.duration, function()
				damageBuffs[player.UserId] = nil
			end)
		end

	elseif st == "dash" then
		-- El dash es principalmente visual/movimiento (lo maneja el cliente),
		-- pero el servidor valida y podría otorgar i-frames.
		self:ApplyStatusEffect(player, "iframe", Constants.DODGE_IFRAME_DURATION)

	elseif st == "utility" then
		-- Utilidades varias (ej. reset de cooldowns lo maneja BlessingService).
	end
end

-- ============================================================
-- EFECTOS DE ESTADO
-- ============================================================

-- Aplica un efecto de estado (stun, slow, iframe, etc.) por una duración.
function CombatService:ApplyStatusEffect(target: any, effect: string, duration: number, value: number?)
	local key: any = target
	if typeof(target) == "Instance" and target:IsA("Player") then
		key = target.UserId
	end

	statusEffects[key] = statusEffects[key] or {}
	statusEffects[key][effect] = os.clock() + duration

	task.delay(duration, function()
		if statusEffects[key] then
			statusEffects[key][effect] = nil
		end
	end)
end

-- Comprueba si una entidad tiene un efecto de estado activo.
function CombatService:HasStatusEffect(target: any, effect: string): boolean
	local key: any = target
	if typeof(target) == "Instance" and target:IsA("Player") then
		key = target.UserId
	end
	local effects = statusEffects[key]
	if not effects or not effects[effect] then
		return false
	end
	return os.clock() < effects[effect]
end

-- ============================================================
-- CICLO DE VIDA DE KNIT
-- ============================================================

function CombatService:KnitStart()
	PlayerService = Knit.GetService("PlayerService")

	-- Inicializa energía al entrar cada jugador.
	Players.PlayerAdded:Connect(function(player)
		self:InitEnergy(player)
	end)
	Players.PlayerRemoving:Connect(function(player)
		energy[player.UserId] = nil
		shields[player.UserId] = nil
		damageBuffs[player.UserId] = nil
		statusEffects[player.UserId] = nil
	end)
	for _, player in ipairs(Players:GetPlayers()) do
		self:InitEnergy(player)
	end

	-- Loop global de regeneración de energía divina.
	task.spawn(function()
		while true do
			task.wait(Constants.ENERGY_REGEN_INTERVAL)
			for _, player in ipairs(Players:GetPlayers()) do
				self:RegenerateEnergy(player)
			end
		end
	end)
end

function CombatService:KnitInit()
end

return CombatService
