--!strict
--[[
	Main.server.lua
	--------------------------------------------------------------------------
	Punto de entrada del SERVIDOR de "The Odyssey".
	Inicializa el framework Knit y carga todos los Services del servidor.

	Ubicación en Roblox Studio: ServerScriptService > Main (Script del servidor)

	Orden de arranque de Knit:
		1) require de todos los Services (esto los registra en Knit)
		2) Knit.Start() -> ejecuta KnitInit() y luego KnitStart() de cada Service
--]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

-- 1) Requerir Knit desde ReplicatedStorage (instalado por el usuario, ver README)
local Knit = require(ReplicatedStorage:WaitForChild("Knit"))

-- 2) Cargar todos los Services del servidor.
--    AddServices requiere automáticamente todos los ModuleScripts de la carpeta.
local Services = ServerScriptService:WaitForChild("Services")
Knit.AddServices(Services)

-- 3) Iniciar Knit. Devuelve una Promise; capturamos errores de arranque.
Knit.Start()
	:andThen(function()
		print("[The Odyssey] Servidor iniciado correctamente ⚡")
	end)
	:catch(function(err)
		warn("[The Odyssey] Error al iniciar el servidor:", err)
	end)
