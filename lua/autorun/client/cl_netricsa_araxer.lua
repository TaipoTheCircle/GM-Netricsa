if not CLIENT then return end
-- Native Araxer's Bestiary atlas from the user-supplied mod; NETRICSA data/persistence remain authoritative.
NetricsaAraxer=NetricsaAraxer or {}
local S=NetricsaAraxer
local ID="Araxer's Bestiary"
function S.IsActive() return STYLES and STYLES[ID] and NetricsaStyle==STYLES[ID] end
local atlas=Material("netricsa/araxer/bestiary_atlas.png","noclamp")
local ink=Color(56,35,23)
local pale=Color(252,239,210)
local white=Color(255,255,255)
local muted=Color(110,79,52)
local keys={"enemies","weapons","strategic","tactical","fractions","planets","statistics"}
local words={
 en={title="Bestiary",search="Search...",info="Description",preview="Preview",empty="No entries",style="Styles",language="Language",exit="Close",read="Read",unread="Unread"},
 ru={title="Бестиарий",search="Поиск...",info="Описание",preview="Модель",empty="Нет записей",style="Стили",language="Язык",exit="Закрыть",read="Прочитано",unread="Не прочитано"},
 de={title="Bestiarium",search="Suche...",info="Beschreibung",preview="Vorschau",empty="Keine Eintraege",style="Stile",language="Sprache",exit="Schliessen",read="Gelesen",unread="Ungelesen"},
 fr={title="Bestiaire",search="Recherche...",info="Description",preview="Apercu",empty="Aucune entree",style="Styles",language="Langue",exit="Fermer",read="Lu",unread="Non lu"}
}
local function tr(k) return (words[CurrentLang] or words.en)[k] or k end
local sprites={book={0,0,512,384},button={0,400,96,20,3},selected={0,424,96,20,3},hover={0,448,96,20,3},card={100,400,32,32,3},inset={100,436,32,32,3},row={136,400,32,24,3},rowhover={136,428,32,24,3},track={172,400,6,32,2},thumb={180,400,6,20,2},search={190,400,32,20,3},preview={250,400,32,32,4}}
local function quad(x,y,w,h,u,v,uw,vh)
 if w<=0 or h<=0 then return end
 surface.SetMaterial(atlas);surface.SetDrawColor(255,255,255,255)
 surface.DrawTexturedRectUV(x,y,w,h,u/512,v/512,(u+uw)/512,(v+vh)/512)
end
local function sprite(n,x,y,w,h,s)
 local a=sprites[n];local u,v,uw,vh,b=a[1],a[2],a[3],a[4],a[5]
 if not b then quad(x,y,w,h,u,v,uw,vh);return end
 local e=math.min(b*s,w/2,h/2)
 local xs={x,x+e,x+w-e,x+w};local ys={y,y+e,y+h-e,y+h}
 local us={u,u+b,u+uw-b,u+uw};local vs={v,v+b,v+vh-b,v+vh}
 for i=1,3 do for j=1,3 do quad(xs[i],ys[j],xs[i+1]-xs[i],ys[j+1]-ys[j],us[i],vs[j],us[i+1]-us[i],vs[j+1]-vs[j]) end end
end
S.Sprites=sprites
local function fonts(s)
 for name,size in pairs({title=13,body=9,small=8,button=9}) do
  surface.CreateFont("AraxerBestiary_"..name,{font="Consolas",size=math.max(11,math.floor(size*s+.5)),weight=name=="title" and 700 or 500,antialias=false,extended=true})
 end
end
local function label(parent,text,x,y,w,h,font,s,align)
 local l=vgui.Create("DLabel",parent);l:SetPos(x*s,y*s);l:SetSize(w*s,h*s);l:SetText(text);l:SetFont("AraxerBestiary_"..font);l:SetTextColor(ink);l:SetWrap(true);l:SetContentAlignment(align or 5);l:SetMouseInputEnabled(false);return l
end
local function panel(parent,x,y,w,h,s,skin)
 local p=vgui.Create("DPanel",parent);p:SetPos(x*s,y*s);p:SetSize(w*s,h*s)
 p.Paint=function(self,a,b) if skin then sprite(skin,0,0,a,b,s) end end
 return p
end
local function button(parent,text,x,y,w,h,s,fn,active)
 local b=vgui.Create("DButton",parent);b:SetText("");b:SetPos(x*s,y*s);b:SetSize(w*s,h*s)
 b.Paint=function(self,a,c)
  local selected=active and active()
  sprite(selected and "selected" or self:IsHovered() and "hover" or "button",0,0,a,c,s)
  draw.SimpleText(text,"AraxerBestiary_button",a/2,c/2,pale,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
 end
 b.DoClick=function() surface.PlaySound("netricsa/button_ssm_press.wav");fn() end
 return b
end
local function rich(parent,x,y,w,h,s)
 local p=vgui.Create("RichText",parent);p:SetPos(x*s,y*s);p:SetSize(w*s,h*s);p:SetVerticalScrollbarEnabled(true)
 p.PerformLayout=function(self) self:SetFontInternal("AraxerBestiary_body");self:SetFGColor(ink) end
 if p.SetPaintBackgroundEnabled then p:SetPaintBackgroundEnabled(false) end
 return p
end
local function rows(kind)
 local d=NetricsaData or {};local source={}
 if kind=="enemies" then source=d.ENEMIES or {}
 elseif kind=="weapons" then source=d.WEAPONS or {}
 elseif kind=="strategic" then source=d.SAVED_MAPS or {};if next(source)==nil then source={[game.GetMap()]=true} end
 else local pattern=kind=="fractions" and "ssfrac_*.lua" or kind=="planets" and "ss_planet_*.lua"
  if pattern then for _,f in ipairs(file.Find("lua/netricsa/descriptions/"..(CurrentLang or "en").."/"..pattern,"GAME") or {}) do source[string.StripExtension(f)]=true end end
 end
 local out={}
 for class,data in pairs(source) do if type(class)=="string" then out[#out+1]={class=class,data=type(data)=="table" and data or {},name=d.GetEnemyDisplayName(class) or class} end end
 table.sort(out,function(a,b) if a.name==b.name then return a.class<b.class end return a.name<b.name end)
 return out
end
S.Rows=rows
local function stats()
 local found,total=stats_secrets or 0,stats_secrets_total or 0
 local a,b=hook.Run("Netricsa_MapSecrets");if isnumber(a) and isnumber(b) and b>=0 then total=math.floor(b);found=math.Clamp(math.floor(a),0,total) end
 local t=stats_startTime and stats_startTime>0 and math.max(0,CurTime()-stats_startTime) or 0
 return string.format("%s: %d\n\n%s: %d / %d\n\n%s: %d / %d\n\n%s: %s",L("ui","score"),NetricsaData.GetTotalScore() or 0,L("ui","kills"),stats_kills or 0,stats_maxEnemies or math.max(stats_totalEnemies or 0,stats_kills or 0),L("ui","secrets"),found,total,L("ui","game_time"),string.ToMinutesSeconds(t))
end
local upper="АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯ"
local lowerchars="абвгдеёжзийклмнопрстуфхцчшщъыьэюя"
local fold={};local j=1;for c in upper:gmatch("[^\128-\191][\128-\191]*") do fold[c]=lowerchars:sub(j,j+1);j=j+2 end
local function lower(x) return (string.lower(x):gsub("[^\128-\191][\128-\191]*",function(c)return fold[c] or c end)) end
S.Lower=lower
function S.BuildTab(content,tab)
 local kind
 for _,k in ipairs(keys) do if L("tabs",k)==tab then kind=k;break end end
 if not kind then return false end
 local s=content._araxerScale or 1
 if kind=="tactical" or kind=="statistics" then
  label(content,tab,272,18,224,28,"title",s)
  panel(content,20,112,224,216,s,"inset")
  label(content,tr("title"),28,120,208,32,"title",s)
  label(content,tab,28,158,208,60,"body",s)
  panel(content,272,52,224,278,s,"card")
  local t=rich(content,280,60,208,262,s)
  t:SetText(kind=="statistics" and stats() or NetricsaData.LoadDescription("infonetricsa") or "")
  if kind=="statistics" then RunConsoleCommand("netricsa_check");t.Think=function(self) if (self._refresh or 0)<RealTime() then self._refresh=RealTime()+1;local a=stats();if self._last~=a then self._last=a;self:SetText(a) end end end end
  return true
 end
 local entries=rows(kind)
 panel(content,20,112,224,216,s,"inset")
 panel(content,20,88,224,20,s,"search")
 local search=vgui.Create("DTextEntry",content);search:SetPos(25*s,90*s);search:SetSize(214*s,16*s);search:SetFont("AraxerBestiary_body");search:SetTextColor(ink);search:SetDrawBackground(false);search:SetPlaceholderText(tr("search"));search:SetUpdateOnType(true)
 local list=vgui.Create("DScrollPanel",content);list:SetPos(23*s,115*s);list:SetSize(218*s,210*s)
 local bar=list:GetVBar();bar:SetWide(math.max(8,6*s));bar.Paint=function(self,w,h) sprite("track",0,0,w,h,s) end
 bar.btnGrip.Paint=function(self,w,h) sprite("thumb",0,0,w,h,s) end
 if IsValid(bar.btnUp) then bar.btnUp.Paint=function()end end
 if IsValid(bar.btnDown) then bar.btnDown.Paint=function()end end
 local title=label(content,"",272,18,224,28,"title",s)
 local art=panel(content,272,52,104,104,s,"preview")
 local model=vgui.Create("DModelPanel",art);model:SetPos(4*s,4*s);model:SetSize(96*s,96*s);model:SetFOV(40);model:SetMouseInputEnabled(false);model:SetVisible(false)
 model.LayoutEntity=function(self,ent) ent:SetAngles(Angle(0,RealTime()*20%360,0));NetricsaUIPause.Animate(self) end
 local pic=panel(art,4,4,96,96,s);pic.Paint=function(self,w,h)
  if not self.img or self.img:IsError() then return end
  local a,b=self.img:Width(),self.img:Height();local k=math.min(w/math.max(a,1),h/math.max(b,1))
  surface.SetMaterial(self.img);surface.SetDrawColor(255,255,255);surface.DrawTexturedRect((w-a*k)/2,(h-b*k)/2,a*k,b*k)
 end
 local summary=panel(content,384,52,108,104,s,"card")
 local summaryText=label(summary,"",4,4,100,96,"small",s,7)
 local infoCard=panel(content,272,52,224,104,s,"card")
 local infoText=rich(infoCard,5,4,214,96,s);infoCard:SetVisible(false)
 local details=panel(content,280,204,204,126,s,"card")
 local body=rich(details,5,5,194,116,s)
 local indexLabel=label(content,"",20,331,224,20,"small",s,5)
 local current,selected,showInfo=1,nil,false
 local statusKey=kind=="strategic" and "maps" or kind
 local statuses=NetricsaData.READ_STATUS;statuses[statusKey]=statuses[statusKey] or {}
 local function select(i)
  if not entries[i] then return end
  current=i;local row=entries[i];selected=row.class
  local field=({enemies="CurrentEnemy",weapons="CurrentWeapon",strategic="CurrentMap",fractions="CurrentFaction",planets="CurrentPlanet"})[kind]
  if field then content[field]=row.class end
  if NetricsaClassic and NetricsaClassic.Record then NetricsaClassic.Record(kind,row.class) end
  statuses[statusKey][row.class]=true;NetricsaData.SaveProgress()
  title:SetText(row.name)
  local text=(NetricsaData.LoadDescription(row.class) or ""):gsub("\r\n","\n")
  local first,rest=text:match("^([^\n]*)\n(.*)$");if first and string.Trim(first)==string.Trim(row.name) then text=rest:gsub("^%s+","") end
  body:SetText(text);body:GotoTextStart();infoText:SetText(text);infoText:GotoTextStart()
  summaryText:SetText(row.name.."\n\n"..tr("read"))
  pic.img=nil;model:SetVisible(false)
  if NetricsaPreviewPose and NetricsaPreviewPose.ClearPanel then NetricsaPreviewPose.ClearPanel(model)end
  if kind=="enemies" or kind=="weapons" then
   local md
   if kind=="weapons" then md=NetricsaData.WeaponPreviewModel(row.class,row.data.mdl) else md=row.data.mdl;if RF2ResolvePaintedPreview then md=RF2ResolvePaintedPreview(row.class,md) end end
   if md and util.IsValidModel(md) then
    model:SetModel(md);local ent=model:GetEntity()
    if IsValid(ent) then ent:SetSkin(row.data.skin or 0);for j,bg in ipairs(row.data.bodygroups or {}) do ent:SetBodygroup(j-1,bg) end
     NetricsaUtils.FitModel(ent,model)

     if kind=="enemies" and NetricsaPreviewPose then
      NetricsaPreviewPose.ApplyPanel(model,ent,row.class,.23)
     else
     for _,name in ipairs({"idle","Idle","walk","run"}) do local seq=ent:LookupSequence(name);if seq and seq>=0 then ent:ResetSequence(seq);break end end
     end
     model:SetVisible(true)
    end
   end
   if not model:IsVisible() then pic.img=Material("entities/"..row.class..".png","noclamp") end
  else local path=kind=="strategic" and "levels/"..row.class..".png" or kind=="planets" and NetricsaPlanetFrame.Path(row.class) or "ssfractions/"..row.class..".png";if path then pic.img=Material(path,"noclamp") end end
  indexLabel:SetText(i.." / "..#entries)
 end
 local function rebuild()
  list:Clear()
  local query=lower(search:GetValue() or "")
  for i,row in ipairs(entries) do
   if query=="" or string.find(lower(row.name),query,1,true) or string.find(lower(row.class),query,1,true) then
    local b=vgui.Create("DButton",list);list:AddItem(b);b:Dock(TOP);b:DockMargin(0,0,0,1*s);b:SetTall(22*s);b:SetText("")
    local l=label(b,row.name,6,0,190,22,"body",s,4)
    b.Paint=function(self,w,h)
     if row.class==selected then sprite("row",0,0,w,h,s) elseif self:IsHovered() then sprite("rowhover",0,0,w,h,s) end
     if not statuses[statusKey][row.class] then draw.SimpleText("!","AraxerBestiary_button",w-8*s,h/2,muted,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER) end
     l:SetWide(w-18*s)
    end
    b.DoClick=function()surface.PlaySound("netricsa/button_ssm_press.wav");select(i) end
   end
  end
 end
 search.OnValueChange=rebuild
 local wanted=NetricsaClassic and NetricsaClassic.Take and NetricsaClassic.Take(kind)
 if not wanted and kind=="strategic" then wanted=game.GetMap() end
 local first=1;for i,row in ipairs(entries) do if row.class==wanted then first=i;break end end
 if #entries>0 then select(first) else title:SetText(tr("empty")) end
 rebuild()
 button(content,tr("info"),280,164,204,20,s,function()showInfo=not showInfo;infoCard:SetVisible(showInfo);art:SetVisible(not showInfo);summary:SetVisible(not showInfo) end,function()return showInfo end)
 button(content,"<",280,332,96,20,s,function()if #entries>0 then select((current-2)%#entries+1) end end)
 button(content,">",384,332,100,20,s,function()if #entries>0 then select(current%#entries+1) end end)
 return true
end
function S.BuildFrame(frame,change)
 hook.Remove("Think","NetricsaHotkeys")
 local w,h=frame:GetWide(),frame:GetTall()
 local s=math.min(w*.96/512,h*.94/384)
 local bx,by=(w-512*s)/2,(h-384*s)/2
 fonts(s);frame:SetDeleteOnClose(true);frame:SetCursor("arrow")
 local book=panel(frame,bx/s,by/s,512,384,s,"book")
 local content=panel(book,0,0,512,384,s);content._araxerScale=s
 frame.Paint=function(self,a,b)surface.SetDrawColor(0,0,0,205);surface.DrawRect(0,0,a,b)end
 label(book,tr("title"),20,16,224,18,"title",s)
 -- Compact two-column navigation on the left page, matching the original book spread.
 for i,k in ipairs(keys) do
  local x=20+((i-1)%4)*56;local y=38+math.floor((i-1)/4)*23
  local short=({en={"Enemies","Weapons","Maps","Tactics","Factions","Planets","Stats"},ru={"Враги","Оружие","Карты","Тактика","Фракции","Планеты","Стат."},de={"Gegner","Waffen","Karten","Taktik","Fraktion","Planeten","Statistik"},fr={"Ennemis","Armes","Cartes","Tactique","Factions","Planetes","Stats"}})[CurrentLang] or {"Enemies","Weapons","Maps","Tactics","Factions","Planets","Stats"}
  local text=short[i]
  -- Long translated tab names use wrapped labels rather than clipping.
  local b=button(book,"",x,y,54,21,s,function()NetricsaTabs.SwitchTab(L("tabs",k))end,function()return _G.NetricsaCurrentTab==L("tabs",k) end)
  local l=label(b,text,2,1,50,19,"small",s,5);l:SetTextColor(pale)
 end
 local function options(which)
  local menu=DermaMenu()
  if which=="style" then for name in SortedPairs(STYLES) do menu:AddOption(name,function()change("style",name)end)end
  else for _,code in ipairs({"en","ru","fr","de"}) do menu:AddOption(code:upper(),function()change("language",code)end)end end
  menu:Open()
 end
 button(book,tr("style"),20,354,70,20,s,function()options("style")end)
 button(book,tr("language"),94,354,72,20,s,function()options("language")end)
 button(book,tr("exit"),392,354,92,20,s,function()frame:Close()end)
 -- Content is interactive, but its transparent background doesn't cover the controls.
 for _,p in ipairs(book:GetChildren()) do if p~=content then p:MoveToFront() end end
 local nativeClose=frame.Close;frame._codexNativeClose=true
 frame.Close=function(self) if not self._araxerClosed then self._araxerClosed=true;hook.Run("OnNetricsaClosed") end;nativeClose(self) end
 local pressed={}
 NetricsaUIPause.AddThink("NetricsaAraxerKeys",function()
  if not IsValid(frame) or not frame:IsVisible() or not S.IsActive() then hook.Remove("Think","NetricsaAraxerKeys");return end
  local function key(k,fn)local down=input.IsKeyDown(k);if down and not pressed[k] and not gui.IsGameUIVisible() and not gui.IsConsoleVisible() then fn()end;pressed[k]=down end
  key(KEY_ESCAPE,function()frame:Close()end)
  key(KEY_F2,function()NetricsaTabs.SwitchTab(L("tabs","statistics"))end)
 end)
 return content
end

