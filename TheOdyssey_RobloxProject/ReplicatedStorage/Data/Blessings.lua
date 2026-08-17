--!strict
--[[
	Blessings.lua
	--------------------------------------------------------------------------
	Definición de las 4 Bendiciones Divinas de la Fase 1 (Alpha).
	Cada bendición pertenece a un dios olímpico y otorga 3 habilidades
	que el jugador lanza con las teclas Q (skill 1), E (skill 2) y R (skill 3).

	Estructura de datos: ver Types.BlessingData y Types.SkillData.

	Diseñado para ser escalable: para añadir una nueva bendición basta con
	agregar una entrada a la tabla Blessings.list.
--]]

local Types = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Types"))

local Blessings = {}

-- Tabla principal de bendiciones indexada por id
Blessings.list = {

	-- ========================================================
	-- 1) BENDICIÓN DEL RAYO — Zeus
	-- ========================================================
	rayo = {
		id = "rayo",
		name = "Bendición del Rayo",
		god = "Zeus",
		rarity = "Olímpica",
		element = "Rayo",
		description = "El poder del rey del Olimpo. Domina el trueno y el relámpago.",
		skills = {
			{
				id = "rayo_1",
				name = "Descarga Eléctrica",
				skillType = "damage",
				damage = 150,
				cooldown = 5,
				energyCost = 20,
				range = 30,
				description = "Lanza un rayo directo que electrocuta a un enemigo.",
			},
			{
				id = "rayo_2",
				name = "Escudo de Relámpagos",
				skillType = "shield",
				damage = 0,
				cooldown = 20,
				energyCost = 35,
				range = 0,
				shieldAmount = 200,
				duration = 8,
				description = "Genera un escudo de energía de 200 HP durante 8 segundos.",
			},
			{
				id = "rayo_3",
				name = "Tormenta de Zeus",
				skillType = "aoe",
				damage = 300,
				cooldown = 40,
				energyCost = 60,
				range = 15,
				radius = 15,
				description = "Invoca una tormenta que golpea a todos los enemigos en un radio de 15.",
			},
		},
	},

	-- ========================================================
	-- 2) BENDICIÓN DEL MAR — Poseidón
	-- ========================================================
	mar = {
		id = "mar",
		name = "Bendición del Mar",
		god = "Poseidón",
		rarity = "Olímpica",
		element = "Mar",
		description = "El dominio del dios de los mares. Controla las mareas y las corrientes.",
		skills = {
			{
				id = "mar_1",
				name = "Ola de Poder",
				skillType = "damage",
				damage = 130,
				cooldown = 4,
				energyCost = 15,
				range = 25,
				description = "Proyecta una ola que daña y empuja a los enemigos hacia atrás.",
			},
			{
				id = "mar_2",
				name = "Corriente Marina",
				skillType = "dash",
				damage = 0,
				cooldown = 8,
				energyCost = 20,
				range = 40,
				duration = 0.5,
				description = "Un dash de agua que impulsa al jugador rápidamente.",
			},
			{
				id = "mar_3",
				name = "Maremoto",
				skillType = "aoe",
				damage = 400,
				cooldown = 60,
				energyCost = 80,
				range = 20,
				radius = 20,
				description = "Desata un maremoto masivo que arrasa un área enorme.",
			},
		},
	},

	-- ========================================================
	-- 3) BENDICIÓN DE LA GUERRA — Ares
	-- ========================================================
	guerra = {
		id = "guerra",
		name = "Bendición de la Guerra",
		god = "Ares",
		rarity = "Olímpica",
		element = "Guerra",
		description = "La furia del dios de la guerra. Combate cuerpo a cuerpo devastador.",
		skills = {
			{
				id = "guerra_1",
				name = "Golpe del Guerrero",
				skillType = "damage",
				damage = 200,
				cooldown = 6,
				energyCost = 25,
				range = 8,
				duration = 1, -- duración del stun
				description = "Un golpe físico brutal que aturde al enemigo durante 1 segundo.",
			},
			{
				id = "guerra_2",
				name = "Furia de Combate",
				skillType = "buff",
				damage = 0,
				cooldown = 30,
				energyCost = 40,
				range = 0,
				duration = 10,
				description = "Entra en estado berserker: +50% de daño durante 10 segundos.",
			},
			{
				id = "guerra_3",
				name = "Lluvia de Lanzas",
				skillType = "aoe",
				damage = 350,
				cooldown = 50,
				energyCost = 70,
				range = 18,
				radius = 18,
				description = "Invoca múltiples lanzas que caen sobre el área objetivo.",
			},
		},
	},

	-- ========================================================
	-- 4) BENDICIÓN DE LA SABIDURÍA — Atenea
	-- ========================================================
	sabiduria = {
		id = "sabiduria",
		name = "Bendición de la Sabiduría",
		god = "Atenea",
		rarity = "Olímpica",
		element = "Sabiduría",
		description = "La estrategia de la diosa de la sabiduría. Defensa y control.",
		skills = {
			{
				id = "sabiduria_1",
				name = "Égida",
				skillType = "shield",
				damage = 0,
				cooldown = 15,
				energyCost = 30,
				range = 0,
				shieldAmount = 250,
				duration = 8,
				description = "Escudo reflector de 250 HP que refleja el 30% del daño recibido.",
			},
			{
				id = "sabiduria_2",
				name = "Lanza de Palas",
				skillType = "damage",
				damage = 180,
				cooldown = 8,
				energyCost = 25,
				range = 35,
				description = "Un proyectil de energía pura que atraviesa a los enemigos.",
			},
			{
				id = "sabiduria_3",
				name = "Sabiduría Divina",
				skillType = "utility",
				damage = 0,
				cooldown = 120,
				energyCost = 50,
				range = 0,
				description = "Reinicia instantáneamente el cooldown de todas tus habilidades.",
			},
		},
	},
}

-- Devuelve la data de una bendición por su id (o nil si no existe).
function Blessings.get(blessingId: string): Types.BlessingData?
	return (Blessings.list :: any)[blessingId]
end

-- Devuelve una lista con los ids de todas las bendiciones disponibles.
function Blessings.getAllIds(): { string }
	local ids = {}
	for id in pairs(Blessings.list) do
		table.insert(ids, id)
	end
	return ids
end

return Blessings
