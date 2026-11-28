-- Vextar modular: Visual
local M = {}
function M.init(ctx, preview)
    local Players = ctx.Players
    local LP = ctx.LP
    local RunService = ctx.RunService
    local UIS = ctx.UIS
    local Vextar = ctx.Vextar
    local WHITE = ctx.WHITE
    local CENTER = ctx.CENTER
    local Frame = ctx.Frame
    local mk = ctx.mk
    local Stroke = ctx.Stroke
    local Text = ctx.Text
    local gui = ctx.gui
    local window = ctx.window
    local espPreview = preview.espPreview
    local espSlots = preview.espSlots
    local viewport = preview.viewport
    local vpCam = preview.vpCam
    local createHealthBar = preview.createHealthBar
    local drawHealthBar = preview.drawHealthBar
    local getModel = preview.getModel
    -- Shared Visual settings for avatar preview and live-player overlay.
    do
    	local P = {
    		enabled = false, boxes = false, skeleton = false, name = false,
    		health = false, distance = false, chams = false, tracer = false, teamCheck = false,
    		style = "2D", tracerFrom = "Top", transparency = 0, textSize = 8,
    		boxColor = WHITE, skeletonColor = WHITE, textColor = WHITE,
    		chamsColor = Color3.fromRGB(255, 60, 60),
    	}
    	local overlay = espSlots.Box.Parent
    	overlay.ClipsDescendants = true
    	local boxStroke = espSlots.Box:FindFirstChildOfClass("UIStroke")
    	local boxLines, boneLines, tracerLines = {}, {}, {}
    	local boxEdges = {
    		{1,2},{2,3},{3,4},{4,1}, {5,6},{6,7},{7,8},{8,5},
    		{1,5},{2,6},{3,7},{4,8},
    	}
    	local signs = {
    		{-1,-1,-1},{1,-1,-1},{1,1,-1},{-1,1,-1},
    		{-1,-1,1},{1,-1,1},{1,1,1},{-1,1,1},
    	}
    	local r15 = {
    		{"Head","UpperTorso"},{"UpperTorso","LowerTorso"},
    		{"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},
    		{"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},
    		{"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},
    		{"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"},
    	}
    	local r6 = {
    		{"Head","Torso"},{"Torso","Left Arm"},{"Torso","Right Arm"},
    		{"Torso","Left Leg"},{"Torso","Right Leg"},
    	}
    	local function hideLines(pool)
    		for _, line in pairs(pool) do line.Visible = false end
    	end
    	local function drawLine(pool, index, a, b, color, z, parent)
    		if not a or not b then return end
    		local d = b - a
    		if d.Magnitude < 0.1 then return end
    		local line = pool[index]
    		if not line then
    			line = Frame({
    				AnchorPoint = Vector2.new(0.5, 0.5), Active = false,
    				BackgroundColor3 = color, ZIndex = z or 6,
    			}, parent or overlay)
    			pool[index] = line
    		end
    		local middle = (a + b) / 2
    		line.Position = UDim2.fromOffset(middle.X, middle.Y)
    		line.Size = UDim2.fromOffset(d.Magnitude, 1)
    		line.Rotation = math.deg(math.atan2(d.Y, d.X))
    		line.BackgroundColor3 = color
    		line.Visible = true
    	end
    	-- ViewportFrame cameras do not reliably report their own render size.
    	local function project(point, size)
    		local p = vpCam.CFrame:PointToObjectSpace(point)
    		local depth = -p.Z
    		if depth <= 0.01 then return nil end
    		local f = size.Y / (2 * math.tan(math.rad(vpCam.FieldOfView / 2)))
    		return Vector2.new(size.X / 2 + p.X * f / depth, size.Y / 2 - p.Y * f / depth)
    	end
    	local function updateVisibility()
    		espPreview.Visible = P.enabled and window.Visible
    	end
    	local function clearOverlay()
    		espSlots.Box.Visible = false
    		espSlots.Name.Visible = false
    		espSlots.HealthBg.Visible = false
    		espSlots.HealthFill.Visible = false
    		espSlots.Distance.Visible = false
    		hideLines(boxLines)
    		hideLines(boneLines)
    		hideLines(tracerLines)
    	end
    	local function drawPreview()
    		if not espPreview.Visible then return end
    		clearOverlay()
    		local espModel = getModel()
    		if not espModel or not espModel.Parent then return end
    		local size = viewport.AbsoluteSize
    		if size.X < 2 or size.Y < 2 then return end
    		local cf, extents = espModel:GetBoundingBox()
    		local half = extents / 2
    		local points = {}
    		local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
    		for i, sign in ipairs(signs) do
    			local p = project(cf:PointToWorldSpace(Vector3.new(half.X * sign[1], half.Y * sign[2], half.Z * sign[3])), size)
    			if not p then return end
    			points[i] = p
    			minX, minY = math.min(minX, p.X), math.min(minY, p.Y)
    			maxX, maxY = math.max(maxX, p.X), math.max(maxY, p.Y)
    		end
    		local w, h = maxX - minX, maxY - minY
    		local middle = (minX + maxX) / 2
    		if P.boxes then
    			if P.style == "3D" then
    				for i, edge in ipairs(boxEdges) do
    					drawLine(boxLines, i, points[edge[1]], points[edge[2]], P.boxColor)
    				end
    			elseif P.style == "Corner" then
    				local dx, dy = w * 0.25, h * 0.25
    				local corners = {
    					{minX,minY,1,1},{maxX,minY,-1,1},
    					{minX,maxY,1,-1},{maxX,maxY,-1,-1},
    				}
    				for i, c in ipairs(corners) do
    					local a = Vector2.new(c[1], c[2])
    					drawLine(boxLines, i*2-1, a, a + Vector2.new(dx*c[3],0), P.boxColor)
    					drawLine(boxLines, i*2, a, a + Vector2.new(0,dy*c[4]), P.boxColor)
    				end
    			else
    				espSlots.Box.Position = UDim2.fromOffset(minX, minY)
    				espSlots.Box.Size = UDim2.fromOffset(w, h)
    				boxStroke.Color = P.boxColor
    				espSlots.Box.Visible = true
    			end
    		end
    		if P.skeleton then
    			local links = espModel:FindFirstChild("UpperTorso") and r15 or r6
    			for i, pair in ipairs(links) do
    				local a, b = espModel:FindFirstChild(pair[1]), espModel:FindFirstChild(pair[2])
    				if a and b and a:IsA("BasePart") and b:IsA("BasePart") then
    					drawLine(boneLines, i, project(a.Position,size), project(b.Position,size), P.skeletonColor, 7)
    				end
    			end
    		end
    		local labelH = P.textSize + 4
    		if P.name then
    			local label = espSlots.Name
    			label.Text = LP.Name
    			label.TextSize = P.textSize
    			label.TextColor3 = P.textColor
    			label.TextStrokeTransparency = 0.4
    			label.Position = UDim2.fromOffset(0, math.max(0, minY-labelH-2))
    			label.Size = UDim2.fromOffset(size.X, labelH)
    			label.Visible = true
    		end
    		if P.health then
    			-- Fixed sample health for visual testing, not a live player overlay.
    			drawHealthBar(espSlots.HealthBg, espSlots.HealthFill, espSlots.HealthGradient, minX, minY, h, 0.75)
    		end
    		if P.distance then
    			local label = espSlots.Distance
    			label.Text = "25 studs"
    			label.TextSize = P.textSize
    			label.TextColor3 = P.textColor
    			label.TextStrokeTransparency = 0.4
    			label.Position = UDim2.fromOffset(0,math.min(size.Y-labelH,maxY+2))
    			label.Size = UDim2.fromOffset(size.X,labelH)
    			label.Visible = true
    		end
    		if P.tracer then
    			local from = Vector2.new(size.X/2, 0)
    			if P.tracerFrom == "Center" then
    				from = size/2
    			elseif P.tracerFrom == "Mouse" then
    				local mouse = UIS:GetMouseLocation() - viewport.AbsolutePosition
    				from = Vector2.new(math.clamp(mouse.X,0,size.X),math.clamp(mouse.Y,0,size.Y))
    			end
    			drawLine(tracerLines, 1, from, Vector2.new(middle,maxY), P.boxColor, 5)
    		end
    	end
    	-- Viewport tint approximates a chams preview without modifying real characters.
    	local function updateTint()
    		viewport.ImageColor3 = P.chams and WHITE:Lerp(P.chamsColor, 1-P.transparency) or WHITE
    	end
    	-- Live renderer for characters.
    	local liveGui = mk("ScreenGui", {
    		Name = "VextarLiveOverlay", ResetOnSpawn = false, IgnoreGuiInset = true,
    		DisplayOrder = gui.DisplayOrder - 1, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    		Enabled = false,
    	}, gui.Parent)
    	local liveLayer = Frame({
    		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
    		Active = false, ClipsDescendants = true,
    	}, liveGui)
    	local records = {}
    	local errorTimes = {}
    	local nextRecordId = 0

    	local function removeRecord(player)
    		errorTimes[player] = nil
    		local record = records[player]
    		if not record then return end
    		if record.highlight then record.highlight:Destroy() end
    		record.group:Destroy()
    		records[player] = nil
    	end

    	local function clearLive()
    		for player in pairs(records) do removeRecord(player) end
    		table.clear(errorTimes)
    		liveGui.Enabled = false
    	end

    	local function newRecord(player)
    		nextRecordId += 1
    		local group = Frame({
    			Name = "ESP_" .. tostring(nextRecordId), Size = UDim2.fromScale(1, 1),
    			BackgroundTransparency = 1, Active = false, Visible = false,
    		}, liveLayer)
    		local box = Frame({BackgroundTransparency = 1, Visible = false, ZIndex = 2}, group)
    		local outline = Stroke(box, P.boxColor, 1)
    		local function label()
    			return Text({
    				Text = "", TextXAlignment = CENTER, TextStrokeTransparency = 0.4,
    				Visible = false, ZIndex = 5,
    			}, group)
    		end
    		local healthBg, healthFill, healthGradient = createHealthBar(group, 3)
    		local record = {
    			group = group, box = box, outline = outline, name = label(), distance = label(),
    			healthBg = healthBg, healthFill = healthFill, healthGradient = healthGradient,
    			boxLines = {}, boneLines = {}, tracerLines = {},
    		}
    		records[player] = record
    		return record
    	end

    	local function hideRecord(record)
    		record.group.Visible = false
    		if record.highlight then record.highlight.Enabled = false end
    	end

    	local function projectLive(camera, point)
    		local p = camera:WorldToViewportPoint(point)
    		if p.Z <= 0.05 then return nil end
    		return Vector2.new(p.X, p.Y)
    	end

    	local function updateLiveHighlight(record, char)
    		if not P.chams then
    			if record.highlight then record.highlight:Destroy(); record.highlight = nil end
    			return
    		end
    		if not record.highlight or record.highlight.Adornee ~= char or not record.highlight.Parent then
    			if record.highlight then record.highlight:Destroy() end
    			record.highlight = mk("Highlight", {
    				Name = "VextarSpectatorHighlight", Adornee = char,
    				DepthMode = Enum.HighlightDepthMode.AlwaysOnTop, OutlineTransparency = 1,
    			}, char)
    		end
    		record.highlight.FillColor = P.chamsColor
    		record.highlight.FillTransparency = P.transparency
    		record.highlight.Enabled = true
    	end

    	-- Use body parts rather than tools/accessories when computing the rig bounds.
    	local bodyNames = { HumanoidRootPart = true }
    	for _, links in ipairs({r6, r15}) do
    		for _, pair in ipairs(links) do
    			bodyNames[pair[1]], bodyNames[pair[2]] = true, true
    		end
    	end
    	local function getRigRoot(char)
    		if not char then return nil end
    		for _, name in ipairs({"HumanoidRootPart", "UpperTorso", "Torso", "Head"}) do
    			local part = char:FindFirstChild(name)
    			if part and part:IsA("BasePart") then return part end
    		end
    		return char.PrimaryPart or char:FindFirstChildWhichIsA("BasePart")
    	end

    	local function rigBounds(char, root)
    		local basis = root.CFrame
    		local lo = Vector3.new(math.huge, math.huge, math.huge)
    		local hi = -lo
    		local count = 0
    		local function include(part)
    			local cf = basis:ToObjectSpace(part.CFrame)
    			local half = part.Size * 0.5
    			local x,y,z,a,b,c,d,e,f,g,h,i = cf:GetComponents()
    			local ex = math.abs(a)*half.X + math.abs(b)*half.Y + math.abs(c)*half.Z
    			local ey = math.abs(d)*half.X + math.abs(e)*half.Y + math.abs(f)*half.Z
    			local ez = math.abs(g)*half.X + math.abs(h)*half.Y + math.abs(i)*half.Z
    			lo = Vector3.new(math.min(lo.X,x-ex), math.min(lo.Y,y-ey), math.min(lo.Z,z-ez))
    			hi = Vector3.new(math.max(hi.X,x+ex), math.max(hi.Y,y+ey), math.max(hi.Z,z+ez))
    			count += 1
    		end
    		for _, part in ipairs(char:GetChildren()) do
    			if part:IsA("BasePart") and bodyNames[part.Name] then include(part) end
    		end
    		if count <= 1 then
    			return char:GetBoundingBox()
    		end
    		return basis * CFrame.new((lo+hi)*0.5), hi-lo
    	end

    	local function isSameTeam(player, char)
    		if not P.teamCheck or LP.Neutral or not LP.Team then return false end
    		if player then return not player.Neutral and player.Team == LP.Team end
    		local team = char:GetAttribute("Team")
    		return team ~= nil and tostring(team) == tostring(LP.Team)
    	end

    	-- Clip edges that cross the near plane instead of discarding the whole rig.
    	local function projectBounds(camera, cf, extents, size)
    		local half = extents * 0.5
    		local corners, depths, points, edges = {}, {}, {}, {}
    		local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
    		local near = 0.06
    		local function add(p)
    			if not p then return end
    			minX, minY = math.min(minX,p.X), math.min(minY,p.Y)
    			maxX, maxY = math.max(maxX,p.X), math.max(maxY,p.Y)
    		end
    		local clipped = false
    		for i, sign in ipairs(signs) do
    			local world = cf:PointToWorldSpace(Vector3.new(half.X*sign[1],half.Y*sign[2],half.Z*sign[3]))
    			corners[i] = world
    			depths[i] = -camera.CFrame:PointToObjectSpace(world).Z
    			if depths[i] >= near then
    				points[i] = projectLive(camera,world)
    				add(points[i])
    			else
    				clipped = true
    			end
    		end
    		if clipped or (P.boxes and P.style == "3D") then
    		for i, edge in ipairs(boxEdges) do
    			local a,b = edge[1],edge[2]
    			local pa,pb = points[a],points[b]
    			local da,db = depths[a],depths[b]
    			if (da >= near) ~= (db >= near) then
    				local t = (near-da)/(db-da)
    				local p = projectLive(camera,corners[a]:Lerp(corners[b],t))
    				if da < near then pa = p else pb = p end
    				add(p)
    			end
    			if P.boxes and P.style == "3D" and pa and pb then edges[i] = {pa,pb} end
    		end
    		end
    		if maxX <= minX or maxY <= minY or maxX < 0 or minX > size.X or maxY < 0 or minY > size.Y then return nil end
    		if clipped then
    			minX, maxX = math.clamp(minX,0,size.X), math.clamp(maxX,0,size.X)
    			minY, maxY = math.clamp(minY,0,size.Y), math.clamp(maxY,0,size.Y)
    		end
    		if maxX <= minX or maxY <= minY then return nil end
    		return minX,minY,maxX,maxY,edges
    	end

    	local function drawLivePlayer(key, char, player, camera, size, localRoot)
    		local record = records[key]
    		local hum = char and char:FindFirstChildOfClass("Humanoid")
    		local root = getRigRoot(char)
    		if not char or not char.Parent or not hum or hum.Health <= 0 or char:GetAttribute("Alive") == false or not root or isSameTeam(player,char) then
    			if record then hideRecord(record) end
    			return
    		end
    		local cf, extents = rigBounds(char,root)
    		local minX,minY,maxX,maxY,edges = projectBounds(camera,cf,extents,size)
    		if not minX then
    			if record then hideRecord(record) end
    			return
    		end
    		local w,h = maxX-minX,maxY-minY
    		record = record or newRecord(key)
    		record.group.Visible = true
    		record.box.Visible = false
    		hideLines(record.boxLines)
    		hideLines(record.boneLines)
    		hideLines(record.tracerLines)
    		local middle = (minX+maxX)/2
    		if P.boxes then
    			if P.style == "3D" then
    				for i, edge in pairs(edges) do
    					drawLine(record.boxLines,i,edge[1],edge[2],P.boxColor,2,record.group)
    				end
    			elseif P.style == "Corner" then
    				local corners = {{minX,minY,1,1},{maxX,minY,-1,1},{minX,maxY,1,-1},{maxX,maxY,-1,-1}}
    				for i,c in ipairs(corners) do
    					local a = Vector2.new(c[1],c[2])
    					drawLine(record.boxLines,i*2-1,a,a+Vector2.new(w*0.25*c[3],0),P.boxColor,2,record.group)
    					drawLine(record.boxLines,i*2,a,a+Vector2.new(0,h*0.25*c[4]),P.boxColor,2,record.group)
    				end
    			else
    				record.box.Position = UDim2.fromOffset(minX,minY)
    				record.box.Size = UDim2.fromOffset(w,h)
    				record.outline.Color = P.boxColor
    				record.box.Visible = true
    			end
    		end
    		if P.skeleton then
    			local links = char:FindFirstChild("UpperTorso") and r15 or r6
    			for i,pair in ipairs(links) do
    				local a,b = char:FindFirstChild(pair[1]),char:FindFirstChild(pair[2])
    				if a and b and a:IsA("BasePart") and b:IsA("BasePart") then
    					drawLine(record.boneLines,i,projectLive(camera,a.Position),projectLive(camera,b.Position),P.skeletonColor,4,record.group)
    				end
    			end
    		end
    		local labelH = P.textSize+4
    		local function updateLabel(label, shown, value, y)
    			label.Visible = shown
    			if not shown then return end
    			label.Text, label.TextSize, label.TextColor3 = value,P.textSize,P.textColor
    			label.Position = UDim2.fromOffset(middle-100,y)
    			label.Size = UDim2.fromOffset(200,labelH)
    		end
    		updateLabel(record.name,P.name,player and player.Name or char.Name,minY-labelH-2)
    		local origin = localRoot and localRoot.Position or camera.CFrame.Position
    		updateLabel(record.distance,P.distance,string.format("%d studs",math.floor((root.Position-origin).Magnitude+0.5)),maxY+2)
    		record.healthBg.Visible = P.health
    		if P.health then
    			local fraction = math.clamp(hum.Health/math.max(hum.MaxHealth,1),0,1)
    			drawHealthBar(record.healthBg, record.healthFill, record.healthGradient, minX, minY, h, fraction)
    		end
    		if P.tracer then
    			local from = Vector2.new(size.X/2,0)
    			if P.tracerFrom == "Center" then from = size/2
    			elseif P.tracerFrom == "Mouse" then from = UIS:GetMouseLocation()-liveLayer.AbsolutePosition end
    			drawLine(record.tracerLines,1,from,Vector2.new(middle,maxY),P.boxColor,1,record.group)
    		end
    		updateLiveHighlight(record,char)
    	end

    	local function drawLive()
    		if not P.enabled then
    			if liveGui.Enabled or next(records) then clearLive() end
    			return
    		end
    		local camera = workspace.CurrentCamera
    		if not camera then
    			for _, record in pairs(records) do hideRecord(record) end
    			return
    		end
    		liveGui.Enabled = true
    		local size = liveLayer.AbsoluteSize
    		if size.X < 2 or size.Y < 2 then return end
    		local localChar = LP.Character
    		local localRoot = getRigRoot(localChar)
    		local seen, playerModels = {}, {}
    		local function drawOne(key,char,player)
    			seen[key] = true
    			local ok,err = pcall(drawLivePlayer,key,char,player,camera,size,localRoot)
    			if not ok then
    				local record = records[key]
    				if record then hideRecord(record) end
    				local now = os.clock()
    				if not errorTimes[key] or now-errorTimes[key] >= 5 then
    					errorTimes[key] = now
    					warn("[Vextar/ESP] " .. key.Name .. ": " .. tostring(err))
    				end
    			end
    		end
    		for _, player in ipairs(Players:GetPlayers()) do
    			local char = player.Character
    			if char then playerModels[char] = true end
    			if player ~= LP then drawOne(player,char,player) end
    		end
    		local rigs = workspace:FindFirstChild("BotRigs")
    		if rigs then
    			for _, model in ipairs(rigs:GetChildren()) do
    				if model:IsA("Model") and not playerModels[model] then
    					drawOne(model,model,nil)
    				end
    			end
    		end
    		for key in pairs(records) do
    			if not seen[key] then removeRecord(key) end
    		end
    		for key in pairs(errorTimes) do
    			if not seen[key] then errorTimes[key] = nil end
    		end
    	end

    	local playerRemovingConnection = Players.PlayerRemoving:Connect(removeRecord)
    	local liveConnection
    	local liveElapsed = 0
    	local function stopLive()
    		if liveConnection then liveConnection:Disconnect(); liveConnection = nil end
    		liveElapsed = 0
    	end
    	local function syncLive()
    		if not P.enabled then stopLive(); return end
    		if liveConnection then return end
    		liveElapsed = 1
    		liveConnection = RunService.RenderStepped:Connect(function(dt)
    			liveElapsed = liveElapsed + dt
    			if liveElapsed < 1/45 then return end
    			liveElapsed = liveElapsed % (1/45)
    			ctx.profiler:Measure("UI.Visual", drawLive)
    		end)
    	end

    	local callbacks = Vextar.Callbacks
    	callbacks.ESPEnabled = function(on)
    		P.enabled = on == true
    		updateVisibility()
    		syncLive()
    		if P.enabled then drawPreview() else clearOverlay(); clearLive() end
    	end
    	callbacks.ESPBoxes = function(on) P.boxes = on end
    	callbacks.ESPSkeleton = function(on) P.skeleton = on end
    	callbacks.ESPName = function(on) P.name = on end
    	callbacks.ESPHealth = function(on) P.health = on end
    	callbacks.ESPDistance = function(on) P.distance = on end
    	callbacks.ESPTeamCheck = function(on) P.teamCheck = on == true end
    	callbacks.ESPBoxStyle = function(v) P.style = v or "2D" end
    	callbacks.ESPBoxColor = function(v) P.boxColor = v end
    	callbacks.ESPSkeletonColor = function(v) P.skeletonColor = v end
    	callbacks.ESPTextColor = function(v) P.textColor = v end
    	callbacks.ESPTextSize = function(v) P.textSize = math.clamp(v,8,20) end
    	callbacks.ESPChamsEnabled = function(on) P.chams = on; updateTint() end
    	callbacks.ESPChamsColor = function(v) P.chamsColor = v; updateTint() end
    	callbacks.ESPChamsTransparency = function(v) P.transparency = math.clamp(v,0,1); updateTint() end
    	callbacks.ESPTracerEnabled = function(on) P.tracer = on end
    	callbacks.ESPTracerFrom = function(v) P.tracerFrom = v or "Top" end
    	local frameConnection
    	local function syncPreviewConnection()
    		if espPreview.Visible then
    			if not frameConnection then
    				local elapsed = 1
    				frameConnection = RunService.RenderStepped:Connect(function(dt)
    					elapsed = elapsed + dt
    					if elapsed < 1/24 then return end
    					elapsed = elapsed % (1/24)
    					ctx.profiler:Measure("UI.Preview", drawPreview)
    				end)
    			end
    		else
    			if frameConnection then frameConnection:Disconnect(); frameConnection = nil end
    		end
    	end
    	local previewConnection = espPreview:GetPropertyChangedSignal("Visible"):Connect(syncPreviewConnection)
    	syncPreviewConnection()
    	local visibilityConnection = window:GetPropertyChangedSignal("Visible"):Connect(updateVisibility)
    	gui.Destroying:Connect(function()
    		if frameConnection then frameConnection:Disconnect(); frameConnection = nil end
    		previewConnection:Disconnect()
    		visibilityConnection:Disconnect()
    		stopLive()
    		playerRemovingConnection:Disconnect()
    		clearLive()
    		liveGui:Destroy()
    	end)
    end

end
return M

