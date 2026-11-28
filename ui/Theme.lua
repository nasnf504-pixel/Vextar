-- Vextar modular: Theme
local M = {}
function M.init(Vextar)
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
    local THEME_DEFAULTS = { T = {}, C = {} }
    for k, v in pairs(T) do THEME_DEFAULTS.T[k] = v end
    for k, v in pairs(C) do THEME_DEFAULTS.C[k] = v end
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
    	local gradients = Theme.gradients
    	local keep, colors = 1, {}
    	for _, g in ipairs(gradients) do
    		if g.obj.Parent then
    			gradients[keep] = g
    			keep = keep + 1
    			if g.key1 == key or g.key2 == key then
    				local id = g.key1 .. ":" .. g.key2
    				local seq = colors[id]
    				if not seq then
    					seq = ColorSequence.new(currentColor(g.key1) or Color3.new(), currentColor(g.key2) or Color3.new())
    					colors[id] = seq
    				end
    				if g.obj.Color ~= seq then g.obj.Color = seq end
    			end
    		end
    	end
    	for i = #gradients, keep, -1 do gradients[i] = nil end
    end
    return { T = T, C = C, THEME_DEFAULTS = THEME_DEFAULTS, Theme = Theme, themeReg = themeReg }
end
return M

