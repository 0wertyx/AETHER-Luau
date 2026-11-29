-- AETHER OS 0.8 | standalone UI prototype for Roblox Studio.
-- LocalScript in StarterPlayerScripts. Virtual filesystem only; no host commands.
local Players=game:GetService("Players")
local Input=game:GetService("UserInputService")
local Run=game:GetService("RunService")
local Tween=game:GetService("TweenService")
local gui=Players.LocalPlayer:WaitForChild("PlayerGui")
local old=gui:FindFirstChild("AetherOSPrototype")
if old then old:Destroy() end
local screen=Instance.new("ScreenGui")
screen.Name="AetherOSPrototype";screen.IgnoreGuiInset=true;screen.ResetOnSpawn=false
screen.ZIndexBehavior=Enum.ZIndexBehavior.Sibling;screen.DisplayOrder=80;screen.Parent=gui
local C={bg=Color3.fromRGB(15,13,22),panel=Color3.fromRGB(39,33,53),window=Color3.fromRGB(28,24,39),line=Color3.fromRGB(103,84,142),ink=Color3.fromRGB(244,239,253),muted=Color3.fromRGB(162,150,186),accent=Color3.fromRGB(190,164,255),button=Color3.fromRGB(51,43,70)}
local reducedMotion=false
local function animate(o,goal,duration)
 if reducedMotion then for k,v in pairs(goal) do o[k]=v end;return end
 Tween:Create(o,TweenInfo.new(duration or .18,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),goal):Play()
end
local function make(class,parent,props)
 local o=Instance.new(class)
 for k,v in pairs(props or {}) do o[k]=v end
 o.Parent=parent;return o
end
local function round(o,n)
 make("UICorner",o,{CornerRadius=UDim.new(0,n or 12)})
end
local function outline(o)
 return make("UIStroke",o,{Color=C.line,Transparency=.45,Thickness=1})
end
local function frame(parent,pos,size,col,alpha)
 return make("Frame",parent,{Position=pos,Size=size,BackgroundColor3=col or C.panel,BackgroundTransparency=alpha or 0,BorderSizePixel=0})
end
local function label(parent,text,pos,size,sz)
 return make("TextLabel",parent,{Text=text,Position=pos,Size=size,TextSize=sz or 14,TextColor3=C.ink,BackgroundTransparency=1,Font=Enum.Font.GothamMedium,TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd})
end
local function button(parent,text,pos,size,fn)
 local o=make("TextButton",parent,{Text=text,Position=pos,Size=size,BackgroundColor3=C.button,TextColor3=C.ink,TextSize=13,Font=Enum.Font.GothamMedium,BorderSizePixel=0,AutoButtonColor=true})
 round(o,10)
 o.AutoButtonColor=false
 o.MouseEnter:Connect(function() animate(o,{BackgroundTransparency=.12},.12) end)
 o.MouseLeave:Connect(function() animate(o,{BackgroundTransparency=0},.16) end)
 if fn then o.Activated:Connect(fn) end;return o
end
-- Vector-like GUI icons: no font glyph or uploaded asset dependency.
local function uiIcon(parent,kind,tint,size)
 local old=parent:FindFirstChild("LunarIcon");if old then old:Destroy() end
 local ink=tint or C.ink
 local holder=frame(parent,UDim2.fromScale(.5,.5),UDim2.fromOffset(size or 18,size or 18),C.bg,1)
 holder.Name="LunarIcon";holder.AnchorPoint=Vector2.new(.5,.5);holder.Active=false;holder.Interactable=false
 holder.ZIndex=parent.ZIndex+1
 local function line(x1,y1,x2,y2)
  local dx,dy=x2-x1,y2-y1;local length=math.sqrt(dx*dx+dy*dy)
  local f=frame(holder,UDim2.fromScale((x1+x2)/48,(y1+y2)/48),UDim2.new(length/24,0,0,1.7),ink)
  f.AnchorPoint=Vector2.new(.5,.5);f.Rotation=math.deg(math.atan2(dy,dx));f.ZIndex=holder.ZIndex;f.Interactable=false;round(f,2)
 end
 local function poly(points)
  for i=1,#points-1 do line(points[i][1],points[i][2],points[i+1][1],points[i+1][2]) end
 end
 if kind=="moon" then
  -- Draw a true crescent silhouette using narrow scanline spans, not a font.
  for y=0,23 do
   local dy=y+.5-12;local half=math.sqrt(math.max(0,10.7^2-dy^2))
   local left,right=12-half,12+half
   local innerY=y+.5-8.3
   if math.abs(innerY)<10 then
    local cut=17.1-math.sqrt(100-innerY*innerY)
    right=math.min(right,cut)
   end
   if right>left and math.abs(dy)<10.7 then
    local f=frame(holder,UDim2.fromScale(left/24,y/24),UDim2.fromScale((right-left)/24,1/24),ink)
    f.ZIndex=holder.ZIndex;f.Interactable=false
   end
  end
 elseif kind=="back" or kind=="forward" or kind=="go" then
  local reverse=kind=="back"
  line(5,12,19,12)
  if reverse then poly({{11,6},{5,12},{11,18}}) else poly({{13,6},{19,12},{13,18}}) end
 elseif kind=="reload" then
  local points={}
  for i=0,16 do local a=math.rad(-38+i*19);table.insert(points,{12+7.6*math.cos(a),12+7.6*math.sin(a)}) end
  poly(points);poly({{12,3},{19,3},{19,10}})
 elseif kind=="home" then
  poly({{3,11},{12,4},{21,11}});poly({{6,10},{6,20},{18,20},{18,10}});poly({{10,20},{10,14},{14,14},{14,20}})
 elseif kind=="plus" then line(5,12,19,12);line(12,5,12,19)
 elseif kind=="close" then line(6,6,18,18);line(18,6,6,18)
 elseif kind=="star" or kind=="starOn" then
  local points={}
  for i=0,10 do local a=math.rad(-90+i*36);local r=i%2==0 and 9 or 4.3;table.insert(points,{12+r*math.cos(a),12+r*math.sin(a)}) end
  poly(points)
  if kind=="starOn" then
   local f=frame(holder,UDim2.fromScale(.5,.5),UDim2.fromOffset(5,5),ink);f.AnchorPoint=Vector2.new(.5,.5);round(f,3);f.Interactable=false;f.ZIndex=holder.ZIndex
  end
 end
 return holder
end
local function iconButton(parent,kind,pos,size,fn)
 local b=button(parent,"",pos,size,fn);uiIcon(b,kind,C.ink,18);return b
end
local function pad(o,n)
 make("UIPadding",o,{PaddingLeft=UDim.new(0,n),PaddingRight=UDim.new(0,n),PaddingTop=UDim.new(0,n),PaddingBottom=UDim.new(0,n)})
end
local root=frame(screen,UDim2.fromScale(0,0),UDim2.fromScale(1,1),C.bg)
local desktop=frame(root,UDim2.fromOffset(0,76),UDim2.new(1,0,1,-76),C.bg)
desktop.ClipsDescendants=true
local wallpaper=frame(desktop,UDim2.fromScale(0,0),UDim2.fromScale(1,1),Color3.fromRGB(255,255,255))
wallpaper.Active=true
local gradient=make("UIGradient",wallpaper,{Rotation=35,Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(35,25,54)),ColorSequenceKeypoint.new(.53,Color3.fromRGB(20,17,32)),ColorSequenceKeypoint.new(1,Color3.fromRGB(13,16,27))})})
local grid=frame(wallpaper,UDim2.fromScale(0,0),UDim2.fromScale(1,1),C.bg,1)
local gridX,gridY={},{}
local function updateGrid(pan,zoom)
 local spacing=64*zoom
 local size=desktop.AbsoluteSize
 local function axis(pool,extent,offset,vertical)
  local start=offset%spacing
  local count=math.ceil(extent/spacing)+1
  for i=1,count do
   local line=pool[i]
   if not line then line=frame(grid,UDim2.new(),UDim2.new(),C.line,.88);pool[i]=line end
   local n=start+(i-1)*spacing
   line.Visible=true
   line.Position=if vertical then UDim2.fromOffset(n,0) else UDim2.fromOffset(0,n)
   line.Size=if vertical then UDim2.new(0,1,1,0) else UDim2.new(1,0,0,1)
  end
  for i=count+1,#pool do pool[i].Visible=false end
 end
 axis(gridX,size.X,pan.X,true);axis(gridY,size.Y,pan.Y,false)
end
local watermark=label(wallpaper,"A E T H E R",UDim2.new(.5,-180,.5,-40),UDim2.fromOffset(360,48),32)
watermark.TextXAlignment=Enum.TextXAlignment.Center;watermark.TextTransparency=.72
local subtitle=label(wallpaper,"I N F I N I T Y   /   W O R K S P A C E",UDim2.new(.5,-200,.5,9),UDim2.fromOffset(400,24),11)
subtitle.TextXAlignment=Enum.TextXAlignment.Center;subtitle.TextColor3=C.muted;subtitle.TextTransparency=.5
local deskInfo=label(wallpaper,"DESKTOP 01   /   MMB: Pan   ·   Wheel: Zoom",UDim2.new(0,20,1,-36),UDim2.new(1,-40,0,24),12);deskInfo.TextColor3=C.muted
local canvas=frame(desktop,UDim2.fromOffset(0,0),UDim2.fromScale(1,1),C.bg,1)
local shell=frame(root,UDim2.new(.5,0,0,10),UDim2.new(1,-28,0,56),C.panel,.08)
shell.AnchorPoint=Vector2.new(.5,0);shell.ZIndex=100;shell.ClipsDescendants=true;round(shell,20);outline(shell)
make("UISizeConstraint",shell,{MaxSize=Vector2.new(1120,420)})
make("UIGradient",shell,{Rotation=90,Color=ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(185,178,209))})
local startBtn=button(shell,"◈  AETHER",UDim2.fromOffset(7,7),UDim2.fromOffset(136,42))
startBtn.TextColor3=C.accent;startBtn.TextSize=15
local homeBtn=button(shell,"⌂",UDim2.fromOffset(149,7),UDim2.fromOffset(42,42));homeBtn.TextSize=20
local divider=frame(shell,UDim2.fromOffset(198,15),UDim2.fromOffset(1,26),C.line,.5)
local dock=frame(shell,UDim2.fromOffset(205,6),UDim2.new(1,-415,0,44),C.panel,1)
local dockLayout=make("UIListLayout",dock,{FillDirection=Enum.FillDirection.Horizontal,HorizontalAlignment=Enum.HorizontalAlignment.Center,VerticalAlignment=Enum.VerticalAlignment.Center,Padding=UDim.new(0,5)})
local clock=label(shell,"--:--",UDim2.new(1,-207,0,7),UDim2.fromOffset(62,22),15);clock.TextXAlignment=Enum.TextXAlignment.Center
local dateLabel=label(shell,"",UDim2.new(1,-207,0,29),UDim2.fromOffset(62,17),10);dateLabel.TextXAlignment=Enum.TextXAlignment.Center;dateLabel.TextColor3=C.muted
local fpsLabel=label(shell,"-- FPS",UDim2.new(1,-140,0,7),UDim2.fromOffset(64,42),12);fpsLabel.TextColor3=C.muted;fpsLabel.TextXAlignment=Enum.TextXAlignment.Center
local controls=button(shell,"≡",UDim2.new(1,-64,0,7),UDim2.fromOffset(57,42));controls.TextSize=22
local function responsive()
 local narrow=shell.AbsoluteSize.X<730
 local compact=shell.AbsoluteSize.X<470
 startBtn.Size=UDim2.fromOffset(compact and 42 or narrow and 94 or 136,42)
 startBtn.Text=compact and "◈" or narrow and "AZR  OS" or "◈  AETHER"
 homeBtn.Visible=not narrow;divider.Visible=not narrow;fpsLabel.Visible=not narrow
 clock.Position=UDim2.new(1,narrow and -128 or -207,0,7)
 dateLabel.Position=UDim2.new(1,narrow and -128 or -207,0,29)
 clock.Visible=not compact;dateLabel.Visible=not compact
 dock.Position=UDim2.fromOffset(compact and 53 or narrow and 109 or 205,6)
 dock.Size=UDim2.new(1,compact and -123 or narrow and -246 or -415,0,44)
end
local connections={}
local function watch(sig,fn)
 local c=sig:Connect(fn);table.insert(connections,c);return c
end
watch(shell:GetPropertyChangedSignal("AbsoluteSize"),responsive);responsive()
-- AZR virtual filesystem. No real filesystem, network, or executable evaluation.
local fs={
 ["/"]={dir=true},["/home"]={dir=true},["/apps"]={dir=true},["/config"]={dir=true},["/system"]={dir=true},
 ["/home/readme.txt"]={data="Welcome to AETHER OS.\nThis disk lives in memory.\nType help in Kitty Terminal."},
 ["/home/lunar.html"]={data=[====[<!doctype html>
<html><head><title>Lunar Engine - First Light</title>
<style>
body { color: #eee8fa; font-size: 15px; }
.hero { background-color: #302344; padding: 20px; border-radius: 16px; margin-bottom: 12px; }
.hero h1 { color: #c6a5ff; font-size: 30px; }
.card { background-color: #201d30; padding: 14px; border-radius: 12px; margin-bottom: 8px; border-width: 1px; border-color: #584575; }
#engine { color: #a9e5d3; }
a { color: #cab5ff; padding: 4px; }
</style></head>
<body>
<div class="hero"><h1>LUNAR / FIRST LIGHT</h1><p>Native HTML and CSS rendering inside AETHER OS.</p><p id="engine">Engine 0.1 - local document mode</p></div>
<div class="card"><h2>Document pipeline</h2><ul><li>HTML tokenizer and DOM tree</li><li>CSS cascade and inheritance</li><li>Native block layout</li><li>Clickable local links</li></ul></div>
<div class="card"><h2>Navigation</h2><a href="aether://docs">Read documentation</a><a href="file:///home">Browse virtual disk</a><p>Entities: &amp; &lt; &gt; &#9733;</p></div>
</body></html>]====]},
 ["/config/theme.txt"]={data="theme=violet\nversion=0.4"},
 ["/system/version"]={data="AZR Kernel 0.8 / Luau sandbox"},
 ["/apps/kitty"]={data="Kitty Terminal"},["/apps/files"]={data="AZR Files"},["/apps/browser"]={data="Lunar Browser"},
}
local changed=Instance.new("BindableEvent");changed.Parent=screen
local function pathOf(cwd,p)
 p=p or ".";if p:sub(1,1)~="/" then p=cwd.."/"..p end
 local out={}
 for part in p:gmatch("[^/]+") do
  if part==".." then table.remove(out)
  elseif part~="." then table.insert(out,part) end
 end
 return "/"..table.concat(out,"/")
end
local function parentOf(p) return p:match("^(.*)/[^/]+$")~="" and p:match("^(.*)/[^/]+$") or "/" end
local function children(p)
 local list={}
 local prefix=p=="/" and "/" or p.."/"
 for k,v in pairs(fs) do
  if k:sub(1,#prefix)==prefix then
   local name=k:sub(#prefix+1)
   if name~="" and not name:find("/",1,true) then table.insert(list,{name=name,path=k,dir=v.dir==true}) end
  end
 end
 table.sort(list,function(a,b) if a.dir~=b.dir then return a.dir end;return a.name<b.name end)
 return list
end
local function put(p,data,dir)
 if #p>256 or p=="/" or not fs[parentOf(p)] or not fs[parentOf(p)].dir then return false,"Invalid path or missing parent" end
 if fs[p] and fs[p].dir then return false,"Directory already exists" end
 if not fs[p] then local n=0;for _ in pairs(fs) do n+=1 end;if n>=256 then return false,"Virtual disk full" end end
 if #data>8192 then return false,"File exceeds 8 KB" end
 fs[p]=if dir then {dir=true} else {data=data};changed:Fire();return true
end
-- Window manager: top shell acts as dock and taskbar.
local apps,windows,dockButtons={},{},{}
local taskRefresh=nil
local dockNames={kitty=">_",files="▤",browser="◎",settings="⚙",tasks="▦"}
local order=1
local drag=nil
local pan=Vector2.zero
local zoom=1
local active=nil
local focusToken=0
local function releaseTyping(w)
 focusToken+=1
 if w and w.input and Input:GetFocusedTextBox()==w.input then w.input:ReleaseFocus(false) end
end
local function requestTyping(w)
 focusToken+=1
 local token=focusToken
 task.defer(function()
  if token==focusToken and screen.Parent and active==w.id and windows[w.id]==w and w.frame.Visible and w.input and w.input.Parent then
   local focused=Input:GetFocusedTextBox()
   if not focused or focused==w.input then
    if focused~=w.input then w.input:CaptureFocus();w.input.CursorPosition=#w.input.Text+1 end
   end
  end
 end)
end
local function refreshDock()
 for id,b in pairs(dockButtons) do
  local w=windows[id]
  local dot=b:FindFirstChild("Indicator")
  if dot then dot.Visible=w~=nil;dot.BackgroundColor3=if w and w.frame.Visible then C.accent else C.muted end
  b.Text=if id=="browser" then "" else (dockNames[id] or apps[id].short)
  b.BackgroundColor3=if active==id and w and w.frame.Visible then C.line else C.button
 end
 for _,w in pairs(windows) do
  if w.stroke then w.stroke.Transparency=if w.id==active then .12 else .68 end
 end
 if taskRefresh then taskRefresh() end
end
local function focus(w,typing)
 if active~=w.id then
  releaseTyping(windows[active])
  order+=1;w.frame.ZIndex=order;active=w.id;refreshDock()
 end
 if typing~=false and w.input then requestTyping(w) end
end
local function topVisible()
 local best=nil
 for _,w in pairs(windows) do if w.frame.Visible and (not best or w.frame.ZIndex>best.frame.ZIndex) then best=w end end
 active=best and best.id or nil;refreshDock()
 if best and best.input then requestTyping(best) end
end
local function minimize(w)
 releaseTyping(w);w.frame.Visible=false;topVisible()
end
-- Each window owns its world coordinates and logical size. The camera projects
-- them onto a stationary canvas; shell and maximized windows are screen-space.
local function project(w)
 if not w.frame.Parent then return end
 if w.max then
  w.scale.Scale=1
  w.frame.Position=UDim2.fromOffset(8,8)
  w.frame.Size=UDim2.fromOffset(math.max(240,desktop.AbsoluteSize.X-16),math.max(180,desktop.AbsoluteSize.Y-16))
 else
  local p=w.world*zoom+pan
  w.scale.Scale=zoom
  w.frame.Position=UDim2.fromOffset(p.X,p.Y)
  w.frame.Size=UDim2.fromOffset(w.size.X,w.size.Y)
 end
end
local function camera(p,z)
 pan=p;zoom=math.clamp(z,.45,2.25)
 updateGrid(pan,zoom)
 deskInfo.Text=("DESKTOP 01   /   %d%%   ·   X %d  Y %d   ·   MMB: Pan  /  Wheel: Zoom"):format(math.round(zoom*100),math.round(-pan.X/zoom),math.round(-pan.Y/zoom))
 for _,w in pairs(windows) do project(w) end
end
local function setPan(p)
 camera(p,1)
end
local function maximize(w)
 w.max=not w.max;project(w);focus(w)
end
local function reveal(w)
 if w.max then return end
 local p=w.world*zoom+pan
 local s=desktop.AbsoluteSize
 local extent=w.size*zoom
 if p.X+extent.X<48 or p.Y+extent.Y<42 or p.X>s.X-48 or p.Y>s.Y-42 then
  camera(Vector2.new(math.max(16,(s.X-extent.X)/2),math.max(12,(s.Y-extent.Y)/2))-w.world*zoom,zoom)
 end
end
local function startDrag(kind,w,i,edges)
 if drag then return end
 if kind=="pan" then
  if i.UserInputType~=Enum.UserInputType.MouseButton3 and i.UserInputType~=Enum.UserInputType.Touch then return end
 elseif i.UserInputType~=Enum.UserInputType.MouseButton1 and i.UserInputType~=Enum.UserInputType.Touch then return end
 if w and w.max then return end
 if w then focus(w) end
 drag={kind=kind,w=w,input=i,start=Vector2.new(i.Position.X,i.Position.Y),pan=pan,zoom=zoom,edges=edges}
 if w then drag.pos=w.world;drag.size=w.size end
end
local function contains(o,p)
 local a,s=o.AbsolutePosition,o.AbsoluteSize
 return p.X>=a.X and p.Y>=a.Y and p.X<a.X+s.X and p.Y<a.Y+s.Y
end
local function desktopPoint(p)
 return contains(desktop,p) and not contains(shell,p)
end
local function hitWindow(p)
 -- PlayerGui hit order follows actual visual layering.
 for _,hit in ipairs(gui:GetGuiObjectsAtPosition(p.X,p.Y)) do
  if hit==shell or hit:IsDescendantOf(shell) then return nil,nil end
  for _,w in pairs(windows) do
   if w.frame.Visible and (hit==w.frame or hit:IsDescendantOf(w.frame)) then return w,hit end
  end
 end
 return nil,nil
end
local function resizeEdges(w,p,touch)
 if w.max then return nil end
 local a,s=w.frame.AbsolutePosition,w.frame.AbsoluteSize
 local b=touch and 16 or 9
 local l=p.X-a.X<=b;local r=a.X+s.X-p.X<=b
 local t=p.Y-a.Y<=b;local bottom=a.Y+s.Y-p.Y<=b
 if l or r or t or bottom then return {l=l,r=r,t=t,b=bottom} end
end
watch(Input.InputBegan,function(i)
 local p=Vector2.new(i.Position.X,i.Position.Y)
 if i.UserInputType==Enum.UserInputType.MouseButton3 then
  if desktopPoint(p) then startDrag("pan",nil,i) end
  return
 end
 local touch=i.UserInputType==Enum.UserInputType.Touch
 if not touch and i.UserInputType~=Enum.UserInputType.MouseButton1 then return end
 if not desktopPoint(p) then releaseTyping(windows[active]);return end
 local w,hit=hitWindow(p)
 if not w then
  releaseTyping(windows[active]);active=nil;refreshDock()
  if touch then startDrag("pan",nil,i) end
  return
 end
 focus(w,false)
 local e=resizeEdges(w,p,touch)
 if e then startDrag("resize",w,i,e);return end
 local obj=hit;local control=false
 while obj and obj~=w.frame do
  if obj:IsA("GuiButton") or obj:IsA("TextBox") then control=true;break end
  obj=obj.Parent
 end
 if not control and w.title and (hit==w.title or hit:IsDescendantOf(w.title)) then startDrag("move",w,i)
 elseif w.input and not (hit:IsA("TextBox") and hit~=w.input) then requestTyping(w) end
end)
watch(Input.InputChanged,function(i)
 if i.UserInputType==Enum.UserInputType.MouseWheel then
  local p=Vector2.new(i.Position.X,i.Position.Y)
  if drag or not desktopPoint(p) then return end
  -- Preserve normal scrolling inside app content. Ctrl+wheel always zooms.
  local force=Input:IsKeyDown(Enum.KeyCode.LeftControl) or Input:IsKeyDown(Enum.KeyCode.RightControl)
  if not force then
   for _,hit in ipairs(gui:GetGuiObjectsAtPosition(p.X,p.Y)) do
    if hit:IsDescendantOf(canvas) then
     local o=hit
     while o and o~=canvas do
      if o:IsA("ScrollingFrame") then return end
      o=o.Parent
     end
     break
    end
   end
  end
  local localP=p-desktop.AbsolutePosition
  local nextZoom=math.clamp(zoom*1.12^i.Position.Z,.45,2.25)
  camera(localP-(localP-pan)*(nextZoom/zoom),nextZoom)
  return
 end
 local d=drag;if not d then return end
 if d.input.UserInputType==Enum.UserInputType.Touch then if i~=d.input then return end
 elseif i.UserInputType~=Enum.UserInputType.MouseMovement then return end
 local delta=Vector2.new(i.Position.X,i.Position.Y)-d.start
 if d.kind=="pan" then camera(d.pan+delta,d.zoom)
 elseif d.w and d.w.frame.Parent then
  local step=delta/d.zoom
  if d.kind=="move" then d.w.world=d.pos+step
  else
   local e=d.edges
   local minX=if d.w.id=="browser" then 420 elseif d.w.id=="kitty" then 340 else 260
   local width=math.clamp(d.size.X+(if e.r then step.X elseif e.l then -step.X else 0),minX,1600)
   local height=math.clamp(d.size.Y+(if e.b then step.Y elseif e.t then -step.Y else 0),180,1000)
   d.w.size=Vector2.new(width,height)
   d.w.world=d.pos+Vector2.new(if e.l then d.size.X-width else 0,if e.t then d.size.Y-height else 0)
  end
  project(d.w)
 end
end)
watch(Input.InputEnded,function(i)
 if drag and (i==drag.input or (drag.input.UserInputType~=Enum.UserInputType.Touch and drag.input.UserInputType==i.UserInputType)) then drag=nil end
end)
watch(Input.WindowFocusReleased,function() drag=nil end)
local function closeWindow(w)
 if windows[w.id]~=w then return end
 releaseTyping(w)
 if drag and drag.w==w then drag=nil end
 windows[w.id]=nil
 if w.cleanup then w.cleanup() end
 w.frame:Destroy();topVisible()
end
local function openApp(id)
 if windows[id] then local w=windows[id];w.frame.Visible=true;reveal(w);focus(w);return w end
 local a=apps[id];if not a then return end
 local width=math.min(a.width or 480,math.max(280,desktop.AbsoluteSize.X-30))
 local height=math.min(a.height or 320,math.max(190,desktop.AbsoluteSize.Y-30))
 local shift=0;for _ in pairs(windows) do shift+=22 end
 local f=frame(canvas,UDim2.new(),UDim2.fromOffset(width,height),C.window,.04)
 f.Active=true;round(f,16);local stroke=outline(f)
 local scale=make("UIScale",f,{Scale=zoom})
 local w={id=id,frame=f,max=false,stroke=stroke,scale=scale,world=(Vector2.new(24+shift,20+shift)-pan)/zoom,size=Vector2.new(width,height)};windows[id]=w
 project(w)
 make("UIGradient",f,{Rotation=90,Color=ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(213,206,233))})
 local title=frame(f,UDim2.fromOffset(0,0),UDim2.new(1,0,0,42),C.panel,.10);round(title,14);title.Active=true
 frame(f,UDim2.fromOffset(10,42),UDim2.new(1,-20,0,1),C.line,.65)
 local glyph=label(title,dockNames[id] or "◈",UDim2.fromOffset(13,0),UDim2.fromOffset(27,42),17);glyph.TextColor3=C.accent
 if id=="browser" then glyph.Text="";uiIcon(glyph,"moon",C.accent,21) end
 local text=label(title,a.name,UDim2.fromOffset(43,0),UDim2.new(1,-155,1,0),14);text.TextColor3=C.ink
 button(title,"—",UDim2.new(1,-105,0,5),UDim2.fromOffset(29,27),function() minimize(w) end)
 button(title,"□",UDim2.new(1,-72,0,5),UDim2.fromOffset(29,27),function() maximize(w) end)
 button(title,"×",UDim2.new(1,-39,0,5),UDim2.fromOffset(29,27),function() closeWindow(w) end)
 w.title=title
 local body=frame(f,UDim2.fromOffset(12,52),UDim2.new(1,-24,1,-68),C.window,1)
 body.ClipsDescendants=true
 focus(w,false);a.build(body,w)
 if w.input then requestTyping(w) end
 if not reducedMotion then f.BackgroundTransparency=.35;animate(f,{BackgroundTransparency=.04},.19) end
 return w
end
-- Kitty terminal interprets a finite set of virtual OS commands.
apps.kitty={name="Kitty  /  Terminal",short=">_",width=500,height=326,build=function(body,w)
 local output=make("ScrollingFrame",body,{Position=UDim2.fromOffset(0,0),Size=UDim2.new(1,0,1,-43),BackgroundColor3=C.bg,BackgroundTransparency=.18,BorderSizePixel=0,ScrollBarThickness=3,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y})
 round(output,9);pad(output,9)
 local log=make("TextLabel",output,{Size=UDim2.new(1,-6,0,0),AutomaticSize=Enum.AutomaticSize.Y,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextColor3=C.ink,BackgroundTransparency=1,Font=Enum.Font.Code,TextSize=14,Text=""})
 local cwd="/home";local history={}
 local prompt=label(body,"azr:/home $",UDim2.new(0,8,1,-34),UDim2.fromOffset(108,32),12);prompt.Font=Enum.Font.Code;prompt.TextColor3=C.accent;prompt.ZIndex=3
 local entry=make("TextBox",body,{Position=UDim2.new(0,120,1,-35),Size=UDim2.new(1,-190,0,35),BackgroundColor3=C.bg,TextColor3=C.ink,PlaceholderColor3=C.muted,TextSize=14,Font=Enum.Font.Code,ClearTextOnFocus=false,Text="",PlaceholderText="help",TextXAlignment=Enum.TextXAlignment.Left,BorderSizePixel=0})
 round(entry,9);pad(entry,8)
 w.input=entry
 entry.Focused:Connect(function() focus(w,false) end)
 local function line(text)
  log.Text=(log.Text..tostring(text).."\n"):sub(-18000)
  task.defer(function() if output.Parent then output.CanvasPosition=Vector2.new(0,math.max(0,output.AbsoluteCanvasSize.Y-output.AbsoluteWindowSize.Y)) end end)
 end
 local function run()
  local raw=entry.Text;entry.Text=""
  local cmd,args=raw:match("^%s*(%S+)%s*(.-)%s*$")
  if not cmd then if active==w.id then requestTyping(w) end;return end
  table.insert(history,raw);if #history>100 then table.remove(history,1) end;line("azr:"..cwd.." $ "..raw)
  local a,rest=args:match("^(%S+)%s*(.*)$");local p=pathOf(cwd,a)
  if cmd=="help" then line("help | ls [path] | pwd | cd path | cat file\nmkdir path | touch file | write file text\nrm file | echo text | clear | history | neofetch | open app")
  elseif cmd=="pwd" then line(cwd)
  elseif cmd=="ls" then
   if not fs[p] or not fs[p].dir then line("Directory not found") else
    local names={};for _,v in ipairs(children(p)) do table.insert(names,v.name..(v.dir and "/" or "")) end
    line(#names>0 and table.concat(names,"  ") or "(empty)")
   end
  elseif cmd=="cd" then if fs[p] and fs[p].dir then cwd=p else line("Directory not found") end
  elseif cmd=="cat" or cmd=="read" then if a and fs[p] and not fs[p].dir then line(fs[p].data) else line("File not found; use cat or read <file>") end
  elseif cmd=="mkdir" or cmd=="touch" or cmd=="write" then
   if not a then line("Path required") else
    local ok,err=put(p,cmd=="write" and rest or (cmd=="touch" and fs[p] and fs[p].data or ""),cmd=="mkdir")
    if not ok then line(err) end
   end
  elseif cmd=="rm" then
   if p:sub(1,6)=="/home/" and fs[p] and not fs[p].dir then fs[p]=nil;changed:Fire()
   else line("Only virtual files in /home can be removed") end
  elseif cmd=="echo" then line(args)
  elseif cmd=="clear" then log.Text=""
  elseif cmd=="history" then line(table.concat(history,"\n"))
  elseif cmd=="neofetch" then line("AETHER OS 0.8\nAZR Kernel / Luau\nShell: unified glass bar\nDisk: virtual / RAM\nKitty: command interpreter")
  elseif cmd=="open" then if apps[args] then openApp(args) else line("Apps: kitty, files, browser, settings, tasks") end
  else line("Unknown command: "..cmd) end
  prompt.Text="azr:"..cwd.." $"
  if active==w.id then requestTyping(w) end
 end
 button(body,"Run",UDim2.new(1,-64,1,-35),UDim2.fromOffset(64,35),run)
 entry.FocusLost:Connect(function(enter) if enter then run() end end)
 line("AZR Kernel 0.8  ·  Kitty Terminal")
 line("Type help to list virtual commands.")
end}
apps.files={name="AZR Files",short="Files",width=430,height=340,build=function(body,w)
 local cwd="/home"
 local pathLabel=label(body,cwd,UDim2.fromOffset(45,0),UDim2.new(1,-45,0,33),13)
 local list=make("ScrollingFrame",body,{Position=UDim2.fromOffset(0,40),Size=UDim2.new(.47,-4,1,-40),BackgroundColor3=C.bg,BackgroundTransparency=.2,BorderSizePixel=0,ScrollBarThickness=3,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new()});round(list,9);pad(list,6)
 local info=make("TextLabel",body,{Position=UDim2.new(.47,4,0,40),Size=UDim2.new(.53,-4,1,-40),BackgroundColor3=C.bg,BackgroundTransparency=.2,BorderSizePixel=0,TextColor3=C.ink,TextSize=13,Font=Enum.Font.Code,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,Text="Select a file"});round(info,9);pad(info,9)
 local redraw
 redraw=function()
  list:ClearAllChildren();pad(list,6)
  make("UIListLayout",list,{Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder})
  pathLabel.Text=cwd
  for i,item in ipairs(children(cwd)) do
   local b=button(list,(item.dir and "[DIR] " or "")..item.name,UDim2.new(),UDim2.new(1,-2,0,32),function()
    if item.dir then cwd=item.path;info.Text="Select a file";redraw()
    elseif fs[item.path] then info.Text=item.name.."\n\n"..fs[item.path].data end
   end);b.LayoutOrder=i;b.TextTruncate=Enum.TextTruncate.AtEnd
  end
 end
 button(body,"↑",UDim2.fromOffset(0,0),UDim2.fromOffset(38,32),function() cwd=pathOf(cwd,"..");redraw() end)
 local c=changed.Event:Connect(redraw);w.cleanup=function() c:Disconnect() end;redraw()
end}
-- Lunar Engine is also maintained as a standalone source module.
local LunarEngine=(function()
-- Lunar Engine 0.1: original Luau implementation, inspired by browser pipelines.
-- Bounded local HTML/CSS subset. No scripts, network, or external resources.
local E={}
local function trim(s) return (s:match("^%s*(.-)%s*$") or "") end
local entities={amp="&",lt="<",gt=">",quot='"',apos="'",nbsp=" "}
local function decode(s)
 return (s:gsub("&([#%w]+);",function(k)
  if entities[k] then return entities[k] end
  local n=if k:sub(1,2):lower()=="#x" then tonumber(k:sub(3),16) elseif k:sub(1,1)=="#" then tonumber(k:sub(2)) else nil
  if n and n>0 and n<=0x10ffff and not (n>=0xd800 and n<=0xdfff) then return utf8.char(n) end
  return "&"..k..";"
 end))
end
local void={br=true,hr=true,img=true,input=true,meta=true,link=true,area=true,base=true,col=true,embed=true,param=true,source=true,track=true,wbr=true}
local hidden={script=true,iframe=true,object=true,embed=true,template=true}
local function attributes(s)
 local a={};local i=1
 while i<=#s do
  local first,last,k=s:find("^%s*([%w_:%-]+)",i)
  if not first then break end
  i=last+1;k=k:lower()
  local eq=s:find("^%s*=%s*",i)
  if eq then
   local _,finish=s:find("^%s*=%s*",i);i=finish+1
   local q=s:sub(i,i)
   if q=='"' or q=="'" then
    local j=s:find(q,i+1,true) or (#s+1);a[k]=decode(s:sub(i+1,j-1));i=j+1
   else
    local v=s:match("^([^%s>]+)",i) or "";a[k]=decode(v);i+=#v
   end
  else a[k]="" end
 end
 return a
end
function E.parse(html)
 assert(type(html)=="string","HTML must be text")
 assert(#html<=65536,"Document exceeds 64 KB")
 local root={tag="#document",attrs={},children={}}
 local stack={root};local i=1;local count=1;local styles={}
 local function add(node)
  count+=1;assert(count<=1000,"Document node limit")
  local p=stack[#stack];node.parent=p;table.insert(p.children,node)
 end
 while i<=#html do
  if html:sub(i,i+3)=="<!--" then
   local j=html:find("-->",i+4,true);i=j and j+3 or #html+1
  elseif html:sub(i,i)=="<" then
   local j=i+1;local quote=nil
   while j<=#html do
    local c=html:sub(j,j)
    if quote then if c==quote then quote=nil end
    elseif c=='"' or c=="'" then quote=c elseif c==">" then break end
    j+=1
   end
   if j>#html then add({tag="#text",text=decode(html:sub(i)),attrs={},children={}});break end
   local raw=trim(html:sub(i+1,j-1));i=j+1
   local closing,name=raw:match("^(/?)([%a][%w:%-]*)")
   if name then
    name=name:lower()
    if closing=="/" then
     for k=#stack,2,-1 do if stack[k].tag==name then while #stack>=k do table.remove(stack) end;break end end
    elseif name=="style" or hidden[name] then
     local _,endStart=html:lower():find("</"..name.."%s*>",i)
     local begin=html:lower():find("</"..name.."%s*>",i)
     if name=="style" then table.insert(styles,html:sub(i,(begin or #html+1)-1)) end
     i=endStart and endStart+1 or #html+1
    else
     local rest=raw:sub(#name+1)
     local selfClosing=rest:match("/%s*$")~=nil
     if selfClosing then rest=rest:gsub("/%s*$","") end
     -- Limited optional end tags for common lists and paragraphs.
     if (name=="li" or name=="p") and stack[#stack].tag==name then table.remove(stack) end
     local node={tag=name,attrs=attributes(rest),children={}};add(node)
     if not void[name] and not selfClosing then assert(#stack<40,"Document nesting limit");table.insert(stack,node) end
    end
   end
  else
   local j=html:find("<",i,true) or #html+1
   add({tag="#text",text=decode(html:sub(i,j-1)),attrs={},children={}});i=j
  end
 end
 return root,table.concat(styles,"\n"),count
end
local allowed={color=true,["background-color"]=true,background=true,["font-size"]=true,["font-weight"]=true,["font-family"]=true,["text-align"]=true,["border-radius"]=true,padding=true,margin=true,["margin-top"]=true,["margin-bottom"]=true,["border-color"]=true,["border-width"]=true,display=true,["white-space"]=true,gap=true}
local function decl(s)
 local d={}
 for k,v in s:gmatch("([%w%-]+)%s*:%s*([^;]+)") do
  k=k:lower();if allowed[k] then d[k]=trim(v) end
 end
 return d
end
local function compound(s)
 if s=="*" then return {score=0} end
 local tag=s:match("^[%a][%w%-]*")
 local p=tag and #tag+1 or 1
 local spec={tag=tag and tag:lower(),classes={},score=tag and 1 or 0}
 while p<=#s do
  local mark,k=s:match("^([.#])([%w_%-]+)",p)
  if not mark then return nil end
  if mark=="#" then spec.id=k;spec.score+=100 else table.insert(spec.classes,k);spec.score+=10 end
  p+=#k+1
 end
 return spec
end
function E.styles(css)
 local rules={}
 css=css:gsub("/%*.-%*/","")
 for selector,body in css:gmatch("([^{}]+){([^{}]*)}") do
  for sel in selector:gmatch("[^,]+") do
   local parts={};local score=0;local valid=true
   for token in trim(sel):gmatch("%S+") do
    local p=compound(token);if not p then valid=false;break end
    score+=p.score;table.insert(parts,p)
   end
   if valid and #parts>0 then table.insert(rules,{parts=parts,score=score,values=decl(body)}) end
   if #rules>=300 then return rules end
  end
 end
 return rules
end
local function matches(n,p)
 if not n or n.tag:sub(1,1)=="#" then return false end
 if p.tag and n.tag~=p.tag then return false end
 if p.id and n.attrs.id~=p.id then return false end
 local classes={};for k in (n.attrs.class or ""):gmatch("%S+") do classes[k]=true end
 for _,k in ipairs(p.classes or {}) do if not classes[k] then return false end end
 return true
end
local function selector(n,parts)
 if not matches(n,parts[#parts]) then return false end
 local p=n.parent
 for i=#parts-1,1,-1 do
  while p and not matches(p,parts[i]) do p=p.parent end
  if not p then return false end;p=p.parent
 end
 return true
end
local inherited={color=true,["font-size"]=true,["font-weight"]=true,["font-family"]=true,["text-align"]=true,["white-space"]=true}
local headings={h1=30,h2=25,h3=20,h4=18,h5=16,h6=14}
function E.compute(root,rules)
 local function walk(n,parent)
  local s={color="#eee8fa",["font-size"]="15px",["font-family"]="sans-serif"}
  if parent then for k in pairs(inherited) do if parent[k] then s[k]=parent[k] end end end
  if headings[n.tag] then s["font-size"]=tostring(headings[n.tag]).."px";s["font-weight"]="bold";s["margin-bottom"]="8px" end
  if n.tag=="p" or n.tag=="li" then s["margin-bottom"]="8px" end
  if n.tag=="strong" or n.tag=="b" then s["font-weight"]="bold" end
  if n.tag=="a" then s.color="#bea4ff" end
  if n.tag=="pre" or n.tag=="code" then s["font-family"]="monospace" end
  if n.tag=="pre" then s["white-space"]="pre-wrap" end
  local weight={}
  for i,r in ipairs(rules) do
   if selector(n,r.parts) then
    local rank=r.score*1000+i
    for k,v in pairs(r.values) do if not weight[k] or rank>=weight[k] then s[k]=v;weight[k]=rank end end
   end
  end
  for k,v in pairs(decl(n.attrs.style or "")) do s[k]=v end
  n.style=s
  for _,c in ipairs(n.children) do walk(c,s) end
 end
 walk(root,nil);return root
end
local colors={white="#ffffff",black="#000000",red="#ff0000",blue="#0000ff",green="#008000",purple="#800080",gray="#808080",grey="#808080",yellow="#ffff00"}
local function color(s,fallback)
 s=trim((s or ""):lower());s=colors[s] or s
 if s:match("^#%x%x%x$") then s="#"..s:sub(2,2):rep(2)..s:sub(3,3):rep(2)..s:sub(4,4):rep(2) end
 if s:match("^#%x%x%x%x%x%x$") then return Color3.fromRGB(tonumber(s:sub(2,3),16),tonumber(s:sub(4,5),16),tonumber(s:sub(6,7),16)) end
 local a,b,c=s:match("^rgb%(%s*(%d+)%s*,%s*(%d+)%s*,%s*(%d+)%s*%)$")
 if a then return Color3.fromRGB(math.clamp(tonumber(a),0,255),math.clamp(tonumber(b),0,255),math.clamp(tonumber(c),0,255)) end
 return fallback
end
local function px(s,default,max)
 local v=tonumber((s or ""):match("^%s*([%d.%-]+)px%s*$") or trim(s or ""))
 return math.clamp(v or default,0,max or 80)
end
local inline={["#text"]=true,span=true,b=true,strong=true,i=true,em=true,code=true,small=true,br=true,a=true}
local skip={head=true,title=true,meta=true,link=true,script=true,style=true}
local function textOf(n)
 if n.tag=="#text" then return n.text end
 if n.tag=="br" then return "\n" end
 local t={};for _,c in ipairs(n.children) do if not skip[c.tag] then table.insert(t,textOf(c)) end end;return table.concat(t)
end
function E.title(root)
 local function find(n) if n.tag=="title" then return trim(textOf(n)) end;for _,c in ipairs(n.children) do local t=find(c);if t then return t end end end
 return find(root)
end
-- Native block layout via AutomaticSize and vertical list flow.
-- Inline runs are coalesced; nested inline link/style fidelity is intentionally limited.
function E.render(root,host,onLink)
 local function new(class,parent,props)
  local o=Instance.new(class);for k,v in pairs(props) do o[k]=v end;o.Parent=parent;return o
 end
 local function flow(parent,gap)
  new("UIListLayout",parent,{SortOrder=Enum.SortOrder.LayoutOrder,Padding=UDim.new(0,gap or 0)})
 end
 local function box(parent,s,order)
  local outer=new("Frame",parent,{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,LayoutOrder=order,BorderSizePixel=0})
  local p=px(s.padding,0,48)
  local m=px(s.margin,0,40)
  local mt=px(s["margin-top"],m,40);local mb=px(s["margin-bottom"],m,40)
  new("UIPadding",outer,{PaddingTop=UDim.new(0,mt),PaddingBottom=UDim.new(0,mb),PaddingLeft=UDim.new(0,m),PaddingRight=UDim.new(0,m)})
  local bg=color(s["background-color"] or s.background,nil)
  local inner=new("Frame",outer,{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundColor3=bg or Color3.new(),BackgroundTransparency=bg and 0 or 1,BorderSizePixel=0})
  if p>0 then new("UIPadding",inner,{PaddingTop=UDim.new(0,p),PaddingBottom=UDim.new(0,p),PaddingLeft=UDim.new(0,p),PaddingRight=UDim.new(0,p)}) end
  local r=px(s["border-radius"],0,32);if r>0 then new("UICorner",inner,{CornerRadius=UDim.new(0,r)}) end
  local bw=px(s["border-width"],0,6);if bw>0 then new("UIStroke",inner,{Thickness=bw,Color=color(s["border-color"],Color3.fromRGB(90,80,112))}) end
  flow(inner,px(s.gap,3,24));return inner
 end
 local function text(parent,value,s,order,href)
  if s["white-space"]~="pre-wrap" and s["white-space"]~="pre" then value=trim(value:gsub("%s+"," ")) end
  if value=="" then return end
  local font=if (s["font-family"] or ""):find("mono",1,true) then Enum.Font.Code elseif s["font-weight"]=="bold" or (tonumber(s["font-weight"]) or 0)>=600 then Enum.Font.GothamBold else Enum.Font.Gotham
  local alignment=if s["text-align"]=="center" then Enum.TextXAlignment.Center elseif s["text-align"]=="right" then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left
  local o=new(href and "TextButton" or "TextLabel",parent,{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,BorderSizePixel=0,LayoutOrder=order,Text=value,RichText=false,TextWrapped=true,TextXAlignment=alignment,TextYAlignment=Enum.TextYAlignment.Top,Font=font,TextSize=px(s["font-size"],15,48),TextColor3=color(s.color,Color3.fromRGB(238,232,250))})
  if href then o.AutoButtonColor=false;o.Activated:Connect(function() onLink(href) end) end
 end
 local renderNode
 renderNode=function(n,parent,order)
  local s=n.style
  if skip[n.tag] or s.display=="none" then return end
  if n.tag=="#text" then text(parent,n.text,s,order);return end
  if n.tag=="a" then text(parent,textOf(n),s,order,n.attrs.href);return end
  if n.tag=="hr" then new("Frame",parent,{Size=UDim2.new(1,0,0,1),LayoutOrder=order,BackgroundColor3=Color3.fromRGB(100,88,128),BorderSizePixel=0});return end
  if n.tag=="img" then text(parent,"[Image: "..(n.attrs.alt or "unavailable").."]",s,order);return end
  if n.tag=="input" then text(parent,"[Form control — not implemented]",s,order);return end
  local container=box(parent,s,order);local sequence=0;local pending={}
  local function flush()
   if #pending>0 then
    sequence+=1;text(container,table.concat(pending),s,sequence);table.clear(pending)
   end
  end
  if n.tag=="li" then table.insert(pending,"• ") end
  for _,c in ipairs(n.children) do
   if not skip[c.tag] and c.style.display~="none" then
    if inline[c.tag] and c.tag~="a" then table.insert(pending,textOf(c))
    else flush();sequence+=1;renderNode(c,container,sequence) end
   end
  end
  flush()
 end
 local document=new("Frame",host,{Size=UDim2.new(1,-6,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,BorderSizePixel=0,LayoutOrder=1})
 flow(document,3)
 for i,n in ipairs(root.children) do renderNode(n,document,i) end
 return document
end
function E.document(html)
 local root,css,count=E.parse(html);local rules=E.styles(css);E.compute(root,rules)
 return root,{nodes=count,rules=#rules,title=E.title(root)}
end
function E.selfTest()
 local root,info=E.document('<html><head><title>Lunar &amp; DOM</title><style>.card { color: #123456; } #x { color: red; }</style></head><body><div class="card" id="x" style="padding: 8px">Hello &lt;world&gt;</div><script>ignored()</script></body></html>')
 local node=root.children[1].children[2].children[1]
 assert(info.title=="Lunar & DOM")
 assert(node.style.color=="red" and node.style.padding=="8px")
 assert(textOf(node)=="Hello <world>")
 assert(#root.children[1].children[2].children==1)
 return true
end
return E

end)()
-- Local HTML document browser.

apps.browser={name="Lunar  /  Browser",short="Browser",width=690,height=480,build=function(body,w)
 local tabs={};local selected=1;local nextId=0
 local bookmarks={["aether://home"]=true,["aether://docs"]=true}
 local tabBar=make("ScrollingFrame",body,{Position=UDim2.fromOffset(0,0),Size=UDim2.new(1,-42,0,34),BackgroundTransparency=1,BorderSizePixel=0,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.X,ScrollingDirection=Enum.ScrollingDirection.X,ScrollBarThickness=2})
 local plus=iconButton(body,"plus",UDim2.new(1,-36,0,0),UDim2.fromOffset(36,32))
 local nav=frame(body,UDim2.fromOffset(0,40),UDim2.new(1,0,0,36),C.panel,1)
 local back=iconButton(nav,"back",UDim2.fromOffset(0,0),UDim2.fromOffset(30,34))
 local forward=iconButton(nav,"forward",UDim2.fromOffset(34,0),UDim2.fromOffset(30,34))
 local reload=iconButton(nav,"reload",UDim2.fromOffset(68,0),UDim2.fromOffset(30,34))
 local home=iconButton(nav,"home",UDim2.fromOffset(102,0),UDim2.fromOffset(30,34))
 local address=make("TextBox",nav,{Position=UDim2.fromOffset(138,0),Size=UDim2.new(1,-216,0,34),BackgroundColor3=C.bg,TextColor3=C.ink,PlaceholderColor3=C.muted,TextSize=13,Font=Enum.Font.GothamMedium,ClearTextOnFocus=false,Text="",PlaceholderText="Search AETHER or enter address",TextXAlignment=Enum.TextXAlignment.Left,BorderSizePixel=0})
 round(address,10);pad(address,8)
 local star=iconButton(nav,"star",UDim2.new(1,-72,0,0),UDim2.fromOffset(32,34))
 local go=iconButton(nav,"go",UDim2.new(1,-36,0,0),UDim2.fromOffset(36,34))
 local page=make("ScrollingFrame",body,{Position=UDim2.fromOffset(0,84),Size=UDim2.new(1,0,1,-108),BackgroundColor3=C.bg,BackgroundTransparency=.08,BorderSizePixel=0,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollingDirection=Enum.ScrollingDirection.Y,ScrollBarThickness=3})
 round(page,12)
 local status=label(body,"LOCAL BROWSER",UDim2.new(0,4,1,-20),UDim2.new(1,-8,0,20),10);status.TextColor3=C.muted
 local render,drawTabs,navigate,newTab
 local pageOrder=0
 local renderSerial=0
 local httpCache={}
 local pendingHTTP={}
 local function normalize(raw)
  raw=raw:match("^%s*(.-)%s*$") or ""
  if raw=="" then return "aether://home" end
  if raw:sub(1,1)=="/" then return "file://"..pathOf("/",raw) end
  if raw:match("^%a[%w+.-]*://") then return raw end
  if raw:match("^[%w.-]+%.[%a]+[/]?.*$") and not raw:find("%s") then return "https://"..raw end
  return "aether://search/"..raw
 end
 local function current()
  local tab=tabs[selected];return tab,tab and tab.history[tab.index] or "aether://home"
 end
 local function block(text,size,color)
  local o=make("TextLabel",page,{Size=UDim2.new(1,-6,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,TextColor3=color or C.ink,Font=Enum.Font.GothamMedium,TextSize=size or 14,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,Text=text})
  pageOrder+=1;o.LayoutOrder=pageOrder;return o
 end
 local function link(text,url)
  local b=button(page,text,UDim2.new(),UDim2.new(1,-6,0,38),function() navigate(url) end)
  pageOrder+=1;b.LayoutOrder=pageOrder;b.TextXAlignment=Enum.TextXAlignment.Left;pad(b,8);b.TextColor3=C.accent;b.TextTruncate=Enum.TextTruncate.AtEnd
 end
 local static={
  ["aether://home"]={title="AETHER Lunar",summary="Your local workspace, one address away."},
  ["file:///home/lunar.html"]={title="Lunar Engine demo",summary="HTML CSS DOM first light test page"},
  ["aether://docs"]={title="AZR Documentation",summary="AETHER OS manual, virtual paths and navigation."},
  ["aether://about"]={title="About Lunar",summary="Lunar Engine 0.1 / native Luau HTML and CSS renderer"},
  ["aether://bookmarks"]={title="Bookmarks",summary="Saved local addresses for this session."},
 }
 render=function(resetScroll)
  local tab,url=current();if not tab then return end
  renderSerial+=1;local serial=renderSerial
  if resetScroll then page.CanvasPosition=Vector2.zero end
  page:ClearAllChildren();pageOrder=0;pad(page,16)
  make("UIListLayout",page,{Padding=UDim.new(0,9),SortOrder=Enum.SortOrder.LayoutOrder})
  address.Text=url
  uiIcon(star,bookmarks[url] and "starOn" or "star",bookmarks[url] and C.accent or C.ink,18)
  uiIcon(back,"back",tab.index>1 and C.ink or C.muted,18)
  uiIcon(forward,"forward",tab.index<#tab.history and C.ink or C.muted,18)
  status.Text="LOCAL  /  "..url
  if url=="aether://home" then
   tab.title="New tab";block("A E T H E R   L U N A R",24,C.accent)
   block("Search local pages, browse virtual files, or enter aether:// addresses.",14,C.muted)
   link("First Light · HTML/CSS demo","file:///home/lunar.html");link("HTTPS test · Example Domain","https://example.com/");link("Documentation","aether://docs");link("Virtual disk / home","file:///home");link("Bookmarks","aether://bookmarks");link("About Lunar","aether://about")
  elseif url=="aether://docs" then
   tab.title="Documentation";block("AZR Documentation",23,C.accent)
   block("Navigate with Back, Forward and Reload. Open a new tab with +. Use the star to bookmark a page.")
   block("Local addresses: aether://home, aether://docs, aether://bookmarks, aether://about and file:///home.")
   block("Kitty commands can create and edit files. Lunar reads the same virtual disk. Open .html files to render HTML and basic CSS.")
   link("Lunar Engine test document","file:///home/lunar.html")
   link("Open virtual disk","file:///");link("Read system version","file:///system/version")
  elseif url=="aether://about" then
   tab.title="About";block("Lunar Browser 0.1",23,C.accent)
   block("A native document browser for AETHER OS. Tabs, history, local search, bookmarks, and the AZR virtual filesystem.")
   block("Local HTML and basic CSS are supported. HTTPS test requires the Studio server bridge. JavaScript, forms and web login are not implemented.",14,C.muted)
  elseif url=="aether://bookmarks" then
   tab.title="Bookmarks";block("Bookmarks",23,C.accent)
   local keys={};for k in pairs(bookmarks) do table.insert(keys,k) end;table.sort(keys)
   if #keys==0 then block("No bookmarks yet. Use the star in the address bar.",14,C.muted) end
   for _,k in ipairs(keys) do link(k,k) end
  elseif url:sub(1,16)=="aether://search/" then
   local query=url:sub(17):lower();tab.title="Search";block("Search local workspace",22,C.accent);block(query,14,C.muted)
   local matches=0
   for key,record in pairs(static) do
    if (key.." "..record.title.." "..record.summary):lower():find(query,1,true) then link(record.title,key);matches+=1 end
   end
   local paths={};for key in pairs(fs) do table.insert(paths,key) end;table.sort(paths)
   for _,key in ipairs(paths) do
    local record=fs[key]
    if (key.." "..(record.data or "")):lower():find(query,1,true) then link(key,"file://"..key);matches+=1 end
   end
   if matches==0 then block("No local results. External web search is not connected.",14,C.muted) end
  elseif url:sub(1,7)=="file://" then
   local p=pathOf("/",url:sub(8));local record=fs[p]
   tab.title=p=="/" and "Virtual disk" or p:match("[^/]+$") or "File"
   block(p,20,C.accent)
   if not record then block("File or directory not found.",14,C.muted)
   elseif record.dir then
    if p~="/" then link("↑  Parent directory","file://"..pathOf(p,"..")) end
    for _,item in ipairs(children(p)) do link((item.dir and "[DIR]  " or "")..item.name,"file://"..item.path) end
    if #children(p)==0 then block("Empty directory",14,C.muted) end
   else
    if p:lower():match("%.html?$") then
     local ok,root,info=pcall(LunarEngine.document,record.data or "")
     if ok then
      local rendered,err=pcall(function()
       LunarEngine.render(root,page,function(href)
        if type(href)~="string" or href=="" then return end
        if href:match("^%a[%w+.-]*://") then navigate(href)
        elseif href:sub(1,1)=="/" then navigate("file://"..pathOf("/",href))
        elseif not href:find(":",1,true) and href:sub(1,1)~="#" then navigate("file://"..pathOf(parentOf(p),href)) end
       end)
      end)
      if rendered then
       tab.title=info.title or tab.title;status.Text=("LUNAR ENGINE 0.1  /  %d nodes  ·  %d CSS rules"):format(info.nodes,info.rules)
      else block("Render error: "..tostring(err),14,C.muted) end
     else block("Parse error: "..tostring(root),14,C.muted) end
    else local b=block(record.data or "",14);b.Font=Enum.Font.Code end
   end
  elseif url=="https://example.com/" or url=="https://example.com" then
   local key="https://example.com/"
   local response=httpCache[key]
   if response and response.ok then
    local ok,doc,info=pcall(LunarEngine.document,response.body)
    if ok then
     local rendered,err=pcall(LunarEngine.render,doc,page,function(href)
      if href==key or href=="https://example.com" then navigate(key) end
     end)
     if rendered then tab.title=info.title or "Example Domain";status.Text=("HTTPS  /  %d  ·  %d nodes"):format(response.status,info.nodes)
     else block("Render error: "..tostring(err),14,C.muted) end
    else block("Parse error: "..tostring(doc),14,C.muted) end
   elseif response then
    tab.title="Connection error";block("HTTPS connection failed",23,C.accent);block(response.error or "Request failed",14,C.muted);status.Text="HTTPS  /  Error"
   else
    local bridge=game:GetService("ReplicatedStorage"):FindFirstChild("LunarHTTPS")
    if not bridge or not bridge:IsA("RemoteFunction") then
     tab.title="Bridge offline";block("HTTPS bridge not installed",23,C.accent)
     block("Install LunarHTTPS.server.luau in ServerScriptService of your own Studio place and enable HTTP Requests.",14,C.muted)
     status.Text="HTTPS  /  Bridge offline"
    else
     tab.title="Loading";block("Connecting securely…",23,C.accent);status.Text="HTTPS  /  Connecting"
     if not pendingHTTP[key] then
      pendingHTTP[key]=true
      task.spawn(function()
       local ok,result=pcall(function() return bridge:InvokeServer(key) end)
       pendingHTTP[key]=nil
       if not w.frame.Parent then return end
       if not ok or type(result)~="table" then result={ok=false,error="Server bridge unavailable"} end
       if result.ok and (type(result.body)~="string" or #result.body>65536 or type(result.status)~="number") then result={ok=false,error="Invalid response"} end
       httpCache[key]=result
       local _,now=current()
       if now==key or now=="https://example.com" then
        if Input:GetFocusedTextBox()~=address then render(true) end
       end
      end)
     end
    end
   end
  else
   tab.title="Unavailable";block("Address not supported",23,C.accent)
   block("This HTTPS prototype allows only the Example Domain test page. Other remote sites and insecure HTTP are not enabled.",14,C.muted)
   block(url,13);link("HTTPS test","https://example.com/");link("Return home","aether://home")
   status.Text="HTTPS  /  Address not allowed"
  end
  drawTabs()
 end
 drawTabs=function()
  tabBar:ClearAllChildren()
  make("UIListLayout",tabBar,{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder})
  for i,tab in ipairs(tabs) do
   local t=frame(tabBar,UDim2.new(),UDim2.fromOffset(145,30),if i==selected then C.line else C.button);round(t,9);t.LayoutOrder=i
   local b=button(t,tab.title or "New tab",UDim2.fromOffset(0,0),UDim2.new(1,-26,1,0),function() selected=i;render(true) end)
   b.TextTruncate=Enum.TextTruncate.AtEnd;b.BackgroundTransparency=.2
   local x=iconButton(t,"close",UDim2.new(1,-25,0,1),UDim2.fromOffset(24,28),function()
    if #tabs==1 then tabs[1].history={"aether://home"};tabs[1].index=1
    else table.remove(tabs,i);if i<selected then selected-=1 end;selected=math.clamp(selected,1,#tabs) end
    render(true)
   end);x.TextColor3=C.muted
  end
  plus.TextColor3=#tabs<8 and C.ink or C.muted
 end
 navigate=function(raw)
  local tab=current();if not tab then return end
  local url=normalize(raw):sub(1,1024)
  if url~=tab.history[tab.index] then
   while #tab.history>tab.index do table.remove(tab.history) end
   table.insert(tab.history,url)
   if #tab.history>80 then table.remove(tab.history,1) end
   tab.index=#tab.history
  end
  render(true)
 end
 newTab=function()
  if #tabs>=8 then return end
  nextId+=1;table.insert(tabs,{id=nextId,title="New tab",history={"aether://home"},index=1});selected=#tabs
  render(true)
 end
 plus.Activated:Connect(newTab)
 back.Activated:Connect(function() local t=current();if t.index>1 then t.index-=1;render(true) end end)
 forward.Activated:Connect(function() local t=current();if t.index<#t.history then t.index+=1;render(true) end end)
 reload.Activated:Connect(function() local _,u=current();if u=="https://example.com/" or u=="https://example.com" then httpCache["https://example.com/"]=nil end;render(true) end)
 home.Activated:Connect(function() navigate("aether://home") end)
 go.Activated:Connect(function() navigate(address.Text) end)
 address.FocusLost:Connect(function(enter) if enter then navigate(address.Text) end end)
 star.Activated:Connect(function() local _,url=current();bookmarks[url]=not bookmarks[url] or nil;render(false) end)
 local fileConn=changed.Event:Connect(function()
  if not w.frame.Parent then return end
  local _,url=current()
  if url:sub(1,7)=="file://" or url:sub(1,16)=="aether://search/" then
   if Input:GetFocusedTextBox()~=address then render(false) end
  end
 end)
 local keyConn=Input.InputBegan:Connect(function(i)
  if active~=w.id or not w.frame.Visible then return end
  local ctrl=Input:IsKeyDown(Enum.KeyCode.LeftControl) or Input:IsKeyDown(Enum.KeyCode.RightControl)
  if ctrl and i.KeyCode==Enum.KeyCode.L then address:CaptureFocus();address.CursorPosition=#address.Text+1;address.SelectionStart=1 end
  if ctrl and i.KeyCode==Enum.KeyCode.T then newTab() end
 end)
 w.cleanup=function() fileConn:Disconnect();keyConn:Disconnect() end
 local ok,err=pcall(LunarEngine.selfTest)
 if not ok then warn("[Lunar Engine] self-test failed: "..tostring(err)) end
 newTab()
end}
apps.settings={name="System  /  Settings",short="Settings",width=380,height=265,build=function(body)
 label(body,"Appearance",UDim2.fromOffset(0,0),UDim2.new(1,0,0,26),16)
 button(body,"Violet glass",UDim2.fromOffset(0,34),UDim2.new(.5,-4,0,40),function() shell.BackgroundColor3=C.panel;gradient.Color=ColorSequence.new(Color3.fromRGB(25,21,38),Color3.fromRGB(12,12,20)) end)
 button(body,"Midnight blue",UDim2.new(.5,4,0,34),UDim2.new(.5,-4,0,40),function() shell.BackgroundColor3=Color3.fromRGB(29,41,67);gradient.Color=ColorSequence.new(Color3.fromRGB(21,30,52),Color3.fromRGB(10,13,24)) end)
 button(body,"Toggle desktop grid",UDim2.fromOffset(0,84),UDim2.new(1,0,0,36),function() grid.Visible=not grid.Visible end)
 button(body,"Center workspace",UDim2.fromOffset(0,130),UDim2.new(1,0,0,36),function() setPan(Vector2.zero) end)
end}
apps.tasks={name="AZR  /  Window Manager",short="Tasks",width=370,height=285,build=function(body,w)
 local l=make("ScrollingFrame",body,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BorderSizePixel=0,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=3})
 local function redraw()
  if not l.Parent then return end
  l:ClearAllChildren();make("UIListLayout",l,{Padding=UDim.new(0,5)})
  for _,id in ipairs({"kitty","files","browser","settings","tasks"}) do
   local item=windows[id]
   button(l,apps[id].name.."  ·  "..(item and (item.frame.Visible and "OPEN" or "MINIMIZED") or "CLOSED"),UDim2.new(),UDim2.new(1,0,0,36),function() openApp(id);redraw() end)
  end
 end
 taskRefresh=redraw;w.cleanup=function() taskRefresh=nil end;redraw()
end}
for _,id in ipairs({"kitty","files","browser","settings","tasks"}) do
 local b=button(dock,apps[id].short,UDim2.new(),UDim2.new(.24,-4,0,34),function()
  local w=windows[id]
  if w and w.frame.Visible and active==id then minimize(w) else openApp(id) end
 end);b.Text=if id=="browser" then "" else dockNames[id];b.TextSize=19;b.Size=UDim2.new(.20,-5,0,39);dockButtons[id]=b
 if id=="browser" then uiIcon(b,"moon",C.accent,22) end
 local dot=frame(b,UDim2.new(.5,-7,1,-5),UDim2.fromOffset(14,3),C.accent);dot.Name="Indicator";dot.Visible=false;round(dot,3)
end
local popup=nil
local menuKind=nil
local function shellHeight(h)
 animate(shell,{Size=UDim2.new(1,-28,0,h)},.24)
end
local function hidePopup()
 if popup then popup:Destroy();popup=nil end
 menuKind=nil;shellHeight(56)
end
local function showMenu(system)
 releaseTyping(windows[active])
 if popup then popup:Destroy();popup=nil end
 menuKind=system and "system" or "apps"
 local height=system and 230 or 258
 shellHeight(60+height)
 local p=frame(shell,UDim2.fromOffset(7,60),UDim2.new(1,-14,0,height-6),C.panel,.26)
 round(p,14);outline(p);popup=p
 label(p,system and "CONTROL CENTER" or "APPLICATIONS",UDim2.fromOffset(12,6),UDim2.new(1,-54,0,28),13).TextColor3=C.accent
 button(p,"×",UDim2.new(1,-36,0,5),UDim2.fromOffset(28,27),hidePopup)
 if system then
  local options={
   {"⌂  Center desktop",function() setPan(Vector2.zero) end},
   {"▦  Desktop grid",function() grid.Visible=not grid.Visible end},
   {"~  Reduce motion",function() reducedMotion=not reducedMotion end},
   {"⚙  Appearance",function() openApp("settings") end},
   {"▤  Window manager",function() openApp("tasks") end},
   {"×  Exit OS",function() screen:Destroy() end},
  }
  for i,item in ipairs(options) do
   local col=(i-1)%2;local row=math.floor((i-1)/2)
   local b=button(p,item[1],UDim2.new(col*.5,8,0,40+row*54),UDim2.new(.5,-16,0,46),function() hidePopup();item[2]() end)
   b.TextWrapped=true
  end
 else
  local search=make("TextBox",p,{Position=UDim2.fromOffset(9,38),Size=UDim2.new(1,-18,0,34),Text="",PlaceholderText="Search applications",ClearTextOnFocus=false,TextColor3=C.ink,PlaceholderColor3=C.muted,BackgroundColor3=C.bg,BorderSizePixel=0,Font=Enum.Font.GothamMedium,TextSize=13,TextXAlignment=Enum.TextXAlignment.Left})
  round(search,9);pad(search,8)
  local results=frame(p,UDim2.fromOffset(8,80),UDim2.new(1,-16,0,170),C.panel,1)
  make("UIGridLayout",results,{CellSize=UDim2.new(.5,-4,0,49),CellPadding=UDim2.fromOffset(8,7),FillDirectionMaxCells=2,SortOrder=Enum.SortOrder.LayoutOrder})
  local function redraw()
   for _,o in ipairs(results:GetChildren()) do if o:IsA("TextButton") then o:Destroy() end end
   local q=search.Text:lower()
   for i,id in ipairs({"kitty","files","browser","settings","tasks"}) do
    if q=="" or (apps[id].name.." "..id):lower():find(q,1,true) then
     local b=button(results,if id=="browser" then "Lunar Browser" else (dockNames[id] or "").."   "..apps[id].name,UDim2.new(),UDim2.new(),function() hidePopup();openApp(id) end)
     if id=="browser" then local m=uiIcon(b,"moon",C.accent,18);m.Position=UDim2.new(0,16,.5,0) end
     b.LayoutOrder=i;b.TextWrapped=true
    end
   end
  end
  search:GetPropertyChangedSignal("Text"):Connect(redraw);redraw()
 end
end
local function menu(kind)
 if popup and menuKind==kind then hidePopup() else showMenu(kind=="system") end
end
startBtn.Activated:Connect(function() menu("apps") end)
controls.Activated:Connect(function() menu("system") end)
homeBtn.Activated:Connect(function() setPan(Vector2.zero);hidePopup() end)
watch(Input.InputBegan,function(i,processed)
 if processed or Input:GetFocusedTextBox() then return end
 if i.KeyCode==Enum.KeyCode.Escape and popup then hidePopup() end
 if i.KeyCode==Enum.KeyCode.Space and (Input:IsKeyDown(Enum.KeyCode.LeftControl) or Input:IsKeyDown(Enum.KeyCode.RightControl)) then menu("apps") end
end)
-- Built-in Calcite cursor context resolver.
-- Keep native cursor available when the pack or EditableImage API is unavailable.
local function resizeCursor(e)
 if (e.l or e.r) and (e.t or e.b) then
  return ((e.l and e.t) or (e.r and e.b)) and "nwse" or "nesw"
 end
 return (e.l or e.r) and "ew" or "ns"
end
local function cursorContext(p)
 if drag then
  if drag.kind=="resize" and drag.edges then return resizeCursor(drag.edges) end
  return drag.kind=="pan" and "grab" or "move"
 end
 if not contains(root,p) then return nil end
 if desktopPoint(p) then
  local w,hit=hitWindow(p)
  if w then
   local e=resizeEdges(w,p,false)
   if e then return resizeCursor(e) end
   local o=hit
   while o and o~=w.frame do
    if o:IsA("TextBox") then return "text" end
    if o:IsA("GuiButton") then return "hand" end
    o=o.Parent
   end
   if w.title and (hit==w.title or hit:IsDescendantOf(w.title)) and not w.max then return "move" end
  end
 end
 for _,hit in ipairs(gui:GetGuiObjectsAtPosition(p.X,p.Y)) do
  if hit:IsDescendantOf(screen) then
   local o=hit
   while o and o~=screen do
    if o:IsA("TextBox") then return "text" end
    if o:IsA("GuiButton") then return "hand" end
    o=o.Parent
   end
   break
  end
 end
 return "arrow"
end
--[=[
Calcite Cursors 1.3.1
MIT License
Copyright (c) 2026 Magpyka
Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:
The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.
THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
]=]
local function installCalcite()
 local AS=game:GetService("AssetService")
 local ES=game:GetService("EncodingService")
 local atlas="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"
 local names={"arrow","hand","text","move","grab","ew","ns","nwse","nesw"}
 local hotspots={arrow=Vector2.new(7,3),hand=Vector2.new(14,2),text=Vector2.new(16,16),move=Vector2.new(16,16),grab=Vector2.new(16,10),ew=Vector2.new(16,16),ns=Vector2.new(16,16),nwse=Vector2.new(16,16),nesw=Vector2.new(16,16)}
 local images={}
 local ok,err=pcall(function()
  local packed=ES:Base64Decode(buffer.fromstring(atlas))
  assert(ES:GetDecompressedBufferSize(packed,Enum.CompressionAlgorithm.Zstd)==36864,"Cursor atlas size mismatch")
  local pixels=ES:DecompressBuffer(packed,Enum.CompressionAlgorithm.Zstd)
  for i,name in ipairs(names) do
   local rgba=buffer.create(4096)
   for j=0,1023 do
    local k=(i-1)*1024+j
    local r=buffer.readu8(pixels,k)
    buffer.writeu8(rgba,j*4,r)
    buffer.writeu8(rgba,j*4+1,(r+buffer.readu8(pixels,9216+k))%256)
    buffer.writeu8(rgba,j*4+2,(r+buffer.readu8(pixels,18432+k))%256)
    buffer.writeu8(rgba,j*4+3,buffer.readu8(pixels,27648+k))
   end
   local im=assert(AS:CreateEditableImage({Size=Vector2.new(32,32)}),"EditableImage unavailable")
   images[name]=im;im:WritePixelsBuffer(Vector2.zero,Vector2.new(32,32),rgba)
  end
 end)
 if not ok then
  for _,im in pairs(images) do im:Destroy() end
  warn("Calcite cursor fallback: "..tostring(err));return
 end
 if not screen.Parent then for _,im in pairs(images) do im:Destroy() end;return end
 local layer=Instance.new("ScreenGui")
 layer.Name="AetherOSCalciteCursor";layer.IgnoreGuiInset=true;layer.ResetOnSpawn=false
 layer.DisplayOrder=screen.DisplayOrder+1;layer.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
 layer.Parent=gui
 local cursor=Instance.new("ImageLabel")
 cursor.Name="Pointer";cursor.Size=UDim2.fromOffset(32,32);cursor.BackgroundTransparency=1
 cursor.Active=false;cursor.Interactable=false;cursor.Selectable=false;cursor.Visible=false
 cursor.ZIndex=100;cursor.Parent=layer
 local owned=false;local previous=true;local last=nil;local stopped=false
 local conn,death
 local function restore()
  cursor.Visible=false
  if owned then Input.MouseIconEnabled=previous;owned=false end
 end
 local function stop()
  if stopped then return end;stopped=true
  if conn then conn:Disconnect() end;if death then death:Disconnect() end
  restore();layer:Destroy();for _,im in pairs(images) do im:Destroy() end
 end
 death=screen.Destroying:Connect(stop)
 conn=Run.RenderStepped:Connect(function()
  if not screen.Parent then stop();return end
  if not screen.Enabled or not Input.MouseEnabled or Input:GetLastInputType()==Enum.UserInputType.Touch then restore();return end
  local p=Input:GetMouseLocation()
  local success,key=pcall(cursorContext,p)
  if not success or not key then restore();return end
  if not images[key] then key="arrow" end
  if key~=last then
   local shown=pcall(function() cursor.ImageContent=Content.fromObject(images[key]) end)
   if not shown then stop();return end
   last=key
  end
  local hot=hotspots[key]
  cursor.Position=UDim2.fromOffset(p.X-hot.X,p.Y-hot.Y)
  cursor.Visible=true
  if not owned then previous=Input.MouseIconEnabled;owned=true end
  Input.MouseIconEnabled=false
 end)
end
task.defer(function()
 if not screen.Parent then return end
 local ok,err=pcall(installCalcite)
 if not ok then warn("Calcite cursor unavailable: "..tostring(err)) end
end)
local elapsed,frames=0,0
watch(Run.RenderStepped,function(dt)
 elapsed+=dt;frames+=1
 if elapsed>=1 then clock.Text=os.date("%H:%M");dateLabel.Text=os.date("%d.%m");fpsLabel.Text=math.floor(frames/elapsed+.5).." FPS";elapsed=0;frames=0 end
end)
watch(root:GetPropertyChangedSignal("AbsoluteSize"),function()
 camera(pan,zoom)
end)
screen.Destroying:Connect(function()
 for _,w in pairs(windows) do if w.cleanup then w.cleanup() end end
 for _,c in ipairs(connections) do c:Disconnect() end
 table.clear(connections);drag=nil
end)
task.defer(function()
 if screen.Parent then
  camera(pan,zoom)
  openApp("kitty")
  if desktop.AbsoluteSize.X>=920 then
   local w=openApp("files")
   if w then w.world=(Vector2.new(math.floor(desktop.AbsoluteSize.X*.55),90)-pan)/zoom;project(w) end
  end
 end
end)
