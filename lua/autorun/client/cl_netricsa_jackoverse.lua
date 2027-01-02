if not CLIENT then return end
NetricsaJackoverse=NetricsaJackoverse or {}
local J=NetricsaJackoverse
local keys={"tactical","strategic","weapons","enemies","fractions","planets","statistics"}
function J.IsActive()return STYLES and STYLES.Jackoverse and NetricsaStyle==STYLES.Jackoverse end
local navy=Color(28,38,57);local deep=Color(4,14,35);local slate=Color(128,150,167)
local card=Color(67,82,103);local orange=Color(239,111,35);local white=Color(255,255,255);local gray=Color(191,191,191);local yellow=Color(223,177,30)
local words={
 ru={"ДАННЫЕ ПЕРСОНАЖА","ДАННЫЕ","История","Архив","Стиль","Язык","Выход","Нет записей","Нет изображения","ИНЕРТАН • JACKOVERSE WIKI"},
 en={"CHARACTER DATA","DATA","History","Archive","Style","Language","Exit","No entries","No image","NETRICSA • JACKOVERSE WIKI"},
 fr={"DONNÉES DU PERSONNAGE","DONNÉES","Histoire","Archive","Style","Langue","Quitter","Aucune entrée","Pas d'image","NETRICSA • JACKOVERSE WIKI"},
 de={"CHARAKTERDATEN","DATEN","Geschichte","Archiv","Stil","Sprache","Verlassen","Keine Einträge","Kein Bild","NETRICSA • JACKOVERSE WIKI"}
}
local function tr(i)return (words[CurrentLang] or words.en)[i] end
local function snd()surface.PlaySound("netricsa/button_ssm_press.wav")end
local function fonts(h)
 for _,f in ipairs({{"Title","Jackoverse Head",34},{"Heading","Jackoverse Head",21},{"Nav","Jackoverse Text",17},{"Body","Jackoverse Text",18},{"Small","Jackoverse Text",15}})do
  surface.CreateFont("Jackoverse"..f[1],{font=f[2],size=math.max(10,math.floor(f[3]*h/864+.5)),weight=400,antialias=true,extended=true})
 end
end
local function tex(m,x,y,w,h)
 if m and not m:IsError() then surface.SetMaterial(m);surface.SetDrawColor(255,255,255);surface.DrawTexturedRect(x,y,w,h);return true end
end
local mats={}
local function mat(n)if not mats[n] then mats[n]=Material("netricsa/jackoverse/"..n..".png","noclamp smooth") end;return mats[n]end
local function label(parent,text,font,x,y,w,h,c,align)
 local l=vgui.Create("DLabel",parent);l:SetPos(x,y);l:SetSize(w,h);l:SetFont(font);l:SetText(text or "");l:SetTextColor(c or white);l:SetContentAlignment(align or 4);l:SetMouseInputEnabled(false);return l
end
local function button(parent,text,x,y,w,h,fn,selected,font)
 local b=vgui.Create("DButton",parent);b:SetPos(x,y);b:SetSize(w,h);b:SetText("")
 b.Paint=function(self,a,c)
  local active=selected and selected()
  if active or self:IsHovered() then surface.SetDrawColor(active and Color(65,77,92) or Color(32,44,59));surface.DrawRect(0,0,a,c) end
  if active then surface.SetDrawColor(orange);surface.DrawRect(0,c-3,a,3) end
  draw.SimpleText(text,font or "JackoverseNav",a/2,c/2,active and white or gray,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
 end
 b.DoClick=function()snd();fn()end
 return b
end
local function scrollStyle(p)
 local bar=p:GetVBar();bar:SetWide(7)
 bar.Paint=function(self,w,h) surface.SetDrawColor(20,29,44);surface.DrawRect(0,0,w,h) end
 bar.btnGrip.Paint=function(self,w,h) surface.SetDrawColor(orange);surface.DrawRect(1,0,w-2,h) end
 bar.btnUp.Paint=function()end;bar.btnDown.Paint=function()end
end
local function rich(parent,x,y,w,h,font)
 local r=vgui.Create("RichText",parent);r:SetPos(x,y);r:SetSize(w,h)
 r.PerformLayout=function(self) self:SetFontInternal(font);self:SetFGColor(gray) end
 r:SetVerticalScrollbarEnabled(true)
 if r.SetPaintBackgroundEnabled then r:SetPaintBackgroundEnabled(false)end
 return r
end
function J.Rows(kind)
 local d=NetricsaData or {};local source={}
 if kind=="enemies" then source=d.ENEMIES or {}
 elseif kind=="weapons" then source=d.WEAPONS or {}
 elseif kind=="strategic" then source=table.Copy(d.SAVED_MAPS or {});source[game.GetMap()]=source[game.GetMap()] or true
 else local pattern=kind=="fractions" and "ssfrac_*.lua" or kind=="planets" and "ss_planet_*.lua"
  if pattern then for _,f in ipairs(file.Find("lua/netricsa/descriptions/"..(CurrentLang or "en").."/"..pattern,"GAME") or {})do source[string.StripExtension(f)]=true end end
 end
 local out={}
 for cl,data in pairs(source)do if type(cl)=="string" then out[#out+1]={class=cl,data=type(data)=="table" and data or {},name=d.GetEnemyDisplayName(cl) or cl} end end
 table.sort(out,function(a,b)if a.name==b.name then return a.class<b.class end;return a.name<b.name end)
 return out
end
function J.Split(desc,kind)
 local lines=string.Explode("\n",tostring(desc or ""):gsub("\r",""))
 -- Faction records contain prose, not the CLASS/WEAPONS-style field block.
 -- A colon within a sentence is not an attribute separator.
 if kind=="fractions" then
  return "",table.concat(lines,"\n",2):gsub("^%s+","")
 end
 local info,body={},{};local inBody=false
 -- The existing card header is the title, not a second title in the article.
 for i=2,#lines do
  local s=string.Trim(lines[i])
  local upper=string.upper(s)
  if upper=="DESCRIPTION:" or upper=="BESCHREIBUNG:" or upper=="DESCRIPTION" or s=="ОПИСАНИЕ:" or s=="Описание:" then inBody=true
  elseif not inBody and #info<16 and s~="" and s:find(":",1,true) then info[#info+1]=s
  elseif s~="" or inBody then inBody=true;body[#body+1]=lines[i] end
 end
 return table.concat(info,"\n\n"),table.concat(body,"\n"):gsub("^%s+","")
end
local function previewModel(panel,row,kind)
 if not IsValid(panel) then return end
 if NetricsaNPCWeaponPreview then NetricsaNPCWeaponPreview.Clear(panel)end
 panel:SetVisible(false)
 local d=row.data or {};local mdl=kind=="weapons" and NetricsaData.WeaponPreviewModel(row.class,d.mdl) or d.mdl
 if kind=="enemies" and RF2ResolvePaintedPreview then mdl=RF2ResolvePaintedPreview(row.class,mdl)end
 if kind=="weapons" and (not mdl or mdl=="") then local a=weapons.GetStored(row.class);mdl=a and a.WorldModel end
 if type(mdl)~="string" or not file.Exists(mdl,"GAME") or not util.IsValidModel(mdl) then return end
 panel:SetModel(mdl);local ent=panel:GetEntity();if not IsValid(ent)then return end
 ent:SetSkin(tonumber(d.skin) or 0)
 for i,v in ipairs(d.bodygroups or {})do if i-1<ent:GetNumBodyGroups() then ent:SetBodygroup(i-1,v) end end
 if d.material and d.material~="" then ent:SetMaterial(d.material)end
 if d.color and d.color.r then ent:SetColor(Color(d.color.r,d.color.g,d.color.b,d.color.a or 255))end
 local poseOK=true
 if kind=="enemies" then poseOK=NetricsaPreviewPose.ApplyPanel(panel,ent,row.class,.23) else
  NetricsaPreviewPose.ClearPanel(panel)
  for _,nm in ipairs({"idle","idle01","idle_all","stand","idle_unarmed","walk","fly"})do local seq=ent:LookupSequence(nm);if seq and seq>=0 then ent:ResetSequence(seq);break end end
 end
 local mn,mx=ent:GetRenderBounds();if not mn or not mx or (mx-mn):Length()<.1 then mn,mx=ent:OBBMins(),ent:OBBMaxs()end
 local center=(mn+mx)*.5;local ext=mx-mn
 local radius=math.max(ext.x,ext.y,ext.z,1)*.52
 local distance=radius/math.tan(math.rad(35/2))*1.18
 panel:SetFOV(35);panel:SetLookAt(center);panel:SetCamPos(center+Vector(distance*.78,distance*.57,distance*.13));ent:SetAngles(Angle(0,0,0))
 if kind=="enemies" and poseOK and NetricsaNPCWeaponPreview then pcall(NetricsaNPCWeaponPreview.Refresh,panel,ent,row.class)end
 panel:SetVisible(true)
end
local function stats()
 return string.format("%s: %d\n\n%s: %d / %d\n\n%s: %d / %d\n\n%s: %s",L("ui","score"),NetricsaData.GetTotalScore() or 0,L("ui","kills"),stats_kills or 0,stats_maxEnemies or math.max(stats_totalEnemies or 0,stats_kills or 0),L("ui","secrets"),stats_secrets or 0,stats_secrets_total or 0,L("ui","game_time"),string.ToMinutesSeconds(math.max(0,stats_startTime and CurTime()-stats_startTime or 0)))
end
function J.BuildTab(content,tab)
 local kind;for _,k in ipairs(keys)do if tab==L("tabs",k)then kind=k;break end end
 if not kind then return false end
 local w,h=content:GetWide(),content:GetTall();local s=math.min(w/1650,h/670);local gap=math.max(5,math.floor(16*s));local lw=math.floor(w*.20);local pw=math.floor(w*.27);local rx=lw+pw+gap*2;local rw=w-rx
 content._jackNext=nil;content._jackPrev=nil;content._jackList=nil
 local listbox=vgui.Create("DPanel",content);listbox:SetPos(0,0);listbox:SetSize(lw,h);listbox.Paint=function(self,a,b)draw.RoundedBox(4,0,0,a,b,deep)end
 local left=vgui.Create("DPanel",content);left:SetPos(lw+gap,0);left:SetSize(pw,h);left.Paint=function()end
 local article=vgui.Create("DPanel",content);article:SetPos(rx,0);article:SetSize(rw,h);article.Paint=function(self,a,b)draw.RoundedBox(3,0,0,a,b,navy)end
 local pad=math.max(8,math.floor(23*s));local head=math.max(40,math.floor(h*.20))
 local title=label(article,"","JackoverseTitle",pad,pad,rw-pad*2,head-pad,white,7);title:SetWrap(true)
 local rule=vgui.Create("DPanel",article);rule:SetPos(pad,head);rule:SetSize(rw-pad*2,math.max(2,math.floor(4*s)));rule.Paint=function(self,a,b)surface.SetDrawColor(orange);surface.DrawRect(0,0,a,b)end
 local heading=label(article,tr(3),"JackoverseHeading",pad,head+pad,rw-pad*2,math.max(20,math.floor(32*s)),white,4)
 local bodyY=head+pad+math.max(22,math.floor(37*s))
 local body=rich(article,pad,bodyY,rw-pad*2,h-bodyY-pad,"JackoverseBody")
 label(listbox,tr(4),"JackoverseHeading",pad,5,lw-pad*2,math.max(24,h*.065),white,4)
 if kind=="tactical" or kind=="statistics" then
  title:SetText(tab);heading:SetText(kind=="statistics" and L("tabs","statistics") or tr(4))
  body:SetText(kind=="statistics" and stats() or NetricsaData.LoadDescription("infonetricsa") or "")
  left.Paint=function(self,a,b)draw.RoundedBox(7,0,0,a,b,card);tex(mat("plate"),a*.06,b*.23,a*.88,b*.35);tex(mat("logo"),a*.14,b*.33,a*.72,a*.72/3.88)end
  if kind=="statistics" then RunConsoleCommand("netricsa_check");body.Think=function(self)if (self._tick or 0)<RealTime()then self._tick=RealTime()+1;local t=stats();if self._last~=t then self._last=t;self:SetText(t)end end end end
  return true
 end
 local entries=J.Rows(kind);local list=vgui.Create("DScrollPanel",listbox);list:SetPos(pad*.4,h*.08);list:SetSize(lw-pad*.8,h*.87);scrollStyle(list);content._jackList=list
 local portrait=vgui.Create("DPanel",left);portrait:SetPos(0,0);portrait:SetSize(pw,h*.53)
 portrait.Paint=function(self,a,b)
  draw.RoundedBox(12,0,0,a,b,card)
  if self.previewPath and self.preview and not self.preview:IsError() then NetricsaStaticFrame.Draw(self.previewPath,self.preview,8,8,a-16,b-16)
  elseif not IsValid(self.model) or not self.model:IsVisible() then draw.SimpleText(tr(9),"JackoverseSmall",a/2,b/2,gray,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER) end
 end
 local model=vgui.Create("DModelPanel",portrait);model:SetPos(7,7);model:SetSize(pw-14,h*.53-14);model:SetVisible(false);portrait.model=model
 model.LayoutEntity=function(self,ent) if NetricsaClassic and NetricsaClassic.AnimationEnabled and not NetricsaClassic.AnimationEnabled() then return end;NetricsaUIPause.Animate(self) end
 if NetricsaNPCWeaponPreview then NetricsaNPCWeaponPreview.Install(model) end
 local dataPanel=vgui.Create("DPanel",left);dataPanel:SetPos(0,h*.53+gap);dataPanel:SetSize(pw,h*.47-gap);dataPanel.Paint=function(self,a,b)draw.RoundedBox(6,0,0,a,b,navy)end
 label(dataPanel,kind=="enemies" and tr(1) or tr(2),"JackoverseHeading",pad,3,pw-pad*2,math.max(24,h*.065),white,4)
 local meta=rich(dataPanel,pad,math.max(27,h*.07),pw-pad*2,h*.47-gap-math.max(27,h*.07)-pad,"JackoverseSmall")
 local statusKey=kind=="strategic" and "maps" or kind;local status=NetricsaData.READ_STATUS;status[statusKey]=status[statusKey] or {};local current,selected=1,nil
 local function select(i,clicked)
  if #entries==0 then title:SetText(tr(8));body:SetText("");meta:SetText("");return end
  i=(i-1)%#entries+1;current=i;local row=entries[i];selected=row.class
  local field=({enemies="CurrentEnemy",weapons="CurrentWeapon",strategic="CurrentMap",fractions="CurrentFaction",planets="CurrentPlanet"})[kind];if field then content[field]=row.class end
  if NetricsaClassic and NetricsaClassic.Record then NetricsaClassic.Record(kind,row.class)end
  if not status[statusKey][row.class]then status[statusKey][row.class]=true;NetricsaData.SaveProgress()end
  title:SetText(row.name)
  local fields,prose=J.Split(NetricsaData.LoadDescription(row.class) or "",kind);meta:SetText(fields);body:SetText(prose);body:GotoTextStart();meta:GotoTextStart()
  portrait.preview=nil;portrait.previewPath=nil
  if kind=="enemies" or kind=="weapons" then previewModel(model,row,kind)
  else
   model:SetVisible(false)
   local path=kind=="strategic" and "levels/"..row.class..".png" or kind=="planets" and NetricsaPlanetFrame.Path(row.class) or "ssfractions/"..row.class..".png"
   if path then portrait.previewPath=path;portrait.preview=Material(path,"smooth")end
  end
  if clicked then snd()end
 end
 for i,row in ipairs(entries)do
  local b=vgui.Create("DButton",list);list:AddItem(b);b:Dock(TOP);b:SetTall(math.max(28,math.floor(h*.057)));b:SetText("")
  local l=label(b,row.name,"JackoverseSmall",8,0,1,1,gray,4)
  b.Paint=function(self,a,c) if selected==row.class or self:IsHovered()then surface.SetDrawColor(selected==row.class and navy or card);surface.DrawRect(0,0,a,c)end
   if selected==row.class then surface.SetDrawColor(orange);surface.DrawRect(0,0,3,c)end
   l:SetSize(a-20,c);if not status[statusKey][row.class]then draw.SimpleText("•","JackoverseHeading",a-7,c/2,orange,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)end end
  b.DoClick=function()select(i,true)end
 end
 local wanted=NetricsaClassic and NetricsaClassic.Take and NetricsaClassic.Take(kind)
 if not wanted and kind=="strategic"then wanted=game.GetMap()end
 local first=1;for i,row in ipairs(entries)do if row.class==wanted then first=i;break end end
 select(first,false);content._jackNext=function()select(current+1,true)end;content._jackPrev=function()select(current-1,true)end
 return true
end
function J.BuildFrame(frame,change)
 hook.Remove("Think","NetricsaHotkeys")
 local w,h=frame:GetWide(),frame:GetTall();fonts(h);local head=math.floor(h*.22);local footer=math.max(31,math.floor(h*.048));local side=math.floor(w*.024)
 frame:SetDeleteOnClose(true);frame:SetCursor("arrow")
 local content=vgui.Create("DPanel",frame);content:SetPos(side,head+side*.55);content:SetSize(w-side*2,h-head-footer-side*.8);content.Paint=function()end
 local nw=(w-2*side)/#keys;local navY=head*.63;local navH=head*.24
 frame.Paint=function(self,a,b)
  surface.SetDrawColor(slate);surface.DrawRect(0,0,a,b)
  tex(mat("header"),0,0,a,head)
  local plateW=math.min(a*.33,head*2.7);local plateH=head*.56
  tex(mat("plate"),(a-plateW)/2,-plateH*.04,plateW,plateH)
  local logoW=plateW*.87;local logoH=logoW/3.893
  tex(mat("logo"),(a-logoW)/2,math.max(2,(plateH-logoH)/2),logoW,logoH)
  surface.SetDrawColor(deep);surface.DrawRect(0,b-footer,a,footer)
  draw.SimpleText(tr(10),"JackoverseSmall",a/2,b-footer/2,gray,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
 end
 for i,k in ipairs(keys)do
  local tab=L("tabs",k);button(frame,tab,side+(i-1)*nw,navY,nw,navH,function()NetricsaTabs.SwitchTab(tab)end,function()return _G.NetricsaCurrentTab==tab end)
 end
 local function options(which)local m=DermaMenu();if which=="style"then for name in SortedPairs(STYLES)do m:AddOption(name,function()change("style",name)end)end else for _,code in ipairs({"en","ru","fr","de"})do m:AddOption(code:upper(),function()change("language",code)end)end end;m:Open()end
 local fw=math.max(62,w*.09);button(frame,tr(5),side,h-footer,fw,footer,function()options("style")end)
 button(frame,tr(6),side+fw,h-footer,fw,footer,function()options("language")end)
 button(frame,"<",side+fw*2,h-footer,fw*.60,footer,function()if content._jackPrev then content._jackPrev()end end)
 button(frame,">",w-side-fw*1.6,h-footer,fw*.60,footer,function()if content._jackNext then content._jackNext()end end)
 button(frame,tr(7),w-side-fw,h-footer,fw,footer,function()frame:Close()end)
 local native=frame.Close;frame._codexNativeClose=true
 frame.Close=function(self)if not self._jackClosed then self._jackClosed=true;hook.Run("OnNetricsaClosed")end;native(self)end
 local pressed={};NetricsaUIPause.AddThink("NetricsaJackoverseKeys",function()
  if not IsValid(frame) or not frame:IsVisible() or not J.IsActive()then hook.Remove("Think","NetricsaJackoverseKeys");return end
  local function key(k,fn)local down=input.IsKeyDown(k);if down and not pressed[k] and not gui.IsGameUIVisible() and not gui.IsConsoleVisible()then fn()end;pressed[k]=down end
  key(KEY_F2,function()NetricsaTabs.SwitchTab(L("tabs","statistics"))end)
  key(KEY_F3,function()if content._jackNext then content._jackNext()end end)
  key(KEY_LEFT,function()if content._jackPrev then content._jackPrev()end end)
  key(KEY_RIGHT,function()if content._jackNext then content._jackNext()end end)
  key(KEY_ESCAPE,function()frame:Close()end)
 end)
 return content
end

