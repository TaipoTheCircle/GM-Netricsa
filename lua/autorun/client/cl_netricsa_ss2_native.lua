if not CLIENT then return end
-- Original Serious Engine 2 NETRICSA visual assets, extended for the GMod catalogue.
NetricsaSS2=NetricsaSS2 or {}
local S=NetricsaSS2
function S.IsActive()return (not NetricsaOriginalInterfaceEnabled or NetricsaOriginalInterfaceEnabled()) and STYLES and STYLES.SS2 and NetricsaStyle==STYLES.SS2 end
local keys={"tactical","strategic","weapons","enemies","fractions","planets","statistics"}
local white=Color(235,249,255)
local muted=Color(124,200,220)
local cyan=Color(58,192,226)
local bg=Color(1,26,43,188)
local m={}
local function mat(n)
 if not m[n] then m[n]=Material("netricsa/ss2_native/"..n..".png","noclamp smooth") end
 return m[n]
end
local function tex(n,x,y,w,h,c,flip)
 surface.SetMaterial(mat(n));surface.SetDrawColor(c or Color(255,255,255))
 if flip then surface.DrawTexturedRectUV(x,y,w,h,flip[1],flip[2],flip[3],flip[4]) else surface.DrawTexturedRect(x,y,w,h) end
end
local function rotated(n,x,y,w,h,a,c)
 surface.SetMaterial(mat(n));surface.SetDrawColor(c or Color(255,255,255));surface.DrawTexturedRectRotated(x,y,w,h,a)
end
local function box(x,y,w,h,s)
 draw.RoundedBox(math.max(3,12*s),x,y,w,h,bg)
 -- Original rounded textbox corner (bottom left), mirrored for other corners.
 local c=Color(68,192,220,210);local a=math.min(28*s,h/2,w/2)
 tex("netricsa_textbox_corner",x,y+h-a,a,a,c)
 tex("netricsa_textbox_corner",x+w-a,y+h-a,a,a,c,{1,0,0,1})
 tex("netricsa_textbox_corner",x,y,a,a,c,{0,1,1,0})
 tex("netricsa_textbox_corner",x+w-a,y,a,a,c,{1,1,0,0})
 surface.SetDrawColor(c);local t=math.max(1,2*s)
 surface.DrawRect(x+a,y+1*s,math.max(0,w-2*a),t);surface.DrawRect(x+a,y+h-2*s,math.max(0,w-2*a),t)
 surface.DrawRect(x+1*s,y+a,t,math.max(0,h-2*a));surface.DrawRect(x+w-2*s,y+a,t,math.max(0,h-2*a))
end
local function snd(n)surface.PlaySound("netricsa/ss2_native/"..n..".wav")end
local words={
 en={menu="NETRICSA",style="Styles",language="Language",exit="Exit",empty="No entries",search="Search...",level="LEVEL",objectives="MISSION OBJECTIVES",data="DATABASE",prev="Previous",next="Next",read="READ"},
 ru={menu="ИНЕРТАН",style="Стили",language="Язык",exit="Выход",empty="Нет записей",search="Поиск...",level="УРОВЕНЬ",objectives="ЗАДАЧИ",data="БАЗА ДАННЫХ",prev="Назад",next="Далее",read="ПРОЧИТАНО"},
 de={menu="NETRICSA",style="Stile",language="Sprache",exit="Ende",empty="Keine Eintraege",search="Suche...",level="LEVEL",objectives="MISSION",data="DATENBANK",prev="Zuruck",next="Weiter",read="GELESEN"},
 fr={menu="NETRICSA",style="Styles",language="Langue",exit="Quitter",empty="Aucune entree",search="Recherche...",level="NIVEAU",objectives="OBJECTIFS",data="BASE DE DONNEES",prev="Retour",next="Suivant",read="LU"}
}
local function tr(k)return (words[CurrentLang] or words.en)[k] or k end
local function fonts(s)
 for n,p in pairs({title=24,body=18,small=15,nav=16})do surface.CreateFont("SS2Native_"..n,{font="Verdana",size=math.max(12,math.floor(p*s+.5)),weight=n=="title" and 700 or 500,extended=true,antialias=true})end
end
local function label(parent,text,x,y,w,h,font,s,align)
 local l=vgui.Create("DLabel",parent);l:SetPos(x*s,y*s);l:SetSize(w*s,h*s);l:SetText(text);l:SetFont("SS2Native_"..font);l:SetTextColor(white);l:SetWrap(true);l:SetContentAlignment(align or 5);l:SetMouseInputEnabled(false);return l
end
local function panel(parent,x,y,w,h,s,skin)
 local p=vgui.Create("DPanel",parent);p:SetPos(x*s,y*s);p:SetSize(w*s,h*s);p.Paint=function(self,a,b)if skin then box(0,0,a,b,s)end end;return p
end
local function button(parent,text,x,y,w,h,s,fn,active)
 local b=vgui.Create("DButton",parent);b:SetText("");b:SetPos(x*s,y*s);b:SetSize(w*s,h*s)
 local l=label(b,text,4,0,w-8,h,"nav",s,5)
 b.Paint=function(self,a,c)
  local selected=active and active()
  if selected or self:IsHovered() then draw.RoundedBox(4*s,0,0,a,c,Color(25,118,151,selected and 175 or 90));surface.SetDrawColor(cyan);surface.DrawRect(0,c-2*s,a,2*s) end
  l:SetTextColor(selected and white or self:IsHovered() and white or muted)
 end
 b.OnCursorEntered=function()snd("move1")end
 b.DoClick=function()snd("select2");fn()end
 return b
end
local function rich(parent,x,y,w,h,s)
 local p=vgui.Create("RichText",parent);p:SetPos(x*s,y*s);p:SetSize(w*s,h*s);p:SetVerticalScrollbarEnabled(true)
 p.PerformLayout=function(self) self:SetFontInternal("SS2Native_body");self:SetFGColor(white) end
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
 local s=content._ss2Scale or 1;content._ss2Prev=nil;content._ss2Next=nil
 label(content,tab,0,0,948,32,"title",s,4)
 if kind=="tactical" or kind=="statistics" then
  panel(content,0,36,490,402,s,true)
  local body=rich(content,18,53,454,364,s)
  body:SetText(kind=="statistics" and stats() or NetricsaData.LoadDescription("infonetricsa") or "")
  if kind=="statistics" then RunConsoleCommand("netricsa_check");body.Think=function(self)if (self._refresh or 0)<RealTime() then self._refresh=RealTime()+1;local a=stats();if self._last~=a then self._last=a;self:SetText(a)end end end end
  local p=panel(content,514,36,434,402,s,true)
  p.Paint=function(self,w,h)box(0,0,w,h,s);tex("bars",w*.48,h*.16,w*.46,h*.76,Color(125,204,230,60))end
  label(p,kind=="tactical" and tr("objectives") or L("tabs","statistics"),10,10,414,32,"nav",s)
  label(p,tr("level").."\n"..game.GetMap(),22,64,390,75,"body",s,4)
  if kind=="tactical" then
   local rt=rich(p,22,145,390,230,s);rt:SetText(NetricsaData.LoadDescription(game.GetMap()) or "")
  else label(p,tr("read"),22,155,390,50,"small",s,4) end
  return true
 end
 local entries=rows(kind)
 panel(content,0,36,356,200,s,true)
 local search=vgui.Create("DTextEntry",content);search:SetPos(10*s,44*s);search:SetSize(336*s,27*s);search:SetFont("SS2Native_small");search:SetTextColor(white);search:SetDrawBackground(false);search:SetPlaceholderText(tr("search"));search:SetUpdateOnType(true)
 local list=vgui.Create("DScrollPanel",content);list:SetPos(10*s,75*s);list:SetSize(336*s,150*s)
 local bar=list:GetVBar();bar:SetWide(math.max(8,10*s));bar.Paint=function(self,w,h)surface.SetDrawColor(32,90,115,100);surface.DrawRect(0,0,w,h)end
 bar.btnGrip.Paint=function(self,w,h)draw.RoundedBox(2,0,0,w,h,cyan)end
 if IsValid(bar.btnUp)then bar.btnUp.Paint=function()end end;if IsValid(bar.btnDown)then bar.btnDown.Paint=function()end end
 local art=panel(content,0,247,356,191,s,true)
 art.Paint=function(self,w,h)box(0,0,w,h,s);tex("bars",w*.50,h*.10,w*.45,h*.80,Color(125,204,230,36));tex("net_alpha",w*.10,h*.43,w*.80,h*.53,Color(55,160,230,75))end
 local model=vgui.Create("DModelPanel",art);model:SetPos(8*s,5*s);model:SetSize(340*s,180*s);model:SetFOV(40);model:SetMouseInputEnabled(false);model:SetVisible(false)
 model.LayoutEntity=function(self,ent)ent:SetAngles(Angle(0,RealTime()*20%360,0));NetricsaUIPause.Animate(self)end
 if NetricsaNPCWeaponPreview then NetricsaNPCWeaponPreview.Install(model)end
 local photo=panel(art,10,8,336,175,s)
 photo.Paint=function(self,w,h)
  if not self.img or self.img:IsError()then return end
  local a,b=self.img:Width(),self.img:Height();local k=math.min(w/math.max(a,1),h/math.max(b,1))
  surface.SetMaterial(self.img);surface.SetDrawColor(255,255,255);surface.DrawTexturedRect((w-a*k)/2,(h-b*k)/2,a*k,b*k)
 end
 local details=panel(content,376,36,572,402,s,true)
 local title=label(details,"",14,8,544,42,"title",s,4)
 local body=rich(details,16,56,540,332,s)
 local index=label(content,"",0,444,356,32,"small",s)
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
     if not pose then for _,n in ipairs({"idle","Idle","walk","run"})do local seq=ent:LookupSequence(n);if seq and seq>=0 then ent:ResetSequence(seq);break end end end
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
    local b=vgui.Create("DButton",list);list:AddItem(b);b:Dock(TOP);b:SetTall(36*s);b:SetText("")
    local l=label(b,row.name,7,0,305,36,"small",s,4)
    b.Paint=function(self,w,h)
     if row.class==selected or self:IsHovered()then draw.RoundedBox(2,0,0,w,h,Color(46,156,190,row.class==selected and 145 or 65))end
     if not statuses[statusKey][row.class]then draw.SimpleText("!","SS2Native_nav",w-8*s,h/2,cyan,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)end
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
 content._ss2Prev=function()if #entries>0 then select((current-2)%#entries+1)end end
 content._ss2Next=function()if #entries>0 then select(current%#entries+1)end end
 return true
end
function S.BuildFrame(frame,change)
 hook.Remove("Think","NetricsaHotkeys")
 local w,h=frame:GetWide(),frame:GetTall()
 local s=math.min(w*.90/1024,h*.86/680);local bx,by=(w-1024*s)/2,(h-680*s)/2
 fonts(s);frame:SetDeleteOnClose(true);frame:SetCursor("arrow")
 local base=panel(frame,bx/s,by/s,1024,680,s)
 base.Paint=function(self,a,b)
  tex("frame",0,0,a,b)
  -- Original holographic N logo and rotating layers from the game.
  local cx,cy=91*s,64*s;local d=84*s
  tex("backgroundring_netricsa",cx-d/2,cy-d/2,d,d)
  rotated("leftrotation_ring",cx,cy,d,d,RealTime()*-24)
  rotated("rightrotation_glow",cx,cy,d,d,RealTime()*38)
  tex("n_netricsa",cx-21*s,cy-22*s,44*s,44*s)
  tex("etricsa",126*s,49*s,246*s,62*s)
  tex("serioussam2logo",687*s,30*s,285*s,72*s)
  draw.SimpleText("V2.01","SS2Native_small",365*s,77*s,muted,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
 end
 frame.Paint=function(self,a,b)surface.SetDrawColor(0,0,0,28);surface.DrawRect(0,0,a,b)end
 local content=panel(base,38,151,948,476,s);content._ss2Scale=s
 local nav=948/#keys
 for i,k in ipairs(keys)do local text=L("tabs",k);button(base,text,38+(i-1)*nav,108,nav-2,38,s,function()content._ss2Prev=nil;content._ss2Next=nil;NetricsaTabs.SwitchTab(L("tabs",k))end,function()return _G.NetricsaCurrentTab==L("tabs",k)end)end
 local function options(which)local menu=DermaMenu()
  if which=="style"then for name in SortedPairs(STYLES)do menu:AddOption(name,function()change("style",name)end)end
  else for _,code in ipairs({"en","ru","fr","de"})do menu:AddOption(code:upper(),function()change("language",code)end)end end
  menu:Open()
 end
 button(base,tr("style"),38,630,126,30,s,function()options("style")end)
 button(base,tr("language"),168,630,126,30,s,function()options("language")end)
 button(base,"<",430,630,52,30,s,function()if content._ss2Prev then content._ss2Prev()end end)
 button(base,">",542,630,52,30,s,function()if content._ss2Next then content._ss2Next()end end)
 button(base,tr("exit"),856,630,130,30,s,function()frame:Close()end)
 for _,p in ipairs(base:GetChildren())do if p~=content then p:MoveToFront()end end
 local nativeClose=frame.Close;frame._codexNativeClose=true
 frame.Close=function(self)if not self._ss2Closed then self._ss2Closed=true;snd("back2");hook.Run("OnNetricsaClosed")end;nativeClose(self)end
 local pressed={}
 NetricsaUIPause.AddThink("NetricsaSS2Keys",function()
  if not IsValid(frame) or not frame:IsVisible()or not S.IsActive()then hook.Remove("Think","NetricsaSS2Keys");return end
  local function key(k,fn)local down=input.IsKeyDown(k);if down and not pressed[k] and not gui.IsGameUIVisible()and not gui.IsConsoleVisible()then fn()end;pressed[k]=down end
  key(KEY_ESCAPE,function()frame:Close()end)
  key(KEY_F2,function()NetricsaTabs.SwitchTab(L("tabs","statistics"))end)
 end)
 snd("select2")
 return content
end

