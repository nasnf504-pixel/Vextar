-- Vextar v9 loader. Downloads modules once per launch.
local BASE = "https://raw.githubusercontent.com/nasnf504-pixel/Vextar/main/"
local allowed = {
    ["core.lua"] = true, ["ui/Theme.lua"] = true, ["ui/Library.lua"] = true,
    ["ui/Preview.lua"] = true, ["ui/Watermark.lua"] = true,
    ["utils/Cleanup.lua"] = true, ["utils/Scheduler.lua"] = true, ["utils/Profiler.lua"] = true,
    ["modules/Visual.lua"] = true, ["modules/Movement.lua"] = true,
    ["modules/Combat.lua"] = true, ["modules/Weapon.lua"] = true,
}
local cache, loading = {}, {}
local function fetch(path)
    assert(allowed[path], "Unknown module: " .. tostring(path))
    local ok, source = pcall(function() return game:HttpGet(BASE .. path) end)
    assert(ok and type(source) == "string" and #source > 0, "Fetch failed: " .. path .. ": " .. tostring(source))
    local chunk, err = loadstring(source, "@Vextar/" .. path)
    assert(chunk, "Compile failed: " .. path .. ": " .. tostring(err))
    return chunk
end
local function loadModule(path)
    if cache[path] then return cache[path] end
    assert(not loading[path], "Circular dependency: " .. path)
    loading[path] = true
    local ok, result = pcall(function() return fetch(path)() end)
    loading[path] = nil
    assert(ok and type(result) == "table", "Module failed: " .. path .. ": " .. tostring(result))
    cache[path] = result
    return result
end
local ok, result = pcall(function() return fetch("core.lua")(loadModule) end)
if not ok then warn("[Vextar] " .. tostring(result)); return nil end
return result
