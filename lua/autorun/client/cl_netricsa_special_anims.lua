-- netricsa_special_anims.lua
SPECIAL_ANIMATIONS = {
    -- Native Walk: Ugh-Zan III Classic/Xbox (22); Ugh-Zy candidates (9).
    ["npc_vj_ssc_devil"] = { sequence = "Walk", fallback = "Idle", ughWalk = true },
    ["npc_vj_ss_xbox_devil"] = { sequence = "Walk", fallback = "Idle", ughWalk = true },
    ["npc_vj_ssc_ughzy"] = { sequence = "Walk", fallback = "Idle", ughWalk = true },
    ["npc_vj_sscr_ughzy"] = { sequence = "Walk", fallback = "Idle", ughWalk = true },
    ["npc_vj_sscr_xbox_ughzy"] = { sequence = "Walk", fallback = "Idle", ughWalk = true },

    -- Basic Swords Ghoul is a stock player model with HL2MP activities, not
    -- the generic ACT_WALK/ACT_RUN sequence IDs used for ordinary NPCs.
    ["npc_bs_ghoul"] = {
        sequence = "walk_all",
        fallback = "idle_all_scared",
        allowZero = true
    },
    -- Before's blue soldier uses the same native HECU walk1, at sequence 0.
    -- Its ACT_FLY is a rappelling sequence, not appropriate for this viewer.
    ["npc_vj_hlrbfr_blue_soldier"] = {
        sequence = "walk1",
        fallback = "run",
        allowZero = true
    },
    -- HECU Marine models: native walk1 (LD index 0, HD index 1), run fallback.
    ["npc_vj_halflife1hecuhd"] = {
        sequence = "walk1",
        fallback = "run",
        allowZero = true
    },
    ["npc_vj_halflife1hecuhdsource"] = {
        sequence = "walk1",
        fallback = "run",
        allowZero = true
    },
    ["npc_vj_halflife1hecu"] = {
        sequence = "walk1",
        fallback = "run",
        allowZero = true
    },
    -- Conscript uses the separate native walk_new sequence.
    ["npc_vj_hlbmm_conscript"] = {
        sequence = "walk_new",
        fallback = "run",
        allowZero = true
    },
    ["npc_vj_ssc_grunt"] = {
        sequence = "Idle_Patrol", 
        fallback = "Idle"          
    },
        ["npc_vj_ssc_blue_grunt"] = {
        sequence = "Idle_Patrol", 
        fallback = "Idle"   
    },
        ["npc_vj_ssc_frost_grunt"] = {
        sequence = "Idle_Patrol", 
        fallback = "Idle"   
    },
        ["npc_vj_ssc_grunt_commander"] = {
        sequence = "Idle_Patrol", 
        fallback = "Idle"   
    },
            ["npc_vj_ssc_grunt_improved"] = {
        sequence = "Idle_Patrol", 
        fallback = "Idle"   
    },
                ["npc_vj_ssc_rotten_grunt"] = {
        sequence = "Idle_Patrol", 
        fallback = "Idle"   
    },
                ["npc_vj_ssc_custom_grunt_improved"] = {
        sequence = "Idle_Patrol", 
        fallback = "Idle"   
    },
        ["npc_vj_ssc_headman_bomberman_test1"] = {
        sequence = "Computer", 
        fallback = "Idle"   
    },
        ["npc_vj_ssc_headman_firecracker_test1"] = {
        sequence = "Computer", 
        fallback = "Idle"   
    },
            ["npc_vj_ssc_headman_kamikaze_test1"] = {
        sequence = "Computer", 
        fallback = "Idle"   
    },
            ["npc_vj_ssc_headman_rocketeer_test1"] = {
        sequence = "Computer", 
        fallback = "Idle"   
    },
            ["npc_vj_ssc_gizmo"] = {
        sequence = "Idle", 
        fallback = "Idle"   
    },
            ["npc_vj_ssc_gizmo_swamp"] = {
        sequence = "Idle", 
        fallback = "Idle"   
    },
                ["npc_vj_ssc_gizmo_big"] = {
        sequence = "Computer", 
        fallback = "Idle"   
    },
                ["npc_vj_ssc_gizmo_early"] = {
        sequence = "Idle", 
        fallback = "Idle"   
    },
                    ["npc_vj_ssc_gizmo_spawner"] = {
        sequence = "Idle", 
        fallback = "Idle"   
    },
                        ["npc_vj_sscr_gizmo_spawner"] = {
        sequence = "Idle", 
        fallback = "Idle"   
    },
                    ["npc_vj_ssc_gizmo_big_secret"] = {
        sequence = "Idle", 
        fallback = "Idle"   
    },
                        ["npc_vj_ssc_elementaloil"] = {
        sequence = "Walkcomputer", 
        fallback = "Idle"   
    },
                            ["npc_vj_ssc_elementallava_big"] = {
        sequence = "Walkcomputer", 
        fallback = "Idle"   
    },
                            ["npc_vj_ssc_elementallava_large"] = {
        sequence = "Walkcomputer", 
        fallback = "Idle"   
    },
                            ["npc_vj_ssc_elementallava_small"] = {
        sequence = "Walkcomputer", 
        fallback = "Idle"   
    },
                                ["npc_vj_ssc_elementallava_small_spawn"] = {
        sequence = "Walkcomputer", 
        fallback = "Idle"   
    },
                                    ["npc_vj_ssc_elementallava_big_spawn"] = {
        sequence = "Walkcomputer", 
        fallback = "Idle"   
    },
                                ["npc_vj_ssc_headman_kamikaze_small"] = {
        sequence = "Kamikaze_attack", 
        fallback = "Idle"   
    },
                                ["npc_vj_ssc_headman_femikaze"] = {
        sequence = "Kamikaze_attack", 
        fallback = "Idle"    
    },
                                    ["npc_vj_ssc_headman_kamikaze"] = {
        sequence = "Kamikaze_attack", 
        fallback = "Idle"    
    },
                                    ["npc_vj_ssc_custom_kolivan"] = {
        sequence = "computer", 
        fallback = "Idle"   
    },

                                        ["npc_vj_ssc_kolivan"] = {
        sequence = "computer", 
        fallback = "Idle"   
    },
                                    ["npc_vj_ssc_guffy"] = {
        sequence = "Idle", 
        fallback = "Idle"   
    },

                                    ["npc_vj_ssc_beast_early"] = {
        sequence = "Idle_early", 
        fallback = "Idle"   
    },
                                        ["npc_vj_ssc_beast_huge_early"] = {
        sequence = "Idle_early", 
        fallback = "Idle"   
    },
                                        ["npc_vj_ssc_beast_big_early"] = {
        sequence = "Idle_early", 
        fallback = "Idle"   
    },
                                        ["npc_vj_ssc_beastelectric"] = {
        sequence = "Idlecomputer", 
        fallback = "Idle"   
    },
    
                                            ["npc_vj_ssc_beast"] = {
        sequence = "Idlecomputer", 
        fallback = "Idle"   
    },
                                        ["npc_vj_ssc_beast_small"] = {
        sequence = "Idlecomputer", 
        fallback = "Idle"   
    },
                                        ["npc_vj_ssc_beast_smallest"] = {
        sequence = "Idlecomputer", 
        fallback = "Idle"   
    },
                                                ["npc_vj_ssc_xmas_red_beast"] = {
        sequence = "Idlecomputer", 
        fallback = "Idle"   
    },

                                            ["npc_vj_ssc_beast_medium"] = {
        sequence = "Idlecomputer", 
        fallback = "Idle"   
    },
                                            ["npc_vj_ssc_beast_huge"] = {
        sequence = "Idlecomputer", 
        fallback = "Idle"   
    },
                                            ["npc_vj_ssc_beast_big"] = {
        sequence = "Idlecomputer", 
        fallback = "Idle"   
    },
                                                ["npc_vj_ssc_cannonrotating"] = {
        sequence = "Fire", 
        fallback = "Idle"   
    },


                                                ["npc_vj_ssc_fish_early"] = {
        sequence = "Idle", 
        fallback = "Idle"   
    },

                                                ["npc_vj_ssc_fish_big"] = {
        sequence = "Idle", 
        fallback = "Idle"   
    },

                                                    ["npc_vj_ssc_fish_small"] = {
        sequence = "Idle", 
        fallback = "Idle"   
    },
                                                        ["npc_vj_ssc_fish"] = {
        sequence = "Idle", 
        fallback = "Idle"   
    },
                                                            ["npc_vj_ssc_chainsawfreak"] = {
        sequence = "Idle", 
        fallback = "Idle"   
    },
                                                                ["npc_vj_ssc_chainsawfreakw"] = {
        sequence = "Idle", 
        fallback = "Idle"   
    },
                                                                ["npc_vj_ssc_chainsawfreak_small"] = {
        sequence = "Idle", 
        fallback = "Idle"   
    },

                                                                    ["npc_vj_ssc_demon_small"] = {
        sequence = "Idle", 
        fallback = "Idle"   
    },
                                                            ["npc_vj_ssc_custom_demon_statue"] = {
        sequence = "Idle", 
        fallback = "Idle"   
    },
                                                                ["npc_vj_ssc_demon"] = {
        sequence = "Idle", 
        fallback = "Idle"   
    },
                                                                ["npc_vj_ssc_demon_storm"] = {
        sequence = "Idle", 
        fallback = "Idle"   
    },
                                                                    ["npc_vj_ssc_demon_cannonball"] = {
        sequence = "Idle", 
        fallback = "Idle"   
    },

                                                                    ["npc_vj_ssc_demon_khnum"] = {
        sequence = "Idle", 
        fallback = "Idle"   
    },
                                                                        ["npc_vj_ssc_custom_headman_chainsawer"] = {
        sequence = "Kamikaze_attack2", 
        fallback = "Idle"   
    },

                                                                            ["npc_vj_ssc_headman_chainsawer"] = {
        sequence = "Kamikaze_attack2", 
        fallback = "Idle"   
    },
                                                                            ["npc_vj_tti_fish"] = {
        sequence = "crazyfishr", 
        fallback = "Idle"   
    },
                                                                                ["npc_vj_dragonguard"] = {
        sequence = "pose_standing_02", 
        fallback = "Idle"   
    },
                                                                                    ["npc_vj_imperial"] = {
        sequence = "pose_standing_02", 
        fallback = "Idle"   
    },
                                                                                    ["npc_vj_ob_guard"] = {
        sequence = "pose_standing_02", 
        fallback = "Idle"   
    },
                                                                                    ["npc_vj_palaceguardq"] = {
        sequence = "pose_standing_02", 
        fallback = "Idle"   
    },
                                                                                    ["npc_vj_palaceguard"] = {
        sequence = "pose_standing_02", 
        fallback = "Idle"   
    },
                                                                                        ["npc_vj_royalguard"] = {
        sequence = "pose_standing_02", 
        fallback = "Idle"   
    },
                                                                                ["npc_vj_tti_skeleton"] = {
        sequence = "skleton", 
        fallback = "Idle"   
    },
                                                                                    ["npc_vj_proxy"] = {
        sequence = "standaim_gren_frag1", 
        fallback = "Idle"   
    },

                                                                                        ["npc_vj_test_player"] = {
        sequence = "idle_all_scared", 
        fallback = "Idle"   
    },
                                                                                            ["npc_drg_testhuman"] = {
        sequence = "idle_all_scared", 
        fallback = "Idle"   
    },
                                                                                            ["npc_drg_testnextbot"] = {
        sequence = "walk_fist", 
        fallback = "Idle"   
    },  
                                                                                             ["npc_zeno_bugbird"] = {
        sequence = "walk_all", 
        fallback = "Idle"   
    },
                                                                                        ["npc_desert_worm"] = {
        sequence = "walk", 
        fallback = "Idle"   

    },
                                                                                            ["npc_vj_ssc_spaceship"] = {
        sequence = "open", 
        fallback = "Idle"   

    },
                                                                                                ["npc_vj_ssc_custom_spaceship"] = {
        sequence = "open", 
        fallback = "Idle"   

    },
                                                                                                    ["npc_vj_skyrim_lurker"] = {
        sequence = "idle01", 
        fallback = "Idle"   

    },

                                                                                        ["npc_vj_kate"] = {
        sequence = "standaim_gren_frag1", 
        fallback = "Idle"   
    },
                                                                                            ["npc_vj_ssc_mancubus"] = {
        sequence = "Idle", 
        fallback = "Idle"   
        
    },
                                                                                                    ["npc_vj_ssc_mancubus_retro_scrapjack"] = {
        sequence = "Idle", 
        fallback = "Idle"   
        
    },
                                                                                                        ["npc_vj_ssc_mancubus_behemoth"] = {
        sequence = "Idle", 
        fallback = "Idle"   
        
    },
                                                                                                            ["npc_vj_ss2_dropship_mental"] = {
        sequence = "doors_opening", 
        fallback = "Idle"   
        
    },

                                                                                                                ["npc_vj_ss2_fido"] = {
        sequence = "run", 
        fallback = "Idle"   
        
    },
                                                                                                                    ["npc_vj_ss2_witch"] = {
        sequence = "fire", 
        fallback = "Idle"   
        
    },
                                                                                                                        ["npc_vj_ss2_jackoverse_witch_meme"] = {
        sequence = "fire", 
        fallback = "Idle"   
        
    },
                                                                                                            ["npc_vj_ssc_mancubus_daedabus"] = {
        sequence = "Idle", 
        fallback = "Idle"   
        
    },
                                                                                                                ["npc_vj_hlrdp_hgrunt"] = {
        sequence = "walk1", 
        fallback = "Idle"   
        
    },
                                                                                                                    ["resort_purevessel"] = {
        sequence = "Idle", 
        fallback = "Idle"   
        
    },
                                                                                                                        ["npc_vj_rocket_raider"] = {
        sequence = "Walk_fist", 
        fallback = "Idle"   
        
    },
                                                                                                                            ["npc_vj_automaton_trooper"] = {
        sequence = "Walk_fist", 
        fallback = "Idle"   
        
    },
                                                                                                                            ["npc_vj_ss2_transformer"] = {
        sequence = "Walk", 
        fallback = "Idle"   
        
    },
                                                                                                                                ["npc_vj_ss_slick"] = {
        sequence = "Run", 
        fallback = "Idle"   
        
    },
                                                                                                                                    ["npc_vj_ss2_chicken_ninja"] = {
        sequence = "ninjachicken_runsword", 
        fallback = "Idle"   
        
    },
                                                                                                                                        ["npc_vj_as_buzzer_beta"] = {
        sequence = "run", 
        fallback = "Idle"   
        
    },
                                                                                                                                            ["npc_vj_ss2_scifi_commander"] = {
        sequence = "run", 
        fallback = "Idle"   
        
    },
                                                                                                                                                ["npc_vj_ss2_footballer"] = {
        sequence = "loadingscreen", 
        fallback = "Idle"   
        
    },
                                                                                                                                                    ["npc_vj_ss2_scorp"] = {
        sequence = "loadingscreen", 
        fallback = "Idle"   
        
    },
                                                                                                                                                        ["npc_vj_ss2_scorp_big"] = {
        sequence = "loadingscreen", 
        fallback = "Idle"   
        
    },
                                        ["npc_vj_ssc_headman_kamikaze_arch"] = {
        sequence = "Kamikaze_attack", 
        fallback = "Idle"    
    },
                                            ["npc_vj_ssc_headman_kamikaze_arabian"] = {
        sequence = "Kamikaze_attack", 
        fallback = "Idle"    
    },
                                                ["npc_vj_turok_kein_solder_heavy"] = {
        sequence = "idle_all_angry", 
        fallback = "Idle"    
    },
                                                    ["npc_vj_turok_kein_solder_officer"] = {
        sequence = "idle_all_angry", 
        fallback = "Idle"    
    },
                                                    ["npc_vj_turok_kein_solder_plasma_rifle"] = {
        sequence = "idle_all_angry", 
        fallback = "Idle"    
    },
                                                    ["npc_vj_turok_kein_solder_rpg"] = {
        sequence = "idle_all_angry", 
        fallback = "Idle"    
    },
                                                    ["npc_vj_turok_kein_solder_shotgun"] = {
        sequence = "idle_all_angry", 
        fallback = "Idle"    
    },
                                                        ["npc_vj_turok_kein_solder_smg"] = {
        sequence = "idle_all_angry", 
        fallback = "Idle"    
    },
                                                        ["npc_vj_mer_scarycrow"] = {
        sequence = "look_around", 
        fallback = "Idle"    
    },
                                                            ["npc_vj_turok_kein_solder_sniper"] = {
        sequence = "idle_all_angry", 
        fallback = "Idle"    
    },
                                                            ["npc_cyclop"] = {
        sequence = "idle", 
        fallback = "Idle"    
    },
                                                                ["npc_vj_ss2_jackoverse_robo_cyborg"] = {
        sequence = "walk_eyelookaround", 
        fallback = "Idle"    
    },
                                                                    ["npc_vj_ss2_jackoverse_longju_ironclad"] = {
        sequence = "idle_angry", 
        fallback = "Idle"    
    },
                                                                        ["npc_vj_sscr_walker_artillery"] = {
        sequence = "walkbig", 
        fallback = "Idle"    
    },
                                                                        ["npc_vj_ssc_walker_female"] = {
        sequence = "walkbig", 
        fallback = "Idle"    
    },
                                                                        ["npc_vj_ssc_walker_big"] = {
        sequence = "walkbig", 
        fallback = "Idle"    
    },
                                                                            ["npc_vj_ssc_walker_orange"] = {
        sequence = "walkbig", 
        fallback = "Idle"    
    },
                                                                                                                                                            ["npc_vj_ss2_harpy"] = {
        sequence = "loadingscreen", 
        fallback = "Idle"   
        
    },
    
    SPECIAL_BODYGROUPS = {
    ["npc_vj_ss2_turret_machinegun"] = {
        { group = 1, value = 0 } -- 2-й bodygroup (Rotate Mechanism) установить в 1
    },
    -- Можно добавить другие NPC по аналогии
}

}

concommand.Add("netricsa_debug_anims", function(ply, cmd, args)
    local npcClass = args[1] or "npc_vj_ssc_grunt"
    
    for _, ent in ipairs(ents.FindByClass(npcClass)) do
        if IsValid(ent) then
            print("=== Анимации для " .. npcClass .. " ===")
            local sequenceCount = ent:GetSequenceCount() or 0
            for i = 0, sequenceCount - 1 do
                local seqName = ent:GetSequenceName(i)
                print(i .. ": " .. seqName)
            end
            break
        end
    end
end)

