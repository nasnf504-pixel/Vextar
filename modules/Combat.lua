-- Vextar modular: Combat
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
    	local A = {
    		enabled = false, draw = false, fov = 0, smoothing = 1,
    		hitbox = "Head", teamCheck = false, wallCheck = false,
    		color = Color3.fromRGB(205, 70, 70),
    	}
    	local hitboxes = {
    		Head = { "Head" },
    		Chest = { "UpperTorso", "Torso", "HumanoidRootPart" },
    		Stomach = { "LowerTorso", "Torso", "HumanoidRootPart" },
    		["Closest Part"] = {
    			"Head", "UpperTorso", "LowerTorso", "Torso", "HumanoidRootPart",
    			"LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm",
    			"LeftHand", "RightHand", "LeftUpperLeg", "RightUpperLeg",
    			"LeftLowerLeg", "RightLowerLeg", "LeftFoot", "RightFoot",
    			"Left Arm", "Right Arm", "Left Leg", "Right Leg",
    		},
    	}
    	local fovGui = mk("ScreenGui", {
    		Name = "VextarCombatOverlay", ResetOnSpawn = false, IgnoreGuiInset = true,
    		DisplayOrder = gui.DisplayOrder - 2, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    		Enabled = false,
    	}, gui.Parent)
    	local ring = Frame({
    		Name = "FOV", AnchorPoint = Vector2.new(0.5, 0.5),
    		Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(0, 0),
    		BackgroundTransparency = 1, Active = false, Visible = false,
    	}, fovGui)
    	mk("UICorner", { CornerRadius = UDim.new(0.5, 0) }, ring)
    	local ringStroke = Stroke(ring, A.color, 1)

    	local function drawFov(camera)
    		fovGui.Enabled = A.draw and camera ~= nil and A.fov > 0
    		if not fovGui.Enabled then ring.Visible = false; return end
    		local size = camera.ViewportSize
    		if size.Y <= 0 or A.fov >= 180 then ring.Visible = false; return end
    		local focal = size.Y / (2 * math.tan(math.rad(camera.FieldOfView * 0.5)))
    		local radius = focal * math.tan(math.rad(A.fov * 0.5))
    		-- Once the circumference is outside the viewport there is nothing to draw.
    		if radius > size.Magnitude * 0.5 + 2 or radius < 0.5 then
    			ring.Visible = false
    			return
    		end
    		ring.Size = UDim2.fromOffset(radius * 2, radius * 2)
    		ringStroke.Color = A.color
    		ring.Visible = true
    	end

    	local function sameTeam(player)
    		return A.teamCheck and not LP.Neutral and not player.Neutral
    			and LP.Team ~= nil and player.Team == LP.Team
    	end

    	local function selectTarget(camera, localChar)
    		local origin = camera.CFrame.Position
    		local center = camera.ViewportSize * 0.5
    		local forward = camera.CFrame.LookVector
    		local minDot = math.cos(math.rad(math.min(A.fov, 180) * 0.5))
    		local best, bestScore = nil, math.huge
    		local rayParams
    		if A.wallCheck then
    			rayParams = RaycastParams.new()
    			rayParams.FilterType = Enum.RaycastFilterType.Exclude
    			rayParams.FilterDescendantsInstances = { localChar, camera }
    			rayParams.IgnoreWater = true
    		end
    		local names = hitboxes[A.hitbox] or hitboxes.Head
    		for _, player in ipairs(Players:GetPlayers()) do
    			if player ~= LP and not sameTeam(player) then
    				local char = player.Character
    				local hum = char and char:FindFirstChildOfClass("Humanoid")
    				if hum and hum.Health > 0 then
    					for _, name in ipairs(names) do
    						local part = char:FindFirstChild(name)
    						if part and part:IsA("BasePart") then
    							local delta = part.Position - origin
    							if delta.Magnitude > 0.001 and forward:Dot(delta.Unit) >= minDot then
    								local point, onScreen = camera:WorldToViewportPoint(part.Position)
    								if onScreen and point.Z > 0 then
    									local score = (Vector2.new(point.X, point.Y) - center).Magnitude
    									if score < bestScore then
    										local obstruction = rayParams and workspace:Raycast(origin, delta, rayParams)
    										if not obstruction or obstruction.Instance:IsDescendantOf(char) then
    											best, bestScore = part, score
    										end
    									end
    								end
    							end
    							if A.hitbox ~= "Closest Part" then break end
    						end
    					end
    				end
    			end
    		end
    		return best
    	end

    	local callbacks = Vextar.Callbacks
    	callbacks.AimbotEnabled = function(on) A.enabled = on == true end
    	callbacks.AimbotFOV = function(v) A.fov = math.clamp(v, 0, 360) end
    	callbacks.AimbotSmoothing = function(v) A.smoothing = math.clamp(v, 1, 30) end
    	callbacks.AimbotHitbox = function(v) if hitboxes[v] then A.hitbox = v end end
    	callbacks.AimbotTeamCheck = function(on) A.teamCheck = on == true end
    	callbacks.AimbotWallCheck = function(on) A.wallCheck = on == true end
    	callbacks.AimbotDrawFOV = function(on) A.draw = on == true end
    	callbacks.AimbotFOVColor = function(color) A.color = color end

    	-- Late camera update for controlled testing of the game's FPS camera.
    	-- Set debugAim to false to disable diagnostic output.
    	local debugAim = true
    	local lastStatus, lastLog = nil, -math.huge
    	local function reportAim(status, camera)
    		if not debugAim or status == lastStatus then return end
    		local now = os.clock()
    		if now - lastLog < 1 then return end
    		lastStatus, lastLog = status, now
    		print(string.format("[Vextar/Aim] %s | Camera=%s | FOV=%.1f",
    			status, camera and camera.CameraType.Name or "none", A.fov))
    	end

    	local renderName = "VextarCombat_" .. game:GetService("HttpService"):GenerateGUID(false)
    	local aimPriority = Enum.RenderPriority.Last.Value + 1
    	RunService:BindToRenderStep(renderName, aimPriority, measured("Combat.Camera", function(dt)
    		local camera = workspace.CurrentCamera
    		drawFov(camera)
    		if not A.enabled then
    			if lastStatus then reportAim("disabled", camera) end
    			return
    		end
    		if not camera then reportAim("no camera", camera); return end
    		if A.fov <= 0 then reportAim("FOV is zero", camera); return end
    		if Vextar.Listening or UIS:GetFocusedTextBox() then
    			reportAim("input paused", camera)
    			return
    		end
    		local char = LP.Character
    		local hum = char and char:FindFirstChildOfClass("Humanoid")
    		if not hum or hum.Health <= 0 then
    			reportAim("no living local Humanoid", camera)
    			return
    		end
    		local target = selectTarget(camera, char)
    		if not target then reportAim("no valid target", camera); return end
    		local current = camera.CFrame
    		if (target.Position - current.Position).Magnitude <= 0.001 then
    			reportAim("target at camera origin", camera)
    			return
    		end
    		local goal = CFrame.lookAt(current.Position, target.Position)
    		local alpha = A.smoothing <= 1 and 1 or (1 - math.exp(-math.max(dt, 0) * 60 / A.smoothing))
    		camera.CFrame = current:Lerp(goal, math.clamp(alpha, 0, 1))
    		reportAim("camera updated", camera)
    	end))
    	gui.Destroying:Connect(function()
    		RunService:UnbindFromRenderStep(renderName)
    		fovGui:Destroy()
    	end)
    	Vextar.Combat = A
    end

    --// ============================================================
    --// Combat: Voxel Wars Assault Rifle (dump-matched)
    --// ============================================================
    do
    	local RS = game:GetService("ReplicatedStorage")
    	local CFG = {
    		enabled = false, fov = 160, hitChance = 85, headChance = 55,
    		wallcheck = true, players = true, bots = true,
    		drawFov = false, fovColor = Color3.fromRGB(205, 70, 70),
    	}
    	local W = { noRecoil = false, noSpread = false }
    	local stats = { calls = 0, redirected = 0, last = "idle", error = nil,
    		recoil = "disabled", spread = "disabled", silent = "disabled" }
    	local destroyed, scanning, installed = false, false, false
    	local fireRifle, currentTool, readyTool
    	local lastScan = -math.huge
    	local lastDiagnostic = -math.huge
    	local trackedRecoil = setmetatable({}, { __mode = "k" })
    	local coneHooks, shotHooks, stepHooks = {}, {}, {}
    	local readyCone, readyRecoil = false, false
    	local getUpvalues = (debug and debug.getupvalues) or getupvalues
    	local params = RaycastParams.new()
    	params.FilterType = Enum.RaycastFilterType.Exclude
    	params.IgnoreWater = true
    	local rng = Random.new()

    	-- The existing FOV overlay is kept unchanged.
    	local silentFovGui = mk("ScreenGui", {
    		Name = "VextarSilentFOVOverlay", ResetOnSpawn = false, IgnoreGuiInset = true,
    		DisplayOrder = gui.DisplayOrder - 1, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    		Enabled = false,
    	}, gui.Parent)
    	local silentRing = Frame({
    		Name = "FOV", AnchorPoint = Vector2.new(0.5, 0.5),
    		Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(0, 0),
    		BackgroundTransparency = 1, Active = false, Visible = false,
    	}, silentFovGui)
    	mk("UICorner", { CornerRadius = UDim.new(0.5, 0) }, silentRing)
    	local silentRingStroke = Stroke(silentRing, CFG.fovColor, 1)
    	local function updateSilentFov()
    		local visible = CFG.drawFov and CFG.fov > 0 and workspace.CurrentCamera ~= nil
    		silentRing.Size = UDim2.fromOffset(CFG.fov * 2, CFG.fov * 2)
    		silentRingStroke.Color = CFG.fovColor
    		silentRing.Visible = visible
    		silentFovGui.Enabled = visible
    	end
    	local silentCameraConnection = workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(updateSilentFov)
    	updateSilentFov()

    	local function status(key, value)
    		if stats[key] == value then return end
    		stats[key] = value
    		print("[Vextar/Weapon] " .. key .. ": " .. tostring(value))
    	end

    	local function resolveRemote()
    		local voxel = RS:FindFirstChild("Voxel")
    		local remotes = voxel and voxel:FindFirstChild("Remotes")
    		local remote = remotes and remotes:FindFirstChild("FireRifle")
    		fireRifle = remote and remote:IsA("RemoteEvent") and remote or nil
    		return fireRifle
    	end

    	-- Dot-call Instance methods here: do not overwrite the active __namecall
    	-- method while processing FireServer in executors without setnamecallmethod.
    	local function validPart(model, name)
    		local part = model.FindFirstChild(model, name)
    		return part and part.IsA(part, "BasePart") and part or nil
    	end
    	local function targetPart(model, head)
    		if head then
    			local part = validPart(model, "Head")
    			if part then return part end
    		end
    		return validPart(model, "UpperTorso") or validPart(model, "Torso")
    			or validPart(model, "LowerTorso") or validPart(model, "HumanoidRootPart")
    			or validPart(model, "Head")
    	end
    	local function visibleFrom(origin, part, model)
    		local delta = part.Position - origin
    		if delta.Magnitude < 0.001 then return false end
    		local hit = workspace.Raycast(workspace, origin, delta, params)
    		return not hit or hit.Instance.IsDescendantOf(hit.Instance, model)
    	end
    	local function pickTarget(muzzle, head)
    		local camera, char = workspace.CurrentCamera, LP.Character
    		if not camera or not char or CFG.fov <= 0 then return nil end
    		local hum = char.FindFirstChildOfClass(char, "Humanoid")
    		if not hum or hum.Health <= 0 then return nil end
    		local origin = camera.CFrame.Position
    		local center = camera.ViewportSize * 0.5
    		local best, bestDistance = nil, CFG.fov
    		params.FilterDescendantsInstances = { char, camera }
    		local function consider(model, isBot)
    			if not model or model == char or not model.IsA(model, "Model") then return end
    			local h = model.FindFirstChildOfClass(model, "Humanoid")
    			if model.GetAttribute(model, "Protected") == true or model.GetAttribute(model, "Alive") == false then return end
    			if (not isBot and not h) or (h and h.Health <= 0) then return end
    			local part = targetPart(model, head)
    			if not part then return end
    			local point = part.Position
    			if (point - origin).Magnitude > 500 or (point - muzzle).Magnitude > 500 then return end
    			local projected, onScreen = camera.WorldToViewportPoint(camera, point)
    			if not onScreen or projected.Z <= 0 then return end
    			local distance = (Vector2.new(projected.X, projected.Y) - center).Magnitude
    			if distance > bestDistance then return end
    			if CFG.wallcheck and (not visibleFrom(origin, part, model)
    				or not visibleFrom(muzzle, part, model)) then return end
    			best, bestDistance = part, distance
    		end
    		local gameState = RS.FindFirstChild(RS, "Game")
    		local gunGame = gameState ~= nil and gameState.GetAttribute(gameState, "GunGame") == true
    		local myTeam = not LP.Neutral and LP.Team and LP.Team.Name or nil
    		if CFG.players then
    			for _, player in ipairs(Players.GetPlayers(Players)) do
    				local sameTeam = not gunGame and myTeam ~= nil and player.Team ~= nil and player.Team.Name == myTeam
    				if player ~= LP and not sameTeam then consider(player.Character, false) end
    			end
    		end
    		-- BotRigs/Team is retained from the original core.lua; not in the rifle dump.
    		if CFG.bots then
    			local rigs = workspace.FindFirstChild(workspace, "BotRigs")
    			if rigs then
    				for _, model in ipairs(rigs.GetChildren(rigs)) do
    					local team = model.GetAttribute(model, "Team")
    					if gunGame or myTeam == nil or team ~= myTeam then
    						consider(model, true)
    					end
    				end
    			end
    		end
    		return best, origin
    	end

    	local function redirectRifle(args)
    		-- FireRifle(muzzle, direction, serverTime, referenceDirection, cone)
    		-- Only the five-argument signature observed in the supplied dump is handled.
    		if args.n ~= 5 or typeof(args[1]) ~= "Vector3" or typeof(args[2]) ~= "Vector3"
    			or type(args[3]) ~= "number" or typeof(args[4]) ~= "Vector3" or type(args[5]) ~= "number" then
    			return false, "unexpected FireRifle signature"
    		end
    		if CFG.hitChance <= 0 or rng.NextNumber(rng, 0, 100) >= CFG.hitChance then
    			return false, "hit chance"
    		end
    		local head = CFG.headChance > 0 and rng.NextNumber(rng, 0, 100) < CFG.headChance
    		local part, origin = pickTarget(args[1], head)
    		if not part then return false, "no valid target" end
    		local point = part.Position
    		local delta, reference = point - args[1], point - origin
    		if delta.Magnitude < 0.001 or reference.Magnitude < 0.001 then return false, "zero direction" end
    		-- Both directions in the dump are post-drop directions. No invented speed,
    		-- gravity constant or sniper/shotgun protocol. Keep time, muzzle and cone.
    		args[2], args[4] = delta.Unit, reference.Unit
    		return true, "redirected"
    	end

    	local function installSilent()
    		if installed then return end
    		assert(type(hookmetamethod) == "function" and type(newcclosure) == "function"
    			and type(getnamecallmethod) == "function", "namecall hook APIs unavailable")
    		local old
    		old = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
    			if not destroyed and CFG.enabled and self == fireRifle and getnamecallmethod() == "FireServer" then
    				stats.calls = stats.calls + 1
    				local args = table.pack(...)
    				local ok, changed, reason = pcall(redirectRifle, args)
    				if type(setnamecallmethod) == "function" then pcall(setnamecallmethod, "FireServer") end
    				if ok then
    					stats.last = reason
    					if changed then
    						stats.redirected = stats.redirected + 1
    						return old(self, table.unpack(args, 1, args.n))
    					end
    				else
    					stats.error = tostring(changed)
    				end
    			end
    			return old(self, ...)
    		end))
    		installed = true
    	end

    	local function upvalues(fn)
    		if type(getUpvalues) ~= "function" then return nil end
    		local ok, values = pcall(getUpvalues, fn)
    		return ok and type(values) == "table" and values or nil
    	end
    	local function recoilObject(value)
    		if type(value) ~= "table" then return false end
    		local ok, valid = pcall(function()
    			return type(value.pitch) == "number" and type(value.yaw) == "number"
    				and type(value.shot) == "function" and type(value.step) == "function" and type(value.cool) == "function"
    		end)
    		return ok and valid
    	end
    	local function isCone(fn, tool)
    		local values = upvalues(fn)
    		if not values then return false end
    		local hasTool, hasViewmodel = false, false
    		for _, value in pairs(values) do
    			if value == tool then hasTool = true end
    			if type(value) == "table" then
    				local ok, matched = pcall(function()
    					return type(value.hipBloom) == "function" and type(value.hipSpread) == "function"
    				end)
    				if ok and matched then hasViewmodel = true end
    			end
    		end
    		return hasTool and hasViewmodel
    	end
    	local function installCone(fn)
    		if coneHooks[fn] then return end
    		local old
    		old = hookfunction(fn, newcclosure(function(...)
    			if not destroyed and W.noSpread then return 0 end
    			return old(...)
    		end))
    		coneHooks[fn] = true
    	end
    	local function zeroRecoil(object)
    		return pcall(function() object.pitch = 0; object.yaw = 0 end)
    	end
    	local function recoilActive(object)
    		return not destroyed and W.noRecoil and trackedRecoil[object] == true
    	end
    	local function installRecoil(object)
    		local shot, step = object.shot, object.step
    		trackedRecoil[object] = true
    		if not shotHooks[shot] then
    			local oldShot
    			oldShot = hookfunction(shot, newcclosure(function(self, ...)
    				if recoilActive(self) and zeroRecoil(self) then return end
    				return oldShot(self, ...)
    			end))
    			shotHooks[shot] = true
    		end
    		if not stepHooks[step] then
    			local oldStep
    			oldStep = hookfunction(step, newcclosure(function(self, ...)
    				if recoilActive(self) then
    					-- Let the existing recoil state decay, but do not apply its camera rotation.
    					oldStep(self, ...)
    					zeroRecoil(self)
    					return 0, 0, 0
    				end
    				return oldStep(self, ...)
    			end))
    			stepHooks[step] = true
    		end
    		zeroRecoil(object)
    	end

    	local function inspectShoot(fn, tool, remote)
    		local values = upvalues(fn)
    		if not values then return nil end
    		local hasRemote, hasTool, recoil, cone = false, false, nil, nil
    		for _, value in pairs(values) do
    			if value == remote then hasRemote = true end
    			if value == tool then hasTool = true end
    			if recoilObject(value) then recoil = value end
    		end
    		if not hasRemote or not hasTool or not recoil then return nil end
    		for _, value in pairs(values) do
    			if type(value) == "function" and isCone(value, tool) then cone = value; break end
    		end
    		if cone then return recoil, cone end
    		return nil
    	end

    	local function scanWeapon(tool, remote)
    		assert(type(getgc) == "function" and type(getUpvalues) == "function"
    			and type(hookfunction) == "function" and type(newcclosure) == "function", "GC/upvalue/function hook APIs unavailable")
    		local objects = getgc()
    		for _, fn in pairs(objects) do
    			if destroyed then return end
    			if type(fn) == "function" then
    				local ok, source = pcall(function() return getfenv(fn).script end)
    				if not ok then source = nil end
    				local matches = typeof(source) == "Instance" and source.Parent == tool
    				if not matches and debug and type(debug.info) == "function" then
    					local nameOK, name = pcall(debug.info, fn, "n")
    					matches = nameOK and name == "shoot"
    				end
    				if matches then
    					local object, cone = inspectShoot(fn, tool, remote)
    					if object and cone then
    						if W.noRecoil then
    							local good, err = pcall(installRecoil, object)
    							readyRecoil = good
    							status("recoil", good and "hook ready" or tostring(err))
    						end
    						if W.noSpread then
    							local good, err = pcall(installCone, cone)
    							readyCone = good
    							status("spread", good and "hook ready" or tostring(err))
    						end
    						readyTool = tool
    						return true
    					end
    				end
    			end
    		end
    		return false
    	end

    	local function refresh()
    		if destroyed or scanning then return end
    		local remote = resolveRemote()
    		if CFG.enabled then
    			if remote then
    				local ok, err = pcall(installSilent)
    				status("silent", ok and "hook ready" or tostring(err))
    			else status("silent", "waiting for FireRifle") end
    		end
    		if not W.noRecoil and not W.noSpread then return end
    		if not currentTool or not remote then
    			if W.noRecoil then status("recoil", "waiting for rifle") end
    			if W.noSpread then status("spread", "waiting for rifle") end
    			return
    		end
    		if readyTool == currentTool and (not W.noRecoil or readyRecoil) and (not W.noSpread or readyCone) then return end
    		scanning = true
    		local tool = currentTool
    		task.spawn(function()
    			local ok, found = pcall(scanWeapon, tool, remote)
    			if not destroyed and (not ok or not found) then
    				local reason = ok and "verified rifle closure not found" or tostring(found)
    				if W.noRecoil then status("recoil", reason) end
    				if W.noSpread then status("spread", reason) end
    			end
    			scanning = false
    		end)
    	end

    	local heartbeat = RunService.Heartbeat:Connect(measured("Combat.Heartbeat", function()
    		if destroyed or not (CFG.enabled or W.noRecoil or W.noSpread) then return end
    		local char = LP.Character
    		local tool = char and char:FindFirstChildOfClass("Tool")
    		if tool ~= currentTool then
    			currentTool, readyTool = tool, nil
    			readyCone, readyRecoil = false, false
    			lastScan = -math.huge
    		end
    		local now = os.clock()
    		if CFG.enabled and now - lastDiagnostic >= 2 then
    			lastDiagnostic = now
    			print(string.format("[Vextar/Silent] status=%s | calls=%d | redirected=%d | last=%s | error=%s",
    				tostring(stats.silent), stats.calls, stats.redirected, tostring(stats.last), tostring(stats.error)))
    		end
    		if now - lastScan >= 2 then
    			lastScan = now
    			refresh()
    		end
    	end))

    	local callbacks = Vextar.Callbacks
    	callbacks.SilentEnabled = function(on)
    		if destroyed then return end
    		CFG.enabled = on == true
    		stats.calls, stats.redirected, stats.error = 0, 0, nil
    		stats.last = CFG.enabled and "enabled" or "disabled"
    		if CFG.enabled then lastScan = -math.huge else status("silent", "disabled") end
    	end
    	callbacks.SilentFOV = function(v) CFG.fov = math.clamp(v, 0, 500); updateSilentFov() end
    	callbacks.SilentDrawFOV = function(on) CFG.drawFov = on == true; updateSilentFov() end
    	callbacks.SilentFOVColor = function(color) CFG.fovColor = color; updateSilentFov() end
    	callbacks.SilentHitChance = function(v) CFG.hitChance = math.clamp(v, 0, 100) end
    	callbacks.SilentHeadChance = function(v) CFG.headChance = math.clamp(v, 0, 100) end
    	callbacks.SilentWallCheck = function(on) CFG.wallcheck = on == true end
    	callbacks.SilentPlayers = function(on) CFG.players = on == true end
    	callbacks.SilentBots = function(on) CFG.bots = on == true end
    	callbacks.NoRecoil = function(on)
    		if destroyed then return end
    		W.noRecoil = on == true
    		if W.noRecoil then
    			for object in pairs(trackedRecoil) do zeroRecoil(object) end
    			readyRecoil = false
    			lastScan = -math.huge
    		else status("recoil", "disabled") end
    	end
    	callbacks.NoSpread = function(on)
    		if destroyed then return end
    		W.noSpread = on == true
    		if W.noSpread then readyCone = false; lastScan = -math.huge
    		else status("spread", "disabled") end
    	end
    	gui.Destroying:Connect(function()
    		destroyed = true
    		CFG.enabled, W.noRecoil, W.noSpread = false, false, false
    		heartbeat:Disconnect()
    		silentCameraConnection:Disconnect()
    		silentFovGui:Destroy()
    		table.clear(trackedRecoil)
    		-- Hooks remain transparent pass-throughs after shutdown. Do not remove
    		-- someone else's later hook from the same function/metamethod chain.
    	end)
    	Vextar.Silent = CFG
    	Vextar.SilentDiagnostics = stats
    	Vextar.Weapon = W
    	Vextar.WeaponDiagnostics = stats
    end

end
return M
