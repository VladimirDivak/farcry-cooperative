-- Far Cry Cooperative Mod - Development Configuration
-- Автоматически загружается при запуске с -DEVMODE
-- ==============================================================================
-- НАСТРОЙКИ ЛОГИРОВАНИЯ
-- ==============================================================================
-- ВАЖНО: Эти переменные включают вывод сообщений в консоль
log_Verbosity = 5; -- Уровень детализации консоли (0-5, рекомендуется 3-5)
log_FileVerbosity = 2; -- Уровень детализации файлов логов (0-5)

-- ==============================================================================
-- НАСТРОЙКИ HUD
-- ==============================================================================
cl_display_hud = 1; -- Показывать HUD (1 = да, 0 = нет)

-- ==============================================================================
-- ГОРЯЧИЕ КЛАВИШИ ДЛЯ ОТЛАДКИ
-- ==============================================================================
-- F11 - Информация о AI (дебаг)
Input:BindCommandToKey("#ToggleAIInfo()", "f11", 1);

-- F4 - Режим полёта (designer mode)
Input:BindCommandToKey("#ToggleNewDesignerMode(10,15,1)", "f4", 1);

-- Backspace - Режим бога (бессмертие)
Input:BindCommandToKey("#ToggleGodMode()", "backspace", 1);

-- P - Дать патроны
Input:BindCommandToKey("#MoreAmmo()", "p", 1);

-- F2 - Телепорт к следующей точке спавна
Input:BindCommandToKey("#GotoNextSpawnpoint()", "f2", 1);

-- F9/F10 - Сохранить/загрузить позицию
Input:BindAction("SAVEPOS", "f9", "default");
Input:BindAction("LOADPOS", "f10", "default");

-- ==============================================================================
-- ФУНКЦИИ ОТЛАДКИ
-- ==============================================================================

-- Включить/выключить информацию AI
function ToggleAIInfo()
    if (not aiinfo) then
        aiinfo = 1;
    else
        aiinfo = 1 - aiinfo;
    end

    if (aiinfo == 1) then
        ai_debugdraw = 1;
        ai_drawplayernode = 1;
        ai_area_info = 1;
        System:Log("$2AI Debug Info: $3ON");
    else
        ai_debugdraw = 0;
        ai_drawplayernode = 0;
        ai_area_info = 0;
        System:Log("$2AI Debug Info: $4OFF");
    end
end

-- Режим бога (бессмертие)
function ToggleGodMode()
    if (god ~= 1) then
        god = 1;
        System:Log("$3INVULNERABLE!");
    else
        god = nil;
        System:Log("$4VULNERABLE!");
    end
end

-- Режим полёта для дизайнеров
function ToggleNewDesignerMode(speedwalk, speedrun, withcollide)
    if (SuperDesignerMode_Save1 ~= nil or speedwalk == nil) then
        System:Log("$2Designer fly mode $4OFF");

        p_speed_walk = SuperDesignerMode_Save1;
        p_speed_run = SuperDesignerMode_Save2;
        _localplayer.DynProp.gravity = SuperDesignerMode_Save3;
        _localplayer.DynProp.inertia = SuperDesignerMode_Save4;
        _localplayer.DynProp.swimming_gravity = SuperDesignerMode_Save5;
        _localplayer.DynProp.swimming_inertia = SuperDesignerMode_Save6;
        _localplayer.DynProp.air_control = SuperDesignerMode_Save7;
        _localplayer.cnt:SetDynamicsProperties(_localplayer.DynProp);
        SuperDesignerMode_Save1 = nil;

        _localplayer:ActivatePhysics(1);
    else
        if (withcollide == 0) then
            System:Log("$2Designer fly mode $3ON $2(noclip)");
        else
            System:Log("$2Designer fly mode $3ON");
        end

        SuperDesignerMode_Save1 = p_speed_walk;
        SuperDesignerMode_Save2 = p_speed_run;
        SuperDesignerMode_Save3 = _localplayer.DynProp.gravity;
        SuperDesignerMode_Save4 = _localplayer.DynProp.inertia;
        SuperDesignerMode_Save5 = _localplayer.DynProp.swimming_gravity;
        SuperDesignerMode_Save6 = _localplayer.DynProp.swimming_inertia;
        SuperDesignerMode_Save7 = _localplayer.DynProp.air_control;

        p_speed_walk = speedwalk;
        p_speed_run = speedrun;
        _localplayer.DynProp.gravity = 0.0;
        _localplayer.DynProp.inertia = 0.0;
        _localplayer.DynProp.swimming_gravity = 0.0;
        _localplayer.DynProp.swimming_inertia = 0.0;
        _localplayer.DynProp.air_control = 1.0;
        _localplayer.cnt:SetDynamicsProperties(_localplayer.DynProp);

        _localplayer:ActivatePhysics(withcollide);
    end
end

-- Телепорт к следующей точке спавна
function GotoNextSpawnpoint()
    System:Log("$3[NEXT]: next spawn point");

    local pt = Server:GetNextRespawnPoint();

    if (not pt) then
        pt = Server:GetFirstRespawnPoint();
    end

    if (pt) then
        _localplayer:SetPos(pt);
        _localplayer:SetAngles({
            x = pt.xA,
            y = pt.yA,
            z = pt.zA
        });
    end
end

-- Дать патроны
function MoreAmmo()
    if _localplayer then
        _localplayer.cnt.ammo = 999;
        System:Log("$2[CHEAT]: Give 999 ammo");
    else
        System:Log("$4[CHEAT]: no player");
    end
end

-- ==============================================================================
-- ЛОГИРОВАНИЕ СТАРТА
-- ==============================================================================
System:Log("$2==================================================");
System:Log("$3DevGame.lua loaded - Development mode active");
System:Log("$2Log Verbosity set to: $3" .. log_Verbosity);
System:Log("$2==================================================");
