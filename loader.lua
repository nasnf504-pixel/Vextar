local URL = "https://raw.githubusercontent.com/nasnf504-pixel/Vextar/main/core.lua"

local ok, source = pcall(game.HttpGet, game, URL)

if not ok or type(source) ~= "string" or source == "" then
    error("[Vextar] failed to fetch core.lua: " .. tostring(source))
end

local chunk, err = loadstring(source, "=Vextar/core.lua")

if not chunk then
    error("[Vextar] parse error: " .. tostring(err))
end

return chunk()
