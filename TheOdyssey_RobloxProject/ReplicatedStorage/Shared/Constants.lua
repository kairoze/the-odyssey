--!strict
--[[
	Constants.lua
	--------------------------------------------------------------------------
	Constantes globales del juego "The Odyssey".
	Contiene toda la configuración balanceada de la Fase 1 (Alpha):
	niveles, rangos, stats base por raza, energía divina y escalado de XP.

	IMPORTANTE: Este módulo es compartido (ReplicatedStorage) y NO debe
	contener lógica — solo datos de configuración de solo lectura.
--]]

local Constants = {}

-- ============================================================
-- NIVELES Y PROGRESIÓN
-- ============================================================

-- Nivel máximo alcanzable en la Fase 1 Alpha (rango Mortal)
Constants.MAX_LEVEL = 100

-- Puntos de stats otorgados al jugador por cada nivel que sube
Constants.STAT_POINTS_PER_LEVEL = 3

-- Fórmula de XP: XP_requerida(n) = XP_BASE_MULTIPLIER * (n ^ LEVEL_SCALING)
-- Estos valores se usan en LevelData.lua para generar la tabla completa.
Constants.XP_BASE_MULTIPLIER = 100
Constants.LEVEL_SCALING = 1.5

-- ============================================================
-- RANGOS (agrupaciones de niveles)
-- En la Fase 1 solo existe el rango Mortal. Se añadirán más en fases futuras.
-- ============================================================
Constants.RANKS = {
	MORTAL = { min = 1, max = 100, name = "Mortal" },
	-- Reservado para fases futuras:
	-- HEROE   = { min = 101, max = 200, name = "Héroe" },
	-- SEMIDIOS= { min = 201, max = 300, name = "Semidiós" },
}

-- ============================================================
-- STATS (atributos del jugador)
-- Nombres de los 5 stats principales del juego.
-- ============================================================
Constants.STAT_NAMES = {
	"Fuerza",      -- Aumenta daño físico
	"Agilidad",    -- Aumenta velocidad de movimiento y esquive
	"Voluntad",    -- Aumenta daño de bendiciones y energía divina
	"Resistencia", -- Aumenta HP máximo y defensa
	"Fortuna",     -- Aumenta drops y dracmas obtenidas
}

-- ============================================================
-- STATS BASE POR RAZA
-- Cada raza tiene un reparto inicial distinto de atributos.
-- Estos son los valores en el nivel 1.
-- ============================================================
Constants.RACES = {
	Humano = {
		name = "Humano",
		description = "Equilibrado en todos los aspectos.",
		baseStats = { Fuerza = 10, Agilidad = 10, Voluntad = 10, Resistencia = 10, Fortuna = 10 },
		baseHP = 100,
	},
	Espartano = {
		name = "Espartano",
		description = "Guerrero nato: alta fuerza y resistencia.",
		baseStats = { Fuerza = 15, Agilidad = 8, Voluntad = 6, Resistencia = 14, Fortuna = 7 },
		baseHP = 130,
	},
	Ateniense = {
		name = "Ateniense",
		description = "Sabio y estratega: alta voluntad y fortuna.",
		baseStats = { Fuerza = 7, Agilidad = 10, Voluntad = 15, Resistencia = 8, Fortuna = 12 },
		baseHP = 90,
	},
	Minoico = {
		name = "Minoico",
		description = "Ágil navegante: alta agilidad y fortuna.",
		baseStats = { Fuerza = 9, Agilidad = 15, Voluntad = 9, Resistencia = 9, Fortuna = 13 },
		baseHP = 100,
	},
	Semidios = {
		name = "Semidiós",
		description = "Sangre divina: superior en todo, raro de obtener.",
		baseStats = { Fuerza = 14, Agilidad = 14, Voluntad = 14, Resistencia = 14, Fortuna = 14 },
		baseHP = 150,
	},
}

-- Raza por defecto asignada a nuevos jugadores
Constants.DEFAULT_RACE = "Humano"

-- ============================================================
-- ENERGÍA DIVINA
-- Recurso usado para lanzar habilidades de las Bendiciones.
-- ============================================================
Constants.ENERGY_MAX = 100          -- Energía máxima
Constants.ENERGY_REGEN = 5          -- Energía regenerada por segundo
Constants.ENERGY_REGEN_INTERVAL = 1 -- Intervalo del loop de regeneración (segundos)

-- ============================================================
-- COMBATE
-- ============================================================
-- Fórmula de reducción de daño por defensa:
-- daño_final = daño * (100 / (100 + defensa))
Constants.DEFENSE_CONSTANT = 100

-- Multiplicador de daño de ataque básico según Fuerza
Constants.BASIC_ATTACK_BASE_DAMAGE = 10
Constants.BASIC_ATTACK_STR_SCALING = 1.5

-- Porcentaje de reducción de daño al bloquear
Constants.BLOCK_DAMAGE_REDUCTION = 0.6 -- 60% menos daño al bloquear

-- Duración de invulnerabilidad al esquivar (segundos)
Constants.DODGE_IFRAME_DURATION = 0.4

-- ============================================================
-- HP / VIDA
-- ============================================================
-- HP ganado por punto de Resistencia
Constants.HP_PER_RESISTANCE = 10

-- ============================================================
-- AFINIDAD DE BENDICIONES
-- La afinidad va de 0 a 100%. Al llegar a 100% se desbloquea maestría.
-- ============================================================
Constants.MAX_AFINIDAD = 100

-- ============================================================
-- ECONOMÍA
-- ============================================================
Constants.STARTING_DRACMAS = 50 -- Dracmas iniciales de un jugador nuevo

-- ============================================================
-- DATASTORE
-- ============================================================
Constants.DATASTORE_KEY = "PlayerData_v1" -- Clave principal de DataStore2

return Constants
