--!strict
--[[
	Utils.lua
	--------------------------------------------------------------------------
	Funciones utilitarias compartidas entre servidor y cliente.
	No contiene estado — solo funciones puras reutilizables.
--]]

local Constants = require(script.Parent.Constants)

local Utils = {}

-- ============================================================
-- MATEMÁTICAS / COMBATE
-- ============================================================

-- Calcula el daño final aplicando la reducción por defensa.
-- Fórmula: daño * (K / (K + defensa)), donde K = DEFENSE_CONSTANT.
function Utils.calculateDamage(baseDamage: number, defense: number): number
	local reduction = Constants.DEFENSE_CONSTANT / (Constants.DEFENSE_CONSTANT + math.max(defense, 0))
	return math.max(math.floor(baseDamage * reduction), 1) -- mínimo 1 de daño
end

-- Calcula el HP máximo del jugador según su HP base de raza y su Resistencia.
function Utils.calculateMaxHP(baseHP: number, resistencia: number): number
	return baseHP + (resistencia * Constants.HP_PER_RESISTANCE)
end

-- Calcula el daño de un ataque básico según la Fuerza del jugador.
function Utils.calculateBasicAttack(fuerza: number): number
	return math.floor(Constants.BASIC_ATTACK_BASE_DAMAGE + (fuerza * Constants.BASIC_ATTACK_STR_SCALING))
end

-- ============================================================
-- NIVELES Y RANGOS
-- ============================================================

-- Devuelve el nombre del rango correspondiente a un nivel dado.
function Utils.getRankForLevel(level: number): string
	for _, rank in pairs(Constants.RANKS) do
		if level >= rank.min and level <= rank.max then
			return rank.name
		end
	end
	return "Desconocido"
end

-- Limita un nivel al rango válido [1, MAX_LEVEL].
function Utils.clampLevel(level: number): number
	return math.clamp(level, 1, Constants.MAX_LEVEL)
end

-- ============================================================
-- ALEATORIEDAD / DROPS
-- ============================================================

-- Devuelve true según una probabilidad (0-1). Considera la Fortuna del jugador.
-- La fortuna añade un pequeño bonus proporcional a la probabilidad de dropeo.
function Utils.rollChance(chance: number, fortuna: number?): boolean
	local bonus = 0
	if fortuna then
		bonus = (fortuna / 100) * chance -- hasta +100% de la chance base con fortuna alta
	end
	return math.random() <= math.clamp(chance + bonus, 0, 1)
end

-- Devuelve un número entero aleatorio dentro de un rango inclusivo.
function Utils.randomRange(min: number, max: number): number
	return math.random(min, max)
end

-- ============================================================
-- TABLAS
-- ============================================================

-- Copia superficial de una tabla (útil para no mutar datos de configuración).
function Utils.shallowCopy<T>(original: T & {}): T
	local copy = {}
	for key, value in pairs(original :: any) do
		copy[key] = value
	end
	return (copy :: any) :: T
end

-- Copia profunda recursiva de una tabla.
function Utils.deepCopy(original: {[any]: any}): {[any]: any}
	local copy = {}
	for key, value in pairs(original) do
		if type(value) == "table" then
			copy[key] = Utils.deepCopy(value)
		else
			copy[key] = value
		end
	end
	return copy
end

-- Cuenta el número de elementos de un diccionario (tabla no-array).
function Utils.dictLength(dict: {[any]: any}): number
	local count = 0
	for _ in pairs(dict) do
		count += 1
	end
	return count
end

-- ============================================================
-- FORMATEO / UI
-- ============================================================

-- Formatea números grandes de forma legible (ej. 1500 -> "1.5K").
function Utils.formatNumber(n: number): string
	if n >= 1e9 then
		return string.format("%.1fB", n / 1e9)
	elseif n >= 1e6 then
		return string.format("%.1fM", n / 1e6)
	elseif n >= 1e3 then
		return string.format("%.1fK", n / 1e3)
	end
	return tostring(n)
end

return Utils
