if not CLIENT then return end
-- Reconstructed Evaluation-era NETRICSA visual style, based on the 640x480 reference.
-- Native Alpha InfoTable texture and Console1 glyphs, modern database and localized fallback glyphs.
NetricsaAlpha=NetricsaAlpha or {}
local A=NetricsaAlpha
local styleKey="Serious Sam Alpha"
local keys={"tactical","weapons","enemies","strategic","statistics"}
local allKeys={"tactical","weapons","enemies","strategic","statistics","fractions","planets"}
local terms={
 en={"Information","Weapons","Enemies","Background","Statistics","More","Exit","Styles","Language","No entries","No image","personal version for:","Factions","Planets"},
 ru={"Информация","Оружие","Враги","Мир","Статистика","Меню","Выход","Стили","Язык","Нет записей","Нет данных","личная версия для:","Фракции","Планеты"},
 fr={"Information","Armes","Ennemis","Contexte","Statistiques","Menu","Quitter","Styles","Langue","Aucune entree","Pas d'image","version personnelle pour :","Factions","Planetes"},
 de={"Information","Waffen","Gegner","Hintergrund","Statistik","Menü","Ende","Stile","Sprache","Keine Eintrage","Kein Bild","persönliche Version für:","Fraktionen","Planeten"}
}
local function txt(i)return (terms[CurrentLang] or terms.en)[i]end
function A.IsActive()return STYLES and STYLES[styleKey]~=nil and NetricsaStyle==STYLES[styleKey]end
local green=Color(75,218,49);local white=Color(230,255,225);local dim=Color(30,124,27);local edge=Color(61,188,42);local dark=Color(1,21,3,155)
local function snd()surface.PlaySound("netricsa/button_ssm_press.wav")end
local function fonts(s)
 for _,spec in ipairs({{"Title",12},{"Nav",12},{"List",10},{"Body",10},{"Tiny",9}})do
  surface.CreateFont("NetricsaAlpha"..spec[1],{font="Netricsa Alpha Console",size=math.max(9,math.floor(spec[2]*s+.5)),weight=400,antialias=false,extended=true})
 end
end
local mats={}
local function material(n)if not mats[n] then mats[n]=Material("netricsa/alpha/"..n..".png","noclamp smooth")end;return mats[n]end
local function tex(m,w,h,c)if not m or m:IsError()then return end;surface.SetDrawColor(c or color_white);surface.SetMaterial(m);surface.DrawTexturedRect(0,0,w,h)end
local function outline(w,h,s,c)
 local t=math.max(1,math.floor(s+.5));surface.SetDrawColor(c or edge);surface.DrawOutlinedRect(0,0,w,h,t)
 surface.SetDrawColor(15,76,15,160);surface.DrawOutlinedRect(t,t,w-t*2,h-t*2,math.max(1,t))
end
local function panel(parent,x,y,w,h,paint)
 local p=vgui.Create("DPanel",parent);p:SetPos(x,y);p:SetSize(w,h);p.Paint=paint or function()end;return p
end
function A.ListColor(selected,hovered,read)
 if selected or hovered then return white end
 return read and dim or green
end
local function button(parent,read,x,y,w,h,fn,selected,font,s,frame,readState)
 local b=vgui.Create("DButton",parent);b:SetPos(x,y);b:SetSize(w,h);b:SetText("")
 b.Paint=function(self,a,c)
  local active=selected and selected();local hovered=self:IsHovered()
  if frame then surface.SetDrawColor(active and Color(15,45,11,190) or hovered and Color(16,54,10,170) or dark);surface.DrawRect(0,0,a,c);outline(a,c,s,active and green or edge)end
  local label=type(read)=="function"and read()or read
  draw.SimpleText(label,font or "NetricsaAlphaNav",frame and a/2 or 3*s,c/2,A.ListColor(active,hovered,readState and readState()),frame and TEXT_ALIGN_CENTER or TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
 end
 b.DoClick=function()snd();fn()end
 return b
end
local function scrollStyle(scroll,s)
 local bar=scroll:GetVBar();bar:SetWide(math.max(5,math.floor(8*s)))
 bar.Paint=function(self,w,h)surface.SetDrawColor(4,39,7);surface.DrawRect(0,0,w,h);surface.SetDrawColor(dim);surface.DrawOutlinedRect(0,0,w,h,math.max(1,math.floor(s)))end
 bar.btnGrip.Paint=function(self,w,h)surface.SetDrawColor(40,185,38);surface.DrawRect(1,0,w-2,h)end
 bar.btnUp.Paint=function()end;bar.btnDown.Paint=function()end
end
function A.Rows(kind)
 local d=NetricsaData or {};local source={}
 if kind=="enemies"then source=d.ENEMIES or {}
 elseif kind=="weapons"then source=d.WEAPONS or {}
 elseif kind=="strategic"then source=table.Copy(d.SAVED_MAPS or {});source[game.GetMap()]=source[game.GetMap()]or true
 elseif kind=="tactical"then return {{class="infonetricsa",name=txt(1),data={}}}
 elseif kind=="statistics"then return {{class="statistics",name=txt(5),data={}}}
 else
  local pattern=kind=="fractions"and "ssfrac_*.lua"or kind=="planets"and "ss_planet_*.lua"
  if pattern then for _,f in ipairs(file.Find("lua/netricsa/descriptions/"..(CurrentLang or "en").."/"..pattern,"GAME")or {})do source[string.StripExtension(f)]=true end end
 end
 local out={}
 for cl,data in pairs(source)do if type(cl)=="string"then out[#out+1]={class=cl,data=type(data)=="table"and data or {},name=d.GetEnemyDisplayName(cl)or cl}end end
 table.sort(out,function(a,b)return a.name==b.name and a.class<b.class or a.name<b.name end)
 return out
end
local function stats()
 local d=NetricsaData or {};return string.format("%s: %d\n\n%s: %d / %d\n\n%s: %d / %d\n\n%s: %s",L("ui","score"),d.GetTotalScore and d.GetTotalScore()or 0,L("ui","kills"),stats_kills or 0,stats_maxEnemies or math.max(stats_totalEnemies or 0,stats_kills or 0),L("ui","secrets"),stats_secrets or 0,stats_secrets_total or 0,L("ui","game_time"),string.ToMinutesSeconds(math.max(0,stats_startTime and CurTime()-stats_startTime or 0)))
end
function A.Description(row,kind)
 if kind=="statistics"then return stats()end
 local d=NetricsaData.LoadDescription(row.class)or "";d=d:gsub("\r\n","\n"):gsub("\r","\n"):gsub("^\239\187\191","")
 if d==""then return L("ui","no_data")end
 -- All cards have first line as their separately displayed heading. Do not truncate single-line fallback.
 local p=d:find("\n",1,true);if p then return d:sub(p+1):gsub("^%s+","")end;return d
end
local function anim()
 if not GetConVar then return true end
 local cv=GetConVar("netricsa_classic_animations");return not cv or cv:GetBool()
end
function A.PreviewModel(model,row,kind)
 if NetricsaNPCWeaponPreview then NetricsaNPCWeaponPreview.Clear(model)end;model:SetVisible(false)
 local d=row.data or {};local path=kind=="weapons" and NetricsaData.WeaponPreviewModel(row.class,d.mdl) or d.mdl
 if kind=="enemies"and RF2ResolvePaintedPreview then path=RF2ResolvePaintedPreview(row.class,path)end
 if kind=="weapons"and (not path or path=="")then local w=weapons.GetStored(row.class);path=w and w.WorldModel end
 if type(path)~="string"or not file.Exists(path,"GAME")or not util.IsValidModel(path)then return end
 model:SetModel(path);local ent=model:GetEntity();if not IsValid(ent)then return end
 ent:SetSkin(tonumber(d.skin)or 0)
 for i,v in ipairs(d.bodygroups or {})do if i-1<ent:GetNumBodyGroups()then ent:SetBodygroup(i-1,v)end end
 if d.material and d.material~=""then ent:SetMaterial(d.material)end
 if d.color and d.color.r then ent:SetColor(Color(d.color.r,d.color.g,d.color.b,d.color.a or 255))end
 local poseOK=true
 if kind=="enemies" then poseOK=NetricsaPreviewPose.ApplyPanel(model,ent,row.class,.23) else
  NetricsaPreviewPose.ClearPanel(model)
  for _,nm in ipairs({"idle","idle01","idle_all","stand","idle_unarmed","walk","fly"})do local seq=ent:LookupSequence(nm);if seq and seq>=0 then ent:ResetSequence(seq);break end end
 end
 local mn,mx=ent:GetRenderBounds();if not mn or not mx or (mx-mn):Length()<.1 then mn,mx=ent:OBBMins(),ent:OBBMaxs()end
 local center=(mn+mx)*.5;local ext=mx-mn;local radius=math.max(ext.x,ext.y,ext.z,1)*.52;local dist=radius/math.tan(math.rad(35/2))*1.36
 model:SetFOV(35);model:SetLookAt(center);model:SetCamPos(center+Vector(dist*.78,dist*.57,dist*.17));ent:SetAngles(Angle(0,0,0));model._alphaEpoch=RealTime()
 if kind=="enemies"and poseOK and NetricsaNPCWeaponPreview then pcall(NetricsaNPCWeaponPreview.Refresh,model,ent,row.class)end
 model:SetVisible(true)
end
local function label(parent,t,x,y,w,h,font)
 local p=vgui.Create("DLabel",parent);p:SetPos(x,y);p:SetSize(w,h);p:SetFont(font or "NetricsaAlphaList");p:SetText(t or "");p:SetTextColor(green);p:SetMouseInputEnabled(false);return p
end
local function rich(parent,x,y,w,h)
 local r=vgui.Create("RichText",parent);r:SetPos(x,y);r:SetSize(w,h);r.PerformLayout=function(self)self:SetFontInternal("NetricsaAlphaBody");self:SetFGColor(green)end;r:SetVerticalScrollbarEnabled(true)
 if r.SetPaintBackgroundEnabled then r:SetPaintBackgroundEnabled(false)end
 return r
end
local function shadow(w,h)
 draw.NoTexture();surface.SetDrawColor(0,4,0,175);local poly={};for i=0,30 do local a=i*math.pi/15;poly[#poly+1]={x=w*.48+math.cos(a)*w*.22,y=h*.70+math.sin(a)*h*.035}end;surface.DrawPoly(poly)
end
function A.BuildTab(content,tab)
 local kind;for _,k in ipairs(allKeys)do if tab==L("tabs",k)then kind=k;break end end;if not kind then return false end
 local s=content:GetWide()/640;local function x(v)return math.floor(v*s+.5)end
 local function box(p,rx,ry,rw,rh,paint)return panel(p,x(rx),x(ry),x(rw),x(rh),paint)end
 local function bordered(_,w,h)surface.SetDrawColor(dark);surface.DrawRect(0,0,w,h);outline(w,h,s,edge)end
 local listbox=box(content,175,42,455,140,bordered)
 local scroll=vgui.Create("DScrollPanel",listbox);scroll:SetPos(x(3),x(3));scroll:SetSize(x(449),x(134));scrollStyle(scroll,s)
 local portrait=box(content,10,193,305,277,function(self,w,h)
  tex(material("viewport"),w,h,color_white)
  if self.preview and not self.preview:IsError() then
   if NetricsaStaticFrame and NetricsaStaticFrame.Draw then NetricsaStaticFrame.Draw(self.previewPath,self.preview,x(3),x(3),w-x(6),h-x(6))
   else surface.SetMaterial(self.preview);surface.SetDrawColor(color_white);surface.DrawTexturedRect(x(3),x(3),w-x(6),h-x(6))end
  elseif IsValid(self.model)and self.model:IsVisible()then shadow(w,h)
  elseif kind=="tactical"then draw.SimpleText("NETRICSA","NetricsaAlphaTitle",w/2,h/2,green,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
  elseif kind~="statistics"then draw.SimpleText(txt(11),"NetricsaAlphaList",w/2,h/2,dim,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)end
  outline(w,h,s,edge)
 end)
 local model=vgui.Create("DModelPanel",portrait);model:SetPos(x(3),x(3));model:SetSize(x(299),x(271));model:SetVisible(false);portrait.model=model
 model.LayoutEntity=function(self,ent)if not anim()then return end;NetricsaUIPause.Animate(self);ent:SetAngles(Angle(0,(RealTime()-(self._alphaEpoch or RealTime()))*26,0))end
 if NetricsaNPCWeaponPreview then NetricsaNPCWeaponPreview.Install(model)end
 local titlebox=box(content,325,193,305,22,bordered);local title=label(titlebox,"",x(4),0,x(297),x(22),"NetricsaAlphaTitle")
 local article=box(content,325,215,305,255,bordered);local body=rich(article,x(4),x(4),x(297),x(247))
 local rows=A.Rows(kind);local current=1;local selected=nil;local buttons={};local statusKey=kind=="strategic"and "maps"or kind
 local d=NetricsaData;d.READ_STATUS=d.READ_STATUS or {};d.READ_STATUS[statusKey]=d.READ_STATUS[statusKey]or {};local status=d.READ_STATUS[statusKey]
 local tracked=kind=="weapons"or kind=="enemies"or kind=="strategic"or kind=="planets"or kind=="fractions"
 local function select(i,clicked)
  if #rows==0 then title:SetText(txt(10));body:SetText("");model:SetVisible(false);return end
  current=(i-1)%#rows+1;local row=rows[current];selected=row.class
  local field=({enemies="CurrentEnemy",weapons="CurrentWeapon",strategic="CurrentMap",fractions="CurrentFaction",planets="CurrentPlanet"})[kind];if field then content[field]=row.class end
  if NetricsaClassic and NetricsaClassic.Record then NetricsaClassic.Record(kind,row.class)end
  if tracked and not status[row.class]then status[row.class]=true;d.SaveProgress()end
  title:SetText(row.name);body:SetText(A.Description(row,kind));body:GotoTextStart()
  portrait.preview=nil;portrait.previewPath=nil
  if kind=="enemies"or kind=="weapons"then A.PreviewModel(model,row,kind)
  else
   model:SetVisible(false)
   local path=kind=="strategic"and "levels/"..row.class..".png"or kind=="planets"and NetricsaPlanetFrame and NetricsaPlanetFrame.Path(row.class)or kind=="fractions"and "ssfractions/"..row.class..".png"
   if path then portrait.previewPath=path;portrait.preview=Material(path,"smooth")end
  end
  if clicked and IsValid(buttons[current])and scroll.ScrollToChild then scroll:ScrollToChild(buttons[current])end
 end
 for i,row in ipairs(rows)do
  local b=button(scroll,row.name,0,0,1,x(11),function()select(i,false)end,function()return selected==row.class end,"NetricsaAlphaList",s,false,function()return tracked and status[row.class]end);scroll:AddItem(b);b:Dock(TOP);b:SetTall(x(11));buttons[i]=b
 end
 local wanted=NetricsaClassic and NetricsaClassic.Take and NetricsaClassic.Take(kind)
 if not wanted and kind=="strategic"then wanted=game.GetMap()end
 local first=1;for i,row in ipairs(rows)do if row.class==wanted then first=i;break end end
 select(first,false);content._alphaNext=function()snd();select(current+1,true)end;content._alphaPrev=function()snd();select(current-1,true)end
 if kind=="statistics"then RunConsoleCommand("netricsa_check");body.Think=function(self)if (self._alphaTick or 0)<=RealTime()then self._alphaTick=RealTime()+1;local t=stats();if self._alphaLast~=t then self._alphaLast=t;self:SetText(t)end end end end
 return true
end
function A.BuildFrame(frame,change)
 hook.Remove("Think","NetricsaHotkeys")
 local w,h=frame:GetWide(),frame:GetTall();local s=math.min(w/640,h/480);local function x(v)return math.floor(v*s+.5)end;fonts(s)
 frame:SetDeleteOnClose(true);frame:SetCursor("arrow");frame.Paint=function(self,a,b)surface.SetDrawColor(0,0,0);surface.DrawRect(0,0,a,b)end
 local shell=panel(frame,math.floor((w-x(640))/2),math.floor((h-x(480))/2),x(640),x(480),function(self,a,b)tex(material("background"),a,b,color_white)end)
 local content=panel(shell,0,0,x(640),x(480));local function boxed(_,a,b)surface.SetDrawColor(2,27,4,130);surface.DrawRect(0,0,a,b);outline(a,b,s,edge)end
 local header=panel(shell,0,x(10),x(527),x(22),boxed)
 local user=LocalPlayer();local name=IsValid(user)and user:Name()or "Unknown"
 label(header,"NETRICSA v2.01 - "..txt(12).." "..name,x(10),0,x(418),x(22),"NetricsaAlphaTitle")
 local function menu()
  local m=DermaMenu();m:AddOption(txt(13),function()NetricsaTabs.SwitchTab(L("tabs","fractions"))end);m:AddOption(txt(14),function()NetricsaTabs.SwitchTab(L("tabs","planets"))end)
  local styles=m:AddSubMenu(txt(8));for n in SortedPairs(STYLES)do styles:AddOption(n,function()change("style",n)end)end
  local lang=m:AddSubMenu(txt(9));for _,c in ipairs({"en","ru","fr","de"})do lang:AddOption(c:upper(),function()change("language",c)end)end;m:Open()
 end
 button(header,txt(6),x(429),x(2),x(96),x(18),menu,nil,"NetricsaAlphaTiny",s,true)
 button(shell,txt(7),x(537),x(10),x(103),x(22),function()frame:Close()end,nil,"NetricsaAlphaNav",s,true)
 for i,k in ipairs(keys)do
  local t=L("tabs",k)
  button(shell,function()local n=NetricsaData.GetUnreadCount and NetricsaData.GetUnreadCount(t)or 0;return txt(i)..(n>0 and " ("..n..")"or "")end,0,x(42+(i-1)*29),x(165),x(23),function()NetricsaTabs.SwitchTab(t)end,function()return _G.NetricsaCurrentTab==t end,"NetricsaAlphaNav",s,true)
 end
 local native=frame.Close;frame._codexNativeClose=true;frame.Close=function(self,...)if not self._alphaClosed then self._alphaClosed=true;hook.Run("OnNetricsaClosed")end;native(self,...)end
 local pressed={};NetricsaUIPause.AddThink("NetricsaAlphaKeys",function()
  if not IsValid(frame)or not frame:IsVisible()or not A.IsActive()then hook.Remove("Think","NetricsaAlphaKeys");return end
  local function key(k,fn)local down=input.IsKeyDown(k);if down and not pressed[k]and not gui.IsGameUIVisible()and not gui.IsConsoleVisible()then fn()end;pressed[k]=down end
  key(KEY_F2,function()NetricsaTabs.SwitchTab(L("tabs","statistics"))end);key(KEY_O,menu);key(KEY_F3,function()if content._alphaNext then content._alphaNext()end end)
  key(KEY_UP,function()if content._alphaPrev then content._alphaPrev()end end);key(KEY_DOWN,function()if content._alphaNext then content._alphaNext()end end);key(KEY_ESCAPE,function()frame:Close()end)
 end)
 return content
end
