if not CLIENT then return end
NetricsaOblivion=NetricsaOblivion or {}
local B=NetricsaOblivion
local keys={"tactical","strategic","weapons","enemies","fractions","planets","statistics"}
function B.IsActive() return (not NetricsaOriginalInterfaceEnabled or NetricsaOriginalInterfaceEnabled()) and STYLES and STYLES.Oblivion and NetricsaStyle==STYLES.Oblivion end
local ink=Color(64,39,23)
local rust=Color(117,51,29)
local muted=Color(113,81,48)
local paper=Color(226,202,157)
local book=Material("netricsa/oblivion/book_background.png","smooth")
local words={
 en={"Field journal","Table of contents","No entries","Drawing illustration...","Illustration unavailable","Styles","Language","Close book","Previous page","Next page","Bestiary","Arms"},
 ru={"Полевой журнал","Оглавление","Нет записей","Создание рисунка…","Нет иллюстрации","Стили","Язык","Закрыть книгу","Предыдущая страница","Следующая страница","Бестиарий","Оружие"},
 de={"Feldjournal","Inhaltsverzeichnis","Keine Einträge","Zeichnung wird erstellt…","Keine Abbildung","Stile","Sprache","Buch schließen","Vorherige Seite","Nächste Seite","Bestiarium","Waffen"},
 fr={"Journal de terrain","Sommaire","Aucune entrée","Création du dessin…","Illustration indisponible","Styles","Langue","Fermer le livre","Page précédente","Page suivante","Bestiaire","Armes"}
}
local function tr(i) return (words[CurrentLang] or words.en)[i] end
local function snd(name) surface.PlaySound("netricsa/oblivion/"..name..".wav") end
local function pageTurn() snd("itm_book_pageturn_0"..math.random(1,3)) end
local function setFont(n,size,bold,italic)
 surface.CreateFont("OblivionBook"..n,{font="Georgia",size=math.max(12,math.floor(size)),weight=bold and 600 or 400,italic=italic or false,extended=true})
end
local function label(parent,text,font,x,y,w,h,align)
 local l=vgui.Create("DLabel",parent);l:SetText(text);l:SetFont(font);l:SetTextColor(ink);l:SetPos(x,y);l:SetSize(w,h);l:SetWrap(true);l:SetContentAlignment(align or 7);return l
end
local function button(parent,text,x,y,w,h,click,selected)
 local b=vgui.Create("DButton",parent)
 b:SetText("");b:SetPos(x,y);b:SetSize(w,h)
 b.Paint=function(self,a,c)
  local active=selected and selected()
  if active or self:IsHovered() then draw.RoundedBox(3,0,0,a,c,Color(111,67,35,active and 62 or 35)) end
  draw.SimpleText(text,"OblivionBookNav",a/2,c/2,active and rust or ink,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
 end
 b.DoClick=click;return b
end
function B.FitArtwork(m,w,h,uv,aspect)
 local mw,mh=m:Width(),m:Height()
 if uv then
  mw=mw*(uv[3]-uv[1]);mh=mh*(uv[4]-uv[2])
 elseif aspect then mw,mh=aspect,1 end
 local q=math.min(w/math.max(1,mw),h/math.max(1,mh))
 return (w-mw*q)/2,(h-mh*q)/2,mw*q,mh*q
end
local function imagePanel(self,w,h)
 if not self.payload and not self.preview then return end
 local m,done,rendered,uv
 if self.payload then
  local codex=NetricsaShatterverse
  if codex and type(codex.BookImage)=="function" then m,done,rendered,uv=codex.BookImage(self.payload)
  else m=Material("entities/"..self.payload.class..".png","smooth");if m:IsError() then m=nil end;done=true end
 else m=self.preview;done=true end
 if not m then draw.SimpleText(done and tr(5) or tr(4),"OblivionBookSmall",w/2,h/2,muted,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER);return end
 if self.preview and self.previewPath then
  NetricsaStaticFrame.Draw(self.previewPath,m,w*.03,h*.03,w*.94,h*.94);return
 end
 local x,y,a,b=B.FitArtwork(m,w*.94,h*.94,uv,self.previewAspect);x=x+w*.03;y=y+h*.03
 surface.SetMaterial(m)
 if rendered then
  surface.SetDrawColor(255,255,255)
  render.OverrideBlend(true,BLEND_ONE,BLEND_ONE_MINUS_SRC_ALPHA,BLENDFUNC_ADD,BLEND_ONE,BLEND_ONE_MINUS_SRC_ALPHA,BLENDFUNC_ADD)
  local ok,err=xpcall(function()
   if uv then surface.DrawTexturedRectUV(x,y,a,b,uv[1],uv[2],uv[3],uv[4]) else surface.DrawTexturedRect(x,y,a,b) end
  end,debug.traceback)
  render.OverrideBlend(false)
  if not ok then ErrorNoHalt("[Netricsa Book] "..tostring(err).."\n") end
 else
  surface.SetDrawColor(255,255,255)
  surface.DrawTexturedRect(x,y,a,b)
 end
end
local function rows(kind)
 local d=NetricsaData or {};local source={}
 if kind=="enemies" then source=d.ENEMIES or {}
 elseif kind=="weapons" then source=d.WEAPONS or {}
 elseif kind=="strategic" then source=d.SAVED_MAPS or {};if next(source)==nil then source[game.GetMap()]=true end
 else local pattern=kind=="fractions" and "ssfrac_*.lua" or kind=="planets" and "ss_planet_*.lua"
  if pattern then for _,f in ipairs(file.Find("lua/netricsa/descriptions/"..(CurrentLang or "en").."/"..pattern,"GAME") or {}) do source[string.StripExtension(f)]=true end end
 end
 local out={}
 for class,data in pairs(source) do if type(class)=="string" then out[#out+1]={class=class,data=type(data)=="table" and data or {},name=d.GetEnemyDisplayName(class) or class} end end
 table.sort(out,function(a,b) if a.name==b.name then return a.class<b.class end return a.name<b.name end)
 return out
end
local function statText()
 local found,total=stats_secrets or 0,stats_secrets_total or 0
 local a,b=hook.Run("Netricsa_MapSecrets")
 if isnumber(a) and isnumber(b) and b>=0 then total=math.floor(b);found=math.Clamp(math.floor(a),0,total) end
 local t=stats_startTime and stats_startTime>0 and math.max(0,CurTime()-stats_startTime) or 0
 return string.format("%s: %d\n\n%s: %d / %d\n\n%s: %d / %d\n\n%s: %s",L("ui","score"),NetricsaData.GetTotalScore() or 0,L("ui","kills"),stats_kills or 0,stats_maxEnemies or math.max(stats_totalEnemies or 0,stats_kills or 0),L("ui","secrets"),found,total,L("ui","game_time"),string.ToMinutesSeconds(t))
end
function B.BuildTab(content,tab)
 local kind
 for _,k in ipairs(keys) do if tab==L("tabs",k) then kind=k;break end end
 if not kind then return false end
 local w,h=content:GetWide(),content:GetTall()
 local half=w*.47;local right=w*.55;local rw=w-right
 local head=math.floor(h*.12)
 local title=label(content,tab,"OblivionBookTitle",right,3,rw,head,8)
 local body=vgui.Create("RichText",content)
 body:SetPos(right,head+8);body:SetSize(rw,h-head-37)
 body.PerformLayout=function(self) self:SetFontInternal("OblivionBookBody");self:SetFGColor(ink) end
 body:SetVerticalScrollbarEnabled(true)
 if body.SetPaintBackgroundEnabled then body:SetPaintBackgroundEnabled(false) end
 content._bookNext=nil;content._bookPrev=nil
 if kind=="tactical" or kind=="statistics" then
  label(content,tr(1),"OblivionBookTitle",0,h*.30,half,h*.16,5)
  label(content,tab,"OblivionBookBody",0,h*.45,half,h*.1,5)
  body:SetText(kind=="statistics" and statText() or NetricsaData.LoadDescription("infonetricsa") or "")
  if kind=="statistics" then RunConsoleCommand("netricsa_check");body.Think=function(self) if (self._updated or 0)<RealTime() then self._updated=RealTime()+1;local s=statText();if s~=self._last then self._last=s;self:SetText(s) end end end end
  return true
 end
 local entries=rows(kind)
 label(content,tr(2),"OblivionBookHeading",0,0,half,h*.065,8)
 local list=vgui.Create("DScrollPanel",content)
 list:SetPos(0,h*.075);list:SetSize(half,h*.31)
 local bar=list:GetVBar();bar:SetWide(7)
 bar.Paint=function(self,a,b) surface.SetDrawColor(116,77,43,42);surface.DrawRect(2,0,a-4,b) end
 bar.btnGrip.Paint=function(self,a,b) surface.SetDrawColor(116,77,43,170);surface.DrawRect(1,0,a-2,b) end
 local art=vgui.Create("DPanel",content);art:SetPos(0,h*.4);art:SetSize(half,h*.52);art.Paint=imagePanel
 local current,selected=0,nil
 local statusKey=kind=="strategic" and "maps" or kind
 local statuses=NetricsaData.READ_STATUS;statuses[statusKey]=statuses[statusKey] or {}
 local indexLabel=label(content,"","OblivionBookSmall",0,h*.94,half,h*.05,5)
 local function select(i,turn)
  if #entries==0 then title:SetText(tr(3));body:SetText("");return end
  i=(i-1)%#entries+1;current=i;local row=entries[i];selected=row.class
  local currentField=({enemies="CurrentEnemy",weapons="CurrentWeapon",strategic="CurrentMap",fractions="CurrentFaction",planets="CurrentPlanet"})[kind]
  if currentField then content[currentField]=row.class end
  if NetricsaClassic and NetricsaClassic.Record then NetricsaClassic.Record(kind,row.class) end
  statuses[statusKey][row.class]=true;NetricsaData.SaveProgress()
  title:SetText(row.name)
  local s=(NetricsaData.LoadDescription(row.class) or ""):gsub("\r\n","\n")
  local first,rest=s:match("^([^\n]*)\n(.*)$");if first and string.Trim(first)==string.Trim(row.name) then s=rest:gsub("^%s+","") end
  body:SetText(s);body:GotoTextStart()
  art.payload=nil;art.preview=nil;art.previewAspect=nil;art.previewPath=nil
  if kind=="enemies" or kind=="weapons" then
   local codex=NetricsaShatterverse
   if codex and type(codex.Payload)=="function" then
    art.payload=codex.Payload(kind,row.class,row.data)
    art.payload.key=art.payload.key.."|OblivionInkColour2";art.payload.ink=true
   else art.payload={class=row.class,kind=kind,key=row.class.."|OblivionInkColour2",mdl=kind=="weapons" and NetricsaData.WeaponPreviewModel(row.class,row.data.mdl) or row.data.mdl,skin=row.data.skin or 0,groups={}} end
  elseif kind=="strategic" then local path="levels/"..row.class..".png";local m=Material(path,"smooth");if not m:IsError() then art.preview=m;art.previewPath=path end
  else local path=kind=="planets" and NetricsaPlanetFrame.Path(row.class) or "ssfractions/"..row.class..".png";local m=Material(path,"smooth");if not m:IsError() then art.preview=m;art.previewPath=path;if kind=="planets" then art.previewAspect=NetricsaPlanetFrame.Aspect(path,m) end end end
  indexLabel:SetText(tostring(i).." / "..tostring(#entries))
  if turn then pageTurn() end
 end
 for i,row in ipairs(entries) do
  local b=vgui.Create("DButton",list);list:AddItem(b);b:Dock(TOP);b:SetTall(math.max(25,h*.055));b:SetText("")
  local l=label(b,row.name,"OblivionBookBody",9,0,1,1,4);l:SetMouseInputEnabled(false)
  b.Paint=function(self,a,c)
   if selected==row.class or self:IsHovered() then draw.RoundedBox(2,0,0,a,c,Color(119,74,38,selected==row.class and 57 or 27)) end
   l:SetSize(a-24,c);l:SetTextColor(selected==row.class and rust or ink)
   if not statuses[statusKey][row.class] then draw.SimpleText("•","OblivionBookNav",a-8,c*.5,rust,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER) end
  end
  b.DoClick=function() select(i,true) end
 end
 local first=1
 local wanted=NetricsaClassic and NetricsaClassic.Take and NetricsaClassic.Take(kind)
 if not wanted and kind=="strategic" then wanted=game.GetMap() end
 for i,row in ipairs(entries) do if row.class==wanted then first=i;break end end
 select(first,false)
 content._bookNext=function() select(current+1,true) end
 content._bookPrev=function() select(current-1,true) end
 return true
end
function B.BuildFrame(frame,change)
 hook.Remove("Think","NetricsaHotkeys")
 local w,h=frame:GetWide(),frame:GetTall()
 local bh=math.min(h*.91,w*.94*850/1151);local bw=bh*1151/850
 local bx,by=(w-bw)/2,(h-bh)/2
 setFont("Title",bh*.044,true,false);setFont("Heading",bh*.03,true,true);setFont("Body",bh*.023,false,false);setFont("Nav",bh*.022,true,false);setFont("Small",bh*.018,false,true)
 frame:SetDeleteOnClose(true);frame:SetCursor("arrow")
 local content=vgui.Create("DPanel",frame)
 content:SetPos(bx+bw*.057,by+bh*.15);content:SetSize(bw*.883,bh*.735);content.Paint=function()end
 frame.Paint=function(self,a,b)
  surface.SetDrawColor(19,13,9,245);surface.DrawRect(0,0,a,b)
  if not book:IsError() then surface.SetMaterial(book);surface.SetDrawColor(255,255,255);surface.DrawTexturedRect(bx,by,bw,bh) else draw.RoundedBox(4,bx,by,bw,bh,paper) end
  draw.SimpleText(tr(1),"OblivionBookSmall",bx+bw*.055,by+bh*.063,muted,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
  surface.SetDrawColor(119,80,48,140);surface.DrawRect(bx+bw*.052,by+bh*.116,bw*.89,1)
  surface.DrawRect(bx+bw*.052,by+bh*.902,bw*.89,1)
 end
 local nw=bw*.89/#keys
 for i,k in ipairs(keys) do
  local tab=L("tabs",k);button(frame,tab,bx+bw*.055+(i-1)*nw,by+bh*.082,nw,bh*.040,function() pageTurn();NetricsaTabs.SwitchTab(tab) end,function()return _G.NetricsaCurrentTab==tab end)
 end
 local function options(which)
  local menu=DermaMenu()
  if which=="style" then for name in SortedPairs(STYLES) do menu:AddOption(name,function() change("style",name) end) end
  else for _,code in ipairs({"en","ru","fr","de"}) do menu:AddOption(code:upper(),function() change("language",code) end) end end
  menu:Open()
 end
 local footer=by+bh*.911;local fw=bw*.12
 button(frame,tr(6),bx+bw*.05,footer,fw,bh*.045,function()options("style")end)
 button(frame,tr(7),bx+bw*.17,footer,fw,bh*.045,function()options("language")end)
 button(frame,"‹",bx+bw*.425,footer,bw*.065,bh*.045,function()if content._bookPrev then content._bookPrev() end end)
 button(frame,"›",bx+bw*.51,footer,bw*.065,bh*.045,function()if content._bookNext then content._bookNext() end end)
 button(frame,tr(8),bx+bw*.733,footer,bw*.215,bh*.045,function()frame:Close()end)
 local nativeClose=frame.Close
 frame._codexNativeClose=true
 frame.Close=function(self) if not self._bookClosed then self._bookClosed=true;snd("itm_book_close");hook.Run("OnNetricsaClosed") end;nativeClose(self) end
 local pressed={}
 NetricsaUIPause.AddThink("NetricsaOblivionKeys",function()
  if not IsValid(frame) or not frame:IsVisible() or not B.IsActive() then hook.Remove("Think","NetricsaOblivionKeys");return end
  local function key(k,fn) local down=input.IsKeyDown(k);if down and not pressed[k] and not gui.IsGameUIVisible() and not gui.IsConsoleVisible() then fn() end;pressed[k]=down end
  key(KEY_F2,function()NetricsaTabs.SwitchTab(L("tabs","statistics"))end)
  key(KEY_F3,function()if content._bookNext then content._bookNext()end end)
  key(KEY_LEFT,function()if content._bookPrev then content._bookPrev()end end)
  key(KEY_RIGHT,function()if content._bookNext then content._bookNext()end end)
  key(KEY_ESCAPE,function()frame:Close()end)
 end)
 snd("itm_book_open")
 return content
end
