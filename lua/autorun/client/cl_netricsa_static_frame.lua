if not CLIENT then return end
-- Static screenshots cover their panels; faction collages and planets retain the entire artwork.
NetricsaStaticFrame=NetricsaStaticFrame or {}
local F=NetricsaStaticFrame
function F.CoverUV(aspect,w,h)
 local a=w/math.max(h,.001)
 if a>aspect then local f=aspect/a;return 0,(1-f)*.5,1,(1+f)*.5 end
 local f=a/aspect;return (1-f)*.5,0,(1+f)*.5,1
end
function F.Draw(path,m,x,y,w,h,alpha,clipTop,clipBottom)
 if not path or not m or m:IsError() or w<=0 or h<=0 then return end
 alpha=alpha or 255
 clipTop=clipTop or y;clipBottom=clipBottom or y+h
 if clipBottom<=clipTop then return end
 surface.SetMaterial(m);surface.SetDrawColor(255,255,255,alpha)
 local function part(px,py,pw,ph,u0,v0,u1,v1)
  if pw<=0 or ph<=0 then return end
  local a,b=math.max(py,clipTop),math.min(py+ph,clipBottom)
  if b<=a then return end
  local sv,ev=v0+(v1-v0)*(a-py)/ph,v0+(v1-v0)*(b-py)/ph
  surface.DrawTexturedRectUV(px,a,pw,b-a,u0,sv,u1,ev)
 end
 local aspect=NetricsaPlanetFrame.Aspect(path,m)
 if path:find("levels/",1,true)==1 then
  local u,v,U,V=F.CoverUV(aspect,w,h)
  part(x,y,w,h,u,v,U,V)
  return
 end
 local dw,dh=math.min(w,h*aspect),math.min(h,w/aspect)
 local px,py=x+(w-dw)*.5,y+(h-dh)*.5
 if path:find("ssfractions/",1,true)==1 then
  -- Black/near-black collage edges: sample a tiny outer corner, not the characters or insignia.
  part(x,y,w,h,0,0,.002,.002)
 else
  -- Planet background: continue only the already extended outer sky edge.
  -- Top/bottom use outer sky rather than pulling a clipped planet into the margin.
  if px>x then
   part(x,y,px-x,h,0,0,.002,1)
   part(px+dw,y,x+w-px-dw,h,.998,0,1,1)
  end
  if py>y then
   local clipped=path:find("scorpius",1,true) or path:find("terraformed",1,true)
   if clipped then
    part(x,y,w,py-y,.002,.002,.04,.004)
    part(x,py+dh,w,y+h-py-dh,.002,.996,.04,.998)
   else
    part(x,y,w,py-y,0,0,1,.002)
    part(x,py+dh,w,y+h-py-dh,0,.998,1,1)
   end
  end
 end
 part(px,py,dw,dh,0,0,1,1)
end
