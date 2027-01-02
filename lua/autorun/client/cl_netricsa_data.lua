if CLIENT then
    -- ============================================================
    -- 1. ГЛОБАЛЬНЫЕ ПЕРЕМЕННЫЕ
    -- ============================================================
    NetricsaData = NetricsaData or {}
    -- Display-only native geometry for the procedural Gravivex world-model placeholders.
    local gravivexPreviewModels = {
        gravivex_collider = "models/netricsa/gravivex/collider.mdl",
        gravivex_horizon = "models/netricsa/gravivex/horizon.mdl",
        gravivex_rebound = "models/netricsa/gravivex/rebound.mdl",
        gravivex_shockfront = "models/netricsa/gravivex/shockfront.mdl",
        gravivex_stakeout = "models/netricsa/gravivex/stakeout.mdl",
        gravivex_updraft = "models/netricsa/gravivex/updraft.mdl",
    }
    function NetricsaData.WeaponPreviewModel(class, original)
        local preview = gravivexPreviewModels[class]
        if preview and file.Exists(preview, "GAME") and util.IsValidModel(preview) then return preview end
        return original
    end
    -- Archived, per-player userinfo. Keep the public database API loaded even when disabled.
    CreateClientConVar("netricsa_enabled", "1", true, true, "Enable NETRICSA interface and discovery")
    function NetricsaIsEnabled()
        local cv = GetConVar("netricsa_enabled")
        return not cv or cv:GetBool()
    end
    
    NetricsaData.PROGRESS_FILE = "netricsa_progress.json"
    NetricsaData.BACKUP_FILE = "netricsa_progress_backup.json"
    NetricsaData.CONTINUE_FILE = "netricsa_continue_campaign.flag"
    NetricsaData.EXIT_TIME_FILE = "netricsa_exit_time.txt"

    stats_kills = 0
    stats_totalEnemies = 0
    stats_startTime = 0
    stats_maxEnemies = 0
    stats_secrets = 0
    stats_secrets_total = 0
    stats_total_score = 0

    -- ============================================================
    -- 2. ФУНКЦИИ РАБОТЫ С ВРЕМЕНЕМ (ДОБАВИТЬ!)
    -- ============================================================
    local function SaveExitTime()
        local exitTime = os.time()
        file.Write(NetricsaData.EXIT_TIME_FILE, tostring(exitTime))
        print("[Netricsa] Saved exit time: " .. exitTime)
    end

    local function LoadExitTime()
        if file.Exists(NetricsaData.EXIT_TIME_FILE, "DATA") then
            local raw = file.Read(NetricsaData.EXIT_TIME_FILE, "DATA")
            if raw then
                local time = tonumber(raw)
                if time then
                    print("[Netricsa] Loaded exit time: " .. time)
                    return time
                end
            end
        end
        print("[Netricsa] No exit time file found")
        return 0
    end

    -- ============================================================
    -- 3. АЛИАСЫ NPC
    -- ============================================================
    NetricsaData.NPC_ALIASES = {
        ["npc_vj_ssc_eyeman_female"] = "npc_vj_ssc_eyeman_female",
        ["npc_vj_ssc_eyeman_female_flying"] = "npc_vj_ssc_eyeman_female",
        ["npc_vj_ssc_eyeman_female_flying_and_invisible"] = "npc_vj_ssc_eyeman_female",
        ["npc_vj_ssc_eyeman_female_invisible"] = "npc_vj_ssc_eyeman_female",
        ["npc_vj_ssc_eyeman_male"] = "npc_vj_ssc_eyeman_male",
        ["npc_vj_ssc_eyeman_male_flying"] = "npc_vj_ssc_eyeman_male",
        ["npc_vj_ssc_eyeman_male_flying_and_invisible"] = "npc_vj_ssc_eyeman_male",
        ["npc_vj_ssc_eyeman_male_invisible"] = "npc_vj_ssc_eyeman_male",
        ["npc_vj_ssc_eyeman_lava"] = "npc_vj_ssc_eyeman_lava",
        ["npc_vj_ssc_eyeman_lava_flying"] = "npc_vj_ssc_eyeman_lava",
        ["npc_vj_ssc_eyeman_lava_flying_and_invisible"] = "npc_vj_ssc_eyeman_lava",
        ["npc_vj_ssc_eyeman_lava_invisible"] = "npc_vj_ssc_eyeman_lava",
        ["npc_vj_ssc_eyeman_tropic_male"] = "npc_vj_ssc_eyeman_tropic_male",
        ["npc_vj_ssc_eyeman_tropic_male_flying"] = "npc_vj_ssc_eyeman_tropic_male",
        ["npc_vj_ssc_eyeman_tropic_male_flying_and_invisible"] = "npc_vj_ssc_eyeman_tropic_male",
        ["npc_vj_ssc_eyeman_tropic_male_invisible"] = "npc_vj_ssc_eyeman_tropic_male",
        ["npc_vj_ssc_eyeman_tropic_female"] = "npc_vj_ssc_eyeman_tropic_female",
        ["npc_vj_ssc_eyeman_tropic_female_flying"] = "npc_vj_ssc_eyeman_tropic_female",
        ["npc_vj_ssc_eyeman_tropic_female_flying_and_invisible"] = "npc_vj_ssc_eyeman_tropic_female",
        ["npc_vj_ssc_eyeman_tropic_female_invisible"] = "npc_vj_ssc_eyeman_tropic_female",
        ["npc_vj_ssc_eyeman_shaman_female"] = "npc_vj_ssc_eyeman_shaman_female",
        ["npc_vj_ssc_eyeman_shaman_female_flying"] = "npc_vj_ssc_eyeman_shaman_female",
        ["npc_vj_ssc_eyeman_shaman_female_flying_and_invisible"] = "npc_vj_ssc_eyeman_shaman_female",
        ["npc_vj_ssc_eyeman_shaman_female_invisible"] = "npc_vj_ssc_eyeman_shaman_female",
        ["npc_vj_ssc_eyeman_primitive_male"] = "npc_vj_ssc_eyeman_primitive_male",
        ["npc_vj_ssc_eyeman_primitive_male_flying"] = "npc_vj_ssc_eyeman_primitive_male",
        ["npc_vj_ssc_eyeman_primitive_male_flying_and_invisible"] = "npc_vj_ssc_eyeman_primitive_male",
        ["npc_vj_ssc_eyeman_primitive_male_invisible"] = "npc_vj_ssc_eyeman_primitive_male",
        ["npc_vj_ss2_turret_machinegun"] = "npc_vj_ss2_turret_machinegun",
        ["npc_vj_ss2_turret_plasma"] = "npc_vj_ss2_turret_plasma",
        ["npc_vj_ssc_gizmo"] = "npc_vj_ssc_gizmo",
        ["npc_vj_sscr_gizmo_spawner"] = "npc_vj_ssc_gizmo",
        ["npc_vj_ssc_gizmo_spawner"] = "npc_vj_ssc_gizmo",
        ["npc_vj_ss2_lizard"] = "npc_vj_ss2_lizard",
        ["npc_vj_ss2_lizard_rider"] = "npc_vj_ss2_lizard",
    }

    NetricsaData.SPECIAL_BODYGROUP_OVERRIDES = {
        ["npc_vj_ssc_eyeman_female_flying"] = {{ group = 0, value = 1 }, { group = 1, value = 0 }},
        ["npc_vj_ssc_eyeman_female_flying_and_invisible"] = {{ group = 0, value = 1 }, { group = 1, value = 0 }},
        ["npc_vj_ssc_eyeman_male_flying"] = {{ group = 0, value = 1 }, { group = 1, value = 0 }},
        ["npc_vj_ssc_eyeman_male_flying_and_invisible"] = {{ group = 0, value = 1 }, { group = 1, value = 0 }},
    }

    -- ============================================================
    -- 3. ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ
    -- ============================================================

    function GetNPCAliasKey(npcClass)
        if not npcClass then return npcClass end
        return NetricsaData.NPC_ALIASES[npcClass] or npcClass
    end

    local function IsNPCAlias(npcClass)
        return npcClass ~= nil and NetricsaData.NPC_ALIASES[npcClass] ~= nil
    end

    local function GetNPCsByAlias(aliasKey)
        local result = {}
        if not aliasKey then return result end
        for npcClass, alias in pairs(NetricsaData.NPC_ALIASES) do
            if alias == aliasKey then table.insert(result, npcClass) end
        end
        if #result == 0 then table.insert(result, aliasKey) end
        return result
    end

    local function GetEnemyDisplayName(npcClass)
        npcClass = GetNPCAliasKey(npcClass)
        local lang = CurrentLang or "en"
        
        local paths = {
            "netricsa/descriptions/" .. lang .. "/" .. npcClass .. ".lua",
            "lua/netricsa/descriptions/" .. lang .. "/" .. npcClass .. ".lua",
        }
        
        for _, path in ipairs(paths) do
            if file.Exists(path, "GAME") then
                local content = file.Read(path, "GAME")
                if content and content ~= "" then
                    local firstLine = ""
                    local i = 1
                    while i <= #content do
                        local char = string.sub(content, i, i)
                        if char == "\n" or char == "\r" then
                            break
                        end
                        firstLine = firstLine .. char
                        i = i + 1
                    end
                    
                    if string.byte(firstLine, 1) == 239 and string.byte(firstLine, 2) == 187 and string.byte(firstLine, 3) == 191 then
                        firstLine = string.sub(firstLine, 4)
                    end
                    
                    firstLine = string.Trim(firstLine)
                    
                    if firstLine ~= "" and #firstLine < 200 then
                        return firstLine
                    end
                end
            end
        end
        
        return npcClass
    end

    -- 🔹 Функция воспроизведения звука с учётом настройки
    function PlayNetricsaSound()
        if not NetricsaIsEnabled() then return end
        local useKirill = GetConVar("netricsa_sound_kirill"):GetBool()
        local soundName = "netricsa/Info.wav"
        if useKirill then
            soundName = "netricsa/Info2.wav"
        elseif STYLES and NetricsaStyle then
            local nativeSound
            if NetricsaStyle == STYLES.SSA then
                nativeSound = "netricsa/notifications/ssa_info.wav"
            elseif NetricsaStyle == STYLES["Serious Sam Alpha"] then
                nativeSound = "netricsa/notifications/alpha_info.wav"
            elseif NetricsaStyle == STYLES["Build Engine"] then
                nativeSound = "netricsa/notifications/build_engine_netricsa.ogg"
            elseif NetricsaStyle == STYLES["Next Encounter"] then
                nativeSound = "netricsa/next_encounter/mail.wav"
            elseif NetricsaStyle == STYLES.SSXBOX then
                nativeSound = "netricsa/notifications/ssxbox_info.wav"
            end
            if nativeSound and file.Exists("sound/" .. nativeSound, "GAME") then
                soundName = nativeSound
            end
        end
        surface.PlaySound(soundName)
        if useKirill then
            print("[Netricsa] 🎵 Playing Kirill sound: " .. soundName)
        end
    end

    local function GetScoreForNPC(npcClass)
        npcClass = GetNPCAliasKey(npcClass)
        local lang = CurrentLang or "en"
        local path = "netricsa/descriptions/" .. lang .. "/" .. npcClass .. ".lua"
        
        if file.Exists(path, "GAME") then
            local content = file.Read(path, "GAME")
            if content then
                local lines = string.Explode("\n", content)
                if #lines >= 11 then
                    local line11 = lines[11]
                    local score = string.match(line11, "(%d+)")
                    if score then
                        return tonumber(score)
                    end
                end
            end
        else
            local altPath = "lua/netricsa/descriptions/" .. lang .. "/" .. npcClass .. ".lua"
            if file.Exists(altPath, "GAME") then
                local content = file.Read(altPath, "GAME")
                if content then
                    local lines = string.Explode("\n", content)
                    if #lines >= 11 then
                        local line11 = lines[11]
                        local score = string.match(line11, "(%d+)")
                        if score then
                            return tonumber(score)
                        end
                    end
                end
            end
        end
        
        return 100
    end

    function GetNPCScore(npcClass)
        local key = GetNPCAliasKey(npcClass)
        local data = NetricsaData.ENEMIES and NetricsaData.ENEMIES[key]
        if data and data.score then
            return data.score
        end
        return GetScoreForNPC(key) or 100
    end

    -- ============================================================
    -- 4. ТАБЛИЦЫ ДАННЫХ
    -- ============================================================
    local ENEMIES = {}
    local WEAPONS = {}
    local SAVED_MAPS = {}
    local READ_STATUS = { maps = {}, enemies = {}, weapons = {} }
    local showScan = false
    local is_loading_process = true
    local continueCampaign = false
    local hasStarted = false
    local suppressCurrentMap = false

    -- ============================================================
    -- 5. ФУНКЦИЯ СОХРАНЕНИЯ
    -- ============================================================
    SaveProgress = function(force, skipMap)
        if not force and not NetricsaIsEnabled() then return false end
        SAVED_MAPS = SAVED_MAPS or {}
        ENEMIES = ENEMIES or {}
        WEAPONS = WEAPONS or {}
        READ_STATUS = READ_STATUS or { maps = {}, enemies = {}, weapons = {} }

        local currentMap = game.GetMap()
        if not skipMap and not suppressCurrentMap and NetricsaIsEnabled() and currentMap and currentMap ~= "" then
            SAVED_MAPS[currentMap] = true
        end

        NetricsaData.SAVED_MAPS = SAVED_MAPS
        NetricsaData.ENEMIES = ENEMIES
        NetricsaData.WEAPONS = WEAPONS
        NetricsaData.READ_STATUS = READ_STATUS

        local data = {
            maps = SAVED_MAPS,
            enemies = ENEMIES,
            weapons = WEAPONS,
            read = READ_STATUS,
            total_score = stats_total_score or 0,
            version = "2.01"
        }
        
        local json = util.TableToJSON(data, true)
        if json then
            file.Write(NetricsaData.PROGRESS_FILE, json)
            file.Write(NetricsaData.BACKUP_FILE, json)
            local saved = not force or file.Read(NetricsaData.PROGRESS_FILE, "DATA") == json
            print("[Netricsa] ✅ Saved:", table.Count(ENEMIES), "enemies,", table.Count(WEAPONS), "weapons,", table.Count(SAVED_MAPS), "maps, Score:", stats_total_score or 0)
            return saved
        else
            print("[Netricsa] ❌ Failed to save!")
        end
        return false
    end

    -- ============================================================
    -- 6. NET.RECEIVE
    -- ============================================================
    net.Receive("Netricsa_AddEnemy", function()
        if not NetricsaIsEnabled() then return end
        local npcClass = net.ReadString()
        local mdl = net.ReadString()
        local skin = net.ReadUInt(8)
        local bgCount = net.ReadUInt(8)
        local bodygroups = {}
        for i = 1, bgCount do bodygroups[i] = net.ReadUInt(8) end

        local color = Color(255,255,255,255)
        local rendermode, renderfx, material, nodraw, scale = 0, 0, "", false, 1
        local aliasKey = GetNPCAliasKey(npcClass)
        local maxHealth

        pcall(function()
            color = Color(net.ReadUInt(8) or 255, net.ReadUInt(8) or 255, net.ReadUInt(8) or 255, net.ReadUInt(8) or 255)
            rendermode = net.ReadUInt(8) or 0
            renderfx = net.ReadUInt(8) or 0
            material = net.ReadString() or ""
            nodraw = net.ReadBool() or false
            scale = net.ReadFloat() or 1
            local receivedAlias = net.ReadString()
            if receivedAlias and receivedAlias ~= "" then aliasKey = GetNPCAliasKey(receivedAlias) end
            if net.BytesLeft and net.BytesLeft()>=4 then local hp=tonumber(net.ReadFloat());if hp and hp>0 and hp<math.huge then maxHealth=hp end end
        end)

        local keyToCheck = aliasKey or npcClass
        local isNew = not ENEMIES[keyToCheck]
        local npcScore = GetScoreForNPC(keyToCheck)
        local old = ENEMIES[keyToCheck]

        ENEMIES[keyToCheck] = {
            mdl = mdl, skin = skin, bodygroups = bodygroups,
            alias = aliasKey ~= npcClass and aliasKey or nil,
            originalClasses = old and old.originalClasses or {},
            score = npcScore, color = color, rendermode = rendermode,
            renderfx = renderfx, material = material, nodraw = nodraw, scale = scale,
            maxHealth = maxHealth or (old and old.maxHealth)
        }
        ENEMIES[keyToCheck].originalClasses[npcClass] = true
        NetricsaData.ENEMIES = ENEMIES

        print("[Netricsa Client] Received AddEnemy: " .. npcClass .. " -> " .. keyToCheck .. " (score: " .. npcScore .. ")")

        if isNew then
            NetricsaData.showScan = true
            timer.Simple(2, function() if NetricsaData then NetricsaData.showScan = false end end)
            PlayNetricsaSound()
        end
        
        SaveProgress()
    end)

net.Receive("Netricsa_AddWeapon", function()
        if not NetricsaIsEnabled() then return end
    local class = net.ReadString()
    
    -- 🔹 [ИСПРАВЛЕНО] Читаем mdl, но если его нет — используем стандартное
    local mdl = net.ReadString()
    if mdl == "" then
        mdl = "models/weapons/w_pistol.mdl"
    end
    
    print("[Netricsa DEBUG] AddWeapon received! Class:", class, "MDL:", mdl)

    if WEAPONS[class] and WEAPONS[class].catalogOnly then
        WEAPONS[class].mdl=mdl;WEAPONS[class].catalogOnly=nil;SaveProgress()
    elseif not WEAPONS[class] then
        WEAPONS[class] = { mdl = mdl }
        NetricsaData.WEAPONS = WEAPONS
        SaveProgress()
        
        print("[Netricsa Client] ✅ New weapon discovered: " .. class)
        
        -- 🔹 [ДОБАВЛЕНО] Показываем уведомление и звук
        NetricsaData.showScan = true
        PlayNetricsaSound()  -- Используем существующий звук
        
        timer.Simple(2, function() 
            if NetricsaData then 
                NetricsaData.showScan = false 
            end
        end)
    else
        print("[Netricsa Client] Weapon already known: " .. class)
    end
end)

    net.Receive("Netricsa_UpdateScore", function()
        if not NetricsaIsEnabled() then return end
        local points = net.ReadUInt(16) or 0
        stats_total_score = (stats_total_score or 0) + points
        SaveProgress()
        print("[Netricsa] Added " .. points .. " points. Total: " .. stats_total_score)
    end)

    net.Receive("Netricsa_UpdateStats", function()
        if not NetricsaIsEnabled() then return end
        local kills = net.ReadUInt(16) or 0
        local total = net.ReadUInt(16) or 0
        local startTime = net.ReadFloat() or CurTime()
        local maxEnemies = net.ReadUInt(16) or total

        stats_kills = kills
        stats_totalEnemies = total
        stats_startTime = startTime
        stats_maxEnemies = maxEnemies

        if IsValid(NetricsaFrame) and NetricsaFrame:IsVisible() then
            local currentTab = _G.NetricsaCurrentTab or ""
            if currentTab == L("tabs", "statistics") then
                NetricsaTabs.SwitchTab(currentTab)
            end
        end
    end)

    -- ============================================================
    -- 7. ОСТАЛЬНЫЕ ФУНКЦИИ
    -- ============================================================

    local function LoadDescription(name)
        local lang = CurrentLang or "en"
        name = GetNPCAliasKey(name)
        
        local paths = {
            "netricsa/descriptions/" .. lang .. "/" .. name .. ".lua",
            "lua/netricsa/descriptions/" .. lang .. "/" .. name .. ".lua",
            "netricsa/descriptions/" .. lang .. "/ssfrac_" .. name .. ".lua",
            "netricsa/descriptions/" .. lang .. "/ss_planet_" .. name .. ".lua",
        }
        
        for _, path in ipairs(paths) do
            if file.Exists(path, "GAME") then
                local content = file.Read(path, "GAME")
                if content and content ~= "" then
                    return content
                end
            end
        end
        
        return L("ui", "no_data")
    end
    
    local function LoadProgress()
    -- 🔹 [ГЛАВНОЕ] Проверяем таймаут ПРИ ЛЮБОЙ ЗАГРУЗКЕ!
    local exitTime = LoadExitTime()
    local currentTime = os.time()
    local timeDiff = exitTime > 0 and (currentTime - exitTime) or 0
    
    print("[Netricsa] === TIMEOUT CHECK IN LoadProgress ===")
    print("[Netricsa] Exit time:", exitTime)
    print("[Netricsa] Current time:", currentTime)
    print("[Netricsa] Time difference:", timeDiff, "seconds")
    
    if NetricsaIsEnabled() and exitTime > 0 and timeDiff >= 600 then
        print("[Netricsa] 🔥 TIMEOUT! Resetting campaign in LoadProgress!")
        
        -- СБРАСЫВАЕМ ВСЁ!
        ENEMIES = {}
        WEAPONS = {}
        SAVED_MAPS = {}
        READ_STATUS = { maps = {}, enemies = {}, weapons = {} }
        stats_total_score = 0
        stats_kills = 0
        stats_totalEnemies = 0
        
        local currentMap = game.GetMap()
        if currentMap and currentMap ~= "" then
            SAVED_MAPS[currentMap] = true
        end
        
        is_loading_process = false
        SaveProgress()
        
        if file.Exists(NetricsaData.EXIT_TIME_FILE, "DATA") then
            file.Delete(NetricsaData.EXIT_TIME_FILE)
            print("[Netricsa] Deleted exit time file")
        end
        
        print("[Netricsa] ✅ CAMPAIGN RESET IN LoadProgress!")
        return false  -- Возвращаем false, чтобы не загружать старые данные
    end
        print("[Netricsa Client] Loading progress from file: " .. NetricsaData.PROGRESS_FILE)

        if not file.Exists(NetricsaData.PROGRESS_FILE, "DATA") then
            print("[Netricsa Client] Progress file does not exist")
            return false
        end

        local raw = file.Read(NetricsaData.PROGRESS_FILE, "DATA")
        if not raw or raw == "" then
            print("[Netricsa Client] File is empty")
            return false
        end

        local data = util.JSONToTable(raw)
        if not data then
            print("[Netricsa Client] Failed to parse JSON")
            return false
        end

        if type(data.maps) == "table" then
            SAVED_MAPS = {}
            for k, v in pairs(data.maps) do
                if type(k) == "number" then
                    SAVED_MAPS[v] = true
                else
                    SAVED_MAPS[k] = v
                end
            end
        else
            SAVED_MAPS = {}
        end

        ENEMIES = data.enemies or {}
        WEAPONS = data.weapons or {}
        -- Migrate the old Before M4 placeholder without losing the discovered entry or read status.
        local beforeM4=WEAPONS["weapon_vj_hlrbfr_m4"]
        if type(beforeM4)=="table" and beforeM4.mdl=="models/vj_hlr/weapons/w_9mmar.mdl" and file.Exists("models/hlbefore/weapons/w_9mmar.mdl","GAME") then beforeM4.mdl="models/hlbefore/weapons/w_9mmar.mdl" end
        READ_STATUS = data.read or { maps = {}, enemies = {}, weapons = {} }
        stats_total_score = data.total_score or 0

        if not READ_STATUS.maps then READ_STATUS.maps = {} end
        if not READ_STATUS.enemies then READ_STATUS.enemies = {} end
        if not READ_STATUS.weapons then READ_STATUS.weapons = {} end

        local currentMap = game.GetMap()
        if NetricsaIsEnabled() and not suppressCurrentMap and currentMap and currentMap ~= "" then
            SAVED_MAPS[currentMap] = true
        end

        print("[Netricsa Client] ✅ SUCCESSFULLY LOADED:")
        print("  Maps:", table.Count(SAVED_MAPS))
        print("  Enemies:", table.Count(ENEMIES))
        print("  Weapons:", table.Count(WEAPONS))
        print("  Score:", stats_total_score)

        NetricsaData.SAVED_MAPS = SAVED_MAPS
        NetricsaData.ENEMIES = ENEMIES
        NetricsaData.WEAPONS = WEAPONS
        NetricsaData.READ_STATUS = READ_STATUS

        return true
    end

    local function GetUnreadCount(tab)
        local key = NetricsaUtils.TabKeyFromName(tab)
        if not key then return 0 end

        local t = (key == "maps" and SAVED_MAPS)
            or (key == "enemies" and ENEMIES)
            or (key == "weapons" and WEAPONS)

        if not t then return 0 end

        READ_STATUS = READ_STATUS or { maps = {}, enemies = {}, weapons = {} }
        local readTab = READ_STATUS[key] or {}

        local unread = 0
        for k, _ in pairs(t) do
            if not readTab[k] then
                unread = unread + 1
            end
        end
        return unread
    end

    local function OpenFirstUnread(tab, opener)
        local key = NetricsaUtils.TabKeyFromName(tab)
        if not key then return end

        local t = (key == "maps" and SAVED_MAPS)
            or (key == "enemies" and ENEMIES)
            or (key == "weapons" and WEAPONS)

        if not t then return end

        READ_STATUS = READ_STATUS or { maps = {}, enemies = {}, weapons = {} }
        READ_STATUS[key] = READ_STATUS[key] or {}

        for k, _ in pairs(t) do
            if not READ_STATUS[key][k] then
                opener(k)
                return
            end
        end

        local lastKey = nil
        for k, _ in pairs(t) do
            lastKey = k
        end

        if lastKey then
            opener(lastKey)
        end
    end

    local function ValidateData()
        if not SAVED_MAPS then SAVED_MAPS = {} end
        if not ENEMIES then ENEMIES = {} end
        if not WEAPONS then WEAPONS = {} end
        if not READ_STATUS then READ_STATUS = { maps = {}, enemies = {}, weapons = {} } end
        if not READ_STATUS.maps then READ_STATUS.maps = {} end
        if not READ_STATUS.enemies then READ_STATUS.enemies = {} end
        if not READ_STATUS.weapons then READ_STATUS.weapons = {} end

        local currentMap = game.GetMap()
        if NetricsaIsEnabled() and not suppressCurrentMap and currentMap and currentMap ~= "" and not SAVED_MAPS[currentMap] then
            SAVED_MAPS[currentMap] = true
        end
        return true
    end

local function GetTotalScore()
        return stats_total_score or 0
    end

    -- 🔹 [ДОБАВИТЬ] Функция добавления очков
    function AddScore(points)
        if not NetricsaIsEnabled() then return end
        if not points or points <= 0 then return end
        stats_total_score = (stats_total_score or 0) + points
        SaveProgress()
        print("[Netricsa] Added " .. points .. " points. Total: " .. stats_total_score)
    end

local function OnStart()
    if hasStarted then return end
    hasStarted = true
    if not NetricsaIsEnabled() then
        LoadProgress()
        is_loading_process = false
        return
    end

    local currentMap = game.GetMap()
    print("[Netricsa] ==================================================")
    print("[Netricsa] STARTING CAMPAIGN LOAD on map:", currentMap)

    -- 🔹 [ГЛАВНОЕ] ПРОВЕРЯЕМ ВРЕМЯ ВЫХОДА
    local exitTime = LoadExitTime()
    local currentTime = os.time()
    local timeDiff = exitTime > 0 and (currentTime - exitTime) or 0
    
    print("[Netricsa] === TIMEOUT CHECK ===")
    print("[Netricsa] Exit time:", exitTime)
    print("[Netricsa] Current time:", currentTime)
    print("[Netricsa] Time difference:", timeDiff, "seconds (" .. math.Round(timeDiff / 60, 1) .. " minutes)")
    print("[Netricsa] Threshold: 600 seconds (10 minutes)")
    
    local shouldReset = false
    if exitTime > 0 and timeDiff >= 600 then
        shouldReset = true
        print("[Netricsa] 🔥 TIMEOUT! Resetting campaign...")
    else
        print("[Netricsa] No timeout, loading progress...")
    end

    -- 🔥 ЕСЛИ ТАЙМАУТ - СБРАСЫВАЕМ!
    if shouldReset then
        print("[Netricsa] ⚠️ RESETTING ALL PROGRESS!")
        
        ENEMIES = {}
        WEAPONS = {}
        SAVED_MAPS = {}
        READ_STATUS = { maps = {}, enemies = {}, weapons = {} }
        stats_total_score = 0
        stats_kills = 0
        stats_totalEnemies = 0
        
        -- Добавляем текущую карту
        SAVED_MAPS[currentMap] = true
        
        -- Сохраняем пустоту
        is_loading_process = false
        SaveProgress()
        
        -- Удаляем файл времени выхода (чтобы не сбросить дважды)
        if file.Exists(NetricsaData.EXIT_TIME_FILE, "DATA") then
            file.Delete(NetricsaData.EXIT_TIME_FILE)
            print("[Netricsa] Deleted exit time file")
        end
        
        print("[Netricsa] ✅ CAMPAIGN RESET COMPLETE!")
        print("[Netricsa] ==================================================")
        return
    end

    -- 🔹 ЗАГРУЖАЕМ СОХРАНЕНИЕ (если нет таймаута)
    local loaded = LoadProgress()

    if not loaded then
        print("[Netricsa] No valid save found, initializing empty campaign")
        ENEMIES = {}
        WEAPONS = {}
        SAVED_MAPS = {}
        READ_STATUS = { maps = {}, enemies = {}, weapons = {} }
        stats_total_score = 0
    end

    -- Всегда добавляем текущую карту
    if currentMap and currentMap ~= "" and not SAVED_MAPS[currentMap] then
        SAVED_MAPS[currentMap] = true
    end

    is_loading_process = false
    SaveProgress()

    print("[Netricsa] ✅ FINAL LOADED STATE:")
    print("  Maps:", table.Count(SAVED_MAPS))
    print("  Enemies:", table.Count(ENEMIES))
    print("  Weapons:", table.Count(WEAPONS))
    print("  Score:", stats_total_score or 0)
    print("[Netricsa] ==================================================")

    timer.Simple(3, function()
        if NetricsaIsEnabled() then RunConsoleCommand("netricsa_check") end
    end)
end
    -- ============================================================
    -- 8. КОМАНДЫ И ХУКИ
    -- ============================================================
    concommand.Add("netricsa_save_now", function()
        is_loading_process = false
        SaveProgress()
        print("[Netricsa] Manual save completed")
        print("[Netricsa] ENEMIES: " .. table.Count(ENEMIES) .. ", WEAPONS: " .. table.Count(WEAPONS))
    end)

    hook.Add("Initialize", "Netricsa_ForceLoadOnStart", function()
        print("[Netricsa] Force loading progress on Initialize...")
        LoadProgress()
    end)

    hook.Add("InitPostEntity", "Netricsa_LoadAfterMapLoad", function()
        timer.Simple(0.5, function()
            print("[Netricsa] Loading progress after map load...")
            LoadProgress()
            is_loading_process = false
        end)
    end)

    hook.Add("InitPostEntity", "Netricsa_AddCurrentMap", function()
        NetricsaData.OnStart()
        local currentMap = game.GetMap()
        if NetricsaIsEnabled() and not suppressCurrentMap and currentMap and currentMap ~= "" and not SAVED_MAPS[currentMap] then
            SAVED_MAPS[currentMap] = true
            SaveProgress()
        end
    end)

    hook.Add("ShutDown", "Netricsa_SaveExitTime", function()
        if not NetricsaIsEnabled() then return end
        file.Write(NetricsaData.EXIT_TIME_FILE, tostring(os.time()))
        SaveProgress()
    end)

    -- 🔹 [НОВОЕ] Проверка таймаута при загрузке клиента
hook.Add("Initialize", "Netricsa_CheckTimeoutOnStart", function()
    print("[Netricsa] Checking timeout on client initialize...")
    NetricsaData.OnStart()
end)

    -- ============================================================
    -- 9. ЭКСПОРТ В NetricsaData
    -- ============================================================
    local function UtilityRefresh()
        NetricsaData.showScan = false
        if NetricsaMain and NetricsaMain.RefreshInterface then NetricsaMain.RefreshInterface() end
    end
    -- Explicit catalog grant: merge once, retain all discovered appearances, read flags and score.
    function NetricsaData.GrantCatalogRows(rows)
        if is_loading_process or type(rows)~="table" then return false end
        local oldMaps,oldEnemies,oldWeapons,oldRead,oldSuppress=SAVED_MAPS,ENEMIES,WEAPONS,READ_STATUS,suppressCurrentMap
        local function copy(t)local result={};for k,v in pairs(t or {}) do result[k]=v end;return result end
        SAVED_MAPS,ENEMIES,WEAPONS=copy(oldMaps),copy(oldEnemies),copy(oldWeapons)
        READ_STATUS={maps=copy(oldRead.maps),enemies=copy(oldRead.enemies),weapons=copy(oldRead.weapons)}
        local count={maps=0,enemies=0,weapons=0,textOnly=0}
        local function validKey(k)return type(k)=="string" and #k>0 and #k<200 and k:match("^[%w_%-%.]+$") end
        for key in pairs(rows.maps or {}) do
            if validKey(key) and not SAVED_MAPS[key] then SAVED_MAPS[key]=true;READ_STATUS.maps[key]=nil;count.maps=count.maps+1 end
        end
        for key,v in pairs(rows.enemies or {}) do
            if validKey(key) and type(v)=="table" then
                local alias=GetNPCAliasKey(key)
                if not ENEMIES[alias] then
                    local mdl=type(v.mdl)=="string" and file.Exists(v.mdl,"GAME") and v.mdl or ""
                    ENEMIES[alias]={mdl=mdl,skin=math.max(0,tonumber(v.skin) or 0),bodygroups={},score=GetScoreForNPC(alias),
                        originalClasses={[key]=true},color=Color(255,255,255,255),scale=1,catalogOnly=mdl=="",maxHealth=tonumber(v.maxHealth)}
                    READ_STATUS.enemies[alias]=nil;count.enemies=count.enemies+1;if mdl=="" then count.textOnly=count.textOnly+1 end
                end
            end
        end
        for key,v in pairs(rows.weapons or {}) do
            if validKey(key) and type(v)=="table" and not WEAPONS[key] then
                local mdl=NetricsaData.WeaponPreviewModel(key,type(v.mdl)=="string" and v.mdl or "")
                if type(mdl)~="string" or not file.Exists(mdl,"GAME") then mdl="" end
                WEAPONS[key]={mdl=mdl,catalogOnly=mdl==""}
                READ_STATUS.weapons[key]=nil;count.weapons=count.weapons+1;if mdl=="" then count.textOnly=count.textOnly+1 end
            end
        end
        if count.maps+count.enemies+count.weapons==0 then
            SAVED_MAPS,ENEMIES,WEAPONS,READ_STATUS=oldMaps,oldEnemies,oldWeapons,oldRead
            return true,count
        end
        local raw=file.Read(NetricsaData.PROGRESS_FILE,"DATA")
        local oldBackup=file.Read(NetricsaData.BACKUP_FILE,"DATA")
        if raw and raw~="" then
            local prefix="netricsa_before_catalog_"..tostring(os.time());local backup=prefix..".json";local i=0
            while file.Exists(backup,"DATA") and i<999 do i=i+1;backup=prefix.."_"..i..".json" end
            if file.Exists(backup,"DATA") then SAVED_MAPS,ENEMIES,WEAPONS,READ_STATUS=oldMaps,oldEnemies,oldWeapons,oldRead;return false end
            file.Write(backup,raw)
            if file.Read(backup,"DATA")~=raw then SAVED_MAPS,ENEMIES,WEAPONS,READ_STATUS=oldMaps,oldEnemies,oldWeapons,oldRead;return false end
        end
        suppressCurrentMap=false
        if not SaveProgress(true,true) then
            SAVED_MAPS,ENEMIES,WEAPONS,READ_STATUS,suppressCurrentMap=oldMaps,oldEnemies,oldWeapons,oldRead,oldSuppress
            NetricsaData.SAVED_MAPS,NetricsaData.ENEMIES,NetricsaData.WEAPONS,NetricsaData.READ_STATUS=oldMaps,oldEnemies,oldWeapons,oldRead
            if raw then file.Write(NetricsaData.PROGRESS_FILE,raw) end
            if oldBackup then file.Write(NetricsaData.BACKUP_FILE,oldBackup) end
            return false
        end
        UtilityRefresh()
        return true,count
    end
    function NetricsaData.ReadAllMessages()
        if is_loading_process then return false end
        local prior = READ_STATUS
        READ_STATUS = {maps={}, enemies={}, weapons={}}
        for tab,entries in pairs({maps=SAVED_MAPS,enemies=ENEMIES,weapons=WEAPONS}) do
            for key in pairs(entries) do READ_STATUS[tab][key] = true end
        end
        if not SaveProgress(true,true) then
            READ_STATUS = prior; NetricsaData.READ_STATUS = prior
            return false
        end
        UtilityRefresh()
        return true
    end
    function NetricsaData.ClearMessages()
        if is_loading_process then return false end
        -- Take a verified, separate backup before changing the local discovered-message lists.
        if not SaveProgress(true,true) then return false end
        local raw = file.Read(NetricsaData.PROGRESS_FILE, "DATA")
        if not raw or raw=="" then return false end
        local prefix = "netricsa_before_clear_"..tostring(os.time())
        local backup = prefix..".json"
        local n=0
        while file.Exists(backup,"DATA") and n<999 do n=n+1; backup=prefix.."_"..n..".json" end
        if file.Exists(backup,"DATA") then return false end
        file.Write(backup,raw)
        if file.Read(backup,"DATA")~=raw then return false end
        local oldMaps,oldEnemies,oldWeapons,oldRead,oldSuppress=SAVED_MAPS,ENEMIES,WEAPONS,READ_STATUS,suppressCurrentMap
        SAVED_MAPS,ENEMIES,WEAPONS,READ_STATUS={},{},{},{maps={},enemies={},weapons={}}
        suppressCurrentMap=true
        if not SaveProgress(true,true) then
            SAVED_MAPS,ENEMIES,WEAPONS,READ_STATUS,suppressCurrentMap=oldMaps,oldEnemies,oldWeapons,oldRead,oldSuppress
            NetricsaData.SAVED_MAPS,NetricsaData.ENEMIES,NetricsaData.WEAPONS,NetricsaData.READ_STATUS=oldMaps,oldEnemies,oldWeapons,oldRead
            file.Write(NetricsaData.PROGRESS_FILE,raw)
            return false
        end
        RunConsoleCommand("netricsa_relearn_local")
        UtilityRefresh()
        return true,backup
    end
    function NetricsaData.ResumeDiscovery()
        if is_loading_process or not NetricsaIsEnabled() then return end
        local currentMap=game.GetMap()
        if not suppressCurrentMap and currentMap and currentMap~="" then SAVED_MAPS[currentMap]=true end
        SaveProgress()
        SaveExitTime()
        RunConsoleCommand("netricsa_relearn_local")
    end

    NetricsaData.ENEMIES = ENEMIES
    NetricsaData.WEAPONS = WEAPONS
    NetricsaData.SAVED_MAPS = SAVED_MAPS
    NetricsaData.READ_STATUS = READ_STATUS
    NetricsaData.showScan = showScan
    NetricsaData.OnStart = OnStart
    NetricsaData.SaveProgress = SaveProgress
    NetricsaData.LoadProgress = LoadProgress
    NetricsaData.LoadDescription = LoadDescription
    NetricsaData.GetEnemyDisplayName = GetEnemyDisplayName
    NetricsaData.GetUnreadCount = GetUnreadCount
    NetricsaData.OpenFirstUnread = OpenFirstUnread
    NetricsaData.ValidateData = ValidateData
    NetricsaData.GetScoreForNPC = GetScoreForNPC
    NetricsaData.GetNPCScore = GetNPCScore
    NetricsaData.GetNPCAliasKey = GetNPCAliasKey
    NetricsaData.IsNPCAlias = IsNPCAlias
    NetricsaData.GetNPCsByAlias = GetNPCsByAlias
    NetricsaData.GetTotalScore = GetTotalScore
    NetricsaData.AddScore = AddScore
    NetricsaData.PlayNetricsaSound = PlayNetricsaSound

    -- ============================================================
    -- 10. ТАЙМЕРЫ
    -- ============================================================
    timer.Create("Netricsa_AutoSave", 120, 0, function()
        if NetricsaIsEnabled() and not is_loading_process and (table.Count(ENEMIES) > 0 or table.Count(WEAPONS) > 0) then
            SaveProgress()
        end
    end)

    timer.Create("Netricsa_ActivityPulse", 30, 0, function()
        if NetricsaIsEnabled() and not is_loading_process then
            RunConsoleCommand("netricsa_campaign_time", tostring(os.time()))
        end
    end)
timer.Simple(0.5, function()
    print("[Netricsa] Running startup timeout check...")
    local exitTime = LoadExitTime()
    local timeDiff = exitTime > 0 and (os.time() - exitTime) or 0
    
    if NetricsaIsEnabled() and exitTime > 0 and timeDiff >= 600 then
        print("[Netricsa] 🔥 TIMEOUT detected on startup! Resetting...")
        NetricsaData.OnStart()
    else
        print("[Netricsa] No timeout on startup, loading progress...")
        NetricsaData.OnStart()
    end
end)
end