if not CLIENT then return end
-- Independent score/new-message HUD. No change to data, rewards, scanning or other addons.
NetricsaStyleHUD=NetricsaStyleHUD or {}
local H=NetricsaStyleHUD
local profiles={
 Revolution={mode="classic",score="rev_bead",mail="revolution_mail",digits="rev_digits",color={209,171,88},mailColor={255,81,55}},
 TFE={mode="classic",score="tfe_bead",mail="tfe_mail",digits="tse_digits",color={38,255,25},mailColor={42,255,34}},
 TSE={mode="classic",score="tse_bead",mail="tse_col_mail",digits="tse_digits",color={100,185,242},mailColor={255,63,51}},
 Red={mode="classic",score="tse_bead",mail="tse_mail",digits="tse_digits",color={255,82,82},mailColor={255,143,105}},
 Orange={mode="classic",score="rev_bead",mail="revolution_mail",digits="rev_digits",color={255,153,35},mailColor={255,222,65}},
 Yellow={mode="classic",score="rev_bead",mail="revolution_mail",digits="rev_digits",color={255,235,66},mailColor={255,130,32}},
 WX2={mode="classic",score="warped_bead",mail="warped_mail",digits="rev_digits",color={0,255,169},mailColor={89,247,255}},
 SSEE={mode="classic",score="ssee_fc",mail="modern_mail",digits="modern_digits",color={255,179,43},mailColor={255,220,80}},
 ["TFE-HD"]={mode="hd",score="hd_score",mail="hd_mail",color={92,235,77}},
 ["TSE-HD"]={mode="hd",score="hd_score",mail="hd_mail",color={145,188,207}},
 ["NE-HD"]={mode="hd",score="hd_score",mail="hd_mail",color={207,133,187}},
 ["HD Beta"]={mode="hd",score="hd_score",mail="hd_mail",color={220,220,220}},
 BFE={mode="bfe",score="bfe_score",mail="bfe_mail",color={242,238,222}},
 SSXBOX={mode="console",mail="xbox_hud_envelope",digits="xbox_digits",color={255,233,32},scoreY=.102,mailY=.108,period=.67,numberHeight=50,group=true},
 ["Next Encounter"]={mode="console",mail="next_encounter_hud_envelope",digits="xbox_digits",color={255,236,35},scoreY=.055,mailY=.077,period=.50,numberHeight=45},
 SS2={mode="ss2",score="ss2_score",mail="ss2_mail",color={255,255,255}},
 SSA={mode="pixel",digits="advance_digits",color={255,231,37},border={86,247,29},bg={0,43,0},shape="advance"},
 ["Build Engine"]={mode="pixel",color={126,233,225},border={84,174,173},bg={5,31,33},shape="build"},
 BD={mode="bogus",color={231,241,247},border={230,157,34},bg={13,31,43}},
 ["Serious Sam Alpha"]={mode="alpha_native",score="alpha_target",color={0,230,0},border={42,211,28},bg={4,39,12},shape="block",font="NetricsaHUDAlpha"},
 HL={mode="halflife",color={255,177,0},border={244,132,0},shape="lambda"},
 OPFOR={mode="halflife",color={102,224,53},border={57,157,30},shape="lambda"},
 Combine={mode="tech",color={139,206,255},border={78,141,195},bg={10,28,52},shape="combine"},
 ["Araxer's Bestiary"]={mode="pixel",color={254,230,182},border={145,108,66},bg={64,42,29},shape="block"},
 Oblivion={mode="parchment",color={88,40,17},border={132,83,33}},
 ["MediEvil: Resurrection"]={mode="parchment",color={88,40,17},border={132,83,33}},
    ["I Hate Running Backwards"]={mode="comic",color={255,255,250},border={220,43,51}},
 Q4M={mode="tech",color={208,231,191},border={99,155,87},bg={20,34,25},shape="marine"},
 Q4S={mode="tech",color={255,122,79},border={184,57,42},bg={37,13,11},shape="strogg"},
 Q4CW={mode="tech",color={220,237,252},border={87,154,209},bg={16,29,47},shape="coldwar"},
 Shatterverse={mode="comic",color={255,255,255},border={242,205,49}},
 Jackoverse={mode="tech",color={255,255,255},border={239,111,35},bg={28,38,57},shape="jackoverse"},
 ["Someone Fishy"]={mode="fishy",color={45,18,63},border={9,113,166},bg={194,213,248}},
 ["The Suffering"]={mode="parchment",color={50,36,21},border={92,69,39}},
 ["NETRISCA v2.01"]={mode="prototype",color={0,221,255},border={239,0,239}},
}
H.Profiles=profiles
local materials={}
local function material(n)
 if not n then return end
 if not materials[n] then materials[n]=Material("netricsa/style_hud/"..n..".png","noclamp smooth") end
 local m=materials[n]
 return m and not m:IsError() and m or nil
end
local alpha=function(c,a)return Color(c.r or c[1],c.g or c[2],c.b or c[3],a or 255)end
local white={255,255,255}
local function rect(x,y,w,h,c)
 surface.SetDrawColor(c);surface.DrawRect(x,y,w,h)
end
local function outline(x,y,w,h,c)
 surface.SetDrawColor(c);surface.DrawOutlinedRect(x,y,w,h,1)
end
local function line(x,y,X,Y,c)
 surface.SetDrawColor(c);surface.DrawLine(x,y,X,Y)
end
local function icon(n,x,y,w,h,c)
 local m=material(n);if not m then return false end
 local mw,mh=m:Width(),m:Height()
 if mw<1 or mh<1 then return false end
 local scale=math.min(w/mw,h/mh);local a,b=mw*scale,mh*scale
 surface.SetMaterial(m);surface.SetDrawColor(c or Color(255,255,255))
 surface.DrawTexturedRect(x+(w-a)/2,y+(h-b)/2,a,b)
 return true
end
local dimensions={tse_digits={28,36},rev_digits={28,36},modern_digits={33,66},xbox_digits={82,130},hd_digits={90,135},advance_digits={8,12},alpha_digits={24,32}}
-- Serious Sam SWEPs computes its bottom icon frame from ScrH()/14.75
-- multiplied by SeriousHUD:GetHUDScale(). Use the same height as the reference
-- for our independent score/mail indicators, even if the bottom HUD is disabled.
-- Very narrow windows remain usable rather than producing overlapping counters.
function H.IndicatorHeight()
 local native=1
 if SeriousHUD and type(SeriousHUD.GetHUDScale)=="function" then
  local ok,value=pcall(SeriousHUD.GetHUDScale,SeriousHUD)
  if ok and type(value)=="number" and value==value and value>0 and value<math.huge then native=value end
 end
 return math.max(1,math.min(ScrH()/14.75*native,ScrW()*.12,ScrH()*.12))
end
local function positionScale()
 return math.Clamp(math.min(ScrW()/1366,ScrH()/768),.25,2.5)
end
local bases={fishy=30,classic=28,hd=25,bfe=21,pixel=27,halflife=27,tech=29,parchment=28,prototype=26,bogus=28,alpha_native=27,ss2=36,comic=40,console=50}
local function scale(p)
 return H.IndicatorHeight()/(bases[p.mode] or 28)
end
local fontSpecs,createdFits={},{}
local fontsSize=0
local function fonts(s)
 local key=math.floor(s*100+.5)
 if key==fontsSize then return end;fontsSize=key
 local function make(n,f,h,weight,aa,italic)
  local spec={font=f,size=math.max(9,math.floor(h*s+.5)),weight=weight,antialias=aa,italic=italic or false,extended=true}
  fontSpecs[n]=spec;surface.CreateFont(n,spec)
 end
 make("NetricsaHUDNormal","Trebuchet MS",23,900,true)
 make("NetricsaHUDHD","Myriad Pro Cond",22,700,true)
 make("NetricsaHUDSS2","Verdana",31,1000,true)
 make("NetricsaHUDPixel","Netricsa Classic Console",22,800,false)
 make("NetricsaHUDAlpha","Netricsa Alpha Console",22,400,false)
 make("NetricsaHUDTech","Consolas",23,800,true)
 make("NetricsaHUDJack","Jackoverse Head",23,400,true)
 make("NetricsaHUDFishy","Amatic SC",31,700,true)
 make("NetricsaHUDPaper","Georgia",23,700,true)
 make("NetricsaHUDComic","Arial Narrow",34,1000,true,true)
 make("NetricsaHUDLabel","Arial",13,500,true,true)
end
local function numeric(v)
 v=tonumber(v) or 0
 if v~=v or v==math.huge or v==-math.huge then v=0 end
 return string.format("%.0f",math.max(0,math.floor(v)))
end
-- Measured alpha bounds of all ten digits in the existing atlases. Crop only
-- transparent vertical padding; the pixel aspect ratio and original art stay intact.
local ink={tse_digits={2,33},rev_digits={2,33},modern_digits={13,53},xbox_digits={17,115},hd_digits={5,130},advance_digits={2,9},alpha_digits={0,31}}
local function digitGeometry(d,trim)
 local ds=dimensions[d]
 if not ds then return end
 local lo,hi=0,ds[2]
 if trim and ink[d] then lo,hi=ink[d][1],ink[d][2] end
 return ds[1]/(hi-lo),lo/ds[2],hi/ds[2]
end
local function digitWidth(t,d,h,trim)
 local ratio=digitGeometry(d,trim);local spaces=select(2,t:gsub(" ",""));return ratio and (#t-spaces*.48)*h*ratio or 0
end
local function fitFont(t,name,maxw)
 surface.SetFont(name);local w,h=surface.GetTextSize(t)
 local spec=fontSpecs[name]
 if not spec or w<=maxw or w<=0 then return name,w,h end
 local sz=math.max(4,math.floor(spec.size*maxw/w*.98))
 while true do
  local key=name.."_Fit"..sz
  if not createdFits[key] then
   surface.CreateFont(key,{font=spec.font,size=sz,weight=spec.weight,antialias=spec.antialias,italic=spec.italic,extended=true})
   createdFits[key]=true
  end
  surface.SetFont(key);local tw,th=surface.GetTextSize(t)
  if tw<=maxw or sz<=4 then return key,tw,th end
  sz=sz-1
 end
end
local function number(t,x,y,h,d,c,align,maxw,trim)
 local ratio,v,V=digitGeometry(d,trim);local m=material(d)
 if not ratio or not m then
  local font=fitFont(t,"NetricsaHUDNormal",maxw or ScrW()*.42)
  draw.SimpleTextOutlined(t,font,x,y+h*.5,c,align or TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER,1,Color(0,0,0,220));return
 end
 local w=h*ratio
 local total=digitWidth(t,d,h,trim)
 if maxw and total>maxw then local old=h;h=h*maxw/total;y=y+(old-h)*.5;w=h*ratio;total=maxw end
 if align==TEXT_ALIGN_CENTER then x=x-total/2 elseif align==TEXT_ALIGN_RIGHT then x=x-total end
 if d=="advance_digits" then render.PushFilterMin(TEXFILTER.POINT);render.PushFilterMag(TEXFILTER.POINT) end
 surface.SetMaterial(m);surface.SetDrawColor(c)
 local at=x
 for i=1,#t do local ch=t:sub(i,i);local j=tonumber(ch)
  if j then surface.DrawTexturedRectUV(at,y,w,h,j/10,v,(j+1)/10,V) end
  at=at+w*(ch==" " and .52 or 1)
 end
 if d=="advance_digits" then render.PopFilterMag();render.PopFilterMin() end
end
local function text(t,font,x,y,c,align,stroke,strokeColor)
 if stroke and stroke>0 then draw.SimpleTextOutlined(t,font,x,y,c,align,TEXT_ALIGN_CENTER,stroke,strokeColor or Color(0,0,0,225))
 else draw.SimpleText(t,font,x,y,c,align,TEXT_ALIGN_CENTER) end
end
local pname,prev
function H.Resolve()
 if not STYLES or not NetricsaStyle then return profiles.Revolution,"Revolution" end
 if prev~=NetricsaStyle then
  prev=NetricsaStyle;pname=nil
  for k,v in pairs(STYLES) do if v==NetricsaStyle then pname=k;break end end
 end
 return profiles[pname] or profiles.Revolution,pname
end
-- A crisp envelope and abstract score mark for themes with no native score/mail art.
local function glyph(kind,x,y,w,h,c,s,variant)
 local u=math.max(1,math.floor(s+.5))
 if kind=="mail" then
  local bx,by=x+w*.11,y+h*.22;local bw,bh=w*.78,h*.56
  rect(bx,by,bw,bh,Color(0,0,0,100));outline(bx,by,bw,bh,c)
  line(bx,by,bx+bw/2,by+bh*.56,c);line(bx+bw,by,bx+bw/2,by+bh*.56,c)
  line(bx,by+bh,bx+bw*.31,by+bh*.43,c);line(bx+bw,by+bh,bx+bw*.69,by+bh*.43,c)
 elseif variant=="lambda" then
  line(x+w*.36,y+h*.1,x+w*.60,y+h*.48,c);line(x+w*.6,y+h*.48,x+w*.8,y+h*.91,c)
  line(x+w*.60,y+h*.48,x+w*.23,y+h*.9,c);line(x+w*.2,y+h*.1,x+w*.38,y+h*.1,c)
 elseif variant=="block" or variant=="advance" or variant=="bogus" then
  -- Pixel medal rendered on an integer grid, not blurred vector art.
  for row,mask in ipairs({"0011100","0111110","1110111","1100011","1110111","0111110","0011100"})do
   for col=1,7 do if mask:sub(col,col)=="1" then rect(math.floor(x+(col-1)*w/7),math.floor(y+(row-1)*h/7),math.max(1,math.floor(w/7)),math.max(1,math.floor(h/7)),c) end end
  end
 else
  local cx,cy=x+w/2,y+h/2;local r=math.min(w,h)*.36
  if variant=="strogg" then
   line(cx-r,cy-r,cx+r,cy+r,c);line(cx+r,cy-r,cx-r,cy+r,c);outline(cx-r,cy-r,r*2,r*2,c)
  else
   line(cx,cy-r,cx+r,cy,c);line(cx+r,cy,cx,cy+r,c);line(cx,cy+r,cx-r,cy,c);line(cx-r,cy,cx,cy-r,c)
   rect(cx-u,cy-u,u*2,u*2,c)
  end
 end
end
local function classic(p,t,mail,s,a)
 local c=alpha(mail and (p.mailColor or p.color) or p.color,a)
 local border=alpha(p.color,math.floor(a*.58));local h=28*s;local nh=.78*h;local iw=h
 local margin=math.min(ScrH()/80,ScrW()*.035);local b=positionScale()
 local w=math.max(65*s,digitWidth(t,p.digits,nh,true)+12*s)
 w=math.min(w,math.max(1,ScrW()*.45-margin-iw-3*s))
 local x=mail and ScrW()-margin-iw-w-3*s or margin;local y=5*b
 rect(x,y,iw,h,Color(13,14,10,105));rect(x+iw+3*s,y,w,h,Color(12,13,10,118))
 outline(x,y,iw,h,border);outline(x+iw+3*s,y,w,h,border)
 icon(mail and p.mail or p.score,x+2*s,y+2*s,iw-4*s,h-4*s,alpha(white,a))
 number(t,x+iw+3*s+w/2,y+(h-nh)/2,nh,p.digits,c,TEXT_ALIGN_CENTER,math.max(1,w-5*s),true)
end
local function hd(p,t,mail,s,a,bfe)
 local c=alpha(p.color,a);local b=positionScale()
 local ih=21*s;local margin=20*b
 local font,tw=fitFont(t,"NetricsaHUDHD",math.max(1,ScrW()*.44-margin-ih-17*s))
 local w=ih+tw+12*s;local x=mail and ScrW()-margin-w or margin;local y=(bfe and 37 or 26)*b
 if not bfe then rect(x-3*s,y-2*s,w+5*s,ih+4*s,Color(11,14,13,115)) end
 icon(mail and p.mail or p.score,x,y,ih,ih,bfe and alpha(white,a) or c)
 text(t,font,x+ih+4*s,y+ih/2,c,TEXT_ALIGN_LEFT,bfe and math.max(1,math.floor(s+0.4)) or 0)
end
local function grouped(t)
 local out={};local n=#t
 for i=1,n do out[#out+1]=t:sub(i,i);if i<n and (n-i)%3==0 then out[#out+1]=" " end end
 return table.concat(out)
end
local function console(p,t,mail,s,a)
 if not mail then
  if p.group then t=grouped(t) end
  local h=(p.numberHeight or 45)*s*.79
  number(t,ScrW()/2,ScrH()*(p.scoreY or .055)-h/2,h,p.digits,alpha(white,255),TEXT_ALIGN_CENTER,ScrW()*.36,true)
  return
 end
 -- Reference video: yellow envelope switches fully on/off, with no unread number.
 -- Xbox ~0.67s cycle, Next Encounter ~0.50s; both anchor at the original right margin.
 if RealTime()%(p.period or .67)>=(p.period or .67)/2 then return end
 local ih=H.IndicatorHeight()*.80;local iw=ih*43/32
 icon(p.mail,ScrW()*.918-iw/2,ScrH()*(p.mailY or .08)-ih/2,iw,ih,alpha(white,255))
end
local function ss2(p,t,mail,s,a)
 local c=alpha(white,a);local stroke=alpha({30,29,118},a)
 local b=positionScale()
 if not mail then
  local font=fitFont(t,"NetricsaHUDSS2",ScrW()*.34)
  text(t,font,ScrW()/2,66*b,c,TEXT_ALIGN_CENTER,math.max(2,math.floor(2*s)),stroke);return
 end
 local h=H.IndicatorHeight();local iw=h*.70;local margin=20*b
 local font,tw=fitFont(t,"NetricsaHUDSS2",math.max(1,ScrW()*.34-margin-iw-8*s))
 icon(p.mail,ScrW()-margin-iw-6*s-tw,24*b,iw,h,alpha(white,a))
 text(t,font,ScrW()-margin,24*b+h*.5,c,TEXT_ALIGN_RIGHT,math.max(2,math.floor(2*s)),stroke)
end
local function pixel(p,t,mail,s,a)
 local c=alpha(p.color,a);local border=alpha(p.border,a*.80);local h=27*s;local iw=25*s;local font=p.font or "NetricsaHUDPixel"
 local b=positionScale();local margin=14*b
 local usable=math.max(1,ScrW()*.44-margin-iw-5*s)
 local tw
 if p.digits then tw=digitWidth(t,p.digits,.78*h,true) else font,tw=fitFont(t,font,math.max(1,usable-8*s)) end
 local w=math.min(math.max(42*s,tw+8*s),usable)
 local x=mail and ScrW()-margin-iw-w-3*s or margin;local y=13*b
 if p.shape=="block" then
  rect(x+2*s,y+2*s,iw+w+3*s,h,Color(0,0,0,150));rect(x,y,iw+w+3*s,h,alpha(p.bg,220));outline(x,y,iw+w+3*s,h,border)
 else
  rect(x,y,iw+w+3*s,h,alpha(p.bg,180));outline(x,y,iw+w+3*s,h,border);line(x+iw,y,x+iw,y+h,border)
  if p.shape=="build" then rect(x,y+h-2*s,iw+w+3*s,2*s,border) end
 end
 glyph(mail and "mail" or "score",x+3*s,y+3*s,iw-6*s,h-6*s,c,s,p.shape)
 if p.digits then number(t,x+iw+3*s+w/2,y+h*.11,h*.78,p.digits,c,TEXT_ALIGN_CENTER,math.max(1,w-3*s),true)
 else text(t,font,x+iw+3*s+w/2,y+h/2,c,TEXT_ALIGN_CENTER,p.shape=="block" and 1 or 0) end
end
local function halflife(p,t,mail,s,a)
 local c=alpha(p.color,a);local h=27*s;local b=positionScale();local margin=22*b
 local maxw=math.max(1,ScrW()*.44-margin-29*s)
 local nh=h*.80;local tw=math.min(digitWidth(t,"hd_digits",nh,true),maxw)
 local x=mail and ScrW()-margin-tw-29*s or margin;local y=15*b
 glyph(mail and "mail" or "score",x,y,24*s,h,c,s,p.shape)
 number(t,x+29*s,y+(h-nh)*.5,nh,"hd_digits",c,TEXT_ALIGN_LEFT,maxw,true)
end
local function tech(p,t,mail,s,a)
 local c=alpha(p.color,a);local b=alpha(p.border,a*.85);local h=29*s;local pos=positionScale();local margin=19*pos
 local cap=math.max(1,ScrW()*.44-margin)
 local font,tw=fitFont(t,p.shape=="jackoverse" and "NetricsaHUDJack" or "NetricsaHUDTech",math.max(1,cap-35*s))
 local w=math.min(math.max(72*s,tw+35*s),cap)
 local x=mail and ScrW()-margin-w or margin;local y=13*pos
 rect(x,y,w,h,alpha(p.bg,180))
 line(x,y,x+w-9*s,y,b);line(x+w-9*s,y,x+w,y+9*s,b)
 line(x,y+h,x+w,y+h,b);line(x,y,x,y+h,b)
 if p.shape=="strogg" then rect(x,y,4*s,h,b) elseif p.shape=="coldwar" then line(x,y+3*s,x+w-12*s,y+3*s,b) elseif p.shape=="jackoverse" then for i=0,math.floor(w/(8*s))-1 do rect(x+i*8*s,y,4*s,3*s,Color(223,177,30,a))end end
 glyph(mail and "mail" or "score",x+4*s,y+3*s,25*s,h-6*s,c,s,p.shape)
 text(t,font,x+32*s,y+h/2,c,TEXT_ALIGN_LEFT,1,Color(0,0,0,180))
end
local function parchment(p,t,mail,s,a)
 local c=alpha(p.color,a);local border=alpha(p.border,a);local h=28*s
 local b=positionScale();local margin=18*b;local cap=math.max(1,ScrW()*.44-margin)
 local font,tw=fitFont(t,"NetricsaHUDPaper",math.max(1,cap-33*s));local w=math.min(math.max(73*s,tw+33*s),cap)
 local x=mail and ScrW()-margin-w or margin;local y=17*b
 rect(x,y,w,h,Color(232,209,158,220));outline(x,y,w,h,border);outline(x+3*s,y+3*s,w-6*s,h-6*s,alpha(p.border,120))
 glyph(mail and "mail" or "score",x+4*s,y+2*s,24*s,h-4*s,c,s)
 text(t,font,x+31*s,y+h/2,c,TEXT_ALIGN_LEFT,0)
end
local labels={ru="Счёт",en="Score",fr="Score",de="Punkte"}
local function comic(p,t,mail,s,a)
 local c=alpha(white,a)
 local b=positionScale()
 if not mail then
  local label=labels[CurrentLang] or labels.en
  local labelFont,_,lh=fitFont(label,"NetricsaHUDLabel",ScrW()*.34)
  local font,_,fh=fitFont(t,"NetricsaHUDComic",ScrW()*.34)
  local y=24*b
  text(label,labelFont,ScrW()/2,y,c,TEXT_ALIGN_CENTER,1)
  text(t,font,ScrW()/2,y+lh*.5+4*b+fh*.5,c,TEXT_ALIGN_CENTER,math.max(2,math.floor(2*s)));return
 end
 local margin=24*b;local h=H.IndicatorHeight()*.85
 local font,tw=fitFont(t,"NetricsaHUDComic",math.max(1,ScrW()*.34-margin-h-4*s))
 glyph("mail",ScrW()-margin-tw-h-4*s,21*b,h,h,alpha(p.border,a),s)
 text(t,font,ScrW()-margin,21*b+h*.5,c,TEXT_ALIGN_RIGHT,math.max(1,math.floor(s)))
end
-- There is no score/letter HUD in the original screenshot; this is a discreet Derma-style extension.
local function prototype(p,t,mail,s,a)
 local h=26*s;local b=positionScale();local margin=14*b;local cap=math.max(1,ScrW()*.44-margin)
 local font,tw=fitFont(t,"NetricsaHUDNormal",math.max(1,cap-34*s));local w=math.min(math.max(52*s,tw+34*s),cap)
 local x=mail and ScrW()-margin-w or margin;local y=10*b
 rect(x,y,w,h,Color(35,35,35,170));outline(x,y,w,h,alpha(p.border,a))
 rect(x+2*s,y+2*s,w-4*s,h-4*s,Color(232,232,232,180))
 glyph(mail and "mail" or "score",x+5*s,y+3*s,22*s,h-6*s,alpha({40,40,40},a),s)
 text(t,font,x+29*s,y+h/2,alpha({36,36,36},a),TEXT_ALIGN_LEFT,0)
end
-- Bogus Detour reference: message globe at upper-left, PRESS [bind] above it.
-- Score is our own matching adaptation, not a purported native counter.
local function bogus(p,t,mail,s,a)
 local h=28*s;local b=positionScale();local x=12*b;local y=12*b;local cap=math.max(1,ScrW()*.44-x)
 local font,tw=fitFont(t,"NetricsaHUDPixel",math.max(1,cap-39*s))
 local w=math.min(math.max(46*s,tw+39*s),cap)
 if not mail then
  x=ScrW()-12*b-w;rect(x,y,w,h,Color(4,12,17,150))
  text(t,font,x+w-7*s,y+h*.5,alpha(p.color,a),TEXT_ALIGN_RIGHT,1)
  return
 end
 local globe={"000111000","001111100","011222110","112221111","112221221","111122221","011122210","001111100","000111000"}
 local d=math.max(1,math.floor(3*s));local g=9*d
 local bind="N";if GetConVar then local cv=GetConVar("netricsa_open_key");if cv then bind=string.sub(cv:GetString():upper(),1,12) end end
 local prefix=({ru="ЖМИ ",fr="TOUCHE ",de="DRÜCKE "})[CurrentLang] or "PRESS "
 local bindFont,_,bindHeight=fitFont(prefix..bind,"NetricsaHUDLabel",cap)
 draw.SimpleTextOutlined(prefix..bind,bindFont,x,y,alpha(p.color,a),TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP,1,Color(0,0,0,230))
 y=y+bindHeight+3*b
 rect(x,y,w,math.max(h,g+4*s),Color(5,15,20,155))
 for row,mask in ipairs(globe)do for col=1,9 do local v=mask:sub(col,col);if v~="0"then
  local cc=v=="2" and {92,222,39} or {25,140,237}
  if row>=7 or col>=8 then cc=v=="2" and {30,146,34} or {15,75,151}end
  rect(x+2*s+(col-1)*d,y+2*s+(row-1)*d,d,d,alpha(cc,a))
 end end end
 text(t,font,x+g+12*s,y+math.max(h,g+4*s)/2,alpha(p.color,a),TEXT_ALIGN_LEFT,1)
end
-- Evaluation Alpha uses a full-color bullseye and original embossed Numbers2 digits,
-- flush with the upper left corner; there is no translucent score frame.
local function alphaNative(p,t,mail,s,a)
 if mail then return pixel(p,t,true,s,a) end
 local b=positionScale();local h=math.min(math.max(64*b,H.IndicatorHeight()),ScrW()*.15,ScrH()*.14)
 icon(p.score,0,0,h,h,Color(255,255,255))
 number(t,h+7*b,0,h,"alpha_digits",Color(0,230,0),TEXT_ALIGN_LEFT,math.max(1,ScrW()*.44-h-7*b),true)
end
-- Pastel identity-card counters adapted from the wiki, not a purported native game HUD.
local function fishy(p,t,mail,s,a)
 local h=30*s;local pos=positionScale();local margin=14*pos;local cap=math.max(1,ScrW()*.44-margin)
 local font,tw=fitFont(t,"NetricsaHUDFishy",math.max(1,cap-39*s))
 local w=math.min(math.max(68*s,tw+39*s),cap);local x=mail and ScrW()-margin-w or margin;local y=12*pos
 draw.RoundedBox(math.floor(h*.35),x,y+3*s,w,h,Color(72,22,37,math.floor(a*.65)))
 draw.RoundedBox(math.floor(h*.35),x,y,w,h,Color(255,251,238,math.floor(a*.94)))
 draw.RoundedBox(math.floor(h*.26),x+2*s,y+2*s,h-4*s,h-4*s,mail and Color(180,0,124,a) or Color(29,32,94,a))
 if mail then
  glyph("mail",x+5*s,y+5*s,h-10*s,h-10*s,Color(255,255,255,a),s)
 else
  -- A pearl is the Someone Fishy currency / score symbol, not a diamond medal.
  -- The lilac lower crescent and round highlight stay legible at HUD scale.
  local px,py,size=x+4*s,y+4*s,h-8*s
  draw.RoundedBox(math.floor(size*.5),px,py,size,size,Color(207,195,235,a))
  local b=size*.91
  draw.RoundedBox(math.floor(b*.5),px+(size-b)*.5,py+size*.015,b,b,Color(247,245,251,a))
  local shine=size*.34
  draw.RoundedBox(math.floor(shine*.5),px+size*.20,py+size*.13,shine,shine,Color(255,255,255,a))
 end
 text(t,font,x+h+5*s,y+h*.5,alpha(p.color,a),TEXT_ALIGN_LEFT,0)
end
local renderers={fishy=fishy,alpha_native=alphaNative,classic=classic,console=console,ss2=ss2,pixel=pixel,halflife=halflife,tech=tech,parchment=parchment,comic=comic,prototype=prototype,bogus=bogus}
-- Explicit signatures; in Lua only a trailing vararg expands.
renderers.hd=function(p,t,mail,s,a)hd(p,t,mail,s,a,false)end
renderers.bfe=function(p,t,mail,s,a)hd(p,t,mail,s,a,true)end
function H.Draw(value,mail)
 local p=H.Resolve();local s=scale(p);fonts(s)
 local t=numeric(value)
 if mail and (tonumber(value) or 0)<=0 then return end
 local a=mail and math.floor(190+65*(.5+.5*math.sin(RealTime()*5))) or 255
 (renderers[p.mode] or classic)(p,t,mail,s,a)
end
function H.DrawScore(value)H.Draw(value,false)end
function H.DrawMail(value)H.Draw(value,true)end


