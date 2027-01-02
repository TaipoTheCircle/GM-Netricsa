if not CLIENT then return end
NetricsaSuffering=NetricsaSuffering or {}
local S=NetricsaSuffering
local STYLE="The Suffering"
local keys={"tactical","strategic","weapons","enemies","fractions","planets","statistics"}
function S.IsActive()return STYLES and STYLES[STYLE] and NetricsaStyle==STYLES[STYLE] end
local function journal()return NetricsaSufferingJournal or {}end
local known={
 ["npc_vj_tsf_slayer"]="slayer",
 ["ts2004_beast"]="creature",
 ["ts2004_boss"]="finalcreature",
 ["ts2004_burrower"]="burrower",
 ["ts2004_carmen"]="family",
 ["ts2004_cory"]="family",
 ["ts2004_fester"]="fester",
 ["ts2004_girl"]="inferna",
 ["ts2004_hermes"]="hermes",
 ["ts2004_horace"]="horace",
 ["ts2004_inferna"]="inferna",
 ["ts2004_killjoy"]="killjoy",
 ["ts2004_mainliner"]="mainliner",
 ["ts2004_malcolm"]="family",
 ["ts2004_marksman"]="marksman",
 ["ts2004_nooseman"]="nooseman",
 ["ts2004_slayer"]="slayer",
 ["ts2004_slayer_alt"]="slayer",
 ["ts2004_torque"]="torque",
}
local labels={
 ru={"ЖУРНАЛ","Стиль","Язык","Выход","Нет записей","Поиск...","Перевод записи","АРХИВ"},
 en={"JOURNAL","Style","Language","Exit","No entries","Search...","Translated entry","ARCHIVE"},
 fr={"JOURNAL","Style","Langue","Quitter","Aucune entrée","Recherche...","Entrée traduite","ARCHIVES"},
 de={"TAGEBUCH","Stil","Sprache","Verlassen","Keine Einträge","Suche...","Übersetzter Eintrag","ARCHIV"},
}
local function lang()return labels[CurrentLang] and CurrentLang or "en" end
local function tr(i)return labels[lang()][i] end
local function lower(s)
 s=string.lower(tostring(s or ""))
 local upper="АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯ";local down="абвгдеёжзийклмнопрстуфхцчшщъыьэюя"
 for i=1,#upper,2 do s=s:gsub(upper:sub(i,i+1),down:sub(i,i+1))end
 return string.Trim(s)
end
local function baseClass(c)
 if NetricsaData and NetricsaData.GetNPCAliasKey then return NetricsaData.GetNPCAliasKey(c) or c end
 return c
end
function S.Resolve(class,row)
 class=string.lower(tostring(class or ""))
 local id=known[class] or known[baseClass(class)]
 if id and journal()[id] then return id end
end
local descriptionMarkers={["description"]=true,["описание"]=true,["beschreibung"]=true}
local stopMarkers={tips=true,tip=true,["советы"]=true,["совет"]=true,["примечания"]=true,["примечание"]=true,["conseils"]=true,["remarques"]=true,["tipps"]=true,["hinweise"]=true,["anmerkungen"]=true}
local fieldMarkers={class=true,["класс"]=true,classe=true,klasse=true,metabolism=true,["метаболизм"]=true,["метаболизация"]=true,["métabolisme"]=true,stoffwechsel=true,perception=true,["восприятие"]=true,wahrnehmung=true,size=true,["размер"]=true,taille=true,["größe"]=true,["groesse"]=true,endurance=true,["выносливость"]=true,ausdauer=true,hostility=true,["враждебность"]=true,["hostilité"]=true,feindseligkeit=true,weapons=true,["оружие"]=true,arme=true,armes=true,waffen=true,reward=true,["награда"]=true,["récompense"]=true,belohnung=true,threat=true,["угроза"]=true,menace=true,bedrohung=true,ammo=true,["патроны"]=true,munitions=true,munition=true,["cadence de tir"]=true,["скорострельность"]=true,["сс"]=true,["rate of fire"]=true,feuerrate=true}
function S.Prose(desc,kind)
 desc=tostring(desc or ""):gsub("^\239\187\191",""):gsub("\r","")
 local lines=string.Explode("\n",desc)
 local out={};local title=string.Trim(lines[1] or "");local hasMarker=false
 local function marker(s)return lower((string.Trim(s):gsub(":%s*$","")))end
 for i=2,#lines do if descriptionMarkers[marker(lines[i])]then hasMarker=true;break end end
 local reading=not hasMarker
 for i=2,#lines do
  local s=string.Trim(lines[i]);local mark=marker(s)
  if stopMarkers[mark] then break end
  if descriptionMarkers[mark]then reading=true
  elseif reading then
   local attr=s:match("^([^:]+):")
   if #(out)==0 and (s=="" or (attr and fieldMarkers[lower(attr)]))then
   else out[#out+1]=lines[i]end
  end
 end
 local body=string.Trim(table.concat(out,"\n"))
 return title,body
end
local black=Color(22,17,13);local ink=Color(42,32,19);local yellow=Color(235,214,161);local pale=Color(229,212,162)
local mats={}
local function mat(n)
 if not mats[n] then mats[n]=Material("netricsa/the_suffering/"..n..".png","noclamp smooth")end
 return mats[n]
end
local function validMat(m)return m and not m:IsError()end
local function paper(n,x,y,w,h)
 local m=mat(n)
 if validMat(m)then
  surface.SetMaterial(m);surface.SetDrawColor(255,255,255)
  -- Source pages are the full original assembled 640x480 frame; crop to the journal paper.
  surface.DrawTexturedRectUV(x,y,w,h,0,17/480,532/640,463/480)
 else surface.SetDrawColor(188,163,103);surface.DrawRect(x,y,w,h)end
end
local function fit(m,x,y,w,h)
 if not validMat(m) then return end
 local scale=math.min(w/math.max(1,m:Width()),h/math.max(1,m:Height()))
 local a,b=m:Width()*scale,m:Height()*scale
 surface.SetMaterial(m);surface.SetDrawColor(255,255,255);surface.DrawTexturedRect(x+(w-a)/2,y+(h-b)/2,a,b)
end

-- Journal imagery is separate from the fifteen native illustrated pages. The precomputed
-- drawings use the exact installed planet/faction/level artwork. All other entities have
-- a one-shot, low-resolution study of their real model (or their own icon).
local Q={cache={},order={},pending=nil};S.Sketch=Q
local RES,DETAIL_RES=128,256
local function artMaterial(path)
 if not path or path=="" then return nil end
 local m=Material(path,"noclamp smooth");if validMat(m) then return m end
end
local function entityIcon(class,mdl)
 for _,path in ipairs({"entities/"..class..".png","entities/"..class..".jpg","vgui/entities/"..class..".vmt",mdl and "spawnicons/"..mdl:gsub("^models/",""):gsub("%.mdl$",".png") or ""})do
  local m=artMaterial(path);if m then return m end
 end
end
local function modelValid(mdl)return type(mdl)=="string" and mdl~="" and file.Exists(mdl,"GAME") and util.IsValidModel(mdl) end
function Q.Resolve(kind,row)
 if not row or type(row.class)~="string" then return end
 local cl=row.class;local data=row.data or {}
 if kind=="planets" or kind=="fractions" or kind=="strategic" then
  local m=artMaterial("netricsa/the_suffering/sketches/"..kind.."/"..cl..".png")
  if m then return {material=m,ready=true}end
  local path=kind=="strategic" and "levels/"..cl..".png" or kind=="planets" and NetricsaPlanetFrame and NetricsaPlanetFrame.Path(cl) or kind=="fractions" and "ssfractions/"..cl..".png"
  local source=artMaterial(path);if source then return {key=kind.."|"..cl,source=source} end
  return
 end
 if kind~="enemies" and kind~="weapons" then return end
 local mdl=data.mdl
 if kind=="weapons" then
  if NetricsaData.WeaponPreviewModel then mdl=NetricsaData.WeaponPreviewModel(cl,mdl) end
  if not modelValid(mdl) then local def=weapons.GetStored(cl);mdl=def and def.WorldModel end
 else
  if RF2ResolvePaintedPreview then mdl=RF2ResolvePaintedPreview(cl,mdl)end
  if not modelValid(mdl) then local def=list.Get("NPC")[cl];mdl=def and def.Model end
  if not modelValid(mdl) and scripted_ents and scripted_ents.Get then local def=scripted_ents.Get(cl);mdl=def and (def.Model or def.Models)end
  if type(mdl)=="table" then mdl=mdl[1]end
 end
 local icon=entityIcon(cl,type(mdl)=="string" and mdl or nil)
 if not modelValid(mdl) and not icon then return end
 return {key=kind.."|"..cl.."|"..tostring(mdl).."|"..tostring(data.skin or 0).."|"..table.concat(data.bodygroups or {},","),class=cl,kind=kind,model=modelValid(mdl) and mdl or nil,data=data,source=icon}
end
-- Process captured luminance into sparse horizontal runs, not thousands of per-frame
-- model calls. The outer contour is darker than internal pencil texture.

-- Detailed graphite/ink study for enemy and weapon cards. The first pass is real 3D
-- geometry under contrasting directional light; the second retains real materials.
-- Both are sampled only on selection, never every frame. This preserves anatomy,
-- ornaments, seams and silhouette without substituting an invented illustration.
function Q.DetailEdge(geometry,texture,size)
 local ink,foreground={},{};local minx,miny,maxx,maxy=size,size,-1,-1
 local function sample(a,x,y) return a[y*size+x+1] or 0 end
 local function gradient(a,x,y)
  local tl,t,tr=sample(a,x-1,y-1),sample(a,x,y-1),sample(a,x+1,y-1)
  local l,r=sample(a,x-1,y),sample(a,x+1,y)
  local bl,b,br=sample(a,x-1,y+1),sample(a,x,y+1),sample(a,x+1,y+1)
  return (math.abs(tr+2*r+br-tl-2*l-bl)+math.abs(bl+2*b+br-tl-2*t-tr))/4
 end
 for i=1,size*size do foreground[i]=(geometry[i] or 0)>12 end
 for y=1,size-2 do for x=1,size-2 do
  local k=y*size+x+1;local inside=foreground[k]
  local l,r,u,d=foreground[k-1],foreground[k+1],foreground[k-size],foreground[k+size]
  local near=l or r or u or d;local boundary=l~=inside or r~=inside or u~=inside or d~=inside
  local a=0
  if boundary and (inside or near) then a=250
  elseif inside then
   local eg=gradient(geometry,x,y);local et=texture and gradient(texture,x,y) or 0
   local e=math.max(eg,et*.76)
   -- Luminance transitions from both buffer passes map to real interior linework.
   a=e>=44 and 220 or e>=27 and 184 or e>=14 and 145 or e>=8 and 92 or 0
   -- Sparse hatching conveys actual shadow/shape rather than an arbitrary solid fill.
   local g=geometry[k] or 0;local t=texture and texture[k] or g
   if g<105 and (x+y)%8==0 then a=math.max(a,g<65 and 105 or 69)end
   if g<75 and t<90 and (x-y)%13==0 then a=math.max(a,65)end
  end
  if a>0 then ink[k]=a end
  if inside then minx=math.min(minx,x);miny=math.min(miny,y);maxx=math.max(maxx,x);maxy=math.max(maxy,y)end
 end end
 if maxx<minx or maxy<miny or (maxx-minx)*(maxy-miny)<35 then return end
 local runs={size=size};local count=0
 -- Thicken the strongest actual edges by exactly one neighbouring pixel, with a
 -- softened secondary stroke. This removes the old dotted scanline appearance.
 for y=1,size-2 do
  local start,lastAlpha=nil,0
  local function flush(x)if start then runs[#runs+1]={start,y,x-start,lastAlpha};count=count+x-start;start=nil end end
  for x=1,size-2 do
   local k=y*size+x+1;local a=ink[k] or 0
   local neighbour=math.max(ink[k-1] or 0,ink[k+1] or 0,ink[k-size] or 0,ink[k+size] or 0)
   if neighbour>=245 then a=math.max(a,112)end
   if a~=lastAlpha then flush(x);lastAlpha=a;if a>0 then start=x end end
  end
  flush(size-1)
 end
 if count<12 then return end
 local merged,previous={},{}
 local activeY=-1
 for _,run in ipairs(runs)do
  if run[2]~=activeY then
   if run[2]~=activeY+1 then previous={}end
   activeY=run[2]
  end
  local key=run[1]..":"..run[3]..":"..run[4]
  local prior=previous[key]
  if prior and prior[2]+prior[5]==run[2] then prior[5]=prior[5]+1
  else run[5]=1;merged[#merged+1]=run;previous[key]=run end
 end
 runs=merged;runs.size=size
 -- Fit to occupied model, not to the render target's huge blank margins. Preserve
 -- aspect ratio and include a small crop margin for the external pencil strokes.
 local pad=2;runs.x=math.max(0,minx-pad);runs.y=math.max(0,miny-pad)
 runs.w=math.min(size-1,maxx+pad)-runs.x+1;runs.h=math.min(size-1,maxy+pad)-runs.y+1
 return runs
end

-- A number of spawn icons, including TES fauna, have an opaque dark background.
-- Flood outward-connected background pixels from the native image border, not the
-- object's darker interior, so the fallback never draws a square icon frame.
function Q.IconGeometry(pixels,size,w,h,colors)
 local scale=math.min((size-6)/math.max(1,w),(size-6)/math.max(1,h))
 local iw,ih=w*scale,h*scale
 local x0,y0=math.ceil((size-iw)*.5),math.ceil((size-ih)*.5)
 local x1,y1=math.floor((size+iw)*.5)-1,math.floor((size+ih)*.5)-1
 local function val(x,y)return pixels[y*size+x+1] or 0 end
 local bg={val(x0+1,y0+1),val(x1-1,y0+1),val(x0+1,y1-1),val(x1-1,y1-1)}
 table.sort(bg);local base=(bg[2]+bg[3])*.5;local tolerance=math.max(10,base*.22)
 local br,bgColor,bb
 if colors then
  local function rgb(x,y)local c=colors[y*size+x+1] or 0;return math.floor(c/65536)%256,math.floor(c/256)%256,c%256 end
  local R,G,B={},{},{}
  for _,pt in ipairs({{x0+1,y0+1},{x1-1,y0+1},{x0+1,y1-1},{x1-1,y1-1}})do local r,g,b=rgb(pt[1],pt[2]);R[#R+1]=r;G[#G+1]=g;B[#B+1]=b end
  table.sort(R);table.sort(G);table.sort(B);br,bgColor,bb=(R[2]+R[3])*.5,(G[2]+G[3])*.5,(B[2]+B[3])*.5
 end
 local seen,queue={},{};local head=1
 local function push(x,y)
  if x<x0 or x>x1 or y<y0 or y>y1 then return end
  local k=y*size+x+1;if seen[k]then return end
  local v=pixels[k] or 0
  local background
  if colors then
   local c=colors[k] or 0;local r,g,b=math.floor(c/65536)%256,math.floor(c/256)%256,c%256
   background=math.max(math.abs(r-br),math.abs(g-bgColor),math.abs(b-bb))<=5
  else background=math.abs(v-base)<=tolerance or v<6 end
  if background then seen[k]=true;queue[#queue+1]=k end
 end
 for x=x0,x1 do push(x,y0);push(x,y1)end;for y=y0,y1 do push(x0,y);push(x1,y)end
 while head<=#queue do
  local k=queue[head];head=head+1;local pos=k-1;local x,y=pos%size,math.floor(pos/size)
  push(x-1,y);push(x+1,y);push(x,y-1);push(x,y+1)
 end
 local output={}
 for y=0,size-1 do for x=0,size-1 do local k=y*size+x+1
  output[k]=(x<x0 or x>x1 or y<y0 or y>y1 or seen[k]) and 0 or math.max(25,math.min(245,(pixels[k] or 0)*1.32))
 end end
 return output
end

function Q.DetailRect(runs,w,h,bodyY)
 local left,right=w*.135,w*.454
 local top,bottom=math.max(h*.23,(bodyY or h*.20)+h*.03),h*.91
 local width,height=math.max(1,right-left),math.max(1,bottom-top)
 local scale=math.min(width/math.max(1,runs.w),height/math.max(1,runs.h))*.96
 local dw,dh=runs.w*scale,runs.h*scale
 return left+(width-dw)*.5,top+(height-dh)*.28,dw,dh,scale
end

function Q.Edge(pixels,size)
 local runs={size=size};local count=0
 for y=1,size-2 do
  local start,lastAlpha=nil,0
  local function flush(x)
   if start then runs[#runs+1]={start,y,x-start,lastAlpha};count=count+x-start;start=nil end
  end
  for x=1,size-2 do
   local k=y*size+x+1;local a=pixels[k] or 0
   local left,right,up,down=pixels[k-1] or 0,pixels[k+1] or 0,pixels[k-size] or 0,pixels[k+size] or 0
   local e=math.max(math.abs(left-right),math.abs(up-down))
   local alpha=e>=75 and 190 or e>=40 and 122 or e>=22 and 62 or 0
   if alpha~=lastAlpha then flush(x);lastAlpha=alpha;if alpha>0 then start=x end end
  end
  flush(size-1)
 end
 return count>12 and runs or nil
end
local captureRT={}
local function capture(spec,tryModel)
 if not render or not render.CapturePixels or not GetRenderTarget then return end
 local detail=spec.kind=="enemies" or spec.kind=="weapons"
 local res=detail and DETAIL_RES or RES
 captureRT[res]=captureRT[res] or GetRenderTarget("netricsa_suffering_sketch_capture_"..res,res,res,false)
 local entity,pushed,mode,lighting,override
 local pixels,texture={},nil
 local function readPixels(keepColors)
  local buffer,colors={},keepColors and {} or nil;cam.Start2D();mode=2;render.CapturePixels()
  for y=0,res-1 do for x=0,res-1 do local r,g,b=render.ReadPixel(x,y);r,g,b=r or 0,g or 0,b or 0;buffer[#buffer+1]=r*.299+g*.587+b*.114;if colors then colors[#colors+1]=r*65536+g*256+b end end end
  cam.End2D();mode=nil;return buffer,colors
 end
 local ok,err=xpcall(function()
  if tryModel and spec.model then
   entity=ClientsideModel(spec.model,RENDERGROUP_OPAQUE)
   if not IsValid(entity)then error("invalid model") end
   entity:SetNoDraw(true);entity:SetPos(Vector(0,0,0));entity:SetAngles(Angle(0,0,0));entity:SetSkin(tonumber(spec.data.skin) or 0)
   for i,v in ipairs(spec.data.bodygroups or {}) do if i-1<entity:GetNumBodyGroups() then entity:SetBodygroup(i-1,v) end end
   if spec.data.material and spec.data.material~="" then entity:SetMaterial(spec.data.material)end
   if spec.kind=="enemies" and NetricsaPreviewPose and NetricsaPreviewPose.Apply and not NetricsaPreviewPose.Apply(entity,spec.class,.23) then error("no safe pose")end
   entity:SetupBones()
  end
  render.PushRenderTarget(captureRT[res],0,0,res,res);pushed=true;render.Clear(0,0,0,255,true,true)
  if IsValid(entity) then
   local mn,mx=entity:GetRenderBounds();if not mn or not mx or (mx-mn):Length()<.1 then mn,mx=entity:OBBMins(),entity:OBBMaxs() end
   local extent=mx-mn;local center=(mn+mx)*.5
   local largest=math.max(extent.x,extent.y,extent.z,1)
   local radius=math.max(extent.z,math.sqrt(extent.x*extent.x+extent.y*extent.y),1)*.54
   local distance=radius/math.tan(math.rad(35/2))*1.12+largest*.15
   -- More side-on firearm presentation avoids compressing its length. For unusual
   -- object axes use the largest horizontal axis, not a hardcoded model name.
   local vx,vy=.78,.57
   if spec.kind=="weapons" then if extent.x>=extent.y then vx,vy=.30,.94 else vx,vy=.94,.30 end end
   local eye=center+Vector(distance*vx,distance*vy,distance*.18)
   local function drawPass(textured)
    render.Clear(0,0,0,255,true,true)
    cam.Start3D(eye,(center-eye):Angle(),35,0,0,res,res,1,math.max(32768,distance*3));mode=3
    render.SuppressEngineLighting(true);lighting=true
    render.ResetModelLighting(.23,.23,.23)
    render.SetModelLighting(BOX_TOP,.96,.96,.96);render.SetModelLighting(BOX_FRONT,.67,.67,.67);render.SetModelLighting(BOX_RIGHT,.36,.36,.36)
    if not textured then render.MaterialOverride(Material("models/debug/debugwhite"));override=true end
    local drew=pcall(entity.DrawModel,entity)
    if override then render.MaterialOverride(nil);override=false end
    render.SuppressEngineLighting(false);lighting=false;cam.End3D();mode=nil
    if not drew then return end
    return readPixels()
   end
   pixels=drawPass(false) or {};if #pixels==0 then error("model draw failed")end
   if detail then texture=drawPass(true) end
  elseif spec.source then
   cam.Start2D();mode=2;fit(spec.source,3,3,res-6,res-6);cam.End2D();mode=nil
   local colors;pixels,colors=readPixels(detail)
   -- Original spawn-icon fallback: retain both dark/light details and silhouette.
   if detail then texture=pixels;pixels=Q.IconGeometry(pixels,res,spec.source:Width(),spec.source:Height(),colors) end
  else error("no image")end
 end,debug.traceback)
 if override then render.MaterialOverride(nil)end;if lighting then render.SuppressEngineLighting(false)end
 if mode==3 then cam.End3D()elseif mode==2 then cam.End2D()end
 if pushed then render.PopRenderTarget()end;if IsValid(entity)then entity:Remove()end
 if ok then if detail then return Q.DetailEdge(pixels,texture,res)end;return Q.Edge(pixels,res) end
end
local function remember(key,value)
 if Q.cache[key]==nil then Q.order[#Q.order+1]=key end
 Q.cache[key]=value or false
 while #Q.order>20 do Q.cache[table.remove(Q.order,1)]=nil end
end
-- Capture in a rendering hook, never during the card's text/layout operation.
hook.Add("PostRenderVGUI","NetricsaSufferingSketch",function()
 local request=Q.pending;if not request then return end
 Q.pending=nil
 if not S.IsActive() or not IsValid(request.page) or request.page._sketch~=request.spec then return end
 local spec=request.spec
 if Q.cache[spec.key]==nil then
  local runs=spec.model and capture(spec,true) or nil
  if not runs and spec.source then runs=capture(spec,false) end
  remember(spec.key,runs)
 end
 if request.page._sketch==spec then
  spec.runs=Q.cache[spec.key];spec.ready=true;spec.reveal=RealTime()
  if not spec.runs and request.page._sketchUnavailable then request.page:_sketchUnavailable()end
 end
end)
function Q.Set(page,kind,row,record)
 page._sketch=nil;Q.pending=nil
 if record then return end -- NEVER put synthetic linework on a native journal page.
 local spec=Q.Resolve(kind,row);if not spec then return end
 page._sketch=spec;spec.reveal=RealTime()
 if not spec.ready then
  if Q.cache[spec.key]~=nil then spec.runs=Q.cache[spec.key];spec.ready=true;if not spec.runs then page._sketch=nil end else Q.pending={page=page,spec=spec} end
 end
end
function Q.Paint(page,w,h)
 local spec=page._sketch;if not spec or not spec.ready then return end
 local x,y=w*.135,math.max(h*.23,(page._bodyY or h*.20)+h*.03)
 local side=math.min(w*.30,h*.63,math.max(1,h*.92-y))
 local reveal=math.Clamp((RealTime()-(spec.reveal or 0))/.32,0,1)
 if spec.material then
  surface.SetMaterial(spec.material);surface.SetDrawColor(255,255,255,212)
  surface.DrawTexturedRectUV(x,y,side,side*reveal,0,0,1,reveal)
 elseif spec.runs then
  local runs=spec.runs
  if runs.w and runs.h and (spec.kind=="enemies" or spec.kind=="weapons") then
   local dx,dy,dw,dh,sz=Q.DetailRect(runs,w,h,page._bodyY)
   local limit=runs.y+runs.h*reveal
   for _,run in ipairs(runs) do
    if run[2]>=runs.y and run[2]<limit then
     local a,b=math.max(run[1],runs.x),math.min(run[1]+run[3],runs.x+runs.w)
     if b>a then
      local x1,x2=math.floor(dx+(a-runs.x)*sz+.5),math.floor(dx+(b-runs.x)*sz+.5)
      local y1,y2=math.floor(dy+(run[2]-runs.y)*sz+.5),math.floor(dy+(math.min(run[2]+(run[5] or 1),limit,runs.y+runs.h)-runs.y)*sz+.5)
      if x2>x1 and y2>y1 then surface.SetDrawColor(40,25,15,run[4]);surface.DrawRect(x1,y1,x2-x1,y2-y1)end
     end
    end
   end
  else
   local size=runs.size or RES;local sz=side/size;local limit=size*reveal
   for _,run in ipairs(runs) do
    if run[2]<=limit then surface.SetDrawColor(74,49,29,math.floor(run[4]*.81));surface.DrawRect(x+run[1]*sz,y+run[2]*sz,run[3]*sz,math.max(1,sz*.8))end
   end
  end
 end
end

local function fonts(h)
 for _,f in ipairs({{"Title","Segoe Print",.035,700},{"TitleM","Segoe Print",.029,700},{"TitleS","Segoe Print",.024,700},{"TitleXS","Segoe Print",.019,700},{"Heading","Georgia",.033,700},{"Nav","Georgia",.019,700},{"Body","Segoe Print",.023,600},{"Small","Georgia",.016,400}})do
  surface.CreateFont("Suffering"..f[1],{font=f[2],size=math.max(12,math.floor(f[3]*h)),weight=f[4],antialias=true,extended=true})
 end
end

-- Measure every heading using the actual selected font and page width. Unlike DLabel's
-- automatic wrap with a fixed height, this layout reserves precisely the height it draws.
local function wrapTitle(text,font,width)
 surface.SetFont(font);local lines={};local line=""
 local function push()if line~="" then lines[#lines+1]=line;line=""end end
 for word in tostring(text or ""):gmatch("%S+")do
  local joined=line~="" and line.." "..word or word
  if surface.GetTextSize(joined)<=width then line=joined
  else
   push()
   if surface.GetTextSize(word)<=width then line=word
   else
    -- Keep UTF-8 code points intact even for an exceptionally long unbroken name.
    for char in word:gmatch("[%z\1-\127\194-\244][\128-\191]*")do
     if line~="" and surface.GetTextSize(line..char)>width then push()end
     line=line..char
    end
   end
  end
 end
 push();return lines
end
function S.FitTitle(text,w,h)
 local width=math.max(1,w*.79-8);local result
 for _,font in ipairs({"SufferingTitle","SufferingTitleM","SufferingTitleS","SufferingTitleXS"})do
  surface.SetFont(font);local _,rawHeight=surface.GetTextSize("AgЯ")
  local lineH=math.max(1,math.ceil(rawHeight*1.13));local lines=wrapTitle(text,font,width)
  result={font=font,lines=lines,lineH=lineH,height=math.max(lineH,#lines*lineH)}
  if result.height<=h*.145 then break end
 end
 -- The real catalogue fits within this reserve. Even an anomalously huge add-on title
 -- cannot obscure the reading column: display as much as fits, then retain it in the list.
 local maxLines=math.max(1,math.floor(h*.52/result.lineH))
 if #result.lines>maxLines then
  while #result.lines>maxLines do table.remove(result.lines)end
  local last=result.lines[maxLines];surface.SetFont(result.font)
  while last~="" and surface.GetTextSize(last.."…")>width do last=last:gsub("[%z\1-\127\194-\244][\128-\191]*$","")end
  result.lines[maxLines]=last.."…";result.height=maxLines*result.lineH
 end
 result.top=h*.055;result.bodyY=math.max(h*.20,result.top+result.height+h*.026)
 return result
end

local function click()surface.PlaySound("netricsa/button_ssm_press.wav")end
local function label(parent,text,font,x,y,w,h,c,align)
 local l=vgui.Create("DLabel",parent);l:SetPos(x,y);l:SetSize(w,h);l:SetFont(font);l:SetText(text or "");l:SetTextColor(c or ink);l:SetContentAlignment(align or 4);l:SetMouseInputEnabled(false);return l
end
local function button(parent,text,x,y,w,h,fn,selected,font)
 local b=vgui.Create("DButton",parent);b:SetPos(x,y);b:SetSize(w,h);b:SetText("")
 b.Paint=function(self,a,c)
  local active=selected and selected();local hover=self:IsHovered()
  if active or hover then surface.SetDrawColor(active and Color(113,81,39,210) or Color(91,68,44,150));surface.DrawRect(1,1,a-2,c-2)end
  if active then surface.SetDrawColor(Color(201,169,94));surface.DrawRect(3,c-3,a-6,2)end
  local f=font or "SufferingNav";surface.SetFont(f);if surface.GetTextSize(text)>a-8 then f="SufferingSmall"end
  draw.SimpleText(text,f,a*.5,c*.5,yellow,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
 end
 b.DoClick=function()click();fn()end
 return b
end
local function rows(kind)
 local d=NetricsaData;local source={}
 if kind=="enemies"then source=d.ENEMIES or {}
 elseif kind=="weapons"then source=d.WEAPONS or {}
 elseif kind=="strategic"then source=table.Copy(d.SAVED_MAPS or {});source[game.GetMap()]=source[game.GetMap()] or true
 else
  local pat=kind=="fractions"and"ssfrac_*.lua"or kind=="planets"and"ss_planet_*.lua"
  if pat then for _,f in ipairs(file.Find("lua/netricsa/descriptions/"..lang().."/"..pat,"GAME")or{})do source[string.StripExtension(f)]=true end end
 end
 local out={}
 for cl,data in pairs(source)do if type(cl)=="string"then out[#out+1]={class=cl,data=type(data)=="table"and data or{},name=d.GetEnemyDisplayName(cl)or cl}end end
 for _,row in ipairs(out)do
  if kind=="enemies"then
   row.journal=S.Resolve(row.class,row)
   local names=NetricsaSufferingClassNames and NetricsaSufferingClassNames[row.class]
   if names then row.name=names[lang()]or names.en or row.name end
  end
 end
 table.sort(out,function(a,b)if a.name==b.name then return a.class<b.class end;return a.name<b.name end)
 return out
end
local function stats()
 return string.format("%s: %d\n\n%s: %d / %d\n\n%s: %d / %d\n\n%s: %s",L("ui","score"),NetricsaData.GetTotalScore()or 0,L("ui","kills"),stats_kills or 0,stats_maxEnemies or math.max(stats_totalEnemies or 0,stats_kills or 0),L("ui","secrets"),stats_secrets or 0,stats_secrets_total or 0,L("ui","game_time"),string.ToMinutesSeconds(math.max(0,stats_startTime and CurTime()-stats_startTime or 0)))
end
local function blankPage(parent,x,y,w,h)
 local p=vgui.Create("DPanel",parent);p:SetPos(x,y);p:SetSize(w,h);p._asset="intro_blank"
 p.Paint=function(self,a,b)
  paper(self._asset,0,0,a,b)
  Q.Paint(self,a,b)
 end
 local title=vgui.Create("DPanel",p);title:SetPos(w*.15,h*.055);title:SetSize(w*.79,h*.14);title:SetMouseInputEnabled(false)
 title.Paint=function(self,a,b)
  local layout=self._heading;if not layout then return end
  for i,line in ipairs(layout.lines)do draw.SimpleText(line,layout.font,a*.5,(i-1)*layout.lineH,ink,TEXT_ALIGN_CENTER,TEXT_ALIGN_TOP)end
 end
 local body=vgui.Create("RichText",p);body:SetPos(w*.15,h*.20);body:SetSize(w*.79,h*.73)
 body.PerformLayout=function(self) self:SetFontInternal("SufferingBody");self:SetFGColor(ink) end
 body:SetVerticalScrollbarEnabled(true)
 if body.SetPaintBackgroundEnabled then body:SetPaintBackgroundEnabled(false)end
 local foot=label(p,"","SufferingSmall",w*.13,h*.947,w*.82,h*.04,ink,6)
 p._sketchUnavailable=function(self) self._sketch=nil;local by=self._bodyY or h*.20;body:SetPos(w*.15,by);body:SetSize(w*.79,math.max(1,h*.93-by)) end
 p.Show=function(self,titleText,prose,key,kind,row)
  local record=key and journal()[key]
  self._asset=record and record.blank or "intro_blank";self._art=nil
  Q.Set(self,kind,row,record)
  parent._sufferingTranslated=false
  title:SetVisible(true);body:SetVisible(true);foot:SetVisible(false)
  if record then
   local localized=lang()~="ru"
   local asset=localized and record.page.."_"..lang() or record.page
   parent._sufferingTranslated=localized
   if validMat(mat(asset)) then
    self._asset=asset
    title:SetVisible(false);body:SetVisible(false);return
   end
   -- Until a localized full-page texture is ready, retain the readable translated prose.
   titleText=record.names[lang()]or record.names.en;prose=record.prose[lang()]or record.prose.en
  end
  local illustrated=self._sketch~=nil
  local heading=S.FitTitle(titleText,w,h);title._heading=heading
  title:SetPos(w*.15,heading.top);title:SetSize(w*.79,heading.height)
  self._bodyY=heading.bodyY
  body:SetPos(w*(illustrated and .47 or .15),heading.bodyY);body:SetSize(w*(illustrated and .47 or .79),math.max(1,h*.93-heading.bodyY))
  -- No typewriter/timer: assign the full UTF-8 description once. Preserve scroll on unchanged text.
  if self._lastText~=prose or self._lastTitle~=titleText then body:SetText(prose or "");body:GotoTextStart();self._lastText=prose;self._lastTitle=titleText end
 end
 return p
end
function S.BuildTab(content,tab)
 local kind;for _,k in ipairs(keys)do if tab==L("tabs",k)then kind=k;break end end
 if not kind then return false end
 local w,h=content:GetWide(),content:GetTall();local gap=math.max(10,w*.01);local lw=math.floor(w*.25)
 local areaW=w-lw-gap;local aw=math.min(areaW,h*532/446);local ah=aw*446/532
 local listbox=vgui.Create("DPanel",content);listbox:SetPos(0,0);listbox:SetSize(lw,h)
 listbox.Paint=function(self,a,b)surface.SetDrawColor(Color(42,30,17,234));surface.DrawRect(0,0,a,b);surface.SetDrawColor(Color(112,91,51));surface.DrawOutlinedRect(0,0,a,b,1)end
 local page=blankPage(content,lw+gap+(areaW-aw)*.5,(h-ah)*.5,aw,ah)
 content._sufferingNext=nil;content._sufferingPrev=nil;content._sufferingSearch=nil
 label(listbox,tr(8),"SufferingHeading",10,6,lw-20,math.max(32,h*.08),yellow,5)
 if kind=="tactical"or kind=="statistics"then
  if kind=="tactical" then page:Show(tr(1),"","intro")else page:Show(tab,stats());RunConsoleCommand("netricsa_check");page.Think=function(self)if (self._tick or 0)<RealTime()then self._tick=RealTime()+1;local t=stats();if self._last~=t then self._last=t;self:Show(tab,t)end end end end
  return true
 end
 local entries=rows(kind)
 local search=vgui.Create("DTextEntry",listbox);search:SetPos(10,h*.09);search:SetSize(lw-20,math.max(24,h*.055));search:SetFont("SufferingSmall");search:SetPlaceholderText(tr(6));search:SetUpdateOnType(true);content._sufferingSearch=search
 local listpanel=vgui.Create("DScrollPanel",listbox);listpanel:SetPos(8,h*.155);listpanel:SetSize(lw-16,h*.83)
 local bar=listpanel:GetVBar();bar:SetWide(7)
 bar.Paint=function(self,a,b)surface.SetDrawColor(Color(29,21,13));surface.DrawRect(0,0,a,b)end
 bar.btnGrip.Paint=function(self,a,b)surface.SetDrawColor(Color(133,105,63));surface.DrawRect(1,0,a-2,b)end;bar.btnUp.Paint=function()end;bar.btnDown.Paint=function()end
 local statusKey=kind=="strategic"and"maps"or kind;local status=NetricsaData.READ_STATUS;status[statusKey]=status[statusKey]or{}
 local index,selected=1,nil;local buttons={}
 local function choose(i,sound)
  if #entries==0 then selected=nil;page:Show(tr(5),"");return end
  i=(i-1)%#entries+1;index=i;local row=entries[i]
  if selected==row.class then if sound then click()end;return end
  selected=row.class
  local field=({enemies="CurrentEnemy",weapons="CurrentWeapon",strategic="CurrentMap",fractions="CurrentFaction",planets="CurrentPlanet"})[kind];if field then content[field]=row.class end
  if NetricsaClassic and NetricsaClassic.Record then NetricsaClassic.Record(kind,row.class)end
  if not status[statusKey][row.class]then status[statusKey][row.class]=true;NetricsaData.SaveProgress()end
  local title,body=S.Prose(NetricsaData.LoadDescription(row.class)or"",kind)
  if title=="" or (body=="" and title==L("ui","no_data")) then title=row.name end
  page:Show(title,body,row.journal,kind,row)
  if sound then click()end
 end
 for i,row in ipairs(entries)do
  row._searchName=lower(row.name);row._searchClass=lower(row.class)
  local b=vgui.Create("DButton",listpanel);listpanel:AddItem(b);b:Dock(TOP);b:DockMargin(0,1,1,1);b:SetTall(math.max(28,h*.055));b:SetText("");buttons[i]=b
  local l=label(b,row.name,"SufferingSmall",7,0,1,1,pale,4);l:SetWrap(true)
  b.Paint=function(self,a,c)
   if selected==row.class or self:IsHovered()then surface.SetDrawColor(selected==row.class and Color(122,89,44)or Color(93,70,43));surface.DrawRect(0,0,a,c)end
   if selected==row.class then surface.SetDrawColor(Color(213,169,86));surface.DrawRect(0,1,3,c-2)end
   l:SetSize(a-20,c)
   if not status[statusKey][row.class]then draw.SimpleText("*","SufferingNav",a-7,c/2,yellow,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)end
  end
  b.DoClick=function()choose(i,true)end
 end
 local function cycle(step)
  if #entries==0 then return end
  for off=1,#entries do local i=(index-1+step*off)%#entries+1;if IsValid(buttons[i]) and buttons[i]:IsVisible()then choose(i,true);listpanel:ScrollToChild(buttons[i]);return end end
 end
 search.OnValueChange=function(self,value)
  local q=lower(value);if self._lastQuery==q then return end;self._lastQuery=q;local first
  for i,row in ipairs(entries)do local show=q==""or row._searchName:find(q,1,true)~=nil or row._searchClass:find(q,1,true)~=nil;if buttons[i]:IsVisible()~=show then buttons[i]:SetVisible(show)end;if show and not first then first=i end end
  listpanel:InvalidateLayout(false);bar:SetScroll(0)
  if not first then selected=nil;page:Show(tr(5),"")elseif not selected or not buttons[index]or not buttons[index]:IsVisible()then choose(first,false)end
 end
 local wanted=NetricsaClassic and NetricsaClassic.Take and NetricsaClassic.Take(kind);if not wanted and kind=="strategic"then wanted=game.GetMap()end
 local first=1;for i,row in ipairs(entries)do if row.class==wanted then first=i;break end end
 choose(first,false);content._sufferingNext=function()cycle(1)end;content._sufferingPrev=function()cycle(-1)end
 return true
end
function S.BuildFrame(frame,change)
 hook.Remove("Think","NetricsaHotkeys")
 local w,h=frame:GetWide(),frame:GetTall();fonts(h);local head=math.floor(h*.12);local footer=math.max(34,h*.06);local side=math.floor(w*.023)
 frame:SetDeleteOnClose(true);frame:SetCursor("arrow")
 local content=vgui.Create("DPanel",frame);content:SetPos(side,head+8);content:SetSize(w-side*2,h-head-footer-20);content.Paint=function()end
 frame.Paint=function(self,a,b)
  surface.SetDrawColor(black);surface.DrawRect(0,0,a,b)
  surface.SetDrawColor(Color(64,46,26));surface.DrawRect(0,0,a,head)
  surface.SetDrawColor(Color(115,89,46));surface.DrawRect(0,head-1,a,2)
  draw.SimpleText("THE SUFFERING  •  "..tr(1),"SufferingHeading",a*.5,head*.24,yellow,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
  surface.SetDrawColor(Color(64,46,26));surface.DrawRect(0,b-footer,a,footer)
  draw.SimpleText("NETRICSA  •  THE SUFFERING"..(content._sufferingTranslated and "  •  "..tr(7) or ""),"SufferingSmall",a*.5,b-footer*.5,yellow,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
 end
 local nw=(w-2*side)/#keys;local navY=head*.48;local navH=head*.48
 for i,k in ipairs(keys)do local tab=L("tabs",k);button(frame,tab,side+(i-1)*nw,navY,nw,navH,function()NetricsaTabs.SwitchTab(tab)end,function()return _G.NetricsaCurrentTab==tab end)end
 local function options(which)local m=DermaMenu();if which=="style"then for name in SortedPairs(STYLES)do m:AddOption(name,function()change("style",name)end)end else for _,code in ipairs({"en","ru","fr","de"})do m:AddOption(code:upper(),function()change("language",code)end)end end;m:Open()end
 local fw=math.max(58,w*.085)
 button(frame,tr(2),side,h-footer,fw,footer,function()options("style")end)
 button(frame,tr(3),side+fw,h-footer,fw,footer,function()options("language")end)
 button(frame,"<",side+fw*2,h-footer,fw*.60,footer,function()if content._sufferingPrev then content._sufferingPrev()end end)
 button(frame,">",w-side-fw*1.6,h-footer,fw*.60,footer,function()if content._sufferingNext then content._sufferingNext()end end)
 button(frame,tr(4),w-side-fw,h-footer,fw,footer,function()frame:Close()end)
 local native=frame.Close;frame._codexNativeClose=true
 frame.Close=function(self)if not self._sufferingClosed then self._sufferingClosed=true;hook.Run("OnNetricsaClosed")end;native(self)end
 local pressed={};NetricsaUIPause.AddThink("NetricsaSufferingKeys",function()
  if not IsValid(frame) or not frame:IsVisible() or not S.IsActive()then hook.Remove("Think","NetricsaSufferingKeys");hook.Remove("DrawOverlay","NetricsaSufferingKeys");return end
  local function key(k,fn)local down=input.IsKeyDown(k);if down and not pressed[k] and not gui.IsGameUIVisible() and not gui.IsConsoleVisible()then fn()end;pressed[k]=down end
  key(KEY_F2,function()NetricsaTabs.SwitchTab(L("tabs","statistics"))end)
  key(KEY_F3,function()if content._sufferingNext then content._sufferingNext()end end)
  key(KEY_LEFT,function()if not (IsValid(content._sufferingSearch) and content._sufferingSearch:HasFocus()) and content._sufferingPrev then content._sufferingPrev()end end)
  key(KEY_RIGHT,function()if not (IsValid(content._sufferingSearch) and content._sufferingSearch:HasFocus()) and content._sufferingNext then content._sufferingNext()end end)
  key(KEY_ESCAPE,function()frame:Close()end)
 end)
 return content
end
