if not CLIENT then return end
-- I Hate Running Backwards-inspired catalogue. Layout is adapted from the supplied reference;
-- the original game is not installed, so the background and UI strips are newly drawn analogues.
NetricsaIHRB=NetricsaIHRB or {}
local I=NetricsaIHRB
local styleKey="I Hate Running Backwards"
local keys={"tactical","strategic","weapons","enemies","fractions","planets","statistics"}
function I.IsActive()return STYLES and STYLES[styleKey] and NetricsaStyle==STYLES[styleKey]end
local red=Color(220,43,51);local white=Color(255,255,250);local muted=Color(205,204,193);local dark=Color(6,6,7,175)
local loc={en={"Back","Styles","Language","Search...","No entries","MISSION BRIEFING","LEVEL","READ"},ru={"Назад","Стили","Язык","Поиск...","Нет записей","ЗАДАНИЕ","УРОВЕНЬ","ПРОЧИТАНО"},fr={"Retour","Styles","Langue","Recherche...","Aucune entrée","MISSION","NIVEAU","LU"},de={"Zurück","Stile","Sprache","Suche...","Keine Einträge","MISSION","LEVEL","GELESEN"}}
local function tr(i)return (loc[CurrentLang]or loc.en)[i]end
local mats={}
local function material(n)if not mats[n]then mats[n]=Material("netricsa/ihrb/"..n..".png","noclamp smooth")end return mats[n]end
local function texture(n,x,y,w,h,c)surface.SetMaterial(material(n));surface.SetDrawColor(c or white);surface.DrawTexturedRect(x,y,w,h)end
local function rect(x,y,w,h,c)surface.SetDrawColor(c);surface.DrawRect(x,y,w,h)end
local function label(p,t,x,y,w,h,font,s,c,a)
 local l=vgui.Create("DLabel",p);l:SetPos(x*s,y*s);l:SetSize(w*s,h*s);l:SetText(t);l:SetFont("IHRB_"..font);l:SetTextColor(c or white);l:SetContentAlignment(a or 4);l:SetWrap(true);l:SetMouseInputEnabled(false);return l
end
local function panel(parent,x,y,w,h,s,paint)
 local p=vgui.Create("DPanel",parent);p:SetPos(x*s,y*s);p:SetSize(w*s,h*s);p.Paint=paint or function()end;return p
end
local function fonts(s)
 local spec={logo={27,1000,"Arial Black"},title={23,1000,"Arial Black"},nav={13,950,"Arial Black"},navSmall={11,950,"Arial Black"},body={13,900,"Arial Black"},small={11,750,"Arial"},back={18,1000,"Arial Black"},badge={10,950,"Arial Black"}}
 for name,v in pairs(spec)do surface.CreateFont("IHRB_"..name,{font=v[3],size=math.max(10,math.floor(v[1]*s+.5)),weight=v[2],extended=true,antialias=true})end
end
local upper="АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯ";local lowerchars="абвгдеёжзийклмнопрстуфхцчшщъыьэюя"
local lowerMap,upperMap={},{};local q=1
for c in upper:gmatch("[^\128-\191][\128-\191]*")do local l=lowerchars:sub(q,q+1);lowerMap[c]=l;upperMap[l]=c;q=q+2 end
for a,b in pairs({["À"]="à",["Â"]="â",["Ä"]="ä",["Ç"]="ç",["É"]="é",["È"]="è",["Ê"]="ê",["Ë"]="ë",["Î"]="î",["Ï"]="ï",["Ô"]="ô",["Ö"]="ö",["Ù"]="ù",["Û"]="û",["Ü"]="ü",["Œ"]="œ"})do lowerMap[a]=b;upperMap[b]=a end
local function lower(t)return string.lower(t):gsub("[^\128-\191][\128-\191]*",function(c)return lowerMap[c]or c end)end
local function caps(t)return string.upper(t):gsub("[^\128-\191][\128-\191]*",function(c)return upperMap[c]or c end)end
I.Lower=lower
local function fitText(t,font,small,w)
 surface.SetFont("IHRB_"..font);if surface.GetTextSize(t)>w then return "IHRB_"..small end;return "IHRB_"..font
end
local function button(p,t,x,y,w,h,s,click,active,accent)
 local b=vgui.Create("DButton",p);b:SetText("");b:SetPos(x*s,y*s);b:SetSize(w*s,h*s)
 b.Paint=function(self,a,c)
  local selected=active and active();if selected then texture("selected_strip",0,1*s,a,c-2*s)elseif self:IsHovered()then rect(1,2,a-2,c-4,Color(205,30,42,70))end
  local name=caps(t);draw.SimpleText(name,fitText(name,"nav","navSmall",a-7*s),a/2,c/2,accent and red or white,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
 end
 b.DoClick=click;return b
end
local function rich(p,x,y,w,h,s)
 local r=vgui.Create("RichText",p);r:SetPos(x*s,y*s);r:SetSize(w*s,h*s);r:SetVerticalScrollbarEnabled(true);r.PerformLayout=function(self)self:SetFontInternal("IHRB_body");self:SetFGColor(white)end
 if r.SetPaintBackgroundEnabled then r:SetPaintBackgroundEnabled(false)end;return r
end
local function rows(kind)
 local d=NetricsaData or {};local source={}
 if kind=="enemies" then source=d.ENEMIES or {}
 elseif kind=="weapons"then source=d.WEAPONS or {}
 elseif kind=="strategic"then for k,v in pairs(d.SAVED_MAPS or {})do source[k]=v end;source[game.GetMap()]=source[game.GetMap()]or true
 else local pattern=kind=="fractions"and "ssfrac_*.lua"or kind=="planets"and "ss_planet_*.lua";if pattern then for _,f in ipairs(file.Find("lua/netricsa/descriptions/"..(CurrentLang or "en").."/"..pattern,"GAME")or {})do source[string.StripExtension(f)]=true end end end
 local out={};for c,v in pairs(source)do if type(c)=="string"then out[#out+1]={class=c,data=type(v)=="table"and v or {},name=d.GetEnemyDisplayName(c)or c}end end
 table.sort(out,function(a,b)if kind=="strategic"and(a.class==game.GetMap()or b.class==game.GetMap())and a.class~=b.class then return a.class==game.GetMap()end;return a.name==b.name and a.class<b.class or a.name<b.name end);return out
end
I.Rows=rows
local function stats()
 local found,total=stats_secrets or 0,stats_secrets_total or 0;local a,b=hook.Run("Netricsa_MapSecrets");if isnumber(a)and isnumber(b)and b>=0 then total=math.floor(b);found=math.Clamp(math.floor(a),0,total)end
 local t=stats_startTime and stats_startTime>0 and math.max(0,CurTime()-stats_startTime)or 0
 return string.format("%s: %d\n\n%s: %d / %d\n\n%s: %d / %d\n\n%s: %s",L("ui","score"),NetricsaData.GetTotalScore()or 0,L("ui","kills"),stats_kills or 0,stats_maxEnemies or math.max(stats_totalEnemies or 0,stats_kills or 0),L("ui","secrets"),found,total,L("ui","game_time"),string.ToMinutesSeconds(t))
end
local function modelFor(row,kind)
 if kind=="weapons"then return NetricsaData.WeaponPreviewModel(row.class,row.data.mdl)end
 local md=row.data.mdl;if RF2ResolvePaintedPreview then md=RF2ResolvePaintedPreview(row.class,md)end;return md
end
local function assetFor(row,kind)
 if kind=="strategic"then return "levels/"..row.class..".png"
 elseif kind=="fractions"then return "ssfractions/"..row.class..".png"
 elseif kind=="planets"then return NetricsaPlanetFrame and NetricsaPlanetFrame.Path(row.class)or "ssplanets/"..row.class..".png"
 else return "entities/"..row.class..".png"end
end
local function drawFit(m,w,h,pad)
 if not m or m:IsError()then return end;pad=pad or 0;local a,b=math.max(1,m:Width()),math.max(1,m:Height());local f=math.min((w-2*pad)/a,(h-2*pad)/b);surface.SetMaterial(m);surface.SetDrawColor(255,255,255);surface.DrawTexturedRect((w-a*f)/2,(h-b*f)/2,a*f,b*f)
end
function I.FitPreview(ent,p)
 if not IsValid(ent)then return end;ent:SetModelScale(1,0);local mn,mx=ent:GetRenderBounds()
 if ent.GetModelRenderBounds then local lo,hi=ent:GetModelRenderBounds();if lo and hi then mn=Vector(math.min(mn.x,lo.x),math.min(mn.y,lo.y),math.min(mn.z,lo.z));mx=Vector(math.max(mx.x,hi.x),math.max(mx.y,hi.y),math.max(mx.z,hi.z))end end
 local ex=math.max(math.abs(mn.x),math.abs(mx.x));local ey=math.max(math.abs(mn.y),math.abs(mx.y));local h=math.max(1,mx.z-mn.z);local extent=math.max(1,2*ex,2*ey,h);local scale=math.Clamp(120/extent,.005,3);ent:SetModelScale(scale,0)
 local radius=math.max(1,math.sqrt(ex*ex+ey*ey)*scale);local rz=math.max(1,h*.5*scale);local fov=38;local tx=math.tan(math.rad(fov)*.5);local ty=tx/math.max(.01,p:GetWide()/math.max(1,p:GetTall()));local dist=radius+math.max(radius/tx,rz/ty)/.90;local focus=Vector(0,0,(mn.z+mx.z)*.5*scale);p:SetFOV(fov);p:SetLookAt(focus);p:SetCamPos(focus+Vector(dist,0,0))
end
function I.BuildTab(content,tab)
 local kind;for _,k in ipairs(keys)do if L("tabs",k)==tab then kind=k;break end end;if not kind then return false end
 local s=content._ihrbScale or 1;content._ihrbPrev=nil;content._ihrbNext=nil
 if kind=="tactical"or kind=="statistics"then
  local left=panel(content,0,0,453,415,s,function(self,w,h)rect(0,0,w,h,Color(10,10,9,79))end)
  local right=panel(content,477,0,475,415,s,function(self,w,h)rect(0,0,w,h,Color(10,10,9,68))end)
  panel(left,0,0,453,36,s,function(self,w,h)texture("title_strip",0,0,w,h)end);label(left,caps(tab),12,1,429,34,"title",s,white,4)
  local t=rich(left,10,42,431,364,s);t:SetText(kind=="statistics"and stats()or NetricsaData.LoadDescription("infonetricsa")or "")
  panel(right,0,0,475,36,s,function(self,w,h)texture("title_strip",0,0,w,h)end);label(right,kind=="tactical"and tr(6)or caps(tab),12,1,451,34,"title",s,white,4)
  label(right,tr(7)..": "..game.GetMap(),13,44,449,36,"nav",s,white)
  if kind=="tactical"then local briefing=rich(right,13,86,449,315,s);briefing:SetText(NetricsaData.LoadDescription(game.GetMap())or "")
  else RunConsoleCommand("netricsa_check");t.Think=function(self)if(self._refresh or 0)<RealTime()then self._refresh=RealTime()+1;local v=stats();if self._last~=v then self._last=v;self:SetText(v)end end end end
  return true
 end
 local entries=rows(kind);local search=vgui.Create("DTextEntry",content);search:SetPos(0,0);search:SetSize(446*s,22*s);search:SetFont("IHRB_small");search:SetTextColor(white);search:SetPlaceholderText(tr(4));search:SetUpdateOnType(true);search:SetDrawBackground(false)
 search.Paint=function(self,w,h)rect(0,0,w,h,Color(5,5,5,120));if (self:GetValue()or "")=="" and not self:HasFocus()then draw.SimpleText(tr(4),"IHRB_small",4*s,h/2,muted,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)else self:DrawTextEntryText(white,red,white)end end
 local list=vgui.Create("DScrollPanel",content);list:SetPos(0,28*s);list:SetSize(454*s,372*s);local scroll=list:GetVBar();scroll:SetWide(7*s);scroll.Paint=function(self,w,h)rect(0,0,w,h,Color(3,3,3,70))end;scroll.btnGrip.Paint=function(self,w,h)rect(0,0,w,h,Color(172,29,38,210))end;if IsValid(scroll.btnUp)then scroll.btnUp.Paint=function()end end;if IsValid(scroll.btnDown)then scroll.btnDown.Paint=function()end end
 local canvas=list:GetCanvas();local art=panel(content,477,0,475,194,s);local model=vgui.Create("DModelPanel",art);model:SetPos(4*s,0);model:SetSize(467*s,194*s);model:SetVisible(false);model:SetFOV(38);model:SetMouseInputEnabled(true)
 model.LayoutEntity=function(self,ent)
  local yaw=self._ihrbYaw or -22;if self._drag then yaw=yaw+(gui.MouseX()-self._dragX)*.4 else yaw=yaw+RealTime()*12 end;ent:SetAngles(Angle(0,yaw%360,0));NetricsaUIPause.Animate(self)
 end
 model.OnMousePressed=function(self,c)if c==MOUSE_LEFT then self._ihrbYaw=(self._ihrbYaw or -22)+RealTime()*12;self._drag=true;self._dragX=gui.MouseX();self:MouseCapture(true)end end
 model.OnMouseReleased=function(self,c)if c==MOUSE_LEFT and self._drag then self._ihrbYaw=(self._ihrbYaw or -22)+(gui.MouseX()-self._dragX)*.4-RealTime()*12;self._drag=nil;self:MouseCapture(false)end end
 if NetricsaNPCWeaponPreview then NetricsaNPCWeaponPreview.Install(model)end
 local photo=panel(art,10,0,455,194,s);photo.Paint=function(self,w,h)drawFit(self.img,w,h,2*s)end;photo:SetMouseInputEnabled(false)
 panel(content,477,198,475,35,s,function(self,w,h)texture("title_strip",0,0,w,h)end)
 local title=label(content,"",489,198,450,35,"title",s,white,4);local body=rich(content,483,241,462,154,s)
 local index=label(content,"",0,399,448,15,"small",s,muted,4)
 local selected,current=nil,1;local statusKey=kind=="strategic"and "maps"or kind;local statuses=NetricsaData.READ_STATUS;statuses[statusKey]=statuses[statusKey]or {}
 local function select(i)
  local row=entries[i];if not row then return end;current=i;selected=row.class
  local field=({enemies="CurrentEnemy",weapons="CurrentWeapon",strategic="CurrentMap",fractions="CurrentFaction",planets="CurrentPlanet"})[kind];if field then content[field]=row.class end
  if NetricsaClassic and NetricsaClassic.Record then NetricsaClassic.Record(kind,row.class)end;if not statuses[statusKey][row.class]then statuses[statusKey][row.class]=true;NetricsaData.SaveProgress()end
  title:SetText(caps(row.name));title:SetFont(fitText(caps(row.name),"title","nav",448*s))
  local text=(NetricsaData.LoadDescription(row.class)or ""):gsub("\r\n","\n");local first,rest=text:match("^([^\n]*)\n(.*)$");if first and string.Trim(first)==string.Trim(row.name)then text=rest:gsub("^%s+","")end;body:SetText(caps(text));body:GotoTextStart();photo.img=nil;model:SetVisible(false);model._drag=nil;model._ihrbYaw=-22
  if NetricsaNPCWeaponPreview and NetricsaNPCWeaponPreview.Clear then NetricsaNPCWeaponPreview.Clear(model)end;if NetricsaPreviewPose and NetricsaPreviewPose.ClearPanel then NetricsaPreviewPose.ClearPanel(model)end
  if kind=="enemies"or kind=="weapons"then
   local md=modelFor(row,kind);if md and util.IsValidModel(md)then model:SetModel(md);local ent=model:GetEntity();if IsValid(ent)then
    ent:SetSkin(row.data.skin or 0);for j,v in ipairs(row.data.bodygroups or {})do ent:SetBodygroup(j-1,v)end
    local pose=false;if kind=="enemies"and NetricsaPreviewPose then pose=NetricsaPreviewPose.ApplyPanel(model,ent,row.class,.23)end
    if not pose then for _,name in ipairs({"walk","Walk","run","Run","idle","Idle"})do local seq=ent:LookupSequence(name);if seq and seq>=0 then ent:ResetSequence(seq);break end end end
    if pose and NetricsaNPCWeaponPreview then NetricsaNPCWeaponPreview.Refresh(model,ent,row.class)end;I.FitPreview(ent,model);model:SetVisible(true)
   end end
  end
  if not model:IsVisible()then local path=assetFor(row,kind);if path then photo.img=Material(path,"noclamp smooth")end end
  index:SetText(i.." / "..#entries)
 end
 local buttons,visibleIndices={},{}
 local function selectionVisible(i)for a,b in ipairs(visibleIndices)do if b==i then return a end end end
 local function move(dir)local pos=selectionVisible(current)or 1;if #visibleIndices>0 then pos=(pos+dir-1)%#visibleIndices+1;select(visibleIndices[pos]);scroll:SetScroll(math.max(0,(math.floor((pos-1)/7)*59-110)*s))end end
 local function rebuild()
  for _,b in ipairs(buttons)do if IsValid(b)then b:Remove()end end;buttons={};visibleIndices={};local q=lower(search:GetValue()or "");local count=0
  for i,row in ipairs(entries)do if q==""or string.find(lower(row.name),q,1,true)or string.find(lower(row.class),q,1,true)then
   count=count+1;visibleIndices[count]=i;local b=vgui.Create("DButton",canvas);b:SetText("");local x=(count-1)%7*63;local y=math.floor((count-1)/7)*59;b:SetPos(x*s,y*s);b:SetSize(55*s,55*s);b:SetTooltip(row.name);buttons[#buttons+1]=b
   b.Paint=function(self,w,h)
    texture("portrait_tile",0,0,w,h);if not self._icon then local path=assetFor(row,kind);if path then self._icon=Material(path,"noclamp smooth")end end
    if self._icon and not self._icon:IsError()then drawFit(self._icon,w,h,4*s)
    elseif not IsValid(self._spawnIcon)then
     -- Missing image uses an engine-generated model thumbnail. Create it only in visible rows.
     if(kind=="enemies"or kind=="weapons")then local md=modelFor(row,kind);if md and util.IsValidModel(md)then local icon=vgui.Create("SpawnIcon",self);icon:SetPos(4*s,4*s);icon:SetSize(w-8*s,h-8*s);icon:SetModel(md,row.data.skin or 0);icon:SetMouseInputEnabled(false);if icon.SetTooltip then icon:SetTooltip("")end;self._spawnIcon=icon end end
     if not IsValid(self._spawnIcon)then draw.SimpleText("?","IHRB_title",w/2,h/2,muted,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)end
    end
    if selected==row.class or self:IsHovered()then surface.SetDrawColor(red);surface.DrawOutlinedRect(0,0,w,h,math.max(2,3*s))end
   end
   b.PaintOver=function(self,w,h)if not statuses[statusKey][row.class]then rect(w-11*s,2*s,9*s,9*s,red);draw.SimpleText("!","IHRB_badge",w-6.5*s,6.5*s,white,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)end end
   b.DoClick=function()select(i)end
  end end
  canvas:SetTall(math.max(372,math.ceil(count/7)*59)*s);list:InvalidateLayout(true);if count==0 then index:SetText(tr(5))elseif not selectionVisible(current)then select(visibleIndices[1])end
 end
 search.OnValueChange=rebuild
 local wanted=NetricsaClassic and NetricsaClassic.Take and NetricsaClassic.Take(kind);if not wanted and kind=="strategic"then wanted=game.GetMap()end;local first=1;for i,row in ipairs(entries)do if row.class==wanted then first=i;break end end
 if #entries>0 then select(first)else title:SetText(tr(5))end;rebuild()
 content._ihrbPrev=function()move(-1)end;content._ihrbNext=function()move(1)end;return true
end
function I.BuildFrame(frame,change)
 hook.Remove("Think","NetricsaHotkeys");local w,h=frame:GetWide(),frame:GetTall();local s=math.min(w/1000,h/563);local bx,by=(w-1000*s)/2,(h-563*s)/2;fonts(s);frame:SetDeleteOnClose(true);frame:SetCursor("arrow")
 frame.Paint=function(self,a,b)rect(0,0,a,b,Color(0,0,0));texture("tomb_background",bx,by,1000*s,563*s);rect(bx,by,1000*s,563*s,Color(6,8,10,86));draw.SimpleText("N E T R I C S A","IHRB_logo",bx+500*s,by+31*s,white,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER);texture("tab_strip",bx+86*s,by+56*s,829*s,31*s)end
 local content=panel(frame,bx/s+43,by/s+96,952,420,s);content._ihrbScale=s
 local function cycle(dir)local at=1;for n,k in ipairs(keys)do if _G.NetricsaCurrentTab==L("tabs",k)then at=n;break end end;NetricsaTabs.SwitchTab(L("tabs",keys[(at+dir-1)%#keys+1]))end
 button(frame,"F1",bx/s+103,by/s+57,52,28,s,function()cycle(-1)end,nil,true)
 local nav=710/#keys;for i,k in ipairs(keys)do local tab=L("tabs",k);button(frame,tab,bx/s+153+(i-1)*nav,by/s+57,nav-2,28,s,function()NetricsaTabs.SwitchTab(tab)end,function()return _G.NetricsaCurrentTab==tab end)end
 button(frame,"F2",bx/s+862,by/s+57,44,28,s,function()cycle(1)end,nil,true)
 local function menu(which)local m=DermaMenu();if which=="style"then for name in SortedPairs(STYLES)do m:AddOption(name,function()change("style",name)end)end else for _,code in ipairs({"en","ru","fr","de"})do m:AddOption(code:upper(),function()change("language",code)end)end end;m:Open()end
 local back=vgui.Create("DButton",frame);back:SetText("");back:SetPos(bx+54*s,by+517*s);back:SetSize(175*s,42*s);back.Paint=function(self,a,b)local x=2*s;draw.SimpleText(caps(tr(1)),"IHRB_back",x,b/2,white,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER);surface.SetFont("IHRB_back");local tw=surface.GetTextSize(caps(tr(1)));draw.SimpleText("ESC","IHRB_nav",x+tw+7*s,b/2,red,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)end;back.DoClick=function()frame:Close()end
 button(frame,tr(2),bx/s+742,by/s+521,110,26,s,function()menu("style")end);button(frame,tr(3),bx/s+852,by/s+521,110,26,s,function()menu("language")end)
 local nativeClose=frame.Close;frame._codexNativeClose=true;frame.Close=function(self)if not self._ihrbClosed then self._ihrbClosed=true;hook.Run("OnNetricsaClosed")end;nativeClose(self)end
 local pressed={};NetricsaUIPause.AddThink("NetricsaIHRBKeys",function()
  if not IsValid(frame)or not frame:IsVisible()or not I.IsActive()then hook.Remove("Think","NetricsaIHRBKeys");return end
  local function key(code,fn)local down=input.IsKeyDown(code);if down and not pressed[code]and not gui.IsGameUIVisible()and not gui.IsConsoleVisible()then fn()end;pressed[code]=down end
  key(KEY_ESCAPE,function()frame:Close()end);key(KEY_F1,function()cycle(-1)end);key(KEY_F2,function()cycle(1)end);key(KEY_LEFT,function()if content._ihrbPrev then content._ihrbPrev()end end);key(KEY_RIGHT,function()if content._ihrbNext then content._ihrbNext()end end)
 end);return content
end
