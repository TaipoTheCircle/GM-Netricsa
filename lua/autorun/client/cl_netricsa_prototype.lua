if not CLIENT then return end
-- Reconstructed from the author's first surviving screenshot.
-- The magenta/black border is intentional here; no missing material is used.
NetricsaPrototype=NetricsaPrototype or {}
local P=NetricsaPrototype
local key="NETRISCA v2.01"
local kinds={"tactical","strategic","weapons","enemies","statistics","fractions","planets"}
function P.IsActive()return STYLES and STYLES[key] and NetricsaStyle==STYLES[key]end
local light=Color(232,232,232);local ink=Color(62,62,62);local faded=Color(108,108,108);local cyan=Color(0,221,255)
local words={
 en={"Exit","Styles","Language","Back","No data available.","No entries","Unknown model"},
 ru={"Выход","Стили","Язык","Назад","Нет данных.","Нет записей","Нет модели"},
 fr={"Quitter","Styles","Langue","Retour","Aucune donnée.","Aucune entrée","Modèle absent"},
 de={"Beenden","Stile","Sprache","Zurück","Keine Daten.","Keine Einträge","Kein Modell"}
}
local function tr(i)return (words[CurrentLang] or words.en)[i]end
local function snd()surface.PlaySound("netricsa/button_ssm_press.wav")end
local function mat(n)return Material("netricsa/prototype/"..n..".png","noclamp smooth")end
local border=mat("frame")
local function rect(x,y,w,h,c)surface.SetDrawColor(c);surface.DrawRect(x,y,w,h)end
local function label(parent,text,x,y,w,h,font,color)
 local l=vgui.Create("DLabel",parent);l:SetPos(x,y);l:SetSize(w,h);l:SetText(text or "");l:SetFont(font or "DermaDefault");l:SetTextColor(color or ink);l:SetContentAlignment(7);l:SetMouseInputEnabled(false);return l
end
local function button(parent,text,x,y,w,h,fn)
 local b=vgui.Create("DButton",parent);b:SetPos(x,y);b:SetSize(w,h);b:SetText(text);b:SetFont("DermaDefault");b.DoClick=function()snd();fn()end;return b
end
local function scale()
 return math.Clamp(math.min(ScrW()/1366,ScrH()/768),.55,1.8)
end
local function stats()
 local found,total=stats_secrets or 0,stats_secrets_total or 0;local a,b=hook.Run("Netricsa_MapSecrets")
 if isnumber(a)and isnumber(b)and b>=0 then total=math.floor(b);found=math.Clamp(math.floor(a),0,total)end
 local time=stats_startTime and stats_startTime>0 and math.max(0,CurTime()-stats_startTime)or 0
 return string.format("%s: %d\n\n%s: %d / %d\n\n%s: %d / %d\n\n%s: %s",L("ui","score"),NetricsaData.GetTotalScore()or 0,L("ui","kills"),stats_kills or 0,stats_maxEnemies or math.max(stats_totalEnemies or 0,stats_kills or 0),L("ui","secrets"),found,total,L("ui","game_time"),string.ToMinutesSeconds(time))
end
function P.Rows(kind)
 local d=NetricsaData or {};local source={}
 if kind=="enemies"then source=d.ENEMIES or {}
 elseif kind=="weapons"then source=d.WEAPONS or {}
 elseif kind=="strategic"then source=table.Copy(d.SAVED_MAPS or {});source[game.GetMap()]=source[game.GetMap()]or true
 else local pattern=kind=="fractions" and "ssfrac_*.lua"or kind=="planets" and "ss_planet_*.lua"
  if pattern then for _,f in ipairs(file.Find("lua/netricsa/descriptions/"..(CurrentLang or "en").."/"..pattern,"GAME")or {})do source[string.StripExtension(f)]=true end end
 end
 local out={}
 for cl,data in pairs(source)do if type(cl)=="string"then out[#out+1]={class=cl,data=type(data)=="table"and data or {},name=d.GetEnemyDisplayName(cl)or cl}end end
 table.sort(out,function(a,b)if a.name==b.name then return a.class<b.class end;return a.name<b.name end);return out
end
local function description(row)
 if row.desc==nil then row.desc=NetricsaData.LoadDescription(row.class)or "";row.desc=row.desc:gsub("\r\n","\n"):gsub("\r","\n")end
 return row.desc
end
function P.Summary(desc)
 local lines=string.Explode("\n",desc or "");local out={};local prose=false
 for i=2,#lines do
  local t=string.Trim(lines[i])
  if t=="DESCRIPTION:"or t=="ОПИСАНИЕ:"or t=="Описание:"or t=="BESCHREIBUNG:"then prose=true
  elseif t~="" and prose then out[#out+1]=t end
 end
 local text=table.concat(out," ");if text==""then text=table.concat(lines," ",2)end
 text=string.Trim(text)
 if text==""then return tr(5)end
 local chars=utf8.len(text)
 if chars and chars>270 then local off=utf8.offset(text,271);if off then text=text:sub(1,off-1).."..."end end
 return text
end
local function rich(parent,x,y,w,h,text)
 local b=vgui.Create("RichText",parent);b:SetPos(x,y);b:SetSize(w,h);b:SetText(text or "")
 b.PerformLayout=function(self)self:SetFontInternal("DermaDefault");self:SetFGColor(ink)end
 if b.SetPaintBackgroundEnabled then b:SetPaintBackgroundEnabled(false)end
 b:SetVerticalScrollbarEnabled(true);return b
end
local function assetFor(row,kind)
 if kind=="strategic"then return "levels/"..row.class..".png"
 elseif kind=="planets"then return NetricsaPlanetFrame.Path(row.class)
 elseif kind=="fractions"then return "ssfractions/"..row.class..".png"end
end
local function removePreview(p)
 if IsValid(p)then if p._prototypeModel and NetricsaNPCWeaponPreview then NetricsaNPCWeaponPreview.Clear(p)end;p:Remove()end
end
local function art(parent,row,kind,x,y,w,h)
 if kind~="enemies"and kind~="weapons"then
  local panel=vgui.Create("DPanel",parent);panel:SetPos(x,y);panel:SetSize(w,h);panel:SetMouseInputEnabled(false)
  local path=assetFor(row,kind);local image=path and Material(path,"smooth")
  panel.Paint=function(self,a,b)
   if image and not image:IsError()then NetricsaStaticFrame.Draw(path,image,0,0,a,b)
   else draw.SimpleText(tr(7),"DermaDefault",a/2,b/2,faded,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)end
  end;return panel
 end
 local data=row.data;local mdl=kind=="weapons" and NetricsaData.WeaponPreviewModel(row.class,data.mdl) or data.mdl
 if kind=="enemies"and RF2ResolvePaintedPreview then mdl=RF2ResolvePaintedPreview(row.class,mdl)end
 if kind=="weapons"and(not mdl or mdl=="")then local t=weapons.GetStored(row.class);mdl=t and t.WorldModel end
 if type(mdl)~="string"or not file.Exists(mdl,"GAME")or not util.IsValidModel(mdl)then
  local p=vgui.Create("DPanel",parent);p:SetPos(x,y);p:SetSize(w,h);p:SetMouseInputEnabled(false)
  p.Paint=function(self,a,b)draw.SimpleText(tr(7),"DermaDefault",a/2,b/2,faded,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)end;return p
 end
 local model=vgui.Create("DModelPanel",parent);model:SetPos(x,y);model:SetSize(w,h);model:SetMouseInputEnabled(false);model._prototypeModel=true
 if NetricsaNPCWeaponPreview then NetricsaNPCWeaponPreview.Install(model)end
 model:SetModel(mdl);local ent=model:GetEntity()
 if not IsValid(ent)then return model end
 ent:SetSkin(tonumber(data.skin)or 0)
 for i,v in ipairs(data.bodygroups or {})do if i-1<ent:GetNumBodyGroups()then ent:SetBodygroup(i-1,v)end end
 if type(data.material)=="string"and data.material~=""then ent:SetMaterial(data.material)end
 if type(data.color)=="table"and data.color.r then ent:SetColor(Color(data.color.r,data.color.g,data.color.b,data.color.a or 255))end
 local poseOK=true
 if kind=="enemies" then poseOK=NetricsaPreviewPose.ApplyPanel(model,ent,row.class,.23) else
  NetricsaPreviewPose.ClearPanel(model)
  for _,nm in ipairs({"idle","idle01","idle_all","stand","idle_unarmed","walk","fly"})do local seq=ent:LookupSequence(nm);if seq and seq>=0 then ent:ResetSequence(seq);break end end
 end
 local mn,mx=ent:GetRenderBounds();if not mn or not mx or (mx-mn):Length()<.1 then mn,mx=ent:OBBMins(),ent:OBBMaxs()end
 local center=(mn+mx)*.5;local ext=mx-mn;local radius=math.max(ext.x,ext.y,ext.z,1)*.52;local distance=radius/math.tan(math.rad(35/2))*1.13
 model:SetFOV(35);model:SetLookAt(center);model:SetCamPos(center+Vector(distance*.78,distance*.57,distance*.12))
 model.LayoutEntity=function(self,e)
  if NetricsaClassic and NetricsaClassic.AnimationEnabled and not NetricsaClassic.AnimationEnabled()then return end
  NetricsaUIPause.Animate(self)
 end
 if kind=="enemies"and poseOK and NetricsaNPCWeaponPreview then pcall(NetricsaNPCWeaponPreview.Refresh,model,ent,row.class)end
 return model
end
function P.BuildTab(content,tab)
 local kind;for _,k in ipairs(kinds)do if tab==L("tabs",k)then kind=k;break end end
 if not kind then return false end
 local w,h=content:GetWide(),content:GetTall();local s=scale();local pad=math.max(4,math.floor(6*s));local rowH=math.max(65,math.floor(120*s))
 content._prototypeNext=nil;content._prototypePrev=nil;content._prototypeBack=nil
 if kind=="tactical"or kind=="statistics"then
  local body=rich(content,pad,pad,w-pad*2,h-pad*2,kind=="statistics"and stats()or NetricsaData.LoadDescription("infonetricsa")or tr(5))
  if kind=="statistics"then RunConsoleCommand("netricsa_check");body.Think=function(self)if (self._tick or 0)<RealTime()then self._tick=RealTime()+1;local t=stats();if self._last~=t then self._last=t;self:SetText(t)end end end end
  return true
 end
 local rows=P.Rows(kind);local panels,visible={},{};local selected=0;local detail
 local list=vgui.Create("DScrollPanel",content);list:SetPos(0,0);list:SetSize(w,h);list.Paint=function(self,a,b)rect(0,0,a,b,light)end
 local statusKey=kind=="strategic"and"maps"or kind;local status=NetricsaData.READ_STATUS;status[statusKey]=status[statusKey]or{}
 local function clearVisible()
  for i,p in pairs(visible)do removePreview(p);visible[i]=nil end
 end
 local function showList()
  if IsValid(detail)then detail:Remove();detail=nil end;list:SetVisible(true);list._prototypeTick=0
 end
 local function select(i,clicked)
  if #rows==0 then return end;i=(i-1)%#rows+1;selected=i;local row=rows[i]
  clearVisible();list:SetVisible(false);if IsValid(detail)then detail:Remove()end
  detail=vgui.Create("DPanel",content);detail:SetPos(0,0);detail:SetSize(w,h);detail.Paint=function(self,a,b)rect(0,0,a,b,light)end
  local field=({enemies="CurrentEnemy",weapons="CurrentWeapon",strategic="CurrentMap",fractions="CurrentFaction",planets="CurrentPlanet"})[kind];if field then content[field]=row.class end
  if NetricsaClassic and NetricsaClassic.Record then NetricsaClassic.Record(kind,row.class)end
  if not status[statusKey][row.class]then status[statusKey][row.class]=true;NetricsaData.SaveProgress()end
  local bh=math.floor(26*s);button(detail,tr(4),pad,pad,math.floor(77*s),bh,showList)
  local title=label(detail,row.name,math.floor(91*s),pad,w-math.floor(100*s),bh,"DermaDefaultBold")
  local left=math.min(w*.32,240*s);local artH=math.min(h*.60,280*s)
  art(detail,row,kind,pad,bh+pad*2,left,artH)
  rich(detail,left+pad*2,bh+pad*2,w-left-pad*3,h-bh-pad*3,description(row))
  if clicked then snd()end
 end
 for i,row in ipairs(rows)do
  local panel=vgui.Create("DButton",list);list:AddItem(panel);panel:Dock(TOP);panel:SetTall(rowH);panel:SetText("");panels[i]=panel
  panel.Paint=function(self,a,b)
   rect(0,0,a,b,self:IsHovered()and Color(221,221,221)or light)
   for j=0,3 do rect(0,b-4+j,a,1,Color(215+j*2,215+j*2,215+j*2))end
   if not status[statusKey][row.class]then draw.SimpleText("•","DermaDefaultBold",a-12,9*s,Color(95,154,166),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)end
  end
  local textX=math.floor(100*s)
  local title=label(panel,row.name,textX,8*s,w-textX-30*s,18*s,"DermaDefaultBold",ink)
  local summary=label(panel,"",textX,27*s,w-textX-30*s,rowH-32*s,"DermaDefault",faded);summary:SetWrap(true);panel._protoSummary=summary
  panel.DoClick=function()select(i,true)end
 end
 if #rows==0 then label(content,tr(6),pad,pad,w-pad*2,h-pad*2,"DermaDefault",faded)end
 -- Only the six or seven visible preview panels own a ClientsideModel, unlike the old list which
 -- constructed every model at once. Scrolling thousands of discovered creatures stays bounded.
 local function update()
  if not IsValid(list)or not list:IsVisible()then clearVisible();return end
  local scroll=list:GetVBar():GetScroll();local from=math.max(1,math.floor(scroll/rowH));local to=math.min(#rows,math.ceil((scroll+h)/rowH)+1)
  for i,p in pairs(visible)do if i<from or i>to or not IsValid(p)then removePreview(p);visible[i]=nil end end
  for i=from,to do if not IsValid(visible[i])and IsValid(panels[i])then if IsValid(panels[i]._protoSummary)then panels[i]._protoSummary:SetText(P.Summary(description(rows[i])))end;visible[i]=art(panels[i],rows[i],kind,pad,pad,math.floor(88*s),rowH-pad*2)end end
 end
 local oldThink=list.Think;list.Think=function(self)if oldThink then oldThink(self)end;if(self._prototypeTick or 0)<RealTime()then self._prototypeTick=RealTime()+.08;update()end end
 local oldRemove=list.OnRemove;list.OnRemove=function(self)clearVisible();if oldRemove then oldRemove(self)end end
 local wanted=NetricsaClassic and NetricsaClassic.Take and NetricsaClassic.Take(kind)
 if not wanted and kind=="strategic"then wanted=game.GetMap()end
 for i,row in ipairs(rows)do if row.class==wanted then selected=i;break end end
 if selected>0 then NetricsaUIPause.Simple(0,function()if IsValid(list)then list:InvalidateLayout(true);list:GetVBar():SetScroll((selected-1)*rowH);update()end end)else update()end
 content._prototypeNext=function()select(selected+1,true)end;content._prototypePrev=function()select(selected-1,true)end
 content._prototypeBack=function()if IsValid(detail)then showList();return true end end
 return true
end
function P.BuildFrame(frame,change)
 hook.Remove("Think","NetricsaHotkeys")
 local s=scale();local w=math.min(ScrW()-16,math.floor(1000*s));local h=math.min(ScrH()-16,math.floor(600*s))
 frame:SetSize(w,h);frame:Center();frame:SetDeleteOnClose(true);frame:SetCursor("arrow")
 surface.CreateFont("PrototypeTitle",{font="Tahoma",size=math.max(10,math.floor(16*s)),weight=800,extended=true})
 local head=math.max(24,math.floor(30*s));local edge=math.max(4,math.floor(5*s));local left=math.floor(w*.20);local gap=edge
 local side=vgui.Create("DPanel",frame);side:SetPos(edge,head);side:SetSize(left,h-head-edge*2);side.Paint=function(self,a,b)rect(0,0,a,b,light)end
 local content=vgui.Create("DPanel",frame);content:SetPos(edge+left+gap,head);content:SetSize(w-left-gap-edge*3,h-head-edge*2);content.Paint=function(self,a,b)rect(0,0,a,b,light)end
 frame.Paint=function(self,a,b)
  if not border:IsError()then surface.SetDrawColor(255,255,255);surface.SetMaterial(border);surface.DrawTexturedRect(0,0,a,b)else rect(0,0,a,b,Color(255,0,255))end
  draw.SimpleText("NETRISCA v2.01","PrototypeTitle",10*s,head*.54,cyan,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
 end
 local bw=left-edge*2;local bh=math.max(23,math.floor(30*s));local gapY=math.max(3,math.floor(5*s))
 for i,k in ipairs(kinds)do
  local yy=edge+(i-1)*(bh+gapY)
  if i>5 then yy=side:GetTall()-(8-i)*(bh+gapY)-3*(bh+gapY)-edge end
  button(side,L("tabs",k),edge,yy,bw,bh,function()NetricsaTabs.SwitchTab(L("tabs",k))end)
 end
 local function options(which)local m=DermaMenu();if which=="style"then for name in SortedPairs(STYLES)do m:AddOption(name,function()change("style",name)end)end else for _,code in ipairs({"en","ru","fr","de"})do m:AddOption(code:upper(),function()change("language",code)end)end end;m:Open()end
 button(side,tr(2),edge,side:GetTall()-2*(bh+gapY)-edge,bw,bh,function()options("style")end)
 button(side,tr(3),edge,side:GetTall()-(bh+gapY)-edge,bw,bh,function()options("language")end)
 button(frame,tr(1),w-math.floor(50*s),math.floor(5*s),math.floor(39*s),math.max(19,math.floor(20*s)),function()frame:Close()end)
 local native=frame.Close;frame._codexNativeClose=true
 frame.Close=function(self)if not self._prototypeClosed then self._prototypeClosed=true;hook.Run("OnNetricsaClosed")end;native(self)end
 local pressed={};NetricsaUIPause.AddThink("NetricsaPrototypeKeys",function()
  if not IsValid(frame)or not frame:IsVisible()or not P.IsActive()then hook.Remove("Think","NetricsaPrototypeKeys");return end
  local function key(k,fn)local down=input.IsKeyDown(k);if down and not pressed[k]and not gui.IsGameUIVisible()and not gui.IsConsoleVisible()then fn()end;pressed[k]=down end
  key(KEY_F2,function()NetricsaTabs.SwitchTab(L("tabs","statistics"))end)
  key(KEY_F3,function()if content._prototypeNext then content._prototypeNext()end end)
  key(KEY_LEFT,function()if content._prototypePrev then content._prototypePrev()end end)
  key(KEY_RIGHT,function()if content._prototypeNext then content._prototypeNext()end end)
  key(KEY_ESCAPE,function()if not(content._prototypeBack and content._prototypeBack())then frame:Close()end end)
 end)
 return content
end

