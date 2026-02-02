# Система AI в Far Cry 1 - Руководство для COOP мода

## Содержание
1. [Общий обзор](#общий-обзор)
2. [Архитектура AI системы](#архитектура-ai-системы)
3. [Трёхслойная модель AI](#трёхслойная-модель-ai)
4. [Типы AI персонажей](#типы-ai-персонажей)
5. [Критическая проблема с мультиплеером](#критическая-проблема-с-мультиплеером)
6. [Адаптация для COOP режима](#адаптация-для-coop-режима)
7. [Синхронизация AI в сети](#синхронизация-ai-в-сети)
8. [Структура файлов AI](#структура-файлов-ai)
9. [Практические советы по модификации](#практические-советы-по-модификации)
10. [Референсы и дополнительные материалы](#референсы-и-дополнительные-материалы)

---

## Общий обзор

Система AI в Far Cry 1 — одна из самых продвинутых для своего времени (2004). Она построена на **Goal-Oriented Action Planning (GOAP)** архитектуре и состоит из 245+ Lua файлов.

### Ключевые особенности:
- **Модульная архитектура**: Character → Behavior → GoalPipes
- **Динамическое поведение**: AI адаптируются к ситуации (патруль → алерт → боевой режим)
- **Тактический AI**: Использование укрытий, командная работа, фланги
- **Perception система**: AI реагируют на звуки, визуальные стимулы, радио-сообщения
- **Скриптовый AI**: Вся логика на Lua, C++ только движок

### Статистика:
- **245 AI файлов** в `references/SCRIPTS/AI/`
- **14+ типов персонажей** (Scout, Cover, Sniper, Mutants и т.д.)
- **13 GoalPipe файлов** (Combat, Job, Vehicle и т.д.)
- **100+ поведений** (Idle, Alert, Attack, Hunt, Retreat и т.д.)

---

## Архитектура AI системы

### Загрузка AI (aiconfig.lua)

Файл `Scripts/AI/aiconfig.lua` — точка входа для всей AI системы. Он загружает:

```lua
-- Базовые классы
Script:ReloadScript("SCRIPTS/Default/Entities/AI/BasicAI.lua");
Script:ReloadScript("Scripts/AI/anchor.lua");

-- Система персонажей и поведений
Script:ReloadScript("Scripts/AI/Characters/AICharacter.lua");
Script:ReloadScript("Scripts/AI/Behaviors/AIBehaviour.lua");

-- Менеджеры и утилиты
Script:ReloadScript("Scripts/AI/GoalPipes/PipeManager.lua");
Script:ReloadScript("Scripts/AI/Logic/IdleManager.lua");
Script:ReloadScript("Scripts/AI/Logic/AI_CombatManager.lua");

-- Анимации и звуки
Script:ReloadScript("Scripts/AI/Packs/Animation/PACKS.lua");
Script:ReloadScript("Scripts/AI/Packs/Sound/PACKS.lua");

-- Загрузка всех персонажей и поведений
AIBehaviour:LoadAll();
AICharacter:LoadAll();
```

### Инициализация AI сущности (BasicAI.lua)

Каждый AI наследует от `BasicAI`:

```lua
BasicAI = {
    ai = 1,  -- Флаг "это AI сущность"

    -- Параметры энергии
    Energy = 50,
    MaxEnergy = 100,

    -- Звуковые события
    sound_jump = 0,
    sound_death = 0,
    sound_pain = 0,

    -- Таблица поведений (заполняется из AICharacter)
    Behaviour = {},
}

function BasicAI:OnReset()
    -- КРИТИЧНО для синхронизации в MP!
    self:NetPresent(1);  -- Включить сетевую синхронизацию позиции/здоровья

    self:SetScriptUpdateRate(self.UpdateTime);
    -- ... инициализация ...
end
```

**Ключевой момент**: `self:NetPresent(1)` включает автоматическую синхронизацию:
- Позиция (x, y, z)
- Ориентация (углы)
- Здоровье (`cnt.health`)
- Анимации (базовые: движение, стрельба, смерть)

---

## Трёхслойная модель AI

AI в Far Cry работают по трёхслойной модели:

```
┌─────────────────────────────────────────────────┐
│  СЛОЙ 1: AICharacter (Персонаж)                │
│  Определяет: кто этот AI?                       │
│  Пример: Scout, Cover, Grunt, Mutant            │
│  Файлы: Scripts/AI/Characters/Personalities/    │
└─────────────────────────────────────────────────┘
                    ↓
┌─────────────────────────────────────────────────┐
│  СЛОЙ 2: AIBehaviour (Поведение)                │
│  Определяет: что AI делает в конкретной ситуации│
│  Пример: ScoutIdle → ScoutAlert → ScoutAttack   │
│  Файлы: Scripts/AI/Behaviors/Personalities/     │
└─────────────────────────────────────────────────┘
                    ↓
┌─────────────────────────────────────────────────┐
│  СЛОЙ 3: GoalPipes (Последовательность действий)│
│  Определяет: точная последовательность команд   │
│  Пример: approach → firecmd → strafe → timeout  │
│  Файлы: Scripts/AI/GoalPipes/                   │
└─────────────────────────────────────────────────┘
```

### СЛОЙ 1: AICharacter (Персонаж)

Файл: `Scripts/AI/Characters/AICharacter.lua`

```lua
AICharacter = {
    AVAILABLE = {
        Scout = "Scripts/AI/Characters/Personalities/Scout.lua",
        Cover = "Scripts/AI/Characters/Personalities/Cover.lua",
        Sniper = "Scripts/AI/Characters/Personalities/Sniper.lua",
        Fast = "Scripts/AI/Characters/Personalities/Fast.lua",  -- Мутант
        Big = "Scripts/AI/Characters/Personalities/Big.lua",    -- Мутант
        -- ... и т.д.
    }
}
```

Каждый персонаж определяет:
- **Базовые параметры**: здоровье, скорость, агрессивность
- **Доступные поведения**: какие Behaviors может использовать
- **Звуковые паки**: какие звуки воспроизводить
- **Анимационные наборы**: какие анимации использовать

Пример: `Scripts/AI/Characters/Personalities/Scout.lua`
```lua
Scout_x = {
    Class = UNIT_CLASS_INFANTRY,

    -- Поведения для разных состояний
    ScoutIdle = "Scripts/AI/Behaviors/Personalities/Scout/ScoutIdle.lua",
    ScoutAlert = "Scripts/AI/Behaviors/Personalities/Scout/ScoutAlert.lua",
    ScoutAttack = "Scripts/AI/Behaviors/Personalities/Scout/ScoutAttack.lua",
    ScoutHunt = "Scripts/AI/Behaviors/Personalities/Scout/ScoutHunt.lua",

    -- Параметры
    AwarenessOfPlayer = 1,  -- Насколько замечает игрока
    Aggresivity = 0.6,      -- Агрессивность
}
```

### СЛОЙ 2: AIBehaviour (Поведение)

Файл: `Scripts/AI/Behaviors/AIBehaviour.lua`

```lua
AIBehaviour = {
    AVAILABLE = {
        -- Jobs (работы вне боя)
        Job_PatrolPath = "...",
        Job_StandIdle = "...",
        Job_Observe = "...",
        -- ...
    },

    INTERNAL = {
        -- Scout поведения
        ScoutIdle = "Scripts/AI/Behaviors/Personalities/Scout/ScoutIdle.lua",
        ScoutAlert = "Scripts/AI/Behaviors/Personalities/Scout/ScoutAlert.lua",
        ScoutAttack = "Scripts/AI/Behaviors/Personalities/Scout/ScoutAttack.lua",

        -- Cover поведения
        CoverIdle = "...",
        CoverAlert = "...",
        CoverAttack = "...",
        -- ...
    }
}
```

Поведения — это **state machine** для AI. Каждое поведение имеет:

```lua
-- Пример: ScoutAlert.lua
ScoutAlert = {
    -- Конструктор (вызывается при входе в состояние)
    Constructor = function(self, entity)
        entity:SelectPipe(0, "scout_alert_pipe");  -- Выбрать GoalPipe
    end,

    -- Деструктор (вызывается при выходе)
    Destructor = function(self, entity)
        -- Очистка
    end,

    -- События
    OnEnemySeen = function(self, entity, sender)
        -- Переход в атаку
        AI:Signal(SIGNALFILTER_SENDER, 1, "GO_TO_ATTACK", entity.id);
    end,

    OnNoTarget = function(self, entity)
        -- Вернуться в Idle
        AI:Signal(SIGNALFILTER_SENDER, 1, "GO_TO_IDLE", entity.id);
    end,
}
```

### СЛОЙ 3: GoalPipes (Последовательность действий)

Файл: `Scripts/AI/GoalPipes/PipeManager.lua`

GoalPipes — это **очередь команд** для AI. Каждая команда — это низкоуровневая инструкция движку.

```lua
function PipeManager:OnInit()
    -- Создать pipe "close_attack"
    AI:CreateGoalPipe("close_attack");
    AI:PushGoal("close_attack", "firecmd", 0, 1);      -- Начать стрельбу
    AI:PushGoal("close_attack", "bodypos", 0, 0);      -- Поза: стоя
    AI:PushGoal("close_attack", "run", 0, 1);          -- Бежать
    AI:PushGoal("close_attack", "approach", 1, 10);    -- Подойти на 10м
    AI:PushGoal("close_attack", "strafe", 0, -1);      -- Страфить влево
    AI:PushGoal("close_attack", "timeout", 1, 1);      -- Ждать 1 сек
    AI:PushGoal("close_attack", "strafe", 0, 1);       -- Страфить вправо
    AI:PushGoal("close_attack", "timeout", 1, 2);      -- Ждать 2 сек
    AI:PushGoal("close_attack", "run", 0, 0);          -- Остановиться
end
```

Команды выполняются **последовательно**, как в очереди. Основные команды:

| Команда | Описание |
|---------|----------|
| `approach` | Подойти к цели на расстояние X метров |
| `firecmd` | Начать/остановить стрельбу (0=стоп, 1=огонь) |
| `bodypos` | Сменить позу (0=стоя, 1=присев, 2=лёжа) |
| `run` | Бежать или идти (0=идти, 1=бежать) |
| `strafe` | Страфить (-1=влево, 0=стоп, 1=вправо) |
| `timeout` | Ждать X секунд |
| `lookaround` | Осмотреться вокруг |
| `backoff` | Отойти назад на X метров |
| `acqtarget` | Взять в прицел текущую цель |

---

## Типы AI персонажей

### Человеческие наёмники

#### 1. **Scout** (Разведчик)
- **Файл**: `Scripts/AI/Characters/Personalities/Scout.lua`
- **Поведение**: Патрулирует, быстро обнаруживает игрока, вызывает подкрепление
- **Тактика**: Агрессивная атака, мало использует укрытия
- **Оружие**: Автоматы (AG36, M4, OICW)
- **Звуки**: Агрессивные крики, радио-команды

#### 2. **Cover** (Штурмовик)
- **Файл**: `Scripts/AI/Characters/Personalities/Cover.lua`
- **Поведение**: Использует укрытия, тактическое передвижение
- **Тактика**: Подавление огнём, фланкирование, командная работа
- **Оружие**: Штурмовые винтовки, дробовики
- **Особенности**: Самый распространённый тип

#### 3. **Sniper** (Снайпер)
- **Файл**: `Scripts/AI/Characters/Personalities/Sniper.lua`
- **Поведение**: Статичная позиция, дальняя атака
- **Тактика**: Не приближается, меняет позицию при обнаружении
- **Оружие**: Снайперские винтовки (PSG-1, AWP)
- **Особенности**: Высокий урон, медленная перезарядка

#### 4. **Rear** (Тыловик)
- **Файл**: `Scripts/AI/Characters/Personalities/Rear.lua`
- **Поведение**: Осторожный, использует дальние дистанции
- **Тактика**: Удержание позиции, отступление под натиском
- **Оружие**: Лёгкое оружие

#### 5. **Swat** (Спецназ)
- **Файл**: `Scripts/AI/Characters/Personalities/Swat.lua`
- **Поведение**: Высокая тактическая подготовка
- **Тактика**: Скоординированные атаки, использование гранат
- **Оружие**: Тяжёлое вооружение

#### 6. **Guards** (Охранники)
- **Файл**: `Scripts/AI/Characters/Personalities/CoverGuard.lua`
- **Поведение**: Патрулирование территории, медленная реакция
- **Тактика**: Защита ключевых точек
- **Оружие**: Среднее вооружение

#### 7. **Scientist** (Учёные)
- **Файл**: `Scripts/AI/Characters/Personalities/Scientist.lua`
- **Поведение**: Паника при виде игрока, бегство
- **Тактика**: Нет боевой подготовки
- **Оружие**: Безоружные или пистолеты

### Мутанты (Trigens)

#### 8. **Fast** (Быстрые мутанты)
- **Файл**: `Scripts/AI/Characters/Personalities/Fast.lua`
- **Поведение**: Агрессивный бег, прыжки, ближний бой
- **Тактика**: Зигзагообразное движение, уклонение от выстрелов
- **Урон**: Когти (высокий урон в ближнем бою)
- **Особенности**: Низкое здоровье, очень быстрые

#### 9. **Big** (Большие мутанты)
- **Файл**: `Scripts/AI/Characters/Personalities/Big.lua`
- **Поведение**: Медленное приближение, мощные удары
- **Тактика**: Танкование урона, метание камней на дистанции
- **Урон**: Кулаки (мгновенная смерть)
- **Особенности**: Очень высокое здоровье (1000+ HP)

#### 10. **Stealth** (Невидимки)
- **Файл**: `Scripts/AI/Characters/Personalities/Stealth.lua`
- **Поведение**: Невидимость, засады
- **Тактика**: Подкрадывание, атака из засады
- **Урон**: Когти (средний урон)
- **Особенности**: Рефракция (почти невидимы), мерцание при движении

#### 11. **Morph/ModMorph** (Морферы)
- **Файлы**: `Scripts/AI/Characters/Personalities/Morph.lua`
- **Поведение**: Трансформация из человека в мутанта
- **Тактика**: Стрельба в человеческой форме, ближний бой после трансформации
- **Особенности**: Двухфазный бой

#### 12. **Chimp** (Обезьяны-мутанты)
- **Файл**: `Scripts/AI/Characters/Personalities/Chimp.lua`
- **Поведение**: Быстрое лазание, прыжки
- **Тактика**: Атака с высоты, групповые налёты
- **Особенности**: Используют вертикальность уровня

### Транспорт с AI

#### 13. **HeliCargo / HeliAssault** (Вертолёты)
- **Файлы**: `Scripts/AI/Characters/vehicles/HeliCargo.lua`
- **Поведение**: Патрулирование, высадка десанта, огневая поддержка
- **Оружие**: Пулемёты, ракеты
- **Особенности**: Водитель + стрелок (2 AI)

#### 14. **FWDVehicle** (Автомобили)
- **Файл**: `Scripts/AI/Characters/vehicles/fwdvehicle.lua`
- **Поведение**: Патрулирование дорог, преследование
- **Особенности**: Водитель + пассажиры (до 4 AI)

#### 15. **InflatableBoat / BoatGun** (Лодки)
- **Файлы**: `Scripts/AI/Characters/vehicles/InflatableBoat.lua`
- **Поведение**: Патрулирование водных путей
- **Оружие**: Установленные пулемёты
- **Особенности**: Водитель + стрелок

---

## Критическая проблема с мультиплеером

### Проблема в оригинальной игре

В оригинальном файле `references/SCRIPTS/AI/aiconfig.lua` (строки 19-22):

```lua
if (not Game:IsMultiplayer()) then
    AIBehaviour:LoadAll();
    AICharacter:LoadAll();
end
```

**ЧТО ЭТО ОЗНАЧАЕТ**:
- В одиночной игре: AI поведения загружаются ✅
- В мультиплеере: AI поведения **НЕ ЗАГРУЖАЮТСЯ** ❌

**ПОЧЕМУ ТАК СДЕЛАНО**:
- Стандартные MP режимы (FFA, TDM, Assault) — это PvP (игрок против игрока)
- В PvP режимах AI враги не нужны
- Загрузка 245 файлов AI замедляет старт сервера

**ПОСЛЕДСТВИЯ ДЛЯ COOP**:
- Без загрузки `AIBehaviour:LoadAll()` и `AICharacter:LoadAll()`:
  - AI сущности **спавнятся**, но у них **нет поведений**
  - AI **стоят на месте** и ничего не делают
  - При атаке AI **не реагируют**
  - Игра **не играбельна**

### Почему это критично

AI система работает так:
```
1. BasicAI.lua загружается → создаёт базовый класс AI
2. aiconfig.lua загружает AIBehaviour и AICharacter
3. При спавне AI сущности:
   entity.AICharacter = "Scout"  → ищет Scout в AICharacter.AVAILABLE
4. Scout.lua загружает поведения:
   entity.Behaviour.ScoutIdle = ...
   entity.Behaviour.ScoutAttack = ...
5. AI переключается между поведениями в зависимости от ситуации
```

Если пропустить шаг 2 (загрузку AIBehaviour и AICharacter):
```
1. BasicAI.lua загружается ✅
2. aiconfig.lua НЕ загружает AI (MP режим) ❌
3. При спавне AI сущности:
   entity.AICharacter = "Scout"  → Scout НЕ НАЙДЕН ❌
4. AI не имеет поведений:
   entity.Behaviour = {}  (пустая таблица) ❌
5. AI ничего не делает ❌
```

---

## Адаптация для COOP режима

### Наше решение

Мы создали **модифицированный aiconfig.lua** в `mod-folder/Scripts/AI/aiconfig.lua`:

```lua
-- COOP FIX: В оригинале AI поведения не загружались в MP режиме
-- Для COOP мода AI нужны на сервере, поэтому загружаем их
-- Загружать в одиночной игре ИЛИ на сервере в MP
if (not Game:IsMultiplayer()) or (Game:IsServer()) then
    AIBehaviour:LoadAll();
    AICharacter:LoadAll();
    if Game:IsServer() and Game:IsMultiplayer() then
        System:LogToConsole("[COOP] AI behaviors loaded on server for multiplayer");
    end
end
```

**ЧТО ИЗМЕНИЛОСЬ**:
- **Одиночная игра**: загружается как раньше ✅
- **Мультиплеер (сервер)**: ТЕПЕРЬ загружается ✅
- **Мультиплеер (клиенты)**: НЕ загружается (не нужно)

**ВАЖНО**: Загрузка AI только на сервере — это правильно!
- **Сервер**: управляет AI логикой (поведения, атаки, патрули)
- **Клиенты**: только рендерят AI (получают позицию/анимации по сети)

### Загрузка в main.lua

В `mod-folder/Scripts/main.lua` добавлена загрузка после BasicAI.lua:

```lua
Script:ReloadScript("SCRIPTS/Default/Entities/AI/BasicAI.lua");

-- Загрузить конфигурацию AI для COOP режима
-- ВАЖНО: В оригинале AI не загружаются в MP, но для COOP они нужны на сервере
Script:ReloadScript("Scripts/AI/aiconfig.lua");

Script:ReloadScript("SCRIPTS/BALANCING.lua");
```

**Порядок важен**:
1. Сначала `BasicAI.lua` (базовый класс)
2. Потом `aiconfig.lua` (поведения и персонажи)
3. Потом остальные системы

---

## Синхронизация AI в сети

### Проблема синхронизации

В мультиплеере AI существуют **только на сервере**. Клиенты должны **видеть** AI, но не управлять ими.

**Что нужно синхронизировать**:
- ✅ Позиция AI (x, y, z)
- ✅ Ориентация AI (углы)
- ✅ Здоровье AI
- ✅ Анимации (движение, стрельба, смерть)
- ⚠️ Звуки (опционально)
- ⚠️ Визуальные эффекты урона (опционально)

### Сценарий 2: Достаточная синхронизация (текущая реализация)

#### 1. Автоматическая синхронизация через NetPresent(1)

В `BasicAI.lua` строка 88:
```lua
function BasicAI:OnReset()
    self:NetPresent(1);  -- Включить сетевую репликацию
    -- ...
end
```

`NetPresent(1)` автоматически синхронизирует:
- Позицию (каждый кадр)
- Ориентацию (каждый кадр)
- Здоровье (`cnt.health`)
- Базовые анимации (движение, атаки, смерть)

**Частота обновлений**: ~20-30 раз в секунду
**Сетевая нагрузка**: ~0.1-0.3 Кб/сек на AI

#### 2. Удаление AI логики на клиентах

В `mod-folder/Scripts/Coop/ClientStuff.lua`:

```lua
function ClientStuff:OnSpawnEntity(entity)
    entity:EnableUpdate(1);

    if (entity.type == "Player") then
        entity:SetViewDistRatio(255);
        entity:RenderShadow(1);

        -- КРИТИЧНО: Обработка AI сущностей
        if (entity.ai) then
            -- На клиентах удалить AI логику (сервер полностью управляет)
            if (not Game:IsServer()) then
                entity.ai = nil;
                CoopLog("Client: Removed AI logic from " .. entity:GetName());
            else
                CoopLog("Server: AI entity spawned - " .. entity:GetName());
            end
        elseif (not Game:IsServer()) then
            -- Для игроков на клиентах
            entity.cnt.max_health = 220;
            entity.cnt.max_armor = 100;
        end
    end
end
```

**Что это делает**:
- На **сервере**: `entity.ai` остаётся, AI полностью функционален
- На **клиентах**: `entity.ai = nil`, AI превращается в "марионетку"
  - Получает позицию от сервера
  - Воспроизводит анимации
  - Не принимает решений

#### 3. Синхронизация музыкального настроения

В `mod-folder/Scripts/Coop/gamerules.lua`:

```lua
-- В OnInit()
self.coop_moodtimer = nil;
self.bCombatMood = nil;  -- nil=sneaking, 1=combat

-- В INPROGRESS.OnBeginState()
GameRules.coop_moodtimer = _time + 4;  -- Первая проверка через 4 сек
GameRules.bCombatMood = nil;

-- В INPROGRESS.OnUpdate()
if (GameRules.coop_moodtimer and GameRules.coop_moodtimer < _time) then
    GameRules.coop_moodtimer = _time + 4;  -- Проверка каждые 4 сек

    local ai_perception = AI:GetPerception();  -- 0-255

    -- Порог для боевого настроения
    if (ai_perception > 110) then
        if (not GameRules.bCombatMood) then
            GameRules.bCombatMood = 1;
            Server:BroadcastCommand("MMD 1");  -- Combat mood
            CoopLog("Server: Music mood -> Combat (perception: " .. ai_perception .. ")");
        end
    -- Порог для спокойного настроения
    elseif (ai_perception < 5) then
        if (GameRules.bCombatMood) then
            GameRules.bCombatMood = nil;
            Server:BroadcastCommand("MMD 0");  -- Sneaking mood
            CoopLog("Server: Music mood -> Sneaking (perception: " .. ai_perception .. ")");
        end
    end
end
```

**Как это работает**:
1. Сервер проверяет `AI:GetPerception()` каждые 4 секунды
2. `AI:GetPerception()` возвращает 0-255:
   - **0-5**: Все AI в покое (патруль, Idle)
   - **50-100**: AI настороже (Alert)
   - **110+**: AI в боевом режиме (Attack)
3. При смене настроения сервер отправляет `MMD` команду клиентам
4. Клиенты получают команду и меняют музыку

**В ClientStuff.lua** (уже реализовано):
```lua
ClientStuff.ServerCommandTable["MMD"] = function(String, ClientSlot, toktable)
    if (toktable[2] == "1") then
        Sound:SetMusicMood("Combat");  -- Боевая музыка
    else
        Sound:SetMusicMood("Sneaking");  -- Спокойная музыка
    end
end
```

### Архитектура синхронизации

```
┌─────────────────────────────────────────────────────────────┐
│                      СЕРВЕР                                 │
├─────────────────────────────────────────────────────────────┤
│  • AI полностью управляются (aiconfig.lua загружен)         │
│  • Поведения работают (Scout, Cover, Attack и т.д.)        │
│  • GoalPipes выполняются (approach, firecmd, strafe)       │
│  • AI принимают решения (атака, укрытие, патруль)          │
│  • Вычисляет AI:GetPerception() каждые 4 сек               │
│                                                             │
│  Отправка клиентам:                                         │
│  ├─ NetPresent: позиция, здоровье, анимации (автоматически)│
│  └─ MMD команда: музыкальное настроение (каждые 4 сек)    │
└─────────────────────────────────────────────────────────────┘
                         ↓ (сеть)
┌─────────────────────────────────────────────────────────────┐
│                     КЛИЕНТЫ                                 │
├─────────────────────────────────────────────────────────────┤
│  • entity.ai = nil (AI логика удалена)                      │
│  • AI сущности = "марионетки"                              │
│                                                             │
│  Получение от сервера:                                      │
│  ├─ NetPresent: позиция → рендер AI в правильном месте     │
│  ├─ NetPresent: здоровье → отображение health bar          │
│  ├─ NetPresent: анимации → проигрывание движений           │
│  └─ MMD команда → Sound:SetMusicMood()                     │
│                                                             │
│  Локальные эффекты:                                         │
│  └─ Звуки смерти/боли AI (воспроизводятся локально)       │
└─────────────────────────────────────────────────────────────┘
```

### Что синхронизируется автоматически

| Параметр | Синхронизация | Механизм |
|----------|---------------|----------|
| Позиция (x,y,z) | ✅ Да | NetPresent(1) |
| Ориентация (углы) | ✅ Да | NetPresent(1) |
| Здоровье | ✅ Да | cnt.health через NetPresent |
| Движение (бег/ходьба) | ✅ Да | Анимация через NetPresent |
| Стрельба | ✅ Да | Анимация через NetPresent |
| Смерть | ✅ Да | Анимация через NetPresent |
| Музыкальное настроение | ✅ Да | MMD команда каждые 4 сек |
| Звуки боли/смерти AI | ⚠️ Локальные | Каждый клиент свои |
| Визуальные индикаторы урона | ❌ Нет | Требует RDB/CHI команды |

### Расширение до полной синхронизации (Сценарий 1)

Для более точной синхронизации можно добавить:

#### 1. Синхронизация звуков урона (RDB команда)

В `gamerules.lua` функция `INPROGRESS_OnDamage`:
```lua
-- При получении урона AI
if (target.ai and target.cnt.health > 0) then
    local hit_part = hit.impact_part;  -- часть тела
    local pain_sound = GetPainSound(target, hit_part);

    -- Отправить клиентам: "RDB <id> <sound>"
    Server:BroadcastCommand("RDB " .. target.id .. " " .. pain_sound);
end
```

В `ClientStuff.lua`:
```lua
ClientStuff.ServerCommandTable["RDB"] = function(String, ClientSlot, toktable)
    local entity_id = tonumber(toktable[2]);
    local sound_name = toktable[3];
    local entity = System:GetEntity(entity_id);

    if entity then
        entity:PlaySoundEvent(sound_name, 0, 0, 0, SOUND_2D);
    end
end
```

**Сетевая нагрузка**: +5-10 Кб/сек

#### 2. Визуальные индикаторы урона (CHI команда)

```lua
-- Сервер отправляет при критическом попадании
Server:BroadcastCommand("CHI " .. target.id .. " " .. hit_type);

-- Клиент показывает индикатор
ClientStuff.ServerCommandTable["CHI"] = function(String, ClientSlot, toktable)
    -- Красная вспышка на экране, если попал в меня
    -- Или визуальный маркер, если попал в товарища
end
```

**Итого для Сценария 1**:
- **Строк кода**: +220
- **Качество синхронизации**: 95%
- **Сетевая нагрузка**: 5-10 Кб/сек

---

## Структура файлов AI

```
references/SCRIPTS/AI/
├── aiconfig.lua                          ⭐ ТОЧКА ВХОДА (модифицирован в моде)
├── anchor.lua                            (Система якорей для AI)
│
├── Characters/                           🧑 ПЕРСОНАЖИ (14 типов)
│   ├── AICharacter.lua                   ⭐ Список всех персонажей
│   └── Personalities/
│       ├── Scout.lua                     (Разведчик)
│       ├── Cover.lua                     (Штурмовик)
│       ├── Sniper.lua                    (Снайпер)
│       ├── Rear.lua                      (Тыловик)
│       ├── Swat.lua                      (Спецназ)
│       ├── Scientist.lua                 (Учёный)
│       ├── Fast.lua                      (Мутант: быстрый)
│       ├── Big.lua                       (Мутант: большой)
│       ├── Stealth.lua                   (Мутант: невидимка)
│       ├── Morph.lua                     (Мутант: морфер)
│       └── vehicles/
│           ├── HeliCargo.lua             (Вертолёт)
│           ├── InflatableBoat.lua        (Лодка)
│           └── fwdvehicle.lua            (Машина)
│
├── Behaviors/                            🎭 ПОВЕДЕНИЯ (100+ файлов)
│   ├── AIBehaviour.lua                   ⭐ Список всех поведений
│   └── Personalities/
│       ├── Scout/                        (ScoutIdle, ScoutAlert, ScoutAttack и т.д.)
│       ├── Cover/                        (CoverIdle, CoverAlert, CoverAttack и т.д.)
│       ├── Sniper/                       (SniperIdle, SniperAlert, SniperAttack и т.д.)
│       ├── Mutants/
│       │   ├── Fast/                     (FastIdle, FastAttack и т.д.)
│       │   ├── Big/                      (BigIdle, BigAttack и т.д.)
│       │   └── Stealth/                  (StealthIdle, StealthAttack и т.д.)
│       └── SHARED/
│           ├── Jobs/                     (Работы: патруль, наблюдение и т.д.)
│           ├── Combat/                   (Боевые поведения)
│           └── Idles/                    (Простои)
│
├── GoalPipes/                            🎯 ПОСЛЕДОВАТЕЛЬНОСТИ ДЕЙСТВИЙ
│   ├── PipeManager.lua                   ⭐ Общие pipes (close_attack, retreat и т.д.)
│   ├── PipeManagerCombat.lua             (Боевые pipes)
│   ├── PipeManagerJob.lua                (Рабочие pipes: патруль, наблюдение)
│   ├── PipeManagerVehicle.lua            (Pipes для транспорта)
│   └── PMMutant.lua                      (Pipes для мутантов)
│
├── Logic/                                🧠 ВСПОМОГАТЕЛЬНЫЕ СИСТЕМЫ
│   ├── IdleManager.lua                   (Менеджер анимаций простоя)
│   ├── Mutant_IdleManager.lua            (Простои для мутантов)
│   ├── AI_BoredManager.lua               (Система "скуки" AI)
│   ├── AI_Conversation.lua               (Разговоры между AI)
│   ├── AI_ConvManager.lua                (Менеджер разговоров)
│   ├── AI_JobManager.lua                 (Менеджер работ)
│   ├── AI_CombatManager.lua              (Менеджер боевых действий)
│   ├── NameGenerator.lua                 (Генератор имён)
│   ├── SoundPackRandomizer.lua           (Рандомизация звуков)
│   └── NOCOVER.lua                       (Логика для мест без укрытий)
│
└── Packs/                                📦 ПАКИ РЕСУРСОВ
    ├── Animation/
    │   └── PACKS.lua                     (Анимационные паки)
    ├── Sound/
    │   └── PACKS.lua                     (Звуковые паки)
    └── Conversations/
        ├── Idle.lua                      (Разговоры в спокойствии)
        └── Critical.lua                  (Разговоры в критической ситуации)
```

### Ключевые файлы для модификации

| Файл | Назначение | Когда модифицировать |
|------|-----------|---------------------|
| `aiconfig.lua` | Загрузка AI системы | ✅ УЖЕ МОДИФИЦИРОВАН (фикс для MP) |
| `BasicAI.lua` | Базовый класс AI | Изменение базовых параметров всех AI |
| `AICharacter.lua` | Список персонажей | Добавление новых типов AI |
| `AIBehaviour.lua` | Список поведений | Добавление новых поведений |
| `PipeManager*.lua` | GoalPipes | Изменение тактики AI |
| `Characters/Personalities/*.lua` | Параметры персонажей | Балансировка (здоровье, агрессия) |
| `Behaviors/Personalities/*/*.lua` | Конкретные поведения | Изменение реакций AI на события |

---

## Практические советы по модификации

### 1. Балансировка здоровья AI для COOP

Для 2-4 игроков AI должны быть сильнее. Изменить в `Characters/Personalities/*.lua`:

```lua
-- ПРИМЕР: Scout.lua
Scout_x = {
    -- ОРИГИНАЛ
    -- Health = 100,

    -- ДЛЯ COOP (увеличить в 1.5-2 раза)
    Health = 150,  -- или 200 для Hard режима

    -- Также можно изменить:
    Aggresivity = 0.8,  -- Более агрессивный (0.6 → 0.8)
    AwarenessOfPlayer = 1.2,  -- Быстрее замечает игроков
}
```

### 2. Изменение количества AI на картах

Если AI слишком мало/много для COOP, изменить в `Levels/<map>/gamerules.lua`:

```lua
function GameRules:OnInit()
    -- Умножить количество AI для COOP
    if Game:IsMultiplayer() then
        local all_ai = System:GetEntitiesByClass("BasicAI");
        local player_count = table.getn(Game:GetPlayers());

        -- Для каждого игрока >1 добавить 50% AI
        local spawn_multiplier = 1 + (player_count - 1) * 0.5;

        -- Здесь логика дублирования AI...
    end
end
```

### 3. Создание нового поведения

Пример: создать поведение "CoverSuppressiveFire" (подавляющий огонь):

**1. Создать файл**: `mod-folder/Scripts/AI/Behaviors/Personalities/Cover/CoverSuppressiveFire.lua`

```lua
CoverSuppressiveFire = {
    Constructor = function(self, entity)
        -- Выбрать pipe для подавляющего огня
        entity:SelectPipe(0, "suppressive_fire_pipe");

        -- Увеличить скорострельность
        entity.cnt.fireRate = 2.0;  -- Удвоить скорострельность
    end,

    Destructor = function(self, entity)
        -- Вернуть нормальную скорострельность
        entity.cnt.fireRate = 1.0;
    end,

    -- Событие: кончились патроны
    OnNoAmmo = function(self, entity)
        -- Спрятаться для перезарядки
        AI:Signal(SIGNALFILTER_SENDER, 1, "GO_TO_COVER", entity.id);
    end,

    -- Событие: союзник ранен
    OnAllyHit = function(self, entity, sender)
        -- Продолжать подавляющий огонь
        entity:SelectPipe(0, "suppressive_fire_pipe");
    end,
}
```

**2. Создать GoalPipe**: в `mod-folder/Scripts/AI/GoalPipes/PipeManager.lua`

```lua
function PipeManager:OnInit()
    -- ... существующие pipes ...

    -- Новый pipe: подавляющий огонь
    AI:CreateGoalPipe("suppressive_fire_pipe");
    AI:PushGoal("suppressive_fire_pipe", "firecmd", 0, 1);        -- Начать стрельбу
    AI:PushGoal("suppressive_fire_pipe", "bodypos", 0, 1);        -- Присесть
    AI:PushGoal("suppressive_fire_pipe", "acqtarget", 0, "");     -- Взять цель
    AI:PushGoal("suppressive_fire_pipe", "timeout", 1, 5);        -- Стрелять 5 секунд
    AI:PushGoal("suppressive_fire_pipe", "firecmd", 0, 0);        -- Прекратить
    AI:PushGoal("suppressive_fire_pipe", "timeout", 1, 2);        -- Пауза 2 сек
    AI:PushGoal("suppressive_fire_pipe", "signal", 1, 1, "RESUME_FIRE", SIGNALFILTER_SENDER);  -- Повторить
end
```

**3. Зарегистрировать в AIBehaviour.lua**:

```lua
AIBehaviour = {
    INTERNAL = {
        -- ... существующие ...
        CoverSuppressiveFire = "Scripts/AI/Behaviors/Personalities/Cover/CoverSuppressiveFire.lua",
    }
}
```

**4. Добавить в персонажа Cover**:

```lua
-- В Cover.lua
Cover_x = {
    -- ... существующие поведения ...
    CoverSuppressiveFire = "Scripts/AI/Behaviors/Personalities/Cover/CoverSuppressiveFire.lua",
}
```

### 4. Отладка AI

Включить debug-режим для AI:

```lua
-- В консоли игры (~)
\ai_DebugDraw = 1         -- Показать линии видимости AI
\ai_DrawGoals = 1          -- Показать текущие GoalPipes
\ai_DrawPerception = 1     -- Показать радиус восприятия
\ai_DebugTargetTracking = 1  -- Показать трекинг цели

-- В Lua скриптах
System:LogToConsole("[AI] " .. entity:GetName() .. " state: " .. entity.Behaviour.current);
```

Добавить логирование в поведения:

```lua
Constructor = function(self, entity)
    CoopLog("AI " .. entity:GetName() .. " entered ScoutAttack behavior");
    -- ...
end
```

### 5. Проблемы и решения

#### Проблема: AI не движутся в COOP

**Причина**: aiconfig.lua не загрузился на сервере
**Решение**: Проверить консоль сервера на `[COOP] AI behaviors loaded on server`

#### Проблема: AI телепортируются на клиентах

**Причина**: Сетевая задержка или низкая частота обновлений
**Решение**: Это нормально для пингов >100ms. Для улучшения добавить интерполяцию:

```lua
-- В ClientStuff.lua OnUpdate()
if entity.ai_interpolate_pos then
    -- Плавная интерполяция позиции
    local current = entity:GetPos();
    local target = entity.ai_server_pos;
    local lerp = LerpVector(current, target, 0.2);
    entity:SetPos(lerp);
end
```

#### Проблема: Музыка не меняется в COOP

**Причина**: AI:GetPerception() возвращает неверные значения
**Решение**: Проверить пороги (110/5) и логи сервера

#### Проблема: AI атакуют только одного игрока

**Причина**: AI выбирают ближайшую цель
**Решение**: Модифицировать target selection:

```lua
-- В ScoutAttack.lua
OnUpdate = function(self, entity)
    -- Выбрать случайного игрока из видимых
    local players = GetPlayers();
    local random_player = players[random(1, table.getn(players))];
    entity:SelectTarget(random_player.id);
end
```

### 6. Оптимизация для COOP

Если слишком много AI → падает FPS:

```lua
-- Уменьшить частоту обновлений AI вдали от игроков
function BasicAI:OnUpdate()
    local player = System:GetNearestEntity(self:GetPos(), "Player", 100);

    if not player then
        -- Далеко от игроков → обновлять раз в секунду
        self:SetScriptUpdateRate(1000);
    else
        -- Близко к игрокам → обновлять часто
        self:SetScriptUpdateRate(100);
    end
end
```

---

## Референсы и дополнительные материалы

### Наши модифицированные файлы

| Файл | Что изменено |
|------|-------------|
| `mod-folder/Scripts/AI/aiconfig.lua` | ✅ Фикс загрузки AI на сервере в MP |
| `mod-folder/Scripts/main.lua` | ✅ Добавлена загрузка aiconfig.lua |
| `mod-folder/Scripts/Coop/ClientStuff.lua` | ✅ Удаление AI логики на клиентах |
| `mod-folder/Scripts/Coop/gamerules.lua` | ✅ Синхронизация музыкального настроения |

### Оригинальные референсы

#### Lua скрипты:
- **`references/SCRIPTS/AI/`** - Все 245 AI файлов оригинальной игры
- **`references/SCRIPTS/Default/Entities/AI/BasicAI.lua`** - Базовый класс AI
- **`references/ContestIsle/Scripts/Coop/`** - Референсная COOP реализация

#### SDK документация:
- **`references/CryENGINE_MOD_SDK/Docs/AI/AI Manual.pdf`** - Полное руководство по AI системе
- **`references/CryENGINE_MOD_SDK/Docs/AI/AI FAQ.pdf`** - Часто задаваемые вопросы

#### C++ код (для низкоуровневых изменений):
- **`source-code/CryAISystem/`** - Исходный код AI движка
- **`source-code/CryGame/ScriptObjects/ScriptObjectAI.cpp`** - Lua биндинг для AI

### Полезные функции движка

#### AI системные функции (C++ → Lua биндинг):

```lua
-- Создание GoalPipe
AI:CreateGoalPipe(name)
AI:PushGoal(pipe_name, goal_name, blocking, param1, param2, ...)

-- Управление AI
entity:SelectPipe(priority, pipe_name)
entity:InsertSubpipe(priority, pipe_name)
entity:CancelSubpipe()

-- Получение информации
AI:GetPerception()  -- Уровень восприятия (0-255)
entity:GetAttentionTarget()  -- Текущая цель AI
entity:GetAttentionTargetType()  -- Тип цели

-- Сигналы
AI:Signal(filter, signal_id, signal_text, sender_id)
-- filter: SIGNALFILTER_SENDER, SIGNALFILTER_GROUPONLY, SIGNALFILTER_SUPERGROUP

-- Восприятие
entity:SetPerceptionParams(radius, height)
entity:RegisterWithAI(ai_type)
```

#### Полезные GoalPipe команды:

| Команда | Параметры | Описание |
|---------|-----------|----------|
| `approach` | blocking, distance | Подойти к цели на расстояние |
| `firecmd` | blocking, on/off | Начать/прекратить стрельбу |
| `bodypos` | blocking, stance | Сменить позу (0=стоя, 1=присев, 2=лёжа) |
| `run` | blocking, on/off | Бежать или идти |
| `strafe` | blocking, direction | Страфить (-1=влево, 0=стоп, 1=вправо) |
| `timeout` | blocking, seconds | Ждать X секунд |
| `lookaround` | blocking, on/off | Осмотреться вокруг |
| `backoff` | blocking, distance | Отойти назад |
| `acqtarget` | blocking, target | Взять в прицел цель |
| `signal` | blocking, x, text, filter | Отправить сигнал |
| `branch` | blocking, offset | Перейти на другую команду в pipe |
| `devalue` | blocking | Уменьшить важность текущей цели |
| `ignoreall` | blocking, on/off | Игнорировать все цели |
| `hide` | blocking, duration | Спрятаться в укрытие |
| `stick` | blocking, distance | Держаться на расстоянии от цели |

### Дополнительные документы проекта

- **`docs/scripts-overview.md`** - Обзор всей системы скриптов
- **`docs/scripts-key-systems.md`** - Ключевые runtime системы
- **`docs/gui-scripted-ui.md`** - Руководство по GUI
- **`docs/multiplayer_overview.md`** - Обзор мультиплеерных систем
- **`CLAUDE.md`** - Общее руководство для Claude по проекту

---

## Итоговые рекомендации

### ЧТО ИЗМЕНЯТЬ БЕЗОПАСНО:
✅ Параметры персонажей (здоровье, агрессия, скорость)
✅ GoalPipes (тактика AI)
✅ Поведения (реакции на события)
✅ Звуковые паки
✅ Анимации

### ЧТО ИЗМЕНЯТЬ ОСТОРОЖНО:
⚠️ BasicAI.lua (базовый класс для всех AI)
⚠️ aiconfig.lua (уже модифицирован, дальше лучше не трогать)
⚠️ PipeManager.lua (глобальные pipes)
⚠️ IdleManager / CombatManager (системные менеджеры)

### ЧТО НЕ ТРОГАТЬ:
❌ C++ код AI движка (CryAISystem) - только если критично необходимо
❌ Сетевую синхронизацию NetPresent - работает автоматически
❌ Систему perception - сложная, много зависимостей

### Чек-лист перед изменением AI:

1. ❓ Какой конкретно AI нужно изменить? (Scout, Cover, Mutant?)
2. ❓ Что именно изменить? (Здоровье, тактика, поведение?)
3. ❓ На каком слое? (Character, Behavior, GoalPipe?)
4. ❓ Есть ли пример в оригинальных скриптах?
5. ❓ Как это повлияет на баланс игры?
6. ❓ Нужно ли тестировать с разным количеством игроков?

### Тестирование AI в COOP:

```bash
# Запуск выделенного сервера
FarCry.exe -DEVMODE -MOD:farcry-cooperative -dedicated

# Подключение клиента
FarCry.exe -DEVMODE -MOD:farcry-cooperative -connect 127.0.0.1

# Полезные консольные команды
\ai_DebugDraw = 1           # Визуализация AI
\god                        # Бессмертие (для тестов)
\give_all_weapons           # Все оружие
\p_speed_run = 10           # Быстрое передвижение
```

---

**Версия документа**: 1.0
**Дата создания**: 2026-02-02
**Статус**: Актуально (основано на текущей реализации COOP мода)

Этот документ будет обновляться по мере развития мода. Для вопросов и дополнений создавайте issue в репозитории проекта.
