local U=require(script.Parent.Util)
local S=require(script.Parent.Schema)
local Meshes=require(script.Parent.CosmeticMeshes)
local A={};A.__index=A

-- Cosmetic, anchored geometry. The character's own joints, collision and animations
-- are never modified by this module. All FX are local to the AETHER client.
local function part(parent,name,size,shape,neon)
 return U.new("Part",{
  Name=name,Size=size or Vector3.one,
  Shape=shape or Enum.PartType.Block,
  Anchored=true,CanCollide=false,CanTouch=false,CanQuery=false,
  CastShadow=false,Material=if neon==false then Enum.Material.SmoothPlastic else Enum.Material.Neon
 },parent)
end
local function segment(p,a,b,thick)
 local d=b-a
 if d.Magnitude<.001 then p.Transparency=1;return end
 if p.Transparency~=0 then p.Transparency=0 end
 local round=p:IsA("Part") and p.Shape==Enum.PartType.Cylinder
 local size=if round then Vector3.new(d.Magnitude+thick*.32,thick,thick) else Vector3.new(thick,thick,d.Magnitude)
 if p.Size~=size then p.Size=size end
 local cf=CFrame.lookAt((a+b)*.5,b)
 p.CFrame=if round then cf*CFrame.Angles(0,math.pi/2,0) else cf
end
-- Classic clothing textures, local only; restore only our own edits.
local outfitKeys={["Kaneki (Anteiku)"]="Anteiku",["Kaneki (Awakened)"]="Awakened",["Haise Sasaki"]="Haise",["Kaneki (Half Kakuja)"]="Mukade",["Kaneki (Black Reaper)"]="Reaper",["Kaneki (Post Dragon)"]="Dragon"}
function A:clearOutfit()
 local f=self.outfit
 self.outfit=nil
 if not f then return end
 for _,r in ipairs(f.changes) do
  local o=r.object
  if o.Parent then
   if r.created then o:Destroy()
   elseif o[r.property]==r.applied then o[r.property]=r.original end
  end
 end
end
function A:stepOutfit(char,s)
 local prefix=outfitKeys[s.kaguneOutfit or "Original"]
 if not char or self.peer or not s.wings or s.wingStyle~="Kagune" or not prefix then
  if self.outfit then self:clearOutfit() end
  return
 end
 local shirt=s["kaguneShirt"..prefix] or ""
 local pants=s["kagunePants"..prefix] or ""
 local key=prefix..":"..shirt..":"..pants
 local f=self.outfit
 if f and (f.char~=char or f.key~=key) then self:clearOutfit();f=nil end
 if not f then
  f={char=char,key=key,changes={}};self.outfit=f
  for _,item in ipairs({{"Shirt","ShirtTemplate",shirt},{"Pants","PantsTemplate",pants}}) do
   if item[3]=="" then continue end
   local o=char:FindFirstChildOfClass(item[1])
   local created=o==nil
   if created then o=Instance.new(item[1]) end
   local property=item[2]
   local original=o[property]
   local applied="rbxassetid://"..item[3]
   o[property]=applied
   if created then o.Name="AetherOutfit"..item[1];o.Parent=char end
   table.insert(f.changes,{object=o,property=property,original=original,applied=applied,created=created})
  end
 end
end

function A.new(parent,preview)
 return setmetatable({
  parent=parent,preview=preview,
  parts={},frames={},diamonds={},diamondTime={},key="",paintAt=-1,walk=0,phase=0,lastAt=nil
 },A)
end
function A:clear()
 self:clearOutfit()
 if self.meshWing and self.meshWing.release then self.meshWing.release() end
 if self.meshHalo and self.meshHalo.release then self.meshHalo.release() end
 if self.meshMask and self.meshMask.release then self.meshMask.release() end
 self.meshMask=nil
 if self.scope then self.scope:clear();self.scope=nil end
 self.root=nil;self.highlight=nil;self.emitter=nil;self.trail=nil;self.light=nil;self.neonEnergy=0;self.neonHP=nil
 self.meshWing=nil;self.meshHalo=nil;self.meshWingTemplate=nil;self.meshHaloTemplate=nil;self.meshStatus=nil
 self.key="";self.char=nil;self.lastAt=nil;self.walk=0;self.phase=0;self.glowKey=nil;self.bindSettings=nil;self.bindBody=nil;self.bindHead=nil;self.settings=nil
 table.clear(self.parts);table.clear(self.frames);table.clear(self.diamonds);table.clear(self.diamondTime)
end
function A:add(partInstance)
 partInstance:SetAttribute("AetherEmissive",partInstance.Material==Enum.Material.Neon)
 table.insert(self.parts,partInstance)
 return partInstance
end
function A:bind(char,body,head,s)
 local wd,wt,ws=Meshes.template(if char and body and head and s.wings then s.wingStyle else nil,"wing",s.kaguneStage)
 local hd,ht,hs=Meshes.template(if char and body and head and s.halo then s.haloStyle else nil,"halo")
 local status=if ws and hs then ws.." / "..hs else ws or hs
 local sameTemplates=self.meshWingTemplate==wt and self.meshHaloTemplate==ht
 if self.bindSettings==s and self.bindBody==body and self.bindHead==head and sameTemplates and (not self.root or self.root.Parent) then self.meshStatus=status;return end
 local wdetail=s.wingDetail or "High";local hdetail=s.haloDetail or "High"
 local key=table.concat({tostring(s.wings),s.wingStyle,wdetail,if s.wingStyle=="Kagune" then (s.kaguneStage or "Rinkaku") else "",
  tostring(s.halo),s.haloStyle,hdetail,tostring(s.neon),tostring(s.aura),tostring(s.trail)},"/")
 if not (char and body and head) or not(s.wings or s.halo or s.neon or s.aura or s.trail or s.redDiamond or s.blueDiamond) then
  if self.root then self:clear() end
  self.bindSettings=s;self.bindBody=body;self.bindHead=head;return
 end
 if self.key==key and self.char==char and self.bindBody==body and self.bindHead==head and sameTemplates and self.root and self.root.Parent then self.bindSettings=s;self.meshStatus=status;return end
 self:clear()
 self.bindSettings=s;self.bindBody=body;self.bindHead=head
 self.key=key;self.char=char;self.scope=U.scope()
 self.root=self.scope:add(U.new("Folder",{Name="AetherAvatarFX"},self.parent))
 self.paintAt=-1
 self.meshWingTemplate=wt;self.meshHaloTemplate=ht;self.meshStatus=status
 local function attachMesh(def,template)
  if not def then return nil end
  local mesh=template and Meshes.clone(template,def,self.root)
  if not mesh then self.meshStatus=self.meshStatus or ("Model unavailable: "..def.name);return nil end
  for _,p in mesh.parts do table.insert(self.parts,p) end
  return mesh
 end
 self.meshWing=attachMesh(wd,wt);self.meshHalo=attachMesh(hd,ht)
 if self.meshWing and self.meshWing.def.kind=="kagune" and not self.preview and not self.peer then
  local input=game:GetService("UserInputService")
  self.scope:on(input.InputBegan,function(key,processed)
   if processed or key.UserInputType~=Enum.UserInputType.MouseButton1 or input:GetFocusedTextBox() or game:GetService("GuiService").MenuIsOpen then return end
   local cfg=self.bindSettings
   local mesh=self.meshWing
   local hum=char:FindFirstChildOfClass("Humanoid")
   if not cfg or not cfg.kaguneClickMotion or cfg.reduce or not mesh or not hum or hum.Health<=0 or not mesh.form or mesh.form.reveal<.99 then return end
   local now=os.clock()
   local duration=math.clamp((cfg.kaguneClickMs or 520)/1000,.35,1.5)
   if mesh.flourishAt and now-mesh.flourishAt<(mesh.flourishDuration or duration) then return end
   mesh.flourishAt=now;mesh.flourishSide=-(mesh.flourishSide or -1);mesh.flourishDuration=duration
   mesh.flourishIndex=(mesh.flourishIndex or 0)%math.max(1,#mesh.parts)+1
  end)
 end
 if s.neon then self.highlight=U.new("Highlight",{Name="Neon",Adornee=char,DepthMode=Enum.HighlightDepthMode.Occluded},self.root) end
 if not self.preview and (s.neon or s.aura or s.trail) then
  local a=self.scope:add(U.new("Attachment",{Name="AetherEmitter",Position=Vector3.new(0,.5,.5)},body))
  if s.neon then self.light=U.new("PointLight",{Range=9,Shadows=false},a) end
  if s.aura then self.emitter=U.new("ParticleEmitter",{
   Name="Aura",Texture="rbxasset://textures/particles/sparkles_main.dds",
   Lifetime=NumberRange.new(.55,1.3),Speed=NumberRange.new(.8,2.5),
   SpreadAngle=Vector2.new(80,80),LightEmission=.9,
   Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.18),NumberSequenceKeypoint.new(1,0)})
  },a) end
  if s.trail then
   local b=self.scope:add(U.new("Attachment",{Name="AetherTrailEnd",Position=Vector3.new(0,-.65,.5)},body))
   self.trail=U.new("Trail",{Name="AetherTrail",Attachment0=a,Attachment1=b,
    LightEmission=.85,MinLength=.08,FaceCamera=true,
    Transparency=NumberSequence.new(.15,1)},a)
  end
 end
end
function A:step(char,s,t)
 local body=char and (char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or char:FindFirstChild("HumanoidRootPart"))
 local head=char and char:FindFirstChild("Head")
 self:bind(char,body,head,s)
 self:stepOutfit(char,s)
 if not self.root then return end
 self:syncVisualGlow(s)
 local dt=math.clamp(t-(self.lastAt or t),0,.08);self.lastAt=t
 local hum=char:FindFirstChildOfClass("Humanoid")
 local running=if hum then hum.MoveDirection.Magnitude else 0
 if self.peer and hum then
  local root=char:FindFirstChild("HumanoidRootPart")
  if root then local v=root.AssemblyLinearVelocity;running=math.clamp(Vector3.new(v.X,0,v.Z).Magnitude/8,0,1) end
 end
 if self.preview and s.walkAnimation then running=1 end
 if hum and (hum.Health<=0 or hum.Sit) then running=0 end
 local smooth=1-math.exp(-dt*9)
 self.walk+=(math.clamp(running,0,1)-self.walk)*smooth
 local speed=if hum then math.clamp(hum.WalkSpeed/16,.55,2) else 1
 self.phase+=dt*(7.7*speed)
 local walk=self.walk
 local time=if s.reduce then 0 else t
 if s.reduce then walk=0 end
 if self.meshWing then Meshes.step(self.meshWing,char,body,head,s,time,walk,not self.preview and not self.peer) end
 if self.meshHalo then Meshes.step(self.meshHalo,char,body,head,s,time,walk) end
 if self.meshWing and s.wings and s.wingStyle=="Kagune" and s.kaguneStage=="Half Kakuja" and s.kaguneMask~=false then
  if not self.meshMask then
   local def,template=Meshes.template("Kagune Mask","mask")
   if template then self.meshMask=Meshes.clone(template,def,self.root) end
  end
  if self.meshMask then Meshes.stepMask(self.meshMask,head,s,self.meshWing.form and self.meshWing.form.reveal or 1) end
 elseif self.meshMask then self.meshMask.model:Destroy();self.meshMask=nil end
 -- Red above the raised hand, blue below the opposite hand. Independent timers
 -- preserve opposite rotation and allow either effect to be toggled on its own.
 for index,key in {"redDiamond","blueDiamond"} do
  local on=s[key]
  local group=self.diamonds[key]
  if on and not group then
   group={}
   for echo=1,3 do
    local ring={}
    for j=1,4 do
     local edge=self:add(part(self.root,"DiamondFX_"..key,Vector3.new(.03,.03,.03),Enum.PartType.Block,true))
     edge.Transparency=1;ring[j]=edge
    end
    group[echo]=ring
   end
   self.diamonds[key]=group
  end
  if group then
   if not on then
    self.diamondTime[key]=nil
    for _,ring in group do for _,edge in ring do edge.Transparency=1 end end
   else
    self.diamondTime[key]=(self.diamondTime[key] or 0)+dt
    local age=self.diamondTime[key]
    local q=if s.reduce then 1 else U.ease(age/.3,"Smooth")
    local spin=(if index==1 then 1 else -1)*math.rad(140)*s.diamondSpeed/100*(if s.reduce then 0 else age)
    local radius=.62*s.diamondSize/100*math.max(.02,q)
    local arm=if index==1 then (char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")) else (char:FindFirstChild("LeftHand") or char:FindFirstChild("Left Arm"))
    local pos=if arm and arm:IsA("BasePart") then arm.Position else body.Position+body.CFrame.RightVector*(if index==1 then 1.5 else -1.5)
    local color=if index==1 then Color3.fromRGB(255,38,64) else Color3.fromRGB(44,85,255)
    for echo,ring in group do
     if echo>1 and (not s.diamondEcho or s.reduce) then for _,edge in ring do edge.Transparency=1 end;continue end
     local angle=spin-(echo-1)*(if index==1 then .52 else -.52)
     local center=pos+Vector3.new(0,(if index==1 then .95 else -.95)+(if s.reduce then 0 else math.sin(age*2.4)*.09),0)
     local basis=CFrame.new(center)*CFrame.Angles(.5,angle*.7,angle)
     local function point(j)
      local theta=(j-1)*math.pi/2
      return basis:PointToWorldSpace(Vector3.new(math.cos(theta)*radius,math.sin(theta)*radius,0))
     end
     for j,edge in ring do
      segment(edge,point(j),point(j%4+1),.055)
      edge.Color=color:Lerp(Color3.new(1,1,1),(echo-1)*.13)
      edge.Transparency=1-q*(if echo==1 then 1 else .34/(echo-1))
     end
    end
   end
  end
 end
 if t-self.paintAt>=.09 or self.settings~=s then
  self.settings=s;self.paintAt=t
  local accent=U.hex(s.secondary)
   if self.emitter then
   self.emitter.Color=ColorSequence.new(U.hex(s.auraColor),accent)
   self.emitter.Rate=if s.reduce then 0 else s.auraRate
  end
  if self.trail then
   self.trail.Enabled=not s.reduce
   self.trail.Color=ColorSequence.new(U.hex(s.auraColor),accent)
   self.trail.Lifetime=s.trailLife/1000
  end
 end
 if self.highlight then
  local style=s.neonMotion
  local strength=if s.reduce or style=="Solid" then 0 else s.neonMotionStrength/100
  local speed=s.neonMotionSpeed/100
  local phase=time*speed
  local hp=if hum then hum.Health else nil
  if hp~=nil and self.neonHP~=nil and hp~=self.neonHP then
   self.neonEnergy=math.min(1,(self.neonEnergy or 0)+.65)
  end
  self.neonHP=hp
  self.neonEnergy=(self.neonEnergy or 0)*math.exp(-dt*3)
  local wave=.5+.5*math.sin(phase*2)
  local glow=if style=="Breathe" then wave
   elseif style=="Aurora" then .5+.5*math.sin(phase*1.4)
   elseif style=="Heartbeat" then (math.sin(phase*math.pi*2)*.5+.5)^3
   elseif style=="Flow" then .5+.5*math.sin(phase*2.8)
   elseif style=="Reactive" then math.clamp(walk*.65+self.neonEnergy,0,1)
   else 0
  local base=U.hex(s.neonColor)
  local accent=U.hex(s.secondary)
  local color=base
  if not s.reduce and s.neonRainbow then
   color=Color3.fromHSV((phase*.11)%1,.58,1)
  elseif style=="Aurora" or style=="Flow" then
   color=base:Lerp(accent,glow*strength*.8)
  end
  local energy=glow*strength
  self.highlight.OutlineColor=color
  self.highlight.FillColor=color:Lerp(accent,energy*.18)
  self.highlight.FillTransparency=1-math.clamp(s.neonFill/100*(.85+energy*.55),0,.85)
  self.highlight.OutlineTransparency=math.clamp(.12-energy*.10,0,1)
  if self.light then
   self.light.Color=color
   self.light.Range=s.neonRange
   self.light.Brightness=s.neonLight*.012*(1+energy*.25)
  end
 end
end
function A:syncVisualGlow(s)
 local key=tostring(s.sketchGlow)..":"..tostring(s.haloGlow)
 if self.glowKey==key then return end
 self.glowKey=key
 for _,p in self.parts do
  if not p:GetAttribute("AetherEmissive") or p.Name=="HaloV2Outline" then continue end
  local intensity=nil
  if p.Name:find("Wing") or p.Name:find("Feather") then intensity=s.sketchGlow
  elseif p.Name:find("Halo") then intensity=s.haloGlow end
  if intensity~=nil then p.Material=if intensity>0 then Enum.Material.Neon else Enum.Material.SmoothPlastic end
 end
end
function A.mannequin(world)
 local m=U.new("Model",{Name="PreviewRig"},world)
 for _,v in {{"UpperTorso",0,1.8,0,2,1.6,1},{"Head",0,3.15,0,1.2,1.2,1.2},
  {"LeftArm",-1.4,1.8,0,.65,1.9,.7},{"RightArm",1.4,1.8,0,.65,1.9,.7},
  {"LeftLeg",-.5,.1,0,.85,1.8,.8},{"RightLeg",.5,.1,0,.85,1.8,.8}} do
  local p=part(m,v[1],Vector3.new(v[5],v[6],v[7]),if v[1]=="Head" then Enum.PartType.Ball else Enum.PartType.Block,false)
  p.Color=Color3.fromRGB(89,80,119);p.Position=Vector3.new(v[2],v[3],v[4])
 end
 return m
end
return A
