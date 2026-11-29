-- Read-only test of owned mesh assets through Roblox's supported client API.
-- No source model required. Run as a LocalScript in an authorized experience.
local AS = game:GetService("AssetService")
local ids = {
    {"geometry_0", 117933271242857},
    {"geometry_1", 122627311431805},
    {"geometry_2", 110410381876737},
    {"geometry_3", 95203210976821},
}
local passed = 0
for _, entry in ipairs(ids) do
    local name, id = entry[1], entry[2]
    print("[MESH TEST] TRY", name, id)
    local mesh
    local ok, result = pcall(function()
        mesh = AS:CreateEditableMeshAsync(Content.fromAssetId(id), {FixedSize = true})
        assert(mesh, "EditableMesh returned nil (memory budget)")
        return ("vertices=%d triangles=%d"):format(#mesh:GetVertices(), #mesh:GetFaces())
    end)
    if ok then
        passed += 1
        print("[MESH TEST] OK", name, result)
    else
        warn("[MESH TEST] FAIL", name, tostring(result))
    end
    if mesh then mesh:Destroy() end
end
print(("[MESH TEST] DONE %d/%d"):format(passed, #ids))
