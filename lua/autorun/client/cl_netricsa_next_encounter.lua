if not CLIENT then return end
-- Next Encounter: genuine GameCube atlas and background, reference-matched layout.
-- Shared title/body glyphs are a temporary font fallback pending native font extraction.
NetricsaNext=NetricsaNext or {}
local S=NetricsaNext
-- Keep the original framing unless an actual animated bounding box can clip.
function S.FitDistance(hx,hy,hz,aspect,baseline,fov,pitch)
 local th=math.tan(math.rad(fov)*.5)*.94
 local tv=th/aspect;local cp,sp=math.cos(pitch),math.sin(pitch)
 local distance=baseline
 for yaw=0,355,5 do
  local c,s=math.cos(math.rad(yaw)),math.sin(math.rad(yaw))
  for _,x in ipairs({-hx,hx}) do for _,y in ipairs({-hy,hy}) do for _,z in ipairs({-hz,hz}) do
   local ax,ay=x*c-y*s,x*s+y*c
   local depth=ax*cp+z*sp
   local up=-ax*sp+z*cp
   distance=math.max(distance,depth+math.max(math.abs(ay)/th,math.abs(up)/tv,6))
  end end end
 end
 return distance
end
function S.RotationYaw(r,t)
 if r.drag then return r.yaw end
 return r.yaw+math.max(0,t-r.resumeAt)*23
end
function S.RotationStart(r,x,t)
 r.yaw=S.RotationYaw(r,t);r.startYaw=r.yaw;r.startX=x;r.drag=true
end
function S.RotationMove(r,x)
 if r.drag then r.yaw=r.startYaw+(x-r.startX)*.85 end
end
function S.RotationEnd(r,t)
 r.drag=false;r.resumeAt=t+.6
end
function S.IsActive() return (not NetricsaOriginalInterfaceEnabled or NetricsaOriginalInterfaceEnabled()) and STYLES and STYLES["Next Encounter"] and NetricsaStyle==STYLES["Next Encounter"] end
local fonts=include("netricsa/xbox_glyphs.lua")
local mats={}
local function mat(n)
 if not mats[n] then
  local shared=(n==fonts.body.texture or n==fonts.title.texture)
  mats[n]=Material((shared and "netricsa/xbox/" or "netricsa/next_encounter/")..n..".png","smooth noclamp")
 end
 return mats[n]
end
local WHITE=Color(255,255,255)
local YELLOW=Color(255,239,0)
local LIME=Color(167,142,255)
local GREEN=Color(0,255,0)
local RED=Color(255,0,0)
local BLUE=Color(0,0,255)
local DARK=Color(15,9,47)
local W,H=960,720
local langs={
 en={message="Message",all="All messages",categories="Categories",options="Options",styles="Styles",language="Language",back="Back",statistics="Statistics",inventory="Inventory",empty="No data available",score="Score",kills="Enemies",secrets="Secrets",time="Time",choose="Select a section"},
 ru={message="Сообщение",all="Все сообщения",categories="Разделы",options="Настройки",styles="Стили",language="Язык",back="Назад",statistics="Статистика",inventory="Инвентарь",empty="Нет данных",score="Очки",kills="Убито",secrets="Секреты",time="Время",choose="Выберите раздел"},
 de={message="Nachricht",all="Alle Nachrichten",categories="Rubriken",options="Optionen",styles="Stile",language="Sprache",back="Zurück",statistics="Statistik",inventory="Inventar",empty="Keine Daten",score="Punkte",kills="Gegner",secrets="Geheimnisse",time="Zeit",choose="Rubrik wählen"},
 fr={message="Message",all="Tous les messages",categories="Rubriques",options="Options",styles="Styles",language="Langue",back="Retour",statistics="Statistiques",inventory="Inventaire",empty="Aucune donnée",score="Score",kills="Ennemis",secrets="Secrets",time="Temps",choose="Choisir une rubrique"}
}
local function tr(k)return (langs[CurrentLang] or langs.en)[k] or langs.en[k] or k end
local function categoryName(k)
 if k=="all" or k=="inventory" then return tr(k) end
 return L("tabs",k)
end
local function chars(s)return tostring(s or ""):gmatch("[^\128-\191][\128-\191]*")end
local aliases={["–"]="-",["—"]="-",["−"]="-",["‘"]="'",["’"]="'",["“"]='"',["”"]='"',["«"]='"',["»"]='"',["\194\160"]=" "}
local function glyph(f,c) return f.glyph[aliases[c] or c] end
local function width(s,font,h)
 local f=fonts[font];local n=0
 for ch in chars(s) do local g=glyph(f,ch);n=n+(g and g[3]+f.spacing or f.cell*.52) end
 return n*h/f.height
end
local function wrap(s,font,h,max)
 local out={}
 for line in (tostring(s or ""):gsub("\r\n","\n"):gsub("\r","\n").."\n"):gmatch("(.-)\n") do
  local cur=""
  for word in line:gmatch("%S+") do
   if width(word,font,h)>max then
    if cur~="" then out[#out+1]=cur;cur="" end
    for ch in chars(word) do if cur~="" and width(cur..ch,font,h)>max then out[#out+1]=cur;cur="" end;cur=cur..ch end
   elseif cur=="" then cur=word
   elseif width(cur.." "..word,font,h)>max then out[#out+1]=cur;cur=word
   else cur=cur.." "..word end
  end
  out[#out+1]=cur
 end
 return out
end
S.TextWidth=width;S.Wrap=wrap
local upper={}
do
 local lo="абвгдеёжзийклмнопрстуфхцчшщъыьэюяàâäçéèêëîïôöùûüÿ"
 local hi="АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯÀÂÄÇÉÈÊËÎÏÔÖÙÛÜŸ"
 local j=chars(hi)
 for c in chars(lo) do upper[c]=j() end
end
local function cap(s)local t={};for c in chars(s)do t[#t+1]=upper[c] or c:upper()end;return table.concat(t)end
local function validMat(path)
 if not path or not file.Exists("materials/"..path,"GAME") then return end
 local m=Material(path,"smooth");if not m:IsError() then return m end
end
local function payload(k,cl,d)
 if NetricsaShatterverse and NetricsaShatterverse.Payload then local ok,p=pcall(NetricsaShatterverse.Payload,k,cl,d);if ok and type(p)=="table" then return p end end
 local model=k=="weapons" and NetricsaData.WeaponPreviewModel(cl,d.mdl) or d.mdl
 if k=="weapons" and (not model or model=="") then local def=weapons.GetStored(cl);model=def and def.WorldModel end
 local groups={}
 for i,v in ipairs(type(d.bodygroups)=="table" and d.bodygroups or {}) do groups[i-1]=v end
 return {mdl=model,skin=d.skin or 0,groups=groups}
end
-- Line targets stay integral for saving, while the render position remains continuous.
function S.SmoothScroll(from,target,elapsed,duration)
 local t=math.Clamp(elapsed/math.max(.001,duration),0,1)
 return from+(target-from)*(t*t*(3-2*t))
end
local function statusKey(k) return k=="strategic" and "maps" or k=="inventory" and "weapons" or k end
local function rows(kind)
 local d=NetricsaData;local out={}
 local currentMap=game.GetMap()
 local function add(k,source)
  for cl,data in pairs(source or {}) do
   if type(cl)=="string" then out[#out+1]={kind=k,class=cl,data=type(data)=="table" and data or {},name=d.GetEnemyDisplayName(cl) or cl} end
  end
 end
 if kind=="all" or kind=="tactical" then out[#out+1]={kind="tactical",class="infonetricsa",data={},name=categoryName("tactical")} end
 if kind=="all" or kind=="strategic" then
  -- Never drop the active map when the saved table contains only earlier maps.
  -- Copy the list so presenting a card does not alter discovery state.
  local maps={}
  for cl,data in pairs(d.SAVED_MAPS or {})do maps[cl]=data end
  if type(currentMap)=="string" and currentMap~="" and maps[currentMap]==nil then maps[currentMap]=true end
  add("strategic",maps)
 end
 if kind=="all" or kind=="weapons" then add("weapons",d.WEAPONS) end
 if kind=="all" or kind=="enemies" then add("enemies",d.ENEMIES) end
 if kind=="fractions" or kind=="planets" then
  local source={};local pat=kind=="fractions" and "ssfrac_*.lua" or "ss_planet_*.lua"
  for _,n in ipairs(file.Find("lua/netricsa/descriptions/"..(CurrentLang or "en").."/"..pat,"GAME") or {})do source[string.StripExtension(n)]=true end
  add(kind,source)
 end
 if kind=="inventory" then
  local p=LocalPlayer();local source={}
  if IsValid(p) then for _,w in ipairs(p:GetWeapons())do if IsValid(w) then local cl=w:GetClass();source[cl]=(d.WEAPONS or {})[cl] or {mdl=w.GetWeaponWorldModel and w:GetWeaponWorldModel() or w:GetModel(),skin=w:GetSkin()} end end end
  add(kind,source)
 end
 local order={tactical=1,strategic=2,weapons=3,enemies=4,fractions=5,planets=6,inventory=7}
 table.sort(out,function(a,b)
  -- The current mission letter leads the common mailbox, even with many
  -- already-discovered enemies, weapons and earlier maps.
  local ac=a.kind=="strategic" and a.class==currentMap
  local bc=b.kind=="strategic" and b.class==currentMap
  if ac~=bc then return ac end
  local x,y=order[a.kind] or 0,order[b.kind] or 0
  if x~=y then return x<y end
  if a.name==b.name then return a.class<b.class end
  return a.name<b.name
 end)
 return out
end
S.Rows=rows
local function statText()
 local found,total=stats_secrets or 0,stats_secrets_total or 0
 local a,b=hook.Run("Netricsa_MapSecrets")
 if isnumber(a) and isnumber(b) and b>=0 then total=math.floor(b);found=math.Clamp(math.floor(a),0,total) end
 local t=stats_startTime and stats_startTime>0 and math.max(0,CurTime()-stats_startTime) or 0
 return tr("score")..": "..tostring(NetricsaData.GetTotalScore and NetricsaData.GetTotalScore() or stats_total_score or 0).."\n\n"..tr("kills")..": "..(stats_kills or 0).." / "..(stats_maxEnemies or math.max(stats_totalEnemies or 0,stats_kills or 0)).."\n\n"..tr("secrets")..": "..found.." / "..total.."\n\n"..tr("time")..": "..string.ToMinutesSeconds(t)
end
local function clickSound()surface.PlaySound("netricsa/next_encounter/select.wav")end
function S.BuildFrame(frame,change)
 hook.Remove("Think","NetricsaHotkeys")
 frame._nextencounter=true;frame._codexNativeClose=true;frame:SetDeleteOnClose(true);frame:SetKeyboardInputEnabled(true);frame:SetMouseInputEnabled(true);frame:SetCursor("arrow")
 local state={kind="all",rows={},index=1,offset=0,scroll=0,mode="messages",menuIndex=1}
 local scale,ox,oy=1,0,0
 local hits={}
 local art=vgui.Create("DModelPanel",frame)
 art:SetMouseInputEnabled(false);art:SetKeyboardInputEnabled(false);art:SetAnimated(true);art:SetVisible(false)
 art:SetAmbientLight(Color(150,150,150));art:SetDirectionalLight(BOX_TOP,Color(255,255,255))
 art:SetDirectionalLight(BOX_FRONT,Color(205,205,205))
 if NetricsaNPCWeaponPreview and NetricsaNPCWeaponPreview.Install then NetricsaNPCWeaponPreview.Install(art) end
 local function layout(w,h)
  scale=math.min(w/W,h/H);ox=(w-W*scale)*.5;oy=(h-H*scale)*.5
  art:SetPos(ox+55*scale,oy+224*scale);art:SetSize(285*scale,264*scale)
  surface.CreateFont("NetricsaNextFallback",{font="Century Gothic",size=math.max(10,math.floor(29*scale)),weight=500,extended=true})
  surface.CreateFont("NetricsaNextFallbackTitle",{font="Trebuchet MS",size=math.max(10,math.floor(32*scale)),weight=900,italic=true,extended=true})
 end
 local fw,fh=frame:GetWide(),frame:GetTall();layout(fw,fh)
 local function tex(n,x,y,w,h,c,rot)
  local m=mat(n);if m:IsError() then return end
  surface.SetMaterial(m);surface.SetDrawColor(c or WHITE)
  if rot then surface.DrawTexturedRectRotated(ox+(x+w*.5)*scale,oy+(y+h*.5)*scale,w*scale,h*scale,rot)
  else surface.DrawTexturedRect(ox+x*scale,oy+y*scale,w*scale,h*scale) end
 end
 local function texM(m,x,y,w,h,c)
  surface.SetMaterial(m);surface.SetDrawColor(c or WHITE);surface.DrawTexturedRect(ox+x*scale,oy+y*scale,w*scale,h*scale)
 end
 local function fitM(m,x,y,w,h,c,aspect)
  local ratio=aspect or m:Width()/math.max(m:Height(),1)
  local a,b=math.min(w,h*ratio),math.min(h,w/ratio);texM(m,x+(w-a)/2,y+(h-b)/2,a,b,c)
 end
 local function coverM(m,x,y,w,h)
  local ratio=m:Width()/math.max(m:Height(),1);local box=w/h
  local u,v=math.min(1,box/ratio),math.min(1,ratio/box)
  surface.SetMaterial(m);surface.SetDrawColor(WHITE)
  surface.DrawTexturedRectUV(ox+x*scale,oy+y*scale,w*scale,h*scale,(1-u)/2,(1-v)/2,(1+u)/2,(1+v)/2)
 end
 local function rect(x,y,w,h,c)surface.SetDrawColor(c);surface.DrawRect(ox+x*scale,oy+y*scale,w*scale,h*scale)end
 local function clip(x,y,w,h)render.SetScissorRect(math.floor(ox+x*scale),math.floor(oy+y*scale),math.ceil(ox+(x+w)*scale),math.ceil(oy+(y+h)*scale),true)end
 local function unclip()render.SetScissorRect(0,0,0,0,false)end
 local function text(s,x,y,h,col,font,align)
  s=tostring(s or "");font=font or "body";local f=fonts[font]
  if align=="center" then x=x-width(s,font,h)/2 elseif align=="right" then x=x-width(s,font,h) end
  local unit=h/f.height;local m=mat(f.texture)
  for ch in chars(s) do
   local g=glyph(f,ch)
   if g then
    if ch~=" " and g[3]>0 then
     surface.SetMaterial(m);surface.SetDrawColor(col or WHITE)
     surface.DrawTexturedRectUV(ox+x*scale,oy+y*scale,g[3]*unit*scale,h*scale,g[1]/1024,g[2]/1024,(g[1]+g[3])/1024,(g[2]+f.height)/1024)
    end
    x=x+(g[3]+f.spacing)*unit
   else
    local fnt=font=="title" and "NetricsaNextFallbackTitle" or "NetricsaNextFallback"
    draw.SimpleText(ch,fnt,ox+x*scale,oy+(y+h*.12)*scale,font=="title" and YELLOW or col or YELLOW,TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP)
    x=x+f.cell*.52*unit
   end
  end
 end
 local function button(x,y,w,h,fn,repeatDir)hits[#hits+1]={x=x,y=y,w=w,h=h,fn=fn,repeatDir=repeatDir}end
 local function clearArt()
  if IsValid(art) then
   art:SetVisible(false)
   if NetricsaNPCWeaponPreview and NetricsaNPCWeaponPreview.Clear then NetricsaNPCWeaponPreview.Clear(art) end
  end
  if state.rotation and state.rotation.drag then frame:MouseCapture(false);frame:SetCursor("arrow") end
  state.image=nil;state.imageAspect=nil;state.model=false;state.rotation=nil
 end
 local function modelArt(row)
  clearArt()
  local k=row.kind=="inventory" and "weapons" or row.kind
  if k=="enemies" or k=="weapons" then
   local p=payload(k,row.class,row.data)
   if type(p.mdl)=="string" and p.mdl~="" and file.Exists(p.mdl,"GAME") and util.IsValidModel(p.mdl) then
    art:SetModel(p.mdl)
    local e=art:GetEntity()
    if IsValid(e) then
     e:SetSkin(math.Clamp(tonumber(p.skin) or 0,0,math.max(0,e:SkinCount()-1)))
     for i,g in pairs(p.groups or {}) do if i>=0 and i<e:GetNumBodyGroups() then e:SetBodygroup(i,g) end end
     if k=="enemies" then
      if not NetricsaPreviewPose.Apply(e,row.class,.12) then
       state.image=validMat("entities/"..row.class..".png") or validMat("entities/"..row.class..".jpg")
       return
      end
     end
     e:SetModelScale(1,0);e:SetPos(Vector());e:SetAngles(Angle())
     art._classicKind=k=="enemies" and "npc" or "weapon";art._classicBounds=nil;art._classicFitSize=nil
     if NetricsaClassic and NetricsaClassic.BeginModel then pcall(NetricsaClassic.BeginModel,art,e,row.class,true) end
     local mn,mx=e:GetRenderBounds();if type(art._classicBounds)=="table" then mn,mx=art._classicBounds[1],art._classicBounds[2]end
     if not mn or not mx or (mx-mn):Length()<.01 then mn,mx=Vector(-10,-10,-10),Vector(10,10,10) end
     local center=(mn+mx)*.5;local extent=mx-mn;local radius=math.max(extent:Length()*.5,2)
     local envelope=art._classicFitSize or extent
     local pitch=math.atan(.12/3.9)
     local dist=S.FitDistance(math.max(extent.x,envelope.x)*.5,math.max(extent.y,envelope.y)*.5,math.max(extent.z,envelope.z)*.5,285/264,radius*math.sqrt(3.9^2+.12^2),31,pitch)
     art:SetFOV(31);art:SetLookAt(Vector());art:SetCamPos(Vector(dist*math.cos(pitch),0,dist*math.sin(pitch)));art:SetAnimated(k=="enemies")
     state.rotation={yaw=-33,resumeAt=RealTime()}
     art.LayoutEntity=function(self,ent)
      local a=Angle(0,state.rotation and S.RotationYaw(state.rotation,RealTime()) or -33,0);ent:SetAngles(a)
      local c=Vector(center.x,center.y,center.z);c:Rotate(a);ent:SetPos(-c)
      if k=="enemies" then NetricsaUIPause.Animate(self) end
     end
     if k=="enemies" and NetricsaNPCWeaponPreview and NetricsaNPCWeaponPreview.Refresh then pcall(NetricsaNPCWeaponPreview.Refresh,art,e,row.class)end
     art:SetVisible(true);state.model=true;return
    end
   end
   state.image=validMat("entities/"..row.class..".png")
  elseif k=="strategic" then state.image=validMat("levels/"..row.class..".png")
  elseif k=="fractions" then state.image=validMat("ssfractions/"..row.class..".png")
  elseif k=="planets" then local path=NetricsaPlanetFrame.Path(row.class);state.image=validMat(path);if state.image then state.imageAspect=NetricsaPlanetFrame.Aspect(path,state.image) end
  else state.image=mat("title_etricsa") end
 end
 local function read(row)
  if not row then return end
  local k=statusKey(row.kind);local d=NetricsaData
  if row.kind=="tactical" then return end
  if row.kind=="inventory" and not (d.WEAPONS or {})[row.class] then return end
  d.READ_STATUS=d.READ_STATUS or {};d.READ_STATUS[k]=d.READ_STATUS[k] or {}
  if not d.READ_STATUS[k][row.class] then d.READ_STATUS[k][row.class]=true;d.SaveProgress()end
  if NetricsaClassic and NetricsaClassic.Record then NetricsaClassic.Record(row.kind,row.class)end
  local field=({enemies="CurrentEnemy",weapons="CurrentWeapon",strategic="CurrentMap",fractions="CurrentFaction",planets="CurrentPlanet"})[row.kind]
  if field then frame[field]=row.class end
 end
 local function isRead(row)local d=NetricsaData.READ_STATUS;return row.kind=="tactical" or d and d[statusKey(row.kind)] and d[statusKey(row.kind)][row.class] end
 local function revealIndex()
  state.offset=math.Clamp(state.offset or 0,math.max(0,state.index-8),math.max(0,math.min(state.index-1,#state.rows-8)))
  if state.index>state.offset+7 and state.index<#state.rows then state.offset=math.min(state.index-7,math.max(0,#state.rows-8)) end
 end
 local function select(i,play)
  if #state.rows==0 then state.index=1;state.row=nil;state.lines={tr("empty")};state.title="";state.titleLines={};clearArt();return end
  state.index=math.Clamp(i,1,#state.rows);state.scroll=0;state.scrollFrom=nil;state.scrollTime=nil;state.keyScroll=nil;state.mouseScroll=nil;state.selectedAt=RealTime()
  revealIndex()
  local row=state.rows[state.index];state.row=row
  read(row);if NetricsaClassic and NetricsaClassic.Record then NetricsaClassic.Record(row.kind,row.class) end;_G.NetricsaCurrentTab=L("tabs",row.kind=="inventory" and "weapons" or row.kind)
  local desc=(NetricsaData.LoadDescription(row.class) or tr("empty")):gsub("\r\n","\n")
  local first,rest=desc:match("^([^\n]*)\n(.*)$")
  if first and string.Trim(first):lower()==string.Trim(row.name):lower() then desc=rest:gsub("^%s+","") end
  state.title=cap(row.name);state.titleLines=wrap(state.title,"title",42,808)
  state.lines=wrap(desc,"body",43,466)
  modelArt(row)
  if play then clickSound()end
 end
 local function openKind(k,wanted)
  state.kind=k;state.mode="messages";state.offset=0;state.rows=rows(k);state.row=nil
  local i=1;local found=false;local activeMap=game.GetMap()
  if wanted then for j,r in ipairs(state.rows)do if r.class==wanted then i=j;found=true;break end end end
  if not found and k=="all" then
   -- Keep the previous unread-message policy, but an unread mission is
   -- shown first so its introduction is not buried behind equipment cards.
   for j,r in ipairs(state.rows)do if not isRead(r)then i=j end end
   for j,r in ipairs(state.rows)do if r.kind=="strategic" and r.class==activeMap and not isRead(r)then i=j;break end end
  elseif not found and k=="strategic" then
   for j,r in ipairs(state.rows)do if r.class==activeMap then i=j;break end end
  end
  select(i,false)
 end
 local sections={"all","tactical","strategic","weapons","enemies","fractions","planets","inventory","statistics"}
 local function menuItems(mode)
  local result={}
  if mode=="categories" then for _,k in ipairs(sections)do result[#result+1]={name=categoryName(k),value=k}end
  elseif mode=="options" then result={{name=tr("styles"),value="styles"},{name=tr("language"),value="language"}}
  elseif mode=="styles" then for k in SortedPairs(STYLES)do result[#result+1]={name=k,value=k}end
  elseif mode=="language" then for _,k in ipairs({"en","ru","fr","de"})do result[#result+1]={name=k:upper(),value=k}end end
  return result
 end
 local function menu(mode)
  state.mode=mode;state.menuIndex=1;state.menuOffset=0;clearArt();clickSound()
 end
 local function showStats()
  state.mode="statistics";state.scroll=0;state.scrollFrom=nil;state.keyScroll=nil;state.mouseScroll=nil;clearArt();_G.NetricsaCurrentTab=L("tabs","statistics");RunConsoleCommand("netricsa_check")
 end
 local function confirmMenu()
  local r=menuItems(state.mode)[state.menuIndex];if not r then return end
  if state.mode=="categories" then if r.value=="statistics" then showStats()else openKind(r.value)end
  elseif state.mode=="options" then menu(r.value)
  else change(state.mode=="styles" and "style" or "language",r.value)end
  clickSound()
 end
 local function back()
  if state.mode=="messages" then frame:Close()
  elseif state.mode=="styles" or state.mode=="language" then menu("options")
  else state.mode="messages";select(state.index,false);clickSound()end
 end
 local function move(n)
  if state.mode=="messages" then select(state.index+n,true)
  elseif state.mode~="statistics" then
   local count=#menuItems(state.mode);state.menuIndex=math.Clamp(state.menuIndex+n,1,math.max(1,count))
   state.menuOffset=math.Clamp(state.menuOffset or 0,math.max(0,state.menuIndex-11),math.max(0,state.menuIndex-1));clickSound()
  end
 end
 local function textStart()
  return 236+math.max(0,math.min(2,#(state.titleLines or {}))-1)*35
 end
 local function maxVisible()
  return math.max(1,math.floor((491-textStart())/32))
 end
 local function visualScroll(now)
  if not state.scrollFrom then return state.scroll end
  return S.SmoothScroll(state.scrollFrom,state.scroll,now-state.scrollTime,state.scrollDuration)
 end
 local function scroll(n,quiet)
  if state.mode~="messages" then move(n);return end
  local target=math.Clamp(state.scroll+n,0,math.max(0,#(state.lines or {})-maxVisible()))
  if target==state.scroll then return end
  local now=RealTime()
  if quiet then
   state.scroll=target;state.scrollFrom=nil;state.scrollTime=nil
  else
   local from=visualScroll(now);state.scrollFrom=from;state.scrollTime=now;state.scrollDuration=math.Clamp(.14+math.abs(target-from)*.042,.16,.28);state.scroll=target
   if now>=(state.lastScrollSound or -1) then surface.PlaySound("netricsa/next_encounter/scroll.wav");state.lastScrollSound=now+.18 end
  end
 end
 local function pressScroll(key,dir)
  if state.mode~="messages" then scroll(dir);return end
  if state.keyScroll and state.keyScroll.key==key then return end
  scroll(dir);state.keyScroll={key=key,dir=dir,nextAt=RealTime()+.28}
 end
 local function repeatScroll(self)
  if state.mode~="messages" then state.keyScroll=nil;state.mouseScroll=nil;return end
  local t=RealTime()
  local key=state.keyScroll
  if key then
   if not input.IsKeyDown(key.key) then state.keyScroll=nil
   elseif t>=key.nextAt then scroll(key.dir);key.nextAt=t+.095 end
  end
  local m=state.mouseScroll
  if m then
   local x,y=self:CursorPos();x=(x-ox)/scale;y=(y-oy)/scale
   if not input.IsMouseDown(MOUSE_LEFT) or x<m.x or x>m.x+m.w or y<m.y or y>m.y+m.h then state.mouseScroll=nil
   elseif t>=m.nextAt then scroll(m.repeatDir);m.nextAt=t+.095 end
  end
 end
 local function drawNLogo(x,y,w,h)
  local logo=mat("logo_video_frames")
  if not logo:IsError() then
   local j=math.floor(RealTime()*15)%88;local tx=j%11;local ty=math.floor(j/11)
   surface.SetMaterial(logo);surface.SetDrawColor(WHITE)
   surface.DrawTexturedRectUV(ox+x*scale,oy+y*scale,w*scale,h*scale,(tx*132+.5)/1452,(ty*144+.5)/1152,((tx+1)*132-.5)/1452,((ty+1)*144-.5)/1152)
  end
 end
 local function topBar()
  drawNLogo(56,53,169,184)
  tex("title_etricsa",180,124,165,41)
  if state.mode~="messages" then text(tr(state.mode),570,136,28,LIME,"body","center") end
 end
 local function footer()
  local y=648
  -- Native purple GC back button. Additional PC navigation keeps every GM-NETRICSA section accessible.
  tex("helpbar_edge_left",14,y-7,5,39);tex("helpbar_outline_pix",19,y-7,921,39);tex("helpbar_edge_right",940,y-7,5,39)
  tex("button_z",16,y,70,44);text(tr("back"),94,y+6,35,WHITE);button(14,y-4,188,47,back)
  tex("button_x",425,y+3,32,32);text(tr("categories"),461,y+8,24,WHITE);button(418,y-4,180,47,function()menu("categories")end)
  tex("button_y",620,y+3,32,32);text(tr("options"),658,y+8,24,WHITE);button(610,y-4,162,47,function()menu("options")end)
  text(tr("statistics"),939,y+8,24,WHITE,"body","right");button(772,y-4,173,47,showStats)
 end
 local function envelope(row,x,y,selected)
  if not row then return end
  local base=selected and "letter_open" or isRead(row) and "letter_read" or "letter_unread"
  local color=row.kind=="enemies" and BLUE or (row.kind=="weapons" or row.kind=="inventory") and GREEN or RED
  local size=82
  if selected then
   local a=math.Clamp((RealTime()-(state.selectedAt or 0))/.14,0,1)
   size=82+9*a;x=x-(size-82)/2;y=y-(size-82)
  end
  tex(base,x,y,size,size);tex(base.."_col",x,y,size,size,color)
 end
 local function messages()
  if state.row and state.row.kind=="tactical" then
   -- Complete purple mark, not a solitary ETRICSA word.
   drawNLogo(58,268,123,136);tex("title_etricsa",151,319,182,46)
  elseif state.image and not state.model and not state.image:IsError() then
   if state.row and state.row.kind=="strategic" then coverM(state.image,62,233,272,236);tex("image_outline",59,230,278,242)
   else fitM(state.image,62,233,272,236,nil,state.imageAspect) end
  end
  local titleLines=state.titleLines or {}
  clip(96,174,822,88)
  for i=1,math.min(2,#titleLines)do text(titleLines[i],565,179+(i-1)*35,42,WHITE,"title","center")end
  unclip()
  local y=textStart();local max=maxVisible()
  clip(354,y,478,491-y+2)
  local v=visualScroll(RealTime());local first=math.floor(v);local shift=(v-first)*32
  for i=1,max+2 do local line=(state.lines or {})[i+first];if line then text(line,359,y+(i-1)*32-shift,43,WHITE)end end
  unclip()
  tex("arrow_u",831,242,42,42,state.scroll>0 and WHITE or Color(90,72,125,145))
  tex("arrow_d",831,442,42,42,state.scroll<math.max(0,#(state.lines or {})-max) and WHITE or Color(90,72,125,145))
  button(825,235,65,56,function()scroll(-3)end,-1);button(825,435,65,56,function()scroll(3)end,1)
  local x0=96;local space=96
  for i=1,8 do local j=i+state.offset;local x=x0+(i-1)*space;local row=state.rows[j];envelope(row,x,527,j==state.index and row~=nil)
   if row then button(x,519,90,94,function()select(j,true)end)end
  end
  tex("arrow_l",47,550,42,42,state.index>1 and WHITE or Color(90,72,125,145))
  tex("arrow_r",870,550,42,42,state.index<#state.rows and WHITE or Color(90,72,125,145))
  button(40,536,55,68,function()move(-1)end);button(865,536,55,68,function()move(1)end)
 end
 local function drawMenu()
  local title=state.mode=="categories" and tr("choose") or tr(state.mode)
  text(cap(title),W*.5,165,32,WHITE,"title","center")
  local items=menuItems(state.mode)
  for i=1,11 do local j=i+(state.menuOffset or 0);local item=items[j];if not item then break end
   local y=214+(i-1)*29
   if j==state.menuIndex then rect(245,y,470,29,Color(87,58,150,145))end
   text(item.name,480,y,27,j==state.menuIndex and WHITE or LIME,"body","center");button(245,y,470,29,function()state.menuIndex=j;confirmMenu()end)
  end
 end
 frame.Paint=function(self,w,h)
  if w~=fw or h~=fh then fw,fh=w,h;layout(w,h)end
  hits={};surface.SetDrawColor(0,0,0,255);surface.DrawRect(0,0,w,h)
  tex("background_raw",0,0,W,H)
  local t=(RealTime()*.028)%1; local bg=mat("background_raw")
  surface.SetMaterial(bg);surface.SetDrawColor(255,255,255,34)
  surface.DrawTexturedRectUV(ox,oy,W*scale,H*scale,t,0,1+t,1)
  topBar()
  if state.mode=="messages" then messages()
  elseif state.mode=="statistics" then
   fitM(mat("title_etricsa"),72,250,260,125,WHITE)
   text(cap(tr("statistics")),565,179,42,WHITE,"title","center")
   for i,line in ipairs(wrap(statText(),"body",43,466))do text(line,359,236+(i-1)*34,43,WHITE)end
  else drawMenu()end
  footer()
 end
 frame.OnMouseWheeled=function(self,n)if state.mode=="messages" then scroll(-n*3)else move(-n)end;return true end
 frame.OnMousePressed=function(self,code)
  if code~=MOUSE_LEFT then return end
  local x,y=self:CursorPos();x=(x-ox)/scale;y=(y-oy)/scale
  if self._nextencounterClosing then return end
  for _,b in ipairs(hits)do if x>=b.x and x<=b.x+b.w and y>=b.y and y<=b.y+b.h then
   b.fn()
   if b.repeatDir and state.mode=="messages" then state.mouseScroll={x=b.x,y=b.y,w=b.w,h=b.h,repeatDir=b.repeatDir,nextAt=RealTime()+.28} end
   return
  end end
  if state.mode=="messages" and state.model and state.rotation and x>=55 and x<=340 and y>=224 and y<=488 then
   S.RotationStart(state.rotation,x,RealTime());self:MouseCapture(true);self:SetCursor("sizewe")
  end
 end
 frame.OnMouseReleased=function(self,code)
  if code==MOUSE_LEFT then state.mouseScroll=nil end
  if code==MOUSE_LEFT and state.rotation and state.rotation.drag then
   local x=self:CursorPos();S.RotationMove(state.rotation,(x-ox)/scale);S.RotationEnd(state.rotation,RealTime());self:MouseCapture(false);self:SetCursor("arrow")
  end
 end
 local openedAt=RealTime();local closingAt;local closingAlpha=255
 frame:SetAlpha(0)
 frame.Think=function(self)
  local t=closingAt and math.Clamp((RealTime()-closingAt)/.30,0,1) or math.Clamp((RealTime()-openedAt)/.30,0,1)
  t=t*t*(3-2*t);self:SetAlpha(math.floor(closingAt and closingAlpha*(1-t) or 255*t))
  if self._nextencounterClosing then
   if state.finishClose then state.finishClose() end
   return
  end
  repeatScroll(self)
  if state.rotation and state.rotation.drag then
   if input.IsMouseDown(MOUSE_LEFT) then local x=self:CursorPos();S.RotationMove(state.rotation,(x-ox)/scale)
   else self:OnMouseReleased(MOUSE_LEFT) end
  end
 end
 frame.OnKeyCodePressed=function(self,k)
  if self._nextencounterClosing then return end
  if k==KEY_LEFT or k==KEY_A then if state.mode=="messages" then move(-1)else back()end
  elseif k==KEY_RIGHT or k==KEY_D then if state.mode=="messages" then move(1)else confirmMenu()end
  elseif k==KEY_UP or k==KEY_W then pressScroll(k,-1)
  elseif k==KEY_DOWN or k==KEY_S then pressScroll(k,1)
  elseif k==KEY_ENTER or k==KEY_PAD_ENTER then if state.mode=="messages" then move(1)else confirmMenu()end
  elseif k==KEY_ESCAPE or k==KEY_BACKSPACE then back()
  elseif k==KEY_X or k==KEY_TAB then menu("categories")
  elseif k==KEY_Y or k==KEY_O then menu("options")
  elseif k==KEY_HOME and state.mode=="messages" then
   if state.kind~="all" and state.kind~="strategic" then openKind("all",game.GetMap())
   else
    for j,row in ipairs(state.rows)do if row.kind=="strategic" and row.class==game.GetMap()then select(j,true);break end end
   end
  elseif k==KEY_F2 then showStats()
  elseif k==KEY_F3 then if state.mode=="messages"then move(1)end end
 end
 frame.OnKeyCodeReleased=function(self,k)
  if state.keyScroll and state.keyScroll.key==k then state.keyScroll=nil end
 end
 function S.OpenTab(tab)
  if not IsValid(frame) then return end
  for _,k in ipairs(sections)do if k~="all" and tab==L("tabs",k)then if k=="statistics" then showStats()else openKind(k,NetricsaClassic and NetricsaClassic.Take and NetricsaClassic.Take(k))end;return end end
 end
 function S.Refresh()
  if not IsValid(frame) or state.mode~="messages" then return end
  local wanted=state.row and state.row.class;local scrollPos=state.scroll
  state.rows=rows(state.kind);local i=math.Clamp(state.index,1,math.max(1,#state.rows))
  for j,row in ipairs(state.rows) do if row.class==wanted then i=j;break end end
  if state.rows[i] and state.rows[i].class==wanted then state.index=i;state.row=state.rows[i];state.scroll=scrollPos;revealIndex()
  else select(i,false)end
 end
 -- Crossfade like the recording; preserve the normal close hooks.
 local nativeClose=frame.Close
 frame.Close=function(self)
  if self._nextencounterClosing then return end
  self._nextencounterClosing=true;closingAt=RealTime();closingAlpha=self:GetAlpha();clickSound()
  if state.rotation and state.rotation.drag then S.RotationEnd(state.rotation,RealTime());self:MouseCapture(false);self:SetCursor("arrow") end
  state.finishClose=function()
   if not IsValid(self) or RealTime()-closingAt<.30 or self._nextencounterCloseFinished then return end
   self._nextencounterCloseFinished=true;nativeClose(self)
  end
 end
 frame.OnClose=function(self)
  clearArt()
  if not self._nextencounterClosed then self._nextencounterClosed=true;hook.Run("OnNetricsaClosed") end
 end
 frame.OnRemove=function()clearArt();S.OpenTab=nil;S.Refresh=nil end
 frame._netricsaResumeSnapshot=function()
  if state.mode=="statistics" then return {kind="statistics"} end
  return state.row and {kind=state.row.kind,card=state.row.class,scope=state.kind,scroll=state.scroll} or nil
 end
 local saved=frame._netricsaResumeRestore
 local restore=NetricsaClassic and NetricsaClassic.TakeTab and NetricsaClassic.TakeTab()
 local available=false;for _,k in ipairs(sections) do if restore==k and k~="statistics" then available=true end end
 if saved then
  if NetricsaClassic and NetricsaClassic.Take then NetricsaClassic.Take(restore) end
  if saved.kind=="statistics" then state.rows=rows("all");showStats()
  else
   openKind(saved.style=="Next Encounter" and saved.scope=="all" and "all" or saved.kind,saved.card)
   if saved.style=="Next Encounter" and (not saved.card or state.row and state.row.class==saved.card) then scroll(saved.scroll or 0,true) end
  end
 elseif available and (restore=="fractions" or restore=="planets" or restore=="inventory") then openKind(restore,NetricsaClassic.Take and NetricsaClassic.Take(restore))
 else openKind("all",available and NetricsaClassic.Take and NetricsaClassic.Take(restore) or nil)end
 clickSound()
 return frame
end
