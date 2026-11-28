-- Vextar modular: Movement
local M = {}
function M.init(ctx)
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
    	local State = {
    		Movement = {
    			walkspeedEnabled = false,
    			walkspeedValue = 16,
    			jumpPowerEnabled = false,
    			jumpPowerValue = 50,
    			noClip = false,
    		},
    	}
    	local Movement = {}
    	local S = State.Movement
    	local changedParts = {}

    	local function getHumanoid()
    		local char = LP.Character
    		return char and char:FindFirstChildOfClass("Humanoid")
    	end

    	-- CFrame movement: add only the speed above the game's normal WalkSpeed.
    	-- Leave Humanoid.WalkSpeed under the game's control.
    	local speedConnection
    	local speedCast = RaycastParams.new()
    	speedCast.FilterType = Enum.RaycastFilterType.Exclude
    	speedCast.RespectCanCollide = true

    	local function speedStep(dt)
    		if not S.walkspeedEnabled then return end
    		local char = LP.Character
    		if not char then return end
    		local hum = char:FindFirstChildOfClass("Humanoid")
    		local root = char:FindFirstChild("HumanoidRootPart")
    		if not hum or not root or not root:IsA("BasePart") then return end
    		if hum.Health <= 0 or hum.SeatPart or hum.Sit or hum.PlatformStand or root.Anchored then return end
    		local state = hum:GetState()
    		if state == Enum.HumanoidStateType.Climbing or state == Enum.HumanoidStateType.Swimming then return end

    		local move = hum.MoveDirection
    		local horizontal = Vector3.new(move.X, 0, move.Z)
    		if horizontal.Magnitude < 0.001 then return end
    		local extra = math.max(0, S.walkspeedValue - hum.WalkSpeed)
    		if extra <= 0 then return end
    		local delta = horizontal * extra * math.clamp(dt, 0, 0.05)
    		local distance = delta.Magnitude
    		if distance < 0.001 then return end

    		-- Sweep the root volume to avoid advancing straight through walls.
    		if not S.noClip then
    			speedCast.FilterDescendantsInstances = { char }
    			speedCast.CollisionGroup = root.CollisionGroup
    			local size = root.Size * Vector3.new(0.9, 0.6, 0.9)
    			local hit = workspace:Blockcast(root.CFrame, size, delta, speedCast)
    			if hit then
    				delta = delta.Unit * math.max(0, hit.Distance - 0.05)
    			end
    		end
    		if delta.Magnitude > 0.001 then
    			root.CFrame = root.CFrame + delta
    		end
    	end

    	local function stopWalkSpeed()
    		if speedConnection then
    			speedConnection:Disconnect()
    			speedConnection = nil
    		end
    	end

    	local function applyWalkSpeed()
    		if S.walkspeedEnabled then
    			if not speedConnection then
    				speedConnection = RunService.Heartbeat:Connect(function(dt)
                        ctx.profiler:Measure("Movement.Speed", speedStep, dt)
                    end)
    			end
    		else
    			stopWalkSpeed()
    		end
    	end

    	gui.Destroying:Connect(function()
    		S.walkspeedEnabled = false
    		stopWalkSpeed()
    	end)

    	local function applyJumpPower()
    		local hum = getHumanoid()
    		if not hum then return end
    		if hum.UseJumpPower == false then
    			hum.JumpHeight = S.jumpPowerEnabled and (S.jumpPowerValue / 5) or 7.2
    		else
    			hum.JumpPower = S.jumpPowerEnabled and S.jumpPowerValue or 50
    		end
    	end

    	local function restoreCollision()
    		for part, originalValue in pairs(changedParts) do
    			if part.Parent then part.CanCollide = originalValue end
    		end
    		table.clear(changedParts)
    	end

    	function Movement.init(ui, state)
    		S = state.Movement
    		ui.Callbacks.WalkSpeedEnabled = function(on)
    			S.walkspeedEnabled = on
    			applyWalkSpeed()
    		end
    		ui.Callbacks.WalkSpeedValue = function(v)
    			S.walkspeedValue = v
    			if S.walkspeedEnabled then applyWalkSpeed() end
    		end
    		ui.Callbacks.JumpPowerEnabled = function(on)
    			S.jumpPowerEnabled = on
    			applyJumpPower()
    		end
    		ui.Callbacks.JumpPowerValue = function(v)
    			S.jumpPowerValue = v
    			if S.jumpPowerEnabled then applyJumpPower() end
    		end
    		ui.Callbacks.NoClip = function(on)
    			S.noClip = on
    			if not on then restoreCollision() end
    		end
    		RunService.Stepped:Connect(function()
    			if not S.noClip then return end
    			local char = LP.Character
    			if not char then return end
    			for _, part in ipairs(char:GetDescendants()) do
    				if part:IsA("BasePart") and part.CanCollide then
    					if changedParts[part] == nil then changedParts[part] = part.CanCollide end
    					part.CanCollide = false
    				end
    			end
    		end)
    		LP.CharacterRemoving:Connect(restoreCollision)
    		LP.CharacterAdded:Connect(function(char)
    			char:WaitForChild("Humanoid", 10)
    			if LP.Character ~= char then return end
    			if S.walkspeedEnabled then applyWalkSpeed() end
    			if S.jumpPowerEnabled then applyJumpPower() end
    		end)
    		print("[Vextar] movement module loaded")
    	end

    	Movement.init(Vextar, State)
    	Vextar.State = State
    	Vextar.Modules = { Movement = Movement }
    end

end
return M

