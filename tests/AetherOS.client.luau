-- AETHER OS 0.1 | standalone UI prototype for Roblox Studio.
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
local C={bg=Color3.fromRGB(20,17,29),panel=Color3.fromRGB(42,34,57),window=Color3.fromRGB(30,25,43),line=Color3.fromRGB(91,73,123),ink=Color3.fromRGB(238,231,250),muted=Color3.fromRGB(167,153,191),accent=Color3.fromRGB(183,151,255),button=Color3.fromRGB(57,45,78)}
local function make(class,parent,props)
 local o=Instance.new(class)
 for k,v in pairs(props or {}) do o[k]=v end
 o.Parent=parent;return o
end
local function round(o,n)
 make("UICorner",o,{CornerRadius=UDim.new(0,n or 12)})
end
local function outline(o)
 make("UIStroke",o,{Color=C.line,Transparency=.38,Thickness=1})
end
local function frame(parent,pos,size,col,alpha)
 return make("Frame",parent,{Position=pos,Size=size,BackgroundColor3=col or C.panel,BackgroundTransparency=alpha or 0,BorderSizePixel=0})
end
local function label(parent,text,pos,size,sz)
 return make("TextLabel",parent,{Text=text,Position=pos,Size=size,TextSize=sz or 14,TextColor3=C.ink,BackgroundTransparency=1,Font=Enum.Font.GothamMedium,TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd})
end
local function button(parent,text,pos,size,fn)
 local o=make("TextButton",parent,{Text=text,Position=pos,Size=size,BackgroundColor3=C.button,TextColor3=C.ink,TextSize=13,Font=Enum.Font.GothamMedium,BorderSizePixel=0,AutoButtonColor=true})
 round(o,9);if fn then o.Activated:Connect(fn) end;return o
end
local function pad(o,n)
 make("UIPadding",o,{PaddingLeft=UDim.new(0,n),PaddingRight=UDim.new(0,n),PaddingTop=UDim.new(0,n),PaddingBottom=UDim.new(0,n)})
end
local root=frame(screen,UDim2.fromScale(0,0),UDim2.fromScale(1,1),C.bg)
local desktop=frame(root,UDim2.fromOffset(0,68),UDim2.new(1,0,1,-68),C.bg)
desktop.ClipsDescendants=true
local wallpaper=frame(desktop,UDim2.fromScale(0,0),UDim2.fromScale(1,1),C.bg)
wallpaper.Active=true
local gradient=make("UIGradient",wallpaper,{Rotation=35,Color=ColorSequence.new(Color3.fromRGB(25,21,38),Color3.fromRGB(12,12,20))})
local grid=frame(wallpaper,UDim2.fromScale(0,0),UDim2.fromScale(1,1),C.bg,1)
for i=0,32 do frame(grid,UDim2.fromScale(i/32,0),UDim2.new(0,1,1,0),C.line,.86) end
for i=0,20 do frame(grid,UDim2.fromScale(0,i/20),UDim2.new(1,0,0,1),C.line,.86) end
local watermark=label(wallpaper,"A E T H E R   /   O S",UDim2.new(.5,-160,.5,-25),UDim2.fromOffset(320,50),22)
watermark.TextXAlignment=Enum.TextXAlignment.Center;watermark.TextTransparency=.75
local canvas=frame(desktop,UDim2.fromOffset(0,0),UDim2.fromScale(1,1),C.bg,1)
local shell=frame(root,UDim2.fromOffset(12,10),UDim2.new(1,-24,0,48),C.panel,.12)
shell.ZIndex=100;round(shell,20);outline(shell)
local startBtn=button(shell,"AETHER  /  OS",UDim2.fromOffset(6,6),UDim2.fromOffset(134,36))
local homeBtn=button(shell,"Home",UDim2.fromOffset(146,6),UDim2.fromOffset(58,36))
local dock=frame(shell,UDim2.fromOffset(212,5),UDim2.new(1,-420,1,-10),C.panel,1)
local dockLayout=make("UIListLayout",dock,{FillDirection=Enum.FillDirection.Horizontal,HorizontalAlignment=Enum.HorizontalAlignment.Center,VerticalAlignment=Enum.VerticalAlignment.Center,Padding=UDim.new(0,5)})
local clock=label(shell,"--:--",UDim2.new(1,-202,0,6),UDim2.fromOffset(58,36),14);clock.TextXAlignment=Enum.TextXAlignment.Center
local fpsLabel=label(shell,"-- FPS",UDim2.new(1,-142,0,6),UDim2.fromOffset(64,36),12);fpsLabel.TextColor3=C.muted
local controls=button(shell,"System",UDim2.new(1,-78,0,6),UDim2.fromOffset(72,36))
local function responsive()
 local narrow=shell.AbsoluteSize.X<720
 startBtn.Size=UDim2.fromOffset(narrow and 86 or 134,36)
 startBtn.Text=narrow and "AZR / OS" or "AETHER  /  OS"
 homeBtn.Visible=not narrow;fpsLabel.Visible=not narrow
 clock.Position=UDim2.new(1,narrow and -136 or -202,0,6)
 dock.Position=UDim2.fromOffset(narrow and 96 or 212,5)
 dock.Size=UDim2.new(1,narrow and -236 or -420,1,-10)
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
 ["/config/theme.txt"]={data="theme=violet\nversion=0.1"},
 ["/system/version"]={data="AZR Kernel 0.1 / Luau sandbox"},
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
local order=1
local drag=nil
local pan=Vector2.zero
local active=nil
local function refreshDock()
 for id,b in pairs(dockButtons) do
  local w=windows[id]
  b.Text=(w and (w.frame.Visible and "● " or "○ ") or "")..apps[id].short
  b.BackgroundColor3=if active==id and w and w.frame.Visible then C.line else C.button
 end
end
local function focus(w)
 order+=1;w.frame.ZIndex=order;active=w.id;refreshDock()
end
local function topVisible()
 local best=nil
 for _,w in pairs(windows) do if w.frame.Visible and (not best or w.frame.ZIndex>best.frame.ZIndex) then best=w end end
 active=best and best.id or nil;refreshDock()
end
local function minimize(w)
 w.frame.Visible=false;topVisible()
end
local function maximize(w)
 if w.max then
  w.frame.Position=w.savedPos;w.frame.Size=w.savedSize;w.max=false
 else
  w.savedPos=w.frame.Position;w.savedSize=w.frame.Size;w.max=true
  w.frame.Position=UDim2.fromOffset(-pan.X+8,-pan.Y+8)
  w.frame.Size=UDim2.fromOffset(math.max(240,desktop.AbsoluteSize.X-16),math.max(180,desktop.AbsoluteSize.Y-16))
 end
 focus(w)
end
local function setPan(p)
 pan=p;canvas.Position=UDim2.fromOffset(p.X,p.Y)
 for _,w in pairs(windows) do if w.max then w.frame.Position=UDim2.fromOffset(-p.X+8,-p.Y+8) end end
end
local function startDrag(kind,w,i)
 if i.UserInputType~=Enum.UserInputType.MouseButton1 and i.UserInputType~=Enum.UserInputType.Touch then return end
 if w and w.max then return end
 if w then focus(w) end
 drag={kind=kind,w=w,input=i,start=Vector2.new(i.Position.X,i.Position.Y),pan=pan}
 if w then drag.pos=w.frame.Position;drag.size=w.frame.AbsoluteSize end
end
watch(Input.InputChanged,function(i)
 local d=drag;if not d then return end
 if d.input.UserInputType==Enum.UserInputType.Touch then if i~=d.input then return end
 elseif i.UserInputType~=Enum.UserInputType.MouseMovement then return end
 local delta=Vector2.new(i.Position.X,i.Position.Y)-d.start
 if d.kind=="pan" then setPan(d.pan+delta)
 elseif d.w and d.w.frame.Parent then
  if d.kind=="move" then d.w.frame.Position=d.pos+UDim2.fromOffset(delta.X,delta.Y)
  else d.w.frame.Size=UDim2.fromOffset(math.clamp(d.size.X+delta.X,260,1600),math.clamp(d.size.Y+delta.Y,180,1000)) end
 end
end)
watch(Input.InputEnded,function(i)
 if drag and (i==drag.input or (drag.input.UserInputType==Enum.UserInputType.MouseButton1 and i.UserInputType==Enum.UserInputType.MouseButton1)) then drag=nil end
end)
wallpaper.InputBegan:Connect(function(i) startDrag("pan",nil,i) end)
local function closeWindow(w)
 if windows[w.id]~=w then return end
 windows[w.id]=nil
 if w.cleanup then w.cleanup() end
 w.frame:Destroy();topVisible()
end
local function openApp(id)
 if windows[id] then local w=windows[id];w.frame.Visible=true;focus(w);return w end
 local a=apps[id];if not a then return end
 local width=math.min(a.width or 480,math.max(280,desktop.AbsoluteSize.X-30))
 local height=math.min(a.height or 320,math.max(190,desktop.AbsoluteSize.Y-30))
 local shift=0;for _ in pairs(windows) do shift+=22 end
 local f=frame(canvas,UDim2.fromOffset(24+shift-pan.X,20+shift-pan.Y),UDim2.fromOffset(width,height),C.window,.04)
 f.Active=true;round(f,14);outline(f)
 local w={id=id,frame=f,max=false};windows[id]=w
 local title=frame(f,UDim2.fromOffset(0,0),UDim2.new(1,0,0,37),C.panel,.15);round(title,12);title.Active=true
 local text=label(title,a.name,UDim2.fromOffset(12,0),UDim2.new(1,-122,1,0),14);text.TextColor3=C.accent
 button(title,"—",UDim2.new(1,-105,0,5),UDim2.fromOffset(29,27),function() minimize(w) end)
 button(title,"□",UDim2.new(1,-72,0,5),UDim2.fromOffset(29,27),function() maximize(w) end)
 button(title,"×",UDim2.new(1,-39,0,5),UDim2.fromOffset(29,27),function() closeWindow(w) end)
 title.InputBegan:Connect(function(i) startDrag("move",w,i) end)
 f.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then focus(w) end end)
 local body=frame(f,UDim2.fromOffset(9,42),UDim2.new(1,-18,1,-56),C.window,1)
 body.ClipsDescendants=true
 local grip=button(f,"◢",UDim2.new(1,-20,1,-20),UDim2.fromOffset(18,18))
 grip.InputBegan:Connect(function(i) startDrag("resize",w,i) end)
 focus(w);a.build(body,w);return w
end
-- Kitty terminal interprets a finite set of virtual OS commands.
apps.kitty={name="Kitty  /  Terminal",short=">_",width=500,height=326,build=function(body,w)
 local output=make("ScrollingFrame",body,{Position=UDim2.fromOffset(0,0),Size=UDim2.new(1,0,1,-43),BackgroundColor3=C.bg,BackgroundTransparency=.18,BorderSizePixel=0,ScrollBarThickness=3,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y})
 round(output,9);pad(output,9)
 local log=make("TextLabel",output,{Size=UDim2.new(1,-6,0,0),AutomaticSize=Enum.AutomaticSize.Y,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextColor3=C.ink,BackgroundTransparency=1,Font=Enum.Font.Code,TextSize=14,Text=""})
 local cwd="/home";local history={}
 local entry=make("TextBox",body,{Position=UDim2.new(0,0,1,-35),Size=UDim2.new(1,-70,0,35),BackgroundColor3=C.bg,TextColor3=C.ink,PlaceholderColor3=C.muted,TextSize=14,Font=Enum.Font.Code,ClearTextOnFocus=false,Text="",PlaceholderText="help",TextXAlignment=Enum.TextXAlignment.Left,BorderSizePixel=0})
 round(entry,9);pad(entry,8)
 local function line(text)
  log.Text=(log.Text..tostring(text).."\n"):sub(-18000)
  task.defer(function() if output.Parent then output.CanvasPosition=Vector2.new(0,math.max(0,output.AbsoluteCanvasSize.Y-output.AbsoluteWindowSize.Y)) end end)
 end
 local function run()
  local raw=entry.Text;entry.Text=""
  local cmd,args=raw:match("^%s*(%S+)%s*(.-)%s*$")
  if not cmd then return end
  table.insert(history,raw);line("azr:"..cwd.." $ "..raw)
  local a,rest=args:match("^(%S+)%s*(.*)$");local p=pathOf(cwd,a)
  if cmd=="help" then line("help | ls [path] | pwd | cd path | cat file\nmkdir path | touch file | write file text\nrm file | echo text | clear | history | neofetch | open app")
  elseif cmd=="pwd" then line(cwd)
  elseif cmd=="ls" then
   if not fs[p] or not fs[p].dir then line("Directory not found") else
    local names={};for _,v in ipairs(children(p)) do table.insert(names,v.name..(v.dir and "/" or "")) end
    line(#names>0 and table.concat(names,"  ") or "(empty)")
   end
  elseif cmd=="cd" then if fs[p] and fs[p].dir then cwd=p else line("Directory not found") end
  elseif cmd=="cat" then if fs[p] and not fs[p].dir then line(fs[p].data) else line("File not found") end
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
  elseif cmd=="neofetch" then line("AETHER OS 0.1\nAZR Kernel / Luau\nShell: unified glass bar\nDisk: virtual / RAM\nKitty: command interpreter")
  elseif cmd=="open" then if apps[args] then openApp(args) else line("Apps: kitty, files, settings, tasks") end
  else line("Unknown command: "..cmd) end
 end
 button(body,"Run",UDim2.new(1,-64,1,-35),UDim2.fromOffset(64,35),run)
 entry.FocusLost:Connect(function(enter) if enter then run() end end)
 line("AZR Kernel 0.1  ·  Kitty Terminal")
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
 redraw()
end}
for _,id in ipairs({"kitty","files","settings","tasks"}) do
 local b=button(dock,apps[id].short,UDim2.new(),UDim2.new(.24,-4,0,34),function()
  local w=windows[id]
  if w and w.frame.Visible and active==id then minimize(w) else openApp(id) end
 end);b.TextScaled=true;dockButtons[id]=b
end
local popup=nil
local function hidePopup()
 if popup then popup:Destroy();popup=nil end
end
local function showMenu(system)
 hidePopup()
 local p=frame(root,system and UDim2.new(1,-270,0,64) or UDim2.fromOffset(12,64),UDim2.fromOffset(258,system and 234 or 230),C.panel,.04)
 p.ZIndex=110;round(p,16);outline(p);popup=p
 label(p,system and "CONTROL CENTER" or "APPLICATIONS",UDim2.fromOffset(12,7),UDim2.new(1,-24,0,27),13).TextColor3=C.accent
 local options=if system then {
  {"Center desktop",function() setPan(Vector2.zero) end},
  {"Toggle grid",function() grid.Visible=not grid.Visible end},
  {"Window manager",function() openApp("tasks") end},
  {"Exit AETHER OS",function() screen:Destroy() end}
 } else {
  {"Kitty Terminal",function() openApp("kitty") end},
  {"AZR Files",function() openApp("files") end},
  {"System Settings",function() openApp("settings") end},
  {"Window Manager",function() openApp("tasks") end}
 }
 for i,item in ipairs(options) do button(p,item[1],UDim2.fromOffset(10,38+(i-1)*45),UDim2.new(1,-20,0,38),function() hidePopup();item[2]() end) end
 p.BackgroundTransparency=.45
 Tween:Create(p,TweenInfo.new(.18,Enum.EasingStyle.Quad),{BackgroundTransparency=.04}):Play()
end
local menuKind=nil
local function menu(kind)
 if popup and menuKind==kind then hidePopup();menuKind=nil else menuKind=kind;showMenu(kind=="system") end
end
startBtn.Activated:Connect(function() menu("apps") end)
controls.Activated:Connect(function() menu("system") end)
homeBtn.Activated:Connect(function() setPan(Vector2.zero);hidePopup() end)
local elapsed,frames=0,0
watch(Run.RenderStepped,function(dt)
 elapsed+=dt;frames+=1
 if elapsed>=1 then clock.Text=os.date("%H:%M");fpsLabel.Text=math.floor(frames/elapsed+.5).." FPS";elapsed=0;frames=0 end
end)
watch(root:GetPropertyChangedSignal("AbsoluteSize"),function()
 for _,w in pairs(windows) do if w.max then w.frame.Size=UDim2.fromOffset(math.max(240,desktop.AbsoluteSize.X-16),math.max(180,desktop.AbsoluteSize.Y-16)) end end
end)
screen.Destroying:Connect(function()
 for _,w in pairs(windows) do if w.cleanup then w.cleanup() end end
 for _,c in ipairs(connections) do c:Disconnect() end
 table.clear(connections);drag=nil
end)
task.defer(function()
 if screen.Parent then openApp("kitty") end
end)
