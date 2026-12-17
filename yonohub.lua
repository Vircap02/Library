local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Stats = game:GetService("Stats")
local CoreGui = game:GetService("CoreGui")

local YonohubGui = {}
YonohubGui.__index = YonohubGui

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

local function safeCall(fn, ...)
	if type(fn) ~= "function" then return end
	local ok, err = pcall(fn, ...)
	if not ok then
		warn("[YonohubGui Callback Error]:", tostring(err))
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

local function colorToTable(c)
	if typeof(c) == "Color3" then
		return { r = c.R, g = c.G, b = c.B }
	elseif type(c) == "table" then
		return {
			r = tonumber(c.r or c.R or c[1]) or 1,
			g = tonumber(c.g or c.G or c[2]) or 1,
			b = tonumber(c.b or c.B or c[3]) or 1,
		}
	end
	return { r = 1, g = 1, b = 1 }
end

local function tableToColor(t, fallback)
	if typeof(t) == "Color3" then return t end
	if type(t) == "table" then
		local r = tonumber(t.r or t.R or t[1])
		local g = tonumber(t.g or t.G or t[2])
		local b = tonumber(t.b or t.B or t[3])
		if r and g and b then
			return Color3.new(math.clamp(r, 0, 1), math.clamp(g, 0, 1), math.clamp(b, 0, 1))
		end
	end
	return fallback or Color3.fromRGB(88, 138, 255)
end

local function roundStep(val, step, minVal, maxVal)
	local num = tonumber(val) or minVal
	local inc = (type(step) == "number" and step > 0) and step or 1
	local snapped = minVal + math.floor(((num - minVal) / inc) + 0.5) * inc
	local decimals = 0
	local sStr = tostring(inc)
	local dotPos = string.find(sStr, "%.")
	if dotPos then
		decimals = math.clamp(#sStr - dotPos, 0, 4)
	end
	if decimals > 0 then
		local mult = 10 ^ decimals
		snapped = math.floor(snapped * mult + 0.5) / mult
	else
		snapped = math.floor(snapped + 0.5)
	end
	return math.clamp(snapped, minVal, maxVal)
end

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

local function getEnvTable()
	if type(getgenv) == "function" then
		local ok, env = pcall(getgenv)
		if ok and type(env) == "table" then
			return env
		end
	end
	return _G
end

local function resolveGuiParent(playerGui)
	if type(gethui) == "function" then
		local ok, hui = pcall(gethui)
		if ok and typeof(hui) == "Instance" then
			return hui
		end
	end
	if CoreGui then
		local ok = pcall(function()
			local _ = CoreGui.Name
		end)
		if ok then
			return CoreGui
		end
	end
	return playerGui
end

local function applyGuiProtection(screenGui)
	if syn and type(syn.protect_gui) == "function" then
		pcall(syn.protect_gui, screenGui)
	elseif type(protect_gui) == "function" then
		pcall(protect_gui, screenGui)
	end
end

local function cleanupExistingGuis(guiName, playerGui)
	local targets = { playerGui }
	if CoreGui then
		table.insert(targets, CoreGui)
	end
	if type(gethui) == "function" then
		local ok, hui = pcall(gethui)
		if ok and typeof(hui) == "Instance" and not table.find(targets, hui) then
			table.insert(targets, hui)
		end
	end

	for _, parentObj in ipairs(targets) do
		local ok, found = pcall(function()
			return parentObj:FindFirstChild(guiName)
		end)
		if ok and found then
			pcall(function()
				found:Destroy()
			end)
		end
	end
end

local function loadSavedSettings(saveKey)
	local filePath = "YonohubGui_" .. tostring(saveKey) .. ".json"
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
	if env and type(env._YonohubGuiSaved) == "table" and type(env._YonohubGuiSaved[saveKey]) == "table" then
		return env._YonohubGuiSaved[saveKey]
	end
	return nil
end

local function persistSavedSettings(saveKey, data)
	local filePath = "YonohubGui_" .. tostring(saveKey) .. ".json"
	local okEncode, encoded = pcall(function()
		return HttpService:JSONEncode(data)
	end)
	if okEncode and type(writefile) == "function" then
		pcall(writefile, filePath, encoded)
	end

	local env = getEnvTable()
	if env then
		env._YonohubGuiSaved = env._YonohubGuiSaved or {}
		env._YonohubGuiSaved[saveKey] = data
	end
end

local function loadSavedKey(saveKey)
	local filePath = "YonohubKey_" .. tostring(saveKey) .. ".txt"
	if type(isfile) == "function" and type(readfile) == "function" then
		local okExists, exists = pcall(isfile, filePath)
		if okExists and exists then
			local okRead, raw = pcall(readfile, filePath)
			if okRead and type(raw) == "string" then
				return raw
			end
		end
	end
	local env = getEnvTable()
	return env and env._YonohubSavedKeys and env._YonohubSavedKeys[saveKey] or nil
end

local function persistSavedKey(saveKey, keyVal)
	local filePath = "YonohubKey_" .. tostring(saveKey) .. ".txt"
	if type(writefile) == "function" then
		pcall(writefile, filePath, tostring(keyVal or ""))
	end
	local env = getEnvTable()
	if env then
		env._YonohubSavedKeys = env._YonohubSavedKeys or {}
		env._YonohubSavedKeys[saveKey] = tostring(keyVal or "")
	end
end

local function computeDevicePanelSize(vp, scaleVal, minW, maxW, minH, maxH)
	local s = (scaleVal and scaleVal > 0) and scaleVal or 1
	local usableW = (vp.X - 24) / s
	local usableH = (vp.Y - 36) / s

	local isSmallScreen = vp.X < 760 or vp.Y < 500
	local baseW = isSmallScreen and math.min(264, usableW * 0.8) or math.min(300, usableW * 0.44)
	local baseH = isSmallScreen and math.min(260, usableH * 0.74) or math.min(330, usableH * 0.68)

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

local function runKeySystemGate(gui, options, parentObj)
	local ks = options.KeySystem
	if type(ks) ~= "table" or ks.Enabled == false then
		return true
	end

	local validKeys = {}
	if type(ks.Keys) == "table" then
		for _, k in ipairs(ks.Keys) do
			validKeys[tostring(k)] = true
		end
	elseif type(ks.Key) == "string" then
		validKeys[ks.Key] = true
	end

	local keySaveKey = tostring(ks.SaveKey or options.SaveKey or game.PlaceId)
	local shouldSaveKey = ks.SaveKey ~= false

	if shouldSaveKey then
		local savedK = loadSavedKey(keySaveKey)
		if savedK and validKeys[savedK] then
			if type(ks.OnSuccess) == "function" then
				pcall(ks.OnSuccess, savedK)
			end
			return true
		end
	end

	local done = false
	local unlocked = false

	local overlay = Instance.new("Frame")
	overlay.Name = "KeySystemOverlay"
	overlay.Size = UDim2.fromScale(1, 1)
	overlay.BackgroundColor3 = Color3.fromRGB(10, 12, 16)
	overlay.BackgroundTransparency = 0.25
	overlay.ZIndex = 200
	overlay.Parent = gui

	local box = Instance.new("Frame")
	box.Size = UDim2.fromOffset(290, 178)
	box.AnchorPoint = Vector2.new(0.5, 0.5)
	box.Position = UDim2.fromScale(0.5, 0.5)
	box.BackgroundColor3 = DefaultTheme.PanelBg
	box.BorderSizePixel = 0
	box.ZIndex = 201
	box.Parent = overlay
	addCorner(box, 12)
	addStroke(box, DefaultTheme.Accent, 1.5)

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(1, -20, 0, 20)
	titleLbl.Position = UDim2.fromOffset(10, 10)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Text = tostring(ks.Title or (options.Title or "YONOHUB") .. " Key System")
	titleLbl.TextColor3 = DefaultTheme.TextMain
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.Font = Enum.Font.GothamBold
	titleLbl.TextSize = 13
	titleLbl.ZIndex = 202
	titleLbl.Parent = box

	local noteLbl = Instance.new("TextLabel")
	noteLbl.Size = UDim2.new(1, -20, 0, 28)
	noteLbl.Position = UDim2.fromOffset(10, 30)
	noteLbl.BackgroundTransparency = 1
	noteLbl.Text = tostring(ks.Note or "Masukkan key untuk membuka menu.")
	noteLbl.TextColor3 = DefaultTheme.TextMuted
	noteLbl.TextWrapped = true
	noteLbl.TextXAlignment = Enum.TextXAlignment.Left
	noteLbl.Font = Enum.Font.Gotham
	noteLbl.TextSize = 10
	noteLbl.ZIndex = 202
	noteLbl.Parent = box

	local inputBox = Instance.new("TextBox")
	inputBox.Size = UDim2.new(1, -20, 0, 32)
	inputBox.Position = UDim2.fromOffset(10, 66)
	inputBox.BackgroundColor3 = DefaultTheme.RowBg
	inputBox.Text = ""
	inputBox.PlaceholderText = tostring(ks.Placeholder or "Paste key di sini...")
	inputBox.PlaceholderColor3 = DefaultTheme.TextMuted
	inputBox.TextColor3 = DefaultTheme.TextMain
	inputBox.ClearTextOnFocus = false
	inputBox.Font = Enum.Font.GothamSemibold
	inputBox.TextSize = 11
	inputBox.BorderSizePixel = 0
	inputBox.ZIndex = 202
	inputBox.Parent = box
	addCorner(inputBox, 7)
	addStroke(inputBox, DefaultTheme.Stroke, 1.2)

	local statusLbl = Instance.new("TextLabel")
	statusLbl.Size = UDim2.new(1, -20, 0, 16)
	statusLbl.Position = UDim2.fromOffset(10, 102)
	statusLbl.BackgroundTransparency = 1
	statusLbl.Text = ""
	statusLbl.TextColor3 = Color3.fromRGB(248, 113, 113)
	statusLbl.TextXAlignment = Enum.TextXAlignment.Left
	statusLbl.Font = Enum.Font.GothamBold
	statusLbl.TextSize = 10
	statusLbl.ZIndex = 202
	statusLbl.Parent = box

	local checkBtn = Instance.new("TextButton")
	checkBtn.Size = UDim2.new(0.5, -14, 0, 30)
	checkBtn.Position = UDim2.fromOffset(10, 134)
	checkBtn.BackgroundColor3 = DefaultTheme.Accent
	checkBtn.Text = "Verify Key"
	checkBtn.TextColor3 = DefaultTheme.TextMain
	checkBtn.Font = Enum.Font.GothamBold
	checkBtn.TextSize = 11
	checkBtn.BorderSizePixel = 0
	checkBtn.AutoButtonColor = false
	checkBtn.ZIndex = 202
	checkBtn.Parent = box
	addCorner(checkBtn, 7)

	local copyBtn = Instance.new("TextButton")
	copyBtn.Size = UDim2.new(0.5, -14, 0, 30)
	copyBtn.Position = UDim2.new(0.5, 4, 0, 134)
	copyBtn.BackgroundColor3 = DefaultTheme.RowBg
	copyBtn.Text = "Get Key Link"
	copyBtn.TextColor3 = DefaultTheme.TextMain
	copyBtn.Font = Enum.Font.GothamBold
	copyBtn.TextSize = 11
	copyBtn.BorderSizePixel = 0
	copyBtn.AutoButtonColor = false
	copyBtn.ZIndex = 202
	copyBtn.Parent = box
	addCorner(copyBtn, 7)
	addStroke(copyBtn, DefaultTheme.Stroke, 1.2)

	copyBtn.MouseButton1Click:Connect(function()
		local linkStr = tostring(ks.KeyLink or "")
		if linkStr ~= "" and type(setclipboard) == "function" then
			pcall(setclipboard, linkStr)
			statusLbl.TextColor3 = Color3.fromRGB(52, 211, 153)
			statusLbl.Text = "Key link disalin ke clipboard!"
		else
			statusLbl.TextColor3 = DefaultTheme.TextMuted
			statusLbl.Text = linkStr ~= "" and ("Link: " .. linkStr) or "Key link belum diatur."
		end
	end)

	checkBtn.MouseButton1Click:Connect(function()
		local entered = string.gsub(tostring(inputBox.Text or ""), "^%s*(.-)%s*$", "%1")
		if validKeys[entered] then
			if shouldSaveKey then
				persistSavedKey(keySaveKey, entered)
			end
			unlocked = true
			done = true
			if type(ks.OnSuccess) == "function" then
				pcall(ks.OnSuccess, entered)
			end
			overlay:Destroy()
		else
			statusLbl.TextColor3 = Color3.fromRGB(248, 113, 113)
			statusLbl.Text = "Key tidak valid!"
			if type(ks.OnFail) == "function" then
				pcall(ks.OnFail, entered)
			end
		end
	end)

	while not done and gui.Parent do
		task.wait(0.05)
	end
	return unlocked
end

function YonohubGui.new(options)
	options = options or {}

	local player = options.Player or Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")
	local titleText = options.Title or "YONOHUB"
	local idleSubtitle = options.Subtitle or "Ready"
	local activeSubtitle = options.ActiveSubtitle or "Active"
	local initialState = options.InitialActive == true
	local onToggleCallback = options.OnToggle
	local showToast = options.ShowToast ~= false
	local showFloatingButton = options.ShowFloatingButton ~= false
	local showProfile = options.ShowProfile ~= false
	local showLiveStats = options.ShowLiveStats ~= false
	local footerText = options.FooterText or "Yonohub"
	local showFooter = options.ShowFooter ~= false
	local mainTabName = options.MainTabName or "Main"
	local settingTabName = options.SettingTabName or options.ThemeTabName or "Setting"
	local toggleKey = options.ToggleKey or Enum.KeyCode.RightShift
	local saveThemeEnabled = (options.SaveTheme ~= false) and (options.SaveConfig ~= false)
	local saveFlagsEnabled = (options.SaveFlags ~= false) and (options.SaveConfig ~= false)
	local savePositionEnabled = options.SavePosition ~= false
	local saveKey = options.SaveKey or tostring(game.PlaceId)
	local autoFitHeight = options.AutoFitHeight == true
	local sideLightsEnabled = options.SideLights ~= false
	local centerOnStart = options.CenterOnStart ~= false
	local antiDuplicateMode = options.AntiDuplicate or "replace" -- "replace" | "skip"

	local env = getEnvTable()
	env._YonohubGuiInstances = env._YonohubGuiInstances or {}

	if antiDuplicateMode == "skip" then
		local prevCtrl = env._YonohubGuiInstances[saveKey]
		if prevCtrl and prevCtrl.ScreenGui and prevCtrl.ScreenGui.Parent then
			prevCtrl:SetVisible(true)
			prevCtrl:Notify("YonohubGui sudah aktif")
			return prevCtrl
		end
	else
		local prevCtrl = env._YonohubGuiInstances[saveKey]
		if prevCtrl and type(prevCtrl.Destroy) == "function" then
			pcall(function()
				prevCtrl:Destroy()
			end)
		end
		env._YonohubGuiInstances[saveKey] = nil
		cleanupExistingGuis("YonohubGui", playerGui)
	end

	local savedData = (saveThemeEnabled or saveFlagsEnabled or savePositionEnabled) and loadSavedSettings(saveKey) or nil
	local savedFlags = (saveFlagsEnabled and savedData and type(savedData.Flags) == "table") and savedData.Flags or {}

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

	local gui = Instance.new("ScreenGui")
	gui.Name = "YonohubGui"
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	applyGuiProtection(gui)
	gui.Parent = resolveGuiParent(playerGui)

	local passedKey = runKeySystemGate(gui, options, playerGui)
	if not passedKey then
		gui:Destroy()
		return nil
	end

	local connections = {}
	local function track(conn)
		table.insert(connections, conn)
		return conn
	end

	local isDestroyed = false
	local startClock = os.clock()
	local minWidth = 220
	local maxWidth = 600
	local minExpandedHeight = options.MinHeight or 150
	local maxExpandedHeight = options.MaxHeight or 680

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

	local activeTabIndex = 1
	local manualResizeActive = false

	local function getLiveBarSpace()
		return showLiveStats and (liveBarHeight + 5) or 0
	end

	local function getFooterSpace()
		return showFooter and (footerHeight + 4) or 0
	end

	local currentExpandedHeight = options.Height and math.clamp(options.Height, minExpandedHeight, maxExpandedHeight) or deviceH
	local isMinimized = false

	local defaultPos = options.Position or (centerOnStart and UDim2.new(0.5, 0, 0.5, 0) or UDim2.fromOffset(14, math.max(14, math.floor((viewport.Y - currentExpandedHeight * initialScale) * 0.2))))
	if not centerOnStart and savePositionEnabled and savedData and type(savedData.PosXScale) == "number" and type(savedData.PosXOffset) == "number" and type(savedData.PosYScale) == "number" and type(savedData.PosYOffset) == "number" then
		defaultPos = UDim2.new(savedData.PosXScale, savedData.PosXOffset, savedData.PosYScale, savedData.PosYOffset)
	end

	local defaultFloatPos = options.FloatingPosition or UDim2.new(1, -54, 0.42, 0)
	if savePositionEnabled and savedData and type(savedData.FloatXScale) == "number" and type(savedData.FloatXOffset) == "number" and type(savedData.FloatYScale) == "number" and type(savedData.FloatYOffset) == "number" then
		defaultFloatPos = UDim2.new(savedData.FloatXScale, savedData.FloatXOffset, savedData.FloatYScale, savedData.FloatYOffset)
	end

	local root = Instance.new("Frame")
	root.Name = "RootPanel"
	root.AnchorPoint = centerOnStart and Vector2.new(0.5, 0.5) or Vector2.new(0, 0)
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
		local ax = root.AnchorPoint.X * w
		local ay = root.AnchorPoint.Y * h
		local absX = root.Position.X.Scale * vp.X + root.Position.X.Offset
		local absY = root.Position.Y.Scale * vp.Y + root.Position.Y.Offset
		local minX = 8 + ax
		local maxX = math.max(minX, vp.X - w - 8 + ax)
		local minY = 8 + ay
		local maxY = math.max(minY, vp.Y - h - 8 + ay)
		local clampedX = math.clamp(absX, minX, maxX)
		local clampedY = math.clamp(absY, minY, maxY)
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

	local tabScrollBar = Instance.new("ScrollingFrame")
	tabScrollBar.Name = "TabBar"
	tabScrollBar.Size = UDim2.new(1, 0, 0, tabBarHeight)
	tabScrollBar.Position = UDim2.fromOffset(0, getLiveBarSpace())
	tabScrollBar.BackgroundTransparency = 1
	tabScrollBar.BorderSizePixel = 0
	tabScrollBar.ScrollBarThickness = 2
	tabScrollBar.CanvasSize = UDim2.new(0, 0, 0, 0)
	tabScrollBar.AutomaticCanvasSize = Enum.AutomaticSize.X
	tabScrollBar.ZIndex = 4
	tabScrollBar.Parent = content

	local tabLayout = Instance.new("UIListLayout")
	tabLayout.FillDirection = Enum.FillDirection.Horizontal
	tabLayout.Padding = UDim.new(0, 6)
	tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
	tabLayout.Parent = tabScrollBar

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

	local currentThemeName = "Default"
	local currentAccentColor = DefaultTheme.Accent
	local currentStrokeColor = DefaultTheme.Stroke
	local currentRowBgColor = DefaultTheme.RowBg
	local currentHeaderBgColor = DefaultTheme.HeaderBg
	local currentTransparencyPercent = 0

	local flagStore = {}
	local flagSetters = {}
	local flagResetters = {}

	local function writeFlagValue(flagName, val)
		if type(flagName) == "string" and flagName ~= "" then
			flagStore[flagName] = val
		end
	end

	local tabs = {}
	local tabByName = {}

	local function createTabInternal(tabName, order, iconText)
		local cleanName = tostring(tabName or ("Tab " .. tostring(order)))
		local displayTitle = (iconText and tostring(iconText) ~= "") and (tostring(iconText) .. " " .. cleanName) or cleanName

		local b = Instance.new("TextButton")
		b.Name = "Tab_" .. cleanName
		b.Text = displayTitle
		b.LayoutOrder = order
		b.Size = UDim2.new(0.5, -3, 1, 0)
		b.BackgroundColor3 = DefaultTheme.RowBg
		b.TextColor3 = DefaultTheme.TextMuted
		b.Font = Enum.Font.GothamBold
		b.TextSize = 11
		b.TextTruncate = Enum.TextTruncate.AtEnd
		b.BorderSizePixel = 0
		b.AutoButtonColor = false
		b.ZIndex = 5
		b.Parent = tabScrollBar
		addCorner(b, 7)
		addStroke(b, lightenColor(DefaultTheme.Stroke, 0.25), 1.3)
		attachButtonBounce(b, {
			ScaleMultiplier = 0.85,
			DownColor = Color3.fromRGB(42, 46, 62),
			GetReleaseColor = function()
				return b.BackgroundColor3
			end,
		})

		local page = Instance.new("ScrollingFrame")
		page.Name = "Page_" .. cleanName
		page.Size = UDim2.new(1, 0, 1, -pageOffsetBottom)
		page.Position = UDim2.fromOffset(0, pageTopOffset)
		page.BackgroundTransparency = 1
		page.BorderSizePixel = 0
		page.ScrollBarThickness = 3
		page.CanvasSize = UDim2.new(0, 0, 0, 0)
		page.AutomaticCanvasSize = Enum.AutomaticSize.Y
		page.Visible = (order == 1)
		page.ZIndex = 4
		page.Parent = content
		applyPageStrokePadding(page)

		local tabObj = {
			Index = order,
			Name = cleanName,
			Button = b,
			Page = page,
			Items = {},
			ContentHeight = 0,
		}

		function tabObj:Reposition()
			local nextY = 0
			for idx, item in ipairs(self.Items) do
				if item.frame and item.frame.Parent then
					item.frame.Position = UDim2.fromOffset(0, nextY)
					local currentH = item.frame.Size.Y.Offset
					if currentH <= 0 then
						currentH = item.baseHeight or 0
					end
					nextY = nextY + currentH + (idx < #self.Items and 6 or 0)
				end
			end
			self.ContentHeight = nextY
			if autoFitHeight and not manualResizeActive then
				-- dipanggil lewat controller nanti
			end
		end

		table.insert(tabs, tabObj)
		tabByName[string.lower(cleanName)] = tabObj

		local totalTabs = #tabs
		local useScrollWidth = totalTabs > 3
		for idx, tEntry in ipairs(tabs) do
			tEntry.LayoutOrder = idx
			tEntry.Button.LayoutOrder = idx
			if useScrollWidth then
				tEntry.Button.Size = UDim2.fromOffset(math.max(76, math.floor((panelWidth - 20) / 3)), tabBarHeight)
			else
				tEntry.Button.Size = UDim2.new(1 / totalTabs, -math.floor((6 * (totalTabs - 1)) / totalTabs), 1, 0)
			end
		end

		return tabObj
	end

	local mainTabObj = createTabInternal(mainTabName, 1, options.MainTabIcon)
	local settingTabObj = createTabInternal(settingTabName, 2, options.SettingTabIcon)
	local mainPage = mainTabObj.Page
	local settingPage = settingTabObj.Page

	local settingContentHeight = 82 + 6 + 38 + 6 + 38 + 6 + 32 + 6 + 32 + 6 + 32

	local function computeFittedHeight()
		local activeTab = tabs[activeTabIndex] or mainTabObj
		local activePageHeight = (activeTab == settingTabObj)
			and math.max(settingContentHeight, activeTab.ContentHeight)
			or math.max(activeTab.ContentHeight, 24)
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

	-- === ISI TAB SETTING ===
	local themeCard = Instance.new("Frame")
	themeCard.Name = "ThemeCard"
	themeCard.LayoutOrder = 1
	themeCard.Size = UDim2.new(1, -6, 0, 82)
	themeCard.Position = UDim2.fromOffset(0, 0)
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
	opacityCard.Position = UDim2.fromOffset(0, 88)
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
	miscCard.Position = UDim2.fromOffset(0, 132)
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
	extraSettingCard.Position = UDim2.fromOffset(0, 176)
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

	local statsSettingCard = Instance.new("Frame")
	statsSettingCard.Name = "StatsSettingCard"
	statsSettingCard.LayoutOrder = 5
	statsSettingCard.Size = UDim2.new(1, -6, 0, 32)
	statsSettingCard.Position = UDim2.fromOffset(0, 214)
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
	resetAllCard.LayoutOrder = 6
	resetAllCard.Size = UDim2.new(1, -6, 0, 32)
	resetAllCard.Position = UDim2.fromOffset(0, 252)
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
		liveStatsToggleBtn,
	}
	local settingUtilityStrokes = {
		toastToggleStroke,
		floatToggleStroke,
		sideLightToggleStroke,
		resetSizeStroke,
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

	local footerFrame, footerLabel, rightFooterLabel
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

		rightFooterLabel = Instance.new("TextLabel")
		rightFooterLabel.Name = "FooterRightNote"
		rightFooterLabel.Size = UDim2.new(0.5, -4, 1, 0)
		rightFooterLabel.Position = UDim2.new(0.5, 4, 0, 0)
		rightFooterLabel.BackgroundTransparency = 1
		rightFooterLabel.Text = options.RightFooterText or "UI Ready"
		rightFooterLabel.TextColor3 = lightenColor(DefaultTheme.Accent, 0.35)
		rightFooterLabel.TextXAlignment = Enum.TextXAlignment.Right
		rightFooterLabel.TextTruncate = Enum.TextTruncate.AtEnd
		rightFooterLabel.Font = Enum.Font.GothamBold
		rightFooterLabel.TextSize = 9
		rightFooterLabel.ZIndex = 6
		rightFooterLabel.Parent = footerFrame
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
	local hubActive = initialState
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
		if rightFooterLabel then
			rightFooterLabel.TextColor3 = lightenColor(currentAccentColor, 0.35)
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
		local baseSub = customStatus or (hubActive and activeSubtitle or idleSubtitle)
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
			statusLabel.Text = customStatus or (hubActive and activeSubtitle or idleSubtitle)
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
		tabScrollBar.Position = UDim2.fromOffset(0, getLiveBarSpace())
		for _, tEntry in ipairs(tabs) do
			tEntry.Page.Position = UDim2.fromOffset(0, topOff)
			tEntry.Page.Size = UDim2.new(1, 0, 1, -botOff)
		end
		if not isMinimized and autoFitHeight and not manualResizeActive then
			syncPanelHeight(true)
		end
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

	local toastStack = {}
	local function layoutToastStack()
		local idx = 0
		for i = #toastStack, 1, -1 do
			local tFrame = toastStack[i]
			if tFrame and tFrame.Parent then
				idx += 1
				local yOff = -56 - ((idx - 1) * 52)
				tween(tFrame, { Position = UDim2.new(1, -244, 1, yOff) }, 0.18)
			else
				table.remove(toastStack, i)
			end
		end
	end

	local function notify(msgOrOpts)
		if isDestroyed or not showToast or not gui.Parent then return end
		local nTitle, nContent, nDuration
		if type(msgOrOpts) == "table" then
			nTitle = msgOrOpts.Title
			nContent = tostring(msgOrOpts.Content or msgOrOpts.Text or msgOrOpts.Message or "")
			nDuration = tonumber(msgOrOpts.Duration) or 2.2
		else
			nTitle = nil
			nContent = tostring(msgOrOpts or "")
			nDuration = 1.8
		end

		local hasTitle = type(nTitle) == "string" and nTitle ~= ""
		local boxH = hasTitle and 46 or 38

		local toast = Instance.new("Frame")
		toast.Name = "Toast"
		toast.Size = UDim2.fromOffset(230, boxH)
		toast.Position = UDim2.new(1, 20, 1, -56)
		toast.BackgroundColor3 = frame.BackgroundColor3
		toast.BorderSizePixel = 0
		toast.ZIndex = 150
		toast.Parent = gui
		addCorner(toast, 8)
		addStroke(toast, accentBar.BackgroundColor3, 1.3)

		if hasTitle then
			local titleLbl = Instance.new("TextLabel")
			titleLbl.Size = UDim2.new(1, -18, 0, 16)
			titleLbl.Position = UDim2.fromOffset(10, 5)
			titleLbl.BackgroundTransparency = 1
			titleLbl.Text = tostring(nTitle)
			titleLbl.TextColor3 = lightenColor(currentAccentColor, 0.35)
			titleLbl.TextXAlignment = Enum.TextXAlignment.Left
			titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
			titleLbl.Font = Enum.Font.GothamBold
			titleLbl.TextSize = 11
			titleLbl.ZIndex = 151
			titleLbl.Parent = toast

			local bodyLbl = Instance.new("TextLabel")
			bodyLbl.Size = UDim2.new(1, -18, 0, 18)
			bodyLbl.Position = UDim2.fromOffset(10, 22)
			bodyLbl.BackgroundTransparency = 1
			bodyLbl.Text = nContent
			bodyLbl.TextColor3 = DefaultTheme.TextMain
			bodyLbl.TextXAlignment = Enum.TextXAlignment.Left
			bodyLbl.TextTruncate = Enum.TextTruncate.AtEnd
			bodyLbl.Font = Enum.Font.Gotham
			bodyLbl.TextSize = 10
			bodyLbl.ZIndex = 151
			bodyLbl.Parent = toast
		else
			local tLabel = Instance.new("TextLabel")
			tLabel.Size = UDim2.new(1, -18, 1, 0)
			tLabel.Position = UDim2.fromOffset(10, 0)
			tLabel.BackgroundTransparency = 1
			tLabel.Text = nContent
			tLabel.TextColor3 = DefaultTheme.TextMain
			tLabel.TextXAlignment = Enum.TextXAlignment.Left
			tLabel.TextTruncate = Enum.TextTruncate.AtEnd
			tLabel.Font = Enum.Font.Gotham
			tLabel.TextSize = 12
			tLabel.ZIndex = 151
			tLabel.Parent = toast
		end

		table.insert(toastStack, toast)
		if #toastStack > 4 then
			local oldest = table.remove(toastStack, 1)
			if oldest and oldest.Parent then
				oldest:Destroy()
			end
		end
		layoutToastStack()

		task.delay(nDuration, function()
			if not toast.Parent then return end
			local posIdx = table.find(toastStack, toast)
			if posIdx then
				table.remove(toastStack, posIdx)
			end
			local outTween = tween(toast, { Position = UDim2.new(1, 20, toast.Position.Y.Scale, toast.Position.Y.Offset) }, 0.2)
			outTween.Completed:Connect(function()
				if toast.Parent then
					toast:Destroy()
				end
				layoutToastStack()
			end)
		end)
	end

	local function resolveTargetTab(spec)
		if typeof(spec) == "Instance" and spec:IsA("ScrollingFrame") then
			for _, tEntry in ipairs(tabs) do
				if tEntry.Page == spec then
					return tEntry
				end
			end
		elseif type(spec) == "table" and spec.Page then
			return spec
		elseif type(spec) == "number" then
			return tabs[spec] or mainTabObj
		elseif type(spec) == "string" then
			if string.lower(spec) == "setting" or string.lower(spec) == "settings" or string.lower(spec) == "theme" then
				return settingTabObj
			end
			return tabByName[string.lower(spec)] or mainTabObj
		end
		return mainTabObj
	end

	local function registerTabItem(tabObj, inst, baseHeight)
		if tabObj and inst and inst.Parent == tabObj.Page then
			table.insert(tabObj.Items, {
				frame = inst,
				baseHeight = baseHeight or 0,
			})
		end
	end

	local function repositionTabItems(tabObj)
		if not tabObj then return end
		local nextY = 0
		for idx, item in ipairs(tabObj.Items) do
			if item.frame and item.frame.Parent then
				item.frame.Position = UDim2.fromOffset(0, nextY)
				local currentH = item.frame.Size.Y.Offset
				if currentH <= 0 then
					currentH = item.baseHeight or 0
				end
				nextY = nextY + currentH + (idx < #tabObj.Items and 6 or 0)
			end
		end
		tabObj.ContentHeight = nextY
		if autoFitHeight and not manualResizeActive then
			syncPanelHeight(true)
		end
	end

	local sliderFills = {}
	local sliderRows = {}
	local sliderResetters = {}
	local extraSliderSetters = {}
	local extraToggleRows = {}
	local extraToggleStates = {}
	local extraToggleSetters = {}
	local extraToggleResetters = {}
	local activeGlowStrips = {}
	local extraActionRows = {}
	local extraActionButtons = {}
	local extraActionStrokes = {}
	local extraOnceResetters = {}
	local extraLabels = {}
	local extraLabelSetters = {}
	local extraSections = {}
	local extraInputBoxes = {}
	local extraInputSetters = {}
	local extraInputResetters = {}
	local extraParagraphs = {}
	local extraColorPickers = {}
	local extraColorPreviewBtns = {}
	local extraColorSetters = {}
	local extraColorResetters = {}
	local extraDropdowns = {}
	local extraDropdownValues = {}
	local extraDropdownBtns = {}
	local extraDropdownStrokes = {}
	local extraDropdownOptionSetters = {}
	local extraDropdownResetters = {}
	local extraMultiDropdowns = {}
	local extraMultiDropdownValues = {}
	local extraMultiDropdownBtns = {}
	local extraMultiDropdownStrokes = {}
	local extraMultiDropdownRefreshers = {}
	local extraMultiDropdownOptionSetters = {}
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
		if not saveThemeEnabled and not saveFlagsEnabled and not savePositionEnabled then return end
		local exportedFlags = {}
		if saveFlagsEnabled then
			for k, v in pairs(flagStore) do
				if typeof(v) == "Color3" then
					exportedFlags[k] = { __type = "Color3", val = colorToTable(v) }
				elseif typeof(v) == "EnumItem" then
					exportedFlags[k] = { __type = "EnumItem", enumType = tostring(v.EnumType), name = v.Name }
				else
					exportedFlags[k] = v
				end
			end
		end

		persistSavedSettings(saveKey, {
			Theme = saveThemeEnabled and currentThemeName or nil,
			Transparency = saveThemeEnabled and currentTransparencyPercent or nil,
			ShowToast = showToast,
			ShowFloatingButton = showFloatingButton,
			SideLights = sideLightsEnabled,
			ShowLiveStats = showLiveStats,
			Flags = saveFlagsEnabled and exportedFlags or nil,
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

	local function getSavedFlag(flagName)
		if not saveFlagsEnabled or type(flagName) ~= "string" or flagName == "" then
			return nil
		end
		local raw = savedFlags[flagName]
		if type(raw) == "table" and raw.__type == "Color3" then
			return tableToColor(raw.val)
		elseif type(raw) == "table" and raw.__type == "EnumItem" and raw.enumType and raw.name then
			local enumLib = Enum[raw.enumType]
			if enumLib and enumLib[raw.name] then
				return enumLib[raw.name]
			end
		end
		return raw
	end

	local function refreshTabVisual()
		local activeTab = tabs[activeTabIndex] or mainTabObj
		for idx, tEntry in ipairs(tabs) do
			local selected = (idx == activeTab.Index)
			tEntry.Page.Visible = selected
			tEntry.Button.BackgroundColor3 = selected and accentBar.BackgroundColor3 or frame.BackgroundColor3
			tEntry.Button.TextColor3 = selected and DefaultTheme.TextMain or DefaultTheme.TextMuted
		end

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

	local function refreshVisual()
		if isMinimized then
			refreshMinimizedSubtext()
		else
			statusLabel.Text = customStatus or (hubActive and activeSubtitle or idleSubtitle)
		end

		liveBadge.BackgroundColor3 = hubActive and currentAccentColor or frame.BackgroundColor3
		liveBadgeStroke.Color = hubActive and lightenColor(currentAccentColor, 0.32) or (currentStrokeColor or DefaultTheme.Stroke)
		liveDot.BackgroundColor3 = hubActive and lightenColor(currentAccentColor, 0.65) or DefaultTheme.TextMuted
		liveBadgeText.Text = hubActive and "LIVE" or "IDLE"
	end

	refreshVisual()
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
		RightFooterLabel = rightFooterLabel,
		Themes = ThemeOrder,
		Flags = flagStore,
	}

	function controller:SelectTab(indexOrName)
		if type(indexOrName) == "number" then
			activeTabIndex = math.clamp(indexOrName, 1, #tabs)
		elseif type(indexOrName) == "string" then
			local found = tabByName[string.lower(indexOrName)]
			if found then
				activeTabIndex = found.Index
			end
		end
		refreshTabVisual()
	end

	local function buildTabApi(tabObj)
		local tabApi = {
			Name = tabObj.Name,
			Index = tabObj.Index,
			Page = tabObj.Page,
			Button = tabObj.Button,
		}

		function tabApi:Select()
			controller:SelectTab(tabObj.Index)
		end

		function tabApi:CreateSection(nameOrOpts)
			local opts = type(nameOrOpts) == "table" and nameOrOpts or { Title = tostring(nameOrOpts) }
			opts.Tab = tabObj
			return controller:AddSection(opts)
		end
		tabApi.AddSection = tabApi.CreateSection

		function tabApi:CreateParagraph(opts)
			opts = opts or {}
			opts.Tab = tabObj
			return controller:AddParagraph(opts)
		end
		tabApi.AddParagraph = tabApi.CreateParagraph

		function tabApi:CreateLabel(textOrOpts)
			local opts = type(textOrOpts) == "table" and textOrOpts or { Text = tostring(textOrOpts) }
			opts.Tab = tabObj
			return controller:AddLabel(opts)
		end
		tabApi.AddLabel = tabApi.CreateLabel

		function tabApi:CreateToggle(opts)
			opts = opts or {}
			opts.Tab = tabObj
			return controller:AddToggle(opts)
		end
		tabApi.AddToggle = tabApi.CreateToggle

		function tabApi:CreateButton(opts)
			opts = opts or {}
			opts.Tab = tabObj
			return controller:AddButton(opts)
		end
		tabApi.AddButton = tabApi.CreateButton

		function tabApi:CreateOnceButton(opts)
			opts = opts or {}
			opts.Tab = tabObj
			return controller:AddOnceButton(opts)
		end
		tabApi.AddOnceButton = tabApi.CreateOnceButton

		function tabApi:CreateSlider(opts)
			opts = opts or {}
			opts.Tab = tabObj
			return controller:AddSlider(opts)
		end
		tabApi.AddSlider = tabApi.CreateSlider

		function tabApi:CreateInput(opts)
			opts = opts or {}
			opts.Tab = tabObj
			return controller:AddInput(opts)
		end
		tabApi.AddInput = tabApi.CreateInput

		function tabApi:CreateDropdown(opts)
			opts = opts or {}
			opts.Tab = tabObj
			return controller:AddDropdown(opts)
		end
		tabApi.AddDropdown = tabApi.CreateDropdown

		function tabApi:CreateMultiDropdown(opts)
			opts = opts or {}
			opts.Tab = tabObj
			return controller:AddMultiDropdown(opts)
		end
		tabApi.AddMultiDropdown = tabApi.CreateMultiDropdown

		function tabApi:CreateKeybind(opts)
			opts = opts or {}
			opts.Tab = tabObj
			return controller:AddKeybind(opts)
		end
		tabApi.AddKeybind = tabApi.CreateKeybind

		function tabApi:CreateColorPicker(opts)
			opts = opts or {}
			opts.Tab = tabObj
			return controller:AddColorPicker(opts)
		end
		tabApi.AddColorPicker = tabApi.CreateColorPicker

		return tabApi
	end

	function controller:AddTab(nameOrOpts, iconText)
		local tabName, iconStr
		if type(nameOrOpts) == "table" then
			tabName = nameOrOpts.Name or nameOrOpts.Title or nameOrOpts.Label or ("Tab " .. tostring(#tabs + 1))
			iconStr = nameOrOpts.Icon
		else
			tabName = nameOrOpts
			iconStr = iconText
		end

		-- Jika baru ada tab default (Main dan Setting), sisipkan tab baru sebelum Setting agar Setting tetap di kanan
		local insertOrder = #tabs + 1
		if #tabs >= 2 and tabs[#tabs] == settingTabObj then
			insertOrder = #tabs
		end

		local tObj = createTabInternal(tabName, insertOrder, iconStr)
		refreshTabVisual()
		return buildTabApi(tObj)
	end
	controller.CreateTab = controller.AddTab

	function controller:GetActiveState()
		return hubActive
	end

	function controller:SetActiveState(newState, fireCallback)
		hubActive = newState == true
		refreshVisual()
		if fireCallback and type(onToggleCallback) == "function" then
			task.spawn(safeCall, onToggleCallback, hubActive)
		end
	end

	function controller:SetFooterText(newText)
		footerText = tostring(newText or "Yonohub")
		if footerLabel then
			footerLabel.Text = footerText ~= "" and footerText or "Yonohub"
		end
	end

	function controller:SetRightFooterText(newText)
		if rightFooterLabel then
			rightFooterLabel.Text = tostring(newText or "")
		end
	end

	function controller:SetStatus(text)
		customStatus = text
		refreshVisual()
	end

	function controller:Notify(textOrOpts)
		notify(textOrOpts)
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
			themeCard.BackgroundColor3 = themeData.RowBg
			opacityCard.BackgroundColor3 = themeData.RowBg
			miscCard.BackgroundColor3 = themeData.RowBg
			extraSettingCard.BackgroundColor3 = themeData.RowBg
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
			for _, pRow in ipairs(extraParagraphs) do
				pRow.BackgroundColor3 = themeData.RowBg
			end
			for _, cRow in ipairs(extraColorPickers) do
				cRow.BackgroundColor3 = themeData.RowBg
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
		themeCard.BackgroundTransparency = math.max(p, themeCard.BackgroundTransparency)
		opacityCard.BackgroundTransparency = math.max(p, opacityCard.BackgroundTransparency)
		miscCard.BackgroundTransparency = math.max(p, miscCard.BackgroundTransparency)
		extraSettingCard.BackgroundTransparency = math.max(p, extraSettingCard.BackgroundTransparency)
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
		for _, pRow in ipairs(extraParagraphs) do
			pRow.BackgroundTransparency = math.max(p, pRow.BackgroundTransparency)
		end
		for _, cRow in ipairs(extraColorPickers) do
			cRow.BackgroundTransparency = math.max(p, cRow.BackgroundTransparency)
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

	function controller:SetLabelText(idOrHandle, newText)
		if type(idOrHandle) == "table" and type(idOrHandle.SetText) == "function" then
			idOrHandle:SetText(newText)
			return true
		end
		if type(idOrHandle) == "string" and extraLabelSetters[idOrHandle] then
			extraLabelSetters[idOrHandle](tostring(newText))
			return true
		end
		return false
	end

	function controller:SetToggleValue(idOrFlag, newState, fireCallback)
		local setter = extraToggleSetters[idOrFlag] or flagSetters[idOrFlag]
		if type(setter) == "function" then
			setter(newState == true, fireCallback == true)
			return true
		end
		return false
	end

	function controller:SetSliderValue(idOrFlag, newVal, fireCallback)
		local setter = extraSliderSetters[idOrFlag] or flagSetters[idOrFlag]
		if type(setter) == "function" then
			setter(newVal, fireCallback == true)
			return true
		end
		return false
	end

	function controller:SetInputValue(idOrFlag, newText, fireCallback)
		local setter = extraInputSetters[idOrFlag] or flagSetters[idOrFlag]
		if type(setter) == "function" then
			setter(tostring(newText or ""), fireCallback == true)
			return true
		end
		return false
	end

	function controller:SetColorValue(idOrFlag, newColor, fireCallback)
		local setter = extraColorSetters[idOrFlag] or flagSetters[idOrFlag]
		if type(setter) == "function" then
			setter(newColor, fireCallback == true)
			return true
		end
		return false
	end

	function controller:SetDropdownOptions(id, newOptions, newDefault, fireCallback)
		local setter = extraDropdownOptionSetters[id]
		if type(setter) == "function" then
			setter(newOptions, newDefault, fireCallback == true)
			return true
		end
		return false
	end

	function controller:SetMultiDropdownOptions(id, newOptions, newDefaultList, fireCallback)
		local setter = extraMultiDropdownOptionSetters[id]
		if type(setter) == "function" then
			setter(newOptions, newDefaultList, fireCallback == true)
			return true
		end
		return false
	end

	function controller:ResetAll(fireCallbacks)
		local shouldFire = fireCallbacks ~= false
		controller:SetActiveState(initialState, shouldFire)

		for _, fn in ipairs(extraToggleResetters) do
			fn(shouldFire)
		end
		for _, fn in ipairs(extraInputResetters) do
			fn(shouldFire)
		end
		for _, fn in ipairs(extraColorResetters) do
			fn(shouldFire)
		end
		for _, fn in ipairs(extraDropdownResetters) do
			fn(shouldFire)
		end
		for _, fn in ipairs(extraMultiDropdownResetters) do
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

		saveSettingsNow()
		notify("Semua komponen direset ke default")
	end

	function controller:AddSection(secOpts)
		secOpts = secOpts or {}
		local title = tostring(secOpts.Title or secOpts.Name or secOpts.Label or "Section")
		local targetTab = resolveTargetTab(secOpts.Tab)
		local rowHeight = 22

		local secFrame = Instance.new("Frame")
		secFrame.Name = "Section_" .. title
		secFrame.Size = UDim2.new(1, -6, 0, rowHeight)
		secFrame.Position = UDim2.fromOffset(0, 0)
		secFrame.BackgroundColor3 = currentRowBgColor
		secFrame.BackgroundTransparency = 0.25
		secFrame.BorderSizePixel = 0
		secFrame.ZIndex = 4
		secFrame.Parent = targetTab.Page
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

		registerTabItem(targetTab, secFrame, rowHeight)
		repositionTabItems(targetTab)

		return secFrame
	end

	function controller:AddParagraph(paraOpts)
		paraOpts = paraOpts or {}
		local id = paraOpts.Id or ("Paragraph_" .. tostring(os.clock()))
		local pTitle = tostring(paraOpts.Title or paraOpts.Name or "Info")
		local pContent = tostring(paraOpts.Content or paraOpts.Text or "")
		local targetTab = resolveTargetTab(paraOpts.Tab)

		local contentLines = math.max(1, math.ceil(#pContent / 36))
		local rowHeight = math.clamp(24 + contentLines * 13, 38, 120)

		local pRow = Instance.new("Frame")
		pRow.Name = "Paragraph_" .. id
		pRow.Size = UDim2.new(1, -6, 0, rowHeight)
		pRow.Position = UDim2.fromOffset(0, 0)
		pRow.BackgroundColor3 = currentRowBgColor
		pRow.BorderSizePixel = 0
		pRow.ZIndex = 4
		pRow.Parent = targetTab.Page
		addCorner(pRow, 8)
		table.insert(rowStrokesList, addStroke(pRow, lightenColor(currentStrokeColor or DefaultTheme.Stroke, 0.2), 1.2))
		table.insert(extraParagraphs, pRow)

		local tLbl = Instance.new("TextLabel")
		tLbl.Size = UDim2.new(1, -18, 0, 15)
		tLbl.Position = UDim2.fromOffset(10, 5)
		tLbl.BackgroundTransparency = 1
		tLbl.Text = pTitle
		tLbl.TextColor3 = DefaultTheme.TextMain
		tLbl.TextXAlignment = Enum.TextXAlignment.Left
		tLbl.TextTruncate = Enum.TextTruncate.AtEnd
		tLbl.Font = Enum.Font.GothamBold
		tLbl.TextSize = 11
		tLbl.ZIndex = 5
		tLbl.Parent = pRow

		local cLbl = Instance.new("TextLabel")
		cLbl.Size = UDim2.new(1, -18, 1, -23)
		cLbl.Position = UDim2.fromOffset(10, 20)
		cLbl.BackgroundTransparency = 1
		cLbl.Text = pContent
		cLbl.TextColor3 = DefaultTheme.TextMuted
		cLbl.TextWrapped = true
		cLbl.TextXAlignment = Enum.TextXAlignment.Left
		cLbl.TextYAlignment = Enum.TextYAlignment.Top
		cLbl.Font = Enum.Font.Gotham
		cLbl.TextSize = 10
		cLbl.ZIndex = 5
		cLbl.Parent = pRow

		registerTabItem(targetTab, pRow, rowHeight)
		repositionTabItems(targetTab)

		return {
			Id = id,
			Set = function(_, newOpts)
				if type(newOpts) == "table" then
					if newOpts.Title then tLbl.Text = tostring(newOpts.Title) end
					if newOpts.Content then cLbl.Text = tostring(newOpts.Content) end
				else
					cLbl.Text = tostring(newOpts or "")
				end
			end,
		}
	end

	function controller:AddToggle(toggleOpts)
		toggleOpts = toggleOpts or {}
		local id = toggleOpts.Id or ("Toggle_" .. tostring(os.clock()))
		local flag = toggleOpts.Flag or id
		local text = toggleOpts.Label or toggleOpts.Name or "Feature"
		local onText = toggleOpts.OnText or "ON"
		local offText = toggleOpts.OffText or "OFF"
		local rawDefault = (toggleOpts.Default ~= nil) and toggleOpts.Default or (toggleOpts.CurrentValue == true)
		local defaultToggleState = rawDefault == true
		local savedVal = getSavedFlag(flag)
		local currentToggleState = (type(savedVal) == "boolean") and savedVal or defaultToggleState
		local onChanged = toggleOpts.OnChange or toggleOpts.Callback
		local targetTab = resolveTargetTab(toggleOpts.Tab)

		local rowHeight = 42

		local tRow = Instance.new("Frame")
		tRow.Name = "Toggle_" .. id
		tRow.Size = UDim2.new(1, -6, 0, rowHeight)
		tRow.Position = UDim2.fromOffset(0, 0)
		tRow.BackgroundColor3 = currentRowBgColor
		tRow.BorderSizePixel = 0
		tRow.ClipsDescendants = false
		tRow.ZIndex = 4
		tRow.Parent = targetTab.Page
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
			writeFlagValue(flag, currentToggleState)
		end

		local function setToggleStateInternal(nextState, shouldNotify, shouldFire, shouldSave)
			currentToggleState = nextState == true
			paintToggle()
			if shouldSave ~= false then
				saveSettingsNow()
			end
			if shouldNotify then
				notify(text .. (currentToggleState and (" " .. onText) or (" " .. offText)))
			end
			if shouldFire and type(onChanged) == "function" then
				task.spawn(safeCall, onChanged, currentToggleState)
			end
		end

		paintToggle()
		if type(onChanged) == "function" and currentToggleState then
			task.defer(safeCall, onChanged, currentToggleState)
		end

		table.insert(activeGlowStrips, { strip = tGlow, getActive = function() return currentToggleState end })

		local setterFn = function(nextState, shouldFire)
			setToggleStateInternal(nextState, false, shouldFire, true)
		end
		extraToggleSetters[id] = setterFn
		flagSetters[flag] = setterFn

		bindSafeTap(tRow, tBtn, function(xPos)
			spawnRipple(tRippleClip, xPos)
			setToggleStateInternal(not currentToggleState, true, true, true)
		end)

		table.insert(extraToggleResetters, function(shouldFire)
			setToggleStateInternal(defaultToggleState, false, shouldFire, false)
		end)

		registerTabItem(targetTab, tRow, rowHeight)
		repositionTabItems(targetTab)

		return id
	end

	function controller:GetToggleValue(idOrFlag)
		return extraToggleStates[idOrFlag] or flagStore[idOrFlag]
	end

	function controller:AddButton(btnOpts)
		btnOpts = btnOpts or {}
		local id = btnOpts.Id or ("Button_" .. tostring(os.clock()))
		local text = btnOpts.Label or btnOpts.Name or "Action"
		local btnText = btnOpts.ButtonText or "Run"
		local onClick = btnOpts.OnClick or btnOpts.Callback
		local targetTab = resolveTargetTab(btnOpts.Tab)

		local rowHeight = 38

		local aRow = Instance.new("Frame")
		aRow.Name = "Button_" .. id
		aRow.Size = UDim2.new(1, -6, 0, rowHeight)
		aRow.Position = UDim2.fromOffset(0, 0)
		aRow.BackgroundColor3 = currentRowBgColor
		aRow.BorderSizePixel = 0
		aRow.ClipsDescendants = false
		aRow.ZIndex = 4
		aRow.Parent = targetTab.Page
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

		registerTabItem(targetTab, aRow, rowHeight)
		repositionTabItems(targetTab)

		return id
	end

	function controller:AddOnceButton(onceOpts)
		onceOpts = onceOpts or {}
		local id = onceOpts.Id or ("Once_" .. tostring(os.clock()))
		local text = onceOpts.Label or onceOpts.Name or "Run Once"
		local btnText = onceOpts.ButtonText or "Once"
		local doneText = onceOpts.DoneText or "Done"
		local lockAfterClick = onceOpts.LockAfterClick ~= false
		local onClick = onceOpts.OnClick or onceOpts.Callback
		local targetTab = resolveTargetTab(onceOpts.Tab)

		local rowHeight = 38
		local triggered = false

		local oRow = Instance.new("Frame")
		oRow.Name = "Once_" .. id
		oRow.Size = UDim2.new(1, -6, 0, rowHeight)
		oRow.Position = UDim2.fromOffset(0, 0)
		oRow.BackgroundColor3 = currentRowBgColor
		oRow.BorderSizePixel = 0
		oRow.ClipsDescendants = false
		oRow.ZIndex = 4
		oRow.Parent = targetTab.Page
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

		registerTabItem(targetTab, oRow, rowHeight)
		repositionTabItems(targetTab)

		return {
			Id = id,
			Reset = resetOnce,
		}
	end

	function controller:AddInput(inputOpts)
		inputOpts = inputOpts or {}
		local id = inputOpts.Id or ("Input_" .. tostring(os.clock()))
		local flag = inputOpts.Flag or id
		local labelStr = inputOpts.Label or inputOpts.Name or "Input"
		local defaultStr = tostring(inputOpts.Default or inputOpts.CurrentValue or "")
		local savedVal = getSavedFlag(flag)
		local currentStr = (type(savedVal) == "string") and savedVal or defaultStr
		local placeholderStr = tostring(inputOpts.Placeholder or inputOpts.PlaceholderText or "Ketik di sini...")
		local numericOnly = inputOpts.NumericOnly == true
		local clearOnFocus = inputOpts.ClearOnFocus == true
		local onChanged = inputOpts.OnChange or inputOpts.Callback
		local targetTab = resolveTargetTab(inputOpts.Tab)

		local rowHeight = 38

		local iRow = Instance.new("Frame")
		iRow.Name = "Input_" .. id
		iRow.Size = UDim2.new(1, -6, 0, rowHeight)
		iRow.Position = UDim2.fromOffset(0, 0)
		iRow.BackgroundColor3 = currentRowBgColor
		iRow.BorderSizePixel = 0
		iRow.ZIndex = 4
		iRow.Parent = targetTab.Page
		addCorner(iRow, 9)
		table.insert(rowStrokesList, addStroke(iRow, lightenColor(currentStrokeColor or DefaultTheme.Stroke, 0.2), 1.2))
		table.insert(extraActionRows, iRow)

		local iLabel = Instance.new("TextLabel")
		iLabel.Size = UDim2.new(0.45, -14, 1, 0)
		iLabel.Position = UDim2.fromOffset(12, 0)
		iLabel.BackgroundTransparency = 1
		iLabel.Text = labelStr
		iLabel.TextColor3 = DefaultTheme.TextMain
		iLabel.TextXAlignment = Enum.TextXAlignment.Left
		iLabel.TextTruncate = Enum.TextTruncate.AtEnd
		iLabel.Font = Enum.Font.GothamSemibold
		iLabel.TextSize = 11
		iLabel.ZIndex = 5
		iLabel.Parent = iRow

		local iBox = Instance.new("TextBox")
		iBox.Size = UDim2.new(0.52, -6, 0, 24)
		iBox.Position = UDim2.new(0.48, 0, 0.5, -12)
		iBox.BackgroundColor3 = currentHeaderBgColor or DefaultTheme.HeaderBg
		iBox.Text = currentStr
		iBox.PlaceholderText = placeholderStr
		iBox.PlaceholderColor3 = DefaultTheme.TextMuted
		iBox.TextColor3 = DefaultTheme.TextMain
		iBox.ClearTextOnFocus = clearOnFocus
		iBox.Font = Enum.Font.GothamSemibold
		iBox.TextSize = 10
		iBox.TextTruncate = Enum.TextTruncate.AtEnd
		iBox.BorderSizePixel = 0
		iBox.ZIndex = 6
		iBox.Parent = iRow
		addCorner(iBox, 6)
		addStroke(iBox, lightenColor(currentStrokeColor or DefaultTheme.Stroke, 0.25), 1.2)
		table.insert(extraInputBoxes, iBox)

		writeFlagValue(flag, currentStr)

		local function applyInputText(txt, shouldFire, shouldSave)
			local finalTxt = tostring(txt or "")
			if numericOnly then
				local cleaned = string.match(finalTxt, "%-?%d*%.?%d*") or ""
				finalTxt = cleaned
			end
			currentStr = finalTxt
			iBox.Text = finalTxt
			writeFlagValue(flag, finalTxt)
			if shouldSave ~= false then
				saveSettingsNow()
			end
			if shouldFire and type(onChanged) == "function" then
				task.spawn(safeCall, onChanged, finalTxt)
			end
		end

		iBox.FocusLost:Connect(function()
			applyInputText(iBox.Text, true, true)
		end)

		local setterFn = function(newTxt, shouldFire)
			applyInputText(newTxt, shouldFire, true)
		end
		extraInputSetters[id] = setterFn
		flagSetters[flag] = setterFn

		table.insert(extraInputResetters, function(shouldFire)
			applyInputText(defaultStr, shouldFire, false)
		end)

		registerTabItem(targetTab, iRow, rowHeight)
		repositionTabItems(targetTab)

		return id
	end

	function controller:GetInputValue(idOrFlag)
		return flagStore[idOrFlag]
	end

	function controller:AddColorPicker(cpOpts)
		cpOpts = cpOpts or {}
		local id = cpOpts.Id or ("ColorPicker_" .. tostring(os.clock()))
		local flag = cpOpts.Flag or id
		local labelStr = cpOpts.Label or cpOpts.Name or "Color"
		local defaultColor = tableToColor(cpOpts.Default or cpOpts.Color, currentAccentColor)
		local savedColor = getSavedFlag(flag)
		local currentColor = typeof(savedColor) == "Color3" and savedColor or defaultColor
		local onChanged = cpOpts.OnChange or cpOpts.Callback
		local targetTab = resolveTargetTab(cpOpts.Tab)

		local presets = {
			Color3.fromRGB(239, 68, 68),
			Color3.fromRGB(249, 115, 22),
			Color3.fromRGB(234, 179, 8),
			Color3.fromRGB(16, 185, 129),
			Color3.fromRGB(34, 211, 238),
			Color3.fromRGB(88, 138, 255),
			Color3.fromRGB(170, 100, 255),
			Color3.fromRGB(244, 114, 182),
			Color3.fromRGB(240, 244, 250),
			Color3.fromRGB(30, 34, 45),
		}

		local closedH = 38
		local openH = 74
		local isOpen = false

		local cRow = Instance.new("Frame")
		cRow.Name = "ColorPicker_" .. id
		cRow.Size = UDim2.new(1, -6, 0, closedH)
		cRow.Position = UDim2.fromOffset(0, 0)
		cRow.BackgroundColor3 = currentRowBgColor
		cRow.BorderSizePixel = 0
		cRow.ClipsDescendants = true
		cRow.ZIndex = 4
		cRow.Parent = targetTab.Page
		addCorner(cRow, 9)
		table.insert(rowStrokesList, addStroke(cRow, lightenColor(currentStrokeColor or DefaultTheme.Stroke, 0.2), 1.2))
		table.insert(extraColorPickers, cRow)

		local cLabel = Instance.new("TextLabel")
		cLabel.Size = UDim2.new(1, -106, 0, closedH)
		cLabel.Position = UDim2.fromOffset(12, 0)
		cLabel.BackgroundTransparency = 1
		cLabel.Text = labelStr
		cLabel.TextColor3 = DefaultTheme.TextMain
		cLabel.TextXAlignment = Enum.TextXAlignment.Left
		cLabel.TextTruncate = Enum.TextTruncate.AtEnd
		cLabel.Font = Enum.Font.GothamSemibold
		cLabel.TextSize = 11
		cLabel.ZIndex = 5
		cLabel.Parent = cRow

		local swatchBtn = Instance.new("TextButton")
		swatchBtn.Size = UDim2.fromOffset(78, 24)
		swatchBtn.Position = UDim2.new(1, -88, 0, 7)
		swatchBtn.BackgroundColor3 = currentColor
		swatchBtn.Text = ("#%02X%02X%02X"):format(
			math.floor(currentColor.R * 255 + 0.5),
			math.floor(currentColor.G * 255 + 0.5),
			math.floor(currentColor.B * 255 + 0.5)
		)
		swatchBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		swatchBtn.Font = Enum.Font.GothamBold
		swatchBtn.TextSize = 10
		swatchBtn.BorderSizePixel = 0
		swatchBtn.AutoButtonColor = false
		swatchBtn.ZIndex = 6
		swatchBtn.Parent = cRow
		addCorner(swatchBtn, 6)
		addStroke(swatchBtn, lightenColor(currentStrokeColor or DefaultTheme.Stroke, 0.3), 1.2)
		table.insert(extraColorPreviewBtns, swatchBtn)

		local swatchShadow = Instance.new("UIStroke")
		swatchShadow.Color = Color3.fromRGB(0, 0, 0)
		swatchShadow.Thickness = 1
		swatchShadow.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
		swatchShadow.Parent = swatchBtn

		local paletteHolder = Instance.new("Frame")
		paletteHolder.Size = UDim2.new(1, -16, 0, 26)
		paletteHolder.Position = UDim2.fromOffset(8, 42)
		paletteHolder.BackgroundTransparency = 1
		paletteHolder.ZIndex = 6
		paletteHolder.Parent = cRow

		local pLayout = Instance.new("UIListLayout")
		pLayout.FillDirection = Enum.FillDirection.Horizontal
		pLayout.Padding = UDim.new(0, 4)
		pLayout.SortOrder = Enum.SortOrder.LayoutOrder
		pLayout.Parent = paletteHolder

		local function setColorInternal(colVal, shouldFire, shouldSave)
			local c = tableToColor(colVal, defaultColor)
			currentColor = c
			swatchBtn.BackgroundColor3 = c
			swatchBtn.Text = ("#%02X%02X%02X"):format(
				math.floor(c.R * 255 + 0.5),
				math.floor(c.G * 255 + 0.5),
				math.floor(c.B * 255 + 0.5)
			)
			writeFlagValue(flag, c)
			if shouldSave ~= false then
				saveSettingsNow()
			end
			if shouldFire and type(onChanged) == "function" then
				task.spawn(safeCall, onChanged, c)
			end
		end

		for idx, pCol in ipairs(presets) do
			local pBtn = Instance.new("TextButton")
			pBtn.Name = "Preset_" .. tostring(idx)
			pBtn.LayoutOrder = idx
			pBtn.Size = UDim2.new(0.1, -4, 1, 0)
			pBtn.BackgroundColor3 = pCol
			pBtn.Text = ""
			pBtn.BorderSizePixel = 0
			pBtn.AutoButtonColor = false
			pBtn.ZIndex = 7
			pBtn.Parent = paletteHolder
			addCorner(pBtn, 4)
			addStroke(pBtn, Color3.fromRGB(255, 255, 255), 1)
			pBtn.MouseButton1Click:Connect(function()
				setColorInternal(pCol, true, true)
			end)
		end

		swatchBtn.MouseButton1Click:Connect(function()
			isOpen = not isOpen
			cRow.Size = UDim2.new(1, -6, 0, isOpen and openH or closedH)
			repositionTabItems(targetTab)
		end)

		writeFlagValue(flag, currentColor)
		if type(onChanged) == "function" then
			task.defer(safeCall, onChanged, currentColor)
		end

		local setterFn = function(newC, shouldFire)
			setColorInternal(newC, shouldFire, true)
		end
		extraColorSetters[id] = setterFn
		flagSetters[flag] = setterFn

		table.insert(extraColorResetters, function(shouldFire)
			isOpen = false
			cRow.Size = UDim2.new(1, -6, 0, closedH)
			setColorInternal(defaultColor, shouldFire, false)
			repositionTabItems(targetTab)
		end)

		registerTabItem(targetTab, cRow, closedH)
		repositionTabItems(targetTab)

		return id
	end

	function controller:GetColorValue(idOrFlag)
		return flagStore[idOrFlag]
	end

	function controller:AddDropdown(dropOpts)
		dropOpts = dropOpts or {}
		local id = dropOpts.Id or ("Dropdown_" .. tostring(os.clock()))
		local flag = dropOpts.Flag or id
		local labelStr = dropOpts.Label or dropOpts.Name or "Select"
		local initialOptions = type(dropOpts.Options) == "table" and dropOpts.Options or { "Option 1", "Option 2" }
		local optionsList = {}
		for _, v in ipairs(initialOptions) do
			table.insert(optionsList, v)
		end
		local defaultVal = dropOpts.Default or dropOpts.CurrentOption or optionsList[1] or "None"
		local savedVal = getSavedFlag(flag)
		local selectedVal = (savedVal ~= nil) and savedVal or defaultVal
		local searchable = dropOpts.Searchable ~= false
		local onChanged = dropOpts.OnChange or dropOpts.Callback
		local targetTab = resolveTargetTab(dropOpts.Tab)

		extraDropdownValues[id] = selectedVal
		writeFlagValue(flag, selectedVal)

		local closedHeight = 40
		local searchHeight = searchable and 24 or 0
		local optionBtnHeight = 22
		local isOpen = false
		local filterQuery = ""

		local dContainer = Instance.new("Frame")
		dContainer.Name = "Dropdown_" .. id
		dContainer.Size = UDim2.new(1, -6, 0, closedHeight)
		dContainer.Position = UDim2.fromOffset(0, 0)
		dContainer.BackgroundColor3 = currentRowBgColor
		dContainer.BorderSizePixel = 0
		dContainer.ClipsDescendants = true
		dContainer.ZIndex = 4
		dContainer.Parent = targetTab.Page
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
			searchBox.ZIndex = 22
			searchBox.Parent = dContainer
			addCorner(searchBox, 5)
			addStroke(searchBox, lightenColor(currentStrokeColor or DefaultTheme.Stroke, 0.25), 1)
			table.insert(extraInputBoxes, searchBox)
		end

		local listHolder = Instance.new("Frame")
		listHolder.Size = UDim2.new(1, -16, 0, #optionsList * (optionBtnHeight + 3))
		listHolder.Position = UDim2.fromOffset(8, closedHeight + searchHeight + 4)
		listHolder.BackgroundTransparency = 1
		listHolder.ZIndex = 21
		listHolder.Parent = dContainer

		local listLayout = Instance.new("UIListLayout")
		listLayout.FillDirection = Enum.FillDirection.Vertical
		listLayout.Padding = UDim.new(0, 3)
		listLayout.SortOrder = Enum.SortOrder.LayoutOrder
		listLayout.Parent = listHolder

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

			dContainer.ZIndex = isOpen and 20 or 4
			listHolder.ZIndex = isOpen and 21 or 5
			if searchBox then
				searchBox.ZIndex = isOpen and 22 or 6
			end

			listHolder.Size = UDim2.new(1, -16, 0, visibleCount * (optionBtnHeight + 3))
			dContainer.Size = UDim2.new(1, -6, 0, newRowH)
			dBtn.Text = tostring(extraDropdownValues[id]) .. (isOpen and " ▴" or " ▾")

			repositionTabItems(targetTab)
		end

		local function selectOption(optVal, shouldNotify, shouldFire, shouldSave)
			extraDropdownValues[id] = optVal
			writeFlagValue(flag, optVal)
			isOpen = false
			filterQuery = ""
			if searchBox then
				searchBox.Text = ""
			end
			applyDropdownOpenState()
			if shouldSave ~= false then
				saveSettingsNow()
			end
			if shouldNotify ~= false then
				notify(labelStr .. ": " .. tostring(optVal))
			end
			if shouldFire ~= false and type(onChanged) == "function" then
				task.spawn(safeCall, onChanged, optVal)
			end
		end

		local function rebuildDropdownOptions(newOpts, preferredVal, shouldFire)
			if type(newOpts) ~= "table" then return end
			for _, item in ipairs(optionEntries) do
				if item.button and item.button.Parent then
					item.button:Destroy()
				end
			end
			table.clear(optionEntries)
			table.clear(optionsList)
			for _, v in ipairs(newOpts) do
				table.insert(optionsList, v)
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
				oItem.ZIndex = 22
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
					selectOption(optVal, true, true, true)
				end)
			end

			local existsPreferred = false
			for _, v in ipairs(optionsList) do
				if v == preferredVal then
					existsPreferred = true
					break
				end
			end

			local nextSelected = existsPreferred and preferredVal or (optionsList[1] or "None")
			extraDropdownValues[id] = nextSelected
			writeFlagValue(flag, nextSelected)
			applyDropdownOpenState()

			if shouldFire and type(onChanged) == "function" then
				task.spawn(safeCall, onChanged, nextSelected)
			end
		end

		extraDropdownOptionSetters[id] = function(newOpts, newDefault, shouldFire)
			rebuildDropdownOptions(newOpts, newDefault, shouldFire)
		end

		if searchBox then
			searchBox:GetPropertyChangedSignal("Text"):Connect(function()
				filterQuery = searchBox.Text
				if isOpen then
					applyDropdownOpenState()
				end
			end)
		end

		rebuildDropdownOptions(optionsList, selectedVal, false)
		if type(onChanged) == "function" then
			task.defer(safeCall, onChanged, selectedVal)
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
			rebuildDropdownOptions(initialOptions, defaultVal, false)
			selectOption(defaultVal, false, shouldFire, false)
		end)

		registerTabItem(targetTab, dContainer, closedHeight)
		repositionTabItems(targetTab)

		return id
	end

	function controller:GetDropdownValue(idOrFlag)
		return extraDropdownValues[idOrFlag] or flagStore[idOrFlag]
	end

	function controller:SetDropdownValue(id, val)
		if extraDropdownValues[id] ~= nil then
			extraDropdownValues[id] = val
		end
	end

	function controller:AddMultiDropdown(multiOpts)
		multiOpts = multiOpts or {}
		local id = multiOpts.Id or ("MultiDropdown_" .. tostring(os.clock()))
		local flag = multiOpts.Flag or id
		local labelStr = multiOpts.Label or multiOpts.Name or "Multi Select"
		local initialOptions = type(multiOpts.Options) == "table" and multiOpts.Options or { "Opt A", "Opt B", "Opt C" }
		local optionsList = {}
		for _, v in ipairs(initialOptions) do
			table.insert(optionsList, v)
		end
		local searchable = multiOpts.Searchable ~= false
		local onChanged = multiOpts.OnChange or multiOpts.Callback
		local targetTab = resolveTargetTab(multiOpts.Tab)

		local rawDefaultList = multiOpts.Default or multiOpts.CurrentOption
		local defaultMap = {}
		if type(rawDefaultList) == "table" then
			for _, item in ipairs(rawDefaultList) do
				defaultMap[item] = true
			end
		end

		local savedList = getSavedFlag(flag)
		local selectedMap = {}
		if type(savedList) == "table" then
			for _, item in ipairs(savedList) do
				selectedMap[item] = true
			end
		else
			for k, v in pairs(defaultMap) do
				selectedMap[k] = v
			end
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
		writeFlagValue(flag, extraMultiDropdownValues[id])

		local closedHeight = 40
		local searchHeight = searchable and 24 or 0
		local optionBtnHeight = 22
		local isOpen = false
		local filterQuery = ""

		local mdContainer = Instance.new("Frame")
		mdContainer.Name = "MultiDropdown_" .. id
		mdContainer.Size = UDim2.new(1, -6, 0, closedHeight)
		mdContainer.Position = UDim2.fromOffset(0, 0)
		mdContainer.BackgroundColor3 = currentRowBgColor
		mdContainer.BorderSizePixel = 0
		mdContainer.ClipsDescendants = true
		mdContainer.ZIndex = 4
		mdContainer.Parent = targetTab.Page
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
			searchBox.ZIndex = 22
			searchBox.Parent = mdContainer
			addCorner(searchBox, 5)
			addStroke(searchBox, lightenColor(currentStrokeColor or DefaultTheme.Stroke, 0.25), 1)
			table.insert(extraInputBoxes, searchBox)
		end

		local listHolder = Instance.new("Frame")
		listHolder.Size = UDim2.new(1, -16, 0, #optionsList * (optionBtnHeight + 3))
		listHolder.Position = UDim2.fromOffset(8, closedHeight + searchHeight + 4)
		listHolder.BackgroundTransparency = 1
		listHolder.ZIndex = 21
		listHolder.Parent = mdContainer

		local listLayout = Instance.new("UIListLayout")
		listLayout.FillDirection = Enum.FillDirection.Vertical
		listLayout.Padding = UDim.new(0, 3)
		listLayout.SortOrder = Enum.SortOrder.LayoutOrder
		listLayout.Parent = listHolder

		local itemButtons = {}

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
			writeFlagValue(flag, arr)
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

			mdContainer.ZIndex = isOpen and 20 or 4
			listHolder.ZIndex = isOpen and 21 or 5
			if searchBox then
				searchBox.ZIndex = isOpen and 22 or 6
			end

			listHolder.Size = UDim2.new(1, -16, 0, visibleCount * (optionBtnHeight + 3))
			mdContainer.Size = UDim2.new(1, -6, 0, newRowH)
			refreshMultiVisual()

			repositionTabItems(targetTab)
		end

		local function rebuildMultiOptions(newOpts, newDefaultList, shouldFire, shouldSave)
			if type(newOpts) ~= "table" then return end
			for _, oItem in pairs(itemButtons) do
				if oItem and oItem.Parent then
					oItem:Destroy()
				end
			end
			table.clear(itemButtons)
			table.clear(optionsList)
			for _, v in ipairs(newOpts) do
				table.insert(optionsList, v)
			end

			local nextSelectedMap = {}
			if type(newDefaultList) == "table" then
				for _, v in ipairs(newDefaultList) do
					nextSelectedMap[v] = true
				end
			else
				for _, v in ipairs(optionsList) do
					if selectedMap[v] then
						nextSelectedMap[v] = true
					end
				end
			end
			table.clear(selectedMap)
			for k, v in pairs(nextSelectedMap) do
				selectedMap[k] = v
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
				oItem.ZIndex = 22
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
					saveSettingsNow()
					if type(onChanged) == "function" then
						task.spawn(safeCall, onChanged, arr)
					end
				end)
			end

			applyMultiOpenState()
			if shouldSave ~= false then
				saveSettingsNow()
			end
			if shouldFire and type(onChanged) == "function" then
				task.spawn(safeCall, onChanged, getSelectedArray())
			end
		end

		extraMultiDropdownOptionSetters[id] = function(newOpts, newDefaultList, shouldFire)
			rebuildMultiOptions(newOpts, newDefaultList, shouldFire, true)
		end

		if searchBox then
			searchBox:GetPropertyChangedSignal("Text"):Connect(function()
				filterQuery = searchBox.Text
				if isOpen then
					applyMultiOpenState()
				end
			end)
		end

		local startList = (type(savedList) == "table") and savedList or rawDefaultList
		rebuildMultiOptions(optionsList, startList, false, false)
		if type(onChanged) == "function" then
			task.defer(safeCall, onChanged, getSelectedArray())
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
			local resetDefaults = {}
			for k, v in pairs(defaultMap) do
				if v then
					table.insert(resetDefaults, k)
				end
			end
			isOpen = false
			filterQuery = ""
			if searchBox then searchBox.Text = "" end
			rebuildMultiOptions(initialOptions, resetDefaults, shouldFire, false)
		end)

		registerTabItem(targetTab, mdContainer, closedHeight)
		repositionTabItems(targetTab)

		return id
	end

	function controller:GetMultiDropdownValue(idOrFlag)
		return extraMultiDropdownValues[idOrFlag] or flagStore[idOrFlag]
	end

	function controller:SetMultiDropdownValue(id, listVal)
		if extraMultiDropdownValues[id] ~= nil and type(listVal) == "table" then
			extraMultiDropdownValues[id] = listVal
		end
	end

	function controller:AddKeybind(kbOpts)
		kbOpts = kbOpts or {}
		local id = kbOpts.Id or ("Keybind_" .. tostring(os.clock()))
		local flag = kbOpts.Flag or id
		local labelStr = kbOpts.Label or kbOpts.Name or "Keybind"
		local defaultKey = kbOpts.Default or kbOpts.CurrentKeybind or Enum.KeyCode.F
		local savedKey = getSavedFlag(flag)
		local currentKey = (typeof(savedKey) == "EnumItem") and savedKey or defaultKey
		local onChanged = kbOpts.OnChange or kbOpts.Callback
		local onPress = kbOpts.OnPress
		local targetTab = resolveTargetTab(kbOpts.Tab)

		extraKeybindValues[id] = currentKey
		writeFlagValue(flag, currentKey)

		local rowHeight = 38
		local listening = false

		local kbRow = Instance.new("Frame")
		kbRow.Name = "Keybind_" .. id
		kbRow.Size = UDim2.new(1, -6, 0, rowHeight)
		kbRow.Position = UDim2.fromOffset(0, 0)
		kbRow.BackgroundColor3 = currentRowBgColor
		kbRow.BorderSizePixel = 0
		kbRow.ZIndex = 4
		kbRow.Parent = targetTab.Page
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
				if k == Enum.KeyCode.Unknown then return "None" end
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
			writeFlagValue(flag, currentKey)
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
						writeFlagValue(flag, currentKey)
						kbBtn.Text = "None"
						kbBtn.BackgroundColor3 = currentHeaderBgColor or DefaultTheme.HeaderBg
						saveSettingsNow()
						if type(onChanged) == "function" then
							task.spawn(safeCall, onChanged, currentKey)
						end
					elseif input.KeyCode ~= Enum.KeyCode.Unknown then
						currentKey = input.KeyCode
						extraKeybindValues[id] = currentKey
						writeFlagValue(flag, currentKey)
						kbBtn.Text = keyToText(currentKey)
						kbBtn.BackgroundColor3 = currentHeaderBgColor or DefaultTheme.HeaderBg
						saveSettingsNow()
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

		registerTabItem(targetTab, kbRow, rowHeight)
		repositionTabItems(targetTab)

		return id
	end

	function controller:GetKeybindValue(idOrFlag)
		return extraKeybindValues[idOrFlag] or flagStore[idOrFlag]
	end

	function controller:SetKeybindValue(id, keyCode)
		if extraKeybindValues[id] ~= nil then
			extraKeybindValues[id] = keyCode
		end
	end

	function controller:AddLabel(labelOpts)
		labelOpts = labelOpts or {}
		local id = labelOpts.Id or ("Label_" .. tostring(os.clock()))
		local text = labelOpts.Text or labelOpts.Name or "Info"
		local targetTab = resolveTargetTab(labelOpts.Tab)

		local rowHeight = 28

		local lRow = Instance.new("Frame")
		lRow.Name = "Label_" .. id
		lRow.Size = UDim2.new(1, -6, 0, rowHeight)
		lRow.Position = UDim2.fromOffset(0, 0)
		lRow.BackgroundColor3 = currentRowBgColor
		lRow.BorderSizePixel = 0
		lRow.ZIndex = 4
		lRow.Parent = targetTab.Page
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

		local function setLabelTextInternal(newText)
			lText.Text = tostring(newText)
		end

		extraLabelSetters[id] = setLabelTextInternal

		registerTabItem(targetTab, lRow, rowHeight)
		repositionTabItems(targetTab)

		return {
			Id = id,
			SetText = function(_, newText)
				setLabelTextInternal(newText)
			end,
		}
	end

	function controller:AddSlider(sliderOpts)
		sliderOpts = sliderOpts or {}
		local id = sliderOpts.Id or ("Slider_" .. tostring(os.clock()))
		local flag = sliderOpts.Flag or id
		local text = sliderOpts.Label or sliderOpts.Name or "Value"
		local minVal = tonumber(sliderOpts.Min) or 0
		local maxVal = tonumber(sliderOpts.Max) or 100
		local increment = tonumber(sliderOpts.Increment) or 1
		local rawDefault = (sliderOpts.Default ~= nil) and sliderOpts.Default or ((sliderOpts.CurrentValue ~= nil) and sliderOpts.CurrentValue or minVal)
		local defaultVal = roundStep(rawDefault, increment, minVal, maxVal)
		local savedVal = getSavedFlag(flag)
		local currentVal = (type(savedVal) == "number") and roundStep(savedVal, increment, minVal, maxVal) or defaultVal
		local suffix = sliderOpts.Suffix or ""
		local onChange = sliderOpts.OnChange or sliderOpts.Callback
		local targetTab = resolveTargetTab(sliderOpts.Tab)

		sliderValues[id] = currentVal
		writeFlagValue(flag, currentVal)

		local rowHeight = 36

		local sRow = Instance.new("Frame")
		sRow.Name = "Slider_" .. id
		sRow.Size = UDim2.new(1, -6, 0, rowHeight)
		sRow.Position = UDim2.fromOffset(0, 0)
		sRow.BackgroundColor3 = currentRowBgColor
		sRow.BorderSizePixel = 0
		sRow.ZIndex = 4
		sRow.Parent = targetTab.Page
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
		fillBar.Size = UDim2.fromScale(math.clamp(ratio, 0, 1), 1)
		fillBar.BackgroundColor3 = accentBar.BackgroundColor3
		fillBar.BorderSizePixel = 0
		fillBar.ZIndex = 6
		fillBar.Parent = trackBar
		addCorner(fillBar, 3)
		table.insert(sliderFills, fillBar)

		local function setSliderVal(val, shouldFire, shouldSave)
			local snapped = roundStep(val, increment, minVal, maxVal)
			local r = (maxVal > minVal) and ((snapped - minVal) / (maxVal - minVal)) or 0
			fillBar.Size = UDim2.fromScale(math.clamp(r, 0, 1), 1)
			sLabel.Text = text .. ": " .. tostring(snapped) .. suffix
			currentVal = snapped
			sliderValues[id] = snapped
			writeFlagValue(flag, snapped)
			if shouldSave ~= false then
				saveSettingsNow()
			end
			if shouldFire ~= false and type(onChange) == "function" then
				safeCall(onChange, snapped)
			end
		end

		if type(onChange) == "function" then
			task.defer(safeCall, onChange, currentVal)
		end

		local setterFn = function(val, shouldFire)
			setSliderVal(val, shouldFire, true)
		end
		extraSliderSetters[id] = setterFn
		flagSetters[flag] = setterFn

		local draggingSlider = nil
		local function applyX(xPos)
			local r = math.clamp((xPos - trackBar.AbsolutePosition.X) / math.max(trackBar.AbsoluteSize.X, 1), 0, 1)
			local val = minVal + (maxVal - minVal) * r
			setSliderVal(val, true, true)
		end

		table.insert(sliderResetters, function(shouldFire)
			setSliderVal(defaultVal, shouldFire, false)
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

		registerTabItem(targetTab, sRow, rowHeight)
		repositionTabItems(targetTab)

		return id
	end

	function controller:GetSliderValue(idOrFlag)
		return sliderValues[idOrFlag] or flagStore[idOrFlag]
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
		if env and env._YonohubGuiInstances and env._YonohubGuiInstances[saveKey] == controller then
			env._YonohubGuiInstances[saveKey] = nil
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

	for _, tEntry in ipairs(tabs) do
		tEntry.Button.MouseButton1Click:Connect(function()
			controller:SelectTab(tEntry.Index)
		end)
	end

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

		if hubActive then
			liveDot.BackgroundTransparency = 0.1 + wave * 0.65
		else
			liveDot.BackgroundTransparency = 0.25 + wave * 0.35
		end

		if isMinimized then
			lightPhase = (lightPhase + dt * 110) % 360
			borderLightGrad.Rotation = lightPhase
			accentBar.BackgroundColor3 = hubActive and lightenColor(currentAccentColor, 0.32) or currentAccentColor
			accentBar.BackgroundTransparency = 0.1 + wave * 0.35
			statusLabel.TextColor3 = hubActive and lightenColor(currentAccentColor, 0.32) or DefaultTheme.TextMuted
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

	local initialTheme = (saveThemeEnabled and savedData and savedData.Theme) or options.Theme
	if initialTheme then
		controller:SetTheme(initialTheme, false)
	end
	if saveThemeEnabled and savedData and type(savedData.Transparency) == "number" then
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
		if env and env._YonohubGuiInstances and env._YonohubGuiInstances[saveKey] == controller then
			env._YonohubGuiInstances[saveKey] = nil
		end
		for _, conn in ipairs(connections) do
			pcall(function()
				conn:Disconnect()
			end)
		end
		table.clear(connections)
	end)

	env._YonohubGuiInstances[saveKey] = controller
	return controller
end

return YonohubGui
