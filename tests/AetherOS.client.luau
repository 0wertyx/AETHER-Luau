-- AETHER OS 0.4 | standalone UI prototype for Roblox Studio.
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
 ["/config/theme.txt"]={data="theme=violet\nversion=0.4"},
 ["/system/version"]={data="AZR Kernel 0.4 / Luau sandbox"},
 ["/apps/kitty"]={data="Kitty Terminal"},["/apps/files"]={data="AZR Files"},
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
local dockNames={kitty=">_",files="▤",settings="⚙",tasks="▦"}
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
  b.Text=dockNames[id] or apps[id].short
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
   local minX=d.w.id=="kitty" and 340 or 260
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
  elseif cmd=="neofetch" then line("AETHER OS 0.4\nAZR Kernel / Luau\nShell: unified glass bar\nDisk: virtual / RAM\nKitty: command interpreter")
  elseif cmd=="open" then if apps[args] then openApp(args) else line("Apps: kitty, files, settings, tasks") end
  else line("Unknown command: "..cmd) end
  prompt.Text="azr:"..cwd.." $"
  if active==w.id then requestTyping(w) end
 end
 button(body,"Run",UDim2.new(1,-64,1,-35),UDim2.fromOffset(64,35),run)
 entry.FocusLost:Connect(function(enter) if enter then run() end end)
 line("AZR Kernel 0.4  ·  Kitty Terminal")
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
  for _,id in ipairs({"kitty","files","settings","tasks"}) do
   local item=windows[id]
   button(l,apps[id].name.."  ·  "..(item and (item.frame.Visible and "OPEN" or "MINIMIZED") or "CLOSED"),UDim2.new(),UDim2.new(1,0,0,36),function() openApp(id);redraw() end)
  end
 end
 taskRefresh=redraw;w.cleanup=function() taskRefresh=nil end;redraw()
end}
for _,id in ipairs({"kitty","files","settings","tasks"}) do
 local b=button(dock,apps[id].short,UDim2.new(),UDim2.new(.24,-4,0,34),function()
  local w=windows[id]
  if w and w.frame.Visible and active==id then minimize(w) else openApp(id) end
 end);b.Text=dockNames[id];b.TextSize=19;b.Size=UDim2.new(.24,-4,0,39);dockButtons[id]=b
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
 local height=system and 230 or 210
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
  local results=frame(p,UDim2.fromOffset(8,80),UDim2.new(1,-16,0,116),C.panel,1)
  make("UIGridLayout",results,{CellSize=UDim2.new(.5,-4,0,49),CellPadding=UDim2.fromOffset(8,7),FillDirectionMaxCells=2,SortOrder=Enum.SortOrder.LayoutOrder})
  local function redraw()
   for _,o in ipairs(results:GetChildren()) do if o:IsA("TextButton") then o:Destroy() end end
   local q=search.Text:lower()
   for i,id in ipairs({"kitty","files","settings","tasks"}) do
    if q=="" or (apps[id].name.." "..id):lower():find(q,1,true) then
     local b=button(results,(dockNames[id] or "").."   "..apps[id].name,UDim2.new(),UDim2.new(),function() hidePopup();openApp(id) end)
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
-- Optional CalciteCursorPack ModuleScript, installed in StarterPlayerScripts.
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
task.defer(function()
 if not screen.Parent then return end
 local scripts=Players.LocalPlayer:FindFirstChild("PlayerScripts")
 local module=scripts and scripts:FindFirstChild("CalciteCursorPack")
 if not module and script and script.Parent then module=script.Parent:FindFirstChild("CalciteCursorPack") end
 if module and module:IsA("ModuleScript") then
  local ok,pack=pcall(require,module)
  if ok and type(pack)=="table" and type(pack.install)=="function" then
   local success,err=pcall(pack.install,screen,cursorContext)
   if not success then warn("Calcite cursor initialization failed: "..tostring(err)) end
  end
 end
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
