if not CLIENT then return end
NetricsaShatterverse=NetricsaShatterverse or {}
local S=NetricsaShatterverse
local tabs={"tactical","strategic","weapons","enemies","fractions","planets","statistics"}
function S.IsActive() return STYLES and STYLES.Shatterverse and NetricsaStyle==STYLES.Shatterverse end
function S.PortraitActive() return S.IsActive() or (NetricsaOblivion and NetricsaOblivion.IsActive()) or (NetricsaMediEvil and NetricsaMediEvil.IsActive()) end
local words={en={"Codex","Bestiary","Mental's Hordes","Bosses","Exit","Score","Styles","Language","No entries","Generating portrait...","No model available","Read next"},ru={"Кодекс","Бестиарий","Орды Ментала","Боссы","Назад","Счёт","Стили","Язык","Нет записей","Создание портрета...","Нет модели","Читать дальше"},de={"Kodex","Bestiarium","Mentals Horden","Bosse","Zurück","Punkte","Stile","Sprache","Keine Einträge","Porträt wird erstellt...","Kein Modell","Weiterlesen"},fr={"Codex","Bestiaire","Hordes de Mental","Boss","Retour","Score","Styles","Langue","Aucune entrée","Création du portrait...","Aucun modèle","Lire la suite"}}
local function tr(i) return (words[CurrentLang] or words.en)[i] end
local gold=Color(242,205,49);local mustard=Color(92,75,15);local cream=Color(240,238,222)
local bg=Color(13,13,6);local edge=Color(73,61,17);local dark=Color(24,22,10)
local function font(name,size,weight,italic)
 surface.CreateFont("Codex"..name,{font="Trebuchet MS",size=math.max(13,math.floor(size*ScrH()/864)),weight=weight,italic=italic,extended=true})
end
local function fonts()
 font("Title",33,900,true);font("List",25,800,true);font("Body",18,600,false);font("Nav",17,800,false);font("Small",14,700,false)
end
local function button(parent,label,click,selected)
 local b=vgui.Create("DButton",parent)
 b:SetText("");b.DoClick=function() surface.PlaySound("netricsa/button_ssm_press.wav");click() end
 b.Paint=function(self,w,h)
  local sel=selected and selected()
  draw.RoundedBox(6,0,0,w,h,sel and gold or (self:IsHovered() and mustard or dark))
  surface.SetDrawColor(sel and cream or edge);surface.DrawOutlinedRect(0,0,w,h,2)
  draw.SimpleText(label,"CodexNav",w/2,h/2,sel and bg or gold,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
 end
 return b
end
function S.IsBoss(class,data)
 if data.isBoss==true or data.boss==true or data.IsBoss==true then return true end
 local stored=scripted_ents.GetStored(class);local t=stored and stored.t
 return t and (t.IsBoss==true or t.VJ_IsBoss==true or t.Boss==true) or false
end
function S.Rows(kind,group)
 local rows={};local entries=kind=="enemies" and NetricsaData.ENEMIES or NetricsaData.WEAPONS
 for class,data in pairs(entries or {}) do
  if type(data)=="table" and (kind~="enemies" or S.IsBoss(class,data)==(group==2)) then
   rows[#rows+1]={class=class,data=data,name=NetricsaData.GetEnemyDisplayName(class) or class}
  end
 end
 table.sort(rows,function(a,b) if a.name==b.name then return a.class<b.class end return a.name<b.name end)
 return rows
end
function S.Payload(kind,class,data)
 local mdl=kind=="weapons" and NetricsaData.WeaponPreviewModel(class,data.mdl) or data.mdl
 if kind=="enemies" and RF2ResolvePaintedPreview then mdl=RF2ResolvePaintedPreview(class,mdl) end
 if kind=="weapons" and (not mdl or mdl=="") then local t=weapons.GetStored(class);mdl=t and t.WorldModel end
 local groups={}
 for i,v in ipairs(data.bodygroups or {}) do groups[i-1]=v end
 local overrides=NetricsaData.SPECIAL_BODYGROUP_OVERRIDES or SPECIAL_BODYGROUP_OVERRIDES or {}
 for _,v in ipairs(overrides[class] or {}) do groups[v.group]=v.value end
 if class=="npc_vj_ss2_turret_machinegun" or class=="npc_vj_ss2_turret_plasma" then groups[0]=0;groups[1]=0;groups[2]=0 end
 local key={kind,class,tostring(mdl),tostring(data.skin or 0)}
 for k,v in SortedPairs(groups) do key[#key+1]=k..":"..v end
 return {kind=kind,class=class,mdl=mdl,skin=data.skin or 0,groups=groups,key=table.concat(key,"|")}
end
S.slots={};S.serial=0;S.failed={}
local RTW,RTH=512,1024
local function lookup(key)
 for _,slot in ipairs(S.slots) do if slot.key==key then S.serial=S.serial+1;slot.used=S.serial;return slot end end
end
local function slotFor()
 local slot
 if #S.slots<6 then
  local i=#S.slots+1
  local rt=GetRenderTarget("netricsa_shatterverse_portrait_alpha_"..i,RTW,RTH,false)
  slot={rt=rt,index=i,mat=CreateMaterial("netricsa_shatterverse_image_alpha_"..i,"UnlitGeneric",{["$basetexture"]=rt:GetName(),["$vertexcolor"]="1",["$vertexalpha"]="1",["$ignorez"]="1",["$translucent"]="1"})}
  S.slots[i]=slot
 else for _,v in ipairs(S.slots) do if not slot or (v.used or 0)<(slot.used or 0) then slot=v end end end
 if NetricsaCodexPaint then NetricsaCodexPaint.Reset(slot) end
 slot.key=nil;S.serial=S.serial+1;slot.used=S.serial;return slot
end
local function safeBounds(ent)
 local mn,mx=ent:GetRenderBounds()
 if not mn or not mx or (mx-mn):Length()<.01 then mn,mx=ent:OBBMins(),ent:OBBMaxs() end
 if not mn or not mx or (mx-mn):Length()<.01 then mn,mx=Vector(-16,-16,0),Vector(16,16,64) end
 return mn,mx
end
local function pose(ent,p)
 if p.kind=="enemies" then
  if not NetricsaPreviewPose.Apply(ent,p.class,.23) then return false end
 else
  for _,n in ipairs({"idle","idle01","idle_all","stand","idle_unarmed","walk","run","fly"}) do
   local seq=ent:LookupSequence(n);if seq and seq>=0 then ent:ResetSequence(seq);break end
  end
 end
 ent:SetCycle(.23);ent:SetPlaybackRate(0);ent:SetupBones()
 return true
end
function S.Camera(mn,mx,kind)
 local center=(mn+mx)*.5
 local dir=(kind=="weapons" and Vector(1,.85,.14) or Vector(1,.74,.08)):GetNormalized()
 local ang=(-dir):Angle();local right,up=ang:Right(),ang:Up();local half=(mx-mn)*.5
 local maxX,maxY,maxD=0,0,0
 for _,x in ipairs({-half.x,half.x}) do for _,y in ipairs({-half.y,half.y}) do for _,z in ipairs({-half.z,half.z}) do
  local p=Vector(x,y,z);maxX=math.max(maxX,math.abs(p:Dot(right)));maxY=math.max(maxY,math.abs(p:Dot(up)));maxD=math.max(maxD,p:Dot(dir))
 end end end
 local tan=math.tan(math.rad(35/2));local dist=maxD+math.max(maxX/tan,maxY/(tan*(RTH/RTW)))*1.12+2
 return center+dir*math.max(dist,5),ang
end
local function renderPortrait(p)
 if type(p.mdl)~="string" or p.mdl=="" or not file.Exists(p.mdl,"GAME") then return false end
 local ent=ClientsideModel(p.mdl,RENDERGROUP_OTHER);if not IsValid(ent) then return false end
 local pushed,started,lighting,alpha,blend,depthAlpha=false,false,false,false,false,false
 local noPose=false
 local ok,err=xpcall(function()
  ent:SetNoDraw(true);ent:SetPos(Vector());ent:SetAngles(Angle())
  ent:SetSkin(math.Clamp(p.skin,0,math.max(0,ent:SkinCount()-1)))
  for k,v in pairs(p.groups) do if k>=0 and k<ent:GetNumBodyGroups() then ent:SetBodygroup(k,v) end end
  if not pose(ent,p) then noPose=true;return end
  local mn,mx=safeBounds(ent)
  local measured={_classicKind=p.kind=="enemies" and "npc" or "weapon",GetWide=function()return RTW end,GetTall=function()return RTH end,SetCamPos=function()end,SetLookAt=function()end,SetFOV=function()end}
  local used=NetricsaClassic and NetricsaClassic.BeginModel and pcall(NetricsaClassic.BeginModel,measured,ent,p.class,true)
  if used and measured._classicBounds then mn,mx=measured._classicBounds[1],measured._classicBounds[2]
  else local span=mx-mn;local scale=math.Clamp(84/math.max(span.x,span.y,span.z,.01),.001,64);ent:SetModelScale(scale,0);mn,mx=mn*scale,mx*scale end
  ent:SetupBones();local pos,ang=S.Camera(mn,mx,p.kind);local slot=slotFor()
  render.PushRenderTarget(slot.rt);pushed=true
  -- Keep the card artwork separate. The cached portrait stores premultiplied RGBA.
  depthAlpha=true;render.SetWriteDepthToDestAlpha(false)
  alpha=true;render.OverrideAlphaWriteEnable(true,true)
  render.Clear(0,0,0,0,true,true)
  blend=true;render.OverrideBlend(true,BLEND_SRC_ALPHA,BLEND_ONE_MINUS_SRC_ALPHA,BLENDFUNC_ADD,BLEND_ONE,BLEND_ONE_MINUS_SRC_ALPHA,BLENDFUNC_ADD)
  cam.Start3D(pos,ang,35,0,0,RTW,RTH,.1,10000);started=true
  render.SuppressEngineLighting(true);lighting=true;render.ResetModelLighting(.13,.135,.16)
  render.SetModelLighting(0,.84,.71,.46);render.SetModelLighting(1,.16,.17,.24);render.SetModelLighting(2,.68,.59,.40)
  render.SetModelLighting(3,.23,.26,.39);render.SetModelLighting(4,.91,.85,.69);render.SetModelLighting(5,.12,.12,.14)
  render.SetColorModulation(1,1,1);render.SetBlend(1);ent:DrawModel()
  render.SuppressEngineLighting(false);lighting=false;cam.End3D();started=false
  render.OverrideBlend(false);blend=false
  render.OverrideAlphaWriteEnable(false,false);alpha=false
  render.SetWriteDepthToDestAlpha(true);depthAlpha=false
  render.PopRenderTarget();pushed=false;slot.key=p.key
 end,debug.traceback)
 if lighting then render.SuppressEngineLighting(false) end
 if started then cam.End3D() end
 if blend then render.OverrideBlend(false) end
 if alpha then render.OverrideAlphaWriteEnable(false,false) end
 if depthAlpha then render.SetWriteDepthToDestAlpha(true) end
 if pushed then render.PopRenderTarget() end
 ent:Remove()
 if not ok then ErrorNoHalt("[Netricsa Codex] "..tostring(err).."\n") end
 return ok and not noPose
end
S.failed=S.failed or {}
hook.Add("PostRender","NetricsaCodexStaticPortrait",function()
 if not S.PortraitActive() or not IsValid(_G.NetricsaFrame) or not _G.NetricsaFrame:IsVisible() then S.pending=nil;return end
 local p=S.pending;S.pending=nil
 if not p or lookup(p.key) or S.failed[p.key] then return end
 if not renderPortrait(p) then S.failed[p.key]=true end
end)
function S.Image(p)
 local path="netricsa/shatterverse/portraits/"..p.class..".png"
 if file.Exists("materials/"..path,"GAME") then local m=Material(path,"smooth");if not m:IsError() then return m,true end end
 local slot=lookup(p.key)
 if slot then
  if p.kind=="enemies" and NetricsaCodexPaint then
   local painted=NetricsaCodexPaint.Get(slot)
   if painted then return painted,false end
  end
  return slot.mat,false
 end
 if not S.failed[p.key] then S.pending=p;return nil,false end
 local icon=Material("entities/"..p.class..".png","smooth")
 if not icon:IsError() then return icon,true end
 return nil,true
end
function S.BookImage(p)
 local slot=lookup(p.key)
 if slot then
  local painted=NetricsaCodexPaint and NetricsaCodexPaint.Get(slot,true)
  if painted then return painted,true,true,slot.paintBounds end
  if not slot.paintFailed then return nil,false,false end
  -- Preserve the rendered colour model as fallback when pigment readback fails.
  return slot.mat,true,true
 end
 if not slot and not S.failed[p.key] then S.pending=p;return nil,false,false end
 local icon=Material("entities/"..p.class..".png","smooth")
 if not icon:IsError() then return icon,true,false end
 return nil,true,false
end
local cardBackground=Material("netricsa/shatterverse/card_background.png","smooth")
local function fitRect(w,h,ratio)
 if w<=0 or h<=0 or ratio<=0 then return 0,0,0,0 end
 local rw,rh=w,h
 if rw/rh>ratio then rw=rh*ratio else rh=rw/ratio end
 return (w-rw)/2,(h-rh)/2,rw,rh
end
local function paintImage(panel,w,h)
 if w<=0 or h<=0 then return end
 local x,y,aw,ah=0,0,w,h
 if not cardBackground:IsError() then
  x,y,aw,ah=fitRect(w,h,304/665)
  surface.SetMaterial(cardBackground);surface.SetDrawColor(255,255,255,255);surface.DrawTexturedRect(x,y,aw,ah)
 else
  draw.RoundedBox(8,0,0,w,h,Color(35,32,17))
 end
 if not panel.payload then return end
 local m,done=S.Image(panel.payload)
 if not m then draw.SimpleText(done and tr(11) or tr(10),"CodexSmall",w/2,h/2,cream,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER);return end
 local px,py,rw,rh=fitRect(aw,ah,m:Width()/math.max(m:Height(),1))
 surface.SetMaterial(m);surface.SetDrawColor(255,255,255,255)
 if done then
  -- Native PNG portraits and spawnmenu fallback icons have straight alpha.
  surface.DrawTexturedRect(x+px,y+py,rw,rh)
 else
  -- The render target is premultiplied; don't multiply the edges by alpha twice.
  render.OverrideBlend(true,BLEND_ONE,BLEND_ONE_MINUS_SRC_ALPHA,BLENDFUNC_ADD,BLEND_ONE,BLEND_ONE_MINUS_SRC_ALPHA,BLENDFUNC_ADD)
  local ok,err=xpcall(function() surface.DrawTexturedRect(x+px,y+py,rw,rh) end,debug.traceback)
  render.OverrideBlend(false)
  if not ok then ErrorNoHalt("[Netricsa Codex] "..tostring(err).."\n") end
 end
end
function S.BuildTab(content,label)
 local kind=label==L("tabs","enemies") and "enemies" or label==L("tabs","weapons") and "weapons" or nil
 content._codexNext=nil;content._codexGroup=nil;if not kind then return false end
 local w,h=content:GetWide(),content:GetTall()
 local gap=math.max(10,w*.018);local top=kind=="enemies" and math.floor(h*.075) or 8
 local listW=math.floor(w*.415);local artW=math.floor(w*.225);local artX=listW+gap;local textX=artX+artW+gap
 local list=vgui.Create("DScrollPanel",content);list:SetPos(0,top);list:SetSize(listW,h-top)
 list.Paint=function(self,a,b) surface.SetDrawColor(edge);surface.DrawOutlinedRect(0,0,a,b,2) end
 local bar=list:GetVBar();bar:SetWide(10)
 bar.Paint=function(self,a,b) draw.RoundedBox(4,3,0,a-6,b,edge) end
 bar.btnGrip.Paint=function(self,a,b) draw.RoundedBox(3,2,0,a-4,b,gold) end
 local art=vgui.Create("DPanel",content);art:SetPos(artX,top);art:SetSize(artW,h-top);art.Paint=paintImage
 local titleH=math.max(50,math.floor(h*.12))
 local title=vgui.Create("DLabel",content);title:SetFont("CodexList");title:SetTextColor(cream);title:SetPos(textX,top+3);title:SetSize(w-textX,titleH);title:SetWrap(true)
 local desc=vgui.Create("RichText",content);desc:SetPos(textX,top+titleH+5);desc:SetSize(w-textX,h-top-titleH-5)
 desc.PerformLayout=function(self) self:SetFontInternal("CodexBody");self:SetFGColor(cream) end
 local current,rows,group=nil,{},content._codexGroupValue or 1
 local statuses=NetricsaData.READ_STATUS;statuses[kind]=statuses[kind] or {}
 local function select(row)
  if not row then title:SetText(tr(9));desc:SetText("");art.payload=nil;current=nil;return end
  current=row.class;content[kind=="enemies" and "CurrentEnemy" or "CurrentWeapon"]=current
  NetricsaClassic.Record(kind,current);statuses[kind][current]=true;NetricsaData.SaveProgress()
  title:SetText(row.name);local text=NetricsaData.LoadDescription(row.class) or ""
  text=text:gsub("\r\n","\n")
  local first,rest=text:match("^([^\n]*)\n(.*)$")
  if first and string.Trim(first)==string.Trim(row.name) then text=rest:gsub("^%s+","") end
  desc:SetText(text);desc:GotoTextStart();art.payload=S.Payload(kind,row.class,row.data)
 end
 local function fill(wanted)
  list:Clear();rows=S.Rows(kind,group);local chosen
  for _,row in ipairs(rows) do
   local b=vgui.Create("DButton",list);list:AddItem(b);b:Dock(TOP);b:DockMargin(9,7,9,0);b:SetTall(math.max(38,math.floor(h*.09)));b:SetText("")
   local lbl=vgui.Create("DLabel",b);lbl:SetFont("CodexList");lbl:SetText(row.name);lbl:SetWrap(true);lbl:SetMouseInputEnabled(false)
   b.Paint=function(self,a,c)
    local sel=current==row.class;draw.RoundedBox(6,0,0,a,c,sel and gold or (self:IsHovered() and mustard or dark))
    surface.SetDrawColor(sel and cream or edge);surface.DrawOutlinedRect(0,0,a,c,2)
    lbl:SetPos(13,2);lbl:SetSize(a-36,c-4);lbl:SetTextColor(sel and bg or gold)
    if not statuses[kind][row.class] then draw.RoundedBox(5,a-19,7,10,10,Color(226,62,47)) end
   end
   b.DoClick=function() surface.PlaySound("netricsa/button_ssm_press.wav");select(row) end
   if row.class==wanted then chosen=row end
  end
  select(chosen or rows[1])
 end
 if kind=="enemies" then
  local function switch(n) group=n;content._codexGroupValue=n;fill() end
  local a=button(content,"Q  "..tr(3),function() switch(1) end,function() return group==1 end);a:SetPos(0,0);a:SetSize(listW*.57,top-5)
  local b=button(content,tr(4).."  E",function() switch(2) end,function() return group==2 end);b:SetPos(listW*.59,0);b:SetSize(listW*.41,top-5)
  content._codexGroup=function(n) switch(n) end
 end
 local wanted=NetricsaClassic.Take(kind) or content[kind=="enemies" and "CurrentEnemy" or "CurrentWeapon"]
 if wanted and kind=="enemies" and NetricsaData.ENEMIES[wanted] then group=S.IsBoss(wanted,NetricsaData.ENEMIES[wanted]) and 2 or 1;content._codexGroupValue=group end
 fill(wanted)
 content._codexNext=function() for i,row in ipairs(rows) do if row.class==current then select(rows[i%#rows+1]);return end end end
 return true
end
function S.BuildFrame(frame,change)
 fonts();hook.Remove("Think","NetricsaHotkeys")
 local w,h=frame:GetWide(),frame:GetTall();local margin=math.floor(h*.045);local barH=math.floor(h*.049)
 local content=vgui.Create("DPanel",frame)
 content:SetPos(margin*2,margin+barH*2+10);content:SetSize(w-margin*4,h-(margin+barH*2+10)-margin-barH);content.Paint=function()end
 frame.Paint=function(self,a,b)
  draw.RoundedBox(22,0,0,a,b,Color(176,174,166));draw.RoundedBox(21,8,7,a-16,b-14,Color(65,64,59))
  draw.RoundedBox(18,18,16,a-36,b-32,Color(126,122,105));draw.RoundedBox(16,24,23,a-48,b-46,bg)
  draw.SimpleText(tr(1).."  |  "..(_G.NetricsaCurrentTab==L("tabs","enemies") and tr(2) or (_G.NetricsaCurrentTab or "")),"CodexTitle",margin,margin,gold,TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP)
  local score=NetricsaData.GetTotalScore and NetricsaData.GetTotalScore() or 0
  draw.SimpleText(tr(6)..": "..tostring(score or 0),"CodexNav",a-margin,margin+7,cream,TEXT_ALIGN_RIGHT,TEXT_ALIGN_TOP)
 end
 local navW=(w-margin*2-12)/#tabs
 for i,key in ipairs(tabs) do
  local label=L("tabs",key)
  local b=button(frame,label,function() NetricsaTabs.SwitchTab(label) end,function() return _G.NetricsaCurrentTab==label end)
  b:SetPos(margin+(i-1)*navW,margin+barH);b:SetSize(navW-5,barH)
 end
 local function options(which)
  local menu=DermaMenu()
  if which=="style" then for name in SortedPairs(STYLES) do menu:AddOption(name,function() change("style",name) end) end
  else for _,code in ipairs({"en","ru","fr","de"}) do menu:AddOption(code:upper(),function() change("language",code) end) end end
  menu:Open()
 end
 local by=h-margin-barH+5
 local style=button(frame,tr(7),function() options("style") end);style:SetPos(margin,by);style:SetSize(w*.11,barH)
 local lang=button(frame,tr(8),function() options("language") end);lang:SetPos(margin+w*.115,by);lang:SetSize(w*.10,barH)
 local nextBtn=button(frame,"F3  "..tr(12),function() if content._codexNext then content._codexNext() end end);nextBtn:SetPos(w*.49,by);nextBtn:SetSize(w*.18,barH)
 local close=button(frame,"ESC  "..tr(5),function() frame:Close() end);close:SetSize(w*.11,barH);close:SetPos(w-margin-w*.11,by)
 frame._codexNativeClose=frame.Close
 frame.Close=function(self) if not self._codexClosing then self._codexClosing=true;hook.Run("OnNetricsaClosed") end;self:_codexNativeClose() end
 local pressed={}
 NetricsaUIPause.AddThink("NetricsaCodexKeys",function()
  if not IsValid(frame) or not frame:IsVisible() or not S.IsActive() then hook.Remove("Think","NetricsaCodexKeys");return end
  local function key(k,fn)
   local down=input.IsKeyDown(k);if down and not pressed[k] and not gui.IsGameUIVisible() and not gui.IsConsoleVisible() then fn() end;pressed[k]=down
  end
  key(KEY_F2,function() NetricsaTabs.SwitchTab(L("tabs","statistics")) end)
  key(KEY_F3,function() if content._codexNext then content._codexNext() end end)
  key(KEY_Q,function() if content._codexGroup then content._codexGroup(1) end end)
  key(KEY_E,function() if content._codexGroup then content._codexGroup(2) end end)
  key(KEY_ESCAPE,function() frame:Close() end)
 end)
 return content
end
