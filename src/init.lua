-- src/init.lua
-- Vextar — точка входа.
-- В собранном билде build.lua вставит сюда UI и модули inline.

local Loader = nil -- build.lua подменит на встроенный загрузчик
local State = nil  -- build.lua подменит на встроенный State

if not Loader then
	-- dev-режим: грузим через readfile
	local devLoader = loadstring(game:HttpGet("https://raw.githubusercontent.com/nasnf504-pixel/vextar/main/src/lib/require.lua"))()
	-- либо просто:
	Loader = loadstring(readfile("Vextar/src/lib/require.lua"))()
	State = Loader.require("lib.state")
end

local Vextar = Loader.require("ui.core")

local Movement = Loader.require("modules.movement")
Movement.init(Vextar, State)

local Esp = Loader.require("modules.esp")
Esp.init(Vextar, State)

-- дальше модули добавляются сюда:
-- local Esp = Loader.require("modules.esp")
-- Esp.init(Vextar, State)

Vextar.Modules = {
	Movement = Movement,
}

return Vextar
