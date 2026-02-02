# Far Cry - Cooperative Multiplayer Mod

> Full-featured cooperative mode for Far Cry 1 with 2-4 player support

---

## For Players

### About the Mod

**Far Cry Cooperative Multiplayer** is a modification that adds the ability to play through the Far Cry campaign cooperatively with friends. The mod includes unique gameplay mechanics not present in the original game.

### Key Features

- **2-4 Player Co-op** - complete the campaign together with friends
- **Revival System** - downed players can be revived by teammates
- **Three Difficulty Levels** - affect enemy damage and health
- **Adapted Levels** - original Far Cry maps reworked for cooperative play
- **Single Team** - all players work together against AI enemies

### System Requirements

- **Game**: Far Cry 1 (full version)
- **OS**: Windows XP/Vista/7/8/10/11
- **Network**: LAN or Internet for multiplayer

### Installation

1. Make sure you have the original Far Cry game installed
2. Copy the `mod-folder` directory to the `Mods/` directory of your Far Cry installation
3. Rename `mod-folder` to `farcry-cooperative`
4. Launch the game with the parameter: `FarCry.exe -MOD:farcry-cooperative`

### How to Play

1. **Create Game**: One player creates a server through the Multiplayer menu
2. **Select Mode**: Choose "COOP" mode from the list of available modes
3. **Connect**: Friends join through the server list or Direct IP
4. **Start**: The game starts automatically when at least 2 players connect

### Gameplay Mechanics

#### Lobby and Game Start
- Minimum 2 players required to start
- Automatic countdown before mission begins
- Spectator mode in lobby for waiting players

#### Revival System (in development)
- Downed player enters "knockdown" state
- Teammates can revive by pressing the interaction key
- 30-second timer for revival
- If all players are dead - level restarts

#### Difficulty Levels (in development)
- **Easy** - less damage, weaker enemies
- **Normal** - standard balance
- **Hard** - high damage, tough enemies

### Current Status (Alpha Version)

The mod is in active development. Currently implemented:

✅ Basic multiplayer infrastructure
✅ Lobby with auto-start
✅ Game state system (waiting/playing/map transition)
✅ Damage handling and score tracking
✅ Basic interface (HUD)

⏳ In Development:
- Knockdown and revival system
- Difficulty levels
- Adaptation of all campaign maps
- Mission and checkpoint system

---

## For Developers

### Project Structure

```
farcry-cooperative/
├── mod-folder/               # Mod folder (active development)
│   └── Scripts/
│       ├── main.lua          # Entry point
│       ├── Coop/             # Server and client COOP logic
│       ├── Multiplayer/      # Mode registration
│       └── GUI/              # Interface
│
└── docs/                     # Documentation
    ├── scripts-overview.md
    ├── scripts-key-systems.md
    └── gui-scripted-ui.md
```

### Technologies

- **Scripting Language**: Lua
- **Engine**: CryENGINE 1 (Far Cry MOD SDK 1.4)
- **Network Model**: Client-Server (UDP, RakNet)
- **Mod Format**: Script overrides and asset packs

### Mod Architecture

#### Loading System

```
main.lua (entry point)
  ├─> Loads base scripts
  ├─> Multiplayer/AvailableMods.lua (registers COOP)
  └─> When creating game:
      ├─> Coop/gamerules.lua (SERVER)
      └─> Coop/ClientStuff.lua (CLIENT)
```

#### Key Files

| File | Description |
|------|-------------|
| `Scripts/main.lua` | Mod initialization, loads all systems |
| `Scripts/Coop/shared.lua` | Shared constants (min/max players, timers) |
| `Scripts/Coop/gamerules.lua` | Server logic, state machine, GameRules |
| `Scripts/Coop/ClientStuff.lua` | Client logic, server commands |
| `Scripts/Multiplayer/AvailableMods.lua` | COOP mode registration |
| `Scripts/GUI/HudCommon.lua` | Base HUD rendering system |
| `Scripts/GUI/HudMultiplayer.lua` | Multiplayer interface |

#### State Machine

Server manages three game states:

```lua
PREWAR       -- Lobby, waiting for players
    ↓
INPROGRESS   -- Main game
    ↓
INTERMISSION -- Map transition
```

### Getting Started

#### 1. Development Resources

For development, you'll need the following materials (not included in this repository due to copyright):

- **CryENGINE MOD SDK 1.4** - Official modding SDK from Crytek
  - Download from Far Cry modding communities or archive sites
  - Contains documentation, tools, and examples
- **ContestIsle COOP Mod** - Reference implementation of cooperative gameplay
  - Study this mod to understand COOP mechanics
  - Available in Far Cry modding communities
- **Original Far Cry Scripts** - Located in your game installation
  - Path: `<FarCry_Install>/Scripts/`
  - Essential for understanding base game mechanics

#### 2. Environment Setup

```bash
# Launch game with mod in development mode
FarCry.exe -DEVMODE -MOD:farcry-cooperative

# Enable console: press ~ (tilde) in-game
# Useful commands:
# \lua_debugger 1     - Lua debugger
# \cl_display_hud 1   - show HUD
# \sv_timeout 999999  - disable server timeout
```

#### 3. Recommended Workflow

1. Study existing code before making changes
2. Test changes in DEVMODE
3. Use debug functions: `CoopLog()`, `CoopError()`, `CoopWarning()`
4. Read CLAUDE.md for architecture understanding

### Development Guidelines

#### ✅ What to Modify:
- Lua scripts in `Scripts/Coop/`
- Game rules in `Scripts/Multiplayer/GameRulesLib.lua`
- Player behavior in `Scripts/Default/Entities/PLAYER/`
- Map scripts in `Levels/<map>/`

#### ❌ What Not to Touch:
- Base multiplayer scripts (modify only through inheritance)
- Core game entities (unless necessary for COOP mechanics)
- Network synchronization timing (can break multiplayer)

### Client-Server Communication

#### Server to Client Commands:

| Command | Description |
|---------|-------------|
| `CCN` | Update player counter in lobby |
| `TCS` | Mission change |
| `SSP` | Checkpoint reached |
| `MMD` | Music mood change |

#### Command Example:

```lua
-- Server (gamerules.lua)
function GameRules:SendCommandToClient(client, command, data)
    if client and client.cnt then
        client.cnt:SendCommand(command .. " " .. data)
    end
end

-- Client (ClientStuff.lua)
function ClientStuff:OnCommand(Cmd, Params)
    if Cmd == "CCN" then
        -- Process command
        local playerCount = tonumber(Params)
        -- ...
    end
end
```

### Roadmap

#### Phase 1-3: ✅ Completed
- Basic infrastructure
- Lobby system
- Damage and score handling

#### Phase 4-5: ⏳ In Development
- Knockdown and revival system
- Player state UI indicators
- Teammate revival mechanics

#### Phase 6-7: 📋 Planned
- Difficulty level integration
- Enemy damage and health balancing

#### Phase 8+: 📋 Future
- Mission and checkpoint system
- Adaptation of all campaign maps
- Progress synchronization between clients

### Debugging

#### Logging

```lua
CoopLog("Information message")
CoopError("Error!")
CoopWarning("Warning")
CoopSuccess("Successfully completed")
```

#### Console Variables (cvars)

```lua
-- In ClientStuff.lua
cl_survival = 2  -- 1=Easy, 2=Normal, 3=Hard

-- In gamerules.lua
gr_TimeLimit = 60  -- Mission time limit
```

### Useful Resources

- [CLAUDE.md](./CLAUDE.md) - Detailed project guide (in Russian)
- [scripts-overview.md](./docs/scripts-overview.md) - Script system architecture
- [scripts-key-systems.md](./docs/scripts-key-systems.md) - Key runtime systems
- [gui-scripted-ui.md](./docs/gui-scripted-ui.md) - GUI creation

### Where to Find Reference Materials

Due to copyright restrictions, reference materials are not included in this repository. You can find them:

- **CryENGINE MOD SDK** - Search for "Far Cry MOD SDK 1.4" on modding forums
- **ContestIsle Mod** - Available on Far Cry modding communities and archives
- **Far Cry Source Code** - Available on GitHub and other code repositories (for study purposes only)

### Contributing

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/amazing-feature`
3. Commit your changes: `git commit -m 'Add amazing feature'`
4. Push to the branch: `git push origin feature/amazing-feature`
5. Open a Pull Request

**Important**: Always read existing code before making changes. Far Cry scripts have complex dependencies.

### Contact

For questions and suggestions, create Issues in the project repository.

---

## License

This mod is created for Far Cry 1 and uses CryENGINE MOD SDK 1.4.
All rights to the original game belong to Crytek and Ubisoft.

## Acknowledgments

- **Crytek** - for creating Far Cry and providing the MOD SDK
- **ContestIsle Team** - for the reference COOP mod that served as the foundation for study
- **Far Cry Modding Community** - for support and resources
