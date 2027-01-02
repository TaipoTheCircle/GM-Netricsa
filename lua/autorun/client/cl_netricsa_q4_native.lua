if not CLIENT then return end
-- Quake 4 inspired field terminals for the GMod catalogue.
NetricsaQ4Native=NetricsaQ4Native or {}
local S=NetricsaQ4Native
-- Quake 4 inspired GM-NETRICSA catalogue, not an original Quake 4 PDA.
-- Reuses the existing author's local Q4 assets; no game source installed.
local themes={
 Q4M={suffix=20,title="MARINE / FIELD TERMINAL",accent=Color(164,203,87),muted=Color(188,207,159),base=Color(19,25,15),body=Color(11,17,10),edge=Color(75,102,47)},
 Q4S={suffix=21,title="STROGG / DATA NODE",accent=Color(255,152,65),muted=Color(227,177,123),base=Color(39,20,10),body=Color(23,12,9),edge=Color(142,73,29)},
 Q4CW={suffix=22,title="COLD WAR / TACTICAL NETWORK",accent=Color(104,179,254),muted=Color(170,204,234),base=Color(14,29,48),body=Color(8,18,32),edge=Color(49,97,149)}
}
local function getTheme()
 if STYLES then for k,t in pairs(themes)do if STYLES[k] and NetricsaStyle==STYLES[k] then return t end end end
end
function S.IsActive()return (not NetricsaOriginalInterfaceEnabled or NetricsaOriginalInterfaceEnabled()) and getTheme()~=nil end
local keys={"tactical","strategic","weapons","enemies","fractions","planets","statistics"}
local white=Color(238,243,227)
local theme=themes.Q4M
local muted,cyan,bg=theme.muted,theme.accent,theme.body
local m={}
local function mat(n)
 local path="netricsa/"..n.."_alt"..theme.suffix..".png"
 if not m[path]then m[path]=Material(path,"noclamp smooth")end
 return m[path]
end
local function tex(n,x,y,w,h,c,flip)
 surface.SetMaterial(mat(n));surface.SetDrawColor(c or Color(255,255,255))
 if flip then surface.DrawTexturedRectUV(x,y,w,h,flip[1],flip[2],flip[3],flip[4]) else surface.DrawTexturedRect(x,y,w,h) end
end
local function rect(x,y,w,h,c)surface.SetDrawColor(c);surface.DrawRect(x,y,w,h)end
local function box(x,y,w,h,s)
 rect(x,y,w,h,theme.body)
 surface.SetDrawColor(theme.edge);surface.DrawOutlinedRect(x,y,w,h,math.max(1,2*s))
 local a=math.min(16*s,h/2,w/2);local z=math.max(1,2*s)
 for _,cx in ipairs({x,x+w-a})do for _,cy in ipairs({y,y+h-z})do rect(cx,cy,a,z,cyan)end end
 if theme.suffix==21 then -- Strogg illuminated segmented rails
  for yy=y+12*s,y+h-10*s,20*s do rect(x,yy,3*s,8*s,cyan);rect(x+w-3*s,yy,3*s,8*s,cyan)end
 elseif theme.suffix==22 then rect(x+4*s,y+4*s,w-8*s,z,theme.edge) end
end
local function snd()end -- no replaced or fabricated sounds
local words={
 en={menu="NETRICSA",style="Styles",language="Language",exit="Exit",empty="No entries",search="Search...",level="LEVEL",objectives="MISSION OBJECTIVES",data="DATABASE",prev="Previous",next="Next",read="READ"},
 ru={menu="ИНЕРТАН",style="Стили",language="Язык",exit="Выход",empty="Нет записей",search="Поиск...",level="УРОВЕНЬ",objectives="ЗАДАЧИ",data="БАЗА ДАННЫХ",prev="Назад",next="Далее",read="ПРОЧИТАНО"},
 de={menu="NETRICSA",style="Stile",language="Sprache",exit="Ende",empty="Keine Eintraege",search="Suche...",level="LEVEL",objectives="MISSION",data="DATENBANK",prev="Zuruck",next="Weiter",read="GELESEN"},
 fr={menu="NETRICSA",style="Styles",language="Langue",exit="Quitter",empty="Aucune entree",search="Recherche...",level="NIVEAU",objectives="OBJECTIFS",data="BASE DE DONNEES",prev="Retour",next="Suivant",read="LU"}
}
local function tr(k)return (words[CurrentLang] or words.en)[k] or k end
local function fonts(s)
 for n,p in pairs({title=24,body=18,small=15,nav=16})do surface.CreateFont("Q4Native_"..n,{font="Tahoma",size=math.max(12,math.floor(p*s+.5)),weight=n=="title" and 700 or 500,extended=true,antialias=true})end
end
local X,Y=1,1
function S.LayoutScale(w,h)
 local x,y=w/1024,h/680
 return math.min(x,y),x,y
end
local function label(parent,text,x,y,w,h,font,s,align)
 local l=vgui.Create("DLabel",parent);l:SetPos(x*X,y*Y);l:SetSize(w*X,h*Y);l:SetText(text);l:SetFont("Q4Native_"..font);l:SetTextColor(white);l:SetWrap(true);l:SetContentAlignment(align or 5);l:SetMouseInputEnabled(false);return l
end
local function panel(parent,x,y,w,h,s,skin)
 local p=vgui.Create("DPanel",parent);p:SetPos(x*X,y*Y);p:SetSize(w*X,h*Y);p.Paint=function(self,a,b)if skin then box(0,0,a,b,s)end end;return p
end
local function button(parent,text,x,y,w,h,s,fn,active)
 local b=vgui.Create("DButton",parent);b:SetText("");b:SetPos(x*X,y*Y);b:SetSize(w*X,h*Y)
 local l=label(b,text,4,0,w-8,h,"nav",s,5)
 b.Paint=function(self,a,c)
  local selected=active and active()
  if selected or self:IsHovered() then draw.RoundedBox(4*s,0,0,a,c,Color(cyan.r,cyan.g,cyan.b,selected and 55 or 25));surface.SetDrawColor(cyan);surface.DrawRect(0,c-2*s,a,2*s) end
  l:SetTextColor(selected and white or self:IsHovered() and white or muted)
 end
 b.OnCursorEntered=function()snd("move1")end
 b.DoClick=function()snd("select2");fn()end
 return b
end
local function rich(parent,x,y,w,h,s)
 local p=vgui.Create("RichText",parent);p:SetPos(x*X,y*Y);p:SetSize(w*X,h*Y);p:SetVerticalScrollbarEnabled(true)
 p.PerformLayout=function(self) self:SetFontInternal("Q4Native_body");self:SetFGColor(white) end
 if p.SetPaintBackgroundEnabled then p:SetPaintBackgroundEnabled(false)end
 return p
end
local function rows(kind)
 local d=NetricsaData or {};local source={}
 if kind=="enemies" then source=d.ENEMIES or {}
 elseif kind=="weapons" then source=d.WEAPONS or {}
 elseif kind=="strategic" then source=d.SAVED_MAPS or {};if next(source)==nil then source={[game.GetMap()]=true} end
 else local pattern=kind=="fractions" and "ssfrac_*.lua" or kind=="planets" and "ss_planet_*.lua"
  if pattern then for _,f in ipairs(file.Find("lua/netricsa/descriptions/"..(CurrentLang or "en").."/"..pattern,"GAME") or {})do source[string.StripExtension(f)]=true end end
 end
 local out={}
 for class,data in pairs(source)do if type(class)=="string" then out[#out+1]={class=class,data=type(data)=="table" and data or {},name=d.GetEnemyDisplayName(class) or class}end end
 table.sort(out,function(a,b)if a.name==b.name then return a.class<b.class end return a.name<b.name end);return out
end
S.Rows=rows
local function stats()
 local found,total=stats_secrets or 0,stats_secrets_total or 0
 local a,b=hook.Run("Netricsa_MapSecrets");if isnumber(a) and isnumber(b) and b>=0 then total=math.floor(b);found=math.Clamp(math.floor(a),0,total)end
 local t=stats_startTime and stats_startTime>0 and math.max(0,CurTime()-stats_startTime) or 0
 return string.format("%s: %d\n\n%s: %d / %d\n\n%s: %d / %d\n\n%s: %s",L("ui","score"),NetricsaData.GetTotalScore() or 0,L("ui","kills"),stats_kills or 0,stats_maxEnemies or math.max(stats_totalEnemies or 0,stats_kills or 0),L("ui","secrets"),found,total,L("ui","game_time"),string.ToMinutesSeconds(t))
end
local upper="АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯ"
local lowerchars="абвгдеёжзийклмнопрстуфхцчшщъыьэюя"
local fold={};local j=1;for c in upper:gmatch("[^\128-\191][\128-\191]*")do fold[c]=lowerchars:sub(j,j+1);j=j+2 end
local function lower(x)return (string.lower(x):gsub("[^\128-\191][\128-\191]*",function(c)return fold[c] or c end))end
S.Lower=lower
-- Perspective framing for the wide preview. A model rotates about its
-- local origin, so use a conservative horizontal cylinder and a vertical
-- centre. Fit the full cylinder at every yaw, using Source's horizontal FOV.
function S.FitDistance(rx,rz,w,h,fov)
 local tx=math.tan(math.rad(fov)*.5)
 local ty=tx/math.max(.01,w/math.max(1,h))
 return rx+math.max(rx/math.max(.001,tx),rz/math.max(.001,ty))/.82
end
function S.FitPreview(ent,p)
 if not IsValid(ent) then return end
 ent:SetModelScale(1,0)
 local mn,mx=ent:GetRenderBounds()
 if ent.GetModelRenderBounds then
  local lo,hi=ent:GetModelRenderBounds()
  if lo and hi then mn=Vector(math.min(mn.x,lo.x),math.min(mn.y,lo.y),math.min(mn.z,lo.z));mx=Vector(math.max(mx.x,hi.x),math.max(mx.y,hi.y),math.max(mx.z,hi.z)) end
 end
 local ex=math.max(math.abs(mn.x),math.abs(mx.x));local ey=math.max(math.abs(mn.y),math.abs(mx.y))
 local h=math.max(1,mx.z-mn.z);local extent=math.max(1,2*ex,2*ey,h)
 local scale=math.Clamp(120/extent,.005,3)
 ent:SetModelScale(scale,0)
 local radius=math.max(1,math.sqrt(ex*ex+ey*ey)*scale)
 local rz=math.max(1,h*.5*scale)
 local fov=40;local distance=S.FitDistance(radius*1.07,rz*1.07,p:GetWide(),p:GetTall(),fov)
 local focus=Vector(0,0,(mn.z+mx.z)*.5*scale)
 p:SetFOV(fov);p:SetLookAt(focus);p:SetCamPos(focus+Vector(distance,0,0))
end
function S.BuildTab(content,tab)
 local kind
 for _,k in ipairs(keys)do if L("tabs",k)==tab then kind=k;break end end
 if not kind then return false end
 local s=content._q4Scale or 1;content._q4Prev=nil;content._q4Next=nil
 label(content,tab,8,0,940,32,"title",s,4)
 if kind=="tactical" or kind=="statistics" then
  panel(content,0,36,490,402,s,true)
  local body=rich(content,18,53,454,364,s)
  body:SetText(kind=="statistics" and stats() or NetricsaData.LoadDescription("infonetricsa") or "")
  if kind=="statistics" then RunConsoleCommand("netricsa_check");body.Think=function(self)if (self._refresh or 0)<RealTime() then self._refresh=RealTime()+1;local a=stats();if self._last~=a then self._last=a;self:SetText(a)end end end end
  local p=panel(content,514,36,434,402,s,true)
  p.Paint=function(self,w,h)box(0,0,w,h,s);tex("bg_netricsa",w*.53,h*.17,w*.42,w*.42,Color(255,255,255,36))end
  label(p,kind=="tactical" and tr("objectives") or L("tabs","statistics"),10,10,414,32,"nav",s)
  label(p,tr("level").."\n"..game.GetMap(),22,64,390,75,"body",s,4)
  if kind=="tactical" then
   local rt=rich(p,22,145,390,230,s);rt:SetText(NetricsaData.LoadDescription(game.GetMap()) or "")
  else label(p,tr("read"),22,155,390,50,"small",s,4) end
  return true
 end
 local entries=rows(kind)
 panel(content,0,36,356,168,s,true)
 local search=vgui.Create("DTextEntry",content);search:SetPos(10*X,44*Y);search:SetSize(336*X,27*Y);search:SetFont("Q4Native_small");search:SetTextColor(white);search:SetDrawBackground(false);search:SetPlaceholderText(tr("search"));search:SetUpdateOnType(true)
 local list=vgui.Create("DScrollPanel",content);list:SetPos(10*X,75*Y);list:SetSize(336*X,118*Y)
 local bar=list:GetVBar();bar:SetWide(math.max(8,10*s));bar.Paint=function(self,w,h)surface.SetDrawColor(theme.edge);surface.DrawRect(0,0,w,h)end
 bar.btnGrip.Paint=function(self,w,h)draw.RoundedBox(2,0,0,w,h,cyan)end
 if IsValid(bar.btnUp)then bar.btnUp.Paint=function()end end;if IsValid(bar.btnDown)then bar.btnDown.Paint=function()end end
 local art=panel(content,0,216,356,222,s,true)
 art.Paint=function(self,w,h)box(0,0,w,h,s);tex("model_bg",2*s,2*s,w-4*s,h-4*s,Color(255,255,255,115))end
 local model=vgui.Create("DModelPanel",art);model:SetPos(8*X,5*Y);model:SetSize(340*X,211*Y);model:SetFOV(40);model:SetMouseInputEnabled(false);model:SetVisible(false)
 model.LayoutEntity=function(self,ent)ent:SetAngles(Angle(0,RealTime()*20%360,0));NetricsaUIPause.Animate(self)end
 if NetricsaNPCWeaponPreview then NetricsaNPCWeaponPreview.Install(model)end
 local photo=panel(art,10,8,336,206,s)
 photo.Paint=function(self,w,h)
  if not self.img or self.img:IsError()then return end
  local a,b=self.img:Width(),self.img:Height();local k=math.min(w/math.max(a,1),h/math.max(b,1))
  surface.SetMaterial(self.img);surface.SetDrawColor(255,255,255);surface.DrawTexturedRect((w-a*k)/2,(h-b*k)/2,a*k,b*k)
 end
 local details=panel(content,376,36,572,402,s,true)
 local title=label(details,"",14,8,544,42,"title",s,4)
 local body=rich(details,16,56,540,332,s)
 local index=label(content,"",5,440,351,24,"small",s)
 local selected,current=nil,1
 local statuses=NetricsaData.READ_STATUS;local statusKey=kind=="strategic" and "maps" or kind;statuses[statusKey]=statuses[statusKey] or {}
 local function select(i)
  if not entries[i]then return end
  current=i;local row=entries[i];selected=row.class
  local field=({enemies="CurrentEnemy",weapons="CurrentWeapon",strategic="CurrentMap",fractions="CurrentFaction",planets="CurrentPlanet"})[kind]
  if field then content[field]=row.class end
  if NetricsaClassic and NetricsaClassic.Record then NetricsaClassic.Record(kind,row.class)end
  statuses[statusKey][row.class]=true;NetricsaData.SaveProgress()
  title:SetText(row.name)
  local text=(NetricsaData.LoadDescription(row.class) or ""):gsub("\r\n","\n")
  local first,rest=text:match("^([^\n]*)\n(.*)$");if first and string.Trim(first)==string.Trim(row.name)then text=rest:gsub("^%s+","")end
  body:SetText(text);body:GotoTextStart();photo.img=nil;model:SetVisible(false)
  if NetricsaNPCWeaponPreview and NetricsaNPCWeaponPreview.Clear then NetricsaNPCWeaponPreview.Clear(model)end
  if NetricsaPreviewPose and NetricsaPreviewPose.ClearPanel then NetricsaPreviewPose.ClearPanel(model)end
  if kind=="enemies" or kind=="weapons" then
   local md
   if kind=="weapons"then md=NetricsaData.WeaponPreviewModel(row.class,row.data.mdl)else md=row.data.mdl;if RF2ResolvePaintedPreview then md=RF2ResolvePaintedPreview(row.class,md)end end
   if md and util.IsValidModel(md)then
    model:SetModel(md);local ent=model:GetEntity()
    if IsValid(ent)then
     ent:SetSkin(row.data.skin or 0);for j,bg in ipairs(row.data.bodygroups or {})do ent:SetBodygroup(j-1,bg)end

     local pose=false;if kind=="enemies" and NetricsaPreviewPose then pose=NetricsaPreviewPose.ApplyPanel(model,ent,row.class,.23)end
     if not pose then for _,n in ipairs({"walk","Walk","run","Run","idle","Idle"})do local seq=ent:LookupSequence(n);if seq and seq>=0 then ent:ResetSequence(seq);break end end end
     if kind=="enemies" and pose and NetricsaNPCWeaponPreview then NetricsaNPCWeaponPreview.Refresh(model,ent,row.class)end
     S.FitPreview(ent,model)
     model:SetVisible(true)
    end
   end
   if not model:IsVisible()then photo.img=Material("entities/"..row.class..".png","noclamp smooth")end
  else local path=kind=="strategic" and "levels/"..row.class..".png" or kind=="planets" and NetricsaPlanetFrame.Path(row.class) or "ssfractions/"..row.class..".png";if path then photo.img=Material(path,"noclamp smooth")end end
  index:SetText(i.." / "..#entries)
 end
 local function rebuild()
  list:Clear();local q=lower(search:GetValue() or "")
  for i,row in ipairs(entries)do
   if q=="" or string.find(lower(row.name),q,1,true)or string.find(lower(row.class),q,1,true)then
    local b=vgui.Create("DButton",list);list:AddItem(b);b:Dock(TOP);b:SetTall(36*Y);b:SetText("")
    local l=label(b,row.name,7,0,305,36,"small",s,4)
    b.Paint=function(self,w,h)
     if row.class==selected or self:IsHovered()then draw.RoundedBox(2,0,0,w,h,Color(cyan.r,cyan.g,cyan.b,row.class==selected and 65 or 32))end
     if not statuses[statusKey][row.class]then draw.SimpleText("!","Q4Native_nav",w-8*s,h/2,cyan,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)end
     l:SetWide(w-18*s);l:SetTextColor(row.class==selected and white or muted)
    end
    b.DoClick=function()snd("select2");select(i)end
   end
  end
 end
 search.OnValueChange=rebuild
 local wanted=NetricsaClassic and NetricsaClassic.Take and NetricsaClassic.Take(kind)
 if not wanted and kind=="strategic"then wanted=game.GetMap()end
 local first=1;for i,row in ipairs(entries)do if row.class==wanted then first=i;break end end
 if #entries>0 then select(first)else title:SetText(tr("empty"))end
 rebuild()
 content._q4Prev=function()if #entries>0 then select((current-2)%#entries+1)end end
 content._q4Next=function()if #entries>0 then select(current%#entries+1)end end
 return true
end
function S.BuildFrame(frame,change)
 hook.Remove("Think","NetricsaHotkeys")
 theme=getTheme() or themes.Q4M;muted=theme.muted;cyan=theme.accent;bg=theme.body
 local w,h=frame:GetWide(),frame:GetTall()
 local s,xscale,yscale=S.LayoutScale(w,h);X,Y=xscale,yscale
 fonts(s);frame:SetDeleteOnClose(true);frame:SetCursor("arrow")
 local base=panel(frame,0,0,1024,680,s)
 base.Paint=function(self,a,b)
  rect(0,0,a,b,theme.base)
  surface.SetDrawColor(theme.edge);surface.DrawOutlinedRect(0,0,a,b,math.max(2,5*s))
  surface.SetDrawColor(cyan);surface.DrawOutlinedRect(8*s,8*s,a-16*s,b-16*s,math.max(1,s))
  box(22*X,22*Y,980*X,82*Y,s)
  tex("bg_netricsa",30*X,28*Y,70*s,70*s)
  draw.SimpleText("NETRICSA // "..theme.title,"Q4Native_title",116*X,42*Y,white,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
  draw.SimpleText("QUAKE 4   |   V2.01","Q4Native_small",116*X,77*Y,muted,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
  tex("up_bg",24*X,94*Y,976*X,14*Y,Color(255,255,255,150))
  rect(a-154*s,70*Y,116*s,3*s,theme.edge)
  local n=theme.suffix==21 and 6 or 4
  for i=0,n-1 do rect(a-(154-i*18)*s,70*Y,11*s,3*s,cyan)end
  box(24*X,149*Y,976*X,477*Y,s)
  rect(24*X,632*Y,976*X,1*s,cyan)
  if theme.suffix==21 then for y=160,620,24 do rect(11*X,y*Y,6*s,12*Y,theme.edge);rect(1007*X,y*Y,6*s,12*Y,theme.edge)end end
 end
 frame.Paint=function(self,a,b)surface.SetDrawColor(0,0,0,255);surface.DrawRect(0,0,a,b)end
 local content=panel(base,38,157,948,466,s);content._q4Scale=s
 local nav=948/#keys
 for i,k in ipairs(keys)do
  button(base,L("tabs",k),38+(i-1)*nav,108,nav-2,35,s,function()content._q4Prev=nil;content._q4Next=nil;NetricsaTabs.SwitchTab(L("tabs",k))end,function()return _G.NetricsaCurrentTab==L("tabs",k)end)
 end
 local function options(which)local menu=DermaMenu()
  if which=="style"then for name in SortedPairs(STYLES)do menu:AddOption(name,function()change("style",name)end)end
  else for _,code in ipairs({"en","ru","fr","de"})do menu:AddOption(code:upper(),function()change("language",code)end)end end
  menu:Open()
 end
 button(base,tr("style"),38,638,126,29,s,function()options("style")end)
 button(base,tr("language"),168,638,126,29,s,function()options("language")end)
 button(base,"<",430,638,52,29,s,function()if content._q4Prev then content._q4Prev()end end)
 button(base,">",542,638,52,29,s,function()if content._q4Next then content._q4Next()end end)
 button(base,tr("exit"),856,638,130,29,s,function()frame:Close()end)
 for _,p in ipairs(base:GetChildren())do if p~=content then p:MoveToFront()end end
 local nativeClose=frame.Close;frame._codexNativeClose=true
 frame.Close=function(self)if not self._q4Closed then self._q4Closed=true;hook.Run("OnNetricsaClosed")end;nativeClose(self)end
 local pressed={}
 NetricsaUIPause.AddThink("NetricsaQ4NativeKeys",function()
  if not IsValid(frame) or not frame:IsVisible()or not S.IsActive()then hook.Remove("Think","NetricsaQ4NativeKeys");return end
  local function key(k,fn)local down=input.IsKeyDown(k);if down and not pressed[k] and not gui.IsGameUIVisible()and not gui.IsConsoleVisible()then fn()end;pressed[k]=down end
  key(KEY_ESCAPE,function()frame:Close()end)
  key(KEY_F2,function()NetricsaTabs.SwitchTab(L("tabs","statistics"))end)
 end)
 return content
end
