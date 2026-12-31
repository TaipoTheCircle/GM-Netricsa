if not CLIENT then return end
-- Native GBA Advance-style interface, at an integer-scaled 240x160 resolution.
NetricsaAdvance=NetricsaAdvance or {}
local S=NetricsaAdvance
function S.IsActive() return (not NetricsaOriginalInterfaceEnabled or NetricsaOriginalInterfaceEnabled()) and STYLES and STYLES.SSA and NetricsaStyle==STYLES.SSA end
local glyphs=include("netricsa/advance_glyphs.lua") or {}
local native={
 npc_vj_ssc_headman_kamikaze="enemies/01_beheaded_kamikazi",npc_vj_ssc_werebull="enemies/02_syrian_werebull",
 npc_vj_ssc_scorpman_aludran="enemies/07_aludran_arachnoid",npc_vj_ssc_beast="enemies/08_aludran_reptiloid",
 weapon_ss_chainsaw="weapons/01_chainsaw",weapon_ss_colt="weapons/02_schofield_pistol",
 weapon_ss_doubleshotgun="weapons/03_double_barrel_coach_gun",weapon_ss_tommygun="weapons/04_thompson_sub_machine_gun",
 weapon_ss_minigun="weapons/05_mini_gun",weapon_ss_rocketlauncher="weapons/06_rocket_launcher",weapon_ss_cannon="weapons/10_sbc_cannon",
}
local mats={}
local function mat(n)
 if not mats[n] then mats[n]=Material("netricsa/advance/"..n..".png","noclamp") end
 return mats[n]
end
local WHITE=Color(255,255,255)
local GOLD=Color(255,230,0)
local PALE=Color(220,225,129)
local GREEN=Color(0,148,0)
local BRIGHT=Color(131,255,0)
local BLACK=Color(0,30,0,66)
local words={
 en={tactical="tactical data",strategic="strategic data",weapons="weapons",enemies="enemies",statistics="statistics",fractions="factions",planets="planets",inventory="inventory",options="options",styles="styles",language="language",back="back",exit="exit",list="data list",enemy="Enemy",weapon="Weapon",enemyStats="Enemy Stats",weaponStats="Weapon Data",entry="Entry",discovered="Discovered",reward="Reward",portrait="Portrait",native="Original GBA",generated="GMod sprite",empty="No data available",yes="Yes",loading="Scanning...",missing="No portrait",previous="previous",next="next",score="Score",kills="Kills",secrets="Secrets",time="Time",help="ENTER: LIST  O: OPTIONS"},
 ru={tactical="тактика",strategic="стратегия",weapons="оружие",enemies="противники",statistics="статистика",fractions="фракции",planets="планеты",inventory="инвентарь",options="настройки",styles="стили",language="язык",back="назад",exit="выход",list="список данных",enemy="Враг",weapon="Оружие",enemyStats="Данные врага",weaponStats="Данные оружия",entry="Запись",discovered="Обнаружен",reward="Награда",portrait="Портрет",native="Оригинал GBA",generated="Спрайт GMod",empty="Нет данных",yes="Да",loading="Сканирование...",missing="Нет портрета",previous="назад",next="далее",score="Очки",kills="Убито",secrets="Секреты",time="Время",help="ENTER: СПИСОК  O: ОПЦИИ"},
 de={tactical="Taktik",strategic="Strategie",weapons="Waffen",enemies="Gegner",statistics="Statistik",fractions="Fraktionen",planets="Planeten",inventory="Inventar",options="Optionen",styles="Stile",language="Sprache",back="Zurück",exit="Ende",list="Datenliste",enemy="Gegner",weapon="Waffe",enemyStats="Gegnerdaten",weaponStats="Waffendaten",entry="Eintrag",discovered="Entdeckt",reward="Belohnung",portrait="Porträt",native="Original GBA",generated="GMod Sprite",empty="Keine Daten",yes="Ja",loading="Scanne...",missing="Kein Bild",previous="zurück",next="weiter",score="Punkte",kills="Gegner",secrets="Geheimnisse",time="Zeit",help="ENTER: LISTE  O: OPTIONEN"},
 fr={tactical="tactique",strategic="stratégie",weapons="armes",enemies="ennemis",statistics="stats",fractions="factions",planets="planètes",inventory="inventaire",options="options",styles="styles",language="langue",back="retour",exit="sortie",list="liste des données",enemy="Ennemi",weapon="Arme",enemyStats="Infos ennemi",weaponStats="Infos arme",entry="Entrée",discovered="Découvert",reward="Récompense",portrait="Portrait",native="Original GBA",generated="Sprite GMod",empty="Aucune donnée",yes="Oui",loading="Analyse...",missing="Pas d'image",previous="retour",next="suivant",score="Score",kills="Ennemis tués",secrets="Secrets",time="Temps",help="ENTREE: LISTE  O: OPTIONS"},
}
local function tr(k) return (words[CurrentLang] or words.en)[k] or words.en[k] or k end
local function chars(s) return string.gmatch(tostring(s or ""),"[^\128-\191][\128-\191]*") end
local aliases={["–"]="-",["—"]="-",["…"]=".",["’"]="'",["‘"]="'",["“"]='"',["”"]='"',["«"]="<",["»"]=">",["×"]="x",["\194\160"]=" "}
local function glyph(ch)
 ch=aliases[ch] or ch
 if ch==" " or ch=="\t" then return nil,3 end
 local g=glyphs[ch] or glyphs["?"]
 return g,g and g[4] or 4
end
local function width(s)
 local n=0
 for ch in chars(s) do local _,w=glyph(ch);n=n+w end
 return n
end
local function clip(s,max)
 local n,o=0,{}
 for ch in chars(s) do local _,w=glyph(ch);if n+w>max then break end;o[#o+1]=ch;n=n+w end
 return table.concat(o)
end
local function wrap(s,max)
 local out={}
 for line in (tostring(s or ""):gsub("\r\n","\n"):gsub("\r","\n").."\n"):gmatch("(.-)\n") do
  local cur=""
  for word in line:gmatch("%S+") do
   if width(word)>max then
    if cur~="" then out[#out+1]=cur;cur="" end
    for ch in chars(word) do if width(cur..ch)>max then out[#out+1]=cur;cur="" end;cur=cur..ch end
   elseif cur=="" then cur=word
   elseif width(cur.." "..word)>max then out[#out+1]=cur;cur=word
   else cur=cur.." "..word end
  end
  out[#out+1]=cur
 end
 return out
end
S.Width=width;S.Wrap=wrap
local function genericMaterial(path)
 if not path or not file.Exists("materials/"..path,"GAME") then return end
 local m=Material(path,"noclamp");if not m:IsError() then return m end
end
local function nativeImage(row)
 local d=row.data or {}
 if (d.skin or 0)~=0 then return end
 for _,v in pairs(d.bodygroups or {}) do if v~=0 then return end end
 local n=native[row.class]
 if not n then return end
 local m=mat(n)
 if m and not m:IsError() then return m end
end
S.NativeImage=nativeImage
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
 local pattern=k=="fractions" and "ssfrac_*.lua" or k=="planets" and "ss_planet_*.lua"
 if pattern then for _,name in ipairs(file.Find("lua/netricsa/descriptions/"..(CurrentLang or "en").."/"..pattern,"GAME") or {}) do rows[string.StripExtension(name)]=true end end
 return rows
end
local function rowList(k)
 local result={}
 for class,d in pairs(category(k)) do if type(class)=="string" then
  result[#result+1]={class=class,data=type(d)=="table" and d or {},name=NetricsaData.GetEnemyDisplayName(class) or class}
 end end
 table.sort(result,function(a,b) if a.name==b.name then return a.class<b.class end return a.name<b.name end)
 return result
end
local function caption(k)
 return k=="enemies" and tr("enemy") or (k=="weapons" or k=="inventory") and tr("weapon") or tr(k)
end
local function body(row)
 local s=NetricsaData.LoadDescription(row.class) or tr("empty")
 s=s:gsub("\r\n","\n")
 local first,rest=s:match("^([^\n]*)\n(.*)$")
 if first and string.Trim(first)==string.Trim(row.name) then s=rest:gsub("^%s+","") end
 return s
end
local function statText()
 local found,total=stats_secrets or 0,stats_secrets_total or 0
 local a,b=hook.Run("Netricsa_MapSecrets")
 if type(a)=="number" and type(b)=="number" and b>=0 then total=math.floor(b);found=math.Clamp(math.floor(a),0,total) end
 local t=stats_startTime and stats_startTime>0 and math.max(0,CurTime()-stats_startTime) or 0
 return tr("score").." - "..tostring(NetricsaData.GetTotalScore and NetricsaData.GetTotalScore() or stats_total_score or 0).."\n"..tr("kills").." - "..tostring(stats_kills or 0).." / "..tostring(stats_maxEnemies or stats_totalEnemies or 0).."\n"..tr("secrets").." - "..found.." / "..total.."\n"..tr("time").." - "..string.ToMinutesSeconds(t)
end
local size,count=64,1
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
  local rt=GetRenderTarget("netricsa_advance_portrait_v2_"..i,size,size,false)
  local m=CreateMaterial("netricsa_advance_portrait_bitmap_v2_"..i,"UnlitGeneric",{["$basetexture"]=rt:GetName(),["$vertexcolor"]="1",["$vertexalpha"]="1",["$translucent"]="1",["$ignorez"]="1"})
  cache.frames[i]={rt=rt,mat=m}
 end
 return cache.frames[i]
end
-- Generate a close portrait of upright creatures. Weapon and horizontal
-- creature previews keep their original full-object framing.
function S.PortraitBounds(ent,mn,mx,kind)
 if kind=="weapons" then return mn,mx,false end
 local h=mx.z-mn.z;local horizontal=math.max(mx.x-mn.x,mx.y-mn.y)
 if h<.01 then return mn,mx,false end
 local head
 for _,name in ipairs({"ValveBiped.Bip01_Head1","Bip01 Head","Bip01_Head","head","Head","head1","bip_head"}) do
  local id=ent:LookupBone(name)
  if id then local p=ent:GetBonePosition(id);if p and p.z>=mn.z+h*.42 and p.z<=mx.z+h*.1 then head=p;break end end
 end
 if not head then
  for i=0,math.min((ent:GetBoneCount() or 0)-1,192) do
   local n=string.lower(ent:GetBoneName(i) or "")
   if n:find("head",1,true) and not n:find("headcrab",1,true) and not n:find("attachment",1,true) then
    local p=ent:GetBonePosition(i);if p and p.z>=mn.z+h*.50 and p.z<=mx.z+h*.1 then head=p;break end
   end
  end
 end
 if not head and h<horizontal*1.12 then return mn,mx,false end
 local center=(mn+mx)*.5
 if head then center.x=center.x*.35+head.x*.65;center.y=center.y*.35+head.y*.65 end
 local top=mx.z
 -- Use the top of the original bounds so horns/ears aren't cropped.
 -- Upper 48%: head, neck, shoulders and upper chest, no legs.
 local span=h*.48
 local half=span*.43
 return Vector(math.max(mn.x,center.x-half),math.max(mn.y,center.y-half),top-span),
        Vector(math.min(mx.x,center.x+half),math.min(mx.y,center.y+half),top),true
end
local function camera(ent,kind,index)
 -- Normalize for large and very small imported models, but preserve aspect.
 local mn,mx=ent:GetRenderBounds()
 if not mn or not mx or (mx-mn):Length()<.01 then mn,mx=ent:OBBMins(),ent:OBBMaxs() end
 if not mn or not mx or (mx-mn):Length()<.01 then mn,mx=Vector(-16,-16,0),Vector(16,16,64) end
 local portrait
 mn,mx,portrait=S.PortraitBounds(ent,mn,mx,kind)
 local center=(mn+mx)*.5
 local d=kind=="weapons" and (Angle(5,35+(index-1)*60,0):Forward()) or Vector(1,.4,.04):GetNormalized()
 local ang=(-d):Angle();local right,up=ang:Right(),ang:Up();local half=(mx-mn)*.5
 local maxX,maxY,maxD=0,0,0
 for _,x in ipairs({-half.x,half.x}) do for _,y in ipairs({-half.y,half.y}) do for _,z in ipairs({-half.z,half.z}) do
  local v=Vector(x,y,z);maxX=math.max(maxX,math.abs(v:Dot(right)));maxY=math.max(maxY,math.abs(v:Dot(up)));maxD=math.max(maxD,v:Dot(d))
 end end end
 return center+d*(maxD+math.max(maxX,maxY)/math.tan(math.rad(18))*(portrait and 1.025 or 1.12)+math.max(.25,(portrait and .005 or .015)*(mx-mn):Length())),ang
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
 ent:SetCycle(.23);ent:SetupBones()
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
 if not ok then ErrorNoHalt("[Netricsa Advance sprite] "..tostring(err).."\n") end
 return ok
end
hook.Add("PostRender","NetricsaAdvanceBitmapFrames",function()
 if not S.IsActive() or not IsValid(_G.NetricsaFrame) or not _G.NetricsaFrame:IsVisible() then cleanup();return end
 if not cache.pending then return end
 if drawPose(cache.pending,cache.ready+1) then
  cache.ready=cache.ready+1
  if cache.ready>=count then cleanup() end
 else cache.failed=true;cleanup() end
end)
hook.Add("ShutDown","NetricsaAdvanceSpriteCleanup",cleanup)

local mainPages={{"tactical","strategic","weapons","enemies","statistics"},{"fractions","planets","inventory"}}
local function sound(kind)
 if kind==false then return end
 surface.PlaySound("netricsa/advance/advance_"..(kind or "confirm")..".wav")
end
function S.BuildFrame(frame,change)
 hook.Remove("Think","NetricsaHotkeys")
 frame._advance=true;frame._codexNativeClose=true
 frame:SetDeleteOnClose(true);frame:SetKeyboardInputEnabled(true);frame:SetMouseInputEnabled(true);frame:SetCursor("arrow")
 local current={kind="tactical",index=1,scroll=0,list=false,offset=0}
 local navPage=1;local overlay=nil;local hits={}
 local w,h=frame:GetWide(),frame:GetTall()
 local scale,bx,by
 local function layout()
  local s=math.min(w/240,h/160)
  scale=s>=1 and math.floor(s) or s
  bx=math.floor((w-240*scale)/2);by=math.floor((h-160*scale)/2)
 end
 layout()
 local function sx(x) return bx+x*scale end
 local function sy(y) return by+y*scale end
 local function rect(x,y,a,b,c) surface.SetDrawColor(c);surface.DrawRect(sx(x),sy(y),a*scale,b*scale) end
 local function quad(m,x,y,a,b)
  if not m or m:IsError() then return end
  surface.SetMaterial(m);surface.SetDrawColor(255,255,255,255);surface.DrawTexturedRect(sx(x),sy(y),a*scale,b*scale)
 end
 local function text(s,x,y,col,max)
  if max then s=clip(s,max) end
  surface.SetMaterial(mat("font_atlas_padded"));surface.SetDrawColor(col or GOLD)
  local at=x
  for ch in chars(s) do
   local g,n=glyph(ch)
   if g then
    -- Each original 8x8 cell has a four-pixel transparent gutter on every side.
    -- No neighbouring symbol can be sampled even with Source's UV correction.
    local u,v=g[1]*2+4,g[2]*2+4
    surface.DrawTexturedRectUV(sx(at),sy(y),g[3]*scale,8*scale,u/512,v/256,(u+g[3])/512,(v+8)/256)
   end
   at=at+n
  end
 end
 local function panel(x,y,a,b,selected)
  rect(x,y,a,b,BLACK)
  local c=selected and BRIGHT or GREEN
  rect(x,y,a,1,c);rect(x,y+b-1,a,1,c);rect(x,y,1,b,c);rect(x+a-1,y,1,b,c)
 end
 local function hit(x,y,a,b,fn,snd) hits[#hits+1]={x=sx(x),y=sy(y),w=a*scale,h=b*scale,fn=fn,snd=snd} end
 local function button(label,x,y,a,b,fn,selected,snd)
  if selected then rect(x,y,a,b,Color(10,110,0,105)) end
  text(label,x+2,y+math.floor((b-8)/2),selected and GOLD or PALE,a-4)
  hit(x,y,a,b,fn,snd)
 end
 local function centered(s,x,y,a,c) text(s,x+math.max(0,math.floor((a-width(s))/2)),y,c,a) end
 local function showDescription()
  local r=current.row
  if current.kind=="statistics" then current.lines=wrap(statText(),137)
  elseif current.kind=="tactical" then current.lines=wrap(NetricsaData.LoadDescription("infonetricsa") or tr("empty"),137)
  elseif r then current.lines=wrap(body(r),137)
  else current.lines={tr("empty")} end
 end
 local function choose(i,mark)
  current.index=#current.rows>0 and math.Clamp(i,1,#current.rows) or 1
  current.row=current.rows[current.index];current.scroll=0
  local r=current.row
  if r and mark then
   local k=current.kind=="strategic" and "maps" or current.kind=="inventory" and "weapons" or current.kind
   local d=NetricsaData
   d.READ_STATUS=d.READ_STATUS or {};d.READ_STATUS[k]=d.READ_STATUS[k] or {}
   if not d.READ_STATUS[k][r.class] and (current.kind~="inventory" or (d.WEAPONS or {})[r.class]) then
    d.READ_STATUS[k][r.class]=true;if d.SaveProgress then d.SaveProgress() end
   end
   if NetricsaClassic and NetricsaClassic.Record then NetricsaClassic.Record(current.kind,r.class) end
  end
  current.native=nil;current.preview=nil;current.previewPath=nil;current.payload=nil
  if r then
   if current.kind=="enemies" or current.kind=="weapons" or current.kind=="inventory" then
    current.native=nativeImage(r)
    if not current.native then
     current.payload=payload(current.kind=="enemies" and "enemies" or "weapons",r.class,r.data)
     if cache.key~=current.payload.key or cache.ready<1 then reset(current.payload.key,current.payload) end
    else cleanup() end
   else
    local path=current.kind=="strategic" and "levels/" or current.kind=="fractions" and "ssfractions/" or current.kind=="planets" and "ssplanets/"
    if current.kind=="planets" then
     current.previewPath=NetricsaPlanetFrame.Path(r.class);current.preview=genericMaterial(current.previewPath)
    else current.previewPath=path and path..r.class..".png";current.preview=genericMaterial(current.previewPath) end
    cleanup()
   end
  else cleanup() end
  showDescription()
 end
 local function selectKind(k,preserve,wanted)
  local old=wanted or (preserve and current.kind==k and current.row and current.row.class)
  local list=preserve and current.kind==k and current.list
  local scroll=preserve and current.kind==k and current.scroll or 0
  current={kind=k,index=1,scroll=0,list=list or false,offset=0,rows=rowList(k)}
  _G.NetricsaCurrentTab=L("tabs",k=="inventory" and "weapons" or k)
  for p,keys in ipairs(mainPages) do for _,id in ipairs(keys) do if id==k then navPage=p end end end
  local idx=1
  if old then for i,r in ipairs(current.rows) do if r.class==old then idx=i;break end end
  elseif k=="strategic" then for i,r in ipairs(current.rows) do if r.class==game.GetMap() then idx=i;break end end
  elseif NetricsaClassic and NetricsaClassic.Take then
   local wanted=NetricsaClassic.Take(k)
   if wanted then for i,r in ipairs(current.rows) do if r.class==wanted then idx=i;break end end end
  end
  choose(idx,not preserve);current.scroll=scroll
  current.offset=math.max(0,current.index-13)
  if k=="statistics" then RunConsoleCommand("netricsa_check") end
 end
 local function openList()
  if #current.rows==0 then return end
  current.list=not current.list;current.offset=math.max(0,current.index-13)
 end
 local function changeNav()
  navPage=navPage==1 and 2 or 1
  -- Page navigation never changes a card until its content row is selected.
 end
 local function nextCard(delta)
  if #current.rows==0 then return end
  choose((current.index-1+delta)%#current.rows+1,true)
 end
 local function scrollBy(n)
  local lines=current.lines or {}
  current.scroll=math.Clamp(current.scroll+n,0,math.max(0,#lines-5))
 end
 local function options() overlay={kind="options",index=1,offset=0,rows={{name=tr("styles"),value="style"},{name=tr("language"),value="language"},{name=tr("back"),value="back"}}} end
 local function setPicker(k)
  local rows={}
  local source=k=="style" and STYLES or LANGUAGES
  for name in SortedPairs(source or {}) do rows[#rows+1]={name=name,value=name} end
  rows[#rows+1]={name=tr("back"),value=false}
  overlay={kind=k,index=1,offset=0,rows=rows}
 end
 local function pick(i)
  if not overlay then return end
  local r=overlay.rows[i];if not r then return end
  if overlay.kind=="options" then if r.value=="back" then overlay=nil else setPicker(r.value) end
  elseif r.value then change(overlay.kind,r.value) else options() end
 end
 local function confirm()
  if overlay then pick(overlay.index)
  elseif current.list then choose(current.index,true);current.list=false
  else openList() end
 end
 local function move(n)
  if overlay then overlay.index=math.Clamp(overlay.index+n,1,#overlay.rows);overlay.offset=math.Clamp(overlay.offset,math.max(0,overlay.index-13),overlay.index-1)
  elseif current.list then
   current.index=math.Clamp(current.index+n,1,#current.rows)
   current.offset=math.Clamp(current.offset,math.max(0,current.index-13),current.index-1)
  else scrollBy(n) end
 end
 local function back()
  if overlay then if overlay.kind=="options" then overlay=nil else options() end
  elseif current.list then current.list=false
   if current.row then for i,r in ipairs(current.rows) do if r.class==current.row.class then current.index=i;break end end end
  else frame:Close() end
 end
 function S.OpenTab(tab)
  for _,page in ipairs(mainPages) do for _,k in ipairs(page) do
   if k~="inventory" and tab==L("tabs",k) then selectKind(k,current.kind==k);return end
  end end
 end
 function S.Refresh() selectKind(current.kind,true) end
 local function lines(from,count,x,y,col)
  for i=1,count do local ln=(current.lines or {})[from+i];if ln then text(ln,x,y+(i-1)*8,col,137) end end
 end
 local function drawList(rows,index,offset,fn)
  panel(88,24,144,128,true)
  text(overlay and (overlay.kind=="options" and tr("options") or tr(overlay.kind=="style" and "styles" or "language")) or tr("list"),91,26,WHITE,137)
  for i=1,13 do
   local j=i+offset;local r=rows[j]
   if r then button(r.name,89,35+(i-1)*8,142,8,function()fn(j)end,j==index) end
  end
  if offset>0 then button("^",91,140,10,10,function()move(-13)end,false,"navigate") end
  if offset+13<#rows then button("v",220,140,10,10,function()move(13)end,false,"navigate") end
  centered(index.."/"..#rows,102,141,116,PALE)
 end
 local function drawPortrait()
  panel(8,88,72,64,false)
  local m=current.native or current.preview
  if m then
   if current.preview and current.previewPath then
    NetricsaStaticFrame.Draw(current.previewPath,m,sx(9),sy(89),70*scale,62*scale)
   else quad(m,13,89,62,62) end
  elseif current.payload and cache.key==current.payload.key and cache.ready>=1 then
   render.OverrideBlend(true,BLEND_ONE,BLEND_ONE_MINUS_SRC_ALPHA,BLENDFUNC_ADD,BLEND_ONE,BLEND_ONE_MINUS_SRC_ALPHA,BLENDFUNC_ADD)
   local ok,err=xpcall(function() quad(cache.frames[1].mat,14,90,60,60) end,debug.traceback)
   render.OverrideBlend(false)
   if not ok then ErrorNoHalt("[Netricsa Advance sprite] "..tostring(err).."\n") end
  elseif current.payload and cache.failed then
   local icon=genericMaterial("entities/"..current.row.class..".png")
   if icon then quad(icon,14,90,60,60) else centered(tr("missing"),8,116,72,PALE) end
  elseif current.payload then centered(tr("loading"),8,116,72,PALE)
  else centered(current.kind=="tactical" and "NETRICSA" or tr("missing"),8,116,72,PALE) end
  -- Draw the frame last, so no portrait can overpaint the original green line.
  rect(8,88,72,1,GREEN);rect(8,151,72,1,GREEN);rect(8,88,1,64,GREEN);rect(79,88,1,64,GREEN)
 end
 local function drawCard()
  panel(88,24,144,60,true);panel(88,88,144,64,true)
  local row=current.row
  local title=caption(current.kind)
  if row then title=title.." / "..row.name end
  text(title,91,26,WHITE,137)
  hit(88,24,144,11,openList,"focus")
  lines(current.scroll,5,91,39,GOLD)
  if (current.scroll or 0)>0 then button("^",90,75,10,8,function()scrollBy(-5)end,false,false) end
  if (current.scroll or 0)+5<#(current.lines or {}) then button("v",219,75,10,8,function()scrollBy(5)end,false,false) end
  if #(current.rows or {})>0 then
   button("<",90,139,10,11,function()nextCard(-1)end,false,"navigate")
   button(">",218,139,10,11,function()nextCard(1)end,false,"navigate")
   centered(current.index.."/"..#current.rows,101,141,116,PALE)
   local isEnemy=current.kind=="enemies";local isModel=isEnemy or current.kind=="weapons" or current.kind=="inventory"
   text(isEnemy and tr("enemyStats") or isModel and tr("weaponStats") or tr(current.kind),91,90,WHITE,137)
   if isEnemy then
    if row.data.score~=nil then text(tr("reward").." - "..row.data.score,91,103,GOLD,137) end
    text(tr("discovered").." - "..tr("yes"),91,111,GOLD,137)
    text(tr("portrait")..": "..(current.native and tr("native") or tr("generated")),91,119,GOLD,137)
   elseif isModel then
    text(tr("portrait")..": "..(current.native and tr("native") or tr("generated")),91,103,GOLD,137)
   else text(row.name,91,103,GOLD,137) end
  elseif current.kind=="statistics" then text(tr("statistics"),91,90,WHITE,137)
  elseif current.kind=="tactical" then text(tr("tactical"),91,90,WHITE,137) end
  if #current.rows==0 then text(tr("help"),91,140,PALE,137) end
 end
 frame.Paint=function(self,W,H)
  if W~=w or H~=h then w,h=W,H;layout() end
  hits={}
  surface.SetDrawColor(0,0,0,255);surface.DrawRect(0,0,w,h)
  render.PushFilterMag(TEXFILTER.POINT);render.PushFilterMin(TEXFILTER.POINT)
  local ok,err=xpcall(function()
   -- 240x160 region is kept in authentic 3:2 proportions.
   quad(mat("background"),0,0,240,160);quad(mat("header"),8,8,104,8)
   button(navPage.."/2",114,6,23,11,changeNav,false,"focus")
   button("O: "..tr("styles").."/"..tr("language"),139,6,84,11,options,false,"focus")
   button("X",225,6,13,11,function()frame:Close()end,false,false)
   panel(8,24,72,60,false)
   for i,k in ipairs(mainPages[navPage]) do
    button(tr(k),9,25+(i-1)*11,70,10,function()selectKind(k,false)end,k==current.kind,"navigate")
    if i<#mainPages[navPage] then rect(9,35+(i-1)*11,70,1,GREEN) end
   end
   if navPage==2 then button(tr("back"),9,68,70,12,changeNav,false,"focus") end
   drawPortrait()
   if overlay then drawList(overlay.rows,overlay.index,overlay.offset,pick)
   elseif current.list then drawList(current.rows,current.index,current.offset,function(i)choose(i,true);current.list=false end)
   else drawCard() end
  end,debug.traceback)
  render.PopFilterMin();render.PopFilterMag()
  if not ok then ErrorNoHalt("[Netricsa Advance] "..tostring(err).."\n") end
 end
 frame.OnMousePressed=function(self,code)
  if code~=MOUSE_LEFT then return end
  local x,y=self:CursorPos()
  for i=#hits,1,-1 do local b=hits[i];if x>=b.x and x<b.x+b.w and y>=b.y and y<b.y+b.h then sound(b.snd);b.fn();return end end
 end
 frame.OnMouseWheeled=function(self,delta) if overlay or current.list then sound("navigate") end;move(-delta*3);return true end
 frame.OnKeyCodePressed=function(self,key)
  if key==KEY_UP or key==KEY_W then if overlay or current.list then sound("navigate") end;move(-1)
  elseif key==KEY_DOWN or key==KEY_S then if overlay or current.list then sound("navigate") end;move(1)
  elseif key==KEY_LEFT then sound("navigate");if overlay or current.list then move(-1) else nextCard(-1) end
  elseif key==KEY_RIGHT then sound("navigate");if overlay or current.list then move(1) else nextCard(1) end
  elseif key==KEY_ENTER or key==KEY_PAD_ENTER or key==KEY_E then sound((overlay or current.list) and "confirm" or "focus");confirm()
  elseif key==KEY_ESCAPE or key==KEY_BACKSPACE then if overlay or current.list then sound("focus") end;back()
  elseif key==KEY_O then sound("focus");options()
  elseif key==KEY_TAB then sound("focus");changeNav()
  elseif key==KEY_F2 then sound("navigate");selectKind("statistics",false)
  elseif key==KEY_F3 then sound("navigate");nextCard(1)
  elseif key==KEY_PAGEUP then if overlay or current.list then sound("navigate") end;move(-5)
  elseif key==KEY_PAGEDOWN then if overlay or current.list then sound("navigate") end;move(5) end
 end
 frame.Think=function(self)
  if current.kind=="statistics" and (current.nextStats or 0)<RealTime() then current.nextStats=RealTime()+1;showDescription() end
 end
 frame.OnClose=function()cleanup();hook.Run("OnNetricsaClosed")end
 frame.OnRemove=function()cleanup();S.OpenTab=nil;S.Refresh=nil end
 frame._netricsaResumeSnapshot=function() return {kind=current.kind,card=current.row and current.row.class,scroll=current.scroll} end
 local saved=frame._netricsaResumeRestore
 local restore=NetricsaClassic and NetricsaClassic.TakeTab and NetricsaClassic.TakeTab()
 local default=restore or "enemies"
 if not restore and NetricsaData.GetUnreadCount then for _,key in ipairs({"tactical","strategic","weapons","enemies","statistics"}) do if NetricsaData.GetUnreadCount(L("tabs",key))>0 then default=key;break end end end
 local valid=false;for _,p in ipairs(mainPages) do for _,k in ipairs(p) do if k==default then valid=true end end end
 selectKind(valid and default or "enemies",false,saved and saved.kind==default and saved.card or nil)
 if saved and saved.kind==current.kind then
  if saved.card then for i,r in ipairs(current.rows) do if r.class==saved.card then if not current.row or current.row.class~=saved.card then choose(i,true) end;current.offset=math.max(0,i-13);break end end end
  if saved.style=="SSA" and (not saved.card or current.row and current.row.class==saved.card) then scrollBy(saved.scroll or 0) end
  if NetricsaClassic and NetricsaClassic.Take then NetricsaClassic.Take(current.kind) end
 end
 sound("confirm")
 return frame
end
