local U=require(script.Parent.Util);local Symbol=require(script.Parent.Symbol);local Icons=require(script.Parent.Icons)
local H={};H.__index=H
local UIS=game:GetService("UserInputService")
local sizes={clock=Vector2.new(116,58),profile=Vector2.new(124,58),dock=Vector2.new(136,44),cross=Vector2.new(18,18)}
local function setText(label,value)
 if label.Text~=value then label.Text=value end
end
local function center(p,t,size) local n=U.label(p,t,size);n.TextXAlignment=Enum.TextXAlignment.Center;return n end
function H.new(scope,parent,preview,go,drag,close,showPanels)
 local self=setmetatable({view=parent,preview=preview,widgets={},markers={},extras={},spark={},time=0,paintAt=0,dockIcons={}},H)
 self.layer=U.frame(parent,"Directions",nil,nil,nil,1);self.layer.ClipsDescendants=true
 for i=1,9 do
  local n=U.frame(parent,"Dust",UDim2.fromScale((i*.617)%1,(i*.349)%1),UDim2.fromOffset(2+i%2,2+i%2),nil,.54)
  U.corner(n,8);self.spark[i]=n
 end
 for _,k in {"clock","profile","dock","cross"} do
  local d=sizes[k]
  local p=U.new(if k=="cross" then "Frame" else "CanvasGroup",{Name=k,BackgroundTransparency=1,Size=UDim2.fromOffset(d.X,d.Y),BorderSizePixel=0,ZIndex=3},parent)
  -- A gradient on a CanvasGroup tints the entire composited texture.
  -- Put glass shading on a separate first child; leave text and glyphs untouched.
  local background=U.frame(p,"GlassBackground",nil,nil,Color3.new(1,1,1),0)
  background.Active=false
  background.Interactable=false
  background.ZIndex=1
  background.Visible=k~="cross"
  local g=U.gradient(background,Color3.fromRGB(53,40,75),Color3.fromRGB(22,21,36))
  U.corner(background,if k=="cross" then 0 else 15)
  U.corner(p,if k=="cross" then 0 else 15)
  local rim=U.stroke(p,Color3.fromRGB(189,156,255),.4,1.15)
  local scale=U.new("UIScale",{},p)
  self.widgets[k]={p=p,g=g,background=background,rim=rim,scale=scale}
  -- Safe startup placement before the first style/render pass.
  if k=="dock" then p.AnchorPoint=Vector2.new(.5,1);p.Position=UDim2.new(.5,0,1,-14)
  elseif k=="clock" then p.AnchorPoint=Vector2.new(0,1);p.Position=UDim2.new(0,14,1,-14)
  elseif k=="profile" then p.AnchorPoint=Vector2.new(0,1);p.Position=UDim2.new(0,138,1,-14)
  else p.AnchorPoint=Vector2.new(.5,.5);p.Position=UDim2.fromScale(.5,.5) end
  if drag then
   p.Active=true
   scope:on(p.InputBegan,function(i) drag(i,k,p,parent) end)
  end
 end
 local clock=self.widgets.clock.p
 self.clock=U.label(clock,"--:--",21,UDim2.fromOffset(13,6),UDim2.new(1,-24,0,29))
 self.clockSub=U.label(clock,"AETHER · TIME",9,UDim2.fromOffset(13,34),UDim2.new(1,-23,0,15))
 local profile=self.widgets.profile.p
 self.profileDot=U.frame(profile,"Online",UDim2.fromOffset(13,18),UDim2.fromOffset(7,7),Color3.fromRGB(152,240,210))
 U.corner(self.profileDot,9)
 self.profileTitle=U.label(profile,"PERFORMANCE",9,UDim2.fromOffset(25,9),UDim2.new(1,-43,0,18))
 self.name=U.label(profile,"",15,UDim2.fromOffset(14,28),UDim2.new(1,-27,0,22))
 local dock=self.widgets.dock.p
 local b=U.button(dock,"A E T H E R")
 b.Name="OpenAetherMenu";b.Size=UDim2.new(1,-10,1,-10);b.Position=UDim2.fromOffset(5,5)
 b.TextSize=13;b.ZIndex=4;b.BackgroundTransparency=.18
 self.menuButton=b
 if preview then b.Active=false;b.Interactable=false;b.AutoButtonColor=false
 else scope:on(b.Activated,function() go() end) end
 local cr=self.widgets.cross.p
 cr.BackgroundTransparency=1
 self.widgets.cross.rim.Enabled=false
 self.reticleRoot=U.frame(cr,"ShiftReticle",UDim2.fromScale(.5,.5),UDim2.fromScale(1,1),nil,1)
 self.reticleRoot.AnchorPoint=Vector2.new(.5,.5);self.reticleRoot.Active=false
 self.reticleEdges={};self.reticleGlowEdges={}
 for i=1,48 do
  local glow=U.frame(self.reticleRoot,"SoftGlow"..i,nil,UDim2.fromOffset(1,1),Color3.new(1,1,1),1)
  glow.AnchorPoint=Vector2.new(.5,.5);glow.Active=false;glow.Interactable=false;glow.Visible=false;glow.ZIndex=4
  U.new("UICorner",{CornerRadius=UDim.new(.5,0)},glow);self.reticleGlowEdges[i]=glow
  local edge=U.frame(self.reticleRoot,"Line"..i,nil,UDim2.fromOffset(1,1),Color3.new(1,1,1),0)
  edge.AnchorPoint=Vector2.new(.5,.5);edge.Active=false;edge.Interactable=false;edge.Visible=false;edge.ZIndex=5
  U.new("UICorner",{CornerRadius=UDim.new(.5,0)},edge);self.reticleEdges[i]=edge
 end
 -- A read-only key display. It neither intercepts nor generates any game input.
 self.inputRoot=U.new("CanvasGroup",{Name="InputOverlay",AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromOffset(172,114),BackgroundTransparency=1,Active=false,Interactable=false,Visible=false,ZIndex=6},parent)
 self.inputKeys={}
 for _,def in {
  {"W",60,4,42,Enum.KeyCode.W},{"A",14,42,42,Enum.KeyCode.A},{"S",60,42,42,Enum.KeyCode.S},{"D",106,42,42,Enum.KeyCode.D},
  {"SPACE",14,80,134,Enum.KeyCode.Space},{"SHIFT",106,4,58,Enum.KeyCode.LeftShift},
  {"LMB",2,118,81,Enum.UserInputType.MouseButton1},{"RMB",88,118,81,Enum.UserInputType.MouseButton2}
 } do
  local key=U.frame(self.inputRoot,"Key_"..def[1],UDim2.fromOffset(def[2],def[3]),UDim2.fromOffset(def[4],34),Color3.fromRGB(33,27,49),.18)
  key.Active=false;key.Interactable=false;key.ZIndex=7;U.corner(key,8)
  local rim=U.stroke(key,Color3.fromRGB(185,155,231),.55,1)
  local label=center(key,def[1],12);label.ZIndex=8
  table.insert(self.inputKeys,{p=key,rim=rim,label=label,code=def[5],mouse=def[1]=="LMB" or def[1]=="RMB"})
 end
 self.wallhop=U.new("CanvasGroup",{Name="WallhopHelper",AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromOffset(210,86),BackgroundColor3=Color3.fromRGB(28,22,44),BackgroundTransparency=.15,Active=false,Interactable=false,Visible=false,ZIndex=6},parent)
 U.corner(self.wallhop,12);U.stroke(self.wallhop,Color3.fromRGB(177,146,255),.35,1)
 self.wallhopScale=U.new("UIScale",{},self.wallhop)
 self.wallhopTitle=U.label(self.wallhop,"WALLHOP  /  PRACTICE",10,UDim2.fromOffset(12,7),UDim2.fromOffset(186,16))
 self.wallhopText=U.label(self.wallhop,"READY",15,UDim2.fromOffset(12,27),UDim2.fromOffset(186,23))
 self.wallhopDetail=U.label(self.wallhop,"Jump · camera angle",10,UDim2.fromOffset(12,55),UDim2.fromOffset(186,19))
 if preview and showPanels then
  self.previewPanels={}
  self.previewHandles={}
  local top,topRim,topButtons=U.topPanel(parent)
  self.previewPanels.top={p=top,rim=topRim,buttons=topButtons}
  for _,item in self.previewPanels do
   item.p.AnchorPoint=Vector2.zero;item.p.ZIndex=7
   item.scale=U.new("UIScale",{Scale=.55},item.p)
   for _,button in item.buttons do button.Active=false;button.Interactable=false;button.ZIndex=8 end
   if item.collapse then item.collapse.Active=false;item.collapse.Interactable=false;item.collapse.ZIndex=8 end
  end
  top.Position=UDim2.new(.5,-95,0,6)
  for _,key in {"top","input","wallhop","clock","profile","dock"} do
   local target=if key=="top" then self.previewPanels[key].p elseif key=="input" then self.inputRoot elseif key=="wallhop" then self.wallhop else self.widgets[key].p
   local hit=U.new("TextButton",{Name="PreviewDrag_"..key,Text="",BackgroundTransparency=1,AutoButtonColor=false,Active=true,Visible=false,ZIndex=15},parent)
   local outline=U.stroke(hit,Color3.fromRGB(224,183,255),0,1.5);U.corner(hit,6)
   self.previewHandles[key]={p=hit,target=target,rim=outline}
   if drag then scope:on(hit.InputBegan,function(input) drag(input,key,target,parent,self) end) end
  end
 end
 return self
end
function H:logicalViewport()
 local z=if self.preview and self.previewScale then math.max(.01,self.previewScale()) else 1
 return self.view.AbsoluteSize/z,z
end
function H:layoutPreview(s)
 if not self.previewPanels then return end
 local vp,z=self:logicalViewport()
 if vp.X<2 or vp.Y<2 then return end
 for _,key in {"top"} do
  local item=self.previewPanels[key]
  local panel=item.p
  local factor=math.clamp(math.min(vp.X/850,vp.Y/420),.35,.74)
  local originalW=if key=="top" then 136 else 54
  local originalH=if key=="top" then 38 else 176
  local w,height=originalW*factor,originalH*factor
  item.scale.Scale=factor
  local x,y
  if s[key.."Custom"] and not (s[key.."X"]==0 and s[key.."Y"]==0) then
   x=math.max(0,vp.X-w)*s[key.."X"]/100;y=math.max(0,vp.Y-height)*s[key.."Y"]/100
  elseif key=="top" then x=(vp.X-w)*.5;y=6
  else x=6;y=vp.Y*.46-height*.5 end
  panel.AnchorPoint=Vector2.zero
  panel.Size=UDim2.fromOffset(originalW,originalH)
  panel.Position=UDim2.fromOffset(math.clamp(x,0,math.max(0,vp.X-w)),math.clamp(y,0,math.max(0,vp.Y-height)))
  panel.Visible=if self.previewFocus then self.previewFocus=="top" else s.topCapsule
  item.rim.Color=U.hex(s.uiStrokeColor)
  item.rim.Transparency=if key=="top" then .42 else .48
  item.rim.Thickness=1
  local face=U.font(s)
  for _,button in item.buttons do button.FontFace=face;button.TextColor3=U.hex(s.uiFontColor or "F1E6FF") end
  if item.collapse then item.collapse.FontFace=face end
 end
 for key,item in self.previewHandles do
  local isPanel=key=="top"
  local allowed=if isPanel then s.movePanels else not s.locked
  item.p.Visible=item.target.Visible and allowed
  item.p.Active=allowed;item.p.Interactable=allowed
  if item.p.Visible then
   -- Panel positions are set directly, so the drag target can follow without waiting
   -- for AbsolutePosition propagation during the current input event.
   if isPanel then local factor=self.previewPanels[key].scale.Scale;item.p.Position=item.target.Position;item.p.Size=UDim2.fromOffset(item.target.Size.X.Offset*factor,item.target.Size.Y.Offset*factor)
   else local xy=(item.target.AbsolutePosition-self.view.AbsolutePosition)/z;item.p.Position=UDim2.fromOffset(xy.X,xy.Y);item.p.Size=UDim2.fromOffset(item.target.AbsoluteSize.X/z,item.target.AbsoluteSize.Y/z) end
  end
 end
end
function H:clearMarkers() for _,m in self.markers do m.root:Destroy() end;table.clear(self.markers) end
function H:placement(s,k)
 local x,y=s[k.."X"]/100,s[k.."Y"]/100
 if s.layoutMode~="Sketch" and not (k=="dock" and x==0 and y==0) then return x,y,0,0 end
 local factor=self.factor or 1
 local pad=if self.preview then 5 else 14
 if k=="clock" then return 0,1,pad,-pad end
 if k=="profile" then return 0,1,pad+116*factor*s.clockScale/100+8,-pad end
 if k=="dock" then
  local narrow=self.view.AbsoluteSize.X<760 and not self.preview
  return .5,1,0,if narrow then -84 else -pad
 end
 return .5,.5,0,0
end
function H:setStyle(s)
 local vp=self:logicalViewport()
 local factor=if self.preview then math.clamp(math.min(vp.X/850,vp.Y/240),.30,.74) else math.clamp(vp.X/770,.66,1)
 self.factor=factor
 local accent=U.hex(s.accent)
 local a,b=U.hex(s.glassColor),Color3.fromRGB(17,16,30)
 local face=U.font(s)
 for k,w in self.widgets do
  local x,y,ox,oy=self:placement(s,k)
  w.p.AnchorPoint=Vector2.new(x,y)
  w.p.Position=UDim2.new(x,ox,y,oy)
  w.p.Rotation=s[k.."Turn"]
  w.scale.Scale=if k=="cross" then 1 else factor*s[k.."Scale"]/100
  if k=="cross" then w.p.Visible=s[k] end
  local role=if k=="clock" then "Clock" elseif k=="profile" then "FPS" else "Dock"
  local base=if k=="clock" then U.hex(s.clockGlass) elseif k=="profile" then U.hex(s.fpsGlass) else a
  local tint,fill,edge,edgeAlpha,width=U.blockStyle(s,role,base,1-s.glass/100,U.hex(s.uiStrokeColor),1-s.rim/100,1.15)
  w.rim.Color=edge;w.rim.Transparency=edgeAlpha;w.rim.Thickness=width;w.rim.Enabled=k~="cross" and width>0 and edgeAlpha<1
  w.g.Color=ColorSequence.new(tint:Lerp(U.hex(s.uiSpecularColor),.12*s.uiReflection/100),U.appearanceColor(s,role,"GradientEnd",tint:Lerp(b,.5)))
  w.p.BackgroundTransparency=1
  if w.p:IsA("CanvasGroup") then w.p.GroupColor3=Color3.new(1,1,1) end
  local legacyGradient=w.p:FindFirstChildOfClass("UIGradient")
  if legacyGradient then legacyGradient:Destroy() end
  w.background.BackgroundTransparency=fill
 end
 self.reticleKey=nil
 self.profileDot.BackgroundColor3=U.hex(s.secondary)
 self.menuButton.FontFace=face;self.menuButton.TextColor3=U.appearanceText(s,"Dock",false,U.hex(s.uiFontColor or "F1E6FF"));self.menuButton.BackgroundTransparency=1
 for _,item in {{self.clock,21},{self.clockSub,9},{self.name,15},{self.profileTitle,9}} do
  local n=item[1]
  n.FontFace=face
  n.TextSize=item[2]*s.fontSize/100
  local role=if n==self.clock or n==self.clockSub then "Clock" else "FPS"
  local muted=n==self.clockSub or n==self.profileTitle
  local flag="appearance"..role..(if muted then "Muted" else "Text").."Custom"
  local useGradient=s.fontGradient and not s[flag]
  n.TextColor3=if useGradient then Color3.new(1,1,1) else U.appearanceText(s,role,muted,U.hex(if role=="Clock" then s.clockText else s.fpsText))
  n.TextStrokeColor3=Color3.fromRGB(20,16,32)
  n.TextStrokeTransparency=1-s.fontOutline/100
  local grad=n:FindFirstChildOfClass("UIGradient") or U.gradient(n,accent,b,0)
  grad.Color=ColorSequence.new(U.hex(s.fontA),U.hex(s.fontB))
  grad.Enabled=useGradient
 end
 self.settings=s
 self.viewport=vp
end
function H:reticle(s,f,t)
 local widget=self.widgets.cross
 widget.p.Visible=s.cross and s.lockReticle~="None" and (self.preview or f.shiftLock==true or (s.reticleAlways and f.reticleAvailable==true))
 if not widget.p.Visible then return end
 if not self.preview then widget.p.AnchorPoint=Vector2.new(.5,.5);widget.p.Position=UDim2.fromScale(.5,.5);widget.p.Rotation=0 end
 local scale=(if self.preview then self.factor or 1 else 1)*s.crossScale/100
 local px=math.max(6,math.round(s.reticleSize*scale))
 local strokePx=math.max(1,math.round(s.reticleStroke*scale))
 widget.p.Size=UDim2.fromOffset(px,px)
 local style=s.lockReticle
 local key=style..":"..px..":"..strokePx
 if self.reticleKey~=key then
  self.reticleKey=key
  local used=0
  local function line(x1,y1,x2,y2)
   used+=1
   local edge=self.reticleEdges[used];if not edge then return end
   local dx,dy=x2-x1,y2-y1
   edge.Position=UDim2.fromOffset((x1+x2)*.5*px,(y1+y2)*.5*px)
   edge.Size=UDim2.fromOffset(math.max(strokePx,math.sqrt(dx*dx+dy*dy)*px+strokePx*.65),strokePx)
   edge.Rotation=math.deg(math.atan2(dy,dx));edge.Visible=true
  end
  local function poly(count,r,phase,star)
   for i=0,count-1 do
    local a=phase+i/count*math.pi*2;local b=phase+(i+1)/count*math.pi*2
    local r1=r*(if star and i%2==1 then .44 else 1)
    local r2=r*(if star and (i+1)%2==1 then .44 else 1)
    line(.5+math.cos(a)*r1,.5+math.sin(a)*r1,.5+math.cos(b)*r2,.5+math.sin(b)*r2)
   end
  end
  if style=="Dot" then
   used=1;local d=self.reticleEdges[1];d.Position=UDim2.fromScale(.5,.5);d.Size=UDim2.fromOffset(strokePx*2,strokePx*2);d.Rotation=0;d.Visible=true
  elseif style=="Cross" then line(.08,.5,.92,.5);line(.5,.08,.5,.92)
  elseif style=="Split Cross" then for i=0,3 do local a=i*math.pi/2;line(.5+.18*math.cos(a),.5+.18*math.sin(a),.5+.44*math.cos(a),.5+.44*math.sin(a)) end
  elseif style=="Corners" then for _,x in {-1,1} do for _,y in {-1,1} do line(.5+x*.43,.5+y*.43,.5+x*.23,.5+y*.43);line(.5+x*.43,.5+y*.43,.5+x*.43,.5+y*.23) end end
  elseif style=="Diamond" then poly(4,.42,-math.pi/2,false)
  elseif style=="Triangle" then poly(3,.45,-math.pi/2,false)
  elseif style=="Hexagon" then poly(6,.42,0,false)
  elseif style=="Star" then poly(10,.45,-math.pi/2,true)
  elseif style=="Manji (卍)" then
   line(.5,.5,.5,.10);line(.5,.10,.10,.10)
   line(.5,.5,.90,.5);line(.90,.5,.90,.10)
   line(.5,.5,.5,.90);line(.5,.90,.90,.90)
   line(.5,.5,.10,.5);line(.10,.5,.10,.90)
  elseif style=="Petal" then poly(8,.43,-math.pi/2,true)
  elseif style=="Compass" then poly(4,.43,0,false);poly(4,.22,0,false)
  elseif style=="Double Ring" then poly(24,.44,0,false);poly(20,.25,0,false)
  elseif style=="Orbit" then for i=0,21 do local a=i/24*math.pi*2;local b=(i+1)/24*math.pi*2;line(.5+.40*math.cos(a),.5+.40*math.sin(a),.5+.40*math.cos(b),.5+.40*math.sin(b)) end
  else poly(28,.42,0,false) end
  for i=used+1,#self.reticleEdges do self.reticleEdges[i].Visible=false;self.reticleGlowEdges[i].Visible=false end
  self.reticleUsed=math.min(used,#self.reticleEdges)
  self.reticlePaint=nil
 end
 local tm=if s.reduce or not s.reticleMotion then 0 else t*s.reticleSpeed/100
 local ordinaryRotates=style=="Orbit" or style=="Star" or style=="Petal" or style=="Compass" or style=="Double Ring" or style=="Cross" or style=="Split Cross" or style=="Corners" or style=="Diamond" or style=="Triangle" or style=="Hexagon"
 self.reticleRoot.Rotation=if ordinaryRotates then (tm*22)%360 else 0
 -- Color cycling is independent of the rotation toggle and rotation speed.
 local hueTime=if style=="Manji (卍)" then tm elseif s.reduce then 0 else t
 local col=if s.reticleRainbow then Color3.fromHSV((hueTime*.12)%1,.55,1) else U.hex(s.reticleColor)
 if self.reticlePaint~=col then
  self.reticlePaint=col
  for i=1,self.reticleUsed do
   self.reticleEdges[i].BackgroundColor3=col
   self.reticleGlowEdges[i].BackgroundColor3=col
  end
 end
 local intensity=s.reticleGlow/100
 local pulse=if s.reduce or not s.reticleGlowPulse then 1 else .82+.18*math.sin(t*s.reticleSpeed/100*3)
 local enabled=s.reticleNeon and intensity>0
 local alpha=s.crossAlpha/100
 local radius=math.max(1,s.reticleGlowRadius*scale*(.72+.28*pulse))
 for i=1,self.reticleUsed do
  local edge=self.reticleEdges[i];local glow=self.reticleGlowEdges[i]
  edge.BackgroundTransparency=1-alpha
  glow.Visible=enabled
  if enabled then
   glow.Position=edge.Position;glow.Rotation=edge.Rotation
   glow.Size=UDim2.fromOffset(edge.Size.X.Offset+radius*2,edge.Size.Y.Offset+radius*2)
   glow.BackgroundTransparency=1-intensity*pulse*alpha*.16
  end
 end
end
function H:animateWidgets(s,f,dt,t)
 local animate=not self.preview and not s.reduce and s.hudMotion~="Off"
 local dur=math.max(.08,s.hudSmoothness/1000*100/s.speed)
 for _,key in {"clock","profile","dock"} do
  local w=self.widgets[key]
  local want=s[key]
  local target=if want then 1 else 0
  local progress=w.motion
  if progress==nil then progress=target end
  if not animate then progress=target
  else progress=math.clamp(progress+(if want then 1 else -1)*math.min(dt,.1)/dur,0,1) end
  w.motion=progress
  local q=U.ease(progress,"Sine")
  w.p.Visible=want or progress>0
  if not w.p.Visible then continue end
  w.p.GroupTransparency=1-q*s[key.."Alpha"]/100
  local x,y,ox,oy=self:placement(s,key)
  w.p.Position=UDim2.new(x,ox,y,oy)
  w.scale.Scale=self.factor*s[key.."Scale"]/100
  local role=if key=="clock" then "Clock" elseif key=="profile" then "FPS" else "Dock"
  local _,_,edge,edgeAlpha,width=U.blockStyle(s,role,Color3.new(),0,U.hex(s.uiStrokeColor),1-s.rim/100,1.15)
  w.rim.Enabled=width>0 and edgeAlpha<1;w.rim.Thickness=width
  w.rim.Transparency=edgeAlpha;w.rim.Color=edge
  w.g.Rotation=90
 end
 self.profileDot.BackgroundTransparency=0
end
function H:marker(id)
 local root=U.frame(self.layer,"Marker_"..id,nil,UDim2.fromOffset(40,40),nil,1);root.AnchorPoint=Vector2.new(.5,.5);local glyph=Symbol.new(root,"Soft Triangle",30)
 local label=U.label(root,"",11,UDim2.new(.5,-65,1,-4),UDim2.fromOffset(130,15));label.TextXAlignment=Enum.TextXAlignment.Center;label.TextStrokeTransparency=.3
 local m={root=root,glyph=glyph,label=label,fade=0};self.markers[id]=m;return m
end
function H:directions(s,f,dt,t,paint)
 self.serial=(self.serial or 0)+1;local view=self:logicalViewport();local w,h=view.X,view.Y
 if s.indicators and w>0 and h>0 then for _,p in f.targets do if p.visible or p.distance>s.reach then continue end;local id=p.id;local m=self.markers[id] or self:marker(id);m.serial=self.serial;local custom=s.players[id];m.glyph:shape(if custom then custom.shape else s.shape,s.corners)
  local dir=Vector2.new(p.x*w,p.y*h);if dir.Magnitude<.001 then dir=Vector2.yAxis end;dir=dir.Unit;local sz=s.size*self.factor*math.clamp(1.35/(1+p.distance*.002),.65,1.35);local px=math.max(sz*.7,w*s.edge/100);local py=math.max(sz*.7+(if s.labels=="Off" then 0 else 12),h*s.edge/100);local d=math.max(0,math.min((w/2-px)/math.max(.0001,math.abs(dir.X)),(h/2-py)/math.max(.0001,math.abs(dir.Y))));local dest=view*.5+dir*d
  local k=if s.reduce or s.turn==0 then 1 else 1-math.exp(-dt*4500/s.turn);local angle=math.deg(math.atan2(dir.X,-dir.Y));m.pos=(m.pos or dest):Lerp(dest,k);m.angle=m.angle or angle;m.angle+=((angle-m.angle+180)%360-180)*k;m.root.Position=UDim2.fromOffset(m.pos.X,m.pos.Y);m.glyph.root.Rotation=m.angle
  local pulse=if s.pulse and not s.reduce then 1+.075*math.sin(t*4*s.arrowSpeed/100) else 1;m.root.Size=UDim2.fromOffset(sz*pulse,sz*pulse);m.fade=if s.reduce then 1 else math.min(1,m.fade+dt*6)
  if paint or m.style~=s then local time=if s.reduce then 0 else t;local c=if custom then U.hex(custom.color) elseif s.arrowRainbow then Color3.fromHSV((time*.14*s.arrowSpeed/100)%1,.68,1) else U.hex(s.arrowA);local b=if s.arrowRainbow then Color3.fromHSV((time*.14*s.arrowSpeed/100+.29)%1,.62,1) else U.hex(s.arrowB);m.glyph:paint(c,b,s.ink,s.spread);m.label.FontFace=U.font(s);m.style=s end
  local title=if custom and custom.label~="" then custom.label else p.label;local dist=math.round(p.distance).."m";m.glyph:opacity(1-m.fade*s.arrowAlpha/100);m.label.TextTransparency=1-m.fade*s.arrowAlpha/100;m.label.Visible=s.labels~="Off";m.label.Text=if s.labels=="Both" then title.." · "..math.round(p.distance).." st" elseif s.labels=="Distance" then math.round(p.distance).." st" else title
 end end
 for id,m in self.markers do if m.serial~=self.serial then m.fade=if s.reduce then 0 else math.max(0,m.fade-dt*7) end;if m.fade<=0 then m.root:Destroy();self.markers[id]=nil else local alpha=1-m.fade*s.arrowAlpha/100;m.glyph:opacity(alpha);m.label.TextTransparency=alpha end end
end
function H:step(s,f,dt)
 if self.previewFocus then
  if self.focusSettingsSource~=s then
   self.focusSettingsSource=s
   local copy=table.clone(s)
   for _,key in {"clock","profile","dock","cross"} do copy[key]=self.previewFocus==key end
   copy.inputOverlay=self.previewFocus=="input";copy.wallhopHelper=self.previewFocus=="wallhop"
   copy.sparkles=false;copy.indicators=false
   self.focusSettings=copy
  end
  s=self.focusSettings
 end
 local vp=self:logicalViewport()
 if self.settings~=s or not self.viewport or (self.viewport-vp).Magnitude>.5 then self:setStyle(s) end
 self.time+=dt;local t=self.time;local paint=t>=self.paintAt;if paint then self.paintAt=t+.075 end
 self:reticle(s,f,t);self:animateWidgets(s,f,dt,t);self:directions(s,f,dt,t,paint)
 local overlay=self.inputRoot
 overlay.Visible=s.inputOverlay
 if overlay.Visible then
  local k=s.inputScale/100*(if self.preview then self.factor else 1)
  local w,h=172*k,(if s.inputMouse then 156 else 114)*k
  local vp=self:logicalViewport()
  overlay.Size=UDim2.fromOffset(172,if s.inputMouse then 156 else 114)
  if not self.inputScale then self.inputScale=U.new("UIScale",{},overlay) end
  self.inputScale.Scale=k
  overlay.Position=UDim2.fromOffset(math.clamp(vp.X*s.inputX/100,w/2,math.max(w/2,vp.X-w/2)),math.clamp(vp.Y*s.inputY/100,h/2,math.max(h/2,vp.Y-h/2)))
  overlay.GroupTransparency=1-s.inputOpacity/100
  local focused=UIS:GetFocusedTextBox()~=nil
  local tint=U.hex(s.inputColor)
  for _,key in self.inputKeys do
   key.p.Visible=not key.mouse or s.inputMouse
   local down=false
   if not focused then
    if key.mouse then down=UIS:IsMouseButtonPressed(key.code)
    else down=UIS:IsKeyDown(key.code) or (key.code==Enum.KeyCode.LeftShift and UIS:IsKeyDown(Enum.KeyCode.RightShift)) end
   end
   local fill,alpha,edge,edgeAlpha,width=U.blockStyle(s,"Input",Color3.fromRGB(33,27,49),.18,tint,.55,1)
   key.p.BackgroundColor3=if down then tint else fill;key.p.BackgroundTransparency=alpha
   key.label.TextColor3=U.appearanceText(s,"Input",false,if down then Color3.fromRGB(25,18,39) else Color3.fromRGB(240,233,255))
   key.rim.Color=edge;key.rim.Transparency=if down and not s.appearanceInputCustom then .1 else edgeAlpha;key.rim.Thickness=width;key.rim.Enabled=width>0 and key.rim.Transparency<1
  end
 end
 local wh=self.wallhop
 wh.Visible=s.wallhopHelper
 if wh.Visible then
  U.applyBlock(wh,s,"Wallhop",Color3.fromRGB(28,22,44),.15,Color3.fromRGB(177,146,255),.35,1)
  self.wallhopTitle.TextColor3=U.appearanceText(s,"Wallhop",false,U.hex(s.uiFontColor));self.wallhopText.TextColor3=U.appearanceText(s,"Wallhop",false,U.hex(s.accent));self.wallhopDetail.TextColor3=U.appearanceText(s,"Wallhop",true,U.hex(s.uiMutedColor))
  local vp=self:logicalViewport()
  local scale=s.wallhopScale/100*(if self.preview then self.factor else 1)
  self.wallhopScale.Scale=scale;wh.GroupTransparency=1-s.wallhopOpacity/100
  local halfW,halfH=105*scale,43*scale
  wh.Position=UDim2.fromOffset(math.clamp(vp.X*s.wallhopX/100,halfW,math.max(halfW,vp.X-halfW)),math.clamp(vp.Y*s.wallhopY/100,halfH,math.max(halfH,vp.Y-halfH)))
  local camera=workspace.CurrentCamera
  local direction=camera and camera.CFrame.LookVector
  local yaw=if direction then math.atan2(direction.X,direction.Z) else 0
  local down=UIS:GetFocusedTextBox()==nil and UIS:IsKeyDown(Enum.KeyCode.Space)
  if down and not self.whDown then self.whStart=t;self.whYaw=yaw;self.whAngle=0 end
  self.whDown=down
  if self.whStart and t-self.whStart<=1.5 then
   local delta=math.deg(math.atan2(math.sin(yaw-self.whYaw),math.cos(yaw-self.whYaw)))
   self.whAngle=math.max(self.whAngle or 0,math.abs(delta))
   setText(self.wallhopText,if down then "JUMP INPUT" else "CAMERA ROTATION")
   setText(self.wallhopDetail,string.format("%d° turn   ·   %d ms",math.floor(self.whAngle+.5),math.floor((t-self.whStart)*1000)))
   self.wallhopText.TextColor3=U.appearanceText(s,"Wallhop",false,U.hex(s.accent))
  elseif self.whStart then
   setText(self.wallhopText,"LAST ATTEMPT")
   setText(self.wallhopDetail,string.format("Peak rotation: %d°",math.floor((self.whAngle or 0)+.5)))
  else
   setText(self.wallhopText,"READY")
   setText(self.wallhopDetail,"Space · manual camera turn")
  end
 else self.whStart=nil;self.whDown=false;self.whAngle=nil end
 if not self.fpsAt or t>=self.fpsAt then
  self.fpsAt=t+.25
  setText(self.name,if f.fps then string.format("%d FPS",math.floor(f.fps+.5)) else "— FPS")
 end
 setText(self.clockSub,f.mode)
 if not self.clockAt or t>=self.clockAt then
  self.clockAt=t+.25
  setText(self.clock,os.date("%H:%M"))
 end
 -- Decorative motion is evaluated every render frame, not on the text refresh timer.
 local sparkleTint=U.hex(s.secondary)
 for i,n in self.spark do
  n.Visible=s.sparkles
  if s.sparkles and paint then
   n.BackgroundColor3=sparkleTint
   n.Position=UDim2.fromScale((i*.617)%1,(i*.349-(if s.reduce then 0 else t*.014))%1)
  end
 end
 for id,n in self.extras do if not f.widgets[id] then n:Destroy();self.extras[id]=nil end end
 for id,w in f.widgets do local n=self.extras[id];if not n then n=U.label(self.view,"",14,nil,UDim2.fromOffset(150,25));n.Name="Cue_"..id;n.ZIndex=4;self.extras[id]=n end;n.Text=w.text;n.FontFace=U.font(s);n.TextColor3=U.hex(s.fontA);n.TextStrokeTransparency=.4;local wave=if s.reduce then 0 else math.sin(t*3);n.Position=UDim2.new(w.x/100,0,w.y/100,if w.animation=="float" then wave*5 else 0);n.TextTransparency=if w.animation=="pulse" then .17+wave*.16 else 0 end
end
return H