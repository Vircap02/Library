local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local SimpleAutoGui = {}
SimpleAutoGui.__index = SimpleAutoGui

local DefaultTheme = {
	PanelBg = Color3.fromRGB(18, 20, 26),
	HeaderBg = Color3.fromRGB(25, 28, 36),
	RowBg = Color3.fromRGB(27, 31, 40),
	ItemBg = Color3.fromRGB(34, 39, 51),
	Stroke = Color3.fromRGB(52, 59, 76),
	TextMain = Color3.fromRGB(240, 244, 250),
	TextMuted = Color3.fromRGB(150, 160, 178),
	OnBg = Color3.fromRGB(34, 158, 92),
	OnStroke = Color3.fromRGB(72, 205, 132),
	OffBg = Color3.fromRGB(156, 48, 58),
	OffStroke = Color3.fromRGB(214, 92, 104),
	Accent = Color3.fromRGB(88, 138, 255),
}

local HEADER_HEIGHT = 42
local ROW_HEIGHT = 46
local ROW_GAP = 8
local PAD_Y = 10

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

	local existing = playerGui:FindFirstChild("SimpleAutoGui")
	if existing then
		existing:Destroy()
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "SimpleAutoGui"
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = playerGui

	local rowCount = 0
	local extraDropdownHeight = 0
	local isMinimized = false

	local frame = Instance.new("Frame")
	frame.Name = "MainPanel"
	frame.Size = UDim2.fromOffset(276, HEADER_HEIGHT + PAD_Y * 2)
	frame.Position = options.Position or UDim2.new(0.5, -138, 0.18, 0)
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
	header.Size = UDim2.new(1, 0, 0, HEADER_HEIGHT)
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

	-- Container Kontrol
	local content = Instance.new("Frame")
	content.Name = "Content"
	content.Size = UDim2.new(1, 0, 1, -HEADER_HEIGHT)
	content.Position = UDim2.fromOffset(0, HEADER_HEIGHT)
	content.BackgroundTransparency = 1
	content.Parent = frame

	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, PAD_Y)
	padding.PaddingBottom = UDim.new(0, PAD_Y)
	padding.PaddingLeft = UDim.new(0, 10)
	padding.PaddingRight = UDim.new(0, 10)
	padding.Parent = content

	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, ROW_GAP)
	layout.Parent = content

	local function updatePanelSize()
		if isMinimized then
			frame.Size = UDim2.fromOffset(276, HEADER_HEIGHT)
			return
		end
		local rowsTotal = rowCount > 0 and (rowCount * ROW_HEIGHT + (rowCount - 1) * ROW_GAP) or 0
		frame.Size = UDim2.fromOffset(276, HEADER_HEIGHT + PAD_Y * 2 + rowsTotal + extraDropdownHeight)
	end

	minimizeBtn.MouseButton1Click:Connect(function()
		isMinimized = not isMinimized
		content.Visible = not isMinimized
		minimizeBtn.Text = isMinimized and "+" or "-"
		updatePanelSize()
	end)

	local function createRow(name)
		rowCount += 1
		local row = Instance.new("Frame")
		row.Name = name .. "Row"
		row.LayoutOrder = rowCount
		row.Size = UDim2.new(1, 0, 0, ROW_HEIGHT)
		row.BackgroundColor3 = DefaultTheme.RowBg
		row.BorderSizePixel = 0
		row.Parent = content
		addCorner(row, 9)
		addStroke(row, DefaultTheme.Stroke, 1)
		updatePanelSize()
		return row
	end

	local state = initialState
	local customStatus = nil

	local function refreshStatus()
		statusLabel.Text = customStatus or (state and activeSubtitle or idleSubtitle)
	end

	local controller = {
		ScreenGui = gui,
		MainPanel = frame,
	}

	function controller:GetState()
		return state
	end

	function controller:SetStatus(text)
		customStatus = text
		refreshStatus()
	end

	function controller:SetVisible(visible)
		gui.Enabled = visible == true
	end

	function controller:Destroy()
		gui:Destroy()
	end

	-- 1. Toggle utama (Auto Play)
	local toggleRow = createRow(options.ToggleLabel or "Auto Play")

	local toggleLabel = Instance.new("TextLabel")
	toggleLabel.Size = UDim2.new(1, -86, 1, 0)
	toggleLabel.Position = UDim2.fromOffset(12, 0)
	toggleLabel.BackgroundTransparency = 1
	toggleLabel.Text = options.ToggleLabel or "Auto Play"
	toggleLabel.TextColor3 = DefaultTheme.TextMain
	toggleLabel.TextXAlignment = Enum.TextXAlignment.Left
	toggleLabel.Font = Enum.Font.GothamSemibold
	toggleLabel.TextSize = 13
	toggleLabel.Parent = toggleRow

	local toggleBtn = Instance.new("TextButton")
	toggleBtn.Size = UDim2.fromOffset(64, 28)
	toggleBtn.Position = UDim2.new(1, -74, 0.5, -14)
	toggleBtn.BorderSizePixel = 0
	toggleBtn.Font = Enum.Font.GothamBold
	toggleBtn.TextSize = 11
	toggleBtn.AutoButtonColor = true
	toggleBtn.Parent = toggleRow
	addCorner(toggleBtn, 7)
	local toggleStroke = addStroke(toggleBtn, state and DefaultTheme.OnStroke or DefaultTheme.OffStroke, 1)

	local function paintToggle()
		toggleBtn.Text = state and "ON" or "OFF"
		toggleBtn.BackgroundColor3 = state and DefaultTheme.OnBg or DefaultTheme.OffBg
		toggleStroke.Color = state and DefaultTheme.OnStroke or DefaultTheme.OffStroke
		refreshStatus()
	end

	function controller:SetState(newState, fireCallback)
		state = newState == true
		paintToggle()
		if fireCallback and type(onToggleCallback) == "function" then
			task.spawn(onToggleCallback, state)
		end
	end

	paintToggle()

	local function handleToggle()
		controller:SetState(not state, true)
	end

	toggleBtn.MouseButton1Click:Connect(handleToggle)
	toggleRow.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			handleToggle()
		end
	end)

	-- 2. Komponen Slider
	function controller:AddSlider(cfg)
		cfg = cfg or {}
		local minVal = tonumber(cfg.Min) or 0
		local maxVal = tonumber(cfg.Max) or 100
		local step = tonumber(cfg.Step) or 1
		local suffix = cfg.Suffix or ""
		local callback = cfg.Callback

		local row = createRow(cfg.Label or "Slider")

		local title = Instance.new("TextLabel")
		title.Size = UDim2.new(1, -76, 0, 18)
		title.Position = UDim2.fromOffset(12, 4)
		title.BackgroundTransparency = 1
		title.Text = cfg.Label or "Slider"
		title.TextColor3 = DefaultTheme.TextMain
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.Font = Enum.Font.GothamSemibold
		title.TextSize = 12
		title.Parent = row

		local valLabel = Instance.new("TextLabel")
		valLabel.Size = UDim2.fromOffset(64, 18)
		valLabel.Position = UDim2.new(1, -76, 0, 4)
		valLabel.BackgroundTransparency = 1
		valLabel.TextColor3 = DefaultTheme.Accent
		valLabel.TextXAlignment = Enum.TextXAlignment.Right
		valLabel.Font = Enum.Font.GothamBold
		valLabel.TextSize = 11
		valLabel.Parent = row

		local track = Instance.new("Frame")
		track.Size = UDim2.new(1, -24, 0, 8)
		track.Position = UDim2.fromOffset(12, 28)
		track.BackgroundColor3 = DefaultTheme.ItemBg
		track.BorderSizePixel = 0
		track.Parent = row
		addCorner(track, 4)

		local fill = Instance.new("Frame")
		fill.Size = UDim2.new(0, 0, 1, 0)
		fill.BackgroundColor3 = DefaultTheme.Accent
		fill.BorderSizePixel = 0
		fill.Parent = track
		addCorner(fill, 4)

		local currentVal = math.clamp(tonumber(cfg.Default) or minVal, minVal, maxVal)
		local dragging = false

		local function roundToStep(v)
			if step <= 0 then
				return v
			end
			local snapped = minVal + math.floor(((v - minVal) / step) + 0.5) * step
			return math.clamp(tonumber(string.format("%.4f", snapped)) or minVal, minVal, maxVal)
		end

		local function setValue(v, fire)
			currentVal = roundToStep(v)
			local ratio = (maxVal > minVal) and ((currentVal - minVal) / (maxVal - minVal)) or 0
			fill.Size = UDim2.new(math.clamp(ratio, 0, 1), 0, 1, 0)
			valLabel.Text = tostring(currentVal) .. suffix
			if fire and type(callback) == "function" then
				task.spawn(callback, currentVal)
			end
		end

		local function updateFromInputX(inputX)
			local absPos = track.AbsolutePosition.X
			local absSize = track.AbsoluteSize.X
			if absSize <= 0 then
				return
			end
			local alpha = math.clamp((inputX - absPos) / absSize, 0, 1)
			setValue(minVal + alpha * (maxVal - minVal), true)
		end

		track.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				updateFromInputX(input.Position.X)
			end
		end)

		UserInputService.InputChanged:Connect(function(input)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				updateFromInputX(input.Position.X)
			end
		end)

		UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = false
			end
		end)

		setValue(currentVal, false)

		return {
			GetValue = function()
				return currentVal
			end,
			SetValue = function(v, fire)
				setValue(v, fire)
			end,
		}
	end

	-- 3. Komponen Button
	function controller:AddButton(cfg)
		cfg = cfg or {}
		local row = createRow(cfg.Label or "Button")

		local title = Instance.new("TextLabel")
		title.Size = UDim2.new(1, -102, 1, 0)
		title.Position = UDim2.fromOffset(12, 0)
		title.BackgroundTransparency = 1
		title.Text = cfg.Label or "Action"
		title.TextColor3 = DefaultTheme.TextMain
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.Font = Enum.Font.GothamSemibold
		title.TextSize = 13
		title.Parent = row

		local actionBtn = Instance.new("TextButton")
		actionBtn.Size = UDim2.fromOffset(84, 28)
		actionBtn.Position = UDim2.new(1, -94, 0.5, -14)
		actionBtn.BackgroundColor3 = DefaultTheme.Accent
		actionBtn.Text = cfg.ButtonText or "Run"
		actionBtn.TextColor3 = DefaultTheme.TextMain
		actionBtn.Font = Enum.Font.GothamBold
		actionBtn.TextSize = 11
		actionBtn.AutoButtonColor = true
		actionBtn.BorderSizePixel = 0
		actionBtn.Parent = row
		addCorner(actionBtn, 7)

		actionBtn.MouseButton1Click:Connect(function()
			if type(cfg.Callback) == "function" then
				task.spawn(cfg.Callback)
			end
		end)

		return actionBtn
	end

	-- 4. Komponen Dropdown
	function controller:AddDropdown(cfg)
		cfg = cfg or {}
		local optionsList = cfg.Options or { "Option 1", "Option 2" }
		local selected = cfg.Default or optionsList[1] or "Select"
		local callback = cfg.Callback
		local isOpen = false

		local row = createRow(cfg.Label or "Dropdown")
		row.ClipsDescendants = false
		row.ZIndex = 4

		local title = Instance.new("TextLabel")
		title.Size = UDim2.new(0.45, -12, 1, 0)
		title.Position = UDim2.fromOffset(12, 0)
		title.BackgroundTransparency = 1
		title.Text = cfg.Label or "Mode"
		title.TextColor3 = DefaultTheme.TextMain
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.Font = Enum.Font.GothamSemibold
		title.TextSize = 12
		title.ZIndex = 4
		title.Parent = row

		local dropBtn = Instance.new("TextButton")
		dropBtn.Size = UDim2.new(0.52, -8, 0, 28)
		dropBtn.Position = UDim2.new(0.48, 0, 0.5, -14)
		dropBtn.BackgroundColor3 = DefaultTheme.ItemBg
		dropBtn.Text = tostring(selected) .. "  v"
		dropBtn.TextColor3 = DefaultTheme.TextMain
		dropBtn.Font = Enum.Font.GothamSemibold
		dropBtn.TextSize = 11
		dropBtn.AutoButtonColor = true
		dropBtn.BorderSizePixel = 0
		dropBtn.ZIndex = 5
		dropBtn.Parent = row
		addCorner(dropBtn, 7)
		addStroke(dropBtn, DefaultTheme.Stroke, 1)

		local itemHeight = 26
		local listFrame = Instance.new("Frame")
		listFrame.Size = UDim2.new(0.52, -8, 0, #optionsList * itemHeight + 6)
		listFrame.Position = UDim2.new(0.48, 0, 1, 4)
		listFrame.BackgroundColor3 = DefaultTheme.HeaderBg
		listFrame.BorderSizePixel = 0
		listFrame.Visible = false
		listFrame.ZIndex = 20
		listFrame.Parent = row
		addCorner(listFrame, 8)
		addStroke(listFrame, DefaultTheme.Stroke, 1)

		local listLayout = Instance.new("UIListLayout")
		listLayout.Padding = UDim.new(0, 2)
		listLayout.Parent = listFrame

		local listPad = Instance.new("UIPadding")
		listPad.PaddingTop = UDim.new(0, 3)
		listPad.PaddingBottom = UDim.new(0, 3)
		listPad.PaddingLeft = UDim.new(0, 3)
		listPad.PaddingRight = UDim.new(0, 3)
		listPad.Parent = listFrame

		local function setOpen(openState)
			if isOpen == openState then
				return
			end
			isOpen = openState
			listFrame.Visible = isOpen
			local added = isOpen and (listFrame.Size.Y.Offset + 6) or 0
			extraDropdownHeight += added
			updatePanelSize()
		end

		local function selectOption(opt, fire)
			selected = opt
			dropBtn.Text = tostring(selected) .. "  v"
			setOpen(false)
			if fire and type(callback) == "function" then
				task.spawn(callback, selected)
			end
		end

		for _, opt in ipairs(optionsList) do
			local optBtn = Instance.new("TextButton")
			optBtn.Size = UDim2.new(1, 0, 0, itemHeight - 2)
			optBtn.BackgroundColor3 = DefaultTheme.RowBg
			optBtn.Text = tostring(opt)
			optBtn.TextColor3 = DefaultTheme.TextMain
			optBtn.Font = Enum.Font.Gotham
			optBtn.TextSize = 11
			optBtn.AutoButtonColor = true
			optBtn.BorderSizePixel = 0
			optBtn.ZIndex = 21
			optBtn.Parent = listFrame
			addCorner(optBtn, 6)

			optBtn.MouseButton1Click:Connect(function()
				selectOption(opt, true)
			end)
		end

		dropBtn.MouseButton1Click:Connect(function()
			setOpen(not isOpen)
		end)

		return {
			GetValue = function()
				return selected
			end,
			SetValue = function(opt, fire)
				selectOption(opt, fire)
			end,
		}
	end

	return controller
end

return SimpleAutoGui
