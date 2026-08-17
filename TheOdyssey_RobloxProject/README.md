# ⚡ The Odyssey — Proyecto Base (Roblox Studio)

**The Odyssey** es un RPG estilo *Blox Fruits* ambientado en la **mitología griega**.
Este repositorio contiene el **código base de la Fase 1 (Alpha)**: sistema de
niveles, 4 Bendiciones Divinas, combate, energía divina y economía de dracmas.

- **Engine:** Roblox Studio (Luau)
- **Framework:** [Knit](https://sleitnick.github.io/Knit/) (Services / Controllers)
- **Persistencia:** [DataStore2](https://kampfkarren.github.io/Roblox/)

---

## 📁 Estructura del proyecto

Esta carpeta imita el árbol del **Explorer** de Roblox Studio. Cada carpeta de
primer nivel corresponde a un servicio de Roblox:

```
TheOdyssey_RobloxProject/
├── ServerScriptService/          → Código exclusivo del SERVIDOR
│   ├── Main.server.lua           → Inicializa Knit + carga Services
│   └── Services/
│       ├── PlayerService.lua     → Datos del jugador (DataStore2)
│       ├── BlessingService.lua   → Lógica de Bendiciones Divinas
│       ├── CombatService.lua     → Combate y daño (autoridad del servidor)
│       ├── EnemyService.lua      → Spawn e IA de enemigos
│       └── EconomyService.lua    → Dracmas y tienda
├── ReplicatedStorage/            → Compartido cliente + servidor
│   ├── Knit/                     → (Placeholder) instalar Knit aquí
│   ├── Shared/
│   │   ├── Constants.lua         → Constantes de balance
│   │   ├── Types.lua             → Tipos Luau compartidos
│   │   └── Utils.lua             → Funciones utilitarias
│   ├── Data/
│   │   ├── Blessings.lua         → Las 4 Bendiciones y sus habilidades
│   │   ├── Enemies.lua           → Enemigos y jefes de la Zona 1
│   │   └── LevelData.lua         → Tabla de XP (niveles 1-100)
│   └── Controllers/              → Código del CLIENTE (Knit Controllers)
│       ├── BlessingController.lua
│       ├── CombatController.lua
│       └── UIController.lua
├── StarterPlayerScripts/
│   └── Main.client.lua           → Inicializa Knit + carga Controllers
└── StarterGui/
    └── ScreenGui/
        └── HUD.lua               → Construye el HUD por código
```

---

## 🛠️ Instalación en Roblox Studio

### Paso 1 — Instalar **Knit**

Knit **no** viene incluido (es dependencia externa). Elige una opción:

- **Opción fácil (Toolbox):**
  1. `Ver > Toolbox` en Studio.
  2. Busca **"Knit Sleitnick"** e insértalo.
  3. Mueve el `ModuleScript` **Knit** a **ReplicatedStorage** (reemplaza la
     carpeta placeholder `ReplicatedStorage/Knit`).

- **Opción avanzada (Wally + Rojo):** ver `ReplicatedStorage/Knit/README.md`.

> Requiere **Knit 1.5+** (usamos `Knit.CreateSignal`, `AddServices`, `AddControllers`).

### Paso 2 — Instalar **DataStore2**

1. `Ver > Toolbox`, busca **"DataStore2"** (por Kampfkarren) e insértalo.
2. Coloca el `ModuleScript` **DataStore2** en **ReplicatedStorage**
   (ruta esperada por el código: `ReplicatedStorage/DataStore2`).
3. Activa **Studio Access to API Services**:
   `Inicio > Configuración del juego (Game Settings) > Security >
   Enable Studio Access to API Services`.

### Paso 3 — Copiar cada carpeta al lugar correcto del Explorer

Copia el contenido de cada carpeta de este proyecto al servicio homónimo en
el Explorer de Studio. Guía de nombres y tipos de instancia:

| Archivo en el proyecto                         | En Roblox Studio                                   | Tipo de instancia |
|------------------------------------------------|----------------------------------------------------|-------------------|
| `ServerScriptService/Main.server.lua`          | `ServerScriptService > Main`                       | **Script**        |
| `ServerScriptService/Services/*.lua`           | `ServerScriptService > Services > *`               | **ModuleScript**  |
| `ReplicatedStorage/Shared/*.lua`               | `ReplicatedStorage > Shared > *`                   | **ModuleScript**  |
| `ReplicatedStorage/Data/*.lua`                 | `ReplicatedStorage > Data > *`                     | **ModuleScript**  |
| `ReplicatedStorage/Controllers/*.lua`          | `ReplicatedStorage > Controllers > *`              | **ModuleScript**  |
| `StarterPlayerScripts/Main.client.lua`         | `StarterPlayer > StarterPlayerScripts > Main`      | **LocalScript**   |
| `StarterGui/ScreenGui/HUD.lua`                 | `StarterGui > HUD`                                 | **LocalScript**   |

> **Sufijos `.server` / `.client`:** son convención de herramientas como
> **Rojo**. Si copias/pegas a mano, crea el tipo de instancia indicado en la
> tabla (Script vs. LocalScript vs. ModuleScript) y usa solo el nombre base
> (ej. `Main`, no `Main.server`).

#### (Recomendado) Sincronizar con Rojo

Este árbol de carpetas es compatible con [Rojo](https://rojo.space/):
1. Instala Rojo y la extensión de VS Code.
2. Crea un `default.project.json` mapeando cada carpeta a su servicio.
3. `rojo serve` y conecta desde el plugin de Studio.

### Paso 4 — Verificar que todo funciona

1. Pulsa **Play** en Studio.
2. En la **Output** deberías ver:
   - `[The Odyssey] Servidor iniciado correctamente ⚡`
   - `[The Odyssey] Cliente iniciado correctamente 🛡️`
3. En pantalla debe aparecer el **HUD** (HP, energía, nivel, dracmas, slots Q/E/R).
4. Prueba rápida en la línea de comandos del servidor (Command Bar):
   ```lua
   -- Equipar la Bendición del Rayo al primer jugador
   local Knit = require(game.ReplicatedStorage.Knit)
   local player = game.Players:GetPlayers()[1]
   Knit.GetService("BlessingService"):EquipBlessing(player, "rayo")
   Knit.GetService("PlayerService"):AddXP(player, 500) -- probar subida de nivel
   ```
5. La barra de energía debe regenerarse ~5/seg y el HUD reflejar los cambios.

---

## 🎮 Controles (Fase 1)

| Tecla | Acción                        |
|-------|-------------------------------|
| `Q`   | Habilidad 1 de la bendición   |
| `E`   | Habilidad 2 de la bendición   |
| `R`   | Habilidad 3 de la bendición   |
| `F`   | Ataque básico                 |
| `G`   | Bloqueo (mantener)            |
| `Shift` | Esquive / dash              |

---

## ⚔️ Contenido de la Fase 1

- **Niveles:** 1–100 (rango **Mortal**), 3 puntos de stats por nivel.
- **Stats:** Fuerza, Agilidad, Voluntad, Resistencia, Fortuna.
- **Razas:** Humano, Espartano, Ateniense, Minoico, Semidiós.
- **Bendiciones Divinas (Olímpicas):**
  - ⚡ **Rayo** (Zeus) · 🌊 **Mar** (Poseidón) · ⚔️ **Guerra** (Ares) · 🦉 **Sabiduría** (Atenea)
- **Enemigos Zona 1 (Mar de Ítaca):** Pirata Mortal, Cíclope Menor/Mayor, Sirena, Guardia de Polifemo.
- **Jefes:** 👹 **Polifemo** (Nv. 50) · 🐍 **Medusa** (Nv. 75).
- **Economía:** Dracmas + tienda básica.

---

## 🧭 Próximos pasos

1. **Construir el mapa de la Zona 1 (Mar de Ítaca):** islas, spawns, zona de jefes.
2. **Modelos 3D de enemigos** y enlazarlos con `EnemyService` (Humanoid + Model).
3. **Pathfinding e IA** completa en `EnemyService:_runAI`.
4. **Animaciones y VFX** de habilidades en `CombatController`.
5. **Sistema de inventario** para drops y consumibles de la tienda.
6. **Menú de selección de Bendición** enlazado a `BlessingController:Equip`.

---

## 🧱 Notas de arquitectura

- **El servidor es la autoridad:** todo el daño se calcula en `CombatService`.
  El cliente solo envía intención (inputs) y muestra feedback.
- **Escalabilidad:** añadir una bendición = una entrada en `Data/Blessings.lua`;
  añadir un enemigo = una entrada en `Data/Enemies.lua`. Sin refactors.
- **Datos centralizados:** `PlayerService` es la única fuente de verdad de los
  datos del jugador; los demás servicios pasan por él.
