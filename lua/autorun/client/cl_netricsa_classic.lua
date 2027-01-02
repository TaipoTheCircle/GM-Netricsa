if not CLIENT then return end
NetricsaClassic = NetricsaClassic or {}
local C = NetricsaClassic
local ids = {Revolution=true,TFE=true,TSE=true,Red=true,Orange=true,Yellow=true,WX2=true}
local enabled = CreateClientConVar("netricsa_classic_native", "1", true, false, "Use original interfaces where available")
function NetricsaOriginalInterfaceEnabled() return enabled:GetBool() end
local animated = CreateClientConVar("netricsa_classic_animations", "1", true, false, "Animate Classic NETRICSA")
local shadows = CreateClientConVar("netricsa_classic_shadows", "1", true, false, "Render Classic model shadows")
local cache = {}
local function mat(path)
    if not cache[path] then cache[path] = Material(path, "noclamp smooth") end
    return cache[path]
end
local lastStyle,lastID
function C.StyleID()
    if not STYLES then return nil end
    if lastStyle==NetricsaStyle then return lastID end
    lastStyle,lastID=NetricsaStyle,nil
    for id, style in pairs(STYLES) do if style == NetricsaStyle then lastID=id; break end end
    return lastID
end
function C.IsActive() return enabled:GetBool() and ids[C.StyleID()] == true end
function C.On() return C.IsActive() end
local tabs = {"tactical","strategic","weapons","enemies","fractions","planets","statistics"}
function C.Record(kind,card) C.lastKind=kind; C.lastCard=card end
function C.Remember(label)
    C.pendingTab=nil; C.pendingCard=nil
    for _,key in ipairs(tabs) do
        if label==L("tabs",key) then C.pendingTab=key; break end
    end
    if C.pendingTab==C.lastKind then C.pendingCard=C.lastCard end
    C.pendingKind=C.pendingTab
end
function C.TakeTab() local k=C.pendingTab; C.pendingTab=nil; return k end
function C.Take(kind)
    if C.pendingKind~=kind then return end
    local v=C.pendingCard; C.pendingCard=nil; C.pendingKind=nil; return v
end
function C.Scale() return math.Clamp(ScrH()/1080, 0.72, 1.65) end
function C.Font(kind)
    if not C.IsActive() then return kind == "title" and "NetricsaTitle" or "NetricsaText" end
    local rev = C.StyleID() == "Revolution"
    return (rev and "NetricsaRev" or "NetricsaClassic") .. (kind == "title" and "Title" or "Text")
end
local function fonts()
    local s = C.Scale()
    for _, v in ipairs({{"NetricsaRevText","Netricsa Revolution Console",14},{"NetricsaRevTitle","Netricsa Revolution Display",22},{"NetricsaClassicText","Netricsa Classic Console",11},{"NetricsaClassicTitle","Netricsa Classic Display",18}}) do
        surface.CreateFont(v[1], {font=v[2],size=math.max(10,math.floor(v[3]*s+.5)),weight=400,extended=true,antialias=string.find(v[1],"Title",1,true)~=nil})
    end
end
fonts()
hook.Add("OnScreenSizeChanged","NetricsaClassicFonts",fonts)
function C.NavWidth() return math.floor(218*C.Scale()) end
function C.NavRow() return math.floor(26*C.Scale()) end
function C.TopHeight() return 9*C.NavRow()+12 end
function C.PanelWidth(p) return C.IsActive() and math.floor((p:GetWide()-10)/2) or math.floor(p:GetWide()*0.4) end
function C.TopPanel(p)
    if not C.IsActive() then return end
    p:DockMargin(C.NavWidth()+10,0,0,0)
    p:SetTall(C.TopHeight())
end
function C.ListRow() return C.IsActive() and math.max(16, math.floor(17*C.Scale())) or 30 end

local function color()
    return NetricsaStyle and NetricsaStyle.color or Color(209,171,88)
end
local function mixColor(a,b,t)
    t=math.Clamp(t,0,1)
    return Color(a.r+(b.r-a.r)*t,a.g+(b.g-a.g)*t,a.b+(b.b-a.b)*t,a.a or 255)
end
-- Original LCD hover cadence: sin(time*10), 1.59 Hz. User-selected rows stay
-- steadily white, never blink; unread counters are rendered separately.
function C.NavColor(selected,hover)
    if selected then return color_white end
    local c=color()
    local frame=_G.NetricsaFrame
    if not hover or (IsValid(frame) and (frame._classicOpening or frame._classicClosing)) then return c end
    local dark=Color(c.r*.45,c.g*.45,c.b*.45)
    return mixColor(dark,color_white,math.sin(RealTime()*10)*.5+.5)
end
-- The Classic PC reveal uses the same discrete 50ms clock for title characters
-- and WHOLE body lines, in parallel. The half-second model motion is separate.
function C.RevealStep(start,enabled,now)
    if not enabled then return math.huge end
    local e=now-start
    if e<0 then return -1 end
    return math.floor(e*20+1e-7)
end
function C.TitleReveal(n,step)
    if step<0 then return 0,0,0 end
    if step==math.huge then return n,n,0 end
    local lead=step+1
    local visible=math.min(n,lead)
    return visible,math.min(visible,math.max(0,lead-2)),lead
end
function C.BodyReveal(relativeLine,step)
    if step<relativeLine then return nil end
    return math.Clamp((step-relativeLine)/3,0,1)
end
local function tiled(material,w,h,r,g,b,a,scale,dx,dy)
    if not material or material:IsError() or w<=0 or h<=0 then return end
    surface.SetMaterial(material)
    surface.SetDrawColor(r,g,b,a)
    local tw,th = material:Width()*scale,material:Height()*scale
    if tw<=0 or th<=0 then return end
    -- Draw repeating UVs (no clamp); textures are cached.
    surface.DrawTexturedRectUV(0,0,w,h,dx/tw,dy/th,(dx+w)/tw,(dy+h)/th)
end
function C.Clouds(w,h,frame)
    local col = color()
    local rev=C.StyleID()=="Revolution"
    if rev then surface.SetDrawColor(5,5,5,255)else surface.SetDrawColor(5,6,8,255)end
    surface.DrawRect(0,0,w,h)
    local t = RealTime()
    local sc = math.max(.4,ScrW()/640)
    local tex = mat("netricsa/classic/clouds")
    local tint = frame and .26 or .19
    -- Revolution reference: dark neutral haze (sampled median 6,7,7), not amber.
    local rr,gg,bb=col.r*tint,col.g*tint,col.b*tint
    if rev then rr,gg,bb=12,12,14 end
    tiled(tex,w,h,rr,gg,bb,128,1.3*sc,math.sin(t*.75)*50,math.sin(t*.9)*40)
    tiled(tex,w,h,rr,gg,bb,105,.8*sc,math.sin(t*.95)*50,math.sin(t*.8)*40)
end
function C.DrawBoxBorder(w,h)
    local c = color()
    surface.SetDrawColor(c.r*.65,c.g*.65,c.b*.65,150)
    surface.DrawOutlinedRect(0,0,w,h,1)
end
function C.Box(w,h,isModel,skipBorder)
    C.Clouds(w,h,false)
    local c = color()
    if not isModel then
        tiled(mat("netricsa/classic/grid"),w,h,c.r*.35,c.g*.35,c.b*.35,100,math.max(1,C.Scale()*2),0,0)
    end
    if not skipBorder then C.DrawBoxBorder(w,h) end
end
function C.Panel(p,w,h,isModel)
    if not C.IsActive() then return false end
    -- A DModelPanel fills its background and renders 3D floor/model afterward.
    -- Its parent paints the exact same frame only after every child has drawn.
    C.Box(w,h,isModel,isModel and p._classicViewportBorder==true)
    return true
end
local function installViewportBorder(panel)
    local background=panel.GetParent and panel:GetParent()
    if not IsValid(background) or background._classicViewportBorder then return end
    background._classicViewportBorder=true
    local oldPaintOver=background.PaintOver
    background.PaintOver=function(self,w,h)
        if oldPaintOver then oldPaintOver(self,w,h) end
        -- Parent PaintOver follows DModelPanel.Paint and PaintOver, including
        -- HD fog, and runs in ordinary 2D VGUI coordinates after the 3D clip.
        if C.IsActive() then C.DrawBoxBorder(w,h) end
    end
end
function C.Cursor()
    return C.StyleID()=="Revolution" and "netricsa/classic/pointer_revolution" or "netricsa/classic/pointer_tse"
end

-- Cache original panel positions; animate blank shell rectangles instead of
-- rebuilding or moving live docked controls. One real tab continues to exist.
local function setPosition(p,x,y)
    if IsValid(p) then p:SetPos(math.floor(x+.5),math.floor(y+.5)) end
end
-- Derma menus are popup siblings, not child panels; track only menus opened
-- by this Classic frame so closing cannot remove unrelated addon menus.
function C.OwnMenu(menu)
    local frame=_G.NetricsaFrame
    if not IsValid(frame) or (not frame._classicNativeClose and not frame._bfeNativeClose) or not IsValid(menu) then return end
    if frame._classicOpening or frame._classicClosing then menu:Remove(); return end
    if IsValid(frame._classicMenu) and frame._classicMenu~=menu then frame._classicMenu:Remove() end
    frame._classicMenu=menu
end
function C.CloseOwnedMenu(frame)
    if not IsValid(frame) then return end
    local menu=frame._classicMenu
    frame._classicMenu=nil
    if IsValid(menu) then menu:Remove() end
end
-- Shared title strip geometry for the finished frame and its empty shells.
function C.HeaderRects(w)
    return 10,4,math.max(1,w-130),30, w-110,4,100,30
end
function C.HeaderBox(x,y,w,h)
    local c=color()
    surface.SetDrawColor(5,6,8,255)
    surface.DrawRect(x,y,w,h)
    local tex=mat("netricsa/classic/grid")
    if tex and not tex:IsError() then
        local scale=math.max(1,C.Scale()*2)
        surface.SetMaterial(tex)
        surface.SetDrawColor(c.r*.35,c.g*.35,c.b*.35,100)
        surface.DrawTexturedRectUV(x,y,w,h,0,0,w/(tex:Width()*scale),h/(tex:Height()*scale))
    end
    surface.SetDrawColor(c.r*.65,c.g*.65,c.b*.65,150)
    surface.DrawOutlinedRect(x,y,w,h,1)
end

-- The Classic content has one explicit layout, independent of the current
-- tab. Derma Dock is deferred on a newly built tree: LocalToScreen/GetPos
-- on those nested panels were still (0,0) in the live test, even after
-- InvalidateLayout(true). Use the same dimensions as TopPanel/PanelWidth
-- and the root's explicit position, not transient child layout state.
function C.ShellRects(frame,nav,content)
    local entries={}
    local function add(kind,x,y,w,h,delay,isModel)
        if w<=0 or h<=0 then return end
        entries[#entries+1]={kind=kind,x=x,y=y,w=w,h=h,delay=delay or 0,model=isModel==true}
    end
    local nx,ny=nav:GetPos()
    local nw,row=C.NavWidth(),C.NavRow()
    local n=#nav:GetChildren()
    for i=1,n do
        add("nav",nx,ny+(i-1)*row,nw,row-2,(n-i)*25*C.Scale())
    end
    local cx,cy=content:GetPos()
    local cw,ch=content:GetWide(),content:GetTall()
    local top=C.TopHeight()
    local lowerY=cy+top+10
    local lowerH=ch-top-10
    local leftW=C.PanelWidth(content)
    add("list",cx+nw+10,cy,cw-nw-10,top)
    add("image",cx,lowerY,leftW,lowerH,0,true)
    add("text",cx+leftW+10,lowerY,cw-leftW-10,lowerH)
    local hx,hy,hw,hh,ex,ey,ew,eh=C.HeaderRects(frame:GetWide())
    add("header",hx,hy,hw,hh)
    add("exit",ex,ey,ew,eh)
    return entries
end

-- Empty shell rectangles live directly on the frame. Their targets are
-- the final layout even if the nested real tree has not had a Dock pass.
local function makeShells(frame,nav,content,exit)
    local entries=C.ShellRects(frame,nav,content)
    for i,e in ipairs(entries) do
        local shell=vgui.Create("DPanel",frame)
        e.p=shell
        shell:SetPos(e.x,e.y)
        shell:SetSize(e.w,e.h)
        shell:SetZPos(100+i)
        shell:SetMouseInputEnabled(false)
        shell:SetKeyboardInputEnabled(false)
        local isModel,kind=e.model,e.kind
        shell.Paint=function(_,pw,ph)
            if kind=="header" then C.HeaderBox(0,0,pw,ph) else C.Box(pw,ph,isModel) end
        end
    end
    nav:SetVisible(false)
    content:SetVisible(false)
    exit:SetVisible(false)
    return entries
end
-- Visual clocks only. If a data update replaced hidden controls during opening,
-- reset only the reveal time for the current widgets, never card content, spawn
-- or selection state. This also handles a slow initial layout or a missed frame.
local function armRevealTree(p,when)
    if not IsValid(p) then return end
    if p._classicDescription then
        p._start=when
        if not animated:GetBool() then p._revealEnabled=false end
    end
    if p._classicKind and p._classicBounds then p._classicModelStart=when end
    for _,q in ipairs(p:GetChildren()) do armRevealTree(q,when) end
end
function C.StartFrame(frame,nav,content,exit)
    if not C.IsActive() then return end
    local oldThink=frame.Think
    local function apply(self,t,rects)
        local slide=(1-t)*math.max(ScrW(),ScrH()*2)
        local group=math.max(0,slide-ScrH())
        self._classicAnimProgress=t
        for _,e in ipairs(rects) do
            local x,y=e.x,e.y
            if e.kind=="nav" then x=x-math.max(0,slide-e.delay)
            elseif e.kind=="header" then x=x-slide
            elseif e.kind=="exit" then x=x+slide
            elseif e.kind=="list" then y=y-group
            elseif e.kind=="image" then y=y+group
            elseif e.kind=="text" then x=x+group end
            setPosition(e.p,x,y)
        end
    end
    frame._classicOpening=false
    frame._classicClosing=false
    -- Always wrap the native Close in Classic, even with animations disabled.
    if not frame._classicNativeClose then
        frame._classicNativeClose=frame.Close
        local finished=false
        local function finish(self)
            if finished or not IsValid(self) then return end
            finished=true
            self._classicClosing=true -- block reentry from the close event
            self.Think=oldThink
            hook.Run("OnNetricsaClosed") -- exactly once, alongside native teardown / cursor restore
            self._classicNativeClose(self)
        end
        frame.Close=function(self)
            if self._classicClosing or finished then return end
            C.CloseOwnedMenu(self)
            if not C.IsActive() or not animated:GetBool() then return finish(self) end
            self._classicClosing=true
            self._classicCloseStart=RealTime()
            local shells=self._classicOpening and self._classicOpenShells
            -- Reverse the same trajectory, starting at its actual visible progress;
            -- do not redefine target positions from a partially travelled shell.
            local from=shells and (self._classicAnimProgress or 0) or 1
            self._classicOpening=false
            self._classicOpenShells=nil
            if not shells then
                shells=makeShells(self,nav,content,exit)
            end
            self._classicCloseShells=shells
            apply(self,from,shells)
            self.Think=function(p)
                if oldThink then oldThink(p) end
                if not IsValid(p) then return end
                local elapsed=RealTime()-p._classicCloseStart
                local travel=math.max(0,(elapsed-.075)/.925)
                local progress=math.max(0,from-travel)
                if progress<=0 or not animated:GetBool() then return finish(p) end
                apply(p,progress,shells)
            end
        end
    end
    local start=RealTime()
    if not animated:GetBool() then frame._classicOpeningUntil=start; frame._classicAnimProgress=1; return end
    frame._classicOpening=true
    frame._classicOpeningUntil=start+1
    -- No synchronous child layout assumptions. Shells have deterministic
    -- geometry and the real Dock tree can settle while hidden.
    local shells=makeShells(frame,nav,content,exit)
    frame._classicOpenShells=shells
    local function settle(self)
        if self._classicClosing or not IsValid(self) then return end
        self._classicOpening=false
        self._classicOpenShells=nil
        self._classicAnimProgress=1
        self._classicOpeningUntil=RealTime()
        self.Think=oldThink
        for _,e in ipairs(shells) do if IsValid(e.p) then e.p:Remove() end end
        if IsValid(content) then armRevealTree(content,self._classicOpeningUntil) end
        nav:SetVisible(true)
        content:SetVisible(true)
        exit:SetVisible(true)
        -- Allow the real tree to complete its normal native Dock layout now.
        nav:InvalidateLayout(true)
        content:InvalidateLayout(true)
        for _,child in ipairs(content:GetChildren()) do
            if IsValid(child) then child:InvalidateLayout(true) end
        end
    end
    frame.Think=function(self)
        if oldThink then oldThink(self) end
        if not IsValid(self) or self._classicClosing then return end
        local t=math.Clamp(RealTime()-start,0,1)
        if t>=1 or not animated:GetBool() then return settle(self) end
        apply(self,t,shells)
    end
    -- All rectangles begin outside the viewport. No real controls have painted.
    apply(frame,0,shells)
end

-- Classic scroll controls and a cached text viewer: one layout per card/width.
function C.StyleScroll(scroll)
    if not C.IsActive() or not IsValid(scroll) then return end
    local b=scroll:GetVBar()
    if not IsValid(b) then return end
    b:SetWide(math.max(13,math.floor(16*C.Scale())))
    scroll._drStyled=true
    local function border(w,h,bright)
        local c=color()
        surface.SetDrawColor(c.r*.08,c.g*.08,c.b*.08,250);surface.DrawRect(0,0,w,h)
        surface.SetDrawColor(c.r*(bright and .9 or .55),c.g*(bright and .9 or .55),c.b*(bright and .9 or .55),255)
        surface.DrawOutlinedRect(0,0,w,h,1)
    end
    b.Paint=function(self,w,h)border(w,h,false)end
    local function arrow(w,h,up,hover)
        border(w,h,hover)
        local c=color()
        draw.NoTexture()
        surface.SetDrawColor(hover and 255 or c.r,hover and 255 or c.g,hover and 255 or c.b,255)
        local x,y=w/2,h/2
        local d=math.max(2,math.min(w,h)*.22)
        surface.DrawPoly(up and {{x=x,y=y-d},{x=x+d,y=y+d},{x=x-d,y=y+d}} or {{x=x-d,y=y-d},{x=x+d,y=y-d},{x=x,y=y+d}})
    end
    b.btnUp.Paint=function(self,w,h)arrow(w,h,true,self:IsHovered())end
    b.btnDown.Paint=function(self,w,h)arrow(w,h,false,self:IsHovered())end
    b.btnGrip.Paint=function(self,w,h)
        border(w,h,self:IsHovered())
        local c=color();local factor=self:IsHovered() and 1 or .69
        surface.SetDrawColor(c.r*factor,c.g*factor,c.b*factor,255)
        surface.DrawRect(2,2,math.max(0,w-4),math.max(0,h-4))
    end
end
-- Explicit UTF-8 character boundaries; does not depend on engine-specific offset indexing.
local function chars(s)
    local result={}
    local i=1
    while i<=#s do
        local b=s:byte(i)
        local k=(b<128 and 1) or (b>=194 and b<=223 and 2) or (b>=224 and b<=239 and 3) or (b>=240 and b<=244 and 4) or 1
        if i+k-1>#s then k=1 end
        for j=1,k-1 do local n=s:byte(i+j);if n<128 or n>191 then k=1;break end end
        result[#result+1]=s:sub(i,i+k-1)
        i=i+k
    end
    return result
end
C.UTF8Chars=chars
local function wrapLines(body,cols)
    cols=math.max(cols,1)
    local lines,total={},0
    body=body:gsub("\r\n","\n"):gsub("\r","\n")
    for line in (body.."\n"):gmatch("(.-)\n") do
        local cs=chars(line)
        if #cs==0 then
            lines[#lines+1]={text="",chars={},n=0,start=total}
            total=total+1
        else
            local first=1
            while first<=#cs do
                local last=math.min(first+cols-1,#cs)
                if last<#cs then
                    for j=last,first+math.floor(cols/2),-1 do
                        if cs[j]==" " or cs[j]=="\t" then last=j;break end
                    end
                end
                local part={}
                for j=first,last do part[#part+1]=cs[j] end
                lines[#lines+1]={text=table.concat(part),chars=part,n=#part,start=total}
                total=total+#part
                first=last+1
            end
            total=total+1
        end
    end
    return lines,total
end
C.WrapLines=wrapLines
function C.CreateDescription(parent)
    if not C.IsActive() then return vgui.Create("RichText",parent) end
    local outer=vgui.Create("DPanel",parent)
    outer.Paint=function()end
    outer._classicDescription=true
    local header=vgui.Create("DPanel",outer)
    header:Dock(TOP)
    header:SetTall(math.max(25,math.floor(27*C.Scale())))
    local scroll=vgui.Create("DScrollPanel",outer)
    scroll:Dock(FILL);scroll:DockMargin(5,5,4,5)
    C.StyleScroll(scroll)
    local canvas=vgui.Create("DPanel",scroll)
    canvas:Dock(TOP)
    canvas:SetTall(1)
    outer._font=C.Font("text");outer._color=color();outer._title="";outer._body="";outer._full=""
    outer._start=0;outer._revealEnabled=false
    local cachedWidth,cachedFont
    local lines,total,lineH={},0,14
    local function rebuild()
        local w=canvas:GetWide()
        if w<10 or (cachedWidth==w and cachedFont==outer._font) then return end
        cachedWidth,cachedFont=w,outer._font
        surface.SetFont(outer._font)
        local cw,ch=surface.GetTextSize("M")
        lineH=math.max(10,ch+1)
        local cols=math.max(1,math.floor((w-6)/math.max(cw,1)))
        lines,total=wrapLines(outer._body,cols)
        canvas:SetTall(math.max(1,#lines*lineH+4))
    end
    function outer:SetText(s)
        s=tostring(s or ""):gsub("^\239\187\191","")
        self._full=s
        local title,body=s:match("^([^\r\n]*)[\r\n]+(.*)$")
        self._title=title or s
        self._titleChars=chars(self._title)
        -- One visible blank line under the separate title, as in Classic.
        -- _full remains untouched for copying; preserve every internal paragraph.
        self._body=(body and body:match("%S"))and ("\n"..body:gsub("^[\r\n]+",""))or ""
        self._start,self._revealEnabled=0,false
        cachedWidth=nil
        scroll:GetVBar():SetScroll(0)
        rebuild()
        scroll:InvalidateLayout()
    end
    function outer:SetFontInternal(font)
        if self._font~=font then self._font=font;cachedFont=nil;rebuild() end
    end
    function outer:SetFGColor(c)self._color=c end
    function outer:SetVerticalScrollbarEnabled(_)end
    function outer:InsertColorChange(r,g,b,a)self:SetFGColor(Color(r,g,b,a))end
    function outer:AppendText(s)self:SetText(self._full..s)end
    function outer:GotoTextStart()scroll:GetVBar():SetScroll(0)end
    function outer:StartReveal(start,enabled)self._start=start;self._revealEnabled=enabled end
    local function step()
        return C.RevealStep(outer._start,outer._revealEnabled,RealTime())
    end
    local function drawTitle(parts,font,x,y,c)
        local n,normal,lead=C.TitleReveal(#parts,step())
        if n<=0 then return end
        local prefix=table.concat(parts,"",1,normal)
        if #prefix>0 then draw.SimpleText(prefix,font,x,y,c,TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP) end
        if normal<n then
            surface.SetFont(font);local width=surface.GetTextSize(prefix)
            for i=normal+1,n do
                local shade=i==lead and color_white or mixColor(c,color_white,.5)
                draw.SimpleText(parts[i],font,x+width,y,shade,TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP)
                width=width+surface.GetTextSize(parts[i])
            end
        end
    end
    header.Paint=function(self,w,h)
        local c=color();surface.SetDrawColor(c.r*.65,c.g*.65,c.b*.65,150);surface.DrawLine(0,h-1,w,h-1)
        drawTitle(outer._titleChars or {},C.Font("title"),5,3,c)
    end
    canvas.Think=function()rebuild()end
    canvas.Paint=function(self,w,h)
        rebuild()
        local tick=step()
        if tick<0 then return end
        local start=math.max(1,math.floor(scroll:GetVBar():GetScroll()/lineH)+1)
        local last=math.min(#lines,start+math.ceil(scroll:GetTall()/lineH)+2)
        for i=start,last do
            local age=C.BodyReveal(i-start,tick)
            if age~=nil then
                local l=lines[i]
                if l.n>0 then
                    local c=age>=1 and outer._color or mixColor(color_white,outer._color,age)
                    draw.SimpleText(l.text,outer._font,2,(i-1)*lineH+1,c,TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP)
                end
            end
        end
    end
    canvas.OnMousePressed=function(_,code)
        if code~=MOUSE_RIGHT then return end
        local owner=_G.NetricsaFrame
        if not IsValid(owner) or owner._classicOpening or owner._classicClosing then return end
        local menu=DermaMenu()
        C.OwnMenu(menu)
        local names={ru="Копировать описание",en="Copy description",fr="Copier la description",de="Beschreibung kopieren"}
        menu:AddOption(names[CurrentLang] or names.en,function()if IsValid(owner) and not owner._classicOpening and not owner._classicClosing then SetClipboardText(outer._full) end end)
        menu:Open()
    end
    return outer
end


function C.AnimateText(rt,text)
    if not C.IsActive() then return false end
    NetricsaUIPause.Remove("NetricsaTextAnim")
    text=tostring(text or "")
    rt:SetText(text) -- full byte-exact string, including the first character
    local c=color()
    rt:SetFGColor(c)
    if rt._classicDescription then
        local now=RealTime()
        local start=IsValid(NetricsaFrame) and math.max(now,NetricsaFrame._classicOpeningUntil or now) or now
        rt:StartReveal(start,animated:GetBool())
    end
    return true
end
local floorPath="models/netricsa/classic/floor.mdl"
-- Exact 4 imported vertices / source UV, as verified in floor.vvd.
-- Use in the same cam.Start3D as DModelPanel and after the opaque base at -.3.
local originalFloorMesh
local originalFloorMaterial
local revolutionFloorMesh,revolutionFloorMaterial
-- Source blends the translucent floor in linear light (alpha 50/255 was
-- displayed as 122/255 rather than 50/255). Use the same native texture
-- geometry with a display-calibrated alpha mip chain, preserving theme hue.
local function floorChannel(component)
    local x=math.Clamp(component/255*.74,0,1)
    if x<=.04045 then return x/12.92 end
    return ((x+.055)/1.055)^2.4
end
local function drawOriginalFloor(col)
    if not originalFloorMaterial then
        originalFloorMaterial=CreateMaterial("netricsa_classic_floor_worldmesh_display_v1","UnlitGeneric",{
            ["$basetexture"]="models/netricsa/classic/classic_floor_display",
            ["$translucent"]="1",["$vertexcolor"]="1",["$vertexalpha"]="1",["$nocull"]="1"
        })
    end
    local rev=C.StyleID()=="Revolution"
    if rev and not revolutionFloorMaterial then
        revolutionFloorMaterial=CreateMaterial("netricsa_revolution_floor_reference_v1","UnlitGeneric",{
            ["$basetexture"]="models/netricsa/classic/revolution_floor_reference",
            ["$vertexcolor"]="1",["$nocull"]="1"
        })
    end
    local floorMaterial=rev and revolutionFloorMaterial or originalFloorMaterial
    local floorMesh=originalFloorMesh
    if rev then floorMesh=revolutionFloorMesh end
    if not floorMesh then
        local d=1968.5039370079
        local vertices={
            {Vector(d,-d,0.12),25,25}, {Vector(d,d,0.12),25,-25},
            {Vector(-d,d,0.12),-25,-25}, {Vector(-d,-d,0.12),-25,25}
        }
        local corners={1,2,3,1,3,4}
        floorMesh=Mesh(floorMaterial)
        mesh.Begin(floorMesh,MATERIAL_TRIANGLES,2)
        for _,i in ipairs(corners) do
            local v=vertices[i]
            mesh.Position(v[1]); mesh.Normal(Vector(0,0,1)); mesh.TexCoord(0,v[2],v[3])
            mesh.Color(255,255,255,255); mesh.AdvanceVertex()
        end
        mesh.End()
        if rev then revolutionFloorMesh=floorMesh else originalFloorMesh=floorMesh end
    end
    -- Don't let global model-colour state or light suppression modify the mesh tint.
    render.SetColorModulation(1,1,1); render.SetBlend(1)
    if rev then
        floorMaterial:SetVector("$color",Vector(1,1,1))
    else
        floorMaterial:SetVector("$color",Vector(floorChannel(col.r),floorChannel(col.g),floorChannel(col.b)))
    end
    render.SetMaterial(floorMaterial)
    floorMesh:Draw()
end
-- drawOriginalFloor(col)

local shadowMaterial
local drawWeaponShadow,destroyWeaponShadow
local function projected(p)
    return Vector(p.x-.82*p.z,p.y+.54*p.z,.001*p.z)
end
local function drawShadow(ent)
    if not ent.EnableMatrix or not ent.DisableMatrix then return end
    if not shadowMaterial then
        shadowMaterial=CreateMaterial("netricsa_classic_shadow_v2","UnlitGeneric",{
            ["$basetexture"]="color/white",["$model"]="1",["$color2"]="[0 0 0]",["$nocull"]="1"
        })
    end
    local pos,ang=ent:GetPos(),ent:GetAngles()
    local scale=math.max(ent:GetModelScale(),.001)
    local zero,az=Vector(),Angle()
    local m=Matrix()
    if not m.SetField then return end
    for i,v in ipairs({Vector(1,0,0),Vector(0,1,0),Vector(0,0,1)}) do
        v:Rotate(ang)
        v=WorldToLocal(projected(v),az,zero,ang)
        m:SetField(1,i,v.x);m:SetField(2,i,v.y);m:SetField(3,i,v.z)
    end
    local d=WorldToLocal(projected(pos)+Vector(0,0,.26)-pos,az,zero,ang)/scale
    m:SetField(1,4,d.x);m:SetField(2,4,d.y);m:SetField(3,4,d.z)
    render.MaterialOverride(shadowMaterial)
    render.SetBlend(1);render.SetColorModulation(0,0,0)
    local ok,err=pcall(function()
        ent:EnableMatrix("RenderMultiply",m)
        if ent.InvalidateBoneCache then ent:InvalidateBoneCache() end
        ent:SetupBones()
        ent:DrawModel(bit.bor(STUDIO_RENDER,STUDIO_TWOPASS,STUDIO_DRAWTRANSLUCENTSUBMODELS))
    end)
    ent:DisableMatrix("RenderMultiply")
    if ent.InvalidateBoneCache then ent:InvalidateBoneCache() end
    ent:SetupBones()
    render.MaterialOverride(nil)
    if not ok and not C.shadowError then C.shadowError=true;print("[NETRICSA Classic] Shadow:",err) end
end
local function startAt(panel)
    local frame=NetricsaFrame
    return math.max(panel._classicModelStart or 0,IsValid(frame) and (frame._classicOpeningUntil or 0) or 0)
end
-- DModelPanel's native RunAnimation passes no time interval to FrameAdvance.
-- Drive the already-selected sequence with real paint time here instead of game ticks.
-- Do not reset sequences or alter the user's custom animation selection table.
function C.AdvancePreview(panel,ent,now)
    if not IsValid(ent) then return end
    now=now or RealTime()
    local seq=ent:GetSequence()
    if panel._classicAnimEntity~=ent or panel._classicAnimSequence~=seq then
        panel._classicAnimEntity=ent;panel._classicAnimSequence=seq
        panel._classicAnimLast=now;panel._classicAnimCycle=ent.GetCycle and ent:GetCycle() or 0
        return
    end
    local dt=math.Clamp(now-(panel._classicAnimLast or now),0,.1)
    panel._classicAnimLast=now
    if dt<=0 or (animated:GetBool() and now<startAt(panel)) then return end
    local dur=ent.SequenceDuration and ent:SequenceDuration(seq)
    local rate=ent.GetPlaybackRate and ent:GetPlaybackRate() or 1
    if type(dur)=="number" and dur>0 and dur<3600 and ent.SetCycle then
        local cycle=(panel._classicAnimCycle or ent:GetCycle())+dt*rate/dur
        local info=ent.GetSequenceInfo and ent:GetSequenceInfo(seq)
        if info and type(info.flags)=="number" and bit and bit.band(info.flags,1)==0 then
            cycle=math.Clamp(cycle,0,1)
        else cycle=cycle%1 end
        ent:SetCycle(cycle);panel._classicAnimCycle=cycle
    elseif ent.FrameAdvance then ent:FrameAdvance(dt) end
end
function C.InstallModel(panel,kind)
    if not C.IsActive() then return end
    installViewportBorder(panel)
    -- Classic static NPC preview: keep a three-quarter view toward the +X
    -- camera, with the nose on the same screen side. The ordinary layout
    -- handler still owns drag/return and auto-rotate behavior.
    if kind=="npc" and not (NetricsaHD and NetricsaHD.IsActive()) then
        panel.baseAngle=Angle(0,25,0)
        if not panel.isDragging and not panel.userAngle then
            panel.currentAngle=panel.baseAngle;panel.targetAngle=panel.baseAngle
        end
    end
    panel._classicKind=kind
    -- Native family only: CompModels.cpp uses 100 deg/s and 10 deg pitch for item cards.
    panel._classicNativeWeapon=kind=="weapon" and ids[C.StyleID()]==true and not (NetricsaHD and NetricsaHD.IsActive())
    panel.FarZ=7000
    panel:SetAmbientLight(Color(60,60,60))
    panel:SetDirectionalLight(BOX_TOP,Color(230,216,195))
    panel:SetDirectionalLight(BOX_FRONT,Color(200,190,180))
    local oldRemove=panel.OnRemove
    panel.OnRemove=function(self)
        if IsValid(self._classicFloor) then self._classicFloor:Remove() end
        if destroyWeaponShadow then destroyWeaponShadow(self) end
        if oldRemove then oldRemove(self) end
    end
    local oldLayout=panel.LayoutEntity
    local oldRunAnimation=panel.RunAnimation
    panel.RunAnimation=function(self)
        if C.IsActive() then C.AdvancePreview(self,self:GetEntity())
        elseif oldRunAnimation then oldRunAnimation(self) end
    end
    panel.LayoutEntity=function(self,ent)
        if oldLayout then oldLayout(self,ent) end
        C.PlaceModel(self,ent)
    end
    panel.PreDrawModel=function(self,ent)
        if not self._classicBounds then return true end
        local col=color()
        render.SetBlend(1)
        render.SetColorModulation(1,1,1)
        render.SetColorMaterial()
        render.DrawQuadEasy(Vector(0,0,-.3),Vector(0,0,1),3937,3937,Color(0,0,0,255),0)
        -- Exact imported geometry, drawn in 3D without relying on opaque model passes.
        local ok,err=pcall(drawOriginalFloor,col)
        if not ok then
            if not C.floorError then C.floorError=true;print("[NETRICSA Classic] Floor mesh:",err) end
            if not IsValid(self._classicFloor) and not self._floorAttempted then
                self._floorAttempted=true
                local e=ClientsideModel(floorPath,RENDERGROUP_TRANSLUCENT)
                if IsValid(e) then e:SetNoDraw(true);e:SetPos(Vector(0,0,0));self._classicFloor=e end
            end
            if IsValid(self._classicFloor) then
                render.SetColorModulation(col.r/255,col.g/255,col.b/255)
                self._classicFloor:SetupBones()
                self._classicFloor:DrawModel(bit.bor(STUDIO_RENDER,STUDIO_TWOPASS,STUDIO_DRAWTRANSLUCENTSUBMODELS))
            end
        end
        render.SetColorModulation(1,1,1)
        if animated:GetBool() and RealTime()<startAt(self) then return false end
        if shadows:GetBool() and self._classicKind=="weapon" then
            -- Item errors are scoped to this card, never disable NPC shadows.
            local shadowOK,shadowErr=pcall(drawWeaponShadow,self,ent)
            if not shadowOK and not self._classicItemShadowError then
                self._classicItemShadowError=true
                print("[NETRICSA Classic] Item shadow:",shadowErr)
            end
        elseif shadows:GetBool() and not C.shadowError then 
            local shadowOK,shadowErr=pcall(drawShadow,ent)
            if not shadowOK then
                -- Defensive cleanup of render state; no effect on other panels or world.
                if ent.DisableMatrix then ent:DisableMatrix("RenderMultiply") end
                render.MaterialOverride(nil)
                C.shadowError=true
                print("[NETRICSA Classic] Shadow:",shadowErr)
            end
        end
        local color=self:GetColor()
        render.SetColorModulation(color.r/255,color.g/255,color.b/255)
        render.SetBlend(self:GetAlpha()/255*color.a/255)
        return true
    end
end
-- Classic preview bounds and framing. The physics/studio hull is not visual geometry.
local geometryCache,geometryOrder={},{}
local function validVec(v)
    return v and v.x==v.x and v.y==v.y and v.z==v.z and math.abs(v.x)<1000000 and math.abs(v.y)<1000000 and math.abs(v.z)<1000000
end
local function validBounds(mn,mx)
    if not validVec(mn) or not validVec(mx) then return false end
    local d=mx-mn
    return d.x>=0 and d.y>=0 and d.z>=0 and math.max(d.x,d.y,d.z)>.01 and math.max(d.x,d.y,d.z)<200000
end
local function emptyBounds()
    return Vector(999999,999999,999999),Vector(-999999,-999999,-999999)
end
local function includePoint(lo,hi,p)
    if not validVec(p) then return end
    lo.x=math.min(lo.x,p.x);lo.y=math.min(lo.y,p.y);lo.z=math.min(lo.z,p.z)
    hi.x=math.max(hi.x,p.x);hi.y=math.max(hi.y,p.y);hi.z=math.max(hi.z,p.z)
end
local function span(mn,mx)
    local d=mx-mn
    return math.max(d.x,d.y,d.z,.01)
end
local function bodyMask(ent)
    local mask,base=0,1
    for _,g in ipairs(ent:GetBodyGroups() or {}) do
        local n=math.max(1,g.num or 1)
        local id=g.id or 0
        mask=mask+math.Clamp(ent:GetBodygroup(id),0,n-1)*base
        base=base*n
    end
    return mask
end
-- Only weapon/item previews use this projection. NPCs retain their original
-- studio shadow path. BoneBindPose.matrix is Source's inverse bind transform.
do
    local shadowMat,projection
    local up=Vector(0,0,1)
    local black=Color(0,0,0,255)
    local function init()
        if not shadowMat then
            shadowMat=CreateMaterial("netricsa_classic_item_shadow_world_v1","UnlitGeneric",{
                ["$basetexture"]="color/white",["$color2"]="[0 0 0]",
                ["$vertexcolor"]="1",["$nocull"]="1"
            })
            -- Project already-posed WORLD coordinates along the unchanged
            -- Classic directional light. The floor is at +0.12 HU, so +0.26
            -- with tiny nonzero thickness avoids coplanar depth artifacts.
            projection=Matrix()
            projection:SetField(1,3,-.82)
            projection:SetField(2,3,.54)
            projection:SetField(3,3,.001)
            projection:SetField(3,4,.26)
        end
    end
    local function release(state)
        if not state then return end
        for _,group in pairs(state.groups or {}) do
            for _,m in ipairs(group.meshes or {}) do
                if m.Destroy then pcall(m.Destroy,m) end
            end
        end
    end
    destroyWeaponShadow=function(panel)
        release(panel._classicItemShadow)
        panel._classicItemShadow=nil
        panel._classicItemShadowError=nil
    end
    local function vertex(v,bind)
        if not validVec(v.pos) then return end
        local weights={}
        for _,w in ipairs(v.weights or {}) do
            if type(w.weight)=="number" and w.weight>0 then
                if not bind[w.bone] then return end
                weights[#weights+1]={bone=w.bone,weight=w.weight}
            end
        end
        return {p=v.pos,weights=weights,rigid=#weights==0 and -1 or (#weights==1 and weights[1].bone or nil)}
    end
    local function build(state,ent,mask,skin)
        if not util or not util.GetModelMeshes or not Mesh then return false end
        local source,bind,groups,mixed,bones
        -- Usually weapon geometry is small and LOD0 is exact. Very large
        -- community models may have lower detail meshes; keep a strict budget.
        for lod=0,2 do
            local meshes,poses=util.GetModelMeshes(ent:GetModel(),lod,mask,skin)
            if meshes then
                local count=0
                for _,m in ipairs(meshes) do count=count+#(m.triangles or {}) end
                if count>0 and count<=90000 and count%3==0 then
                    bind={};groups={};mixed={};bones={}
                    for id,p in pairs(poses or {}) do if p.matrix then bind[id]=p.matrix end end
                    local valid=true
                    for _,m in ipairs(meshes) do
                        local ts=m.triangles or {}
                        if #ts%3~=0 then valid=false;break end
                        for i=1,#ts,3 do
                            local a,b,c=vertex(ts[i],bind),vertex(ts[i+1],bind),vertex(ts[i+2],bind)
                            if not a or not b or not c then valid=false;break end
                            if a.rigid~=nil and a.rigid==b.rigid and a.rigid==c.rigid then
                                local id=a.rigid;local g=groups[id]
                                if not g then g={verts={},meshes={}};groups[id]=g end
                                for _,v in ipairs({a,b,c}) do
                                    g.verts[#g.verts+1]={pos=v.p,normal=up,u=0,v=0,color=black}
                                end
                                bones[id]=true
                            else
                                for _,v in ipairs({a,b,c}) do
                                    mixed[#mixed+1]=v
                                    if #v.weights==0 then bones[-1]=true end
                                    for _,w in ipairs(v.weights) do bones[w.bone]=true end
                                end
                            end
                        end
                        if not valid then break end
                    end
                    if valid and #mixed<=18000 then source=meshes;break end
                end
            end
        end
        if not source then return false end
        state.groups=groups;state.mixed=mixed;state.bind=bind;state.bones=bones
        -- Static batches contain only rigid triangles. Build once per card/
        -- bodygroup/skin, then GPU-transform them with the current posed bones.
        for _,g in pairs(groups) do
            for i=1,#g.verts,12000 do
                local vertices={}
                for j=i,math.min(i+11999,#g.verts) do vertices[#vertices+1]=g.verts[j] end
                local m=Mesh(shadowMat);g.meshes[#g.meshes+1]=m
                m:BuildFromTriangles(vertices)
            end
            g.verts=nil
        end
        return true
    end
    local function modelMatrix(ent)
        -- Only unweighted vertices need the entity transform. Weighted
        -- vertices already include origin, angle AND model scale in the
        -- world bone matrices. Never divide the shadow offset by model scale.
        local m=Matrix()
        m:SetAngles(ent:GetAngles())
        local s=math.max(ent:GetModelScale(),.00001)
        for i=1,3 do for j=1,3 do m:SetField(i,j,m:GetField(i,j)*s) end end
        m:SetTranslation(ent:GetPos())
        return m
    end
    local function drawRigid(g,m)
        cam.PushModelMatrix(m,false)
        local ok,err=pcall(function()
            for _,obj in ipairs(g.meshes) do obj:Draw() end
        end)
        cam.PopModelMatrix()
        if not ok then error(err) end
    end
    local function drawProjected(points)
        if #points==0 then return end
        for i=1,#points,12000 do
            local last=math.min(i+11999,#points)
            local begun=false
            local ok,err=pcall(function()
                mesh.Begin(MATERIAL_TRIANGLES,(last-i+1)/3);begun=true
                for j=i,last do
                    mesh.Position(points[j]);mesh.Normal(up)
                    mesh.TexCoord(0,0,0);mesh.Color(0,0,0,255);mesh.AdvanceVertex()
                end
                mesh.End();begun=false
            end)
            if begun then pcall(mesh.End) end
            if not ok then error(err) end
        end
    end
    local function poseVertex(v,world)
        local p=Vector();local sum=0
        for _,w in ipairs(v.weights or {}) do
            local m=world[w.bone]
            if not m then return end
            p=p+(m*v.p)*w.weight;sum=sum+w.weight
        end
        if sum>0 then p=p/sum else p=world[-1]*v.p end
        p=projection*p
        if validVec(p) then return p end
    end
    local function drawMixed(vertices,world)
        if #vertices==0 then return end
        local points={}
        for i,v in ipairs(vertices) do
            points[i]=poseVertex(v,world)
            if not points[i] then return end
        end
        drawProjected(points)
    end
    local function drawFallback(panel,ent)
        -- Model mesh API can reject older/custom ports. Use the already
        -- collected true studio extrema, with the same current world bone
        -- transforms, to produce an anchored convex silhouette rather than
        -- reinstating the incorrect entity RenderMultiply.
        local g=panel._classicGeometry
        if not g then return end
        local points,world={},{}
        world[-1]=modelMatrix(ent)
        for id,bind in pairs(g.bind or {}) do
            local m=ent:GetBoneMatrix(id)
            if m then world[id]=m*bind end
        end
        for _,v in ipairs(g.samples or {}) do
            local p=poseVertex(v,world)
            if p then points[#points+1]=p end
        end
        if #points<3 then
            local b=panel._classicPose
            if not b then return end
            local a,c=b[1],b[2];local origin=ent:GetPos()
            for _,x in ipairs({a.x,c.x}) do for _,y in ipairs({a.y,c.y}) do for _,z in ipairs({a.z,c.z}) do
                points[#points+1]=projection*(Vector(x,y,z)+origin)
            end end end
        end
        table.sort(points,function(a,b)return a.x<b.x or (a.x==b.x and a.y<b.y) end)
        local function cross(a,b,c)return (b.x-a.x)*(c.y-a.y)-(b.y-a.y)*(c.x-a.x) end
        local lower,upper={},{}
        local function insert(t,p)
            while #t>1 and cross(t[#t-1],t[#t],p)<=.00001 do table.remove(t) end
            t[#t+1]=p
        end
        for i=1,#points do insert(lower,points[i]) end
        for i=#points,1,-1 do insert(upper,points[i]) end
        table.remove(lower);table.remove(upper)
        for _,p in ipairs(upper) do lower[#lower+1]=p end
        local triangles={}
        for i=2,#lower-1 do
            triangles[#triangles+1]=lower[1];triangles[#triangles+1]=lower[i];triangles[#triangles+1]=lower[i+1]
        end
        drawProjected(triangles)
    end
    drawWeaponShadow=function(panel,ent)
        local mask,skin=bodyMask(ent),ent:GetSkin() or 0
        local key=(ent:GetModel() or "")..":"..mask..":"..skin
        local state=panel._classicItemShadow
        if not state or state.entity~=ent or state.key~=key then
            destroyWeaponShadow(panel);init()
            state={entity=ent,key=key,groups={}}
            panel._classicItemShadow=state
            local ok,ready=pcall(build,state,ent,mask,skin)
            if not ok or not ready then
                release(state);state.groups={};state.unavailable=true
                if not ok then error(ready) end
            end
        end
        if panel._classicItemShadowError then return end
        -- LayoutEntity has now placed the hovering model. Re-evaluate the
        -- CURRENT pose at that final origin (no matrix overrides on the model).
        if ent.InvalidateBoneCache then ent:InvalidateBoneCache() end
        ent:SetupBones()
        render.SetBlend(1);render.SetColorModulation(1,1,1)
        render.SetMaterial(shadowMat)
        if state.unavailable then drawFallback(panel,ent);return end
        local world={}
        for id in pairs(state.bones) do
            if id==-1 then world[id]=modelMatrix(ent)
            else
                local bone=ent:GetBoneMatrix(id)
                if not bone then return end
                world[id]=bone*state.bind[id]
            end
        end
        for id,g in pairs(state.groups) do drawRigid(g,projection*world[id]) end
        drawMixed(state.mixed,world)
    end
end

-- Choose true vertex extrema per bone in 14 local directions, retaining their original skin weights.
-- This is substantially cheaper than skinning every vertex every frame, but unlike hitboxes it
-- includes visual feet, tails, weapons and attachments present in the selected mesh.
local function collector(bind)
    local lo,hi=emptyBounds()
    local buckets={}
    local function samePosition(a,b)
        return a and b and a.p.x==b.p.x and a.p.y==b.p.y and a.p.z==b.p.z
    end
    local function add(p,weights,prop)
        if not validVec(p) then return end
        includePoint(lo,hi,p)
        local primary,amount=-1,0
        for _,w in ipairs(weights or {}) do
            if type(w.bone)=="number" and type(w.weight)=="number" and w.weight>amount and bind[w.bone] then primary,amount=w.bone,w.weight end
        end
        local q=primary>=0 and bind[primary]*p or p
        if not validVec(q) then q=p end
        local key=tostring(primary)..(prop and ":prop" or ":body")
        local bucket=buckets[key] or {count=0,prop=prop};buckets[key]=bucket;bucket.count=bucket.count+1
        local values={q.x,q.y,q.z,q.x+q.y+q.z,q.x+q.y-q.z,q.x-q.y+q.z,-q.x+q.y+q.z}
        local sample
        for i,v in ipairs(values) do
            for j=0,1 do
                local k=i*2-j;local s=j==0 and v or -v
                local item=bucket[k] or {};bucket[k]=item
                if not sample then sample={p=p,weights=weights,prop=prop} end
                if not item.first or s>item.first.score then
                    if item.first and not samePosition(item.first.sample,sample) then item.second=item.first end
                    item.first={score=s,sample=sample}
                elseif not samePosition(item.first.sample,sample) and (not item.second or s>item.second.score) then
                    item.second={score=s,sample=sample}
                end
            end
        end
    end
    local function done()
        if not validBounds(lo,hi) then return nil end
        local samples,seen={},{}
        for _,b in pairs(buckets) do
            for k=1,14 do
                local e=b[k]
                if e and e.first then
                    local q=e.first
                    local opposite=b[k%2==1 and k+1 or k-1]
                    -- Some old ports contain one detached weapon vertex far below the actor.
                    -- Ignore only isolated extrema of explicit weapon bodyparts (not limbs or
                    -- world weapons), when the gap dominates the bone's entire measured span.
                    if b.prop and b.count>32 and e.second and opposite and opposite.first then
                        local full=q.score+opposite.first.score
                        if full>1 and q.score-e.second.score>full*.28 then q=e.second end
                    end
                    if not seen[q.sample] then samples[#samples+1]=q.sample;seen[q.sample]=true end
                end
            end
        end
        return {mn=lo,mx=hi,samples=samples,bind=bind}
    end
    return add,done
end
local function fromMesh(ent,mask)
    if not util or not util.GetModelMeshes then return end
    local meshes,poses=util.GetModelMeshes(ent:GetModel(),0,mask,ent:GetSkin() or 0)
    if not meshes then return end
    local bind={}
    for id,p in pairs(poses or {}) do if p.matrix then bind[id]=p.matrix end end
    local add,done=collector(bind)
    for _,m in ipairs(meshes) do
        for _,v in ipairs(m.triangles or m.verticies or m.vertices or {}) do add(v.pos,v.weights) end
    end
    return done()
end
-- Read active studio bodypart vertex ranges directly as a defensive fallback. This also catches
-- partial mesh API results from older ports with zero header bounds. Only files mounted in GAME.
-- Source MDL v48/49 and VVD v4. Do not retain open files or full geometry after collecting extrema.
local function fromFiles(ent)
    if not file or not file.Open or not Matrix then return end
    local model=ent:GetModel() or ""
    if not string.find(string.lower(model),"%.mdl$") then return end
    local mdl=file.Open(model,"rb","GAME")
    if not mdl then return end
    local vvd=file.Open(string.sub(model,1,-5)..".vvd","rb","GAME")
    if not vvd then mdl:Close();return end
    local ok,result=pcall(function()
        local function int(f,o)f:Seek(o);return f:ReadLong()end
        mdl:Seek(0);vvd:Seek(0)
        if mdl:Read(4)~="IDST" or vvd:Read(4)~="IDSV" then return end
        local ver=int(mdl,4)
        if (ver~=48 and ver~=49) or int(vvd,4)~=4 or int(mdl,8)~=int(vvd,8) then return end
        local nb,bo=int(mdl,156),int(mdl,160)
        local bpCount,bpOff=int(mdl,232),int(mdl,236)
        local n,fixCount,fixOff,vo=int(vvd,16),int(vvd,48),int(vvd,52),int(vvd,56)
        if nb<0 or nb>512 or bpCount<1 or bpCount>128 or n<1 or n>1000000 or fixCount<0 or fixCount>100000 then return end
        if bo<0 or bpOff<0 or vo<0 or vo+n*48>vvd:Size() then return end
        local bind={}
        for id=0,nb-1 do
            local o=bo+id*216+96
            if o+48>mdl:Size() then return end
            mdl:Seek(o);local m=Matrix()
            for i=1,3 do for j=1,4 do m:SetField(i,j,mdl:ReadFloat()) end end
            bind[id]=m
        end
        local spans={};local count=0
        for i=0,bpCount-1 do
            local o=bpOff+i*16
            local nm,mi=int(mdl,o+4),int(mdl,o+12)
            local ni=int(mdl,o);local name=""
            if ni>=0 and o+ni<mdl:Size() then mdl:Seek(o+ni);name=string.lower((mdl:Read(math.min(128,mdl:Size()-o-ni)) or ''):match('^[^%z]*') or '') end
            local prop=name=='weapon' or name=='weapons' or name=='gun' or name=='guns' or name=='attachments'
            if nm<1 or nm>512 or mi<0 then return end
            local selected=math.Clamp(ent:GetBodygroup(i),0,nm-1)
            local mo=o+mi+selected*148
            local vc,vi=int(mdl,mo+80),int(mdl,mo+84)
            if vc<0 or vi<0 or vi%48~=0 or vi/48+vc>n then return end
            if vc>0 then spans[#spans+1]={vi/48,vc,prop};count=count+vc end
        end
        if count<=0 or count>100000 then return end
        local remap
        if fixCount>0 then
            remap={};local ix=0
            for i=0,fixCount-1 do
                local o=fixOff+i*12;local first,k=int(vvd,o+4),int(vvd,o+8)
                if first<0 or k<0 or first+k>n then return end
                for j=0,k-1 do remap[ix]=first+j;ix=ix+1 end
            end
            if ix~=n then return end
        end
        local add,done=collector(bind)
        local bm,bx=emptyBounds()
        for _,s in ipairs(spans) do
            for i=s[1],s[1]+s[2]-1 do
                local raw=remap and remap[i] or i
                if raw==nil then return end
                vvd:Seek(vo+raw*48)
                local weights={vvd:ReadFloat(),vvd:ReadFloat(),vvd:ReadFloat()}
                local bones={vvd:ReadByte(),vvd:ReadByte(),vvd:ReadByte()}
                local nw=vvd:ReadByte();local bw={}
                if nw>0 and nw<=3 then for j=1,nw do if weights[j]>0 then bw[#bw+1]={bone=bones[j],weight=weights[j]} end end end
                local p=Vector(vvd:ReadFloat(),vvd:ReadFloat(),vvd:ReadFloat());add(p,bw,s[3])
                if not s[3] then includePoint(bm,bx,p) end
            end
        end
        local g=done();if g and validBounds(bm,bx) then g.bodyMn,g.bodyMx=bm,bx end;return g
    end)
    mdl:Close();vvd:Close()
    if ok then return result end
end
local function closeBounds(a,b)
    if not a or not b then return false end
    local tol=math.max(.25,span(b.mn,b.mx)*.035)
    return (a.mn-b.mn):Length()<=tol and (a.mx-b.mx):Length()<=tol
end
local function getGeometry(ent)
    local mask=bodyMask(ent)
    local key=string.lower(ent:GetModel() or "")..":"..tostring(mask)
    if geometryCache[key] then return geometryCache[key] end
    local ok,g=pcall(fromMesh,ent,mask);if not ok then g=nil end
    local hm,hx=ent:GetModelBounds()
    -- Compare suspicious ports (zero/understated hull) against active on-disk VVD ranges.
    if not g or not validBounds(hm,hx) or span(g.mn,g.mx)<12 or span(hm,hx)<span(g.mn,g.mx)*.65 or span(g.mn,g.mx)<span(hm,hx)*.45 then
        local success,direct=pcall(fromFiles,ent)
        if success and direct then
            -- Direct bodypart data can separate gun/body bounds even when API extents agree.
            if not g or not closeBounds(g,direct) or not next(g.bind) or direct.bodyMn then g=direct
            else g.bodyMn,g.bodyMx=direct.bodyMn,direct.bodyMx end
        end
    end
    if not g then
        local mn,mx
        if ent.GetModelRenderBounds then mn,mx=ent:GetModelRenderBounds() end
        if not validBounds(mn,mx) and ent.GetSequenceInfo then
            local info=ent:GetSequenceInfo(ent:GetSequence()) or {};mn,mx=info.bbmin,info.bbmax
        end
        if not validBounds(mn,mx) then mn,mx=hm,hx end
        if not validBounds(mn,mx) then mn,mx=ent:GetRenderBounds() end
        if not validBounds(mn,mx) then mn,mx=Vector(-20,-20,0),Vector(20,20,72) end
        g={mn=mn,mx=mx,samples={},bind={}}
    end
    geometryCache[key]=g;geometryOrder[#geometryOrder+1]=key
    if #geometryOrder>40 then geometryCache[table.remove(geometryOrder,1)]=nil end
    return g
end
function C.Bounds(ent)
    local g=getGeometry(ent)
    return g.mn,g.mx
end
local function rotatedBounds(mn,mx,ang,scale)
    local lo,hi=emptyBounds()
    for _,x in ipairs({mn.x,mx.x}) do for _,y in ipairs({mn.y,mx.y}) do for _,z in ipairs({mn.z,mx.z}) do
        local q=Vector(x,y,z)*scale;q:Rotate(ang);includePoint(lo,hi,q)
    end end end
    return lo,hi
end
local function posedBounds(ent,g)
    if #g.samples==0 or not ent.SetupBones or not ent.GetBoneMatrix then return end
    if ent.InvalidateBoneCache then ent:InvalidateBoneCache() end
    ent:SetupBones()
    local matrix={};local origin=ent:GetPos();local angle=ent:GetAngles();local scale=math.max(ent:GetModelScale(),.00001)
    for id,bind in pairs(g.bind) do local m=ent:GetBoneMatrix(id);if m then matrix[id]=m*bind end end
    local lo,hi=emptyBounds();local bodyLo,bodyHi=emptyBounds();local missing,total=0,0
    for _,s in ipairs(g.samples) do
        local p=Vector();local sum=0;local required=0
        for _,w in ipairs(s.weights or {}) do
            if w.weight>0 then
                required=required+w.weight
                local m=matrix[w.bone]
                if m then p=p+(m*s.p-origin)*w.weight;sum=sum+w.weight end
            end
        end
        if required>.01 then
            total=total+1
            if sum>=required*.98 then p=p/sum;includePoint(lo,hi,p);if not s.prop then includePoint(bodyLo,bodyHi,p) end else missing=missing+1 end
        else
            p=s.p*scale;p:Rotate(angle);includePoint(lo,hi,p);if not s.prop then includePoint(bodyLo,bodyHi,p) end
        end
    end
    if total>0 and missing>total*.1 then return end
    if not validBounds(lo,hi) then return end
    local raw=span(g.mn,g.mx)*scale;local got=span(lo,hi)
    -- Reject nonsensical/mismatched model transforms rather than making an enormous or invisible preview.
    if got<raw*.16 or got>raw*4 or math.max(lo:Length(),hi:Length())>raw*6 then return end
    if validBounds(bodyLo,bodyHi) then return lo,hi,bodyLo,bodyHi end
    return lo,hi
end
local function safePose(ent,g)
    local ok,mn,mx,bmn,bmx=pcall(posedBounds,ent,g)
    if ok and validBounds(mn,mx) then return mn,mx,bmn,bmx end
end
local function isFlying(ent,class)
    local id=ent:GetSequence()
    local info=ent.GetSequenceInfo and ent:GetSequenceInfo(id) or {}
    info=info or {}
    local label=string.lower((info.label or "").." "..(info.activityname or ""))
    if label:find("rappel",1,true) or label:find("glide_land",1,true) then return false end
    local act=ent.GetSequenceActivity and ent:GetSequenceActivity(id)
    if act and (act==ACT_FLY or act==ACT_HOVER or act==ACT_SWIM or act==ACT_GLIDE) then return true end
    if label:find("fly",1,true) or label:find("hover",1,true) or label:find("swim",1,true) or label:find("levitat",1,true) then return true end
    if class and scripted_ents and scripted_ents.Get then
        local def=scripted_ents.Get(class)
        if def then
            if def.IsFlying==true or def.IsAerial==true or def.MoveType==MOVETYPE_FLY then return true end
            if VJ_MOVETYPE_AERIAL and def.MovementType==VJ_MOVETYPE_AERIAL then return true end
            if VJ and VJ.MOVETYPE and VJ.MOVETYPE.AERIAL and def.MovementType==VJ.MOVETYPE.AERIAL then return true end
        end
    end
    return false
end
-- Camera FOV is horizontal. Solve perspective inequalities for all corners and all yaw angles.
-- 65–70% of the viewport height for standing humans, generous width for broad/rotating meshes.
-- Keep the grid horizon near mid-panel: shallow downward pitch, independent of model size.
function C.FitCamera(panel,w,h)
    local ratio=math.Clamp(w/math.max(h,1),.35,3.8)
    local nativeItem=panel._classicNativeWeapon==true
    local fov=nativeItem and 90 or 40;local tx=math.tan(math.rad(fov)*.5);local ty=tx/ratio
    local hd=NetricsaHD and NetricsaHD.IsActive()
    local pitch=nativeItem and 0 or (hd and .055 or .025);local c=1/math.sqrt(1+pitch*pitch);local sn=pitch*c
    local size=panel._classicFitSize
    local hover=panel._classicHover or 0
    local radius=math.sqrt(size.x*size.x+size.y*size.y)*.5
    -- Native camera has a level horizon; reference items occupy roughly half the panel.
    local focus=hover+size.z*(nativeItem and .62 or .53)
    local occY=nativeItem and .56 or (hd and .91 or .74);local occX=nativeItem and .52 or (hd and .94 or (panel._classicKind=="weapon" and .74 or .84))
    local d=0
    -- Solve over the horizontal cylinder, using the exact circle support function instead of
    -- combining mutually impossible worst-case x and y. Vertical top/bottom use z extents.
    local horizontal=radius*math.sqrt(c*c+1/(tx*occX)^2)
    for _,z in ipairs({hover,hover+size.z}) do
        local dz=z-focus
        d=math.max(d,(horizontal+sn*dz)*c)
        for _,x in ipairs({-radius,radius}) do
            local v=math.abs(-sn*x+c*dz)
            d=math.max(d,(v/(ty*occY)+c*x+sn*dz)*c)
        end
    end
    d=math.max(d,18)
    panel._classicDistance=d -- final framing distance, never overwritten by the dolly
    panel._classicCameraFocus=focus;panel._classicCameraPitch=pitch
    panel._classicDollyD=d
    panel._classicCamW=w;panel._classicCamH=h
    panel:SetCamPos(Vector(d,0,focus+d*pitch))
    panel:SetLookAt(Vector(0,0,focus))
    panel:SetFOV(fov)
end
function C.BeginModel(panel,ent,class,sharedPreview)
    if (not C.IsActive() and not sharedPreview) or not IsValid(ent) or not panel._classicKind then return end
    -- The old FitModel may already have scaled the clientsidemodel. Reset before measuring;
    -- all bounds and bone transforms below must describe the unscaled actual model.
    local pos,ang=ent:GetPos(),ent:GetAngles()
    local cycle=ent.GetCycle and ent:GetCycle() or 0
    ent:SetModelScale(1,0);ent:SetPos(Vector());ent:SetAngles(Angle())
    local g=getGeometry(ent)
    local mn,mx,bmn,bmx=safePose(ent,g)
    if not mn then
        -- GoldSrc ports can have a weapon's authored bind pose below the feet; if no bone
        -- matrices are available, use the actual active non-weapon body for grounding.
        if panel._classicKind=='npc' and g.bodyMn then mn,mx=g.bodyMn,g.bodyMx else mn,mx=g.mn,g.mx end
    end
    local dimensions=mx-mn
    if panel._classicKind=='npc' and bmn then dimensions.z=math.max(.01,mx.z-bmn.z) end
    local maxDimensions=Vector(dimensions.x,dimensions.y,dimensions.z)
    -- Cache a sequence-wide support plane and envelope, not the lowest vertex of each frame.
    local support=(panel._classicKind=='npc' and bmn) or mn
    local stableMin=Vector(mn.x,mn.y,support.z)
    local stableMax=Vector(mx.x,mx.y,mx.z)
    if #g.samples>0 and ent.SetCycle then
        -- Sequence and user overrides stay intact; sample only the existing animation's cycle.
        -- Union of sampled *sizes*, not world positions: root-motion shifts are removed by centering.
        local samples=sharedPreview and 8 or 16
        for i=0,samples-1 do
            local t=i/samples
            ent:SetCycle(t)
            local a,b,bl=safePose(ent,g)
            if a then
                local sz=b-a;local bottom=(panel._classicKind=='npc' and bl) or a
                if panel._classicKind=='npc' then sz.z=math.max(.01,b.z-bottom.z) end
                maxDimensions.x=math.max(maxDimensions.x,sz.x);maxDimensions.y=math.max(maxDimensions.y,sz.y);maxDimensions.z=math.max(maxDimensions.z,sz.z)
                includePoint(stableMin,stableMax,Vector(a.x,a.y,bottom.z));includePoint(stableMin,stableMax,b)
            end
        end
        ent:SetCycle(cycle)
    end
    if panel._classicKind=='npc' and not sharedPreview then
        maxDimensions=stableMax-stableMin
    end
    local largest=math.max(maxDimensions.x,maxDimensions.y,maxDimensions.z,.01)
    local scale=math.Clamp(84/largest,.001,64)
    ent:SetModelScale(scale,0);scale=math.max(ent:GetModelScale(),.00001)
    ent:SetPos(pos);ent:SetAngles(ang)
    if ent.InvalidateBoneCache then ent:InvalidateBoneCache() end
    panel._classicGeometry=g
    panel._classicPoseFallback={mn,mx};panel._classicBodyFallback={bmn or mn,bmx or mx}
    panel._classicBounds={mn*scale,mx*scale}
    panel._classicScale=scale
    panel._classicFitSize=maxDimensions*scale
    panel._classicNativeWeaponAnchor=nil
    if panel._classicNativeWeapon then
        local lo,hi=rotatedBounds(stableMin,stableMax,Angle(-10,0,0),scale)
        panel._classicFitSize=hi-lo
        panel._classicNativeWeaponAnchor=(stableMin+stableMax)*(.5*scale)
    end
    panel._classicStableAnchor=panel._classicKind=='npc' and not sharedPreview and Vector((stableMin.x+stableMax.x)*.5*scale,(stableMin.y+stableMax.y)*.5*scale,stableMin.z*scale) or nil
    panel._classicFlying=panel._classicKind=="npc" and isFlying(ent,class)
    local width=math.max(panel._classicFitSize.x,panel._classicFitSize.y)
    panel._classicHover=panel._classicKind=="weapon" and math.max(width*.25,16) or (panel._classicFlying and 16 or 0)
    panel._classicPose=nil;panel._classicPoseAt=0
    panel._classicPoseAng=nil;panel._classicPoseCycle=nil
    panel._classicAnimEntity=nil;panel._classicAnimLast=nil;panel._classicAnimCycle=nil
    panel._classicModelStart=IsValid(NetricsaFrame) and math.max(RealTime(),NetricsaFrame._classicOpeningUntil or 0) or RealTime()
    local w,h=panel:GetWide(),panel:GetTall()
    if w<16 or h<16 then w,h=900,740 end
    C.FitCamera(panel,w,h)
end
function C.PlaceModel(panel,ent)
    if not panel._classicGeometry then return end
    local now=RealTime();local ang=ent:GetAngles();local scale=panel._classicScale
    local a,b,bl,bh
    if panel._classicStableAnchor then
        a,b=panel._classicBounds[1],panel._classicBounds[2]
    else
    -- Real animation/rotation is evaluated on EVERY rendered frame, not 30 Hz.
    -- Reuse a cached pose only when its input is genuinely unchanged, e.g.
    -- repeated paints or a static model at rest. Its bounds are origin-relative.
    local cyc=ent.GetCycle and ent:GetCycle() or 0
    local pa=panel._classicPoseAng
    local function angleDiff(x,y)return math.abs((x-y+180)%360-180) end
    local same=pa and panel._classicPoseCycle==cyc and angleDiff(ang.y,pa.y)<.00001
        and angleDiff(ang.p,pa.p)<.00001 and angleDiff(ang.r,pa.r)<.00001
    if not same or not panel._classicPose then
        a,b,bl,bh=safePose(ent,panel._classicGeometry)
        if a then
            panel._classicPose={a,b,bl,bh};panel._classicPoseAng=Angle(ang.p,ang.y,ang.r)
            panel._classicPoseCycle=cyc;panel._classicPoseAt=now
        end
    end
    if not a and panel._classicPose and (same or now-panel._classicPoseAt<.15) then
        -- A transient unavailable bone matrix must not snap the model to its
        -- unanimated bind pose, especially at the 359 -> 0 degree yaw wrap.
        a,b,bl,bh=panel._classicPose[1],panel._classicPose[2],panel._classicPose[3],panel._classicPose[4]
    end
    if not a then
        local fallback=panel._classicPoseFallback
        a,b=rotatedBounds(fallback[1],fallback[2],ang,scale)
        local body=panel._classicBodyFallback;if body then bl,bh=rotatedBounds(body[1],body[2],ang,scale) end
    end
    end -- stable NPCs need no per-frame mesh/bone bounds evaluation
    local s=b-a;local fit=panel._classicFitSize
    if panel._classicKind=='npc' and bl then s.z=math.max(.01,b.z-bl.z) end
    -- If animation/drag reveals an extent beyond our sampled envelope, enlarge safely, never
    -- shrink every frame (prevents camera pumping). Width/depth may interchange with yaw.
    local horizontal=math.max(s.x,s.y)
    if not panel._classicStableAnchor and (s.z>fit.z*1.12 or horizontal>math.sqrt(fit.x*fit.x+fit.y*fit.y)*1.12) then
        fit.z=math.max(fit.z,s.z);fit.x=math.max(fit.x,s.x);fit.y=math.max(fit.y,s.y)
        panel._classicCamW=nil
    end
    local w,h=panel:GetWide(),panel:GetTall()
    if w>16 and h>16 and (panel._classicCamW~=w or panel._classicCamH~=h) then C.FitCamera(panel,w,h) end
    local mid=(a+b)*.5
    local support=(panel._classicKind=="npc" and bl) or a
    local z=-support.z+(panel._classicHover or 0)
    local t=animated:GetBool() and math.Clamp((now-startAt(panel))/.5,0,1) or 1
    local ease=1-(1-t)^3
    -- Move the CAMERA, not just the subject. Original 3937-HU floor, actual
    -- posed model and projected shadow approach together in one 3D perspective.
    -- Initial view starts beyond the finite floor boundary, giving the source's
    -- distant narrow platform strip. DModelPanel calls LayoutEntity before Start3D.
    local final=panel._classicDistance
    local distant=math.max(final*3.7,4200)
    local d=final+(distant-final)*(1-ease)
    if panel._classicDollyD~=d then
        local focus,pitch=panel._classicCameraFocus,panel._classicCameraPitch
        panel:SetCamPos(Vector(d,0,focus+d*pitch))
        panel._classicDollyD=d
    end
    local anchor=panel._classicStableAnchor
    if anchor then
        local q=Vector(anchor.x,anchor.y,0);q:Rotate(ang)
        -- Animate the bones normally; never move the entire NPC up/down with the foot pose.
        mid=q;z=-anchor.z+(panel._classicHover or 0)
    end
    if panel._classicNativeWeaponAnchor then
        -- Rotate around a fixed model-local pivot instead of re-centering a changing world AABB.
        local q=Vector(panel._classicNativeWeaponAnchor.x,panel._classicNativeWeaponAnchor.y,panel._classicNativeWeaponAnchor.z)
        q:Rotate(ang);mid=q
    end
    ent:SetPos(Vector(-mid.x,-mid.y,z))
end


-- Serious Sam HD presentation. All HD-specific behavior is isolated behind this
-- style predicate: the earlier Classic and BFE implementation is unchanged.
local H={}
NetricsaHD=H
function H.IsActive()
    local id=C.StyleID()
    return id=='HD Beta' or (enabled:GetBool() and (id=='TFE-HD' or id=='TSE-HD' or id=='NE-HD' or id=='SSEE'))
end
local function hp(n)return math.max(1,math.floor(n*C.Scale()+.5))end
function H.IsBeta() return C.StyleID()=='HD Beta' end
function H.BetaNavigationColor(name,selected,hover)
    if selected or hover then return color_white end
    if name==L('tabs','statistics') then return Color(115,28,28) end
    return Color(211,211,211)
end
function H.BetaProgress(frame)
    if not IsValid(frame) then return 1 end
    if frame._classicOpening then return math.Clamp((frame._classicAnimProgress or 0)*.24,0,.24) end
    local p=frame._hdBetaDescription
    if IsValid(p) and p.BetaProgress then return .24+.76*p:BetaProgress() end
    return 1
end
function H.BetaLayoutBar(frame,bar)
    local w,h=frame:GetWide(),frame:GetTall()
    bar:SetPos(hp(14),h-hp(83));bar:SetSize(math.max(1,w-hp(28)),hp(75));bar:SetZPos(25)
end

local function hdPalette()
    local id=C.StyleID()
    if id=='TFE-HD' then return Color(92,235,77),Color(9,115,8),Color(8,27,5),Color(76,246,49) end
    if id=='NE-HD' then return Color(207,133,187),Color(105,43,88),Color(85,30,72),Color(238,135,222) end
    if id=='SSEE' then return Color(221,162,94),Color(49,62,76),Color(20,33,49),Color(237,180,118) end
    if id=='HD Beta' then return Color(219,219,219),Color(57,57,57),Color(19,19,19),Color(173,173,173) end
    return Color(145,188,207),Color(35,76,94),Color(37,65,101),Color(144,194,225)
end
-- Extended Encounter archive metadata. Actual observed max HP takes precedence.
function H.ExtendedHealth(class,data)
    data=data or {}
    local function valid(n) n=tonumber(n);return n and n>0 and n<math.huge and n==n and n or nil end
    local classes={[class]=true}
    for c in pairs(data.originalClasses or {}) do if type(c)=="string" then classes[c]=true end end
    local low,high
    for c in pairs(classes) do
        for _,ent in ipairs(ents.FindByClass(c)) do
            if IsValid(ent) and ent.GetMaxHealth and (c==class or not data.mdl or data.mdl=="" or string.lower(ent:GetModel() or "")==string.lower(data.mdl)) then
                local n=valid(ent:GetMaxHealth())
                if n then low=low and math.min(low,n) or n;high=high and math.max(high,n) or n end
            end
        end
    end
    if low then return low,high,false end
    local observed=valid(data.maxHealth)
    if observed then return observed,observed,false end
    for c in pairs(classes) do
        local stored=scripted_ents.GetStored(c)
        local def=stored and stored.t
        local n=def and valid(def.StartHealth)
        if n then low=low and math.min(low,n) or n;high=high and math.max(high,n) or n end
    end
    return low,high,true
end
function H.ExtendedDescription(desc,class,data)
    if not H.IsActive() or C.StyleID()~="SSEE" then return desc end
    local labels=({ru={"Здоровье","базовое","нет данных","* Значение может зависеть от сложности."},en={"Health","base","unknown","* Statistics may depend on difficulty."},fr={"Santé","base","inconnue","* Les statistiques peuvent dépendre de la difficulté."},de={"Gesundheit","Basiswert","unbekannt","* Werte können vom Schwierigkeitsgrad abhängen."}})[CurrentLang or "en"]
    labels=labels or {"Health","base","unknown","* Statistics may depend on difficulty."}
    -- Do not duplicate a pre-existing health value or rewrite the stored description.
    for line in tostring(desc):gmatch("[^\r\n]+")do
        local key=line:match("^%s*([^:]+):")
        if key and (key:lower()=="health" or key=="Здоровье" or key=="ЗДОРОВЬЕ" or key=="Santé" or key=="Gesundheit") then return desc end
    end
    local a,b,base=H.ExtendedHealth(class,data);local display=labels[3]
    local function fmt(v) return tostring(math.floor(v+.5)) end
    if a then display=fmt(a);if b and b~=a then display=display.."–"..fmt(b) end;if base then display=display.." ("..labels[2]..")" end end
    return tostring(desc):gsub("%s+$","").."\n\n-------------\n"..labels[1]..": "..display.."\n-------------\n\n"..labels[4]
end

local baseActive=C.IsActive
function C.IsActive()return H.IsActive() or baseActive() end
local baseFont=C.Font
function C.Font(kind)
    if H.IsActive() then return kind=='title' and 'NetricsaHDDisplay' or 'NetricsaHDText' end
    return baseFont(kind)
end
local hdGlowFonts={NetricsaHDText='NetricsaHDTextGlow',NetricsaHDDisplay='NetricsaHDDisplayGlow',NetricsaHDNav='NetricsaHDNavGlow'}
function H.DrawText(str,font,x,y,col,alignX,alignY)
    local glow=H.IsActive() and hdGlowFonts[font]
    if glow then
        local fg=hdPalette()
        local white=col.r>=225 and col.g>=225 and col.b>=225
        local alpha=(white and 195 or 85)*(col.a or 255)/255
        if H.IsBeta() and col.r>col.g*1.35 then fg=Color(146,34,34);alpha=65*(col.a or 255)/255 end
        draw.SimpleText(str,glow,x,y,Color(fg.r,fg.g,fg.b,alpha),alignX,alignY)
    end
    return draw.SimpleText(str,font,x,y,col,alignX,alignY)
end
local function hdFonts()
    surface.CreateFont('NetricsaHDText',{font='Myriad Pro SemiCond',size=hp(22),weight=400,extended=true,antialias=true})
    surface.CreateFont('NetricsaHDDisplay',{font='Myriad Pro Cond',size=hp(27),weight=700,extended=true,antialias=true})
    surface.CreateFont('NetricsaHDNav',{font='Myriad Pro Cond',size=hp(25),weight=700,extended=true,antialias=true})
    surface.CreateFont('NetricsaHDTextGlow',{font='Myriad Pro SemiCond',size=hp(22),weight=400,extended=true,antialias=true,blursize=hp(2)})
    surface.CreateFont('NetricsaHDDisplayGlow',{font='Myriad Pro Cond',size=hp(27),weight=700,extended=true,antialias=true,blursize=hp(3)})
    surface.CreateFont('NetricsaHDNavGlow',{font='Myriad Pro Cond',size=hp(25),weight=700,extended=true,antialias=true,blursize=hp(3)})
end
hdFonts();hook.Add('OnScreenSizeChanged','NetricsaHDFonts',hdFonts)
function H.Rects(w,h)
    local m,g=hp(14),hp(12)
    local top,foot=hp(70),hp(H.IsBeta() and 144 or 88)
    local cw,ch=math.max(1,w-2*m),math.max(1,h-top-foot)
    local left=math.floor((cw-g)/2)
    local nav=math.max(hp(130),math.min(hp(H.IsBeta() and 292 or (C.StyleID()=='SSEE' and 164 or 218)),math.floor(left*.35)))
    local row=hp(H.IsBeta() and 24 or 27)
    local th=math.min(9*row,math.floor(ch*.40))
    row=math.max(1,math.floor(th/9));th=row*9
    return {m=m,g=g,top=top,foot=foot,w=cw,h=ch,left=left,nav=nav,row=row,th=th}
end
local bNav,bRow,bTop,bWidth,bList=C.NavWidth,C.NavRow,C.TopHeight,C.PanelWidth,C.ListRow
function C.NavWidth()return H.IsActive() and H.Rects(ScrW(),ScrH()).nav or bNav()end
function C.NavRow()return H.IsActive() and H.Rects(ScrW(),ScrH()).row or bRow()end
function C.TopHeight()return H.IsActive() and H.Rects(ScrW(),ScrH()).th or bTop()end
function C.PanelWidth(p)return H.IsActive() and math.floor((p:GetWide()-hp(12))/2) or bWidth(p)end
function C.ListRow()return H.IsActive() and hp(26) or bList()end
local bTopPanel=C.TopPanel
function C.TopPanel(p)
    if not H.IsActive() then return bTopPanel(p) end
    p._hdList=true
    local parent=p:GetParent()
    if IsValid(parent) then parent._hdList=p end
    p:Dock(NODOCK);p:DockMargin(0,0,0,0)
    local r=H.Rects(ScrW(),ScrH());p:SetPos(r.nav+r.g,0);p:SetSize(r.left-r.nav-r.g,r.th);p:SetZPos(20)
end
local function fixed(p,x,y,w,h)
    if not IsValid(p) then return end
    p:Dock(NODOCK);p:DockMargin(0,0,0,0);p:SetPos(math.floor(x+.5),math.floor(y+.5));p:SetSize(math.max(1,math.floor(w+.5)),math.max(1,math.floor(h+.5)))
end
function H.LayoutTab(content,tabName)
    if not IsValid(content) or content._hdLayingOut then return end
    -- Direct refs are assigned at construction; Clear() may leave old panels pending deletion
    -- and GetChildren() ordering changes with Z/queue order in the real client.
    local list,bottom=content._hdList,content._hdBottom
    if not IsValid(list) or not IsValid(bottom) then return end
    local visual,text=bottom._hdVisual,bottom._hdText
    if not IsValid(visual) or not IsValid(text) then return end
    local r=H.Rects(ScrW(),ScrH())
    local w,h=content:GetWide(),content:GetTall();local left=math.floor((w-r.g)/2)
    content._hdLayingOut=true;content._hdList=list;content._hdBottom=bottom
    fixed(list,r.nav+r.g,0,left-r.nav-r.g,r.th);list:SetZPos(20)
    fixed(bottom,0,0,w,h);bottom:SetZPos(1);bottom.Paint=function()end
    fixed(visual,0,r.th+r.g,left,h-r.th-r.g)
    fixed(text,left+r.g,0,w-left-r.g,h)
    content._hdLayingOut=nil
end
function H.EnsureLayout(content)
    if not IsValid(content) then return end
    local list,bottom=content._hdList,content._hdBottom
    if not IsValid(list) or not IsValid(bottom) then return end
    local visual,text=bottom._hdVisual,bottom._hdText
    if not IsValid(visual) or not IsValid(text) then return end
    local r=H.Rects(ScrW(),ScrH());local w,h=content:GetWide(),content:GetTall()
    local left=math.floor((w-r.g)/2)
    local function matches(p,x,y,pw,ph)
        local px,py=p:GetPos()
        return px==x and py==y and p:GetWide()==pw and p:GetTall()==ph
    end
    -- VGUI docking can be deferred until after SwitchTab. Repair only if a real drift occurs.
    if not (matches(list,r.nav+r.g,0,left-r.nav-r.g,r.th)
        and matches(bottom,0,0,w,h)
        and matches(visual,0,r.th+r.g,left,h-r.th-r.g)
        and matches(text,left+r.g,0,w-left-r.g,h)) then
        H.LayoutTab(content,_G.NetricsaCurrentTab)
    end
end
function H.DrawImage(path,material,w,h)
    local pad=hp(6)
    surface.SetDrawColor(0,0,0,255);surface.DrawRect(0,0,w,h)
    if material and not material:IsError() and w>pad*2 and h>pad*2 then
        NetricsaStaticFrame.Draw(path,material,pad,pad,w-pad*2,h-pad*2)
    end
    local fg=hdPalette()
    local tfe=C.StyleID()=='TFE-HD';local strength=tfe and .92 or .58
    surface.SetDrawColor(fg.r*strength,fg.g*strength,fg.b*strength,tfe and 255 or 210);surface.DrawOutlinedRect(0,0,w,h,1)
end
local bClouds,bBox,bNavColor=C.Clouds,C.Box,C.NavColor
local function cloudLayer(w,h,col,alpha,scale,dx,dy)
    local m=mat('netricsa/hd/clouds.png');if m:IsError() then return end
    surface.SetMaterial(m);surface.SetDrawColor(col.r,col.g,col.b,alpha)
    local d=math.max(1,scale);surface.DrawTexturedRectUV(0,0,w,h,dx/d,dy/d,(dx+w)/d,(dy+h)/d)
end
function C.Clouds(w,h,frame)
    if not H.IsActive() then return bClouds(w,h,frame) end
    local _,_,fog=hdPalette();local dense=C.StyleID()=='NE-HD';local t=RealTime()
    surface.SetDrawColor(0,0,0,255);surface.DrawRect(0,0,w,h)
    if frame then return end
    local d=math.max(ScrH()*.67,w*.72)
    local tfe=C.StyleID()=='TFE-HD'
    cloudLayer(w,h,fog,dense and 215 or (tfe and 132 or 155),d,math.sin(t*.1)*30,math.sin(t*.13)*30)
    cloudLayer(w,h,fog,dense and 154 or (tfe and 85 or 110),d*.62,math.cos(t*.17)*40,math.sin(t*.12)*30)
end
local bDrawBoxBorder=C.DrawBoxBorder
function C.DrawBoxBorder(w,h)
    if not H.IsActive() then return bDrawBoxBorder(w,h) end
    local fg=hdPalette()
    local tfe=C.StyleID()=='TFE-HD';local strength=tfe and .92 or .58
    surface.SetDrawColor(fg.r*strength,fg.g*strength,fg.b*strength,tfe and 255 or 210);surface.DrawOutlinedRect(0,0,w,h,1)
end
function C.Box(w,h,isModel,skipBorder)
    if not H.IsActive() then return bBox(w,h,isModel,skipBorder) end
    local fg,panel,fog,floor=hdPalette()
    if H.IsBeta() and not isModel then
        surface.SetDrawColor(57,57,57,255);surface.DrawRect(0,0,w,h)
        surface.SetDrawColor(79,79,79,170);local step=hp(23)
        for x=0,w,step do surface.DrawLine(x,0,x,h) end
        for y=0,h,step do surface.DrawLine(0,y,w,y) end
        if not skipBorder then C.DrawBoxBorder(w,h) end;return
    end
    if isModel then C.Clouds(w,h,false) else
        surface.SetDrawColor(panel.r*.33,panel.g*.33,panel.b*.33,255);surface.DrawRect(0,0,w,h)
        local tfe=C.StyleID()=='TFE-HD'
        cloudLayer(w,h,panel,tfe and 70 or 45,math.max(w,h)*.8,0,0)
        local grid=mat('netricsa/hd/grid.png');if not grid:IsError() then
            local ssee=C.StyleID()=='SSEE';surface.SetMaterial(grid);surface.SetDrawColor(ssee and 96 or fg.r,ssee and 115 or fg.g,ssee and 136 or fg.b,ssee and 80 or (tfe and 32 or 44))
            local tile=hp(tfe and 24 or 32);surface.DrawTexturedRectUV(0,0,w,h,0,0,w/tile,h/tile)
        end
    end
    if not skipBorder then C.DrawBoxBorder(w,h) end
end
function C.NavColor(selected,hover)
    if not H.IsActive() then return bNavColor(selected,hover) end
    local fg=hdPalette();return (selected or hover) and color_white or fg
end
function H.ListColor(col,selected,hover)
    if C.StyleID()=='SSEE' and selected then return hdPalette() end
    if selected or hover then return color_white end
    local fg=hdPalette()
    if col.r==150 and col.g==150 and col.b==150 then return Color(fg.r*.55,fg.g*.55,fg.b*.55) end
    return fg
end
-- All metadata and descriptive prose are retained. The HD UI shows two columns
-- before the first prose section; overflow stays readable at narrower widths.
local function trimHD(s)return (s:gsub('^%s+',''):gsub('%s+$',''))end
function H.Wrap(text,width,font)
    surface.SetFont(font);local rows={};local row=''
    local function flush()rows[#rows+1]=row;row='' end
    for word in tostring(text):gmatch('%S+')do
        local nextText=row=='' and word or row..' '..word
        if surface.GetTextSize(nextText)<=width then row=nextText else
            if row~='' then flush()end
            for _,letter in ipairs(chars(word))do
                if row~='' and surface.GetTextSize(row..letter)>width then flush()end
                row=row..letter
            end
        end
    end
    if row~='' or #rows==0 then flush()end
    return rows
end
local sectionHD={}
for _,name in ipairs({'DESCRIPTION','Description','description','ОПИСАНИЕ','Описание','описание','BESCHREIBUNG','Beschreibung','beschreibung','TIPS','Tips','tips','СОВЕТЫ','Советы','советы','CONSEILS','Conseils','conseils','TIPPS','Tipps','tipps','NOTES','Notes','notes','ПРИМЕЧАНИЕ','ПРИМЕЧАНИЯ','Примечания','REMARKS','Remarks','REMARQUES','Remarques'})do sectionHD[name]=true end
function H.BuildLines(text,w,font)
    local rows={};local lines={};local prefix=true;local prevBlank=false
    text=tostring(text or ''):gsub('^\239\187\191',''):gsub('\r\n','\n'):gsub('\r','\n')
    for line in (text..'\n'):gmatch('(.-)\n')do lines[#lines+1]=line end
    local title=trimHD(lines[1] or '')
    for _,s in ipairs(H.Wrap(title,w,font))do rows[#rows+1]={text=s,heading=true}end
    rows[#rows+1]={text=''}
    surface.SetFont(font)
    for i=2,#lines do
        local line=trimHD(lines[i])
        if line=='' then
            if not prevBlank and #rows>0 and rows[#rows].text~='' then rows[#rows+1]={text=''}end
            prevBlank=true
        else
            local lhs,rhs=line:match('^([^:]+):%s*(.+)$')
            if lhs then lhs=trimHD(lhs);rhs=trimHD(rhs)end
            if prefix and lhs and rhs~='' and not sectionHD[lhs] and #chars(lhs)<=42 and not lhs:find('[%.!?]') then
                local label=lhs..':';local lw=math.min(w*.45,math.max(w*.30,surface.GetTextSize(label)+hp(10)));local a=H.Wrap(label,lw-hp(5),font);local b=H.Wrap(rhs,w-lw-hp(4),font)
                for j=1,math.max(#a,#b)do rows[#rows+1]={left=a[j] or '',right=b[j] or ''}end
            else
                prefix=false
                for _,s in ipairs(H.Wrap(line,w,font))do rows[#rows+1]={text=s}end
            end
            prevBlank=false
        end
    end
    return rows
end
local bDescription=C.CreateDescription
function C.CreateDescription(parent)
    if not H.IsActive() then return bDescription(parent)end
    local p=vgui.Create('DPanel',parent);p.Paint=function()end;p._classicDescription=true
    local scroll=vgui.Create('DScrollPanel',p);scroll:Dock(FILL);scroll:DockMargin(hp(14),hp(14),hp(15),hp(14));C.StyleScroll(scroll)
    local canvas=vgui.Create('DPanel',scroll);canvas:Dock(TOP);canvas:SetTall(1)
    p._full='';p._font=C.Font('text');p._color=hdPalette();p._start=0;p._revealEnabled=false
    local cachedW,cachedFont,rows,lh=nil,nil,{},hp(21)
    if H.IsBeta() and IsValid(_G.NetricsaFrame) then _G.NetricsaFrame._hdBetaDescription=p end
    function p:BetaProgress()
        if not self._revealEnabled or #rows<1 then return 1 end
        return math.Clamp((RealTime()-self._start)*24/math.max(1,#rows),0,1)
    end
    local function rebuild()
        local w=canvas:GetWide();if w<20 or cachedW==w and cachedFont==p._font then return end
        cachedW,cachedFont=w,p._font;surface.SetFont(p._font);local _,height=surface.GetTextSize('M');lh=math.max(hp(20),height+hp(2))
        rows=H.BuildLines(p._full,math.max(1,w-hp(4)),p._font);p._hdRows=rows;canvas:SetTall(math.max(1,#rows*lh+hp(2)))
    end
    function p:SetText(s)self._full=tostring(s or '');self._start=0;self._revealEnabled=false;cachedW=nil;scroll:GetVBar():SetScroll(0);rebuild();scroll:InvalidateLayout()end
    function p:SetFontInternal(font)if self._font~=font then self._font=font;cachedFont=nil;rebuild()end end
    function p:SetFGColor(c)self._color=(C.StyleID()=='SSEE' or H.IsBeta()) and hdPalette() or c end
    function p:SetVerticalScrollbarEnabled(_)end
    function p:InsertColorChange(r,g,b,a)self:SetFGColor(Color(r,g,b,a))end
    function p:AppendText(s)self:SetText(self._full..s)end
    function p:GotoTextStart()scroll:GetVBar():SetScroll(0)end
    function p:StartReveal(start,enable)self._start=start;self._revealEnabled=enable end
    canvas.Think=rebuild
    canvas.Paint=function(_,w,h)
        rebuild();local step=p._revealEnabled and math.floor((RealTime()-p._start)*24)+1 or math.huge
        if step<=0 then return end
        local first=math.max(1,math.floor(scroll:GetVBar():GetScroll()/lh)+1);local last=math.min(#rows,math.floor(step),first+math.ceil(scroll:GetTall()/lh)+2)
        for i=first,last do
            local row=rows[i];local y=(i-1)*lh;local c=(i==step and p._revealEnabled) and mixColor(p._color,color_white,.4) or p._color
            if row.left~=nil then
                H.DrawText(row.left,p._font,0,y,c,TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP);H.DrawText(row.right,p._font,w-hp(3),y,c,TEXT_ALIGN_RIGHT,TEXT_ALIGN_TOP)
            else H.DrawText(row.text or '',p._font,0,y,c,TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP)end
        end
    end
    canvas.OnMousePressed=function(_,code)
        if code~=MOUSE_RIGHT then return end
        local owner=_G.NetricsaFrame;if not IsValid(owner) or owner._classicOpening or owner._classicClosing then return end
        local menu=DermaMenu();C.OwnMenu(menu);local names={ru='Копировать описание',en='Copy description',fr='Copier la description',de='Beschreibung kopieren'};menu:AddOption(names[CurrentLang] or names.en,function()if IsValid(owner) and not owner._classicClosing then SetClipboardText(p._full)end end);menu:Open()
    end
    return p
end
-- Model/distance normalization is shared with the tested Classic geometry path;
-- HD uses its own native texture floor and a one-second dolly instead of BFE scan.
local bFit,bPlace,bBegin,bInstall,bAdvance=C.FitCamera,C.PlaceModel,C.BeginModel,C.InstallModel,C.AdvancePreview
function H.Dolly(final,elapsed,enable)
    local t=enable and math.Clamp(elapsed,0,1) or 1
    local ease=t*t*(3-2*t)
    return final*(1+4.0*(1-ease))
end
function C.FitCamera(panel,w,h)
    bFit(panel,w,h)
    if not H.IsActive() then return end
    panel._classicDollyD=nil
end
function C.BeginModel(panel,ent,class,sharedPreview)
    bBegin(panel,ent,class,sharedPreview)
    if H.IsActive() then
        panel._hdAnimFrame=nil;panel._hdFloorTile=nil
        if panel._classicKind=='npc' then
            panel.baseAngle=Angle(0,-30,0)
            if not panel.isDragging and not panel.userAngle then
                panel.currentAngle=panel.baseAngle;panel.targetAngle=panel.baseAngle
                ent:SetAngles(panel.baseAngle)
            end
        end
    end
end
function C.AdvancePreview(panel,ent,now)
    if H.IsActive() and FrameNumber then local f=FrameNumber();if panel._hdAnimFrame==f then return end;panel._hdAnimFrame=f end
    return bAdvance(panel,ent,now)
end
function C.PlaceModel(panel,ent)
    if not H.IsActive() then return bPlace(panel,ent) end
    if not panel._classicGeometry or not IsValid(ent) then return end
    bPlace(panel,ent)
    local d=H.Dolly(panel._classicDistance,RealTime()-startAt(panel),animated:GetBool())
    local focus,pitch=panel._classicCameraFocus,panel._classicCameraPitch
    panel:SetCamPos(Vector(d,0,focus+d*pitch));panel._classicDollyD=d
    -- Shared placement already anchors the entire NPC for the full animation.
end
function H.FloorTile(scale)return 28 end -- consistent grid density in the normalized preview space
local hdFloorMat
local function destroyFloor(panel)
    if panel._hdFloor then if panel._hdFloor.Destroy then panel._hdFloor:Destroy()end;panel._hdFloor=nil end
end
local function hdFloorMesh(panel)
    local tile=H.FloorTile(panel._classicScale)
    if panel._hdFloor and panel._hdFloorTile==tile then return panel._hdFloor end
    destroyFloor(panel);panel._hdFloorTile=tile
    if not hdFloorMat then hdFloorMat=Material('models/netricsa/hd/floor_native','noclamp smooth')end
    if hdFloorMat:IsError() then return end
    -- Build a small radial-fade mesh. Original alpha and mipmaps supply the grid;
    -- fading is spatial, so the floor and model approach under one camera.
    local size=520;local nodes={-size,-355,-220,-100,0,100,220,355,size}
    local function vertex(x,y)
        local dist=math.sqrt(x*x+y*y);local fade=math.Clamp((size-dist)/390,0,1)
        mesh.Position(Vector(x,y,.10));mesh.Normal(Vector(0,0,1));mesh.TexCoord(0,x/tile,y/tile);mesh.Color(255,255,255,math.floor(255*fade+.5));mesh.AdvanceVertex()
    end
    local m=Mesh(hdFloorMat);mesh.Begin(m,MATERIAL_TRIANGLES,(#nodes-1)^2*2)
    for i=1,#nodes-1 do for j=1,#nodes-1 do
        local x,y,xx,yy=nodes[i],nodes[j],nodes[i+1],nodes[j+1]
        vertex(x,y);vertex(xx,y);vertex(xx,yy);vertex(x,y);vertex(xx,yy);vertex(x,yy)
    end end
    mesh.End();panel._hdFloor=m;return m
end
function C.InstallModel(panel,kind)
    bInstall(panel,kind)
    if not H.IsActive() then return end
    local dense=C.StyleID()=='NE-HD'
    panel:SetAmbientLight(dense and Color(60,45,57) or Color(95,95,95));panel:SetDirectionalLight(BOX_TOP,dense and Color(190,165,184) or Color(255,244,218));panel:SetDirectionalLight(BOX_FRONT,dense and Color(157,133,151) or Color(228,230,240));panel.FarZ=7000
    if dense then
        local oldPaintOver=panel.PaintOver
        panel.PaintOver=function(self,w,h)
            if oldPaintOver then oldPaintOver(self,w,h)end
            local _,_,fog=hdPalette();cloudLayer(w,h,fog,26,math.max(w,h)*.75,math.sin(RealTime()*.1)*30,0)
        end
    end
    local oldRemove=panel.OnRemove;panel.OnRemove=function(self)destroyFloor(self);if oldRemove then oldRemove(self)end end
    panel.PreDrawModel=function(self,ent)
        if not self._classicBounds then return true end
        if animated:GetBool() and RealTime()<startAt(self) then return false end
        local ok,err=pcall(function()
            local _,_,_,tint=hdPalette();local m=hdFloorMesh(self)
            if m then
                -- The HD texture has native alpha; do not apply the dim Classic gamma conversion a second time.
                local strength=C.StyleID()=='SSEE' and .64 or (C.StyleID()=='TFE-HD' and .95 or .45)
                hdFloorMat:SetVector('$color',Vector(tint.r/255*strength,tint.g/255*strength,tint.b/255*strength))
                render.SetColorModulation(1,1,1);render.SetBlend(1);render.SetMaterial(hdFloorMat);m:Draw()
            end
        end)
        if not ok and not self._hdFloorError then self._hdFloorError=true;print('[NETRICSA HD] Floor:',err)end
        local c=self:GetColor();render.SetColorModulation(c.r/255,c.g/255,c.b/255);render.SetBlend(self:GetAlpha()/255*c.a/255)
        return true
    end
end
local bShell=C.ShellRects
function C.ShellRects(frame,nav,content)
    if not H.IsActive() then return bShell(frame,nav,content)end
    local r=H.Rects(frame:GetWide(),frame:GetTall());local e={}
    local function put(k,x,y,w,h,d,m)e[#e+1]={kind=k,x=x,y=y,w=w,h=h,delay=d or 0,model=m==true}end
    for i=1,9 do put('nav',r.m,r.top+(i-1)*r.row,r.nav,r.row-2,(9-i)*12)end
    put('list',r.m+r.nav+r.g,r.top,r.left-r.nav-r.g,r.th)
    put('image',r.m,r.top+r.th+r.g,r.left,r.h-r.th-r.g,0,true)
    put('text',r.m+r.left+r.g,r.top,r.w-r.left-r.g,r.h)
    return e
end
function H.LayoutFrame(frame,nav,content,exit)
    local w,h=ScrW(),ScrH();local r=H.Rects(w,h)
    frame:SetSize(w,h);fixed(nav,r.m,r.top,r.nav,r.th);nav:SetZPos(25)
    local children=nav:GetChildren();table.sort(children,function(a,b)return (a._bfeNavIndex or 0)<(b._bfeNavIndex or 0)end)
    for i,btn in ipairs(children)do
        fixed(btn,0,(i-1)*r.row,r.nav,r.row-2);btn:SetFont('NetricsaHDNav')
    end
    fixed(content,r.m,r.top,r.w,r.h);content:SetZPos(1);fixed(exit,w-hp(188),h-r.foot+hp(4),hp(170),hp(42));exit:SetZPos(25)
    H.LayoutTab(content,_G.NetricsaCurrentTab)
    frame._hdW,frame._hdH=w,h
end
function H.Header(w,h)
    local fg=hdPalette();local names={ru='ИНЕРТАН',en='NETRICSA',fr='NETRICSA',de='NETRICSA'}
    local title=names[CurrentLang] or 'NETRICSA';local x,y=hp(28),hp(22)
    H.DrawText(title,'NetricsaHDDisplay',x,y,color_white,TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP)
    if C.StyleID()=='NE-HD' or H.IsBeta() then
        local map=game.GetMap();local f=_G.NetricsaFrame
        if not IsValid(f) or f._hdMap~=map then
            local title=NetricsaData.LoadDescription(map);title=title and title:match('([^\n\r]+)') or map
            if IsValid(f) then f._hdMap=map;f._hdMapTitle=title end
        end
        H.DrawText(IsValid(f) and f._hdMapTitle or map,'NetricsaHDDisplay',w-hp(20),hp(18),fg,TEXT_ALIGN_RIGHT,TEXT_ALIGN_TOP)
    end
end
function H.ExitPaint(self,w,h)
    local fg=hdPalette();local names={ru='ВЫХОД',en=C.StyleID()=='NE-HD' and 'CONTINUE' or 'EXIT',fr='SORTIE',de='ENDE'}
    local c=self:IsHovered() and color_white or (H.IsBeta() and Color(115,28,28) or fg)
    H.DrawText(names[CurrentLang] or names.en,'NetricsaHDDisplay',w/2,h/2,c,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
end
local function collectEntries(p,result)
    if not IsValid(p) then return end
    if p._hdEntryKey or p._bfeEntryKey then result[#result+1]=p;return end
    for _,q in ipairs(p:GetChildren())do collectEntries(q,result)end
end
function H.ReadNext(content)
    if not IsValid(content) then return false end
    local entries={};collectEntries(content._hdList,entries)
    if #entries>0 then
        local chosen=0
        for i,p in ipairs(entries)do
            local key=p._hdEntryKey or tostring(p._bfeEntryKey):match('^[^:]+:(.*)$')
            if key==C.lastCard then chosen=i;break end
        end
        local nextEntry=entries[chosen%#entries+1]
        if #entries>1 or chosen==0 then if nextEntry.DoClick then nextEntry:DoClick();return true end end
    end
    for _,k in ipairs(tabs)do local name=L('tabs',k);if name~=_G.NetricsaCurrentTab and NetricsaData.GetUnreadCount(name)>0 then NetricsaTabs.SwitchTab(name);return true end end
    return false
end
local function footer(frame,key,title,click)
    local b=vgui.Create('DButton',frame);b:SetText('');b:SetZPos(25);b.DoClick=click
    b.Paint=function(self,w,h)
        local fg=hdPalette();local c=self:IsHovered() and color_white or (H.IsBeta() and key=='F2' and Color(115,28,28) or fg);local box=hp(34);local x=hp(10)
        surface.SetDrawColor(c.r,c.g,c.b,210);surface.DrawOutlinedRect(x,(h-box)/2,box,box,1)
        H.DrawText(key,'NetricsaHDDisplay',x+box/2,h/2,c,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
        H.DrawText(title,'NetricsaHDDisplay',x+box+hp(8),h/2,c,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
    end
    return b
end
local bStart=C.StartFrame
function C.StartFrame(frame,nav,content,exit)
    if not H.IsActive() then return bStart(frame,nav,content,exit)end
    H.LayoutFrame(frame,nav,content,exit);exit.Paint=H.ExitPaint
    local translations={ru={'СТАТИСТИКА','ЧИТАТЬ ДАЛЬШЕ'},en={'STATISTICS','READ NEXT'},fr={'STATISTIQUES','LIRE LA SUITE'},de={'STATISTIK','WEITER LESEN'}}
    local tr=translations[CurrentLang] or translations.en
    local function ready()return IsValid(frame) and not frame._classicOpening and not frame._classicClosing end
    local f2=footer(frame,'F2',tr[1],function()if ready()then surface.PlaySound('netricsa/button_ssm_press.wav');NetricsaTabs.SwitchTab(L('tabs','statistics'))end end)
    local f3=footer(frame,'F3',tr[2],function()if ready()then H.ReadNext(content)end end)
    frame._hdF2,frame._hdF3=f2,f3

    local betaBar
    if H.IsBeta() then
        betaBar=vgui.Create('DPanel',frame);betaBar:SetMouseInputEnabled(false);frame._hdBetaBar=betaBar
        betaBar.Paint=function(_,w,h)
            local p=H.BetaProgress(frame);local bh=hp(22)
            surface.SetDrawColor(105,105,105,255);surface.DrawOutlinedRect(0,0,w,bh,2)
            surface.SetDrawColor(18,18,18,255);surface.DrawRect(3,3,math.max(1,w-6),math.max(1,bh-6))
            surface.SetDrawColor(191,191,191,255);surface.DrawRect(3,3,math.max(0,(w-6)*p),math.max(1,bh-6))
            local names=({ru={'ЗАГРУЗКА...','ГОТОВО'},en={'LOADING...','READY'},fr={'CHARGEMENT...','PRÊT'},de={'LADEN...','BEREIT'}})[CurrentLang or 'en'] or {'LOADING...','READY'}
            H.DrawText(names[p<1 and 1 or 2],'NetricsaHDDisplay',w/2,hp(39),Color(218,218,218),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
        end
        H.BetaLayoutBar(frame,betaBar)
    end

    local function layoutFooter()
        local r=H.Rects(frame:GetWide(),frame:GetTall());local w,h=frame:GetWide(),frame:GetTall()
        fixed(f2,w*.27,h-r.foot+hp(4),math.min(w*.27,hp(310)),hp(42));fixed(f3,w*.59,h-r.foot+hp(4),math.min(w*.27,hp(360)),hp(42))
        if IsValid(betaBar) then H.BetaLayoutBar(frame,betaBar) end
    end
    layoutFooter();f2:SetVisible(false);f3:SetVisible(false)
    local oldThink=frame.Think
    frame.Think=function(self)
        if oldThink then oldThink(self)end
        if not IsValid(self)then return end
        local show=ready();f2:SetVisible(show);f3:SetVisible(show)
        if show and (self._hdW~=ScrW() or self._hdH~=ScrH()) then H.LayoutFrame(self,nav,content,exit);layoutFooter()
        elseif show then H.EnsureLayout(content) end
    end
    bStart(frame,nav,content,exit)
end

