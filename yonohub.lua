local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")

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

-- === SAVE / LOAD SETTINGS (FILE EXECUTOR + FALLBACK MEMORY) ===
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
	local mainTabName = options.MainTabName or "Main"
	local settingTabName = options.SettingTabName or options.ThemeTabName or "Setting"
	local toggleKey = options.ToggleKey or Enum.KeyCode.RightShift
	local saveThemeEnabled = options.SaveTheme ~= false
	local saveKey = options.SaveKey or tostring(game.PlaceId)

	local savedData = saveThemeEnabled and loadSavedSettings(saveKey) or nil
	if savedData then
		if type(savedData.ShowToast) == "boolean" then
			showToast = savedData.ShowToast
		end
		if type(savedData.ShowFloatingButton) == "boolean" then
			showFloatingButton = savedData.ShowFloatingButton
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

	local minWidth = 240
	local maxWidth = 560
	local minExpandedHeight = 205
	local maxExpandedHeight = 640

	local panelWidth = options.Width or 264
	local tabBarHeight = 28
	local baseFullHeight = 108 + tabBarHeight + 6
	local baseMinHeight = 42
	local profileHeight = showProfile and 48 or 0
	local extraHeight = 0

	local function getDefaultExpandedHeight()
		return math.clamp(baseFullHeight + profileHeight + extraHeight, minExpandedHeight, maxExpandedHeight)
	end

	local currentExpandedHeight = options.Height or getDefaultExpandedHeight()
	panelWidth = math.clamp(panelWidth, minWidth, maxWidth)
	currentExpandedHeight = math.clamp(currentExpandedHeight, minExpandedHeight, maxExpandedHeight)

	local root = Instance.new("Frame")
	root.Name = "RootPanel"
	root.Size = UDim2.fromOffset(panelWidth, currentExpandedHeight)
	root.Position = options.Position or UDim2.new(0.5, -math.floor(panelWidth / 2), 0.22, 0)
	root.BackgroundTransparency = 1
	root.Parent = gui

	local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
	local uiScale = Instance.new("UIScale")
	uiScale.Scale = math.clamp(math.min(1, (viewport.Y - 70) / 160), 0.75, 1.15)
	uiScale.Parent = root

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
	local panelStroke = addStroke(frame, DefaultTheme.Stroke, 1.2)

	-- Header Bar (42px)
	local header = Instance.new("Frame")
	header.Name = "Header"
	header.Size = UDim2.new(1, 0, 0, 42)
	header.BackgroundColor3 = DefaultTheme.HeaderBg
	header.BorderSizePixel = 0
	header.Active = true
	header.ZIndex = 3
	header.Parent = frame
	addCorner(header, 12)

	local headerFix = Instance.new("Frame")
	headerFix.Size = UDim2.new(1, 0, 0, 12)
	headerFix.Position = UDim2.new(0, 0, 1, -12)
	headerFix.BackgroundColor3 = DefaultTheme.HeaderBg
	headerFix.BorderSizePixel = 0
	headerFix.ZIndex = 3
	header.Parent = header

	local accentBar = Instance.new("Frame")
	accentBar.Size = UDim2.fromOffset(4, 18)
	accentBar.Position = UDim2.fromOffset(12, 12)
	accentBar.BackgroundColor3 = DefaultTheme.Accent
	accentBar.BorderSizePixel = 0
	accentBar.ZIndex = 4
	accentBar.Parent = header
	addCorner(accentBar, 2)

	local titleLabel = Instance.new("TextLabel")
	titleLabel.Size = UDim2.new(1, -80, 0, 18)
	titleLabel.Position = UDim2.fromOffset(24, 5)
	titleLabel.BackgroundTransparency = 1
	titleLabel.Text = titleText
	titleLabel.TextColor3 = DefaultTheme.TextMain
	titleLabel.TextXAlignment = Enum.TextXAlignment.Left
	titleLabel.Font = Enum.Font.GothamBold
	titleLabel.TextSize = 13
	titleLabel.ZIndex = 4
	titleLabel.Parent = header

	local statusLabel = Instance.new("TextLabel")
	statusLabel.Size = UDim2.new(1, -80, 0, 12)
	statusLabel.Position = UDim2.fromOffset(24, 24)
	statusLabel.BackgroundTransparency = 1
	statusLabel.Text = initialState and activeSubtitle or idleSubtitle
	statusLabel.TextColor3 = DefaultTheme.TextMuted
	statusLabel.TextXAlignment = Enum.TextXAlignment.Left
	statusLabel.Font = Enum.Font.Gotham
	statusLabel.TextSize = 10
	statusLabel.ZIndex = 4
	statusLabel.Parent = header

	local minimizeBtn = Instance.new("TextButton")
	minimizeBtn.Size = UDim2.fromOffset(26, 26)
	minimizeBtn.Position = UDim2.new(1, -35, 0.5, -13)
	minimizeBtn.BackgroundColor3 = DefaultTheme.RowBg
	minimizeBtn.Text = "-"
	minimizeBtn.TextColor3 = DefaultTheme.TextMain
	minimizeBtn.Font = Enum.Font.GothamBold
	minimizeBtn.TextSize = 16
	minimizeBtn.AutoButtonColor = true
	minimizeBtn.ZIndex = 5
	minimizeBtn.Parent = header
	addCorner(minimizeBtn, 7)
	addStroke(minimizeBtn, DefaultTheme.Stroke, 1)

	-- Container Utama di bawah Header
	local content = Instance.new("Frame")
	content.Name = "Content"
	content.Size = UDim2.new(1, 0, 1, -42)
	content.Position = UDim2.fromOffset(0, 42)
	content.BackgroundTransparency = 1
	content.ZIndex = 2
	content.Parent = frame

	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 8)
	padding.PaddingBottom = UDim.new(0, 8)
	padding.PaddingLeft = UDim.new(0, 10)
	padding.PaddingRight = UDim.new(0, 10)
	padding.Parent = content

	-- Bar 2 Tab (Tab 1: Main, Tab 2: Setting)
	local tabBar = Instance.new("Frame")
	tabBar.Name = "TabBar"
	tabBar.Size = UDim2.new(1, 0, 0, tabBarHeight)
	tabBar.Position = UDim2.new()
	tabBar.BackgroundTransparency = 1
	tabBar.ZIndex = 3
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
		b.ZIndex = 3
		b.Parent = tabBar
		addCorner(b, 7)
		addStroke(b, DefaultTheme.Stroke, 1)
		return b
	end

	local mainTabBtn = makeTabButton(mainTabName, 1)
	local settingTabBtn = makeTabButton(settingTabName, 2)

	-- Halaman Tab 1 (Main)
	local mainPage = Instance.new("ScrollingFrame")
	mainPage.Name = "MainPage"
	mainPage.Size = UDim2.new(1, 0, 1, -(tabBarHeight + 6 + profileHeight))
	mainPage.Position = UDim2.fromOffset(0, tabBarHeight + 6)
	mainPage.BackgroundTransparency = 1
	mainPage.BorderSizePixel = 0
	mainPage.ScrollBarThickness = 3
	mainPage.CanvasSize = UDim2.new(0, 0, 0, 0)
	mainPage.AutomaticCanvasSize = Enum.AutomaticSize.Y
	mainPage.ZIndex = 3
	mainPage.Parent = content

	-- Halaman Tab 2 (Setting)
	local settingPage = Instance.new("ScrollingFrame")
	settingPage.Name = "SettingPage"
	settingPage.Size = UDim2.new(1, 0, 1, -(tabBarHeight + 6 + profileHeight))
	settingPage.Position = UDim2.fromOffset(0, tabBarHeight + 6)
	settingPage.BackgroundTransparency = 1
	settingPage.BorderSizePixel = 0
	settingPage.ScrollBarThickness = 3
	settingPage.CanvasSize = UDim2.new(0, 0, 0, 0)
	settingPage.AutomaticCanvasSize = Enum.AutomaticSize.Y
	settingPage.Visible = false
	settingPage.ZIndex = 3
	settingPage.Parent = content

	local settingList = Instance.new("UIListLayout")
	settingList.FillDirection = Enum.FillDirection.Vertical
	settingList.Padding = UDim.new(0, 6)
	settingList.SortOrder = Enum.SortOrder.LayoutOrder
	settingList.Parent = settingPage

	local isMinimized = false
	minimizeBtn.MouseButton1Click:Connect(function()
		bounceButton(minimizeBtn, 0.86)
		isMinimized = not isMinimized
		content.Visible = not isMinimized
		minimizeBtn.Text = isMinimized and "+" or "-"
		root.Size = UDim2.fromOffset(panelWidth, isMinimized and baseMinHeight or currentExpandedHeight)
	end)

	-- === ISI TAB 1: AUTO PLAY ROW ===
	local row = Instance.new("Frame")
	row.Name = "AutoPlayRow"
	row.Size = UDim2.new(1, 0, 0, 46)
	row.BackgroundColor3 = DefaultTheme.RowBg
	row.BorderSizePixel = 0
	row.ClipsDescendants = true
	row.ZIndex = 3
	row.Parent = mainPage
	addCorner(row, 9)
	addStroke(row, DefaultTheme.Stroke, 1)

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -86, 1, 0)
	label.Position = UDim2.fromOffset(12, 0)
	label.BackgroundTransparency = 1
	label.Text = options.ToggleLabel or "Auto Play"
	label.TextColor3 = DefaultTheme.TextMain
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Font = Enum.Font.GothamSemibold
	label.TextSize = 13
	label.ZIndex = 4
	label.Parent = row

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.fromOffset(64, 28)
	btn.Position = UDim2.new(1, -74, 0.5, -14)
	btn.BorderSizePixel = 0
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 11
	btn.AutoButtonColor = true
	btn.ZIndex = 5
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
	themeCard.ZIndex = 3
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
	themeTitle.ZIndex = 4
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
	activeThemeBadge.ZIndex = 4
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
	nextThemeBtn.ZIndex = 4
	nextThemeBtn.Parent = themeCard
	addCorner(nextThemeBtn, 6)

	local themeChips = Instance.new("Frame")
	themeChips.Name = "ThemeChips"
	themeChips.Size = UDim2.new(1, -16, 0, 38)
	themeChips.Position = UDim2.fromOffset(8, 40)
	themeChips.BackgroundTransparency = 1
	themeChips.ZIndex = 4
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
		cBtn.ZIndex = 5
		cBtn.Parent = themeChips
		addCorner(cBtn, 5)
		addStroke(cBtn, DefaultTheme.Stroke, 1)
		chipButtons[tName] = cBtn
	end

	-- Transparansi Panel di Tab Setting
	local opacityCard = Instance.new("Frame")
	opacityCard.Name = "OpacityCard"
	opacityCard.LayoutOrder = 2
	opacityCard.Size = UDim2.new(1, 0, 0, 38)
	opacityCard.BackgroundColor3 = DefaultTheme.RowBg
	opacityCard.BorderSizePixel = 0
	opacityCard.ZIndex = 3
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
	opacityLabel.ZIndex = 4
	opacityLabel.Parent = opacityCard

	local opacityTrack = Instance.new("Frame")
	opacityTrack.Size = UDim2.new(1, -16, 0, 5)
	opacityTrack.Position = UDim2.fromOffset(8, 25)
	opacityTrack.BackgroundColor3 = DefaultTheme.Stroke
	opacityTrack.BorderSizePixel = 0
	opacityTrack.ZIndex = 4
	opacityTrack.Parent = opacityCard
	addCorner(opacityTrack, 3)

	local opacityFill = Instance.new("Frame")
	opacityFill.Size = UDim2.fromScale(0, 1)
	opacityFill.BackgroundColor3 = DefaultTheme.Accent
	opacityFill.BorderSizePixel = 0
	opacityFill.ZIndex = 5
	opacityFill.Parent = opacityTrack
	addCorner(opacityFill, 3)

	-- Baris Toggle Toast & Floating Button di Tab Setting
	local miscCard = Instance.new("Frame")
	miscCard.Name = "MiscCard"
	miscCard.LayoutOrder = 3
	miscCard.Size = UDim2.new(1, 0, 0, 38)
	miscCard.BackgroundColor3 = DefaultTheme.RowBg
	miscCard.BorderSizePixel = 0
	miscCard.ZIndex = 3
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
	toastToggleBtn.ZIndex = 4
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
	floatToggleBtn.ZIndex = 4
	floatToggleBtn.Parent = miscCard
	addCorner(floatToggleBtn, 6)
	addStroke(floatToggleBtn, DefaultTheme.Stroke, 1)

	-- === KARTU PROFIL USER ===
	local profileCard, avatarImg, avatarStroke
	if showProfile then
		profileCard = Instance.new("Frame")
		profileCard.Name = "UserProfile"
		profileCard.Size = UDim2.new(1, 0, 0, 40)
		profileCard.Position = UDim2.new(0, 0, 1, -40)
		profileCard.BackgroundColor3 = DefaultTheme.RowBg
		profileCard.BorderSizePixel = 0
		profileCard.ZIndex = 3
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
		avatarImg.ZIndex = 4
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
		dispName.ZIndex = 4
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
		idLabel.ZIndex = 4
		idLabel.Parent = profileCard
	end

	-- === HANDLE RESIZE DI SISI KANAN, ATAS, DAN BAWAH ===
	local function makeResizeHandle(name, size, pos, zIdx)
		local h = Instance.new("TextButton")
		h.Name = name
		h.Text = ""
		h.AutoButtonColor = false
		h.Size = size
		h.Position = pos
		h.BackgroundColor3 = DefaultTheme.Accent
		h.BackgroundTransparency = 1
		h.BorderSizePixel = 0
		h.ZIndex = zIdx or 8
		h.Parent = frame

		h.MouseEnter:Connect(function()
			tween(h, { BackgroundTransparency = 0.55 }, 0.12)
		end)
		h.MouseLeave:Connect(function()
			tween(h, { BackgroundTransparency = 1 }, 0.12)
		end)
		return h
	end

	local rightHandle = makeResizeHandle("ResizeRight", UDim2.new(0, 7, 1, -24), UDim2.new(1, -7, 0, 12), 8)
	local topHandle = makeResizeHandle("ResizeTop", UDim2.new(1, -44, 0, 5), UDim2.new(0, 8, 0, 0), 8)
	local bottomHandle = makeResizeHandle("ResizeBottom", UDim2.new(1, -24, 0, 7), UDim2.new(0, 12, 1, -7), 8)

	-- Ripple & Toast
	local function spawnRipple(xPos)
		local scaleVal = uiScale.Scale > 0 and uiScale.Scale or 1
		local localX = xPos and ((xPos - row.AbsolutePosition.X) / scaleVal) or (row.AbsoluteSize.X * 0.8)
		local ripple = Instance.new("Frame")
		ripple.AnchorPoint = Vector2.new(0.5, 0.5)
		ripple.Position = UDim2.fromOffset(localX, 23)
		ripple.Size = UDim2.fromOffset(0, 0)
		ripple.BackgroundColor3 = accentBar.BackgroundColor3
		ripple.BackgroundTransparency = 0.55
		ripple.BorderSizePixel = 0
		ripple.ZIndex = 2
		ripple.Parent = row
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
	local currentTransparencyPercent = 0
	local activeTabIndex = 1
	local sliderFills = {}
	local sliderRows = {}

	local function saveSettingsNow()
		if not saveThemeEnabled then return end
		persistSavedSettings(saveKey, {
			Theme = currentThemeName,
			Transparency = currentTransparencyPercent,
			ShowToast = showToast,
			ShowFloatingButton = showFloatingButton,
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
		statusLabel.Text = customStatus or (state and activeSubtitle or idleSubtitle)
	end

	refreshVisual()
	refreshTabVisual()
	refreshChipVisual()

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
			task.spawn(onToggleCallback, state)
		end
	end

	function controller:SetStatus(text)
		customStatus = text
		refreshVisual()
	end

	function controller:Notify(text)
		notify(text)
	end

	function controller:SetSize(width, height)
		panelWidth = math.clamp(tonumber(width) or panelWidth, minWidth, maxWidth)
		if height then
			currentExpandedHeight = math.clamp(tonumber(height) or currentExpandedHeight, minExpandedHeight, maxExpandedHeight)
		end
		root.Size = UDim2.fromOffset(panelWidth, isMinimized and baseMinHeight or currentExpandedHeight)
	end

	function controller:SetTheme(themeNameOrTable, shouldSave)
		local t = type(themeNameOrTable) == "table" and themeNameOrTable or ColorThemes[themeNameOrTable]
		if not t then return false end
		if type(themeNameOrTable) == "string" then
			currentThemeName = themeNameOrTable
		end
		if t.Accent then
			accentBar.BackgroundColor3 = t.Accent
			nextThemeBtn.BackgroundColor3 = t.Accent
			opacityFill.BackgroundColor3 = t.Accent
			rightHandle.BackgroundColor3 = t.Accent
			topHandle.BackgroundColor3 = t.Accent
			bottomHandle.BackgroundColor3 = t.Accent
			if avatarStroke then avatarStroke.Color = t.Accent end
			if floatBtnRef then
				local fStroke = floatBtnRef:FindFirstChildOfClass("UIStroke")
				if fStroke then fStroke.Color = t.Accent end
			end
			for _, fill in ipairs(sliderFills) do
				fill.BackgroundColor3 = t.Accent
			end
		end
		if t.PanelBg then
			frame.BackgroundColor3 = t.PanelBg
			if floatBtnRef then floatBtnRef.BackgroundColor3 = t.PanelBg end
		end
		if t.HeaderBg then
			header.BackgroundColor3 = t.HeaderBg
			headerFix.BackgroundColor3 = t.HeaderBg
		end
		if t.RowBg then
			row.BackgroundColor3 = t.RowBg
			themeCard.BackgroundColor3 = t.RowBg
			opacityCard.BackgroundColor3 = t.RowBg
			miscCard.BackgroundColor3 = t.RowBg
			minimizeBtn.BackgroundColor3 = t.RowBg
			if profileCard then profileCard.BackgroundColor3 = t.RowBg end
			for _, sRow in ipairs(sliderRows) do
				sRow.BackgroundColor3 = t.RowBg
			end
		end
		if t.Stroke then
			panelStroke.Color = t.Stroke
			if profileCard then
				local pStroke = profileCard:FindFirstChildOfClass("UIStroke")
				if pStroke then pStroke.Color = t.Stroke end
			end
		end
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
		header.BackgroundTransparency = p
		headerFix.BackgroundTransparency = p
		row.BackgroundTransparency = math.max(p, row.BackgroundTransparency)
		themeCard.BackgroundTransparency = math.max(p, themeCard.BackgroundTransparency)
		opacityCard.BackgroundTransparency = math.max(p, opacityCard.BackgroundTransparency)
		miscCard.BackgroundTransparency = math.max(p, miscCard.BackgroundTransparency)
		if profileCard then
			profileCard.BackgroundTransparency = math.max(p, profileCard.BackgroundTransparency)
		end
		for idx, sh in ipairs(shadows) do
			sh.BackgroundTransparency = math.clamp(0.3 + (idx - 1) * 0.16 + p * 0.5, 0, 1)
		end
		if shouldSave ~= false then
			saveSettingsNow()
		end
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
		local yPos = 52 + extraHeight
		extraHeight += 42
		if not options.Height and not isMinimized then
			currentExpandedHeight = getDefaultExpandedHeight()
			root.Size = UDim2.fromOffset(panelWidth, currentExpandedHeight)
		end

		local sRow = Instance.new("Frame")
		sRow.Name = "Slider_" .. id
		sRow.Size = UDim2.new(1, 0, 0, 36)
		sRow.Position = UDim2.fromOffset(0, yPos)
		sRow.BackgroundColor3 = frame.BackgroundColor3 == DefaultTheme.PanelBg and DefaultTheme.RowBg or frame.BackgroundColor3
		sRow.BorderSizePixel = 0
		sRow.ZIndex = 3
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
		sLabel.ZIndex = 4
		sLabel.Parent = sRow

		local trackBar = Instance.new("Frame")
		trackBar.Size = UDim2.new(1, -16, 0, 5)
		trackBar.Position = UDim2.fromOffset(8, 23)
		trackBar.BackgroundColor3 = DefaultTheme.Stroke
		trackBar.BorderSizePixel = 0
		trackBar.ZIndex = 4
		trackBar.Parent = sRow
		addCorner(trackBar, 3)

		local fillBar = Instance.new("Frame")
		local ratio = (maxVal > minVal) and ((currentVal - minVal) / (maxVal - minVal)) or 0
		fillBar.Size = UDim2.fromScale(ratio, 1)
		fillBar.BackgroundColor3 = accentBar.BackgroundColor3
		fillBar.BorderSizePixel = 0
		fillBar.ZIndex = 5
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
				onChange(val)
			end
		end

		sRow.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				draggingSlider = input
				applyX(input.Position.X)
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End and draggingSlider == input then
						draggingSlider = nil
					end
				end)
			end
		end)

		track(UIS.InputChanged:Connect(function(input)
			if not draggingSlider then return end
			if input == draggingSlider or (draggingSlider.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement) then
				applyX(input.Position.X)
			end
		end))

		return id
	end

	function controller:GetSliderValue(id)
		return sliderValues[id]
	end

	function controller:SetVisible(visible)
		local show = visible == true
		root.Visible = show
		if show then
			uiScale.Scale = targetScale * 0.75
			tween(uiScale, { Scale = targetScale }, 0.25, Enum.EasingStyle.Back)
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

	-- Slider Transparansi di Tab Setting
	local draggingOpacity = nil
	local function applyOpacityX(xPos)
		local r = math.clamp((xPos - opacityTrack.AbsolutePosition.X) / math.max(opacityTrack.AbsoluteSize.X, 1), 0, 1)
		controller:SetTransparency(r * 90, true)
	end
	opacityCard.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			draggingOpacity = input
			applyOpacityX(input.Position.X)
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End and draggingOpacity == input then
					draggingOpacity = nil
				end
			end)
		end
	end)
	track(UIS.InputChanged:Connect(function(input)
		if not draggingOpacity then return end
		if input == draggingOpacity or (draggingOpacity.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement) then
			applyOpacityX(input.Position.X)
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

	-- === TOGGLE ANTI KE-GESER + BOUNCE ===
	local lastToggleClock = 0
	local function triggerToggle(xPos)
		local now = os.clock()
		if now - lastToggleClock < 0.14 then return end
		lastToggleClock = now

		bounceButton(btn, 0.84)
		spawnRipple(xPos)
		controller:SetState(not state, true)
		notify((options.ToggleLabel or "Auto Play") .. (state and " ON" or " OFF"))
	end

	-- Tombol ON/OFF pakai Activated (lebih bersih saat tap/klik, bukan sekadar sentuh geser)
	btn.Activated:Connect(function()
		triggerToggle(nil)
	end)

	-- Area row hanya trigger kalau jari/mouse tidak digeser > 8px (biar swipe/scroll aman)
	local rowPressInput = nil
	local rowPressStart = nil
	local rowMovedTooFar = false
	local TAP_SLOP = 8

	row.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			rowPressInput = input
			rowPressStart = input.Position
			rowMovedTooFar = false
		end
	end)

	row.InputChanged:Connect(function(input)
		if rowPressInput and input == rowPressInput and rowPressStart then
			if (input.Position - rowPressStart).Magnitude > TAP_SLOP then
				rowMovedTooFar = true
			end
		end
	end)

	row.InputEnded:Connect(function(input)
		if rowPressInput and input == rowPressInput then
			local wasTap = not rowMovedTooFar
			local endPos = input.Position
			rowPressInput = nil
			rowPressStart = nil
			rowMovedTooFar = false
			if wasTap then
				triggerToggle(endPos.X)
			end
		end
	end)

	-- Drag panel via Header
	local dragging, dragStart, startPos
	header.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = input
			dragStart = input.Position
			startPos = root.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End and dragging == input then
					dragging = nil
				end
			end)
		end
	end)

	-- Resize sisi kanan, atas, dan bawah
	local resizeMode = nil
	local resizeInputObj = nil
	local resizeStartPos = nil
	local startWidth = panelWidth
	local startHeight = currentExpandedHeight
	local startRootPos = root.Position

	local function beginResize(mode, input)
		if isMinimized then return end
		resizeMode = mode
		resizeInputObj = input
		resizeStartPos = input.Position
		startWidth = panelWidth
		startHeight = currentExpandedHeight
		startRootPos = root.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End and resizeInputObj == input then
				resizeMode = nil
				resizeInputObj = nil
			end
		end)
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

	-- Terapkan tema tersimpan jika ada, lalu timpa jika options.Theme eksplisit diberikan
	local initialTheme = (savedData and savedData.Theme) or options.Theme
	if initialTheme then
		controller:SetTheme(initialTheme, false)
	end
	if savedData and type(savedData.Transparency) == "number" then
		controller:SetTransparency(savedData.Transparency, false)
	end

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
