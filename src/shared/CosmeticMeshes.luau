-- Cosmetic-only mesh renderer using Roblox's public EditableMesh API.
local AS=game:GetService("AssetService")
local M={}
M.assets={
 Kagune={meshes={117933271242857,122627311431805,110410381876737,95203210976821},textures={120936962721821,111975064885934},slots={1,1,2,2},kind="kagune"},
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
 ["Aether Crown"]={meshes={118796472079962},textures={75020033092506},kind="halo"},
 ["Binary"]={meshes={130966243908099},textures={75020033092506},kind="halo"},
 ["Classic Ring"]={meshes={139154370204514},textures={75020033092506},kind="halo"},
 ["Cluster Halo"]={meshes={78431255757727},textures={86203440571221},kind="halo"},
 ["Comet"]={meshes={134458890026615},textures={77635458723939},kind="halo"},
 ["Cosmic"]={meshes={115693184243201},textures={86203440571221},kind="halo"},
 ["Double Diamond"]={meshes={99225929902162},textures={75020033092506},kind="halo"},
 ["Fallen Fragments"]={meshes={103625728312236},textures={107732817290356},kind="halo"},
 ["Hexagon"]={meshes={90516057382091},textures={77635458723939},kind="halo"},
 ["Lunar"]={meshes={112825241648776},textures={107732817290356},kind="halo"},
 ["Octagon"]={meshes={122862754705455},textures={86203440571221},kind="halo"},
 ["Prism"]={meshes={106288317518306},textures={8744069046899},kind="halo"},
 ["Ring"]={meshes={73852746848815},textures={107732817290356},kind="halo"},
 ["Spiral"]={meshes={123105999068410},textures={77635458723939},kind="halo"},
 ["Star"]={meshes={110290319937125},textures={107732817290356},kind="halo"},
 ["Void"]={meshes={91773872454573},textures={77635458723939},kind="halo"},
 ["Blade"]={meshes={114822593247344},textures={125318390250507},kind="wing"},
 ["Burnt Fallen"]={meshes={96309452433546},textures={100496372471015},kind="wing"},
 ["Celestial Wing"]={meshes={139176954415026},textures={75259485559188},kind="wing"},
 ["Frost"]={meshes={91398806280571},textures={120564907283562},kind="wing"},
 ["Knife Wing"]={meshes={122209835669345},textures={87804578037697},kind="wing"},
 ["Petal"]={meshes={128517887791139},textures={90087214489414},kind="wing"},
 ["Royal"]={meshes={116254711647199},textures={121574126055093},kind="wing"},
 ["Star Wings"]={meshes={128754454914368},textures={130094650764342},kind="wing"},
}
local widths={Kagune=6.5,Seraphim=7.5,Astral=7.5,Phoenix=7.5,Raven=7.5,Butterfly=7.5,["Crystal Wing"]=7.5,Celestial=2.5,Stellaris=2.7,Crown=2.5,Eclipse=2.7,Orbitals=2.7,Starfall=2.7}
for name,def in pairs(M.assets) do
 def.name=if name=="Kagune" then "Rinkaku" elseif name=="Celestial Wing" then "Celestial" else name
 def.width=widths[name] or (if def.kind=="wing" then 7.5 else 2.7)
 def.yaw=if def.kind=="halo" then 0 else 180
end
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

local cache={}
local function discard(e)
 if e.model then e.model:Destroy();e.model=nil end
 for _,m in ipairs(e.meshes) do pcall(function() m:Destroy() end) end
 table.clear(e.meshes)
end
local function trim(keep)
 local idle={}
 for def,e in pairs(cache) do
  if def~=keep and not e.loading and e.refs==0 and e.model then
   table.insert(idle,{def=def,e=e})
  end
 end
 table.sort(idle,function(a,b) return a.e.touched<b.e.touched end)
 while #idle>2 do
  local oldest=table.remove(idle,1)
  discard(oldest.e);cache[oldest.def]=nil
 end
end
local function request(def)
 local e=cache[def]
 if e then e.touched=os.clock();return e end
 e={loading=true,refs=0,touched=os.clock(),meshes={}}
 cache[def]=e
 trim(def)
 task.spawn(function()
  local model=Instance.new("Model")
  model.Name=def.name
  local ok,err=pcall(function()
   for i,id in ipairs(def.meshes) do
    local mesh=AS:CreateEditableMeshAsync(Content.fromAssetId(id),{FixedSize=true})
    assert(mesh,"EditableMesh memory budget exhausted")
    table.insert(e.meshes,mesh)
    local part=AS:CreateMeshPartAsync(Content.fromObject(mesh),{CollisionFidelity=Enum.CollisionFidelity.Box})
    assert(part,"MeshPart unavailable")
    part.Parent=model
    part.Name="Mesh_"..i;part.Anchored=true;part.CanCollide=false;part.CanTouch=false;part.CanQuery=false
    part.Massless=true;part.CastShadow=false
    part:SetAttribute("AetherEmissive",false)
    part.Size=mesh:GetSize()
    local _,base=rig(mesh,part,mesh:GetCenter(),i,def.kind)
    local anchor=Vector3.zero
    if def.kind=="kagune" then anchor=Vector3.new((i%2==0 and 1 or -1)*.12,i<=2 and .08 or -.08,0) end
    part.CFrame=CFrame.new(anchor-base)
    part.Color=Color3.new(1,1,1)
    part.TextureID="rbxassetid://"..tostring(def.textures[def.slots and def.slots[i] or i])
   end
   model.WorldPivot=CFrame.identity
  end)
  if ok then e.model=model
   print("[AETHER MESH] READY",def.name,#def.meshes)
  else
   model:Destroy();discard(e);e.error=tostring(err)
   warn("[AETHER MESH] FAIL",def.name,e.error)
  end
  e.loading=false;e.touched=os.clock()
  trim(def)
 end)
 return e
end
function M.template(style,kind)
 local def=M.assets[if kind=="wing" and style=="Celestial" then "Celestial Wing" else style]
 if not def or (kind=="halo")~=(def.kind=="halo") then return nil,nil,nil end
 local e=request(def)
 return def,e.model,if e.error then "Mesh unavailable: "..def.name elseif e.loading then "Loading "..def.name.."..." else nil
end
function M.clone(template,def,parent)
 local e=cache[def]
 if not e or e.model~=template or not template then return nil end
 local model=template:Clone()
 local parts,bones={},{}
 for _,o in model:GetDescendants() do
  if o:IsA("BasePart") then table.insert(parts,o)
  elseif o:IsA("Bone") and o.Parent and o.Parent:IsA("Bone") then
   local name=o.Name
   local _,seg=name:match("Tendril_(%d+)_Bone_(%d+)")
   local tail=tonumber(name:match("Tendril_(%d+)")) or 1
   local side=if name:lower():find("left",1,true) then -1 elseif name:lower():find("right",1,true) then 1 else 0
   local depth=0;local p=o
   while p:IsA("Bone") do depth+=1;p=p.Parent end
   table.insert(bones,{bone=o,seg=tonumber(seg) or depth,tail=tail,side=side,depth=depth,ring=tonumber(name:match("Ring_(%d+)"))})
  end
 end
 if #parts==0 then model:Destroy();return nil end
 local _,size=model:GetBoundingBox()
 e.refs+=1
 local released=false
 local function release()
  if released then return end
  released=true;e.refs=math.max(0,e.refs-1);e.touched=os.clock()
  task.defer(function() trim(nil) end)
 end
 model.Destroying:Connect(release)
 model.Name="AetherMesh_"..def.name
 model.Parent=parent
 return {model=model,def=def,parts=parts,bones=bones,scale0=model:GetScale(),width0=math.max(.001,size.X),
  release=release,lastScale=nil,lastPose=nil}
end
function M.step(record,char,body,head,s,time,walk)
 local def=record.def
 local model=record.model
 if not model.Parent then return end
 local halo=def.kind=="halo"
 local bodyScale=math.clamp(body.Size.X/2,.65,1.5)
 local factor=if halo then (s.haloRadius or 88)/88 else (s.wingSpan or 100)/100*bodyScale
 local scale=math.clamp(def.width/record.width0*factor,.05,20)
 if not record.lastScale or math.abs(record.lastScale-scale)>.0001 then
  model:ScaleTo(record.scale0*scale);record.lastScale=scale;record.lastTarget=nil
 end
 local still=s.reduce==true
 local phase=if still then 0 else time
 local target
 if halo then
  local y=math.max(head.Size.Y*.5+.35,(s.haloHeight or 105)/100)
  -- Drive visible model motion even when the imported mesh has no movable bones.
  -- Accumulate angle rather than multiplying absolute clock time by the slider.
  local clock=os.clock()
  local dt=math.clamp(clock-(record.haloClock or clock),0,.1)
  record.haloClock=clock
  local speed=math.max(0,(s.haloSpin or 75)/75)
  if not still then record.haloPhase=((record.haloPhase or 0)+dt*speed*.95)%(math.pi*2) end
  local a=if still then 0 else (record.haloPhase or 0)
  local orbital=def.name=="Stellaris" or def.name=="Orbitals" or def.name=="Eclipse" or def.name=="Cosmic" or def.name=="Cluster Halo" or def.name=="Fallen Fragments"
  local tilt=if orbital then .12 else .055
  local bob=if still then 0 else math.sin(a*2)*.055
  target=head.CFrame*CFrame.new(0,y+bob,0)
   *CFrame.Angles(math.sin(a)*tilt,a,math.cos(a)*tilt)
 elseif def.kind=="kagune" then
  local lower=char:FindFirstChild("LowerTorso") or body
  local y=if lower==body then -body.Size.Y*.36 else 0
  target=lower.CFrame*CFrame.new(0,y,lower.Size.Z*.5-.12)
 else
  target=body.CFrame*CFrame.new(0,body.Size.Y*.12,body.Size.Z*.5+.04)
 end
 target=target*CFrame.Angles(0,math.rad(def.yaw),0)
 if target~=record.lastTarget then model:PivotTo(target);record.lastTarget=target end
 local hz=60
 local now=os.clock()
 local changed=record.still~=still
 if not changed and (still or (record.lastPose and now-record.lastPose<1/hz)) then return end
 record.still=still
 if changed or not record.lastPose then record.lastPose=now
 else record.lastPose=now-((now-record.lastPose)%(1/hz)) end
 local speed=if halo then (s.haloSpin or 75)/75 else (s.wingBeat or 90)/90
 local motion=(s.sketchMotion or 70)/70
 local move=if s.wingWalk==false then 0 else walk
 for _,r in ipairs(record.bones) do
  local tf=CFrame.identity
  if not still then
   if def.kind=="kagune" then
    local q=phase*2.2*speed+r.tail*1.37-r.seg*.58
    local amp=(.055+r.seg*.012)*(1+move*.45)*motion
    tf=CFrame.Angles(math.sin(q)*amp,math.cos(q*.81+r.tail)*amp*.72,math.sin(q*.63)*amp*.38)
   elseif halo then
    -- Secondary skeletal motion; the main rotation is handled by the model pivot.
    local index=r.ring or r.depth
    local a=record.haloPhase or 0
    local q=a+index*1.35
    local orbital=def.name=="Stellaris" or def.name=="Orbitals" or def.name=="Eclipse" or def.name=="Cosmic" or def.name=="Cluster Halo" or def.name=="Fallen Fragments"
    if orbital then
     tf=CFrame.Angles(math.sin(q)*.16,math.sin(q*.9)*.12,math.cos(q)*.12)
    else
     tf=CFrame.Angles(math.sin(q)*.025,math.sin(q)*.09,0)
    end
   elseif r.side~=0 then
    local q=phase*2*speed-(r.depth-1)*.34
    local amp=(if r.depth>2 then .035 else .14)*motion
    local sweep=if r.depth>2 then 0 else math.rad(s.wingSweep or 24)*.25
    tf=CFrame.Angles(math.sin(q+.4)*amp*.35,r.side*(math.sin(q)*amp+sweep),r.side*math.sin(q*.8)*amp*.4)
   end
  end
  r.bone.Transform=tf
 end
end
return M