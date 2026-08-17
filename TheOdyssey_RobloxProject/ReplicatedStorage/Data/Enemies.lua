--!strict
--[[
	Enemies.lua
	--------------------------------------------------------------------------
	Datos de los enemigos de la Zona 1: "Mar de Ítaca" (niveles 1-100).
	Incluye enemigos comunes por franja de nivel y 2 jefes especiales.

	Estructura de datos: ver Types.EnemyData.

	Diseñado para ser escalable: nuevas zonas se añaden como tablas separadas
	y se registran en Enemies.byZone.
--]]

local Types = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Types"))

local Enemies = {}

-- ============================================================
-- ZONA 1: MAR DE ÍTACA (niveles 1-100)
-- ============================================================
Enemies.zone1 = {

	-- ---------- ENEMIGOS COMUNES ----------
	pirata_mortal = {
		id = "pirata_mortal",
		name = "Pirata Mortal",
		level = 5,
		minLevel = 1,
		maxLevel = 10,
		hp = 250,
		damage = 20,
		defense = 5,
		xpReward = 80,
		dracmasReward = 15,
		isBoss = false,
		drops = {
			{ itemId = "espada_oxidada", chance = 0.10 },
			{ itemId = "moneda_pirata", chance = 0.30 },
		},
	},

	ciclope_menor = {
		id = "ciclope_menor",
		name = "Cíclope Menor",
		level = 22,
		minLevel = 15,
		maxLevel = 30,
		hp = 900,
		damage = 55,
		defense = 20,
		xpReward = 260,
		dracmasReward = 45,
		isBoss = false,
		drops = {
			{ itemId = "ojo_de_ciclope", chance = 0.08 },
			{ itemId = "maza_tosca", chance = 0.05 },
		},
	},

	sirena = {
		id = "sirena",
		name = "Sirena",
		level = 42,
		minLevel = 35,
		maxLevel = 50,
		hp = 1800,
		damage = 95,
		defense = 30,
		xpReward = 520,
		dracmasReward = 80,
		isBoss = false,
		drops = {
			{ itemId = "escama_de_sirena", chance = 0.12 },
			{ itemId = "perla_del_mar", chance = 0.06 },
		},
	},

	ciclope_mayor = {
		id = "ciclope_mayor",
		name = "Cíclope Mayor",
		level = 65,
		minLevel = 55,
		maxLevel = 75,
		hp = 3500,
		damage = 150,
		defense = 50,
		xpReward = 950,
		dracmasReward = 140,
		isBoss = false,
		drops = {
			{ itemId = "ojo_de_ciclope", chance = 0.15 },
			{ itemId = "garrote_gigante", chance = 0.07 },
		},
	},

	guardia_polifemo = {
		id = "guardia_polifemo",
		name = "Guardia de Polifemo",
		level = 88,
		minLevel = 80,
		maxLevel = 95,
		hp = 6000,
		damage = 220,
		defense = 70,
		xpReward = 1600,
		dracmasReward = 240,
		isBoss = false,
		drops = {
			{ itemId = "armadura_de_guardia", chance = 0.10 },
			{ itemId = "lanza_de_bronce", chance = 0.08 },
		},
	},

	-- ---------- JEFES ----------
	polifemo = {
		id = "polifemo",
		name = "Polifemo el Cíclope",
		level = 50,
		hp = 50000,
		damage = 300,
		defense = 100,
		xpReward = 8000,
		dracmasReward = 1500,
		isBoss = true,
		mechanic = "Embestida ciega: Polifemo carga en línea recta causando daño masivo; hay que esquivar lateralmente.",
		drops = {
			{ itemId = "ojo_dorado_polifemo", chance = 1.00 },   -- garantizado
			{ itemId = "bendicion_frag_rayo", chance = 0.05 },
			{ itemId = "corazon_de_ciclope", chance = 0.20 },
		},
	},

	medusa = {
		id = "medusa",
		name = "Medusa",
		level = 75,
		hp = 75000,
		damage = 400,
		defense = 130,
		xpReward = 15000,
		dracmasReward = 3000,
		isBoss = true,
		mechanic = "Mirada petrificante: cada 15s Medusa mira al jugador; si no rompes línea de visión quedas petrificado (stun 3s).",
		drops = {
			{ itemId = "cabeza_de_medusa", chance = 1.00 },      -- garantizado
			{ itemId = "bendicion_frag_sabiduria", chance = 0.05 },
			{ itemId = "escama_petrea", chance = 0.25 },
		},
	},
}

-- Registro de zonas para escalabilidad futura
Enemies.byZone = {
	zone1 = Enemies.zone1,
}

-- Devuelve la data de un enemigo por su id, buscando en todas las zonas.
function Enemies.get(enemyId: string): Types.EnemyData?
	for _, zone in pairs(Enemies.byZone) do
		if (zone :: any)[enemyId] then
			return (zone :: any)[enemyId]
		end
	end
	return nil
end

-- Devuelve todos los enemigos (no jefes) de una zona apropiados para un nivel.
function Enemies.getSpawnableForLevel(zoneName: string, level: number): { Types.EnemyData }
	local result = {}
	local zone = (Enemies.byZone :: any)[zoneName]
	if not zone then
		return result
	end
	for _, enemy in pairs(zone) do
		if not enemy.isBoss and enemy.minLevel and enemy.maxLevel then
			if level >= enemy.minLevel and level <= enemy.maxLevel then
				table.insert(result, enemy)
			end
		end
	end
	return result
end

return Enemies
