-- Shared NPC preview animation resolver. Client models only.
NetricsaPreviewPose = NetricsaPreviewPose or {}
local P=NetricsaPreviewPose
P.cache={}
local function call(e,key,...)
 local fn=e[key]
 if type(fn)~="function" then return nil end
 local ok,a=pcall(fn,e,...)
 if ok then return a end
end
local function norm(s)
 return type(s)=="string" and string.lower(s):gsub("[%s%-%.]+","_") or ""
end
local function blocked(s)
 s=norm(s)
 if s=="" then return false end
 local compact=s:gsub("[^%w]","")
 return compact=="ref" or compact=="reference" or compact=="defaultpose" or compact=="bind" or compact=="pose"
  or compact:find("posebreaker",1,true)~=nil or compact:find("referencepose",1,true)~=nil or compact:find("bindpose",1,true)~=nil
  or compact:find("tpose",1,true)~=nil or compact:find("apose",1,true)~=nil
  or compact:find("ragdoll",1,true)~=nil or compact:find("meltfly",1,true)~=nil
  or s:find("^ref_")~=nil or s:find("^refpose")~=nil
end
-- Flight, jumps and landings can be mis-labelled falling sequences, especially HECU.
-- Never treat them as normal locomotion in the automatic animation picker.
local function airborne(s)
 s=norm(s)
 if s=="" then return false end
 local air={"fly","flying","flight","glide","fall","falling","freefall","jump","airborne","inair","takeoff","landing","parachute","rappel","hover"}
 for token in s:gmatch("[^_]+")do
  for _,word in ipairs(air)do
   if token:sub(1,#word)==word then return true end
  end
  if token=="land" or token=="air" then return true end
 end
 return false
end
local function airborneActivity(ent,id)
 local act=call(ent,"GetSequenceActivity",id)
 if type(act)~="number" or act<0 then return false end
 for _,name in ipairs({"ACT_FLY","ACT_GLIDE","ACT_HOVER","ACT_FALL","ACT_JUMP","ACT_LAND"})do
  if type(_G[name])=="number" and act==_G[name] then return true end
 end
 return false
end
local function badAuto(s)
 s=norm(s)
 return blocked(s) or airborne(s) or s:find("death",1,true) or s:find("^die") or s:find("_die") or s:find("^dead") or s:find("_dead")
  or s:find("attack",1,true) or s:find("shoot",1,true) or (s:find("fire",1,true) and not s:find("idle",1,true))
  or s:find("flinch",1,true) or s:find("hurt",1,true) or s:find("reload",1,true)
  or s:find("rappel",1,true) or s:find("transition",1,true) or s:find("spawn",1,true)
  or s:find("layer",1,true) or s:find("gesture",1,true) or s:find("additive",1,true)
  or s:find("idle_to",1,true) or s:find("to_idle",1,true) or s:find("turn",1,true)
end
local preferred={"idle","idle01","idle1","idle_01","idle_all","idle_all_01","idle_all_02","idle_unarmed","idle_stand","stand_idle","idle_relaxed","idle_passive","idle_neutral","stand","stand01","stand_all","idle_loop","idlecomputer","idle_patrol","idle_all_scared"}
local moving={"swim","swim_all","swimming","walk","walk_all","walk1","walk_new","walk_unarmed","walkforward","walk_forward","run","run_all","run_all_01","run_passive","run1","run01","run_forward","sprint","crawl","scuttle","slither","trot","move","locomotion"}
local boneAliases={
 lu={"ValveBiped.Bip01_L_UpperArm","Bip01 L UpperArm","Bip01_L_UpperArm","L_UpperArm","upperarm_l","LeftArm","mixamorig:LeftArm","Arm_L"},
 lf={"ValveBiped.Bip01_L_Forearm","Bip01 L Forearm","Bip01_L_Forearm","L_Forearm","lowerarm_l","forearm_l","LeftForeArm","mixamorig:LeftForeArm","ForeArm_L"},
 lh={"ValveBiped.Bip01_L_Hand","Bip01 L Hand","Bip01_L_Hand","L_Hand","hand_l","LeftHand","mixamorig:LeftHand"},
 ru={"ValveBiped.Bip01_R_UpperArm","Bip01 R UpperArm","Bip01_R_UpperArm","R_UpperArm","upperarm_r","RightArm","mixamorig:RightArm","Arm_R"},
 rf={"ValveBiped.Bip01_R_Forearm","Bip01 R Forearm","Bip01_R_Forearm","R_Forearm","lowerarm_r","forearm_r","RightForeArm","mixamorig:RightForeArm","ForeArm_R"},
 rh={"ValveBiped.Bip01_R_Hand","Bip01 R Hand","Bip01_R_Hand","R_Hand","hand_r","RightHand","mixamorig:RightHand"}
}
local function armBones(ent)
 local out={}
 for role,names in pairs(boneAliases) do
  for _,name in ipairs(names) do local i=call(ent,"LookupBone",name);if type(i)=="number" and i>=0 then out[role]=i;break end end
 end
 if not (out.lu and out.lf and out.lh and out.ru and out.rf and out.rh) then
  local byName={}
  for role,names in pairs(boneAliases) do for _,name in ipairs(names) do byName[norm(name):gsub("[^%w]","")]=role end end
  for i=0,(tonumber(call(ent,"GetBoneCount")) or 0)-1 do
   local role=byName[norm(call(ent,"GetBoneName",i)):gsub("[^%w]","")]
   if role and out[role]==nil then out[role]=i end
  end
 end
 if out.lu and out.lf and out.lh and out.ru and out.rf and out.rh then return out end
end
local function position(ent,i)
 local m=call(ent,"GetBoneMatrix",i)
 if m and m.GetTranslation then return m:GetTranslation() end
 return call(ent,"GetBonePosition",i)
end
-- Conservative geometric check: both upper and lower arms point straight
-- out along the shoulder axis. No assumptions about the creature's world yaw.
function P.IsTPose(ent,bones)
 if not bones then return nil end
 local ok,result=pcall(function()
  call(ent,"InvalidateBoneCache");call(ent,"SetupBones")
  local l,e,h=position(ent,bones.lu),position(ent,bones.lf),position(ent,bones.lh)
  local r,f,g=position(ent,bones.ru),position(ent,bones.rf),position(ent,bones.rh)
  if not(l and e and h and r and f and g) then return nil end
  local axis=r-l
  if axis:LengthSqr()<.0001 then return nil end
  axis=axis:GetNormalized()
  local function extended(a,b,c,dir)
   local x,y=b-a,c-b
   if x:LengthSqr()<.0001 or y:LengthSqr()<.0001 then return nil end
   local a,b=x:GetNormalized(),y:GetNormalized()
   -- T- and A-bind poses: straight elbows, both arms spread symmetrically.
   return a:Dot(dir)>.55 and b:Dot(dir)>.42 and a:Dot(b)>.92
  end
  local left=extended(l,e,h,-axis);local right=extended(r,f,g,axis)
  if left==nil or right==nil then return nil end
  return left and right
 end)
 if ok then return result end
end
local function label(ent,i)
 local info=call(ent,"GetSequenceInfo",i);if type(info)~="table" then info={} end
 local n=norm(call(ent,"GetSequenceName",i));if n=="" or n=="unknown" then n=norm(info.label) end
 return n,norm(info.activityname),info
end
local function score(name,activity)
 if badAuto(name) or badAuto(activity) then return nil end
 if name=="" and activity=="" then return nil end
 local rank
 -- Prefer real locomotion over stationary poses. An explicit locomotion
 -- activity is more reliable than fuzzy sequence labels.
 local function movingRank(s)
  if s:find("swim",1,true) then return 845
  elseif s:find("walk",1,true) or s:find("crawl",1,true) or s:find("slither",1,true) or s:find("scuttle",1,true) or s:find("trot",1,true) then return 840
  elseif s:find("run",1,true) or s:find("sprint",1,true) then return 830
  elseif s:find("locomotion",1,true) or s:find("move",1,true) or s:find("strafe",1,true) then return 820 end
 end
 rank=movingRank(activity)
 if not rank then
  if name:find("idle",1,true) or activity:find("idle",1,true) or name:find("stand",1,true) or activity:find("stand",1,true) then rank=300
  else rank=movingRank(name) or 20 end
 end
 if name:find("angry",1,true) or name:find("scared",1,true) or name:find("combat",1,true) or name:find("aim",1,true) then rank=rank-10 end
 if name:find("crouch",1,true) or name:find("sit",1,true) then rank=rank-15 end
 return rank
end
local beheadedLocomotion={
 ["npc_kamikaze"]="run",
 ["npc_ss3_kamikaze"]="run",
 ["npc_ss3_kamikaze_ondrugs"]="run",
 ["npc_ss3_rocketman"]="walk",
 ["npc_vj_kamikaze"]="run",
 ["npc_vj_ss_xbox_headman_bomberman"]="walk",
 ["npc_vj_ss_xbox_headman_commando"]="walk",
 ["npc_vj_ss_xbox_headman_firecracker"]="walk",
 ["npc_vj_ss_xbox_headman_kamikaze"]="run",
 ["npc_vj_ss_xbox_headman_rocketeer"]="walk",
 ["npc_vj_ss_xbox_headman_vaporwave"]="walk",
 ["npc_vj_ssc_custom_headman_chainsawer"]="walk",
 ["npc_vj_ssc_headman_beta_bomberman"]="walk",
 ["npc_vj_ssc_headman_beta_firecracker"]="walk",
 ["npc_vj_ssc_headman_beta_kamikaze"]="run",
 ["npc_vj_ssc_headman_beta_rocketeer"]="walk",
 ["npc_vj_ssc_headman_bomberman"]="walk",
 ["npc_vj_ssc_headman_bomberman_arch"]="walk",
 ["npc_vj_ssc_headman_bomberman_test1"]="walk",
 ["npc_vj_ssc_headman_chainsawer"]="walk",
 ["npc_vj_ssc_headman_colt_handler"]="walk",
 ["npc_vj_ssc_headman_commando"]="walk",
 ["npc_vj_ssc_headman_commando_arch"]="walk",
 ["npc_vj_ssc_headman_femikaze"]="run",
 ["npc_vj_ssc_headman_firecracker"]="walk",
 ["npc_vj_ssc_headman_firecracker_arch"]="walk",
 ["npc_vj_ssc_headman_firecracker_test1"]="walk",
 ["npc_vj_ssc_headman_kamikaze"]="run",
 ["npc_vj_ssc_headman_kamikaze_arabian"]="run",
 ["npc_vj_ssc_headman_kamikaze_arch"]="run",
 ["npc_vj_ssc_headman_kamikaze_small"]="run",
 ["npc_vj_ssc_headman_kamikaze_test1"]="run",
 ["npc_vj_ssc_headman_rocketeer"]="walk",
 ["npc_vj_ssc_headman_rocketeer_arch"]="walk",
 ["npc_vj_ssc_headman_rocketeer_test1"]="walk",
 ["npc_vj_ssc_headman_vaporwave"]="walk",
 ["npc_vj_ssc_headman_vaporwave_arch"]="walk",
 ["npc_vj_ssc_headman_woodland_bomberman"]="walk",
 ["npc_vj_sscr_headman_commando"]="walk",
 ["npc_vj_sscr_headman_vaporwave"]="walk",
}
function P.Locomotion(class)
 if type(class)~="string" then return nil end
 local mode=beheadedLocomotion[class]
 if not mode and NetricsaData and NetricsaData.GetNPCAliasKey then
  local ok,k=pcall(NetricsaData.GetNPCAliasKey,class);if ok then mode=beheadedLocomotion[k] end
 end
 return mode
end
local function candidates(ent,class,count)
 local all={}
 local function add(i,rank,explicit)
  if type(i)~="number" or i<0 or i>=count or i%1~=0 then return end
  local n,a,info=label(ent,i)
  -- Source additive/gesture layers do not define a full-body pose.
  if not explicit and type(info.flags)=="number" and bit and bit.band and bit.band(info.flags,4)~=0 then return end
  if blocked(n) or blocked(a) or airborne(n) or airborne(a) or airborneActivity(ent,i) or (not explicit and (badAuto(n) or badAuto(a))) then return end
  if not all[i] or rank>all[i].rank then all[i]={id=i,rank=rank} end
 end
 local function named(name,rank,explicit)
  if type(name)=="string" and name~="" then add(call(ent,"LookupSequence",name),rank,explicit)
  elseif type(name)=="number" and name>=0 then add(call(ent,"SelectWeightedSequence",name),rank,explicit) end
 end
 local special=SPECIAL_ANIMATIONS and SPECIAL_ANIMATIONS[class]
 if not special and NetricsaData and NetricsaData.GetNPCAliasKey then
  local ok,k=pcall(NetricsaData.GetNPCAliasKey,class);if ok and k then special=SPECIAL_ANIMATIONS and SPECIAL_ANIMATIONS[k] end
 end
 local locomotion=P.Locomotion(class)
 if locomotion then
  local running=locomotion=="run"
  -- Native kamikaze sprint is a true locomotion animation (ACT_SPRINT).
  local names=running and {"Kamikaze_attack","Beheaded_KAMIKAZE_ATTACK","Run","Beheaded_Run","run_all","run1","sprint","run_forward"} or {"Walk","Beheaded_Walk","walk_all","walk1","walk_new","walk_forward","walkforward"}
  for i,name in ipairs(names) do named(name,1600-i,true) end
  local acts=running and {"ACT_SPRINT","ACT_RUN","ACT_HL2MP_RUN","ACT_RUN_AIM"} or {"ACT_WALK","ACT_HL2MP_WALK","ACT_WALK_AIM"}
  for i,act in ipairs(acts) do if type(_G[act])=="number" then named(_G[act],1500-i,true) end end
  for i=0,count-1 do
   local name,act=label(ent,i)
   local isDesired=running and (act=="act_run" or act=="act_sprint" or act=="act_hl2mp_run" or act=="act_run_aim") or (not running and (act=="act_walk" or act=="act_walk_aim" or act=="act_hl2mp_walk"))
   if isDesired and not blocked(name) then add(i,1400,true)
   elseif not badAuto(name) and not badAuto(act) and ((running and (name:find("run",1,true) or name:find("sprint",1,true))) or (not running and name:find("walk",1,true))) then add(i,1350,false) end
  end
 elseif special then
  named(special.sequence,1000,true)
  local fallback=special.fallback;local f=norm(fallback)
  named(fallback,(f:find("idle",1,true) or f:find("stand",1,true)) and 700 or 990,true)
 end
 for i,n in ipairs(preferred) do named(n,600-i,false) end
 if scripted_ents and scripted_ents.Get and class then
  local ok,def=pcall(scripted_ents.Get,class)
  if ok and type(def)=="table" then
   for _,k in ipairs({"AnimTbl_Swim","AnimTbl_Walk","AnimTbl_Run","AnimTbl_Move"}) do
    local function authoredMove(v)
     local id=type(v)=="string" and call(ent,"LookupSequence",v) or type(v)=="number" and call(ent,"SelectWeightedSequence",v) or nil
     if type(id)~="number" or id<0 or id>=count then return end
     local n,a=label(ent,id);local rank=score(n,a)
     if rank and rank~=300 and not (n:find("idle",1,true) and rank<800) and not (n:find("stand",1,true) and rank<800) then add(id,855,false) end
    end
    local v=def[k]
    if type(v)=="table" then for _,name in ipairs(v) do authoredMove(name) end else authoredMove(v) end
   end
   for _,k in ipairs({"AnimTbl_IdleStand","AnimTbl_Idle","IdleAnimation","IdleAnimations"}) do
    local v=def[k]
    if type(v)=="table" then for i,n in ipairs(v) do named(n,560-math.min(i,30),false) end
    else named(v,559,false) end
   end
  end
 end
 for i,a in ipairs({"ACT_IDLE","ACT_IDLE_RELAXED","ACT_IDLE_STIMULATED","ACT_HL2MP_IDLE","ACT_IDLE_ANGRY","ACT_IDLE_AIM_RELAXED","ACT_IDLE_AIM_STIMULATED","ACT_IDLE_HURT"}) do
  if type(_G[a])=="number" then named(_G[a],510-i,false) end
 end
 for i,n in ipairs(moving) do named(n,950-i,false) end
 for i,a in ipairs({"ACT_SWIM","ACT_WALK","ACT_HL2MP_WALK","ACT_WALK_AIM","ACT_RUN","ACT_HL2MP_RUN","ACT_RUN_AIM","ACT_SPRINT","ACT_CRAWL"}) do
  if type(_G[a])=="number" then named(_G[a],900-i,false) end
 end
 for i=0,count-1 do
  local n,a=label(ent,i);local rank=score(n,a)
  if rank then add(i,rank,false) end
 end
 local list={};for _,x in pairs(all) do list[#list+1]=x end
 table.sort(list,function(a,b)if a.rank==b.rank then return a.id<b.id end;return a.rank>b.rank end)
 return list
end
local function set(ent,id,cycle)
 call(ent,"ResetSequence",id);call(ent,"SetCycle",cycle);call(ent,"SetPlaybackRate",1);call(ent,"InvalidateBoneCache");call(ent,"SetupBones")
end
function P.Apply(ent,class,cycle)
 if not IsValid(ent) then return false end
 cycle=cycle or .23
 local c=tonumber(call(ent,"GetSequenceCount")) or 0
 local bones=armBones(ent)
 local model=call(ent,"GetModel")
 local key=model and (string.lower(model).."|"..tostring(class or "")) or nil
 local saved=key and P.cache[key]
 if saved and saved.count==c then
  if saved.id~=nil then set(ent,saved.id,cycle);return true,saved.id end
  if saved.static then return true end
  return false
 end
 local function remember(id,static)
  if key then P.cache[key]={count=c,id=id,static=static} end
  return id~=nil or static==true,id
 end
 local opts=candidates(ent,class,c)
 for _,opt in ipairs(opts) do
  local good=true
  if bones then
   for _,sample in ipairs({0,cycle,.46,.78,.95}) do
    set(ent,opt.id,sample)
    if P.IsTPose(ent,bones)==true then good=false;break end
   end
  end
  if good then set(ent,opt.id,cycle);return remember(opt.id,false) end
 end
 -- Real static props/monsters are not T-poses; never select the reference
 -- sequence merely because it happened to have numeric index 0.
 local bc=tonumber(call(ent,"GetBoneCount")) or 0
 if bc<=1 or (c==0 and not bones) then return remember(nil,true) end
 return remember(nil,false)
end
function P.ClearPanel(panel)
 if not panel then return end
 panel._previewPoseMissing=false;panel._previewPoseIcon=nil
end
function P.ApplyPanel(panel,ent,class,cycle)
 P.ClearPanel(panel)
 if P.Apply(ent,class,cycle) then return true end
 panel._previewPoseMissing=true
 if type(class)=="string" and Material then
  for _,ext in ipairs({".png",".jpg"}) do
   local m=Material("entities/"..class..ext,"smooth")
   if m and not m:IsError() then panel._previewPoseIcon=m;break end
  end
 end
 if not panel._previewPoseHook then
  panel._previewPoseHook=true
  local pre,over=panel.PreDrawModel,panel.PaintOver
  panel.PreDrawModel=function(self,e)
   if self._previewPoseMissing then return false end
   if pre then return pre(self,e) end
   return true
  end
  panel.PaintOver=function(self,w,h)
   if over then over(self,w,h) end
   if not self._previewPoseMissing then return end
   local m=self._previewPoseIcon
   if m then
    local s=math.min(w/math.max(m:Width(),1),h/math.max(m:Height(),1))*.7
    local a,b=m:Width()*s,m:Height()*s
    surface.SetDrawColor(255,255,255,255);surface.SetMaterial(m)
    surface.DrawTexturedRect((w-a)*.5,(h-b)*.5,a,b)
   else
    local msg=({ru="Нет подходящей анимации",fr="Animation indisponible",de="Keine passende Animation"})[CurrentLang] or "No suitable animation"
    draw.SimpleText(msg,"DermaDefault",w*.5,h*.5,NetricsaStyle and NetricsaStyle.color or Color(220,220,220),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
   end
  end
 end
 return false
end
