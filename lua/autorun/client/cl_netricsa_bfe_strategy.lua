-- BFE-only source-map holograms. Never reads the BSP pakfile or external resources.
NetricsaBFEStrategy = NetricsaBFEStrategy or {}
local H = NetricsaBFEStrategy
local cache, clock = {}, 0
local LIMIT = 56*1024*1024
local FACE_LIMIT, CACHE_LIMIT = 3400, 4
local function u16(s,p) local a,b=s:byte(p,p+1); return a+b*256 end
local function i16(s,p) local n=u16(s,p); return n>=32768 and n-65536 or n end
local function u32(s,p) local a,b,c,d=s:byte(p,p+3); return a+b*256+c*65536+d*16777216 end
local function i32(s,p) local n=u32(s,p); return n>=2147483648 and n-4294967296 or n end
local function f32(s,p)
    local n=u32(s,p);local sg=n>=2147483648 and -1 or 1
    n=n%2147483648;local e=math.floor(n/8388608);local m=n%8388608
    if e==255 then error("invalid coordinate") end
    if e==0 then return sg*m*2^-149 end
    return sg*(1+m/8388608)*2^(e-127)
end
local function vec(s,p) return {f32(s,p),f32(s,p+4),f32(s,p+8)} end
local function dist(a,b) return (a[1]-b[1])^2+(a[2]-b[2])^2+(a[3]-b[3])^2 end
-- Cluster real native model triangles into a compact geometric approximation.
-- Bounding volumes are used only to size the simplifier, never rendered.
local function simplifyModel(name, skin, budget)
    if not util or not util.GetModelMeshes then return end
    local ok,meshes=pcall(util.GetModelMeshes,name,0,0,skin)
    if not ok or type(meshes)~="table" then return end
    local raw,lo,hi={}, {math.huge,math.huge,math.huge},{-math.huge,-math.huge,-math.huge}
    local points,pointIDs={},{}
    local function point(v)
        local p=v and v.pos
        if not p then return end
        local x,y,z=p.x,p.y,p.z
        if not x or not y or not z or x~=x or y~=y or z~=z or math.abs(x)>1e6 or math.abs(y)>1e6 or math.abs(z)>1e6 then return end
        local key=string.format("%.3f,%.3f,%.3f",x,y,z)
        if pointIDs[key] then return pointIDs[key] end
        local id=#points+1;points[id]={x,y,z};pointIDs[key]=id
        local q=points[id];for k=1,3 do lo[k]=math.min(lo[k],q[k]);hi[k]=math.max(hi[k],q[k]) end
        return id
    end
    local total=0
    for _,m in ipairs(meshes) do if type(m.triangles)=="table" then total=total+math.floor(#m.triangles/3) end end
    local step=math.max(1,math.ceil(total/36000))
    for _,m in ipairs(meshes) do
        local material=string.lower(m.material or "")
        if not material:find("nodraw",1,true) and not material:find("invisible",1,true) and type(m.triangles)=="table" then
            local tris=m.triangles
            for i=1,#tris-2,3*step do
                local a,b,c=point(tris[i]),point(tris[i+1]),point(tris[i+2])
                if a and b and c and a~=b and b~=c and a~=c then raw[#raw+1]={a,b,c} end
                if (i-1)%(3*step*700)==0 then coroutine.yield() end
            end
        end
    end
    meshes=nil;pointIDs=nil
    if #raw==0 then return end
    local span=math.max(hi[1]-lo[1],hi[2]-lo[2],hi[3]-lo[3]);if span<1 then return end
    local function cluster(div)
        local cell=span/div
        local bins,centers,which={},{},{}
        for i,p in ipairs(points) do
            local key=math.floor((p[1]-lo[1])/cell+.5)..":"..math.floor((p[2]-lo[2])/cell+.5)..":"..math.floor((p[3]-lo[3])/cell+.5)
            local id=bins[key]
            if not id then id=#centers+1;centers[id]={0,0,0,0};bins[key]=id end
            local q=centers[id];for k=1,3 do q[k]=q[k]+p[k] end;q[4]=q[4]+1;which[i]=id
            if i%1500==0 then coroutine.yield() end
        end
        for _,q in ipairs(centers) do for k=1,3 do q[k]=q[k]/q[4] end end
        local tris,seen={},{}
        for i,t in ipairs(raw) do
            local a,b,c=which[t[1]],which[t[2]],which[t[3]]
            if a~=b and b~=c and a~=c then
                local ids={a,b,c};table.sort(ids);local key=table.concat(ids,":")
                if not seen[key] then
                    seen[key]=true
                    tris[#tris+1]={centers[a],centers[b],centers[c]}
                end
            end
            if i%1500==0 then coroutine.yield() end
        end
        return tris
    end
    local last
    for _,div in ipairs({12,10,8,6,5,4,3,2}) do
        local tris=cluster(div)
        if #tris>0 then
            last=tris
            if #tris<=budget then return tris end
        end
        coroutine.yield()
    end
    if not last then return end
    local result={}
    for i=1,budget do result[i]=last[1+math.floor((i-1)*#last/budget)] end
    return result
end

local function parse(job)
    local f=job.f
    local h=f:Read(1036)
    if not h or #h~=1036 or h:sub(1,4)~="VBSP" then error("invalid BSP") end
    local version=i32(h,5);if version<19 or version>21 then error("unsupported BSP") end
    local shipFocus=job.id=="hlbefore_pcsm5d" or job.id=="hlbefore_resized"
    local used=0
    local function lump(i,stride,optional)
        local p=9+i*16
        local off,len=i32(h,p),i32(h,p+4)
        if len==0 and optional then return "" end
        if off<1036 or len<0 or len%stride~=0 or off+len>f:Size() or used+len>LIMIT or u32(h,p+12)~=0 then error("unsupported geometry lump "..i) end
        f:Seek(off);local s=f:Read(len)
        if not s or #s~=len then error("truncated geometry") end
        used=used+len;coroutine.yield();return s
    end
    local v=lump(3,12);local ed=lump(12,4);local se=lump(13,4)
    local faces=lump(7,56);local models=lump(14,48)
    local tex=lump(6,72,true);local di=lump(26,176,true);local dv=lump(33,20,true)
    local texdata,texstrings,texnames,entities="","","",""
    if shipFocus then
        texdata=lump(2,32,true);texstrings=lump(43,1,true);texnames=lump(44,4,true);entities=lump(0,1,true)
    end
    -- The static-prop dictionary is geometry metadata, not the packed content.
    local props=""
    local gp=9+35*16;local go,gn=i32(h,gp),i32(h,gp+4)
    if go>=1036 and gn>=4 and gn<=8*1024*1024 and go+gn<=f:Size() and used+gn<=LIMIT and u32(h,gp+12)==0 then
        f:Seek(go);props=f:Read(gn) or "";used=used+#props;coroutine.yield()
    end
    f:Close();job.f=nil
    if #models<48 then error("world missing") end
    local lo,hi=vec(models,1),vec(models,13)
    for k=1,3 do if hi[k]<lo[k] or math.abs(hi[k])>1e6 or math.abs(lo[k])>1e6 then error("invalid bounds") end end
    local span=math.max(hi[1]-lo[1],hi[2]-lo[2],hi[3]-lo[3]);if span<1 then error("empty world") end
    local center={(lo[1]+hi[1])/2,(lo[2]+hi[2])/2,(lo[3]+hi[3])/2}
    local first,count=i32(models,41),i32(models,45)
    if first<0 or count<=0 or first+count>#faces/56 then error("invalid world faces") end
    local function vertex(i) if i<0 or i>=#v/12 then return nil end return vec(v,1+i*12) end
    local function getFace(i)
        local p=i*56+1;local start,n,ti,dp=i32(faces,p+4),i16(faces,p+8),i16(faces,p+10),i16(faces,p+12)
        if start<0 or n<3 or n>64 or start+n>#se/4 then return end
        if ti>=0 and ti<#tex/72 then
            local flags=u32(tex,ti*72+65)
            -- SKY=4, SKY2D=2, NODRAW=128, TRIGGER=64
            for _,b in ipairs({2,4,64,128}) do if math.floor(flags/b)%2==1 then return end end
        end
        local poly={}
        for j=start,start+n-1 do
            local s=i32(se,j*4+1);local e=math.abs(s)
            if e>=#ed/4 then return end
            local a=vertex(u16(ed,e*4+(s>=0 and 1 or 3)))
            if not a then return end;poly[#poly+1]=a
        end
        return poly,dp
    end
    local out={}
    local function add(poly,model)
        if #out>=FACE_LIMIT then return end
        local a,b,c=poly[1],poly[2],poly[3]
        local ux,uy,uz=b[1]-a[1],b[2]-a[2],b[3]-a[3]
        local vx,vy,vz=c[1]-a[1],c[2]-a[2],c[3]-a[3]
        local nz=ux*vy-uy*vx;local norm=math.sqrt((uy*vz-uz*vy)^2+(uz*vx-ux*vz)^2+nz^2)
        if norm<1 then return end
        local q={tone=math.abs(nz)/norm,model=model or false}
        for j=1,#poly do local v0=poly[j];q[j]={(v0[1]-center[1])/span,(v0[2]-center[2])/span,(v0[3]-center[3])/span} end
        out[#out+1]=q
    end

    -- The Before cargo ship is a small physical structure inside an enormous
    -- ocean/sky enclosure. The Resized campaign also contains separate later
    -- level sections. This ship dossier uses the real first ship geometry,
    -- at its actual translated position in the installed BSP.
    if shipFocus then
        local world,brush={},{}
        local skippedSea,skippedOutside=0,0
        local function shipName(ti)
            if ti<0 or ti>=#tex/72 then return "" end
            local tid=i32(tex,ti*72+69)
            if tid<0 or tid>=#texdata/32 then return "" end
            local si=i32(texdata,tid*32+13)
            if si<0 or si>=#texnames/4 then return "" end
            local off=i32(texnames,si*4+1)
            if off<0 or off>=#texstrings then return "" end
            return (texstrings:sub(off+1):match("^([^%z]+)") or ""):lower()
        end
        local function rankFace(i,origin,into)
            local p,dp=getFace(i);if not p then return end
            local ti=i16(faces,i*56+11)
            local name=shipName(ti)
            if name:find("water_below",1,true) or name:find("tilewather",1,true) or name:find("gua_sky",1,true) then skippedSea=skippedSea+1;return end
            for _,v0 in ipairs(p) do
                if origin then for k=1,3 do v0[k]=v0[k]+origin[k] end end
                if job.id=="hlbefore_resized" and (v0[1]<-13050 or v0[1]>-5080) then skippedOutside=skippedOutside+1;return end
            end
            local a=p[1];local nx,ny,nz=0,0,0
            for j=2,#p-1 do
                local b,c=p[j],p[j+1]
                local ux,uy,uz=b[1]-a[1],b[2]-a[2],b[3]-a[3]
                local vx,vy,vz=c[1]-a[1],c[2]-a[2],c[3]-a[3]
                nx=nx+uy*vz-uz*vy;ny=ny+uz*vx-ux*vz;nz=nz+ux*vy-uy*vx
            end
            local area=math.sqrt(nx*nx+ny*ny+nz*nz)*.5
            if area<1 then return end
            local hull=name:find("guanew2",1,true) or name:find("gua_2ship",1,true)
            -- Large faces and original hull/deck materials take priority. Small
            -- interior detail no longer displaces the continuous exterior.
            into[#into+1]={poly=p,rank=area*(hull and 2 or 1),index=i}
        end
        for i=first,first+count-1 do
            rankFace(i,nil,world)
            if (i-first)%350==0 then coroutine.yield() end
        end
        local allowed={func_brush=true,func_breakable=true,func_door=true,func_door_rotating=true,func_movelinear=true,func_rotating=true,func_tracktrain=true,func_physbox=true,func_button=true}
        for block in entities:gmatch("{(.-)}") do
            local kv={}
            for k,value in block:gmatch('"([^"]+)"%s+"([^"]*)"') do kv[k:lower()]=value end
            local idx=tonumber((kv.model or ""):match("^%*(%d+)$"))
            if idx and idx>0 and idx<#models/48 and allowed[kv.classname] and kv.startdisabled~="1" and not (kv.rendermode and kv.rendermode~="0" and kv.renderamt=="0") then
                local x,y,z=(kv.origin or "0 0 0"):match("^%s*([%+%-%.%d]+)%s+([%+%-%.%d]+)%s+([%+%-%.%d]+)%s*$")
                x,y,z=tonumber(x),tonumber(y),tonumber(z)
                if x and y and z then
                    local pos=idx*48+1
                    local a,n=i32(models,pos+40),i32(models,pos+44)
                    if a>=0 and n>=0 and a+n<=#faces/56 then for i=a,a+n-1 do rankFace(i,{x,y,z},brush) end end
                end
            end
        end
        local function higher(a,b) if a.rank==b.rank then return a.index<b.index end return a.rank>b.rank end
        table.sort(world,higher);table.sort(brush,higher)
        if #world>0 then
            local boundsLo={math.huge,math.huge,math.huge};local boundsHi={-math.huge,-math.huge,-math.huge}
            local chosen={}
            local bn=math.min(600,#brush);local wn=math.min(FACE_LIMIT-bn,#world)
            for i=1,wn do chosen[#chosen+1]=world[i] end
            for i=1,bn do chosen[#chosen+1]=brush[i] end
            for _,item in ipairs(chosen) do for _,v0 in ipairs(item.poly) do
                for k=1,3 do boundsLo[k]=math.min(boundsLo[k],v0[k]);boundsHi[k]=math.max(boundsHi[k],v0[k]) end
            end end
            span=math.max(boundsHi[1]-boundsLo[1],boundsHi[2]-boundsLo[2],boundsHi[3]-boundsLo[3])
            if span<1 then error("empty ship") end
            for k=1,3 do center[k]=(boundsLo[k]+boundsHi[k])/2 end
            for i,item in ipairs(chosen) do add(item.poly,i>wn);if i%350==0 then coroutine.yield() end end
            if #out>0 then return {faces=out,sourceFaces=count,bytes=used,propFaces=0,propCount=0,ship=true,shipWorld=#world,shipBrush=#brush,shipSea=skippedSea,shipOutside=skippedOutside,shipSpan=span} end
        end
        error("ship geometry unavailable")
    end
    -- Uniform sampling over the entire world face span, with a second budget for coarse terrain.
    local stride=math.max(1,math.ceil(count/1000))
    local terrain={}
    for i=first,first+count-1 do
        if (i-first)%stride==0 then
            local poly,dp=getFace(i)
            if poly then
                if dp>=0 and #poly==4 and dp<#di/176 then terrain[#terrain+1]={poly,dp} else add(poly) end
            end
        elseif #terrain<75 then
            local dp=i16(faces,i*56+13)
            if dp>=0 and (i-first)%math.max(1,math.floor(stride/2))==0 then
                local poly,id=getFace(i);if poly and #poly==4 and id<#di/176 then terrain[#terrain+1]={poly,id} end
            end
        end
        if (i-first)%350==0 then coroutine.yield() end
    end
    for _,item in ipairs(terrain) do
        local p,dp=item[1],item[2]
        local pos=dp*176+1
        local start,base,power=vec(di,pos),i32(di,pos+12),i32(di,pos+20)
        if power>=2 and power<=4 and base>=0 then
            local side=2^power+1
            if (base+side*side)*20<=#dv then
                local corner=1
                for j=2,4 do if dist(start,p[j])<dist(start,p[corner]) then corner=j end end
                local a,b,c,d=p[corner],p[corner%4+1],p[(corner+1)%4+1],p[(corner+2)%4+1]
                local function point(x,y)
                    local s,t=x/(side-1),y/(side-1);local r={}
                    local k=(base+y*side+x)*20+1;local normal=vec(dv,k);local dd=f32(dv,k+12)
                    for axis=1,3 do r[axis]=a[axis]*(1-s)*(1-t)+b[axis]*s*(1-t)+c[axis]*s*t+d[axis]*(1-s)*t+normal[axis]*dd end
                    return r
                end
                local step=(side-1)/2
                for y=0,side-2,step do for x=0,side-2,step do add({point(x,y),point(x+step,y),point(x+step,y+step),point(x,y+step)}) end end
            end
        end
        if #out>=FACE_LIMIT then break end
        coroutine.yield()
    end
    -- Read native static-prop visual meshes, not their axis-aligned bounding boxes.
    local propFaces,propCount=0,0
    if #props>=4 and #out<FACE_LIMIT-12 and file and file.Open and util and util.GetModelMeshes then
        local num=i32(props,1)
        if num>=0 and num<=32 and #props>=4+num*16 then
            local sp
            for i=0,num-1 do
                local p=5+i*16
                if props:sub(p,p+3)=="prps" and i16(props,p+4)==0 then
                    local off,len=i32(props,p+8)-go+1,i32(props,p+12)
                    if off>=1 and len>=12 and off+len-1<=#props then sp=props:sub(off,off+len-1) end
                    break
                end
            end
            if sp then
                local nd=i32(sp,1)
                if nd>0 and nd<=4096 and 4+nd*128+4<=#sp then
                    local off=5+nd*128
                    local leaves=i32(sp,off)
                    if leaves>=0 and off+4+leaves*2+4<=#sp then
                        off=off+4+leaves*2
                        local n=i32(sp,off);off=off+4
                        local stride=n>0 and (#sp-off+1)/n or 0
                        if n>0 and n<=100000 and stride>=56 and stride<=128 and stride%1==0 then
                            local mdls={}
                            local function metadata(idx)
                                if mdls[idx]~=nil then return mdls[idx] or nil end
                                local name=sp:sub(5+idx*128,4+(idx+1)*128):match("^([^%z]+)")
                                local result=false
                                if name and #name<128 and name:match("^models/[%w_/%-%. ]+%.mdl$") and not name:find("..",1,true) then
                                    local mf=file.Open(name,"rb","GAME")
                                    if mf then
                                        local b=mf:Read(152);mf:Close()
                                        if b and #b==152 and b:sub(1,4)=="IDST" then
                                            local a,c=vec(b,129),vec(b,141)
                                            if dist(a,c)<1 then a,c=vec(b,105),vec(b,117) end
                                            if c[1]>=a[1] and c[2]>=a[2] and c[3]>=a[3] and dist(a,c)>64^2 and dist(a,c)<(span*3)^2 then
                                                result={name=name,size=math.sqrt(dist(a,c))}
                                            end
                                        end
                                    end
                                end
                                mdls[idx]=result;return result or nil
                            end
                            local candidates={}
                            local kstep=math.max(1,math.ceil(n/500))
                            for i=0,n-1,kstep do
                                local p=off+i*stride;local idx=u16(sp,p+24)
                                if idx<nd then
                                    local m=metadata(idx)
                                    if m and m.size>=math.max(96,span*.008) then
                                        candidates[#candidates+1]={m=m,org=vec(sp,p),ang=vec(sp,p+12),skin=math.max(0,math.min(127,i32(sp,p+32)))}
                                    end
                                end
                                if i%20==0 then coroutine.yield() end
                            end
                            table.sort(candidates,function(a,b)return a.m.size>b.m.size end)
                            local chosen=math.min(54,#candidates)
                            local weight=0
                            for i=1,chosen do weight=weight+math.sqrt(candidates[i].m.size) end
                            local remaining=FACE_LIMIT-#out
                            local geometries={}
                            for i=1,chosen do
                                local entry=candidates[i]
                                local budget=math.max(18,math.min(152,math.floor(remaining*math.sqrt(entry.m.size)/weight/8)*8))
                                local key=entry.m.name..":"..entry.skin..":"..budget
                                local triangles=geometries[key]
                                if triangles==nil then
                                    triangles=simplifyModel(entry.m.name,entry.skin,budget) or false
                                    geometries[key]=triangles
                                end
                                if triangles then
                                    local org,ang=entry.org,entry.ang
                                    local x,y,z=ang[1]*math.pi/180,ang[2]*math.pi/180,ang[3]*math.pi/180
                                    local cp,sp0,cy,sy,cr,sr=math.cos(x),math.sin(x),math.cos(y),math.sin(y),math.cos(z),math.sin(z)
                                    local function transform(v)
                                        local a,b,c=v[1],v[2],v[3]
                                        return {org[1]+a*cp*cy+b*(sr*sp0*cy-cr*sy)+c*(cr*sp0*cy+sr*sy),org[2]+a*cp*sy+b*(sr*sp0*sy+cr*cy)+c*(cr*sp0*sy-sr*cy),org[3]-a*sp0+b*sr*cp+c*cr*cp}
                                    end
                                    local before=#out
                                    for _,t in ipairs(triangles) do add({transform(t[1]),transform(t[2]),transform(t[3])},true) end
                                    if #out>before then propCount=propCount+1;propFaces=propFaces+#out-before end
                                end
                                if #out>=FACE_LIMIT then break end
                                coroutine.yield()
                            end
                        end
                    end
                end
            end
        end
    end
    if #out==0 then error("no visible geometry") end
    return {faces=out, sourceFaces=count, bytes=used, propFaces=propFaces, propCount=propCount}
end
local function stop(panel)
    local j=panel._bfeMapJob
    if j and j.f then j.f:Close() end
    panel._bfeMapJob=nil
end
local function remember(id,value)
    clock=clock+1;value.age=clock;cache[id]=value
    local n=0;local old,age
    for k,v in pairs(cache) do n=n+1;if not age or v.age<age then old,age=k,v.age end end
    if n>CACHE_LIMIT then cache[old]=nil end
end
function H.Zoom(panel,delta)
    if not NetricsaBFE.IsActive or not NetricsaBFE.IsActive() then return false end
    panel._bfeMapZoomTarget=math.Clamp((panel._bfeMapZoomTarget or 1)*1.18^delta,.60,3.5)
    return true
end
function H.Begin(panel,id)
    if panel._bfeMapID==id then return end
    stop(panel);panel._bfeMapID=id;panel._bfeMapStart=RealTime()
    panel._bfeMapZoom=1;panel._bfeMapZoomTarget=1;panel._bfeMapZoomAt=RealTime()
    if not panel._bfeMapWheel then
        local prior=panel.OnMouseWheeled
        panel.OnMouseWheeled=function(self,delta)
            if H.Zoom(self,delta) then return true end
            if prior then return prior(self,delta) end
        end
        if panel.SetMouseInputEnabled then panel:SetMouseInputEnabled(true) end
        panel._bfeMapWheel=true
    end
    panel._bfeMapResult=nil
    if type(id)~="string" or #id>128 or not id:match("^[%w_%-]+$") then panel._bfeMapResult={error="INVALID MAP ID"};return end
    if cache[id] then clock=clock+1;cache[id].age=clock;panel._bfeMapResult=cache[id];return end
    local f=file.Open("maps/"..id..".bsp","rb","GAME")
    if not f then panel._bfeMapResult={error="MAP GEOMETRY UNAVAILABLE"};return end
    local j={f=f,id=id}
    j.co=coroutine.create(function() return parse(j) end);panel._bfeMapJob=j
    if not panel._bfeMapCleanup then
        panel._bfeMapCleanup=true
        local prior=panel.OnRemove
        panel.OnRemove=function(self) stop(self);if prior then prior(self) end end
    end
end
local function step(panel)
    local j=panel._bfeMapJob;if not j then return end
    local ok,result=coroutine.resume(j.co)
    if not ok or coroutine.status(j.co)=="dead" then
        stop(panel)
        panel._bfeMapResult=ok and result or {error="MAP GEOMETRY UNAVAILABLE"}
        panel._bfeMapStart=RealTime()
        remember(panel._bfeMapID,panel._bfeMapResult)
    end
end
function H.Paint(panel,w,h,id)
    H.Begin(panel,id);step(panel)
    local result=panel._bfeMapResult
    local font=NetricsaBFE.Font("text")
    if not result or result.error then
        draw.SimpleText(result and result.error or "SCANNING MAP GEOMETRY...",font,w/2,h/2,Color(232,145,62),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
        return
    end
    local t=math.max(0,RealTime()-panel._bfeMapStart)
    local phase=math.min(t/0.55,1)
    local yaw=(result.ship and 0.30 or 0.73)+t*0.075
    local cs,sn=math.cos(yaw),math.sin(yaw)
    local now=RealTime()
    local dt=math.max(0,math.min(now-(panel._bfeMapZoomAt or now),.1))
    panel._bfeMapZoomAt=now
    local oldZoom=panel._bfeMapZoom or 1
    panel._bfeMapZoom=oldZoom+((panel._bfeMapZoomTarget or 1)-oldZoom)*(1-math.exp(-dt*12))
    local scale=math.min(w*(result.ship and 0.84 or 0.61),h*0.83)*(.75+.25*phase)*panel._bfeMapZoom
    local polys={}
    for _,p in ipairs(result.faces) do
        local q={depth=0,tone=p.tone,model=p.model}
        for _,v in ipairs(p) do
            local x=v[1]*cs-v[2]*sn;local y=v[1]*sn+v[2]*cs
            q[#q+1]={x=w*.5+x*scale,y=h*.51+(y*.57-v[3]*.82)*scale}
            q.depth=q.depth+y*.82+v[3]*.57
        end
        q.depth=q.depth/#q;polys[#polys+1]=q
    end
    table.sort(polys,function(a,b)return a.depth<b.depth end)
    draw.NoTexture()
    for _,p in ipairs(polys) do
        if result.ship then surface.SetDrawColor(14+math.floor(p.tone*9),26+math.floor(p.tone*17),38+math.floor(p.tone*18),math.floor(240*phase))
        else surface.SetDrawColor(7+math.floor(p.tone*7),19+math.floor(p.tone*12),30+math.floor(p.tone*17),math.floor(187*phase)) end
        surface.DrawPoly(p)
        surface.SetDrawColor(231,126,37,math.floor((result.ship and (122+65*p.tone) or (p.model and (60+45*p.tone) or (105+45*p.tone)))*phase))
        for i=1,#p do local a,b=p[i],p[i%#p+1];surface.DrawLine(a.x,a.y,b.x,b.y) end
    end
end
H.Stop=stop
-- Diagnostic callable by offline GLua regression only: no files written.
H._Parse=parse