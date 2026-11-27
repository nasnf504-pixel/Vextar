-- loader.lua — единая точка входа.
-- В экзекьюторе: loadstring(game:HttpGet(".../loader.lua"))()

local BASE = "https://raw.githubusercontent.com/nasnf504-pixel/Vextar/main/"

local function fetch(path)
	local url = BASE .. path
	local ok, src = pcall(game.HttpGet, game, url)
	if not ok or not src or src == "" then
		error("[Vextar] failed to fetch: " .. url)
	end
	return src
end

local function loadModule(path)
	local fn, err = loadstring(fetch(path), "=" .. path)
	if not fn then error("[Vextar] parse error in " .. path .. ": " .. tostring(err)) end
	return fn()
end

-- порядок важен: сначала state, потом UI, потом модули
local State = loadModule("src/lib/state.lua")
local Vextar = loadModule("src/lib/ui/core.lua")

local Movement = load("src/lib/ui/modules/movement.lua")
Movement.init(Vextar, State)

local Esp = load("src/lib/ui/modules/esp.lua")
Esp.init(Vextar, State)

Vextar.Modules = { Movement = Movement, Esp = Esp }

-- сюда добавляешь новые модули по одной строке:
-- local Utility = loadModule("src/lib/ui/modules/utility.lua")
-- Utility.init(Vextar, State)

Vextar.Modules = {
	Movement = Movement,
	-- Utility = Utility,
}
return Vextar
