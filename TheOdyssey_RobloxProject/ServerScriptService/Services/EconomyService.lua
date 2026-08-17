--!strict
--[[
	EconomyService.lua  (Knit Service)
	--------------------------------------------------------------------------
	Gestiona la economía del juego basada en Dracmas (moneda base).
	Actúa como capa de negocio por encima de PlayerService:AddDracmas,
	añadiendo validaciones de compras, precios y transacciones.

	Toda modificación real del saldo pasa por PlayerService (fuente de verdad).
--]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Knit)

local EconomyService = Knit.CreateService({
	Name = "EconomyService",

	Client = {
		-- Notifica al cliente el resultado de una transacción.
		TransactionResult = Knit.CreateSignal(),
	},
})

-- Catálogo básico de la tienda (id -> precio en dracmas).
-- Escalable: se puede migrar a un módulo de Data en el futuro.
local SHOP_CATALOG: { [string]: { name: string, price: number } } = {
	pocion_vida = { name = "Poción de Vida", price = 100 },
	pocion_energia = { name = "Poción de Energía", price = 120 },
	respec_stats = { name = "Reinicio de Stats", price = 500 },
}

local PlayerService

-- ============================================================
-- SALDO
-- ============================================================

-- Devuelve el saldo actual de dracmas de un jugador.
function EconomyService:GetBalance(player: Player): number
	local data = PlayerService:GetPlayerData(player)
	return data and data.dracmas or 0
end

-- Otorga dracmas a un jugador (recompensas, misiones, ventas).
function EconomyService:GrantDracmas(player: Player, amount: number): boolean
	if amount <= 0 then
		return false
	end
	return PlayerService:AddDracmas(player, amount)
end

-- Cobra dracmas a un jugador (compras). Falla si no tiene fondos.
function EconomyService:ChargeDracmas(player: Player, amount: number): boolean
	if amount <= 0 then
		return false
	end
	if self:GetBalance(player) < amount then
		return false -- fondos insuficientes
	end
	return PlayerService:AddDracmas(player, -amount)
end

-- ============================================================
-- COMPRAS
-- ============================================================

-- Procesa la compra de un ítem del catálogo.
function EconomyService:PurchaseItem(player: Player, itemId: string): boolean
	local item = SHOP_CATALOG[itemId]
	if not item then
		self.Client.TransactionResult:Fire(player, false, "Ítem inexistente")
		return false
	end

	if not self:ChargeDracmas(player, item.price) then
		self.Client.TransactionResult:Fire(player, false, "Dracmas insuficientes")
		return false
	end

	-- TODO: entregar el ítem al inventario del jugador cuando exista el
	-- sistema de inventario (fase futura).
	self.Client.TransactionResult:Fire(player, true, ("Compraste: %s"):format(item.name))
	return true
end

-- Devuelve el catálogo de la tienda (para mostrar en UI).
function EconomyService:GetCatalog()
	return SHOP_CATALOG
end

-- ============================================================
-- API DE CLIENTE
-- ============================================================

function EconomyService.Client:GetBalance(player: Player): number
	return self.Server:GetBalance(player)
end

function EconomyService.Client:Purchase(player: Player, itemId: string): boolean
	return self.Server:PurchaseItem(player, itemId)
end

function EconomyService.Client:GetCatalog(player: Player)
	return self.Server:GetCatalog()
end

-- ============================================================
-- CICLO DE VIDA DE KNIT
-- ============================================================

function EconomyService:KnitStart()
	PlayerService = Knit.GetService("PlayerService")
end

function EconomyService:KnitInit()
end

return EconomyService
