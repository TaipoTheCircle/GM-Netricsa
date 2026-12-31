if not CLIENT then return end
NetricsaPlanetFrame = NetricsaPlanetFrame or {}
local P=NetricsaPlanetFrame
function P.Path(class)
 local path="ssplanets_fitted/"..class..".png"
 if file.Exists("materials/"..path,"GAME") then return path end
 return "ssplanets/"..class..".png"
end
function P.Aspect(path,m)
 if path:find("ssplanets_fitted/",1,true)==1 then return 640/466 end
 if NetricsaBFE and NetricsaBFE.PlanetRect then
  local _,_,w,h=NetricsaBFE.PlanetRect(path,m,10000,10000)
  if w and h and h>0 then return w/h end
 end
 return m:Width()/math.max(m:Height(),1)
end
function P.Rect(path,m,w,h)
 local a=P.Aspect(path,m); local dw,dh=math.min(w,h*a),math.min(h,w/a)
 return (w-dw)*.5,(h-dh)*.5,dw,dh
end
