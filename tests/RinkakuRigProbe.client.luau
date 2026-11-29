-- Standalone cosmetic preview using the public Roblox mesh APIs.
-- Use as a LocalScript in an experience permitted to access these assets.
local AS = game:GetService("AssetService")
local Run = game:GetService("RunService")
local Players = game:GetService("Players")
local gui = Players.LocalPlayer:WaitForChild("PlayerGui")
local old = gui:FindFirstChild("AetherRinkakuRigProbe")
if old then old:Destroy() end
local screen = Instance.new("ScreenGui")
screen.Name = "AetherRinkakuRigProbe"
screen.ResetOnSpawn = false
screen.DisplayOrder = 50
screen.Parent = gui
local frame = Instance.new("Frame")
frame.Size = UDim2.fromScale(.56,.65)
frame.Position = UDim2.fromScale(.22,.17)
frame.BackgroundColor3 = Color3.fromRGB(22,19,30)
frame.Parent = screen
local view = Instance.new("ViewportFrame")
view.Size = UDim2.new(1,-16,1,-85)
view.Position = UDim2.fromOffset(8,42)
view.BackgroundColor3 = Color3.fromRGB(36,31,47)
view.Ambient = Color3.fromRGB(160,160,160)
view.LightColor = Color3.new(1,1,1)
view.LightDirection = Vector3.new(-1,-1,-1)
view.Parent = frame
local world = Instance.new("WorldModel")
world.Parent = view
local camera = Instance.new("Camera")
camera.FieldOfView = 40
camera.Parent = view
view.CurrentCamera = camera
local status = Instance.new("TextLabel")
status.Size = UDim2.new(1,-55,0,40)
status.Position = UDim2.fromOffset(8,0)
status.BackgroundTransparency = 1
status.TextColor3 = Color3.new(1,1,1)
status.TextSize = 16
status.Text = "Rinkaku | baseline FPS"
status.Parent = frame
local function button(text,x,w,y)
 local b = Instance.new("TextButton")
 b.Size = UDim2.new(0,w,0,30)
 b.Position = UDim2.new(0,x,y, y==1 and -38 or 5)
 b.Text = text
 b.TextColor3 = Color3.new(1,1,1)
 b.BackgroundColor3 = Color3.fromRGB(72,54,104)
 b.Parent = frame
 return b
end
local close = button("X",0,36,0)
close.Position = UDim2.new(1,-41,0,5)
close.Activated:Connect(function() screen:Destroy() end)
local texBtn = button("Swap textures",8,110,1)
local animBtn = button("Animate: ON",125,105,1)
local orbitBtn = button("Orbit: ON",237,90,1)
local meshes,parts,bones = {},{},{}
local conn
local closed = false
screen.Destroying:Connect(function()
 closed = true
 if conn then conn:Disconnect() end
 for _,m in ipairs(meshes) do pcall(function() m:Destroy() end) end
end)
local function sample(seconds)
 local elapsed,n = 0,0
 while elapsed < seconds and not closed do
  elapsed += Run.RenderStepped:Wait()
  n += 1
 end
 return n/math.max(elapsed,.001)
end
local baseline = sample(3)
if closed then return end
print(("[RINKAKU RIG] BASELINE %.1f FPS"):format(baseline))
-- Bounds read from the original GLB. Importer ordering/axis conversion is not guaranteed.
local specs = {
 {117933271242857,Vector3.new(-2.489358,-.200614,-.065960),Vector3.new(.034695,3.302742,1.835858),1},
 {122627311431805,Vector3.new(-.071444,-.178618,-.053050),Vector3.new(2.567915,3.414999,2.109278),1},
 {110410381876737,Vector3.new(-3.253316,-1.012402,-.015339),Vector3.new(-.022983,1.143190,2.165137),2},
 {95203210976821,Vector3.new(.010226,-1.191452,-.013461),Vector3.new(3.203036,.802129,2.355151),2},
}
local textures = {120936962721821,111975064885934}
local swapped = false
local animate,orbit = true,true
local function applyTexture(p,index)
 local slot = swapped and (3-index) or index
 local ok,err = pcall(function()
  p.TextureID = "rbxassetid://"..tostring(textures[slot])
 end)
 print("[RINKAKU RIG] TEXTURE_ASSIGN",p.Name,textures[slot],ok and "OK (appearance unverified)" or tostring(err))
end
texBtn.Activated:Connect(function()
 swapped = not swapped
 for _,r in ipairs(parts) do applyTexture(r.part,r.texture) end
end)
animBtn.Activated:Connect(function()
 animate = not animate
 animBtn.Text = animate and "Animate: ON" or "Animate: OFF"
end)
orbitBtn.Activated:Connect(function()
 orbit = not orbit
 orbitBtn.Text = orbit and "Orbit: ON" or "Orbit: OFF"
end)
-- Reconstruct live Bone instances from absolute mesh-space bind poses.
local function buildRig(mesh,part,scale,center,index)
 local ids=mesh:GetBones()
 local data,instances,visiting,ordered={},{},{},{}
 for _,id in ipairs(ids) do
  local raw=mesh:GetBoneCFrame(id)
  data[id]={name=mesh:GetBoneName(id),parent=mesh:GetBoneParent(id),
   cf=CFrame.new((raw.Position-center)*scale)*raw.Rotation}
 end
 local function add(id)
  if instances[id] then return instances[id] end
  assert(not visiting[id],"cycle in bone hierarchy")
  visiting[id]=true
  local d=data[id]
  local parent=part
  local cf=d.cf
  local depth=0
  if data[d.parent] and d.parent~=id then
   parent=add(d.parent)
   cf=data[d.parent].cf:ToObjectSpace(d.cf)
   depth=(data[d.parent].depth or 0)+1
  end
  d.depth=depth
  local bone=Instance.new("Bone")
  bone.Name=d.name
  bone.CFrame=cf
  bone.Transform=CFrame.identity
  bone.Parent=parent
  instances[id]=bone
  visiting[id]=nil
  table.insert(ordered,{bone=bone,phase=index*.9+depth*.55,depth=depth})
  print("[RINKAKU RIG] BONE",index,d.name,"depth",depth,"bind",d.cf.Position)
  return bone
 end
 for _,id in ipairs(ids) do add(id) end
 -- Prefer first segment following the common root, not the shared scene root.
 local base,baseDepth
 for _,id in ipairs(ids) do
  local d=data[id]
  if d.depth>0 and (not baseDepth or d.depth<baseDepth) then
   base=d.cf.Position;baseDepth=d.depth
  end
 end
 if not base then
  local first=ids[1]
  base=first and data[first].cf.Position or Vector3.zero
 end
 return ordered,base
end
local start = os.clock()
for i,s in ipairs(specs) do
 if closed then return end
 status.Text = ("Loading mesh %d/4"):format(i)
 local mesh,part
 local ok,err = pcall(function()
  mesh = AS:CreateEditableMeshAsync(Content.fromAssetId(s[1]),{FixedSize=true})
  assert(mesh,"EditableMesh memory budget exhausted")
  if closed then error("closed") end
  local boneOK,ids = pcall(function() return mesh:GetBones() end)
  local uvOK,uvs = pcall(function() return mesh:GetUVs() end)
  print("[RINKAKU RIG] DATA",i,"vertices",#mesh:GetVertices(),"faces",#mesh:GetFaces(),
   "meshBones",boneOK and #ids or tostring(ids),"UVs",uvOK and #uvs or tostring(uvs))
  part = AS:CreateMeshPartAsync(Content.fromObject(mesh),{CollisionFidelity=Enum.CollisionFidelity.Box})
  assert(part,"CreateMeshPartAsync returned nil")
  if closed then error("closed") end
  part.Name = "Tendril_"..i
  part.Anchored = true
  part.CanCollide = false
  part.CanTouch = false
  part.CanQuery = false
  local meshSize=mesh:GetSize()
  local center=mesh:GetCenter()
  local scale=(s[3]-s[2]).Magnitude/math.max(meshSize.Magnitude,.001)
  part.Size=meshSize*scale
  print("[RINKAKU RIG] BOUNDS",i,"center",center,"meshSize",meshSize,"scale",scale)
  part.CFrame=CFrame.identity
  part.Color = Color3.new(1,1,1)
  applyTexture(part,s[4])
  part.Parent = world
  local rig,base=buildRig(mesh,part,scale,center,i)
  local n=#rig
  local anchor=Vector3.new((i%2==0 and 1 or -1)*.12,(i<=2 and .08 or -.08),0)
  part.CFrame=CFrame.new(anchor-base)
  for _,r in ipairs(rig) do table.insert(bones,r) end
  print("[RINKAKU RIG] ALIGN",i,"base",base,"anchor",anchor)
  table.insert(meshes,mesh)
  table.insert(parts,{part=part,texture=s[4]})
  print("[RINKAKU RIG] RENDER_OK",i,"BoneInstances",n,"size",part.Size)
 end)
 if not ok then
  if part then part:Destroy() end
  if mesh then mesh:Destroy() end
  warn("[RINKAKU RIG] FAIL",i,tostring(err))
 end
end
if closed then return end
print(("[RINKAKU RIG] CREATED %d/4 in %.2fs; boneInstances=%d"):format(#parts,os.clock()-start,#bones))
local model = Instance.new("Model")
model.Parent = world
for _,r in ipairs(parts) do r.part.Parent = model end
local focus = Vector3.new(0,1,1)
local radius = 11
if #parts>0 then
 local cf,size = model:GetBoundingBox()
 focus = cf.Position
 radius = math.max(size.Magnitude*1.25,6)
end
local time,angle = 0,.25
conn = Run.RenderStepped:Connect(function(dt)
 time += dt
 if orbit then angle += dt*.3 end
 camera.CFrame = CFrame.lookAt(focus+Vector3.new(math.sin(angle)*radius,radius*.17,math.cos(angle)*radius),focus)
 for _,r in ipairs(bones) do
  local active=animate and r.depth>0
  r.bone.Transform = active and CFrame.Angles(math.sin(time*2-r.phase)*.14,math.cos(time*1.7-r.phase)*.10,0) or CFrame.identity
 end
end)
status.Text = ("Rinkaku | %d/4 meshes | %d bones"):format(#parts,#bones)
local fps = sample(5)
if closed then return end
print(("[RINKAKU RIG] FPS baseline=%.1f preview=%.1f delta=%+.1f"):format(baseline,fps,fps-baseline))
status.Text = ("%d/4 meshes | %d bones | %.0f FPS"):format(#parts,#bones,fps)
if #bones==0 then warn("[RINKAKU RIG] NO_BONE_INSTANCES: deformation not verified") end
print("[RINKAKU RIG] DONE: inspect rest pose and toggle Animate to confirm actual skin deformation")
