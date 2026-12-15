local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Stats = game:GetService("Stats")

local SimpleAutoGui = {}
SimpleAutoGui.__index = SimpleAutoGui

local DefaultTheme = {
	PanelBg = Color3.fromRGB(18, 20, 26),
	HeaderBg = Color3.fromRGB(25, 28, 36),
	RowBg = Color3.fromRGB(27, 31, 40),
	Shadow = Color3.fromRGB(12, 13, 17),
	Stroke = Color3.fromRGB(52, 59, 76),
	TextMain = Color3.fromRGB(240, 244, 250),
	TextMuted = Color3.fromRGB(150, 160, 178),
	OnBg = Color3.fromRGB(34, 158, 92),
	OnStroke = Color3.fromRGB(72, 205, 132),
	OffBg = Color3.fromRGB(156, 48, 58),
	OffStroke = Color3.fromRGB(214, 92, 104),
	Accent = Color3.fromRGB(88, 138, 255),
}

local ColorThemes = {
	Default = {
		Accent = Color3.fromRGB(88, 138, 255),
		PanelBg = Color3.fromRGB(18, 20, 26),
		HeaderBg = Color3.fromRGB(25, 28, 36),
		RowBg = Color3.fromRGB(27, 31, 40),
		Stroke = Color3.fromRGB(52, 59, 76),
	},
	Aurora = {
		Accent = Color3.fromRGB(16, 185, 129),
		PanelBg = Color3.fromRGB(16, 24, 28),
		HeaderBg = Color3.fromRGB(21, 32, 37),
		RowBg = Color3.fromRGB(24, 37, 43),
		Stroke = Color3.fromRGB(45, 72, 82),
	},
	Senja = {
		Accent = Color3.fromRGB(249, 115, 22),
		PanelBg = Color3.fromRGB(28, 19, 24),
		HeaderBg = Color3.fromRGB(36, 24, 30),
		RowBg = Color3.fromRGB(42, 28, 35),
		Stroke = Color3.fromRGB(84, 52, 64),
	},
	Lautan = {
		Accent = Color3.fromRGB(34, 211, 238),
		PanelBg = Color3.fromRGB(15, 23, 36),
		HeaderBg = Color3.fromRGB(20, 31, 48),
		RowBg = Color3.fromRGB(24, 37, 56),
		Stroke = Color3.fromRGB(46, 68, 98),
	},
	Neon = {
		Accent = Color3.fromRGB(170, 100, 255),
		PanelBg = Color3.fromRGB(22, 18, 32),
		HeaderBg = Color3.fromRGB(29, 24, 42),
		RowBg = Color3.fromRGB(34, 28, 49),
		Stroke = Color3.fromRGB(68, 56, 96),
	},
}

local ThemeOrder = { "Default", "Aurora", "Senja", "Lautan", "Neon" }

local function safeCall(fn, ...)
	if type(fn) ~= "function" then return end
	local ok, err = pcall(fn, ...)
	if not ok then
		warn("[SimpleAutoGui Callback Error]:", tostring(err))
	end
end

local function addCorner(inst, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = inst
	return c
end

local function addStroke(inst, color, thickness)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness or 1
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = inst
	return s
end

local function tween(inst, props, duration, style, dir)
	local t = TweenService:Create(
		inst,
		TweenInfo.new(
			duration or 0.18,
			style or Enum.EasingStyle.Quad,
			dir or Enum.EasingDirection.Out
		),
		props
	)
	t:Play()
	return t
end

local function bounceButton(btn, downScale)
	if not btn or not btn.Parent then return end
	local scaleInst = btn:FindFirstChildOfClass("UIScale")
	if not scaleInst then
		scaleInst = Instance.new("UIScale")
		scaleInst.Scale = 1
		scaleInst.Parent = btn
	end
	scaleInst.Scale = downScale or 0.88
	tween(scaleInst, { Scale = 1 }, 0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
end

local function formatDuration(sec)
	local s = math.max(0, math.floor(sec))
	local m = math.floor(s / 60)
	local r = s % 60
	return ("%02d:%02d"):format(m, r)
end

local function getPingMs()
	local ok, pingVal = pcall(function()
		local netItem = Stats and Stats.Network and Stats.Network.ServerStatsItem and Stats.Network.ServerStatsItem["Data Ping"]
		if netItem and type(netItem.GetValue) == "function" then
			return netItem:GetValue()
		end
		return nil
	end)
	if ok and type(pingVal) == "number" and pingVal > 0 then
		return math.floor(pingVal + 0.5)
	end
	return nil
end

local function getEnvTable()
	if type(getgenv) == "function" then
		local ok, env = pcall(getgenv)
		if ok and type(env) == "table" then
			return env
		end
	end
	return nil
end

local function loadSavedSettings(saveKey)
	local filePath = "SimpleAutoGui_" .. tostring(saveKey) .. ".json"
	if type(isfile) == "function" and type(readfile) == "function" then
		local okExists, exists = pcall(isfile, filePath)
		if okExists and exists then
			local okRead, raw = pcall(readfile, filePath)
			if okRead and type(raw) == "string" and raw ~= "" then
				local okDecode, decoded = pcall(function()
					return HttpService:JSONDecode(raw)
				end)
				if okDecode and type(decoded) == "table" then
					return decoded
				end
			end
		end
	end

	local env = getEnvTable()
	if env and type(env._SimpleAutoGuiSaved) == "table" and type(env._SimpleAutoGuiSaved[saveKey]) == "table" then
		return env._SimpleAutoGuiSaved[saveKey]
	end
	return nil
end

local function persistSavedSettings(saveKey, data)
	local filePath = "SimpleAutoGui_" .. tostring(saveKey) .. ".json"
	local okEncode, encoded = pcall(function()
		return HttpService:JSONEncode(data)
	end)
	if okEncode and type(writefile) == "function" then
		pcall(writefile, filePath, encoded)
	end

	local env = getEnvTable()
	if env then
		env._SimpleAutoGuiSaved = env._SimpleAutoGuiSaved or {}
		env._SimpleAutoGuiSaved[saveKey] = data
	end
end

function SimpleAutoGui.new(options)
	options = options or {}

	local player = options.Player or Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")
	local titleText = options.Title or "AUTO CONTROL"
	local idleSubtitle = options.Subtitle or "Ready"
	local activeSubtitle = options.ActiveSubtitle or "Auto Play Active"
	local initialState = options.InitialAutoPlay == true
	local onToggleCallback = options.OnToggle
	local showToast = options.ShowToast ~= false
	local showFloatingButton = options.ShowFloatingButton ~= false
	local showProfile = options.ShowProfile ~= false
	local showLiveStats = options.ShowLiveStats ~= false
	local mainTabName = options.MainTabName or "Main"
	local settingTabName = options.SettingTabName or options.ThemeTabName or "Setting"
	local toggleKey = options.ToggleKey or Enum.KeyCode.RightShift
	local saveThemeEnabled = options.SaveTheme ~= false
	local savePositionEnabled = options.SavePosition ~= false
	local saveKey = options.SaveKey or tostring(game.PlaceId)
	local autoFitHeight = options.AutoFitHeight ~= false
	local sideLightsEnabled = options.SideLights ~= false

	local savedData = saveThemeEnabled and loadSavedSettings(saveKey) or nil
	if savedData then
		if type(savedData.ShowToast) == "boolean" then
			showToast = savedData.ShowToast
		end
		if type(savedData.ShowFloatingButton) == "boolean" then
			showFloatingButton = savedData.ShowFloatingButton
		end
		if type(savedData.SideLights) == "boolean" then
			sideLightsEnabled = savedData.SideLights
		end
		if type(savedData.ShowLiveStats) == "boolean" then
			showLiveStats = savedData.ShowLiveStats
		end
	end

	local existing = playerGui:FindFirstChild("SimpleAutoGui")
	if existing then
		existing:Destroy()
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "SimpleAutoGui"
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = playerGui

	local connections = {}
	local function track(conn)
		table.insert(connections, conn)
		return conn
	end

	local startClock = os.clock()
	local minWidth = 240
	local maxWidth = 560
	local minExpandedHeight = options.MinHeight or 185
	local maxExpandedHeight = options.MaxHeight or 640

	local panelWidth = math.clamp(options.Width or 264, minWidth, maxWidth)
	local headerHeight = 42
	local tabBarHeight = 28
	local liveBarHeight = 20
	local contentPadTop = 8
	local contentPadBottom = 8
	local profileHeight = showProfile and 46 or 0
	local baseMinHeight = headerHeight

	local mainContentHeight = 46
	local settingContentHeight = 82 + 6 + 38 + 6 + 38 + 6 + 32 + 6 + 32
	local activeTabIndex = 1
	local manualResizeActive = false

	local function getLiveBarSpace()
		return showLiveStats and (liveBarHeight + 5) or 0
	end

	local function computeFittedHeight()
		local activePageHeight = (activeTabIndex == 2) and settingContentHeight or mainContentHeight
		local total = headerHeight
			+ contentPadTop
			+ getLiveBarSpace()
			+ tabBarHeight
			+ 6
			+ activePageHeight
			+ profileHeight
			+ contentPadBottom
		return math.clamp(total, minExpandedHeight, maxExpandedHeight)
	end

	local currentExpandedHeight = options.Height or computeFittedHeight()
	currentExpandedHeight = math.clamp(currentExpandedHeight, minExpandedHeight, maxExpandedHeight)

	local isMinimized = false

	local defaultPos = options.Position or UDim2.new(0.5, -math.floor(panelWidth / 2), 0.22, 0)
	if savePositionEnabled and savedData and type(savedData.PosXScale) == "number" and type(savedData.PosXOffset) == "number" and type(savedData.PosYScale) == "number" and type(savedData.PosYOffset) == "number" then
		defaultPos = UDim2.new(savedData.PosXScale, savedData.PosXOffset, savedData.PosYScale, savedData.PosYOffset)
	end

	local root = Instance.new("Frame")
	root.Name = "RootPanel"
	root.Size = UDim2.fromOffset(panelWidth, currentExpandedHeight)
	root.Position = defaultPos
	root.BackgroundTransparency = 1
	root.Parent = gui

	local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
	local uiScale = Instance.new("UIScale")
	uiScale.Scale = math.clamp(math.min(1, (viewport.Y - 70) / 160), 0.75, 1.15)
	uiScale.Parent = root

	local function clampRootToViewport()
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local s = uiScale.Scale > 0 and uiScale.Scale or 1
		local w = root.Size.X.Offset * s
		local h = root.Size.Y.Offset * s
		local absX = root.Position.X.Scale * vp.X + root.Position.X.Offset
		local absY = root.Position.Y.Scale * vp.Y + root.Position.Y.Offset
		local clampedX = math.clamp(absX, -w + 48, math.max(0, vp.X - 48))
		local clampedY = math.clamp(absY, 0, math.max(0, vp.Y - 40))
		if math.abs(clampedX - absX) > 0.5 or math.abs(clampedY - absY) > 0.5 then
			root.Position = UDim2.fromOffset(clampedX, clampedY)
		end
	end

	local shadows = {}
	for i = 4, 1, -1 do
		local sh = Instance.new("Frame")
		sh.Name = "Shadow_" .. i
		sh.Size = UDim2.fromScale(1, 1)
		sh.Position = UDim2.fromOffset(i, i)
		sh.BackgroundColor3 = DefaultTheme.Shadow
		sh.BackgroundTransparency = 0.3 + (i - 1) * 0.16
		sh.BorderSizePixel = 0
		sh.ZIndex = 0
		sh.Parent = root
		addCorner(sh, 12)
		table.insert(shadows, sh)
	end

	local frame = Instance.new("Frame")
	frame.Name = "MainPanel"
	frame.Size = UDim2.fromScale(1, 1)
	frame.Position = UDim2.new()
	frame.BackgroundColor3 = DefaultTheme.PanelBg
	frame.BorderSizePixel = 0
	frame.ClipsDescendants = true
	frame.ZIndex = 2
	frame.Parent = root
	addCorner(frame, 12)
	local panelStroke = addStroke(frame, DefaultTheme.Stroke, 1.4)

	local borderLightGrad = Instance.new("UIGradient")
	borderLightGrad.Name = "SideLightGradient"
	borderLightGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, DefaultTheme.Accent),
		ColorSequenceKeypoint.new(0.35, DefaultTheme.Stroke),
		ColorSequenceKeypoint.new(0.7, DefaultTheme.Accent),
		ColorSequenceKeypoint.new(1, DefaultTheme.Stroke),
	})
	borderLightGrad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.05),
		NumberSequenceKeypoint.new(0.35, 0.72),
		NumberSequenceKeypoint.new(0.7, 0.1),
		NumberSequenceKeypoint.new(1, 0.72),
	})
	borderLightGrad.Enabled = sideLightsEnabled
	borderLightGrad.Parent = panelStroke

	local leftSideLight = Instance.new("Frame")
	leftSideLight.Name = "LeftSideLight"
	leftSideLight.Size = UDim2.new(0, 3, 1, -24)
	leftSideLight.Position = UDim2.fromOffset(0, 12)
	leftSideLight.BackgroundColor3 = DefaultTheme.Accent
	leftSideLight.BackgroundTransparency = 0.2
	leftSideLight.BorderSizePixel = 0
	leftSideLight.Visible = sideLightsEnabled
	leftSideLight.ZIndex = 7
	leftSideLight.Parent = frame
	addCorner(leftSideLight, 2)

	local rightSideLight = Instance.new("Frame")
	rightSideLight.Name = "RightSideLight"
	rightSideLight.Size = UDim2.new(0, 3, 1, -24)
	rightSideLight.Position = UDim2.new(1, -3, 0, 12)
	rightSideLight.BackgroundColor3 = DefaultTheme.Accent
	rightSideLight.BackgroundTransparency = 0.65
	rightSideLight.BorderSizePixel = 0
	rightSideLight.Visible = sideLightsEnabled
	rightSideLight.ZIndex = 7
	rightSideLight.Parent = frame
	addCorner(rightSideLight, 2)

	-- Header Bar (42px)
	local headerBar = Instance.new("Frame")
	headerBar.Name = "Header"
	headerBar.Size = UDim2.new(1, 0, 0, headerHeight)
	headerBar.BackgroundColor3 = DefaultTheme.HeaderBg
	headerBar.BorderSizePixel = 0
	headerBar.Active = true
	headerBar.ZIndex = 4
	headerBar.Parent = frame
	addCorner(headerBar, 12)

	local headerFix = Instance.new("Frame")
	headerFix.Size = UDim2.new(1, 0, 0, 12)
	headerFix.Position = UDim2.new(0, 0, 1, -12)
	headerFix.BackgroundColor3 = DefaultTheme.HeaderBg
	headerFix.BorderSizePixel = 0
	headerFix.ZIndex = 4
	headerFix.Parent = headerBar

	local accentBar = Instance.new("Frame")
	accentBar.Size = UDim2.fromOffset(4, 18)
	accentBar.Position = UDim2.fromOffset(12, 12)
	accentBar.BackgroundColor3 = DefaultTheme.Accent
	accentBar.BorderSizePixel = 0
	accentBar.ZIndex = 5
	accentBar.Parent = headerBar
	addCorner(accentBar, 2)

	local titleLabel = Instance.new("TextLabel")
	titleLabel.Size = UDim2.new(1, -125, 0, 18)
	titleLabel.Position = UDim2.fromOffset(24, 5)
	titleLabel.BackgroundTransparency = 1
	titleLabel.Text = titleText
	titleLabel.TextColor3 = DefaultTheme.TextMain
	titleLabel.TextXAlignment = Enum.TextXAlignment.Left
	titleLabel.Font = Enum.Font.GothamBold
	titleLabel.TextSize = 13
	titleLabel.ZIndex = 5
	titleLabel.Parent = headerBar

	local statusLabel = Instance.new("TextLabel")
	statusLabel.Size = UDim2.new(1, -125, 0, 12)
	statusLabel.Position = UDim2.fromOffset(24, 24)
	statusLabel.BackgroundTransparency = 1
	statusLabel.Text = initialState and activeSubtitle or idleSubtitle
	statusLabel.TextColor3 = DefaultTheme.TextMuted
	statusLabel.TextXAlignment = Enum.TextXAlignment.Left
	statusLabel.Font = Enum.Font.Gotham
	statusLabel.TextSize = 10
	statusLabel.ZIndex = 5
	statusLabel.Parent = headerBar

	-- Badge Live di Header
	local liveBadge = Instance.new("Frame")
	liveBadge.Name = "LiveBadge"
	liveBadge.Size = UDim2.fromOffset(42, 18)
	liveBadge.Position = UDim2.new(1, -83, 0.5, -9)
	liveBadge.BackgroundColor3 = initialState and DefaultTheme.OnBg or DefaultTheme.RowBg
	liveBadge.BorderSizePixel = 0
	liveBadge.ZIndex = 6
	liveBadge.Parent = headerBar
	addCorner(liveBadge, 6)
	local liveBadgeStroke = addStroke(liveBadge, initialState and DefaultTheme.OnStroke or DefaultTheme.Stroke, 1)

	local liveDot = Instance.new("Frame")
	liveDot.Size = UDim2.fromOffset(6, 6)
	liveDot.Position = UDim2.fromOffset(6, 6)
	liveDot.BackgroundColor3 = initialState and Color3.fromRGB(160, 255, 200) or DefaultTheme.TextMuted
	liveDot.BorderSizePixel = 0
	liveDot.ZIndex = 7
	liveDot.Parent = liveBadge
	addCorner(liveDot, 3)

	local liveBadgeText = Instance.new("TextLabel")
	liveBadgeText.Size = UDim2.new(1, -15, 1, 0)
	liveBadgeText.Position = UDim2.fromOffset(14, 0)
	liveBadgeText.BackgroundTransparency = 1
	liveBadgeText.Text = initialState and "LIVE" or "IDLE"
	liveBadgeText.TextColor3 = DefaultTheme.TextMain
	liveBadgeText.TextXAlignment = Enum.TextXAlignment.Left
	liveBadgeText.Font = Enum.Font.GothamBold
	liveBadgeText.TextSize = 8
	liveBadgeText.ZIndex = 7
	liveBadgeText.Parent = liveBadge

	local minimizeBtn = Instance.new("TextButton")
	minimizeBtn.Size = UDim2.fromOffset(26, 26)
	minimizeBtn.Position = UDim2.new(1, -35, 0.5, -13)
	minimizeBtn.BackgroundColor3 = DefaultTheme.RowBg
	minimizeBtn.Text = "-"
	minimizeBtn.TextColor3 = DefaultTheme.TextMain
	minimizeBtn.Font = Enum.Font.GothamBold
	minimizeBtn.TextSize = 16
	minimizeBtn.AutoButtonColor = true
	minimizeBtn.ZIndex = 6
	minimizeBtn.Parent = headerBar
	addCorner(minimizeBtn, 7)
	addStroke(minimizeBtn, DefaultTheme.Stroke, 1)

	local content = Instance.new("Frame")
	content.Name = "Content"
	content.Size = UDim2.new(1, 0, 1, -headerHeight)
	content.Position = UDim2.fromOffset(0, headerHeight)
	content.BackgroundTransparency = 1
	content.ClipsDescendants = true
	content.ZIndex = 3
	content.Parent = frame

	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, contentPadTop)
	padding.PaddingBottom = UDim.new(0, contentPadBottom)
	padding.PaddingLeft = UDim.new(0, 10)
	padding.PaddingRight = UDim.new(0, 10)
	padding.Parent = content

	-- Bar Live Stats (FPS, Ping, Uptime) di atas TabBar
	local liveStatsBar = Instance.new("Frame")
	liveStatsBar.Name = "LiveStatsBar"
	liveStatsBar.Size = UDim2.new(1, 0, 0, liveBarHeight)
	liveStatsBar.Position = UDim2.new()
	liveStatsBar.BackgroundColor3 = DefaultTheme.RowBg
	liveStatsBar.BorderSizePixel = 0
	liveStatsBar.Visible = showLiveStats
	liveStatsBar.ZIndex = 4
	liveStatsBar.Parent = content
	addCorner(liveStatsBar, 6)
	addStroke(liveStatsBar, DefaultTheme.Stroke, 1)

	local liveStatsLabel = Instance.new("TextLabel")
	liveStatsLabel.Size = UDim2.new(1, -14, 1, 0)
	liveStatsLabel.Position = UDim2.fromOffset(7, 0)
	liveStatsLabel.BackgroundTransparency = 1
	liveStatsLabel.Text = "FPS: 60 | Ping: --ms | 00:00"
	liveStatsLabel.TextColor3 = DefaultTheme.TextMuted
	liveStatsLabel.TextXAlignment = Enum.TextXAlignment.Left
	liveStatsLabel.TextTruncate = Enum.TextTruncate.AtEnd
	liveStatsLabel.Font = Enum.Font.GothamSemibold
	liveStatsLabel.TextSize = 9
	liveStatsLabel.ZIndex = 5
	liveStatsLabel.Parent = liveStatsBar

	local tabBar = Instance.new("Frame")
	tabBar.Name = "TabBar"
	tabBar.Size = UDim2.new(1, 0, 0, tabBarHeight)
	tabBar.Position = UDim2.fromOffset(0, getLiveBarSpace())
	tabBar.BackgroundTransparency = 1
	tabBar.ZIndex = 4
	tabBar.Parent = content

	local tabLayout = Instance.new("UIListLayout")
	tabLayout.FillDirection = Enum.FillDirection.Horizontal
	tabLayout.Padding = UDim.new(0, 6)
	tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
	tabLayout.Parent = tabBar

	local function makeTabButton(text, order)
		local b = Instance.new("TextButton")
		b.Name = "Tab_" .. text
		b.Text = text
		b.LayoutOrder = order
		b.Size = UDim2.new(0.5, -3, 1, 0)
		b.BackgroundColor3 = DefaultTheme.RowBg
		b.TextColor3 = DefaultTheme.TextMuted
		b.Font = Enum.Font.GothamBold
		b.TextSize = 11
		b.BorderSizePixel = 0
		b.AutoButtonColor = false
		b.ZIndex = 5
		b.Parent = tabBar
		addCorner(b, 7)
		addStroke(b, DefaultTheme.Stroke, 1)
		return b
	end

	local mainTabBtn = makeTabButton(mainTabName, 1)
	local settingTabBtn = makeTabButton(settingTabName, 2)

	local pageTopOffset = getLiveBarSpace() + tabBarHeight + 6
	local pageOffsetBottom = pageTopOffset + (showProfile and (profileHeight + 4) or 0)

	local mainPage = Instance.new("ScrollingFrame")
	mainPage.Name = "MainPage"
	mainPage.Size = UDim2.new(1, 0, 1, -pageOffsetBottom)
	mainPage.Position = UDim2.fromOffset(0, pageTopOffset)
	mainPage.BackgroundTransparency = 1
	mainPage.BorderSizePixel = 0
	mainPage.ScrollBarThickness = 3
	mainPage.CanvasSize = UDim2.new(0, 0, 0, 0)
	mainPage.AutomaticCanvasSize = Enum.AutomaticSize.Y
	mainPage.ZIndex = 4
	mainPage.Parent = content

	local settingPage = Instance.new("ScrollingFrame")
	settingPage.Name = "SettingPage"
	settingPage.Size = UDim2.new(1, 0, 1, -pageOffsetBottom)
	settingPage.Position = UDim2.fromOffset(0, pageTopOffset)
	settingPage.BackgroundTransparency = 1
	settingPage.BorderSizePixel = 0
	settingPage.ScrollBarThickness = 3
	settingPage.CanvasSize = UDim2.new(0, 0, 0, 0)
	settingPage.AutomaticCanvasSize = Enum.AutomaticSize.Y
	settingPage.Visible = false
	settingPage.ZIndex = 4
	settingPage.Parent = content

	local settingList = Instance.new("UIListLayout")
	settingList.FillDirection = Enum.FillDirection.Vertical
	settingList.Padding = UDim.new(0, 6)
	settingList.SortOrder = Enum.SortOrder.LayoutOrder
	settingList.Parent = settingPage

	-- === ISI TAB 1: AUTO PLAY ROW + GLOW PULSE INDICATOR ===
	local row = Instance.new("Frame")
	row.Name = "AutoPlayRow"
	row.Size = UDim2.new(1, 0, 0, 46)
	row.Position = UDim2.fromOffset(0, 0)
	row.BackgroundColor3 = DefaultTheme.RowBg
	row.BorderSizePixel = 0
	row.ClipsDescendants = true
	row.ZIndex = 4
	row.Parent = mainPage
	addCorner(row, 9)
	local mainRowStroke = addStroke(row, DefaultTheme.Stroke, 1)

	local mainGlowStrip = Instance.new("Frame")
	mainGlowStrip.Name = "MainGlowStrip"
	mainGlowStrip.Size = UDim2.new(0, 4, 1, -10)
	mainGlowStrip.Position = UDim2.fromOffset(4, 5)
	mainGlowStrip.BackgroundColor3 = DefaultTheme.OnStroke
	mainGlowStrip.BackgroundTransparency = initialState and 0.15 or 1
	mainGlowStrip.BorderSizePixel = 0
	mainGlowStrip.ZIndex = 5
	mainGlowStrip.Parent = row
	addCorner(mainGlowStrip, 2)

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -94, 1, 0)
	label.Position = UDim2.fromOffset(14, 0)
	label.BackgroundTransparency = 1
	label.Text = options.ToggleLabel or "Auto Play"
	label.TextColor3 = DefaultTheme.TextMain
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Font = Enum.Font.GothamSemibold
	label.TextSize = 13
	label.ZIndex = 5
	label.Parent = row

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.fromOffset(64, 28)
	btn.Position = UDim2.new(1, -74, 0.5, -14)
	btn.BorderSizePixel = 0
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 11
	btn.AutoButtonColor = true
	btn.ZIndex = 6
	btn.Parent = row
	addCorner(btn, 7)
	local btnStroke = addStroke(btn, initialState and DefaultTheme.OnStroke or DefaultTheme.OffStroke, 1)

	-- === ISI TAB 2: SETTING ===
	local themeCard = Instance.new("Frame")
	themeCard.Name = "ThemeCard"
	themeCard.LayoutOrder = 1
	themeCard.Size = UDim2.new(1, 0, 0, 82)
	themeCard.BackgroundColor3 = DefaultTheme.RowBg
	themeCard.BorderSizePixel = 0
	themeCard.ZIndex = 4
	themeCard.Parent = settingPage
	addCorner(themeCard, 9)
	addStroke(themeCard, DefaultTheme.Stroke, 1)

	local themeTitle = Instance.new("TextLabel")
	themeTitle.Size = UDim2.new(1, -110, 0, 16)
	themeTitle.Position = UDim2.fromOffset(10, 6)
	themeTitle.BackgroundTransparency = 1
	themeTitle.Text = "Color Theme"
	themeTitle.TextColor3 = DefaultTheme.TextMain
	themeTitle.TextXAlignment = Enum.TextXAlignment.Left
	themeTitle.Font = Enum.Font.GothamBold
	themeTitle.TextSize = 12
	themeTitle.ZIndex = 5
	themeTitle.Parent = themeCard

	local activeThemeBadge = Instance.new("TextLabel")
	activeThemeBadge.Size = UDim2.new(1, -110, 0, 14)
	activeThemeBadge.Position = UDim2.fromOffset(10, 21)
	activeThemeBadge.BackgroundTransparency = 1
	activeThemeBadge.Text = "Active: Default (Saved)"
	activeThemeBadge.TextColor3 = DefaultTheme.TextMuted
	activeThemeBadge.TextXAlignment = Enum.TextXAlignment.Left
	activeThemeBadge.Font = Enum.Font.Gotham
	activeThemeBadge.TextSize = 10
	activeThemeBadge.ZIndex = 5
	activeThemeBadge.Parent = themeCard

	local nextThemeBtn = Instance.new("TextButton")
	nextThemeBtn.Name = "NextThemeBtn"
	nextThemeBtn.Size = UDim2.fromOffset(86, 26)
	nextThemeBtn.Position = UDim2.new(1, -96, 0, 8)
	nextThemeBtn.BackgroundColor3 = DefaultTheme.Accent
	nextThemeBtn.Text = "Next Theme"
	nextThemeBtn.TextColor3 = DefaultTheme.TextMain
	nextThemeBtn.Font = Enum.Font.GothamBold
	nextThemeBtn.TextSize = 10
	nextThemeBtn.BorderSizePixel = 0
	nextThemeBtn.AutoButtonColor = true
	nextThemeBtn.ZIndex = 5
	nextThemeBtn.Parent = themeCard
	addCorner(nextThemeBtn, 6)

	local themeChips = Instance.new("Frame")
	themeChips.Name = "ThemeChips"
	themeChips.Size = UDim2.new(1, -16, 0, 38)
	themeChips.Position = UDim2.fromOffset(8, 40)
	themeChips.BackgroundTransparency = 1
	themeChips.ZIndex = 5
	themeChips.Parent = themeCard

	local chipGrid = Instance.new("UIGridLayout")
	chipGrid.CellSize = UDim2.new(0.333, -4, 0, 17)
	chipGrid.CellPadding = UDim2.fromOffset(6, 4)
	chipGrid.FillDirectionMaxCells = 3
	chipGrid.SortOrder = Enum.SortOrder.LayoutOrder
	chipGrid.Parent = themeChips

	local chipButtons = {}
	for idx, tName in ipairs(ThemeOrder) do
		local cBtn = Instance.new("TextButton")
		cBtn.Name = "Chip_" .. tName
		cBtn.LayoutOrder = idx
		cBtn.Text = tName
		cBtn.BackgroundColor3 = DefaultTheme.HeaderBg
		cBtn.TextColor3 = DefaultTheme.TextMain
		cBtn.Font = Enum.Font.GothamSemibold
		cBtn.TextSize = 10
		cBtn.BorderSizePixel = 0
		cBtn.AutoButtonColor = false
		cBtn.ZIndex = 6
		cBtn.Parent = themeChips
		addCorner(cBtn, 5)
		addStroke(cBtn, DefaultTheme.Stroke, 1)
		chipButtons[tName] = cBtn
	end

	local opacityCard = Instance.new("Frame")
	opacityCard.Name = "OpacityCard"
	opacityCard.LayoutOrder = 2
	opacityCard.Size = UDim2.new(1, 0, 0, 38)
	opacityCard.BackgroundColor3 = DefaultTheme.RowBg
	opacityCard.BorderSizePixel = 0
	opacityCard.ZIndex = 4
	opacityCard.Parent = settingPage
	addCorner(opacityCard, 8)
	addStroke(opacityCard, DefaultTheme.Stroke, 1)

	local opacityLabel = Instance.new("TextLabel")
	opacityLabel.Size = UDim2.new(1, -16, 0, 15)
	opacityLabel.Position = UDim2.fromOffset(8, 3)
	opacityLabel.BackgroundTransparency = 1
	opacityLabel.Text = "Transparency: 0%"
	opacityLabel.TextColor3 = DefaultTheme.TextMain
	opacityLabel.TextXAlignment = Enum.TextXAlignment.Left
	opacityLabel.Font = Enum.Font.Gotham
	opacityLabel.TextSize = 10
	opacityLabel.ZIndex = 5
	opacityLabel.Parent = opacityCard

	local opacityTrack = Instance.new("Frame")
	opacityTrack.Size = UDim2.new(1, -16, 0, 5)
	opacityTrack.Position = UDim2.fromOffset(8, 25)
	opacityTrack.BackgroundColor3 = DefaultTheme.Stroke
	opacityTrack.BorderSizePixel = 0
	opacityTrack.ZIndex = 5
	opacityTrack.Parent = opacityCard
	addCorner(opacityTrack, 3)

	local opacityFill = Instance.new("Frame")
	opacityFill.Size = UDim2.fromScale(0, 1)
	opacityFill.BackgroundColor3 = DefaultTheme.Accent
	opacityFill.BorderSizePixel = 0
	opacityFill.ZIndex = 6
	opacityFill.Parent = opacityTrack
	addCorner(opacityFill, 3)

	local miscCard = Instance.new("Frame")
	miscCard.Name = "MiscCard"
	miscCard.LayoutOrder = 3
	miscCard.Size = UDim2.new(1, 0, 0, 38)
	miscCard.BackgroundColor3 = DefaultTheme.RowBg
	miscCard.BorderSizePixel = 0
	miscCard.ZIndex = 4
	miscCard.Parent = settingPage
	addCorner(miscCard, 8)
	addStroke(miscCard, DefaultTheme.Stroke, 1)

	local toastToggleBtn = Instance.new("TextButton")
	toastToggleBtn.Name = "ToastToggleBtn"
	toastToggleBtn.Size = UDim2.new(0.5, -11, 0, 24)
	toastToggleBtn.Position = UDim2.fromOffset(8, 7)
	toastToggleBtn.BackgroundColor3 = DefaultTheme.HeaderBg
	toastToggleBtn.Text = "Toast: " .. (showToast and "ON" or "OFF")
	toastToggleBtn.TextColor3 = DefaultTheme.TextMain
	toastToggleBtn.Font = Enum.Font.GothamBold
	toastToggleBtn.TextSize = 10
	toastToggleBtn.BorderSizePixel = 0
	toastToggleBtn.ZIndex = 5
	toastToggleBtn.Parent = miscCard
	addCorner(toastToggleBtn, 6)
	addStroke(toastToggleBtn, DefaultTheme.Stroke, 1)

	local floatBtnRef = nil
	local floatToggleBtn = Instance.new("TextButton")
	floatToggleBtn.Name = "FloatToggleBtn"
	floatToggleBtn.Size = UDim2.new(0.5, -11, 0, 24)
	floatToggleBtn.Position = UDim2.new(0.5, 3, 0, 7)
	floatToggleBtn.BackgroundColor3 = DefaultTheme.HeaderBg
	floatToggleBtn.Text = "Float Btn: " .. (showFloatingButton and "ON" or "OFF")
	floatToggleBtn.TextColor3 = DefaultTheme.TextMain
	floatToggleBtn.Font = Enum.Font.GothamBold
	floatToggleBtn.TextSize = 10
	floatToggleBtn.BorderSizePixel = 0
	floatToggleBtn.ZIndex = 5
	floatToggleBtn.Parent = miscCard
	addCorner(floatToggleBtn, 6)
	addStroke(floatToggleBtn, DefaultTheme.Stroke, 1)

	local extraSettingCard = Instance.new("Frame")
	extraSettingCard.Name = "ExtraSettingCard"
	extraSettingCard.LayoutOrder = 4
	extraSettingCard.Size = UDim2.new(1, 0, 0, 32)
	extraSettingCard.BackgroundColor3 = DefaultTheme.RowBg
	extraSettingCard.BorderSizePixel = 0
	extraSettingCard.ZIndex = 4
	extraSettingCard.Parent = settingPage
	addCorner(extraSettingCard, 8)
	addStroke(extraSettingCard, DefaultTheme.Stroke, 1)

	local sideLightToggleBtn = Instance.new("TextButton")
	sideLightToggleBtn.Name = "SideLightToggleBtn"
	sideLightToggleBtn.Size = UDim2.new(0.5, -11, 0, 22)
	sideLightToggleBtn.Position = UDim2.fromOffset(8, 5)
	sideLightToggleBtn.BackgroundColor3 = DefaultTheme.HeaderBg
	sideLightToggleBtn.Text = "Side Light: " .. (sideLightsEnabled and "ON" or "OFF")
	sideLightToggleBtn.TextColor3 = DefaultTheme.TextMain
	sideLightToggleBtn.Font = Enum.Font.GothamBold
	sideLightToggleBtn.TextSize = 10
	sideLightToggleBtn.BorderSizePixel = 0
	sideLightToggleBtn.ZIndex = 5
	sideLightToggleBtn.Parent = extraSettingCard
	addCorner(sideLightToggleBtn, 6)
	addStroke(sideLightToggleBtn, DefaultTheme.Stroke, 1)

	local resetSizeBtn = Instance.new("TextButton")
	resetSizeBtn.Name = "ResetSizeBtn"
	resetSizeBtn.Size = UDim2.new(0.5, -11, 0, 22)
	resetSizeBtn.Position = UDim2.new(0.5, 3, 0, 5)
	resetSizeBtn.BackgroundColor3 = DefaultTheme.HeaderBg
	resetSizeBtn.Text = "Reset Size"
	resetSizeBtn.TextColor3 = DefaultTheme.TextMain
	resetSizeBtn.Font = Enum.Font.GothamBold
	resetSizeBtn.TextSize = 10
	resetSizeBtn.BorderSizePixel = 0
	resetSizeBtn.ZIndex = 5
	resetSizeBtn.Parent = extraSettingCard
	addCorner(resetSizeBtn, 6)
	addStroke(resetSizeBtn, DefaultTheme.Stroke, 1)

	local statsSettingCard = Instance.new("Frame")
	statsSettingCard.Name = "StatsSettingCard"
	statsSettingCard.LayoutOrder = 5
	statsSettingCard.Size = UDim2.new(1, 0, 0, 32)
	statsSettingCard.BackgroundColor3 = DefaultTheme.RowBg
	statsSettingCard.BorderSizePixel = 0
	statsSettingCard.ZIndex = 4
	statsSettingCard.Parent = settingPage
	addCorner(statsSettingCard, 8)
	addStroke(statsSettingCard, DefaultTheme.Stroke, 1)

	local liveStatsToggleBtn = Instance.new("TextButton")
	liveStatsToggleBtn.Name = "LiveStatsToggleBtn"
	liveStatsToggleBtn.Size = UDim2.new(1, -16, 0, 22)
	liveStatsToggleBtn.Position = UDim2.fromOffset(8, 5)
	liveStatsToggleBtn.BackgroundColor3 = DefaultTheme.HeaderBg
	liveStatsToggleBtn.Text = "Live Stats (FPS/Ping): " .. (showLiveStats and "ON" or "OFF")
	liveStatsToggleBtn.TextColor3 = DefaultTheme.TextMain
	liveStatsToggleBtn.Font = Enum.Font.GothamBold
	liveStatsToggleBtn.TextSize = 10
	liveStatsToggleBtn.BorderSizePixel = 0
	liveStatsToggleBtn.ZIndex = 5
	liveStatsToggleBtn.Parent = statsSettingCard
	addCorner(liveStatsToggleBtn, 6)
	addStroke(liveStatsToggleBtn, DefaultTheme.Stroke, 1)

	-- === KARTU PROFIL USER ===
	local profileCard, avatarImg, avatarStroke
	if showProfile then
		profileCard = Instance.new("Frame")
		profileCard.Name = "UserProfile"
		profileCard.Size = UDim2.new(1, 0, 0, 40)
		profileCard.Position = UDim2.new(0, 0, 1, -40)
		profileCard.BackgroundColor3 = DefaultTheme.RowBg
		profileCard.BorderSizePixel = 0
		profileCard.ZIndex = 4
		profileCard.Parent = content
		addCorner(profileCard, 8)
		addStroke(profileCard, DefaultTheme.Stroke, 1)

		avatarImg = Instance.new("ImageLabel")
		avatarImg.Name = "AvatarImage"
		avatarImg.Size = UDim2.fromOffset(28, 28)
		avatarImg.Position = UDim2.fromOffset(6, 6)
		avatarImg.BackgroundColor3 = DefaultTheme.HeaderBg
		avatarImg.BorderSizePixel = 0
		avatarImg.Image = ("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150"):format(player.UserId)
		avatarImg.ZIndex = 5
		avatarImg.Parent = profileCard
		addCorner(avatarImg, 14)
		avatarStroke = addStroke(avatarImg, DefaultTheme.Accent, 1.2)

		local dispName = Instance.new("TextLabel")
		dispName.Name = "DisplayNameLabel"
		dispName.Size = UDim2.new(1, -42, 0, 15)
		dispName.Position = UDim2.fromOffset(40, 5)
		dispName.BackgroundTransparency = 1
		dispName.Text = player.DisplayName
		dispName.TextColor3 = DefaultTheme.TextMain
		dispName.TextXAlignment = Enum.TextXAlignment.Left
		dispName.TextTruncate = Enum.TextTruncate.AtEnd
		dispName.Font = Enum.Font.GothamBold
		dispName.TextSize = 11
		dispName.ZIndex = 5
		dispName.Parent = profileCard

		local idLabel = Instance.new("TextLabel")
		idLabel.Name = "UserIdLabel"
		idLabel.Size = UDim2.new(1, -42, 0, 13)
		idLabel.Position = UDim2.fromOffset(40, 21)
		idLabel.BackgroundTransparency = 1
		idLabel.Text = ("ID: %d (@%s)"):format(player.UserId, player.Name)
		idLabel.TextColor3 = DefaultTheme.TextMuted
		idLabel.TextXAlignment = Enum.TextXAlignment.Left
		idLabel.TextTruncate = Enum.TextTruncate.AtEnd
		idLabel.Font = Enum.Font.Gotham
		idLabel.TextSize = 10
		idLabel.ZIndex = 5
		idLabel.Parent = profileCard
	end

	-- === HANDLE RESIZE DI SISI KANAN, ATAS, DAN BAWAH ===
	local function makeResizeHandle(name, size, pos)
		local h = Instance.new("TextButton")
		h.Name = name
		h.Text = ""
		h.AutoButtonColor = false
		h.Size = size
		h.Position = pos
		h.BackgroundColor3 = DefaultTheme.Accent
		h.BackgroundTransparency = 1
		h.BorderSizePixel = 0
		h.ZIndex = 2
		h.Parent = frame

		h.MouseEnter:Connect(function()
			if not isMinimized then
				tween(h, { BackgroundTransparency = 0.55 }, 0.12)
			end
		end)
		h.MouseLeave:Connect(function()
			tween(h, { BackgroundTransparency = 1 }, 0.12)
		end)
		return h
	end

	local rightHandle = makeResizeHandle("ResizeRight", UDim2.new(0, 6, 1, -headerHeight - 10), UDim2.new(1, -6, 0, headerHeight + 4))
	local topHandle = makeResizeHandle("ResizeTop", UDim2.new(1, -50, 0, 4), UDim2.new(0, 10, 0, 0))
	local bottomHandle = makeResizeHandle("ResizeBottom", UDim2.new(1, -24, 0, 6), UDim2.new(0, 12, 1, -6))

	local minimizeToken = 0

	local function applySideLightsVisibility()
		local active = sideLightsEnabled and (not isMinimized)
		borderLightGrad.Enabled = active
		panelStroke.Enabled = not isMinimized
		leftSideLight.Visible = active
		rightSideLight.Visible = active
		sideLightToggleBtn.Text = "Side Light: " .. (sideLightsEnabled and "ON" or "OFF")
	end

	local function applyMinimizeState(instant)
		minimizeToken += 1
		local myToken = minimizeToken
		minimizeBtn.Text = isMinimized and "+" or "-"

		if isMinimized then
			content.Visible = false
			headerFix.Visible = false
			rightHandle.Visible = false
			topHandle.Visible = false
			bottomHandle.Visible = false
			panelStroke.Enabled = false
			for _, sh in ipairs(shadows) do
				sh.Visible = false
			end
			applySideLightsVisibility()

			if instant then
				root.Size = UDim2.fromOffset(panelWidth, baseMinHeight)
				frame.Size = UDim2.fromOffset(panelWidth, baseMinHeight)
				clampRootToViewport()
			else
				frame.Size = UDim2.fromOffset(panelWidth, baseMinHeight)
				local t = tween(root, { Size = UDim2.fromOffset(panelWidth, baseMinHeight) }, 0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
				t.Completed:Connect(function()
					if minimizeToken == myToken and isMinimized then
						clampRootToViewport()
					end
				end)
			end
		else
			if autoFitHeight and not manualResizeActive then
				currentExpandedHeight = computeFittedHeight()
			end
			frame.Size = UDim2.fromScale(1, 1)
			if instant then
				root.Size = UDim2.fromOffset(panelWidth, currentExpandedHeight)
				content.Visible = true
				headerFix.Visible = true
				rightHandle.Visible = true
				topHandle.Visible = true
				bottomHandle.Visible = true
				for _, sh in ipairs(shadows) do
					sh.Visible = true
				end
				applySideLightsVisibility()
				clampRootToViewport()
			else
				local t = tween(root, { Size = UDim2.fromOffset(panelWidth, currentExpandedHeight) }, 0.24, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
				t.Completed:Connect(function()
					if minimizeToken == myToken and not isMinimized then
						content.Visible = true
						headerFix.Visible = true
						rightHandle.Visible = true
						topHandle.Visible = true
						bottomHandle.Visible = true
						for _, sh in ipairs(shadows) do
							sh.Visible = true
						end
						applySideLightsVisibility()
						clampRootToViewport()
					end
				end)
			end
		end
	end

	local function syncPanelHeight(forceFit)
		if isMinimized then
			applyMinimizeState(true)
			return
		end
		if autoFitHeight and (forceFit or not manualResizeActive) then
			currentExpandedHeight = computeFittedHeight()
		end
		root.Size = UDim2.fromOffset(panelWidth, currentExpandedHeight)
		frame.Size = UDim2.fromScale(1, 1)
		clampRootToViewport()
	end

	local function applyLiveStatsVisibility()
		liveStatsBar.Visible = showLiveStats
		liveStatsToggleBtn.Text = "Live Stats (FPS/Ping): " .. (showLiveStats and "ON" or "OFF")
		local topOff = getLiveBarSpace() + tabBarHeight + 6
		local botOff = topOff + (showProfile and (profileHeight + 4) or 0)
		tabBar.Position = UDim2.fromOffset(0, getLiveBarSpace())
		mainPage.Position = UDim2.fromOffset(0, topOff)
		mainPage.Size = UDim2.new(1, 0, 1, -botOff)
		settingPage.Position = UDim2.fromOffset(0, topOff)
		settingPage.Size = UDim2.new(1, 0, 1, -botOff)
		if not isMinimized and autoFitHeight and not manualResizeActive then
			syncPanelHeight(true)
		end
	end

	minimizeBtn.MouseButton1Click:Connect(function()
		bounceButton(minimizeBtn, 0.86)
		isMinimized = not isMinimized
		applyMinimizeState(false)
	end)

	local function spawnRipple(targetRow, xPos)
		local scaleVal = uiScale.Scale > 0 and uiScale.Scale or 1
		local localX = xPos and ((xPos - targetRow.AbsolutePosition.X) / scaleVal) or (targetRow.AbsoluteSize.X * 0.8)
		local localY = targetRow.AbsoluteSize.Y * 0.5
		local ripple = Instance.new("Frame")
		ripple.AnchorPoint = Vector2.new(0.5, 0.5)
		ripple.Position = UDim2.fromOffset(localX, localY)
		ripple.Size = UDim2.fromOffset(0, 0)
		ripple.BackgroundColor3 = accentBar.BackgroundColor3
		ripple.BackgroundTransparency = 0.55
		ripple.BorderSizePixel = 0
		ripple.ZIndex = 3
		ripple.Parent = targetRow
		addCorner(ripple, 200)

		local rTween = tween(ripple, {
			Size = UDim2.fromOffset(320, 320),
			BackgroundTransparency = 1,
		}, 0.42)
		rTween.Completed:Connect(function()
			if ripple.Parent then
				ripple:Destroy()
			end
		end)
	end

	local activeToast = nil
	local function notify(msg)
		if not showToast or not gui.Parent then return end
		if activeToast and activeToast.Parent then
			activeToast:Destroy()
		end
		local toast = Instance.new("Frame")
		toast.Name = "Toast"
		toast.Size = UDim2.fromOffset(220, 38)
		toast.Position = UDim2.new(1, 20, 1, -56)
		toast.BackgroundColor3 = frame.BackgroundColor3
		toast.BorderSizePixel = 0
		toast.Parent = gui
		activeToast = toast
		addCorner(toast, 8)
		addStroke(toast, accentBar.BackgroundColor3, 1)

		local tLabel = Instance.new("TextLabel")
		tLabel.Size = UDim2.new(1, -18, 1, 0)
		tLabel.Position = UDim2.fromOffset(10, 0)
		tLabel.BackgroundTransparency = 1
		tLabel.Text = tostring(msg)
		tLabel.TextColor3 = DefaultTheme.TextMain
		tLabel.TextXAlignment = Enum.TextXAlignment.Left
		tLabel.TextTruncate = Enum.TextTruncate.AtEnd
		tLabel.Font = Enum.Font.Gotham
		tLabel.TextSize = 12
		tLabel.Parent = toast

		tween(toast, { Position = UDim2.new(1, -234, 1, -56) }, 0.2)
		task.delay(1.8, function()
			if not toast.Parent then return end
			local outTween = tween(toast, { Position = UDim2.new(1, 20, 1, -56) }, 0.2)
			outTween.Completed:Connect(function()
				if toast.Parent then
					toast:Destroy()
				end
			end)
		end)
	end

	local state = initialState
	local customStatus = nil
	local currentThemeName = "Default"
	local currentAccentColor = DefaultTheme.Accent
	local currentStrokeColor = DefaultTheme.Stroke
	local currentTransparencyPercent = 0
	local sliderFills = {}
	local sliderRows = {}
	local extraToggleRows = {}
	local extraToggleStates = {}
	local activeGlowStrips = { mainGlowStrip }
	local extraActionRows = {}
	local extraActionButtons = {}
	local extraLabels = {}
	local TAP_SLOP = 8

	local function refreshSideLightColors()
		borderLightGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, currentAccentColor),
			ColorSequenceKeypoint.new(0.35, currentStrokeColor),
			ColorSequenceKeypoint.new(0.7, currentAccentColor),
			ColorSequenceKeypoint.new(1, currentStrokeColor),
		})
		leftSideLight.BackgroundColor3 = currentAccentColor
		rightSideLight.BackgroundColor3 = currentAccentColor
	end

	local function bindSafeTap(targetFrame, actionBtn, onTap)
		local lastClock = 0
		local function fire(xPos)
			local now = os.clock()
			if now - lastClock < 0.14 then return end
			lastClock = now
			onTap(xPos)
		end

		if actionBtn then
			actionBtn.MouseButton1Click:Connect(function()
				fire(nil)
			end)
		end

		local pressInput = nil
		local pressStart = nil
		local movedTooFar = false

		targetFrame.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				pressInput = input
				pressStart = input.Position
				movedTooFar = false
			end
		end)

		targetFrame.InputChanged:Connect(function(input)
			if pressInput and input == pressInput and pressStart then
				if (input.Position - pressStart).Magnitude > TAP_SLOP then
					movedTooFar = true
				end
			end
		end)

		targetFrame.InputEnded:Connect(function(input)
			if pressInput and input == pressInput then
				local wasTap = not movedTooFar
				local endPos = input.Position
				pressInput = nil
				pressStart = nil
				movedTooFar = false
				if wasTap then
					fire(endPos.X)
				end
			end
		end)
	end

	local function saveSettingsNow()
		if not saveThemeEnabled then return end
		persistSavedSettings(saveKey, {
			Theme = currentThemeName,
			Transparency = currentTransparencyPercent,
			ShowToast = showToast,
			ShowFloatingButton = showFloatingButton,
			SideLights = sideLightsEnabled,
			ShowLiveStats = showLiveStats,
			PosXScale = savePositionEnabled and root.Position.X.Scale or nil,
			PosXOffset = savePositionEnabled and root.Position.X.Offset or nil,
			PosYScale = savePositionEnabled and root.Position.Y.Scale or nil,
			PosYOffset = savePositionEnabled and root.Position.Y.Offset or nil,
		})
	end

	local function refreshTabVisual()
		local onMain = activeTabIndex == 1
		mainPage.Visible = onMain
		settingPage.Visible = not onMain

		mainTabBtn.BackgroundColor3 = onMain and accentBar.BackgroundColor3 or frame.BackgroundColor3
		mainTabBtn.TextColor3 = onMain and DefaultTheme.TextMain or DefaultTheme.TextMuted

		settingTabBtn.BackgroundColor3 = (not onMain) and accentBar.BackgroundColor3 or frame.BackgroundColor3
		settingTabBtn.TextColor3 = (not onMain) and DefaultTheme.TextMain or DefaultTheme.TextMuted

		syncPanelHeight(false)
	end

	local function refreshChipVisual()
		for tName, cBtn in pairs(chipButtons) do
			local selected = (tName == currentThemeName)
			cBtn.BackgroundColor3 = selected and accentBar.BackgroundColor3 or (ColorThemes[currentThemeName] and ColorThemes[currentThemeName].RowBg or DefaultTheme.RowBg)
			cBtn.TextColor3 = selected and DefaultTheme.TextMain or DefaultTheme.TextMuted
		end
		activeThemeBadge.Text = "Active: " .. currentThemeName .. (saveThemeEnabled and " (Saved)" or "")
	end

	local function refreshVisual()
		btn.Text = state and "ON" or "OFF"
		btn.BackgroundColor3 = state and DefaultTheme.OnBg or DefaultTheme.OffBg
		btnStroke.Color = state and DefaultTheme.OnStroke or DefaultTheme.OffStroke
		mainRowStroke.Color = state and DefaultTheme.OnStroke or DefaultTheme.Stroke
		mainGlowStrip.BackgroundTransparency = state and 0.15 or 1
		statusLabel.Text = customStatus or (state and activeSubtitle or idleSubtitle)

		liveBadge.BackgroundColor3 = state and DefaultTheme.OnBg or frame.BackgroundColor3
		liveBadgeStroke.Color = state and DefaultTheme.OnStroke or DefaultTheme.Stroke
		liveDot.BackgroundColor3 = state and Color3.fromRGB(160, 255, 200) or DefaultTheme.TextMuted
		liveBadgeText.Text = state and "LIVE" or "IDLE"
	end

	refreshVisual()
	refreshTabVisual()
	refreshChipVisual()
	applySideLightsVisibility()
	applyLiveStatsVisibility()

	local targetScale = uiScale.Scale
	uiScale.Scale = targetScale * 0.75
	tween(uiScale, { Scale = targetScale }, 0.3, Enum.EasingStyle.Back)

	local sliderValues = {}

	local controller = {
		ScreenGui = gui,
		MainPanel = frame,
		RootPanel = root,
		MainPage = mainPage,
		SettingPage = settingPage,
		ThemePage = settingPage,
		ProfileCard = profileCard,
		Themes = ThemeOrder,
	}

	function controller:SelectTab(index)
		activeTabIndex = (index == 2) and 2 or 1
		refreshTabVisual()
	end

	function controller:GetState()
		return state
	end

	function controller:SetState(newState, fireCallback)
		state = newState == true
		refreshVisual()
		if fireCallback and type(onToggleCallback) == "function" then
			task.spawn(safeCall, onToggleCallback, state)
		end
	end

	function controller:SetStatus(text)
		customStatus = text
		refreshVisual()
	end

	function controller:Notify(text)
		notify(text)
	end

	function controller:SetSideLights(enabled, shouldSave)
		sideLightsEnabled = enabled == true
		applySideLightsVisibility()
		if shouldSave ~= false then
			saveSettingsNow()
		end
	end

	function controller:SetLiveStats(enabled, shouldSave)
		showLiveStats = enabled == true
		applyLiveStatsVisibility()
		if shouldSave ~= false then
			saveSettingsNow()
		end
	end

	function controller:SetSize(width, height, isManual)
		panelWidth = math.clamp(tonumber(width) or panelWidth, minWidth, maxWidth)
		if height then
			currentExpandedHeight = math.clamp(tonumber(height) or currentExpandedHeight, minExpandedHeight, maxExpandedHeight)
			if isManual then
				manualResizeActive = true
			end
		end
		root.Size = UDim2.fromOffset(panelWidth, isMinimized and baseMinHeight or currentExpandedHeight)
		clampRootToViewport()
	end

	function controller:FitToContent()
		manualResizeActive = false
		syncPanelHeight(true)
	end

	function controller:SetTheme(themeNameOrTable, shouldSave)
		local themeData = type(themeNameOrTable) == "table" and themeNameOrTable or ColorThemes[themeNameOrTable]
		if not themeData then return false end
		if type(themeNameOrTable) == "string" then
			currentThemeName = themeNameOrTable
		end
		if themeData.Accent then
			currentAccentColor = themeData.Accent
			accentBar.BackgroundColor3 = themeData.Accent
			nextThemeBtn.BackgroundColor3 = themeData.Accent
			opacityFill.BackgroundColor3 = themeData.Accent
			rightHandle.BackgroundColor3 = themeData.Accent
			topHandle.BackgroundColor3 = themeData.Accent
			bottomHandle.BackgroundColor3 = themeData.Accent
			if avatarStroke then avatarStroke.Color = themeData.Accent end
			if floatBtnRef then
				local fStroke = floatBtnRef:FindFirstChildOfClass("UIStroke")
				if fStroke then fStroke.Color = themeData.Accent end
			end
			for _, fill in ipairs(sliderFills) do
				fill.BackgroundColor3 = themeData.Accent
			end
			for _, aBtn in ipairs(extraActionButtons) do
				aBtn.BackgroundColor3 = themeData.Accent
			end
		end
		if themeData.PanelBg then
			frame.BackgroundColor3 = themeData.PanelBg
			if floatBtnRef then floatBtnRef.BackgroundColor3 = themeData.PanelBg end
		end
		if themeData.HeaderBg then
			headerBar.BackgroundColor3 = themeData.HeaderBg
			headerFix.BackgroundColor3 = themeData.HeaderBg
		end
		if themeData.RowBg then
			row.BackgroundColor3 = themeData.RowBg
			themeCard.BackgroundColor3 = themeData.RowBg
			opacityCard.BackgroundColor3 = themeData.RowBg
			miscCard.BackgroundColor3 = themeData.RowBg
			extraSettingCard.BackgroundColor3 = themeData.RowBg
			statsSettingCard.BackgroundColor3 = themeData.RowBg
			liveStatsBar.BackgroundColor3 = themeData.RowBg
			minimizeBtn.BackgroundColor3 = themeData.RowBg
			if profileCard then profileCard.BackgroundColor3 = themeData.RowBg end
			for _, sRow in ipairs(sliderRows) do
				sRow.BackgroundColor3 = themeData.RowBg
			end
			for _, tRow in ipairs(extraToggleRows) do
				tRow.BackgroundColor3 = themeData.RowBg
			end
			for _, aRow in ipairs(extraActionRows) do
				aRow.BackgroundColor3 = themeData.RowBg
			end
			for _, lRow in ipairs(extraLabels) do
				lRow.BackgroundColor3 = themeData.RowBg
			end
		end
		if themeData.Stroke then
			currentStrokeColor = themeData.Stroke
			panelStroke.Color = themeData.Stroke
			if profileCard then
				local pStroke = profileCard:FindFirstChildOfClass("UIStroke")
				if pStroke then pStroke.Color = themeData.Stroke end
			end
		end
		refreshSideLightColors()
		refreshVisual()
		refreshTabVisual()
		refreshChipVisual()
		if shouldSave ~= false then
			saveSettingsNow()
		end
		return true
	end

	function controller:GetTheme()
		return currentThemeName
	end

	function controller:NextTheme()
		local idx = table.find(ThemeOrder, currentThemeName) or 1
		local nextName = ThemeOrder[(idx % #ThemeOrder) + 1]
		self:SetTheme(nextName, true)
		return nextName
	end

	function controller:SetTransparency(percent, shouldSave)
		local pct = math.clamp(tonumber(percent) or 0, 0, 90)
		currentTransparencyPercent = pct
		local p = pct / 100
		opacityFill.Size = UDim2.fromScale(p / 0.9, 1)
		opacityLabel.Text = ("Transparency: %d%%"):format(math.floor(pct + 0.5))

		frame.BackgroundTransparency = p
		headerBar.BackgroundTransparency = p
		headerFix.BackgroundTransparency = p
		row.BackgroundTransparency = math.max(p, row.BackgroundTransparency)
		themeCard.BackgroundTransparency = math.max(p, themeCard.BackgroundTransparency)
		opacityCard.BackgroundTransparency = math.max(p, opacityCard.BackgroundTransparency)
		miscCard.BackgroundTransparency = math.max(p, miscCard.BackgroundTransparency)
		extraSettingCard.BackgroundTransparency = math.max(p, extraSettingCard.BackgroundTransparency)
		statsSettingCard.BackgroundTransparency = math.max(p, statsSettingCard.BackgroundTransparency)
		liveStatsBar.BackgroundTransparency = math.max(p, liveStatsBar.BackgroundTransparency)
		if profileCard then
			profileCard.BackgroundTransparency = math.max(p, profileCard.BackgroundTransparency)
		end
		for _, tRow in ipairs(extraToggleRows) do
			tRow.BackgroundTransparency = math.max(p, tRow.BackgroundTransparency)
		end
		for _, aRow in ipairs(extraActionRows) do
			aRow.BackgroundTransparency = math.max(p, aRow.BackgroundTransparency)
		end
		for _, lRow in ipairs(extraLabels) do
			lRow.BackgroundTransparency = math.max(p, lRow.BackgroundTransparency)
		end
		for idx, sh in ipairs(shadows) do
			sh.BackgroundTransparency = math.clamp(0.3 + (idx - 1) * 0.16 + p * 0.5, 0, 1)
		end
		if shouldSave ~= false then
			saveSettingsNow()
		end
	end

	function controller:AddToggle(toggleOpts)
		toggleOpts = toggleOpts or {}
		local id = toggleOpts.Id or ("Toggle_" .. tostring(os.clock()))
		local text = toggleOpts.Label or "Feature"
		local onText = toggleOpts.OnText or "ON"
		local offText = toggleOpts.OffText or "OFF"
		local currentToggleState = toggleOpts.Default == true
		local onChanged = toggleOpts.OnChange
		local targetParent = toggleOpts.Tab == "Setting" and settingPage or mainPage

		local yPos = mainContentHeight + 6
		local rowHeight = 42

		local tRow = Instance.new("Frame")
		tRow.Name = "Toggle_" .. id
		tRow.Size = UDim2.new(1, 0, 0, rowHeight)
		tRow.Position = UDim2.fromOffset(0, yPos)
		tRow.BackgroundColor3 = row.BackgroundColor3
		tRow.BorderSizePixel = 0
		tRow.ClipsDescendants = true
		tRow.ZIndex = 4
		tRow.Parent = targetParent
		addCorner(tRow, 9)
		local tRowStroke = addStroke(tRow, DefaultTheme.Stroke, 1)
		table.insert(extraToggleRows, tRow)

		local tGlow = Instance.new("Frame")
		tGlow.Size = UDim2.new(0, 3, 1, -10)
		tGlow.Position = UDim2.fromOffset(4, 5)
		tGlow.BackgroundColor3 = DefaultTheme.OnStroke
		tGlow.BackgroundTransparency = currentToggleState and 0.15 or 1
		tGlow.BorderSizePixel = 0
		tGlow.ZIndex = 5
		tGlow.Parent = tRow
		addCorner(tGlow, 2)

		local tLabel = Instance.new("TextLabel")
		tLabel.Size = UDim2.new(1, -94, 1, 0)
		tLabel.Position = UDim2.fromOffset(13, 0)
		tLabel.BackgroundTransparency = 1
		tLabel.Text = text
		tLabel.TextColor3 = DefaultTheme.TextMain
		tLabel.TextXAlignment = Enum.TextXAlignment.Left
		tLabel.Font = Enum.Font.GothamSemibold
		tLabel.TextSize = 12
		tLabel.ZIndex = 5
		tLabel.Parent = tRow

		local tBtn = Instance.new("TextButton")
		tBtn.Size = UDim2.fromOffset(64, 26)
		tBtn.Position = UDim2.new(1, -74, 0.5, -13)
		tBtn.BorderSizePixel = 0
		tBtn.Font = Enum.Font.GothamBold
		tBtn.TextSize = 11
		tBtn.AutoButtonColor = true
		tBtn.ZIndex = 6
		tBtn.Parent = tRow
		addCorner(tBtn, 7)
		local tStroke = addStroke(tBtn, currentToggleState and DefaultTheme.OnStroke or DefaultTheme.OffStroke, 1)

		local function paintToggle()
			tBtn.Text = currentToggleState and onText or offText
			tBtn.BackgroundColor3 = currentToggleState and DefaultTheme.OnBg or DefaultTheme.OffBg
			tStroke.Color = currentToggleState and DefaultTheme.OnStroke or DefaultTheme.OffStroke
			tRowStroke.Color = currentToggleState and DefaultTheme.OnStroke or DefaultTheme.Stroke
			tGlow.BackgroundTransparency = currentToggleState and 0.15 or 1
			extraToggleStates[id] = currentToggleState
		end

		paintToggle()
		table.insert(activeGlowStrips, { strip = tGlow, getActive = function() return currentToggleState end })

		bindSafeTap(tRow, tBtn, function(xPos)
			currentToggleState = not currentToggleState
			paintToggle()
			bounceButton(tBtn, 0.84)
			spawnRipple(tRow, xPos)
			notify(text .. (currentToggleState and (" " .. onText) or (" " .. offText)))
			if type(onChanged) == "function" then
				task.spawn(safeCall, onChanged, currentToggleState)
			end
		end)

		if targetParent == mainPage then
			mainContentHeight = yPos + rowHeight
			manualResizeActive = false
			syncPanelHeight(true)
		end

		return id
	end

	table.insert(activeGlowStrips, { strip = mainGlowStrip, getActive = function() return state end })

	function controller:GetToggleValue(id)
		return extraToggleStates[id]
	end

	function controller:AddButton(btnOpts)
		btnOpts = btnOpts or {}
		local id = btnOpts.Id or ("Button_" .. tostring(os.clock()))
		local text = btnOpts.Label or "Action"
		local btnText = btnOpts.ButtonText or "Run"
		local onClick = btnOpts.OnClick
		local targetParent = btnOpts.Tab == "Setting" and settingPage or mainPage

		local yPos = mainContentHeight + 6
		local rowHeight = 38

		local aRow = Instance.new("Frame")
		aRow.Name = "Button_" .. id
		aRow.Size = UDim2.new(1, 0, 0, rowHeight)
		aRow.Position = UDim2.fromOffset(0, yPos)
		aRow.BackgroundColor3 = row.BackgroundColor3
		aRow.BorderSizePixel = 0
		aRow.ClipsDescendants = true
		aRow.ZIndex = 4
		aRow.Parent = targetParent
		addCorner(aRow, 9)
		addStroke(aRow, DefaultTheme.Stroke, 1)
		table.insert(extraActionRows, aRow)

		local aLabel = Instance.new("TextLabel")
		aLabel.Size = UDim2.new(1, -92, 1, 0)
		aLabel.Position = UDim2.fromOffset(12, 0)
		aLabel.BackgroundTransparency = 1
		aLabel.Text = text
		aLabel.TextColor3 = DefaultTheme.TextMain
		aLabel.TextXAlignment = Enum.TextXAlignment.Left
		aLabel.Font = Enum.Font.GothamSemibold
		aLabel.TextSize = 12
		aLabel.ZIndex = 5
		aLabel.Parent = aRow

		local aBtn = Instance.new("TextButton")
		aBtn.Size = UDim2.fromOffset(70, 24)
		aBtn.Position = UDim2.new(1, -80, 0.5, -12)
		aBtn.BackgroundColor3 = currentAccentColor
		aBtn.Text = btnText
		aBtn.TextColor3 = DefaultTheme.TextMain
		aBtn.Font = Enum.Font.GothamBold
		aBtn.TextSize = 10
		aBtn.BorderSizePixel = 0
		aBtn.AutoButtonColor = true
		aBtn.ZIndex = 6
		aBtn.Parent = aRow
		addCorner(aBtn, 6)
		table.insert(extraActionButtons, aBtn)

		bindSafeTap(aRow, aBtn, function(xPos)
			bounceButton(aBtn, 0.85)
			spawnRipple(aRow, xPos)
			if type(onClick) == "function" then
				task.spawn(safeCall, onClick)
			end
		end)

		if targetParent == mainPage then
			mainContentHeight = yPos + rowHeight
			manualResizeActive = false
			syncPanelHeight(true)
		end

		return id
	end

	function controller:AddLabel(labelOpts)
		labelOpts = labelOpts or {}
		local id = labelOpts.Id or ("Label_" .. tostring(os.clock()))
		local text = labelOpts.Text or "Info"
		local targetParent = labelOpts.Tab == "Setting" and settingPage or mainPage

		local yPos = mainContentHeight + 6
		local rowHeight = 28

		local lRow = Instance.new("Frame")
		lRow.Name = "Label_" .. id
		lRow.Size = UDim2.new(1, 0, 0, rowHeight)
		lRow.Position = UDim2.fromOffset(0, yPos)
		lRow.BackgroundColor3 = row.BackgroundColor3
		lRow.BorderSizePixel = 0
		lRow.ZIndex = 4
		lRow.Parent = targetParent
		addCorner(lRow, 8)
		addStroke(lRow, DefaultTheme.Stroke, 1)
		table.insert(extraLabels, lRow)

		local lText = Instance.new("TextLabel")
		lText.Size = UDim2.new(1, -20, 1, 0)
		lText.Position = UDim2.fromOffset(10, 0)
		lText.BackgroundTransparency = 1
		lText.Text = text
		lText.TextColor3 = DefaultTheme.TextMuted
		lText.TextXAlignment = Enum.TextXAlignment.Left
		lText.TextTruncate = Enum.TextTruncate.AtEnd
		lText.Font = Enum.Font.GothamSemibold
		lText.TextSize = 11
		lText.ZIndex = 5
		lText.Parent = lRow

		if targetParent == mainPage then
			mainContentHeight = yPos + rowHeight
			manualResizeActive = false
			syncPanelHeight(true)
		end

		return {
			Id = id,
			SetText = function(_, newText)
				lText.Text = tostring(newText)
			end,
		}
	end

	function controller:AddSlider(sliderOpts)
		sliderOpts = sliderOpts or {}
		local id = sliderOpts.Id or ("Slider_" .. tostring(os.clock()))
		local text = sliderOpts.Label or "Value"
		local minVal = sliderOpts.Min or 0
		local maxVal = sliderOpts.Max or 100
		local currentVal = math.clamp(sliderOpts.Default or minVal, minVal, maxVal)
		local suffix = sliderOpts.Suffix or ""
		local onChange = sliderOpts.OnChange

		sliderValues[id] = currentVal
		local yPos = mainContentHeight + 6
		local rowHeight = 36

		local sRow = Instance.new("Frame")
		sRow.Name = "Slider_" .. id
		sRow.Size = UDim2.new(1, 0, 0, rowHeight)
		sRow.Position = UDim2.fromOffset(0, yPos)
		sRow.BackgroundColor3 = row.BackgroundColor3
		sRow.BorderSizePixel = 0
		sRow.ZIndex = 4
		sRow.Parent = mainPage
		addCorner(sRow, 8)
		addStroke(sRow, DefaultTheme.Stroke, 1)
		table.insert(sliderRows, sRow)

		local sLabel = Instance.new("TextLabel")
		sLabel.Size = UDim2.new(1, -16, 0, 16)
		sLabel.Position = UDim2.fromOffset(8, 2)
		sLabel.BackgroundTransparency = 1
		sLabel.Text = text .. ": " .. tostring(currentVal) .. suffix
		sLabel.TextColor3 = DefaultTheme.TextMain
		sLabel.TextXAlignment = Enum.TextXAlignment.Left
		sLabel.Font = Enum.Font.Gotham
		sLabel.TextSize = 11
		sLabel.ZIndex = 5
		sLabel.Parent = sRow

		local trackBar = Instance.new("Frame")
		trackBar.Size = UDim2.new(1, -16, 0, 5)
		trackBar.Position = UDim2.fromOffset(8, 23)
		trackBar.BackgroundColor3 = DefaultTheme.Stroke
		trackBar.BorderSizePixel = 0
		trackBar.ZIndex = 5
		trackBar.Parent = sRow
		addCorner(trackBar, 3)

		local fillBar = Instance.new("Frame")
		local ratio = (maxVal > minVal) and ((currentVal - minVal) / (maxVal - minVal)) or 0
		fillBar.Size = UDim2.fromScale(ratio, 1)
		fillBar.BackgroundColor3 = accentBar.BackgroundColor3
		fillBar.BorderSizePixel = 0
		fillBar.ZIndex = 6
		fillBar.Parent = trackBar
		addCorner(fillBar, 3)
		table.insert(sliderFills, fillBar)

		local draggingSlider = nil
		local function applyX(xPos)
			local r = math.clamp((xPos - trackBar.AbsolutePosition.X) / math.max(trackBar.AbsoluteSize.X, 1), 0, 1)
			local val = math.floor(minVal + (maxVal - minVal) * r + 0.5)
			fillBar.Size = UDim2.fromScale(r, 1)
			sLabel.Text = text .. ": " .. tostring(val) .. suffix
			sliderValues[id] = val
			if type(onChange) == "function" then
				safeCall(onChange, val)
			end
		end

		sRow.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				draggingSlider = input
				applyX(input.Position.X)
			end
		end)

		track(UIS.InputChanged:Connect(function(input)
			if not draggingSlider then return end
			if input == draggingSlider or (draggingSlider.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement) then
				applyX(input.Position.X)
			end
		end))

		track(UIS.InputEnded:Connect(function(input)
			if draggingSlider == input then
				draggingSlider = nil
			end
		end))

		mainContentHeight = yPos + rowHeight
		manualResizeActive = false
		syncPanelHeight(true)

		return id
	end

	function controller:GetSliderValue(id)
		return sliderValues[id]
	end

	function controller:SetVisible(visible)
		local show = visible == true
		if show then
			clampRootToViewport()
			root.Visible = true
			uiScale.Scale = targetScale * 0.78
			tween(uiScale, { Scale = targetScale }, 0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		else
			local t = tween(uiScale, { Scale = targetScale * 0.85 }, 0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			t.Completed:Connect(function()
				if not root.Visible then return end
				root.Visible = false
				uiScale.Scale = targetScale
			end)
		end
	end

	function controller:Destroy()
		for _, conn in ipairs(connections) do
			conn:Disconnect()
		end
		table.clear(connections)
		if gui.Parent then
			gui:Destroy()
		end
	end

	local draggingOpacity = nil
	local function applyOpacityX(xPos)
		local r = math.clamp((xPos - opacityTrack.AbsolutePosition.X) / math.max(opacityTrack.AbsoluteSize.X, 1), 0, 1)
		controller:SetTransparency(r * 90, true)
	end
	opacityCard.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			draggingOpacity = input
			applyOpacityX(input.Position.X)
		end
	end)
	track(UIS.InputChanged:Connect(function(input)
		if not draggingOpacity then return end
		if input == draggingOpacity or (draggingOpacity.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement) then
			applyOpacityX(input.Position.X)
		end
	end))
	track(UIS.InputEnded:Connect(function(input)
		if draggingOpacity == input then
			draggingOpacity = nil
		end
	end))

	toastToggleBtn.MouseButton1Click:Connect(function()
		bounceButton(toastToggleBtn, 0.88)
		showToast = not showToast
		toastToggleBtn.Text = "Toast: " .. (showToast and "ON" or "OFF")
		saveSettingsNow()
		if showToast then
			notify("Toast diaktifkan")
		end
	end)

	floatToggleBtn.MouseButton1Click:Connect(function()
		bounceButton(floatToggleBtn, 0.88)
		showFloatingButton = not showFloatingButton
		floatToggleBtn.Text = "Float Btn: " .. (showFloatingButton and "ON" or "OFF")
		if floatBtnRef then
			floatBtnRef.Visible = showFloatingButton
		end
		saveSettingsNow()
	end)

	sideLightToggleBtn.MouseButton1Click:Connect(function()
		bounceButton(sideLightToggleBtn, 0.88)
		controller:SetSideLights(not sideLightsEnabled, true)
		notify("Side Light: " .. (sideLightsEnabled and "ON" or "OFF"))
	end)

	liveStatsToggleBtn.MouseButton1Click:Connect(function()
		bounceButton(liveStatsToggleBtn, 0.88)
		controller:SetLiveStats(not showLiveStats, true)
		notify("Live Stats: " .. (showLiveStats and "ON" or "OFF"))
	end)

	resetSizeBtn.MouseButton1Click:Connect(function()
		bounceButton(resetSizeBtn, 0.88)
		controller:FitToContent()
		notify("Ukuran direset otomatis")
	end)

	mainTabBtn.MouseButton1Click:Connect(function()
		bounceButton(mainTabBtn, 0.9)
		controller:SelectTab(1)
	end)
	settingTabBtn.MouseButton1Click:Connect(function()
		bounceButton(settingTabBtn, 0.9)
		controller:SelectTab(2)
	end)

	nextThemeBtn.MouseButton1Click:Connect(function()
		bounceButton(nextThemeBtn, 0.88)
		local picked = controller:NextTheme()
		notify("Theme: " .. picked)
	end)
	for tName, cBtn in pairs(chipButtons) do
		cBtn.MouseButton1Click:Connect(function()
			bounceButton(cBtn, 0.88)
			if controller:SetTheme(tName, true) then
				notify("Theme: " .. tName)
			end
		end)
	end

	bindSafeTap(row, btn, function(xPos)
		bounceButton(btn, 0.84)
		spawnRipple(row, xPos)
		controller:SetState(not state, true)
		notify((options.ToggleLabel or "Auto Play") .. (state and " ON" or " OFF"))
	end)

	local dragging, dragStart, startPos
	headerBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = input
			dragStart = input.Position
			startPos = root.Position
		end
	end)

	local resizeMode = nil
	local resizeInputObj = nil
	local resizeStartPos = nil
	local startWidth = panelWidth
	local startHeight = currentExpandedHeight
	local startRootPos = root.Position

	local function beginResize(mode, input)
		if isMinimized then return end
		manualResizeActive = true
		resizeMode = mode
		resizeInputObj = input
		resizeStartPos = input.Position
		startWidth = panelWidth
		startHeight = currentExpandedHeight
		startRootPos = root.Position
	end

	rightHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			beginResize("right", input)
		end
	end)
	topHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			beginResize("top", input)
		end
	end)
	bottomHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			beginResize("bottom", input)
		end
	end)

	track(UIS.InputEnded:Connect(function(input)
		local shouldSavePos = false
		if dragging == input then
			dragging = nil
			shouldSavePos = true
		end
		if resizeInputObj == input then
			resizeMode = nil
			resizeInputObj = nil
			shouldSavePos = true
		end
		if shouldSavePos then
			clampRootToViewport()
			saveSettingsNow()
		end
	end))

	track(UIS.InputChanged:Connect(function(input)
		if resizeMode and resizeInputObj then
			if input == resizeInputObj or (resizeInputObj.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement) then
				local scaleVal = uiScale.Scale > 0 and uiScale.Scale or 1
				local delta = (input.Position - resizeStartPos) / scaleVal

				if resizeMode == "right" then
					panelWidth = math.clamp(startWidth + delta.X, minWidth, maxWidth)
					root.Size = UDim2.fromOffset(panelWidth, currentExpandedHeight)
				elseif resizeMode == "bottom" then
					currentExpandedHeight = math.clamp(startHeight + delta.Y, minExpandedHeight, maxExpandedHeight)
					root.Size = UDim2.fromOffset(panelWidth, currentExpandedHeight)
				elseif resizeMode == "top" then
					local rawHeight = startHeight - delta.Y
					local clampedHeight = math.clamp(rawHeight, minExpandedHeight, maxExpandedHeight)
					local appliedDeltaY = startHeight - clampedHeight
					currentExpandedHeight = clampedHeight
					root.Size = UDim2.fromOffset(panelWidth, currentExpandedHeight)
					root.Position = UDim2.new(
						startRootPos.X.Scale,
						startRootPos.X.Offset,
						startRootPos.Y.Scale,
						startRootPos.Y.Offset + appliedDeltaY * scaleVal
					)
				end
			end
			return
		end

		if not dragging then return end
		if input == dragging or (dragging.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement) then
			local delta = input.Position - dragStart
			root.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end))

	local lightPhase = 0
	local statsAccum = 0
	local frameCount = 0
	track(RunService.RenderStepped:Connect(function(dt)
		if not gui.Parent then return end

		statsAccum += dt
		frameCount += 1
		if statsAccum >= 0.5 then
			local fps = math.clamp(math.floor((frameCount / statsAccum) + 0.5), 1, 999)
			local ping = getPingMs()
			local pingText = ping and (tostring(ping) .. "ms") or "--ms"
			liveStatsLabel.Text = ("FPS: %d | Ping: %s | %s"):format(fps, pingText, formatDuration(os.clock() - startClock))
			statsAccum = 0
			frameCount = 0
		end

		if not root.Visible or isMinimized then return end

		local wave = (math.sin(os.clock() * 3.4) + 1) * 0.5
		if state then
			liveDot.BackgroundTransparency = 0.1 + wave * 0.65
		else
			liveDot.BackgroundTransparency = 0.25
		end

		for _, entry in ipairs(activeGlowStrips) do
			if entry.strip and entry.strip.Parent then
				if entry.getActive() then
					entry.strip.BackgroundTransparency = 0.08 + wave * 0.42
				else
					entry.strip.BackgroundTransparency = 1
				end
			end
		end

		if sideLightsEnabled then
			lightPhase = (lightPhase + dt * 95) % 360
			borderLightGrad.Rotation = lightPhase
			leftSideLight.BackgroundTransparency = 0.65 - wave * 0.52
			rightSideLight.BackgroundTransparency = 0.25 + wave * 0.52
			accentBar.BackgroundTransparency = 0.25 - wave * 0.25
		end
	end))

	local initialTheme = (savedData and savedData.Theme) or options.Theme
	if initialTheme then
		controller:SetTheme(initialTheme, false)
	end
	if savedData and type(savedData.Transparency) == "number" then
		controller:SetTransparency(savedData.Transparency, false)
	end
	clampRootToViewport()

	local floatBtn = Instance.new("TextButton")
	floatBtn.Name = "FloatingToggle"
	floatBtn.Text = "≡"
	floatBtn.Size = UDim2.fromOffset(42, 42)
	floatBtn.Position = options.FloatingPosition or UDim2.new(1, -54, 0.42, 0)
	floatBtn.BackgroundColor3 = DefaultTheme.PanelBg
	floatBtn.TextColor3 = DefaultTheme.TextMain
	floatBtn.TextSize = 22
	floatBtn.Font = Enum.Font.GothamBold
	floatBtn.BorderSizePixel = 0
	floatBtn.AutoButtonColor = true
	floatBtn.Visible = showFloatingButton
	floatBtn.Parent = gui
	addCorner(floatBtn, 21)
	addStroke(floatBtn, DefaultTheme.Accent, 1.5)
	floatBtnRef = floatBtn

	floatBtn.MouseButton1Click:Connect(function()
		bounceButton(floatBtn, 0.85)
		controller:SetVisible(not root.Visible)
	end)

	track(UIS.InputBegan:Connect(function(input, processed)
		if not processed and input.KeyCode == toggleKey then
			controller:SetVisible(not root.Visible)
		end
	end))

	gui.Destroying:Connect(function()
		for _, conn in ipairs(connections) do
			conn:Disconnect()
		end
		table.clear(connections)
	end)

	return controller
end

return SimpleAutoGui
