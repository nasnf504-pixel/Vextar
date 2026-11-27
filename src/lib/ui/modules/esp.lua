local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera
local LP = Players.LocalPlayer

local Esp = {}
local S
local V

--// Хранилище Drawing-объектов по игроку
local espData = {}

--// Создание Drawing-объектов для одного игрока
local function createESP(player)
	if player == LP then return end

	local data = {
		boxOutline = Drawing.new("Square"),
		boxFill = Drawing.new("Square"),
		nameTag = Drawing.new("Text"),
		distanceTag = Drawing.new("Text"),
		healthBg = Drawing.new("Square"),
		healthFill = Drawing.new("Square"),
		cornerLines = {},
		cubeLines = {},
	}

	data.boxOutline.Thickness = 2
	data.boxOutline.Filled = false
	data.boxOutline.Transparency = 1
	data.boxOutline.Visible = false

	data.boxFill.Thickness = 1
	data.boxFill.Filled = false
	data.boxFill.Transparency = 0.8
	data.boxFill.Visible = false

	data.nameTag.Center = true
	data.nameTag.Outline = true
	data.nameTag.Font = Drawing.Fonts.Monospace
	data.nameTag.Visible = false

	data.distanceTag.Center = true
	data.distanceTag.Outline = true
	data.distanceTag.Font = Drawing.Fonts.Monospace
	data.distanceTag.Visible = false

	data.healthBg.Filled = true
	data.healthBg.Transparency = 1
	data.healthBg.Visible = false

	data.healthFill.Filled = true
	data.healthFill.Transparency = 1
	data.healthFill.Visible = false

	-- Corner box: 8 линий (2 на каждый угол)
	for i = 1, 8 do
		local line = Drawing.new("Line")
		line.Thickness = 2
		line.Transparency = 1
		line.Visible = false
		data.cornerLines[i] = line
	end

	-- 3D box: 12 рёбер куба
	for i = 1, 12 do
		local line = Drawing.new("Line")
		line.Thickness = 1
		line.Transparency = 1
		line.Visible = false
		data.cubeLines[i] = line
	end

	espData[player] = data
end

--// Удаление Drawing-объектов
local function removeESP(player)
	local data = espData[player]
	if not data then return end

	data.boxOutline:Remove()
	data.boxFill:Remove()
	data.nameTag:Remove()
	data.distanceTag:Remove()
	data.healthBg:Remove()
	data.healthFill:Remove()

	for _, line in ipairs(data.cornerLines) do line:Remove() end
	for _, line in ipairs(data.cubeLines) do line:Remove() end

	espData[player] = nil
end

--// Скрыть всё для игрока (нет персонажа / мёртв / team check)
local function hideAll(data)
	data.boxOutline.Visible = false
	data.boxFill.Visible = false
	data.nameTag.Visible = false
	data.distanceTag.Visible = false
	data.healthBg.Visible = false
	data.healthFill.Visible = false
	for _, line in ipairs(data.cornerLines) do line.Visible = false end
	for _, line in ipairs(data.cubeLines) do line.Visible = false end
end

--// Получить точки для бокса (верх/низ модели)
local function getBoxPoints(character)
	local root = character:FindFirstChild("HumanoidRootPart")
	local head = character:FindFirstChild("Head")
	if not root then return nil end

	-- Верх: голова + половина высоты головы
	local headPos = head and (head.Position + Vector3.new(0, head.Size.Y / 2, 0)) or (root.Position + Vector3.new(0, 2, 0))
	-- Низ: root - половина высоты root (примерно ноги)
	local legPos = root.Position - Vector3.new(0, root.Size.Y / 2 + 1.5, 0)

	local topScreen, topVis = Camera:WorldToViewportPoint(headPos)
	local botScreen, botVis = Camera:WorldToViewportPoint(legPos)

	if not topVis or not botVis or topScreen.Z < 0 or botScreen.Z < 0 then
		return nil
	end

	return topScreen, botScreen
end

--// Обновление одного игрока
local function updatePlayer(player, data)
	if not S.enabled then
		hideAll(data)
		return
	end

	local character = player.Character
	if not character then
		hideAll(data)
		return
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		hideAll(data)
		return
	end

	-- Team check
	if S.teamCheck and player.Team == LP.Team then
		hideAll(data)
		return
	end

	local topScreen, botScreen = getBoxPoints(character)
	if not topScreen or not botScreen then
		hideAll(data)
		return
	end

	-- Размеры бокса
	local height = math.abs(botScreen.Y - topScreen.Y)
	local width = height * 0.6 -- соотношение сторон
	local boxX = topScreen.X - width / 2
	local boxY = topScreen.Y
	local boxSize = Vector2.new(width, height)

	-- Если бокс слишком маленький на дистанции — увеличиваем до минимума
	if height < 15 then
		local scale = 15 / math.max(height, 1)
		width = width * scale
		height = 15
		boxX = topScreen.X - width / 2
		boxY = topScreen.Y
		boxSize = Vector2.new(width, height)
	end

	-- Цвета
	local boxColor = S.boxColor
	local textColor = S.textColor

	--// Бокс (2D)
	if S.boxes and S.boxStyle == "2D" then
		data.boxOutline.Color = boxColor
		data.boxOutline.Size = boxSize
		data.boxOutline.Position = Vector2.new(boxX, boxY)
		data.boxOutline.Visible = true

		data.boxFill.Color = boxColor
		data.boxFill.Size = boxSize
		data.boxFill.Position = Vector2.new(boxX, boxY)
		data.boxFill.Visible = true
	else
		data.boxOutline.Visible = false
		data.boxFill.Visible = false
	end

	--// Бокс (Corner)
	if S.boxes and S.boxStyle == "Corner" then
		local len = math.min(width, height) * 0.25
		-- 8 линий: 2 на каждый угол
		-- Верх-лево
		data.cornerLines[1].From = Vector2.new(boxX, boxY)
		data.cornerLines[1].To = Vector2.new(boxX + len, boxY)
		data.cornerLines[2].From = Vector2.new(boxX, boxY)
		data.cornerLines[2].To = Vector2.new(boxX, boxY + len)
		-- Верх-право
		data.cornerLines[3].From = Vector2.new(boxX + width, boxY)
		data.cornerLines[3].To = Vector2.new(boxX + width - len, boxY)
		data.cornerLines[4].From = Vector2.new(boxX + width, boxY)
		data.cornerLines[4].To = Vector2.new(boxX + width, boxY + len)
		-- Низ-лево
		data.cornerLines[5].From = Vector2.new(boxX, boxY + height)
		data.cornerLines[5].To = Vector2.new(boxX + len, boxY + height)
		data.cornerLines[6].From = Vector2.new(boxX, boxY + height)
		data.cornerLines[6].To = Vector2.new(boxX, boxY + height - len)
		-- Низ-право
		data.cornerLines[7].From = Vector2.new(boxX + width, boxY + height)
		data.cornerLines[7].To = Vector2.new(boxX + width - len, boxY + height)
		data.cornerLines[8].From = Vector2.new(boxX + width, boxY + height)
		data.cornerLines[8].To = Vector2.new(boxX + width, boxY + height - len)

		for _, line in ipairs(data.cornerLines) do
			line.Color = boxColor
			line.Visible = true
		end
	else
		for _, line in ipairs(data.cornerLines) do line.Visible = false end
	end

	--// Бокс (3D) — через 8 углов куба
	if S.boxes and S.boxStyle == "3D" then
		-- Углы куба в мире: от head до legs, с шириной/глубиной ~2 studs
		local headPos = character.Head and character.Head.Position or character.HumanoidRootPart.Position
		local rootPos = character.HumanoidRootPart.Position
		local halfW = 1.5
		local points = {}
		for i = -1, 1, 2 do
			for j = -1, 1, 2 do
				for k = -1, 1, 2 do
					local worldPos = Vector3.new(
						rootPos.X + i * halfW,
						rootPos.Y + j * (rootPos.Y - headPos.Y) / 2,
						rootPos.Z + k * halfW
					)
					local screen, vis = Camera:WorldToViewportPoint(worldPos)
					if vis and screen.Z > 0 then
						points[#points + 1] = screen
					end
				end
			end
		end
		-- Рёбра куба (12): соединяем по индексам
		local edges = {
			{1,2},{1,3},{1,5},{2,4},{2,6},{3,4},{3,7},{4,8},{5,6},{5,7},{6,8},{7,8}
		}
		for i, edge in ipairs(edges) do
			local a, b = points[edge[1]], points[edge[2]]
			if a and b then
				data.cubeLines[i].From = a
				data.cubeLines[i].To = b
				data.cubeLines[i].Color = boxColor
				data.cubeLines[i].Visible = true
			else
				data.cubeLines[i].Visible = false
			end
		end
	else
		for _, line in ipairs(data.cubeLines) do line.Visible = false end
	end

	--// Имя
	if S.name then
		data.nameTag.Text = player.Name
		data.nameTag.Size = S.textSize
		data.nameTag.Position = Vector2.new(topScreen.X, boxY - S.textSize - 4)
		data.nameTag.Color = textColor
		data.nameTag.Visible = true
	else
		data.nameTag.Visible = false
	end

	--// Дистанция
	if S.distance then
		local dist = math.floor((LP.Character and LP.Character.HumanoidRootPart.Position - character.HumanoidRootPart.Position).Magnitude) or 0
		data.distanceTag.Text = tostring(dist) .. "m"
		data.distanceTag.Size = S.textSize
		data.distanceTag.Position = Vector2.new(topScreen.X, boxY + height + 4)
		data.distanceTag.Color = textColor
		data.distanceTag.Visible = true
	else
		data.distanceTag.Visible = false
	end

	--// HP-бар
	if S.health then
		local hp = humanoid.Health / humanoid.MaxHealth
		local barH = height
		local barW = 4
		local barX = boxX - barW - 4
		local barY = boxY

		data.healthBg.Color = Color3.fromRGB(20, 20, 20)
		data.healthBg.Size = Vector2.new(barW, barH)
		data.healthBg.Position = Vector2.new(barX, barY)
		data.healthBg.Visible = true

		local hpColor = hp > 0.6 and Color3.fromRGB(0, 255, 0)
			or hp > 0.3 and Color3.fromRGB(255, 255, 0)
			or Color3.fromRGB(255, 0, 0)

		data.healthFill.Color = hpColor
		data.healthFill.Size = Vector2.new(barW, barH * hp)
		data.healthFill.Position = Vector2.new(barX, barY + barH * (1 - hp))
		data.healthFill.Visible = true
	else
		data.healthBg.Visible = false
		data.healthFill.Visible = false
	end
end

--// Инициализация
function Esp.init(Vextar, State)
	V = Vextar
	S = State.ESP

	-- Подписка на колбэки UI
	V.Callbacks.ESPEnabled = function(on) S.enabled = on end
	V.Callbacks.ESPBoxes = function(on) S.boxes = on end
	V.Callbacks.ESPBoxStyle = function(style) S.boxStyle = style end
	V.Callbacks.ESPSkeleton = function(on) S.skeleton = on end
	V.Callbacks.ESPName = function(on) S.name = on end
	V.Callbacks.ESPHealth = function(on) S.health = on end
	V.Callbacks.ESPDistance = function(on) S.distance = on end
	V.Callbacks.ESPTeamCheck = function(on) S.teamCheck = on end
	V.Callbacks.ESPTextColor = function(c) S.textColor = c end
	V.Callbacks.ESPBoxColor = function(c) S.boxColor = c end
	V.Callbacks.ESPSkeletonColor = function(c) S.skeletonColor = c end
	-- TextSize слайдер в UI не имеет колбэка, но если добавишь — раскомментируй:
	-- V.Callbacks.ESPTextSize = function(v) S.textSize = v end

	-- Создать для всех существующих
	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LP then createESP(player) end
	end

	-- Новые / ушедшие
	Players.PlayerAdded:Connect(function(p)
		if p ~= LP then createESP(p) end
	end)
	Players.PlayerRemoving:Connect(removeESP)

	-- Респавн (пересоздать, если нужно — данные сами подхватят нового персонажа)
	LP.CharacterAdded:Connect(function()
		-- ничего не делаем, updatePlayer сам подхватит
	end)

	-- Главный цикл
	RunService.RenderStepped:Connect(function()
		if not S.enabled then
			for _, data in pairs(espData) do hideAll(data) end
			return
		end
		for player, data in pairs(espData) do
			if player.Parent then
				updatePlayer(player, data)
			else
				removeESP(player)
			end
		end
	end)

	print("[Vextar] ESP module loaded (step 1: boxes/name/distance/health)")
end

return Esp
