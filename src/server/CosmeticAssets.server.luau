-- Load cosmetic model assets only in an experience that has permission to use them.
local RS=game:GetService("ReplicatedStorage")
local InsertService=game:GetService("InsertService")
local folder=RS:FindFirstChild("AetherCosmeticAssets")
if not folder then
 folder=Instance.new("Folder");folder.Name="AetherCosmeticAssets";folder.Parent=RS
end
local assets={Rinkaku=72424530384615,Seraphim=121270702650629,Astral=81708644718018,Celestial=135814067004914,Stellaris=105688992666207}
for name,id in pairs(assets) do
 task.spawn(function()
  if folder:FindFirstChild(name) then return end
  local ok,container=pcall(function() return InsertService:LoadAsset(id) end)
  if not ok or not container then
   warn("AETHER cosmetic "..name.." unavailable: "..tostring(container));return
  end
  -- Inspect and sanitize before publishing to ReplicatedStorage.
  for _,o in container:GetDescendants() do
   if not o.Parent then continue end
   if o:IsA("LuaSourceContainer") or o:IsA("Animator") or o:IsA("AnimationController") or o:IsA("Humanoid") or o:IsA("JointInstance") or o:IsA("Constraint") then o:Destroy()
   elseif o:IsA("BasePart") then
    o.Anchored=true;o.CanCollide=false;o.CanTouch=false;o.CanQuery=false;o.Massless=true
   end
  end
  if not container:FindFirstChildWhichIsA("MeshPart",true) then
   container:Destroy();warn("AETHER cosmetic "..name..": no MeshPart");return
  end
  local model=container
  if not container:IsA("Model") then
   model=Instance.new("Model")
   for _,child in container:GetChildren() do child.Parent=model end
   container:Destroy()
  end
  model.Name=name;model:SetAttribute("AetherModelId",id)
  if folder:FindFirstChild(name) then model:Destroy();return end
  model.Parent=folder
 end)
end