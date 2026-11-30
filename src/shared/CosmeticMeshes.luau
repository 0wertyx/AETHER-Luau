-- Cosmetic-only mesh renderer using Roblox's public EditableMesh API.
local AS=game:GetService("AssetService")
local M={}
M.assets={
 ["Kagune"]={meshes={129868657734746,75312110065806,131450973705030,133941915386209},textures={99178896150366},emission=122110082826653,kind="kagune",authored=true,allowStatic=true,offsets={{-1.8973,-0.70398,-0.57608},{1.83113,-1.11727,-0.62826},{-1.88025,1.3866,-0.60255},{2.01819,1.14889,-0.3867}}},
 ["Kagune Mukade"]={meshes={86330851260493,76457628199305,125610582987625,112796793334105,122838038110048,115687350495526},textures={129144329469814},emission=79878907708992,kind="kagune",authored=true,allowStatic=true,offsets={{1.60838,-0.88185,-0.57467},{2.48068,1.28112,-0.94678},{-2.33476,1.81139,-0.70942},{1.7771,-0.51626,-0.57719},{-1.77955,-0.50709,-0.57719},{-1.60828,-0.87532,-0.57467}}},
 ["Kagune Post Dragon"]={meshes={116513688483733,106313838703646,101138186033999,131916874378411,112904307696792,108476798178941,115219764860333,82496376851229,89981237605139,81963437471406,86233726507018,126449651037019,72115583579685,100941479829663,91363262777037},textures={110123455447272},emission=103911465238070,kind="kagune",authored=true,allowStatic=true,offsets={{3.475,0.27,-0.28125},{2.9425,1.06821,-1.39895},{2.64,0.91,0.5144},{3.14651,2.28414,-1.04589},{2.66805,0.05864,-1.72894},{1.86617,-0.68535,-1.5288},{1.02,3.21,-1.0524},{-2.64,0.91,0.5144},{-3.475,0.27,-0.28125},{-3.14651,2.28414,-1.04589},{-2.9425,1.06821,-1.39895},{-2.66805,0.05864,-1.72894},{-1.86617,-0.68535,-1.5288},{-1.02,3.21,-1.0524},{0,0.71456,0.47082}}},
 ["Kagune Mask"]={meshes={81720617833816},textures={123438492266533},emission=107518152744503,kind="mask",authored=true,allowStatic=true,offsets={{-0.25677,0.37513,0.80407}}},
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
 ["Manji (卍)"]={meshes={92756541603414},textures={92436101209399},kind="halo",allowStatic=true,tint=true},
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
    if def.authored then
     part:SetAttribute("AetherOpaqueCosmetic",true)
     part.Transparency=0;part.LocalTransparencyModifier=0
     pcall(function() part.DoubleSided=true end)
    end
    part.Size=mesh:GetSize()
    local base=Vector3.zero
    if not def.allowStatic or #mesh:GetBones()>0 then
     local _,origin=rig(mesh,part,mesh:GetCenter(),i,def.kind)
     base=origin
    end
    local anchor=Vector3.zero
    if def.kind=="kagune" then anchor=Vector3.new((i%2==0 and 1 or -1)*.12,i<=2 and .08 or -.08,0) end
    if def.offsets then
     local v=def.offsets[i];part.CFrame=CFrame.new(v[1],v[2],v[3])
    else part.CFrame=CFrame.new(anchor-base) end
    part.Color=Color3.new(1,1,1)
    local tex=def.textures[if def.slots then def.slots[i] elseif def.authored then 1 else i]
    part.TextureID=if def.tint then "" else "rbxassetid://"..tostring(tex)
    if def.authored and def.emission then
     local appearance=Instance.new("SurfaceAppearance")
     local ok=pcall(function()
      appearance.AlphaMode=Enum.AlphaMode.Overlay
      appearance.ColorMap="rbxassetid://"..tostring(tex)
      appearance.EmissiveMaskContent=Content.fromAssetId(def.emission)
      appearance.EmissiveStrength=.55
      appearance.Parent=part
     end)
     if not ok then appearance:Destroy() end
    end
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
function M.template(style,kind,stage)
 if kind=="wing" and style=="Kagune" then
  if stage=="Half Kakuja" then style="Kagune Mukade"
  elseif stage=="Post Dragon" then style="Kagune Post Dragon" end
 end
 local def=M.assets[if kind=="wing" and style=="Celestial" then "Celestial Wing" else style]
 if not def or not (def.kind==kind or (kind=="wing" and def.kind=="kagune")) then return nil,nil,nil end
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
   local side=0
   local depth=0;local p=o
   while p and p:IsA("Bone") do
    depth+=1
    if side==0 then
     local lower=p.Name:lower()
     if lower:find("left",1,true) or lower:match("^l_") then side=-1
     elseif lower:find("right",1,true) or lower:match("^r_") then side=1 end
    end
    p=p.Parent
   end
   if side==0 and def.kind=="wing" then
    local pos=model:GetPivot():PointToObjectSpace(o.WorldPosition)
    if math.abs(pos.X)>.04 then side=if pos.X<0 then -1 else 1 end
   end
   local group=tail
   if def.kind=="kagune" then
    local owner=o:FindFirstAncestorWhichIsA("BasePart")
    if owner then
     group=tonumber(owner.Name:match("^Mesh_(%d+)$")) or tail
     if side==0 then side=if model:GetPivot():PointToObjectSpace(owner.Position).X<0 then -1 else 1 end
    end
   end
   table.insert(bones,{bone=o,seg=tonumber(seg) or depth,tail=tail,group=group,side=side,depth=depth,ring=tonumber(name:match("Ring_(%d+)")) or tonumber(name:match("(%d+)$"))})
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
-- Each profile is a cosmetic idle/movement cycle, evaluated only for active bones.
-- Frequency, yaw amplitude, roll amplitude, pitch amplitude, feather lag.
local wingMotion={
 Seraphim={1.65,.24,.09,.09,.42},
 Astral={1.05,.12,.055,.045,.19},
 Phoenix={2.15,.30,.13,.12,.32},
 Raven={1.35,.27,.15,.095,.48},
 Butterfly={4.10,.52,.045,.06,.20},
 ["Crystal Wing"]={.85,.10,.065,.04,.16},
 Blade={1.10,.16,.07,.055,.16},
 ["Burnt Fallen"]={.95,.22,.12,.10,.55},
 Celestial={1.35,.21,.10,.08,.38},
 Frost={.95,.13,.07,.045,.18},
 ["Knife Wing"]={1.20,.15,.075,.045,.15},
 Petal={2.05,.30,.08,.12,.50},
 Royal={1.20,.22,.10,.07,.35},
 ["Star Wings"]={1.50,.18,.14,.09,.25},
}
-- Spin, precession, hover amplitude, skeletal articulation.
local haloMotion={
 Ring={.75,.025,.045,.018},["Classic Ring"]={.65,.018,.035,.012},
 Binary={.82,.07,.05,.08},Crown={.52,.035,.04,.025},
 ["Aether Crown"]={.45,.035,.05,.03},Spiral={1.05,.10,.065,.12},
 Starfall={.90,.10,.085,.14},Lunar={.58,.18,.055,.08},
 Orbitals={.70,.21,.07,.19},Prism={.84,.14,.07,.12},
 Eclipse={.58,.17,.06,.12},Comet={1.12,.12,.085,.13},
 Hexagon={.72,.05,.045,.04},Octagon={.68,.05,.045,.04},
 Star={.85,.10,.06,.08},["Double Diamond"]={.90,.13,.06,.11},
 Void={.42,.12,.065,.09},Celestial={.58,.08,.06,.07},
 Stellaris={.84,.23,.075,.20},Cosmic={.72,.21,.08,.17},
 ["Cluster Halo"]={.65,.12,.08,.14},["Fallen Fragments"]={.48,.19,.09,.18},
 ["Manji (卍)"]={.65,.035,.045,0},
}
-- Local RC particles, energy trails and pulse on the animated tips.
local function rcColor(value,fallback)
 local n=tonumber((tostring(value or fallback):gsub("#","")),16) or tonumber(fallback,16)
 return Color3.fromRGB(math.floor(n/65536)%256,math.floor(n/256)%256,n%256)
end
-- Stylized local forms; no combat, hitboxes, or character physics.
local stages={Rinkaku=1,["Half Kakuja"]=2,["Post Dragon"]=4}
local function formPart(folder,name,glow)
 local p=Instance.new("Part");p.Name=name;p.Shape=Enum.PartType.Ball
 p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=false
 p.Material=if glow then Enum.Material.Neon else Enum.Material.SmoothPlastic
 p.Transparency=1;p.Size=Vector3.new(.08,.08,.08);p.Parent=folder
 return p
end
local function releaseGesture(f)
 if not f.joints then return end
 for _,j in ipairs(f.joints) do
  if j.motor.Parent and j.motor.C0==j.last then j.motor.C0=j.base end
 end
 f.joints=nil
end
local function beginForm(record,stage,now,animate,char)
 local old=record.form
 if old then releaseGesture(old);old.folder:Destroy() end
 local f={stage=stage,start=now,animate=animate,plates={},cells={},tips={},reveal=0}
 local folder=Instance.new("Folder");folder.Name="AetherKaguneForm";folder.Parent=record.model;f.folder=folder
 record.form=f
 if not record.formCleanup then
  record.formCleanup=record.model.Destroying:Connect(function()
   if record.form then releaseGesture(record.form) end
  end)
 end
 if stage>1 and not record.def.authored then
  local count=if stage==2 then 6 elseif stage==3 then 12 else 18
  for i=1,count do
   local shell=formPart(folder,"KakujaScale_"..i,false)
   local vein=formPart(folder,"RCVein_"..i,true)
   f.plates[i]={shell=shell,vein=vein}
  end
 end
 if animate then
  for i=1,32 do
   local p=formPart(folder,"RCCondensation_"..i,i%4~=0)
   p.Shape=Enum.PartType.Block;f.cells[i]=p
  end
  local deepest={}
  for _,r in ipairs(record.bones) do
   local part=r.bone:FindFirstAncestorWhichIsA("BasePart")
   if part and (not deepest[part] or r.depth>deepest[part].depth) then deepest[part]=r end
  end
  for _,part in ipairs(record.parts) do
   local r=deepest[part]
   if r then table.insert(f.tips,r.bone) end
  end
  f.joints={}
  for _,m in char:GetDescendants() do
   if m:IsA("Motor6D") then
    local n=m.Name:gsub(" ",""):lower()
    local limb=m.Part1 and m.Part1.Name:lower() or ""
    local side=if n:find("right",1,true) or limb:find("right",1,true) then 1 elseif n:find("left",1,true) or limb:find("left",1,true) then -1 else 0
    local role=if n:find("shoulder",1,true) then "shoulder" elseif n:find("elbow",1,true) then "elbow" elseif n:find("wrist",1,true) then "wrist" elseif n:find("finger",1,true) or n:find("index",1,true) or n:find("thumb",1,true) then "finger" else nil
    if role and side~=0 then table.insert(f.joints,{motor=m,base=m.C0,last=m.C0,role=role,side=side}) end
   end
  end
 end
 return f
end
local function smoothstep(x)
 x=math.clamp(x,0,1);return x*x*(3-2*x)
end
-- Separate anticipation, snap, release and settle; independent of asset IDs.
local function gesturePose(j,t,r6)
 local lift=smoothstep(t/.15)*(1-smoothstep((t-.36)/.22))
 local hold=smoothstep((t-.09)/.12)*(1-smoothstep((t-.30)/.12))
 local snap=smoothstep((t-.245)/.025)*(1-smoothstep((t-.275)/.11))
 local side=j.side
 if j.role=="shoulder" then
  if r6 then return CFrame.Angles(-.98*lift,side*.23*hold,-side*.50*lift) end
  return CFrame.Angles(-.65*lift,side*.16*hold,-side*.48*lift)
 elseif j.role=="elbow" then return CFrame.Angles(-1.18*lift-.15*hold,0,0)
 elseif j.role=="wrist" then return CFrame.Angles(.12*hold-.22*snap,side*.30*hold,side*.16*snap)
 elseif j.role=="finger" then return CFrame.Angles(-.48*hold+.38*snap,0,0) end
 return CFrame.identity
end
local function formState(record,s,now,allowed,char)
 local stage=stages[s.kaguneStage] or 1
 local f=record.form
 if not f or f.stage~=stage then f=beginForm(record,stage,now,allowed==true and s.kaguneTransform~=false and not s.reduce,char) end
 if s.reduce or s.kaguneTransform==false or not allowed then f.animate=false;releaseGesture(f) end
 local duration=math.clamp((tonumber(s.kaguneTransformMs) or 2200)/1000,.8,3)
 local age=if f.animate then math.clamp((now-f.start)/duration,0,1) else 1
 local reveal=smoothstep((age-.37)/.51)
 f.age=age;f.reveal=reveal
 if f.joints then
  local hum=char:FindFirstChildOfClass("Humanoid")
  if age>=.58 or s.kaguneGesture==false or (hum and hum.Health<=0) then releaseGesture(f)
  else
   local r6=hum and hum.RigType==Enum.HumanoidRigType.R6
   for _,j in ipairs(f.joints) do
    local m=j.motor
    if m.Parent and m.C0==j.last then
     m.C0=j.base*gesturePose(j,age,r6);j.last=m.C0
    end
   end
  end
 end
 return f,reveal,age
end
local function formPaint(record,f,reveal,age,body,head,s,now)
 local stage=f.stage
 local a=rcColor(s.kaguneFxA,"FF254D");local b=rcColor(s.kaguneFxB,"20020B")
 local tint=if stage==4 then a:Lerp(Color3.fromRGB(255,235,245),.42) else a
 local base=body.CFrame
 local unit=math.clamp(body.Size.X/2,.65,1.5)
 local pulse=if s.reduce then 0 else math.sin(now*3.8)
 if not f.nextPaint or now>=f.nextPaint then
  f.nextPaint=now+1/30
  for i,p in ipairs(f.plates) do
   local side=if i%2==0 then 1 else -1
   local row=math.floor((i-1)/2)
   local localCf,sz
   if row<3 then
    localCf=CFrame.new(side*(.38+.13*row),.55-row*.42,.5)*CFrame.Angles(.22,0,side*.35)
    sz=Vector3.new(.66,.85,.32)
   elseif row<6 then
    localCf=CFrame.new(side*(.75+.14*(row-3)),.62-(row-3)*.40,if row==3 then .12 else -.24)*CFrame.Angles(.12,side*.12,side*.35)
    sz=Vector3.new(.65,.72,.42)
   else
    local k=row-6
    localCf=CFrame.new(side*(1.35+k*.55),.72+k*.48,.65+k*.12)*CFrame.Angles(.22,side*.3,-side*(.56+k*.15+pulse*.035))
    sz=Vector3.new(.65,2.3+k*.45,.38)
   end
   local growth=math.max(.08,reveal)
   local cf=base*CFrame.new(localCf.Position*unit*growth)*localCf.Rotation
   p.shell.Size=sz*unit*growth;p.shell.CFrame=cf;p.shell.Color=b:Lerp(tint,if stage==4 then .24 else .12)
   p.shell.Transparency=1-reveal*.94
   p.vein.Size=Vector3.new(sz.X*.17,sz.Y*.87,sz.Z*.22)*unit*growth
   p.vein.CFrame=cf*CFrame.new(0,0,sz.Z*.49*unit*growth);p.vein.Color=tint
   p.vein.Transparency=1-reveal*(.58+.15*pulse)
  end
 end
 if #f.cells>0 then
  if age>=1 or s.reduce or s.kaguneFx==false then
   for _,p in ipairs(f.cells) do p:Destroy() end;table.clear(f.cells)
  else
   local root=base:PointToWorldSpace(Vector3.new(0,-.48,.65)*unit)
   for i,p in ipairs(f.cells) do
    local delay=(i%8)*.013
    local t=math.clamp((age-.27-delay)/.62,0,1)
    local gather=smoothstep(t/.36)
    local spread=smoothstep((t-.36)/.64)
    local angle=i*2.399963+t*3.8
    local radius=(.5+(i%5)*.15)*unit*(1-gather)
    local incoming=root+base:VectorToWorldSpace(Vector3.new(math.cos(angle)*radius,math.sin(angle)*radius,.3*unit))
    local tip=#f.tips>0 and f.tips[(i-1)%#f.tips+1]
    local goal=if tip and tip.Parent then tip.TransformedWorldCFrame.Position else root+base:VectorToWorldSpace(Vector3.new(math.cos(angle)*1.4,math.sin(angle)*1.3,1.2)*unit)
    local point=incoming:Lerp(goal,spread*.92)
    local direction=goal-point
    local opacity=math.sin(math.pi*t)*smoothstep((age-.27-delay)/.06)
    local size=(.035+.015*(i%3))*unit
    p.Size=Vector3.new(size,size,size*(1.8+spread*3.5))
    p.CFrame=if direction.Magnitude>.001 then CFrame.lookAt(point,goal) else CFrame.new(point)
    p.Color=if i%4==0 then b elseif i%3==0 then tint:Lerp(Color3.new(1,1,1),.42) else tint
    p.Transparency=1-opacity*.95
   end
  end
 end
 for i,p in ipairs(record.parts) do
  local delay=(i-1)%4*.045
  local visible=smoothstep((age-.37-delay)/.44)
  p.Transparency=if age>=1 then 0 else 1-visible
  if record.def.authored and p.LocalTransparencyModifier~=0 then p.LocalTransparencyModifier=0 end
 end
end

local function rcAmount(value,default,max)
 return math.clamp(tonumber(value) or default,0,max)/100
end
local function rcEmitter(parent,smoke)
 local e=Instance.new("ParticleEmitter")
 e.Name=if smoke then "RCMist" else "RCSparks"
 e.Texture=if smoke then "rbxasset://textures/particles/smoke_main.dds" else "rbxasset://textures/particles/sparkles_main.dds"
 e.Rate=0;e.Enabled=false;e.LightInfluence=0;e.LightEmission=if smoke then .05 else .85
 e.Lifetime=if smoke then NumberRange.new(.28,.52) else NumberRange.new(.22,.55)
 e.Speed=if smoke then NumberRange.new(.12,.65) else NumberRange.new(.6,2.2)
 e.Drag=2;e.SpreadAngle=Vector2.new(180,180);e.Rotation=NumberRange.new(-180,180);e.RotSpeed=NumberRange.new(-70,70)
 e.Size=if smoke then NumberSequence.new({NumberSequenceKeypoint.new(0,.16),NumberSequenceKeypoint.new(.6,.65),NumberSequenceKeypoint.new(1,.85)}) else NumberSequence.new({NumberSequenceKeypoint.new(0,.045),NumberSequenceKeypoint.new(.20,.095),NumberSequenceKeypoint.new(1,0)})
 e.Transparency=NumberSequence.new(if smoke then .68 else .2,1)
 e.Parent=parent
 return e
end
local function rcCreate(record,now)
 local folder=Instance.new("Folder");folder.Name="AetherKaguneFX";folder.Parent=record.model
 local rc={folder=folder,tips={},started=now,nextPaint=0};record.rc=rc
 local deepest={}
 for _,r in ipairs(record.bones) do
  local p=r.bone:FindFirstAncestorWhichIsA("BasePart")
  if p and (not deepest[p] or r.depth>deepest[p].depth) then deepest[p]=r end
 end
 for i,part in ipairs(record.parts) do
  if i>4 then break end
  local r=deepest[part]
  local anchor=Instance.new("Part");anchor.Name="RCTip_"..i;anchor.Size=Vector3.new(.08,.08,.08)
  anchor.Transparency=1;anchor.Anchored=true;anchor.CanCollide=false;anchor.CanTouch=false;anchor.CanQuery=false;anchor.CastShadow=false
  anchor.CFrame=if r then r.bone.TransformedWorldCFrame else part.CFrame;anchor.Parent=folder
  local a=Instance.new("Attachment");a.Position=Vector3.new(0,.11,0);a.Parent=anchor
  local b=Instance.new("Attachment");b.Position=Vector3.new(0,-.11,0);b.Parent=anchor
  local trail=Instance.new("Trail");trail.Name="RCEnergyTrail";trail.Attachment0=a;trail.Attachment1=b;trail.Enabled=false
  trail.FaceCamera=true;trail.LightEmission=.85;trail.LightInfluence=0;trail.MinLength=.07;trail.Lifetime=.16
  trail.WidthScale=NumberSequence.new(1,0);trail.Transparency=NumberSequence.new(.3,1);trail.Parent=anchor
  table.insert(rc.tips,{part=part,bone=r and r.bone,anchor=anchor,sparks=rcEmitter(a,false),smoke=rcEmitter(a,true),trail=trail})
 end
 local h=Instance.new("Highlight");h.Name="RCPulse";h.Adornee=record.model;h.DepthMode=Enum.HighlightDepthMode.Occluded
 h.FillTransparency=1;h.OutlineTransparency=1;h.Parent=folder;rc.highlight=h
 return rc
end
local function rcStep(record,s,now,move,still,allowed,char)
 if record.def.kind~="kagune" then return end
 if not allowed or s.kaguneFx==false or still then
  if record.rc then record.rc.folder:Destroy();record.rc=nil end
  return
 end
 local f=record.form
 local visible=if f then f.reveal else 1
 if visible<.10 then
  if record.rc then record.rc.folder:Destroy();record.rc=nil end
  return
 end
 local rc=record.rc or rcCreate(record,now)
 for _,tip in ipairs(rc.tips) do
  local cf=if tip.bone then tip.bone.TransformedWorldCFrame else tip.part.CFrame
  if tip.last and (tip.last-cf.Position).Magnitude>18 then tip.trail:Clear();tip.sparks:Clear();tip.smoke:Clear() end
  tip.anchor.CFrame=cf;tip.last=cf.Position
 end
 if now<rc.nextPaint then return end
 rc.nextPaint=now+.05
 local density=rcAmount(s.kaguneFxRate,80,150)*visible
 local glow=rcAmount(s.kaguneFxGlow,75,100)
 local trailPower=rcAmount(s.kaguneFxTrail,70,100)
 local hum=char:FindFirstChildOfClass("Humanoid")
 local stage=record.form and record.form.stage or 1
 local boost=(1+.42*math.clamp(move or 0,0,1)+(if hum and hum.FloorMaterial==Enum.Material.Air then .15 else 0))*(1+(stage-1)*.16)
 local pulse=if s.kaguneFxPulse==false then 1 else .8+.2*math.sin(now*4.5)
 if record.flourishAt and record.flourishDuration then
  local x=math.clamp((now-record.flourishAt)/record.flourishDuration,0,1)
  boost*=1+.55*math.sin(math.pi*x)^2
 end
 local a=rcColor(s.kaguneFxA,"FF254D");local b=rcColor(s.kaguneFxB,"20020B")
 local palette=tostring(a).."/"..tostring(b)
 if rc.palette~=palette then
  rc.palette=palette
  local spark=ColorSequence.new(a,a:Lerp(b,.6));local mist=ColorSequence.new(b,a:Lerp(b,.85))
  for _,tip in ipairs(rc.tips) do tip.sparks.Color=spark;tip.smoke.Color=mist;tip.trail.Color=ColorSequence.new(a,b) end
  rc.highlight.FillColor=a;rc.highlight.OutlineColor=a
 end
 local flash=if s.kaguneFxBurst~=false then math.max(0,1-(now-rc.started)/.4) else 0
 rc.highlight.Enabled=glow>0 and visible>.25
 rc.highlight.FillTransparency=1-math.clamp(glow*(.12*pulse+.3*flash),0,.55)
 rc.highlight.OutlineTransparency=1-math.clamp(glow*(.35*pulse+.3*flash),0,.75)
 for _,tip in ipairs(rc.tips) do
  tip.sparks.Enabled=density>0;tip.sparks.Rate=math.min(20,11*density*boost)
  tip.smoke.Enabled=density>0;tip.smoke.Rate=math.min(5,2*density*boost)
  tip.trail.Enabled=trailPower>0 and visible>.35;tip.trail.Lifetime=.06+.12*trailPower*boost
  tip.trail.WidthScale=NumberSequence.new(.35+.28*trailPower,0)
  if not rc.burstDone and s.kaguneFxBurst~=false and density>0 then
   tip.sparks:Emit(math.floor(12*density));tip.smoke:Emit(math.floor(5*density))
  end
 end
 rc.burstDone=true
end

-- Curve-based cosmetic pose for the four Rinkaku tendrils.
local function arcRotation(from,to)
 if from.Magnitude<.0001 or to.Magnitude<.0001 then return CFrame.identity end
 local a,b=from.Unit,to.Unit
 local d=math.clamp(a:Dot(b),-1,1)
 local axis=a:Cross(b)
 if axis.Magnitude<.0001 then
  if d>0 then return CFrame.identity end
  axis=a:Cross(if math.abs(a.Y)<.9 then Vector3.yAxis else Vector3.xAxis)
 end
 return CFrame.fromAxisAngle(axis.Unit,math.acos(d))
end
local function rinkakuCurves(record,body,progress,s)
 if not record.arcChains then
  local chains={}
  for _,r in ipairs(record.bones) do
   local owner=r.bone:FindFirstAncestorWhichIsA("BasePart")
   if owner then
    local chain=chains[owner]
    if not chain then chain={};chains[owner]=chain end
    table.insert(chain,r)
   end
  end
  record.arcChains={}
  for owner,chain in pairs(chains) do
   table.sort(chain,function(a,b) return a.depth<b.depth end)
   local linear=#chain>=2
   for i=2,#chain do if chain[i].bone.Parent~=chain[i-1].bone then linear=false;break end end
   if linear and chain[1].bone.Parent:IsA("Bone") then
    local p=body.CFrame:PointToObjectSpace(owner.Position)
    local group=chain[1].group or chain[1].tail
    table.insert(record.arcChains,{bones=chain,side=if p.X<0 then -1 else 1,upper=group>2,group=group})
   end
  end
  table.sort(record.arcChains,function(a,b) return a.group<b.group end)
 end
 local forward,up,right=body.CFrame.LookVector,body.CFrame.UpVector,body.CFrame.RightVector
 local growth=math.clamp((s.kaguneClickGrow or 60)/100,0,1)
 local strength=math.clamp((s.kaguneClickForce or 145)/145,.15,1.52)
 local count=#record.arcChains
 if count==0 then return end
 local order=if count==4 then {3,1,4,2} else nil
 local slot=((record.flourishIndex or 1)-1)%count+1
 local selected=if order then order[slot] else slot
 for index,entry in ipairs(record.arcChains) do
  if index~=selected then continue end
  local chain=entry.bones
  local first=chain[1]
  local x=math.clamp(progress,0,1)
  local gather=smoothstep(x/.18)*(1-smoothstep((x-.18)/.17))
  local open=smoothstep((x-.15)/.27)
  local recover=smoothstep((x-.52)/.48)
  local blend=math.clamp((.38*gather+open*(1-recover))*strength,0,1)
  if blend<.00001 then continue end
  local root=first.bone.Parent.TransformedWorldCFrame
  local idle={root};local positions={root.Position};local lengths={0}
  local length=0
  for i,r in ipairs(chain) do
   local cf=idle[i]*r.bone.CFrame*r.bone.Transform
   idle[i+1]=cf
   length+=(cf.Position-idle[i].Position).Magnitude
   lengths[i+1]=length
  end
  if length<.001 then continue end
  -- Separate ornamental arcs: upper pair rises, lower pair opens sideways.
  -- Root remains fixed; no physics, collision, targeting or gameplay effects.
  local side=entry.side
  local upper=entry.upper
  local reach=length*(.65+growth*.35)
  local span=length*(if upper then .63 else .49)
  local lift=length*(if upper then .66 else .24)
  local endY=length*(if upper then .16 else -.18)
  local p0=root.Position
  local settle=math.sin(math.pi*recover)*.12
  local p1=p0+right*(side*span*(1+.25*gather))+up*(lift+length*.16*gather)-forward*(length*.08)
  local p2=p0+right*(side*span*(1.12+.22*gather))+up*(lift*.85+length*.16*gather)+forward*(reach*(.32+.33*open))
  local p3=p0+right*(side*length*(.17+.25*gather))+up*(endY+length*(.24*gather+settle))+forward*(reach*(.32+.68*open))
  for i=2,#idle do
   local t=lengths[i]/length
   local u=1-t
   local curve=p0*(u*u*u)+p1*(3*u*u*t)+p2*(3*u*t*t)+p3*(t*t*t)
   positions[i]=idle[i].Position:Lerp(curve,blend)
  end
  local parent=root
  for i,r in ipairs(chain) do
   local j=i+1
   local before=if j<#idle then idle[j+1].Position-idle[j].Position else idle[j].Position-idle[j-1].Position
   local after=if j<#idle then positions[j+1]-positions[j] else positions[j]-positions[j-1]
   local rotation=arcRotation(before,after)*idle[j].Rotation
   local desired=CFrame.new(positions[j])*rotation
   r.bone.Transform=(parent*r.bone.CFrame):ToObjectSpace(desired)
   parent=desired
  end
 end
end

function M.step(record,char,body,head,s,time,walk,allowKaguneFx)
 local def=record.def
 local model=record.model
 if not model.Parent then return end
 local halo=def.kind=="halo"
 local bodyScale=math.clamp(body.Size.X/2,.65,1.5)
 local factor=if halo then (s.haloRadius or 88)/88 else (s.wingSpan or 100)/100*bodyScale
 local still=s.reduce==true
 local now=os.clock()
 local form,reveal,age
 if def.kind=="kagune" then
  form,reveal,age=formState(record,s,now,allowKaguneFx,char)
  if not def.authored then factor*=({1,1.12,1.26,1.43})[form.stage] end
 end
 -- A local, reversible cosmetic expansion. No character motion or collisions.
 local stage=if form then form.stage else 1
 local flourishProgress=1
 local flourishActive=false
 if def.kind=="kagune" and allowKaguneFx and s.kaguneClickMotion and not still and record.flourishAt and reveal and reveal>=.99 then
  flourishProgress=math.clamp((now-record.flourishAt)/(record.flourishDuration or .52),0,1)
  flourishActive=flourishProgress<1
 end
 if not flourishActive then record.flourishAt=nil end
 local peak=math.sin(math.pi*flourishProgress)^2
 local grow=math.clamp((s.kaguneClickGrow or 60)/100,0,1)
 local expand=if def.kind=="kagune" and stage==1 then 1 else 1+peak*grow*.22
 local scale=math.clamp((if def.authored then 1 else def.width/record.width0)*factor*expand,.05,20)
 local finishing=record.wasFlourishing and not flourishActive
 record.wasFlourishing=flourishActive
 if (not record.lastScale or math.abs(record.lastScale-scale)>.0005 or finishing) and (not record.scaleAt or now-record.scaleAt>=1/30 or finishing) then
  model:ScaleTo(record.scale0*scale);record.lastScale=scale;record.lastTarget=nil;record.scaleAt=now
 end
 local dt=math.clamp(now-(record.motionClock or now),0,.1)
 record.motionClock=now
 local speed=math.max(0,if halo then (s.haloSpin or 75)/75 else (s.wingBeat or 90)/90)
 local wp=wingMotion[def.name] or wingMotion.Seraphim
 local hp=haloMotion[def.name] or haloMotion.Ring
 local move=if (halo and s.haloWalk==false) or (not halo and s.wingWalk==false) then 0 else math.clamp(walk or 0,0,1)
 local smooth=1-math.exp(-dt*8)
 record.motionWalk=(record.motionWalk or 0)+(move-(record.motionWalk or 0))*smooth
 move=record.motionWalk
 if not still then
  local freq=if halo then hp[1] elseif def.kind=="kagune" then 2.0 else wp[1]
  record.motionPhase=(record.motionPhase or 0)+dt*speed*freq*(if halo then 1 else 1+move*.20)
  -- Retain continuity for the different harmonics while keeping long sessions bounded.
  if record.motionPhase>math.pi*200 then record.motionPhase-=math.pi*200 end
 end
 local phase=record.motionPhase or 0
 local target
 if halo then
  local y=math.max(head.Size.Y*.5+.35,(s.haloHeight or 105)/100)
  local a=if still then 0 else phase
  local tilt=hp[2]
  local bob=if still then 0 else math.sin(a*2)*hp[3]+math.sin(a*3)*move*.035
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
 if form then formPaint(record,form,reveal,age,body,head,s,now) end
 if halo and def.tint then
  local hex=(s.haloColor or "FFFFFF"):gsub("#","")
  local rgb=tonumber(hex,16) or 0xFFFFFF
  local color=if s.haloRainbow and not still then Color3.fromHSV((time*.12)%1,.55,1) else Color3.fromRGB(math.floor(rgb/65536)%256,math.floor(rgb/256)%256,rgb%256)
  local material=if (s.haloGlow or 0)>0 then Enum.Material.Neon else Enum.Material.SmoothPlastic
  if record.tintColor~=color or record.tintMaterial~=material then
   record.tintColor=color;record.tintMaterial=material
   for _,p in ipairs(record.parts) do p.Color=color;p.Material=material end
  end
 end
 local hz=60
 local changed=record.still~=still
 if not changed and (still or (record.lastPose and now-record.lastPose<1/hz)) then rcStep(record,s,now,move,still,allowKaguneFx,char);return end
 record.still=still
 if changed or not record.lastPose then record.lastPose=now
 else record.lastPose=now-((now-record.lastPose)%(1/hz)) end
 local motion=(s.sketchMotion or 70)/70
 for _,r in ipairs(record.bones) do
  local tf=CFrame.identity
  if not still then
   if def.kind=="kagune" then
    local q=phase+r.tail*1.37-r.seg*.58
    local stage=if form then form.stage else 1
    local amp=(.025+r.seg*.013)*(1+move*.48)*motion*(if stage==4 then .36 else 1+(stage-1)*.24)
    local unfold=if form then smoothstep((age-.37-(r.tail%4)*.025-math.min(r.seg*.012,.12))/.37) else 1
    local curl=(1-unfold)*math.min(.65,.17+r.seg*.065)
    local settle=if form and age>.65 and age<1 then math.sin((age-.65)*math.pi*7)*(.09*(1-age)) else 0
    -- Stylized animation of independently moving fantasy appendages.
    -- No targets, collisions, damage, character displacement or server events.
    local pitch,yaw,roll=0,0,0
    if flourishActive and stage~=1 then
     local group=r.group or r.tail
     local count=math.max(1,#record.parts)
     local selected=(record.flourishIndex or 1)-1
     local distance=(group-1-selected)%count
     local lag=math.min(.22,distance*.035+math.max(0,r.seg-1)*.009)
     local x=math.clamp((flourishProgress-lag)/(1-lag),0,1)
     local envelope=math.sin(math.pi*x)^2
     local wave=math.sin(2*math.pi*x)
     local intensity=math.clamp((s.kaguneClickForce or 145)/100,.2,2.2)
     local emphasis=if distance==0 then 1 elseif distance==1 then .60 else .25
     local side=if r.side~=0 then r.side else (record.flourishSide or 1)
     local weight=intensity*envelope*emphasis
     if stage==4 then
      -- Rigid-looking ornamental frames open rather than whip.
      pitch=weight*.075; yaw=side*weight*.095;roll=side*weight*.12
     elseif stage==2 then
      pitch=weight*(.15+.12*wave);yaw=side*weight*.14;roll=side*weight*.08
     else
      pitch=weight*(.21+.18*wave);yaw=side*weight*.19;roll=weight*.10*wave
     end
    end
    tf=CFrame.Angles(curl+math.sin(q)*amp*unfold+settle+pitch,math.cos(q+r.tail)*amp*.72*unfold+yaw,math.sin(q*2)*amp*.23*unfold+roll)
   elseif halo then
    local index=r.ring or r.depth
    local q=phase+index*1.35
    local amp=hp[4]/math.max(1,r.depth-1)
    tf=CFrame.Angles(math.sin(q)*amp,math.cos(q)*amp*.8,math.sin(q*2)*amp*.45)
   elseif r.side~=0 then
    local layer=math.max(0,r.depth-2)
    local q=phase-layer*wp[5]
    local amp=motion*(1+move*.30)/(1+layer*2.4)
    local sweep=if layer>0 then 0 else math.rad(s.wingSweep or 24)*.25+move*.07
    tf=CFrame.Angles(math.sin(q+.4)*wp[4]*amp,r.side*(math.sin(q)*wp[2]*amp+sweep),r.side*math.sin(q)*wp[3]*amp)
   end
  end
  r.bone.Transform=tf
 end
 if flourishActive and stage==1 then rinkakuCurves(record,body,flourishProgress,s) end
 rcStep(record,s,now,move,still,allowKaguneFx,char)
end
function M.stepMask(record,head,s,reveal)
 local scale=math.clamp(head.Size.X/2,.5,2)
 if record.lastScale~=scale then record.model:ScaleTo(record.scale0*scale);record.lastScale=scale end
 record.model:PivotTo(head.CFrame*CFrame.Angles(0,math.pi,0))
 for _,p in ipairs(record.parts) do
  p.Transparency=1-math.clamp(reveal or 1,0,1)
  if p.LocalTransparencyModifier~=0 then p.LocalTransparencyModifier=0 end
 end
end
return M