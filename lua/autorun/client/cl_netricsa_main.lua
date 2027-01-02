if CLIENT then
    local NetricsaFrame
    local contentPanel

function OpenNetricsa()
    if NetricsaIsEnabled and not NetricsaIsEnabled() then return end
    if IsValid(NetricsaFrame) then
        if NetricsaFrame._classicOpening or NetricsaFrame._classicClosing or NetricsaFrame._bfeClosing then return end
        NetricsaFrame:SetVisible(true)
        
        -- 🔹 Скрываем системный курсор
        NetricsaFrame:MakePopup()
        
        -- 🔹 ОБНОВЛЯЕМ СТАТИСТИКУ ПРИ ПОВТОРНОМ ОТКРЫТИИ
        if _G.NetricsaCurrentTab == L("tabs","statistics") then
            print("[Netricsa] Refreshing statistics tab on reopen")
            NetricsaTabs.SwitchTab(L("tabs","statistics"))
        end
        
        -- 🔹 ПРИНУДИТЕЛЬНО ОБНОВЛЯЕМ СТАТИСТИКУ ПРИ ОТКРЫТИИ
        timer.Simple(0.5, function()
            if stats_totalEnemies == 0 then
                print("[Netricsa] Requesting stats update on open")
                RunConsoleCommand("netricsa_check")
            end
        end)
        return
    end

    -- 🔹 ПРОВЕРКА В НАЧАЛЕ ФУНКЦИИ
    if not NetricsaTabs then
        print("[Netricsa] ERROR: NetricsaTabs not loaded! Loading tabs first...")
        include("cl_netricsa_tabs.lua")
        if not NetricsaTabs then
            print("[Netricsa] FATAL: Cannot load NetricsaTabs!")
            return
        end
    end

    NetricsaFrame = vgui.Create("DFrame")
    _G.NetricsaFrame = NetricsaFrame
    NetricsaFrame:SetSize(ScrW(), ScrH())
    NetricsaFrame:SetPos(0, 0)
    NetricsaFrame:ShowCloseButton(false)
    NetricsaFrame:SetTitle("")
    NetricsaFrame:SetDraggable(false)
    NetricsaFrame:MakePopup()
    if not (NetricsaStartMessage and NetricsaStartMessage.Prepare(NetricsaFrame)) then
        if NetricsaResume then NetricsaResume.Prepare(NetricsaFrame) end
    end
    if NetricsaNext and NetricsaNext.IsActive() then
        contentPanel=NetricsaNext.BuildFrame(NetricsaFrame,function(which,value)
            NetricsaClassic.Remember(_G.NetricsaCurrentTab)
            if which=="style" then SetNetricsaStyle(value) else CurrentLang=value;SaveLanguage(value) end
            if IsValid(NetricsaFrame) then NetricsaFrame:Remove() end
            NetricsaFrame=nil
            OpenNetricsa()
        end)
        _G.NetricsaContentPanel=contentPanel;NetricsaMain.contentPanel=contentPanel
        if NetricsaResume then NetricsaResume.Attach(NetricsaFrame) end
        timer.Simple(.5,function() if IsValid(NetricsaFrame) then RunConsoleCommand("netricsa_check") end end)
        return
    end
    if NetricsaXbox and NetricsaXbox.IsActive() then
        contentPanel=NetricsaXbox.BuildFrame(NetricsaFrame,function(which,value)
            NetricsaClassic.Remember(_G.NetricsaCurrentTab)
            if which=="style" then SetNetricsaStyle(value) else CurrentLang=value;SaveLanguage(value) end
            if IsValid(NetricsaFrame) then NetricsaFrame:Remove() end
            NetricsaFrame=nil
            OpenNetricsa()
        end)
        _G.NetricsaContentPanel=contentPanel;NetricsaMain.contentPanel=contentPanel
        if NetricsaResume then NetricsaResume.Attach(NetricsaFrame) end
        timer.Simple(.5,function() if IsValid(NetricsaFrame) then RunConsoleCommand("netricsa_check") end end)
        return
    end
    if NetricsaAdvance and NetricsaAdvance.IsActive() then
        contentPanel=NetricsaAdvance.BuildFrame(NetricsaFrame,function(which,value)
            NetricsaClassic.Remember(_G.NetricsaCurrentTab)
            if which=="style" then SetNetricsaStyle(value) else CurrentLang=value;SaveLanguage(value) end
            if IsValid(NetricsaFrame) then NetricsaFrame:Remove() end
            NetricsaFrame=nil
            OpenNetricsa()
        end)
        _G.NetricsaContentPanel=contentPanel;NetricsaMain.contentPanel=contentPanel
        if NetricsaResume then NetricsaResume.Attach(NetricsaFrame) end
        timer.Simple(.5,function() if IsValid(NetricsaFrame) then RunConsoleCommand("netricsa_check") end end)
        return
    end
    if NetricsaBogusDetour and NetricsaBogusDetour.IsActive() then
        contentPanel=NetricsaBogusDetour.BuildFrame(NetricsaFrame,function(which,value)
            NetricsaClassic.Remember(_G.NetricsaCurrentTab)
            if which=="style" then SetNetricsaStyle(value) else CurrentLang=value;SaveLanguage(value) end
            if IsValid(NetricsaFrame) then NetricsaFrame:Remove() end
            NetricsaFrame=nil
            OpenNetricsa()
        end)
        _G.NetricsaContentPanel=contentPanel;NetricsaMain.contentPanel=contentPanel
        if NetricsaResume then NetricsaResume.Attach(NetricsaFrame) end
        timer.Simple(.5,function() if IsValid(NetricsaFrame) then RunConsoleCommand("netricsa_check") end end)
        return
    end
    if NetricsaBuild and NetricsaBuild.IsActive() then
        contentPanel=NetricsaBuild.BuildFrame(NetricsaFrame,function(which,value)
            if which=="style" then SetNetricsaStyle(value) else CurrentLang=value;SaveLanguage(value) end
            if IsValid(NetricsaFrame) then NetricsaFrame:Remove() end
            NetricsaFrame=nil
            OpenNetricsa()
        end)
        _G.NetricsaContentPanel=contentPanel;NetricsaMain.contentPanel=contentPanel
        if NetricsaResume then NetricsaResume.Attach(NetricsaFrame) end
        timer.Simple(.5,function() if IsValid(NetricsaFrame) then RunConsoleCommand("netricsa_check") end end)
        return
    end
    if NetricsaIHRB and NetricsaIHRB.IsActive() then
        contentPanel=NetricsaIHRB.BuildFrame(NetricsaFrame,function(which,value)
            NetricsaClassic.Remember(_G.NetricsaCurrentTab)
            if which=="style" then SetNetricsaStyle(value) else CurrentLang=value;SaveLanguage(value) end
            if IsValid(NetricsaFrame) then NetricsaFrame:Remove() end
            NetricsaFrame=nil
            OpenNetricsa()
        end)
        _G.NetricsaContentPanel=contentPanel;NetricsaMain.contentPanel=contentPanel
        local restoreTab=NetricsaClassic.TakeTab()
        NetricsaTabs.SwitchTab(L("tabs",restoreTab or "tactical"))
        if NetricsaResume then NetricsaResume.Attach(NetricsaFrame) end
        timer.Simple(0.5,function() RunConsoleCommand("netricsa_check") end)
        return
    end
    if NetricsaMediEvil and NetricsaMediEvil.IsActive() then
        contentPanel=NetricsaMediEvil.BuildFrame(NetricsaFrame,function(which,value)
            NetricsaClassic.Remember(_G.NetricsaCurrentTab)
            if which=="style" then SetNetricsaStyle(value) else CurrentLang=value;SaveLanguage(value) end
            if IsValid(NetricsaFrame) then NetricsaFrame:Remove() end
            NetricsaFrame=nil
            OpenNetricsa()
        end)
        _G.NetricsaContentPanel=contentPanel;NetricsaMain.contentPanel=contentPanel
        local restoreTab=NetricsaClassic.TakeTab()
        NetricsaTabs.SwitchTab(L("tabs",restoreTab or "enemies"))
        if NetricsaResume then NetricsaResume.Attach(NetricsaFrame) end
        timer.Simple(0.5,function() RunConsoleCommand("netricsa_check") end)
        return
    end
    if NetricsaHLNative and NetricsaHLNative.IsActive() then
        contentPanel=NetricsaHLNative.BuildFrame(NetricsaFrame,function(which,value)
            NetricsaClassic.Remember(_G.NetricsaCurrentTab)
            if which=="style" then SetNetricsaStyle(value) else CurrentLang=value;SaveLanguage(value) end
            if IsValid(NetricsaFrame) then NetricsaFrame:Remove() end
            NetricsaFrame=nil
            OpenNetricsa()
        end)
        _G.NetricsaContentPanel=contentPanel;NetricsaMain.contentPanel=contentPanel
        local restoreTab=NetricsaClassic.TakeTab()
        NetricsaTabs.SwitchTab(L("tabs",restoreTab or "tactical"))
        if NetricsaResume then NetricsaResume.Attach(NetricsaFrame) end
        timer.Simple(0.5,function() RunConsoleCommand("netricsa_check") end)
        return
    end
    if NetricsaQ4Native and NetricsaQ4Native.IsActive() then
        contentPanel=NetricsaQ4Native.BuildFrame(NetricsaFrame,function(which,value)
            NetricsaClassic.Remember(_G.NetricsaCurrentTab)
            if which=="style" then SetNetricsaStyle(value) else CurrentLang=value;SaveLanguage(value) end
            if IsValid(NetricsaFrame) then NetricsaFrame:Remove() end
            NetricsaFrame=nil
            OpenNetricsa()
        end)
        _G.NetricsaContentPanel=contentPanel;NetricsaMain.contentPanel=contentPanel
        local restoreTab=NetricsaClassic.TakeTab()
        NetricsaTabs.SwitchTab(L("tabs",restoreTab or "tactical"))
        if NetricsaResume then NetricsaResume.Attach(NetricsaFrame) end
        timer.Simple(0.5,function() RunConsoleCommand("netricsa_check") end)
        return
    end
    if NetricsaSS2 and NetricsaSS2.IsActive() then
        contentPanel=NetricsaSS2.BuildFrame(NetricsaFrame,function(which,value)
            NetricsaClassic.Remember(_G.NetricsaCurrentTab)
            if which=="style" then SetNetricsaStyle(value) else CurrentLang=value;SaveLanguage(value) end
            if IsValid(NetricsaFrame) then NetricsaFrame:Remove() end
            NetricsaFrame=nil
            OpenNetricsa()
        end)
        _G.NetricsaContentPanel=contentPanel;NetricsaMain.contentPanel=contentPanel
        local restoreTab=NetricsaClassic.TakeTab()
        NetricsaTabs.SwitchTab(L("tabs",restoreTab or "tactical"))
        if NetricsaResume then NetricsaResume.Attach(NetricsaFrame) end
        timer.Simple(0.5,function() RunConsoleCommand("netricsa_check") end)
        return
    end
    if NetricsaAraxer and NetricsaAraxer.IsActive() then
        contentPanel=NetricsaAraxer.BuildFrame(NetricsaFrame,function(which,value)
            NetricsaClassic.Remember(_G.NetricsaCurrentTab)
            if which=="style" then SetNetricsaStyle(value) else CurrentLang=value;SaveLanguage(value) end
            if IsValid(NetricsaFrame) then NetricsaFrame:Remove() end
            NetricsaFrame=nil
            OpenNetricsa()
        end)
        _G.NetricsaContentPanel=contentPanel;NetricsaMain.contentPanel=contentPanel
        local restoreTab=NetricsaClassic.TakeTab()
        NetricsaTabs.SwitchTab(L("tabs",restoreTab or "enemies"))
        if NetricsaResume then NetricsaResume.Attach(NetricsaFrame) end
        timer.Simple(0.5,function() RunConsoleCommand("netricsa_check") end)
        return
    end
    if NetricsaOblivion and NetricsaOblivion.IsActive() then
        contentPanel=NetricsaOblivion.BuildFrame(NetricsaFrame,function(which,value)
            NetricsaClassic.Remember(_G.NetricsaCurrentTab)
            if which=="style" then SetNetricsaStyle(value) else CurrentLang=value;SaveLanguage(value) end
            if IsValid(NetricsaFrame) then NetricsaFrame:Remove() end
            NetricsaFrame=nil
            OpenNetricsa()
        end)
        _G.NetricsaContentPanel=contentPanel;NetricsaMain.contentPanel=contentPanel
        local restoreTab=NetricsaClassic.TakeTab()
        NetricsaTabs.SwitchTab(L("tabs",restoreTab or "enemies"))
        if NetricsaResume then NetricsaResume.Attach(NetricsaFrame) end
        timer.Simple(0.5,function() RunConsoleCommand("netricsa_check") end)
        return
    end
    if NetricsaShatterverse and NetricsaShatterverse.IsActive() then
        contentPanel=NetricsaShatterverse.BuildFrame(NetricsaFrame,function(which,value)
            NetricsaClassic.Remember(_G.NetricsaCurrentTab)
            if which=="style" then SetNetricsaStyle(value) else CurrentLang=value;SaveLanguage(value) end
            if IsValid(NetricsaFrame) then NetricsaFrame:Remove() end
            NetricsaFrame=nil
            OpenNetricsa()
        end)
        _G.NetricsaContentPanel=contentPanel;NetricsaMain.contentPanel=contentPanel
        local restoreTab=NetricsaClassic.TakeTab()
        NetricsaTabs.SwitchTab(L("tabs",restoreTab or "enemies"))
        if NetricsaResume then NetricsaResume.Attach(NetricsaFrame) end
        timer.Simple(0.5,function() RunConsoleCommand("netricsa_check") end)
        return
    end
    if NetricsaSuffering and NetricsaSuffering.IsActive() then
        contentPanel=NetricsaSuffering.BuildFrame(NetricsaFrame,function(which,value)
            NetricsaClassic.Remember(_G.NetricsaCurrentTab)
            if which=="style" then SetNetricsaStyle(value) else CurrentLang=value;SaveLanguage(value) end
            if IsValid(NetricsaFrame) then NetricsaFrame:Remove() end
            NetricsaFrame=nil
            OpenNetricsa()
        end)
        _G.NetricsaContentPanel=contentPanel;NetricsaMain.contentPanel=contentPanel
        local restoreTab=NetricsaClassic.TakeTab()
        NetricsaTabs.SwitchTab(L("tabs",restoreTab or "enemies"))
        if NetricsaResume then NetricsaResume.Attach(NetricsaFrame) end
        timer.Simple(0.5,function() RunConsoleCommand("netricsa_check") end)
        return
    end
    if NetricsaSomeoneFishy and NetricsaSomeoneFishy.IsActive() then
        contentPanel=NetricsaSomeoneFishy.BuildFrame(NetricsaFrame,function(which,value)
            NetricsaClassic.Remember(_G.NetricsaCurrentTab)
            if which=="style" then SetNetricsaStyle(value) else CurrentLang=value;SaveLanguage(value) end
            if IsValid(NetricsaFrame) then NetricsaFrame:Remove() end
            NetricsaFrame=nil
            OpenNetricsa()
        end)
        _G.NetricsaContentPanel=contentPanel;NetricsaMain.contentPanel=contentPanel
        local restoreTab=NetricsaClassic.TakeTab()
        NetricsaTabs.SwitchTab(L("tabs",restoreTab or "enemies"))
        if NetricsaResume then NetricsaResume.Attach(NetricsaFrame) end
        timer.Simple(0.5,function() RunConsoleCommand("netricsa_check") end)
        return
    end
    if NetricsaJackoverse and NetricsaJackoverse.IsActive() then
        contentPanel=NetricsaJackoverse.BuildFrame(NetricsaFrame,function(which,value)
            NetricsaClassic.Remember(_G.NetricsaCurrentTab)
            if which=="style" then SetNetricsaStyle(value) else CurrentLang=value;SaveLanguage(value) end
            if IsValid(NetricsaFrame) then NetricsaFrame:Remove() end
            NetricsaFrame=nil
            OpenNetricsa()
        end)
        _G.NetricsaContentPanel=contentPanel;NetricsaMain.contentPanel=contentPanel
        local restoreTab=NetricsaClassic.TakeTab()
        NetricsaTabs.SwitchTab(L("tabs",restoreTab or "enemies"))
        if NetricsaResume then NetricsaResume.Attach(NetricsaFrame) end
        timer.Simple(0.5,function() RunConsoleCommand("netricsa_check") end)
        return
    end
    if NetricsaPrototype and NetricsaPrototype.IsActive() then
        contentPanel=NetricsaPrototype.BuildFrame(NetricsaFrame,function(which,value)
            NetricsaClassic.Remember(_G.NetricsaCurrentTab)
            if which=="style" then SetNetricsaStyle(value) else CurrentLang=value;SaveLanguage(value) end
            if IsValid(NetricsaFrame) then NetricsaFrame:Remove() end
            NetricsaFrame=nil
            OpenNetricsa()
        end)
        _G.NetricsaContentPanel=contentPanel;NetricsaMain.contentPanel=contentPanel
        local restoreTab=NetricsaClassic.TakeTab()
        NetricsaTabs.SwitchTab(L("tabs",restoreTab or "enemies"))
        if NetricsaResume then NetricsaResume.Attach(NetricsaFrame) end
        timer.Simple(0.5,function() RunConsoleCommand("netricsa_check") end)
        return
    end
    if NetricsaAlpha and NetricsaAlpha.IsActive() then
        contentPanel=NetricsaAlpha.BuildFrame(NetricsaFrame,function(which,value)
            NetricsaClassic.Remember(_G.NetricsaCurrentTab)
            if which=="style" then SetNetricsaStyle(value) else CurrentLang=value;SaveLanguage(value) end
            if IsValid(NetricsaFrame) then NetricsaFrame:Remove() end
            NetricsaFrame=nil
            OpenNetricsa()
        end)
        _G.NetricsaContentPanel=contentPanel;NetricsaMain.contentPanel=contentPanel
        local restoreTab=NetricsaClassic.TakeTab()
        NetricsaTabs.SwitchTab(L("tabs",restoreTab or "enemies"))
        if NetricsaResume then NetricsaResume.Attach(NetricsaFrame) end
        timer.Simple(0.5,function() RunConsoleCommand("netricsa_check") end)
        return
    end
    if NetricsaClassic.IsActive() then NetricsaFrame._classicOpeningUntil=RealTime()+1 end
    
    -- 🔹 СКРЫВАЕМ СИСТЕМНЫЙ КУРСОР
    -- MakePopup owns this frame input.


        local gridMat = Material(NetricsaStyle.grid or "netricsa/grid.png", "noclamp smooth")
        NetricsaFrame.Paint = function(self, w, h)
            if NetricsaBFE.IsActive() then NetricsaBFE.Background(w,h); return
            elseif NetricsaClassic.IsActive() then NetricsaClassic.Clouds(w,h,true) else
                surface.SetDrawColor(255, 255, 255, 255)
                surface.SetMaterial(gridMat)
                surface.DrawTexturedRect(0, 0, w, h)
            end
            if NetricsaHD and NetricsaHD.IsActive() then NetricsaHD.Header(w,h); return end
            if self._classicOpening or self._classicClosing then return end -- clouds alone during panel travel
            local style = NetricsaStyle or STYLES.Revolution
            -- Получаем имя игрока
local ply = LocalPlayer()
local playerName = "Unknown"
if IsValid(ply) then
    playerName = ply:Name()
end

-- Выбираем нужный текст в зависимости от языка
local versionText
if CurrentLang == "ru" then
    versionText = string.format(L("ui","version_personal"), playerName)
else
    versionText = string.format(L("ui","version_personal"), playerName)
end

if NetricsaClassic.IsActive() then
    local x,y,w,h=NetricsaClassic.HeaderRects(w)
    NetricsaClassic.HeaderBox(x,y,w,h)
end
draw.SimpleText(versionText, NetricsaBFE.Font("title"), 20, 10, style.color, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end

    local exitBtn = vgui.Create("DButton", NetricsaFrame)
    exitBtn:SetText("")
    exitBtn:SetSize(40, 40)
    exitBtn:SetPos(ScrW() - 50, 10)
    if NetricsaClassic.IsActive() then
        local _,_,_,_,x,y,w,h=NetricsaClassic.HeaderRects(ScrW())
        exitBtn:SetSize(w,h); exitBtn:SetPos(x,y)
    end

    exitBtn.DoClick = function()
        if NetricsaFrame._classicClosing then return end
        -- Classic centralizes this event at final close; other layouts keep their original path.
        if not NetricsaFrame._classicNativeClose and not NetricsaFrame._bfeNativeClose then hook.Run("OnNetricsaClosed") end
        -- 🔹 ВОЗВРАЩАЕМ СИСТЕМНЫЙ КУРСОР
        -- Closing the popup releases its own input.
        NetricsaFrame:Close()
    end

        exitBtn.Paint = function(self, w, h)
            if NetricsaClassic.IsActive() then
                NetricsaClassic.Box(w,h,false)
                local names={ru="Выход",fr="Sortie",de="Ende",en="Exit"}
                draw.SimpleText(names[CurrentLang] or "Exit",NetricsaBFE.Font("title"),w/2,h/2,NetricsaClassic.NavColor(false,self:IsHovered()),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
                return
            end
            local style = NetricsaStyle or STYLES.Revolution
            local mat = Material(style.exit or "netricsa/exit_bg.png", "noclamp smooth")
            surface.SetDrawColor(255, 255, 255, 255)
            surface.SetMaterial(mat)
            surface.DrawTexturedRect(0, 0, w, h)
        end

        local leftPanel = vgui.Create("DPanel", NetricsaFrame)
        leftPanel:SetPos(20, 60)
        leftPanel:SetSize(250, ScrH() - 80)
        if NetricsaClassic.IsActive() then leftPanel:SetPos(10,40); leftPanel:SetSize(NetricsaClassic.NavWidth(),NetricsaClassic.TopHeight()); leftPanel:SetZPos(5) end
        local leftMat = Material(NetricsaStyle.left or "netricsa/left_bg.png", "noclamp smooth")
        leftPanel.Paint = function(self, w, h)
            if NetricsaClassic.IsActive() then return end
            surface.SetDrawColor(255, 255, 255, 255)
            local bg = leftMat
            surface.SetMaterial(bg)
            surface.DrawTexturedRect(0, 0, w, h)
        end

        contentPanel = vgui.Create("DPanel", NetricsaFrame)
        contentPanel:SetPos(280, 60)
        contentPanel:SetSize(ScrW() - 300, ScrH() - 80)
        if NetricsaBFE.IsActive() then contentPanel:SetPos(0,0);contentPanel:SetSize(ScrW(),ScrH());contentPanel:SetZPos(1)
        elseif NetricsaClassic.IsActive() then contentPanel:SetPos(10,40); contentPanel:SetSize(ScrW()-20,ScrH()-50); contentPanel:SetZPos(1) end

        contentPanel.Paint = function(self, w, h)
            if NetricsaBFE.IsActive() or NetricsaClassic.IsActive() then return end
            local style = NetricsaStyle or STYLES.Revolution
            local bg = Material(style.content or style.text, "noclamp smooth")
            -- если content не указан → fallback на text

            surface.SetDrawColor(255, 255, 255, 255)
            surface.SetMaterial(bg)
            surface.DrawTexturedRect(0, 0, w, h)
        end

        -- Make contentPanel accessible globally for tabs BEFORE creating other elements
        _G.NetricsaContentPanel = contentPanel
        NetricsaMain.contentPanel = contentPanel
        print("[Netricsa] contentPanel created and set globally:", contentPanel and "valid" or "nil")

        -- вспомогательные функции
        local currentTab = L("tabs","strategic")
    local function OpenStatistics()
            NetricsaTabs.SwitchTab(L("tabs","statistics"))
            currentTab = L("tabs","statistics")
            _G.NetricsaCurrentTab = currentTab
        end

        -- Update currentTab when switching tabs
        local function UpdateCurrentTab(tabName)
            currentTab = tabName
            _G.NetricsaCurrentTab = currentTab
        end

        local function OpenNext(tab)
            if tab == "maps" then
                local keys = table.GetKeys(NetricsaData.SAVED_MAPS)
                table.sort(keys)
                local cur = contentPanel.CurrentMap
                local idx = table.KeyFromValue(keys, cur) or 0
                local nextKey = keys[(idx % #keys) + 1]
                -- Find the correct button in the map list panel
                local mapListPanel = contentPanel:GetChildren()[1] -- Assuming first child is map list
                if mapListPanel and mapListPanel:GetChildren()[1] then -- Scroll panel
                    for _, btn in pairs(mapListPanel:GetChildren()[1]:GetChildren()) do
                        if btn.DoClick and string.find(tostring(btn.DoClick), nextKey) then
                            btn:DoClick()
                            break
                        end
                    end
                end
            elseif tab == L("tabs","enemies") then
                local keys = table.GetKeys(NetricsaData.ENEMIES)
                local cur = contentPanel.CurrentEnemy
                local idx = table.KeyFromValue(keys, cur) or 0
                local nextKey = keys[(idx % #keys) + 1]
                -- Find the correct button in the enemy list panel
                local enemyListPanel = contentPanel:GetChildren()[1] -- Assuming first child is enemy list
                if enemyListPanel and enemyListPanel:GetChildren()[1] then -- Scroll panel
                    for _, btn in pairs(enemyListPanel:GetChildren()[1]:GetChildren()) do
                        if btn.DoClick and string.find(tostring(btn.DoClick), nextKey) then
                            btn:DoClick()
                            break
                        end
                    end
                end
            elseif tab == L("tabs","weapons") then
                local keys = table.GetKeys(NetricsaData.WEAPONS)
                local cur = contentPanel.CurrentWeapon
                local idx = table.KeyFromValue(keys, cur) or 0
                local nextKey = keys[(idx % #keys) + 1]
                -- Find the correct button in the weapon list panel
                local weaponListPanel = contentPanel:GetChildren()[1] -- Assuming first child is weapon list
                if weaponListPanel and weaponListPanel:GetChildren()[1] then -- Scroll panel
                    for _, btn in pairs(weaponListPanel:GetChildren()[1]:GetChildren()) do
                        if btn.DoClick and string.find(tostring(btn.DoClick), nextKey) then
                            btn:DoClick()
                            break
                        end
                    end
                end
            end
        end

        -- ловим нажатия клавиш
        NetricsaUIPause.AddThink("NetricsaHotkeys", function()
            if not IsValid(NetricsaFrame) or not NetricsaFrame:IsVisible() or NetricsaFrame._classicOpening or NetricsaFrame._classicClosing or NetricsaFrame._bfeClosing then return end

            if input.WasKeyPressed(KEY_F2) then
                OpenStatistics()
            elseif input.WasKeyPressed(KEY_F3) then
                if NetricsaHD and NetricsaHD.IsActive() then NetricsaHD.ReadNext(contentPanel); return end
                if _G.NetricsaCurrentTab == L("tabs","strategic") then OpenNext("maps")
                elseif _G.NetricsaCurrentTab == L("tabs","enemies") then OpenNext(L("tabs","enemies"))
                elseif _G.NetricsaCurrentTab == L("tabs","weapons") then OpenNext(L("tabs","weapons"))
                end
            end
        end)

        local tabs = {
            L("tabs","tactical"),
            L("tabs","strategic"),
            L("tabs","weapons"),
            L("tabs","enemies"),
            L("tabs","fractions"),
            L("tabs","planets"),
            L("tabs","statistics")
        }

for i, name in ipairs(tabs) do
    local btn = vgui.Create("DButton", leftPanel)
    btn._bfeNavIndex=i
    btn:SetText(NetricsaHD and NetricsaHD.IsActive() and "" or name)
    btn:SetSize(230,40)
    btn:SetPos(10, (i-1)*45 + 10)
    if NetricsaClassic.IsActive() then btn:SetSize(NetricsaClassic.NavWidth(),NetricsaClassic.NavRow()-2); btn:SetPos(0,(i-1)*NetricsaClassic.NavRow()) end
    btn:SetFont(NetricsaBFE.Font("text"))
    btn.Paint = function(self, w, h)
        if NetricsaHD and NetricsaHD.IsActive() then
            NetricsaClassic.Box(w,h,false)
            local unread=NetricsaData.GetUnreadCount(name)
            local label=name..(unread>0 and " ("..unread..")" or "")
            local c=NetricsaHD.IsBeta and NetricsaHD.IsBeta() and NetricsaHD.BetaNavigationColor(name,_G.NetricsaCurrentTab==name,self:IsHovered()) or NetricsaClassic.NavColor(_G.NetricsaCurrentTab==name,self:IsHovered())
            NetricsaHD.DrawText(label,"NetricsaHDNav",w-5,h/2,c,TEXT_ALIGN_RIGHT,TEXT_ALIGN_CENTER)
            return
        end
        if NetricsaClassic.IsActive() then
            NetricsaClassic.Box(w,h,false)
            self:SetTextColor(NetricsaClassic.NavColor(_G.NetricsaCurrentTab==name,self:IsHovered()))
        else
            self:SetTextColor(NetricsaStyle.color)
        end
        local unread = NetricsaData.GetUnreadCount(name)
        if unread > 0 then
            draw.SimpleText("("..unread..")", NetricsaBFE.Font("text"), w-10, h/2, Color(255,0,0), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end
    
    local function OnClick()
        print("[Netricsa] Switching to tab:", name)
        if NetricsaBFE.IsActive() then NetricsaBFE.DismissMenu(NetricsaFrame) end
        NetricsaTabs.SwitchTab(name)
        UpdateCurrentTab(name)
        print("[Netricsa] Tab switched to:", name)
    end
    
    -- 🔹 ДОБАВЛЯЕМ ЗВУКИ
    btn.OnCursorEntered = function(self)
        surface.PlaySound("netricsa/button_ssm.wav")
    end
    
    btn.DoClick = function()
        surface.PlaySound("netricsa/button_ssm_press.wav")
        OnClick()
    end
end

        -- Кнопка стилей
        local styleBtn = vgui.Create("DButton", leftPanel)
        styleBtn._bfeNavIndex=#tabs+1
        styleBtn:SetText(NetricsaHD and NetricsaHD.IsActive() and "" or L("ui","styles"))
        styleBtn:SetSize(230,40)
        styleBtn:SetPos(10, (#tabs)*45 + 20)
        if NetricsaClassic.IsActive() then styleBtn:SetSize(NetricsaClassic.NavWidth(),NetricsaClassic.NavRow()-2); styleBtn:SetPos(0,#tabs*NetricsaClassic.NavRow()) end
        styleBtn:SetFont(NetricsaBFE.Font("text"))
        styleBtn:SetTextColor(NetricsaStyle.color)

        styleBtn.Paint = function(self, w, h)
            if NetricsaHD and NetricsaHD.IsActive() then
                NetricsaClassic.Box(w,h,false)
                NetricsaHD.DrawText(L("ui","styles"),"NetricsaHDNav",w-5,h/2,NetricsaClassic.NavColor(false,self:IsHovered()),TEXT_ALIGN_RIGHT,TEXT_ALIGN_CENTER)
                return
            end
            if NetricsaClassic.IsActive() then NetricsaClassic.Box(w,h,false); self:SetTextColor(NetricsaClassic.NavColor(false,self:IsHovered())); return end
            -- только прозрачный фон (по сути ничего не рисуем)
            surface.SetDrawColor(0, 0, 0, 0)
            surface.DrawRect(0, 0, w, h)

            -- цвет текста остаётся
            self:SetTextColor(NetricsaStyle.color)
        end

        styleBtn.DoClick = function()
            local owner=NetricsaFrame
            local classicOwner=IsValid(owner) and (owner._classicNativeClose~=nil or owner._bfeNativeClose~=nil)
            if classicOwner and (owner._classicOpening or owner._classicClosing or owner._bfeClosing) then return end
            if not NetricsaBFE.PrepareMenu(owner,"styles") then return end
            local menu = DermaMenu()
            NetricsaClassic.OwnMenu(menu)
            for name, _ in pairs(STYLES) do
                menu:AddOption(name, function()
                    if classicOwner and (not IsValid(owner) or owner._classicOpening or owner._classicClosing or owner._bfeClosing) then return end
                    NetricsaClassic.Remember(_G.NetricsaCurrentTab)
                    SetNetricsaStyle(name)

                    -- если интерфейс открыт - пересоздаём его полностью, чтобы все материалы/панели взяли новый стиль
                    if IsValid(NetricsaFrame) then
                        NetricsaClassic.CloseOwnedMenu(NetricsaFrame)
                        NetricsaFrame:Remove()
                        NetricsaFrame = nil
                        if OpenNetricsa then
                            OpenNetricsa()
                        end
                    end
                end)
            end
            NetricsaBFE.OpenMenu(menu,styleBtn)
        end
        if NetricsaClassic.IsActive() or NetricsaBFE.IsActive() then AddSounds(styleBtn) else NetricsaUtils.EnhanceButton(styleBtn) end

        -- Кнопка выбора языка (внизу)
        local langBtn = vgui.Create("DButton", leftPanel)
        langBtn._bfeNavIndex=#tabs+2
        langBtn:Dock(NetricsaBFE.IsActive() and NODOCK or BOTTOM)
        langBtn:DockMargin(10, 10, 10, 10)
        langBtn:SetTall(40)
        if NetricsaClassic.IsActive() then langBtn:Dock(NODOCK); langBtn:DockMargin(0,0,0,0); langBtn:SetSize(NetricsaClassic.NavWidth(),NetricsaClassic.NavRow()-2); langBtn:SetPos(0,(#tabs+1)*NetricsaClassic.NavRow()) end
        langBtn:SetText(NetricsaHD and NetricsaHD.IsActive() and "" or L("ui","language"))
        langBtn:SetFont(NetricsaBFE.Font("text"))
        langBtn:SetTextColor(NetricsaStyle.color)

        langBtn.Paint = function(self, w, h)
            if NetricsaHD and NetricsaHD.IsActive() then
                NetricsaClassic.Box(w,h,false)
                NetricsaHD.DrawText(L("ui","language"),"NetricsaHDNav",w-5,h/2,NetricsaClassic.NavColor(false,self:IsHovered()),TEXT_ALIGN_RIGHT,TEXT_ALIGN_CENTER)
                return
            end
            if NetricsaClassic.IsActive() then NetricsaClassic.Box(w,h,false); self:SetTextColor(NetricsaClassic.NavColor(false,self:IsHovered())); return end
            surface.SetDrawColor(0, 0, 0, 0)
            surface.DrawRect(0, 0, w, h)
            self:SetTextColor(NetricsaStyle.color)
        end

        langBtn.DoClick = function()
            local owner=NetricsaFrame
            local classicOwner=IsValid(owner) and (owner._classicNativeClose~=nil or owner._bfeNativeClose~=nil)
            if classicOwner and (owner._classicOpening or owner._classicClosing or owner._bfeClosing) then return end
            if not NetricsaBFE.PrepareMenu(owner,"language") then return end
            local menu = DermaMenu()
            NetricsaClassic.OwnMenu(menu)
            for code,_ in pairs(LANGUAGES) do
                menu:AddOption(code:upper(), function()
                    if classicOwner and (not IsValid(owner) or owner._classicOpening or owner._classicClosing or owner._bfeClosing) then return end
                    NetricsaClassic.Remember(_G.NetricsaCurrentTab)
                    CurrentLang = code
                    SaveLanguage(code)
                    surface.PlaySound("netricsa/button_ssm_press.wav")
                    if IsValid(NetricsaFrame) then
                        NetricsaClassic.CloseOwnedMenu(NetricsaFrame)
                        NetricsaFrame:Remove()
                        NetricsaFrame = nil
                        if OpenNetricsa then
                            OpenNetricsa()
                        end
                    end
                end)
            end
            NetricsaBFE.OpenMenu(menu,langBtn)
        end
        if NetricsaClassic.IsActive() or NetricsaBFE.IsActive() then AddSounds(langBtn) else NetricsaUtils.EnhanceButton(langBtn) end

        -- Determine the default tab: first with unread messages, or strategic if all read
        local defaultTab = L("tabs","strategic")
        for _, tabName in ipairs(tabs) do
            if NetricsaData.GetUnreadCount(tabName) > 0 then
                defaultTab = tabName
                break
            end
        end

        local restoreTab=NetricsaClassic.TakeTab()
        if restoreTab then defaultTab=L("tabs",restoreTab) end
        print("[Netricsa] Initializing default tab: " .. defaultTab)
        -- Initialize tab immediately since contentPanel is now set
        print("[Netricsa] Immediate SwitchTab call")
        NetricsaTabs.SwitchTab(defaultTab)
        UpdateCurrentTab(defaultTab)
        print("[Netricsa] Default tab initialized")
        NetricsaBFE.SetupFrame(NetricsaFrame,leftPanel,contentPanel,exitBtn)
        if NetricsaResume then NetricsaResume.Attach(NetricsaFrame) end
        
        -- 🔹 ЗАПРАШИВАЕМ СТАТИСТИКУ ПРИ ОТКРЫТИИ NETRICSA
        timer.Simple(0.5, function()
            print("[Netricsa] Requesting stats on interface open")
            RunConsoleCommand("netricsa_check")
        end)
    end

    -- Expose
    NetricsaMain = {
        OpenNetricsa = OpenNetricsa,
        CloseInterface = function()
            if IsValid(NetricsaFrame) then
                if NetricsaResume then NetricsaResume.Save(NetricsaFrame) end
                NetricsaClassic.CloseOwnedMenu(NetricsaFrame)
                NetricsaFrame:Remove()
                NetricsaFrame=nil
                _G.NetricsaFrame=nil
            end
        end,
        RefreshInterface = function()
            if IsValid(NetricsaFrame) and NetricsaFrame:IsVisible() and not NetricsaFrame._classicClosing and not NetricsaFrame._bfeClosing and NetricsaTabs then
                if NetricsaNext and NetricsaNext.IsActive() then
                    if NetricsaNext.Refresh then NetricsaNext.Refresh() end
                    return
                end
                if NetricsaXbox and NetricsaXbox.IsActive() then
                    if NetricsaXbox.Refresh then NetricsaXbox.Refresh() end
                    return
                end
                if NetricsaAdvance and NetricsaAdvance.IsActive() then
                    if NetricsaAdvance.Refresh then NetricsaAdvance.Refresh() end
                    return
                end
                if NetricsaBogusDetour and NetricsaBogusDetour.IsActive() then
                    if NetricsaBogusDetour.Refresh then NetricsaBogusDetour.Refresh() end
                    return
                end
                if NetricsaBuild and NetricsaBuild.IsActive() then
                    if NetricsaBuild.Refresh then NetricsaBuild.Refresh() end
                    return
                end
                if NetricsaResume and NetricsaResume.Enabled() then
                    NetricsaClassic.Remember(_G.NetricsaCurrentTab)
                    NetricsaClassic.TakeTab()
                end
                NetricsaTabs.SwitchTab(_G.NetricsaCurrentTab or L("tabs","strategic"))
            end
        end,
        contentPanel = contentPanel,
        UpdateCurrentTab = UpdateCurrentTab
    }

    -- Make currentTab accessible globally
    _G.NetricsaCurrentTab = currentTab
end