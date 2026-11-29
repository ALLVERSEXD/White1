-- ============================================================
--  XZCELESTIAL HUB | Full Avatar & Features Tabs (NovaUI)
-- ============================================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local StatsService = game:GetService("Stats")
local TeleportService = game:GetService("TeleportService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HapticService = game:GetService("HapticService")

local LocalPlayer = Players.LocalPlayer

------------------------------------------------------------------------
-- NovaUI Core
------------------------------------------------------------------------
local NovaUI = { Version = "1.0.0", Flags = {}, Haptics = true, Animations = true }

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

local THEMES = {
	Sun = { Accent = rgb(255, 175, 36), Panel = rgb(22, 11, 4), Card = rgb(12, 5, 2), Raised = rgb(48, 24, 10), Sub = rgb(215, 172, 120), Text = rgb(255, 244, 220), Stroke = rgb(255, 150, 45), OnAccent = rgb(28, 12, 0) },
	Midnight = { Accent = rgb(92, 124, 255), Panel = rgb(26, 30, 48), Card = rgb(11, 13, 24), Raised = rgb(42, 47, 76), Sub = rgb(150, 158, 192) },
	Crimson = { Accent = rgb(255, 64, 84), Panel = rgb(36, 22, 28), Card = rgb(18, 9, 13), Raised = rgb(58, 34, 43), Sub = rgb(196, 150, 158) },
	Ocean = { Accent = rgb(28, 200, 235), Panel = rgb(18, 32, 46), Card = rgb(7, 16, 26), Raised = rgb(30, 55, 74), Sub = rgb(140, 178, 196) },
	Violet = { Accent = rgb(170, 90, 255), Panel = rgb(31, 22, 48), Card = rgb(14, 8, 27), Raised = rgb(52, 37, 80), Sub = rgb(170, 148, 198) },
	Emerald = { Accent = rgb(36, 214, 130), Panel = rgb(18, 35, 31), Card = rgb(7, 18, 15), Raised = rgb(30, 58, 49), Sub = rgb(140, 190, 172) },
	Mono = { Accent = rgb(236, 236, 242), Panel = rgb(31, 31, 36), Card = rgb(10, 10, 12), Raised = rgb(52, 52, 58), Sub = rgb(162, 162, 170), OnAccent = rgb(14, 14, 18) },
}
local THEME_ORDER = { "Sun", "Midnight", "Crimson", "Ocean", "Violet", "Emerald", "Mono" }

for _, t in pairs(THEMES) do
	t.Text = t.Text or rgb(244, 246, 255)
	t.Stroke = t.Stroke or rgb(255, 255, 255)
	t.OnAccent = t.OnAccent or rgb(255, 255, 255)
	t.AccentHover = t.Accent:Lerp(rgb(255, 255, 255), 0.18)
end

local State = { Theme = "Sun", PanelAlpha = 0.16 }
local Theme = THEMES.Sun
NovaUI.Themes = THEMES

NovaUI.Icons = {
	home = "🏠", user = "👤", users = "👥", settings = "⚙️", grid = "▦", chat = "✉",
	bolt = "⚡", eye = "👁️", shield = "🛡️", star = "⭐", wifi = "🛜", clock = "🕘",
	check = "✔️", chevron = "▶️", search = "🔍", plus = "➕", minus = "➖", close = "❌",
	palette = "🌌", cube = "🧊", server = "🌍", game = "🎮", refresh = "🔃", sun = "☀️",
	feature = "🔮", dot = "⚫", shirt = "👕", trash = "🗑️", ruler = "📏", stand = "🧍",
	flame = "🔥", rocket = "🚀", run = "🏃",
}

local Binds, Conns = {}, {}
local GuiRoot = nil
local lastVib = 0

local function vibrate()
	local now = os.clock()
	if now - lastVib < 0.12 then return end
	lastVib = now
	if not NovaUI.Haptics or not UserInputService.TouchEnabled then return end
	pcall(function()
		for _, it in ipairs({ Enum.UserInputType.Touch, Enum.UserInputType.Gamepad1 }) do
			if HapticService:IsMotorSupported(it, Enum.VibrationMotor.Small) then
				HapticService:SetMotor(it, Enum.VibrationMotor.Small, 1)
				task.delay(0.08, function()
					pcall(HapticService.SetMotor, HapticService, it, Enum.VibrationMotor.Small, 0)
				end)
				return
			end
		end
	end)
end

local function connect(signal, fn)
	local c = signal:Connect(fn)
	table.insert(Conns, c)
	return c
end

local function tween(inst, t, props, style, dir)
	local tw = TweenService:Create(inst, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end

local function apply(inst, props, instant)
	if instant then
		for k, v in pairs(props) do inst[k] = v end
	else
		tween(inst, 0.22, props)
	end
end

local function bind(inst, fn)
	table.insert(Binds, { inst = inst, fn = fn })
	fn(true)
end

local function refresh(instant)
	for i = #Binds, 1, -1 do
		local b = Binds[i]
		if GuiRoot and b.inst:IsDescendantOf(GuiRoot) then
			b.fn(instant)
		else
			table.remove(Binds, i)
		end
	end
end

local function paint(inst, prop, key)
	bind(inst, function(instant)
		apply(inst, { [prop] = Theme[key] }, instant)
	end)
end

local function panelPaint(inst)
	bind(inst, function(instant)
		apply(inst, { BackgroundColor3 = Theme.Panel, BackgroundTransparency = State.PanelAlpha }, instant)
	end)
end

local BOXES = { Frame = true, TextButton = true, TextLabel = true, TextBox = true, ScrollingFrame = true, ImageLabel = true, ImageButton = true }

local function new(class, props, parent)
	local o = Instance.new(class)
	if BOXES[class] then o.BorderSizePixel = 0 end
	for k, v in pairs(props or {}) do o[k] = v end
	if parent then o.Parent = parent end
	return o
end

local function corner(p, r)
	return new("UICorner", { CornerRadius = UDim.new(0, r) }, p)
end

local function pad(p, l, t, r, b)
	return new("UIPadding", {
		PaddingLeft = UDim.new(0, l), PaddingTop = UDim.new(0, t),
		PaddingRight = UDim.new(0, r), PaddingBottom = UDim.new(0, b),
	}, p)
end

local function list(p, gap, dir, ha, va)
	return new("UIListLayout", {
		Padding = UDim.new(0, gap or 0),
		FillDirection = dir or Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = ha or Enum.HorizontalAlignment.Left,
		VerticalAlignment = va or Enum.VerticalAlignment.Top,
	}, p)
end

local function stroke(p, alpha, key)
	local s = new("UIStroke", { Thickness = 1, Transparency = alpha or 0.88, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, p)
	paint(s, "Color", key or "Stroke")
	return s
end

local BOLD = Enum.Font.GothamBold
local MED = Enum.Font.GothamMedium
local LEFT, CENTER, RIGHT = Enum.TextXAlignment.Left, Enum.TextXAlignment.Center, Enum.TextXAlignment.Right
local AX, AY = Enum.AutomaticSize.X, Enum.AutomaticSize.Y

local function label(parent, props, colorKey)
	local p = {
		BackgroundTransparency = 1, Font = MED, TextSize = 14,
		TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Center, Text = "",
	}
	for k, v in pairs(props or {}) do p[k] = v end
	local l = new("TextLabel", p, parent)
	if colorKey ~= false then paint(l, "TextColor3", colorKey or "Text") end
	return l
end

local function icon(parent, name, size, colorKey, props)
	local v = NovaUI.Icons[name] or name or "●"
	local o = label(parent, {
		Text = tostring(v), TextSize = size, Font = BOLD, TextXAlignment = CENTER,
		Size = UDim2.fromOffset(size + 4, size + 4),
	}, colorKey)
	for k, val in pairs(props or {}) do o[k] = val end
	return o
end

local function fire(cb, ...)
	vibrate()
	if type(cb) ~= "function" then return end
	local args = table.pack(...)
	task.spawn(function()
		local ok, err = pcall(cb, table.unpack(args, 1, args.n))
		if not ok then warn("[XZCelestial] callback error: " .. tostring(err)) end
	end)
end

local function isPress(i)
	return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end

local function isMove(i)
	return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch
end

local function btnStyle(btn, base, hov)
	paint(btn, "BackgroundColor3", base)
	btn.MouseEnter:Connect(function() tween(btn, 0.15, { BackgroundColor3 = Theme[hov] }) end)
	btn.MouseLeave:Connect(function() tween(btn, 0.15, { BackgroundColor3 = Theme[base] }) end)
end

local function draggable(area, scroller, update)
	local dragging = false
	area.InputBegan:Connect(function(i)
		if isPress(i) then
			dragging = true
			if scroller then scroller.ScrollingEnabled = false end
			update(i.Position)
		end
	end)
	connect(UserInputService.InputChanged, function(i)
		if dragging and isMove(i) then update(i.Position) end
	end)
	connect(UserInputService.InputEnded, function(i)
		if dragging and isPress(i) then
			dragging = false
			if scroller then scroller.ScrollingEnabled = true end
		end
	end)
end

local ThumbCache = {}
local function loadThumb(userId, img)
	if ThumbCache[userId] then
		img.Image = ThumbCache[userId]
		return
	end
	task.spawn(function()
		local ok, url = pcall(function()
			return Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
		end)
		if ok and url then
			ThumbCache[userId] = url
			if img.Parent then img.Image = url end
		end
	end)
end

local function getHumanoid()
	local c = LocalPlayer.Character
	return c and c:FindFirstChildOfClass("Humanoid")
end

local function getRoot()
	local c = LocalPlayer.Character
	return c and c:FindFirstChild("HumanoidRootPart")
end

local function getPing()
	local ok, v = pcall(function()
		return StatsService.Network.ServerStatsItem["Data Ping"]:GetValue()
	end)
	return ok and math.floor(v) or 0
end

local function formatTime(sec)
	sec = math.floor(sec)
	local h, m, s = math.floor(sec / 3600), math.floor((sec % 3600) / 60), sec % 60
	if h > 0 then return string.format("%dh %dm", h, m) end
	return string.format("%dm %02ds", m, s)
end

------------------------------------------------------------------------
-- Window, Tab & Section Classes
------------------------------------------------------------------------
local Window = {}
Window.__index = Window
local Tab = {}
Tab.__index = Tab
local Section = {}
Section.__index = Section

function Section:_next()
	self._order = self._order + 1
	return self._order
end

function Section:_row(h, clickable)
	local r = new(clickable and "TextButton" or "Frame", {
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, h), LayoutOrder = self:_next(),
	}, self.Body)
	if clickable then
		r.Text = ""
		r.AutoButtonColor = false
	end
	return r
end

function Section:_flag(flag, obj, value)
	if not flag then return end
	NovaUI.Flags[flag] = value
	self.Window._setters[flag] = function(v) obj:Set(v) end
end

function Section:Label(text)
	local l = label(self.Body, {
		Text = text or "", TextSize = 13, TextWrapped = true, AutomaticSize = AY,
		Size = UDim2.new(1, 0, 0, 0), LayoutOrder = self:_next(),
	}, "Sub")
	return { Set = function(_, t) l.Text = t end }
end

function Section:Toggle(cfg)
	local state = cfg.Default == true
	local desc = cfg.Description
	local r = self:_row(desc and 50 or 40, true)
	local x = 0
	if cfg.Icon then
		icon(r, cfg.Icon, 20, "Sub", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0) })
		x = 38
	end
	label(r, {
		Text = cfg.Title or "Toggle", Font = BOLD, TextSize = 15, TextTruncate = Enum.TextTruncate.AtEnd,
		AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, x, 0.5, desc and -9 or 0),
		Size = UDim2.new(1, -x - 64, 0, 20),
	})
	if desc then
		label(r, {
			Text = desc, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd,
			AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, x, 0.5, 11),
			Size = UDim2.new(1, -x - 64, 0, 16),
		}, "Sub")
	end
	local sw = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(52, 30) }, r)
	corner(sw, 15)
	local knob = new("Frame", {
		AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.fromOffset(24, 24),
		Position = UDim2.new(0, 3, 0.5, 0), BackgroundColor3 = rgb(255, 255, 255),
	}, sw)
	corner(knob, 12)

	local function render(instant)
		apply(sw, { BackgroundColor3 = state and Theme.Accent or Theme.Raised }, instant)
		local pos = UDim2.new(0, state and 25 or 3, 0.5, 0)
		if instant then knob.Position = pos else tween(knob, 0.18, { Position = pos }) end
	end
	bind(sw, render)

	local obj = {}
	function obj:Set(v, silent)
		state = v == true
		render(false)
		if cfg.Flag then NovaUI.Flags[cfg.Flag] = state end
		if not silent then fire(cfg.Callback, state) end
	end
	function obj:Get() return state end
	r.MouseButton1Click:Connect(function() obj:Set(not state) end)
	self:_flag(cfg.Flag, obj, state)
	if state then task.defer(fire, cfg.Callback, state) end
	return obj
end

function Section:Button(cfg)
	local primary = cfg.Style == "Primary"
	local b = new("TextButton", {
		Size = UDim2.new(1, 0, 0, 42), LayoutOrder = self:_next(), Text = cfg.Title or "Button",
		Font = BOLD, TextSize = 14, AutoButtonColor = false,
	}, self.Body)
	corner(b, 12)
	btnStyle(b, primary and "Accent" or "Card", primary and "AccentHover" or "Raised")
	paint(b, "TextColor3", primary and "OnAccent" or "Text")
	b.MouseButton1Click:Connect(function() fire(cfg.Callback) end)
	return { SetText = function(_, t) b.Text = t end }
end

function Section:Actions(items, cols)
	cols = cols or 2
	local c = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, LayoutOrder = self:_next() }, self.Body)
	new("UIGridLayout", {
		CellSize = UDim2.new(1 / cols, -(8 * (cols - 1)) / cols, 0, 56),
		CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder,
	}, c)
	local out = {}
	for idx, it in ipairs(items) do
		local state = it.Default == true
		local t = new("TextButton", { Text = "", AutoButtonColor = false, LayoutOrder = idx }, c)
		corner(t, 14)
		btnStyle(t, "Card", "Raised")
		stroke(t, 0.93)
		local x = 12
		if it.Icon then
			icon(t, it.Icon, 15, "Text", { Position = UDim2.new(0, 11, 0, 8) })
			x = 33
		end
		label(t, { Text = it.Title or "Action", Font = BOLD, TextSize = 13, Position = UDim2.new(0, x, 0, 8), Size = UDim2.new(1, -x - 6, 0, 19), TextTruncate = Enum.TextTruncate.AtEnd })
		local d = label(t, { Text = it.Description or (it.Toggle and "Off" or ""), TextSize = 11, Position = UDim2.new(0, 12, 0, 31), Size = UDim2.new(1, -18, 0, 16), TextTruncate = Enum.TextTruncate.AtEnd }, false)
		local function render(instant)
			apply(d, { TextColor3 = (it.Toggle and state) and Theme.Accent or Theme.Sub }, instant)
		end
		bind(d, render)
		local obj = {}
		function obj:Set(v, silent)
			state = v == true
			if it.Toggle then d.Text = state and "On" or "Off" end
			render(false)
			if it.Flag then NovaUI.Flags[it.Flag] = state end
			if not silent then fire(it.Callback, state) end
		end
		function obj:Get() return state end
		t.MouseButton1Click:Connect(function()
			if it.Toggle then obj:Set(not state) else fire(it.Callback) end
		end)
		if it.Toggle then
			self:_flag(it.Flag, obj, state)
			d.Text = state and "On" or "Off"
			render(true)
		end
		out[it.Title or idx] = obj
	end
	return out
end

function Section:Slider(cfg)
	local min, max, inc = cfg.Min or 0, cfg.Max or 100, cfg.Increment or 1
	local value = math.clamp(cfg.Default or min, min, max)
	local suffix = cfg.Suffix or ""
	local dec = tostring(inc):match("%.(%d+)")
	dec = dec and #dec or 0
	local fmt = "%." .. dec .. "f"
	local r = self:_row(54)
	label(r, { Text = cfg.Title or "Slider", Font = BOLD, TextSize = 14, Size = UDim2.new(1, -100, 0, 20) })
	local vl = label(r, { Font = BOLD, TextSize = 13, TextXAlignment = RIGHT, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.new(0, 100, 0, 20) }, "Sub")
	local track = new("Frame", { Position = UDim2.new(0, 0, 0, 34), Size = UDim2.new(1, 0, 0, 8) }, r)
	corner(track, 4)
	paint(track, "BackgroundColor3", "Raised")
	local fill = new("Frame", { Size = UDim2.new(0, 0, 1, 0) }, track)
	corner(fill, 4)
	paint(fill, "BackgroundColor3", "Accent")
	local knob = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(18, 18), Position = UDim2.new(0, 0, 0.5, 0), BackgroundColor3 = rgb(255, 255, 255) }, track)
	corner(knob, 9)
	local hit = new("TextButton", { BackgroundTransparency = 1, Text = "", Position = UDim2.new(0, -8, 0, 24), Size = UDim2.new(1, 16, 0, 28) }, r)

	local function render()
		local a = (value - min) / math.max(max - min, 1e-9)
		fill.Size = UDim2.new(a, 0, 1, 0)
		knob.Position = UDim2.new(a, 0, 0.5, 0)
		vl.Text = fmt:format(value) .. suffix
	end
	local obj = {}
	function obj:Set(v, silent)
		v = min + math.floor((v - min) / inc + 0.5) * inc
		v = tonumber(fmt:format(math.clamp(v, min, max)))
		if v == value and not silent then return end
		value = v
		render()
		if cfg.Flag then NovaUI.Flags[cfg.Flag] = value end
		if not silent then fire(cfg.Callback, value) end
	end
	function obj:Get() return value end
	draggable(hit, self.Scroller, function(pos)
		local a = math.clamp((pos.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		obj:Set(min + a * (max - min))
	end)
	render()
	self:_flag(cfg.Flag, obj, value)
	return obj
end

function Section:Input(cfg)
	local box = new("TextBox", {
		Size = UDim2.new(1, 0, 0, 42), LayoutOrder = self:_next(), Text = cfg.Default or "",
		PlaceholderText = cfg.Placeholder or cfg.Title or "Type here", ClearTextOnFocus = false,
		Font = BOLD, TextSize = 13, TextXAlignment = CENTER,
	}, self.Body)
	corner(box, 12)
	paint(box, "BackgroundColor3", "Card")
	paint(box, "TextColor3", "Text")
	paint(box, "PlaceholderColor3", "Sub")
	stroke(box, 0.93)
	local obj = {}
	function obj:Set(v, silent)
		box.Text = tostring(v)
		if cfg.Flag then NovaUI.Flags[cfg.Flag] = box.Text end
		if not silent then fire(cfg.Callback, box.Text) end
	end
	function obj:Get() return box.Text end
	box.FocusLost:Connect(function(enter)
		if cfg.Numeric then
			local n = tonumber(box.Text)
			if not n then
				box.Text = ""
				return
			end
		end
		if enter or cfg.OnBlur ~= false then obj:Set(box.Text) end
	end)
	self:_flag(cfg.Flag, obj, box.Text)
	return obj
end

function Section:Dropdown(cfg)
	local options = cfg.Options or {}
	local selected = cfg.Default
	local open = false
	local styles = {}

	local holder = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, LayoutOrder = self:_next() }, self.Body)
	list(holder, 6)
	local head = new("TextButton", { Size = UDim2.new(1, 0, 0, 42), Text = "", AutoButtonColor = false, LayoutOrder = 1 }, holder)
	corner(head, 12)
	btnStyle(head, "Card", "Raised")
	stroke(head, 0.93)
	label(head, { Text = cfg.Title or "Dropdown", Font = BOLD, TextSize = 14, Position = UDim2.new(0, 14, 0, 0), Size = UDim2.new(0.45, -14, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd })
	local vl = label(head, { TextSize = 13, TextXAlignment = RIGHT, Position = UDim2.new(0.45, 0, 0, 0), Size = UDim2.new(0.55, -34, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd }, "Sub")
	local chev = label(head, { Text = "›", Font = BOLD, TextSize = 22, TextXAlignment = CENTER, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(20, 24), Rotation = 90 }, "Sub")
	local box = new("ScrollingFrame", {
		Size = UDim2.new(1, 0, 0, 0), Visible = false, BackgroundTransparency = 1, ScrollBarThickness = 2,
		CanvasSize = UDim2.new(), AutomaticCanvasSize = AY, LayoutOrder = 2, ClipsDescendants = true,
	}, holder)
	list(box, 4)

	local function restyle()
		for _, f in ipairs(styles) do f(false) end
		vl.Text = selected ~= nil and tostring(selected) or "None"
	end
	local obj = {}
	local function build()
		styles = {}
		for _, c in ipairs(box:GetChildren()) do
			if c:IsA("TextButton") then c:Destroy() end
		end
		box.Size = UDim2.new(1, 0, 0, math.min(#options * 38, 160))
		for i, o in ipairs(options) do
			local b = new("TextButton", { Size = UDim2.new(1, 0, 0, 34), Text = "", AutoButtonColor = false, LayoutOrder = i }, box)
			corner(b, 10)
			local t = label(b, { Text = tostring(o), TextSize = 13, Position = UDim2.new(0, 12, 0, 0), Size = UDim2.new(1, -40, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd }, false)
			local ck = label(b, { Text = "✓", Font = BOLD, TextSize = 14, TextXAlignment = RIGHT, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 0), Size = UDim2.new(0, 20, 1, 0) }, false)
			local function style(instant)
				local on = (selected == o)
				apply(b, { BackgroundColor3 = on and Theme.Accent or Theme.Card, BackgroundTransparency = on and 0.65 or 0.3 }, instant)
				apply(t, { TextColor3 = on and Theme.Text or Theme.Sub }, instant)
				apply(ck, { TextColor3 = Theme.Text }, instant)
				ck.Visible = on
			end
			table.insert(styles, style)
			bind(b, style)
			b.MouseButton1Click:Connect(function()
				selected = o
				open = false
				box.Visible = false
				tween(chev, 0.2, { Rotation = 90 })
				if cfg.Flag then NovaUI.Flags[cfg.Flag] = selected end
				restyle()
				fire(cfg.Callback, selected)
			end)
		end
	end
	function obj:Set(v, silent)
		selected = v
		if cfg.Flag then NovaUI.Flags[cfg.Flag] = selected end
		restyle()
		if not silent then fire(cfg.Callback, selected) end
	end
	function obj:Get() return selected end
	function obj:Refresh(newOptions)
		options = newOptions or {}
		build()
		restyle()
	end
	head.MouseButton1Click:Connect(function()
		open = not open
		box.Visible = open
		tween(chev, 0.2, { Rotation = open and 270 or 90 })
	end)
	build()
	restyle()
	self:_flag(cfg.Flag, obj, selected)
	return obj
end

function Section:Keybind(cfg)
	local key = cfg.Default
	local listening = false
	local r = self:_row(40)
	label(r, { Text = cfg.Title or "Keybind", Font = BOLD, TextSize = 14, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.new(1, -100, 0, 20) })
	local kb = new("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(90, 30), Text = "", AutoButtonColor = false }, r)
	corner(kb, 9)
	btnStyle(kb, "Card", "Raised")
	stroke(kb, 0.9)
	local txt = label(kb, { Font = BOLD, TextSize = 12, TextXAlignment = CENTER, Size = UDim2.fromScale(1, 1) })
	local function render()
		txt.Text = listening and "..." or (key and key.Name or "None")
	end
	local obj = {}
	function obj:Set(v, silent)
		if type(v) == "string" then
			local ok, e = pcall(function() return Enum.KeyCode[v] end)
			v = ok and e or nil
		end
		key = v
		listening = false
		render()
		if cfg.Flag then NovaUI.Flags[cfg.Flag] = key end
		if not silent then fire(cfg.OnChange, key) end
	end
	function obj:Get() return key end
	kb.MouseButton1Click:Connect(function()
		listening = true
		render()
	end)
	connect(UserInputService.InputBegan, function(i, gp)
		if listening then
			if i.UserInputType == Enum.UserInputType.Keyboard then
				if i.KeyCode == Enum.KeyCode.Escape or i.KeyCode == Enum.KeyCode.Backspace then
					obj:Set(nil)
				else
					obj:Set(i.KeyCode)
				end
			end
			return
		end
		if key and not gp and i.KeyCode == key then fire(cfg.Callback, key) end
	end)
	render()
	self:_flag(cfg.Flag, obj, key)
	return obj
end

function Section:ColorPicker(cfg)
	local h, s, v = (cfg.Default or Color3.new(1, 1, 1)):ToHSV()
	local open = false
	local holder = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, LayoutOrder = self:_next() }, self.Body)
	list(holder, 8)
	local head = new("TextButton", { BackgroundTransparency = 1, Text = "", Size = UDim2.new(1, 0, 0, 38), LayoutOrder = 1 }, holder)
	label(head, { Text = cfg.Title or "Color", Font = BOLD, TextSize = 14, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.new(1, -60, 0, 20) })
	local swatch = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(44, 24) }, head)
	corner(swatch, 8)
	stroke(swatch, 0.7)

	local panel = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 126), Visible = false, LayoutOrder = 2 }, holder)
	local sv = new("Frame", { Size = UDim2.new(1, 0, 0, 96) }, panel)
	corner(sv, 10)
	local white = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(255, 255, 255) }, sv)
	corner(white, 10)
	new("UIGradient", { Transparency = NumberSequence.new(0, 1) }, white)
	local black = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(0, 0, 0) }, sv)
	corner(black, 10)
	new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }, black)
	local cur = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(14, 14), BackgroundColor3 = rgb(255, 255, 255), ZIndex = 3 }, sv)
	corner(cur, 7)
	new("UIStroke", { Thickness = 2, Color = rgb(0, 0, 0), Transparency = 0.3 }, cur)

	local hue = new("Frame", { Position = UDim2.new(0, 0, 0, 106), Size = UDim2.new(1, 0, 0, 16), BackgroundColor3 = rgb(255, 255, 255) }, panel)
	corner(hue, 8)
	new("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, rgb(255, 0, 0)), ColorSequenceKeypoint.new(1 / 6, rgb(255, 255, 0)),
			ColorSequenceKeypoint.new(2 / 6, rgb(0, 255, 0)), ColorSequenceKeypoint.new(3 / 6, rgb(0, 255, 255)),
			ColorSequenceKeypoint.new(4 / 6, rgb(0, 0, 255)), ColorSequenceKeypoint.new(5 / 6, rgb(255, 0, 255)),
			ColorSequenceKeypoint.new(1, rgb(255, 0, 0)),
		}),
	}, hue)
	local hcur = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(6, 22), BackgroundColor3 = rgb(255, 255, 255), ZIndex = 3 }, hue)
	corner(hcur, 3)
	new("UIStroke", { Thickness = 1.5, Color = rgb(0, 0, 0), Transparency = 0.3 }, hcur)

	local obj = {}
	local function render()
		local c = Color3.fromHSV(h, s, v)
		sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
		swatch.BackgroundColor3 = c
		cur.Position = UDim2.fromScale(s, 1 - v)
		hcur.Position = UDim2.fromScale(h, 0.5)
		return c
	end
	local function changed(silent)
		local c = render()
		if cfg.Flag then NovaUI.Flags[cfg.Flag] = c end
		if not silent then fire(cfg.Callback, c) end
	end
	function obj:Set(c, silent)
		if typeof(c) == "Color3" then
			h, s, v = c:ToHSV()
			changed(silent)
		end
	end
	function obj:Get() return Color3.fromHSV(h, s, v) end
	draggable(sv, self.Scroller, function(pos)
		s = math.clamp((pos.X - sv.AbsolutePosition.X) / math.max(sv.AbsoluteSize.X, 1), 0, 1)
		v = 1 - math.clamp((pos.Y - sv.AbsolutePosition.Y) / math.max(sv.AbsoluteSize.Y, 1), 0, 1)
		changed(false)
	end)
	draggable(hue, self.Scroller, function(pos)
		h = math.clamp((pos.X - hue.AbsolutePosition.X) / math.max(hue.AbsoluteSize.X, 1), 0, 1)
		changed(false)
	end)
	head.MouseButton1Click:Connect(function()
		open = not open
		panel.Visible = open
	end)
	render()
	self:_flag(cfg.Flag, obj, Color3.fromHSV(h, s, v))
	return obj
end

function Section:PlayerList(cfg)
	cfg = cfg or {}
	local selected = nil
	local height = cfg.Height or 300
	local frame = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, height + 52), LayoutOrder = self:_next() }, self.Body)
	local search = new("TextBox", {
		Size = UDim2.new(1, 0, 0, 42), Text = "", PlaceholderText = "Search players", ClearTextOnFocus = false,
		Font = MED, TextSize = 14, TextXAlignment = LEFT,
	}, frame)
	corner(search, 12)
	pad(search, 14, 0, 14, 0)
	paint(search, "BackgroundColor3", "Card")
	paint(search, "TextColor3", "Text")
	paint(search, "PlaceholderColor3", "Sub")
	stroke(search, 0.93)
	local scroll = new("ScrollingFrame", {
		Position = UDim2.new(0, 0, 0, 50), Size = UDim2.new(1, 0, 1, -50), BackgroundTransparency = 1,
		ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = AY, ClipsDescendants = true,
	}, frame)
	list(scroll, 6)

	local obj = {}
	local styles = {}
	local function restyle()
		for _, f in ipairs(styles) do f(false) end
	end
	local function rebuild()
		styles = {}
		for _, c in ipairs(scroll:GetChildren()) do
			if c:IsA("TextButton") then c:Destroy() end
		end
		local q = string.lower(search.Text)
		local plist = {}
		for _, p in ipairs(Players:GetPlayers()) do
			if (cfg.IncludeSelf or p ~= LocalPlayer)
				and (q == "" or string.find(string.lower(p.Name), q, 1, true) or string.find(string.lower(p.DisplayName), q, 1, true)) then
				table.insert(plist, p)
			end
		end
		table.sort(plist, function(a, b) return string.lower(a.DisplayName) < string.lower(b.DisplayName) end)
		search.PlaceholderText = ("Search %d players"):format(#Players:GetPlayers() - (cfg.IncludeSelf and 0 or 1))
		for i, p in ipairs(plist) do
			local b = new("TextButton", { Size = UDim2.new(1, 0, 0, 56), Text = "", AutoButtonColor = false, LayoutOrder = i }, scroll)
			corner(b, 14)
			local img = new("ImageLabel", { Size = UDim2.fromOffset(40, 40), Position = UDim2.new(0, 10, 0.5, -20), BackgroundTransparency = 0 }, b)
			corner(img, 20)
			paint(img, "BackgroundColor3", "Raised")
			loadThumb(p.UserId, img)
			local n1 = label(b, { Text = p.DisplayName, Font = BOLD, TextSize = 14, Position = UDim2.new(0, 60, 0, 9), Size = UDim2.new(1, -90, 0, 18), TextTruncate = Enum.TextTruncate.AtEnd }, false)
			local n2 = label(b, { Text = "@" .. p.Name, TextSize = 12, Position = UDim2.new(0, 60, 0, 29), Size = UDim2.new(1, -90, 0, 16), TextTruncate = Enum.TextTruncate.AtEnd }, false)
			local function style(instant)
				local on = selected == p
				apply(b, { BackgroundColor3 = on and Theme.Accent or Theme.Card, BackgroundTransparency = on and 0.15 or 0.2 }, instant)
				apply(n1, { TextColor3 = on and Theme.OnAccent or Theme.Text }, instant)
				apply(n2, { TextColor3 = on and Theme.OnAccent or Theme.Sub }, instant)
			end
			table.insert(styles, style)
			bind(b, style)
			b.MouseButton1Click:Connect(function()
				selected = p
				restyle()
				fire(cfg.Callback, p)
			end)
		end
	end
	function obj:Get() return selected end
	function obj:Refresh() rebuild() end
	search:GetPropertyChangedSignal("Text"):Connect(rebuild)
	connect(Players.PlayerAdded, function() task.defer(rebuild) end)
	connect(Players.PlayerRemoving, function(p)
		if selected == p then
			selected = nil
			fire(cfg.Callback, nil)
		end
		task.defer(rebuild)
	end)
	rebuild()
	return obj
end

function Section:PlayerInfo(cfg)
	cfg = cfg or {}
	local range = cfg.Range or 60
	local player = nil
	local f = self:_row(96)
	local img = new("ImageLabel", { Size = UDim2.fromOffset(92, 92) }, f)
	corner(img, 14)
	paint(img, "BackgroundColor3", "Raised")
	local name = label(f, { Text = "No player selected", Font = BOLD, TextSize = 17, Position = UDim2.new(0, 106, 0, 4), Size = UDim2.new(1, -106, 0, 22), TextTruncate = Enum.TextTruncate.AtEnd })
	local user = label(f, { Text = "Pick someone from the list", TextSize = 12, Position = UDim2.new(0, 106, 0, 28), Size = UDim2.new(1, -106, 0, 16) }, "Sub")
	local age = label(f, { Text = "", TextSize = 12, Position = UDim2.new(0, 106, 0, 48), Size = UDim2.new(1, -106, 0, 16) }, "Sub")
	local rng = label(f, { Text = "", Font = BOLD, TextSize = 12, Position = UDim2.new(0, 106, 0, 68), Size = UDim2.new(1, -106, 0, 18) }, false)
	rng.TextColor3 = Theme.Accent

	local function tick()
		if not player or not player.Parent then return end
		local a = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		local b = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if a and b and (a.Position - b.Position).Magnitude <= range then
			rng.Text = "In range"
			rng.TextColor3 = rgb(70, 220, 130)
		else
			rng.Text = "Not in range"
			rng.TextColor3 = Theme.Accent
		end
	end
	table.insert(self.Window._tickers, tick)

	local obj = {}
	function obj:Set(p)
		player = p
		if p then
			name.Text = p.DisplayName
			user.Text = "@" .. p.Name
			age.Text = ("Account age: %dy %dd"):format(math.floor(p.AccountAge / 365), p.AccountAge % 365)
			img.Image = ""
			loadThumb(p.UserId, img)
			tick()
		else
			name.Text = "No player selected"
			user.Text = "Pick someone from the list"
			age.Text, rng.Text, img.Image = "", "", ""
		end
	end
	function obj:Get() return player end
	return obj
end

function Section:ThemePicker()
	local win = self.Window
	local c = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, LayoutOrder = self:_next() }, self.Body)
	new("UIGridLayout", { CellSize = UDim2.new(0.5, -4, 0, 88), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder }, c)
	local checks = {}
	for i, name in ipairs(THEME_ORDER) do
		local th = THEMES[name]
		local b = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = th.Card, LayoutOrder = i }, c)
		corner(b, 14)
		local st = new("UIStroke", { Color = th.Accent, Thickness = 1, Transparency = 0.85, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b)
		local pill = new("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 10), Size = UDim2.fromOffset(26, 12), BackgroundColor3 = th.Accent }, b)
		corner(pill, 6)
		label(b, { Text = name, Font = BOLD, TextSize = 13, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 12, 1, -10), Size = UDim2.new(1, -40, 0, 18) }, false).TextColor3 = th.Text
		local ck = new("Frame", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -10, 1, -10), Size = UDim2.fromOffset(20, 20), BackgroundColor3 = th.Accent, Visible = false }, b)
		corner(ck, 10)
		label(ck, { Text = "✓", Font = BOLD, TextSize = 12, TextXAlignment = CENTER, Size = UDim2.fromScale(1, 1) }, false).TextColor3 = th.OnAccent
		checks[name] = { ck = ck, st = st }
		b.MouseButton1Click:Connect(function()
			win:SetTheme(name)
			vibrate()
		end)
	end
	local function render()
		for name, o in pairs(checks) do
			local on = State.Theme == name
			o.ck.Visible = on
			o.st.Thickness = on and 2 or 1
			o.st.Transparency = on and 0 or 0.85
		end
	end
	table.insert(win._themeListeners, render)
	win._setters.Theme = function(v) win:SetTheme(v) end
	NovaUI.Flags.Theme = State.Theme
	render()
end

function Tab:Section(cfg)
	cfg = cfg or {}
	local side = (cfg.Side == "Right") and self.Right or self.Left
	self._n = self._n + 1
	local card = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, LayoutOrder = self._n }, side)
	corner(card, 18)
	panelPaint(card)
	stroke(card, 0.9)
	pad(card, 14, 12, 14, 14)
	list(card, 8)
	local s = setmetatable({ Window = self.Window, Tab = self, Body = card, Scroller = side, _order = 0 }, Section)
	if cfg.Title then
		local head = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 26), LayoutOrder = 0 }, card)
		local x = 0
		if cfg.Icon then
			icon(head, cfg.Icon, 17, "Sub", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0) })
			x = 28
		end
		label(head, { Text = cfg.Title, Font = BOLD, TextSize = 16, Position = UDim2.new(0, x, 0, 0), Size = UDim2.new(1, -x, 1, 0) })
	end
	return s
end

function Window:SetTheme(name)
	if not THEMES[name] then return end
	State.Theme = name
	Theme = THEMES[name]
	NovaUI.Flags.Theme = name
	refresh(false)
	for _, f in ipairs(self._themeListeners) do f() end
end

function Window:SetPanelAlpha(a)
	State.PanelAlpha = math.clamp(a, 0, 0.9)
	refresh(false)
end

function Window:SetVisible(v)
	self.Visible = v
	self._main.Visible = v
end

function Window:Toggle()
	self:SetVisible(not self.Visible)
end

function Window:Notify(cfg)
	cfg = cfg or {}
	local dur = cfg.Duration or 3.5
	self._toastId = self._toastId + 1
	local wrap = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, LayoutOrder = self._toastId }, self._toasts)
	local toast = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, Position = UDim2.new(1, 60, 0, 0) }, wrap)
	corner(toast, 16)
	panelPaint(toast)
	toast.BackgroundTransparency = 0.08
	stroke(toast, 0.85)
	pad(toast, 16, 12, 14, 12)
	list(toast, 3)
	label(toast, { Text = cfg.Title or "XZCelestial", Font = BOLD, TextSize = 15, Size = UDim2.new(1, 0, 0, 20), LayoutOrder = 1 })
	if cfg.Content then
		label(toast, { Text = cfg.Content, TextSize = 13, TextWrapped = true, AutomaticSize = AY, Size = UDim2.new(1, 0, 0, 0), LayoutOrder = 2 }, "Sub")
	end
	local bar = new("Frame", { Size = UDim2.new(1, 0, 0, 3), LayoutOrder = 3 }, toast)
	corner(bar, 2)
	paint(bar, "BackgroundColor3", "Accent")
	tween(toast, 0.3, { Position = UDim2.new(0, 0, 0, 0) }, Enum.EasingStyle.Quint)
	tween(bar, dur, { Size = UDim2.new(0, 0, 0, 3) }, Enum.EasingStyle.Linear)
	task.delay(dur, function()
		if toast.Parent then
			tween(toast, 0.25, { Position = UDim2.new(1, 60, 0, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
			task.wait(0.3)
			wrap:Destroy()
		end
	end)
end

function Window:CreateTab(cfg)
	cfg = cfg or {}
	local tab = setmetatable({ Window = self, Name = cfg.Name or "Tab", _n = 0, _active = false }, Tab)
	local btn = new("TextButton", { Size = UDim2.new(0, 0, 0, 44), AutomaticSize = AX, Text = "", AutoButtonColor = false, LayoutOrder = #self.Tabs + 1 }, self._dock)
	corner(btn, 22)
	list(btn, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
	pad(btn, 14, 0, 14, 0)
	local ic = icon(btn, cfg.Icon or "star", 18, false)
	ic.LayoutOrder = 1
	local nm = label(btn, { Text = tab.Name, Font = BOLD, TextSize = 15, AutomaticSize = AX, Size = UDim2.new(0, 0, 1, 0), Visible = false, LayoutOrder = 2 }, "Text")
	local function render(instant)
		local on = tab._active
		apply(btn, { BackgroundColor3 = on and Theme.Accent or Theme.Raised, BackgroundTransparency = on and 0.3 or 0.55 }, instant)
		apply(ic, { TextColor3 = on and Theme.Text or Theme.Sub }, instant)
		nm.Visible = on
	end
	bind(btn, render)
	tab._render = render

	tab.Page = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false }, self._main)
	local function column(anchorX, posX)
		local s = new("ScrollingFrame", {
			BackgroundTransparency = 1, ScrollBarThickness = 2, CanvasSize = UDim2.new(), AutomaticCanvasSize = AY,
			ClipsDescendants = true, AnchorPoint = Vector2.new(anchorX, 0),
			Position = UDim2.new(anchorX, posX, 0, 84), Size = UDim2.new(0.46, 0, 1, -162),
		}, tab.Page)
		new("UISizeConstraint", { MinSize = Vector2.new(280, 0), MaxSize = Vector2.new(520, 99999) }, s)
		list(s, 12)
		pad(s, 0, 0, 0, 12)
		return s
	end
	tab.Left = column(0, 16)
	tab.Right = column(1, -16)

	btn.MouseButton1Click:Connect(function()
		vibrate()
		self:_select(tab)
	end)
	table.insert(self.Tabs, tab)
	if #self.Tabs == 1 then self:_select(tab, true) end
	return tab
end

function Window:_select(tab, instant)
	for _, t in ipairs(self.Tabs) do
		local on = (t == tab)
		t._active = on
		t.Page.Visible = on
		t._render(instant == true)
	end
	if not instant then
		tab.Left.Position = UDim2.new(0, -24, 0, 84)
		tab.Right.Position = UDim2.new(1, 24, 0, 84)
		tween(tab.Left, 0.3, { Position = UDim2.new(0, 16, 0, 84) }, Enum.EasingStyle.Quint)
		tween(tab.Right, 0.3, { Position = UDim2.new(1, -16, 0, 84) }, Enum.EasingStyle.Quint)
	end
end

function NovaUI:CreateWindow(cfg)
	cfg = cfg or {}
	Binds = {}
	if cfg.Theme and THEMES[cfg.Theme] then
		State.Theme = cfg.Theme
		Theme = THEMES[cfg.Theme]
	end
	local win = setmetatable({
		Tabs = {}, Name = cfg.Name or "XZCelestial",
		ToggleKey = cfg.ToggleKey or Enum.KeyCode.RightShift, Visible = true,
		_setters = {}, _tickers = {}, _themeListeners = {}, _toastId = 0,
	}, Window)

	local gui = new("ScreenGui", { Name = "XZCelestial_" .. HttpService:GenerateGUID(false):sub(1, 6), ResetOnSpawn = false, IgnoreGuiInset = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999 })
	if syn and syn.protect_gui then pcall(syn.protect_gui, gui) end
	local parent = (gethui and gethui()) or (pcall(function() return game:GetService("CoreGui") end) and game:GetService("CoreGui")) or LocalPlayer:WaitForChild("PlayerGui")
	gui.Parent = parent
	GuiRoot = gui
	win.Gui = gui

	local root = new("Frame", { Name = "Root", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, gui)
	local uiScale = new("UIScale", {}, root)
	local function relayout()
		local sz = gui.AbsoluteSize
		local s = (UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled)
			and math.clamp(sz.Y / 660, 0.55, 1.5)
			or math.clamp(sz.Y / 820, 0.75, 1.2)
		uiScale.Scale = s
		root.Size = UDim2.fromOffset(sz.X / s, sz.Y / s)
	end
	relayout()
	connect(gui:GetPropertyChangedSignal("AbsoluteSize"), relayout)

	local main = new("Frame", { Name = "Main", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, root)
	win._main = main

	local topBar = new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 12), Size = UDim2.fromOffset(0, 54), AutomaticSize = AX }, main)
	corner(topBar, 27)
	panelPaint(topBar)
	stroke(topBar, 0.88)
	list(topBar, 14, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
	pad(topBar, 20, 0, 20, 0)
	label(topBar, { Text = win.Name, Font = BOLD, TextSize = 15, AutomaticSize = AX, Size = UDim2.new(0, 0, 1, 0) }, "Accent")
	local plL = label(topBar, { Text = "-/-", Font = BOLD, TextSize = 14, AutomaticSize = AX, Size = UDim2.new(0, 0, 1, 0) })
	local pgL = label(topBar, { Text = "0ms", Font = BOLD, TextSize = 14, AutomaticSize = AX, Size = UDim2.new(0, 0, 1, 0) }, "Sub")
	local upL = label(topBar, { Text = "0m 00s", Font = BOLD, TextSize = 14, AutomaticSize = AX, Size = UDim2.new(0, 0, 1, 0) }, "Sub")

	local dock = new("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -14), Size = UDim2.fromOffset(0, 58), AutomaticSize = AX }, main)
	corner(dock, 29)
	panelPaint(dock)
	stroke(dock, 0.88)
	list(dock, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
	pad(dock, 8, 0, 8, 0)
	win._dock = dock

	local toasts = new("Frame", { Name = "Toasts", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 76), Size = UDim2.fromOffset(300, 0), AutomaticSize = AY, ZIndex = 50 }, root)
	list(toasts, 8, Enum.FillDirection.Vertical, Enum.HorizontalAlignment.Right)
	win._toasts = toasts

	connect(UserInputService.InputBegan, function(i, gp)
		if not gp and win.ToggleKey and i.KeyCode == win.ToggleKey then win:Toggle() end
	end)

	task.spawn(function()
		while gui.Parent do
			plL.Text = #Players:GetPlayers() .. "/" .. Players.MaxPlayers .. " Plr"
			pgL.Text = getPing() .. "ms"
			upL.Text = formatTime(workspace.DistributedGameTime)
			for _, f in ipairs(win._tickers) do pcall(f) end
			task.wait(1)
		end
	end)

	return win
end

------------------------------------------------------------------------
-- Shared Gameplay Helpers & Network Resolver
------------------------------------------------------------------------
local Window = NovaUI:CreateWindow({ Name = "XZCelestial Hub", Theme = "Sun" })
local function notify(title, content)
	Window:Notify({ Title = title, Content = content })
end

local net
task.spawn(function()
	pcall(function()
		local m = ReplicatedStorage:WaitForChild("Modules", 10)
		local core = m:WaitForChild("Core", 10)
		net = require(core:WaitForChild("Net", 10))
	end)
	if not net then
		pcall(function()
			for _, v in ipairs(ReplicatedStorage:GetDescendants()) do
				if v:IsA("ModuleScript") and v.Name == "Net" then
					net = require(v)
					break
				end
			end
		end)
	end
end)

local function myDesc()
	local h = getHumanoid()
	return h and h:GetAppliedDescription()
end

local ANIM_PROPS = { "IdleAnimation", "WalkAnimation", "RunAnimation", "JumpAnimation", "FallAnimation", "ClimbAnimation", "SwimAnimation" }
local BODY_PROPS = { "Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg" }
local CLOTH_PROPS = { { "Pants", "Pants" }, { "Shirt", "Shirt" }, { "GraphicTShirt", "TShirt" }, { "Face", "Face" } }

local function idKey(n)
	return ("%.0f"):format(tonumber(n) or 0)
end

local function accBase(a)
	local t = a.AccessoryType
	return (typeof(t) == "EnumItem") and t.Name or tostring(t)
end

local function captureItems(desc)
	local items = {}
	local function add(id, ty, kind, extra)
		id = tonumber(id)
		if id and id ~= 0 then
			local it = { id = id, type = ty, kind = kind }
			if extra then
				for k, v in pairs(extra) do it[k] = v end
			end
			items[#items + 1] = it
		end
	end
	local ok, accs = pcall(function() return desc:GetAccessories(true) end)
	if ok and type(accs) == "table" then
		for _, a in ipairs(accs) do
			local base = accBase(a)
			add(a.AssetId, base:find("Accessory") and base or (base .. "Accessory"), "acc", {
				atype = base:gsub("Accessory$", ""), layered = a.IsLayered and true or false, order = a.Order or 0, puff = a.Puffiness or 0,
			})
		end
	end
	for _, c in ipairs(CLOTH_PROPS) do add(desc[c[1]], c[2], "cloth", { prop = c[1] }) end
	for _, k in ipairs(ANIM_PROPS) do add(desc[k], k, "anim", { prop = k }) end
	for _, k in ipairs(BODY_PROPS) do add(desc[k], k, "body", { prop = k }) end
	return items
end

local function avgColors(getter)
	local r, g, b, n = 0, 0, 0, 0
	for _, k in ipairs(BODY_PROPS) do
		local ok, c = pcall(getter, k)
		if ok and typeof(c) == "Color3" then
			r, g, b, n = r + c.R, g + c.G, b + c.B, n + 1
		end
	end
	if n > 0 then return { r / n, g / n, b / n } end
end

local function captureSkin(desc, char)
	local bc = char and char:FindFirstChildOfClass("BodyColors")
	if bc then
		local s = avgColors(function(k) return bc[k .. "Color3"] end)
		if s then return s end
	end
	return avgColors(function(k) return desc[k .. "Color"] end)
end

local function captureScale(desc)
	local function g(k, d)
		local ok, v = pcall(function() return desc[k] end)
		return (ok and tonumber(v)) or d
	end
	return { g("HeightScale", 1), g("WidthScale", 1), g("HeadScale", 1), g("DepthScale", g("WidthScale", 1)), g("BodyTypeScale", 0), g("ProportionScale", 0) }
end

local wearBusy = false
local function wearItems(items, skin, who, extra)
	if wearBusy then return false, "Already busy, wait a moment" end
	if not net then return false, "Game Net module not found" end
	if type(items) ~= "table" or #items == 0 then return false, "Nothing to wear (empty outfit)" end
	extra = extra or {}
	wearBusy = true
	local scale = extra.scale
	if not scale then
		local prev = myDesc()
		if prev then scale = captureScale(prev) end
	end

	local function zeroProps()
		local p = {}
		for _, k in ipairs({ "Shirt", "Pants", "GraphicTShirt", "Face", "Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg",
			"WalkAnimation", "RunAnimation", "JumpAnimation", "FallAnimation", "ClimbAnimation", "IdleAnimation", "SwimAnimation" }) do
			p[k] = 0
		end
		p.HeightScale, p.HeadScale, p.WidthScale, p.DepthScale, p.ProportionScale, p.BodyTypeScale = 1, 1, 1, 1, 0, 0
		return p
	end

	local function buildBatch()
		local accs, props = {}, zeroProps()
		for _, it in ipairs(items) do
			if it.kind == "acc" then
				accs[#accs + 1] = {
					Rotation = "  ", Position = "  ", Scale = "1 1 1", IsLayered = it.layered or false,
					AccessoryType = it.atype or tostring(it.type):gsub("Accessory$", ""), AssetId = it.id, Order = it.order or 0, Puffiness = it.puff or 0,
				}
			elseif it.prop then
				props[it.prop] = it.id
			end
		end
		if scale then
			props.HeightScale, props.WidthScale, props.HeadScale = scale[1] or 1, scale[2] or 1, scale[3] or 1
			props.DepthScale = scale[4] or scale[2] or 1
			props.BodyTypeScale, props.ProportionScale = scale[5] or 0, scale[6] or 0
		end
		return { accessories = accs, properties = props }
	end

	pcall(function() net.send("wear_outfit_from_desc", buildBatch()) end)
	task.wait(0.25)

	local desc = myDesc()
	local wornSet = {}
	if desc then
		local ok, accs = pcall(function() return desc:GetAccessories(true) end)
		if ok and type(accs) == "table" then
			for _, a in ipairs(accs) do wornSet["acc" .. idKey(a.AssetId)] = true end
		end
		for _, c in ipairs(CLOTH_PROPS) do wornSet[c[2] .. idKey(desc[c[1]])] = true end
		for _, k in ipairs(ANIM_PROPS) do wornSet[k .. idKey(desc[k])] = true end
		for _, k in ipairs(BODY_PROPS) do wornSet[k .. idKey(desc[k])] = true end
	end

	for _, it in ipairs(items) do
		local okWorn = (it.kind == "acc") and wornSet["acc" .. idKey(it.id)] or wornSet[it.type .. idKey(it.id)]
		if not okWorn then
			pcall(function() net.get("code", it.id, it.type) end)
			task.wait(0.02)
		end
	end

	if skin then
		pcall(function() net.send("skin_tone", Color3.new(skin[1], skin[2], skin[3])) end)
	end
	if extra.age then
		pcall(function() net.get("age", extra.age) end)
	end
	wearBusy = false
	return true, "Applied " .. #items .. " items"
end

local function serializeDesc(d)
	local P = {}
	for _, k in ipairs({ "Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg", "Face", "Shirt", "Pants", "GraphicTShirt",
		"RunAnimation", "WalkAnimation", "JumpAnimation", "FallAnimation", "ClimbAnimation", "IdleAnimation", "SwimAnimation" }) do
		P[k] = d[k] or 0
	end
	for _, k in ipairs({ "HeightScale", "WidthScale", "DepthScale", "HeadScale" }) do
		P[k] = d[k] or 1
	end
	P.BodyTypeScale = d.BodyTypeScale or 0
	P.ProportionScale = d.ProportionScale or 0
	local out = { accessories = {}, properties = P }
	pcall(function()
		for _, a in ipairs(d:GetAccessories(true)) do
			out.accessories[#out.accessories + 1] = {
				Rotation = "0 0 0", Position = "0 0 0", Scale = "1 1 1", IsLayered = a.IsLayered,
				AccessoryType = a.AccessoryType.Name, AssetId = a.AssetId, Order = a.Order or 0, Puffiness = a.Puffiness or 0,
			}
		end
	end)
	return out
end

local function applySize(hs, ws, hds, ds)
	hds = hds or hs
	ds = ds or ws
	local h = getHumanoid()
	if not h then return false, "Character not found" end
	local localOk = false
	for name, v in pairs({ BodyHeightScale = hs, BodyWidthScale = ws, BodyDepthScale = ds, HeadScale = hds }) do
		local o = h:FindFirstChild(name)
		if o and o:IsA("NumberValue") then
			o.Value = v
			localOk = true
		end
	end
	if net then
		local skin = captureSkin(myDesc() or h:GetAppliedDescription(), h.Parent)
		local okd, d = pcall(function() return h:GetAppliedDescription() end)
		if okd and d then
			local data = serializeDesc(d)
			data.properties.HeightScale = hs
			data.properties.WidthScale = ws
			data.properties.DepthScale = ds
			data.properties.HeadScale = hds
			local ok = pcall(function() net.send("wear_outfit_from_desc", data) end)
			if ok then
				task.wait(0.15)
				if skin then
					pcall(function() net.send("skin_tone", Color3.new(skin[1], skin[2], skin[3])) end)
				end
				return true, string.format("H=%.1f W=%.1f Head=%.1f", hs, ws, hds)
			end
		end
	end
	if localOk then return true, "Size applied (local only)" end
	return false, "Could not apply size"
end

local function autoW(s)
	if s <= 1 then return 1 end
	return math.max(1, math.floor(1 + (s - 1) * 1.34 + 0.5))
end
local function autoHead(s)
	if s <= 1 then return 1 end
	return math.max(1, math.floor(s + 0.5))
end

------------------------------------------------------------------------
-- AVATAR TAB (All Avatar Tools + Fit Saver)
------------------------------------------------------------------------
local Avatar = Window:CreateTab({ Name = "Avatar", Icon = "user" })
local target

local function needTarget()
	if not target or not target.Parent then
		notify("Select a player", "Pick someone from the list first.")
		return nil
	end
	return target
end

local syncConn, syncTracks, syncChar, animateWas = nil, {}, nil, nil
local function dropSyncTracks()
	for id, t in pairs(syncTracks) do
		pcall(function()
			t:Stop(0.15)
			t:Destroy()
		end)
		syncTracks[id] = nil
	end
end

local function stopSync()
	if syncConn then syncConn:Disconnect() syncConn = nil end
	dropSyncTracks()
	local an = syncChar and syncChar.Parent and syncChar:FindFirstChild("Animate")
	if an and animateWas ~= nil then an.Disabled = animateWas end
	animateWas, syncChar = nil, nil
end

local function startSync(getTarget, onLost)
	stopSync()
	local acc = 0
	syncConn = RunService.Heartbeat:Connect(function(dt)
		acc = acc + dt
		if acc < 0.08 then return end
		acc = 0
		local p = getTarget()
		if not p or not p.Parent then
			stopSync()
			if onLost then onLost() end
			return
		end
		local mc = LocalPlayer.Character
		local mh = getHumanoid()
		local ma = mh and mh:FindFirstChildOfClass("Animator")
		if not (mc and ma) then return end
		if mc ~= syncChar then
			dropSyncTracks()
			syncChar = mc
			local an = mc:FindFirstChild("Animate")
			if an then
				animateWas = an.Disabled
				an.Disabled = true
			end
			for _, t in ipairs(ma:GetPlayingAnimationTracks()) do t:Stop(0.1) end
		end
		local th = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
		local ta = th and th:FindFirstChildOfClass("Animator")
		if not ta then return end
		local playing = {}
		for _, tr in ipairs(ta:GetPlayingAnimationTracks()) do
			local id = tr.Animation and tr.Animation.AnimationId
			if id and id ~= "" and tr.WeightCurrent > 0.01 then
				playing[id] = true
				local mt = syncTracks[id]
				if not mt then
					local a = Instance.new("Animation")
					a.AnimationId = id
					local ok, t = pcall(function() return ma:LoadAnimation(a) end)
					if ok and t then
						local pr = tr.Priority
						t.Priority = (pr == Enum.AnimationPriority.Core or pr == Enum.AnimationPriority.Idle or pr == Enum.AnimationPriority.Movement) and Enum.AnimationPriority.Action or Enum.AnimationPriority.Action4
						t.Looped = tr.Looped
						t:Play(0.1, math.max(tr.WeightCurrent, 0.01), tr.Speed)
						pcall(function() t.TimePosition = tr.TimePosition end)
						syncTracks[id] = t
					end
				else
					if not mt.IsPlaying then mt:Play(0.1, math.max(tr.WeightCurrent, 0.01), tr.Speed) end
					mt:AdjustSpeed(tr.Speed)
					mt:AdjustWeight(math.max(tr.WeightCurrent, 0.01), 0.1)
					if math.abs(mt.TimePosition - tr.TimePosition) > 0.35 then
						pcall(function() mt.TimePosition = tr.TimePosition end)
					end
				end
			end
		end
		for id, t in pairs(syncTracks) do
			if not playing[id] then
				pcall(function()
					t:Stop(0.15)
					t:Destroy()
				end)
				syncTracks[id] = nil
			end
		end
	end)
end

local function optedOut(p)
	local function flag(o)
		local ok, v = pcall(function() return o:GetAttribute("hide_view_outfit") end)
		return ok and v == true
	end
	if flag(p) or (p.Character and flag(p.Character)) then return true end
	local ok, bio = pcall(function() return p:GetAttribute("bio") end)
	if ok and type(bio) == "string" then
		local b = bio:lower()
		if b:find("anti%s*%-?%s*steal") or b:find("anti%s*%-?%s*copy") or b:find("no%s*copy") then return true end
	end
	return false
end

local function copyAvatar(p)
	if p and optedOut(p) then return false, p.DisplayName .. " hides their outfit (privacy setting)" end
	if not p or not p.Character then return false, "Target character not loaded" end
	local th = p.Character:FindFirstChildOfClass("Humanoid") or p.Character:WaitForChild("Humanoid", 3)
	if not th then return false, "Target Humanoid not found" end
	local okd, td = pcall(function() return th:GetAppliedDescription() end)
	if not okd or not td then return false, "Could not read their outfit" end
	return wearItems(captureItems(td), captureSkin(td, p.Character), p.Name, { scale = captureScale(td), age = p:GetAttribute("age") })
end

local pinfo
local listSec = Avatar:Section({ Title = "Players", Icon = "users", Side = "Left" })
listSec:PlayerList({ Height = 320, Callback = function(p)
	target = p
	if pinfo then pinfo:Set(p) end
end })

local actSec = Avatar:Section({ Title = "Avatar Actions", Icon = "user", Side = "Right" })
pinfo = actSec:PlayerInfo({ Range = 60 })

local hideOn = false
task.spawn(function()
	while true do
		task.wait(0.3)
		if hideOn and target and target.Character then
			for _, p in ipairs(target.Character:GetDescendants()) do
				if p:IsA("BasePart") then p.LocalTransparencyModifier = 1 end
			end
		end
	end
end)

local act
act = actSec:Actions({
	{ Title = "Copy Avatar", Description = "Wear their look", Icon = "user", Callback = function()
		local p = needTarget()
		if not p then return end
		task.spawn(function()
			local ok, d = copyAvatar(p)
			notify(ok and "Copy Avatar" or "Copy Failed", ok and ("Copied " .. p.DisplayName .. ": " .. tostring(d)) or tostring(d))
		end)
	end },
	{ Title = "Sync Anim", Description = "Off", Icon = "game", Toggle = true, Callback = function(v)
		if v then
			if not needTarget() then
				act["Sync Anim"]:Set(false, true)
				return
			end
			startSync(function() return target end, function() act["Sync Anim"]:Set(false, true) end)
		else
			stopSync()
		end
	end },
	{ Title = "Spectate", Description = "Off", Icon = "eye", Toggle = true, Callback = function(v)
		local cam = workspace.CurrentCamera
		if v then
			local p = needTarget()
			local th = p and p.Character and p.Character:FindFirstChildOfClass("Humanoid")
			if not th then
				act["Spectate"]:Set(false, true)
				return
			end
			cam.CameraSubject = th
		else
			local h = getHumanoid()
			if h then cam.CameraSubject = h end
		end
	end },
	{ Title = "Hide", Description = "Off", Icon = "eye", Toggle = true, Callback = function(v)
		hideOn = v
		if v then
			if not needTarget() then
				hideOn = false
				act["Hide"]:Set(false, true)
			end
		else
			local c = target and target.Character
			if c then
				for _, p in ipairs(c:GetDescendants()) do
					if p:IsA("BasePart") then p.LocalTransparencyModifier = 0 end
				end
			end
		end
	end },
	{ Title = "Go To", Description = "Teleport to them", Icon = "bolt", Callback = function()
		local p = needTarget()
		local tr = p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
		local r = getRoot()
		if tr and r then r.CFrame = tr.CFrame * CFrame.new(0, 0, 3) end
	end },
	{ Title = "Copy Emote", Description = "Mimic for 8s", Icon = "star", Callback = function()
		local p = needTarget()
		if not p then return end
		act["Sync Anim"]:Set(true)
		task.delay(8, function() act["Sync Anim"]:Set(false) end)
	end },
	{ Title = "Stop Anim", Description = "Stop sync", Icon = "close", Callback = function()
		act["Sync Anim"]:Set(false)
	end },
})

-- Fit Saver inside Avatar Tab
local FIT_DIR = "XZCELESTIAL_HUB/fits"
local savedFits = {}
local function loadSavedFits()
	savedFits = {}
	pcall(function()
		if listfiles and readfile then
			for _, path in ipairs(listfiles(FIT_DIR)) do
				if tostring(path):lower():match("%.json$") then
					local ok, d = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
					if ok and type(d) == "table" and d.name and type(d.items) == "table" then
						savedFits[d.name] = d
					end
				end
			end
		end
	end)
end
local function persistFit(d)
	pcall(function()
		if makefolder and writefile then
			pcall(makefolder, "XZCELESTIAL_HUB")
			pcall(makefolder, FIT_DIR)
			local safe = tostring(d.name):gsub("[^%w%-_ ]", ""):gsub("%s+", "_")
			if safe == "" then safe = "fit" end
			writefile(FIT_DIR .. "/" .. safe:sub(1, 40) .. ".json", HttpService:JSONEncode(d))
		end
	end)
end

loadSavedFits()
local fitSec = Avatar:Section({ Title = "Fit Saver", Icon = "shirt", Side = "Right" })
local fitNameBox = fitSec:Input({ Placeholder = "Fit name" })
local fitDropdown

local function fitNames()
	local t = {}
	for k in pairs(savedFits) do table.insert(t, k) end
	table.sort(t)
	return t
end

fitSec:Actions({
	{ Title = "Save My Fit", Description = "Current look", Icon = "check", Callback = function()
		local d = myDesc()
		if not d then return notify("Fit Saver", "Character not loaded") end
		local items = captureItems(d)
		if #items == 0 then return notify("Fit Saver", "No items found") end
		local n = fitNameBox:Get()
		if n == "" then n = "MyFit_" .. os.date("%H%M%S") end
		local entry = { name = n, items = items, skin = captureSkin(d, LocalPlayer.Character), scale = captureScale(d) }
		savedFits[n] = entry
		persistFit(entry)
		if fitDropdown then fitDropdown:Refresh(fitNames()) end
		notify("Fit Saver", "Saved " .. n)
	end },
	{ Title = "Save Target", Description = "Their look", Icon = "users", Callback = function()
		local p = needTarget()
		local th = p and p.Character and p.Character:FindFirstChildOfClass("Humanoid")
		local d = th and th:GetAppliedDescription()
		if not d then return end
		if optedOut(p) then return notify("Fit Saver", p.DisplayName .. " hides their outfit") end
		local items = captureItems(d)
		if #items == 0 then return notify("Fit Saver", "No items found") end
		local n = fitNameBox:Get()
		if n == "" then n = p.DisplayName .. "_" .. os.date("%H%M%S") end
		local entry = { name = n, items = items, skin = captureSkin(d, p.Character), scale = captureScale(d) }
		savedFits[n] = entry
		persistFit(entry)
		if fitDropdown then fitDropdown:Refresh(fitNames()) end
		notify("Fit Saver", "Saved " .. n)
	end },
})

local selectedFit
fitDropdown = fitSec:Dropdown({
	Title = "Saved Fits",
	Options = fitNames(),
	Default = fitNames()[1],
	Callback = function(v) selectedFit = v end,
})

fitSec:Actions({
	{ Title = "Wear Fit", Description = "Equip selected", Icon = "shirt", Callback = function()
		local name = selectedFit or fitNames()[1]
		local entry = name and savedFits[name]
		if not entry then return notify("Fit Saver", "Select a saved fit first") end
		task.spawn(function()
			local ok, msg = wearItems(entry.items, entry.skin, name, { scale = entry.scale })
			notify("Fit Saver", tostring(msg))
		end)
	end },
	{ Title = "Delete Fit", Description = "Remove selected", Icon = "trash", Callback = function()
		local name = selectedFit or fitNames()[1]
		if not name or not savedFits[name] then return end
		local entry = savedFits[name]
		savedFits[name] = nil
		pcall(function()
			if delfile then
				local safe = tostring(entry.name):gsub("[^%w%-_ ]", ""):gsub("%s+", "_")
				delfile(FIT_DIR .. "/" .. safe:sub(1, 40) .. ".json")
			end
		end)
		if fitDropdown then fitDropdown:Refresh(fitNames()) end
		notify("Fit Saver", "Deleted " .. name)
	end },
})

------------------------------------------------------------------------
-- FEATURES TAB (All Character, Body Size, Utility, Visuals, Movement+ & Waypoints)
------------------------------------------------------------------------
local Features = Window:CreateTab({ Name = "Features", Icon = "feature" })

local rgbSkin, rgbTool, rgbLights, flash, antiInvis = false, false, false, false, false
local skinSaved, toolSaved, streetLights, streetOrig = nil, {}, {}, {}
local hue = 0
local BODY_COLOR_PROPS = { "HeadColor3", "TorsoColor3", "LeftArmColor3", "RightArmColor3", "LeftLegColor3", "RightLegColor3" }

local function restoreSkin()
	local c = LocalPlayer.Character
	local bc = c and c:FindFirstChildOfClass("BodyColors")
	if bc and skinSaved then
		for k, v in pairs(skinSaved) do bc[k] = v end
	end
	skinSaved = nil
end

local function restoreTool()
	for p, col in pairs(toolSaved) do
		if p.Parent then p.Color = col end
	end
	toolSaved = {}
end

local function restoreLights()
	for l, col in pairs(streetOrig) do
		if l.Parent then l.Color = col end
	end
end

local function collectStreetLights()
	streetLights, streetOrig = {}, {}
	for _, o in ipairs(workspace:GetDescendants()) do
		if o:IsA("Light") then
			local p, hit = o, false
			for _ = 1, 3 do
				if not p then break end
				local nm = p.Name:lower()
				if nm:find("light") or nm:find("lamp") or nm:find("street") then
					hit = true
					break
				end
				p = p.Parent
			end
			if hit then
				table.insert(streetLights, o)
				streetOrig[o] = o.Color
			end
		end
	end
end

RunService.Heartbeat:Connect(function(dt)
	if not (rgbSkin or rgbTool or rgbLights) then return end
	hue = (hue + dt * 0.25) % 1
	local col = Color3.fromHSV(hue, 1, 1)
	local c = LocalPlayer.Character
	if c and rgbSkin then
		local bc = c:FindFirstChildOfClass("BodyColors")
		if bc then
			if not skinSaved then
				skinSaved = {}
				for _, k in ipairs(BODY_COLOR_PROPS) do skinSaved[k] = bc[k] end
			end
			for _, k in ipairs(BODY_COLOR_PROPS) do bc[k] = col end
		end
	end
	if c and rgbTool then
		local tool = c:FindFirstChildOfClass("Tool")
		if tool then
			for _, p in ipairs(tool:GetDescendants()) do
				if p:IsA("BasePart") then
					if not toolSaved[p] then toolSaved[p] = p.Color end
					p.Color = col
				end
			end
		end
	end
	if rgbLights then
		for _, l in ipairs(streetLights) do
			if l.Parent then l.Color = col end
		end
	end
end)

task.spawn(function()
	local on = false
	while true do
		task.wait(0.35)
		if flash then
			on = not on
			local c = LocalPlayer.Character
			if c then
				for _, p in ipairs(c:GetDescendants()) do
					if p:IsA("BasePart") then p.LocalTransparencyModifier = on and 1 or 0 end
				end
			end
		else
			on = false
		end
	end
end)

local charSec = Features:Section({ Title = "Character", Icon = "user", Side = "Left" })
charSec:Toggle({ Title = "RGB Skin", Description = "Cycle skin tone (local)", Icon = "feature", Flag = "RGBSkin", Callback = function(v)
	rgbSkin = v
	if not v then restoreSkin() end
end })
charSec:Toggle({ Title = "RGB Tool", Description = "Cycle tool color (local)", Icon = "feature", Flag = "RGBTool", Callback = function(v)
	rgbTool = v
	if not v then restoreTool() end
end })
charSec:Toggle({ Title = "Flash Invisible", Description = "Blink character (local)", Icon = "eye", Flag = "FlashInvis", Callback = function(v)
	flash = v
	if not v then
		local c = LocalPlayer.Character
		if c then
			for _, p in ipairs(c:GetDescendants()) do
				if p:IsA("BasePart") then p.LocalTransparencyModifier = 0 end
			end
		end
	end
end })

local bodySec = Features:Section({ Title = "Body Size", Icon = "settings", Side = "Left" })
local autoScale = true
local sizeH, sizeW, sizeHead = 1, 1, 1

local function applyHeight(hh, noteTag)
	local ww, hd = sizeW, sizeHead
	if autoScale then ww, hd = autoW(hh), autoHead(hh) end
	task.spawn(function()
		local ok, e = applySize(hh, ww, hd)
		notify(ok and "Body Size" or "Body Size Failed", ok and (noteTag or string.format("H %s W %s Head %s", hh, ww, hd)) or tostring(e))
	end)
end

bodySec:Toggle({ Title = "Auto Width + Head", Description = "Width/head scale with height", Icon = "ruler", Default = true, Flag = "SizeAuto", Callback = function(v)
	autoScale = v
end })
bodySec:Input({ Placeholder = "Height (0.1 - 10000), type & enter", Numeric = true, Callback = function(t)
	local n = tonumber(t)
	if not n then return end
	n = math.clamp(n, 0.1, 10000)
	sizeH = n
	applyHeight(n)
end })
bodySec:Slider({ Title = "Height", Min = 0.1, Max = 100, Default = 1, Increment = 0.1, Suffix = "x", Flag = "SizeH", Callback = function(v) sizeH = v end })
bodySec:Slider({ Title = "Width", Min = 0.1, Max = 100, Default = 1, Increment = 0.1, Suffix = "x", Flag = "SizeW", Callback = function(v) sizeW = v end })
bodySec:Slider({ Title = "Head", Min = 0.1, Max = 100, Default = 1, Increment = 0.1, Suffix = "x", Flag = "SizeHead", Callback = function(v) sizeHead = v end })
bodySec:Button({ Title = "Apply Size", Style = "Primary", Callback = function() applyHeight(sizeH) end })
bodySec:Button({ Title = "Reset Size", Callback = function()
	task.spawn(function()
		local ok, e = applySize(1, 1, 1)
		notify("Body Size", ok and "Reset to normal" or tostring(e))
	end)
end })

local SIZE_PRESETS = {
	{ "Normal", 1, 1, 1, "user" }, { "Tall", 3, 4, 3, "ruler" }, { "Giant", 6, 8, 6, "stand" }, { "Titan", 15, 20, 15, "flame" },
	{ "Mega", 30, 40, 30, "rocket" }, { "Short", 0.6, 1, 0.8, "minus" }, { "Custom 59", 59, 79, 59, "star" }, { "Big Head", 1, 1, 3, "eye" },
	{ "Small Head", 3, 4, 1, "eye" }, { "Chonky", 2, 4, 2, "user" }, { "Wide", 1, 5, 1, "ruler" },
}
local presetActs = {}
for _, p in ipairs(SIZE_PRESETS) do
	presetActs[#presetActs + 1] = {
		Title = p[1],
		Description = string.format("H%s W%s Hd%s", p[2], p[3], p[4]),
		Icon = p[5],
		Callback = function()
			task.spawn(function()
				local ok, e = applySize(p[2], p[3], p[4])
				notify("Body Size", ok and p[1] or tostring(e))
			end)
		end,
	}
end
bodySec:Actions(presetActs)

-- Utility, Visuals, Movement+ & Waypoints on Right column
local espOn, espColor, espHL = false, rgb(92, 124, 255), {}
local function espClear(p)
	if espHL[p] then
		espHL[p]:Destroy()
		espHL[p] = nil
	end
end
local function espAdd(p)
	espClear(p)
	if p == LocalPlayer or not espOn or not p.Character then return end
	local h = Instance.new("Highlight")
	h.FillColor = espColor
	h.OutlineColor = Color3.new(1, 1, 1)
	h.FillTransparency = 0.55
	h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	h.Parent = p.Character
	espHL[p] = h
end
local function hookEspPlayer(p)
	p.CharacterAdded:Connect(function()
		task.wait(0.6)
		espAdd(p)
	end)
end
for _, p in ipairs(Players:GetPlayers()) do hookEspPlayer(p) end
Players.PlayerAdded:Connect(hookEspPlayer)
Players.PlayerRemoving:Connect(espClear)

task.spawn(function()
	while true do
		task.wait(0.5)
		if antiInvis then
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= LocalPlayer and p.Character then
					for _, part in ipairs(p.Character:GetChildren()) do
						if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" and part.Transparency > 0.9 then
							part.Transparency = 0
						end
					end
				end
			end
		end
	end
end)

local spawnCF
LocalPlayer.CharacterAdded:Connect(function(c)
	if spawnCF then
		local r = c:WaitForChild("HumanoidRootPart", 8)
		task.wait(0.5)
		if r and r.Parent then c:PivotTo(spawnCF) end
	end
end)

local utilSec = Features:Section({ Title = "Utility", Icon = "settings", Side = "Right" })
utilSec:Toggle({ Title = "Player ESP", Description = "Highlight players through walls", Icon = "eye", Flag = "ESP", Callback = function(v)
	espOn = v
	for _, p in ipairs(Players:GetPlayers()) do
		if v then espAdd(p) else espClear(p) end
	end
end })
utilSec:ColorPicker({ Title = "ESP Color", Default = espColor, Flag = "ESPColor", Callback = function(c)
	espColor = c
	for _, h in pairs(espHL) do h.FillColor = c end
end })
utilSec:Toggle({ Title = "Anti Invisible Players", Description = "Reveal invisible players", Icon = "eye", Flag = "AntiInvis", Callback = function(v) antiInvis = v end })
utilSec:Toggle({ Title = "RGB Street Lights", Description = "Cycle street lights (local)", Icon = "palette", Flag = "RGBLights", Callback = function(v)
	if v then
		task.spawn(function()
			collectStreetLights()
			rgbLights = true
		end)
	else
		rgbLights = false
		restoreLights()
	end
end })
utilSec:Button({ Title = "Set SpawnPoint", Callback = function()
	local r = getRoot()
	if r then
		spawnCF = r.CFrame
		notify("Spawn", "Spawn point saved.")
	end
end })
utilSec:Button({ Title = "Clear SpawnPoint", Callback = function()
	spawnCF = nil
	notify("Spawn", "Spawn point cleared.")
end })

-- Visuals & Camera
local xrayParts = {}
local fc = { on = false, speed = 50, yaw = 0, pitch = 0, conns = {} }
local function fcStop()
	if not fc.on then return end
	fc.on = false
	for _, c in ipairs(fc.conns) do c:Disconnect() end
	fc.conns = {}
	local cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Custom
	local h, r = getHumanoid(), getRoot()
	if h then cam.CameraSubject = h end
	if r then r.Anchored = false end
end
local function fcStart()
	if fc.on then return end
	local cam, r = workspace.CurrentCamera, getRoot()
	if not r then return notify("Freecam", "Character not found") end
	fc.on = true
	local look = cam.CFrame.LookVector
	fc.yaw, fc.pitch = math.atan2(-look.X, -look.Z), math.asin(math.clamp(look.Y, -0.99, 0.99))
	local pos = cam.CFrame.Position
	cam.CameraType = Enum.CameraType.Scriptable
	r.Anchored = true
	local rmb = false
	table.insert(fc.conns, UserInputService.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton2 then rmb = true end
	end))
	table.insert(fc.conns, UserInputService.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton2 then rmb = false end
	end))
	table.insert(fc.conns, UserInputService.InputChanged:Connect(function(i, gp)
		local d
		if i.UserInputType == Enum.UserInputType.MouseMovement and rmb then
			d = i.Delta
		elseif i.UserInputType == Enum.UserInputType.Touch and not gp then
			d = i.Delta
		end
		if d then
			fc.yaw = fc.yaw - d.X * 0.004
			fc.pitch = math.clamp(fc.pitch - d.Y * 0.004, -1.5, 1.5)
		end
	end))
	table.insert(fc.conns, RunService.RenderStepped:Connect(function(dt)
		local rot = CFrame.Angles(0, fc.yaw, 0) * CFrame.Angles(fc.pitch, 0, 0)
		local move = Vector3.zero
		local h = getHumanoid()
		if h then
			local md = h.MoveDirection
			if md.Magnitude > 0 then
				local flat = CFrame.Angles(0, fc.yaw, 0)
				local c = workspace.CurrentCamera.CFrame
				move = flat:VectorToWorldSpace(Vector3.new(md:Dot(c.RightVector), 0, -md:Dot(Vector3.new(c.LookVector.X, 0, c.LookVector.Z).Unit)))
			end
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.W) then move = move + rot.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then move = move - rot.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then move = move + rot.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then move = move - rot.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.E) or UserInputService:IsKeyDown(Enum.KeyCode.Space) then move = move + Vector3.yAxis end
		if UserInputService:IsKeyDown(Enum.KeyCode.Q) or UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then move = move - Vector3.yAxis end
		pos = pos + move * fc.speed * dt
		workspace.CurrentCamera.CFrame = CFrame.new(pos) * rot
	end))
end

local visSec = Features:Section({ Title = "Visuals & Camera", Icon = "eye", Side = "Right" })
visSec:Actions({
	{ Title = "Freecam", Description = "Off", Icon = "eye", Toggle = true, Callback = function(v)
		if v then fcStart() else fcStop() end
	end },
	{ Title = "X-Ray", Description = "Off", Icon = "cube", Toggle = true, Callback = function(v)
		if v then
			for _, o in ipairs(workspace:GetDescendants()) do
				if o:IsA("BasePart") and not (LocalPlayer.Character and o:IsDescendantOf(LocalPlayer.Character)) and not o.Parent:FindFirstChildOfClass("Humanoid") and o.Transparency < 0.5 then
					xrayParts[o] = o.Transparency
					o.LocalTransparencyModifier = 0.6
				end
			end
		else
			for o in pairs(xrayParts) do pcall(function() o.LocalTransparencyModifier = 0 end) end
			xrayParts = {}
		end
	end },
	{ Title = "Fullbright", Description = "Tap", Icon = "sun", Callback = function()
		Lighting.Brightness = 2
		Lighting.ClockTime = 14
		Lighting.FogEnd = 1e6
		Lighting.GlobalShadows = false
		Lighting.Ambient = rgb(200, 200, 200)
		Lighting.OutdoorAmbient = rgb(200, 200, 200)
		notify("Visuals", "Fullbright enabled")
	end },
	{ Title = "No Fog", Description = "Tap", Icon = "sun", Callback = function()
		Lighting.FogEnd = 1e6
		for _, e in ipairs(Lighting:GetChildren()) do
			if e:IsA("Atmosphere") then e.Density = 0 end
		end
		notify("Visuals", "Fog removed")
	end },
})
visSec:Slider({ Title = "Max Zoom", Min = 10, Max = 2000, Default = 128, Increment = 10, Flag = "MaxZoom", Callback = function(v) LocalPlayer.CameraMaxZoomDistance = v end })
visSec:Slider({ Title = "Brightness", Min = 0, Max = 10, Default = 2, Increment = 0.5, Flag = "Bright", Callback = function(v) Lighting.Brightness = v end })

-- Movement+ & Waypoints
local airConn, airPlat, spinConn, afkConn
local movSec = Features:Section({ Title = "Movement+", Icon = "run", Side = "Right" })
movSec:Actions({
	{ Title = "Airwalk", Description = "Off", Icon = "cube", Toggle = true, Callback = function(v)
		if airConn then airConn:Disconnect() airConn = nil end
		if airPlat then airPlat:Destroy() airPlat = nil end
		if v then
			airConn = RunService.Heartbeat:Connect(function()
				local r = getRoot()
				if not r then return end
				if not airPlat then
					airPlat = Instance.new("Part")
					airPlat.Size = Vector3.new(8, 1, 8)
					airPlat.Anchored = true
					airPlat.Transparency = 1
					airPlat.Parent = workspace
				end
				local y = r.Position.Y - 3.5
				airPlat.CFrame = CFrame.new(r.Position.X, UserInputService:IsKeyDown(Enum.KeyCode.Space) and (y + 1) or y, r.Position.Z)
			end)
		end
	end },
	{ Title = "Spin", Description = "Off", Icon = "refresh", Toggle = true, Callback = function(v)
		if spinConn then spinConn:Disconnect() spinConn = nil end
		if v then
			spinConn = RunService.Heartbeat:Connect(function()
				local r = getRoot()
				if r then r.CFrame = r.CFrame * CFrame.Angles(0, math.rad(12), 0) end
			end)
		end
	end },
	{ Title = "Anti AFK", Description = "Off", Icon = "clock", Toggle = true, Callback = function(v)
		if afkConn then afkConn:Disconnect() afkConn = nil end
		if v then
			local vu = game:GetService("VirtualUser")
			afkConn = LocalPlayer.Idled:Connect(function()
				pcall(function()
					vu:CaptureController()
					vu:ClickButton2(Vector2.new())
				end)
			end)
		end
	end },
	{ Title = "Anti Sit", Description = "Off", Icon = "shield", Toggle = true, Callback = function(v)
		local h = getHumanoid()
		if h then h:SetStateEnabled(Enum.HumanoidStateType.Seated, not v) end
	end },
	{ Title = "Click TP", Description = "Get tool", Icon = "bolt", Callback = function()
		local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
		if not bp or bp:FindFirstChild("Click TP") then return end
		local tool = Instance.new("Tool")
		tool.Name = "Click TP"
		tool.RequiresHandle = false
		tool.Parent = bp
		tool.Activated:Connect(function()
			local m = LocalPlayer:GetMouse()
			local r = getRoot()
			if r and m.Hit then r.CFrame = CFrame.new(m.Hit.Position + Vector3.new(0, 3, 0)) end
		end)
		notify("Click TP", "Added to backpack")
	end },
	{ Title = "Float", Description = "No gravity", Icon = "star", Toggle = true, Callback = function(v)
		workspace.Gravity = v and 0 or 196.2
	end },
})
movSec:Slider({ Title = "Gravity", Min = 0, Max = 400, Default = 196, Increment = 4, Flag = "Gravity", Callback = function(v) workspace.Gravity = v end })
movSec:Slider({ Title = "Hip Height", Min = 0, Max = 50, Default = 0, Increment = 0.5, Flag = "HipHeight", Callback = function(v)
	local h = getHumanoid()
	if h then h.HipHeight = v end
end })

local waypoints = {}
local wpSec = Features:Section({ Title = "Waypoints", Icon = "home", Side = "Right" })
local wpBox = wpSec:Input({ Placeholder = "Waypoint name" })
wpSec:Actions({
	{ Title = "Save Here", Description = "Current spot", Icon = "check", Callback = function()
		local r = getRoot()
		local n = tostring(wpBox:Get() or ""):gsub("^%s+", ""):gsub("%s+$", ""):lower()
		if not r or n == "" then return notify("Waypoints", "Enter a name first") end
		waypoints[n] = r.CFrame
		notify("Waypoints", "Saved " .. n)
	end },
	{ Title = "Teleport", Description = "To name", Icon = "bolt", Callback = function()
		local r = getRoot()
		local n = tostring(wpBox:Get() or ""):gsub("^%s+", ""):gsub("%s+$", ""):lower()
		if r and waypoints[n] then
			r.CFrame = waypoints[n]
			notify("Waypoints", "Teleported to " .. n)
		else
			notify("Waypoints", "Waypoint not found")
		end
	end },
	{ Title = "List", Description = "All saved", Icon = "star", Callback = function()
		local t = {}
		for k in pairs(waypoints) do table.insert(t, k) end
		notify("Waypoints", #t > 0 and table.concat(t, ", ") or "No waypoints saved")
	end },
	{ Title = "Delete", Description = "By name", Icon = "trash", Callback = function()
		local n = tostring(wpBox:Get() or ""):gsub("^%s+", ""):gsub("%s+$", ""):lower()
		waypoints[n] = nil
		notify("Waypoints", "Deleted " .. tostring(n))
	end },
})

------------------------------------------------------------------------
-- SETTINGS TAB
------------------------------------------------------------------------
local Settings = Window:CreateTab({ Name = "Settings", Icon = "settings" })
local thSec = Settings:Section({ Title = "Themes", Icon = "palette", Side = "Left" })
thSec:ThemePicker()

local uiSec = Settings:Section({ Title = "Interface", Icon = "settings", Side = "Right" })
uiSec:Slider({ Title = "Panel Transparency", Min = 0, Max = 60, Default = math.floor(State.PanelAlpha * 100 + 0.5), Suffix = "%", Flag = "PanelAlpha", Callback = function(v)
	Window:SetPanelAlpha(v / 100)
end })
uiSec:Keybind({ Title = "Toggle Menu", Default = Window.ToggleKey, Flag = "ToggleKey", OnChange = function(k)
	if k then Window.ToggleKey = k end
end })
uiSec:Button({ Title = "Rejoin Server", Callback = function()
	pcall(function()
		if #Players:GetPlayers() <= 1 then
			LocalPlayer:Kick("
Rejoining...")
			task.wait()
			TeleportService:Teleport(game.PlaceId, LocalPlayer)
		else
			TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
		end
	end)
end })

notify("XZCelestial Hub", "Loaded Avatar & Features tabs. Press RightShift to toggle.")
