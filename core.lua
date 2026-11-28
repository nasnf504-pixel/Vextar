-- Vextar v9 modular entry point. Requires the matching loader.lua.
local loadModule = ...
assert(type(loadModule) == "function", "Use the matching loader.lua")
local Cleanup = loadModule("utils/Cleanup.lua")
local Scheduler = loadModule("utils/Scheduler.lua")
local Profiler = loadModule("utils/Profiler.lua")
local ThemeModule = loadModule("ui/Theme.lua")
local Library = loadModule("ui/Library.lua")
local Preview = loadModule("ui/Preview.lua")
local Watermark = loadModule("ui/Watermark.lua")
local Visual = loadModule("modules/Visual.lua")
local Movement = loadModule("modules/Movement.lua")
local Combat = loadModule("modules/Combat.lua")
local Weapon = loadModule("modules/Weapon.lua")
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
local palette = ThemeModule.init(Vextar)
local ctx = Library.init(Vextar, palette)
local Players = ctx.Players
local UIS = ctx.UIS
local RunService = ctx.RunService
local LP = ctx.LP
local T = ctx.T
local C = ctx.C
local THEME_DEFAULTS = ctx.THEME_DEFAULTS
local Theme = ctx.Theme
local LEFT = ctx.LEFT
local CENTER = ctx.CENTER
local RIGHT = ctx.RIGHT
local AUTO_Y = ctx.AUTO_Y
local WHITE = ctx.WHITE
local mk = ctx.mk
local Frame = ctx.Frame
local Grad = ctx.Grad
local GFrame = ctx.GFrame
local Text = ctx.Text
local Button = ctx.Button
local Stroke = ctx.Stroke
local Round = ctx.Round
local Pad = ctx.Pad
local List = ctx.List
local serializeInput = ctx.serializeInput
local deserializeInput = ctx.deserializeInput
local MakeButton = ctx.MakeButton
local Input = ctx.Input
local bindDrag = ctx.bindDrag
local makeDraggable = ctx.makeDraggable
local gui = ctx.gui
local Binds = ctx.Binds
local renderBind = ctx.renderBind
local updateBindMode = ctx.updateBindMode
local linkBind = ctx.linkBind
local Section = ctx.Section
local window = ctx.window
local showTab = ctx.showTab
local addTab = ctx.addTab
local kbFrame = ctx.kbFrame
local kbTitle = ctx.kbTitle
local uiCleanup = Cleanup.new()
local uiScheduler = uiCleanup:Give(Scheduler.new(RunService))
local uiProfiler = Profiler.new()
ctx.profiler = uiProfiler
Vextar.UIProfiler = uiProfiler
uiCleanup:Give(gui.Destroying:Connect(function() uiCleanup:Destroy() end))
local ok, err = xpcall(function()
local preview = Preview.init(ctx)
local espPreview, espSlots = preview.espPreview, preview.espSlots
Visual.init(ctx, preview)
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

    local watermarkController = uiCleanup:Give(Watermark.attach({
        state = hudState, runService = RunService, stats = game:GetService("Stats"),
        scheduler = uiScheduler, profiler = uiProfiler,
        labels = { root = wm, fps = wmFps, ping = wmPing, sep2 = wmSep2, sep3 = wmSep3 },
    }))
    local function syncWatermark() watermarkController:Sync() end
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
Movement.init(ctx)
Combat.init(ctx)
Weapon.init(ctx)
end, function(e) return tostring(e) end)
if not ok then
    gui:Destroy()
    uiCleanup:Destroy()
    error("[Vextar] startup: " .. err, 0)
end
return Vextar
