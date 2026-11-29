-- Approved cosmetic assets. No client-side asset insertion or remote code.
local R=game:GetService("ReplicatedStorage")
local M={}
M.assets={
 Kagune={name="Rinkaku",id=72424530384615,animation=129984885258349,kind="kagune",width=6.5},
 Seraphim={name="Seraphim",id=121270702650629,animation=112490194749947,kind="wing",width=7.5},
 Astral={name="Astral",id=81708644718018,animation=80790108421017,kind="wing",width=7.5},
 Celestial={name="Celestial",id=135814067004914,animation=110277042892178,kind="halo",width=2.5},
 Stellaris={name="Stellaris",id=105688992666207,animation=101872443563913,kind="halo",width=2.7},
}
function M.template(style,kind)
 local def=M.assets[style]
 if not def or (kind=="halo")~=(def.kind=="halo") then return nil,nil end
 local folder=R:FindFirstChild("AetherCosmeticAssets")
 local model=folder and folder:FindFirstChild(def.name)
 if not (model and model:IsA("Model")) then model=nil end
 return def,model
end
function M.clone(template,def,parent)
 local model=template:Clone()
 local parts,bones={},{}
 local rootBone=nil
 for _,o in model:GetDescendants() do
  if not o.Parent then continue end
  if o:IsA("LuaSourceContainer") or o:IsA("Animator") or o:IsA("AnimationController") or o:IsA("Humanoid") or o:IsA("JointInstance") or o:IsA("Constraint") then o:Destroy()
  elseif o:IsA("BasePart") then
   o.Anchored=true;o.CanCollide=false;o.CanTouch=false;o.CanQuery=false;o.Massless=true;o.CastShadow=false
   o:SetAttribute("AetherEmissive",false)
   table.insert(parts,o)
  elseif o:IsA("Bone") then
   o.Transform=CFrame.identity
   table.insert(bones,o)
   if not rootBone and o.Name=="FX_Root" then rootBone=o end
  end
 end
 if #parts==0 then model:Destroy();return nil end
 local cf,size=model:GetBoundingBox()
 local pivot=model:GetPivot()
 local origin=if rootBone then rootBone.WorldPosition else cf.Position
 local originalScale=model:GetScale()
 local record={model=model,def=def,parts=parts,bones=bones,scale0=originalScale,
  width0=math.max(.001,size.X),origin0=pivot:PointToObjectSpace(origin),lastScale=nil}
 model.Name="AetherMesh_"..def.name
 model.Parent=parent
 return record
end
function M.step(record,char,body,head,s,time,walk)
 local def=record.def
 local model=record.model
 local halo=def.kind=="halo"
 local bodyScale=math.clamp(body.Size.X/2,.65,1.5)
 local factor=if halo then (s.haloRadius or 88)/88 else (s.wingSpan or 100)/100*bodyScale
 local scale=math.clamp(def.width/record.width0*factor,.05,20)
 if not record.lastScale or math.abs(record.lastScale-scale)>.0001 then
  model:ScaleTo(record.scale0*scale)
  record.lastScale=scale
 end
 local still=s.reduce==true
 local phase=if still then 0 else time
 local move=if still then 0 else walk
 local target
 if halo then
  local y=math.max(head.Size.Y*.5+.35,(s.haloHeight or 105)/100)
  target=head.CFrame*CFrame.new(0,y+math.sin(phase*1.8)*.035,0)
 elseif def.kind=="kagune" then
  local lower=char:FindFirstChild("LowerTorso") or body
  local y=if lower==body then -body.Size.Y*.36 else 0
  target=lower.CFrame*CFrame.new(0,y,lower.Size.Z*.5+.04)
 else
  target=body.CFrame*CFrame.new(0,body.Size.Y*.12,body.Size.Z*.5+.04)
 end
 local yaw=tonumber(model:GetAttribute("AetherYawDegrees")) or 0
 target=target*CFrame.Angles(0,math.rad(yaw),0)
 model:PivotTo(target*CFrame.new(-record.origin0*scale))
 for _,bone in record.bones do
  local name=bone.Name
  local tf=CFrame.identity
  if not still then
   if def.kind=="kagune" then
    local tail,seg=name:match("Tendril_(%d+)_Bone_(%d+)")
    if tail then
     local i,j=tonumber(tail),tonumber(seg)
     local q=phase*2.2+i*1.37-j*.58
     local amp=(.055+j*.012)*(1+move*.45)*(s.sketchMotion or 70)/70
     tf=CFrame.Angles(math.sin(q)*amp,math.cos(q*.81+i)*amp*.72,math.sin(q*.63)*amp*.38)
    end
   elseif halo then
    local ring=tonumber(name:match("Ring_(%d+)_Bone"))
    if ring then
     local speed=(s.haloSpin or 75)/75
     tf=CFrame.Angles(0,phase*speed*(if ring%2==0 then -.48 else .32),0)
    end
   else
    local side=if name:match("^Left_") then -1 elseif name:match("^Right_") then 1 else 0
    local layer=tonumber(name:match("Layer(%d+)"))
    if side~=0 then
     local speed=(s.wingBeat or 90)/90
     local q=phase*2*speed-(layer or 0)*.34
     local amp=(if layer then .035 else .14)*(s.sketchMotion or 70)/70
     local sweep=if layer then 0 else math.rad(s.wingSweep or 24)*.25
     tf=CFrame.Angles(math.sin(q+.4)*amp*.35,side*(math.sin(q)*amp+sweep),side*math.sin(q*.8)*amp*.4)
    end
   end
  end
  bone.Transform=tf
 end
end
return M