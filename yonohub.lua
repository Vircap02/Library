local Players = game:GetService("Players")

local SimpleAutoGui = {}
SimpleAutoGui.__index = SimpleAutoGui

local DefaultTheme = {
	PanelBg = Color3.fromRGB(18, 20, 26),
	HeaderBg = Color3.fromRGB(25, 28, 36),
	RowBg = Color3.fromRGB(27, 31, 40),
	Stroke = Color3.fromRGB(52, 59, 76),
	TextMain = Color3.fromRGB(240, 244, 250),
	TextMuted = Color3.fromRGB(150, 160, 178),
	OnBg = Color3.fromRGB(34, 158, 92),
	OnStroke = Color3.fromRGB(72, 205, 132),
	OffBg = Color3.fromRGB(156, 48, 58),
	OffStroke = Color3.fromRGB(214, 92, 104),
	Accent = Color3.fromRGB(88, 138, 255),
}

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

function SimpleAutoGui.new(options)
	options = options or {}

	local player = options.Player or Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")
	local titleText = options.Title or "AUTO CONTROL"
	local idleSubtitle = options.Subtitle or "Ready"
	local activeSubtitle = options.ActiveSubtitle or "Auto Play Active"
	local initialState = options.InitialAutoPlay == true
	local onToggleCallback = options.OnToggle

	-- Hindari duplikasi GUI jika dipanggil ulang
	local existing = playerGui:FindFirstChild("SimpleAutoGui")
	if existing then
		existing:Destroy()
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "SimpleAutoGui"
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = playerGui

	local frame = Instance.new("Frame")
	frame.Name = "MainPanel"
	frame.Size = UDim2.fromOffset(264, 108)
	frame.Position = options.Position or UDim2.new(0.5, -132, 0.22, 0)
	frame.BackgroundColor3 = DefaultTheme.PanelBg
	frame.BorderSizePixel = 0
	frame.Active = true
	frame.Draggable = true
	frame.Parent = gui
	addCorner(frame, 12)
	addStroke(frame, DefaultTheme.Stroke, 1.2)

	-- Header Bar
	local header = Instance.new("Frame")
	header.Name = "Header"
	header.Size = UDim2.new(1, 0, 0, 42)
	header.BackgroundColor3 = DefaultTheme.HeaderBg
	header.BorderSizePixel = 0
	header.Parent = frame
	addCorner(header, 12)

	local headerFix = Instance.new("Frame")
	headerFix.Size = UDim2.new(1, 0, 0, 12)
	headerFix.Position = UDim2.new(0, 0, 1, -12)
	headerFix.BackgroundColor3 = DefaultTheme.HeaderBg
	headerFix.BorderSizePixel = 0
	headerFix.Parent = header

	local accentBar = Instance.new("Frame")
	accentBar.Size = UDim2.fromOffset(4, 18)
	accentBar.Position = UDim2.fromOffset(12, 12)
	accentBar.BackgroundColor3 = DefaultTheme.Accent
	accentBar.BorderSizePixel = 0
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
	minimizeBtn.Parent = header
	addCorner(minimizeBtn, 7)
	addStroke(minimizeBtn, DefaultTheme.Stroke, 1)

	-- Container Toggle
	local content = Instance.new("Frame")
	content.Name = "Content"
	content.Size = UDim2.new(1, 0, 1, -42)
	content.Position = UDim2.fromOffset(0, 42)
	content.BackgroundTransparency = 1
	content.Parent = frame

	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 10)
	padding.PaddingBottom = UDim.new(0, 10)
	padding.PaddingLeft = UDim.new(0, 10)
	padding.PaddingRight = UDim.new(0, 10)
	padding.Parent = content

	local isMinimized = false
	minimizeBtn.MouseButton1Click:Connect(function()
		isMinimized = not isMinimized
		content.Visible = not isMinimized
		minimizeBtn.Text = isMinimized and "+" or "-"
		frame.Size = isMinimized and UDim2.fromOffset(264, 42) or UDim2.fromOffset(264, 108)
	end)

	local row = Instance.new("Frame")
	row.Name = "Auto PlayRow"
	row.Size = UDim2.new(1, 0, 0, 46)
	row.BackgroundColor3 = DefaultTheme.RowBg
	row.BorderSizePixel = 0
	row.Parent = content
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
	label.Parent = row

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.fromOffset(64, 28)
	btn.Position = UDim2.new(1, -74, 0.5, -14)
	btn.BorderSizePixel = 0
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 11
	btn.AutoButtonColor = true
	btn.Parent = row
	addCorner(btn, 7)
	local btnStroke = addStroke(btn, initialState and DefaultTheme.OnStroke or DefaultTheme.OffStroke, 1)

	local state = initialState
	local customStatus = nil

	local function refreshVisual()
		btn.Text = state and "ON" or "OFF"
		btn.BackgroundColor3 = state and DefaultTheme.OnBg or DefaultTheme.OffBg
		btnStroke.Color = state and DefaultTheme.OnStroke or DefaultTheme.OffStroke
		statusLabel.Text = customStatus or (state and activeSubtitle or idleSubtitle)
	end

	refreshVisual()

	local controller = {
		ScreenGui = gui,
		MainPanel = frame,
	}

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

	function controller:SetVisible(visible)
		gui.Enabled = visible == true
	end

	function controller:Destroy()
		gui:Destroy()
	end

	local function toggle()
		controller:SetState(not state, true)
	end

	btn.MouseButton1Click:Connect(toggle)
	row.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			toggle()
		end
	end)

	return controller
end

return SimpleAutoGui