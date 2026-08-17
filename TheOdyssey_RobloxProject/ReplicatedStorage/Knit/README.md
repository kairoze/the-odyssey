# Carpeta Knit (Placeholder)

Esta carpeta es un **marcador de posición**. Aquí debe ir el framework\
**Knit** de Sleitnick, que NO se incluye en este repositorio porque es una\
dependencia externa que se instala aparte.

Knit organiza el código en **Services** (servidor) y **Controllers** (cliente),\
y gestiona la comunicación cliente-servidor automáticamente (RemoteEvents /\
RemoteFunctions vía `:GetClient()`, `Knit.CreateSignal()`, etc.).

## Cómo instalar Knit

### Opción A — Roblox Model (más fácil, recomendado para empezar)

1. Abre este enlace del Creator Store (Toolbox):\
  **Knit por Sleitnick** → [https://create.roblox.com/store/asset/5530714290/Knit](https://create.roblox.com/store/asset/5530714290/Knit)

2. En Roblox Studio: `Ver > Toolbox`, busca **"Knit Sleitnick"**.

3. Inserta el modelo. Aparecerá un `ModuleScript` llamado **Knit**.

4. Muévelo a **ReplicatedStorage**, reemplazando esta carpeta placeholder,\
  de modo que la ruta quede: `ReplicatedStorage > Knit`.

### Opción B — Wally (gestor de paquetes, recomendado para producción)

1. Instala [Wally](https://wally.run/).

2. En tu `wally.toml` añade:

  ```toml
  [dependencies]
  Knit = "sleitnick/knit@^1.7.0"
  ```

3. Ejecuta `wally install`.

4. Sincroniza con [Rojo](https://rojo.space/) hacia `ReplicatedStorage/Knit`.

## Estructura esperada después de instalar

```
ReplicatedStorage/
└── Knit/
    ├── init.lua            ← módulo principal de Knit
    └── Util/
        ├── Signal.lua      ← usado por los Services/Controllers
        ├── Promise.lua
        └── ...
```

> **Importante:** El código de este proyecto usa:
>
> * `Knit.CreateService`, `Knit.CreateController`
>
> * `Knit.CreateSignal()`
>
> * `Knit.AddServices`, `Knit.AddControllers`, `Knit.Start()`
>
> * `require(ReplicatedStorage.Knit.Util.Signal)`
>
> Todas estas API están disponibles en Knit **1.5+**. Usa una versión reciente.