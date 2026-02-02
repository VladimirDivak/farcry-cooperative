# Ключевые системы SCRIPTS

Фокус на самых важных runtime-системах и методах/переменных, которые определяют геймплей. Пути относятся к `_refs/SCRIPTS`.

## Bootstrap и глобальные настройки

- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\main.lua`
  - `Init()` грузит базовые скрипты, мультиплеерную систему, основы оружия/игрока, баланс и системные настройки.
  - `ApplySysSpecSettings()`, `ApplyPhysicsQuality(qual)`, `ApplyAutomaticSettings(qual)` настраивают физику и AI по `sys_spec`.
  - Отладка: `DebugDump()`, `DebugDumpPlayer(playerent)`.
  - Профили сервера: `SProfile_run`, `SProfile_load`, `SProfile_exists`.
  - Ввод: `Game:SetSensitivity(sens)`.

- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\common.lua`
  - Глобальные таблицы: `g_Vectors`, `g_reload_ui`, `CommonCallbacks`.
  - Таблицы: `new`, `merge`, `mergef`, `dump`, `gdump`, `count`, `append`.
  - Строки: `tokenize`, `untokenize`, `Localize`.
  - Векторы: `CopyVector`, `NormalizeVector`, `SumVectors`, `DifferenceVectors`, `ScaleVector`, `ConvertVectorToCameraAngles`.
  - Материалы/FX: `ExecuteMaterial`, `ExecuteMaterial2`, `ExecuteMaterial_Particles`.
  - События: `BroadcastEvent(sender, Event)`.
  - AI: `AIReload()`.

- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\StateMachine.lua`
  - `CreateStateMachine(basetable)` возвращает таблицу с `GotoState`, `Invoke`, `SetTimer`, `Update`.
  - Обработчики состояния: `OnBeginState`, `OnEndState`, `OnUpdate`, `OnTimer`.

## Multiplayer GameRules (основной цикл)

- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\Multiplayer\GameRulesLib.lua`
  - Основные правила MP: состояния, спавн/респавн, подсчет урона/очков, система голосований.
  - Ключевые поля: `GameRules.states_map`, `GameRules.TeamText`, `GameRules.RespawnPoints`, `GameRules.InitialPlayerStatistics`, `GameRules.ClientCommandTable`.
  - Спавн: `SpawnPlayer`, `OnAfterSpawnEntity`, `ChangeTeam`, `HandleJoinTeamRequest`, `OnClientRequestRespawn`, `RespawnPlayer`.
  - Цикл: `OnUpdate`, `NewGameState`, `OnMapChange`, `ResetMapEntities`.
  - Урон/очки: `UsualDamageCalculation`, `UsualScoreCalculation`, `SetPlayerScore`, `ResetPlayerScores`.
  - Голосования: `OnCallVote`, `OnVote`, `ReadyPlayer`.

- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\Multiplayer\GameRulesTeamLib.lua`
  - Командные расширения: фильтр friendly fire, командные очки, интермиссия.
  - Ключевые поля: `GameRules.bShowUnitHightlight`, `GameRules.bIsTeamBased`.
  - Ключевые методы: `UpdateTeamScores`, `IgnoreDamageBetween`, `INTERMISSION_BeginState`, `INTERMISSION_OnUpdate`.

- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\Multiplayer\GameRulesClassLib.lua`
  - Классовые расширения (loadouts и параметры классов).
  - Команды класса: `CPC` (смена класса), `RPC` (кол-во игроков по классам), `GPC` (класс/снаряжение игрока).
  - Патроны/паки: `OnClassAmmoPickup(playerentity, isDropPack)`.

- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\Multiplayer\CreateVariables.lua`
  - Создает server/client cvars для очков, респавна, friendly fire, лимитов боезапаса, тюнинга движения, голосований и антифлуда.

## Клиентская логика Multiplayer

- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\Multiplayer\ClientStuffLib.lua`
  - Клиентские события: спавн сущностей, синхронизация scoreboard, обработка HUD-команд.
  - Ключевые server-команды: `CPO` (цели), `RTR` (цикл респавна), `YCN` (синхронизация класса), `RPC`, `GPC`, `GTK`, `UTL`, `PKP` (kill message).
  - `OnTextMessage` форматирует чат и фильтрует локальный флуд.

- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\Multiplayer\ClientStuffTeamLib.lua`
  - Привязка ин-гейм меню для команд: `GetInGameMenuName()` -> `InGameTeam`.

- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\Multiplayer\ClientStuffClassLib.lua`
  - Привязка ин-гейм меню для классов: `GetInGameMenuName()` -> `InGameTeamClass`.

- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\Multiplayer\MultiplayerUtils.lua`
  - Утилиты: `ListPlayers`, `GetServerslotFromName`, `OnChatMessage` (антифлуд на сервере).

- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\Multiplayer\MultiplayerClassDefiniton.lua`
  - Определения классов (Grunt, Sniper, Support) и `DefaultMultiPlayer`.
  - Тюнинг по классам: `move_params`, `StaminaTable`, `DynProp`, `InitialAmmo`, `AmmoPickup`, `DropAmmoPickup`, `MaxAmmo`.

## Реализации режимов

- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\TDM\gamerules.lua`
  - TDM с state machine (PREWAR/COUNTDOWN/INPROGRESS/INTERMISSION).
  - Использует `GameRulesTeamLib` и `VotingState`.

- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\FFA\gamerules.lua`
  - FFA; игроки в команде `players`, логики teamkill нет.

- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\ASSAULT\gamerules.lua`
  - Assault: чекпоинты, смена атакующих/защитников, трансляция прогресса захвата.
  - Ключевые методы: `TouchedCheckpoint`, `RefreshCheckpoints`, `SwitchTeams`, `ResetMap`, `SetTeamObjectivesAllPlayers`.

## HUD и Scoreboard

- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\Multiplayer\Hud.lua`
  - HUD для некомандных режимов; таймер и цикл респавна.

- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\Multiplayer\TeamHud.lua`
  - Командный HUD; анимация целей и командный scoreboard.

- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\GUI\ScoreboardLib.lua`
  - Менеджер scoreboard: сортировка, рендеринг, окна команд, инфо сервера.

- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\Multiplayer\TDMscoreboard.lua`
  - Обертка рендера для TDM (`ScoreBoardManager:Render()` -> team layout).

## UI система (MenuScreens)

- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\MenuScreens\UISystem.lua`
  - Бутстрап UI, загрузка экранов, переключение игра/меню.
  - `UI:OnInit`, `UI:OnSwitch`, `UI:CanRenderGame`, `UI:CanSwitch`.

- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\MenuScreens\UISystemCfg.lua`
  - Глобальные константы UI (skin, цвета, музыка, layout).

- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\MenuScreens\UISystemUtils.lua`
  - Навигация (`GotoPage`, `AddUISideMenu`), чат-бокс, список демо-роликов.

- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\MenuScreens\MainScreen.lua`
  - Главное меню и главное меню в игре.

- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\MenuScreens\Multiplayer.lua`
  - Браузер серверов: LAN/NET вкладки, избранное, фильтры, join/create, логин UBI.

## AI система

- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\AI\aiconfig.lua`
  - Бутстрап AI: персонажи, поведения, goal pipes, логические менеджеры и пакеты.
  - Условная загрузка: `AIBehaviour`/`AICharacter` только в singleplayer.
  - Тюнинг: `AI:SetAssesmentMultiplier`, `AI:SetSpeciesThreatMultiplier`.

- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\AI\Characters\AICharacter.lua`
  - Реестр AI-персонажей и скриптов техники; `AICharacter:LoadAll()` грузит все.

- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\AI\Behaviors\AIBehaviour.lua`
  - Реестр поведений; `AIBehaviour:LoadAll()` грузит AVAILABLE и INTERNAL.

- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\AI\GoalPipes\PipeManager.lua`
  - Определение базовых goal pipes и инициализация специализированных менеджеров.

- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\AI\Anchor.lua`
  - Константы anchor ID для работ, idle, боя и взаимодействий с техникой.

## Материалы и звуковые пресеты

- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\materials\PhysicsSounds.lua`
  - `PhysicsSoundsTable` сопоставляет типы объектов и звуки Impact/Roll/Slide.

- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\materials\README.txt`
  - Конвенции материалов (piercing resistance и friction).

- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\Sounds\PresetDB.lua`
  - `SoundPresetDB` с ambient/random наборами звуков.

- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\Sounds\EAXPresetDB.lua`
  - `EAXPresetDB` с пресетами реверберации.

## Прочие помощники

- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\EntityGroupMgr.lua` группирует сущности и вызывает методы группы.
- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\methoddispatcher.lua` диспетчер fan-out через метатаблицу.
- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\saveutils.lua` сериализация в stream.
- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\DebugTagPointsMgr.lua` tag-points в `LEVELS/<map>/tags.txt`.
- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\Default\Inventory.lua` простой API инвентаря.
- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\BALANCING.lua` таблица допустимых смертей по чекпоинтам.
- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\defiant.lua` порядок миссий кампании.
