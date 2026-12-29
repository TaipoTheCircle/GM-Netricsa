if CLIENT then

NetricsaCursorMaterial = nil
NetricsaCursorSize = 32

-- Own the cursor only over the visible NETRICSA frame and its children.
-- Other popups, game menus, console and other addons keep their own cursors.
hook.Remove("DrawOverlay", "Netricsa_CustomCursor")
hook.Remove("DrawOverlay", "Netricsa_DebugOverlay")
hook.Remove("InitPostEntity", "Netricsa_InitCursor")
local previous, previousCursor, lastPath
local function materialForStyle()
    local path = NetricsaStyle and NetricsaStyle.cursor
    if NetricsaClassic and NetricsaClassic.IsActive() then path = NetricsaClassic.Cursor() end
    if path ~= lastPath then
        lastPath = path
        NetricsaCursorMaterial = path and Material(path, "noclamp smooth") or nil
    end
    return NetricsaCursorMaterial and not NetricsaCursorMaterial:IsError()
end
local function nativeCursor(p)
    if p.GetCursor then
        local c = p:GetCursor()
        if type(c) == "string" and c ~= "" then return c end
    end
    if p.isDragging ~= nil then return p.isDragging and "sizeall" or "arrow" end
    local name = p:GetName()
    if name == "DTextEntry" then return "beam" end
    if name == "DButton" then return "hand" end
    return "arrow"
end
local function restore()
    if IsValid(previous) then
        -- A model preview may have changed its native cursor during drag.
        local c = nativeCursor(previous)
        if previous.isDragging ~= nil then
            c = previous.isDragging and "sizeall" or "arrow"
        elseif not previous.GetCursor or c == "blank" then
            c = previousCursor or "arrow"
        end
        previous:SetCursor(c)
    end
    previous, previousCursor = nil, nil
end
local function ownedPanel()
    -- BFE uses the operating-system cursor; prepare() restores any previous
    -- Classic cursor ownership immediately on a hot style switch.
    if (NetricsaBFE and NetricsaBFE.IsActive()) or (NetricsaHD and NetricsaHD.IsActive()) then return end
    if NetricsaIsEnabled and not NetricsaIsEnabled() then return end
    if not IsValid(NetricsaFrame) or not NetricsaFrame:IsVisible() then return end
    if gui.IsGameUIVisible() or gui.IsConsoleVisible() or not materialForStyle() then return end
    local hovered = vgui.GetHoveredPanel()
    if not IsValid(hovered) or (not vgui.CursorVisible() and hovered ~= previous) then return end
    if hovered:GetName() == "DTextEntry" then return end
    local p = hovered
    for i=1,64 do
        if not IsValid(p) or not p:IsVisible() then return end
        if p == NetricsaFrame then return hovered end
        p = p:GetParent()
    end
end
local function prepare()
    local panel = ownedPanel()
    if panel ~= previous then
        restore()
        if IsValid(panel) then
            previous, previousCursor = panel, nativeCursor(panel)
        end
    end
    if not IsValid(previous) then return false end
    local c = nativeCursor(previous)
    if previous.GetCursor and c ~= "blank" then previousCursor = c end
    previous:SetCursor("blank")
    return true
end
hook.Add("Think", "Netricsa_CustomCursor", function() prepare() end)
hook.Add("PostRenderVGUI", "Netricsa_CustomCursor", function()
    if not prepare() then return end
    local x,y = input.GetCursorPos()
    if x < 0 or y < 0 or x >= ScrW() or y >= ScrH() then return end
    local size = NetricsaCursorSize
    surface.SetMaterial(NetricsaCursorMaterial)
    surface.SetDrawColor(255,255,255,255)
    if NetricsaClassic and NetricsaClassic.IsActive() then
        -- Original pointer atlas uses the TIP, not its center, as the hotspot.
        surface.DrawTexturedRect(x,y,size,size)
    else
        surface.DrawTexturedRect(x-size/2,y-size/2,size,size)
    end
end)
hook.Add("OnNetricsaClosed", "Netricsa_CursorRestore", restore)
hook.Add("InitPostEntity", "Netricsa_CursorRestore", restore)
hook.Add("PostCleanupMap", "Netricsa_CursorRestore", restore)
hook.Add("ShutDown", "Netricsa_CursorRestore", restore)

if not NetricsaMain then
    NetricsaMain = {}
    print("[Netricsa] NetricsaMain initialized in hooks")
end

net.Receive("Netricsa_AddScoreForNPC", function()
    if NetricsaIsEnabled and not NetricsaIsEnabled() then return end
    if not NetricsaData then 
        print("[Netricsa] NetricsaData not ready yet")
        return 
    end
    local npcClass = net.ReadString()
    local score = NetricsaData.GetNPCScore and NetricsaData.GetNPCScore(npcClass) or 100
    
    print("[Netricsa] Adding score for killing " .. npcClass .. ": +" .. score)
    if NetricsaData.AddScore then
        NetricsaData.AddScore(score)
    end
end)

-- 🔹 Проверка, открыт ли интерфейс Netricsa или скрыт HUD
local function IsNetricsaHidden()
    if NetricsaIsEnabled and not NetricsaIsEnabled() then return true end
    return (IsValid(NetricsaFrame) and NetricsaFrame:IsVisible()) 
           or not GetConVar("cl_drawhud"):GetBool()
end

-- HUD отрисовка (Score, Mail, Scan Text)
hook.Add("HUDPaint", "NetricsaScoreIcon", function()
    if IsNetricsaHidden() then return end
    if not NetricsaData or not NetricsaStyle or not NetricsaStyle.score then return end
    
    local totalScore = NetricsaData.GetTotalScore and NetricsaData.GetTotalScore() or 0
    
    local iconMat = Material(NetricsaStyle.score, "noclamp smooth")
    
    local texW = iconMat and iconMat:Width() or 0
    local texH = iconMat and iconMat:Height() or 0
    if texW <= 0 or texH <= 0 then
        texW, texH = 64, 64
    end
    
    local maxSize = 160
    local scale = math.min(maxSize / texW, maxSize / texH)
    local drawW, drawH = math.floor(texW * scale), math.floor(texH * scale)
    
    local x = 20
    local y = 20
    
    surface.SetDrawColor(255, 255, 255, 255)
    surface.SetMaterial(iconMat)
    surface.DrawTexturedRect(x, y, drawW, drawH)
    
    local cx, cy = x + drawW / 2, y + drawH / 2
    local scoreText = tostring(totalScore)
    
    draw.SimpleText(scoreText, "NetricsaTitle", cx + 1, cy + 1, 
        Color(0, 0, 0, 180), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(scoreText, "NetricsaTitle", cx, cy, 
        NetricsaStyle.color or Color(255, 255, 0), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

hook.Add("HUDPaint","NetricsaScanText",function()
    if IsNetricsaHidden() then return end
    if not NetricsaData then return end
    if NetricsaData.showScan then
        local alpha = math.abs(math.sin(CurTime()*4))*255
        local style = NetricsaStyle or STYLES.Revolution
        local scanColor = Color(style.color.r, style.color.g, style.color.b, alpha)
        
        draw.SimpleText(L("ui","scanning"), "NetricsaBig", ScrW()/2, 170, 
            scanColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end)

hook.Add("HUDPaint", "NetricsaMailIcon", function()
    if IsNetricsaHidden() then return end
    if not NetricsaData or not NetricsaStyle or not NetricsaStyle.mail then return end

    local unread = 0
    if NetricsaData.GetUnreadCount then
        unread = NetricsaData.GetUnreadCount("maps") + NetricsaData.GetUnreadCount(L("tabs","enemies")) + NetricsaData.GetUnreadCount(L("tabs","weapons"))
    end
    if unread <= 0 then return end

    local iconMat = Material(NetricsaStyle.mail, "noclamp smooth")

    local texW = iconMat and iconMat:Width() or 0
    local texH = iconMat and iconMat:Height() or 0
    if texW <= 0 or texH <= 0 then
        texW, texH = 64, 64
    end

    local maxSize = 160
    local scale = math.min(maxSize / texW, maxSize / texH)
    local drawW, drawH = math.floor(texW * scale), math.floor(texH * scale)

    local x = ScrW() - drawW - 20
    local y = 20

    local alpha = math.abs(math.sin(CurTime() * 3)) * 255

    surface.SetDrawColor(255, 255, 255, alpha)
    surface.SetMaterial(iconMat)
    surface.DrawTexturedRect(x, y, drawW, drawH)

    local cx, cy = x + drawW / 2, y + drawH / 2
    draw.SimpleText(unread, "NetricsaTitle", cx + 1, cy + 1, Color(0, 0, 0, alpha / 2),
        TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(unread, "NetricsaTitle", cx, cy, Color(255, 0, 0, alpha),
        TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

hook.Add("InitPostEntity", "NetricsaAutoOpen", function()
    timer.Simple(2, function()
        if not IsValid(LocalPlayer()) then return end
        if not NetricsaData then return end

        timer.Simple(0.2, function()
            if NetricsaIsEnabled and not NetricsaIsEnabled() then return end
            local cvar = GetConVar("netricsa_auto_open")
            local shouldOpen = (not cvar) or cvar:GetBool()

            local unread = 0
            if NetricsaData.GetUnreadCount then
                unread = NetricsaData.GetUnreadCount("maps") + NetricsaData.GetUnreadCount(L("tabs","enemies")) + NetricsaData.GetUnreadCount(L("tabs","weapons"))
            end

            if shouldOpen and unread > 0 and NetricsaMain and NetricsaMain.OpenNetricsa then
                print("[Netricsa] Auto-opening interface after InitPostEntity (unread: " .. unread .. ")")
                NetricsaMain.OpenNetricsa()
            elseif unread == 0 then
                print("[Netricsa] Skipping auto-open: no new notifications")
            end
        end)
    end)
end)

local SamVoicePlayed = false

hook.Add("OnNetricsaClosed", "SAM_MAP_VOICES_ClientTrigger", function()
    if NetricsaIsEnabled and not NetricsaIsEnabled() then return end
    if SamVoicePlayed then
        print("[Sam Map Voices] Звук уже был воспроизведён ранее - пропуск.")
        return
    end

    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    SamVoicePlayed = true
    RunConsoleCommand("sam_play_map_voice")

    print("[Sam Map Voices] Клиент запросил воспроизведение звука при закрытии Нетриксы")
end)

hook.Add("InitPostEntity", "SAM_MAP_VOICES_ResetAfterMapChange", function()
    SamVoicePlayed = false
    print("[Sam Map Voices] Флаг воспроизведения сброшен (новая карта)")
end)

-- Автоматическое добавление звуков для всех кнопок Netricsa
hook.Add("OnButtonCreated", "Netricsa_AutoAddSounds", function(btn)
    if not IsValid(btn) then return end
    
    local checkParent = btn
    while IsValid(checkParent) do
        if checkParent == NetricsaFrame then
            if not btn._hasNetricsaSounds then
                btn._hasNetricsaSounds = true
                
                local oldEnter = btn.OnCursorEntered
                btn.OnCursorEntered = function(self, ...)
                    surface.PlaySound("netricsa/button_ssm.wav")
                    if oldEnter then oldEnter(self, ...) end
                end
                
                local oldClick = btn.DoClick
                btn.DoClick = function(self, ...)
                    surface.PlaySound("netricsa/button_ssm_press.wav")
                    if oldClick then oldClick(self, ...) end
                end
            end
            break
        end
        checkParent = checkParent:GetParent()
    end
end)

end