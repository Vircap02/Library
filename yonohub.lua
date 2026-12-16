local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Stats = game:GetService("Stats")
local VirtualUser = game:GetService("VirtualUser")

local SimpleAutoGui = {}
SimpleAutoGui.__index = SimpleAutoGui

local DefaultTheme = {
	PanelBg = Color3.fromRGB(18, 20, 26),
	HeaderBg = Color3.fromRGB(25, 28, 36),
	RowBg = Color3.fromRGB(27, 31, 40),
	Shadow = Color3.fromRGB(12, 13, 17),
	Stroke = Color3.fromRGB(76, 88, 114),
	TextMain = Color3.fromRGB(240, 244, 250),
	TextMuted = Color3.fromRGB(150, 160, 178),
	OffBg = Color3.fromRGB(36, 40, 52),
	OffStroke = Color3.fromRGB(98, 110, 138),
	Accent = Color3.fromRGB(88, 138, 255),
}

local ColorThemes = {
	Default = {
		Accent = Color3.fromRGB(88, 138, 255),
		PanelBg = Color3.fromRGB(18, 20, 26),
		HeaderBg = Color3.fromRGB(25, 28, 36),
		RowBg = Color3.fromRGB(27, 31, 40),
		Stroke = Color3.fromRGB(76, 88, 114),
	},
	Aurora = {
		Accent = Color3.fromRGB(16, 185, 129),
		PanelBg = Color3.fromRGB(16, 24, 28),
		HeaderBg = Color3.fromRGB(21, 32, 37),
		RowBg = Color3.fromRGB(24, 37, 43),
		Stroke = Color3.fromRGB(68, 108, 124),
	},
	Senja = {
		Accent = Color3.fromRGB(249, 115, 22),
		PanelBg = Color3.fromRGB(28, 19, 24),
		HeaderBg = Color3.fromRGB(36, 24, 30),
		RowBg = Color3.fromRGB(42, 28, 35),
		Stroke = Color3.fromRGB(124, 78, 96),
	},
	Lautan = {
		Accent = Color3.fromRGB(34, 211, 238),
		PanelBg = Color3.fromRGB(15, 23, 36),
		HeaderBg = Color3.fromRGB(20, 31, 48),
		RowBg = Color3.fromRGB(24, 37, 56),
		Stroke = Color3.fromRGB(70, 104, 148),
	},
	Neon = {
		Accent = Color3.fromRGB(170, 100, 255),
		PanelBg = Color3.fromRGB(22, 18, 32),
		HeaderBg = Color3.fromRGB(29, 24, 42),
		RowBg = Color3.fromRGB(34, 28, 49),
		Stroke = Color3.fromRGB(104, 86, 148),
	},
}

local ThemeOrder = { "Default", "Aurora", "Senja", "Lautan", "Neon" }
local FpsPresets = { 60, 120, 240, 0 }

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
	s.Thickness = thickness or 1.2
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

local function scaleColor(color, factor)
	return Color3.new(
		math.clamp(color.R * factor, 0, 1),
		math.clamp(color.G * factor, 0, 1),
		math.clamp(color.B * factor, 0, 1)
	)
end

local function lightenColor(color, amount)
	return Color3.new(
		math.clamp(color.R + (1 - color.R) * amount, 0, 1),
		math.clamp(color.G + (1 - color.G) * amount, 0, 1),
		math.clamp(color.B + (1 - color.B) * amount, 0, 1)
	)
end

-- Efek bounce tekan & lepas pada tombol (0.85x saat down, pantulan Bounce saat up)
local function attachButtonBounce(btn, opts)
	if not btn or not btn:IsA("GuiButton") then return end
	opts = opts or {}
	local mult = opts.ScaleMultiplier or 0.85
	local downColor = opts.DownColor or Color3.fromRGB(42, 46, 62)
	local getReleaseColor = opts.GetReleaseColor or function() return btn.BackgroundColor3 end
	local lipInst = opts.Lip

	local origSize = btn.Size
	local pressedSize = UDim2.new(
		origSize.X.Scale * mult,
		origSize.X.Offset * mult,
		origSize.Y.Scale * mult,
		origSize.Y.Offset * mult
	)

	local isPressed = false

	btn.MouseButton1Down:Connect(function()
		if not btn.Parent then return end
		isPressed = true
		TweenService:Create(
			btn,
			TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{
				Size = pressedSize,
				BackgroundColor3 = downColor,
			}
		):Play()

		if lipInst and lipInst.Parent then
			TweenService:Create(
				lipInst,
				TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ BackgroundTransparency = 0.7 }
			):Play()
		end
	end)

	local function releaseBounce()
		if not isPressed then return end
		isPressed = false
		if not btn.Parent then return end
		local targetColor = getReleaseColor() or Color3.fromRGB(28, 30, 40)
		TweenService:Create(
			btn,
			TweenInfo.new(0.35, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out),
			{
				Size = origSize,
				BackgroundColor3 = targetColor,
			}
		):Play()

		if lipInst and lipInst.Parent then
			TweenService:Create(
				lipInst,
				TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ BackgroundTransparency = 0.15 }
			):Play()
		end
	end

	btn.MouseButton1Up:Connect(releaseBounce)
	btn.MouseLeave:Connect(releaseBounce)
end

local function bounceButton(btn, downScale, lipInst)
	if not btn or not btn.Parent then return end
	local scaleInst = btn:FindFirstChildOfClass("UIScale")
	if not scaleInst then
		scaleInst = Instance.new("UIScale")
		scaleInst.Scale = 1
		scaleInst.Parent = btn
	end
	scaleInst.Scale = downScale or 0.85
	tween(scaleInst, { Scale = 1 }, 0.35, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out)

	if lipInst and lipInst.Parent then
		tween(lipInst, { BackgroundTransparency = 0.7 }, 0.08)
		task.delay(0.1, function()
			if lipInst and lipInst.Parent then
				tween(lipInst, { BackgroundTransparency = 0.15 }, 0.2)
			end
		end)
	end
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

local function applyFpsCap(capValue)
	local num = tonumber(capValue) or 0
	local target = (num <= 0) and 0 or math.clamp(num, 15, 999)
	local applied = false
	if type(setfpscap) == "function" then
		local ok = pcall(setfpscap, target)
		if ok then
			applied = true
		end
	end
	return applied, target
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

local function computeDevicePanelSize(vp, scaleVal, minW, maxW, minH, maxH)
	local s = (scaleVal and scaleVal > 0) and scaleVal or 1
	local usableW = (vp.X - 24) / s
	local usableH = (vp.Y - 36) / s

	local isSmallScreen = vp.X < 760 or vp.Y < 500
	local baseW = isSmallScreen and math.min(256, usableW * 0.78) or math.min(284, usableW * 0.42)
	local baseH = isSmallScreen and math.min(250, usableH * 0.72) or math.min(310, usableH * 0.65)

	local clampedMaxW = math.max(minW, math.min(maxW, usableW))
	local clampedMaxH = math.max(minH, math.min(maxH, usableH))

	local finalW = math.clamp(math.floor(baseW + 0.5), minW, clampedMaxW)
	local finalH = math.clamp(math.floor(baseH + 0.5), minH, clampedMaxH)
	return finalW, finalH
end

local function createRippleClip(parent)
	local clip = Instance.new("Frame")
	clip.Name = "RippleClip"
	clip.Size = UDim2.fromScale(1, 1)
	clip.Position = UDim2.new()
	clip.BackgroundTransparency = 1
	clip.BorderSizePixel = 0
	clip.ClipsDescendants = true
	clip.ZIndex = 3
	clip.Parent = parent
	addCorner(clip, 9)
	return clip
end

local function createSlim3DToggleButton(parent, width, height, pos)
	local lip = Instance.new("Frame")
	lip.Name = "Button3DLip"
	lip.Size = UDim2.fromOffset(width, height)
	lip.Position = UDim2.new(pos.X.Scale, pos.X.Offset, pos.Y.Scale, pos.Y.Offset + 3)
	lip.BackgroundColor3 = scaleColor(DefaultTheme.Accent, 0.45)
	lip.BackgroundTransparency = 0.15
	lip.BorderSizePixel = 0
	lip.ZIndex = 5
	lip.Parent = parent
	addCorner(lip, 7)

	local btn = Instance.new("TextButton")
	btn.Name = "ToggleButton3D"
	btn.Size = UDim2.fromOffset(width, height)
	btn.Position = pos
	btn.BorderSizePixel = 0
	btn.TextColor3 = DefaultTheme.TextMain
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 11
	btn.AutoButtonColor = false
	btn.ZIndex = 7
	btn.Parent = parent
	addCorner(btn, 7)
	local stroke = addStroke(btn, lightenColor(DefaultTheme.OffStroke, 0.35), 1.4)

	local topHighlight = Instance.new("Frame")
	topHighlight.Name = "TopBevel"
	topHighlight.Size = UDim2.new(1, -8, 0, 2)
	topHighlight.Position = UDim2.fromOffset(4, 2)
	topHighlight.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	topHighlight.BackgroundTransparency = 0.88
	topHighlight.BorderSizePixel = 0
	topHighlight.ZIndex = 6
	topHighlight.Parent = btn
	addCorner(topHighlight, 2)

	return btn, stroke, lip, topHighlight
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
	local footerText = "Yonohub"
	local showFooter = options.ShowFooter ~= false
	local mainTabName = options.MainTabName or "Main"
	local settingTabName = options.SettingTabName or options.ThemeTabName or "Setting"
	local toggleKey = options.ToggleKey or Enum.KeyCode.RightShift
	local saveThemeEnabled = options.SaveTheme ~= false
	local savePositionEnabled = options.SavePosition ~= false
	local saveKey = options.SaveKey or tostring(game.PlaceId)
	local autoFitHeight = options.AutoFitHeight == true
	local sideLightsEnabled = options.SideLights ~= false
	local antiAfkEnabled = true
	local lowGfxEnabled = options.LowGraphics == true
	local currentFpsCap = tonumber(options.FpsCap) or 0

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
		if type(savedData.LowGraphics) == "boolean" then
			lowGfxEnabled = savedData.LowGraphics
		end
		if type(savedData.FpsCap) == "number" then
			currentFpsCap = savedData.FpsCap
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

	local isDestroyed = false
	local startClock = os.clock()
	local minWidth = 220
	local maxWidth = 560
	local minExpandedHeight = options.MinHeight or 170
	local maxExpandedHeight = options.MaxHeight or 660

	local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
	local initialScale = math.clamp(math.min(1, (viewport.Y - 60) / 260), 0.75, 1.05)
	local deviceW, deviceH = computeDevicePanelSize(viewport, initialScale, minWidth, maxWidth, minExpandedHeight, maxExpandedHeight)

	local panelWidth = options.Width and math.clamp(options.Width, minWidth, maxWidth) or deviceW
	local headerHeight = 42
	local tabBarHeight = 28
	local liveBarHeight = 20
	local footerHeight = showFooter and 18 or 0
	local contentPadTop = 8
	local contentPadBottom = 8
	local profileHeight = showProfile and 46 or 0
	local baseMinHeight = headerHeight

	local mainContentHeight = 46
	local settingContentHeight = 82 + 6 + 38 + 6 + 38 + 6 + 32 + 6 + 32 + 6 + 32 + 6 + 32
	local activeTabIndex = 1
	local manualResizeActive = false

	local function getLiveBarSpace()
		return showLiveStats and (liveBarHeight + 5) or 0
	end

	local function getFooterSpace()
		return showFooter and (footerHeight + 4) or 0
	end

	local function computeFittedHeight()
		local activePageHeight = (activeTabIndex == 2) and settingContentHeight or mainContentHeight
		local total = headerHeight
			+ contentPadTop
			+ getLiveBarSpace()
			+ tabBarHeight
			+ 8
			+ activePageHeight
			+ profileHeight
			+ getFooterSpace()
			+ contentPadBottom
		return math.clamp(total, minExpandedHeight, maxExpandedHeight)
	end

	local currentExpandedHeight = options.Height and math.clamp(options.Height, minExpandedHeight, maxExpandedHeight) or deviceH
	local isMinimized = false

	local defaultPos = options.Position or UDim2.fromOffset(14, math.max(14, math.floor((viewport.Y - currentExpandedHeight * initialScale) * 0.2)))
	if savePositionEnabled and savedData and type(savedData.PosXScale) == "number" and type(savedData.PosXOffset) == "number" and type(savedData.PosYScale) == "number" and type(savedData.PosYOffset) == "number" then
		defaultPos = UDim2.new(savedData.PosXScale, savedData.PosXOffset, savedData.PosYScale, savedData.PosYOffset)
	end

	local defaultFloatPos = options.FloatingPosition or UDim2.new(1, -54, 0.42, 0)
	if savePositionEnabled and savedData and type(savedData.FloatXScale) == "number" and type(savedData.FloatXOffset) == "number" and type(savedData.FloatYScale) == "number" and type(savedData.FloatYOffset) == "number" then
		defaultFloatPos = UDim2.new(savedData.FloatXScale, savedData.FloatXOffset, savedData.FloatYScale, savedData.FloatYOffset)
	end

	local root = Instance.new("Frame")
	root.Name = "RootPanel"
	root.Size = UDim2.fromOffset(panelWidth, currentExpandedHeight)
	root.Position = defaultPos
	root.BackgroundTransparency = 1
	root.Parent = gui

	local uiScale = Instance.new("UIScale")
	uiScale.Scale = initialScale
	uiScale.Parent = root

	local floatBtnRef = nil
	local frame = nil

	local function enforceDeviceBounds()
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local s = uiScale.Scale > 0 and uiScale.Scale or 1

		local maxFitW = math.max(140, (vp.X - 16) / s)
		local maxFitH = math.max(headerHeight + 20, (vp.Y - 16) / s)

		if panelWidth > maxFitW then
			panelWidth = math.floor(maxFitW)
		end
		if not isMinimized and currentExpandedHeight > maxFitH then
			currentExpandedHeight = math.floor(maxFitH)
		end

		local targetH = isMinimized and baseMinHeight or currentExpandedHeight
		root.Size = UDim2.fromOffset(panelWidth, targetH)
		if frame and not isMinimized then
			frame.Size = UDim2.fromScale(1, 1)
		end

		local w = root.Size.X.Offset * s
		local h = root.Size.Y.Offset * s
		local absX = root.Position.X.Scale * vp.X + root.Position.X.Offset
		local absY = root.Position.Y.Scale * vp.Y + root.Position.Y.Offset
		local clampedX = math.clamp(absX, 8, math.max(8, vp.X - w - 8))
		local clampedY = math.clamp(absY, 8, math.max(8, vp.Y - h - 8))
		if math.abs(clampedX - absX) > 0.5 or math.abs(clampedY - absY) > 0.5 then
			root.Position = UDim2.fromOffset(clampedX, clampedY)
		end
	end

	local function clampRootToViewport()
		enforceDeviceBounds()
	end

	local function clampFloatToViewport()
		if not floatBtnRef then return end
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local w = floatBtnRef.AbsoluteSize.X > 0 and floatBtnRef.AbsoluteSize.X or 42
		local h = floatBtnRef.AbsoluteSize.Y > 0 and floatBtnRef.AbsoluteSize.Y or 42
		local absX = floatBtnRef.Position.X.Scale * vp.X + floatBtnRef.Position.X.Offset
		local absY = floatBtnRef.Position.Y.Scale * vp.Y + floatBtnRef.Position.Y.Offset
		local clampedX = math.clamp(absX, 6, math.max(6, vp.X - w - 6))
		local clampedY = math.clamp(absY, 6, math.max(6, vp.Y - h - 6))
		if math.abs(clampedX - absX) > 0.5 or math.abs(clampedY - absY) > 0.5 then
			floatBtnRef.Position = UDim2.fromOffset(clampedX, clampedY)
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

	frame = Instance.new("Frame")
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

	local liveBadge = Instance.new("Frame")
	liveBadge.Name = "LiveBadge"
	liveBadge.Size = UDim2.fromOffset(42, 18)
	liveBadge.Position = UDim2.new(1, -83, 0.5, -9)
	liveBadge.BackgroundColor3 = initialState and DefaultTheme.Accent or DefaultTheme.RowBg
	liveBadge.BorderSizePixel = 0
	liveBadge.ZIndex = 6
	liveBadge.Parent = headerBar
	addCorner(liveBadge, 6)
	local liveBadgeStroke = addStroke(liveBadge, initialState and lightenColor(DefaultTheme.Accent, 0.35) or DefaultTheme.Stroke, 1.2)

	local liveDot = Instance.new("Frame")
	liveDot.Size = UDim2.fromOffset(6, 6)
	liveDot.Position = UDim2.fromOffset(6, 6)
	liveDot.BackgroundColor3 = initialState and lightenColor(DefaultTheme.Accent, 0.65) or DefaultTheme.TextMuted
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
	minimizeBtn.AutoButtonColor = false
	minimizeBtn.ZIndex = 6
	minimizeBtn.Parent = headerBar
	addCorner(minimizeBtn, 7)
	local minimizeBtnStroke = addStroke(minimizeBtn, lightenColor(DefaultTheme.Stroke, 0.2), 1.3)

	attachButtonBounce(minimizeBtn, {
		ScaleMultiplier = 0.85,
		DownColor = Color3.fromRGB(42, 46, 62),
		GetReleaseColor = function()
			return minimizeBtn.BackgroundColor3
		end,
	})

	minimizeBtn.MouseEnter:Connect(function()
		tween(minimizeBtnStroke, { Color = accentBar.BackgroundColor3 }, 0.14)
	end)
	minimizeBtn.MouseLeave:Connect(function()
		tween(minimizeBtnStroke, { Color = lightenColor(DefaultTheme.Stroke, 0.2) }, 0.14)
	end)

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
	addStroke(liveStatsBar, DefaultTheme.Stroke, 1.2)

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
		addStroke(b, lightenColor(DefaultTheme.Stroke, 0.25), 1.3)
		attachButtonBounce(b, {
			ScaleMultiplier = 0.85,
			DownColor = Color3.fromRGB(42, 46, 62),
			GetReleaseColor = function()
				return b.BackgroundColor3
			end,
		})
		return b
	end

	local mainTabBtn = makeTabButton(mainTabName, 1)
	local settingTabBtn = makeTabButton(settingTabName, 2)

	local pageTopOffset = getLiveBarSpace() + tabBarHeight + 8
	local pageBottomReserve = (showProfile and (profileHeight + 4) or 0) + getFooterSpace()
	local pageOffsetBottom = pageTopOffset + pageBottomReserve

	local function applyPageStrokePadding(scrollFrame)
		local p = Instance.new("UIPadding")
		p.PaddingTop = UDim.new(0, 2)
		p.PaddingLeft = UDim.new(0, 2)
		p.PaddingRight = UDim.new(0, 4)
		p.PaddingBottom = UDim.new(0, 5)
		p.Parent = scrollFrame
	end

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
	applyPageStrokePadding(mainPage)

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
	applyPageStrokePadding(settingPage)

	local settingList = Instance.new("UIListLayout")
	settingList.FillDirection = Enum.FillDirection.Vertical
	settingList.Padding = UDim.new(0, 6)
	settingList.SortOrder = Enum.SortOrder.LayoutOrder
	settingList.Parent = settingPage

	local currentThemeName = "Default"
	local currentAccentColor = DefaultTheme.Accent
	local currentStrokeColor = DefaultTheme.Stroke
	local currentRowBgColor = DefaultTheme.RowBg
	local currentHeaderBgColor = DefaultTheme.HeaderBg
	local currentTransparencyPercent = 0
	local toggleStyleEntries = {}
	local rowStrokesList = {}

	local function styleToggleState(entry, isOn)
		local offBg = currentHeaderBgColor or DefaultTheme.OffBg
		local offStroke = lightenColor(currentStrokeColor or DefaultTheme.OffStroke, 0.35)
		local onBg = currentAccentColor
		local onStroke = lightenColor(currentAccentColor, 0.36)
		local onLip = scaleColor(currentAccentColor, 0.45)
		local offLip = scaleColor(offBg, 0.5)

		entry.btn.Text = isOn and entry.onText or entry.offText
		entry.btn.TextColor3 = DefaultTheme.TextMain
		entry.btn.BackgroundColor3 = isOn and onBg or offBg
		entry.stroke.Color = isOn and onStroke or offStroke
		entry.lip.BackgroundColor3 = isOn and onLip or offLip
		entry.lip.BackgroundTransparency = isOn and 0.12 or 0.35

		if entry.rowStroke then
			entry.rowStroke.Color = isOn and onStroke or lightenColor(currentStrokeColor or DefaultTheme.Stroke, 0.2)
		end
		if entry.glowStrip then
			entry.glowStrip.BackgroundColor3 = onStroke
			entry.glowStrip.BackgroundTransparency = isOn and 0.15 or 1
		end
	end

	local function refreshAllToggleThemes()
		for _, entry in ipairs(toggleStyleEntries) do
			styleToggleState(entry, entry.getActive())
		end
	end

	-- === ISI TAB 1: AUTO PLAY ROW ===
	local row = Instance.new("Frame")
	row.Name = "AutoPlayRow"
	row.Size = UDim2.new(1, -6, 0, 46)
	row.Position = UDim2.fromOffset(0, 0)
	row.BackgroundColor3 = DefaultTheme.RowBg
	row.BorderSizePixel = 0
	row.ClipsDescendants = false
	row.ZIndex = 4
	row.Parent = mainPage
	addCorner(row, 9)
	local mainRowStroke = addStroke(row, lightenColor(DefaultTheme.Stroke, 0.2), 1.2)
	table.insert(rowStrokesList, mainRowStroke)
	local mainRippleClip = createRippleClip(row)

	local mainGlowStrip = Instance.new("Frame")
	mainGlowStrip.Name = "MainGlowStrip"
	mainGlowStrip.Size = UDim2.new(0, 4, 1, -10)
	mainGlowStrip.Position = UDim2.fromOffset(4, 5)
	mainGlowStrip.BackgroundColor3 = lightenColor(DefaultTheme.Accent, 0.32)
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

	local btn, btnStroke, btnLip = createSlim3DToggleButton(row, 64, 26, UDim2.new(1, -74, 0.5, -14))

	-- === ISI TAB 2: SETTING ===
	local themeCard = Instance.new("Frame")
	themeCard.Name = "ThemeCard"
	themeCard.LayoutOrder = 1
	themeCard.Size = UDim2.new(1, -6, 0, 82)
	themeCard.BackgroundColor3 = DefaultTheme.RowBg
	themeCard.BorderSizePixel = 0
	themeCard.ZIndex = 4
	themeCard.Parent = settingPage
	addCorner(themeCard, 9)
	table.insert(rowStrokesList, addStroke(themeCard, lightenColor(DefaultTheme.Stroke, 0.2), 1.2))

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
	activeThemeBadge.Text = "Active: Default"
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
	nextThemeBtn.AutoButtonColor = false
	nextThemeBtn.ZIndex = 5
	nextThemeBtn.Parent = themeCard
	addCorner(nextThemeBtn, 6)
	local nextThemeBtnStroke = addStroke(nextThemeBtn, lightenColor(DefaultTheme.Accent, 0.35), 1.3)
	attachButtonBounce(nextThemeBtn, {
		ScaleMultiplier = 0.85,
		DownColor = Color3.fromRGB(42, 46, 62),
		GetReleaseColor = function()
			return currentAccentColor
		end,
	})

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
	local chipStrokes = {}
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
		chipStrokes[tName] = addStroke(cBtn, lightenColor(DefaultTheme.Stroke, 0.25), 1.3)
		chipButtons[tName] = cBtn
		attachButtonBounce(cBtn, {
			ScaleMultiplier = 0.85,
			DownColor = Color3.fromRGB(42, 46, 62),
			GetReleaseColor = function()
				return cBtn.BackgroundColor3
			end,
		})
	end

	local opacityCard = Instance.new("Frame")
	opacityCard.Name = "OpacityCard"
	opacityCard.LayoutOrder = 2
	opacityCard.Size = UDim2.new(1, -6, 0, 38)
	opacityCard.BackgroundColor3 = DefaultTheme.RowBg
	opacityCard.BorderSizePixel = 0
	opacityCard.ZIndex = 4
	opacityCard.Parent = settingPage
	addCorner(opacityCard, 8)
	table.insert(rowStrokesList, addStroke(opacityCard, lightenColor(DefaultTheme.Stroke, 0.2), 1.2))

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
	miscCard.Size = UDim2.new(1, -6, 0, 38)
	miscCard.BackgroundColor3 = DefaultTheme.RowBg
	miscCard.BorderSizePixel = 0
	miscCard.ZIndex = 4
	miscCard.Parent = settingPage
	addCorner(miscCard, 8)
	table.insert(rowStrokesList, addStroke(miscCard, lightenColor(DefaultTheme.Stroke, 0.2), 1.2))

	local function makeSettingActionBtn(parent, name, size, pos, text, bgColor, strokeColor)
		local b = Instance.new("TextButton")
		b.Name = name
		b.Size = size
		b.Position = pos
		b.BackgroundColor3 = bgColor
		b.Text = text
		b.TextColor3 = DefaultTheme.TextMain
		b.Font = Enum.Font.GothamBold
		b.TextSize = 10
		b.BorderSizePixel = 0
		b.AutoButtonColor = false
		b.ZIndex = 5
		b.Parent = parent
		addCorner(b, 6)
		local s = addStroke(b, strokeColor, 1.3)
		attachButtonBounce(b, {
			ScaleMultiplier = 0.85,
			DownColor = Color3.fromRGB(42, 46, 62),
			GetReleaseColor = function()
				return b.BackgroundColor3
			end,
		})
		return b, s
	end

	local toastToggleBtn, toastToggleStroke = makeSettingActionBtn(
		miscCard,
		"ToastToggleBtn",
		UDim2.new(0.5, -11, 0, 24),
		UDim2.fromOffset(8, 7),
		"Toast: " .. (showToast and "ON" or "OFF"),
		DefaultTheme.HeaderBg,
		lightenColor(DefaultTheme.Stroke, 0.25)
	)

	local floatToggleBtn, floatToggleStroke = makeSettingActionBtn(
		miscCard,
		"FloatToggleBtn",
		UDim2.new(0.5, -11, 0, 24),
		UDim2.new(0.5, 3, 0, 7),
		"Float Btn: " .. (showFloatingButton and "ON" or "OFF"),
		DefaultTheme.HeaderBg,
		lightenColor(DefaultTheme.Stroke, 0.25)
	)

	local extraSettingCard = Instance.new("Frame")
	extraSettingCard.Name = "ExtraSettingCard"
	extraSettingCard.LayoutOrder = 4
	extraSettingCard.Size = UDim2.new(1, -6, 0, 32)
	extraSettingCard.BackgroundColor3 = DefaultTheme.RowBg
	extraSettingCard.BorderSizePixel = 0
	extraSettingCard.ZIndex = 4
	extraSettingCard.Parent = settingPage
	addCorner(extraSettingCard, 8)
	table.insert(rowStrokesList, addStroke(extraSettingCard, lightenColor(DefaultTheme.Stroke, 0.2), 1.2))

	local sideLightToggleBtn, sideLightToggleStroke = makeSettingActionBtn(
		extraSettingCard,
		"SideLightToggleBtn",
		UDim2.new(0.5, -11, 0, 22),
		UDim2.fromOffset(8, 5),
		"Side Light: " .. (sideLightsEnabled and "ON" or "OFF"),
		DefaultTheme.HeaderBg,
		lightenColor(DefaultTheme.Stroke, 0.25)
	)

	local resetSizeBtn, resetSizeStroke = makeSettingActionBtn(
		extraSettingCard,
		"ResetSizeBtn",
		UDim2.new(0.5, -11, 0, 22),
		UDim2.new(0.5, 3, 0, 5),
		"Reset Size",
		DefaultTheme.HeaderBg,
		lightenColor(DefaultTheme.Stroke, 0.25)
	)

	local gfxSettingCard = Instance.new("Frame")
	gfxSettingCard.Name = "GfxSettingCard"
	gfxSettingCard.LayoutOrder = 5
	gfxSettingCard.Size = UDim2.new(1, -6, 0, 32)
	gfxSettingCard.BackgroundColor3 = DefaultTheme.RowBg
	gfxSettingCard.BorderSizePixel = 0
	gfxSettingCard.ZIndex = 4
	gfxSettingCard.Parent = settingPage
	addCorner(gfxSettingCard, 8)
	table.insert(rowStrokesList, addStroke(gfxSettingCard, lightenColor(DefaultTheme.Stroke, 0.2), 1.2))

	local fpsCapBtn, fpsCapStroke = makeSettingActionBtn(
		gfxSettingCard,
		"FpsCapBtn",
		UDim2.new(0.5, -11, 0, 22),
		UDim2.fromOffset(8, 5),
		"FPS: " .. (currentFpsCap > 0 and tostring(currentFpsCap) or "Uncap"),
		DefaultTheme.HeaderBg,
		lightenColor(DefaultTheme.Stroke, 0.25)
	)

	local lowGfxBtn, lowGfxStroke = makeSettingActionBtn(
		gfxSettingCard,
		"LowGfxBtn",
		UDim2.new(0.5, -11, 0, 22),
		UDim2.new(0.5, 3, 0, 5),
		"Low GFX: " .. (lowGfxEnabled and "ON" or "OFF"),
		DefaultTheme.HeaderBg,
		lightenColor(DefaultTheme.Stroke, 0.25)
	)

	local statsSettingCard = Instance.new("Frame")
	statsSettingCard.Name = "StatsSettingCard"
	statsSettingCard.LayoutOrder = 6
	statsSettingCard.Size = UDim2.new(1, -6, 0, 32)
	statsSettingCard.BackgroundColor3 = DefaultTheme.RowBg
	statsSettingCard.BorderSizePixel = 0
	statsSettingCard.ZIndex = 4
	statsSettingCard.Parent = settingPage
	addCorner(statsSettingCard, 8)
	table.insert(rowStrokesList, addStroke(statsSettingCard, lightenColor(DefaultTheme.Stroke, 0.2), 1.2))

	local liveStatsToggleBtn, liveStatsToggleStroke = makeSettingActionBtn(
		statsSettingCard,
		"LiveStatsToggleBtn",
		UDim2.new(0.5, -11, 0, 22),
		UDim2.fromOffset(8, 5),
		"Stats: " .. (showLiveStats and "ON" or "OFF"),
		DefaultTheme.HeaderBg,
		lightenColor(DefaultTheme.Stroke, 0.25)
	)

	local unloadUiBtn, unloadUiStroke = makeSettingActionBtn(
		statsSettingCard,
		"UnloadUiBtn",
		UDim2.new(0.5, -11, 0, 22),
		UDim2.new(0.5, 3, 0, 5),
		"Unload UI",
		DefaultTheme.OffBg,
		lightenColor(DefaultTheme.OffStroke, 0.25)
	)

	local resetAllCard = Instance.new("Frame")
	resetAllCard.Name = "ResetAllCard"
	resetAllCard.LayoutOrder = 7
	resetAllCard.Size = UDim2.new(1, -6, 0, 32)
	resetAllCard.BackgroundColor3 = DefaultTheme.RowBg
	resetAllCard.BorderSizePixel = 0
	resetAllCard.ZIndex = 4
	resetAllCard.Parent = settingPage
	addCorner(resetAllCard, 8)
	table.insert(rowStrokesList, addStroke(resetAllCard, lightenColor(DefaultTheme.Stroke, 0.2), 1.2))

	local resetAllBtn, resetAllStroke = makeSettingActionBtn(
		resetAllCard,
		"ResetAllBtn",
		UDim2.new(1, -16, 0, 22),
		UDim2.fromOffset(8, 5),
		"Reset All Components",
		DefaultTheme.Accent,
		lightenColor(DefaultTheme.Accent, 0.35)
	)

	local settingUtilityButtons = {
		toastToggleBtn,
		floatToggleBtn,
		sideLightToggleBtn,
		resetSizeBtn,
		fpsCapBtn,
		lowGfxBtn,
		liveStatsToggleBtn,
	}
	local settingUtilityStrokes = {
		toastToggleStroke,
		floatToggleStroke,
		sideLightToggleStroke,
		resetSizeStroke,
		fpsCapStroke,
		lowGfxStroke,
		liveStatsToggleStroke,
	}

	local profileCard, avatarImg, avatarStroke
	if showProfile then
		profileCard = Instance.new("Frame")
		profileCard.Name = "UserProfile"
		profileCard.Size = UDim2.new(1, 0, 0, 40)
		profileCard.Position = UDim2.new(0, 0, 1, -(40 + getFooterSpace()))
		profileCard.BackgroundColor3 = DefaultTheme.RowBg
		profileCard.BorderSizePixel = 0
		profileCard.ZIndex = 4
		profileCard.Parent = content
		addCorner(profileCard, 8)
		table.insert(rowStrokesList, addStroke(profileCard, lightenColor(DefaultTheme.Stroke, 0.2), 1.2))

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
		avatarStroke = addStroke(avatarImg, DefaultTheme.Accent, 1.4)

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

	-- Footer bawah: "Yonohub" di pojok kiri bawah, "Anti AFK Active" di pojok kanan bawah
	local footerFrame, footerLabel, antiAfkNoteLabel
	if showFooter then
		footerFrame = Instance.new("Frame")
		footerFrame.Name = "FooterBar"
		footerFrame.Size = UDim2.new(1, 0, 0, footerHeight)
		footerFrame.Position = UDim2.new(0, 0, 1, -footerHeight)
		footerFrame.BackgroundTransparency = 1
		footerFrame.BorderSizePixel = 0
		footerFrame.ZIndex = 5
		footerFrame.Parent = content

		footerLabel = Instance.new("TextLabel")
		footerLabel.Name = "FooterWatermark"
		footerLabel.Size = UDim2.new(0.5, -4, 1, 0)
		footerLabel.Position = UDim2.fromOffset(0, 0)
		footerLabel.BackgroundTransparency = 1
		footerLabel.Text = footerText
		footerLabel.TextColor3 = DefaultTheme.TextMuted
		footerLabel.TextXAlignment = Enum.TextXAlignment.Left
		footerLabel.TextTruncate = Enum.TextTruncate.AtEnd
		footerLabel.Font = Enum.Font.GothamMedium
		footerLabel.TextSize = 9
		footerLabel.ZIndex = 6
		footerLabel.Parent = footerFrame

		antiAfkNoteLabel = Instance.new("TextLabel")
		antiAfkNoteLabel.Name = "AntiAfkStatusNote"
		antiAfkNoteLabel.Size = UDim2.new(0.5, -4, 1, 0)
		antiAfkNoteLabel.Position = UDim2.new(0.5, 4, 0, 0)
		antiAfkNoteLabel.BackgroundTransparency = 1
		antiAfkNoteLabel.Text = "Anti AFK Active"
		antiAfkNoteLabel.TextColor3 = lightenColor(DefaultTheme.Accent, 0.35)
		antiAfkNoteLabel.TextXAlignment = Enum.TextXAlignment.Right
		antiAfkNoteLabel.TextTruncate = Enum.TextTruncate.AtEnd
		antiAfkNoteLabel.Font = Enum.Font.GothamBold
		antiAfkNoteLabel.TextSize = 9
		antiAfkNoteLabel.ZIndex = 6
		antiAfkNoteLabel.Parent = footerFrame
	end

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
	local state = initialState
	local customStatus = nil

	local function refreshSideLightColors()
		borderLightGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, currentAccentColor),
			ColorSequenceKeypoint.new(0.35, currentStrokeColor),
			ColorSequenceKeypoint.new(0.7, currentAccentColor),
			ColorSequenceKeypoint.new(1, currentStrokeColor),
		})
		leftSideLight.BackgroundColor3 = currentAccentColor
		rightSideLight.BackgroundColor3 = currentAccentColor
		if antiAfkNoteLabel then
			antiAfkNoteLabel.TextColor3 = lightenColor(currentAccentColor, 0.35)
		end
	end

	local function applySideLightsVisibility()
		borderLightGrad.Enabled = sideLightsEnabled or isMinimized
		panelStroke.Enabled = true
		leftSideLight.Visible = sideLightsEnabled and (not isMinimized)
		rightSideLight.Visible = sideLightsEnabled and (not isMinimized)
		sideLightToggleBtn.Text = "Side Light: " .. (sideLightsEnabled and "ON" or "OFF")
	end

	local function refreshMinimizedSubtext()
		if not isMinimized then return end
		local baseSub = customStatus or (state and activeSubtitle or idleSubtitle)
		statusLabel.Text = ("%s • %s"):format(baseSub, formatDuration(os.clock() - startClock))
	end

	local function applyMinimizeState(instant)
		minimizeToken += 1
		local myToken = minimizeToken
		minimizeBtn.Text = isMinimized and "+" or "-"

		local targetScale = initialScale
		uiScale.Scale = targetScale * 0.85

		if isMinimized then
			content.Visible = false
			headerFix.Visible = false
			rightHandle.Visible = false
			topHandle.Visible = false
			bottomHandle.Visible = false
			for _, sh in ipairs(shadows) do
				sh.Visible = false
			end
			applySideLightsVisibility()
			refreshMinimizedSubtext()

			root.Size = UDim2.fromOffset(panelWidth, baseMinHeight)
			frame.Size = UDim2.fromOffset(panelWidth, baseMinHeight)
			clampRootToViewport()

			if instant then
				uiScale.Scale = targetScale
			else
				local t = TweenService:Create(
					uiScale,
					TweenInfo.new(0.35, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out),
					{ Scale = targetScale }
				)
				t:Play()
				t.Completed:Connect(function()
					if minimizeToken == myToken and isMinimized then
						clampRootToViewport()
					end
				end)
			end
		else
			statusLabel.Text = customStatus or (state and activeSubtitle or idleSubtitle)
			if autoFitHeight and not manualResizeActive then
				currentExpandedHeight = computeFittedHeight()
			end
			frame.Size = UDim2.fromScale(1, 1)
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

			if instant then
				uiScale.Scale = targetScale
			else
				local t = TweenService:Create(
					uiScale,
					TweenInfo.new(0.35, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out),
					{ Scale = targetScale }
				)
				t:Play()
				t.Completed:Connect(function()
					if minimizeToken == myToken and not isMinimized then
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
		liveStatsToggleBtn.Text = "Stats: " .. (showLiveStats and "ON" or "OFF")
		local topOff = getLiveBarSpace() + tabBarHeight + 8
		local botOff = topOff + pageBottomReserve
		tabBar.Position = UDim2.fromOffset(0, getLiveBarSpace())
		mainPage.Position = UDim2.fromOffset(0, topOff)
		mainPage.Size = UDim2.new(1, 0, 1, -botOff)
		settingPage.Position = UDim2.fromOffset(0, topOff)
		settingPage.Size = UDim2.new(1, 0, 1, -botOff)
		if not isMinimized and autoFitHeight and not manualResizeActive then
			syncPanelHeight(true)
		end
	end

	local savedLightingState = nil
	local function applyLowGraphics(enabled)
		lowGfxEnabled = enabled == true
		lowGfxBtn.Text = "Low GFX: " .. (lowGfxEnabled and "ON" or "OFF")

		local lighting = game:GetService("Lighting")
		if lowGfxEnabled then
			if not savedLightingState then
				savedLightingState = {
					GlobalShadows = lighting.GlobalShadows,
					Brightness = lighting.Brightness,
				}
			end
			pcall(function()
				lighting.GlobalShadows = false
				settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
			end)
		else
			pcall(function()
				if savedLightingState then
					lighting.GlobalShadows = savedLightingState.GlobalShadows
					lighting.Brightness = savedLightingState.Brightness
				end
				settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic
			end)
		end
	end

	local function refreshFpsButtonText()
		fpsCapBtn.Text = "FPS: " .. (currentFpsCap > 0 and tostring(currentFpsCap) or "Uncap")
	end

	minimizeBtn.MouseButton1Click:Connect(function()
		isMinimized = not isMinimized
		applyMinimizeState(false)
	end)

	local function spawnRipple(clipParent, xPos)
		if not clipParent or not clipParent.Parent then return end
		local scaleVal = uiScale.Scale > 0 and uiScale.Scale or 1
		local localX = xPos and ((xPos - clipParent.AbsolutePosition.X) / scaleVal) or (clipParent.AbsoluteSize.X * 0.8)
		local localY = clipParent.AbsoluteSize.Y * 0.5
		local ripple = Instance.new("Frame")
		ripple.AnchorPoint = Vector2.new(0.5, 0.5)
		ripple.Position = UDim2.fromOffset(localX, localY)
		ripple.Size = UDim2.fromOffset(0, 0)
		ripple.BackgroundColor3 = accentBar.BackgroundColor3
		ripple.BackgroundTransparency = 0.55
		ripple.BorderSizePixel = 0
		ripple.ZIndex = 3
		ripple.Parent = clipParent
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
		if isDestroyed or not showToast or not gui.Parent then return end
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
		addStroke(toast, accentBar.BackgroundColor3, 1.3)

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

	local sliderFills = {}
	local sliderRows = {}
	local sliderResetters = {}
	local extraToggleRows = {}
	local extraToggleStates = {}
	local extraToggleResetters = {}
	local activeGlowStrips = {}
	local extraActionRows = {}
	local extraActionButtons = {}
	local extraActionStrokes = {}
	local extraOnceResetters = {}
	local extraLabels = {}
	local extraSections = {}
	local extraInputs = {}
	local extraInputBoxes = {}
	local extraInputStrokes = {}
	local extraInputResetters = {}
	local extraDropdowns = {}
	local extraDropdownValues = {}
	local extraDropdownBtns = {}
	local extraDropdownStrokes = {}
	local extraDropdownResetters = {}
	local extraMultiDropdowns = {}
	local extraMultiDropdownValues = {}
	local extraMultiDropdownBtns = {}
	local extraMultiDropdownStrokes = {}
	local extraMultiDropdownRefreshers = {}
	local extraMultiDropdownResetters = {}
	local extraKeybinds = {}
	local extraKeybindValues = {}
	local extraKeybindBtns = {}
	local extraKeybindStrokes = {}
	local extraKeybindResetters = {}
	local TAP_SLOP = 8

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
			LowGraphics = lowGfxEnabled,
			FpsCap = currentFpsCap,
			PosXScale = savePositionEnabled and root.Position.X.Scale or nil,
			PosXOffset = savePositionEnabled and root.Position.X.Offset or nil,
			PosYScale = savePositionEnabled and root.Position.Y.Scale or nil,
			PosYOffset = savePositionEnabled and root.Position.Y.Offset or nil,
			FloatXScale = (savePositionEnabled and floatBtnRef) and floatBtnRef.Position.X.Scale or nil,
			FloatXOffset = (savePositionEnabled and floatBtnRef) and floatBtnRef.Position.X.Offset or nil,
			FloatYScale = (savePositionEnabled and floatBtnRef) and floatBtnRef.Position.Y.Scale or nil,
			FloatYOffset = (savePositionEnabled and floatBtnRef) and floatBtnRef.Position.Y.Offset or nil,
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
		local activeStroke = lightenColor(currentAccentColor, 0.36)
		local idleStroke = lightenColor(currentStrokeColor or DefaultTheme.Stroke, 0.25)
		for tName, cBtn in pairs(chipButtons) do
			local selected = (tName == currentThemeName)
			cBtn.BackgroundColor3 = selected and accentBar.BackgroundColor3 or (ColorThemes[currentThemeName] and ColorThemes[currentThemeName].RowBg or DefaultTheme.RowBg)
			cBtn.TextColor3 = selected and DefaultTheme.TextMain or DefaultTheme.TextMuted
			if chipStrokes[tName] then
				chipStrokes[tName].Color = selected and activeStroke or idleStroke
			end
		end
		activeThemeBadge.Text = "Active: " .. currentThemeName
	end

	table.insert(toggleStyleEntries, {
		btn = btn,
		stroke = btnStroke,
		lip = btnLip,
		rowStroke = mainRowStroke,
		glowStrip = mainGlowStrip,
		onText = "ON",
		offText = "OFF",
		getActive = function() return state end,
	})

	attachButtonBounce(btn, {
		ScaleMultiplier = 0.85,
		DownColor = Color3.fromRGB(42, 46, 62),
		Lip = btnLip,
		GetReleaseColor = function()
			return state and currentAccentColor or (currentHeaderBgColor or DefaultTheme.OffBg)
		end,
	})

	local function refreshVisual()
		for _, entry in ipairs(toggleStyleEntries) do
			if entry.btn == btn then
				styleToggleState(entry, state)
			end
		end

		if isMinimized then
			refreshMinimizedSubtext()
		else
			statusLabel.Text = customStatus or (state and activeSubtitle or idleSubtitle)
		end

		liveBadge.BackgroundColor3 = state and currentAccentColor or frame.BackgroundColor3
		liveBadgeStroke.Color = state and lightenColor(currentAccentColor, 0.32) or (currentStrokeColor or DefaultTheme.Stroke)
		liveDot.BackgroundColor3 = state and lightenColor(currentAccentColor, 0.65) or DefaultTheme.TextMuted
		liveBadgeText.Text = state and "LIVE" or "IDLE"
	end

	refreshVisual()
	refreshFpsButtonText()
	applyLowGraphics(lowGfxEnabled)
	if currentFpsCap > 0 then
		applyFpsCap(currentFpsCap)
	end
	refreshTabVisual()
	refreshChipVisual()
	applySideLightsVisibility()
	applyLiveStatsVisibility()

	local targetScale = uiScale.Scale
	uiScale.Scale = targetScale * 0.85
	tween(uiScale, { Scale = targetScale }, 0.35, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out)

	local sliderValues = {}

	local controller = {
		ScreenGui = gui,
		MainPanel = frame,
		RootPanel = root,
		MainPage = mainPage,
		SettingPage = settingPage,
		ThemePage = settingPage,
		ProfileCard = profileCard,
		FooterFrame = footerFrame,
		FooterLabel = footerLabel,
		AntiAfkNoteLabel = antiAfkNoteLabel,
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

	function controller:GetAntiAFK()
		return true
	end

	function controller:SetFpsCap(capValue, shouldSave)
		local applied, target = applyFpsCap(capValue)
		currentFpsCap = target
		refreshFpsButtonText()
		if shouldSave ~= false then
			saveSettingsNow()
		end
		return applied, target
	end

	function controller:SetLowGraphics(enabled, shouldSave)
		applyLowGraphics(enabled == true)
		if shouldSave ~= false then
			saveSettingsNow()
		end
	end

	function controller:SetFooterText(newText)
		footerText = tostring(newText or "Yonohub")
		if footerLabel then
			footerLabel.Text = footerText ~= "" and footerText or "Yonohub"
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
		end
		if isManual ~= false then
			manualResizeActive = true
		end
		enforceDeviceBounds()
	end

	function controller:FitToContent()
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local w, h = computeDevicePanelSize(vp, uiScale.Scale, minWidth, maxWidth, minExpandedHeight, maxExpandedHeight)
		panelWidth = w
		currentExpandedHeight = h
		manualResizeActive = false
		enforceDeviceBounds()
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
			nextThemeBtnStroke.Color = lightenColor(themeData.Accent, 0.35)
			resetAllBtn.BackgroundColor3 = themeData.Accent
			resetAllStroke.Color = lightenColor(themeData.Accent, 0.35)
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
			for idx, aBtn in ipairs(extraActionButtons) do
				aBtn.BackgroundColor3 = themeData.Accent
				if extraActionStrokes[idx] then
					extraActionStrokes[idx].Color = lightenColor(themeData.Accent, 0.35)
				end
			end
			for _, dStroke in ipairs(extraDropdownStrokes) do
				dStroke.Color = lightenColor(themeData.Accent, 0.35)
			end
			for _, mdStroke in ipairs(extraMultiDropdownStrokes) do
				mdStroke.Color = lightenColor(themeData.Accent, 0.35)
			end
			for _, iStroke in ipairs(extraInputStrokes) do
				iStroke.Color = lightenColor(themeData.Accent, 0.25)
			end
			for _, kStroke in ipairs(extraKeybindStrokes) do
				kStroke.Color = lightenColor(themeData.Accent, 0.35)
			end
		end
		if themeData.PanelBg then
			frame.BackgroundColor3 = themeData.PanelBg
			if floatBtnRef then floatBtnRef.BackgroundColor3 = themeData.PanelBg end
		end
		if themeData.HeaderBg then
			currentHeaderBgColor = themeData.HeaderBg
			headerBar.BackgroundColor3 = themeData.HeaderBg
			headerFix.BackgroundColor3 = themeData.HeaderBg
			for _, uBtn in ipairs(settingUtilityButtons) do
				uBtn.BackgroundColor3 = themeData.HeaderBg
			end
			for _, dBtn in ipairs(extraDropdownBtns) do
				dBtn.BackgroundColor3 = themeData.HeaderBg
			end
			for _, mdBtn in ipairs(extraMultiDropdownBtns) do
				mdBtn.BackgroundColor3 = themeData.HeaderBg
			end
			for _, iBox in ipairs(extraInputBoxes) do
				if iBox:IsA("TextBox") then
					iBox.BackgroundColor3 = themeData.HeaderBg
				end
			end
			for _, kBtn in ipairs(extraKeybindBtns) do
				kBtn.BackgroundColor3 = themeData.HeaderBg
			end
		end
		if themeData.RowBg then
			currentRowBgColor = themeData.RowBg
			row.BackgroundColor3 = themeData.RowBg
			themeCard.BackgroundColor3 = themeData.RowBg
			opacityCard.BackgroundColor3 = themeData.RowBg
			miscCard.BackgroundColor3 = themeData.RowBg
			extraSettingCard.BackgroundColor3 = themeData.RowBg
			gfxSettingCard.BackgroundColor3 = themeData.RowBg
			statsSettingCard.BackgroundColor3 = themeData.RowBg
			resetAllCard.BackgroundColor3 = themeData.RowBg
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
			for _, sec in ipairs(extraSections) do
				sec.BackgroundColor3 = themeData.RowBg
			end
			for _, inp in ipairs(extraInputs) do
				inp.BackgroundColor3 = themeData.RowBg
			end
			for _, dd in ipairs(extraDropdowns) do
				dd.BackgroundColor3 = themeData.RowBg
			end
			for _, mdd in ipairs(extraMultiDropdowns) do
				mdd.BackgroundColor3 = themeData.RowBg
			end
			for _, kb in ipairs(extraKeybinds) do
				kb.BackgroundColor3 = themeData.RowBg
			end
		end
		if themeData.Stroke then
			currentStrokeColor = themeData.Stroke
			panelStroke.Color = themeData.Stroke
			minimizeBtnStroke.Color = lightenColor(themeData.Stroke, 0.25)
			for _, rStroke in ipairs(rowStrokesList) do
				if rStroke and rStroke.Parent then
					rStroke.Color = lightenColor(themeData.Stroke, 0.2)
				end
			end
			for _, uStroke in ipairs(settingUtilityStrokes) do
				uStroke.Color = lightenColor(themeData.Stroke, 0.25)
			end
			if profileCard then
				local pStroke = profileCard:FindFirstChildOfClass("UIStroke")
				if pStroke then pStroke.Color = lightenColor(themeData.Stroke, 0.2) end
			end
		end
		for _, refreshFn in ipairs(extraMultiDropdownRefreshers) do
			refreshFn()
		end
		refreshSideLightColors()
		refreshAllToggleThemes()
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
		gfxSettingCard.BackgroundTransparency = math.max(p, gfxSettingCard.BackgroundTransparency)
		statsSettingCard.BackgroundTransparency = math.max(p, statsSettingCard.BackgroundTransparency)
		resetAllCard.BackgroundTransparency = math.max(p, resetAllCard.BackgroundTransparency)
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
		for _, sec in ipairs(extraSections) do
			sec.BackgroundTransparency = math.max(p, sec.BackgroundTransparency)
		end
		for _, inp in ipairs(extraInputs) do
			inp.BackgroundTransparency = math.max(p, inp.BackgroundTransparency)
		end
		for _, dd in ipairs(extraDropdowns) do
			dd.BackgroundTransparency = math.max(p, dd.BackgroundTransparency)
		end
		for _, mdd in ipairs(extraMultiDropdowns) do
			mdd.BackgroundTransparency = math.max(p, mdd.BackgroundTransparency)
		end
		for _, kb in ipairs(extraKeybinds) do
			kb.BackgroundTransparency = math.max(p, kb.BackgroundTransparency)
		end
		for idx, sh in ipairs(shadows) do
			sh.BackgroundTransparency = math.clamp(0.3 + (idx - 1) * 0.16 + p * 0.5, 0, 1)
		end
		if shouldSave ~= false then
			saveSettingsNow()
		end
	end

	-- Reset semua komponen interaktif ke nilai default
	function controller:ResetAll(fireCallbacks)
		local shouldFire = fireCallbacks ~= false
		controller:SetState(initialState, shouldFire)

		for _, fn in ipairs(extraToggleResetters) do
			fn(shouldFire)
		end
		for _, fn in ipairs(extraDropdownResetters) do
			fn(shouldFire)
		end
		for _, fn in ipairs(extraMultiDropdownResetters) do
			fn(shouldFire)
		end
		for _, fn in ipairs(extraInputResetters) do
			fn(shouldFire)
		end
		for _, fn in ipairs(extraKeybindResetters) do
			fn(shouldFire)
		end
		for _, fn in ipairs(sliderResetters) do
			fn(shouldFire)
		end
		for _, fn in ipairs(extraOnceResetters) do
			fn()
		end

		notify("Semua komponen direset ke default")
	end

	function controller:AddSection(secOpts)
		secOpts = secOpts or {}
		local title = tostring(secOpts.Title or secOpts.Label or "Section")
		local targetParent = secOpts.Tab == "Setting" and settingPage or mainPage
		local yPos = mainContentHeight + 6
		local rowHeight = 22

		local secFrame = Instance.new("Frame")
		secFrame.Name = "Section_" .. title
		secFrame.Size = UDim2.new(1, -6, 0, rowHeight)
		secFrame.Position = UDim2.fromOffset(0, yPos)
		secFrame.BackgroundColor3 = row.BackgroundColor3
		secFrame.BackgroundTransparency = 0.25
		secFrame.BorderSizePixel = 0
		secFrame.ZIndex = 4
		secFrame.Parent = targetParent
		addCorner(secFrame, 6)
		table.insert(rowStrokesList, addStroke(secFrame, lightenColor(currentStrokeColor or DefaultTheme.Stroke, 0.15), 1))
		table.insert(extraSections, secFrame)

		local secLabel = Instance.new("TextLabel")
		secLabel.Size = UDim2.new(1, -14, 1, 0)
		secLabel.Position = UDim2.fromOffset(8, 0)
		secLabel.BackgroundTransparency = 1
		secLabel.Text = string.upper(title)
		secLabel.TextColor3 = lightenColor(currentAccentColor, 0.35)
		secLabel.TextXAlignment = Enum.TextXAlignment.Left
		secLabel.Font = Enum.Font.GothamBold
		secLabel.TextSize = 9
		secLabel.ZIndex = 5
		secLabel.Parent = secFrame

		if targetParent == mainPage then
			mainContentHeight = yPos + rowHeight
			if autoFitHeight and not manualResizeActive then
				syncPanelHeight(true)
			end
		end

		return secFrame
	end

	function controller:AddToggle(toggleOpts)
		toggleOpts = toggleOpts or {}
		local id = toggleOpts.Id or ("Toggle_" .. tostring(os.clock()))
		local text = toggleOpts.Label or "Feature"
		local onText = toggleOpts.OnText or "ON"
		local offText = toggleOpts.OffText or "OFF"
		local defaultToggleState = toggleOpts.Default == true
		local currentToggleState = defaultToggleState
		local onChanged = toggleOpts.OnChange
		local targetParent = toggleOpts.Tab == "Setting" and settingPage or mainPage

		local yPos = mainContentHeight + 6
		local rowHeight = 42

		local tRow = Instance.new("Frame")
		tRow.Name = "Toggle_" .. id
		tRow.Size = UDim2.new(1, -6, 0, rowHeight)
		tRow.Position = UDim2.fromOffset(0, yPos)
		tRow.BackgroundColor3 = row.BackgroundColor3
		tRow.BorderSizePixel = 0
		tRow.ClipsDescendants = false
		tRow.ZIndex = 4
		tRow.Parent = targetParent
		addCorner(tRow, 9)
		local tRowStroke = addStroke(tRow, lightenColor(currentStrokeColor or DefaultTheme.Stroke, 0.2), 1.2)
		table.insert(rowStrokesList, tRowStroke)
		table.insert(extraToggleRows, tRow)
		local tRippleClip = createRippleClip(tRow)

		local tGlow = Instance.new("Frame")
		tGlow.Size = UDim2.new(0, 3, 1, -10)
		tGlow.Position = UDim2.fromOffset(4, 5)
		tGlow.BackgroundColor3 = lightenColor(currentAccentColor, 0.32)
		tGlow.BackgroundTransparency = currentToggleState and 0.15 or 1
		tGlow.BorderSizePixel = 0
		tGlow.ZIndex = 5
		tRow.Parent = targetParent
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

		local tBtn, tStroke, tLip = createSlim3DToggleButton(tRow, 64, 24, UDim2.new(1, -74, 0.5, -13))

		local entry = {
			btn = tBtn,
			stroke = tStroke,
			lip = tLip,
			rowStroke = tRowStroke,
			glowStrip = tGlow,
			onText = onText,
			offText = offText,
			getActive = function() return currentToggleState end,
		}
		table.insert(toggleStyleEntries, entry)

		attachButtonBounce(tBtn, {
			ScaleMultiplier = 0.85,
			DownColor = Color3.fromRGB(42, 46, 62),
			Lip = tLip,
			GetReleaseColor = function()
				return currentToggleState and currentAccentColor or (currentHeaderBgColor or DefaultTheme.OffBg)
			end,
		})

		local function paintToggle()
			styleToggleState(entry, currentToggleState)
			extraToggleStates[id] = currentToggleState
		end

		paintToggle()
		table.insert(activeGlowStrips, { strip = tGlow, getActive = function() return currentToggleState end })

		bindSafeTap(tRow, tBtn, function(xPos)
			currentToggleState = not currentToggleState
			paintToggle()
			spawnRipple(tRippleClip, xPos)
			notify(text .. (currentToggleState and (" " .. onText) or (" " .. offText)))
			if type(onChanged) == "function" then
				task.spawn(safeCall, onChanged, currentToggleState)
			end
		end)

		table.insert(extraToggleResetters, function(shouldFire)
			currentToggleState = defaultToggleState
			paintToggle()
			if shouldFire and type(onChanged) == "function" then
				task.spawn(safeCall, onChanged, currentToggleState)
			end
		end)

		if targetParent == mainPage then
			mainContentHeight = yPos + rowHeight
			if autoFitHeight and not manualResizeActive then
				syncPanelHeight(true)
			end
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
		aRow.Size = UDim2.new(1, -6, 0, rowHeight)
		aRow.Position = UDim2.fromOffset(0, yPos)
		aRow.BackgroundColor3 = row.BackgroundColor3
		aRow.BorderSizePixel = 0
		aRow.ClipsDescendants = false
		aRow.ZIndex = 4
		aRow.Parent = targetParent
		addCorner(aRow, 9)
		table.insert(rowStrokesList, addStroke(aRow, lightenColor(currentStrokeColor or DefaultTheme.Stroke, 0.2), 1.2))
		table.insert(extraActionRows, aRow)
		local aRippleClip = createRippleClip(aRow)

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
		aBtn.AutoButtonColor = false
		aBtn.ZIndex = 6
		aBtn.Parent = aRow
		addCorner(aBtn, 6)
		local aStroke = addStroke(aBtn, lightenColor(currentAccentColor, 0.35), 1.3)
		table.insert(extraActionButtons, aBtn)
		table.insert(extraActionStrokes, aStroke)

		attachButtonBounce(aBtn, {
			ScaleMultiplier = 0.85,
			DownColor = Color3.fromRGB(42, 46, 62),
			GetReleaseColor = function()
				return currentAccentColor
			end,
		})

		bindSafeTap(aRow, aBtn, function(xPos)
			spawnRipple(aRippleClip, xPos)
			if type(onClick) == "function" then
				task.spawn(safeCall, onClick)
			end
		end)

		if targetParent == mainPage then
			mainContentHeight = yPos + rowHeight
			if autoFitHeight and not manualResizeActive then
				syncPanelHeight(true)
			end
		end

		return id
	end

	-- Tombol aksi sekali jalan (Once Button)
	function controller:AddOnceButton(onceOpts)
		onceOpts = onceOpts or {}
		local id = onceOpts.Id or ("Once_" .. tostring(os.clock()))
		local text = onceOpts.Label or "Run Once"
		local btnText = onceOpts.ButtonText or "Once"
		local doneText = onceOpts.DoneText or "Done"
		local lockAfterClick = onceOpts.LockAfterClick ~= false
		local onClick = onceOpts.OnClick
		local targetParent = onceOpts.Tab == "Setting" and settingPage or mainPage

		local yPos = mainContentHeight + 6
		local rowHeight = 38
		local triggered = false

		local oRow = Instance.new("Frame")
		oRow.Name = "Once_" .. id
		oRow.Size = UDim2.new(1, -6, 0, rowHeight)
		oRow.Position = UDim2.fromOffset(0, yPos)
		oRow.BackgroundColor3 = row.BackgroundColor3
		oRow.BorderSizePixel = 0
		oRow.ClipsDescendants = false
		oRow.ZIndex = 4
		oRow.Parent = targetParent
		addCorner(oRow, 9)
		table.insert(rowStrokesList, addStroke(oRow, lightenColor(currentStrokeColor or DefaultTheme.Stroke, 0.2), 1.2))
		table.insert(extraActionRows, oRow)
		local oRippleClip = createRippleClip(oRow)

		local oLabel = Instance.new("TextLabel")
		oLabel.Size = UDim2.new(1, -92, 1, 0)
		oLabel.Position = UDim2.fromOffset(12, 0)
		oLabel.BackgroundTransparency = 1
		oLabel.Text = text
		oLabel.TextColor3 = DefaultTheme.TextMain
		oLabel.TextXAlignment = Enum.TextXAlignment.Left
		oLabel.Font = Enum.Font.GothamSemibold
		oLabel.TextSize = 12
		oLabel.ZIndex = 5
		oLabel.Parent = oRow

		local oBtn = Instance.new("TextButton")
		oBtn.Size = UDim2.fromOffset(70, 24)
		oBtn.Position = UDim2.new(1, -80, 0.5, -12)
		oBtn.BackgroundColor3 = currentAccentColor
		oBtn.Text = btnText
		oBtn.TextColor3 = DefaultTheme.TextMain
		oBtn.Font = Enum.Font.GothamBold
		oBtn.TextSize = 10
		oBtn.BorderSizePixel = 0
		oBtn.AutoButtonColor = false
		oBtn.ZIndex = 6
		oBtn.Parent = oRow
		addCorner(oBtn, 6)
		local oStroke = addStroke(oBtn, lightenColor(currentAccentColor, 0.35), 1.3)
		table.insert(extraActionButtons, oBtn)
		table.insert(extraActionStrokes, oStroke)

		attachButtonBounce(oBtn, {
			ScaleMultiplier = 0.85,
			DownColor = Color3.fromRGB(42, 46, 62),
			GetReleaseColor = function()
				return triggered and (currentHeaderBgColor or DefaultTheme.OffBg) or currentAccentColor
			end,
		})

		local function resetOnce()
			triggered = false
			oBtn.Text = btnText
			oBtn.BackgroundColor3 = currentAccentColor
			oBtn.TextColor3 = DefaultTheme.TextMain
			oStroke.Color = lightenColor(currentAccentColor, 0.35)
		end

		table.insert(extraOnceResetters, resetOnce)

		local function triggerOnce(xPos)
			if triggered and lockAfterClick then return end
			triggered = true
			spawnRipple(oRippleClip, xPos)
			if lockAfterClick then
				oBtn.Text = doneText
				oBtn.BackgroundColor3 = currentHeaderBgColor or DefaultTheme.OffBg
				oBtn.TextColor3 = DefaultTheme.TextMuted
				oStroke.Color = lightenColor(currentStrokeColor or DefaultTheme.Stroke, 0.2)
			end
			if type(onClick) == "function" then
				task.spawn(safeCall, onClick)
			end
		end

		bindSafeTap(oRow, oBtn, function(xPos)
			triggerOnce(xPos)
		end)

		if targetParent == mainPage then
			mainContentHeight = yPos + rowHeight
			if autoFitHeight and not manualResizeActive then
				syncPanelHeight(true)
			end
		end

		return {
			Id = id,
			Reset = resetOnce,
		}
	end

	-- Dropdown pilihan opsi dengan fitur search/filter opsional
	function controller:AddDropdown(dropOpts)
		dropOpts = dropOpts or {}
		local id = dropOpts.Id or ("Dropdown_" .. tostring(os.clock()))
		local labelStr = dropOpts.Label or "Select"
		local optionsList = type(dropOpts.Options) == "table" and dropOpts.Options or { "Option 1", "Option 2" }
		local defaultVal = dropOpts.Default or optionsList[1] or "None"
		local selectedVal = defaultVal
		local searchable = dropOpts.Searchable ~= false
		local onChanged = dropOpts.OnChange
		local targetParent = dropOpts.Tab == "Setting" and settingPage or mainPage

		extraDropdownValues[id] = selectedVal
		local yPos = mainContentHeight + 6
		local closedHeight = 40
		local searchHeight = searchable and 24 or 0
		local optionBtnHeight = 22
		local isOpen = false
		local filterQuery = ""

		local dContainer = Instance.new("Frame")
		dContainer.Name = "Dropdown_" .. id
		dContainer.Size = UDim2.new(1, -6, 0, closedHeight)
		dContainer.Position = UDim2.fromOffset(0, yPos)
		dContainer.BackgroundColor3 = row.BackgroundColor3
		dContainer.BorderSizePixel = 0
		dContainer.ClipsDescendants = true
		dContainer.ZIndex = 4
		dContainer.Parent = targetParent
		addCorner(dContainer, 9)
		table.insert(rowStrokesList, addStroke(dContainer, lightenColor(currentStrokeColor or DefaultTheme.Stroke, 0.2), 1.2))
		table.insert(extraDropdowns, dContainer)

		local dLabel = Instance.new("TextLabel")
		dLabel.Size = UDim2.new(0.45, -10, 0, closedHeight)
		dLabel.Position = UDim2.fromOffset(12, 0)
		dLabel.BackgroundTransparency = 1
		dLabel.Text = labelStr
		dLabel.TextColor3 = DefaultTheme.TextMain
		dLabel.TextXAlignment = Enum.TextXAlignment.Left
		dLabel.TextTruncate = Enum.TextTruncate.AtEnd
		dLabel.Font = Enum.Font.GothamSemibold
		dLabel.TextSize = 11
		dLabel.ZIndex = 5
		dLabel.Parent = dContainer

		local dBtn = Instance.new("TextButton")
		dBtn.Size = UDim2.new(0.52, -6, 0, 24)
		dBtn.Position = UDim2.new(0.48, 0, 0, 8)
		dBtn.BackgroundColor3 = currentHeaderBgColor or DefaultTheme.HeaderBg
		dBtn.Text = tostring(selectedVal) .. " ▾"
		dBtn.TextColor3 = DefaultTheme.TextMain
		dBtn.Font = Enum.Font.GothamBold
		dBtn.TextSize = 10
		dBtn.TextTruncate = Enum.TextTruncate.AtEnd
		dBtn.BorderSizePixel = 0
		dBtn.AutoButtonColor = false
		dBtn.ZIndex = 6
		dBtn.Parent = dContainer
		addCorner(dBtn, 6)
		local dStroke = addStroke(dBtn, lightenColor(currentAccentColor, 0.35), 1.2)
		table.insert(extraDropdownBtns, dBtn)
		table.insert(extraDropdownStrokes, dStroke)

		attachButtonBounce(dBtn, {
			ScaleMultiplier = 0.85,
			DownColor = Color3.fromRGB(42, 46, 62),
			GetReleaseColor = function()
				return currentHeaderBgColor or DefaultTheme.HeaderBg
			end,
		})

		local searchBox = nil
		if searchable then
			searchBox = Instance.new("TextBox")
			searchBox.Name = "SearchFilter"
			searchBox.Size = UDim2.new(1, -16, 0, 20)
			searchBox.Position = UDim2.fromOffset(8, closedHeight + 2)
			searchBox.BackgroundColor3 = currentHeaderBgColor or DefaultTheme.HeaderBg
			searchBox.Text = ""
			searchBox.PlaceholderText = "Filter opsi..."
			searchBox.PlaceholderColor3 = DefaultTheme.TextMuted
			searchBox.TextColor3 = DefaultTheme.TextMain
			searchBox.ClearTextOnFocus = false
			searchBox.Font = Enum.Font.Gotham
			searchBox.TextSize = 10
			searchBox.BorderSizePixel = 0
			searchBox.ZIndex = 6
			searchBox.Parent = dContainer
			addCorner(searchBox, 5)
			addStroke(searchBox, lightenColor(currentStrokeColor or DefaultTheme.Stroke, 0.25), 1)
			table.insert(extraInputBoxes, searchBox)
		end

		local listHolder = Instance.new("Frame")
		listHolder.Size = UDim2.new(1, -16, 0, #optionsList * (optionBtnHeight + 3))
		listHolder.Position = UDim2.fromOffset(8, closedHeight + searchHeight + 4)
		listHolder.BackgroundTransparency = 1
		listHolder.ZIndex = 5
		listHolder.Parent = dContainer

		local listLayout = Instance.new("UIListLayout")
		listLayout.FillDirection = Enum.FillDirection.Vertical
		listLayout.Padding = UDim.new(0, 3)
		listLayout.SortOrder = Enum.SortOrder.LayoutOrder
		listLayout.Parent = listHolder

		local prevTotalRowH = closedHeight
		local optionEntries = {}

		local function countVisibleOptions()
			local q = string.lower(filterQuery or "")
			local visibleCount = 0
			for _, item in ipairs(optionEntries) do
				local matched = (q == "") or (string.find(string.lower(tostring(item.value)), q, 1, true) ~= nil)
				item.button.Visible = matched
				if matched then
					visibleCount += 1
				end
			end
			return visibleCount
		end

		local function applyDropdownOpenState()
			local visibleCount = countVisibleOptions()
			local bodyH = isOpen and (searchHeight + (visibleCount * (optionBtnHeight + 3)) + 6) or 0
			local newRowH = closedHeight + bodyH
			local deltaH = newRowH - prevTotalRowH
			prevTotalRowH = newRowH

			listHolder.Size = UDim2.new(1, -16, 0, visibleCount * (optionBtnHeight + 3))
			dContainer.Size = UDim2.new(1, -6, 0, newRowH)
			dBtn.Text = tostring(extraDropdownValues[id]) .. (isOpen and " ▴" or " ▾")

			if targetParent == mainPage then
				mainContentHeight += deltaH
				if autoFitHeight and not manualResizeActive then
					syncPanelHeight(true)
				end
			end
		end

		local function selectOption(optVal, shouldNotify, shouldFire)
			extraDropdownValues[id] = optVal
			isOpen = false
			filterQuery = ""
			if searchBox then
				searchBox.Text = ""
			end
			applyDropdownOpenState()
			if shouldNotify ~= false then
				notify(labelStr .. ": " .. tostring(optVal))
			end
			if shouldFire ~= false and type(onChanged) == "function" then
				task.spawn(safeCall, onChanged, optVal)
			end
		end

		if searchBox then
			searchBox:GetPropertyChangedSignal("Text"):Connect(function()
				filterQuery = searchBox.Text
				if isOpen then
					applyDropdownOpenState()
				end
			end)
		end

		for idx, optVal in ipairs(optionsList) do
			local oItem = Instance.new("TextButton")
			oItem.Name = "Opt_" .. tostring(idx)
			oItem.LayoutOrder = idx
			oItem.Size = UDim2.new(1, 0, 0, optionBtnHeight)
			oItem.BackgroundColor3 = currentHeaderBgColor or DefaultTheme.HeaderBg
			oItem.Text = tostring(optVal)
			oItem.TextColor3 = DefaultTheme.TextMain
			oItem.Font = Enum.Font.GothamSemibold
			oItem.TextSize = 10
			oItem.BorderSizePixel = 0
			oItem.AutoButtonColor = false
			oItem.ZIndex = 6
			oItem.Parent = listHolder
			addCorner(oItem, 5)
			addStroke(oItem, lightenColor(currentStrokeColor or DefaultTheme.Stroke, 0.2), 1)
			table.insert(extraDropdownBtns, oItem)
			table.insert(optionEntries, { button = oItem, value = optVal })

			attachButtonBounce(oItem, {
				ScaleMultiplier = 0.85,
				DownColor = Color3.fromRGB(42, 46, 62),
				GetReleaseColor = function()
					return currentHeaderBgColor or DefaultTheme.HeaderBg
				end,
			})

			oItem.MouseButton1Click:Connect(function()
				selectOption(optVal, true, true)
			end)
		end

		dBtn.MouseButton1Click:Connect(function()
			isOpen = not isOpen
			if not isOpen then
				filterQuery = ""
				if searchBox then searchBox.Text = "" end
			end
			applyDropdownOpenState()
		end)

		table.insert(extraDropdownResetters, function(shouldFire)
			selectOption(defaultVal, false, shouldFire)
		end)

		if targetParent == mainPage then
			mainContentHeight = yPos + closedHeight
			if autoFitHeight and not manualResizeActive then
				syncPanelHeight(true)
			end
		end

		return id
	end

	function controller:GetDropdownValue(id)
		return extraDropdownValues[id]
	end

	function controller:SetDropdownValue(id, val)
		if extraDropdownValues[id] ~= nil then
			extraDropdownValues[id] = val
		end
	end

	-- Multi-select dropdown dengan fitur search/filter & indikator centang aktif
	function controller:AddMultiDropdown(multiOpts)
		multiOpts = multiOpts or {}
		local id = multiOpts.Id or ("MultiDropdown_" .. tostring(os.clock()))
		local labelStr = multiOpts.Label or "Multi Select"
		local optionsList = type(multiOpts.Options) == "table" and multiOpts.Options or { "Opt A", "Opt B", "Opt C" }
		local searchable = multiOpts.Searchable ~= false
		local onChanged = multiOpts.OnChange
		local targetParent = multiOpts.Tab == "Setting" and settingPage or mainPage

		local defaultMap = {}
		if type(multiOpts.Default) == "table" then
			for _, item in ipairs(multiOpts.Default) do
				defaultMap[item] = true
			end
		end

		local selectedMap = {}
		for k, v in pairs(defaultMap) do
			selectedMap[k] = v
		end

		local function getSelectedArray()
			local arr = {}
			for _, optVal in ipairs(optionsList) do
				if selectedMap[optVal] then
					table.insert(arr, optVal)
				end
			end
			return arr
		end

		extraMultiDropdownValues[id] = getSelectedArray()

		local yPos = mainContentHeight + 6
		local closedHeight = 40
		local searchHeight = searchable and 24 or 0
		local optionBtnHeight = 22
		local isOpen = false
		local filterQuery = ""

		local mdContainer = Instance.new("Frame")
		mdContainer.Name = "MultiDropdown_" .. id
		mdContainer.Size = UDim2.new(1, -6, 0, closedHeight)
		mdContainer.Position = UDim2.fromOffset(0, yPos)
		mdContainer.BackgroundColor3 = row.BackgroundColor3
		mdContainer.BorderSizePixel = 0
		mdContainer.ClipsDescendants = true
		mdContainer.ZIndex = 4
		mdContainer.Parent = targetParent
		addCorner(mdContainer, 9)
		table.insert(rowStrokesList, addStroke(mdContainer, lightenColor(currentStrokeColor or DefaultTheme.Stroke, 0.2), 1.2))
		table.insert(extraMultiDropdowns, mdContainer)

		local mdLabel = Instance.new("TextLabel")
		mdLabel.Size = UDim2.new(0.42, -10, 0, closedHeight)
		mdLabel.Position = UDim2.fromOffset(12, 0)
		mdLabel.BackgroundTransparency = 1
		mdLabel.Text = labelStr
		mdLabel.TextColor3 = DefaultTheme.TextMain
		mdLabel.TextXAlignment = Enum.TextXAlignment.Left
		mdLabel.TextTruncate = Enum.TextTruncate.AtEnd
		mdLabel.Font = Enum.Font.GothamSemibold
		mdLabel.TextSize = 11
		mdLabel.ZIndex = 5
		mdLabel.Parent = mdContainer

		local mdBtn = Instance.new("TextButton")
		mdBtn.Size = UDim2.new(0.55, -6, 0, 24)
		mdBtn.Position = UDim2.new(0.45, 0, 0, 8)
		mdBtn.BackgroundColor3 = currentHeaderBgColor or DefaultTheme.HeaderBg
		mdBtn.Text = "None ▾"
		mdBtn.TextColor3 = DefaultTheme.TextMain
		mdBtn.Font = Enum.Font.GothamBold
		mdBtn.TextSize = 10
		mdBtn.TextTruncate = Enum.TextTruncate.AtEnd
		mdBtn.BorderSizePixel = 0
		mdBtn.AutoButtonColor = false
		mdBtn.ZIndex = 6
		mdBtn.Parent = mdContainer
		addCorner(mdBtn, 6)
		local mdStroke = addStroke(mdBtn, lightenColor(currentAccentColor, 0.35), 1.2)
		table.insert(extraMultiDropdownBtns, mdBtn)
		table.insert(extraMultiDropdownStrokes, mdStroke)

		attachButtonBounce(mdBtn, {
			ScaleMultiplier = 0.85,
			DownColor = Color3.fromRGB(42, 46, 62),
			GetReleaseColor = function()
				return currentHeaderBgColor or DefaultTheme.HeaderBg
			end,
		})

		local searchBox = nil
		if searchable then
			searchBox = Instance.new("TextBox")
			searchBox.Name = "SearchFilter"
			searchBox.Size = UDim2.new(1, -16, 0, 20)
			searchBox.Position = UDim2.fromOffset(8, closedHeight + 2)
			searchBox.BackgroundColor3 = currentHeaderBgColor or DefaultTheme.HeaderBg
			searchBox.Text = ""
			searchBox.PlaceholderText = "Filter opsi..."
			searchBox.PlaceholderColor3 = DefaultTheme.TextMuted
			searchBox.TextColor3 = DefaultTheme.TextMain
			searchBox.ClearTextOnFocus = false
			searchBox.Font = Enum.Font.Gotham
			searchBox.TextSize = 10
			searchBox.BorderSizePixel = 0
			searchBox.ZIndex = 6
			searchBox.Parent = mdContainer
			addCorner(searchBox, 5)
			addStroke(searchBox, lightenColor(currentStrokeColor or DefaultTheme.Stroke, 0.25), 1)
			table.insert(extraInputBoxes, searchBox)
		end

		local listHolder = Instance.new("Frame")
		listHolder.Size = UDim2.new(1, -16, 0, #optionsList * (optionBtnHeight + 3))
		listHolder.Position = UDim2.fromOffset(8, closedHeight + searchHeight + 4)
		listHolder.BackgroundTransparency = 1
		listHolder.ZIndex = 5
		listHolder.Parent = mdContainer

		local listLayout = Instance.new("UIListLayout")
		listLayout.FillDirection = Enum.FillDirection.Vertical
		listLayout.Padding = UDim.new(0, 3)
		listLayout.SortOrder = Enum.SortOrder.LayoutOrder
		listLayout.Parent = listHolder

		local itemButtons = {}
		local prevTotalRowH = closedHeight

		local function formatSummary(arr)
			if #arr == 0 then return "None" end
			if #arr <= 2 then
				return table.concat(arr, ", ")
			end
			return tostring(#arr) .. " selected"
		end

		local function refreshMultiVisual()
			local arr = getSelectedArray()
			extraMultiDropdownValues[id] = arr
			mdBtn.Text = formatSummary(arr) .. (isOpen and " ▴" or " ▾")

			for optVal, oItem in pairs(itemButtons) do
				local active = selectedMap[optVal] == true
				oItem.Text = (active and "✓ " or "") .. tostring(optVal)
				oItem.BackgroundColor3 = active and currentAccentColor or (currentHeaderBgColor or DefaultTheme.HeaderBg)
				oItem.TextColor3 = DefaultTheme.TextMain
			end
		end

		table.insert(extraMultiDropdownRefreshers, refreshMultiVisual)

		local function countVisibleMultiOptions()
			local q = string.lower(filterQuery or "")
			local visibleCount = 0
			for _, optVal in ipairs(optionsList) do
				local oItem = itemButtons[optVal]
				if oItem then
					local matched = (q == "") or (string.find(string.lower(tostring(optVal)), q, 1, true) ~= nil)
					oItem.Visible = matched
					if matched then
						visibleCount += 1
					end
				end
			end
			return visibleCount
		end

		local function applyMultiOpenState()
			local visibleCount = countVisibleMultiOptions()
			local bodyH = isOpen and (searchHeight + (visibleCount * (optionBtnHeight + 3)) + 6) or 0
			local newRowH = closedHeight + bodyH
			local deltaH = newRowH - prevTotalRowH
			prevTotalRowH = newRowH

			listHolder.Size = UDim2.new(1, -16, 0, visibleCount * (optionBtnHeight + 3))
			mdContainer.Size = UDim2.new(1, -6, 0, newRowH)
			refreshMultiVisual()

			if targetParent == mainPage then
				mainContentHeight += deltaH
				if autoFitHeight and not manualResizeActive then
					syncPanelHeight(true)
				end
			end
		end

		if searchBox then
			searchBox:GetPropertyChangedSignal("Text"):Connect(function()
				filterQuery = searchBox.Text
				if isOpen then
					applyMultiOpenState()
				end
			end)
		end

		for idx, optVal in ipairs(optionsList) do
			local oItem = Instance.new("TextButton")
			oItem.Name = "MultiOpt_" .. tostring(idx)
			oItem.LayoutOrder = idx
			oItem.Size = UDim2.new(1, 0, 0, optionBtnHeight)
			oItem.BackgroundColor3 = currentHeaderBgColor or DefaultTheme.HeaderBg
			oItem.Text = tostring(optVal)
			oItem.TextColor3 = DefaultTheme.TextMain
			oItem.Font = Enum.Font.GothamSemibold
			oItem.TextSize = 10
			oItem.BorderSizePixel = 0
			oItem.AutoButtonColor = false
			oItem.ZIndex = 6
			oItem.Parent = listHolder
			addCorner(oItem, 5)
			addStroke(oItem, lightenColor(currentStrokeColor or DefaultTheme.Stroke, 0.2), 1)
			itemButtons[optVal] = oItem

			attachButtonBounce(oItem, {
				ScaleMultiplier = 0.85,
				DownColor = Color3.fromRGB(42, 46, 62),
				GetReleaseColor = function()
					return selectedMap[optVal] and currentAccentColor or (currentHeaderBgColor or DefaultTheme.HeaderBg)
				end,
			})

			oItem.MouseButton1Click:Connect(function()
				selectedMap[optVal] = not selectedMap[optVal]
				local arr = getSelectedArray()
				refreshMultiVisual()
				if type(onChanged) == "function" then
					task.spawn(safeCall, onChanged, arr)
				end
			end)
		end

		mdBtn.MouseButton1Click:Connect(function()
			isOpen = not isOpen
			if not isOpen then
				filterQuery = ""
				if searchBox then searchBox.Text = "" end
			end
			applyMultiOpenState()
		end)

		table.insert(extraMultiDropdownResetters, function(shouldFire)
			table.clear(selectedMap)
			for k, v in pairs(defaultMap) do
				selectedMap[k] = v
			end
			filterQuery = ""
			if searchBox then searchBox.Text = "" end
			refreshMultiVisual()
			if shouldFire and type(onChanged) == "function" then
				task.spawn(safeCall, onChanged, getSelectedArray())
			end
		end)

		refreshMultiVisual()

		if targetParent == mainPage then
			mainContentHeight = yPos + closedHeight
			if autoFitHeight and not manualResizeActive then
				syncPanelHeight(true)
			end
		end

		return id
	end

	function controller:GetMultiDropdownValue(id)
		return extraMultiDropdownValues[id]
	end

	function controller:SetMultiDropdownValue(id, listVal)
		if extraMultiDropdownValues[id] ~= nil and type(listVal) == "table" then
			extraMultiDropdownValues[id] = listVal
		end
	end

	-- Keybind picker interaktif
	function controller:AddKeybind(kbOpts)
		kbOpts = kbOpts or {}
		local id = kbOpts.Id or ("Keybind_" .. tostring(os.clock()))
		local labelStr = kbOpts.Label or "Keybind"
		local defaultKey = kbOpts.Default or Enum.KeyCode.F
		local currentKey = defaultKey
		local onChanged = kbOpts.OnChange
		local onPress = kbOpts.OnPress
		local targetParent = kbOpts.Tab == "Setting" and settingPage or mainPage

		extraKeybindValues[id] = currentKey
		local yPos = mainContentHeight + 6
		local rowHeight = 38
		local listening = false

		local kbRow = Instance.new("Frame")
		kbRow.Name = "Keybind_" .. id
		kbRow.Size = UDim2.new(1, -6, 0, rowHeight)
		kbRow.Position = UDim2.fromOffset(0, yPos)
		kbRow.BackgroundColor3 = row.BackgroundColor3
		kbRow.BorderSizePixel = 0
		kbRow.ZIndex = 4
		kbRow.Parent = targetParent
		addCorner(kbRow, 9)
		table.insert(rowStrokesList, addStroke(kbRow, lightenColor(currentStrokeColor or DefaultTheme.Stroke, 0.2), 1.2))
		table.insert(extraKeybinds, kbRow)

		local kbLabel = Instance.new("TextLabel")
		kbLabel.Size = UDim2.new(1, -108, 1, 0)
		kbLabel.Position = UDim2.fromOffset(12, 0)
		kbLabel.BackgroundTransparency = 1
		kbLabel.Text = labelStr
		kbLabel.TextColor3 = DefaultTheme.TextMain
		kbLabel.TextXAlignment = Enum.TextXAlignment.Left
		kbLabel.TextTruncate = Enum.TextTruncate.AtEnd
		kbLabel.Font = Enum.Font.GothamSemibold
		kbLabel.TextSize = 12
		kbLabel.ZIndex = 5
		kbLabel.Parent = kbRow

		local function keyToText(k)
			if typeof(k) == "EnumItem" then
				return k.Name
			end
			return tostring(k or "None")
		end

		local kbBtn = Instance.new("TextButton")
		kbBtn.Size = UDim2.fromOffset(82, 24)
		kbBtn.Position = UDim2.new(1, -92, 0.5, -12)
		kbBtn.BackgroundColor3 = currentHeaderBgColor or DefaultTheme.HeaderBg
		kbBtn.Text = keyToText(currentKey)
		kbBtn.TextColor3 = DefaultTheme.TextMain
		kbBtn.Font = Enum.Font.GothamBold
		kbBtn.TextSize = 10
		kbBtn.TextTruncate = Enum.TextTruncate.AtEnd
		kbBtn.BorderSizePixel = 0
		kbBtn.AutoButtonColor = false
		kbBtn.ZIndex = 6
		kbBtn.Parent = kbRow
		addCorner(kbBtn, 6)
		local kbStroke = addStroke(kbBtn, lightenColor(currentAccentColor, 0.35), 1.2)
		table.insert(extraKeybindBtns, kbBtn)
		table.insert(extraKeybindStrokes, kbStroke)

		attachButtonBounce(kbBtn, {
			ScaleMultiplier = 0.85,
			DownColor = Color3.fromRGB(42, 46, 62),
			GetReleaseColor = function()
				return listening and currentAccentColor or (currentHeaderBgColor or DefaultTheme.HeaderBg)
			end,
		})

		kbBtn.MouseButton1Click:Connect(function()
			listening = true
			kbBtn.Text = "..."
			kbBtn.BackgroundColor3 = currentAccentColor
		end)

		table.insert(extraKeybindResetters, function(shouldFire)
			listening = false
			currentKey = defaultKey
			extraKeybindValues[id] = currentKey
			kbBtn.Text = keyToText(currentKey)
			kbBtn.BackgroundColor3 = currentHeaderBgColor or DefaultTheme.HeaderBg
			if shouldFire and type(onChanged) == "function" then
				task.spawn(safeCall, onChanged, currentKey)
			end
		end)

		track(UIS.InputBegan:Connect(function(input, processed)
			if isDestroyed then return end
			if listening then
				if input.UserInputType == Enum.UserInputType.Keyboard then
					listening = false
					if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Backspace then
						currentKey = Enum.KeyCode.Unknown
						extraKeybindValues[id] = currentKey
						kbBtn.Text = "None"
						kbBtn.BackgroundColor3 = currentHeaderBgColor or DefaultTheme.HeaderBg
						if type(onChanged) == "function" then
							task.spawn(safeCall, onChanged, currentKey)
						end
					elseif input.KeyCode ~= Enum.KeyCode.Unknown then
						currentKey = input.KeyCode
						extraKeybindValues[id] = currentKey
						kbBtn.Text = keyToText(currentKey)
						kbBtn.BackgroundColor3 = currentHeaderBgColor or DefaultTheme.HeaderBg
						notify(labelStr .. " -> " .. keyToText(currentKey))
						if type(onChanged) == "function" then
							task.spawn(safeCall, onChanged, currentKey)
						end
					end
				end
				return
			end

			if not processed and input.UserInputType == Enum.UserInputType.Keyboard then
				if typeof(currentKey) == "EnumItem" and currentKey ~= Enum.KeyCode.Unknown and input.KeyCode == currentKey then
					if type(onPress) == "function" then
						task.spawn(safeCall, onPress, currentKey)
					end
				end
			end
		end))

		if targetParent == mainPage then
			mainContentHeight = yPos + rowHeight
			if autoFitHeight and not manualResizeActive then
				syncPanelHeight(true)
			end
		end

		return id
	end

	function controller:GetKeybindValue(id)
		return extraKeybindValues[id]
	end

	function controller:SetKeybindValue(id, keyCode)
		if extraKeybindValues[id] ~= nil then
			extraKeybindValues[id] = keyCode
		end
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
		lRow.Size = UDim2.new(1, -6, 0, rowHeight)
		lRow.Position = UDim2.fromOffset(0, yPos)
		lRow.BackgroundColor3 = row.BackgroundColor3
		lRow.BorderSizePixel = 0
		lRow.ZIndex = 4
		lRow.Parent = targetParent
		addCorner(lRow, 8)
		table.insert(rowStrokesList, addStroke(lRow, lightenColor(currentStrokeColor or DefaultTheme.Stroke, 0.2), 1.2))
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
			if autoFitHeight and not manualResizeActive then
				syncPanelHeight(true)
			end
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
		local defaultVal = math.clamp(sliderOpts.Default or minVal, minVal, maxVal)
		local currentVal = defaultVal
		local suffix = sliderOpts.Suffix or ""
		local onChange = sliderOpts.OnChange

		sliderValues[id] = currentVal
		local yPos = mainContentHeight + 6
		local rowHeight = 36

		local sRow = Instance.new("Frame")
		sRow.Name = "Slider_" .. id
		sRow.Size = UDim2.new(1, -6, 0, rowHeight)
		sRow.Position = UDim2.fromOffset(0, yPos)
		sRow.BackgroundColor3 = row.BackgroundColor3
		sRow.BorderSizePixel = 0
		sRow.ZIndex = 4
		sRow.Parent = mainPage
		addCorner(sRow, 8)
		table.insert(rowStrokesList, addStroke(sRow, lightenColor(currentStrokeColor or DefaultTheme.Stroke, 0.2), 1.2))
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

		local function setSliderVal(val, shouldFire)
			local clamped = math.clamp(math.floor(val + 0.5), minVal, maxVal)
			local r = (maxVal > minVal) and ((clamped - minVal) / (maxVal - minVal)) or 0
			fillBar.Size = UDim2.fromScale(r, 1)
			sLabel.Text = text .. ": " .. tostring(clamped) .. suffix
			currentVal = clamped
			sliderValues[id] = clamped
			if shouldFire ~= false and type(onChange) == "function" then
				safeCall(onChange, clamped)
			end
		end

		local draggingSlider = nil
		local function applyX(xPos)
			local r = math.clamp((xPos - trackBar.AbsolutePosition.X) / math.max(trackBar.AbsoluteSize.X, 1), 0, 1)
			local val = minVal + (maxVal - minVal) * r
			setSliderVal(val, true)
		end

		table.insert(sliderResetters, function(shouldFire)
			setSliderVal(defaultVal, shouldFire)
		end)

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
		if autoFitHeight and not manualResizeActive then
			syncPanelHeight(true)
		end

		return id
	end

	function controller:GetSliderValue(id)
		return sliderValues[id]
	end

	function controller:SetVisible(visible)
		if isDestroyed then return end
		local show = visible == true
		if show then
			clampRootToViewport()
			root.Visible = true
			uiScale.Scale = targetScale * 0.85
			tween(uiScale, { Scale = targetScale }, 0.35, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out)
		else
			local t = tween(uiScale, { Scale = targetScale * 0.85 }, 0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			t.Completed:Connect(function()
				if isDestroyed or root.Visible == false then return end
				root.Visible = false
				uiScale.Scale = targetScale
			end)
		end
	end

	function controller:Destroy()
		if isDestroyed then return end
		isDestroyed = true
		antiAfkEnabled = false
		if lowGfxEnabled then
			applyLowGraphics(false)
		end
		for _, conn in ipairs(connections) do
			pcall(function()
				conn:Disconnect()
			end)
		end
		table.clear(connections)
		if gui and gui.Parent then
			gui:Destroy()
		end
	end

	function controller:Unload()
		self:Destroy()
	end

	task.spawn(function()
		while not isDestroyed do
			task.wait(120)
			if isDestroyed then break end
			if antiAfkEnabled and player then
				pcall(function()
					VirtualUser:CaptureController()
					VirtualUser:ClickButton2(Vector2.new())
				end)
			end
		end
	end)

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
		showToast = not showToast
		toastToggleBtn.Text = "Toast: " .. (showToast and "ON" or "OFF")
		saveSettingsNow()
		if showToast then
			notify("Toast diaktifkan")
		end
	end)

	floatToggleBtn.MouseButton1Click:Connect(function()
		showFloatingButton = not showFloatingButton
		floatToggleBtn.Text = "Float Btn: " .. (showFloatingButton and "ON" or "OFF")
		if floatBtnRef then
			floatBtnRef.Visible = showFloatingButton
		end
		saveSettingsNow()
	end)

	sideLightToggleBtn.MouseButton1Click:Connect(function()
		controller:SetSideLights(not sideLightsEnabled, true)
		notify("Side Light: " .. (sideLightsEnabled and "ON" or "OFF"))
	end)

	fpsCapBtn.MouseButton1Click:Connect(function()
		local curIdx = table.find(FpsPresets, currentFpsCap) or 4
		local nextCap = FpsPresets[(curIdx % #FpsPresets) + 1]
		local okCap, appliedCap = controller:SetFpsCap(nextCap, true)
		if okCap then
			notify("FPS Cap: " .. (appliedCap > 0 and tostring(appliedCap) or "Uncap"))
		else
			notify("FPS Cap: " .. (appliedCap > 0 and tostring(appliedCap) or "Uncap") .. " (executor tidak mendukung)")
		end
	end)

	lowGfxBtn.MouseButton1Click:Connect(function()
		controller:SetLowGraphics(not lowGfxEnabled, true)
		notify("Low GFX: " .. (lowGfxEnabled and "ON" or "OFF"))
	end)

	liveStatsToggleBtn.MouseButton1Click:Connect(function()
		controller:SetLiveStats(not showLiveStats, true)
		notify("Stats: " .. (showLiveStats and "ON" or "OFF"))
	end)

	unloadUiBtn.MouseButton1Click:Connect(function()
		bounceButton(unloadUiBtn, 0.85)
		controller:Unload()
	end)

	resetSizeBtn.MouseButton1Click:Connect(function()
		controller:FitToContent()
		notify("Ukuran disesuaikan dengan layar")
	end)

	resetAllBtn.MouseButton1Click:Connect(function()
		controller:ResetAll(true)
	end)

	mainTabBtn.MouseButton1Click:Connect(function()
		controller:SelectTab(1)
	end)
	settingTabBtn.MouseButton1Click:Connect(function()
		controller:SelectTab(2)
	end)

	nextThemeBtn.MouseButton1Click:Connect(function()
		local picked = controller:NextTheme()
		notify("Theme: " .. picked)
	end)
	for tName, cBtn in pairs(chipButtons) do
		cBtn.MouseButton1Click:Connect(function()
			if controller:SetTheme(tName, true) then
				notify("Theme: " .. tName)
			end
		end)
	end

	bindSafeTap(row, btn, function(xPos)
		spawnRipple(mainRippleClip, xPos)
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

	local floatDragInput = nil
	local floatDragStart = nil
	local floatStartPos = nil
	local floatMovedFar = false
	local FLOAT_DRAG_SLOP = 6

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
		if floatDragInput == input then
			local wasTap = not floatMovedFar
			floatDragInput = nil
			floatDragStart = nil
			floatStartPos = nil
			floatMovedFar = false
			clampFloatToViewport()
			shouldSavePos = true
			if wasTap and floatBtnRef then
				bounceButton(floatBtnRef, 0.85)
				controller:SetVisible(not root.Visible)
			end
		end
		if shouldSavePos then
			clampRootToViewport()
			saveSettingsNow()
		end
	end))

	track(UIS.InputChanged:Connect(function(input)
		if floatDragInput and floatBtnRef then
			if input == floatDragInput or (floatDragInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement) then
				local delta = input.Position - floatDragStart
				if delta.Magnitude > FLOAT_DRAG_SLOP then
					floatMovedFar = true
				end
				floatBtnRef.Position = UDim2.new(
					floatStartPos.X.Scale,
					floatStartPos.X.Offset + delta.X,
					floatStartPos.Y.Scale,
					floatStartPos.Y.Offset + delta.Y
				)
			end
			return
		end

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
				enforceDeviceBounds()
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
		if isDestroyed or not gui.Parent then return end

		statsAccum += dt
		frameCount += 1
		if statsAccum >= 0.5 then
			local fps = math.clamp(math.floor((frameCount / statsAccum) + 0.5), 1, 999)
			local ping = getPingMs()
			local pingText = ping and (tostring(ping) .. "ms") or "--ms"
			liveStatsLabel.Text = ("FPS: %d | Ping: %s | %s"):format(fps, pingText, formatDuration(os.clock() - startClock))
			refreshMinimizedSubtext()
			statsAccum = 0
			frameCount = 0
		end

		if not root.Visible then return end

		local wave = (math.sin(os.clock() * 3.4) + 1) * 0.5

		if state then
			liveDot.BackgroundTransparency = 0.1 + wave * 0.65
		else
			liveDot.BackgroundTransparency = 0.25 + wave * 0.35
		end

		if isMinimized then
			lightPhase = (lightPhase + dt * 110) % 360
			borderLightGrad.Rotation = lightPhase
			accentBar.BackgroundColor3 = state and lightenColor(currentAccentColor, 0.32) or currentAccentColor
			accentBar.BackgroundTransparency = 0.1 + wave * 0.35
			statusLabel.TextColor3 = state and lightenColor(currentAccentColor, 0.32) or DefaultTheme.TextMuted
			return
		end

		accentBar.BackgroundColor3 = currentAccentColor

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

	local floatBtn = Instance.new("TextButton")
	floatBtn.Name = "FloatingToggle"
	floatBtn.Text = "≡"
	floatBtn.Size = UDim2.fromOffset(42, 42)
	floatBtn.Position = defaultFloatPos
	floatBtn.BackgroundColor3 = DefaultTheme.PanelBg
	floatBtn.TextColor3 = DefaultTheme.TextMain
	floatBtn.TextSize = 22
	floatBtn.Font = Enum.Font.GothamBold
	floatBtn.BorderSizePixel = 0
	floatBtn.AutoButtonColor = false
	floatBtn.Active = true
	floatBtn.Visible = showFloatingButton
	floatBtn.Parent = gui
	addCorner(floatBtn, 21)
	addStroke(floatBtn, DefaultTheme.Accent, 1.5)
	floatBtnRef = floatBtn

	attachButtonBounce(floatBtn, {
		ScaleMultiplier = 0.85,
		DownColor = Color3.fromRGB(42, 46, 62),
		GetReleaseColor = function()
			return frame.BackgroundColor3
		end,
	})

	enforceDeviceBounds()
	clampFloatToViewport()

	local camObj = workspace.CurrentCamera
	if camObj then
		track(camObj:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			if isDestroyed then return end
			enforceDeviceBounds()
			clampFloatToViewport()
		end))
	end

	floatBtn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			floatDragInput = input
			floatDragStart = input.Position
			floatStartPos = floatBtn.Position
			floatMovedFar = false
		end
	end)

	track(UIS.InputBegan:Connect(function(input, processed)
		if not processed and input.KeyCode == toggleKey then
			controller:SetVisible(not root.Visible)
		end
	end))

	gui.Destroying:Connect(function()
		isDestroyed = true
		for _, conn in ipairs(connections) do
			pcall(function()
				conn:Disconnect()
			end)
		end
		table.clear(connections)
	end)

	return controller
end

return SimpleAutoGui
