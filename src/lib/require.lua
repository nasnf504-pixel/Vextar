local Loader = {}

local BASE = "Vextar/src/"

local function readModule(path)
	local full = BASE .. path .. ".lua"
	if typeof(readfile) == "function" and isfile and isfile(full) then
		local ok, src = pcall(readfile, full)
		if ok and src then return src end
	end
	return nil
end

function Loader.require(path)
	local src = readModule(path)
	if src then
		local fn, err = loadstring(src, "=" .. path)
		if not fn then error("[Vextar] load error in " .. path .. ": " .. tostring(err)) end
		local ok, mod = pcall(fn)
		if not ok then error("[Vextar] runtime error in " .. path .. ": " .. tostring(mod)) end
		return mod
	end
	error("[Vextar] module not found: " .. path)
end

return Loader
