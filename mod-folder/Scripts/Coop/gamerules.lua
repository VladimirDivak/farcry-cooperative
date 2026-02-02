-- ==============================================================================
-- Far Cry Cooperative Mod - Игровые правила COOP режима
-- Основано на FFA (Free For All) режиме
-- Создано для прохождения кампании в кооперативе на 2-4 игроков
-- ==============================================================================
-- Загрузка необходимых скриптов
Script:LoadScript("SCRIPTS/MULTIPLAYER/VotingState.lua");
Script:LoadScript("SCRIPTS/MULTIPLAYER/MultiplayerClassDefiniton.lua");
Script:LoadScript("scripts/Coop/shared.lua"); -- Наши константы

-- ==============================================================================
-- Главная таблица GameRules - определяет правила игры
-- ==============================================================================
GameRules = {
    -- Начальные свойства игрока (из MultiplayerClassDefiniton)
    InitialPlayerProperties = MultiplayerClassDefiniton.DefaultMultiPlayer,

    -- Задержка респавна (в секундах) - пока оставим 3 сек, позже переделаем под свою систему
    respawndelay = 3,

    -- Лимит времени (берется из консольной переменной gr_TimeLimit)
    timelimit = getglobal("gr_TimeLimit"),

    -- Таблица состояний игры (заполняется ниже)
    states = {},

    -- Урон игрок-игрок (0 = дружественный огонь выключен для кооператива)
    player_to_player_damage = {0, 0, 0, 0, 0, 0},
    ai_to_player_damage = {1, 1, 1, 0.5, 0.5, 0.5},
    player_to_ai_damage = {10, 2.0, 1, 0.5, 0.5, 1},
    ai_to_ai_damage = {0.5, 0.4, 0.4, 0.15, 0.15, 0.15},

    -- Модификаторы урона для частей тела
    Arm2BodyDamage = 0.75, -- Урон в руку = 75% от урона в тело
    Leg2BodyDamage = 1.0, -- Урон в ногу = 100% от урона в тело

    -- Параметры для "bullseye" (точный выстрел)
    fBullseyeDamageLevel = 20, -- Количество урона для активации
    fBullseyeDamageDecay = 0.5, -- Затухание урона в секунду

    -- COOP специфичные переменные
    coop_start_time = nil,
    coop_mission = 1, -- Текущая миссия (по умолчанию 1)
    coop_min_players = COOP_MIN_PLAYERS, -- Минимум игроков
    coop_max_players = COOP_MAX_PLAYERS, -- Максимум игроков
    coop_autostart_delay = COOP_AUTOSTART_DELAY, -- Задержка автостарта
    coop_autostart_timer = nil -- Таймер автостарта (заполняется динамически)
};

-- Настройки неуязвимости при спавне
setglobal("gr_InvulnerabilityTimer", 3); -- 1 секунда неуязвимости после спавна

-- Настройки начальных свойств игрока
GameRules.InitialPlayerProperties.armor = 0; -- Броня (0 = нет брони)
GameRules.InitialPlayerProperties.health = 220; -- Здоровье (стандартное для FarCry)
GameRules.InitialPlayerProperties.model = "Objects/characters/pmodels/hero/hero.cgf"; -- Модель игрока

-- Загрузить базовую библиотеку правил мультиплеера (наследуем от неё)
Script:LoadScript("SCRIPTS/MULTIPLAYER/GameRulesLib.lua");

-- ==============================================================================
-- Функция: OnInit()
-- Вызывается при инициализации игрового режима
-- ==============================================================================
function GameRules:OnInit()
    System:Log("$5GameRules Init: " .. self:ModeDesc());

    -- Сброс трека сообщений
    MessageTrack = {};

    -- Удалить старую команду "players" (если есть)
    Server:RemoveTeam("players");
    Server:RemoveTeam("spectators");

    -- Отключить деформируемый ландшафт (для производительности)
    e_deformable_terrain = 0;

    -- Запомнить время старта карты
    self.mapstart = _time;

    -- Создать команды "players" и "spectators"
    Server:AddTeam("players");
    Server:AddTeam("spectators");

    -- Создать State Machine (добавляет методы GotoState, GetState и т.д.)
    CreateStateMachine(self);

    -- Создать систему голосования
    self.voting_state = VotingState:new();

    -- Разрешить спектаторов (используем только для лобби)
    setglobal("gr_allow_spectators", 1);

    -- ВАЖНО: НЕ отключаем prewar - мы используем его для ожидания игроков!
    -- Но мы переопределили CheckPlayerCount(), поэтому значение gr_PrewarOn не важно
    -- Устанавливаем gr_PrewarOn в 0 чтобы стандартный CheckPlayerCount не мешал
    setglobal("gr_PrewarOn", "1");

    -- Устанавливаем минимальное количество игроков для COOP
    -- ВАЖНО: gr_MinTeamLimit используется базовым CheckPlayerCount,
    -- но мы переопределили его, поэтому используем свои переменные
    setglobal("gr_MinTeamLimit", self.coop_min_players);

    -- COOP: Инициализация таймера автостарта
    self.coop_autostart_timer = nil;
    self.coop_last_client_count = nil;
    self.coop_prewar_camera_pos = nil;
    self.coop_prewar_camera_angles = nil;

    -- COOP: Таймер для музыкальной синхронизации
    self.coop_moodtimer = nil;
    self.bCombatMood = nil; -- Текущее настроение (nil=sneaking, 1=combat)
end

-- ==============================================================================
-- Функция: ModeDesc()
-- Возвращает описание режима для серверного браузера
-- ==============================================================================
function GameRules:ModeDesc()
    return "COOP";
end

-- ==============================================================================
-- Функция: ScoreboardUpdate()
-- Обновление таблицы результатов (scoreboard)
-- ==============================================================================
function GameRules:ScoreboardUpdate()
    return nil;
end

GameRules.ClientCommandTable["CSP"] = function(String, server_slot, toktable)
    GameRules:NewGameState(CGS_INPROGRESS);
end;

-- ==============================================================================
-- Функция: GetPlayerStats()
-- Возвращает статистику игроков для серверного браузера
-- ==============================================================================
function GameRules:GetPlayerStats()
    local SlotMap = Server:GetServerSlotMap();
    local Stats = {};
    local j = 1;

    for i, Slot in SlotMap do
        Stats[j] = {};
        local Player = Stats[j];
        local PlayerEnt = System:GetEntity(Slot:GetPlayerId());
        local Score = 0;

        if (PlayerEnt and PlayerEnt.cnt) then
            Score = PlayerEnt.cnt.score;
        end

        Player.Name = Slot:GetName();
        Player.Team = Game:GetEntityTeam(Slot:GetPlayerId());
        Player.Skin = "";
        Player.Score = Score;
        Player.Ping = Slot:GetPing();
        Player.Time = floor(Slot:GetPlayTime() / 60) .. "m";

        j = j + 1;
    end

    return Stats;
end

-- ==============================================================================
-- Функция: OnAfterLoad()
-- Вызывается после загрузки карты
-- ==============================================================================
function GameRules:OnAfterLoad()
    self:ResetMapEntities();
end

-- ==============================================================================
-- Функция: DoRestart()
-- Перезапуск уровня
-- ==============================================================================
function GameRules:DoRestart()
    self:ResetMapEntities();
    self.restartbegin = nil;
    self.restartend = nil;
    self.mapstart = _time;
    self:UpdateTimeLimit(getglobal("gr_TimeLimit"));
end

-- ==============================================================================
-- Функция: GetInitialPlayerProperties()
-- Возвращает начальные свойства для игрока
-- ==============================================================================
function GameRules:GetInitialPlayerProperties(server_slot)
    return self.InitialPlayerProperties;
end

-- ==============================================================================
-- Функция: OnClientJoinTeamRequest()
-- Вызывается когда игрок хочет присоединиться к команде
-- ==============================================================================
function GameRules:OnClientJoinTeamRequest(server_slot, team_name)
    self:HandleJoinTeamRequest(server_slot, team_name)

    local player_entity = System:GetEntity(server_slot:GetPlayerId());
    if (team_name == "players" and player_entity) then
        local point = Server:GetRespawnPoint("lobby");
        if point then
            player_entity:SetPos(point);
            player_entity:SetAngles({
                x = point.xA,
                y = point.yA,
                z = point.zA
            });
        end
    end

    local current_state = GameRules:GetGameState();
    local player_count = GameRules:GetConnectedClientsCount();

    if (current_state ~= CGS_PREWAR and player_count == 1) then
        CoopError("This is invalid game state (" .. current_state .. ")");
        GameRules:NewGameState(CGS_PREWAR);
    end

    if (player_count < self.coop_min_players) then
        CoopLog("We need another " .. self.coop_min_players - player_count .. " player(s)");
    else
        local start_mission_trigger = System:GetEntityByName("trigger_on_able_to_start");
        if (start_mission_trigger and start_mission_trigger.Event_Enable) then
            start_mission_trigger:Event_Enable(self);
            CoopLog("Mission able to Start! Go to the Door!");
        end
    end
end

-- ==============================================================================
-- Функция: GetTeamRespawnPoint()
-- Получить точку респавна для команды
-- ==============================================================================
function GameRules:GetTeamRespawnPoint(team, entityToIgnore)
    local pt;

    pt = Server:GetRespawnPoint("Respawn0");
    if (pt) then
        return pt;
    end

    System:Error("No possible respawn points ('players')");
end

-- ==============================================================================
-- Функция: INPROGRESS_OnDamage()
-- Обработка урона во время игры (используем базовую реализацию из SDK)
-- ==============================================================================
function GameRules:INPROGRESS_OnDamage(hit)
    -- В COOP режиме нет team kill - все игроки в одной команде
    -- damage_ret = 3 означает team kill в базовой реализации

    if (not hit.shooter.ai and not hit.target.ai) then
        if damage_ret == 3 then
            return;
        end
    end

    -- Использовать проверенную базовую логику из GameRulesLib
    local damage_ret = self:UsualDamageCalculation(hit);

    -- Если урон был смертельным - выбросить оружие игрока
    if damage_ret then
        local target = hit.target;
        if target and target.cnt and target.cnt.weapon then
            local weapon = target.cnt.weapon;
            BasicWeapon.Server.Drop(weapon, {
                Player = target,
                suppressSwitchWeapon = 1
            });
        end

        if hit.shooter then
            CoopLog("$1" .. hit.shooter:GetName() .. " $6kill $1" .. hit.target:GetName() .. "$6!");
        end
    else
        return;
    end

    hit.target:GotoState("Dead");
end

-- ==============================================================================
-- Функция: CheckPlayerCount()
-- ПЕРЕОПРЕДЕЛЯЕМ базовую функцию из GameRulesLib
-- Эта функция управляет переходами между PREWAR и INPROGRESS
-- В COOP режиме мы используем свою логику в PREWAR.OnUpdate
-- ==============================================================================
function GameRules:CheckPlayerCount()
    -- ВАЖНО: Ничего не делаем здесь!
    -- Логика проверки количества игроков находится в PREWAR.OnUpdate
    -- Это предотвращает конфликты с базовым CheckPlayerCount из GameRulesLib

    -- Можно добавить дополнительную логику здесь если потребуется
end

function GameRules:GetConnectedClientsCount()
    local SlotMap = Server:GetServerSlotMap();
    local count = 0;

    for i, Slot in SlotMap do
        count = count + 1;
    end

    return count;
end

function GameRules:AddPlayerToScoreboard(idClient)
    return nil;
end

function GameRules:RemovePlayerFromScoreboard(idClient)
    return nil;
end
-- ==============================================================================
-- СОСТОЯНИЕ: PREWAR (Предварительное ожидание)
-- В этом состоянии игроки ждут начала игры (уже на карте, но игра не началась)
-- ==============================================================================
GameRules.states.PREWAR = {
    OnBeginState = function(self)
        GameRules:ResetReadyState(nil);
        GameRules.coop_autostart_timer = nil; -- Сбросить таймер
        GameRules.countdown_displayed = false;
        GameRules.last_countdown_time = nil;
        CoopLog("Entering PREWAR state - waiting for players...");
    end
};

-- ==============================================================================
-- СОСТОЯНИЕ: INPROGRESS (Игра в процессе)
-- Основное игровое состояние
-- ==============================================================================
GameRules.states.INPROGRESS = {
    --------------------------------
    OnBeginState = function(self)
        GameRules.coop_start_time = _time;

        local slots = Server:GetServerSlotMap();
        for i, server_slot in slots do
            local player_entity = System:GetEntity(server_slot:GetPlayerId());
            local plyaer_team = Game:GetEntityTeam(player_entity.id);

            if (player_entity and plyaer_team == "players") then
                local point = Server:GetRespawnPoint("Respawn0");
                if point then
                    player_entity:SetPos(point);
                    player_entity:SetAngles({
                        x = point.xA,
                        y = point.yA,
                        z = point.zA
                    });
                end
            else
                CoopError("player entity is not found!");
                return;
            end
        end

        CoopLog("Game started! Good luck!");
        Server:BroadcastText("@CoopGameStarted");

        Server:BroadcastCommand("SCS");
    end,
    --------------------------------
    OnUpdate = function(self)
        if (MapCycle:IsShowingScores()) then
            return;
        end

        -- ==================================================================
        -- Синхронизация музыкального настроения между клиентами
        -- ==================================================================
        if (GameRules.coop_moodtimer and GameRules.coop_moodtimer < _time) then
            GameRules.coop_moodtimer = _time + 4; -- Проверка каждые 4 секунды

            -- Получить уровень восприятия AI (0-255)
            -- Чем выше значение, тем больше AI в алерте/боевом режиме
            local ai_perception = AI:GetPerception();

            -- Порог для боевого настроения
            if (ai_perception > 110) then
                if (not GameRules.bCombatMood) then
                    GameRules.bCombatMood = 1;
                    Server:BroadcastCommand("MMD 1"); -- Combat mood
                    CoopLog("Server: Music mood -> Combat (perception: " .. ai_perception .. ")");
                end
                -- Порог для спокойного настроения
            elseif (ai_perception < 5) then
                if (GameRules.bCombatMood) then
                    GameRules.bCombatMood = nil;
                    Server:BroadcastCommand("MMD 0"); -- Sneaking mood
                    CoopLog("Server: Music mood -> Sneaking (perception: " .. ai_perception .. ")");
                end
            end
        end

        -- Проверка лимита очков (для COOP не используется, но оставим на всякий случай)
        if (tonumber(gr_ScoreLimit) ~= 0) then
            local players = GetPlayers();
            for i, val in players do
                if (val.cnt.score >= tonumber(gr_ScoreLimit)) then
                    Server:BroadcastText(val:GetName() .. " @PlyReachedScore");
                    MapCycle:OnMapFinished();
                    return;
                end
            end
        end
    end,
    --------------------------------
    OnTimer = function(self)
        return;
    end,
    --------------------------------
    OnDamage = GameRules.INPROGRESS_OnDamage, -- Ссылка на метод
    --------------------------------
    OnKill = function(self, server_slot)
        local id = server_slot:GetPlayerId();
        if id ~= 0 then
            local ent = System:GetEntity(id);
            local team = Game:GetEntityTeam(id);
            if team ~= "spectators" then
                GameRules:INPROGRESS_OnDamage({
                    target = ent,
                    shooter = ent,
                    damage = 1000,
                    ipart = 0
                });
            end
        end
    end
};

-- ==============================================================================
-- СОСТОЯНИЕ: INTERMISSION (Пауза между картами)
-- ==============================================================================
GameRules.states.INTERMISSION = {
    --------------------------------
    OnBeginState = function(self)
    end
    --------------------------------
    -- OnUpdate = function(self)
    --     if _time > GameRules.intermissionstart + 6 then
    --         GameRules:GotoNextMap();
    --     end
    -- end
};

-- ==============================================================================
-- КОНЕЦ ФАЙЛА
-- ==============================================================================
