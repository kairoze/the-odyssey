--!strict
--[[
	EnemyService.lua  (Knit Service)
	--------------------------------------------------------------------------
	Gestiona la aparición (spawn) e IA básica de los enemigos de la Zona 1.
	Cuando un enemigo muere, otorga XP y dracmas al jugador que lo derrotó
	(a través de PlayerService) y calcula los drops.

	NOTA: La creación de los modelos 3D reales de enemigos depende de assets
	de Roblox Studio. Este servicio provee la LÓGICA y estructura; la parte
	visual (Model, Humanoid) se enlaza cuando existan los assets de la Zona 1.
--]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Knit)

local Utils = require(ReplicatedStorage.Shared.Utils)
local Types = require(ReplicatedStorage.Shared.Types)
local EnemiesData = require(ReplicatedStorage.Data.Enemies)

local EnemyService = Knit.CreateService({
	Name = "EnemyService",

	Client = {
		-- Notifica a los clientes cuando aparece un enemigo (para minimapa, etc.).
		EnemySpawned = Knit.CreateSignal(),
		-- Notifica cuando un enemigo muere.
		EnemyDied = Knit.CreateSignal(),
	},
})

-- Registro de enemigos vivos en el mundo (spawnId -> estado en runtime).
type LiveEnemy = {
	spawnId: number,
	data: Types.EnemyData,
	currentHP: number,
	model: Instance?,
}
local liveEnemies: { [number]: LiveEnemy } = {}
local nextSpawnId = 0

local PlayerService
local CombatService

-- ============================================================
-- SPAWN
-- ============================================================

-- Crea una instancia lógica de un enemigo a partir de su id de datos.
-- position: Vector3 donde aparecería (opcional en esta fase).
function EnemyService:SpawnEnemy(enemyId: string, position: Vector3?): number?
	local data = EnemiesData.get(enemyId)
	if not data then
		warn(("[EnemyService] Enemigo inexistente: %s"):format(tostring(enemyId)))
		return nil
	end

	nextSpawnId += 1
	local spawnId = nextSpawnId

	liveEnemies[spawnId] = {
		spawnId = spawnId,
		data = data,
		currentHP = data.hp,
		model = nil, -- se asignará el Model 3D cuando exista el asset
	}

	self.Client.EnemySpawned:Fire(spawnId, data.id, position)
	return spawnId
end

-- Aparece un enemigo común apropiado para un nivel dado, en la zona indicada.
function EnemyService:SpawnRandomForLevel(zoneName: string, level: number, position: Vector3?): number?
	local spawnable = EnemiesData.getSpawnableForLevel(zoneName, level)
	if #spawnable == 0 then
		return nil
	end
	local chosen = spawnable[math.random(1, #spawnable)]
	return self:SpawnEnemy(chosen.id, position)
end

-- ============================================================
-- DAÑO Y MUERTE
-- ============================================================

-- Aplica daño a un enemigo vivo. Si muere, otorga recompensas.
function EnemyService:DamageEnemy(spawnId: number, attacker: Player, damage: number)
	local enemy = liveEnemies[spawnId]
	if not enemy then
		return
	end

	-- Delegar el cálculo real de daño al CombatService (defensa, etc.).
	local finalDamage = CombatService:DealDamage(attacker, {
		defense = enemy.data.defense,
		humanoid = nil, -- sin humanoide en la capa lógica
	}, damage, "skill") or damage

	enemy.currentHP -= finalDamage

	if enemy.currentHP <= 0 then
		self:KillEnemy(spawnId, attacker)
	end
end

-- Mata a un enemigo: otorga XP, dracmas y drops al jugador vencedor.
function EnemyService:KillEnemy(spawnId: number, killer: Player)
	local enemy = liveEnemies[spawnId]
	if not enemy then
		return
	end
	local data = enemy.data

	-- Otorgar XP y dracmas al jugador.
	PlayerService:AddXP(killer, data.xpReward)

	-- La Fortuna del jugador aumenta las dracmas obtenidas.
	local playerData = PlayerService:GetPlayerData(killer)
	local fortuna = playerData and playerData.stats.Fortuna or 0
	local dracmas = math.floor(data.dracmasReward * (1 + fortuna * 0.01))
	PlayerService:AddDracmas(killer, dracmas)

	-- Calcular drops según probabilidad (afectada por Fortuna).
	local droppedItems = {}
	for _, drop in ipairs(data.drops) do
		if Utils.rollChance(drop.chance, fortuna) then
			table.insert(droppedItems, drop.itemId)
		end
	end

	-- Limpiar del registro y destruir el modelo si existe.
	if enemy.model then
		enemy.model:Destroy()
	end
	liveEnemies[spawnId] = nil

	self.Client.EnemyDied:Fire(spawnId, killer, droppedItems)
end

-- ============================================================
-- IA BÁSICA (esqueleto)
-- ============================================================

-- Punto de entrada para la IA de un enemigo. En esta fase es un esqueleto:
-- perseguir al jugador más cercano y atacar en rango. Se completará cuando
-- existan los modelos 3D y el NavMesh/pathfinding de la Zona 1.
function EnemyService:_runAI(spawnId: number)
	-- TODO (Fase construcción de mapa):
	--  1) Buscar jugador más cercano en rango de agro
	--  2) Usar PathfindingService para acercarse
	--  3) Atacar con CombatService:DealDamage cuando esté en rango
	--  4) Regresar al punto de spawn si el jugador se aleja demasiado
end

-- ============================================================
-- CONSULTA
-- ============================================================

-- Devuelve el estado en runtime de un enemigo vivo.
function EnemyService:GetLiveEnemy(spawnId: number): LiveEnemy?
	return liveEnemies[spawnId]
end

-- ============================================================
-- API DE CLIENTE
-- ============================================================

-- El cliente reporta que golpeó a un enemigo; el servidor valida y aplica.
-- (La validación de rango/línea de visión se ampliará en fases posteriores.)
function EnemyService.Client:AttackEnemy(player: Player, spawnId: number, skillDamage: number): boolean
	local enemy = self.Server:GetLiveEnemy(spawnId)
	if not enemy then
		return false
	end
	self.Server:DamageEnemy(spawnId, player, skillDamage)
	return true
end

-- ============================================================
-- CICLO DE VIDA DE KNIT
-- ============================================================

function EnemyService:KnitStart()
	PlayerService = Knit.GetService("PlayerService")
	CombatService = Knit.GetService("CombatService")
end

function EnemyService:KnitInit()
end

return EnemyService
