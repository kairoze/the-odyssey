--!strict
--[[
	Main.client.lua
	--------------------------------------------------------------------------
	Punto de entrada del CLIENTE de "The Odyssey".
	Inicializa el framework Knit en el cliente y carga todos los Controllers.

	Ubicación en Roblox Studio:
		StarterPlayer > StarterPlayerScripts > Main (LocalScript)

	Los Controllers viven en ReplicatedStorage/Controllers para ser fácilmente
	compartidos/replicados al cliente.
--]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- 1) Requerir Knit
local Knit = require(ReplicatedStorage:WaitForChild("Knit"))

-- 2) Cargar todos los Controllers del cliente.
local Controllers = ReplicatedStorage:WaitForChild("Controllers")
Knit.AddControllers(Controllers)

-- 3) Iniciar Knit en el cliente.
Knit.Start()
	:andThen(function()
		print("[The Odyssey] Cliente iniciado correctamente 🛡️")
	end)
	:catch(function(err)
		warn("[The Odyssey] Error al iniciar el cliente:", err)
	end)
