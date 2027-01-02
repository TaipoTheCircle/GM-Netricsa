if CLIENT then
    -- 🔹 Настройка клавиши открытия
    local cvar_name = "netricsa_open_key"
    local default_letter = "N"
    CreateClientConVar(cvar_name, default_letter, true, false,
        "Клавиша открытия меню Netricsa (по умолчанию N)")

    -- 🔹 Настройка клавиши сканирования
    local scan_cvar_name = "netricsa_scan_key" 
    local default_scan_letter = "E"
    CreateClientConVar(scan_cvar_name, default_scan_letter, true, false,
        "Клавиша сканирования NPC (по умолчанию E)")

    -- 🔹 Настройка автозапуска
    local auto_open_cvar = CreateClientConVar(
        "netricsa_auto_open", "1", true, false,
        "Включать Netricsa автоматически при запуске карты (1 - вкл, 0 - выкл)"
    )
    
    -- 🔹 Настройка авто-вращения моделей
    local auto_rotate_cvar = CreateClientConVar(
        "netricsa_auto_rotate", "1", true, false,
        "Автоматическое вращение моделей NPC/оружия (1 - вкл, 0 - выкл)"
    )

    -- 🔹 Настройка звука "Анализ из Серьёзного Кирилла"
    CreateClientConVar("netricsa_sound_kirill", "0", true, false,
        "Использовать звук Анализа из Серьёзного Кирилла вместо стандартного (1 - вкл, 0 - выкл)")

    local function StringToKey(str)
        if not str or str == "" then return KEY_N end
        str = tostring(str):upper()
        return _G["KEY_" .. str] or KEY_N
    end

    local function KeyToString(key)
        for k, v in pairs(_G) do
            if isnumber(v) and v == key and string.StartWith(k, "KEY_") then
                return string.sub(k, 5)
            end
        end
        return default_letter
    end

    -- 🔹 Отслеживание кастомной клавиши открытия
    -- Edge-trigger Classic toggle, including when its popup owns the cursor. Track release
    -- while closing so holding N cannot immediately reopen after the animation.
    local classicKeyDown=false
    local middleDown=false
    local middleEnabled=CreateClientConVar("netricsa_middle_mouse","1",true,false,"Optional middle mouse button opens/closes NETRICSA alongside the configured keyboard key")
    NetricsaUIPause.AddThink("Netricsa_CustomOpenKey", function()
        local key = StringToKey(GetConVar(cvar_name):GetString())
        local down = input.IsKeyDown(key)
        local pressed = down and not classicKeyDown
        classicKeyDown=down
        -- MOUSE_MIDDLE press is not a wheel scroll; track its release even while disabled.
        local rawMiddle=input.IsMouseDown and input.IsMouseDown(MOUSE_MIDDLE) or false
        local middlePressed=middleEnabled:GetBool() and rawMiddle and not middleDown
        middleDown=rawMiddle
        pressed=pressed or middlePressed
        if NetricsaIsEnabled and not NetricsaIsEnabled() then return end
        local frame=_G.NetricsaFrame
        local classic=(NetricsaClassic and NetricsaClassic.IsActive()) or (NetricsaBFE and NetricsaBFE.IsActive()) or (NetricsaShatterverse and NetricsaShatterverse.IsActive()) or (IsValid(frame) and (frame._classicNativeClose~=nil or frame._bfeNativeClose~=nil or frame._codexNativeClose~=nil))
        if classic or middlePressed then
            if IsValid(frame) and (frame._classicClosing or frame._bfeClosing) then return end
            if not pressed then return end
            if gui.IsGameUIVisible() or gui.IsConsoleVisible() then return end
            if IsValid(frame) and frame:IsVisible() and (frame._classicNativeClose or frame._bfeNativeClose or frame._codexNativeClose or middlePressed) then
                local focus=vgui.GetKeyboardFocus()
                if IsValid(focus) and focus:GetName()=="DTextEntry" then return end
                Netricsa_LastPress=RealTime()
                -- Classic/BFE fire their close event when the animation finishes.
                if middlePressed and not frame._classicNativeClose and not frame._bfeNativeClose and not frame._codexNativeClose then hook.Run("OnNetricsaClosed") end
                frame:Close()
                return
            end
            if vgui.CursorVisible() then return end
            if not Netricsa_LastPress or RealTime()-Netricsa_LastPress>.5 then
                Netricsa_LastPress=RealTime()
                if OpenNetricsa then OpenNetricsa() end
            end
            return
        end
        -- Non-Classic behavior remains unchanged.
        if vgui.CursorVisible() then return end
        if down then
            if not Netricsa_LastPress or RealTime() - Netricsa_LastPress > 0.5 then
                Netricsa_LastPress = RealTime()
                if OpenNetricsa then
                    OpenNetricsa()
                end
            end
        end
    end)

    -- 🔹 Добавляем вкладку Netricsa в спавн-меню
    hook.Add("AddToolMenuTabs", "Netricsa_CreateTab", function()
        spawnmenu.AddToolTab("Netricsa", "Netricsa", "icon16/book_open.png")
    end)

    -- 🔹 Добавляем панель настроек
    hook.Add("PopulateToolMenu", "Netricsa_AddSettingsPanel", function()
        spawnmenu.AddToolMenuOption(
            "Netricsa", "Settings", "NetricsaConfig", L("ui", "settings_tab"), "", "", function(panel)
                panel:ClearControls()
                panel:Help(L("ui", "settings_help"))
                
                -- 🔹 Чекбокс для авто-вращения
                panel:Help(L("ui", "auto_rotate_help"))
                panel:CheckBox(L("ui", "auto_rotate_label"), "netricsa_auto_rotate")
                local classicLabels = ({
                    ru={"Оригинальный интерфейс Classic","Анимации Classic","Тени моделей Classic","После смены классического интерфейса откройте ИНЕРТАН заново."},
                    en={"Original Classic interface","Classic animations","Classic model shadows","Reopen NETRICSA after changing the Classic interface."},
                    fr={"Interface Classic originale","Animations Classic","Ombres des modèles Classic","Rouvrez NETRICSA après le changement d'interface."},
                    de={"Originale Classic-Oberfläche","Classic-Animationen","Classic-Modellschatten","NETRICSA nach dem Wechsel erneut öffnen."}
                })[CurrentLang or "en"]
                classicLabels=classicLabels or {"Original Classic interface","Classic animations","Classic model shadows","Reopen NETRICSA after changing the Classic interface."}
                local nativeLabels=({ru={"Оригинальный интерфейс","Отключи, чтобы вернуть прежний интерфейс для поддерживаемых стилей. Открой ИНЕРТАН снова."},en={"Original interface","Disable to restore the previous interface for supported styles. Reopen NETRICSA."},fr={"Interface originale","Desactiver pour restaurer l'ancienne interface des styles compatibles. Rouvrir NETRICSA."},de={"Originale Oberfläche","Deaktivieren, um die alte Oberfläche unterstützter Stile wiederherzustellen. NETRICSA erneut öffnen."}})[CurrentLang or "en"]
                nativeLabels=nativeLabels or {"Original interface","Disable to restore the previous interface."}
                panel:CheckBox(nativeLabels[1],"netricsa_classic_native")
                panel:Help(nativeLabels[2])
                panel:CheckBox(classicLabels[2],"netricsa_classic_animations")
                panel:CheckBox(classicLabels[3],"netricsa_classic_shadows")
                local bfeLabels=({ru={"Оригинальный интерфейс BFE","Автовращение моделей BFE"},en={"Original BFE interface","BFE preview auto-rotation"},fr={"Interface BFE originale","Rotation automatique BFE"},de={"Originale BFE-Oberfläche","Automatische BFE-Drehung"}})[CurrentLang or "en"]
                panel:CheckBox(CurrentLang=="ru" and "Средняя кнопка мыши открывает и закрывает ИНЕРТАН" or "Middle mouse opens/closes NETRICSA","netricsa_middle_mouse")
                panel:CheckBox((bfeLabels or {"","BFE preview auto-rotation"})[2],"netricsa_bfe_rotate")
                panel:CheckBox(CurrentLang=="ru" and "Локальная музыка BFE" or "Local BFE ambience","netricsa_bfe_local_ambient")


                -- 🔹 Чекбокс для звука "Анализ из Серьёзного Кирилла"
                panel:Help("Включить звук 'Анализ' из Серьёзного Кирилла\nвместо стандартного звука при обнаружении новых врагов/оружия.")
                panel:CheckBox("🎵 Звук Анализа из Серьёзного Кирилла", "netricsa_sound_kirill")

                -- Настройка клавиши открытия
                panel:Help(L("ui", "settings_key_help"))
                local binder = vgui.Create("DBinder")
                binder:SetSize(200, 30)
                local curValue = GetConVar(cvar_name):GetString()
                if not curValue or curValue == "" or curValue == "0" or curValue == "NONE" then
                    RunConsoleCommand(cvar_name, default_letter)
                    curValue = default_letter
                end
                binder:SetValue(StringToKey(curValue))
                binder.OnChange = function(_, num)
                    if num and num > 0 then
                        local str = KeyToString(num)
                        RunConsoleCommand(cvar_name, str)
                        surface.PlaySound("")
                    end
                end
                panel:AddItem(binder)
                panel:Help(L("ui", "settings_current") .. GetConVar(cvar_name):GetString())
                panel:ControlHelp(L("ui", "settings_default"))

                -- 🔹 НАСТРОЙКА КЛАВИШИ СКАНИРОВАНИЯ (С ПЕРЕВОДОМ)
                panel:Help(L("ui", "scan_key_help"))
                local scanBinder = vgui.Create("DBinder")
                scanBinder:SetSize(200, 30)
                local scanCurValue = GetConVar(scan_cvar_name):GetString()
                if not scanCurValue or scanCurValue == "" or scanCurValue == "0" or scanCurValue == "NONE" then
                    RunConsoleCommand(scan_cvar_name, default_scan_letter)
                    scanCurValue = default_scan_letter
                end
                scanBinder:SetValue(StringToKey(scanCurValue))
                scanBinder.OnChange = function(_, num)
                    if num and num > 0 then
                        local str = KeyToString(num)
                        RunConsoleCommand(scan_cvar_name, str)
                        surface.PlaySound("")
                    end
                end
                panel:AddItem(scanBinder)
                panel:Help(L("ui", "scan_current") .. GetConVar(scan_cvar_name):GetString())
                panel:ControlHelp(L("ui", "scan_default"))

                -- 🔹 Чекбокс для автозапуска
                panel:Help(L("ui", "settings_auto_open"))
                panel:CheckBox(L("ui", "settings_auto_open"), "netricsa_auto_open")

            end
        )
    end)
    local utilityText={
        en={title="NETRICSA",enabled="Enable NETRICSA",help="Disable HUD, scanner and new discoveries. The description database stays available to other addons.",read="Mark all messages as read",clear="Clear discovered messages",confirm="Clear discovered maps, enemies and weapons? Score and source descriptions stay intact. A recovery backup will be saved.",yes="Clear",no="Cancel",done="Messages updated.",failed="Could not save changes. Try again after loading finishes."},
        ru={title="ИНЕРТАН",enabled="Включить ИНЕРТАН",help="Отключает HUD, сканирование и новые сообщения. База описаний остаётся доступной другим аддонам.",read="Прочитать все сообщения",clear="Очистить сообщения",confirm="Очистить обнаруженные карты, врагов и оружие? Очки и исходные описания сохранятся. Будет создана резервная копия.",yes="Очистить",no="Отмена",done="Сообщения обновлены.",failed="Не удалось сохранить изменения. Попробуйте после загрузки."},
        fr={title="NETRICSA",enabled="Activer NETRICSA",help="Désactive le HUD, le scanner et les nouvelles découvertes. Les descriptions restent accessibles aux autres addons.",read="Marquer tous les messages comme lus",clear="Effacer les messages découverts",confirm="Effacer les cartes, ennemis et armes découverts ? Le score et les descriptions restent intacts. Une sauvegarde sera créée.",yes="Effacer",no="Annuler",done="Messages mis à jour.",failed="Impossible d’enregistrer. Réessayez après le chargement."}
    }
    local function UT() return utilityText[CurrentLang or "en"] or utilityText.en end
    local function utilityAction(fn)
        local ok = NetricsaData and NetricsaData[fn] and NetricsaData[fn]()
        if ok and fn=="ClearMessages" and NetricsaResume then NetricsaResume.Clear() end
        notification.AddLegacy(ok and UT().done or UT().failed,ok and NOTIFY_GENERIC or NOTIFY_ERROR,4)
    end
    hook.Add("PopulateToolMenu","Netricsa_UtilityControls",function()
        spawnmenu.AddToolMenuOption("Netricsa","Settings","NetricsaUtilities",UT().title,"","",function(panel)
            panel:ClearControls()
            panel:CheckBox(UT().enabled,"netricsa_enabled")
            panel:Help(UT().help)
            local readingLabels=({ru={"Запоминать последнюю открытую карточку","При следующем открытии ИНЕРТАНа восстановить последний раздел и запись.","Закрывать ИНЕРТАН правой кнопкой мыши"},en={"Remember last viewed card","Resume the last section and entry when opening NETRICSA.","Right mouse button closes NETRICSA"},fr={"Mémoriser la dernière fiche","Reprendre la dernière rubrique et fiche à la réouverture.","Fermer NETRICSA avec le bouton droit"},de={"Letzten Eintrag merken","Beim Öffnen zum letzten Bereich und Eintrag zurückkehren.","NETRICSA mit rechter Maustaste schließen"}})[CurrentLang or "en"]
            readingLabels=readingLabels or {"Remember last viewed card","Resume the last section and entry when opening NETRICSA.","Right mouse button closes NETRICSA"}
            panel:CheckBox(readingLabels[3],"netricsa_right_mouse_close")
            panel:CheckBox(({ru="Пауза при открытии ИНЕРТАНа (одиночная игра)",en="Pause when NETRICSA is open (singleplayer)",fr="Pause pendant NETRICSA (solo)",de="Spielpause waehrend NETRICSA (Einzelspieler)"})[CurrentLang or "en"] or "Pause when NETRICSA is open (singleplayer)","netricsa_pause_singleplayer")
            panel:CheckBox(readingLabels[1],"netricsa_remember_reading")
            panel:Help(readingLabels[2])
            local grant=panel:Button(({ru="Выдать все сообщения",en="Give all messages",fr="Donner tous les messages",de="Alle Nachrichten freischalten"})[CurrentLang or "en"] or "Give all messages")
            grant.DoClick=function()
                if not NetricsaCatalogGrant or not NetricsaCatalogGrant.Request then notification.AddLegacy(UT().failed,NOTIFY_ERROR,4);return end
                grant:SetEnabled(false)
                local started=NetricsaCatalogGrant.Request(function(ok,n)
                    if IsValid(grant) then grant:SetEnabled(true) end
                    local msg=ok and (UT().done..string.format(" +%d / +%d / +%d",n.maps,n.enemies,n.weapons)) or UT().failed
                    notification.AddLegacy(msg,ok and NOTIFY_GENERIC or NOTIFY_ERROR,4)
                end)
                if not started then grant:SetEnabled(true) end
            end
            local read=panel:Button(UT().read)
            read.DoClick=function() utilityAction("ReadAllMessages") end
            local clear=panel:Button(UT().clear)
            clear.DoClick=function()
                local t=UT()
                Derma_Query(t.confirm,t.title,t.yes,function() utilityAction("ClearMessages") end,t.no,function()end)
            end
        end)
    end)
    cvars.RemoveChangeCallback("netricsa_classic_native","Netricsa_OriginalInterfaceSwitch")
    cvars.AddChangeCallback("netricsa_classic_native",function(_,old,new)
        if old==new or not STYLES or not NetricsaStyle then return end
        local supported={Revolution=true,TFE=true,TSE=true,Red=true,Orange=true,Yellow=true,WX2=true,["TFE-HD"]=true,["TSE-HD"]=true,["NE-HD"]=true,SSEE=true,BFE=true,SSXBOX=true,SSA=true,SS2=true,BD=true,["Next Encounter"]=true,Oblivion=true}
        for name,style in pairs(STYLES) do
            if style==NetricsaStyle and supported[name] then
                if NetricsaMain and NetricsaMain.CloseInterface then NetricsaMain.CloseInterface() end
                break
            end
        end
    end,"Netricsa_OriginalInterfaceSwitch")
    cvars.RemoveChangeCallback("netricsa_enabled","Netricsa_EnableSwitch")
    cvars.AddChangeCallback("netricsa_enabled",function(_,old,new)
        if old==new then return end
        if tonumber(new)==0 then
            if NetricsaData then NetricsaData.showScan=false end
            if NetricsaMain and NetricsaMain.CloseInterface then NetricsaMain.CloseInterface() end
        elseif NetricsaData and NetricsaData.ResumeDiscovery then
            NetricsaData.ResumeDiscovery()
        end
    end,"Netricsa_EnableSwitch")

end