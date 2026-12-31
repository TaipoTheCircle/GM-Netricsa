if not CLIENT then return end
NetricsaBuild=NetricsaBuild or {}
local S=NetricsaBuild
local native=include("netricsa/build_native_sprites.lua")
local cyan=Color(126,233,225)
local pale=Color(213,248,238)
local muted=Color(101,163,158)
local orange=Color(241,143,41)
local dark=Color(3,26,28)
local words={
 en={mission="MISSION DATA FILES",weapons="WEAPONS DATA FILES",inventory="INVENTORY DATA FILES",enemies="ENEMIES DATA FILES",exit="EXIT NETRICSA",back="RETURN TO DATA LIST",options="USER OPTIONS",reserved="RESERVED DATA STORAGE BITS",navigation="NETRICSA 1.0 NAVIGATION INSTRUCTIONS",help="UP/DOWN TO NAVIGATE  •  ENTER TO SELECT  •  O FOR OPTIONS  •  PAGE DOWN / ESC TO EXIT",page="PAGE",loading="GENERATING SPRITE...",missing="NO VISUAL DATA",empty="NO DATA AVAILABLE",styles="STYLES",language="LANGUAGE"},
 ru={mission="ДАННЫЕ МИССИИ",weapons="ДАННЫЕ ОБ ОРУЖИИ",inventory="ДАННЫЕ ИНВЕНТАРЯ",enemies="ДАННЫЕ О ПРОТИВНИКАХ",exit="ВЫХОД ИЗ ИНЕРТАНА",back="ВОЗВРАТ К СПИСКУ ДАННЫХ",options="НАСТРОЙКИ",reserved="ЗАРЕЗЕРВИРОВАННЫЕ ДАННЫЕ",navigation="ИНСТРУКЦИИ ПО НАВИГАЦИИ",help="ВВЕРХ / ВНИЗ — ВЫБОР  •  ENTER — ОТКРЫТЬ  •  O — НАСТРОЙКИ  •  ESC — НАЗАД",page="СТРАНИЦА",loading="СОЗДАНИЕ СПРАЙТА...",missing="НЕТ ИЗОБРАЖЕНИЯ",empty="НЕТ ДАННЫХ",styles="СТИЛИ",language="ЯЗЫК"},
 de={mission="MISSIONS-DATEN",weapons="WAFFEN-DATEN",inventory="INVENTAR-DATEN",enemies="GEGNER-DATEN",exit="NETRICSA VERLASSEN",back="ZUR DATENLISTE",options="OPTIONEN",reserved="RESERVIERTER DATENSPEICHER",navigation="NAVIGATION",help="HOCH/RUNTER — WAHL  •  ENTER — ÖFFNEN  •  O — OPTIONEN  •  ESC — ZURÜCK",page="SEITE",loading="SPRITE WIRD ERSTELLT...",missing="KEIN BILD",empty="KEINE DATEN",styles="STILE",language="SPRACHE"},
 fr={mission="DONNÉES DE MISSION",weapons="DONNÉES D'ARMES",inventory="INVENTAIRE",enemies="DONNÉES D'ENNEMIS",exit="QUITTER NETRICSA",back="RETOUR À LA LISTE",options="OPTIONS",reserved="DONNÉES RÉSERVÉES",navigation="INSTRUCTIONS DE NAVIGATION",help="HAUT/BAS — CHOISIR  •  ENTRÉE — OUVRIR  •  O — OPTIONS  •  ESC — RETOUR",page="PAGE",loading="CRÉATION DU SPRITE...",missing="AUCUNE IMAGE",empty="AUCUNE DONNÉE",styles="STYLES",language="LANGUE"}
}
local function tr(k) return (words[CurrentLang] or words.en)[k] or words.en[k] or k end
function S.IsActive() return STYLES and STYLES["Build Engine"] and NetricsaStyle==STYLES["Build Engine"] end
local asset="netricsa/build_engine/"
local mats={}
local function mat(n)
 if not mats[n] then mats[n]=Material(asset..n..".png","noclamp") end
 return mats[n]
end
local function point(fn)
 render.PushFilterMag(TEXFILTER.POINT);render.PushFilterMin(TEXFILTER.POINT)
 local ok,err=xpcall(fn,debug.traceback)
 render.PopFilterMin();render.PopFilterMag()
 if not ok then ErrorNoHalt("[Netricsa Build] "..tostring(err).."\n") end
end

-- Convert arbitrary third-party Source models to a small sequence of cached,
-- transparent, nearest-neighbour bitmap poses; never embed a DModelPanel.
local size,count=128,6
local cache={frames={}}
local function cleanup()
 if IsValid(cache.ent) then cache.ent:Remove() end
 cache.ent=nil;cache.pending=nil
end
local function reset(key,payload)
 cleanup();cache.key=key;cache.ready=0;cache.failed=false;cache.pending=payload
end
local function payload(kind,class,data)
 local p=NetricsaShatterverse and NetricsaShatterverse.Payload and NetricsaShatterverse.Payload(kind,class,data)
 if p then return p end
 local mdl=kind=="weapons" and NetricsaData.WeaponPreviewModel(class,data.mdl) or data.mdl
 if kind=="weapons" and not mdl then local def=weapons.GetStored(class);mdl=def and def.WorldModel end
 return {kind=kind,class=class,mdl=mdl,skin=data.skin or 0,groups={},key=kind..":"..class..":"..tostring(mdl)}
end
local function frameSlot(i)
 if not cache.frames[i] then
  local rt=GetRenderTarget("netricsa_build_sprite_"..i,size,size,false)
  local m=CreateMaterial("netricsa_build_bitmap_"..i,"UnlitGeneric",{["$basetexture"]=rt:GetName(),["$vertexcolor"]="1",["$vertexalpha"]="1",["$translucent"]="1",["$ignorez"]="1"})
  cache.frames[i]={rt=rt,mat=m}
 end
 return cache.frames[i]
end
local function camera(ent,kind,index)
 -- Normalize for large and very small imported models, but preserve aspect.
 local mn,mx=ent:GetRenderBounds()
 if not mn or not mx or (mx-mn):Length()<.01 then mn,mx=ent:OBBMins(),ent:OBBMaxs() end
 if not mn or not mx or (mx-mn):Length()<.01 then mn,mx=Vector(-16,-16,0),Vector(16,16,64) end
 local center=(mn+mx)*.5
 local d=kind=="weapons" and (Angle(5,35+(index-1)*60,0):Forward()) or Vector(1,.4,.04):GetNormalized()
 local ang=(-d):Angle();local right,up=ang:Right(),ang:Up();local half=(mx-mn)*.5
 local maxX,maxY,maxD=0,0,0
 for _,x in ipairs({-half.x,half.x}) do for _,y in ipairs({-half.y,half.y}) do for _,z in ipairs({-half.z,half.z}) do
  local v=Vector(x,y,z);maxX=math.max(maxX,math.abs(v:Dot(right)));maxY=math.max(maxY,math.abs(v:Dot(up)));maxD=math.max(maxD,v:Dot(d))
 end end end
 return center+d*(maxD+math.max(maxX,maxY)/math.tan(math.rad(18))*1.12+1),ang
end
local function prepare(p)
 if type(p.mdl)~="string" or p.mdl=="" or not file.Exists(p.mdl,"GAME") then return false end
 local ent=ClientsideModel(p.mdl,RENDERGROUP_OTHER);if not IsValid(ent) then return false end
 cache.ent=ent;ent:SetNoDraw(true);ent:SetPos(Vector());ent:SetAngles(Angle())
 ent:SetSkin(math.Clamp(p.skin or 0,0,math.max(0,ent:SkinCount()-1)))
 for k,v in pairs(p.groups or {}) do if k>=0 and k<ent:GetNumBodyGroups() then ent:SetBodygroup(k,v) end end
 if p.kind~="weapons" then
  if not NetricsaPreviewPose.Apply(ent,p.class,.23) then ent:Remove();cache.ent=nil;return false end
 end
 ent:SetPlaybackRate(0)
 return true
end
local function drawPose(p,i)
 local ent=cache.ent
 if not IsValid(ent) then if not prepare(p) then return false end;ent=cache.ent end
 ent:SetCycle((i-1)/count);ent:SetupBones()
 local pos,ang=camera(ent,p.kind,i)
 local slot=frameSlot(i)
 local pushed,alpha,blend,depth,started,lit=false,false,false,false,false,false
 local ok,err=xpcall(function()
  render.PushRenderTarget(slot.rt);pushed=true
  render.SetWriteDepthToDestAlpha(false);depth=true
  render.OverrideAlphaWriteEnable(true,true);alpha=true
  render.Clear(0,0,0,0,true,true)
  render.OverrideBlend(true,BLEND_SRC_ALPHA,BLEND_ONE_MINUS_SRC_ALPHA,BLENDFUNC_ADD,BLEND_ONE,BLEND_ONE_MINUS_SRC_ALPHA,BLENDFUNC_ADD);blend=true
  cam.Start3D(pos,ang,36,0,0,size,size,.1,math.max(10000,pos:Length()*3));started=true
  render.SuppressEngineLighting(true);lit=true
  render.ResetModelLighting(.24,.24,.24)
  render.SetModelLighting(0,.95,.92,.87);render.SetModelLighting(1,.43,.46,.46)
  render.SetModelLighting(2,.66,.66,.66);render.SetModelLighting(3,.31,.32,.34)
  render.SetModelLighting(4,.86,.86,.82);render.SetModelLighting(5,.25,.25,.29)
  render.SetColorModulation(1,1,1);render.SetBlend(1);ent:DrawModel()
 end,debug.traceback)
 if lit then render.SuppressEngineLighting(false) end
 if started then cam.End3D() end
 if blend then render.OverrideBlend(false) end
 if alpha then render.OverrideAlphaWriteEnable(false,false) end
 if depth then render.SetWriteDepthToDestAlpha(true) end
 if pushed then render.PopRenderTarget() end
 if not ok then ErrorNoHalt("[Netricsa Build sprite] "..tostring(err).."\n") end
 return ok
end
hook.Add("PostRender","NetricsaBuildBitmapFrames",function()
 if not S.IsActive() or not IsValid(_G.NetricsaFrame) or not _G.NetricsaFrame:IsVisible() then cleanup();return end
 if not cache.pending then return end
 if drawPose(cache.pending,cache.ready+1) then
  cache.ready=cache.ready+1
  if cache.ready>=count then cleanup() end
 else cache.failed=true;cleanup() end
end)
hook.Add("ShutDown","NetricsaBuildSpriteCleanup",cleanup)
local function nativeEntry(class,data)
 local n=native[class]
 if not n or (data.skin or 0)~=0 then return end
 for _,v in ipairs(data.bodygroups or {}) do if v~=0 then return end end
 return n
end

local function category(k)
 local d=NetricsaData or {}
 if k=="weapons" or k=="enemies" then return d[k=="weapons" and "WEAPONS" or "ENEMIES"] or {} end
 if k=="strategic" then return d.SAVED_MAPS or {} end
 if k=="inventory" then
  local rows={}
  local ply=LocalPlayer()
  if IsValid(ply) then for _,w in ipairs(ply:GetWeapons()) do if IsValid(w) then local class=w:GetClass();rows[class]=(d.WEAPONS or {})[class] or {mdl=w:GetModel(),skin=w:GetSkin()} end end end
  return rows
 end
 local rows={}
 local pattern=k=="fractions" and "ssfrac_*.lua" or k=="planets" and "ss_planet_*.lua" or nil
 if pattern then for _,name in ipairs(file.Find("lua/netricsa/descriptions/"..(CurrentLang or "en").."/"..pattern,"GAME") or {}) do rows[string.StripExtension(name)]=true end end
 return rows
end
local function displayName(class)
 return NetricsaData.GetEnemyDisplayName(class) or class
end
local function rowList(k)
 local result={}
 local found=category(k)
 for class,data in pairs(found) do if type(class)=="string" then result[#result+1]={class=class,data=type(data)=="table" and data or {},name=displayName(class)} end end
 table.sort(result,function(a,b) if a.name==b.name then return a.class<b.class end return a.name<b.name end)
 if k=="enemies" or k=="weapons" then
  local locked={}
  for class,_ in pairs(native) do
   local correct=k=="enemies" and string.StartWith(class,"npc_") or k=="weapons" and string.StartWith(class,"weapon_")
   local installed=k=="enemies" and scripted_ents.GetStored(class) or k=="weapons" and weapons.GetStored(class)
   if correct and installed and not found[class] then locked[#locked+1]=class end
  end
  table.sort(locked)
  for _,class in ipairs(locked) do result[#result+1]={class=class,name=tr("reserved"),locked=true} end
 end
 return result
end
local function sound(k) surface.PlaySound("netricsa/build_engine/"..k..".ogg") end
local function title(text)
 return text -- native English headings are uppercase; keep UTF-8 localized headings intact
end

function S.BuildFrame(frame,change)
 hook.Remove("Think","NetricsaHotkeys")
 frame._build=true;frame._codexNativeClose=true
 frame:SetDeleteOnClose(true);frame:SetKeyboardInputEnabled(true);frame:SetMouseInputEnabled(true)
 frame:SetCursor("arrow")
 local current={mode="main",index=1,offset=0,scroll=0}
 local lastReading
 local hits={}
 local w,h=frame:GetWide(),frame:GetTall()
 local function sx(x)return x*w/1152 end
 local function sy(y)return y*h/720 end
 local function fonts()
  surface.CreateFont("NetricsaBuildList",{font="Netricsa Classic Console",size=math.max(12,math.floor(h*20/720)),weight=400,extended=true,antialias=false})
  surface.CreateFont("NetricsaBuildHeading",{font="Netricsa Classic Display",size=math.max(15,math.floor(h*29/720)),weight=400,extended=true,antialias=false})
  surface.CreateFont("NetricsaBuildBody",{font="Netricsa Classic Console",size=math.max(12,math.floor(h*15/720)),weight=400,extended=true,antialias=false})
 end
 fonts()
 local function text(s,x,y,col,font,align)
  draw.SimpleText(s,font or "NetricsaBuildList",sx(x),sy(y),col or cyan,align or TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP)
 end
 local function quad(m,x,y,a,b)
  if not m or m:IsError() then return end
  surface.SetMaterial(m);surface.SetDrawColor(255,255,255,255);surface.DrawTexturedRect(sx(x),sy(y),sx(a),sy(b))
 end
 local function bg(key) quad(mat(key),0,0,1152,720) end
 local function rowButton(label,x,y,wide,height,idx,col,click)
  hits[#hits+1]={x=sx(x),y=sy(y),w=sx(wide),h=sy(height),index=idx,click=click}
  local color=col or cyan
  if idx==current.index then
   local f=0.83+math.sin(RealTime()*7)*.17;color=Color(math.floor(pale.r*f),math.floor(pale.g*f),math.floor(pale.b*f))
   local m=mat("tile_"..(3200+math.floor(RealTime()*15)%8))
   point(function() quad(m,x-26,y+1,22,22) end)
  end
  render.SetScissorRect(sx(x),sy(y),sx(x+wide),sy(y+height),true)
  text(label,x,y+1,color)
  render.SetScissorRect(0,0,0,0,false)
 end
 local function changeMode(mode,k)
  if frame._netricsaResumeSnapshot then local t=frame._netricsaResumeSnapshot();if t then lastReading=t end end
  cleanup();current={mode=mode,kind=k,index=1,offset=0,scroll=0}
  if mode=="list" then current.rows=rowList(k) end
  if mode=="tactical" or mode=="statistics" or mode=="list" then _G.NetricsaCurrentTab=L("tabs",k=="inventory" and "weapons" or k or mode) end
 end
 local function statText()
  local d=stats_maxEnemies or stats_totalEnemies or 0
  local secs=stats_startTime and stats_startTime>0 and math.max(0,CurTime()-stats_startTime) or 0
  local labels=CurrentLang=="ru" and {"УНИЧТОЖЕНО","СЕКРЕТЫ","ВРЕМЯ","ОЧКИ"} or {"ENEMIES","SECRETS","TIME","SCORE"}
  return labels[1]..": "..tostring(stats_kills or 0).." / "..tostring(d).."\n\n"..labels[2]..": "..tostring(stats_secrets or 0).." / "..tostring(stats_secrets_total or 0).."\n\n"..labels[3]..": "..string.ToMinutesSeconds(secs).."\n\n"..labels[4]..": "..tostring(stats_total_score or 0)
 end
 local function readCard(row)
  if row.locked then surface.PlaySound("buttons/button10.wav");return end
  local k=current.kind
  current.returnIndex=current.index;current.returnOffset=current.offset
  current.mode="card";current.row=row;current.index=1;current.scroll=0
  if NetricsaClassic and NetricsaClassic.Record then NetricsaClassic.Record(k,row.class) end
  local key=k=="strategic" and "maps" or k=="inventory" and "weapons" or k
  local status=NetricsaData.READ_STATUS
  if status and (k~="inventory" or (NetricsaData.WEAPONS or {})[row.class]) then status[key]=status[key] or {};status[key][row.class]=true;NetricsaData.SaveProgress() end
  local desc=NetricsaData.LoadDescription(row.class) or tr("empty")
  desc=desc:gsub("\r\n","\n")
  local first,rest=desc:match("^([^\n]*)\n(.*)$")
  if first and string.Trim(first)==string.Trim(row.name) then desc=rest:gsub("^%s+","") end
  current.text=desc
  if k=="enemies" or k=="weapons" or k=="inventory" then
   local typeName=k=="enemies" and "enemies" or "weapons"
   current.native=nativeEntry(row.class,row.data)
   if not current.native then local p=payload(typeName,row.class,row.data);current.payload=p;if cache.key~=p.key or cache.ready<count then reset(p.key,p) end end
  end
  sound("select")
 end
 local function back()
  sound("back")
  if current.mode=="card" then
   local i,o=current.returnIndex,current.returnOffset
   changeMode("list",current.kind);current.index=i or 1;current.offset=o or 0
  elseif current.mode=="list" or current.mode=="options" or current.mode=="statistics" or current.mode=="tactical" then changeMode("main")
  elseif current.mode=="picker" then changeMode("options")
  else frame:Close() end
 end
 local function options()
  changeMode("options")
 end
 local function mainRows()
  return {
   {name=L("tabs","tactical"),go=function()changeMode("tactical");current.text=NetricsaData.LoadDescription("infonetricsa") or tr("empty")end},
   {name=tr("mission"),go=function()changeMode("list","strategic")end},
   {name=tr("weapons"),go=function()changeMode("list","weapons")end},
   {name=tr("inventory"),go=function()changeMode("list","inventory")end},
   {name=tr("enemies"),go=function()changeMode("list","enemies")end},
   {name=L("tabs","fractions"),go=function()changeMode("list","fractions")end},
   {name=L("tabs","planets"),go=function()changeMode("list","planets")end},
   {name=L("tabs","statistics"),go=function()changeMode("statistics")end},
   {name=tr("options"),go=options},
   {name=tr("exit"),go=function()frame:Close()end}
  }
 end
 local function optionRows()
  return {
   {name=tr("styles"),go=function()changeMode("picker","style");current.rows={};for k in SortedPairs(STYLES) do current.rows[#current.rows+1]={name=k,value=k}end end},
   {name=tr("language"),go=function()changeMode("picker","language");current.rows={};for k in SortedPairs(LANGUAGES) do current.rows[#current.rows+1]={name=k:upper(),value=k}end end},
   {name=tr("back"),go=back}
  }
 end
 local function listSize()
  if current.mode=="main" then return #mainRows() elseif current.mode=="options" then return #optionRows() elseif current.mode=="picker" or current.mode=="list" then return #(current.rows or {})+1 end
  return 1
 end
 local function move(n)
  local total=listSize();current.index=math.Clamp(current.index+n,1,math.max(total,1))
  if current.mode=="list" or current.mode=="picker" then
   current.offset=math.max(0,math.min(current.offset,current.index-1))
   if current.index>current.offset+13 then current.offset=current.index-13 end
  end
  sound("move")
 end
 local function selectCurrent()
  if current.mode=="main" or current.mode=="options" then local t=(current.mode=="main" and mainRows() or optionRows())[current.index];if t then sound("select");t.go() end
  elseif current.mode=="list" then local row=current.rows[current.index];if row then readCard(row) else back() end
  elseif current.mode=="picker" then local row=current.rows[current.index];if row then sound("select");change(current.kind,row.value) else back() end
  elseif current.mode=="card" or current.mode=="statistics" or current.mode=="tactical" then back() end
 end
 local function wheel(n)
  if current.mode=="card" or current.mode=="tactical" or current.mode=="statistics" then current.scroll=math.max(0,(current.scroll or 0)-n*3) else move(-n) end
 end
 frame.OnMouseWheeled=function(self,delta)wheel(delta);return true end
 frame.OnMousePressed=function(self,code)
  if code~=MOUSE_LEFT then return end
  local x,y=self:CursorPos()
  for _,b in ipairs(hits) do if x>=b.x and x<=b.x+b.w and y>=b.y and y<=b.y+b.h then current.index=b.index;if b.click then b.click() else selectCurrent() end;return end end
 end
 frame.OnKeyCodePressed=function(self,key)
  if key==KEY_UP or key==KEY_W then if current.mode=="card" or current.mode=="tactical" or current.mode=="statistics" then wheel(1) else move(-1) end
  elseif key==KEY_DOWN or key==KEY_S then if current.mode=="card" or current.mode=="tactical" or current.mode=="statistics" then wheel(-1) else move(1) end
  elseif key==KEY_ENTER or key==KEY_PAD_ENTER or key==KEY_E then selectCurrent()
  elseif key==KEY_ESCAPE or key==KEY_BACKSPACE or key==KEY_LEFT then back()
  elseif key==KEY_PAGEDOWN then frame:Close()
  elseif key==KEY_O then options()
  elseif key==KEY_F2 then changeMode("statistics") end
 end
 local function wrap(s,width,font)
  surface.SetFont(font)
  local result={}
  for _,ln in ipairs(string.Explode("\n",s or "")) do
   if ln=="" then result[#result+1]="" else
    local cur=""
    for word in string.gmatch(ln,"%S+") do
     local nextLine=cur=="" and word or cur.." "..word
     local tw=surface.GetTextSize(nextLine)
     if tw>width and cur~="" then result[#result+1]=cur;cur=word else cur=nextLine end
    end
    if cur~="" then result[#result+1]=cur end
   end
  end
  return result
 end
 local function bodyText(s,x,y,wide,tall)
  local font="NetricsaBuildBody"
  local lines=wrap(s,sx(wide),font)
  local step=18;local max=math.floor(tall/step)
  current.scroll=math.Clamp(current.scroll or 0,0,math.max(0,#lines-max))
  render.SetScissorRect(sx(x),sy(y),sx(x+wide),sy(y+tall),true)
  for i=1,max do local v=lines[i+current.scroll];if v then text(v,x,y+(i-1)*step,cyan,font)end end
  render.SetScissorRect(0,0,0,0,false)
  if #lines>max then text(tr("page").." "..(math.floor(current.scroll/max)+1).."/"..math.ceil(#lines/max),x+wide,y+tall,muted,font,TEXT_ALIGN_RIGHT) end
 end
 local function cardHeading(name,x,y,wide)
  local font="NetricsaBuildHeading";local rows=wrap(name,sx(wide),font)
  render.SetScissorRect(sx(x),sy(y),sx(x+wide),sy(y+66),true)
  for i=1,math.min(2,#rows) do text(rows[i],x,y+(i-1)*32,pale,font) end
  render.SetScissorRect(0,0,0,0,false)
  return y+math.min(2,#rows)*32+5
 end
 local function drawCard()
  local k,row=current.kind,current.row
  if not row then return end
  local sprite=k=="enemies" or k=="weapons" or k=="inventory"
  bg(k=="enemies" and "enemy" or sprite and "weapon" or "mission")
  if sprite then
   -- The original background contains English field labels. Reuse the same
   -- native blank left grid texture over only the text area, so localized and
   -- arbitrarily long database descriptions can use the exact frame.
   local m=mat("mission")
   if not m:IsError() then surface.SetMaterial(m);surface.SetDrawColor(255,255,255,255);surface.DrawTexturedRectUV(sx(579),sy(155),sx(525),sy(476),579/1152,155/720,1104/1152,631/720) end
   local entData=row.data
   render.SetScissorRect(sx(39),sy(155),sx(564),sy(632),true)
   if current.native then
    local n=current.native;local tile=n.frames[math.floor(RealTime()*n.fps)%#n.frames+1];local m=mat("tile_"..tile)
    local tw=m:Width()*n.scale*1152/320;local th=m:Height()*n.scale*720/200
    local scale=math.min(1,505/math.max(tw,1),448/math.max(th,1))
    point(function()quad(m,208.8-tw*scale/2+70,403.2-th*scale/2,tw*scale,th*scale)end)
   elseif cache.key==current.payload.key and cache.ready>0 then
    local i=cache.ready<count and 1 or (math.floor(RealTime()*7)%count)+1
    point(function()
     render.OverrideBlend(true,BLEND_ONE,BLEND_ONE_MINUS_SRC_ALPHA,BLENDFUNC_ADD,BLEND_ONE,BLEND_ONE_MINUS_SRC_ALPHA,BLENDFUNC_ADD)
     quad(cache.frames[i].mat,87,176,432,432)
     render.OverrideBlend(false)
    end)
   elseif cache.failed then
    local icon=Material("entities/"..row.class..".png","noclamp")
    if icon:IsError() then text(tr("missing"),303,385,muted,"NetricsaBuildBody",TEXT_ALIGN_CENTER)
    else point(function()quad(icon,190,274,220,220)end)end
   else text(tr("loading"),303,385,muted,"NetricsaBuildBody",TEXT_ALIGN_CENTER) end
   render.SetScissorRect(0,0,0,0,false)
   local y=cardHeading(row.name,588,163,505)
   bodyText(current.text,588,y,505,604-y)
  else
   local path=k=="strategic" and "levels/"..row.class..".png" or k=="fractions" and "ssfractions/"..row.class..".png" or k=="planets" and NetricsaPlanetFrame.Path(row.class)
   if path and file.Exists("materials/"..path,"GAME") then
    local m=Material(path,"noclamp smooth")
    NetricsaStaticFrame.Draw(path,m,sx(52),sy(213),sx(500),sy(344))
    local y=cardHeading(row.name,589,162,505);bodyText(current.text,589,y,505,608-y)
   else local y=cardHeading(row.name,45,162,1060);bodyText(current.text,45,y,1060,607-y) end
  end
  rowButton(tr("back"),40,665,690,30,1,cyan,back)
 end
 frame.Paint=function(self,W,H)
  if W~=w or H~=h then w,h=W,H;fonts() end
  hits={}
  surface.SetDrawColor(dark);surface.DrawRect(0,0,w,h)
  if current.mode=="card" then drawCard();return end
  bg("menu")
  if current.mode=="main" or current.mode=="options" then
   if current.mode=="options" then text(tr("options"),42,178,pale,"NetricsaBuildHeading") end
   local rows=current.mode=="main" and mainRows() or optionRows()
   local start=current.mode=="main" and 225 or 230
   for i,row in ipairs(rows) do
    local y=start+(i-1)*31
    if current.mode=="main" and i==#rows then y=660 end
    rowButton(row.name,42,y,1020,29,i)
   end
   text(tr("navigation"),42,530,pale,"NetricsaBuildBody")
   bodyText(tr("help"),42,560,1070,64)
  elseif current.mode=="statistics" or current.mode=="tactical" then
   text(L("tabs",current.mode),42,174,pale,"NetricsaBuildHeading")
   bodyText(current.mode=="statistics" and statText() or current.text,42,218,1060,382)
   rowButton(tr("back"),42,665,1020,29,1,cyan,back)
  else
   local label=current.mode=="picker" and tr(current.kind=="style" and "styles" or "language") or L("tabs",current.kind=="inventory" and "weapons" or current.kind)
   if current.kind=="inventory" then label=tr("inventory") end
   text(label,42,174,pale,"NetricsaBuildHeading")
   local rows=current.rows or {};local max=#rows+1
   for i=1,13 do local j=i+current.offset
    if j>max then break end
    local r=rows[j];rowButton(r and r.name or tr("back"),42,220+(i-1)*29,1045,27,j,r and r.locked and orange or cyan)
   end
   text(tr("page").." "..(math.floor(current.offset/13)+1).."/"..math.max(1,math.ceil(max/13)),45,650,muted,"NetricsaBuildBody")
   text(tr("help"),45,679,muted,"NetricsaBuildBody")
  end
 end
 function S.OpenTab(tab)
  if not IsValid(frame) then return end
  for _,k in ipairs({"strategic","weapons","enemies","fractions","planets","statistics","tactical"}) do
   if tab==L("tabs",k) then
    if current.kind==k or current.mode==k then return end
    if k=="statistics" then changeMode("statistics")
    elseif k=="tactical" then changeMode("tactical");current.text=NetricsaData.LoadDescription("infonetricsa") or tr("empty")
    else changeMode("list",k) end
    return
   end
  end
 end
 function S.Refresh()
  if not IsValid(frame) or current.mode~="list" then return end
  local selected=current.rows[current.index] and current.rows[current.index].class
  current.rows=rowList(current.kind)
  if selected then for i,row in ipairs(current.rows) do if row.class==selected then current.index=i;break end end end
  current.index=math.Clamp(current.index,1,#current.rows+1)
  current.offset=math.Clamp(current.offset,0,math.max(0,#current.rows-12))
 end
 frame._netricsaResumeSnapshot=function()
  if current.mode=="card" and current.row then return {kind=current.kind,card=current.row.class,scroll=current.scroll} end
  if current.mode=="tactical" or current.mode=="statistics" then return {kind=current.mode,scroll=current.scroll} end
  if current.mode=="list" then
   -- Navigating back does not replace the card just read with an unviewed row.
   if lastReading and lastReading.kind==current.kind and lastReading.card then return lastReading end
   return {kind=current.kind,mode="list"}
  end
  return lastReading
 end
 local saved=frame._netricsaResumeRestore
 if saved then
  if NetricsaClassic and NetricsaClassic.TakeTab then local k=NetricsaClassic.TakeTab();if k and NetricsaClassic.Take then NetricsaClassic.Take(k) end end
  if saved.kind=="tactical" then changeMode("tactical");current.text=NetricsaData.LoadDescription("infonetricsa") or tr("empty")
  elseif saved.kind=="statistics" then changeMode("statistics")
  else
   changeMode("list",saved.kind)
   if saved.card then for i,row in ipairs(current.rows) do if row.class==saved.card and not row.locked then current.index=i;current.offset=math.max(0,i-13);readCard(row);break end end end
  end
  if saved.style=="Build Engine" and (not saved.card or current.row and current.row.class==saved.card) then current.scroll=saved.scroll or 0 end
 end
 frame.OnClose=function()cleanup();hook.Run("OnNetricsaClosed")end
 frame.OnRemove=function()cleanup();S.OpenTab=nil;S.Refresh=nil end
 return frame
end
