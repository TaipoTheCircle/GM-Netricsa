if not CLIENT then return end
-- Adapted archival interfaces based on native GoldSrc HUD and Source Combine display assets.
NetricsaHLNative=NetricsaHLNative or {}
local S=NetricsaHLNative
local profiles={
 HL={title="H.E.V. / NETRICSA",subtitle="HAZARDOUS ENVIRONMENT SUIT",tag="H.E.V. • DATA LINK",accent={255,174,35},text={255,221,154},muted={205,150,63},background={24,15,4},pane={41,27,8},style="hl",font="Tahoma"},
 OPFOR={title="H.E.C.U. / NETRICSA",subtitle="FIELD INTELLIGENCE TERMINAL",tag="H.E.C.U. • CLASSIFIED",accent={178,222,119},text={231,244,196},muted={150,181,107},background={15,22,12},pane={28,39,22},style="opfor",font="Tahoma"},
 Combine={title="OVERWATCH / NETRICSA",subtitle="CIVIL PROTECTION • DATA NETWORK",tag="UNIVERSAL UNION • NODE 02",accent={94,209,236},text={208,244,249},muted={122,180,192},background={5,20,28},pane={13,36,48},style="combine",font="Trebuchet MS"}
}
local function profile()
 if not STYLES then return profiles.HL end
 for k,p in pairs(profiles) do if NetricsaStyle==STYLES[k] then return p end end
 return profiles.HL
end
function S.IsActive()
 if NetricsaOriginalInterfaceEnabled and not NetricsaOriginalInterfaceEnabled() then return false end
 if not STYLES then return false end
 for k,_ in pairs(profiles) do if STYLES[k] and NetricsaStyle==STYLES[k] then return true end end
 return false
end
local keys={"tactical","strategic","weapons","enemies","fractions","planets","statistics"}
local P,white,muted,cyan,bg
local function color(t,a)return Color(t[1],t[2],t[3],a or 255)end
local function setProfile()
 P=profile();white=color(P.text);muted=color(P.muted);cyan=color(P.accent);bg=color(P.pane,236)
end
setProfile()
local m={}
local function mat(n)
 if not m[n] then m[n]=Material("netricsa/hl_native/"..n..((n=="combine_display" or n=="combine_console") and "" or ".png"),"noclamp smooth") end
 return m[n]
end
local function tex(n,x,y,w,h,c)
 local t=mat(n);if t:IsError()then return end
 surface.SetMaterial(t);surface.SetDrawColor(c or Color(255,255,255));surface.DrawTexturedRect(x,y,w,h)
end
local function rect(x,y,w,h,c) surface.SetDrawColor(c);surface.DrawRect(x,y,w,h)end
local function line(x,y,x2,y2,c) surface.SetDrawColor(c);surface.DrawLine(x,y,x2,y2)end
local function box(x,y,w,h,s)
 rect(x,y,w,h,bg)
 if P.style=="hl" then
  rect(x,y,3*s,h,cyan);rect(x+3*s,y,w-3*s,2*s,color(P.accent,130))
  rect(x+5*s,y+h-1*s,w-5*s,1*s,color(P.accent,100))
 elseif P.style=="opfor" then
  surface.SetDrawColor(color(P.accent,110));surface.DrawOutlinedRect(x,y,w,h)
  rect(x,y,w,3*s,color(P.accent,160));rect(x+4*s,y+h-6*s,14*s,2*s,cyan);rect(x+w-18*s,y+h-6*s,14*s,2*s,cyan)
  for i=1,3 do rect(x+w-(i*6+2)*s,y+6*s,3*s,3*s,color(P.accent,130)) end
 else
  local z=12*s;local c=color(P.accent,150)
  line(x+z,y,x+w-z,y,c);line(x+w-z,y,x+w,y+z,c);line(x+w,y+z,x+w,y+h-z,c);line(x+w,y+h-z,x+w-z,y+h,c);line(x+w-z,y+h,x+z,y+h,c);line(x+z,y+h,x,y+h-z,c);line(x,y+h-z,x,y+z,c);line(x,y+z,x+z,y,c)
  rect(x+z,y+3*s,math.min(w-2*z,46*s),2*s,cyan);rect(x+w-z-35*s,y+h-5*s,35*s,2*s,cyan)
 end
end
local function snd(n)
 if P.style=="combine" then surface.PlaySound(n=="select2" and "buttons/button14.wav" or "buttons/lightswitch2.wav")
 elseif n=="select2" then surface.PlaySound("buttons/button9.wav") end
end
local words={
 en={menu="NETRICSA",style="Styles",language="Language",exit="Exit",empty="No entries",search="Search...",level="LEVEL",objectives="MISSION OBJECTIVES",data="DATABASE",prev="Previous",next="Next",read="READ"},
 ru={menu="ИНЕРТАН",style="Стили",language="Язык",exit="Выход",empty="Нет записей",search="Поиск...",level="УРОВЕНЬ",objectives="ЗАДАЧИ",data="БАЗА ДАННЫХ",prev="Назад",next="Далее",read="ПРОЧИТАНО"},
 de={menu="NETRICSA",style="Stile",language="Sprache",exit="Ende",empty="Keine Eintraege",search="Suche...",level="LEVEL",objectives="MISSION",data="DATENBANK",prev="Zuruck",next="Weiter",read="GELESEN"},
 fr={menu="NETRICSA",style="Styles",language="Langue",exit="Quitter",empty="Aucune entree",search="Recherche...",level="NIVEAU",objectives="OBJECTIFS",data="BASE DE DONNEES",prev="Retour",next="Suivant",read="LU"}
}
local function tr(k)return (words[CurrentLang] or words.en)[k] or k end
local function fonts(s)
 for n,p in pairs({title=24,body=18,small=15,nav=16})do surface.CreateFont("HLNative_"..n,{font=P.font,size=math.max(12,math.floor(p*s+.5)),weight=n=="title" and 700 or 500,extended=true,antialias=true})end
end
local X,Y=1,1
function S.LayoutScale(w,h)
 local x,y=w/1024,h/680
 return math.min(x,y),x,y
end
local function label(parent,text,x,y,w,h,font,s,align)
 local l=vgui.Create("DLabel",parent);l:SetPos(x*X,y*Y);l:SetSize(w*X,h*Y);l:SetText(text);l:SetFont("HLNative_"..font);l:SetTextColor(white);l:SetWrap(true);l:SetContentAlignment(align or 5);l:SetMouseInputEnabled(false);return l
end
local function panel(parent,x,y,w,h,s,skin)
 local p=vgui.Create("DPanel",parent);p:SetPos(x*X,y*Y);p:SetSize(w*X,h*Y);p.Paint=function(self,a,b)if skin then box(0,0,a,b,s)end end;return p
end
local function button(parent,text,x,y,w,h,s,fn,active)
 local b=vgui.Create("DButton",parent);b:SetText("");b:SetPos(x*X,y*Y);b:SetSize(w*X,h*Y)
 local l=label(b,text,4,0,w-8,h,"nav",s,5)
 b.Paint=function(self,a,c)
  local selected=active and active()
  if selected or self:IsHovered() then draw.RoundedBox(4*s,0,0,a,c,color(P.accent,selected and 76 or 36));surface.SetDrawColor(cyan);surface.DrawRect(0,c-2*s,a,2*s) end
  l:SetTextColor(selected and white or self:IsHovered() and white or muted)
 end
 b.OnCursorEntered=function()snd("move1")end
 b.DoClick=function()snd("select2");fn()end
 return b
end
local function rich(parent,x,y,w,h,s)
 local p=vgui.Create("RichText",parent);p:SetPos(x*X,y*Y);p:SetSize(w*X,h*Y);p:SetVerticalScrollbarEnabled(true)
 p.PerformLayout=function(self) self:SetFontInternal("HLNative_body");self:SetFGColor(white) end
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
 local s=content._hlScale or 1;content._hlPrev=nil;content._hlNext=nil
 label(content,tab,0,0,948,32,"title",s,4)
 if kind=="tactical" or kind=="statistics" then
  panel(content,0,36,490,402,s,true)
  local body=rich(content,18,53,454,364,s)
  body:SetText(kind=="statistics" and stats() or NetricsaData.LoadDescription("infonetricsa") or "")
  if kind=="statistics" then RunConsoleCommand("netricsa_check");body.Think=function(self)if (self._refresh or 0)<RealTime() then self._refresh=RealTime()+1;local a=stats();if self._last~=a then self._last=a;self:SetText(a)end end end end
  local p=panel(content,514,36,434,402,s,true)
  p.Paint=function(self,w,h)box(0,0,w,h,s);if P.style=="combine" then tex("combine_console",w*.45,h*.25,w*.52,h*.64,Color(255,255,255,45)) else tex(P.style=="hl" and "hazard" or "opfor",w*.55,h*.28,w*.37,w*.37,color(P.accent,43)) end end
  label(p,kind=="tactical" and tr("objectives") or L("tabs","statistics"),10,10,414,32,"nav",s)
  label(p,tr("level").."\n"..game.GetMap(),22,64,390,75,"body",s,4)
  if kind=="tactical" then
   local rt=rich(p,22,145,390,230,s);rt:SetText(NetricsaData.LoadDescription(game.GetMap()) or "")
  else label(p,tr("read"),22,155,390,50,"small",s,4) end
  return true
 end
 local entries=rows(kind)
 -- Distinct information architecture: HEV standard archive, HECU dossier with a full-height
 -- index and tall target photo, Overwatch mirrored surveillance panel.
 local lx,lw,lh,ax,ay,aw,ah,dx,dw=0,356,200,0,247,356,191,376,572
 if P.style=="opfor"then lx,lw,lh,ax,ay,aw,ah,dx,dw=0,257,402,708,36,240,402,269,427
 elseif P.style=="combine"then lx,lw,lh,ax,ay,aw,ah,dx,dw=592,356,200,592,247,356,191,0,572 end
 panel(content,lx,36,lw,lh,s,true)
 local search=vgui.Create("DTextEntry",content);search:SetPos((lx+10)*X,44*Y);search:SetSize((lw-20)*X,27*Y);search:SetFont("HLNative_small");search:SetTextColor(white);search:SetDrawBackground(false);search:SetPlaceholderText(tr("search"));search:SetUpdateOnType(true)
 local list=vgui.Create("DScrollPanel",content);list:SetPos((lx+10)*X,75*Y);list:SetSize((lw-20)*X,(lh-50)*Y)
 local bar=list:GetVBar();bar:SetWide(math.max(8,10*s));bar.Paint=function(self,w,h)surface.SetDrawColor(color(P.accent,30));surface.DrawRect(0,0,w,h)end
 bar.btnGrip.Paint=function(self,w,h)draw.RoundedBox(2,0,0,w,h,cyan)end
 if IsValid(bar.btnUp)then bar.btnUp.Paint=function()end end;if IsValid(bar.btnDown)then bar.btnDown.Paint=function()end end
 local art=panel(content,ax,ay,aw,ah,s,true)
 art.Paint=function(self,w,h)box(0,0,w,h,s);if P.style=="combine"then tex("combine_display",w*.46,h*.1,w*.50,h*.80,Color(255,255,255,45)) end
 for i=1,7 do local yy=h*.6+i*h*.05;line(8*s,yy,w-8*s,yy,color(P.accent,22)) end
 for i=-4,4 do line(w*.5+i*w*.12,h*.98,w*.5+i*w*.04,h*.6,color(P.accent,35))end
 line(w*.5-10*s,h*.5,w*.5+10*s,h*.5,color(P.accent,75));line(w*.5,h*.5-10*s,w*.5,h*.5+10*s,color(P.accent,75))end
 local model=vgui.Create("DModelPanel",art);model:SetPos(8*X,5*Y);model:SetSize((aw-16)*X,(ah-11)*Y);model:SetFOV(40);model:SetMouseInputEnabled(false);model:SetVisible(false)
 model.LayoutEntity=function(self,ent)ent:SetAngles(Angle(0,RealTime()*20%360,0));NetricsaUIPause.Animate(self)end
 if NetricsaNPCWeaponPreview then NetricsaNPCWeaponPreview.Install(model)end
 local photo=panel(art,10,8,aw-20,ah-16,s)
 photo.Paint=function(self,w,h)
  if not self.img or self.img:IsError()then return end
  local a,b=self.img:Width(),self.img:Height();local k=math.min(w/math.max(a,1),h/math.max(b,1))
  surface.SetMaterial(self.img);surface.SetDrawColor(255,255,255);surface.DrawTexturedRect((w-a*k)/2,(h-b*k)/2,a*k,b*k)
 end
 local details=panel(content,dx,36,dw,402,s,true)
 local title=label(details,"",14,8,dw-28,58,"title",s,4)
 local body=rich(details,16,72,dw-32,316,s)
 local index=label(content,"",lx,444,lw,32,"small",s)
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
     if not pose then for _,n in ipairs({"walk","run","idle","Idle"})do local seq=ent:LookupSequence(n);if seq and seq>=0 then ent:ResetSequence(seq);break end end end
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
    local l=label(b,row.name,7,0,lw-45,36,"small",s,4)
    b.Paint=function(self,w,h)
     if row.class==selected or self:IsHovered()then draw.RoundedBox(2,0,0,w,h,color(P.accent,row.class==selected and 65 or 25))end
     if not statuses[statusKey][row.class]then draw.SimpleText("!","HLNative_nav",w-8*s,h/2,cyan,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)end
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
 content._hlPrev=function()if #entries>0 then select((current-2)%#entries+1)end end
 content._hlNext=function()if #entries>0 then select(current%#entries+1)end end
 return true
end
function S.BuildFrame(frame,change)
 hook.Remove("Think","NetricsaHotkeys")
 local w,h=frame:GetWide(),frame:GetTall()
 local s,xscale,yscale=S.LayoutScale(w,h);X,Y=xscale,yscale
 fonts(s);frame:SetDeleteOnClose(true);frame:SetCursor("arrow")
 setProfile();fonts(s)
 local base=panel(frame,0,0,1024,680,s)
 base.Paint=function(self,a,b)
  rect(0,0,a,b,color(P.background,248))
  if P.style=="hl" then
   rect(0,0,a,7*s,cyan);rect(0,b-4*s,a,4*s,cyan)
   rect(8*X,16*Y,8*s,90*Y,cyan)
   tex("hev",28*X,27*Y,65*s,65*s,color(P.accent))
   tex("hl_title_half",a-264*s,32*Y,119*s,14*s,color(P.accent));tex("hl_title_life",a-140*s,32*Y,105*s,14*s,color(P.accent))
   rect(a-264*s,54*Y,229*s,2*s,color(P.accent,160))
   for i=0,7 do rect(a-(264-i*29)*s,61*Y,23*s,5*s,color(P.accent,i<5 and 160 or 40))end
  elseif P.style=="opfor" then
   surface.SetDrawColor(color(P.accent,130));surface.DrawOutlinedRect(4*s,4*s,a-8*s,b-8*s,2)
   rect(10*s,10*s,a-20*s,6*s,color(P.accent,140))
   tex("opfor",27*X,24*Y,70*s,70*s,color(P.accent))
   rect(a-245*s,30*Y,205*s,49*Y,color(P.accent,24))
   for i=0,8 do rect(a-(230-i*21)*s,66*Y,17*s,4*s,color(P.accent,i%2==0 and 170 or 65)) end
   draw.SimpleText("01  /  FIELD OPERATIONS","HLNative_small",a-143*s,47*Y,muted,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
  else
   tex("combine_display",a-281*s,17*Y,244*s,79*s,Color(255,255,255,150))
   tex("combine_console",27*X,22*Y,69*s,69*s,Color(255,255,255,220))
   line(12*s,20*s,12*s,b-24*s,cyan);line(a-12*s,20*s,a-12*s,b-24*s,cyan)
   for y=12,b-12,6*s do line(a-20*s,y,a-17*s,y,color(P.accent,100))end
   rect(20*X,100*Y,a-40*X,2*s,color(P.accent,130))
  end
  draw.SimpleText(P.title,"HLNative_title",111*X,43*Y,white,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
  draw.SimpleText(P.subtitle,"HLNative_small",112*X,68*Y,muted,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
  draw.SimpleText("V2.01  |  "..P.tag,"HLNative_small",a-38*X,98*Y,muted,TEXT_ALIGN_RIGHT,TEXT_ALIGN_CENTER)
  rect(38*X,147*Y,948*X,1*s,color(P.accent,110))
  rect(38*X,627*Y,948*X,1*s,color(P.accent,110))
 end
 frame.Paint=function(self,a,b)rect(0,0,a,b,Color(0,0,0,255))end
 local content=panel(base,38,151,948,476,s);content._hlScale=s
 local nav=948/#keys
 for i,k in ipairs(keys)do local text=L("tabs",k);button(base,text,38+(i-1)*nav,108,nav-2,38,s,function()content._hlPrev=nil;content._hlNext=nil;NetricsaTabs.SwitchTab(L("tabs",k))end,function()return _G.NetricsaCurrentTab==L("tabs",k)end)end
 local function options(which)local menu=DermaMenu()
  if which=="style"then for name in SortedPairs(STYLES)do menu:AddOption(name,function()change("style",name)end)end
  else for _,code in ipairs({"en","ru","fr","de"})do menu:AddOption(code:upper(),function()change("language",code)end)end end
  menu:Open()
 end
 button(base,tr("style"),38,630,126,30,s,function()options("style")end)
 button(base,tr("language"),168,630,126,30,s,function()options("language")end)
 button(base,"<",430,630,52,30,s,function()if content._hlPrev then content._hlPrev()end end)
 button(base,">",542,630,52,30,s,function()if content._hlNext then content._hlNext()end end)
 button(base,tr("exit"),856,630,130,30,s,function()frame:Close()end)
 for _,p in ipairs(base:GetChildren())do if p~=content then p:MoveToFront()end end
 local nativeClose=frame.Close;frame._codexNativeClose=true
 frame.Close=function(self)if not self._hlClosed then self._hlClosed=true;snd("back2");hook.Run("OnNetricsaClosed")end;nativeClose(self)end
 local pressed={}
 NetricsaUIPause.AddThink("NetricsaHLNativeKeys",function()
  if not IsValid(frame) or not frame:IsVisible()or not S.IsActive()then hook.Remove("Think","NetricsaHLNativeKeys");return end
  local function key(k,fn)local down=input.IsKeyDown(k);if down and not pressed[k] and not gui.IsGameUIVisible()and not gui.IsConsoleVisible()then fn()end;pressed[k]=down end
  key(KEY_ESCAPE,function()frame:Close()end)
  key(KEY_F2,function()NetricsaTabs.SwitchTab(L("tabs","statistics"))end)
 end)
 snd("select2")
 return content
end

