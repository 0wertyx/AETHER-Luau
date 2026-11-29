-- Standalone cosmetic asset diagnostic for an authorized Roblox experience.
-- Install as a LocalScript under StarterPlayerScripts; run the published place.
-- Does not require AETHER's runtime or ReplicatedStorage.
local Players = game:GetService("Players")
local AssetService = game:GetService("AssetService")
local player = Players.LocalPlayer
local gui = player and player:WaitForChild("PlayerGui", 15)
if not gui then
    warn("[AETHER ASSET TEST] PlayerGui unavailable")
    return
end

local root = gui:FindFirstChild("AETHER")
if not root then
    root = Instance.new("Folder")
    root.Name = "AETHER"
    root.Parent = gui
end
local cache = root:FindFirstChild("Assets")
if not cache then
    cache = Instance.new("Folder")
    cache.Name = "Assets"
    cache.Parent = root
end

print("[AETHER ASSET TEST] CACHE OK: " .. cache:GetFullName())

local assets = {
    {"Rinkaku", 72424530384615},
    {"Seraphim", 121270702650629},
    {"Astral", 81708644718018},
    {"Celestial", 135814067004914},
    {"Stellaris", 105688992666207},
}
local loaded = 0
for _, entry in ipairs(assets) do
    local name, id = entry[1], entry[2]
    print("[AETHER ASSET TEST] TRY " .. name .. " " .. tostring(id))
    local model
    local ok, result = pcall(function()
        model = AssetService:LoadAssetAsync(id)
        assert(model and model:IsA("Model"), "Expected a Model")
        for _, object in model:GetDescendants() do
            if object.Parent and object:IsA("LuaSourceContainer") then
                object:Destroy()
            end
        end
        local meshes, bones = 0, 0
        for _, object in model:GetDescendants() do
            if object:IsA("MeshPart") then meshes += 1 end
            if object:IsA("Bone") then bones += 1 end
        end
        assert(meshes > 0, "Model contains no MeshPart")
        model.Name = name
        local old = cache:FindFirstChild(name)
        if old then old:Destroy() end
        model.Parent = cache
        return ("meshes=%d bones=%d"):format(meshes, bones)
    end)
    if ok then
        loaded += 1
        print("[AETHER ASSET TEST] OK " .. name .. ": " .. tostring(result))
    else
        if model then model:Destroy() end
        warn("[AETHER ASSET TEST] FAIL " .. name .. ": " .. tostring(result))
    end
end
print(("[AETHER ASSET TEST] DONE %d/%d"):format(loaded, #assets))
