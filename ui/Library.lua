-- Vextar modular: Library
local M = {}
function M.init(Vextar, palette)
    local Players = game:GetService("Players")
    local UIS = game:GetService("UserInputService")
    local RunService = game:GetService("RunService")
    local LP = Players.LocalPlayer
    local T = palette.T
    local C = palette.C
    local THEME_DEFAULTS = palette.THEME_DEFAULTS
    local Theme = palette.Theme
    local themeReg = palette.themeReg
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

    -- Reject a duplicate UI session before allocating new resources.
    local coreOK, existing = pcall(function()
        return game:GetService("CoreGui"):FindFirstChild("VextarUI")
    end)
    local playerGui = LP:FindFirstChildOfClass("PlayerGui")
    assert(not (coreOK and existing) and not (playerGui and playerGui:FindFirstChild("VextarUI")),
        "UI already running; close the previous session before starting another")
    local cancelKeyCapture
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
        if cancelKeyCapture then cancelKeyCapture() end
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
    		local function set(v, fire, skipSame)
    			v = math.clamp(v, min, max)
    			v = math.clamp(math.floor(v / step + 0.5) * step, min, max)
                if skipSame and v == value then return end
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
    			set(min + (max - min) * math.clamp((x - a) / w, 0, 1), true, true)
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
                local finished = false
                local function disconnectCapture()
                    if finished then return false end
                    finished = true
                    if c then c:Disconnect() end
                    if focusConnection then focusConnection:Disconnect() end
                    cancelKeyCapture = nil
                    return true
                end
                cancelKeyCapture = function()
                    disconnectCapture()
                    Vextar.Listening = false
                end
    			local function finish(picked, cancelled)
                    if not disconnectCapture() then return end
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
    return {
        Players = Players,
        UIS = UIS,
        RunService = RunService,
        LP = LP,
        T = T,
        C = C,
        THEME_DEFAULTS = THEME_DEFAULTS,
        Theme = Theme,
        FONT = FONT,
        SIZE = SIZE,
        LEFT = LEFT,
        CENTER = CENTER,
        RIGHT = RIGHT,
        AUTO_Y = AUTO_Y,
        WHITE = WHITE,
        MOUSE_INPUTS = MOUSE_INPUTS,
        Vextar = Vextar,
        mk = mk,
        Frame = Frame,
        Grad = Grad,
        GFrame = GFrame,
        Text = Text,
        Button = Button,
        Stroke = Stroke,
        Round = Round,
        Pad = Pad,
        List = List,
        isPress = isPress,
        isMove = isMove,
        isInputMatch = isInputMatch,
        serializeInput = serializeInput,
        deserializeInput = deserializeInput,
        MakeButton = MakeButton,
        Input = Input,
        bindDrag = bindDrag,
        makeDraggable = makeDraggable,
        gui = gui,
        Binds = Binds,
        BIND_MODES = BIND_MODES,
        renderBind = renderBind,
        updateBindMode = updateBindMode,
        linkBind = linkBind,
        Elements = Elements,
        Section = Section,
        window = window,
        showTab = showTab,
        addTab = addTab,
        kbFrame = kbFrame,
        kbTitle = kbTitle,
    }
end
return M
