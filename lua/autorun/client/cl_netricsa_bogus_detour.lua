if not CLIENT then return end
-- Bogus Detour approximation based on user screenshots. Bitmap font and generated
-- sprites reuse local GM-NETRICSA infrastructure; no native BD assets are claimed.
NetricsaBogusDetour=NetricsaBogusDetour or {}
local S=NetricsaBogusDetour
function S.IsActive() return (not NetricsaOriginalInterfaceEnabled or NetricsaOriginalInterfaceEnabled()) and STYLES and STYLES.BD and NetricsaStyle==STYLES.BD end
local glyphs=include("netricsa/advance_glyphs.lua") or {}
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
 if kind=="weapons" and (not mdl or mdl=="") then local def=weapons.GetStored(class);mdl=def and def.WorldModel end
 local groups={};for i,v in ipairs(data.bodygroups or {}) do groups[i-1]=v end
 return {kind=kind,class=class,mdl=mdl,skin=data.skin or 0,groups=groups,key=kind..":"..class..":"..tostring(mdl)..":"..tostring(data.skin or 0)..":"..table.concat(data.bodygroups or {},",")}
end
local function frameSlot(i)
 if not cache.frames[i] then
  local rt=GetRenderTarget("netricsa_bd_portrait_v1_"..i,size,size,false)
  local m=CreateMaterial("netricsa_bd_portrait_bitmap_v1_"..i,"UnlitGeneric",{["$basetexture"]=rt:GetName(),["$vertexcolor"]="1",["$vertexalpha"]="1",["$translucent"]="1",["$ignorez"]="1"})
  cache.frames[i]={rt=rt,mat=m}
 end
 return cache.frames[i]
end
local function camera(ent,kind,index)
 -- Normalize for large and very small imported models, but preserve aspect.
 local mn,mx=ent:GetRenderBounds()
 if not mn or not mx or (mx-mn):Length()<.01 then mn,mx=ent:OBBMins(),ent:OBBMaxs() end
 if not mn or not mx or (mx-mn):Length()<.01 then mn,mx=Vector(-16,-16,0),Vector(16,16,64) end
 local portrait=false
 local center=(mn+mx)*.5
 local d=kind=="weapons" and (Angle(40,35+(index-1)*60,0):Forward()) or Vector(1,.48,1.18):GetNormalized()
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
 if not ok then ErrorNoHalt("[Netricsa Bogus Detour sprite] "..tostring(err).."\n") end
 return ok
end
hook.Add("PostRender","NetricsaBogusDetourBitmapFrames",function()
 if not S.IsActive() or not IsValid(_G.NetricsaFrame) or not _G.NetricsaFrame:IsVisible() then cleanup();return end
 if not cache.pending then return end
 if drawPose(cache.pending,cache.ready+1) then
  cache.ready=cache.ready+1
  if cache.ready>=count then cleanup() end
 else cache.failed=true;cleanup() end
end)
hook.Add("ShutDown","NetricsaBogusDetourSpriteCleanup",cleanup)



local cyan=Color(75,222,247)
local pink=Color(241,89,255)
local orange=Color(244,163,66)
local gold=Color(248,179,35)
local dark=Color(13,31,42)
local black=Color(4,17,25)
local white=Color(213,244,249)
local function pixelRows(k)
 local d=NetricsaData or {}
 if k=="tactical" then return {{class="infonetricsa",data={},name="NETRICSA"}} end
 if k=="statistics" then return {{class="statistics",data={},name=tr(k)}} end
 local r=rowList(k)
 if k=="strategic" and game.GetMap()~="" then
  local found=false
  for i,v in ipairs(r) do if v.class==game.GetMap() then table.remove(r,i);table.insert(r,1,v);found=true;break end end
  if not found then table.insert(r,1,{class=game.GetMap(),data={},name=d.GetEnemyDisplayName(game.GetMap()) or game.GetMap()}) end
 end
 return r
end
S.Rows=pixelRows

-- Pixel sprites built from game models, not copied from the original Bogus Detour.
local icons={
 tactical={"...aa....","..abbaa..",".abbbbba.","abccbbba.","abccbbba.",".abbbbb.","..aaaa..."},
 strategic={"...aaaa..","..abbbba.",".abccbba.","abcccbba.","abbbbcca.",".abbcca.","..aaaa..."},
 enemies={"..a..a...","..abba...",".abbbba..","abcbcbba.","abbbbbba.",".abccba..",".a....a.."},
 weapons={"...aaaa..","..abbbba.",".abbbbbba","abcccccca",".abbbbba.","..abbba..","...aba..."},
 statistics={".......a.","....a..a.","....b..b.",".a..b..b.",".b..b..b.",".b..b..b.","aaaaaaaaa"},
 more={"....a....","...aba...","aabbabbaa",".abbbbba.","..abbba..",".ab.a.ba.","a.......a"},
 fractions={"..aaaaa..",".abbbbba.","..abbbba.","..aaaaa..","..ab.....","..ab.....","..aa....."},
 planets={"...aaa...","..abbaa..",".abbbbaa.","abcccbba.","abbbccba.",".aabbba..","...aaa..."},
 inventory={"..aaaaa..",".abbbbba.","abaaaaaba","abbbbbbaa","abbbbbbaa","abccbbbaa","aaaaaaaaa"},
 options={"..a.a.a..",".abbbbba.","abaaaaaba",".abaaba..","abaaaaaba",".abbbbba.","..a.a.a.."},
 back={"....a....","...aa....","..aba....",".abaaaaaa","..aba....","...aa....","....a...."},
}
local iconColours={
 tactical={Color(170,131,69),Color(239,217,155),Color(255,244,211)},
 strategic={Color(5,91,157),Color(31,177,244),Color(156,245,36)},
 enemies={Color(65,35,65),Color(159,96,152),Color(238,175,197)},
 weapons={Color(56,115,148),Color(111,213,248),Color(216,250,255)},
 statistics={Color(38,93,15),Color(205,245,18),Color(255,104,27)},
 more={Color(110,62,7),Color(255,176,25),Color(255,249,129)},
 planets={Color(66,56,138),Color(167,142,255),Color(207,227,255)},
 fractions={Color(116,40,31),Color(246,102,61),Color(255,199,124)},
}
local names={
 en={strategic="MISSION",tactical="NOTES",enemies="ENEMIES",weapons="ITEMS",statistics="STATISTICS",more="MORE",fractions="FACTIONS",planets="PLANETS",inventory="INVENTORY",options="OPTIONS",back="BACK"},
 ru={strategic="МИССИЯ",tactical="ЗАМЕТКИ",enemies="ВРАГИ",weapons="ПРЕДМЕТЫ",statistics="СТАТИСТИКА",more="ДАЛЕЕ",fractions="ФРАКЦИИ",planets="ПЛАНЕТЫ",inventory="ИНВЕНТАРЬ",options="НАСТРОЙКИ",back="НАЗАД"},
 fr={strategic="MISSION",tactical="NOTES",enemies="ENNEMIS",weapons="OBJETS",statistics="STATS",more="SUITE",fractions="FACTIONS",planets="PLANETES",inventory="INVENTAIRE",options="OPTIONS",back="RETOUR"},
 de={strategic="MISSION",tactical="NOTIZEN",enemies="GEGNER",weapons="OBJEKTE",statistics="STATISTIK",more="WEITER",fractions="FRAKTIONEN",planets="PLANETEN",inventory="INVENTAR",options="OPTIONEN",back="ZURUCK"},
}
local function label(k) return (names[CurrentLang] or names.en)[k] or tr(k) end
local pages={{"strategic","tactical","enemies","weapons","statistics","more"},{"fractions","planets","inventory","options","back"}}
local function play() surface.PlaySound("netricsa/button_ssm_press.wav") end

function S.BuildFrame(frame,change)
 hook.Remove("Think","NetricsaHotkeys")
 frame._bogusdetour=true;frame._codexNativeClose=true
 frame:SetDeleteOnClose(true);frame:SetKeyboardInputEnabled(true);frame:SetMouseInputEnabled(true);frame:SetCursor("arrow")
 local current={kind="tactical",index=1,rows={},scroll=0,offset=0}
 local navPage=1;local picker=nil;local hits={}
 local w,h=frame:GetWide(),frame:GetTall()
 local scale,bx,by
 local function layout()
  -- Reference: 750x532 centered over a 1000x563 game view.
  scale=math.min(w/667,h/375)
  bx=math.floor((w-500*scale)/2);by=math.floor((h-354*scale)/2)
 end
 layout()
 local function sx(x) return bx+x*scale end
 local function sy(y) return by+y*scale end
 local function rect(x,y,a,b,c) if a<=0 or b<=0 then return end;surface.SetDrawColor(c);surface.DrawRect(sx(x),sy(y),a*scale,b*scale) end
 local function quad(m,x,y,a,b)
  if not m or m:IsError() then return end
  surface.SetMaterial(m);surface.SetDrawColor(255,255,255,255);surface.DrawTexturedRect(sx(x),sy(y),a*scale,b*scale)
 end
 local function text(s,x,y,col,max,mul,noShadow)
  mul=mul or 1
  if max then s=clip(s,max/mul) end
  local function line(dx,dy,c)
   surface.SetMaterial(mat("font_atlas_padded"));surface.SetDrawColor(c)
   local at=x
   for ch in chars(s) do
    local g,n=glyph(ch)
    if g then
     local u,v=g[1]*2+4,g[2]*2+4
     surface.DrawTexturedRectUV(sx(at+dx),sy(y+dy),g[3]*scale*mul,8*scale*mul,u/512,v/256,(u+g[3])/512,(v+8)/256)
    end
    at=at+n*mul
   end
  end
  if not noShadow then line(.7,.7,Color(0,0,0,255)) end
  line(0,0,col or cyan)
 end
 local function center(s,x,y,a,c,mul)
  mul=mul or 1;text(s,x+math.max(0,(a-width(s)*mul)/2),y,c,a,mul)
 end
 local originalIcons={}
 local function icon(k,x,y,m)
  m=m or 1
  local iconKey=({strategic="strategic",tactical="tactical",enemies="enemies",weapons="weapons",statistics="statistics",more="more",inventory="weapons"})[k]
  if iconKey then
   if originalIcons[iconKey]==nil then originalIcons[iconKey]=genericMaterial("netricsa/bogus_detour/icons/"..iconKey..".png") or false end
   local tex=originalIcons[iconKey]
   if tex then
    local sz=m<1.5 and 14*m or 9*m
    quad(tex,x-(sz-9*m)*.5,y-(sz-7*m)*.5,sz,sz*24/26)
    return
   end
  end
  local p=icons[k] or icons.more;local c=iconColours[k] or iconColours.more
  for i,row in ipairs(p) do for j=1,#row do
   local ch=row:sub(j,j);local a=ch=="a" and 1 or ch=="b" and 2 or ch=="c" and 3
   if a then rect(x+(j-1)*m,y+(i-1)*m,m,m,c[a]) end
  end end
 end
 local function outline(x,y,a,b,c)
  rect(x,y,a,1,c);rect(x,y+b-1,a,1,c);rect(x,y,1,b,c);rect(x+a-1,y,1,b,c)
 end
 local function panel(x,y,a,b,withGold)
  rect(x,y,a,b,dark)
  if withGold then
   outline(x,y,a,b,Color(123,63,12));outline(x+1,y+1,a-2,b-2,gold)
   outline(x+2,y+2,a-4,b-4,Color(255,226,109));outline(x+3,y+3,a-6,b-6,Color(140,72,8))
   outline(x+4,y+4,a-8,b-8,Color(9,124,159));outline(x+5,y+5,a-10,b-10,cyan)
  else
   outline(x,y,a,b,black);outline(x+1,y+1,a-2,b-2,Color(13,119,149));outline(x+2,y+2,a-4,b-4,cyan)
  end
 end
 local function gradient(x,y,a,b)
  for i=0,b-1 do local f=i/math.max(1,b-1);rect(x,y+i,a,1,Color(13+f*6,100-f*58,136-f*80)) end
  outline(x,y,a,b,Color(40,143,172));rect(x+1,y+1,a-2,1,cyan)
 end
 local function hit(x,y,a,b,fn,silent) hits[#hits+1]={x=sx(x),y=sy(y),w=a*scale,h=b*scale,fn=fn,silent=silent} end
 local function button(s,x,y,a,b,fn,selected)
  text(s,x+3,y+(b-8)/2,selected and pink or cyan,a-6);hit(x,y,a,b,fn)
 end
 local function maxDescriptionScroll() return math.max(0,#(current.lines or {})-14) end
 local function showDescription()
  local r=current.row
  if current.kind=="statistics" then current.lines=wrap(statText(),166)
  elseif r then current.lines=wrap(body(r),166)
  else current.lines={tr("empty")} end
 end
 local function choose(i,mark)
  current.index=#current.rows>0 and math.Clamp(i,1,#current.rows) or 1
  current.row=current.rows[current.index];current.scroll=0
  local r=current.row
  if r and mark and current.kind~="tactical" and current.kind~="statistics" then
   local k=current.kind=="strategic" and "maps" or current.kind=="inventory" and "weapons" or current.kind
   local d=NetricsaData
   d.READ_STATUS=d.READ_STATUS or {};d.READ_STATUS[k]=d.READ_STATUS[k] or {}
   if not d.READ_STATUS[k][r.class] and (current.kind~="inventory" or (d.WEAPONS or {})[r.class]) then
    d.READ_STATUS[k][r.class]=true;if d.SaveProgress then d.SaveProgress() end
   end
  end
  if r and mark and NetricsaClassic and NetricsaClassic.Record then NetricsaClassic.Record(current.kind,r.class) end
  current.preview=nil;current.previewPath=nil;current.payload=nil
  if r and (current.kind=="enemies" or current.kind=="weapons" or current.kind=="inventory") then
   current.payload=payload(current.kind=="enemies" and "enemies" or "weapons",r.class,r.data)
   if cache.key~=current.payload.key or cache.ready<1 then reset(current.payload.key,current.payload) end
  elseif r and (current.kind=="strategic" or current.kind=="fractions" or current.kind=="planets") then
   local path=current.kind=="strategic" and "levels/" or current.kind=="fractions" and "ssfractions/" or "ssplanets/"
   if current.kind=="planets" and NetricsaPlanetFrame then current.previewPath=NetricsaPlanetFrame.Path(r.class)
   else current.previewPath=path..r.class..".png" end
   current.preview=genericMaterial(current.previewPath);cleanup()
  else cleanup() end
  showDescription()
 end
 local function listOffset(i) return math.Clamp(current.offset,math.max(0,i-10),math.max(0,i-1)) end
 local function selectKind(k,preserve,wanted)
  local old=wanted or (preserve and current.kind==k and current.row and current.row.class)
  local scroll=preserve and current.kind==k and current.scroll or 0
  local offset=preserve and current.kind==k and current.offset or 0
  current={kind=k,index=1,scroll=0,offset=offset,rows=pixelRows(k)}
  _G.NetricsaCurrentTab=L("tabs",k=="inventory" and "weapons" or k)
  for p,keys in ipairs(pages) do for _,id in ipairs(keys) do if id==k then navPage=p end end end
  local idx=1
  if not old and NetricsaClassic and NetricsaClassic.Take then old=NetricsaClassic.Take(k) end
  if old then for i,r in ipairs(current.rows) do if r.class==old then idx=i;break end end end
  choose(idx,not preserve);current.scroll=math.Clamp(scroll,0,maxDescriptionScroll());current.offset=listOffset(idx)
  if k=="statistics" then RunConsoleCommand("netricsa_check") end
 end
 local function nextCard(d)
  if #current.rows==0 then return end
  choose(math.Clamp(current.index+d,1,#current.rows),true);current.offset=listOffset(current.index)
 end
 local function scrollBy(n) current.scroll=math.Clamp(current.scroll+n,0,maxDescriptionScroll()) end
 local function openOptions()
  picker={kind="options",rows={{name=tr("styles"),value="style"},{name=tr("language"),value="language"},{name=tr("back"),value=false}},index=1,offset=0}
 end
 local function pick(i)
  if not picker then return end
  local r=picker.rows[i];if not r then return end
  if picker.kind=="options" then
   if not r.value then picker=nil;return end
   local rows={}
   for n in SortedPairs(r.value=="style" and STYLES or LANGUAGES) do rows[#rows+1]={name=n=="BD" and "Bogus Detour" or n,value=n} end
   rows[#rows+1]={name=tr("back"),value=false}
   picker={kind=r.value,rows=rows,index=1,offset=0}
  elseif r.value then change(picker.kind,r.value) else openOptions() end
 end
 local function selectNav(k)
  if k=="more" then navPage=2 elseif k=="back" then navPage=1 elseif k=="options" then openOptions() else selectKind(k,false) end
 end
 function S.OpenTab(tab)
  for _,page in ipairs(pages) do for _,k in ipairs(page) do
   if k~="inventory" and k~="options" and k~="more" and k~="back" and tab==L("tabs",k) then selectKind(k,current.kind==k);return end
  end end
 end
 -- Integration with generic tab dispatchers; native frame has its own content.
 function S.BuildTab(_,tab) if S.OpenTab then S.OpenTab(tab);return true end end
 function S.Refresh() selectKind(current.kind,true) end
 local function scrollbar(x,y,h,total,visible,offset,set)
  rect(x,y,9,h,Color(6,43,59));outline(x,y,9,h,Color(24,118,144))
  gradient(x+1,y+1,7,10);gradient(x+1,y+h-11,7,10)
  rect(x+3,y+4,3,1,cyan);rect(x+4,y+3,1,1,cyan);rect(x+3,y+h-6,3,1,cyan);rect(x+4,y+h-5,1,1,cyan)
  local max=math.max(0,total-visible);local available=h-24
  local grip=math.max(10,math.min(available,available*visible/math.max(1,total)))
  local top=y+12+(max>0 and (available-grip)*offset/max or 0)
  gradient(x+1,math.floor(top),7,math.max(2,math.floor(grip)));rect(x+2,math.floor(top)+1,2,math.max(1,math.floor(grip)-2),cyan)
  hit(x,y,9,11,function()set(math.max(0,offset-1))end,true)
  hit(x,y+h-11,9,11,function()set(math.min(max,offset+1))end,true)
  hit(x,y+12,9,available,function()local _,yy=frame:CursorPos();set(math.Clamp(math.floor((((yy-by)/scale-y-12)/math.max(1,available))*max+.5),0,max))end,true)
 end
 local function drawList(rows,index,offset,fn,set)
  panel(100,30,400,109,true)
  local selectedCount=10
  for i=1,selectedCount do
   local ix=i+offset;local row=rows[ix]
   if row then
    local y=40+(i-1)*9
    rect(114,y+2,3,3,ix==index and pink or cyan)
    text(row.name,120,y,ix==index and pink or cyan,361,.86)
    hit(111,y-1,372,9,function()fn(ix) end)
   end
  end
  scrollbar(486,36,96,#rows,selectedCount,offset,set)
 end
 local function drawPortrait()
  panel(0,138,223,216,true)
  local r=current.row
  if current.preview and current.previewPath then
   if NetricsaStaticFrame then NetricsaStaticFrame.Draw(current.previewPath,current.preview,sx(7),sy(145),209*scale,202*scale)
   else quad(current.preview,7,145,209,202) end
  elseif current.payload and cache.key==current.payload.key and cache.ready>=1 then
   render.OverrideBlend(true,BLEND_ONE,BLEND_ONE_MINUS_SRC_ALPHA,BLENDFUNC_ADD,BLEND_ONE,BLEND_ONE_MINUS_SRC_ALPHA,BLENDFUNC_ADD)
   local ok,err=xpcall(function()
    -- Small full-body overhead sprite centered on the otherwise empty dark panel.
    quad(cache.frames[1].mat,83,217,56,56)
   end,debug.traceback)
   render.OverrideBlend(false)
   if not ok then ErrorNoHalt("[Netricsa BD] "..tostring(err).."\n") end
  elseif r and current.payload then
   local fallback=genericMaterial("entities/"..r.class..".png") or genericMaterial("entities/"..r.class..".jpg")
   if fallback then quad(fallback,84,219,54,54) elseif not cache.failed then center(tr("loading"),8,241,207,cyan) else center(tr("missing"),8,241,207,cyan) end
  elseif current.kind=="tactical" then
   -- Exact portrait from the user-supplied Bogus Detour notes screenshot.
   local m=genericMaterial("netricsa/bogus_detour/netricsa_portrait.png")
   if m then quad(m,7,145,209,202)
   else icon("strategic",67,195,9);center("NETRICSA",8,281,207,Color(79,152,196),1.6) end
  else icon("statistics",85,221,6) end
  -- Always preserve the bevel edges.
  outline(0,138,223,216,Color(123,63,12));outline(1,139,221,214,gold);outline(5,143,213,206,cyan)
 end
 local function drawDescription()
  gradient(223,139,277,17)
  local title=current.row and current.row.name or label(current.kind)
  center(title,228,144,266,orange,.93)
  panel(223,156,277,198,true)
  local lines=current.lines or {}
  render.SetScissorRect(sx(234),sy(166),sx(484),sy(345),true)
  local ok,err=xpcall(function()
   for i=1,14 do
    local ln=lines[i+current.scroll]
    if ln then text(ln,237,168+(i-1)*12.4,orange,244,1.43) end
   end
  end,debug.traceback)
  render.SetScissorRect(0,0,0,0,false)
  if not ok then ErrorNoHalt("[Netricsa BD] "..tostring(err).."\n") end
  scrollbar(487,162,183,#lines,14,current.scroll,function(n)current.scroll=n end)
 end
 frame.Paint=function(self,W,H)
  if w~=W or h~=H then w,h=W,H;layout() end
  hits={}
  surface.SetDrawColor(0,0,0,35);surface.DrawRect(0,0,w,h)
  render.PushFilterMag(TEXFILTER.POINT);render.PushFilterMin(TEXFILTER.POINT)
  local ok,err=xpcall(function()
   gradient(0,0,500,29);icon("strategic",7,5,2.5)
   local title=current.kind=="strategic" and current.row and current.row.name or ""
   text(title,30,8,Color(135,244,38),436,1.45)
   -- Amber folded-corner close button.
   for i=0,24 do rect(475+i,1+i,24-i,1,Color(253,154,21)) end
   rect(475,0,25,1,Color(255,229,109));rect(499,0,1,25,gold)
   text("X",487,3,Color(130,56,10),10,1,false);hit(475,0,25,29,function()frame:Close()end,true)
   panel(0,30,100,109,false)
   for i,k in ipairs(pages[navPage]) do
    local y=37+(i-1)*17
    icon(k,10,y+1,1.1);text(label(k),29,y,current.kind==k and pink or cyan,68,.91)
    hit(4,y-2,93,16,function()selectNav(k)end)
   end
   if picker then drawList(picker.rows,picker.index,picker.offset,pick,function(n)picker.offset=n end)
   else drawList(current.rows,current.index,current.offset,function(i)choose(i,true);current.offset=listOffset(i)end,function(n)current.offset=n end) end
   drawPortrait();drawDescription()
  end,debug.traceback)
  render.PopFilterMin();render.PopFilterMag()
  if not ok then ErrorNoHalt("[Netricsa BD] "..tostring(err).."\n") end
 end
 frame.OnMousePressed=function(self,code)
  if code~=MOUSE_LEFT then return end
  local x,y=self:CursorPos()
  for i=#hits,1,-1 do local b=hits[i];if x>=b.x and x<b.x+b.w and y>=b.y and y<b.y+b.h then if not b.silent then play() end;b.fn();return end end
 end
 frame.OnMouseWheeled=function(self,delta)
  local x,y=self:CursorPos();local ly=(y-by)/scale
  if ly<139 then
   if picker then picker.offset=math.Clamp(picker.offset-delta*3,0,math.max(0,#picker.rows-10))
   else current.offset=math.Clamp(current.offset-delta*3,0,math.max(0,#current.rows-10)) end
  else scrollBy(-delta*3) end
  return true
 end
 frame.OnKeyCodePressed=function(self,key)
  if key==KEY_ESCAPE or key==KEY_BACKSPACE then if picker then picker=nil else frame:Close() end
  elseif key==KEY_O then openOptions();play()
  elseif key==KEY_TAB then navPage=navPage==1 and 2 or 1;play()
  elseif key==KEY_F2 then selectKind("statistics",false);play()
  elseif key==KEY_PAGEUP then scrollBy(-8) elseif key==KEY_PAGEDOWN then scrollBy(8)
  elseif (key==KEY_ENTER or key==KEY_PAD_ENTER) and picker then pick(picker.index)
  elseif key==KEY_UP or key==KEY_DOWN or key==KEY_LEFT or key==KEY_RIGHT then
   local d=(key==KEY_UP or key==KEY_LEFT) and -1 or 1
   if picker then picker.index=math.Clamp(picker.index+d,1,#picker.rows);picker.offset=math.Clamp(picker.offset,math.max(0,picker.index-10),math.max(0,picker.index-1))
   elseif key==KEY_UP or key==KEY_DOWN then nextCard(d) else scrollBy(d) end
  end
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
 local valid=false;for _,p in ipairs(pages) do for _,k in ipairs(p) do if k==default and k~="more" and k~="options" and k~="back" then valid=true end end end
 selectKind(valid and default or "enemies",false,saved and saved.kind==default and saved.card or nil)
 if saved and saved.kind==current.kind then
  if saved.card then for i,r in ipairs(current.rows) do if r.class==saved.card then if not current.row or current.row.class~=saved.card then choose(i,true)end;current.offset=listOffset(i);break end end end
  if saved.style=="BD" and (not saved.card or current.row and current.row.class==saved.card) then scrollBy(saved.scroll or 0) end
 end
 return frame
end
