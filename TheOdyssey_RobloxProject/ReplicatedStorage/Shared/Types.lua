--!strict
--[[
	Types.lua
	--------------------------------------------------------------------------
	Definiciones de tipos compartidos de "The Odyssey" usando el sistema
	de tipado de Luau. Estos tipos se usan en todo el proyecto (servidor y
	cliente) para autocompletado y validación estática.

	Uso:
		local Types = require(ReplicatedStorage.Shared.Types)
		local data: Types.PlayerData = ...
--]]

local Types = {}

-- ============================================================
-- STATS DEL JUGADOR
-- ============================================================
export type Stats = {
	Fuerza: number,
	Agilidad: number,
	Voluntad: number,
	Resistencia: number,
	Fortuna: number,
}

-- ============================================================
-- DATOS DEL JUGADOR
-- Estructura completa que se persiste en DataStore2.
-- ============================================================
export type PlayerData = {
	userId: number,           -- ID único de Roblox del jugador
	level: number,            -- Nivel actual (1-100 en Fase 1)
	xp: number,               -- XP acumulada en el nivel actual
	rank: string,             -- Nombre del rango actual (ej. "Mortal")
	stats: Stats,             -- Atributos del jugador
	statPoints: number,       -- Puntos de stats sin gastar
	blessings: { string },    -- IDs de bendiciones desbloqueadas
	equippedBlessing: string?,-- ID de la bendición equipada (o nil)
	afinidad: { [string]: number }, -- Afinidad por bendición (0-100)
	dracmas: number,          -- Moneda del jugador
	race: string,             -- Raza (Humano, Espartano, etc.)
	class: string?,           -- Clase (opcional en Fase 1)
	maxHP: number,            -- HP máximo calculado
}

-- ============================================================
-- HABILIDAD (SKILL)
-- Una habilidad individual perteneciente a una bendición.
-- ============================================================
export type SkillData = {
	id: string,           -- Identificador único de la habilidad
	name: string,         -- Nombre visible en español
	damage: number,       -- Daño base (0 si es utilidad/escudo)
	cooldown: number,     -- Tiempo de reutilización en segundos
	energyCost: number,   -- Coste de energía divina
	range: number,        -- Alcance en studs
	skillType: string,    -- "damage" | "aoe" | "shield" | "buff" | "utility" | "dash"
	radius: number?,      -- Radio del AOE (si aplica)
	shieldAmount: number?,-- Cantidad de escudo (si aplica)
	duration: number?,    -- Duración del efecto en segundos (si aplica)
	description: string,  -- Descripción de la habilidad
}

-- ============================================================
-- BENDICIÓN DIVINA
-- ============================================================
export type BlessingData = {
	id: string,           -- Identificador único de la bendición
	name: string,         -- Nombre visible (ej. "Bendición del Rayo")
	god: string,          -- Dios asociado (ej. "Zeus")
	rarity: string,       -- Rareza (ej. "Olímpica")
	element: string,      -- Elemento (ej. "Rayo", "Mar")
	skills: { SkillData },-- Lista de habilidades (Q, E, R)
	description: string,  -- Descripción/lore corta
}

-- ============================================================
-- ENEMIGO
-- ============================================================
export type DropData = {
	itemId: string,   -- Identificador del ítem que dropea
	chance: number,   -- Probabilidad (0-1) de dropeo
}

export type EnemyData = {
	id: string,               -- Identificador único
	name: string,             -- Nombre visible en español
	level: number,            -- Nivel del enemigo (o nivel del jefe)
	minLevel: number?,        -- Nivel mínimo de aparición (enemigos comunes)
	maxLevel: number?,        -- Nivel máximo de aparición (enemigos comunes)
	hp: number,               -- Puntos de vida
	damage: number,           -- Daño por ataque
	defense: number,          -- Defensa (reduce daño recibido)
	xpReward: number,         -- XP otorgada al derrotarlo
	dracmasReward: number,    -- Dracmas otorgadas al derrotarlo
	isBoss: boolean,          -- true si es jefe
	drops: { DropData },      -- Tabla de drops
	mechanic: string?,        -- Mecánica especial (solo jefes)
}

-- ============================================================
-- EFECTO DE ESTADO (status effect)
-- ============================================================
export type StatusEffect = {
	name: string,     -- "stun" | "slow" | "burn" | "berserker" | etc.
	duration: number, -- Duración en segundos
	value: number?,   -- Valor asociado (ej. % de slow o de buff)
}

return Types
