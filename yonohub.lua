-- Yonohub Pure-Code UI v3 (User Profile Tracker + Floating Top Bar Minimize + Rayfield Adapter)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local Stats = game:GetService("Stats")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local existingGui = PlayerGui:FindFirstChild("YonohubUI")
if existingGui then
	existingGui:Destroy()
end

local Themes = {
	Midnight = {
		Background = Color3.fromRGB(16, 19, 26),
		Surface = Color3.fromRGB(23, 28, 38),
		SurfaceAlt = Color3.fromRGB(30, 36, 49),
		Accent = Color3.fromRGB(78, 145, 255),
		AccentGlow = Color3.fromRGB(115, 170, 255),
		Text = Color3.fromRGB(238, 243, 252),
		SubText = Color3.fromRGB(152, 164, 188),
		Border = Color3.fromRGB(45, 55, 75),
		Success = Color3.fromRGB(56, 198, 130),
		Warning = Color3.fromRGB(245, 178, 58),
		Danger = Color3.fromRGB(238, 82, 95),
	},
	Emerald = {
		Background = Color3.fromRGB(14, 22, 20),
		Surface = Color3.fromRGB(20, 32, 29),
		SurfaceAlt = Color3.fromRGB(27, 42, 38),
		Accent = Color3.fromRGB(38, 196, 138),
		AccentGlow = Color3.fromRGB(78, 225, 168),
		Text = Color3.fromRGB(236, 248, 243),
		SubText = Color3.fromRGB(145, 176, 165),
		Border = Color3.fromRGB(42, 68, 60),
		Success = Color3.fromRGB(56, 198, 130),
		Warning = Color3.fromRGB(245, 178, 58),
		Danger = Color3.fromRGB(238, 82, 95),
	},
	Crimson = {
		Background = Color3.fromRGB(22, 15, 18),
		Surface = Color3.fromRGB(32, 22, 26),
		SurfaceAlt = Color3.fromRGB(42, 29, 34),
		Accent = Color3.fromRGB(235, 76, 106),
		AccentGlow = Color3.fromRGB(255, 115, 140),
		Text = Color3.fromRGB(250, 238, 242),
		SubText = Color3.fromRGB(182, 150, 160),
		Border = Color3.fromRGB(72, 46, 56),
		Success = Color3.fromRGB(56, 198, 130),
		Warning = Color3.fromRGB(245, 178, 58),
		Danger = Color3.fromRGB(238, 82, 95),
	},
	Ocean = {
		Background = Color3.fromRGB(11, 20, 28),
		Surface = Color3.fromRGB(17, 30, 42),
		SurfaceAlt = Color3.fromRGB(24, 42, 58),
		Accent = Color3.fromRGB(34, 184, 207),
		AccentGlow = Color3.fromRGB(92, 214, 232),
		Text = Color3.fromRGB(232, 247, 252),
		SubText = Color3.fromRGB(140, 175, 192),
		Border = Color3.fromRGB(38, 64, 84),
		Success = Color3.fromRGB(56, 198, 130),
		Warning = Color3.fromRGB(245, 178, 58),
		Danger = Color3.fromRGB(238, 82, 95),
	},
	Violet = {
		Background = Color3.fromRGB(19, 15, 28),
		Surface = Color3.fromRGB(28, 22, 42),
		SurfaceAlt = Color3.fromRGB(38, 30, 56),
		Accent = Color3.fromRGB(168, 108, 255),
		AccentGlow = Color3.fromRGB(198, 152, 255),
		Text = Color3.fromRGB(245, 238, 255),
		SubText = Color3.fromRGB(168, 154, 196),
		Border = Color3.fromRGB(58, 46, 84),
		Success = Color3.fromRGB(56, 198, 130),
		Warning = Color3.fromRGB(245, 178, 58),
		Danger = Color3.fromRGB(238, 82, 95),
	},
	Mono = {
		Background = Color3.fromRGB(18, 18, 18),
		Surface = Color3.fromRGB(28, 28, 28),
		SurfaceAlt = Color3.fromRGB(40, 40, 40),
		Accent = Color3.fromRGB(220, 220, 220),
		AccentGlow = Color3.fromRGB(255, 255, 255),
		Text = Color3.fromRGB(242, 242, 242),
		SubText = Color3.fromRGB(160, 160, 160),
		Border = Color3.fromRGB(62, 62, 62),
		Success = Color3.fromRGB(56, 198, 130),
		Warning = Color3.fromRGB(245, 178, 58),
		Danger = Color3.fromRGB(238, 82, 95),
	},
}

local ThemeOrder = { "Midnight", "Emerald", "Crimson", "Ocean", "Violet", "Mono" }

local function getViewportSize()
	local cam = workspace.CurrentCamera
	if cam then
		return cam.ViewportSize
	end
	return Vector2.new(1280, 720)
end

local function computeResponsiveSize()
	local vp = getViewportSize()
	local w = math.clamp(math.floor(vp.X * 0.54), 340, 680)
	local h = math.clamp(math.floor(vp.Y * 0.58), 240, 440)
	w = math.min(w, math.max(260, vp.X - 24))
	h = math.min(h, math.max(200, vp.Y - 24))
	return UDim2.fromOffset(w, h)
end

local function clampPositionToViewport(targetFrame, desiredX, desiredY)
	local vp = getViewportSize()
	local absSize = targetFrame.AbsoluteSize
	local margin = 6
	local maxX = math.max(margin, vp.X - absSize.X - margin)
	local maxY = math.max(margin, vp.Y - absSize.Y - margin)
	return math.clamp(desiredX, margin, maxX), math.clamp(desiredY, margin, maxY)
end

local function addCorner(inst, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 8)
	c.Parent = inst
	return c
end

local function addStroke(inst, color, thickness, transparency)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness or 1
	s.Transparency = transparency or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = inst
	return s
end

local function makeDraggable(dragHandle, targetFrame, onDragStart)
	local dragging = false
	local dragInput = nil
	local dragStart = nil
	local startPos = nil

	dragHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = targetFrame.AbsolutePosition
			if onDragStart then
				onDragStart()
			end

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	dragHandle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and input == dragInput then
			local delta = input.Position - dragStart
			local nextX, nextY = clampPositionToViewport(
				targetFrame,
				startPos.X + delta.X,
				startPos.Y + delta.Y
			)
			targetFrame.Position = UDim2.fromOffset(nextX, nextY)
		end
	end)
end

local Yonohub = {}
Yonohub.__index = Yonohub

function Yonohub.new(options)
	options = options or {}
	local self = setmetatable({}, Yonohub)

	self.Title = options.Title or "YonoHub"
	self.Subtitle = options.Subtitle or "Pure Instance UI"
	self.ThemeName = Themes[options.Theme] and options.Theme or "Midnight"
	self.Theme = Themes[self.ThemeName]
	self.Transparency = math.clamp(options.Transparency or 0.08, 0, 0.65)
	self.ToggleKey = options.ToggleKey or Enum.KeyCode.RightControl
	self.DefaultSize = options.Size or computeResponsiveSize()
	self.MinSize = Vector2.new(300, 220)
	self.MaxSize = Vector2.new(980, 680)
	self.ConfigFolder = options.ConfigFolder or "YonohubConfigs"
	self.ConfigFile = (options.ConfigFile or "default") .. ".json"
	self.Flags = {}
	self.Tabs = {}
	self.ActiveTab = nil
	self.StartTime = os.clock()
	self.Connections = {}

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "YonohubUI"
	screenGui.ResetOnSpawn = false
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.Parent = PlayerGui
	self.ScreenGui = screenGui

	local vp = getViewportSize()
	local startW = self.DefaultSize.X.Offset
	local startH = self.DefaultSize.Y.Offset
	local mainFrame = Instance.new("Frame")
	mainFrame.Name = "MainFrame"
	mainFrame.Size = self.DefaultSize
	mainFrame.Position = UDim2.fromOffset(
		math.max(6, math.floor((vp.X - startW) / 2)),
		math.max(6, math.floor((vp.Y - startH) / 2))
	)
	mainFrame.BackgroundColor3 = self.Theme.Background
	mainFrame.BackgroundTransparency = self.Transparency
	mainFrame.BorderSizePixel = 0
	mainFrame.ClipsDescendants = true
	mainFrame.Parent = screenGui
	self.MainFrame = mainFrame

	addCorner(mainFrame, 12)
	local mainStroke = addStroke(mainFrame, self.Theme.Border, 1, 0.2)
	self.MainStroke = mainStroke

	-- Side Accent Light Strip (draggable)
	local sideLight = Instance.new("Frame")
	sideLight.Name = "SideLight"
	sideLight.Size = UDim2.new(0, 6, 1, 0)
	sideLight.Position = UDim2.new(0, 0, 0, 0)
	sideLight.BackgroundColor3 = self.Theme.Accent
	sideLight.BorderSizePixel = 0
	sideLight.ZIndex = 4
	sideLight.Parent = mainFrame
	self.SideLight = sideLight

	-- Topbar
	local topbar = Instance.new("Frame")
	topbar.Name = "Topbar"
	topbar.Size = UDim2.new(1, -6, 0, 42)
	topbar.Position = UDim2.new(0, 6, 0, 0)
	topbar.BackgroundColor3 = self.Theme.Surface
	topbar.BackgroundTransparency = self.Transparency
	topbar.BorderSizePixel = 0
	topbar.ZIndex = 3
	topbar.Parent = mainFrame
	self.Topbar = topbar

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(0.45, -12, 1, 0)
	titleLbl.Position = UDim2.new(0, 12, 0, 0)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Text = self.Title
	titleLbl.TextColor3 = self.Theme.Text
	titleLbl.TextSize = 14
	titleLbl.Font = Enum.Font.GothamBold
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.ZIndex = 4
	titleLbl.Parent = topbar
	self.TitleLabel = titleLbl

	local subLbl = Instance.new("TextLabel")
	subLbl.Size = UDim2.new(0.35, 0, 1, 0)
	subLbl.Position = UDim2.new(0, 12 + titleLbl.TextBounds.X + 8, 0, 0)
	subLbl.BackgroundTransparency = 1
	subLbl.Text = self.Subtitle
	subLbl.TextColor3 = self.Theme.SubText
	subLbl.TextSize = 11
	subLbl.Font = Enum.Font.Gotham
	subLbl.TextXAlignment = Enum.TextXAlignment.Left
	subLbl.ZIndex = 4
	subLbl.Parent = topbar
	self.SubLabel = subLbl

	-- Topbar Controls
	local controlsHolder = Instance.new("Frame")
	controlsHolder.Size = UDim2.new(0, 96, 0, 28)
	controlsHolder.Position = UDim2.new(1, -104, 0.5, -14)
	controlsHolder.BackgroundTransparency = 1
	controlsHolder.ZIndex = 4
	controlsHolder.Parent = topbar

	local function makeTopBtn(text, xOffset, color)
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(0, 28, 0, 28)
		btn.Position = UDim2.new(0, xOffset, 0, 0)
		btn.BackgroundColor3 = self.Theme.SurfaceAlt
		btn.BackgroundTransparency = 0.15
		btn.Text = text
		btn.TextColor3 = color or self.Theme.Text
		btn.TextSize = 13
		btn.Font = Enum.Font.GothamBold
		btn.AutoButtonColor = true
		btn.ZIndex = 5
		btn.Parent = controlsHolder
		addCorner(btn, 6)
		addStroke(btn, self.Theme.Border, 1, 0.4)
		return btn
	end

	local settingsBtn = makeTopBtn("⚙", 0, self.Theme.AccentGlow)
	local minimizeBtn = makeTopBtn("—", 34, self.Theme.Text)
	local closeBtn = makeTopBtn("✕", 68, self.Theme.Danger)

	-- Sidebar (Tabs + draggable)
	local sidebarWidth = math.clamp(math.floor(startW * 0.25), 112, 156)
	local sidebar = Instance.new("ScrollingFrame")
	sidebar.Name = "Sidebar"
	sidebar.Size = UDim2.new(0, sidebarWidth, 1, -76)
	sidebar.Position = UDim2.new(0, 6, 0, 42)
	sidebar.BackgroundColor3 = self.Theme.Surface
	sidebar.BackgroundTransparency = math.min(0.85, self.Transparency + 0.06)
	sidebar.BorderSizePixel = 0
	sidebar.ScrollBarThickness = 3
	sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
	sidebar.ZIndex = 2
	sidebar.Parent = mainFrame
	self.Sidebar = sidebar

	local tabListLayout = Instance.new("UIListLayout")
	tabListLayout.Padding = UDim.new(0, 5)
	tabListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	tabListLayout.Parent = sidebar

	local tabPad = Instance.new("UIPadding")
	tabPad.PaddingTop = UDim.new(0, 8)
	tabPad.PaddingBottom = UDim.new(0, 8)
	tabPad.PaddingLeft = UDim.new(0, 6)
	tabPad.PaddingRight = UDim.new(0, 6)
	tabPad.Parent = sidebar

	tabListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		sidebar.CanvasSize = UDim2.new(0, 0, 0, tabListLayout.AbsoluteContentSize.Y + 16)
	end)

	-- Content Area
	local contentArea = Instance.new("Frame")
	contentArea.Name = "ContentArea"
	contentArea.Size = UDim2.new(1, -(sidebarWidth + 6), 1, -76)
	contentArea.Position = UDim2.new(0, sidebarWidth + 6, 0, 42)
	contentArea.BackgroundTransparency = 1
	contentArea.ClipsDescendants = true
	contentArea.ZIndex = 2
	contentArea.Parent = mainFrame
	self.ContentArea = contentArea

	-- Bottom Bar: User Profile Tracker + Live Stats (FPS | Ping | Durasi)
	local statusBar = Instance.new("Frame")
	statusBar.Name = "StatusBar"
	statusBar.Size = UDim2.new(1, -6, 0, 34)
	statusBar.Position = UDim2.new(0, 6, 1, -34)
	statusBar.BackgroundColor3 = self.Theme.Surface
	statusBar.BackgroundTransparency = self.Transparency
	statusBar.BorderSizePixel = 0
	statusBar.ZIndex = 3
	statusBar.Parent = mainFrame
	self.StatusBar = statusBar

	local avatarImg = Instance.new("ImageLabel")
	avatarImg.Name = "UserAvatar"
	avatarImg.Size = UDim2.fromOffset(24, 24)
	avatarImg.Position = UDim2.new(0, 8, 0.5, -12)
	avatarImg.BackgroundColor3 = self.Theme.SurfaceAlt
	avatarImg.BorderSizePixel = 0
	avatarImg.ZIndex = 4
	avatarImg.Parent = statusBar
	addCorner(avatarImg, 12)
	local avatarStroke = addStroke(avatarImg, self.Theme.Accent, 1, 0.25)

	task.spawn(function()
		local ok, content = pcall(function()
			return Players:GetUserThumbnailAsync(
				LocalPlayer.UserId,
				Enum.ThumbnailType.HeadShot,
				Enum.ThumbnailSize.Size48x48
			)
		end)
		if ok and content and avatarImg.Parent then
			avatarImg.Image = content
		end
	end)

	local userInfoLbl = Instance.new("TextLabel")
	userInfoLbl.Name = "UserProfileLabel"
	userInfoLbl.Size = UDim2.new(0.46, -38, 1, 0)
	userInfoLbl.Position = UDim2.new(0, 38, 0, 0)
	userInfoLbl.BackgroundTransparency = 1
	userInfoLbl.Text = string.format("%s (@%s)", LocalPlayer.DisplayName, LocalPlayer.Name)
	userInfoLbl.TextColor3 = self.Theme.Text
	userInfoLbl.TextSize = 11
	userInfoLbl.Font = Enum.Font.GothamBold
	userInfoLbl.TextXAlignment = Enum.TextXAlignment.Left
	userInfoLbl.TextTruncate = Enum.TextTruncate.AtEnd
	userInfoLbl.ZIndex = 4
	userInfoLbl.Parent = statusBar

	local statsLabel = Instance.new("TextLabel")
	statsLabel.Size = UDim2.new(0.54, -22, 1, 0)
	statsLabel.Position = UDim2.new(0.46, 0, 0, 0)
	statsLabel.BackgroundTransparency = 1
	statsLabel.Text = "FPS: 60 | Ping: 0ms | 00:00"
	statsLabel.TextColor3 = self.Theme.SubText
	statsLabel.TextSize = 11
	statsLabel.Font = Enum.Font.GothamMedium
	statsLabel.TextXAlignment = Enum.TextXAlignment.Right
	statsLabel.ZIndex = 4
	statsLabel.Parent = statusBar
	self.StatsLabel = statsLabel

	-- Resize Handle (Bottom-Right)
	local resizeHandle = Instance.new("TextButton")
	resizeHandle.Name = "ResizeHandle"
	resizeHandle.Size = UDim2.new(0, 18, 0, 18)
	resizeHandle.Position = UDim2.new(1, -18, 1, -18)
	resizeHandle.BackgroundColor3 = self.Theme.SurfaceAlt
	resizeHandle.BackgroundTransparency = 0.2
	resizeHandle.Text = "◢"
	resizeHandle.TextColor3 = self.Theme.SubText
	resizeHandle.TextSize = 10
	resizeHandle.Font = Enum.Font.GothamBold
	resizeHandle.ZIndex = 6
	resizeHandle.Parent = mainFrame
	addCorner(resizeHandle, 4)

	-- Settings Drawer
	local drawer = Instance.new("Frame")
	drawer.Name = "SettingsDrawer"
	drawer.Size = UDim2.new(0, 230, 1, -76)
	drawer.Position = UDim2.new(1, 0, 0, 42)
	drawer.BackgroundColor3 = self.Theme.Surface
	drawer.BackgroundTransparency = math.min(0.65, self.Transparency)
	drawer.BorderSizePixel = 0
	drawer.Visible = false
	drawer.ZIndex = 10
	drawer.Parent = mainFrame
	addStroke(drawer, self.Theme.Border, 1, 0.2)

	local drawerTitle = Instance.new("TextLabel")
	drawerTitle.Size = UDim2.new(1, -16, 0, 26)
	drawerTitle.Position = UDim2.new(0, 10, 0, 6)
	drawerTitle.BackgroundTransparency = 1
	drawerTitle.Text = "Pengaturan Tampilan"
	drawerTitle.TextColor3 = self.Theme.Text
	drawerTitle.TextSize = 13
	drawerTitle.Font = Enum.Font.GothamBold
	drawerTitle.TextXAlignment = Enum.TextXAlignment.Left
	drawerTitle.ZIndex = 11
	drawerTitle.Parent = drawer

	local themeIdx = 1
	for i, name in ipairs(ThemeOrder) do
		if name == self.ThemeName then
			themeIdx = i
			break
		end
	end

	local cycleThemeBtn = Instance.new("TextButton")
	cycleThemeBtn.Size = UDim2.new(1, -20, 0, 32)
	cycleThemeBtn.Position = UDim2.new(0, 10, 0, 38)
	cycleThemeBtn.BackgroundColor3 = self.Theme.SurfaceAlt
	cycleThemeBtn.Text = "Tema: " .. self.ThemeName
	cycleThemeBtn.TextColor3 = self.Theme.Text
	cycleThemeBtn.TextSize = 12
	cycleThemeBtn.Font = Enum.Font.GothamMedium
	cycleThemeBtn.ZIndex = 11
	cycleThemeBtn.Parent = drawer
	addCorner(cycleThemeBtn, 6)
	addStroke(cycleThemeBtn, self.Theme.Border, 1, 0.4)

	-- Transparency Slider
	local transLbl = Instance.new("TextLabel")
	transLbl.Size = UDim2.new(1, -20, 0, 18)
	transLbl.Position = UDim2.new(0, 10, 0, 78)
	transLbl.BackgroundTransparency = 1
	transLbl.Text = string.format("Transparansi: %d%%", math.round(self.Transparency * 100))
	transLbl.TextColor3 = self.Theme.SubText
	transLbl.TextSize = 11
	transLbl.Font = Enum.Font.GothamMedium
	transLbl.TextXAlignment = Enum.TextXAlignment.Left
	transLbl.ZIndex = 11
	transLbl.Parent = drawer

	local transTrack = Instance.new("Frame")
	transTrack.Size = UDim2.new(1, -20, 0, 8)
	transTrack.Position = UDim2.new(0, 10, 0, 100)
	transTrack.BackgroundColor3 = self.Theme.SurfaceAlt
	transTrack.BorderSizePixel = 0
	transTrack.ZIndex = 11
	transTrack.Parent = drawer
	addCorner(transTrack, 4)

	local transFill = Instance.new("Frame")
	transFill.Size = UDim2.new(self.Transparency / 0.65, 0, 1, 0)
	transFill.BackgroundColor3 = self.Theme.Accent
	transFill.BorderSizePixel = 0
	transFill.ZIndex = 12
	transFill.Parent = transTrack
	addCorner(transFill, 4)

	local resetSizeBtn = Instance.new("TextButton")
	resetSizeBtn.Size = UDim2.new(1, -20, 0, 32)
	resetSizeBtn.Position = UDim2.new(0, 10, 0, 120)
	resetSizeBtn.BackgroundColor3 = self.Theme.SurfaceAlt
	resetSizeBtn.Text = "Reset Ukuran (½ Layar)"
	resetSizeBtn.TextColor3 = self.Theme.Text
	resetSizeBtn.TextSize = 12
	resetSizeBtn.Font = Enum.Font.GothamMedium
	resetSizeBtn.ZIndex = 11
	resetSizeBtn.Parent = drawer
	addCorner(resetSizeBtn, 6)
	addStroke(resetSizeBtn, self.Theme.Border, 1, 0.4)

	local saveCfgBtn = Instance.new("TextButton")
	saveCfgBtn.Size = UDim2.new(1, -20, 0, 32)
	saveCfgBtn.Position = UDim2.new(0, 10, 0, 160)
	saveCfgBtn.BackgroundColor3 = self.Theme.Accent
	saveCfgBtn.Text = "Simpan Konfigurasi"
	saveCfgBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	saveCfgBtn.TextSize = 12
	saveCfgBtn.Font = Enum.Font.GothamBold
	saveCfgBtn.ZIndex = 11
	saveCfgBtn.Parent = drawer
	addCorner(saveCfgBtn, 6)

	-- Floating Top Bar when Minimized (Rayfield-style top pill bar)
	local topPill = Instance.new("Frame")
	topPill.Name = "FloatingTopBar"
	topPill.Size = UDim2.fromOffset(290, 34)
	topPill.Position = UDim2.fromOffset(
		math.max(6, math.floor((vp.X - 290) / 2)),
		10
	)
	topPill.BackgroundColor3 = self.Theme.Surface
	topPill.BackgroundTransparency = math.max(0.04, self.Transparency)
	topPill.BorderSizePixel = 0
	topPill.Visible = false
	topPill.ZIndex = 26
	topPill.Parent = screenGui
	self.FloatingTopBar = topPill
	addCorner(topPill, 9)
	local pillStroke = addStroke(topPill, self.Theme.Border, 1, 0.2)

	local pillAccent = Instance.new("Frame")
	pillAccent.Size = UDim2.new(0, 4, 1, 0)
	pillAccent.BackgroundColor3 = self.Theme.Accent
	pillAccent.BorderSizePixel = 0
	pillAccent.ZIndex = 27
	pillAccent.Parent = topPill

	local pillLabel = Instance.new("TextButton")
	pillLabel.Size = UDim2.new(1, -44, 1, 0)
	pillLabel.Position = UDim2.new(0, 10, 0, 0)
	pillLabel.BackgroundTransparency = 1
	pillLabel.Text = self.Title .. "  •  Klik untuk buka"
	pillLabel.TextColor3 = self.Theme.Text
	pillLabel.TextSize = 11
	pillLabel.Font = Enum.Font.GothamBold
	pillLabel.TextXAlignment = Enum.TextXAlignment.Left
	pillLabel.ZIndex = 28
	pillLabel.Parent = topPill

	local pillRestoreBtn = Instance.new("TextButton")
	pillRestoreBtn.Size = UDim2.fromOffset(24, 24)
	pillRestoreBtn.Position = UDim2.new(1, -30, 0.5, -12)
	pillRestoreBtn.BackgroundColor3 = self.Theme.SurfaceAlt
	pillRestoreBtn.Text = "▢"
	pillRestoreBtn.TextColor3 = self.Theme.AccentGlow
	pillRestoreBtn.TextSize = 12
	pillRestoreBtn.Font = Enum.Font.GothamBold
	pillRestoreBtn.ZIndex = 28
	pillRestoreBtn.Parent = topPill
	addCorner(pillRestoreBtn, 6)

	local function applyTransparency(val)
		self.Transparency = math.clamp(val, 0, 0.65)
		mainFrame.BackgroundTransparency = self.Transparency
		topbar.BackgroundTransparency = self.Transparency
		sidebar.BackgroundTransparency = math.min(0.85, self.Transparency + 0.06)
		statusBar.BackgroundTransparency = self.Transparency
		drawer.BackgroundTransparency = math.min(0.65, self.Transparency)
		topPill.BackgroundTransparency = math.max(0.04, self.Transparency)
		transFill.Size = UDim2.new(self.Transparency / 0.65, 0, 1, 0)
		transLbl.Text = string.format("Transparansi: %d%%", math.round(self.Transparency * 100))
	end

	local slidingTrans = false
	local function updateTransFromX(xPos)
		local rel = math.clamp((xPos - transTrack.AbsolutePosition.X) / math.max(1, transTrack.AbsoluteSize.X), 0, 1)
		applyTransparency(rel * 0.65)
	end

	transTrack.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			slidingTrans = true
			updateTransFromX(input.Position.X)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			slidingTrans = false
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if slidingTrans and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			updateTransFromX(input.Position.X)
		end
	end)

	local function applyTheme(newName)
		if not Themes[newName] then return end
		self.ThemeName = newName
		self.Theme = Themes[newName]

		mainFrame.BackgroundColor3 = self.Theme.Background
		mainStroke.Color = self.Theme.Border
		sideLight.BackgroundColor3 = self.Theme.Accent
		topbar.BackgroundColor3 = self.Theme.Surface
		titleLbl.TextColor3 = self.Theme.Text
		subLbl.TextColor3 = self.Theme.SubText
		sidebar.BackgroundColor3 = self.Theme.Surface
		statusBar.BackgroundColor3 = self.Theme.Surface
		avatarImg.BackgroundColor3 = self.Theme.SurfaceAlt
		avatarStroke.Color = self.Theme.Accent
		userInfoLbl.TextColor3 = self.Theme.Text
		statsLabel.TextColor3 = self.Theme.SubText
		drawer.BackgroundColor3 = self.Theme.Surface
		drawerTitle.TextColor3 = self.Theme.Text
		transLbl.TextColor3 = self.Theme.SubText
		transTrack.BackgroundColor3 = self.Theme.SurfaceAlt
		transFill.BackgroundColor3 = self.Theme.Accent
		cycleThemeBtn.Text = "Tema: " .. newName
		cycleThemeBtn.BackgroundColor3 = self.Theme.SurfaceAlt
		cycleThemeBtn.TextColor3 = self.Theme.Text
		resetSizeBtn.BackgroundColor3 = self.Theme.SurfaceAlt
		resetSizeBtn.TextColor3 = self.Theme.Text
		saveCfgBtn.BackgroundColor3 = self.Theme.Accent
		topPill.BackgroundColor3 = self.Theme.Surface
		pillStroke.Color = self.Theme.Border
		pillAccent.BackgroundColor3 = self.Theme.Accent
		pillLabel.TextColor3 = self.Theme.Text
		pillRestoreBtn.BackgroundColor3 = self.Theme.SurfaceAlt
		pillRestoreBtn.TextColor3 = self.Theme.AccentGlow

		for _, tab in ipairs(self.Tabs) do
			if tab.ApplyTheme then
				tab:ApplyTheme(self.Theme)
			end
		end
	end

	cycleThemeBtn.MouseButton1Click:Connect(function()
		themeIdx = (themeIdx % #ThemeOrder) + 1
		applyTheme(ThemeOrder[themeIdx])
	end)

	resetSizeBtn.MouseButton1Click:Connect(function()
		local resp = computeResponsiveSize()
		self.DefaultSize = resp
		local curVp = getViewportSize()
		TweenService:Create(mainFrame, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = resp,
			Position = UDim2.fromOffset(
				math.max(6, math.floor((curVp.X - resp.X.Offset) / 2)),
				math.max(6, math.floor((curVp.Y - resp.Y.Offset) / 2))
			)
		}):Play()
	end)

	saveCfgBtn.MouseButton1Click:Connect(function()
		self:SaveConfig()
		self:Notify({
			Title = "Konfigurasi",
			Content = "Pengaturan & nilai kontrol berhasil disimpan.",
			Duration = 3,
			Type = "Success",
		})
	end)

	-- Toast Notification Container
	local toastHolder = Instance.new("Frame")
	toastHolder.Name = "ToastHolder"
	toastHolder.Size = UDim2.new(0, 290, 1, -56)
	toastHolder.Position = UDim2.new(1, -302, 0, 48)
	toastHolder.BackgroundTransparency = 1
	toastHolder.ZIndex = 30
	toastHolder.Parent = screenGui

	local toastLayout = Instance.new("UIListLayout")
	toastLayout.Padding = UDim.new(0, 8)
	toastLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	toastLayout.SortOrder = Enum.SortOrder.LayoutOrder
	toastLayout.Parent = toastHolder
	self.ToastHolder = toastHolder

	local function setPanelVisible(visible)
		if visible then
			mainFrame.Visible = true
			topPill.Visible = false
		else
			drawer.Visible = false
			mainFrame.Visible = false
			topPill.Visible = true
			topPill.Size = UDim2.fromOffset(260, 30)
			TweenService:Create(topPill, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Size = UDim2.fromOffset(290, 34)
			}):Play()
		end
	end

	settingsBtn.MouseButton1Click:Connect(function()
		drawer.Visible = not drawer.Visible
		if drawer.Visible then
			drawer.Position = UDim2.new(1, 230, 0, 42)
			TweenService:Create(drawer, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Position = UDim2.new(1, -230, 0, 42)
			}):Play()
		end
	end)

	minimizeBtn.MouseButton1Click:Connect(function()
		setPanelVisible(false)
	end)

	closeBtn.MouseButton1Click:Connect(function()
		self:Destroy()
	end)

	pillLabel.MouseButton1Click:Connect(function()
		setPanelVisible(true)
	end)

	pillRestoreBtn.MouseButton1Click:Connect(function()
		setPanelVisible(true)
	end)

	-- Multi-handle dragging + viewport clamp
	local closeDrawer = function() drawer.Visible = false end
	makeDraggable(topbar, mainFrame, closeDrawer)
	makeDraggable(statusBar, mainFrame, closeDrawer)
	makeDraggable(sideLight, mainFrame, closeDrawer)
	makeDraggable(sidebar, mainFrame, closeDrawer)
	makeDraggable(topPill, topPill)

	-- Resizing Main Window
	local resizing = false
	local resizeStartPos = nil
	local resizeStartSize = nil

	resizeHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			resizing = true
			resizeStartPos = input.Position
			resizeStartSize = Vector2.new(mainFrame.Size.X.Offset, mainFrame.Size.Y.Offset)
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					resizing = false
				end
			end)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if resizing and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local curVp = getViewportSize()
			local delta = input.Position - resizeStartPos
			local newW = math.clamp(resizeStartSize.X + delta.X, self.MinSize.X, math.min(self.MaxSize.X, curVp.X - 12))
			local newH = math.clamp(resizeStartSize.Y + delta.Y, self.MinSize.Y, math.min(self.MaxSize.Y, curVp.Y - 12))
			mainFrame.Size = UDim2.fromOffset(newW, newH)
		end
	end)

	-- Toggle Keybind
	local inputConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if not gameProcessed and input.KeyCode == self.ToggleKey then
			setPanelVisible(not mainFrame.Visible)
		end
	end)
	table.insert(self.Connections, inputConn)

	-- Live Stats Loop
	local frameCount = 0
	local elapsedAcc = 0
	local currentFps = 60

	local renderConn = RunService.RenderStepped:Connect(function(dt)
		if not screenGui.Parent then return end
		frameCount += 1
		elapsedAcc += dt
		if elapsedAcc >= 0.5 then
			currentFps = math.round(frameCount / elapsedAcc)
			frameCount = 0
			elapsedAcc = 0
		end

		local pingMs = 0
		pcall(function()
			local pingItem = Stats.Network.ServerStatsItem["Data Ping"]
			if pingItem then
				pingMs = math.round(pingItem:GetValue())
			end
		end)

		local totalSec = math.floor(os.clock() - self.StartTime)
		local mins = math.floor(totalSec / 60)
		local secs = totalSec % 60
		statsLabel.Text = string.format("FPS: %d | Ping: %dms | %02d:%02d", currentFps, pingMs, mins, secs)
	end)
	table.insert(self.Connections, renderConn)

	return self
end

function Yonohub:Notify(cfg)
	cfg = cfg or {}
	local title = cfg.Title or "Info"
	local content = cfg.Content or ""
	local duration = cfg.Duration or 3.5
	local nType = cfg.Type or "Info"

	local accentColor = self.Theme.Accent
	if nType == "Success" then
		accentColor = self.Theme.Success
	elseif nType == "Warning" then
		accentColor = self.Theme.Warning
	elseif nType == "Danger" or nType == "Error" then
		accentColor = self.Theme.Danger
	end

	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, 0, 0, 62)
	card.BackgroundColor3 = self.Theme.Surface
	card.BackgroundTransparency = 0.04
	card.BorderSizePixel = 0
	card.ZIndex = 31
	card.Parent = self.ToastHolder
	addCorner(card, 8)
	addStroke(card, self.Theme.Border, 1, 0.25)

	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(0, 4, 1, 0)
	bar.BackgroundColor3 = accentColor
	bar.BorderSizePixel = 0
	bar.ZIndex = 32
	bar.Parent = card

	local tLbl = Instance.new("TextLabel")
	tLbl.Size = UDim2.new(1, -18, 0, 20)
	tLbl.Position = UDim2.new(0, 12, 0, 6)
	tLbl.BackgroundTransparency = 1
	tLbl.Text = title
	tLbl.TextColor3 = self.Theme.Text
	tLbl.TextSize = 12
	tLbl.Font = Enum.Font.GothamBold
	tLbl.TextXAlignment = Enum.TextXAlignment.Left
	tLbl.ZIndex = 32
	tLbl.Parent = card

	local cLbl = Instance.new("TextLabel")
	cLbl.Size = UDim2.new(1, -18, 0, 28)
	cLbl.Position = UDim2.new(0, 12, 0, 26)
	cLbl.BackgroundTransparency = 1
	cLbl.Text = content
	cLbl.TextColor3 = self.Theme.SubText
	cLbl.TextSize = 11
	cLbl.Font = Enum.Font.Gotham
	cLbl.TextWrapped = true
	cLbl.TextXAlignment = Enum.TextXAlignment.Left
	cLbl.TextYAlignment = Enum.TextYAlignment.Top
	cLbl.ZIndex = 32
	cLbl.Parent = card

	task.delay(duration, function()
		if card and card.Parent then
			local outTween = TweenService:Create(card, TweenInfo.new(0.25), { BackgroundTransparency = 1 })
			outTween:Play()
			outTween.Completed:Wait()
			card:Destroy()
		end
	end)
end

function Yonohub:SaveConfig()
	if not writefile or not isfolder or not makefolder then
		return false
	end
	local payload = {}
	for flag, setter in pairs(self.Flags) do
		if type(setter) == "function" then
			local ok, val = pcall(setter, nil)
			if ok and val ~= nil then
				if typeof(val) == "Color3" then
					payload[flag] = { __type = "Color3", r = val.R, g = val.G, b = val.B }
				elseif typeof(val) == "EnumItem" then
					payload[flag] = { __type = "KeyCode", name = val.Name }
				else
					payload[flag] = val
				end
			end
		end
	end
	pcall(function()
		if not isfolder(self.ConfigFolder) then
			makefolder(self.ConfigFolder)
		end
		writefile(self.ConfigFolder .. "/" .. self.ConfigFile, HttpService:JSONEncode(payload))
	end)
	return true
end

function Yonohub:LoadConfig()
	if not readfile or not isfile then
		return false
	end
	local path = self.ConfigFolder .. "/" .. self.ConfigFile
	if not isfile(path) then
		return false
	end
	local ok, decoded = pcall(function()
		return HttpService:JSONDecode(readfile(path))
	end)
	if not ok or type(decoded) ~= "table" then
		return false
	end
	for flag, val in pairs(decoded) do
		local setter = self.Flags[flag]
		if type(setter) == "function" then
			if type(val) == "table" and val.__type == "Color3" then
				setter(Color3.new(val.r, val.g, val.b))
			elseif type(val) == "table" and val.__type == "KeyCode" and Enum.KeyCode[val.name] then
				setter(Enum.KeyCode[val.name])
			else
				setter(val)
			end
		end
	end
	return true
end

function Yonohub:Destroy()
	for _, conn in ipairs(self.Connections) do
		pcall(function()
			conn:Disconnect()
		end)
	end
	table.clear(self.Connections)
	if self.ScreenGui then
		self.ScreenGui:Destroy()
	end
end

function Yonohub:CreateTab(tabName)
	local tabBtn = Instance.new("TextButton")
	tabBtn.Name = tabName .. "TabBtn"
	tabBtn.Size = UDim2.new(1, 0, 0, 34)
	tabBtn.BackgroundColor3 = self.Theme.SurfaceAlt
	tabBtn.BackgroundTransparency = 0.35
	tabBtn.Text = tabName
	tabBtn.TextColor3 = self.Theme.SubText
	tabBtn.TextSize = 12
	tabBtn.Font = Enum.Font.GothamMedium
	tabBtn.TextXAlignment = Enum.TextXAlignment.Left
	tabBtn.ZIndex = 3
	tabBtn.Parent = self.Sidebar
	addCorner(tabBtn, 7)

	local btnPad = Instance.new("UIPadding")
	btnPad.PaddingLeft = UDim.new(0, 10)
	btnPad.Parent = tabBtn

	local page = Instance.new("ScrollingFrame")
	page.Name = tabName .. "Page"
	page.Size = UDim2.new(1, 0, 1, 0)
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.ScrollBarThickness = 4
	page.CanvasSize = UDim2.new(0, 0, 0, 0)
	page.Visible = false
	page.ZIndex = 2
	page.Parent = self.ContentArea

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 8)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = page

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 10)
	pad.PaddingBottom = UDim.new(0, 14)
	pad.PaddingLeft = UDim.new(0, 10)
	pad.PaddingRight = UDim.new(0, 12)
	pad.Parent = page

	layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		page.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 24)
	end)

	local tabObj = {
		Hub = self,
		Name = tabName,
		Button = tabBtn,
		Page = page,
		ThemeCallbacks = {},
	}

	function tabObj:Select()
		for _, t in ipairs(self.Hub.Tabs) do
			t.Page.Visible = false
			t.Button.BackgroundColor3 = self.Hub.Theme.SurfaceAlt
			t.Button.BackgroundTransparency = 0.35
			t.Button.TextColor3 = self.Hub.Theme.SubText
		end
		self.Page.Visible = true
		self.Button.BackgroundColor3 = self.Hub.Theme.Accent
		self.Button.BackgroundTransparency = 0.1
		self.Button.TextColor3 = Color3.fromRGB(255, 255, 255)
		self.Hub.ActiveTab = self
	end

	function tabObj:ApplyTheme(theme)
		if self.Hub.ActiveTab == self then
			self.Button.BackgroundColor3 = theme.Accent
			self.Button.TextColor3 = Color3.fromRGB(255, 255, 255)
		else
			self.Button.BackgroundColor3 = theme.SurfaceAlt
			self.Button.TextColor3 = theme.SubText
		end
		for _, cb in ipairs(self.ThemeCallbacks) do
			pcall(cb, theme)
		end
	end

	tabBtn.MouseButton1Click:Connect(function()
		tabObj:Select()
	end)

	table.insert(self.Tabs, tabObj)
	if #self.Tabs == 1 then
		tabObj:Select()
	end

	function tabObj:CreateSection(name)
		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, 0, 0, 22)
		lbl.BackgroundTransparency = 1
		lbl.Text = string.upper(tostring(name or ""))
		lbl.TextColor3 = self.Hub.Theme.AccentGlow
		lbl.TextSize = 11
		lbl.Font = Enum.Font.GothamBold
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.ZIndex = 3
		lbl.Parent = self.Page

		table.insert(self.ThemeCallbacks, function(theme)
			lbl.TextColor3 = theme.AccentGlow
		end)
		return lbl
	end

	function tabObj:CreateButton(cfg)
		cfg = cfg or {}
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, 0, 0, 36)
		btn.BackgroundColor3 = self.Hub.Theme.Surface
		btn.BackgroundTransparency = 0.12
		btn.Text = cfg.Name or "Button"
		btn.TextColor3 = self.Hub.Theme.Text
		btn.TextSize = 12
		btn.Font = Enum.Font.GothamMedium
		btn.ZIndex = 3
		btn.Parent = self.Page
		addCorner(btn, 7)
		local stroke = addStroke(btn, self.Hub.Theme.Border, 1, 0.35)

		table.insert(self.ThemeCallbacks, function(theme)
			btn.BackgroundColor3 = theme.Surface
			btn.TextColor3 = theme.Text
			stroke.Color = theme.Border
		end)

		btn.MouseButton1Click:Connect(function()
			if cfg.Callback then
				task.spawn(cfg.Callback)
			end
		end)

		return {
			Set = function(_, newText)
				btn.Text = tostring(newText)
			end,
		}
	end

	function tabObj:CreateToggle(cfg)
		cfg = cfg or {}
		local state = cfg.CurrentValue or cfg.Default or false

		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, 0, 0, 38)
		row.BackgroundColor3 = self.Hub.Theme.Surface
		row.BackgroundTransparency = 0.12
		row.ZIndex = 3
		row.Parent = self.Page
		addCorner(row, 7)
		local stroke = addStroke(row, self.Hub.Theme.Border, 1, 0.35)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -68, 1, 0)
		lbl.Position = UDim2.new(0, 12, 0, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = cfg.Name or "Toggle"
		lbl.TextColor3 = self.Hub.Theme.Text
		lbl.TextSize = 12
		lbl.Font = Enum.Font.GothamMedium
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.ZIndex = 4
		lbl.Parent = row

		local pill = Instance.new("TextButton")
		pill.Size = UDim2.new(0, 44, 0, 22)
		pill.Position = UDim2.new(1, -54, 0.5, -11)
		pill.Text = ""
		pill.ZIndex = 4
		pill.Parent = row
		addCorner(pill, 11)

		local knob = Instance.new("Frame")
		knob.Size = UDim2.new(0, 16, 0, 16)
		knob.Position = UDim2.new(0, 3, 0.5, -8)
		knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		knob.BorderSizePixel = 0
		knob.ZIndex = 5
		knob.Parent = pill
		addCorner(knob, 8)

		local function renderState(val, fireCb)
			if val == nil then
				return state
			end
			state = not not val
			TweenService:Create(pill, TweenInfo.new(0.16), {
				BackgroundColor3 = state and self.Hub.Theme.Accent or self.Hub.Theme.SurfaceAlt
			}):Play()
			TweenService:Create(knob, TweenInfo.new(0.16), {
				Position = state and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
			}):Play()
			if fireCb and cfg.Callback then
				task.spawn(cfg.Callback, state)
			end
			return state
		end

		renderState(state, false)

		pill.MouseButton1Click:Connect(function()
			renderState(not state, true)
		end)

		table.insert(self.ThemeCallbacks, function(theme)
			row.BackgroundColor3 = theme.Surface
			lbl.TextColor3 = theme.Text
			stroke.Color = theme.Border
			pill.BackgroundColor3 = state and theme.Accent or theme.SurfaceAlt
		end)

		if cfg.Flag then
			self.Hub.Flags[cfg.Flag] = function(v)
				if v == nil then return state end
				renderState(v, true)
			end
		end

		return {
			Set = function(_, v) renderState(v, true) end,
			Get = function() return state end,
		}
	end

	function tabObj:CreateSlider(cfg)
		cfg = cfg or {}
		local range = cfg.Range or { 0, 100 }
		local minVal = range[1] or 0
		local maxVal = range[2] or 100
		local inc = cfg.Increment or 1
		local suffix = cfg.Suffix or ""
		local val = math.clamp(cfg.CurrentValue or cfg.Default or minVal, minVal, maxVal)

		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, 0, 0, 48)
		row.BackgroundColor3 = self.Hub.Theme.Surface
		row.BackgroundTransparency = 0.12
		row.ZIndex = 3
		row.Parent = self.Page
		addCorner(row, 7)
		local stroke = addStroke(row, self.Hub.Theme.Border, 1, 0.35)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(0.65, 0, 0, 20)
		lbl.Position = UDim2.new(0, 12, 0, 4)
		lbl.BackgroundTransparency = 1
		lbl.Text = cfg.Name or "Slider"
		lbl.TextColor3 = self.Hub.Theme.Text
		lbl.TextSize = 12
		lbl.Font = Enum.Font.GothamMedium
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.ZIndex = 4
		lbl.Parent = row

		local valLbl = Instance.new("TextLabel")
		valLbl.Size = UDim2.new(0.35, -12, 0, 20)
		valLbl.Position = UDim2.new(0.65, 0, 0, 4)
		valLbl.BackgroundTransparency = 1
		valLbl.TextColor3 = self.Hub.Theme.AccentGlow
		valLbl.TextSize = 12
		valLbl.Font = Enum.Font.GothamBold
		valLbl.TextXAlignment = Enum.TextXAlignment.Right
		valLbl.ZIndex = 4
		valLbl.Parent = row

		local track = Instance.new("Frame")
		track.Size = UDim2.new(1, -24, 0, 6)
		track.Position = UDim2.new(0, 12, 0, 31)
		track.BackgroundColor3 = self.Hub.Theme.SurfaceAlt
		track.BorderSizePixel = 0
		track.ZIndex = 4
		track.Parent = row
		addCorner(track, 3)

		local fill = Instance.new("Frame")
		fill.Size = UDim2.new(0, 0, 1, 0)
		fill.BackgroundColor3 = self.Hub.Theme.Accent
		fill.BorderSizePixel = 0
		fill.ZIndex = 5
		fill.Parent = track
		addCorner(fill, 3)

		local function setVal(newV, fireCb)
			if newV == nil then return val end
			local snapped = minVal + math.floor(((newV - minVal) / inc) + 0.5) * inc
			val = math.clamp(math.round(snapped * 1000) / 1000, minVal, maxVal)
			local alpha = (maxVal > minVal) and ((val - minVal) / (maxVal - minVal)) or 0
			fill.Size = UDim2.new(math.clamp(alpha, 0, 1), 0, 1, 0)
			valLbl.Text = tostring(val) .. suffix
			if fireCb and cfg.Callback then
				task.spawn(cfg.Callback, val)
			end
			return val
		end

		setVal(val, false)

		local sliding = false
		local function updateFromX(xPos)
			local rel = math.clamp((xPos - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
			setVal(minVal + rel * (maxVal - minVal), true)
		end

		track.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				sliding = true
				updateFromX(input.Position.X)
			end
		end)

		UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				sliding = false
			end
		end)

		UserInputService.InputChanged:Connect(function(input)
			if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				updateFromX(input.Position.X)
			end
		end)

		table.insert(self.ThemeCallbacks, function(theme)
			row.BackgroundColor3 = theme.Surface
			lbl.TextColor3 = theme.Text
			valLbl.TextColor3 = theme.AccentGlow
			stroke.Color = theme.Border
			track.BackgroundColor3 = theme.SurfaceAlt
			fill.BackgroundColor3 = theme.Accent
		end)

		if cfg.Flag then
			self.Hub.Flags[cfg.Flag] = function(v)
				if v == nil then return val end
				setVal(v, true)
			end
		end

		return {
			Set = function(_, v) setVal(v, true) end,
			Get = function() return val end,
		}
	end

	function tabObj:CreateDropdown(cfg)
		cfg = cfg or {}
		local options = cfg.Options or {}
		local selected = cfg.CurrentOption or cfg.Default or options[1] or ""
		local open = false

		local container = Instance.new("Frame")
		container.Size = UDim2.new(1, 0, 0, 38)
		container.BackgroundColor3 = self.Hub.Theme.Surface
		container.BackgroundTransparency = 0.12
		container.ClipsDescendants = true
		container.ZIndex = 3
		container.Parent = self.Page
		addCorner(container, 7)
		addStroke(container, self.Hub.Theme.Border, 1, 0.35)

		local headerBtn = Instance.new("TextButton")
		headerBtn.Size = UDim2.new(1, 0, 0, 38)
		headerBtn.BackgroundTransparency = 1
		headerBtn.Text = (cfg.Name or "Dropdown") .. ": " .. tostring(selected)
		headerBtn.TextColor3 = self.Hub.Theme.Text
		headerBtn.TextSize = 12
		headerBtn.Font = Enum.Font.GothamMedium
		headerBtn.TextXAlignment = Enum.TextXAlignment.Left
		headerBtn.ZIndex = 4
		headerBtn.Parent = container

		local hPad = Instance.new("UIPadding")
		hPad.PaddingLeft = UDim.new(0, 12)
		hPad.PaddingRight = UDim.new(0, 12)
		hPad.Parent = headerBtn

		local listHolder = Instance.new("Frame")
		listHolder.Size = UDim2.new(1, -16, 0, #options * 28)
		listHolder.Position = UDim2.new(0, 8, 0, 42)
		listHolder.BackgroundTransparency = 1
		listHolder.ZIndex = 4
		listHolder.Parent = container

		local dLayout = Instance.new("UIListLayout")
		dLayout.Padding = UDim.new(0, 4)
		dLayout.Parent = listHolder

		local function setSelected(opt, fireCb)
			if opt == nil then return selected end
			selected = opt
			headerBtn.Text = (cfg.Name or "Dropdown") .. ": " .. tostring(selected)
			if fireCb and cfg.Callback then
				task.spawn(cfg.Callback, selected)
			end
			return selected
		end

		for _, opt in ipairs(options) do
			local oBtn = Instance.new("TextButton")
			oBtn.Size = UDim2.new(1, 0, 0, 24)
			oBtn.BackgroundColor3 = self.Hub.Theme.SurfaceAlt
			oBtn.Text = tostring(opt)
			oBtn.TextColor3 = self.Hub.Theme.Text
			oBtn.TextSize = 11
			oBtn.Font = Enum.Font.Gotham
			oBtn.ZIndex = 5
			oBtn.Parent = listHolder
			addCorner(oBtn, 5)

			oBtn.MouseButton1Click:Connect(function()
				setSelected(opt, true)
				open = false
				container.Size = UDim2.new(1, 0, 0, 38)
			end)
		end

		headerBtn.MouseButton1Click:Connect(function()
			open = not open
			container.Size = UDim2.new(1, 0, 0, open and (48 + #options * 28) or 38)
		end)

		if cfg.Flag then
			self.Hub.Flags[cfg.Flag] = function(v)
				if v == nil then return selected end
				setSelected(v, true)
			end
		end

		return {
			Set = function(_, v) setSelected(v, true) end,
			Get = function() return selected end,
		}
	end

	function tabObj:CreateInput(cfg)
		cfg = cfg or {}
		local currentText = cfg.CurrentValue or cfg.Default or ""

		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, 0, 0, 38)
		row.BackgroundColor3 = self.Hub.Theme.Surface
		row.BackgroundTransparency = 0.12
		row.ZIndex = 3
		row.Parent = self.Page
		addCorner(row, 7)
		addStroke(row, self.Hub.Theme.Border, 1, 0.35)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(0.45, -12, 1, 0)
		lbl.Position = UDim2.new(0, 12, 0, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = cfg.Name or "Input"
		lbl.TextColor3 = self.Hub.Theme.Text
		lbl.TextSize = 12
		lbl.Font = Enum.Font.GothamMedium
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.ZIndex = 4
		lbl.Parent = row

		local box = Instance.new("TextBox")
		box.Size = UDim2.new(0.55, -12, 0, 26)
		box.Position = UDim2.new(0.45, 0, 0.5, -13)
		box.BackgroundColor3 = self.Hub.Theme.SurfaceAlt
		box.Text = currentText
		box.PlaceholderText = cfg.PlaceholderText or "Ketik nilai..."
		box.TextColor3 = self.Hub.Theme.Text
		box.PlaceholderColor3 = self.Hub.Theme.SubText
		box.TextSize = 11
		box.Font = Enum.Font.Gotham
		box.ClearTextOnFocus = cfg.RemoveTextAfterFocusLost or false
		box.ZIndex = 4
		box.Parent = row
		addCorner(box, 6)

		box.FocusLost:Connect(function(enterPressed)
			currentText = box.Text
			if cfg.Callback then
				task.spawn(cfg.Callback, currentText, enterPressed)
			end
		end)

		if cfg.Flag then
			self.Hub.Flags[cfg.Flag] = function(v)
				if v == nil then return currentText end
				currentText = tostring(v)
				box.Text = currentText
				if cfg.Callback then
					task.spawn(cfg.Callback, currentText, false)
				end
			end
		end

		return {
			Set = function(_, v)
				currentText = tostring(v)
				box.Text = currentText
			end,
			Get = function() return currentText end,
		}
	end

	function tabObj:CreateKeybind(cfg)
		cfg = cfg or {}
		local key = cfg.CurrentKeybind or cfg.Default or Enum.KeyCode.F
		local listening = false

		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, 0, 0, 38)
		row.BackgroundColor3 = self.Hub.Theme.Surface
		row.BackgroundTransparency = 0.12
		row.ZIndex = 3
		row.Parent = self.Page
		addCorner(row, 7)
		addStroke(row, self.Hub.Theme.Border, 1, 0.35)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(0.65, -12, 1, 0)
		lbl.Position = UDim2.new(0, 12, 0, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = cfg.Name or "Keybind"
		lbl.TextColor3 = self.Hub.Theme.Text
		lbl.TextSize = 12
		lbl.Font = Enum.Font.GothamMedium
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.ZIndex = 4
		lbl.Parent = row

		local kBtn = Instance.new("TextButton")
		kBtn.Size = UDim2.new(0, 88, 0, 26)
		kBtn.Position = UDim2.new(1, -98, 0.5, -13)
		kBtn.BackgroundColor3 = self.Hub.Theme.SurfaceAlt
		kBtn.Text = typeof(key) == "EnumItem" and key.Name or tostring(key)
		kBtn.TextColor3 = self.Hub.Theme.AccentGlow
		kBtn.TextSize = 11
		kBtn.Font = Enum.Font.GothamBold
		kBtn.ZIndex = 4
		kBtn.Parent = row
		addCorner(kBtn, 6)

		kBtn.MouseButton1Click:Connect(function()
			listening = true
			kBtn.Text = "..."
		end)

		local conn = UserInputService.InputBegan:Connect(function(input, gp)
			if listening and input.UserInputType == Enum.UserInputType.Keyboard then
				listening = false
				key = input.KeyCode
				kBtn.Text = key.Name
				if cfg.Callback then
					task.spawn(cfg.Callback, key)
				end
			elseif not gp and typeof(key) == "EnumItem" and input.KeyCode == key then
				if cfg.Callback then
					task.spawn(cfg.Callback, key)
				end
			end
		end)
		table.insert(self.Hub.Connections, conn)

		if cfg.Flag then
			self.Hub.Flags[cfg.Flag] = function(v)
				if v == nil then return key end
				key = v
				kBtn.Text = typeof(key) == "EnumItem" and key.Name or tostring(key)
			end
		end

		return {
			Set = function(_, v)
				key = v
				kBtn.Text = typeof(key) == "EnumItem" and key.Name or tostring(key)
			end,
			Get = function() return key end,
		}
	end

	function tabObj:CreateColorPicker(cfg)
		cfg = cfg or {}
		local col = cfg.Color or cfg.Default or Color3.fromRGB(78, 145, 255)
		local palette = {
			Color3.fromRGB(78, 145, 255),
			Color3.fromRGB(38, 196, 138),
			Color3.fromRGB(235, 76, 106),
			Color3.fromRGB(245, 178, 58),
			Color3.fromRGB(168, 108, 255),
			Color3.fromRGB(238, 243, 252),
		}
		local idx = 1

		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, 0, 0, 38)
		row.BackgroundColor3 = self.Hub.Theme.Surface
		row.BackgroundTransparency = 0.12
		row.ZIndex = 3
		row.Parent = self.Page
		addCorner(row, 7)
		addStroke(row, self.Hub.Theme.Border, 1, 0.35)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(0.7, -12, 1, 0)
		lbl.Position = UDim2.new(0, 12, 0, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = cfg.Name or "Color Picker"
		lbl.TextColor3 = self.Hub.Theme.Text
		lbl.TextSize = 12
		lbl.Font = Enum.Font.GothamMedium
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.ZIndex = 4
		lbl.Parent = row

		local swatch = Instance.new("TextButton")
		swatch.Size = UDim2.new(0, 48, 0, 24)
		swatch.Position = UDim2.new(1, -58, 0.5, -12)
		swatch.BackgroundColor3 = col
		swatch.Text = ""
		swatch.ZIndex = 4
		swatch.Parent = row
		addCorner(swatch, 6)
		addStroke(swatch, self.Hub.Theme.Text, 1, 0.5)

		local function setColor(newCol, fireCb)
			if newCol == nil then return col end
			col = newCol
			swatch.BackgroundColor3 = col
			if fireCb and cfg.Callback then
				task.spawn(cfg.Callback, col)
			end
			return col
		end

		swatch.MouseButton1Click:Connect(function()
			idx = (idx % #palette) + 1
			setColor(palette[idx], true)
		end)

		if cfg.Flag then
			self.Hub.Flags[cfg.Flag] = function(v)
				if v == nil then return col end
				setColor(v, true)
			end
		end

		return {
			Set = function(_, v) setColor(v, true) end,
			Get = function() return col end,
		}
	end

	return tabObj
end

-- Rayfield-Compatible Wrapper Table
local RayfieldAdapter = {}

function RayfieldAdapter:CreateWindow(cfg)
	cfg = cfg or {}
	local hub = Yonohub.new({
		Title = cfg.Name or "Yonohub",
		Subtitle = cfg.Subtitle or (cfg.LoadingTitle and tostring(cfg.LoadingTitle)) or "UI Library",
		Theme = cfg.Theme or "Midnight",
		ToggleKey = cfg.ToggleKeybind or Enum.KeyCode.RightControl,
		ConfigFolder = (type(cfg.ConfigurationSaving) == "table" and cfg.ConfigurationSaving.FolderName) or "YonohubConfigs",
		ConfigFile = (type(cfg.ConfigurationSaving) == "table" and cfg.ConfigurationSaving.FileName) or "default",
	})

	local windowProxy = {
		_Hub = hub,
		Tabs = {},
	}

	function windowProxy:CreateTab(name)
		local tab = hub:CreateTab(name)
		local tabProxy = {
			_Tab = tab,
		}

		function tabProxy:CreateSection(secName)
			return tab:CreateSection(secName)
		end
		function tabProxy:CreateButton(opts)
			return tab:CreateButton(opts)
		end
		function tabProxy:CreateToggle(opts)
			return tab:CreateToggle(opts)
		end
		function tabProxy:CreateSlider(opts)
			return tab:CreateSlider(opts)
		end
		function tabProxy:CreateDropdown(opts)
			return tab:CreateDropdown(opts)
		end
		function tabProxy:CreateInput(opts)
			return tab:CreateInput(opts)
		end
		function tabProxy:CreateKeybind(opts)
			return tab:CreateKeybind(opts)
		end
		function tabProxy:CreateColorPicker(opts)
			return tab:CreateColorPicker(opts)
		end

		table.insert(self.Tabs, tabProxy)
		return tabProxy
	end

	return windowProxy
end

function RayfieldAdapter:Notify(opts)
	local tmp = Yonohub.new({ Title = opts and opts.Title or "Info" })
	tmp:Notify(opts)
	task.delay((opts and opts.Duration or 3.5) + 0.5, function()
		tmp:Destroy()
	end)
end

function RayfieldAdapter:LoadConfiguration(windowProxy)
	if windowProxy and windowProxy._Hub then
		return windowProxy._Hub:LoadConfig()
	end
	return false
end

function RayfieldAdapter:Destroy(windowProxy)
	if windowProxy and windowProxy._Hub then
		windowProxy._Hub:Destroy()
	end
end

return RayfieldAdapter
