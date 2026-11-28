--[[
	Vextar UI v8 — ColorPicker + Theme + Theming + ESP Preview + Mouse binds (fixed config sync)
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local LP = Players.LocalPlayer

local T = {
	Accent = Color3.fromRGB(205, 70, 70),
	AccentLight = Color3.fromRGB(232, 98, 98),
	AccentDark = Color3.fromRGB(132, 36, 36),
	AccentDim = Color3.fromRGB(96, 40, 40),
	Outline = Color3.fromRGB(6, 6, 6),
	Text = Color3.fromRGB(238, 238, 238),
	Dim = Color3.fromRGB(128, 128, 128),
}
local C = {
	WinTop = Color3.fromRGB(30, 30, 32), WinBot = Color3.fromRGB(12, 12, 13),
	BodyTop = Color3.fromRGB(24, 24, 26), BodyBot = Color3.fromRGB(14, 14, 15),
	SecTop = Color3.fromRGB(27, 27, 29), SecBot = Color3.fromRGB(17, 17, 18),
	HeadTop = Color3.fromRGB(46, 46, 49), HeadBot = Color3.fromRGB(26, 26, 28),
	BtnTop = Color3.fromRGB(52, 52, 56), BtnBot = Color3.fromRGB(30, 30, 33),
	InTop = Color3.fromRGB(11, 11, 12), InBot = Color3.fromRGB(24, 24, 26),
	OffTop = Color3.fromRGB(56, 56, 60), OffBot = Color3.fromRGB(30, 30, 33),
}
local FONT = Enum.Font.Code
local SIZE = 12
local LEFT, CENTER, RIGHT = Enum.TextXAlignment.Left, Enum.TextXAlignment.Center, Enum.TextXAlignment.Right
local AUTO_Y = Enum.AutomaticSize.Y
local WHITE = Color3.new(1, 1, 1)

local MOUSE_INPUTS = {
	Enum.UserInputType.MouseButton1,
	Enum.UserInputType.MouseButton2,
	Enum.UserInputType.MouseButton3,
}
do
	local ok4, mb4 = pcall(function() return Enum.UserInputType.MouseButton4 end)
	if ok4 and mb4 then table.insert(MOUSE_INPUTS, mb4) end
	local ok5, mb5 = pcall(function() return Enum.UserInputType.MouseButton5 end)
	if ok5 and mb5 then table.insert(MOUSE_INPUTS, mb5) end
end

local THEME_DEFAULTS = { T = {}, C = {} }
for k, v in pairs(T) do THEME_DEFAULTS.T[k] = v end
for k, v in pairs(C) do THEME_DEFAULTS.C[k] = v end

local Vextar = {
	Registry = {},
	ConfigMemory = {},
	ThemeMemory = {},
	Theme = { entries = {}, gradients = {} },
	Callbacks = {
		AimbotEnabled = function(on) end,
		AimbotFOV = function(v) end,
		AimbotHitbox = function(v) end,
		AimbotSmoothing = function(v) end,
		AimbotTeamCheck = function(on) end,
		AimbotWallCheck = function(on) end,
		AimbotDrawFOV = function(on) end,
		AimbotFOVColor = function(color) end,
		SilentEnabled = function(on) end,
		SilentFOV = function(v) end,
		SilentDrawFOV = function(on) end,
		SilentFOVColor = function(color) end,
		SilentHitChance = function(v) end,
		SilentHeadChance = function(v) end,
		SilentWallCheck = function(on) end,
		SilentPlayers = function(on) end,
		SilentBots = function(on) end,
		TriggerbotEnabled = function(on) end,
		TriggerbotDelay = function(v) end,
		NoRecoil = function(on) end,
		NoSpread = function(on) end,
		RapidFire = function(on) end,
		FireRate = function(v) end,
		FastReload = function(on) end,
		ReloadSpeed = function(v) end,

		ESPEnabled = function(on) end,
		ESPBoxes = function(on) end,
		ESPBoxStyle = function(style) end,
		ESPSkeleton = function(on) end,
		ESPName = function(on) end,
		ESPHealth = function(on) end,
		ESPDistance = function(on) end,
		ESPTeamCheck = function(on) end,
		ESPChamsEnabled = function(on) end,
		ESPChamsColor = function(color) end,
		ESPChamsTransparency = function(v) end,
		ESPTracerEnabled = function(on) end,
		ESPTracerFrom = function(v) end,
		ESPTextColor = function(color) end,
		ESPBoxColor = function(color) end,
		ESPSkeletonColor = function(color) end,
		ESPFOV = function(v) end,

		WalkSpeedEnabled = function(on) end,
		WalkSpeedValue = function(v) end,
		JumpPowerEnabled = function(on) end,
		JumpPowerValue = function(v) end,
		Fullbright = function(on) end,
		NoClip = function(on) end,
		AntiAFK = function(on) end,
		ServerHop = function() end,
		Rejoin = function() end,

		Teleport = function(player) end,
		PrintPriorities = function(priorities) end,

		ConfigSave = function(name) end,
		ConfigLoad = function(name) end,
		ConfigDelete = function(name) end,
		ConfigRefresh = function() end,
		ThemeSave = function(name) end,
		ThemeLoad = function(name) end,
		ThemeDelete = function(name) end,
		ThemeRefresh = function() end,
		ThemeReset = function() end,
	},
}

--// ============================================================
--// Theme engine
--// ============================================================
local Theme = Vextar.Theme

local function themeReg(role, obj, kind)
	Theme.entries[role] = Theme.entries[role] or {}
	table.insert(Theme.entries[role], { obj = obj, kind = kind })
end

local function currentColor(key)
	if T[key] then return T[key] end
	if C[key] then return C[key] end
	return nil
end

function Theme.SetColor(key, color)
	if T[key] then T[key] = color
	elseif C[key] then C[key] = color
	end
	local entries = Theme.entries[key] or {}
	local write = 1
	for _, e in ipairs(entries) do
		if e.obj.Parent then
			entries[write] = e
			write = write + 1
			if e.kind == "text" then e.obj.TextColor3 = color
			elseif e.kind == "stroke" then e.obj.Color = color
			elseif e.kind == "bg" then e.obj.BackgroundColor3 = color end
		end
	end
	for i = #entries, write, -1 do entries[i] = nil end
	for _, g in ipairs(Theme.gradients or {}) do
		if g.key1 == key or g.key2 == key then
			local c0 = currentColor(g.key1) or Color3.new()
			local c1 = currentColor(g.key2) or Color3.new()
			if g.obj.Parent then
				pcall(function()
					local oldT = g.obj.Transparency
					g.obj.Color = ColorSequence.new(c0, c1)
					g.obj.Transparency = oldT
				end)
			end
		end
	end
end

--// ============================================================
--// Helpers
--// ============================================================
local function mk(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end

local function Frame(props, parent)
	props.BorderSizePixel = 0
	if props.BackgroundColor3 == nil then props.BackgroundColor3 = C.BodyBot end
	return mk("Frame", props, parent)
end

local function Grad(parent, c0, c1, rot, key1, key2)
	local g = mk("UIGradient", { Color = ColorSequence.new(c0, c1), Rotation = rot or 90 }, parent)
	if key1 and key2 then
		table.insert(Theme.gradients, { obj = g, key1 = key1, key2 = key2 })
	end
	return g
end

local function GFrame(props, parent, c0, c1, rot, key1, key2)
	props.BackgroundColor3 = WHITE
	local f = Frame(props, parent)
	Grad(f, c0, c1, rot, key1, key2)
	return f
end

local function Text(props, parent, role)
	props.BackgroundTransparency = 1
	props.BorderSizePixel = 0
	props.Font = props.Font or FONT
	props.TextSize = props.TextSize or SIZE
	props.TextColor3 = props.TextColor3 or T.Text
	props.TextXAlignment = props.TextXAlignment or LEFT
	local o = mk("TextLabel", props, parent)
	if role then themeReg(role, o, "text") end
	return o
end

local function Button(props, parent, role)
	props.BorderSizePixel = 0
	props.AutoButtonColor = false
	props.BackgroundTransparency = 1
	props.Text = props.Text or ""
	props.Font = props.Font or FONT
	props.TextSize = props.TextSize or SIZE
	props.TextColor3 = props.TextColor3 or T.Text
	local o = mk("TextButton", props, parent)
	if role then themeReg(role, o, "text") end
	return o
end

local function Stroke(parent, color, thickness, role)
	local s = mk("UIStroke", {
		Color = color or T.Outline, Thickness = thickness or 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, parent)
	if role then themeReg(role, s, "stroke") end
	return s
end

local function Round(parent, r)
	return mk("UICorner", { CornerRadius = UDim.new(0, r or 3) }, parent)
end

local function Pad(parent, l, t, r, b)
	return mk("UIPadding", {
		PaddingLeft = UDim.new(0, l), PaddingTop = UDim.new(0, t),
		PaddingRight = UDim.new(0, r), PaddingBottom = UDim.new(0, b),
	}, parent)
end

local function List(parent, padding)
	return mk("UIListLayout", { Padding = UDim.new(0, padding or 0), SortOrder = Enum.SortOrder.LayoutOrder }, parent)
end

local function isPress(i)
	return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end
local function isMove(i)
	return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch
end

local function isInputMatch(bind, input)
	if not bind.key then return false end
	if typeof(bind.key) == "EnumItem" then
		if bind.key.EnumType == Enum.KeyCode then
			return input.KeyCode == bind.key
		elseif bind.key.EnumType == Enum.UserInputType then
			return input.UserInputType == bind.key
		end
	end
	return false
end

local function serializeInput(key)
	if not key then return nil end
	if typeof(key) == "EnumItem" then
		if key.EnumType == Enum.KeyCode then return "key:" .. key.Name end
		if key.EnumType == Enum.UserInputType then return "mouse:" .. key.Name end
	end
	return nil
end

local function deserializeInput(str)
	if not str then return nil end
	local kind, name = str:match("^(%w+):(.+)$")
	if not kind then return nil end
	if kind == "key" then
		local ok, k = pcall(function() return Enum.KeyCode[name] end)
		if ok then return k end
	elseif kind == "mouse" then
		local ok, m = pcall(function() return Enum.UserInputType[name] end)
		if ok then return m end
	end
	return nil
end

local function MakeButton(parent, props, text, cb)
	local f = GFrame(props, parent, C.BtnTop, C.BtnBot, 90, "BtnTop", "BtnBot")
	local st = Stroke(f, T.Outline, 1, "Outline")
	Round(f, 3)
	local b = Button({ Size = UDim2.fromScale(1, 1), Text = text }, f, "Text")
	b.MouseEnter:Connect(function() st.Color = T.Accent end)
	b.MouseLeave:Connect(function() st.Color = T.Outline end)
	b.MouseButton1Click:Connect(function() if cb then cb() end end)
	return f, b
end

local function Input(parent, props, placeholder, default)
	local base = GFrame(props, parent, C.InTop, C.InBot, 90, "InTop", "InBot")
	Stroke(base, T.Outline, 1, "Outline")
	Round(base, 3)
	local tb = mk("TextBox", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
		Font = FONT, TextSize = SIZE, TextColor3 = T.Text,
		PlaceholderText = placeholder or "", PlaceholderColor3 = T.Dim,
		Text = default or "", ClearTextOnFocus = false, TextXAlignment = LEFT,
	}, base)
	themeReg("Text", tb, "text")
	Pad(tb, 6, 0, 6, 0)
	return tb, base
end

local dragState = {}
local function bindDrag(handle, begin, move, initialMove)
	handle.InputBegan:Connect(function(i)
		if not isPress(i) or dragState.input then return end
		dragState.input, dragState.move = i, move
		if begin then begin(i) end
		if initialMove then move(i) end
	end)
end
local function makeDraggable(handle, target, onDrag)
	local startMouse, startPos
	bindDrag(handle, function(i)
		startMouse, startPos = i.Position, target.Position
	end, function(i)
		if not target.Parent then return end
		local d = i.Position - startMouse
		target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		if onDrag then onDrag() end
	end, false)
end

local gui = Instance.new("ScreenGui")
gui.Name = "VextarUI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 100
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
if not pcall(function() gui.Parent = game:GetService("CoreGui") end) or not gui.Parent then
	gui.Parent = LP:WaitForChild("PlayerGui")
end
Vextar.Gui = gui
local function clearDrag()
	dragState.input, dragState.move = nil, nil
end
local dragChanged = UIS.InputChanged:Connect(function(i)
	local active = dragState.input
	if not active or not dragState.move then return end
	if (active.UserInputType == Enum.UserInputType.Touch and i == active)
		or (active.UserInputType == Enum.UserInputType.MouseButton1 and i.UserInputType == Enum.UserInputType.MouseMovement) then
		dragState.move(i)
	end
end)
local dragEnded = UIS.InputEnded:Connect(function(i)
	local active = dragState.input
	if active and (active == i or (active.UserInputType == Enum.UserInputType.MouseButton1 and i.UserInputType == Enum.UserInputType.MouseButton1)) then clearDrag() end
end)
local dragFocus = UIS.WindowFocusReleased:Connect(clearDrag)
gui.Destroying:Connect(function()
	clearDrag()
	dragChanged:Disconnect(); dragEnded:Disconnect(); dragFocus:Disconnect()
end)

--// ============================================================
--// Binds — определяем ДО Elements, чтобы E:Keybind мог использовать
--// ============================================================
Vextar.Binds = Vextar.Binds or {}
local Binds = Vextar.Binds
local BIND_MODES = { "Hold", "Toggle", "None" }
Vextar.Listening = Vextar.Listening or false

local kbFrame, kbList -- ссылки, заполняются позже
local renderBindRef -- forward

local function bindHex() return T.Accent:ToHex() end

local function ensureBind(name)
	local bind = Binds[name]
	if not bind then
		bind = { name = name, key = nil, mode = "Hold", active = false, row = nil }
		Binds[name] = bind
	end
	return bind
end

local function renderBind(bind)
	renderBindRef(bind)
end

local function notifyBind(bind, active)
	bind.active = active == true
	renderBind(bind)
	if bind.target and bind.target:Get() ~= bind.active then
		local ok, err = pcall(bind.target.Set, bind.target, bind.active, false)
		if not ok then warn("[Vextar] Bind target error:", bind.name, err) end
	end
	if bind.cb then
		local ok, err = pcall(bind.cb, bind.active, bind.key)
		if not ok then warn("[Vextar] Bind error:", bind.name, err) end
	end
end

local function resetBind(bind)
	bind.pressed = false
	if bind.name == "Menu Bind" then return end
	if bind.active or (bind.target and bind.key and bind.mode ~= "None") then
		notifyBind(bind, false)
	else
		bind.active = false
		renderBind(bind)
	end
end

local function updateBindKey(bind, key)
	resetBind(bind)
	bind.key = key
	if bind.name ~= "Menu Bind" and key and bind.mode ~= "None" and bind.target then
		notifyBind(bind, false)
	else
		renderBind(bind)
	end
end

local function updateBindMode(bind, mode)
	if bind.name == "Menu Bind" then mode = "Toggle" end
	if not table.find(BIND_MODES, mode) then mode = "Hold" end
	resetBind(bind)
	bind.mode = mode
	if bind.name ~= "Menu Bind" and bind.key and mode ~= "None" and bind.target then
		notifyBind(bind, false)
	else
		renderBind(bind)
	end
end

local function linkBind(name, target)
	local bind = assert(Binds[name], "Unknown bind: " .. name)
	bind.target = target
	target.Bind = bind
	if bind.key and bind.mode ~= "None" then notifyBind(bind, false) end
end

--// ============================================================
--// Elements
--// ============================================================
local Elements
function Elements(container, path)
	path = path or ""
	local E = {}
	local order = 0
	local function nxt() order += 1; return order end
	local function reg(name, type_, obj)
		Vextar.Registry[path .. name] = { type = type_, obj = obj, path = path .. name }
	end

	function E:Toggle(name, default, cb, opts)
		opts = opts or {}
		local row = Frame({ Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, LayoutOrder = nxt() }, container)
		local box = GFrame({ Position = UDim2.fromOffset(0, 2), Size = UDim2.fromOffset(12, 12) }, row, C.OffTop, C.OffBot, 90, "OffTop", "OffBot")
		local boxGrad = box:FindFirstChildOfClass("UIGradient")
		local boxStroke = Stroke(box, T.Outline, 1, "Outline")
		Round(box, 2)
		local lbl = Text({
			Position = UDim2.fromOffset(19, 0), Size = UDim2.new(1, -19, 1, 0), Text = name,
			TextColor3 = opts.Disabled and T.Dim or T.Text,
		}, row, opts.Disabled and "Dim" or "Text")
		local hit = Button({ Size = UDim2.fromScale(1, 1) }, row)
		local obj = {}
		local state = default and true or false
		local function render()
			for i = #Theme.gradients, 1, -1 do
				if Theme.gradients[i].obj == boxGrad then table.remove(Theme.gradients, i) end
			end
			if state then
				boxGrad.Color = ColorSequence.new(T.AccentLight, T.AccentDark)
				table.insert(Theme.gradients, { obj = boxGrad, key1 = "AccentLight", key2 = "AccentDark" })
				boxStroke.Color = T.AccentDark
			else
				boxGrad.Color = ColorSequence.new(C.OffTop, C.OffBot)
				table.insert(Theme.gradients, { obj = boxGrad, key1 = "OffTop", key2 = "OffBot" })
				boxStroke.Color = T.Outline
			end
		end
		render()
		function obj:Get() return state end
		function obj:Set(v, silent)
			local bind = self.Bind
			if bind and bind.key and bind.mode ~= "None" then
				v = bind.active
			end
			v = v and true or false
			if state == v then return end
			state = v
			render()
			if not silent and cb then cb(state) end
		end
		hit.MouseButton1Click:Connect(function()
			obj:Set(not state, false)
		end)
		reg(name, "toggle", obj)
		return obj
	end

	function E:Slider(name, o, cb)
		o = o or {}
		local min, max, dec = o.Min or 0, o.Max or 100, o.Decimals or 0
		local step = o.Step or 10 ^ -dec
		local value = o.Default or min
		local inline = o.Inline
		local holder = Frame({ Size = UDim2.new(1, 0, 0, inline and 14 or 30), BackgroundTransparency = 1, LayoutOrder = nxt() }, container)
		local valLbl
		if not inline then
			Text({ Size = UDim2.new(1, -90, 0, 14), Text = name }, holder, "Text")
			valLbl = Text({ Position = UDim2.new(1, -90, 0, 0), Size = UDim2.fromOffset(64, 14), TextXAlignment = RIGHT, TextColor3 = T.Dim }, holder, "Dim")
		end
		local bar = GFrame({
			Position = UDim2.fromOffset(0, inline and 0 or 16),
			Size = UDim2.new(1, 0, 0, inline and 14 or 10),
		}, holder, C.InTop, C.InBot, 90, "InTop", "InBot")
		Stroke(bar, T.Outline, 1, "Outline")
		Round(bar, 2)
		local fill = GFrame({ Size = UDim2.fromScale(0, 1) }, bar, T.AccentLight, T.AccentDark, 90, "AccentLight", "AccentDark")
		Round(fill, 2)
		local inLbl
		if inline then inLbl = Text({ Size = UDim2.fromScale(1, 1), TextXAlignment = CENTER, ZIndex = 2 }, bar, "Text") end

		local function fmt(v)
			if o.Format then return o.Format(v) end
			return string.format("%." .. dec .. "f", v) .. (o.Suffix or "")
		end
		local function set(v, fire)
			v = math.clamp(v, min, max)
			v = math.floor(v / step + 0.5) * step
			value = v
			fill.Size = UDim2.fromScale((value - min) / (max - min), 1)
			if inline then inLbl.Text = name .. ": " .. fmt(value)
			else valLbl.Text = fmt(value) end
			if fire and cb then cb(value) end
		end
		set(value, false)

		if not inline then
			for idx, sym in ipairs({ "-", "+" }) do
				local b = Button({
					Position = UDim2.new(1, -24 + (idx - 1) * 12, 0, 0), Size = UDim2.fromOffset(12, 14),
					Text = sym, TextColor3 = T.Dim,
				}, holder, "Dim")
				b.MouseEnter:Connect(function() b.TextColor3 = T.Accent end)
				b.MouseLeave:Connect(function() b.TextColor3 = T.Dim end)
				b.MouseButton1Click:Connect(function() set(value + (idx == 1 and -step or step), true) end)
			end
		end

		local function fromX(x)
			local a, w = bar.AbsolutePosition.X, bar.AbsoluteSize.X
			if w <= 0 then return end
			set(min + (max - min) * math.clamp((x - a) / w, 0, 1), true)
		end
		bindDrag(bar, nil, function(i) fromX(i.Position.X) end, true)

		local obj = {}
		function obj:Get() return value end
		function obj:Set(v, silent) set(v, not silent) end
		reg(name, "slider", obj)
		return obj
	end

	function E:Label(text)
		return Text({
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AUTO_Y, Text = text, TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = nxt(),
		}, container, "Text")
	end

	function E:TextBox(name, placeholder, default, cb)
		local holder = Frame({ Size = UDim2.new(1, 0, 0, name and 38 or 22), BackgroundTransparency = 1, LayoutOrder = nxt() }, container)
		if name then Text({ Size = UDim2.new(1, 0, 0, 14), Text = name }, holder, "Text") end
		local tb = Input(holder, { Position = UDim2.fromOffset(0, name and 16 or 0), Size = UDim2.new(1, 0, 0, 20) }, placeholder, default)
		tb.FocusLost:Connect(function() if cb then cb(tb.Text) end end)
		return tb
	end

	function E:Search(placeholder, cb)
		local tb = E:TextBox(nil, placeholder or "Search", "", nil)
		tb:GetPropertyChangedSignal("Text"):Connect(function() if cb then cb(tb.Text) end end)
		return tb
	end

	function E:Listbox(options, height, cb)
		local box = GFrame({ Size = UDim2.new(1, 0, 0, height), LayoutOrder = nxt() }, container, C.InTop, C.InBot, 90, "InTop", "InBot")
		Stroke(box, T.Outline, 1, "Outline")
		Round(box, 3)
		local sc = mk("ScrollingFrame", {
			Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
			ScrollBarThickness = 3, ScrollBarImageColor3 = T.Accent,
			CanvasSize = UDim2.new(), AutomaticCanvasSize = AUTO_Y,
		}, box)
		List(sc)
		Pad(sc, 2, 2, 2, 2)
		local obj, selected, btns = {}, nil, {}
		local function colors()
			for o, b in pairs(btns) do b.TextColor3 = (o == selected) and T.Accent or T.Dim end
		end
		function obj:SetOptions(list)
			for _, b in pairs(btns) do b:Destroy() end
			btns = {}
			for i, o in ipairs(list) do
				local b = Button({ Size = UDim2.new(1, 0, 0, 17), Text = "  " .. o, TextXAlignment = LEFT, LayoutOrder = i }, sc, "Dim")
				btns[o] = b
				b.MouseButton1Click:Connect(function()
					selected = o; colors(); if cb then cb(o) end
				end)
			end
			if selected and not btns[selected] then selected = nil end
			colors()
		end
		function obj:Get() return selected end
		function obj:Set(v, silent) selected = v; colors(); if not silent and cb then cb(v) end end
		obj:SetOptions(options)
		return obj
	end

	function E:Button(text, cb)
		return MakeButton(container, { Size = UDim2.new(1, 0, 0, 22), LayoutOrder = nxt() }, text, cb)
	end

	function E:ButtonRow(defs)
		local row = Frame({ Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, LayoutOrder = nxt() }, container)
		local n = #defs
		for i, d in ipairs(defs) do
			MakeButton(row, {
				Position = UDim2.new((i - 1) / n, i == 1 and 0 or 4, 0, 0),
				Size = UDim2.new(1 / n, -4, 1, 0),
			}, d[1], d[2])
		end
	end

	function E:Keybind(name, default, cb)
		Vextar._onKeybindCreated(name, default)
		local row = Frame({ Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, LayoutOrder = nxt() }, container)
		local bind = Binds[name]
		-- Keep the original 16px row and use the same text-button style.
		Text({ Size = UDim2.new(1, -170, 1, 0), Text = name }, row, "Text")
		local b = Button({ Position = UDim2.new(1, -170, 0, 0), Size = UDim2.fromOffset(108, 16), TextXAlignment = RIGHT, TextColor3 = T.Accent, TextTruncate = Enum.TextTruncate.AtEnd }, row, "Accent")
		local modeButton = Button({ Position = UDim2.new(1, -58, 0, 0), Size = UDim2.fromOffset(58, 16), TextXAlignment = RIGHT, TextColor3 = T.Accent }, row, "Accent")
		bind.modeButton = modeButton
		renderBind(bind)
		if name ~= "Menu Bind" then
			modeButton.MouseButton1Click:Connect(function()
				if Vextar.Listening then return end
				local i = table.find(BIND_MODES, bind.mode) or 1
				updateBindMode(bind, BIND_MODES[(i % #BIND_MODES) + 1])
			end)
		end
		local key = default
		local function renderKey() b.Text = "[" .. (key and key.Name or "None") .. "]" end
		renderKey()

		local obj = {}
		function obj:Get() return key end
		function obj:Set(k, silent)
			key = k
			renderKey()
			local bind = Binds[name]
			if bind then updateBindKey(bind, k) end
			if not silent and cb then cb(k) end
		end
		b.MouseButton1Click:Connect(function()
			if Vextar.Listening then return end
			Vextar.Listening = true
			b.Text = "[...]"
			for _, bind in pairs(Binds) do
				if bind.mode == "Hold" then resetBind(bind) end
			end
			local c, focusConnection
			local function finish(picked, cancelled)
				c:Disconnect()
				focusConnection:Disconnect()
				if cancelled then renderKey() else obj:Set(picked, false) end
				task.defer(function() Vextar.Listening = false end)
			end
			c = UIS.InputBegan:Connect(function(i)
				if i.UserInputType == Enum.UserInputType.Keyboard then
					if i.KeyCode == Enum.KeyCode.Escape then
						finish(nil, false)
					elseif i.KeyCode ~= Enum.KeyCode.Unknown then
						finish(i.KeyCode, false)
					end
				else
					for _, mt in ipairs(MOUSE_INPUTS) do
						if i.UserInputType == mt then finish(mt, false); break end
					end
				end
			end)
			focusConnection = UIS.WindowFocusReleased:Connect(function()
				finish(nil, true)
			end)
		end)
		reg(name, "keybind", obj)
		return obj
	end

	function E:ColorRow(name, default, cb)
		local row = Frame({ Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, LayoutOrder = nxt() }, container)
		Text({ Size = UDim2.new(1, -40, 1, 0), Text = name }, row, "Text")
		local color = default or Color3.fromRGB(255, 255, 255)
		local sw = GFrame({ Position = UDim2.new(1, -36, 0, 2), Size = UDim2.fromOffset(36, 12) }, row,
			color:Lerp(WHITE, 0.12), color:Lerp(Color3.new(0, 0, 0), 0.25))
		Stroke(sw, T.Outline, 1, "Outline")
		Round(sw, 2)
		local btn = Button({ Size = UDim2.fromScale(1, 1) }, sw)
		btn.MouseButton1Click:Connect(function()
			if Vextar.ColorPicker then
				Vextar.ColorPicker.open(name, color, function(c)
					color = c
					sw:FindFirstChildOfClass("UIGradient").Color = ColorSequence.new(c:Lerp(WHITE, 0.12), c:Lerp(Color3.new(0,0,0), 0.25))
					if cb then cb(c) end
				end)
			end
		end)
		local obj = {}
		function obj:Get() return color end
		function obj:Set(c, silent) color = c; sw:FindFirstChildOfClass("UIGradient").Color = ColorSequence.new(c:Lerp(WHITE, 0.12), c:Lerp(Color3.new(0,0,0), 0.25)); if not silent and cb then cb(c) end end
		return obj
	end

	function E:Colorpicker(name, default, cb)
		local color = default or Color3.fromRGB(255, 255, 255)
		local row = Frame({ Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, LayoutOrder = nxt() }, container)
		Text({ Size = UDim2.new(1, -40, 1, 0), Text = name }, row, "Text")
		local sw = GFrame({ Position = UDim2.new(1, -36, 0, 2), Size = UDim2.fromOffset(36, 12) }, row,
			color:Lerp(WHITE, 0.12), color:Lerp(Color3.new(0, 0, 0), 0.25))
		Stroke(sw, T.Outline, 1, "Outline")
		Round(sw, 2)
		local btn = Button({ Size = UDim2.fromScale(1, 1) }, sw)
		btn.MouseButton1Click:Connect(function()
			if Vextar.ColorPicker then
				Vextar.ColorPicker.open(name, color, function(c)
					color = c
					sw:FindFirstChildOfClass("UIGradient").Color = ColorSequence.new(c:Lerp(WHITE, 0.12), c:Lerp(Color3.new(0,0,0), 0.25))
					if cb then cb(c) end
				end)
			end
		end)
		local obj = {}
		function obj:Get() return color end
		function obj:Set(c, silent) color = c; sw:FindFirstChildOfClass("UIGradient").Color = ColorSequence.new(c:Lerp(WHITE, 0.12), c:Lerp(Color3.new(0,0,0), 0.25)); if not silent and cb then cb(c) end end
		reg(name, "color", obj)
		return obj
	end

	function E:SubTabs(names)
		local head = Frame({ Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, LayoutOrder = nxt() }, container)
		local body = Frame({ Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AUTO_Y, BackgroundTransparency = 1, LayoutOrder = nxt() }, container)
		local tabs, btns, pages, lines = {}, {}, {}, {}
		local function show(n)
			for k, p in pairs(pages) do
				p.Visible = (k == n)
				btns[k].TextColor3 = (k == n) and T.Text or T.Dim
				lines[k].Visible = (k == n)
			end
		end
		for i, n in ipairs(names) do
			local b = Button({
				Position = UDim2.new((i - 1) / #names, 0, 0, 0), Size = UDim2.new(1 / #names, 0, 1, 0),
				Text = n, TextColor3 = T.Dim,
			}, head, "Dim")
			lines[n] = GFrame({
				AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 0),
				Size = UDim2.new(0.6, 0, 0, 2),
			}, b, T.AccentLight, T.AccentDark, 0, "AccentLight", "AccentDark")
			local page = Frame({ Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AUTO_Y, BackgroundTransparency = 1 }, body)
			List(page, 4)
			btns[n], pages[n] = b, page
			tabs[n] = Elements(page, path .. n .. "/")
			b.MouseButton1Click:Connect(function() show(n) end)
		end
		show(names[1])
		return tabs
	end

	return E
end

--// ============================================================
--// Section
--// ============================================================
local function Section(col, title)
	local sec = GFrame({
		Size = UDim2.new(1, -6, 0, 0), AutomaticSize = AUTO_Y, LayoutOrder = #col:GetChildren(),
	}, col, C.SecTop, C.SecBot, 90, "SecTop", "SecBot")
	Stroke(sec, T.AccentDim, 1, "AccentDim")
	Round(sec, 3)
	if title then
		local h = GFrame({ Size = UDim2.new(1, 0, 0, 20) }, sec, C.HeadTop, C.HeadBot, 90, "HeadTop", "HeadBot")
		Round(h, 3)
		GFrame({ Position = UDim2.fromOffset(0, 3), Size = UDim2.new(0, 2, 1, -6) }, h, T.AccentLight, T.AccentDark, 90, "AccentLight", "AccentDark")
		Text({ Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -10, 1, 0), Text = title }, h, "Text")
	end
	local content = Frame({
		Position = UDim2.fromOffset(0, title and 22 or 0), Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = AUTO_Y, BackgroundTransparency = 1,
	}, sec)
	List(content, 5)
	Pad(content, 8, 4, 8, 8)
	return Elements(content, (title or "") .. "/")
end

--// ============================================================
--// Window
--// ============================================================
local window = GFrame({
	Name = "Window", Position = UDim2.new(0.5, -300, 0.5, -240), Size = UDim2.fromOffset(600, 480),
}, gui, C.WinTop, C.WinBot, 90, "WinTop", "WinBot")
Round(window, 4)
local winStroke = Stroke(window, Color3.new(1, 1, 1))
Grad(winStroke, Color3.fromRGB(70, 70, 74), Color3.fromRGB(22, 22, 24))

local topLine = Frame({ Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = WHITE }, window)
mk("UIGradient", {
	Color = ColorSequence.new(T.AccentLight, T.AccentDark),
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1),
	}),
}, topLine)

local titleBar = Frame({ Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1 }, window)
local titleLbl = Text({ Position = UDim2.fromOffset(10, 2), Size = UDim2.new(1, -10, 1, -2), Text = "Vextar" }, titleBar, "Text")
makeDraggable(titleBar, window)

local body = GFrame({ Position = UDim2.fromOffset(6, 24), Size = UDim2.new(1, -12, 1, -30) }, window, C.BodyTop, C.BodyBot, 90, "BodyTop", "BodyBot")
Round(body, 3)
local bodyStroke = Stroke(body, Color3.new(1, 1, 1))
Grad(bodyStroke, T.AccentLight, T.AccentDark)

local tabBar = GFrame({ Size = UDim2.new(1, 0, 0, 24) }, body, C.HeadTop, C.HeadBot, 90, "HeadTop", "HeadBot")
Round(tabBar, 3)
mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder }, tabBar)
local pages = Frame({ Position = UDim2.fromOffset(6, 32), Size = UDim2.new(1, -12, 1, -38), BackgroundTransparency = 1 }, body)

local Tabs = {}
local function showTab(t)
	for _, x in ipairs(Tabs) do
		x.Page.Visible = (x == t)
		x.Button.TextColor3 = (x == t) and T.Text or T.Dim
		x.Underline.Visible = (x == t)
	end
end

local function addTab(name)
	local tab = {}
	tab.Button = Button({ Size = UDim2.fromOffset(#name * 7 + 20, 24), Text = name, TextColor3 = T.Dim, LayoutOrder = #Tabs + 1 }, tabBar, "Dim")
	tab.Underline = GFrame({
		AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 0),
		Size = UDim2.new(1, -8, 0, 2), Visible = false,
	}, tab.Button, T.AccentLight, T.AccentDark, 0, "AccentLight", "AccentDark")
	tab.Page = Frame({ Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false }, pages)
	function tab:Columns()
		local function col(pos, size)
			local c = mk("ScrollingFrame", {
				Position = pos, Size = size, BackgroundTransparency = 1, BorderSizePixel = 0,
				ScrollBarThickness = 3, ScrollBarImageColor3 = T.Accent,
				CanvasSize = UDim2.new(), AutomaticCanvasSize = AUTO_Y,
			}, tab.Page)
			List(c, 6)
			return c
		end
		return col(UDim2.new(0, 0, 0, 0), UDim2.new(0.5, -3, 1, 0)), col(UDim2.new(0.5, 3, 0, 0), UDim2.new(0.5, -3, 1, 0))
	end
	tab.Button.MouseButton1Click:Connect(function() showTab(tab) end)
	table.insert(Tabs, tab)
	return tab
end

--// ============================================================
--// Keybind list
--// ============================================================
kbFrame = GFrame({
	Name = "KeybindList", Position = UDim2.fromOffset(20, 260), Size = UDim2.fromOffset(0, 0),
	AutomaticSize = Enum.AutomaticSize.XY, Visible = true,
}, gui, C.WinTop, C.WinBot, 90, "WinTop", "WinBot")
Round(kbFrame, 4)
local kbStroke = Stroke(kbFrame, Color3.new(1, 1, 1))
Grad(kbStroke, T.AccentLight, T.AccentDark)
local kbLine = Frame({ Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = WHITE }, kbFrame)
mk("UIGradient", {
	Color = ColorSequence.new(T.AccentLight, T.AccentDark),
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1),
	}),
}, kbLine)
local kbTitle = Text({
	Position = UDim2.fromOffset(10, 2), Size = UDim2.fromOffset(0, 22),
	AutomaticSize = Enum.AutomaticSize.X, RichText = true, TextXAlignment = LEFT,
}, kbFrame, "Text")
kbList = Frame({
	Position = UDim2.fromOffset(0, 26), Size = UDim2.fromOffset(0, 0),
	AutomaticSize = Enum.AutomaticSize.XY, BackgroundTransparency = 1,
}, kbFrame)
List(kbList, 4)
Pad(kbList, 10, 0, 10, 10)
makeDraggable(kbFrame, kbFrame)

--// Теперь renderBind может безопасно работать с kbList
renderBindRef = function(bind)
	-- Update the menu even when no key is assigned and the HUD row is hidden.
	if bind.modeButton and bind.modeButton.Parent then
		bind.modeButton.Text = "[" .. bind.mode .. "]"
	end
	if not bind.row or not bind.row.Parent then
		bind.row = Text({
			Size = UDim2.fromOffset(0, 14), AutomaticSize = Enum.AutomaticSize.X,
			RichText = true, TextXAlignment = LEFT,
			LayoutOrder = #kbList:GetChildren() + 1,
		}, kbList, "Dim")
		if not bind.row:FindFirstChild("Hit") then
			local hit = Button({ Size = UDim2.fromScale(1, 1), Text = "" }, bind.row)
			hit.Name = "Hit"
			hit.MouseButton1Click:Connect(function()
				if Vextar.Listening then return end
				local i = table.find(BIND_MODES, bind.mode) or 1
				local nxt = BIND_MODES[(i % #BIND_MODES) + 1]
				if bind.name ~= "Menu Bind" then updateBindMode(bind, nxt) end
			end)
		end
	end
	if not bind.key then
		bind.row.Visible = false
		return
	end
	bind.row.Visible = true
	local modeTxt = bind.active and (bind.mode .. " •") or bind.mode
	local keyName = bind.key.Name or "None"
	bind.row.Text = string.format(
		'[<font color="#%s">%s</font>] %s - <font color="#%s">%s</font>',
		bindHex(), keyName, bind.name, bindHex(), modeTxt
	)
	bind.row.TextTransparency = bind.active and 0 or 0.15
end

function Vextar._onKeybindCreated(name, default)
	local bind = ensureBind(name)
	bind.key = default
	bind.mode = name == "Menu Bind" and "Toggle" or (bind.mode or "Hold")
	bind.active = false
	renderBind(bind)
end

function Vextar._onKeybindChanged(name, key)
	local bind = Binds[name]
	if bind then updateBindKey(bind, key) end
end

local function fireBind(bind, down)
	if bind.mode == "None" or not bind.key then return end
	if down then
		if bind.pressed then return end
		bind.pressed = true
	else
		if not bind.pressed then return end
		bind.pressed = false
	end
	if bind.mode == "Hold" then
		if bind.active ~= down then notifyBind(bind, down) end
	elseif bind.mode == "Toggle" and down then
		notifyBind(bind, not bind.active)
	end
end

local bindBeganConnection = UIS.InputBegan:Connect(function(i, gp)
	if gp or Vextar.Listening or UIS:GetFocusedTextBox() then return end
	for _, bind in pairs(Binds) do
		if isInputMatch(bind, i) then fireBind(bind, true) end
	end
end)
local bindEndedConnection = UIS.InputEnded:Connect(function(i)
	for _, bind in pairs(Binds) do
		if isInputMatch(bind, i) then fireBind(bind, false) end
	end
end)
local bindFocusConnection = UIS.WindowFocusReleased:Connect(function()
	for _, bind in pairs(Binds) do
		if bind.mode == "Hold" then resetBind(bind) else bind.pressed = false end
	end
end)
gui.Destroying:Connect(function()
	bindBeganConnection:Disconnect(); bindEndedConnection:Disconnect(); bindFocusConnection:Disconnect()
end)

function Vextar.SetBind(name, key, cb, mode)
	local bind = ensureBind(name)
	resetBind(bind)
	bind.cb = cb
	updateBindMode(bind, mode or "Hold")
	local reg
	for rpath, r in pairs(Vextar.Registry) do
		if r.type == "keybind" and rpath:match("([^/]+)$") == name then
			reg = r; break
		end
	end
	if reg and reg.obj and reg.obj.Set then
		reg.obj:Set(key, true)
	else
		updateBindKey(bind, key)
	end
	return bind
end

function Vextar.RemoveBind(name)
	local bind = Binds[name]
	if not bind then return end
	for path, reg in pairs(Vextar.Registry) do
		if reg.type == "keybind" and path:match("([^/]+)$") == name then
			reg.obj:Set(nil, false)
			return
		end
	end
	resetBind(bind)
	if bind.row then bind.row:Destroy() end
	Binds[name] = nil
end

--// ============================================================
--// ESP Preview
--// ============================================================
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
	if previewDestroyed then return end
	if espIdleTrack then espIdleTrack:Stop(); espIdleTrack = nil end
	if espModel then
		espModel:Destroy()
		espModel = nil
	end
	local model = getEspSourceModel()
	if previewDestroyed then if model then model:Destroy() end; return end
	if not model then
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

task.spawn(function()
	if not LP.Character then LP.CharacterAdded:Wait() end
	refreshEspModel()
end)
local appearanceConnection = LP.CharacterAppearanceLoaded:Connect(refreshEspModel)
local previewAnimationConnection = espPreview:GetPropertyChangedSignal("Visible"):Connect(function()
	if espIdleTrack then espIdleTrack:AdjustSpeed(espPreview.Visible and 1 or 0) end
end)
gui.Destroying:Connect(function()
	previewDestroyed = true
	appearanceConnection:Disconnect(); previewAnimationConnection:Disconnect()
	if espIdleTrack then espIdleTrack:Stop(); espIdleTrack = nil end
end)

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
			for _, sign in ipairs(signs) do
				local v = cf:PointToWorldSpace(Vector3.new(half.X*sign[1], half.Y*sign[2], half.Z*sign[3]))
				lo = Vector3.new(math.min(lo.X,v.X), math.min(lo.Y,v.Y), math.min(lo.Z,v.Z))
				hi = Vector3.new(math.max(hi.X,v.X), math.max(hi.Y,v.Y), math.max(hi.Z,v.Z))
			end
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
			if pa and pb then edges[i] = {pa,pb} end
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
	local liveConnection = RunService.RenderStepped:Connect(drawLive)

	local callbacks = Vextar.Callbacks
	callbacks.ESPEnabled = function(on)
		P.enabled = on == true
		updateVisibility()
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
			if not frameConnection then frameConnection = RunService.RenderStepped:Connect(drawPreview) end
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
		liveConnection:Disconnect()
		playerRemovingConnection:Disconnect()
		clearLive()
		liveGui:Destroy()
	end)
end

window:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() Vextar._syncEspPreview() end)
window:GetPropertyChangedSignal("Position"):Connect(function() Vextar._syncEspPreview() end)

--// ============================================================
--// Config
--// ============================================================
local CONFIG_DIR = "Vextar/configs"
local HAS_FS = (typeof(writefile) == "function") and (typeof(readfile) == "function")
	and (typeof(isfile) == "function") and (typeof(listfiles) == "function")
	and (typeof(isfolder) == "function") and (typeof(makefolder) == "function")

if HAS_FS then
	pcall(function()
		if not isfolder("Vextar") then makefolder("Vextar") end
		if not isfolder(CONFIG_DIR) then makefolder(CONFIG_DIR) end
	end)
end

local function serializeValue(v)
	if type(v) == "boolean" then return v and "true" or "false" end
	if type(v) == "number" then return tostring(v) end
	if type(v) == "string" then return string.format("%q", v) end
	return "nil"
end

local function serializeEntry(path, kind, obj)
	if kind == "toggle" then
		return string.format("[%q] = {t=\"b\", v=%s},", path, serializeValue(obj:Get()))
	elseif kind == "slider" then
		return string.format("[%q] = {t=\"n\", v=%s},", path, serializeValue(obj:Get()))
	elseif kind == "color" then
		local c = obj:Get()
		return string.format("[%q] = {t=\"c\", v={r=%f,g=%f,b=%f}},", path, c.r, c.g, c.b)
	elseif kind == "listbox" then
		local v = obj:Get()
		return string.format("[%q] = {t=\"s\", v=%s},", path, v and serializeValue(v) or "nil")
	elseif kind == "keybind" then
		local k = obj:Get()
		local b = Binds[path:match("([^/]+)$")]
		local mode = b and b.mode or "Hold"
		local keyStr = serializeInput(k)
		return string.format("[%q] = {t=\"k\", v=%q, m=%q},", path, keyStr or "nil", mode)
	end
	return ""
end

local function gatherConfig()
	local lines = { "return {" }
	for path, entry in pairs(Vextar.Registry) do
		local s = serializeEntry(path, entry.type, entry.obj)
		if s ~= "" then table.insert(lines, s) end
	end
	table.insert(lines, "}")
	return table.concat(lines, "\n")
end

local function applyConfig(tbl)
	local total, matched, applied = 0, 0, 0
	for path, entry in pairs(tbl) do
		local reg = Vextar.Registry[path]
		if reg and reg.type == "keybind" and entry.t == "k" then
			local bind = Binds[path:match("([^/]+)$")]
			if bind then
				updateBindMode(bind, entry.m or "Hold")
				reg.obj:Set(deserializeInput(entry.v), true)
			end
		end
	end
	for path, entry in pairs(tbl) do
		total += 1
		local reg = Vextar.Registry[path]
		if reg then
			matched += 1
			local kind, val = entry.t, entry.v
			local ok, err = pcall(function()
				if kind == "b" and reg.type == "toggle" then
					local now = val == true
					local changed = reg.obj:Get() ~= now
					reg.obj:Set(now, not changed)
					applied += 1
				elseif kind == "n" and reg.type == "slider" then
					local now = tonumber(val) or 0
					local changed = reg.obj:Get() ~= now
					reg.obj:Set(now, not changed)
					applied += 1
				elseif kind == "c" and reg.type == "color" then
					local now = Color3.new(val.r or 0, val.g or 0, val.b or 0)
					local old = reg.obj:Get()
					local changed = old.R ~= now.R or old.G ~= now.G or old.B ~= now.B
					reg.obj:Set(now, not changed)
					applied += 1
				elseif kind == "s" and reg.type == "listbox" then
					if val and reg.obj:Get() ~= val then reg.obj:Set(val, false); applied += 1 end
				elseif kind == "k" and reg.type == "keybind" then
					applied += 1
				end
			end)
			if not ok then warn("[Vextar] apply error on " .. path .. ": " .. tostring(err)) end
		end
	end
	print(string.format("[Vextar] applyConfig: total=%d matched=%d applied=%d", total, matched, applied))
end

function Vextar.Callbacks.ConfigSave(name)
	if not name or name == "" then return end
	name = name:gsub("[/\\:*?\"<>|]", "_")
	local content = gatherConfig()
	if HAS_FS then
		local ok, err = pcall(writefile, CONFIG_DIR .. "/" .. name .. ".txt", content)
		if not ok then warn("[Vextar] save failed:", err) end
	else
		Vextar.ConfigMemory[name] = content
	end
	if Vextar._refreshConfigs then Vextar._refreshConfigs() end
end

function Vextar.Callbacks.ConfigLoad(name)
	if not name or name == "" then return end
	name = name:gsub("[/\\:*?\"<>|]", "_")
	local content
	if HAS_FS then
		local path = CONFIG_DIR .. "/" .. name .. ".txt"
		if not isfile(path) then return end
		local ok, data = pcall(readfile, path)
		if not ok then return end
		content = data
	else
		content = Vextar.ConfigMemory[name]
	end
	if not content then return end
	local fn = loadstring(content)
	if not fn then return end
	local ok, tbl = pcall(fn)
	if ok and type(tbl) == "table" then applyConfig(tbl) end
end

function Vextar.Callbacks.ConfigDelete(name)
	if not name or name == "" then return end
	name = name:gsub("[/\\:*?\"<>|]", "_")
	if HAS_FS then
		local path = CONFIG_DIR .. "/" .. name .. ".txt"
		if isfile(path) then pcall(delfile, path) end
	else
		Vextar.ConfigMemory[name] = nil
	end
	if Vextar._refreshConfigs then Vextar._refreshConfigs() end
end

function Vextar.Callbacks.ConfigRefresh()
	if Vextar._refreshConfigs then Vextar._refreshConfigs() end
end

--// ============================================================
--// Color Picker
--// ============================================================
local CP
do
	local cpOpen = false
	local targetCb = nil
	local current = { r = 1, g = 1, b = 1 }

	local frame = GFrame({
		Name = "ColorPicker", Position = UDim2.new(0.5, -120, 0.5, -100),
		Size = UDim2.fromOffset(240, 200), Visible = false, ZIndex = 50,
	}, gui, C.WinTop, C.WinBot, 90, "WinTop", "WinBot")
	Round(frame, 4)
	local st = Stroke(frame, Color3.new(1, 1, 1), 1)
	Grad(st, T.AccentLight, T.AccentDark, 90, "AccentLight", "AccentDark")
	local tp = Frame({ Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = WHITE, ZIndex = 51 }, frame)
	mk("UIGradient", {
		Color = ColorSequence.new(T.AccentLight, T.AccentDark),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1),
		}),
	}, tp)
	local tb = Frame({ Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, ZIndex = 51 }, frame)
	local title = Text({
		Position = UDim2.fromOffset(10, 2), Size = UDim2.new(1, -50, 1, -2),
		Text = "Color", ZIndex = 51,
	}, tb, "Text")
	makeDraggable(tb, frame)

	local prev = GFrame({ Position = UDim2.fromOffset(10, 32), Size = UDim2.fromOffset(60, 60), ZIndex = 51 }, frame,
		Color3.new(1,1,1), Color3.new(1,1,1))
	Stroke(prev, T.Outline, 1, "Outline")
	Round(prev, 3)

	local hexBox = Input(frame, { Position = UDim2.fromOffset(80, 32), Size = UDim2.fromOffset(150, 22), ZIndex = 51 }, "#FFFFFF", "#FFFFFF")
	hexBox.ZIndex = 52

	local function mkSlider(y, lblText, key)
		local lbl = Text({ Position = UDim2.fromOffset(10, y), Size = UDim2.fromOffset(12, 14), Text = lblText, ZIndex = 51 }, frame, "Text")
		local bar = GFrame({ Position = UDim2.fromOffset(24, y + 2), Size = UDim2.fromOffset(180, 10), ZIndex = 51 }, frame, C.InTop, C.InBot, 90, "InTop", "InBot")
		Stroke(bar, T.Outline, 1, "Outline")
		Round(bar, 2)
		local fill = GFrame({ Size = UDim2.fromScale(0, 1), ZIndex = 52 }, bar, T.AccentLight, T.AccentDark, 90, "AccentLight", "AccentDark")
		Round(fill, 2)
		local valLbl = Text({ Position = UDim2.fromOffset(210, y), Size = UDim2.fromOffset(24, 14), TextXAlignment = RIGHT, ZIndex = 51 }, frame, "Dim")
		local function setFromX(x)
			local a, w = bar.AbsolutePosition.X, bar.AbsoluteSize.X
			if w <= 0 then return end
			local v = math.clamp((x - a) / w, 0, 1)
			current[key] = v
			fill.Size = UDim2.fromScale(v, 1)
			valLbl.Text = tostring(math.floor(v * 255 + 0.5))
			prev:FindFirstChildOfClass("UIGradient").Color = ColorSequence.new(
				Color3.new(current.r, current.g, current.b),
				Color3.new(current.r, current.g, current.b)
			)
			hexBox.Text = string.format("#%02X%02X%02X",
				math.floor(current.r * 255 + 0.5),
				math.floor(current.g * 255 + 0.5),
				math.floor(current.b * 255 + 0.5))
		end
		bindDrag(bar, nil, function(i) setFromX(i.Position.X) end, true)
		return { fill = fill, val = valLbl, setFromX = setFromX, bar = bar }
	end

	local rS = mkSlider(100, "R", "r")
	local gS = mkSlider(118, "G", "g")
	local bS = mkSlider(136, "B", "b")

	local function syncSliders()
		rS.fill.Size = UDim2.fromScale(current.r, 1); rS.val.Text = tostring(math.floor(current.r * 255 + 0.5))
		gS.fill.Size = UDim2.fromScale(current.g, 1); gS.val.Text = tostring(math.floor(current.g * 255 + 0.5))
		bS.fill.Size = UDim2.fromScale(current.b, 1); bS.val.Text = tostring(math.floor(current.b * 255 + 0.5))
		hexBox.Text = string.format("#%02X%02X%02X",
			math.floor(current.r * 255 + 0.5),
			math.floor(current.g * 255 + 0.5),
			math.floor(current.b * 255 + 0.5))
		prev:FindFirstChildOfClass("UIGradient").Color = ColorSequence.new(
			Color3.new(current.r, current.g, current.b),
			Color3.new(current.r, current.g, current.b))
	end

	hexBox.FocusLost:Connect(function()
		local hex = hexBox.Text:gsub("#", "")
		local ok, r, g, b = pcall(function()
			return tonumber(hex:sub(1,2), 16), tonumber(hex:sub(3,4), 16), tonumber(hex:sub(5,6), 16)
		end)
		if ok and r and g and b then
			current.r = r / 255; current.g = g / 255; current.b = b / 255
			syncSliders()
		else
			syncSliders()
		end
	end)

	local okBtn = GFrame({ Position = UDim2.fromOffset(10, 160), Size = UDim2.fromOffset(105, 22), ZIndex = 51 }, frame, C.BtnTop, C.BtnBot, 90, "BtnTop", "BtnBot")
	Stroke(okBtn, T.Outline, 1, "Outline")
	Round(okBtn, 3)
	local okb = Button({ Size = UDim2.fromScale(1, 1), Text = "Apply", ZIndex = 52 }, okBtn, "Text")
	local cancelBtn = GFrame({ Position = UDim2.fromOffset(125, 160), Size = UDim2.fromOffset(105, 22), ZIndex = 51 }, frame, C.BtnTop, C.BtnBot, 90, "BtnTop", "BtnBot")
	Stroke(cancelBtn, T.Outline, 1, "Outline")
	Round(cancelBtn, 3)
	local cb = Button({ Size = UDim2.fromScale(1, 1), Text = "Cancel", ZIndex = 52 }, cancelBtn, "Text")

	okb.MouseButton1Click:Connect(function()
		frame.Visible = false
		cpOpen = false
		if targetCb then
			local c = Color3.new(current.r, current.g, current.b)
			targetCb(c)
		end
	end)
	cb.MouseButton1Click:Connect(function()
		frame.Visible = false
		cpOpen = false
	end)

	CP = {
		open = function(titleText, color, cb)
			targetCb = cb
			current.r = color.R; current.g = color.G; current.b = color.B
			title.Text = titleText or "Color"
			syncSliders()
			frame.Visible = true
			cpOpen = true
		end,
		close = function()
			frame.Visible = false
			cpOpen = false
		end,
		isOpen = function() return cpOpen end,
	}
end
Vextar.ColorPicker = CP

--// ============================================================
--// Theme serialize
--// ============================================================
local THEME_DIR = "Vextar/themes"
if HAS_FS then
	pcall(function()
		if not isfolder(THEME_DIR) then makefolder(THEME_DIR) end
	end)
end

local THEME_KEYS_T = { "Accent", "AccentLight", "AccentDark", "AccentDim", "Outline", "Text", "Dim" }
local THEME_KEYS_C = { "WinTop", "WinBot", "BodyTop", "BodyBot", "SecTop", "SecBot",
	"HeadTop", "HeadBot", "BtnTop", "BtnBot", "InTop", "InBot", "OffTop", "OffBot" }

local function gatherTheme()
	local lines = { "return {" }
	for _, k in ipairs(THEME_KEYS_T) do
		local c = T[k]
		table.insert(lines, string.format("[%q] = {r=%f,g=%f,b=%f},", k, c.R, c.G, c.B))
	end
	for _, k in ipairs(THEME_KEYS_C) do
		local c = C[k]
		table.insert(lines, string.format("[%q] = {r=%f,g=%f,b=%f},", k, c.R, c.G, c.B))
	end
	table.insert(lines, "}")
	return table.concat(lines, "\n")
end

local function applyTheme(tbl)
	for k, v in pairs(tbl) do
		if type(v) == "table" and v.r and v.g and v.b then
			Theme.SetColor(k, Color3.new(v.r, v.g, v.b))
		end
	end
end

function Vextar.Callbacks.ThemeSave(name)
	if not name or name == "" then return end
	name = name:gsub("[/\\:*?\"<>|]", "_")
	local content = gatherTheme()
	if HAS_FS then
		local ok, err = pcall(writefile, THEME_DIR .. "/" .. name .. ".txt", content)
		if not ok then warn("[Vextar] theme save failed:", err) end
	else
		Vextar.ThemeMemory[name] = content
	end
	if Vextar._refreshThemes then Vextar._refreshThemes() end
end

function Vextar.Callbacks.ThemeLoad(name)
	if not name or name == "" then return end
	name = name:gsub("[/\\:*?\"<>|]", "_")
	local content
	if HAS_FS then
		local path = THEME_DIR .. "/" .. name .. ".txt"
		if not isfile(path) then return end
		local ok, data = pcall(readfile, path)
		if not ok then return end
		content = data
	else
		content = Vextar.ThemeMemory[name]
	end
	if not content then return end
	local fn = loadstring(content)
	if not fn then return end
	local ok, tbl = pcall(fn)
	if ok and type(tbl) == "table" then applyTheme(tbl) end
end

function Vextar.Callbacks.ThemeDelete(name)
	if not name or name == "" then return end
	name = name:gsub("[/\\:*?\"<>|]", "_")
	if HAS_FS then
		local path = THEME_DIR .. "/" .. name .. ".txt"
		if isfile(path) then pcall(delfile, path) end
	else
		Vextar.ThemeMemory[name] = nil
	end
	if Vextar._refreshThemes then Vextar._refreshThemes() end
end

function Vextar.Callbacks.ThemeRefresh()
	if Vextar._refreshThemes then Vextar._refreshThemes() end
end

function Vextar.Callbacks.ThemeReset()
	for k, v in pairs(THEME_DEFAULTS.T) do Theme.SetColor(k, v) end
	for k, v in pairs(THEME_DEFAULTS.C) do Theme.SetColor(k, v) end
	if Vextar._refreshThemeSwatches then Vextar._refreshThemeSwatches() end
end

--// ============================================================
--// COMBAT
--// ============================================================
local combat = addTab("Combat")
do
	local L, R = combat:Columns()

	local aim = Section(L, "Aimbot")
	local aimEnabled = aim:Toggle("Enabled", false, function(on) Vextar.Callbacks.AimbotEnabled(on) end)
	aim:Keybind("Aim Key", nil, nil)
	linkBind("Aim Key", aimEnabled)
	aim:Slider("FOV", { Min = 0, Max = 360, Default = 0, Suffix = "°" }, function(v) Vextar.Callbacks.AimbotFOV(v) end)
	aim:Slider("Smoothing", { Min = 1, Max = 30, Default = 1, Decimals = 1 }, function(v) Vextar.Callbacks.AimbotSmoothing(v) end)
	aim:Colorpicker("FOV Color", Color3.fromRGB(205, 70, 70), function(color) Vextar.Callbacks.AimbotFOVColor(color) end)

	local aimTarget = Section(L, "Target")
	local hitboxList = aimTarget:Listbox({ "Head", "Chest", "Stomach", "Closest Part" }, 70, function(v) Vextar.Callbacks.AimbotHitbox(v) end)
	hitboxList:Set("Head", true)
	Vextar.Registry["Target/Hitbox"] = { type = "listbox", obj = hitboxList, path = "Target/Hitbox" }
	aimTarget:Toggle("Team Check", false, function(on) Vextar.Callbacks.AimbotTeamCheck(on) end)
	aimTarget:Toggle("Wall Check", false, function(on) Vextar.Callbacks.AimbotWallCheck(on) end)
	aimTarget:Toggle("Draw FOV", false, function(on) Vextar.Callbacks.AimbotDrawFOV(on) end)

	local weapon = Section(L, "Weapon")
	weapon:Toggle("No Recoil", false, function(on) Vextar.Callbacks.NoRecoil(on) end)
	weapon:Toggle("No Spread", false, function(on) Vextar.Callbacks.NoSpread(on) end)
	weapon:Toggle("Rapid Fire", false, function(on) Vextar.Callbacks.RapidFire(on) end)
	weapon:Slider("Fire Rate", { Min = 1, Max = 5, Default = 1, Decimals = 1, Suffix = "x" }, function(v) Vextar.Callbacks.FireRate(v) end)
	weapon:Toggle("Fast Reload", false, function(on) Vextar.Callbacks.FastReload(on) end)
	weapon:Slider("Reload Speed", { Min = 1, Max = 5, Default = 1, Decimals = 1, Suffix = "x" }, function(v) Vextar.Callbacks.ReloadSpeed(v) end)

	local trig = Section(R, "Triggerbot")
	local trigEnabled = trig:Toggle("Enabled", false, function(on) Vextar.Callbacks.TriggerbotEnabled(on) end)
	trig:Slider("Delay", { Min = 0, Max = 500, Default = 0, Suffix = "ms" }, function(v) Vextar.Callbacks.TriggerbotDelay(v) end)
	trig:Keybind("Trigger Key", nil, nil)
	linkBind("Trigger Key", trigEnabled)

	local silent = Section(R, "Silent Aimbot")
	local silentEnabled = silent:Toggle("Enabled", false, function(on) Vextar.Callbacks.SilentEnabled(on) end)
	silent:Keybind("Silent Key", nil, nil)
	linkBind("Silent Key", silentEnabled)
	silent:Slider("FOV", { Min = 0, Max = 500, Default = 160, Suffix = " px" }, function(v) Vextar.Callbacks.SilentFOV(v) end)
	silent:Slider("Hit Chance", { Min = 0, Max = 100, Default = 85, Suffix = "%" }, function(v) Vextar.Callbacks.SilentHitChance(v) end)
	silent:Slider("Head Chance", { Min = 0, Max = 100, Default = 55, Suffix = "%" }, function(v) Vextar.Callbacks.SilentHeadChance(v) end)
	silent:Colorpicker("FOV Color", Color3.fromRGB(205, 70, 70), function(color) Vextar.Callbacks.SilentFOVColor(color) end)
	silent:Toggle("Wall Check", true, function(on) Vextar.Callbacks.SilentWallCheck(on) end)
	silent:Toggle("Players", true, function(on) Vextar.Callbacks.SilentPlayers(on) end)
	silent:Toggle("Bots", true, function(on) Vextar.Callbacks.SilentBots(on) end)
	silent:Toggle("Draw FOV", false, function(on) Vextar.Callbacks.SilentDrawFOV(on) end)
end

--// ============================================================
--// MISC
--// ============================================================
local misc = addTab("Misc")
do
	local L, R = misc:Columns()

	local move = Section(L, "Movement")
	local ws = move:Toggle("WalkSpeed", false, function(on) Vextar.Callbacks.WalkSpeedEnabled(on) end)
	move:Slider("Speed", { Min = 16, Max = 200, Default = 16 }, function(v) Vextar.Callbacks.WalkSpeedValue(v) end)
	local jp = move:Toggle("JumpPower", false, function(on) Vextar.Callbacks.JumpPowerEnabled(on) end)
	move:Slider("Jump", { Min = 50, Max = 300, Default = 50 }, function(v) Vextar.Callbacks.JumpPowerValue(v) end)
	move:Keybind("NoClip Key", nil, nil)

	local util = Section(L, "Utility")
	util:Toggle("Fullbright", false, function(on) Vextar.Callbacks.Fullbright(on) end)
	local noClipToggle = util:Toggle("NoClip", false, function(on) Vextar.Callbacks.NoClip(on) end)
	linkBind("NoClip Key", noClipToggle)
	util:Toggle("Anti-AFK", false, function(on) Vextar.Callbacks.AntiAFK(on) end)

	local server = Section(R, "Server")
	server:Button("Server Hop", function() Vextar.Callbacks.ServerHop() end)
	server:Button("Rejoin", function() Vextar.Callbacks.Rejoin() end)
	server:Label("Server Hop ищет публичный сервер с наименьшим пингом. Rejoin переподключает к текущему.")
end

--// ============================================================
--// VISUAL
--// ============================================================
local visual = addTab("Visual")
do
	local L, R = visual:Columns()

	local espMain = Section(L, "ESP")
	espMain:Toggle("Enabled", false, function(on) Vextar.Callbacks.ESPEnabled(on) end, {})
	espMain:Toggle("Boxes", false, function(on) Vextar.Callbacks.ESPBoxes(on) end)
	espMain:Toggle("Skeleton", false, function(on) Vextar.Callbacks.ESPSkeleton(on) end)
	espMain:Toggle("Name", false, function(on) Vextar.Callbacks.ESPName(on) end)
	espMain:Toggle("Health Bar", false, function(on) Vextar.Callbacks.ESPHealth(on) end)
	espMain:Toggle("Distance", false, function(on) Vextar.Callbacks.ESPDistance(on) end)
	espMain:Toggle("Team Check", false, function(on) Vextar.Callbacks.ESPTeamCheck(on) end)

	local espStyle = Section(L, "Box Style")
	local boxStyle = espStyle:Listbox({ "2D", "Corner", "3D" }, 60, function(v) Vextar.Callbacks.ESPBoxStyle(v) end)
	boxStyle:Set("2D", true)
	Vextar.Registry["Box Style/Selection"] = { type = "listbox", obj = boxStyle, path = "Box Style/Selection" }

	local chams = Section(R, "Chams")
	chams:Toggle("Enabled", false, function(on) Vextar.Callbacks.ESPChamsEnabled(on) end)
	chams:Colorpicker("Chams Color", Color3.fromRGB(255, 60, 60), function(c) Vextar.Callbacks.ESPChamsColor(c) end)
	chams:Slider("Transparency", { Min = 0, Max = 1, Default = 0, Decimals = 2 }, function(v) Vextar.Callbacks.ESPChamsTransparency(v) end)

	local tracer = Section(R, "Tracers")
	tracer:Toggle("Enabled", false, function(on) Vextar.Callbacks.ESPTracerEnabled(on) end)
	local tracerFrom = tracer:Listbox({ "Top", "Center", "Mouse" }, 60, function(v) Vextar.Callbacks.ESPTracerFrom(v) end)
	tracerFrom:Set("Top", true)
	Vextar.Registry["Tracers/Origin"] = { type = "listbox", obj = tracerFrom, path = "Tracers/Origin" }

	local colors = Section(R, "Colors")
	colors:Colorpicker("Box", Color3.fromRGB(255, 255, 255), function(c) Vextar.Callbacks.ESPBoxColor(c) end)
	colors:Colorpicker("Skeleton", Color3.fromRGB(255, 255, 255), function(c) Vextar.Callbacks.ESPSkeletonColor(c) end)
	colors:Colorpicker("Text", Color3.fromRGB(255, 255, 255), function(c) Vextar.Callbacks.ESPTextColor(c) end)
	colors:Slider("Text Size", { Min = 8, Max = 20, Default = 8 }, function(v) Vextar.Callbacks.ESPTextSize(v) end)
end

--// ============================================================
--// PLAYERS
--// ============================================================
local plTab = addTab("Players")
do
	local page = plTab.Page
	local priorities, selectedPlayer, filter = {}, nil, ""
	local NEXT = { Neutral = "Friend", Friend = "Enemy", Enemy = "Neutral" }
	local PRIO_COLORS = { Neutral = T.Text, Friend = Color3.fromRGB(110, 200, 110), Enemy = T.Accent }

	local search = Input(page, { Size = UDim2.new(1, 0, 0, 22) }, "Search", "")
	local listBox = GFrame({ Position = UDim2.fromOffset(0, 28), Size = UDim2.new(1, 0, 1, -122) }, page, C.InTop, C.InBot, 90, "InTop", "InBot")
	Stroke(listBox, T.Outline, 1, "Outline")
	Round(listBox, 3)
	local head = GFrame({ Size = UDim2.new(1, 0, 0, 20) }, listBox, C.HeadTop, C.HeadBot, 90, "HeadTop", "HeadBot")
	Round(head, 3)
	for i, h in ipairs({ "Name", "Team", "Priority" }) do
		Text({ Position = UDim2.new((i - 1) / 3, 0, 0, 0), Size = UDim2.new(1 / 3, 0, 1, 0), Text = h, TextXAlignment = CENTER }, head, "Text")
	end
	local rowsHolder = mk("ScrollingFrame", {
		Position = UDim2.fromOffset(0, 22), Size = UDim2.new(1, 0, 1, -22),
		BackgroundTransparency = 1, BorderSizePixel = 0,
		ScrollBarThickness = 3, ScrollBarImageColor3 = T.Accent,
		CanvasSize = UDim2.new(), AutomaticCanvasSize = AUTO_Y,
	}, listBox)
	List(rowsHolder)

	local panel = GFrame({ Position = UDim2.new(0, 0, 1, -88), Size = UDim2.new(1, 0, 0, 88) }, page, C.SecTop, C.SecBot, 90, "SecTop", "SecBot")
	Stroke(panel, T.AccentDim, 1, "AccentDim")
	Round(panel, 3)
	local avatar = mk("ImageLabel", {
		Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(52, 52),
		BackgroundColor3 = C.OffBot, BorderSizePixel = 0,
	}, panel)
	Stroke(avatar, T.Outline, 1, "Outline")
	Round(avatar, 3)
	local nameLbl = Text({ Position = UDim2.fromOffset(74, 10), Size = UDim2.new(0.5, 0, 0, 14), Text = "Name: -" }, panel, "Text")
	local prioLbl = Text({ Position = UDim2.fromOffset(74, 26), Size = UDim2.new(0.5, 0, 0, 14), Text = "Priority: -" }, panel, "Text")
	local teamLbl = Text({ Position = UDim2.fromOffset(74, 42), Size = UDim2.new(0.5, 0, 0, 14), Text = "Team: -" }, panel, "Text")

	local right = Frame({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 8), Size = UDim2.fromOffset(124, 74), BackgroundTransparency = 1 }, panel)
	Text({ Size = UDim2.new(1, 0, 0, 14), Text = "Priority (click)" }, right, "Text")
	local refresh, updateInfo
	local _, prioBtn = MakeButton(right, { Position = UDim2.fromOffset(0, 16), Size = UDim2.new(1, 0, 0, 18) }, "Neutral", function()
		if selectedPlayer then
			priorities[selectedPlayer.Name] = NEXT[priorities[selectedPlayer.Name] or "Neutral"]
			updateInfo()
			refresh()
		end
	end)
	MakeButton(right, { Position = UDim2.fromOffset(0, 37), Size = UDim2.new(1, 0, 0, 18) }, "Teleport", function()
		if selectedPlayer then Vextar.Callbacks.Teleport(selectedPlayer) end
	end)
	MakeButton(right, { Position = UDim2.fromOffset(0, 58), Size = UDim2.new(1, 0, 0, 18) }, "Print Priorities", function()
		Vextar.Callbacks.PrintPriorities(priorities)
	end)

	function updateInfo()
		if not selectedPlayer then return end
		local pr = priorities[selectedPlayer.Name] or "Neutral"
		nameLbl.Text = "Name: " .. selectedPlayer.Name
		prioLbl.Text = "Priority: " .. pr
		prioLbl.TextColor3 = PRIO_COLORS[pr]
		teamLbl.Text = "Team: " .. (selectedPlayer.Team and selectedPlayer.Team.Name or "None")
		avatar.Image = "rbxthumb://type=AvatarHeadShot&id=" .. selectedPlayer.UserId .. "&w=60&h=60"
		prioBtn.Text = pr
		prioBtn.TextColor3 = PRIO_COLORS[pr]
	end

	local rows = {}
	local function removeRow(p)
		local record = rows[p]
		if not record then return end
		rows[p] = nil
		-- The team label is the only theme-registered object in this row.
		local entries = Theme.entries.Text or {}
		for i = #entries, 1, -1 do
			if entries[i].obj == record.team then table.remove(entries, i); break end
		end
		record.row:Destroy()
	end
	local function getRow(p)
		if rows[p] then return rows[p] end
		local row = Button({ Size = UDim2.new(1, 0, 0, 18) }, rowsHolder)
		local name = Text({ Size = UDim2.new(1 / 3, 0, 1, 0), Text = p.Name, TextXAlignment = CENTER }, row)
		local team = Text({ Position = UDim2.new(1 / 3, 0, 0, 0), Size = UDim2.new(1 / 3, 0, 1, 0), TextXAlignment = CENTER }, row, "Text")
		local priority = Text({ Position = UDim2.new(2 / 3, 0, 0, 0), Size = UDim2.new(1 / 3, 0, 1, 0), TextXAlignment = CENTER }, row)
		local record = { row = row, name = name, team = team, priority = priority, lowerName = p.Name:lower() }
		rows[p] = record
		row.MouseEnter:Connect(function()
			if p ~= selectedPlayer then row.BackgroundColor3 = WHITE; row.BackgroundTransparency = 0.95 end
		end)
		row.MouseLeave:Connect(function()
			if p ~= selectedPlayer then row.BackgroundTransparency = 1 end
		end)
		row.MouseButton1Click:Connect(function()
			selectedPlayer = p
			updateInfo()
			refresh()
		end)
		return record
	end
	local listDestroyed = false
	function refresh()
		if listDestroyed then return end
		local query = filter:lower()
		local seen = {}
		for i, p in ipairs(Players:GetPlayers()) do
			seen[p] = true
			local record = getRow(p)
			local pr = priorities[p.Name] or "Neutral"
			local row = record.row
			row.LayoutOrder = i
			row.Visible = query == "" or record.lowerName:find(query, 1, true) ~= nil
			row.BackgroundTransparency = p == selectedPlayer and 0.85 or 1
			if p == selectedPlayer then row.BackgroundColor3 = T.Accent end
			record.name.TextColor3 = PRIO_COLORS[pr]
			record.team.Text = p.Team and p.Team.Name or "None"
			record.priority.Text = pr
			record.priority.TextColor3 = PRIO_COLORS[pr]
		end
		for p in pairs(rows) do if not seen[p] then removeRow(p) end end
	end
	search:GetPropertyChangedSignal("Text"):Connect(function()
		filter = search.Text
		refresh()
	end)
	local added = Players.PlayerAdded:Connect(refresh)
	local removing = Players.PlayerRemoving:Connect(function(p)
		if selectedPlayer == p then selectedPlayer = nil end
		removeRow(p)
		task.defer(refresh)
	end)
	gui.Destroying:Connect(function()
		listDestroyed = true
		added:Disconnect(); removing:Disconnect()
		table.clear(rows)
	end)
	refresh()
end

--// ============================================================
--// SETTINGS
--// ============================================================
local settings = addTab("Settings")
do
	local L, R = settings:Columns()

	local cfg = Section(L, "Configuration")
	cfg:Label("Configs")
	local nameBox
	local cfgList = cfg:Listbox({ "Default" }, 110, function(o) if nameBox then nameBox.Text = o end end)
	nameBox = cfg:TextBox("Config Name:", "", "")
	cfg:ButtonRow({
		{ "Save", function() Vextar.Callbacks.ConfigSave(nameBox.Text) end },
		{ "Load", function() Vextar.Callbacks.ConfigLoad(cfgList:Get() or nameBox.Text) end },
	})
	cfg:ButtonRow({
		{ "Delete", function() Vextar.Callbacks.ConfigDelete(cfgList:Get() or nameBox.Text) end },
		{ "Refresh", function() Vextar.Callbacks.ConfigRefresh() end },
	})

	function Vextar._refreshConfigs()
		local prev = cfgList:Get()
		local names = {}
		if HAS_FS then
			local ok, files = pcall(listfiles, CONFIG_DIR)
			if ok and files then
				for _, fp in ipairs(files) do
					local nm = fp:match("([^/\\]+)%.txt$")
					if nm then table.insert(names, nm) end
				end
			end
		else
			for nm in pairs(Vextar.ConfigMemory) do table.insert(names, nm) end
		end
		table.sort(names)
		if #names == 0 then names = { "Default" } end
		cfgList:SetOptions(names)
		if prev then
			for _, n in ipairs(names) do
				if n == prev then cfgList:Set(prev, true); if nameBox then nameBox.Text = prev end; break end
			end
		end
	end
	task.defer(Vextar._refreshConfigs)

	local menu = Section(L, "Menu")
	menu:Keybind("Menu Bind", Enum.KeyCode.V, nil)
	local menuBind = Binds["Menu Bind"]
	menuBind.cb = function(active) window.Visible = active end
	menuBind.active = window.Visible
	renderBind(menuBind)
	menu:Slider("Tweening Speed", { Min = 0, Max = 2, Default = 0, Decimals = 1, Suffix = "s" })

	local hud = Section(R, "HUD")
	local hudState = { watermark = false, fps = false, ping = false, refresh = 0 }

	local wm = GFrame({
		Name = "Watermark",
		Position = UDim2.fromOffset(20, 20),
		Size = UDim2.fromOffset(0, 0), AutomaticSize = Enum.AutomaticSize.XY,
		Visible = hudState.watermark,
	}, gui, C.WinTop, C.WinBot, 90, "WinTop", "WinBot")
	Round(wm, 3)
	local wmStroke = Stroke(wm, Color3.new(1, 1, 1))
	Grad(wmStroke, T.AccentLight, T.AccentDark, 90, "AccentLight", "AccentDark")
	GFrame({ Position = UDim2.fromOffset(0, 4), Size = UDim2.new(0, 2, 1, -8) }, wm, T.AccentLight, T.AccentDark, 90, "AccentLight", "AccentDark")
	local wmPad = Pad(wm, 0, 0, 0, 0)
	wmPad.PaddingLeft = UDim.new(0, 8)
	wmPad.PaddingRight = UDim.new(0, 10)
	wmPad.PaddingTop = UDim.new(0, 4)
	wmPad.PaddingBottom = UDim.new(0, 5)
	local wmRow = Frame({ Size = UDim2.new(0, 0, 0, 14), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1 }, wm)
	mk("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 0),
		VerticalAlignment = Enum.VerticalAlignment.Center,
	}, wmRow)
	local function wmText(txt, color, order, role)
		return Text({
			Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X,
			Text = txt, TextColor3 = color or T.Text, LayoutOrder = order,
		}, wmRow, role)
	end
	local wmBrand = wmText("Vextar", T.Accent, 1, "Accent")
	local wmSep1 = wmText(" | ", T.Dim, 2, "Dim")
	local wmUser = wmText(LP.Name, T.Text, 3, "Text")
	local wmSep2 = wmText(" | ", T.Dim, 4, "Dim")
	local wmFps = wmText("FPS: --", T.Text, 5, "Text")
	local wmSep3 = wmText(" | ", T.Dim, 6, "Dim")
	local wmPing = wmText("Ping: --", T.Text, 7, "Text")
	makeDraggable(wm, wm)

	local Stats = game:GetService("Stats")
	local frames, fpsAccum, refreshAccum, pingCache = 0, 0, 0, nil
	local watermarkConnection
	local function syncWatermark()
		wm.Visible = hudState.watermark
		wmFps.Visible = hudState.watermark and hudState.fps
		wmPing.Visible = hudState.watermark and hudState.ping
		wmSep2.Visible = hudState.watermark and (hudState.fps or hudState.ping)
		wmSep3.Visible = hudState.watermark and hudState.ping and hudState.fps
		if not hudState.fps then wmFps.Text = "FPS: --" end
		if not hudState.ping then wmPing.Text = "Ping: --" end
		local needed = hudState.watermark and (hudState.fps or hudState.ping)
		if not needed then
			if watermarkConnection then watermarkConnection:Disconnect(); watermarkConnection = nil end
			frames, fpsAccum, refreshAccum = 0, 0, 0
			return
		end
		if watermarkConnection then return end
		frames, fpsAccum, refreshAccum = 0, 0, math.huge
		watermarkConnection = RunService.RenderStepped:Connect(function(dt)
			frames = frames + 1
			fpsAccum = fpsAccum + dt
			refreshAccum = refreshAccum + dt
			if refreshAccum < math.max(hudState.refresh, 0.05) then return end
			if hudState.fps and fpsAccum > 0 then
				local label = "FPS: " .. math.floor(frames / fpsAccum + 0.5)
				if wmFps.Text ~= label then wmFps.Text = label end
			end
			if hudState.ping then
				local ok, v = pcall(function()
					local network = Stats:FindFirstChild("Network")
					local server = network and network:FindFirstChild("ServerStatsItem")
					local item = server and server:FindFirstChild("Data Ping")
					return item and item:GetValue()
				end)
				if ok and type(v) == "number" then pingCache = math.floor(v) end
				local label = "Ping: " .. tostring(pingCache or "--")
				if wmPing.Text ~= label then wmPing.Text = label end
			end
			frames, fpsAccum, refreshAccum = 0, 0, 0
		end)
	end
	gui.Destroying:Connect(function()
		if watermarkConnection then watermarkConnection:Disconnect(); watermarkConnection = nil end
	end)
	local function changeWatermark(key, v)
		hudState[key] = v
		syncWatermark()
	end
	hud:Toggle("Watermark", false, function(v) changeWatermark("watermark", v) end)
	hud:Label("Options")
	hud:Toggle("FPS", false, function(v) changeWatermark("fps", v) end)
	hud:Toggle("Ping", false, function(v) changeWatermark("ping", v) end)
	hud:Slider("Refresh Rate", { Min = 0, Max = 1, Default = 0, Decimals = 1, Suffix = "s" }, function(v)
		hudState.refresh = v
	end)
	syncWatermark()
	hud:Toggle("Keybind List", true, function(v) kbFrame.Visible = v end)

	local th = Section(R, "Theming")
	local themeDefs = {
		{ "Accent", T.Accent },
		{ "Accent Light", T.AccentLight },
		{ "Accent Dark", T.AccentDark },
		{ "Accent Dim", T.AccentDim },
		{ "Outline", T.Outline },
		{ "Text Color", T.Text },
		{ "Deselected Text", T.Dim },
		{ "Backgrounds Top", C.BodyTop },
		{ "Backgrounds Bot", C.BodyBot },
		{ "Main BG Top", C.SecTop },
		{ "Main BG Bot", C.SecBot },
		{ "High Contrast Top", C.BtnTop },
		{ "High Contrast Bot", C.BtnBot },
	}
	local themeRoleMap = {
		["Accent"] = "Accent", ["Accent Light"] = "AccentLight", ["Accent Dark"] = "AccentDark",
		["Accent Dim"] = "AccentDim", ["Outline"] = "Outline", ["Text Color"] = "Text",
		["Deselected Text"] = "Dim", ["Backgrounds Top"] = "BodyTop", ["Backgrounds Bot"] = "BodyBot",
		["Main BG Top"] = "SecTop", ["Main BG Bot"] = "SecBot",
		["High Contrast Top"] = "BtnTop", ["High Contrast Bot"] = "BtnBot",
	}
	local themeColorRows = {}
	for _, d in ipairs(themeDefs) do
		local label, default = d[1], d[2]
		local role = themeRoleMap[label]
		local cr = th:ColorRow(label, default, function(c)
			Theme.SetColor(role, c)
			if role == "Accent" then
				Theme.SetColor("AccentLight", c:Lerp(WHITE, 0.15))
				Theme.SetColor("AccentDark", c:Lerp(Color3.new(0, 0, 0), 0.35))
			end
		end)
		table.insert(themeColorRows, { role = role, obj = cr, default = default })
	end
	function Vextar._refreshThemeSwatches()
		for _, e in ipairs(themeColorRows) do
			local def = THEME_DEFAULTS.T[e.role] or THEME_DEFAULTS.C[e.role] or e.default
			e.obj:Set(def, true)
		end
	end

	local themeBox = th:TextBox("Theme Name:", "Theme name here", "")
	local themeList = th:Listbox({ "Default" }, 80, function(o) if themeBox then themeBox.Text = o end end)
	th:ButtonRow({
		{ "Save", function() Vextar.Callbacks.ThemeSave(themeBox.Text) end },
		{ "Load", function() Vextar.Callbacks.ThemeLoad(themeList:Get() or themeBox.Text) end },
	})
	th:ButtonRow({
		{ "Delete", function() Vextar.Callbacks.ThemeDelete(themeList:Get() or themeBox.Text) end },
		{ "Refresh", function() Vextar.Callbacks.ThemeRefresh() end },
	})
	th:ButtonRow({
		{ "Reset", function() Vextar.Callbacks.ThemeReset() end },
	})

	function Vextar._refreshThemes()
		local prev = themeList:Get()
		local names = {}
		if HAS_FS then
			local ok, files = pcall(listfiles, THEME_DIR)
			if ok and files then
				for _, fp in ipairs(files) do
					local nm = fp:match("([^/\\]+)%.txt$")
					if nm then table.insert(names, nm) end
				end
			end
		else
			for nm in pairs(Vextar.ThemeMemory) do table.insert(names, nm) end
		end
		table.sort(names)
		if #names == 0 then names = { "Default" } end
		themeList:SetOptions(names)
		if prev then
			for _, n in ipairs(names) do
				if n == prev then themeList:Set(prev, true); if themeBox then themeBox.Text = prev end; break end
			end
		end
	end
	task.defer(Vextar._refreshThemes)

end

kbTitle.Text = '<font color="#' .. T.Accent:ToHex() .. '">K</font>eybinds'

showTab(combat)

Vextar.Window = window
Vextar.EspPreview = espPreview
Vextar.EspSlots = espSlots
--// ============================================================
--// State + Movement (inline)
--// ============================================================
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
				speedConnection = RunService.Heartbeat:Connect(speedStep)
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

--// ============================================================
--// Combat: camera aim + angular FOV
--// ============================================================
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
	RunService:BindToRenderStep(renderName, aimPriority, function(dt)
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
	end)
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
		local function consider(model)
			if not model or model == char or not model.IsA(model, "Model") then return end
			local h = model.FindFirstChildOfClass(model, "Humanoid")
			if not h or h.Health <= 0 or model.GetAttribute(model, "Alive") == false then return end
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
		if CFG.players then
			for _, player in ipairs(Players.GetPlayers(Players)) do
				local sameTeam = LP.Team ~= nil and player.Team == LP.Team and not LP.Neutral and not player.Neutral
				if player ~= LP and not sameTeam then consider(player.Character) end
			end
		end
		-- BotRigs/Team is retained from the original core.lua; not in the rifle dump.
		if CFG.bots then
			local rigs = workspace.FindFirstChild(workspace, "BotRigs")
			if rigs then
				for _, model in ipairs(rigs.GetChildren(rigs)) do
					local team = model.GetAttribute(model, "Team")
					if not LP.Team or team == nil or (tostring(team) ~= LP.Team.Name and tostring(team) ~= tostring(LP.Team)) then
						consider(model)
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

	local heartbeat = RunService.Heartbeat:Connect(function()
		if destroyed or not (CFG.enabled or W.noRecoil or W.noSpread) then return end
		local char = LP.Character
		local tool = char and char:FindFirstChildOfClass("Tool")
		if tool ~= currentTool then
			currentTool, readyTool = tool, nil
			readyCone, readyRecoil = false, false
			lastScan = -math.huge
		end
		local now = os.clock()
		if now - lastScan >= 2 then
			lastScan = now
			refresh()
		end
	end)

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

--// ============================================================
--// Weapon timing: verified Assault Rifle client controller
--// ============================================================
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
	local heartbeat = RunService.Heartbeat:Connect(function()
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
	end)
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

return Vextar
