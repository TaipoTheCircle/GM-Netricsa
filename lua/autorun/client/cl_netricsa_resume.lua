if not CLIENT then return end
NetricsaResume = NetricsaResume or {}
local R=NetricsaResume
local enabled=CreateClientConVar("netricsa_remember_reading","0",true,false,"Resume the most recently viewed NETRICSA section and card")
local right=CreateClientConVar("netricsa_right_mouse_close","1",true,false,"Close NETRICSA with the right mouse button")
local path="netricsa_last_reading.json"
local kinds={tactical=true,strategic=true,weapons=true,enemies=true,fractions=true,planets=true,statistics=true,inventory=true}
local function kindOf(label)
    for k in pairs(kinds) do if k~="inventory" and L("tabs",k)==label then return k end end
end
local function styleID()
    return NetricsaClassic and NetricsaClassic.StyleID and NetricsaClassic.StyleID()
end
local function clean(t)
    if type(t)~="table" or not kinds[t.kind] then return end
    return {kind=t.kind,card=type(t.card)=="string" and #t.card<=512 and t.card or nil,
        style=type(t.style)=="string" and t.style or nil,scope=t.scope=="all" and "all" or nil,
        mode=t.mode=="list" and "list" or nil,
        scroll=math.Clamp(tonumber(t.scroll) or 0,0,1000000),
        listScroll=math.Clamp(tonumber(t.listScroll) or 0,0,1000000)}
end
function R.Enabled() return enabled:GetBool() end
function R.Get()
    if not enabled:GetBool() then return end
    local raw=file.Read(path,"DATA")
    if raw then return clean(util.JSONToTable(raw)) end
end
function R.Clear()
    if file.Exists(path,"DATA") then file.Delete(path) end
end
local function findList(p)
    if not IsValid(p) then return end
    if p.GetVBar and p.GetName and p:GetName()=="DScrollPanel" then return p end
    for _,v in ipairs(p:GetChildren()) do local list=findList(v);if list then return list end end
end
function R.Snapshot(frame)
    if not IsValid(frame) then return end
    local t
    if frame._netricsaResumeSnapshot then t=frame._netricsaResumeSnapshot() else
        local kind=kindOf(_G.NetricsaCurrentTab)
        local c=NetricsaClassic
        if kind then t={kind=kind,card=c and c.lastKind==kind and c.lastCard or nil} end
        local list=findList(_G.NetricsaContentPanel)
        if t and IsValid(list) and IsValid(list:GetVBar()) then t.listScroll=list:GetVBar():GetScroll() end
    end
    if t then t.style=styleID();return clean(t) end
end
function R.Save(frame)
    if not enabled:GetBool() then return end
    local t=R.Snapshot(frame)
    if not t then return end
    local raw=util.TableToJSON(t)
    if raw and raw~=file.Read(path,"DATA") then file.Write(path,raw) end
end
function R.Prepare(frame)
    if not enabled:GetBool() then return end
    local c=NetricsaClassic
    -- A live style/language switch takes priority over persisted reading history.
    if not c or c.pendingTab then return end
    local t=R.Get()
    if not t then return end
    frame._netricsaResumeRestore=t
    local k=t.kind=="inventory" and "weapons" or t.kind
    if NetricsaAdvance and NetricsaAdvance.IsActive() then k=t.kind end
    c.pendingTab=k;c.pendingKind=k;c.pendingCard=t.card
end
function R.Attach(frame)
    if frame._netricsaResumeAttached then return end
    frame._netricsaResumeAttached=true
    local close=frame.Close
    frame.Close=function(self,...)
        if not self._classicClosing and not self._bfeClosing and not self._netricsaSavingClose then
            self._netricsaSavingClose=true;R.Save(self);self._netricsaSavingClose=false
        end
        return close(self,...)
    end
    local t=frame._netricsaResumeRestore
    if t and t.style==styleID() and not frame._netricsaResumeSnapshot and t.listScroll>0 then
        local panel=_G.NetricsaContentPanel
        local tab=_G.NetricsaCurrentTab
        local list=findList(panel)
        NetricsaUIPause.Simple(0,function()
            if IsValid(frame) and IsValid(list) and _G.NetricsaCurrentTab==tab then
                list:InvalidateLayout(true)
                local bar=list:GetVBar()
                if IsValid(bar) then bar:SetScroll(t.listScroll) end
            end
        end)
    end
end
local wasRight=false
NetricsaUIPause.AddThink("Netricsa_RightMouseClose",function()
    local down=input.IsMouseDown(MOUSE_RIGHT)
    local pressed=down and not wasRight
    wasRight=down
    if not pressed or not right:GetBool() then return end
    local frame=_G.NetricsaFrame
    if not IsValid(frame) or not frame:IsVisible() or frame._classicClosing or frame._bfeClosing then return end
    if gui.IsGameUIVisible() or gui.IsConsoleVisible() or (NetricsaIsEnabled and not NetricsaIsEnabled()) then return end
    local hover=vgui.GetHoveredPanel()
    local owns=false
    for i=1,64 do
        if not IsValid(hover) then break end
        if hover==frame or (IsValid(frame._classicMenu) and hover==frame._classicMenu) then owns=true;break end
        hover=hover:GetParent()
    end
    if not owns then return end
    if NetricsaClassic and NetricsaClassic.CloseOwnedMenu then NetricsaClassic.CloseOwnedMenu(frame) end
    if not frame._classicNativeClose and not frame._bfeNativeClose and not frame._codexNativeClose then
        hook.Run("OnNetricsaClosed")
    end
    frame:Close()
end)
hook.Add("ShutDown","Netricsa_SaveLastReading",function()
    local f=_G.NetricsaFrame
    if IsValid(f) and f:IsVisible() and not f._classicClosing and not f._bfeClosing then R.Save(f) end
end)
