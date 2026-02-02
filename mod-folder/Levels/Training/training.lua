Mission = {

    Briefing = 0,
    Objective1 = 0,
    Objective2 = 0
};

-- Список событий: ключ = имя события, значение = имя функции Mission
MissionsList = {
    -- Cutsequences
    ["UBISOFT_INTRO"] = "Event_UBISOFT_INTRO",

    -- Ingame Cinematics
    ["first_cutscene"] = "Event_first_cutscene",
    ["parrot_flyaway"] = "Event_parrot_flyaway",
    ["falldown"] = "Event_falldown",
    ["patrolboat_after_carrier"] = "Event_patrolboat_after_carrier",
    ["crowe_talk_and_walk_away"] = "Event_crowe_talk_and_walk_away",
    ["heli_with_val_taking_off"] = "Event_heli_with_val_taking_off",

    -- Ingame Cutsequences
    ["tower_fall"] = "Event_tower_fall",
    ["patrolboat_passby"] = "Event_patrolboat_passby",
    ["start_flyby"] = "Event_start_flyby",
    ["init_mission"] = "Event_init_mission",
    ["MissionFinished"] = "Event_MissionFinished",
    ["heli_down"] = "Event_heli_down",

    -- Mission Objectives
    ["1stmessage"] = "Event_1stmessage",
    ["help_key_for_compass"] = "Event_help_key_for_compass",
    ["help_objectiv_tab"] = "Event_help_objectiv_tab",
    ["12ndmessage"] = "Event_12ndmessage",
    ["2ndmessage"] = "Event_2ndmessage",
    ["3ndmessage"] = "Event_3ndmessage",
    ["34ndmessage"] = "Event_34ndmessage",
    ["4ndmessage"] = "Event_4ndmessage",

    ["Hint_radar_enable"] = "Event_Hint_radar_enable",
    ["Hint_Shooting_show_ammo_counter"] = "Event_Hint_Shooting_show_ammo_counter",
    ["hint_training_start"] = "Event_hint_training_start",
    ["Hint_Sneaking4_throw_the_rock"] = "Event_Hint_Sneaking4_throw_the_rock"
};

MissionsDoneList = {};

function Mission:OnInit()

end

function Mission:Event_start_coop_mission()
    Client:SendCommand("CSP");
end

function Mission:OnUpdate()
    if Game:IsClient() then
        return;
    end

    local i;
    local bFinished = 1;
    for i, objective in Mission do
        if (type(objective) ~= "function") then
            if (objective == 0) then
                bFinished = 0;
            else
            end
        end
    end
    if (bFinished == 1) then
        self.Finish();
    end
end

function Mission:OnCoopStart()
    if Game:IsServer() then
        Server:BroadcastCommand("RCP first_cutscene");
    elseif MissionsDoneList["first_cutscene"] then
        return;
    end

    Movie:PlaySequence("first_cutscene", 0);
end

--------------------------------------------------------------------------------------------------------

function Mission:Finish()
    if Game:IsServer() then
        return;
    end

end

--------------------------------------------------------------------------------------------------------
-- Cutsequences

function Mission:Event_UBISOFT_INTRO()
    if Game:IsServer() then
        Server:BroadcastCommand("RCP UBISOFT_INTRO");
    elseif MissionsDoneList["UBISOFT_INTRO"] then
        return;
    end
end

--------------------------------------------------------------------------------------------------------
-- Ingame Cinematics

function Mission:Event_parrot_flyaway()
    if Game:IsServer() then
        Server:BroadcastCommand("RCP parrot_flyaway");
    elseif MissionsDoneList["parrot_flyaway"] then
        return;
    end

    Movie:PlaySequence('parrot_flyaway');
end

function Mission:Event_falldown()
    if Game:IsServer() then
        Server:BroadcastCommand("RCP falldown");
    elseif MissionsDoneList["falldown"] then
        return;
    end

    Movie:PlaySequence('falldown');
end

function Mission:Event_patrolboat_after_carrier()
    if Game:IsServer() then
        Server:BroadcastCommand("RCP patrolboat_after_carrier");
    elseif MissionsDoneList["patrolboat_after_carrier"] then
        return;
    end

    Movie:PlaySequence('patrolboat_after_carrier');
end

function Mission:Event_crowe_talk_and_walk_away()
    if Game:IsServer() then
        Server:BroadcastCommand("RCP crowe_talk_and_walk_away");
    elseif MissionsDoneList["crowe_talk_and_walk_away"] then
        return;
    end

    Movie:PlaySequence('crowe_talk_and_walk_away');
end

function Mission:Event_heli_with_val_taking_off()
    if Game:IsServer() then
        Server:BroadcastCommand("RCP heli_with_val_taking_off");
    elseif MissionsDoneList["heli_with_val_taking_off"] then
        return;
    end

    Movie:PlaySequence('heli_with_val_taking_off');
end

----------------------------------------------------------------------------------------------------
-- Ingame misc

----------------------------------------------------------------------------------------------------
-- Ingame Cutsequences

function Mission:Event_tower_fall()
    if Game:IsServer() then
        Server:BroadcastCommand("RCP tower_fall");
    elseif MissionsDoneList["tower_fall"] then
        return;
    end

    Movie:PlaySequence('tower_fall');
end

function Mission:Event_patrolboat_passby()
    if Game:IsServer() then
        Server:BroadcastCommand("RCP patrolboat_passby");
    elseif MissionsDoneList["patrolboat_passby"] then
        return;
    end

    Movie:PlaySequence('patrolboat_passby');
end

function Mission:Event_start_flyby()
    if Game:IsServer() then
        Server:BroadcastCommand("RCP start_flyby");
    elseif MissionsDoneList["start_flyby"] then
        return;
    end

    Movie:PlaySequence('intro');
end

function Mission:Event_init_mission()
    if Game:IsServer() then
        return;
    end
end

function Mission:Event_MissionFinished()
    if Game:IsServer() then
        Server:BroadcastCommand("RCP MissionFinished");
    elseif MissionsDoneList["MissionFinished"] then
        return;
    end

    _localplayer.cnt:SavePlayerElements();
    Game:SendMessage('StartLevelFade Carrier');
end

function Mission:Event_heli_down()
    if Game:IsServer() then
        Server:BroadcastCommand("RCP heli_down");
    elseif MissionsDoneList["heli_down"] then
        return;
    end

    Movie:PlaySequence('heli_down');
end

--------------------------------------------------------------------------------------------------------
-- Ingame Messages (Mission Objectives)

function Mission:Event_1stmessage()
    if Game:IsServer() then
        Server:BroadcastCommand("RCP 1stmessage");
    elseif MissionsDoneList["1stmessage"] then
        return;
    end

    Hud.DisplayControl.bShowEnergyMeter = 1;
    Hud.DisplayControl.bShowRadar = 1;
    Hud.DisplayControl.bShowWeapons = 1;
    Hud.DisplayControl.bShowAmmo = 1;
    Hud.DisplayControl.bShowBreathOM = 1;
    Hud:AddMessage(Localize("NewObjective"), 12);
    Hud:PushObjective({}, Localize("SearchTheHutsFor"));
end

function Mission:Event_help_key_for_compass()
    Hud:AddMessage(Localize("YouNeedAKey"), 14);
    Hud:AddMessage(Localize("MaybeTheGuardHas"), 14);
end

function Mission:Event_help_objectiv_tab()
    Hud:AddMessage(Localize("HintToDisplayYou"), 12);
end

function Mission:Event_12ndmessage()
    Hud:AddMessage(Localize("NewObjective"), 17);
    Hud:PushObjective({}, Localize("GoToTheHutOnTheH"));
    Hud:CompleteObjective(Localize("SearchTheHutsFor"));
    Hud:SetRadarObjective("binoculars");

end

function Mission:Event_2ndmessage()
    if Game:IsServer() then
        Server:BroadcastCommand("RCP 2ndmessage");
    elseif MissionsDoneList["2ndmessage"] then
        return;
    end

    Hud:AddMessage(Localize("NewObjective"), 17);
    Hud:PushObjective({}, Localize("GoToTheCamp"));
    Hud:CompleteObjective(Localize("GoToTheHutOnTheH"));
    Hud:SetRadarObjective("camp");

end

function Mission:Event_3ndmessage()
    if Game:IsServer() then
        Server:BroadcastCommand("RCP 3ndmessage");
    elseif MissionsDoneList["3ndmessage"] then
        return;
    end

    Hud:AddMessage(Localize("NewObjective"), 17);
    Hud:PushObjective({}, Localize("StealAVehicle"));
    Hud:CompleteObjective(Localize("GoToTheCamp"));
    Hud:SetRadarObjective("vehicle");
end

function Mission:Event_34ndmessage()
    if Game:IsServer() then
        Server:BroadcastCommand("RCP 34ndmessage");
    elseif MissionsDoneList["34ndmessage"] then
        return;
    end

    Hud:AddMessage(Localize("NewObjective"), 17);
    Hud:PushObjective({}, Localize("GoToTheCarrier"));
    Hud:CompleteObjective(Localize("StealAVehicle"));
    Hud:SetRadarObjective("carrier");

end

function Mission:Event_4ndmessage()
    if Game:IsServer() then
        Server:BroadcastCommand("RCP 4ndmessage");
    elseif MissionsDoneList["4ndmessage"] then
        return;
    end

    Hud:CompleteObjective(Localize("GoToTheCarrier"));
    Hud:PushObjective({}, Localize("FindAWayInsideTh"));
    Hud:SetRadarObjective("hole");

end

--------------------------------------------------------------------------------------------------------
-- Ingame Messages (Traing Camp Hints)

function Mission:Event_Hint_Handgrenades()
    Hud:AddMessage(Localize("PressGToThrowGre"), 9);
    Hud:AddMessage(Localize("PressHToToggleGr"), 9);
end

function Mission:Event_Hint_Stamina()

    Hud:AddMessage(Localize("HolddowntheSPRIN"), 9);

end

function Mission:Event_Hint_change_grenades()

    Hud:AddMessage(Localize("PressHKeyToChang"), 19);
end

function Mission:Event_Hint_Stamina2()

    Hud.DisplayControl.bShowBreathOM = 1;
    Hud:AddMessage(Localize("NoticeYourStamin"), 9);
end

function Mission:Event_Hint_use_vehicles()
    Hud:AddMessage(Localize("PressFORWARDKeyD"), 12);
    Hud:AddMessage(Localize("PressF1KeyToChan"), 12);
    Hud:AddMessage(Localize("PressLEFTMOUSEBU"), 12);

end

function Mission:Event_Hint_use_humvee()

    Hud:AddMessage(Localize("PressRIGHTMOUSEB"), 12);
    Hud:AddMessage(Localize("PressLEFTMOUSEBX"), 12);

end

function Mission:Event_Hint_armor()
    Hud:AddMessage(Localize("TheOrangeArmorBa"), 9);

end

function Mission:Event_Hint_health()
    Hud:AddMessage(Localize("TheGreenHealthBa"), 9);

end

function Mission:Event_Hint_Fieldradio()
    Hud:AddMessage(Localize("HintDestroyTheFi"), 9);

end

function Mission:Event_Hint_Underwater()

    Hud:AddMessage(Localize("TheBreathOMeterS"), 15);
    Hud:AddMessage(Localize("underwaterWithou"), 15);

end

function Mission:Event_Hint_Crouch()

    Hud:AddMessage(Localize("HoldDownCTRLAndW"), 4);

end

function Mission:Event_Hint_Jump()

    Hud:AddMessage(Localize("PressSPACEKeyToJ"), 4);

end

function Mission:Event_Hint_Prone()
    Hud:AddMessage(Localize("PressVKeyToProne"), 3);

end

function Mission:Event_Hint_Prone_up()
    Hud:AddMessage(Localize("PressVKeyAgainTo"), 4);

end

function Mission:Event_Hint_Ladder()

    Hud:AddMessage(Localize("LookUpAndPressFo"), 7);
    -- call audio 'Let's get to the other side'

end

function Mission:Event_Hint_dead_end()
    --	self.audio = Sound:LoadSound("LANGUAGES/missiontalk/training/training_specific_B_1.wav");
    --	Sound:PlaySound(self.audio);

end

function Mission:Event_Hint_radar_enable()
    if Game:IsServer() then
        Server:BroadcastCommand("RCP Hint_radar_enable");
    elseif MissionsDoneList["Hint_radar_enable"] then
        return;
    end

    Hud.DisplayControl.bShowRadar = 1;
end

function Mission:Event_Hint_Pickup_Binocular()
    Hud:AddMessage(Localize("YouPickedUpTheBi"), 5);
    Hud:AddMessage(Localize("PressTheBINOCULA"), 5);
end

function Mission:Event_Hint_Usage_Flashlight()
    Hud:AddMessage(Localize("PressFLASHLIGHTK"), 5);

end

function Mission:Event_Hint_Usage_Binocular()

    Hud:AddMessage(Localize("ZoomInOutWithThe"), 15);
    Hud:AddMessage(Localize("PressRIGHTMOUSEB"), 15);
    Hud:AddMessage(Localize("andPressRIGHTMOU"), 15);

end

function Mission:Event_Hint_Shooting_Basic1()

    -- self.audio = Sound:LoadSound("LANGUAGES/missiontalk/training/Hint_Shooting_Basic1.wav");
    -- Sound:PlaySound(self.audio);

    -- Hud:AddMessage('Walk up to the pistol to pick it up',15);

end

function Mission:Event_Hint_Shooting_show_ammo_counter()
    if Game:IsServer() then
        Server:BroadcastCommand("RCP Hint_Shooting_show_ammo_counter");
    elseif MissionsDoneList["Hint_Shooting_show_ammo_counter"] then
        return;
    end

    Hud.DisplayControl.bShowAmmo = 1;
    Hud.DisplayControl.bShowWeapon = 1;
end

function Mission:Event_Hint_Shooting_Basic3_aim()

    --	Hud.DisplayControl.bShowBreathOM = 1;

    Hud:AddMessage(Localize("PressLeftMouseBu"), 19);
    Hud:AddMessage(Localize("HoldDownTheRight"), 19);
    Hud:AddMessage(Localize("PressRToReload"), 19);

end

function Mission:Event_Hint_Shooting_MountedWeapon()

    -- audio 'Ohh thats my favorite part, that a mounted vulcan minigun, have some fun'

    -- self.audio = Sound:LoadSound("LANGUAGES/missiontalk/training/Hint_Shooting_MountedWeapon.wav");
    -- Sound:PlaySound(self.audio);

    Hud:AddMessage(Localize("GoToTheMountedMa"), 9);

end

function Mission:Event_Hint_Shooting_Aim_mode()
    Hud:AddMessage(Localize("HoldDownTheRIGHT"), 9);
    Hud:AddMessage(Localize("thisWillAllowYou"), 9);

end

function Mission:Event_Hint_Shooting_Firemodes()
    Hud:AddMessage(Localize("PressXToSwitchTo"), 19);

end

function Mission:Event_Hint_Shooting_Reload()
    Hud:AddMessage(Localize("PressTheRELOADKe"), 9);

end

function Mission:Event_Hint_wow_scene()
    --	Hud:AddMessage('Jack: Wow!!!',9);

end

function Mission:Event_Hint_Shooting_Reload_and_pickup_ammo()
    Hud:AddMessage(Localize("PressTheRELOADKe"), 19);
    Hud:AddMessage(Localize("bulletsGoToTheAm"), 19);

end

function Mission:Event_hint_training_start()
    if Game:IsServer() then
        Server:BroadcastCommand("RCP hint_training_start");
    elseif MissionsDoneList["hint_training_start"] then
        return;
    end

    Hud.DisplayControl.bShowEnergyMeter = 1;
    Hud.DisplayControl.bShowRadar = 1;
    Hud.DisplayControl.bShowWeapons = 0;
    Hud.DisplayControl.bShowAmmo = 0;
    Hud.DisplayControl.bShowBreathOM = 1;

end

function Mission:Event_hint_mouse_movement()
    Hud:AddMessage(Localize("UseYourMouseToLo"), 6);

end

function Mission:Event_hint_keys_movement()
    Hud:AddMessage(Localize("PressWToMoveForw"), 12);
    Hud:AddMessage(Localize("PressSToMoveBack"), 12);

end

function Mission:Event_hint_keys2_movement()
    Hud:AddMessage(Localize("PressAAndDToStra"), 6);

end

function Mission:Event_hint_checkpoints()
    Hud:AddMessage(Localize("TheGameSavesChec"), 8);
    Hud:AddMessage(Localize("respawnAtTheseCh"), 8);

end

function Mission:Event_Hint_Sneaking1_around_corner()
    Hud:AddMessage(Localize("UseQAndEKeysToLe "), 9);

end

function Mission:Event_Hint_Sneaking1_around_corner2()
    Hud:AddMessage(Localize("HoldDownCTRLAndW"), 9);

end

function Mission:Event_Hint_need_weapon()
    Hud:AddMessage(Localize("YouMustSearchFor"), 15);
end

function Mission:Event_Hint_Sneaking3_som()
    Hud:AddMessage(Localize("NoticeTheStealth"), 15);
end

function Mission:Event_Hint_Sneaking4_throw_the_rock()
    if Game:IsServer() then
        Server:BroadcastCommand("RCP hint_training_start");
    elseif MissionsDoneList["hint_training_start"] then
        return;
    end

    Hud.DisplayControl.bShowWeapons = 1;
end

function Mission:Event_Hint_machete()

    Hud:AddMessage(Localize("Press2ToSwitchYo"), 5);
end

function Mission:Event_Hint_driving_3rdpersonview()
    Hud:AddMessage(Localize("TipPressRIGHTMOU"), 5);
end

function Mission:Event_Hint_open_doors()
    Hud:AddMessage(Localize("PressTheUSEKeyDe"), 5);
end

function Mission:Event_Story_Info_Destroyed_Islanders_Hut()

end

