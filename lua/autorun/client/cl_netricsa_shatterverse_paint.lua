if not CLIENT then return end
-- Painterly pass for automatically rendered enemy portraits only.
-- Bounded, progressive processing: one small row batch per rendered frame.
NetricsaCodexPaint={}
local P=NetricsaCodexPaint
local enabled=CreateClientConVar("cl_netricsa_shatterverse_paint","1",true,false,"Painterly Shatterverse enemy portraits")
local SW,SH,W,H=512,1024,256,512
local ROWS=8
local clamp=math.Clamp
local byte=string.byte
local floor=math.floor
local abs=math.abs
local function round(x) return floor(x+.5) end
local function lum(r,g,b) return r*.299+g*.587+b*.114 end
local function at(raw,x,y)
 x=clamp(x,0,SW-1);y=clamp(y,0,SH-1)
 return byte(raw,(y*SW+x)*4+1,(y*SW+x)*4+4)
end
local function straight(r,g,b,a)
 if a<1 then return 0,0,0 end
 local f=255/a
 return clamp(r*f,0,255),clamp(g*f,0,255),clamp(b*f,0,255)
end
local offsets={{-4,0},{4,0},{0,-4},{0,4},{-3,-2},{3,2}}
function P.Pixel(raw,x,y)
 local sx,sy=x*2,y*2
 local r1,g1,b1,a1=at(raw,sx,sy)
 local r2,g2,b2,a2=at(raw,sx+1,sy)
 local r3,g3,b3,a3=at(raw,sx,sy+1)
 local r4,g4,b4,a4=at(raw,sx+1,sy+1)
 local a=(a1+a2+a3+a4)*.25
 if a<.5 then return 0,0,0,0 end
 local r,g,b=straight((r1+r2+r3+r4)*.25,(g1+g2+g3+g4)*.25,(b1+b2+b3+b4)*.25,a)
 local l=lum(r,g,b)
 local rr,gg,bb,total,edge=r*2.7,g*2.7,b*2.7,2.7,0
 for _,o in ipairs(offsets) do
  local nr,ng,nb,na=at(raw,sx+o[1],sy+o[2])
  -- Never mix opaque paint with the transparent background or another alpha layer.
  if na>2 and abs(na-a)<46 then
   nr,ng,nb=straight(nr,ng,nb,na)
   local diff=abs(lum(nr,ng,nb)-l)+.24*(abs(nr-r)+abs(ng-g)+abs(nb-b))
   local weight=math.max(0,1-diff/63)*.92
   rr=rr+nr*weight;gg=gg+ng*weight;bb=bb+nb*weight;total=total+weight
   edge=math.max(edge,diff)
  end
 end
 rr,gg,bb=rr/total,gg/total,bb/total
 local l2=lum(rr,gg,bb)
 -- Small pigment bands, a directional brush grain and restrained edge emphasis.
 local shade=(floor(l2/14+.5)*14-l2)*.38
 local streak=math.sin(x*.45+y*.14)*2.1+math.sin(y*.82-x*.11)*1.5
 local grain=((x*43+y*71+x*y*3)%17-8)*.21
 local contour=clamp((edge-31)/100,0,1)*.14
 local function pigment(c)
  return round(clamp((l2+(c-l2)*1.075+shade+streak+grain)*(1-contour),0,255)*a/255)
 end
 return pigment(rr),pigment(gg),pigment(bb),round(a)
end
function P.InkPixel(raw,x,y)
 local sx,sy=x*2,y*2
 local r1,g1,b1,a1=at(raw,sx,sy)
 local r2,g2,b2,a2=at(raw,sx+1,sy)
 local r3,g3,b3,a3=at(raw,sx,sy+1)
 local r4,g4,b4,a4=at(raw,sx+1,sy+1)
 local a=(a1+a2+a3+a4)*.25
 if a<.5 then return 0,0,0,0 end
 local r,g,b=straight((r1+r2+r3+r4)*.25,(g1+g2+g3+g4)*.25,(b1+b2+b3+b4)*.25,a)
 local l=lum(r,g,b);local edge,outline=0,0
 for _,o in ipairs(offsets) do
  local nr,ng,nb,na=at(raw,sx+o[1],sy+o[2])
  if na<12 then outline=1 else
   nr,ng,nb=straight(nr,ng,nb,na)
   edge=math.max(edge,abs(lum(nr,ng,nb)-l)+.12*(abs(nr-r)+abs(ng-g)+abs(nb-b)))
  end
 end
 local shadow=clamp(1-l/255,0,1)
 local hatch=((x+y)%7<2 and shadow>.21) and .13*shadow or 0
 local cross=((x-y)%9<2 and shadow>.61) and .14*shadow or 0
 local grain=((x*43+y*71+x*y*3)%17-8)*.65
 local contour=clamp(.65*outline+.33*edge/255+hatch+cross,0,.79)
 -- A translucent coloured pigment wash, not a monochrome silhouette.
 local alpha=round(a*clamp(.79+.12*shadow+.09*outline,0,1))
 local function pigment(c,warm,dark)
  local base=clamp(l+(c-l)*1.13,0,255)*.91+warm*.09+grain
  return round(clamp(base*(1-contour)+dark*contour,0,255)*alpha/255)
 end
 return pigment(r,190,57),pigment(g,166,37),pigment(b,130,23),alpha
end
function P.ExpandBookBounds(bounds,x,y,a)
 if a<10 then return bounds end
 if not bounds then return {x,y,x,y} end
 bounds[1]=math.min(bounds[1],x);bounds[2]=math.min(bounds[2],y)
 bounds[3]=math.max(bounds[3],x);bounds[4]=math.max(bounds[4],y)
 return bounds
end
function P.BookBoundsUV(bounds)
 if not bounds then return nil end
 local pad=5
 return {math.max(0,bounds[1]-pad)/W,math.max(0,bounds[2]-pad)/H,
         math.min(W,bounds[3]+pad+1)/W,math.min(H,bounds[4]+pad+1)/H}
end
function P.Reset(slot)
 slot.paintState=nil;slot.paintKey=nil;slot.paintFailed=nil;slot.paintBounds=nil
 if P.request==slot then P.request=nil end
end
function P.Get(slot,ink)
 if (not ink and not enabled:GetBool()) or not slot.key then return nil end
 slot.ink=ink==true
 P.request=slot;P.requestFrame=FrameNumber()
 if slot.paintKey==slot.key then return slot.paintMat end
end
local function capture(slot)
 local pushed,depth=false,false
 local ok,raw=xpcall(function()
  render.PushRenderTarget(slot.rt);pushed=true
  depth=true;render.SetWriteDepthToDestAlpha(false)
  return render.Capture({format="rgba",x=0,y=0,w=SW,h=SH,alpha=true})
 end,debug.traceback)
 if depth then render.SetWriteDepthToDestAlpha(true) end
 if pushed then render.PopRenderTarget() end
 if not ok or type(raw)~="string" or #raw~=SW*SH*4 then return nil end
 -- Avoid ever painting an opaque readback of the entire rectangle or an empty RT.
 if byte(raw,4)>6 or byte(raw,SW*4)>6 or byte(raw,#raw)>6 then return nil end
 local found=false
 for i=4,#raw,64 do if byte(raw,i)>8 then found=true;break end end
 if not found then return nil end
 return raw
end
local function allocate(slot)
 if slot.paintRT then return end
 local id=tostring(slot.index)
 local rt=GetRenderTarget("netricsa_codex_pigment_"..id,W,H,false)
 slot.paintRT=rt
 slot.paintMat=CreateMaterial("netricsa_codex_pigment_mat_"..id,"UnlitGeneric",{["$basetexture"]=rt:GetName(),["$translucent"]="1",["$vertexcolor"]="1",["$vertexalpha"]="1",["$ignorez"]="1"})
end
local function drawRows(slot,state)
 local last=math.min(H,state.y+ROWS)
 local cells={}
 for y=state.y,last-1 do
  for x=0,W-1 do
   local r,g,b,a=(state.ink and P.InkPixel or P.Pixel)(state.raw,x,y)
   if a>0 then
    if state.ink then state.bounds=P.ExpandBookBounds(state.bounds,x,y,a) end
    -- Store groups as six numbers, avoiding a table allocation for each texel.
    local j=#cells
    cells[j+1]=x;cells[j+2]=y;cells[j+3]=r;cells[j+4]=g;cells[j+5]=b;cells[j+6]=a
   end
  end
 end
 local pushed,depth,alpha,blend,started,inmesh=false,false,false,false,false,false
 local ok,err=xpcall(function()
  render.PushRenderTarget(slot.paintRT);pushed=true
  depth=true;render.SetWriteDepthToDestAlpha(false)
  alpha=true;render.OverrideAlphaWriteEnable(true,true)
  if state.y==0 then render.Clear(0,0,0,0,true,true) end
  if #cells>0 then
   cam.Start2D();started=true
   render.SetColorMaterial()
   -- Pixels are already premultiplied; replace both channels.
   blend=true;render.OverrideBlend(true,BLEND_ONE,BLEND_ZERO,BLENDFUNC_ADD,BLEND_ONE,BLEND_ZERO,BLENDFUNC_ADD)
   mesh.Begin(MATERIAL_QUADS,#cells/6);inmesh=true
   local function v(x,y,r,g,b,a)
    mesh.Position(Vector(x,y,0));mesh.Color(r,g,b,a);mesh.TexCoord(0,0,0);mesh.AdvanceVertex()
   end
   for i=1,#cells,6 do
    local x,y,r,g,b,a=cells[i],cells[i+1],cells[i+2],cells[i+3],cells[i+4],cells[i+5]
    v(x,y,r,g,b,a);v(x+1,y,r,g,b,a);v(x+1,y+1,r,g,b,a);v(x,y+1,r,g,b,a)
   end
   mesh.End();inmesh=false
  end
 end,debug.traceback)
 if inmesh then pcall(mesh.End) end
 if blend then render.OverrideBlend(false) end
 if started then cam.End2D() end
 if alpha then render.OverrideAlphaWriteEnable(false,false) end
 if depth then render.SetWriteDepthToDestAlpha(true) end
 if pushed then render.PopRenderTarget() end
 if not ok then ErrorNoHalt("[Netricsa Codex paint] "..tostring(err).."\n");return false end
 state.y=last
 return true
end
function P.Service()
 -- Autorun/AutoRefresh may run this hook before the matching UI module is reloaded.
 local codex=NetricsaShatterverse
 local book=NetricsaOblivion
 local codexActive=type(codex)=="table" and type(codex.IsActive)=="function" and codex.IsActive()
 local bookActive=(type(book)=="table" and type(book.IsActive)=="function" and book.IsActive()) or (NetricsaMediEvil and NetricsaMediEvil.IsActive())
 if not (codexActive or bookActive) or (not enabled:GetBool() and not bookActive) or not IsValid(_G.NetricsaFrame) or not _G.NetricsaFrame:IsVisible() then P.request=nil;return end
 local slot=P.request
 if not slot or not slot.key or not slot.index or slot.paintFailed or slot.paintKey==slot.key or FrameNumber()-(P.requestFrame or 0)>3 then return end
 if not slot.paintState then
  local raw=capture(slot)
  if not raw then slot.paintFailed=true;return end
  allocate(slot);slot.paintState={raw=raw,y=0,key=slot.key,ink=slot.ink}
 end
 local state=slot.paintState
 if state.key~=slot.key then P.Reset(slot);return end
 if not drawRows(slot,state) then slot.paintState=nil;slot.paintFailed=true;return end
 if state.y==H then slot.paintKey=slot.key;slot.paintBounds=state.ink and P.BookBoundsUV(state.bounds) or nil;slot.paintState=nil end
end
hook.Add("PostRender","NetricsaCodexPigment",P.Service)
