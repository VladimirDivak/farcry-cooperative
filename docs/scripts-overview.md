# Обзор SCRIPTS

Область: описание базовых игровых скриптов из `_refs/SCRIPTS`, чтобы было проще понять ответственность и точки входа. Скрипты мода лежат в `SCRIPTS/` (в корне) и могут переопределять любые файлы с теми же относительными путями.

## Точки входа и базовые утилиты

- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\main.lua`
  - Главный Lua-бутстрап. Загружает базовые утилиты, мультиплеерную систему, оружие, AI-конфиг, таблицы баланса и применяет системные настройки.
  - Определяет `Init`, `Shutdown`, `ApplySysSpecSettings`, `ApplyPhysicsQuality`, `ApplyAutomaticSettings` и отладочные функции вроде `DebugDump`.
- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\common.lua`
  - Глобальный набор утилит (векторы, таблицы, эффекты материалов, рассылка событий, парсинг строк).
- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\StateMachine.lua`
  - База state machine, используемая GameRules.
- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\ClassRegistry.lua`
  - Реестр классов сущностей для биндинга ID классов C++ к Lua-скриптам.

## Ключевые директории (что где лежит)

- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\AI\`
  - Бутстрап AI (`aiconfig.lua`), реестры поведений/персонажей, goal-pipes, логика и пакеты.
- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\Multiplayer\`
  - Ядро мультиплеера: библиотеки GameRules, клиентские команды, cvars, map cycle, статистика, UI хуки, серверные команды.
- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\ASSAULT\`, `...\FFA\`, `...\TDM\`
  - Правила конкретных режимов, ClientStuff, HUD/scoreboard и общие таблицы.
- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\MenuScreens\`
  - Полная UI-система меню (главное меню, браузер серверов, опции, профили, ин-гейм меню, диалоги).
- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\GUI\`
  - Рендер HUD и scoreboard.
- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\materials\`
  - Материалы и физика/звук по поверхностям.
- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\Sounds\`
  - Базы пресетов звуков (ambient/random и EAX reverb).
- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\Default\`
  - Базовые системы вроде `Inventory.lua` и каркас игрока/оружия, которые загружает `main.lua`.
- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\Expressions\`
  - Наборы случайных реплик/реакций (бой, поиск, смерть и т.д.).

## Справочные списки

- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\callbacks.txt`
  - Ожидаемые Lua-callbacks для оружия, сущностей, игроков и GameRules.
- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\lua_funcs.txt`
  - Сводка основных callback-ов движка и их сигнатур.
- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\FontColors.txt`
  - Коды цветов HUD-шрифтов (`$0`-`$8`).

## Быстрая карта топ-утилит

- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\EntityGroupMgr.lua`
  - Группирует сущности и вызывает метод на всей группе.
- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\methoddispatcher.lua`
  - Диспетчер событий на пул объектов через метатаблицу.
- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\Map.lua`
  - Простой push/pop-словарь.
- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\saveutils.lua`
  - Сериализация таблиц в бинарный stream.
- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\DebugTagPointsMgr.lua`
  - Сохранение/загрузка tag-points для отладки (`LEVELS/<map>/tags.txt`).
- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\BALANCING.lua`
  - Таблица допустимого числа смертей на чекпоинтах.
- `D:\Games\Far Cry\Mods\AdvancedCooperative\_refs\SCRIPTS\defiant.lua`
  - Таблица порядка миссий кампании.
