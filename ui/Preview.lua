-- Vextar modular: Preview
local M = {}
function M.init(ctx)
    local Players = ctx.Players
    local LP = ctx.LP
    local Vextar = ctx.Vextar
    local T = ctx.T
    local C = ctx.C
    local WHITE = ctx.WHITE
    local CENTER = ctx.CENTER
    local mk = ctx.mk
    local Frame = ctx.Frame
    local GFrame = ctx.GFrame
    local Text = ctx.Text
    local Stroke = ctx.Stroke
    local Round = ctx.Round
    local Grad = ctx.Grad
    local gui = ctx.gui
    local window = ctx.window
    local ESP_PREVIEW_GAP = 8
    local ESP_PREVIEW_W = 200
    local ESP_PREVIEW_H = 480

    local espPreview = GFrame({
    	Name = "ESPPreview",
    	Position = UDim2.new(0, 0, 0, 0),
    	Size = UDim2.fromOffset(ESP_PREVIEW_W, ESP_PREVIEW_H),
    	Visible = false,
    }, gui, C.WinTop, C.WinBot, 90, "WinTop", "WinBot")
    Round(espPreview, 4)
    local espStroke = Stroke(espPreview, Color3.new(1, 1, 1))
    Grad(espStroke, T.AccentLight, T.AccentDark)

    local espTopLine = Frame({ Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = WHITE }, espPreview)
    mk("UIGradient", {
    	Color = ColorSequence.new(T.AccentLight, T.AccentDark),
    	Transparency = NumberSequence.new({
    		NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1),
    	}),
    }, espTopLine)

    local espHead = GFrame({ Position = UDim2.fromOffset(0, 2), Size = UDim2.new(1, 0, 0, 20) }, espPreview, C.HeadTop, C.HeadBot, 90, "HeadTop", "HeadBot")
    Round(espHead, 3)
    GFrame({ Position = UDim2.fromOffset(0, 3), Size = UDim2.new(0, 2, 1, -6) }, espHead, T.AccentLight, T.AccentDark, 90, "AccentLight", "AccentDark")
    Text({ Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -10, 1, 0), Text = "ESP Preview" }, espHead, "Text")

    local espBody = Frame({
    	Position = UDim2.fromOffset(6, 28),
    	Size = UDim2.new(1, -12, 1, -34),
    	BackgroundColor3 = C.BodyBot,
    }, espPreview)
    Stroke(espBody, T.Outline, 1, "Outline")
    Round(espBody, 3)

    local viewport = mk("ViewportFrame", {
    	Size = UDim2.fromScale(1, 1),
    	BackgroundTransparency = 1,
    	BorderSizePixel = 0,
    	Ambient = Color3.fromRGB(180, 180, 190),
    	LightColor = Color3.fromRGB(255, 255, 255),
    	LightDirection = Vector3.new(-0.5, -0.8, 1),
    	Active = true,
    }, espBody)
    Round(viewport, 3)

    local vpCam = mk("Camera", { FieldOfView = 35 }, viewport)
    viewport.CurrentCamera = vpCam

    local worldModel = mk("WorldModel", {}, viewport)

    -- Shared health-bar styling for Preview and the existing overlay.
    local function createHealthBar(parent, zIndex)
    	local bg = GFrame({
    		Size = UDim2.fromOffset(3, 0), Visible = false,
    		ZIndex = zIndex, Active = false,
    	}, parent, C.InTop, C.InBot, 90)
    	Stroke(bg, T.Outline, 1)
    	Round(bg, 1)
    	local fill = GFrame({
    		AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
    		Size = UDim2.fromScale(1, 0), Visible = false,
    		ZIndex = zIndex + 1, Active = false,
    	}, bg, Color3.fromRGB(132, 235, 132), Color3.fromRGB(41, 137, 41), 90)
    	Round(fill, 1)
    	return bg, fill, fill:FindFirstChildOfClass("UIGradient")
    end

    local function drawHealthBar(bg, fill, gradient, minX, minY, height, fraction)
    	fraction = math.clamp(fraction, 0, 1)
    	local inset = math.min(3, height * 0.05)
    	bg.Position = UDim2.fromOffset(minX - 6, minY + inset)
    	bg.Size = UDim2.fromOffset(3, math.max(0, height - inset * 2))
    	fill.Size = UDim2.fromScale(1, fraction)
    	local color = Color3.fromRGB(220, 55, 55):Lerp(Color3.fromRGB(80, 220, 80), fraction)
    	local light = color:Lerp(WHITE, 0.22)
    	local dark = color:Lerp(Color3.new(0, 0, 0), 0.35)
    	if gradient.Color.Keypoints[1].Value ~= light then
    		gradient.Color = ColorSequence.new(light, dark)
    	end
    	bg.Visible = true
    	fill.Visible = fraction > 0
    end

    local espSlots = {}
    do
    	local overlay = Frame({ Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, espBody)
    	overlay.ZIndex = 5
    	overlay.Active = false
    	espSlots.Box = mk("Frame", {
    		Position = UDim2.fromOffset(20, 20), Size = UDim2.fromOffset(160, 240),
    		BackgroundTransparency = 1, Visible = false, ZIndex = 5, Active = false,
    	}, overlay)
    	Stroke(espSlots.Box, T.Accent, 1)
    	Round(espSlots.Box, 0)

    	espSlots.Name = Text({
    		Position = UDim2.new(0, 0, 0, 4), Size = UDim2.new(1, 0, 0, 14),
    		TextXAlignment = CENTER, Text = "", Visible = false, ZIndex = 6,
    	}, overlay, "Text")

    	espSlots.HealthBg, espSlots.HealthFill, espSlots.HealthGradient = createHealthBar(overlay, 5)

    	espSlots.Distance = Text({
    		Position = UDim2.new(0, 0, 1, -18), Size = UDim2.new(1, 0, 0, 14),
    		TextXAlignment = CENTER, Text = "", Visible = false, ZIndex = 6,
    	}, overlay, "Text")

    	espSlots.Skeleton = Frame({
    		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
    		Visible = false, ZIndex = 5, Active = false,
    	}, overlay)
    end

    function Vextar._syncEspPreview()
    	local wp = window.Position
    	local ws = window.AbsoluteSize
    	espPreview.Position = UDim2.new(wp.X.Scale, wp.X.Offset + ws.X + ESP_PREVIEW_GAP, wp.Y.Scale, wp.Y.Offset)
    	espPreview.Size = UDim2.fromOffset(ESP_PREVIEW_W, ws.Y)
    end
    Vextar._syncEspPreview()

    local espModel = nil
    local espIdleTrack, previewDestroyed = nil, false
    local dirty, refreshing, generation = true, false, 0

    local function getEspSourceModel()
    	local char = LP.Character
    	if char then
    		local wasArchivable = char.Archivable
    		char.Archivable = true
    		local ok, c = pcall(function() return char:Clone() end)
    		char.Archivable = wasArchivable
    		if ok and c then return c end
    	end
    	local ok, m = pcall(function()
    		return Players:CreateHumanoidModelFromUserId(LP.UserId)
    	end)
    	if ok then return m end
    	return nil
    end

    local function playEspIdle(model)
    	local hum = model:FindFirstChildOfClass("Humanoid")
    	if not hum then return end
    	local animator = hum:FindFirstChildOfClass("Animator")
    	if not animator then
    		animator = Instance.new("Animator")
    		animator.Parent = hum
    	end
    	local anim = Instance.new("Animation")
    	if hum.RigType == Enum.HumanoidRigType.R15 then
    		anim.AnimationId = "rbxassetid://507766666"
    	else
    		anim.AnimationId = "rbxassetid://180435571"
    	end
    	local ok, track = pcall(function()
    		return animator:LoadAnimation(anim)
    	end)
    	if ok and track then
    		track.Looped = true
    		espIdleTrack = track
    		track:Play(0, 1, espPreview.Visible and 1 or 0)
    	end
    end

    local function refreshEspModel()
    	if previewDestroyed or not espPreview.Visible or refreshing or not dirty then return end
    	refreshing, dirty = true, false
    	local epoch = generation
    	if espIdleTrack then espIdleTrack:Stop(); espIdleTrack = nil end
    	if espModel then
    		espModel:Destroy()
    		espModel = nil
    	end
    	local model = getEspSourceModel()
    	refreshing = false
    	if previewDestroyed or epoch ~= generation then
    		if model then model:Destroy() end
    		if not previewDestroyed and espPreview.Visible then task.defer(refreshEspModel) end
    		return
    	end
    	if not model then
    		dirty = true
		warn("[Vextar] esp: model unavailable")
    		return
    	end
    	for _, d in ipairs(model:GetDescendants()) do
    		if d:IsA("BaseScript") or d:IsA("ForceField") or d:IsA("Sound") then
    			d:Destroy()
    		end
    	end
    	local hum = model:FindFirstChildOfClass("Humanoid")
    	if hum then
    		hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
    	end
    	local root = model:FindFirstChild("HumanoidRootPart")
    	if root then
    		root.Anchored = true
    	end
    	model.Parent = worldModel
    	model:PivotTo(CFrame.new(0, 0, 0))

    	local boxCF, boxSize = model:GetBoundingBox()
    	local center = boxCF.Position
    	local aspect = 188 / 446
    	local tangent = math.tan(math.rad(vpCam.FieldOfView / 2))
    	local dist = math.max(boxSize.Y / 2, boxSize.X / (2 * aspect)) / tangent * 1.25 + boxSize.Z / 2
    	vpCam.CFrame = CFrame.lookAt(center + Vector3.new(0, 0, -dist), center)

    	espModel = model
    	playEspIdle(model)
    end

    local function invalidate()
    	generation = generation + 1
    	dirty = true
    	if espPreview.Visible then task.defer(refreshEspModel) end
    end
    local appearanceConnection = LP.CharacterAppearanceLoaded:Connect(invalidate)
    local previewAnimationConnection = espPreview:GetPropertyChangedSignal("Visible"):Connect(function()
    	if espIdleTrack then espIdleTrack:AdjustSpeed(espPreview.Visible and 1 or 0) end
    	if espPreview.Visible then task.defer(refreshEspModel) end
    end)
    gui.Destroying:Connect(function()
    	previewDestroyed = true
    	appearanceConnection:Disconnect(); previewAnimationConnection:Disconnect()
    	if espIdleTrack then espIdleTrack:Stop(); espIdleTrack = nil end
    end)
    window:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() Vextar._syncEspPreview() end)
    window:GetPropertyChangedSignal("Position"):Connect(function() Vextar._syncEspPreview() end)
    return { espPreview = espPreview, espSlots = espSlots, viewport = viewport, vpCam = vpCam,
        createHealthBar = createHealthBar, drawHealthBar = drawHealthBar, getModel = function() return espModel end }
end
return M

