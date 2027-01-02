-- NETRICSA: pause the single-player simulation, not the reader.
if not CLIENT then return end
if NetricsaUIPause and NetricsaUIPause.version==1 then return end
NetricsaUIPause=NetricsaUIPause or {}
local P=NetricsaUIPause
P.version=1
local cv=CreateClientConVar("netricsa_pause_singleplayer","1",true,false,"Pause the single-player world while NETRICSA is open")
local jobs={}
local serial=0
local nextID=0
local owned=false
local attempts=0
local requestedAt=0
local activeFrame=nil
local function frameVisible()
    local f=_G.NetricsaFrame
    return IsValid(f) and f:IsVisible() and (not NetricsaIsEnabled or NetricsaIsEnabled())
end
local function gameMenu()
    return gui.IsGameUIVisible()
end
local function release()
    if not owned then return end
    owned=false
    -- The regular game menu already owns its own engine pause.
    if game.SinglePlayer() and not gameMenu() then RunConsoleCommand("unpause","nomsg") end
end
function P.IsOwned() return owned end
function P.Update()
    local eligible=game.SinglePlayer() and cv:GetBool() and frameVisible() and IsValid(LocalPlayer())
    if not eligible then
        release()
        activeFrame=nil;attempts=0
        return
    end
    local f=_G.NetricsaFrame
    if f~=activeFrame then
        activeFrame=f
        attempts=0
    end
    if gameMenu() or gui.IsConsoleVisible() then return end
    -- Do not take ownership of an engine pause started elsewhere.
    if FrameTime()==0 then if owned then attempts=0 end;return end
    local now=SysTime()
    if attempts>=2 then return end
    if owned and now-requestedAt<.25 then return end
    -- setpause is idempotent (unlike the 'pause' toggle), with no timescale cheats.
    RunConsoleCommand("setpause","nomsg")
    owned=true;attempts=attempts+1;requestedAt=now
end
function P.AddThink(id,fn)
    local last
    local function step()
        local n=FrameNumber()
        if n==last then return end
        last=n
        fn()
    end
    hook.Add("Think",id,step)
    hook.Add("DrawOverlay",id,function()
        -- GM:Think is suspended by the real engine pause; the VGUI still renders.
        if (owned or frameVisible()) and FrameTime()==0 then step() end
    end)
end
function P.Remove(name) jobs[name]=nil end
function P.Create(name,delay,reps,fn)
    jobs[name]={delay=math.max(0,delay),left=math.max(0,reps),fn=fn,at=SysTime()+math.max(0,delay),after=serial+1}
end
function P.Simple(delay,fn)
    nextID=nextID+1
    P.Create(nextID,delay,1,fn)
end
function P.Pump()
    serial=serial+1
    local now=SysTime()
    local due={}
    for id,j in pairs(jobs) do
        if serial>=j.after and now>=j.at then due[#due+1]={id,j} end
    end
    for _,pair in ipairs(due) do
        local id,j=pair[1],pair[2]
        if jobs[id]==j then
            if j.left==1 then jobs[id]=nil
            else
                if j.left>1 then j.left=j.left-1 end
                j.at=now+j.delay;j.after=serial+1
            end
            local ok,err=pcall(j.fn)
            if not ok then
                if jobs[id]==j then jobs[id]=nil end
                ErrorNoHalt("[NETRICSA UI timer] "..tostring(err).."\n")
            end
        end
    end
end
function P.Animate(panel)
    -- Native Classic/BFE already advance using real paint time.
    if (owned or (frameVisible() and FrameTime()==0)) and NetricsaClassic and NetricsaClassic.AdvancePreview and not panel._classicKind then
        NetricsaClassic.AdvancePreview(panel,panel:GetEntity(),RealTime())
    else
        panel:RunAnimation()
    end
end
hook.Add("DrawOverlay","Netricsa_PauseController",function()
    P.Update()
    P.Pump()
end)
hook.Add("ShutDown","Netricsa_PauseRelease",release)
hook.Add("InitPostEntity","Netricsa_PauseReset",function()
    owned=false;attempts=0;activeFrame=nil;jobs={}
end)
concommand.Add("netricsa_release_pause",function()
    if not game.SinglePlayer() then return end
    -- Escape hatch if any other addon prevents the normal close.
    RunConsoleCommand("netricsa_pause_singleplayer","0")
    release()
end)
