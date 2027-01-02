if CLIENT then

function AddSounds(btn)
    if not IsValid(btn) then return end
    
    -- Звук при наведении
    btn.OnCursorEntered = function(self)
        surface.PlaySound("netricsa/button_ssm.wav")
    end
    
    -- Звук при клике (сохраняем старый DoClick)
    local oldClick = btn.DoClick
    btn.DoClick = function(self, ...)
        surface.PlaySound("netricsa/button_ssm_press.wav")
        if oldClick then oldClick(self, ...) end
    end
end
local function CodexInset(panel, list)
    if not (NetricsaShatterverse and NetricsaShatterverse.IsActive()) then return end
    local scale=math.min(ScrW()/1920,ScrH()/1080)
    local x=math.max(12,math.floor(28*scale+.5))
    local y=math.max(8,math.floor(16*scale+.5))
    if list then
        local outer=math.max(4,math.floor(8*scale+.5))
        panel:DockMargin(outer,outer,outer,0)
    end
    panel:DockPadding(x,y,x,y)
end
local function CodexWelcomePos()
    if NetricsaShatterverse and NetricsaShatterverse.IsActive() then
        local s=math.min(ScrW()/1920,ScrH()/1080)
        return math.max(16,math.floor(30*s+.5)),math.max(10,math.floor(18*s+.5))
    end
    return 20,10
end

    local function SwitchTab(tabName)
        if NetricsaNext and NetricsaNext.IsActive() and IsValid(_G.NetricsaFrame) and _G.NetricsaFrame._nextencounter then
            if NetricsaNext.OpenTab then NetricsaNext.OpenTab(tabName) end
            return
        end
        if NetricsaXbox and NetricsaXbox.IsActive() and IsValid(_G.NetricsaFrame) and _G.NetricsaFrame._xbox then
            if NetricsaXbox.OpenTab then NetricsaXbox.OpenTab(tabName) end
            return
        end
        if NetricsaAdvance and NetricsaAdvance.IsActive() and IsValid(_G.NetricsaFrame) and _G.NetricsaFrame._advance then
            if NetricsaAdvance.OpenTab then NetricsaAdvance.OpenTab(tabName) end
            return
        end
        if NetricsaBogusDetour and NetricsaBogusDetour.IsActive() and IsValid(_G.NetricsaFrame) and _G.NetricsaFrame._bogusdetour then
            if NetricsaBogusDetour.OpenTab then NetricsaBogusDetour.OpenTab(tabName) end
            return
        end
        if NetricsaBuild and NetricsaBuild.IsActive() and IsValid(_G.NetricsaFrame) and _G.NetricsaFrame._build then
            if NetricsaBuild.OpenTab then NetricsaBuild.OpenTab(tabName) end
            return
        end
        -- No new controls / card changes after a Classic close request.
        if IsValid(_G.NetricsaFrame) and (_G.NetricsaFrame._classicClosing or _G.NetricsaFrame._bfeClosing) then return end
        print("[Netricsa] SwitchTab called with:", tabName)
        local contentPanel = NetricsaMain.contentPanel or _G.NetricsaContentPanel
        print("[Netricsa] contentPanel:", contentPanel and "valid" or "nil")
        if not contentPanel then
            print("[Netricsa] ERROR: contentPanel is nil!")
            return
        end
        if NetricsaBFE.IsActive() and _G.NetricsaCurrentTab~=tabName then NetricsaBFE.DismissMenu(_G.NetricsaFrame) end
        _G.NetricsaCurrentTab = tabName
        if NetricsaResume and NetricsaResume.Enabled() then
            for _,k in ipairs({"tactical","strategic","weapons","enemies","fractions","planets","statistics"}) do
                if tabName==L("tabs",k) then NetricsaClassic.Record(k,nil);break end
            end
        end
        print("[Netricsa] Clearing contentPanel")
        contentPanel:Clear()
        contentPanel._hdList=nil;contentPanel._hdBottom=nil
        if NetricsaPrototype and NetricsaPrototype.IsActive() and NetricsaPrototype.BuildTab(contentPanel,tabName) then return end
        if NetricsaAlpha and NetricsaAlpha.IsActive() and NetricsaAlpha.BuildTab(contentPanel,tabName) then return end
        if NetricsaSuffering and NetricsaSuffering.IsActive() and NetricsaSuffering.BuildTab(contentPanel,tabName) then return end
        if NetricsaSomeoneFishy and NetricsaSomeoneFishy.IsActive() and NetricsaSomeoneFishy.BuildTab(contentPanel,tabName) then return end
        if NetricsaJackoverse and NetricsaJackoverse.IsActive() and NetricsaJackoverse.BuildTab(contentPanel,tabName) then return end
        if NetricsaIHRB and NetricsaIHRB.IsActive() and NetricsaIHRB.BuildTab(contentPanel,tabName) then return end
        if NetricsaMediEvil and NetricsaMediEvil.IsActive() and NetricsaMediEvil.BuildTab(contentPanel,tabName) then return end
        if NetricsaHLNative and NetricsaHLNative.IsActive() and NetricsaHLNative.BuildTab(contentPanel,tabName) then return end
        if NetricsaQ4Native and NetricsaQ4Native.IsActive() and NetricsaQ4Native.BuildTab(contentPanel,tabName) then return end
        if NetricsaSS2 and NetricsaSS2.IsActive() and NetricsaSS2.BuildTab(contentPanel,tabName) then return end
        if NetricsaAraxer and NetricsaAraxer.IsActive() and NetricsaAraxer.BuildTab(contentPanel,tabName) then return end
        if NetricsaOblivion and NetricsaOblivion.IsActive() and NetricsaOblivion.BuildTab(contentPanel,tabName) then return end
        if NetricsaShatterverse and NetricsaShatterverse.IsActive() and NetricsaShatterverse.BuildTab(contentPanel,tabName) then return end

        if tabName == L("tabs","tactical") then
            print("[Netricsa] Creating tactical tab content")

            local style = NetricsaStyle or STYLES.Revolution
            local bgMatText = Material(style.text, "noclamp smooth")
            local bgMatTac = Material(style.bg or "netricsa/bg_netricsa.png", "noclamp smooth")

            -- ВЕРХ: можно сделать список (как enemyListPanel)
            local listPanel = vgui.Create("DPanel", contentPanel)
            NetricsaUtils.NoBG(listPanel)
            listPanel:Dock(TOP)
            listPanel:SetTall(200)
            NetricsaBFE.TopPanel(listPanel)
            CodexInset(listPanel,true)
            local upMat = Material(NetricsaStyle.up or "netricsa/up_bg.png", "noclamp smooth")
            listPanel.Paint = function(self, w, h)
                if not NetricsaBFE.Panel(self,w,h,false) then
                    surface.SetDrawColor(255, 255, 255, 255)
                    surface.SetMaterial(upMat)
                    surface.DrawTexturedRect(0, 0, w, h)
                end
                local welcomeX,welcomeY=CodexWelcomePos()
                draw.SimpleText(L("ui","welcome"), NetricsaBFE.Font("title"), welcomeX, welcomeY, style.color, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            end

            local scroll = vgui.Create("DScrollPanel", listPanel)
            scroll:Dock(FILL)
            NetricsaBFE.StyleScroll(scroll)

            -- НИЗ: слева картинка bg_netricsa, справа описание
            local bottomPanel = vgui.Create("DPanel", contentPanel)
            if NetricsaHD and NetricsaHD.IsActive() then contentPanel._hdBottom=bottomPanel end
            NetricsaUtils.NoBG(bottomPanel)
            bottomPanel:Dock(FILL)
            bottomPanel:DockMargin(0, 10, 0, 0)

            -- слева bg_netricsa
            local imgPanel = vgui.Create("DPanel", bottomPanel)
            if NetricsaHD and NetricsaHD.IsActive() then bottomPanel._hdVisual=imgPanel end
            imgPanel:Dock(LEFT)
            imgPanel:SetWide(NetricsaClassic.PanelWidth(contentPanel))
            imgPanel.Paint = function(self, w, h)
                surface.SetDrawColor(255,255,255,255)
                surface.SetMaterial(bgMatTac)
                surface.DrawTexturedRect(0, 0, w, h)
            end

            -- справа текстовое описание
            local textPanel = vgui.Create("DPanel", bottomPanel)
            if NetricsaHD and NetricsaHD.IsActive() then bottomPanel._hdText=textPanel end
            NetricsaUtils.NoBG(textPanel)
            textPanel:Dock(FILL)
            textPanel:DockMargin(10, 0, 0, 0)
            textPanel.Paint = function(self, w, h)
                if NetricsaBFE.Panel(self,w,h,false) then return end
                surface.SetDrawColor(255,255,255,255)
                surface.SetMaterial(bgMatText)
                surface.DrawTexturedRect(0, 0, w, h)
            end

            CodexInset(textPanel,false)
            local descBox = NetricsaBFE.CreateDescription(textPanel)
            descBox:Dock(FILL)
            descBox:SetVerticalScrollbarEnabled(true)
            function descBox:PerformLayout()
                self:SetFontInternal(NetricsaBFE.Font("text"))
                self:SetFGColor(style.color or Color(255,255,0))
            end
            descBox:SetText("Tactical overview will be here...")

            -- читаем текст из файла
            local desc = NetricsaData.LoadDescription("infonetricsa") or "No data available."
            NetricsaUtils.SetAnimatedText(descBox, desc, 10, 0.005) -- быстрее печать

        elseif tabName == L("tabs","strategic") then
            print("[Netricsa] Creating strategic tab content")
            local style = NetricsaStyle or (STYLES and STYLES.Revolution) or {
                text = "netricsa/text_bg.png",
                model = "netricsa/model_bg.png",
                color = Color(255,255,0)
            }
            local bgMatText = Material(style.text, "noclamp smooth")

            -- верх: список карт
            local mapListPanel = vgui.Create("DPanel", contentPanel)
            NetricsaUtils.NoBG(mapListPanel)
            mapListPanel:Dock(TOP)
            mapListPanel:SetTall(200)
            NetricsaBFE.TopPanel(mapListPanel)
            CodexInset(mapListPanel,true)
            local upMat = Material(NetricsaStyle.up or "netricsa/up_bg.png", "noclamp smooth")
            mapListPanel.Paint = function(self, w, h)
                if NetricsaBFE.Panel(self,w,h,false) then return end
                surface.SetDrawColor(255, 255, 255, 255)
                surface.SetMaterial(upMat)
                surface.DrawTexturedRect(0, 0, w, h)
            end

            local mapScroll = vgui.Create("DScrollPanel", mapListPanel)
            mapScroll:Dock(FILL)
            NetricsaBFE.StyleScroll(mapScroll)
            mapScroll:DockMargin(8, 8, 8, 8)

            -- низ: картинка уровня + описание
            local bottomPanel = vgui.Create("DPanel", contentPanel)
            if NetricsaHD and NetricsaHD.IsActive() then contentPanel._hdBottom=bottomPanel end
            NetricsaUtils.NoBG(bottomPanel)
            bottomPanel:Dock(FILL)
            bottomPanel:DockMargin(0, 10, 0, 0)

            local mapBackground = vgui.Create("DPanel", bottomPanel)
            if NetricsaHD and NetricsaHD.IsActive() then bottomPanel._hdVisual=mapBackground end
            mapBackground:Dock(LEFT)
            mapBackground:SetWide(NetricsaClassic.PanelWidth(contentPanel))
            mapBackground.Paint = function(self, w, h)
                local mapToShow = bottomPanel.CurrentMap or game.GetMap()
                if NetricsaBFE.IsActive() and NetricsaBFEStrategy then
                    NetricsaBFEStrategy.Paint(self, w, h, mapToShow); return
                end
                local levelImagePath = "levels/" .. mapToShow .. ".png"
                if file.Exists("materials/" .. levelImagePath, "GAME") then
                    NetricsaStaticFrame.Draw(levelImagePath,Material(levelImagePath,"noclamp smooth"),0,0,w,h)
                else
                    surface.SetDrawColor(255,0,0,255)
                    surface.DrawRect(0, 0, w, h)
                    draw.SimpleText("No Level Image",NetricsaBFE.Font("text"), w/2, h/2,
                        Color(255,255,255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
            end

            local textPanel = vgui.Create("DPanel", bottomPanel)
            if NetricsaHD and NetricsaHD.IsActive() then bottomPanel._hdText=textPanel end
            NetricsaUtils.NoBG(textPanel)
            textPanel:Dock(FILL)
            textPanel:DockMargin(10, 0, 0, 0)
            textPanel.Paint = function(self, w, h)
                if NetricsaBFE.Panel(self,w,h,false) then return end
                surface.SetDrawColor(255,255,255,255)
                surface.SetMaterial(bgMatText)
                surface.DrawTexturedRect(0, 0, w, h)
            end

            CodexInset(textPanel,false)
            local descBox = NetricsaBFE.CreateDescription(textPanel)
            descBox:Dock(FILL)
            descBox:SetVerticalScrollbarEnabled(true)
            function descBox:PerformLayout()
                self:SetFontInternal(NetricsaBFE.Font("text"))
                self:SetFGColor(style.color or Color(255,255,0))
            end
            descBox:SetText("Выберите карту сверху.")

            -- функция открытия карты
            local function OpenMap(mapName)
                bottomPanel.CurrentMap = mapName
    contentPanel.CurrentMap = mapName
    NetricsaClassic.Record("strategic",mapName)
                NetricsaData.READ_STATUS.maps[mapName] = true
                NetricsaData.SaveProgress()
                local desc = NetricsaData.LoadDescription(mapName) or "No data available."
                NetricsaUtils.SetAnimatedText(descBox, desc, 10, 0.005) -- быстрее печать
            end

            -- список карт: стиль как у ENEMIES, название - первая строка из descriptions/<map>.lua
            for mapName, _ in pairs(NetricsaData.SAVED_MAPS) do
                local displayName = NetricsaData.GetEnemyDisplayName(mapName) or mapName

                local btn = vgui.Create("DButton", mapScroll)
                btn:Dock(TOP)
                btn:DockMargin(5, 2, 5, 2)
                btn:SetTall(NetricsaBFE.ListRow())
                btn:SetText("")
                btn.Paint = function(self, w, h)
                    local color
                    if bottomPanel.CurrentMap == mapName then
                        color = Color(255,255,255)
                    elseif NetricsaData.READ_STATUS.maps[mapName] then
                        color = Color(150,150,150)
                    else
                        color = style.color
                    end
                    local drawEntry=NetricsaHD and NetricsaHD.DrawText or draw.SimpleText; drawEntry(displayName, NetricsaBFE.Font("text"), 5, h/2, NetricsaBFE.ListColor(color,bottomPanel.CurrentMap==mapName,self:IsHovered()),
                        TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end
                btn._hdEntryKey=mapName
                btn.DoClick = function() OpenMap(mapName) end
                AddSounds(btn)
            end

            -- если список пустой, добавляем текущую карту
            if table.IsEmpty(NetricsaData.SAVED_MAPS) then
                local currentMap = game.GetMap()
                NetricsaData.SAVED_MAPS[currentMap] = true
                NetricsaData.SaveProgress()

                local btn = vgui.Create("DButton", mapScroll)
                btn:Dock(TOP)
                btn:DockMargin(5, 2, 5, 2)
                btn:SetTall(NetricsaBFE.ListRow())
                btn:SetText("")
                local displayName = NetricsaData.GetEnemyDisplayName(currentMap) or currentMap
                btn.Paint = function(self, w, h)
                    draw.SimpleText(displayName, NetricsaBFE.Font("text"), 5, h/2, style.color,
                        TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end
                btn._hdEntryKey=currentMap
                btn.DoClick = function() OpenMap(currentMap) end
                AddSounds(btn)

                OpenMap(currentMap)
            else
                -- всегда открываем текущую карту
                local currentMap = game.GetMap()
                local prior = NetricsaClassic.Take("strategic")
                if prior and NetricsaData.SAVED_MAPS[prior] then
                    OpenMap(prior)
                elseif NetricsaData.SAVED_MAPS[currentMap] then
                    OpenMap(currentMap)
                else
                    -- если текущей карты нет в списке, открываем первую из списка
                    for mapName, _ in pairs(NetricsaData.SAVED_MAPS) do
                        OpenMap(mapName)
                        break
                    end
                end
            end

        elseif tabName == L("tabs","enemies") then
            local bgMatText = Material(NetricsaStyle.text, "noclamp smooth")

            local enemyListPanel = vgui.Create("DPanel", contentPanel)
            NetricsaUtils.NoBG(enemyListPanel)
            enemyListPanel:Dock(TOP)
            enemyListPanel:SetTall(200)
            NetricsaBFE.TopPanel(enemyListPanel)
            local upMat = Material(NetricsaStyle.up or "netricsa/up_bg.png", "noclamp smooth")
            enemyListPanel.Paint = function(self, w, h)
                if NetricsaBFE.Panel(self,w,h,false) then return end
                surface.SetDrawColor(255, 255, 255, 255)
                surface.SetMaterial(upMat)
                surface.DrawTexturedRect(0, 0, w, h)
            end

            local enemyScroll = vgui.Create("DScrollPanel", enemyListPanel)
            enemyScroll:Dock(FILL)
            NetricsaBFE.StyleScroll(enemyScroll)

            local bottomPanel = vgui.Create("DPanel", contentPanel)
            if NetricsaHD and NetricsaHD.IsActive() then contentPanel._hdBottom=bottomPanel end
            NetricsaUtils.NoBG(bottomPanel)
            bottomPanel:Dock(FILL)
            bottomPanel:DockMargin(0, 10, 0, 0)

            local modelBackground = vgui.Create("DPanel", bottomPanel)
            if NetricsaHD and NetricsaHD.IsActive() then bottomPanel._hdVisual=modelBackground end
            modelBackground:Dock(LEFT)
            modelBackground:SetWide(NetricsaClassic.PanelWidth(contentPanel))
            modelBackground.Paint = function(self, w, h)
                if NetricsaBFE.Panel(self,w,h,true) then return end
                surface.SetDrawColor(255, 255, 255, 255)
                surface.SetMaterial(Material(NetricsaStyle.model, "noclamp smooth"))
                surface.DrawTexturedRect(0, 0, w, h)
            end

local modelPanel = vgui.Create("DModelPanel", modelBackground)
modelPanel:Dock(FILL)
modelPanel:SetFOV(40)
modelPanel:SetCamPos(Vector(100, 0, 60))
modelPanel:SetLookAt(Vector(0, 0, 40))

-- Переменные для вращения мышью и плавного возврата
modelPanel.isDragging = false
modelPanel.dragStartX = 0
modelPanel.dragStartY = 0
modelPanel.dragStartAngles = Angle(0, 0, 0)
modelPanel.targetAngle = Angle(0, 0, 0)  -- Целевой угол (куда возвращаемся)
modelPanel.currentAngle = Angle(0, 0, 0)  -- Текущий угол модели
modelPanel.returnSpeed = 2  -- Скорость возврата (градусов в секунду) - МЕДЛЕННЕЕ
modelPanel.baseAngle = Angle(0, 50, 0) -- Базовая позиция: 50 градусов влево
modelPanel.lastDragTime = 0  -- Время последнего перетаскивания
modelPanel.returnDelay = 1.0  -- Задержка перед возвратом (секунд) - ДОЛЬШЕ
modelPanel.userAngle = nil  -- Запоминаем угол, который задал пользователь

function modelPanel:LayoutEntity(ent)
    if not IsValid(ent) then return end
    
    -- Получаем значение конвара
    local autoRotate = GetConVar("netricsa_auto_rotate"):GetBool()
    
    -- Определяем целевой угол в зависимости от режима
    if autoRotate then
        -- При авто-вращении цель зависит от времени (только по горизонтали)
        self.targetAngle = Angle(0, RealTime() * 30 % 360, 0) -- МЕДЛЕННЕЕ (было 30)
    else
        -- Без авто-вращения используем базовый угол
        self.targetAngle = self.baseAngle
    end
    
    -- Если сейчас перетаскивание, обновляем позицию и запоминаем время
    if self.isDragging then
        self.currentAngle = ent:GetAngles()
        self.lastDragTime = RealTime()
        self.userAngle = ent:GetAngles()  -- Запоминаем угол пользователя
    else
        -- Если не перетаскиваем, плавно возвращаемся к целевому углу
        
        -- Проверяем, прошло ли достаточно времени после последнего перетаскивания
        local timeSinceDrag = RealTime() - self.lastDragTime
        
        if timeSinceDrag > self.returnDelay and self.userAngle then
            -- Плавно интерполируем от запомненного угла пользователя к целевому
            
            -- Скорость возврата зависит от времени (чем дольше, тем ближе к цели)
            local progress = (timeSinceDrag - self.returnDelay) * self.returnSpeed
            progress = math.min(progress, 1)  -- Не больше 1 (полный возврат)
            
            -- Интерполяция углов по всем осям
            local startAngle = self.userAngle
            local targetY = self.targetAngle.y
            
            -- Для вертикали возвращаемся к 0 (горизонтально)
            local targetP = 0
            
            -- Находим кратчайший путь для горизонтали
            local diffY = (targetY - startAngle.y + 540) % 360 - 180
            local newY = startAngle.y + diffY * progress
            
            -- Вертикаль просто интерполируем к 0
            local newP = startAngle.p * (1 - progress)
            
            self.currentAngle = Angle(newP, newY, 0)
            
            -- Если достигли цели, сбрасываем userAngle
            if progress >= 1 then
                self.userAngle = nil
            end
        elseif not self.userAngle then
            -- Если нет пользовательского угла, используем целевой
            if autoRotate then
                self.currentAngle = self.targetAngle
            else
                self.currentAngle = self.baseAngle
            end
        else
            -- Во время задержки держим угол пользователя
            self.currentAngle = self.userAngle
        end
    end
    
    -- Применяем текущий угол к модели
    ent:SetAngles(self.currentAngle)
    
    NetricsaUIPause.Animate(self)
end

-- Обработка мыши
function modelPanel:OnMousePressed(mouseCode)
    if mouseCode == MOUSE_LEFT then
        self.isDragging = true
        self.dragStartX, self.dragStartY = input.GetCursorPos()
        
        local ent = self:GetEntity()
        if IsValid(ent) then
            self.dragStartAngles = ent:GetAngles()
            self.currentAngle = ent:GetAngles()
            self.userAngle = ent:GetAngles()  -- Запоминаем угол пользователя
        else
            self.dragStartAngles = self.baseAngle
            self.currentAngle = self.baseAngle
            self.userAngle = self.baseAngle
        end
        
        self:SetCursor("sizeall")
        self:MouseCapture(true)
        return true
    end
    
    if mouseCode == MOUSE_WHEEL_UP or mouseCode == MOUSE_WHEEL_DOWN then
        return true
    end
end

function modelPanel:OnMouseReleased(mouseCode)
    if mouseCode == MOUSE_LEFT and self.isDragging then
        self.isDragging = false
        self.lastDragTime = RealTime()  -- Запоминаем время отпускания
        
        -- Обновляем userAngle последним положением
        local ent = self:GetEntity()
        if IsValid(ent) then
            self.userAngle = ent:GetAngles()
        end
        
        self:SetCursor("arrow")
        self:MouseCapture(false)
        return true
    end
end

function modelPanel:OnMouseWheeled(delta)
    local curFOV = self:GetFOV()
    local newFOV = curFOV - delta * 5
    newFOV = math.Clamp(newFOV, 10, 80)
    self:SetFOV(newFOV)
    return true
end

function modelPanel:Think()
    if self.isDragging then
        local x, y = input.GetCursorPos()
        local dx = x - self.dragStartX
        local dy = y - self.dragStartY
        
        local ent = self:GetEntity()
        if IsValid(ent) then
            local newAng = Angle(
                math.Clamp(self.dragStartAngles.p + dy * 0.5, -90, 90),
                self.dragStartAngles.y + dx * 0.5,
                0
            )
            ent:SetAngles(newAng)
            self.currentAngle = newAng
            self.userAngle = newAng  -- Обновляем угол пользователя
        end
    end
end

            local textPanel = vgui.Create("DPanel", bottomPanel)
            if NetricsaHD and NetricsaHD.IsActive() then bottomPanel._hdText=textPanel end
            NetricsaUtils.NoBG(textPanel)
            textPanel:Dock(FILL)
            textPanel:DockMargin(10, 0, 0, 0)
            textPanel.Paint = function(self, w, h)
                if NetricsaBFE.Panel(self,w,h,false) then return end
                surface.SetDrawColor(255,255,255,255)
                surface.SetMaterial(bgMatText)
                surface.DrawTexturedRect(0, 0, w, h)
            end

            CodexInset(textPanel,false)
            local descBox = NetricsaBFE.CreateDescription(textPanel)
            descBox:Dock(FILL)
            descBox:SetVerticalScrollbarEnabled(true)
            function descBox:PerformLayout()
                self:SetFontInternal(NetricsaBFE.Font("text"))
                self:SetFGColor(NetricsaBFE.UseMeasuredModel() and NetricsaStyle.color or Color(255, 255, 0))
            end
            descBox:SetText(L("ui","select_enemy"))

NetricsaBFE.InstallModel(modelPanel,"npc")
if NetricsaNPCWeaponPreview then NetricsaNPCWeaponPreview.Install(modelPanel) end
local function OpenEnemy(npcClass)
    local aliasKey = NetricsaData.GetNPCAliasKey(npcClass)
    local keyToCheck = aliasKey or npcClass
    
    bottomPanel.CurrentEnemy = keyToCheck
    contentPanel.CurrentEnemy = keyToCheck
    NetricsaClassic.Record("enemies",keyToCheck)
    NetricsaData.READ_STATUS.enemies[keyToCheck] = true
    NetricsaData.SaveProgress()
    
    local entData = NetricsaData.ENEMIES[keyToCheck]
    
    if not entData then
        print("[Netricsa] ERROR: No data for enemy: " .. keyToCheck)
        return
    end
    
    -- 🔹 ПРОВЕРЯЕМ, ЧТО BODYGROUPS - ЭТО ТАБЛИЦА
    if entData.bodygroups and type(entData.bodygroups) ~= "table" then
        print("[Netricsa] WARNING: bodygroups is not a table for " .. keyToCheck .. ", fixing...")
        entData.bodygroups = {}
    end
    
    if entData.catalogOnly then
        modelPanel:SetVisible(false)
        if NetricsaNPCWeaponPreview then NetricsaNPCWeaponPreview.Clear(modelPanel) end
        NetricsaUtils.SetAnimatedText(descBox,NetricsaData.LoadDescription(keyToCheck) or "No data available.",10,0.005)
        return
    end
    modelPanel:SetVisible(true)
    local displayModel = entData.mdl or "models/props_c17/oildrum001.mdl"
    if RF2ResolvePaintedPreview then displayModel=RF2ResolvePaintedPreview(npcClass,displayModel) end
    local butterflyPreview = (npcClass == "npc_tes_si_butterfly" or keyToCheck == "npc_tes_si_butterfly")
        and file.Exists("models/netricsa/tes_si_butterfly_preview.mdl", "GAME")
    if butterflyPreview then
        displayModel = "models/netricsa/tes_si_butterfly_preview.mdl"
    end
    modelPanel:SetModel(displayModel)
    local ent = modelPanel:GetEntity()
    local poseOK = false
    if IsValid(ent) then
        -- Old generic camera remains unchanged for every other edition.
        if not NetricsaBFE.UseMeasuredModel() then
            NetricsaUtils.FitModel(ent, modelPanel)
            if butterflyPreview then
                modelPanel:SetCamPos(Vector(25, 16, 43))
                modelPanel:SetLookAt(Vector(0, 0, 1))
            end
        end
        ent:SetSkin(entData.skin or 0)
        
        -- 🔹 ДЛЯ ТУРЕЛЕЙ - ПРИНУДИТЕЛЬНО ПОКАЗЫВАЕМ
        if keyToCheck == "npc_vj_ss2_turret_machinegun" or keyToCheck == "npc_vj_ss2_turret_plasma" then
            ent:SetNoDraw(false)
            ent:SetRenderMode(RENDERMODE_NORMAL)
            ent:SetColor(Color(255, 255, 255, 255))
            for i = 0, 6 do
                ent:SetBodygroup(i, 0)
            end
            print("[Netricsa] Turret forced to be visible: " .. keyToCheck)
        else
            -- 🔹 БЕЗОПАСНАЯ УСТАНОВКА BODYGROUP
            if entData.bodygroups and type(entData.bodygroups) == "table" then
                for i, bg in ipairs(entData.bodygroups) do
                    ent:SetBodygroup(i-1, bg)
                end
            end
        end
        
        -- ПРИМЕНЯЕМ СПЕЦИАЛЬНЫЕ BODYGROUP
        if SPECIAL_BODYGROUP_OVERRIDES and SPECIAL_BODYGROUP_OVERRIDES[keyToCheck] then
            for _, setting in ipairs(SPECIAL_BODYGROUP_OVERRIDES[keyToCheck]) do
                ent:SetBodygroup(setting.group, setting.value)
                print("[Netricsa] Applied special bodygroup for " .. keyToCheck .. 
                      ": group " .. setting.group .. " = " .. setting.value)
            end
        end

        -- Анимации
        poseOK = NetricsaPreviewPose.ApplyPanel(modelPanel,ent,keyToCheck,.23)
    end
    
    if NetricsaNPCWeaponPreview then
        if IsValid(ent) and poseOK then NetricsaNPCWeaponPreview.Refresh(modelPanel,ent,npcClass) else NetricsaNPCWeaponPreview.Clear(modelPanel) end
    end
    if IsValid(ent) and poseOK and NetricsaBFE.UseMeasuredModel() then NetricsaBFE.BeginModel(modelPanel,ent,npcClass) end
    local desc = NetricsaData.LoadDescription(keyToCheck) or "No data available."
    if NetricsaHD and NetricsaHD.ExtendedDescription then desc=NetricsaHD.ExtendedDescription(desc,npcClass,entData) end
    NetricsaUtils.SetAnimatedText(descBox, desc, 10, 0.005)
end

            for npcClass, data in pairs(NetricsaData.ENEMIES) do
                local displayName = NetricsaData.GetEnemyDisplayName(npcClass)
                local btn = vgui.Create("DButton", enemyScroll)
                btn:Dock(TOP)
                btn:DockMargin(5, 2, 5, 2)
                btn:SetTall(NetricsaBFE.ListRow())
                btn:SetText("")
                btn.Paint = function(self, w, h)
                    local color
                    if bottomPanel.CurrentEnemy == npcClass then
                        color = Color(255,255,255)
                    elseif NetricsaData.READ_STATUS.enemies[npcClass] then
                        color = Color(150,150,150)
                    else
                        color = NetricsaStyle.color
                    end
                    local drawEntry=NetricsaHD and NetricsaHD.DrawText or draw.SimpleText; drawEntry(displayName, NetricsaBFE.Font("text"), 5, h/2, NetricsaBFE.ListColor(color,bottomPanel.CurrentEnemy==npcClass,self:IsHovered()),
                        TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end
                btn._bfeEntryKey="npc:"..npcClass
                 btn.DoClick = function() OpenEnemy(npcClass) end
                NetricsaBFE.EntryButtonSounds(btn)
            end

            local prior = NetricsaClassic.Take("enemies")
            if prior and NetricsaData.ENEMIES[prior] then OpenEnemy(prior) else NetricsaData.OpenFirstUnread(L("tabs","enemies"), OpenEnemy) end

        elseif tabName == L("tabs","fractions") then
            local bgMatText = Material(NetricsaStyle.text, "noclamp smooth")

            -- Верх: список фракций
            local fracListPanel = vgui.Create("DPanel", contentPanel)
            NetricsaUtils.NoBG(fracListPanel)
            fracListPanel:Dock(TOP)
            fracListPanel:SetTall(200)
            NetricsaBFE.TopPanel(fracListPanel)
            CodexInset(fracListPanel,true)
            local upMat = Material(NetricsaStyle.up or "netricsa/up_bg.png", "noclamp smooth")
            fracListPanel.Paint = function(self, w, h)
                if NetricsaBFE.Panel(self,w,h,false) then return end
                surface.SetDrawColor(255,255,255,255)
                surface.SetMaterial(upMat)
                surface.DrawTexturedRect(0, 0, w, h)
            end

            local fracScroll = vgui.Create("DScrollPanel", fracListPanel)
            fracScroll:Dock(FILL)
            NetricsaBFE.StyleScroll(fracScroll)

            -- Низ: картинка + описание
            local bottomPanel = vgui.Create("DPanel", contentPanel)
            if NetricsaHD and NetricsaHD.IsActive() then contentPanel._hdBottom=bottomPanel end
            NetricsaUtils.NoBG(bottomPanel)
            bottomPanel:Dock(FILL)
            bottomPanel:DockMargin(0, 10, 0, 0)

            local imgPanel = vgui.Create("DPanel", bottomPanel)
            if NetricsaHD and NetricsaHD.IsActive() then bottomPanel._hdVisual=imgPanel end
            imgPanel:Dock(LEFT)
            imgPanel:SetWide(NetricsaClassic.PanelWidth(contentPanel))
            imgPanel.Paint = function(self, w, h)
                NetricsaBFE.ImageTick(self)
                local frac = bottomPanel.CurrentFrac
                if frac then
                    local imgPath = "ssfractions/" .. frac .. ".png"
                    if file.Exists("materials/"..imgPath,"GAME") then
                        surface.SetDrawColor(255,255,255,255)
                        local mat=Material(imgPath,"noclamp smooth")
                        if NetricsaHD and NetricsaHD.IsActive() then NetricsaHD.DrawImage(imgPath,mat,w,h)
                        elseif NetricsaBFE.IsActive() and not mat:IsError() then NetricsaBFE.DrawScanImage(self,imgPath,mat,w,h)
                        else NetricsaStaticFrame.Draw(imgPath,mat,0,0,w,h) end
                    else
                        draw.SimpleText("No Image", NetricsaBFE.Font("text"), w/2, h/2, Color(255,0,0), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    end
                end
            end

            local textPanel = vgui.Create("DPanel", bottomPanel)
            if NetricsaHD and NetricsaHD.IsActive() then bottomPanel._hdText=textPanel end
            NetricsaUtils.NoBG(textPanel)
            textPanel:Dock(FILL)
            textPanel:DockMargin(10,0,0,0)
            textPanel.Paint = function(self, w, h)
                if NetricsaBFE.Panel(self,w,h,false) then return end
                surface.SetDrawColor(255,255,255,255)
                surface.SetMaterial(bgMatText)
                surface.DrawTexturedRect(0,0,w,h)
            end

            CodexInset(textPanel,false)
            local descBox = NetricsaBFE.CreateDescription(textPanel)
            descBox:Dock(FILL)
            descBox:SetVerticalScrollbarEnabled(true)
            function descBox:PerformLayout()
                self:SetFontInternal(NetricsaBFE.Font("text"))
                self:SetFGColor(NetricsaStyle.color or Color(255,255,0))
            end
            descBox:SetText(L("ui","no_data"))

            -- функция открытия
            local function OpenFraction(name)
                NetricsaBFE.BeginImage(imgPanel,textPanel)
                bottomPanel.CurrentFrac = name
    contentPanel.CurrentFrac = name
    NetricsaClassic.Record("fractions",name)
                local desc = NetricsaData.LoadDescription(name) or "No data available."
                NetricsaUtils.SetAnimatedText(descBox, desc, 10, 0.005) -- быстрее печать
            end

            -- перебор файлов descriptions/<lang>/ssfrac_*.lua
            local lang = CurrentLang or "en"
            local files, _ = file.Find("lua/netricsa/descriptions/"..lang.."/ssfrac_*.lua","GAME")
            for _, f in ipairs(files) do
                local fracName = string.StripExtension(f)
                local displayName = NetricsaData.GetEnemyDisplayName(fracName) -- первая строка файла
                local btn = vgui.Create("DButton", fracScroll)
                btn:Dock(TOP)
                btn:DockMargin(5,2,5,2)
                btn:SetTall(NetricsaBFE.ListRow())
                btn:SetText("")
                btn.Paint = function(self,w,h)
                    local drawEntry=NetricsaHD and NetricsaHD.DrawText or draw.SimpleText; drawEntry(displayName or fracName,NetricsaBFE.Font("text"),5,h/2,NetricsaBFE.ListColor(NetricsaStyle.color,bottomPanel.CurrentFrac==fracName,self:IsHovered()),TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
                end
                btn._bfeEntryKey="faction:"..fracName
                 btn.DoClick = function() OpenFraction(fracName) end
                NetricsaBFE.EntryButtonSounds(btn)
            end

            -- открыть первую фракцию по умолчанию
            if files and #files > 0 then
                local firstFrac = string.StripExtension(files[1])
                local prior=NetricsaClassic.Take("fractions")
                if prior and table.HasValue(files,prior..".lua") then OpenFraction(prior) else OpenFraction(firstFrac) end
            end

elseif tabName == L("tabs","planets") then
    local bgMatText = Material(NetricsaStyle.text, "noclamp smooth")

    -- Верх: список планет
    local planetListPanel = vgui.Create("DPanel", contentPanel)
    NetricsaUtils.NoBG(planetListPanel)
    planetListPanel:Dock(TOP)
    planetListPanel:SetTall(200)
            NetricsaBFE.TopPanel(planetListPanel)
            CodexInset(planetListPanel,true)
    local upMat = Material(NetricsaStyle.up or "netricsa/up_bg.png", "noclamp smooth")
    planetListPanel.Paint = function(self, w, h)
        if NetricsaBFE.Panel(self,w,h,false) then return end
        surface.SetDrawColor(255,255,255,255)
        surface.SetMaterial(upMat)
        surface.DrawTexturedRect(0, 0, w, h)
    end

    local planetScroll = vgui.Create("DScrollPanel", planetListPanel)
    planetScroll:Dock(FILL)
            NetricsaBFE.StyleScroll(planetScroll)

    -- Низ: картинка + описание
    local bottomPanel = vgui.Create("DPanel", contentPanel)
            if NetricsaHD and NetricsaHD.IsActive() then contentPanel._hdBottom=bottomPanel end
    NetricsaUtils.NoBG(bottomPanel)
    bottomPanel:Dock(FILL)
    bottomPanel:DockMargin(0, 10, 0, 0)

    local imgPanel = vgui.Create("DPanel", bottomPanel)
            if NetricsaHD and NetricsaHD.IsActive() then bottomPanel._hdVisual=imgPanel end
    imgPanel:Dock(LEFT)
    imgPanel:SetWide(NetricsaClassic.PanelWidth(contentPanel))
    imgPanel.Paint = function(self, w, h)
        NetricsaBFE.ImageTick(self)
        local planet = bottomPanel.CurrentPlanet
        if planet then
            -- Используем полное имя файла (ss_planet_earth.png)
            local imgPath = NetricsaPlanetFrame.Path(planet)
            
            -- Проверяем существует ли файл
            if file.Exists("materials/" .. imgPath, "GAME") then
                -- Создаем материал если его еще нет
                local mat = Material(imgPath, "noclamp smooth")
                if mat and not mat:IsError() then
                    surface.SetDrawColor(255,255,255,255)
                    surface.SetMaterial(mat)
                    if NetricsaHD and NetricsaHD.IsActive() then
                        NetricsaHD.DrawImage(imgPath,mat,w,h)
                    elseif NetricsaBFE.IsActive() then
                        NetricsaBFE.DrawScanImage(self,imgPath,mat,w,h)
                    else
                        NetricsaStaticFrame.Draw(imgPath,mat,0,0,w,h)
                    end
                else
                    -- Заглушка если материал не создался
                    surface.SetDrawColor(50,50,50,255)
                    surface.DrawRect(0,0,w,h)
                    draw.SimpleText("Material Error", NetricsaBFE.Font("text"), w/2, h/2, 
                        Color(255,0,0), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
            else
                -- Заглушка если нет изображения
                surface.SetDrawColor(50,50,50,255)
                surface.DrawRect(0,0,w,h)
                draw.SimpleText("No Image", NetricsaBFE.Font("text"), w/2, h/2, 
                    Color(255,0,0), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        else
            -- Если планета не выбрана - ничего не рисуем (пустой фон)
            -- Это уберет мелькание "Select a planet"
            surface.SetDrawColor(50,50,50,255)
            surface.DrawRect(0,0,w,h)
        end
    end

    local textPanel = vgui.Create("DPanel", bottomPanel)
            if NetricsaHD and NetricsaHD.IsActive() then bottomPanel._hdText=textPanel end
    NetricsaUtils.NoBG(textPanel)
    textPanel:Dock(FILL)
    textPanel:DockMargin(10,0,0,0)
    textPanel.Paint = function(self, w, h)
        if NetricsaBFE.Panel(self,w,h,false) then return end
        surface.SetDrawColor(255,255,255,255)
        surface.SetMaterial(bgMatText)
        surface.DrawTexturedRect(0,0,w,h)
    end

    CodexInset(textPanel,false)
    local descBox = NetricsaBFE.CreateDescription(textPanel)
    descBox:Dock(FILL)
    descBox:SetVerticalScrollbarEnabled(true)
    function descBox:PerformLayout()
        self:SetFontInternal(NetricsaBFE.Font("text"))
        self:SetFGColor(NetricsaStyle.color or Color(255,255,0))
    end
    descBox:SetText("") -- Пустой текст при создании

    -- Функция открытия планеты
    local function OpenPlanet(name)
        print("[Netricsa] Opening planet: " .. name)
        NetricsaBFE.BeginImage(imgPanel,textPanel)
        bottomPanel.CurrentPlanet = name
    contentPanel.CurrentPlanet = name
    NetricsaClassic.Record("planets",name)
        
        -- Отмечаем как прочитанное (опционально)
        if not NetricsaData.READ_STATUS.planets then
            NetricsaData.READ_STATUS.planets = {}
        end
        NetricsaData.READ_STATUS.planets[name] = true
        NetricsaData.SaveProgress()
        
        local desc = NetricsaData.LoadDescription(name) or "No data available."
        NetricsaUtils.SetAnimatedText(descBox, desc, 10, 0.005) -- быстрее печать
        
        -- Принудительно обновляем панель с изображением
        imgPanel:InvalidateLayout()
    end

    -- Поиск файлов описаний планет (с префиксом ss_planet_)
    local lang = CurrentLang or "en"
    local files, _ = file.Find("lua/netricsa/descriptions/"..lang.."/ss_planet_*.lua","GAME")
    
    if #files == 0 then
        -- Если нет файлов, показываем заглушку
        local btn = vgui.Create("DButton", planetScroll)
        btn:Dock(TOP)
        btn:DockMargin(5,2,5,2)
        btn:SetTall(NetricsaBFE.ListRow())
        btn:SetText("")
        btn.Paint = function(self,w,h)
            draw.SimpleText("No planets data found",NetricsaBFE.Font("text"),5,h/2,
                Color(150,150,150), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    else
        -- Сортируем файлы для красоты
        table.sort(files)
        
        -- Переменная для первой планеты
        local firstPlanet = nil
        
        for _, f in ipairs(files) do
            local planetName = string.StripExtension(f) -- полное имя файла (ss_planet_earth)
            local displayName = NetricsaData.GetEnemyDisplayName(planetName) or planetName
            
            -- Запоминаем первую планету
            if not firstPlanet then
                firstPlanet = planetName
            end
            
            local btn = vgui.Create("DButton", planetScroll)
            btn:Dock(TOP)
            btn:DockMargin(5,2,5,2)
            btn:SetTall(NetricsaBFE.ListRow())
            btn:SetText("")
            btn.Paint = function(self,w,h)
                local color
                if bottomPanel.CurrentPlanet == planetName then
                    color = Color(255,255,255)
                elseif NetricsaData.READ_STATUS.planets and NetricsaData.READ_STATUS.planets[planetName] then
                    color = Color(150,150,150)
                else
                    color = NetricsaStyle.color
                end
                local drawEntry=NetricsaHD and NetricsaHD.DrawText or draw.SimpleText; drawEntry(displayName,NetricsaBFE.Font("text"),5,h/2,NetricsaBFE.ListColor(color,bottomPanel.CurrentPlanet==planetName,self:IsHovered()),
                    TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            btn._bfeEntryKey="planet:"..planetName
                 btn.DoClick = function() OpenPlanet(planetName) end
            NetricsaBFE.EntryButtonSounds(btn)
        end
        
        -- Открываем первую планету НЕМЕДЛЕННО (без timer.Simple)
        if firstPlanet then
            print("[Netricsa] Opening first planet immediately: " .. firstPlanet)
            local prior=NetricsaClassic.Take("planets")
            if prior and table.HasValue(files,prior..".lua") then OpenPlanet(prior) else OpenPlanet(firstPlanet) end
        end
    end

        elseif tabName == L("tabs","weapons") then
            local bgMatText = Material(NetricsaStyle.text, "noclamp smooth")

            local weaponListPanel = vgui.Create("DPanel", contentPanel)
            NetricsaUtils.NoBG(weaponListPanel)
            weaponListPanel:Dock(TOP)
            weaponListPanel:SetTall(200)
            NetricsaBFE.TopPanel(weaponListPanel)
            local upMat = Material(NetricsaStyle.up or "netricsa/up_bg.png", "noclamp smooth")
            weaponListPanel.Paint = function(self, w, h)
                if NetricsaBFE.Panel(self,w,h,false) then return end
                surface.SetDrawColor(255, 255, 255, 255)
                surface.SetMaterial(upMat)
                surface.DrawTexturedRect(0, 0, w, h)
            end

            local weaponScroll = vgui.Create("DScrollPanel", weaponListPanel)
            weaponScroll:Dock(FILL)
            NetricsaBFE.StyleScroll(weaponScroll)

            local bottomPanel = vgui.Create("DPanel", contentPanel)
            if NetricsaHD and NetricsaHD.IsActive() then contentPanel._hdBottom=bottomPanel end
            NetricsaUtils.NoBG(bottomPanel)
            bottomPanel:Dock(FILL)
            bottomPanel:DockMargin(0, 10, 0, 0)

            local modelBackground = vgui.Create("DPanel", bottomPanel)
            if NetricsaHD and NetricsaHD.IsActive() then bottomPanel._hdVisual=modelBackground end
            modelBackground:Dock(LEFT)
            modelBackground:SetWide(NetricsaClassic.PanelWidth(contentPanel))
            modelBackground.Paint = function(self, w, h)
                if NetricsaBFE.Panel(self,w,h,true) then return end
                surface.SetDrawColor(255,255,255,255)
                surface.SetMaterial(Material(NetricsaStyle.model, "noclamp smooth"))
                surface.DrawTexturedRect(0, 0, w, h)
            end

local modelPanel = vgui.Create("DModelPanel", modelBackground)
modelPanel:Dock(FILL)
modelPanel:SetFOV(40)
modelPanel:SetCamPos(Vector(100, 0, 60))
modelPanel:SetLookAt(Vector(0, 0, 40))

-- Переменные для вращения мышью и плавного возврата
modelPanel.isDragging = false
modelPanel.dragStartX = 0
modelPanel.dragStartY = 0
modelPanel.dragStartAngles = Angle(0, 0, 0)
modelPanel.targetAngle = Angle(0, 0, 0)  -- Целевой угол (куда возвращаемся)
modelPanel.currentAngle = Angle(0, 0, 0)  -- Текущий угол модели
modelPanel.returnSpeed = 2  -- Скорость возврата (градусов в секунду)
modelPanel.lastDragTime = 0  -- Время последнего перетаскивания
modelPanel.returnDelay = 1.0  -- Задержка перед возвратом (секунд)
modelPanel.userAngle = nil  -- Запоминаем угол, который задал пользователь

function modelPanel:LayoutEntity(ent)
    if not IsValid(ent) then return end
    
    -- ДЛЯ ОРУЖИЯ АВТО-ВРАЩЕНИЕ ВСЕГДА ВКЛЮЧЕНО (игнорируем конвар)
    -- При авто-вращении цель зависит от времени (только по горизонтали)
    self.targetAngle = self._classicNativeWeapon and Angle(-10, RealTime() *100 % 360, 0) or Angle(0, RealTime() *30 % 360, 0) -- МЕДЛЕННОЕ вращение
    
    -- Если сейчас перетаскивание, обновляем позицию и запоминаем время
    if self.isDragging then
        self.currentAngle = ent:GetAngles()
        self.lastDragTime = RealTime()
        self.userAngle = ent:GetAngles()  -- Запоминаем угол пользователя
    else
        -- Если не перетаскиваем, плавно возвращаемся к целевому углу
        
        -- Проверяем, прошло ли достаточно времени после последнего перетаскивания
        local timeSinceDrag = RealTime() - self.lastDragTime
        
        if timeSinceDrag > self.returnDelay and self.userAngle then
            -- Плавно интерполируем от запомненного угла пользователя к целевому
            
            -- Скорость возврата зависит от времени (чем дольше, тем ближе к цели)
            local progress = (timeSinceDrag - self.returnDelay) * self.returnSpeed
            progress = math.min(progress, 1)  -- Не больше 1 (полный возврат)
            
            -- Интерполяция углов по всем осям
            local startAngle = self.userAngle
            local targetY = self.targetAngle.y
            
            -- Для вертикали возвращаемся к 0 (горизонтально)
            local targetP = self.targetAngle.p
            
            -- Находим кратчайший путь для горизонтали
            local diffY = (targetY - startAngle.y + 540) % 360 - 180
            local newY = startAngle.y + diffY * progress
            
            -- Вертикаль интерполируем к 0
            local newP = startAngle.p * (1 - progress) + targetP * progress
            
            self.currentAngle = Angle(newP, newY, 0)
            
            -- Если достигли цели, сбрасываем userAngle
            if progress >= 1 then
                self.userAngle = nil
            end
        elseif not self.userAngle then
            -- Если нет пользовательского угла, используем целевой
            self.currentAngle = self.targetAngle
        else
            -- Во время задержки держим угол пользователя
            self.currentAngle = self.userAngle
        end
    end
    
    -- Применяем текущий угол к модели
    ent:SetAngles(self.currentAngle)
    
    NetricsaUIPause.Animate(self)
end

-- Обработка мыши (та же, что и раньше)
function modelPanel:OnMousePressed(mouseCode)
    if mouseCode == MOUSE_LEFT then
        self.isDragging = true
        self.dragStartX, self.dragStartY = input.GetCursorPos()
        
        local ent = self:GetEntity()
        if IsValid(ent) then
            self.dragStartAngles = ent:GetAngles()
            self.currentAngle = ent:GetAngles()
            self.userAngle = ent:GetAngles()
        end
        
        self:SetCursor("sizeall")
        self:MouseCapture(true)
        return true
    end
    
    if mouseCode == MOUSE_WHEEL_UP or mouseCode == MOUSE_WHEEL_DOWN then
        return true
    end
end

function modelPanel:OnMouseReleased(mouseCode)
    if mouseCode == MOUSE_LEFT and self.isDragging then
        self.isDragging = false
        self.lastDragTime = RealTime()
        
        local ent = self:GetEntity()
        if IsValid(ent) then
            self.userAngle = ent:GetAngles()
        end
        
        self:SetCursor("arrow")
        self:MouseCapture(false)
        return true
    end
end

function modelPanel:OnMouseWheeled(delta)
    local curFOV = self:GetFOV()
    local newFOV = curFOV - delta * 5
    newFOV = math.Clamp(newFOV, 10, 80)
    self:SetFOV(newFOV)
    return true
end

function modelPanel:Think()
    if self.isDragging then
        local x, y = input.GetCursorPos()
        local dx = x - self.dragStartX
        local dy = y - self.dragStartY
        
        local ent = self:GetEntity()
        if IsValid(ent) then
            local newAng = Angle(
                math.Clamp(self.dragStartAngles.p + dy * 0.5, -90, 90),
                self.dragStartAngles.y + dx * 0.5,
                0
            )
            ent:SetAngles(newAng)
            self.currentAngle = newAng
            self.userAngle = newAng
        end
    end
end
            local textPanel = vgui.Create("DPanel", bottomPanel)
            if NetricsaHD and NetricsaHD.IsActive() then bottomPanel._hdText=textPanel end
            NetricsaUtils.NoBG(textPanel)
            textPanel:Dock(FILL)
            textPanel:DockMargin(10, 0, 0, 0)
            textPanel.Paint = function(self, w, h)
                if NetricsaBFE.Panel(self,w,h,false) then return end
                surface.SetDrawColor(255,255,255,255)
                surface.SetMaterial(bgMatText)
                surface.DrawTexturedRect(0, 0, w, h)
            end

            CodexInset(textPanel,false)
            local descBox = NetricsaBFE.CreateDescription(textPanel)
            descBox:Dock(FILL)
            descBox:SetVerticalScrollbarEnabled(true)
            function descBox:PerformLayout()
                self:SetFontInternal(NetricsaBFE.Font("text"))
                self:SetFGColor(NetricsaBFE.UseMeasuredModel() and NetricsaStyle.color or Color(255, 255, 0))
            end
            descBox:SetText("Выберите оружие сверху.")

            NetricsaBFE.InstallModel(modelPanel,"weapon")
            local function OpenWeapon(class)
                bottomPanel.CurrentWeapon = class
    contentPanel.CurrentWeapon = class
    NetricsaClassic.Record("weapons",class)
                NetricsaData.READ_STATUS.weapons[class] = true
                NetricsaData.SaveProgress()
                local data = NetricsaData.WEAPONS[class]
                if data.catalogOnly then
                    modelPanel:SetVisible(false)
                    NetricsaUtils.SetAnimatedText(descBox,NetricsaData.LoadDescription(class) or "No data available.",10,0.005)
                    return
                end
                modelPanel:SetVisible(true)
                if NetricsaBFE.IsActive() then
                    local mdl=NetricsaBFE.WeaponModel(class,data.mdl)
                    if mdl then modelPanel:SetModel(mdl) else NetricsaBFE.BeginEmpty(modelPanel,class) end
                else modelPanel:SetModel(NetricsaData.WeaponPreviewModel(class,data.mdl) or "models/weapons/w_pistol.mdl") end
                local ent = modelPanel:GetEntity()
                if IsValid(ent) then
                    if NetricsaBFE.UseMeasuredModel() then
                        NetricsaBFE.BeginModel(modelPanel,ent,class)
                    else
                        NetricsaUtils.FitModel(ent, modelPanel)
                    end
                end
                local desc = NetricsaData.LoadDescription(class) or "No data available."
                NetricsaUtils.SetAnimatedText(descBox, desc, 10, 0.005) -- быстрее печать
            end

            for class, data in pairs(NetricsaData.WEAPONS) do
                local displayName = NetricsaData.GetEnemyDisplayName(class)
                local btn = vgui.Create("DButton", weaponScroll)
                btn:Dock(TOP)
                btn:DockMargin(5, 2, 5, 2)
                btn:SetTall(NetricsaBFE.ListRow())
                btn:SetText("")
                btn.Paint = function(self, w, h)
                    local color
                    if bottomPanel.CurrentWeapon == class then
                        color = Color(255,255,255)
                    elseif NetricsaData.READ_STATUS.weapons[class] then
                        color = Color(150,150,150)
                    else
                        color = NetricsaStyle.color
                    end
                    local drawEntry=NetricsaHD and NetricsaHD.DrawText or draw.SimpleText; drawEntry(displayName, NetricsaBFE.Font("text"), 5, h/2, NetricsaBFE.ListColor(color,bottomPanel.CurrentWeapon==class,self:IsHovered()), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end
                btn._bfeEntryKey="weapon:"..class
                 btn.DoClick = function() OpenWeapon(class) end
                NetricsaBFE.EntryButtonSounds(btn)
            end

            local prior = NetricsaClassic.Take("weapons")
            if prior and NetricsaData.WEAPONS[prior] then OpenWeapon(prior) else NetricsaData.OpenFirstUnread(L("tabs","weapons"), OpenWeapon) end

        elseif tabName == L("tabs","statistics") then
            local style = NetricsaStyle or STYLES.Revolution
            local bgMatText = Material(style.text, "noclamp smooth")

            -- ВЕРХ: панель с заголовком
            local headerPanel = vgui.Create("DPanel", contentPanel)
            NetricsaUtils.NoBG(headerPanel)
            headerPanel:Dock(TOP)
            headerPanel:SetTall(200)
            NetricsaBFE.TopPanel(headerPanel)
            local upMat = Material(NetricsaStyle.up or "netricsa/up_bg.png", "noclamp smooth")
            headerPanel.Paint = function(self, w, h)
                if not NetricsaBFE.Panel(self,w,h,false) then
                    surface.SetDrawColor(255,255,255,255)
                    surface.SetMaterial(upMat)
                    surface.DrawTexturedRect(0, 0, w, h)
                end

                local mapName = game.GetMap()
                if self._netricsaMap~=mapName then
                    self._netricsaMap=mapName
                    local desc=NetricsaData.LoadDescription(mapName)
                    self._netricsaTitle=desc and string.match(desc,"([^\n\r]+)") or mapName
                end
                local firstLine=self._netricsaTitle or mapName
                draw.SimpleText(firstLine, NetricsaBFE.Font("title"), 20, 10, style.color,
                    TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            end

            -- НИЗ: слева картинка уровня, справа статистика
            local bottomPanel = vgui.Create("DPanel", contentPanel)
            if NetricsaHD and NetricsaHD.IsActive() then contentPanel._hdBottom=bottomPanel end
            NetricsaUtils.NoBG(bottomPanel)
            bottomPanel:Dock(FILL)
            bottomPanel:DockMargin(0, 10, 0, 0)

            -- слева картинка карты
            local mapImagePanel = vgui.Create("DPanel", bottomPanel)
            if NetricsaHD and NetricsaHD.IsActive() then bottomPanel._hdVisual=mapImagePanel end
            mapImagePanel:Dock(LEFT)
            mapImagePanel:SetWide(NetricsaClassic.PanelWidth(contentPanel))
            mapImagePanel.Paint = function(self, w, h)
                local mapToShow = game.GetMap()
                local levelImagePath = "levels/" .. mapToShow .. ".png"
                if file.Exists("materials/" .. levelImagePath, "GAME") then
                    NetricsaStaticFrame.Draw(levelImagePath,Material(levelImagePath,"noclamp smooth"),0,0,w,h)
                else
                    surface.SetDrawColor(100,100,100,255)
                    surface.DrawRect(0, 0, w, h)
                    draw.SimpleText("No Level Image",NetricsaBFE.Font("text"), w/2, h/2,
                        Color(255,255,255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
            end

            -- справа текст статистики (СДЕЛАЕМ ЕГО ОБНОВЛЯЕМЫМ)
            local statsPanel = vgui.Create("DPanel", bottomPanel)
            if NetricsaHD and NetricsaHD.IsActive() then bottomPanel._hdText=statsPanel end
            NetricsaUtils.NoBG(statsPanel)
            statsPanel:Dock(FILL)
            statsPanel:DockMargin(10, 0, 0, 0)
            
            -- 🔹 ДОБАВИМ ТАЙМЕР ДЛЯ ОБНОВЛЕНИЯ СТАТИСТИКИ В РЕАЛЬНОМ ВРЕМЕНИ
            local statsThinkTimer = "NetricsaStatsThink_" .. tostring({})
            timer.Create(statsThinkTimer, 0.5, 0, function()
                if not IsValid(statsPanel) then
                    timer.Remove(statsThinkTimer)
                    return
                end
                statsPanel:InvalidateLayout() -- Принудительное обновление
            end)
            
-- В разделе таба статистики (elseif tabName == L("tabs","statistics") then)
-- Обновляем функцию отрисовки статистики:

statsPanel.Paint = function(self, w, h)
    if not NetricsaBFE.Panel(self,w,h,false) then
        surface.SetDrawColor(255,255,255,255)
        surface.SetMaterial(bgMatText)
        surface.DrawTexturedRect(0, 0, w, h)
    end

    -- СТАТИСТИКА
    local killedEnemies = stats_kills or 0
    local totalEnemiesOnMap = stats_maxEnemies or math.max(stats_totalEnemies or 0, stats_kills or 0)
    
    local foundSecrets = (stats_secrets or 0)
    local totalSecrets = (stats_secrets_total or 0)
    local mapFound, mapTotal = hook.Run("Netricsa_MapSecrets")
    if isnumber(mapFound) and isnumber(mapTotal) and mapTotal >= 0 then
        totalSecrets = math.max(0, math.floor(mapTotal))
        foundSecrets = math.Clamp(math.floor(mapFound), 0, totalSecrets)
    end
    
    local totalScore = NetricsaData.GetTotalScore() or 0 -- НОВОЕ: получаем очки
    NetricsaData.GetNPCAliasKey = GetNPCAliasKey
    
    local playTime = "00:00"
    if stats_startTime and stats_startTime > 0 then
        playTime = string.ToMinutesSeconds(CurTime() - stats_startTime)
    end

    -- НОВОЕ порядок: SCORE -> KILLS -> SECRETS -> TIME
    local scoreText = string.format("%s: %d", L("ui", "score"), totalScore)
    local killsText = string.format("%s: %d/%d", L("ui","kills"), killedEnemies, totalEnemiesOnMap)
    local secretsText = string.format("%s: %d/%d", L("ui","secrets"), foundSecrets, totalSecrets)
    local timeText = L("ui","game_time") .. ": " .. playTime

    -- рисуем текст
    draw.SimpleText(L("ui","total"), NetricsaBFE.Font("title"), 20, 20, style.color, TEXT_ALIGN_LEFT)
    draw.SimpleText(scoreText, NetricsaBFE.Font("text"), 20, 60, style.color, TEXT_ALIGN_LEFT) -- ПЕРВЫЙ
    draw.SimpleText(killsText, NetricsaBFE.Font("text"), 20, 90, style.color, TEXT_ALIGN_LEFT)
    draw.SimpleText(secretsText, NetricsaBFE.Font("text"), 20, 120, style.color, TEXT_ALIGN_LEFT)
    draw.SimpleText(timeText, NetricsaBFE.Font("text"), 20, 150, style.color, TEXT_ALIGN_LEFT)
end
            
            -- 🔹 ПРИ СОЗДАНИИ ВКЛАДКИ СРАЗУ ЗАПРАШИВАЕМ АКТУАЛЬНУЮ СТАТИСТИКУ
            timer.Simple(0.1, function()
                if IsValid(contentPanel) then
                    print("[Netricsa] Requesting fresh stats for statistics tab")
                    RunConsoleCommand("netricsa_check")
                end
            end)
        end
        NetricsaBFE.LayoutTab(contentPanel,tabName)
    end

    -- Expose function
    NetricsaTabs = {
        SwitchTab = SwitchTab
    }

    -- Update current tab when switching
    local originalSwitchTab = SwitchTab
    function SwitchTab(tabName)
        originalSwitchTab(tabName)
        if NetricsaMain.UpdateCurrentTab then
            NetricsaMain.UpdateCurrentTab(tabName)
        end
    end
end