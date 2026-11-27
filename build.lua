local ROOT = "src/"
local OUT = "dist/vextar.lua"

local modules = {
	["lib/state"] = "src/lib/state.lua",
	["lib/require"] = "src/lib/require.lua",
	["modules/movement"] = "src/modules/movement.lua",
	-- сюда добавляешь новые:
	-- ["modules/esp"] = "src/modules/esp.lua",
	-- ["modules/aimbot"] = "src/modules/aimbot.lua",
	["ui/core"] = "src/ui/core.lua",
}

local function readFile(path)
	local f = io.open(path, "r")
	if not f then error("cannot read: " .. path) end
	local s = f:read("*a")
	f:close()
	return s
end

local function build()
	local out = {}
	table.insert(out, "-- Vextar build @ " .. os.date("%Y-%m-%d %H:%M:%S"))
	table.insert(out, "local __MODULES = {}")
	table.insert(out, "")

	for name, path in pairs(modules) do
		local src = readFile(path)
		table.insert(out, string.format(
			"__MODULES[%q] = (function()\n%s\nend)()",
			name, src
		))
		table.insert(out, "")
	end

	-- встроенный Loader
	table.insert(out, [[
local Loader = {
	require = function(path)
		local m = __MODULES[path]
		if not m then error("[Vextar] module not found: " .. path) end
		return m
	end,
}
]])

	table.insert(out, "local State = __MODULES['lib/state']")
	table.insert(out, "")
	table.insert(out, readFile("src/init.lua"))
	table.insert(out, "")
	table.insert(out, "return Vextar")

	local f = assert(io.open(OUT, "w"))
	f:write(table.concat(out, "\n"))
	f:close()

	print("[build] written: " .. OUT)
end

build()
