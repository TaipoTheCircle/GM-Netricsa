if CLIENT then
    local scanPromptNPC = nil      -- теперь это Entity, а не строка
    local scanPromptTime = 0
    local lastScanKeyPress = 0

    local function GetNetricsaCardClass(npc)
        local class = npc:GetClass()
        if class == "npc_combine_s" and string.lower(npc:GetModel() or "") == "models/player/ndord/automaton_soldier_npc.mdl" then
            return "npc_automaton"
        end
        return class
    end

    -- Net handlers
    net.Receive("Netricsa_ShowScanPrompt", function()
        if NetricsaIsEnabled and not NetricsaIsEnabled() then scanPromptNPC=nil return end
        local entIndex = net.ReadUInt(16)
        local ent = Entity(entIndex)
        if not IsValid(ent) then return end
        local class = GetNetricsaCardClass(ent)
        local key = GetNPCAliasKey and GetNPCAliasKey(class) or class
        if NetricsaData and NetricsaData.ENEMIES and NetricsaData.ENEMIES[key] then scanPromptNPC=nil return end
        scanPromptNPC = ent
        scanPromptTime = CurTime()
    end)

    net.Receive("Netricsa_HideScanPrompt", function()
        scanPromptNPC = nil
    end)

    -- Функция получения клавиши сканирования
    local function GetScanKey()
        local key = GetConVar("netricsa_scan_key"):GetString()
        if key == "" then key = "E" end
        return input.GetKeyCode(key:lower()) or KEY_E
    end

    -- Отрисовка подсказки (только когда смотрим на NPC)
    hook.Add("HUDPaint", "Netricsa_ScanPrompt", function()
        if NetricsaIsEnabled and not NetricsaIsEnabled() then scanPromptNPC=nil return end
        if IsValid(NetricsaFrame) and NetricsaFrame:IsVisible() then
            return
        end

        if not IsValid(scanPromptNPC) then return end

        local alpha = math.abs(math.sin(CurTime() * 3)) * 255
        local style = NetricsaStyle or STYLES.Revolution
        local scanColor = Color(style.color.r, style.color.g, style.color.b, alpha)

        local keyName = GetConVar("netricsa_scan_key"):GetString()
        if keyName == "" then keyName = "E" end

        local text = L("ui", "scan_prompt"):format(keyName:upper())

        draw.SimpleText(text, "NetricsaBig", ScrW() / 2, ScrH() - 100,
            scanColor, TEXT_ALIGN_CENTER)

        -- Подсказка - какой NPC сканируется
        local npcClass = GetNetricsaCardClass(scanPromptNPC)
        local displayName = NetricsaData.GetEnemyDisplayName(npcClass) or npcClass
        draw.SimpleText(displayName, "NetricsaText", ScrW() / 2, ScrH() - 130,
            scanColor, TEXT_ALIGN_CENTER)
    end)

    -- Обработка нажатия клавиши сканирования
    hook.Add("Think", "Netricsa_ScanInput", function()
        if NetricsaIsEnabled and not NetricsaIsEnabled() then scanPromptNPC=nil return end
        if IsValid(NetricsaFrame) and NetricsaFrame:IsVisible() then
            return
        end

        if not IsValid(scanPromptNPC) then return end

        local scanKey = GetScanKey()

        if input.IsKeyDown(scanKey) and CurTime() - lastScanKeyPress > 0.5 then
            lastScanKeyPress = CurTime()

            -- Отправляем запрос на сканирование (EntIndex вместо класса)
            net.Start("Netricsa_ScanNPC")
                net.WriteUInt(scanPromptNPC:EntIndex(), 16)
            net.SendToServer()

            surface.PlaySound("netricsa/button_ssm_press.wav")
            NetricsaData.showScan = true
            timer.Simple(2, function()
                NetricsaData.showScan = false
            end)
        end
    end)
end