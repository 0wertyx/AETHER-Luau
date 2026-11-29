-- Standalone cosmetic gallery for experiences permitted to access these assets.
-- Native-sized meshes, live bind-pose reconstruction, no gameplay modifications.
local AS=game:GetService("AssetService")
local Run=game:GetService("RunService")
local gui=game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
local catalog={
 Rinkaku={meshes={117933271242857,122627311431805,110410381876737,95203210976821},textures={120936962721821,111975064885934},slots={1,1,2,2},kind="kagune"},
 Seraphim={meshes={112388478349946,101993062718322,118001768610371},textures={93388763384369,139512593285820,123029710775444},kind="wing"},
 Astral={meshes={72173636306529,122392467471000,108501447915612},textures={96795876133551,82904280335342,84812853778034},kind="wing"},
 Celestial={meshes={91719470021815,128301832817466,77837394673643},textures={128898274773035,123504209228870,77812877126251},kind="halo"},
 Stellaris={meshes={111373343447205,119251548847198,77671796167696},textures={96475374422825,117005688371411,7440423303140},kind="halo"},
 ["Phoenix"]={meshes={74138024613830,75765317484471,90856920858115},textures={72231602440475,140164769933175,139325802829510},kind="wing"},
 ["Raven"]={meshes={111515422632348,111272723386278,104630685414904},textures={70451933981342,122446247324479,91488565823230},kind="wing"},
 ["Butterfly"]={meshes={95582489521621,133109666128928,134666878128662},textures={123011944757227,91779387235243,75494479885417},kind="wing"},
 ["Crystal Wing"]={meshes={96192866558238,127662974953105,106434860079975},textures={112471931039485,105047508679344,91044943282852},kind="wing"},
 ["Crown"]={meshes={86056850731869,131479326349197,81802360391686},textures={140189849058040,90375983895490,78556682615489},kind="halo"},
 ["Eclipse"]={meshes={108625115850592,133260259020260,74023831300180},textures={126654568208788,116819015769760,122925467579339},kind="halo"},
 ["Orbitals"]={meshes={125661136252203,91226304203372,111031547823674},textures={98043898308709,91853338352686,83836233870065},kind="halo"},
 ["Starfall"]={meshes={118931825114679,133695455969902,127201560892492},textures={105920818057516,76653719795423,134642220671524},kind="halo"},
}
for _,name in ipairs({"AetherRinkakuVisualProbe","AetherRinkakuRigProbe","AetherRinkakuPerfProbe","AetherCosmeticGalleryProbe"}) do
 local old=gui:FindFirstChild(name);if old then old:Destroy() end
end
local screen=Instance.new("ScreenGui");screen.Name="AetherCosmeticGalleryProbe";screen.ResetOnSpawn=false;screen.DisplayOrder=50;screen.Parent=gui
local frame=Instance.new("Frame");frame.Size=UDim2.fromScale(.72,.75);frame.Position=UDim2.fromScale(.14,.125);frame.BackgroundColor3=Color3.fromRGB(22,19,30);frame.Parent=screen
local status=Instance.new("TextLabel");status.Size=UDim2.new(1,-50,0,38);status.BackgroundTransparency=1;status.TextColor3=Color3.new(1,1,1);status.TextSize=16;status.Text="Select model";status.Parent=frame
local view=Instance.new("ViewportFrame");view.Size=UDim2.new(1,-16,1,-192);view.Position=UDim2.fromOffset(8,144);view.BackgroundColor3=Color3.fromRGB(36,31,47);view.Ambient=Color3.fromRGB(160,160,160);view.LightColor=Color3.new(1,1,1);view.LightDirection=Vector3.new(-1,-1,-1);view.Parent=frame
local world=Instance.new("WorldModel");world.Parent=view
local camera=Instance.new("Camera");camera.FieldOfView=40;camera.Parent=view;view.CurrentCamera=camera
local function button(text,x,y,w)
 local q=Instance.new("TextButton");q.Size=UDim2.new(w,-6,0,30);q.Position=UDim2.new(x,3,y,y==1 and -40 or 38)
 q.Text=text;q.TextColor3=Color3.new(1,1,1);q.BackgroundColor3=Color3.fromRGB(72,54,104);q.Parent=frame;return q
end
local close=button("X",.94,0,.06);close.Position=UDim2.new(1,-39,0,4);close.Size=UDim2.fromOffset(34,30)
local rateBtn=button("60 Hz",0,1,.24)
local orbitBtn=button("Orbit: ON",.25,1,.24)
local texBtn=button("Cycle textures",.5,1,.24)
local animateBtn=button("Animate: ON",.75,1,.24)
local rate,orbit,animate=60,true,true
local closed,busy=false,false
local resources,parts,bones={},{},{}
local current=nil
local focus,radius=Vector3.zero,10
local angle,time,accum=0,0,0
local texOffset=0
local texReverse=false
local conn
local function clear()
 world:ClearAllChildren()
 for _,m in ipairs(resources) do pcall(function() m:Destroy() end) end
 table.clear(resources);table.clear(parts);table.clear(bones);current=nil
end
screen.Destroying:Connect(function()
 closed=true;if conn then conn:Disconnect() end
 for _,m in ipairs(resources) do pcall(function() m:Destroy() end) end
 table.clear(resources);table.clear(parts);table.clear(bones)
end)
close.Activated:Connect(function() screen:Destroy() end)
local function applyTextures()
 if not current then return end
 local d=catalog[current]
 for _,r in ipairs(parts) do
  local slot=(( (texReverse and (#d.textures-r.slot) or (r.slot-1)) +texOffset)%#d.textures)+1
  local id=d.textures[slot]
  local ok,err=pcall(function() r.part.TextureID="rbxassetid://"..id end)
  print("[GALLERY] TEXTURE",current,r.part.Name,id,ok and "assigned" or tostring(err))
 end
end
rateBtn.Activated:Connect(function() rate=rate==60 and 30 or rate==30 and 15 or 60;rateBtn.Text=rate.." Hz" end)
orbitBtn.Activated:Connect(function() orbit=not orbit;orbitBtn.Text=orbit and "Orbit: ON" or "Orbit: OFF" end)
texBtn.Activated:Connect(function() if not busy and current then texOffset+=1;if texOffset>=#catalog[current].textures then texOffset=0;texReverse=not texReverse end;applyTextures() end end)
animateBtn.Activated:Connect(function()
 animate=not animate;animateBtn.Text=animate and "Animate: ON" or "Animate: OFF"
 if not animate then for _,r in ipairs(bones) do r.bone.Transform=CFrame.identity end end
end)
local function rig(mesh,part,center,index,kind)
 local ids=mesh:GetBones()
 local data,instances,visiting={},{},{}
 local root,base
 for _,id in ipairs(ids) do
  local cf=mesh:GetBoneCFrame(id)
  local name=mesh:GetBoneName(id)
  data[id]={cf=CFrame.new(cf.Position-center)*cf.Rotation,name=name,parent=mesh:GetBoneParent(id)}
  if name=="FX_Root" then root=id end
  if name:match("_Bone_01$") then base=id end
 end
 local built={}
 local function add(id)
  if instances[id] then return instances[id] end
  assert(not visiting[id],"bone hierarchy cycle");visiting[id]=true
  local d=data[id];local parent=part;local cf=d.cf;local depth=0
  if data[d.parent] and d.parent~=id then
   parent=add(d.parent);cf=data[d.parent].cf:ToObjectSpace(d.cf);depth=data[d.parent].depth+1
  end
  d.depth=depth
  local bone=Instance.new("Bone");bone.Name=d.name;bone.CFrame=cf;bone.Parent=parent;instances[id]=bone;visiting[id]=nil
  if depth>0 then table.insert(built,{bone=bone,name=d.name,depth=depth,phase=index*.9+depth*.55}) end
  return bone
 end
 for _,id in ipairs(ids) do add(id) end
 local originId=kind=="kagune" and (base or root) or root
 if not originId then
  for _,id in ipairs(ids) do if data[id].depth==0 then originId=id;break end end
 end
 assert(originId,"missing mesh root")
 return built,data[originId].cf.Position,#ids
end
local function cameraPose()
 camera.CFrame=CFrame.lookAt(focus+Vector3.new(math.sin(angle)*radius,radius*.18,math.cos(angle)*radius),focus)
end
local function loadModel(name)
 if busy or closed then return end
 busy=true;clear();current=name;texOffset=0;texReverse=false;time=0;accum=0
 local d=catalog[name];local totalBones,totalFaces=0,0
 local start=os.clock()
 local model=Instance.new("Model");model.Name=name;model.Parent=world
 for i,id in ipairs(d.meshes) do
  if closed then break end
  status.Text=name.." | loading "..i.."/"..#d.meshes
  local mesh,part
  local ok,err=pcall(function()
   mesh=AS:CreateEditableMeshAsync(Content.fromAssetId(id),{FixedSize=true})
   assert(mesh,"EditableMesh memory budget exhausted")
   assert(not closed,"closed")
   part=AS:CreateMeshPartAsync(Content.fromObject(mesh),{CollisionFidelity=Enum.CollisionFidelity.Box})
   assert(part and not closed,"mesh part unavailable or closed")
   part.Name="Mesh_"..i;part.Anchored=true;part.CanCollide=false;part.CanTouch=false;part.CanQuery=false
   part.Size=mesh:GetSize()
   local built,base,count=rig(mesh,part,mesh:GetCenter(),i,d.kind)
   local anchor=Vector3.zero
   if d.kind=="kagune" then anchor=Vector3.new((i%2==0 and 1 or -1)*.12,i<=2 and .08 or -.08,0) end
   part.CFrame=CFrame.new(anchor-base);part.Color=Color3.new(1,1,1)
   local faces=#mesh:GetFaces()
   part.Parent=model
   table.insert(resources,mesh);table.insert(parts,{part=part,slot=d.slots and d.slots[i] or i})
   for _,r in ipairs(built) do table.insert(bones,r) end
   totalBones+=count;totalFaces+=faces
   print("[GALLERY] OK",name,id,"bones",count,"faces",faces,"origin",base)
  end)
  if not ok then
   if part then part:Destroy() end;if mesh then mesh:Destroy() end
   warn("[GALLERY] FAIL",name,id,tostring(err))
  end
 end
 if closed then return end
 applyTextures()
 if #parts>0 then local cf,size=model:GetBoundingBox();focus=cf.Position;radius=math.max(5,size.Magnitude*1.3);cameraPose() end
 print(("[GALLERY] DONE %s %d/%d | bones=%d | triangles=%d | %.2fs"):format(name,#parts,#d.meshes,totalBones,totalFaces,os.clock()-start))
 status.Text=("%s | %d/%d meshes | %d bones"):format(name,#parts,#d.meshes,totalBones)
 busy=false
end
local names={"Rinkaku","Seraphim","Astral","Phoenix","Raven","Butterfly","Crystal Wing","Celestial","Stellaris","Crown","Eclipse","Orbitals","Starfall"}
for i,name in ipairs(names) do
 local row=math.floor((i-1)/5)
 local btn=button(name,((i-1)%5)/5,0,1/5)
 btn.Position=UDim2.new(((i-1)%5)/5,3,0,38+row*34)
 btn.TextScaled=true
 btn.Activated:Connect(function() loadModel(name) end)
end
local frames,elapsed=0,0
conn=Run.RenderStepped:Connect(function(dt)
 if busy or not current then return end
 time+=dt;accum+=dt;elapsed+=dt;frames+=1
 if orbit then angle+=dt*.3;cameraPose() end
 if animate and accum>=1/rate then
  accum=accum%(1/rate)
  local kind=catalog[current].kind
  for _,r in ipairs(bones) do
   local x,y,z=0,0,0
   if kind=="kagune" then x=math.sin(time*2-r.phase)*.14;y=math.cos(time*1.7-r.phase)*.1
   elseif kind=="wing" then local side=r.name:lower():find("left",1,true) and -1 or 1;y=side*math.sin(time*2)*.10;z=side*math.sin(time*2)*.07
   else y=math.sin(time*.9+r.depth*.3)*.22 end
   r.bone.Transform=CFrame.Angles(x,y,z)
  end
 end
 if elapsed>=2 then
  status.Text=("%s | %d/%d meshes | %d moving bones | %.0f FPS"):format(current,#parts,#catalog[current].meshes,#bones,frames/elapsed)
  elapsed=0;frames=0
 end
end)
loadModel("Rinkaku")
