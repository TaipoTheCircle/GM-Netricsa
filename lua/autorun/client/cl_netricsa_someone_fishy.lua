if not CLIENT then return end
NetricsaSomeoneFishy=NetricsaSomeoneFishy or {}
local J=NetricsaSomeoneFishy
local keys={"tactical","strategic","weapons","enemies","fractions","planets","statistics"}
function J.IsActive()return STYLES and STYLES["Someone Fishy"] and NetricsaStyle==STYLES["Someone Fishy"] end
-- Someone Fishy Wiki: Home, Main Cast, Other Characters, Setting, gallery and video pages.
-- Each profile is one colour section, as on the original character pages, rather than three cards.
local deep=Color(254,251,238);local slate=Color(195,216,248)
local white=Color(45,18,63);local gray=Color(45,18,63)
local outline=Color(50,41,50);local pink=Color(108,53,139)
local palettes={
 tactical={Color(255,216,160),Color(87,34,34),"background_gallery"},
 strategic={Color(248,211,255),Color(60,28,71),"background_setting"},
 weapons={Color(184,186,255),Color(11,14,57),"background_gallery"},
 enemies={Color(255,238,229),Color(72,22,37),"background_other"},
 fractions={Color(210,255,230),Color(12,62,55),"background_welcome"},
 planets={Color(206,249,255),Color(54,73,103),"background_setting"},
 statistics={Color(202,196,233),Color(29,36,67),"background_behind"}
}
local cast={
 ginger={Color(255,216,160),Color(87,34,34),"background"},
 azure={Color(160,199,255),Color(29,32,94),"background"},
 orla={Color(255,234,160),Color(87,60,23),"background"},
 bubbles={Color(233,184,255),Color(45,18,63),"background"},
 agnar={Color(184,186,255),Color(11,14,57),"background"},
 silver={Color(210,211,227),Color(35,41,48),"background"},
 neon={Color(148,246,202),Color(6,50,41),"background"},
 alex={Color(255,197,197),Color(56,6,16),"background"},
 jello={Color(202,196,233),Color(29,36,67),"background"},
 blade={Color(255,238,229),Color(72,22,37),"background_other"},
 vincent={Color(244,255,229),Color(48,76,19),"background_other"},
 sylvia={Color(255,229,245),Color(81,20,54),"background_other"},
 milky={Color(210,255,230),Color(12,62,55),"background_other"},
 dylan={Color(255,231,202),Color(11,52,47),"background_other"},
 lucien={Color(248,211,255),Color(63,19,75),"background_other"},
 nyx={Color(206,249,255),Color(63,19,75),"background_other"},
 professor={Color(36,1,51),Color(246,216,255),"background_other"}
}
local profiles={"blade","vincent","milky","dylan","nyx","silver","jello","agnar","neon"}
function J.Palette(kind,cl)
 if kind~="enemies" or not cl then return palettes[kind] or palettes.enemies end
 local key=string.lower(tostring(cl))
 -- Only a fishy character's own model/class names receive that character's colour.
 for k,p in pairs(cast)do
  if key:find("someone_fishy",1,true) or key:find("our_models",1,true) or key:find("sf_",1,true) or key:find("piscemalia",1,true) then
   if key:find(k,1,true)then return p end
  end
 end
 local hash=0
 for i=1,#key do hash=(hash*31+key:byte(i))%65521 end
 return cast[profiles[hash%#profiles+1]]
end
local function fit(m,x,y,w,h)
 if not m or m:IsError() then return end
 local z=math.min(w/math.max(1,m:Width()),h/math.max(1,m:Height()))
 local a,b=m:Width()*z,m:Height()*z
 surface.SetMaterial(m);surface.SetDrawColor(255,255,255);surface.DrawTexturedRect(x+(w-a)/2,y+(h-b)/2,a,b)
end
local function panelBox(w,h,c)
 draw.RoundedBox(12,0,0,w,h,c)
 surface.SetDrawColor(44,37,74,175);surface.DrawOutlinedRect(0,0,w,h,2)
end
local words={
 ru={"ДАННЫЕ ПЕРСОНАЖА","ДАННЫЕ","Описание","Архив","Стиль","Язык","Выход","Нет записей","Нет изображения","ИНЕРТАН • SOMEONE FISHY","Поиск..."},
 en={"CHARACTER DATA","DATA","Description","Archive","Style","Language","Exit","No entries","No image","NETRICSA • SOMEONE FISHY","Search..."},
 fr={"FICHE DU PERSONNAGE","DONNÉES","Description","Archives","Style","Langue","Quitter","Aucune entrée","Pas d’image","NETRICSA • SOMEONE FISHY","Recherche..."},
 de={"CHARAKTERDATEN","DATEN","Beschreibung","Archiv","Stil","Sprache","Verlassen","Keine Einträge","Kein Bild","NETRICSA • SOMEONE FISHY","Suche..."}
}
local function tr(i)return (words[CurrentLang] or words.en)[i] end
local function snd()surface.PlaySound("netricsa/button_ssm_press.wav")end
local function fonts(h)
 for _,f in ipairs({{"Title","Trebuchet MS",38,900},{"Heading","Amatic SC",36,700},{"Nav","Amatic SC",33,700},{"Body","Trebuchet MS",22,500},{"Small","Trebuchet MS",18,500}})do
  surface.CreateFont("SomeoneFishy"..f[1],{font=f[2],size=math.max(11,math.floor(f[3]*h/864+.5)),weight=f[4],antialias=true,extended=true})
 end
end
local function tex(m,x,y,w,h)
 if m and not m:IsError() then surface.SetMaterial(m);surface.SetDrawColor(255,255,255);surface.DrawTexturedRect(x,y,w,h);return true end
end
local mats={}
local function mat(n)if not mats[n] then mats[n]=Material("netricsa/someone_fishy/"..n..".png","noclamp smooth") end;return mats[n]end
local function label(parent,text,font,x,y,w,h,c,align)
 local l=vgui.Create("DLabel",parent);l:SetPos(x,y);l:SetSize(w,h);l:SetFont(font);l:SetText(text or "");l:SetTextColor(c or white);l:SetContentAlignment(align or 4);l:SetMouseInputEnabled(false);return l
end
-- Original Main Cast section colours; all seven nav tabs retain their identity when inactive.
local navColors={
 tactical={Color(255,216,160),Color(87,34,34)},
 strategic={Color(160,199,255),Color(29,32,94)},
 weapons={Color(184,186,255),Color(0,35,123)},
 enemies={Color(233,184,255),Color(45,18,63)},
 fractions={Color(148,246,202),Color(6,50,41)},
 planets={Color(206,249,255),Color(54,73,103)},
 statistics={Color(202,196,233),Color(29,36,67)}
}
local function button(parent,text,x,y,w,h,fn,selected,font,tone)
 local b=vgui.Create("DButton",parent);b:SetPos(x,y);b:SetSize(w,h);b:SetText("")
 b.Paint=function(self,a,c)
  local active=selected and selected()
  local fill=active and Color(202,196,233) or (self:IsHovered() and Color(243,242,236) or deep)
  local edge=outline;local textColor=active and pink or gray
  if tone then
   local p,i=tone[1],tone[2];local mix=active and 0 or (self:IsHovered() and .07 or .22)
   fill=Color(math.floor(p.r+(255-p.r)*mix),math.floor(p.g+(255-p.g)*mix),math.floor(p.b+(255-p.b)*mix))
   edge=i;textColor=i
  end
  draw.RoundedBox(math.max(3,math.floor(c*.13)),1,1,a-2,c-2,edge)
  local inset=active and tone and 4 or 2
  draw.RoundedBox(math.max(2,math.floor(c*.12)),inset,inset,a-inset*2,c-inset*2,fill)
  local f=font or "SomeoneFishyNav"
  surface.SetFont(f);local tw=surface.GetTextSize(text)
  if tw>a-12 then f="SomeoneFishySmall" end
  draw.SimpleText(text,f,a/2,c/2,textColor,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)

 end
 b.DoClick=function()snd();fn()end
 return b
end
local function scrollStyle(p)
 local bar=p:GetVBar();bar:SetWide(7)
 bar.Paint=function(self,w,h) surface.SetDrawColor(222,213,238);surface.DrawRect(0,0,w,h) end
 bar.btnGrip.Paint=function(self,w,h) surface.SetDrawColor(pink);surface.DrawRect(1,0,w-2,h) end
 bar.btnUp.Paint=function()end;bar.btnDown.Paint=function()end
end
local function rich(parent,x,y,w,h,font)
 local r=vgui.Create("RichText",parent);r:SetPos(x,y);r:SetSize(w,h)
 r.PerformLayout=function(self) self:SetFontInternal(font);self:SetFGColor(self._fishyInk or gray) end
 r:SetVerticalScrollbarEnabled(true)
 if r.SetPaintBackgroundEnabled then r:SetPaintBackgroundEnabled(false)end
 return r
end
function J.Rows(kind)
 local d=NetricsaData or {};local source={}
 if kind=="enemies" then source=d.ENEMIES or {}
 elseif kind=="weapons" then source=d.WEAPONS or {}
 elseif kind=="strategic" then source=table.Copy(d.SAVED_MAPS or {});source[game.GetMap()]=source[game.GetMap()] or true
 else local pattern=kind=="fractions" and "ssfrac_*.lua" or kind=="planets" and "ss_planet_*.lua"
  if pattern then for _,f in ipairs(file.Find("lua/netricsa/descriptions/"..(CurrentLang or "en").."/"..pattern,"GAME") or {})do source[string.StripExtension(f)]=true end end
 end
 local out={}
 for cl,data in pairs(source)do if type(cl)=="string" then out[#out+1]={class=cl,data=type(data)=="table" and data or {},name=d.GetEnemyDisplayName(cl) or cl} end end
 table.sort(out,function(a,b)if a.name==b.name then return a.class<b.class end;return a.name<b.name end)
 return out
end
function J.Split(desc,kind)
 local lines=string.Explode("\n",tostring(desc or ""):gsub("\r",""))
 -- Faction records contain prose, not the CLASS/WEAPONS-style field block.
 -- A colon within a sentence is not an attribute separator.
 if kind=="fractions" then
  return "",table.concat(lines,"\n",2):gsub("^%s+","")
 end
 local info,body={},{};local inBody=false
 -- The existing card header is the title, not a second title in the article.
 for i=2,#lines do
  local s=string.Trim(lines[i])
  local upper=string.upper(s)
  if upper=="DESCRIPTION:" or upper=="BESCHREIBUNG:" or upper=="DESCRIPTION" or s=="ОПИСАНИЕ:" or s=="Описание:" then inBody=true
  elseif not inBody and #info<16 and s~="" and s:find(":",1,true) then info[#info+1]=s
  elseif s~="" or inBody then inBody=true;body[#body+1]=lines[i] end
 end
 return table.concat(info,"\n\n"),table.concat(body,"\n"):gsub("^%s+","")
end
local function candidateModel(path)
 if type(path)~="string" or not path:lower():match("^models/.+%.mdl$") or path:lower()=="models/error.mdl" then return nil end
 if file.Exists(path,"GAME") then return path end
 local ok,valid=pcall(util.IsValidModel,path)
 if ok and valid then return path end
end
local function modelField(v)
 if type(v)=="string"then return candidateModel(v) end
 if type(v)=="table"then for _,x in ipairs(v)do local m=candidateModel(x);if m then return m end end end
end
function J.ResolveModel(row,kind)
 local d=row.data or {}
 if kind=="weapons" then
  local m=NetricsaData.WeaponPreviewModel(row.class,d.mdl)
  return candidateModel(m) or candidateModel(d.mdl) or modelField((weapons.GetStored(row.class) or {}).WorldModel)
 end
 local m=candidateModel(d.mdl)
 if RF2ResolvePaintedPreview and m then local ok,v=pcall(RF2ResolvePaintedPreview,row.class,m);if ok then m=candidateModel(v) or m end end
 if row.class=="npc_tes_si_butterfly" then m=candidateModel("models/netricsa/tes_si_butterfly_preview.mdl") or m end
 if m then return m end
 local classes={row.class}
 if type(d.originalClasses)=="table"then for cl in pairs(d.originalClasses)do if type(cl)=="string" and cl~=row.class then classes[#classes+1]=cl end end end
 for _,cl in ipairs(classes)do
  local npc=(list.Get("NPC") or {})[cl] or {}
  local saved=scripted_ents.GetStored(cl);local def=saved and saved.t or {}
  local v=modelField(npc.Model) or modelField(npc.Models) or modelField(def.Model) or modelField(def.Models)
  if v then return v end
 end
end
local function npcIcon(row)
 local classes={row.class};if type(row.data.originalClasses)=="table" then for c in pairs(row.data.originalClasses)do if type(c)=="string"then classes[#classes+1]=c end end end
 for _,c in ipairs(classes)do for _,ext in ipairs({".png",".jpg"})do
  local path="entities/"..c..ext;local m=Material(path,"smooth")
  if m and not m:IsError()then return m,path end
 end end
end
local function simplePose(ent)
 for _,nm in ipairs({"idle","idle01","idle_all","stand","idle_unarmed","walk","run"})do
  local seq=ent:LookupSequence(nm)
  if type(seq)=="number" and seq>=0 then ent:ResetSequence(seq);return true end
 end
 return false
end
-- This portrait is unusually narrow. DModelPanel's Start3D FOV is horizontal;
-- its vertical tangent scales by the actual viewport height / width.
-- Fit the rotating local bounds as a cylinder, not a sphere or max-axis cube.
-- Each frustum-plane support calculation includes perspective depth, so all
-- yaw angles fit without zoom pumping or chopping off a long model.
local fishyFitDirection=Vector(.78,.57,.13):GetNormalized()
local fishyFitFOV=35
local fishyFitMargin=.94
local function fishyBounds(ent)
 local mn,mx=ent:GetRenderBounds()
 if not mn or not mx or (mx-mn):Length()<.1 then mn,mx=ent:OBBMins(),ent:OBBMaxs()end
 if not mn or not mx or (mx-mn):Length()<.1 then return nil end
 return mn,mx
end
local function fishyFit(panel,ent)
 local w,h=panel:GetWide(),panel:GetTall()
 if w<=1 or h<=1 then return false end
 local mn,mx=fishyBounds(ent)
 if not mn or not mx then return false end
 -- Retain any expanded render extents encountered in the selected animation.
 -- Do not let a later, smaller pose pull the camera inward and clip its next frame.
 local old=panel._fishyFitBounds
 if old then
  mn=Vector(math.min(mn.x,old[1].x),math.min(mn.y,old[1].y),math.min(mn.z,old[1].z))
  mx=Vector(math.max(mx.x,old[2].x),math.max(mx.y,old[2].y),math.max(mx.z,old[2].z))
 end
 panel._fishyFitBounds={mn,mx}
 local half=(mx-mn)*.5
 local radius=math.max(.05,math.sqrt(half.x*half.x+half.y*half.y))
 local height=math.max(.05,half.z)
 local center=ent:LocalToWorld((mx+mn)*.5)
 local dir=fishyFitDirection
 local ang=(-dir):Angle();local right,up=ang:Right(),ang:Up()
 local tx=math.tan(math.rad(fishyFitFOV*.5))*fishyFitMargin
 local ty=tx*h/w
 local function support(v)
  return radius*math.sqrt(v.x*v.x+v.y*v.y)+height*math.abs(v.z)
 end
 local depth=support(dir)
 local dist=math.max(support(dir+right/tx),support(dir-right/tx),support(dir+up/ty),support(dir-up/ty),depth+6)
 panel:SetFOV(fishyFitFOV);panel:SetLookAt(center);panel:SetCamPos(center+dir*dist)
 panel.FarZ=math.max(4096,dist+depth+128)
 return true
end
local function previewModel(panel,row,kind)
 if not IsValid(panel) then return false end
 if NetricsaNPCWeaponPreview then pcall(NetricsaNPCWeaponPreview.Clear,panel)end
 if NetricsaPreviewPose then NetricsaPreviewPose.ClearPanel(panel) end
 panel:SetVisible(false)
 local d=row.data or {};local mdl=J.ResolveModel(row,kind)
 if not mdl then return false end
 local ok=pcall(panel.SetModel,panel,mdl)
 local ent=ok and panel:GetEntity()
 if not IsValid(ent) or (ent.GetModel and (ent:GetModel() or ""):lower()=="models/error.mdl")then return false end
 panel._fishyYaw=0;panel._fishyTime=RealTime()
 panel._fishyFitBounds=nil
 ent:SetAngles(Angle(0,0,0))
 -- Keep the card visible if an unusual model cannot supply valid extents.
 local cameraOK,fitted=pcall(fishyFit,panel,ent)
 if (not cameraOK or not fitted) and NetricsaUtils and NetricsaUtils.FitModel then pcall(NetricsaUtils.FitModel,ent,panel)end
 panel:SetVisible(true)
 pcall(function()ent:SetSkin(tonumber(d.skin) or 0)end)
 if type(d.bodygroups)=="table" then for i,v in ipairs(d.bodygroups)do if type(v)=="number" and i-1<ent:GetNumBodyGroups() then pcall(ent.SetBodygroup,ent,i-1,v) end end end
 if type(d.material)=="string" and d.material~="" then pcall(ent.SetMaterial,ent,d.material)end
 if type(d.color)=="table" and d.color.r then pcall(ent.SetColor,ent,Color(d.color.r,d.color.g,d.color.b,d.color.a or 255))end
 local poseOK=true
 if kind=="enemies" then
  local success,result=false,false
  if NetricsaPreviewPose and NetricsaPreviewPose.ApplyPanel then success,result=pcall(NetricsaPreviewPose.ApplyPanel,panel,ent,row.class,.23)end
  if success then poseOK=result
  else local valid,posed=pcall(simplePose,ent);poseOK=valid and posed end
  if not poseOK then
   -- Keep shared icon fallback for unsupported animation, or use the real spawn icon.
   local icon,path=npcIcon(row)
   if icon then return false,icon,path end
   if not success then panel:SetVisible(false);return false end
  end
 else pcall(simplePose,ent) end
 if kind=="enemies" and poseOK and NetricsaNPCWeaponPreview then pcall(NetricsaNPCWeaponPreview.Refresh,panel,ent,row.class)end
 -- Refit after selecting the real preview pose and applying model settings.
 panel._fishyFitBounds=nil;pcall(fishyFit,panel,ent)
 return true
end
local function stats()
 return string.format("%s: %d\n\n%s: %d / %d\n\n%s: %d / %d\n\n%s: %s",L("ui","score"),NetricsaData.GetTotalScore() or 0,L("ui","kills"),stats_kills or 0,stats_maxEnemies or math.max(stats_totalEnemies or 0,stats_kills or 0),L("ui","secrets"),stats_secrets or 0,stats_secrets_total or 0,L("ui","game_time"),string.ToMinutesSeconds(math.max(0,stats_startTime and CurTime()-stats_startTime or 0)))
end
function J.BuildTab(content,tab)
 local kind;for _,k in ipairs(keys)do if tab==L("tabs",k)then kind=k;break end end
 if not kind then return false end
 local w,h=content:GetWide(),content:GetTall();local s=math.min(w/1650,h/670)
 local gap=math.max(6,math.floor(18*s));local lw=math.floor(w*.215)
 local isOverview=kind=="tactical" or kind=="statistics";if isOverview then lw=0 end
 local profileX=lw>0 and lw+gap or 0
 local profileW=w-profileX
 local pw=math.floor(profileW*.30)
 local rx=pw+gap;local rw=profileW-rx
 local palette=J.Palette(kind);local paper,ink=palette[1],palette[2]
 content._fishyKind=kind;content._fishyBackdrop=palette[3]
 content._fishyNext=nil;content._fishyPrev=nil;content._fishyList=nil;content._fishySearch=nil
 local listbox=vgui.Create("DPanel",content);listbox:SetPos(0,0);listbox:SetSize(lw,h);listbox:SetVisible(not isOverview)
 listbox.Paint=function(self,a,b)panelBox(a,b,deep)end
 local profile=vgui.Create("DPanel",content);profile:SetPos(profileX,0);profile:SetSize(profileW,h)
 profile.Paint=function(self,a,b)panelBox(a,b,paper)end
 local left=vgui.Create("DPanel",profile);left:SetPos(0,0);left:SetSize(pw,h);left.Paint=function()end
 local article=vgui.Create("DPanel",profile);article:SetPos(rx,0);article:SetSize(rw,h);article.Paint=function()end
 local pad=math.max(8,math.floor(23*s));local head=math.max(44,math.floor(h*.19))
 local title=label(article,"","SomeoneFishyTitle",pad,pad,rw-pad*2,head-pad,ink,7);title:SetWrap(true)
 local rule=vgui.Create("DPanel",article);rule:SetPos(pad,head);rule:SetSize(rw-pad*2,1);rule.Paint=function(self,a,b)surface.SetDrawColor(ink.r,ink.g,ink.b,85);surface.DrawRect(0,0,a,b)end
 local bodyY=head+pad
 local footH=math.max(28,math.floor(40*s))
 local body=rich(article,pad,bodyY,rw-pad*2,h-bodyY-pad-footH-5,"SomeoneFishyBody");body._fishyInk=ink
 local tops={ru="Вверх",en="Back to top",fr="Haut de page",de="Nach oben"}
 button(article,tops[CurrentLang] or tops.en,pad,h-pad-footH,math.min(rw-pad*2,math.max(110,150*s)),footH,function()body:GotoTextStart()end,nil,"SomeoneFishySmall")
 label(listbox,tr(4),"SomeoneFishyHeading",pad,5,math.max(0,lw-pad*2),math.max(24,h*.065),white,4)
 if isOverview then
  title:SetText(tab)
  body:SetText(kind=="statistics" and stats() or NetricsaData.LoadDescription("infonetricsa") or "")
  left.Paint=function(self,a,b)fit(mat(kind=="tactical" and "inertan_icon" or "logo"),a*.08,b*.12,a*.84,b*.64);draw.SimpleText("Piscemalia","SomeoneFishyHeading",a/2,b*.79,ink,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)end
  if kind=="statistics" then RunConsoleCommand("netricsa_check");body.Think=function(self)if (self._tick or 0)<RealTime()then self._tick=RealTime()+1;local t=stats();if self._last~=t then self._last=t;self:SetText(t)end end end end
  return true
 end
 local entries=J.Rows(kind)
 local search=vgui.Create("DTextEntry",listbox);search:SetPos(pad*.6,h*.079);search:SetSize(lw-pad*1.2,math.max(24,h*.055));search:SetFont("SomeoneFishySmall");search:SetPlaceholderText(tr(11))
 local list=vgui.Create("DScrollPanel",listbox);list:SetPos(pad*.4,h*.15);list:SetSize(lw-pad*.8,h*.82);scrollStyle(list);content._fishyList=list
 content._fishySearch=search
 local portrait=vgui.Create("DPanel",left);portrait:SetPos(pad,pad);portrait:SetSize(math.max(1,pw-pad*2),math.max(1,h-pad*2))
 portrait.Paint=function(self,a,b)
  -- Azure's actual Wiki section: solid coloured page, clearly pale picture card.
  local pale=Color(math.floor(paper.r+(255-paper.r)*.79),math.floor(paper.g+(255-paper.g)*.79),math.floor(paper.b+(255-paper.b)*.79))
  draw.RoundedBox(math.max(10,math.floor(27*s)),0,0,a,b,pale)
  local circle=math.min(a*.77,b*.32)
  local c=Color(paper.r,paper.g,paper.b,100)
  draw.RoundedBox(circle*.5,a*.16,b*.08,circle,circle,c)
  draw.RoundedBox(circle*.5,a*.05,b*.36,circle,circle,c)
  draw.RoundedBox(circle*.5,a*.18,b*.65,circle,circle,c)
  local dots=Color(ink.r,ink.g,ink.b,32);local ds=math.max(2,math.floor(3*s));local step=math.max(7,math.floor(11*s))
  for i=0,5 do for j=0,4 do local x=a*.56+i*step;local y=b*.12+j*step;if x<a-ds-4 then draw.RoundedBox(ds/2,x,y,ds,ds,dots)end end end
  if self.previewPath and self.preview and not self.preview:IsError() then if self.iconFallback then fit(self.preview,8,8,a-16,b-16) else NetricsaStaticFrame.Draw(self.previewPath,self.preview,8,8,a-16,b-16) end
  elseif not IsValid(self.model) or not self.model:IsVisible() then draw.SimpleText(tr(9),"SomeoneFishySmall",a/2,b/2,ink,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER) end
 end
 local model=vgui.Create("DModelPanel",portrait);model:SetPos(7,7);model:SetSize(math.max(1,pw-pad*2-14),math.max(1,h-pad*2-14));model:SetVisible(false);portrait.model=model
 model.LayoutEntity=function(self,ent)
  local now=RealTime();local dt=math.Clamp(now-(self._fishyTime or now),0,.1);self._fishyTime=now
  if self._fishyDragging then
   local x=input.GetCursorPos();self._fishyYaw=(self._fishyYaw or 0)+(x-self._fishyMouse)*.7;self._fishyMouse=x
  else
   local auto=GetConVar("netricsa_auto_rotate")
   if auto and auto:GetBool() then self._fishyYaw=(self._fishyYaw or 0)+dt*30 end
  end
  ent:SetAngles(Angle(0,self._fishyYaw or 0,0))
  if not (NetricsaClassic and NetricsaClassic.AnimationEnabled and not NetricsaClassic.AnimationEnabled())then NetricsaUIPause.Animate(self) end
  -- DModelPanel calls LayoutEntity before Start3D, so this also handles resize
  -- and rotated, off-origin models within the very same frame.
  pcall(fishyFit,self,ent)
 end
 model.OnMousePressed=function(self,key)
  if key~=MOUSE_LEFT then return end
  self._fishyDragging=true;self._fishyMouse=input.GetCursorPos();self:MouseCapture(true);self:SetCursor("sizeall")
 end
 model.OnMouseReleased=function(self,key)
  if key~=MOUSE_LEFT then return end
  self._fishyDragging=false;self:MouseCapture(false);self:SetCursor("arrow")
 end
 if NetricsaNPCWeaponPreview then NetricsaNPCWeaponPreview.Install(model) end
 local statusKey=kind=="strategic" and "maps" or kind;local status=NetricsaData.READ_STATUS;status[statusKey]=status[statusKey] or {};local current,selected=1,nil
 local buttons={}
 local function select(i,clicked)
  if #entries==0 then title:SetText(tr(8));body:SetText("");return end
  i=(i-1)%#entries+1;current=i;local row=entries[i];selected=row.class
  local field=({enemies="CurrentEnemy",weapons="CurrentWeapon",strategic="CurrentMap",fractions="CurrentFaction",planets="CurrentPlanet"})[kind];if field then content[field]=row.class end
  if NetricsaClassic and NetricsaClassic.Record then NetricsaClassic.Record(kind,row.class)end
  if not status[statusKey][row.class]then status[statusKey][row.class]=true;NetricsaData.SaveProgress()end
  local p=J.Palette(kind,row.class)
  paper,ink=p[1],p[2];content._fishyBackdrop=p[3]
  title:SetText(row.name);title:SetTextColor(ink);body._fishyInk=ink
  if body.SetFGColor then body:SetFGColor(ink) end
  local fields,prose=J.Split(NetricsaData.LoadDescription(row.class) or "",kind)
  body:SetText(fields~="" and (fields.."\n\n"..prose) or prose);body:GotoTextStart()
  portrait.preview=nil;portrait.previewPath=nil;portrait.iconFallback=false
  if kind=="enemies" or kind=="weapons" then
   local ok,icon,path=previewModel(model,row,kind)
   if not ok then
    model:SetVisible(false)
    if kind=="enemies" and not icon then icon,path=npcIcon(row) end
    portrait.preview=icon;portrait.previewPath=path;portrait.iconFallback=icon~=nil
   end
  else
   model:SetVisible(false)
   local path=kind=="strategic" and "levels/"..row.class..".png" or kind=="planets" and NetricsaPlanetFrame.Path(row.class) or "ssfractions/"..row.class..".png"
   if path then portrait.previewPath=path;portrait.preview=Material(path,"smooth")end
  end
  if clicked then snd()end
 end
 for i,row in ipairs(entries)do
  local b=vgui.Create("DButton",list);list:AddItem(b);b:Dock(TOP);b:DockMargin(2,1,2,2);b:SetTall(math.max(28,math.floor(h*.057)));b:SetText("");buttons[i]=b
  local l=label(b,row.name,"SomeoneFishySmall",8,0,1,1,gray,4)
  b.Paint=function(self,a,c)
   if selected==row.class or self:IsHovered()then local t=navColors[kind] or navColors.enemies;local b=t[1];draw.RoundedBox(5,0,0,a,c,selected==row.class and Color(math.floor((b.r+255)*.5),math.floor((b.g+255)*.5),math.floor((b.b+255)*.5)) or Color(243,242,236))end
   if selected==row.class then draw.RoundedBox(2,0,3,3,c-6,(navColors[kind] or navColors.enemies)[2])end
   l:SetSize(a-20,c);if not status[statusKey][row.class]then draw.SimpleText("•","SomeoneFishyHeading",a-7,c/2,pink,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)end
  end
  b.DoClick=function()select(i,true)end
 end
 local wanted=NetricsaClassic and NetricsaClassic.Take and NetricsaClassic.Take(kind)
 if not wanted and kind=="strategic"then wanted=game.GetMap()end
 local first=1;for i,row in ipairs(entries)do if row.class==wanted then first=i;break end end
 local function cycle(step)
  if #entries==0 then return end
  for offset=1,#entries do local i=(current-1+step*offset)%#entries+1;if IsValid(buttons[i]) and buttons[i]:IsVisible()then select(i,true);list:ScrollToChild(buttons[i]);return end end
 end
 local function fold(v)
  v=string.lower(tostring(v or ""))
  local upper="АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯ";local lower="абвгдеёжзийклмнопрстуфхцчшщъыьэюя"
  for i=1,#upper,2 do v=v:gsub(upper:sub(i,i+1),lower:sub(i,i+1))end
  return v
 end
 search.OnValueChange=function(self,value)
  local q=fold(value);local firstVisible
  for i,row in ipairs(entries)do
   local show=q=="" or fold(row.name):find(q,1,true)~=nil or fold(row.class):find(q,1,true)~=nil
   buttons[i]:SetVisible(show);if show and not firstVisible then firstVisible=i end
  end
  list:InvalidateLayout(true);list:GetVBar():SetScroll(0)
  if not firstVisible then
   selected=nil;title:SetText(tr(8));body:SetText("");model:SetVisible(false);portrait.preview=nil;portrait.previewPath=nil
  elseif not selected or (not buttons[current] or not buttons[current]:IsVisible())then select(firstVisible,false)end
 end
 search:SetUpdateOnType(true)
 select(first,false);content._fishyNext=function()cycle(1)end;content._fishyPrev=function()cycle(-1)end
 return true
end
function J.BuildFrame(frame,change)
 hook.Remove("Think","NetricsaHotkeys")
 local w,h=frame:GetWide(),frame:GetTall();fonts(h);local head=math.floor(h*.18);local footer=math.max(36,math.floor(h*.06));local side=math.floor(w*.024)
 frame:SetDeleteOnClose(true);frame:SetCursor("arrow")
 local content=vgui.Create("DPanel",frame);content:SetPos(side,head+side*.55);content:SetSize(w-side*2,h-head-footer-side*.8);content.Paint=function()end
 local nw=(w-2*side)/#keys;local navY=head*.67;local navH=head*.30
 frame.Paint=function(self,a,b)
  surface.SetDrawColor(slate);surface.DrawRect(0,0,a,b)
  tex(mat(content._fishyBackdrop or "background"),0,0,a,b)
  if content._fishyBackdrop~="background_behind" then surface.SetDrawColor(22,42,90,42);surface.DrawRect(0,0,a,b)end
  local logoW=math.min(a*.42,head*3.1)
  fit(mat("logo"),(a-logoW)/2,4,logoW,head*.65)
  draw.RoundedBox(9,side,b-footer+1,a-side*2,footer-2,Color(227,232,248,245))
  draw.SimpleText(tr(10),"SomeoneFishySmall",a/2,b-footer/2,Color(45,18,63),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
 end
 for i,k in ipairs(keys)do
  local tab=L("tabs",k);button(frame,tab,side+(i-1)*nw,navY,nw,navH,function()NetricsaTabs.SwitchTab(tab)end,function()return _G.NetricsaCurrentTab==tab end,nil,navColors[k])
 end
 local function options(which)local m=DermaMenu();if which=="style"then for name in SortedPairs(STYLES)do m:AddOption(name,function()change("style",name)end)end else for _,code in ipairs({"en","ru","fr","de"})do m:AddOption(code:upper(),function()change("language",code)end)end end;m:Open()end
 local fw=math.max(62,w*.09);local fg=math.max(4,math.floor(w*.0025))
 local tones={style={Color(202,196,233),Color(29,36,67)},language={Color(148,246,202),Color(6,50,41)},prev={Color(206,249,255),Color(54,73,103)},exit={Color(255,216,160),Color(87,34,34)}}
 button(frame,tr(5),side,h-footer,fw-fg,footer,function()options("style")end,nil,nil,tones.style)
 button(frame,tr(6),side+fw,h-footer,fw-fg,footer,function()options("language")end,nil,nil,tones.language)
 button(frame,"<",side+fw*2,h-footer,fw*.60-fg,footer,function()if content._fishyPrev then content._fishyPrev()end end,nil,nil,tones.prev)
 button(frame,">",w-side-fw*1.6,h-footer,fw*.60-fg,footer,function()if content._fishyNext then content._fishyNext()end end,nil,nil,tones.prev)
 button(frame,tr(7),w-side-fw,h-footer,fw,footer,function()frame:Close()end,nil,nil,tones.exit)
 local native=frame.Close;frame._codexNativeClose=true
 frame.Close=function(self)if not self._fishyClosed then self._fishyClosed=true;hook.Run("OnNetricsaClosed")end;native(self)end
 local pressed={};NetricsaUIPause.AddThink("NetricsaSomeoneFishyKeys",function()
  if not IsValid(frame) or not frame:IsVisible() or not J.IsActive()then hook.Remove("Think","NetricsaSomeoneFishyKeys");hook.Remove("DrawOverlay","NetricsaSomeoneFishyKeys");return end
  local function key(k,fn)local down=input.IsKeyDown(k);if down and not pressed[k] and not gui.IsGameUIVisible() and not gui.IsConsoleVisible()then fn()end;pressed[k]=down end
  key(KEY_F2,function()NetricsaTabs.SwitchTab(L("tabs","statistics"))end)
  key(KEY_F3,function()if content._fishyNext then content._fishyNext()end end)
  key(KEY_LEFT,function()if not (IsValid(content._fishySearch) and content._fishySearch:HasFocus()) and content._fishyPrev then content._fishyPrev()end end)
  key(KEY_RIGHT,function()if not (IsValid(content._fishySearch) and content._fishySearch:HasFocus()) and content._fishyNext then content._fishyNext()end end)
  key(KEY_ESCAPE,function()frame:Close()end)
 end)
 return content
end

