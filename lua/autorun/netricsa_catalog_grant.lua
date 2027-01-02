if SERVER then AddCSLuaFile() end
NetricsaCatalogGrant = NetricsaCatalogGrant or {}
local C=NetricsaCatalogGrant
local command="Netricsa_CatalogGrantRequest"
local response="Netricsa_CatalogGrantChunk"
local nativeNPC={
 npc_citizen="models/humans/group01/male_07.mdl",npc_combine_s="models/combine_soldier.mdl",
 npc_metropolice="models/police.mdl",npc_zombie="models/zombie/classic.mdl",npc_fastzombie="models/zombie/fast.mdl",
 npc_poisonzombie="models/zombie/poison.mdl",npc_headcrab="models/headcrabclassic.mdl",npc_headcrab_fast="models/headcrab.mdl",
 npc_headcrab_black="models/headcrabblack.mdl",npc_antlion="models/antlion.mdl",npc_antlionguard="models/antlion_guard.mdl",
 npc_crow="models/crow.mdl",npc_pigeon="models/pigeon.mdl",npc_seagull="models/seagull.mdl",npc_vortigaunt="models/vortigaunt.mdl",
 npc_barnacle="models/barnacle.mdl",npc_hunter="models/hunter.mdl",npc_manhack="models/manhack.mdl",
 npc_rollermine="models/roller.mdl",npc_strider="models/combine_strider.mdl",npc_helicopter="models/combine_helicopter.mdl",
 npc_combinegunship="models/gunship.mdl",npc_combinedropship="models/combine_dropship.mdl"
}
local nativeWeapons={
 weapon_pistol="models/weapons/w_pistol.mdl",weapon_357="models/weapons/w_357.mdl",
 weapon_smg1="models/weapons/w_smg1.mdl",weapon_ar2="models/weapons/w_irifle.mdl",
 weapon_shotgun="models/weapons/w_shotgun.mdl",weapon_crossbow="models/weapons/w_crossbow.mdl",
 weapon_frag="models/weapons/w_grenade.mdl",weapon_rpg="models/weapons/w_rocket_launcher.mdl",
 weapon_crowbar="models/weapons/w_crowbar.mdl",weapon_stunstick="models/weapons/w_stunbaton.mdl",
 weapon_physcannon="models/weapons/w_physics.mdl",weapon_bugbait="models/weapons/w_bugbait.mdl"
}
local function model(v,depth)
 if type(v)=="string" then
  v=string.lower(v):gsub("\\","/")
  if v:match("^models/.*%.mdl$") and v~="models/error.mdl" and file.Exists(v,"GAME") then return v end
 elseif type(v)=="table" and (depth or 0)<2 then
  for _,x in ipairs(v) do local m=model(x,(depth or 0)+1);if m then return m end end
 end
end
local function descriptionIndex()
 local out={}
 for _,lang in ipairs({"en","ru","fr","de"}) do
  for _,spec in ipairs({{"netricsa/descriptions/"..lang.."/*.lua","LUA"},{"lua/netricsa/descriptions/"..lang.."/*.lua","GAME"},{"netricsa/descriptions/"..lang.."/*.lua","GAME"}}) do
   local entries=file.Find(spec[1],spec[2]) or {}
   for _,name in ipairs(entries) do out[name:sub(1,-5):lower()]=true end
  end
 end
 return out
end
function C.Collect()
 local indexed=descriptionIndex()
 local rows={maps={},enemies={},weapons={}}
 local function add(tab,key,mdl,skin,hp)
  if type(key)~="string" or not indexed[key:lower()] then return end
  if not rows[tab][key] or (rows[tab][key].mdl=="" and mdl) then
   rows[tab][key]={mdl=mdl or "",skin=math.max(0,tonumber(skin) or 0),maxHealth=tonumber(hp) or nil}
  end
 end
 for key,v in pairs(list.Get("NPC") or {}) do
  if type(v)=="table" then
   local class=v.Class or v.ClassName or key
   local def=scripted_ents.Get(class) or {}
   local m=model(v.Model) or model(v.Models) or model(def.Model) or model(def.Models) or model(nativeNPC[class])
   add("enemies",key,m,v.Skin or def.Skin,def.StartHealth)
   add("enemies",class,m,v.Skin or def.Skin,def.StartHealth)
  end
 end
 for key,v in pairs(scripted_ents.GetList() or {}) do
  if indexed[key:lower()] and type(v)=="table" then
   local t=v.t or v
   add("enemies",key,model(t.Model) or model(t.Models) or model(nativeNPC[key]),t.Skin,t.StartHealth)
  end
 end
 for key,v in pairs(list.Get("Weapon") or {}) do
  if type(v)=="table" then
   local class=v.ClassName or key
   local t=weapons.Get(class) or v
   add("weapons",class,model(t.WorldModel) or model(v.WorldModel) or model(v.Model) or model(nativeWeapons[class]))
  end
 end
 for _,v in ipairs(weapons.GetList() or {}) do
  local class=v.ClassName
  if type(class)=="string" then
   local t=weapons.Get(class) or v
   add("weapons",class,model(t.WorldModel) or model(nativeWeapons[class]))
  end
 end
 for key,m in pairs(nativeWeapons) do if indexed[key] and model(m) then add("weapons",key,model(m)) end end
 for _,name in ipairs(file.Find("maps/*.bsp","GAME") or {}) do
  local key=name:sub(1,-5)
  if indexed[key:lower()] then rows.maps[key]=true end
 end
 return rows
end
if SERVER then
 util.AddNetworkString(command);util.AddNetworkString(response)
 local last=setmetatable({},{__mode="k"})
 net.Receive(command,function(_,ply)
  if not IsValid(ply) or not ply:IsPlayer() then return end
  local stamp=CurTime();if last[ply] and stamp-last[ply]<10 then return end;last[ply]=stamp
  local ok,rows=pcall(C.Collect)
  if not ok then ErrorNoHalt("[NETRICSA catalog] "..tostring(rows).."\n");return end
  local raw=util.TableToJSON(rows);local packed=raw and util.Compress(raw)
  if not packed or #packed>4000000 then return end
  local parts=math.ceil(#packed/48000)
  for i=1,parts do
   local piece=packed:sub((i-1)*48000+1,i*48000)
   net.Start(response);net.WriteUInt(i,16);net.WriteUInt(parts,16);net.WriteUInt(#piece,16);net.WriteData(piece,#piece);net.Send(ply)
  end
 end)
else
 local pending,serial
 function C.Request(callback)
  if pending then return false end
  serial=(serial or 0)+1;local token=serial
  pending={pieces={},count=0,callback=callback}
  net.Start(command);net.SendToServer()
  timer.Simple(15,function() if pending and token==serial then local f=pending.callback;pending=nil;f(false) end end)
  return true
 end
 net.Receive(response,function()
  local p=pending;if not p then return end
  local i,n,size=net.ReadUInt(16),net.ReadUInt(16),net.ReadUInt(16)
  if n<1 or n>84 or i<1 or i>n or size>48000 or (p.n and p.n~=n) then return end
  p.n=n
  if p.pieces[i] then return end
  p.pieces[i]=net.ReadData(size);p.count=p.count+1
  if p.count~=n then return end
  pending=nil
  local ok,rows=pcall(function() return util.JSONToTable(util.Decompress(table.concat(p.pieces))) end)
  if not ok or type(rows)~="table" or not NetricsaData or not NetricsaData.GrantCatalogRows then p.callback(false);return end
  -- Mounted client models can supply metadata unavailable to the server.
  local good,localRows=pcall(C.Collect)
  if good then
   for tab,entries in pairs(localRows) do
    rows[tab]=rows[tab] or {}
    for key,v in pairs(entries) do
     local old=rows[tab][key]
     if not old or (type(old)=="table" and old.mdl=="" and type(v)=="table" and v.mdl~="") then rows[tab][key]=v end
    end
   end
  end
  p.callback(NetricsaData.GrantCatalogRows(rows))
 end)
end

