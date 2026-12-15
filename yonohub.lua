local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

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
	local toggleKey = options.ToggleKey or Enum.KeyCode.RightShift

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

	local connections = {}
	local function track(conn)
		table.insert(connections, conn)
		return conn
	end

	local baseWidth = 268
	local baseFullHeight = 114
	local baseMinHeight = 44
	local extraHeight = 0

	-- Wrapper luar untuk efek 3D shadow & scale tanpa mengubah ukuran/elemen MainPanel asli
	local wrapper = Instance.new("Frame")
	wrapper.Name = "PanelWrapper"
	wrapper.Size = UDim2.fromOffset(baseWidth, baseFullHeight)
	wrapper.Position = options.Position or UDim2.new(0.5, -134, 0.22, 0)
	wrapper.BackgroundTransparency = 1
	wrapper.Parent = gui

	local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
	local uiScale = Instance.new("UIScale")
	uiScale.Scale = math.clamp(math.min(1, (viewport.Y - 70) / 140), 0.75, 1.15)
	uiScale.Parent = wrapper

	local shadows = {}
	for i = 4, 1, -1 do
		local sh = Instance.new("Frame")
		sh.Name = "Shadow3D_" .. i
		sh.Size = UDim2.fromScale(1, 1)
		sh.Position = UDim2.fromOffset(i, i)
		sh.BackgroundColor3 = DefaultTheme.Shadow
		sh.BackgroundTransparency = 0.28 + (i - 1) * 0.16
		sh.BorderSizePixel = 0
		sh.ZIndex = 0
		sh.Parent = wrapper
		addCorner(sh, 12)
		table.insert(shadows, sh)
	end

	-- === ELEMEN UI PERTAMA (TIDAK DIUBAH) ===
	local frame = Instance.new("Frame")
	frame.Name = "MainPanel"
	frame.Size = UDim2.fromOffset(264, 108)
	frame.Position = options.Position or UDim2.new(0.5, -132, 0.22, 0)
	frame.BackgroundColor3 = DefaultTheme.PanelBg
	frame.BorderSizePixel = 0
	frame.Active = true
	frame.Draggable = true
	frame.ZIndex = 2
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

	local function syncWrapperToPanel()
		wrapper.Position = frame.Position
		if isMinimized then
			wrapper.Size = UDim2.fromOffset(baseWidth, baseMinHeight)
		else
			wrapper.Size = UDim2.fromOffset(baseWidth, baseFullHeight + extraHeight)
		end
	end

	minimizeBtn.MouseButton1Click:Connect(function()
		isMinimized = not isMinimized
		content.Visible = not isMinimized
		minimizeBtn.Text = isMinimized and "+" or "-"
		if isMinimized then
			frame.Size = UDim2.fromOffset(264, 42)
			tween(wrapper, { Size = UDim2.fromOffset(baseWidth, baseMinHeight) }, 0.18)
		else
			frame.Size = UDim2.fromOffset(264, 108 + extraHeight)
			tween(wrapper, { Size = UDim2.fromOffset(baseWidth, baseFullHeight + extraHeight) }, 0.18)
		end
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

	-- === BUMBU TAMBAHAN (RIPPLE, TOAST, FLOATING BTN, SLIDER, TEMA & TRANSPARANSI) ===
	row.ClipsDescendants = true

	local function spawnRipple(xPos)
		local scaleVal = uiScale.Scale > 0 and uiScale.Scale or 1
		local localX = (xPos - row.AbsolutePosition.X) / scaleVal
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

	local function refreshVisual()
		btn.Text = state and "ON" or "OFF"
		btn.BackgroundColor3 = state and DefaultTheme.OnBg or DefaultTheme.OffBg
		btnStroke.Color = state and DefaultTheme.OnStroke or DefaultTheme.OffStroke
		statusLabel.Text = customStatus or (state and activeSubtitle or idleSubtitle)
	end

	refreshVisual()

	-- Animasi muncul awal pada wrapper
	local targetScale = uiScale.Scale
	uiScale.Scale = targetScale * 0.75
	tween(uiScale, { Scale = targetScale }, 0.3, Enum.EasingStyle.Back)

	-- Sinkronisasi posisi wrapper saat frame di-drag
	track(frame:GetPropertyChangedSignal("Position"):Connect(function()
		wrapper.Position = frame.Position
	end))
	syncWrapperToPanel()

	local sliderValues = {}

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

	function controller:Notify(text)
		notify(text)
	end

	function controller:SetTheme(themeNameOrTable)
		local t = type(themeNameOrTable) == "table" and themeNameOrTable or ColorThemes[themeNameOrTable]
		if not t then return false end
		if t.Accent then accentBar.BackgroundColor3 = t.Accent end
		if t.PanelBg then frame.BackgroundColor3 = t.PanelBg end
		if t.HeaderBg then
			header.BackgroundColor3 = t.HeaderBg
			headerFix.BackgroundColor3 = t.HeaderBg
		end
		if t.RowBg then
			row.BackgroundColor3 = t.RowBg
			minimizeBtn.BackgroundColor3 = t.RowBg
		end
		if t.Stroke then
			local fStroke = frame:FindFirstChildOfClass("UIStroke")
			if fStroke then fStroke.Color = t.Stroke end
		end
		return true
	end

	function controller:SetTransparency(percent)
		local p = math.clamp((tonumber(percent) or 0) / 100, 0, 0.9)
		frame.BackgroundTransparency = p
		header.BackgroundTransparency = p
		headerFix.BackgroundTransparency = p
		row.BackgroundTransparency = math.max(p, row.BackgroundTransparency)
		for idx, sh in ipairs(shadows) do
			sh.BackgroundTransparency = math.clamp(0.28 + (idx - 1) * 0.16 + p * 0.5, 0, 1)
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
		extraHeight += 42
		if not isMinimized then
			frame.Size = UDim2.fromOffset(264, 108 + extraHeight)
			wrapper.Size = UDim2.fromOffset(baseWidth, baseFullHeight + extraHeight)
		end

		local sRow = Instance.new("Frame")
		sRow.Name = "Slider_" .. id
		sRow.Size = UDim2.new(1, 0, 0, 36)
		sRow.Position = UDim2.new(0, 0, 0, 52 + (extraHeight - 42))
		sRow.BackgroundColor3 = DefaultTheme.RowBg
		sRow.BorderSizePixel = 0
		sRow.Parent = content
		addCorner(sRow, 8)
		addStroke(sRow, DefaultTheme.Stroke, 1)

		local sLabel = Instance.new("TextLabel")
		sLabel.Size = UDim2.new(1, -16, 0, 16)
		sLabel.Position = UDim2.fromOffset(8, 2)
		sLabel.BackgroundTransparency = 1
		sLabel.Text = text .. ": " .. tostring(currentVal) .. suffix
		sLabel.TextColor3 = DefaultTheme.TextMain
		sLabel.TextXAlignment = Enum.TextXAlignment.Left
		sLabel.Font = Enum.Font.Gotham
		sLabel.TextSize = 11
		sLabel.Parent = sRow

		local trackBar = Instance.new("Frame")
		trackBar.Size = UDim2.new(1, -16, 0, 5)
		trackBar.Position = UDim2.fromOffset(8, 23)
		trackBar.BackgroundColor3 = DefaultTheme.Stroke
		trackBar.BorderSizePixel = 0
		trackBar.Parent = sRow
		addCorner(trackBar, 3)

		local fillBar = Instance.new("Frame")
		local ratio = (maxVal > minVal) and ((currentVal - minVal) / (maxVal - minVal)) or 0
		fillBar.Size = UDim2.fromScale(ratio, 1)
		fillBar.BackgroundColor3 = accentBar.BackgroundColor3
		fillBar.BorderSizePixel = 0
		fillBar.Parent = trackBar
		addCorner(fillBar, 3)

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
		frame.Visible = show
		wrapper.Visible = show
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

	local function toggle(inputPos)
		if inputPos then
			spawnRipple(inputPos.X)
		end
		controller:SetState(not state, true)
		notify((options.ToggleLabel or "Auto Play") .. (state and " ON" or " OFF"))
	end

	btn.MouseButton1Click:Connect(function()
		toggle()
	end)

	row.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			toggle(input.Position)
		end
	end)

	-- Tombol melayang (cocok untuk HP) & Hotkey toggle panel
	if showFloatingButton then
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
		floatBtn.Parent = gui
		addCorner(floatBtn, 21)
		addStroke(floatBtn, DefaultTheme.Accent, 1.5)

		floatBtn.MouseButton1Click:Connect(function()
			controller:SetVisible(not frame.Visible)
		end)
	end

	track(UIS.InputBegan:Connect(function(input, processed)
		if not processed and input.KeyCode == toggleKey then
			controller:SetVisible(not frame.Visible)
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
