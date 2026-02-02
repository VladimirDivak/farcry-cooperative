# Обзор логики мультиплеера (скрипты)

Документ описывает, как устроена логика мультиплеера в Lua‑скриптах Far Cry, с фокусом на сервер/клиент, правила игры и UI.

## Общая архитектура
- Серверная логика живёт в `GameRules*` (папка `references/SCRIPTS/Multiplayer` и режимы `FFA`, `TDM`, `ASSAULT`).
- Клиентская логика — в `ClientStuff*` и HUD/Scoreboard (`references/SCRIPTS/GUI`, `references/SCRIPTS/Multiplayer/Hud.lua`, `TeamHud.lua`).
- Коммуникация сервер→клиент идёт через `server_slot:SendCommand()` и таблицы обработчиков `ClientStuff.ServerCommandTable`.
- Клиент→сервер команды принимаются через `GameRules.ClientCommandTable` (например, `CPC` для выбора класса).

## Базовые правила и состояние матча
- `Multiplayer/GameRulesLib.lua` — ядро: состояния матча (CGS_*), базовые обработчики (OnUpdate/OnKill/OnDamage), смена карты, респаун, скорборд, лимиты времени.
- `Multiplayer/GameRulesTeamLib.lua` — командные правила, friendly‑fire, командные очки.
- `Multiplayer/GameRulesClassLib.lua` — классовые правила: выбор класса, стартовое оружие, классовые боеприпасы.

## Режимы
- **FFA** (`references/SCRIPTS/FFA`): один «players» без команд; скорборд по убийствам/смертям.
- **TDM** (`references/SCRIPTS/TDM`): команды red/blue, очки команды = сумма очков игроков.
- **ASSAULT** (`references/SCRIPTS/ASSAULT`): захваты чекпоинтов, отдельные очки за захват/поддержку.

Каждый режим имеет:
- `gamerules.lua` — серверные правила режима.
- `ClientStuff.lua` — клиентскую логику скорборда и HUD.
- `shared.lua` — индексы колонок скорборда (ScoreboardTableColumns).

## Скорборд и статистика
- Сущность `Synched2DTable` хранит сетевую «таблицу» скорборда.
- Сервер пишет строки через `GameRules:SetScoreboardEntryXY()`.
- Клиент читает данные в `ClientStuff:UpdateScoreboard()` и рисует через `ScoreBoardManager`.
- `MPStatistics.lua` аккумулирует статистику (kill/death/teamkill и т. п.) и печатает её в консоль.

## Ротация карт
- `Multiplayer/MapCycle.lua` читает файл mapcycle, отслеживает «следующую карту» и запускает смену карты.
- Переключение карты идёт через `GameRules:ChangeMap()`.

## Голосования
- `Multiplayer/VotingState.lua` — единое состояние голосований.
- Сервер стартует голосование через `OnCallVote`, а ответы проходят через `OnVote`.

## Трекинг игроков и анти‑флуд
- `Multiplayer/SVplayerTrack.lua` хранит расширенные данные по игрокам: тимкиллы, таймеры респауна, средний пинг, «rambo‑move» и т. п.
- `Multiplayer/MultiplayerUtils.lua` содержит анти‑флуд для чата и утилиты списка игроков.

## Сетевые команды и администрирование
- `Multiplayer/SVcommands.lua` регистрирует консольные команды сервера: перенос игроков по командам, смена mapcycle, наказания, тимкиллы.
- `Multiplayer/CreateVariables.lua` создаёт и синхронизирует cvars для матчей (лимиты, respawn, friendly‑fire и т. д.).

## Сущности режима (Entities)
- `ASSAULTCheckPoint` — чекпоинты Assault (состояния, захват, спавн‑точки).
- `CTFFlag`, `CAHFlag` — флаги Capture The Flag и Capture And Hold.
- `CurrentMission` — текущая цель/миссия, вывод в HUD.
- `Phoenix` — сущность отложенного респауна.
- `HealingPoint` — зона лечения/пополнения боезапаса для команды.
- `UnitHighlight` — маркер подсветки союзников.

## UI и меню мультиплеера
- `MenuScreens/Multiplayer.lua` — корневой экран выбора LAN/NET, избранных, подключения.
- `MenuScreens/MultiPlayer/*` — экраны списка серверов, создания сервера, администрирования, голосований.
- `Multiplayer/Connecting.lua` — UI‑логика подключения, ожидания и ошибок.
- `Multiplayer/Ubisoft.lua` — логика Ubi.com/мастер‑сервера и CD‑key.

## Поток подключения (кратко)
1. Клиент выбирает сервер в UI (`NETServerList` / `LANServerList`).
2. `Connecting.lua` управляет прогрессом подключения и паролем.
3. После подключения сервер и клиент синхронизируют правила (`GameRules:GetServerRules`).
4. Клиент получает команды через `ClientStuff.ServerCommandTable` (например, обновление лимита времени/класса).

## Полезные ориентиры
- Основной «каркас» MP: `Multiplayer/GameRulesLib.lua` + `ClientStuffLib.lua`.
- Командная логика: `GameRulesTeamLib.lua`, `ClientStuffTeamLib.lua`, `TeamHud.lua`.
- Классы: `GameRulesClassLib.lua`, `ClientStuffClassLib.lua`, `MultiplayerClassDefiniton.lua`.
- Режим Assault: `ASSAULT/gamerules.lua` + сущности `ASSAULTCheckPoint` и `CurrentMission`.

Если нужно — могу дополнить диаграммой потока сообщений сервер↔клиент и описанием конкретных команд из `ServerCommandTable`.
