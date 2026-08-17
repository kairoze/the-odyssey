--!strict
--[[
	LevelData.lua
	--------------------------------------------------------------------------
	Tabla de XP requerida para cada nivel del 1 al 100.
	Se genera automáticamente al cargar el módulo usando la fórmula:

		XP_requerida(n) = XP_BASE_MULTIPLIER * (n ^ LEVEL_SCALING)

	donde XP_BASE_MULTIPLIER = 100 y LEVEL_SCALING = 1.5 (definidos en Constants).

	- xpForLevel[n]  = XP necesaria para pasar DEL nivel n AL nivel n+1.
	- totalXpForLevel[n] = XP acumulada total necesaria para ALCANZAR el nivel n.
--]]

local Constants = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Constants"))

local LevelData = {}

-- XP requerida para avanzar de un nivel al siguiente
LevelData.xpForLevel = {} :: { [number]: number }

-- XP total acumulada necesaria para alcanzar cada nivel
LevelData.totalXpForLevel = {} :: { [number]: number }

do
	local BASE = Constants.XP_BASE_MULTIPLIER
	local EXP = Constants.LEVEL_SCALING
	local accumulated = 0

	for level = 1, Constants.MAX_LEVEL do
		-- XP para pasar de este nivel al siguiente
		local required = math.floor(BASE * (level ^ EXP))
		LevelData.xpForLevel[level] = required

		-- XP total para alcanzar este nivel (acumulado hasta el nivel anterior)
		LevelData.totalXpForLevel[level] = accumulated
		accumulated += required
	end

	-- En el nivel máximo no se requiere más XP para avanzar
	LevelData.xpForLevel[Constants.MAX_LEVEL] = 0
end

-- Devuelve la XP necesaria para pasar del nivel dado al siguiente.
function LevelData.getXPForNextLevel(level: number): number
	if level >= Constants.MAX_LEVEL then
		return 0
	end
	return LevelData.xpForLevel[level] or 0
end

-- Devuelve la XP total acumulada necesaria para alcanzar el nivel dado.
function LevelData.getTotalXPForLevel(level: number): number
	return LevelData.totalXpForLevel[level] or 0
end

return LevelData
