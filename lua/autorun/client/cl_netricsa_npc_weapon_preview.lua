-- NETRICSA: display the NPC's evidenced standard/observed world-model accessory.
-- Client preview only: never instantiate a SWEP, run its callbacks or mutate a world NPC.
if SERVER then return end
NetricsaNPCWeaponPreview={}
local P=NetricsaNPCWeaponPreview
local function path(s)return type(s)=="string" and string.lower(s) or ""end
local function validModel(s)
 return type(s)=="string" and string.match(path(s),"^models/.+%.mdl$") and path(s)~="models/error.mdl" and util.IsValidModel(s)
end
local function weaponClass(s)return type(s)=="string" and string.match(s,"^[%w_]+$") and s~="" and s~="none" and s~="0"end
local function npcDef(class)
 local s=scripted_ents.GetStored(class);return s and s.t or {}
end
local function weaponDef(class)
 local s=weapons.GetStored(class)
 -- Registered copied fields only; no SWEP callback is invoked.
 if weapons.Get then return weapons.Get(class) or s or {} end
 return s or {}
end
local function noWeapon(def)
 return def.Weapon_Disabled==true or def.RF2Civilian==true or def.RF2Machine==true
end
local function noWorldModel(def)
 return def.ShowWorldModel==false or def.DrawWorldModel==false or def.WorldModel_NoDraw==true or def.WorldModelHidden==true
end
local function equipment(entry)
 for k,v in pairs(entry and type(entry.KeyValues)=="table" and entry.KeyValues or {})do if path(k)=="additionalequipment" then return v end end
end
local function pool(entry)
 local out={};local count=0;local empty=false
 for _,v in pairs(entry and type(entry.Weapons)=="table" and entry.Weapons or {})do
  if weaponClass(v) and not out[v] then count=count+1;out[v]=true elseif v=="" or v=="0" or v=="none" then empty=true end
 end
 return out,count,empty
end
local function modelMatches(def,mdl)
 if type(def.Model)=="string" then return path(def.Model)==path(mdl) end
 if type(def.Model)=="table" then for _,m in pairs(def.Model)do if path(m)==path(mdl) then return true end end return false end
 return true
end
local function entryFor(class,mdl)
 local entries=list.Get("NPC") or {};local exact=entries[class]
 if exact and (not exact.Class or exact.Class==class) then return exact end
 local match
 for _,entry in pairs(entries)do
  if entry.Class==class and type(entry.Model)=="string" and path(entry.Model)==path(mdl) then
   if match then return nil end
   match=entry
  end
 end
 return match
end
local function observed(class,mdl,allowed,restrict)
 local found
 for _,n in ipairs(ents.FindByClass(class))do
  if IsValid(n) and not n:IsPlayer() and path(n:GetModel())==path(mdl) and type(n.GetActiveWeapon)=="function" and not n.Weapon_Disabled and not n.RF2Civilian then
   local w=n:GetActiveWeapon()
   if IsValid(w) and type(w.GetOwner)=="function" and w:GetOwner()==n and not w:GetNoDraw() and (type(w.GetDrawWorldModel)~="function" or w:GetDrawWorldModel()) then
    local c=w:GetClass();local m=w:GetModel()
    if weaponClass(c) and (not restrict or allowed[c]) and validModel(m) and not noWorldModel(weaponDef(c)) then
     local s=w.GetSkin and w:GetSkin() or 0
     -- Conflicting observed loadouts/skins are not one default; don't guess.
     if found and (found.class~=c or path(found.model)~=path(m) or found.skin~=s) then return nil end
     found={class=c,model=m,skin=s,source="observed"}
    end
   end
  end
 end
 return found
end
local function stockModel(class)
 -- The installed Source weapon scripts call the world model "playermodel".
 -- Read only this presentation field for the already-evidenced class.
 for _,dir in ipairs({"scripts/weapons/","scripts/"})do
  local raw=file.Read(dir..class..".txt","GAME")
  if type(raw)=="string" then local low=string.lower(raw)
   local s=string.match(low,'"worldmodel"%s*"([^"\r\n]+)"') or string.match(low,'"playermodel"%s*"([^"\r\n]+)"')
   if validModel(s) then return s end
  end
 end
end
local function knownWorld(class,def)
 if noWorldModel(def) or def.WorldModel=="" then return nil end
 if validModel(def.WorldModel) then return def.WorldModel end
 local stock=stockModel(class);if stock then return stock end
 local saved=NetricsaData and NetricsaData.WEAPONS and NetricsaData.WEAPONS[class]
 if saved and validModel(saved.mdl) and (path(saved.mdl)~="models/weapons/w_pistol.mdl" or class=="weapon_pistol") then return saved.mdl end
end
function P.Resolve(class,mdl)
 if type(class)~="string" or class=="" or not validModel(mdl) then return nil end
 local def=npcDef(class);if noWeapon(def) then return nil end
 local entry=entryFor(class,mdl);local options,n,empty=pool(entry);local eq=equipment(entry)
 if eq=="" or eq=="none" or eq=="0" then return nil end
 local default,source
 -- RF2 explicitly assigns RF2Weapon during character registration. Don't
 -- show the base default on a different native alternate-pose model.
 if weaponClass(def.RF2Weapon) and modelMatches(def,mdl) and (n==0 or options[def.RF2Weapon]) then default=def.RF2Weapon;source="registered RF2 default"
 elseif weaponClass(eq) then default=eq;source="registered equipment"
 elseif n==1 and not empty and (not entry.Model or path(entry.Model)==path(mdl)) then for k in pairs(options)do default=k end;source="single registered weapon" end
 if n==0 and empty and not default then return nil end
 local obs=observed(class,mdl,options,n>0)
 if default then
  local wdef=weaponDef(default);local m=knownWorld(default,wdef)
  if obs and obs.class==default then m=obs.model end
  if validModel(m) and not noWorldModel(wdef) then return {class=default,model=m,skin=obs and obs.class==default and obs.skin or 0,source=source,def=wdef} end
  -- A deterministic default missing a model should not be replaced by an unrelated gun.
  return nil
 end
 -- Multiple registered weapons are randomized by GMod. Only a consistent
 -- actually held weapon on this class+model is evidence, never first-listed.
 if obs then obs.def=weaponDef(obs.class);return obs end
end
local function emptySubmodel(s)
 s=path(s);return s=="" or s=="blank" or s=="none" or s=="empty" or s=="no_weapon" or s=="noweapon"
end
function P.HasBuiltIn(ent)
 for _,g in ipairs(ent:GetBodyGroups() or {})do
  local n=path(g.name);local weaponGroup=string.find(n,"weapon",1,true) or string.match(n,"^gun[%s_%d]*$") or string.match(n,"^rifle[%s_%d]*$") or string.match(n,"^pistol[%s_%d]*$") or string.match(n,"^shotgun[%s_%d]*$")
  if weaponGroup then
   local v=ent:GetBodygroup(g.id);local sub=g.submodels
   if type(sub)~="table" then return true end
   -- If the indexing is not explicit, do not assume an ambiguous active group is blank.
   local item=sub[0]~=nil and sub[v] or sub[v+1]
   if type(item)~="string" or not emptySubmodel(item) then return true end
  end
 end
 return false
end
local handBones={"ValveBiped.Bip01_R_Hand","Bip01 R Hand","Bip01_R_Hand","Hand_R","hand_r"}
local function attachment(ent,name)
 local id=ent:LookupAttachment(name);if type(id)=="number" and id>0 then return ent:GetAttachment(id) end
end
local function choosePlacement(ent,child,w)
 if string.StartWith(w.class,"weapon_rf2_") and string.StartWith(path(ent:GetModel()),"models/rf2bm/") then
  if attachment(ent,"anim_attachment_RH") then return {kind="rf2"} end
  return nil
 end
 local d=w.def or {}
 if d.WorldModel_UseCustomPosition==true then
  local base=weapons.GetStored("weapon_vj_base")
  -- VJ's standard metadata calculation is pure. An arbitrary addon override
  -- may require a real SWEP/owner: never invoke it in the codex.
  if not d.GetWeaponCustomPosition or (base and d.GetWeaponCustomPosition==base.GetWeaponCustomPosition) then
   local bone=d.WorldModel_CustomPositionBone or "ValveBiped.Bip01_R_Hand";local o=d.WorldModel_CustomPositionOrigin;local a=d.WorldModel_CustomPositionAngle
   if ent:LookupBone(bone)~=nil and isvector(o) and isvector(a) then return {kind="offset",bone=bone,origin=o,angles=a} end
  end
  return nil
 end
 for _,name in ipairs(handBones)do
  if ent:LookupBone(name)~=nil and child:LookupBone(name)~=nil then return {kind="merge",bone=name} end
 end
 -- Unknown custom rig/grip/world origin: leave the card unaltered rather
 -- than displaying a floating or backwards model.
end
function P.Clear(panel)
 local child=panel._netricsaWeaponChild
 if IsValid(child) then child:Remove() end
 panel._netricsaWeaponChild=nil;panel._netricsaWeaponOwner=nil;panel._netricsaWeaponPlacement=nil
end
function P.Refresh(panel,ent,class)
 P.Clear(panel)
 if not IsValid(ent) or P.HasBuiltIn(ent) then return false end
 local w=P.Resolve(class,ent:GetModel());if not w then return false end
 local child=ClientsideModel(w.model,RENDERGROUP_OTHER);if not IsValid(child) then return false end
 child:SetNoDraw(true);child:SetSkin(math.Clamp(w.skin or 0,0,math.max(0,child:SkinCount()-1)));child:SetIK(false)
 ent:SetupBones();child:SetupBones();local place=choosePlacement(ent,child,w)
 if not place then child:Remove();return false end
 if place.kind=="merge" then child:SetParent(ent);child:SetLocalPos(Vector());child:SetLocalAngles(Angle());child:AddEffects(EF_BONEMERGE) end
 panel._netricsaWeaponChild=child;panel._netricsaWeaponOwner=ent;panel._netricsaWeaponPlacement=place;return true
end
function P.Draw(panel,ent)
 local w=panel._netricsaWeaponChild;local place=panel._netricsaWeaponPlacement
 if not IsValid(w) or not IsValid(ent) or not place or panel._netricsaWeaponOwner~=ent then P.Clear(panel);return end
 if place.kind=="merge" then
  if w:GetParent()~=ent then w:SetParent(ent);w:SetLocalPos(Vector());w:SetLocalAngles(Angle()) end
 else
  local pos,ang;local scale=ent:GetModelScale() or 1
  if place.kind=="rf2" then local at=attachment(ent,"anim_attachment_RH");if not at then return end;pos,ang=at.Pos,at.Ang
  else
   local bone=ent:LookupBone(place.bone);if bone==nil then return end;local matrix=ent:GetBoneMatrix(bone);if not matrix then return end
   pos,ang=matrix:GetTranslation(),matrix:GetAngles();ang=Angle(ang.p,ang.y,ang.r)
   -- Same rotation and offset order as the VJ base's custom world model, scaled to the card model.
   ang:RotateAroundAxis(ang:Right(),place.angles.x);ang:RotateAroundAxis(ang:Up(),place.angles.y);ang:RotateAroundAxis(ang:Forward(),place.angles.z)
   pos=pos+scale*(place.origin.x*ang:Right()+place.origin.y*ang:Forward()+place.origin.z*ang:Up())
  end
  if not pos or not ang then return end
  if w:GetModelScale()~=scale then w:SetModelScale(scale,0) end;w:SetPos(pos);w:SetAngles(ang)
 end
 w:SetupBones();w:DrawModel()
end
function P.Install(panel)
 if panel._netricsaWeaponInstalled then return end;panel._netricsaWeaponInstalled=true
 local oldSet=panel.SetModel;panel.SetModel=function(self,...)P.Clear(self);return oldSet(self,...)end
 local oldSetEnt=panel.SetEntity;panel.SetEntity=function(self,ent,...)if self:GetEntity()~=ent then P.Clear(self) end;return oldSetEnt(self,ent,...)end
 local oldRemove=panel.OnRemove;panel.OnRemove=function(self,...)P.Clear(self);if oldRemove then return oldRemove(self,...)end end
 local oldPost=panel.PostDrawModel;panel.PostDrawModel=function(self,ent,...)
  -- DModelPanel calls this only after a successful PreDrawModel. Draw before
  -- the BFE post-render reset so shutter/blend/lighting are preserved.
  local ok,err=pcall(P.Draw,self,ent);if not ok then P.Clear(self);if not self._netricsaWeaponError then self._netricsaWeaponError=true;ErrorNoHalt("[NETRICSA NPC preview] "..tostring(err).."\n")end end
  if oldPost then return oldPost(self,ent,...)end
 end
end
