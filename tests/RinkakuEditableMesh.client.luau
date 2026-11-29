-- LocalScript for an owned test experience.
-- Put the imported Rinkaku V2 model in Workspace as RinkakuSource.
-- Enable Allow Mesh / Image APIs in Experience Settings > Security.
local AS = game:GetService("AssetService")
local Run = game:GetService("RunService")
local Players = game:GetService("Players")
local function log(...)
    print("[RINKAKU MESH]", ...)
end
local function fail(...)
    warn("[RINKAKU MESH]", ...)
end
local source = workspace:WaitForChild("RinkakuSource", 15)
if not source or not source:IsA("Model") then
    fail("SOURCE_MISSING: rename imported Rinkaku V2 model to RinkakuSource in Workspace")
    return
end
local gui = Players.LocalPlayer:WaitForChild("PlayerGui")
local function folder(parent, name)
    local f = parent:FindFirstChild(name)
    if not f then
        f = Instance.new("Folder")
        f.Name = name
        f.Parent = parent
    end
    return f
end
local cache = folder(folder(gui, "AETHER"), "Assets")
local previous = cache:FindFirstChild("RinkakuEditableTest")
if previous then previous:Destroy() end
local lifetime = Instance.new("Folder")
lifetime.Name = "RinkakuEditableTest"
lifetime.Parent = cache
local model = source:Clone()
model.Name = "Rinkaku_EditableMesh"
for _, item in ipairs(model:GetDescendants()) do
    if item.Parent then
        if item:IsA("LuaSourceContainer") or item:IsA("Constraint") or item:IsA("JointInstance") then
            item:Destroy()
        elseif item:IsA("BasePart") then
            item.Anchored = true
            item.CanCollide = false
            item.CanTouch = false
            item.CanQuery = false
        end
    end
end
local objects = {}
local success, count, vertices, triangles = 0, 0, 0, 0
local function cleanup()
    for _, mesh in ipairs(objects) do
        pcall(function() mesh:Destroy() end)
    end
    model:Destroy()
end
lifetime.Destroying:Connect(cleanup)
local start = os.clock()
for _, part in ipairs(model:GetDescendants()) do
    if not part:IsA("MeshPart") then continue end
    count += 1
    local editable, temp
    local ok, err = pcall(function()
        log("TRY", part.Name, part.MeshId)
        editable = AS:CreateEditableMeshAsync(part.MeshContent, {FixedSize = true})
        assert(editable, "EditableMesh memory budget exhausted")
        local v, f = #editable:GetVertices(), #editable:GetFaces()
        local boneOK, boneCount = pcall(function() return #editable:GetBones() end)
        local size, cf, texture = part.Size, part.CFrame, part.TextureContent
        temp = AS:CreateMeshPartAsync(Content.fromObject(editable), {
            CollisionFidelity = Enum.CollisionFidelity.Box,
            RenderFidelity = Enum.RenderFidelity.Precise,
        })
        part:ApplyMesh(temp)
        part.Size = size
        part.CFrame = cf
        part.TextureContent = texture
        temp:Destroy()
        temp = nil
        table.insert(objects, editable)
        vertices += v
        triangles += f
        success += 1
        log("OK", part.Name, "vertices", v, "triangles", f, "bones", boneOK and boneCount or "unknown")
    end)
    if not ok then
        if temp then temp:Destroy() end
        if editable then editable:Destroy() end
        fail("FAIL", part.Name, tostring(err))
    end
end
log(("DONE %d/%d | vertices=%d triangles=%d | %.3fs"):format(success, count, vertices, triangles, os.clock()-start))
if count == 0 or success ~= count then
    fail("Comparison cancelled: not all meshes converted")
    lifetime:Destroy()
    return
end
local _, size = source:GetBoundingBox()
model:PivotTo(source:GetPivot() + source:GetPivot().RightVector * (size.X + 3))
model.Parent = workspace
local bones = {}
for _, object in ipairs(model:GetDescendants()) do
    if object:IsA("Bone") then table.insert(bones, object) end
end
log("VISIBLE", model.Name, "Bone instances", #bones)
-- Animate only the test copy; observe whether skinned geometry deforms.
local connection
local t, frames = 0, 0
connection = Run.RenderStepped:Connect(function(dt)
    if not model.Parent or not lifetime.Parent then connection:Disconnect(); return end
    t += dt
    frames += 1
    for i, bone in ipairs(bones) do
        if bone.Parent then
            bone.Transform = CFrame.Angles(math.sin(t * 2 - i * .35) * .10, 0, 0)
        end
    end
    if t >= 5 then
        log(("FPS_SAMPLE %.1f; animation requires visual verification"):format(frames/t))
        connection:Disconnect()
    end
end)
