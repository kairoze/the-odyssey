--!strict
--[[
	PlayerService.lua  (Knit Service)
	--------------------------------------------------------------------------
	Gestiona todos los datos del jugador: carga/guardado con DataStore2,
	niveles, XP, stats, dracmas y bendición equipada.

	Es la ÚNICA fuente de verdad de los datos del jugador. Otros servicios
	(Blessing, Combat, Economy) leen/escriben a través de este servicio.

	Dependencias:
		- Knit
		- DataStore2 (ReplicatedStorage o ServerStorage)
--]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Knit = require(ReplicatedStorage.Knit)

-- DataStore2 (asegúrate de instalarlo — ver README)
local DataStore2 = require(ReplicatedStorage:WaitForChild("DataStore2"))

local Constants = require(ReplicatedStorage.Shared.Constants)
local Utils = require(ReplicatedStorage.Shared.Utils)
local Types = require(ReplicatedStorage.Shared.Types)
local LevelData = require(ReplicatedStorage.Data.LevelData)

-- Creación del servicio Knit
local PlayerService = Knit.CreateService({
	Name = "PlayerService",

	-- API expuesta al CLIENTE. Todo lo de .Client es accesible desde los
	-- Controllers del cliente vía Knit.
	Client = {
		-- Señal para notificar al cliente que sus datos cambiaron (HUD).
		DataUpdated = Knit.CreateSignal(),
		-- Señal para notificar subida de nivel (efectos, notificación UI).
		LeveledUp = Knit.CreateSignal(),
	},
})

-- Caché en memoria de los datos de cada jugador (por userId)
local playerDataCache: { [number]: Types.PlayerData } = {}

-- Señal SERVIDOR interna: otros servicios pueden escuchar subidas de nivel.
-- Se inicializa en KnitStart.
PlayerService.PlayerLeveledUp = nil

-- ============================================================
-- CREACIÓN DE DATOS POR DEFECTO
-- ============================================================

-- Construye la estructura de datos inicial para un jugador nuevo.
local function createDefaultData(userId: number): Types.PlayerData
	local raceInfo = Constants.RACES[Constants.DEFAULT_RACE]
	local stats = Utils.deepCopy(raceInfo.baseStats)

	local data: Types.PlayerData = {
		userId = userId,
		level = 1,
		xp = 0,
		rank = Constants.RANKS.MORTAL.name,
		stats = stats :: any,
		statPoints = 0,
		blessings = {},
		equippedBlessing = nil,
		afinidad = {},
		dracmas = Constants.STARTING_DRACMAS,
		race = Constants.DEFAULT_RACE,
		class = nil,
		maxHP = Utils.calculateMaxHP(raceInfo.baseHP, stats.Resistencia),
	}
	return data
end

-- ============================================================
-- CARGA / GUARDADO (DataStore2)
-- ============================================================

-- Carga (o crea) los datos del jugador desde DataStore2 con manejo de errores.
function PlayerService:LoadPlayerData(player: Player)
	local userId = player.UserId

	-- DataStore2 gestiona reintentos y caché internamente, pero envolvemos
	-- en pcall por seguridad ante fallos de red.
	local store = DataStore2(Constants.DATASTORE_KEY, player)

	local ok, savedData = pcall(function()
		return store:Get(nil)
	end)

	local data: Types.PlayerData
	if ok and savedData ~= nil then
		-- Fusiona con datos por defecto para migrar campos nuevos.
		data = self:_mergeWithDefaults(savedData, userId)
	else
		if not ok then
			warn(("[PlayerService] Error cargando datos de %s: %s"):format(player.Name, tostring(savedData)))
		end
		data = createDefaultData(userId)
	end

	playerDataCache[userId] = data
	self:_pushToClient(player)
	return data
end

-- Fusiona datos guardados con la estructura por defecto (migración segura).
function PlayerService:_mergeWithDefaults(saved: any, userId: number): Types.PlayerData
	local default = createDefaultData(userId)
	for key, value in pairs(saved) do
		default[key] = value
	end
	-- Recalcula maxHP por si cambió la fórmula o la Resistencia.
	local raceInfo = Constants.RACES[default.race] or Constants.RACES[Constants.DEFAULT_RACE]
	default.maxHP = Utils.calculateMaxHP(raceInfo.baseHP, default.stats.Resistencia)
	return default
end

-- Guarda los datos del jugador en DataStore2 con manejo de errores.
function PlayerService:SavePlayerData(player: Player)
	local userId = player.UserId
	local data = playerDataCache[userId]
	if not data then
		return
	end

	local ok, err = pcall(function()
		local store = DataStore2(Constants.DATASTORE_KEY, player)
		store:Set(data)
		store:Save()
	end)

	if not ok then
		warn(("[PlayerService] Error guardando datos de %s: %s"):format(player.Name, tostring(err)))
	end
end

-- ============================================================
-- ACCESO A DATOS
-- ============================================================

-- Devuelve los datos en caché de un jugador (o nil si no están cargados).
function PlayerService:GetPlayerData(player: Player): Types.PlayerData?
	return playerDataCache[player.UserId]
end

-- Envía los datos actuales al cliente para actualizar su HUD.
function PlayerService:_pushToClient(player: Player)
	local data = playerDataCache[player.UserId]
	if data then
		self.Client.DataUpdated:Fire(player, data)
	end
end

-- ============================================================
-- XP Y NIVELES
-- ============================================================

-- Añade XP al jugador y gestiona subidas de nivel en cadena.
function PlayerService:AddXP(player: Player, amount: number)
	local data = playerDataCache[player.UserId]
	if not data or amount <= 0 then
		return
	end
	if data.level >= Constants.MAX_LEVEL then
		return -- ya en nivel máximo
	end

	data.xp += amount

	-- Puede subir varios niveles de golpe si la XP es suficiente.
	local xpNeeded = LevelData.getXPForNextLevel(data.level)
	while data.level < Constants.MAX_LEVEL and xpNeeded > 0 and data.xp >= xpNeeded do
		data.xp -= xpNeeded
		self:LevelUp(player)
		xpNeeded = LevelData.getXPForNextLevel(data.level)
	end

	self:_pushToClient(player)
end

-- Sube de nivel al jugador: otorga puntos de stats y verifica rango.
function PlayerService:LevelUp(player: Player)
	local data = playerDataCache[player.UserId]
	if not data or data.level >= Constants.MAX_LEVEL then
		return
	end

	data.level += 1
	data.statPoints += Constants.STAT_POINTS_PER_LEVEL

	-- Verifica si el jugador cambió de rango con el nuevo nivel.
	local newRank = Utils.getRankForLevel(data.level)
	if newRank ~= data.rank then
		data.rank = newRank
	end

	-- Notifica al servidor (otros servicios) y al cliente.
	if PlayerService.PlayerLeveledUp then
		PlayerService.PlayerLeveledUp:Fire(player, data.level)
	end
	self.Client.LeveledUp:Fire(player, data.level)
end

-- ============================================================
-- STATS
-- ============================================================

-- Gasta un punto de stat para aumentar un atributo (Fuerza, Agilidad, etc.).
function PlayerService:UpdateStat(player: Player, statName: string, amount: number): boolean
	local data = playerDataCache[player.UserId]
	if not data then
		return false
	end
	if data.stats[statName] == nil then
		warn(("[PlayerService] Stat inválido: %s"):format(tostring(statName)))
		return false
	end
	if amount <= 0 or data.statPoints < amount then
		return false -- no hay puntos suficientes
	end

	data.stats[statName] += amount
	data.statPoints -= amount

	-- Si se subió Resistencia, recalcular HP máximo.
	if statName == "Resistencia" then
		local raceInfo = Constants.RACES[data.race] or Constants.RACES[Constants.DEFAULT_RACE]
		data.maxHP = Utils.calculateMaxHP(raceInfo.baseHP, data.stats.Resistencia)
	end

	self:_pushToClient(player)
	return true
end

-- ============================================================
-- ECONOMÍA (dracmas)
-- ============================================================

-- Añade (o resta, con amount negativo) dracmas al jugador.
function PlayerService:AddDracmas(player: Player, amount: number): boolean
	local data = playerDataCache[player.UserId]
	if not data then
		return false
	end
	if data.dracmas + amount < 0 then
		return false -- fondos insuficientes
	end
	data.dracmas += amount
	self:_pushToClient(player)
	return true
end

-- ============================================================
-- BENDICIONES
-- ============================================================

-- Marca una bendición como equipada en los datos del jugador.
-- La validación de existencia la hace BlessingService.
function PlayerService:EquipBlessing(player: Player, blessingId: string)
	local data = playerDataCache[player.UserId]
	if not data then
		return
	end

	-- Añade a la lista de desbloqueadas si aún no la tiene.
	if not table.find(data.blessings, blessingId) then
		table.insert(data.blessings, blessingId)
	end
	-- Inicializa afinidad si es la primera vez.
	if data.afinidad[blessingId] == nil then
		data.afinidad[blessingId] = 0
	end

	data.equippedBlessing = blessingId
	self:_pushToClient(player)
end

-- ============================================================
-- API DE CLIENTE (invocable desde Controllers)
-- ============================================================

-- Permite al cliente solicitar sus propios datos (ej. al cargar el HUD).
function PlayerService.Client:GetData(player: Player): Types.PlayerData?
	return self.Server:GetPlayerData(player)
end

-- Permite al cliente gastar puntos de stat.
function PlayerService.Client:SpendStatPoint(player: Player, statName: string): boolean
	return self.Server:UpdateStat(player, statName, 1)
end

-- ============================================================
-- CICLO DE VIDA DE KNIT
-- ============================================================

function PlayerService:KnitStart()
	-- Crea la señal servidor para subidas de nivel.
	local Signal = require(ReplicatedStorage.Knit.Util.Signal)
	self.PlayerLeveledUp = Signal.new()

	-- Carga datos cuando un jugador entra.
	Players.PlayerAdded:Connect(function(player)
		self:LoadPlayerData(player)
	end)

	-- Guarda datos cuando un jugador sale.
	Players.PlayerRemoving:Connect(function(player)
		self:SavePlayerData(player)
		playerDataCache[player.UserId] = nil
	end)

	-- Guarda a todos al cerrar el servidor (BindToClose).
	game:BindToClose(function()
		for _, player in ipairs(Players:GetPlayers()) do
			self:SavePlayerData(player)
		end
	end)

	-- Cubre a jugadores que entraron antes de que Knit iniciara.
	for _, player in ipairs(Players:GetPlayers()) do
		self:LoadPlayerData(player)
	end
end

function PlayerService:KnitInit()
	-- Nada que inicializar antes del start por ahora.
end

return PlayerService
