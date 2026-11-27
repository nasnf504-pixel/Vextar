local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LP = Players.LocalPlayer

local Movement = {}
local S -- ссылка на State.Movement, ставится в init

local function getHumanoid()
	local char = LP.Character
	if not char then return nil end
	return char:FindFirstChildOfClass("Humanoid")
end

local function applyWalkSpeed()
	local hum = getHumanoid()
	if not hum then return end
	hum.WalkSpeed = S.walkspeedEnabled and S.walkspeedValue or 16
end

local function applyJumpPower()
	local hum = getHumanoid()
	if not hum then return end
	local useJumpHeight = hum.UseJumpPower == false
	if useJumpHeight then
		hum.JumpHeight = S.jumpPowerEnabled and (S.jumpPowerValue / 5) or 7.2
	else
		hum.JumpPower = S.jumpPowerEnabled and S.jumpPowerValue or 50
	end
end

function Movement.init(Vextar, State)
	S = State.Movement

	Vextar.Callbacks.WalkSpeedEnabled = function(on)
		S.walkspeedEnabled = on
		applyWalkSpeed()
	end
	Vextar.Callbacks.WalkSpeedValue = function(v)
		S.walkspeedValue = v
		if S.walkspeedEnabled then applyWalkSpeed() end
	end

	Vextar.Callbacks.JumpPowerEnabled = function(on)
		S.jumpPowerEnabled = on
		applyJumpPower()
	end
	Vextar.Callbacks.JumpPowerValue = function(v)
		S.jumpPowerValue = v
		if S.jumpPowerEnabled then applyJumpPower() end
	end

	Vextar.Callbacks.NoClip = function(on)
		S.noClip = on
	end

	RunService.Stepped:Connect(function()
		if not S.noClip then return end
		local char = LP.Character
		if not char then return end
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") and part.CanCollide then
				part.CanCollide = false
			end
		end
	end)

	LP.CharacterAdded:Connect(function()
		task.wait(1)
		applyWalkSpeed()
		applyJumpPower()
	end)

	print("[Vextar] movement module loaded")
end

return Movement
