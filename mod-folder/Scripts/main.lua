-- ==============================================================================
-- Far Cry Cooperative Mod - Main Entry Point
-- Этот файл загружается первым при запуске мода
-- ==============================================================================
-- ВАЖНО: Мы НЕ переопределяем весь main.lua, а только добавляем свои скрипты
-- Оригинальные константы и функции уже загружены из базовой игры
-- Константы для музыкальных настроений (переопределяем если нужно)
MM_COMBAT_TIMEOUT = 1; -- Боевая музыка
MM_SNEAKING_TIMEOUT = 3; -- Скрытность
MM_SNIPER_TIMEOUT = 2; -- Снайперский прицел
MM_OBSERVE_TIMEOUT = 2; -- Бинокль
MM_SUSPENSE_TIMEOUT = 2; -- Напряжение (AI рядом)
MM_ALERT_TIMEOUT = 2.5; -- AI в тревоге
MM_NEARSUSPENSE_TIMEOUT = 2; -- AI очень близко

-- Типы отброса пуль
BULLET_REJECT_TYPE_NONE = 0;
BULLET_REJECT_TYPE_SINGLE = 1;
BULLET_REJECT_TYPE_RAPID = 2;

-- ==============================================================================
-- Функция Init() - вызывается при загрузке игры
-- Здесь мы загружаем ВСЕ необходимые скрипты
-- ==============================================================================
function Init()
    -- ==========================================================================
    -- 1. ЗАГРУЗКА БАЗОВЫХ ШРИФТОВ И УТИЛИТ
    -- ==========================================================================
    System:LoadFont("radiosta"); -- Шрифт для радио/интерфейса
    System:LoadFont("hud"); -- Шрифт для HUD

    System:Log("$2==================================================");
    System:Log("$3Far Cry Cooperative Mod - Loading...");
    System:Log("$2==================================================");

    -- ==========================================================================
    -- 2. ЗАГРУЗКА БАЗОВЫХ СИСТЕМ
    -- Script:ReloadScript() - загружает Lua скрипт
    -- Если файл есть в моде - загрузится из мода
    -- Если файла нет - загрузится из оригинальных SCRIPTS
    -- ==========================================================================
    Script:ReloadScript("scripts/common.lua"); -- Глобальные утилиты
    Script:ReloadScript("scripts/Map.lua"); -- Система карт
    Script:ReloadScript("scripts/StateMachine.lua"); -- State Machine
    Script:ReloadScript("SCRIPTS/Default/Inventory.lua"); -- Инвентарь
    Script:ReloadScript("scripts/EntityGroupMgr.lua"); -- Менеджер групп сущностей
    Script:ReloadScript("scripts/methoddispatcher.lua"); -- Диспетчер методов
    Script:ReloadScript("scripts/saveutils.lua"); -- Утилиты сохранения
    Script:ReloadScript("scripts/sounds/PresetDB.lua"); -- База звуковых пресетов
    Script:ReloadScript("scripts/sounds/EAXPresetDB.lua"); -- EAX звуковые эффекты

    -- ==========================================================================
    -- 3. ЗАГРУЗКА МУЛЬТИПЛЕЕРНЫХ СИСТЕМ
    -- ==========================================================================
    Script:ReloadScript("scripts/Multiplayer/AvailableMods.lua"); -- Список доступных модов

    -- Проверка Ubisoft клиента (онлайн сервисы)
    if NewUbisoftClient then
        System:Log("$2UBI.com present");
        Script:ReloadScript("scripts/Multiplayer/Ubisoft.lua");
    else
        System:Log("$2UBI.com not present");
    end

    Script:ReloadScript("scripts/Multiplayer/Connecting.lua"); -- Система подключения
    Script:ReloadScript("scripts/Multiplayer/MapCycle.lua"); -- Цикл смены карт
    Script:ReloadScript("scripts/Multiplayer/QueryHandler.lua"); -- Обработка запросов

    -- ==========================================================================
    -- 4. ЗАГРУЗКА ТРАНСПОРТА И AI
    -- ==========================================================================
    Script:ReloadScript("scripts/Default/Entities/vehicles/VehicleCommon.lua"); -- Базовые транспорты
    Script:ReloadScript("scripts/Default/Entities/AI/HeliCommon.lua"); -- Вертолёты

    -- ==========================================================================
    -- 5. ЗАГРУЗКА ОРУЖИЯ И ИГРОКА
    -- ==========================================================================
    Script:ReloadScript("Scripts/Default/Entities/Weapons/FTBSniping.lua");
    FTBSniping.OnInit(FTBSniping); -- Инициализация снайперского прицела

    Script:ReloadScript("Scripts/Default/Entities/Weapons/BiPod.lua"); -- Сошки
    Script:ReloadScript("Scripts/Default/Entities/Player/BasicPlayer.lua"); -- Базовый игрок
    Script:ReloadScript("SCRIPTS/Default/Entities/AI/BasicAI.lua"); -- Базовый AI

    -- Загрузить конфигурацию AI для COOP режима
    -- ВАЖНО: В оригинале AI не загружаются в MP, но для COOP они нужны на сервере
    Script:ReloadScript("Scripts/AI/aiconfig.lua");

    Script:ReloadScript("SCRIPTS/BALANCING.lua"); -- Балансировка игры
    Script:ReloadScript("scripts/Default/Entities/Weapons/BasicWeapon.lua"); -- Базовое оружие
    Script:ReloadScript("scripts/Default/Entities/Weapons/MountedWeaponBase.lua"); -- Стационарное оружие

    -- ==========================================================================
    -- 6. ЗАГРУЗКА МИССИЙ И СТАТИСТИКИ
    -- ==========================================================================
    Script:ReloadScript("scripts/defiant.lua"); -- Список одиночных миссий
    Script:ReloadScript("scripts/DebugTagPointsMgr.lua"); -- Менеджер тег-поинтов (отладка)
    Script:ReloadScript("scripts/Multiplayer/MultiplayerUtils.lua"); -- MP утилиты
    Script:ReloadScript("scripts/Multiplayer/CreateVariables.lua"); -- Создание переменных (cvars)
    Script:ReloadScript("scripts/Multiplayer/MPStatistics.lua"); -- MP статистика
    Script:ReloadScript("scripts/Multiplayer/ModelList.lua"); -- Список моделей игроков

    -- ==========================================================================
    -- 7. ЗАГРУЗКА НАШИХ COOP СКРИПТОВ (ЗДЕСЬ БУДЕТ НАША ЛОГИКА)
    -- ==========================================================================
    System:Log("$3Loading Cooperative scripts...");

    -- ВАЖНО: Эти скрипты загружаются только если мод активен
    -- Они переопределяют стандартные мультиплеерные режимы

    -- Загрузка не требуется здесь!
    -- GameRules загружаются автоматически движком на основе AvailableMODList
    -- Движок сам загрузит Scripts/Coop/gamerules.lua когда создается COOP игра

    System:Log("$2Cooperative scripts loaded successfully!");

    -- ==========================================================================
    -- 8. ПРИМЕНЕНИЕ НАСТРОЕК КАЧЕСТВА
    -- ==========================================================================
    ApplySysSpecSettings(); -- Настройки физики и AI в зависимости от sys_spec

    System:Log("$2==================================================");
    System:Log("$3Far Cry Cooperative Mod - Loaded!");
    System:Log("$2==================================================");
end

-- ==============================================================================
-- Функция ApplySysSpecSettings() - настройки качества физики и AI
-- Вызывается автоматически из Init()
-- ==============================================================================
function ApplySysSpecSettings()
    local sysspec = getglobal("sys_spec"); -- Получить переменную sys_spec (0-3)
    if (sysspec) then
        local quality = tonumber(sysspec);
        ApplyPhysicsQuality(quality); -- Применить качество физики
        ApplyAutomaticSettings(quality); -- Применить автоматические настройки
    end
end

-- ==============================================================================
-- Функция ApplyPhysicsQuality() - настройки качества физики
-- qual = 0 (Low), 1 (Medium), 2+ (High)
-- ==============================================================================
function ApplyPhysicsQuality(qual)
    if (qual >= 2) then
        -- HIGH QUALITY (sys_spec >= 2)
        setglobal("physics_quality", 2);
        setglobal("p_max_contacts", 150); -- Макс. контактов
        setglobal("p_max_MC_iters", 6000); -- Итерации Monte Carlo
        setglobal("p_max_MC_iters_hopeless", 6000);
        setglobal("p_max_LCPCG_iters", 5);
        setglobal("p_max_LCPCG_subiters", 70);
        setglobal("p_max_LCPCG_subiters_final", 180);
        setglobal("p_max_LCPCG_microiters", 14000);
        setglobal("p_max_LCPCG_microiters_final", 30000);
        setglobal("p_max_substeps", 5);
        setglobal("p_max_contact_gap", 0.01);
    elseif (qual == 1) then
        -- MEDIUM QUALITY (sys_spec = 1)
        setglobal("physics_quality", 1);
        setglobal("p_max_contacts", 90);
        setglobal("p_max_MC_iters", 4000);
        setglobal("p_max_MC_iters_hopeless", 4000);
        setglobal("p_max_LCPCG_iters", 4);
        setglobal("p_max_LCPCG_subiters", 50);
        setglobal("p_max_LCPCG_subiters_final", 130);
        setglobal("p_max_LCPCG_microiters", 10000);
        setglobal("p_max_LCPCG_microiters_final", 20000);
        setglobal("p_max_substeps", 4);
        setglobal("p_max_contact_gap", 0.01);
    else
        -- LOW QUALITY (sys_spec = 0)
        setglobal("physics_quality", 0);
        setglobal("p_max_contacts", 90);
        setglobal("p_max_MC_iters", 2800);
        setglobal("p_max_MC_iters_hopeless", 2800);
        setglobal("p_max_LCPCG_iters", 0);
        setglobal("p_max_LCPCG_subiters", 0);
        setglobal("p_max_LCPCG_subiters_final", 0);
        setglobal("p_max_substeps", 3);
        setglobal("p_max_contact_gap", 0.015);
    end
    System:Log("Physics quality settings set to: " .. qual);
end

-- ==============================================================================
-- Функция ApplyAutomaticSettings() - автоматические настройки AI и эффектов
-- qual = 0 (Low), 1 (Medium), 2 (High), 3+ (Very High)
-- ==============================================================================
function ApplyAutomaticSettings(qual)
    if (qual == 0) then
        -- LOW SPEC
        setglobal("ai_update_interval", 0.2); -- Интервал обновления AI (секунды)
        setglobal("w_underwaterbubbles", 0); -- Пузырьки под водой (выкл)
        setglobal("ai_max_vis_rays_per_frame", 50); -- Макс. лучей видимости AI за кадр
        System:Log("Automatic settings set to low spec...");
    elseif (qual == 1) then
        -- MEDIUM SPEC
        setglobal("ai_update_interval", 0.1);
        setglobal("w_underwaterbubbles", 1); -- Пузырьки под водой (вкл)
        setglobal("ai_max_vis_rays_per_frame", 100);
        System:Log("Automatic settings set to medium spec...");
    elseif (qual == 2) then
        -- HIGH SPEC
        setglobal("ai_update_interval", 0.1);
        setglobal("w_underwaterbubbles", 1);
        setglobal("ai_max_vis_rays_per_frame", 150);
        System:Log("Automatic settings set to high spec...");
    else
        -- VERY HIGH SPEC
        setglobal("ai_update_interval", 0.1);
        setglobal("w_underwaterbubbles", 1);
        setglobal("ai_max_vis_rays_per_frame", 300);
        System:Log("Automatic settings set to very high spec...");
    end
end

-- ==============================================================================
-- Функция Shutdown() - вызывается при выходе из игры
-- ==============================================================================
function Shutdown()
    Game:SaveConfiguration(); -- Сохранить конфигурацию (настройки)
    System:Log("Far Cry Cooperative Mod - Shutdown complete.");
end

-- ==============================================================================
-- Debug функции (для отладки)
-- ==============================================================================

-- Вывод информации об игроке в консоль
function DebugDumpPlayer(playerent)
    if not playerent then
        System:Log("  nil");
        return;
    end

    if playerent.type ~= "Player" then
        return;
    end

    local pos = playerent:GetPos();
    local angles = playerent:GetAngles();

    System:Log("{");
    System:Log("  pos=(" .. tostring(pos.x) .. "," .. tostring(pos.y) .. "," .. tostring(pos.z) .. ")");
    System:Log("  angles=(" .. tostring(angles.x) .. "," .. tostring(angles.y) .. "," .. tostring(angles.z) .. ")");
    System:Log("  id=" .. tostring(playerent.id));
    System:Log("  name=" .. tostring(playerent:GetName()));
    System:Log("  team=" .. tostring(Game:GetEntityTeam(playerent.id)));
    System:Log("  health=" .. tostring(playerent.cnt.health) .. "/" .. tostring(playerent.cnt.max_health));
    System:Log("  GetState()=" .. tostring(playerent:GetState()));
    System:Log("}");
end

-- Полный дамп всех игроков
function DebugDump()
    System:Log("-------------------------------------------------");
    System:Log("- DebugDump -------------------------------------");
    System:Log("-------------------------------------------------");

    System:Log("_localplayer=");
    DebugDumpPlayer(_localplayer);

    System:Log("-------------------------------------------------");
    local ents = System:GetEntities();
    for idx, ent in ents do
        if ent and ent.type == "Player" then
            System:Log("entity player=");
            DebugDumpPlayer(ent);
        end
    end

    System:Log("-------------------------------------------------");
    if Server then
        local slots = Server:GetServerSlotMap();
        for i, slot in slots do
            local ent = System:GetEntity(slot:GetPlayerId());
            System:Log("serverslot " .. tostring(i) .. " player=");
            DebugDumpPlayer(ent);
        end
    else
        System:Log("Server=nil");
    end

    System:Log("-------------------------------------------------");
    System:Log("g_GameType=" .. tostring(getglobal("g_GameType")));
    System:Log("GameRules=" .. tostring(getglobal("GameRules")));
    System:Log("ClientStuff=" .. tostring(getglobal("ClientStuff")));

    if getglobal("GameRules") then
        if getglobal("GameRules").GetState then
            System:Log("GameRules state=" .. tostring(getglobal("GameRules"):GetState()));
        else
            System:Log("GameRules:GetState() failed");
        end
    else
        System:Log("GameRules=nil");
    end
end

-- ==============================================================================
-- Функции профилей сервера (для выделенных серверов)
-- ==============================================================================

-- Запустить профиль сервера по имени
function SProfile_run(szName)
    if (SProfile_exists(szName)) then
        if (SProfile_load(szName)) then
            Game:LoadLevelMPServer(getglobal('gr_NextMap'));
            return 1;
        end
    end

    System:Log("\001failed to load profile '" .. szName .. "'.");
    return nil;
end

-- Загрузить профиль сервера
function SProfile_load(szName)
    if (Script:LoadScript('profiles/server/' .. tostring(szName) .. '_server.cfg', 1, 0)) then
        return 1;
    elseif (Script:LoadScript(tostring(szName), 1, 0)) then
        return 1;
    end

    System:Log("\001failed to load profile '" .. szName .. "'.");
    return nil;
end

-- Проверить существование профиля
function SProfile_exists(name)
    local fil = openfile('profiles/server/' .. tostring(name) .. '_server.cfg', "rb");

    if fil then
        closefile(fil);
        return 1;
    end

    fil = openfile(tostring(name), "rb");

    if fil then
        closefile(fil);
        return 1;
    end

    return nil;
end

-- ==============================================================================
-- Вспомогательные функции для COOP логирования
-- ==============================================================================

-- Логирование с префиксом COOP (цветное)
function CoopLog(message, color)
    color = color or "$5"; -- По умолчанию голубой
    msg = color .. "[COOP] $1" .. tostring(message);
    System:Log(msg);
    System:LogToConsole(msg);

    if Hud then
        Hud:AddMessage(msg, 6);
    end
end

-- Логирование ошибки COOP (красное)
function CoopError(message, color)
    color = color or "$4";
    msg = color .. "[COOP ERROR] $1" .. tostring(message);
    System:Log(msg);
    System:LogToConsole(msg);

    if Hud then
        Hud:AddMessage(msg, 10);
    end
end

-- Логирование предупреждения COOP (желтое)
function CoopWarning(message)
    System:Log("$4[COOP WARNING] " .. tostring(message));
end

-- Логирование успеха COOP (зелёное)
function CoopSuccess(message)
    System:Log("$2[COOP] " .. tostring(message));
end

-- ==============================================================================
-- КОНЕЦ ФАЙЛА
-- ==============================================================================
