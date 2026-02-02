-- ==============================================================================
-- Far Cry Cooperative Mod - Клиентская часть
-- Этот файл загружается на каждом клиенте (не на сервере)
-- Отвечает за: UI, HUD, локальные эффекты, обработку команд от сервера
-- ==============================================================================
Script:LoadScript("scripts/Coop/shared.lua");
Script:LoadScript("scripts/Multiplayer/ClientStuffLib.lua");

-- ==============================================================================
-- Переменные COOP режима на клиенте
-- ==============================================================================

-- cl_survival - параметр сложности (будет использоваться в Этапе 7)
-- 1 = Easy, 2 = Normal, 3 = Hard
ClientStuff.cl_survival = 2; -- По умолчанию Normal

-- Количество подключенных клиентов (для лобби)
ClientStuff.coop_client_count = 0;
ClientStuff.coop_client_max = COOP_MAX_PLAYERS or 4;
ClientStuff.coop_prewar_cam_active = nil;
ClientStuff.coop_prewar_cam_entity = nil;
ClientStuff.coop_able_to_start = nil;

-- ==============================================================================
-- Функция: ModeDesc()
-- Возвращает описание режима (используется в UI)
-- ==============================================================================
function ClientStuff:ModeDesc()
    return "COOP";
end

function ClientStuff:UpdateScoreboard()
    return nil;
end

-- ==============================================================================
-- Функция: OnSpawnEntity()
-- Вызывается когда на клиенте спавнится сущность
-- Используется для настройки визуала, звуков, и т.д.
-- ==============================================================================
function ClientStuff:OnSpawnEntity(entity)
    -- Включить обновление для сущности
    entity:EnableUpdate(1);

    if (entity.type == "Player") then
        -- Настройки для игроков
        entity:SetViewDistRatio(255); -- Дальность видимости
        entity:RenderShadow(1); -- Рендер теней

        -- Сбросить радар (если есть)
        if Hud and Hud.ResetRadar then
            Hud:ResetRadar(entity);
        end

        -- ==================================================================
        -- КРИТИЧНО: Обработка AI сущностей для синхронизации
        -- ==================================================================
        if (entity.ai) then
            -- На клиентах удалить AI логику (сервер полностью управляет)
            -- Позиция/ориентация/здоровье синхронизируются автоматически через NetPresent(1)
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

        CoopLog("Client: Entity spawned - " .. entity:GetName() .. " (type: " .. entity.type .. ")");
    end

    -- Если это таблица результатов (scoreboard)
    if (entity.type == "Synched2DTable") then
        ClientStuff.idScoreboard = entity.id;
    end
end

-- ==============================================================================
-- Таблица команд от сервера
-- Сервер может отправлять команды клиентам через server_slot:SendCommand()
-- Формат: server_slot:SendCommand("COMMAND arg1 arg2 arg3")
-- ==============================================================================

-- ВАЖНО: ClientStuff.ServerCommandTable наследуется из ClientStuffLib.lua
-- Мы можем добавлять свои команды или переопределять существующие

-- Пример команды: TCS (Team Change State) - смена миссии
-- Вызывается из gamerules.lua: slot:SendCommand("TCS "..missionId)
ClientStuff.ServerCommandTable["TCS"] = function(String, toktable)
    if (toktable[2]) then
        -- toktable[2] = mission ID (например "1", "2", "3")
        CoopLog("Client: Received mission change command: " .. tostring(toktable[2]));

        -- ЭТАП 8: Здесь будет вызов Mission:OnCoopGetMission()
        -- if (Mission) and (Mission.OnCoopGetMission) then
        --     local mget = {};
        --     local mget_id = 1;
        --     while toktable[mget_id + 1] do
        --         mget[mget_id] = toktable[mget_id + 1];
        --         mget_id = mget_id + 1;
        --     end
        --     Mission:OnCoopGetMission(mget);
        -- end
    end
end

-- Пример команды: SSP (Server Save Point) - чекпоинт
-- Используется для уведомления о сохранении прогресса
ClientStuff.ServerCommandTable["SSP"] = function(String, toktable)
    -- Воспроизвести звук сохранения (если есть)
    if (Hud) and (Hud.checkpointreachedsnd) then
        Sound:SetSoundVolume(Hud.checkpointreachedsnd, 200);
        Sound:PlaySound(Hud.checkpointreachedsnd);
    end

    -- Показать сообщение
    if (toktable[2]) then
        local playerName = toktable[2];
        if Hud and Hud.AddMessage then
            Hud:AddMessage(playerName .. " reached checkpoint!");
        end
    else
        if Hud and Hud.AddMessage then
            Hud:AddMessage("$1                                         @GameSaved");
        end
    end

    CoopLog("Client: Checkpoint reached!");
end

-- CCN (Coop Client Number) - обновление количества клиентов в лобби
ClientStuff.ServerCommandTable["CCN"] = function(String, toktable)
    if (toktable[2]) then
        ClientStuff.coop_client_count = tonumber(toktable[2]) or 0;
    end
    if (toktable[3]) then
        ClientStuff.coop_client_max = tonumber(toktable[3]) or (COOP_MAX_PLAYERS or 4);
    end
end

-- Пример команды: MMD (Music Mood) - смена музыкального настроения
-- Используется для динамической музыки в зависимости от ситуации
ClientStuff.ServerCommandTable["MMD"] = function(String, toktable)
    if (toktable[2]) then
        if (toktable[2] == "1") then
            -- Боевая музыка
            Sound:SetMusicMood("Combat");
            CoopLog("Client: Music mood changed to Combat");
        elseif (toktable[2] == "0") then
            -- Музыка скрытности
            Sound:SetMusicMood("Sneaking");
            CoopLog("Client: Music mood changed to Sneaking");
        end
    end
end

ClientStuff.ServerCommandTable["SCP"] = function(String, toktable)
    local event_name = tostring(toktable[2]);

    if (Mission and Mission.MissionsList) then
        -- Проверяем, что имя события существует в списке
        if event_name and Mission.MissionsList[event_name] then
            local func_name = Mission.MissionsList[event_name];

            -- Проверяем, что функция существует в таблице Mission
            if Mission and Mission[func_name] and type(Mission[func_name]) == "function" then
                CoopLog("[SGO] Вызываем событие: " .. event_name .. " -> Mission:" .. func_name);
                Mission[func_name](Mission); -- Вызываем функцию как метод (с self = Mission)

                if (Mission.MissionsDoneList) then
                    tinsert(MissionsDoneList, event_name);
                end
            else
                CoopError("[SGO] ОШИБКА: Функция Mission:" .. func_name .. " не найдена!");
            end
        else
            CoopError("[SGO] ОШИБКА: Неизвестное событие: " .. event_name);
        end
    end
end

ClientStuff.ServerCommandTable["SCS"] = function(String, toktable)
    if (Mission and Mission.OnCoopStart) then
        Mission:OnCoopStart();
    end
end

-- ==============================================================================
-- ЭТАП 4-5: Здесь будут команды для системы нокдауна и возрождения
-- ==============================================================================

-- Пример будущей команды: DWN (Player Downed) - игрок в нокдауне
-- ClientStuff.ServerCommandTable["DWN"] = function(String, toktable)
--     local playerId = toktable[2];
--     CoopLog("Client: Player " .. playerId .. " is downed!");
--     -- Показать UI индикатор нокдауна
-- end

-- Пример будущей команды: REV (Player Revived) - игрок возрожден
-- ClientStuff.ServerCommandTable["REV"] = function(String, toktable)
--     local playerId = toktable[2];
--     CoopLog("Client: Player " .. playerId .. " was revived!");
--     -- Скрыть UI индикатор нокдауна
-- end

-- ==============================================================================
-- Клиентский апдейт
-- ==============================================================================
function ClientStuff:OnUpdate()
    if (self.vlayers) then
        self.vlayers:Update();
    end
end

-- ==============================================================================
-- КОНЕЦ ФАЙЛА
-- ==============================================================================
