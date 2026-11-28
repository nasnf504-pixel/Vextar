-- Vextar modular: Weapon
local M = {}
function M.init(ctx)
    local function measured(label, callback)
        return function(...)
            return ctx.profiler:Measure(label, callback, ...)
        end
    end
    local Players = ctx.Players
    local LP = ctx.LP
    local UIS = ctx.UIS
    local RunService = ctx.RunService
    local Vextar = ctx.Vextar
    local gui = ctx.gui
    local mk = ctx.mk
    local Frame = ctx.Frame
    local Stroke = ctx.Stroke
    do
    	local RS = game:GetService("ReplicatedStorage")
    	local W = Vextar.Weapon
    	local stats = Vextar.WeaponDiagnostics
    	W.rapidFire, W.fireRate = false, 1
    	W.fastReload, W.reloadSpeed = false, 1
    	stats.rapidFire, stats.fastReload = "disabled", "disabled"

    	local getValues = (debug and debug.getupvalues) or getupvalues
    	local setValue = (debug and debug.setupvalue) or setupvalue
    	local stopped, scanning = false, false
    	local tool, timing, reloadState
    	local nextScan, nextReload = 0, 0
    	local scanEpoch = 0
    	local SCAN_RETRY = 8
    	local SCAN_BUDGET = 0.002
    	local RELOAD_POLL = 0.15
    	local function rateActive() return W.rapidFire and W.fireRate > 1 end
    	local function reloadActive() return W.fastReload and W.reloadSpeed > 1 end
    	local function isRifle(candidate)
    		return candidate.Name:lower():gsub("[^%w]", "") == "assaultrifle"
    	end
    	local function scanNeeded(candidate)
    		return rateActive() or (reloadActive() and not isRifle(candidate))
    	end
    	local BASE_INTERVAL = 0.1 -- observed client rifle interval, not a server limit
    	local INTERVAL_INDEX = 9 -- verified below against the dump's ten captures

    	local function status(key, value)
    		if stats[key] == value then return end
    		stats[key] = value
    		print("[Vextar/Weapon] " .. key .. ": " .. tostring(value))
    	end
    	local function finite(n)
    		return type(n) == "number" and n == n and math.abs(n) < math.huge
    	end
    	local function values(fn)
    		if type(getValues) ~= "function" then return nil end
    		local ok, result = pcall(getValues, fn)
    		return ok and type(result) == "table" and result or nil
    	end
    	local function has(t, item)
    		if not t or item == nil then return false end
    		for _, v in pairs(t) do if v == item then return true end end
    		return false
    	end
    	local function remotes()
    		local voxel = RS:FindFirstChild("Voxel")
    		local folder = voxel and voxel:FindFirstChild("Remotes")
    		local fire = folder and folder:FindFirstChild("FireRifle")
    		local reload = folder and folder:FindFirstChild("ReloadRifle")
    		if fire and reload and fire:IsA("RemoteEvent") and reload:IsA("RemoteEvent") then
    			return fire, reload
    		end
    	end
    	local function equipped()
    		local char = LP.Character
    		return char and char:FindFirstChildOfClass("Tool")
    	end
    	local function matches(fn, candidate, fire, reload)
    		local v = values(fn)
    		if not v then return false end
    		-- Exact capture shape from the supplied held-step closure. Fail closed
    		-- if this build or executor uses a different layout.
    		local count = 0
    		for k in pairs(v) do
    			if type(k) ~= "number" or k % 1 ~= 0 or k < 1 or k > 10 then return false end
    			count = count + 1
    		end
    		if count ~= 10 or not finite(v[1]) or type(v[2]) ~= "table"
    			or type(v[3]) ~= "table" or type(v[4]) ~= "boolean"
    			or type(v[5]) ~= "boolean" or not finite(v[6])
    			or type(v[7]) ~= "function" or not finite(v[8])
    			or not finite(v[9]) or type(v[10]) ~= "function" then return false end
    		if type(v[2].cool) ~= "function" or type(v[2].shot) ~= "function"
    			or type(v[3].ready) ~= "function" then return false end
    		local shoot, startReload = values(v[10]), values(v[7])
    		return has(shoot, fire) and has(shoot, candidate)
    			and has(shoot, v[2]) and has(shoot, v[3])
    			and has(startReload, reload) and has(startReload, candidate)
    			and has(startReload, v[3]), v
    	end
    	local function scan(candidate, epoch)
    		local fire, reload = remotes()
    		if not fire then return nil, "waiting for rifle remotes" end
    		if type(getgc) ~= "function" or type(getValues) ~= "function" then
    			return nil, "GC/upvalue APIs unavailable"
    		end
    		local objects = getgc()
    		if type(objects) ~= "table" then return nil, "GC returned no table" end
    		local result
    		local sliceStart = os.clock()
    		local count = 0
    		local function cancelled()
    			return stopped or epoch ~= scanEpoch or tool ~= candidate or not scanNeeded(candidate)
    		end
    		if cancelled() then return nil, "scan cancelled" end
    		for _, fn in pairs(objects) do
    			count = count + 1
    			if count % 32 == 0 and os.clock() - sliceStart >= SCAN_BUDGET then
    				task.wait()
    				if cancelled() or equipped() ~= candidate then return nil, "scan cancelled" end
    				sliceStart = os.clock()
    			end
    			if type(fn) == "function" then
    				local ok, source = pcall(function() return getfenv(fn).script end)
    				-- The anonymous callback normally inherits the rifle LocalScript's environment.
    				if not ok or typeof(source) ~= "Instance" or source.Parent == candidate then
    					local good, match, v = pcall(matches, fn, candidate, fire, reload)
    					if good and match then
    						if result and result.fn ~= fn then return nil, "ambiguous rifle callbacks" end
    						result = { fn = fn, shoot = v[10], reload = v[7], observed = v[9] }
    					end
    				end
    			end
    		end
    		if cancelled() or equipped() ~= candidate then return nil, "scan cancelled" end
    		if result then return result end
    		return nil, "verified rifle callback not found"
    	end

    	local function readDeadline(t)
    		local v = values(t.fn)
    		if not v or v[10] ~= t.shoot or v[7] ~= t.reload or not finite(v[INTERVAL_INDEX]) then
    			return nil
    		end
    		return v[INTERVAL_INDEX]
    	end
    	local function writeDeadline(t, deadline)
    		if type(setValue) ~= "function" or not finite(deadline) then return false end
    		local ok = pcall(setValue, t.fn, INTERVAL_INDEX, deadline)
    		return ok and readDeadline(t) == deadline
    	end
    	local function releaseRate(t)
    		if not t then return end
    		-- Restore only our own outstanding write, never a newer game deadline.
    		if t.written and readDeadline(t) == t.written and t.original then
    			if not writeDeadline(t, t.original) then
    				warn("[Vextar/Weapon] unable to restore rifle deadline")
    			end
    		end
    		t.written, t.original, t.lastShot, t.multiplier = nil, nil, nil, nil
    		t.observed = readDeadline(t)
    	end
    	local function updateRate(t, now, current)
    		if not W.rapidFire or W.fireRate <= 1 then
    			if t.written then releaseRate(t) end
    			t.observed = readDeadline(t)
    			status("rapidFire", W.rapidFire and "1x (stock)" or "disabled")
    			return
    		end
    		if type(setValue) ~= "function" then status("rapidFire", "setupvalue unavailable"); return end
    		-- Only move an existing local deadline after the stock callback has
    		-- advanced it. Do not call shoot or send additional RemoteEvents.
    		if current ~= t.observed and current ~= t.written then
    			t.lastShot, t.original, t.written = now, current, nil
    		end
    		if t.lastShot and (current ~= t.written or t.multiplier ~= W.fireRate) then
    			local target = math.min(t.original, t.lastShot + BASE_INTERVAL / W.fireRate)
    			if target < current or (t.written and target ~= current) then
    				if not writeDeadline(t, target) then
    					status("rapidFire", "deadline write failed")
    					t.lastShot, t.original, t.written = nil, nil, nil
    					t.observed = readDeadline(t)
    					return
    				end
    				t.written, current = target, target
    			end
    		end
    		t.observed, t.multiplier = current, W.fireRate
    		status("rapidFire", t.written and "client deadline adjusted" or "waiting for next shot")
    	end

    	local function releaseReload()
    		local r = reloadState
    		reloadState = nil
    		if not r then return end
    		local ok, err = pcall(function()
    			if r.tool:GetAttribute("ReloadScale") == r.applied then
    				r.tool:SetAttribute("ReloadScale", r.raw)
    			end
    		end)
    		if not ok then warn("[Vextar/Weapon] reload restore: " .. tostring(err)) end
    	end
    	local function updateReload(candidate)
    		if not W.fastReload or W.reloadSpeed <= 1 then
    			releaseReload()
    			status("fastReload", W.fastReload and "1x (stock)" or "disabled")
    			return
    		end
    		if reloadState and reloadState.tool ~= candidate then releaseReload() end
    		local r = reloadState
    		local current = candidate:GetAttribute("ReloadScale")
    		-- If a game-side change arrives, adopt it as the new baseline, instead
    		-- of repeatedly multiplying our own previously applied value.
    		if not r or current ~= r.applied then
    			if current ~= nil and (not finite(current) or current <= 0) then
    				reloadState = nil
    				status("fastReload", "invalid stock ReloadScale")
    				return
    			end
    			r = { tool = candidate, raw = current, base = current or 1, applied = current }
    			reloadState = r
    		end
    		local target = r.base / W.reloadSpeed
    		if current ~= target then candidate:SetAttribute("ReloadScale", target) end
    		r.applied = target
    		status("fastReload", "client ReloadScale adjusted")
    	end

    	local function releaseTool()
    		scanEpoch = scanEpoch + 1
    		releaseRate(timing)
    		releaseReload()
    		timing, tool = nil, nil
    		nextScan, nextReload = 0, 0
    	end
    	local function speed(v)
    		return finite(v) and math.clamp(v, 1, 5) or 1
    	end
    	local heartbeat = RunService.Heartbeat:Connect(measured("Weapon.Heartbeat", function()
    		if stopped then return end
    		local rateOn, reloadOn = rateActive(), reloadActive()
    		if not rateOn and not reloadOn then
    			if tool then releaseTool() end
    			return
    		end
    		local candidate = equipped()
    		if candidate ~= tool then
    			releaseTool()
    			tool = candidate
    		end
    		if not candidate then
    			if rateOn then status("rapidFire", "waiting for rifle") end
    			if reloadOn then status("fastReload", "waiting for rifle") end
    			return
    		end
    		local now = os.clock()
    		-- ReloadScale is read directly by the stock rifle controller. It does
    		-- not need a GC scan for the known rifle, nor a write on every frame.
    		if reloadOn and now >= nextReload then
    			nextReload = now + RELOAD_POLL
    			if isRifle(candidate) or timing then
    				local ok, err = pcall(updateReload, candidate)
    				if not ok then status("fastReload", tostring(err)) end
    			else
    				releaseReload()
    				status("fastReload", "waiting for supported rifle")
    			end
    		end
    		if not scanNeeded(candidate) then return end
    		if timing and rateOn then
    			local current = readDeadline(timing)
    			if current == nil then
    				timing = nil
    				nextScan = now + SCAN_RETRY
    				status("rapidFire", "callback changed; retry delayed")
    			else
    				local ok, err = pcall(updateRate, timing, now, current)
    				if not ok then status("rapidFire", tostring(err)) end
    			end
    		end
    		if not timing and not scanning and now >= nextScan then
    			scanning, nextScan = true, now + SCAN_RETRY
    			local epoch = scanEpoch
    			task.spawn(function()
    				local ok, found, reason = pcall(scan, candidate, epoch)
    				scanning = false
    				if stopped or epoch ~= scanEpoch or tool ~= candidate or not scanNeeded(candidate) then return end
    				nextScan = os.clock() + SCAN_RETRY
    				if ok and found then timing = found
    				else
    					local message = ok and reason or tostring(found)
    					if rateActive() then status("rapidFire", message) end
    					if reloadActive() and not isRifle(candidate) then status("fastReload", message) end
    				end
    			end)
    		end
    	end))
    	Vextar.Callbacks.RapidFire = function(on)
    		if stopped then return end
    		local wasActive = rateActive()
    		W.rapidFire = on == true
    		if rateActive() then
    			if not wasActive then nextScan = 0 end
    		else
    			scanEpoch = scanEpoch + 1
    			releaseRate(timing)
    			status("rapidFire", W.rapidFire and "1x (stock)" or "disabled")
    		end
    	end
    	Vextar.Callbacks.FireRate = function(v)
    		local wasActive = rateActive()
    		W.fireRate = speed(v)
    		if rateActive() then
    			if not wasActive then nextScan = 0 end
    		else
    			scanEpoch = scanEpoch + 1
    			releaseRate(timing)
    			status("rapidFire", W.rapidFire and "1x (stock)" or "disabled")
    		end
    	end
    	Vextar.Callbacks.FastReload = function(on)
    		if stopped then return end
    		W.fastReload = on == true
    		nextReload = 0
    		if not reloadActive() then
    			releaseReload()
    			status("fastReload", W.fastReload and "1x (stock)" or "disabled")
    		end
    	end
    	Vextar.Callbacks.ReloadSpeed = function(v)
    		W.reloadSpeed = speed(v)
    		nextReload = 0
    		if not reloadActive() then
    			releaseReload()
    			status("fastReload", W.fastReload and "1x (stock)" or "disabled")
    		end
    	end
    	gui.Destroying:Connect(function()
    		stopped = true
    		W.rapidFire, W.fastReload = false, false
    		heartbeat:Disconnect()
    		releaseTool()
    	end)
    end

end
return M

