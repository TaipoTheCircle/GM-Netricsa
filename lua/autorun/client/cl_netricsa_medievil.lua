if not CLIENT then return end
NetricsaMediEvil=NetricsaMediEvil or {}
local M=NetricsaMediEvil
local key="MediEvil: Resurrection"
local keys={"tactical","strategic","weapons","enemies","fractions","planets","statistics"}
function M.IsActive() return STYLES and STYLES[key] and NetricsaStyle==STYLES[key] end
local paper=Material("netricsa/medievil/parchment.png","smooth")
local ink=Color(34,24,15)
local brown=Color(105,65,29)
local labels={en={"Styles","Language","Exit","No entries","Drawing..."},ru={"Стили","Язык","Выход","Нет записей","Рисуем..."},fr={"Styles","Langue","Sortir","Aucune entrée","Dessin..."},de={"Stile","Sprache","Verlassen","Keine Einträge","Zeichnen..."}}
local function tr(i) return (labels[CurrentLang] or labels.en)[i] end
local function fonts(h)
 for name,sc in pairs({Title=.042,Body=.030,Nav=.023,Small=.019}) do surface.CreateFont("MediEvil"..name,{font="Arial",size=math.max(13,math.floor(h*sc)),weight=name=="Title" and 700 or 500,extended=true}) end
end
local function txt(s,font,x,y,col,align)
 draw.SimpleText(s,font,x,y,col or ink,align or TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP)
end
local function wrap(s,font,w,fullw,sideLines)
 surface.SetFont(font)
 local out={}
 for paragraph in (s.."\n"):gmatch("(.-)\n") do
  local line=""
  for word in paragraph:gmatch("%S+") do
   local nextline=line=="" and word or line.." "..word
   local limit=(fullw and sideLines and #out>=sideLines) and fullw or w
   if line~="" and surface.GetTextSize(nextline)>limit then out[#out+1]=line;line=word else line=nextline end
  end
  out[#out+1]=line
 end
 return out
end
local function rows(kind)
 local d=NetricsaData
 local source={}
 if kind=="enemies" then source=d.ENEMIES or {}
 elseif kind=="weapons" then source=d.WEAPONS or {}
 elseif kind=="strategic" then for k,v in pairs(d.SAVED_MAPS or {}) do source[k]=v end;source[game.GetMap()]=source[game.GetMap()] or true
 elseif kind=="fractions" or kind=="planets" then
  local pattern=kind=="fractions" and "ssfrac_*.lua" or "ss_planet_*.lua"
  for _,f in ipairs(file.Find("lua/netricsa/descriptions/"..(CurrentLang or "en").."/"..pattern,"GAME") or {}) do source[string.StripExtension(f)]=true end
 end
 local out={}
 for c,v in pairs(source) do if isstring(c) then out[#out+1]={class=c,data=istable(v) and v or {},name=d.GetEnemyDisplayName(c) or c} end end
 table.sort(out,function(a,b) if kind=="strategic" and (a.class==game.GetMap() or b.class==game.GetMap()) and a.class~=b.class then return a.class==game.GetMap() end;return a.name==b.name and a.class<b.class or a.name<b.name end)
 return out
end
local function stats()
 local found,total=stats_secrets or 0,stats_secrets_total or 0
 local a,b=hook.Run("Netricsa_MapSecrets");if isnumber(a) and isnumber(b) and b>=0 then total=math.floor(b);found=math.Clamp(math.floor(a),0,total) end
 local t=stats_startTime and stats_startTime>0 and math.max(0,CurTime()-stats_startTime) or 0
 return string.format("%s: %d\n\n%s: %d / %d\n\n%s: %d / %d\n\n%s: %s",L("ui","score"),NetricsaData.GetTotalScore() or 0,L("ui","kills"),stats_kills or 0,stats_maxEnemies or math.max(stats_totalEnemies or 0,stats_kills or 0),L("ui","secrets"),found,total,L("ui","game_time"),string.ToMinutesSeconds(t))
end
local function paintArt(row,w,h,content,kind,entry)
 local m,done,rendered,uv
 if kind=="enemies" or kind=="weapons" then
  if not NetricsaShatterverse or not NetricsaShatterverse.BookImage then return end
  local frame=FrameNumber()
  if content._medClaim==frame then return end
  if not row.payload then
   row.payload=NetricsaShatterverse.Payload(kind,entry.class,entry.data)
   row.payload.key=row.payload.key.."|MediEvilPigment";row.payload.ink=true
  end
  m,done,rendered,uv=NetricsaShatterverse.BookImage(row.payload)
  if not done then content._medClaim=frame end
 else
  if not row.preview then
   local path=kind=="strategic" and "levels/"..entry.class..".png" or kind=="planets" and NetricsaPlanetFrame.Path(entry.class) or "ssfractions/"..entry.class..".png"
   row.preview=Material(path,"smooth");row.previewPath=path
  end
  if not row.preview:IsError() then m=row.preview end;done=true
 end
 if not m then if not done then txt(tr(5),"MediEvilSmall",w/2,h/2,brown,TEXT_ALIGN_CENTER) end;return end
 if row.previewPath and NetricsaStaticFrame then NetricsaStaticFrame.Draw(row.previewPath,m,4,4,w-8,h-8);return end
 local x,y,a,b=NetricsaOblivion.FitArtwork(m,w-8,h-8,uv)
 surface.SetMaterial(m);surface.SetDrawColor(255,255,255)
 if rendered then render.OverrideBlend(true,BLEND_ONE,BLEND_ONE_MINUS_SRC_ALPHA,BLENDFUNC_ADD,BLEND_ONE,BLEND_ONE_MINUS_SRC_ALPHA,BLENDFUNC_ADD) end
 local ok,err=xpcall(function() if uv then surface.DrawTexturedRectUV(x+4,y+4,a,b,uv[1],uv[2],uv[3],uv[4]) else surface.DrawTexturedRect(x+4,y+4,a,b) end end,debug.traceback)
 if rendered then render.OverrideBlend(false) end
 if not ok then ErrorNoHalt("[MediEvil] "..tostring(err).."\n") end
end
function M.BuildTab(content,tab)
 local kind
 for _,k in ipairs(keys) do if tab==L("tabs",k) then kind=k;break end end
 if not kind then return false end
 local w,h=content:GetWide(),content:GetTall()
 local scroll=vgui.Create("DScrollPanel",content);scroll:SetPos(0,0);scroll:SetSize(w,h)
 local bar=scroll:GetVBar();bar:SetWide(0)
 bar.Paint=function() end;bar.btnUp.Paint=function()end;bar.btnDown.Paint=function()end;bar.btnGrip.Paint=function()end
 local entries=rows(kind)
 local cardList={}
 content._medScroll=scroll
 content._medMove=function(dir) if IsValid(bar) then bar:AnimateTo(bar:GetScroll()+dir*h*.55,.25,0,.5) end end
 local sw=w-8;local titleFont,bodyFont="MediEvilTitle","MediEvilBody";surface.SetFont(bodyFont);local _,lh=surface.GetTextSize("Ag");lh=math.ceil(lh*1.25)
 surface.SetFont(titleFont);local _,th=surface.GetTextSize("Ag");th=math.ceil(th*1.2)
 local textOnly=kind=="tactical" or kind=="statistics" or #entries==0
 if textOnly then
  local s=kind=="statistics" and stats() or kind=="tactical" and (NetricsaData.LoadDescription("infonetricsa") or "") or tr(4)
  entries={{name=tab,class=nil,text=s}}
 end
 local wanted=NetricsaClassic and NetricsaClassic.Take and NetricsaClassic.Take(kind)
 if kind=="strategic" then wanted=wanted or game.GetMap() end
 local targetY=0;local pos=0
 local statusKey=kind=="strategic" and "maps" or kind
 local statuses=NetricsaData.READ_STATUS;statuses[statusKey]=statuses[statusKey] or {}
 local function add(entry)
  local item=vgui.Create("DPanel",scroll:GetCanvas());item:SetPos(0,pos);item:SetWide(sw)
  local title=entry.name
  local titleLines=wrap(title,titleFont,sw-20)
  local body=entry.text or NetricsaData.LoadDescription(entry.class) or ""
  body=body:gsub("\r\n","\n")
  local first,rest=body:match("^([^\n]*)\n(.*)$")
  if first and string.Trim(first)==string.Trim(title) then body=rest:gsub("^%s+","") end
  local left=math.floor(sw*.39);local gap=math.floor(sw*.025)
  local y=th*#titleLines+math.floor(h*.06)
  local artH=math.floor(h*.64)
  local bodyLines=wrap(body,bodyFont,textOnly and sw-16 or sw-left-gap-10,textOnly and nil or sw-16,math.floor(artH/lh))
  local sideCount=textOnly and #bodyLines or math.min(#bodyLines,math.floor(artH/lh))
  local tail={}
  for i=sideCount+1,#bodyLines do tail[#tail+1]=bodyLines[i] end
  local bodyH=textOnly and #bodyLines*lh or math.max(artH,sideCount*lh)+#tail*lh
  item:SetTall(y+bodyH+math.floor(h*.1))
  item.Paint=function(self,a,b)
   if kind=="statistics" and (self._fresh or 0)<RealTime() then self._fresh=RealTime()+1;bodyLines=wrap(stats(),bodyFont,sw-16);sideCount=#bodyLines end
   for i,line in ipairs(titleLines) do txt(line,titleFont,a/2,(i-1)*th,ink,TEXT_ALIGN_CENTER) end
   for i=1,sideCount do txt(bodyLines[i],bodyFont,textOnly and 8 or left+gap,y+(i-1)*lh) end
   for i,line in ipairs(tail) do txt(line,bodyFont,8,y+math.max(artH,sideCount*lh)+(i-1)*lh) end
   if not textOnly then
    local _,sy=self:LocalToScreen(0,y);local _,vy=scroll:LocalToScreen(0,0)
    if sy+artH>vy and sy<vy+h then
     local art=self._medArt
     if IsValid(art) then art:SetVisible(true) end
    elseif IsValid(self._medArt) then self._medArt:SetVisible(false) end
   end
  end
  if not textOnly then
   local art=vgui.Create("DPanel",item);art:SetPos(0,y);art:SetSize(left,artH);art:SetMouseInputEnabled(false);item._medArt=art
   art.Paint=function(self,a,b)
    local _,sy=self:LocalToScreen(0,0);local _,vy=scroll:LocalToScreen(0,0)
    if sy+b>vy and sy<vy+h then paintArt(self,a,b,content,kind,entry) end
   end
  end
  cardList[#cardList+1]={panel=item,y=pos,class=entry.class}
  if entry.class==wanted then targetY=pos end
  pos=pos+item:GetTall()
 end
 for _,entry in ipairs(entries) do add(entry) end
 scroll:GetCanvas():SetTall(math.max(h,pos))
 scroll:InvalidateLayout(true)
 NetricsaUIPause.Simple(0,function() if IsValid(scroll) then scroll:InvalidateLayout(true);bar:SetScroll(targetY) end end)
 local current=nil
 scroll.Think=function(self)
  if (self._checked or 0)>RealTime() then return end;self._checked=RealTime()+.15
  local at=bar:GetScroll()+math.min(35,h*.08)
  local lo,hi=1,#cardList
  while lo<hi do local mid=math.ceil((lo+hi)/2);if cardList[mid].y<=at then lo=mid else hi=mid-1 end end
  local selected=cardList[lo]
  if selected and selected.class and selected.class~=current then
   current=selected.class
   local field=({enemies="CurrentEnemy",weapons="CurrentWeapon",strategic="CurrentMap",fractions="CurrentFaction",planets="CurrentPlanet"})[kind]
   if field then content[field]=current end
   if NetricsaClassic and NetricsaClassic.Record then NetricsaClassic.Record(kind,current) end
   if not statuses[statusKey][current] then statuses[statusKey][current]=true;NetricsaData.SaveProgress() end
  end
 end
 if kind=="statistics" then RunConsoleCommand("netricsa_check") end
 return true
end
local function button(parent,label,x,y,w,h,click,selected)
 local b=vgui.Create("DButton",parent);b:SetPos(x,y);b:SetSize(w,h);b:SetText("")
 b.Paint=function(self,a,c)
  local active=selected and selected()
  if active or self:IsHovered() then draw.RoundedBox(3,0,0,a,c,Color(110,66,26,active and 75 or 40)) end
  draw.SimpleText(label,"MediEvilNav",a/2,c/2,ink,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
 end;b.DoClick=click;return b
end
function M.BuildFrame(frame,change)
 hook.Remove("Think","NetricsaHotkeys")
 local w,h=frame:GetWide(),frame:GetTall()
 local bw=math.min(w*.985,h*.97*476/256);local bh=bw*256/476;local bx,by=(w-bw)/2,(h-bh)/2
 fonts(bh)
 frame:SetCursor("arrow")
 frame.Paint=function(self,a,b)
  surface.SetDrawColor(0,0,0);surface.DrawRect(0,0,a,b)
  surface.SetMaterial(paper);surface.SetDrawColor(255,255,255);surface.DrawTexturedRect(bx,by,bw,bh)
 end
 local content=vgui.Create("DPanel",frame);content:SetPos(bx+bw*.13,by+bh*.205);content:SetSize(bw*.74,bh*.65);content.Paint=function()end
 local nw=bw*.86/#keys
 for i,k in ipairs(keys) do local tab=L("tabs",k);button(frame,tab,bx+bw*.07+(i-1)*nw,by+bh*.11,nw,bh*.05,function()NetricsaTabs.SwitchTab(tab)end,function()return _G.NetricsaCurrentTab==tab end) end
 local function arrow(dir,y)
  local b=vgui.Create("DButton",frame);b:SetText("");b:SetSize(bw*.064,bh*.066);b:SetPos(bx+bw*.468,y)
  b.Paint=function(self,a,c)
   draw.NoTexture();local border=Color(51,76,90);local shade=self:IsHovered() and Color(166,206,223) or Color(117,163,185)
   local function tri(inset,col)
    surface.SetDrawColor(col);local l,r,t,bt=inset,a-inset,inset,c-inset
    surface.DrawPoly(dir<0 and {{x=l,y=bt},{x=a/2,y=t},{x=r,y=bt}} or {{x=l,y=t},{x=r,y=t},{x=a/2,y=bt}})
   end
   tri(1,border);tri(5,shade)
  end
  b.DoClick=function()if content._medMove then content._medMove(dir) end end
 end
 arrow(-1,by+bh*.166);arrow(1,by+bh*.851)
 local function options(which)
  local menu=DermaMenu()
  if which=="style" then for name in SortedPairs(STYLES) do menu:AddOption(name,function()change("style",name)end) end
  else for _,code in ipairs({"en","ru","fr","de"}) do menu:AddOption(code:upper(),function()change("language",code)end) end end
  menu:Open()
 end
 button(frame,tr(1),bx+bw*.11,by+bh*.916,bw*.13,bh*.045,function()options("style")end)
 button(frame,tr(2),bx+bw*.25,by+bh*.916,bw*.13,bh*.045,function()options("language")end)
 button(frame,tr(3),bx+bw*.74,by+bh*.916,bw*.13,bh*.045,function()frame:Close()end)
 local pressed={}
 NetricsaUIPause.AddThink("NetricsaMediEvilKeys",function()
  if not IsValid(frame) or not frame:IsVisible() or not M.IsActive() then hook.Remove("Think","NetricsaMediEvilKeys");return end
  local function k(code,fn) local down=input.IsKeyDown(code);if down and not pressed[code] and not gui.IsGameUIVisible() and not gui.IsConsoleVisible() then fn()end;pressed[code]=down end
  k(KEY_UP,function()if content._medMove then content._medMove(-1)end end)
  k(KEY_DOWN,function()if content._medMove then content._medMove(1)end end)
  k(KEY_ESCAPE,function()frame:Close()end)
  k(KEY_F2,function()NetricsaTabs.SwitchTab(L("tabs","statistics"))end)
 end)
 return content
end

