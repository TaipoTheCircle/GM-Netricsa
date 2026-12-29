if not CLIENT then return end
NetricsaBFE=NetricsaBFE or {}
local B=NetricsaBFE
local enabled=CreateClientConVar("netricsa_bfe_native","1",true,false,"Use Serious Sam 3 BFE presentation")
local rotate=CreateClientConVar("netricsa_bfe_rotate","0",true,false,"Rotate BFE preview even during annotation scan")
local ambient=CreateClientConVar("netricsa_bfe_local_ambient","1",true,false,"Play optional locally installed original BFE ambience")
local transitionSound=CreateClientConVar("netricsa_bfe_local_transition","1",true,false,"Play locally installed BFE message transition sound")
local scanSound=CreateClientConVar("netricsa_bfe_local_scan","1",true,false,"Play locally installed BFE scan sound")
-- 03-24-33 reference: whole body, rapid torso dolly, upward pan to head,
-- shutter and prose while close-up holds, then full model following dismissal.
local SCAN_ORBIT_END=8.30
local SWEEP_SETTLE_END=9.00
local SCAN_DOLLY_START=10.00
local SCAN_DOLLY_END=11.10
local SCAN_PAN_START=10.55
local SCAN_SHUTTER=11.45
local SCAN_REVEAL=12.05
local WEAPON_SHUTTER=.96
local WEAPON_REVEAL=1.56
local SCAN_RETURN=.65
local IMAGE_SHUTTER=.58
local IMAGE_REVEAL=.83
local colorBody=Color(189,189,159)
local colorBorder=Color(107,104,75)
local colorFocus=Color(239,235,197)
local noop=function()end
function B.IsActive()return enabled:GetBool() and STYLES and NetricsaStyle==STYLES.BFE end
local function scale()return math.Clamp(ScrH()/1080,.55,2)end
local function px(n)return math.floor(n*scale()+.5)end
local function fonts()
    surface.CreateFont("NetricsaBFEText",{font="Myriad Pro SemiCond",size=math.max(13,px(19)),weight=400,extended=true,antialias=true})
    surface.CreateFont("NetricsaBFEDisplay",{font="Myriad Pro Cond",size=math.max(16,px(32)),weight=700,extended=true,antialias=true})
end
fonts();hook.Add("OnScreenSizeChanged","NetricsaBFEFonts",fonts)
function B.Font(kind)
    if B.IsActive() then return kind=="title" and "NetricsaBFEDisplay" or "NetricsaBFEText" end
    return NetricsaClassic.Font(kind)
end
function B.ListRow()return B.IsActive() and math.max(16,px(19)) or NetricsaClassic.ListRow()end
local matCache={}
local function mat(n)
    if not matCache[n] then matCache[n]=Material("netricsa/bfe/"..n..".png","noclamp smooth")end
    return matCache[n]
end
local function grid(w,h,alpha)
    local m=mat("hex_tiles")
    if m:IsError() then return end
    surface.SetMaterial(m);surface.SetDrawColor(255,255,255,alpha)
    local s=px(256)
    surface.DrawTexturedRectUV(0,0,w,h,0,0,w/s,h/s)
end
function B.Background(w,h)
    surface.SetDrawColor(0,0,0,255);surface.DrawRect(0,0,w,h)
    grid(w,h,42)
    -- Native honeycomb appears in slow, dark patches rather than a bright full-screen grid.
    local m=mat("hex_grid")
    if not m:IsError() then
        local s=px(450);surface.SetMaterial(m)
        for i=1,5 do
            local x=w*(.16*i-.05);local y=h*(.12+(.13*i)% .56)
            local a=6+math.floor((math.sin(RealTime()*.5+i)+1)*7)
            surface.SetDrawColor(100,95,70,a)
            surface.DrawTexturedRectUV(x,y,s,s,0,0,1,1)
        end
    end
end
function B.Box(w,h,annotation)
    surface.SetDrawColor(0,0,0,232)
    if annotation then
        local k=px(9)
        draw.NoTexture()
        surface.DrawPoly({{x=k,y=0},{x=w-k,y=0},{x=w,y=k},{x=w,y=h},{x=k,y=h},{x=0,y=h-k},{x=0,y=k}})
        surface.SetDrawColor(164,166,153,220)
        surface.DrawLine(k,0,w-k,0);surface.DrawLine(w-k,0,w-1,k);surface.DrawLine(w-1,k,w-1,h-1)
        surface.DrawLine(w-1,h-1,k,h-1);surface.DrawLine(k,h-1,0,h-k);surface.DrawLine(0,h-k,0,k);surface.DrawLine(0,k,k,0)
    else
        surface.DrawRect(0,0,w,h);surface.SetDrawColor(colorBorder);surface.DrawOutlinedRect(0,0,w,h,1)
    end
end
function B.TopPanel(p)
    if not B.IsActive() then return NetricsaClassic.TopPanel(p) end
    p._bfeList=true
    -- Assign compact geometry immediately, before the list populates or paints.
    p:Dock(NODOCK);p:DockMargin(0,0,0,0);p:SetPos(px(21),px(15))
    local parent=p.GetParent and p:GetParent()
    if IsValid(parent) then parent._bfeListRef=p;parent._bfeBottomRef=nil end
    local w=IsValid(parent) and parent:GetWide() or ScrW()
    p:SetSize(math.min(px(440),w*.28),px(154));p:SetZPos(20)
end
function B.Panel(p,w,h,isModel)
    if not B.IsActive() then return NetricsaClassic.Panel(p,w,h,isModel) end
    if p._bfeList then B.Box(w,h,false) end
    return true
end
function B.StyleScroll(p)
    if not B.IsActive() then return NetricsaClassic.StyleScroll(p) end
    local b=p:GetVBar();if not IsValid(b) then return end
    b:SetWide(px(25));p._drStyled=true
    local function fill(w,h,hot)
        B.Box(w,h,false);surface.SetDrawColor(hot and colorFocus or colorBorder)
    end
    b.Paint=function(self,w,h)B.Box(w,h,false)end
    b.btnUp.Paint=function(self,w,h)fill(w,h,self:IsHovered());draw.NoTexture();surface.DrawPoly({{x=w/2,y=h*.28},{x=w*.28,y=h*.72},{x=w*.72,y=h*.72}})end
    b.btnDown.Paint=function(self,w,h)fill(w,h,self:IsHovered());draw.NoTexture();surface.DrawPoly({{x=w/2,y=h*.72},{x=w*.28,y=h*.28},{x=w*.72,y=h*.28}})end
    b.btnGrip.Paint=function(self,w,h)fill(w,h,self:IsHovered());surface.DrawRect(3,3,math.max(w-6,1),math.max(h-6,1))end
end
function B.ListColor(c,selected,hover)
    if NetricsaHD and NetricsaHD.IsActive() then return NetricsaHD.ListColor(c,selected,hover) end
    if not B.IsActive() then return c end
    if selected or hover then return colorFocus end
    if c.r==255 and c.g==255 and c.b==255 then return colorBody end
    return Color(132,131,109)
end
local function trim(s)return (s:gsub("^%s+",""):gsub("%s+$",""))end
local description={}
for _,k in ipairs({"DESCRIPTION","Description","description","ОПИСАНИЕ","Описание","описание","BESCHREIBUNG","Beschreibung","beschreibung","DESCRIPCIÓN","Description générale"})do description[k]=true end
local stop={}
for _,k in ipairs({"TIPS","Tips","tips","ADVICE","Advice","NOTES","Notes","notes","REMARKS","Remarks","RECOMMENDATIONS","Recommendations","СОВЕТЫ","Советы","советы","ПРИМЕЧАНИЯ","Примечания","примечания","РЕКОМЕНДАЦИИ","CONSEILS","Conseils","conseils","REMARQUES","Remarques","NOTIZEN","Notizen","TIPPS","Tipps","HINWEISE","Hinweise"})do stop[k]=true end
for _,k in ipairs({"TACTICAL ADVICE","PRO TIP","HINTS","NOTE","Notes","ЗАМЕТКИ","Заметки","ПРИМЕЧАНИЕ","Примечание","СОВЕТЫЕ","ТАКТИЧЕСКИЕ СОВЕТЫ","СОВЕТ ОТ ПРОФЕССИОНАЛА","ПОДСКАЗКИ","СОВЕТ","CONSEIL","ASTUCES","RECOMMANDATIONS"})do stop[k]=true end
local ancillary={}
for _,k in ipairs({"KEY LOCATIONS","EXTRA","OBJECTIVE","COMPLICATIONS","FEATURES","HAZARDS","COMPLICATIONS AHEAD","THREAT SUMMARY","SITUATIONAL ANALYSIS","MISSION SNAPSHOT","WHAT'S HERE","HOW TO GET","WHAT TO DO NEXT","YOUR TASK NOW IS","КЛЮЧЕВЫЕ МЕСТА","ДОПОЛНИТЕЛЬНО","ЦЕЛЬ","СЛОЖНОСТИ","ЧТО ЗДЕСЬ ЕСТЬ","ОСОБЕННОСТИ","ОПАСНОСТИ","ВПЕРЕДИ СЛОЖНОСТИ","АНАЛИЗ СИТУАЦИИ","КРАТКОЕ ОПИСАНИЕ УГРОЗЫ","КРАТКОЕ ОПИСАНИЕ МИССИИ","КАК ПРОЙТИ"})do ancillary[k]=true end
local meta={}
for _,k in ipairs({"CLASS","METABOLISM","PERCEPTION","SIZE","HEIGHT","ENDURANCE","HOSTILITY","WEAPON","WEAPONS","AMMO","AMMUNITION","WEIGHT","REWARD","THREAT","TYPE","RATE OF FIRE","КЛАСС","МЕТАБОЛИЗМ","МЕТАБОЛИЗАЦИЯ","ВОСПРИЯТИЕ","РАЗМЕР","РОСТ","ВЫНОСЛИВОСТЬ","ВРАЖДЕБНОСТЬ","ОРУЖИЕ","ПАТРОНЫ","СС","НАГРАДА","УГРОЗА","ОПАСНОСТЬ","CLASSE","METABOLISME","MÉTABOLISME","TAILLE","HOSTILITE","HOSTILITÉ","ARMES","ARME","MUNITIONS","CADENCE DE TIR","RECOMPENSE","RÉCOMPENSE","MENACE","KLASSE","METABOLISMUS","WAHRNEHMUNG","GRÖSSE","AUSDAUER","FEINDSELIGKEIT","WAFFE","WAFFEN","BELOHNUNG","GEFAHR"})do meta[k]=true end
function B.ReadDuration(text)
    local n=0;for _ in tostring(text):gmatch("%S+") do n=n+1 end
    return math.max(8, n/3.2+2)
end
function B.Prose(text)
    text=tostring(text or ""):gsub("^\239\187\191",""):gsub("\r\n","\n"):gsub("\r","\n")
    local lines={};for l in (text.."\n"):gmatch("(.-)\n")do lines[#lines+1]=l end
    local section=nil;local inline=nil
    for i,l in ipairs(lines)do
        local key,rest=l:match("^%s*([^:]+):%s*(.*)$")
        if description[trim(key or l)] then section=i;inline=rest;break end
    end
    local out={}
    if section and inline and inline~="" then out[1]=inline end
    -- Plain story/mission cards have a title separated by an empty line, but do not
    -- discard a genuine first paragraph if their source does not contain a title.
    local first=section and section+1 or 1
    if not section and #lines>2 and trim(lines[2])=="" and #lines[1]<=120 then first=2 end
    for i=first,#lines do
        local l=lines[i];local key=l:match("^%s*([^:]+):")
        key=trim(key or l)
        if stop[key] or (section and ancillary[key]) then break end
        if not meta[key] and not description[key] then out[#out+1]=l end
    end
    return trim(table.concat(out,"\n"))
end
local adviceHead={}
for _,k in ipairs({"TIPS","Tips","tips","ADVICE","Advice","TACTICAL ADVICE","PRO TIP","HINTS","СОВЕТЫ","Советы","советы","СОВЕТЫЕ","Совет от профессионала","СОВЕТ","CONSEILS","Conseils","conseils","CONSEIL","ASTUCES","RECOMMANDATIONS","TIPPS","Tipps","HINWEISE","Hinweise"})do adviceHead[k]=true end
function B.Tips(text)
    text=tostring(text or ""):gsub("^\239\187\191",""):gsub("\r\n","\n"):gsub("\r","\n")
    local found=false;local out={};local current=nil
    local function flush()
        if current and trim(current)~="" then out[#out+1]=trim(current) end
        current=nil
    end
    for line in (text.."\n"):gmatch("(.-)\n") do
        local l=trim(line)
        local k,rest=l:match("^([^:]+):%s*(.*)$")
        k=trim(k or l)
        if not found then
            if adviceHead[k] then found=true;if rest and rest~="" then current=rest end end
        elseif (stop[k] or ancillary[k] or description[k] or meta[k]) and not adviceHead[k] then break
        elseif l=="" then flush()
        else
            local item=l:match("^[-*]%s+(.+)$") or l:match("^%d+[.)]%s+(.+)$") or l:match("^•%s*(.+)$")
            if item then flush();current=item
            elseif current then current=current.." "..l else current=l end
        end
    end
    flush();return out
end
local TOUR_MOVE=1.05
function B.MakeTour(clock,prose,tips)
    local tour={entries={},clock=clock}
    local first={index=1,body=prose,moveAt=clock,reveal=clock+1.58}
    first.finish=math.max(first.reveal+B.ReadDuration(prose),clock+SWEEP_SETTLE_END+.10)
    tour.entries[1]=first
    local ending=first.finish
    for i,tip in ipairs(tips or {}) do
        local entry={index=i+1,body=tip,moveAt=ending,reveal=ending+TOUR_MOVE}
        entry.finish=entry.reveal+B.ReadDuration(tip)
        tour.entries[#tour.entries+1]=entry
        ending=entry.finish
    end
    tour.finish=ending;return tour
end
function B.TourEntry(tour,now)
    for i,e in ipairs(tour.entries) do
        if now<e.finish then return e,i end
    end
    return nil,#tour.entries+1
end
function B.HoldTour(tour,index,now)
    local e=tour.entries[index];if not e or now<e.reveal then return end
    local extra=math.max(0,now+2-e.finish)
    if extra==0 then return end
    e.finish=e.finish+extra;tour.finish=tour.finish+extra
    for i=index+1,#tour.entries do
        local q=tour.entries[i];q.moveAt=q.moveAt+extra;q.reveal=q.reveal+extra;q.finish=q.finish+extra
    end
end
-- Reserve the scrollbar gutter whether or not its grip is visible. The text
-- never depends on the scroll canvas width, preventing a feedback loop at overflow.
function B.WrapText(text,width,font)
    width=math.max(1,width);surface.SetFont(font)
    local out={}
    for paragraph in (text.."\n"):gmatch("(.-)\n") do
        local line=""
        for word in paragraph:gmatch("%S+") do
            local joined=line=="" and word or line.." "..word
            if surface.GetTextSize(joined)<=width then line=joined
            else
                if line~="" then out[#out+1]=line end
                line=""
                if surface.GetTextSize(word)<=width then line=word
                else
                    for ch in word:gmatch("[%z\1-\127\194-\244][\128-\191]*") do
                        if line~="" and surface.GetTextSize(line..ch)>width then out[#out+1]=line;line="" end
                        line=line..ch
                    end
                end
            end
        end
        out[#out+1]=line
    end
    local _,fh=surface.GetTextSize("Ag")
    return table.concat(out,"\n"),#out*math.max(fh,1)+px(4)
end
function B.SyncAnnotation(parent)
    local model=parent._bfeModel
    local image=parent._bfeImage
    local clock=IsValid(model) and model._bfeStart or IsValid(image) and image._bfeStart or parent._bfeStart or RealTime()
    local delay=IsValid(model) and model._bfeHasModel and (model._classicKind=="weapon" and WEAPON_REVEAL or SCAN_REVEAL) or IsValid(image) and IMAGE_REVEAL or .40
    if IsValid(model) and model._bfeHasModel and model._classicKind=="npc" then
        local tour=B.MakeTour(clock,parent._bfeText or "",parent._bfeTips)
        parent._bfeTour=tour;model._bfeTour=tour
        model._bfeTourBones={};model._bfeTourUsed={};model._bfeTourFallback=0;model._bfeTourShutters={}
        parent._bfeTourIndex=0
        delay=tour.entries[1].reveal-clock
        parent._bfeDismissAt=tour.finish
    else
        parent._bfeTour=nil
        if IsValid(model) then model._bfeTour=nil end
        parent._bfeDismissAt=clock+delay+B.ReadDuration(parent._bfeText or "")+1
    end
    parent._bfeRevealAt=clock+delay
    parent._bfeBoxAt=parent._bfeRevealAt-((IsValid(model) and model._bfeHasModel or IsValid(image)) and .18 or 0)
    if IsValid(model) then model._bfeRotateAt=parent._bfeDismissAt end
end
function B.AnnotationReady(parent)
    return RealTime()>=(parent._bfeRevealAt or math.huge)
end
function B.CreateDescription(parent)
    if not B.IsActive() then return NetricsaClassic.CreateDescription(parent) end
    parent._bfeTextPanel=true
    local bottom=parent:GetParent()
    if IsValid(bottom) then
        bottom._bfeTextRef=parent
        local content=bottom:GetParent()
        if IsValid(content) then content._bfeBottomRef=bottom end
    end
    local outer=vgui.Create("DPanel",parent);outer._bfeDescription=true;outer.Paint=noop
    local scroll=vgui.Create("DScrollPanel",outer);scroll:Dock(FILL);scroll:DockMargin(px(18),px(10),px(12),px(10));B.StyleScroll(scroll)
    local body=vgui.Create("DLabel",scroll);body:Dock(NODOCK);body:SetWrap(false);body:SetAutoStretchVertical(false);body:SetFont(B.Font("text"));body:SetTextColor(colorBody)
    body:SetText("");body:SetContentAlignment(7);body:SetPos(0,0);body:SetAlpha(0)
    outer._bfeBody=body;outer._bfeScroll=scroll;outer._bfeFull="";parent._bfeDesc=outer
    function outer:SetText(s)
        self._bfeFull=B.Prose(s);self._bfeStart=RealTime();self._bfeRendered=-1
        self._bfeLayoutKey=nil;self._bfeRendered=-1;body:SetAlpha(0);scroll:GetVBar():SetScroll(0)
        if IsValid(parent) then
            parent._bfeStart=self._bfeStart;parent._bfeText=self._bfeFull;parent._bfeTips=B.Tips(s)
            B.SyncAnnotation(parent);parent:SetVisible(true)
        end
    end
    function outer:SetFontInternal(font)
        if self._bfeFont~=font then self._bfeFont=font;body:SetFont(font);self._bfeLayoutKey=nil end
    end
    function outer:SetFGColor(c)body:SetTextColor(colorBody)end
    function outer:SetVerticalScrollbarEnabled(v)end
    function outer:GotoTextStart()scroll:GetVBar():SetScroll(0)end
    function outer:Think()
        if IsValid(parent) then
            local tour=parent._bfeTour
            if tour then
                local now=RealTime()
                local entry,index=B.TourEntry(tour,now)
                if not entry then parent:SetVisible(false);return end
                if parent._bfeTourIndex~=index then
                    parent._bfeTourIndex=index
                    self._bfeFull=entry.body;self._bfeLayoutKey=nil;self._bfeRendered=-1
                    body:SetText("");body:SetAlpha(0);scroll:GetVBar():SetScroll(0)
                    parent._bfeRevealAt=entry.reveal;parent._bfeBoxAt=entry.reveal-.18
                end
            end
            local width=math.max(1,parent:GetWide()-px(18)-px(12)-px(25)-px(3))
            local font=self._bfeFont or B.Font("text")
            local key=width..":"..font..":"..scale()
            if self._bfeLayoutKey~=key then
                self._bfeLayoutKey=key
                local wrapped,height=B.WrapText(self._bfeFull,width,font)
                self._bfeLines={}
                for line in (wrapped.."\n"):gmatch("(.-)\n") do self._bfeLines[#self._bfeLines+1]=line end
                self._bfeRendered=-1;body:SetSize(width,height)
                local want=math.min(parent._bfeMaxH or px(650),math.max(px(120),height+px(20)))
                parent._bfeWantedH=want
                if parent:GetTall()~=want then parent:SetTall(want)end
            end
            local age=RealTime()-(parent._bfeRevealAt or math.huge)
            if self._bfeLines then
                local count=math.Clamp(math.floor(age/.09)+1,0,#self._bfeLines)
                if count~=self._bfeRendered then
                    self._bfeRendered=count
                    body:SetText(table.concat(self._bfeLines,"\n",1,count))
                end
            end
            local alpha=math.Clamp(age/.14,0,1)
            body:SetAlpha(math.floor(alpha*255));scroll:GetVBar():SetAlpha(math.floor(alpha*255))
            -- Do not dismiss a long card before its prose can be read; hovering
            -- or scrolling buys additional time. Story/map/faction tabs stay open.
            if IsValid(parent._bfeModel) and B.AnnotationReady(parent) then
                local hovering=parent:IsHovered() or scroll:IsHovered() or body:IsHovered()
                if input and input.GetCursorPos then
                    local cx,cy=input.GetCursorPos();local x,y=parent:LocalToScreen(0,0)
                    hovering=hovering or (cx>=x and cx<x+parent:GetWide() and cy>=y and cy<y+parent:GetTall())
                end
                if hovering then
                    if tour then
                        B.HoldTour(tour,parent._bfeTourIndex,RealTime())
                        parent._bfeDismissAt=tour.finish
                    else parent._bfeDismissAt=math.max(parent._bfeDismissAt or 0,RealTime()+2) end
                    parent._bfeModel._bfeRotateAt=parent._bfeDismissAt
                end
                if RealTime()>=(parent._bfeDismissAt or math.huge) then
                    parent:SetVisible(false)
                end
            end
        end
    end
    return outer
end
function B.AnimateText(rt,text)
    if not B.IsActive() or not rt._bfeDescription then return false end
    timer.Remove("NetricsaTextAnim");rt:SetText(text);return true
end
local function ease(t)t=math.Clamp(t,0,1);return t*t*(3-2*t)end
local function validModel(path)
    return type(path)=="string" and path~="" and util.IsValidModel(path)
end
function B.WeaponModel(class,saved)
    local def=weapons.GetStored(class)
    local world=def and def.WorldModel
    if validModel(saved) and saved~="models/weapons/w_pistol.mdl" then return saved end
    if validModel(world) then return world end
    if class=="weapon_pistol" and validModel(saved) then return saved end
end
-- Only a genuine selection change gets the native message-close effect.
-- The automatic model scan loop below never calls this path or read/save code.
function B.StopTransition(frame)
    if not IsValid(frame) then return end
    frame._bfeTransitionToken=(frame._bfeTransitionToken or 0)+1
    local channel=frame._bfeTransitionAudio;frame._bfeTransitionAudio=nil
    if IsValid(channel) then channel:Stop() end
end
function B.EntryChanged(panel,key,play)
    local frame=_G.NetricsaFrame
    if not IsValid(frame) or frame._bfeClosing or not B.IsActive() or not key then return end
    local previous=frame._bfeLastEntryKey;frame._bfeLastEntryKey=key
    if not previous or previous==key or not play then return end
    B.StopTransition(frame)
    local path="sound/netricsa/bfe/local_transition.wav"
    if not transitionSound:GetBool() or not sound or not sound.PlayFile or not file.Exists(path,"GAME") then return end
    local token=frame._bfeTransitionToken
    sound.PlayFile(path,"noplay",function(channel)
        if not IsValid(channel) then return end
        if not IsValid(frame) or frame._bfeClosing or not B.IsActive() or frame._bfeTransitionToken~=token or not transitionSound:GetBool() then channel:Stop();return end
        frame._bfeTransitionAudio=channel;channel:SetVolume(1);channel:Play()
    end)
end
local function resetRotation(panel,now)
    panel._bfeRotationClock=0;panel._bfeLoopDegrees=0;panel._bfeRotationTick=now;panel._bfeRotationPaused=false
    panel._bfeTrackedPoint=nil;panel._bfeTrackedAt=nil
    -- Start alternate native-style lateral approaches on each new scan/replay.
    B._entryDirection=-(B._entryDirection or -1)
    panel._bfeEntryDirection=B._entryDirection
end
-- Parallel translation produces visible screen movement; a centered orbit does not.
function B.EntryScreenOffset(age,dir,kind)
    if kind=="weapon" then return 0 end
    local sign=dir or 1
    if age<SCAN_ORBIT_END then return sign*(1-2*ease(age/SCAN_ORBIT_END)) end
    return -sign*(1-ease((age-SCAN_ORBIT_END)/(SWEEP_SETTLE_END-SCAN_ORBIT_END)))
end
function B.EntryOrbitYaw(age,dir,kind)
    local sign=dir or 1
    if kind=="weapon" then
        if age<.45 then return sign*math.rad(35-46*ease(age/.45)) end
        return sign*math.rad(-11*(1-ease((age-.45)/(.96-.45))))
    end
    if age<SCAN_ORBIT_END then return sign*math.rad(19-38*ease(age/SCAN_ORBIT_END)) end
    return -sign*math.rad(19*(1-ease((age-SCAN_ORBIT_END)/(SWEEP_SETTLE_END-SCAN_ORBIT_END))))
end
function B.ReplayModel(panel,now)
    local text=panel._bfeAnnotation
    local frame=_G.NetricsaFrame
    if not B.IsActive() or not panel._bfeHasModel or panel._bfeCollapseStart or not IsValid(panel:GetEntity()) or not IsValid(text) or text:IsVisible() or (IsValid(frame) and frame._bfeClosing) then return false end
    local desc=text._bfeDesc
    if not IsValid(desc) then return false end
    -- Preserve the existing parsed description and its stable line measurements.
    -- Do not call selection, SetText/B.Prose, or save/read status again.
    panel._bfeStart=now;panel._bfeShutter=false;panel._bfePointX=nil;panel._bfePointY=nil;panel._bfeZoom=1
    panel._bfeRotateAt=math.huge;panel.userAngle=nil;panel.isDragging=false;resetRotation(panel,now)
    desc._bfeStart=now;desc._bfeRendered=-1;desc._bfeFull=text._bfeText or desc._bfeFull;desc._bfeLayoutKey=nil
    desc._bfeBody:SetText("");desc._bfeBody:SetAlpha(0)
    local bar=desc._bfeScroll:GetVBar();bar:SetScroll(0);bar:SetAlpha(0)
    text._bfeStart=now;B.SyncAnnotation(text);text:SetVisible(true)
    return true
end
local function turnTime(t)return t<.5 and t*t or t-.25 end
function B.AdvanceRotation(panel,now,paused)
    local last=panel._bfeRotationTick or now
    local dt=math.max(0,now-last)
    local priorPaused=panel._bfeRotationPaused
    panel._bfeRotationTick=now;panel._bfeRotationPaused=paused
    local clock=panel._bfeRotationClock or 0
    -- No frame-rate-dependent increments; a hidden/hung render cannot falsely
    -- finish a revolution. Drag and its settling interval pause the real turn.
    if dt<=0 or dt>1 or paused or priorPaused or panel._bfeCollapseStart then return turnTime(clock)*30 end
    local endRead=(panel._bfeRotateAt or math.huge)+SCAN_RETURN
    local start=rotate:GetBool() and (panel._bfeStart or now) or endRead
    local motion=math.max(0,now-math.max(last,start))
    if motion<=0 then return turnTime(clock)*30 end
    local newClock=clock+motion;panel._bfeRotationClock=newClock
    local afterRead=math.max(0,now-math.max(last,start,endRead))
    if afterRead>0 then
        local from=math.max(clock,newClock-afterRead)
        panel._bfeLoopDegrees=(panel._bfeLoopDegrees or 0)+(turnTime(newClock)-turnTime(from))*30
        if panel._bfeLoopDegrees>=360-1e-6 and B.ReplayModel(panel,now) then return 0 end
    end
    return turnTime(newClock)*30
end
function B.BeginEmpty(panel,class)
    local ent=panel:GetEntity();if IsValid(ent) then ent:Remove()end
    panel:SetEntity(nil);panel._bfeHasModel=false;panel._bfeStart=RealTime();resetRotation(panel,panel._bfeStart)
    B.EntryChanged(panel,(panel._classicKind or "model")..":"..tostring(class))
    panel._bfeCollapseStart=nil;panel._bfePointX=nil;panel._bfePointY=nil;panel._bfeShutter=true
end
function B.PlanetRect(path,material,w,h)
    local aspect=1
    if material.Width and material.Height then aspect=math.max(1,material:Width())/math.max(1,material:Height()) end
    -- PNGs can be padded to power-of-two dimensions by the material loader.
    B._planetAspects=B._planetAspects or {}
    if B._planetAspects[path] then aspect=B._planetAspects[path]
    else
        local f=file.Open("materials/"..path,"rb","GAME")
        if f then
            local head=f:Read(24);f:Close()
            if head and #head==24 and head:sub(13,16)=="IHDR" then
                local function be(i)local a,b,c,d=head:byte(i,i+3);return ((a*256+b)*256+c)*256+d end
                local iw,ih=be(17),be(21);if iw>0 and ih>0 then aspect=iw/ih end
            end
        end
        B._planetAspects[path]=aspect
    end
    local dw=math.min(w,h*aspect);local dh=dw/aspect
    return (w-dw)*.5,(h-dh)*.5,dw,dh
end
-- Use posed geometry, not model-origin assumptions: RF2 Tangier uses
-- tang-bdbn-head, and other imported models have arbitrary source pivots.
local function posedBounds(panel,ent,s,hover)
    if panel._bfeStableAnchor then
        local r=math.sqrt(s.x*s.x+s.y*s.y)*.5
        return Vector(-r,-r,hover),Vector(r,r,hover+s.z)
    end
    local pose=panel._classicPose;local pos=ent:GetPos()
    if pose and pose[1] and pose[2] then
        local a,b=pose[1],pose[2]
        return Vector(a.x+pos.x,a.y+pos.y,a.z+pos.z),Vector(b.x+pos.x,b.y+pos.y,b.z+pos.z)
    end
    return Vector(-s.x*.5,-s.y*.5,hover),Vector(s.x*.5,s.y*.5,hover+s.z)
end
local function scanPoint(panel,ent,s,hover,kind)
    local a,b=posedBounds(panel,ent,s,hover)
    local h=math.max(b.z-a.z,1)
    local fallback=Vector((a.x+b.x)*.5,(a.y+b.y)*.5,a.z+h*(kind=="weapon" and .5 or .78))
    if kind=="weapon" or not ent.LookupBone or not ent.GetBonePosition then return fallback end
    local names={"ValveBiped.Bip01_Head1","Bip01 Head","Head","head","ValveBiped.Bip01_Neck1","Neck","neck"}
    local function point(id)
        if not id or id<0 then return end
        local p=ent:GetBonePosition(id)
        local matrix=ent.GetBoneMatrix and ent:GetBoneMatrix(id)
        if matrix and matrix.GetTranslation then p=matrix:GetTranslation() end
        if not p or p.x~=p.x or p.y~=p.y or p.z~=p.z then return end
        -- Reject stale or misbound matrices outside the actual visible geometry.
        local pad=math.max(h*.08,2)
        if p.x<a.x-pad or p.x>b.x+pad or p.y<a.y-pad or p.y>b.y+pad or p.z<a.z+h*.30 or p.z>b.z+pad then return end
        -- Many native head bones are neck pivots; lift the aim toward the face.
        return Vector(math.Clamp(p.x,a.x,b.x),math.Clamp(p.y,a.y,b.y),math.Clamp(p.z+h*.055,a.z+h*.30,b.z-h*.035))
    end
    for _,name in ipairs(names) do local p=point(ent:LookupBone(name));if p then return p end end
    if ent.GetBoneCount and ent.GetBoneName then
        for i=0,ent:GetBoneCount()-1 do
            local name=(ent:GetBoneName(i) or ""):lower()
            if name:find("head",1,true) and not name:find("end",1,true) then local p=point(i);if p then return p end end
        end
    end
    return fallback
end
-- Ordered anatomical targets. Missing slots consume the next usable bone ID.
local anatomy={
    {"head","skull","neck"},
    {"r_hand","r hand","rhand","hand_r","right_hand","righthand","right hand","right wrist","r_wrist"},
    {"l_hand","l hand","lhand","hand_l","left_hand","lefthand","left hand","left wrist","l_wrist"},
    {"chest","spine","torso"},
    {"pelvis","hip"},
    {"foot","ankle","leg","thigh"}
}
local function bonePoint(panel,ent,id)
    if id==nil or id<0 then return nil end
    local m=ent.GetBoneMatrix and ent:GetBoneMatrix(id)
    local p=m and m.GetTranslation and m:GetTranslation() or ent.GetBonePosition and ent:GetBonePosition(id)
    if not p or p.x~=p.x or p.y~=p.y or p.z~=p.z then return nil end
    local s=panel._classicFitSize
    local a,b=posedBounds(panel,ent,s,panel._classicHover or 0)
    local pad=math.max(3,s.z*.12)
    if p.x<a.x-pad or p.x>b.x+pad or p.y<a.y-pad or p.y>b.y+pad or p.z<a.z-pad or p.z>b.z+pad then return nil end
    return Vector(p.x,p.y,p.z)
end
function B.TourBone(panel,ent,index)
    local ids=panel._bfeTourBones;local used=panel._bfeTourUsed
    local saved=ids[index]
    if saved~=nil then return saved~=false and bonePoint(panel,ent,saved) or nil end
    local count=ent.GetBoneCount and ent:GetBoneCount() or 0
    local wanted=anatomy[index]
    local function pick(id,p)
        ids[index]=id;used[id]=true;return p
    end
    if wanted and ent.GetBoneName then
        for _,name in ipairs(wanted) do
            for i=0,count-1 do
                local n=(ent:GetBoneName(i) or ""):lower()
                if not used[i] and not n:find("end",1,true) and n:find(name,1,true) then
                    local p=bonePoint(panel,ent,i);if p then return pick(i,p) end
                end
            end
        end
    end
    for i=panel._bfeTourFallback or 0,count-1 do
        local p=not used[i] and bonePoint(panel,ent,i)
        if p then panel._bfeTourFallback=i+1;return pick(i,p) end
    end
    -- All valid bones exhausted: use the stable bounds, rather than snapping to origin.
    ids[index]=false;return nil
end
local function trackedPoint(panel,p,now)
    local prior=panel._bfeTrackedPoint
    local dt=math.max(0,now-(panel._bfeTrackedAt or now));panel._bfeTrackedAt=now
    if not prior or dt>1 then panel._bfeTrackedPoint=p;return p end
    local t=1-math.exp(-math.min(dt,.1)*12)
    local q=Vector(prior.x+(p.x-prior.x)*t,prior.y+(p.y-prior.y)*t,prior.z+(p.z-prior.z)*t)
    panel._bfeTrackedPoint=q;return q
end
function B.ProjectPoint(p,cam,look,w,h,tx,ty)
    local fx,fy,fz=look.x-cam.x,look.y-cam.y,look.z-cam.z
    local n=math.sqrt(fx*fx+fy*fy+fz*fz);if n<.0001 then return w*.5,h*.5 end;fx,fy,fz=fx/n,fy/n,fz/n
    local q=math.sqrt(fx*fx+fy*fy);if q<.0001 then return w*.5,h*.5 end;local rx,ry=fy/q,-fx/q
    local ux,uy,uz=ry*fz,-rx*fz,rx*fy-ry*fx
    local x,y,z=p.x-cam.x,p.y-cam.y,p.z-cam.z
    local depth=math.max(.001,x*fx+y*fy+z*fz)
    return math.Clamp(w*.5+(x*rx+y*ry)/depth/tx*w*.5,0,w),math.Clamp(h*.5-(x*ux+y*uy+z*uz)/depth/ty*h*.5,0,h)
end
local function shutter(panel,elapsed,threshold)
    if panel._bfeShutter or elapsed<(threshold or SCAN_SHUTTER) or panel._bfeCollapseStart then return end
    panel._bfeShutter=true
    local frame=_G.NetricsaFrame
    if IsValid(frame) and frame._bfeClosing then return end
    if IsValid(frame) then B.StopTransition(frame) end
    if scanSound:GetBool() and file.Exists("sound/netricsa/bfe/local_scan.wav","GAME") then surface.PlaySound("netricsa/bfe/local_scan.wav") end
end
function B.BeginImage(panel,textPanel)
    if not B.IsActive() then return end
    panel._bfeStart=RealTime();panel._bfeShutter=false;panel._bfeHasImage=false;panel._bfeCollapseStart=nil
    panel._bfePointX=nil;panel._bfePointY=nil;textPanel._bfeImage=panel;panel._bfeImageSelectionPending=true
end
function B.ImageTick(panel)
    if not B.IsActive() or not panel._bfeStart then return end
    if panel._bfeImageSelectionPending then
        panel._bfeImageSelectionPending=nil
        local parent=panel:GetParent()
        if IsValid(parent) then
            local key=parent.CurrentFrac and "faction:"..parent.CurrentFrac or parent.CurrentPlanet and "planet:"..parent.CurrentPlanet
            B.EntryChanged(panel,key)
        end
    end
    shutter(panel,RealTime()-panel._bfeStart,IMAGE_SHUTTER)
end
function B.EntryButtonSounds(btn)
    if not B.IsActive() then AddSounds(btn);return end
    -- Native message-close and scan/shutter replace the generic entry press.
    btn.OnCursorEntered=function()surface.PlaySound("netricsa/button_ssm.wav")end
end
function B.DrawScanImage(panel,path,material,w,h)
    B.ImageTick(panel)
    local age=RealTime()-(panel._bfeStart or RealTime())
    local x,y,dw,dh=B.PlanetRect(path,material,w,h)
    local z=.82+.18*ease(age/.42)
    x=x+dw*(1-z)*.5;y=y+dh*(1-z)*.5;dw=dw*z;dh=dh*z
    local band=math.Clamp(age/.34,0,1);band=ease(band)
    if panel._bfeCollapseStart then band=1-ease((RealTime()-panel._bfeCollapseStart)/.20) end
    panel._bfeHasImage=true;panel._bfePointX=w*.5;panel._bfePointY=h*.5
    if band<=0 then return end
    surface.SetMaterial(material);surface.SetDrawColor(255,255,255,math.floor(255*math.min(1,band*2)))
    surface.DrawTexturedRectUV(x,y+dh*(1-band)*.5,dw,dh*band,0,(1-band)*.5,1,(1+band)*.5)
    if age<.34 then
        surface.SetDrawColor(100,116,150,math.floor(110*(1-age/.34)))
        surface.DrawLine(x,y+dh*.5,x+dw,y+dh*.5)
    end
end
-- BFE has no ground plane; do not re-center the entire character on each pose.
function B.PlaceStable(panel,ent)
    local s=panel._classicFitSize
    if not s then return end
    if not panel._bfeStableAnchor then
        local b=panel._classicBounds
        local a,z=b and b[1],b and b[2]
        local body=panel._classicBodyFallback
        local bottom=a and a.z or 0
        if panel._classicKind=="npc" and body and panel._classicScale then bottom=body[1].z*panel._classicScale end
        panel._bfeStableAnchor=Vector(a and (a.x+z.x)*.5 or 0,a and (a.y+z.y)*.5 or 0,bottom+s.z*.5)
    end
    local anchor=panel._bfeStableAnchor
    local q=Vector(anchor.x,anchor.y,anchor.z)
    q:Rotate(ent:GetAngles())
    local target=Vector(-q.x,-q.y,(panel._classicHover or 0)+s.z*.5-q.z)
    if (ent:GetPos()-target):Length()>.00001 then ent:SetPos(target) end
end
function B.InstallModel(panel,kind)
    if not B.IsActive() then return NetricsaClassic.InstallModel(panel,kind)end
    panel._classicKind=kind;panel._bfeModel=true
    if panel.GetParent then
        local visual=panel:GetParent()
        if IsValid(visual) then
            visual._bfeModelRef=panel
            local bottom=visual:GetParent()
            if IsValid(bottom) then bottom._bfeVisualRef=visual end
        end
    end
    -- BFE reference: one fixed upper-side key rather than flat frontal illumination.
    -- Source computes the shading from model normals; it remains fixed as the model turns.
    panel:SetAmbientLight(Color(16,16,15))
    panel:SetDirectionalLight(BOX_TOP,Color(184,181,173))
    panel:SetDirectionalLight(BOX_RIGHT,Color(218,215,203))
    panel:SetDirectionalLight(BOX_FRONT,Color(91,88,81))
    panel:SetDirectionalLight(BOX_LEFT,Color(20,21,24))
    panel:SetDirectionalLight(BOX_BACK,Color(12,13,14))
    panel:SetDirectionalLight(BOX_BOTTOM,Color(8,8,9))
    panel.RunAnimation=function(self,now)
        local frame=FrameNumber and FrameNumber()
        if frame and self._bfeAnimFrame==frame then return end
        self._bfeAnimFrame=frame
        NetricsaClassic.AdvancePreview(self,self:GetEntity(),now)
    end
    panel.OnMouseWheeled=function(self,delta)
        self._bfeZoom=math.Clamp((self._bfeZoom or 1)-delta*.08,.55,2.1);return true
    end
    panel.LayoutEntity=function(self,ent)
        local now=RealTime()
        local baseYaw=kind=="weapon" and 90 or 0
        local turn=B.AdvanceRotation(self,now,self.isDragging or self.userAngle~=nil)
        local target=(baseYaw+turn)%360
        if self.isDragging then
            self.userAngle=ent:GetAngles();self._bfeDragAt=now
        elseif self.userAngle then
            local a=self.userAngle
            local t=math.Clamp((now-(self._bfeDragAt or now)-1)*2,0,1)
            local ease=t*t*(3-2*t)
            local diff=(target-a.y+540)%360-180
            ent:SetAngles(Angle(a.p*(1-ease),a.y+diff*ease,0))
            if t>=1 then self.userAngle=nil end
        else
            ent:SetAngles(Angle(0,target,0))
        end
        self:RunAnimation(now)
        if not self._classicFitSize then return end
        B.PlaceStable(self,ent)
        local s=self._classicFitSize;local hover=self._classicHover or 0
        local focus=hover+s.z*.5
        local rx=math.sqrt(s.x*s.x+s.y*s.y)*.5
        local aspect=self:GetWide()/math.max(self:GetTall(),1)
        local fov=40;local tx=math.tan(math.rad(fov)*.5);local ty=tx/aspect
        local d=math.max(rx*math.sqrt(1+1/(tx*.73)^2),rx+s.z*.5/(ty*.90),22)
        local age=math.max(0,now-(self._bfeStart or now))
        local tour=self._bfeTour
        local returnPhase=1-ease((now-(self._bfeRotateAt or math.huge))/SCAN_RETURN)
        local zoom=ease((age-SCAN_DOLLY_START)/(SCAN_DOLLY_END-SCAN_DOLLY_START))*returnPhase
        local pan=ease((age-SCAN_PAN_START)/(SCAN_SHUTTER-SCAN_PAN_START))*returnPhase
        local entry=1-ease(age/.36)
        -- Weapon cards keep the whole weapon at its measured frame, without an automatic dolly.
        -- The lateral orbit, scan marker, text timings and manual wheel zoom remain.
        if kind=="weapon" then zoom=0;pan=0;entry=0 end
        if ent.SetupBones then ent:SetupBones() end
        local point=scanPoint(self,ent,s,hover,kind)
        if tour then
            local e,i=B.TourEntry(tour,now)
            if i==1 then
                zoom=0;pan=0;point=Vector(0,0,focus)
            elseif e then
                local t=ease((now-e.moveAt)/TOUR_MOVE)
                local target=B.TourBone(self,ent,i-1) or Vector(0,0,hover+s.z*.62)
                if i==2 then
                    zoom=t;pan=t;point=target
                else
                    local prior=B.TourBone(self,ent,i-2) or Vector(0,0,hover+s.z*.62)
                    zoom=1;pan=1;point=prior+(target-prior)*t
                end
            else
                if #tour.entries>1 then
                    point=B.TourBone(self,ent,#tour.entries-1) or Vector(0,0,hover+s.z*.62)
                    zoom=returnPhase;pan=returnPhase
                else zoom=0;pan=0;point=Vector(0,0,focus) end
            end
            -- One scan cue per settled stage; no cue while moving between targets.
            if e and now>=e.reveal and not self._bfeTourShutters[i] then
                self._bfeTourShutters[i]=true;self._bfeShutter=false
                shutter(self,age,0)
            end
        end
        local p=trackedPoint(self,point,now)
        -- The source first approaches the torso and only afterwards tilts up.
        -- Keep the camera safely outside the active model bounds. A narrower FOV
        -- supplies the last part of the 5x closeup without entering the mesh.
        local overall=d*(self._bfeZoom or 1)
        local closeD=math.max(overall*.20,rx+math.sqrt(p.x*p.x+p.y*p.y)+s.z*.075,12)
        d=overall*(1+.28*entry)+(closeD-overall)*zoom
        fov=40-18*zoom;tx=math.tan(math.rad(fov)*.5);ty=tx/aspect
        local look=Vector(p.x*pan,p.y*pan,focus+(p.z-focus)*pan)
        local arc=B.EntryOrbitYaw(age,self._bfeEntryDirection,kind)
        local cam=Vector(look.x+d*math.cos(arc),look.y+d*(math.sin(arc)-.055*zoom),look.z+d*.045*pan)
        local shift=B.EntryScreenOffset(age,self._bfeEntryDirection,kind)
        local horizontal=2*rx/math.max(.001,d*tx)
        local margin=math.Clamp((2-horizontal)*.34,.08,.28)
        local side=shift*d*tx*margin
        local dx,dy=-math.sin(arc)*side,math.cos(arc)*side
        cam=cam+Vector(dx,dy,0);look=look+Vector(dx,dy,0)
        if self.SetLookAng then self:SetLookAng(nil) end
        self:SetFOV(fov);self:SetCamPos(cam);self:SetLookAt(look)
        self._bfePointX,self._bfePointY=B.ProjectPoint(point,cam,look,self:GetWide(),self:GetTall(),tx,ty)
        if not tour then shutter(self,age,kind=="weapon" and WEAPON_SHUTTER or SCAN_SHUTTER) end
    end
    panel.PreDrawModel=function(self)
        local t=math.Clamp((RealTime()-(self._bfeStart or 0))/.38,0,1)
        local x,y=self:LocalToScreen(0,0);local w,h=self:GetWide(),self:GetTall()
        local reveal=1-(1-t)^2
        if self._bfeCollapseStart then
            local close=math.Clamp((RealTime()-self._bfeCollapseStart)/.20,0,1)
            reveal=(1-close)^2;t=1-close
        end
        local band=math.max(2,h*reveal)
        render.SetScissorRect(x,y+(h-band)/2,x+w,y+(h+band)/2,true)
        render.SetBlend(math.Clamp(t*2,0,1))
        return true
    end
    panel.PostDrawModel=function()render.SetBlend(1)end
    panel.PaintOver=function(self,w,h)
        -- Fine projected scan lines and a very light native honeycomb overlay.
        surface.SetDrawColor(0,0,0,26);local gap=math.max(2,px(3))
        for y=0,h,gap do surface.DrawRect(0,y,w,1)end
        grid(w,h,23)
        local t=RealTime()-(self._bfeStart or 0)
        if t<.38 then
            surface.SetDrawColor(100,116,150,math.floor(120*(1-t/.38)))
            surface.DrawLine(w*.25,h*.5,w*.75,h*.5)
        end
    end
end
function B.BeginModel(panel,ent,class)
    if not B.IsActive() then return NetricsaClassic.BeginModel(panel,ent,class) end
    NetricsaClassic.BeginModel(panel,ent,class,true)
    panel._bfeStableAnchor=nil;panel._bfeAnimFrame=nil;panel._bfeTour=nil
    B.EntryChanged(panel,(panel._classicKind or "model")..":"..tostring(class))
    panel._bfeHasModel=true;panel._bfeShutter=false;panel._bfePointX=nil;panel._bfePointY=nil;panel._bfeStart=RealTime();panel._bfeCollapseStart=nil;panel._bfeRotateAt=math.huge;panel._bfeZoom=1;panel.userAngle=nil;panel.isDragging=false;resetRotation(panel,panel._bfeStart)
end
function B.UseMeasuredModel()return B.IsActive() or NetricsaClassic.IsActive()end
local function wrapEntryButtons(scr,preview,text,modelTab)
    if not IsValid(scr) or not scr.GetCanvas then return end
    local canvas=scr:GetCanvas()
    for _,btn in ipairs(IsValid(canvas) and canvas:GetChildren() or {})do
        if btn.DoClick and not btn._bfeClickWrapped then
            btn._bfeClickWrapped=true
            local action=btn.DoClick
            btn.DoClick=function(self,...)
                if not B.IsActive() then return action(self,...) end
                local frame=_G.NetricsaFrame
                if IsValid(frame) and frame._bfeClosing then return end
                local key=self._bfeEntryKey
                if key and IsValid(frame) and frame._bfeLastEntryKey==key then return end
                -- The short original message-close sound starts exactly as the
                -- presentation squeezes into a horizontal band, not on scan-in.
                B.EntryChanged(preview,key,true)
                preview._bfeClickToken=(preview._bfeClickToken or 0)+1
                if modelTab and not IsValid(preview:GetEntity()) then return action(self,...) end
                local args={...};local token=preview._bfeClickToken
                preview._bfeCollapseStart=RealTime();text:SetVisible(false)
                timer.Simple(.20,function()
                    if not IsValid(self) or not IsValid(preview) or preview._bfeClickToken~=token or not B.IsActive() then return end
                    if IsValid(frame) and frame._bfeClosing then return end
                    action(self,unpack(args))
                end)
            end
        end
    end
end
local function fixedRect(panel,x,y,w,h)
    if not IsValid(panel) then return end
    x,y,w,h=math.floor(x+.5),math.floor(y+.5),math.max(1,math.floor(w+.5)),math.max(1,math.floor(h+.5))
    if not panel._bfeFixed or (panel.GetDock and panel:GetDock()~=NODOCK) then
        panel:Dock(NODOCK);panel:DockMargin(0,0,0,0);panel._bfeFixed=true
    end
    local px0,py0=panel:GetPos()
    if px0~=x or py0~=y then panel:SetPos(x,y) end
    if panel:GetWide()~=w or panel:GetTall()~=h then panel:SetSize(w,h) end
end
function B.LayoutTab(content,tabName)
    if NetricsaHD and NetricsaHD.IsActive() then return NetricsaHD.LayoutTab(content,tabName) end
    if not B.IsActive() or not IsValid(content) or content._bfeLayingOut then return end
    local list,bottom=content._bfeListRef,content._bfeBottomRef
    if not IsValid(list) or not IsValid(bottom) then
        for _,p in ipairs(content:GetChildren()) do if p._bfeList then list=p else bottom=p end end
    end
    if not IsValid(list) or not IsValid(bottom) then return end
    local w,h=content:GetWide(),content:GetTall();if w<32 or h<32 then return end
    local first=content._bfeLayoutBottom~=bottom or content._bfeLayoutTabName~=tabName
    content._bfeLayingOut=true
    content._bfeLayoutBottom=bottom;content._bfeLayoutTabName=tabName;content._bfeListRef=list;content._bfeBottomRef=bottom
    local modelTab=tabName==L("tabs","enemies") or tabName==L("tabs","weapons")
    local imageTab=tabName==L("tabs","fractions") or tabName==L("tabs","planets")
    local text,visual=bottom._bfeTextRef,bottom._bfeVisualRef
    if not IsValid(text) or not IsValid(visual) then
        local parts=bottom:GetChildren()
        for _,p in ipairs(parts) do if p._bfeTextPanel then text=p else visual=p end end
        if not IsValid(text) and #parts==2 then text=parts[2];visual=parts[1] end
    end
    local lw,lh=math.min(px(440),w*.28),px(154)
    fixedRect(list,px(21),px(15),lw,lh)
    local scr=list:GetChildren()[1]
    if IsValid(scr) then fixedRect(scr,px(5),px(3),lw-px(10),lh-px(6)) end
    fixedRect(bottom,0,0,w,h)
    if first then list:SetZPos(20);bottom:SetZPos(1);bottom.Paint=noop end
    local model
    if IsValid(visual) then
        if modelTab then
            fixedRect(visual,0,0,w,h)
            model=visual._bfeModelRef
            if not IsValid(model) then
                for _,p in ipairs(visual:GetChildren()) do if p._bfeModel then model=p;break end end
                if not IsValid(model) then model=visual:GetChildren()[1] end
            end
            if IsValid(model) then fixedRect(model,0,0,w,h) end
            if first then visual.Paint=noop;visual:SetZPos(1) end
        else
            fixedRect(visual,math.floor(w*.16),math.floor(h*.20),math.floor(w*.58),math.floor(h*.60))
            if first then visual:SetZPos(1) end
        end
    end
    if IsValid(text) then
        local tw=modelTab and math.min(px(326),w*.24) or math.floor(w*.26)
        text._bfeMaxH=math.max(px(120),h-px(275))
        local th=math.min(text._bfeMaxH,text._bfeWantedH or px(160))
        fixedRect(text,w-tw-px(21),px(186),tw,th)
        local desc=text._bfeDesc
        if IsValid(desc) then
            fixedRect(desc,0,0,tw,th)
            if IsValid(desc._bfeScroll) then fixedRect(desc._bfeScroll,px(18),px(10),tw-px(30),th-px(20)) end
        end
        if first then
            text:SetZPos(10)
            if modelTab and IsValid(model) then
                text._bfeModel=model;model._bfeAnnotation=text;B.SyncAnnotation(text)
                wrapEntryButtons(scr,model,text,true)
            end
            if imageTab and IsValid(visual) then wrapEntryButtons(scr,visual,text,false) end
            if tabName~=L("tabs","statistics") then
                text.Paint=function(self,w2,h2)
                    if RealTime()>=(self._bfeBoxAt or math.huge) then B.Box(w2,h2,true)end
                end
            end
        end
    end
    content._bfeLayingOut=false
    if not first then return end
    bottom.PaintOver=function(self,w2,h2)
        if not (modelTab or imageTab) or not IsValid(text) or not text:IsVisible() or RealTime()<(text._bfeBoxAt or math.huge) or not IsValid(visual) then return end
        local model=imageTab and visual or visual:GetChildren()[1];if not IsValid(model) or not (model._bfeHasModel or model._bfeHasImage) or not model._bfePointX then return end
        local t=RealTime()-(text._bfeBoxAt or 0);if t<0 then return end
        local x,y=model._bfePointX,model._bfePointY
        if imageTab then local vx,vy=visual:GetPos();x=x+vx;y=y+vy end
        local tx,ty=text:GetPos();ty=ty+px(20)
        local f=math.Clamp(t/.26,0,1)
        surface.SetDrawColor(173,171,142,math.floor(88*f))
        local mx=tx-px(42);local ex=x+(mx-x)*f;local ey=y+(ty-y)*f
        surface.DrawLine(x,y,ex,ey)
        if f==1 then surface.DrawLine(mx,ty,tx,ty)end
        surface.SetDrawColor(229,225,199,230);surface.DrawRect(x-2,y-2,4,4)
    end
end
function B.DismissMenu(frame)
    if not IsValid(frame) then return end
    frame._bfeMenuKind=nil
    NetricsaClassic.CloseOwnedMenu(frame)
end
function B.PrepareMenu(frame,kind)
    if not B.IsActive() then return true end
    if not IsValid(frame) or frame._bfeClosing then return false end
    local old=frame._classicMenu
    local same=IsValid(old) and old:IsVisible() and frame._bfeMenuKind==kind
    B.DismissMenu(frame)
    if same then return false end
    frame._bfeMenuKind=kind
    return true
end
function B.OpenMenu(menu,button)
    if not B.IsActive() then menu:Open();return end
    if not IsValid(menu) or not IsValid(button) then return end
    menu:InvalidateLayout(true)
    local x,y=button:LocalToScreen(0,0)
    x=math.Clamp(x,1,math.max(1,ScrW()-menu:GetWide()-px(4)))
    y=math.max(1,y-menu:GetTall()-px(6))
    menu:Open(x,y,true)
end
function B.StopAudio(frame)
    local channel=frame._bfeAudio; frame._bfeAudio=nil
    if IsValid(channel) then channel:Stop()end
end
function B.StartAudio(frame)
    -- Separate local-only asset from the user's own Fusion installation.
    -- No download, no embedded music in the distributable UI.
    local path="sound/netricsa/bfe/local_ambient.ogg"
    if not ambient:GetBool() or not sound or not sound.PlayFile or not file.Exists(path,"GAME") then return end
    sound.PlayFile(path,"noplay",function(channel)
        if not IsValid(channel) then return end
        if not IsValid(frame) or frame._bfeClosing or not B.IsActive() or not ambient:GetBool() then channel:Stop();return end
        B.StopAudio(frame);frame._bfeAudio=channel;frame._bfeAudioStart=RealTime()
        channel:EnableLooping(true);channel:SetVolume(0);channel:Play()
    end)
end
function B.SetupFrame(frame,nav,content,exit)
    if not B.IsActive() then return NetricsaClassic.StartFrame(frame,nav,content,exit)end
    local w,h=ScrW(),ScrH()
    content:SetPos(0,0);content:SetSize(w,h);content:SetZPos(1)
    nav:Dock(NODOCK);nav:SetPos(px(270),h-px(106));nav:SetSize(w-px(290),px(76));nav:SetZPos(25);nav.Paint=noop
    local children=nav:GetChildren()
    -- Language was previously BOTTOM-docked and can be returned earlier by ZPos.
    -- The explicit registration index keeps all nine buttons in their own cells.
    table.sort(children,function(a,b)return (a._bfeNavIndex or 0)<(b._bfeNavIndex or 0)end)
    local bw=math.floor(nav:GetWide()/math.max(#children,1))
    for i,p in ipairs(children)do
        p:Dock(NODOCK);p:DockMargin(0,0,0,0);p:SetPos((i-1)*bw,px(24));p:SetSize(bw-px(4),px(38));p:SetFont(B.Font("text"))
        local old=p.Paint
        p.Paint=function(self,w2,h2)
            if old then old(self,w2,h2)end
            self:SetTextColor(self:IsHovered() and colorFocus or colorBody)
        end
    end
    exit:SetPos(px(125),h-px(106));exit:SetSize(px(150),px(50));exit:SetZPos(25)
    exit.Paint=function(self,w2,h2)
        local l={ru="НАЗАД",en="BACK",fr="RETOUR",de="ZURÜCK"}
        local c=self:IsHovered() and colorFocus or Color(171,170,101)
        draw.SimpleText(l[CurrentLang] or "BACK",B.Font("title"),w2/2,h2/2,c,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
    end
    B.LayoutTab(content,_G.NetricsaCurrentTab)
    local priorContentThink=content.Think
    content.Think=function(self)
        if priorContentThink then priorContentThink(self) end
        if IsValid(frame) and not frame._bfeClosing and B.IsActive() then B.LayoutTab(self,_G.NetricsaCurrentTab) end
    end
    frame._bfeNativeClose=frame.Close
    local oldThink=frame.Think
    local oldRemove=frame.OnRemove
    frame.OnRemove=function(self)
        B.DismissMenu(self);B.StopTransition(self);B.StopAudio(self)
        if oldRemove then oldRemove(self)end
    end
    frame.Think=function(self)
        if oldThink then oldThink(self)end
        local c=self._bfeAudio
        if IsValid(c) then
            if not ambient:GetBool() or not B.IsActive() then B.StopAudio(self)
            else c:SetVolume(.65*math.Clamp((RealTime()-(self._bfeAudioStart or 0))/.4,0,1))end
        end
    end
    B.StartAudio(frame)
    frame.Close=function(self)
        if self._bfeClosing then return end
        self._bfeClosing=true;self._bfeCloseStart=RealTime()
        B.DismissMenu(self);B.StopTransition(self)
        self:SetMouseInputEnabled(false);self:SetKeyboardInputEnabled(false)
        self.Think=function(f)
            if oldThink then oldThink(f)end
            local t=math.Clamp((RealTime()-f._bfeCloseStart)/.20,0,1)
            content:SetAlpha(math.floor((1-t)*255));nav:SetAlpha(math.floor((1-t)*255));exit:SetAlpha(math.floor((1-t)*255))
            if IsValid(f._bfeAudio) then f._bfeAudio:SetVolume(.65*(1-t))end
            if t>=1 and not f._bfeCloseFinished then f._bfeCloseFinished=true;B.StopAudio(f);hook.Run("OnNetricsaClosed");f:_bfeNativeClose()end
        end
    end
end
